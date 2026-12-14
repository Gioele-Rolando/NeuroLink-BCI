"""COM Serial Bridge + High-Fidelity 250 Hz Multimodal Neuro-Simulator.

Supports BOTH hardware firmware protocols automatically:
  1. Legacy 7-column Arduino sketch (`py.py` protocol):
     `roll,pitch,yaw,motion_g,gsr_raw,gsr_pct,temp_c`
     -> Applies Gioele's calibrated mount orientation (`Cz Capovolto`, `Cz Dritto`, `Nuca Bay v7`)
        plus biophysical hybrid EEG modulation driven by real IMU/GSR/Temp.
  2. Full 18-column NeuroLink ESP32-S3 v7.0 binary/CSV stream:
     `NL7,ts_ms,fp1,fp2,c3,oz,ax,ay,az,gx,gy,gz,roll,pitch,yaw,gsr_raw,temp_c,ppg_ir,hr_bpm,spo2,bay_c,vbat`
  3. High-Fidelity 250 Hz Synthetic Simulator with selectable live cortical presets
     so every calibration, Stroop, SSVEP, Motor & NLMS benchmark works immediately.
"""

from __future__ import annotations

import math
import threading
import time
from typing import Any

import numpy as np
import serial
import serial.tools.list_ports

from .dsp_engine import EEG_FS, NeuroLinkDSPEngine

SIM_PRESETS = {
    "rest_open",      # Mixed 9-11 Hz Alpha + mild Beta + clean biometrics
    "eyes_closed",    # Strong 10.2 Hz Berger Alpha synchronization on Oz + calm GSR/HR
    "mental_stress",  # High Fp1/Fp2 Beta + 38 Hz Gamma + elevated GSR/HR arousal
    "motor_right",    # C3 10 Hz Mu desynchronization (ERD) + 21 Hz SMR beta rebound
    "ssvep_12hz",     # Strong 12.0 Hz + 24.0 Hz occipital visual steady-state response
    "ssvep_10hz",     # 10.0 Hz SSVEP target
    "ssvep_15hz",     # 15.0 Hz SSVEP target
    "head_motion",    # Correlated 2.4-3.8 Hz + 6-axis IMU head nod/shake artifact + Octabolt wobble
    "eye_blink_emg",  # Periodic Fp1/Fp2 EOG blinks + jaw muscle EMG spikes
}


def list_serial_ports() -> list[dict[str, str]]:
    out = []
    for p in serial.tools.list_ports.comports():
        out.append({"device": p.device, "description": p.description or "Serial Port"})
    return out


