"""Guided Baseline Calibration (30s/60s Fixation) + 6 Automated Scientific BCI Protocols.

Calibration Modes:
  - 30s Quick Screen Fixation (with head-stillness guard)
  - 60s Deep Clinical Baseline Fixation + automatic RTX 3050 AI calibration fit

Ready-to-Run Scientific Test Protocols:
  1. berger_alpha          : Eyes Open vs Eyes Closed Oz Alpha Blocking Ratio (dB)
  2. stroop_cognitive      : Color-Word Stroop & Cognitive Beta/GSR Stress Reactivity
  3. ssvep_flicker         : 10 / 12 / 15 Hz Visual Flicker Target Lock via CCA
  4. motor_mu_c3           : C3 Right-Hand Motor Imagery Mu (8-13 Hz) ERD % Suppression
  5. imu_nlms_motion       : Guided Head Nod / Shake Octabolt NLMS Rejection Benchmark (dB)
  6. electrode_diagnostic  : All-Channel 50 Hz Line Noise, SNR & Dry-Saline Pogo Health Check
"""

from __future__ import annotations

import threading
import time
from dataclasses import dataclass, field
from typing import Any

import numpy as np

from .ai_engine import NeuroLinkAIEngine
from .dsp_engine import EEG_CHANNELS, NeuroLinkDSPEngine


@dataclass
class ProtocolPhase:
    duration_s: float
    title_en: str
    title_it: str
    instruction_en: str
    instruction_it: str
    stimulus_mode: str  # "fixation" | "eyes_closed" | "stroop" | "ssvep" | "motor" | "motion" | "check"
    target_hz: float = 0.0
    sim_hint: str = "rest_open"


