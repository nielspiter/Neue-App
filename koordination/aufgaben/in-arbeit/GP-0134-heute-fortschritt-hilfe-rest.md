# GP-0134 GainPlate: Heute, Fortschritt und Hilfe: restliche Abweichungen

| Feld | Inhalt |
| --- | --- |
| Ziel | Inventar Nr. 46 Mikronährstoffe als Ringe; Nr. 48 Wasser-Blatt mit Zahlfeld; Nr. 79 eigene Datenschutz-Seite vor Fortschrittsfotos; Nr. 84 BMI-Erklärung mit Legende und Grenzwerten (im Schutzfall aus); Nr. 43 „Wissenschaft hinter der App“ als Seite; Nr. 44 Hilfe als aufklappbare Fragen. Nr. 45/75 (Serie, Abzeichen) macht GP-0117, Nr. 47/55/81/23 GP-0116, Nr. 41/42 GP-0118: nicht doppelt. Anlass: Niels 6.12.2026 ~17:15 UTC: „Ich will nicht die 10.000. Liste, sondern dass es fertig wird.“ Zwischenziel „Cal AI zu 100 %“ (`koordination/zugang2/apps/GainPlate.md`). |
| Abnahmekriterien | Nur neue Oberfläche, Aussehen nach Stufe 1 (GP-0121), Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte oder Bilder, keine erfundenen Zahlen. Tests. Bildpaare privat. Keine neue Liste und kein Bericht: bauen. Ein PR je Paket, gern in Teil-PRs. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Lückenliste mit Codestellen: `koordination/projektordner/gainplate/neuaufbau/abgleich-calai-6-12.md` Abschnitt 3 und 4, Bildschirmbeschreibung: `calai-bildschirm-inventar.md` (cznay1). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | GP-0121 (Aussehen) zuerst; Pakete, die dieselbe Datei ändern, nacheinander. |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; X-Endprüfung läuft; Übernahme GainPlate-Strang nach PR 237 |
| Ergebnis | Geliefert 2026-12-06 20:14 UTC: PR https://github.com/nielspiter/Neue-App/pull/239. Nr. 46 Mikro-Ringe, Nr. 79 Datenschutz-Seite Fortschrittsfotos, Nr. 84 BMI-Erklärung, Nr. 44 Hilfe-Fragen waren schon da (79 am Code nachgeprüft). Gebaut: Nr. 48 Wasser-Blatt mit ml-Zahlfeld (gespeichert in ganzen Gläsern, Hinweis), Nr. 43 Seite „So rechnet GainPlate“ (Formeln aus dem Code, im Schutzfall/zahlenarm ohne Zahlen/BMI). 10 Tests. CI: rot nur durch Basis-Fehler Einheitlichkeitstest; Prüflauf mit PR 237 grün, 1810 Tests, 0 Fehler. Offen: Wasser in oz (keine Einstellung). Prüfzweig claude/zugang2-gp-0134-pruef kann gelöscht werden. X-Prüfung läuft. |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 17:20 UTC. Ersetzt das zurückgezogene Listen-Paket GP-0130. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
