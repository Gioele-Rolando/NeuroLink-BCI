"""Automated scientific backend, CUDA AI, DSP, and WebSocket verification for NeuroLink Pro v7.0."""

from __future__ import annotations

import os
import sys
import time
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from neurolink_pro.ai_engine import NeuroLinkAIEngine
from neurolink_pro.dsp_engine import EEG_FS, NeuroLinkDSPEngine
from neurolink_pro.protocols import ProtocolCoordinator
from neurolink_pro.serial_bridge import AcquisitionBridge
from neurolink_pro.telemetry_safety import SystemSafetyMonitor


def test_scipy_notch_and_bandpass() -> None:
    dsp = NeuroLinkDSPEngine()
    t = np.arange(500, dtype=np.float64) / EEG_FS
    # Mix clean 10 Hz Alpha (30 uV) + heavy 50 Hz mains interference (80 uV)
    alpha = 30.0 * np.sin(2 * np.pi * 10.0 * t)
    noise50 = 80.0 * np.sin(2 * np.pi * 50.0 * t)
    raw = np.tile(alpha + noise50, (4, 1)).T
    imu = np.zeros((500, 6), dtype=np.float64)
    imu[:, 2] = 1.0
    clean = dsp.push_chunk(raw, imu, 0.01, 0, 0, 0, 15.0, 2.0, 32.0)

    fft_raw = np.abs(np.fft.rfft(raw[250:, 0]))
    fft_cln = np.abs(np.fft.rfft(clean[250:, 0]))
    freqs = np.fft.rfftfreq(250, 1.0 / EEG_FS)
    idx50 = np.argmin(np.abs(freqs - 50.0))
    idx10 = np.argmin(np.abs(freqs - 10.0))
    atten_db = 20.0 * np.log10(fft_raw[idx50] / max(1e-6, fft_cln[idx50]))
    alpha_retain = fft_cln[idx10] / fft_raw[idx10]
    print(f"[PASS] 50 Hz Notch Attenuation = {atten_db:.1f} dB (need >25 dB) | 10 Hz Alpha Retention = {alpha_retain:.2f}")
    assert atten_db > 25.0, f"Low 50 Hz notch attenuation: {atten_db}"
    assert alpha_retain > 0.70, f"Alpha distorted: {alpha_retain}"


def test_imu_nlms_motion_canceller() -> None:
    dsp = NeuroLinkDSPEngine()
    t = np.arange(1500, dtype=np.float64) / EEG_FS  # 6 seconds for full NLMS convergence
    imu = np.zeros((1500, 6), dtype=np.float64)
    imu[:, 0] = 0.45 * np.sin(2 * np.pi * 2.4 * t)
    imu[:, 4] = 85.0 * np.cos(2 * np.pi * 2.4 * t)
    imu[:, 2] = 1.0
    alpha = 20.0 * np.sin(2 * np.pi * 10.2 * t)
    motion_art = 160.0 * imu[:, 0] + 110.0 * (imu[:, 4] / 120.0)
    sig = np.tile(alpha + motion_art, (4, 1)).T
    clean = dsp.push_chunk(sig, imu, 0.45, 5.0, 12.0, 0.0, 18.0, 2.5, 32.1)

    # Compare tail 2 seconds (after NLMS converged) vs alpha ground truth
    tail_raw = sig[1000:, 0]
    tail_cln = clean[1000:, 0]
    tail_ref = alpha[1000:]
    err_before = np.sqrt(np.mean((tail_raw - tail_ref) ** 2))
    err_after = np.sqrt(np.mean((tail_cln - tail_ref) ** 2))
    rej_db = 20.0 * np.log10(err_before / max(1e-6, err_after))
    print(f"[PASS] IMU 96-tap NLMS Motion Cancellation = {rej_db:.1f} dB (err {err_before:.1f} -> {err_after:.1f} uV)")
    assert rej_db > 12.0, f"NLMS rejection too low: {rej_db}"


