# WW-0075 Wiederwert: Häkchen „eingestellt“ füllt „noch online bei …“ (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Beim Verkauf füllt das Häkchen „eingestellt“ die Liste „noch online bei …“ (DA-Z2-0014) automatisch. Folgepaket zum Einstell-Assistenten Etappe 1 (Paket-Wunsch Zugang 2 nach PR 297/298/299). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0075-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 bzw. aktueller Kopf; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | nach WW-0071 auf dem Kopf (PR 299) und DA-Z2-0014; bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~22:33 UTC); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | PR 305 (https://github.com/nielspiter/Neue-App/pull/305), Zweig claude/konto1-ww-0075, Opus. Wegwerf-Lauf claude/konto1-ww-0075-lauf: Lauf 47935605626 grün, 517 Tests, 0 Fehler, 1 übersprungen; neu WW0075ListedPrefillTests (7). Vorauswahl aus Häkchen „eingestellt“, Umschalten behält Häkchen, nur neue Oberfläche. |

Angelegt von Zugang 1 am 07.12.2026 12:51 UTC. Eigener Zweig `claude/zugang2-ww-0075`, PR nach `claude/project-thread-e4wcma`.
