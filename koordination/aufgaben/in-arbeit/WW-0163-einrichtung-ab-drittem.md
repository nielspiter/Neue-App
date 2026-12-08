# WW-0163 Wiederwert: Börsen-Voreinstellungen erst beim dritten Weitergeben

| Feld | Inhalt |
| --- | --- |
| Ziel | Masterplan Nr. 1 (Kaskade „Voreinstellungen ab dem 3. Inserat“, „Einrichtungsfragen raus aus dem Hauptweg“): Die ersten zwei Male geht Weitergeben ohne Fragen mit der Vorauswahl des Landes; die Einrichtung kommt beim dritten Mal (`BoerseSetup.noteHandover`, `needsSetup`). Zähler wird mit „Alle Daten löschen“ zurückgesetzt; im Profil bleibt die Einrichtung jederzeit änderbar. |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Kern unverändert; Wegwerf-Lauf gemeinsam nach dem Fotolauf. |
| Eingaben | `Apps/Wiederwert/SOLL.md` Abschnitt 0.3 (WW-0162). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 501 (mit WW-0164 aus der Bewertung 19:16), Wegwerf-Lauf 48145259004 grün (829 Tests); Zusammenführen durch den Wiederwert-Strang |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
