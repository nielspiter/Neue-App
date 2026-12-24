# Boerse (Belego): Ergebnis Runde 7

- Zweig `claude/boerse-leitbild` · letzter App-Stand `b9c00453bf827890b9b97c12d5bc72fa14e19f5b`; der Commit danach (`399a17f3e`, Zweigspitze) enthält nur Bilder.
- **Bau und Tests:** Lauf 51527786845, grün, 106 Tests, 0 Fehler, Prüfstand `ceebd50b2` = `b9c00453b`. Der Prüfzweig weicht nur in `scripts/aktive_apps.txt` und in der Mac-Sorte ab (`macos-26-intel`, Ausweichweg). Die Kern-Tests liefen nicht, der Kern ist unverändert.
- **Fotos, 53 Stück, alle selbst angesehen, liegen in `docs/screenshots/Boerse-*`:**
  - 43 aus Lauf 51502953377, Stand `ce069ca94`.
  - 10 aus Lauf 51527933453 auf dem Endstand, weil sich danach nur Erfassen und Prüfen geändert haben: 4, 4b, 4c, 4d, 4e, 4b-dunkel, 9-en-pruefen, 9-pl-erfassen, 10-pruefen, 11-pruefen.
- **Statt einem Lauf waren es drei.**
  - Lauf 1 (CI 51476562531, 105 Tests, 1 rot): die Erwartung in einem neuen Test war falsch, nicht die App. Fotos dazu: 51476767130.
  - Lauf 2 (CI 51502789002, grün; Fotos 51502953377): Mängel aus den ersten Fotos behoben.
  - Lauf 3: halbe Zeilen im Beleg-Ausschnitt und das falsche Foto 4d behoben.
  - Dazwischen habe ich einen eigenen, gerade gestarteten Lauf (51502753303) wegen eines Nachtrags abgebrochen.

