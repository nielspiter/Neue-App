# Menüwahl: Bau 2 (M1, M2 und die sechs kleinen Funde vom 28.12.2026)

## Stand
- App-Zweig `claude/menuewahl-leitbild`, Commit `2bfdcfdb943517add6fe92882969efb5c936cfae`. Übernommen: `c9bbd5ca4` (Antwortsprachen) und `41a6a9c07` (Textprüfung).
- Hier gelaufen: Prüflogik der App auf Linux 79 Tests, 0 Fehler (davon 16 neu); Proxy 172 von 172, Typprüfung sauber; Textprüfung ohne Fehler; Schreibprüfung aller Swift-Dateien.
- **Noch nie auf einem Mac gebaut**, auch Bau 1 nicht. Die geänderten Ansichten (Ergebnis, Bestellkarte, Verlauf) sind nur auf Schreibfehler geprüft.
- Gegenprobe: sieben Regeln absichtlich zurückgebaut, neun Tests schlugen an.

## Prüflauf (Prüfzweig `claude/pruef-menuewahl2`, Commit `897a74a87`, nicht abgewartet)
- Bau und Tests: **52218175432**. Voller Fotosatz: **52218175685** (10 neue Bilder: Notiz mit Allergie, nicht verstanden, schwanger, kein Schwein).
- 52215050005 und 52215066742 abgebrochen; der App-Bau hatte noch nicht begonnen.

## Vor dem Hochladen zu veröffentlichen
- Rezept **`menu`, Fassung 3**, zuerst auf den Sammelzweig `claude/project-thread-hebc7k`, dann Proxy veröffentlichen (K8 weiter offen, von mir nicht gemacht).
  **Ohne Fassung 3 bekommt die App den Wortlaut der Notiz nicht** (der Kern gibt ihn nicht heraus). Dann greift bei M1 nur, was die Rückfrage der KI nennt.

## Mittel
| Nr. | Änderung | Test |
| --- | --- | --- |
| M1 | Neu `Notiz.swift`. Der Vermittler gibt die Notiz wörtlich zurück (`user_note`, nicht vom Modell), die KI meldet dazu `note_check`. Gerät und KI lesen getrennt und ergänzen sich nur. Allergie, Unverträglichkeit, Ernährung und Schwangerschaft gelten für diesen Besuch wie das Profil: Warnung oben und am Knopf, Aussortieren, Frage auf der Karte, auch im Verlauf. Die Rückfrage der KI bleibt auch bei leerem Profil. Nicht sicher verstanden: „erst fragen“, Notiz im Wortlaut auf der Bestellkarte. Knopf „Ins Profil übernehmen“, nie still. | `NotizTests`: 37 Notizen mit Einschränkung, 8 mit Schwangerschaft, 30 Verneinungen und Wünsche, 10 unklare; der Fall der Prüfung (leeres Profil, `tree_nuts`, Pesto) |
| M2 | Eine Regel, `DinerProfile.mustAsk`: gefunden = raus, nicht gefunden = „erst fragen“, für alle 15 Einschränkungen, selbst Getipptes und Schwangerschaft. „Passt“ steht auch in den Zeilen und Gruppen nie allein. Kein Schwein: eigener Hinweis und feste Frage in acht Sprachen, die sechs Gerichte ergänzt. | `testOneRuleForEveryRestriction` (alle x bekannt/unbekannt, Karte italienisch und türkisch), `testPorkQuestionInEveryLanguage` |

## Klein
| Fund | Änderung | Test |
| --- | --- | --- |
| Neues Foto (K2) | Eigener Name wird gemerkt und bleibt. War schon gewählt, kommt die Wahl samt Bewertung mit; es bleibt ein Besuch. | `testNewPhotoReplacesTheVisit` (umbenannt, gewählt, zweimal neu), `testUnusablePhotoReplacesNothing` (prüft nur die Zählung, nicht die Ansicht) |
| „free range“ | nimmt kein Wort mehr heraus | `testFreeRangeIsNoNegation` |
| Fehlende Wörter | fünf genannte, dazu „sulfieten“, „produits laitiers“, „zuivel“ | jedes Allergiewort der App in acht Sprachen, auch als Legende |
| „Veggie“, „vegan“ im Namen | zählt nur bei Ernährung und Schwein, nie bei Allergie | `testVeggieInTheNameNeverSwitchesOffAnAllergy` |
| Fehlalarme | vier genannte in der Ausnahmeliste | `testFalseAlarmsAndMissedDishes` |
| Übersehene Gerichte | ergänzt, dazu Dom Rodrigo und Printen | derselbe Test |

## Ehrliche Zahlen zur Notiz
- Beim ersten Lauf der eigenen Liste wurden 2 von 34 nicht erkannt („intollerante“, „notenallergie“); sie fielen auf „erst fragen“. „soy celíaco“ meldete zusätzlich Soja. Behoben.
- Danach 57 weitere Notizen durchgesehen: keine mit Allergie oder Verbot blieb still. Die Listen stammen vom Bauer, also nicht unabhängig.
- Wie gut die KI `note_check` füllt, ist **nicht gemessen** (kein echter Aufruf). Kosten je Karte steigen leicht, ebenfalls nicht gemessen.

## Entscheidungen
- Im Zweifel zu vorsichtig: „Diabetiker“ oder „kein Knoblauch“ zeigen immer oder bis zur Entwarnung der KI „erst fragen“. Ein Allergiewort oder nicht erkanntes Verbot kann die KI nie entwarnen.
- Ist eine Allergie genannt, gelten alle Zutaten in der Notiz als zu meiden („gern Fisch, Nussallergie“ sortiert auch Fisch aus).
- Schwangerschaft bleibt beim Besuch, das Profil hat dafür kein Feld. Kleine Wortliste für Rohes und Alkohol, sonst „erst fragen“.
- „Mag ich nicht“ ist ein Wunsch, keine Einschränkung: kein „erst fragen“.
- Sachertorte und Vermicelles nicht als Nussgerichte aufgenommen: „enthält üblicherweise Nüsse“ wäre dort nicht belegt. Es bleibt „erst fragen“.
- Bei Fisch und Meeresfrüchten zählt die KI-Frage nur als vollständig, wenn sie beides nennt.
- Datenschutzseite, Hilfe (acht Sprachen), Datenblatt und Store-Angaben nennen jetzt Allergie und Schwangerschaft in der Notiz. Die Seiten sind nicht neu veröffentlicht.

## Offen
- Ergebnis der beiden Läufe, Durchsicht der neuen Bilder (Platz auf der Bestellkarte bei größter Schrift), Rezept 3 veröffentlichen, ein echter Test mit Notizen gegen die KI.
