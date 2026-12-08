# DA-Z2-0012-wiederwert-masse-menge Wiederwert: Maße im Inserat und Menge je Teil

| Feld | Inhalt |
| --- | --- |
| Ziel | Maße (Länge/Breite, optional) aus Eingabe ins Inserat (Belegregel); Menge je Teil mit Verkauf je Stück und Stapel-Summe (Lücke L6 + L7 aus docs/branche/zugang2/Wiederwert-sellraze-inventar.md, Zwischenziel SellRaze, Niels 6.12.2026). |
| Abnahmekriterien | Nur Apps/Wiederwert; alles Neue hinter `NewSurface.isOn`; Texte DE+EN, check_strings grün; Kern unverändert; Nutzerdaten nur lokal; Tests; Wegwerf-Lauf grün vor dem PR. |
| Eingaben | e4wcma d11e8d22; Inventar PR 264 |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2): Sonnet-Helfer gebaut, Zugang 2 geprüft 22:53 UTC |
| Ergebnis | PR 268 (Basis e4wcma, nur Apps/Wiederwert). Wegwerf-Lauf claude/zugang2-da-z2-0012-lauf 6647954a: App bauen (Wiederwert) grün, Executed 371 tests, 1 skipped, 0 failures; Übersetzungen grün. Maße L/B/H optional (Inseratszeile nur bei Eingabe), Menge 1–99, Verkauf eines Stücks legt Einzelteil ab, Summen zählen Stücke; leichte Migration. Offen: Menge nicht in Stapelzeile, Maße nur im Stapel-Teil editierbar. |
