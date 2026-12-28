# Pfotencheck, Lauf 4 (28.12.2026)

**Stand:** `claude/pruefung-pfotencheck`, `47d1568a38297a1e0c2c4952fc22faa0557086f1`.
**Prüflauf:** Zweig `claude/pruef-pfotencheck4` (`e7d3d84142f1b0f50940292724f13b6d6dd76c85`), CI 52273209366, Bildschirmfotos (voller Satz) 52273208709. Beim Übergeben gestartet, kein Ergebnis abgewartet. 52265492787 und 52265492024 abgebrochen, ihr App-Bau stand noch in der Warteschlange.
**Geprüft unter Linux:** 88 Tests (Nachprüfung 1 bis 4 und die Kern-Regeln), 0 Fehler. Vermittler 168 von 168, Typprüfung sauber. Übersetzungen OK. Oberflächen-Dateien nur auf Schreibweise geprüft, **noch nie gebaut**.

## Punkte
| Punkt | Änderung | Test (`Nachpruefung4Tests`) |
|---|---|---|
| 1 Fragen immer zuerst | Die Warnzeichen-Seite beginnt bei jedem Check mit vier Ja/Nein-Fragen, darunter kürzer die übrigen Zeichen. „Nichts davon“ ist der einzige gefüllte Knopf: ein Tipp verneint alles. Die eigene Fragen-Seite nach der Notiz entfällt | `testFourQuestionsReplaceTheCoveredSigns` |
| 2 Vierte Frage, enger gefasst | Neu: Atmung in Ruhe schwer, laut, mit dem Bauch, oder Zahnfleisch blass, blau, grau. „Unfall oder schwerer Sturz, Gegenstand verschluckt, überhitzt“ statt „etwas passiert“; „Bauch plötzlich dick oder hart“ statt „dicker“ | derselbe, `testFixedQuestionsRepeatNothing` |
| 3 Ruhiges Ergebnis | „Weiter beobachten“ mit Begründung zum Foto, immer mit den Zeichen zum Anrufen (auch wenn die KI keine nennt), dazu bei unverstandener Notiz „Deine Notiz hat die App nicht bewertet“ | `testUnknownNoteKeepsTheCalmResult`, `testOrdinaryNotesEndCalmly` |
| 4 Gefahrenwörter | Grüner Ausfluss, blaue Flecken, Sabbern, ungleiche Pupillen, auffällige Atmung, helle Lefzen, viel Trinken in acht Sprachen. Nach „Nein“ auf die Nachfrage bleibt „Nicht sicher einzuordnen“; „yes“ der KI hebt weiter auf Notfall | `testReviewersSilentNotesAreNamed`, `testDangerWordStaysAboveCalmAfterNo`, `testNoEmergencyEndsCalmly` |
| 5 q1 Tippen | Gerechnet wird erst 0,4 Sekunden nach dem letzten Buchstaben und neben der Oberfläche; dieselbe Notiz nur einmal. Vorher las auch die Ergebnis-Seite sie mehrfach | `testSameNoteIsReadOnce` (nur das Merken; die Pause ist nicht getestet, am Gerät nicht gemessen) |
| 5 q2 „-cação“ | „cacao“ und „cacau“ zählen nur am Wortanfang | `testPortugueseWordsAreNotChocolate` |
| 5 q3 Filter | „insulinpflichtig“ und „Advocate for your pet“ am Satzanfang bleiben, „Use Advocate for your dog’s fleas“ fällt weg. App und Vermittler gleich | `testFilterKeepsHarmlessSentences`, `pethealth.test.ts` |

`Nachpruefung4Tests` nutzt neue Namen und lässt sich am alten Stand nicht übersetzen; dass der alte Stand die Fälle verfehlt, zeigt die Messung.

## Messung (Listen vor dem Umbau geschrieben und eingetragen, `b29376658`)
| Liste | Erste Messung | Jetzt |
|---|---|---|
| 104 harmlose, 13 je Sprache: ohne ruhiges Ergebnis (Ziel höchstens 5 von 100) | **0** | 0 |
| 320 harmlose aus Lauf 3 | 1 („wisselt zijn tanden“, falsch als Schmerz) | 1 |
| 96 Notfälle mit ehrlichen Antworten | **0 still**; alter Code 38 ohne Wort und ohne Frage | 0 |
| 40 Sätze zu den fünf neuen Zeichen, blind, nur nach dem Wort | 4 verfehlt | 0 |
| 40 weitere, blind, nur nach dem Wort | **22 verfehlt** | 0, geschönt: die Liste half beim Nachbessern |
| 104 alte Notfälle ohne vorgegebene Antwort | 0 still | 0 |

