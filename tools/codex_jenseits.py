"""Codex-Sitzung fuer die Schiffe, die von jenseits zurueckkamen: python tools/codex_jenseits.py AUFTRAG [bild ...]
Eigene Sitzung in auftraege/jenseits/, sonst wie tools/codex_raetsel.py. Codex liest nur."""
import re, sys, types

quelle = open("tools/codex_raetsel.py", encoding="utf8").read()
m = types.ModuleType("codex_raetsel")
exec(compile(quelle.rsplit("\nmain()", 1)[0], "codex_raetsel", "exec"), m.__dict__)
m.ORT = "auftraege/jenseits/"
m.ERLAUBT = re.compile(r"^(models/jenseits_\w+\.gd|data/jenseits\.json|data/schiffe/\w+_jenseits\.json)$")
m.main()
