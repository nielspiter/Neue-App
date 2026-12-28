# Autolupe (Rondaro), Bau-Lauf 6 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `8c595814c8618fd600d3b285dd12e27d77b0dc36` (vorher `0a2b51484389021296e799bcb6445de883661169`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe6`, Commit `3cf0a99b03807d78670791b256e427c8b2e3927f`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52268690462**, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52268689831**, Ergebnis offen, Fotos nicht angesehen.
- 52219643220 und 52219642580 abgebrochen; der App-Bau war dort nur eingereiht, es gab keine Baufehler mitzunehmen. **Die Oberfläche aus Lauf 1 bis 6 ist noch nirgends übersetzt**, nur gelesen und auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** vollständiger Lauf mit 132 Tests, 0 Fehler (75 alte, 57 aus den Prüfläufen). Danach kam ein weiterer Test dazu (`testFaultWordEndsTheAllClear`), der einzeln lief: 0 Fehler. Tests mit Oberfläche oder Kern liefen dort nicht.
- **Laufzeit:** Der vollständige Lauf brauchte unter Linux knapp 4 Minuten Rechenzeit, davon der größte Teil für den großen Vergleich (`testKindNeverSoftensAndFaultNeverCalms`). Auf dem Mac läuft davon nur ein Ausschnitt. Meine Schätzung liegt unter zwei Minuten je Gruppe; gemessen ist das dort nicht.
- **Proxy:** 109 von 109 Tests auf einer Kopie, Typprüfung ohne Meldung. Kein echter KI-Aufruf.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung.
- **Gegenprobe:** 12 Änderungen einzeln zurückgebaut. 11 fielen sofort auf. Eine (Störungswort bei Gurt und Tür) fiel in den schnellen Tests nicht auf; dafür ist der Test oben ergänzt, er scheitert jetzt ohne die Änderung.

## Neue Regel
1. „Kein Mangel“ sagt nur der **Name**: feste Listen, der ganze Name muss passen. Nie in Rot, nie mit Störungswort (acht Sprachen).
2. Die Kennung der KI kann nur verschärfen. `refill`, `indicator`, `service`, `door` und `seat_belt` zählen gar nicht.
3. Unbekannter Name: Rot = Handbuch-Frage, sonst klären.
4. Lenkung, Getriebe, Hochvolt, Fahrwerk, Zahnriemen und Ähnliches: Rot = Stopp, Gelb = klären, ohne sichere Farbe Handbuch-Frage.

**Ausnahme von „nie in Rot“:** Gurt, Tür, Haube und Klappe bleiben auch in Rot ein Hinweis. Diese Leuchten sind immer rot, die Tabelle des Prüfers verlangt es so, und sonst kämen F1 und G1 zurück.

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| H1 | Regel 1 bis 3. „Płyn chłodniczy“ ist Kühlmittel. Schiebedach, „Portière ouverte“, „Portas abertas“ und Diebstahlwarnanlage ergänzt. | `testUnknownRedNeverCalms` (22 Namen mal alle Kennungen), `testKindNeverSoftensAndFaultNeverCalms`, `testFaultWordEndsTheAllClear` |
| H2 | Weiß ist eine eigene Farbe. Grün und Weiß entwarnen nur Namen der festen Liste. Die KI soll Störungstexte in jeder Farbe melden und vollständig abschreiben. | `testWhiteFaultTextIsNoIndicator`, Proxy-Test |
| H3 | Nur die kurze Aufforderung („Bremse treten“) ist eine Anzeige. Die Texte des Prüfers sind wieder Stopp, auch mit `indicator`. | `testBrakeTextsStayAStop` |
| H4 | Lenkungssperre, Lenkradschloss, Lenkhilfe und Lenksystem wie Lenkung, auch mit `immobilizer`. Ausnahme in der KI-Anweisung gestrichen. | `testSteeringGoesByColor` |
| H5 | Kraftstoffleck immer Stopp. Ölstand rot und Zahnriemen rot Stopp. Zahnriemen und Kraftstoffdruck ohne Farbe Frage. AdBlue, Schlüssel nicht erkannt und Schildkröte klären. | `testEveryCommonLamp` |
| H6 | „Buckle up“ gehört zum Gurt. | `testSeatBeltIsNoDefect` |
| H7 | „Tryb awaryjny“ ist unbekannt (rot: Frage), „Hamulec awaryjny“ Stopp. | `testUnknownRedNeverCalms`, `testBrakeTextsStayAStop` |
| Fassung 8 | KI-Anweisung und Proxy-Tests angepasst. | Proxy-Tests |

