# Rasenrat, Runde 4: M1 bis M3, K1 bis K8 (28.12.2026)

**Stand:** Zweig `claude/rasenrat-leitbild`, `2c7bfa1958cb0951e4506adb9fa5be8dabfc6409`.
**Prüfzweig:** `claude/pruef-rasenrat4`, `41814515ffd7f3cbb4599d569c786e04869e90bc`. Prüflauf 52275661530, voller Fotosatz 52275659950. Beide laufen, Ergebnis nicht abgewartet.
**Alte Läufe:** 52265925243 und 52265924303 abgebrochen, der App-Bau stand noch in der Warteschlange.

## Geändert, mit Test (`Tests/Lauf4Tests.swift`, `SicherheitTests.swift`, `proxy/test/lawn.test.ts`)
| Punkt | Änderung | Test |
|---|---|---|
| M1 | „Menge eintragen“ ist offen und vorbelegt: eigene Packung, sonst 25 g mit 20 %. Ausgeschaltet schätzt die App 7 g und sagt das. Sperrt nur die Schätzung, steht da: „Düngungen ohne Menge: 3. Die App schätzt dafür je 7 g … Trag die Menge ein, dann rechnet sie neu.“ Ein Knopf öffnet das Nachtragen (Startseite, Schritt, Ergebnis, Rechner). Mit bekannten Mengen gilt die Grenze wie bisher. | `testUsualFeedingsWithoutAmountLeaveTheAutumnDose`, `testAnEstimateAsksInsteadOfBlocking`, `testAddedAmountReplacesTheEstimateOfAPhotoAnswer`, `testAmountStartsWithThePackOrAUsualDose` |
| M2 | Alle 44 durchgesehen: 7 giftig, 25 „kann giftig sein“ (darunter die sechs genannten), 12 „Die App weiß nicht, ob sie giftig ist. Vorsichtig sein.“ Tabelle unten. | `testPlantsWithKnownHarmAreNeverUnknown`, `testNoTextClaimsNothingIsKnown`, `testCommonLawnPlantsAreNotCalledPoisonous` |
| M3 | In keinem Befund erscheint noch ein freier Satz der KI, auch nicht in der Überschrift. Die Wortliste sucht nur noch nach Warnungen, sie lässt nichts mehr durch. | `testNoFreeSentenceReachesTheUser`: 61 alte und 20 gezielte Sätze an 17 Stellen, mit und ohne Pflanze |
| Nutzen (Fund 27) | Neu im Rezept: Kennung für den Ort. Überschrift „Am Zaun: Moos, kahle Stellen, dazu Weißklee“. Dazu ein Satz zu Problem und Jahreszeit (25 Sätze, Südhalbkugel beachtet) und einer aus dem Tagebuch („zuletzt nachgesät am …“). „Nicht im Foto zu sehen“ kommt aus den möglichen Ursachen. | `testHeadlineNamesPlaceAndProblems`, `testSeasonAndDiaryKeepTheAdviceVaried` |
| K1 | Name nur aus eigenen Listen, sonst botanisch, sonst „Unbekannte Pflanze“. | `testUnknownPlantsCarryOnlyNamesTheAppCanStandFor` |
| K2, K3, K4 | Quecke, Wolfsmilch, Ehrenpreis neu beschrieben, acht Sprachen. | nur gelesen; dass keine zwei Texte gleich sind, prüft `testEveryPlantHasItsOwnTextsInEveryLanguage` im Prüflauf |
| K5, K6 | Bei bekannter Pflanze zählt ihr eigener botanischer Name. „Efeu“ gilt nur am Wortanfang. | `testCommonLawnPlantsAreNotCalledPoisonous`, `testPlantsWithKnownHarmAreNeverUnknown` |
| K7 | Liste mit zwei Schritten: vor der Antwort keine Menge, der Ring führt zur Frage. | `testTwoStepListAsksForThePackBeforeTheAmount` |
| K8 | Eigener Rat immer zuerst, danach in der Reihenfolge der Arbeit. Was folgt, ist je Pflanze ausgewählt. „Höher mähen“ steht höchstens bei der Hälfte. | `testOwnAdviceIsAlwaysFirstAndAdviceStaysVaried` |

Neue Bilder: `schaetzung-start`, `-schritt`, `-g-schritt`, `-k-fr-schritt`, `eintrag-duenger`, `eintrag-g-duenger`. Für eine unbekannte Pflanze gibt es kein eigenes Bild.

