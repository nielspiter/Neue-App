"""Zeichnet die 12 Bilder des Startpakets im Stil von kueche.py und schreibt die Lage jedes gezeichneten Worts.
Aufruf: python3 marke/demo/startbilder.py Resources/Startbilder
Ergebnis: start-<szene>.jpg (960 x 720) und Startlagen.json (Wort-Kennung -> [x, y], Anteile 0..1)."""
import json, math, os, sys
from PIL import Image, ImageDraw, ImageFilter

S = 2
W, H = 960 * S, 720 * S
INK, STAHL, HELL, HOLZ = '#2B2E35', '#B8BEC6', '#DDE1E6', '#CE965C'
BLAU, BLAUD, TERRA, TERRAD = '#2E6FB0', '#245A90', '#C86B45', '#A9532F'
GRUEN, GELB, HAUT, WEISS = '#4C8C62', '#E3B04B', '#E9B998', '#FFFFFF'
lagen = {}


class Bild:
    def __init__(self, wand='#EEF0F2', boden=None, ab=0.68):
        self.im = Image.new('RGB', (W, H), wand)
        self.d = ImageDraw.Draw(self.im)
        if boden:
            self.d.rectangle([0, H * ab, W, H], fill=boden)

    def p(self, x, y):
        return (x * W, y * H)

    def box(self, x0, y0, x1, y1, r=0.01, **k):
        self.d.rounded_rectangle([x0 * W, y0 * H, x1 * W, y1 * H], radius=int(r * W), **k)

    def oval(self, x0, y0, x1, y1, **k):
        self.d.ellipse([x0 * W, y0 * H, x1 * W, y1 * H], **k)

    def rund(self, x, y, r, **k):
        self.d.ellipse([(x - r) * W, y * H - r * W, (x + r) * W, y * H + r * W], **k)

    def linie(self, pts, farbe, breite):
        self.d.line([self.p(*q) for q in pts], fill=farbe, width=int(breite * W), joint='curve')

    def poly(self, pts, farbe):
        self.d.polygon([self.p(*q) for q in pts], fill=farbe)

    def schatten(self, x0, y0, x1, y1, farbe='#9C8C74'):
        m = Image.new('L', (W, H), 0)
        ImageDraw.Draw(m).ellipse([x0 * W, y0 * H, x1 * W, y1 * H], fill=95)
        self.im.paste(farbe, mask=m.filter(ImageFilter.GaussianBlur(10 * S)))
        self.d = ImageDraw.Draw(self.im)

    def zeilen(self, x0, x1, y, n, farbe='#C3C8CF', dy=0.035, b=0.006):
        for i in range(n):
            self.linie([(x0, y + i * dy), (x1 - (0.03 if i % 2 else 0), y + i * dy)], farbe, b)


def holztisch(b, ab):
    b.d.rectangle([0, ab * H, W, H], fill='#E7D3B5')
    for k in range(6):
        y = ab + 0.05 + k * 0.05
        b.linie([(0, y), (1, y + 0.006)], '#DFC8A6', 0.002)


def ort(**k):
    for wort, xy in k.items():
        lagen[wort.replace('__', '.')] = [round(xy[0], 3), round(xy[1], 3)]


def cafe():
    b = Bild(); holztisch(b, 0.42)
    b.box(0.60, 0.05, 0.93, 0.32, 0.01, fill='#FFFFFF'); b.box(0.615, 0.07, 0.915, 0.30, 0.006, fill='#C9DFF0')
    b.linie([(0.765, 0.07), (0.765, 0.30)], '#FFFFFF', 0.01)
    b.schatten(0.10, 0.60, 0.44, 0.76)
    b.oval(0.09, 0.56, 0.43, 0.74, fill='#FFFFFF'); b.oval(0.13, 0.585, 0.39, 0.71, fill='#E9ECF0')
    b.oval(0.33, 0.45, 0.42, 0.60, outline=BLAU, width=int(0.016 * W))
    b.box(0.15, 0.40, 0.35, 0.66, 0.04, fill=BLAU); b.oval(0.15, 0.365, 0.35, 0.445, fill=BLAUD); b.oval(0.165, 0.378, 0.335, 0.432, fill='#6B4A2E')
    b.schatten(0.50, 0.56, 0.68, 0.66)
    b.box(0.51, 0.45, 0.67, 0.63, 0.025, fill='#F7F8FA'); b.oval(0.51, 0.42, 0.67, 0.49, fill='#D5DAE0')
    for x, y in ((0.545, 0.415), (0.59, 0.40), (0.60, 0.435)):
        b.box(x, y, x + 0.04, y + 0.05, 0.004, fill='#FFFFFF', outline='#D5DAE0', width=2 * S)
    b.schatten(0.48, 0.80, 0.80, 0.92); b.oval(0.46, 0.74, 0.80, 0.92, fill='#FFFFFF')
    b.d.arc([0.52 * W, 0.70 * H, 0.74 * W, 0.97 * H], 195, 345, fill='#C98A3E', width=int(0.055 * W))
    for a in (215, 240, 270, 300, 325):
        x, y = 0.63 + 0.083 * math.cos(math.radians(a)), 0.835 + 0.10 * math.sin(math.radians(a))
        b.linie([(x - 0.012, y - 0.02), (x + 0.012, y + 0.02)], '#A86C28', 0.005)
    b.poly([(0.80, 0.50), (0.94, 0.52), (0.915, 0.76), (0.775, 0.74)], '#FFFFFF')
    for i in range(4):
        b.linie([(0.812 - i * 0.004, 0.555 + i * 0.04), (0.90 - i * 0.004, 0.565 + i * 0.04)], '#C3C8CF', 0.005)
    ort(cafe__tasse=(0.17, 0.55), cafe__kaffee=(0.26, 0.405), cafe__zucker=(0.60, 0.45), cafe__croissant=(0.63, 0.76),
        cafe__rechnung=(0.86, 0.66), cafe__tisch=(0.12, 0.90))
    return b


