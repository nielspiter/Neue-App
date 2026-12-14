#!/usr/bin/env python3
"""Erzeugt entwuerfe/auswahl.html und entwuerfe/README.md aus der Rangliste unten."""
import html, pathlib
E = pathlib.Path(__file__).resolve().parent.parent / "entwuerfe"
SA, SB = "Satz A · dieser Chat", "Satz B · zweites Modell, unabhängig"

R = [
 ("Start", "Startseite „Heute“", [
  ("B1", "Tagesvers frei und groß zwischen feinen Linien, darunter der heutige Plan mit „Lesen“, dann Weiterlesen, Serie und Gebet als ruhige Zeilen: kürzeste Lesestrecke, wirkt wie ein Andachtsbuch."),
  ("A1", "Gleiche Reihenfolge, der Tagesvers steht auf einer petrolfarbenen Fläche; sehr klar, die farbige Fläche nimmt aber viel Raum."),
  ("B2", "Tagesvers als Indigo-Karte, Plan und zwei Kacheln darunter; modern und freundlich, etwas mehr wie viele andere Apps."),
  ("A2", "Dunkler Abendton mit Fortschrittsring; stimmungsvoll, bei Tageslicht aber schwerer zu lesen.")]),
 ("Lesen", "Bibel lesen und Vers markieren (Kernablauf)", [
  ("B1", "Buchsatz in Serifenschrift, alle Verse 14–21 sichtbar, flache Leiste mit fünf Farben und vier Aktionen direkt über dem Rand: liest sich wie ein gedrucktes Buch."),
  ("A1", "Blatt von unten mit „Johannes 3,16 ausgewählt“ und einem Knopf „ohne Farbe“; sehr verständlich, verdeckt aber die untere Texthälfte."),
  ("B2", "Schwebende Karte mit großen Farbpunkten und Aktionskacheln; gut zu treffen, Lesetext ohne Serifen wirkt weniger feierlich."),
  ("A2", "Dunkle Ansicht mit schwebender Leiste; angenehm abends, tagsüber zu dunkel als Grundeinstellung.")]),
 ("Leiste", "Menüleiste, Kopfzeile und Stellenwahl", [
  ("B1", "Umrandeter Wähler „Johannes 3“, Kapitelraster und „Zuletzt gelesen“, Leiste mit Strich über dem aktiven Platz: Stelle in 3 Tipps, nichts lenkt ab."),
  ("A1", "Buchliste mit Pfeilen und Kapitelraster darunter; gleich schnell, etwas mehr Rahmen."),
  ("B2", "Pillen und weiche Kacheln mit schwebender Leiste; modern, die schwebende Leiste deckt Inhalt ab."),
  ("A2", "Bücher als Schalter, dunkel; schön, aber im Alten Testament mit 39 Büchern zu lang.")]),
 ("Plaene", "Pläne (Liste und Entdecken)", [
  ("B1", "Drei Plan-Karten mit schlanken Balken, „3 Tage im Rückstand · Aufholen“ gut sichtbar, darunter alle fünf Themen als Liste mit Länge."),
  ("A1", "Ebenso klar, Rückstand als Schild mit „Aufholen“; die Themen sind nur zur Hälfte zu sehen."),
  ("B2", "Dicke Balken und ein kräftiger Knopf „Aufholen“, Themen als Kacheln; deutlich, aber laut."),
  ("A2", "Ringe statt Balken und ein empfohlener Plan; kompakt, Fortschritt schwerer abzulesen.")]),
 ("Geschafft", "Plan-Tag geschafft (Fortschritt)", [
  ("A1", "Ring mit Haken und „5 von 30“, ein freundlicher Satz, Wochenstreifen, „Morgen: Psalm 26–28“ mit Erinnerung: freut sich mit, ohne zu drängen."),
  ("B1", "Große 5 im Ring, Wochenstreifen und Zeilen für Morgen und Erinnerung; sehr ruhig, etwas nüchtern."),
  ("B2", "Indigo-Feierkarte mit Balken und Kacheln; am stärksten feiernd, wirkt eher wie eine Sport-App."),
  ("A2", "30 Striche als Tagesreihe auf dunklem Grund; originell, die Bedeutung erschließt sich erst auf den zweiten Blick.")]),
 ("Profil", "Profil „Ich“", [
  ("B1", "Zahlen oben, dann „Meine Sammlung“, „Einstellungen“ (mit Nachtmodus) und „Abo und Texte“ mit „Über die Texte (gemeinfrei)“: am vollständigsten."),
  ("A1", "Gleich geordnet, Abo-Zeile bei den Einstellungen; Markierungen fehlen in der Liste."),
  ("B2", "Indigo-Kopf mit Zahlen und Gruppenkarten; übersichtlich, etwas verspielt."),
  ("A2", "Vier Zahlenkacheln und Einstellungen; schön, aber ohne „Über die Texte“.")]),
 ("Gesamtbild", "Gesamtbild", [
  ("B1", "„Papier & Tinte“: Cremepapier, Tannengrün, Gold nur für Serie und Rückstand, Serifenschrift fürs Lesen: ruhig, edel, klar anders als das Leitbild."),
  ("A1", "„Pergament & Petrol“: ähnlich warm, mit farbigen Flächen; etwas kräftiger, ebenso gut lesbar."),
  ("B2", "„Nordlicht“: Eisblau, Indigo und weiche Karten; modern und frisch, weniger eigen."),
  ("A2", "„Abendblau“: dunkles Nachtblau mit Bernstein; sehr eigen, als Nachtmodus besser denn als Grundaussehen.")]),
]

