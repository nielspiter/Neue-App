# Kartenwert (Valtago), Lauf 1: Bericht des Bauers

## Nachtrag 2 vom 28.12.2026: E1 bis E6, K17 bis K20, Fotoansichten (gültiger Stand)
- App-Zweig `claude/kartenwert-leitbild`: `88a37d3497dd8c8b8a071539dd67e4bdc4b901c2`
- Prüfzweig `claude/pruef-kartenwert3`: `656f20555f012f367c2045149053ff1ff3a81a20` (nur Rechnerwahl, Zeitgrenze, App-Liste)
- Bau und Tests: Lauf **52260690633**, bei Übergabe unterwegs. Voller Fotosatz, jetzt 32 Fotos: Lauf **52260704133**, bei Übergabe in der Warteschlange.
- Hier geprüft: `check_strings.py` „Übersetzungen OK“; alle Swift-Dateien auf Sprachfehler gelesen; Preis-Gedächtnis (auch alte Daten), Ordner-Logik und Aufteilung des Starts mit dem Original-Code unter Linux, 55 von 55 Vergleichen richtig.
- **Nicht geprüft:** Dieser Stand ist noch nicht mit Xcode gebaut, die App-Tests sind nicht gelaufen, kein neues Foto angesehen. Alle Maße in der Tabelle sind Vorgaben im Code, nicht am Bild nachgemessen. Dass die neuen Tests ohne die Änderung scheitern, ist nicht durch einen Gegenlauf gezeigt.

| Punkt | Änderung | Test |
|---|---|---|
| E1 Lesen | Foto scharf und ohne Schleier in der Mitte (232 breit), Text darunter, heller Fortschrittsbalken | `testReadingShowsTheCardClearly` |
| E2 Preisfrage | Im Fuß „Gilt dein Preis von 110 € noch?“, ein Hauptknopf „110 € behalten“, darunter Textknopf „Preis entfernen“; „Karte verkaufen“ kommt nach der Antwort zurück. Bei selbst gesetztem Zustand stehen die vier Noten unter „Mehr“, Überschrift „Vom Foto geschätzt“. Münzen ebenso | `testScoresLeaveTheTopForAnOwnCondition`, `testConditionSaysWhereItComesFrom` |
| E3 Zustand | Eigene Ecke oben fest, volle Breite, 152 hoch, Marke „Deine Karte“; Beispiele rollen darunter, sieben gleich große Bilder, näher und ohne Schriftzug (nur die letzte Stufe zeigt mehr, sonst fehlte der Knick) | `testExampleCornersShareOneCrop` |
| E4 Ergebnis | „Marktpreis ohne Zustand“, Quelle und „Verkaufte Karten ansehen“ je eine eigene Zeile, 15 groß (Quelle notfalls 13). „Laut Besitzer geprüft“ mit seinem „Ändern“ und „Recht sicher erkannt“ unter „Mehr“; Unsicheres bleibt oben. Kartenbild höchstens 212 breit | `testOnlyAnUncertainEditionIsUrgent`, `testConditionSaysWhereItComesFrom` |
| E5 Start | Genau eine Zeile unter der Summe, antippen zeigt alles Weitere. Dritte Zeile unter den Bildern entfällt. Bilder werden kleiner, bis beide Reihen über die Leiste passen; was nicht ganz passt, beginnt darunter | `testStartNeverCutsALine`, `testSumHasOneHonestLine`, `testCountIsAlwaysVisible`, `testWallFitsTheScreen` |
| E6 größte Schrift | Fuß deckend mit feiner Linie. Bezahlseite: unten nur der Knopf, eine Zeile, höchstens 28 groß; Abbuchungstag, Betrag und Verlängerung direkt beim gewählten Abo | keiner, nur am Foto 11 und 14 zu sehen |
| K17 | Verkaufsblatt sagt, dass der eigene Preis von vor der letzten Änderung stammt | `testListingSaysWhenTheOwnPriceIsOpen` |
| K18 | Andere Ausgabe: Marktpreis und Verlauf verfallen weiter; eigener Preis und Preis mit Note bleiben bis zur Antwort. Alte Daten bleiben lesbar | `testEveryEditionFactDropsTheMarketPriceAndAsksAboutOwnPrices`, `testChoosingAnotherPrintDropsTheMarketPriceAndAsksAboutOwnPrices`, `testAnotherCoinAsksAboutTheOldPrice`, `testOldPriceMemoryStaysReadable` |
| K19 | „Preise auffrischen“ auf dem Start sagt, wenn keine Verbindung da ist | keiner |
| K20 | „Mehrere Ausgaben“ nur, wenn die Datenbank wirklich mehrere nennt | `testSharedPriceIsNamedOnlyWhenItIsShared`, `testYugiohPriceOnlyForCardsWithOnePrint` |
| Datenschutz-Datei | Geräte-Kennung ergänzt | `testPrivacyFileNamesTheDeviceID` |
| Fotos | Unterseiten werden direkt gezeigt statt als Blatt über dem Start (16, 18, 30 und die übrigen). 17 heißt jetzt `17-ergebnis-abgelegt`, dann wartet das Fotoskript auf das Ergebnis. Neu: `32-lesen` für E1 | keiner, nur am Foto zu sehen |

