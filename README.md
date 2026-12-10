# NeuroLink BCI (`v4.2 Hex-Light`)

> **Ultra-lightweight (`~20.8 g` PLA) 4-channel active dry-electrode EEG & multimodal biometric Brain-Computer Interface system built for the OpenBCI Ultracortex Mark IV, complete with parametric OpenSCAD hardware, zero-screw snap-fit rear Component Bay, live calibration software, and an interactive WebGL 3D Exploded View Studio.**

[![Hardware License: CC BY-NC-SA 4.0](https://img.shields.io/badge/Hardware_License-CC_BY--NC--SA_4.0-f59e0b.svg)](LICENSE-HARDWARE.md)
[![Software License: GPL v3](https://img.shields.io/badge/Software_License-GPL--3.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/Release-v4.2.0_Hex--Light-10b981.svg)](https://github.com/Gioele-Rolando/NeuroLink-BCI/releases/tag/v4.2.0)
[![Bay Mass](https://img.shields.io/badge/Component_Bay_PLA-~20.8g_sliced-0284c7.svg)](renders_v4/Sagoma_1a1_Component_Bay_v4_2_A4.pdf)
[![3D Studio](https://img.shields.io/badge/Launch-Interactive_3D_Studio-8b5cf6.svg)](https://gioele-rolando.github.io/NeuroLink-BCI/)

**Author:** Gioele Rolando ([@Gioele-Rolando](https://github.com/Gioele-Rolando)) — *Cite via [`CITATION.cff`](CITATION.cff) ("Cite this repository" in the sidebar)*

<p align="center">
  <img src="renders_v4/04_Casco_Completo_v4_2_Assemblato_Cablato.png" alt="NeuroLink BCI v4.2 Complete Assembled Headset" width="49%" />
  <img src="renders_v4/05_Casco_Completo_v4_2_Esploso_Totale.png" alt="NeuroLink BCI v4.2 Full Exploded View" width="49%" />
</p>

<p align="center">
  <b>Interactive 3D Digital Twin (Offline & Web):</b>
  Open <a href="https://gioele-rolando.github.io/NeuroLink-BCI/"><code>index.html</code> (GitHub Pages)</a> or launch <a href="NeuroLink_Complete_BCI_Studio.html"><code>NeuroLink_Complete_BCI_Studio.html</code></a> locally — explore every STL layer, explode/assemble the headset, highlight 30 AWG cable routes, inspect full pinouts, and simulate real EEG/IMU waveforms.
</p>

---

## Key Engineering Highlights (`v4.2 Hex-Light`)

1. **Active Dry Electrodes @ 0 cm (`Full Octa`):** Places a local `WCMCU-333` (`INA333`) instrumentation pre-amplifier right on top of each Octabolt (`Fp1`, `Fp2`, `C3`, `POz`), picking up cortical microvolts directly via a `6-pin` (`3×2`) gold spring-loaded Pogo header before noise pickup along scalp leads.
2. **Ultra-Light Zero-Screw Component Bay (`82.0 × 80.0 × 13.8 mm`, `~20.8 g` sliced PLA):** Houses 5 measured real PCBs inside generous open L-cradles using 3M double-sided foam tape (`zero internal screws`), 7 top drop-in Dupont pockets with lid anti-push stop ribs (`|X| = 26.7 mm`), and 4 diagonal gusseted snap-tabs (`zero lid screws`).
3. **Clearance-Engineered Spider Mount (`-14.0 mm` Drop) & Modular LiPo Expansion:** Adapts the Ultracortex Mark IV rear `Plane 8` mount (`14.86°`) to `(±30.5, ±29.5)` M3 corners with a `-14.0 mm` vertical drop so `POz` clears the electronics bay cleanly, while accepting an optional sandwich `3.7V LiPo + SR250 PPTC + SS12D00` power pod underneath.
4. **Multimodal Motion-Canceled BCI Architecture:** Fuses 4 differential 24-bit EEG channels (`2× CJMCU-1220 ADS1220`), a rigid-mounted bare `MPU-9250/6500` IMU (`2× Ø2.1 mm` alignment pips for adaptive motion artifact suppression), wrist/finger biometrics (`MAX30102 + GSR + NTC`), and hardware `12 Hz SSVEP` stimulus triggering (`Arduino Uno + LED matrix`).

---

## Real Hardware Build Photos (`EXIF-Free`)

<p align="center">
  <img src="docs/photos/01_full_octa_active_electrode.jpg" alt="Full Octa Active Electrode Assembled" width="29%" />
  <img src="docs/photos/02_full_octa_mounted_on_helmet.jpg" alt="Full Octa Mounted on Ultracortex Socket" width="32%" />
  <img src="docs/photos/03_ultracortex_helmet_prototype.jpg" alt="Ultracortex Mark IV Prototype Frame with Active Electrode" width="34%" />
</p>

*Physical Bambu Lab A1 PLA build of the Full Octa active dry electrode showing: exposed 6-pin gold Pogo needles protruding `4.5 mm` from `01_Pogo_Eholder_v6_1.stl`, internal copper/bronze conical spring visible inside the Octabolt vertical slots, direct friction-fit `WCMCU-333 Cap v4.1`, and flush `4-pin` female Dupont window.*

---

## 1. Full Octa Active Dry-Electrode (`0 cm` Pre-Amplification)

<p align="center">
  <img src="renders_v4/01_Gruppo_Elettrodo_Attivo_v4_1_Esploso_e_Chiuso.png" alt="Full Octa Active Electrode Closed and Exploded CAD" width="76%" />
</p>

* **Stack order (Scalp → Top):** `6× Gold Pogo Header (U-bridge)` → [`01_Pogo_Eholder_v6_1.stl`](stl_v4/01_Pogo_Eholder_v6_1.stl) (`1.21 cm³`) → `OpenBCI Octabolt` → `Inverted Conical Spring (Ø5 mm bottom on Eholder post, Ø7 mm top under Cap inside bore)` → [`02a_WCMCU333_Cap_v4_1_Base.stl`](stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl) → `WCMCU-333 (INA333) + flush 4P Dupont` → [`02b_WCMCU333_Cap_v4_1_Lid.stl`](stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl).
* **4-Pin Female Dupont Window (`+X` Flush):** `Pin 1: 3.3V` · `Pin 2: 1.65V REF (VIN- bridged to VREF on WCMCU-333)` · `Pin 3: GND` · `Pin 4: OUT` (`-> CJMCU-1220 AIN+`).

---

## 2. Component Bay v4.2 Hex-Light (`~20.8 g`), Spider & Future LiPo Pod

<p align="center">
  <img src="renders_v4/02_Component_Bay_v4_2_HexLight_Interno_5PCB.png" alt="Component Bay v4.2 Internal Layout with 5 PCBs" width="49%" />
  <img src="renders_v4/03_Stack_Nuca_Spider_LiPo_ComponentBay.png" alt="Rear Nape Stack: Spider Mount + LiPo Pod + Component Bay v4.2" width="49%" />
</p>

### PCB Coordinates & Critical Electrical Wiring Rules

> [!CAUTION]
> **Critical Wiring Rules (Verified before Bench Power-On):**
> 1. **`HC-5509 OUT+` → `ESP32-S3 5V` pin** (uses ESP32 onboard LDO to regulate `3.3V`). **NEVER** wire `HC-5509 OUT+` directly to the `3V3` pin!
> 2. **`2× CJMCU-1220`:** Bridge **`CLK → GND`** on both ADC modules to enable the internal oscillator.
> 3. **`WCMCU-333`:** Power on **`3.3V`**, bridge **`VIN- ↔ VREF` (`1.65V` virtual ground)**.
> 4. **Zero screws inside Bay:** Mount PCBs on 3M double-sided foam tape inside open L-cradles; `MPU-9250` aligns on the two `Ø2.1 × 1.3 mm` floor pips at `(±10.16, -2.90)`.

| Module / Feature | Measured Dimensions | Bay Position `(X, Y)` | Fit Tolerance & Notes |
| :--- | :--- | :--- | :--- |
| **`2× CJMCU-1220`** (24-bit SPI ADC) | `20.0 × 22.0 mm` | `[-12.6, +25.2]` & `[+12.6, +25.2]` | `tol = 2.0 mm` open L-corners; **`CLK → GND`** |
| **`MPU-9250 / 6500`** (Bare, 9-axis IMU) | `26.0 × 15.0 mm` | `[0.0, +1.5]` | Desoldered 10-pin header; `tol = 1.6 mm`; 2× `Ø2.1 mm` pips; `I2C 0x68` |
| **`ESP32-S3 SuperMini`** (Main MCU) | `18.0 × 23.5 mm` | `[-12.5, -26.85]` | `tol = 1.4 mm`; flush bottom `USB-C` cutout at `X = -12.5` |
| **`HC-5509`** (USB-C LiPo Charger) | `20.0 × 27.0 mm` | `[+13.2, -25.10]` | `tol = 1.6 mm`; **`+1.5 mm` offset `USB-C`** (`X = +14.7`) |
| **`100 µF + 1.65V REF`** Star Node | `Ø4.8 × 6.5 mm` | `[+0.2, -25.5]` | Dedicated U-cradle between ESP32 & HC-5509 |
| **Bottom LiPo Pass-Through** | `9.0 × 5.0 mm` | `[-5.5, -10.5]` | Routes `BAT+`/`BAT-` up from [`06_Future_LiPo_Pod_Base.stl`](stl_v4/06_Future_LiPo_Pod_Base.stl) |
| **7× Drop-In Dupont Pockets** | `Z = 9.5 mm` shelf | Left `-41`: `CH1..4` · Right `+41`: `EAR, BIO, SYNC` | Secured vertically by Lid press strip + `|X|=26.7 mm` anti-push stop rib |
| **4× Free Corner `M3` Holes** | `Ø3.4 mm` | `(±30.5, ±29.5)` | Only fasteners used — joins Bay + Spider + optional LiPo Pod |

<p align="center">
  <img src="renders_v4/Tavola_Component_Bay_v4_2_Saldature.png" alt="Component Bay v4.2 Blueprint and Bench Soldering Sequence" width="92%" />
</p>

*Full wiring blueprint & 7-step bench soldering sequence: [`Tavola_Component_Bay_v4_2_Saldature.png`](renders_v4/Tavola_Component_Bay_v4_2_Saldature.png) · Printable **1:1 PCB Fit-Check A4 Sheet** (`100.0 mm` calibration ruler): [`Sagoma_1a1_Component_Bay_v4_2_A4.pdf`](renders_v4/Sagoma_1a1_Component_Bay_v4_2_A4.pdf)*

---

## 3. 3D Printing Guide (`Bambu Lab A1`) & Measured Part Masses

All STLs in [`stl_v4/`](stl_v4/) are oriented for **100% support-free FDM printing** in PLA (`1.24 g/cm³`) with **`0.16–0.20 mm` layer height**, **Arachne walls**, **`2` walls**, and **`15%` Gyroid infill**:

| File (`stl_v4/`) | Qty | Volume | Solid PLA (`100%`) | Est. Sliced (`A1`) | Purpose |
| :--- | :---: | :---: | :---: | :---: | :--- |
| [`04a_Component_Bay_Base.stl`](stl_v4/04a_Component_Bay_Base.stl) | `1` | `11.73 cm³` | `14.55 g` | `~12.5 g` | Hex-Light zero-screw lower electronics bay |
| [`04b_Component_Bay_Lid.stl`](stl_v4/04b_Component_Bay_Lid.stl) | `1` | `7.74 cm³` | `9.59 g` | `~8.3 g` | Snap-fit lid w/ `|X|=26.7` anti-push ribs & engraved labels |
| [`04_Component_Bay_Print_Both_A1.stl`](stl_v4/04_Component_Bay_Print_Both_A1.stl) | `1` | **`19.47 cm³`** | `24.15 g` | **`~20.8 g`** | Single-plate combined Base + Lid (`0.0 support`) |
| [`05_Helmet_Spider_Mount.stl`](stl_v4/05_Helmet_Spider_Mount.stl) | `1` | `4.89 cm³` | `6.06 g` | `~5.2 g` | Adapts `Plane 8` to `(±30.5, ±29.5)` M3 (`-14.0 mm` drop) |
| [`01_Pogo_Eholder_v6_1.stl`](stl_v4/01_Pogo_Eholder_v6_1.stl) | `4` | `1.21 cm³` | `1.50 g` ea | `~1.3 g` ea | Precision Pogo 6P holder fitting Octabolt bore |
| [`02a_WCMCU333_Cap_v4_1_Base.stl`](stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl) + [`02b_Lid`](stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl) | `4` | `6.04 cm³` | `7.49 g` ea | `~6.5 g` ea | Active `WCMCU-333` Octabolt friction cap + flush Dupont window |
| [`06_Future_LiPo_Pod_Base.stl`](stl_v4/06_Future_LiPo_Pod_Base.stl) | `1` *(opz.)* | `8.43 cm³` | `10.45 g` | `~9.0 g` | Optional bottom sled for `3.7V LiPo + SR250 PPTC + SS12D00` |
| [`07_Ear_Clip.stl`](stl_v4/07_Ear_Clip.stl) & [`08_Strut_Cable_Clip.stl`](stl_v4/08_Strut_Cable_Clip.stl) | `2` + `10` | `1.34` / `0.30 cm³` | `1.66` / `0.37 g` | `~1.4` / `~0.3 g` | Earlobe `A1 REF / A2 GND` clips & 30 AWG strut clips |

> Note: [`03_Octabolt_Cap_Lock_v1.stl`](stl_v4/03_Octabolt_Cap_Lock_v1.stl) (`4.48 cm³`, `Z=[0.00, 26.15] mm`) is also included as an optional spare locking collar if needed for loose Octabolt prints.

---

## 4. Live EEG/IMU Calibration & Hybrid Neuro-Simulator (`software/`)

<p align="center">
  <img src="docs/photos/04_live_eeg_imu_neuro_simulator.jpg" alt="NeuroLink Live Calibration & Hybrid EEG/IMU Neuro-Simulator" width="84%" />
</p>

Run the desktop Python monitor & calibration suite:

```bash
pip install -r software/requirements.txt
python software/neurolink_live_lab.py
```

Features live serial telemetry monitoring (`Roll / Pitch / Yaw` headset IMU orientation with inverted-mount compensation & yaw-drift calibration), adaptive motion artifact cancellation (`ICA` toggle comparison), real `GSR` finger conductance & `NTC` skin temperature trends, and real-time `Delta / Theta / Alpha / Beta / Gamma` band visualization.

---

## Repository Structure

```text
NeuroLink-BCI/
├── cad_v4/                           # Parametric OpenSCAD v4.2 sources (authored by @Gioele-Rolando)
├── stl_v4/                           # Ready-to-slice, support-free 3D printable STLs
├── renders_v4/                       # Hi-res Studio PNGs, Wiring Blueprint & 1:1 A4 Check PDF
├── software/                         # Python Tkinter Live Calibration & Hybrid EEG Lab
├── docs/photos/                      # EXIF-stripped hardware build photographs
├── js/ & stl_bundle.js               # Offline Three.js engine & pre-welded 3D geometry bundle
├── index.html                        # GitHub Pages live WebGL 3D Exploded View Studio
├── PROGETTO_SCATOLA_NUCA_NEUROLINK.md # Complete Italian engineering build manual (v4.2)
├── CITATION.cff                      # GitHub / Zenodo academic citation metadata
├── LICENSE & LICENSE-HARDWARE.md     # Dual license (GPL-3.0 Software · CC BY-NC-SA 4.0 Hardware)
└── THIRD_PARTY_NOTICES.md            # OpenBCI Ultracortex Mark IV & Three.js attributions
```

---

## Authorship, Licensing & How to Cite

This project was designed, engineered, 3D-printed, wired, and documented by **Gioele Rolando ([@Gioele-Rolando](https://github.com/Gioele-Rolando))**:
- **Hardware & Documentation (`cad_v4/`, `stl_v4/`, `renders_v4/`, `docs/`):** Licensed under **[CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)** — attribution to **Gioele Rolando** is legally required, derivatives must share alike, and commercial sales require explicit written permission.
- **Software & Interactive 3D Studio (`software/`, `index.html`):** Licensed under **[GNU GPL v3.0](LICENSE)**.
- **Upstream Frame:** Designed to mount cleanly onto the [OpenBCI Ultracortex Mark IV](https://github.com/OpenBCI/Ultracortex) frame (`M4 Medium`) — see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
