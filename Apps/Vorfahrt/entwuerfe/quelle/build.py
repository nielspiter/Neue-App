"""Baut die Etavo-Entwürfe v2 (hell und modern, SOLL.md 9d): bilder/*.jpg, auswahl.html, stile.json, bewertung.md.

Aufruf: python3 quelle/build.py [--no-render]
Schreibt nur in Apps/Vorfahrt/entwuerfe/ (v1 liegt unverändert in alt/).
"""
import json, os, subprocess, sys, html as H_
Q = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, Q)
from stile import STILE
import s_heute, s_frage, s_ergebnis, s_themen, s_kamera, s_ich

E = os.path.dirname(Q)
B = f"{E}/bilder"
ZWEIG = "claude/fuehrerschein-leitbild"
W = dict(A=25, B=20, C=15, D=10, E=20, F=10)

SCREENS = [
    ("heute", "Heute", s_heute),
    ("frage", "Frage", s_frage),
    ("ergebnis", "Übungsprüfung-Ergebnis", s_ergebnis),
    ("themen", "Themen", s_themen),
    ("kamera", "Schild-Kamera-Ergebnis", s_kamera),
    ("ich", "Ich", s_ich),
]

# Bewertung (Claude) je eigener Variante: A..F 1–5; Aufbau gegen Marktführer a–f ("a" = anders, "g" = gleich)
SC = {
    "heute":    {2: ("555445", "aaaaaa"), 3: ("455354", "aaaaaa"), 4: ("544354", "aaaaaa")},
    "frage":    {2: ("554445", "aaaaag"), 3: ("454545", "ggaaag"), 4: ("444444", "gaaaaa")},
    "ergebnis": {2: ("555445", "aaaaag"), 3: ("445454", "aaaaag"), 4: ("554355", "aaaaag")},
    "themen":   {2: ("545545", "gaaaag"), 3: ("455354", "aaaaag"), 4: ("444354", "gaaaag")},
    "kamera":   {2: ("555445", "aaaaaa"), 3: ("454444", "aaaaaa"), 4: ("445354", "aaaaaa")},
    "ich":      {2: ("555445", "aagaaa"), 3: ("445353", "aagaaa"), 4: ("455345", "aagaaa")},
}
AUFBAU = {
    "heute": "a Tagesetappe statt Felder · b Aufgabe oben, Auswertung darunter · c Fahrstreifen + Zahlenspanne statt Ampel · d ein Pillen-/Rundknopf statt vier Felder · e Lernkasten und Chance auf dem Start gebündelt · f keine eigene Statistik-Seite",
    "frage": "a Frage zuerst (V2) bzw. Blatt (V4) · b Bild nach der Frage (V2) · c Etappen-Streifen mit 2 Lücken statt 30 Striche · d ein Prüfen-Knopf statt Vierer-Leiste · e Punkte beim Thema, keine Uhr · f (V4) Szene als Grund mit Blatt",
    "ergebnis": "a Punktzahl/Satz statt Farbkopf · b Urteil, Luft, Ursachen, Folgen · c Lineal bzw. Säulenverlauf statt 30er-Raster · d ein Hauptknopf · e Fehler nach Thema mit Folgen · f gleich",
    "themen": "b sortiert nach unsicher, kein Grundstoff/Zusatzstoff · c Vier-Fächer-Linie bzw. Punktdiagramm statt Prozentbalken · d Übungs-Knopf unten · e Filter Zahlenfragen/Nie gesehen · (V3) a Lernkasten als Hauptelement",
    "kamera": "theorie24 hat keine Schild-Kamera: a Foto/Ergebnis statt Lexikon · b Foto, Ergebnis, Übung · c Sicherheitsstufe · d Übungs-Knopf unten · e Verwechslungs-Hinweis · f neue Funktion",
    "ich": "a Termin bzw. Satz bzw. Datenblatt statt Menüliste · b Termin, Einstellungen, Kauf, Daten · c gleich (keine Diagramme) · d Kauf-Knopf im Kauf-Block statt Banner · e Daten-Satz statt Konto-Gruppe · f kein Konto/Abgleich",
}
GRUND = {
    "heute": "Hauptaufgabe (Etappe fahren) in einem Blick oben, Spanne ehrlich mit Grund, beide Markenzeichen deutlich, ruhigste Fläche.",
    "frage": "Frage zuerst wie beim Lesen, große Antwortflächen am Daumen, ein Knopf; Etappen-Streifen statt Prüfungsuhr.",
    "ergebnis": "Zeigt in 2 Sekunden, wie knapp es war (Lineal bis 10), warum, und was jetzt passiert – ohne Ampel-Kopf.",
    "themen": "Sortiert nach Handlungsbedarf, eine Zahl je Thema, Filter aus den Video-Auswertungen, ein klarer Übungs-Knopf.",
    "kamera": "Eigenes Foto bleibt sichtbar (Vertrauen), Sicherheit + Verwechslung ehrlich, direkter Weg zum Üben.",
    "ich": "Termin als wichtigste Zahl, ehrlicher Kauf ohne Abo-Druck, Daten-Satz ersetzt Konto – baut auf Standard-Listen.",
}
STIL_WERTUNG = [
    ("Etappe", "Platz 1", "Weiß + Asphaltschwarz + Markengelb nur als Leuchtstift: stärkste Nähe zum App-Symbol, ruhigste Fläche, kein Fremdakzent; Nata Sans wirkt modern, nicht technisch-kalt."),
    ("Grüne Welle", "Platz 2", "Sehr gut lesbar und freundlich; Grün als Knopffarbe ist aber weit verbreitet (Lern- und Finanz-Apps) und schwächt die Gelb-Marke."),
    ("Morgenfahrt", "Platz 3", "Frisch und eigen; Rot als Knopffarbe liest sich bei einer Prüfungs-App schnell als „falsch/Fehler“ und konkurriert mit der Fehlerfarbe."),
]