Entscheidungen:
- E1: Der Lesemoment gehört dem gemeinsamen Kern, der bleibt unverändert. Genommen ist die ruhige Fassung des Kerns; sie hat einen Balken statt Punkte, der Hintergrund bleibt dunkel.
- E3: Der Hinweis zum eigenen Preis steht nicht mehr unter den Bildern, sondern nur noch bei „Angaben ändern“.
- E5: Fehlen Preise, sagt die eine Zeile „8 Stück, 2 ohne Preis“ statt „Marktpreis ohne Zustand“, weil die Summe sonst mehr verspricht. Offene Echtheit und alte Preise stehen erst nach dem Antippen.
- Ist die Echtheit offen, stehen die vier Noten unter „Mehr“, damit der Hinweis Platz hat.
- 229 € gegen 165 € (07, 13, 25): kein Widerspruch. 165 € sind die sechs Stücke mit Verlauf, 64 € die zwei ohne, zusammen 229 €; das steht dort. Nur ein Prüfer nennt es, darum nicht umgebaut.
- Vorhandene Tests geändert, weil sich die Regel geändert hat: drei zum Verfall eigener Preise (K18, umbenannt) und das Höchstmaß der ersten Reihe (E5, 176 statt 184).

Offen:
- K21: Die Datenschutz-Seite im Netz braucht den Inhaber.
- Vor dem Hochladen: Rezepte `cards` und `coins` veröffentlichen.

---

Ab hier der Nachtrag zu N5 und K12 bis K16. Läufe, Frage „Behalten oder entfernen?“ und der offene Punkt zu „Preise auffrischen“ sind durch Nachtrag 2 überholt.

## Nachtrag 28.12.2026: N5 und K12 bis K16
- App-Zweig `claude/kartenwert-leitbild`: `b4bdbc1703dc8458c8db9a57b5f6e2a2e5eb238b`
- Prüfzweig `claude/pruef-kartenwert2`: `2dc36a151a18d1285fdf2b40661063ba56a0aad2` (nur Rechnerwahl, Zeitgrenze, App-Liste)
- Bau und Tests: Lauf **52202359738**; „Übersetzungen und Proxy“ grün, App-Bau und App-Tests bei Übergabe in der Warteschlange
- Voller Fotosatz, jetzt 31 Fotos: Lauf **52202372489**, in der Warteschlange. Neu: `29-preisfrage`, `30-echtheit`, `31-geprueft`
- Alte Läufe 52200498238 und 52200587192 abgebrochen; der App-Bau hatte bei beiden noch nicht begonnen. Der normale Abbruch griff nicht, deshalb erzwungen.
- Hier geprüft: `check_strings.py` „Übersetzungen OK“; Ordner-Logik, Betrags-Filter und Preis-Gedächtnis mit dem Original-Code unter Linux, 49 von 49 Vergleichen richtig; alle Swift-Dateien auf Sprachfehler gelesen.
- **Nicht geprüft:** Die App ist noch nie mit Xcode gebaut worden, die App-Tests sind nicht gelaufen, kein Foto angesehen. Dass die neuen Tests ohne die Änderung scheitern, ist nicht durch einen Gegenlauf gezeigt.

| Punkt | Änderung | Test |
|---|---|---|
| N5 Preise | Nur Zustand geändert: Marktpreis mit Quelle und Datum bleibt. Eigener Preis und Preis mit Note bleiben stehen, unter dem Preis fragt die App „Behalten oder entfernen?“, auch nach einem Neustart noch. Zurück beim alten Zustand gilt der alte Stand, auch nach „Entfernen“. Münzen ebenso | `testChangingTheConditionKeepsThePricesUntilTheUserDecides`, `testNewOwnPriceAnswersTheQuestion`, `testAnotherCoinDropsTheOldPrice` |
| N5 Suche | „Keinen Marktpreis gefunden“ nur nach einer Antwort der Datenbank. Sonst „Gerade keine Verbindung“ und keine Tagessperre. Auch bei „Preis ohne Foto“ und „Marktpreise abrufen“. Eigene Sätze für „noch nicht abgerufen“ und „nur in Euro“ | `testWithoutConnectionNothingCountsAsSearched`, `testOnlyAnAnswerCountsAsASearch` |
| K12 | „Ich habe sie prüfen lassen“ mit Datum, änderbar und löschbar; danach in Karte, Münze und Inserat „Laut Besitzer geprüft am …“, nie „echt“. Gilt auch für „Gegradet“ | `testCheckedByTheOwnerEndsTheDoubt`, `testCheckedCoinHasNoDoubt` |
| K13 | Nennwert der erkannten Münze (gleiche Zahl, gleiche Währung) gilt nicht als Betrag, andere Beträge bleiben verborgen | `testFaceValueOfTheCoinIsNoPrice` |
| K14 | Alte Stücke mit „low“ ohne offene Frage gelten als „Von dir bestätigt“, Karten und Münzen | `testOldConfirmationsStayConfirmed` |
| K15 | Set-Größe bei Gleichstand: die größere | `testMisreadSetSizeDoesNotShrinkTheSet` |
| K16 | „&“ und „und“ in acht Sprachen gleich, nur zwischen zwei Wörtern | `testAndInTheSetNameMakesNoSecondBinder` |

