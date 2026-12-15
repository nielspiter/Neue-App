#!/usr/bin/env python3
"""Abstimmung Runde 2 mit Astra (frage-prio-design-fundwert-v2-1): Astras Platz 1 „Wertklammer“ (Spanne in offenen Klammern,
Klammer-Logo) auf allen 6 Bildschirmen, in Astras Kobalt #2049CE und in Claudes dunklerem Orange #CC3F0B, dazu „Galerie“ als
Kontrollentwurf. Fotos absichtlich wie echte Handyfotos (schief, warmes Licht, Rauschen), wie Astra es verlangt.
Eingearbeitet: Astras 5 Verbesserungen (Sicherheit als Begründung, „Jetzt schätzen“ nach Foto 1, Kamera-Reiter nicht hervorgehoben,
Gratis-Rest als verbleibende Segmente, Speicherung präzise) und die Hinweise der Claude-Prüfer (Nebentext ≥ 14 pt, dunkler).
Aufruf: python3 gen2.py → html2/, png2/ (nicht im Repo), jpg2/."""
import io, json, os, base64, subprocess
from PIL import Image, ImageFilter, ImageEnhance
import numpy as np
from gen import ICON, ic, FOTO

H = os.path.dirname(os.path.abspath(__file__))

STILE = {
    "klammer-kobalt": dict(name="Wertklammer Kobalt (Astra)", akzent="#2049CE", grund="#F6F7FA", klammer=True, los=False),
    "klammer-orange": dict(name="Wertklammer Orange (Claude)", akzent="#CC3F0B", grund="#FAFAFB", klammer=True, los=False),
    "galerie": dict(name="Galerie (Kontrolle)", akzent="#111114", grund="#F6F7F9", klammer=False, los=True),
}
FONTS = "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap"


def handyfoto(name, drehen=0.0, warm=1.0, crop=(0, 0, 1, 1), rausch=6):
    im = Image.open(f"{FOTO}/{name}").convert("RGB")
    w, h = im.size
    im = im.crop((int(crop[0] * w), int(crop[1] * h), int(crop[2] * w), int(crop[3] * h)))
    if drehen:
        im = im.rotate(drehen, resample=Image.BICUBIC, expand=False, fillcolor=(120, 110, 100))
    im.thumbnail((520, 520))
    r, g, b = im.split()
    im = Image.merge("RGB", (r.point(lambda v: min(255, int(v * warm))), g, b.point(lambda v: int(v / warm))))
    im = ImageEnhance.Contrast(im).enhance(0.88).filter(ImageFilter.GaussianBlur(0.6))
    a = np.asarray(im).astype(np.int16) + np.random.default_rng(3).integers(-rausch, rausch, (im.size[1], im.size[0], 3))
    im = Image.fromarray(a.clip(0, 255).astype(np.uint8))
    bio = io.BytesIO(); im.save(bio, "JPEG", quality=72)
    return "data:image/jpeg;base64," + base64.b64encode(bio.getvalue()).decode()


VASE = handyfoto("demo-vase.jpg", drehen=4, warm=1.12, crop=(0.06, 0.0, 0.98, 0.92))
UHR = handyfoto("demo-uhr.jpg", warm=1.06, crop=(0.1, 0.05, 0.9, 0.95))
UHRZ = handyfoto("demo-uhr.jpg", drehen=-6, warm=1.15, crop=(0.35, 0.15, 0.85, 0.85))
STUHL = handyfoto("demo-stuhl.jpg", drehen=-2, warm=1.08)

