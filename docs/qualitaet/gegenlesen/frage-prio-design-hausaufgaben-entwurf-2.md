# Gegenlesen: frage-prio-design-hausaufgaben-entwurf-2

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-entwurf-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-soll.md docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-v2/grundstile.jpg docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-v2/bildschirm-1.jpg docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-v2/bildschirm-2.jpg docs/qualitaet/gegenlesen/eingabe/design-hausaufgaben-v2/bildschirm-3.jpg · geschätzte Kosten: 1.02 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# (A) Drei eigene Grundstile und sechs Bildschirm-Entwürfe

**Meine gestalterische Entscheidung:** Margino sollte nicht wie ein Hausaufgabenlöser aussehen, sondern wie ein sehr gutes Werkzeug zum Durchsehen einer bereits erledigten Arbeit. Die Korrekturzeichen sind das Markenzeichen. Nicht die Kamera, nicht die KI und auch nicht die Note.

**Kennzeichnung der Aussagen**

- **[S] Sicher:** aus dem Auftrag, den gelieferten Bildern oder unmittelbar nachprüfbarer Rechnung.
- **[G] Gedächtnis:** Erfahrungswissen zu Gestaltung, iOS und Vergleichsprodukten, ohne aktuelle externe Überprüfung.
- **[E] Einschätzung:** mein gestalterisches oder produktstrategisches Urteil. Dazu gehören sämtliche Bewertungen und Rangfolgen.
- Die Inhalte der Entwürfe sind **Beispieldaten**, keine gemessenen Nutzerergebnisse.

Der neue Designstandard hat Vorrang. Ich übernehme aus dem alten SOLL die Idee der zweiten Meinung am Rand, aber weder Papierästhetik noch Stempel, Serifen oder Handschrift.

## A.1 Drei Grundstile

| | 1. Korrekturspur | 2. Lichtkante | 3. Graphitstrich |
|---|---|---|---|
| Inspiration | Die präzise Anmerkung einer aufmerksamen Lehrkraft, übersetzt in eine moderne iPhone-Oberfläche. | Die Leichtigkeit moderner Aktivitäts-Apps, bei denen eine einzelne Zahl und eine klare Handlung genügen. | Ein professionelles Prüfwerkzeug, bei dem ein Textmarker genau die eine wichtige Stelle sichtbar macht. |
| Schriftpaar | Inter + SF Pro Rounded | Plus Jakarta Sans + Manrope | SF Pro + SF Pro Rounded |
| Akzent | Klares, kräftiges Pink | Leuchtendes Orange | Textmarker-Gelb |
| Hauptknopf | Schwarz | Schwarz mit orangefarbenem Kamerazeichen | Schwarz |
| Eigene Gestaltungsidee | Pink markiert ausschließlich die Stelle, die Aufmerksamkeit verdient. | Lockere Typografie, große Zahlen, schmale orangefarbene Markierungen. | Fast monochrome Oberfläche mit einzelnen gelb unterlegten Textstellen. |
| Charakter | Persönlich, präzise, unverwechselbar | Aktiv, niedrigschwellig, freundlich | Ruhig, erwachsen, hochwertig |
| Risiko | Zu viel Pink wirkt schnell kosmetisch. | Orange kann mit Warnungen und Fehlern verwechselt werden. | Ohne gute Typografie schnell beliebig oder zu nüchtern. |
| Mein Urteil [E] | **9,2/10** | **8,2/10** | **9,0/10** |

### Grundstil 1 – Korrekturspur

```css
:root {
  --bg: #FFFFFF;
  --card: #F6F7F9;
  --fg: #14151A;
  --mute: #6B7280;
  --line: #ECEDF0;
  --ac: #BB087E;
  --onac: #FFFFFF;
  --hl: #FCE6F5;
  --r: 20px;
  --font: Inter, -apple-system, BlinkMacSystemFont, Arial, sans-serif;
  --num: ui-rounded, "SF Pro Rounded", Inter, -apple-system, sans-serif;
}
```

### Grundstil 2 – Lichtkante

```css
:root {
  --bg: #F7F8FA;
  --card: #FFFFFF;
  --fg: #17191D;
  --mute: #6B7280;
  --line: #ECEDF0;
  --ac: #FF781F;
  --onac: #17191D;
  --hl: #FFEBDD;
  --r: 24px;
  --font: "Plus Jakarta Sans", -apple-system, Arial, sans-serif;
  --num: Manrope, ui-rounded, -apple-system, sans-serif;
}
```

### Grundstil 3 – Graphitstrich

```css
:root {
  --bg: #FFFFFF;
  --card: #F6F7F9;
  --fg: #111216;
  --mute: #6B7280;
  --line: #ECEDF0;
  --ac: #FFE638;
  --onac: #111216;
  --hl: #FFF5AD;
  --r: 18px;
  --font: -apple-system, "SF Pro Text", Inter, Arial, sans-serif;
  --num: ui-rounded, "SF Pro Rounded", -apple-system, sans-serif;
}
```

## A.2 Favorit: Korrekturspur

**[E]** Ich würde zunächst Korrekturspur entwickeln, allerdings mit einer strengen Einschränkung: Pink ist keine Dekoration, sondern eine Information.

| Element | Gestaltungsregel |
|---|---|
| Hauptaktion | Schwarze Pille, 52–56 pt hoch, weißer Text |
| Große Zahl | 48–56 pt, leicht, möglichst tabellarische Ziffern |
| Seitentitel | 32–34 pt, semibold |
| Aufgabentext | 16–17 pt |
| Erläuterung | 15–16 pt |
| Nebentext | 14–15 pt |
| Außenabstand | 24 pt |
| Korrekturzeichen | Eigene, leicht asymmetrische Linienpfade |
| Richtige Antwort | Schwarz, nicht Grün |
| Falsche Antwort | Pinkes Kreuz und konkrete Erklärung |
| Teilweise richtig | Unvollständiger Haken, zusätzlich lesbare Punkte |
| Karten | Nur zur Zusammenfassung zusammengehöriger Inhalte |
| Menüleiste | Vier unterschiedliche Liniensymbole, aktive Position farblich und typografisch betont |

Wichtig: Der halbe Haken darf nicht einfach als mathematisches „½“ dargestellt werden. Gerade in einer App mit Bruchrechnung ist das eine vermeidbare Verwechslung.

Die folgenden HTML-Entwürfe sind eigenständig verwendbar. Die Variablen stehen jeweils im inneren Container, damit die geforderte äußere `ph`-Struktur unverändert bleibt. Die Schriften verwenden lokale Fallbacks. Die Größen sind für 390 × 844 ausgelegt, nicht für andere Bildschirmgrößen oder dynamische Schriftvergrößerung getestet.

## A.3 Bildschirm 1 – Start / Heute

### 1-a Erstes Durchsehen: Anders als Gauth zeigt Margino vor dem ersten Foto an einer konkreten Aufgabe, was Eltern nach der Prüfung erhalten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="display:flex;align-items:center;gap:8px;font-size:20px;font-weight:650;letter-spacing:-.6px">
<svg width="26" height="28" viewBox="0 0 26 28" fill="none" stroke-linecap="round"><path d="M3 3V25" stroke="#14151A" stroke-width="1.5"/><path d="M8 15L13 20L23 7" stroke="#BB087E" stroke-width="3"/></svg>Margino</div>
<div style="margin-top:48px;font-size:36px;line-height:1.13;font-weight:600;letter-spacing:-1.5px">Fertige Arbeit<br>prüfen.</div>
<div style="margin-top:16px;font-size:17px;color:var(--mute);max-width:310px">Fotografiere die Hausaufgabe. Du siehst, was stimmt und wo ihr noch üben könnt.</div>
<div style="margin-top:40px;color:var(--mute);font-size:14px">Beispiel · Mathe, 5. Klasse</div>
<div style="margin-top:12px;border:1px solid var(--line);border-radius:var(--r);padding:20px">
<div style="display:flex;align-items:center;gap:16px;padding-bottom:16px;border-bottom:1px solid var(--line)">
<svg width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.3" stroke-linecap="round"><path d="M3 12L8 17L19 5"/></svg>
<span style="font-size:20px">3/4 + 1/8 = 7/8</span><span style="margin-left:auto;font-size:14px">2/2</span></div>
<div style="display:flex;align-items:center;gap:16px;margin-top:16px">
<svg width="22" height="22" viewBox="0 0 22 22" stroke="#BB087E" stroke-width="2.3" stroke-linecap="round"><path d="M5 5L17 17M18 4L5 17"/></svg>
<span style="font-size:20px">5/6 − 1/4 = <span style="border-bottom:3px solid var(--ac)">4/2</span></span><span style="margin-left:auto;font-size:14px">0/2</span></div>
<div style="margin:16px 0 0 38px;font-size:15px;line-height:1.45">Hier lohnt sich ein zweiter Blick auf die Nenner.</div>
</div>
<div style="position:absolute;bottom:220px;left:24px;right:24px;text-align:center;font-size:15px;font-weight:550">3 Korrekturen gratis</div>
<div style="position:absolute;bottom:188px;left:24px;right:24px;text-align:center;font-size:14px;color:var(--mute)">Bis zu 4 Seiten · Namen vorher abdecken</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:56px;border-radius:30px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;gap:10px;font-size:17px;font-weight:600">
<svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="1.7"><path d="M3 7H7L9 4H15L17 7H21V20H3Z" stroke-linejoin="round"/><circle cx="12" cy="13" r="4"/></svg>Arbeit fotografieren</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path stroke="#BB087E" d="M36 10L45 3L54 10V21H48V14H42V21H36Z"/><path d="M125 6H133L136 9H145V21H125Z M216 20V13M225 20V5M234 20V9"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><b style="color:var(--ac)">Heute</b><span>Mappe</span><span>Lernstand</span><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Der Unterschied zu einem Aufgabenlöser ist schon vor der Kamerafreigabe verständlich. Die Gratisleistung ist sichtbar.

