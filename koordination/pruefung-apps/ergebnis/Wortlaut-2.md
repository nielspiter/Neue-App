# Wortlaut (Fonotinta), Runde 2: roter Prüflauf 52183249229, R2–R6

Bericht des Bauers, 28.12.2026. Ob es reicht, entscheidet ein anderer Prüfer.

## Stand

- App-Zweig `claude/mitschrift-leitbild`: **c4ebeb999**, Prüfzweig `claude/pruef-wortlaut1`: **c8a3db96d**.
- Neuer Prüflauf **52192700879**: gestartet, kein Ergebnis. Fotolauf 52184185392 wartet noch auf einen Mac; er zeigt den Stand 1bc64b8ba, sichtbar geändert hat sich seitdem nichts.
- Unter Linux gerechnet: 47 Tests, alle grün. Test-Start (`WortlautApp`), Bedientests und Kauf-Prüfung lassen sich dort nicht übersetzen.

## Die vier roten Tests

| Test | Ursache | Sicherheit | Änderung |
|---|---|---|---|
| `StoreFlowTests` (2) „Jahresabo wurde nicht geladen“ | siehe unten | **Vermutung**, der neue Lauf prüft sie | Modultests starten ohne die echte App |
| `testExportTextAndSubtitles` | Der Test erwartet „Ich“, stellte die App-Sprache aber nicht ein. Auf einem englischen Gerät schreibt die App „Me“ | aus dem Quelltext; die Sprache des GitHub-Simulators steht nicht im Protokoll | Test prüft Deutsch („Ich“) und Englisch („Me“). **Nutzer bekommen keinen falschen Export**, das Wort folgt gewollt der App-Sprache |
| `testSwitchedOffConsentIsNotAskedAgain` | Zeile 99 ist die Suche nach dem **Aufnahmeknopf**, nicht die Aufnahme. Den Knopf gibt es nur auf „Gespräche“, und die App merkt sich den letzten Bereich (`@SceneStorage`). Ein früherer Test beginnt im Profil | wahrscheinlich; die Einzelschritte fehlen im gekürzten Protokoll, ein sehr langsamer Rechner ist nicht ausgeschlossen | Beide Aufnahme-Tests beginnen mit `-startTab home`. Fehlt der Knopf, nennt die Meldung die sichtbaren Knöpfe. Keine längere Wartezeit |

### Kauf-Prüfung im Einzelnen

**Verglichen, kein Unterschied:** `wortlaut.premium.yearly` und `wortlaut.premium.monthly` stehen gleich in Rezept und StoreKit-Datei; der Test liest sie aus dieser Datei. Die Datei liegt dem Test-Ziel bei, sonst käme „Store.storekit fehlt im Test-Ziel“. Eingebunden ist sie wie bei GainPlate.

**Hausrunde und Preiswacht taugen nicht als Vergleich:** In beiden Prüfständen (c246f56be, 62d355f8c) ist die gemeinsame Kauf-Prüfung nicht eingebunden, und es gibt keine `Store.storekit`. Ihre grünen Läufe sagen nichts über den Kauf.

**GainPlate zeigte denselben Fehler:** gleicher Wortlaut in 48203387782 und 48205071453 (9.12.), mit 14 Gratis-Tagen (P2W). Grün war 48197837887 am selben Tag. Die 7 Gratis-Tage (P1W) sind also nicht die Ursache; dazu passt, dass die Preisprüfung auf dem Mac mit P1W einmal grün war. Der Eintrag in `docs/LEHREN.md` vom 8.12. sollte berichtigt werden.

**Vermutung:** Die Modultests laufen in der App. Diese fragt sofort beim Start Apples Laden, also bevor der Test seinen Test-Laden einrichtet. Danach liefert er mal Abos, mal keine. Das passt dazu, dass Nachladen (bis zu fünfmal) nicht half. Bewiesen ist es nicht.

