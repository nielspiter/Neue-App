# WW-0088 Wiederwert: Galerie mit Mehrfachwahl, bis 10 Fotos je Teil (Erste Fassung, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Am Teil (Ergebnis und Stapel) „Fotos hinzufügen“: Auswahl aus der Mediathek mit Mehrfachwahl (PhotosPicker, nur die gewählten Bilder, kein Vollzugriff), bis zusammen 10 Fotos, gespeichert über `ItemPhotos` (WW-0077, verkleinert auf 2048 Pixel). Reihenfolge ändern und Foto entfernen; das erste Foto bleibt Hauptfoto. Der Einstell-Assistent legt alle ab. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Nutzerdaten nur lokal; Datenblatt prüfen (keine neue Übertragung). Wegwerf-Lauf (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` nach WW-0077; Fahrplan To-do „Galerie mit Mehrfachwahl, bis 10 Fotos in voller Größe“. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | WW-0077 |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:00 UTC); Wiederwert-Strang |
| Ergebnis | PR 321 (https://github.com/nielspiter/Neue-App/pull/321), Zweig claude/konto1-ww-0088, Opus. Wegwerf-Lauf 47945954404 grün, 539 Tests, 0 Fehler; neu WW0088GalleryTests (5). Danach nur Texte eingemischt, Nachweis-Lauf läuft. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~22:55 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
