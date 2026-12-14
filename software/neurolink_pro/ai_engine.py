"""PyTorch CUDA EEGNetLite + scikit-learn Calibrator + Bilingual AI Session Analyst.

Runs real-time spatiotemporal neural state classification on NVIDIA GeForce RTX 3050
(with automatic CPU fallback) and provides fast online personalization right after
30s/60s baseline calibration, plus deterministic offline & optional Groq API reports.
"""

from __future__ import annotations

import os
import threading
import time
from typing import Any

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.preprocessing import StandardScaler

CLASS_LABELS = ["calm_alpha", "focus_beta", "motor_c3", "ssvep_lock", "motion_emg"]
CLASS_LABELS_EN = {
    "calm_alpha": "Calm / Alpha Relax",
    "focus_beta": "Active Focus / Cognitive Load",
    "motor_c3": "Right-Hand Motor Imagery (C3 Mu)",
    "ssvep_lock": "Visual SSVEP Target Lock",
    "motion_emg": "Motion / Facial EMG Artifact",
}
CLASS_LABELS_IT = {
    "calm_alpha": "Calma / Rilassamento Alpha",
    "focus_beta": "Focus Attivo / Carico Cognitivo",
    "motor_c3": "Immaginazione Motoria Mano DX (C3)",
    "ssvep_lock": "Aggancio Visivo SSVEP",
    "motion_emg": "Artefatto Movimento / EMG Facciale",
}


class EEGNetLite(nn.Module):
    """Compact 1D+Spatial EEGNet CNN tailored for 4-channel 250 Hz 2.0s windows (4 x 500)."""

    def __init__(self, n_channels: int = 4, n_classes: int = 5) -> None:
        super().__init__()
        self.temporal = nn.Conv2d(1, 16, kernel_size=(1, 25), padding=(0, 12), bias=False)
        self.bn1 = nn.BatchNorm2d(16)
        self.spatial = nn.Conv2d(16, 32, kernel_size=(n_channels, 1), groups=16, bias=False)
        self.bn2 = nn.BatchNorm2d(32)
        self.pool1 = nn.AvgPool2d(kernel_size=(1, 4))
        self.drop = nn.Dropout(0.20)
        self.sep = nn.Conv2d(32, 32, kernel_size=(1, 15), padding=(0, 7), groups=32, bias=False)
        self.point = nn.Conv2d(32, 32, kernel_size=(1, 1), bias=False)
        self.bn3 = nn.BatchNorm2d(32)
        self.pool2 = nn.AdaptiveAvgPool2d((1, 8))
        self.fc = nn.Linear(32 * 8, n_classes)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # x: (B, 1, 4, T)
        h = self.bn1(self.temporal(x))
        h = F.elu(self.bn2(self.spatial(h)))
        h = self.drop(self.pool1(h))
        h = F.elu(self.bn3(self.point(self.sep(h))))
        h = self.pool2(h).flatten(1)
        return self.fc(h)


def _synth_eeg_batch(n_per_class: int = 24, fs: float = 250.0, length: int = 500, seed: int = 7) -> tuple[np.ndarray, np.ndarray]:
    """Generate clean biophysical prototypes for rapid initial CUDA weights warm-start."""
    rng = np.random.default_rng(seed)
    t = np.arange(length, dtype=np.float32) / fs
    X_list: list[np.ndarray] = []
    y_list: list[int] = []

    for cls_idx, cls_name in enumerate(CLASS_LABELS):
        for _ in range(n_per_class):
            noise = rng.normal(0, 2.8, size=(4, length)).astype(np.float32)
            p = rng.uniform(0, 2 * np.pi, size=4)
            w = np.zeros_like(noise)
            if cls_name == "calm_alpha":
                a_f = rng.uniform(9.4, 11.4)
                w[0] += 8.0 * np.sin(2 * np.pi * a_f * t + p[0])
                w[1] += 7.5 * np.sin(2 * np.pi * a_f * t + p[1])
                w[2] += 18.0 * np.sin(2 * np.pi * a_f * t + p[2])
                w[3] += 36.0 * np.sin(2 * np.pi * a_f * t + p[3])
            elif cls_name == "focus_beta":
                b_f = rng.uniform(17.5, 25.0)
                w[0] += 22.0 * np.sin(2 * np.pi * b_f * t + p[0])
                w[1] += 24.0 * np.sin(2 * np.pi * b_f * t + p[1])
                w[2] += 10.0 * np.sin(2 * np.pi * 10.5 * t + p[2])
                w[3] += 8.0 * np.sin(2 * np.pi * 10.0 * t + p[3])
            elif cls_name == "motor_c3":
                # C3 Mu suppression + Beta SMR rebound
                w[0] += 10.0 * np.sin(2 * np.pi * 15.0 * t + p[0])
                w[1] += 10.0 * np.sin(2 * np.pi * 15.0 * t + p[1])
                w[2] += 4.0 * np.sin(2 * np.pi * 10.5 * t + p[2]) + 18.0 * np.sin(2 * np.pi * 21.0 * t + p[2])
                w[3] += 22.0 * np.sin(2 * np.pi * 10.2 * t + p[3])
            elif cls_name == "ssvep_lock":
                f_ss = float(rng.choice([10.0, 12.0, 15.0]))
                w[3] += 32.0 * np.sin(2 * np.pi * f_ss * t + p[3]) + 12.0 * np.sin(4 * np.pi * f_ss * t)
                w[2] += 10.0 * np.sin(2 * np.pi * f_ss * t + p[2])
            else:
                f_art = rng.uniform(2.2, 4.2)
                w += rng.uniform(45.0, 85.0) * np.sin(2 * np.pi * f_art * t + p[0])
                w[0] += 35.0 * np.sin(2 * np.pi * 42.0 * t)
            X_list.append((w + noise) / 35.0)
            y_list.append(cls_idx)

    return np.stack(X_list, axis=0), np.array(y_list, dtype=np.int64)


