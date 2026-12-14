# Rendert die Entwürfe aus bildschirme.json mit den Grundstilen aus stile.json.
# Aufruf: python3 render.py   (Playwright für Python, Chromium)
# Ergebnis in bilder/: <Bildschirm>-<n>.jpg (Empfehlungs-Stil), stil-<k>-Heute.jpg, graustufen-platz1-vs-flo.jpg
# Lädt Google Fonts; ohne Netz greifen die Ersatzschriften aus den Variablen (Bild bleibt brauchbar).
import json, os, unicodedata
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "bilder")
os.makedirs(OUT, exist_ok=True)
stile = json.load(open(os.path.join(HERE, "stile.json")))
screens = json.load(open(os.path.join(HERE, "bildschirme.json")))
rec = next(s for s in stile if s["marke"] == "empfehlung")


def ascii_name(t):
    return unicodedata.normalize("NFKD", t).encode("ascii", "ignore").decode()


def wrap(stil, html, fonts=True):
    vars_ = ";".join("%s:%s" % kv for kv in stil["vars"].items())
    return ("<!doctype html><html><head><meta charset=utf-8>" + (stil.get("fonts", "") if fonts else "") +
            "<style>html,body{margin:0;width:390px;height:844px;overflow:hidden}:root{" + vars_ + "}</style></head><body>" + html + "</body></html>")


def shot(page, stil, html, path, fonts):
    page.set_content(wrap(stil, html, fonts), wait_until="load", timeout=15000)
    try:
        page.evaluate("document.fonts.ready")
    except Exception:
        pass
    page.screenshot(path=path, type="jpeg", quality=80)


with sync_playwright() as p:
    b = p.chromium.launch()
    ctx = b.new_context(viewport={"width": 390, "height": 844}, device_scale_factor=1)
    page = ctx.new_page()
    fonts = True
    try:  # Netzprobe: Google Fonts erreichbar?
        page.set_content(wrap(rec, "<p>x</p>"), wait_until="load", timeout=8000)
    except Exception:
        fonts = False
        print("Hinweis: Google Fonts nicht erreichbar, Ersatzschriften werden genutzt.")
    for s in screens:
        for n, v in enumerate(s["varianten"], 1):
            shot(page, rec, v["html"], os.path.join(OUT, "%s-%d.jpg" % (ascii_name(s["titel"]), n)), fonts)
    heute = next(s for s in screens if s["titel"] == "Heute")
    hv = next(v for v in heute["varianten"] if v["marke"] == "empfehlung")
    for k, st in enumerate(stile, 1):
        shot(page, st, hv["html"], os.path.join(OUT, "stil-%d-Heute.jpg" % k), fonts)
    # Graustufen-Kontaktbogen: links Marktführer, rechts Empfehlung, ohne Namen
    cells = []
    for s in screens:
        f = next(v for v in s["varianten"] if v["marke"] == "marktfuehrer")
        r = next(v for v in s["varianten"] if v["marke"] == "empfehlung")
        for v in (f, r):
            cells.append('<iframe srcdoc="%s"></iframe>' % wrap(rec, v["html"], fonts).replace("&", "&amp;").replace('"', "&quot;"))
    sheet = ("<!doctype html><html><head><style>body{margin:0;background:#fff;filter:grayscale(1)}"
             ".g{display:grid;grid-template-columns:390px 390px;gap:24px 40px;padding:24px;width:max-content}"
             "iframe{width:390px;height:844px;border:1px solid #999;transform-origin:0 0}</style></head><body><div class=g>" + "".join(cells) + "</div></body></html>")
    pg2 = ctx.new_page()
    pg2.set_viewport_size({"width": 2 * 390 + 40 + 48 + 4, "height": 5 * 844 + 4 * 24 + 48 + 10})
    pg2.set_content(sheet, wait_until="load", timeout=30000)
    pg2.wait_for_timeout(800)
    pg2.screenshot(path=os.path.join(OUT, "graustufen-platz1-vs-flo.jpg"), type="jpeg", quality=80, full_page=True)
    b.close()
print("fertig:", len(os.listdir(OUT)), "Bilder in", OUT)
