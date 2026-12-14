"""Erzeugt entwuerfe.json, auswahl.html, Bilder-Aufträge.  Aufruf: python3 build.py [render]
Bewertung des zweiten Prüfers steht in pruefer.json (falls vorhanden)."""
import json, os, sys, random
import s1, s2, s3, s4, s5, s6, s7
from common import STILE

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HERE)
W = dict(A=.25, B=.20, C=.15, D=.10, E=.20, F=.10)

SCREENS = [
    ("start", "Start „Wochenblatt“", s1),
    ("plan", "Plan ansehen + Bewerben", s2),
    ("vorschlagen", "Vorschlagen (4 Tipps)", s3),
    ("treffen", "Treffen (Chat nur mit Termin)", s4),
    ("echtheit", "Echtheits-Prüfung per Selfie", s5),
    ("ich", "Ich / Profil", s6),
    ("bezahlen", "Bezahlseite", s7),
]
# Eigene Bewertung (Claude) je Variante 2–5: A B C D E F
CL = {
    "start": ["343523", [5, 4, 5, 4, 5, 4], [4, 3, 4, 4, 4, 2], [3, 4, 4, 3, 5, 3], [4, 4, 4, 4, 3, 4]],
    "plan": ["343513", [5, 5, 5, 4, 4, 4], [4, 4, 4, 5, 4, 3], [4, 4, 4, 4, 3, 4], [3, 4, 4, 3, 5, 3]],
    "vorschlagen": ["243513", [5, 4, 5, 4, 5, 3], [4, 4, 4, 5, 3, 5], [5, 4, 4, 4, 2, 4], [3, 4, 4, 3, 5, 3]],
    "treffen": ["443513", [5, 4, 5, 4, 4, 4], [4, 4, 4, 4, 4, 4], [4, 4, 4, 5, 3, 4], [3, 5, 5, 4, 3, 5]],
    "echtheit": ["442514", [4, 4, 5, 4, 5, 4], [4, 5, 3, 5, 3, 4], [4, 5, 5, 4, 3, 4], [3, 4, 4, 3, 4, 4]],
    "ich": ["342514", [5, 4, 5, 4, 4, 3], [4, 4, 5, 3, 4, 4], [3, 5, 5, 4, 3, 4], [4, 4, 4, 4, 3, 5]],
    "bezahlen": ["432514", [5, 4, 5, 5, 4, 4], [4, 4, 5, 4, 4, 4], [4, 5, 5, 4, 4, 4], [4, 4, 4, 3, 4, 4]],
}
# Abstand Platz 1 zum Marktführer (eigene Prüfung)
SICHT = {
    "Farbe": "anders (Flaschengrün + Leuchtmarker-Gelb auf kühlem Grau statt Rot/Pink auf Weiß und dunklen Fotoflächen)",
    "Schrift": "anders (Zeitungs-Antiqua DM Serif Display + Festbreiten-Uhrzeiten statt runder Systemschrift)",
    "Formen": "anders (0-px-Ecken, Haarlinien, Stempelrahmen statt runder Karten und Kreisknöpfe)",
    "Symbole": "anders (eigene Strichzeichen Blatt, Tasse, Ort, Stift; kein Flammen-, Herz-, Stern-, Blitz-Knopf)",
    "Startanordnung": "anders (Wochenprogramm mit Tages-Randspalte statt Vollbild-Foto-Stapel)",
    "Wortwahl": "anders (Wochenblatt, Pläne, Bewerbung, Vorschlagen, echt geprüft statt Match, Like, Wischen, Boost)",
}
AUFBAU = {
    "start": dict(a="anders (Plan statt Person)", b="anders (Liste nach Tagen statt Stapel)", c="anders (Tagesspalte/Stempel statt Fotobalken)", d="anders (Vorschlagen in der Leiste statt 5 runde Knöpfe)", e="anders (nach Tag gruppiert)", f="anders (Kopf + Liste + Leiste statt Vollbild-Karte)"),
    "plan": dict(a="anders (Uhrzeit/Plan statt Foto)", b="anders (Plan oben, Person eine Zeile)", c="anders (Haarlinien-Tabelle statt Pillen)", d="anders (ein breiter Knopf unten statt drei runde)", e="anders (Plan · Person · Satz)", f="anders (kein Vollbild-Foto)"),
    "vorschlagen": dict(a="anders (Lückensatz statt Match-Bildschirm)", b="anders", c="anders (Schritt-Leiste 1–4)", d="anders (eckiger Knopf unten statt Pillen)", e="anders", f="anders"),
    "treffen": dict(a="anders (nächstes Treffen statt Match-Reihe)", b="anders", c="anders (Ablaufzeit statt Fotoreihe)", d="anders (Linienleiste Teilen/Absagen/Melden)", e="anders (nach Treffen statt nach Person)", f="gleich (Liste mit Leiste unten)"),
    "echtheit": dict(a="anders (Ergebnis-Protokoll statt Werbe-Abbildung)", b="anders", c="anders (dreistufige Skala statt Haken)", d="gleich (breiter Knopf unten)", e="anders", f="anders"),
    "ich": dict(a="anders (Fotos + Sätze statt rundes Profilbild)", b="anders", c="anders (kein Vollständigkeits-Ring)", d="anders (keine drei Kreisknöpfe)", e="anders (Foto-Rat, Absicht, Sprache)", f="anders (keine Werbekarte)"),
    "bezahlen": dict(a="anders (Vergleichstabelle statt Karussell)", b="anders (Liste statt drei Kästen)", c="anders (Tabelle statt Prozent-Ersparnis)", d="gleich (breiter Knopf unten)", e="anders", f="anders (kein dunkler Kopf)"),
}
MARKEN = [
    "Wochenblatt-Kopf: Zeitungstitel mit Kalenderwoche und schrägem Kontingent-Stempel „noch 4 Bewerbungen“.",
    "Tages-Randspalte mit Leuchtmarker: Do · Fr · Sa · So links, Uhrzeit groß in Festbreite, Person nur als kleine Silhouette darunter.",
    "Eckiger grüner „Vorschlagen“-Block mitten in der Menüleiste (Stift statt Plus).",
]


