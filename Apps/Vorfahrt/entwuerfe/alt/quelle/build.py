"""Baut alle Liefergegenstände der Vorfahrt-Entwürfe."""
import json, os, subprocess, sys, html as H_
sys.path.insert(0, os.path.dirname(__file__))
from stile import STILE
import s_heute, s_frage, s_ergebnis, s_themen, s_kamera, s_ich

APP = "/home/user/Neue-App"
E = f"{APP}/Apps/Vorfahrt/entwuerfe/alt"  # v1 liegt seit v2 in alt/
B = f"{E}/bilder"
M = f"{APP}/docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf"
K = "/tmp/claude-0/s/442136702967/scratchpad/k/koordination/projektseite/fragen/fuehrerschein-entwuerfe.json"
ZWEIG = "claude/fuehrerschein-leitbild"
W = dict(A=25, B=20, C=15, D=10, E=20, F=10)

SCREENS = [
    ("heute", "Heute", s_heute),
    ("frage", "Frage", s_frage),
    ("ergebnis", "Übungsprüfung-Ergebnis", s_ergebnis),
    ("themen", "Themen / Lernkasten-Strecke", s_themen),
    ("kamera", "Schild-Kamera-Ergebnis", s_kamera),
    ("ich", "Ich", s_ich),
]

# Bewertung (Claude, App-Chat) je eigener Variante: A..F 1–5; Aufbau-Abstand a–f (True = anders)
SC = {
    "heute": {2: ("545454", "aaaaaa"), 3: ("444353", "aaaaaa"), 4: ("543344", "aaaaaa"), 5: ("444343", "aaaaaa")},
    "frage": {2: ("554545", "ggaaag"), 3: ("444444", "gaaaag"), 4: ("454435", "gaaaag"), 5: ("444343", "gaaaag")},
    "ergebnis": {2: ("545454", "aaaaag"), 3: ("445344", "aaaaag"), 4: ("444444", "aaggag"), 5: ("444443", "aagaag")},
    "themen": {2: ("544454", "gaaaag"), 3: ("444353", "aaaaaa"), 4: ("435342", "aaaaag"), 5: ("444434", "gaaaag")},
    "kamera": {2: ("545444", "aaaaaa"), 3: ("544444", "aaaaaa"), 4: ("445353", "aaaaaa"), 5: ("444344", "aaaaaa")},
    "ich": {2: ("545444", "aagaaa"), 3: ("445344", "aagaaa"), 4: ("445352", "aagaaa"), 5: ("445344", "aagaaa")},
}
AUFBAU_GRUND = {
    "heute": "a Etappe statt Felder · b Aufgabe oben, Auswertung unten · c Fahrbahn + Spanne statt Ampel · d ein breiter Startknopf statt vier Felder · e Statistik auf Start zusammengefasst · f Statistik-Seite entfällt",
    "frage": "a/b gleich (Bild, Frage, Antworten – Ablauf der echten Prüfung) · c Fehlerpunkte als Warndreieck, Etappen-Strich · d ein breiter Prüfen-Knopf statt Viererleiste · e Thema + Hinweis „mehrere möglich“, keine Uhr · f gleich",
    "ergebnis": "a Lineal statt 30er-Raster · b Urteil, Abstand zur Grenze, Ursachen, Folgen · c Punkte bis zur Grenze statt grün/rot-Felder · d ein Hauptknopf + Textknopf · e was jetzt passiert (Lernkasten, Spanne) · f gleich",
    "themen": "a gleich (Liste der Themen) · b sortiert nach unsicher, kein Grundstoff/Zusatzstoff-Umschalter · c Vier-Fächer-Fahrbahn statt Prozentbalken · d Knopf „96 unsichere üben“ unten · e Fächer je Thema · f gleich",
    "kamera": "theorie24 hat keine Schild-Kamera: a Foto statt Lexikon · b Foto, Ergebnis, Übung · c Sicherheitsstufe · d Übungs-Knopf unten · e Verwechslungs-Warnung · f neue Funktion",
    "ich": "a Termin groß statt Menüliste · b Termin, Einstellungen, Kauf, Daten · c gleich (keine Diagramme) · d Kauf-Knopf im Kauf-Block statt Banner · e Daten-Satz statt Konto-Gruppe · f kein Konto/Abgleich",
}