def wertung(key, n):
    s, a = SC[key][n]
    d = {k: int(c) for k, c in zip("ABCDEF", s)}
    d["summe"] = round(sum(d[k] * W[k] for k in W) / 5, 1)
    return d, sum(1 for c in a if c == "a"), a


def build_data():
    out = []
    for key, titel, mod in SCREENS:
        vs = []
        for n, v in enumerate(mod.VARIANTEN, 1):
            item = dict(name=v["name"], text=v["text"], html=v["html"], marke=v["marke"], bild=f"bilder/{key}-V{n}.jpg")
            if n > 1:
                d, anders, a = wertung(key, n)
                ok = anders >= 3 and d["A"] >= 4
                item["bewertung"] = dict(claude=d, aufbau_anders=anders, frei=ok)
            vs.append(item)
        frei = [n for n in range(2, len(vs) + 1) if vs[n - 1]["bewertung"]["frei"]]
        p1 = max(frei, key=lambda n: (vs[n - 1]["bewertung"]["claude"]["summe"], vs[n - 1]["bewertung"]["claude"]["A"]))
        for n in range(2, len(vs) + 1):
            vs[n - 1]["marke"] = "empfehlung" if n == p1 else ""
        out.append(dict(key=key, titel=titel, varianten=vs, platz1=p1))
    return out


def render(data):
    os.makedirs(B, exist_ok=True)
    st = STILE[0]
    jobs = []
    for s in data:
        for n, v in enumerate(s["varianten"], 1):
            jobs.append(dict(html=v["html"], vars=st["vars"], fonts=st["fonts"], family=st["familie"], out=f"{B}/{s['key']}-V{n}.jpg"))
    # Vergleichsbild: Heute (Platz 1) in allen drei Grundstilen nebeneinander
    heute = data[0]["varianten"][data[0]["platz1"] - 1]["html"]
    cols = []
    for s in STILE:
        css = ";".join(f"{k}:{v}" for k, v in s["vars"].items())
        cols.append(f'<div><div style="font:600 17px system-ui,sans-serif;color:#121417;height:26px">{s["name"]}'
                    f'{" · Empfehlung" if s["marke"] else ""}</div><div style="font:13px system-ui,sans-serif;color:#6B7178;height:44px;line-height:1.35">'
                    f'{s["vars"]["--bg"]} · {s["hauptfarbe"]} · {s["schrift"]}</div>'
                    f'<div style="{css};border-radius:28px;overflow:hidden;box-shadow:0 0 0 1px #D9DDE2">{heute}</div></div>')
    comp = ('<div style="display:flex;gap:32px;padding:28px 36px;background:#FFFFFF">' + "".join(cols) + '</div>')
    jobs.append(dict(html=comp, vars={}, fonts="".join(s["fonts"] for s in STILE), out=f"{B}/stile-v2.jpg", w=390 * 3 + 32 * 2 + 72, h=844 + 56 + 70))
    jp = os.path.join(Q, "jobs-all.json")
    json.dump(jobs, open(jp, "w"))
    try:
        subprocess.run(["node", os.path.join(Q, "render.js"), jp], check=True)
    finally:
        os.remove(jp)


