# GainPlate: Kosten je Foto und wie man sie senkt

Stand 2.12.2026. Test-Strang. Ohne neue bezahlte Aufrufe, nur aus vorhandenen Daten und dem Rezept-Text gerechnet.

## Kurz gesagt

- Gemessen: **0,64 Cent je Foto** (Lauf 46539962192, Terra, gainplate@5, 120 Aufrufe, 0,76 €).
- Die neue Anweisung gainplate@7 ist fast doppelt so lang. Ohne Gegenmaßnahme steigt der Preis auf schätzungsweise **0,8 Cent**.
- Der größte Hebel kostet nichts und gefährdet die Genauigkeit nicht: der **Zwischenspeicher** für die immer gleiche Anweisung. Damit sind etwa **0,45 bis 0,5 Cent** je Foto realistisch.
- Alles, was am Bild, an der Antwort oder am Nachdenken der KI spart, muss vorher gemessen werden.

## Woraus sich die 0,64 Cent zusammensetzen (Schätzung)

Je Aufruf wurde bisher nur die Summe gespeichert, nicht die Aufteilung. Seit Commit 937c5c99 speichert jeder Teller-Lauf die Aufteilung mit, ohne Mehrkosten. Bis dahin gilt diese Schätzung:

| Teil | Token je Foto (geschätzt) | Preis | Cent je Foto | Anteil |
| --- | --- | --- | --- | --- |
| Anweisung (Regeln, gemeinsame Regeln, Antwortformat), @5 | ca. 2.300 | 1 $ je Mio. | ca. 0,22 | 34 % |
| Bild (Testfoto 640×480, detail „auto“) | ca. 300–800 | 1 $ je Mio. | ca. 0,03–0,08 | 5–12 % |
| Sichtbare Antwort (JSON, im Mittel 1.100 Zeichen) | ca. 370 | 5 $ je Mio. | ca. 0,18 | 28 % |
| Rest: vermutlich verdecktes Nachdenken der KI | ca. 300–400 | 5 $ je Mio. | ca. 0,15–0,2 | 25–30 % |
| **Summe (gemessen)** | | | **0,64** | |

Hinweise:

- Anweisung @7: ca. 14.200 statt 7.600 Zeichen, also ca. 3.950 statt 2.300 Token. Das sind **+0,16 Cent** je Foto.
- Die App schickt echte Fotos mit 1.280 Pixeln, die Tests nur 640×480. Echte Fotos können je nach Abrechnungsart des Modells mehr Bild-Token kosten. Das wird erst ein Lauf mit Aufteilung zeigen.
- Gegen Rückfragen und „Ergänzen“ kostet die App nichts extra. Die Antwort auf die Rückfrage (Portion, Fett, Teller) rechnet die App selbst auf dem Gerät nach, es gibt keinen zweiten KI-Aufruf. „Ergänzen“ schickt kein neues Bild, sondern nur die frühere Zusammenfassung. Hebel (e) ist also schon umgesetzt.

## Zwischenspeicher-Rabatt

- Der Anbieter speichert lange, gleich beginnende Anweisungen automatisch zwischen und berechnet sie dann stark verbilligt (ab ca. 1.024 Token gleichem Anfang). Unsere Anweisung steht vorn und ist für alle Nutzer gleich, passt also.
- Unser Testskript hat den Rabatt bisher **nicht ausgewiesen** und rechnet ihn auch nicht ab. Die 0,64 Cent sind also eher zu hoch geschätzt. Ob der Rabatt wirklich greift, steht ab dem nächsten Lauf im Bericht („davon_zwischengespeichert“).
- In der echten App mit vielen Nutzern greift der Zwischenspeicher eher noch öfter als im Test.

## Hebel

| Hebel | Ersparnis je Foto | Gefahr für die Genauigkeit | Empfehlung |
| --- | --- | --- | --- |
| (a) Zwischenspeicher für die Anweisung (läuft automatisch; zusätzlich fester Speicher-Schlüssel je App im Proxy) | ca. 0,2 Cent (@5) bis 0,35 Cent (@7) | keine, die KI bekommt genau denselben Text | machen, kostenlos; beim nächsten Lauf prüfen, ob „zwischengespeichert“ über 0 liegt |
| (b) Kürzere Anweisung (@7 wieder Richtung @5-Länge) | ohne Zwischenspeicher ca. 0,15 Cent, mit Zwischenspeicher nur ca. 0,02 Cent | ja, die neuen Regeln sollen gerade die kleinen Portionen retten | erst nach (a) entscheiden; lohnt mit Zwischenspeicher kaum |
| (c) Knappere Antwort (kürzere Begründung, Tipp, Hinweis) | ca. 0,03–0,05 Cent | gering für die Zahl, aber Begründung und Tipp sind sichtbarer Wert der App | nicht empfehlen, der Nutzen ist zu klein |
| (d) Kleineres Bild oder detail „low“ | ca. 0,05–0,1 Cent | ja, Portionen sind auf groben Bildern schwerer zu schätzen | müsste gemessen werden: 20 Teller × 3 mit Terra, ca. 0,40 € |
| (e) Rückfrage ohne neues Bild | 0, schon so gebaut | keine | erledigt |
| (f) Weniger Nachdenken der KI (Denkaufwand „niedrig“) | bis ca. 0,15 Cent | ja, möglich | müsste gemessen werden, ca. 0,40 €; erst sinnvoll, wenn der nächste Lauf die Denk-Token zeigt |
| (g) Günstigeres Modell (gpt-5.4-mini) | ca. 20 % | ja; Niels hat sich für Terra entschieden | nur auf Niels' Wunsch |

## Nächster Schritt ohne Mehrkosten

Der ohnehin geplante Wertungslauf (gainplate@7, 20 Teller × 3) zeigt jetzt die echte Aufteilung: Eingabe, davon zwischengespeichert, Ausgabe, davon Nachdenken. Danach steht hier statt der Schätzung die gemessene Zahl, und es ist klar, ob (f) einen eigenen Messlauf lohnt.
