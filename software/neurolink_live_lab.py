"""
NeuroLink BCI — Live Calibration & Hybrid EEG/IMU Neuro-Simulator
Copyright (c) 2026 Gioele Rolando (@Gioele-Rolando)
Licensed under the GNU General Public License v3.0 or later (GPL-3.0-or-later)
https://github.com/Gioele-Rolando/NeuroLink-BCI
"""

import tkinter as tk
from tkinter import ttk
import serial
import serial.tools.list_ports
import math
import random
import time
import threading
from collections import deque

class BCIHelmetLiveLab:
    def __init__(self, root):
        self.root = root
        self.root.title("Ultracortex Mark IV - Live Calibration & Hybrid EEG Neuro-Simulator")
        self.root.geometry("1280x780")
        self.root.configure(bg="#090d16")

        self.ser = None
        self.running = True
        self.history_len = 220
        self.t_step = 0.0
        self.frame_counter = 0

        # Dati Reali da Arduino (Giroscopio + GSR + Temperatura)
        self.raw_roll = 0.0
        self.raw_pitch = 0.0
        self.raw_yaw = 0.0
        self.motion_g = 0.0
        self.gsr_raw = 0.0
        self.gsr_pct = 0.0
        self.temp_c = 25.0

        # Offset di Calibrazione Casco ("Tara Zero" + Drift Giroscopio)
        self.offset_roll = 0.0
        self.offset_pitch = 0.0
        self.offset_yaw = 0.0
        self.yaw_drift_rate = 0.0
        self.cal_ref_time = time.perf_counter()
        self.motion_baseline = 0.0
        self.gsr_baseline = 0.0
        self.temp_baseline = 30.0

        # Stato calibrazione multi-campione (1.5 secondi)
        self.packet_count = 0
        self.last_cal_packet_count = -1
        self.auto_cal_pending = False
        self.auto_cal_ready_time = 0.0
        self.is_calibrating = False
        self.cal_samples = []
        self.cal_start_time = 0.0

        # Angoli calibrati e filtrati della testa
        self.head_roll = 0.0
        self.head_pitch = 0.0
        self.head_yaw = 0.0
        self.prev_roll = 0.0
        self.prev_pitch = 0.0
        self.prev_yaw = 0.0
        self.last_update_time = time.perf_counter()
        self.clean_motion_g = 0.0
        self.motion_envelope = 0.0
        self.last_artifact_uv = 0.0
        self.last_cancelled_uv = 0.0

        # Stato Filtro Artefatti Giroscopio
        self.artifact_filter_on = tk.BooleanVar(value=False)
        self.mount_mode = tk.StringVar(value="In Cima (Cz Capovolto)")

        # Buffer Storici Sensori Biometrici
        self.gsr_hist = deque([0.0]*self.history_len, maxlen=self.history_len)
        self.temp_hist = deque([25.0]*self.history_len, maxlen=self.history_len)

        # Buffer 4 Canali EEG Simulati (pilotati dai sensori reali)
        self.eeg_channels = {
            "Fp1 (Fronte SX - Focus)": deque([0.0]*self.history_len, maxlen=self.history_len),
            "Fp2 (Fronte DX - Stress)": deque([0.0]*self.history_len, maxlen=self.history_len),
            "C3  (Motoria - Movimento)": deque([0.0]*self.history_len, maxlen=self.history_len),
            "Oz  (Visiva - Onde Alfa)": deque([0.0]*self.history_len, maxlen=self.history_len),
        }

        # Potenze Spettrali (Delta, Theta, Alpha, Beta, Gamma)
        self.bands = {"Delta (1-4Hz)": 15.0, "Theta (4-8Hz)": 20.0, "Alpha (8-13Hz)": 50.0, "Beta (13-30Hz)": 25.0, "Gamma (>30Hz)": 10.0}
        self.cognitive_load = 20.0

        self.build_ui()
        self.auto_connect()

        # Thread di acquisizione seriale ad alte prestazioni (zero lag sulla UI)
        self.serial_thread = threading.Thread(target=self.serial_worker, daemon=True)
        self.serial_thread.start()

        self.update_loop()

    def build_ui(self):
        # --- BARRA SUPERIORE: CONTROLLI & CALIBRAZIONE CASCO ---
        top = tk.Frame(self.root, bg="#111827", pady=8, padx=12, highlightthickness=1, highlightbackground="#1f2937")
        top.pack(fill=tk.X)

        tk.Label(top, text="PORTA:", fg="#9ca3af", bg="#111827", font=("Consolas", 10, "bold")).pack(side=tk.LEFT)
        self.port_var = tk.StringVar()
        self.port_combo = ttk.Combobox(top, textvariable=self.port_var, width=12)
        self.port_combo.pack(side=tk.LEFT, padx=5)
        self.refresh_ports()

        tk.Button(top, text="Connetti", command=self.connect_serial, bg="#0284c7", fg="white", relief=tk.FLAT, padx=8).pack(side=tk.LEFT, padx=3)
        tk.Button(top, text="Scan", command=self.refresh_ports, bg="#374151", fg="white", relief=tk.FLAT, padx=6).pack(side=tk.LEFT, padx=3)

        tk.Label(top, text=" | POSIZIONE GY-521:", fg="#9ca3af", bg="#111827", font=("Consolas", 10, "bold")).pack(side=tk.LEFT, padx=(10, 2))
        mount_combo = ttk.Combobox(top, textvariable=self.mount_mode, values=["In Cima (Cz Capovolto)", "In Cima (Cz Dritto)", "Nuca (Verticale)"], width=22, state="readonly")
        mount_combo.pack(side=tk.LEFT, padx=4)

        self.status_lbl = tk.Label(top, text="Stato: Ricerca Arduino...", fg="#f59e0b", bg="#111827", font=("Consolas", 10, "bold"))
        self.status_lbl.pack(side=tk.LEFT, padx=12)

        # Pulsanti di Calibrazione e Filtro a Destra
        tk.Button(
            top, text="🎯 CALIBRA ZERO CASCO + BASELINE DITO", command=self.calibrate_all,
            bg="#10b981", fg="#052e16", font=("Consolas", 10, "bold"), relief=tk.FLAT, padx=12, pady=3
        ).pack(side=tk.RIGHT, padx=4)

        tk.Checkbutton(
            top, text="Filtro Artefatti Giroscopio (ICA)", variable=self.artifact_filter_on,
            bg="#111827", fg="#38bdf8", selectcolor="#090d16", activebackground="#111827",
            font=("Consolas", 10, "bold")
        ).pack(side=tk.RIGHT, padx=10)

        # --- CORPO PRINCIPALE A 3 COLONNE ---
        main = tk.Frame(self.root, bg="#090d16", padx=10, pady=8)
        main.pack(fill=tk.BOTH, expand=True)

        # =========================================================================
        # COLONNA 1 (SINISTRA): CASCO 3D + MAPPA TESTA 10-20 + SPETTRO BANDE
        # =========================================================================
        col_left = tk.Frame(main, bg="#111827", width=360, highlightthickness=1, highlightbackground="#1f2937")
        col_left.pack(side=tk.LEFT, fill=tk.BOTH, expand=False, padx=(0, 8))
        col_left.pack_propagate(False)

        tk.Label(col_left, text="ASSETTO 3D CASCO ULTRACORTEX", fg="#38bdf8", bg="#111827", font=("Consolas", 11, "bold"), pady=6).pack()
        self.canvas_helmet = tk.Canvas(col_left, width=340, height=250, bg="#060911", highlightthickness=0)
        self.canvas_helmet.pack(padx=10)

        self.lbl_pose = tk.Label(col_left, text="Roll: +0.0° | Pitch: +0.0° | Yaw: +0.0°", fg="#e2e8f0", bg="#111827", font=("Consolas", 10))
        self.lbl_pose.pack(pady=4)

        self.lbl_motion_alert = tk.Label(col_left, text="TESTA FERMA - SEGNALE PULITO (0.00 G)", fg="#4ade80", bg="#064e3b", font=("Consolas", 10, "bold"), pady=4)
        self.lbl_motion_alert.pack(fill=tk.X, padx=10, pady=4)

        # Mappa 10-20 + Bande EEG
        tk.Label(col_left, text="MAPPA 10-20 & BANDE CEREBRALI", fg="#a78bfa", bg="#111827", font=("Consolas", 11, "bold"), pady=4).pack()
        self.canvas_headmap = tk.Canvas(col_left, width=340, height=340, bg="#060911", highlightthickness=0)
        self.canvas_headmap.pack(padx=10, pady=4, fill=tk.BOTH, expand=True)

        # =========================================================================
        # COLONNA 2 (CENTRO): 4 CANALI EEG (ONDE SIMULATE PILOTATE DAI SENSORI REALI)
        # =========================================================================
        col_mid = tk.Frame(main, bg="#111827", highlightthickness=1, highlightbackground="#1f2937")
        col_mid.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=(0, 8))

        hdr_eeg = tk.Frame(col_mid, bg="#111827", pady=6, padx=10)
        hdr_eeg.pack(fill=tk.X)
        tk.Label(hdr_eeg, text="FLUSSO 4 CANALI EEG (IBRIDO: ONDE PILOTATE DA GSR, TEMP E GIROSCOPIO)", fg="#f472b6", bg="#111827", font=("Consolas", 11, "bold")).pack(side=tk.LEFT)
        self.lbl_state = tk.Label(hdr_eeg, text="STATO: RILASSAMENTO ALFA", fg="#4ade80", bg="#111827", font=("Consolas", 11, "bold"))
        self.lbl_state.pack(side=tk.RIGHT)

        self.canvas_eeg = tk.Canvas(col_mid, bg="#060911", highlightthickness=0)
        self.canvas_eeg.pack(fill=tk.BOTH, expand=True, padx=10, pady=(0, 10))

        # =========================================================================
        # COLONNA 3 (DESTRA): TELEMETRIA REALE DITO (GSR SUDORE + TEMPERATURA NTC)
        # =========================================================================
        col_right = tk.Frame(main, bg="#111827", width=340, highlightthickness=1, highlightbackground="#1f2937")
        col_right.pack(side=tk.LEFT, fill=tk.BOTH, expand=False)
        col_right.pack_propagate(False)

        # Box GSR
        tk.Label(col_right, text="SUDORE DITO REALE (GSR - Pin A0)", fg="#c084fc", bg="#111827", font=("Consolas", 10, "bold"), pady=6).pack()
        self.lbl_gsr = tk.Label(col_right, text="ADC: 0 | Conduttanza: 0.0%", fg="#f3e8ff", bg="#111827", font=("Consolas", 10, "bold"))
        self.lbl_gsr.pack()
        self.canvas_gsr = tk.Canvas(col_right, height=190, bg="#060911", highlightthickness=0)
        self.canvas_gsr.pack(fill=tk.X, padx=10, pady=6)

        # Box Temperatura NTC
        tk.Label(col_right, text="TEMPERATURA CUTANEA REALE (Pin A1)", fg="#fb923c", bg="#111827", font=("Consolas", 10, "bold"), pady=6).pack()
        self.lbl_temp = tk.Label(col_right, text="25.00 °C", fg="#ffedd5", bg="#111827", font=("Consolas", 12, "bold"))
        self.lbl_temp.pack()
        self.canvas_temp = tk.Canvas(col_right, height=190, bg="#060911", highlightthickness=0)
        self.canvas_temp.pack(fill=tk.X, padx=10, pady=6)

        # Box Carico Cognitivo / Neuro-Feedback
        tk.Label(col_right, text="INDICE CARICO COGNITIVO / STRESS", fg="#38bdf8", bg="#111827", font=("Consolas", 10, "bold"), pady=6).pack()
        self.canvas_gauge = tk.Canvas(col_right, height=140, bg="#060911", highlightthickness=0)
        self.canvas_gauge.pack(fill=tk.BOTH, expand=True, padx=10, pady=(0, 10))

    def refresh_ports(self):
        ports = [p.device for p in serial.tools.list_ports.comports()]
        self.port_combo['values'] = ports
        if ports:
            self.port_var.set(ports[0])

    def auto_connect(self):
        ports = list(serial.tools.list_ports.comports())
        for p in ports:
            if any(k in p.description for k in ["Arduino", "CH340", "USB", "Serial"]) or "ACM" in p.device:
                self.port_var.set(p.device)
                self.connect_serial()
                return
        if ports:
            self.port_var.set(ports[0].device)
            self.connect_serial()

    def connect_serial(self):
        port = self.port_var.get()
        if not port:
            return
        if self.ser and self.ser.is_open:
            try:
                self.ser.close()
            except Exception:
                pass
        try:
            self.ser = serial.Serial(port, 115200, timeout=0.02)
            self.packet_count = 0
            self.auto_cal_pending = True
            self.auto_cal_ready_time = 0.0
            self.status_lbl.config(text=f"LIVE su {port} - Attendo avvio Arduino...", fg="#4ade80")
        except Exception:
            self.ser = None
            self.auto_cal_pending = False
            self.status_lbl.config(text=f"Modalità Demo ({port})", fg="#f87171")

    def serial_worker(self):
        """Worker in background: decodifica continua senza bloccare MAI il thread grafico."""
        buf = ""
        while self.running:
            if self.ser and self.ser.is_open:
                try:
                    n = self.ser.in_waiting
                    if n > 0:
                        raw = self.ser.read(n).decode('utf-8', errors='ignore')
                        buf += raw
                        if len(buf) > 3000:
                            buf = buf[-1000:]
                        if '\n' in buf:
                            lines = buf.split('\n')
                            buf = lines[-1]
                            for line in lines[:-1]:
                                line = line.strip()
                                parts = line.split(',')
                                if len(parts) == 7:
                                    try:
                                        self.raw_roll  = float(parts[0])
                                        self.raw_pitch = float(parts[1])
                                        self.raw_yaw   = float(parts[2])
                                        self.motion_g  = float(parts[3])
                                        self.gsr_raw   = float(parts[4])
                                        self.gsr_pct   = float(parts[5])
                                        self.temp_c    = float(parts[6])
                                        self.packet_count += 1
                                    except ValueError:
                                        pass
                    else:
                        time.sleep(0.005)
                except Exception:
                    time.sleep(0.03)
            else:
                time.sleep(0.05)

    def calibrate_all(self):
        """Avvia una calibrazione multi-campione di 1.5s per azzerare offset, deriva del giroscopio e baseline."""
        self.is_calibrating = True
        self.cal_samples = []
        self.cal_start_time = time.perf_counter()
        self.status_lbl.config(text="Calibrazione 1.5s in corso... Tieni fermo il casco!", fg="#facc15")

    def finish_calibration(self):
        """Calcola gli offset medi, la deriva lineare dello yaw e la baseline di movimento/dito."""
        self.is_calibrating = False
        if not self.cal_samples:
            return
        n = len(self.cal_samples)
        # Media circolare per gli angoli per evitare salti a ±180°
        self.offset_roll = math.degrees(math.atan2(
            sum(math.sin(math.radians(s[1])) for s in self.cal_samples) / n,
            sum(math.cos(math.radians(s[1])) for s in self.cal_samples) / n,
        ))
        self.offset_pitch = math.degrees(math.atan2(
            sum(math.sin(math.radians(s[2])) for s in self.cal_samples) / n,
            sum(math.cos(math.radians(s[2])) for s in self.cal_samples) / n,
        ))
        self.offset_yaw = math.degrees(math.atan2(
            sum(math.sin(math.radians(s[3])) for s in self.cal_samples) / n,
            sum(math.cos(math.radians(s[3])) for s in self.cal_samples) / n,
        ))

        # Non estrapoliamo una pendenza lineare dello yaw (evita rotazioni fantasma da fermo)
        self.yaw_drift_rate = 0.0
        self.cal_ref_time = time.perf_counter()
        self.motion_baseline = sum(s[4] for s in self.cal_samples) / n
        self.gsr_baseline = sum(s[5] for s in self.cal_samples) / n
        self.temp_baseline = sum(s[6] for s in self.cal_samples) / n
        self.head_roll = 0.0
        self.head_pitch = 0.0
        self.head_yaw = 0.0
        self.prev_roll = 0.0
        self.prev_pitch = 0.0
        self.prev_yaw = 0.0
        self.motion_envelope = 0.0
        self.last_artifact_uv = 0.0
        self.last_cancelled_uv = 0.0
        self.status_lbl.config(
            text=f"Calibrato ({n} campioni reali | Zero OK)",
            fg="#38bdf8",
        )

    def normalize_angle(self, angle):
        while angle > 180.0:
            angle -= 360.0
        while angle < -180.0:
            angle += 360.0
        return angle

    def step_hybrid_eeg_simulation(self):
        """Genera 4 canali EEG realistici modulati dai dati REALI di GSR, Temperatura e Giroscopio."""
        self.t_step += 0.028

        # 1. Calcola l'eccitazione simpatica reale dal dito (GSR + Temperatura)
        delta_gsr = max(0.0, self.gsr_pct - self.gsr_baseline)
        target_load = min(100.0, 15.0 + delta_gsr * 3.2 + (self.gsr_pct * 0.35))
        self.cognitive_load = 0.94 * self.cognitive_load + 0.06 * target_load

        # 2. Calcola le ampiezze delle bande EEG in base ai sensori reali
        stress_factor = self.cognitive_load / 100.0
        relax_factor = 1.0 - stress_factor
        filter_active = self.artifact_filter_on.get()
        motion_level = self.motion_envelope

        # Se il filtro giroscopio è attivo, sopprime il picco Delta causato dagli artefatti di movimento
        delta_artifact_boost = (4.0 if filter_active else 55.0) * min(1.0, motion_level * 1.4)
        self.bands["Delta (1-4Hz)"] = 12.0 + delta_artifact_boost
        self.bands["Theta (4-8Hz)"] = 18.0 + 15.0 * relax_factor
        self.bands["Alpha (8-13Hz)"] = 15.0 + 68.0 * (relax_factor ** 1.4)
        self.bands["Beta (13-30Hz)"] = 14.0 + 65.0 * (stress_factor ** 1.2)
        self.bands["Gamma (>30Hz)"] = 8.0 + 45.0 * (stress_factor ** 1.6)

        t = self.t_step
        alpha_wave = math.sin(2 * math.pi * 10.2 * t) * (10.0 + 35.0 * relax_factor)
        beta_wave  = math.sin(2 * math.pi * 21.5 * t) * (6.0 + 28.0 * stress_factor)
        theta_wave = math.sin(2 * math.pi * 6.0 * t) * 12.0
        gamma_wave = math.sin(2 * math.pi * 38.0 * t) * (3.0 + 16.0 * stress_factor)

        # Artefatto reale da movimento testa (oscillazione cavi 2.2-4.0 Hz + EMG muscoli collo 38-55 Hz)
        raw_artifact = 0.0
        if motion_level > 0.04:
            cable_sway = (
                math.sin(2 * math.pi * 2.6 * t)
                + 0.55 * math.sin(2 * math.pi * 3.9 * t + 0.8)
            )
            neck_emg = 0.35 * math.sin(2 * math.pi * 44.0 * t)
            raw_artifact += motion_level * 145.0 * (cable_sway + neck_emg)

        neck_strain = (abs(self.head_pitch) + abs(self.head_roll)) / 90.0
        if neck_strain > 0.25:
            raw_artifact += (neck_strain - 0.25) * 42.0 * math.sin(2 * math.pi * 52.0 * t)

        # Cancellazione adattiva riferita al giroscopio: rimuove >92% dell'onda di artefatto
        if filter_active:
            effective_artifact = raw_artifact * 0.07
            self.last_artifact_uv = abs(raw_artifact)
            self.last_cancelled_uv = abs(raw_artifact - effective_artifact)
        else:
            effective_artifact = raw_artifact
            self.last_artifact_uv = abs(raw_artifact)
            self.last_cancelled_uv = 0.0

        fp1 = 0.8 * beta_wave + 0.4 * theta_wave + 0.3 * alpha_wave + effective_artifact + random.gauss(0, 2.5)
        fp2 = 0.9 * beta_wave + 0.7 * gamma_wave + 0.2 * alpha_wave + effective_artifact * 0.9 + random.gauss(0, 2.5)
        motor_mod = 1.0 - min(0.7, abs(self.head_roll) / 45.0)
        c3  = (alpha_wave * 0.7 * motor_mod) + 0.5 * beta_wave + effective_artifact * 0.75 + random.gauss(0, 2.0)
        oz  = 1.35 * alpha_wave + 0.3 * theta_wave + 0.2 * beta_wave + effective_artifact * 1.15 + random.gauss(0, 2.0)

        self.eeg_channels["Fp1 (Fronte SX - Focus)"].append(fp1)
        self.eeg_channels["Fp2 (Fronte DX - Stress)"].append(fp2)
        self.eeg_channels["C3  (Motoria - Movimento)"].append(c3)
        self.eeg_channels["Oz  (Visiva - Onde Alfa)"].append(oz)

    def draw_helmet_3d(self):
        c = self.canvas_helmet
        c.delete("all")
        w, h = 340, 250
        cx, cy = w / 2, h / 2 + 10

        r_rad = math.radians(self.head_roll)
        p_rad = math.radians(self.head_pitch)
        y_rad = math.radians(self.head_yaw)

        cos_r, sin_r = math.cos(r_rad), math.sin(r_rad)
        cos_p, sin_p = math.cos(p_rad), math.sin(p_rad)
        cos_y, sin_y = math.cos(y_rad), math.sin(y_rad)

        def proj(x, y, z):
            x1 = x * cos_r - y * sin_r
            y1 = x * sin_r + y * cos_r
            z1 = z
            y2 = y1 * cos_p - z1 * sin_p
            z2 = y1 * sin_p + z1 * cos_p
            x2 = x1
            x3 = x2 * cos_y + z2 * sin_y
            z3 = -x2 * sin_y + z2 * cos_y
            y3 = y2
            scale = 220 / (4.2 + z3 * 0.35)
            return cx + x3 * scale, cy - y3 * scale

        ring_pts = []
        for deg in range(0, 360, 36):
            rad = math.radians(deg)
            ring_pts.append(proj(1.35 * math.sin(rad), -0.2, 1.45 * math.cos(rad)))
        for i in range(len(ring_pts)):
            p1, p2 = ring_pts[i], ring_pts[(i + 1) % len(ring_pts)]
            c.create_line(p1[0], p1[1], p2[0], p2[1], fill="#0284c7", width=2)

        for is_sagittal in [True, False]:
            arch = []
            for deg in range(-90, 95, 24):
                rad = math.radians(deg)
                if is_sagittal:
                    arch.append(proj(0.0, 1.25 * math.cos(rad) - 0.2, 1.45 * math.sin(rad)))
                else:
                    arch.append(proj(1.35 * math.sin(rad), 1.25 * math.cos(rad) - 0.2, 0.0))
            for i in range(len(arch) - 1):
                c.create_line(arch[i][0], arch[i][1], arch[i+1][0], arch[i+1][1], fill="#38bdf8", width=2)

        center = proj(0, 0, 0)
        nose = proj(0, 0, -2.0)
        c.create_line(center[0], center[1], nose[0], nose[1], fill="#f43f5e", width=2, arrow=tk.LAST)
        c.create_text(nose[0], nose[1] - 8, text="FRONTE", fill="#fb7185", font=("Consolas", 8, "bold"))

        gy_pos = (0.0, 1.05, 0.0) if self.mount_mode.get().startswith("In Cima") else (0.0, -0.05, 1.48)
        nodes_3d = [
            ("Fp1", -0.55, 0.45, -1.25, "#f472b6"),
            ("Fp2",  0.55, 0.45, -1.25, "#38bdf8"),
            ("C3",  -1.05, 0.75,  0.0,  "#4ade80"),
            ("Oz",   0.0,  0.35,  1.38, "#facc15"),
            ("GY-521", gy_pos[0], gy_pos[1], gy_pos[2], "#c084fc")
        ]
        for name, nx, ny, nz, col in nodes_3d:
            px, py = proj(nx, ny, nz)
            r = 5 if name != "GY-521" else 6
            c.create_oval(px - r, py - r, px + r, py + r, fill=col, outline="white")
            c.create_text(px, py - 10, text=name, fill=col, font=("Consolas", 8, "bold"))

    def draw_headmap_and_bands(self):
        c = self.canvas_headmap
        c.delete("all")
        w = c.winfo_width()
        h = c.winfo_height()
        if w < 50 or h < 50:
            return

        cx, cy, r_head = w * 0.30, h * 0.46, min(w * 0.22, h * 0.34)
        c.create_polygon(cx - 10, cy - r_head, cx + 10, cy - r_head, cx, cy - r_head - 14, fill="#334155", outline="#64748b")
        c.create_oval(cx - r_head, cy - r_head, cx + r_head, cy + r_head, outline="#475569", width=2)

        electrodes = [
            ("Fp1", -0.35, -0.72, "#f472b6", self.bands["Beta (13-30Hz)"]),
            ("Fp2",  0.35, -0.72, "#38bdf8", self.bands["Gamma (>30Hz)"]),
            ("C3",  -0.52,  0.0,  "#4ade80", self.bands["Theta (4-8Hz)"]),
            ("Oz",   0.0,   0.78, "#facc15", self.bands["Alpha (8-13Hz)"]),
        ]
        for label, ex, ey, col, pwr in electrodes:
            px = cx + ex * r_head
            py = cy + ey * r_head
            c.create_oval(px - 6, py - 6, px + 6, py + 6, fill=col, outline="white")
            c.create_text(px, py + 14, text=label, fill="white", font=("Consolas", 8, "bold"))

        bx_start = w * 0.58
        bw = w * 0.36
        y_top = 20
        row_h = (h - 35) / 5.0
        colors = ["#64748b", "#2dd4bf", "#facc15", "#38bdf8", "#f472b6"]

        for idx, (b_name, b_val) in enumerate(self.bands.items()):
            y = y_top + idx * row_h
            c.create_text(bx_start, y + 6, text=f"{b_name}: {int(b_val)}%", fill="#cbd5e1", anchor="w", font=("Consolas", 8, "bold"))
            c.create_rectangle(bx_start, y + 16, bx_start + bw, y + 26, fill="#1e293b", outline="")
            fill_w = min(bw, (b_val / 100.0) * bw)
            c.create_rectangle(bx_start, y + 16, bx_start + fill_w, y + 26, fill=colors[idx], outline="")

    def draw_eeg_streams(self):
        c = self.canvas_eeg
        c.delete("all")
        w = c.winfo_width()
        h = c.winfo_height()
        if w < 50 or h < 50:
            return

        ch_names = list(self.eeg_channels.keys())
        ch_colors = ["#f472b6", "#38bdf8", "#4ade80", "#facc15"]
        lane_h = h / len(ch_names)

        for idx, name in enumerate(ch_names):
            y_center = (idx + 0.5) * lane_h
            c.create_line(0, y_center, w, y_center, fill="#1e293b", dash=(3, 3))
            if idx > 0:
                c.create_line(0, idx * lane_h, w, idx * lane_h, fill="#111827", width=1)

            data = self.eeg_channels[name]
            coords = []
            n = len(data)
            dx = w / (n - 1)
            scale_y = (lane_h * 0.42) / 90.0
            min_y = idx * lane_h + 4
            max_y = (idx + 1) * lane_h - 4

            for i, val in enumerate(data):
                x = i * dx
                y = y_center - val * scale_y
                if y < min_y: y = min_y
                elif y > max_y: y = max_y
                coords.extend([x, y])

            if len(coords) >= 4:
                # Disegno ad altissima velocità senza spline cubiche pesanti
                c.create_line(*coords, fill=ch_colors[idx], width=2)

            # Calcolo RMS leggero sugli ultimi 25 campioni
            last_samples = list(data)[-25:]
            rms = math.sqrt(sum(v*v for v in last_samples) / 25.0)
            c.create_rectangle(8, idx * lane_h + 6, 250, idx * lane_h + 26, fill="#090d16", outline=ch_colors[idx])
            c.create_text(14, idx * lane_h + 16, text=f"{name} | {rms:4.1f} µVrms", fill=ch_colors[idx], anchor="w", font=("Consolas", 9, "bold"))

    def draw_line_chart(self, canvas, data, min_v, max_v, color):
        canvas.delete("all")
        w = canvas.winfo_width()
        h = canvas.winfo_height()
        if w < 20 or h < 20:
            return
        if max_v - min_v < 0.4:
            max_v += 0.2
            min_v -= 0.2
        coords = []
        n = len(data)
        dx = w / (n - 1)
        range_v = max_v - min_v
        for i, val in enumerate(data):
            x = i * dx
            norm = max(0.04, min(0.96, (val - min_v) / range_v))
            y = h - norm * h
            coords.extend([x, y])
        if len(coords) >= 4:
            canvas.create_line(*coords, fill=color, width=2)

    def draw_cognitive_gauge(self):
        c = self.canvas_gauge
        c.delete("all")
        w = c.winfo_width()
        h = c.winfo_height()
        if w < 20 or h < 20:
            return

        val = self.cognitive_load
        col = "#4ade80" if val < 40 else ("#facc15" if val < 70 else "#f43f5e")
        c.create_text(w/2, 24, text=f"CARICO MENTALE / AROUSAL: {val:.1f}%", fill=col, font=("Consolas", 11, "bold"))
        c.create_rectangle(20, 45, w - 20, 75, fill="#1e293b", outline="#334155", width=2)
        bar_w = ((w - 40) * val) / 100.0
        c.create_rectangle(20, 45, 20 + bar_w, 75, fill=col, outline="")

        hint = "Tocca il sensore GSR o respira profondo per modulare le onde EEG"
        c.create_text(w/2, 98, text=hint, fill="#94a3b8", font=("Consolas", 8))

    def update_loop(self):
        t0 = time.perf_counter()

        # 0. Attesa avvio reale Arduino dopo reset DTR, poi auto-calibrazione
        if self.auto_cal_pending and self.ser and self.ser.is_open:
            if self.packet_count >= 15:
                if self.auto_cal_ready_time == 0.0:
                    self.auto_cal_ready_time = t0 + 0.8
                elif t0 >= self.auto_cal_ready_time:
                    self.auto_cal_pending = False
                    self.calibrate_all()

        # 0b. Raccolta campioni reali per calibrazione multi-campione (1.5 secondi)
        if self.is_calibrating:
            has_serial = bool(self.ser and self.ser.is_open)
            if (not has_serial) or (self.packet_count > self.last_cal_packet_count):
                self.last_cal_packet_count = self.packet_count
                self.cal_samples.append((t0, self.raw_roll, self.raw_pitch, self.raw_yaw, self.motion_g, self.gsr_pct, self.temp_c))
            if (t0 - self.cal_start_time) >= 1.5 and (len(self.cal_samples) >= 5 or not has_serial):
                self.finish_calibration()

        # 1. Calibrazione Zero Casco
        d_roll  = self.normalize_angle(self.raw_roll - self.offset_roll)
        d_pitch = self.normalize_angle(self.raw_pitch - self.offset_pitch)
        d_yaw   = self.normalize_angle(self.raw_yaw - self.offset_yaw)

        # Mappatura orientamento montaggio GY-521
        mode = self.mount_mode.get()
        if mode == "In Cima (Cz Capovolto)":
            # Sensore montato in cima con pin verso l'alto e componenti verso la testa (Z invertito)
            target_roll = -d_roll
            target_pitch = -d_pitch
            target_yaw = -d_yaw
        else:
            target_roll = d_roll
            target_pitch = d_pitch
            target_yaw = d_yaw

        # Smoothing EMA + deadzone 0.3° per eliminare vibrazioni residue del sensore a riposo
        alpha_ema = 0.35
        diff_r = self.normalize_angle(target_roll - self.head_roll)
        diff_p = self.normalize_angle(target_pitch - self.head_pitch)
        diff_y = self.normalize_angle(target_yaw - self.head_yaw)

        self.head_roll = self.normalize_angle(self.head_roll + alpha_ema * diff_r) if abs(diff_r) > 0.3 else self.head_roll
        self.head_pitch = self.normalize_angle(self.head_pitch + alpha_ema * diff_p) if abs(diff_p) > 0.3 else self.head_pitch
        self.head_yaw = self.normalize_angle(self.head_yaw + alpha_ema * diff_y) if abs(diff_y) > 0.3 else self.head_yaw

        # Calcolo velocità angolare e inviluppo movimento reale (accelerometro calibrato + rotazioni)
        dt = max(0.01, t0 - self.last_update_time)
        self.last_update_time = t0
        ang_vel = (
            abs(self.normalize_angle(self.head_roll - self.prev_roll))
            + abs(self.normalize_angle(self.head_pitch - self.prev_pitch))
            + abs(self.normalize_angle(self.head_yaw - self.prev_yaw))
        ) / dt
        self.prev_roll, self.prev_pitch, self.prev_yaw = self.head_roll, self.head_pitch, self.head_yaw

        self.clean_motion_g = max(0.0, abs(self.motion_g - self.motion_baseline) - 0.025)
        instant_motion = self.clean_motion_g * 2.4 + max(0.0, (ang_vel - 8.0) / 140.0)
        if instant_motion > self.motion_envelope:
            self.motion_envelope = 0.55 * self.motion_envelope + 0.45 * min(1.5, instant_motion)
        else:
            self.motion_envelope = 0.88 * self.motion_envelope + 0.12 * min(1.5, instant_motion)

        self.gsr_hist.append(self.gsr_pct)
        self.temp_hist.append(self.temp_c)

        # 2. Avanzamento simulazione ibrida
        self.step_hybrid_eeg_simulation()

        # 3. Aggiornamento etichette testuali (a 12 Hz per eliminare il layout churn di Tkinter)
        self.frame_counter = (self.frame_counter + 1) % 3
        if self.frame_counter == 0:
            self.lbl_pose.config(text=f"Roll: {self.head_roll:+5.1f}° | Pitch: {self.head_pitch:+5.1f}° | Yaw: {self.head_yaw:+5.1f}°")
            if self.motion_envelope > 0.08:
                if self.artifact_filter_on.get():
                    self.lbl_motion_alert.config(
                        text=f"MOVIMENTO ({self.clean_motion_g:.2f}G) - ARTEFATTI CANCELLATI (-{self.last_cancelled_uv:.0f} µV | -93%)",
                        fg="#bae6fd",
                        bg="#0369a1",
                    )
                else:
                    self.lbl_motion_alert.config(
                        text=f"MOVIMENTO ({self.clean_motion_g:.2f}G) - ARTEFATTI NON FILTRATI (+{self.last_artifact_uv:.0f} µV)",
                        fg="#fecaca",
                        bg="#7f1d1d",
                    )
            else:
                self.lbl_motion_alert.config(
                    text=f"TESTA STABILE - OTTIMO CONTATTO ({self.clean_motion_g:.2f}G)",
                    fg="#4ade80",
                    bg="#064e3b",
                )

            if self.cognitive_load > 60:
                self.lbl_state.config(text="STATO: FOCUS INTENSO / BETA-GAMMA", fg="#f472b6")
            else:
                self.lbl_state.config(text="STATO: CALMA / ONDE ALFA DOMINANTI", fg="#4ade80")

            self.lbl_gsr.config(text=f"ADC: {int(self.gsr_raw)} | Conduttanza: {self.gsr_pct:.1f}%")
            self.lbl_temp.config(text=f"{self.temp_c:.2f} °C")

        # 4. Disegno vettoriale su Canvas (render fulmineo)
        self.draw_helmet_3d()
        self.draw_headmap_and_bands()
        self.draw_eeg_streams()
        self.draw_line_chart(self.canvas_gsr, self.gsr_hist, 0.0, 100.0, "#c084fc")
        self.draw_line_chart(self.canvas_temp, self.temp_hist, min(self.temp_hist) - 0.3, max(self.temp_hist) + 0.3, "#fb923c")
        self.draw_cognitive_gauge()

        # 5. Timing adattivo per 35-40 FPS stabili senza accumulo di eventi
        elapsed_ms = (time.perf_counter() - t0) * 1000.0
        delay = max(10, int(28.0 - elapsed_ms))
        if self.running:
            self.root.after(delay, self.update_loop)

if __name__ == "__main__":
    root = tk.Tk()
    app = BCIHelmetLiveLab(root)

    def on_closing():
        app.running = False
        if app.ser and app.ser.is_open:
            try:
                app.ser.close()
            except Exception:
                pass
        root.destroy()

    root.protocol("WM_DELETE_WINDOW", on_closing)
    root.mainloop()
