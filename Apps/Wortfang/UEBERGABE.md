# Übergabe Wortfang (Sprachen lernen) – Projekt-id „sprachen“

Chat: „1 App-Programmierung › Sprachen lernen“ (Konto 2). Zweig: claude/sprachen-leitbild (von hebc7k). Wecker: „Wecker › Sprachen lernen (stündlich)“ (von der Steuerung angelegt).
Startauftrag: koordination/start/sprachen.md (cznay1). Entscheidungen: koordination/entscheidungen/sprachen.md. Projektseite: koordination/projektseite/projekte/sprachen.json.

## Stand 14.12.2026 ~20:00 Wien
- Erledigt: Branchenführer bestimmt (Duolingo, Abgleich Babbel), LEITBILD.md, SOLL.md (eigener Nutzen: eigene Fotos als Szenen, Wiederholung ohne Strafe), Aufbau-Variante.
- Nächster Schritt: Entwürfe – STILREGISTER lesen, ≥ 5 eigene Grundstile, je Bildschirm (Heute, Tagesrunde, Fangen/Kamera-Ergebnis, Szenen, Wörter, Ich, Bezahlseite)
  5 Varianten (1 Marktführer-Nachzeichnung + 4 eigene), Astra-Auftrag design-wortfang-entwurf-auftrag.md, Abstimmung, Platz 1 bauen.
- Danach Bau: Apps/Wortfang (XcodeGen nach docs/NEUE_APP_HINZUFUEGEN.md), Proxy-Rezept wortfang.ts, 8 Sprachen.

## Stand 14.12.2026 ~18:05 Wien
- Entwürfe fertig: Platz 1 überall Variante 2, Grundstil „Prägeband“; blinde Gegenprobe (Claude-Unter-Agent) bestanden: 7/7 „klar andere App“, „Agentur“. Werte in entwuerfe/bewertung.md.
- Astra: Entwurfslauf (frage-design-wortfang-entwurf-1) scheiterte am leeren OpenAI-Guthaben (Lauf 49336021762); Guthaben laut SOLL 20:20 wieder da, Zeile bleibt offen
  in anfrage.txt, dazu frage-name-wortfang-1. Läufe nie parallel starten (nur dispatch, wenn kein Lauf „Konzept-Gegenlesen“ läuft). Ergebnisse: docs/qualitaet/gegenlesen/<frage>.md auf cznay1.
- Name: „Wortfang“ fällt nach SOLL 19:50 durch; Claude-Vorschlag „Etiqo“ (marke/namen.md). Nach Astra-Einigung: Anzeigename, Texte, Logo umstellen (Ordner/Bundle intern egal).
- CI-Lauf 49336086454 (erste Übersetzung des Swift-Codes) wartet auf macOS-Rechner. Danach Fehler beheben, dann Prägeband in Stil.swift einbauen.

## Meilensteine (Schätzungen)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | erledigt |
| Entwürfe + Astra-Abstimmung, Platz 1 | 16.12.2026 | ja |
| Bau erste Fassung (8 Sprachen) | 21.12.2026 | ja |
| Prüflauf + TestFlight | 23.12.2026 | ja |
| Rückmeldung eingearbeitet | 08.01.2027 | ja |
| App-Store-Texte/Bilder 8 Sprachen | 15.01.2027 | ja |
| Veröffentlichung im App Store (nach Ja des Inhabers) | 29.01.2027 | ja |

## Code-Stand (14.12.2026, erste Fassung, noch nie kompiliert)
Kein Mac in der Arbeitsumgebung: Swift ist nur offline geprüft, der erste CI-Lauf steht aus (Commits mit `[skip ci]`).

**Was es gibt** (`Apps/Wortfang`, XcodeGen `project.yml`, Bundle `com.nielspiter.wortfang`, Proxy-ID `wortfang`):
- Einstieg über `CoreRoot`/`CoreServices`; Fragebogen (Lernsprache aus 8, Anlass, Niveau, Minuten/Tag), Plan-Seite, dann Hauptbereich.
  Aufbau-Variante im Rezept: shell floating · Fortschritt counter · Antworten tiles · Titel links · Bezahlseite calm · Analyse rings.
- Eigene Fünfer-Leiste (`Views/RootView.swift`): Heute · Szenen · Fangen (Kamera, Mitte) · Wörter · Ich.
- Heute: Serie, Tagesrunde mit 1 Tipp startbar, Karteikasten mit 5 Fächern als Fortschrittsbild (kein Ring), „Neue Wörter fangen“, letzte Szenen.
- Tagesrunde (`Views/RoundView.swift`, Logik `Lernlogik.swift`): 10–15 Aufgaben aus fälligen Wörtern (aufgefüllt mit neuen): Bedeutung → Wort,
  Hören → Wort (iOS-Stimme `Aussprache.swift`, auch langsam), Satz aus Kacheln legen, Paare. Fehler: Wort kommt am Rundenende noch einmal,
  Fach −1, morgen wieder dran; keine Sperre, keine Energie. Zähler „3 / 14“, Schließen jederzeit.
