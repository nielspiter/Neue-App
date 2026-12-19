# Blindtest Calendula – App-Fotos v19 (19.12.2026)

Prüferin: unabhängiger Claude-Unter-Agent. Grundlage: nur die 12 Bilder in diesem Ordner, Heute-Fotos anderer Firmen-Apps
(`docs/screenshots/Rotstift-3-heute.jpg`, `Bauchgefuehl-3-heute.jpg`, `Leichtraum-3-heute.jpg`, `Ketoblick-3-heute.jpg`,
`Stilfaden-3-heute.jpg`, `GainPlate-3-start.jpg`), `koordination/DESIGN_STANDARD.md` und `koordination/STILREGISTER.md` (Zweig cznay1).
Kein Quellcode, keine BEGRUENDUNG.md, keine älteren Blindtests gelesen. Farbwerte unten aus Pixeln der Fotos gemessen (JPEG, ±3).

## Urteil

| Frage | Ergebnis |
|---|---|
| (a) leicht, modern, hochwertig | **teilweise** |
| (b) menschlich / KI-Standard | **eher menschlich** (Halbbogen mit Ringelblume ist eigenständig; Rest solides iOS-Standard-Raster) |
| (c) zu ähnlich | **teilweise**: Hellmodus-Rot = Rotstift; Farbcode wie Apple Health |
| (d) Verstöße DESIGN_STANDARD | 3 (siehe unten) |
| (e) App Store (Gestaltung) | **mit kleinen Korrekturen** |

