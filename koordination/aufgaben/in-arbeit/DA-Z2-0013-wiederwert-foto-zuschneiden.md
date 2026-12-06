# DA-Z2-0013-wiederwert-foto-zuschneiden Wiederwert: Foto zuschneiden

| Feld | Inhalt |
| --- | --- |
| Ziel | Foto im Teil zuschneiden, Original bleibt erhalten (Lücke L10 aus docs/branche/zugang2/Wiederwert-sellraze-inventar.md, Zwischenziel SellRaze, Niels 6.12.2026). |
| Abnahmekriterien | Nur Apps/Wiederwert; alles Neue hinter `NewSurface.isOn`; Texte DE+EN, check_strings grün; Kern unverändert; Nutzerdaten nur lokal; Tests; Wegwerf-Lauf grün vor dem PR. |
| Eingaben | e4wcma d11e8d22; Inventar PR 264 |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Sonnet-Helfer gebaut, Zugang 2 geprüft 23:11 UTC |
| Ergebnis | PR 271 (Basis e4wcma, nur Apps/Wiederwert, 7 Dateien). Wegwerf-Lauf claude/zugang2-da-z2-0013-lauf: App bauen (Wiederwert) grün, Executed 375 tests, 1 skipped, 0 failures. Zuschneiden im Teil (frei/1:1/4:3), Original bleibt (W-A9), Zurücksetzen, Übergabe nutzt Zuschnitt, lokal. Offen: nicht in Ergebnis-Ansicht nach dem Foto; Gerät ungesehen; Konflikte mit 266/268/269 in Models.swift/Localizable beim Zusammenführen. |
