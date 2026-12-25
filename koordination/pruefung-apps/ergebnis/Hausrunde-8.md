# Hausrunde (Lapio): neue Oberfläche nach Entwurf H2

## Stand und Läufe
Gepusht auf `claude/laufen-leitbild`: **edef1e14c** (App-Code 93cc5c7a9, danach nur Fotos). Basis 2cebbb21b. Kern `Packages/PhotoCore` unverändert. `check_strings.py`: „Übersetzungen OK“ (Warnungen nur bei anderen Apps).
Vier von vier Durchgängen verbraucht (`claude/pruef-hausrunde9`, macos-26-intel):

| Nr. | App | Tests (CI) | Fotos | Ergebnis |
|---|---|---|---|---|
| 1 | e9158b479 | 51739722358 | 51739736121 (186) | 125 Tests, 1 Fehler: Ringe 8,2 s statt höchstens 3 s; mehrere Fotos zu früh |
| 2 | d61354ec3 | 51791962951 | 51791977772 (186) | 125 Tests, 1 Fehler: Ringe 3,55 s; Grenze nicht verändert, Rechnung schneller gemacht |
| 3 | 264f68bff | 51823199936 | 51823214802 (186) | 125 Tests, 0 Fehler (1. Anlauf: Mac verloren, neu gestartet) |
| 4 | 93cc5c7a9 | 51844469559 | 51844484347 (18) | 125 Tests, 0 Fehler; nur betroffene Fotos neu |

Fotos in `docs/screenshots`: 186 = 62 Bildschirme je 402, 375 und 320 pt. 168 stammen aus Durchgang 3, 18 aus Durchgang 4; dazwischen änderte sich nur die Lupe bei wenig Platz. Kein altes Foto war überzählig.

## Entwurf, gebaut, Abweichung
Beispielzahlen weichen überall ab (z. B. 24:03, 37:38, Ring 9): Sie kommen aus den Beispieldaten der App.

| Bildschirm | Gebaut | Abweichung vom Entwurf |
|---|---|---|
| 1 bis 3 Begrüßung, Fragen, Plan | wie Entwurf | keine sichtbare |
| 4 Heute | wie Entwurf | bei offener Frage und kleinem iPhone weitere Runden erst beim Rollen |
| 5 Aufzeichnen | wie Entwurf | keine sichtbare |
| 6 Auswertung | wie Entwurf, Lupe an der Stelle | fehlt der Platz (375/320 mit zwei Hinweisen), kommt die Lupe erst beim Berühren |
| 6c, 6d Gespeichert, neue Bestzeit | Ringe wie Entwurf | Schilder immer am rechten Rand |
| 6e, 6f Kürzere Runde | wie Entwurf | „dieses Mal“ statt „dieser Lauf“ (gilt auch fürs Rad) |
| 6h Offene Strecke | Außenring grau statt schwarz | Vorgabe aus Urteil 4 |
| 7 Runden | Namen einheitlich 17 pt | höchstens 2 Zeilen, dann „…“; Streckenbild 88 x 80 (Urteil geht vor) |
| 7b Eine Runde | wie Entwurf | Zurück ist der runde iOS-26-Knopf, Inhalt rund 15 pt tiefer; Stift ist Apples Zeichen |
| 8, 9 Verlauf, Ich | wie Entwurf | keine sichtbare |
| 10 Bezahlseite | wie Entwurf, Titel „deine Bestzeit“ | Bild 154 statt 156 pt hoch |

Aufgaben aus den Urteilen: Ringe-Satz, Außenring offener Strecken, einheitliche Namen, Titel „deine Bestzeit“, Legende auf 320 pt und Schilder am rechten Rand sind erledigt; „Bestzeit“ berührt die Strecke nicht mehr. Schneller ist grün und doppelt gezogen, langsamer rot und dick, dazu Zahl und Legende: Farbe ist nie das einzige Zeichen.

Kleine Reste, nicht behoben:
- „Rheinuferpromena-de“ wird von iOS auf 375 pt unschön getrennt.
- Spanisch auf 375 pt: letzte Zeile auf Heute liegt an der Leiste an (rollbar). 320 pt: „Ja, eigene Runde“ zweizeilig, Wochenbalken unter der Leiste (rollbar).
- Foto 9b endet knapp vor den letzten Zeilen (nur der Foto-Schalter, die App rollt weiter).
- Ist die Bestzeit jünger als ein geöffneter alter Lauf, liegt ihr Ring trotzdem mit im Bild.

