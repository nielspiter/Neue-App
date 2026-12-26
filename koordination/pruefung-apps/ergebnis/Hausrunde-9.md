# Hausrunde (Lapio), Runde 9
Zweig `claude/laufen-leitbild` (Commits unten). Kern `Packages` unverändert. Pfade ab `Apps/Hausrunde/`. Tests in `Tests/Runde10Tests.swift` (14 neu), wo nicht anders genannt.

| Punkt | Stand | Beleg |
|---|---|---|
| V1 Wartezeit auf das GPS | umgesetzt | `Track/RouteBook.swift` `compareSplits`: beide Läufe zählen ab „Start“. Nachgerechnet, erster Ort nach 12 s: vorher −2 −2 −3 −2 −2 **+11**, jetzt **+10** −2 −3 −2 −2 −1. `testWartezeitStehtImErstenKilometer` (heute und Bestzeit) |
| V2 Start und Ziel | umgesetzt | `Track/RouteFit.swift` `atEnds`: Satz ab 30 m, Wertung unverändert. 3 Tests |
| V3 Falscher Grund | umgesetzt, anderer Wortlaut | „Ein Stück der Runde fehlt, …“ statt „Etwas kürzer als sonst“: stimmt auch, wenn das GPS den Lauf länger misst. Umweg entsprechend. `Runde8Tests` berichtigt |
| V4 Summe der Kilometer | umgesetzt | `SummaryView.swift` `makeLook`: Gesamtzeit immer übergeben, auch ohne Plus. `testKilometerErgebenImmerDieGesamtzeit` |
| V5 Ringe fehlen | umgesetzt | `Rings.swift` `RingStore.deliver`. Test bricht die Aufgabe ab und ruft sie erneut auf |
| V6 „Runden“ rechnet doppelt | umgesetzt | `RoutesView.entries`, einmal je Aufbau. 2 Tests (Ergebnis, 1.000 Einheiten) |
| Größte Schrift (2 Prüfer) | umgesetzt | Bilder 15, k15, s15: Name, Länge und Läufe, „zuletzt +36 s“ rot; Rad und Gehen fest unter „Lauf starten“ |
| Kilometer 6 (2 Prüfer) | umgesetzt | Bilder 6, k6, s6, 17, 24: genau ein dickes Stück, Zahl in der Mitte ihres Kilometers, Querstrich an jeder Grenze; der Ring nach dem Speichern ebenso (6c) |
| Werte im Lauf (3 Prüfer) | umgesetzt | Bilder 5, 5b, 5e, 12: 46 pt (klein 40, 320 pt 36), Beschriftung 17 pt dunkler, keine Trennstriche. Über einer Stunde 25–34 pt, damit es passt |
| Lupe verdeckt die Runde (s16) | umgesetzt | kleiner, Namen darunter |
| Ring wird gezogen (3 Prüfer) | teilweise | Bewegung gab es schon; jetzt 1,2 s mit Punkt an der Spitze, Bild 6i. Alter Bestzeitring ist von Anfang an grau, Tippen nur am Ende |
| Weitere Runden mit Form; Zielfrage; 60 Läufe (je 2) | umgesetzt | Bilder 4, 2, 30, 7c: Form und Überschrift, hohe Zeilen mit Preis unten, feine Linien statt grauer Fläche, Liste höchstens 6 Ringe |

**V2 nachgerechnet** (150 Läufe je Fall, Rundwege 3 und 5 km, hin und zurück, A nach B; rund 30 s): Die Regel, was als ganze Runde zählt, ist nicht verändert, ehrliche Läufe fallen also nicht häufiger heraus (4 m: 100 %, 8 m: 99–100 % ganz). Der Satz kommt bei 60 m Fehlen zu 100 % (4 m) und 95–100 % (8 m), bei ehrlichen Läufen zu 0 % (4 m) und 2–6 % (8 m).
Zwei Abweichungen von der vorgeschlagenen Lösung: Wer an einer Straßenecke startet und versetzt startet und endet, bekam den Satz dort zu 93–100 % zu Unrecht (jetzt 0–3 %). Und Weg vor dem ersten GPS-Ort zählt nicht als fehlend, weil die Uhr schon lief.

**Weggelassen** (nur ein Prüfer): „Dein 5. Ring“, Ring-Bilder oder Laufzahl statt Pfeil bei der Zielfrage, Titelgröße 34 pt, Teilen-Bild ohne Zahlen.

**Commits:** aff4f526e, 5265859cd (nur Test und Sichtbarkeit), c5caf600d, 796ca082b (Verlauf-Zeile zurückgenommen), bea9cf02e (Fotos).

| Lauf | Ergebnis |
|---|---|
| 1: CI 51858582573, Fotos 51858588746 (189) | App gebaut, Testcode ließ sich nicht übersetzen (ein alter Test rief eine geänderte Funktion); Fotos vollständig |
| 2: CI 51861272091 | 139 Tests, 0 Fehler |
| 3: CI 51878811119, Fotos 51878817330 (27) | 139 Tests, 0 Fehler; nur größte Schrift und Gegenproben neu |

Fotosatz: 189 = 63 Bilder je 402, 375 und 320 pt; 166 aus Lauf 1, 23 aus Lauf 3. Alle angesehen.
**Geänderte alte Tests:** neue Maße (Strichstärken, Listenringe, feine Linien), V3-Wortlaut, neue Aufrufe. Keiner entfernt.
**Reste:** „Rheinuferpromena-de“ auf 375 pt (Trennung von iOS). Größte Schrift auf 375/320 pt: Zeichnung der Auswertung erst beim Rollen ganz zu sehen; bei „Noch nicht gespeichert“ auf 320 pt ist der Satz darüber angeschnitten. 320 pt: „November / 2026“ in zwei Zeilen.
**Nicht geprüft:** echtes iPhone, GPS, Apple Watch, VoiceOver im Betrieb, Reiterwechsel am Gerät, die Ringbewegung selbst (nur Standbild), Übersetzungen durch Muttersprachler. Der letzte Programmstand (eine Zeile im Verlauf auf den Stand von Lauf 2 zurück) lief nicht noch einmal durch die CI.
