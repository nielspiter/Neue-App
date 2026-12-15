# Bewertung Entwürfe v3 – Rezepte & Wochenplan (Arbeitsname Rezeptheft)

Stand 15.12.2026 · verbindlich: `koordination/DESIGN_STANDARD.md` (Inhaber 14.12.2026, cznay1) · Quelle `entwuerfe.json`, Seite `auswahl.html`, Bilder `bilder/` (Stil „Safranfaden“), Graustufen `bilder/grau/`.

Aufbau und Inhalt je Bildschirm = Astras Platz 1 aus der Blindwahl Runde 3 (`cznay1:docs/qualitaet/gegenlesen/frage-design-rezepte-3.md` Abschnitt 2, Zuordnung X/Y/Z über `../r3-schluessel.json`) plus ihre zwei Übernahmen; dazu Astras offene Einwände aus Runde 2 (`frage-design-rezepte-2.md` Abschnitt 4) und die Punkte des Claude-Prüfers (`../r3-claude-blind.md`). Das Aussehen ist neu nach dem Standard; der Stil „Bonschiene“ (v2) ist abgelöst.

Gewichte: A Hauptaufgabe schnell 25 · B lesbar im Einsatz 20 · C ehrlich 15 · D vertrauter Ablauf 10 · E eigenständig / kein KI-Look 20 · F baubar 10; je 1–5, Summe = gewichteter Mittelwert. A = Platz 1, B = Alternative, C = Nachzeichnung des Marktführers ReciMe (nie Platz 1, Punkte aus v2).

Sperrregeln Platz 1: ≥ 4 von 6 sichtbaren Punkten anders, ≥ 3 von 6 Aufbau-Punkten a–f anders (a Hauptelement, b Reihenfolge, c Auswertung, d Hauptknöpfe, e Gruppierung/Menge, f Aufteilung der Bildschirme), A ≥ 4.
Ehrlich vermerkt: Schrift (iOS-Systemschrift) und Symbole (SF Symbols) sind jetzt **gleich** wie beim echten ReciMe – das verlangt der Standard. Der Abstand kommt aus Aufbau, Formen, Farbe (kein schwarzer Balken, kein rotes rundes Plus, Safran statt Rot) und Wortwahl.

## 1. Bewerter 1 (App-Chat, Claude)

### Start

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Heute groß, Woche und Einkauf dazu **(Platz 1)** | 5 | 5 | 5 | 5 | 5 | 4 | 4.90 |
| B · Heute frei: zuletzt Gespeichertes groß | 5 | 5 | 5 | 4 | 4 | 5 | 4.70 |
| C · Fotokarten im 2er-Raster (Marktführer) | 4 | 3 | 3 | 5 | 1 | 4 | 3.15 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b anders, c anders, d anders, e anders, f gleich → **5/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 X = astra-a „Jetzt kochen“-Block. Übernahme 1: Y (claude): „Rezept“ als zweiter Weg neben „Jetzt kochen“. Übernahme 2: Z (astra-b): zuletzt Gespeichertes als Hauptinhalt, wenn heute nichts geplant ist → Alternative B und Liste „Zuletzt gespeichert“.

### Rezept speichern

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Nach Quellen geordnet, erkannter Link oben **(Platz 1)** | 5 | 5 | 5 | 5 | 4 | 4 | 4.70 |
| B · Ohne kopierten Link: Eingabefeld zuerst | 4 | 5 | 5 | 5 | 4 | 5 | 4.55 |
| C · Blatt mit Symbol-Kreisen (Marktführer) | 4 | 4 | 3 | 5 | 1 | 5 | 3.45 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 X = astra-b „Quellen in Gruppen“. Übernahme 1: Y (astra-a): erkannter Link und Kontingent direkt zusammen. Übernahme 2: Z (claude): wann ein Import zählt, welche Quelle Plus braucht – direkt an jeder Quelle statt Sternchen-Legende.

### Rezept prüfen (nach dem Import)

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Rückfrage genau an der Zutat **(Platz 1)** | 5 | 5 | 5 | 5 | 4 | 4 | 4.70 |
| B · Eine große Frage oben | 4 | 5 | 5 | 4 | 4 | 4 | 4.35 |
| C · Bild, Titel, Liste, „Importieren“ oben (Marktführer) | 4 | 3 | 2 | 5 | 1 | 4 | 3.00 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 Z = astra-a „Rückfrage an der Zutat“. Übernahme 1: X (astra-b): „Ohne Größe übernehmen“. Übernahme 2: Y (claude): Original direkt an der Rückfrage („Im Original steht nur …“, „Original ansehen“).