### (a) teilweise
Für: kühles Hellgrau, weiße Karten mit Radius ca. 20 und feinem Schatten, SF Pro, große leichte Zahl „24“, viel Luft, Pillenknopf, ein klarer
Hauptknopf je Seite, Verlauf mit feinen Balken und Ø-Linie ist auf Niveau Clue/Apple Health. Dunkelmodus echt dunkel (#13161D Karten, #0B0A0F Grund).
Dagegen:
- Hauptknopf im Hellmodus ist ein schweres Ziegel-/Karminrot **#C3403A** (Heute, Kalender, Begrüßung #C43F38, Bezahlseite #C73E34) statt der eingetragenen Koralle
  #F2655A. Wirkt dunkler und „ernster“ als Cal AI/Flo; nimmt der Seite die Leichtigkeit. Im Dunkelmodus ist es die Koralle #F1675A – die Marke hat zwei Rottöne.
- Kalender: Legende mit 4 Einträgen + Hinweiszeile unter dem Raster ist schwer; Spitzen-Apps zeigen 1 Zeile oder nichts.
- Begrüßung [B]: alle drei Vorteilszeilen komplett fett – wirkt laut, nicht leicht.
- Eintragen: lange Wand gleichförmiger Textpillen ohne Symbole/Farbe je Gruppe; funktional, aber wenig Eigenes.

### (b) eher menschlich
Eigen: Halbbogen-Anzeige mit Periode links / fruchtbar oben / heute-Punkt / offener Kreis „nächste Periode“, Ringelblumen-Sonne im Datum und in der Begrüßung,
Schraffur für vorausberechnete Tage, gestrichelte Pillen für „keine Blutung/nichts davon“, Verlauf-Balken mit Spanne 20–33.
Schablonen-Muster: Karte-unter-Karte-Aufbau mit „Letzte Einträge“-Liste, Bezahlseite mit Rosetten-Symbol (Baukasten), rote Reiter-Markierung als Strich über dem Symbol
(auch Rotstift/Bauchgefühl), Abschnitte „Deine Werte / Anzeige / Erinnerungen“ = iOS-Einstellungen 1:1.

### (c) teilweise
- **Rotstift** (`docs/screenshots/Rotstift-3-heute.jpg`): Hauptknopf #C62E3A vs. Calendula hell #C3403A – praktisch gleicher Ton, gleiche rote Reiter-Markierung.
  Echte Verwechslung im Firmen-Auftritt (App-Store-Bilder nebeneinander). Rotstift hat Serifen + Beige-Karten, daher Seiten selbst unterscheidbar, Markenfarbe nicht.
  STILREGISTER verbietet Doppelungen; Calendula ist dort mit Koralle #F2655A eingetragen.
- **Apple Health Zyklusprotokoll**: Rot = Periode, Hellblau = fruchtbar, gestrichelt/schraffiert = Vorhersage – gleicher Farbcode. Branchenüblich, Aufbau (Halbbogen,
  Monatsraster mit Balken unter Zahlen) unterscheidet sich ausreichend. Keine Verwechslung.
- Flo (großer Vollkreis auf Rosa), Clue (Ring mit Punkten): keine Verwechslung.
- Andere Firmen-Apps (Bauchgefühl Rosa-Verlauf, Leichtraum Aubergine, Ketoblick Ampel/Braun, Stilfaden Violett-Serife, GainPlate Ringe): nein.

### (d) Verstöße gegen DESIGN_STANDARD
1. Abschnitt 2 / STILREGISTER: Akzent im Hellmodus #C3403A weicht von der eingetragenen Koralle #F2655A ab und doppelt Rotstift (#C62E3A). „Doppelungen sind verboten.“
2. Abschnitt 2: zwei gleich starke Akzente (Rot + Blau #3B82E8-artig für fruchtbar/Eisprung). Als Datenfarbe vertretbar, aber Blau taucht auch als Text „fruchtbar“ und
   Balken im Kalender groß auf – Standard sagt „EINE eigene Akzentfarbe (+ Tönung)“. Grenzfall, nicht blockierend.
3. Abschnitt 1: Hintergrund Begrüßung/Bezahlseite #F3F2F7 (iOS-Systemgrau, leicht violett, dunkler als #F6F7F9); Heute/Kalender #F4F8FB (bläulich). Beide knapp
   außerhalb des Bereichs #F6F7F9…#FAFAFB und untereinander verschieden. [B] betroffen.
Kein Verstoß: keine Serifen, kein Beige, keine Kapitälchen-Etiketten, keine Emojis, keine dicken Rahmen, Dunkelmodus nicht braun.

### (e) mit kleinen Korrekturen
Keine Abschneidungen, keine Datenfehler; Hinweis „nicht zur Verhütung“ sichtbar; Bezahlseite ehrlich (Datum, Preis, Kündigung). Korrekturen unten sind kosmetisch/Übersetzung.

## Objektive Fehler

Zahlen und Daten – **alle stimmig** (nachgerechnet):
- 19.12.2026 = Samstag ✓; 1.12.2026 = Dienstag ✓ (Kalender).
- Zyklusstart 26. Nov → 19. Dez = Tag 24 ✓; +29 → 25. Dez ✓; „in 6 Tagen“ ✓; „frühestens 24. Dez“ = gepunktet am 24. ✓; Dauer 5 → 25.–29. schraffiert ✓;
  Eisprung 25.12.−14 = 11.12. (Raute am Fr 11.) ✓.
- Verlauf: 5.7.+28=2.8., +29=31.8., +30=30.9., +28=28.10., +29=26.11. ✓; Ø (29+28+30+29+28)/5 = 28,8 → 29 ✓; Spanne 28–30 ✓; 6 Periodenstarts ✓ (Ich: „aus 6 Perioden“).
- Einträge 18. und 10. Dez = Punkte im Kalender ✓.
- Bezahlseite: 19.12.+7 = 26.12.2026 ✓; Erinnerung „am 6. Testtag“ ✓; 35,99 vs. 12×6,99 = 83,88 → 57 % günstiger, „über 50 %“ ✓.

Fehler/Mängel:
1. **Kalender (DE/IT/PT)**: Periode am 30. Nov als blass-rosa Balken, Legende „Periode (eingetragen)“ zeigt kräftiges Rot. Legende und Darstellung stimmen
   nicht überein (vermutlich Abdunklung des Vormonats). Entweder Legende ergänzen oder Vormonatsbalken in voller Farbe mit gedimmter Zahl.
2. **NL Heute**: Satz bricht hässlich um: „Menstruatie over 6 dagen · ca. / 25 dec“ und „Duur gemiddeld 5 / dagen“. Geschützte Leerzeichen zwischen „ca. 25 dec“
   und „5 dagen“ oder kürzere Fassung („Over 6 dagen · ca. 25 dec“).
3. **FR Heute**: Liste „Dernières saisies“, erste Zeile heißt „Accueil“ statt „Aujourd’hui“; Reiter ebenfalls „Accueil“. Prüfen, ob die bekannte Titel-Korrektur
   auch Listenzeile und Reiter erfasst (gleicher Schlüssel?).
4. **FR Heute**: Beschriftung „aujourd’hui“ liegt auf der grauen Bogenspur und berührt den Heute-Punkt (DE „heute“ steht frei). Etikett weiter nach außen/rechts oder
   unter den Punkt.
5. **PT Kalender**: Kartentitel „sábado, 19 de dezembro“ bricht in zwei Zeilen um, weil „Dia do ciclo 24“ daneben steht. Zyklustag unter das Datum setzen oder
   Datum kürzen („sáb., 19 de dez.“).
6. **IT/PT Reiter „Agenda“** für Kalender: „Agenda“ = Terminplaner; üblich „Calendario“ (IT) / „Calendário“ (PT). Seitentitel ist ein Monat – passt nicht zu „Agenda“.
7. **Dunkelmodus Hauptknopf**: Weiß auf #F1675A = 3,1:1. Reicht nur für große/fette Schrift (17 pt semibold grenzwertig). Hellmodus #C3403A = 5,1:1 ✓.
   Lösung siehe Maßnahme 1 (dunkle Schrift auf Koralle = 6,8:1 oder Koralle etwas abdunkeln, z. B. #E5534A = 3,7:1).
8. **Heute/Kalender/Verlauf/Ich**: rote Reiter-Markierung liegt auf der Kante zum Inhalt; beim Scrollen wirkt die durchlaufende Zeile („Do. 10. Dez“) wie
   durchgestrichen. Markierung in die Leiste hinein verschieben oder Leiste mit 1-px-Trennlinie/Milchglas abgrenzen.

## Geschmack (nicht blockierend)
- Hellmodus-Rot zu schwer (siehe a); Koralle wie im Dunkelmodus wäre leichter und eigener.
- Begrüßung: Fließtext fett → regular, nur Anfang fett („Kein Konto, keine Cloud, keine Werbung.“).
- Kalender-Legende zu lang; „Geschätzt · nicht zur Verhütung“ steht auf Heute (Ich) schon – hier auf 2 Zeilen kürzen oder hinter ein (i).
- Eintragen: „Abbrechen“/„Speichern“ als Pillen ungewohnt (iOS: Textknöpfe); Hinweis „Erst etwas auswählen.“ rechtsbündig klein unter dem Knopf wirkt angeklebt.
- Bezahlseite [B]: Rosette ist Allerwelts-Symbol – Ringelblume verwenden; drei Links unten mit großem Abstand wirken leer.
- Heute: „Letzte Einträge“-Karte ist Standard-Liste; als Wochenstreifen mit Punkten wäre sie eigenständiger.

## Je Bildschirm – konkrete Korrekturen
- **1 Begrüßung [B]**: Vorteilstexte regular, nur Kernsatz fett; Hintergrund #F6F7F9 statt #F3F2F7; Knopf Koralle.
- **3 Heute**: Knopf Koralle; Reiter-Markierung nicht auf Inhaltskante; sonst gut (stärkster Bildschirm).
- **4 Eintragen**: Kopfknöpfe als Text; je Gruppe dezente Symbolfarbe oder Symbol in den Pillen (Stimmung, Körper); Hinweis unter dem Datum statt unter „Speichern“.
- **5 Kalender**: Vormonats-Periode in Legendenfarbe; Legende auf 2 Zeilen; Knopf Koralle.
- **6 Verlauf**: nichts Zwingendes; „Als Tabelle anzeigen“ in Grau statt Rot, damit Rot für Daten bleibt.
- **7 Ich**: Auswahl-Pille „Zyklus verfolgen“ nur Tönung #FDEDEB ohne roten Rand; Schalter in Koralle.
- **8 Bezahlseite [B]**: Ringelblume statt Rosette; Hintergrund angleichen; Knopf Koralle (Kontrast prüfen).
- **9 Heute dunkel**: Knopfschrift dunkel (#1A0E0C) oder Koralle leicht abdunkeln für ≥ 4,5:1.
- **L-fr**: „Aujourd’hui“ in Listenzeile/Reiter prüfen; Etikett „aujourd’hui“ frei stellen.
- **L-it**: Reiter „Calendario“.
- **L-nl**: geschützte Leerzeichen / kürzere Zeilen auf Heute.
- **L-pt**: Reiter „Calendário“; Kartentitel einzeilig.

## Die 3 wirkungsvollsten Maßnahmen
1. **Eine Markenfarbe: Koralle #F2655A in beiden Modi** (Knopffläche mit dunkler Schrift oder Koralle für Flächen + #E5534A für Knopf). Löst Rotstift-Doppelung,
   STILREGISTER-Abweichung, schwere Wirkung und den zweiten Rotton auf einmal.
2. **Übersetzungs-Umbrüche und Begriffe** (NL geschützte Leerzeichen, PT Kartentitel, IT/PT „Calendario/Calendário“, FR „Aujourd’hui“ überall).
3. **Kalender entschlacken**: Vormonats-Periode in Legendenfarbe, Legende auf 2 Zeilen – der Kalender ist neben Heute der meistgesehene Bildschirm.