## Ringe und Rechnung
Einmal gerechnet und gemerkt (bis 80 Bilder), im Hintergrund. Gegenprobe mit fremder Rechnung: meist unter 0,2 pt Abweichung, höchstens rund 1,1 pt in einer Bucht.
Behobene Rechenfehler, mit Tests: Zwischenzeiten ergeben jetzt gerundet genau die Gesamtzeit; bei verschieden langer GPS-Messung wird anteilig verglichen. Erkennung und Messregeln unverändert. Portugiesisch „quilômetro“ mit korrigiert.

## Funktionen vorher und jetzt
| Ort | Vorher | Jetzt |
|---|---|---|
| Begrüßung, Fragen, Plan | Weiter, Zurück, 3 Sportarten, 4 Ziele, Preis-Satz, Stand gemerkt, Standortfrage | alles da |
| Heute | Start / laufende Aufzeichnung, andere Sportarten, Frage Ja/Nein, Woche, 2 weitere Runden, fester Startknopf bei größter Schrift | alles da |
| Heute, VoiceOver | Bestzeit, zuletzt, Ringsatz, Farben je km, Woche | da; Farben je km entfallen dort (im Bild auch nicht mehr), stehen in 6c |
| Aufzeichnen | Ausblenden, GPS-Ansage, Runde erkannt, Standort-Hinweis, Pause, Ende 2 s halten, „Zu kurz“, Plus-Hinweis | alles da; neu: Ansage „Pausiert“ |
| Auswertung | Teilen Bild + GPX, Löschen, Schließen, Tippen/Ziehen, alle Kilometer, Höhenprofil, Speichern, noch einmal speichern, Ring antippen | alles da |
| Eigene Angabe | werten/zurücknehmen, Grund, fehlende Meter, unbekannte Pause, andersherum, Satz „nach deiner Angabe“ | alles da |
| Runden | 3 Filter, Zeile öffnet Runde, leerer Text, Fußtext | alles da |
| Eine Runde | Zurück + Wischen, Start, Name ändern, Einheiten öffnen, Grund je Zeile, Auflösen | alles da; Name über Stift und Eingabefenster |
| Verlauf | Woche/Monat/Jahr, Einheiten öffnen, Plus-Hinweis, große Schrift als Liste | alles da |
| Ich | Ziel, km/mi, 9 Sprachwahlen, Sperrbildschirm, Bestleistungen, CSV, Apple Health, Preise, Abo, Wiederherstellen, Löschen, 3 Links | alles da |
| Bezahlseite | 2 Tarife, Kaufen, Meldungen, erneut laden, Testfreischaltung, Wiederherstellen, Rechtliches | alles da |
| App | Fragen nach Abbruch, Standort-Fenster, Bewertungsfrage, Health-Übernahme, Sperrbildschirm-Anzeige | unverändert |

## Geänderte Tests (112 vorher, 125 jetzt)
- Neu: `Runde9Tests` mit 16 Tests (Ringe, Rechenzeit, Zwischenzeiten).
- `LibraryTests`: `testRingeJeLauf`, `testZeitAmGruenenRing`, `testZuletztAmRing` entfernt (alte Ringe und Schildsuche gibt es nicht mehr, ersetzt durch `Runde9Tests`). Neue Maße aus dem Entwurf: Strichstärken 4,5/6/7,5, 8 statt 12 einzelne Ringe, Bezahlbild 100/154 statt 96/150 (Abstand 60 statt 68), Lupe 56 statt 58.
- `Runde7Tests`: Ringe auf kleinem iPhone neu, Regel für Rundennamen strenger, neu: Lupe nur bei genug Platz. `Runde8Tests`: neue Grund-Sätze. `RundenRegelTests`: nur neuer Funktionsname.

## Nicht geprüft
- Echtes iPhone, GPS, Apple Watch/Health, VoiceOver im Betrieb, Bewegung der Ringe (nur Endbild gesehen).
- Ein echtes 320-pt-Gerät: nur schmales Fenster im Simulator. Rechenzeit nur im langsameren Testbau gemessen.
- Übersetzungen nicht von Muttersprachlern gelesen.
