# NeuroLink BCI v7.0 - Lista Stampa 3D Viaggio e Guida Assemblaggio Finale

Questa guida raccoglie tutto cio che hai gia pronto, cosa stampare su Bambu Lab A1 prima di partire senza stampante (incluse scorte extra), la posa dei 3 nastri (alluminio, plastica, biadesivo), i canali guida-filo interni e la regola di sicurezza per i pogo-pin umidi.

---

## 1. Inventario Materiale PLA (Gia Stampato vs Da Stampare)

### Gia Stampato e Pronto
- `1x` Casco OpenBCI Ultracortex Mark IV Medium (fronte + retro)
- `2x` Full Octa Attivi Completi (`01_Pogo_Eholder_v6_1` + pogo 6-pin + molla conica + `WCMCU-333` + `02a`/`02b` Cap)
- `4x` Octabolt Filettati Stabilizzatori (2 laterali tempie, 1 fronte centro, 1 retro centro)

### Da Stampare Ora (Kit Principale v7.0 - Bambu Lab A1, Zero Supporti)

| Componente | File STL | Quantita | Scorta Viaggio Consigliata | Peso A1 Stimato (per pz) |
| :--- | :--- | :--- | :--- | :--- |
| Bay Elettronica Pro v7 + Coperchio | `stl_v7/04_Component_Bay_v7_Print_Both_A1.stl` | `1` set | `+1x` `04b_Component_Bay_v7_Lid.stl` extra | `~46.8 g` (Lid `+15.2 g`) |
| Ponte Basso Quick-Slide + Slitta + 4 Pin | `stl_v7/05b_QuickSlide_Bridge_Sled_Pins_A1.stl` | `1` set | `+1x` `06_Universal_Snap_Sled_v7.stl` extra | `~32.8 g` (Sled `+10.3 g`) |
| Box Batteria Snap LiPo Vault v7 | `stl_v7/07_LiPo_Snap_Vault_v7.stl` | `1` pz | Facoltativa (`1` bastevole) | `~15.8 g` |
| Coppia Clip Auricolari `A1 / A2` v7 | `stl_v7/08b_Ear_Clips_Pair_A1_A2_v7.stl` | `1` coppia | **`+1` coppia extra** (`2` coppie totali) | `~7.0 g` a coppia |
| Watch Bay Biometrico Polso (`MAX30102 + GSR + NTC`) | `stl_v7/09_Biometric_Watch_Print_Both_A1.stl` | `1` set | `0` (`22 mm` cinturino a strap) | `~14.7 g` |
| Pack Viaggio (`12x` Clip Cavi + `6x` Puntali Comfort Octabolt) | `stl_v7/10_Travel_Pack_12xClips_6xTips_A1.stl` | `1` piastra | Contiene GIA `+2` puntali e `+4` clip extra | `~18.4 g` |
| Elettrodi Attivi Extra (per arrivare a 4 ch completi) | `stl_v4/01_Pogo_Eholder_v6_1.stl`, `02a/02b`, `03_Cap_Lock` | `2` set (oppure `+2` Eholder scorta) | `+2x` `01_Pogo_Eholder_v6_1.stl` + `+2x` `03_Cap_Lock` | `~2.1 g` Eholder / `~3.8 g` Lock |

**Totale PLA intero kit principale v7.0 + scorte essenziali**: `~170 g` complessivi (~4 ore totali su Bambu Lab A1).

### Parametri Bambu Lab A1 (Tutti Stampati Piatti `Z = 0`, 0 Supporti)
- **Tutti i pezzi strutturali (`04`, `05b`, `07`, `09`, `10`)**: layer `0.20 mm`, generatore pareti `Arachne`, `3` pareti perimetrali, riempimento `20% Gyroid`, **supporti OFF**.
- **Clip Orecchio (`08b_Ear_Clips_Pair_A1_A2_v7`)**: layer `0.16 mm`, `Arachne`, `4` pareti perimetrali (per rendere piene le cerniere ad S e la molla ad Omega), **supporti OFF**.
- *Nota anti-rottura pinza `08b`*: dopo la stampa, attendi che il piatto scenda sotto `30 C` prima di staccarla e flettrla piano 3 volte per assestare la cerniera.

---

## 2. Guida Nastro Alluminio + Nastro Plastica + Biadesivo + Canali Interni v7.0

La `04a_Component_Bay_v7_Base` ha il pavimento interno liscio (`2.0 mm`) proprio per posare i 3 strati senza bolle e le porte USB-C alzate (`Z = 5.8 mm`) per compensare lo spessore totale di `~1.3 mm`:

1. **Strato 1 - Schermo Faraday in Nastro d'Alluminio (`~0.10 mm`)**:
   - Stendi il nastro di alluminio piatto dentro i 5 rettangoli PCB del pavimento (sotto `ADS1`, `ADS2`, `IMU`, `ESP32`, `HC-5509`) evitando di salire sopra le pareti dei canali guida-filo.
   - Fai terminare un lembo dell'alluminio attorno alla piccola torretta **`ALU GND`** nell'angolo in basso a sinistra (`[-34.5, -24.5]`), stringendo dentro il foro `Ø2.1 mm` l'estremita spelata di un filo `30 AWG` collegato al centro stella **`GND`**.
   - Controlla col multimetro in modalita continuita (beep) che tutti i riquadri in alluminio comunichino tra loro e siano a `0 ohm` verso `ALU GND`, MA isolati da tutto il resto finche non metti lo strato 2.
2. **Strato 2 - Barriera Dielettrica in Nastro di Plastica (`~0.18 mm`)**:
   - Copri **interamente** lo strato di alluminio con nastro isolante in plastica (elettrico/PVC), sbordando leggermente sui lati interni. Questo impedisce qualsiasi cortocircuito tra i piedini saldati sotto i PCB e l'alluminio a massa!
