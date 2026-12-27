# Doppelte und ineinander steckende Objekte

Stand 27.12.2026, gesucht mit `bash tools/doppelsuche.sh` an 17 Orten, drei Orbitfeldern und in allen Modellen. Am Spiel ist nichts geändert. Positionen sind Weltkoordinaten in m (x y z).

## 1. Doppelte Raumwände

Jeder Raum hat eine Innenwand, der Kasten darum eine zweite. Ihre Vorderseiten liegen 20 cm auseinander, beide sind 19 cm dick und liegen damit bis zu 18 cm tief ineinander. Ein Kreis im Wrack ergab an vier Räumen jedes Mal zwei Stücke, eine Wandplatte und eine Hüllenplatte, auch bei nur 0,3 m Tiefe.

| Ort | Wandpaare ineinander | gemeinsame Fläche in m² |
|---|---|---|
| wrack | 181 | 2800 |
| eigner | 21 | 434 |
| bauart_a | 121 | 2762 |
| tanker | 46 | 869 |
| traeger | 45 | 1031 |
| bergung | 40 | 971 |
| vermesser | 30 | 208 |
| geologe | 37 | 420 |
| labor | 47 | 533 |
| pruefschiff | 79 | 1086 |
| kontor | 32 | 891 |
| kraemer | 36 | 728 |
| tauschhof | 36 | 842 |
| abbau | 32 | 575 |
| raetsel | 133 | 2274 |
| kutter | 21 | 401 |
| messe | 22 | 4048 |
| **zusammen** | **959** | **20883** |

## 2. Teile, die in Raumwänden stecken

Dort ist kein passendes Loch ausgespart. „Im Material“ ist der Anteil der Oberfläche, der in einer einzelnen Wand liegt.

| Teil | Anzahl | höchstens im Material | Orte |
|---|---|---|---|
| `raumhalter` | 86 | 40 % | eigner 1, tanker 1, traeger 72, bergung 1, geologe 1, kontor 2, kraemer 2, tauschhof 4, kutter 1, messe 1 |
| `laengstraeger` | 83 | 40 % | wrack 24, eigner 6, traeger 7, vermesser 3, geologe 3, labor 3, pruefschiff 11, kontor 3, kraemer 3, tauschhof 3, abbau 5, raetsel 7, kutter 5 |
| `huellenfeld` | 47 | 100 % | bauart_a 11, tanker 6, traeger 4, bergung 2, vermesser 5, geologe 9, labor 4, pruefschiff 6 |
| `schelle` | 26 | 67 % | eigner 3, pruefschiff 12, kontor 1, kraemer 1, tauschhof 2, raetsel 6, kutter 1 |
| `f_wartungsluke` | 13 | 44 % | wrack 8, bauart_a 5 |
| `griffstange` | 11 | 32 % | bauart_a 7, traeger 1, bergung 3 |
| `schott_rahmen` | 10 | 56 % | wrack 10 |
| `f_schott` | 9 | 48 % | bauart_a 8, pruefschiff 1 |
| `c_fenster` | 7 | 26 % | wrack 7 |
| `g_feuerloescher` | 7 | 11 % | bauart_a 7 |
| `rr_spantrahmen` | 7 | 8 % | raetsel 7 |
| `c_eckbeschlag` | 6 | 21 % | wrack 6 |
| `f_deckenlampe` | 5 | 36 % | traeger 3, bergung 2 |
| `luke_rahmen` | 4 | 41 % | wrack 4 |
| `lu_schott` | 4 | 88 % | abbau 2, raetsel 2 |
| `rr_schacht` | 4 | 26 % | raetsel 4 |
| `lu_schottrahmen` | 3 | 30 % | abbau 1, raetsel 2 |
| `rr_haltebuegel` | 3 | 56 % | raetsel 3 |
| `c_erker` | 2 | 5 % | wrack 2 |
| `decktraeger` | 2 | 36 % | bauart_a 1, pruefschiff 1 |
| `f_torfluegel` | 2 | 11 % | bauart_a 2 |
| `f_verteiler` | 2 | 16 % | traeger 1, bergung 1 |
| `spant` | 2 | 5 % | pruefschiff 2 |
| `rr_schacht_mund` | 2 | 40 % | raetsel 2 |
| `c_antennenreihe` | 1 | 6 % | wrack 1 |
| `c_strahler` | 1 | 8 % | wrack 1 |
| `dock_ring` | 1 | 4 % | wrack 1 |
| `beute:j_energiezelle_leer` | 1 | 100 % | wrack 1 |
| `beute:sp_panzer` | 1 | 11 % | wrack 1 |
| `f_torrahmen` | 1 | 6 % | bauart_a 1 |
| `k_hochbett` | 1 | 4 % | bauart_a 1 |
| `beute:tank` | 1 | 21 % | bergung 1 |
| `c_strebe` | 1 | 4 % | vermesser 1 |
| `paneelrahmen` | 1 | 5 % | pruefschiff 1 |
| `grubenlampe` | 1 | 28 % | pruefschiff 1 |
| `beute:rt_dose` | 1 | 20 % | pruefschiff 1 |
| `kappe` | 1 | 5 % | raetsel 1 |
| `rr_klemmzarge` | 1 | 30 % | raetsel 1 |
| `rr_bruchkranz` | 1 | 30 % | raetsel 1 |
| `asteroid_5` | 1 | 8 % | raetsel 1 |
| `wr_blechfetzen_b` | 1 | 5 % | raetsel 1 |

**Leitungen und Rohre**, die ohne passendes Loch durch eine Wand gehen oder in ihr liegen:

| Teil | Anzahl | höchstens im Material | Orte |
|---|---|---|---|
| `leitung_strom` | 90 | 67 % | wrack 13, bauart_a 19, tanker 7, traeger 15, bergung 8, vermesser 5, geologe 7, labor 7, abbau 2, raetsel 7 |
| `leitung_sprit` | 42 | 78 % | eigner 4, vermesser 1, geologe 1, labor 1, pruefschiff 9, kontor 4, kraemer 6, tauschhof 3, abbau 4, raetsel 5, kutter 4 |
| `leitung_wasser` | 19 | 65 % | eigner 1, bauart_a 3, pruefschiff 4, kontor 2, kraemer 2, tauschhof 2, abbau 2, kutter 2, messe 1 |
| `leitung_daten` | 14 | 47 % | wrack 3, bauart_a 3, tanker 1, traeger 1, bergung 1, vermesser 1, geologe 1, labor 2, raetsel 1 |
| `rohr_innen` | 4 | 100 % | wrack 4 |
| `rohr_schott_l` | 2 | 8 % | wrack 2 |
| `rohr_bogen_r` | 2 | 31 % | wrack 2 |
| `rohr_bogen_l` | 2 | 31 % | wrack 2 |
| `rohr_schott_r` | 2 | 8 % | wrack 2 |
| `rohr_steig_r` | 1 | 51 % | wrack 1 |
| `rohr_steig_l` | 1 | 50 % | wrack 1 |

**Gewollt:** Durchführungen, Stecker und Kappen sitzen absichtlich in der Wand:

| Teil | Anzahl | höchstens im Material | Orte |
|---|---|---|---|
| `durchfuehrung` | 123 | 27 % | eigner 13, pruefschiff 30, kontor 13, kraemer 11, tauschhof 12, abbau 13, raetsel 16, kutter 11, messe 4 |
| `wr_durchfuehrung` | 80 | 48 % | wrack 17, bauart_a 22, tanker 7, traeger 7, bergung 8, vermesser 6, geologe 6, labor 7 |
| `blindkappe` | 7 | 58 % | eigner 1, kontor 1, kraemer 1, tauschhof 1, abbau 1, raetsel 1, kutter 1 |
| `stecker` | 6 | 95 % | pruefschiff 3, kontor 1, tauschhof 1, raetsel 1 |

## 3. Teile, die in anderen Teilen stecken

**Einzelne Teile** (80 Fälle)

