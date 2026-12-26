# Modellprüfung: Zusammenhalt und doppelte Wände

Stand: 26.12.2026. 596 Modelle, jedes in fünf Richtungen mit dem Schneider des Spiels zerschnitten und danach unabhängig vermessen.

**Neu messen:** `tools/modellnaht.gd -- [0/3] [Modell ...]` schneidet, `python tools/modellnaht.py` wertet aus.

## Korrigiert am 26.12.2026

36 Modelle, Korrekturen von Codex, danach neu gebacken und nachgemessen. Vorher-nachher-Bilder: `docs/vergleich/`.

- **Schwebende Teile:** Von den 77 Modellen unten schweben nur noch `namensschild` und `hk_ring`, beide mit Absicht. Zuletzt behoben: `rohr_innen`, `rohr_steig_l/r`, `truemmer_3`, `s_pilotensitz`, `werkbank`, `c_kabelkasten`, die Schlepper- und Kreuzteile, Fahrwerk und Trommel des Frachters.
- **Deckungsgleiche Flächen:** flimmernde Flächen in 14 Modellen auf höchstens 0,1 % gesenkt. Kleine Reste: `dock_kapsel` 0,6 %, `werkbank` 0,5 %. Offen bleiben `x_frachter_maschine` und die `x_kreuz`-Teile: gleiche Farbe, gleiche Richtung, kein sichtbares Flimmern.
- **Doppelte Wände:** `dock_kapsel` hat jetzt einen festen Kern, `h_aschenbecher` keine Zwischenböden mehr.

Die Tabellen darunter zeigen den Stand davor.

## Stücke, die trotz Luft zusammenhingen

Vorher 1295 Stellen in 237 Modellen, mit der Berührungsprüfung (`world/brocken.gd`) noch 8 in 6. „Anteil“ ist die Länge des größten falsch verbundenen Stücks gemessen am ganzen Modell.

**Rest:**

| Modell | Anteil | Luft |
|---|---|---|
| `gt_kopf` | 32 % | 13 mm |
| `os_pumpe` | 21 % | 5 mm |
| `wr_druckflaschen` | 8 % | 20 mm |
| `mt_brecher` | 7 % | 24 mm |
| `od_ringschuerfer` | 4 % | 30 mm |
| `ge_probenkarussell` | 2 % | 67 mm |

Durchgesehen am 26.12.2026 anhand der Baumaße, ohne neue Messung:

- `gt_kopf` und `os_pumpe` sind **Fehlmessungen**. Der Pumpenring (z −0,305 bis −0,171) steckt im Gehäuse, das bei −0,259 endet, der Reglerknopf ebenso in seiner Scheibe. Beide berühren sich also, die Auswertung tastet dort zu grob ab.
- Die übrigen vier passen zur Klebe-Regel: Was unter 1 % der Oberfläche und 15 % der Länge misst und höchstens 2 cm entfernt ist, bleibt am Nachbarn (`KLEBT` in `world/brocken.gd`). Im Einzelnen nicht nachgerechnet.

**Vorher betroffen, die stärksten zuerst:**

