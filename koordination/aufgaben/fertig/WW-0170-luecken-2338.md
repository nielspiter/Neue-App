# WW-0170 Wiederwert: Lücken der Bewertung 23:38

| Feld | Inhalt |
| --- | --- |
| Ziel | Lücken Nr. 1, 2, 6, 7, 10 aus `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-2338.md`: Ablehnungs- und Fehlerseite mit sichtbarem Titel angesagt (`FailureAnnounce`); Einrichtungs-Zähler nur mit der Kennung des abgelegten Teils (vorher im Hauptweg doppelt); „App fehlt“ wird erst bei der Rückkehr zur App angesagt (`ReturnSpeech`), kein doppelter Punkt (`Announce.sentences`); Hinweis „Fotos nicht lesbar“ an den Artikel gebunden, mit Nummer; Doku-Reste (APP.md, SOLL.md, Kommentare). |
| Abnahmekriterien | Verhaltens-Tests `WW0170LueckenTests` (Ein-/Ausgabe, keine Wortsuche); zwei Wortsuch-Tests aus WW-0165/0166 ersetzt; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Kern unverändert. |
| Eingaben | Bewertung 23:38 |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0169 (gestapelt, PR 521) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 528 (WW-0170/0171), Wegwerf-Lauf 48196914447 grün (853 Tests); vorher zwei rote Läufe (Namensgleichheit ScanFailure, alter Wortsuch-Test), behoben; eingemischt (09.12., 6d940d64) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