def satz(v): return SA if v.startswith("A") else SB

def readme():
    out = ["# Bibel & Glaube: Entwürfe je Bildschirm und Auswahl", "",
      "Stand 14.12.2026 · Leitbild: `../LEITBILD.md` (YouVersion: Menü und Abläufe wie dort, eigenes Aussehen).",
      "Je Bildschirm zwei Entwürfe aus **Satz A** (dieser Chat) und zwei aus **Satz B** (zweites Modell, unabhängig gezeichnet),",
      "hier in gemeinsamer Rangfolge Platz 1 bis 4 mit je einem Satz Begründung. Alle Zahlen sind Beispiele, Bibeltext Luther 1912.",
      "**Bitte je Bildschirm einen Platz wählen.** Bis zur Wahl wird mit Platz 1 gebaut (Anweisung der Steuerung).", "",
      "Quellen: `quellen/a/`, `quellen/b/` (HTML), Bilder `bilder/`, ganze Seite `auswahl.html`. Auftrag: `AUFTRAG.md`.", ""]
    for i, (n, title, items) in enumerate(R, 1):
        out += [f"## {i} · {title}", "", f"![{title}: Platz 1 bis 4](bilder/platz-{i}.jpg)", ""]
        for p, (v, why) in enumerate(items, 1):
            out += [f"**Platz {p} · {n}-{v}** ({satz(v)}): {why}", ""]
    (E / "README.md").write_text("\n".join(out), encoding="utf-8")

