# Schaltpult (Zapuno) – Ergebnis 17
- Zweig `claude/fernbedienung-leitbild`, Stand **ab7f2fd91** (Vorgänger 9ec2935df). Kern und Proxy nicht geändert.
- **Kein grüner Lauf.** Zwei Runden auf `pruef-schaltpult18`, beide rot mit je einem anderen Test. Danach habe ich wie beauftragt aufgehört.
  - Runde 1, Lauf 52159835765 (Stand 25f694bf9): 237 Tests, 1 Fehler, 1 übersprungen. Rot: `testSamsungSchweigtErstNurLangsam`.
  - Runde 2, Lauf 52165327803 (Stand 811916604): 237 Tests, 1 Fehler, 1 übersprungen. Rot: `testZeigtGemeldeteSender`. Der Test aus Runde 1 war grün.
  - Der heutige Stand ab7f2fd91 ändert gegenüber Runde 2 nur die Testdatei `ErlaubnisTests.swift` und **ist nicht gebaut und nicht getestet.**
- **Keine neuen Fotos.** Der Fotolauf startet erst nach Grün. Der Fotosatz auf dem App-Zweig ist der alte.
- Intel-Mac. Kern-Tests liefen nicht mit.

T = Test (in Runde 2 grün), Q = nur am Quelltext, F = Foto aus dem Teillauf zu Lauf 16.

| Punkt | Stand | Beleg |
|---|---|---|
| **A1** „Passt nicht“ ohne Beleg | umgesetzt | Nur noch mit Modell vom Schild oder aus dem Menü und ohne Widerspruch zwischen System und Steuerung. Sonst „Noch nicht sicher“ mit Suche nach der gelesenen Marke, auch bei `netcast`, `fire_tv`, `none` (`searchBrand`). T `testUrteilNurWennGelesen` |
| **A2** falscher Name nach Lieblingssender, OK, Pause | umgesetzt | Andere Tasten bleiben als offener Druck in der Regel; nur ein anderer Fernseher setzt ganz zurück. T `testLangsamerFernseherHinktNieEinenSenderNach`, jetzt auch mit Lieblingssender, OK und Pause |
| **A3** Samsung vor 2016 | umgesetzt | „Noch nicht sicher“ mit Suche nach Samsung; ohne Baujahr weiter „Passt“. T `testUrteilNurWennGelesen` |
| Datei-Zeitstempel | umgesetzt | `PrivacyInfo.xcprivacy` mit C617.1, in `STORE.md` festgehalten. T `testDatenblattNenntDateiZeitstempel` |
| Foto „Noch nicht sicher“ bei gelesener Marke | vorbereitet | 30u (Panasonic) steht in der Liste, noch nicht aufgenommen |
| Urteil auf kleinem iPhone mit größter Schrift halb verdeckt (30s, 30t) | umgesetzt, kein Bild | Das Foto steht dort jetzt unter der Antwort. Die Auswahl prüft ein T, die Ansicht nicht |
| Fotolauf bleibt hängen | umgesetzt, nicht am Mac | Jeder Aufruf an den Simulator hat eine Frist (60 s). Danach startet er neu und nimmt das Foto noch einmal auf; hängt er zweimal, fehlt das Foto und das Protokoll sagt es. Hier mit einem nachgebauten Hänger geprüft |

## Die zwei roten Tests
- **Samsung:** Der Test nutzte eine echte Leitung zu einem nachgebauten Fernseher. Der zweite Aufbau meldete „nicht erreichbar“ statt „neu koppeln“, vermutlich weil der Mac länger als die erlaubten 2,5 s stockte. Der Test hat jetzt eine nachgebaute Leitung ohne Netz; die Erwartung ist unverändert. Dafür nimmt `SamsungClient` die Leitung wie `LGClient` von außen an; in der App ist es dieselbe wie bisher.
- **Senderwechsel:** Der nachgebaute Fernseher gab eine feste Liste von Antworten aus. War beim zweiten Druck noch eine Nachfrage vom ersten unterwegs, verschob sich die Liste um eine, und der Test wartete vergeblich. Das ist am Quelltext hergeleitet, nicht nachgestellt. Der Fernseher im Test nennt jetzt immer den Sender, der läuft; dieselbe Schwäche in `testSchnellesZappen` ist mit behoben. Erwartungen unverändert.

## A2 in Zahlen
Eigener Nachbau in Python, je 20.000 Zufallsfolgen mit 8 Schritten, Verzögerung 0,1 bis 5,9 s: richtige und falsche Paare zusammen / Folgen mit einem falschen Namen.

| Ablauf | Lauf 16 | Lauf 17 |
|---|---|---|
| nur „Sender vor“ | 15.298 / 0 | 15.298 / 0 |
| mit Lieblingssendern | 19.555 / 5.491 | 7.757 / **0** |
| mit OK | 14.736 / 1.823 | 8.398 / **0** |
| mit Pause | 14.731 / 11.103 | 13.147 / **0** |

**Preis:** Kurz nach einem Lieblingssender oder OK steht öfter nur „Sender vor“. Nicht enthalten sind Fernseher mit schwankender Verzögerung und Umschalten mit der alten Fernbedienung.

## Geänderte Testerwartungen
- `LoeschenTests`: `webos` mit „unlikely“ ist jetzt `.unsure` statt `.no`. Das System steuert Zapuno, die Auskunft widerspricht sich also. Ebenso `none` mit „likely“.
- Dort verlangte der Test auch, dass bei unsicherem `netcast`, `fire_tv`, `none` keine Marke gesucht wird. Jetzt wird nach der gelesenen Marke gesucht, sonst fehlte der nächste Schritt.

## Offen
- Ein grüner Lauf für ab7f2fd91, danach der volle Fotosatz (224 Fotos, etwa zwei Stunden) und das Ansehen: vor allem 30s, 30t, 30u, 84c, 92e, 87, 87a.
- Auf dem kleinen iPhone fehlt bei leerer Tafel weiter der Satz „Kreis antippen und Sender eintragen“, weil der Platz fehlt. Die Kreise sagen selbst „Sender wählen“.

## Nicht geprüft
Echte Fernseher, echte KI-Auswertung, VoiceOver, Wischgesten, echter Kauf.
