# WW-0173 Wiederwert: Lücken der Bewertung 01:11

| Feld | Inhalt |
| --- | --- |
| Ziel | Aus `docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0111.md`: Nr. 1 Einrichtung nicht schon beim zweiten Teil (`needsSetup(item:)` nimmt gezählte Teile aus); Nr. 2 „App fehlt“-Ansage geht nicht verloren, wenn die Karte erst nach der Rückkehr erscheint (`ReturnSpeech.sayIfStillHere`); Nr. 4 Fehlerseite wörtlich wie sichtbar angesagt; Nr. 6 ?/! bleiben in Ansagen, eBay-Hinweis der Zustimmung nennt beide Knöpfe; Nr. 7 SOLL-Kopf. |
| Abnahmekriterien | Verhaltens-Tests `WW0173LueckenTests`; nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; Kern unverändert. |
| Eingaben | Bewertung 01:11 |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine (von e4wcma) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | Zweig `claude/konto1-ww-0173`; Nachweis-Lauf nach WW-0172 |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
