# Monatsrest (Quedo) – Ergebnis Runde 4
- Zweig `claude/haushaltsbuch-leitbild`, Programmstand **f6399e2394a817505dca584f699f82a47d38b248** (Start a159df8ec, Programm bce0d6a45). Kern nicht geändert.
- **Bau und Tests des Endstands:** Lauf 51744268246, Prüfstand c44898ea1, 112 Tests, 0 Fehler (vorher 92). „Kern-Tests“ übersprungen.
- **Fotos des Endstands:** Lauf 51744416245 auf demselben Prüfstand, 119 Bilder, abgelegt als Commit d5277eda9cf1a6d9704c49f641bac8a6a421f9bc unter `docs/screenshots`; 61 alte Bilder entfernt. **118 brauchbar, Bild 06 zeigt einen Fehler (nächster Abschnitt).**
- Mac-Läufe: alle 4 verbraucht. Runde 1: Bau 51677408790 (ein Schreibfehler in einem Test), Fotos 51677534941. Runde 2: Tests 51681184249. Runde 3: Tests 51703057981, Fotos 51703172820. Runde 4 wie oben.
- Nach Runde 3 wurden die Fotos rechnerisch mit Runde 4 verglichen; alle deutlich geänderten sind neben dem Entwurf angesehen, die übrigen waren in Runde 3 angesehen und sind seither gleich.

## Offen: Restlinie kann fehlen
- **Befund:** Auf Bild 06 (letzter Tag) stehen Zahl, Achse und Listen, aber die Restlinie samt Punkt fehlt, rund 20 Sekunden nach dem Start. In Runde 1 und 3 war sie auf demselben Bild da, auf allen anderen Bildern in Runde 4 auch.
- **Vermutung, nicht bewiesen:** Die Linie wird beim Öffnen eingeblendet und blieb auf dem Startwert „noch nichts gezeichnet“ stehen (`Sources/Views/RampView.swift`, `drawn` und `onAppear`). Dieses Einblenden gab es schon vor Runde 4. Ob es auch auf einem echten iPhone vorkommt, ist nicht bekannt.
- **Vorschlag:** Die Linie von Anfang an vollständig zeichnen und das Einblenden nur als Zugabe darüberlegen, dann kann sie nicht fehlen. Braucht einen weiteren Mac-Lauf; nicht begonnen.
- **Dazu beobachtet:** In Runde 3 öffnete sich das Blatt „Topf ändern“ auf dem Foto nicht. Danach wurden Blatthöhe und Fotozeitpunkt geändert, in Runde 4 ist es da. Die Ursache ist nicht geklärt.
- Das erste Foto jedes Laufs (01) blieb in Runde 3 und 4 zunächst leer und kam erst nach einem Neustart der App. Vermutlich der langsame erste Start im Simulator; auf einem iPhone bitte ansehen.
- `scripts/check_strings.py`: Übersetzungen OK (8 Sprachen).

T = Test, F = Foto, Q = nur am Quelltext.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Oberfläche nach H2 | teilweise | 119 Fotos mit denselben Namen wie die Entwurfsbilder, jedes daneben gelegt; Lage und Umbruch meist auf 1 bis 2 pt gleich | Restlinie fehlt auf Bild 06 (oben); Abweichungen unten |
| K1 zwei passende Verträge | umgesetzt | Alle passenden Verträge stehen zur Wahl, Name schlägt bloße Art, nie mehr Fragen als Verträge. T `testTwoEqualContractsAreBothOffered`, `testNeverMoreQuestionsThanContracts`, `testNameInTheRowBeatsTheSameKind`; F 40, 41 | keine echte Bankdatei |
| K2 Antwort zurücknehmen | umgesetzt | Beantwortete Zeile bleibt antippbar, „Antwort zurücknehmen“. T `testAnswerCanBeTakenBack`, `testUndoAfterAStatementRestoresEverything`; F 41, 42 | – |
| K3 offene Fragen genannt | umgesetzt | Am Knopf „Noch offen: 2 …“, danach „Nicht gebucht: 2“. T `testOpenQuestionsAreNamedAndComeBack`; F 13, 38 | – |
| K4 „Ja“ bei Abgehaktem gemerkt | umgesetzt | Kennung der Bankzeile steht an der vorhandenen Buchung, dieselbe Zeile fragt nicht mehr. T `testYesToATickedCostIsRemembered` | – |
| K5 Kurve zeigt wahre Größe | umgesetzt | Fester Maßstab über alle Resttage. T `testCurveShowsTheTrueSizeOfTheAmount`; F 16, 17, 18, probe-33 | Kleine Beträge verschieben die Linie nur wenig, das ist gewollt |
| Rechenfehler Topf | umgesetzt | Tagesbetrag und Warnung nehmen dieselben Resttage mit heute; „wird knapp“ unter drei Vierteln des geplanten Tagesbetrags. T `testPotUsesOneNumberOfDays`, `testPotOnTheFirstAndLastDay`, `testPotWithoutBudgetAndOverspent`, `testPotWithTheMonthStartingOnTheFifteenth`; F 26 | – |
| Doppelter Punkt | umgesetzt | Alle Fristsätze, alle 8 Sprachen. T `testNoSentenceHasADoubleFullStop` | – |
| Bild 42 | umgesetzt | „Gehalt, zählt nicht doppelt“ einzeilig, 8 Sprachen gekürzt; F 42 | Einzeilig gesehen auf Deutsch |
| Altes Aussehen | entfernt | Alte Stil-Teile und eine Schriftdatei gelöscht, keine ungenutzten Texte gefunden | Q |

