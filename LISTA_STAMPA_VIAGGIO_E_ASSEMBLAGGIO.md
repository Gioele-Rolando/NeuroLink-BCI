# NeuroLink BCI v8.0 - Lista Stampa 3D Viaggio e Guida Assemblaggio Finale

Questa guida raccoglie tutto cio che hai gia pronto, cosa stampare su Bambu Lab A1 prima di partire senza stampante (incluse scorte extra), la posa dei 3 nastri (alluminio, plastica, biadesivo), i canali guida-filo interni, la guida d'uso per NeuroBand v8.0 e Comfort Ear Clips, e le regole di sicurezza elettrica.

---

## 1. Inventario Materiale PLA (Gia Stampato vs Da Stampare)

### Gia Stampato e Pronto
- `1x` Casco OpenBCI Ultracortex Mark IV Medium (fronte + retro)
- `2x` Full Octa Attivi Completi (`01_Pogo_Eholder_v6_1` + pogo 6-pin + molla conica + `WCMCU-333` + `02a`/`02b` Cap)
- `4x` Octabolt Filettati Stabilizzatori (2 laterali tempie, 1 fronte centro, 1 retro centro)

### Da Stampare Ora (Kit Principale v8.0 - Bambu Lab A1, Zero Supporti)

| Componente | File STL (`stl_v8/`) | Quantita | Scorta Viaggio Consigliata | Peso A1 Stimato |
| :--- | :--- | :--- | :--- | :--- |
| Bay Elettronica Wire-Pro v8 + Coperchio | `stl_v8/04_Component_Bay_v8_Print_Both_A1.stl` | `1` set | `+1x` `04b_Component_Bay_v8_Lid.stl` extra | `~46.8 g` (Lid `+15.2 g`) |
| Ponte Basso Quick-Slide + Slitta + 4 Pin | `stl_v8/05b_QuickSlide_Bridge_Sled_Pins_A1.stl` | `1` set | `+1x` `06_Universal_Snap_Sled_v8.stl` extra | `~32.8 g` (Sled `+10.3 g`) |
| Box Batteria Snap LiPo Vault v8 | `stl_v8/07_LiPo_Snap_Vault_v8.stl` | `1` pz | Facoltativa (`1` bastevole) | `~15.8 g` |
| Coppia Clip Auricolari Cliniche `A1 / A2` v8 | `stl_v8/08b_Comfort_Ear_Clips_Pair_A1_A2_v8.stl` | `1` coppia | **`+1` coppia extra** (`2` coppie totali) | `~2.8 g` (`1.4 g` cad.) |
| **NeuroBand v8.0** Set Completo (Sella + Corona + 2x Cuff) | `stl_v8/09_NeuroBand_Print_Set_A1.stl` | `1` piastra | `+1x` `09c_NeuroBand_Articulated_Cuff_v8.stl` extra | `~11.0 g` set |
| Pack Viaggio (`12x` Clip Cavi + `6x` Puntali Comfort Octabolt) | `stl_v8/10_Travel_Pack_12xClips_6xTips_A1.stl` | `1` piastra | Contiene GIA `+2` puntali e `+4` clip extra | `~18.4 g` |
| Elettrodi Attivi Extra (per arrivare a 4 ch completi) | `stl_v4/01_Pogo_Eholder_v6_1.stl`, `02a/02b`, `03_Cap_Lock` | `2` set | `+2x` `01_Pogo_Eholder_v6_1.stl` + `+2x` `03_Cap_Lock` | `~2.1 g` Eholder / `~3.8 g` Lock |

**Totale PLA intero kit principale v8.0 + scorte essenziali**: `~163 g` complessivi (~3.5 ore totali su Bambu Lab A1).

### Parametri Bambu Lab A1 (Tutti Stampati Piatti `Z = 0`, 0 Supporti)
- **Pezzi strutturali (`04`, `05b`, `07`, `09`, `10`)**: layer `0.20 mm` (`0.16 mm` consigliato per `09_NeuroBand_Print_Set_A1`), generatore pareti `Arachne`, `3` pareti perimetrali, riempimento `20% Gyroid`, **supporti OFF**.
- **Clip Auricolari (`08b_Comfort_Ear_Clips_Pair_A1_A2_v8`)**: layer `0.16 mm`, `Arachne`, `4` pareti perimetrali (per rendere robusta la cerniera elastica `C-flex`), **supporti OFF**.
- *Nota anti-rottura pinza `08b`*: attendi che il piatto scenda sotto `30 C` prima di staccarla e flettila dolcemente 3 volte per assestare la cerniera.

