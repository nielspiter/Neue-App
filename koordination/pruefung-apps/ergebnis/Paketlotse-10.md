# Paketlotse (Pakuno): Ergebnis Runde 10
25.12.2026 (UTC) · Zweig `claude/paket-leitbild` · Ausgang `77de3f47d` (Programm `bdb56d209`)
Programmstand jetzt `a44c48ee7`, darüber nur der Foto-Commit `d01fff8ba`. Dies ist ein Baubericht, kein Prüfurteil.

## Vorgaben
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Oberfläche nach C6 | umgesetzt | 31 Fotos neben den Entwurf gelegt; die fünf nachgemessenen meist 0 bis 3 pt daneben | bis etwa 6 pt unter dem zweizeiligen Code, siehe Abweichungen |
| Altes Aussehen entfernt | umgesetzt | `Schrift.swift`, `Kopf.swift`, `Code.swift` neu, alle Ansichten umgebaut; Suche nach ungenutzten Namen | – |
| Knopf „Ich hab’s abgeschickt“ in 8 Sprachen | umgesetzt | `returns.done.sent`, Fotos 17, 49, 85, 118 | im Entwurf steht noch „Ist abgeschickt“ |
| „Zurück bis …“ neben dem Knopf, kleines iPhone | umgesetzt | Fotos 134 (deutsch), 137 (polnisch): bricht sauber nach „Zurück bis“ um | – |
| Zweizeiliger Code nur bei 6 Ziffern und einer Abholung | umgesetzt | `testOnlySixPlainDigitsGetTwoLines`, Fotos 40 bis 45, 07 | – |
| Code: VoiceOver eine Nummer, Kopieren ohne Umbruch | umgesetzt | `testCodeIsSpokenAsOneNumber` | nicht angehört |
| Ziffernbreiten in SF Pro | gemessen | 482913 zweizeilig: Schriftgröße 200 pt (großes iPhone), 189,5 pt (kleines); `testTwoLineCodeFillsTheRow` | Entwurf (Inter): etwa 190 und 180 |
| U1 Beträge | umgesetzt | mehr als zwei Nachkommastellen gelten als unlesbar, „´“ und „,-“ werden verstanden (`Models.swift:257-268`, Test) | – |
| U2 Zugestelltes auf „Problem“ | umgesetzt | Code und Frist werden geleert, umkehrbar (`PaketlotseApp.swift:214`), `testDeliveredPickupWithAProblemIsNoPickup` | – |
| U3 Hilfeseite, STORE.md | umgesetzt | `docs/paketlotse/support.html:10`, Verweise in `STORE.md` | – |
| U4 Ansage bei unlesbarem Betrag | umgesetzt | `ReturnsView.swift:330` | kein Test, nicht angehört |
| U5 Portugiesisch | umgesetzt | durchgehend „a app“, einheitliche Anrede | kein Muttersprachler |
| 8 Sprachen | umgesetzt | `check_strings.py`: „Übersetzungen OK“ | – |
| Dunkel, größte Schrift, kleines iPhone | umgesetzt | Fotos 90 bis 103, 110 bis 120, 130 bis 150 | – |
| Kern unverändert | ja | kein Unterschied in `Packages/`, `proxy/`, `.github/` auf dem App-Zweig | – |
| Fotosatz | umgesetzt | 122 neue in `docs/screenshots`, 108 alte entfernt | auf 900 Bildpunkte Höhe verkleinert |

## Funktionen vorher und nachher
Links jede Funktion des Stands `bdb56d209` (vor dem Umbau aus dem Quelltext aufgeschrieben), rechts ihr Platz jetzt.