**Änderung:** Bei Modultests startet eine leere App (nur Debug). `testUnitTestsRunWithoutTheRealApp` prüft das. Nutzer und Bedientests bekommen die echte App. Nichts wird übersprungen, gemeinsame Testdateien und Kern sind unverändert.

**Wie es sich zeigt:** Wird der Kauf-Test wieder rot mit „nicht geladen“, ist die Vermutung widerlegt. Ein einzelner grüner Lauf beweist sie nicht, weil der Fehler auch vorher wechselte. Aussagekräftig wären mehrere Läufe auf jeweils frisch gelöschtem Simulator.

## R2–R6

„Gegenprobe“: mit dem vorigen oder verfälschten Verhalten gerechnet, der Test scheitert.

| Punkt | Änderung | Test | Gegenprobe |
|---|---|---|---|
| R2 | „TODO: Es wurden keine Aufgaben vereinbart“ und Ähnliches ist keine Aufgabe; bleibt ein weiteres Wort übrig, doch | `testNothingAgreedIsNoTask` | scheitert |
| R3 | „TODO :“, „TODO 1:“, Kästchen und Nummern davor werden erkannt; fette Zeile fällt nur weg, wenn darunter Punkte folgen; „1. Mai“ behält die Zahl | `testSmallDeviationsOfTheModel` | scheitert |
| R4 | Vermerk „von Hand korrigiert“ nur, wenn ein korrigierter Absatz stehen blieb | `testCorrectionSurvivesManyRewrites` | scheitert |
| R5 | Zusammenfassen hält bei Aufnahmebeginn an und fängt danach von vorn an; nach 180 s ohne Antwort eine Meldung | `testRecordingPausesTheSummary`, `testHangingModelDoesNotBlock` | scheitern |
| R6 | bewusst nicht geändert, wie in der Nachprüfung empfohlen | – | – |

## Offen

1. Ergebnis von 52192700879, vor allem die Kauf-Prüfung.
2. Fotos: noch keines eingesammelt oder angesehen.
3. Kaufen, Wiederherstellen und Ablauf sind weiterhin nirgends durchgelaufen.
4. Nur am iPhone: R6 zählen, Verhalten nach Sprechpausen (N3), „TODO:“ von Apples Modell (N2), ob 180 s je Antwort passen (R5), echter Kauf.

## Nachtrag 28.12.: Kauf-Test und Design-Punkte

**Stand:** App-Zweig `17f311ee1d9fa9914cda88fa574b811e783dbe43`. Der Kauf-Test ist **nicht behoben**, die Ursache ist eingegrenzt. Das Ergebnis des Vergleichslaufs steht aus.

### Kauf-Test („Jahresabo wurde nicht geladen“)
- **Widerlegt:** Die Vermutung oben (App fragt Apples Laden vor dem Test-Laden) stimmt nicht. In 52192700879 lief die leere App, der Test blieb rot.
- **Mac-Bild und Intel allein sind es nicht:** GainPlate lief am 28.12. (Auftrag 161485639887) auf demselben Bild (macos-26, 20261215.0952.1, x86_64), mit denselben Testdateien. Unter den 5 Fehlern dort ist kein Kauf-Test, 1 Test wurde übersprungen (vermutlich der Kauf selbst; der Name steht nicht im gekürzten Protokoll).
- **Unterschied der Store-Dateien:** Kennungen und Preise, Wortlaut hat 1 Woche gratis (P1W) statt 2 (P2W) und beim Monatsabo kein Angebot. Auf GitHub war P1W mit Nachladen zweimal rot (Wortlaut), P2W mit Nachladen in allen drei gefundenen Läufen nicht rot. Auf dem Mac (iOS 27.2) war P1W einmal grün, einmal rot. Das ist ein Verdacht, kein Beweis. Der Eintrag vom 8.12. in `docs/LEHREN.md` ist also weder bestätigt noch widerlegt.
- Beide Apps haben keine Store-Datei im Schema; das erklärt den Unterschied nicht. Meldungen von storekitd standen in keinem Protokoll.
- **Vergleichslauf 52258653616** (`claude/pruef-wortlaut2`, ec502f4675c3f040d1b6217ead351933049d47d2, App-Stand vor den Design-Punkten): nach dem normalen Lauf sieben Durchgänge der Kauf-Prüfung mit je einer Änderung: unverändert, Jahr P2W, beide P1W, beide P2W wie GainPlate, unverändert als Gegenprobe, frischer Simulator, lokal signiert. Dazu der Fehler, den der Kern verschluckt, und die Meldungen von storekitd. Auswertung: Schritt „Kauf-Vergleich“, letzte Zeilen; Protokolle als Download `kauf-protokolle`.
- **Lesart:** nur 2 und 4 grün = P1W; 3 und 4 grün = fehlendes Monatsangebot; 6 grün, 5 rot = Zustand des Simulators; nur 7 grün = fehlende Signatur; alles rot = Fehlertext der `KAUF-PROBE` und storekitd lesen.
- **App ohne Preise (am Quelltext gelesen, kein eigener Test):** Sie zeigt den Hinweis `plus.noPrices` und „Erneut versuchen“, der Kaufknopf ist gesperrt, es steht kein Preis da.

