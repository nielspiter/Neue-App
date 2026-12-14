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

## Stand Konto 2 (14.12.2026, zuletzt ca. 18:00 Wien)
- Übernahme gemeldet. Startauftrag `koordination/start-konto2/rezepte.md` (cznay1). Wecker „Wecker › Rezepte & Wochenplan (stündlich)“ (Minute 17) weckt diesen Chat.
- Design: `entwuerfe/v2/` (5 Grundstile, 8 Bildschirme × 5 Varianten, nachgebessert nach Zweitprüfer `bewerter2.md`). Grundstil **Bonschiene**
  (Bonrot #D2241A, Edelstahlgrau #E4E7EA, Golos Text + JetBrains Mono, 0 px, Zackenkante), Platz 1 überall Variante 2. Stilregister eingetragen (cznay1).
- App: Bonschiene eingebaut (Commit cfaad7be: `Sources/Views/Bonschiene.swift` mit `Typo`/`Bon`, `Palette` neu, Schriften in `Resources/Fonts`, `UIAppFonts`,
  40 neue Textschlüssel in 8 Sprachen). Prüflauf 49326355473 (Stand cfaad7be) **grün** (Bau und Tests).
  Offen im Aussehen: Kern-Fragebogen/Bezahlseite nur umgefärbt; einige Auswahl-Listen noch rund; Plus-Blatt zeigt nur „Link gefunden“ (Zwischenablage-Abfrage).
- Astra (cznay1 `docs/qualitaet/gegenlesen/anfrage.txt`, Ergebnis jeweils `docs/qualitaet/gegenlesen/<name>.md`):
  `frage-design-rezepte-1` (blind, erste Fassung v2; Reihenfolge-Schlüssel `entwuerfe/v2/astra-schluessel.json`), `frage-design-rezepte-entwurf-1`
  (Astra entwirft selbst; HTML rendern nach `entwuerfe/astra/`), `frage-name-rezepte-1` (Namen + 3 SVG-Symbole). Alle warten (Läufe stauen sich).
- Marke (SOLL.md 19:40/19:50, Abschnitt 13 im Soll): „Rezeptheft“ fällt durch. Claude-Namen `marke/namen-claude.md`: 1 Cookrail, 2 Cookpass, 3 Dishrail
  (App-Store/Domains ungeprüft: itunes.apple.com und rdap.org hier gesperrt; Marke nur Websuche → nach Entscheidung Eintrag in `koordination/HUERDEN.md`).
- Recherche (SOLL.md 19:30): `recherche/` – 27 Videos (20 neu, an `docs/leitbild/videos/auftraege.md` angehängt), ca. 80 Quellen, 64 Stimmen, Funktionsliste 64
  (16 fehlen noch; wichtigste Lücken: Teilen-Erweiterung, Einkaufsliste teilen/exportieren, Sicherung/Import aus Paprika, Tags/Filter/Favoriten, „gekocht“-Anzeige
  und Plan verschieben). Achtung: ReciMe fasst Zutaten evtl. inzwischen zusammen (WhistleOut) → Vorsprung V1 prüfen (Video Nr. 14).

## Nächster Schritt (Konto 2)
1. Jede Runde: Prüflauf prüfen (`gh api "repos/nielspiter/neue-app/actions/runs?branch=claude/rezepte-leitbild&per_page=1"`); bei Fehlern Logs lesen, beheben, EIN neuer Lauf.
2. Astra-Ergebnisse lesen, sobald da: Design Runde 2 (Erwiderung, mit Astras eigenen Entwürfen, blind gemeinsam) → `entwuerfe/abstimmung.md`; Name: beide Listen
   blind gemeinsam bewerten (Runde 2 an Astra), Ergebnis übernehmen → Markenidee → Symbol (Claude ≥ 3 SVG in `marke/`) → Stil an Marke anpassen.
3. Entwurfs-Frage `fragen/rezepte-entwuerfe.json` angelegt (erledigt – vorab freigegeben); nach Astra-Ergebnis aktualisieren. Astra-Läufe: wenn offene Zeilen und kein Lauf „Konzept-Gegenlesen“ läuft, per workflow dispatch starten (SOLL.md 20:20).
4. Lücken aus `recherche/funktionsliste.md` als Aufgaben auf die Projektseite, die wichtigsten in Fassung 1 einplanen.
5. Danach TestFlight (App-Eintrag bei Apple nötig, Frage `rezepte-appstore-eintrag`).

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