### Rezept-Ansicht

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Arbeitsunterlage: Zutaten zuerst **(Platz 1)** | 5 | 5 | 5 | 5 | 4 | 5 | 4.80 |
| B · Umschalter Zutaten / Zubereitung | 4 | 5 | 5 | 5 | 4 | 5 | 4.55 |
| C · Großes Foto, Nährwerte, Reiter (Marktführer) | 4 | 3 | 3 | 5 | 1 | 4 | 3.15 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl gleich → **3/6 anders**; Aufbau a anders, b anders, c anders, d anders, e anders, f gleich → **5/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 Y = astra-a „ruhige Rezeptseite“. Übernahme 1: X (claude): Herkunft sichtbar und antippbar. Übernahme 2: Z (astra-b): Mengen fett im Schritttext.

### Kochmodus

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Riesiger Schritt, große Weiter-Fläche **(Platz 1)** | 5 | 5 | 5 | 5 | 5 | 4 | 4.90 |
| B · Timer läuft (Zustand) | 5 | 5 | 5 | 4 | 4 | 4 | 4.60 |
| C · Schrittansicht mit Punkte-Leiste (Marktführer) | 4 | 4 | 4 | 5 | 1 | 4 | 3.50 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 X = claude (v2-Kochmodus). Übernahme 1: Y (astra-a): Schritt-Titel + Ziel in Worten. Übernahme 2: Z (astra-b): „etwa 18 Min · ungefähre Garzeit“ getrennt vom Timer (Alternative B zeigt den laufenden Timer).

### Wochenplan

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Ganze Woche als Liste **(Platz 1)** | 5 | 5 | 5 | 5 | 4 | 5 | 4.80 |
| B · Wochenstreifen oben, ein Tag offen | 4 | 5 | 5 | 5 | 4 | 5 | 4.55 |
| C · Tage untereinander mit Mahlzeiten (Marktführer) | 4 | 3 | 3 | 5 | 1 | 4 | 3.15 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 Y = claude (Wochenliste). Übernahme 1: X (astra-b): Dauer, Portionen, „Ändern“ beim Tag (Alternative B). Übernahme 2: Z (astra-a): weitere Mahlzeit an belegten Tagen (Tipp auf den Tag), freie Tage „Rezept einplanen“.

### Einkaufsliste

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Helle Arbeitsliste nach Gängen **(Platz 1)** | 5 | 5 | 5 | 5 | 5 | 4 | 4.90 |
| B · Im Laden: ein Gang pro Bildschirm | 5 | 5 | 5 | 4 | 4 | 4 | 4.60 |
| C · Liste nach Gang, nicht zusammengezählt (Marktführer) | 3 | 3 | 3 | 5 | 1 | 4 | 2.90 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl anders → **4/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 X = astra-a „helle Arbeitsliste“. Übernahme 1: Y (claude): Rückgängig direkt nach dem Abhaken. Übernahme 2: Z (astra-b): Menge nach Rezepten aufschlüsseln (aufgeklappt bei „3 Zitronen“).

### Kochbücher

| Variante | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| A · Suche zuerst, Bücher als Inhaltsverzeichnis **(Platz 1)** | 5 | 5 | 5 | 5 | 4 | 5 | 4.80 |
| B · Regal mit Buchrücken | 4 | 4 | 5 | 4 | 5 | 3 | 4.25 |
| C · Bildcollagen im 2er-Raster (Marktführer) | 4 | 3 | 3 | 5 | 1 | 4 | 3.15 |

Sperrregel Platz 1: sichtbar Farbwelt anders, Schrift gleich, Formen anders, Symbole gleich, Anordnung anders, Wortwahl gleich → **3/6 anders**; Aufbau a anders, b gleich, c anders, d anders, e anders, f gleich → **4/6 anders**; A = 5 → bestanden.
Grundlage: Astras Platz 1 X = claude (Suche + Inhaltsverzeichnis). Übernahme 1: Y (astra-a): „Kochbuch anlegen“ ausgeschrieben. Übernahme 2: Z (astra-b): ein Buch klappt mit kurzer Vorschau auf.

## 2. Prüfung DESIGN_STANDARD §4 – automatisch

Geprüft per Skript: Farbwerte der drei Stile, berechnete Stile aller Entwürfe in Chromium (Playwright) und Pixel der Platz-1-Bilder.

| Stil | Hintergrund | Karten/Flächen | Hintergrund erlaubt? | Akzent (hell) | Farbton/Sättigung/Helligkeit | verbotene Familie? | nächste reservierte Akzente (ΔE2000) |
|---|---|---|---|---|---|---|---|
| Safranfaden | #F6F7F9 | #FFFFFF | ja | #F59614 | 35° / 92 % / 52 % | nein | VentoMap 17, Zutatenklar 17, Estimaro 27 |
| Wasserblau | #FFFFFF | #F6F7F9 | ja | #3B7BF5 | 219° / 90 % / 60 % | nein | Kilovia 15, Murento 17, Sepalio 18 |
| Rote Bete | #FFFFFF | #FFFFFF | ja | #D936B5 | 313° / 68 % / 53 % | nein | Pakuno 14, Folenda 15, Fonotinta 17 |

