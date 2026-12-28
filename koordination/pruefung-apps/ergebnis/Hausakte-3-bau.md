# Hausakte (Folenda) – Bau zu Lauf 3 (E1–E8, R1–R5), 28.12.2026

- App-Zweig `claude/scanner-leitbild`: `f34627a3ee3566cb00393a916177104b6ffe53d4`
- Prüfzweig `claude/pruef-hausakte3`: `961419da3b479bcc4c84718b59cee622c0409056` (gleicher Stand plus Intel-Mac, 150 Minuten, nur Hausakte; nie einmischen)
- Prüflauf (Bau, Tests): 52212507314 · voller Fotosatz (63 Motive): 52212506330. Beide liefen bei Abgabe noch.
- **Geprüft vor Abgabe:** Schreibweise aller Swift-Dateien (nur Syntax), Übersetzungen in 8 Sprachen, Ablauf-Logik R1–R5 in einem Prüfgerüst unter Linux.
  **Nicht geprüft:** ob die App baut, die neuen Tests, das Aussehen. Das zeigen erst die beiden Läufe.

## Design
| Punkt | Änderung | Test |
|---|---|---|
| E1 | Streifen und Klammer auf Papier im Dunkeln hell mit dunkler Schrift, auch in den kleinen Vorschauen; nur die frei stehende Zeile bleibt dunkel | `testSpotStaysLightInTheDark` (umgestellt, siehe unten), `testLensIsLightOnPaperInTheDark` |
| E2 | „Fristen“: Erinnerung links, Knopf rechts; bei Verträgen „Als gekündigt markieren“ (auch bei Abgelaufenem); Rechnung nicht doppelt; „Frist eintragen“ und „Erinnerungen einschalten/erlauben“ als violette Textknöpfe; Abstände auf 28 ausgelegt | `testNextDeadlineSaysWhatItDoes`, `testStepBreaksBeforeWordsDo` |
| E3 | Namensfrage und Einstieg: Pfeil statt Kreis, Name 22 halbfett, Tipp führt sofort weiter, Doppeltipp bleibt gesperrt | `testCirclesOnlyWhereAButtonConfirms` |
| E4 | Notfallmappe: Satz zum Zweck, größeres Titelblatt, vier Seiten mit „+N“ (Tipp zeigt alle), fehlende Papiere mit Namen, „Familie, 6 Seiten“ in einer Zeile | `testBinderNamesWhatIsMissing`, `testCoverIsLargeEnough` |
| E5 | Reihenfolge: Liste aus UIKit mit dunkleren Griffen, bündige Linien, kleinere Vorschau; VoiceOver-Aktionen bleiben | `testHandlesAreVisibleAndOrderIsKept` (Kontrast und Reihenfolge, nicht das Ziehen selbst) |
| E6 | Rote Zeile nennt das Papier („Kfz-Versicherung: Frist fehlt“), bei mehreren die Anzahl; die graue Zeile darüber nennt dann auch ihres | `testMissingLineNamesThePaper` (8 Sprachen) |
| E7 | Restzeit auf dem Start immer da: neben dem Namen, sonst neben dem Datum, sonst darunter | `testTimeLeftIsAlwaysThere` (8 Sprachen) |
| E8 | Beim Suchen der Fundstelle steht die Seite da statt eines leeren Blatts; das Papier darunter wird vorgeladen | `testPaperIsNeverBlankWhileSearching`, `testDrawnPagesAreThereAtOnce` |

Foto 04: Das Motiv löste schon erst nach dem Kennzeichen „fertig geladen“ aus; das kam nicht in 120 s. Die Wartezeit in `scripts/screenshots.sh` ist jetzt 240 s
(gemeinsames Skript, wirkt nur auf Motive mit `-shotReady`). Warum das Laden so lange dauerte, ist nicht gemessen. Vier Motive neu (60–63: it, es, pt dunkel, nl dunkel).

## Funktion
| Punkt | Änderung | Test |
|---|---|---|
| R1 | Halb gelöschte alte Reihenfolge verdrängt die neue nicht mehr; Gelöschtes wird erst umbenannt | `testHalfDeletedOldOrderGivesWay`, `testDiscardedFolderDoesNotComeBack` |
| R2 | Zweistelliges Jahr unter „Geburtsdatum“ wird keine Frist | `testShortBirthYearIsNoDeadline` |
| R3 | Ersetztes Papier wartet nach einem Neustart nicht noch einmal | `testReplacedPaperIsForgottenAfterARestart`, `testEmptyRescanDoesNotWaitTwice` |
| R4 | „2030 Uhr“, „2040 francs“ sind keine Jahreszahl | `testNumberWithUnitIsNoYear` |
| R5 | Vermerk, Ablegen und Räumen in einem Schritt (`Intake.file`) | `testFilingTheRestLeavesItsMarkFirst` |
| C617.1 | steht schon in der Datenschutz-Datei, nichts geändert. Die App sendet keine Fotos, eine Geräte-Kennung ist nicht nötig | – |

## Geänderte bestehende Tests
- `testSpotFollowsTheAppearance` heißt jetzt `testSpotStaysLightInTheDark`: Er verlangte im Dunkeln einen dunklen Streifen, E1 verlangt das Gegenteil.
- `testNoKeyLivesInBothTables`: prüft die Seitenzahl jetzt an `doc.pages`, weil `emergency.pages` entfallen ist.

## Entscheidungen
- Kreise bleiben auf der Bezahlseite und bei „Für wen?“ in der Notfallmappe mit „Voll“: Dort bestätigt danach ein Knopf.
- Notfallmappe bei größter Schrift: ohne „Voll“ steht der Knopf vor den Zeilen, mit „Voll“ nach der Auswahl.
- Strichstärke der Griffe lässt sich bei iOS nicht einstellen, nur die Farbe.

## Offen
- Ergebnis beider Läufe; Kauf-Test (auf dem Mac ausgelassen).
- Am Gerät: Umstellen mit Griff und VoiceOver, „0 von 20“ → Kamera, Bezahlseite nach „Neu scannen“, iPhone sperren während des Sicherns.
- Kern (nicht geändert): `Reminders.cancel` entfernt keine schon zugestellten Mitteilungen.
- Inhaber: Name, Anschrift und E-Mail für Datenschutz- und Hilfeseite.