3. **Strato 3 - Fissaggio Meccanico con Nastro Biadesivo (`~1.0 mm`)**:
   - Applica striscioline di biadesivo sotto ogni PCB (`2x CJMCU-1220`, `MPU-9250/GY-521`, `ESP32-S3`, `HC-5509`) e premi ciascuna scheda dentro i propri L-corner fino a battuta.
4. **Mappa Canali Guida-Filo (`h = 4.6 mm`, dentini di ritenzione a 45 gradi)**:
   - **Canale Sinistro Analogico (`X = -30.0`)**: raccoglie i fili che scendono dai 4 Dupont `CH1..CH4` (`Z = 11.2`) e li separa dal digitale.
   - **Canale Ponte tra ADC (`X = 0.0, Y = 15.5..37.5`)**: porta `3.3V`, `GND`, `1.65V REF` e linee SPI condivise tra `ADS1` e `ADS2`.
   - **Canale SPI Centrale-Sinistro (`X = -16.8`)**: passa sotto la paratia (`Y = +13.0`) isolando le 7 linee SPI verso `ESP32-S3`.
   - **Vano Pettine Potenza Stella `3.3V / GND` (`24.0 x 6.8 mm @ [-15.5, -10.0]`)**: inserisci qui il pettine da millefori `2x8 pin` (o giunzione a stella con guaina termorestringente) + condensatore `100 uF` nella sella dedicata a `[-0.8, -29.2]`.
   - **Canale Destro (`X = +30.0`)**: convoglia `EAR 2P` (`A1/A2`), `BIO 6P` (polso) e `SYNC 3P` senza incrociare i segnali analogici `CH1..4`.

---

## 3. Montaggio Meccanico ad Incastro e Stabilizzatori

- **Uniche 4 viti M3 su tutto il casco**: fissano `05_QuickSlide_Bridge_LowProfile_v7` (`altezza ridotta a 37.5 mm`) alle 4 borchie di `Plane 8`. Sia `Oz` sia `POz` restano 100% accessibili!
- **Stack Nuca ad Incastro 100% Tool-Free**:
  1. Inserisci i 4 pin stampati `snap_lock_pin` (o M3 opzionali) tra `06_Universal_Snap_Sled_v7` e `07_LiPo_Snap_Vault_v7` (oppure direttamente sotto `04a_Bay_v7` se usi il casco cablato senza LiPo).
  2. Fai scorrere `06_Sled` dall'alto in basso dentro i binari del Ponte `05_Bridge` fino al CLICK della leva inferiore (`2.0 mm` backstop anti-rottura).
  3. Premi `04a_Component_Bay_v7_Base` verticalmente sui 4 artigli laterali del `07_LiPo_Snap_Vault_v7` fino allo scatto su entrambi i lati.
  4. Chiudi `04b_Lid` premendo agli angoli diagonali.
- **4 Octabolt Stabilizzatori Comfort**: avvita i 4 Octabolt extra (fronte, retro centro, lato sx, lato dx) dopo aver incastrato le punte comfort `10b_Stabilizer_Comfort_Tip_v7` fino a pressione delicata e uniforme (cosi gli elettrodi attivi a molla non scivolano).

---

## 4. Pogo-Pin su Panno Umido e Sicurezza Elettrica

- **Posso passare i pogo-pin su un panno umido prima di mettere il casco?**
  **Si, migliora nettamente il contatto iniziale e dimezza il rumore a 50 Hz**, seguendo queste 3 regole:
  1. Usa preferibilmente **soluzione fisiologica `0.9% NaCl`** (o pochissima acqua tiepida) su un panno ben strizzato, MAI gocciolante.
  2. Capovolgi l'Octabolt verso il basso e sfiora **solo l'ultimo millimetro delle punte dorate** sul panno umido, evitando che liquido risalga dentro le molle interne o tocchi il `WCMCU-333`.
  3. A fine sessione tampona con panno asciutto; ogni 3-4 sessioni pulisci le punte dorate con un cotton fioc e alcool isopropilico (IPA).
- **SICUREZZA ELETTRICA OBBLIGATORIA**: **MAI** tenere gli elettrodi collegati alla testa mentre l'`ESP32-S3` e connesso via USB a un portatile alimentato dalla presa a muro `230V AC`. Per prove live su porta COM, scollega prima il caricatore dal laptop (solo batteria portatile) oppure lavora wireless con il casco a batteria LiPo `3.7V` + fusibile `SR250`.

---

## 5. Checklist Rapida Materiale Non Stampato da Portare in Viaggio

- `4x` viti M3 x `10-12 mm` + dadi per `Plane 8` (piu `4` di scorta)
- Filo silicone `30 AWG` multi-colore + filo rame argentato `30 AWG UL1423` per `A1 / A2`
- Connettori Dupont femmina (`2P`, `3P`, `4P`, `6P`) + pin crimpati o jumper gia intestati + mini pettine millefori `2x8`
- Nastro alluminio, nastro isolante PVC nero, biadesivo sottile (`~1 mm`), micro-fascette / strappo Velcro batteria `25 mm`
- Cinturino semi-strap da `22 mm` per Watch Bay
- Fusibile autoripristinante `SR250`, condensatore `100 uF`, interruttore `SS12D00`, resistenze `10k` (partitore NTC)
- Saldatore portatile USB-C, stagno, guaina termorestringente, pinzette, piccolo cacciavite, multimetro compatto
- Boccetta piccola di fisiologica `0.9%` / panno microfibra / cotton fioc + IPA