def bahnhof():
    b = Bild('#E3EAF0', '#C9CED5', 0.74)
    b.d.rectangle([0, 0.80 * H, W, H], fill='#D9C7A8')
    b.d.rectangle([0, 0.785 * H, W, 0.81 * H], fill='#F2D16B')
    b.box(0.0, 0.26, 0.60, 0.70, 0.05, fill=TERRA); b.d.rectangle([0, 0.26 * H, 0.45 * W, 0.70 * H], fill=TERRA)
    b.d.rectangle([0, 0.56 * H, 0.585 * W, 0.60 * H], fill='#F4E7D9')
    for x in (0.03, 0.17, 0.31):
        b.box(x, 0.33, x + 0.11, 0.48, 0.01, fill='#CFE3F2')
    b.box(0.46, 0.33, 0.575, 0.49, 0.02, fill='#CFE3F2')
    for x in (0.08, 0.20, 0.38, 0.50):
        b.rund(x, 0.71, 0.026, fill=INK); b.rund(x, 0.71, 0.011, fill=STAHL)
    b.linie([(0, 0.752), (1, 0.752)], '#7C838D', 0.007)
    b.box(0.67, 0.06, 0.95, 0.20, 0.01, fill=GRUEN); b.poly([(0.88, 0.095), (0.925, 0.13), (0.88, 0.165)], WEISS); b.linie([(0.82, 0.13), (0.89, 0.13)], WEISS, 0.012)
    b.box(0.70, 0.08, 0.75, 0.18, 0.004, fill=WEISS); b.rund(0.74, 0.133, 0.004, fill=GRUEN)
    b.box(0.685, 0.28, 0.705, 0.82, 0.002, fill='#7C838D'); b.box(0.64, 0.27, 0.80, 0.55, 0.008, fill=WEISS); b.box(0.64, 0.27, 0.80, 0.325, 0.008, fill=BLAU)
    b.zeilen(0.66, 0.78, 0.36, 5)
    b.schatten(0.80, 0.90, 0.97, 0.97)
    b.linie([(0.855, 0.62), (0.855, 0.55), (0.915, 0.55), (0.915, 0.62)], INK, 0.009); b.box(0.81, 0.60, 0.955, 0.92, 0.02, fill=BLAU)
    for x in (0.85, 0.883, 0.917):
        b.linie([(x, 0.64), (x, 0.88)], BLAUD, 0.006)
    b.rund(0.84, 0.935, 0.012, fill=INK); b.rund(0.925, 0.935, 0.012, fill=INK)
    b.poly([(0.16, 0.85), (0.40, 0.83), (0.41, 0.93), (0.17, 0.95)], '#FFFFFF'); b.linie([(0.335, 0.845), (0.342, 0.932)], '#C3C8CF', 0.004)
    b.linie([(0.19, 0.88), (0.31, 0.868)], TERRA, 0.008); b.linie([(0.19, 0.915), (0.28, 0.907)], '#C3C8CF', 0.006)
    ort(bahnhof__zug=(0.38, 0.52), bahnhof__fahrkarte=(0.28, 0.90), bahnhof__gleis=(0.62, 0.755), bahnhof__fahrplan=(0.72, 0.44),
        bahnhof__koffer=(0.88, 0.78), bahnhof__ausgang=(0.72, 0.13))
    return b


