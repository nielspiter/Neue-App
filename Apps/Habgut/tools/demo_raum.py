#!/usr/bin/env python3
"""Zeichnet das Beispielbild (Resources/DemoPhotos/demo-scan.jpg): ein Wohnzimmer von vorn, selbst gezeichnet, kein fremdes Foto.
Es dient der Beispiel-Auswertung und den Bildschirmfotos; die Nummern in DemoInventory.json (spot_x, spot_y) passen dazu."""
import os, random
from PIL import Image, ImageDraw, ImageFilter
K = 2
W, H = 1200, 900
img = Image.new("RGB", (W * K, H * K), "#E9E4DA")
d = ImageDraw.Draw(img)
def r(x0, y0, x1, y1, fill, rad=0, line=None, w=2):
    d.rounded_rectangle((x0*K, y0*K, x1*K, y1*K), rad*K, fill=fill, outline=line, width=w*K)
def p(points, fill): d.polygon([(x*K, y*K) for x, y in points], fill=fill)
def l(points, fill, w): d.line([(x*K, y*K) for x, y in points], fill=fill, width=int(w*K), joint="curve")
# Licht vom Fenster rechts, Boden, Fußleiste
for x in range(W * K):
    t = x / (W * K)
    d.line((x, 0, x, 665 * K), fill=tuple(int(a + (b - a) * t) for a, b in zip((222, 216, 205), (240, 236, 228))))
p([(0, 665), (W, 665), (W, H), (0, H)], "#B99B78")
for x in range(-600, 1900, 110): l([(600 + (x - 600) * 0.62, 665), (x, H)], "#A98B69", 1.5)
r(0, 648, W, 667, "#F6F3EC")
# Schatten am Boden
sh = Image.new("L", img.size, 0); s = ImageDraw.Draw(sh)
for box in ((40, 690, 350, 716), (400, 706, 815, 742), (905, 700, 1190, 724), (825, 706, 885, 722)): s.ellipse([v * K for v in box], fill=120)
sh = sh.filter(ImageFilter.GaussianBlur(9 * K)); img.paste("#5D4830", (0, 0), sh); d = ImageDraw.Draw(img)
# Teppich
p([(330, 885), (400, 770), (850, 770), (930, 885)], "#7F93A8"); p([(352, 875), (411, 780), (840, 780), (906, 875)], "#93A6B9")
for i in range(1, 6): l([(352 + i*9.8, 875 - i*15.8), (906 - i*11, 875 - i*15.8)], "#8799AD", 2)
# Zwei Regale mit Büchern
random.seed(4)
cols = ["#7A3B32", "#2F4B66", "#C8A24A", "#54705B", "#D9CFBF", "#8B5E3C", "#3B3F4A", "#A9653B", "#6A7F94", "#E4DCCB"]
for x0 in (52, 200):
    r(x0, 176, x0 + 142, 702, "#FBFAF7", 2, "#CFC8BA", 2)
    for i in range(5):
        top, bottom = 188 + i * 103, 188 + i * 103 + 88
        r(x0 + 9, top, x0 + 133, bottom, "#E2DCCF")
        x = x0 + 11
        full = 131 if (i + x0) % 3 else 88
        while x < x0 + full - 10:
            w = random.randint(8, 15); h = random.randint(56, 80)
            r(x, bottom - h, x + w, bottom, random.choice(cols), 1); x += w + 1
        if full == 88: r(x0 + 100, bottom - 34, x0 + 124, bottom, "#9C6B4A", 6)
# Bild über dem Sofa
r(520, 190, 700, 330, "#FBFAF7", 2, "#4A4036", 5); p([(530, 318), (590, 240), (636, 290), (664, 258), (690, 318)], "#9FB3A3"); d.ellipse([v*K for v in (640, 210, 666, 236)], fill="#DDB45E")
# Sofa
r(418, 486, 806, 640, "#8C9097", 26); r(436, 498, 612, 610, "#989DA4", 16); r(614, 498, 790, 610, "#989DA4", 16)
r(400, 548, 452, 696, "#7F838A", 20); r(772, 548, 824, 696, "#7F838A", 20)
r(446, 596, 612, 668, "#A2A7AE", 12); r(613, 596, 778, 668, "#A2A7AE", 12); r(446, 660, 778, 698, "#868A91", 6)
for x in (424, 786): p([(x, 696), (x + 14, 696), (x + 11, 722), (x + 5, 722)], "#7A5635")
p([(462, 540), (528, 528), (540, 594), (474, 606)], "#C98B4A"); p([(706, 532), (768, 546), (756, 606), (694, 594)], "#4F6C86")
# Stehlampe
l([(855, 316), (855, 706)], "#4A4A4C", 5); r(826, 702, 884, 712, "#4A4A4C", 5); p([(824, 318), (838, 246), (872, 246), (886, 318)], "#F3E3BC")
# Fernseher auf Lowboard
r(918, 596, 1184, 694, "#FBFAF7", 3, "#CFC8BA", 2); l([(1051, 604), (1051, 688)], "#CFC8BA", 2)
for x in (930, 1160): r(x, 694, x + 12, 714, "#7A5635")
r(930, 412, 1174, 562, "#1D2126", 6); r(937, 419, 1167, 553, "#2B323A", 3); p([(937, 419), (1040, 419), (980, 553), (937, 553)], "#363F49")
r(1036, 562, 1068, 588, "#1D2126"); r(1004, 586, 1100, 597, "#1D2126", 4)
# Couchtisch
p([(470, 772), (738, 772), (766, 800), (442, 800)], "#A8733F"); r(442, 800, 766, 814, "#8F5F31", 3)
for x in (456, 738): r(x, 812, x + 12, 868, "#7A5128")
d.ellipse([v*K for v in (560, 770, 606, 786)], fill="#F6F3EC"); r(640, 778, 700, 788, "#2F4B66", 2)
img = img.resize((W, H), Image.LANCZOS)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Resources", "DemoPhotos", "demo-scan.jpg")
img.save(out, quality=88)
