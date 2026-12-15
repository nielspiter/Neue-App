# Übergabe Astrologie (Projekt-id „astrologie“)

Stand 15.12.2026 ca. 03:30 Wien, Konto 2 („1 App-Programmierung › Astrologie“). Zweig: `claude/astrologie-leitbild` (von `claude/project-thread-hebc7k`).

| Nr. | Schritt | Status | Ergebnis |
|---|---|---|---|
| 1 | Branchenführer bestimmen, LEITBILD.md | erledigt 14.12. (Konto 1) | Co–Star (Reichweite), Vergleich Nebula (Umsatz) |
| 2 | Videos beauftragen | erledigt 14.12. (7 Links) | Mindestumfang 15 Videos + ≥ 40 Bewertungen noch offen (Nachtrag 19:30) |
| 3 | SOLL.md (Kein KI-Look, Marke, 4.3-Nutzen, Datenblatt) | erledigt 14.12. | Kern: Himmel per Kamera, Foto-Tagebuch mit Transit-Abgleich, alles auf dem Gerät |
| 4 | Name: Claude-Vorschläge | erledigt 14.12. | marke/namen-claude.md, Platz 1 „Sextant“ |
| 5 | Name: Astra unabhängig | eingereiht 14.12. | `frage-name-astrologie-1` in docs/qualitaet/gegenlesen/anfrage.txt (cznay1); Ergebnis kommt als docs/qualitaet/gegenlesen/frage-name-astrologie-1*.md |
| 6 | Horoskop-Rechnung auf dem Gerät | erledigt 14.12. (Swift noch nicht in der CI übersetzt) | Sources/Astro/Ephemeris.swift + Chart.swift, Tests/EphemerisTests.swift; Python-Referenz tools/astro_ref.py, gegen PyEphem geprüft (max. 0,17°) |
| 6b | Himmel per Kamera (Höhe/Azimut, Mond-Parallaxe, Bildschirm-Projektion) + Tagestransite mit Gewichtung | erledigt 14.12. (Swift noch nicht übersetzt) | Sources/Astro/Sky.swift, Transits.swift; tools/sky_ref_test.py: Höhe max. 0,16°, Mond 0,12° gegen PyEphem |
| 6c | Logo/Symbole Claude Runde 1 | erledigt 14.12. | marke/logo-claude/ (Sextant-Bogen = Empfehlung, Sextant-S, Vela-Flamme) |
| 7 | Name **Aspekta** gewählt (2 Runden, marke/abstimmung.md); Markenidee + Akzent Mitternachtsblau #1B2550 (Stilregister) | erledigt 15.12. | |
| 7b | Symbol: Claude v2 in marke/logo-v2 (Empfehlung aspekt-a.svg), Astra frage-symbol-astrologie-1 eingereiht → blind gemeinsam wählen | in Arbeit | |
| 7c | Grundstile (≥ 5 nach Projektstandard + Astra) und Bildschirm-Entwürfe | offen | |
| 8 | App-Ordner (project.yml, Recipe, Views) als „Aspekta“ (Ordner Apps/Astrologie bleibt, Ziel/Modul „Aspekta“, Bundle com.nielspiter.aspekta), Proxy-Rezept `proxy/src/recipes/astrologie.ts` | offen | Modulname der Tests heißt vorläufig `Astrologie` |
| 9 | Bau bis Testversion, 8 Sprachen | offen | |

Nächster Schritt: Astra-Ergebnis abholen (`git show origin/claude/project-thread-cznay1:docs/qualitaet/gegenlesen/` nach „name-astrologie“ suchen),
blinde Bewertung beider Listen (Unter-Agent ohne Vorwissen), Name festlegen; parallel project.yml/Recipe anlegen (Vorlage Apps/Restlos, `.premium`).

Hürden (koordination/HUERDEN.md): Apple 4.3 (Astrologie = volle Kategorie), Name/Marke ungeprüft.

## Meilensteine (Schätzungen)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll fertig | 14.12.2026 ✔ |
| Name, Logo, Grundstile gewählt | 16.12.2026 |
| Entwürfe Platz 1 je Bildschirm | 18.12.2026 |
| Erste Testversion (TestFlight) | 28.12.2026 |
| 8 Sprachen, Prüfung nach Messlatte | 08.01.2027 |
| Veröffentlichung im App Store (Endziel, 4.3-Risiko) | 25.01.2027 |