def supermarkt():
    b = Bild(); holztisch(b, 0.60)
    for y in (0.20,):
        b.d.rectangle([0, y * H, W, (y + 0.025) * H], fill='#C9CED5')
    for i, c in enumerate(('#E3B04B', '#7FA98E', '#DCE1E7', '#C86B45', '#8FB3D4', '#E3B04B')):
        b.box(0.03 + i * 0.09, 0.07, 0.10 + i * 0.09, 0.20, 0.008, fill=c)
    b.schatten(0.02, 0.74, 0.32, 0.84); b.box(0.03, 0.56, 0.31, 0.80, 0.07, fill='#C98A3E'); b.box(0.045, 0.57, 0.295, 0.72, 0.06, fill='#DBA25A')
    for x in (0.10, 0.165, 0.23):
        b.linie([(x, 0.60), (x + 0.025, 0.68)], '#B07433', 0.007)
    b.schatten(0.33, 0.74, 0.50, 0.82); b.box(0.345, 0.38, 0.48, 0.79, 0.006, fill=WEISS); b.poly([(0.345, 0.39), (0.375, 0.30), (0.45, 0.30), (0.48, 0.39)], '#DDE1E6')
    b.d.rectangle([0.345 * W, 0.52 * H, 0.48 * W, 0.66 * H], fill=BLAU); b.oval(0.385, 0.545, 0.44, 0.635, fill=WEISS)
    b.schatten(0.40, 0.90, 0.56, 0.96); b.rund(0.455, 0.88, 0.042, fill='#C8372E'); b.rund(0.495, 0.88, 0.042, fill='#D2453B'); b.linie([(0.475, 0.84), (0.485, 0.78)], '#6B4A2E', 0.007); b.oval(0.485, 0.775, 0.53, 0.81, fill=GRUEN)
    b.schatten(0.10, 0.92, 0.34, 0.97); b.poly([(0.09, 0.93), (0.30, 0.84), (0.33, 0.93)], '#F0CF73'); b.poly([(0.09, 0.93), (0.33, 0.93), (0.33, 0.985), (0.09, 0.985)], '#E3B04B')
    for x, y, r in ((0.15, 0.957, 0.01), (0.22, 0.95, 0.013), (0.29, 0.96, 0.009)):
        b.rund(x, y, r, fill='#C9953A')
    b.schatten(0.52, 0.76, 0.72, 0.84); b.poly([(0.535, 0.42), (0.70, 0.42), (0.715, 0.81), (0.52, 0.81)], '#CDA878'); b.poly([(0.535, 0.42), (0.56, 0.45), (0.60, 0.42), (0.64, 0.45), (0.70, 0.42), (0.70, 0.48), (0.535, 0.48)], '#B78F5C')
    b.box(0.76, 0.52, 0.97, 0.80, 0.012, fill='#4B515B'); b.poly([(0.78, 0.52), (0.80, 0.40), (0.95, 0.40), (0.95, 0.52)], '#6B727D'); b.box(0.815, 0.42, 0.93, 0.48, 0.004, fill='#BFE0C9')
    for i in range(3):
        for j in range(3):
            b.box(0.785 + i * 0.045, 0.56 + j * 0.055, 0.82 + i * 0.045, 0.595 + j * 0.055, 0.003, fill='#DDE1E6')
    b.box(0.775, 0.74, 0.955, 0.78, 0.004, fill='#343942')
    ort(supermarkt__brot=(0.17, 0.72), supermarkt__milch=(0.41, 0.45), supermarkt__apfel=(0.475, 0.89), supermarkt__kasse=(0.87, 0.45),
        supermarkt__tuete=(0.62, 0.66), supermarkt__kaese=(0.21, 0.93))
    return b


def arzt():
    b = Bild('#EAF0F2', '#D5DDE2', 0.86)
    b.box(0.15, 0.60, 0.47, 1.05, 0.09, fill=WEISS); b.poly([(0.27, 0.60), (0.35, 0.60), (0.31, 0.76)], '#8FB3D4')
    b.box(0.275, 0.50, 0.345, 0.63, 0.02, fill='#DCA983'); b.oval(0.22, 0.20, 0.40, 0.56, fill=HAUT)
    b.d.pieslice([0.21 * W, 0.15 * H, 0.41 * W, 0.47 * H], 180, 360, fill='#5A4032'); b.box(0.21, 0.29, 0.235, 0.40, 0.01, fill='#5A4032'); b.box(0.385, 0.29, 0.41, 0.40, 0.01, fill='#5A4032')
    b.rund(0.275, 0.385, 0.007, fill=INK); b.rund(0.345, 0.385, 0.007, fill=INK); b.d.arc([0.28 * W, 0.40 * H, 0.34 * W, 0.48 * H], 20, 160, fill='#A9532F', width=int(0.006 * W))
    b.d.arc([0.23 * W, 0.50 * H, 0.39 * W, 0.86 * H], 0, 180, fill=INK, width=int(0.009 * W)); b.linie([(0.31, 0.855), (0.31, 0.90)], INK, 0.009); b.rund(0.31, 0.92, 0.02, fill=STAHL)
    b.linie([(0.234, 0.68), (0.25, 0.60)], INK, 0.009); b.linie([(0.386, 0.68), (0.37, 0.60)], INK, 0.009)
    b.box(0.56, 0.08, 0.76, 0.38, 0.012, fill=WEISS); b.box(0.56, 0.08, 0.76, 0.15, 0.012, fill='#C8372E')
    for i in range(4):
        for j in range(3):
            b.box(0.578 + i * 0.044, 0.19 + j * 0.06, 0.61 + i * 0.044, 0.225 + j * 0.06, 0.003, fill='#C8372E' if (i, j) == (2, 1) else '#E1E5EA')
    b.box(0.80, 0.42, 0.825, 0.76, 0.012, fill=WEISS, outline=STAHL, width=3 * S); b.linie([(0.8125, 0.52), (0.8125, 0.77)], '#D92B20', 0.009); b.rund(0.8125, 0.785, 0.021, fill='#D92B20')
    for i in range(5):
        b.linie([(0.835, 0.47 + i * 0.05), (0.855, 0.47 + i * 0.05)], STAHL, 0.004)
    b.poly([(0.54, 0.55), (0.72, 0.52), (0.75, 0.86), (0.57, 0.89)], '#FFFFFF')
    b.linie([(0.565, 0.61), (0.625, 0.60)], GRUEN, 0.013); b.linie([(0.594, 0.575), (0.60, 0.635)], GRUEN, 0.013)
    for i in range(4):
        b.linie([(0.575 + i * 0.004, 0.69 + i * 0.045), (0.71 + i * 0.004, 0.668 + i * 0.045)], '#C3C8CF', 0.006)
    ort(arzt__arzt=(0.42, 0.72), arzt__kopf=(0.31, 0.25), arzt__fieber=(0.812, 0.70), arzt__termin=(0.70, 0.24), arzt__rezept=(0.67, 0.80))
    return b