CSS = """
/* VOICE work: eine Auswahlseite für den Inhaber
   IDEA eine Mappe mit Druckfahnen, je Bildschirm vier Fahnen nebeneinander, Platz 1 vorn
   PICTURE die Entwürfe selbst, groß, in Rangfolge
   COLOUR Papierweiß, Tinte, Tannengrün als Leitfarbe, Gold für Platz 1
   TYPE Newsreader für Titel + Source Sans 3
   LAYOUT je Abschnitt ein Raster mit vier Bildern (Telefon: zwei je Reihe) */
:root{color-scheme:light dark;--bg:light-dark(#FBF8F2,#14140F);--ink:light-dark(#1E1C18,#EDE8DD);--mu:light-dark(#5E584E,#B9B2A4);--ac:light-dark(#1F4D3A,#8FC5A8);--gold:light-dark(#8A6416,#E3B866);--line:light-dark(#E2DACB,#34322B);--card:light-dark(#FFFFFF,#1D1C17)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 'Source Sans 3',system-ui,sans-serif;overflow-x:clip}
.band{padding-block:clamp(24px,4vw,48px);padding-left:max(5vw,16px,env(safe-area-inset-left,0px));padding-right:max(5vw,16px,env(safe-area-inset-right,0px))}
main{max-width:1240px;margin:0 auto}
h1{font:600 clamp(32px,5vw,48px)/1.05 'Newsreader',Georgia,serif;letter-spacing:-.02em;margin:0 0 12px}
h2{font:600 28px/1.15 'Newsreader',Georgia,serif;margin:0 0 4px;color:var(--ac)}
.lead{max-width:70ch;color:var(--mu);margin:0}
.lead b{color:var(--ink)}
nav{display:flex;flex-wrap:wrap;gap:8px;margin-top:18px}
nav a{color:var(--ac);text-decoration:none;border:1px solid var(--line);border-radius:999px;padding:8px 14px;font-weight:600;background:var(--card)}
section{border-top:1px solid var(--line);padding-top:28px;margin-top:28px}
.g{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:18px;margin-top:16px}
.g.w{grid-template-columns:repeat(2,minmax(0,1fr))}
figure{margin:0;display:flex;flex-direction:column;gap:8px}
figure img{width:100%;height:auto;border-radius:14px;border:1px solid var(--line);display:block;background:var(--card)}
.tag{display:flex;align-items:baseline;gap:8px;flex-wrap:wrap}
.tag b{font-size:17px}
.tag small{color:var(--mu);flex-basis:100%}
figure.p1 img{outline:3px solid var(--gold);outline-offset:3px}
.p1 .tag b{color:var(--gold)}
figure p{margin:0;font-size:15px;color:var(--mu)}
.note{color:var(--mu);font-size:14px;margin-top:32px}
@media(max-width:900px){.g{grid-template-columns:repeat(2,minmax(0,1fr))}.g.w{grid-template-columns:minmax(0,1fr)}}
"""

def page():
    nav = "".join(f'<a href="#s{i}">{i} · {html.escape(t)}</a>' for i, (_, t, _) in enumerate(R, 1))
    secs = []
    for i, (n, title, items) in enumerate(R, 1):
        figs = "".join(
            f'<figure class="{"p1" if p == 1 else ""}"><div class="tag"><b>Platz {p}</b><span>{n}-{v}</span><small>{satz(v)}</small></div>'
            f'<img src="bilder/{n}-{v}.jpg" alt="Entwurf {n}-{v}" loading="lazy"><p>{html.escape(why)}</p></figure>'
            for p, (v, why) in enumerate(items, 1))
        secs.append(f'<section id="s{i}"><h2>{i} · {html.escape(title)}</h2><div class="g{" w" if n == "Gesamtbild" else ""}">{figs}</div></section>')
    return f"""<title>Bibel & Glaube Entwürfe</title>
<meta name="claude:search" content="Auswahlseite mit App-Entwürfen für eine private Bibel-App: je Bildschirm vier Entwürfe in Rangfolge mit Begründung. Bildschirme Heute, Lesen, Stellenwahl, Pläne, Tag geschafft, Profil und Gesamtbild. Wie eine Mappe mit Druckfahnen.">
<meta name="claude:viewport-fit-sides" content="cover">
<link href="https://fonts.googleapis.com/css2?family=Newsreader:opsz,wght@6..72,600&family=Source+Sans+3:wght@400;600;700&display=swap" rel="stylesheet">
<style>{CSS}</style>
<div class="band"><main>
<h1>Bibel & Glaube: Entwürfe je Bildschirm</h1>
<p class="lead">Vorbild ist YouVersion: Menü und Abläufe wie dort, das Aussehen ganz eigen. Je Bildschirm zwei Entwürfe aus Satz A (dieser Chat) und zwei aus Satz B (ein zweites Modell, unabhängig gezeichnet), hier in gemeinsamer Rangfolge. Alle Zahlen sind Beispiele, der Bibeltext ist die gemeinfreie Lutherbibel 1912. <b>Bitte je Bildschirm einen Platz wählen</b>, zum Beispiel „Start 1, Lesen 2, …“. Bis dahin wird mit Platz 1 gebaut.</p>
<nav>{nav}</nav>
{''.join(secs)}
<p class="note">Stand 14.12.2026 · Quellen der Entwürfe im Repo unter Apps/BibelGlaube/entwuerfe/ (Zweig claude/bibel-leitbild).</p>
</main></div>
"""

readme()
(E / "auswahl.html").write_text(page(), encoding="utf-8")
print("ok")