Berechnete Schrift aller Textelemente (Chromium, 16 Entwürfe + 3 Stilbilder): "SF Pro Display", "SF Pro Text", -apple-system, BlinkMacSystemFont, "Inter Display", Inter, "Helvetica Neue", sans-serif | "SF Pro Text", "SF Pro Display", -apple-system, BlinkMacSystemFont, Inter, "Helvetica Neue", sans-serif. 
Serifenschrift: keine (SF Pro ist im Testrechner nicht vorhanden, gezeichnet wurde mit der Ersatzschrift Inter / Inter Display; auf dem iPhone SF Pro).
Berechneter Seitenhintergrund (.rz) aller Entwürfe: rgb(246, 247, 249), rgb(255, 255, 255).

| Bild (Platz 1, Stil Safranfaden) | Anteil warmer Creme-/Beige-Pixel | größte Farbfläche |
|---|---|---|
| einkauf-p1.jpg | 2.5 % | rgb(240, 240, 248) |
| kochbuecher-p1.jpg | 0.4 % | rgb(240, 240, 248) |
| kochmodus-p1.jpg | 0.1 % | rgb(240, 240, 248) |
| plan-p1.jpg | 0.4 % | rgb(248, 248, 248) |
| pruefen-p1.jpg | 0.7 % | rgb(240, 240, 248) |
| rezept-p1.jpg | 0.7 % | rgb(240, 240, 248) |
| speichern-p1.jpg | 0.6 % | rgb(248, 248, 248) |
| start-p1.jpg | 1.8 % | rgb(248, 248, 248) |

