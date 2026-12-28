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

# 1 Duesenbuendel (v2: eckig, breit gezogen, Vectoring)
cx, cy = zelle(0, "1  Düsenbündel (eckig, Vectoring)", "Breiter eckiger Stahlrahmen, sechs Düsen auf\nschwenkbaren Gabeln (Schub lenkbar), Hitzeschild.")
d.rounded_rectangle([cx - 320, cy - 150, cx + 320, cy + 150], 16, fill=DUNKEL, outline=ROST, width=16)
d.rectangle([cx - 340, cy - 12, cx + 340, cy + 12], fill=ROST)
for k in range(3):
    x = cx - 210 + k * 210
    for oy, sh in ((-80, -10), (80, 12)):
        d.rounded_rectangle([x - 84, cy + oy - 52, x + 84, cy + oy + 52], 12, fill=STAHL, outline=(24, 22, 20), width=5)
        d.ellipse([x - 44 + sh, cy + oy - 40, x + 44 + sh, cy + oy + 40], fill=DUNKEL, outline=ROST, width=6)
        glut(x + sh, cy + oy, 34, 9)
        d.line([(x - 84, cy + oy), (x - 120, cy + oy)], fill=ROST, width=12)
for px in (-300, 300):
    for py in (-130, 130):
        schraube(cx + px, cy + py, 9)
rost_flecken(cx - 320, cy - 150, cx + 320, cy + 150)

# 2 Klappenschub (v2: Anlehnung an Battlestar-Galactica-Triebwerke: Dreiergruppe, Rippenringe, tiefe Duesen)
cx, cy = zelle(1, "2  Klappenschub (Galactica-Stil)", "Drei tiefe Düsen im Dreieck, gerippte Ringe,\nschwenkende Klappen innen, Glut im Schlund.")
d.polygon([(cx, cy - 250), (cx + 290, cy + 200), (cx - 290, cy + 200)], fill=(44, 41, 38), outline=ROST)
def duese(x, y, R):
    for k in range(6):
        rr = R - k * 7
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=STAHL if k % 2 == 0 else (70, 65, 60), outline=(24, 22, 20), width=3)
    r0 = R - 48
    d.ellipse([x - r0, y - r0, x + r0, y + r0], fill=(22, 14, 10))
    for k in range(5, 0, -1):
        rr = r0 * k / 5
        c = (int(60 + 40 * (5 - k)), int(24 + 30 * (5 - k)), 10)
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=c)
    glut(x, y, r0 * 0.8, 12)
    for k in range(10):
        a_ = 2 * math.pi * k / 10
        d.polygon([(x + 0.38 * r0 * math.cos(a_), y + 0.38 * r0 * math.sin(a_)),
                   (x + r0 * math.cos(a_ - .12), y + r0 * math.sin(a_ - .12)),
                   (x + r0 * math.cos(a_ + .12), y + r0 * math.sin(a_ + .12))], fill=(80, 70, 62, 200), outline=(24, 22, 20))
    for k in range(12):
        a_ = 2 * math.pi * k / 12
        d.line([(x + (R - 6) * math.cos(a_), y + (R - 6) * math.sin(a_)), (x + (R - 40) * math.cos(a_), y + (R - 40) * math.sin(a_))], fill=ROST, width=6)
duese(cx, cy - 90, 120); duese(cx - 140, cy + 100, 120); duese(cx + 140, cy + 100, 120)
rost_flecken(cx - 290, cy - 250, cx + 290, cy + 200)

# 3 Plasmaschlitz (v2: massiver Stahlrahmen)
cx, cy = zelle(2, "3  Offener Plasmaschlitz", "Dicker genieteter Stahlrahmen, Hitzeschildlamellen,\nVerstärkungsrippen. Glut nur als Schlitz.")
d.rounded_rectangle([cx - 350, cy - 230, cx + 350, cy + 230], 26, fill=(78, 72, 66), outline=(24, 22, 20), width=6)
d.rounded_rectangle([cx - 300, cy - 175, cx + 300, cy + 175], 14, fill=STAHL, outline=(24, 22, 20), width=5)
d.rounded_rectangle([cx - 270, cy - 30, cx + 270, cy + 30], 10, fill=(255, 160, 70))
glut(cx, cy, 110, 10)
for k in range(-8, 9):
    x = cx + k * 32
    d.polygon([(x - 9, cy - 175), (x + 9, cy - 175), (x + 22, cy - 42), (x - 22, cy - 42)], fill=DUNKEL)
    d.polygon([(x - 9, cy + 175), (x + 9, cy + 175), (x + 22, cy + 42), (x - 22, cy + 42)], fill=DUNKEL)
