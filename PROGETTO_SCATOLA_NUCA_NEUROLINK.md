# NeuroLink BCI v6.0 Structural Pro - Specifiche Meccaniche e Assemblaggio

Autore: Gioele Rolando
Licenza Hardware: [CC BY-NC-SA 4.0](LICENSE-HARDWARE.md)
Studio 3D Interattivo: [NeuroLink_Complete_BCI_Studio.html](NeuroLink_Complete_BCI_Studio.html)

---

## 1. Novita della Revisione v6.0 Structural Pro

Con nessun limite di filamento, tutta la meccanica posteriore e indossabile e stata riprogettata per massima rigidita strutturale, ventilazione termica completa, compatibilita 100% con i bulloni posteriori `Oz` e `POz` e protezione di tutti i sensori biometrici:

1. **Component Bay v6.0 Pro (`04a_Base` + `04b_Lid`)**: guscio rinforzato `86.0 x 82.0 x 15.2 mm` con pareti da `2.2 mm`, fondo pieno da `1.8 mm` predisposto per schermatura Faraday, coperchio a lamelle (`1.8 mm`) con ganci a scatto diagonali e feritoie di raffreddamento. Ritenzione ad L aperta (`+2.0 mm` sui due `CJMCU-1220`, `+1.6 mm` su `ESP32-S3 SuperMini`, `MPU-9250/6500` e carica `HC-5509`), pioli conici `Ø2.25->1.75 mm` per IMU, e 7 tunnel Dupont con rinforzo a 45 gradi (`BIO 6P` da `15.9 mm`, `SYNC 3P` da `8.3 mm`, ingressi EEG e alimentazione).
2. **Quick-Slide Bridge Mount, Sled X-Truss e LiPo Safety Vault (`05`, `06`, `07`)**: ponte posteriore ad arco alto `42.0 mm` avvitato sulle 4 borchie M3 originali di `Plane 8` del casco OpenBCI Ultracortex Mark IV (`(±24.25, +24.55)` e `(±17.63, -24.55)`, `bore_d = 3.50 mm`). Include un portale aperto `48.2 x 40.0 mm` centrato su `Oz` e spazio superiore aperto sopra `POz` per avvitare e sbloccare entrambi gli Octabolt senza rimuovere il pacco elettronica. Una leva a pollice con finecorsa da `2.0 mm` sblocca in 1 secondo la slitta `06_QuickSlide_Sled_Plate` (4 sedi esagonali prigioniere M3 a `(±30.5, ±29.5)`) insieme al box batteria chiuso `07_LiPo_Safety_Vault` (`2.0 mm` pareti, `1.8 mm` fondo, asole Velcro, alloggiamento fusibile autoripristinante `SR250` e protezioni interruttore).
3. **Ergo Ear Clips `A1` / `A2` (`08_Ergo_Ear_Clip_v6`)**: clip auricolare monoblocco a pinza inversa (`51.2 x 25.4 x 8.4 mm`) con snodo a S flessibile, molla posteriore ad Omega da `1.8 mm` e apertura a riposo di `2.20 mm`. Quattro passanti `Ø1.35 mm` con cave da `0.9 mm` permettono di tessere il filo nudo in rame argentato PTFE `30 AWG (UL1423)` direttamente sulla superficie di contatto senza stagnare su PLA, piu scarico trazione posteriore.
4. **Biometric Watch Bay v6.0 (`09a_Saddle_Base` + `09b_Top_Bezel`)**: cassa ergonomica da polso/avambraccio (`R = 72 mm` curvatura anatomica, passanti cinturino `22.6 x 3.4 mm` per semi-cinturino standard da `22 mm`) che integra lungo l'asse dell'avambraccio tutti i sensori biometrici: finestra ottica inferiore `+0.8 mm` per `MAX30102` PPG/SpO2, pozzetto termicamente isolato `Ø4.2 mm` per termistore cutaneo `10k NTC` a `16.5 mm` di interasse, finestra superiore `39.0 x 16.4 mm` per le tracce dorate del sensore GSR (`Elegoo Water Level Detection Sensor` `62.0 x 20.0 x 1.6 mm`), e porta `6P BIO` Dupont a filo cassa.

---

## 2. Verifica Geometrica 3D delle Collisioni (`Oz`, `POz`, `O1`, `O2`)

Tutte le distanze sono campionate direttamente dalle mesh STL in coordinate `Plane 8` dopo la compilazione finale:

| Nodo 10-20 | Raggio Libero Stelo (`> 10.5 mm`) | Raggio Libero Ghiera (`> 15.0 mm`) | Spazio Posteriore | Esito |
| :--- | :--- | :--- | :--- | :--- |
| `Oz` | `14.40 mm` | `20.16 mm` | `44.86 mm` (Cap `37.3 mm`, Lock `39.5 mm`) | PASS |
| `POz` | `20.10 mm` | `27.37 mm` | `45.40 mm` | PASS |
| `O1` | `18.60 mm` | `22.39 mm` | `999.00 mm` (libero) | PASS |
| `O2` | `18.71 mm` | `23.25 mm` | `999.00 mm` (libero) | PASS |

Allineamento fori M3 `(±30.5, ±29.5)` su `04a`, `06` e `07`: `r = 1.69 mm` (`Ø = 3.39 mm`).

---

## 3. Catalogo Parti STL v6.0 (`stl_v6/`) e Pesi

| File STL | Dimensioni (`mm`) | Volume Solido | Peso (Solido / Profilo A1) |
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

---

## 4. Parametri di Stampa 3D (Bambu Lab A1, Zero Supporti)

- **Scocca Elettronica, Ponte Quick-Slide, LiPo Vault e Watch Bay**: altezza strato `0.20 mm`, generatore pareti `Arachne`, `3` pareti perimetrali, riempimento `20% Gyroid`, nessun supporto (`0 supports`).
- **Clip Auricolari (`08_Ergo_Ear_Clip_v6` / `08b_Ear_Clips_Pair_A1_A2`)**: altezza strato `0.16 mm`, `Arachne`, `4` pareti perimetrali (molla ad Omega e cerniera a S piene e robuste), nessun supporto.

---

## 5. Cablaggio Porta `BIO 6P` (Watch Bay -> Component Bay)

Tutti i conduttori verso il braccio passano in un unico connettore Dupont `6P` (`15.9 mm`) in cavo silicone flessibile `30 AWG`:

1. `3V3`: alimentazione logica `MAX30102` e partitore termistore `10k`
2. `GND`: massa comune schermata
3. `SDA`: bus I2C dati `MAX30102` (condiviso con IMU)
4. `SCL`: bus I2C clock `MAX30102` (condiviso con IMU)
5. `GSR_A0`: uscita analogica conduttanza cutanea dal modulo rosso `Elegoo`
6. `NTC_A1`: nodo partitore `10k NTC + 10k` temperatura cutanea