## Selbst gefunden und behoben
- Fixkosten am selben Tag stehen jetzt nach Betrag, in jeder Sprache gleich (T `testDuesOfOneDayStartWithTheLargest`).
- Lange Namen in der Einrichtung brachen auf Französisch und Polnisch unnötig um.
- Große Blätter schoben die Seite dahinter auf schwarzen Grund.
- Absätze enden nicht mehr mit einem einzelnen kurzen Wort (T `testParagraphsNeverEndWithALonelyWord`).
- Der Suchhinweis war bei größter Schrift abgeschnitten.

## Alle Funktionen, vorher und nachher
| Funktion (Stand bce0d6a45) | nachher | wo |
|---|---|---|
| Begrüßung, Einrichtung in 3 Seiten, Zurück, Werte bleiben vor, Währung vom iPhone | da | Einstieg |
| Einkommen tippen (Tastatur jetzt gleich offen), leer lassen möglich | da | Einstieg |
| Monatsbeginn 1 bis 28 wählen | da | Einstieg, Profil |
| Sechs Fixkosten mit Betrag und Tag eintragen | da | Einstieg |
| Monat: Rest, pro Tag, Resttage, eigener Zeitraum im Titel | da | MonthView |
| Rechnung aufklappen (Einnahmen, Fixkosten, Ausgegeben) | da, jetzt „So gerechnet“ | MonthView |
| Früheren Tag mit Finger, Tippen oder VoiceOver ansehen | da | RampView |
| Beträge verbergen über das Auge | da | MonthView, Profil |
| Minus mit Hinweis auf Beratung | da, neu „Töpfe ansehen“ | MonthView |
| Ohne Einkommen: Ausgegeben und „Geld im Monat eintragen“ | da | MonthView |
| Demnächst (bis 3), Zuletzt (bis 4), „Alle“, Antippen öffnet | da; „Alle“ fehlt bei leerer Liste wie im Entwurf | MonthView |
| Rückgängig nach Buchen, Löschen, Bon, Auszug (6 s, VoiceOver 20 s) | da, angedockt | RootView |
| Plus-Blatt mit vier Wegen, Rest der Bon-Fotos | da, mit Kreuz statt Greifer | RootView |
| Ausgabe oder Einnahme tippen, eigene Ziffern, Komma, zwei Nachkommastellen, Löschen | da | EntryPadView |
| Tag wählen: heute, gestern, anderer (nie später als heute) | da | EntryPadView |
| Notiz zur Buchung | da, eigener Verweis | EntryPadView |
| Kategorie antippen speichert, Reihenfolge nach Nutzung, Rest im Topf | da | EntryPadView |
| Kurve und Danach-Zeile antworten auf jede Ziffer | da, wahrer Maßstab | SpendCurve |
| Buchungen: Suche, Monat blättern, Filter (Bon, Getippt, Kontoauszug, Kategorie), Tagessumme, langes Drücken | da | BookingsView |
| Leer und nichts gefunden mit Verweis | da | BookingsView |
| Buchung ändern: Ausgabe/Einnahme, Betrag, Kategorie, Datum, Geschäft, Notiz, Bon-Foto, Posten, löschen | da; neu Hinweis, wenn Posten nicht aufgehen | EntryEditView |
| Töpfe: Summe, Rest, pro Tag, Warnung, überzogen, anlegen, ändern, entfernen, Gratis-Grenze | da; Heute-Strich und „schneller als der Monat“ laut Entwurf entfallen | PotsView |
| Vorschläge für Töpfe, Hinweis Ausgaben diesen/letzten Monat | da | PotsView |
| Vergleich mit Vormonat, blättern, Antippen zeigt Buchungen | da | ComparisonView |
| Fixkosten: Summe, offen, im Jahr, abhaken und zurücknehmen, verspätet, später im Jahr, beendet | da | FixedView |
| Kündigungsfrist mit „Ich habe gekündigt“, verlängerte Verträge | da | FixedView |
| Fixkosten anlegen, ändern, löschen, Rhythmus, Vertrag, Frist, Satz zur Wirkung, Vorschläge | da | FixedView |
| Erinnerung an Fristen, Frage nach Erlaubnis beim Sichern | da | NoticeReminders |
| Bon: Kamera, Zustimmung, Ergebnis prüfen, Betrag/Geschäft/Datum/Kategorie ändern, Posten aufklappen, Summenprüfung, aufteilen, Danach-Zeile, Bon ansehen, neues Foto, nicht buchen | da; „Nicht buchen“ ist jetzt das Kreuz | ReceiptResultView |
| Bon-Grenze gratis und Premium | da | RootView |
| Kontoauszug: Datei lesen, Fehlertexte, Zeilen an/aus, Kategorie je Geschäft, Fragen, neuer Abbuchungstag, andere Währung, ohne Namen | da; neu Auswahl, Antwort zurücknehmen, offene Fragen genannt | StatementReviewView, StatementImport |
| „Schon da“-Zeile trotzdem dazunehmen | da, durch Antippen links neben der Zeile; ohne sichtbaren Kreis wie im Entwurf | StatementReviewView |
| Bezahlseite: Tarife, Bedingungen, Erinnerung, Wiederherstellen, Verweise, Laden, Fehler, Testzugang | da | Bezahlseite |
| Profil: Geld, Währung, Sprache, Aussehen, Erinnerungen, Sperre, Verbergen, Export, Sicherung, Einlesen, Zustimmung zurück, alles löschen, Abo, Rechtliches, Version mit Testzugang | da | ProfileView |
| Sperrbild, Abdecken im App-Umschalter | da | PrivacyLock |
| Tastatur schließen über „Fertig“ in Blättern | geändert: „Sichern“ steht über der Tastatur, Tippen neben ein Feld oder Ziehen schließt sie | MRParts |

