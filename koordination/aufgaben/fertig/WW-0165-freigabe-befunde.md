# WW-0165 Wiederwert: Befunde der Freigabe-Prüfung ohne Gerät

| Feld | Inhalt |
| --- | --- |
| Ziel | Aus `docs/branche/zugang2/Wiederwert-freigabe-pruefung-2026-12-08-1956.md` (Auftrag Koordinator 19:49): Plattform öffnet gar nicht → eigener Hinweis statt still (`ShareFailure.openFailed`); Datenblatt: `mode` geht an die KI (Zeile und `DataSheetTests` berichtigt), `stream: true` nachgetragen, Abfang-Test-Einschränkung genannt, Fotos in die Mediathek beim ersten Börsen-Knopf genannt; Datenschutz-Manifest: Datei-Zeitstempel (C617.1), eingegebener Text, Gerätekennung; Texte: „in wenigen Tagen verkauft“ entschärft, Profiltext zur Einrichtung nach WW-0163; leere Einnahmen mit Satz; „Fotos sortieren“ ohne Sackgasse bei unlesbaren Fotos. Befund 3 (Fehlerseite stumm) nachgeprüft und verworfen: die App-eigene Fehlerseite sagt sich an (`RootView.swift`, `sayAfterTransition`). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; Texte DE + EN; Kern unverändert; gemeinsamer Wegwerf-Lauf nach dem Fotolauf. |
| Offen (nicht gebaut) | Befund 7: Datenschutz-Texte der alten Oberfläche (App-Store-Stand; Begrüßungssatz laut APP.md „wörtlich“) → Entscheidung Inhaber. Befund 12: ~45 ungenutzte Text-Schlüssel, „1 Teile“, Begriffe „Rückfrage“/„Verkaufte Artikel ansehen“ → eigenes Aufräum-Paket. Befund 1 (Abfang-Test auf dem Strom-Weg) braucht Kern-Zugriff im Test → Kern-Strang. |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 511, Wegwerf-Lauf 48155101041 grün (833 Tests); Zusammenführen durch den Wiederwert-Strang |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
