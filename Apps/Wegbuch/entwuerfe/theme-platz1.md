# Wegbuch – Bauvorlage Platz 1 (Grundstil „Wegweiser“)

Stand 14.12.2026 · Quelle: `entwuerfe.json` (Bilder `bilder/<bildschirm>-<n>.jpg`). Alle Werte zentral im Theme ablegen
(SOLL 17:00 Nr. 1), damit Grundstil und Bildschirm-Varianten später ohne Umbau des Ablaufs wechseln können.
Die übrigen 4 Grundstile stehen mit denselben Variablen in `entwuerfe.json → stile[].vars`.

## 1. Farben (hell; dunkel = Vorschlag zum Prüfen im Bau)

| Rolle (CSS-Variable) | Hell | Dunkel (Vorschlag) | Verwendung |
|---|---|---|---|
| Hintergrund `--bg` | `#EEF1F4` | `#0B1420` | Fläche aller Bildschirme |
| Text `--fg` | `#0D1B2A` | `#E8EEF4` | Text, schwarze Knöpfe („Alle bestätigen“, „Neu“) |
| Nebentext `--mute` | `#4C5B6B` | `#9AA9B8` | Datum, Uhrzeit, Erklärzeilen (mind. 13 pt) |
| Schild / Hauptfarbe `--ac` | `#1450A0` | `#2A6BC4` | Schild-Flächen, „dienstlich“, aktiver Reiter |
| Schildtext `--onac` | `#FFFFFF` | `#FFFFFF` | Text auf Schild |
| Innenkante `--frame` | `#FFFFFF` | `#FFFFFF` | 2-pt-Rahmen innen im Schild (3 pt Abstand zum Rand) |
| Frist / Lücke `--ac2` | `#F6C200` | `#F6C200` | nur Fristen, Lücken, Zähler am Reiter, offene Pfosten |
| Text auf Gelb `--onac2` | `#0D1B2A` | `#0D1B2A` | |
| Zeilenfläche `--card` | `#FFFFFF` | `#132234` | Listenzeilen, Felder |
| Linie `--line` | `#0D1B2A` | `#E8EEF4` | Trennlinien, Rahmen |
| privat `--pv` | `#8A97A6` | `#6E7C8C` | Markierung „privat“ |
| Arbeitsweg `--aw` | `#0D1B2A` | `#E8EEF4` | Markierung Arbeitsweg = Schraffur 135°, 2 pt Strich / 3 pt Lücke |

Zweck nie nur über Farbe zeigen: dienstlich = volle Fläche, privat = helle Fläche mit Rand, Arbeitsweg = Schraffur, offen = Gelb.

## 2. Schrift (Google Fonts, als Datei einbetten, OFL)

- Grundschrift: **Sofia Sans** (400, 600, 700, 800), Ziffern tabellarisch (`.monospacedDigit()`).
- Titelschrift: **Sofia Sans Extra Condensed** (700/800), GROSSBUCHSTABEN, Laufweite +0,02 em.
- Rangordnung (Dynamic Type, relativ skalieren):
  1. Bildschirmtitel / Schild: 30 pt Extra Condensed 800 (Gesamtbild/Fahrten-Monat 34 pt)
  2. Große Zahl (km, Tachostand, Summe): 22–34 pt Extra Condensed 800 (Fristzelle 17–18 pt)
  3. Zeilentitel (Ziel): 17 pt Sofia Sans 700
  4. Grundtext: 15 pt Sofia Sans 400/600
  5. Nebentext: 13 pt Sofia Sans 400 `--mute` (nicht kleiner; Prüfer-Hinweis)
  6. Reiter-Beschriftung: 12 pt Extra Condensed 800
- Versalien nur für Titel, Reiter und Knöpfe; Fließtext nie in Versalien (lange Übersetzungen, Prüfer-Hinweis).

## 3. Formen

- Ecken: Schild 5 pt; alle anderen Flächen 5 pt (`--radius`); Ziffernkästchen 0 pt.
- Linien: Rahmen und Hauptlinien 2 pt (`--bw`), Zeilentrenner 1 pt, Hinweis-/Siegelkasten 2 pt gestrichelt.
- Keine Schatten, keine Verläufe, keine Glas-Effekte, keine Emoji. Schraffur nur für Arbeitsweg.
- Schild = Fläche `--ac`, 3 pt Innenabstand, darin 2 pt Rahmen `--frame`, Pfeil rechts (wie Ausfahrt-Tafel). Nur auf Eingang,
  Plus („Fahrt starten“) und Bericht (Teilen-Knopf) – nicht auf jeder Seite (Schablonen-Gefahr laut Prüfer).
