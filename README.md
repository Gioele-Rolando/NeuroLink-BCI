# NeuroLink BCI (v4.2 Hex-Light)

An open-hardware 4-channel active dry-electrode EEG and multimodal biometric system mounted on the OpenBCI Ultracortex Mark IV (Medium) frame. Designed, printed, wired, and documented by **Gioele Rolando** (`@Gioele-Rolando`).

- **Project Site & Interactive Workbench:** https://gioele-rolando.github.io/NeuroLink-BCI/ (runs `index.html` with embedded WebGL 3D CAD Studio and live EEG/IMU artifact simulator)
- **Full Workbench:** [`NeuroLink_Complete_BCI_Studio.html`](NeuroLink_Complete_BCI_Studio.html)
- **Italian Hardware Manual (`v4.2`):** [`PROGETTO_SCATOLA_NUCA_NEUROLINK.md`](PROGETTO_SCATOLA_NUCA_NEUROLINK.md)

<p align="center">
  <img src="renders_v4/04_Casco_Completo_v4_2_Assemblato_Cablato.png" alt="NeuroLink BCI assembled on Ultracortex Mark IV" width="49%" />
  <img src="renders_v4/05_Casco_Completo_v4_2_Esploso_Totale.png" alt="NeuroLink BCI full exploded assembly" width="49%" />
</p>

## Hardware Build Photos (EXIF-Free)

<p align="center">
  <img src="docs/photos/01_full_octa_active_electrode.jpg" alt="Full Octa active dry electrode in hand" width="29%" />
  <img src="docs/photos/02_full_octa_mounted_on_helmet.jpg" alt="Full Octa electrode mounted on Ultracortex node" width="32%" />
  <img src="docs/photos/03_ultracortex_helmet_prototype.jpg" alt="Ultracortex Mark IV frame with active electrode" width="34%" />
</p>

## Architecture Overview (`v4.2 Hex-Light`)

1. **Full Octa Active Dry Electrodes (`0 cm` pre-amplification):** Each scalp site (`Fp1`, `Fp2`, `C3`, `POz`) pairs a 6-pin (`3x2`) gold spring-loaded Pogo header inside [`01_Pogo_Eholder_v6_1.stl`](stl_v4/01_Pogo_Eholder_v6_1.stl) (`1.21 cm3`), an internal conical copper spring (`Ø5 mm` bottom on the Eholder post, `Ø7 mm` top under the cap inside the Octabolt bore), and a friction-fit [`02a_WCMCU333_Cap_v4_1_Base.stl`](stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl) + [`02b_WCMCU333_Cap_v4_1_Lid.stl`](stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl) carrying a `WCMCU-333` (`INA333`) pre-amplifier and flush 4-pin female Dupont header.
2. **Rear Component Bay v4.2 (`82.0 x 80.0 x 13.8 mm`, `~20.8 g` sliced PLA):** Houses 5 measured PCBs on 3M foam tape inside open L-cradles (zero internal PCB screws, zero lid screws): `2x CJMCU-1220` (`20.0 x 22.0 mm`, `tol 2.0`), bare `MPU-9250/6500` (`26.0 x 15.0 mm`, `tol 1.6`, aligned on two `2.1 mm` floor pips), `ESP32-S3 SuperMini` (`18.0 x 23.5 mm`), and `HC-5509` charger (`20.0 x 27.0 mm`, USB-C cutout offset `+1.5 mm`). Seven drop-in Dupont pockets sit at `Z = 9.5 mm` and are locked by `26.7 mm` lid anti-push ribs and 4 diagonal snap tabs.
3. **Spider Mount (`-14.0 mm` Offset) & Optional Future LiPo Pod:** [`05_Helmet_Spider_Mount.stl`](stl_v4/05_Helmet_Spider_Mount.stl) (`4.89 cm3`) adapts OpenBCI `Plane 8` (`14.86 deg`) to the bay's four `(±30.5, ±29.5)` M3 corner holes while shifting the enclosure `-14.0 mm` downward to clear `POz`. An optional [`06_Future_LiPo_Pod_Base.stl`](stl_v4/06_Future_LiPo_Pod_Base.stl) sandwiches underneath for a `3.7 V LiPo + SR250 PPTC + SS12D00` power module.

<p align="center">
  <img src="renders_v4/01_Gruppo_Elettrodo_Attivo_v4_1_Esploso_e_Chiuso.png" alt="Full Octa closed and exploded CAD" width="49%" />
  <img src="renders_v4/02_Component_Bay_v4_2_HexLight_Interno_5PCB.png" alt="Component Bay v4.2 internal 5-PCB layout" width="49%" />