## Tabelle des Prüfers
Seine 88 Leuchten sind wörtlich im Test (269 Felder). **238 Felder gleich, 31 strenger, keines milder.** Jede Abweichung steht mit Grund im Test:

| Leuchte | Farbe | Soll | App | Grund |
|---|---|---|---|---|
| Kühlmittel nachfüllen | Gelb | klären | Stopp | Kühlmittel fehlt: Motorschaden möglich, wie der Kühlmittelstand |
| Bremskraftverteilung EBD | Gelb | klären | Stopp | Bremse im Namen stoppt immer |
| Bremskraftverteilung EBD | ohne Farbe | klären | Stopp | Bremse im Namen stoppt immer |
| Handbremse | Grün | Hinweis | Frage Handbremse | die Frage klärt es, Grün kann falsch gelesen sein |
| Elektrische Parkbremse gestört | Gelb | klären | Frage Handbremse | die Frage zur Bremse gilt in jeder Farbe |
| Getriebetemperatur | Gelb | klären | Stopp | Überhitzung, wie „Getriebe überhitzt“ ohne Farbe |
| Getriebetemperatur | ohne Farbe | Handbuch-Frage | Stopp | Überhitzung, wie „Getriebe überhitzt“ ohne Farbe |
| Getriebe überhitzt | Gelb | klären | Stopp | der Name sagt überhitzt, die Farbe kann falsch gelesen sein |
| Kupplung überhitzt | Gelb | klären | Stopp | der Name sagt überhitzt, die Farbe kann falsch gelesen sein |
| Kupplung überhitzt | ohne Farbe | Handbuch-Frage | Stopp | wie „Getriebe überhitzt“ ohne Farbe |
| Hochvoltbatterie | Gelb | klären | Stopp | Batterie im Namen stoppt immer |
| Hochvoltbatterie | ohne Farbe | Handbuch-Frage | Stopp | Batterie im Namen stoppt immer |
| ESP aus | Rot | klären | Handbuch-Frage | ESP leuchtet sonst nie rot: nachsehen |
| Anhängerkupplung nicht verriegelt | Grün | Hinweis | klären | steht nicht auf der Liste harmloser Anzeigen |
| Schlüsselbatterie | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Service | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Service | Gelb | Hinweis | klären | fälliger Service kostet beim Kauf Geld |
| Service | ohne Farbe | Hinweis | klären | fälliger Service kostet beim Kauf Geld |
| Ölwechsel | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Ölwechsel | Gelb | Hinweis | klären | fälliger Service kostet beim Kauf Geld |
| Ölwechsel | ohne Farbe | Hinweis | klären | fälliger Service kostet beim Kauf Geld |
| Tankreserve | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Scheibenwaschwasser | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Notbremsassistent | Rot | klären | Handbuch-Frage | Rot kann die Bremse meinen: nachsehen |
| Nebelschlussleuchte | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Außentemperatur Glätte | Rot | Hinweis | klären | Regel: in Rot nie „kein Mangel“ |
| Katalysator überhitzt | Gelb | klären | Stopp | der Name sagt überhitzt, die Farbe kann falsch gelesen sein |
| Katalysator überhitzt | ohne Farbe | Handbuch-Frage | Stopp | der Name sagt überhitzt, Brandgefahr |
| Differenzial Temperatur | Gelb | klären | Stopp | Überhitzung, wie „Getriebe überhitzt“ ohne Farbe |
| Differenzial Temperatur | ohne Farbe | Handbuch-Frage | Stopp | Überhitzung, wie „Getriebe überhitzt“ ohne Farbe |
| Batterietemperatur | Gelb | klären | Stopp | Batterie im Namen stoppt immer |

## Nutzen: Wie oft heißt es „klären“?
Mit der richtigen Kennung, über alle Felder der Tabelle:

