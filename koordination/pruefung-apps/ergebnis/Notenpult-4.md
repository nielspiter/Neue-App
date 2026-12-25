# Notenpult (NotaVolta) – Ergebnis Runde 4

- Zweig `claude/instrument-leitbild`, Programmstand **4ec04a281e6047df1cee5c4f12455968865566f4** (Start 47afb8b78, Fotosatz davor e08954535). Kern, Proxy und Workflows auf dem App-Zweig nicht geändert, Proxy nicht veröffentlicht.
- **Bau und Tests:** CI-Lauf 51754401813, Prüfstand c9757d677d24ee3cf4bcd054381f4eb64e74dd04 (App-Ordner und Kern gleich dem Programmstand, verglichen). 140 Tests, 0 Fehlschläge (vorher 123).
- **Fotos:** Lauf 51754549043, derselbe Prüfstand, 143 Bilder ohne Warnung, alle angesehen. Verkleinert abgelegt als Commit e4f39c3f0eb5aa8fa3f56b01d4e4f315412aca49 unter `docs/screenshots`; die 63 alten Bilder der App sind ersetzt.
- **4 von 4 Mac-Läufen verbraucht:**
  1. CI 51681229158, Fotos 51682620220 (Prüfstand 37cb6a5f7): Baufehler, behoben.
  2. CI 51692417406, Fotos 51692575051 (Prüfstand 5d74e3e4b): 140 Tests, 1 Fehlschlag (Test zum Original, siehe unten); 143 Fotos verglichen, rund 20 Abweichungen behoben.
  3. CI 51723988297, Fotos 51724130315 (Prüfstand bf46561cb): 140 Tests, 0 Fehlschläge; Linie unter der Kopfzeile fehlte beim Rollen, behoben.
  4. der letzte Stand, siehe oben.
- Texte in 8 Sprachen: `scripts/check_strings.py` meldet „Übersetzungen OK“.

T = Test, F = Foto, Q = nur am Quelltext geprüft.

## Punkte

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Oberfläche H2, 63 Bildschirme | umgesetzt | F 01–64, jedes neben das Entwurfsbild gelegt | kleine Unterschiede unten; kein Foto zu 55 (Menü lässt sich nicht von selbst öffnen) |
| Dunkel, größte Schrift, kleines iPhone, Französisch, Polnisch | umgesetzt | F p01–p65; weitere Sprachen s1–s5; größte Schrift s6, s7 | Englisch, Spanisch, Italienisch, Portugiesisch, Niederländisch nur je ein Bildschirm |
| Querformat beim Üben | umgesetzt | T `testOnlyOpenNotesMayTurn`, `testTappingWinsOverTheLock`, `testAppStartsUprightAndReturnsToIt`; F 26–29, 25c, 25d, p38–p40 | Drehsperre und Weiterklicken beim Drehen nur am echten iPhone prüfbar |
| Noten quer doppelt so groß | teilweise | T `testLandscapeNotesAreTwiceAsLarge`; F 26, p38 | großes iPhone über 2-fach; kleines iPhone mit 16 pt Rand 1,94-fach. Mit Rand geht 2-fach dort rechnerisch nicht |
| Taktlinie statt Taktstufen | umgesetzt | T `testLineFitsForEveryMeter`; F 16, 17, 40–43 | – |
| „Ganz durchspielen“ ohne Rollen (Nachtrag) | umgesetzt, ein Punkt offen (25b, unten) | Entwurf `entwurf7/Notenpult/H2-durchspielen/01–07`; T `testPlayingThroughNeedsNoScrolling`, `testStretchesCountAcrossPages`; F 25, 25b, 25c, 25d, p06b, p37b, p37c | mehrseitige Stücke nur im Test, nicht auf einem Foto; bei größter Schrift rollt die Seite unter den Noten weiter |
| Beispiel „Etüde in C“ | umgesetzt | T `testExampleFitsItsNotes`, `testAnOlderExampleStaysUntouched`; F 04, 12, p52, p59, s2, s3 | – |
| „Foto wird gelesen“ | umgesetzt | nur über den Übergabe-Weg des Kerns; T `testHandoverLeadsBackToTheCamera`, `testReadingPageNamesTheReason`; F 09–11 | mit echtem Netzabbruch nicht ausprobiert |
| K1 „Klick auf“ an den Grenzen | umgesetzt | Notenwerte, bei denen Ziel oder ein Abschnitt aus 30–240 fiele, sind gesperrt und nennen den Grund; T `testUnitSwitchComesBackExactly` | Q; das Menü ist auf keinem Foto |
| K2 „Alle Daten löschen“ nennt den Gratis-Zähler | umgesetzt | 8 Sprachen und `docs/notenpult/privacy.html`; F 64 | – |
| K3 blasse Linien | umgesetzt | Papierkorn höchstens 8 von 255 Stufen, sonst bleibt das Foto; T `testEveryStaffLineSurvivesEvenInPalePrint` und eigener Nachbau in Python | echte, blasse Notenfotos nicht geprüft |
| K4 `APP.md` | umgesetzt | Satz an das Verhalten angepasst | Q |