Entscheidungen:
- Die Frage steht als Zeile mit zwei Knöpfen auf der Seite statt als Fenster: Sie geht nicht verloren, wenn man sie wegwischt.
- Der eigene Preis zählt bis zur Antwort weiter in der Summe.
- Ein neu eingetragener Preis beantwortet die Frage; der alte kommt dann beim Zurücktippen nicht wieder.
- Bei „Gegradet“ fragt die App nicht nach dem Preis mit Note, weil er dort nirgends zu sehen ist; er bleibt gespeichert.
- „Geprüft“ soll man laut Hinweis nur eintragen, wenn ein Fachmann nichts beanstandet hat. Die App prüft das nicht nach.
- Störung der Datenbank (Serverfehler) zählt wie keine Verbindung.
- Die beiden in Lauf 1 umgestellten Tests sind richtiggestellt: Der Preis bleibt, bis „Entfernen“ gewählt ist.

Offen:
- Nennwert in Worten („Die zwei Euro Münze“) bleibt weiter verborgen; nur Ziffern sind ausgenommen.
- Der Knopf „Preise auffrischen“ auf dem Start sagt ohne Verbindung nichts; die Preise bleiben dort als alt stehen.
- Für „Gerade keine Verbindung“ und die Frage bei Münzen gibt es kein eigenes Foto.

---

Ab hier der erste Teil vom 28.12.2026. K3 beim Zustand, der Punkt „geprüft“ unter „Offen“ und die Läufe sind durch den Nachtrag überholt.

## Stand
- App-Zweig `claude/kartenwert-leitbild`: `75ca262313a7bfbb5ba685ac40735fce7c142a3c` (vorher `83b34d117`)
- Prüfzweig `claude/pruef-kartenwert1`: `88721fc049e33be59d423b1c75465b1b5e39312c` (nur Rechnerwahl, Zeitgrenze und App-Liste geändert)
- Kern, Rezepte und gemeinsame Skripte unverändert. Neu im Proxy nur ein Test.

## Prüfläufe
- Bau und Tests (CI): Lauf 52200498238, gestartet 28.12.2026. „Übersetzungen und Proxy“ darin grün; Bau und App-Tests bei Übergabe offen (wartet auf den Vorrang von GainPlate)
- Voller Fotosatz: Lauf 52200587192, gestartet 28.12.2026, Ergebnis bei Übergabe offen. Fotos sind noch nicht eingesammelt und nicht angesehen.
- Hier geprüft: `check_strings.py` „Übersetzungen OK“; neue Rezepttests und Münz-Rezepttests grün (8 andere Proxy-Testdateien laufen hier nicht, weil das Paket `openai` nicht installiert ist);
  Ordner-Logik und Betrags-Filter mit dem Original-Code unter Linux übersetzt, 28 von 28 Vergleichen richtig; alle Swift-Dateien auf Schreibfehler der Sprache gelesen.