CSS = """
*{box-sizing:border-box}html,body{margin:0}
body{width:390px;height:844px;overflow:hidden;background:var(--grund);color:#151923;font-family:Inter,system-ui,sans-serif;
 font-size:16px;line-height:1.4;-webkit-font-smoothing:antialiased;position:relative}
.sb{height:47px;display:flex;justify-content:space-between;align-items:flex-end;padding:0 30px 6px;font-weight:600;font-size:15px}
.wrap{padding:8px 20px 0}
h1{font-size:32px;font-weight:650;letter-spacing:-.025em;margin:8px 0 2px}
.sub{color:#4B5058;font-size:15px}
.karte{background:#fff;border-radius:20px;border:1px solid #ECEDF0}
.zahl{font-weight:300;letter-spacing:-.035em;white-space:nowrap}
.knopf{display:flex;align-items:center;justify-content:center;gap:10px;height:56px;border-radius:999px;background:var(--akzent);color:#fff;font-weight:600;font-size:17px}
.knopf2{display:flex;align-items:center;justify-content:center;gap:8px;height:50px;border-radius:999px;border:1.5px solid #D9DCE1;color:#151923;font-weight:600;background:#fff}
.link{color:var(--akzent);font-weight:600}
.pille{display:inline-flex;align-items:center;height:34px;padding:0 14px;border-radius:999px;background:#151923;color:#fff;font-size:14px;font-weight:600;white-space:nowrap}
.pille.aus{background:#fff;border:1px solid #D9DCE1;color:#2B2F36;font-weight:500}
.klein{font-size:14px;color:#4B5058}
.zeile{display:flex;align-items:center;gap:12px}
.trenn{height:1px;background:#ECEDF0}
.foto{background-size:cover;background-position:center;border-radius:14px}
.leiste{position:absolute;left:0;right:0;bottom:0;height:86px;background:#fff;border-top:1px solid #ECEDF0;
 display:flex;justify-content:space-around;align-items:flex-start;padding-top:9px;color:#6B7079;font-size:11.5px;font-weight:550}
.leiste div{display:flex;flex-direction:column;align-items:center;gap:3px;width:64px}
.leiste .an{color:var(--akzent)}
.kl{display:inline-flex;align-items:center;gap:.18em}
.kl i{display:inline-block;width:.2em;height:.95em;border:max(2px,.045em) solid var(--akzent)}
.kl i.l{border-right:none;border-radius:.06em 0 0 .06em}.kl i.r{border-left:none;border-radius:0 .06em .06em 0}
.los{display:inline-block;align-self:flex-start;font-weight:600;font-size:13px;color:#151923;border:1px solid #D9DCE1;border-radius:6px;padding:1px 7px}
"""

SB = '<div class="sb"><span>9:41</span><span style="letter-spacing:2px">▴ ◼</span></div>'


def logo(sid):
    if STILE[sid]["klammer"]:
        z = ('<svg width="24" height="22" viewBox="0 0 24 22" fill="none" stroke="var(--akzent)" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'
             '<path d="M7 2H3v18h4"/><path d="M17 2h4v18h-4"/><path d="M8.5 11h7"/></svg>')
    else:
        z = ('<svg width="22" height="22" viewBox="190 170 660 680"><path fill="currentColor" d="M214 196H750V330H354V694H750V828H214Z"/>'
             '<path fill="currentColor" d="M354 434H538L608 518L678 434H832V590H354Z"/></svg>')
    return f'<span class="zeile" style="gap:8px;font-weight:700;font-size:19px;letter-spacing:-.02em">{z}Estimaro</span>'


def wert(sid, text, size, gewicht=300):
    inner = f'<span class="zahl" style="font-size:{size}px;font-weight:{gewicht}">{text}</span>'
    if STILE[sid]["klammer"]:
        return f'<span class="kl" style="font-size:{size}px"><i class="l"></i>{inner}<i class="r"></i></span>'
    return inner


def los(sid, n):
    return f'<span class="los">Los {n}</span>' if STILE[sid]["los"] else ""


def leiste(aktiv):
    t = [("start", "Start"), ("fragen", "Fragen"), ("kamera", "Foto"), ("sammlung", "Sammlung"), ("profil", "Profil")]
    return '<div class="leiste">' + "".join(f'<div class="{"an" if k == aktiv else ""}">{ic(k, 24, w=1.8 if k == aktiv else 1.6)}<span>{n}</span></div>' for k, n in t) + "</div>"


