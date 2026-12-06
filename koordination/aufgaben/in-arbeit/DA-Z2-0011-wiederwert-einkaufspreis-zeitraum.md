# DA-Z2-0011-wiederwert-einkaufspreis-zeitraum Wiederwert: Einkaufspreis, Gewinn und Zeitraum in Einnahmen

| Feld | Inhalt |
| --- | --- |
| Ziel | Einkaufspreis je Teil (lokal, optional), Gewinn in Einnahmen nur wenn eingetragen; Zeitraum-Wahl Woche/Monat/Jahr/alles (Lücke L4 + L5 aus docs/branche/zugang2/Wiederwert-sellraze-inventar.md, Zwischenziel SellRaze, Niels 6.12.2026). |
| Abnahmekriterien | Nur Apps/Wiederwert; alles Neue hinter `NewSurface.isOn`; Texte DE+EN, check_strings grün; Kern unverändert; Nutzerdaten nur lokal; Tests; Wegwerf-Lauf grün vor dem PR. |
| Eingaben | e4wcma d11e8d22; Inventar PR 264 |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Sonnet-Helfer gebaut, Zugang 2 geprüft 22:56 UTC |
| Ergebnis | PR 269 (Basis e4wcma, nur Apps/Wiederwert). Wegwerf-Lauf claude/zugang2-da-z2-0011-lauf c676574a: App bauen (Wiederwert) grün, Executed 383 tests, 1 skipped, 0 failures; Übersetzungen grün. Einkaufspreis freiwillig (lokal, nie übertragen, APP.md ergänzt), Zeitraum-Karte Woche/Monat/Jahr/Alles, Gewinn nur bei beiden Preisen, ohne Gebühren/Porto benannt. Offen: Gerätetest mit altem Bestand; Konflikte mit 266/268 in Models.swift/Localizable beim Zusammenführen. |