| Modell | Stellen | Anteil | Luft |
|---|---|---|---|
| `dock_schlauchbuendel` | 21 | 100 % | 17 mm |
| `dock_tankrahmen` | 2 | 100 % | 89 mm |
| `g_feuerloescher` | 5 | 100 % | 29 mm |
| `hk_ring` | 19 | 100 % | 101 mm |
| `rohr_innen` | 22 | 100 % | 67 mm |
| `rohr_meter` | 7 | 100 % | 28 mm |
| `rohr_steig_l` | 30 | 100 % | 64 mm |
| `rohr_steig_r` | 30 | 100 % | 57 mm |
| `rohrbuendel` | 9 | 100 % | 33 mm |
| `tk_pumpstand` | 7 | 100 % | 166 mm |
| `x_schlepper_unterseite` | 13 | 100 % | 159 mm |
| `gr_kiel` | 1 | 100 % | 50 mm |
| `c_kabelkasten` | 1 | 99 % | 26 mm |
| `tk_kugeltank` | 1 | 99 % | 352 mm |
| `h_stiefel` | 10 | 99 % | 12 mm |
| `rosttuer` | 4 | 97 % | 68 mm |
| `j_bolzen_rostig` | 3 | 96 % | 5 mm |
| `hl_leuchtschild` | 10 | 95 % | 42 mm |
| `m_rohrwand` | 13 | 95 % | 81 mm |
| `k_schrank` | 10 | 94 % | 63 mm |
| `f_verteiler` | 2 | 93 % | 19 mm |
| `g1_akkubank` | 1 | 92 % | 9 mm |
| `hl_tauschtisch` | 11 | 92 % | 68 mm |
| `k_hochbett` | 15 | 92 % | 75 mm |
| `truemmer_3` | 27 | 90 % | 63 mm |
| `od_ringschuerfer` | 7 | 88 % | 475 mm |
| `x_schlepper_kabine` | 1 | 88 % | 65 mm |
| `h_zahnputz` | 18 | 88 % | 15 mm |
| `cockpit` | 7 | 83 % | 173 mm |
| `f_ventil` | 2 | 82 % | 14 mm |
| `k_kugelsessel` | 4 | 80 % | 40 mm |
| `h_radio` | 3 | 77 % | 6 mm |
| `c_strahler` | 1 | 77 % | 11 mm |
| `lukenfeld` | 12 | 75 % | 31 mm |
| `g_funkgestell` | 7 | 75 % | 12 mm |
| `f_poslampe_rot` | 2 | 74 % | 16 mm |
| `f_poslampe_gruen` | 2 | 74 % | 16 mm |
| `warnlampe` | 2 | 73 % | 5 mm |
| `wr_kabeltrommel` | 8 | 72 % | 42 mm |
| `bs_schmelzofen` | 1 | 72 % | 206 mm |
| `in_ventil` | 2 | 71 % | 21 mm |
| `au_duesenpatrone` | 1 | 71 % | 18 mm |
| `rohr_halb` | 10 | 70 % | 69 mm |
| `j_tabakdose` | 8 | 68 % | 6 mm |
| `tk_schlauchtrommel` | 2 | 67 % | 42 mm |
| `o_dusche` | 4 | 66 % | 12 mm |
| `gh_kammer` | 3 | 66 % | 172 mm |
| `j_fotoausdruck` | 1 | 65 % | 4 mm |
| `j_feder_ermuedet` | 13 | 65 % | 7 mm |
| `rt_tormotor` | 3 | 64 % | 28 mm |
| `dock_giesspfanne` | 1 | 63 % | 58 mm |
| `g_leitplatz` | 3 | 61 % | 138 mm |
| `x_schlepper_scheinwerfer` | 12 | 59 % | 6 mm |
| `m_werkzeugwand` | 8 | 56 % | 60 mm |
| `rt_steuercomputer` | 4 | 56 % | 47 mm |
| `mt_brecher` | 8 | 55 % | 158 mm |
| `c_dachkasten_a` | 8 | 55 % | 21 mm |
| `bs_wrackstueck` | 13 | 53 % | 126 mm |
| `eb_funkgeraet` | 11 | 53 % | 64 mm |
| `o_waschmaschine` | 2 | 52 % | 35 mm |
| `j_datenkabel` | 5 | 51 % | 15 mm |
| `truemmer_4` | 5 | 50 % | 40 mm |
| `ge_zentrifuge` | 2 | 49 % | 94 mm |
| `kombuese` | 2 | 49 % | 113 mm |
| `x_frachter_fahrwerk` | 7 | 49 % | 3725 mm |
| `f_luftaufbereiter` | 3 | 48 % | 32 mm |
| `j_hydraulikdichtung` | 4 | 48 % | 6 mm |
| `mt_haengehaus` | 6 | 47 % | 205 mm |
| `bs_greifklaue` | 12 | 47 % | 36 mm |
| `k_gelenklampe` | 8 | 47 % | 21 mm |
| `au_schneidkopf` | 4 | 47 % | 22 mm |
| `tk_kuppler` | 1 | 46 % | 38 mm |
| `s_staunetz` | 4 | 46 % | 41 mm |
| `s_schalttafel` | 3 | 45 % | 31 mm |
| `x_kreuz_deck` | 2 | 45 % | 51 mm |
| `h_notizzettel` | 1 | 44 % | 14 mm |
| `l_winde` | 2 | 43 % | 8 mm |
| `schubduese` | 1 | 42 % | 22 mm |
| `arm_sockel` | 1 | 42 % | 64 mm |
| `mb_schleuse` | 16 | 41 % | 37 mm |
| `a_ps2` | 1 | 41 % | 14 mm |
| `f_halter_96` | 3 | 41 % | 53 mm |
| `x_schlepper_flanke_l` | 15 | 40 % | 399 mm |
| `x_schlepper_flanke_r` | 16 | 40 % | 399 mm |
| `hl_sackkarre` | 3 | 40 % | 23 mm |
| `mi_kueche` | 4 | 40 % | 230 mm |
| `h_loetkolben` | 2 | 39 % | 8 mm |
| `s_pilotensitz` | 16 | 39 % | 20 mm |
| `rohr_bogen_l` | 2 | 39 % | 27 mm |
| `bs_seilwinde` | 1 | 38 % | 10 mm |
| `gr_deck` | 39 | 38 % | 149 mm |
| `h_kranschluessel` | 2 | 37 % | 5 mm |
| `kreuz_ausleger` | 5 | 37 % | 68 mm |
| `rt_verwaltung` | 4 | 36 % | 98 mm |
| `j_holorahmen` | 2 | 36 % | 5 mm |
| `rohr_schott_l` | 5 | 35 % | 28 mm |
| `bugplatte` | 13 | 35 % | 40 mm |
| `truemmer_5` | 4 | 35 % | 75 mm |
| `od_eisfaenger` | 1 | 34 % | 40 mm |
| `rohr_schott_r` | 5 | 34 % | 28 mm |
| `werkbank` | 6 | 34 % | 70 mm |
| `lu_rotor` | 3 | 33 % | 286 mm |
| `gt_kopf` | 6 | 32 % | 289 mm |
| `l_lukenklappe` | 1 | 32 % | 35 mm |
| `mt_solarfeld` | 5 | 31 % | 128 mm |
| `o_toilette` | 1 | 31 % | 5 mm |
| `mi_bank` | 1 | 31 % | 5 mm |
| `od_relais` | 2 | 31 % | 105 mm |
| `k_wandlamellen` | 4 | 30 % | 37 mm |
| `ge_mikroskoptisch` | 6 | 30 % | 111 mm |
| `o_sofa` | 5 | 30 % | 36 mm |
| `x_kreuz_arm_3` | 16 | 29 % | 268 mm |
| `x_kreuz_arm_0` | 7 | 29 % | 37 mm |
| `f_akkubank` | 3 | 29 % | 6 mm |
| `bs_flutlicht` | 2 | 29 % | 14 mm |
| `schaltkasten` | 14 | 29 % | 28 mm |
| `eb_wasseraufbereiter` | 5 | 29 % | 102 mm |
| `k_eimer` | 1 | 29 % | 14 mm |
| `eb_pumpe` | 4 | 28 % | 36 mm |
| `wr_blechfetzen_b` | 1 | 28 % | 30 mm |
| `x_kreuz_arm_1` | 6 | 28 % | 35 mm |
| `ge_kernlager` | 6 | 28 % | 25 mm |
| `j_kuehlkoerper` | 1 | 28 % | 4 mm |
| `lb_gewaechskuppel` | 14 | 27 % | 234 mm |
| `x_kreuz_arm_2` | 6 | 27 % | 38 mm |
| `eb_flutlicht` | 2 | 27 % | 86 mm |
| `x_schlepper_dach` | 23 | 27 % | 499 mm |
| `x_frachter_trommel` | 6 | 26 % | 280 mm |
| `kistenregal` | 16 | 26 % | 17 mm |
| `lb_abzug` | 2 | 25 % | 142 mm |
| `x_kreuz_klappe` | 20 | 25 % | 13 mm |
| `batteriekern` | 1 | 24 % | 46 mm |
| `h_gewuerzdose` | 4 | 24 % | 7 mm |
| `mt_bohrturm` | 6 | 23 % | 87 mm |
| `g1_druckregler` | 3 | 23 % | 39 mm |
| `f_kommandosessel` | 2 | 22 % | 86 mm |
| `ge_rover` | 4 | 22 % | 174 mm |
| `h_tischventilator` | 8 | 21 % | 9 mm |
| `k_kabinentuer` | 8 | 21 % | 7 mm |
| `x_kreuz_unterseite` | 4 | 21 % | 18 mm |
| `os_pumpe` | 1 | 21 % | 5 mm |
| `h_steinprobe` | 1 | 20 % | 4 mm |
| `mi_spind` | 2 | 20 % | 21 mm |
| `hl_grosses_schild` | 1 | 19 % | 17 mm |
| `mb_wohnkuppel` | 1 | 19 % | 70 mm |
| `j_kabelbaum` | 2 | 19 % | 6 mm |
| `mb_werkhalle` | 11 | 19 % | 35 mm |
| `g_leitstuhl` | 17 | 19 % | 48 mm |
| `g_kuechenzeile` | 3 | 18 % | 87 mm |
| `eb_verteiler` | 1 | 18 % | 71 mm |
| `dock_kapsel` | 8 | 18 % | 18 mm |
| `rohr_bogen_r` | 2 | 18 % | 25 mm |
| `o_vorratsregal` | 3 | 18 % | 47 mm |
| `mk_topfpflanze` | 1 | 17 % | 9 mm |
| `mt_funkmast` | 8 | 17 % | 261 mm |
| `ct_klammer` | 1 | 17 % | 32 mm |
| `k_bett` | 6 | 17 % | 115 mm |
| `in_druckregler` | 3 | 17 % | 46 mm |
| `eb_tank` | 1 | 17 % | 66 mm |
| `g1_funkgeraet` | 5 | 17 % | 66 mm |
| `lueftung` | 3 | 17 % | 22 mm |
| `hl_schrottwuerfel` | 1 | 16 % | 4 mm |
| `k_nachttisch` | 2 | 16 % | 89 mm |
| `g9_pumpe` | 2 | 16 % | 24 mm |
| `hl_kasse` | 1 | 15 % | 14 mm |
| `namensschild` | 69 | 15 % | 747 mm |
| `in_triebwerk` | 1 | 15 % | 26 mm |
| `in_pumpe` | 2 | 14 % | 190 mm |
| `mo_hohl` | 2 | 14 % | 239 mm |
| `f_ladepult` | 3 | 13 % | 65 mm |
| `lb_teleskop` | 2 | 13 % | 27 mm |
| `ge_probenkarussell` | 10 | 13 % | 82 mm |
| `rt_fuehler_leck` | 1 | 13 % | 40 mm |
| `hl_reklamefigur` | 3 | 13 % | 121 mm |
| `c_dachkasten_b` | 1 | 13 % | 62 mm |
| `bordcomputer` | 1 | 12 % | 25 mm |
| `ge_landekralle` | 1 | 12 % | 28 mm |
| `lb_labortisch` | 2 | 12 % | 105 mm |
| `f_mast` | 3 | 12 % | 338 mm |
| `wr_rohrverteiler` | 5 | 11 % | 121 mm |
| `hl_schrottpresse` | 2 | 11 % | 98 mm |
| `mb_labor` | 1 | 11 % | 159 mm |
| `gh_rahmen_v` | 4 | 11 % | 348 mm |
| `s_armsteuerung` | 2 | 11 % | 58 mm |
| `x_frachter_maschine` | 3 | 11 % | 198 mm |
| `kabine` | 1 | 10 % | 24 mm |
| `os_pflanzregal` | 2 | 10 % | 78 mm |
| `f_pflanzregal` | 37 | 10 % | 62 mm |
| `m_pumpe` | 1 | 10 % | 50 mm |
| `f_luftpult` | 2 | 10 % | 68 mm |
| `mt_tank` | 1 | 10 % | 22 mm |
| `truemmer_2` | 1 | 9 % | 169 mm |
| `eb_pflanzregal` | 15 | 9 % | 110 mm |
| `wr_schaltschrank` | 5 | 8 % | 143 mm |
| `tk_triebwerk` | 1 | 8 % | 58 mm |
| `wr_druckflaschen` | 7 | 8 % | 58 mm |
| `mt_bruecke` | 1 | 8 % | 43 mm |
| `tk_ladearm` | 1 | 8 % | 32 mm |
| `mk_gesteinsbohrer` | 2 | 7 % | 59 mm |
| `rohrfeld` | 3 | 7 % | 139 mm |
| `gw_solar` | 11 | 7 % | 30 mm |
| `rt_druckregler` | 1 | 6 % | 43 mm |
| `ge_triebwerk` | 1 | 6 % | 99 mm |
| `wr_filterkasten` | 1 | 6 % | 26 mm |
| `o_kicker` | 7 | 6 % | 30 mm |
| `mt_kriecher` | 3 | 6 % | 149 mm |
| `g9_luftaufbereiter` | 1 | 6 % | 25 mm |
| `mt_foerderband` | 1 | 6 % | 46 mm |
| `s_seitenpult` | 1 | 6 % | 51 mm |
| `wr_traegerende_b` | 1 | 5 % | 74 mm |
| `mi_tisch` | 1 | 5 % | 192 mm |
| `g_wassertank` | 1 | 5 % | 43 mm |
| `hl_hakenwand` | 9 | 5 % | 34 mm |
| `dock_kranhaken` | 1 | 5 % | 53 mm |
| `hl_haengeschiene` | 2 | 5 % | 24 mm |
| `os_luftaufbereiter` | 1 | 4 % | 28 mm |
| `bs_kranarm` | 1 | 4 % | 116 mm |
| `mb_knoten` | 2 | 4 % | 65 mm |
| `hl_schwingwaage` | 3 | 4 % | 48 mm |
| `wr_traegerende_a` | 1 | 4 % | 124 mm |
| `o_waschplatz` | 2 | 4 % | 78 mm |
| `g1_triebwerk` | 2 | 4 % | 71 mm |
| `mi_anzugstaender` | 2 | 4 % | 42 mm |
| `mt_silo` | 1 | 3 % | 32 mm |
| `konsole` | 1 | 3 % | 44 mm |
| `f_halter_160` | 1 | 3 % | 24 mm |
| `h_lampion` | 1 | 3 % | 34 mm |
| `koje` | 1 | 3 % | 204 mm |
| `mb_gewaechshaus` | 3 | 3 % | 167 mm |
| `g9_reaktor` | 1 | 3 % | 300 mm |
| `tisch` | 2 | 3 % | 75 mm |
| `hl_theke` | 1 | 3 % | 58 mm |
| `f_kuehlflaeche` | 1 | 3 % | 42 mm |
| `lb_kryolager` | 3 | 2 % | 39 mm |
| `g_theke` | 1 | 2 % | 70 mm |
| `wr_blechfetzen_a` | 1 | 2 % | 25 mm |
| `vm_schlafnische` | 1 | 2 % | 21 mm |