**Schwäche:** Dieser Einstieg darf nicht bei jeder Nutzung wieder erscheinen. Nach der ersten Korrektur muss er durch einen persönlichen Arbeitsstand ersetzt werden.

### 1-b Weiterarbeiten: Statt mit einem permanenten Kamerasucher beginnt Margino mit der letzten konkreten Aufgabe und einer jederzeit erreichbaren Aufnahmeaktion.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="color:var(--mute);font-size:15px">Montag, 14. Dezember<span style="float:right;color:var(--fg);font-weight:550">Fuchs ⌄</span></div>
<div style="font-size:34px;font-weight:600;letter-spacing:-1.3px;margin-top:4px">Heute</div>
<div style="margin-top:32px;font-size:15px;color:var(--mute)">Zuletzt geprüft</div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px">
<div><div style="font-size:23px;font-weight:600;letter-spacing:-.6px">Brüche</div><div style="font-size:15px;color:var(--mute)">Mathe · Seite 42</div></div>
<div style="font-family:var(--num);font-weight:300;font-size:48px;letter-spacing:-2px">5<span style="font-size:25px;color:var(--mute);letter-spacing:0"> / 8</span></div></div>
<div style="background:var(--card);border-radius:var(--r);padding:20px;margin-top:16px">
<div style="display:flex;align-items:center;gap:10px;font-weight:600">
<svg width="19" height="19" viewBox="0 0 20 20" stroke="#BB087E" stroke-width="2.3" stroke-linecap="round"><path d="M4 4L16 16M17 3L4 16"/></svg>Aufgabe 3 gemeinsam ansehen</div>
<div style="font-size:25px;letter-spacing:-.6px;margin:16px 0">5/6 − 1/4 = <span style="border-bottom:3px solid var(--ac)">4/2</span></div>
<div style="font-size:15px;line-height:1.5">Fragt zuerst: Kann nach dem Abziehen mehr übrig sein als vorher?</div>
<div style="font-size:15px;font-weight:600;margin-top:16px">Erklärung fürs Kind ansehen <span style="float:right">›</span></div></div>
<div style="margin-top:28px;font-weight:600;font-size:17px">Danach</div>
<div style="display:flex;align-items:center;gap:12px;padding:16px 0;border-bottom:1px solid var(--line)"><span style="width:16px;height:16px;border-radius:50%;border:1.5px solid #89909B"></span>3 Übungen zu Brüchen<span style="margin-left:auto;color:var(--mute)">›</span></div>
<div style="display:flex;align-items:center;gap:12px;padding:16px 0;color:var(--mute);font-size:15px"><svg width="19" height="19" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M3 4H17V18H3ZM3 8H17M6 2V6M14 2V6"/></svg>Am 21. Dezember wiederholen</div>
<div style="position:absolute;bottom:183px;left:24px;right:24px;text-align:center;font-size:14px;color:var(--mute)">Noch 2 Korrekturen gratis</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:56px;border-radius:30px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;gap:10px;font-size:17px;font-weight:600"><svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="1.7"><path d="M3 7H7L9 4H15L17 7H21V20H3Z" stroke-linejoin="round"/><circle cx="12" cy="13" r="4"/></svg>Neue Arbeit prüfen</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path stroke="#BB087E" d="M36 10L45 3L54 10V21H48V14H42V21H36Z"/><path d="M125 6H133L136 9H145V21H125Z M216 20V13M225 20V5M234 20V9"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><b style="color:var(--ac)">Heute</b><span>Mappe</span><span>Lernstand</span><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Die App wird auch dann nützlich, wenn heute keine neue Arbeit fotografiert wird. Das ist für ein Abo wesentlich interessanter als eine reine Kamera-App.

**Schwäche:** Mehr Text als bei 1-a. Der Inhalt muss wirklich an die letzte Arbeit angepasst sein. Eine generische Empfehlung wäre hier besonders enttäuschend.

**Mein Favorit für Bildschirm 1: 1-b**, ergänzt durch 1-a als Erstnutzungszustand. Diese beiden Entwürfe sollten letztlich keine konkurrierenden dauerhaft auswählbaren Startseiten sein.

## A.4 Bildschirm 2 – Ergebnis / Korrektur

Für die Beispieldaten verwende ich einen ausdrücklich beispielhaften deutschen Notenschlüssel mit den unteren Grenzen 92 %, 80 %, 65 %, 50 % und 25 % für die Noten 1 bis 5. Damit ergeben 5 von 8 Punkten die Note 4. Das ist **keine Behauptung eines bundesweit gültigen Notenschlüssels**.

### 2-a Prüfprotokoll: Margino bewertet alle Aufgaben nebeneinander nachvollziehbar, statt wie Gauth eine einzelne Musterlösung mit Rechenschritten in den Mittelpunkt zu stellen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="font-size:15px;color:var(--mute)"><span style="color:var(--fg)">‹ Mappe</span><span style="float:right">Mathe · Brüche · 2 Seiten</span></div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px">
<div style="font:300 54px/1.15 var(--num);letter-spacing:-2px">5<span style="font-size:26px;color:var(--mute);letter-spacing:0"> / 8</span></div>
<div style="text-align:right"><div style="font-size:17px;font-weight:600">Notenvorschlag 4</div><div style="font-size:14px;color:var(--mute);margin-top:3px">Schlüssel DE ›</div></div></div>
<div style="display:flex;background:var(--card);border-radius:24px;padding:4px;margin-top:16px;font-size:15px;text-align:center;font-weight:550">
<div style="flex:1;padding:9px;background:white;border:1px solid var(--line);border-radius:20px">Für mich</div><div style="flex:1;padding:10px;color:var(--mute)">Fürs Kind</div></div>
<div style="margin-top:16px">
<div style="display:grid;grid-template-columns:32px 1fr 40px;align-items:center;min-height:64px;border-bottom:1px solid var(--line)">
<svg width="21" height="21" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L19 5"/></svg>
<div>1. 3/4 + 1/8<div style="font-size:14px;color:var(--mute)">Antwort: 7/8</div></div><b style="text-align:right;font-size:15px">2/2</b></div>
<div style="display:grid;grid-template-columns:32px 1fr 40px;align-items:center;min-height:64px;border-bottom:1px solid var(--line)">
<svg width="21" height="21" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L19 5"/></svg>
<div>2. 2/3 · 3/5<div style="font-size:14px;color:var(--mute)">Antwort: 2/5</div></div><b style="text-align:right;font-size:15px">2/2</b></div>
<div style="display:grid;grid-template-columns:32px 1fr 40px;align-items:center;min-height:64px">
<svg width="21" height="21" viewBox="0 0 22 22" stroke="#BB087E" stroke-width="2.3" stroke-linecap="round"><path d="M5 5L17 17M18 4L5 17"/></svg>
<div style="font-weight:600">3. 5/6 − 1/4<div style="font-size:14px;font-weight:400;color:var(--ac)">Antwort: 4/2</div></div><b style="text-align:right;font-size:15px">0/2</b></div>
<div style="margin-left:32px;padding:14px 16px;background:var(--card);border-radius:16px;font-size:15px;line-height:1.4">
Die Nenner müssen gleich sein. Erst beide Brüche in Zwölftel umwandeln.
<div style="margin-top:7px;font-size:16px"><span style="background:var(--hl)">10/12 − 3/12 = 7/12</span></div>
<div style="margin-top:8px;font-weight:600;font-size:14px">Rechenweg ansehen ›</div></div>
<div style="display:grid;grid-template-columns:32px 1fr 40px;align-items:center;min-height:70px;border-bottom:1px solid var(--line)">
<svg width="21" height="21" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L13 11"/><path d="M16 8L19 5" stroke-dasharray="1 4"/></svg>
<div>4. Textaufgabe Pizza<div style="font-size:14px;color:var(--mute)">3/8 · Antwortsatz fehlt</div></div><b style="text-align:right;font-size:15px">1/2</b></div></div>
<div style="position:absolute;left:24px;right:24px;bottom:183px;font-size:13px;color:var(--mute);text-align:center">KI-Vorschlag · Es gilt die Bewertung der Lehrkraft.</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:54px;border-radius:28px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;font-size:17px;font-weight:600">3 passende Übungen starten</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M36 10L45 3L54 10V21H48V14H42V21H36Z M216 20V13M225 20V5M234 20V9"/><path stroke="#BB087E" d="M125 6H133L136 9H145V21H125Z"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><span>Heute</span><b style="color:var(--ac)">Mappe</b><span>Lernstand</span><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Die Erklärung befindet sich direkt unter der betroffenen Aufgabe. Die Eltern müssen nicht zwischen einer Liste oben und einer Erklärung unten hin- und hersehen.

