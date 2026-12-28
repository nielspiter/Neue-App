# Zutatenklar (Listinta), Bau-Lauf 2 · 28.12.2026

**Stand:** Zweig `claude/zutatenklar-leitbild`, Commit `4e0f08b2d8551b17f4f689adc398fdb829db9506` (vorher `a99991ae9`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-zutatenklar1`, Commit `6f3a9440f06d48473636b245ec24ad788ba7dae2`, App-Stand wie oben, macos-26-intel, nur Zutatenklar.
  - **Bau und Tests: Lauf 52193739183.** „Übersetzungen und Proxy“ grün, „App bauen“ wartet auf einen Mac.
  - **Voller Fotosatz: Lauf 52194825065**, angelaufen. Fotos noch nicht da und nicht angesehen.
  - Alte eigene Läufe 52190026069 und 52190354081 abgebrochen (kein Bau hatte begonnen). Der normale Abbruch wirkte nicht, deshalb Zwangsabbruch.
- **Linux (nur Logik, Tabelle, Texte, Modelle):** 227 Tests, 0 Fehler. **Die Oberfläche ist noch nirgends übersetzt**, nur auf Schreibfehler geprüft (Syntax). Tests mit SwiftUI/SwiftData liefen nicht.
- `scripts/check_strings.py`: Übersetzungen OK.
- **Gegenprobe am alten Stand `a99991ae9`:** Von `Lauf2Tests` liefen dort die 10 Testfunktionen, die sich damit übersetzen lassen; alle 10 scheitern. Für die Übersetzung mussten Zeilen mit neuen Funktionen (zurückgenommene Zutaten) heraus. Die übrigen 6 nutzen nur neue Funktionen, dort gibt es keine Gegenprobe.

## Je Punkt
| Nr. | Änderung | Test (`Tests/Lauf2Tests.swift`) |
|---|---|---|
| M1 | „Text berichtigen“ lässt den gelesenen Volltext stehen. Ein berichtigter Lesefehler erklärt nur die eigene alte Schreibweise. Jede Warnung hat einen eigenen Knopf „‚…‘ steht nicht als Zutat auf der Packung“. Danach steht „Von dir zurückgenommen: …“ am Ergebnis, auf Start, im Verlauf, in Einkaufsliste, geteiltem Text und Bildkarte; ein Tipp nimmt es zurück. Auch gestrichene Zeilen erscheinen dort. | `testCorrectingOneWordKeepsTheWarningAboutAnother` (Ablauf des Prüfers), `testEachWarningIsTakenBackOnItsOwn`, `testTakenBackIsShownWhereverTheVerdictIs`, `testDeletingALineIsVisible` |
| M2 | Neue Liste `tools/alltag.py`: alltägliche Namen in acht Sprachen. | `testEveryBasicIngredientFits`: 94 bis 106 Namen je Sprache, jeder einzeln, ohne Prozentgrenze |
| M3 | `Sources/LabelNotes.swift` erkennt Bio-Anbau, Fettdruck, Lagerung, Herkunft, Füllmenge. Ein unbekanntes oder vages Wort darin bleibt offen. | `testBioLabelsRaiseNoGapButGelatineDoes` (zehn Etiketten je Sprache, jeweils ohne und mit Gelatine), `testUnknownWordsInNotesStayOpen` |
| M4 | Pflanzliche Zusammensetzungen gehen vor, Essig aus Alkohol ist Essig. | `testPlantCompoundsAreNeverAnimal`, mit Gegenrichtung (Milchpulver, Branntwein) |
| K1 | Fünf freie Restfotos je Packung, danach zählt jedes; steht auf Kamera und Ergebnis. | `testRestPhotosAreLimited`, `testSixthRestPhotoCounts` (nur Mac) |
| K2 | Nusscremes, Erbsenrahm, „kidney“ und „gehakt“ bleiben offen. | `testNutCreamsStayOpen`, `testVagueWordsStayOpen` |
| K3 | Blut passt in keinem Profil, E1518 ist offen wie Glycerin. | `testBloodAndTriacetin` |
| K4 | Zutaten hinter „Lagerung“ und hinter Spuren-Hinweisen werden gesehen. | `testIngredientsAfterStorageAndTracesAreSeen` |
| K5 | Ohne Dienst-Adresse kommt statt der Kamera „Zurzeit nicht möglich“, nichts wird verschickt oder gezählt. Das Beispiel gibt es nur mit `-shotScan` (Bildschirmfotos). | `testNoSampleResultWithoutTheService` (Regel; die Seite selbst ohne Test und ohne Foto) |

**36 Alltagslisten des Prüfers: 2 offen statt 20.** Granola („Honeycomb“: Honigwabe oder Karamell) und Oat drink („Calcium phosphates“, E341: Gestein oder Knochen). Gemessen im Profil Vegan. Die Zutaten sind dabei als sauber gelesen angenommen; mit echter KI-Lesung ist es nicht geprüft.
Die Namenslisten des Prüfers: keine neue falsche Entwarnung bei Fleisch, Fisch, Milch, Ei, Insekten. Drei Namen bleiben zu bewerten: „Labaustauschstoff“ (passt überall), „aceto balsamico“ (halal passt), es „anís“ (Gewürz oder Likör, halal passt).

## Geänderte Tests
- `testMostPlantFoodsAreCleared` (12 % Spielraum) ersetzt durch `testAllOtherPlantFoodsAreCleared`: offen darf nur bleiben, was dort namentlich steht (23 Namen über alle Sprachen, mit Grund).
- „Blutplasma“ aus der Fleischgruppe in `RealIngredients.json` herausgenommen, weil die alte Erwartung („halal nicht entwarnt, vegetarisch nein“) durch die strengere in `testBloodAndTriacetin` ersetzt ist.

## Entscheidungen
- „Öl“ allein gilt als pflanzlich: Tierische Öle müssen das Tier nennen (VO (EU) 1169/2011 Anhang VII Teil A Nr. 8; 21 CFR 101.4(b)(14)). „Fett“ allein bleibt offen.
- Essig bleibt für koscher offen (Trauben). Klassennamen wie „Backtriebmittel“ in manchen Sprachen und pt „salsa“ bleiben offen.
- „Honeycomb“ und Calciumphosphat bleiben offen, obwohl die Listen des Prüfers als harmlos gelten.
- Aroma bleibt wie bisher mit Hinweis eingestuft. Die Nährwerttabelle wird weiter vom Abgleich ausgenommen.
- Harmlose gestrichene Zeilen (Salz) erscheinen nicht unter „zurückgenommen“.
- Der lange Ausdruck in `CheckResultContent.body` ist in zwei Teile zerlegt, ohne gewollte sichtbare Änderung.
- Kern, Proxy und gemeinsame Skripte unverändert.

## Vor dem Hochladen
- **Halal-Rezept im Proxy (`proxy/src/recipes/halal.ts`) vor oder mit der App veröffentlichen** (seit Lauf 1).
- Ohne Proxy-Adresse kann die App jetzt gar nicht prüfen, sie sagt es nur. Adresse vorher kontrollieren; `testflight.yml` bricht ohne sie nicht ab.

## Offen
- Ergebnis von Bau, Tests und Fotosatz. Auf Fotos nicht enthalten: Rücknahme-Zeile, einzelne Knöpfe, Hinweis nach fünf Restfotos, „Zurzeit nicht möglich“.
- Rechtsquellen und Einordnungen nicht live geprüft (EUR-Lex gesperrt); fachkundiges und religiöses Gegenlesen steht aus. Neue Texte in acht Sprachen hat niemand gegengelesen.
- Echte Lesung durch die KI nicht geprüft.
