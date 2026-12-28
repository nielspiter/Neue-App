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

---

# Nachbesserung (R1, R2, T1, k1–k7) · 28.12.2026

**Stand:** Zweig `claude/zutatenklar-leitbild`, Commit `ddd6a89cc3ad301b1f2bb0e93b796f7390378716` (vorher `4e0f08b2d`). Gilt statt der Angaben oben, wo sie abweichen.

## Prüflauf
- **Bau und Tests: Lauf 52197377614**, Prüfzweig `claude/pruef-zutatenklar2`, Commit `1f408f4ba`, angelaufen, Ergebnis offen.
- Lauf 52193739183 abgebrochen; der App-Bau hatte nicht begonnen. Wieder als Zwangsabbruch, weil der normale nicht wirkte.
- Fotolauf 52194825065 unberührt, wartet. Er zeigt den Stand vor dieser Nachbesserung.
- **Linux (nur Logik):** 241 Tests, 0 Fehler. Übersetzungen OK. Oberfläche weiter nur auf Schreibfehler geprüft.
- **Gegenprobe:** Alle 14 Testfunktionen in `NachbesserungTests` scheitern am Stand `4e0f08b2d`. T1 läuft nur auf dem Mac, ohne Gegenprobe.
- **Vergleich alt gegen neu** über 10.157 Zeilen (Namenslisten des Prüfers, Alltagsnamen, Testlisten, eigene Suchliste; mit Wiederholungen): genau sechs Namen ändern sich: anís, anice, peperoni, peperone, panela, Korn. Keiner wird milder, außer „anice“ (vorher überall offen, jetzt nur halal offen). Die 36 Alltagslisten: weiter 2 offen.