**Schwäche:** Vier Aufgaben passen gut auf diesen Entwurf. Bei zwanzig Aufgaben braucht es eine scrollbare Liste, einklappbare Erklärungen sowie einen Filter „Nur offene Stellen“.

Die geöffnete Erklärung zeigt den Zustand **nach dem Antippen** der dritten Aufgabe. Im Ausgangszustand bleibt die Lösung verborgen.

### 2-b Gemeinsam verstehen: Statt einer fertigen KI-Antwort stellt Margino dem Kind zunächst eine verständliche Frage und lässt die Note vollständig weg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="font-size:15px;color:var(--mute)"><span style="color:var(--fg)">‹ Mappe</span><span style="float:right">Mathe · Brüche</span></div>
<div style="display:flex;background:var(--card);border-radius:24px;padding:4px;margin-top:20px;font-size:15px;text-align:center;font-weight:550">
<div style="flex:1;padding:10px;color:var(--mute)">Für mich</div><div style="flex:1;padding:9px;background:white;border:1px solid var(--line);border-radius:20px">Fürs Kind</div></div>
<div style="font-size:31px;line-height:1.18;font-weight:600;letter-spacing:-1px;margin-top:32px">Zwei Aufgaben<br>stimmen schon.</div>
<div style="margin-top:16px;display:flex;gap:24px;font-size:16px">
<div style="display:flex;gap:8px;align-items:center"><svg width="20" height="20" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L19 5"/></svg>Aufgabe 1</div>
<div style="display:flex;gap:8px;align-items:center"><svg width="20" height="20" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L19 5"/></svg>Aufgabe 2</div></div>
<div style="margin-top:32px;border-top:1px solid var(--line);padding-top:20px;display:flex;justify-content:space-between;align-items:center">
<b style="font-size:17px">Aufgabe 3</b><span style="font-size:14px;color:var(--mute)">1 von 2 offenen Stellen</span></div>
<div style="font:400 33px/1.3 var(--num);letter-spacing:-1px;margin:20px 0">5/6 − 1/4 = <span style="border-bottom:3px solid var(--ac)">4/2</span></div>
<div style="background:var(--card);border-radius:var(--r);padding:20px">
<div style="font-weight:600;font-size:18px">Überlege mal:</div>
<div style="font-size:17px;line-height:1.5;margin-top:8px">Du hast weniger als eine ganze Pizza. Dann gibst du etwas ab.</div>
<div style="font-size:17px;line-height:1.5;margin-top:12px">Kannst du danach <span style="background:var(--hl)">zwei ganze Pizzen</span> haben?</div></div>
<div style="font-size:16px;font-weight:550;margin-top:20px">Einen Tipp bekommen <span style="float:right">›</span></div>
<div style="margin-top:20px;padding-top:16px;border-top:1px solid var(--line);display:flex;align-items:center;gap:10px;font-size:15px;color:var(--mute)">
<svg width="21" height="21" viewBox="0 0 22 22" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round"><path d="M3 12L8 17L13 11"/><path d="M16 8L19 5" stroke-dasharray="1 4"/></svg>Danach: Antwortsatz bei Aufgabe 4</div>
<div style="position:absolute;left:24px;right:24px;bottom:183px;text-align:center;font-size:13px;color:var(--mute)">Eine Hilfe der KI · Frag im Zweifel deine Lehrkraft.</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:54px;border-radius:28px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;font-size:17px;font-weight:600">Mit einer Übung versuchen</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M36 10L45 3L54 10V21H48V14H42V21H36Z M216 20V13M225 20V5M234 20V9"/><path stroke="#BB087E" d="M125 6H133L136 9H145V21H125Z"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><span>Heute</span><b style="color:var(--ac)">Mappe</b><span>Lernstand</span><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Das ist tatsächlich eine andere Erklärung für das Kind und nicht bloß eine Elternansicht mit ausgeblendeter Note.

**Schwäche:** Die kindgerechte Formulierung muss altersabhängig sein. Eine Erklärung für die dritte Klasse darf nicht unverändert in der achten Klasse erscheinen.

**Mein Favorit für Bildschirm 2: 2-a als reguläres Ergebnis, 2-b als echte alternative Darstellung innerhalb desselben Ergebnisses.**

Ich würde die geplanten Sterne in der Kinderansicht nicht zur Pflicht machen. Die konkrete Rückmeldung, welche Aufgaben bereits stimmen, vermittelt mehr Information und vermeidet eine zweite, indirekte Benotung.

## A.5 Bildschirm 3 – Lernstand

### 3-a Fehlerprofil: Anstelle einer chronologischen Liste vergangener Fragen zeigt Margino, welche Fehler sich bei vergleichbaren Aufgaben wiederholen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="font-size:34px;font-weight:600;letter-spacing:-1.3px">Lernstand</div>
<div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px"><span>Fuchs · Mathe ⌄</span><span style="color:var(--mute)">Letzte 4 Wochen ⌄</span></div>
<div style="margin-top:40px;font-size:15px;color:var(--mute)">Am häufigsten aufgefallen</div>
<div style="font-size:24px;font-weight:600;letter-spacing:-.7px;line-height:1.2;margin-top:8px">Nenner mit abgezogen</div>
<div style="display:flex;align-items:baseline;gap:12px;margin-top:12px">
<span style="font:300 54px/1.1 var(--num);letter-spacing:-2px">3</span><span style="font-size:21px;color:var(--mute)">von 8 Aufgaben</span>
<svg width="33" height="28" viewBox="0 0 33 28" fill="none" stroke="#BB087E" stroke-width="2.6" stroke-linecap="round" style="margin-left:auto"><path d="M5 4L4 24M15 3L14 24M25 5L24 23"/></svg></div>
<div style="margin-top:16px;background:var(--card);padding:18px 20px;border-radius:var(--r);font-size:16px">
<div style="font-size:14px;color:var(--mute)">Letztes Beispiel · 14. Dezember</div>
<div style="font-size:23px;margin:8px 0 12px">5/6 − 1/4 = <span style="border-bottom:3px solid var(--ac)">4/2</span></div>
<div style="line-height:1.45">Vor dem Subtrahieren beide Brüche auf denselben Nenner bringen.</div>
<div style="font-size:15px;font-weight:600;margin-top:12px">Alle 3 Stellen ansehen ›</div></div>
<div style="font-size:17px;font-weight:600;margin-top:28px">Weitere Beobachtungen</div>
<div style="display:flex;align-items:center;gap:12px;min-height:64px;border-bottom:1px solid var(--line)">
<svg width="24" height="25" viewBox="0 0 24 25" stroke="#14151A" stroke-width="2" stroke-linecap="round"><path d="M5 4L4 21M14 3L13 21"/></svg>
<div style="flex:1">Antwortsatz fehlt</div><span style="font-size:15px;color:var(--mute)">2 von 6</span><span>›</span></div>
<div style="display:flex;align-items:center;gap:12px;min-height:64px;border-bottom:1px solid var(--line)">
<svg width="24" height="25" viewBox="0 0 24 25" stroke="#14151A" stroke-width="2" stroke-linecap="round"><path d="M5 4L4 21"/></svg>
<div style="flex:1">Vorzeichen vertauscht</div><span style="font-size:15px;color:var(--mute)">1 von 5</span><span>›</span></div>
<div style="margin-top:16px;color:var(--mute);font-size:14px;line-height:1.4">Aus 6 Arbeiten. Gezählt werden nur Aufgaben, bei denen der Fehler möglich war.</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:54px;border-radius:28px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;font-size:17px;font-weight:600">3 Übungen zu Brüchen</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M36 10L45 3L54 10V21H48V14H42V21H36Z M125 6H133L136 9H145V21H125Z"/><path stroke="#BB087E" d="M216 20V13M225 20V5M234 20V9"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><span>Heute</span><span>Mappe</span><b style="color:var(--ac)">Lernstand</b><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Die Strichliste wird zum eigenen Markenelement, aber ihre Bedeutung ist auch ohne Interpretation der Striche lesbar.

**Schwäche:** Die App muss zuverlässig erkennen, welche Aufgaben überhaupt als vergleichbare Gelegenheiten für einen bestimmten Fehler zählen. Das ist anspruchsvoller als das Zeichnen der Oberfläche.

