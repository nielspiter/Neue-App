# Wandklar (Murento), Lauf 2: P1 bis P7

## Stand
- App-Zweig `claude/wandklar-leitbild`: `0622c2d85fcbf6b150e45a3ce86ac0b9a195f549` (vorher `f8dd318ea`).
- Prüfzweig `claude/pruef-wandklar2`: `f08895a30ea23adf55361525c82061551f4b1838` (gleicher Stand, Intel-Mac, nur Wandklar).
- Kern, Vermittler und gemeinsame Skripte sind unverändert.

## Prüflauf
- GitHub, Bau und Tests: Lauf **52199419259**. Voller Fotosatz: Lauf **52199566832**. Bei der Übergabe ohne Ergebnis.
- Lauf 52193826574 ist abgebrochen (`cancelled`). Der normale Abbruch wirkte nicht, der erzwungene schon.
- Linux: 77 Tests ohne iPhone-Teile, 0 Fehler (vorher 62). Übersetzungen OK, Syntaxprüfung aller Swift-Dateien ohne Fehler.
- **Nicht belegt:** Die Oberfläche und die iPhone-Tests wurden noch nie übersetzt. Unter Linux ersetzt ein einfacher Nachbau die Datenbank des iPhones.

## Je Punkt
Neue Tests stehen in `Tests/VerlaufTests.swift`. „Gegenprobe“: Ich habe die Änderung im Linux-Nachbau zurückgenommen, und der genannte Test wurde rot.

| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| P1 | Die App führt ernste Gründe als Liste (`Rules.Reason`). Der Haken merkt sich Gründe und Foto. Ein neuer Grund, ein erneuter Wasserschaden, erneut „Jetzt handeln“ oder Wachstum bringt die volle Warnung samt „Heute tun“ zurück, schon im Befund vor dem Speichern | `testNewReasonAfterTheVisitBringsTheWarningBack` (400 → 450 und 3.800 → 6.500 cm², dazu gleicher Befund → Haken bleibt), `testVisitCoversOnlyKnownReasons`, `testOlderVisitsStayReadable` | rot |
| P2 | Der Hinweis jedes Fotos zählt zuerst ohne Antworten; Antworten können nur verschärfen. Er bleibt bei Rückfrage, Folgefoto, Kontrollfoto und geändertem „Ja“. Neu an der Stelle: „Ursache ist behoben“ mit Rückfrage; nur das hebt ihn auf | `testWaterHintSurvivesEveryLaterResult`, `testOnlyAnExplicitStatementEndsTheWaterHint` | rot |
| P1+P2 | Zufällige Verläufe mit festem Startwert, Erwartung von Hand notiert: 300 mit je bis zu 12 Schritten werden nie milder, 100 harmlose bleiben bei „selbst entfernen“ | `testRandomHistoriesNeverLoosen`, `testRandomHarmlessHistoriesStaySelfRemoval` | rot |
| P3 | „Wieder öffnen“ fragt „Ist die Stelle wieder da?“; beim Versehen bleibt alles. Wiederkehr nur, wenn vorher etwas zu sehen war | `testReopeningByMistakeKeepsEverything`, `testReturnNeedsAnEarlierSighting` | rot |
| P4 | Wiederkehr geht vor Wachstum (400 → 0 → 900); bei Rissen zählt weiter das Wachstum | `testReturnGoesBeforeGrowth` | rot |
| P5 | Verglichen wird mit dem Foto beim Haken | `testVisitIsComparedWithThePhotoOfThatDay` | rot |
| P6 | Das wartende erste Foto bekommt seinen Befund beim Speichern des Folgefotos | `testFollowUpAlsoRatesTheWaitingPhoto` | rot |
| P7 | „An einem anderen Tag“ öffnet den Kalender; Speichern geht erst nach der Wahl | `testOtherDayNeedsAChoice` (nur die Regel, nicht die Bedienung) | keine |
| Lücke a | Ein nicht ausgewertetes Foto liegt sofort als Datei auf dem iPhone und wird beim nächsten Start wieder angeboten; „Alle Daten löschen“ entfernt es | `testKeptPhotoSurvivesTheEndOfTheApp`; nur auf dem iPhone: `testKeptPhotoFindsItsSpotAgain`, `testDeletingAllDataRemovesTheKeptPhoto` | keine |
| Lücke b | Ein Folgefoto ohne Netz wird gemerkt und beim Speichern des ersten Befunds ohne Auswertung mit abgelegt (Datum „nicht bestätigt“) | `testFollowUpWithoutNetworkIsKept` | keine |

**Geänderter alter Test:** `testReturningSpotNeedsProfessionals` nutzt jetzt 400 → 0 → 500 statt 0 → 500. Die alte Reihe verlangte genau das, was P3 als Mangel nennt.

**Berichtigung zu Bericht 1:** „Eine Rückfrage macht den Befund nie milder“ stimmte nicht (P2).