</p>

## Critical Electrical Wiring Rules

- **Power (`HC-5509 OUT+` to `ESP32-S3 5V`):** Connect `HC-5509 OUT+` strictly to the `5V` (VBUS) pin on ESP32-S3 so the onboard regulator provides `3.3 V`. Never wire directly to `3V3`.
- **ADC Clock (`CJMCU-1220`):** Bridge `CLK` to `GND` on both `CJMCU-1220` boards to use the internal oscillator.
- **Virtual Ground (`WCMCU-333`):** Power at `3.3 V` (`Pin 1`), bridge `VIN-` to `VREF` (`Pin 2`, `1.65 V`), wire `GND` to `Pin 3`, and `OUT` to `Pin 4`.
- **Bench Verification Assets:** See [`Tavola_Component_Bay_v4_2_Saldature.png`](renders_v4/Tavola_Component_Bay_v4_2_Saldature.png) and the printable **1:1 A4 PCB Check Sheet** ([`Sagoma_1a1_Component_Bay_v4_2_A4.pdf`](renders_v4/Sagoma_1a1_Component_Bay_v4_2_A4.pdf)).

## 3D Printing Summary (`stl_v4/`, Bambu Lab A1 PLA, 0 Supports)

| STL File (`stl_v4/`) | Qty | Volume | Solid PLA | Est. Sliced (A1) | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| [`04a_Component_Bay_Base.stl`](stl_v4/04a_Component_Bay_Base.stl) | 1 | 11.73 cm3 | 14.55 g | ~12.5 g | Zero-screw PCB base with L-cradles |
| [`04b_Component_Bay_Lid.stl`](stl_v4/04b_Component_Bay_Lid.stl) | 1 | 7.74 cm3 | 9.59 g | ~8.3 g | Snap-fit lid with anti-push stop ribs |
| [`04_Component_Bay_Print_Both_A1.stl`](stl_v4/04_Component_Bay_Print_Both_A1.stl) | 1 | 19.47 cm3 | 24.15 g | ~20.8 g | Combined A1 build plate |
| [`05_Helmet_Spider_Mount.stl`](stl_v4/05_Helmet_Spider_Mount.stl) | 1 | 4.89 cm3 | 6.06 g | ~5.2 g | Plane 8 to M3 adapter (`-14.0 mm` drop) |
| [`01_Pogo_Eholder_v6_1.stl`](stl_v4/01_Pogo_Eholder_v6_1.stl) | 4 | 1.21 cm3 | 1.50 g | ~1.3 g | Matches `stl/a.stl` Pogo holder |
| [`02a_WCMCU333_Cap_v4_1_Base.stl`](stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl) + [`02b_Lid`](stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl) | 4 | 6.04 cm3 | 7.49 g | ~6.5 g | Friction-fit active electrode cap |
| [`06_Future_LiPo_Pod_Base.stl`](stl_v4/06_Future_LiPo_Pod_Base.stl) | 1 (opt.) | 8.43 cm3 | 10.45 g | ~9.0 g | Optional LiPo + SR250 + SS12D00 sled |
| [`07_Ear_Clip.stl`](stl_v4/07_Ear_Clip.stl) & [`08_Strut_Cable_Clip.stl`](stl_v4/08_Strut_Cable_Clip.stl) | 2 + 10 | 1.34 / 0.30 cm3 | 1.66 / 0.37 g | ~1.4 / ~0.3 g | Ear reference clips and strut clips |

## Desktop Calibration Software (`software/`)

<p align="center">
  <img src="docs/photos/04_live_eeg_imu_neuro_simulator.jpg" alt="Python Tkinter EEG and IMU live monitor" width="84%" />
</p>

```bash
pip install -r software/requirements.txt
python software/neurolink_live_lab.py
```

## Licensing and Citation

- **Author:** Gioele Rolando (`@Gioele-Rolando`), cite via [`CITATION.cff`](CITATION.cff).
- **Hardware & Documentation (`cad_v4/`, `stl_v4/`, `renders_v4/`, `docs/`):** [`CC BY-NC-SA 4.0`](LICENSE-HARDWARE.md) (attribution required, share-alike, non-commercial without written permission).
- **Software & WebGL Studio (`software/`, `index.html`, `NeuroLink_Complete_BCI_Studio.html`):** [`GPL-3.0-or-later`](LICENSE).
- **Upstream Frame:** Designed for the [OpenBCI Ultracortex Mark IV](https://github.com/OpenBCI/Ultracortex); third-party attributions in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