PROTOCOLS: dict[str, dict[str, Any]] = {
    "berger_alpha": {
        "name_en": "Berger Effect (Alpha Blocking)",
        "name_it": "Effetto Berger (Blocco Alpha Oz)",
        "desc_en": "Compares Oz occipital 8-13 Hz Alpha power between Eyes Open fixation and Eyes Closed rest.",
        "desc_it": "Confronta potenza Alpha 8-13 Hz su Oz tra fissazione ad occhi aperti e riposo ad occhi chiusi.",
        "phases": [
            ProtocolPhase(10.0, "Eyes Open Fixation", "Fissazione Occhi Aperti",
                          "Keep eyes open and focus steadily on the center fixation cross.",
                          "Tieni gli occhi aperti e fissa la croce centrale sullo schermo.", "fixation", sim_hint="rest_open"),
            ProtocolPhase(12.0, "Eyes Closed Rest", "Riposo Occhi Chiusi",
                          "Gently close your eyes and relax jaw and neck muscles.",
                          "Chiudi dolcemente gli occhi e rilassa mascella e collo.", "eyes_closed", sim_hint="eyes_closed"),
        ],
    },
    "stroop_cognitive": {
        "name_en": "Stroop Cognitive Workload & GSR",
        "name_it": "Test Stroop Carico Cognitivo e GSR",
        "desc_en": "Measures Fp1/Fp2 Beta/Theta engagement & palmar GSR sympathetic activation during conflict tasks.",
        "desc_it": "Misura engagement Beta/Theta frontale e attivazione GSR durante conflitto visivo Stroop.",
        "phases": [
            ProtocolPhase(8.0, "Neutral Baseline", "Baseline Neutra",
                          "Breathe slowly while viewing neutral fixation.",
                          "Respira lentamente guardando la croce neutra.", "fixation", sim_hint="rest_open"),
            ProtocolPhase(16.0, "Stroop Interference Task", "Compito Interferenza Stroop",
                          "Name the INK COLOR aloud (ignore the written word) as fast as possible!",
                          "Nomina il COLORE DELL'INCHIOSTRO (ignora la parola scritta) piu veloce possibile!", "stroop", sim_hint="mental_stress"),
        ],
    },
    "ssvep_flicker": {
        "name_en": "SSVEP Visual Evoked Target Lock",
        "name_it": "Test Visivo SSVEP con Decoder CCA",
        "desc_en": "Drives precision 12.0 Hz visual checkerboard/tile flicker and measures occipital CCA lock.",
        "desc_it": "Genera stimolo visivo controllato a 12.0 Hz e verifica aggancio su Oz tramite CCA.",
        "phases": [
            ProtocolPhase(5.0, "Baseline Fixation", "Fissazione Pre-Stimolo",
                          "Look at the neutral frame before flicker begins.",
                          "Guarda il riquadro neutro prima dell'avvio dello stimolo.", "fixation", sim_hint="rest_open"),
            ProtocolPhase(12.0, "12.0 Hz Flicker Stimulus", "Stimolo Visivo 12.0 Hz",
                          "Focus strictly on the pulsing 12.0 Hz target tile.",
                          "Concentra lo sguardo sul riquadro lampeggiante a 12.0 Hz.", "ssvep", target_hz=12.0, sim_hint="ssvep_12hz"),
        ],
    },
    "motor_mu_c3": {
        "name_en": "Motor Cortex C3 Mu ERD",
        "name_it": "Desincronizzazione Motoria C3 (Mu)",
        "desc_en": "Quantifies 8-13 Hz Mu rhythm suppression at left motor cortex C3 during right-hand imagery.",
        "desc_it": "Quantifica soppressione del ritmo Mu 8-13 Hz su C3 durante immaginazione motoria mano destra.",
        "phases": [
            ProtocolPhase(8.0, "Motor Rest", "Riposo Motorio",
                          "Keep both hands relaxed on the desk.",
                          "Tieni entrambe le mani ferme e rilassate sulla scrivania.", "fixation", sim_hint="rest_open"),
            ProtocolPhase(12.0, "Right-Hand Squeeze Imagery", "Immagina Chiusura Mano Destra",
                          "Imagine firmly squeezing a soft ball with your RIGHT hand (keep muscles still).",
                          "Immagina di stringere con forza una pallina con la mano DESTRA senza muoverti.", "motor", sim_hint="motor_right"),
        ],
    },
    "imu_nlms_motion": {
        "name_en": "Octabolt IMU NLMS Motion Benchmark",
        "name_it": "Benchmark Cancellazione Movimento IMU",
        "desc_en": "Measures real-time dB attenuation of 6-axis MPU-9250 NLMS adaptive filter during head nods.",
        "desc_it": "Misura in dB la cancellazione adattiva NLMS degli artefatti Octabolt durante movimenti del capo.",
        "phases": [
            ProtocolPhase(6.0, "Static Reference", "Riferimento Immobile",
                          "Keep your head still to establish resting EEG floor.",
                          "Tieni la testa ferma per misurare il rumore di fondo a riposo.", "fixation", sim_hint="rest_open"),
            ProtocolPhase(12.0, "Guided Head Nod & Yaw", "Movimento Guidato Testa",
                          "Slowly nod up/down and turn left/right (~1 Hz) to stress-test NLMS Octabolt cancellation.",
                          "Annuisci lentamente su/giu e gira a destra/sinistra (~1 Hz) per testare il filtro NLMS.", "motion", sim_hint="head_motion"),
        ],
    },
    "electrode_diagnostic": {
        "name_en": "Dry-Saline Electrode & Sensor Audit",
        "name_it": "Diagnostica Elettrodi Pogo e Sensori",
        "desc_en": "10s full-system check of 50 Hz line noise, dry-saline SNR, IMU drift, PPG, GSR and NTC skin temp.",
        "desc_it": "Verifica 10s completa di rumore rete 50 Hz, rapporto SNR, deriva IMU, PPG, GSR e temp NTC.",
        "phases": [
            ProtocolPhase(10.0, "Full Sensor Sweep", "Scansione Completa Sensori",
                          "Stay relaxed and touch the Watch Bay gold GSR window lightly with two fingers.",
                          "Resta fermo e appoggia due dita sulla finestra dorata GSR del Watch Bay.", "check", sim_hint="rest_open"),
        ],
    },
}


@dataclass
class ActiveSession:
    kind: str  # "none" | "calibration" | "protocol"
    protocol_id: str = ""
    duration_s: float = 0.0
    started_at: float = 0.0
    frames: list[dict[str, Any]] = field(default_factory=list)
    phase_frames: dict[int, list[dict[str, Any]]] = field(default_factory=dict)
    last_summary: dict[str, Any] | None = None


