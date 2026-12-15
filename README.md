# NeuroLink BCI v8.0: Complete Open-Hardware Multimodal EEG, Wrist Biometrics & CUDA DSP Suite

> **Developer:** Gioele Rolando ([`@Gioele-Rolando`](https://github.com/Gioele-Rolando)) | Independent 16-Year-Old Hardware & Software Engineer (Italy)  
> **Hardware License:** [CERN-OHL-S-2.0 / CC BY-NC-SA 4.0](LICENSE-HARDWARE.md) | **Software License:** MIT  
> **Live Interactive Overview & 3D Explorer:** [`index.html`](index.html) | **Full CAD Workbench:** [`NeuroLink_Complete_BCI_Studio.html`](NeuroLink_Complete_BCI_Studio.html)

![NeuroLink BCI v8.0 Complete System Showcase mounted on 3D human head and forearm](renders_v8/06_NeuroLink_v8_Complete_System_Showcase.png)

**NeuroLink BCI v8.0** is an open-hardware, 4-channel active dry-electrode Brain-Computer Interface and wearable multimodal telemetry platform built on the **OpenBCI Ultracortex Mark IV (Medium)** headset. It combines buffered `INA333` (`WCMCU-333`) front-end scalp amplification directly inside `Full-Octa` spring pogo mounts, a Faraday-shielded `Wire-Pro` occipital electronics stack with tool-free snap latching, discrete `1.4 g` Clinical Comfort Ear Clips, a compact `39 x 36 x 11.4 mm` wrist capsule (**NeuroBand v8.0**) with external palmar GSR pass-through, and a PyTorch CUDA (`RTX 3050`) real-time workstation (`software/neurolink_pro/`).

---

## Key Revision v8.0 Highlights

| Subsystem | v8.0 Design Upgrade | Verified Spec |
| :--- | :--- | :--- |
| **NeuroBand v8.0 Wrist Pod (`09a/09b/09c`)** | Compact watch-grade capsule replacing the oversized v6/v7 watch bay. Articulated `22 mm` cuffs hold the skin saddle flush over the distal forearm. | `39.0 x 36.0 x 11.4 mm`, `~11.0 g` PLA (4-part set) |
| **Biometric Sensor Split** | Optical `MAX30102` PPG/SpO2 + thermally isolated `10k NTC` sit on the wrist skin window; front `3P GSR` pass-through connects the red `Elegoo` conductance sensor on palm/fingers. | `MAX30102` I2C + `NTC` GPIO2 + `Elegoo GSR` GPIO1 |
| **Clinical Comfort Ear Clips v8.0 (`08/08b`)** | Discrete C-flex compliant ear clip geometry (-60% volume vs v7) with rounded earlobe pads, internal `30AWG` silver wire grooves, and over-ear helix loops. | `33.7 x 12.7 x 9.6 mm`, `~1.4 g` per clip (`2.40 mm` resting gap) |
| **Quick-Slide Occipital Bridge (`05/06/07`)** | Low-profile Plane 8 mount leaving a `48.2 x 40 mm` portal open above both `Oz` and `POz`. Tool-free snap Sled and LiPo Vault detach in 1 second. | `bridge_h = 37.5 mm`, 4x M3 screws total on frame |
| **Wire-Pro Shielded Bay v8.0 (`04a/04b`)** | Flat `2.0 mm` grounded aluminum-tape floor (`ALU GND` turret), PET dielectric layer, `4.6 mm` toothed wire channels, and `MPU-9250`/`GY-521` center bed. | `88.0 x 84.0 x 14.8 mm`, `7x` drop-in stop-blocked Duponts |
| **Travel & Stabilization Pack (`10a/10b`)** | `12x` snap strut cable clips (`4`-wire comb) + `6x` comfort dome tips for extra threaded Octabolts stabilizing forehead, temples, and nape. | `~18.4 g` whole plate (`0` supports, Bambu A1 ready) |

---

## Visual Gallery: Blender 5.3 OptiX Studio Renders & Bench Hardware

### 1. Anatomical Helmet Mounting & Occipital Portal Clearance

| Frontal & Temporal Integration (`01_Hero`) | Quick-Slide Plane 8 Portal (`Oz` & `POz` Free) |
| :---: | :---: |
| ![NeuroLink v8.0 on 3D Human Head](renders_v8/01_Hero_Helmet_On_3D_Head_Studio.png) | ![Rear Snap Stack clearing Oz and POz](renders_v8/02_Rear_SnapStack_On_3D_Head_Oz_POz.png) |

### 2. NeuroBand v8.0, Clinical Ear Clips & Wire-Pro Internal Layout

| NeuroBand v8.0 on 3D Forearm & Skin Window | Clinical Comfort Ear Clips v8.0 (`A1` & `A2`) |
| :---: | :---: |
| ![NeuroBand v8.0 Bracelet on 3D Wrist](renders_v8/03_NeuroBand_v8_Bracelet_On_3D_Wrist.png) | ![Clinical Comfort Ear Clips v8.0 Studio](renders_v8/04_Clinical_Comfort_Ear_Clips_v8_Studio.png) |

![Wire-Pro Bay v8.0 Internal Compartments and Engraving](renders_v8/05_WirePro_Bay_v8_Internal_Studio.png)

### 3. Real Printed Prototypes & Live Bench Serial GUI

| Full-Octa Pogo Electrode | Helmet Frame Integration | M4 Bench Prototype | Live EEG + IMU GUI |
| :---: | :---: | :---: | :---: |
| ![Full Octa Electrode](docs/photos/01_full_octa_active_electrode.jpg) | ![Mounted Full Octa](docs/photos/02_full_octa_mounted_on_helmet.jpg) | ![Ultracortex M4 Frame](docs/photos/03_ultracortex_helmet_prototype.jpg) | ![Live EEG IMU Simulator](docs/photos/04_live_eeg_imu_neuro_simulator.jpg) |

---

## System Signal Architecture

```mermaid
flowchart LR
    SCALP["Scalp Nodes Fp1 Fp2 C3 Oz"] --> POGO["6-Pin Pogo + INA333 Cap"]
    EAR["Ear Clips A1 1.65V & A2 GND"] --> REF["Mid-Rail 1.65V Reference Bus"]
    POGO --> ADC["2x CJMCU-1220 24-bit SPI ADCs"]
    REF --> ADC
    BAND["NeuroBand v8.0 MAX30102 + 10k NTC"] --> I2C["Shared I2C + ADC GPIO1/2"]
    GSR["External Palmar Elegoo GSR"] --> BAND
    IMU["MPU-9250 9-Axis IMU"] --> I2C
    ADC --> MCU["ESP32-S3 SuperMini"]
    I2C --> MCU
    MCU --> WS["NeuroLink Pro v7 Python + RTX 3050 CUDA"]
```

---

## Wearing & Sensor Setup Guides

### How to Wear NeuroBand v8.0 (`09a` + `09b` + `09c`)
1. **Skin Contact Window**: Thread a `22 mm` semi-strap through both articulated cuffs (`09c`). Seat the curved `09a_NeuroBand_Skin_Saddle_v8` on the clean, dry inner or dorsal distal forearm (avoid heavy bone protrusion so the optical dome sits flush).
2. **MAX30102 + NTC Placement**: Verify the `MAX30102` optical window is gently pressing against skin (no external light leak, never constricting circulation) and the `10k NTC` head (`Ø3.0 mm`) touches skin through its thermally isolated bridge (`10.5 mm` away from LED heat).
3. **External Elegoo GSR Sensor**: Plug the rear `6P BIO` Dupont cable toward the nape Wire-Pro Bay (`DX BIO`), then plug the short `3P` cable from the front `3P GSR` port of NeuroBand out to your red `Elegoo` water/conductance module placed on the palm or two adjacent fingertips.

### How to Wear Clinical Comfort Ear Clips v8.0 (`A1` & `A2`)
1. **Channel Assignment**: Clip **`A1`** (stamped on bridge) onto the **Left Earlobe** (`1.65 V` Mid-Rail Reference) and **`A2`** onto the **Right Earlobe** (`GND` Bias).
2. **Wire Loop & Over-Ear Routing**: Wind 2 tight turns of bare `30AWG` silver-plated PTFE (`UL1423`) wire into the inner pad contact grooves, route through the rear strain-relief hole, pass the insulated lead **over the upper ear helix** into the nearest `10a_Ultracortex_Strut_Cable_Clip_v8`, and run back to `DX EAR (2P)` inside the Wire-Pro Bay.
3. **Motion Stability**: Routing over the ear prevents head or neck rotation from pulling directly on the `1.4 g` earlobe clips. Lightly touching the silver contact turns and gold scalp pogo tips on a squeezed saline cloth before seating dramatically reduces initial contact impedance.

---

## Pinout Reference & Bay Topology

| Port / PCB | Bay Position (`mm`) | Electrical Connections |
| :--- | :--- | :--- |
| **`SX CH1..CH4` (`4x 4P`)** | `X = -44.0`, `Y = +20.1..-20.1` | `1: 3.3V`, `2: 1.65V REF`, `3: GND`, `4: INA333 OUT -> ADS1220 AIN0/AIN2` (`AIN1/AIN3 -> 1.65V`) |
| **`DX EAR` (`2P`)** | `X = +44.0`, `Y = +20.0` | `1: A1 Left (1.65V Mid-Rail REF)`, `2: A2 Right (Star GND Bias)` |
| **`DX BIO` (`6P`)** | `X = +44.0`, `Y = +1.5` | `1: 3.3V`, `2: GND`, `3: SDA (GPIO8)`, `4: SCL (GPIO9)`, `5: GSR (GPIO1)`, `6: NTC (GPIO2)` |
| **`DX SYNC` (`3P`)** | `X = +44.0`, `Y = -18.5` | `1: 3.3V`, `2: TRIG (GPIO5 -> Arduino Uno)`, `3: GND` |
| **`ESP32-S3 SuperMini`** | `[-18.0, -26.8]` | Powered via **`5V (VBUS)`** from `HC-5509 OUT+` (never to `3V3`). SPI `11/12/13`, `CS1=10`, `CS2=6`, `DRDY=4/7` |
| **`MPU-9250 / GY-521`** | `[0.0, +3.0]` (`27.4 x 17.6 mm`) | Header pins desoldered, mounted flat on alignment dowels (`I2C 0x68` on `GPIO8/GPIO9`) |
| **Faraday Floor (`ALU GND`)** | `[-34.5, -24.5]` turret | Aluminum tape floor wired to star `GND`, sealed under insulating PET tape + `3M` double-sided PCB tape |

---

## Verified STL v8.0 Catalog (`stl_v8/`, 0 Supports, Bambu Lab A1 Ready)

All `16` STL parts in [`stl_v8/`](stl_v8/) were verified via [`scratch/build_and_verify_v8.py`](cad_v8/) for zero OpenSCAD CSG errors and flat bed seating (`zmin = 0.00`).

| File (`stl_v8/`) | Dimensions (`mm`) | Volume (`cm3`) | PLA Weight (`A1`) | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| [`04a_Component_Bay_v8_Base.stl`](stl_v8/04a_Component_Bay_v8_Base.stl) | `88.0 x 84.0 x 14.8` | `28.29` | `~31.6 g` | Faraday floor + 6 wire channels + 7 stop-blocked ports |
| [`04b_Component_Bay_v8_Lid.stl`](stl_v8/04b_Component_Bay_v8_Lid.stl) | `88.0 x 84.0 x 10.0` | `13.61` | `~15.2 g` | Snap-fit vents, `NEUROLINK v8.0` embossed cover, port labels |
| [`05_QuickSlide_Bridge_LowProfile_v8.stl`](stl_v8/05_QuickSlide_Bridge_LowProfile_v8.stl) | `73.8 x 79.8 x 37.5` | `19.80` | `~22.1 g` | Plane 8 bridge with `48.2 x 40 mm` portal clearing `Oz` & `POz` |
| [`06_Universal_Snap_Sled_v8.stl`](stl_v8/06_Universal_Snap_Sled_v8.stl) | `70.6 x 81.0 x 5.0` | `9.26` | `~10.3 g` | Tool-free quick-release runner with thumb latch & `2 mm` stop |
| [`07_LiPo_Snap_Vault_v8.stl`](stl_v8/07_LiPo_Snap_Vault_v8.stl) | `95.0 x 66.8 x 16.7` | `14.15` | `~15.8 g` | `3.7 V` LiPo protection housing + `SR250` fuse + guarded `SS12D00` |
| [`08b_Comfort_Ear_Clips_Pair_A1_A2_v8.stl`](stl_v8/08b_Comfort_Ear_Clips_Pair_A1_A2_v8.stl) | `33.7 x 31.7 x 9.6` | `2.49` | `~2.8 g` (`1.4 g/ea`) | Matched `A1` & `A2` clinical comfort compliant ear clips |
| [`09_NeuroBand_Print_Set_A1.stl`](stl_v8/09_NeuroBand_Print_Set_A1.stl) | `92.9 x 76.0 x 21.8` | `9.90` | `~11.0 g` | Complete 4-part wrist pod (`09a` Saddle + `09b` Bezel + `2x 09c` Cuffs) |
| [`10_Travel_Pack_12xClips_6xTips_A1.stl`](stl_v8/10_Travel_Pack_12xClips_6xTips_A1.stl) | `111.4 x 60.2 x 16.1` | `16.52` | `~18.4 g` | `12x` Ultracortex strut cable clips + `6x` stabilizer comfort tips |

> Total PLA filament for the full v8.0 structural + wearable kit (before spares): `~128 g` (~3 hours on Bambu Lab A1). See [`LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md`](LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md) for slicer settings and travel spares.

---

## NeuroLink Pro v7 Software & GPU DSP Suite (`software/neurolink_pro/`)

Designed for portable laptop analysis (**Intel Core i7-12650H + NVIDIA GeForce RTX 3050 4 GB VRAM + 24 GB DDR4**):

- **Real-Time DSP (`250 Hz`)**: `50 Hz` IIR Notch (`68.8 dB` measured rejection), `0.5-45 Hz` bandpass, and 96-tap **MPU-9250 NLMS Adaptive Artifact Cancellation** (`25.6 dB` motion attenuation).
- **CUDA Deep Learning (`PyTorch`)**: `EEGNetLite` spectral/spatial classifier calibrating locally on `RTX 3050` in `~90.8 ms`.
- **Guided Cognitive Protocols**: `30 s / 60 s` eyes-closed resting baseline, Berger Effect, Stroop Conflict, `12 Hz` SSVEP Canonical Correlation (`CCA`), Motor Imagery (`C3` Mu attenuation), and full multimodal sensor audit.
- **Electrical Safety Watchdog**: Tracks laptop `AC + USB` status to prevent EEG acquisition while plugged into wall mains (`230 V AC`), plus thermal NTC & LiPo monitoring.

```bash
cd software/neurolink_pro
pip install -r requirements.txt
python run_neurolink.py
```

---

## About the Developer

**Gioele Rolando** ([`@Gioele-Rolando`](https://github.com/Gioele-Rolando)) is an independent 16-year-old hardware and software developer based in Italy. NeuroLink BCI was designed and prototyped from first principles across parametric OpenSCAD mechanical design, Bambu Lab A1 polymer fabrication, low-noise `INA333` / `ADS1220` analog front-end layout, embedded `ESP32-S3` acquisition firmware, adaptive `SciPy`/`PyTorch` CUDA DSP, and interactive Blender Cycles & Three.js engineering documentation.

---

## Licensing, Attribution & Citation

- **Software & 3D Studio Code**: Licensed under the MIT License.
- **Original NeuroLink CAD & Mechanical Designs (`cad_v4/`, `cad_v8/`, `stl_v4/`, `stl_v8/`)**: Licensed under [`LICENSE-HARDWARE.md`](LICENSE-HARDWARE.md) (`CC BY-NC-SA 4.0`).
- **Third-Party Credits**: Built upon OpenBCI Ultracortex Mark IV M4 (MIT), Three.js (MIT), Google Fonts (OFL-1.1), and Lee Perry-Smith Infinite-Realities 3D Head Scan (CC BY 3.0). Full details in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

```bibtex
@misc{rolando2026neurolinkbci,
  author       = {Gioele Rolando},
  title        = {NeuroLink BCI v8.0: Active Dry-Electrode EEG, NeuroBand Wearable Telemetry, and CUDA Signal Processing},
  year         = {2026},
  howpublished = {\url{https://github.com/Gioele-Rolando/NeuroLink-BCI}}
}
```
