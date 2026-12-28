# Stilfaden, Runde 2 nach der Nachprüfung vom 28.12.2026 („Funktion nach Lauf 1“)

- App-Zweig `claude/pruefung-stilfaden`, Ausgang `5a48e2c8f11494761c1a9257bfd646d078988b5b`, neuer Stand `60259f15b383e39ec80282d2e8e812009ea5c228` (gepusht; **noch nicht für das iPhone übersetzt**).
- Prüfzweig `claude/pruef-stilfaden2` (`7d796180dc41c9a1f619aac075e41b9d46a41e9c`): Prüflauf **52219435333**, voller Fotosatz **52219438074** (3 Macs, Teil 3 auf dem iPhone SE). Beide bei der Übergabe offen; fertig nur „Übersetzungen und Proxy“ (grün).
- Alte Läufe 52216157483 und 52216194935 abgebrochen, der App-Bau hatte nicht begonnen. Ein normaler Abbruch griff nicht, darum erzwungen. Baufehler gab es daraus keine mitzunehmen.
- `41a6a9c07784b4f87d5a54464196a9620f6bf9fe`: Inhalt war auf dem App-Zweig schon da. `c9bbd5ca49a7079cba3223d93be3e58485fc5a8a`: übernommen als `10eadfce1c7f598f016de679177b3e2037969229` (kleiner Konflikt in einer Zeile, Fassung aus dem genannten Commit genommen).

## Vor dem Hochladen zu veröffentlichen
**Rezept `outfit`, jetzt Fassung 3**, samt `proxy/src/recipes/types.ts` (Niederländisch, Polnisch): auf `claude/project-thread-hebc7k`, danach den Vermittler neu veröffentlichen.
Ohne Fassung 3 steht bei mehreren Personen weiter „Keine Kleidung erkannt“.

## Je Punkt
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 | „Deine Kombis“ (Menü auf „Heute“ und unter „Kombi bauen“) zeigt alle eigenen Kombis mit „Trage ich heute“ und „Für morgen vormerken“, bei jedem Wetter und Anlass. Passt etwas nicht, steht ein kurzer Hinweis dabei. Auf „Heute“ genügt für eigene Kombis wieder ein passendes Hauptteil. Vorschläge der App unverändert streng | `testOwnOutfitAppears…`, `testOwnOutfitGetsAHint…`, `testOwnOutfitCanBeWorn…` |
| N2 | Ablauf als eigene Regel (`OwnQuestions`): Nur wenn „Speichern“ getippt wurde, geht es nach der Antwort weiter | `testOnlyTheSaveButton…` (Zeile, Knöpfe darunter, Speichern), `testAbandonedSave…` |
| R1 | Nachfrage schweigt nur, wenn beide Namen klar Verschiedenes sagen. Kauf-Vergleich unverändert | `testAskingIsOnlySilent…` (9 Paare fragen, 6 schweigen) |
| R2 | Korrekturen und Notiz bleiben am Ergebnis und gehen bei weiteren Prüfungen und „Frag nach“ mit; dasselbe Teil zweimal berichtigt: die letzte Angabe gilt. Datenblatt angepasst | `testCorrectionsAndNote…`, `testRememberedText…`, ein Vermittler-Test |
| R3 | Nur ein Vorschlag: „2 neue Kombis gäbe es hier mit einem Teil wie ‚…‘. Vielleicht hast du so eines schon.“ Nur Art und Farbe, kein Laden, keine Marke | `testOneMorePiece…` (zwei) |
| R4 | Nie gewählt: „Wie ist das Wetter heute?“ mit drei Antworten. Meldungen gehen vor, „Jacke dazu“ bleibt neben der Frage | `testNoteGoesFirst…` |
| R5 | Überschrift „Mehrere Personen im Bild“ über neues Feld `several_people` | `testSeveralPeople…`, ein Vermittler-Test |
| R6 | Ansicht-Tests: Stärken nehmen im Ergebnis Platz ein; Öffnen und Schließen des Blatts legt nichts zusammen | `testStrengthsAreShown…`, `testMergingHappens…` |

## Geprüft und nicht geprüft
- Unter Linux: 29 Rechentests ohne Fehler (18 alte, 11 neue; dabei die Zufallsschränke). Vermittler 170 von 170, Typprüfung ohne Fehler, `check_strings.py` ohne Fehler (545 Texte je Sprache). Alle Swift-Dateien auf Schreibfehler geprüft.
- **Offen:** Oberfläche, `Nachpruefung2AppTests` und die übrigen App-Tests wurden noch nie übersetzt. Den echten Tipp auf den Knopf (Zusammenlegen, Nachfrage-Fenster) prüft kein Test. Antworten der echten KI ungeprüft.
- Neue Texte in acht Sprachen selbst geschrieben, nicht von Muttersprachlern gelesen.

## Selbst entschieden
- R3: Der Nachprüfer wollte zusätzlich die nächstbesten, nicht ganz passenden Kombis zeigen. Nicht gebaut, weil die Vorschläge der App streng bleiben sollen; stattdessen der Satz mit dem einen Teil.
- Eine eigene Kombi, die gar nicht zum Anlass oder Wetter passt, steht nur unter „Deine Kombis“, nicht zwischen den Vorschlägen auf „Heute“.
- R3 zählt Kombis aus Oberteil und Hose oder Rock und Kleider, jeweils nur mit Teilen, die zu Anlass, Wetter, Farbe und Stil passen.

## Neue Fotos
79 bis 79j (Deine Kombis, ein Teil mehr, Wetterfrage, Meldung, mehrere Personen; hell, dunkel, größte Schrift, Polnisch), klein-15, klein-16.

## Bleibt offen
`testflight.yml` bricht ohne KI-Adresse nicht ab. Kern-Wunsch: eigener Satz im `ScanResult`. Inhaber: Name, Anschrift, Support-Adresse, KI-Adresse.
