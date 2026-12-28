# Menüwahl: Bau 1 nach der Nachprüfung vom 27.12.2026

## Stand
- App-Zweig `claude/menuewahl-leitbild`, Ausgang `c52ab73cf`, Stand siehe „Prüflauf“. Kern und gemeinsame Skripte unverändert, Grundstil unverändert.
- Swift ist hier nur in Teilen gelaufen: die Prüflogik der App auf Linux (63 Tests, 0 Fehler). Ansichten sind auf Linux nur auf Schreibfehler geprüft; Bau und alle Tests macht GitHub.
- Proxy: 170 von 170 Tests liefen ohne Fehler, Typprüfung sauber.

## Vor dem Hochladen zu veröffentlichen
- Rezept **`menu`, Fassung 2** (`proxy/src/recipes/menu.ts`): Es muss auf den Sammelzweig `claude/project-thread-hebc7k` und veröffentlicht werden (K8). Von mir weder eingemischt noch veröffentlicht.
  Ohne Fassung 2 fehlen Legende, Kürzel, Beschreibung, die geprüfte Nachfrage und die Notiz. Die Wortliste am Gerät arbeitet auch ohne sie.

## Zahlen zur eigenen Allergieprüfung
Annahme jedes Mal: Der KI-Dienst meldet nichts und nennt das Gericht „passt gut“.

| Liste | vorher | nachher | Aussagekraft |
| --- | --- | --- | --- |
| Liste der Prüfung (105) | 0 erkannt | 105 | Liste war beim Bauen bekannt |
| Eigene Liste (80), vor den Regeln geschrieben (Commit `626079a78`) | nicht gemessen | 80 | vom selben Bauer, also nicht unabhängig |
| Gegenprobe (80), nach den Regeln geschrieben | nicht gemessen | **61 beim ersten Lauf**, nach Ergänzung 80 | die 61 sind die ehrlichste Zahl |
| Harmlose Gerichte (56, danach 60 weitere) | – | 0 Fehlalarme | auch die 60 weiteren schon beim ersten Lauf |

Bei unbekannten Gerichten fehlt also ungefähr jedes vierte versteckte Allergen. Deshalb bleibt die Nachfrage beim Personal überall stehen, und kein Treffer heißt nie „ohne“.

## Je Punkt
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 | Wortliste in acht Sprachen über Name, gedruckten Namen, Beschreibung und „oft drin“. Treffer: „Lieber nicht“ mit „Enthält üblicherweise …“ | AllergenTests (Listen, Fehlalarme, Verneinung, Warnung des Dienstes bleibt) |
| N2 | „Alle Gerichte“ kennt die Allergien: Warnung oben, „oft drin“ bei den Vorschlägen, Treffer unter „Passt nicht zu deinen Angaben“, auch im Verlauf mit den heutigen Allergien | testAllDishesMarksClash…, testSavedVisitUsesTodaysAllergies, testWarningNamesEveryAllergy |
| N3 | Kürzel nur über die Legende auf dem Foto, sonst „nicht erklärt, bitte fragen“. Fotos 2048 statt 1280 Punkte, Rezept liest fein | testCodesCountOnlyWithLegend, testCodesWithTwelveLegends, testPhotoIsLargeEnough… |
| N4 | Beispiel nur bei Bildschirmfotos, sonst Seite „Zurzeit nicht möglich“ | testSampleOnlyForScreenshots, testNoAddressMeansErrorAndNothingCounted |
| N5 | Notiz geht an die KI, Unverträglichkeiten darin zählen wie Allergien | Proxy-Test |
| N6 | Zustimmung nennt Ziel, Allergien, Ernährung, Abneigungen, Hunger, Notiz, bewertete Gerichte; alle werden einmal neu gefragt | testConsentNamesAllergies…, testEveryoneIsAskedOnceMore, DatenblattTests |
| N7 | Tierische Zutaten (Brühe, Gelatine, Schmalz, Fischsoße), Hinweis und Frage auf der Bestellkarte | testHiddenAnimalIngredients, testDietAsksAboutHiddenIngredients |
| N8 | Datenschutz-Datei: Gesundheit, Nutzerinhalte, Geräte-ID, Dateizeit C617.1; Antworten für den Store in `STORE.md` | testPrivacyFileNamesEverythingSent |
| K1 | KI meldet, welche Allergien ihr Satz nennt; fehlt eine, kommt ein fester Satz in der Sprache der Karte | testQuestionAddsWhatTheServiceForgot |
| K2 | Gezählt wird nach dem Aussortieren. Neu fotografieren ist einmal je Karte frei und ersetzt den Besuch | testNothingFitsCostsNothing, testRetakeOfTheSameMenuCountsOnce. Das Ersetzen des Besuchs hat keinen eigenen Test |
| K3 | „Wahl zurücknehmen“ und „Etwas anderes gegessen“ | testChoiceCanBeTakenBackAndReplaced |
| K4 | Je Gericht zählt nur die letzte Bewertung; der Text sagt, dass die Namen mitgehen | testLastTasteWins |
| K5 | Um Mitternacht wird neu gezeichnet | testTodayMovesOnAtMidnight |
| K6 | Alle Seiten der Karte bleiben gespeichert | testAllPagesAreKept |
| K7 | Feld „Andere Allergie“; Wortfamilien wie „Nüsse“ in „Walnusssoße“ | testTypedAllergyIsAskedAndSorted, testDislikeCategoriesFindCompoundWords |
| B1 | Alle Texte, Beispielkarte, Hilfe, Datenschutz und Store-Texte in acht Sprachen, Auswahl unter „Ich“ | testEveryLanguageIsComplete, testDemoMenuInEveryLanguage, testLanguageChoice, testBundleListsEightLanguages |