---

## 2. Guida Nastro Alluminio + Nastro Plastica + Biadesivo + Canali Interni v8.0

La `04a_Component_Bay_v8_Base` ha il pavimento interno liscio (`2.0 mm`) proprio per posare i 3 strati senza bolle e le porte USB-C alzate (`Z = 5.8 mm`) per compensare lo spessore totale di `~1.3 mm`:

1. **Strato 1 - Schermo Faraday in Nastro d'Alluminio (`~0.10 mm`)**:
   - Stendi il nastro di alluminio piatto dentro i 5 rettangoli PCB del pavimento (sotto `ADS1`, `ADS2`, `IMU`, `ESP32`, `HC-5509`) evitando di salire sopra le pareti dei canali guida-filo.
   - Fai terminare un lembo dell'alluminio attorno alla piccola torretta **`ALU GND`** nell'angolo in basso a sinistra (`[-34.5, -24.5]`), stringendo dentro il foro `Ø2.1 mm` un filo `30 AWG` collegato al centro stella **`GND`**.
   - Controlla col multimetro in continuita che i riquadri comunichino tra loro verso `ALU GND` (`0 ohm`), isolati da segnali e alimentazione.
2. **Strato 2 - Barriera Dielettrica in Nastro di Plastica (`~0.18 mm`)**:
   - Copri **interamente** lo strato di alluminio con nastro isolante in plastica (elettrico/PVC), sbordando leggermente sui lati interni. Questo impedisce qualsiasi cortocircuito sotto i pin saldati dei PCB.
3. **Strato 3 - Fissaggio Meccanico con Nastro Biadesivo (`~1.0 mm`)**:
   - Applica striscioline di biadesivo sotto ogni PCB (`2x CJMCU-1220`, `MPU-9250/GY-521`, `ESP32-S3`, `HC-5509`) e premi ciascuna scheda dentro i propri L-corner fino a battuta.
4. **Mappa Canali Guida-Filo (`h = 4.6 mm`, dentini di ritenzione a 45 gradi)**:
   - **Canale Sinistro Analogico (`X = -30.0`)**: raccoglie i 4 Dupont `CH1..CH4` separandoli dal digitale.
   - **Canale Ponte tra ADC (`X = 0.0`)**: porta `3.3V`, `GND`, `1.65V REF` e linee SPI tra `ADS1` e `ADS2`.
   - **Canale SPI Centrale-Sinistro (`X = -16.8`)**: isola le linee SPI verso `ESP32-S3`.
   - **Vano Pettine Potenza Stella `3.3V / GND` (`24.0 x 6.8 mm @ [-15.5, -10.0]`)**: inserisci qui il pettine millefori `2x8 pin` + condensatore `100 uF` nella sella dedicata `[-0.8, -29.2]`.
   - **Canale Destro (`X = +30.0`)**: convoglia `EAR 2P`, `BIO 6P` e `SYNC 3P`.

---

## 3. Indossare NeuroBand v8.0 & Clinical Comfort Ear Clips v8.0

### NeuroBand v8.0 (Polso + Sensore Elegoo GSR Separato)
1. **Assemblaggio Scocca (`39.0 x 36.0 x 11.4 mm`)**: inserisci il modulo `MAX30102` con i LED rivolti nella finestra della sella `09a`, fissa il termistore `NTC 10k` (`Ø3.0 mm`) nel pozzetto isolato termicamente (`+10.5 mm`), collega i 6 fili sulla porta posteriore `6P BIO` e i 3 fili sulla porta frontale `3P GSR`, poi chiudi a scatto la corona `09b` agganciando le due anse `09c`.
2. **Come Indossarlo**: fai passare il semi-cinturino `22 mm` nelle due anse `09c` e stringi delicatamente sul polso/avambraccio distale finche la sella ottica non aderisce alla pelle senza far entrare luce esterna (senza stringere eccessivamente).
3. **Collegamento GSR Elegoo**: dalla porta anteriore **`3P GSR`** esci con il cavetto verso il sensore rosso `Elegoo` posizionato sul palmo o tra due dita tramite fascia elastica/velcro.

