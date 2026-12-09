# Wiederwert: Automatische Rundgänge im Simulator

Stand: 9.12.2026 (WW-0172 bis WW-0183). Ziel `WiederwertUITests` mit eigenem Schema; nicht in der normalen CI. Laut
Entscheidung der Steuerung (9.12.) laufen die Rundgänge im Nachweis-Lauf jedes Pakets, das App-Abläufe ändert: Dort
hängt der Wegwerf-Zweig das Ziel ins Test-Schema (`project.yml`, nur auf dem `-lauf`-Zweig).

## Wie sie laufen

- Start je Rundgang mit `-qaReset YES` (nur Debug-Bauten): Einstellungen, Schlüsselbund-Einträge der App und alle Teile
  gelöscht, wie nach einer frischen Installation (`Sources/QAReset.swift`).
- Kamera über `-qaShutter YES` (Kern, nur Debug): Der Auslöser liefert das Beispielfoto.
- Ohne Vermittler-Adresse wertet der Kern mit dem Beispiel-Ergebnis der App aus (`DemoItem.json`). Das ist **keine echte
  KI** und zählt nicht als Gratis-Auswertung. Ein Beispiel-Ergebnis legt die App beim bloßen Schließen nicht ab.
- Jede Klasse gibt ihre Zeilen am Ende zusammen aus, weil die CI nur das Ende des Protokolls behält:
  `QA-TIPPS-ZUSAMMEN` (Tipps je Weg mit Grenze), `QA-A11Y-SUMME`, `QA-A11Y-ARTEN`, `QA-ZEIT` (WW-0192: Sekunden je Foto vom Foto-Knopf bis zum Ergebnis; Grenze je Foto 180 s), `QA-A11Y-KONTRAST` (Ergebnisseite mit Aussehen), `QA-A11Y-LAGE` (abgeschnitten je Lage: frei, am Leistenrand, außerhalb, System-Suchfeld), `QA-A11Y-BEFUND` (freie zuerst). Die Bedienhilfen-Klasse läuft zuletzt; ihre Zeilen verdrängen die `QA-TIPPS`-Zeilen aus dem gekürzten Protokoll, die Wege gelten dann über die bestandenen Prüfungen (jede Grenze ist eine Zusicherung).
- Bildschirmfotos liegen als Anhänge `privat-*` im Ergebnis des Laufs (xcresult); die CI lädt es nicht hoch.

## Wege und Grenzen

| Weg | Datei / Test | Grenze | Herleitung |
| --- | --- | --- | --- |
| Foto bis Inserat (leerer Stapel) | `FotoBisInseratUITests` | 8 | großzügig, erster Rundgang |
| Erststart: Fragebogen bis erstes Ergebnis | `HauptwegeUITests.testErststartBisErstesErgebnis` | 8 | 5 Fragebogen-Seiten + Zustimmung + Foto-Knopf + Auslöser |
| Zweites Teil bis Inserat (Messlatte Nr. 33) | `…testDreiTeileZweitesTeilUndTafel` | 4 | SOLL §11 „schnell 5 + 1“ ohne Teilen-Knopf und Menü |
| Stapel bis Häkchen-Tafel (drei Teile) | ebenda | 3 | heutiger Aufbau (WW-0082), Masterplan nennt keine Zahl |
| Erste Übergabe (Börse auf der Karte wählen) | `…testUebergabeAnEineBoerse` | 2 | Karte + Börse |
| Übergabe ab dem zweiten Teil | ebenda | 1 | Messlatte Nr. 33 „Übergabe mit einem Tipper“ (WW-0179) |
| Vom Ergebnis bis in die Börse (Webseite) | ebenda | 2 | ein Tipp in die Hilfe, ein Tipp „… kopieren und … öffnen“ (WW-0183) |
| Andere Börse wählen | ebenda | 1 | Rückweg zur Karte |
| Tafel mit abgehaktem Teil bis „Fertig“ (WW-0190) | `HauptwegeUITests.testTafelMitAbgehaktemTeilBisFertig` | 4 + n | Teil 1 bei Kleinanzeigen abgehakt → Tafel zeigt „schon eingestellt“; „Inserat k von n“ bis „Fertig“ |
| Bedienhilfen-Prüfung (Apple-Audit) | `PruefBedienhilfenUITests` | – | sammelt alle Befunde je Seite hell/dunkel/größte Schrift; scheitert seit WW-0188 an „Contrast failed“ und an neuem freiem „Text clipped“ (bekannte Liste `knownClipped`), nur wenn eine zweite Messung nach 3 s den Befund bestätigt; einmalige stehen als `QA-A11Y-WACKEL` |
| Beenden während der Auswertung | ebenda | – | sauberer Neustart im Stapel, danach normales Ergebnis |

## Letzte Ergebnisse

| Lauf | Stand | Ergebnis |
| --- | --- | --- |
| 48234473293 (Versuch 2) | WW-0179 | Erststart 7/8, ZweitesTeil 3/4, Tafel 3/3, ErsteUebergabe 2/2, UebergabeBoerse 1/1, AndereBoerse 1/1 |
| 48243201571 | WW-0180/0181 | alle 8 UI-Tests grün; Unit-Test WW0104 (Wortsuche) rot, behoben |
| 48254232199 | WW-0183 | 8 UI-Tests grün, Weg bis in die Börse (Safari mit Kleinanzeigen) bestanden |
| 48258616740 | WW-0180–0184 auf Kern 559 | 8 UI-Tests grün; Bedienhilfen-Prüfung 82 Befunde (Kontrast 44, abgeschnitten 25, …) |
| 48269663713 | WW-0185 Diagnose | 91 Befunde, Contrast failed 55 – gemessen während der Einblendung |
| 48279570347 | WW-0185 auf Kern 564 | 8 UI-Tests grün; mit 2 s Wartezeit 34 Befunde, kein „Contrast failed“ (abgeschnitten 25, knapp 4, Schriftgröße 3, Tippfläche 2) |
| 48299924469 | WW-0188 auf Kern-Runde 4 (575) | 8 UI-Tests grün; 31 Befunde; „abgeschnitten“ 22 = 3 System-Suchfeld + 19 frei in 7 Texten ohne Zeilengrenze oder Zuschnitt (gelten als Prüf-Irrtum, Gerät offen) |
| 48304213155 | WW-0188 Teil 3 (gleicher Stand) | Wächter schlug an: 4× „Contrast failed“ („Weitere Fotos“ Kamera, „Leg los“ Stapel größte Schrift), im Lauf davor 0 → Messung schwankt; seither zweite Messung |
| 48316720801 (Versuch 2) | WW-0189 | 8 UI-Tests grün; 29 Befunde, „Contrast nearly passed“ 4 → 2 (Profil-Überschrift „Verkaufen“ behoben); Tippfläche im Profil ist ein `VerticalTextView` ohne Namen (offen). Versuch 1: „Audit failed to complete in time“ neben dem Fotolauf |

Weitere Ergebnisse trägt das jeweilige Paket in `koordination/aufgaben/` auf `cznay1` ein.

## Was die Rundgänge nicht belegen

Echte KI-Auswertung, Gerät (W-12), Bezahlseite und Kauf, Übergabe in eine installierte Börsen-App (belegt ist nur die Webseite in Safari), Zeit gegen einen
neuen Chat in einer allgemeinen KI-App, Sicherung einlesen unter iOS 17 ohne Neustart.
