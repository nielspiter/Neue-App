# Pfotencheck, Lauf 7 (28.12.2026)

**Stand:** c1ad0588ff4155f409d0d37dd61a5d79a88773e6, Zweig claude/pruefung-pfotencheck, [skip ci], kein Lauf gestartet.
**Geprüft:** 105 Regel- und Texttests unter Linux, 0 Fehler. Oberfläche und Kern nur auf Schreibfehler (`-parse`), nicht übersetzt. Kern-Tests und `testAnswersAreNeverReused` laufen erst auf dem Mac.

| Punkt | Änderung | Test |
|---|---|---|
| Funktionszweig | 69234c27b eingemischt, kein Konflikt. Zwei statt vier Fragen am Anfang, `PetReport.swift` berichtigt. Neue Texte fehlten in `tools/texte.py` und wären beim nächsten Erzeugen verschwunden: nachgetragen. Anrede in FR und PT berichtigt. Die vier Sicherheitsfragen bei jedem Check sind unberührt. | die Tests des Zweigs (Mac) |
| K1 | Fallen ist nur neben Fell, Kralle, Zahn, Feder, Kruste oder Zecke im selben Satzstück ruhig, 8 Sprachen. Durchsicht fand weitere Lücken: „verliert Haare und fällt um“, „valt op haar zij“, „perde pelo e cade“, „loses more every day, tick removed“ waren grün. | `testFallingOverIsNotShedding` |
| K2 | Salz lecken, Shampoo trinken, Farbe im Maul fragen in 8 Sprachen (41 Sätze) | `testSaltShampooAndPaintAsk` |
| Kern-Paket 1 | e192a9dbc, kein Konflikt | Kern-Tests (Mac) |
| Kern-Paket 2 | bda5146f5, Weg A, kein Konflikt. `reusesAnswers: false`, `textPrice`, Datum und Zahlen folgen den Texten | `testAnswersAreNeverReused` (Mac), `testDatesAndNumbersFollowTheTexts` |

**Notfall-Listen nach allem:** 13.087 Mischungen aus Anlass und Notfall-Notiz 0 grün, 207 Sturz-Sätze 0 grün. Harmlose: 82 von 104, 16 von 80, 24 von 40 grün, unverändert.
**Alt gegen neu (047d3c3c), 101.490 Fälle:** 204 strenger, 144 milder, alle neutral zu grün. Gegenüber Lauf 6 eine Notiz mehr: „fur comes out in clumps, is he just shedding?“.

**Entscheidungen**
- Der Satz „bis zu 14 Tage“ steht nicht auf der Datenschutzseite, er wäre hier falsch. Dort steht jetzt (DE, EN; mehr Sprachen hat die Seite nicht), dass jedes Foto neu ausgewertet wird und alte Antworten beim Löschen mitgehen.
- „leckt das Salz von den Pfoten“ fragt jetzt auch nach; im Winter kommt die Frage öfter.
- `check_strings.py` (41a6a9c07) und die Proxy-Sprachen waren schon da.
- Aufnahmezeit des Fotos (`capturedAt`) nicht genutzt: Die App fragt selbst, seit wann.

**Offen**
- Mac-Test der App und Kern-Tests mit diesem Stand, Wartezeit hell, dunkel und bei größter Schrift ansehen.
- Name, Anschrift, E-Mail auf der Datenschutzseite fehlen weiter (Inhaber).