def hotel():
    b = Bild('#EFEBE4', '#D8C3A3', 0.76)
    b.box(0.05, 0.08, 0.24, 0.42, 0.006, fill=WEISS); b.box(0.065, 0.10, 0.225, 0.40, 0.003, fill='#BFD9EC'); b.linie([(0.145, 0.10), (0.145, 0.40)], WEISS, 0.009)
    b.box(0.02, 0.05, 0.075, 0.50, 0.01, fill=TERRA); b.box(0.215, 0.05, 0.27, 0.50, 0.01, fill=TERRA)
    b.box(0.06, 0.48, 0.12, 0.90, 0.01, fill='#9A6B3E'); b.box(0.06, 0.66, 0.60, 0.86, 0.012, fill='#B9824C'); b.box(0.10, 0.58, 0.59, 0.76, 0.03, fill=WEISS)
    b.box(0.11, 0.51, 0.25, 0.63, 0.03, fill='#F7F8FA', outline='#DDE1E6', width=3 * S); b.box(0.27, 0.575, 0.60, 0.79, 0.025, fill=BLAU); b.box(0.27, 0.575, 0.315, 0.79, 0.01, fill='#CFE3F2')
    b.box(0.57, 0.80, 0.60, 0.90, 0.004, fill='#9A6B3E')
    b.box(0.68, 0.10, 0.96, 0.78, 0.008, fill='#8E96A1'); b.box(0.705, 0.15, 0.815, 0.78, 0.002, fill='#D5DAE0'); b.box(0.825, 0.15, 0.935, 0.78, 0.002, fill='#D5DAE0')
    b.poly([(0.795, 0.13), (0.82, 0.105), (0.845, 0.13)], '#F2D16B')
    b.linie([(0.36, 0.16), (0.60, 0.16)], '#7C838D', 0.009); b.box(0.50, 0.16, 0.59, 0.44, 0.004, fill='#F2C9A0'); b.linie([(0.50, 0.39), (0.59, 0.39)], WEISS, 0.012)
    b.rund(0.40, 0.18, 0.008, fill=INK); b.d.ellipse([0.375 * W, 0.19 * H, 0.425 * W, 0.255 * H], outline='#C9953A', width=int(0.010 * W)); b.linie([(0.40, 0.255), (0.40, 0.40)], '#C9953A', 0.011); b.linie([(0.40, 0.35), (0.43, 0.35)], '#C9953A', 0.010); b.linie([(0.40, 0.39), (0.43, 0.39)], '#C9953A', 0.010)
    b.schatten(0.66, 0.91, 0.98, 0.97); b.box(0.66, 0.89, 0.97, 0.93, 0.012, fill='#9A6B3E'); b.box(0.70, 0.79, 0.77, 0.89, 0.012, fill=WEISS); b.oval(0.70, 0.775, 0.77, 0.805, fill='#6B4A2E'); b.oval(0.80, 0.84, 0.92, 0.90, fill='#F7F8FA'); b.oval(0.83, 0.80, 0.90, 0.88, fill='#DBA25A')
    ort(hotel__zimmer=(0.145, 0.25), hotel__schluessel=(0.40, 0.32), hotel__bett=(0.45, 0.68), hotel__fruehstueck=(0.80, 0.90), hotel__handtuch=(0.545, 0.27), hotel__aufzug=(0.82, 0.45))
    return b


