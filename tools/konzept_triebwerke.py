"""Konzeptblatt: sechs Triebwerkstypen (Sci-Fi, keine Raketenglocke, keine blauen Leuchtkreise). Aufruf: python tools/konzept_triebwerke.py [ziel.png]"""
import sys, math
from PIL import Image, ImageDraw, ImageFont

W, H = 2400, 1560
bg = (28, 26, 24)
img = Image.new("RGB", (W, H), bg)
d = ImageDraw.Draw(img, "RGBA")
STAHL = (92, 86, 80); ROST = (140, 82, 48); DUNKEL = (48, 44, 41); GLUT = (255, 150, 60); HELL = (255, 214, 140)
try:
    f1 = ImageFont.truetype("arial.ttf", 34); f2 = ImageFont.truetype("arial.ttf", 22); f0 = ImageFont.truetype("arial.ttf", 44)
except Exception:
    f1 = f2 = f0 = ImageFont.load_default()

def glut(cx, cy, r, n=14):
    for i in range(n, 0, -1):
        k = i / n
        a = int(255 * (1 - k) ** 1.4 * 0.9)
        rr = r * (0.35 + 0.65 * k)
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=(255, int(120 + 90 * (1 - k)), int(40 + 60 * (1 - k)), max(a, 12)))

def rost_flecken(x0, y0, x1, y1, n=18):
    import random
    r = random.Random(int(x0 + y0))
    for _ in range(n):
        x = r.uniform(x0, x1); y = r.uniform(y0, y1); s = r.uniform(6, 22)
        d.ellipse([x - s, y - s * .6, x + s, y + s * .6], fill=(150, 80, 40, 70))

def zelle(i, titel, text):
    cx = 400 + (i % 3) * 800; cy = 420 + (i // 3) * 740
    d.rounded_rectangle([cx - 370, cy - 330, cx + 370, cy + 330], 14, outline=(80, 74, 68), width=3, fill=(36, 33, 30))
    d.text((cx - 350, cy - 318), titel, font=f1, fill=(236, 224, 205))
    d.text((cx - 350, cy + 262), text, font=f2, fill=(180, 170, 155))
    return cx, cy - 25

def streben(cx, cy, r1, r2, n, breite=14):
    for k in range(n):
        a = 2 * math.pi * k / n + 0.3
        p = [(cx + r1 * math.cos(a), cy + r1 * math.sin(a)), (cx + r2 * math.cos(a), cy + r2 * math.sin(a))]
        d.line(p, fill=ROST, width=breite)

def schraube(x, y, r=6):
    d.ellipse([x - r, y - r, x + r, y + r], fill=(60, 56, 52), outline=(130, 120, 108))

# 1 Duesenbuendel
cx, cy = zelle(0, "1  Düsenbündel", "Sieben kurze Rohrdüsen in einem Stahlkorb,\nVerstrebungen, Hitzeschild als Ring.")
d.ellipse([cx - 250, cy - 250, cx + 250, cy + 250], fill=DUNKEL, outline=ROST, width=16)
streben(cx, cy, 90, 250, 12, 18)
pos = [(0, 0)] + [(150 * math.cos(a * math.pi / 3), 150 * math.sin(a * math.pi / 3)) for a in range(6)]
for dx, dy in pos:
    d.ellipse([cx + dx - 66, cy + dy - 66, cx + dx + 66, cy + dy + 66], fill=STAHL, outline=(30, 28, 26), width=5)
    glut(cx + dx, cy + dy, 52)
rost_flecken(cx - 250, cy - 250, cx + 250, cy + 250)

# 2 Klappenschub
cx, cy = zelle(1, "2  Klappenschub", "Zwölf schwere Klappen wie eine Blende,\nje nach Schub offen oder fast zu. Glut im Spalt.")
glut(cx, cy, 190)
for k in range(12):
    a0 = 2 * math.pi * k / 12; a1 = a0 + 2 * math.pi / 12 * 0.86
    pts = [(cx + 70 * math.cos(a0), cy + 70 * math.sin(a0)), (cx + 250 * math.cos(a0 - .02), cy + 250 * math.sin(a0 - .02)),
           (cx + 250 * math.cos(a1), cy + 250 * math.sin(a1)), (cx + 110 * math.cos(a1), cy + 110 * math.sin(a1))]
    d.polygon(pts, fill=STAHL if k % 3 else ROST, outline=(24, 22, 20))
d.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=DUNKEL, outline=ROST, width=6)
rost_flecken(cx - 250, cy - 250, cx + 250, cy + 250)

# 3 Plasmaschlitz
cx, cy = zelle(2, "3  Offener Plasmaschlitz", "Breiter flacher Schlitz mit Lamellen als Hitzeschutz,\nGlut nur als dünne Linie, keine Düse.")
d.rounded_rectangle([cx - 320, cy - 130, cx + 320, cy + 130], 18, fill=STAHL, outline=(24, 22, 20), width=5)
d.rounded_rectangle([cx - 290, cy - 28, cx + 290, cy + 28], 10, fill=(255, 160, 70))
glut(cx, cy, 120, 10)
for k in range(-9, 10):
    x = cx + k * 30
    d.polygon([(x - 8, cy - 130), (x + 8, cy - 130), (x + 22, cy - 40), (x - 22, cy - 40)], fill=DUNKEL)
    d.polygon([(x - 8, cy + 130), (x + 8, cy + 130), (x + 22, cy + 40), (x - 22, cy + 40)], fill=DUNKEL)
