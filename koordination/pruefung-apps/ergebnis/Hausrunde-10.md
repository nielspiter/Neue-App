# Hausrunde (Lapio), Runde 10
Zweig `claude/laufen-leitbild`, Programmstand 2f85816a2, Kopf 226c16124 (danach nur Fotos). Kern `Packages` unverändert. Pfade ab `Apps/Hausrunde/`. Neue Tests in `Tests/Runde11Tests.swift` (10).

**Endstand:** CI 51968411742 grün, 149 Tests, 0 Fehler, auf genau diesem Programmstand (Prüfstand afd4628bb).
Der rote Test aus Lauf 3 fand einen echten Fehler: In einer engen Biegung nach innen bekam der genannte Kilometer einer offenen Strecke kein Stück auf dem Ring. Die erste Behebung (e885bdc93) war nur in Python gerechnet und noch unvollständig: Mit echtem Swift unter Linux (`bau/r10lin.py`, 18 Testfunktionen, zuletzt 0 Fehler) zeigte derselbe Test an einer Außenecke zwei Stücke statt einem. Beides behoben in `RingMath.swift` (`colored`, `closest`), kein Test geändert.

| Punkt | Stand | Beleg |
|---|---|---|
| W1 Kilometer 1 | umgesetzt, Test grün | `RouteBook.headStart`, `compareSplits`; unterwegs `Recorder.gap`, `bestDistance` |
| W2 Bestzeit mit fehlendem Stück | umgesetzt, Test grün | Satz in Auswertung, „Heute“ und „Eine Runde“; Knopf „Nicht als Bestzeit werten“, zurück mit „Doch als ganze Runde werten“. Nicht in Liste „Runden“ und „Verlauf“ (kein Platz). Satz: Bild 6l; Knopf ohne Foto |
| W3 Referenz mit spätem GPS | umgesetzt, Test grün | `RouteFit.atEnds`, auch andersherum |
| Text unter der Uhrzeit | umgesetzt | ein Baustein `hrPage` für Heute, Runden, eine Runde, Verlauf, Ich, Bestleistungen. Bilder 4b, 8c, 9b hell; 9d, 7f dunkel |
| Speicherfehler größte Schrift | umgesetzt | 17c, k17c: Fehler oben, Satz ganz. s17c (320 pt): Fehler oben und ganz, der Satz darunter läuft weich aus |
| Offene Strecke | umgesetzt, Test grün | 6h, s6h, 6j, k6j: Farbe auf dem Ring in Laufrichtung links (ruhiger), „km 1“ daneben, Legende einzeilig, „dieses Mal“ weg. Portugiesisch auf 320 pt bleibt zweizeilig (s38) |
| „Rheinuferpromena-de“ | umgesetzt, Test grün | k7c einzeilig; 320 pt „Rheinuferpro-menade“ |
| Lauf ohne Plus | umgesetzt | 5d, k5d, s5d: Strecke, „Du“, Hinweis einzeilig |
| Liste und „Heute“ | umgesetzt, Test grün | 7, 4: letzter Lauf in Tinte, dieselben Zeichen auf „Heute“ |

**W1 nachgerechnet** (`bau/r10w1.py`, `r10w2.py`, `r10w3.py`): Die Lösung der Prüfung stimmt nur, wenn beide am selben Ort starten. Wer 60 m versetzt auf dem Ring startet, bekäme rund 18 s, die niemand verlor. Darum zählt der Ortsunterschied nur so weit, wie er sich vor dem ersten GPS-Ort laufen ließ. Passen die Starts nicht zusammen, oder liegen beim Rundweg die Ziele über 30 m auseinander, steht bei km 1 keine Zahl, sondern „Ohne Vergleich: Kilometer 1. …“.
Falltabelle als Test: gestanden, gelaufen, gegangen für beide Läufe, 0 bis 60 s, drei Formen: jeder Kilometer höchstens 2 s neben dem wahren Unterschied. Der falsche alte Test ist umgestellt.
Mit Streuung (60 Läufe je Fall, alle gelaufen) nennt der Satz km 1 bei 12 s Verzug heute in 1–6 % (4 m) und 8–20 % (8 m), vorher 100 % und 70–81 %. „Ohne Vergleich“ bei gleichem Lauf: 0 % (4 m), höchstens 6 % (8 m).

| Lauf | Ergebnis |
|---|---|
| 1: CI 51914263077, Fotos 51914275235 (207) | App gebaut, Testcode nicht (alter Test rief entfernte Funktion); Fotos vollständig |
| 2: CI 51933646728, Fotos 51933659161 (12) | 149 Tests, 1 rot (Name „km 2“ in der Biegung) |
| 3: CI 51944946626 | 149 Tests, 1 rot (siehe oben) |
| 4: CI 51968411742, Fotos 51968427660 (15) | **149 Tests, 0 Fehler**; Fotos vollständig, Teil 2 brauchte einen zweiten Versuch (Mac verlor die Verbindung) |

**Fotos:** 210 = 70 Bilder je 402, 375 und 320 pt, alle angesehen: 192 aus Lauf 1, 4 aus Lauf 2 (6h, dreimal 7f), 14 vom Endstand. Neu: 6k „Ohne Vergleich: Kilometer 1“, 6l Bestzeit mit fehlendem Stück (Schalter `-shotLate`, `-shotShort`). 6h bleibt aus Lauf 2, weil sich das Blatt in Lauf 4 noch bewegte.
**Geänderte alte Tests:** Wartezeit (W1), Farben der offenen Strecke, Maße der Listenringe, ein Aufruf der entfernten Funktion. Keiner entfernt.
**Reste:** Start 30 m versetzt und zugleich spätes GPS: km 1 kann noch rund 7 s zeigen, nicht sicher erkennbar. Bei 8 m Streuung färben sich bei gleichem Lauf weiter einzelne Kilometer über die feste Schwelle von 3 s (alt, nicht geändert). Auf 320 pt wird ein sehr langer Name in „Runden“ gekürzt (alt).
**Weggelassen** (nur ein Prüfer): Monatsliste mit Ringen, Ring antippen, neue Bestzeit mit zwei Ringen, Plan mit Zeichnungen.
**Nicht geprüft:** echtes iPhone und GPS (auch: wie genau der erste Ort ist), VoiceOver im Betrieb, Knopf „Nicht als Bestzeit werten“ im Bild, Pause ohne Plus im Bild, Übersetzungen durch Muttersprachler.
