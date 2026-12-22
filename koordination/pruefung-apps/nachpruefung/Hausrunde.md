# Hausrunde (Lapio) – Nachprüfung
Lauf 1, 22.12.

**Stand:** `claude/laufen-leitbild` 30ac13626. Mac-Lauf 50939148732 grün (35 Tests, 0 Fehler), Prüf-Commit c9e7b478f; Quelltext danach **nicht** geändert. Letzter TestFlight-Bau dieses Zweigs: 328 vom 20.12., also **vor** dem Umbau.
Pfade ab `Apps/Hausrunde/`. Rechenlogik in Python nachgebaut (`nachpruefung/hr.py`).

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Auto-Pause | bestanden | Sources/Track/Recorder.swift:74, :250-264, :329-357; eigene Rechnung: 60 s Lauf + 60 s Ampel + 60 s Lauf = 120 s; Test Tests/RecorderTests.swift:38 prüft dasselbe. Lücke: N3 |
| P2 Apple Health in TestFlight | offen (Inhaber) | Schritt in .github/workflows/testflight.yml und Config/archiv_berechtigungen.txt vorhanden, Fehlertext da (MeView.swift:127-130). Seit der Änderung kein TestFlight-Lauf, Protokoll und Gerät stehen aus |
| P3 Schutz vor Datenverlust | **durchgefallen** | Sichern und Anbieten geht (Recorder.swift:213-221, RootView.swift:113-116, Test :76). „Fortsetzen“ verfälscht aber die Einheit: N1 |
| P4 ohne Standort-Freigabe | bestanden | Recorder.swift:82-90, :119, :130; RootView.swift:86-88; Test :98. Entzug während des Laufs: N2 |
| P5 Zeitzone | bestanden | Track/RouteMath.swift `isoCalendar` = `.current`; Test :135 (New York, 20 Uhr); kein „Berlin“ mehr im Quelltext |
| P6 Datenschutzsatz | bestanden | `me.privacy.body` in 8 Sprachen ohne Kartenbilder |
| P7 späte Uhr-Läufe | bestanden | HealthLink.swift:125, :155-161; Test :129 prüft nur die Startzeit, die Doppelten-Sperre nur gelesen |
| P8 Feldtest | offen (Inhaber) | – |

**Zählung:** bestanden 5 · durchgefallen 1 · offen 2

## Neue Aufgaben
**Hausrunde-N1 Erfundene Kilometer nach „Fortsetzen“ und nach Pause (schwerster Befund)** · Problem: Nach Fortsetzen (Recorder.swift:140-157) oder Pause → Weiter wird der nächste Punkt mit dem letzten vor der Unterbrechung verbunden. Die Sprung-Sperre (:319) verwirft Punkte nur, bis Abstand ÷ Zeit unter 60 m/s fällt, dann zählt der ganze Sprung. Gerechnet: App-Abbruch, 1200 m weiter, Fortsetzen → 21 Punkte weg, danach +1266 m in 22 s; statt 2097 m stehen 3297 m da. Das ergibt eine falsche Bestleistung über 1 km und eine falsche Runde. · Änderung: nach `resume` und `resume(from:)` einen neuen Abschnitt beginnen: erster Punkt ohne Strecke anhängen; Länge, Abschnitte und `bestEffort` nicht über die Lücke rechnen (Kennzeichen am Punkt). · Abnahme: Test: 400 s Lauf, 1200 m Versatz, fortsetzen, 300 s Lauf → Strecke = beide Laufteile ± 10 m, `bestEffort(1000)` nicht schneller als gelaufen; dasselbe mit Pause/Weiter.

**Hausrunde-N2 Freigabe unterwegs entzogen: Uhr läuft weiter** · Problem: `locationManagerDidChangeAuthorization` (:268-285) behandelt nur das Erlauben. Bei „Nie“ oder ungenau während des Laufs erscheint der Hinweis „deshalb startet die Uhr nicht“, die Uhr läuft aber. · Änderung: bei `isActive && isBlocked` pausieren und sichern, eigener Satz. · Abnahme: Test: laufende Einheit, Zugriff auf `.denied` → Phase `.paused`, Zeit steht.

**Hausrunde-N3 Auto-Pause greift nicht, wenn iOS kein Tempo liefert** · Problem: `guard speed >= 0` (:330). Meldet iOS −1 (kein gültiges Tempo), zählen 60 s Stillstand voll mit (gerechnet: 120 statt 60 s). · Änderung: bei −1 Tempo aus Weg und Zeit der letzten 6 s bilden. · Abnahme: Test: Lauf, dann 60 s gleiche Stelle mit Tempo −1 → Bewegungszeit ohne diese 60 s (± 6).

**Hausrunde-N4 Kürzere Runde wird „Bestzeit“** · Problem: Eine Runde passt bei ±10 % Länge (`lengthTolerance`), Bestzeit ist die kleinste Zeit (Library.swift `best`). 5,0 km in 5:00/km = 1500 s verliert gegen 4,5 km in 5:10/km = 1395 s. · Änderung: Zeiten auf die Rundenlänge umrechnen oder für die Bestzeit höchstens 2 % kürzer zulassen. · Abnahme: Test mit diesen zwei Läufen → der 5:00er bleibt Bestzeit.


---
# Design neu benotet (blind), Lauf 1

