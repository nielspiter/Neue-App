# Fassung 2 (leicht und modern). Baut aus stile.py + bildschirme2.py (s_*.py) + bewertung_daten.py:
#   quellen/stile.json, quellen/bildschirme.json, quellen/blind.json, ../auswahl.html, ../vpn-entwuerfe.json
# Aufruf: python3 Apps/Heimtunnel/entwuerfe/quellen/bauen.py ; danach node .../render.js
import json, os, sys, html as H

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from stile import STILE  # noqa: E402
from bildschirme2 import S, ORDER  # noqa: E402
import bewertung_daten as BD  # noqa: E402

ZWEIG = "claude/vpn-leitbild"
# Blinde Reihenfolge für Astra/Zweitbewerter (Variante n an Position A..E); Marktführer nicht immer vorn
import random
BLIND = {}
for _i, (_k, _) in enumerate(ORDER):
    _o = list(range(1, len(S[_k]) + 1)); random.Random(100 + _i).shuffle(_o); BLIND[_k] = _o

screens = []
for key, titel in ORDER:
    vs = []
    for n, v in enumerate(S[key], 1):
        assert len(v["html"].encode()) <= 8300, (key, n, len(v["html"].encode()))
        d = dict(v)
        d["bild_repo"] = "Apps/Heimtunnel/entwuerfe/bilder/%s-%d.jpg" % (key, n)
        d["zweig"] = ZWEIG
        b = BD.WERTE.get(key, {}).get(n)
        if b and v["marke"] != "marktfuehrer":
            d["bewertung"] = b
        ab = BD.ABSTAND.get(key, {}).get(n)
        if ab:
            d["abstand"] = ab
        vs.append(d)
    screens.append(dict(key=key, titel=titel, varianten=vs))
    assert [x["marke"] for x in vs].count("marktfuehrer") == 1 and [x["marke"] for x in vs].count("empfehlung") <= 1

stile = []
for s in STILE:
    d = {k: s[k] for k in ("name", "inspiration", "text", "vars", "fonts", "formensprache", "hauptelement_start", "diagrammart", "marke")}
    g = BD.STIL_GEGENPROBE.get(s["name"])
    if g:
        d["text"] += " " + g
    stile.append(d)