def restaurant():
    b = Bild(); holztisch(b, 0.20)
    b.box(0.22, 0.34, 0.78, 0.98, 0.012, fill='#F7F3EB')
    b.schatten(0.33, 0.46, 0.67, 0.92); b.rund(0.5, 0.68, 0.17, fill=WEISS); b.rund(0.5, 0.68, 0.125, fill='#E9ECF0'); b.rund(0.5, 0.68, 0.118, fill='#F7F8FA')
    b.oval(0.44, 0.62, 0.56, 0.74, fill='#D98C4A'); b.oval(0.47, 0.60, 0.52, 0.65, fill=GRUEN); b.oval(0.50, 0.70, 0.55, 0.75, fill='#C8372E')
    for x in (0.262, 0.275, 0.288):
        b.linie([(x, 0.47), (x, 0.57)], '#8E96A1', 0.006)
    b.linie([(0.262, 0.575), (0.288, 0.575)], '#8E96A1', 0.010); b.linie([(0.275, 0.575), (0.275, 0.88)], '#8E96A1', 0.011)
    b.poly([(0.715, 0.46), (0.74, 0.50), (0.74, 0.68), (0.715, 0.68)], '#A9B0B9'); b.box(0.713, 0.67, 0.735, 0.89, 0.008, fill=INK)
    b.schatten(0.83, 0.52, 0.97, 0.60); b.poly([(0.83, 0.26), (0.965, 0.26), (0.95, 0.57), (0.845, 0.57)], '#E4EEF5'); b.poly([(0.836, 0.36), (0.96, 0.36), (0.95, 0.57), (0.845, 0.57)], '#A9CFE8'); b.oval(0.836, 0.34, 0.96, 0.38, fill='#C4E0F1'); b.oval(0.83, 0.24, 0.965, 0.28, outline='#B8C8D4', width=3 * S)
    b.schatten(0.61, 0.33, 0.75, 0.39); b.oval(0.62, 0.32, 0.74, 0.37, fill='#D5DCE3'); b.linie([(0.68, 0.20), (0.68, 0.34)], '#C3CCD5', 0.009); b.oval(0.62, 0.02, 0.74, 0.24, fill='#E4EAF0'); b.d.pieslice([0.62 * W, 0.02 * H, 0.74 * W, 0.24 * H], 0, 180, fill='#8E2436'); b.oval(0.62, 0.115, 0.74, 0.145, fill='#A63347')
    b.poly([(0.03, 0.10), (0.205, 0.06), (0.225, 0.52), (0.05, 0.57)], '#A9532F'); b.poly([(0.045, 0.125), (0.193, 0.09), (0.21, 0.50), (0.062, 0.54)], '#FFFDF8')
    b.linie([(0.08, 0.17), (0.16, 0.152)], TERRA, 0.010)
    for i in range(6):
        b.linie([(0.066 + i * 0.002, 0.24 + i * 0.043), (0.145 + i * 0.002, 0.222 + i * 0.043)], '#C3C8CF', 0.005); b.linie([(0.172 + i * 0.002, 0.216 + i * 0.043), (0.187 + i * 0.002, 0.213 + i * 0.043)], '#9AA1AB', 0.005)
    ort(restaurant__speisekarte=(0.13, 0.42), restaurant__wasser=(0.895, 0.47), restaurant__glas=(0.935, 0.29), restaurant__teller=(0.40, 0.79), restaurant__messer=(0.725, 0.76), restaurant__wein=(0.68, 0.18))
    return b


def apotheke():
    b = Bild('#E8EEF0'); holztisch(b, 0.62)
    b.box(0.03, 0.05, 0.50, 0.56, 0.01, fill=WEISS); b.box(0.03, 0.05, 0.50, 0.14, 0.01, fill=GRUEN); b.box(0.06, 0.19, 0.23, 0.50, 0.004, fill='#CFE3F2'); b.box(0.27, 0.19, 0.41, 0.56, 0.004, fill='#B7D5C2'); b.rund(0.39, 0.38, 0.006, fill=INK)
    b.linie([(0.50, 0.25), (0.56, 0.25)], '#7C838D', 0.008); b.box(0.585, 0.12, 0.635, 0.40, 0.004, fill=GRUEN); b.box(0.54, 0.205, 0.68, 0.30, 0.004, fill=GRUEN); b.box(0.60, 0.15, 0.62, 0.37, 0.002, fill='#8FD3A9'); b.box(0.56, 0.235, 0.66, 0.27, 0.002, fill='#8FD3A9')
    b.schatten(0.05, 0.84, 0.36, 0.93); b.box(0.06, 0.70, 0.35, 0.90, 0.014, fill='#C3CAD2')
    for i in range(4):
        for j in range(2):
            b.oval(0.08 + i * 0.066, 0.725 + j * 0.085, 0.128 + i * 0.066, 0.79 + j * 0.085, fill='#F7F8FA', outline='#9AA1AB', width=2 * S)
    b.schatten(0.40, 0.88, 0.68, 0.96); b.box(0.41, 0.80, 0.68, 0.91, 0.04, fill='#E8B48E'); b.box(0.495, 0.80, 0.595, 0.91, 0.002, fill='#F5D9C2')
    for i in range(3):
        for j in range(2):
            b.rund(0.52 + i * 0.025, 0.835 + j * 0.04, 0.0035, fill='#C98F68')
    b.schatten(0.75, 0.82, 0.95, 0.90); b.poly([(0.77, 0.36), (0.93, 0.36), (0.915, 0.80), (0.785, 0.80)], '#F2C14E'); b.box(0.785, 0.79, 0.915, 0.87, 0.006, fill=WEISS)
    b.rund(0.85, 0.54, 0.030, fill=WEISS)
    for a in range(0, 360, 45):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); b.linie([(0.85 + 0.038 * c, 0.54 + 0.038 * s * W / H), (0.85 + 0.052 * c, 0.54 + 0.052 * s * W / H)], WEISS, 0.007)
    ort(apotheke__apotheke=(0.15, 0.10), apotheke__tablette=(0.17, 0.84), apotheke__pflaster=(0.63, 0.86), apotheke__sonnencreme=(0.85, 0.68))
    return b


