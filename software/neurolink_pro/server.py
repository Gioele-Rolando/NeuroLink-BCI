"""FastAPI + WebSocket server for NeuroLink BCI Pro v7.0 Scientific Workbench."""

from __future__ import annotations

import asyncio
import json
import time
from pathlib import Path
from typing import Any

import numpy as np
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import FileResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel

from .ai_engine import NeuroLinkAIEngine
from .dsp_engine import EEG_CHANNELS, NeuroLinkDSPEngine
from .protocols import PROTOCOLS, ProtocolCoordinator
from .recorder import SessionRecorder
from .serial_bridge import AcquisitionBridge, list_serial_ports
from .telemetry_safety import SystemSafetyMonitor

STATIC_DIR = Path(__file__).resolve().parent / "static"

dsp = NeuroLinkDSPEngine()
ai = NeuroLinkAIEngine()
bridge = AcquisitionBridge(dsp)
safety_mon = SystemSafetyMonitor()
coordinator = ProtocolCoordinator(dsp, ai)
coordinator.on_sim_hint = bridge.set_sim_preset
recorder = SessionRecorder(dsp)

app = FastAPI(title="NeuroLink BCI Pro v7.0", version="7.0.0")
app.mount("/static", StaticFiles(directory=str(STATIC_DIR)), name="static")

_clients: set[WebSocket] = set()
_last_psd: dict[str, Any] = {}
_last_ai: dict[str, Any] = {}
_last_safety: dict[str, Any] = {}


class SerialConnectReq(BaseModel):
    port: str
    baudrate: int = 115200


class SimPresetReq(BaseModel):
    preset: str


class MountReq(BaseModel):
    mount_mode: str


class FilterReq(BaseModel):
    hp_hz: float | None = None
    lp_hz: float | None = None
    notch_hz: float | None = None
    imu_nlms_on: bool | None = None
    motion_gate_g: float | None = None


class CalibrationReq(BaseModel):
    duration_s: float = 30.0


class ProtocolReq(BaseModel):
    protocol_id: str


class ReportReq(BaseModel):
    lang: str = "en"
    groq_api_key: str | None = None


class RecordReq(BaseModel):
    label: str = "neurolink_session"


@app.get("/")
def root_page() -> FileResponse:
    return FileResponse(str(STATIC_DIR / "index.html"))


@app.get("/api/health")
def health() -> dict[str, Any]:
    return {
        "ok": True,
        "version": "7.0.0",
        "cuda": ai.use_cuda,
        "device": ai.device_name,
        "mode": bridge.mode,
    }


@app.get("/api/ports")
def get_ports() -> dict[str, Any]:
    return {"ports": list_serial_ports(), "connected": bridge.serial_connected, "port": bridge.port_name}


@app.post("/api/connect")
def post_connect(req: SerialConnectReq) -> dict[str, Any]:
    return bridge.connect_serial(req.port, req.baudrate)


@app.post("/api/disconnect")
def post_disconnect() -> dict[str, Any]:
    bridge.disconnect_serial()
    return {"ok": True, "mode": bridge.mode}


@app.post("/api/sim/preset")
def post_sim_preset(req: SimPresetReq) -> dict[str, Any]:
    bridge.set_sim_preset(req.preset)
    return {"ok": True, "preset": bridge.sim_preset}


@app.post("/api/mount")
def post_mount(req: MountReq) -> dict[str, Any]:
    bridge.set_mount_mode(req.mount_mode)
    return {"ok": True, "mount_mode": bridge.mount_mode}


@app.post("/api/filters")
def post_filters(req: FilterReq) -> dict[str, Any]:
    updates = {k: v for k, v in req.model_dump().items() if v is not None}
    s = dsp.update_settings(**updates)
    return {
        "ok": True,
        "settings": {
            "hp_hz": s.hp_hz,
            "lp_hz": s.lp_hz,
            "notch_hz": s.notch_hz,
            "imu_nlms_on": s.imu_nlms_on,
            "motion_gate_g": s.motion_gate_g,
        },
    }


@app.post("/api/calibration/start")
def post_calibration_start(req: CalibrationReq) -> dict[str, Any]:
    return coordinator.start_calibration(req.duration_s)


@app.post("/api/protocol/start")
def post_protocol_start(req: ProtocolReq) -> dict[str, Any]:
    return coordinator.start_protocol(req.protocol_id)


@app.post("/api/protocol/cancel")
def post_protocol_cancel() -> dict[str, Any]:
    coordinator.cancel()
    return {"ok": True}


@app.get("/api/protocols")
def get_protocols() -> dict[str, Any]:
    out = []
    for pid, pd in PROTOCOLS.items():
        total_s = sum(p.duration_s for p in pd["phases"])
        out.append({
            "id": pid,
            "name_en": pd["name_en"],
            "name_it": pd["name_it"],
            "desc_en": pd["desc_en"],
            "desc_it": pd["desc_it"],
            "duration_s": int(total_s),
        })
    return {"protocols": out}


@app.post("/api/ai/report")
def post_ai_report(req: ReportReq) -> JSONResponse:
    psd_p = _last_psd or dsp.compute_psd_and_bands(seconds=2.0)
    ai_p = _last_ai or ai.predict(dsp.get_window(2.0, True), dsp.latest_motion_g)
    saf_p = _last_safety or safety_mon.snapshot(
        bridge.serial_connected, dsp.latest_temp_c, dsp.latest_bay_temp_c,
        dsp.latest_vbat, dsp.last_dsp_latency_ms, ai.last_inference_ms,
    )
    rep = ai.generate_scientific_report(
        lang=req.lang,
        psd_payload=psd_p,
        ai_pred=ai_p,
        safety=saf_p,
        baseline_calibrated=dsp.baseline.calibrated,
        groq_api_key=req.groq_api_key,
    )
    return JSONResponse(rep)


