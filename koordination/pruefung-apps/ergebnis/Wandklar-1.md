# Wandklar (Murento), Bau-Lauf 1 · 28.12.2026

**Stand:** Zweig `claude/wandklar-leitbild`, Commit `f8dd318ea3ea71677d7f6238894ab81275e055d8` (vorher `f82da6519`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-wandklar1`, Commit `8d407d2e300a2a1640fe1e763e6ecc21d23e244d`, App-Stand wie oben, macos-26-intel, nur Wandklar.
  - **Bau und Tests: Lauf 52193826574**, gestartet. „Übersetzungen und Proxy“ grün, „App bauen“ läuft; Ergebnis steht aus.
  - **Voller Fotosatz: Lauf 52193953875**, gestartet, Planung läuft. Fotos noch nicht da und nicht angesehen.
  - Zeitgrenze 150 Minuten gilt für die Fotos; `ci.yml` hatte für den Bau keine eigene Grenze.
- **Linux (nur Regeln, Modelle, Texte, reine Logik, mit Ersatz für SwiftData):** 62 Tests, 0 Fehler. Das sind 62 von 101 Testfunktionen; die übrigen 39 (ganze Dateien DataSheet, Language, Reminder sowie einzelne mit SwiftUI, SwiftData oder Kern) liefen nicht.
- **Oberfläche: nicht übersetzt.** Alle Swift-Dateien sind nur auf Schreibfehler (Syntax) geprüft und der Diff ist gelesen. Ob sie baut, zeigt erst der Lauf oben.
- `scripts/check_strings.py`: Übersetzungen OK.
- **Gegenprobe:** Der alte Stand lässt sich mit den neuen Tests nicht übersetzen. Stattdessen habe ich die Korrektur einzeln wieder ausgebaut: N2, N3, N4 (zwei Stellen), N5, N6, N8 und N9 machen die Tests dann rot. Für N1, N7, N10 und die kleinen Punkte ist die Gegenprobe nicht gelaufen.

## Je Punkt
| Nr. | Änderung | Test |
|---|---|---|
| N1 | Das Beispiel gibt es nur noch im Debug-Bau mit den Startargumenten für Bildschirmfotos. Sonst: „Die Auswertung ist zurzeit nicht möglich. Es wurde nichts verschickt, und dieser Versuch zählt nicht.“ | `testNoSampleResultForOwnPhotosWithoutAService` (nur Mac) |
| N2 | Neue Stelle `RemovalDecision`: Foto, frühere Fotos, Antworten, Wiederkehr, Haushalt, offene Auswertung. Die strengste Angabe gewinnt. Befund, Stelle, Fahrplan, Anleitung, Start, „Heute tun“ und Rückfrage lesen nur sie. | `testAnswersPointingToWaterCallForProfessionals`, `testEveryCombinationOfAnswersGivesOneDecision` (19.683 Kombinationen, mit und ohne Ursachen aus dem Foto), `testSpotAndRoadmapFollowTheAnswers`, `testSecondOpinionNeverLoosens` |
| N3 | Vergleich mit dem vorigen und dem ersten Foto, das strengere Urteil gilt. Umrisse zwischen 1,25- und 1,5-fach heißen „kein klarer Unterschied“. Nicht Gemessenes steht als „nicht gemessen“ da, im Brief mit Hinweis auf den Fotoabstand. Kein „Stelle abschließen“ bei Wachstum. | `testSlowGrowthIsNoticed` |
| N4 | „Wieder da“ bei 0 → Fläche und nach „erledigt“; Fachleute nötig, Schritte und Meldung an die Vermietung stehen neu an. | `testReturningSpotNeedsProfessionals` |
| N5 | Datum aus dem Foto lesen, zeigen, ändern; sonst fragen. Verlauf danach. Unbestätigte Daten: „?“ in der App, „gespeichert am“ in Brief und PDF. | `testDateIsReadFromThePhotoAndUsedInOrderAndLetter` (nur Mac), `testUnknownDateIsNeverStatedAsFact` |
| N6 | „Foto ohne Auswertung zur Stelle legen“, auch als neue Stelle; später „Jetzt auswerten“. Bis dahin keine Anleitung. | `testFailedAnalysisKeepsThePhotoWithItsDate` (Speichern; der Ablauf mit echtem Netzfehler ist nicht getestet) |
| N7 | Ein Folgefoto je Befund frei, eigener Ablauf über dem alten Befund; der alte bleibt offen und zählt für die Schutzregeln weiter. | `testRequestedPhotoIsFree` (prüft nur den Schalter, der im Kern Zähler und Bezahlseite abstellt) |
| N8 | Bei gesperrter Anleitung fehlt der Vorschlag, die Entscheidung geht mit der Rückfrage mit, und vor der Antwort steht „Die App rät: nicht selbst entfernen.“ Datenblatt und Datenschutzseite ergänzt. | `testBlockedSpotDoesNotSuggestRemoval`, `testQuestionCarriesTheDecision` (nur Mac) |
| N9 | Fotos unverzerrt, das höchste der Zeile bestimmt den Abstand. | `testPDFKeepsProportionsAndRowsDoNotOverlap` |
| N10 | C617.1 ergänzt. | `testPrivacyFileNamesBothReasons` |
| K1 | Fester Satz zu FFP2-Maske, Handschuhen und Schutzbrille an erster Stelle. | `testGearIsAlwaysNamed` |
| K2 | `services` im Datenblatt; Test mit dem Aufbau wie in der App. | `testServicesNameTheConsentedServiceOnly` (nur Mac) |
| K3 | Fachleute nötig heißt mindestens „Bald handeln“; „Jetzt handeln“ heißt immer Fachleute. | `testUrgencyNeverContradictsProfessionals` |
| K4 | Wasserschaden: zuerst Wasser, Strom, Notdienst, dann sofort anrufen, dann schreiben. Frist 3, 7 oder 14 Tage. | `testWaterDamageMeansCallFirst` |
| K5 | Briefsprache wählbar, Hinweis, wenn die Beschreibung in anderer Sprache steht. | `testLetterLanguageCanDiffer` |
| K6 | Feld für den Empfänger; Warnung vor PDF und Teilen, wenn Angaben fehlen. | `testMissingLetterDetailsAreNamed` |
| K7 | Kein Raum vorgewählt; Speichern erst mit Raum und Datum. | kein eigener Test (Oberfläche) |
| K8 | Gesicherter Entwurf bekommt beim Öffnen die aktuelle Fotozahl. | `testDraftGetsTheCurrentPhotoCount` |
| K9 | Nach dem Besuch „Fachleute waren da“, ohne Entwarnung und weiter ohne Anleitung; ein größeres Foto bringt die Warnung zurück. | `testProfessionalVisitEndsTheWarningOnly`, N4-Test |
| K10 | „Noch keine Ursache erkennbar.“; eine einzelne Antwort ohne Foto-Ursache höchstens „möglich“. | `testOneAnswerAloneIsOnlyPossible` |
| K11 | „… um Prüfung durch eine Fachfirma bitten.“ | nur Textprüfung |

## Geänderte Tests
- `WandklarTests`, Sicherheitssätze: 5 statt 4 (K1).
- `DataSheetTests`: Aufbau jetzt mit Zustimmung wie in der App; die erlaubte Liste ist um `services` und `user_correction` länger.

## Entscheidungen
- Ja bei „nach Regen“ oder „unten an der Wand, weißer Rand“ reicht allein für „Fachleute“. Sonst gilt: Leck oder aufsteigende Feuchte vorn oder zusammen mindestens 40 %.
- Eine Rückfrage macht den Befund zu denselben Fotos nie milder.
- Wächst eine Stelle gegenüber dem ersten Foto, bleibt das so stehen, auch wenn sie seit dem letzten Foto etwas kleiner wirkt.
- Alle bisher gespeicherten Fotos gelten als „Datum nicht bestätigt“ und lassen sich nachtragen.
- Die Kamera verrät nicht, ob ein Bild aus der Mediathek kam. Dort fragt die App vor dem Speichern: „Gerade eben“ oder „An einem anderen Tag“.
- Die erste Auswertung einer nur gespeicherten neuen Stelle zählt als Gratis-Auswertung.
- Kern, Proxy und gemeinsame Skripte unverändert; der Kern brauchte keine Korrektur, soweit bisher geprüft.

## Vor dem Hochladen
- **N11:** Das sichere KI-Rezept `proxy/src/recipes/mold.ts` liegt nur auf dem App-Zweig, der Sammelzweig (`870de4ef4`) hat die alte Fassung. Vor der App übernehmen und veröffentlichen.
- `testflight.yml` ist unverändert: Dienst-Adresse vorher prüfen. Ohne sie meldet die App bei jedem Foto „zurzeit nicht möglich“.

## Offen
- Ergebnis von Bau, Tests und Fotosatz. Neu anzusehen: Datumsfrage, „Stelle speichern“, Mängelanzeige, PDF mit hohen und breiten Fotos, große Schrift.
- Wird die App beendet, bevor jemand „Foto speichern“ tippt, ist ein nicht ausgewertetes Foto weiter verloren.
- Scheitert das Folgefoto (N7) am Netz, wird es nicht behalten; der alte Befund bleibt.
- Nicht prüfbar: echte Antworten der KI (N8), Datum aus echten iPhone-Fotos, Kamera.
- Die neuen Übersetzungen hat niemand gegengelesen. Die Rechtsprüfung der Mängelanzeige steht weiter aus.