### 3-b Entwicklung: Statt eines Lösungsarchivs vergleicht Margino zwei Zeiträume anhand derselben Fähigkeit und leitet daraus die nächste Übung ab.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
<section style="--bg:#fff;--card:#F6F7F9;--fg:#14151A;--mute:#6B7280;--line:#ECEDF0;--ac:#BB087E;--onac:#fff;--hl:#FCE6F5;--r:20px;--font:Inter,-apple-system,Arial,sans-serif;--num:ui-rounded,'SF Pro Rounded',sans-serif;height:100%;box-sizing:border-box;background:var(--bg);color:var(--fg);font:16px/1.4 var(--font);padding:56px 24px 0">
<div style="position:absolute;top:15px;left:32px;right:28px;font-size:15px;font-weight:600">9:41<svg width="64" height="16" viewBox="0 0 64 16" style="float:right"><path d="M1 13V10H4V13M6 13V7H9V13M11 13V4H14V13M16 13V1H19V13"/><path d="M24 5Q31 -1 38 5M27 8Q31 4 35 8M30 11L31 12L32 11" fill="none" stroke="#14151A" stroke-width="2"/><rect x="43" y="3" width="19" height="10" rx="3" fill="none" stroke="#14151A"/><rect x="45" y="5" width="15" height="6" rx="1"/></svg></div>
<div style="font-size:34px;font-weight:600;letter-spacing:-1.3px">Lernstand</div>
<div style="display:flex;justify-content:space-between;margin-top:8px;font-size:15px"><span>Fuchs · Mathe ⌄</span><span style="color:var(--mute)">Letzte 4 Wochen ⌄</span></div>
<div style="margin-top:36px;font-size:24px;font-weight:600;letter-spacing:-.6px">Brüche subtrahieren</div>
<div style="margin-top:16px;font:300 52px/1.15 var(--num);letter-spacing:-1px">3 <span style="font-size:25px;color:var(--mute)">von 4 richtig</span></div>
<div style="margin-top:8px;font-size:15px;color:var(--mute)">In den letzten zwei Wochen</div>
<div style="margin-top:32px">
<div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;color:var(--mute)">
<span>17.–30. November</span><span>2 von 4 richtig</span></div>
<svg width="342" height="42" viewBox="0 0 342 42" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round" style="display:block;margin:8px 0 16px">
<path d="M7 20L15 28L31 10M91 20L99 28L115 10"/>
<path d="M177 11L195 29M195 11L177 29M261 11L279 29M279 11L261 29" stroke="#9CA3AF"/>
<path d="M0 40H342" stroke="#ECEDF0" stroke-width="1"/></svg>
<div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;font-weight:550">
<span>1.–14. Dezember</span><span>3 von 4 richtig</span></div>
<svg width="342" height="42" viewBox="0 0 342 42" fill="none" stroke="#14151A" stroke-width="2.2" stroke-linecap="round" style="display:block;margin-top:8px">
<path d="M7 20L15 28L31 10M91 20L99 28L115 10"/>
<path d="M175 20L183 28L199 10" stroke="#BB087E" stroke-width="2.8"/>
<path d="M261 11L279 29M279 11L261 29" stroke="#9CA3AF"/>
<path d="M0 40H342" stroke="#ECEDF0" stroke-width="1"/></svg></div>
<div style="margin-top:28px;background:var(--card);padding:20px;border-radius:var(--r)">
<div style="font-weight:600;font-size:17px">Was noch schwerfällt</div>
<div style="margin-top:8px;line-height:1.5">Bei unterschiedlichen Nennern wird manchmal direkt abgezogen.</div>
<div style="font-size:15px;font-weight:600;margin-top:14px">Beispiel vom 14. Dezember ›</div></div>
<div style="margin-top:20px;display:flex;justify-content:space-between;font-size:16px;font-weight:550">Andere Fehlerarten ansehen<span>›</span></div>
<div style="margin-top:16px;font-size:14px;color:var(--mute)">8 Aufgaben im Vergleich. Für eine sichere Aussage zur Entwicklung sind das noch wenige.</div>
<div style="position:absolute;bottom:112px;left:24px;right:24px;height:54px;border-radius:28px;background:var(--fg);color:white;display:flex;align-items:center;justify-content:center;font-size:17px;font-weight:600">Gleichnamig machen üben</div>
<nav style="position:absolute;left:0;right:0;bottom:0;height:74px;padding:12px 15px 0;border-top:1px solid var(--line);color:var(--mute);text-align:center;font-size:12px">
<svg width="360" height="24" style="display:block;margin-bottom:4px" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M36 10L45 3L54 10V21H48V14H42V21H36Z M125 6H133L136 9H145V21H125Z"/><path stroke="#BB087E" d="M216 20V13M225 20V5M234 20V9"/><circle cx="315" cy="7" r="4"/><path d="M306 21Q306 14 315 14T324 21"/></svg>
<div style="display:grid;grid-template-columns:repeat(4,1fr)"><span>Heute</span><span>Mappe</span><b style="color:var(--ac)">Lernstand</b><span>Profil</span></div></nav>
</section></div>
```

**[E] Stärke:** Die Entwicklung wird anhand tatsächlicher Aufgaben verständlich. Die Eltern müssen keine abstrakte Kurve interpretieren.

**Schwäche:** Die Darstellung mit einzelnen Korrekturzeichen skaliert nicht auf beliebig viele Aufgaben. Bei größeren Mengen braucht sie eine kompaktere Zusammenfassung.

**Mein Favorit für Bildschirm 3: 3-a.** Die Entwicklungsansicht 3-b gehört als zweite Ebene hinter eine konkrete Fehlerart.

---

# (B) Blinde Bewertung eurer Entwürfe

## B.1 Bewertungsmethode

Ich bewerte die vier gelieferten Bilder zunächst unabhängig von meinen Entwürfen und ohne Berücksichtigung ihrer mutmaßlichen Urheber.

Eine methodisch vollständig blinde Bewertung ist hier nicht möglich: Die Stilnamen und die Zuordnung von V1 zu Gauth sind im Auftrag bereits genannt. Ich behandle die Bilder deshalb als **gestalterische Blindbeurteilung ohne Urheberbonus**, nicht als wissenschaftlichen Blindtest.

**[S] Gewichtung gemäß Auftrag:**

| Kürzel | Kriterium | Gewicht | Was ich konkret bewerte |
|---|---|---:|---|
| A | Klarheit | 25 % | Versteht man Zweck, Zustand und wichtigste Information sofort? |
| B | Bedienung | 20 % | Erkennt man die nächste Handlung und die bedienbaren Elemente? |
| C | Lesbarkeit | 15 % | Schrift, Kontrast, Hierarchie, schnelle Erfassbarkeit |
| D | Vollständigkeit | 10 % | Erfüllt der Bildschirm seine Aufgabe laut SOLL? |
| E | Eigenständigkeit | 20 % | Eigene Produktsprache statt Standardvorlage oder Gauth-Nachbau |
| F | Machbarkeit SwiftUI | 10 % | Aufwand und Robustheit der sichtbaren Oberfläche |

Gesamtnote = `0,25A + 0,20B + 0,15C + 0,10D + 0,20E + 0,10F`.

Alle Einzelnoten sind **[E]**, die daraus berechneten gewichteten Gesamtwerte **[S] rechnerisch**. Zwei Nachkommastellen dienen der Nachvollziehbarkeit, nicht dem Vortäuschen objektiver Messgenauigkeit.

Die SwiftUI-Bewertung betrifft den sichtbaren Aufbau. Ob beispielsweise die Handschrifterkennung funktioniert, ist eine andere Frage.

## B.2 Grundstile – grundstile.jpg

### Punkte

| Platz | Grundstil | A | B | C | D | E | F | Gesamt |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| **1** | **Graphit + Marker** | **9** | **7** | **8** | **7** | **9** | **9** | **8,25** |
| 2 | Lila Stift | 8 | 7 | 8 | 7 | 7 | 9 | 7,60 |
| 3 | Leuchtorange | 8 | 7 | 6 | 7 | 7 | 9 | 7,30 |

### Zeile 1 – Lila Stift

**Was funktioniert**

- Weißer Hintergrund, großzügige Abstände, klare Zahlenhierarchie.
- Die farbige Randlinie in der Korrektur hat Wiedererkennungswert.
- Das Lila verbindet Fehlerzeichen, Empfehlungen und Hauptaktion.

**Was mich stört**

- Die Farbe liegt visuell ziemlich nahe am bereits belegten Violett. Ob sie im gesamten App-Portfolio ausreichend unterscheidbar ist, lässt sich ohne die anderen Apps nicht sicher entscheiden.
- Lila ist gleichzeitig Hauptaktion, Fehlerfarbe, Profilkennzeichnung, halb richtige Aufgabe und Übungsempfehlung. Damit hat die Farbe keine eindeutige Bedeutung.
- Die kleinen farbigen Pillen wirken wie nachträglich hinzugefügte Komponenten eines UI-Baukastens.

**Urteil [E]:** Professionell genug für einen Prototypen, aber keine starke Markenentscheidung. Ich würde diesen Stil nicht weiterentwickeln, solange Graphit + Marker zur Verfügung steht.

### Zeile 2 – Leuchtorange

**Was funktioniert**

- Freundlicher und aktiver als die beiden anderen Entwürfe.
- Die Hauptaktion ist sehr schnell auffindbar.
- Die feine, etwas geometrischere Typografie gibt dem Entwurf einen modernen Charakter.

**Was mich stört**

- Der hellgraue Hintergrund zusammen mit den weißen Karten macht die Oberfläche komponentenreicher und damit schwerer als nötig.
- Die kleinen orangefarbenen Texte wirken auf dem sehr hellen Hintergrund kontrastarm.
- Die leichte Schrift bei kleinen Erklärungen verschärft das Problem.
- Der orangefarbene Knopf zieht so viel Aufmerksamkeit auf sich, dass die eigentliche Korrektur gestalterisch zurücktritt.

**[G]** Weißer Text auf leuchtendem Orange ist häufig kontrastkritisch. Aus den gelieferten Bildern kann ich keinen verlässlichen exakten Kontrastwert bestimmen; dafür brauche ich die tatsächlichen Farbwerte.

**Urteil [E]:** Als freundliche Lern-App brauchbar. Als glaubwürdiges Prüfwerkzeug die schwächste der drei Richtungen.

### Zeile 3 – Graphit + Marker

**Was funktioniert**

- Der schwarze Hauptknopf wirkt selbstverständlich, nicht werblich.
- Die großen schwarzen Zahlen sind sehr schnell zu erfassen.
- Die gelbe Markierung der Rechnung im Ergebnis ist der stärkste einzelne gestalterische Moment aller drei Stilreihen.
- Schwarz für die Korrekturzeichen funktioniert, ohne Fehler emotional durch rote Warnfarben aufzuladen.
- Die Strichliste wirkt in dieser Fassung am erwachsensten.

**Was mich stört**

- Die gelben Hinterlegungen hinter „Lena“, „Vorschlag: 2−“, „3 Übungen“, „Merksatz“ und „Diktat üben“ degradieren den Textmarker zur Etikettenfarbe.
- Gerade diese Etiketten sind nach dem neuen Standard ausdrücklich verboten.
- Die schwarzen Randstriche vor den vier kleinen Aufgabenzeichen auf der Startseite sind zu schematisch.
- Die Menüleiste ist noch ein Platzhalter.

**Urteil [E]:** Mit Abstand die beste Ausgangsbasis. Nicht neu erfinden, sondern konsequent bereinigen.

### Blindtest je Grundstil

Der Vergleich mit der visuellen Leichtigkeit von Cal AI erfolgt aus dem Gedächtnis **[G]**, nicht anhand aktuell danebenliegender Originalscreenshots. Die übrigen Aussagen sind **[E]**.

| Grundstil | (a) Leicht wie Cal AI? | (b) Menschliches Studio oder KI-Standard? | (c) Gauth-Kopie? |
|---|---|---|---|
| Lila Stift | Überwiegend ja, etwas zu viele farbige Kleinteile. | Eher guter KI-Entwurf mit menschlicher Nacharbeit. | Nein. |
| Leuchtorange | Teilweise. Der graue Untergrund und die Karten machen ihn schwerer. | Am ehesten modernes Standard-UI aus einem Generator. | Nein. |
| **Graphit + Marker** | **Ja, besonders Start und Ergebnis.** | **Am ehesten menschliches Studio; noch nicht vollständig ausgearbeitet.** | **Nein.** |

**Strenge Antwort:** Wenn wirklich nur „Agentur / keine Ähnlichkeit“ besteht, würde ich derzeit ausschließlich Graphit + Marker in die nächste Runde lassen. Auch diesen Stil noch nicht unverändert veröffentlichen.

### Gemeinsame Schwächen aller drei Stilreihen

| Beobachtung [S] | Problem [E] |
|---|---|
| Alle vier Menüpositionen verwenden beinahe identische abgerundete Quadrate. | Das wirkt unfertig und ist einer der stärksten KI-/Platzhalter-Eindrücke. |
| Alle drei Stilreihen verwenden weitgehend dasselbe Layout. | Getestet werden überwiegend Farb- und Schriftvarianten, keine drei wirklich unabhängigen visuellen Konzepte. |
| „Lena“ steht auf Start und Lernstand. | Direkter Widerspruch zum SOLL „ohne Namen“. |
| 5/8 Punkte stehen neben dem Notenvorschlag 2−. | Ohne sichtbaren Schlüssel wirkt das Ergebnis unglaubwürdig. |
| Strichlisten und kleine Korrekturzeichen stehen teilweise ohne erklärende Zahlen. | Schnell schön, aber nicht immer schnell verständlich. |
| Alle Ergebnisbilder zeigen ½ statt eines halben Hakens. | Falsche visuelle Semantik ausgerechnet bei Bruchrechnung. |

**Bester Grundstil: Graphit + Marker.**

---

## B.3 Bildschirm 1 – Heute / Start

### Punkte

| Platz | Variante | A | B | C | D | E | F | Gesamt |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| – | V1 Gauth-Referenz | 6 | 7 | 7 | 2 | 1 | 7 | 5,05 |
| **1** | **V2 Heute + Nachbereitung** | **9** | **8** | **8** | **8** | **9** | **9** | **8,55** |
| 2 | V4 Eingebettete Kamera | 9 | 9 | 8 | 7 | 6 | 7 | 7,85 |
| 3 | V3 Diese Woche | 7 | 6 | 8 | 6 | 6 | 10 | 6,95 |
| 4 | V5 Was prüfen wir heute? | 8 | 6 | 8 | 5 | 5 | 10 | 6,90 |

V1 ist nicht wählbar. Seine Bewertung bezieht sich auf die Eignung für **Margino**, nicht auf die Qualität von Gauth für dessen eigene Zielgruppe.

### Einzelkritik

| Variante | Stärkster Punkt | Entscheidender Mangel | Entscheidung |
|---|---|---|---|
| V1 | Sofortiger Fotozugang | Wirkt wie ein Aufgabenlöser und vermittelt keinen Nachbereitungsnutzen. | Ausschließen |
| **V2** | **Verbindet letzte Leistung, nächsten Lernschritt und neue Prüfung.** | Kein Erstnutzungszustand; die kleine Korrekturzeichenreihe ist kryptisch. | **Weiterentwickeln** |
| V3 | Ruhiger, schneller Überblick über mehrere Arbeiten | Kalenderpunkte ohne eindeutige Bedeutung; der runde Auslöser erklärt sich nicht. | Als Mappe-Ansicht verwerten |
| V4 | Sehr klarer Aufnahmeauftrag und sichtbarer Mehrseitenmodus | Die Kamera verdrängt fast den gesamten langfristigen Produktnutzen. | Als zweiter Bildschirm verwenden |
| V5 | Gute Unterscheidung verschiedener Arbeitsarten | Unnötige Entscheidung vor jedem Foto; keine eindeutige Hauptaktion. | Nicht als Start verwenden |

### V2 – Warum sie gewinnt

Die V2 beantwortet unmittelbar drei Elternfragen:

1. Was hat mein Kind zuletzt gemacht?
2. Was davon müssen wir noch gemeinsam ansehen?
3. Wie prüfe ich die nächste Arbeit?

Das ist deutlich stärker als die Marktführer-Logik „Kamera öffnen, Aufgabe lösen, verlassen“.

Die Nachbereitung ist außerdem keine künstliche Beschäftigungsfunktion. Sie gehört zum tatsächlichen Zweck der App.

### V2 – Was ich konkret ändern würde

- „Lena“ durch ein anonymes Profil wie „Fuchs“ ersetzen.
- Statt `✓ 1   ✓ 2   × 3   ½ 4` lieber direkt verständlich: **„2 richtig · 1 teilweise · 1 offen“**. Die einzelnen Zeichen bleiben im Ergebnis.
- „Aufgabe 3 gemeinsam ansehen“ als klar bedienbaren nächsten Schritt darstellen.
- Den konkreten Grund ergänzen: „Nenner wurden mit abgezogen“ – allerdings nur, wenn der Rechenweg diese Diagnose tatsächlich belegt.
- Den Aufnahmebutton mit einem feinen Kamerazeichen versehen.

### Warum V4 nicht gewinnt

V4 ist der beste **Kamerabildschirm**, aber nicht die beste **Startseite**.

Ich widerspreche hier dem älteren SOLL „Start direkt in der Kamera“. Das ist eine übernommene Entscheidung aus dem Vorbild, keine zwingende Produktanforderung.

**[E]** Bei einem Elternprodukt mit Mappe, Nachbereitung und Lernstand ist ein einziger zusätzlicher Tipp zur Kamera vertretbar, wenn die Startseite dafür einen echten Nutzen bietet. Ob dieser zusätzliche Tipp die Aktivierung messbar beeinflusst, muss später getestet werden.

Die Kombination sollte lauten:

**Heute (V2) → Arbeit prüfen → Kamera (V4).**

V5 würde ich nur dann zeigen, wenn die automatische Erkennung zwischen Diktat, Test und gewöhnlicher Hausaufgabe tatsächlich unsicher ist.

**Platz 1 Bildschirm 1: V2.**

---

## B.4 Bildschirm 2 – Ergebnis / Korrektur

### Punkte

| Platz | Variante | A | B | C | D | E | F | Gesamt |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| – | V1 Gauth-Referenz | 6 | 5 | 8 | 2 | 1 | 9 | 5,00 |
| **1** | **V2 Korrektur mit Randzeichen** | **9** | **7** | **8** | **8** | **9** | **9** | **8,35** |
| 2 | V4 Zwei Stellen ansehen | 9 | 7 | 8 | 6 | 8 | 9 | 7,95 |
| 3 | V3 Foto mit Korrekturzeichen | 7 | 6 | 6 | 6 | 9 | 5 | 6,75 |
| 4 | V5 Antwort / Prüfung | 7 | 5 | 8 | 5 | 6 | 10 | 6,65 |

### Einzelkritik

| Variante | Stärkster Punkt | Entscheidender Mangel | Entscheidung |
|---|---|---|---|
| V1 | Durchgehende Lösungserzählung | Das falsche Produktversprechen: lösen statt prüfen. | Ausschließen |
| **V2** | **Eigene, sofort erkennbare Korrektursprache.** | Erklärung räumlich von der Aufgabe getrennt; nächster Schritt fehlt. | **Grundlage übernehmen** |
| V3 | Größte Nähe zur echten korrigierten Arbeit | Unruhige Handschrift, Positionierungsrisiken, schwierige Mehrseitenansicht. | Optional später |
| V4 | Eltern verstehen sofort, worüber gesprochen werden soll. | Gesamtpunkte, Notenvorschlag und Eltern-/Kind-Umschalter fehlen. | Als Fokusansicht übernehmen |
| V5 | Sehr leicht zu programmieren und gut lesbar | Tabellenartige Verwaltung statt verständlicher Lernhilfe. | Verwerfen |

### V2 – Das stärkste Markenmotiv des gesamten Projekts

Die Kombination aus

- vertikaler Randlinie,
- eigenen Korrekturzeichen,
- zeilenweise angeordneten Aufgaben,
- Punkten rechts und
- großem Gesamtergebnis

ist die überzeugendste visuelle Übersetzung von **Margino – die zweite Meinung am Heftrand**.

Das ist deshalb gut, weil dafür weder Papiertextur noch Retro-Nostalgie benötigt wird.

Die Randlinie ist ein funktionales Gestaltungselement und kein dekorativer Verweis auf Schulmaterialien.

Ich würde sie allerdings etwas zurücknehmen. Sie muss die Korrekturzeichen und die Aufgaben optisch trennen, nicht den gesamten Bildschirm in zwei Teile schneiden.

### V2 – Vier ernsthafte Probleme

#### 1. Der Notenvorschlag beschädigt die Glaubwürdigkeit

**[S]** 5 von 8 Punkten entsprechen 62,5 %.

**[G]** Deutsche Notenschlüssel unterscheiden sich abhängig von Schule, Lehrkraft, Fach und konkreter Arbeit. Ein bundesweit einheitlicher Schlüssel für diese Situation existiert nicht.

**[E]** Ein Notenvorschlag von 2− bei 62,5 % wird viele Eltern dennoch irritieren. Besonders problematisch ist, dass die App den zugrunde liegenden Schlüssel nicht zeigt.

Der Entwurf muss deshalb beispielsweise so aussehen:

> **5 von 8 Punkten**  
> Notenvorschlag 4 · Schlüssel ansehen

Dabei ist die 4 nur ein Beispiel für einen ausdrücklich ausgewiesenen Schlüssel. Die App darf nicht suggerieren, die richtige Schulnote sicher zu kennen.

#### 2. Die KI behauptet einen Rechenweg, den sie eventuell nicht gesehen hat

„Die Nenner wurden abgezogen“ klingt wie eine gesicherte Diagnose.

Aus dem Ergebnis `4/2` ergibt sich diese Vermutung zwar naheliegend. Sie ist aber nicht zwingend bewiesen, wenn nur das Endergebnis vorliegt.

Besser:

- Bei sichtbarem Rechenweg: „Hier wurden Zähler und Nenner einzeln abgezogen.“
- Bei bloßer Ergebnisvermutung: „Möglicherweise wurden die Nenner mit abgezogen.“
- Bei unsicherer Erkennung: „Ich lese hier 4/2. Stimmt das?“

Das ist ein wichtiger Qualitätsunterschied zwischen einem hübschen KI-Produkt und einem vertrauenswürdigen Prüfwerkzeug.

#### 3. Es fehlt die Möglichkeit, der Korrektur zu widersprechen

Alle gezeigten Ergebnisvarianten behandeln die KI-Ausgabe praktisch als endgültig.

Das ist für handschriftliche Hausaufgaben ein Fehler.

Eltern müssen mindestens folgende Wege haben:

| Situation | Erforderliche Aktion |
|---|---|
| Zahl falsch erkannt | Erkannte Antwort ändern |
| Aufgabe falsch aufgeteilt | Aufgabe neu zuordnen |
| Rechnung richtig, aber anders gelöst | Bewertung beanstanden |
| Foto unleserlich | Seite erneut aufnehmen |
| Punkteverteilung stimmt nicht | Punkte anpassen |

Diese Funktionen müssen nicht alle dauerhaft sichtbar sein. Sie gehören in eine Detailansicht der jeweiligen Aufgabe.

#### 4. Die Nachbereitung endet am wichtigsten Bildschirm

V2 erklärt den Fehler, bietet darunter aber keine erkennbare Fortsetzung.

Gerade hier muss die App ihre Differenzierung zeigen:

**„3 passende Übungen starten“**

Nicht „Mehr erfahren“, nicht „KI fragen“ und nicht eine dauerhaft geöffnete Chatzeile.

### V3 – Die verführerischste, aber riskanteste Variante

Als App-Store-Bild könnte eine echte Arbeit mit sauber positionierten Korrekturzeichen erheblich eindrucksvoller wirken als eine Aufgabenliste.

Das macht sie noch nicht zur besten regulären Bedienoberfläche.

**[E]** Schwierige Fälle sind insbesondere:

- schräg fotografierte Seiten,
- mehrere Aufgaben in einer Zeile,
- Rechnungen mit seitlichen Nebenrechnungen,
- durchgestrichene Antworten,
- ungleichmäßige Handschrift,
- Aufgaben über mehrere Seiten.

Die reine SVG-/SwiftUI-Darstellung von Zeichen ist dabei der einfache Teil. Die verlässliche Zuordnung zur richtigen Stelle ist das eigentliche Problem.

Hinzu kommt ein Konflikt mit dem Datenschutzkonzept: Soll das Foto nach der Analyse tatsächlich verworfen werden, steht es für eine spätere Foto-Korrekturansicht nicht mehr zur Verfügung. Das muss vor der Implementierung entschieden werden.

### V4 – Die beste Ergänzung

„2 Stellen ansehen“ ist eine ausgezeichnete Überschrift für Eltern unter Zeitdruck.

Ich würde V4 nicht als eigene Ergebnisarchitektur auswählen, sondern als Filter in V2:

**Alle Aufgaben · Nur offene Stellen**

Dann erhält man die Übersicht von V2 und die Konzentration von V4, ohne zwei verschiedene Ergebnisbildschirme entwickeln zu müssen.

**Platz 1 Bildschirm 2: V2.**

---

## B.5 Bildschirm 3 – Lernstand

### Punkte

| Platz | Variante | A | B | C | D | E | F | Gesamt |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| – | V1 Gauth-Referenz | 5 | 5 | 7 | 1 | 1 | 10 | 4,60 |
| **1** | **V2 Fehler-Strichliste** | **8** | **8** | **8** | **8** | **9** | **9** | **8,30** |
| 2 | V3 Punkte je Fach | 7 | 5 | 8 | 5 | 5 | 10 | 6,45 |
| 3 | V4 Entwicklungskurve | 6 | 5 | 8 | 6 | 6 | 9 | 6,40 |
| 4 | V5 Monatskalender | 4 | 4 | 6 | 3 | 6 | 9 | 5,10 |

### Einzelkritik

| Variante | Stärkster Punkt | Entscheidender Mangel | Entscheidung |
|---|---|---|---|
| V1 | Vergangene Fragen wiederfinden | Kein tatsächlicher Lernstand. | Ausschließen |
| **V2** | **Eigene Fehlerarten mit unmittelbar passenden Lernaktionen.** | Häufigkeiten ohne Bezugsgröße und unklare Zusammenfassung. | **Weiterentwickeln** |
| V3 | Fächer schnell vergleichbar | Generisches Statistik-Dashboard; Vergleich unterschiedlicher Arbeiten problematisch. | Als untergeordnete Ansicht |
| V4 | Konkrete Aussage zu einer Verbesserung | Die Kurve besitzt keine lesbare Skala und kaum prüfbare Aussage. | Text übernehmen, Kurve verwerfen |
| V5 | Regelmäßigkeit der Nutzung erkennbar | Misst hauptsächlich Aktivität statt Lernen. | Nicht weiterverfolgen |

### V2 – Die Strichliste ist eine gute Idee

Ich würde sie ausdrücklich behalten.

Sie hat drei Vorteile:

- Sie passt zur Bildwelt der Korrekturzeichen.
- Sie unterscheidet sich von den üblichen Fortschrittsringen und Balkendiagrammen.
- Sie zeigt, dass Margino die einzelnen Fehler ernst nimmt und nicht bloß einen Durchschnitt ausrechnet.

Aber die aktuelle Umsetzung reicht inhaltlich nicht.

### Problem 1: Drei häufige Fehlerarten, vier angezeigte Fehlerarten

**[S]** Im Entwurf steht „3 Fehlerarten kommen öfter vor“, darunter stehen vier Arten mit sieben, fünf, vier und einem Strich.

Das muss nicht rechnerisch falsch sein: Eine einzelne Beobachtung ist vermutlich nicht „häufig“. Die Trennung wird aber nicht erklärt.

Besser:

> **3 wiederkehrende Fehler**  
> Zuletzt außerdem einmal aufgefallen: Vorzeichen.

Oder noch besser: Die große 3 ganz weglassen und stattdessen den wichtigsten tatsächlichen Lernbedarf groß darstellen.

### Problem 2: Absolute Fehlerzahlen sind keine zuverlässige Lernstandsmessung

Beispiel:

| Fehlerart | Fehler | Passende Aufgaben | Anteil |
|---|---:|---:|---:|
| Nenner falsch behandelt | 7 | 70 | 10 % |
| Antwortsatz fehlt | 5 | 6 | 83,3 % |
| Komma fehlt | 4 | 40 | 10 % |

Das sind **frei gewählte Rechenbeispiele**, keine Nutzerdaten.

Nach eurer gegenwärtigen Strichliste wäre der Nennerfehler die wichtigste Baustelle. Nach dem Anteil der betroffenen Aufgaben wäre der fehlende Antwortsatz wesentlich auffälliger.

Auch der Anteil allein genügt noch nicht: Die Aufgaben müssen vergleichbar sein, und kleine Stichproben müssen erkennbar bleiben.

Darum:

**Strichliste behalten, Bezugsgröße ergänzen.**

Beispiel:

| Beobachtung | Häufigkeit | Nächste Handlung |
|---|---|---|
| Nenner mit abgezogen | 3 von 8 Aufgaben | Gemeinsam ansehen |
| Antwortsatz fehlt | 2 von 6 Textaufgaben | Antwortsätze üben |
| Vorzeichen vertauscht | 1 von 5 Aufgaben | Beispiel ansehen |

### Problem 3: Die gelben Aktionen sind nicht konsequent

„3 Übungen“, „Merksatz“ und „Diktat üben“ liegen auf derselben Ebene, bezeichnen aber unterschiedliche Dinge:

- Anzahl von Aufgaben,
- Erklärungstyp,
- Lernaktivität.

Das ist gestalterisch und sprachlich uneinheitlich. Außerdem entstehen mehrere konkurrierende Aktionsknöpfe.

Besser:

- Alle Fehlerzeilen führen über einen normalen Pfeil zur Detailansicht.
- Die wichtigste empfohlene Übung erhält den einzigen schwarzen Hauptknopf.
- Gelb markiert nur die entscheidende Stelle innerhalb eines Beispiels.

### V3 – Vorsicht vor Fächervergleichen

„Mathe 62 %, Deutsch 74 %, Englisch 90 %“ sieht vertraut und überzeugend aus.

Aber was genau bedeuten die Zahlen?

- Anteil erreichter Punkte?
- Durchschnitt einzelner Arbeiten?
- Anteil vollständig richtiger Aufgaben?
- Nur kontrollierte oder auch geübte Aufgaben?
- Wie wird ein Diktat mit einem Mathematiktest verglichen?

Ohne nachvollziehbare Definition ist das eher eine Statistikattrappe.

**[E]** Eine App darf in diesem Bereich lieber weniger zeigen und dafür jede Zahl erklären können.

### V4 – Gute Aussage, schlechte Grafik

Der beste Inhalt dieser Variante ist:

> Brüche: 3 von 4 Aufgaben jetzt richtig, vor 4 Wochen 1 von 4.

Das ist verständlicher als die gesamte darüberliegende Kurve.

Der Kurve fehlen konkrete Zeitpunkte, Referenzwerte und eine erkennbare Größenordnung. Man könnte sie praktisch durch jede beliebige aufsteigende Linie ersetzen.

Ich würde die Aussage behalten und die Kurve streichen.

### V5 – Falsches Optimierungsziel

Ein Monatskalender mit erledigten Tagen ist sinnvoll, wenn die regelmäßige Nutzung selbst der Zweck des Produkts ist.

Bei Margino wäre ein Kind, das weniger Hilfe benötigt, möglicherweise ein Erfolg. Die App sollte nicht die Zahl fotografierter Hausaufgaben zur wichtigsten Erfolgsmetrik machen.

**Platz 1 Bildschirm 3: V2.**

---

## B.6 Abstand zum Marktführer

Das ältere SOLL fordert mindestens vier von sechs sichtbaren und drei von sechs strukturellen Unterschieden.

Der Auftrag liefert dafür keine operationalisierte Zwölferliste. Ich lege deshalb folgende eigene, vorab nachvollziehbare Prüfkriterien zugrunde **[E]**.

**Sichtbar:** Farbwelt, dominantes Element, Typografie-Hierarchie, Symbolsprache, Hauptaktion, Navigation.

**Aufbau:** Bildschirmzweck, erste Handlung, Informationsreihenfolge, Inhaltseinheit, nächster Bedienweg, dauerhafte Interaktionselemente.

Verglichen wird mit den gelieferten V1-Nachzeichnungen und der Gauth-Beschreibung, nicht mit einer aktuell extern geprüften Gauth-Version.

| Sieger | Sichtbar anders | Aufbau anders | Besteht? | Wesentlicher Unterschied |
|---|---:|---:|---|---|
| Start V2 | 6/6 | 5/6 | Ja | Arbeitsstand statt Vollbildkamera |
| Ergebnis V2 | 5/6 | 5/6 | Ja | Korrektur mehrerer Aufgaben statt Lösung einer Frage |
| Lernstand V2 | 5/6 | 5/6 | Ja | Fehlerarten mit Übungen statt chronologischem Verlauf |

Der Abstand ist ausreichend. Keine dieser drei Varianten muss künstlich weiter vom Marktführer wegdesignt werden.

**V4 der Startseite** wäre als primäre Startseite wesentlich näher an Gauth. Als nachgelagerter Kamerabildschirm ist diese funktionale Ähnlichkeit dagegen sinnvoll.

## B.7 Gegenlesen der Funktionsliste Gauth gegen Margino

Die Liste ist als Ausgangspunkt brauchbar, aber zu stark aus Sicht eines Aufgabenlösers gedacht. Für ein Prüfprodukt fehlt vor allem die Möglichkeit, **die Prüfung selbst zu überprüfen**.

| Funktion | Im SOLL enthalten? | Meine Entscheidung [E] |
|---|---|---|
| Ganze Arbeit statt einzelner Aufgabe | Ja | Kernfunktion beibehalten |
| Mehrere Seiten | Ja | Beibehalten, zusätzlich Reihenfolge ändern und Seite ersetzen |
| Fach automatisch erkennen | Ja | Beibehalten, manuell korrigierbar machen |
| Erkannte Aufgabe und Antwort bestätigen | Nicht ausreichend beschrieben | **Vor Veröffentlichung erforderlich** |
| Unleserlich statt falsch | Teilweise | Eigener Zustand je Aufgabe erforderlich |
| Alternative richtige Lösungswege | Nicht ausreichend beschrieben | **Vor Veröffentlichung berücksichtigen** |
| Teilpunkte und Bewertungskriterien | Teilweise | Sichtbar und korrigierbar machen |
| Notenschlüssel | Ja | Direkt aus dem Ergebnis erreichbar machen |
| Kindgerechte Erklärung | Ja | Als echte zweite Inhaltsdarstellung entwickeln |
| Nachfragen je Aufgabe | Ja | Kontextbezogen, keine permanente Chatzeile |
| Drei Übungen | Ja | Deren Antworten später erneut prüfen können |
| Wiederholung nach einer Woche | Ja | Verschiebbar und abschaltbar machen |
| Typische Fehler | Ja | Vergleichbare Aufgaben und Datenbasis anzeigen |
| Quellen der Lernstandsaussagen | Nicht ausreichend beschrieben | Von jedem Fehler zu den betroffenen Aufgaben zurückführen |
| Datenschutz beim Fotografieren | Teilweise | Namen möglichst vor der Übertragung entfernen |
| Gratisverbrauch bei Teilfehlern | Nicht ausreichend beschrieben | Klare, faire Regel für teilweise unlesbare Arbeiten |

Zwei Formulierungen im bestehenden Vergleich würde ich streichen:

1. **„Nur Rotstift“** ist ohne umfassende Marktprüfung nicht belastbar. Besser: „In den ausgewerteten Gauth-Aufnahmen nicht beobachtet.“
2. **„Alles bleibt auf dem iPhone“** ist wörtlich nicht richtig, wenn Fotos zur externen Auswertung gesendet werden. Lokale dauerhafte Speicherung und ausschließlich lokale Verarbeitung sind verschiedene Aussagen.

Die korrekte Produktbeschreibung hängt von der tatsächlichen technischen Umsetzung ab. Wenn sie dem SOLL entspricht, wäre eine mögliche Formulierung:

> Deine Mappe bleibt auf diesem iPhone. Fotos werden zur Prüfung übertragen und anschließend nicht dauerhaft gespeichert.

Der zweite Satz darf erst verwendet werden, wenn die tatsächliche Verarbeitung einschließlich externer Anbieter, Protokollierung und Löschfristen geprüft ist.

---

# (C) Gesamturteil

## C.1 Beste Lösung je Bereich

Meine eigenen Entwürfe erhalten keinen automatischen Vorrang. Sie sind außerdem statisches HTML, während eure Entwürfe als gerenderte Bilder vorliegen. Der direkte Vergleich ist daher ein Konzept- und Gestaltungsurteil, kein getesteter Usability-Vergleich.

| Bereich | Beste eigene Lösung | Beste eurer Lösungen | Gesamtsieger [E] | Begründung |
|---|---|---|---|---|
| **Grundstil** | Korrekturspur | Graphit + Marker | **Euer Graphit + Marker** | Ruhiger, erwachsener, unverwechselbarer im bestehenden App-Portfolio. Gelb funktioniert als Textmarker besonders überzeugend. |
| **1 – Heute** | 1-b Weiterarbeiten | V2 Heute + Nachbereitung | **Eure V2** | Die leichtere Übersicht aus Ergebnis und Nachbereitung ist im täglichen Gebrauch stärker als meine textreichere Variante. |
| **2 – Ergebnis** | 2-a Prüfprotokoll | V2 Korrektur mit Randzeichen | **Meine 2-a** | Bessere Verbindung von Fehler und Erklärung, sichtbarer Schlüssel, eindeutige nächste Handlung. Eure Randlinie würde ich ergänzen. |
| **3 – Lernstand** | 3-a Fehlerprofil | V2 Fehler-Strichliste | **Meine 3-a** | Die Bezugsgröße, das konkrete Beispiel und die eindeutige Übungsempfehlung machen aus der Strichliste eine belastbarere Lernhilfe. |

### Verbindliche Empfehlung für den nächsten Entwurfsdurchgang

| Bestandteil | Übernehmen |
|---|---|
| Farbwelt | Euer Graphit + Marker |
| Schrift | SF Pro für Inhalte, SF Pro Rounded für große Zahlen |
| Start, erste Nutzung | Meine 1-a, in Graphit + Marker |
| Start, wiederkehrende Nutzung | Eure 1-V2 |
| Kamera | Eure 1-V4 als nachgelagerter Bildschirm |
| Korrektur für Eltern | Meine 2-a mit eurer feinen Randlinie |
| Korrektur fürs Kind | Meine 2-b |
| Filter „Nur offene Stellen“ | Idee aus eurer 2-V4 |
| Lernstand | Meine 3-a mit eurer Strichlistenidee |
| Entwicklung einer Fehlerart | Meine 3-b als Detailansicht |
| Menüleiste | Vier echte, unterscheidbare Liniensymbole |

### Empfohlene endgültige Designvariablen

```css
:root {
  --bg: #FFFFFF;
  --card: #F6F7F9;
  --fg: #111216;
  --mute: #6B7280;
  --line: #ECEDF0;
  --ac: #FFE638;
  --onac: #111216;
  --hl: #FFF5AD;
  --r: 20px;
  --font: -apple-system, "SF Pro Text", Inter, Arial, sans-serif;
  --num: ui-rounded, "SF Pro Rounded", -apple-system, sans-serif;
}
```

Gelb darf dabei nicht einfach sämtliche pinken Elemente meiner HTML-Entwürfe ersetzen. Gelbe Schrift oder gelbe dünne Linien auf Weiß wären schlecht erkennbar.

| Verwendung | Endgültige Farbe |
|---|---|
| Hauptknopf | Schwarz |
| Hauptknopf-Text | Weiß |
| Haken, halber Haken, Kreuz | Schwarz, unterschiedliche Form |
| Aktiver Menüpunkt | Schwarz, stärkeres Symbol |
| Inaktiver Menüpunkt | Nebentext-Grau |
| Randlinie | Feines neutrales Grau |
| Entscheidend falscher Rechenschritt | Schwarzer Text, gelbe Unterlegung |
| Empfohlene Übung | Schwarzer Text, keine gelbe Etikette |
| Notenvorschlag | Schwarz, ohne farbige Pille |
| Profil | Unauffälliges Liniensymbol und anonymer Profilname |

So bleibt das Gelb ein **Textmarker mit Bedeutung**, nicht die übliche Akzentfarbe eines App-Baukastens.

## C.2 Maximal fünf Verbesserungen

| Priorität | Verbesserung | Konkrete Umsetzung | Warum |
|---:|---|---|---|
| **1** | **Korrektur überprüfbar machen** | Erkannte Antwort, Originalaufgabe, Punktvergabe und Notenschlüssel zugänglich machen. „Nicht lesbar“ von „falsch“ trennen. Änderungen und Beanstandungen ermöglichen. | Eine überzeugende, aber falsche Korrektur zerstört das Vertrauen in das gesamte Produkt. |
| **2** | **Visuelles System konsequent vereinfachen** | Graphit + Marker festlegen. Alle gelben Etiketten entfernen. Eigene Haken, echter halber Haken, Kreuz und vier unterschiedliche Menüsymbole. Gelb nur an inhaltlich wichtigen Stellen. | Der größte noch sichtbare Unterschied zwischen dem derzeitigen Prototypen und einem hochwertigen Studio-Entwurf. |
| **3** | **Heute, Kamera und Nachbereitung trennen** | Erstnutzung mit Beispiel und drei Gratisprüfungen; danach V2 als Heute-Seite. Kamera V4 einen Tipp entfernt. Im Ergebnis eine eindeutige Fortsetzung zur Übung. | Verbindet schnelle Aktivierung mit einem wiederkehrenden Nutzen, ohne einen künstlichen Nutzungszwang zu erzeugen. |
| **4** | **Lernstand fachlich belastbar machen** | Strichlisten mit vergleichbaren Aufgaben, Zeitraum, konkreten Fundstellen und ausreichend vorsichtigen Entwicklungsaussagen ergänzen. | Erst dadurch ist der Lernstand ein echter Vorteil gegenüber einem bloßen Aufgabenarchiv. |
| **5** | **Datenschutzversprechen und Elternrolle konsistent machen** | Keine echten Kindernamen in Entwürfen. Namen möglichst vor dem Versand entfernen. Übertragung und lokale Speicherung getrennt erklären. KI-Vorschlag kenntlich machen. | Die App verarbeitet besonders vertrauensbedürftige Inhalte. Widersprüchliche Aussagen sind hier keine harmlose Textschwäche. |

---

**Mein Schlussurteil [E]:** Ihr habt bereits eine tragfähige Designrichtung gefunden. Ich würde keine vierte Runde mit neuen Farben, weiteren Kartenformen oder noch mehr Startseitenvarianten finanzieren.

Graphit + Marker, die Korrektur am Rand und die Fehler-Strichliste ergeben zusammen eine erkennbare eigene Produktsprache.

Der nächste Qualitätssprung entsteht nicht durch mehr Gestaltung, sondern durch **präzisere und vertrauenswürdigere Rückmeldungen**.

Gauth beantwortet im Kern die Frage: *Wie löst man diese Aufgabe?*

Margino sollte drei andere Fragen beantworten:

**Was stimmt schon? Wo liegt der Fehler? Wie kann ich meinem Kind jetzt helfen?**

Wenn alle drei Bildschirme diese Fragen konsequent bedienen, bekommt Margino eine eigenständige Identität und einen nachvollziehbaren Grund für wiederkehrende Nutzung.
