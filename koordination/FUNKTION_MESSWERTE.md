# Funktion: messbare Kriterien je App (Inhaber, 28.12.2026)
Auftrag: Funktionen parallel zum Design verbessern, ohne Rückfragen, bis zum messbar besten Ergebnis. Bestehendes Design bleibt; Entwürfe sind zusätzliche Varianten.
Ergänzt `pruefung-apps/ABLAUF.md` (dort: Ist jede vorhandene Funktion richtig?). Hier zusätzlich: Ist alles Nötige da und kommt man schnell ans Ziel?

| Nr. | Kriterium | Messung | Ziel |
|---|---|---|---|
| F1 | Vollständig | Anteil der **Kernfunktionen** des Marktführers (von mindestens einem Drittel der Nutzer gebraucht), die wirklich gehen | 100 % |
| F2 | Mehrwert | Funktionen, die der Marktführer nicht hat und die einen belegten Mangel beheben (schlechte Bewertungen, Lücke) | mindestens 1 |
| F3 | Weg zum Ergebnis | Antippen vom ersten Start bis zum ersten echten Ergebnis, und bei täglicher Nutzung | nicht mehr als beim Marktführer |
| F4 | Pflichtfragen | Fragen vor dem ersten Ergebnis, die das Ergebnis nicht verändern | 0 |
| F5 | Richtig | Rechen- und Regelproben gegen eine unabhängige Lösung | 100 %, bei Gesundheit, Geld, Recht ohne Ausnahme |
| F6 | Kein Schein | Knöpfe ohne Wirkung, Beispieldaten als Ergebnis, Versprechen ohne Funktion | 0 |
| F7 | Hält Störungen aus | kein Netz, keine Erlaubnis, leer, Neustart, Datum springt, langer Text | alle bestanden |
| F8 | Tempo | Rechnen auf dem Gerät bis zur Anzeige | unter 1 Sekunde |
| F9 | Prüfstand | offene Mängel schwer/mittel, Prüflauf auf dem Mac | 0, grün |

Jede Zahl braucht einen Beleg (Datei und Zeile, Test, Bild). Ohne Beleg: „nicht gemessen“. Vorwissen über den Marktführer ist kein Beleg und wird gekennzeichnet.

## Arbeitsteilung, damit nichts doppelt läuft
- F5–F7, F9: laufende Prüfrunden in `ABLAUF.md` (Chat „Fertigstellung aller Apps in Xcode“).
- F1–F4: Projektsteuerung Konto 2. Ergebnis je App in `funktion-messung/<App>.json`; fehlende Kernfunktionen kommen als Aufgabe in die nächste Bau-Runde der App.
- Gebaut wird je App immer nur an einer Stelle. Fehlendes wird gebündelt, damit je Runde ein Mac-Lauf genügt.
- Nicht ohne Ja des Inhabers: Kosten, neue Dienste, Daten, die das Handy verlassen, Preise, Veröffentlichen. Solche Funktionen werden notiert, übersprungen, die Arbeit geht weiter.

## Design-Varianten
- Fassung A ist immer das heutige Aussehen und bleibt lauffähig. Weitere Fassungen heißen B, C … und liegen als Bilder und Beschreibung in `design-varianten/<App>/`.
- Bau erst nach Auswahl. Dann wird die Oberfläche getrennt von der Rechnung umgesetzt, damit mehrere Fassungen nebeneinander möglich sind und ein Zurück jederzeit geht.
- Keine Variante darf Funktionen, Reihenfolge der Schritte oder Verständlichkeit verschlechtern (F1–F4 gelten für jede).
