# WW-0094 Wiederwert: „Deine Handschrift“ – fester Satz am Ende, einmal gefragt ab dem 3. Inserat (Soll Fassung 3, Kaskade)

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll-Konzept Fassung 3, Kaskade „ab dem 3. Inserat“: Wiederwert fragt einmal (Karte im Stapel, nicht vor jedem Artikel) nach einem festen Satz am Ende jedes Inserats (z. B. „Tierfreier Nichtraucherhaushalt.“); vorher gilt kein Satz. Änderbar im Profil. Der Satz steht am Ende des Inseratstexts aller Börsen (Teilen, Vorschau, Kopier-Assistent). Versand-Frage gibt es schon in der Einrichtung (WW-0070). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Satz nur lokal, geht nicht zur KI; Länge begrenzt. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; `docs/branche/zugang2/Wiederwert-soll-vermittler.html` (Kaskade). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:45 UTC); Wiederwert-Strang |
| Ergebnis | PR 314 (https://github.com/nielspiter/Neue-App/pull/314), Zweig claude/konto1-ww-0094, Opus. Wegwerf-Lauf 47939419189 grün, 515 Tests, 0 Fehler; danach Konflikt mit WW-0084 gelöst (beide behalten), neuer Lauf auf dem eingemischten Stand läuft. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:45 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
