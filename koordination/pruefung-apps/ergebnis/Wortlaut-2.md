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
