# Schaltpult (Zapuno) – Ergebnis 5
- Zweig `claude/fernbedienung-leitbild`. Letzter Programmstand **7ba0fea4c**; danach nur Bildschirmfotos (`483131f03`).
- **Letzter Programmstand übersetzt und getestet:** CI-Lauf 51324408946 grün, 102 Tests, 0 Fehler (Prüfstand ea9b77326, App-Ordner gleich). Keine Korrekturrunde nötig.
- Fotos: Lauf 51324648096 grün, 61 Bilder, alle neu auf dem App-Zweig unter `docs/screenshots/Schaltpult-*.jpg`; 55 davon angesehen. Der erste Anlauf bekam keinen Mac und wurde neu angestellt.
- Kern nicht geändert. Zapuno hat keinen Gratis-Test, darum e5e4f9f78 weggelassen. Seiten mit „heute“ oder Resttagen gibt es nicht.

T = Test, F = Foto, Q = nur am Quelltext geprüft. Pfade unter `Apps/Schaltpult/Sources/`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| M1 „Aus“ wirkt immer wieder | umgesetzt | `TV/Store.swift` (`wake`, `restAfterOff`, `powerPause`); T `testAusWirktImmerWieder`, `testAusGiltNurKurz`, `testAndereTasteUndRueckkehrHebenAusAuf`, `testUmschaltendeMarkeGehtNichtVersehentlichWiederAn`; F 22 | an LG und Philips ausprobieren |
| M2 Wege bei der Suche | umgesetzt | Typenschild, Adresse, Beispiel von Anfang an als ruhige Zeilen, auch bei „Gefunden“; ein blauer Hauptknopf. Sechs Anschlüsse je Adresse gleichzeitig, Treffer sofort, spätere darunter. T `testErsterTrefferWartetNichtAufDasEnde`; F 05, 25, 56, 85, 85a | Dauer im echten WLAN nicht gemessen (gerechnet rund 7 s statt 29 s, plus Zeit für antwortende Geräte) |
| M3 320 pt | umgesetzt | 320×568 und 320×693 in `MasseTests` (Pult, Tafel, je normale und größte Schrift), Wörter in 8 Sprachen in `WortTests`; F 81–89 | als Ausschnitt fotografiert, kein echtes Gerät mit Anzeigezoom; Suche und Bezahlseite rollen dort |
| M4 Roku | umgesetzt | Ziffern und Lieblingssender ausgeblendet, an der Stelle der Ziffern „Info“; Absagen (404 usw.) gelten nicht mehr als gesendet. T `testRokuSendetNurEchteTasten`, `testLieblingssenderErstWennAllesAnkam`; F 46, 47 | Lieblingssender über `tvinput.dtv?ch=` nicht gebaut: erst am Gerät belegen |
| N1 „Verbindung prüfen“ | umgesetzt | Koppeln nur bei fehlender oder abgelehnter Kopplung, sonst „Keine Antwort in der Zeit“ und „Nochmal prüfen“. T `testConnectionCheckStopsAtFirstProblem`, `testPruefungFragtDenFernseher`; F 44 | – |
| N2 Einstell-Schritte | umgesetzt | Zeile „Am Fernseher einstellen“ aufklappbar; F 44 | – |
| N3 Google TV weg | umgesetzt | Zeitablauf beim Verbinden = nicht erreichbar; T `testKeinHandschlagHeisstNichtErreichbar` | am Gerät offen |
| N4 Hintergrund | umgesetzt | Wiederholen und Wartendes enden, keine Taste älter als 10 s wird gesendet, auch nicht beim zweiten Versuch. T `testNachDemHintergrundKommtNichtsNach`, `testAbgelaufeneTasteWirdNichtGesendet` | Ein einmal gedrücktes „Aus“ darf beim Sperren des iPhones noch zu Ende gesendet werden (Absicht); am Gerät offen |
| N5 Datenschutz-Sätze | umgesetzt | Datenblatt, Kamera-Hinweis, Kamera-Abfrage, `STORE.md` sagen überall dasselbe, 8 Sprachen; „unter Ich“. T `testDatenschutzWidersprichtSichNicht` | Die Datenschutzseite im Netz habe ich nicht geprüft |
| N6 Schnelles Schieben | umgesetzt | T `testSchnellesSchiebenVerliertKeinenSchritt` | Loslassen verwirft Offenes, wie verlangt |
| N7 VoiceOver | umgesetzt, nicht erlebt | Seitenwechsel und gescheiterter Text werden angesagt; Q | am Gerät |
| N8 Prüfen ohne Fernseher | umgesetzt | „Bitte zuerst einen Fernseher verbinden.“, Knopf „Fernseher hinzufügen“; T, F 45 | – |
| D1 Tafel klein, große Schrift | umgesetzt | nichts rollt; F 69b, 83a, 84 | – |
| D2 Ausschalter | umgesetzt | Kapsel mit rotem Zeichen; nach „Aus“ graues Pult und „Ein“; F 01, 06, 22, 62, 80 | siehe Abweichungen |
| D3 Leuchtpult dunkel | umgesetzt | F 90–93 | Tastatur, Begrüßung, Suche und Tafel ohne Verbindung im Dunkeln nicht neu fotografiert |
| D4 Antwort in der Farbe der Taste | umgesetzt | T `testAntwortHatDieFarbeDerTaste`; F 01, 35, 35a, 90 | Bewegung auf Fotos nicht zu sehen; Ziffern bleiben 2 s statt 1,2 s stehen, damit „1“ „2“ zu „12“ wird |
| D5 Tafel | umgesetzt | 28 pt über „Aus“ (kleines iPhone 16, bei 320×568 12), drei gestrichelte Kreise, „Große Tasten“ / „Groß“; F 02, 36, 37, 66, 72, 75 | – |
| D6 Feinschliff | umgesetzt | F 07, 13, 14, 28, 57, 69, 77 | – |