### Design-Punkte
| Punkt | Änderung | Test |
|---|---|---|
| E1 | Kein Fehler der Beispieldaten. Beim Öffnen an einer Stelle stand bis zum Rollen (0,3 s, auf langsamen Macs länger) der erste Satz groß. Jetzt sofort der richtige Absatz, dann rollen. Dass das Foto genau diesen Zwischenstand zeigt, ist erschlossen. | `testTranscriptFollowsTheSound` (Öffnen bei 05:45, zweimal 15 s vor) |
| E2 | Die App fragt nicht zu früh. Auslöser war das Foto `03-aufnahme-kein-platz` (echte Erkennung hinter nachgebautem Mikrofon); die Frage blieb über allen folgenden Bildern stehen. Im Fotomodus gibt es keine Systemfrage mehr. Falsch angefahrene Bilder: vermutlich zu früh ausgelöst; ein Vorhang deckt jetzt zu, bis die Ansicht ruhig ist. | `testPhotosNeverAskTheSystem`, `testFirstStartAsksOnlyAfterTheButton` |
| E3 | „Einstellungen öffnen“ groß, „Schließen“ als Text, „…“ weg | `testDeniedMicrophoneLeadsToSettings` erweitert |
| E4 | 20 pt zwischen den Gruppen, eine Preisaussage, nichts unter 13 pt, Pflichtangaben unverändert | nur am Foto |
| E5 | Kein Ausblenden mehr, Zeilen laufen unter die Leiste | nur am Foto |
| E6 | Je Frage ein Satz, „Fonotinta sendet nichts“ als eigene Aussage, graues Band weg; Unterbrochen: Knopf in fester Leiste | `testQuestionsAreShortAndSayNothingIsSent`; Leiste nur am Foto |
| E7 | Titel und Text gekürzt, volle Breite; ausführlich steht es im Gespräch | `testNotesAboveTheListStayShort` |

Geprüft: Schreibweise aller Swift-Dateien, `check_strings.py` in Ordnung, Linux 47 Tests ohne Fehler (nur Kernlogik). **Nicht gelaufen:** Bau und alle neuen Tests dieses Stands. Voller Fotolauf 52259733061 (`claude/pruef-wortlaut3`, cd8bc8c1ee769ca69fa4f608f4c76c750764d269) baut ihn, testet ihn aber nicht.

**Offen:** Kauf-Test beheben, dann ein Prüflauf für den neuen Stand. Fotos ansehen. Nicht gebaut: Knopf „Zur Abspielstelle“ nach eigenem Blättern und kürzerer leerer Start (Vorschläge der Prüfer, nicht im Auftrag). Beispielpreise auf den Fotos (4,99 € im Monat, Vorgabe des Kerns) und Store-Testdatei (6,99 €) sind verschieden, die echten Preise sind noch offen.