def start(sid):
    zeilen = [("lupe", "Original oder Nachbau?", "Merkmale selbst prüfen"), ("stempel", "Marken und Stempel", "Bodenmarken nachschlagen"),
              ("etikett", "Standpreis prüfen", "Lohnt sich der Flohmarktkauf?")]
    z = "".join(f'<div class="zeile" style="padding:13px 16px"><span>{ic(i, 22)}</span><div style="flex:1"><div style="font-weight:600">{t}</div><div class="klein">{u}</div></div><span style="color:#9A9FA8">{ic("pfeil", 18)}</span></div>{"" if k == 2 else "<div class=trenn style=margin-left:50px></div>"}'
                for k, (i, t, u) in enumerate(zeilen))
    return f"""{SB}<div class="wrap">
<div class="zeile" style="justify-content:space-between">{logo(sid)}<span class="klein">Noch 3 gratis</span></div>
<h1 style="font-size:34px;margin-top:18px;line-height:1.1">Dein Fundbuch</h1>
<div class="sub">Ein Foto reicht für die erste Schätzung.</div>
<div class="knopf" style="margin-top:16px">{ic("kamera", 22, "#fff")} Stück fotografieren</div>
<div class="zeile" style="justify-content:space-between;margin:22px 0 10px"><span style="font-weight:650;font-size:17px">Zuletzt geschätzt</span><span class="link" style="font-size:15px">Alle 12 ›</span></div>
<div class="karte" style="padding:12px;display:flex;gap:14px">
 <div class="foto" style="width:120px;height:136px;background-image:url({VASE})"></div>
 <div style="flex:1;display:flex;flex-direction:column;justify-content:center;gap:2px">
  {los(sid, "0042")}
  <div style="font-weight:650;font-size:18px">Deckelvase</div><div class="klein">Porzellan · wohl 1870–1900</div>
  <div class="klein" style="margin-top:6px">Privatverkauf</div>
  <div>{wert(sid, "80–140 €", 28)}</div>
  <div class="klein">Sicherheit: mittel</div></div></div>
<div class="karte" style="margin-top:14px">{z}</div>
</div>{leiste("start")}"""


def aufnahme(sid):
    return f"""{SB}<div class="wrap" style="padding-bottom:0">
<div class="zeile" style="justify-content:space-between"><span>{ic("zurueck", 24)}</span><span style="font-weight:600">Foto 1 · weitere freiwillig</span><span>{ic("blitz", 22)}</span></div>
<div style="margin-top:12px;font-size:24px;font-weight:650;letter-spacing:-.015em">Ganzes Stück von vorn</div>
<div class="sub">Gerader Blick, ruhiger Hintergrund, kein Gegenlicht.</div></div>
<div style="position:relative;margin:14px 20px 0;height:418px;border-radius:24px;overflow:hidden;background:url({VASE}) center/cover">
 <div style="position:absolute;inset:26px;border-radius:14px;--c:rgba(255,255,255,.95);
  background:linear-gradient(var(--c),var(--c)) 0 0/26px 3px no-repeat,linear-gradient(var(--c),var(--c)) 0 0/3px 26px no-repeat,
  linear-gradient(var(--c),var(--c)) 100% 0/26px 3px no-repeat,linear-gradient(var(--c),var(--c)) 100% 0/3px 26px no-repeat,
  linear-gradient(var(--c),var(--c)) 0 100%/26px 3px no-repeat,linear-gradient(var(--c),var(--c)) 0 100%/3px 26px no-repeat,
  linear-gradient(var(--c),var(--c)) 100% 100%/26px 3px no-repeat,linear-gradient(var(--c),var(--c)) 100% 100%/3px 26px no-repeat"></div>
 <div style="position:absolute;left:16px;bottom:16px;background:#fff;color:#151923;border-radius:999px;padding:7px 14px;font-size:14px;font-weight:600">✓ Foto 1 aufgenommen</div></div>
<div class="wrap" style="margin-top:16px">
 <div class="knopf">Jetzt schätzen</div>
 <div class="knopf2" style="margin-top:10px">{ic("plus", 18)} Weiteres Foto: Boden mit Marke</div>
 <div class="klein" style="text-align:center;margin-top:10px">Ein Bodenfoto macht die Schätzung meist genauer.</div></div>"""