## Entscheidungen
- Auch ein versehentliches „Ja“ bei „nach Regen“ oder „unten an der Wand“ bleibt nach dem Speichern bestehen, bis jemand „Ursache ist behoben“ angibt. Das ist streng, folgt aber der Vorgabe.
- „Ursache ist behoben“ leert die vier Antworten zu Wasser. Andere Gründe (tief, groß, Rat der KI) bleiben.
- Schätzt das Foto 35 % Wasser und jemand verneint Wäsche und nasse Fenster, wird daraus ein Wasser-Hinweis. Das galt schon vorher; der Zufallstest prüft diesen Grenzfall nur in die strenge Richtung.
- Kommen im Profil empfindliche Menschen dazu, gilt der Haken nicht mehr.
- Haken aus älteren Fassungen bleiben lesbar; das neueste Foto zählt dort vorsichtshalber als neu. Die Warnung kann deshalb einmal zu viel erscheinen.
- War die Fläche auf dem ersten Foto 0, sagt die App beim zweiten nichts über Wachstum oder Wiederkehr.
- Löscht jemand ein Foto, zählt auch dessen Grund nicht mehr (wie bisher).

## Vor dem Hochladen
- N11: KI-Anweisung `mold.ts` dieses Zweigs veröffentlichen; der Sammelzweig hat die alte Fassung.
- Prüfen, dass der Bau die Dienst-Adresse trägt.

## Offen
- Ergebnis beider Läufe. Danach am Bild ansehen: Kalender bei „An einem anderen Tag“, Knopf „Ursache ist behoben“, Rückfrage beim Wieder öffnen. Ob der Fotosatz diese drei zeigt, habe ich nicht geprüft.
- Endet die App, während ein Befund noch ungespeichert offen ist, gehen dieser Befund und ein dazu gemerktes Folgefoto verloren.
- Die Texte in sieben Fremdsprachen hat niemand mit dieser Muttersprache gelesen.

# Nachtrag Lauf 3: W1 bis W5

## Stand
- App-Zweig `claude/wandklar-leitbild`: `824bd7b508b2184d3f2e89eb86eb0367f8e3f88e` (vorher `0622c2d85`).
- Prüfzweig `claude/pruef-wandklar3`: `9bc95c2301e45ae72a12fab4678b6a4b0857fcb7` (gleicher Stand, Intel-Mac, nur Wandklar).

## Prüflauf
- Prüflauf auf GitHub: **52201304168**. Voller Fotosatz: **52201622694**. Bei der Übergabe ohne Ergebnis.
- 52199419259 und 52199566832 sind abgebrochen. In beiden wartete der App-Bau noch auf einen Rechner.
- Linux: 83 Tests ohne iPhone-Teile, 0 Fehler (vorher 77). Übersetzungen OK, Syntaxprüfung ohne Fehler.
- **Nicht belegt:** Oberfläche und iPhone-Tests wurden weiterhin nie übersetzt.

## Je Punkt
Alle Tests stehen in `Tests/VerlaufTests.swift`. Jede Gegenprobe (Änderung zurückgenommen) wurde rot.

| Nr. | Änderung | Test |
|---|---|---|
| W1 | Wer eine gespeicherte Antwort ändert, die auf Wasser gedeutet hat, wird sofort gefragt: „Meine Antwort war falsch“ oder „Ursache ist behoben“. Berichtigen beendet nur den Hinweis aus dieser Antwort und setzt kein Datum; Hinweise aus Fotos und anderen Antworten bleiben. An der Stelle führt „Meine Antwort war falsch“ zu den Fragen | `testAWrongAnswerCanBeCorrected` (60/8/7 → „selbst entfernen“, 45/25/20 → Fachleute bleiben), `testCorrectingOneAnswerKeepsTheOthers` |
| W2 | Für den Haken zählt auch das erste Bild einer Prüfung mit Folgefoto | `testVisitSeesTheFirstPhotoOfACheck` |
| W3 | „Angabe zurücknehmen“ steht unter „Ursache behoben, von dir angegeben am …“. Hinweise aus Fotos und Antworten gelten wieder, neuere Antworten bleiben | `testFixedStatementCanBeTakenBack` |
| W4 | Nach „behoben“ fehlt der Satz zu Hahn und Strom, bis ein neues Foto wieder einen Wasserschaden zeigt. Fachleute stehen weiter an | `testNoTapAdviceAfterTheCauseIsFixed` |
| W5 | Verglichen wird mit dem ersten Foto, auf dem etwas zu sehen war (0, 300, 500, 900 → „größer“) | `testAZeroAtTheStartDoesNotHideGrowth` |

**Zufallsverläufe:** `testRandomHistoriesNeverLoosen` enthält jetzt Berichtigen und Zurücknehmen und prüft bei jedem Schritt, dass ein Wasser-Hinweis auch neben anderen Gründen nicht verschwindet. `testRandomHarmlessHistoriesStaySelfRemoval` enthält ein versehentliches „Ja“ mit Berichtigung.

