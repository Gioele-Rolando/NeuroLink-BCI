# NeuroLink BCI v4.2 Hex-Light — Documentazione Costruttiva Finale

**Sistema:** Casco EEG Multimodale 4 Canali con Elettrodi Attivi **Full Octa** (`WCMCU-333` + `Pogo 6P` + `stl/a.stl`) + IMU `MPU-9250/6500` + Braccialetto Biometrico (`MAX30102` + `GSR` + `NTC`) + Stimolatore `Arduino Uno SSVEP`  
**Telaio:** OpenBCI Ultracortex Mark IV (Taglia Medium) — Montaggio posteriore su `Plane 8` (`14.86°`) tramite **Spider Mount** (`-14.0 mm` offset sotto `POz`)  
**Stampante target:** Bambu Lab A1 (`0.16–0.20 mm`, generatore pareti Arachne, `2` pareti, `15%` infill Gyroid, **100% support-free**)

---

## 1. File Generati e Struttura Organizzata (`v4.2`)

- **Sorgenti Parametrici OpenSCAD (`cad_v4/` & Root):**
  - Scena Master Casco Completo v4.2: [00_Master_Full_Helmet_v4_2.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/cad_v4/00_Master_Full_Helmet_v4_2.scad) (sincronizzata su [Full_Helmet_NeuroLink_Assembly.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/Full_Helmet_NeuroLink_Assembly.scad))
  - Supporto Pogo Elettrodo Attivo v6.1: [01_Pogo_Eholder_Definitivo_v6_1.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/cad_v4/01_Pogo_Eholder_Definitivo_v6_1.scad)
  - Clip Opzionale Cappuccio Octabolt v1: [03_Octabolt_Cap_Lock_v1.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/cad_v4/03_Octabolt_Cap_Lock_v1.scad)
  - Component Bay v4.2 Hex-Light (Zero-Viti su PCB/Lid): [04_Component_Bay_v4_2_HexLight.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/cad_v4/04_Component_Bay_v4_2_HexLight.scad)
  - Spider Mount Casco + Futuro LiPo Pod: [05_Helmet_Spider_and_Battery_Pod_v4_2.scad](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/cad_v4/05_Helmet_Spider_and_Battery_Pod_v4_2.scad)
- **Modelli STL Pronti per Bambu Studio (`stl_v4/`):**
  - [01_Pogo_Eholder_v6_1.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/01_Pogo_Eholder_v6_1.stl) (`1.21 cm³` · `1.50 g` solido / `~1.3 g` sliced · copia esatta di [stl/a.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl/a.stl)) — stampane **4×**
  - [02a_WCMCU333_Cap_v4_1_Base.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/02a_WCMCU333_Cap_v4_1_Base.stl) (`4.61 cm³` · `5.72 g` solido) + [02b_WCMCU333_Cap_v4_1_Lid.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/02b_WCMCU333_Cap_v4_1_Lid.stl) (`1.43 cm³` · `1.77 g` solido) — stampane **4×**
  - [03_Octabolt_Cap_Lock_v1.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/03_Octabolt_Cap_Lock_v1.stl) (`4.48 cm³` · `5.55 g` solido · `Z=[0.00, 26.15]`, *opzionale non necessario sui Full Octa già a frizione*)
  - [04a_Component_Bay_Base.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/04a_Component_Bay_Base.stl) (`11.73 cm³` · `14.55 g` solido · `82.0 × 80.0 × 12.6 mm`)
  - [04b_Component_Bay_Lid.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/04b_Component_Bay_Lid.stl) (`7.74 cm³` · `9.59 g` solido · `82.0 × 80.0 × 8.0 mm`)
  - **Piatto Unico A1 (Base + Lid):** [04_Component_Bay_Print_Both_A1.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/04_Component_Bay_Print_Both_A1.stl) (**`19.47 cm³` totali** · `24.15 g` al 100% solido / **`~20.8 g` effettivi Bambu Studio**)
  - [05_Helmet_Spider_Mount.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/05_Helmet_Spider_Mount.stl) (`4.89 cm³` · `6.06 g` solido · `~5.2 g` sliced · offset `-14.0 mm` anti-collisione `POz`)
  - [06_Future_LiPo_Pod_Base.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/06_Future_LiPo_Pod_Base.stl) (`8.43 cm³` · `10.45 g` solido · `~9.0 g` sliced · espansione futura LiPo `3.7V` + `SR250` + `SS12D00`)
  - [07_Ear_Clip.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/07_Ear_Clip.stl) (`1.34 cm³` · `1.66 g` solido · stampane **2×**) & [08_Strut_Cable_Clip.stl](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/stl_v4/08_Strut_Cable_Clip.stl) (`0.30 cm³` · `0.37 g` solido · stampane **10×**)