## Funktionen vorher und jetzt

| Bereich | Vorher (47afb8b78) | Jetzt |
|---|---|---|
| Einstieg | Begrüßung, 11 Instrumente (ein Tipp führt weiter), Überspringen, Niveau, Minuten am Tag, Zurück | alles da; Niveau als Zeilen, Minuten als fünf Knöpfe |
| Pult | heutiges Stück, Titel öffnet das Stück, bei mehreren Wechsel per Menü, Profil, Tempo, Band wählt Abschnitt, Treppe, „Takte … üben“, heute geübt → Tagebuch, Auftritt eintragen/öffnen, Stück ohne Abschnitte, leeres Pult | alles da; Abschnitt zusätzlich als Menü; alles sauber → „Ganz durchspielen“ |
| Neues Stück | fotografieren oder ohne Foto; Gratis-Grenze vor der Eingabe | da, Blatt mit Schließen |
| Foto | Kamera bis 4 Seiten, Zustimmung, Satz dazu, Foto-Prüfung, Abbrechen, Fehlerseiten, nochmal mit denselben Fotos, neues Foto, stille Wiederholung nach App-Wechsel, abgelehnte Fotos zählen nicht | da; Lesen und Fehler auf eigener Seite. Einschränkung: Nach „Abbrechen“ oder „Neues Foto“ ist der freiwillige Satz neu zu tippen |
| Ergebnis | Blatt mit Klammern, Angaben, Unsicherheit, fehlendes Foto, Antwort, Abschnitte mit Starttempo, schwere Stellen und erster Schritt aufklappbar, Ändern, neues Foto, übernehmen, ersetzen, Plus | alles da; dazu „Foto zeigen“ |
| Üben | Abschnitt wechseln, Noten-Ausschnitt, Tempo −/+, Start/Stopp, ohne Metronom, Nochmal/Sauber mit Folgetempo, Rückmeldung, Durchgänge, Tipps und schwere Stellen, Notiz, Aufnahme, Stimmgerät, ganzes Blatt, Zeit am Pult, Bildschirm bleibt an, Uhr hält im Hintergrund, Anruf, Fertig schreibt ins Tagebuch und sichert die Aufnahme | alles da; Tipps, Aufnahmen, Stimmen, Blatt, Notiz in der Werkzeugzeile; neu Querformat und Durchspielen |
| Aufnahmen | anhören, stoppen, löschen, Lautstärke-Verlauf, neueste gratis, Vergleich und ältere mit Plus, Hinweis auf Speicherort | alles da, eigenes Blatt |
| Notenblatt | vergrößern, Doppeltipp, blättern, Seiten hinzufügen (bis 4), tauschen, entfernen mit Rückfrage, Original zeigen, Takte einfassen mit Einrasten, Blatt ohne Noten | alles da; „Original zeigen“ heißt „Foto zeigen“, geht jetzt bei jedem Stück; quer |
| Stücke | Liste, öffnen, neu | da, mit erster Notenzeile |
| Stück | Blatt mit Fortschritt, Abschnitt antippen übt, ganzes Blatt, Zieltempo, Auftritt, Fahrplan (Plus) als Tabelle oder Tagesliste, aufs Pult legen, löschen mit Rückfrage, Ändern | alles da |
| Ändern | Titel, Komponist, Takte, Taktart, Klick auf, Zieltempo, Abschnitte benennen, verschieben, teilen, verbinden, Tempo | alles da; „Klick auf“ sperrt, was nicht ginge |
| Metronom | Zahl, −/+, Regler, tippen, Start/Stopp, Schläge pro Takt 1–16, Fehlerhinweis, läuft gesperrt weiter | alles da |
| Stimmgerät | Ton, Oktave, Wort, Skala, Cent, Hertz, Kammerton, Mikrofon verweigert/fehlt, lässt im Hintergrund los | alles da |
| Tagebuch | Woche, Ziel, Serie, Einträge je Tag, neu, ändern, löschen, Lehrer-Notiz | alles da |
| Bezahlseite | zwei Abos, Gratis-Test, erste Abbuchung, Erinnerung, Wiederherstellen, Bedingungen, Datenschutz, Fehler, Testzugang | alles da |
| Profil | Instrument, Niveau, Minuten, Kammerton, Erinnerung mit Uhrzeit, Sprache, Aussehen, Plus, Abo verwalten, Wiederherstellen, Zustimmung zurücknehmen, alles löschen, Rechtliches, Version | alles da |

Verloren gegangen ist nach dieser Liste keine Funktion. Alte Daten: keine neuen Pflichtfelder, ein schon angelegtes Clementi-Beispiel bleibt unberührt (T).

## Abweichungen vom Entwurf

