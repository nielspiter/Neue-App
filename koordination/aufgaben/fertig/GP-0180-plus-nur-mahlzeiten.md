# GP-0180 GainPlate: Plus-Blatt nur Mahlzeiten, Training auf Fortschritt (Masterplan Nr. 1, E13)

| Feld | Inhalt |
| --- | --- |
| Ziel | Plus-Blatt der Stufe 2 nur mit Foto, Strichcode, Suchen, Gemerkte. Training und Gewicht nicht mehr im Plus-Blatt: Gewicht steht schon auf „Fortschritt“ (Karte Gewicht), Training bekommt dort die Karte „Bewegung“ mit „Training eintragen“ (`NewTrainingSheet` unverändert). Zielgewicht bleibt unter Profil › Ziele. |
| Abnahmekriterien | Masterplan Nr. 1 E13; keine Funktion verloren (Tests `movedOut`); Schutzfall: Karte nur wo Training angeboten wird; Stufe 1 unverändert; DE+EN; Tests 0089/0101/0131 angepasst. |
| Eingaben | `Sources/Z2PlusSheet.swift`, `Sources/Views/NewProgressView.swift`, `Sources/Views/NewQuickSheets.swift`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:05 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 00:57 UTC; PR https://github.com/nielspiter/Neue-App/pull/326 (Zweig `claude/gp-0180-plus-nur-mahlzeiten`); CI grün (2093 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (Rückbau).