- Eigene Symbole (Strich 2–2,6 pt, eckige Enden): Eingang = Ablage mit Mulde, Fahrten = Straße mit Mittellinie, Bericht = Blatt,
  Mehr = drei Striche, Pfeile mit offenen Spitzen. Prüfer: Reiter-Symbole ähneln dem Marktführer noch → beim Bau eigenständiger zeichnen
  (z. B. Eingang als Wegweiser-Pfeil, Fahrten als Leitpfosten).
- Bausteine: **Kilometer-Rolle** (jede Ziffer in eigenem Kästchen `--fg`/`--bg`, letzte Stelle `--ac2`), **Leitpfosten-Streifen**
  (je Fahrt ein Pfosten, Breite 11 pt, Abstand 6 pt, Höhe ∝ km, 5-pt-Kopf `--fg`, offen: Kopf+Fläche `--ac2`), **Frist-Zelle**
  (76 pt breit, links in der Zeile, dringendste gelb hinterlegt).

## 4. Menüleiste („Dock“)

Fünf Plätze: Eingang · Fahrten · **Neu** · Bericht · Mehr. Aktiver Reiter: 4-pt-Balken oben in `--ac`, Text `--fg`; inaktiv `--mute`.
„Neu“ ist ein schwarzer Block (40 pt hoch, Breite 1,25 Plätze, Ecken `--radius`) mit „＋ NEU“ – kein rundes Plus. Zähler offener
Fahrten als gelbes Etikett am Eingang-Symbol. Oben 2-pt-Linie.

## 5. Bildschirme (Platz 1 je Bildschirm)

### Eingang (Start) – „Fristen-Tafel mit Leitpfosten“ (`bilder/eingang-2.jpg`)
1. Schild oben (12 pt Rand): links „EINGANG“ + „4 Fahrten offen · 166 km“, rechts „7-TAGE-FRIST“ + Pfeil (öffnet Erklärung).
2. Monatszeile: „DEZEMBER · 19 FAHRTEN“ links, „869 KM“ rechts; darunter Leitpfosten-Streifen (Höhe 40 pt) mit Legende.
3. Liste offener Fahrten, älteste Frist zuerst, je Zeile: Frist-Zelle („bis morgen“ / „noch 3 Tage“) | Datum·Uhrzeit (13 pt), Ziel (17 pt fett),
   Zweck-Marke + Vorschlag + Grund | km groß rechts. Wisch rechts = dienstlich, links = privat/Arbeitsweg (wie `InboxView` heute).
4. Unten über der Leiste: Wisch-Hinweis (einmalig, danach ausblenden – Prüfer) und breiter schwarzer Knopf „✓ ALLE 4 BESTÄTIGEN“.
5. Läuft eine Fahrt: schwarzes Band ganz oben „■ Fahrt läuft seit 17:48 · 23 km – beenden“ (siehe Gesamtbild).

### Einordnen – „Vorschlag mit Begründung“ (`bilder/einordnen-5.jpg`)
Eigener Bildschirm (Blatt) pro Fahrt. Kopf: „VORSCHLAG PRÜFEN“, rechts „4 von 4 · ✕“. Ein Rahmen-Feld: Datum/Zeit + gelbes Frist-Etikett,
Strecke + km (18 pt fett), **Zweck groß** („DIENSTLICH“, 34 pt) mit Grund-Zeile (4-pt-Strich links in `--ac`: „weil: Termin … im Kalender“),
darunter „ANGABEN FÜRS FINANZAMT“: Ziel, Zweck, Partner, je mit Stift zum Ändern (gestrichelte Trenner). Unten in Daumenhöhe:
breiter Knopf „STIMMT SO“ (`--ac`), darunter zwei gleich breite Knöpfe „privat“ und „Arbeitsweg“, Hinweis „oder wischen“. Nach dem
Bestätigen öffnet die nächste offene Fahrt. (Variante 2 „Wisch-Feld mit Pflichtangaben“ bleibt als Alternative im Theme austauschbar.)

### Plus-Menü – „Drei Tafeln mit Vorwissen“ (`bilder/plus-2.jpg`)
Eigener Bildschirm (kein Aktionsblatt). Kopf „NEU EINTRAGEN“ + ✕. Darunter Zeile zwischen zwei 2-pt-Linien: „Tacho laut Buch / VW Passat ·
M-WB 2741“ links, Kilometer-Rolle 48215 rechts. Dann drei Tafeln: (1) Schild „FAHRT STARTEN – ab jetzt mit Uhr und Tacho“, Fußzeile
„Startstand oben wird übernommen“ (läuft eine Fahrt: „FAHRT BEENDEN“); (2) Rahmen „FAHRT VON HAND – auch nachträglich“, Fußzeile
„Zuletzt:“ + 3 Ziel-Etiketten (ein Tipp legt die Fahrt mit diesem Ziel an); (3) Rahmen „KILOMETERSTAND – ablesen oder Foto“, Fußzeile
„Zuletzt abgelesen am 12.12. · nächstes Mal bis 31.12.“. Untertexte bei großer Schrift ausblenden (Prüfer).