@app.post("/api/record/start")
def post_record_start(req: RecordReq) -> dict[str, Any]:
    return recorder.start(req.label)


@app.post("/api/record/stop")
def post_record_stop() -> dict[str, Any]:
    return recorder.stop()


def _build_stream_payload(tick_idx: int) -> dict[str, Any]:
    global _last_psd, _last_ai, _last_safety

    # Downsample 2.5 s oscilloscope window (625 -> ~250 pts @ 100 Hz) for ultra-smooth 20 FPS WebGL/Canvas
    win_clean = dsp.get_window(seconds=2.5, clean=True)[:, ::2]
    win_raw = dsp.get_window(seconds=2.5, clean=False)[:, ::2]
    with dsp.lock:
        ppg_win = dsp._ordered_slice(dsp.ppg_buf, 625)[::3]

    if tick_idx % 4 == 0 or not _last_psd:
        _last_psd = dsp.compute_psd_and_bands(seconds=2.0)
        ssvep_scores = _last_psd.get("metrics", {}).get("ssvep_cca", {})
        ssvep_max = max(ssvep_scores.values()) if ssvep_scores else 0.0
        _last_ai = ai.predict(dsp.get_window(2.0, clean=True), dsp.latest_motion_g, ssvep_max)

    if tick_idx % 10 == 0 or not _last_safety:
        _last_safety = safety_mon.snapshot(
            serial_connected=bridge.serial_connected,
            skin_temp_c=dsp.latest_temp_c,
            bay_temp_c=dsp.latest_bay_temp_c,
            lipo_v=dsp.latest_vbat,
            dsp_latency_ms=dsp.last_dsp_latency_ms,
            ai_latency_ms=ai.last_inference_ms,
        )

    proto_state = coordinator.tick(_last_psd)
    recorder.append_tick(_last_psd, _last_ai)

    return {
        "ts": round(time.time(), 3),
        "mode": bridge.mode,
        "sim_preset": bridge.sim_preset,
        "mount_mode": bridge.mount_mode,
        "channels": EEG_CHANNELS,
        "eeg_clean": {c: np.round(win_clean[i], 2).tolist() for i, c in enumerate(EEG_CHANNELS)} if win_clean.shape[1] else {c: [] for c in EEG_CHANNELS},
        "eeg_raw": {c: np.round(win_raw[i], 2).tolist() for i, c in enumerate(EEG_CHANNELS)} if win_raw.shape[1] else {c: [] for c in EEG_CHANNELS},
        "ppg_wave": np.round(ppg_win, 1).tolist(),
        "imu": {
            "roll": round(dsp.latest_roll, 1),
            "pitch": round(dsp.latest_pitch, 1),
            "yaw": round(dsp.latest_yaw, 1),
            "motion_g": round(dsp.latest_motion_g, 3),
            "motion_gate": dsp.latest_motion_gate,
            "eog_blink": dsp.latest_eog_blink,
            "emg_alert": dsp.latest_emg_alert,
        },
        "biometrics": {
            "hr_bpm": round(dsp.latest_hr_bpm, 1),
            "hrv_ms": round(dsp.latest_hrv_ms, 1),
            "spo2_pct": round(dsp.latest_spo2, 1),
            "gsr_pct": round(dsp.latest_gsr_pct, 1),
            "gsr_us": round(dsp.latest_gsr_us, 2),
            "temp_skin_c": round(dsp.latest_temp_c, 2),
        },
        "filters": {
            "hp_hz": dsp.settings.hp_hz,
            "lp_hz": dsp.settings.lp_hz,
            "notch_hz": dsp.settings.notch_hz,
            "imu_nlms_on": dsp.settings.imu_nlms_on,
            "motion_gate_g": dsp.settings.motion_gate_g,
        },
        "baseline": {
            "calibrated": dsp.baseline.calibrated,
            "duration_s": dsp.baseline.duration_s,
            "head_stillness_g": dsp.baseline.head_stillness_g,
        },
        "recorder": {
            "recording": recorder.recording,
            "session": recorder.session_name,
        },
        "psd": _last_psd,
        "ai": _last_ai,
        "safety": _last_safety,
        "protocol": proto_state,
    }


@app.on_event("startup")
async def _start_broadcaster() -> None:
    async def broadcaster() -> None:
        tick = 0
        while True:
            if _clients:
                payload = json.dumps(_build_stream_payload(tick))
                dead = []
                for ws in list(_clients):
                    try:
                        await ws.send_text(payload)
                    except Exception:
                        dead.append(ws)
                for ws in dead:
                    _clients.discard(ws)
            tick += 1
            await asyncio.sleep(0.065)

    asyncio.create_task(broadcaster())


@app.websocket("/ws/telemetry")
async def ws_telemetry(ws: WebSocket) -> None:
    await ws.accept()
    _clients.add(ws)
    try:
        # Push initial snapshot immediately
        await ws.send_text(json.dumps(_build_stream_payload(0)))
        while True:
            await ws.receive_text()
    except WebSocketDisconnect:
        _clients.discard(ws)
    except Exception:
        _clients.discard(ws)