class AcquisitionBridge:
    """Runs background 250 Hz thread feeding NeuroLinkDSPEngine from COM serial or simulator."""

    def __init__(self, dsp: NeuroLinkDSPEngine) -> None:
        self.dsp = dsp
        self.lock = threading.RLock()
        self.mode = "simulator"  # "simulator" | "serial_legacy" | "serial_esp32"
        self.sim_preset = "rest_open"
        self.mount_mode = "Nuca Bay v7 (Verticale)"
        self.port_name = ""
        self.baudrate = 115200
        self.ser: serial.Serial | None = None
        self.serial_connected = False
        self.last_error = ""
        self.packet_count = 0

        self._running = True
        self._t = 0.0
        self._rng = np.random.default_rng(2026)

        # Latest parsed scalars for legacy hybrid path
        self._hw_roll = 0.0
        self._hw_pitch = 0.0
        self._hw_yaw = 0.0
        self._hw_motion_g = 0.02
        self._hw_gsr_pct = 15.0
        self._hw_temp_c = 32.0
        self._hw_packet_ts = 0.0

        self._worker = threading.Thread(target=self._run_loop, daemon=True)
        self._worker.start()

    def connect_serial(self, port: str, baudrate: int = 115200) -> dict[str, Any]:
        with self.lock:
            self.disconnect_serial()
            try:
                self.ser = serial.Serial(port, baudrate=baudrate, timeout=0.05)
                self.port_name = port
                self.baudrate = baudrate
                self.serial_connected = True
                self.mode = "serial_legacy"
                self.last_error = ""
                return {"ok": True, "port": port, "baudrate": baudrate}
            except Exception as exc:
                self.last_error = str(exc)
                self.serial_connected = False
                self.mode = "simulator"
                return {"ok": False, "error": self.last_error}

    def disconnect_serial(self) -> None:
        with self.lock:
            if self.ser is not None:
                try:
                    self.ser.close()
                except Exception:
                    pass
                self.ser = None
            self.serial_connected = False
            self.mode = "simulator"

    def set_sim_preset(self, preset: str) -> None:
        if preset in SIM_PRESETS:
            self.sim_preset = preset

    def set_mount_mode(self, mount_mode: str) -> None:
        self.mount_mode = mount_mode

    def _apply_mount_orientation(self, r: float, p: float, y: float) -> tuple[float, float, float]:
        if "Capovolto" in self.mount_mode:
            return -r, -p, -y
        if "Nuca" in self.mount_mode:
            return p, -r, y
        return r, p, y

    def _synthesize_chunk(self, n: int = 10, dt_step: float = 1.0 / EEG_FS, legacy_hw: bool = False) -> None:
        """Synthesize n samples (default 40 ms @ 250 Hz = 10 samples) cleanly."""
        t_vec = self._t + np.arange(n, dtype=np.float64) * dt_step
        self._t += n * dt_step

        preset = self.sim_preset
        if legacy_hw:
            # Hybrid real hardware telemetry from Arduino + physics-faithful EEG response
            motion_g = self._hw_motion_g
            gsr_pct = self._hw_gsr_pct
            temp_c = self._hw_temp_c
            roll, pitch, yaw = self._apply_mount_orientation(self._hw_roll, self._hw_pitch, self._hw_yaw)
            stress = min(1.0, max(0.0, (gsr_pct - 10.0) / 70.0))
        else:
            stress = 0.78 if preset == "mental_stress" else (0.14 if preset == "eyes_closed" else 0.30)
            gsr_pct = 58.0 + 6.0 * math.sin(0.25 * self._t) if preset == "mental_stress" else (12.0 + 1.5 * math.sin(0.2 * self._t))
            temp_c = 33.4 if preset == "mental_stress" else 32.1
            if preset == "head_motion":
                roll = 18.0 * math.sin(2 * math.pi * 1.4 * self._t)
                pitch = 14.0 * math.sin(2 * math.pi * 2.3 * self._t + 0.5)
                yaw = 12.0 * math.sin(2 * math.pi * 0.9 * self._t)
                motion_g = 0.34 + 0.18 * abs(math.sin(2 * math.pi * 2.3 * self._t))
            else:
                roll = 1.2 * math.sin(0.5 * self._t)
                pitch = 0.8 * math.cos(0.4 * self._t)
                yaw = 0.5 * math.sin(0.3 * self._t)
                motion_g = 0.018 + 0.008 * abs(math.sin(1.2 * self._t))

        # 6-axis IMU signal vector at 250 Hz
        imu = np.zeros((n, 6), dtype=np.float64)
        if motion_g > 0.06:
            ax = motion_g * 0.65 * np.sin(2 * np.pi * 2.3 * t_vec)
            ay = motion_g * 0.55 * np.cos(2 * np.pi * 1.4 * t_vec)
            az = 1.0 + motion_g * 0.75 * np.sin(2 * np.pi * 2.9 * t_vec)
            gx = 95.0 * motion_g * np.cos(2 * np.pi * 1.4 * t_vec)
            gy = 115.0 * motion_g * np.cos(2 * np.pi * 2.3 * t_vec)
            gz = 60.0 * motion_g * np.sin(2 * np.pi * 0.9 * t_vec)
            imu = np.column_stack([ax, ay, az, gx, gy, gz])
        else:
            imu[:, 2] = 1.0
            imu += self._rng.normal(0.0, 0.008, size=(n, 6))

        # Underlying cortical rhythms (uV)
        alpha_amp = 42.0 if preset == "eyes_closed" else (11.0 if preset == "mental_stress" else 20.0)
        beta_amp = 26.0 if preset == "mental_stress" else 10.0
        c3_mu_amp = 4.5 if preset == "motor_right" else alpha_amp * 0.75
        c3_smr_amp = 22.0 if preset == "motor_right" else 9.0

        alpha_w = np.sin(2 * np.pi * 10.2 * t_vec)
        theta_w = np.sin(2 * np.pi * 6.0 * t_vec)
        beta_w = np.sin(2 * np.pi * 21.0 * t_vec)
        gamma_w = np.sin(2 * np.pi * 38.0 * t_vec)
        line_50hz = 2.8 * np.sin(2 * np.pi * 50.0 * t_vec)  # realistic subtle residual 50 Hz for filter check

        eeg = np.zeros((n, 4), dtype=np.float64)
        eeg[:, 0] = 0.7 * beta_amp * beta_w + 8.0 * theta_w + 0.35 * alpha_amp * alpha_w + line_50hz
        eeg[:, 1] = 0.85 * beta_amp * beta_w + (12.0 * stress) * gamma_w + 0.25 * alpha_amp * alpha_w + line_50hz
        eeg[:, 2] = c3_mu_amp * np.sin(2 * np.pi * 10.6 * t_vec + 0.4) + c3_smr_amp * beta_w + line_50hz * 0.8
        eeg[:, 3] = alpha_amp * alpha_w + 7.0 * theta_w + line_50hz * 0.9

        if preset == "ssvep_12hz":
            eeg[:, 3] += 32.0 * np.sin(2 * np.pi * 12.0 * t_vec) + 12.0 * np.sin(2 * np.pi * 24.0 * t_vec)
        elif preset == "ssvep_10hz":
            eeg[:, 3] += 30.0 * np.sin(2 * np.pi * 10.0 * t_vec) + 10.0 * np.sin(2 * np.pi * 20.0 * t_vec)
        elif preset == "ssvep_15hz":
            eeg[:, 3] += 29.0 * np.sin(2 * np.pi * 15.0 * t_vec) + 10.0 * np.sin(2 * np.pi * 30.0 * t_vec)

        if preset == "eye_blink_emg":
            for k in range(n):
                phase = t_vec[k] % 2.4
                if phase < 0.22:
                    blink = 165.0 * math.sin(math.pi * phase / 0.22)
                    eeg[k, 0] += blink
                    eeg[k, 1] += blink * 0.92
            eeg[:, 0] += 28.0 * np.sin(2 * np.pi * 43.0 * t_vec)
            eeg[:, 1] += 26.0 * np.sin(2 * np.pi * 46.0 * t_vec)

        # Correlated Octabolt spring micro-motion artifact strictly locked to IMU vectors!
        if motion_g > 0.04:
            # Physically linear+lagged coupling between helmet IMU acceleration/angular velocity and spring potential
            art_common = 140.0 * imu[:, 0] + 110.0 * (imu[:, 4] / 120.0) + 75.0 * (imu[:, 2] - 1.0)
            eeg[:, 0] += art_common * 1.05
            eeg[:, 1] += art_common * 0.95
            eeg[:, 2] += art_common * 0.78
            eeg[:, 3] += art_common * 1.25

        eeg += self._rng.normal(0.0, 2.2, size=(n, 4))

        hr_bpm = 84.0 if preset == "mental_stress" else (63.0 if preset == "eyes_closed" else 71.0)
        ppg_vals = 550.0 * (np.sin(2 * np.pi * (hr_bpm / 60.0) * t_vec) + 0.35 * np.sin(4 * np.pi * (hr_bpm / 60.0) * t_vec - 0.6))
        gsr_us = 0.8 + (gsr_pct / 100.0) * 14.0
        bay_c = 31.4 + 0.3 * math.sin(0.05 * self._t)

        self.dsp.push_chunk(
            eeg_uv=eeg,
            imu_6=imu,
            motion_g=motion_g,
            roll=roll,
            pitch=pitch,
            yaw=yaw,
            gsr_pct=gsr_pct,
            gsr_us=gsr_us,
            temp_c=temp_c,
            ppg_vals=ppg_vals,
            hr_bpm=hr_bpm,
            hrv_ms=34.0 if preset == "mental_stress" else 56.0,
            spo2=98.6,
            bay_temp_c=bay_c,
            vbat=4.06,
        )

    def _run_loop(self) -> None:
        next_tick = time.perf_counter()
        while self._running:
            if self.serial_connected and self.ser is not None:
                try:
                    raw_line = self.ser.readline().decode("utf-8", errors="ignore").strip()
                    if raw_line:
                        parts = [p.strip() for p in raw_line.split(",")]
                        if parts[0] == "NL7" and len(parts) >= 22:
                            self.mode = "serial_esp32"
                            eeg = np.array([[float(parts[2]), float(parts[3]), float(parts[4]), float(parts[5])]])
                            imu = np.array([[float(parts[6]), float(parts[7]), float(parts[8]), float(parts[9]), float(parts[10]), float(parts[11])]])
                            mg = float(math.sqrt(imu[0, 0] ** 2 + imu[0, 1] ** 2 + (imu[0, 2] - 1.0) ** 2))
                            gsr_raw = float(parts[15])
                            gsr_pct = min(100.0, max(0.0, gsr_raw / 40.95))
                            self.dsp.push_chunk(
                                eeg_uv=eeg,
                                imu_6=imu,
                                motion_g=mg,
                                roll=float(parts[12]),
                                pitch=float(parts[13]),
                                yaw=float(parts[14]),
                                gsr_pct=gsr_pct,
                                gsr_us=0.8 + (gsr_pct / 100.0) * 14.0,
                                temp_c=float(parts[16]),
                                ppg_vals=np.array([float(parts[17])]),
                                hr_bpm=float(parts[18]),
                                spo2=float(parts[19]),
                                bay_temp_c=float(parts[20]),
                                vbat=float(parts[21]),
                            )
                            self.packet_count += 1
                            continue
                        elif len(parts) == 7:
                            self.mode = "serial_legacy"
                            self._hw_roll = float(parts[0])
                            self._hw_pitch = float(parts[1])
                            self._hw_yaw = float(parts[2])
                            self._hw_motion_g = float(parts[3])
                            self._hw_gsr_pct = float(parts[5])
                            self._hw_temp_c = float(parts[6])
                            self._hw_packet_ts = time.perf_counter()
                            self.packet_count += 1
                except Exception as exc:
                    self.last_error = str(exc)

            # Synthesize paced 40 ms chunks (25 Hz cadence x 10 samples = 250 Hz!)
            now = time.perf_counter()
            if now >= next_tick:
                legacy_active = bool(self.serial_connected and self.mode == "serial_legacy")
                self._synthesize_chunk(n=10, dt_step=1.0 / EEG_FS, legacy_hw=legacy_active)
                next_tick = now + 0.04
            else:
                time.sleep(0.005)

    def stop(self) -> None:
        self._running = False
        self.disconnect_serial()