## Je Punkt
| Nr. | Änderung | Test (`Tests/NachbesserungTests.swift`) |
|---|---|---|
| R1 | „peperoni“ ist in allen Profilen und Sprachen offen und fragt „Gemüse oder Salami?“. Eindeutige Formen (peperoni rossi, Peperoni-Schoten, peperoni piccanti sott'aceto) passen nur, wenn die Liste deutsch oder italienisch ist oder keine Sprache angegeben ist. | `testPeperoniAlwaysAsks`, `testClearPeperoniFitOnlyInTheirLanguage` |
| R2 | „anís“ fragt für halal „Gewürz oder Likör?“, ohne Akzent auf spanischen und portugiesischen Listen. „semillas de anís“, „anís en grano“ passen. | `testAnisAsksForSpiceOrLiqueur` |
| Balsamico | Normal wie bisher mit Hinweis, streng offen und jetzt mit fertiger Frage. Die Frage gilt für den ganzen Eintrag Weinessig, auch für koscher. | `testBalsamicVinegarAsksWhenStrict` |
| T1 | Vergleich mit der Zahl im Text. | `testRestPhotosAreFreeAndSaySo` (nur Mac) |
| k1 | „Fett“, „Haut“, „Eiweiß“, „Emulgator“ allein in einem Abschnitt halten die Zeile offen, „Hack“ und „Filet“ auch neben anderem. Zusätzlich gefunden: „Fett“ nur im Volltext wurde nicht gemeldet, jetzt schon. | `testVagueWordIsNotSwallowed` |
| k2 | „M1lch“, „jam6n“ im Volltext werden gemeldet. Steht „Milch“ richtig in der Aufzählung, bleibt es still. | `testMisreadWordsWithDigitsAreReported` |
| k3 | Vermerk immer, wenn die gestrichene Zeile nicht „passt“ war, auch für ein Wort aus einer langen Klammer. Ein berichtigter Tippfehler behält Alkohol und Herkunft. | `testDeletedLineLeavesANoteWhenItDidNotFit`, `testWordDroppedFromALongBracketLeavesANote`, `testCorrectedTypoKeepsWhatThePackSays` |
| k4 | „Steht doch drauf“ bringt Alkohol und Herkunft zurück. Für Prüfungen, die vor dieser Fassung gespeichert wurden, fehlen diese Angaben weiter. | `testPuttingBackKeepsAlcoholAndSource` |
| k5 | „jamón vegetales“ ist Schinken. „salchichas vegetales“ ist offen (vegetarisch oder Komma vergessen). | `testVegetablesAreNotPlantBased` |
| k6 | Currypaste und Pilz-/Gemüsecremes offen. | `testCurryPasteAndCreamDishesStayOpen` |
| k7 | „Lab-Austauschstoff“ wie „Labaustauschstoff“. | `testRennetSubstituteWithHyphen` |

## Falsche Freunde in den Grundzutaten aus M2
Alle Namen aus `alltag.py` durchgelesen; dazu 1.025 Wörter für Fleisch, Fisch, Milch, Ei, Honig, Insekten und Alkohol in acht Sprachen gegen die Tabelle gerechnet (ohne Sprachangabe).
- **Gefunden und geöffnet:** „peperoni“; „peperone“ (nur auf italienischen Listen Gemüse, auf Englisch auch Salami); „panela“ (spanisch Rohrzucker, in Mexiko auch ein Käse).
- **Schon vorher da, mit behoben:** „anís“/„anis“; „Korn“ allein (Getreide oder Schnaps).
- **Andere Sprachen:** italienisch „anice“ fragt (Gewürz oder Likör), „semi di anice“ passt. „anis“ (fr), „anijs“, „anyż“, „aniseed“ und deutsch „Anis“ gelten als Gewürz.
- **Danach:** Von den 1.025 Wörtern gilt für vegan nichts Tierisches mehr als passend.
- Grundlage ist Sprachwissen, keine Prüfung an echten Packungen.

## Geänderte Tests
- `Everyday.json`: „peperoni“ heraus (vom Prüfer verlangt), „peperoni rossi“ bleibt.

## Entscheidungen
- „peperoni“ bleibt auch auf deutschen und italienischen Listen offen, wie beauftragt. Das trifft echte Gemüse-Peperoni; die Person kann es selbst klären.
- Meldet die KI bei „peperoni“ Schwein oder bei „anís“ Alkohol, bleibt es bei „passt nicht“.
- Die Tabelle hat jetzt 221 statt 219 Einträge; APP.md und Store-Entwurf sind angepasst.

## Offen
- Ergebnis von Bau und Tests; Fotos des alten Stands.
- Neue Gründe und Fragen in acht Sprachen hat niemand gegengelesen.

# Design-Runde und r1 bis r4 (28.12.2026)
Stand: `d3c7491dc8dc438cf64ab51ab32a1e491a0f6ca3` auf `claude/zutatenklar-leitbild`. **Auf Anweisung kein Prüflauf, keine Fotos.** Die Oberfläche ist mit diesen Änderungen noch nie übersetzt worden, nur auf Schreibfehler geprüft. Linux: 251 Tests der Rechen-Dateien ohne Fehler; Texte in 8 Sprachen vollständig.

## Gebaut
| Punkt | Was | Nachweis |
|---|---|---|
| r1 bis r4 | Anis auf anderssprachigen Listen, vage Fette, Mischungen in Klammern, Vermerk nach dem Bearbeiten einer Zeile | `ResteTests` (7); die Tests zu r1, r2 und r4 scheitern auf `ddd6a89cc` wie erwartet. 8.565 Namen alt gegen neu: keine Einstufung geändert |
| E1 | Ursache: Der Platz über der Menüleiste wurde erst nach dem ersten Bild gemeldet, der Strich zog bis 2 s auf. Jetzt beides im selben Durchgang, Grund unter dem Knopf deckend, nur ganze Zeilen. Das große Wort ist auch ohne Strich lesbar; bewegt wird nur die Strichbreite, 0,3 s, einmal je Start | `testPageAddsOnlyWhatIsMissingAboveTheBar`; Aussehen erst auf Fotos |
| E2 | „Nichts Fragliches“ im selben Strich in Grün, Haken auf Grün. Wortlaut und Aufbau unverändert | Kontrast mindestens 10,6:1 gerechnet |
| E5 | Gesperrter Knopf mit lesbarer Schrift (4,9:1 hell, 6,3:1 dunkel), sagt „Wähle mindestens eine“ / „Wähle eine Möglichkeit“, bleibt bei größter Schrift unten stehen; Erklärungen 15 pt; Nebentext überall etwas dunkler | `testLockedButtonSaysWhatIsMissing` |
| E6 | Ursache: Das Skript wartete nur auf ein ruhiges Bild; auf langsamen Macs war das schon die Startseite. Jetzt schreibt die App eine Kennung mit Sprache, das Skript nimmt erst dann auf und prüft danach noch einmal. Falsch: ein zweiter Versuch, dann kein Foto und roter Lauf | Nachgestellt mit einem künstlichen Simulator: richtig, spät, falsch, nie, erst beim zweiten Start; alle fünf wie erwartet. Am echten Simulator noch nicht |

Dazu: Geräte-Kennung in `PrivacyInfo.xcprivacy` und im Datenschutz-Blatt; Datum und Zahlen in der Sprache der Texte, Region bleibt (Fund 41).

**Gemeinsames Skript:** `scripts/screenshots.sh` geändert, wie beauftragt. Ohne `-shotExpect` in der Fotoliste bleibt der Ablauf für andere Apps gleich.

## Zurückgenommen (neuer Maßstab des Inhabers), nur als Idee
- **E3 Ergebnis „Fraglich“:** oben nur Strich, Produkt, eine Zeile „Spuren: … · nicht für Allergien geeignet“ und die Gründe. Hinweis zum Tippen und Spuren unter der Liste, Erklärung nach Antippen. Ein schwarzer Hauptknopf „Hersteller fragen“, Kamera als ruhiger runder Knopf daneben.
- **E4 Verlauf:** je Produkt Name einzeilig, Zustand, genau eine Zeile Zutaten („Gelatine woher? + 2 weitere“), nur Auffälliges gezählt. Bei unvollständigen Listen „…“ statt unscharfer Balken, kein Auslaufen über der Leiste.
- **Start:** kürzere Zeilen (Foto, Name, Zustand), „Alle ansehen“ neben dem Titel. „Nichts Fragliches“ in einer Zeile.
- Nicht begonnen: Änderungen an Bezahlseite, Zustimmung (Kern) und Lexikon aus den Berichten.

## Offen
- Bau, Tests und voller Fotosatz auf dem Mac, sobald freigegeben. Vier neue Tests laufen nur dort (Farben, Kennung, Datenschutz-Datei).
- Auf Start passen jetzt eventuell weniger als drei Zeilen über den Knopf; auf den Fotos ansehen.
- Schon vorher so, nicht geändert: „pflanzliche Öle und Fette“ und „almendras con piel“ gelten als offen (Fehlalarm).
- Neue Texte in acht Sprachen hat niemand gegengelesen.
