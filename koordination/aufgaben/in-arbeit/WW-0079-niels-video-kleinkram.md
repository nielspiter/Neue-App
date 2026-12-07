# WW-0079 Wiederwert: Kleinpunkte aus Niels' Test-Video 7.12. (VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Aus `koordination/zugang2/apps/video-niels-2026-12-07.md` (Tabelle): Karte „Zeit für Geschenke“ ausblenden; doppelte Filter-Reiter unter den Stapel-Zahlen zusammenlegen (Zahlen selbst als Filter); „Wie verlässlich ist das?“/Tipps deutlich kleiner; „Ohne Preis weiter“ und „Inserat ohne Preis teilen“ entfernen oder klar umbenennen; „Zu verschenken“ direkt beim Preis; Paketgröße vorauswählen (aus Art/Größe des Teils); „Angebot prüfen“ ohne Extra-Tipp automatisch; Postleitzahl-Frage beim Verkaufen nur, wo eine Börse sie braucht, mit kurzem Grund, sonst streichen. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0079-lauf` grün vor dem PR. Im PR je Punkt: umgesetzt / bewusst nicht (Grund). |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3; Video-Auswertung 7.12. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~22:40 UTC); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | PR 317 (https://github.com/nielspiter/Neue-App/pull/317), Zweig claude/konto1-ww-0079, Opus. Wegwerf-Lauf 47938765609 grün, 518 Tests, 0 Fehler; neu WW0079VideoKleinkramTests (8). Je Punkt im PR: 9 umgesetzt, „Angebot prüfen automatisch“ bewusst nicht (Astra 4 Nr. 7), Preis-Vorliebe je Börse als Folgepaket. |

Angelegt von Zugang 1 am 07.12.2026 16:59 UTC. Eigener Zweig `claude/zugang2-ww-0079`, PR nach `claude/project-thread-e4wcma`.

**Nachtrag 7.12. 17:05 UTC (Wiederwert-Strang):** „Es passiert nichts“ (Video 11:26–11:42) ist sehr wahrscheinlich WW-0046: ohne Preis springt der erste Tipp nur zum Preis-Schritt (ItemResultView handOverOrPreview, PriceStep.leadsToPriceFirst). Ändern: Knopf heißt „Inserat weitergeben“, Preis ist schon vorgewählt (Preis-Vorliebe aus der Einrichtung: etwas günstiger / gleich / etwas teurer als der Marktwert, neue Einstellung in WW-0070-Einrichtung), und der Tipp führt immer sichtbar weiter, zum Assistenten mit den gewählten Börsen statt nur zum Teilen-Blatt. Test dafür.