- **Nicht geprüft:** Die App als Ganzes ist hier nicht übersetzt worden, die Swift-Tests sind hier nicht gelaufen.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Beispiel-Ergebnis nur mit Bildschirmfoto-Schalter in Testfassungen, im Store-Bau nie. Sonst „Zurzeit nicht möglich. Es wurde nichts verschickt.“ Beispiel nicht ablegbar | `testWithoutServiceThereIsNoInventedCard`, `testMessageSaysThatNothingWasSent` |
| N2 | Nur „high“ gilt ohne Nachfrage, bei Karten und Münzen. Ohne Alternativen sagt die Seite, was zu vergleichen ist. Leise Zeile „Recht sicher / Mittel sicher / Unsicher erkannt“ oder „Von dir bestätigt“ in Ausgabe-Seite, Ergebnis und Karte | `testOnlyHighConfidenceSkipsTheQuestion`, `testConfirmingIsRemembered`, `testConfidenceIsAlwaysWritten` |
| N3 | Bei Verdacht kein Preisvorschlag, kein Verkaufsrat, kein Grading-Urteil. Hinweis in Verkaufsblatt, Inserat, Paket und Summe. Nie von selbst im Paket. Text nennt, wer prüfen kann | `testDoubtStopsThePriceSuggestion`, `testDoubtfulCardsNeverEnterTheBundleByThemselves`, `testAuthenticityNoteNamesWhoCanCheck` |
| N4 | C617.1 im Datenschutz-Manifest | `testPrivacyFileNamesTheFileDates` |
| K1 | Karten über der Set-Größe eigene Seiten ohne Lücken, „197 von 197 Karten und 1 Sonderkarte“ | `testSpecialCardsAreCountedApart` |
| K2 | Ein Ordner je Set: gleiches Spiel und Kürzel, verschiedene Sprachen, keine andere Set-Größe. Auch im Profil | `testOneBinderPerSetInEveryLanguage` |
| K3 | Spiel, Set, Nummer oder Zustand geändert: Markt-, eigener und Grading-Preis verfallen, Marktpreis darf sofort neu geholt werden. Münzen ebenso | `testGameSetOrNumberDropTheOldPrices`, `testChangingTheConditionDropsTheOldPrices`, `testAnotherCoinDropsTheOldPrice` |
| K4 | Betrags-Filter auch für Echtheit, Zustand, Mängel, Pflegetipps, erwartete Note und „nichts erkannt“; erkennt ausgeschriebene Beträge in 8 Sprachen | `testAmountsInWordsAreHiddenToo`, `testFlawsAndCareTipsCarryNoAmounts` |
| K5 | „Älter als zwei Wochen“ nur bei Karten mit Preis | `testOnlyExistingPricesCanBeOld` |
| K6 | Unter Summen: Zustand nicht berücksichtigt, wie viele Preise alt sind | derselbe |
| K7 | Satz zum Zustand beim Vorschlag, „je Stück“ bei mehreren | `testSuggestionSaysWhatItDoesNotKnow` |
| K8 | „kann sich lohnen“, Gebühren und Versand genannt; Grading nennt Verkaufsgebühren und offene Note | `testAdviceNamesFeesAndTheOpenGrade` |
| K9 | eBay je Land, Cardmarket je Sprache, Kleinanzeigen nur in Deutschland; `STORE.md` angepasst | `testShopsFollowTheCountry` |
| K10 | Rezepte verbieten Beträge schon; Test für `cards` ergänzt, prüft den Satz in beiden | `proxy/test/cards.test.ts` |
| K11 | `store/TEXTE.md`: zwei Überschriften versprachen einen Wert, in 8 Sprachen geändert. `privacy.html` offen | keiner (Papier) |
| Pflegetipps | ruhiger Abschnitt weiter unten in Ergebnis und Karte, höchstens drei | `testFlawsAndCareTipsCarryNoAmounts` |
| Fragen neu beantworten | Zeile in der Hilfe; „Einführung neu starten“ zeigt jetzt auch wieder die Begrüßung | `testQuestionsCanBeAnsweredAgain` |

## Entscheidungen
- **Zwei bestehende Tests bewusst umgestellt:** `testChangingOnlyTheConditionKeepsPrices` und eine Zeile in `testAnotherCoinDropsTheOldPrice` verlangten, dass der Preis bei anderem Zustand bleibt. Der Auftrag verlangt das Gegenteil. Der Verlauf der Marktpreise bleibt bei reiner Zustandsänderung stehen.
- Bestehende Sammlungen: neue Felder sind freiwillig, Kürzel und Sprache trägt die App einmal nach. Schon bestätigte Stücke bleiben bestätigt, auch wenn sie damals nur „mittel sicher“ waren.
- K2 ohne Kürzel: Karten bleiben getrennt, statt zu raten.
- Der K8-Grenzwert 20 gilt weiter in jeder Währung; geändert ist nur der Rat.

## Offen
- Ergebnisse beider Läufe, Fotos einsammeln und ansehen. Neue Zeilen stehen auf Start, Wert, Verkauf, Ergebnis und Karte; kleine iPhones und große Schrift besonders prüfen.
- Ein Verdacht lässt sich nicht als „geprüft“ abhaken; er bleibt an der Karte.
- Die eBay-Adressen der Länder habe ich nicht im Browser geöffnet.
- `docs/kartenwert/privacy.html`: Name, Anschrift, E-Mail (Inhaber).
- Wie gut echte Karten und Münzen erkannt werden, ist weiter nicht gemessen.

## Vor dem Hochladen
Beide Rezepte (`cards` und `coins`) aus diesem Zweig veröffentlichen, bevor die App hochgeladen wird. Auf dem Sammelzweig fehlt laut Nachprüfung der Satz, der Beträge im Text verbietet. Von hier wurde nichts veröffentlicht.