Ergebnis: **bestanden** für alle drei Stile – Hintergrund Weiß bzw. kühles Hellgrau (#F6F7F9), keine verbotene Farbfamilie als Akzent, keine Serifen. Creme-/Beige-Anteil ≤ 2,5 % je Bild (nur Herkunft-Pillen und aktiver Reiter in heller Safran-Tönung, kein Hintergrund). Keine Großbuchstaben-Etiketten, keine dicken Rahmen, keine dunklen Bänder (einzige dunkle Fläche: die „Weiter“-Fläche im Kochmodus als Hauptknopf), keine Zackenkanten/Stempel/Papier.

**Akzentfamilie (offen gemeldet):** Alle 10 Familien des Standards sind im Stilregister schon belegt (Schwarz: Homevia, Margino · Kobalt: Kilovia · Himmelblau: Murento · Violett: Sepalio · Lila-Pink: Pakuno, Folenda, Fonotinta · Koralle: Zyklus · Orange: Zutatenklar, Estimaro · Petrol: Finmetra · Limette: Metriva · Gelb: VentoMap). Eine doppelungsfreie Wahl gibt es nicht. Gewählt wurde deshalb nach größtem Farbabstand (ΔE2000) zu allen reservierten Akzenten: Safran #F59614 liegt zwischen Orange und Gelb (Farbton 35°), nächste Nachbarn VentoMap und Zutatenklar mit je ΔE ≈ 17; zum Vergleich Wasserblau 15 (Kilovia), Rote Bete 14 (Pakuno). Unterschied zu VentoMap: Safran ist orange-gold statt Signalgelb, keine Karte, Akzent nur punktuell. Unterschied zu Zutatenklar (auch Essen): Zutatenklar nutzt Mandarine als Knopf- und Markierfarbe, hier ist der Hauptknopf schwarz. Entscheidung über die Familie bitte durch die Steuerung (Stilregister).

## 3. Blindtest (DESIGN_STANDARD §4: Claude-Unteragent und Astra)

_frei – Tafeln liegen bereit (Start je Stil, Platz 1 in zwei Tafeln, Graustufen Platz 1 gegen Marktführer, Ähnlichkeits-Tafel mit Fonotinta und Estimaro)._

| Frage | Claude-Unteragent | Astra |
|---|---|---|
| (a) leicht, modern, hochwertig wie eine aktuelle Spitzen-App? | | |
| (b) menschliches Design-Studio oder KI-Standard? | | |
| (c) ähnelt es einer unserer anderen Apps? | | |
| Graustufen: andere App oder Kopie des Marktführers? (8 Bildschirme) | | |

## 4. Grenzen

- Gezeichnet mit Inter/Inter Display, weil SF Pro im Testrechner fehlt; auf dem iPhone wirkt es mit SF Pro etwas enger und ruhiger.
- Die Marktführer-Nachzeichnung ist die aus v2 (neutral eingefärbt: weiß, schwarze Leiste, rotes Plus), keine echten Bildschirmfotos.
- Speisebilder sind weiche Farbflächen als Platzhalter, keine Fotos.
- Der neue App-Name (Wahl läuft) steht in den Entwürfen nicht; oben stehen Bildschirm-Titel wie „Diese Woche“.

## 5. Runde 2 (15.12.2026, nach Blindtest Astra `frage-design-rezepte-4` und `blindtest-claude.md`)

Blindtest Runde 1: Astra (a) nein* / (b) **KI** / (c) nein → nicht bestanden; Claude-Unteragent (a) ja / (b) menschlich knapp / (c) nein. Gemeinsame Gründe: kein Essen sichtbar, unscharfe Farbflecken wie Platzhalter, Kartenstapel, zu viele gleich inszenierte Zahlen, zu viel Erklärtext, schwerer schwarzer Kochmodus-Block. (*Astra: leicht und modern ja, Spitzenniveau noch nicht.)

Geändert (nur Platz 1, Stil „Safranfaden“ und Safran bleiben, Aufbau bleibt):
| Einwand | Änderung |
|---|---|
| keine Genusswirkung, Platzhalter-Flecken | eigene Bildwelt: flache Draufsicht-Zeichnungen je Gericht (Shakshuka, Zitronenrisotto, Linsen-Dal, Ofengemüse, Tomatensuppe, Apfelkuchen, Porridge, Zitronenhuhn), groß auf Start und Rezept, klein in Listen, Stapel bei Kochbüchern; keine Verläufe |
| Karten-Baukasten | Start, Rezept, Plan, Einkauf ohne Kartenstapel: Wochenstreifen als Zeile, Heute-Bereich offen, Listen mit Linien |
| zu viele große Zahlen | eine große Zahl je Bildschirm (nur „14 offen“ im Einkauf); 35 Min, Schritt 3, 42 als Text |
| zu viel Erklärtext | „Stand wird gemerkt“, „ungefähre Garzeit“, „wird so übernommen“, Adresse im Import entfernt; Rückfrage „Wie viel enthält die Dose?“ |
| schwarzer Kochmodus-Block | heller Grund, schwarze Kapsel „Weiter“, runder Zurück-Knopf, „18-Minuten-Timer starten“ |
| Kontingent mehrdeutig | 3 Safran-Striche = „3 von 5 kostenlosen Importen übrig · bis Sonntag“ |
| Mengen-Spalte, blasse Haken | feste 78-pt-Spalte überall (Prüfen, Rezept, Einkauf), Haken-Rand 3:1 |
| Beispieldaten widersprüchlich | Mo = Zitronenrisotto auf Start und Plan, „6 Mahlzeiten aus 5 Rezepten“, Punkte im Wochenstreifen passen, Zitronen aus Risotto + Ofengemüse |
| Name | Wortmarke „CookTab“ auf dem Start |

Bewerter 1 Runde 2 (A B C D E F → Summe): Start 5 5 5 5 5 4 → 4,90 · Speichern 5 5 5 5 4 4 → 4,70 · Prüfen 5 5 5 5 4 4 → 4,70 · Rezept 5 5 5 5 5 5 → 5,00 · Kochmodus 5 5 5 5 5 4 → 4,90 · Plan 5 5 5 5 4 5 → 4,80 · Einkauf 5 5 5 5 5 5 → 5,00 · Kochbücher 5 5 5 5 5 5 → 5,00 (eigene Punkte, nicht unabhängig).

Automatische Prüfung §4 Runde 2 (Werte unverändert, Bilder neu): Hintergrund #F6F7F9 / #FFFFFF, Akzent Safran #F59614 (keine verbotene Familie), Schrift ohne Serifen. Creme-/Beige-Anteil je Platz-1-Bild: Start 1,3 % · Speichern 0,2 % · Prüfen 0,0 % · Rezept 0,8 % · Kochmodus 0,1 % · Plan 0,6 % · Einkauf 0,5 % · Kochbücher 1,0 % (nur Risotto-/Teigflächen in den Zeichnungen). **Bestanden.**

Blindtest Runde 2: _frei_. Tafeln: `/tmp/claude-0/s/362205598666/scratchpad/astra/v3r2/` (Platz 1 in zwei Tafeln, Ähnlichkeit X/Y/Z wie Runde 1). Vergleich mit Astras eigenem Entwurf (`frage-design-rezepte-entwurf-2`, gerendert in `../astra-v3/`): Tafeln P/Q `/tmp/claude-0/s/362205598666/scratchpad/astra/v3blind/`, Schlüssel `blind-schluessel.json`. Einschränkung: Astras Entwurf trägt noch den Titel „Rezeptheft“ und hat keine Statusleiste, unserer zeigt „CookTab“ – die Herkunft ist dadurch erahnbar.