def strasse():
    b = Bild('#DCE8F1', '#B9C6A8', 0.56)
    for x, w, h, c in ((0.0, 0.17, 0.42, '#E9D7BD'), (0.18, 0.15, 0.32, '#D9A78A'), (0.62, 0.15, 0.36, '#EFE3CF'), (0.78, 0.22, 0.46, '#CBB7A0')):
        b.d.rectangle([x * W, (0.56 - h) * H, (x + w) * W, 0.56 * H], fill=c)
        for i in range(int(w / 0.055)):
            for j in range(int(h / 0.12)):
                b.box(x + 0.02 + i * 0.05, 0.56 - h + 0.04 + j * 0.11, x + 0.045 + i * 0.05, 0.56 - h + 0.10 + j * 0.11, 0.002, fill='#A9C4D8')
    b.poly([(0.42, 0.50), (0.56, 0.50), (0.92, 1.0), (0.10, 1.0)], '#8A919B')
    for y0, y1, w in ((0.55, 0.61, 0.005), (0.67, 0.76, 0.010), (0.84, 0.96, 0.015)):
        b.poly([(0.492 - w, y0), (0.492 + w, y0), (0.494 + w * 1.5, y1), (0.494 - w * 1.5, y1)], WEISS)
    b.box(0.445, 0.10, 0.455, 0.50, 0.001, fill='#7C838D'); 
    b.box(0.225, 0.30, 0.24, 0.90, 0.002, fill='#5A626D'); b.box(0.19, 0.12, 0.275, 0.44, 0.02, fill=INK)
    for y, c in ((0.18, '#D92B20'), (0.28, '#7A6A35'), (0.38, '#35593F')):
        b.rund(0.2325, y, 0.026, fill=c)
    b.box(0.36, 0.07, 0.54, 0.17, 0.006, fill=BLAU); b.linie([(0.40, 0.12), (0.51, 0.12)], WEISS, 0.011); b.poly([(0.375, 0.12), (0.41, 0.085), (0.41, 0.155)], WEISS)
    b.box(0.36, 0.19, 0.54, 0.29, 0.006, fill=BLAU); b.linie([(0.39, 0.24), (0.50, 0.24)], WEISS, 0.011); b.poly([(0.525, 0.24), (0.49, 0.205), (0.49, 0.275)], WEISS)
    b.box(0.835, 0.36, 0.85, 0.92, 0.002, fill='#5A626D'); b.rund(0.8425, 0.33, 0.055, fill='#F2C14E'); b.box(0.815, 0.29, 0.87, 0.355, 0.006, fill=GRUEN); b.box(0.822, 0.30, 0.863, 0.325, 0.002, fill='#DDEBE1'); b.rund(0.828, 0.365, 0.006, fill=INK); b.rund(0.857, 0.365, 0.006, fill=INK)
    b.box(0.80, 0.55, 0.885, 0.70, 0.004, fill=WEISS); b.zeilen(0.812, 0.878, 0.585, 3, dy=0.033, b=0.004)
    ort(strasse__strasse=(0.34, 0.88), strasse__links=(0.38, 0.12), strasse__rechts=(0.525, 0.24), strasse__ampel=(0.2325, 0.40), strasse__haltestelle=(0.8425, 0.34))
    return b


