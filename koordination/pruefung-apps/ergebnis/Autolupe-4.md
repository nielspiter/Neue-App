# Autolupe (Rondaro), Bau-Lauf 4 · 28.12.2026

**Stand:** Zweig `claude/fahrzeugcheck-leitbild`, Commit `cd7fbf244d70a99a60724c7fcd4d43ff2552c30a` (vorher `84530d2ee7379adb101d4643af079cc43508aebf`).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-autolupe4`, Commit `bc078b5f7f078fcac93ad97032d6bd6fd09738e2`, App-Stand wie oben, macos-26-intel, nur Autolupe.
  - **Bau und Tests: Lauf 52214600095**, angelaufen, Ergebnis offen.
  - **Voller Fotosatz: Lauf 52214598162**, angelaufen. Fotos noch nicht da und nicht angesehen.
- 52212038424 abgebrochen. 52212037098 ebenfalls: Der App-Bau stand dort entgegen der Annahme noch in der Warteschlange (Stand 03:08 UTC), **es gab also keine Bau-Fehler mitzunehmen**. Die Oberfläche aus Lauf 1 bis 4 ist noch nirgends übersetzt, nur auf Schreibfehler geprüft.
- **Linux (nur Logik und Texte):** 122 Tests, 0 Fehler (75 alte, 47 aus den Prüfläufen, davon 8 neu). Tests mit Oberfläche oder Kern liefen dort nicht.
- **Proxy:** 109 von 109 Tests auf einer Kopie. Kein echter KI-Aufruf.
- `check_strings.py`: Übersetzungen OK. `store/pruefen.py`: in Ordnung.
- **Gegenprobe:** 9 Änderungen einzeln zurückgebaut, jedes Mal scheitert mindestens ein Test. Eine fiel zuerst nicht auf (Kennung beim zweiten Foto); der Test dazu ist ergänzt.

## Kennung je Leuchte (Rezept weiter Fassung 6)
Die KI nennt je Leuchte Name, Farbe und eine von 16 Kennungen. Die App bekommt drei gleich lange Listen; ältere Apps lesen weiter nur die Namen.

| Name (Wortliste) | Kennung | Ergebnis |
|---|---|---|
| Gefahr | Gefahr | Stopp |
| Gefahr | keine, unklar oder „sonstige“ | Stopp |
| unbekannt | Gefahr | Stopp |
| Gefahr / harmlos | harmlos / Gefahr | Handbuch-Frage; mit Rot Stopp, außer die harmlose Seite ist immer rot (Airbag, Tür, Birne, Service, Wegfahrsperre, Abstand) |
| Handbremse auf einer Seite, allgemeine Bremse oder harmlos auf der anderen | | Frage zur Handbremse |
| Handbremse auf einer Seite, Öldruck, Kühlmittel, Batterie oder reine Bremsflüssigkeit auf der anderen | | Handbuch-Frage |
| unbekannt, rot | keine oder „sonstige“ | Handbuch-Frage |
| unbekannt oder harmlos, rot | harmlos | Handbuch-Frage, außer eine Seite ist immer rot (dann kein Alarm) |

## Je Punkt
| Nr. | Änderung | Test (`Tests/PruefungTests.swift`) |
|---|---|---|
| F1 | Offene Tür, Haube, Klappe: „Noch offen: … Kein Mangel. Schließen und noch einmal nachsehen“, Knopf „Geschlossen, Anzeige ist aus“. Zählt nicht im Urteil, nicht im PDF. Acht Sprachen, auch ohne Kennung. Wegfahrsperre und Abstandswarnung sind auch mit Rot kein Stopp. | `testOpenBonnetIsNoDefect` (16 Namen des Prüfers, 8 Türen, mit Rot) |
| Rot ohne Namen | „Erst klären: … Anhalten und die Leuchte im Handbuch nachsehen“, Urteil „Erst klären“. Frage „Was sagt das Handbuch?“: „Nicht weiterfahren“ (dann Stopp) oder „Weiterfahren erlaubt“ (bleibt als Leuchte stehen). Frage und Antwort bleiben nach weiteren Fotos. | `testUnknownRedLampAsksForTheManual`, `testLaterKindNeverLowersAStop` |
| Kennung | siehe Tabelle | `testTheMoreCarefulSideWins` (alle Namen mal alle Kennungen mal alle Farben), `testKindSettlesNamesTheListDoesNotKnow`, `testKindsComeFromTheAnswer`, `testKindsMatchTheRecipe`, Proxy-Tests |
| K10 | Die fünf Belag- und Bremslicht-Namen sind kein Stopp mehr, auch ohne Kennung. | `testExaminersNamesWithTheRightKind`, `testEveryLampNameFromLevelToLastAnswer` |
| K11 | Unbekannter Name mit Gelb: weiter der Satz für beide Farben. | `testColorRaisesButNeverLowersADanger` |

**Listentest:** jetzt auch mit der dritten Liste (30 Namen) und den Hauben- und Klappennamen.

## Geänderte Tests (aus Lauf 3)
- `testColorRaisesButNeverLowersADanger`, `testColorComesFromTheAnswerAndSurvives`: „Lenkung“ mit Rot ist jetzt „erst klären“ statt Stopp (Auftrag; der Prüfer hatte dort noch Stopp erwartet). Mit Gelb: beide Fälle statt gelb (K11).
- `testEveryLampNameFromLevelToLastAnswer`: „Tür offen“ ändert das Urteil nicht mehr (Auftrag).

## Entscheidungen
- „Sonstige“ ist keine Entwarnung: Dann gilt der Name.
- Rot gibt bei Widerspruch den Ausschlag zum Stopp („Ölstand niedrig“, Kennung Öldruck, rot), weil dann zwei Hinweise Gefahr sagen.
- Ohne Kennung bleiben bekannte Namen mit Rot Stopp wie bisher (Motor, Reifendruck, Ölstand).
- Offene Tür und angezogene Handbremse soll die KI weiter melden, mit eigener Kennung. Der Prüfer schlug vor, sie wegzulassen; dann könnte aber eine echte Bremswarnung mit verschwinden.

## Offen
- Ergebnis von Bau, Tests und Fotosatz. Neu im Fotosatz: Handbuch-Frage im Bericht (Bilder mit `-shotDoubt`). Nicht im Fotosatz: offene Haube.
- **Vor dem Hochladen Pflicht (R8):** Fassung 6 auf den Sammelzweig bringen, veröffentlichen, mit `ki-dienst-pruefen.yml` prüfen; dort liegt Fassung 1.
- Wie zuverlässig die KI Farbe und Kennung liest, ist nicht gemessen; dafür braucht es echte Tacho-Fotos.
- K7 liegt im Kern. Neue Texte in acht Sprachen nicht gegengelesen, Sicherheitshinweise fachlich nicht geprüft.