### Clinical Comfort Ear Clips v8.0 (`A1` & `A2`, `1.4 g` cad.)
1. **Preparazione Contatti**: avvolgi `2` spire strette di filo `30 AWG` in rame argentato (`UL1423`) nelle gole interne di `A1` e `A2` e blocca il filo passando dall'asola posteriore.
2. **Posizionamento `A1` / `A2` e Giro Sopra l'Orecchio**: aggancia la clip **`A1`** al lobo sinistro (`1.65 V REF`) e la **`A2`** al lobo destro (`GND Bias`). Fai salire subito il cavetto leggero **sopra il padiglione auricolare (giro over-ear helix)** dentro la clip `10a` piu vicina sull'arco temporale, cosi i movimenti del collo non tirano mai il lobo.

---

## 4. Montaggio Meccanico ad Incastro e Stabilizzatori

- **Uniche 4 viti M3 su tutto il casco**: fissano `05_QuickSlide_Bridge_LowProfile_v8` (`37.5 mm`) alle 4 borchie di `Plane 8`, lasciando liberi `Oz` e `POz`.
- **Stack Nuca ad Incastro 100% Tool-Free**: fai scorrere `06_Universal_Snap_Sled_v8` dentro `05_Bridge`, aggancia `07_LiPo_Snap_Vault_v8` + `04a_Component_Bay_v8_Base` sugli artigli laterali a scatto e chiudi `04b_Lid`.
- **4 Octabolt Stabilizzatori Comfort**: avvita i 4 Octabolt extra dopo aver incastrato le punte `10b_Stabilizer_Comfort_Tip_v8` fino a pressione delicata e uniforme.

---

## 5. Pogo-Pin su Panno Umido e Sicurezza Elettrica

- **Posso passare i pogo-pin e le Ear Clip su un panno umido prima di mettere il casco?**
  **Si**, dimezza l'impedenza di contatto iniziale seguendo 3 regole:
  1. Usa **soluzione fisiologica `0.9% NaCl`** (o pochissima acqua tiepida) su un panno ben strizzato, MAI gocciolante.
  2. Capovolgi l'Octabolt verso il basso e sfiora **solo l'ultimo millimetro delle punte dorate**, evitando risalita verso le molle interne o `WCMCU-333`.
  3. A fine sessione tampona con panno asciutto; ogni 3-4 sessioni pulisci le punte dorate con cotton fioc e alcool isopropilico (IPA).
- **SICUREZZA ELETTRICA OBBLIGATORIA**: **MAI** tenere elettrodi o bracciale collegati al corpo mentre l'`ESP32-S3` e connesso via USB a un portatile alimentato alla presa `230V AC`. Per test live su COM scollega prima il caricabatterie dal notebook (solo batteria), oppure usa la trasmissione wireless LiPo `3.7V` protetta da `SR250`.

---

## 6. Checklist Rapida Materiale Non Stampato da Portare in Viaggio

- `4x` viti M3 x `10-12 mm` + dadi per `Plane 8` (piu `4` di scorta)
- Filo silicone `30 AWG` multi-colore + filo rame argentato `30 AWG UL1423` per `A1 / A2`
- Connettori Dupont femmina (`2P`, `3P`, `4P`, `6P`) + pin crimpati + mini pettine millefori `2x8`
- Nastro alluminio, nastro isolante PVC nero, biadesivo sottile (`~1 mm`), strappo Velcro batteria `25 mm`
- Semi-cinturino da `22 mm` per **NeuroBand v8.0** + fascetta velcro per sensore rosso `Elegoo GSR` su mano/dita
- Fusibile autoripristinante `SR250`, condensatore `100 uF`, interruttore `SS12D00`, resistenze `10k`
- Saldatore portatile USB-C, stagno, guaina termorestringente, pinzette, piccolo cacciavite, multimetro compatto
- Boccetta piccola di fisiologica `0.9%` / panno microfibra / cotton fioc + IPA