**Gegenprobe der Tests:** Die neuen Swift-Tests lassen sich mit dem alten Stand nicht übersetzen, weil es dort die neuen Teile nicht gibt. Stattdessen habe ich Wortliste, Zählung, Beispiel-Sperre,
Bewertung und Passung einzeln auf das alte Verhalten zurückgestellt: 43 Prüfstellen in 12 Tests schlugen fehl. Für N6, N8, K1, K5, K6 und die Sprachen gibt es diese Gegenprobe nicht. Am Proxy schlagen die 5 neuen Tests
mit dem alten Rezept fehl.

## Kosten je Auswertung
Bisher 0,28 Cent (gemessen 21.12.). Mit großem Foto, längerer Anweisung und längerer Antwort **geschätzt** 0,6 bis 0,8 Cent; nicht gemessen, die Preisseite war von hier nicht erreichbar.

## Entscheidungen
- Käse mit Lab (z. B. Parmesan) wird bei „vegetarisch“ nicht aussortiert, nur wenn tierisches Lab auf der Karte steht; der Hinweis nennt Lab.
- Pinienkerne zählen nicht als Nüsse. Sulfite schließen Gerichte ein, die üblicherweise mit Wein gekocht werden.
- Selbst eingetippte Allergien stehen unübersetzt auf der Bestellkarte, mit dem Hinweis „Nicht übersetzt, bitte selbst fragen“.
- „Etwas anderes gegessen“ zählt als Gericht, aber nicht zur Passung.
- War beim Neu-Fotografieren schon ein Gericht gewählt, bleibt der alte Besuch stehen, damit die Wahl nicht verloren geht.
- Ein alter Test (`testRestrictionsRemoveClashingDishesOnDevice`) brauchte ein anderes Beispielgericht: Ragù wird jetzt richtig als Fleisch erkannt. Dazu kam eine zusätzliche Prüfung.

## Offen
- Übersetzungen (App, Hilfe, Datenschutz, Store) sind von mir, nicht von Muttersprachlern gegengelesen; Name und Marke ungeprüft.
- Name, Anschrift und Support-Adresse fehlen weiter in Datenschutz und Hilfe (Inhaber).
- Keine Auswertung mit echter Karte und echter KI: Ob Fassung 2 Legenden zuverlässig liest, ist nicht gemessen.
- `scripts/check_strings.py` meldet einen Fehler wegen `Apps/Restitu/Resources` (nur `verfahren.json`, keine Übersetzungen). Er kommt nicht aus Menüwahl, der Prüfschritt „Übersetzungen und Proxy“ wird deshalb rot.

## Prüflauf
- App-Zweig: `08c351a89c1ac7560dfe44047cd81c61516c58f2`. Prüfzweig `claude/pruef-menuewahl1`: `a9a59124f555422874ec428f60d0590045329fe4` (nur dort: Intel-Mac, 150 Minuten, nur Menüwahl, Foto-Skript mit kleinem iPhone von `8303a05ef`).
- Bau und Tests: Lauf **52215050005**. „Übersetzungen und Proxy“ ist rot, beim Schritt „Übersetzungen prüfen“ (siehe „Offen“); die Proxy-Schritte liefen dort deshalb nicht. Der App-Bau wartet auf einen Mac.
- Voller Fotosatz: Lauf **52215066742**, wartet auf einen Mac. Hell, dunkel, größte Schrift, kleines iPhone, alle acht Sprachen, dazu leere Seiten, Zustimmung, „Zurzeit nicht möglich“, Besuch und Unterseiten von „Ich“.
- Beide Läufe sind bei der Übergabe nicht fertig: Ob die Ansichten übersetzen und wie die Seiten aussehen, ist noch nicht belegt.
- Der Prüf-Arbeitsbaum ist entfernt.
