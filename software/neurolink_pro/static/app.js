(() => {
  "use strict";

  const I18N = {
    en: {
      statusSim: "Simulator 250 Hz",
      statusHw: "Hardware Live",
      scan: "Scan",
      connect: "Connect",
      disconnect: "Disconnect",
      cal30: "Baseline 30s",
      cal60: "Baseline 60s",
      recStart: "Record CSV",
      recStop: "Stop Rec",
      themeBtnDark: "Light",
      themeBtnLight: "Dark",
      oscTitle: "4-Channel EEG Stream (Fp1, Fp2, C3, Oz)",
      rawOverlay: "Raw Overlay",
      notCalibrated: "Baseline: Uncalibrated",
      calibrated: "Baseline: Locked",
      psdTitle: "Welch Power Spectrum (0.5 - 60 Hz)",
      imuTopoTitle: "Helmet IMU & 10-20 Map",
      bioTitle: "Biometric Watch Bay (MAX30102 + GSR + 10k NTC)",
      aiTitle: "CUDA Neural State Classifier",
      dspTitle: "DSP & NLMS Filter Bank",
      hpLbl: "High-Pass",
      lpLbl: "Low-Pass",
      notchLbl: "Notch",
      nlmsLbl: "MPU-9250 NLMS Canceller",
      protoTitle: "Scientific Test Protocols",
      reportTitle: "AI Scientific Session Analyst",
      genReport: "Analyze Now",
      reportPlaceholder: "Click Analyze Now for offline biophysical or Groq Llama-3.3-70B interpretation.",
      sysTitle: "System Telemetry & Thermal Safety",
      cancel: "Cancel",
    },
    it: {
      statusSim: "Simulatore 250 Hz",
      statusHw: "Hardware Connesso",
      scan: "Scan",
      connect: "Connetti",
      disconnect: "Disconnetti",
      cal30: "Baseline 30s",
      cal60: "Baseline 60s",
      recStart: "Registra CSV",
      recStop: "Ferma Rec",
      themeBtnDark: "Chiaro",
      themeBtnLight: "Scuro",
      oscTitle: "Flusso EEG 4 Canali (Fp1, Fp2, C3, Oz)",
      rawOverlay: "Sovrapposizione Grezzo",
      notCalibrated: "Baseline: Non Calibrata",
      calibrated: "Baseline: Attiva",
      psdTitle: "Spettro di Potenza Welch (0.5 - 60 Hz)",
      imuTopoTitle: "Assetto IMU & Mappa 10-20",
      bioTitle: "Watch Bay Biometrica (MAX30102 + GSR + NTC 10k)",
      aiTitle: "Classificatore Neurale CUDA",
      dspTitle: "Banco Filtri DSP & NLMS",
      hpLbl: "Passa-Alto",
      lpLbl: "Passa-Basso",
      notchLbl: "Notch Rete",
      nlmsLbl: "Cancella Artefatti NLMS MPU-9250",
      protoTitle: "Protocolli Test Scientifici",
      reportTitle: "Analista AI di Sessione",
      genReport: "Analizza Ora",
      reportPlaceholder: "Premi Analizza Ora per referto biofisico locale o tramite Groq Llama-3.3-70B.",
      sysTitle: "Telemetria Sistema & Sicurezza Termica",
      cancel: "Annulla",
    },
  };

  let lang = "en";
  let theme = "dark";
  let isConnected = false;
  let isRecording = false;
  let protocolsMeta = [];
  let lastPayload = null;
  let stroopIdx = 0;
  let lastStroopSwap = 0;
  const STROOP_PAIRS = [
    { word: "RED", it: "ROSSO", color: "#3b82f6" },
    { word: "GREEN", it: "VERDE", color: "#ef4444" },
    { word: "BLUE", it: "BLU", color: "#facc15" },
    { word: "YELLOW", it: "GIALLO", color: "#10b981" },
  ];

  const el = (id) => document.getElementById(id);

  function applyI18n() {
    const dict = I18N[lang];
    document.querySelectorAll("[data-i18n]").forEach((node) => {
      const k = node.getAttribute("data-i18n");
      if (dict[k]) node.textContent = dict[k];
    });
    el("btnConnect").textContent = isConnected ? dict.disconnect : dict.connect;
    el("btnRecord").textContent = isRecording ? dict.recStop : dict.recStart;
    el("btnTheme").textContent = theme === "dark" ? dict.themeBtnDark : dict.themeBtnLight;
    renderProtocolButtons();
  }

  async function api(url, method = "GET", body = null) {
    const opts = { method, headers: { "Content-Type": "application/json" } };
    if (body) opts.body = JSON.stringify(body);
    const res = await fetch(url, opts);
    return res.json();
  }

  async function refreshPorts() {
    const data = await api("/api/ports");
    const sel = el("portSelect");
    sel.innerHTML = "";
    if (!data.ports.length) {
      const op = document.createElement("option");
      op.value = "";
      op.textContent = lang === "it" ? "Nessuna COM" : "No COM Ports";
      sel.appendChild(op);
    } else {
      data.ports.forEach((p) => {
        const op = document.createElement("option");
        op.value = p.device;
        op.textContent = `${p.device} - ${p.description.slice(0, 22)}`;
        sel.appendChild(op);
      });
    }
    isConnected = data.connected;
    el("btnConnect").textContent = isConnected ? I18N[lang].disconnect : I18N[lang].connect;
  }

  function renderProtocolButtons() {
    const box = el("protoList");
    box.innerHTML = "";
    protocolsMeta.forEach((p) => {
      const b = document.createElement("button");
      b.className = "proto-btn";
      b.innerHTML = `<strong>${lang === "it" ? p.name_it : p.name_en}</strong><span>${p.duration_s} s</span>`;
      b.onclick = () => api("/api/protocol/start", "POST", { protocol_id: p.id });
      box.appendChild(b);
    });
  }

  function drawOscilloscope(data) {
    const canvas = el("eegCanvas");
    const ctx = canvas.getContext("2d");
    const w = canvas.width, h = canvas.height;
    ctx.clearRect(0, 0, w, h);

    const cs = getComputedStyle(document.documentElement);
    ctx.fillStyle = cs.getPropertyValue("--bg");
    ctx.fillRect(0, 0, w, h);

    const chs = data.channels || ["Fp1", "Fp2", "C3", "Oz"];
    const cols = ["#f472b6", "#38bdf8", "#34d399", "#facc15"];
    const showRaw = el("chkRawOverlay").checked;
    const laneH = h / chs.length;

    chs.forEach((ch, idx) => {
      const cy = (idx + 0.5) * laneH;
      ctx.strokeStyle = "rgba(148,163,184,0.16)";
      ctx.lineWidth = 1;
      ctx.beginPath(); ctx.moveTo(0, cy); ctx.lineTo(w, cy); ctx.stroke();

      const scaleY = (laneH * 0.40) / 85.0;
      const drawTrace = (arr, color, width, alpha) => {
        if (!arr || arr.length < 2) return;
        ctx.save();
        ctx.globalAlpha = alpha;
        ctx.strokeStyle = color;
        ctx.lineWidth = width;
        ctx.beginPath();
        const dx = w / (arr.length - 1);
        for (let i = 0; i < arr.length; i++) {
          const y = Math.max(idx * laneH + 4, Math.min((idx + 1) * laneH - 4, cy - arr[i] * scaleY));
          if (i === 0) ctx.moveTo(0, y);
          else ctx.lineTo(i * dx, y);
        }
        ctx.stroke();
        ctx.restore();
      };

      if (showRaw) drawTrace(data.eeg_raw[ch], "#94a3b8", 1.1, 0.35);
      drawTrace(data.eeg_clean[ch], cols[idx], 1.8, 1.0);

      const q = (data.psd && data.psd.quality && data.psd.quality[ch]) || {};
      ctx.fillStyle = cols[idx];
      ctx.font = "bold 12px Consolas, monospace";
      ctx.fillText(`${ch}  ${q.rms_uv || 0} uVrms`, 10, idx * laneH + 17);
    });

    const qg = el("qualityGrid");
    const qual = (data.psd && data.psd.quality) || {};
    qg.innerHTML = chs.map((c, idx) => {
      const q = qual[c] || {};
      const okCol = (q.contact_pct || 0) >= 70 ? "#10b981" : "#f59e0b";
      return `<div class="qual-card">
        <strong style="color:${cols[idx]}">${c}</strong>
        <span style="color:${okCol}">${q.contact_pct || 0}%</span><br/>
        SNR ${q.snr_db || 0} dB | 50Hz ${q.line_50hz_uv || 0}uV
      </div>`;
    }).join("");
  }

  function drawPSD(data) {
    const canvas = el("psdCanvas");
    const ctx = canvas.getContext("2d");
    const w = canvas.width, h = canvas.height;
    ctx.clearRect(0, 0, w, h);
    const psd = data.psd || {};
    const freqs = psd.freqs || [];
    if (!freqs.length) return;

    const cols = { Fp1: "#f472b6", Fp2: "#38bdf8", C3: "#34d399", Oz: "#facc15" };
    Object.keys(cols).forEach((ch) => {
      const arr = (psd.psd_db && psd.psd_db[ch]) || [];
      if (!arr.length) return;
      ctx.strokeStyle = cols[ch];
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      for (let i = 0; i < arr.length; i++) {
        const x = (freqs[i] / 60.0) * (w - 20) + 10;
        const norm = Math.max(0, Math.min(1, (arr[i] + 20) / 55.0));
        const y = h - 18 - norm * (h - 28);
        if (i === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();
    });

    ctx.fillStyle = "#94a3b8";
    ctx.font = "10px Consolas, monospace";
    [10, 20, 30, 40, 50].forEach((f) => {
      const x = (f / 60.0) * (w - 20) + 10;
      ctx.fillText(`${f}Hz`, x - 10, h - 4);
    });

    const m = psd.metrics || {};
    el("nlmsBadge").textContent = `NLMS: ${m.nlms_rejection_db || 0} dB`;
    el("ssvepReadout").textContent = `SSVEP CCA: ${m.ssvep_target_hz || "--"} Hz`;
    el("corticalMetrics").innerHTML = `
      <div class="metric-box">Eng<br/><strong>${m.engagement_pct || 0}%</strong></div>
      <div class="metric-box">Arousal<br/><strong>${m.arousal_pct || 0}%</strong></div>
      <div class="metric-box">Oz Alpha<br/><strong>${m.oz_alpha_pct || 0}%</strong></div>
      <div class="metric-box">FAA<br/><strong>${m.faa || 0}</strong></div>
    `;
  }

  function drawImuAndTopo(data) {
    const imu = data.imu || {};
    el("motionBadge").textContent = `${imu.motion_g || 0} g`;

    const c = el("imuCanvas");
    const ctx = c.getContext("2d");
    const w = c.width, h = c.height;
    ctx.clearRect(0, 0, w, h);
    const cx = w / 2, cy = h / 2, r = 64;
    const radR = ((imu.roll || 0) * Math.PI) / 180;
    const radP = ((imu.pitch || 0) * Math.PI) / 180;
    const radY = ((imu.yaw || 0) * Math.PI) / 180;

    // 3D wireframe ring projection
    const drawRing = (pts, col) => {
      ctx.strokeStyle = col;
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      pts.forEach(([x0, y0, z0], i) => {
        const y1 = y0 * Math.cos(radR) - z0 * Math.sin(radR);
        const z1 = y0 * Math.sin(radR) + z0 * Math.cos(radR);
        const x2 = x0 * Math.cos(radY) + z1 * Math.sin(radY);
        const z2 = -x0 * Math.sin(radY) + z1 * Math.cos(radY);
        const y3 = y1 * Math.cos(radP) - z2 * Math.sin(radP);
        const px = cx + x2, py = cy + y3;
        if (i === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      });
      ctx.closePath();
      ctx.stroke();
    };
    const ringXY = [], ringYZ = [];
    for (let a = 0; a < Math.PI * 2; a += 0.25) {
      ringXY.push([r * Math.cos(a), r * Math.sin(a), 0]);
      ringYZ.push([0, r * Math.cos(a), r * Math.sin(a)]);
    }
    drawRing(ringXY, "#38bdf8");
    drawRing(ringYZ, "#94a3b8");
    ctx.fillStyle = "#e2e8f0";
    ctx.font = "11px Consolas, monospace";
    ctx.fillText(`R:${imu.roll || 0} P:${imu.pitch || 0} Y:${imu.yaw || 0}`, 8, h - 8);

    // 10-20 Head Topography
    const tc = el("topoCanvas");
    const tctx = tc.getContext("2d");
    tctx.clearRect(0, 0, tc.width, tc.height);
    const tx = tc.width / 2, ty = tc.height / 2, tr = 70;
    tctx.strokeStyle = "#475569"; tctx.lineWidth = 2;
    tctx.beginPath(); tctx.arc(tx, ty, tr, 0, Math.PI * 2); tctx.stroke();
    // Nose marker
    tctx.beginPath(); tctx.moveTo(tx - 10, ty - tr); tctx.lineTo(tx, ty - tr - 12); tctx.lineTo(tx + 10, ty - tr); tctx.stroke();

    const qual = (data.psd && data.psd.quality) || {};
    const pts = [
      { id: "Fp1", x: -0.34, y: -0.78, col: "#f472b6" },
      { id: "Fp2", x: 0.34, y: -0.78, col: "#38bdf8" },
      { id: "C3", x: -0.58, y: 0.02, col: "#34d399" },
      { id: "Oz", x: 0.0, y: 0.84, col: "#facc15" },
    ];
    pts.forEach((p) => {
      const px = tx + p.x * tr, py = ty + p.y * tr;
      const rms = (qual[p.id] && qual[p.id].rms_uv) || 12;
      const radNode = Math.max(8, Math.min(19, 6 + rms * 0.25));
      tctx.fillStyle = p.col;
      tctx.globalAlpha = 0.28;
      tctx.beginPath(); tctx.arc(px, py, radNode + 6, 0, Math.PI * 2); tctx.fill();
      tctx.globalAlpha = 1.0;
      tctx.beginPath(); tctx.arc(px, py, 7, 0, Math.PI * 2); tctx.fill();
      tctx.fillStyle = "#e2e8f0"; tctx.font = "bold 10px Consolas, monospace";
      tctx.fillText(p.id, px - 10, py + 18);
    });
  }

  function drawBiometrics(data) {
    const bio = data.biometrics || {};
    const c = el("ppgCanvas");
    const ctx = c.getContext("2d");
    const w = c.width, h = c.height;
    ctx.clearRect(0, 0, w, h);
    const ppg = data.ppg_wave || [];
    if (ppg.length > 2) {
      const mn = Math.min(...ppg), mx = Math.max(...ppg), span = Math.max(10, mx - mn);
      ctx.strokeStyle = "#f43f5e"; ctx.lineWidth = 2; ctx.beginPath();
      ppg.forEach((v, i) => {
        const x = (i / (ppg.length - 1)) * w;
        const y = h - 10 - ((v - mn) / span) * (h - 20);
        if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
      });
      ctx.stroke();
    }

    el("bioStats").innerHTML = `
      <div class="bio-stat">HR<br/><strong>${bio.hr_bpm || 0} BPM</strong></div>
      <div class="bio-stat">HRV RMSSD<br/><strong>${bio.hrv_ms || 0} ms</strong></div>
      <div class="bio-stat">SpO2<br/><strong>${bio.spo2_pct || 0}%</strong></div>
      <div class="bio-stat">GSR<br/><strong>${bio.gsr_us || 0} uS (${bio.gsr_pct || 0}%)</strong></div>
      <div class="bio-stat">Skin NTC<br/><strong>${bio.temp_skin_c || 0} C</strong></div>
      <div class="bio-stat">LiPo<br/><strong>${(data.safety && data.safety.safety && data.safety.safety.lipo_v) || 4.06} V</strong></div>
    `;
  }

  function updateAIAndSafety(data) {
    const ai = data.ai || {};
    el("cudaDeviceBadge").textContent = `${ai.cuda ? "CUDA" : "CPU"} | ${ai.inference_ms || 0} ms`;
    el("aiTopState").textContent = `${lang === "it" ? ai.top_label_it : ai.top_label_en} (${ai.confidence_pct || 0}%)`;
    const probs = ai.probs || {};
    el("aiProbBars").innerHTML = Object.entries(probs).map(([k, v]) => `
      <div class="prob-row">
        <span>${k}</span>
        <div class="prob-track"><div class="prob-fill" style="width:${v}%"></div></div>
        <span>${v}%</span>
      </div>
    `).join("");

    const sys = data.safety || {};
    const cpu = sys.cpu || {};
    const gpu = sys.gpu || {};
    const saf = sys.safety || {};
    const tsk = sys.tasks || {};

    el("sysTelemetry").innerHTML = `
      <div class="sys-item">i7-12650H<br/><strong>${cpu.load_pct || 0}%</strong> | RAM ${cpu.ram_used_gb || 0}/${cpu.ram_total_gb || 24} GB</div>
      <div class="sys-item">RTX 3050 CUDA<br/><strong>${gpu.temp_c ?? "--"} C</strong> | ${gpu.vram_used_mb ?? 0}/${gpu.vram_total_mb ?? 4096} MB</div>
      <div class="sys-item">Task Latency<br/>DSP ${tsk.dsp_ms || 0}ms | AI ${tsk.ai_ms || 0}ms</div>
      <div class="sys-item">Bay / Skin Temp<br/>${saf.bay_temp_c || 0} C / ${saf.skin_temp_c || 0} C</div>
    `;

    const iso = el("isolationPill");
    if (saf.isolation_ok === false) {
      iso.className = "status-pill status-danger";
      iso.textContent = lang === "it" ? "ALLERTA AC + USB" : "AC + USB RISK";
    } else {
      iso.className = "status-pill status-ok";
      iso.textContent = saf.ac_mains_plugged ? "AC (Wireless Safe)" : (lang === "it" ? "Batteria Sicura" : "Battery Safe");
    }

    const alerts = saf.alerts || [];
    const ban = el("safetyBanner");
    if (alerts.length) {
      ban.classList.remove("hidden");
      ban.textContent = alerts.map((a) => (lang === "it" ? a.it : a.en)).join(" | ");
    } else {
      ban.classList.add("hidden");
    }
  }

  function updateProtocolOverlay(data) {
    const pr = data.protocol || {};
    const modal = el("stimulusModal");
    if (pr.last_summary) {
      const rb = el("lastResultBox");
      rb.classList.remove("hidden");
      rb.textContent = lang === "it" ? pr.last_summary.it : pr.last_summary.en;
    }
    if (!pr.active) {
      modal.classList.add("hidden");
      return;
    }
    modal.classList.remove("hidden");
    el("modalTitle").textContent = lang === "it" ? pr.title_it : pr.title_en;
    el("modalInstruction").textContent = lang === "it" ? pr.instruction_it : pr.instruction_en;
    el("modalProgress").style.width = `${pr.progress_pct || 0}%`;
    el("modalTimer").textContent = `${pr.remaining_s || 0} s`;
    el("modalStillness").textContent = `Head IMU: ${(data.imu && data.imu.motion_g) || 0} g`;

    const cross = el("fixationCross");
    const stroop = el("stroopWord");
    const ssvep = el("ssvepBox");
    cross.classList.add("hidden");
    stroop.classList.add("hidden");
    ssvep.classList.add("hidden");

    if (pr.stimulus_mode === "stroop") {
      stroop.classList.remove("hidden");
      const now = performance.now();
      if (now - lastStroopSwap > 1350) {
        stroopIdx = (stroopIdx + 1) % STROOP_PAIRS.length;
        lastStroopSwap = now;
      }
      const sp = STROOP_PAIRS[stroopIdx];
      stroop.textContent = lang === "it" ? sp.it : sp.word;
      stroop.style.color = sp.color;
    } else if (pr.stimulus_mode === "ssvep") {
      ssvep.classList.remove("hidden");
      const hz = pr.target_hz || 12.0;
      const on = Math.sin(2 * Math.PI * hz * (performance.now() / 1000)) >= 0;
      ssvep.style.background = on ? "#ffffff" : "#090d14";
      ssvep.style.color = on ? "#090d14" : "#f8fafc";
      ssvep.textContent = `${hz.toFixed(1)} Hz`;
    } else {
      cross.classList.remove("hidden");
    }
  }

  function connectWebSocket() {
    const proto = location.protocol === "https:" ? "wss" : "ws";
    const ws = new WebSocket(`${proto}://${location.host}/ws/telemetry`);
    ws.onmessage = (evt) => {
      const data = JSON.parse(evt.data);
      lastPayload = data;
      const st = el("connStatus");
      if (data.mode && data.mode.startsWith("serial")) {
        st.className = "status-pill status-hw";
        st.textContent = `${I18N[lang].statusHw} (${data.mode})`;
      } else {
        st.className = "status-pill status-sim";
        st.textContent = I18N[lang].statusSim;
      }
      const bBadge = el("baselineBadge");
      bBadge.textContent = (data.baseline && data.baseline.calibrated)
        ? `${I18N[lang].calibrated} (${data.baseline.duration_s}s)`
        : I18N[lang].notCalibrated;
      el("filterSummary").textContent =
        `BP ${data.filters.hp_hz} - ${data.filters.lp_hz} Hz | Notch ${data.filters.notch_hz || "OFF"} | MPU-9250 NLMS ${data.filters.imu_nlms_on ? "ON" : "OFF"}`;

      drawOscilloscope(data);
      drawPSD(data);
      drawImuAndTopo(data);
      drawBiometrics(data);
      updateAIAndSafety(data);
      updateProtocolOverlay(data);
    };
    ws.onclose = () => setTimeout(connectWebSocket, 1500);
  }

  function wireControls() {
    el("btnScan").onclick = refreshPorts;
    el("btnConnect").onclick = async () => {
      if (isConnected) {
        await api("/api/disconnect", "POST");
        isConnected = false;
      } else {
        const port = el("portSelect").value;
        if (!port) return;
        const r = await api("/api/connect", "POST", { port, baudrate: 115200 });
        isConnected = Boolean(r.ok);
      }
      applyI18n();
    };
    el("mountSelect").onchange = (e) => api("/api/mount", "POST", { mount_mode: e.target.value });
    el("presetSelect").onchange = (e) => api("/api/sim/preset", "POST", { preset: e.target.value });
    const pushFilters = () => api("/api/filters", "POST", {
      hp_hz: parseFloat(el("selHp").value),
      lp_hz: parseFloat(el("selLp").value),
      notch_hz: parseFloat(el("selNotch").value),
      imu_nlms_on: el("chkNlms").checked,
    });
    el("selHp").onchange = pushFilters;
    el("selLp").onchange = pushFilters;
    el("selNotch").onchange = pushFilters;
    el("chkNlms").onchange = pushFilters;

    el("btnCal30").onclick = () => api("/api/calibration/start", "POST", { duration_s: 30.0 });
    el("btnCal60").onclick = () => api("/api/calibration/start", "POST", { duration_s: 60.0 });
    el("btnCancelModal").onclick = () => api("/api/protocol/cancel", "POST");

    el("btnRecord").onclick = async () => {
      if (!isRecording) {
        const r = await api("/api/record/start", "POST", { label: "neurolink_v7" });
        isRecording = Boolean(r.ok);
        el("btnRecord").className = "btn btn-rec";
      } else {
        await api("/api/record/stop", "POST");
        isRecording = false;
        el("btnRecord").className = "btn btn-sec";
      }
      applyI18n();
    };

    el("btnGenReport").onclick = async () => {
      el("aiReportOut").textContent = "...";
      const r = await api("/api/ai/report", "POST", {
        lang,
        groq_api_key: el("groqKeyInput").value.trim() || null,
      });
      el("aiReportOut").textContent = `[${r.source}]\n${r.text}`;
    };

    el("btnLang").onclick = () => {
      lang = lang === "en" ? "it" : "en";
      applyI18n();
      if (lastPayload) updateAIAndSafety(lastPayload);
    };

    el("btnTheme").onclick = () => {
      theme = theme === "dark" ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", theme);
      applyI18n();
    };
  }

  async function init() {
    wireControls();
    const pRes = await api("/api/protocols");
    protocolsMeta = pRes.protocols || [];
    await refreshPorts();
    applyI18n();
    connectWebSocket();
  }

  init();
})();
