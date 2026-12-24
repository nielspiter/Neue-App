import math, random, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
OUT = sys.argv[1]
FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FR = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
W, H = 630, 880

def grad(size, c1, c2, vertical=True):
    w, h = size
    img = Image.new("RGB", size)
    d = ImageDraw.Draw(img)
    n = h if vertical else w
    for i in range(n):
        t = i / max(n - 1, 1)
        c = tuple(int(c1[k] + (c2[k] - c1[k]) * t) for k in range(3))
        if vertical: d.line([(0, i), (w, i)], fill=c)
        else: d.line([(i, 0), (i, h)], fill=c)
    return img

def art(kind, size, pal, seed):
    rnd = random.Random(seed)
    w, h = size
    img = grad(size, pal[0], pal[1])
    d = ImageDraw.Draw(img, "RGBA")
    # Berge / Hügel
    for layer in range(3):
        pts = [(0, h)]
        base = h * (0.55 + layer * 0.12)
        for x in range(0, w + 40, 40):
            pts.append((x, base - rnd.random() * h * 0.18))
        pts.append((w, h))
        col = tuple(int(pal[2][k] * (0.5 + layer * 0.2)) for k in range(3)) + (230,)
        d.polygon(pts, fill=col)
    # Sonne / Mond
    cx, cy, r = w * 0.7, h * 0.3, h * 0.14
    for i in range(6, 0, -1):
        d.ellipse([cx - r * i / 3, cy - r * i / 3, cx + r * i / 3, cy + r * i / 3], fill=pal[3] + (int(18 * (7 - i)),))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=pal[3] + (255,))
    # Sterne
    for _ in range(25):
        x, y = rnd.random() * w, rnd.random() * h * 0.5
        s = rnd.random() * 2.5 + 0.5
        d.ellipse([x - s, y - s, x + s, y + s], fill=(255, 255, 255, 200))
    # Figur (abstrakt): Kristall, Flamme, Ball, Wesen
    fx, fy = w * 0.38, h * 0.62
    if kind == "flame":
        for i in range(5):
            rr = 70 - i * 12
            d.polygon([(fx, fy - rr * 2.2), (fx + rr, fy), (fx, fy + rr * 0.6), (fx - rr, fy)],
                      fill=[(255, 90, 30, 230), (255, 140, 40, 230), (255, 190, 60, 230), (255, 230, 120, 230), (255, 250, 220, 230)][i])
    elif kind == "crystal":
        for i, (dx, s) in enumerate([(-50, 0.8), (0, 1.2), (50, 0.9)]):
            x = fx + dx
            d.polygon([(x, fy - 120 * s), (x + 30 * s, fy - 40 * s), (x, fy + 30), (x - 30 * s, fy - 40 * s)],
                      fill=(150 + i * 30, 220, 255, 220), outline=(255, 255, 255, 255))
    elif kind == "ball":
        d.ellipse([fx - 60, fy - 120, fx + 60, fy], fill=(250, 250, 250, 240), outline=(40, 40, 40, 255), width=4)
        d.arc([fx - 90, fy - 150, fx + 90, fy + 30], 200, 340, fill=(40, 40, 40, 255), width=4)
        d.line([(fx - 20, fy - 90), (fx + 25, fy - 40)], fill=(40, 40, 40, 255), width=4)
        d.line([(fx + 20, fy - 95), (fx - 15, fy - 30)], fill=(40, 40, 40, 255), width=4)
    elif kind == "dragon":
        body = [(fx - 110, fy), (fx - 40, fy - 70), (fx + 20, fy - 60), (fx + 60, fy - 120), (fx + 90, fy - 100),
                (fx + 50, fy - 40), (fx + 100, fy + 10), (fx - 20, fy - 10)]
        d.polygon(body, fill=pal[4] + (240,))
        d.polygon([(fx - 30, fy - 60), (fx - 120, fy - 180), (fx + 10, fy - 90)], fill=pal[4] + (200,))
        d.polygon([(fx + 10, fy - 70), (fx + 20, fy - 200), (fx + 50, fy - 80)], fill=pal[4] + (200,))
        d.ellipse([fx + 70, fy - 112, fx + 80, fy - 102], fill=(255, 255, 200, 255))
    elif kind == "mouse":
        d.ellipse([fx - 55, fy - 90, fx + 55, fy + 10], fill=pal[4] + (245,))
        d.ellipse([fx - 70, fy - 150, fx - 20, fy - 80], fill=pal[4] + (245,))
        d.ellipse([fx + 20, fy - 150, fx + 70, fy - 80], fill=pal[4] + (245,))
        d.ellipse([fx - 25, fy - 60, fx - 12, fy - 47], fill=(30, 30, 30, 255))
        d.ellipse([fx + 12, fy - 60, fx + 25, fy - 47], fill=(30, 30, 30, 255))
        d.arc([fx + 30, fy - 60, fx + 130, fy + 20], 270, 80, fill=pal[4] + (245,), width=8)
    elif kind == "golem":
        for (x0, y0, x1, y1) in [(-50, -130, 50, -60), (-70, -60, 70, 20), (-110, -60, -70, 0), (70, -60, 110, 0)]:
            d.rectangle([fx + x0, fy + y0, fx + x1, fy + y1], fill=pal[4] + (240,), outline=(255, 255, 255, 120), width=3)
        d.rectangle([fx - 25, fy - 105, fx - 10, fy - 92], fill=(120, 240, 255, 255))
        d.rectangle([fx + 10, fy - 105, fx + 25, fy - 92], fill=(120, 240, 255, 255))
    elif kind == "star":
        pts = []
        for i in range(10):
            a = math.pi / 2 + i * math.pi / 5
            rr = 95 if i % 2 == 0 else 40
            pts.append((fx + rr * math.cos(a), fy - 70 - rr * math.sin(a)))
        d.polygon(pts, fill=(255, 235, 150, 240), outline=(255, 255, 255, 255))
    elif kind == "keeper":
        d.ellipse([fx - 22, fy - 160, fx + 22, fy - 116], fill=(240, 200, 170, 255))
        d.polygon([(fx - 50, fy - 110), (fx + 50, fy - 110), (fx + 40, fy - 20), (fx - 40, fy - 20)], fill=pal[4] + (245,))
        d.line([(fx - 50, fy - 105), (fx - 110, fy - 170)], fill=pal[4] + (245,), width=18)
        d.line([(fx + 50, fy - 105), (fx + 110, fy - 170)], fill=pal[4] + (245,), width=18)
        d.ellipse([fx - 126, fy - 190, fx - 96, fy - 160], fill=(255, 255, 255, 255))
        d.ellipse([fx + 96, fy - 190, fx + 126, fy - 160], fill=(255, 255, 255, 255))
    return img