def wertung(key, n):
    s, a = SC[key][n]
    d = {k: int(c) for k, c in zip("ABCDEF", s)}
    d["summe"] = round(sum(d[k] * W[k] for k in W) / 5, 1)
    anders = sum(1 for c in a if c == "a")
    return d, anders, a


def sperre(d, anders):
    g = []
    if anders < 3:
        g.append(f"Aufbau nur {anders}/6 anders")
    if d["A"] < 4:
        g.append("A unter 4")
    return "gesperrt: " + ", ".join(g) if g else "frei (sichtbar 6/6, Aufbau %d/6)" % anders


def build_data():
    out = []
    for key, titel, mod in SCREENS:
        vs = []
        for n, v in enumerate(mod.VARIANTEN, 1):
            size = len(v["html"].encode())
            assert size <= 8192, (key, n, size)
            item = dict(name=v["name"], text=v["text"], html=v["html"], marke=v["marke"],
                        bild_repo=f"Apps/Vorfahrt/entwuerfe/alt/bilder/{key}-V{n}.jpg", zweig=ZWEIG)
            if n > 1:
                d, anders, a = wertung(key, n)
                item["bewertung"] = dict(claude=d, pruefer=None, astra=None, aufbau_anders=anders, sperre=sperre(d, anders))
            else:
                item["bewertung"] = dict(hinweis="Marktführer-Nachzeichnung, wird nie gebaut, nicht bewertet")
            vs.append(item)
        eig = [(n, vs[n - 1]["bewertung"]["claude"]["summe"]) for n in range(2, 6)]
        p1 = max(eig, key=lambda x: (x[1], vs[x[0] - 1]["bewertung"]["claude"]["A"]))[0]
        for n in range(2, 6):
            vs[n - 1]["marke"] = "empfehlung" if n == p1 else ""
        out.append(dict(key=key, titel=titel, varianten=vs, platz1=p1))
    return out


def render(data):
    os.makedirs(B, exist_ok=True); os.makedirs(M, exist_ok=True)
    st = STILE[0]
    jobs = []
    for i, s in enumerate(data, 1):
        for n, v in enumerate(s["varianten"], 1):
            jobs.append(dict(html=v["html"], vars=st["vars"], fonts=st["fonts"], out=f"{B}/{s['key']}-V{n}.jpg"))
        jobs.append(dict(html=s["varianten"][0]["html"], vars=st["vars"], fonts=st["fonts"], out=f"{M}/m-{i}.jpg", gray=True))
    jp = os.path.join(os.path.dirname(__file__), "jobs-all.json")
    json.dump(jobs, open(jp, "w"))
    subprocess.run(["node", os.path.join(os.path.dirname(__file__), "render.js"), jp], check=True)


def stile_json():
    out = []
    for s in STILE:
        out.append({k: s[k] for k in ("name", "inspiration", "text", "form", "vars", "fonts", "hauptfarbe", "hintergrund", "schrift", "marke")})
    for o in out:
        o["gegenprobe"] = "ausstehend (Astra-Abstimmung, Nachtrag 17:45/18:35)"
    json.dump(out, open(f"{E}/stile.json", "w"), ensure_ascii=False, indent=1)
    return out


MARKEN_TXT = ("<b>So macht es der Marktführer</b> = möglichst genaue Nachzeichnung von theorie24 „Führerschein 2026“ (Aufbau aus App-Store-Text und -Bildern, "
              "Annahme), nur zum Vergleich – wird nie gebaut. <b>Empfehlung</b> = Platz 1 nach der festen Bewertung (A–F) mit Mindestabstand zum Marktführer; "
              "damit wird gebaut. Die übrigen drei sind eigene Alternativen. Oben den Grundstil wählen: alle Bildschirme färben sich sofort um.")