| Teil | steckt in | Anzahl | Oberfläche innen | Orte |
|---|---|---|---|---|
| `ct_klammer` | `huellenfeld` | 12 | 12 bis 20 % | traeger 12 |
| `huellenfeld` | `radiator` | 11 | 18 bis 66 % | wrack 11 |
| `huellenfeld` | `f_kuehlflaeche` | 7 | 14 bis 31 % | bauart_a 7 |
| `huellenfeld` | `f_torrahmen` | 7 | 14 bis 30 % | bauart_a 7 |
| `nm_radiatorlamelle` | `beute:nm_klappradiator` | 4 | 20 bis 54 % | messe 4 |
| `beute:rt_dose` | `spant` | 4 | 12 bis 15 % | raetsel 4 |
| `dock_ring` | `kappe` | 3 | 28 bis 35 % | bergung 1, tanker 1, traeger 1 |
| `blindkappe` | `laengstraeger` | 2 | 16 bis 16 % | pruefschiff 2 |
| `rr_halter_ganz` | `rr_ausleger_fuss` | 2 | 19 bis 20 % | raetsel 2 |
| `lu_schott` | `lu_schottrahmen` | 2 | 25 bis 28 % | raetsel 2 |
| `ab_bohrloch` | `ab_lafette` | 1 | 50 bis 50 % | abbau 1 |
| `kl_kopf` | `kl_rumpf` | 1 | 14 bis 14 % | abbau 1 |
| `huellenfeld` | `f_aufbau` | 1 | 12 bis 12 % | bauart_a 1 |
| `laengstraeger` | `bs_kranarm` | 1 | 12 bis 12 % | bergung 1 |
| `laengstraeger` | `beute:rt_dose` | 1 | 16 bis 16 % | eigner 1 |
| `huellenfeld` | `ge_landekralle` | 1 | 16 bis 16 % | geologe 1 |
| `huellenfeld` | `f_mast` | 1 | 12 bis 12 % | geologe 1 |
| `beute:tank` | `os_akkubank` | 1 | 12 bis 12 % | geologe 1 |
| `huellenfeld` | `lb_gewaechskuppel` | 1 | 37 bis 37 % | labor 1 |
| `beute:tank` | `g9_akkubank` | 1 | 12 bis 12 % | labor 1 |
| `nm_druckkopf` | `beute:nm_teiledrucker` | 1 | 19 bis 19 % | messe 1 |
| `beute:j_kopfhoerer` | `gt_kopf` | 1 | 34 bis 34 % | orbit 1 1 |
| `laengstraeger` | `beute:rt_verzweiger_sprit` | 1 | 35 bis 35 % | pruefschiff 1 |
| `laengstraeger` | `beute:rt_verzweiger_wasser` | 1 | 17 bis 17 % | pruefschiff 1 |
| `raumhalter` | `spant` | 1 | 12 bis 12 % | raetsel 1 |
| `laengstraeger` | `beute:wr_wassertank` | 1 | 18 bis 18 % | raetsel 1 |
| `wr_kabeltrommel` | `beute:wr_wassertank` | 1 | 23 bis 23 % | raetsel 1 |
| `rr_brandfleck` | `beute:f_verteiler` | 1 | 59 bis 59 % | raetsel 1 |
| `rr_kernfach` | `f_akkubank` | 1 | 23 bis 23 % | raetsel 1 |
| `beute:navcomputer` | `beute:rr_kuehlkiste_offen` | 1 | 16 bis 16 % | raetsel 1 |
| `beute:tank` | `f_wasseraufbereiter` | 1 | 34 bis 34 % | vermesser 1 |
| `kappe` | `f_wasseraufbereiter` | 1 | 12 bis 12 % | wrack 1 |
| `g_feuerloescher` | `k_kabinentuer` | 1 | 18 bis 18 % | wrack 1 |
| `c_strahler` | `dock_balg` | 1 | 13 bis 13 % | wrack 1 |
| `beute:h_modellkran` | `k_hochbett` | 1 | 30 bis 30 % | wrack 1 |
| `beute:h_brieftasche` | `k_hochbett` | 1 | 15 bis 15 % | wrack 1 |

**Schiffsrumpf:** Träger, Spanten, Felder und Kappen laufen an den Stößen ineinander (908 Fälle)

| Teil | steckt in | Anzahl | Oberfläche innen | Orte |
|---|---|---|---|---|
| `laengstraeger` | `spant` | 389 | 12 bis 42 % | abbau 57, eigner 47, geologe 2, kontor 39, kraemer 47, kutter 47, pruefschiff 81, raetsel 12, tauschhof 44, vermesser 1, wrack 12 |
| `huellenfeld` | `huellenfeld` | 145 | 12 bis 51 % | abbau 10, bergung 1, eigner 13, geologe 5, kontor 12, kraemer 14, kutter 17, pruefschiff 24, tauschhof 15, vermesser 4, wrack 30 |
| `kappe` | `huellenfeld` | 108 | 12 bis 57 % | abbau 13, eigner 14, kontor 16, kraemer 14, kutter 15, pruefschiff 21, tauschhof 14, vermesser 1 |
| `spant` | `huellenfeld` | 73 | 12 bis 29 % | messe 1, orbit 1 15, orbit 2 19, orbit 3 15, pruefschiff 1, traeger 13, wrack 9 |
| `spant` | `kappe` | 51 | 12 bis 23 % | abbau 7, eigner 8, kontor 8, kraemer 7, kutter 8, pruefschiff 7, tauschhof 6 |
| `kappe` | `spant` | 43 | 12 bis 25 % | abbau 4, eigner 5, kontor 4, kraemer 7, kutter 1, pruefschiff 12, tauschhof 10 |
| `huellenfeld` | `kragen` | 41 | 12 bis 30 % | abbau 6, eigner 6, kontor 7, kraemer 6, kutter 4, pruefschiff 6, tauschhof 6 |
| `laengstraeger` | `huellenfeld` | 30 | 13 bis 47 % | raetsel 8, wrack 22 |
| `huellenfeld` | `kappe` | 6 | 12 bis 46 % | pruefschiff 1, wrack 5 |
| `laengstraeger` | `laengstraeger` | 6 | 12 bis 26 % | pruefschiff 2, raetsel 4 |
| `laengstraeger` | `kappe` | 4 | 16 bis 28 % | eigner 4 |
| `huellenfeld` | `namensschild` | 4 | 14 bis 19 % | wrack 4 |
| `huellenfeld` | `spant` | 2 | 13 bis 14 % | traeger 2 |
| `huellenfeld` | `rohrfeld` | 2 | 38 bis 40 % | wrack 2 |
| `huellenfeld` | `lukenfeld` | 2 | 26 bis 27 % | wrack 2 |
| `huellenfeld` | `dockingkragen` | 1 | 23 bis 23 % | wrack 1 |
| `lukenfeld` | `huellenfeld` | 1 | 15 bis 15 % | wrack 1 |

**Leitungen und Schellen im Gerät:** Enden stecken meist absichtlich im Anschluss, hohe Anteile sind verdächtig (391 Fälle)

