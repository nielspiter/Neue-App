# Kilovia – Bauvorlage Grundstil „Kobalt leicht“ (Entwurf v2, Empfehlung)

Stand 14.12.2026 · Quelle: `index.html` (erzeugt aus `bauen.py`, Stil `kobalt`), Bilder `bilder/kobalt-<n>-<bildschirm>.png`.
Ersetzt `../theme-platz1.md` (Straßenatlas/Wegweiser: Versalien, Sofia Sans, 2-pt-Rahmen – nach DESIGN_STANDARD verboten).
Alle Werte zentral im Theme ablegen; die zwei anderen Stile („Mittelstreifen“, „Gelbe Kappe“) haben dieselben Variablen (`bauen.py`, CSS oben),
damit nach der Astra-Abstimmung nur Werte getauscht werden. Abläufe und Aufbau bleiben wie in `../abstimmung.md` (Runde 1b).

**Vorbehalt:** Der Blindtest ist knapp noch nicht bestanden (siehe `bewertung.md`). Die Werte gelten als Bauvorlage, bis Astra entschieden hat.
Die Punkte unter „Offen“ (Abschnitt 9) dürfen beim Bau gleich mit umgesetzt werden.

## 1. Farben

| Rolle (CSS / Swift-Name) | Hell | Dunkel | Verwendung |
|---|---|---|---|
| Grund `--bg` / `background` | `#FFFFFF` | `#0B0B0F` | alle Bildschirme |
| Fläche `--surf` / `surface` | `#F6F7F9` | `#16171C` | Fahrzeugkarte, Vorschlagskarte, Kennzeichen-Feld (ohne Rahmen, ohne Schatten) |
| Knopf-Fläche hell / `fill` | `#F1F2F5` | `#23242B` | Zweitknopf (CSV), Wahl-Leiste, Schließen-Kreis, Zählwerk-Fenster |
| Linie `--line` / `separator` | `#ECEDF0` | `#26272E` | Zeilentrenner 1 px, Ring-Hintergrund |
| Text `--fg` / `label` | `#0E1116` | `#F2F3F5` | Text, Hauptknopf, Plus, Start |
| Nebentext `--mute` / `secondaryLabel` | `#6B7280` | `#9CA3AF` | Datum, Erklärzeilen, Gruppen-Überschriften |
| blass `--faint` / `tertiaryLabel` | `#A3A9B3` | `#6B7280` | inaktive Reiter, Pfeile `›` |
| **Akzent Kobalt** `--ac` / `accent` | `#1F4FD8` | `#4C76F0` | Tachokette, Knoten, „dienstlich“, Schalter an, Endrolle im Zählwerk, Textknöpfe in Listen (selten) |
| Kobalt-Tönung `--tint` | `#EAF0FD` | `#1A2547` | Kreis hinter Zweck-Symbol, Endrolle |
| Kobalt hell `--ac2` | `#8FA7EC` | `#3F5BB0` | Arbeitsweg im Ring/Balken |
| privat `--pv` | `#D3D7DE` | `#4A4E57` | privat im Ring/Balken |
| **Frist/offen Gelb** `--frist` | `#FFC72C` | `#FFC72C` | NUR Frist-Ring, Frist-Punkt (8 pt), offene Knoten, Lücke |
| Gelb-Tönung `--fristtint` | `#FFF6DA` | `#3A3015` | Lücken-Kasten (Fahrten), Hinweis „fehlt“ |
| Text zu Gelb `--fristink` | `#5E4500` | `#FFD970` | „noch 5 Tage“, „1 Lücke“, „Partner fehlt“ (Kontrast ≥ 7:1 auf Weiß) |
| Hauptknopf `--btn` | `#0E1116` | `#FFFFFF` | Pillen-Hauptknopf, Plus-Kreis, Start-Kreis |
| Text auf Hauptknopf `--onbtn` | `#FFFFFF` | `#0B0B0F` | |

