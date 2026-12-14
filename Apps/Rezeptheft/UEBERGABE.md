# Übergabe Rezeptheft (Chat „1 App-Programmierung › Rezepte & Wochenplan“, ab 14.12. 16:15 Wien Konto 2) · Stand 14.12.2026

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

## Stand Konto 2 (14.12.2026, ab 16:15 Wien)
- Übernahme gemeldet (VERLAUF.md, `koordination/meldungen/an-steuerung.md`). Startauftrag `koordination/start-konto2/rezepte.md` (cznay1). Wecker „Wecker › Rezepte & Wochenplan (stündlich)“ (Minute 17).
- Erster Prüflauf (Run 49300067646) war ohne Rechner abgebrochen → neu angestoßen, wartet in der Warteschlange (Mac-Rechner knapp).
- Design-Neuentwurf nach SOLL.md 15:40–18:35 in `entwuerfe/v2/` (5 Grundstile, 8 Bildschirme × 5 Varianten, Bilder, `bewertung.md`, Zweitprüfer `bewerter2.md`).
  Empfehlung: Grundstil **Bonschiene** (Bonrot #D2241A auf Edelstahlgrau, JetBrains Mono + Atkinson Hyperlegible, 0 px Ecken, Zackenkante), Platz 1 überall Variante 2.
  Zweitprüfer: Speichern und Einkauf wirkten in Graustufen wie Kopie → werden im Aufbau umgebaut; Stile 4/5 ersetzt (Register-Konflikt).
- Astra: `frage-design-rezepte-1` (blind, 11 Bildtafeln; Schlüssel der gemischten Reihenfolge in `entwuerfe/v2/astra-schluessel.json`) und
  `frage-design-rezepte-entwurf-1` (Astra entwirft selbst, SOLL.md 18:35) in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1) eingereiht.
- Einbau Bonschiene in Swift läuft (zentrale Stil-Werte `Palette`/`Typo`, Schriften als TTF in `Resources/Fonts`, `UIAppFonts`).

## Nächster Schritt (Konto 2)
1. Astra-Ergebnisse lesen (`docs/qualitaet/gegenlesen/frage-design-rezepte-1.md`, `…-entwurf-1.md`), Astra-HTML rendern nach `entwuerfe/astra/`, Runde 2 (Erwiderung) bis Einigung, `entwuerfe/abstimmung.md`.
2. Ergebnis in die App, Entwurfs-Frage `koordination/projektseite/fragen/rezepte-entwuerfe.json` als „erledigt – vorab freigegeben“, Stilregister-Zeilen eintragen.
3. Prüflauf abwarten, Fehler beheben, dann TestFlight (App-Eintrag bei Apple nötig: Frage `rezepte-appstore-eintrag`).

## Nächster Schritt laut Konto 1 (älter, 15:35 UTC)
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
