# Rendert bildschirme.json mit stil.json nach bilder/ (390x844, Faktor 2, JPEG q85).
# Aufruf: python3 render.py   (Playwright für Python; bei Versionsfehler: pip install playwright==1.63.0)
import json, os
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "bilder")
os.makedirs(OUT, exist_ok=True)
stil = json.load(open(os.path.join(HERE, "stil.json")))
screens = json.load(open(os.path.join(HERE, "bildschirme.json")))


def wrap(html, dark=False):
    v = dict(stil["vars"])
    if dark:
        v.update(stil["dark"])
    root = ";".join("%s:%s" % kv for kv in v.items())
    return ("<!doctype html><html><head><meta charset=utf-8><style>:root{%s}html,body{margin:0;width:390px;height:844px;overflow:hidden;background:var(--bg)}</style></head><body>%s</body></html>" % (root, html))


def esc(s):
    return s.replace("&", "&amp;").replace('"', "&quot;")


with sync_playwright() as p:
    b = p.chromium.launch()
    ctx = b.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=2)
    pg = ctx.new_page()
    for s in screens:
        pg.set_content(wrap(s["html"]), wait_until="load")
        pg.screenshot(path=os.path.join(OUT, s["name"] + ".jpg"), type="jpeg", quality=85)
    heute = next(s for s in screens if s["name"] == "Heute-a")
    pg.set_content(wrap(heute["html"], dark=True), wait_until="load")
    pg.screenshot(path=os.path.join(OUT, "Heute-a-dunkel.jpg"), type="jpeg", quality=85)
    # Übersicht: alle fünf Empfehlungen nebeneinander
    a = [s for s in screens if s["variante"] == "a"]
    cells = "".join('<div><iframe srcdoc="%s"></iframe><p>%s</p></div>' % (esc(wrap(s["html"])), s["screen"]) for s in a)
    sheet = ("<!doctype html><html><head><meta charset=utf-8><style>body{margin:0;background:#EEF0F3;font:600 22px -apple-system,Inter,sans-serif;color:#6B7280}"
             ".g{display:flex;gap:40px;padding:48px}iframe{width:390px;height:844px;border:0;border-radius:44px;box-shadow:0 8px 32px rgba(0,0,0,.08);display:block}"
             "p{text-align:center;margin:20px 0 0}</style></head><body><div class=g>%s</div></body></html>" % cells)
    W, H = 48 * 2 + 5 * 390 + 4 * 40, 48 * 2 + 844 + 50
    pg2 = b.new_context(viewport={"width": W, "height": H}, device_scale_factor=1).new_page()
    pg2.set_content(sheet, wait_until="load")
    pg2.wait_for_timeout(500)
    pg2.screenshot(path=os.path.join(OUT, "uebersicht.jpg"), type="jpeg", quality=85)
    b.close()
print("fertig:", sorted(os.listdir(OUT)))