def auswahl(data, stile):
    css_vars = json.dumps([s["vars"] for s in stile], ensure_ascii=False)
    fonts = json.dumps([s["fonts"] for s in stile], ensure_ascii=False)
    names = json.dumps([[s["name"], s["text"], s["vars"]["--bg"], s["vars"]["--ac"], s["marke"]] for s in stile], ensure_ascii=False)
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
<title>Vorfahrt Entwürfe</title>
{stile[0]["fonts"]}
<style>
:root{{--p-bg:#ECEDEF;--p-fg:#16181C;--p-mute:#555B66;--p-line:#C4C8CF;--p-mf:#6B6F78;--p-rec:#0B7A43}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--p-bg:#141518;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-mf:#9AA0AA;--p-rec:#4CC38A}}}}
:root[data-theme="dark"]{{--p-bg:#141518;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-mf:#9AA0AA;--p-rec:#4CC38A}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--p-bg);color:var(--p-fg);font:15px/1.45 ui-sans-serif,-apple-system,"Segoe UI",sans-serif}}
header,main{{max-width:1340px;margin:0 auto;padding:0 16px}}header{{padding-top:20px}}
h1{{font-size:22px;margin:0 0 4px}}h2{{font-size:19px;margin:30px 0 10px}}
.marken{{font-size:14px;color:var(--p-mute);max-width:860px;margin:10px 0 0}}.marken b{{color:var(--p-fg)}}
.stile{{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0 6px}}
.stile button{{font:inherit;font-weight:600;padding:9px 14px;border-radius:8px;border:2px solid var(--p-line);background:transparent;color:var(--p-fg);cursor:pointer;display:flex;gap:8px;align-items:center;min-height:44px}}
.stile button[aria-pressed="true"]{{border-color:var(--p-fg)}}
.stile i{{width:18px;height:18px;border-radius:4px;display:inline-block;border:1px solid var(--p-line)}}
.stile small{{font-weight:700;color:var(--p-rec)}}
#stiltext{{font-size:14px;color:var(--p-mute);max-width:900px;margin:4px 0 0}}#stiltext b{{color:var(--p-fg)}}
.tag{{display:inline-block;font-size:12px;font-weight:700;padding:3px 8px;border-radius:4px;color:#fff}}
.tag.mf{{background:var(--p-mf)}}.tag.rec{{background:var(--p-rec)}}.tag.own{{background:transparent;color:var(--p-mute);border:1px solid var(--p-line)}}
.reihe{{display:flex;gap:14px;overflow-x:auto;padding-bottom:12px}}
.v{{flex:none;width:242px;margin:0}}.m{{min-height:24px;margin-bottom:6px}}
.box{{box-sizing:content-box;width:234px;height:506px;overflow:hidden;border-radius:18px;border:3px solid var(--p-line);position:relative}}
.v.mf .box{{border-color:var(--p-mf);border-style:dashed}}.v.rec .box{{border-color:var(--p-rec);border-width:4px}}
.inner{{transform:scale(.6);transform-origin:0 0;width:390px;height:844px}}
.v h3{{font-size:14px;margin:8px 0 2px}}.v p{{font-size:12.5px;color:var(--p-mute);margin:0}}
@media (max-width:600px){{h1{{font-size:19px}}}}
</style></head><body>
<header><h1>Vorfahrt (Führerschein-Theorie): Grunddesign wählen</h1>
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
 try{{localStorage.setItem('vorfahrt-stil',i)}}catch(e){{}}}}
N.forEach((n,i)=>{{const b=document.createElement('button');b.innerHTML='<i style="background:'+n[2]+';box-shadow:inset -9px 0 '+n[3]+'"></i>'+n[0]+(n[4]?' <small>Empfehlung</small>':'');b.onclick=()=>setStyle(i);box.appendChild(b);}});
let s=0;try{{s=+(localStorage.getItem('vorfahrt-stil')||0)}}catch(e){{}}setStyle(s>=0&&s<V.length?s:0);
</script></body></html>'''
    open(f"{E}/auswahl.html", "w").write(page)


def frage(data, stile):
    bild = []
    abst_bs = []
    for s in data:
        a = SC[s["key"]][s["platz1"]][1]
        abst_bs.append(dict(bildschirm=s["titel"], platz1=f'V{s["platz1"]} {s["varianten"][s["platz1"]-1]["name"]}',
                            aufbau={k: ("anders" if c == "a" else "gleich") for k, c in zip("abcdef", a)},
                            aufbau_anders=f'{a.count("a")}/6', begruendung=AUFBAU_GRUND[s["key"]], gegenprobe="ausstehend (Astra-Abstimmung)"))
        bild.append(dict(titel=s["titel"], varianten=s["varianten"],
                         platz1=s["platz1"] - 1))
    d = dict(
        id="fuehrerschein-entwuerfe", projekt="fuehrerschein", art="auswahl",
        titel="Vorfahrt (Führerschein-Theorie): Grundstil und Variante je Bildschirm",
        frage="Vorfahrt (Führerschein-Theorie): Welcher Grundstil und welche Variante je Bildschirm? Oben den Stil wählen – alle Bildschirme färben sich sofort um.",
        text=("5 eigene Grundstile aus der Welt der Straße (Leitlinie, Ortstafel, Karteikasten, Ampelnacht, Zebrastreifen), je Bildschirm 5 Varianten: eine davon "
              "„So macht es der Marktführer“ (Nachzeichnung theorie24, wird nie gebaut), vier eigene, davon eine Empfehlung. "
              "Platz 1 wird nach der Abstimmung mit Astra ohne Rückfrage gebaut; alle anderen Entwürfe bleiben erhalten und austauschbar."),
        warum=("Nur zum Ansehen und bei Bedarf Umwählen. Platz 1 wird nach der Abstimmung mit Astra ohne Rückfrage gebaut (Nachtrag 18:15 A / 18:35). "
               "Bewertung bisher nur durch den App-Chat; Zweitprüfer und Astra stehen aus."),
        stile=stile, bildschirme=bild,
        abstand=dict(
            sichtbar=dict(farbwelt="anders (Asphalt-Dunkelgrau mit Signalgelb statt Blau/Weiß/Orange-Rot)",
                          schrift="anders (Oswald + Nunito Sans statt Systemschrift)",
                          formen="anders (2-px-Kanten, gestrichelte Leitlinien, Haltelinien, keine Karten mit Schatten)",
                          symbole="anders (Verkehrszeichen-Formen Raute/Quadrat/Achteck/Dreieck/Kreis statt Standard-Symbole)",
                          startanordnung="anders (Tagesetappe + Fahrbahn-Strecke + Spanne statt Ampel + große Felder)",
                          wortwahl="anders (Etappe, Strecke, Fächer, „Etappe fahren“, Heute/Themen/Prüfung/Schilder/Ich statt Start/Lernen/Statistik/Mehr)"),
            sichtbar_anders="6/6", bildschirme=abst_bs,
            markenzeichen=["Tagesetappe groß oben: „Etappe 12 · 18 Fragen · davon 6 Wiederholungen“ mit einem breiten Knopf „Etappe fahren“",
                           "Lernkasten als Fahrbahn mit vier Abschnitten (neu 412 · unsicher 96 · fast 188 · sicher 431) und Prüfungsreife als Spanne „63–78 %“ mit Grund statt Ampel"],
            gegenprobe_gesamt="ausstehend (Graustufen-Bilder des Marktführers liegen in docs/qualitaet/gegenlesen/eingabe/design-fuehrerschein-entwurf/m-1…m-6.jpg)",
            ki_look="Selbstprüfung: keine Ringe, keine 2×2-Kacheln, keine Symbol-Kreise vor Zeilen, keine Begrüßung, keine Emoji, keine Verläufe; Blindprüfung ausstehend"),
        optionen=["Platz 1 bauen (Empfehlung)", "Anderen Entwurf wählen (bitte im Kommentar nennen, z. B. „Stil Ortstafel, Heute V3“)", "Ich schaue es mir später an"],
        empfehlung=0, prio=3, status="offen",
        quelle="Apps/Vorfahrt/entwuerfe/auswahl.html (Zweig claude/fuehrerschein-leitbild)",
        zweig=ZWEIG, erstellt="2026-12-14T19:30:00Z",
        bewertung_datei="Apps/Vorfahrt/entwuerfe/bewertung.md (Zweig claude/fuehrerschein-leitbild)",
    )
    json.dump(d, open(K, "w"), ensure_ascii=False, indent=1)


def bewertung_md(data):
    L = ["# Vorfahrt: Bewertung der Entwürfe", "",
         "Stand 14.12.2026 · Bewerter: App-Chat (Claude). Zweitprüfer ohne Vorwissen und Astra (Nachtrag 17:45/18:35) stehen aus.",
         "Gewichte (Nachtrag 17:15): A Hauptaufgabe schnell 25 % · B lesbar 20 % · C ehrlich 15 % · D vertrauter Ablauf 10 % · E eigenständig/kein KI-Look 20 % · F baubar 10 %.",
         "Summe = Σ (Punkte × Gewicht) / 5, höchstens 100. Die Marktführer-Nachzeichnung (V1) wird nicht bewertet und nie gebaut.", "",
         "## Sperrregel (17:15 / 17:30)", "",
         "- Sichtbar (Grundstil „Leitlinie“ gegen theorie24): Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl – **6/6 anders** (gilt für alle eigenen Varianten, Bedingung ≥ 4/6).",
         "- Aufbau je Bildschirm (a Hauptelement, b Anordnung, c Diagramme, d Hauptknöpfe, e Gruppierung, f Aufteilung): Bedingung ≥ 3/6 anders; dazu A ≥ 4.",
         "- Markenzeichen auf „Heute“ (≥ 2): (1) Tagesetappe „Etappe 12 · 18 Fragen · davon 6 Wiederholungen“ mit breitem Startknopf; "
         "(2) Lernkasten-Strecke als Fahrbahn mit vier Abschnitten + Prüfungsreife als Spanne „63–78 %“ mit Grund statt Ampel.", ""]
    for s in data:
        L += [f"## {s['titel']}", "", "| Variante | A | B | C | D | E | F | Summe | Aufbau anders | Sperre |", "|---|---|---|---|---|---|---|---|---|---|"]
        for n in range(2, 6):
            v = s["varianten"][n - 1]; b = v["bewertung"]; d = b["claude"]
            nm = f"V{n} {v['name']}" + (" **(Platz 1)**" if n == s["platz1"] else "")
            L.append(f"| {nm} | {d['A']} | {d['B']} | {d['C']} | {d['D']} | {d['E']} | {d['F']} | {d['summe']:g} | {b['aufbau_anders']}/6 | {b['sperre']} |")
        L += ["", f"Platz 1: **V{s['platz1']} {s['varianten'][s['platz1']-1]['name']}**. Aufbau gegen Marktführer: {AUFBAU_GRUND[s['key']]}.", ""]
    L += ["## Offen", "",
          "- Gegenprobe ohne Vorwissen (Graustufen m-1…m-6 neben Platz 1) und KI-Look-Blindprüfung: ausstehend, Teil der Astra-Abstimmung.",
          "- Astra-Entwürfe (≥ 2 je Bildschirm, ≥ 1 Grundstil) und bis zu 3 Abstimmungsrunden: ausstehend.",
          "- Marktführer-Aufbau ist aus App-Store-Text und -Bildern nachgezeichnet (Annahme), Videos noch nicht ausgewertet.", ""]
    open(f"{E}/bewertung.md", "w").write("\n".join(L))


if __name__ == "__main__":
    data = build_data()
    st = stile_json()
    auswahl(data, st)
    frage(data, st)
    bewertung_md(data)
    if "--no-render" not in sys.argv:
        render(data)
    for s in data:
        print(s["key"], "Platz 1 = V%d" % s["platz1"], [ (v["bewertung"].get("claude") or {}).get("summe") for v in s["varianten"]])
