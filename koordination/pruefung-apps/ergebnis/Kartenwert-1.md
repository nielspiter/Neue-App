# Kartenwert (Valtago), Lauf 1: Bericht des Bauers

## Nachtrag 28.12.2026: N5 und K12 bis K16 (gültiger Stand)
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
