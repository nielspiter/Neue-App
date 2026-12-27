# Schaltpult (Zapuno) – Ergebnis 16
- Zweig `claude/fernbedienung-leitbild`, Stand dieses Laufs **9ec2935df** (Vorgänger 318be945a). Kern und Proxy nicht geändert. Fortgesetzt in `Schaltpult-17.md`.
- **Tests** (`pruef-schaltpult17`, 95e753e0d): Lauf 52128942113 grün im ersten Anlauf, **236 Tests, 0 Fehler, 1 übersprungen**. Intel-Mac. Kern-Tests liefen nicht mit.
- **Fotos:** Lauf 52134543583 **nicht fertig geworden.** Bei Foto 43 blieb der Simulator ohne Meldung hängen, nach 150 Minuten kam der Abbruch. 40 Bilder haben sich gegenüber dem alten Satz geändert und sind angesehen. Auf den App-Zweig kommen sie nicht, damit alt und neu nicht gemischt sind.
- Die Nachprüfung dieses Stands fand A1 bis A3, siehe `Schaltpult-17.md`.

T = Test, F = Foto aus dem Teillauf angesehen, Q = am Quelltext gegengelesen.

| Punkt | Stand | Beleg |
|---|---|---|
| **Z1** „Passt nicht“ ohne Beleg | umgesetzt, Rest in A1 | Philips ohne Android erst ab Baujahr 2016 mit Beleg fürs Jahr „Passt nicht“, sonst „Noch nicht sicher“ mit Suche. Hisense immer „Noch nicht sicher“. T `testUrteilNurWennGelesen`, F 30o, 30p, 30q |
| **Z2** „Passt“ nur mit Modell | umgesetzt | Modell vom Schild oder aus dem Menü nötig. T derselbe |
| **Z3** Pause bleibt nach „Start“ stehen | umgesetzt | „Start“ beendet, einzelne Ziffern nicht (PIN eines Profils), Lieblingssender schon. T `testPauseSolangeEineAppLaeuft` |
| **Z4** Name hinkt einen Sender nach | umgesetzt, Rest in A2 | Neue Regel ohne Netz und Uhr: `Sources/TV/StationTrail.swift`. T `testLangsamerFernseherHinktNieEinenSenderNach` mit 3.000 Zufallsfolgen |
| **Z5** Hinweis auf dem kleinen iPhone ohne Verbindung | umgesetzt | T `testHinweisAuchOhneVerbindung`; Foto 84c noch nicht aufgenommen |
| **Z6** widersprüchlicher Satz unter gelesener Marke | umgesetzt | Suche nach allem statt „Marke nicht zu lesen“. T |
| **Z7, Z8** LG mit geschlossener Leitung, Test dazu | umgesetzt | Die Frage nach dem Sender baut keine Leitung auf. T `testFrageBautKeineLeitungAuf` |
| Doppelte Fotonummer 92d | umgesetzt | Heißt jetzt 92e; die Liste einmal ganz auf doppelte Nummern durchgesehen, keine weitere |
| Foto 03 (Apps) | umgesetzt | F 03: ganz eingeblendet |

## Z4 gegen Lauf 14
Eigener Nachbau, 300 Folgen je Zelle, Verzögerung 0,1 bis 5 s. Gezählt sind richtig gezeigte, falsch gezeigte und falsch gemerkte Namen:

| | Lauf 14 | Lauf 15 | Lauf 16 |
|---|---|---|---|
| nur Zapuno | 81.629 / 9.736 / 9.112 | 80.648 / 12.304 / 11.291 | 78.012 / **0 / 0** |
| dazwischen alte Fernbedienung | 14.940 / 6.043 / 2.711 | 15.405 / 3.167 / 1.453 | 14.291 / 1.617 / 366 |

**Nicht überall besser:** Es erscheinen etwa 4 % weniger richtige Namen als in Lauf 14, vor allem bei Fernsehern, die erst nach 0,5 s antworten; dann steht nur „Sender vor“. In 4 von 27 Fällen mit alter Fernbedienung kommen etwas mehr falsche Namen als in Lauf 14 (z. B. 48 statt 23 von 2.400). Zapuno kann diesen fremden Druck nicht erkennen.

## Geänderte Tests
- `LoeschenTests`: `saphi` und `vidaa` stehen nicht mehr in der Liste „immer Passt nicht“. Nachvollzogen: Das Rezept (`proxy/src/recipes/schaltpult.ts`) lässt den Dienst beide allein aus der Marke schließen, und `guide.philips.2` sagt selbst, dass es erst ab etwa 2016 nicht geht. Dafür sind die Fälle jetzt einzeln geprüft.
- „Nur Marke gelesen“ ist nicht mehr „Passt“ (Z2).

## Nicht geprüft
Echte Fernseher, echte KI-Auswertung, VoiceOver, Wischgesten, echter Kauf.
