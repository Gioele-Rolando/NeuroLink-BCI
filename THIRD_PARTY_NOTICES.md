# Third-Party Notices and Upstream Attributions

NeuroLink BCI builds upon the open-source hardware and software assets below. All original NeuroLink v8.0 hardware (`cad_v8/`, `cad_v7/`, `cad_v6/`, `cad_v4/`), NeuroBand v8.0 wearable bracelet, Clinical Comfort Ear Clips, Wire-Pro Component Bay, low-profile Snap-Stack mount, and NeuroLink Pro DSP/CUDA software remain the original work of **Gioele Rolando (`@Gioele-Rolando`)**.

---

## 1. OpenBCI Ultracortex Mark IV (Base Headset Frame & Octabolt Context)
- **Project:** OpenBCI Ultracortex Mark IV (`https://github.com/OpenBCI/Ultracortex`)
- **Authors:** OpenBCI Inc. and Contributors
- **Usage in NeuroLink BCI:**
  - The NeuroLink Low-Profile Bridge (`05_QuickSlide_Bridge_LowProfile_v8.stl`), Comfort Stabilizer Tips (`10b`), Strut Cable Clips (`10a`), and Full Octa electrodes mate mechanically with the OpenBCI Ultracortex Mark IV (Medium) frame (`Plane 8` mount geometry and `M4_Hardware_09_Octabolt` dimensions).
  - Unmodified standalone OpenBCI CAD/STL files (`ultracortex_m4_official/`, `reference_openbci/`) are excluded via `.gitignore` and should be downloaded directly from [OpenBCI/Ultracortex](https://github.com/OpenBCI/Ultracortex).
  - Simplified preview mesh buffers for the Ultracortex Mark IV front/back frame and Octabolt are bundled inside `stl_bundle.js` solely to render 3D headset fitment in the WebGL studio.

---

## 2. Three.js & OrbitControls (`js/`)
- **Files:** `js/three.min.js`, `js/OrbitControls.js`
- **Project:** Three.js (`https://github.com/mrdoob/three.js`)
- **License:** MIT License (`Copyright (c) 2010-2026 three.js authors`)
- **Usage:** Client-side WebGL rendering and camera orbit controls for the interactive 3D workbench.

---

## 3. 3D Human Head Reference Mesh (`assets/models/LeePerrySmith.glb`)
- **Asset:** Infinite-Realities 3D Head Scan (Lee Perry-Smith)
- **Author:** Lee Perry-Smith (Infinite-Realities Ltd.) via Three.js example models
- **License:** Creative Commons Attribution 3.0 (`CC BY 3.0`)
- **Usage:** Anatomically scaled reference head bust used strictly for headset fitment renders (`renders_v8/`) and the optional toggleable `3D Head` reference layer inside the WebGL hardware viewer.

---

## 4. Web Fonts (`assets/fonts/`)
- **Typefaces:** `Space Grotesk`, `Plus Jakarta Sans`, `JetBrains Mono`
- **License:** SIL Open Font License 1.1 (`OFL-1.1`)
- **Usage:** Locally bundled WOFF2 fonts served directly from `assets/fonts/` with zero external third-party font tracking requests.