def card(name, number, setname, kind, pal, seed, holo=False, sports=False):
    img = grad((W, H), pal[5], pal[6])
    d = ImageDraw.Draw(img, "RGBA")
    # Innenrahmen
    d.rounded_rectangle([22, 22, W - 22, H - 22], radius=26, fill=(250, 246, 236), outline=pal[6], width=4)
    # Namensleiste
    d.rounded_rectangle([40, 40, W - 40, 110], radius=18, fill=pal[5])
    f = ImageFont.truetype(FB, 36 if len(name) < 18 else 30)
    d.text((62, 75), name, font=f, fill=(255, 255, 255), anchor="lm")
    # Symbol rechts
    d.ellipse([W - 100, 52, W - 54, 98], fill=pal[3], outline=(255, 255, 255), width=3)
    # Bildfenster
    a = art(kind, (W - 100, 420), pal, seed)
    if holo:
        h = Image.new("RGBA", a.size)
        hd = ImageDraw.Draw(h)
        for i in range(-a.size[1], a.size[0], 26):
            hd.line([(i, a.size[1]), (i + a.size[1], 0)], fill=(255, 255, 255, 38), width=10)
        a = Image.alpha_composite(a.convert("RGBA"), h).convert("RGB")
    img.paste(a, (50, 126))
    d.rectangle([50, 126, W - 50, 546], outline=pal[6], width=5)
    # Textfeld
    d.rounded_rectangle([50, 566, W - 50, 790], radius=14, fill=(255, 255, 255), outline=(220, 214, 200), width=2)
    fr = ImageFont.truetype(FR, 20)
    rnd = random.Random(seed + 7)
    y = 592
    for i in range(5):
        lw = rnd.randint(330, 500) if i < 4 else rnd.randint(200, 320)
        d.rounded_rectangle([74, y, 74 + lw, y + 12], radius=6, fill=(206, 200, 188))
        y += 36
    fs = ImageFont.truetype(FB, 20)
    d.text((W - 60, 778), "★" if holo else "●", font=ImageFont.truetype(FR, 24), fill=pal[5], anchor="rb")
    d.text((60, 820), f"{setname} · {number}", font=fs, fill=(90, 84, 74), anchor="lm")
    if sports:
        d.text((W - 60, 820), "ROOKIE" if "Rookie" in name else "", font=fs, fill=pal[5], anchor="rm")
    return img

