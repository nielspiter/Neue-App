# Bewertung Rotstift-Rezepttest 29.11.2026 (Nr. 36)

Rezept `correction` aus hebc7k (Stand des Laufs 02:59 UTC), nur Testmodell gpt-5.4-mini, normale Bildschärfe (auto, 1280 px).
8 Auswertungen, 0,06 €. Die Genauigkeit hängt am Testmodell. Gemessen wird hier nur, ob Rezept und Antwortform tun, was sie sollen.

| Fall | Wahrheit | gefunden | falsche Treffer | weiteres | Urteil |
| --- | --- | --- | --- | --- | --- |
| ma-einmaleins | 2 Fehler | 2 | 0 | work_type closed | R |
| en-fehlerreich | 6 Fehler | 6 | 0 | Liste `text_review.corrections` vollständig | R |
| en-fehlerreich-2 (gleiches Foto) | 6 Fehler | 6 | 0 | dieselben 6 Korrekturen. Aber Bewertung je Satz anders: Lauf 1 „partly“ mit 0,5 Punkten, Lauf 2 „wrong“ mit 0 Punkten, dazu eine zusätzliche Aufgabe „Titel“ | T (Korrekturen stabil, Punkte nicht) |
| en-frage (mit Frage) | 6 Fehler | 6 | 0 | `answer` gefüllt und richtig (go → went, Vergangenheit). Je Satz „wrong“, aber 0,5 Punkte, das passt nicht zusammen | R (answer), Punkte-Widerspruch |
| de-aufsatz (ohne Klassenstufe) | 4 Fehler | **1** (riesich) | 0 | work_type open. Famiele, gesehn und gesprizt stehen schon im **abgeschriebenen** Text richtig, die KI „glättet“ beim Lesen | F |
| de-krakelig | 3 Fehler | 3 | 0 | liest „Hunt“ als „Huxt“, meldet es mit certainty „sure“ und legibility „good“ und **fragt nicht nach**. Die Korrektur Hund stimmt trotzdem | T |
| leer (leere linierte Seite) | nichts | – | 0 | is_schoolwork false, ehrlicher Hinweis | R |
| kochbuch (falsches Foto) | ablehnen | – | **10** | als Schularbeit angenommen: Rezept als „Abschrift“ bewertet, & → and und Ähnliches angestrichen | F |

## Für das Rezept

1. **Falsches Foto angenommen (kochbuch).** Ein gedruckter oder alter Text ohne Spuren eines Kindes (keine Aufgabe, keine
   Schülerhandschrift) muss abgelehnt werden. Vorschlag: Ist auf dem Blatt keine Aufgabenstellung und keine Kinderschrift zu sehen,
   dann is_schoolwork false.
2. **Abschreiben glättet Fehler (de-aufsatz).** `original_text` muss buchstabengetreu sein, auch mit falscher Schreibung. Ohne das
   findet die Liste die Fehler nicht. Vorschlag: „Copy every word exactly as written, including misspellings. Never correct while transcribing.“
   Das ist auch der Befund aus dem Modellvergleich vom 28.11.
3. **Nachfragen statt raten (de-krakelig):** greift nicht. Ein Wort, das anders gelesen wird als geschrieben („Huxt“), läuft als
   „sure“ durch. Vorschlag: Bei einer unsicheren Lesung certainty „check“ setzen und die Nachfrage auslösen, statt eine Korrektur zu behaupten.
4. **Punkte und Urteil uneinheitlich:** dasselbe Foto bekommt „partly“ mit 0,5 und „wrong“ mit 0, und „wrong“ steht mit 0,5 Punkten.
   Bei offenen Texten (work_type open) lieber keine Punkte je Satz vergeben oder eine feste Regel nennen (Fehler im Satz = partly).
5. Die Liste `text_review.corrections` ist bei gleichem Foto gleich (6 von 6 Paaren). Das Feld `answer` funktioniert.

Grenzen: künstliche Seiten mit Schreibschrift, jeder Fall einmal. Echte Fotos sind schwerer.
