# WW-0037 Wiederwert: Englisch der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle seit WW-0002 neuen EN-Texte natürlich und kurz, gleiche Bedeutung wie DE, keine Versprechen, die DE nicht macht. |
| Abnahmekriterien | `check_strings.py` grün; Liste der geänderten Schlüssel im PR. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; Wunsch des Wiederwert-Strangs 6.12. 14:48 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 15:40 UTC: PR https://github.com/nielspiter/Neue-App/pull/205 (nur en.lproj, 9 Schlüssel, Liste alt → neu im PR). 176 neue EN-Texte gegen DE geprüft; keine Datenschutz-Sätze geändert. Lauf claude/zugang2-ww-0037-lauf (1ecbf122, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 272 Tests, 0 Fehler. Entscheidung Strang: „Pants/Sweaters“ (US) statt „Trousers/Jumpers“ (UK) – passt zu Sneakers/Closet, aber der Markt (Vinted/Kleinanzeigen) ist eher europäisch. |

Angelegt von Zugang 1 am 6.12.2026 14:51 UTC. Eigener Zweig `claude/zugang2-ww-0037` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
