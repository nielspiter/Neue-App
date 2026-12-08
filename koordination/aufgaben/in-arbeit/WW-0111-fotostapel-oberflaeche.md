# WW-0111 Wiederwert: Fotostapel aus der Galerie zu Artikeln sortieren (Oberfläche)

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll Fassung 3 („30 Fotos aus der Galerie, die App sortiert sie selbst zu Artikeln“): Stapel › „Mehr“ › „Fotos sortieren“ wählt bis zu 40 Fotos, sortiert sie auf dem Gerät mit dem Baustein `PhotoGrouping` (WW-0095) zu Artikeln, zeigt unsichere Gruppen zum Prüfen (zusammenlegen, letztes Foto abtrennen) und wertet jede Gruppe über den normalen Ablauf aus (Kamera-Ablauf mit vorgegebenen Fotos, Zustimmung, faire Grenze, Bezahlseite wie immer). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; kein neuer Netzweg (Auswertung nur über den bestehenden Ablauf des Kerns); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; `Sources/PhotoGrouping.swift` (WW-0095); `SOLL.md` Abschnitt 17 („Oberfläche folgt“). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~03:40 UTC); Wiederwert-Strang |
| Ergebnis | PR 356 (https://github.com/nielspiter/Neue-App/pull/356), Zweig claude/konto1-ww-0111, Opus. Wegwerf-Lauf 47980820147 grün, 634 Tests (`WW0111PhotoStackTests`). Am Gerät ungeprüft (Schwellen von `PhotoGrouping` an echten Fotostapeln zu eichen). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~03:40 UTC (aus SOLL.md Abschnitt 17, Auftrag Koordinator: eigene Pakete aus Fahrplan/Soll).