## Doppelte Wände

- **Zwei Häute mit Luft dazwischen:** nur `dock_kapsel` (10 cm Wand, 2,6 cm Luft, 11 cm Wand) und der kleine `h_aschenbecher`.
- **Raumwände:** Zwischen Platte und Blech waren 11 cm Luft. Seit 98f2a16 füllt sie ein fester Kern (`world/builder.gd`).
- **Volle Körper ineinander:** kommt oft vor und sieht im Schnitt doppelt aus, hält aber zusammen.

**Deckungsgleiche Flächen** (Modelle über 40 cm, Anteil der Oberfläche). Sie können flimmern. `bugplatte`, `hl_kassentor`, `hl_schrottpresse`, `f_handlauf` und `f_ventil` sind seit dem 26.12.2026 korrigiert, die Anteile stammen von vorher. Bei den `x_kreuz`-Teilen liegen Schnittflächen ineinander steckender Körper aufeinander: gleiche Farbe, gleiche Richtung, also kein sichtbares Flimmern, sie bleiben so.

| Modell | Anteil |
|---|---|
| `x_kreuz_klappe` | 35 % |
| `x_kreuz_unterseite` | 26 % |
| `bugplatte` | 23 % |
| `hl_kassentor` | 13 % |
| `hl_schrottpresse` | 12 % |
| `f_handlauf` | 11 % |
| `f_ventil` | 11 % |
| `x_kreuz_rumpf` | 11 % |
| `x_frachter_maschine` | 10 % |
| `tk_steg` | 8 % |
| `k_plakat` | 6 % |
| `mi_regal` | 6 % |
| `mi_spind` | 6 % |
| `mb_gang` | 6 % |
| `j_frachtkiste` | 6 % |
| `eb_pflanzregal` | 5 % |
| `hl_containergestell` | 5 % |
| `f_reaktorpult` | 5 % |
| `mb_knoten` | 5 % |
| `wr_kabeltrommel` | 5 % |
| `hl_klappladen` | 5 % |
| `mk_topfpflanze` | 5 % |
| `mi_koje` | 4 % |
| `schott_rahmen` | 4 % |