Regeln: **eine** Hauptfarbe für Handlungen = Schwarz (dunkel: Weiß). Kobalt zeigt Daten/Marke, nie zwei kobaltblaue Knöpfe auf einem Bildschirm.
Gelb nur für „offen / Frist / Lücke“, höchstens ein gelber Bereich pro Bildschirm plus Punkte. Zweck nie nur über Farbe: dienstlich = Koffer-Symbol
+ voller Punkt, Arbeitsweg = Haus-Symbol + Ring, privat = Einkaufswagen-Symbol grau.

## 2. Schrift (SF Pro, Systemschrift – im HTML Ersatz Inter)

| Stufe | Größe / Gewicht | Swift |
|---|---|---|
| Großer Titel („Eingang“, „Fahrten“) | 34 pt Semibold, Laufweite −0,03 em (≈ −1 pt) | `.largeTitle.weight(.semibold)` |
| Titel Ersteinrichtung | 32 pt Semibold | |
| Frist in Worten („bis morgen“) | 46 pt Regular, −0,035 em | `.system(size:46, weight:.regular)` (SF Pro Display) |
| Große Zahl (Summe, km der Fahrt) | 44–64 pt Regular, −0,035 em, Ziffern tabellarisch | `.monospacedDigit()` |
| Mittlere Zahl (km in Listen, 869 km) | 20–30 pt Regular | |
| Zeilentitel (Ziel, Strecke) | 16–17 pt Semibold | `.headline` |
| Grundtext | 16 pt Regular | `.body` |
| Nebentext | 13–14 pt Regular `--mute` | `.footnote` / `.subheadline` |
| Gruppen-Überschrift („So ordnet Kilovia vor“) | 13 pt Medium `--mute`, normale Schreibung | **keine Versalien** |
| Knopftext | 17 pt Semibold (Haupt), 15–16 pt Semibold (Zweit), 14 pt Semibold (Mini) | |
| Reiter | 10,5 pt Medium | |
| Einheit „km“ | 14 pt Regular `--mute`, 3 pt Abstand zur Zahl | |

Dynamic Type: alle Stufen relativ skalieren; ab XXL Zahl und Einheit untereinander, Zählwerk-Rollen umbrechen nicht (Fenster scrollt waagerecht).
Vorschlag aus dem Blindtest: für Zahlen **SF Pro Rounded** oder SF Pro Display mit `.fontWidth(.expanded)` probieren (eigene Handschrift).

## 3. Formen

| Element | Wert |
|---|---|
| Fläche/Karte | Radius 20, keine Linie, kein Schatten (Fläche `--surf` auf Weiß) |
| Eingabefeld | Radius 14 |
| Lücken-Kasten | Radius 14, Fläche `--fristtint` |
| Zählwerk-Fenster | Radius 18, Fläche `#F1F2F5`, Innenabstand 6, Rollen 44×60, Radius 11, Abstand 4, Rolle weiß mit Innenschatten `0 1 2 rgba(17,24,39,.06)`, letzte Rolle `--tint` mit Ziffer `--ac`, Ziffer 34 pt Regular |
| Frist-Ring | 96 pt, Strich 8, Spur `--line`, Bogen `--frist` (Anteil = verstrichene Tage / 7), runde Enden, Mitte Zahl 30 pt + „Tag übrig“ 11 pt |
| Bericht-Ring | 176 pt, Strich 14, 3 Teile mit 12° Lücke, runde Enden, Mitte Summe 44 pt + „km eingeordnet“ 13 pt |
| Zweck-Symbol | Kreis 38 pt, Fläche `--tint` (privat `#F1F2F5`), SF Symbol 19 pt Strich 1,6; offene Frist = gelber Punkt 11 pt oben rechts mit 2-pt-Rand in `--bg` |
| Tachokette | Linie 1,5 pt `--ac`, Knoten 12 pt Ring 2 pt `--ac` auf `--bg`; offen = Knoten gelb gefüllt ohne Ring; Lücke = Linie 2 pt gestrichelt `--frist` + Lücken-Kasten; Endstand = Knoten voll `--ac`; Tachostand links 13 pt `--mute`, Spalte 58 pt |
| Kennzeichen | EU-Schild, Rahmen 1,5 pt (`--fg`), Radius 7, blauer D-Streifen 16 pt (Ersteinrichtung groß: 74 pt hoch, Rahmen 2, Radius 12, Schrift 36 Semibold) |
| Schalter | iOS-Standard `Toggle`, Farbe `--ac` |
| Symbole | SF Symbols, Strich „regular“, 22 pt in der Leiste; keine Emojis |

