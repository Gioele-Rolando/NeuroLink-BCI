# NeuroLink BCI v8.0 - Specifiche Meccaniche, NeuroBand, Ear Clips e Cablaggio

Autore: Gioele Rolando (`@Gioele-Rolando`)
Licenza Hardware: [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)
Checklist Viaggio & Stampa: [LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md](LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md)
Studio 3D Interattivo: [NeuroLink_Complete_BCI_Studio.html](NeuroLink_Complete_BCI_Studio.html)

---

## 1. Novita Principali Revisione v8.0

1. **NeuroBand v8.0 (`cad_v8/09_NeuroBand_Biometric_Bracelet_v8_0.scad`, `39.0 x 36.0 x 11.4 mm`, `~11.0 g`)**:
   - Capsula compatta da polso composta da `09a_NeuroBand_Skin_Saddle_v8` (finestra ottica `MAX30102` + pozzetto `NTC 10k` isolato termicamente a `+10.5 mm`), `09b_NeuroBand_Crown_Bezel_v8` e due anse articolate `09c_NeuroBand_Articulated_Cuff_v8` per semi-cinturino da `22 mm`.
   - Tasca posteriore **`6P BIO`** verso Wire-Pro Bay + porta frontale pass-through **`3P GSR`** per collegare comodamente il tuo sensore rosso `Elegoo` separato sul palmo o sulle dita.
2. **Clinical Comfort Ear Clips v8.0 (`cad_v8/08_Clinical_Comfort_Ear_Clip_v8_0.scad`, `33.7 x 12.7 x 9.6 mm`, `~1.4 g` cad.)**:
   - Volume ridotto del 60% rispetto alla v7 con cerniera elastica `C-flex`, gap a riposo da `2.40 mm`, pad smussati e marcatura chiara **`A1`** (lobo sinistro `1.65V REF`) e **`A2`** (lobo destro `GND Bias`).
   - Gole interne per 2 spire di filo `30 AWG` rame argentato + asola di scarico posteriore ottimizzata per il giro del filo **sopra l'orecchio (over-ear helix)** dentro le clip `10a`.
3. **Component Bay v8.0 Wire-Pro (`cad_v8/04_Component_Bay_v8_0_WirePro.scad`, `88.0 x 84.0 x 14.8 mm`)**:
   - **Pavimento Liscio (`2.0 mm`)** sotto i vani PCB per posare i 3 strati: Nastro Alluminio collegato alla torretta **`ALU GND` (`[-34.5, -24.5]`)**, Nastro Plastica isolante e Biadesivo PCB.
   - **Porte USB-C alzate (`Z_center = 5.8 mm`)** per compensare i 3 nastri (`ESP32-S3` a `X = -18.0`, `HC-5509` a `X = +19.0`).
   - **6 Canali Interni Guida-Filo (`h = 4.6 mm`, dentini a 45 gradi)** che bloccano tutti i cavi `30 AWG`, con vano Pettine Potenza `3.3V / GND` (`24.0 x 6.8 mm @ [-15.5, -10.0]`), condensatore `100 uF`, sede universale `IMU MPU-9250/GY-521` (`[0.0, +3.0]`) e coperchio con scritta incisa `NEUROLINK v8.0`.
4. **Ponte Quick-Slide Basso e Incastro Nuca Tool-Free (`05`, `06`, `07`)**:
   - Altezza minima **`bridge_h = 37.5 mm`** lasciando un portale `48.2 x 40 mm` libero sia su `Oz` che su `POz`.
   - **Sole 4 viti M3 su `Plane 8`**: `05_Bridge`, `06_Sled`, `07_LiPo_Vault` e `04_Bay_v8` scattano a pressione senza cacciavite e si sfilano in 1 secondo.
5. **Pack Viaggio (`10_Ultracortex_Cable_Clip_and_Stabilizer_v8_0.scad`)**:
   - `10a_Ultracortex_Strut_Cable_Clip_v8` (aggancio sugli archi M4) + `10b_Stabilizer_Comfort_Tip_v8` (punte sferiche comfort `Ø16.4 mm` per i `4x` Octabolt stabilizzatori).

---

## 2. Riepilogo Verifica Geometrica e Software Suite

- **Audit STL 3D `stl_v8/`**: tutti i `16` file compilati con `0` warning OpenSCAD e `zmin = 0.00` (stampa piatta senza supporti su Bambu Lab A1).
- **Render Cycles OptiX & Manichini 3D (`renders_v8/`, `assets/models/`)**: tutti i pezzi v8.0 validati su testa umana `LeePerrySmith` (CC BY 3.0) e avambraccio anatomico 3D.
- **NeuroLink Pro v7.0 (`software/neurolink_pro/`)**: suite Python (`FastAPI` + `WebSockets`) con DSP `SciPy` (`250 Hz`, Notch `50 Hz`, filtro adattivo `MPU-9250 NLMS`), classificatore `PyTorch CUDA EEGNetLite` su **`NVIDIA GeForce RTX 3050`** (`90.8 ms`), calibrazione guidata `30s / 60s`, `6` protocolli cognitivi, watchdog elettrico `AC + USB` e analista AI bilingue `IT/EN`.
