"""Real-time hardware telemetry & biophysical safety watchdog.

Monitors:
  - Intel i7-12650H CPU load, thread/process memory, Python DSP/AI task latency
  - NVIDIA GeForce RTX 3050 Laptop GPU temperature (degC), utilization (%), VRAM
  - Laptop battery vs AC wall mains plugged state paired with USB serial status
    (Galvanic Isolation Guard: warns immediately if wired USB serial + AC charger!)
  - Forearm NTC Skin Temperature (>39.5 C warning)
  - Nape Component Bay Temperature (>55.0 C warning)
  - LiPo 3.7V Cell Voltage (<3.45 V low battery alert)
"""

from __future__ import annotations

import subprocess
import time
from dataclasses import dataclass
from typing import Any

import psutil


@dataclass
class SafetyThresholds:
    skin_temp_warn_c: float = 39.5
    bay_temp_warn_c: float = 55.0
    gpu_temp_warn_c: float = 84.0
    lipo_low_v: float = 3.45
    lipo_crit_v: float = 3.25


class SystemSafetyMonitor:
    def __init__(self) -> None:
        self.thresholds = SafetyThresholds()
        self.process = psutil.Process()
        self._last_gpu_poll = 0.0
        self._cached_gpu: dict[str, Any] = {
            "available": False,
            "name": "Checking...",
            "temp_c": None,
            "util_pct": None,
            "vram_used_mb": None,
            "vram_total_mb": None,
        }
        # Prime non-blocking CPU percent counter
        psutil.cpu_percent(interval=None)
        self._poll_gpu(force=True)

    def _poll_gpu(self, force: bool = False) -> dict[str, Any]:
        now = time.monotonic()
        if not force and (now - self._last_gpu_poll) < 1.5:
            return self._cached_gpu
        self._last_gpu_poll = now
        try:
            out = subprocess.check_output(
                [
                    "nvidia-smi",
                    "--query-gpu=name,temperature.gpu,utilization.gpu,memory.used,memory.total",
                    "--format=csv,noheader,nounits",
                ],
                stderr=subprocess.DEVNULL,
                text=True,
                timeout=1.2,
            ).strip()
            if out:
                parts = [p.strip() for p in out.splitlines()[0].split(",")]
                if len(parts) >= 5:
                    self._cached_gpu = {
                        "available": True,
                        "name": parts[0],
                        "temp_c": float(parts[1]),
                        "util_pct": float(parts[2]),
                        "vram_used_mb": float(parts[3]),
                        "vram_total_mb": float(parts[4]),
                    }
        except Exception:
            pass
        return self._cached_gpu

    def snapshot(
        self,
        serial_connected: bool,
        skin_temp_c: float,
        bay_temp_c: float,
        lipo_v: float,
        dsp_latency_ms: float,
        ai_latency_ms: float,
    ) -> dict[str, Any]:
        vm = psutil.virtual_memory()
        cpu_pct = psutil.cpu_percent(interval=None)
        batt = psutil.sensors_battery()
        gpu = self._poll_gpu()

        ac_plugged = bool(batt.power_plugged) if batt is not None else False
        laptop_pct = round(float(batt.percent), 1) if batt is not None else None

        alerts: list[dict[str, str]] = []

        # Critical medical safety rule: USB non-isolated cable + laptop on AC wall mains
        if serial_connected and ac_plugged:
            alerts.append({
                "level": "danger",
                "code": "AC_MAINS_USB_ISOLATION",
                "en": "SAFETY ALERT: Unplug laptop AC charger while wired USB serial is connected to scalp electrodes.",
                "it": "ALLERTA SICUREZZA: Scollega il caricatore 230V del portatile mentre il cavo USB e collegato al casco.",
            })

        if skin_temp_c >= self.thresholds.skin_temp_warn_c:
            alerts.append({
                "level": "danger",
                "code": "SKIN_THERMAL_HIGH",
                "en": f"Skin NTC high ({skin_temp_c:.1f} C >= 39.5 C). Check MAX30102 LED isolation.",
                "it": f"Temperatura cutanea alta ({skin_temp_c:.1f} C >= 39.5 C). Verifica isolamento termico MAX30102.",
            })

        if bay_temp_c >= self.thresholds.bay_temp_warn_c:
            alerts.append({
                "level": "warn",
                "code": "BAY_THERMAL_HIGH",
                "en": f"Component Bay temp warm ({bay_temp_c:.1f} C). Verify louver vents & LiPo charger.",
                "it": f"Scocca Component Bay calda ({bay_temp_c:.1f} C). Controlla feritoie aria e modulo carica HC-5509.",
            })

        if lipo_v <= self.thresholds.lipo_crit_v:
            alerts.append({
                "level": "danger",
                "code": "LIPO_CRITICAL",
                "en": f"LiPo battery critical ({lipo_v:.2f} V). Switch OFF headset immediately.",
                "it": f"Batteria LiPo critica ({lipo_v:.2f} V). Spegni subito il casco dall'interruttore.",
            })
        elif lipo_v <= self.thresholds.lipo_low_v:
            alerts.append({
                "level": "warn",
                "code": "LIPO_LOW",
                "en": f"LiPo voltage low ({lipo_v:.2f} V). Recharge via HC-5509 CHG port when detached.",
                "it": f"Batteria LiPo scarica ({lipo_v:.2f} V). Ricarica tramite porta CHG HC-5509 a casco rimosso.",
            })

        if gpu.get("temp_c") is not None and gpu["temp_c"] >= self.thresholds.gpu_temp_warn_c:
            alerts.append({
                "level": "warn",
                "code": "GPU_THERMAL_HIGH",
                "en": f"RTX 3050 temperature high ({gpu['temp_c']:.0f} C). Ensure laptop vents are clear.",
                "it": f"Temperatura RTX 3050 elevata ({gpu['temp_c']:.0f} C). Libera le prese d'aria del portatile.",
            })

        return {
            "cpu": {
                "model": "Intel Core i7-12650H",
                "load_pct": round(cpu_pct, 1),
                "cores_logical": psutil.cpu_count(logical=True),
                "ram_used_gb": round(vm.used / (1024 ** 3), 2),
                "ram_total_gb": round(vm.total / (1024 ** 3), 1),
                "ram_pct": round(vm.percent, 1),
                "proc_rss_mb": round(self.process.memory_info().rss / (1024 ** 2), 1),
            },
            "gpu": gpu,
            "tasks": {
                "dsp_ms": round(dsp_latency_ms, 2),
                "ai_ms": round(ai_latency_ms, 2),
                "serial_connected": serial_connected,
            },
            "safety": {
                "ac_mains_plugged": ac_plugged,
                "laptop_battery_pct": laptop_pct,
                "isolation_ok": not (serial_connected and ac_plugged),
                "skin_temp_c": round(skin_temp_c, 2),
                "bay_temp_c": round(bay_temp_c, 2),
                "lipo_v": round(lipo_v, 2),
                "alerts": alerts,
            },
        }
