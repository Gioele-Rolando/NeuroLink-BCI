# NeuroLink BCI v7.0 Snap-Interlock Pro - Specifiche Meccaniche, Cablaggio e Software

Autore: Gioele Rolando
Licenza Hardware: [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)
Checklist Viaggio & Stampa: [LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md](LISTA_STAMPA_VIAGGIO_E_ASSEMBLAGGIO.md)
Studio 3D Interattivo: [NeuroLink_Complete_BCI_Studio.html](NeuroLink_Complete_BCI_Studio.html)

---

## 1. Miglioramenti Chiave Revisione v7.0

1. **Component Bay v7.0 Wire-Pro (`88.0 x 84.0 x 16.6 mm`)**:
   - **Pavimento 100% Liscio (`2.0 mm`)** sotto i vani PCB per incollare senza bolle i 3 strati: Nastro Alluminio (`~0.10 mm`) collegato alla torretta dedicata **`ALU GND` (`[-34.5, -24.5]`)**, Nastro Plastica isolante (`~0.18 mm`), Biadesivo PCB (`~1.0 mm`).
   - **Porte USB-C alzate (`Z_center = 5.8 mm`)** per compensare lo spessore dei 3 nastri (`ESP32-S3` a `X = -18.0`, `HC-5509` a `X = +19.0`).
   - **6 Canali Interni Guida-Filo (`h = 4.6 mm`, dentini di ritenzione a 45 gradi)**: immobilizzano tutti i cavi `30 AWG`, separando canali analogici (`X = -30.0`), ponte ADC (`X = 0.0`), SPI digitale (`X = -16.8`), vano Pettine Potenza Stella `3.3V / GND` (`24.0 x 6.8 mm @ [-15.5, -10.0]`), condensatore `100 uF` (`[-0.8, -29.2]`) e ramo `EAR / BIO / SYNC` (`X = +30.0`).
   - **Sede IMU Universale (`[0.0, +3.0]`, `27.4 x 17.6 mm`)**: ospita sia `MPU-9250/6500` (`26 x 15 mm`) sia `GY-521` (`21 x 16 mm`) senza pioli centrali d'ostacolo.
2. **Ponte Quick-Slide Basso e Incastro Nuca Zero-Viti (`05`, `06`, `07`)**:
   - Altezza del ponte ridotta al minimo meccanico possibile (**`bridge_h = 37.5 mm`**, `-4.5 mm` rispetto a v6.0) mantenendo gioco completo su tutti i bulloni posteriori (`Oz behind_s = 40.61 mm`, `POz = 40.92 mm` contro tappo `37.3 mm`).
   - **Uniche 4 viti M3 su `Plane 8`**: tra Ponte, Slitta (`06_Universal_Snap_Sled_v7`), Vault Batteria (`07_LiPo_Snap_Vault_v7`, `11.0 mm`) e Bay v7.0 lo stack si chiude **a scatto tool-free** con 4 artigli laterali a sbalzo a `(±44.0, ±23.5)` e si sfila in 1 secondo.
3. **Pack Viaggio (`10_Ultracortex_Cable_Clip_and_Stabilizer_v7_0.scad`)**:
   - `10a_Ultracortex_Strut_Cable_Clip_v7`: aggancio a scatto calibrato sugli archi Ultracortex M4 (`6.80 x 5.95 mm`) con pettine superiore a 4 canali `30 AWG`.
   - `10b_Stabilizer_Comfort_Tip_v7`: sfera anatomica traspirante `Ø16.4 mm` con stelo a scatto `Ø11.15 / Ø13.10 mm` per i 4 Octabolt filettati extra usati come stabilizzatori frontale, occipitale e temporali.

---

## 2. Riepilogo Verifica Geometrica e Software Suite

- **Audit STL 3D `stl_v7/`**: tutti i `15` file compilati con `0` warning OpenSCAD e `zmin = 0.00` (stampa piatta senza supporti). Clearance verificata in modalita Wireless (`Bridge+Sled+LiPo+Bay`) e Direct USB (`Bridge+Sled+Bay`) su `Oz`, `POz`, `O1` e `O2`.
- **NeuroLink Pro v7.0 (`software/neurolink_pro/`)**: suite Python (`FastAPI` + `WebSockets`) con DSP `SciPy` a `250 Hz`, filtro Notch `50 Hz` (`68.8 dB`), filtro adattivo `MPU-9250 NLMS` a `96` pesi (`25.6 dB` cancellazione movimento), classificatore `PyTorch CUDA EEGNetLite` su **`NVIDIA GeForce RTX 3050`** (`90.8 ms` calibrazione locale), calibrazione guidata a schermo da **`30s` / `60s`**, `6` protocolli di test automatici (`Berger`, `Stroop`, `SSVEP CCA`, `Motor Mu`, `IMU NLMS`, `Audit Sensori`), watchdog termico/sicurezza `AC + USB` e analista AI bilingue `IT/EN` (offline + Groq API opzionale).