## 4. Abstände (8er-Raster)

- Seitenrand 24 pt; Statusleiste bis Inhalt 4–6 pt; Titel → erster Block 18–34 pt.
- Abstand zwischen Abschnitten 26–28 pt, Gruppen-Überschrift 26 pt oben / 6 pt unten.
- Listenzeile: 15 pt oben/unten (mit Zweck-Symbol: Zeilenhöhe ≈ 72 pt), Trenner 1 pt `--line`, Listen ohne Kartenrahmen direkt auf Weiß.
- Kartenrand innen 18–20 pt.
- Hauptknopf im Fluss (unter der Liste, 18–20 pt Abstand) oder bei Blättern (Einordnen, Ersteinrichtung) fest 34 pt über dem unteren Rand – nie Text darunter verdecken.

## 5. Knöpfe

| Art | Form | Maße | Farbe |
|---|---|---|---|
| Hauptknopf | Kapsel (`Capsule`) | Höhe 56, volle Breite (Seitenrand 24) | `--btn` / `--onbtn`, 17 pt Semibold |
| Zweitknopf | Kapsel | Höhe 50–52 | `#F1F2F5` / `--fg` |
| Mini-Knopf („Prüfen“, „Sichern“, „Wechseln“) | Kapsel | Höhe 30, Innenrand 12 | Weiß + 1-pt-Linie `--line`, 14 pt Semibold |
| Wahl (dienstlich/privat/Arbeitsweg) | Kapsel-Leiste | Höhe 52, Innenrand 4, Teile 44 | Spur `#F1F2F5`, gewählt Weiß + Schatten `0 1 4 rgba(17,24,39,.10)`, Text `--ac` |
| Start („Fahrt starten“) | Kreis | 150 pt, Ring außen 12 pt `--btn` 9 %, Schatten `0 14 30` 30 % | `--btn` |
| Schließen | Kreis 34 pt | | `#F1F2F5`, ✕ 15 pt |
| Monate | Kapseln 36 pt hoch | gewählt `--fg` mit weißem Text | |

## 6. Menüleiste (schwebend, iOS-26-Art)

- Kapsel 282 × 62 pt, 16 pt vom linken und 30 pt vom unteren Rand; Material `.ultraThinMaterial` (Ersatz: Weiß 88 % → `#F6F7FA` 82 %),
  Schatten `0 10 30 rgba(17,24,39,.12)`, Haarlinie 0,5 pt 10 %, Lichtkante oben.
- 4 Reiter: Eingang (eigenes Symbol: offenes Buch), Fahrten (Straße mit Mittelstreifen, Strich 1,8), Bericht (`doc.text`), Mehr (`ellipsis`).
  Aktiv: Text/Symbol `--fg` + Kapsel-Hinterlegung 6 % Schwarz; inaktiv `--faint`. Offene Fahrten = gelber Punkt 8 pt am Eingang-Symbol.
- Plus: eigener Kreis 62 pt rechts (16 pt Rand), `--btn`, Symbol 24 pt; öffnet „Neu“ als Blatt.

## 7. Bildschirme (Kurzform, Bilder `bilder/kobalt-*.png`)