| Farbe | Hinweis | klären | Handbuch-Frage | Frage Handbremse | Stopp |
|---|---|---|---|---|---|
| Rot | 5 | 19 | 17 | 1 | 40 |
| Gelb | 15 | **47** | 0 | 2 | 22 |
| Grün | 11 | 1 | 0 | 1 | 0 |
| ohne Farbe | 18 | 33 | 13 | 2 | 22 |
| **zusammen** | 49 | **100** | 30 | 6 | 84 |

- In Gelb enden also 47 von 86 Leuchten in „klären“. Das sind überwiegend echte Störungen (Motor, ABS, Airbag, Partikelfilter) sowie Service und Ölstand.
- Das Urteil „Erst klären“ (klären und beide Fragen) entsteht in 136 von 269 Feldern.
- **Alltägliches:** Tankreserve gelb, Tempomat grün und Fernlicht grün sind Hinweise ohne Folgen für das Urteil. Wo sie doch in „klären“ landen, passte der alte Satz („Bei laufendem Motor muss sie ausgehen“) nicht. Neu in acht Sprachen:
  - Tankreserve rot: „Fast leer. Nachfüllen, dann muss sie ausgehen.“
  - Tempomat, Spurhalteassistent, Start-Stopp, Auto Hold gelb: „Grün oder weiß heißt: Die Funktion ist nur an. Gelb oder rot kann eine Störung sein, dann klären lassen.“
  - AdBlue: Hinweis, dass der Motor eventuell nicht mehr startet. Schlüssel: Batterie tauschen oder Zweitschlüssel ausprobieren.
  - Test: `testEverydayLampsGetAFittingText`.
- **Noch unpassend:** Bei „ESP aus“ gelb steht weiter der allgemeine Satz, obwohl ESP oft nur per Taste abgeschaltet ist.

## Geänderte Tests
- `testEveryCommonLamp`: Sollwerte des Prüfers statt der Programmausgabe. Die 82 Namen aus Lauf 5 bleiben im Vergleich mit und ohne Kennung.
- `testTheMoreCarefulSideWins` ersetzt durch `testKindNeverSoftensAndFaultNeverCalms`. Der alte Test erlaubte, dass eine harmlose Kennung einen Stopp zur Frage macht.
- `testKindSettlesNamesTheListDoesNotKnow`: harmlose Kennung bei unbekanntem Namen entwarnt nicht mehr; „Bremse“ mit Kennung Belag oder Handbremse bleibt Stopp.
- `testColorRaisesButNeverLowersADanger`: Motorkontrollleuchte und Reifendruck rot sind ohne Kennung jetzt Handbuch-Frage statt Stopp. **Das ist milder als Lauf 5**, entspricht aber der Tabelle; sonst hätte die Kennung einen Stopp mildern müssen.
- `testSteeringGoesByColor`: Lenkung ohne Farbe ist Handbuch-Frage statt „beide Fälle erklärt“ (Tabelle).
- `testSeatBeltIsNoDefect`: unbekannter Name mit Kennung Gurt entwarnt nicht mehr. `testOpenBonnetIsNoDefect`: „Motorhaube offen, Öldruck“ ist Stopp statt Frage.
- `testEveryLampNameFromLevelToLastAnswer`: zehn harmlose Namen (Tankreserve, Tempomat, Fernlicht …) ändern das Urteil nicht mehr.
- `testColorComesFromTheAnswerAndSurvives`, `testUnknownRedLampAsksForTheManual`, `testOpenLampQuestionStandsOnTheDriveList`: „Radnabe“ statt „Getriebe“, weil Getriebe rot jetzt Stopp ist. `testKindsMatchTheRecipe` unverändert.

## Offen
- Ergebnis von Bau, Tests und Fotosatz.
- Die Listen harmloser Namen sind eigene Übersetzungen. Fehlt ein Name, heißt es einmal zu viel „klären“, nicht zu wenig.
- „Handbremse“ mit Kennung Öldruck, Kühlmittel oder Batterie führt zur Handbuch-Frage statt zur Handbremsen-Frage; ich werte beide als gleich streng.
- **Vor dem Hochladen Pflicht (R8):** Fassung 8 auf den Sammelzweig bringen, veröffentlichen, mit `ki-dienst-pruefen.yml` prüfen.
- Wie zuverlässig die KI Farbe, Name und Kennung liest, ist nicht gemessen; dafür braucht es echte Tacho-Fotos.
- Neue Texte in acht Sprachen nicht gegengelesen, Sicherheitshinweise fachlich nicht geprüft.
