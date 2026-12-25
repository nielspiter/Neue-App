"""Zeichnet den Mond selbst (keine fremde Aufnahme): bekannte Lage der Mondmeere und Strahlenkrater (Länge/Breite), Ränder und Körnung aus
Rauschen. Ergebnis: volle Scheibe, Norden oben, ohne Phase. Phase und Neigung zeichnet die App.   python3 mondzeichnung.py ziel.png [kante]"""
import sys
import numpy as np
from PIL import Image
rng = np.random.default_rng(1969)
S = int(sys.argv[2]) if len(sys.argv) > 2 else 480
n = S * 2
y, x = np.mgrid[0:n, 0:n]
x = (x + .5) / n * 2 - 1
y = 1 - (y + .5) / n * 2
r2 = x * x + y * y
z = np.sqrt(np.clip(1 - r2, 0, 1))
P = np.stack([x, y, z], -1).astype(np.float32)          # x Ost, y Nord, z zum Betrachter

def at(lat, lon):
    a, o = np.radians(lat), np.radians(lon)
    return np.array([np.cos(a) * np.sin(o), np.sin(a), np.cos(a) * np.cos(o)])

_tables = {}
def noise(p, seed):
    """Glattes 3D-Rauschen (Gitter 32^3, wiederholt)."""
    t = _tables.setdefault(seed, np.random.default_rng(seed).random((32, 32, 32), dtype=np.float32))
    i = np.floor(p).astype(int); f = p - i; f = f * f * (3 - 2 * f)
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (f[..., 0] if dx else 1 - f[..., 0]) * (f[..., 1] if dy else 1 - f[..., 1]) * (f[..., 2] if dz else 1 - f[..., 2])
                out = out + w * t[(i[..., 0] + dx) % 32, (i[..., 1] + dy) % 32, (i[..., 2] + dz) % 32]
    return out * 2 - 1

def fbm(freq, octaves, seed):
    out, amp = 0, 1.0
    for k in range(octaves):
        out = out + amp * noise(P * freq * 2 ** k + 7.3 * k + 50, seed + k); amp *= .55
    return out

rough = fbm(5, 5, 10)
rough2 = fbm(9, 5, 30)
sea = np.zeros((n, n), np.float32)

def blob(lat, lon, km, depth=1.0, wide=1.0, soft=.13, jag=.07):
    """Meer als verrauschter Kreis; `wide` streckt es in Ost-West-Richtung."""
    global sea
    c = at(lat, lon); east = np.array([np.cos(np.radians(lon)), 0, -np.sin(np.radians(lon))]); north = np.cross(c, east)
    R = km / 2 / 1737.4
    d = np.sqrt((P @ east / wide) ** 2 + (P @ north) ** 2) + np.where(P @ c < 0, 9, 0)
    v = np.clip((R + jag * rough - d) / soft + .5, 0, 1); v = v * v * (3 - 2 * v)
    sea = np.maximum(sea, v * depth)

for m in [(34, -16, 1080, .92), (27.5, 18.4, 620, .95), (9, 30, 760, 1.0), (4, 24, 420, .95), (16.8, 58.5, 440, 1.0, 1.25, .05, .02),
          (-5, 51, 620, .88), (-13, 53, 420, .8), (-15.5, 34.6, 320, .85), (-20, -15, 560, .8), (-17, -24, 420, .75), (-24.3, -38.6, 390, 0.95, 1, .06, .03),
          (-10, -23, 380, .85), (5, -30, 700, .72), (20, -36, 620, .72), (-2, -36, 520, .75), (9, -14, 330, .5), (13.2, 4, 220, .7), (16, -52, 900, .85), (32, -56, 760, .82), (44, -52, 460, .75), (2, -50, 640, .85), (-9, -44, 480, .82),
          (12, -8.5, 260, .7), (1.5, 0, 240, .55), (45, -32, 250, .85), (-5.4, -68.4, 170, .95, 1, .02, .01), (51.6, -9.4, 100, .85, 1, .015, .005),
          (38, 30, 230, .5), (13, 86, 330, .7), (-2, 86, 330, .7), (57, 80, 250, .6), (-1, 41, 300, .85)]:
    blob(*m)
for lon in range(-44, 47, 9):                                # Mare Frigoris: schmales Band
    blob(57.5 - abs(lon) * .06, lon, 230, .6)

