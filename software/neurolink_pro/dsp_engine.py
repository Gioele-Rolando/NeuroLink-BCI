"""Real-time 250 Hz 4-channel EEG, 6-axis IMU NLMS, and Biometric DSP Engine.

Channels:
  0: Fp1 (Left Prefrontal - Focus / EOG)
  1: Fp2 (Right Prefrontal - Cognitive Load / Asymmetry)
  2: C3  (Left Motor Cortex - Mu / SMR 8-13 Hz ERD)
  3: Oz  (Occipital Visual - Berger Alpha & SSVEP)

References & Ground:
  - A1 = 1.65 V Analog Virtual Reference (Earlobe Clip)
  - A2 = Analog Star Ground (Earlobe Clip)

Sensors:
  - 6-axis IMU (MPU-9250 / MPU-6500 / GY-521): ax, ay, az (g), gx, gy, gz (deg/s)
  - Biometrics (Watch Bay v7.0): GSR (uS / %), Skin Temperature NTC (degC), PPG IR/Red, HR (BPM), HRV RMSSD (ms), SpO2 (%)
"""

from __future__ import annotations

import threading
import time
from collections import deque
from dataclasses import dataclass, field
from typing import Any

import numpy as np
from scipy import signal

EEG_FS = 250.0
EEG_CHANNELS = ["Fp1", "Fp2", "C3", "Oz"]
BAND_DEFS = [
    ("delta", "Delta (1-4 Hz)", 1.0, 4.0),
    ("theta", "Theta (4-8 Hz)", 4.0, 8.0),
    ("alpha", "Alpha / Mu (8-13 Hz)", 8.0, 13.0),
    ("beta_low", "Low Beta / SMR (13-20 Hz)", 13.0, 20.0),
    ("beta_high", "High Beta (20-30 Hz)", 20.0, 30.0),
    ("gamma", "Gamma (30-45 Hz)", 30.0, 45.0),
]
SSVEP_FREQS = [8.57, 10.0, 12.0, 15.0]


@dataclass
class FilterSettings:
    hp_hz: float = 1.0
    lp_hz: float = 45.0
    notch_hz: float = 50.0  # 50.0 (EU), 60.0 (US), or 0.0 (OFF)
    imu_nlms_on: bool = True
    nlms_taps: int = 16     # 16 lags * 6 IMU axes = 96 adaptive weights per EEG channel
    nlms_mu: float = 0.08
    motion_gate_g: float = 0.45
    eog_clamp_uv: float = 140.0


@dataclass
class BaselineStats:
    calibrated: bool = False
    duration_s: float = 0.0
    timestamp: float = 0.0
    ch_band_mean: dict[str, dict[str, float]] = field(default_factory=dict)
    ch_band_std: dict[str, dict[str, float]] = field(default_factory=dict)
    gsr_baseline_pct: float = 15.0
    gsr_baseline_us: float = 2.0
    temp_baseline_c: float = 32.0
    hr_baseline_bpm: float = 72.0
    imu_roll_offset: float = 0.0
    imu_pitch_offset: float = 0.0
    imu_yaw_offset: float = 0.0
    head_stillness_g: float = 0.02