- **Render Studio Hi-Res & Tavole Tecniche (`renders_v4/`):**
  - Full Octa Reale Chiuso & Esploso: [01_Gruppo_Elettrodo_Attivo_v4_1_Esploso_e_Chiuso.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/01_Gruppo_Elettrodo_Attivo_v4_1_Esploso_e_Chiuso.png)
  - Component Bay v4.2 Interno + 5 PCB: [02_Component_Bay_v4_2_HexLight_Interno_5PCB.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/02_Component_Bay_v4_2_HexLight_Interno_5PCB.png)
  - Stack Nuca (Spider + LiPo Pod + Bay + Lid): [03_Stack_Nuca_Spider_LiPo_ComponentBay.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/03_Stack_Nuca_Spider_LiPo_ComponentBay.png)
  - Casco Completo v4.2 Assemblato & Cablato: [04_Casco_Completo_v4_2_Assemblato_Cablato.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/04_Casco_Completo_v4_2_Assemblato_Cablato.png)
  - Casco Completo v4.2 Esploso Totale: [05_Casco_Completo_v4_2_Esploso_Totale.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/05_Casco_Completo_v4_2_Esploso_Totale.png)
  - Tavola Pianta Component Bay & Sequenza Saldature: [Tavola_Component_Bay_v4_2_Saldature.png](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/Tavola_Component_Bay_v4_2_Saldature.png)
  - **Sagoma di Verifica 1:1 Stampabile su A4:** [Sagoma_1a1_Component_Bay_v4_2_A4.pdf](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/renders_v4/Sagoma_1a1_Component_Bay_v4_2_A4.pdf)