- Wiederholung 1–3–7–14–30 Tage (`Wiederholung`), Serie mit einem freien Tag je Kalenderwoche (`Serie`).
- Fangen: `ScanFlowView` (Auswertung startet nach dem Auslösen) → Ergebnis mit Sicherheitsstufe (`ConfidenceBadge`), „Bitte prüfen“, Wort ändern/löschen,
  Titel, „Als Szene sichern“ (Foto → Szene in 3 Tipps). Text-Fotos (Speisekarte, Schild): Zeilen mit Übersetzung, wenn die KI `kind: text` meldet.
- Szenen (eigene oben, Startpaket darunter), Szene mit Foto, Wörtern, Aussprache, Umbenennen/Löschen. Wörter: Suche, Filter (alle/heute dran/bitte prüfen), Fach-Zeichen.
- Ich: Lernsprache, Minuten/Tag, tägliche Erinnerung (lokal), Sprache der App („Wie das iPhone“ + 8, sofort), Abo, Datenblatt, `CoreSettingsView`.
- Speicher nur auf dem iPhone: `WortSpeicher` (JSON in Application Support, Fotos als JPEG daneben), keine SwiftData.
- Startpaket `Resources/Startpaket.json`: 12 Szenen × 6 Wörter, je Wort Artikel, Grundform, Mehrzahl, gleichbedeutender Satz in **de, en, it, fr, es**
  (Italienisch vollständig; jede dieser 5 als Lern- und Übersetzungssprache nutzbar). pt, nl, pl: noch kein Startpaket (Hinweis in „Szenen“, Fotos gehen).
- Bezahlseite: `wortfang.premium.yearly` 49,99 €/Jahr, `wortfang.premium.monthly` 8,99 €/Monat (nur Beispielpreise im Code), 7 Tage Test, 3 Gratis-Fotos;
  Startpaket und Tagesrunde immer gratis.
- Texte: 189 Schlüssel in de, en, fr, es, it, pt, nl, pl (`Localizable.strings`, `InfoPlist.strings` mit Kamera-, Mikrofon-, Spracherkennungs-Text).
- Aussehen zentral in `Sources/Stil.swift` (Platzhalter-Farben Tannengrün/Signal-Orange); der gewählte Entwurf aus `entwuerfe/` wird dort eingesetzt.
- Proxy-Rezept `proxy/src/recipes/wortfang.ts` + Test `proxy/test/wortfang.test.ts`; `docs/wortfang/privacy.html`, `support.html` (Platzhalter für Name/E-Mail);
  `screenshots.txt`; Wortfang in `scripts/aktive_apps.txt` eingetragen (wie Nachtbuch), sonst baut die CI die App nicht.

**Offline-Prüfungen (14.12.)**
- `python3 scripts/check_strings.py`: Übersetzungen OK (nur Hinweise „unbenutzt“ für dynamische Schlüssel `lang.*`, `starter.*`, `tab.*`).
- `cd proxy && npm test`: 95 von 95 grün (3 neue für wortfang); `npm run typecheck`: ohne Fehler.
- `koordination/zugang1/kernimport.py HEAD Wortfang`: 19 Dateien, 0 auffällig.
- `koordination/zugang1/quellwaechter.py HEAD Wortfang`: Teil 2 (Quelltext-Wächter in Tests) 0 Treffer; Teil 1 meldet 2 Treffer zu
  `DataSheetTests` – diese Tests gibt es in Wortfang nicht (Menüwahl meldet dieselben 2), also nicht zutreffend.
- Syntax aller 19 Swift-Dateien mit tree-sitter-swift geparst: 0 Fehler (ersetzt keinen Compiler).

**Offen**
- Erster CI-Bau (Kompilierfehler möglich, siehe Risiken). Danach Bildschirmfotos.
- Sprechen-Aufgabe mit Spracherkennung auf dem iPhone (SOLL P7) fehlt noch; Texte für Mikrofon/Spracherkennung sind schon da.
- „3 Fotos je Tag gratis“ (SOLL V2): der Kern kennt nur eine Gesamtzahl → jetzt 3 insgesamt (Wunsch an den Kern in APP.md).
- Reise-Modus (V4), Startpaket pt/nl/pl, Prüfliste 200 Alltagswörter je Sprache (Artikel/Geschlecht), Entwurf aus `entwuerfe/` in `Stil.swift` einsetzen,
  App-Symbol (Platzhalter), Fragebogen-Texte des Kerns folgen der iPhone-Sprache (Kern hat nur de/en).

**Risiken für den ersten Kompilierlauf**
- Nie kompiliert: Tippfehler in Typen/Argumenten möglich; besonders `@Observable`-Speicher (`WortSpeicher`), generische `RundenPlan.baue(…, rng:)`,
  `ScanFlowView<CaptureResult, CatchResultView>`, `FlowLayout` aus dem Kern, `Section`-Kopf/Fuß-Schreibweise.
- Tests lesen `Startpaket.json`/`DemoFang.json` aus `Bundle.main` (gehostete Tests wie bei Menüwahl).
- Achtung Zweig: Die Entwurfs-Commits 1123a10d und baeba4a8 haben Code, Proxy-Rezept und den CI-Eintrag versehentlich gelöscht
  (wiederhergestellt mit 46aab916 und 16d6d298). Vor jedem Entwurfs-Commit nur `Apps/Wortfang/entwuerfe/` aufnehmen
  (`git commit -- Apps/Wortfang/entwuerfe`) und danach prüfen: `git ls-tree -r --name-only HEAD Apps/Wortfang/Sources | wc -l` muss 18 sein.