| Teil | steckt in | Anzahl | Oberfläche innen | Orte |
|---|---|---|---|---|
| `schelle` | `spant` | 37 | 12 bis 19 % | abbau 5, eigner 5, kontor 3, kraemer 5, kutter 6, pruefschiff 7, raetsel 1, tauschhof 5 |
| `leitung_sprit` | `kappe` | 33 | 12 bis 66 % | bauart_a 4, bergung 6, geologe 4, labor 6, tanker 8, traeger 4, vermesser 1 |
| `leitung_strom` | `wr_durchfuehrung` | 32 | 12 bis 64 % | bauart_a 8, geologe 4, labor 11, tanker 4, traeger 3, vermesser 2 |
| `leitung_strom` | `leitung_strom` | 24 | 12 bis 51 % | abbau 3, bauart_a 11, bergung 4, labor 3, tanker 1, vermesser 2 |
| `leitung_strom` | `f_verteiler` | 22 | 16 bis 58 % | bauart_a 5, bergung 3, geologe 3, labor 3, tanker 3, traeger 2, wrack 3 |
| `leitung_daten` | `kappe` | 20 | 16 bis 32 % | bauart_a 4, bergung 3, geologe 2, labor 3, tanker 4, traeger 2, vermesser 2 |
| `wr_durchfuehrung` | `kappe` | 20 | 15 bis 54 % | wrack 20 |
| `stecker` | `durchfuehrung` | 9 | 18 bis 40 % | eigner 1, kontor 2, kraemer 1, raetsel 3, tauschhof 2 |
| `durchfuehrung` | `beute:reaktor` | 7 | 27 bis 40 % | abbau 1, eigner 1, kontor 1, kraemer 1, kutter 1, messe 1, tauschhof 1 |
| `leitung_sprit` | `f_schubgeruest` | 7 | 12 bis 63 % | bauart_a 4, wrack 3 |
| `wr_durchfuehrung` | `f_verteiler` | 7 | 16 bis 32 % | bauart_a 1, bergung 1, wrack 5 |
| `leitung_daten` | `leitung_strom` | 6 | 19 bis 37 % | bergung 1, geologe 1, labor 3, raetsel 1 |
| `leitung_sprit` | `tk_kugeltank` | 6 | 16 bis 23 % | wrack 6 |
| `schelle` | `leitung_sprit` | 5 | 13 bis 20 % | abbau 1, eigner 1, kraemer 2, kutter 1 |
| `leitung_daten` | `leitung_sprit` | 5 | 12 bis 45 % | bauart_a 1, vermesser 4 |
| `durchfuehrung` | `huellenfeld` | 5 | 13 bis 29 % | pruefschiff 5 |
| `leitung_sprit` | `f_triebwerk` | 4 | 15 bis 21 % | bauart_a 4 |
| `leitung_daten` | `wr_durchfuehrung` | 4 | 17 bis 27 % | bauart_a 1, bergung 1, traeger 2 |
| `leitung_daten` | `leitung_daten` | 4 | 12 bis 82 % | bauart_a 1, bergung 1, raetsel 2 |
| `schelle` | `durchfuehrung` | 4 | 14 bis 37 % | kutter 1, pruefschiff 2, raetsel 1 |
| `rr_leitungsschelle` | `leitung_sprit` | 4 | 36 bis 47 % | raetsel 4 |
| `wr_durchfuehrung` | `huellenfeld` | 4 | 39 bis 51 % | wrack 4 |
| `leitung_strom` | `lu_schottrahmen` | 3 | 26 bis 47 % | abbau 1, raetsel 2 |
| `leitung_strom` | `tt_schalter` | 3 | 40 bis 62 % | abbau 3 |
| `leitung_strom` | `bs_flutlicht` | 3 | 16 bis 91 % | abbau 3 |
| `leitung_strom` | `f_bruecke_pult` | 3 | 21 bis 39 % | bauart_a 1, bergung 1, traeger 1 |
| `leitung_strom` | `eb_verteiler` | 3 | 23 bis 36 % | bauart_a 1, geologe 1, traeger 1 |
| `leitung_daten` | `f_bruecke_pult` | 3 | 12 bis 15 % | bauart_a 1, bergung 1, traeger 1 |
| `wr_durchfuehrung` | `f_luftpult` | 3 | 12 bis 27 % | bauart_a 1, wrack 2 |
| `wr_durchfuehrung` | `f_netzpult` | 3 | 17 bis 27 % | bauart_a 1, wrack 2 |
| `leitung_sprit` | `bs_triebwerk` | 3 | 18 bis 29 % | bergung 3 |
| `leitung_strom` | `spant` | 3 | 15 bis 22 % | bergung 2, wrack 1 |
| `leitung_sprit` | `leitung_sprit` | 3 | 13 bis 40 % | labor 2, raetsel 1 |
| `leitung_strom` | `os_verteiler` | 3 | 27 bis 42 % | labor 1, tanker 1, traeger 1 |
| `schelle` | `rr_kranschiene` | 3 | 23 bis 46 % | raetsel 3 |
| `stecker` | `rr_kabelrinne` | 3 | 13 bis 22 % | raetsel 3 |
| `leitung_strom` | `durchfuehrung` | 2 | 14 bis 32 % | abbau 2 |
| `leitung_strom` | `ab_lafette` | 2 | 17 bis 64 % | abbau 2 |
| `leitung_wasser` | `leitung_wasser` | 2 | 23 bis 25 % | bauart_a 2 |
| `leitung_strom` | `f_netzpult` | 2 | 29 bis 50 % | bauart_a 1, wrack 1 |
| `wr_durchfuehrung` | `f_bruecke_pult` | 2 | 16 bis 18 % | bauart_a 1, bergung 1 |
| `leitung_strom` | `raumhalter` | 2 | 16 bis 16 % | bergung 2 |
| `leitung_daten` | `raumhalter` | 2 | 14 bis 75 % | bergung 2 |
| `leitung_sprit` | `beute:tank` | 2 | 12 bis 23 % | geologe 1, vermesser 1 |
| `leitung_sprit` | `ge_triebwerk` | 2 | 22 bis 22 % | geologe 2 |
| `durchfuehrung` | `raumhalter` | 2 | 16 bis 25 % | kraemer 1, kutter 1 |
| `leitung_sprit` | `lb_triebwerk` | 2 | 12 bis 29 % | labor 2 |
| `leitung_strom` | `g9_akkubank` | 2 | 16 bis 47 % | labor 1, vermesser 1 |
| `leitung_daten` | `s_steuerpult` | 2 | 12 bis 16 % | labor 1, vermesser 1 |
| `schelle` | `leitung_wasser` | 2 | 16 bis 27 % | pruefschiff 2 |
| `leitung_strom` | `eb_akkubank` | 2 | 23 bis 91 % | raetsel 2 |
| `wr_durchfuehrung` | `f_reaktorpult` | 2 | 19 bis 21 % | wrack 2 |
| `leitung_strom` | `ab_ader` | 1 | 39 bis 39 % | abbau 1 |
| `leitung_strom` | `ab_arm_sockel` | 1 | 62 bis 62 % | abbau 1 |
| `leitung_strom` | `ab_armpult` | 1 | 27 bis 27 % | abbau 1 |
| `leitung_strom` | `li_sockel` | 1 | 13 bis 13 % | abbau 1 |
| `leitung_strom` | `rg_pult` | 1 | 14 bis 14 % | abbau 1 |
| `leitung_strom` | `arm_sockel` | 1 | 33 bis 33 % | bauart_a 1 |
| `leitung_strom` | `s_armsteuerung` | 1 | 32 bis 32 % | bauart_a 1 |
| `leitung_strom` | `f_ladepult` | 1 | 61 bis 61 % | bauart_a 1 |
| `leitung_wasser` | `f_wasseraufbereiter` | 1 | 45 bis 45 % | bauart_a 1 |
| `leitung_strom` | `f_wasseraufbereiter` | 1 | 78 bis 78 % | bauart_a 1 |
| `leitung_strom` | `f_luftpult` | 1 | 60 bis 60 % | bauart_a 1 |
| `leitung_strom` | `g1_akkubank` | 1 | 77 bis 77 % | bauart_a 1 |
| `leitung_strom` | `f_steckplatz` | 1 | 62 bis 62 % | bauart_a 1 |
| `leitung_strom` | `f_rechner` | 1 | 64 bis 64 % | bauart_a 1 |
| `wr_durchfuehrung` | `arm_sockel` | 1 | 13 bis 13 % | bauart_a 1 |
| `wr_durchfuehrung` | `f_wasseraufbereiter` | 1 | 26 bis 26 % | bauart_a 1 |
| `wr_durchfuehrung` | `g1_akkubank` | 1 | 21 bis 21 % | bauart_a 1 |
| `wr_durchfuehrung` | `f_steckplatz` | 1 | 16 bis 16 % | bauart_a 1 |
| `wr_durchfuehrung` | `f_ladepult` | 1 | 23 bis 23 % | bauart_a 1 |
| `leitung_strom` | `os_akkubank` | 1 | 75 bis 75 % | geologe 1 |
| `leitung_strom` | `s_steuerpult` | 1 | 18 bis 18 % | geologe 1 |
| `wr_durchfuehrung` | `os_akkubank` | 1 | 22 bis 22 % | geologe 1 |
| `schelle` | `raumhalter` | 1 | 47 bis 47 % | kutter 1 |
| `leitung_sprit` | `f_reaktorpult` | 1 | 31 bis 31 % | labor 1 |
| `leitung_strom` | `g9_verteiler` | 1 | 38 bis 38 % | labor 1 |
| `schelle` | `laengstraeger` | 1 | 12 bis 12 % | pruefschiff 1 |
| `durchfuehrung` | `beute:dock_kapsel` | 1 | 40 bis 40 % | pruefschiff 1 |
| `durchfuehrung` | `beute:bs_flutlicht` | 1 | 38 bis 38 % | pruefschiff 1 |
| `durchfuehrung` | `kappe` | 1 | 16 bis 16 % | pruefschiff 1 |
| `durchfuehrung` | `durchfuehrung` | 1 | 23 bis 23 % | pruefschiff 1 |
| `stecker` | `laengstraeger` | 1 | 37 bis 37 % | pruefschiff 1 |
| `stecker` | `huellenfeld` | 1 | 81 bis 81 % | pruefschiff 1 |
| `stecker` | `kappe` | 1 | 88 bis 88 % | pruefschiff 1 |
| `schelle` | `f_deckenlampe` | 1 | 18 bis 18 % | raetsel 1 |
| `schelle` | `lb_kryolager` | 1 | 94 bis 94 % | raetsel 1 |
| `leitung_strom` | `lu_rahmen` | 1 | 12 bis 12 % | raetsel 1 |
| `leitung_strom` | `beute:f_verteiler` | 1 | 21 bis 21 % | raetsel 1 |
| `leitung_daten` | `lu_schottrahmen` | 1 | 12 bis 12 % | raetsel 1 |
| `leitung_sprit` | `spant` | 1 | 13 bis 13 % | tanker 1 |
| `leitung_sprit` | `f_wasseraufbereiter` | 1 | 15 bis 15 % | vermesser 1 |
| `wr_durchfuehrung` | `wr_durchfuehrung` | 1 | 12 bis 12 % | wrack 1 |
| `wr_durchfuehrung` | `eb_verteiler` | 1 | 21 bis 21 % | wrack 1 |
| `wr_durchfuehrung` | `os_verteiler` | 1 | 29 bis 29 % | wrack 1 |
| `wr_durchfuehrung` | `beute:g1_schwerkraftplatte` | 1 | 22 bis 22 % | wrack 1 |
| `wr_durchfuehrung` | `beute:schwerkraftplatte` | 1 | 27 bis 27 % | wrack 1 |
| `schelle` | `f_wartungsluke` | 1 | 42 bis 42 % | wrack 1 |
| `schelle` | `beute:g1_schwerkraftplatte` | 1 | 76 bis 76 % | wrack 1 |
| `leitung_daten` | `f_netzpult` | 1 | 34 bis 34 % | wrack 1 |

Nicht gezählt sind 72 Teile, die in Fels stehen oder verankert sind. Die Räume der Basis liegen im Fels, das Netz des Felsens gilt der Suche als massiv.

## 4. Doppeltes in den Modellen selbst

697 Modelle bestehen aus mehreren Körpern, von denen einige ineinanderstecken. So ist der Baukasten gemacht. Der Schneider hält sie als ein Stück zusammen, an der Schnittfläche kann man aber Umrisse im Inneren sehen. Wirklich doppelt liegende Flächen haben nur diese:

| Modell | doppelte Fläche |
|---|---|
| `x_kreuz_klappe` | 16,3 % |
| `x_kreuz_unterseite` | 13,1 % |
| `x_frachter_maschine` | 5,8 % |
| `x_kreuz_rumpf` | 5,2 % |
| `kistenregal` | 3,6 % |
| `rr_schacht_mund` | 1,2 % |
| `x_kreuz_deck` | 1,1 % |
| `x_kreuz_arm_3` | 1,0 % |
| `x_kreuz_arm_1` | 0,9 % |
| `x_kreuz_arm_2` | 0,9 % |