def ergebnis(sid):
    abschn = [("Original oder Nachbau?", "Offen"), ("Woran erkannt?", ""), ("Alter und Herkunft", ""), ("Pflege und Verkauf", "")]
    a = "".join(f'<div class="zeile" style="padding:13px 16px"><span style="flex:1;font-weight:600">{t}</span><span class="klein">{v}</span><span style="color:#6B7079">{ic("runter", 20)}</span></div>{"" if i == 3 else "<div class=trenn></div>"}' for i, (t, v) in enumerate(abschn))
    return f"""{SB}<div class="wrap" style="padding-top:0">
<div class="zeile" style="justify-content:space-between;height:36px"><span>{ic("zurueck", 24)}</span><span style="font-weight:600">{"Los 0042" if STILE[sid]["los"] else "Schätzung"}</span><span>{ic("teilen", 22)}</span></div>
<div class="zeile" style="gap:14px;margin-top:6px">
 <div class="foto" style="width:84px;height:92px;background-image:url({VASE})"></div>
 <div><div style="font-size:22px;font-weight:650;letter-spacing:-.015em">Deckelvase</div>
 <div class="klein">Porzellan im Louis-seize-Stil<br>vermutlich 1870–1900</div></div></div>
<div class="karte" style="padding:16px;margin-top:14px;text-align:center">
 <div class="klein">Privatverkauf · Deutschland</div>
 <div style="margin-top:4px">{wert(sid, "80–140 €", 50)}</div>
 <div class="trenn" style="margin:12px 0"></div>
 <div style="text-align:left"><div style="font-weight:650">Sicherheit: mittel</div><div class="klein" style="color:#2B2F36">Der Boden ist nicht zu sehen.</div>
 <div class="link" style="margin-top:8px">{ic("kamera", 18)} Boden fotografieren</div></div></div>
<div class="karte" style="padding:14px 16px;margin-top:10px">
 <div class="zeile" style="justify-content:space-between"><span style="font-weight:650">Standpreis: 60 €</span><span class="klein">unter der Spanne</span></div>
 <div class="klein" style="color:#2B2F36;margin-top:2px">Vor dem Kauf auf Risse und Spuren von Reparaturen achten.</div></div>
<div class="karte" style="margin-top:10px">{a}</div>
</div>
<div style="position:absolute;left:20px;right:20px;bottom:26px"><div class="knopf">In die Sammlung</div></div>"""


def sammlung(sid):
    reiter = "".join(f'<span class="pille {"" if i == 0 else "aus"}">{t}</span>' for i, t in enumerate(["Alle 12", "Porzellan 4", "Uhren 3", "Möbel 2", "Silber 3"]))
    st = [(VASE, "Deckelvase", "80–140 €", "0042"), (UHR, "Taschenuhr, Silber", "120–260 €", "0041"), (STUHL, "Bugholzstuhl", "40–90 €", "0039"), (UHRZ, "Sprungdeckeluhr", "90–180 €", "0035")]
    k = "".join(f'<div class="karte" style="padding:8px 8px 12px"><div class="foto" style="height:132px;background-image:url({f})"></div><div style="padding:8px 4px 0">{los(sid, l)}<div style="font-weight:600;font-size:15px;margin-top:2px">{n}</div><div>{wert(sid, v, 19, 400)}</div></div></div>' for f, n, v, l in st)
    return f"""{SB}<div class="wrap">
<div class="zeile" style="justify-content:space-between"><h1>Sammlung</h1><span>{ic("suche", 24)}</span></div>
<div style="margin-top:4px">{wert(sid, "1.240–2.180 €", 38)}</div>
<div class="klein">12 Stücke · Summe der Einzelschätzungen, kein Versicherungswert</div>
<div style="display:flex;gap:8px;margin:14px -20px 0 0;overflow:hidden;-webkit-mask-image:linear-gradient(90deg,#000 85%,transparent)">{reiter}</div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:14px">{k}</div>
</div>{leiste("sammlung")}"""


def fragen(sid):
    z = [(VASE, "Deckelvase", "80–140 €", "Ist die Goldmalerei nachträglich aufgetragen?", "Eher nicht. Der Abrieb am Fuß folgt dem Gebrauch. Sicher klären lässt sich das nur am Stück.", 3),
         (UHR, "Taschenuhr, Silber", "120–260 €", "Lohnt sich eine Revision vor dem Verkauf?", "Bei einem Wert unter 200 € meist nicht. Käufer rechnen sie ohnehin ein.", 2)]
    h = "".join(f'<div class="karte" style="padding:16px;margin-top:12px"><div class="zeile"><div class="foto" style="width:44px;height:44px;border-radius:10px;background-image:url({f})"></div><div style="flex:1"><div style="font-weight:600">{n}</div><div>{wert(sid, v, 15, 400)}</div></div><span class="klein">{c} {"Frage" if c == 1 else "Fragen"}</span></div>'
                f'<div style="margin-top:12px;font-weight:600">{q}</div><div style="margin-top:4px;color:#2B2F36;font-size:15px">{a}</div></div>' for f, n, v, q, a, c in z)
    return f"""{SB}<div class="wrap">
<h1>Fragen</h1><div class="sub">Zu jedem Stück, mit Foto und Schätzung.</div>
<div class="karte" style="padding:6px 6px 6px 14px;margin-top:16px;display:flex;align-items:center;gap:10px">
 <div class="foto" style="width:32px;height:32px;border-radius:8px;background-image:url({VASE})"></div>
 <div style="flex:1;color:#6B7079">Frage zur Deckelvase</div>
 <div style="width:42px;height:42px;border-radius:999px;background:var(--akzent);color:#fff;display:flex;align-items:center;justify-content:center">{ic("senden", 18, "#fff")}</div></div>
{h}</div>{leiste("fragen")}"""