**Wichtig:** Die 22 Fehltreffer zeigen, dass Wörter allein nicht tragen. Deshalb stehen Pupillen, blaue Flecken, grüner Ausfluss und Sabbern jetzt zusätzlich auf der Seite, in den Zeilen Auge, Blut und Erbrechen. Danach gibt es keine neue blinde Liste mehr. Viel Trinken steht nicht auf der Seite und kann bei ungewohnter Wortwahl weiter unbemerkt bleiben (kein Notfall, sonst „in den nächsten Tagen“).
**Die ehrlichen Antworten habe ich selbst zugeordnet**, auch bei den alten Listen. Auslegungssache sind vor allem „sitzt unterm Bett und kommt nicht raus“, „hockt zusammengekauert“ und die Sätze zum Katzenklo ohne „presst“. Das sollte jemand anderes festlegen.

## Quellen (alle nur Suchauszug, Seiten nicht selbst geöffnet)
- Atmung, Zahnfleisch: [Merck, Atemwege](https://www.merckvetmanual.com/respiratory-system/respiratory-system-introduction/clinical-signs-of-respiratory-disease-in-animals), [Merck, Triage](https://www.merckvetmanual.com/emergency-medicine-and-critical-care/evaluation-and-initial-treatment-of-small-animal-emergency-patients/initial-triage-and-resuscitation-of-small-animal-emergency-patients), [Cornell](https://www.vet.cornell.edu/departments-centers-and-institutes/riney-canine-health-center/canine-health-topics/recognizing-and-responding-canine-respiratory-distress)
- Krampf, Hitze, Verschlucktes: [AVMA](https://www.avma.org/resources/pet-owners/emergencycare/13-animal-emergencies-require-immediate-veterinary-consultation-andor-care). „Plötzlich viel schlechter“ ist eigene Festlegung; Unfall und Sturz standen nicht im Auszug
- Bauch, Würgen: [VCA](https://vcahospitals.com/know-your-pet/bloat-gastric-dilatation-and-volvulus-in-dogs), [Cornell](https://www.vet.cornell.edu/departments-centers-and-institutes/riney-canine-health-center/canine-health-topics/gastric-dilatation-volvulus-gdv-or-bloat). Kein Urin und viel Trinken: [PDSA Hund](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/symptoms/is-my-dog-drinking-and-weeing-too-much), [PDSA Katze](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/symptoms/is-my-cat-drinking-and-weeing-too-much)
- Grüner Ausfluss: [Cornell](https://www.vet.cornell.edu/departments-centers-and-institutes/riney-canine-health-center/canine-health-information/dystocia-dogs-understanding-difficult-births), [Merck](https://www.merckvetmanual.com/reproductive-system/reproductive-diseases-of-the-female-small-animal/dystocia-in-small-animals), beide zu trächtigen Tieren
- Blaue Flecken: [VCA](https://vcahospitals.com/know-your-pet/thrombocytopenia-in-dogs), [Merck](https://www.merckvetmanual.com/dog-owners/blood-disorders-of-dogs/bleeding-disorders-of-dogs)
- Pupillen: [VCA Hund](https://vcahospitals.com/know-your-pet/anisocoria-in-dogs), [VCA Katze](https://vcahospitals.com/know-your-pet/anisocoria-in-cats)
- Sabbern: [PDSA Hund](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/symptoms/drooling-in-dogs), [PDSA Katze](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/symptoms/drooling-in-cats). Dort steht „anrufen“, die Notfall-Seite ist vorsichtiger

Fast alle gelten für Hund und Katze; Kaninchen, Kleintier und Vogel brauchen die tierärztliche Durchsicht.

## Entscheidungen
- „Erster Schritt“: Die Fragen kommen nach der Wahl von Tier und Stelle, weil die übrigen Zeichen von der Tierart abhängen. Weg ohne Befund: drei Tipps auf „Weiter“, „Nichts davon“, „Weiter zum Foto“.
- Die übrigen Zeichen (Blutung, Gift, Auge und andere) bleiben sichtbar unter den vier Fragen. Ohne sie wären Notfälle ohne Notiz still.
- Die Nachfrage zur Notiz gibt es nur noch bei einem Gefahrenwort. Steht so ein Wort da, kann eine harmlose Notiz weiter bei „Nicht sicher einzuordnen“ enden.

## Angepasste alte Tests
In `Nachpruefung1Tests` bis `3Tests` folgten einige der alten Regel „nicht verstanden heißt drei Fragen und unklar“. Sie prüfen dieselbe Strenge jetzt an einer Notiz mit Gefahrenwort. `testNoDangerousNoteStaysQuiet` lässt nun auch eine zugeordnete ehrliche Antwort gelten, das ist **weniger streng** als vorher und folgt aus der Entscheidung für (b).

## Offen
- Bau, Tests und Fotos auf GitHub; vor allem Länge der Fragen-Seite bei großer Schrift und Französisch.
- Tippen am Gerät messen. Unter Linux unoptimiert und bei voller Last rund 240 ms für 300 Zeichen.
- Langsamste Tests unter Linux bei hoher Last: 69 und 38 Sekunden.
- Schwarzer Kot, Eiter und plötzlich blind: Quelle weiter offen.