def summe(b):
    return round(sum(W[k] * b[k] for k in W) / 5 * 100, 1)


def mk(sc):
    b = dict(zip("ABCDEF", sc)); b["summe"] = summe(b); return b


def load_pruefer():
    p = os.path.join(HERE, "pruefer.json")
    return json.load(open(p)) if os.path.exists(p) else {}


def build():
    PR = load_pruefer()
    emp = STILE[0]
    data = dict(id="partnersuche-entwuerfe", projekt="partnersuche", art="entscheidung",
                titel="Verabredet: Entwürfe Runde 1 – 5 Grundstile, 7 Bildschirme × 5 Varianten",
                text=("Partnersuche „erst der Plan, dann die Person“. Oben 5 eigene Grundstile zum Umschalten, darunter je Bildschirm 5 Varianten: "
                      "eine Nachzeichnung, wie es der Marktführer Tinder macht (nur zum Vergleich, wird nie gebaut), und 4 eigene, davon eine Empfehlung. "
                      "Bewertet von Claude und einem zweiten, unabhängigen Prüfer (Graustufen-Bilder, ohne Vorwissen); Platz 1 = höchster Mittelwert."),
                frage="Sollen wir die Empfehlungen (Stil „Programmheft“, Platz 1 je Bildschirm) bauen?",
                optionen=["Platz 1 bauen (Empfehlung)", "Anderen Entwurf wählen (bitte im Kommentar nennen)"], empfehlung=0, prio=3, status="offen",
                quelle="Apps/Verabredet/entwuerfe/auswahl.html", erstellt="2026-12-14T21:00:00Z", zweig="claude/partnersuche-leitbild",
                stile=[], bildschirme=[], abstand={})
    for s in STILE:
        data["stile"].append(dict(name=s["name"], inspiration=s["inspiration"], text=s["text"], warum=s["warum"], vars=s["vars"],
                                  fonts=f'<link href="https://fonts.googleapis.com/css2?{s["fonts"]}&display=swap" rel="stylesheet">',
                                  schriftpaar=s["schriftpaar"], formen=s["formen"], marke=s["marke"]))
    jobs = []
    for key, titel, mod in SCREENS:
        vs = mod.varianten()
        cl = CL[key]
        pr = PR.get(key, {})
        best = None
        for i, v in enumerate(vs):
            n = i + 1
            assert len(v["html"].encode()) <= 8192, (key, n, len(v["html"].encode()))
            assert "<script" not in v["html"]
            if v["marke"] == "marktfuehrer":
                c = mk([int(x) for x in cl[0]])
                v["bewertung"] = dict(claude=c, mittel=c["summe"], sperre="Nachzeichnung, wird nie gebaut")
            else:
                c = mk(cl[i])
                b = dict(claude=c)
                if str(n) in pr.get("bewertung", {}):
                    p = mk(pr["bewertung"][str(n)]); b["pruefer"] = p
                    b["mittel"] = round((c["summe"] + p["summe"]) / 2, 1)
                    b["blind"] = dict(zip(["ki_look", "kopie"], pr["blind"][str(n)]))
                else:
                    b["mittel"] = c["summe"]
                b.update({k: b["claude"][k] for k in "ABCDEF"}); b["summe"] = b["mittel"]
                v["bewertung"] = b
                if best is None or b["mittel"] > vs[best - 1]["bewertung"]["mittel"]:
                    best = n
            v["bild_repo"] = f"Apps/Verabredet/entwuerfe/bilder/{key}-{n}.png"
            v["zweig"] = "claude/partnersuche-leitbild"
            jobs.append(dict(out=os.path.join(OUT, "bilder", f"{key}-{n}.png"), vars=emp["vars"], fonts=emp["fonts"], html=v["html"]))
        emp_n = [i + 1 for i, v in enumerate(vs) if v["marke"] == "empfehlung"][0]
        sicht = dict(SICHT)
        ab = dict(sichtbar=sicht, sichtbar_anders=f'{sum(x.startswith("anders") for x in sicht.values())}/6',
                  aufbau=AUFBAU[key], aufbau_anders=f'{sum(x.startswith("anders") for x in AUFBAU[key].values())}/6',
                  platz1=best, empfehlung=emp_n, markenzeichen=MARKEN if key == "start" else None)
        if pr:
            ab["gegenprobe"] = pr.get("gegenprobe", {})
            ab["ki_look"] = pr.get("ki_look", "")
            ab["pruefer_beste"] = pr.get("beste")
            ab["pruefer_vorschlag"] = pr.get("vorschlag", "")
        else:
            ab["gegenprobe"] = "ausstehend"
        data["bildschirme"].append(dict(name=titel, key=key, varianten=vs, abstand=ab))
        data["abstand"][key] = ab
    data["abstand"]["markenzeichen"] = MARKEN
    json.dump(data, open(os.path.join(OUT, "entwuerfe.json"), "w"), ensure_ascii=False, indent=1)
    return data, jobs