def profil(sid):
    zeilen = [("sprache", "Sprache", "Wie das iPhone"), ("waehrung", "Währung", "Euro"), ("wolke", "Sicherung der Sammlung", "iCloud"),
              ("hilfe", "Hilfe und Leitfäden", ""), ("schloss", "Datenschutz", "")]
    z = "".join(f'<div class="zeile" style="padding:15px 16px"><span style="color:#2B2F36">{ic(i, 20)}</span><span style="flex:1;font-weight:500">{t}</span><span class="klein">{v}</span><span style="color:#9A9FA8">{ic("pfeil", 16)}</span></div>{"" if k == len(zeilen) - 1 else "<div class=trenn style=margin-left:48px></div>"}' for k, (i, t, v) in enumerate(zeilen))
    seg = "".join(f'<i style="flex:1;height:6px;border-radius:3px;background:{"var(--akzent)" if i < 3 else "#E3E5E9"}"></i>' for i in range(5))
    return f"""{SB}<div class="wrap">
<h1>Profil</h1>
<div class="karte" style="padding:16px;margin-top:14px">
 <div style="font-weight:600">Noch 3 von 5 kostenlosen Schätzungen</div>
 <div style="display:flex;gap:4px;margin-top:10px">{seg}</div>
 <div class="zeile" style="justify-content:space-between;margin-top:14px"><span class="klein">Mit Plus bis zu 10 am Tag</span><span class="link">Plus ansehen ›</span></div></div>
<div class="karte" style="margin-top:16px;padding:2px 0">{z}</div>
<div class="klein" style="margin-top:16px;padding:0 4px">Deine Sammlung liegt auf diesem iPhone und, wenn du willst, in deiner iCloud. Zur Schätzung wird das Foto einmal übertragen und nicht gespeichert.</div>
</div>{leiste("profil")}"""


BILDSCHIRME = [("start", start), ("aufnahme", aufnahme), ("ergebnis", ergebnis), ("sammlung", sammlung), ("fragen", fragen), ("profil", profil)]


def doc(sid, body):
    s = STILE[sid]
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=390"><title>Estimaro · {s["name"]}</title>'
            f'<link rel="stylesheet" href="{FONTS}"><style>:root{{--akzent:{s["akzent"]};--grund:{s["grund"]}}}{CSS}</style></head><body>{body}</body></html>')


if __name__ == "__main__":
    for d in ("html2", "png2", "jpg2"):
        os.makedirs(f"{H}/{d}", exist_ok=True)
    jobs = []
    for sid in STILE:
        for bid, fn in BILDSCHIRME:
            f = f"{H}/html2/{sid}-{bid}.html"; open(f, "w").write(doc(sid, fn(sid)))
            jobs.append([f, f"{H}/png2/{sid}-{bid}.png"])
    json.dump(jobs, open(f"{H}/jobs.json", "w"))
    subprocess.run(["node", f"{H}/render.js", f"{H}/jobs.json"], check=True)
    for sid in STILE:
        t = Image.new("RGB", (400 * 6, 844), "white")
        for i, (bid, _) in enumerate(BILDSCHIRME):
            im = Image.open(f"{H}/png2/{sid}-{bid}.png").convert("RGB").resize((390, 844), Image.LANCZOS)
            im.save(f"{H}/jpg2/{sid}-{bid}.jpg", quality=85); t.paste(im, (i * 400, 0))
        t.save(f"{H}/jpg2/tafel-{sid}.jpg", quality=82)
