# Bewertung Rotstift Rezepttest 3 (29.11., Rezept sdktc6 bfdaeafc, Prüfliste deutsche Kindertexte)

Nur Testmodell gpt-5.4-mini (Nr. 36), 4 Fälle × 2 Durchgänge = 8 Auswertungen, 0,05 €, 3,3–4,8 s je Auswertung (direkt am Vermittler, ohne Hochladen aus der App).
Güte gilt für das Testmodell, nicht für das spätere Modell.

| Fall | Soll | Ergebnis (beide Durchgänge gleich) | Urteil |
| --- | --- | --- | --- |
| de-aufsatz | 4 Rechtschreibfehler | **2 von 4** (Famiele, riesich). gesehn und gesprizt fehlen | teilweise, besser als vorher (1 von 4) |
| de-krakelig | 3 Fehler | 3 von 3 (Huxt, fil, schpielen) | richtig; Aufteilung in Aufgaben schwankt (4 gegen 2 Zeilen) |
| en-fehlerreich | 6 Fehler, keine falschen | 6 von 6, **keine falschen Treffer** | richtig, stabil |
| ma-einmaleins | 2 falsch von 6 | 2 von 2 gefunden, 4 richtig bestätigt | richtig, stabil |

## Warum der Aufsatz bei 2 von 4 bleibt

Die zwei fehlenden Fehler sind kein Prüf-, sondern ein Lesefehler: Schon die Abschrift (`original_text`) enthält „gesehen“ und „gespritzt“ richtig geschrieben. Das Modell glättet beim Lesen, die Prüfliste sieht danach nichts Falsches mehr. Mehr Prüfliste hilft hier nicht; bekannte Grenze des Testmodells (wie Lauf 1 und 2).

## Achtung Messfehler

Die Prüfliste im Rezept nennt als Beispiele genau die Wörter dieses Testfalls („Famiele“, „gesehn“, „gesprizt“). Damit misst der Fall das Rezept zu gut. Vorschlag: Beispiele durch andere Wörter ersetzen (z. B. „Fahrad“, „imer“, „Kazte“) oder ein neuer Aufsatz-Fall mit anderen Wörtern. Bis dahin gilt „2 von 4“ als Obergrenze.

## Vorschläge

1. Beispielwörter aus der Prüfliste austauschen (siehe oben).
2. Glätten beim Lesen: im Rezept verlangen, dass `original_text` erst Wort für Wort mit Zweifel an jedem langen Wort abgeschrieben wird, und bei Handschrift unsichere Wörter als `reading_note` markieren. Ob das beim Testmodell hilft, zeigt ein Lauf mit 2 Auswertungen.
3. Der Hinweis „Bei Handschrift kann die KI einzelne Fehler übersehen“ bleibt nötig.
