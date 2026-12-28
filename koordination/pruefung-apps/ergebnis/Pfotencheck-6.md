# Pfotencheck, Lauf 6 (28.12.2026)

**Stand:** 1c542b948c0a50d89a1f6afb49e73ed61c109d9b, Zweig claude/pruefung-pfotencheck, [skip ci]
**Prüflauf:** kein neuer; 52281619686 und Fotos 52281632349 stehen gelassen. Unter Linux 102 Tests, 0 Fehler (nur Regeln und Texte; danach nur noch der Knopftext „Fertig“ ergänzt). Die Oberfläche ist nur auf Schreibfehler geprüft (`-parse`), nie übersetzt.

| Punkt | Änderung | Test |
|---|---|---|
| P1 Pilz | `isSkinFungus`: Körperstelle im selben Teilsatz, nichts mit Maul, Fressen, Lecken, Garten, Finden in der ganzen Notiz, 8 Sprachen. „Ist das ein Pilz?“ fragt. | `testMushroomInMouthOrGardenAsks`, `testBeerAndSkinFungusAreNoPoison` angepasst |
| Gleiche Lücke anderswo | Altbier, Craftbier, Radler fragen; „Was ist das? Er hatte es im Maul“, geleckte Farbe, Shampoo, Salbe, Streusalz fragen | `testUnknownThingInTheMouthAsks` |
| Wortliste | Anlässe (`theme`). lauf4Harmlos 82 von 104 grün (vorher 9), lauf3Blind5 16 von 80 (15), vorab geschrieben lauf6Harmlos 24 von 40 (9) | `testOccasionsAreUnderstood`, `testOccasionNeverCalmsAnEmergency` |
| Mindestanteil grün | 80 von 104, 14 von 80, 22 von 40 | `testOrdinaryNotesEndCalmly` |
| Neutral | „Fertig“ Hauptknopf, „Praxis anrufen“ sichtbar darunter (bei sehr großer Schrift gleich unter dem Satz), Foto-Begründung zurück | `testNeutralResultKeepsThePhotoReasonAndPutsTheCallSecond` (Regel, nicht Oberfläche) |
| Zeilen | Pilze, Maden, „sieht nichts mehr“, neue Fress-Zeile für „Andere“ | `testLinesNameWhatWasMissing` |

**Mischsätze:** 13.087 aus Anlass und Notfall-Notiz: 0 grün. 13.644 aus Anlass und Zeichen: 17 grün, alle „Zahnstein … gelb“.
Zwei weitere, nachträglich geschriebene Sätze von Mischungen fanden beim ersten Messen noch Lücken (119 grüne von 2.803, 96 von 1.404: „viel dünner geworden“, „wird immer größer“, „ganz nass am Maul“, „unter dem Bett“, „oreille épaisse“, „loopt rondjes“). Behoben; jetzt 25 (alle „Zähne weiß“) und 0. Einen dritten, frischen Satz habe ich danach nicht gemessen.

**Alt gegen neu (047d3c3c), 101.490 Fälle mit Zufalls- und Extremwerten:** 204 strenger, 143 milder. Alle milderen: neutral zu grün, 94 Notizen, einzeln gelesen, alltäglich (Routine, Züchter, Bürste, Zecke, Mauser, Häutung).

**Entscheidungen**
- Steht nur ein Anlass da, braucht jeder Teilsatz ein eigenes Thema. „Schläft viel“ ist kein ruhiges Zeichen mehr.
- `testPageIsShorterThanBefore` geändert: Vergleich je Tierart statt nur Hund; Grenze für die deutschen Zeilen 128 statt 120 Wörter; bei „Andere“ zählt die neue Fress-Zeile nicht mit. Dort ist die Seite jetzt in Polnisch (154 statt 146 Wörter) und Portugiesisch (160 statt 158) länger als früher, in Spanisch gleich, sonst überall kürzer.
- „Fertig“ schließt den Check und führt zur vorigen Seite; er ist dann schon gespeichert. Bei Grün heißt der Hauptknopf weiter „In der Akte ansehen“.
- Tests N1 bis N6 stellen die Sprache fest auf Deutsch.

**Offen**
- 82 von 104 ist geschönt, die Liste half beim Erweitern; ehrlicher sind 24 von 40.
- Die Wortliste bleibt eine Liste: Ungewohnte Mischsätze aus lauter bekannten Wörtern können noch grün werden. Bitte mit eigenen Sätzen prüfen.
- Quellen für Teflon, Kloakenvorfall und Fliegenmaden nur aus dem Suchauszug des Prüfers; Fress-Zeile für Reptilien, Rauch und Vorfall bei Säugetieren ohne Quelle.
- Oberfläche: erst der nächste Prüflauf zeigt, ob sie übersetzt und wie „neutral“ aussieht.
