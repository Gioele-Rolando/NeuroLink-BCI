# NeuroLink BCI v7.0 - Snap-Interlock Hardware & Scientific AI/DSP Suite

Multimodal 4-channel EEG and forearm biometric headset built on the OpenBCI Ultracortex Mark IV (Medium) frame, paired with the GPU-accelerated NeuroLink Pro v7.0 Python/Web workbench. Designed, wired, modeled in OpenSCAD, and validated by Gioele Rolando.

- **Interactive Showcase & Signal Lab**: [gioele-rolando.github.io/NeuroLink-BCI](https://gioele-rolando.github.io/NeuroLink-BCI/)
- **3D Studio Workbench**: [NeuroLink_Complete_BCI_Studio.html](NeuroLink_Complete_BCI_Studio.html)
- **Travel Print & Assembly Checklist**: [LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md](LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md)
- **Hardware License**: [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)

---

## Architecture Overview (v7.0 Snap-Interlock Pro)

1. **Wire-Channeled Component Bay v7.0 (`04a_Base` + `04b_Lid`)**
   Armored `88.0 x 84.0 x 16.6 mm` rear enclosure (`2.2 mm` upper / `3.6 mm` lower snap walls, `2.0 mm` completely smooth flat floor). Designed explicitly for 3-layer stacking: Aluminum Faraday Foil (`~0.10 mm` tied to dedicated `ALU GND` corner clamp post `[-34.5, -24.5]`), Plastic Insulating Tape (`~0.18 mm`), and Double-Sided PCB Tape (`~1.0 mm`), with `-Y` USB-C portals (`DATA`, `CHG`) raised to `Z_center = 5.8 mm`. Features **6 walled 4.6 mm wire-routing channels** with 45-deg self-supporting wire-retention nubs, a `24.0 x 6.8 mm` Central Star `3.3V/GND` Power Bus channel (`2x8` header comb or Star splice), dual-compatible IMU pocket (`MPU-9250` or `GY-521`), and 7 gusseted Dupont tunnels.
2. **Minimum-Height Tool-Free Snap Stack (`05`, `06`, `07`)**
   Bridge height minimized to **`37.5 mm`** (`-4.5 mm` lower than v6.0 for better neck balance while keeping `Oz` at `40.61 mm` and `POz` at `40.92 mm` behind-clearance vs `37.3 mm` cap). Only 4 M3 screws on Ultracortex `Plane 8` are used; `06_Universal_Snap_Sled_v7` (`2.8 mm`), `07_LiPo_Snap_Vault_v7` (`11.0 mm`), and `04a_Component_Bay_v7_Base` interlock tool-free via four outer cantilever snap-claws at `(±44.0, ±23.5)` and slide off together via the thumb latch in 1 second.
3. **Ultracortex Strut Cable Clips, Stabilizer Comfort Tips & Ear Clips (`08`, `09`, `10`)**
   - `10a_Ultracortex_Strut_Cable_Clip_v7`: Matched to real OpenBCI `M4_Wire_Clip` strut geometry (`6.80 x 5.95 mm` C-jaw) with top 4-wire `30 AWG` lock-comb.
   - `10b_Stabilizer_Comfort_Tip_v7`: Snaps onto Gioele's 4 extra threaded Octabolt head stabilizers (`Ø11.15 / Ø13.10 mm` lock barrel + `16.0 mm` anti-rotation keys + `Ø16.4 mm` smooth breathable scalp pad).
   - `08b_Ear_Clips_Pair_A1_A2_v7` & `09_Biometric_Watch_Print_Both_A1`: Reverse-pinch `A1/A2` ear clips (`30 AWG UL1423` wire lacing) and curved `R = 72 mm` wrist watch pod (`MAX30102 + 10k NTC + Elegoo GSR + 22 mm` semi-strap).

---

## NeuroLink Pro v7.0 Scientific Software Suite (`software/neurolink_pro/`)

Launch locally with `software/LAUNCH_NEUROLINK_PRO.bat` (`http://127.0.0.1:8765/`):

- **SciPy 250 Hz DSP Engine (`dsp_engine.py`)**: 4th-order Butterworth bandpass, `68.8 dB` 50 Hz IIR Notch + 100 Hz harmonic filter, **96-weight 6-axis MPU-9250 NLMS Adaptive Motion Canceller (`25.6 dB` attenuation)**, Welch PSD, Frontal Alpha Asymmetry (`FAA`), Engagement/Arousal, and **`0.997` CCA SSVEP Decoder** (`8.57, 10, 12, 15 Hz`).
- **RTX 3050 CUDA AI Engine (`ai_engine.py`)**: `EEGNetLite` PyTorch CNN (`cuda:0`) + `scikit-learn` LDA hybrid classifier with **sub-second online baseline fine-tuning (`90.8 ms`)** and bilingual (`EN` / `IT`) offline biophysical or optional Groq Llama-3.3-70B scientific report generation.
- **Calibration & 6 Test Protocols (`protocols.py`)**: Guided `30s` / `60s` Screen-Fixation Baseline with head-stillness guard, plus Berger Alpha Blocking, interactive Stroop Cognitive Stress, 12 Hz SSVEP Flicker, C3 Motor Mu ERD, IMU NLMS Motion Benchmark, and Dry-Saline Electrode Audit.
- **Hardware Safety & Thermal Watchdog (`telemetry_safety.py`)**: Live monitoring of `i7-12650H` CPU/RAM, `RTX 3050` GPU temp/VRAM, forearm NTC temp (`>= 39.5 C`), Component Bay temp, LiPo voltage, and mandatory **AC Mains + USB Galvanic Isolation Alert**.

---

## v7.0 Printable STL Catalog (`stl_v7/`)

All 15 STLs are compiled with OpenSCAD (`0` warnings, `zmin = 0.00`, `0` supports):

| File | Dimensions (`mm`) | Volume | Est. Bambu A1 Mass |
| :--- | :--- | :--- | :--- |
| `stl_v7/04a_Component_Bay_v7_Base.stl` | `88.0 x 84.0 x 14.8` | `28.29 cm3` | `~31.6 g` |
| `stl_v7/04b_Component_Bay_v7_Lid.stl` | `88.0 x 84.0 x 10.0` | `13.61 cm3` | `~15.2 g` |
| `stl_v7/04_Component_Bay_v7_Print_Both_A1.stl` | `184.0 x 84.0 x 14.8` | `41.90 cm3` | `~46.8 g` |
| `stl_v7/05_QuickSlide_Bridge_LowProfile_v7.stl` | `73.8 x 79.8 x 37.5` | `19.80 cm3` | `~22.1 g` |
| `stl_v7/06_Universal_Snap_Sled_v7.stl` | `70.6 x 81.0 x 5.0` | `9.26 cm3` | `~10.3 g` |
| `stl_v7/05b_QuickSlide_Bridge_Sled_Pins_A1.stl` | `160.2 x 91.4 x 37.5` | `29.35 cm3` | `~32.8 g` |
| `stl_v7/07_LiPo_Snap_Vault_v7.stl` | `95.0 x 66.8 x 16.7` | `14.15 cm3` | `~15.8 g` |
| `stl_v7/08b_Ear_Clips_Pair_A1_A2_v7.stl` | `51.2 x 55.4 x 8.4` | `6.24 cm3` | `~7.0 g` |
| `stl_v7/09_Biometric_Watch_Print_Both_A1.stl` | `97.3 x 68.0 x 10.8` | `13.14 cm3` | `~14.7 g` |
| `stl_v7/10_Travel_Pack_12xClips_6xTips_A1.stl` | `111.4 x 60.2 x 16.1` | `16.52 cm3` | `~18.4 g` |

---

## Attribution & License

Original hardware designs (`cad_v7/`, `cad_v6/`, `cad_v4/`) are released under [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md). Software (`software/`) is licensed under GPL-3.0 ([LICENSE](LICENSE)). Third-party Ultracortex Mark IV meshes are credited in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