for sx in (-1, 1):
    d.rectangle([cx + sx * 350 - 22, cy - 260, cx + sx * 350 + 22, cy + 260], fill=ROST)
for k in range(-6, 7):
    schraube(cx + k * 50, cy - 205, 8); schraube(cx + k * 50, cy + 205, 8)
for k in range(-2, 3):
    d.rectangle([cx + k * 120 - 10, cy - 230, cx + k * 120 + 10, cy - 175], fill=ROST)
    d.rectangle([cx + k * 120 - 10, cy + 175, cx + k * 120 + 10, cy + 230], fill=ROST)
rost_flecken(cx - 350, cy - 230, cx + 350, cy + 230, 26)

# 4 Tandem (v2: eckig, verstellbare Lueftungsgitter)
cx, cy = zelle(3, "4  Tandemtriebwerk (eckig)", "Zwei eckige Kästen übereinander, verstellbare\nLüftungsgitter am Ende wie bei Schächten.")
for oy in (-125, 125):
    d.rounded_rectangle([cx - 310, cy + oy - 95, cx + 250, cy + oy + 95], 8, fill=STAHL, outline=(24, 22, 20), width=5)
    d.rectangle([cx + 250, cy + oy - 105, cx + 320, cy + oy + 105], fill=DUNKEL, outline=ROST, width=7)
    for k in range(7):
        y = cy + oy - 90 + k * 30
        d.polygon([(cx + 255, y), (cx + 316, y - 10), (cx + 316, y + 4), (cx + 255, y + 14)], fill=(70, 62, 55), outline=(24, 22, 20))
    glut(cx + 285, cy + oy, 30, 8)
    for k in range(8):
        x = cx - 280 + k * 34
        d.rectangle([x, cy + oy - 70, x + 18, cy + oy + 70], fill=(60, 55, 50))
    d.rectangle([cx - 310, cy + oy - 20, cx + 250, cy + oy - 8], fill=ROST)
d.rectangle([cx - 310, cy - 20, cx + 250, cy + 20], fill=(70, 66, 62), outline=(24, 22, 20))
for x in range(-290, 250, 50):
    schraube(cx + x, cy)
rost_flecken(cx - 300, cy - 220, cx + 300, cy + 220, 20)

# 5 Tunnel (v2: sichtbarer Ventilator, volle Glut, Tiefe)
cx, cy = zelle(4, "5  Schubtunnel (Ventilator)", "Eckiger Tunnel, tief innen ein Ventilator in voller\nGlut. Gitter nur als Schutz davor.")
d.rectangle([cx - 250, cy - 230, cx + 250, cy + 230], fill=STAHL, outline=(24, 22, 20), width=6)
for k in range(5):
    m = 190 - k * 28
    c = (int(30 + k * 40), int(14 + k * 18), 8)
    d.rectangle([cx - m, cy - m, cx + m, cy + m], fill=c if k < 4 else (255, 170, 70))
glut(cx, cy, 120, 12)
for k in range(9):
    a = 2 * math.pi * k / 9 + 0.2
    d.polygon([(cx, cy), (cx + 105 * math.cos(a - 0.22), cy + 105 * math.sin(a - 0.22)),
               (cx + 105 * math.cos(a + 0.28), cy + 105 * math.sin(a + 0.28))], fill=(60, 40, 30, 235), outline=(255, 190, 110, 200))
d.ellipse([cx - 24, cy - 24, cx + 24, cy + 24], fill=(50, 46, 42), outline=ROST, width=5)
for k in range(-2, 3):
    d.rectangle([cx - 190, cy + k * 80 - 4, cx + 190, cy + k * 80 + 4], fill=(95, 85, 76))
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