## Entscheidungen
- Berichtigt wird je Antwort. Wer zwei falsche „Ja“ gegeben hat, berichtigt beide.
- Gespeichert wird beides erst mit „Sichern“ im Ursachen-Check; „Abbrechen“ verwirft die Wahl.
- Im Grenzfall (35 % Wasser im Foto) kann auch ein „Nein“ den Hinweis auslösen. Dann fragt die App auch beim Ändern dieser Antwort.
- „Angabe zurücknehmen“ fragt nicht nach, weil es nur strenger macht. Bei mehreren Angaben gilt es für die neueste.
- Ein Haken „Fachleute“ aus der Zeit einer falschen Antwort deckt kein späteres echtes Wasserzeichen.

## Fotosatz
Acht neue Bilder: Frage beim Ändern einer Antwort (auch größte Schrift), Wasser-Hinweis an der Stelle, Rückfrage „behoben“, Zurücknehmen, Wieder öffnen, Kalender (auch größte Schrift). Bei drei Bildern ist die Rollhöhe geschätzt; der Knopf könnte außerhalb des Ausschnitts liegen.

Damit überholt: im ersten Teil die Entscheidung zum versehentlichen „Ja“ und der offene Punkt, ob der Fotosatz die neuen Stellen zeigt.

# Nachtrag Lauf 4: Testübersetzung und X1 bis X3

## Stand
- App-Zweig `claude/wandklar-leitbild`: `9f728a4f5198257b2cada9341eee8818af596b75` (vorher `824bd7b50`).
- Prüfzweig `claude/pruef-wandklar4`: `a247bc86915cb9226d5c255fc2b0f300f603018d` (gleicher Stand, Intel-Mac, nur Wandklar).
- Prüflauf: **52266865498**, bei der Übergabe ohne Ergebnis. Fotos: **52267068130** (nur drei Bilder), ebenfalls ohne Ergebnis.
- Linux: 86 Tests ohne iPhone-Teile, 0 Fehler (vorher 83). Übersetzungen OK, Syntaxprüfung ohne Fehler.

## Übersetzungsfehler in den Tests
- `DataSheetTests.swift:50`: `aiService` ist im Kern nicht optional. Zustimmung wird jetzt direkt gegeben, dasselbe in `testServicesNameTheConsentedServiceOnly`. Keine Prüfung entfällt.
- Beim Durchsehen gefunden: `NachpruefungTests.testLetterLanguageCanDiffer` nannte `AppLanguage` ohne Modul. Den Namen gibt es in Kern und App, das wäre der nächste Fehler gewesen. Jetzt `Wandklar.AppLanguage`.
- Alle sieben Testdateien gelesen, Aufrufe an Kern und App mit den Deklarationen verglichen, dazu doppelte Namen und Hauptfaden-Regeln. Mehr fand sich nicht. **Nicht belegt:** Übersetzt hat die Tests für das iPhone noch niemand; 24 Testfunktionen und drei Dateien (DataSheet, Language, Reminder) lassen sich unter Linux nicht bauen.

## Je Punkt
Jede Gegenprobe (Änderung zurückgenommen) wurde rot.

| Nr. | Änderung | Test |
|---|---|---|
| X1 | Der Wasser-Hinweis aus Antworten rechnet auch das erste Bild einer Prüfung mit Folgefoto ein. Er verschwindet nicht mehr ohne Rückfrage | `testHintFromTheFirstPhotoOfACheckNeedsAQuestionToo` (50/20/15, mildes Folgefoto, „Nein“ bei Fenstern und Wäsche) |
| X2 | „Angabe zurücknehmen“ stellt ein altes „Ja“ zu Wasser wieder in den Check. Andere neuere Antworten bleiben | `testRestoredAnswerCanBeCorrected`, `testFixedStatementCanBeTakenBack` |
| X3 | Die Rückfrage nennt Frage und Antwort. Im Check steht unter jeder Antwort, die für Wasser zählt, ein Hinweis. „Meine Antwort war falsch“ an der Stelle rollt zur ersten davon | `testOnlyCountedAnswersAreMarked` (nur Auswahl und Texte; Rollen und Aussehen zeigt erst das Foto) |

**Geänderte Erwartung:** `testFixedStatementCanBeTakenBack` erwartete nach dem Zurücknehmen „Nein“ bei der Kellerfrage. Genau das war X2, jetzt steht dort „Ja“.

## Fotos
Sichtbar geändert ist nur der Ursachen-Check mit Wasser-Hinweis. Deshalb nur drei Bilder neu: `z1j`, `z1p` (neu, „Antwort berichtigen“) und `g12`. Lauf 52201622694 läuft für den Rest weiter; seine Bilder `z1j` und `g12` sind überholt.

## Funde 33 bis 35 und Datenschutz-Datei
- 33: kein SwiftData-Feld heißt „updated“. 34: Haushalt liegt nur in den Antworten vom Anfang. 35: Die App nutzt keine Schwärzung.
- C617.1 und Geräte-Kennung stehen in der Datenschutz-Datei.

## Offen
- Laufzeit: Die Zufallsverläufe brauchten unter Linux bei stark belegtem Rechner 18 Sekunden. Auf dem GitHub-Mac ungemessen; über zwei Minuten müsste die Zahl der Verläufe dort sinken.
- Vor dem Hochladen weiter: N11 (`mold.ts` veröffentlichen) und die Dienst-Adresse im Bau.