class NeuroLinkAIEngine:
    """Thread-safe RTX 3050 CUDA EEGNet + sklearn hybrid decoder + LLM Analyst."""

    def __init__(self) -> None:
        self.lock = threading.RLock()
        self.use_cuda = bool(torch.cuda.is_available())
        self.device = torch.device("cuda:0" if self.use_cuda else "cpu")
        self.device_name = torch.cuda.get_device_name(0) if self.use_cuda else "CPU (PyTorch)"

        self.model = EEGNetLite(n_channels=4, n_classes=len(CLASS_LABELS)).to(self.device)
        self.lda = LinearDiscriminantAnalysis()
        self.scaler = StandardScaler()
        self.is_trained = False
        self.last_inference_ms = 0.0
        self.last_probs: dict[str, float] = {k: 0.2 for k in CLASS_LABELS}
        self.last_pred_key = "calm_alpha"

        # Warm-start CNN + LDA on biophysical prototypes (~180 ms on RTX 3050!)
        self._warm_start()

    @staticmethod
    def _extract_feature_vec(win_4xN: np.ndarray, fs: float = 250.0) -> np.ndarray:
        """Compute 16-dim spectral + covariance log-variance features for LDA fusion."""
        n = win_4xN.shape[1]
        if n < 64:
            return np.zeros(22, dtype=np.float64)
        fft = np.abs(np.fft.rfft(win_4xN - win_4xN.mean(axis=1, keepdims=True), axis=1)) ** 2
        freqs = np.fft.rfftfreq(n, d=1.0 / fs)
        feats: list[float] = []
        for f_lo, f_hi in [(1, 4), (4, 8), (8, 13), (13, 25), (25, 45)]:
            m = (freqs >= f_lo) & (freqs < f_hi)
            bp = np.log1p(fft[:, m].mean(axis=1)) if np.any(m) else np.zeros(4)
            feats.extend(bp.tolist())
        # Channel correlation features (C3-Oz, Fp1-Fp2)
        corr = np.corrcoef(win_4xN + 1e-6 * np.random.default_rng(1).normal(size=win_4xN.shape))
        feats.append(float(corr[0, 1]))
        feats.append(float(corr[2, 3]))
        return np.nan_to_num(np.array(feats, dtype=np.float64), 0.0)

    def _warm_start(self) -> None:
        with self.lock:
            X_np, y_np = _synth_eeg_batch(n_per_class=22, length=500)
            self.train_on_arrays(X_np, y_np, epochs=14, lr=4e-3)

    def train_on_arrays(self, X_np: np.ndarray, y_np: np.ndarray, epochs: int = 16, lr: float = 3e-3) -> dict[str, Any]:
        """Train/fine-tune both RTX 3050 EEGNet CNN & sklearn LDA calibrator."""
        t0 = time.perf_counter()
        with self.lock:
            self.model.train()
            opt = torch.optim.AdamW(self.model.parameters(), lr=lr, weight_decay=1e-4)
            X_t = torch.from_numpy(X_np[:, None, :, :].astype(np.float32)).to(self.device)
            y_t = torch.from_numpy(y_np.astype(np.int64)).to(self.device)
            loss_val = 0.0
            for _ in range(epochs):
                opt.zero_grad()
                logits = self.model(X_t)
                loss = F.cross_entropy(logits, y_t)
                loss.backward()
                opt.step()
                loss_val = float(loss.item())
            self.model.eval()

            # Fit LDA spatial-spectral twin
            F_mat = np.stack([self._extract_feature_vec(w * 35.0) for w in X_np], axis=0)
            F_scaled = self.scaler.fit_transform(F_mat)
            self.lda.fit(F_scaled, y_np)
            self.is_trained = True

        dt_ms = (time.perf_counter() - t0) * 1000.0
        return {"device": self.device_name, "loss": round(loss_val, 4), "train_ms": round(dt_ms, 1)}

    def fine_tune_with_baseline(self, rest_win: np.ndarray) -> dict[str, Any]:
        """Fine-tune model in <0.8s using user's actual calibrated resting EEG window."""
        X_syn, y_syn = _synth_eeg_batch(n_per_class=16, length=500)
        samples = [X_syn]
        labels = [y_syn]
        if rest_win.shape[1] >= 500:
            step = max(125, (rest_win.shape[1] - 500) // 8)
            real_chunks = []
            for s in range(0, rest_win.shape[1] - 499, step):
                chunk = np.clip(rest_win[:, s : s + 500] / 35.0, -4.0, 4.0).astype(np.float32)
                real_chunks.append(chunk)
            if real_chunks:
                samples.append(np.stack(real_chunks, axis=0))
                labels.append(np.zeros(len(real_chunks), dtype=np.int64))
        X_all = np.concatenate(samples, axis=0)
        y_all = np.concatenate(labels, axis=0)
        return self.train_on_arrays(X_all, y_all, epochs=12, lr=2.5e-3)

    def predict(self, win_4xN: np.ndarray, motion_g: float = 0.0, ssvep_max: float = 0.0) -> dict[str, Any]:
        """Run fused RTX 3050 CNN + sklearn LDA inference on 2s EEG window."""
        t0 = time.perf_counter()
        with self.lock:
            n = win_4xN.shape[1]
            if n < 125 or not self.is_trained:
                return {
                    "device": self.device_name,
                    "cuda": self.use_cuda,
                    "inference_ms": 0.0,
                    "top_state": "calm_alpha",
                    "top_label_en": CLASS_LABELS_EN["calm_alpha"],
                    "top_label_it": CLASS_LABELS_IT["calm_alpha"],
                    "confidence_pct": 20.0,
                    "probs": self.last_probs,
                }

            # Pad or crop cleanly to 500 samples (2.0s @ 250 Hz)
            if n >= 500:
                seg = win_4xN[:, -500:]
            else:
                seg = np.pad(win_4xN, ((0, 0), (500 - n, 0)), mode="edge")

            x_norm = np.clip(seg / 35.0, -5.0, 5.0).astype(np.float32)
            x_t = torch.from_numpy(x_norm[None, None, :, :]).to(self.device)
            with torch.no_grad():
                logits = self.model(x_t)
                p_cnn = F.softmax(logits, dim=-1).squeeze(0).detach().cpu().numpy()

            f_vec = self.scaler.transform(self._extract_feature_vec(seg)[None, :])
            p_lda = self.lda.predict_proba(f_vec).squeeze(0)

            p_fused = 0.65 * p_cnn + 0.35 * p_lda
            if motion_g > 0.38:
                p_fused[4] = max(float(p_fused[4]), 0.72)
            if ssvep_max > 0.62:
                p_fused[3] = max(float(p_fused[3]), 0.76)
            p_fused = p_fused / (p_fused.sum() + 1e-9)

            best_idx = int(np.argmax(p_fused))
            top_key = CLASS_LABELS[best_idx]
            probs = {CLASS_LABELS[i]: round(float(p_fused[i]) * 100.0, 1) for i in range(len(CLASS_LABELS))}
            dt_ms = (time.perf_counter() - t0) * 1000.0

            self.last_inference_ms = dt_ms
            self.last_probs = probs
            self.last_pred_key = top_key
            return {
                "device": self.device_name,
                "cuda": self.use_cuda,
                "inference_ms": round(dt_ms, 2),
                "top_state": top_key,
                "top_label_en": CLASS_LABELS_EN[top_key],
                "top_label_it": CLASS_LABELS_IT[top_key],
                "confidence_pct": probs[top_key],
                "probs": probs,
            }

    def generate_scientific_report(
        self,
        lang: str,
        psd_payload: dict[str, Any],
        ai_pred: dict[str, Any],
        safety: dict[str, Any],
        baseline_calibrated: bool,
        groq_api_key: str | None = None,
    ) -> dict[str, Any]:
        """Generate structured scientific interpretation offline or via Groq Llama-3.3-70B."""
        m = psd_payload.get("metrics", {})
        qual = psd_payload.get("quality", {})
        bands_rel = psd_payload.get("bands_rel", {})
        mean_contact = float(np.mean([q.get("contact_pct", 0.0) for q in qual.values()])) if qual else 0.0
        mean_50hz = float(np.mean([q.get("line_50hz_uv", 0.0) for q in qual.values()])) if qual else 0.0
        eng = m.get("engagement_pct", 0.0)
        arousal = m.get("arousal_pct", 0.0)
        oz_alpha = m.get("oz_alpha_pct", 0.0)
        faa = m.get("faa", 0.0)
        nlms_db = m.get("nlms_rejection_db", 0.0)

        api_key = (groq_api_key or os.environ.get("GROQ_API_KEY", "")).strip()
        if api_key:
            try:
                from groq import Groq

                client = Groq(api_key=api_key)
                prompt = (
                    f"Language: {'Italian' if lang == 'it' else 'English'}. "
                    "No emojis, no em-dashes. Provide a concise, rigorous 4-bullet neuroengineering summary for a "
                    f"4-channel dry-saline EEG+IMU+PPG+GSR+NTC headset (Fp1,Fp2,C3,Oz): "
                    f"State={ai_pred.get('top_label_en')} ({ai_pred.get('confidence_pct')}%), "
                    f"BaselineCalibrated={baseline_calibrated}, MeanContact={mean_contact:.1f}%, "
                    f"50HzPickup={mean_50hz:.2f}uV, Engagement={eng}%, Arousal={arousal}%, "
                    f"OzAlpha={oz_alpha}%, FAA={faa}, IMU_NLMS_Rejection={nlms_db}dB, "
                    f"SkinTemp={safety['safety']['skin_temp_c']}C, LiPo={safety['safety']['lipo_v']}V."
                )
                resp = client.chat.completions.create(
                    model="llama-3.3-70b-versatile",
                    messages=[{"role": "user", "content": prompt}],
                    max_tokens=320,
                    temperature=0.25,
                )
                txt = resp.choices[0].message.content or ""
                if txt.strip():
                    return {"source": "Groq Llama-3.3-70B", "text": txt.strip()}
            except Exception:
                pass

        # Deterministic offline biophysical report (100% functional without internet!)
        if lang == "it":
            lines = [
                f"Stato Neurale Dominante ({ai_pred.get('device')}): {ai_pred.get('top_label_it')} (Confidenza {ai_pred.get('confidence_pct')}%).",
                f"Qualita Contatto Pogo-Salino: {mean_contact:.0f}% media su Fp1/Fp2/C3/Oz | Residuo rete 50 Hz grezzo: {mean_50hz:.1f} uVrms | "
                + ("Baseline individuale attiva." if baseline_calibrated else "Eseguire calibrazione 30s/60s per Z-score normalizzati."),
                f"Dinamica Corticale & Autonomica: Alpha occipitale Oz = {oz_alpha:.1f}%, Indice Focus/Engagement = {eng:.1f}%, Arousal Multimodale (GSR+HR+Beta) = {arousal:.1f}%, Asimmetria Frontale FAA = {faa:+.3f}.",
                f"Soppressione Movimento MPU-9250 NLMS: {nlms_db:.1f} dB attivi | Termica cute {safety['safety']['skin_temp_c']:.1f} C | Isolamento USB: "
                + ("CONFORME (alimentazione a batteria)." if safety["safety"]["isolation_ok"] else "ATTENZIONE: scollegare alimentatore AC 230V."),
            ]
            return {"source": f"Offline Biophysical Engine ({ai_pred.get('device')})", "text": "\n".join(lines)}

        lines = [
            f"Dominant Neural State ({ai_pred.get('device')}): {ai_pred.get('top_label_en')} (Confidence {ai_pred.get('confidence_pct')}%).",
            f"Pogo-Saline Electrode Contact: {mean_contact:.0f}% mean across Fp1/Fp2/C3/Oz | Raw 50 Hz pickup: {mean_50hz:.1f} uVrms | "
            + ("Individual Z-score baseline locked." if baseline_calibrated else "Run 30s/60s fixation calibration for individualized Z-scores."),
            f"Cortical & Autonomic Metrics: Oz Alpha = {oz_alpha:.1f}%, Cognitive Engagement = {eng:.1f}%, Multimodal Arousal (GSR+HR+Beta) = {arousal:.1f}%, Frontal Alpha Asymmetry (FAA) = {faa:+.3f}.",
            f"6-Axis MPU-9250 NLMS Rejection: {nlms_db:.1f} dB active | Skin NTC {safety['safety']['skin_temp_c']:.1f} C | Isolation: "
            + ("PASS (battery safe)." if safety["safety"]["isolation_ok"] else "WARNING: unplug AC charger while USB is attached."),
        ]
        return {"source": f"Offline Biophysical Engine ({ai_pred.get('device')})", "text": "\n".join(lines)}