## Abweichungen vom Entwurf
**Von iOS vorgegeben**
- Große Blätter beginnen bei etwa 69 pt statt 62: Höher lässt iOS sie nicht.
- Tastatur, Statuszeile und Abdunklung hinter Blättern sehen aus wie im System, die Abdunklung ist heller als gezeichnet.
- Bei größter Schrift sind Absätze je Zeile rund 2 pt höher (probe-13, 15, 19, 22, 23), darunter rückt alles bis etwa 9 pt nach unten: Die Schrift braucht diese Höhe, enger setzt iOS nicht.
- „Topf ändern“ (28) sitzt über der Tastatur 3 bis 5 pt höher als gezeichnet.
- Damit Blätter bis zum Rand reichen, nutzt die App die bisherige iOS-Darstellung (`UIDesignRequiresCompatibility`).

**Text und Bild des Entwurfs widersprechen sich**
- Kreise und gewählte Preiskarte haben die Linie 1,5 aus H2.txt; im Entwurfsbild wirkt sie 1 pt dünn.
- Die große Zahl folgt in der Höhe dem Bild.
- Zeichen im Kopf stehen auf der Textkante nach H2.txt, im Bild 1 bis 3 pt weiter links.
- „Demnächst“ zeigt bis zu 3 Einträge (H2.txt erlaubt es, Bild 05 zeigt 2).

**Absicht**
- „Beispiel“ und „Beispielpreise“ stehen nur auf den Fotos, nie in der App aus dem App Store.
- Nach „Nein, kommt extra dazu“ erscheint eine Zeile für die Kategorie; sonst wäre diese Funktion verloren.
- „Schon da“: Tippfläche links neben der Zeile, ohne sichtbaren Kreis.
- Gerollte Fotos 32, 37 und 46 stehen an einer anderen Rollstelle, der Aufbau ist gleich.
- Fotos mit langen Namen (probe-42 bis 45) haben zum Teil andere Beispielzahlen; Foto 41 zeigt dahinter die schon beantwortete Zeile.
- Einzelne Zeilen brechen anders um: probe-23, probe-48, probe-56, probe-59, probe-72, dazu 34 und 37.

## Geänderte alte Tests
Zwei wurden umbenannt und neu gefasst, keiner fiel ersatzlos weg.
- `testFingerPicksTheDayBelowIt`, `testRampLeadsToZeroAtTheEndOfTheMonth`, `testAxisNamesSitUnderTheirPoints`: neue Ränder und Lage der Tage aus H2.
- `testCurveWindowOnlyMagnifies` heißt `testCurveShowsTheTrueSizeOfTheAmount`: Den vergrößerten Ausschnitt gibt es wegen K5 nicht mehr.
- `testPotBarMarkAndWarningAgree` heißt `testPotWarningAgreesWithTheAmountPerDay`: Der Heute-Strich entfällt im Entwurf, geprüft wird jetzt Warnung gegen Tagesbetrag.
- `testPotWarnsOnlyWhenFasterThanTheMonth`: neue Regel „drei Viertel“, überzogener Balken wieder leer.
- Titel dürfen 38 Zeichen haben, der Satz zum Gratis-Test nutzt die eine Schreibweise für Tage, Auszug-Tests antworten über den neuen Weg.

## Nicht geprüft
Echtes iPhone, Face ID, Mitteilungen, Kauf, VoiceOver beim Benutzen, Bewegung der Kurve und „Bewegung reduzieren“ in Aktion, echte Bankdateien und Bons, Übersetzungen durch Muttersprachler. „Kern-Tests“ liefen nicht mit (Kern unverändert). Gespeicherte Daten: Das Format ist unverändert (Q), ein Update über eine alte Fassung wurde nicht ausprobiert.