json.dump(stile, open(os.path.join(HERE, "stile.json"), "w"), ensure_ascii=False, indent=1)
json.dump(screens, open(os.environ.get("VJSON") or os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
if os.environ.get("VJSON"):  # nur Vorschau für einen Unter-Agenten, nichts anderes schreiben
    sys.exit(0)
json.dump(BLIND, open(os.path.join(HERE, "blind.json"), "w"))

# ---------------------------------------------------------------- Entwurfs-Frage (Format koordination/projektseite/LIESMICH.md)
frage = dict(
    id="vpn-entwuerfe-v2", projekt="vpn", art="auswahl",
    frage="Homevia: Grundstil und Aufbau je Bildschirm – neu, leicht und modern (Entwürfe 3)",
    warum="Nach Ihrer Vorgabe vom 14.12. 22:55/23:00 (leicht und modern wie Cal AI, kein Beige): alle Grundstile und Varianten neu. "
          "Je Bildschirm „So macht es der Marktführer (NordVPN)“ + 4 eigene leichte Varianten, dazu Astras eigene Entwürfe. "
          "Platz 1 nach Bewertung A–F, Abstand, KI-Look- und Leichtigkeits-Prüfung; Abstimmung mit Astra bis 3 Runden. "
          "Vorab freigegeben – nur zum Ansehen, Wechsel jederzeit möglich. Alte Entwürfe: Apps/Heimtunnel/entwuerfe/alt/.",
    stile=stile,
    bildschirme=[dict(titel=s["titel"], varianten=[{k: v[k] for k in v if k != "html"} | {"html": v["html"]} for v in s["varianten"]]) for s in screens],
    optionen=[BD.EMPF_TEXT, "Anderen Stil/andere Variante (bitte im Kommentar nennen)"],
    empfehlung=BD.EMPF_TEXT,
    bewertung=BD.FRAGE_BEWERTUNG,
    abstand=BD.FRAGE_ABSTAND,
    einigung=BD.EINIGUNG,
    prio="niedrig", status=BD.STATUS,
    quelle="Apps/Heimtunnel/entwuerfe (%s)" % ZWEIG, erstellt="2026-12-14", ersetzt="vpn-entwuerfe")
json.dump(frage, open(os.path.join(HERE, "..", "vpn-entwuerfe-v2.json"), "w"), ensure_ascii=False, indent=1)

# ---------------------------------------------------------------- auswahl.html (Stilwechsel ohne Script über :has)
MARKE = {"marktfuehrer": "So macht es der Marktführer (NordVPN) – nur zum Vergleich, wird nie gebaut", "empfehlung": "Empfehlung"}
radios, rules, swatch = [], [".ph{%s}" % ";".join("%s:%s" % kv for kv in next(x for x in stile if x["marke"] == "empfehlung")["vars"].items())], []
for k, s in enumerate(stile, 1):
    radios.append('<label class=st><input type=radio name=stil id=st%d%s><span><b>%s%s</b><small>%s</small><i>%s</i></span></label>' % (
        k, " checked" if s["marke"] == "empfehlung" else "", H.escape(s["name"]), " · Empfehlung" if s["marke"] == "empfehlung" else "",
        H.escape(s["inspiration"]), "".join('<em style="background:%s"></em>' % s["vars"][c] for c in ("--bg", "--fg", "--ac", "--ac2", "--warn"))))
    rules.append("body:has(#st%d:checked) .ph{%s}" % (k, ";".join("%s:%s" % kv for kv in s["vars"].items())))
fonts = "".join(s["fonts"] for s in stile)
sec = []
nav = []
for s in screens:
    nav.append('<a href="#%s">%s</a>' % (s["key"], H.escape(s["titel"])))
    figs = []
    for n, v in enumerate(s["varianten"], 1):
        m = v["marke"]
        tag = '<b class="mk %s">%s</b>' % (m, MARKE[m]) if m else ""
        sc = v.get("bewertung")
        sct = ('<span class=sc>Punkte %.2f (Claude %.2f · Zweitprüfer %s)</span>' % (sc["mittel"], sc["claude"], ("%.2f" % sc["zweit"]) if sc.get("zweit") is not None else "ausstehend")) if sc else ""
        figs.append('<figure class="%s">%s<div class=fr><div class=ph>%s</div></div><figcaption><b>%s-%d · %s</b>%s<p>%s</p></figcaption></figure>' % (
            m, tag, v["html"], s["key"], n, H.escape(v["name"]), sct, H.escape(v["text"])))
    sec.append('<section id="%s"><h2>%s</h2><div class=g>%s</div></section>' % (s["key"], H.escape(s["titel"]), "".join(figs)))

page = """<!doctype html><html lang=de><head><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>Homevia Entwürfe</title>%s
<style>
:root{--pbg:#f4f4f6;--pin:#17151b;--pmu:#5d5a66;--pli:#d9d6de;--pac:#1E7A3E;--pmf:#5a5a5a}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){--pbg:#141317;--pin:#eeeaf2;--pmu:#a9a4b3;--pli:#35323b;--pac:#6fd093;--pmf:#bdbdbd}}
:root[data-theme=dark]{--pbg:#141317;--pin:#eeeaf2;--pmu:#a9a4b3;--pli:#35323b;--pac:#6fd093;--pmf:#bdbdbd}
*{box-sizing:border-box}body{margin:0;background:var(--pbg);color:var(--pin);font:16px/1.5 system-ui,-apple-system,sans-serif;overflow-x:clip}
main{max-width:1500px;margin:0 auto;padding:24px 16px 60px}h1{font-size:clamp(28px,4vw,42px);line-height:1.05;margin:0 0 10px}
.lead{max-width:80ch;color:var(--pmu);margin:0 0 8px}.lead b{color:var(--pin)}
.sts{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:10px;margin:16px 0 8px}
.st input{position:absolute;opacity:0}.st span{display:block;border:2px solid var(--pli);border-radius:10px;padding:10px 12px;cursor:pointer;height:100%%}
.st input:checked+span{border-color:var(--pac);box-shadow:inset 0 0 0 1px var(--pac)}.st small{display:block;color:var(--pmu);font-size:13px;line-height:1.35;margin-top:2px}
.st i{display:flex;gap:4px;margin-top:8px}.st em{width:22px;height:22px;border-radius:4px;border:1px solid var(--pli)}
nav{display:flex;flex-wrap:wrap;gap:8px;margin:14px 0}nav a{color:var(--pac);text-decoration:none;border:1px solid var(--pli);border-radius:8px;padding:5px 10px;font-size:14px}
h2{font-size:24px;margin:34px 0 12px}.g{display:grid;grid-template-columns:repeat(auto-fill,248px);gap:18px}
figure{margin:0;position:relative}.fr{width:248px;height:537px;overflow:hidden;border-radius:12px;border:1px solid var(--pli)}.ph{zoom:.6359}
@media(max-width:560px){.g{grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}.fr{width:100%%;height:auto;aspect-ratio:390/844}.ph{zoom:.41}}
figure.marktfuehrer .fr{border:3px dashed var(--pmf)}figure.empfehlung .fr{border:3px solid var(--pac)}
.mk{display:block;font-size:13px;line-height:1.3;margin-bottom:6px;padding:4px 8px;border-radius:6px}.mk.marktfuehrer{background:var(--pmf);color:var(--pbg)}.mk.empfehlung{background:var(--pac);color:var(--pbg)}
figcaption{font-size:14px;margin-top:8px}figcaption p{color:var(--pmu);margin:4px 0 0;font-size:13px;line-height:1.4}.sc{display:block;font-size:12px;color:var(--pac)}
%s
</style></head><body><main>
<h1>Homevia: Entwürfe je Bildschirm (leicht und modern)</h1>
<p class=lead>VPN zur eigenen FRITZ!Box – Auto-Schutz in fremden WLANs, WLAN-Zeugnis, Tagebuch. <b>Grau gestrichelt „So macht es der Marktführer (NordVPN)“</b> = Nachzeichnung des Aufbaus nur zum Vergleich (eigene Farben, keine Logos, wird nie gebaut). <b>„Empfehlung“</b> = unser Platz 1: eigenständig, am leichtesten zu bedienen. Gebaut wird bis zur Abstimmung mit Claude und Astra mit der Empfehlung.</p>
<p class=lead><b>Grunddesign wählen</b> – ein Klick färbt alle Bildschirme um:</p>
<div class=sts>%s</div>
<nav>%s</nav>
%s
<p class=lead style="margin-top:40px">Alle Inhalte sind Beispiele. Quelle: Apps/Heimtunnel/entwuerfe (Zweig %s), Bewertung in bewertung.md.</p>
</main></body></html>""" % (fonts, "\n".join(rules), "".join(radios), "".join(nav), "".join(sec), ZWEIG)
open(os.path.join(HERE, "..", "auswahl.html"), "w").write(page)

for s in screens:
    print(s["key"], [len(v["html"].encode()) for v in s["varianten"]])
