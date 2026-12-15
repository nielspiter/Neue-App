# Blinde Bewertung: Monatsrest, Entwurfsrunde 2 (Paket v3)

Bitte unabhängig bewerten. Die Bilder stammen von verschiedenen Entwerfern; die Herkunft wird nicht genannt. Die Reihenfolge ist je Bildschirm
gemischt und sagt nichts über eine Empfehlung. Bewertet wird nur, was auf dem Bild zu sehen ist.

## Die App
Monatsrest ist ein Haushaltsbuch fürs iPhone ohne Bankzugang. Die wichtigste Zahl ist der **Monatsrest**: was vom Monat nach Fixkosten und
Ausgaben übrig ist, dazu „pro Tag noch“. Ausgaben kommen per Bon-Foto (eine KI liest Summe, Geschäft und Topf; der Nutzer bestätigt) oder werden
getippt. Töpfe sind Budgets je Kategorie, „Fix“ sind Fixkosten und Verträge. Buchungen bleiben auf dem iPhone; nur das Bon-Foto wird zum Lesen an einen Erkennungsdienst gesendet. Marktführer ist Finanzguru
(Petrol/Türkis, weiße runde Karten auf Grau, Logos im Kreis, Ring für Budgets).

## Bilder (390 × 844, Inhalt erfunden)
- `monat-1..6.jpg`: Start (Monat)
- `tippen-1..6.jpg`: Ausgabe tippen
- `bon-1..6.jpg`: Ergebnis nach dem Bon-Foto
- `buchungen-1..6.jpg`: Buchungen
- `toepfe-1..6.jpg`: Töpfe (Budgets)
- `fix-1..6.jpg`: Fixkosten und Verträge
- `profil-1..6.jpg`: Profil und Einstellungen
- `stil-A..G.jpg`: ein Start-Bildschirm in sieben Grundstilen (Farbe, Schrift, Ecken)

Zusammen 42 Bildschirmbilder und 7 Stilbilder. Die Bildschirmbilder sind nicht alle im selben Grundstil gezeigt. Bewerte bei den
Bildschirmbildern vor allem den Aufbau; der Grundstil wird getrennt über `stil-A..G` bewertet (Farbe/Schrift fließen aber in E mit ein).

## Regeln des Inhabers (bindend)
- Hell: Weiß oder kühles Hellgrau als Hintergrund. **Kein Beige, Creme, Papier, Sand.**
- **Keine Buch-Serifen**; moderne Grotesk mit feinen bis mittleren Strichen.
- Große, leichte Zahlen; feine Linien (1–1,5 px); viel Weißraum; klare Hierarchie.
- **Eine** frische Akzentfarbe, sparsam eingesetzt.
- Keine dunklen, schweren Bänder oder Knöpfe als Grundmotiv; keine klobigen Knöpfe, keine schweren Rahmen.
- **Kein Grün, Braun, Weinrot, Ocker, Oliv oder Terrakotta als Grundton**; kein Petrol/Türkis (Farbe des Marktführers).
- Kein KI-Look: keine gleich runden Schattenkarten überall, keine 2×2-Kacheln „Zahl + grauer Untertitel“, kein Symbol im farbigen Kreis vor
  jeder Zeile, keine Begrüßung, kein Ring als Hauptelement, keine Verläufe/Glas, keine Emoji, nicht jede Seite dieselbe Schablone.
- Klar anders als der Marktführer. Texte müssen in 8 Sprachen und mit großer Schrift funktionieren.

## Bewertung je Bild (je 1–5 Punkte)
| Kriterium | Faktor | Frage |
|---|---|---|
| A Hauptaufgabe schnell | 5 | Sieht/erledigt man das Wichtigste dieses Bildschirms sofort (Monatsrest sehen, Ausgabe erfassen, Bon bestätigen …)? |
| B Lesbar | 4 | Klare Hierarchie, gut lesbare Größen und Kontraste? |
| C Ehrlich | 3 | Stimmt die Rechnung, ist sie nachvollziehbar? KI-Ergebnis als zu prüfen erkennbar, Preise offen? |
| D Vertrauter Ablauf | 2 | Findet sich jemand ohne Erklärung zurecht? |
| E Eigenständig, leicht und modern, kein KI-Look | 4 | Wirkt es leicht und modern wie eine aktuelle Spitzen-App, klar anders als der Marktführer und nicht wie ein KI-Standardentwurf? Schwer/altbacken = höchstens 2. |
| F Baubar | 2 | In SwiftUI umsetzbar, 8 Sprachen, große Schrift, kleine iPhones? |

**Summe = 5·A + 4·B + 3·C + 2·D + 4·E + 2·F** (höchstens 100).

Bitte rechne die Beträge auf den Bildern nach (C): stimmen Summen, Reste, Tageswerte und Teilbeträge untereinander?

## Bitte zurückgeben
1. Je Bild: A · B · C · D · E · F · Summe · ein Satz Begründung.
2. Je Bildschirm **Platz 1 und Platz 2** (Dateiname) mit Begründung.
3. **Platz 1 Grundstil** (stil-A..G) mit Begründung; dazu je Stil ein Satz, ob er die Regeln oben erfüllt.
4. Für jeden Platz 1 die zwei Prüffragen mit Ja/Nein und einem Satz:
   „Wirkt das leicht und modern wie eine aktuelle Spitzen-App?“ und „Sieht das nach KI-Standarddesign aus?“
5. Verstöße gegen die Regeln (Bild + Regel), auch wenn ein Bild sonst gut ist.