- **Studio 3D Interattivo Completo (Offline — Mesh Reali `stl_v4/`):**
  - [NeuroLink_Complete_BCI_Studio.html](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/NeuroLink_Complete_BCI_Studio.html) (sincronizzato su [Exploded_View_NeuroLink_Ultracortex.html](file:///c:/Users/gioro/Desktop/NeuroLinkEEG/Exploded_View_NeuroLink_Ultracortex.html))

---

## 2. Architettura Component Bay v4.2 Hex-Light (`82.0 × 80.0 × 13.8 mm`)

- **Fissaggio Zero-Viti sui PCB e sul Coperchio:**
  - I 5 moduli poggiano su **biadesivo in schiuma 3M** dentro **angoli a L aperti** ad alta tolleranza (`tol = 2.0 mm` sui due ADC; `tol = 1.6 mm` su IMU e caricatore; `tol = 1.4 mm` su ESP32):
    1. `2× CJMCU-1220` (`20.0 × 22.0 mm`) @ `[-12.6, +25.2]` e `[+12.6, +25.2]` (`tol = 2.0 mm`).
    2. `MPU-9250/6500` **bare senza pin** (`26.0 × 15.0 mm`) @ `[0.0, +1.5]` (`tol = 1.6 mm`) centrata su **2× pioli Ø2.1 × 1.3 mm** a `(±10.16, -2.90)`.
    3. `ESP32-S3 SuperMini` (`18.0 × 23.5 mm`) @ `[-12.5, -26.85]` con accesso `USB-C` centrato a `X = -12.5`.
    4. `HC-5509 Charger` (`20.0 × 27.0 mm`) @ `[+13.2, -25.10]` con finestra `USB-C` sfalsata di **`+1.5 mm`** (`X = +14.7`).
  - **Culla centrale `100 µF + Nodo 1.65V VREF`** @ `[+0.2, -25.5]` e **passaggio inferiore LiPo** @ `[-5.5, -10.5]`.
  - **7 Tasche Drop-in Dupont (`Z = 9.5 mm`)**: inserisci i connettori femmina dall'alto con micro-goccia di colla B7000; chiudendo `04b_Component_Bay_Lid` (4 clip flessibili a scatto diagonali con gusset alla radice), la striscia pressore + la **nervatura verticale anti-push a `|X| = 26.7 mm`** impediscono ogni arretramento quando inserisci le spine esterne.
  - Solo **4× fori M3 liberi d'angolo (`±30.5, ±29.5 mm`, `Ø3.4 mm`)** per fissare la scatola su `Spider Mount` (e opzionalmente sul `Future LiPo Pod` a sandwich).

---

## 3. Regole Critiche di Cablaggio & Ordine Saldature (Step 1–7)

> [!CAUTION]
> **REGOLE HARDWARE CRITICHE:**
> 1. **`HC-5509 OUT+` -> pin `5V` di `ESP32-S3`** (il regolatore LDO interno dell'ESP32 genera `3.3V` stabili). **MAI** collegare `HC-5509 OUT+` al pin `3V3`!
> 2. **`2× CJMCU-1220`:** ponticellare il pad **`CLK -> GND`** su entrambi i moduli ADC per abilitare l'oscillatore interno.
> 3. **Full Octa (`WCMCU-333`):** alimentazione su **`3.3V`**, **`VIN-` ponticellato con `VREF` (`1.65V`)**; sul Dupont 4P femmina a filo: `Pin 1: 3.3V · Pin 2: 1.65V REF · Pin 3: GND · Pin 4: OUT`.
> 4. **Molla conica interna all'Octabolt:** punta **stretta (`Ø5 mm`) in basso** calzata sul codolo di `stl/a.stl`, base **larga (`Ø7 mm`) in alto** a contatto col tetto di `Cap v4.1`.

1. **Preparazione moduli:** dissalda la barra dritta su `MPU-9250`; ponticella `CLK->GND` sui 2 `CJMCU-1220`; ponticella `VIN- <-> VREF` sui 4 `WCMCU-333`.
2. **Alimentazione sicura:** salda `HC-5509 OUT+ -> ESP32 5V` e `GND` comune.
3. **Nodo `1.65V VREF + 100 µF`:** partitore `10 kΩ / 10 kΩ` da `3.3V` + condensatore `100 µF` nella culla `[+0.2, -25.5]` -> tutti i Pin 2 Dupont (`CH1..CH4` + `EAR Pin 1`).
4. **Bus `SPI` & `I2C`:** `SCK/MOSI/MISO` condivisi sui 2 ADC + `CS1/CS2` (`GPIO10/GPIO6`) e `DRDY1/DRDY2` (`GPIO4/GPIO7`); `MPU-9250` su `I2C` (`GPIO8/9`, `0x68`).
5. **Posa su Biadesivo 3M:** incolla i 5 PCB negli angoli a L aperti (allinea `MPU-9250` sui 2 pioli `Ø2.1`).
6. **Tasche Drop-in Dupont:** posa dall'alto i 7 header femmina su `Z = 9.5 mm` con una goccia di B7000.
7. **Chiusura & Casco:** chiudi `Lid v4.2` a scatto (fermo `|X|=26.7`) e serra le **4× viti M3** sullo `Spider Mount` fissato a `Plane 8` del casco.