CARDS = [
    ("sample-1", "Funkendrache", "112/180", "Glutküste", "dragon", [(255, 160, 80), (120, 40, 60), (90, 40, 50), (255, 220, 120), (200, 50, 40), (200, 70, 40), (120, 30, 30)], True, False),
    ("sample-2", "Sternenhüterin", "114/180", "Glutküste", "star", [(40, 40, 110), (120, 60, 160), (40, 30, 90), (250, 240, 200), (200, 200, 255), (70, 60, 160), (30, 20, 80)], False, False),
    ("sample-3", "Torjäger 1996, Rookie", "45", "Saison 96/97", "ball", [(120, 200, 120), (40, 120, 60), (30, 90, 40), (255, 255, 220), (255, 255, 255), (30, 110, 70), (20, 60, 40)], False, True),
    ("sample-4", "Wiesenmaus", "117/180", "Glutküste", "mouse", [(210, 240, 230), (120, 190, 200), (70, 130, 110), (255, 255, 235), (150, 160, 185), (60, 150, 140), (25, 90, 85)], False, False),
    ("sample-5", "Kristallgolem", "113/180", "Glutküste", "golem", [(160, 220, 255), (60, 90, 150), (60, 70, 110), (220, 240, 255), (110, 120, 150), (70, 110, 170), (30, 50, 90)], False, False),
    ("sample-6", "Weißer Himmelsdrache", "116/180", "Glutküste", "dragon", [(200, 230, 255), (90, 140, 220), (70, 100, 160), (255, 255, 255), (235, 240, 255), (60, 110, 200), (30, 60, 130)], True, False),
    ("sample-7", "Feuerstoß", "110/180", "Glutküste", "flame", [(80, 30, 40), (180, 60, 40), (60, 20, 20), (255, 200, 100), (255, 120, 40), (150, 40, 30), (80, 20, 20)], False, False),
    ("sample-8", "Flämmchen", "109/180", "Glutküste", "flame", [(255, 220, 170), (255, 150, 90), (180, 90, 60), (255, 250, 210), (255, 110, 50), (240, 120, 60), (170, 70, 40)], False, False),
    ("sample-9", "Torwart-Legende", "12", "Saison 98/99", "keeper", [(140, 200, 240), (60, 140, 90), (40, 100, 60), (255, 255, 230), (230, 180, 40), (40, 90, 160), (20, 50, 100)], False, True),
]
for fn, name, num, setn, kind, pal, holo, sports in CARDS:
    pal = [tuple(c) for c in pal]
    im = card(name, num, setn, kind, pal, hash(fn) % 1000, holo, sports)
    im.resize((315, 440), Image.LANCZOS).save(f"{OUT}/{fn}.jpg", quality=82)
    if fn == "sample-1":
        big = im
# demo-scan: Foto der Karte auf einem Holztisch, leicht gedreht, mit Schatten
bg = grad((1200, 1600), (120, 86, 60), (80, 56, 38))
bd = ImageDraw.Draw(bg)
rnd = random.Random(3)
for i in range(0, 1600, 9):
    bd.line([(0, i + rnd.randint(-3, 3)), (1200, i + rnd.randint(-3, 3))], fill=(100 + rnd.randint(-12, 12), 70 + rnd.randint(-10, 10), 48), width=2)
c = big.resize((760, 1062), Image.LANCZOS).convert("RGBA")
mask = Image.new("L", c.size, 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, c.size[0], c.size[1]], radius=34, fill=255)
c.putalpha(mask)
c = c.rotate(-4, expand=True, resample=Image.BICUBIC)
shadow = Image.new("RGBA", c.size, (0, 0, 0, 0))
shadow.putalpha(c.split()[3].point(lambda v: int(v * 0.55)))
shadow = shadow.filter(ImageFilter.GaussianBlur(22))
bg = bg.convert("RGBA")
bg.alpha_composite(shadow, (230, 300))
bg.alpha_composite(c, (205, 255))
# leichter Lichtschein
glow = Image.new("RGBA", bg.size, (0, 0, 0, 0))
ImageDraw.Draw(glow).ellipse([200, 100, 1100, 900], fill=(255, 245, 220, 40))
bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(120)))
bg.convert("RGB").resize((900, 1200), Image.LANCZOS).save(f"{OUT}/demo-scan.jpg", quality=84)