class NeuroLinkDSPEngine:
    """Thread-safe 250 Hz SciPy + NLMS Adaptive Canceller + Welch + CCA engine."""

    def __init__(self, fs: float = EEG_FS, history_seconds: float = 12.0) -> None:
        self.fs = fs
        self.maxlen = int(fs * history_seconds)
        self.n_ch = len(EEG_CHANNELS)
        self.lock = threading.RLock()

        self.settings = FilterSettings()
        self.baseline = BaselineStats()

        # Circular buffers
        self.ts_buf = deque(maxlen=self.maxlen)
        self.raw_eeg = np.zeros((self.n_ch, self.maxlen), dtype=np.float64)
        self.clean_eeg = np.zeros((self.n_ch, self.maxlen), dtype=np.float64)
        self.imu_buf = np.zeros((6, self.maxlen), dtype=np.float64)  # ax,ay,az,gx,gy,gz
        self.ppg_buf = np.zeros(self.maxlen, dtype=np.float64)
        self.gsr_pct_buf = np.zeros(self.maxlen, dtype=np.float64)
        self.gsr_us_buf = np.zeros(self.maxlen, dtype=np.float64)
        self.temp_buf = np.full(self.maxlen, 32.0, dtype=np.float64)
        self.write_idx = 0
        self.sample_count = 0

        # Online IIR state per channel
        self._bp_sos: np.ndarray | None = None
        self._bp_zi: np.ndarray | None = None
        self._notch_b: np.ndarray | None = None
        self._notch_a: np.ndarray | None = None
        self._notch_zi: np.ndarray | None = None
        self._notch2_b: np.ndarray | None = None
        self._notch2_a: np.ndarray | None = None
        self._notch2_zi: np.ndarray | None = None
        self._rebuild_filters()

        # 96-weight per-channel NLMS adaptive motion artifact canceller
        n_w = self.settings.nlms_taps * 6
        self._nlms_w = np.zeros((self.n_ch, n_w), dtype=np.float64)
        self._imu_delay = np.zeros((self.settings.nlms_taps, 6), dtype=np.float64)
        self._artifact_est_rms = np.zeros(self.n_ch, dtype=np.float64)
        self._raw_rms_ema = np.zeros(self.n_ch, dtype=np.float64)
        self._clean_rms_ema = np.zeros(self.n_ch, dtype=np.float64)

        # Latest telemetry scalars
        self.latest_motion_g = 0.0
        self.latest_roll = 0.0
        self.latest_pitch = 0.0
        self.latest_yaw = 0.0
        self.latest_gsr_pct = 15.0
        self.latest_gsr_us = 2.0
        self.latest_temp_c = 32.0
        self.latest_bay_temp_c = 31.0
        self.latest_vbat = 4.08
        self.latest_hr_bpm = 72.0
        self.latest_hrv_ms = 48.0
        self.latest_spo2 = 98.5
        self.latest_motion_gate = False
        self.latest_emg_alert = False
        self.latest_eog_blink = False
        self.last_rejection_db = 0.0
        self.last_dsp_latency_ms = 0.0

    def _rebuild_filters(self) -> None:
        nyq = 0.5 * self.fs
        hp = max(0.2, min(self.settings.hp_hz, nyq - 5.0))
        lp = max(hp + 4.0, min(self.settings.lp_hz, nyq - 2.0))
        self._bp_sos = signal.butter(4, [hp / nyq, lp / nyq], btype="bandpass", output="sos")
        zi_template = signal.sosfilt_zi(self._bp_sos)
        self._bp_zi = np.repeat(zi_template[:, None, :], self.n_ch, axis=1)

        if self.settings.notch_hz in (50.0, 60.0):
            f0 = self.settings.notch_hz
            b1, a1 = signal.iirnotch(f0 / nyq, Q=28.0)
            self._notch_b, self._notch_a = b1, a1
            zi1 = signal.lfilter_zi(b1, a1)
            self._notch_zi = np.repeat(zi1[None, :], self.n_ch, axis=0)
            if 2 * f0 < nyq - 1.0:
                b2, a2 = signal.iirnotch((2 * f0) / nyq, Q=25.0)
                self._notch2_b, self._notch2_a = b2, a2
                zi2 = signal.lfilter_zi(b2, a2)
                self._notch2_zi = np.repeat(zi2[None, :], self.n_ch, axis=0)
            else:
                self._notch2_b = self._notch2_a = self._notch2_zi = None
        else:
            self._notch_b = self._notch_a = self._notch_zi = None
            self._notch2_b = self._notch2_a = self._notch2_zi = None

    def update_settings(self, **kwargs: Any) -> FilterSettings:
        with self.lock:
            rebuild = False
            reset_nlms = False
            for k, v in kwargs.items():
                if hasattr(self.settings, k):
                    setattr(self.settings, k, v)
                    if k in ("hp_hz", "lp_hz", "notch_hz"):
                        rebuild = True
                    if k == "nlms_taps":
                        reset_nlms = True
            if rebuild:
                self._rebuild_filters()
            if reset_nlms:
                n_w = self.settings.nlms_taps * 6
                self._nlms_w = np.zeros((self.n_ch, n_w), dtype=np.float64)
                self._imu_delay = np.zeros((self.settings.nlms_taps, 6), dtype=np.float64)
            return self.settings

    def push_chunk(
        self,
        eeg_uv: np.ndarray,      # shape (N, 4) or (4,)
        imu_6: np.ndarray,       # shape (N, 6) or (6,) -> ax,ay,az,gx,gy,gz
        motion_g: float,
        roll: float,
        pitch: float,
        yaw: float,
        gsr_pct: float,
        gsr_us: float,
        temp_c: float,
        ppg_vals: np.ndarray | None = None,
        hr_bpm: float = 72.0,
        hrv_ms: float = 48.0,
        spo2: float = 98.5,
        bay_temp_c: float = 31.0,
        vbat: float = 4.08,
    ) -> np.ndarray:
        """Process a chunk of samples (1..N) through Butterworth, Notch & IMU NLMS."""
        t0 = time.perf_counter()
        eeg_arr = np.atleast_2d(np.asarray(eeg_uv, dtype=np.float64))
        imu_arr = np.atleast_2d(np.asarray(imu_6, dtype=np.float64))
        n_samp = eeg_arr.shape[0]
        if ppg_vals is None:
            ppg_arr = np.zeros(n_samp, dtype=np.float64)
        else:
            ppg_arr = np.atleast_1d(np.asarray(ppg_vals, dtype=np.float64))

        with self.lock:
            # 1. Causal SOS Bandpass filter per channel
            filtered = np.empty_like(eeg_arr)
            for ch in range(self.n_ch):
                y_bp, self._bp_zi[:, ch, :] = signal.sosfilt(
                    self._bp_sos, eeg_arr[:, ch], zi=self._bp_zi[:, ch, :]
                )
                if self._notch_b is not None:
                    y_bp, self._notch_zi[ch] = signal.lfilter(
                        self._notch_b, self._notch_a, y_bp, zi=self._notch_zi[ch]
                    )
                if self._notch2_b is not None:
                    y_bp, self._notch2_zi[ch] = signal.lfilter(
                        self._notch2_b, self._notch2_a, y_bp, zi=self._notch2_zi[ch]
                    )
                filtered[:, ch] = y_bp

            # 2. 6-Axis IMU NLMS Adaptive Motion Canceller
            clean = filtered.copy()
            eps_nlms = 0.08
            mu = float(self.settings.nlms_mu)
            n_taps = self.settings.nlms_taps
            est_sq = 0.0
            raw_sq = 0.0

            for k in range(n_samp):
                # Shift delay line and normalize IMU axes (g and deg/s scaled smoothly)
                self._imu_delay[1:] = self._imu_delay[:-1]
                vec = imu_arr[k].copy()
                vec[0:3] = np.clip(vec[0:3], -4.0, 4.0)
                vec[3:6] = np.clip(vec[3:6] / 120.0, -4.0, 4.0)
                self._imu_delay[0] = vec
                x = self._imu_delay.ravel()
                norm_x = float(np.dot(x, x)) + eps_nlms

                for ch in range(self.n_ch):
                    y_hat = float(np.dot(self._nlms_w[ch], x))
                    err = filtered[k, ch] - y_hat
                    raw_sq += filtered[k, ch] ** 2
                    # Normalized LMS update with weight leakage against drift
                    step = (mu / norm_x) * err
                    self._nlms_w[ch] = 0.9995 * self._nlms_w[ch] + step * x
                    if self.settings.imu_nlms_on:
                        clean[k, ch] = err
                        est_sq += y_hat ** 2

                # Circular buffer append
                pos = self.write_idx % self.maxlen
                self.ts_buf.append(time.time())
                self.raw_eeg[:, pos] = eeg_arr[k]
                self.clean_eeg[:, pos] = clean[k]
                self.imu_buf[:, pos] = imu_arr[k]
                self.ppg_buf[pos] = ppg_arr[k % len(ppg_arr)]
                self.gsr_pct_buf[pos] = gsr_pct
                self.gsr_us_buf[pos] = gsr_us
                self.temp_buf[pos] = temp_c
                self.write_idx += 1
                self.sample_count += 1

            # Metrics & artifact flags
            rms_before = float(np.sqrt(np.mean(filtered ** 2))) + 1e-6
            rms_after = float(np.sqrt(np.mean(clean ** 2))) + 1e-6
            if self.settings.imu_nlms_on and est_sq > 1.0 and rms_before > rms_after:
                self.last_rejection_db = float(20.0 * np.log10(rms_before / rms_after))
            else:
                self.last_rejection_db = 0.0

            self.latest_motion_g = float(motion_g)
            self.latest_roll = float(roll)
            self.latest_pitch = float(pitch)
            self.latest_yaw = float(yaw)
            self.latest_gsr_pct = float(gsr_pct)
            self.latest_gsr_us = float(gsr_us)
            self.latest_temp_c = float(temp_c)
            self.latest_bay_temp_c = float(bay_temp_c)
            self.latest_vbat = float(vbat)
            self.latest_hr_bpm = float(hr_bpm)
            self.latest_hrv_ms = float(hrv_ms)
            self.latest_spo2 = float(spo2)
            self.latest_motion_gate = bool(motion_g >= self.settings.motion_gate_g)
            self.latest_eog_blink = bool(np.max(np.abs(clean[:, :2])) > self.settings.eog_clamp_uv)
            self.latest_emg_alert = bool(np.std(clean[:, :2]) > 42.0 and motion_g < 0.15)
            self.last_dsp_latency_ms = (time.perf_counter() - t0) * 1000.0
            return clean

    def _ordered_slice(self, arr: np.ndarray, n_samples: int) -> np.ndarray:
        n = min(n_samples, self.sample_count, self.maxlen)
        if n <= 0:
            return np.zeros((arr.shape[0], 0), dtype=np.float64) if arr.ndim == 2 else np.zeros(0)
        end = self.write_idx % self.maxlen
        start = (end - n) % self.maxlen
        if start < end:
            return arr[..., start:end].copy()
        return np.concatenate([arr[..., start:], arr[..., :end]], axis=-1)

    def get_window(self, seconds: float = 2.0, clean: bool = True) -> np.ndarray:
        with self.lock:
            n = int(self.fs * seconds)
            buf = self.clean_eeg if clean else self.raw_eeg
            return self._ordered_slice(buf, n)

    def compute_psd_and_bands(self, seconds: float = 2.0) -> dict[str, Any]:
        win = self.get_window(seconds=seconds, clean=True)
        raw_win = self.get_window(seconds=seconds, clean=False)
        n = win.shape[1]
        if n < 64:
            freqs = np.linspace(0.5, 55.0, 56)
            return {
                "freqs": freqs.round(2).tolist(),
                "psd_db": {c: [-20.0] * len(freqs) for c in EEG_CHANNELS},
                "bands": {c: {b[0]: 0.0 for b in BAND_DEFS} for c in EEG_CHANNELS},
                "bands_rel": {c: {b[0]: 0.0 for b in BAND_DEFS} for c in EEG_CHANNELS},
                "z_scores": {c: {b[0]: 0.0 for b in BAND_DEFS} for c in EEG_CHANNELS},
                "quality": {c: {"rms_uv": 0.0, "line_50hz_uv": 0.0, "snr_db": 0.0, "contact_pct": 0.0} for c in EEG_CHANNELS},
                "metrics": {},
            }

        nperseg = min(n, int(self.fs * 2.0))
        freqs, psd = signal.welch(win, fs=self.fs, nperseg=nperseg, noverlap=nperseg // 2, axis=1)
        _, raw_psd = signal.welch(raw_win, fs=self.fs, nperseg=nperseg, noverlap=nperseg // 2, axis=1)

        mask_disp = (freqs >= 0.5) & (freqs <= 60.0)
        disp_freqs = freqs[mask_disp]

        psd_db: dict[str, list[float]] = {}
        bands: dict[str, dict[str, float]] = {}
        bands_rel: dict[str, dict[str, float]] = {}
        z_scores: dict[str, dict[str, float]] = {}
        quality: dict[str, dict[str, float]] = {}

        for idx, ch in enumerate(EEG_CHANNELS):
            p_ch = psd[idx]
            psd_db[ch] = np.round(10.0 * np.log10(np.maximum(p_ch[mask_disp], 1e-6)), 2).tolist()
            total_mask = (freqs >= 1.0) & (freqs <= 45.0)
            total_pow = float(np.trapezoid(p_ch[total_mask], freqs[total_mask])) + 1e-9

            ch_b: dict[str, float] = {}
            ch_rel: dict[str, float] = {}
            ch_z: dict[str, float] = {}
            for b_key, _, f_lo, f_hi in BAND_DEFS:
                m = (freqs >= f_lo) & (freqs <= f_hi)
                bp = float(np.trapezoid(p_ch[m], freqs[m])) if np.any(m) else 0.0
                ch_b[b_key] = round(bp, 3)
                rel = round(min(100.0, (bp / total_pow) * 100.0), 1)
                ch_rel[b_key] = rel
                if self.baseline.calibrated and ch in self.baseline.ch_band_mean:
                    mu_b = self.baseline.ch_band_mean[ch].get(b_key, bp)
                    sd_b = max(0.5, self.baseline.ch_band_std[ch].get(b_key, 1.0))
                    ch_z[b_key] = round((bp - mu_b) / sd_b, 2)
                else:
                    ch_z[b_key] = 0.0

            bands[ch] = ch_b
            bands_rel[ch] = ch_rel
            z_scores[ch] = ch_z

            # Contact & 50 Hz mains noise quality check
            m50 = (freqs >= 48.0) & (freqs <= 52.0)
            m_sig = (freqs >= 4.0) & (freqs <= 35.0)
            p50_raw = float(np.trapezoid(raw_psd[idx, m50], freqs[m50])) if np.any(m50) else 0.0
            p_sig = float(np.trapezoid(p_ch[m_sig], freqs[m_sig])) + 1e-6
            line_uv = float(np.sqrt(max(0.0, p50_raw)))
            rms_uv = float(np.sqrt(np.mean(win[idx] ** 2)))
            snr_db = float(10.0 * np.log10(max(1e-3, p_sig / (p50_raw + 0.25))))
            # Healthy dry-saline contact typically has RMS 5-60 uV and low 50 Hz mains pickup
            if rms_uv < 1.2 or rms_uv > 180.0:
                contact = 25.0
            else:
                contact = max(15.0, min(100.0, 98.0 - max(0.0, line_uv - 8.0) * 1.4 - max(0.0, rms_uv - 65.0) * 0.4))
            quality[ch] = {
                "rms_uv": round(rms_uv, 2),
                "line_50hz_uv": round(line_uv, 2),
                "snr_db": round(snr_db, 1),
                "contact_pct": round(contact, 1),
            }

        # Higher-level cognitive & clinical metrics
        fp1_a = bands["Fp1"]["alpha"] + 1e-6
        fp2_a = bands["Fp2"]["alpha"] + 1e-6
        # Frontal Alpha Asymmetry: ln(right_alpha) - ln(left_alpha)
        faa = round(float(np.log(fp2_a) - np.log(fp1_a)), 3)
        beta_mean = 0.5 * (bands["Fp1"]["beta_low"] + bands["Fp1"]["beta_high"] + bands["Fp2"]["beta_low"] + bands["Fp2"]["beta_high"])
        alpha_theta = 0.5 * (bands["Fp1"]["alpha"] + bands["Fp2"]["alpha"] + bands["Fp1"]["theta"] + bands["Fp2"]["theta"]) + 1e-6
        engagement = round(float(min(100.0, (beta_mean / alpha_theta) * 28.0)), 1)
        oz_alpha_pct = bands_rel["Oz"]["alpha"]
        c3_mu_pct = bands_rel["C3"]["alpha"]
        arousal_pct = round(
            float(
                max(
                    0.0,
                    min(
                        100.0,
                        0.45 * min(100.0, max(0.0, (self.latest_gsr_pct - self.baseline.gsr_baseline_pct) * 2.2 + 25.0))
                        + 0.35 * engagement
                        + 0.20 * max(0.0, (self.latest_hr_bpm - 55.0) * 1.6),
                    ),
                )
            ),
            1,
        )

        ssvep_scores = self.compute_ssvep_cca(win)

        return {
            "freqs": np.round(disp_freqs, 2).tolist(),
            "psd_db": psd_db,
            "bands": bands,
            "bands_rel": bands_rel,
            "z_scores": z_scores,
            "quality": quality,
            "metrics": {
                "engagement_pct": engagement,
                "arousal_pct": arousal_pct,
                "faa": faa,
                "oz_alpha_pct": oz_alpha_pct,
                "c3_mu_pct": c3_mu_pct,
                "nlms_rejection_db": round(self.last_rejection_db, 2),
                "ssvep_cca": ssvep_scores,
                "ssvep_target_hz": max(ssvep_scores, key=lambda k: ssvep_scores[k]) if ssvep_scores else 0.0,
            },
        }

    def compute_ssvep_cca(self, win: np.ndarray | None = None) -> dict[str, float]:
        """Compute Canonical Correlation Analysis (CCA) score on Oz for target frequencies."""
        if win is None:
            win = self.get_window(seconds=2.0, clean=True)
        n = win.shape[1]
        if n < 125:
            return {f"{f:.2f}": 0.0 for f in SSVEP_FREQS}

        # Use Oz + C3 + Fp1 weighted occipital matrix for multi-channel spatial CCA
        X = win[[3, 2]].T  # (N, 2)
        X = X - X.mean(axis=0, keepdims=True)
        t = np.arange(n, dtype=np.float64) / self.fs

        scores: dict[str, float] = {}
        qx, _ = np.linalg.qr(X, mode="reduced")
        for f0 in SSVEP_FREQS:
            Y = np.column_stack([
                np.sin(2.0 * np.pi * f0 * t),
                np.cos(2.0 * np.pi * f0 * t),
                np.sin(4.0 * np.pi * f0 * t),
                np.cos(4.0 * np.pi * f0 * t),
            ])
            qy, _ = np.linalg.qr(Y, mode="reduced")
            # Largest singular value of Qx^T Qy is max canonical correlation
            s_vals = np.linalg.svd(qx.T @ qy, compute_uv=False)
            scores[f"{f0:g}"] = round(float(s_vals[0]) if len(s_vals) else 0.0, 3)
        return scores

    def lock_baseline_from_frames(self, frames: list[dict[str, Any]], duration_s: float) -> BaselineStats:
        """Compute mean/std per channel/band + biometric & IMU offsets after 30s/60s fixation."""
        with self.lock:
            ch_mean: dict[str, dict[str, float]] = {c: {} for c in EEG_CHANNELS}
            ch_std: dict[str, dict[str, float]] = {c: {} for c in EEG_CHANNELS}
            for c in EEG_CHANNELS:
                for b_key, *_ in BAND_DEFS:
                    vals = [f["bands"][c][b_key] for f in frames if c in f.get("bands", {})]
                    if vals:
                        ch_mean[c][b_key] = round(float(np.mean(vals)), 3)
                        ch_std[c][b_key] = round(max(0.5, float(np.std(vals))), 3)

            self.baseline = BaselineStats(
                calibrated=True,
                duration_s=duration_s,
                timestamp=time.time(),
                ch_band_mean=ch_mean,
                ch_band_std=ch_std,
                gsr_baseline_pct=round(self.latest_gsr_pct, 2),
                gsr_baseline_us=round(self.latest_gsr_us, 2),
                temp_baseline_c=round(self.latest_temp_c, 2),
                hr_baseline_bpm=round(self.latest_hr_bpm, 1),
                imu_roll_offset=round(self.latest_roll, 2),
                imu_pitch_offset=round(self.latest_pitch, 2),
                imu_yaw_offset=round(self.latest_yaw, 2),
                head_stillness_g=round(
                    float(np.mean([f.get("motion_g", 0.02) for f in frames])) if frames else 0.02,
                    3,
                ),
            )
            return self.baseline