### Fahrten – „Tacho-Kette mit Lücke“ (`bilder/fahrten-2.jpg`)
Oben Monatsreiter (Sep · Okt · Nov · Dez, aktiv mit 4-pt-Balken) und rechts Schloss-Symbol + „Kette geprüft“. Kopf:
„DEZEMBER“ 34 pt + „VW Passat · M-WB 2741“, rechts zwei Kilometer-Rollen „Tacho 1.12.“ und „heute“. Liste nach Tachostand absteigend:
linke Spalte Tachostand (Endstand, groß) + Datum, 6-pt-Zweckstreifen (voll/hell/Schraffur), Strecke, km rechts; geänderte Fahrt mit
Zeile „✎ geändert +3 Tage · Zweck ergänzt“ (antippen → Änderungsverlauf). Lücke als gelbe Zeile mit Rahmen: „LÜCKE 51 KM | Tacho
48.012 → 48.063 · nachtragen oder als privat erfassen“. Fußzeile: „869 km · 19 Fahrten · 1 Lücke · 1 Änderung“.

### Bericht – „Monatsbogen mit Siegel“ (`bilder/bericht-2.jpg`)
Titel „BERICHT“, Monatsumschalter als gerahmte Leiste (Sep · Okt · Nov · Dez · Jahr; aktiv schwarz). Rahmenfeld: „Dezember bis heute ·
15 eingeordnet“ / „703 km“, Streckenband (dienstlich voll, Arbeitsweg Schraffur, privat hell, 30 pt hoch), darunter 572 (groß) km dienstlich
· 81 %, 70 Arbeitsweg, 61 privat. Siegelkasten gestrichelt: Schloss + „Buch unverändert · 214 Einträge / Prüfsumme 7F3A 91C0 · 1 Änderung
mit Grund“. Abgabe-Stand als zwei Prüfzeilen (erledigt = schwarzes Häkchen-Kästchen, offen = gelbes Kästchen). Unten: Satz „Schätzung,
keine Steuerberatung: … 1-%-Regel …“, Schild-Knopf „PDF FÜRS FINANZAMT TEILEN“, darunter Rahmen-Knopf „Tabelle (CSV) für die
Steuerberatung“. Monat → Teilen = 3 Tipps.

### Mehr – „Fahrzeugschein oben“ (`bilder/mehr-2.jpg`)
Titel „MEHR“. Rahmenfeld Fahrzeug: „VW PASSAT VARIANT“ + „Dienstwagen · seit 1.1.2026 im Buch“, rechts „wechseln“; darunter Kennzeichen
(D-Streifen + „M·WB 2741“) und Kilometer-Rolle. Block „SO ORDNET WEGBUCH VOR“: Regeln als Sätze mit Schalter rechts („Fahrten werktags
zwischen **7 und 18 Uhr**“, „Fahrten zu **5 gespeicherten Orten**“, „Erinnern, wenn eine Fahrt **5 Tage offen ist**“, „Fahrten erkennen
**automatisch**“; unterstrichener Teil öffnet die Einstellung). Danach kleine Rahmen-Knöpfe: „Sprache: Deutsch“, „Sicherung“, „Abo …“,
„Hilfe“. Unten gestrichelter Stempel „Bleibt auf diesem iPhone. Kein Konto, keine Cloud …“.
Prüfer-Hinweise für den Bau: Schalter zusätzlich mit „an/aus“ beschriften (eckige Schalter sonst unklar), Knopfreihe darf umbrechen,
bei großer Schrift Kennzeichen und Rolle untereinander.

### Gesamtbild – „Schilderwald – ruhig“ (`bilder/gesamt-2.jpg`)
= Eingang mit laufender Fahrt: schwarzes Band oben, Schild, Leitpfosten, Fristliste, „ALLE 4 BESTÄTIGEN“, Dock mit „NEU“. Regel für alle
Seiten: höchstens ein Schild je Bildschirm, sonst Linien und Rahmen; Gelb nur für Frist/Lücke; jede Seite hat ein eigenes Hauptelement
(Eingang Fristliste, Fahrten Tacho-Kette, Bericht Streckenband + Siegel, Mehr Fahrzeug + Regelsätze, Plus Kilometer-Rolle).

## 6. Markenzeichen (müssen auf dem Start sichtbar sein)
1. Fristen-Tafel (Schild-Kopf + Frist-Spalte links in der Liste).
2. Leitpfosten-Streifen (Monat, je Fahrt ein Pfosten).
