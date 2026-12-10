# Third-Party Notices and Upstream Attributions

NeuroLink BCI builds upon the open-source hardware and software projects below. All original NeuroLink v4.2 hardware, active electrode adaptations, wiring architecture, and host/WebGL visualization code remain the original work of **Gioele Rolando (`@Gioele-Rolando`)**.

---

## 1. OpenBCI Ultracortex Mark IV (Base Headset Frame & Octabolt Context)
- **Project:** OpenBCI Ultracortex Mark IV (`https://github.com/OpenBCI/Ultracortex`)
- **Authors:** OpenBCI Inc. and Contributors
- **Usage in NeuroLink BCI:**
  - The NeuroLink Spider Mount (`05_Helmet_Spider_Mount.stl`) and Full Octa electrode stack mate mechanically with the **OpenBCI Ultracortex Mark IV (Medium)** headset frame (`Plane 8` mount geometry and `M4_Hardware_09_Octabolt` thread/octa-head dimensions).
  - Unmodified standalone OpenBCI CAD/STL files (`ultracortex_m4_official/`, `reference_openbci/`) are excluded via `.gitignore` and should be downloaded from the official [OpenBCI/Ultracortex](https://github.com/OpenBCI/Ultracortex) repository for helmet frame printing.
  - Inside `stl_bundle.js` (used solely to render the assembled 3D headset viewer in `index.html` and `NeuroLink_Complete_BCI_Studio.html`), simplified preview mesh buffers for the Ultracortex Mark IV front/back frame and Octabolt are bundled to visualize physical fitment alongside Gioele Rolando's original NeuroLink v4.2 parts.

---

## 2. Three.js & OrbitControls (`js/`)
- **Files:** `js/three.min.js`, `js/OrbitControls.js`
- **Project:** Three.js (`https://github.com/mrdoob/three.js`)
- **License:** MIT License (`Copyright (c) 2010-2026 three.js authors`)
- **Usage:** Client-side WebGL rendering and camera orbit controls for the interactive 3D workbench.