bright = np.zeros((n, n), np.float32)
def rays(lat, lon, length, count, power, halo):
    global bright
    c = at(lat, lon); a = np.cross([0, 1, 0], c); a /= np.linalg.norm(a); b = np.cross(c, a)
    d = np.arccos(np.clip(P @ c, -1, 1)); ang = np.arctan2(P @ b, P @ a)
    v = np.zeros_like(d)
    for k in range(count):
        t = rng.uniform(-np.pi, np.pi); w = rng.uniform(.012, .035); L = length * rng.uniform(.35, 1)
        off = np.abs((ang - t + np.pi) % (2 * np.pi) - np.pi)
        v = np.maximum(v, np.exp(-(off * np.sin(np.clip(d, 0, 1.57)) / w) ** 2) * np.clip(1 - d / L, 0, 1) ** 1.2 * rng.uniform(.5, 1) * (off < 1.2))
    bright = np.maximum(bright, power * np.maximum(v * (.65 + .5 * rough2), np.exp(-(d / halo) ** 2)))
rays(-43.3, -11.4, 1.7, 22, .85, .085)
rays(9.6, -20.1, .45, 20, .75, .085)
rays(8.1, -38, .3, 16, .7, .06)
rays(23.7, -47.5, .22, 10, .9, .055)
rays(16.1, 46.8, .25, 8, .8, .04)
rays(-32.5, 54, .4, 11, .6, .045)
rays(-24.7, -65, .35, 10, .5, .05)
rays(73.4, -10, .5, 10, .55, .06)
rays(-8.9, 61, .25, 9, .5, .06)

relief = np.zeros((n, n), np.float32)
light = np.array([-.55, .6, .58]); light /= np.linalg.norm(light)
def crater(c, R, power):
    d = P - c; q = np.sqrt((d ** 2).sum(-1)) / R
    m = q < 1.5
    side = -(d[m] @ light) / R
    ring = np.exp(-((q[m] - .9) / .22) ** 2)
    relief[m] += power * (side * ring * 1.2 - .25 * np.exp(-(q[m] / .6) ** 4))
for _ in range(1700):
    v = rng.normal(size=3); v /= np.linalg.norm(v); v[2] = abs(v[2])
    R = min(.032, .0062 * (1 - rng.random()) ** (-1 / 1.7))
    i, j = int((1 - v[1]) / 2 * n), int((v[0] + 1) / 2 * n)
    dark = sea[min(i, n - 1), min(j, n - 1)]
    if dark > .4 and rng.random() < .8: continue
    crater(v, R, .055 if dark < .4 else .03)
for la, lo, km in [(-58.4, -14.4, 231), (-9.2, -1.8, 154), (-13.7, -3.2, 114), (-43.3, -11.4, 86), (9.6, -20.1, 93), (-41.8, 14, 114), (-18.2, -2, 98), (-11.4, 26.4, 100),
                   (-13.2, 24, 98), (-18, 23.6, 100), (-8.9, 61, 132), (50.2, 17.4, 88), (46.7, 44.4, 87), (31.8, 29.9, 95), (-29.7, 60.8, 170), (-51.8, -39, 180), (-21.5, 33.2, 125)]:
    crater(at(la, lo), km / 2 / 1737.4, .075)

mottle = fbm(3, 6, 60); fine = fbm(26, 4, 80)
sea = np.clip(sea * (1 + .16 * mottle), 0, 1)
tone = .70 + .05 * rough + .05 * rough2 + .05 * mottle + .045 * fine
tone = tone * (1 - sea) + (.40 + .045 * rough + .03 * rough2 + .05 * mottle + .02 * fine) * sea
tone = tone + (1 - tone) * np.clip(bright, 0, 1) * (1 - .45 * sea) + relief
tone *= .80 + .20 * np.clip(z, 0, 1) ** .5                    # sanfter Abfall am Rand
tone = np.clip((tone - .15) / .67, 0, 1) ** .95               # heller, damit er am Nachthimmel leuchtet
warm = np.array([252, 252, 255]) / 255
img = np.zeros((n, n, 4)); img[..., :3] = np.clip(tone[..., None] * warm, 0, 1); img[..., 3] = np.clip((1 - np.sqrt(r2)) * n / 2 + .5, 0, 1)
Image.fromarray((img * 255).astype("uint8"), "RGBA").resize((S, S), Image.LANCZOS).save(sys.argv[1], optimize=True)
