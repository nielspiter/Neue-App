# WW-0010 Wiederwert: nahe Fassung prüfen und vorzeigen (WW-9)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die nahe Fassung von Wiederwert (WW-1 bis WW-8 im Sammelzweig) ist einmal vollständig übersetzt und geprüft, und es gibt eine kurze Liste, was Niels in der Test-Fassung ansehen soll. |
| Abnahmekriterien | Sammelzweig `claude/zugang2-wiederwert-nah` baut in der CI (Wiederwert ist in der CI pausiert: für diesen Lauf gezielt bauen, z. B. über den Weg, den GP-PRs nutzen, ohne den Kern zu ändern; WW-0004 bis WW-0006 waren nie übersetzt) und alle Wiederwert-Tests grün; Selbstprüfung (Importe, Optionals); privater Fotolauf mit `-newSurface YES` (keine Bilder im öffentlichen Repo); Liste „Das bitte ansehen“ (höchstens 10 Punkte, einfache Sprache); Eintrag „Fassung nahe“ im Bauplan mit Stand je WW-Paket; ehrliche Prozentangabe: wie viele Bildschirme des Leitbilds (Tabelle Abschnitt 2 im Bauplan) in der nahen Fassung vorhanden sind. |
| Eingaben | Sammelzweig `claude/zugang2-wiederwert-nah`; `docs/branche/zugang2/Wiederwert-bauplan.md` (Abschnitt 1 Nr. 9 und Abschnitt 2); `docs/gainplate-fassungen.md` als Vorbild. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (WW-1 bis WW-8 sind geliefert) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 08:27 UTC |
| Ergebnis | Mac-Lauf 1 auf ba71046e (Lauf 47625199733) ROT: 1 Fehler, `StackView.swift:491 cannot find 'newSurface' in scope` (aus WW-0012), keine Tests gelaufen. Nachbesserung PR 113 (eine Zeile `NewSurface.isOn`, Basis e4wcma, Besitzer-Strang führt zusammen). Mac-Lauf 2 = ba71046e + PR 113 auf Wegwerf-Zweig `claude/zugang2-ww-0010-lauf` (40a29fbc, nie zusammenführen; Job 146011087204): GRÜN, „Executed 206 tests, with 0 failures“. Fehlerliste nach Nachbesserung: leer. Doku-PR 112 (Bauplan Abschnitt 5 „Fassung nahe“, nach cznay1): „Das bitte ansehen“ (10 Punkte für Niels), Stand 10/20 Bildschirme = 50 % vorhanden, 14/20 = 70 % mindestens teilweise (ohne die 5, die nie kommen: 67 % / 93 %), am Code gezählt. Bis PR 113 zusammengeführt ist, fehlen WW-0011/12 in TestFlight. |

Angelegt von Zugang 1 am 6.12.2026 04:20 UTC. Vorrang vor ZK- und HG-Paketen (Inhaber fragte 6.12. nach dem Wiederwert-Stand). PR in den Sammelzweig; Zusammenführen nach `hebc7k` macht Zugang 1 ab Mi 9.12. 11:00 Wien.

Stand 6.12. 04:43 UTC (Wiederwert-Strang): Sammelzweig ist in e4wcma (db10a7d4) eingemischt, TestFlight Build 116 übersetzt (Archiv grün), neue Oberfläche in TestFlight ab Werk an. Privater Fotolauf w01–w07 macht der Wiederwert-Strang. **Rest für dieses Paket:** Wiederwert-Tests der neuen Teile (ResultFormTests, FactPickTests, ListingPreviewTests, StackRowContentTests u. a.) einmal in der CI laufen lassen (Wiederwert ist in aktive_apps.txt pausiert: auf eigenem Zweig von e4wcma nur für diesen Lauf aufnehmen, nicht zusammenführen), Fehler beheben (PR nach e4wcma), Liste „Das bitte ansehen“ und Eintrag „Fassung nahe“. Abgleich Leitbild: /mnt/project-files/wiederwert/neue-fassung/abgleich-leitbild-6-12.md (nur im Projekt, Zugang 1 gibt Auszug bei Bedarf).

Nachtrag 6.12. 06:55 UTC (Wiederwert-Strang): Basis jetzt `claude/project-thread-e4wcma` 024d78f8 (Build 117, Vorschau-Fix). Testzweig von 024d78f8 abzweigen; Fehler NICHT selbst beheben, sondern Lauf-Link und Fehlerliste im Ergebnis eintragen; der Wiederwert-Strang behebt sie auf e4wcma.

Nachtrag 6.12. 07:54 UTC: Basis jetzt e4wcma **ba71046e** (enthält WW-0011, WW-0012, DA-0023, WW-0013). Testzweig genau von ba71046e abzweigen. Vorrang vor allen anderen Paketen: der Wiederwert-Strang wartet darauf mit neuer Arbeit.

Nachtrag 6.12. 08:23 UTC: PR 113 ist in e4wcma (**9a6a80d3**). Bitte den Lauf auf dem Wegwerf-Zweig genau auf 9a6a80d3 wiederholen (Wiederwert in aktive_apps.txt), Testfehler mit Datei/Zeile im Ergebnis eintragen; grün → Ergebnis „grün“ eintragen, dann lädt der Wiederwert-Strang Build 118 hoch. Vorrang vor allen anderen Paketen.

6.12. 08:26 UTC: PR 112 ist in cznay1 (06a6b728). Das Ergebnis des neuen Laufs auf 9a6a80d3 bitte als kleinen Nachtrags-PR nach cznay1 (Abschnitt 5 im Wiederwert-Bauplan) und zusätzlich hier im Ergebnis.

Grün auf 40a29fbc (206 von 206 Tests), Build 119 in TestFlight (e4wcma 81ec7554), Meldung Wiederwert-Strang 6.12. 09:08 UTC.