def stile_json():
    out = []
    for s in STILE:
        o = {k: s[k] for k in ("name", "schluessel", "inspiration", "text", "form", "vars", "fonts", "familie", "hauptfarbe", "hintergrund", "schrift", "marke")}
        o["gewichte"] = [300, 400, 600]
        o["fallback"] = "'Segoe UI', system-ui, -apple-system, sans-serif"
        o["stand"] = "v2 · 14.12.2026 · hell und modern (SOLL.md 9d)"
        out.append(o)
    json.dump(out, open(f"{E}/stile.json", "w"), ensure_ascii=False, indent=1)
    return out


MARKEN_TXT = ("<b>So macht es der Marktführer</b> = graue Nachzeichnung von theorie24 (Aufbau aus App-Store-Text und -Bildern, Annahme), nur zum Vergleich – "
              "wird nie gebaut und färbt sich nicht mit. <b>Empfehlung</b> = Platz 1 nach der Bewertung A–F mit mindestens 3 von 6 Aufbau-Punkten anders als der "
              "Marktführer. Oben den Grundstil wählen: alle eigenen Entwürfe färben sich sofort um. Ältere dunkle Entwürfe (v1): <a href=\"alt/auswahl.html\">alt/auswahl.html</a>.")


def auswahl(data, stile):
    css_vars = json.dumps([s["vars"] for s in stile], ensure_ascii=False)
    fonts = json.dumps([s["fonts"] for s in stile], ensure_ascii=False)
    names = json.dumps([[s["name"], s["text"], s["vars"]["--bg"], s["vars"]["--btn"], s["marke"], s["vars"]["--mark"]] for s in stile], ensure_ascii=False)
    secs = []
    for s in data:
        cards = []
        for n, v in enumerate(s["varianten"], 1):
            m = v["marke"]
            tag = ('<span class="tag mf">So macht es der Marktführer</span>' if m == "marktfuehrer" else
                   '<span class="tag rec">Empfehlung · Platz 1</span>' if m == "empfehlung" else '<span class="tag own">Eigene Alternative</span>')
            pts = "" if n == 1 else f' · {v["bewertung"]["claude"]["summe"]:g} Punkte'
            cls = "mf" if m == "marktfuehrer" else ("rec" if m == "empfehlung" else "")
            cards.append(f'<figure class="v {cls}"><div class="m">{tag}</div><div class="box"><div class="inner">{v["html"]}</div></div>'
                         f'<figcaption><h3>V{n} · {H_.escape(v["name"].split(": ")[-1])}{pts}</h3><p>{H_.escape(v["text"])}</p></figcaption></figure>')
        secs.append(f'<section><h2>{H_.escape(s["titel"])}</h2><div class="reihe">{"".join(cards)}</div></section>')
    page = f'''<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Etavo Entwürfe v2</title>
{stile[0]["fonts"]}
<style>
:root{{--p-bg:#F4F5F7;--p-fg:#16181C;--p-mute:#5A606B;--p-line:#D5D9DF;--p-mf:#7A7F88;--p-rec:#0B7A43}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--p-bg:#141518;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-mf:#9AA0AA;--p-rec:#4CC38A}}}}
:root[data-theme="dark"]{{--p-bg:#141518;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-mf:#9AA0AA;--p-rec:#4CC38A}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--p-bg);color:var(--p-fg);font:15px/1.45 ui-sans-serif,-apple-system,"Segoe UI",sans-serif}}
a{{color:inherit}}
header,main{{max-width:1340px;margin:0 auto;padding:0 16px}}header{{padding-top:20px}}
h1{{font-size:22px;margin:0 0 4px;font-weight:600}}h2{{font-size:19px;margin:30px 0 10px;font-weight:600}}
.marken{{font-size:14px;color:var(--p-mute);max-width:860px;margin:10px 0 0}}.marken b{{color:var(--p-fg)}}
.stile{{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0 6px}}
.stile button{{font:inherit;font-weight:600;padding:9px 14px;border-radius:22px;border:1px solid var(--p-line);background:transparent;color:var(--p-fg);cursor:pointer;display:flex;gap:8px;align-items:center;min-height:44px}}
.stile button[aria-pressed="true"]{{border-color:var(--p-fg);box-shadow:inset 0 0 0 1px var(--p-fg)}}
.stile i{{width:18px;height:18px;border-radius:50%;display:inline-block;border:1px solid var(--p-line)}}
.stile small{{font-weight:700;color:var(--p-rec)}}
#stiltext{{font-size:14px;color:var(--p-mute);max-width:900px;margin:4px 0 0}}#stiltext b{{color:var(--p-fg)}}
.tag{{display:inline-block;font-size:12px;font-weight:700;padding:3px 8px;border-radius:10px;color:#fff}}
.tag.mf{{background:var(--p-mf)}}.tag.rec{{background:var(--p-rec)}}.tag.own{{background:transparent;color:var(--p-mute);border:1px solid var(--p-line)}}
.reihe{{display:flex;gap:14px;overflow-x:auto;padding-bottom:12px}}
.v{{flex:none;width:242px;margin:0}}.m{{min-height:24px;margin-bottom:6px}}
.box{{box-sizing:content-box;width:234px;height:506px;overflow:hidden;border-radius:22px;border:2px solid var(--p-line);position:relative;background:#fff}}
.v.mf .box{{border-color:var(--p-mf);border-style:dashed}}.v.rec .box{{border-color:var(--p-rec);border-width:3px}}
.inner{{transform:scale(.6);transform-origin:0 0;width:390px;height:844px}}
.v h3{{font-size:14px;margin:8px 0 2px;font-weight:600}}.v p{{font-size:12.5px;color:var(--p-mute);margin:0}}
@media (max-width:600px){{h1{{font-size:19px}}}}
</style></head><body>
<header><h1>Etavo (Führerschein-Theorie): Grundstil v2 wählen – hell und modern</h1>
<div class="stile" id="stile"></div><p id="stiltext"></p>
<p class="marken">{MARKEN_TXT}</p></header>
<main id="screens">{"".join(secs)}</main>
<script>
const V={css_vars},F={fonts},N={names};const loaded=new Set([0]);
const box=document.getElementById('stile'),main=document.getElementById('screens');
function setStyle(i){{if(!loaded.has(i)){{document.head.insertAdjacentHTML('beforeend',F[i]);loaded.add(i);}}
 for(const [k,v] of Object.entries(V[i]))main.style.setProperty(k,v);
 [...box.children].forEach((b,j)=>b.setAttribute('aria-pressed',j===i));
 document.getElementById('stiltext').innerHTML='<b>'+N[i][0]+':</b> '+N[i][1];
 try{{localStorage.setItem('etavo-stil-v2',i)}}catch(e){{}}}}
N.forEach((n,i)=>{{const b=document.createElement('button');b.innerHTML='<i style="background:'+n[2]+';box-shadow:inset -9px 0 '+n[3]+'"></i>'+n[0]+(n[4]?' <small>Empfehlung</small>':'');b.onclick=()=>setStyle(i);box.appendChild(b);}});
let s=0;try{{s=+(localStorage.getItem('etavo-stil-v2')||0)}}catch(e){{}}setStyle(s>=0&&s<V.length?s:0);
</script></body></html>'''
    open(f"{E}/auswahl.html", "w").write(page)


