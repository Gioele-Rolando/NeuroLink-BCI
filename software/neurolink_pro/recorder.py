"""Scientific CSV + JSON Session Recorder for NeuroLink Pro v7.0."""

from __future__ import annotations

import csv
import json
import threading
import time
from pathlib import Path
from typing import Any

from .dsp_engine import EEG_CHANNELS, NeuroLinkDSPEngine

RECORDINGS_DIR = Path(__file__).resolve().parent / "recordings"
RECORDINGS_DIR.mkdir(parents=True, exist_ok=True)


class SessionRecorder:
    def __init__(self, dsp: NeuroLinkDSPEngine) -> None:
        self.dsp = dsp
        self.lock = threading.RLock()
        self.recording = False
        self.session_name = ""
        self.csv_path: Path | None = None
        self.meta_path: Path | None = None
        self._file = None
        self._writer = None
        self._start_ts = 0.0
        self._frames_written = 0

    def start(self, label: str = "neurolink_session") -> dict[str, Any]:
        with self.lock:
            if self.recording:
                self.stop()
            safe = "".join(c if c.isalnum() or c in "-_" else "_" for c in label).strip("_") or "session"
            stamp = time.strftime("%Y%m%d_%H%M%S")
            self.session_name = f"{stamp}_{safe}"
            self.csv_path = RECORDINGS_DIR / f"{self.session_name}.csv"
            self.meta_path = RECORDINGS_DIR / f"{self.session_name}.json"
            self._file = self.csv_path.open("w", newline="", encoding="utf-8")
            self._writer = csv.writer(self._file)
            self._writer.writerow([
                "t_sec", "sample_idx",
                "fp1_uv", "fp2_uv", "c3_uv", "oz_uv",
                "roll_deg", "pitch_deg", "yaw_deg", "motion_g",
                "gsr_pct", "gsr_us", "temp_skin_c", "hr_bpm", "spo2_pct", "vbat",
                "engagement_pct", "arousal_pct", "nlms_rej_db", "ai_state",
            ])
            self.recording = True
            self._start_ts = time.time()
            self._frames_written = 0
            return {"ok": True, "session": self.session_name, "csv_file": self.csv_path.name}

    def append_tick(self, psd_payload: dict[str, Any], ai_pred: dict[str, Any]) -> None:
        with self.lock:
            if not self.recording or self._writer is None:
                return
            win = self.dsp.get_window(seconds=0.1, clean=True)
            if win.shape[1] == 0:
                return
            latest = win[:, -1]
            m = psd_payload.get("metrics", {})
            self._writer.writerow([
                round(time.time() - self._start_ts, 3),
                self.dsp.sample_count,
                *[round(float(latest[i]), 3) for i in range(len(EEG_CHANNELS))],
                round(self.dsp.latest_roll, 2),
                round(self.dsp.latest_pitch, 2),
                round(self.dsp.latest_yaw, 2),
                round(self.dsp.latest_motion_g, 3),
                round(self.dsp.latest_gsr_pct, 2),
                round(self.dsp.latest_gsr_us, 3),
                round(self.dsp.latest_temp_c, 2),
                round(self.dsp.latest_hr_bpm, 1),
                round(self.dsp.latest_spo2, 1),
                round(self.dsp.latest_vbat, 2),
                m.get("engagement_pct", 0.0),
                m.get("arousal_pct", 0.0),
                m.get("nlms_rejection_db", 0.0),
                ai_pred.get("top_state", ""),
            ])
            self._frames_written += 1

    def stop(self) -> dict[str, Any]:
        with self.lock:
            if not self.recording:
                return {"ok": True, "recording": False}
            if self._file is not None:
                self._file.flush()
                self._file.close()
                self._file = None
            self._writer = None
            self.recording = False
            meta = {
                "session": self.session_name,
                "started_unix": self._start_ts,
                "duration_s": round(time.time() - self._start_ts, 2),
                "rows": self._frames_written,
                "baseline_calibrated": self.dsp.baseline.calibrated,
                "filter_settings": {
                    "hp_hz": self.dsp.settings.hp_hz,
                    "lp_hz": self.dsp.settings.lp_hz,
                    "notch_hz": self.dsp.settings.notch_hz,
                    "imu_nlms_on": self.dsp.settings.imu_nlms_on,
                },
            }
            if self.meta_path is not None:
                self.meta_path.write_text(json.dumps(meta, indent=2), encoding="utf-8")
            return {"ok": True, "recording": False, **meta}