def test_ssvep_cca_decoder() -> None:
    for target in [10.0, 12.0, 15.0]:
        dsp = NeuroLinkDSPEngine()
        t = np.arange(600, dtype=np.float64) / EEG_FS
        eeg = np.random.default_rng(3).normal(0, 3.0, size=(600, 4))
        eeg[:, 3] += 28.0 * np.sin(2 * np.pi * target * t) + 10.0 * np.sin(4 * np.pi * target * t)
        imu = np.zeros((600, 6), dtype=np.float64); imu[:, 2] = 1.0
        dsp.push_chunk(eeg, imu, 0.01, 0, 0, 0, 15, 2, 32)
        scores = dsp.compute_ssvep_cca()
        best = float(max(scores, key=lambda k: scores[k]))
        print(f"[PASS] CCA SSVEP Target {target} Hz -> Detected {best} Hz (scores={scores})")
        assert abs(best - target) < 0.5, f"Expected {target}, got {best}"


def test_cuda_ai_and_baseline_calibration() -> None:
    ai = NeuroLinkAIEngine()
    print(f"       AI Device: {ai.device_name} | CUDA Available: {torch.cuda.is_available()}")
    t = np.arange(750, dtype=np.float64) / EEG_FS
    rest_win = np.zeros((4, 750), dtype=np.float64)
    rest_win[3] = 35.0 * np.sin(2 * np.pi * 10.2 * t)
    fit = ai.fine_tune_with_baseline(rest_win)
    pred = ai.predict(rest_win[:, -500:], motion_g=0.02, ssvep_max=0.1)
    print(f"[PASS] Online CUDA Baseline Fine-Tune: {fit['train_ms']} ms | Inference: {pred['inference_ms']} ms | Pred: {pred['top_state']} ({pred['confidence_pct']}%)")
    assert fit["train_ms"] < 4000.0
    assert pred["top_state"] in ("calm_alpha", "motor_c3", "focus_beta", "ssvep_lock", "motion_emg")


def test_safety_telemetry_and_protocol_flow() -> None:
    dsp = NeuroLinkDSPEngine()
    ai = NeuroLinkAIEngine()
    mon = SystemSafetyMonitor()
    snap = mon.snapshot(serial_connected=True, skin_temp_c=40.1, bay_temp_c=34.0, lipo_v=3.95, dsp_latency_ms=1.1, ai_latency_ms=2.3)
    codes = [a["code"] for a in snap["safety"]["alerts"]]
    print(f"[PASS] Telemetry i7-12650H RAM={snap['cpu']['ram_total_gb']}GB | RTX 3050={snap['gpu']['temp_c']}C | Alerts={codes}")
    assert "SKIN_THERMAL_HIGH" in codes
    assert snap["cpu"]["ram_total_gb"] > 16.0

    # Fast protocol simulation test
    bridge = AcquisitionBridge(dsp)
    time.sleep(0.35)
    psd = dsp.compute_psd_and_bands()
    rep_en = ai.generate_scientific_report("en", psd, ai.predict(dsp.get_window(2.0)), snap, False)
    rep_it = ai.generate_scientific_report("it", psd, ai.predict(dsp.get_window(2.0)), snap, False)
    bridge.stop()
    assert "\u2014" not in rep_en["text"] and "\u2014" not in rep_it["text"]
    assert "Dominant Neural State" in rep_en["text"] and "Stato Neurale Dominante" in rep_it["text"]
    print("[PASS] Bilingual EN/IT Offline Scientific Report verified cleanly.")


if __name__ == "__main__":
    test_scipy_notch_and_bandpass()
    test_imu_nlms_motion_canceller()
    test_ssvep_cca_decoder()
    test_cuda_ai_and_baseline_calibration()
    test_safety_telemetry_and_protocol_flow()
    print("\nALL_NEUROLINK_PRO_SCIENTIFIC_TESTS_PASSED")