# Hausrunde – Design-Blindprüfung
Nicht vorhanden: Begrüßung/Fragen (Nummern 1–3), Standort-Freigabe, erster Tag ohne Runde, größte Schrift. Diese Zustände sind nicht bewertet.

| Punkt | Note | Bilddetail |
|---|---|---|
| Leicht/modern | 8 | 4-heute: eine Strecke, ein schwarzer Knopf, dünne Ziffern. 7-runden stapelt dagegen drei volle Karten |
| Menschlich statt KI | 9 | 5-aufzeichnen: Lupe über „Du“ und „Bestzeit-Ich“ ist eine echte Idee, keine Vorlage |
| Eigenständig | 9 | Rundenform mit limettenfarbenem Punkt zieht sich durch Heute, Lauf, Auswertung und Runden; im Haus einmalig |
| Klarheit | 8 | „Lauf starten“ in unter 2 Sekunden klar. In 7-runden bleiben die kleinen Säulen ohne Erklärung |
| Handwerk | 7 | 8-verlauf und 9-ich: schwebender Startknopf auf grauem Streifen verdeckt Zeilen; „1 Einheiten“; Bezahlseite in anderer Schrift |

## Aufgaben nach Wirkung
**Hausrunde-D1 · 8-verlauf, 9-ich**
Stört: „Aufzeichnung starten“ liegt auf einem grauen Balken und schneidet „Kirchberg-Schleife“ und „Apple Health“ an; im Profil hat der Knopf nichts zu suchen. Lösung: Knopf auf beiden Bildschirmen streichen, grauen Balken ebenso; Start bleibt auf Heute und je Runde. Unterer Innenabstand der Liste 24 pt über der Menüleiste.
Abnahme: kein schwebender Knopf, keine halb verdeckte Zeile durch ein Fremdelement.

**Hausrunde-D2 · Markenzeichen „Die Runde ist die Auswertung“ (6-auswertung)**
Stört: Strecke oben ist einfarbig und stumm; darunter acht fast gleich lange rote Striche, die nichts zeigen. Lösung: Runde auf volle Breite × 280 pt, ohne Karte. Linie je Abschnitt nach Abstand zur Bestzeit: schneller #B4E600 in 10 pt, gleich #101418 in 4 pt, langsamer #D9453D in 7 pt; Kilometerpunkte 1–7 daneben in 13 pt. Finger auf der Linie zeigt „km 6 · 5:55 · +6 s“ in 28 pt. Tabelle eingeklappt hinter „Alle Kilometer“. Danach als Standbild teilbar.
Abnahme: ohne Text erkennbar, wo Zeit verloren ging; Tabelle nicht im ersten Bild.

**Hausrunde-D3 · 10-bezahlseite**
Stört: Systemschrift statt der eigenen runden Schrift, Läufer im schwarzen Kästchen, „Mal“ allein in Zeile zwei; das Beste der App fehlt. Lösung: Symbol durch die Lupe mit zwei Punkten aus 5-aufzeichnen ersetzen (volle Breite × 180 pt). Titel in der App-Schrift 30 pt, „Schneller als / dein letztes Mal“ fest umbrochen. „Günstiger pro Monat“ als einfacher 13-pt-Text „2,08 € im Monat“. Fußlinks in eine Zeile 13 pt.
Abnahme: Lupe sichtbar, eine Schrift, kein Einzelwort in einer Zeile, unten kein 45-pt-Abstand zwischen Links.

**Hausrunde-D4 · 7-runden**
Stört: je Karte Name, Form, zwei Zeiten, Abweichung, Säulen, zwei Links; nur zwei Runden passen ins Bild. Lösung: Zeile statt Karte, 104 pt: links Form 72 × 72 pt, Mitte Name 20 pt und „7,4 km · 6×“ 13 pt, rechts Bestzeit 32 pt dünn und „zuletzt +44 s“ 13 pt. Säulen, „Verlauf“ und der Starttext entfallen, Antippen öffnet die Runde; Trennlinie #E3E8ED.
Abnahme: mindestens vier Runden sichtbar, Form ist das größte Element links.

**Hausrunde-D5 · 5-aufzeichnen, 12-aufzeichnen-dunkel**
Stört: „hinter deiner Bestzeit“ und „10 s“ gut, aber Legende 11 pt und „Nächster Abschnitt …“ 13 pt sind im Laufen unlesbar; oben steht die Strecke doppelt (4,52). Lösung: Legende weg, „Du“/„Bestzeit“ 13 pt halbfett direkt in die Lupe; Balken „Seerunde erkannt“ nach 5 s ausblenden; „10 s“ auf 112 pt; Abschnittszeile streichen oder 17 pt.
Abnahme: 4,52 steht nur einmal, während des Laufs kein Text unter 13 pt.

**Hausrunde-D6 · 4-heute, 8-verlauf**
Stört: Wochenbild mit einem einzigen Balken auf leerer Fläche; 8-verlauf hat keine Wochentage über den Säulen; „1 Einheiten“. Lösung: in Heute Balken durch eine Linie 8 pt ersetzen (5 von 30 km, #B4E600 auf #E8ECF0), Tage weglassen; so rückt die erste Hausrunde ganz ins Bild. In 8-verlauf M D M D F S S 11 pt über die Spalten; „1 Einheit“.
Abnahme: erste Runde in 4-heute nicht angeschnitten, Wochentage lesbar, Einzahl richtig.
