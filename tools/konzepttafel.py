"""Zwei Entwuerfe je Aufgabe untereinander mit Namen und Idee: python tools/konzepttafel.py AUSGABE ID "Titel" "Idee" [ID "Titel" "Idee" ...]"""
import sys
from PIL import Image, ImageDraw, ImageFont
a = sys.argv[2:]
zeilen = [a[i:i + 3] for i in range(0, len(a), 3)]
f, g = (ImageFont.truetype("C:/Windows/Fonts/" + n, s) for n, s in (("segoeuib.ttf", 46), ("segoeui.ttf", 32)))
bilder = [Image.open(f".tmp/bild/{z[0]}.jpg") for z in zeilen]
w, h = bilder[0].size
t = Image.new("RGB", (w, (h + 130) * len(zeilen)), "#1d2328")
d = ImageDraw.Draw(t)
for i, (z, b) in enumerate(zip(zeilen, bilder)):
    y = i * (h + 130)
    d.text((30, y + 10), z[1], "#f2e6cf", f)
    d.text((30, y + 74), z[2], "#b9c4cc", g)
    t.paste(b, (0, y + 130))
t.save(sys.argv[1], quality=88)
