# DA-Z2-0014-wiederwert-verkauft-ueberall-entfernen Wiederwert: Nach Verkauf: andere Plattformen löschen

| Feld | Inhalt |
| --- | --- |
| Ziel | Beim Eintragen des Verkaufs Liste der anderen Plattformen, auf denen das Teil online ist, mit Link „dort löschen“ (öffnet nur die Plattform-Seite) (Lücke L9 aus docs/branche/zugang2/Wiederwert-sellraze-inventar.md, Zwischenziel SellRaze, Niels 6.12.2026). |
| Abnahmekriterien | Nur Apps/Wiederwert; alles Neue hinter `NewSurface.isOn`; Texte DE+EN, check_strings grün; Kern unverändert; Nutzerdaten nur lokal; Tests; Wegwerf-Lauf grün vor dem PR. |
| Eingaben | e4wcma d11e8d22; Inventar PR 264 |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Sonnet-Helfer gebaut, Zugang 2 geprüft 22:48 UTC |
| Ergebnis | PR 266 (Basis e4wcma, nur Apps/Wiederwert, 7 Dateien). Wegwerf-Lauf claude/zugang2-da-z2-0014-lauf b79616ac: App bauen (Wiederwert) grün, Executed 369 tests, 1 skipped, 0 failures; Übersetzungen grün. Verkaufs-Blatt: verkauft auf / noch online auf; nach Verkauf Karte mit anderen Plattformen (dort löschen öffnet nur sellURL, erledigt abhaken), lokal, leichte Migration. Offen: Auswahl erst beim Verkauf, Optik ungesehen. |
