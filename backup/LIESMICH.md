# Spinne, Sicherungen vom 30.12.2026

| Ordner | Stand |
|---|---|
| `spinne_v1` | erste Fassung zum Reiten: R macht die Figur schlaff, sie steigt dabei ab |
| `spinne_v2` | R macht die Spinne schlaff, die Figur bleibt sitzen |

Zurückholen: `spinne.gd` nach `world/`, `riss.gdshader` nach `kit/`, `ut_spinne.gd` nach `models/` kopieren.
Für v1 zusätzlich in `main.gd` hinter `is_action_pressed("schlaff")` das `and reitet == null` samt Kommentar entfernen.