## Was geprüft ist
- Auf Linux: 96 Tests der Rechen- und Textlogik in allen acht Sprachen ohne Fehler. 200.000 Zufallsfälle ohne Verstoß. Vermittler: Rasen und Antwortsprachen ohne Fehler. Textprüfung OK.
- Gegenprobe: neun Änderungen einzeln zurückgedreht, jedes Mal schlägt mindestens ein Test an. **Ausnahme:** K5 fällt nur auf, wenn der Test in einer anderen Sprache läuft (auf Französisch geprüft), auf Deutsch nicht.
- Dabei gefunden und behoben: Der neue Satz „weiß nicht, ob giftig“ galt in fünf Sprachen als Entwarnung.
- Laufzeit: langsamster Test 17 Sekunden reine Rechenzeit, auf der stark belegten Maschine 40 bis 120 Sekunden. Auf dem GitHub-Mac nicht gemessen; bei sehr langsamem Mac könnte er an die zwei Minuten kommen.
- **Nicht geprüft:** Die Ansichten übersetzt erst der Prüflauf. Ob die echte KI Ort und Kennungen sinnvoll wählt, ist nicht erprobt.

## Geänderte alte Tests
- `testLawnSentencesStay` verlangt jetzt feste Texte statt der Sätze der KI (M3).
- `testNatureFirstOrdering` heißt `testOwnAdviceComesFirstThenTheOrderOfWork` und prüft die neue Reihenfolge (K8).
- `testCommonLawnPlantsAreNotCalledPoisonous` verlangt nicht mehr „unbekannt“, sondern „nicht giftig gewarnt“ und zusätzlich für alle 44 den genauen Hinweis.
- Mengen 10 auf 7 g. `testSecondReportCountsWhenConfirmed` verlangt keine harte Sperre mehr (M1).

## Entscheidungen
- **7 g:** Landwirtschaftskammer Niedersachsen nennt 20 bis 25 g im Jahr in 3 bis 5 Gaben, also 4 bis 8 g je Gabe. Drei Gaben sind üblich (Rasengesellschaft, bei Öko-Test). 20 g durch 3 sind knapp 7 g. Wer in Wahrheit 10 g organisch gegeben hat, wird damit zu niedrig geschätzt; deshalb ist das Mengenfeld offen.
- Eine eingetragene Menge gilt jetzt genau, auch unter 5 g. Ein Haken ohne Eintrag zählt weiter mindestens 5 g.
- Solange eine Schätzung sperrt, zeigt die App keine Düngermenge, bleibt aber beim Schritt und fragt.
- Mindestens „kann giftig sein“ gilt für die ganze Gattung, auch für Arten, die die App nicht einzeln kennt.
- Zwei unbekannte Pflanzen in einem Foto werden zu einer Zeile mit der stärkeren Warnung.
- Der Satz im Fragebogen „Zuerst natürliche Wege …“ stimmte nach K8 nicht mehr und heißt nun „Wege ohne Gift: von Hand, mit dichterem Gras und besserer Pflege“.

## Offen
- Rezept `lawn` vor dem Hochladen veröffentlichen. Mit dem alten Dienst läuft die App weiter, dann ohne Ort.
- Im Monatskalender lässt sich Düngen weiter abhaken, ohne die Frage zur Packung zu beantworten. Die Menge steht dort aber nicht.
- Quellen selbst nachlesen: Alle stammen nur aus Suchauszügen, mehrere Seiten waren gesperrt.
- Pflanzentexte, neue Sätze zur Jahreszeit fachlich gegenlesen; FR, ES, IT, PT, NL, PL von Muttersprachlern. Die Sätze zur Jahreszeit sind aus allgemeinem Wissen, ohne Quelle.

## Giftigkeit je Pflanze
Nur Suchauszüge. Im Zweifel gilt der strengere Hinweis.