Pfade ab `Apps/Boerse/Sources/`, V = `Views/`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| B1 | umgesetzt | `Eingabe.swift`: eine Funktion für alle Zahlenfelder (Erfassen, Korrektur, Kurs, TER, TER-Frage, „Ich“). Es gelten die Zeichen der App-Sprache und der iPhone-Tastatur. Unlesbares sperrt beim Erfassen und Korrigieren „Speichern“, statt still 0 zu werden; in der Position gilt das für Kurs und TER. Kurs und TER ändern sich nur, wenn der Text geändert wurde. Schweizer Belegtext getrennt: `DokumentLeser.einheitlich`. Tests: `testEveryPrefilledNumberSurvivesTheRoundTrip` (8 Sprachen, de_CH, en_IE, de_AT, pt_PT, en_DE, fr_CH, je 4 Tastaturen), `testTypedNumbersFollowLanguageAndKeyboard`, `testUntouchedPriceIsNeverChanged`, `testCorrectionWithoutChangeKeepsEveryValue`, `testSwissSlipReadsThreeDecimals` | In „Ich“ bleibt bei unlesbarer Eingabe der alte Wert, ohne Hinweis. Nicht auf einem Gerät mit Region Schweiz getippt |
| B2 | umgesetzt | `Rechner.kest`: KESt aus Ausschüttungen, Verkäufen und eigenen Steuerbuchungen, minus Gutschriften. Der Leser erkennt „KESt-Gutschrift …“ beim Verkauf; von Hand gibt es den Schalter „Steuer wurde gutgeschrieben“. Das Blatt nennt Einbehaltenes und Gutgeschriebenes. Tests: `testAustrianTaxIncludesSalesAndCredits` (127,50 €; 86,25 € nach Gutschrift), `testTaxCreditOnASaleIsRead`; Foto 4e | Wortlaut echter österreichischer Gutschriften ist angenommen. Übersteigen die Gutschriften das Einbehaltene, zeigt die Zeile 0, das Blatt nennt beide Beträge |
| B3 | umgesetzt | „in deutscher Sprache (Deutschland, Österreich, Schweiz)“ in `STORE.md`, Erfassen und Hilfe. Gratis-Auslesung zählt erst mit Art und Stück oder Betrag (V`ErfassenView.swift:293`), sonst ein Satz dazu. Test `testForeignLanguageSlipIsNotAUsableScan`; Fotos 4, 9-pl-erfassen | Die Hilfe-Webseite gibt es nur auf Deutsch und Englisch. Untertitel und Stichwörter im Laden unverändert |
| B4 | umgesetzt | `allowance.note.de`, `testGermanNoteNamesWhatIsNotCounted` | Rechnung bleibt Schätzung |
| B5 | umgesetzt | `DepotEinstellung.berichtigeFreistellung`, `testWronglyStoredAllowanceIsRepairedOnce` | – |
| B6 | umgesetzt | V`PositionView.swift:247`, `testPartialSaleKeepsDepotConsistent`; Foto 3e-teilverkauf | – |
| B7 | umgesetzt | `STORE.md`, 8 Sprachen, Zeichenzahlen neu gezählt | – |
| B8 | umgesetzt | `docs/belego/`; „Alle Daten löschen“ nimmt auch Land, Auftrag, Gebühr, Sprache, Sperre und „Beträge ausblenden“ mit, danach beginnt die App bei der Begrüßung. Test `testDeletingEverythingIncludesSettings` | Der Zähler der Gratis-Auslesungen bleibt, das steht im Datenschutz |
| B9 | umgesetzt | Alle vier Punkte; `testSwissDemoHasNoWithholdingOnForeignIncome` | VoiceOver nicht gehört |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| D1 | umgesetzt | V`PruefBlatt.swift`, V`BelegAusschnitt.swift`: Ausschnitt 140 hoch, Marker auf der gewählten Zeile, nur ganze Zeilen, bleibt beim Rollen stehen. Unsicheres zuoberst, Speichern fest unten, 58 hoch. Kein Ausschnitt bei Handeingabe oder ohne erkannte Zeilen; gespeichert wird er nie. Tests `testCheckPageShowsFullAmountsAndPutsUncertainFieldsFirst`, `testCropKeepsTheChosenLineVisible`; Fotos 4b, 4c, 4d, 4e, dunkel, en, klein, größte Schrift | Titel 26 pt wie auf den anderen Seiten (statt 28). „Kurs prüfen“ steht unter der Beschriftung, rechts ist Platz für „Stimmt so“. Kleines iPhone: Ausschnitt 104 hoch. Der Beleg auf den Fotos ist gezeichnet, nicht fotografiert |
| D2 | umgesetzt | `MarkenZug`, `Belegband`; Fotos 1, 2, 2c, 3b, 3c, 6, 8, dunkel, 9-pl-erfassen | In 2-startplan ist das Band an der Zeile 22, ab der Kurve 14 breit, weil große Zahlen unverändert bleiben sollten |
| D3 | umgesetzt | Foto 3a, `testSinglePositionShowsItsCalculation` | Knopf zählt auch Handeingaben mit und verschwindet ab der dritten |
| D4 | umgesetzt | Fotos 1, 11, en | Größte Schrift: Antwort erst nach dem Rollen |
| D5 | umgesetzt | `Depotblatt.bestandsweg`, `Bandform`. Regel: Weg nur bei mindestens zwei sichtbaren Schritten, die genau den Bestand ergeben. Mit Verkauf ohne Betrag in der Summe, der Anschaffungswert bleibt dann in seiner Zeile. Gekürzte Liste oder fehlender Beleg: kein Weg. Tests `testHoldingPathOnlyWhenTheRowsAddUp`, `testPathRunsBesideTheRows`; Fotos 3e, teilverkauf, dunkel, fr, klein, größte Schrift | „85 Stück“ steht jetzt rechts, damit der Weg keinen Text kreuzt. Die Bewegung (0,6 s) ist nicht angesehen. Viele Käufe nur im Test, auf keinem Foto |

## Zusätzlich gefunden und behoben
- Leeres mehrzeiliges Namensfeld stand schief; gesperrte Taste war kaum lesbar; auf Englisch stand „€ 126.10“ statt „€126.10“.
- Auf dem kleinen iPhone schob das Startbild die Seite aus dem Rand (Foto 11-startplan).
- Zwei Fotos zeigten das Depot statt Position und Auswertung. Die App bleibt für Fotos jetzt leer, bis das Ziel offen ist.
- Die Zeilen in „Belege“ und in der Position tragen einen Pfeil.

## Tests
85 vorher, 106 jetzt, kein Name entfallen.
- `testGermanNumbersAndISINCheckDigit`: nichts gestrichen. „2.960“ = 2960 bleibt für deutschen Belegtext richtig, neu dazu „0.587“ = 0,587.
- `testThousandsAreAlwaysSeparated`: ruft jetzt `Eingabe.zahl` statt der entfernten Funktion in „Ich“, gleiche Werte.
- `testBandHasNoGap`: neue Maße des Bands aus D2, dazu die Prüfung der Zeilenhöhe.

## Nicht geprüft
Echtes iPhone, Kamera, echte Belege, Tippen in die Felder mit Tastatur, aufgeklappter Kalender, Löschen aller Daten samt Neustart bei der Begrüßung (nur die Einstellungen im Test), VoiceOver, Bewegungen, Kauf, Mitteilung. Die Texte in es, it, pt und nl stehen auf keinem Foto und wurden von keinem Muttersprachler gelesen. Gespeicherte Datenfelder sind unverändert; eine Steuergutschrift steht als negativer Betrag im vorhandenen Feld.