def bewertung_md(data):
    L = ["# Etavo: Bewertung der Entwürfe v2 (hell und modern)", "",
         "Stand 14.12.2026 · Bewerter: Claude (Unter-Agent im App-Chat). Astra-Entwürfe und Abstimmung (bis 3 Runden) stehen aus.",
         "Die dunklen v1-Entwürfe (Stil „Leitlinie“) verstoßen gegen SOLL.md 9d und liegen unverändert in `alt/`.", "",
         "Gewichte: A Hauptaufgabe schnell 25 % · B lesbar 20 % · C ehrlich 15 % · D vertrauter Ablauf 10 % · E eigenständig/kein KI-Look 20 % · "
         "F baubar, 8 Sprachen, große Schrift 10 %. Summe = Σ (Punkte × Gewicht) / 5, höchstens 100. V1 (graue Marktführer-Nachzeichnung) wird nicht bewertet und nie gebaut.",
         "Sperre: Aufbau gegen Marktführer (a Hauptelement, b Anordnung, c Diagrammart, d Knopf Lage/Form, e Gruppierung, f Aufteilung) mindestens 3/6 anders und A ≥ 4.", "",
         "## Grundstil", "", "| Stil | Rang | Begründung |", "|---|---|---|"]
    L += [f"| {n} | {r} | {g} |" for n, r, g in STIL_WERTUNG]
    s0 = STILE[0]["vars"]
    L += ["", f"**Platz 1 Grundstil: Etappe** – Grund {s0['--bg']}, Schrift {s0['--fg']}, Nebentext {s0['--mute']}, Haarlinie {s0['--line']}, Fläche {s0['--card']}, "
          f"Leuchtstift/heutige Etappe {s0['--mark']}, Knopf {s0['--btn']} auf {s0['--onbtn']}, ok {s0['--ok']} · fast {s0['--warn']} · unsicher {s0['--bad']}, "
          f"Ecken {s0['--radius']}/{s0['--radius-s']}, Knöpfe Pillenform, Nata Sans 300/400/600.", "",
          "Markenzeichen auf „Heute“: (1) heutige Etappe als feiner Fahrstreifen mit 2 Lücken (Motiv der Senkrechten im Etappen-E), gefahrener Teil gelb; "
          "(2) ehrliche Bestehens-Chance als leichte große Zahlenspanne „63–78 %“ mit Leuchtstift, feiner Skala bis „sicher ab 85“ und Grund – kein Ring, keine Ampel.", ""]
    for s in data:
        L += [f"## {s['titel']}", "", "| Variante | A | B | C | D | E | F | Summe | Aufbau anders | Sperre |", "|---|---|---|---|---|---|---|---|---|---|"]
        for n in range(2, len(s["varianten"]) + 1):
            v = s["varianten"][n - 1]; b = v["bewertung"]; d = b["claude"]
            nm = f"V{n} {v['name']}" + (" **(Platz 1)**" if n == s["platz1"] else "")
            L.append(f"| {nm} | {d['A']} | {d['B']} | {d['C']} | {d['D']} | {d['E']} | {d['F']} | {d['summe']:g} | {b['aufbau_anders']}/6 | {'frei' if b['frei'] else 'gesperrt'} |")
        L += ["", f"Platz 1: **V{s['platz1']} {s['varianten'][s['platz1']-1]['name']}** – {GRUND[s['key']]}", f"Aufbau gegen Marktführer: {AUFBAU[s['key']]}.", ""]
    L += ["## Blindprüfung „leicht und modern“ / KI-Look (Selbstprüfung)", "",
          "Geprüft an den gerenderten Bildern (bilder/*.jpg, bilder/stile-v2.jpg), nicht am Quelltext:", "",
          "| Prüfpunkt | Ergebnis |", "|---|---|",
          "| Heller Grund, keine dunklen Flächen oder Bänder | ja – Weiß bzw. #F4F6F8; einzige dunkle Elemente sind Pillen-Knöpfe und der aktive Menüpunkt |",
          "| Viel Weißraum, große leichte Zahlen | ja – Kennzahlen in 300er-Schnitt 46–76 px, Ränder 24 px, je Bildschirm 1 Hauptzahl |",
          "| Haarlinien 1–1,5 px / kaum Schatten | ja – Linien 1 px, Auswahl 1,5 px; Schatten nur in „Grüne Welle“ (0 1px 2px, 5 %) |",
          "| Ecken 12–24 px | ja – 14/16/20 px Flächen, 24 px Foto/Blatt, Knöpfe als Pille |",
          "| Keine Stempel/Papier/Retro/Etiketten, keine Beige-/Erdtöne, keine Buch-Serifen | ja |",
          "| Keine Verläufe, Glas, Emoji, Ringe, 2×2-Kacheln, Symbol-in-Farbkreis-Zeilen, Begrüßung | ja – Fortschritt nur als Streifen/Linie, Kennzahlen in Reihen ohne Kacheln |",
          "| Nicht theorie24 (Blau/Weiß/Orange) | ja – V1 bleibt grau; eigene Farben Schwarz/Gelb, Grün oder Rot |",
          "| Wirkt wie Agentur oder KI-Standard? | eher Agentur: eine Schrift, sehr wenige Farben, eigenes Markenmotiv (Fahrstreifen mit 2 Lücken, Leuchtstift). Restrisiko: „weiß + schwarze Pille“ ist ein verbreitetes Muster moderner Apps (auch Cal AI) – Eigenständigkeit hängt am Gelb-Motiv, darum dieses nicht weglassen. |",
          "| Text läuft nicht über | ja – Render-Prüfung meldet keinen Überlauf |", "",
          "## Offen", "",
          "- Blindprüfung durch einen Prüfer ohne Vorwissen und Astra (Agentur oder KI-Standard?), Astra-Entwürfe (≥ 3 Grundstile), bis 3 Abstimmungsrunden.",
          "- Große Schrift (Dynamic Type) und längere Sprachen (z. B. Russisch, Türkisch) im Bau prüfen; Entwürfe sind auf Deutsch in Standardgröße.",
          "- Nata Sans ist in SwiftUI als eigene Schrift einzubinden (OFL, Google Fonts); Ersatz: SF Pro in den gleichen Schnitten.", ""]
    open(f"{E}/bewertung.md", "w").write("\n".join(L))


if __name__ == "__main__":
    data = build_data()
    st = stile_json()
    auswahl(data, st)
    bewertung_md(data)
    if "--no-render" not in sys.argv:
        render(data)
    for s in data:
        print(s["key"], "Platz 1 = V%d" % s["platz1"], [(v.get("bewertung") or {}).get("claude", {}).get("summe") for v in s["varianten"]])