def auswahl(d):
    import html as H
    st = d["stile"]
    links = "".join(f'<link href="https://fonts.googleapis.com/css2?{s["fonts"]}&display=swap" rel="stylesheet">' for s in STILE)
    def vs(v): return ";".join(f"{k}:{x}" for k, x in v.items())
    rules = "".join(f'body:has(#st{i}:checked) .ph{{{vs(s["vars"])}}}' for i, s in enumerate(st))
    radios = "".join(f'<input type="radio" name="st" id="st{i}" {"checked" if i == 0 else ""}>' for i in range(len(st)))
    cards = ""
    for i, s in enumerate(st):
        v = s["vars"]
        sw = "".join(f'<i style="background:{v[k]}"></i>' for k in ["--bg", "--card", "--ink", "--ac", "--ac2"])
        badge = '<span class="bx e">Empfehlung</span>' if s["marke"] == "empfehlung" else ""
        cards += (f'<label for="st{i}" class="gd"><span class="t"><b>{H.escape(s["name"])}</b>{badge}</span>'
                  f'<span class="pv" style="background:{v["--bg"]};color:{v["--ink"]};font-family:{H.escape(v["--font"], quote=True)}">'
                  f'<span style="font-family:{H.escape(v["--font-head"], quote=True)};font-size:20px">Sa 15:00</span><span class="sw">{sw}</span></span>'
                  f'<span class="art">{H.escape(s["schriftpaar"])} · {H.escape(s["formen"])}</span><span class="tx">{H.escape(s["inspiration"])}</span></label>')
    secs = ""
    for bi, b in enumerate(d["bildschirme"], 1):
        ab = b["abstand"]
        row = ""
        for n, v in enumerate(b["varianten"], 1):
            bw = v["bewertung"]
            cls = "v is-m" if v["marke"] == "marktfuehrer" else ("v is-e" if v["marke"] == "empfehlung" else "v")
            tag = ('<span class="bx m">Marktführer</span>' if v["marke"] == "marktfuehrer" else
                   '<span class="bx e">Empfehlung</span>' if v["marke"] == "empfehlung" else "")
            if n == ab["platz1"]:
                tag += '<span class="bx n">Platz 1</span>'
            if v["marke"] == "marktfuehrer":
                sc = f'nur Vergleich · {bw["sperre"]}'
            else:
                sc = f'Claude {bw["claude"]["summe"]:g}' + (f' · Prüfer {bw["pruefer"]["summe"]:g}' if "pruefer" in bw else " · Prüfer ausstehend") + f' · <b>Mittel {bw["mittel"]:g}</b>'
            row += (f'<div class="{cls}"><div class="vt">{tag}</div><h4>{n} · {H.escape(v["name"])}</h4><p>{H.escape(v["text"])}</p><p class="sc">{sc}</p>'
                    f'<div class="dev"><div class="ph">{v["html"]}</div></div></div>')
        an = f'Abstand Platz 1 zum Marktführer: sichtbar {ab["sichtbar_anders"]}, Aufbau {ab["aufbau_anders"]}.'
        secs += f'<section><h2>{bi} · {H.escape(b["name"])}</h2><p class="hint">{an}</p><div class="vrow">{row}</div></section>'
    marks = "".join(f"<li>{H.escape(m)}</li>" for m in MARKEN)
    page = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Verabredet Entwürfe</title>{links}
