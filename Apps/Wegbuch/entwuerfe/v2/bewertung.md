# Kilovia v2 – Blindtest nach Design-Standard (14.12.2026)

**Kurz gesagt:** Der neue Stil „Kobalt leicht“ ist hell und ruhig und erinnert **nicht mehr an Driversnote**. Der Prüfer findet ihn aber
noch nicht ganz so hochwertig wie Cal AI und hält ihn weiter für „KI-Standard“. Er nennt das Ergebnis selbst „knapp“, die Note ist 6 von 10.
Nach zwei Nachbesserungen ist hier Schluss (Grenze laut Auftrag). Jetzt entwirft Astra eigene Stile und bewertet alle blind.

## So wurde geprüft
- Prüfer: jeweils ein **frischer** Claude-Lauf (`claude -p`, Modell Opus) ohne Vorwissen. Er sah nur die 7 Bilder (`bild-1.png` … `bild-7.png`),
  keinen Namen, keine Herkunft, keine Absicht.
- Fragen (Wortlaut: `blindtest_frage.txt`): (a) leicht, modern, hochwertig wie Cal AI? (b) menschliches Design-Studio oder KI-Standard?
  (c) erinnert es an Driversnote oder eine andere App? Dazu Note 1–10 und 5 Verbesserungen.
- Bestanden heißt: a = ja, b = menschlich, c = nein.
- Geprüft wurde nur der empfohlene Stil „Kobalt leicht“. Die beiden anderen Stile bewertet Astra mit.
- Volle Antworten: `blindtest_roh.txt`. Bilder der früheren Durchgänge: `bilder/durchgang1/`, `bilder/durchgang2/`.

## Ergebnis je Durchgang

| Durchgang | Bilder | (a) hochwertig | (b) menschlich? | (c) Driversnote? | Note |
|---|---|---|---|---|---|
| 1 | `bilder/durchgang1/` | nein | KI | **ja** (zu nah) | 6 |
| 2 | `bilder/durchgang2/` | nein | KI | **nein** ✓ | 6 |
| 3 | `bilder/kobalt-*.png` (fast Endstand) | nein, „aber knapp“ | KI | **nein** ✓ | 6 |

**Bestanden:** (c), seit Durchgang 2. **Nicht bestanden:** (a) und (b).

## Was zwischen den Durchgängen geändert wurde
- **Nach Durchgang 1** (Kritik: zu viel Text, Standard-Karten und blaue Pillen, wie Driversnote):
  - Grund jetzt Weiß statt Hellgrau, Listen ohne Karten.
  - Hauptknopf schwarz statt blau, Blau nur noch für Daten.
  - Je Zeile nur noch Ziel, Datum und km.
  - Schwebende Menüleiste mit eigenem Plus-Knopf.
  - Tacho-Ziffern und Straßenzeichnung als Markenzeichen.
- **Nach Durchgang 2** (Kritik: Straßenzeichnung wirkt wie ein Platzhalter, Ziffernkästchen sind flach, keine Bildsprache, Datenfehler):
  - Frist-Ring neben „bis morgen“.
  - Zweck-Symbole vor jeder Fahrt.
  - Route mit zwei Punkten beim Einordnen.
  - Wahl-Leiste statt nackter Textlinks.
  - Ring im Bericht.
  - Echtes Kennzeichen-Schild und Zählwerk-Rollen in der Ersteinrichtung.
  - Glas-Menüleiste.
  - Die Fahrt vom Mo 8.12. fehlte in der Kette, sie ist jetzt drin.
- **Nach Durchgang 3** (nicht mehr blind geprüft, nur kleine sichere Punkte):
  - Eine Hauptfarbe je Stil, bei der Empfehlung Schwarz auch für Plus und Start.
  - Keine angeschnittenen Ziffern mehr in den Rollen.
  - Dunklerer Text neben Gelb.

## Was der Prüfer in Durchgang 3 noch bemängelt (Aufgabe für Runde mit Astra)
1. Eine einzige Hauptfarbe. Das ist nach Durchgang 3 schon umgesetzt.
2. Ein eigeneres Start-Element statt des runden Knopfs mit Schein, z. B. „Zum Starten schieben“.
3. Zahlen mit eigener Handschrift (z. B. SF Pro Rounded) und kräftigere eigene Symbole.
4. Weniger gelbe Punkte. Gelb nur für echte Fristen und Lücken.
5. Leere Flächen unten füllen, z. B. beim Einordnen mit einem Kartenausschnitt der Strecke.

Positiv sieht er: Die Daten passen überall zusammen. Tachokette mit Lücke, „Protokoll unverändert“ und das Kennzeichen-Schild wirken
„menschlich durchdacht“.

## Einordnung
- Der Prüfer antwortet bei (b) in allen drei Läufen „KI“. Auch Bauteile, die der Standard ausdrücklich will, nennt er „Standard“:
  weiße Karten, Pillenknopf, Ringe. Das spricht dafür, dass (b) mit HTML-Bildern und Ersatzschrift kaum zu bestehen ist. Eine Garantie ist es nicht.
- Die echte App nutzt SF Pro, Glas-Material und echte Symbole. Das kann (a) und (b) verbessern, ist aber erst im gebauten Bild prüfbar.
- Pflicht laut Standard §4: Astra prüft blind mit. Der Auftrag liegt bereit (Abschnitt „Astra“ im Bericht an den App-Chat).

## Die drei Grundstile (Übersicht: `bilder/stile.jpg`)
| Stil | Grund | Hauptfarbe (Knöpfe) | Akzent | Markenzeichen | Bemerkung |
|---|---|---|---|---|---|
| **Kobalt leicht** (Empfehlung) | Weiß, Flächen #F6F7F9 | Schwarz | Kobalt #1F4FD8 für Kette, „dienstlich“, Endrolle; Gelb #FFC72C nur Frist | Tachokette als feine Linie; Frist groß in Worten + Frist-Ring; Zählwerk | 3 blinde Durchgänge |
| Mittelstreifen | #F6F7F9, weiße Karten mit Hauchschatten, Radius 24 | Kobalt | Kobalt überall, Gelb nur Frist | Kette als gestrichelter Mittelstreifen; kobaltblaue Endrolle | wirkt wie Durchgang 1, also näher an Driversnote |
| Gelbe Kappe | Weiß, feine Linien, Radius 16 | Gelb #FFC72C wie das App-Symbol | Kobalt nur „dienstlich“ | Leitpfosten-Kappen in der Kette (gelb = offen); sehr dünne Zahlen | Gelb ist hier mehr als „sparsam“ und doppelt belegt (Knopf und Frist) |

Die Abläufe sind in allen drei Stilen gleich: Platz 1 je Bildschirm aus `../abstimmung.md` (Runde 1b).