## Geänderte Tests
- `testNachAusWirdNichtNochmalGesendet` schrieb den Fehler M1 fest: ersetzt durch `testAusWirktImmerWieder` (Aus, Satz, Aus = zweimal gesendet).
- `testWoEinschaltenGehtWirdImmerGesendet` verlangte, dass zwei sofortige Drücke zweimal senden; das schaltet Samsung und andere wieder ein. Ersetzt: innerhalb von 3 s einmal, danach wieder.
- Roku-Ziffern: Der Test verlangte `Lit_3`, jetzt verlangt er, dass es keine Ziffern gibt. Übrige Änderungen sind neue Aufrufnamen.

## Eigene Entscheidungen und Abweichungen
- Während „Einschalten geht nur am Fernseher“ zu sehen ist, wird nichts gesendet; danach ist „Aus“ sofort wieder frei. Nach 10 s fragt Zapuno den Fernseher und zeigt, ob er antwortet.
- D2 verlangt immer ein kurzes Wort. „Ein / Aus“ bleibt, wo es kurz genug ist (de, en, nl, pl bei umschaltenden Marken), weil „Aus“ dort nicht die ganze Wahrheit wäre; fr, es, it, pt zeigen ein Wort, VoiceOver sagt beide.
- Bricht die Verbindung genau beim Senden von Ein/Aus ab, wiederholt Zapuno diese Taste bei Samsung und Google TV nicht von selbst.
- Ein einzelnes leeres Lieblingsfeld bleibt gesperrt unsichtbar; nur wenn alle drei leer sind, erscheinen die gestrichelten Kreise.

## Nicht geprüft
- Kein echter Fernseher, kein echtes iPhone, kein VoiceOver, kein Tastgefühl, kein echter Kauf, keine Bewegungen.
- Nicht neu fotografiert (Seiten unverändert oder nur in Farben der Tasten betroffen): 03, 04, 09–11, 26, 27, 29–32, 34, 38–41, 43, 54, 55, 58–60, 67, 68, 70, 71, 73, 76, 78, 79, 94–98. 34, 43, 68, 70, 71, 76, 78, 79 und 94 zeigen deshalb noch das vorige Aussehen.
- Neue Übersetzungen nicht von Muttersprachlern gelesen.
