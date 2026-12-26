# Schaltpult (Zapuno) – Ergebnis 12
- Zweig `claude/fernbedienung-leitbild`, Kopf **485fc4686**. Programmstand **99480fd47**, danach nur Fotos. Kern und Proxy nicht geändert.
- **Lauf 1** (Prüfstand 31965f365, Stand cc1fb8b1d): Tests 51905653357, Fotos 51905885038. **Lauf 2** (9416997b6, Stand 99480fd47): Tests 51919869027, Fotos 51920010244. Beide im ersten Anlauf grün; zuletzt 202 Tests, 0 Fehler, 1 übersprungen (welcher, steht nicht im Protokoll). Zwei von drei Läufen, Intel-Macs.
- 198 Fotos, voller Satz aus Lauf 2. Angesehen: alle 67, die gegenüber Runde 11 anders sind, und alle 15, die Lauf 2 noch änderte; der Rest ist per Bildvergleich gleich. Der zweite Lauf war nötig, weil die Farbe seitlich 5 pt über den Fernseher ragte (nur auf den Fotos zu sehen).

T = Test (neue in `Tests/ErlaubnisTests.swift`), F = Foto, Q = nur am Quelltext.

| Punkt | Stand | Beleg |
|---|---|---|
| **V1** Erkennen | umgesetzt, **nicht am Gerät geprüft** | `TV/LocalAccess.swift` nach Apples TN3179: Leitung wartet und nennt `localNetworkDenied` (oder PolicyDenied). „Abgelehnt“ erst nach 2 s am Stück, während die App vorn ist; solange die iOS-Frage offen ist, zählt nichts. Schwankt es: „Vielleicht darf Zapuno nicht …“. T `testFalltabelle` (abgelehnt, noch nicht gefragt, erlaubt, kein WLAN, Fernseher aus, unklar), `testZustandDerLeitung` |
| **V1** Zeigen | umgesetzt | Grund und „Einstellungen öffnen“ in Suche, Prüfen, Koppeln/Verbinden, Adresse. Pult: „Erlaubnis fehlt.“, der Knopf steht unter „Prüfen“; Tippen-Seite: nur der Grund. F 06a, 12a, 26b, 26c, 28b, 39a, 85c, 85d, 94b |
| **V1** Rückkehr | umgesetzt | Suche, Adresse und Verbinden laufen von selbst weiter (T je Weg), „Prüfen“ prüft neu (Q) |
| **V2** | umgesetzt | Im Hintergrund hält die Suche an und beginnt danach mit voller Zeit neu; kurz fehlendes WLAN beendet sie nicht. T `testSucheUeberlebtDenHintergrund`, `testKurzOhneWlan` |
| **V3** | umgesetzt | 0,6 s nach jedem Wechsel zählt kein Tipp. T `testDoppeltippHebtSichNichtAuf` |
| 3 Bezahlseite, größte Schrift | umgesetzt | 320: beide Preise ganz, erste Zeile des ersten Vorteils lesbar. T, F 87, 53 |
| 4 Große Tasten | umgesetzt | Wörter 20 → bis 24 pt, Sender 32, „Aus“ 28; auf 320 „Sender zurück“ zweizeilig. T alle Sprachen und Größen, F 02, 36, 37, 92, 83 |
| 4 „Gesperrt“ | umgesetzt | „Sender ändern“ (eng: „Ändern“), offen „Fertig“; weiter 2 s halten. F 02, 36a, 37, 52, 83c |
| 5 Begrüßung, Reihe, Zimmer | umgesetzt | Fernseher „Hallo“ (F 60; auf kleinen iPhones kleiner oder weggelassen), alle fünf Wörter gleich groß (F 86c), „Wohnen/Schlafen/Küche“ (F 07, 97) |
| 6 Dunkel „Lauter“ | umgesetzt | Leerer Teil dunkel; die Zahl wechselt am Pegel die Farbe. F 90b, 90d |
| 7 Senderwechsel | umgesetzt, **nicht an echten Geräten geprüft** | Alter Name hinaus, neuer folgt in Tastenrichtung, 2 pt Strich, 0,35 s. Nur wenn der Fernseher beide Namen gemeldet hat; sonst wie bisher „Sender vor“. „Bewegung reduzieren“: sofort der neue Name. Ruhezustand = neuer Name. T `SenderwechselTests` (6), F 01a, 90e |

## Zu wissen
- Den Sender nennen nur LG, Sony, Philips (ab Schnittstelle 6) und das Beispiel. Samsung, Roku und Google TV zeigen die Bewegung nie.
- LG: Dafür bittet Zapuno beim Koppeln um ein Recht mehr (laufenden Sender lesen). Ein schon gekoppelter LG könnte neu fragen oder schweigen.
- Antwortet ein Fernseher nicht, dauert „Prüfen“ knapp 1 s länger, ohne Erlaubnis 2 s; dafür entfällt dann die vergebliche Suche.

## Bewusst weggelassen (je nur ein Prüfer)
Kräftigere Ton-Spur im Hellen (P1 D5); „Tastatur“/„Groß“ umbenennen und OK-Kreis in der Wischfläche (P3 D2: Umbau); Taste fliegt in den Fernseher (P3 D3: die Mehrheit wollte den Senderwechsel); Tastimpuls beim Einrasten (P1 D2).

## Tests
178 → 202: 24 neue, keiner entfernt. Angepasst: `testPfeileStehenGleichHoch` (neue Rechnung, gleiche Erwartung), `testZeichenAufFlaechen` (Zahl im leeren Teil hat eine eigene Farbe). Texte: 9 neue Schlüssel, 3 entfallen, 2 neu gefasst, 8 Sprachen, `check_strings.py` „Übersetzungen OK“.

## Nicht geprüft
Alles rund um die echte iOS-Erlaubnis (der Simulator kennt sie nicht), echte Fernseher, VoiceOver, die Bewegung selbst (nur Halbzeit-Foto), echter Kauf. Neue Übersetzungen nicht von Muttersprachlern gelesen. Ob die Prüfer jetzt 9 geben, ist offen.

Fotos: `/tmp/claude-0/s/817574311366/scratchpad/bau/sp12/l2/`
