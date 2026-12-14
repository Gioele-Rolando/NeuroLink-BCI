# NeuroLink BCI v6.0 Structural Pro

Multimodal 4-channel EEG and forearm biometric headset built on the OpenBCI Ultracortex Mark IV (Medium) frame. Designed, wired, modeled in OpenSCAD, and validated in hardware by Gioele Rolando.

- **Interactive Showcase & Signal Lab**: [gioele-rolando.github.io/NeuroLink-BCI](https://gioele-rolando.github.io/NeuroLink-BCI/)
- **3D Studio Workbench**: [NeuroLink_Complete_BCI_Studio.html](NeuroLink_Complete_BCI_Studio.html)
- **Hardware License**: [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)

---

## Architecture Overview (v6.0 Structural Pro)

1. **NeuroLink Component Bay v6.0 Pro (`04a_Base` + `04b_Lid`)**
   Armored `86.0 x 82.0 x 15.2 mm` rear enclosure (`2.2 mm` perimeter walls, `1.8 mm` solid Faraday-ready floor, `1.8 mm` louver-vented snap lid). Houses `ESP32-S3 SuperMini`, dual `CJMCU-1220` (`ADS1220`) 24-bit ADCs, bare `MPU-9250/6500` IMU on tapered `Ø2.25->1.75 mm` registration pips, and `HC-5509` charger. Open L-corner retention (`+2.0 mm` ADCs, `+1.6 mm` IMU/ESP/charger) and 7 gusseted 45-degree Dupont tunnels including `BIO 6P (15.9 mm)` and `SYNC 3P (8.3 mm)`.
2. **Quick-Slide Bridge Mount, X-Truss Sled & LiPo Safety Vault (`05`, `06`, `07`)**
   Heavy-duty `42.0 mm` standoff arch bolted directly to Ultracortex Mark IV `Plane 8` (`(±24.25, +24.55)` and `(±17.63, -24.55)` M3 bosses, `bore_d = 3.50 mm`). Features a `48.2 x 40.0 mm` open portal around `Oz` and open top clearance above `POz` so both rear Octabolt shafts and locking caps screw in unobstructed. Thumb latch with `2.0 mm` travel backstop detaches the X-truss `06_QuickSlide_Sled_Plate` (4 captive M3 hex-nut traps at `(±30.5, ±29.5)`) and enclosed `07_LiPo_Safety_Vault` (`2.0 mm` walls, `1.8 mm` floor, Velcro strap slots, `SR250` PPTC bay, switch guard ears) in 1 second.
3. **Compliant Reverse-Pinch Ear Clips (`08_Ergo_Ear_Clip_v6`)**
   Single-piece compliant `51.2 x 25.4 x 8.4 mm` seesaw clip (`A1` / `A2`) with S-flexure hinge, `1.8 mm` rear Omega bow-spring, and `2.20 mm` resting jaw gap. Four `Ø1.35 mm` wire eyelets and `0.9 mm` lacing grooves anchor bare `30 AWG UL1423` silver-plated PTFE wire without soldering onto PLA, plus a rear strain-relief hole.
4. **Biometric Watch Bay v6.0 (`09a_Saddle_Base` + `09b_Top_Bezel`)**
   Curved forearm watchpod (`R = 72 mm` anatomical saddle, `22.6 x 3.4 mm` strap slots for a `22 mm` semi-strap) uniting all three biometric sensors along the forearm axis: `MAX30102` PPG/SpO2 optical dome (`+0.8 mm` protrusion), thermally isolated `10k NTC` skin thermistor well (`Ø4.2 mm`, `16.5 mm` center spacing), top `Elegoo Water Level Detection Sensor` (`62.0 x 20.0 x 1.6 mm` red GSR module behind a `39.0 x 16.4 mm` finger-touch gold window), and a flush `6P BIO` Dupont socket.

---

## Verified Occipital Clearance Audit (3D Surface Sampled)

| Socket | Shaft Radius Margin | Cap Radius Margin | Rear Standoff Clearance | Status |
| :--- | :--- | :--- | :--- | :--- |
| `Oz` | `14.40 mm` (`> 10.5 mm`) | `20.16 mm` (`> 15.0 mm`) | `44.86 mm` (Cap `37.3`, Lock `39.5`) | PASS |
| `POz` | `20.10 mm` (`> 10.5 mm`) | `27.37 mm` (`> 15.0 mm`) | `45.40 mm` | PASS |
| `O1` | `18.60 mm` (`> 10.5 mm`) | `22.39 mm` (`> 15.0 mm`) | `999.00 mm` (unobstructed) | PASS |
| `O2` | `18.71 mm` (`> 10.5 mm`) | `23.25 mm` (`> 15.0 mm`) | `999.00 mm` (unobstructed) | PASS |

---

## v6.0 Printable STL Catalog (`stl_v6/`)

Every STL is compiled with OpenSCAD and audited manifold-clean (`0` warnings, `0` non-manifold edges).

| File | Footprint (`mm`) | Solid Volume | Weight (Solid / A1 Profile) |
| :--- | :--- | :--- | :--- |
| `stl_v6/04a_Component_Bay_v6_Base.stl` | `86.0 x 82.0 x 13.4` | `22.95 cm3` | `28.5 g` / `~25.6 g` |
| `stl_v6/04b_Component_Bay_v6_Lid.stl` | `86.0 x 82.0 x 9.6` | `12.98 cm3` | `16.1 g` / `~14.5 g` |
| `stl_v6/04_Component_Bay_v6_Print_Both_A1.stl` | `180.0 x 82.0 x 13.4` | `35.93 cm3` | `44.6 g` / `~40.1 g` |
| `stl_v6/05_QuickSlide_Bridge_Mount_v6.stl` | `73.8 x 80.3 x 42.0` | `20.89 cm3` | `25.9 g` / `~23.3 g` |
| `stl_v6/06_QuickSlide_Sled_Plate_v6.stl` | `70.6 x 80.5 x 5.4` | `10.34 cm3` | `12.8 g` / `~11.5 g` |
| `stl_v6/05b_QuickSlide_Mount_and_Sled_A1.stl` | `160.2 x 82.6 x 42.0` | `31.23 cm3` | `38.7 g` / `~34.8 g` |
| `stl_v6/07_LiPo_Safety_Vault_v6.stl` | `69.2 x 67.2 x 12.2` | `12.52 cm3` | `15.5 g` / `~14.0 g` |
| `stl_v6/08_Ergo_Ear_Clip_v6.stl` | `51.2 x 25.4 x 8.4` | `3.03 cm3` | `3.8 g` / `~3.4 g` |
| `stl_v6/08b_Ear_Clips_Pair_A1_A2.stl` | `51.2 x 55.4 x 8.4` | `6.07 cm3` | `7.5 g` / `~6.8 g` |
| `stl_v6/09a_Biometric_Watch_Saddle_Base.stl` | `53.6 x 68.0 x 7.4` | `6.08 cm3` | `7.5 g` / `~6.8 g` |
| `stl_v6/09b_Biometric_Watch_Top_Bezel.stl` | `41.0 x 68.0 x 10.8` | `7.05 cm3` | `8.7 g` / `~7.9 g` |
| `stl_v6/09_Biometric_Watch_Print_Both_A1.stl` | `97.3 x 68.0 x 10.8` | `13.14 cm3` | `16.3 g` / `~14.7 g` |

### Bambu Lab A1 Print Profile (0 Supports)

- **Structural parts (`04` to `07`, `09`)**: `0.20 mm` layer height, Arachne wall generator, 3 wall loops, 20% Gyroid infill, PLA+ / PETG, `0` supports.
- **Compliant ear clips (`08_Ergo_Ear_Clip_v6`, `08b_Ear_Clips_Pair_A1_A2`)**: `0.16 mm` layer height, Arachne, 4 wall loops (solid Omega spring & S-flexure), `0` supports.

---

## Repository Structure

- `cad_v6/`: Parametric OpenSCAD sources (`00_Master_Full_Helmet_v6_0.scad`, `04_Component_Bay_v6_0_Pro.scad`, `05_QuickSlide_Arch_and_LiPo_Vault_v6_0.scad`, `08_Ergo_Ear_Clip_v6_0.scad`, `09_Biometric_Watch_Bay_v6_0.scad`)
- `stl_v6/`: All 12 production STLs for v6.0 Structural Pro
- `renders_v6/`: Orthographic & assembly verification renders (`01` to `06`)
- `cad/` & `stl/`: Previous v4.x mechanical archive and Ultracortex M4 reference meshes
- `index.html`: Public showcase, interactive Three.js 3D viewport, and live hybrid EEG + ICA artifact cancellation simulator
- `NeuroLink_Complete_BCI_Studio.html` & `Exploded_View_NeuroLink_Ultracortex.html`: Standalone interactive 3D workbench with `Quick-Slide` detach preview and per-part exploded inspection
- `stl_bundle.js`: Embedded Three.js mesh bundle (`5.38 MB`, 15 pre-welded STL geometries)
- `PROGETTO_SCATOLA_NUCA_NEUROLINK.md`: Full Italian hardware specification & assembly guide

---

## Attribution & License

Mechanical CAD, electronics layout, firmware architecture, and documentation in this repository are original hardware work by Gioele Rolando and released under [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md). Third-party OpenBCI Ultracortex Mark IV reference meshes are credited in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