1. **Eingang:** Datum klein, „Eingang“, Block „Nächste Frist / bis morgen / 4 Fahrten offen · 166 km“ + Frist-Ring rechts; Liste offener Fahrten
   (Zweck-Symbol, Ziel, „Mo 8.12. · Arbeitsweg?“, km); Hauptknopf „Fahrten prüfen“.
2. **Einordnen (Blatt):** ✕ + „Fahrt 4 von 4“; Route mit zwei Punkten (Start Ring, Ziel voll) + km groß + „noch 5 Tage“; Vorschlagskarte
   „Dienstlich“ (Kobalt, 28 pt Semibold) mit Kalender-Grund, Zweck ✓, „Partner fehlt“ + Mini-Knopf „Fa. Kessler einsetzen“; unten Wahl-Leiste + „Übernehmen“.
3. **Neu (Blatt):** „Buchstand · VW Passat“ + Zählwerk; Start-Kreis „Fahrt starten“; Zeilen „Fahrt nachtragen“ (zuletzt: …) und
   „Kilometerstand erfassen“ (gelb: fällig bis 31.12.). Läuft eine Fahrt: Start-Kreis wird „Fahrt beenden“ mit laufender Zeit.
4. **Fahrten:** Titel + Kennzeichen-Wahl; „Dezember 869 km“; Zeile „1 Lücke · 4 offen“ und „Protokoll unverändert“ (Schloss); Tachokette.
   Korrektur als Kobalt-Zeile unter der Fahrt („Korrigiert am 12.12. – Zweck ergänzt“).
5. **Bericht:** Titel + Mini-Knopf „Jahr 2026“; Monate; Ring; drei Werte; Zeilen „4 Fahrten noch offen / Einordnen“, „Protokoll unverändert / 214 Einträge“;
   „PDF-Vorschau“ (Haupt) + „CSV“ (Zweit). Kein Steuer-Ersparnis-Betrag.
6. **Mehr:** Fahrzeugkarte (Name, „Wechseln“, Kennzeichen, Tachostand); „So ordnet Kilovia vor“ (3 Schalter mit Unterzeile); „Sicherung“
   (gelber Punkt „Noch keine Sicherung“ + „Sichern“); weiter unten Sprache, Abo, Datenschutz, Hilfe (scrollt).
7. **Ersteinrichtung:** Fortschritt 2 Striche + Sprache; „Dein erstes Fahrzeug“; großes Kennzeichen-Schild (Eingabe direkt darauf);
   „Tachostand heute“ als Zählwerk; Datenschutz-Satz; „Weiter“.

## 8. Markenzeichen
1. **Tachokette** als feine Kobaltlinie mit Knoten (Fahrten; dieselbe Linie in der Route beim Einordnen).
2. **Frist groß in Worten** („bis morgen“, „in 3 Tagen“) mit gelbem Frist-Ring.
3. (Zusatz) **Tacho-Zählwerk** mit kobaltblauer Endrolle (Neu, Ersteinrichtung).

App-Symbol (Vorschlag, noch nicht abgestimmt): „Straßenbuch“ in Kobalt – Grund `#1F4FD8`, Buchseiten Weiß, Mittelstreifen `#FFC72C`.

## 9. Offen (aus dem Blindtest, Durchgang 3)
- Zahlen mit mehr Eigenart (SF Pro Rounded / expanded) statt Standard-Grotesk.
- Gelbe Punkte weiter ausdünnen: nur Frist-Ring, Lücke und Punkt am Reiter; in Listen lieber Text „offen“.
- Leere Flächen unten (Einordnen, Neu, Ersteinrichtung) ausbalancieren, z. B. Kartenausschnitt der Strecke beim Einordnen.
- Start eventuell als „Zum Starten schieben“-Leiste statt Kreis (eigener, weniger austauschbar).
- Eigene Symbole für Liste und Leiste (kräftiger, einheitlich), Echtes Glas-Material der Leiste zeigt sich erst in SwiftUI.