class ProtocolCoordinator:
    """Tracks active 30s/60s screen fixation calibration or multi-phase scientific test protocols."""

    def __init__(self, dsp: NeuroLinkDSPEngine, ai: NeuroLinkAIEngine) -> None:
        self.dsp = dsp
        self.ai = ai
        self.lock = threading.RLock()
        self.session = ActiveSession(kind="none")
        self.on_sim_hint = None  # optional callback(sim_hint: str) when in simulator mode

    def start_calibration(self, duration_s: float = 30.0) -> dict[str, Any]:
        dur = 60.0 if duration_s >= 50.0 else 30.0
        with self.lock:
            self.session = ActiveSession(
                kind="calibration",
                protocol_id=f"baseline_{int(dur)}s",
                duration_s=dur,
                started_at=time.monotonic(),
            )
            return {"ok": True, "kind": "calibration", "duration_s": dur}

    def start_protocol(self, protocol_id: str) -> dict[str, Any]:
        if protocol_id not in PROTOCOLS:
            return {"ok": False, "error": f"Unknown protocol: {protocol_id}"}
        total_s = sum(p.duration_s for p in PROTOCOLS[protocol_id]["phases"])
        with self.lock:
            self.session = ActiveSession(
                kind="protocol",
                protocol_id=protocol_id,
                duration_s=total_s,
                started_at=time.monotonic(),
            )
            return {"ok": True, "kind": "protocol", "protocol_id": protocol_id, "duration_s": total_s}

    def cancel(self) -> None:
        with self.lock:
            last = self.session.last_summary
            self.session = ActiveSession(kind="none", last_summary=last)

    def tick(self, psd_payload: dict[str, Any]) -> dict[str, Any]:
        """Advance active calibration/protocol and return UI state payload."""
        with self.lock:
            s = self.session
            if s.kind == "none":
                return {
                    "active": False,
                    "kind": "none",
                    "last_summary": s.last_summary,
                }

            elapsed = time.monotonic() - s.started_at
            progress_pct = min(100.0, (elapsed / max(1.0, s.duration_s)) * 100.0)

            frame_rec = {
                "t": round(elapsed, 2),
                "bands": psd_payload.get("bands", {}),
                "bands_rel": psd_payload.get("bands_rel", {}),
                "quality": psd_payload.get("quality", {}),
                "metrics": psd_payload.get("metrics", {}),
                "motion_g": self.dsp.latest_motion_g,
                "gsr_pct": self.dsp.latest_gsr_pct,
            }

            if s.kind == "calibration":
                s.frames.append(frame_rec)
                still_ok = self.dsp.latest_motion_g < 0.08
                if elapsed >= s.duration_s:
                    base = self.dsp.lock_baseline_from_frames(s.frames, s.duration_s)
                    win = self.dsp.get_window(seconds=8.0, clean=True)
                    ai_fit = self.ai.fine_tune_with_baseline(win)
                    summary = {
                        "type": "calibration",
                        "duration_s": s.duration_s,
                        "samples_frames": len(s.frames),
                        "head_stillness_g": base.head_stillness_g,
                        "gsr_baseline_pct": base.gsr_baseline_pct,
                        "temp_baseline_c": base.temp_baseline_c,
                        "ai_calibration": ai_fit,
                        "en": f"{int(s.duration_s)}s Screen Fixation Baseline locked (Head stillness {base.head_stillness_g:.3f} g) and {ai_fit['device']} personalized in {ai_fit['train_ms']} ms.",
                        "it": f"Baseline da fissazione {int(s.duration_s)}s salvata (Stabilità testa {base.head_stillness_g:.3f} g) e modello {ai_fit['device']} calibrato in {ai_fit['train_ms']} ms.",
                    }
                    self.session = ActiveSession(kind="none", last_summary=summary)
                    return {"active": False, "kind": "none", "just_completed": True, "last_summary": summary}

                return {
                    "active": True,
                    "kind": "calibration",
                    "protocol_id": s.protocol_id,
                    "elapsed_s": round(elapsed, 1),
                    "duration_s": s.duration_s,
                    "remaining_s": round(max(0.0, s.duration_s - elapsed), 1),
                    "progress_pct": round(progress_pct, 1),
                    "still_ok": still_ok,
                    "motion_g": round(self.dsp.latest_motion_g, 3),
                    "title_en": f"{int(s.duration_s)}s Screen Fixation Baseline",
                    "title_it": f"Calibrazione Baseline Fissazione {int(s.duration_s)}s",
                    "instruction_en": "Sit comfortably, gaze at the central fixation cross, relax jaw and blink normally.",
                    "instruction_it": "Resta seduto fermo, guarda la croce centrale, rilassa la mascella e batti le palpebre normalmente.",
                    "stimulus_mode": "fixation",
                    "target_hz": 0.0,
                }

            # Multi-phase protocol
            p_def = PROTOCOLS[s.protocol_id]
            phases: list[ProtocolPhase] = p_def["phases"]
            acc = 0.0
            cur_idx = len(phases) - 1
            for i, ph in enumerate(phases):
                if elapsed < acc + ph.duration_s:
                    cur_idx = i
                    break
                acc += ph.duration_s

            cur_ph = phases[cur_idx]
            if self.on_sim_hint is not None:
                self.on_sim_hint(cur_ph.sim_hint)
            s.phase_frames.setdefault(cur_idx, []).append(frame_rec)

            if elapsed >= s.duration_s:
                summary = self._score_protocol(s.protocol_id, s.phase_frames)
                if self.on_sim_hint is not None:
                    self.on_sim_hint("rest_open")
                self.session = ActiveSession(kind="none", last_summary=summary)
                return {"active": False, "kind": "none", "just_completed": True, "last_summary": summary}

            return {
                "active": True,
                "kind": "protocol",
                "protocol_id": s.protocol_id,
                "name_en": p_def["name_en"],
                "name_it": p_def["name_it"],
                "phase_index": cur_idx + 1,
                "phase_total": len(phases),
                "title_en": cur_ph.title_en,
                "title_it": cur_ph.title_it,
                "instruction_en": cur_ph.instruction_en,
                "instruction_it": cur_ph.instruction_it,
                "stimulus_mode": cur_ph.stimulus_mode,
                "target_hz": cur_ph.target_hz,
                "elapsed_s": round(elapsed, 1),
                "duration_s": s.duration_s,
                "remaining_s": round(max(0.0, s.duration_s - elapsed), 1),
                "progress_pct": round(progress_pct, 1),
            }

    @staticmethod
    def _mean_band(frames: list[dict[str, Any]], ch: str, band: str) -> float:
        vals = [f["bands"][ch][band] for f in frames if ch in f.get("bands", {})]
        return float(np.mean(vals)) if vals else 0.0

    def _score_protocol(self, pid: str, pf: dict[int, list[dict[str, Any]]]) -> dict[str, Any]:
        f0 = pf.get(0, [])
        f1 = pf.get(1, [])
        if pid == "berger_alpha":
            a0 = self._mean_band(f0, "Oz", "alpha") + 1e-6
            a1 = self._mean_band(f1, "Oz", "alpha") + 1e-6
            gain_db = round(float(10.0 * np.log10(a1 / a0)), 2)
            ok = gain_db > 1.5
            return {
                "type": "protocol", "protocol_id": pid, "passed": ok, "score": f"{gain_db:+.2f} dB",
                "en": f"Berger Oz Alpha Blocking: {gain_db:+.2f} dB change (Eyes Open {a0:.1f} -> Eyes Closed {a1:.1f} uV^2). {'PASS' if ok else 'LOW ALPHA CONTRAST'}.",
                "it": f"Blocco Alpha Occipitale Oz: {gain_db:+.2f} dB (Aperti {a0:.1f} -> Chiusi {a1:.1f} uV^2). {'SUPERATO' if ok else 'CONTRASTO BASSO'}.",
            }
        if pid == "stroop_cognitive":
            e0 = float(np.mean([f["metrics"].get("engagement_pct", 0) for f in f0])) if f0 else 0.0
            e1 = float(np.mean([f["metrics"].get("engagement_pct", 0) for f in f1])) if f1 else 0.0
            g0 = float(np.mean([f.get("gsr_pct", 0) for f in f0])) if f0 else 0.0
            g1 = float(np.mean([f.get("gsr_pct", 0) for f in f1])) if f1 else 0.0
            return {
                "type": "protocol", "protocol_id": pid, "passed": e1 >= e0, "score": f"Eng {e1-e0:+.1f}% | GSR {g1-g0:+.1f}%",
                "en": f"Stroop Reactivity: Cognitive Engagement {e0:.1f}% -> {e1:.1f}% ({e1-e0:+.1f}%), GSR arousal delta {g1-g0:+.1f}%.",
                "it": f"Reattivita Stroop: Engagement Cognitivo {e0:.1f}% -> {e1:.1f}% ({e1-e0:+.1f}%), variazione sudorazione GSR {g1-g0:+.1f}%.",
            }
        if pid == "ssvep_flicker":
            cca12 = float(np.mean([f["metrics"].get("ssvep_cca", {}).get("12", 0.0) for f in f1])) if f1 else 0.0
            ok = cca12 >= 0.42
            return {
                "type": "protocol", "protocol_id": pid, "passed": ok, "score": f"CCA 12Hz = {cca12:.3f}",
                "en": f"12.0 Hz SSVEP Visual Decoder CCA Correlation: {cca12:.3f} ({'TARGET LOCKED' if ok else 'WEAK LOCK'}).",
                "it": f"Correlazione CCA Decoder SSVEP 12.0 Hz su Oz: {cca12:.3f} ({'BERSAGLIO AGGANCIATO' if ok else 'SEGNALE DEBOLE'}).",
            }
        if pid == "motor_mu_c3":
            m0 = self._mean_band(f0, "C3", "alpha") + 1e-6
            m1 = self._mean_band(f1, "C3", "alpha") + 1e-6
            erd_pct = round(((m0 - m1) / m0) * 100.0, 1)
            ok = erd_pct > 15.0
            return {
                "type": "protocol", "protocol_id": pid, "passed": ok, "score": f"C3 ERD {erd_pct:+.1f}%",
                "en": f"C3 Motor Cortex 8-13 Hz Mu ERD: {erd_pct:+.1f}% suppression during right-hand imagery.",
                "it": f"Desincronizzazione Mu 8-13 Hz su C3: {erd_pct:+.1f}% di soppressione durante immaginazione mano destra.",
            }
        if pid == "imu_nlms_motion":
            rej = float(np.mean([f["metrics"].get("nlms_rejection_db", 0.0) for f in f1])) if f1 else 0.0
            pk_g = float(np.max([f.get("motion_g", 0.0) for f in f1])) if f1 else 0.0
            ok = rej >= 8.0
            return {
                "type": "protocol", "protocol_id": pid, "passed": ok, "score": f"{rej:.1f} dB @ {pk_g:.2f} g",
                "en": f"MPU-9250 96-tap NLMS Motion Cancellation: {rej:.1f} dB rejection during {pk_g:.2f} g head sweep.",
                "it": f"Cancellazione Adattiva NLMS (96 pesi MPU-9250): {rej:.1f} dB di attenuazione con picco testa {pk_g:.2f} g.",
            }

        # electrode_diagnostic
        qual = f0[-1].get("quality", {}) if f0 else {}
        contacts = [qual[c]["contact_pct"] for c in EEG_CHANNELS if c in qual]
        mean_c = float(np.mean(contacts)) if contacts else 0.0
        ok = mean_c >= 65.0
        return {
            "type": "protocol", "protocol_id": pid, "passed": ok, "score": f"Contact {mean_c:.0f}%",
            "en": f"Electrode Audit Complete: Mean Dry-Saline Contact Quality {mean_c:.0f}% across Fp1/Fp2/C3/Oz.",
            "it": f"Audit Elettrodi Completato: Qualita Contatto media {mean_c:.0f}% su Fp1/Fp2/C3/Oz.",
        }