| Pflanze | Hinweis in der App | Quelle |
|---|---|---|
| Weißklee (*Trifolium repens*) | kann giftig sein | https://equine.ca.uky.edu/news-story/toxin-topic-alsike-clover-and-red-clover |
| Rotklee (*Trifolium pratense*) | kann giftig sein | https://www.canr.msu.edu/news/know_what_you_grow_clover_toxicity_and_horses |
| Hopfenklee (*Medicago lupulina*) | kann giftig sein | https://extensionpubs.unl.edu/publication/ec3037/pdf/view/ec3037-2018.pdf |
| Löwenzahn (*Taraxacum*) | die App weiß es nicht | https://ker.com/?p=6257 |
| Gänseblümchen (*Bellis*) | kann giftig sein | https://plants.ces.ncsu.edu/plants/bellis-perennis |
| Breitwegerich (*Plantago major*) | die App weiß es nicht | https://horsedvm.com/poisonous/plantain |
| Spitzwegerich (*Plantago lanceolata*) | die App weiß es nicht | https://thehorse.com/?p=21251 |
| Vogelmiere (*Stellaria media*) | kann giftig sein | https://cals.cornell.edu/weed-science/weed-profiles/common-chickweed |
| Hornkraut (*Cerastium*) | die App weiß es nicht | keine gefunden |
| Ehrenpreis (*Veronica*) | die App weiß es nicht | https://plantpono.org/wp-content/uploads/WRA_Report_Veronica-persica_2024-06-14.pdf |
| Braunelle (*Prunella*) | die App weiß es nicht | https://phytochem.nal.usda.gov/node/6247, kein Bericht über Vergiftungen |
| Kriechender Günsel (*Ajuga*) | kann giftig sein | https://plantaddicts.com/is-ajuga-poisonous/, Angaben widersprechen sich |
| Schafgarbe (*Achillea*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/yarrow |
| Gundermann (*Glechoma*) | giftig | https://www.nrcs.usda.gov/sites/default/files/2022-09/GroundIvy-CreepingCharlie.pdf |
| Hahnenfuß (*Ranunculus repens*) | giftig | https://extension.missouri.edu/publications/g4970 |
| Scharbockskraut (*Ficaria*) | giftig | https://mda.state.mn.us/lesser-celandine |
| Jakobskreuzkraut (*Jacobaea vulgaris*) | giftig | https://www.countryfile.com/wildlife/trees-plants/ragwort-guide |
| Schachtelhalm (*Equisetum*) | giftig | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/field-horsetail |
| Johanniskraut (*Hypericum*) | giftig | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/st-johns-wort |
| Fingerhirse (*Digitaria*) | kann giftig sein | https://fieldreport.caes.uga.edu/publications/C915/nitrate-toxicity-in-animals/ (kann Nitrat anreichern) |
| Einjährige Rispe (*Poa annua*) | die App weiß es nicht | keine gefunden |
| Quecke (*Elymus repens*) | kann giftig sein | https://extension.usu.edu/rangeplants/grasses-and-grasslikes/quackgrass (Mutterkorn) |
| Borstenhirse (*Setaria*) | kann giftig sein | https://extension.umn.edu/horse-pastures-and-facilities/plants-cause-mouth-blisters (Borsten verletzen das Maul) |
| Distel (*Cirsium*) | kann giftig sein | https://www.ndsu.edu/agriculture/extension/publications/nitrate-poisoning-livestock (Nitrat) |
| Kleiner Sauerampfer (*Rumex acetosella*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/dock |
| Ampfer (*Rumex obtusifolius*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/dock |
| Brennnessel (*Urtica*) | kann giftig sein | https://www.petpoisonhelpline.com/poison/stinging-nettle/ |
| Ackerwinde (*Convolvulus arvensis*) | kann giftig sein | https://pubmed.ncbi.nlm.nih.gov/7495531 |
| Hirtentäschel (*Capsella*) | kann giftig sein | https://edepot.wur.nl/576217 |
| Behaartes Schaumkraut (*Cardamine hirsuta*) | die App weiß es nicht | https://plants.ces.ncsu.edu/plants/cardamine-hirsuta, ohne Angabe zu Gift |
| Ferkelkraut (*Hypochaeris*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/catsear |
| Habichtskraut (*Hieracium pilosella*) | die App weiß es nicht | keine gefunden |
| Herbst-Löwenzahn (*Scorzoneroides autumnalis*) | kann giftig sein | https://www.lls.nsw.gov.au/help-and-advice/livestock-health-and-production/livestock-advice/plants-poisonous-to-livestock (Verwechslung mit Ferkelkraut) |
| Kriechendes Fingerkraut (*Potentilla reptans*) | die App weiß es nicht | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/cinquefoil (dort nicht als giftig geführt) |
| Sauerklee (*Oxalis corniculata*) | kann giftig sein | https://www.aspca.org/pet-care/aspca-poison-control/toxic-and-non-toxic-plants/shamrock-plant |
| Vogelknöterich (*Polygonum aviculare*) | kann giftig sein | https://rangeplants.tamu.edu/plant/knotweed/ |
| Hornklee (*Lotus corniculatus*) | kann giftig sein | https://www.nature.com/articles/1931109a0.pdf |
| Taubnessel (*Lamium*) | kann giftig sein | https://www.canr.msu.edu/weeds/extension/henbit |
| Mastkraut (*Sagina*) | die App weiß es nicht | https://inature.app/species/sagina-procumbens-l, zu wenig bekannt |
| Veilchen (*Viola*) | kann giftig sein | https://garden.rcplondon.ac.uk/Plant/Details/1348 (Samen und Wurzeln) |
| Wilde Möhre (*Daucus*) | kann giftig sein | https://equine.mgcafe.uky.edu/news-story/weed-month-wild-carrot, Verwechslung mit Schierling |
| Wolfsmilch (*Euphorbia*) | giftig | https://www.rhs.org.uk/plants/popular/euphorbia/growing-guide |
| Storchschnabel (*Geranium*) | die App weiß es nicht | keine gefunden |
| Giersch (*Aegopodium*) | kann giftig sein | https://www.gartenjournal.net/giersch-verwechslung (Verwechslung) |