| Bereich | Funktion vorher | Jetzt |
|---|---|---|
| Start | Datum, Weg zu „Ich“ | da, Kopfzeile |
| Start | „Heute: …“ mit Dienst, Tippen öffnet die Sendung | da, Kopf |
| Start | mehrere heute, auf- und zuklappen | Stapel im Kopf, einzeln unter „Heute“ in der Liste; Klappen entfällt laut Vorgabe |
| Start | Abholung mit Code, Band, Weg zu „Abholen“ | da |
| Start | Problem mit Knopf zum Dienst, ohne Nummer „Sendung ansehen“ | da |
| Start | „n Pakete offen“ | da |
| Start | nächste Abholung mit Code, „n weitere abholen“ | da, Gruppe „Abholen“ |
| Start | Probleme, mit Tag, ohne Tag in fester Folge | da, Gruppen Klären · Morgen · Tag · Unterwegs · Neu |
| Start | „Zugestellt (n)“ zum Archiv | da |
| Start | leere Seite mit Knopf | da, Plus bleibt jetzt stehen |
| Überall | langes Drücken: wieder in Zustellung, angekommen/abgeholt, wiederherstellen, löschen mit Rückfrage; dieselben Wege für VoiceOver | da |
| Überall | Rückgängig 5 s (VoiceOver 20 s), verfällt bei neuerem Eintrag | da, neu auch für Retouren |
| Leiste | drei Reiter, Plus legt passend an, Gratis-Grenzen, langes Drücken zeigt groß | da |
| Abholen | Code groß, volle Helligkeit | da, sechs Ziffern zweizeilig |
| Abholen | Name öffnet die Sendung; Ort | da |
| Abholen | Frist, Band, Feld von gestern reißt ab | da |
| Abholen | Code eintragen, Frist eintragen, Angaben ändern | da („Ändern“) |
| Abholen | Abgeholt | „Ich hab’s abgeholt“, neu je weiterem Paket „Hab’s abgeholt“ |
| Abholen | weitere nach oben tauschen | da, Tippen auf den Text |
| Abholen | leer: Paket auswählen oder Sendung hinzufügen, danach Codefeld | da |
| Abholen | – | neu: Code kopieren (langes Drücken, VoiceOver) |
| Angaben | Code, Ort, Adresse, Frist setzen/entfernen, Hinweis „zu spät für eine Erinnerung“, kein Verlust durch Wischen | da |
| Sendung | Name ändern | da, Tippen auf den Titel |
| Sendung | Stand wählen, Herkunft, Nachfrage nach Code und Frist | da, oberste Verlaufszeile |
| Sendung | Dienstseite, Ist angekommen, heute wieder in Zustellung | da |
| Sendung | erwarteter Tag setzen/entfernen | Lagezeile und Menü „…“ |
| Sendung | Nummer kopieren | da |
| Sendung | Verlauf mit Zeit, Herkunft, Notiz des Dienstes | da |
| Sendung | Notiz; Menü: Angaben, Wiederherstellen, Dienst ändern, Notiz, Löschen | da |
| Archiv | nach Monaten, Name, Dienst, Tag | da |
| Retouren | eintragen, ändern, löschen (Blatt und langes Drücken) | da |
| Retouren | Summe des Gelds, das noch kommt | Fußzeile, oder oben, wenn alles weg ist |
| Retouren | nächster Schritt je Retoure, Band bei der nächsten | da |
| Retouren | Erledigte auf- und zuklappen | da |
| Retouren | – | neu: „Ich hab’s abgeschickt“ und „Geld ist da“ direkt |
| Retoure (Blatt) | Artikel, Laden, Betrag mit Prüfung, Frist, abgeschickt am, Sendungsnummer, Geldtag, Geld da, 14-Tage-Hinweis | da |
| Hinzufügen | einsetzen, tippen, scannen, neu scannen, Kreuz ohne Kamera | da |
| Hinzufügen | Dienst erkannt, ändern, mehrdeutig, unbekannt, Name, speichern, Einstellungen öffnen | da |
| Bezahlseite | Jahr/Monat, Test, Erinnerung, Vergleich, wiederherstellen, Bedingungen, Datenschutz, erneut laden, Testzugang | da |
| Ich | Plätze, Plus ansehen, Sprache, Aussehen, Erinnerungen mit vier Arten, Abo, Käufe, Datenblatt, Datenschutz, Bedingungen, Hilfe, alles löschen, Version mit Testzugang | da |
| Hinten | Erinnerungslogik, Tageswechsel, Datenfelder, alte Daten, Sprachen | unverändert |