Offen, nach dem letzten Lauf gesehen:
- F 25b und p06b („Ganz durchspielen“, hochkant, läuft) zeigen die Note auf Schlag 1 statt auf 3 und 2. In Lauf 2 standen sie richtig. Seit Lauf 3 stellt die Foto-Hilfe den Zustand ohne Übergang her; seitdem fehlt der Wechsel. Vermutlich betrifft das nur die gestellten Fotos (die Hilfe ist nicht in der Verkaufsfassung), bewiesen ist es nicht. Quer (25d, p37c) und beim Üben (17, p03) stimmt der Schlag. **Bitte am iPhone ansehen: Wandert die kleine Note hochkant beim Durchspielen mit dem Klick?** Kein Lauf mehr übrig, deshalb nichts mehr geändert.

Vom System vorgegeben:
- Blätter haben unter iOS 26 schwebende, etwas schmalere Form; dadurch liegt ihr Inhalt wenige Punkte anders (F 08, 32–35, 48, 57, 59, 60).
- Löschen-Rückfrage erscheint als Kärtchen statt als Blatt von unten (F 64). Kalender, Schalter und Regler sind die des iPhones (F 39, 53, 62). Das Blatt mit dem Kalender ist höher, weil iOS sechs Wochen Platz hält.
- Zeichen aus Apples Symbolsatz statt gezeichneter: Metronom, Stimmgabel, Blatt, Notiz, Profil, Noten in der Menüleiste.
- iOS vermeidet ein einzelnes Wort in der letzten Zeile: „Wie lange spielst / du schon?“, „Deine Noten / werden gelesen“.
- Bei größter Schrift ist die Menüleiste (Kern) rund 17 pt höher als gezeichnet (F p21, p24, p25).

Vom Inhalt:
- Das aus dem Foto geradegerichtete Blatt ist rund 2 % höher als das gezeichnete; Text darunter steht 12 bis 15 pt tiefer (F 12, 50).
- Beim ersten Ausschnitt im Querformat liegt die erste Zeile rund 13 pt höher (F 25c).
- Titel in der Sprache der App („Etüde in C“, „Étude en do“); der Entwurf schreibt überall „Etude in C“. Datumsangaben hängen vom Aufnahmetag ab. Fertiges Stück beginnt die Treppe bei 72 statt 64 (echter Startwert des ersten Abschnitts).
- F 14 ohne den Satz „Nicht alles war gut lesbar“, weil das Beispiel sicher gelesen ist. „Beispielpreise“ steht auf F 61 nur, weil im Simulator kein Store antwortet.

Bewusst so gebaut:
- „Wann“ im Tagebuch und die Uhrzeit der Erinnerung zeigen den Wert blau wie gezeichnet; ein Tipp klappt den Drehwähler darunter auf.
- Nach dem Tippen auf „Vergrößern“ bleibt das Bild quer, bis das iPhone wirklich quer gehalten wurde. Sonst spränge es bei Drehsperre sofort zurück.
- Bei mehr als zwei Systemen quer wird überall geblättert statt gerollt, wie im Nachtrag.
- „Foto zeigen“ steht auch dann da, wenn das Blatt nicht geglättet werden konnte, aber ein Original vorliegt.
- „Takte 1–32“ steht auch im Menü eines Abschnitts, wenn es Aufnahmen vom ganzen Stück gibt; sonst wären sie von dort nicht erreichbar.
- Lange Rückmeldungen zeigen nur ihren ersten Satz, VoiceOver liest alles.
- Bei größter Schrift fehlen auf der Übe-Seite der Einführungssatz und auf dem Pult „Beispiel“, wie gezeichnet. Text wächst bis „accessibility2“.
- Nach „Abbrechen“ oder „Neues Foto“ ist der freiwillige Satz zum Foto neu zu tippen.

## Geänderte Tests
Gelöscht ohne Ersatz: keiner. Angepasst, weil sich der Gegenstand geändert hat:
- `testStairsFitForEveryMeter` → `testLineFitsForEveryMeter` (Taktstufen gibt es nicht mehr); `testFlatLadderStillClimbs` → `testLadderFillsItsWidth` (die flache Treppe gibt es nicht mehr).
- Beispiel jetzt 32 Takte und 4 Abschnitte statt 38 und 5; Texte der Urteilsknöpfe und des Stimmgeräts nach Entwurf.
- `testOriginalIsKeptAndGoesWithItsPage`: statt der Pixelzahl, die beim neuen Beispielfoto nichts mehr aussagt, prüft er, dass das Original die Tischkante zeigt und die Seite nicht.
- `testOtherUnitKeepsTheSpeed`: Das stille Kappen bei 30 und 240 ist kein gewolltes Verhalten mehr (K1).

## Nicht geprüft
- Echtes iPhone: Drehsperre, Drehen bei laufendem Klick, Bluetooth-Verzögerung, Anruf, Aufnahme, Kauf, Bedienung mit VoiceOver. Es gab keine Bedientests, nur Einzeltests und Fotos fester Zustände.
- Echte Notenfotos (Zeilen-Erkennung, blasser Druck, Handschrift, mehrere Seiten): nur Beispielblatt und künstliche Blätter.
- iOS 17 und 18: Die Fotos entstanden unter iOS 26. Muttersprachler haben die Texte nicht gelesen.
- Der Proxy muss vor oder mit der App veröffentlicht werden (Auflage aus Prüfung 11 bleibt).