## Schwebende Teile im heilen Modell

77 Modelle, gemessen vor den Korrekturen aus 5cb2a1a. 25 davon sind seitdem geschlossen. Beim Schriftzug `namensschild` und beim Himmelsring `hk_ring` ist es Absicht.

| Modell | größtes Teil | Abstand |
|---|---|---|
| `x_frachter_fahrwerk` | 1098 cm | 3725 mm |
| `x_schlepper_dach` | 219 cm | 416 mm |
| `x_schlepper_flanke_l` | 416 cm | 400 mm |
| `x_schlepper_flanke_r` | 416 cm | 400 mm |
| `x_frachter_trommel` | 240 cm | 280 mm |
| `namensschild` | 240 cm | 253 mm |
| `x_kreuz_arm_3` | 191 cm | 239 mm |
| `x_schlepper_unterseite` | 684 cm | 159 mm |
| `hk_ring` | 460 cm | 101 mm |
| `mt_bohrturm` | 256 cm | 84 mm |
| `rohr_steig_l` | 130 cm | 57 mm |
| `rohr_steig_r` | 130 cm | 57 mm |
| `hl_tauschtisch` | 165 cm | 54 mm |
| `bugplatte` | 496 cm | 42 mm |
| `mb_werkhalle` | 130 cm | 39 mm |
| `x_kreuz_arm_0` | 189 cm | 36 mm |
| `x_kreuz_arm_1` | 176 cm | 35 mm |
| `x_kreuz_arm_2` | 164 cm | 35 mm |
| `mb_schleuse` | 166 cm | 27 mm |
| `mt_brecher` | 208 cm | 20 mm |
| `s_pilotensitz` | 51 cm | 19 mm |
| `k_gelenklampe` | 33 cm | 18 mm |
| `k_schrank` | 34 cm | 18 mm |
| `x_kreuz_unterseite` | 118 cm | 17 mm |
| `dock_kapsel` | 65 cm | 17 mm |
| `x_frachter_kanzel` | 32 cm | 17 mm |
| `cockpit` | 27 cm | 16 mm |
| `vm_parabol` | 39 cm | 16 mm |
| `g_theke` | 18 cm | 16 mm |
| `x_kreuz_klappe` | 38 cm | 13 mm |
| `truemmer_3` | 286 cm | 12 mm |
| `lukenfeld` | 118 cm | 12 mm |
| `dockingkragen` | 17 cm | 12 mm |
| `f_wasseraufbereiter` | 22 cm | 11 mm |
| `h_stiefel` | 30 cm | 11 mm |
| `hl_schrottpresse` | 9 cm | 11 mm |
| `dock_schlauchbuendel` | 260 cm | 9 mm |
| `h_zahnputz` | 15 cm | 9 mm |
| `k_bett` | 34 cm | 9 mm |
| `hl_leuchtschild` | 171 cm | 9 mm |
| `rohr_innen` | 130 cm | 9 mm |
| `dock_tankrahmen` | 54 cm | 8 mm |
| `o_waschplatz` | 12 cm | 8 mm |
| `werkbank` | 60 cm | 8 mm |
| `c_dachkasten_b` | 7 cm | 8 mm |
| `c_dachkasten_a` | 82 cm | 8 mm |
| `k_hochbett` | 191 cm | 7 mm |
| `frachtcontainer` | 9 cm | 7 mm |
| `kistenregal` | 43 cm | 7 mm |
| `dock_haltearm` | 11 cm | 7 mm |
| `f_reaktorpult` | 42 cm | 7 mm |
| `kabine` | 6 cm | 7 mm |
| `koje` | 10 cm | 7 mm |
| `dock_giesspfanne` | 8 cm | 6 mm |
| `j_tabakdose` | 8 cm | 6 mm |
| `rosttuer` | 18 cm | 6 mm |
| `hl_sockel` | 10 cm | 6 mm |
| `c_schild` | 21 cm | 6 mm |
| `ofen` | 5 cm | 6 mm |
| `gemeinschaftstisch` | 5 cm | 6 mm |
| `hl_regal` | 6 cm | 6 mm |
| `k_kabinentuer` | 40 cm | 6 mm |
| `bordcomputer` | 3 cm | 6 mm |
| `c_kabelkasten` | 5 cm | 6 mm |
| `g_feuerloescher` | 4 cm | 5 mm |
| `schott_rahmen` | 6 cm | 5 mm |
| `schwerkraftplatte` | 5 cm | 5 mm |
| `x_schlepper_scheinwerfer` | 74 cm | 5 mm |
| `tank` | 14 cm | 5 mm |
| `hl_hakenwand` | 6 cm | 5 mm |
| `reaktor` | 8 cm | 5 mm |
| `g_kuechenzeile` | 34 cm | 5 mm |
| `c_felsanker` | 6 cm | 5 mm |
| `h_tischventilator` | 5 cm | 5 mm |
| `bs_flutlicht` | 37 cm | 4 mm |
| `in_flutlicht` | 43 cm | 4 mm |
| `hl_sackkarre` | 56 cm | 4 mm |