## Läufe
| Lauf | Inhalt | Prüfstand | App-Stand | Ergebnis |
|---|---|---|---|---|
| 51637525536 | Bau, Tests | `9950225f3` | `afb9bf449` | 123 Tests, 1 Fehler (polnisches Wort zu breit), behoben |
| 51639385330 | Fotos | `9950225f3` | `afb9bf449` | Verbindung zum Mac verloren, keine Fotos |
| 51657104752 | Bau, Tests | `b1515ad60` | `229bd4bac` | grün, 123 Tests, 0 Fehler |
| 51657218952 | alle Fotos | `b1515ad60` | `229bd4bac` | grün, 122 Fotos, Abweichungen gebündelt behoben |
| **51679961108** | Bau, Tests | `9701b6344` | `a44c48ee7` | **grün, 123 Tests, 0 Fehler** (Auftrag 159753300888) |
| **51680093241** | alle Fotos | `9701b6344` | `a44c48ee7` | **grün, 122 Fotos**, alle angesehen |

Drei Durchgänge (je Tests und Fotos) von höchstens vier. Zwei eigene, noch wartende Läufe (51633857775, 51634335562) habe ich vor dem Start selbst abgebrochen. Fremde Läufe nicht angefasst.
Tests: vorher 104, jetzt 123 (19 neue in `RundeZehnTests`). Bestehende nur angepasst, wo die Vorgabe das Verhalten ändert: 8 statt 7 beschriftete Tage, „knapp“ ab 2 Tagen, Schreibweise der Nummern, „0,125“ unlesbar (U1), Stapel statt Paketreihe, Kopf und Band der Retouren, Lagezeile, Rückgängig-Texte.

## Abweichungen vom Entwurf
- **Schrift SF Pro statt Inter:** Ziffern etwas höher, darum rückt alles unter dem zweizeiligen Code um etwa 5 pt nach unten. Einige Umbrüche anders („Robe, taille 38“ einzeilig, Datenzeile auf der Bezahlseite, Kamera-Hinweis).
- **Langer Name:** Abstand 16 wie im Text, dadurch Bild 66 statt 72 breit. Das Entwurfsbild zeigt 12.
- **Bild auf „Abholen“:** Strichstärke 2 wie im Text, im Entwurfsbild 1,5.
- **Polnisch „Sprawdź“** statt „Do sprawdzenia“: sonst passt es nicht in die linke Spalte.
- **„Angaben ändern“:** „Speichern“ steht vor dem Hinweis, damit es über der Tastatur bleibt.
- **Bezahlseite auf Fotos:** „Beispielpreise, nur für Bildschirmfotos“ oben rechts, nicht in der Laden-Fassung.
- **Bestehende Retoure:** zeigt die Lagezeile unter dem Titel. „n Pakete offen“ trägt den Stapel.
- **Reihenfolge der Retouren:** eine ohne Frist kommt nach überfälligem Geld.
- **iOS-eigene Teile:** Schalter, Einsetzen-Knopf, Tastatur und Symbole sehen aus wie im System. Uhrzeiten mit führender Null („00:08“, im Entwurf „8:10“).
- **Zusätzlich:** Abholcode kopieren durch langes Drücken oder VoiceOver.

## Kleine Reste
- Polnischer Start mit drei Paketen (Foto 83): die „3“ steht allein in der zweiten Zeile („Dziś przesyłki: 3“).
- Kleines iPhone, Bezahlseite (Foto 142): Die Kündigungszeile steht knapp über dem Rand, ist aber vollständig.

## Nicht geprüft
- Echtes iPhone, VoiceOver angehört, „Bewegung reduzieren“, Tippen und Übergänge, Kamera, Einfügen, Kauf, Laden-Fassung (Release-Bau).
- Muttersprachler für die Sprachen außer Deutsch und Englisch.
- Ob drei Fremde „482913“ richtig vorlesen (Punkt 19 des Entwurfs).
- Einige Fotos können vor, andere nach Mitternacht (UTC) entstanden sein; auf allen angesehenen mit Datum steht der 25. Dezember.

## Offen beim Inhaber (wie zuvor)
7 Tage Test nur beim Jahresabo in App Store Connect; Name, Anschrift und E-Mail auf den Webseiten; Ja zum App-Symbol; P3 echte Etiketten; P5 automatische Abfrage.
