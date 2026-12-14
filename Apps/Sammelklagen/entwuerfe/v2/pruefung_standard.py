# python3 pruefung_standard.py – automatische Standard-Prüfung je Grundstil (DESIGN_STANDARD.md Abschnitt 4)
import colorsys, re
from gen_v2_basis import STILE
SERIF = ['Georgia', 'Times', 'Playfair', 'Lora', 'Merriweather', 'Crimson', 'Gelasio', 'Besley', 'Old Standard']
for i, s in enumerate(STILE, 1):
    css = s['css']; bg = re.search(r'--bg:(#\w+)', css).group(1); ac = s['ac']
    r, g, b = [int(bg[k:k+2], 16) for k in (1, 3, 5)]
    bg_ok = bg.upper() == '#FFFFFF' or (min(r, g, b) >= 0xF6 and b >= r)
    h, l, sat = colorsys.rgb_to_hls(*[int(ac[k:k+2], 16) / 255 for k in (1, 3, 5)]); h *= 360
    if sat < 0.15: fam = 'Schwarz/Monochrom'
    elif 15 <= h < 40: fam = 'Orange' if sat > 0.85 and l > 0.4 else 'Braun/Terrakotta'
    elif 40 <= h < 65: fam = 'Gelb' if l > 0.5 and sat > 0.8 else 'Ocker/Oliv'
    elif 65 <= h < 170: fam = 'Grün'
    elif h >= 345 or h < 15: fam = 'Rot'
    else: fam = 'Blau/Violett/Pink'
    verboten = fam in ('Braun/Terrakotta', 'Ocker/Oliv', 'Rot', 'Grün')
    fonts = re.search(r'--font:([^;]+)', css).group(1)
    serif = any(x.lower() in fonts.lower() for x in SERIF) or re.search(r'(?<!sans-)serif', fonts)
    print(f"| {i} {s['name']} | {bg} {'erlaubt' if bg_ok else 'NICHT erlaubt'} | {ac} (H {h:.0f}°, S {sat:.2f}, L {l:.2f}) → {fam}: {'verboten' if verboten else 'erlaubt'} | {'Serife!' if serif else 'keine Serifen'} | {'bestanden' if bg_ok and not verboten and not serif else 'durchgefallen'} |")
