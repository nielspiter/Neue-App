# Übergabe Rezeptheft (Chat „1 App-Programmierung › Rezepte & Wochenplan“, Konto 1) · Stand 14.12.2026

Auftrag: Startauftrag `koordination/start/rezepte.md` (cznay1) von „0 Projektsteuerung“ im Auftrag des Inhabers (14.12.2026).
Rezepte & Wochenplan, Rang 18 der Rangliste ohne Kapital, Projekt-id `rezepte` auf der Projektseite
(https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-rezepte). Leitbild ReciMe.

Arbeitszweig `claude/rezepte-leitbild` (von `claude/project-thread-hebc7k`). Commits nur `[skip ci]`; nichts unter `scripts/`
ändern; Kern nicht ändern; kein Wochenabo. Regeln nur lesen: `git show origin/claude/project-thread-cznay1:<Pfad>`.
Entscheidungen: `koordination/entscheidungen/rezepte.md` (cznay1).

## Stand
- 14.12.: `LEITBILD.md` (ReciMe; Recherche nur über Websuche, Apple- und ReciMe-Seiten hier gesperrt). Video-Auftrag mit 7 Links
  (cznay1 `docs/leitbild/videos/auftraege.md`), Auswertung steht aus (`docs/leitbild/videos/Rezeptheft/`).

- 14.12. (Nachfolger-Chat): `SOLL.md` + `APP.md` (Variante dock/segments/tiles/mittig/planThenMain/calm/rings/rounded/stepper/
  outlined/rounded-gradient/grouped/serif-heavy, Abstand ≥ 8 von 15; Preis 35,99 €/Jahr, 5,49 €/Monat; Datenblatt: nichts verlässt
  das Gerät). Entwurfs-Auftrag `entwuerfe/AUFTRAG.md` (8 Bildschirme), Satz A und Satz B (zweites Modell) in Arbeit.

- 14.12.: Entwürfe A/B, Rangliste, Entwurfsseite https://claude.ai/artifact/EAQrZcLwN5q7XJEGTMgqjE (Platz 1 fast überall „Heft“ A1,
  `entwuerfe/README.md`). Gebaut: Logik (`Sources/Logic`: Zutaten zerlegen/umrechnen/zusammenzählen, Gänge, Rezept-Leser JSON-LD + Text,
  Importer mit Apple-Texterkennung), Modelle, alle Bildschirme (`Sources/Views`), Tests (`Tests/RezeptheftTests.swift`), DE/EN,
  Datenschutz/Hilfe `docs/rezeptheft/`. Noch NIE kompiliert (kein Mac hier) → erster Prüflauf zeigt Fehler.
- Annahmen (Alles auf Auto): Bau mit Platz 1; keine KI für Video-Links; Teilen-Erweiterung erst Fassung 2.
- Aufgabe beim Inhaber: App-Eintrag bei Apple (`koordination/projektseite/fragen/rezepte-appstore-eintrag.json`), sonst kein TestFlight.

## Nächster Schritt (Stand 14.12. 15:35 UTC, für Konto 2 übernahmefertig)
1. Prüflauf 49300067646 (Commit 672a5a0b8): Bau-Job nie gestartet, nach 45 Min Mac-Wartezeit abgebrochen (kein Code-Fehler).
   Sobald die Mac-Warteschlange kurz ist (≤ 3 wartende Läufe): `gh api -X POST repos/nielspiter/Neue-App/actions/runs/49300067646/rerun-failed-jobs`.
   Rote Stellen beheben (höchstens ein Reparaturlauf), dann TestFlight (`testflight.yml`, App `Rezeptheft`), sobald der App-Eintrag besteht.
2. Neu (Aufträge 18:15/18:35): Astra-Abstimmung der Entwürfe (≥ 2 Astra-Varianten je Bildschirm, Blindprüfung „KI-Standard oder Agentur?“),
   Platz 1 danach ohne Rückfrage einbauen. Bisher gebaut: Platz 1 „Heft“ A1.
3. Kleinigkeiten: Polnisch-Genitiv bei „Habe ich immer“, Einheiten in der Mehrzahl („2 Tasse“).
4. `scripts/aktive_apps.txt` auf diesem Zweig nennt nur `Rezeptheft` – vor dem Einmischen in den Sammelzweig zurücksetzen.

## Meilensteine (Schätzung)
| Meilenstein | Datum |
| --- | --- |
| Leitbild fertig | 14.12.2026 (erledigt bis auf Video-Auswertung) |
| Soll und Entwurfsseite | ca. 15.12.2026 |
| Erste Fassung gebaut (offline geprüft) | ca. 18.12.2026 |
| Erste Testversion auf TestFlight | ca. 22.12.2026 |
| Rückmeldung eingearbeitet | ca. 8.1.2027 |
| Freigabe nach Messlatte + Ja des Inhabers | ca. 22.1.2027 |
| Veröffentlichung im App Store | ca. 5.2.2027 |

## Offene Fragen an den Inhaber (bis zur Antwort gilt die Empfehlung)
- `rezepte-ki-import`: Dürfen Links zu Videos (Instagram, TikTok, YouTube) zur Auswertung an die KI gehen, damit auch Rezepte
  ohne Text gespeichert werden? Empfehlung: zunächst nein, alles auf dem Gerät.