for sx in (-1, 1):
    d.rectangle([cx + sx * 330 - 14, cy - 200, cx + sx * 330 + 14, cy + 200], fill=ROST)
rost_flecken(cx - 320, cy - 130, cx + 320, cy + 130, 22)

# 4 Tandem
cx, cy = zelle(3, "4  Tandemtriebwerk", "Zwei lange Rohrtriebwerke übereinander,\nverschraubte Stahlträger, Hitzeblech dazwischen.")
for oy in (-120, 120):
    d.rounded_rectangle([cx - 300, cy + oy - 78, cx + 300, cy + oy + 78], 70, fill=STAHL, outline=(24, 22, 20), width=5)
    d.ellipse([cx + 210, cy + oy - 66, cx + 330, cy + oy + 66], fill=DUNKEL, outline=ROST, width=8)
    glut(cx + 270, cy + oy, 48)
    for x in range(-260, 200, 90):
        d.rectangle([cx + x, cy + oy - 78, cx + x + 14, cy + oy + 78], fill=ROST)
d.rectangle([cx - 320, cy - 18, cx + 300, cy + 18], fill=(70, 66, 62), outline=(24, 22, 20))
for x in range(-300, 300, 50):
    schraube(cx + x, cy)
d.rectangle([cx - 330, cy - 230, cx - 300, cy + 230], fill=ROST)
rost_flecken(cx - 300, cy - 190, cx + 300, cy + 190, 20)

# 5 Tunnel
cx, cy = zelle(4, "5  Schubtunnel", "Eckiger Tunnel durch den Rumpf, Gitter und Rippen,\nGlut tief innen. Sieht aus wie ein Schornstein.")
d.rectangle([cx - 250, cy - 230, cx + 250, cy + 230], fill=STAHL, outline=(24, 22, 20), width=6)
d.rectangle([cx - 190, cy - 170, cx + 190, cy + 170], fill=(18, 16, 14))
glut(cx, cy + 20, 150)
for k in range(-4, 5):
    d.rectangle([cx + k * 42 - 6, cy - 170, cx + k * 42 + 6, cy + 170], fill=(80, 70, 62))
for k in range(-3, 4):
    d.rectangle([cx - 190, cy + k * 48 - 5, cx + 190, cy + k * 48 + 5], fill=(80, 70, 62))
for px, py in ((-250, -230), (250, -230), (-250, 230), (250, 230)):
    d.rectangle([cx + px - 30, cy + py - 30, cx + px + 30, cy + py + 30], fill=ROST)
for k in range(8):
    schraube(cx - 230 + k * 66, cy - 205); schraube(cx - 230 + k * 66, cy + 205)
rost_flecken(cx - 250, cy - 230, cx + 250, cy + 230, 22)

# 6 Schraeger Doppelauspuff
cx, cy = zelle(5, "6  Seitenauspuffe", "Zwei schräg nach hinten außen gestellte Rohre\nmit Hitzeschutzblech, wie bei Schwerlastern.")
d.rounded_rectangle([cx - 90, cy - 250, cx + 90, cy + 250], 20, fill=DUNKEL, outline=ROST, width=8)
for sx in (-1, 1):
    pts = [(cx + sx * 60, cy - 190), (cx + sx * 300, cy - 120), (cx + sx * 300, cy + 120), (cx + sx * 60, cy + 190)]
    d.polygon(pts, fill=STAHL, outline=(24, 22, 20))
    d.ellipse([cx + sx * 300 - 40, cy - 100, cx + sx * 300 + 40, cy + 100], fill=DUNKEL, outline=ROST, width=8)
    glut(cx + sx * 300, cy, 42)
    for k in range(4):
        y = cy - 110 + k * 70
        d.line([(cx + sx * 80, y), (cx + sx * 290, y + (0 if k < 2 else 0))], fill=ROST, width=10)
    d.polygon([(cx + sx * 70, cy - 230), (cx + sx * 330, cy - 160), (cx + sx * 330, cy - 120), (cx + sx * 70, cy - 190)], fill=(70, 62, 55))
rost_flecken(cx - 300, cy - 230, cx + 300, cy + 230)

d.text((40, 16), "Triebwerke – Konzeptblatt (Ansicht von hinten)   keine Raketenglocke, keine blauen Leuchtkreise", font=f0, fill=(230, 218, 198))
d.text((40, H - 40), "Schematische Skizzen zur Auswahl, kein Spielmodell. Rost, Glut und warmes Licht.", font=f2, fill=(150, 140, 125))
img.save(sys.argv[1] if len(sys.argv) > 1 else "docs/bilder/triebwerke_konzept.png")
