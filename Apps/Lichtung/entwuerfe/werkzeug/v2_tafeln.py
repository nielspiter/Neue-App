# Blinde Tafeln: je Bildschirm 4 Entwürfe (2 Claude, 2 Astra-Aufbau im Projektstil), zufällige Buchstaben.
import random, os, json
from PIL import Image, ImageDraw, ImageFont
B = os.path.join(os.path.dirname(__file__), '..', 'v2')
OUT = os.path.join(B, 'tafeln'); os.makedirs(OUT, exist_ok=True)
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 30)
random.seed(1512)
slug = {'1': 'start', '2': 'abgelaufen', '3': 'serie', '4': 'durchgang', '5': 'bilanz', '6': 'videos', '7': 'ich'}
key = {}
def tafel(name, files, letters):
    W, H = 390, 844
    im = Image.new('RGB', (W * len(files) + 20 * (len(files) + 1), H + 80), 'white'); d = ImageDraw.Draw(im)
    for i, (f, L) in enumerate(zip(files, letters)):
        x = 20 + i * (W + 20); im.paste(Image.open(f), (x, 70)); d.text((x + 4, 18), L, fill='black', font=F)
    im.save(os.path.join(OUT, name + '.jpg'), quality=80)
pool = list('KLMNPQRSTVWXYZ')
for nr, s in slug.items():
    c = [('claude c1', f'{B}/claude/{nr}c1-{s}.jpg'), ('claude c2', f'{B}/claude/{nr}c2-{s}.jpg'),
         ('astra a', f'{B}/astra/{nr}a-{s}.jpg'), ('astra b', f'{B}/astra/{nr}b-{s}.jpg')]
    random.shuffle(c); L = random.sample(pool, 4)
    tafel(f'{nr}-{s}', [f for _, f in c], L); key[f'{nr}-{s}'] = {l: w for l, (w, _) in zip(L, c)}
g = [('Claude G1 Saldo Karten', f'{B}/claude/stil-G1.jpg'), ('Claude G2 Saldo Weiß', f'{B}/claude/stil-G2.jpg'),
     ('Claude G3 Saldo Tönung', f'{B}/claude/stil-G3.jpg'), ('Astra Prüfrand (Original)', f'{B}/../astra/1a-start.jpg')]
random.shuffle(g); L = random.sample(pool, 4); tafel('0-grundstile', [f for _, f in g], L); key['0-grundstile'] = {l: w for l, (w, _) in zip(L, g)}
json.dump(key, open(os.path.join(B, 'schluessel.json'), 'w'), ensure_ascii=False, indent=1)
print(key)