<style>:root{{--pbg:#F4F4F2;--pcard:#FFFFFF;--pink:#17181A;--psub:#5C5F66;--pline:#D9DADD;--pacc:#0B6E4F;--pmark:#B3261E;--pbez:#111}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--pbg:#121314;--pcard:#1C1D1F;--pink:#EEEEEC;--psub:#A3A6AD;--pline:#303236;--pacc:#5FC79E;--pmark:#FF8A80;--pbez:#000}}}}
:root[data-theme="dark"]{{--pbg:#121314;--pcard:#1C1D1F;--pink:#EEEEEC;--psub:#A3A6AD;--pline:#303236;--pacc:#5FC79E;--pmark:#FF8A80;--pbez:#000}}
*{{box-sizing:border-box}}html,body{{margin:0;overflow-x:hidden}}body{{background:var(--pbg);color:var(--pink);font:15px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;padding:20px 16px 60px}}
.wrap{{max-width:1400px;margin:0 auto}}h1{{font-size:28px;line-height:1.2;margin:0 0 6px}}h2{{font-size:21px;margin:0 0 4px}}.lead{{color:var(--psub);max-width:820px;margin:0 0 8px}}
input[name=st]{{position:absolute;opacity:0;pointer-events:none}}
.gds{{display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;margin-top:12px}}
.gd{{display:flex;flex-direction:column;gap:8px;background:var(--pcard);border:1px solid var(--pline);border-radius:12px;padding:12px;cursor:pointer}}
{"".join(f"body:has(#st{i}:checked) label[for=st{i}]{{border-color:var(--pacc);box-shadow:0 0 0 2px var(--pacc)}}" for i in range(len(st)))}
.gd .t{{display:flex;gap:8px;align-items:center}}.gd .pv{{display:flex;justify-content:space-between;align-items:center;padding:10px;border-radius:6px}}.gd .sw{{display:flex;gap:3px}}.gd .sw i{{width:16px;height:16px;border:1px solid rgba(127,127,127,.5)}}
.gd .art,.gd .tx{{font-size:12.5px;color:var(--psub)}}
.bx{{display:inline-block;font-size:11px;font-weight:800;letter-spacing:.04em;text-transform:uppercase;padding:2px 8px;border-radius:6px}}.bx.e{{background:var(--pacc);color:var(--pcard)}}.bx.m{{color:var(--pmark);border:1.5px solid var(--pmark)}}.bx.n{{background:var(--pline);color:var(--pink)}}
section{{margin-top:34px}}.hint{{font-size:13px;color:var(--psub);margin:0}}
.vrow{{display:flex;gap:14px;overflow-x:auto;padding:10px 2px 14px}}
.v{{flex:0 0 268px;display:flex;flex-direction:column;gap:6px;background:var(--pcard);border:1px solid var(--pline);border-radius:14px;padding:12px}}
.v.is-e{{border-color:var(--pacc);box-shadow:0 0 0 2px var(--pacc)}}.v.is-m{{border-style:dashed;border-color:var(--pmark)}}
.v .vt{{display:flex;gap:6px;min-height:20px}}.v h4{{margin:0;font-size:15px;line-height:1.3}}.v p{{margin:0;font-size:13px;line-height:1.45;color:var(--psub)}}.v p.sc{{color:var(--pink)}}
.dev{{margin-top:auto;width:244px;height:514px;padding:6px;overflow:hidden;background:var(--pbez);border-radius:30px;align-self:center;flex:none}}
.dev .ph{{width:390px;height:844px;transform:scale(.594);transform-origin:0 0;border-radius:40px;overflow:hidden}}
.ph{{{vs(st[0]["vars"])}}}{rules}
footer{{margin-top:40px;font-size:13px;color:var(--psub);max-width:820px}}</style></head><body>{radios}<div class="wrap">
<h1>Verabredet · Entwürfe Runde 1</h1><p class="lead">Partnersuche „erst der Plan, dann die Person“. Oben einen Grundstil antippen – alle Bildschirme färben sich um. Je Bildschirm: 1 Nachzeichnung des Marktführers (wird nie gebaut) und 4 eigene Varianten. Beispielinhalte erfunden, Personen nur als Silhouetten.</p>
<h2 style="margin-top:20px">Grundstile</h2><div class="gds">{cards}</div>
<h2 style="margin-top:24px">Markenzeichen</h2><ul class="lead">{marks}</ul>
{secs}<footer>Erzeugt von <code>gen/build.py</code>. Bewertung: <code>bewertung.md</code>. Bilder im empfohlenen Stil: <code>bilder/</code>.</footer></div></body></html>'''
    open(os.path.join(OUT, "auswahl.html"), "w").write(page)


def bewertung_md(d):
    PR = load_pruefer()
    L = ["# Verabredet · Bewertung Entwürfe Runde 1", "",
         "Stand 14.12.2026. Gewichte: A Hauptaufgabe schnell 25 %, B lesbar 20 %, C ehrlich 15 %, D vertrauter Ablauf 10 %, E eigenständig/kein KI-Look 20 %, F baubar/8 Sprachen/große Schrift 10 %. "
         "Punkte 1–5, Summe = gewichteter Schnitt ÷ 5 × 100. Marktführer-Nachzeichnungen werden nur zum Vergleich bewertet und nie gebaut.", "",
         "Bewerter 1: Claude (Ersteller). Bewerter 2: unabhängiger Unter-Agent ohne Vorwissen, nur Graustufen-Bilder (zufällige Buchstaben W–Z, Marktführer als M) und die Regeln. "
         + (("Ergebnis eingearbeitet (Gesamturteil: " + PR["gesamt"]["ki_look"] + ", " + PR["gesamt"]["kopie"] + "; " + PR["gesamt"]["satz"] + ")") if PR else "**Ergebnis steht noch aus** (die Prüf-Sitzung wurde angelegt, ihr Start aber wegen eines Sitzungs-Limits verschoben); bis dahin zählt nur Bewerter 1."), ""]
    for b in d["bildschirme"]:
        ab = b["abstand"]
        L += [f"## {b['name']}", "", "| Nr | Variante | Marke | A | B | C | D | E | F | Claude | Prüfer | Mittel |", "|---|---|---|---|---|---|---|---|---|---|---|---|"]
        for n, v in enumerate(b["varianten"], 1):
            bw = v["bewertung"]; c = bw["claude"]
            p = bw.get("pruefer", {}).get("summe", "–")
            L.append(f"| {n} | {v['name']} | {v['marke'] or '–'} | {c['A']} | {c['B']} | {c['C']} | {c['D']} | {c['E']} | {c['F']} | {c['summe']:g} | {p} | {bw['mittel']:g} |")
        L += ["", f"**Platz 1: Variante {ab['platz1']}** (Empfehlung: {ab['empfehlung']}). Abstand zum Marktführer: sichtbar {ab['sichtbar_anders']} anders, Aufbau {ab['aufbau_anders']} anders "
              f"({', '.join(f'{k} {v.split(' ')[0]}' for k, v in ab['aufbau'].items())}).", ""]
        if isinstance(ab.get("gegenprobe"), dict) and ab["gegenprobe"]:
            g = ab["gegenprobe"]
            bl = "; ".join(f"{n}: {v['bewertung']['blind']['ki_look']} / {v['bewertung']['blind']['kopie']}" for n, v in enumerate(b["varianten"], 1) if "blind" in v["bewertung"])
            L += [f"Blindprüfung (Prüfer, Platz 1): {g.get('urteil', '')}; KI-Look: {ab.get('ki_look', '')}; beste laut Prüfer: {ab.get('pruefer_beste')}; Prüfer zählt sichtbar {g.get('pruefer_sichtbar_anders')} und Aufbau {g.get('pruefer_aufbau_anders')} anders. {g.get('begruendung', '')}",
                  f"Blindfragen je Variante (KI-Standard oder Agentur / Kopie oder andere App): {bl}.",
                  f"Vorschlag des Prüfers: {ab.get('pruefer_vorschlag', '')}", ""]
    L += ["## Sichtbare Punkte Platz 1 gegen Marktführer (alle Bildschirme gleich)", ""] + [f"- {k}: {v}" for k, v in SICHT.items()]
    L += ["", "## Markenzeichen auf dem Start", ""] + [f"- {m}" for m in MARKEN]
    L += ["", "## Kein-KI-Look-Prüfung (eigene)", "",
          "- Keine runden Schattenkarten: alle eigenen Varianten nutzen Linien, 0–6 px Ecken (je Stil) und keine weichen Schatten.",
          "- Kein 2×2-Kachelraster, keine Symbole in Farbkreisen, kein Fortschrittsring (der Ring steht nur in der Marktführer-Nachzeichnung „Ich“), keine Verläufe, keine Emoji.",
          "- Bewusste Ungleichheit: Uhrzeit 50 px, Plan-Titel 21–31 px, Person 13 px; drei Schriftrollen (Titel-Antiqua, Text-Grotesk, Festbreiten-Ziffern).",
          "- Eigene Strich-Symbole (Blatt mit Nadel, Tasse, Ort, Stift, Schild, Flagge) als inline-SVG.",
          "- Seiten mit verschiedenem Aufbau: Programmspalte, Aushang + Satz, Lückensatz, Treffen-Kopf + Gespräch, Prüfprotokoll, Steckbrief, Vergleichstabelle."]
    open(os.path.join(OUT, "bewertung.md"), "w").write("\n".join(L) + "\n")


def readme(d):
    L = ["# Verabredet: Entwürfe – Grundstile und Varianten je Bildschirm", "",
         "Stand 14.12.2026 · Runde 1. `auswahl.html` öffnen (eine Datei, ohne Script): oben einen der 5 Grundstile antippen, alle Handy-Ansichten färben sich über CSS-Variablen um. "
         "Darunter 7 Bildschirme mit je 5 Varianten: (1) Nachzeichnung, wie es der Marktführer Tinder macht (nur Vergleich, Fotos als graue Flächen, ohne Logo, wird nie gebaut), (2–5) eigene Varianten. "
         "Beispielinhalte erfunden (Wien/Berlin), Personen nur als Silhouetten.", "",
         "Dateien: `entwuerfe.json` (Entwurfs-Frage `partnersuche-entwuerfe`, Stile, Bildschirme, Varianten-HTML, Bewertung, Abstand), `auswahl.html`, `bewertung.md`, "
         "`bilder/<bildschirm>-<n>.png` (jede Variante im empfohlenen Stil, 390×844), `gen/` (Erzeugung: `python3 gen/build.py`, Bilder mit `node gen/render.js`).", "",
         "Regeln je Variante: statisches HTML 390×844, kein Script, höchstens 8 KB, Farben/Schriften/Ecken nur über `--bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num`.", "",
         "## Grundstile", ""]
    for s in d["stile"]:
        v = s["vars"]
        L += [f"### {s['name']}" + (" · **Empfehlung**" if s["marke"] == "empfehlung" else ""), "",
              f"Inspiration: {s['inspiration']}. Schriften: {s['schriftpaar']}. Formen: {s['formen']}.", "", s["text"], "", f"Warum: {s['warum']}", "",
              "| bg | card | ink | sub | line | hair | ac | onac | ac2 | warn | ok | tint | radius |", "|---|---|---|---|---|---|---|---|---|---|---|---|---|",
              "| " + " | ".join(f"`{v[k]}`" for k in ["--bg", "--card", "--ink", "--sub", "--line", "--hair", "--ac", "--onac", "--ac2", "--warn", "--ok", "--tint", "--radius"]) + " |", ""]
    L += ["## Bildschirme (Variante 1 = Marktführer-Nachzeichnung)", ""]
    for i, b in enumerate(d["bildschirme"], 1):
        L += [f"### {i} · {b['name']}", ""]
        for n, v in enumerate(b["varianten"], 1):
            mark = " **(Marktführer)**" if v["marke"] == "marktfuehrer" else (" **(Empfehlung)**" if v["marke"] == "empfehlung" else "")
            p1 = " · Platz 1" if n == b["abstand"]["platz1"] else ""
            L.append(f"{n}. {v['name']}{mark}{p1} – {v['text']} (Mittel {v['bewertung']['mittel']:g}) · `bilder/{b['key']}-{n}.png`")
        L.append("")
    open(os.path.join(OUT, "README.md"), "w").write("\n".join(L) + "\n")


def alles():
    d, jobs = build(); auswahl(d); bewertung_md(d); readme(d); return d, jobs


if __name__ == "__main__":
    d, jobs = alles()
    os.makedirs(os.path.join(OUT, "bilder"), exist_ok=True)
    json.dump(jobs, open("/tmp/claude-0/s/360255441233/scratchpad/jobs_all.json", "w"))
    for b in d["bildschirme"]:
        print(b["key"], [(v["bewertung"].get("mittel")) for v in b["varianten"]], "platz1", b["abstand"]["platz1"])