def kueche():
    b = Bild('#EEF0F2', '#E3D6C3', 0.90)
    b.box(0.03, 0.12, 0.27, 0.92, 0.014, fill='#D5DAE0'); b.linie([(0.03, 0.42), (0.27, 0.42)], '#A9B0B9', 0.005); b.box(0.235, 0.24, 0.247, 0.38, 0.003, fill='#7C838D'); b.box(0.235, 0.47, 0.247, 0.68, 0.003, fill='#7C838D')
    b.box(0.29, 0.52, 0.98, 0.56, 0.004, fill='#C9AE86'); b.box(0.30, 0.56, 0.57, 0.92, 0.006, fill='#F7F8FA'); b.box(0.33, 0.67, 0.54, 0.87, 0.008, fill='#4B515B'); b.box(0.35, 0.70, 0.52, 0.84, 0.006, fill='#343942')
    for x in (0.35, 0.405, 0.46, 0.515):
        b.rund(x, 0.61, 0.012, fill=INK)
    b.d.rectangle([0.33 * W, 0.505 * H, 0.54 * W, 0.522 * H], fill=INK)
    b.box(0.355, 0.34, 0.515, 0.51, 0.018, fill=TERRA); b.box(0.345, 0.325, 0.525, 0.355, 0.008, fill=TERRAD); b.box(0.42, 0.295, 0.45, 0.33, 0.006, fill=INK); b.box(0.325, 0.38, 0.36, 0.41, 0.008, fill=TERRAD); b.box(0.51, 0.38, 0.545, 0.41, 0.008, fill=TERRAD)
    b.box(0.58, 0.56, 0.975, 0.92, 0.006, fill='#FAFAFB')
    for x in (0.59, 0.785):
        b.box(x, 0.585, x + 0.18, 0.90, 0.006, outline='#DDE1E6', width=3 * S); b.box(x + 0.065, 0.62, x + 0.115, 0.635, 0.002, fill='#A9B0B9')
    b.box(0.72, 0.505, 0.94, 0.60, 0.012, fill='#B8BEC6'); b.box(0.735, 0.515, 0.925, 0.585, 0.010, fill='#98A0AA')
    b.linie([(0.90, 0.51), (0.90, 0.33), (0.82, 0.33), (0.82, 0.38)], '#8E96A1', 0.015)
    b.linie([(0.56, 0.12), (0.76, 0.12)], STAHL, 0.010)
    b.linie([(0.62, 0.12), (0.62, 0.27)], '#8E96A1', 0.010); b.oval(0.592, 0.25, 0.648, 0.36, fill='#A9B0B9'); b.oval(0.602, 0.265, 0.638, 0.335, fill='#C9CED5')
    b.linie([(0.70, 0.12), (0.70, 0.27)], '#9A6B3E', 0.010); b.box(0.678, 0.26, 0.722, 0.37, 0.010, fill='#B9824C')
    ort(kueche__kuehlschrank=(0.14, 0.62), kueche__herd=(0.435, 0.78), kueche__topf=(0.43, 0.43), kueche__loeffel=(0.62, 0.31), kueche__spuele=(0.80, 0.55))
    return b


def kleidung():
    b = Bild('#EFEDEA', '#D8C3A3', 0.84)
    b.linie([(0.04, 0.10), (0.68, 0.10)], '#7C838D', 0.011)
    for x in (0.14, 0.355, 0.57):
        b.linie([(x, 0.10), (x, 0.17)], INK, 0.006); b.linie([(x - 0.07, 0.215), (x, 0.165), (x + 0.07, 0.215)], '#9A6B3E', 0.010)
    b.poly([(0.07, 0.20), (0.11, 0.18), (0.14, 0.22), (0.17, 0.18), (0.21, 0.20), (0.255, 0.36), (0.215, 0.39), (0.205, 0.34), (0.205, 0.62), (0.075, 0.62), (0.075, 0.34), (0.065, 0.39), (0.025, 0.36)], '#8FB3D4')
    b.linie([(0.14, 0.22), (0.14, 0.62)], '#6E97BC', 0.004)
    for y in (0.29, 0.37, 0.45, 0.53):
        b.rund(0.147, y, 0.004, fill=WEISS)
    b.poly([(0.295, 0.21), (0.415, 0.21), (0.425, 0.70), (0.365, 0.70), (0.355, 0.36), (0.345, 0.70), (0.285, 0.70)], '#3C4A63'); b.box(0.293, 0.205, 0.417, 0.235, 0.002, fill='#2B364A')
    b.poly([(0.50, 0.20), (0.54, 0.18), (0.60, 0.18), (0.64, 0.20), (0.69, 0.50), (0.645, 0.52), (0.635, 0.42), (0.635, 0.64), (0.505, 0.64), (0.505, 0.42), (0.495, 0.52), (0.45, 0.50)], TERRA); b.linie([(0.57, 0.19), (0.57, 0.64)], TERRAD, 0.006); b.box(0.52, 0.50, 0.555, 0.525, 0.002, fill=TERRAD); b.box(0.585, 0.50, 0.62, 0.525, 0.002, fill=TERRAD)
    b.linie([(0.74, 0.07), (0.98, 0.07)], '#7C838D', 0.011)
    for i in range(6):
        b.d.rectangle([(0.75 + i * 0.037) * W, 0.08 * H, (0.787 + i * 0.037) * W, 0.84 * H], fill='#B8443B' if i % 2 else '#C8554B')
    b.schatten(0.10, 0.92, 0.36, 0.97); b.poly([(0.11, 0.80), (0.19, 0.78), (0.235, 0.86), (0.33, 0.89), (0.34, 0.94), (0.11, 0.94)], '#7A4B2C'); b.box(0.105, 0.93, 0.345, 0.955, 0.004, fill=INK)
    for i in range(3):
        b.linie([(0.20 + i * 0.02, 0.815 + i * 0.022), (0.215 + i * 0.02, 0.80 + i * 0.022)], WEISS, 0.005)
    b.linie([(0.635, 0.60), (0.665, 0.67)], INK, 0.003); b.poly([(0.655, 0.66), (0.70, 0.67), (0.695, 0.77), (0.645, 0.76)], WEISS); b.linie([(0.66, 0.735), (0.665, 0.69), (0.674, 0.71), (0.685, 0.692), (0.683, 0.738)], INK, 0.005)
    ort(kleidung__hemd=(0.14, 0.52), kleidung__hose=(0.32, 0.55), kleidung__schuh=(0.27, 0.91), kleidung__jacke=(0.54, 0.40), kleidung__groesse=(0.67, 0.72), kleidung__umkleide=(0.86, 0.45))
    return b


