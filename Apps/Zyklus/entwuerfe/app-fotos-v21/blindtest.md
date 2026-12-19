# Blindtest Design – Calendula, app-fotos-v21 (Prüfung 19.12.2026)

Grundlage: nur Bilder (8 DE-Fotos, 4 Sprachfotos L-fr/it/nl/pt), Vergleich mit `docs/screenshots/` (Rotstift-3, Bauchgefuehl-3,
Leichtraum-3, Ketoblick-3) und `koordination/DESIGN_STANDARD.md` + Eintrag Calendula in `koordination/STILREGISTER.md` (Zeile 262:
Koralle #F2655A, Grund #FFFFFF/#F6F7F9, SF Pro). Kein Quellcode, keine früheren Blindtests gelesen.

Farbwerte: gemessen an den JPG-Dateien im Ordner (414 × 900, JPEG-Kompression, also ± einige Stufen). Am Simulator-Original nachmessen.

| Stelle | gemessen |
|---|---|
| Grund hell (Heute, Kalender, Ich) | #F1F5F8 … #F4F8FB |
| Grund dunkel | #0B0A0F |
| Hauptknopf „Eintragen“ hell | #D1493B |
| Hauptknopf dunkel | #F3665C |
| fruchtbar-Blau (Kalender) | #3B90EB |
| Rotstift-Knopf (zum Vergleich) | #C62E3A |

## Urteile

**(a) Leicht, modern, hochwertig: teilweise.**
- Dafür: SF Pro durchgehend, große Zahl „24“ / „Ø 29“ leicht gesetzt, viel Luft, weiße Karten mit feinem Schatten auf kühlem Grau, echter
  Dunkelmodus ohne Braun, ruhige Linien-Symbole, Kalender mit schraffierten geschätzten Tagen sauber und gut lesbar, Verlauf-Diagramm fein.
- Dagegen: Heute ist im Aufbau ein Standardstapel (Bogen-Karte → mittiger Pillenknopf zwischen zwei Karten → Liste „Letzte Einträge“). Der rote Knopf
  wirkt im Hellen dunkler und schwerer als das registrierte Koralle (#D1493B statt #F2655A). Eintragen-Seite ist eine reine Chip-Wand ohne Gewichtung.
  Begrüßung: drei Absätze komplett halbfett schwarz, keine Hierarchie [B, gering gewichtet]. Liga Cal AI / Flo (2025) wird im Gesamteindruck nicht erreicht,
  vor allem wegen Heute und Eintragen.

**(b) Menschlich oder KI-Standard: eher KI-Standard (knapp).**
- Schablonen-Muster: „Karte + Überschrift + Trennlinien-Liste“ (Letzte Einträge, Ich-Seite, Bezahlseite), mittiger Pillenknopf „+ Eintragen“ als
  Lückenfüller zwischen Karten, Datum mit kleinem Symbol über großem Titel „Heute“ (gleich wie bei mehreren Firmen-Apps), Chips in grauem Rand ohne
  Variation, Rosetten-Symbol auf der Bezahlseite.
- Menschliche Einzelstücke (ausbauen): Halbbogen mit Beschriftung an echten Positionen, Blutungs-Chips mit 1–4 Tropfen, gestrichelte „keine Blutung“/
  „nichts davon“-Chips, schraffierte Vorhersage im Kalender, Ringelblume in der Begrüßung, „Wie berechnet?“, „Erst etwas auswählen.“ unter Speichern.

**(c) Zu ähnlich: teilweise.**
- Apple Health (Zyklusprotokoll): gleiche Farbcodierung Rot = Periode, Blau = fruchtbar, hellere/gemusterte vorhergesagte Tage. Echte Ähnlichkeit im
  Kalender, aber Aufbau (Monatsraster mit Balken unter den Zahlen) eigen genug – keine Verwechslung.
- Flo/Clue: großes Zentralelement mit Zyklustag und „Periode in 6 Tagen“ ist Gattungsstandard. Halbbogen statt Vollkreis, keine Pink-Fläche → keine
  Verwechslungsgefahr.
- Firmen-Apps: Rotstift-3-heute nutzt dieselbe Rot-Familie (#C62E3A) im Pillenknopf UND dieselbe Menüleiste mit rotem Strich über dem gewählten Reiter.
  Nebeneinander im Store-Profil sichtbar verwandt. Bauchgefühl/Trinota (Schwangerschaft, Stempelrot #D9533A laut Register) liegt im selben Themenfeld
  „Frauengesundheit“ und in derselben Rotfamilie → Verwandtschaft fällt Nutzerinnen beider Apps auf. Keine Verwechslung der Bildschirme selbst.

**(d) Verstöße gegen DESIGN_STANDARD**
1. Akzent hell weicht vom Register ab: Knopf #D1493B (gemessen) statt Koralle #F2655A; wirkt Rot statt Koralle, rückt an Rotstift (#C62E3A) und
   „Weinrot“-Nähe. (Dunkel #F3665C passt.) – Abschnitt 2 + Register-Doppelungsverbot.
2. Zweite starke Farbe: Blau #3B90EB für „fruchtbar“ in Bogen, Kalender-Balken und Legende, großflächiger als ein Diagramm-Teil. Standard: EINE
   Akzentfarbe + Tönung. Grenzfall (Datenfarbe), aber sichtbar zweifarbige App.
3. Grund hell gemessen #F1F5F8 … #F4F8FB, leicht dunkler/blauer als Bereich #F6F7F9 … #FAFAFB und als Register #F6F7F9. Wegen JPEG nur Verdacht – am
   Original prüfen.
4. „Wenige Elemente je Bildschirm“: Eintragen zeigt bis zur Falz 3 Bereiche mit 20 gleichrangigen Chips; Kalender-Legende mit 6 Einträgen in 2 Zeilen
   gequetscht.
5. Keine Verstöße bei: Serifen, Kapitälchen, Emojis, dicken Rahmen, Beige/Braun, Dunkelmodus-Grund.

**(e) App Store (Gestaltung): mit kleinen Korrekturen.** Keine Ablehnungsgründe sichtbar; Bezahlseite ehrlich (Preis, Testzeitraum, erste Abbuchung
26.12.2026 = 19.12. + 7 Tage korrekt, „Über 50 % günstiger“ korrekt: 35,99 € statt 12 × 6,99 € = 83,88 € → 57 %). Hinweis „nicht zur Verhütung“ auf
Begrüßung, Kalender, Ich vorhanden.

## Fehler (objektiv)

| # | Bildschirm | Fehler |
|---|---|---|
| F1 | Kalender DE, Kalender PT | Legende: „Geschätzt · nicht zur Verhütung“ steht in derselben Zeile direkt hinter „Eintrag“ und liest sich wie „Eintrag geschätzt“. IT setzt den Satz richtig in eine eigene Zeile → uneinheitlich. |
| F2 | Heute DE/FR/NL, hell + dunkel | Roter Reiter-Strich der Menüleiste liegt auf der Oberkante und schneidet die darunterlaufende Zeile („Do. 10. Dez.“), sieht aus wie durchgestrichener Text. Das Wegscrollen ist kein Fehler, der Strich als Durchstreichung schon: Leiste ohne Trennlinie/Milchglas-Kante. |
| F3 | Heute NL | Überschrift bricht als „Menstruatie over 6 dagen ·“ / „ca. 25 dec“ um – Mittelpunkt am Zeilenende. Unterzeile läuft auf 2 Zeilen. Karte wird 45 pt höher als DE. |
| F4 | Heute NL vs. DE | Bogen-Beschriftung „vandaag“ sitzt links oberhalb des Punkts, „heute“ rechts daneben – Lage springt je Sprache. |
| F5 | Verlauf | Achse: „20“ steht unter dem Balkenanfang, „33 Tage“ aber deutlich vor dem Balkenende (Balken läuft bis ca. x = 335, Zahl bei ca. x = 290). Skala am rechten Ende nicht ablesbar. |
| F6 | Heute hell | Punkt „heute“ ist schwarz (#121212), sonst nirgends Schwarz als Datenfarbe; im Kalender ist „heute“ ein schwarzer Kreis – stimmig, aber im Bogen konkurriert der schwarze Punkt mit der Zahl. Grenzfall. |
| F7 | Bezahlseite [B] | Abstand zwischen „Käufe wiederherstellen“, „Nutzungsbedingungen“, „Datenschutz“ ca. 55 pt – drei Zeilen füllen das untere Viertel, wirkt leer statt luftig. |

Datenstimmigkeit geprüft und in Ordnung: Zyklustag 24 ↔ Beginn 26. Nov ↔ Verlauf „läuft 24“; Periode erwartet 25.–29.12., frühestens 24.12. (gepunktet);
fruchtbar 6.–12.12. mit Eisprung 11.12.; Ø 29 aus 29/28/30/29/28; „Periode aus 6 Perioden“ = 5 abgeschlossene + laufende.

## Geschmack (kein Fehler)

- Mittiger Pillenknopf zwischen zwei Karten wirkt wie Platzhalter; eleganter als letzte Zeile der Bogen-Karte oder als feste Kante unten.
- „Zyklus verfolgen“ (Ich): Tönung + 1,5-pt-Rand + roter Text ist das schwerste Element der Seite.
- Pflaster-Symbol für „Körper & Schmerzen“ wirkt nach Verletzung, nicht nach Krämpfen.
- Rosetten-Symbol auf der Bezahlseite ist generisch (Kern).
- Blau wirkt kühl-technisch neben Koralle; Ringelblume ist orange-gelb – Markenfarbe wird nicht genutzt.

## Je Bildschirm konkrete Korrekturen

- **1 Begrüßung [B]:** Vorteils-Zeilen: erster Halbsatz halbfett, Rest regular grau (#6B7280). Ringelblume kleiner oder statt Bogen allein, Bogen
  und Blume überlagern sich.
- **3 Heute:** „+ Eintragen“ als Pillenknopf in die Bogen-Karte unten (unter „Wie berechnet?“) oder volle Breite über der Leiste; zwischen den Karten
  entfällt er. „Letzte Einträge“ als 7-Tage-Streifen (Tage als Punkte mit Symbolen) statt Textliste. Punkt „heute“ in Akzent mit weißem Rand statt Schwarz.
- **4 Eintragen:** Gewählte Chips mit Koralle-Tönung; Stimmung als 2 Reihen mit Symbol pro Chip (feine Linien-Symbole, keine Emojis) oder horizontal
  scrollend; „Stimmungsschwankungen“ kürzen („schwankend“), damit die Chip-Reihen nicht ausfransen.
- **5 Kalender:** Legende einheitlich in 2 saubere Zeilen (Periode · erwartet · fruchtbar/Eisprung | Eintrag) und Hinweis „Geschätzt · nicht zur
  Verhütung“ immer eigene Zeile, kleiner, grau (wie IT). Blaue Balken dünner oder in Akzent-Tönung.
- **6 Verlauf:** Achsenbeschriftung „33“ exakt an Balkenende, „Tage“ in den Kopf (steht dort schon). Laufender Zyklus: Balken in Akzent-Tönung mit
  Pfeil/offenem Ende statt rosa Rest.
- **7 Ich:** „Wofür nutzt du Calendula?“ als iOS-Segment (gefüllter Hintergrund, kein Rand). Schalter-Farbe so lassen.
- **8 Bezahlseite [B]:** Fußlinks enger (16–20 pt) oder in eine Zeile mit Mittelpunkten.
- **9 Heute dunkel:** wie 3; Rand der Karten (heller Umriss) prüfen, wirkt minimal grau-milchig.
- **L-nl:** Kurzform für die Überschrift („Over 6 dagen · ca. 25 dec“, „Menstruatie“ steht schon am Bogen) oder Zeilenumbruch nach dem Mittelpunkt
  verhindern; Bogen-Beschriftung „vandaag“ in allen Sprachen auf dieselbe Seite.
- **L-pt Kalender:** wie 5 (Legende).
- **Menüleiste (alle):** Reiter-Strich unter das Symbol oder als gefülltes Symbol ohne Strich; feine obere Kante (#ECEDF0) bzw. Milchglas, damit Inhalt
  nicht „durchgestrichen“ wirkt. Gleichzeitig hebt das die Verwandtschaft mit Rotstift auf.

## Die 3 wirkungsvollsten Maßnahmen

1. **Akzent sauber auf Koralle #F2655A (hell) ziehen und Blau ersetzen:** fruchtbare Tage in Ringelblumen-Orange/-Gelb als Tönung statt Blau. Ergebnis:
   eine Markenfarbe, Abstand zu Rotstift-Rot und zum Apple-Health-Rot/Blau-Code, Name und Farbe passen zusammen (Standard Abschnitt 2).
2. **Heute neu ordnen:** Knopf in die Bogen-Karte, Textliste durch einen feinen 7-Tage-Streifen ersetzen, Bogen als Markenzeichen schärfen (z. B.
   Tagesstriche wie Blütenblätter). Entfernt das stärkste Schablonen-Muster.
3. **Kleinfehler F1, F2, F3, F5 beheben** (Legende, Reiter-Strich, NL-Umbruch, Verlauf-Achse) – geringer Aufwand, sichtbar in jedem Store-Foto.
