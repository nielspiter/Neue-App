# Schaltpult (Zapuno) – Ergebnis 13
- Zweig `claude/fernbedienung-leitbild`, Kopf **5fa0e713a**. Programmstand **fde0d8a85**, danach nur Fotos. Kern und Proxy nicht geändert.
- **Lauf 1** (Prüfstand ffc29d394, Stand 26c7637f3): Tests 51949943726 (217, 0 Fehler), Fotos 51950097344 (voller Satz, 207). **Lauf 2** (1dca742a5, Stand fde0d8a85): Tests 52002856783 (**218 Tests, 0 Fehler, 1 übersprungen**; welcher, zeigt das gekürzte Protokoll nicht), Fotos 52003032753 (nur 55a, 81, 82, 85, 86). Alle im ersten Anlauf grün, Intel-Macs.
- Fotosatz gemischt: 55a, 81*, 82*, 85*, 86* aus Lauf 2, der Rest aus Lauf 1. Lauf 2 änderte nur Zeilen mit zu langen Wörtern, die Suchseite bei größter Schrift und die untere Reihe auf 320 × 568. Angesehen: alle 87 geänderten oder neuen aus Lauf 1 und alle 12 geänderten aus Lauf 2.

T = Test, F = Foto, Q = nur am Quelltext.

| Punkt | Stand | Beleg |
|---|---|---|
| **1 W1** Wer gefragt wird | umgesetzt, **nicht am Gerät geprüft** | TN3179 ganz gelesen. Ausgenommen sind DNS-Server, Proxy im eigenen Netz und Web-Ansichten. Prüfen, Pult, Verbinden, Adresse: Leitung zum Fernseher selbst (Adresse von Hand: Anschluss 80). Suche: ihre eigenen Leitungen schreiben mit (`SearchLines`). T `testFalltabelle` (alle bisherigen Fälle an vier Zielen), `testLeitungenDerSuche` |
| **1 W1** Router | umgesetzt | .1, .254, Gateway und Proxy beweisen nie „erlaubt“ (`HomeNet.proves`). Steht der Fernseher selbst dort, zählen Nachbarn mit. Eine gesperrte Leitung wiegt mehr als jede offene; „abgelehnt“ weiter erst nach 2 s. T `testRouterBeweistNichts` (Router offen, stumm, allein im Netz, Fernseher auf .1), `testWerDieErlaubnisBeweist` |
| **1 W1** Hinweis | umgesetzt | „Nichts gefunden“ nennt die Erlaubnis, wenn kein Gerät sie bewiesen hat, mit „Einstellungen öffnen“; nach der Rückkehr sucht es von selbst. T `testHinweisFuehrtInDieEinstellungen`, F 26d, 67b, 85e, 85f |
| **2 W2** Senderwechsel | umgesetzt, nicht an echten Geräten | Name erst nach zwei gleichen Antworten, spätere Änderung wird berichtigt; unter 2,5 s Abstand nur gemerkt; ohne neuen Namen unbekannt; verfällt nach 30 s. T `testSchnellesZappen`, `testLangsamerFernseher`, `testMitDerAltenFernbedienungUmgeschaltet` |
| **2 W3** LG-Recht | umgesetzt, nicht an echten Geräten | Nur bei neuer Kopplung, je Gerät gemerkt. Alter Schlüssel: alte Liste, keine Frage. Lehnt er nur die Sender-Frage ab: bleibt verbunden, wird nicht wiederholt. T `testSenderRechtNurBeiNeuerKopplung` |
| **3 Beispiel** | umgesetzt | „Beispiel. So sieht ein Ergebnis aus.“, ohne Urteil und Stufe. T `testEigenesFotoWirdNieZumBeispiel`, F 11, 31, 55b |
| **4 Größte Schrift** | umgesetzt | Geräte F 55, 55a; Tasten F 86c, 86e; Bezahlseite F 53, 87, 87a; Anleitung F 85c; „Ich“ F 58, 86b. T `Runde13MasseTests`, `testPreiseBedingungenUndDerErsteVorteil`, `testUntereReiheGleichGross` in 8 Sprachen |
| **5 Wischfläche** | umgesetzt | OK-Scheibe wie auf dem Pult (320 pt: kleiner), VoiceOver-Hinweis bleibt. T Maße, F 13, 57, 86, 93b. Wischen von der Scheibe aus: nur Q (sie fängt keinen Finger ab) |
| **6 Wörter** | umgesetzt | „Große Tasten“ überall, auf 320 pt zweizeilig, alle Zeichen über dem Wort. „3 Typenschild-Fotos gratis“, dann „Noch 2 …“. T `testUntereReiheDesPults`, `testFeldAufIch`, F 01, 14, 81, 81c |

## Zu wissen
- **Beispielseite, wann echte Nutzer sie sahen:** nie, wenn die Adresse des Auswertungsdienstes eingebaut ist. Fehlt sie (etwa TestFlight ohne Adresse), bekam bisher **jedes eigene Foto** den Beispiel-LG als Ergebnis und verbrauchte eine Gratis-Prüfung. Jetzt steht dort „Zurzeit nicht möglich … Es wurde nicht verschickt.“, es kostet nichts, und das Beispiel kommt nur auf Wunsch (F 11a).
- Den DNS-Server habe ich nicht ermittelt; ich kenne dafür keinen einfachen offiziellen Weg. Liegt er nicht auf dem Router (z. B. eigener Filter), fängt das die Regel „eine gesperrte Leitung genügt“ ab.
- Der Hinweis erscheint auch bei erteilter Erlaubnis, wenn kein anderes Gerät antwortet; darum steht dort „vielleicht“.
- Folge von W2: Wer nach über 30 s Pause umschaltet, sieht die Bewegung nur, wenn der Fernseher zuerst noch den alten Namen nennt.
- 320 × 568 bei größter Schrift: „Einstellungen öffnen“ unter dem Hinweis steht halb im Ausblenden (F 85f), der Satz ist ganz zu lesen.

## Bewusst weggelassen
Scheibe folgt dem Finger (P1 D3), Fernseher in der Wischfläche (P2 D4), fliegender App-Name (P3 D5): laut Auftrag keine neue Bewegung, kein neues Zeichen.

## Tests
202 → 218: 16 neue, keiner entfernt. Geändert: Preis-Test ersetzt (jetzt strenger, alle Sprachen und Geräte); Tastenreihe erlaubt zwei Reihen, verlangt dafür 10 pt Luft; `testFotoWirdAusgewertetUndGezaehlt` läuft über einen nachgebauten Dienst; Senderwechsel-Tests stellen die 2,5-s-Regel aus, wo sie nicht geprüft wird. Texte: 12 neue Schlüssel, 3 entfallen, 2 neu gefasst, 8 Sprachen, „Übersetzungen OK“.

## Nicht geprüft
Echte iOS-Erlaubnis (der Simulator kennt sie nicht; wichtigster Gerätetest: ablehnen, mit Router auf .1), echte Fernseher, VoiceOver, Wischgesten, Menü mit der Modellnummer (kein Foto), echter Kauf. Übersetzungen nicht von Muttersprachlern gelesen. Ob die Prüfer jetzt 9 geben, ist offen.

Fotos: `/tmp/claude-0/s/817574311366/scratchpad/bau/sp13/l2/`