Am stärksten ineinandergebaut (Anteil der Oberfläche, der unsichtbar im Inneren liegt):

| Modell | innen |
|---|---|
| `wr_wassertank` | 56,4 % |
| `f_tank` | 55,1 % |
| `f_tank_gross` | 55,1 % |
| `rt_grossanzeige` | 54,8 % |
| `hl_schrottwuerfel` | 53,3 % |
| `nm_co2patrone` | 51,7 % |
| `rr_schwereschild` | 49,0 % |
| `f_anzeige` | 48,8 % |
| `f_schott` | 48,1 % |
| `gw_gelenk` | 48,1 % |
| `j_ration_verkohlt` | 48,0 % |
| `kl_sohle` | 48,0 % |
| `s_ueberkopf` | 46,3 % |
| `os_funkgeraet` | 46,1 % |
| `s_schottrahmen` | 45,5 % |
| `x_schlepper_flanke_r` | 45,4 % |
| `f_torfluegel` | 45,3 % |
| `f_wartungsluke` | 45,3 % |
| `x_schlepper_flanke_l` | 45,1 % |
| `gt_kugel` | 44,9 % |
| `bugplatte` | 44,6 % |
| `os_flutlicht` | 44,3 % |
| `mk_helm` | 44,2 % |
| `wr_lukendeckel` | 44,2 % |
| `x_frachter_dach` | 44,2 % |
| `rr_kistendeckel` | 44,0 % |
| `c_schild` | 43,8 % |
| `g1_reaktor` | 43,7 % |
| `rt_laufschrift` | 43,7 % |
| `mk_werkzeugkiste` | 43,2 % |
| `j_display` | 43,1 % |
| `rosttuer` | 43,1 % |
| `f_aufbau` | 43,0 % |
| `g9_schwerkraftplatte` | 43,0 % |
| `os_pumpe` | 43,0 % |
| `s_notkoje` | 43,0 % |
| `mk_radio` | 42,9 % |
| `j_servomotor` | 42,8 % |
| `h_sanitasche` | 42,7 % |
| `rr_feuerschild` | 42,7 % |

## Positionen

Alle Teile aus Abschnitt 2 ohne die gewollten und die Leitungen, dazu die einzelnen Teile aus Abschnitt 3.