def zeit():
    b = Bild('#EAEEF2'); holztisch(b, 0.80)
    b.rund(0.28, 0.42, 0.20, fill=WEISS); b.rund(0.28, 0.42, 0.20, outline=INK, width=int(0.014 * W))
    for a in range(12):
        c, s = math.cos(a * math.pi / 6), math.sin(a * math.pi / 6); r0 = 0.155 if a % 3 == 0 else 0.168
        b.linie([(0.28 + r0 * c, 0.42 + r0 * s * W / H), (0.28 + 0.178 * c, 0.42 + 0.178 * s * W / H)], INK, 0.008 if a % 3 == 0 else 0.004)
    b.linie([(0.28, 0.42), (0.205, 0.36)], INK, 0.014); b.linie([(0.28, 0.42), (0.36, 0.27)], '#D92B20', 0.009); b.rund(0.28, 0.42, 0.013, fill=INK)
    b.schatten(0.58, 0.80, 0.94, 0.88)
    b.box(0.60, 0.16, 0.92, 0.84, 0.014, fill=WEISS); b.box(0.60, 0.16, 0.92, 0.28, 0.014, fill='#C8372E'); b.d.rectangle([0.60 * W, 0.25 * H, 0.92 * W, 0.28 * H], fill='#C8372E')
    for x in (0.67, 0.76, 0.85):
        b.box(x - 0.006, 0.12, x + 0.006, 0.20, 0.004, fill=INK)
    b.linie([(0.665, 0.44), (0.695, 0.40), (0.695, 0.68)], INK, 0.022); b.oval(0.735, 0.39, 0.855, 0.69, outline=INK, width=int(0.022 * W))
    b.zeilen(0.65, 0.87, 0.76, 1)
    ort(zeit__stunde=(0.215, 0.37), zeit__minute=(0.355, 0.28), zeit__zehn=(0.76, 0.54), zeit__tag=(0.64, 0.22))
    return b


def begruessung():
    b = Bild('#EDF1EE', '#D5DED6', 0.88)
    def mensch(x, hemd, haar, lang):
        if lang:
            b.box(x - 0.085, 0.36, x + 0.085, 0.66, 0.05, fill=haar)
        b.box(x - 0.13, 0.66, x + 0.13, 1.05, 0.08, fill=hemd); b.box(x - 0.03, 0.57, x + 0.03, 0.70, 0.02, fill='#DCA983'); b.oval(x - 0.07, 0.33, x + 0.07, 0.61, fill=HAUT)
        b.d.pieslice([(x - 0.08) * W, 0.28 * H, (x + 0.08) * W, 0.56 * H], 180, 360, fill=haar)
        b.rund(x - 0.026, 0.475, 0.006, fill=INK); b.rund(x + 0.026, 0.475, 0.006, fill=INK); b.d.arc([(x - 0.03) * W, 0.48 * H, (x + 0.03) * W, 0.555 * H], 15, 165, fill='#A9532F', width=int(0.006 * W))
    mensch(0.27, BLAU, '#5A4032', False); mensch(0.73, TERRA, '#3A2A22', True)
    b.linie([(0.39, 0.82), (0.44, 0.62)], BLAU, 0.05); b.rund(0.445, 0.575, 0.030, fill=HAUT)
    for a in (-120, -95, -70, -45):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); b.linie([(0.445, 0.575), (0.445 + 0.052 * c, 0.575 + 0.052 * s * W / H)], HAUT, 0.013)
    b.box(0.08, 0.06, 0.40, 0.23, 0.035, fill=WEISS); b.poly([(0.22, 0.22), (0.29, 0.22), (0.27, 0.29)], WEISS); b.zeilen(0.13, 0.35, 0.12, 2, '#9AA1AB', 0.05, 0.010)
    b.box(0.60, 0.06, 0.92, 0.23, 0.035, fill='#2B2E35'); b.poly([(0.70, 0.22), (0.77, 0.22), (0.735, 0.28)], '#2B2E35'); b.zeilen(0.65, 0.87, 0.12, 2, '#C9CED5', 0.05, 0.010)
    b.box(0.76, 0.76, 0.85, 0.85, 0.008, fill=WEISS); b.linie([(0.775, 0.79), (0.835, 0.79)], '#C8372E', 0.008); b.linie([(0.775, 0.82), (0.82, 0.82)], '#9AA1AB', 0.005)
    ort(begruessung__hallo=(0.445, 0.56), begruessung__name=(0.80, 0.80))
    return b


if __name__ == '__main__':
    ziel = sys.argv[1]
    os.makedirs(ziel, exist_ok=True)
    for f in (cafe, bahnhof, supermarkt, arzt, hotel, restaurant, apotheke, strasse, kueche, kleidung, zeit, begruessung):
        f().im.resize((960, 720), Image.LANCZOS).save(f'{ziel}/start-{f.__name__}.jpg', quality=84)
    json.dump(lagen, open(f'{ziel}/Startlagen.json', 'w'), indent=0, sort_keys=True)