| Ort | Teil | steckt in | Anteil | Mitte |
|---|---|---|---|---|
| abbau | `ab_bohrloch` | ab_lafette | 50 % | 18.05 -2.75 -9.60 |
| abbau | `kl_kopf` | kl_rumpf | 14 % | 21.35 -2.10 0.19 |
| abbau | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 3.05 |
| abbau | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 5.39 |
| abbau | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 4.22 |
| abbau | `laengstraeger` | Wand maschine | 5 % | 3.87 2.05 6.80 |
| abbau | `laengstraeger` | Wand maschine | 5 % | -3.87 2.05 6.80 |
| abbau | `lu_schott` | Wand kasten_4 aussen, tuer_1 | 16 % | -0.43 -0.20 -7.25 |
| abbau | `lu_schott` | Wand kasten_4 aussen, tuer_1 | 16 % | 0.43 -0.20 -7.25 |
| abbau | `lu_schottrahmen` | Wand kasten_4 aussen, tuer_1 | 25 % | 0.00 -0.20 -7.25 |
| bauart_a | `decktraeger` | Wand kasten_2 aussen, lade | 36 % | 0.00 0.00 -4.00 |
| bauart_a | `f_schott` | Wand gang, kasten_1 aussen, lade, tuer_1 | 48 % | -1.20 0.00 11.20 |
| bauart_a | `f_schott` | Wand gang, kasten_1 aussen, reaktor, tuer_0 | 41 % | -1.20 0.00 20.00 |
| bauart_a | `f_schott` | Wand kasten_9 aussen, tuer_2 | 25 % | -1.20 2.05 -4.40 |
| bauart_a | `f_schott` | Wand kasten_11 aussen, tuer_4 | 25 % | -1.20 2.05 -12.40 |
| bauart_a | `f_schott` | Wand kasten_13 aussen, tuer_6 | 25 % | -1.20 2.05 -20.40 |
| bauart_a | `f_schott` | Wand kasten_10 aussen, tuer_3 | 25 % | -1.20 -3.05 -4.40 |
| bauart_a | `f_schott` | Wand kasten_12 aussen, tuer_5 | 25 % | -1.20 -3.05 -12.40 |
| bauart_a | `f_schott` | Wand kasten_14 aussen, tuer_7 | 25 % | -1.20 -3.05 -20.40 |
| bauart_a | `f_torfluegel` | Wand kasten_16 aussen, tor | 11 % | -7.55 0.00 2.68 |
| bauart_a | `f_torfluegel` | Wand kasten_16 aussen, tor | 10 % | -7.55 0.00 -3.68 |
| bauart_a | `f_torrahmen` | Wand kasten_16 aussen, tor | 6 % | -8.05 0.00 -0.50 |
| bauart_a | `f_wartungsluke` | Wand kasten_2 aussen, lade, wl_lade | 44 % | 3.10 -2.90 11.20 |
| bauart_a | `f_wartungsluke` | Wand kasten_0 aussen, reaktor, wl_reaktor | 44 % | 3.50 -2.90 27.40 |
| bauart_a | `f_wartungsluke` | Wand kasten_8 aussen, rechner, wl_rechner | 42 % | 3.10 -4.30 -25.50 |
| bauart_a | `f_wartungsluke` | Wand k4, kasten_3 aussen, wl_wasch | 41 % | 3.10 0.82 -9.40 |
| bauart_a | `f_wartungsluke` | Wand kasten_6 aussen, werkstatt, wl_werk | 34 % | 3.10 -0.82 -9.40 |
| bauart_a | `g_feuerloescher` | Wand kasten_0 aussen | 11 % | -2.36 -2.60 27.10 |
| bauart_a | `g_feuerloescher` | Wand kasten_2 aussen | 11 % | -2.41 -2.60 10.90 |
| bauart_a | `g_feuerloescher` | Wand kasten_4 aussen | 11 % | -2.41 2.50 -13.10 |
| bauart_a | `g_feuerloescher` | Wand kasten_6 aussen | 10 % | -2.36 -2.60 -5.10 |
| bauart_a | `g_feuerloescher` | Wand kasten_5 aussen | 9 % | -0.11 2.50 -21.10 |
| bauart_a | `g_feuerloescher` | Wand kasten_7 aussen | 7 % | -2.31 -2.60 -13.10 |
| bauart_a | `g_feuerloescher` | Wand kasten_8 aussen | 7 % | -0.16 -2.60 -21.10 |
| bauart_a | `griffstange` | Wand kasten_0 aussen | 11 % | 5.14 -2.50 22.00 |
| bauart_a | `griffstange` | Wand kasten_2 aussen | 11 % | 0.50 -2.50 -3.74 |
| bauart_a | `griffstange` | Wand kasten_4 aussen | 11 % | 2.50 2.50 -19.74 |
| bauart_a | `griffstange` | Wand kasten_5 aussen | 11 % | -4.34 2.45 -29.80 |
| bauart_a | `griffstange` | Wand kasten_6 aussen | 11 % | 3.60 -2.50 -11.74 |
| bauart_a | `griffstange` | Wand kasten_7 aussen | 11 % | 5.14 -2.50 -18.90 |
| bauart_a | `griffstange` | Wand kasten_8 aussen | 11 % | 4.74 -2.50 -25.50 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 31 % | -2.80 5.96 10.00 |
| bauart_a | `huellenfeld` | f_torrahmen | 30 % | -7.94 -2.90 -1.30 |
| bauart_a | `huellenfeld` | f_torrahmen | 28 % | -7.94 -2.90 0.80 |
| bauart_a | `huellenfeld` | f_torrahmen | 25 % | -7.94 2.90 -1.30 |
| bauart_a | `huellenfeld` | f_torrahmen | 23 % | -7.94 2.90 0.80 |
| bauart_a | `huellenfeld` | f_torrahmen | 22 % | -7.94 1.80 -3.30 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 21 % | 2.80 5.94 22.00 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 21 % | -2.80 5.96 18.00 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 18 % | 2.80 5.94 18.00 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 17 % | -2.80 5.94 22.00 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 17 % | 2.80 5.94 10.00 |
| bauart_a | `huellenfeld` | Wand dock, kasten_17 aussen | 15 % | -4.67 5.94 -15.00 |
| bauart_a | `huellenfeld` | f_kuehlflaeche | 14 % | -2.80 5.94 6.00 |
| bauart_a | `huellenfeld` | f_torrahmen | 14 % | -7.94 1.80 2.80 |
| bauart_a | `huellenfeld` | f_torrahmen | 14 % | -7.94 -1.80 2.80 |
| bauart_a | `huellenfeld` | f_aufbau | 12 % | -2.80 5.94 -2.00 |
| bauart_a | `huellenfeld` | Wand kasten_16 aussen, tor | 10 % | -7.94 2.90 0.80 |
| bauart_a | `huellenfeld` | Wand tor | 10 % | -7.94 -2.90 -1.30 |
| bauart_a | `huellenfeld` | Wand dock, kasten_17 aussen | 10 % | -2.80 5.94 -15.77 |
| bauart_a | `huellenfeld` | Wand kasten_16 aussen, tor | 9 % | -7.94 -2.90 0.80 |
| bauart_a | `huellenfeld` | Wand tor | 7 % | -7.94 2.90 -1.30 |
| bauart_a | `huellenfeld` | Wand tor | 6 % | -7.94 -1.80 2.80 |
| bauart_a | `huellenfeld` | Wand dock | 6 % | -1.33 5.94 -15.00 |
| bauart_a | `huellenfeld` | Wand tor | 5 % | -7.94 1.80 -3.30 |
| bauart_a | `huellenfeld` | Wand tor | 4 % | -7.94 1.80 2.80 |
| bauart_a | `huellenfeld` | Wand tor | 4 % | -7.96 -1.80 -3.30 |
| bauart_a | `k_hochbett` | Wand kasten_3 aussen | 4 % | 2.00 2.05 -5.47 |
| bergung | `beute:tank` | Wand kasten_0 aussen, maschine | 21 % | 3.60 -3.30 14.50 |
| bergung | `dock_ring` | kappe | 35 % | 0.00 -0.60 -20.10 |
| bergung | `f_deckenlampe` | Wand kasten_1 aussen | 36 % | 0.00 -1.48 4.20 |
| bergung | `f_deckenlampe` | Wand kasten_1 aussen | 36 % | 0.00 -1.48 -3.50 |
| bergung | `f_verteiler` | Wand kasten_1 aussen | 16 % | -0.85 -2.19 5.00 |
| bergung | `griffstange` | Wand kasten_1 aussen | 32 % | 0.92 -2.00 3.00 |
| bergung | `griffstange` | Wand kasten_1 aussen | 32 % | -0.92 -2.00 -3.00 |
| bergung | `griffstange` | Wand schleuse | 4 % | -5.12 -1.90 -11.05 |
| bergung | `huellenfeld` | Wand schleuse | 20 % | -6.94 0.00 -10.80 |
| bergung | `huellenfeld` | Wand schleuse | 5 % | -6.94 1.00 -10.00 |
| bergung | `laengstraeger` | bs_kranarm | 12 % | 5.24 4.02 12.75 |
| bergung | `raumhalter` | Wand schleuse | 6 % | -5.87 -1.85 -11.00 |
| eigner | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 -0.95 |
| eigner | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 1.39 |
| eigner | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 0.22 |
| eigner | `laengstraeger` | Wand kasten_0 aussen, maschine | 30 % | -1.50 -1.50 6.64 |
| eigner | `laengstraeger` | beute:rt_dose | 16 % | -1.50 -1.50 6.64 |
| eigner | `laengstraeger` | Wand maschine | 5 % | 3.87 2.05 2.80 |
| eigner | `laengstraeger` | Wand maschine | 5 % | -3.87 2.05 2.80 |
| eigner | `raumhalter` | Wand kasten_3 aussen, luke | 20 % | -3.77 0.30 -9.75 |
| eigner | `schelle` | Wand kasten_0 aussen | 10 % | 3.18 1.25 6.36 |
| eigner | `schelle` | Wand kasten_0 aussen | 10 % | 3.18 -0.84 6.36 |
| eigner | `schelle` | Wand bruecke, kasten_1 aussen | 5 % | -2.43 1.36 -3.98 |
| geologe | `beute:tank` | os_akkubank | 12 % | 1.60 -1.25 9.40 |
| geologe | `huellenfeld` | Wand bohrloch | 100 % | 2.40 -3.14 3.70 |
| geologe | `huellenfeld` | Wand bohrloch | 100 % | 2.40 -3.14 2.70 |
| geologe | `huellenfeld` | Wand luke | 36 % | -3.54 -1.85 5.00 |
| geologe | `huellenfeld` | ge_landekralle | 16 % | -3.00 -2.60 8.05 |
| geologe | `huellenfeld` | Wand luke | 13 % | -3.54 0.00 6.10 |
| geologe | `huellenfeld` | Wand luke | 12 % | -3.54 0.00 4.00 |
| geologe | `huellenfeld` | f_mast | 12 % | 0.00 3.14 -1.05 |
| geologe | `huellenfeld` | Wand luke | 10 % | -3.54 1.25 5.00 |
| geologe | `huellenfeld` | Wand bohrloch | 7 % | 0.00 -3.14 1.20 |
| geologe | `huellenfeld` | Wand bohrloch | 6 % | -1.10 -3.14 3.70 |
| geologe | `huellenfeld` | Wand bohrloch | 5 % | -1.10 -3.16 2.70 |
| geologe | `laengstraeger` | Wand bohrloch | 20 % | 2.34 -2.82 0.45 |
| geologe | `laengstraeger` | Wand kasten_0 aussen | 5 % | 2.92 1.77 10.57 |
| geologe | `laengstraeger` | Wand kasten_0 aussen | 5 % | 2.92 -1.77 10.57 |
| geologe | `raumhalter` | Wand bohrloch | 10 % | 0.95 -2.55 3.60 |
| kontor | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 8.05 |
| kontor | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 10.39 |
| kontor | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 9.22 |
| kontor | `raumhalter` | Wand kasten_5 aussen, tor | 16 % | 4.97 0.20 0.50 |
| kontor | `raumhalter` | Wand kasten_5 aussen, tor | 10 % | 4.97 0.20 -4.13 |
| kontor | `schelle` | Wand kasten_0 aussen, maschine | 35 % | 3.39 -0.15 15.13 |
| kraemer | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 5.55 |
| kraemer | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 7.89 |
| kraemer | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 6.72 |
| kraemer | `raumhalter` | Wand fenster, kasten_6 aussen | 10 % | -4.97 -0.10 -0.25 |
| kraemer | `raumhalter` | Wand kasten_5 aussen, tor | 10 % | 4.97 -0.10 -0.25 |
| kraemer | `schelle` | Wand kasten_0 aussen, maschine | 30 % | 3.39 -2.34 11.85 |
| kutter | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 -0.95 |
| kutter | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 1.39 |
| kutter | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 0.22 |
| kutter | `laengstraeger` | Wand maschine | 5 % | 3.87 2.05 2.80 |
| kutter | `laengstraeger` | Wand maschine | 5 % | -3.87 2.05 2.80 |
| kutter | `raumhalter` | Wand kasten_3 aussen, luke | 10 % | 3.73 0.30 -7.63 |
| kutter | `schelle` | Wand bruecke, kasten_1 aussen | 5 % | -2.32 1.70 -3.98 |
| labor | `beute:tank` | g9_akkubank | 12 % | 1.60 -1.25 12.40 |
| labor | `huellenfeld` | Wand luke | 45 % | -3.54 -1.80 3.60 |
| labor | `huellenfeld` | lb_gewaechskuppel | 37 % | 0.00 3.14 -3.70 |
| labor | `huellenfeld` | Wand luke | 18 % | -3.54 0.00 4.60 |
| labor | `huellenfeld` | Wand luke | 10 % | -3.54 1.20 3.60 |
| labor | `huellenfeld` | Wand luke | 5 % | -3.54 0.00 2.30 |
| labor | `laengstraeger` | Wand luke | 6 % | -3.22 -1.84 1.60 |
| labor | `laengstraeger` | Wand kasten_0 aussen | 5 % | 2.92 1.71 13.57 |
| labor | `laengstraeger` | Wand kasten_0 aussen | 5 % | 2.92 -1.71 13.57 |
| messe | `nm_druckkopf` | beute:nm_teiledrucker | 19 % | -7.75 -1.47 -27.58 |
| messe | `nm_radiatorlamelle` | beute:nm_klappradiator | 54 % | -7.75 -1.72 -24.87 |
| messe | `nm_radiatorlamelle` | beute:nm_klappradiator | 25 % | -7.75 -1.77 -24.87 |
| messe | `nm_radiatorlamelle` | beute:nm_klappradiator | 22 % | -7.75 -1.67 -24.87 |
| messe | `nm_radiatorlamelle` | beute:nm_klappradiator | 20 % | -7.75 -1.62 -24.87 |
| messe | `raumhalter` | Wand kasten_3 aussen | 4 % | 10.57 0.10 -31.22 |
| orbit 1 | `beute:j_kopfhoerer` | gt_kopf | 34 % | 42.11 0.52 21.40 |
| pruefschiff | `beute:rt_dose` | Wand kasten_5 aussen | 20 % | -0.43 4.10 -8.10 |
| pruefschiff | `blindkappe` | laengstraeger | 16 % | 2.70 -2.63 12.80 |
| pruefschiff | `blindkappe` | laengstraeger | 16 % | 0.00 -7.78 -1.50 |
| pruefschiff | `decktraeger` | Wand kasten_12 aussen, tuer_4 | 9 % | 0.00 0.00 -9.50 |
| pruefschiff | `f_schott` | Wand kasten_1 aussen, lade, tuer_0 | 40 % | 0.00 0.00 6.00 |
| pruefschiff | `grubenlampe` | Wand kasten_5 aussen, schacht | 28 % | 0.47 5.43 -7.95 |
| pruefschiff | `huellenfeld` | Wand fenster_bb | 11 % | -2.54 8.60 -6.93 |
| pruefschiff | `huellenfeld` | Wand fenster_bb | 11 % | -2.54 8.60 -9.78 |
| pruefschiff | `huellenfeld` | Wand fenster_sb | 11 % | 2.54 8.60 -9.78 |
| pruefschiff | `huellenfeld` | Wand fenster_sb | 11 % | 2.54 8.60 -6.93 |
| pruefschiff | `huellenfeld` | Wand fenster_bb | 4 % | -2.54 9.60 -8.35 |
| pruefschiff | `huellenfeld` | Wand fenster_sb | 4 % | 2.54 9.60 -8.35 |
| pruefschiff | `laengstraeger` | beute:rt_verzweiger_sprit | 35 % | 2.70 -2.23 13.02 |
| pruefschiff | `laengstraeger` | Wand kasten_13 aussen, tuer_5 | 26 % | -5.02 2.74 -5.44 |
| pruefschiff | `laengstraeger` | Wand kasten_13 aussen, tuer_5 | 26 % | -5.64 1.85 -4.70 |
| pruefschiff | `laengstraeger` | beute:rt_verzweiger_wasser | 17 % | -1.75 -2.55 13.90 |
| pruefschiff | `laengstraeger` | Wand kasten_7 aussen | 5 % | -10.65 2.91 -7.88 |
| pruefschiff | `laengstraeger` | Wand kasten_7 aussen | 5 % | -10.65 0.79 -7.88 |
| pruefschiff | `laengstraeger` | Wand maschine | 5 % | 3.87 2.05 12.80 |
| pruefschiff | `laengstraeger` | Wand maschine | 5 % | -3.87 2.05 12.80 |
| pruefschiff | `laengstraeger` | Wand kasten_7 aussen | 4 % | -10.65 3.43 -4.03 |
| pruefschiff | `laengstraeger` | Wand kasten_7 aussen | 4 % | -10.65 3.43 -7.37 |
| pruefschiff | `laengstraeger` | Wand kasten_7 aussen | 4 % | -10.65 0.79 -3.51 |
| pruefschiff | `laengstraeger` | Wand lade | 4 % | 3.79 2.75 5.80 |
| pruefschiff | `laengstraeger` | Wand lade | 4 % | 3.79 2.75 -1.60 |
| pruefschiff | `paneelrahmen` | Wand kasten_1 aussen, lade | 5 % | 2.90 -2.24 5.76 |
| pruefschiff | `schelle` | Wand kasten_5 aussen | 67 % | -0.49 5.38 -8.10 |
| pruefschiff | `schelle` | Wand kasten_5 aussen | 67 % | -0.49 6.42 -8.10 |
| pruefschiff | `schelle` | Wand ausguck, kasten_6 aussen | 28 % | 1.35 9.57 -9.93 |
| pruefschiff | `schelle` | Wand kasten_2 aussen, rechner | 27 % | -1.95 -0.55 -3.68 |
| pruefschiff | `schelle` | Wand kasten_5 aussen | 26 % | 0.49 6.45 -7.95 |
| pruefschiff | `schelle` | Wand kasten_1 aussen, lade | 15 % | -4.17 2.75 5.30 |
| pruefschiff | `schelle` | Wand kasten_1 aussen, lade | 13 % | -0.05 3.53 2.04 |
| pruefschiff | `schelle` | Wand kasten_0 aussen, maschine | 11 % | -4.17 2.25 11.07 |
| pruefschiff | `schelle` | Wand kasten_3 aussen | 9 % | -2.12 3.52 -3.62 |
| pruefschiff | `schelle` | Wand maschine | 8 % | 4.23 -2.25 12.18 |
| pruefschiff | `schelle` | Wand kasten_0 aussen, maschine | 8 % | 4.17 2.20 9.28 |
| pruefschiff | `schelle` | Wand wohnen | 4 % | -2.45 0.65 -3.68 |
| pruefschiff | `spant` | Wand fenster_sb | 5 % | 1.22 8.40 -7.08 |
| pruefschiff | `spant` | Wand fenster_bb | 5 % | -1.22 8.40 -9.63 |
| raetsel | `asteroid_5` | Wand kasten_6 aussen, kranken | 8 % | -0.27 0.30 -14.10 |
| raetsel | `beute:navcomputer` | beute:rr_kuehlkiste_offen | 16 % | 0.90 0.44 -30.00 |
| raetsel | `beute:rt_dose` | spant | 15 % | 4.85 2.75 -7.03 |
| raetsel | `beute:rt_dose` | spant | 13 % | 4.85 2.75 -26.65 |
| raetsel | `beute:rt_dose` | spant | 12 % | 4.85 2.75 -16.90 |
| raetsel | `beute:rt_dose` | spant | 12 % | 4.85 2.75 -36.53 |
| raetsel | `kappe` | Wand luke_ausleger | 5 % | 0.00 5.66 -32.36 |
| raetsel | `laengstraeger` | Wand luke_ausleger | 38 % | -0.80 7.60 -32.54 |
| raetsel | `laengstraeger` | Wand luke_ausleger | 38 % | 0.80 7.60 -32.54 |
| raetsel | `laengstraeger` | Wand kasten_11 aussen | 38 % | 3.28 6.78 -43.50 |
| raetsel | `laengstraeger` | Wand kasten_11 aussen | 38 % | 3.28 6.78 -45.44 |
| raetsel | `laengstraeger` | Wand kasten_1 aussen | 21 % | -0.99 1.10 37.65 |
| raetsel | `laengstraeger` | beute:wr_wassertank | 18 % | 3.44 -0.84 -32.03 |
| raetsel | `laengstraeger` | Wand kasten_11 aussen | 4 % | -3.82 9.02 -45.67 |
| raetsel | `laengstraeger` | Wand kasten_11 aussen | 4 % | -3.82 6.18 -45.67 |
| raetsel | `lu_schott` | Wand automatik, leit, tuer_8 | 88 % | -1.25 -0.55 -41.90 |
| raetsel | `lu_schott` | Wand automatik, leit, tuer_8 | 88 % | 1.25 -0.55 -41.90 |
| raetsel | `lu_schott` | lu_schottrahmen | 28 % | 1.25 -0.55 -41.90 |
| raetsel | `lu_schott` | lu_schottrahmen | 25 % | -1.25 -0.55 -41.90 |
| raetsel | `lu_schottrahmen` | Wand automatik, leit, tuer_8 | 30 % | 0.00 -0.55 -41.90 |
| raetsel | `lu_schottrahmen` | Wand bruecke, schleuse, tuer_9 | 30 % | 0.00 7.05 -37.00 |
| raetsel | `raumhalter` | spant | 12 % | -2.20 9.62 -41.42 |
| raetsel | `rr_brandfleck` | beute:f_verteiler | 59 % | -3.22 0.05 19.90 |
| raetsel | `rr_bruchkranz` | Wand bruchloch, kasten_6 aussen, kranken | 30 % | -3.52 0.40 -14.10 |
| raetsel | `rr_haltebuegel` | Wand kasten_10 aussen | 56 % | -0.51 2.35 -45.20 |
| raetsel | `rr_haltebuegel` | Wand kasten_10 aussen | 56 % | -0.51 3.55 -45.20 |
| raetsel | `rr_haltebuegel` | Wand kasten_10 aussen | 56 % | -0.51 4.75 -45.20 |
| raetsel | `rr_halter_ganz` | rr_ausleger_fuss | 20 % | 1.00 6.20 -31.98 |
| raetsel | `rr_halter_ganz` | rr_ausleger_fuss | 19 % | -1.00 6.20 -31.98 |
| raetsel | `rr_kernfach` | f_akkubank | 23 % | 1.00 -0.45 14.12 |
| raetsel | `rr_klemmzarge` | Wand pumpen, tuer_3 | 30 % | 0.00 -0.55 16.06 |
| raetsel | `rr_schacht` | Wand kasten_1 aussen, schacht | 26 % | -0.00 -0.00 42.20 |
| raetsel | `rr_schacht` | Wand kasten_1 aussen, schacht | 26 % | -0.00 -0.00 40.20 |
| raetsel | `rr_schacht` | Wand kasten_1 aussen, schacht | 26 % | -0.00 -0.00 38.20 |
| raetsel | `rr_schacht` | Wand kasten_1 aussen, schacht | 26 % | -0.00 -0.00 36.40 |
| raetsel | `rr_schacht_mund` | Wand kasten_0 aussen, vorraum | 40 % | 0.00 0.00 43.64 |
| raetsel | `rr_schacht_mund` | Wand kasten_2 aussen, maschine | 35 % | 0.00 0.00 35.17 |
| raetsel | `rr_spantrahmen` | Wand kasten_2 aussen, maschine | 8 % | 0.00 -0.60 28.65 |
| raetsel | `rr_spantrahmen` | Wand maschine, tuer_1 | 7 % | 0.00 0.00 35.15 |
| raetsel | `rr_spantrahmen` | Wand lade | 6 % | 0.00 -0.60 -0.04 |
| raetsel | `rr_spantrahmen` | Wand hals | 6 % | 0.00 -0.60 -5.65 |
| raetsel | `rr_spantrahmen` | Wand kranken | 6 % | 0.40 -0.60 -18.74 |
| raetsel | `rr_spantrahmen` | Wand kuehl | 6 % | 0.00 -0.45 -32.84 |
| raetsel | `rr_spantrahmen` | Wand bruecke, kasten_12 aussen | 6 % | 0.00 7.05 -33.46 |
| raetsel | `schelle` | Wand kasten_2 aussen, maschine | 22 % | -2.72 1.66 35.16 |
| raetsel | `schelle` | Wand kasten_1 aussen, schacht | 14 % | -0.32 1.05 36.17 |
| raetsel | `schelle` | Wand kasten_3 aussen, pumpen | 10 % | 4.42 -1.05 19.65 |
| raetsel | `schelle` | Wand kasten_2 aussen, maschine | 6 % | 2.95 3.13 29.87 |
| raetsel | `schelle` | Wand kasten_7 aussen | 5 % | 4.56 1.66 -27.29 |
| raetsel | `schelle` | Wand kasten_7 aussen | 5 % | 4.56 1.66 -29.30 |
| raetsel | `wr_blechfetzen_b` | Wand bruchloch, kranken | 5 % | -3.15 0.50 -16.50 |
| raetsel | `wr_kabeltrommel` | beute:wr_wassertank | 23 % | 2.00 -1.20 31.20 |
| tanker | `dock_ring` | kappe | 28 % | 0.00 -0.40 -28.10 |
| tanker | `huellenfeld` | Wand heckluke | 31 % | -3.25 4.94 19.80 |
| tanker | `huellenfeld` | Wand dachluke | 31 % | -3.25 4.94 -16.00 |
| tanker | `huellenfeld` | Wand dachluke | 18 % | -1.80 4.94 -16.80 |
| tanker | `huellenfeld` | Wand heckluke | 11 % | -1.80 4.94 20.70 |
| tanker | `huellenfeld` | Wand heckluke | 10 % | -0.85 4.94 19.80 |
| tanker | `huellenfeld` | Wand dachluke | 10 % | -0.85 4.94 -16.00 |
| tanker | `raumhalter` | Wand dachluke | 8 % | -2.52 4.12 -17.00 |
| tauschhof | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 7.55 |
| tauschhof | `laengstraeger` | Wand kasten_0 aussen, maschine | 40 % | 3.39 -1.85 9.89 |
| tauschhof | `laengstraeger` | Wand kasten_0 aussen | 31 % | 3.39 -1.00 8.72 |
| tauschhof | `raumhalter` | Wand kasten_6 aussen, tor2 | 17 % | -4.97 0.20 0.88 |
| tauschhof | `raumhalter` | Wand kasten_5 aussen, tor | 17 % | 4.97 0.20 0.88 |
| tauschhof | `raumhalter` | Wand kasten_6 aussen, tor2 | 9 % | -4.97 0.20 -4.75 |
| tauschhof | `raumhalter` | Wand kasten_5 aussen, tor | 9 % | 4.97 0.20 -4.75 |
| tauschhof | `schelle` | Wand kasten_0 aussen, maschine | 38 % | -3.39 -1.62 14.76 |
| tauschhof | `schelle` | Wand kasten_0 aussen, maschine | 35 % | 3.39 -0.15 14.63 |
| traeger | `ct_klammer` | huellenfeld | 20 % | -2.17 0.00 10.20 |
| traeger | `ct_klammer` | huellenfeld | 15 % | -2.17 0.00 -3.00 |
| traeger | `ct_klammer` | huellenfeld | 15 % | 2.17 0.00 -9.60 |
| traeger | `ct_klammer` | huellenfeld | 14 % | -0.00 -2.17 10.20 |
| traeger | `ct_klammer` | huellenfeld | 14 % | 0.00 2.17 3.60 |
| traeger | `ct_klammer` | huellenfeld | 14 % | -0.00 -2.17 -3.00 |
| traeger | `ct_klammer` | huellenfeld | 13 % | 0.00 2.17 16.80 |
| traeger | `ct_klammer` | huellenfeld | 13 % | -2.17 0.00 16.80 |
| traeger | `ct_klammer` | huellenfeld | 13 % | 2.17 0.00 16.80 |
| traeger | `ct_klammer` | huellenfeld | 13 % | 0.00 2.17 -9.60 |
| traeger | `ct_klammer` | huellenfeld | 13 % | -2.17 0.00 -9.60 |
| traeger | `ct_klammer` | huellenfeld | 12 % | -0.00 -2.17 3.60 |
| traeger | `dock_ring` | kappe | 35 % | 0.00 -0.40 -32.10 |
| traeger | `f_deckenlampe` | Wand kasten_1 aussen | 36 % | 0.00 0.87 14.30 |
| traeger | `f_deckenlampe` | Wand kasten_1 aussen | 36 % | 0.00 0.87 1.30 |
| traeger | `f_deckenlampe` | Wand kasten_1 aussen | 36 % | 0.00 0.87 -11.70 |
| traeger | `f_verteiler` | Wand kasten_1 aussen | 16 % | -0.80 0.20 19.00 |
| traeger | `griffstange` | Wand kasten_1 aussen | 32 % | -0.87 0.35 -14.00 |
| traeger | `huellenfeld` | Wand dachluke | 29 % | -3.00 4.74 -20.10 |
| traeger | `huellenfeld` | Wand dachluke | 11 % | -0.70 4.74 -20.10 |
| traeger | `huellenfeld` | Wand dachluke | 10 % | -1.70 4.74 -21.10 |
| traeger | `huellenfeld` | Wand dachluke | 7 % | -1.70 4.74 -18.75 |
| traeger | `laengstraeger` | Wand kasten_2 aussen, messe | 10 % | 3.20 2.02 -19.45 |
| traeger | `laengstraeger` | Wand kasten_4 aussen, lager | 10 % | -2.22 -3.00 -19.45 |
| traeger | `laengstraeger` | Wand kasten_4 aussen, lager | 10 % | 2.22 -3.00 -19.45 |
| traeger | `laengstraeger` | Wand dachluke | 9 % | -2.22 3.00 -19.45 |
| traeger | `laengstraeger` | Wand kasten_2 aussen, messe | 9 % | -3.20 2.02 -19.45 |
| traeger | `laengstraeger` | Wand kasten_4 aussen, lager | 8 % | 3.20 -2.02 -19.45 |
| traeger | `laengstraeger` | Wand kasten_4 aussen, lager | 5 % | -3.20 -2.02 -19.45 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 20.40 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 20.40 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 20.40 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 20.40 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 16.80 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 16.80 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 16.80 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 16.80 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 10.20 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 10.20 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 10.20 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 10.20 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 6.90 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 6.90 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 6.90 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 6.90 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 3.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 3.60 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 3.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 3.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 0.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 0.30 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 0.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 0.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 -3.00 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 -3.00 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 -3.00 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 -3.00 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 -6.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 -6.30 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 -6.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 -6.30 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 -9.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 -9.60 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 -9.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 -9.60 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 -13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 -13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 -13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 -13.50 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 -1.20 -17.40 |
| traeger | `raumhalter` | Wand gang | 40 % | 0.37 1.20 -17.40 |
| traeger | `raumhalter` | Wand gang | 40 % | -1.20 0.00 -17.40 |
| traeger | `raumhalter` | Wand gang | 40 % | 1.20 0.00 -17.40 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 20.40 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 20.40 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 16.80 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 16.80 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 13.50 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 13.50 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 10.20 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 10.20 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 6.90 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 6.90 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 3.60 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 3.60 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 0.30 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 0.30 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 -3.00 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 -3.00 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 -6.30 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 -6.30 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 -9.60 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 -9.60 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 -13.50 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 -13.50 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 -1.20 -17.40 |
| traeger | `raumhalter` | Wand gang | 36 % | -0.69 1.20 -17.40 |
| vermesser | `beute:tank` | f_wasseraufbereiter | 34 % | 1.30 -0.95 6.60 |
| vermesser | `c_strebe` | Wand kabine, kasten_1 aussen | 4 % | 0.00 3.00 1.40 |
| vermesser | `huellenfeld` | Wand luke | 100 % | -2.74 -1.50 3.15 |
| vermesser | `huellenfeld` | Wand luke | 25 % | -2.74 0.00 3.97 |
| vermesser | `huellenfeld` | Wand luke | 20 % | -2.74 1.05 3.15 |
| vermesser | `huellenfeld` | Wand luke | 16 % | -2.74 0.00 2.20 |
| vermesser | `huellenfeld` | Wand luke | 5 % | -2.30 -2.00 3.03 |
| vermesser | `laengstraeger` | Wand luke | 11 % | -2.42 -1.44 4.40 |
| vermesser | `laengstraeger` | Wand kasten_0 aussen | 5 % | 2.21 1.32 7.82 |
| vermesser | `laengstraeger` | Wand kasten_0 aussen | 4 % | 2.21 -1.32 7.82 |
| wrack | `beute:h_brieftasche` | k_hochbett | 15 % | -63.40 -17.45 42.35 |
| wrack | `beute:h_modellkran` | k_hochbett | 30 % | -57.80 -17.44 44.75 |
| wrack | `beute:j_energiezelle_leer` | Wand schlepper_kabine | 100 % | 1.57 -1.35 -1.91 |
| wrack | `beute:sp_panzer` | Wand frachter_maschine | 11 % | -0.24 1.60 7.09 |
| wrack | `c_antennenreihe` | Wand trakt_o3 aussen | 6 % | -62.90 -11.28 45.20 |
| wrack | `c_eckbeschlag` | Wand trakt_c5 aussen | 21 % | -55.50 -18.55 55.10 |
| wrack | `c_eckbeschlag` | Wand trakt_c5 aussen | 18 % | -55.50 -15.50 55.10 |
| wrack | `c_eckbeschlag` | Wand trakt_c1 aussen | 16 % | -55.62 -15.45 39.90 |
| wrack | `c_eckbeschlag` | Wand trakt_c6 aussen | 15 % | -64.50 -15.50 40.10 |
| wrack | `c_eckbeschlag` | Wand trakt_c8 aussen | 14 % | -65.05 -15.45 55.10 |
| wrack | `c_eckbeschlag` | Wand trakt_c8 aussen | 12 % | -65.05 -18.50 55.10 |
| wrack | `c_erker` | Wand b_f_eck2 | 5 % | -57.40 -16.80 55.66 |
| wrack | `c_erker` | Wand b_f_kueche2 | 4 % | -63.00 -16.80 55.66 |
| wrack | `c_fenster` | Wand b_f_o_wasch, trakt_o3 aussen | 26 % | -64.59 -13.40 45.10 |
| wrack | `c_fenster` | Wand b_f_o_lager, trakt_o1 aussen | 15 % | -55.53 -13.45 48.10 |
| wrack | `c_fenster` | Wand trakt_c2 aussen | 6 % | -55.53 -16.65 43.75 |
| wrack | `c_fenster` | Wand trakt_c4 aussen | 6 % | -55.57 -16.65 49.35 |
| wrack | `c_fenster` | Wand trakt_c6 aussen | 6 % | -64.55 -16.65 41.10 |
| wrack | `c_fenster` | Wand trakt_c3 aussen | 4 % | -55.65 -16.65 47.00 |
| wrack | `c_fenster` | Wand trakt_c7 aussen | 4 % | -64.63 -16.65 46.20 |
| wrack | `c_strahler` | dock_balg | 13 % | -60.00 -15.82 56.75 |
| wrack | `c_strahler` | Wand trakt_o5 aussen | 8 % | -61.50 -11.90 56.30 |
| wrack | `dock_ring` | Wand b_f_dock | 4 % | -60.00 -17.00 55.60 |
| wrack | `f_wartungsluke` | Wand hangar, kasten_0 aussen, wl_hangar | 31 % | -5.90 2.10 8.10 |
| wrack | `f_wartungsluke` | Wand gang_a, kasten_4 aussen, wl_technik | 31 % | -1.30 0.00 -11.00 |
| wrack | `f_wartungsluke` | Wand kasten_14 aussen, reaktor, wl_turm | 31 % | 4.00 7.90 -23.50 |
| wrack | `f_wartungsluke` | Wand hangar, kasten_0 aussen, wl_hangar2 | 30 % | 5.10 -3.60 -0.90 |
| wrack | `f_wartungsluke` | Wand gang_a, kasten_4 aussen, wl_gang | 30 % | 1.30 0.00 -15.10 |
| wrack | `f_wartungsluke` | Wand kasten_7 aussen, knoten, wl_knoten | 30 % | 0.00 -2.10 -27.00 |
| wrack | `f_wartungsluke` | Wand crew, kasten_11 aussen, wl_crew | 30 % | 17.10 -1.70 -23.50 |
| wrack | `f_wartungsluke` | Wand kasten_5 aussen, lager, wl_lager | 30 % | -4.50 1.60 -19.00 |
| wrack | `g_feuerloescher` | k_kabinentuer | 18 % | -59.24 -17.20 50.56 |
| wrack | `huellenfeld` | radiator | 66 % | 22.10 3.44 -22.67 |
| wrack | `huellenfeld` | radiator | 41 % | 7.94 8.55 -24.30 |
| wrack | `huellenfeld` | radiator | 41 % | 7.96 11.65 -24.30 |
| wrack | `huellenfeld` | radiator | 37 % | 24.60 3.45 -22.67 |
| wrack | `huellenfeld` | radiator | 35 % | 16.40 3.44 -22.67 |
| wrack | `huellenfeld` | radiator | 34 % | 19.30 3.44 -22.67 |
| wrack | `huellenfeld` | radiator | 28 % | -7.94 11.65 -29.70 |
| wrack | `huellenfeld` | radiator | 28 % | 7.94 15.60 -24.30 |
| wrack | `huellenfeld` | radiator | 20 % | 19.30 3.46 -27.00 |
| wrack | `huellenfeld` | radiator | 20 % | -7.96 8.55 -24.30 |
| wrack | `huellenfeld` | radiator | 18 % | -7.94 11.65 -24.30 |
| wrack | `kappe` | f_wasseraufbereiter | 12 % | -7.55 0.00 -9.96 |
| wrack | `laengstraeger` | Wand gang_b, kasten_10 aussen | 21 % | 4.74 0.00 -25.60 |
| wrack | `laengstraeger` | Wand kasten_13 aussen, steig | 21 % | 1.40 4.34 -27.00 |
| wrack | `laengstraeger` | Wand gang_b, kasten_10 aussen | 20 % | 4.74 0.00 -28.40 |
| wrack | `laengstraeger` | Wand kasten_13 aussen, steig | 20 % | -1.40 4.34 -27.00 |
| wrack | `laengstraeger` | Wand gang_a, kasten_4 aussen | 18 % | 1.40 0.00 -10.14 |
| wrack | `laengstraeger` | Wand gang_a, kasten_4 aussen | 18 % | 1.40 0.00 -21.76 |
| wrack | `laengstraeger` | Wand gang_a, kasten_6 aussen | 18 % | 1.40 0.00 -22.74 |
| wrack | `laengstraeger` | Wand kasten_22 aussen, kasten_23 aussen, s1b | 17 % | 22.00 4.80 -31.00 |
| wrack | `laengstraeger` | Wand gang_a, kasten_4 aussen | 15 % | -1.40 0.00 -10.14 |
| wrack | `laengstraeger` | Wand gang_a, kasten_4 aussen | 15 % | -1.40 0.00 -21.76 |
| wrack | `laengstraeger` | Wand gang_a, kasten_6 aussen | 15 % | -1.40 0.00 -22.74 |
| wrack | `laengstraeger` | Wand gang_a, kasten_2 aussen | 13 % | 1.40 0.00 -9.16 |
| wrack | `laengstraeger` | Wand kasten_17 aussen, leck | 11 % | 4.40 18.96 -27.00 |
| wrack | `laengstraeger` | Wand kasten_20 aussen, s2c | 11 % | 4.00 10.95 -12.38 |
| wrack | `laengstraeger` | Wand kasten_24 aussen | 10 % | 16.88 6.40 -31.00 |
| wrack | `laengstraeger` | Wand gang_a, kasten_2 aussen | 9 % | -1.40 0.00 -9.16 |
| wrack | `laengstraeger` | Wand kasten_17 aussen, leck | 8 % | 1.40 18.96 -27.00 |
| wrack | `laengstraeger` | Wand kasten_19 aussen | 8 % | 4.00 9.57 -5.95 |
| wrack | `laengstraeger` | Wand kasten_18 aussen | 6 % | 4.00 6.37 -5.00 |
| wrack | `laengstraeger` | Wand kasten_18 aussen | 6 % | 4.00 8.50 -5.00 |
| wrack | `laengstraeger` | Wand kasten_18 aussen | 6 % | 4.00 10.63 -5.00 |
| wrack | `laengstraeger` | Wand kasten_24 aussen | 6 % | 15.45 7.20 -31.00 |
| wrack | `laengstraeger` | Wand kasten_24 aussen | 6 % | 15.45 9.20 -31.00 |
| wrack | `laengstraeger` | Wand kasten_24 aussen | 6 % | 15.45 11.20 -31.00 |
| wrack | `luke_rahmen` | Wand luke2, reaktor, s1d | 41 % | 6.15 11.45 -31.00 |
| wrack | `luke_rahmen` | Wand luke4, reaktor, s2d | 41 % | -2.00 10.95 -20.85 |
| wrack | `luke_rahmen` | Wand crew, kasten_12 aussen, luke1, s1a | 32 % | 22.00 1.75 -31.00 |
| wrack | `luke_rahmen` | Wand hangar, kasten_3 aussen, luke3, s2a | 32 % | 4.00 3.65 -5.00 |
| wrack | `schott_rahmen` | Wand b_raum, b_schleuse, b_tuer1 | 56 % | -49.80 -17.00 22.00 |
| wrack | `schott_rahmen` | Wand gang_a, hangar, tuer1 | 55 % | -0.00 0.00 -8.20 |
| wrack | `schott_rahmen` | Wand gang_a, knoten, tuer2 | 55 % | -0.00 0.00 -24.60 |
| wrack | `schott_rahmen` | Wand gang_a, lager, tuer_l | 55 % | -1.40 0.00 -17.00 |
| wrack | `schott_rahmen` | Wand gang_b, knoten, tuer3 | 55 % | 2.40 0.00 -27.00 |
| wrack | `schott_rahmen` | Wand crew, gang_b, tuer4 | 55 % | 15.20 0.00 -27.00 |
| wrack | `schott_rahmen` | Wand b_schleuse, b_stollen, b_tuer2 | 55 % | -46.40 -17.00 22.00 |
| wrack | `schott_rahmen` | Wand b_kehre, b_raum, b_tuer3 | 54 % | -58.20 -17.00 22.00 |
| wrack | `schott_rahmen` | Wand b_flur, b_schleuse2, b_t_eck, b_t_schl | 30 % | -60.00 -17.00 52.80 |
| wrack | `schott_rahmen` | Wand b_stollen | 17 % | -37.85 -17.00 22.00 |
