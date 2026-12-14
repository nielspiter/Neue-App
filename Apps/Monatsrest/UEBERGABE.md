# Übergabe: Monatsrest (Projekt „haushaltsbuch“)

Chat: „1 App-Programmierung › Haushaltsbuch“ (Konto 2, Startauftrag `koordination/start/haushaltsbuch.md` auf cznay1) · Zweig `claude/haushaltsbuch-leitbild` (von `claude/project-thread-hebc7k`)
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-haushaltsbuch · Entscheidungen: `koordination/entscheidungen/haushaltsbuch.md` (cznay1)
Nachfolger ab 14.12.2026 ca. 22:00 Wien: „1 App-Programmierung › Haushaltsbuch (Teil 2)“ (session_017o49zBhgb4gWVDE2V2hH2h); Wecker „Wecker › Haushaltsbuch (Teil 2) (stündlich)“ (trig_01WbWgHLkHp28QXTj3E3w31m) zeigt auf ihn. Keinen weiteren anlegen.
Offen jetzt: Prüflauf CI 49339122146 (claude/haushaltsbuch-leitbild) auswerten und grün machen.

## Stand (neueste oben)
- 14.12.2026 ca. 21:50 Wien: **Erster Stand gebaut** (nicht kompiliert): eigene Menüleiste, Monat (Tagesstreifen), Tippen (3 Tipps + Rückgängig),
  Bon über Kern-`ScanFlowView` mit `recipeID: "receipt"`, Buchungen, Töpfe (Gläser mit Heute-Strich), Fix (Kalender, als bezahlt buchen), Profil
  (Satz zum Monat, Stilwahl `MRStil`, Sprache, CSV), 248 Texte × 8 Sprachen (`werkzeuge/texte.py`), 10 Tests, `docs/monatsrest/`.
  Prüflauf: `scripts/aktive_apps.txt` auf DIESEM Zweig nur `Monatsrest` (nie in den Sammelzweig übernehmen). Astra wartet auf OpenAI-Guthaben.
  Offen: Bon-Grenze zählt die App selbst; Stilwechsel wirkt auf Kern-Bildschirme erst nach Neustart; andere Stile ohne eingebettete Schriften;
  Platzhalter Name/Anschrift in docs/monatsrest/*.html (Inhaber).
- 14.12.2026 ca. 20:45 Wien: **Entwürfe fertig** (`entwuerfe/`: 5 Grundstile, Empfehlung „Überweisungsträger“ #E0521F, Geologica/Reddit Sans/Reddit Mono,
  0-px-Ecken, Ziffern-Kästchen; 7 Bildschirme × 5, Platz 1 überall Variante 2; Bauvorlage `theme-platz1.md`). Stilregister + Entwurfs-Frage
  (`fragen/haushaltsbuch-entwuerfe.json`, erledigt – vorab freigegeben) auf cznay1. Astra Runde 1 blind angefragt: `frage-design-monatsrest-1a/1b/1c`
  (Ergebnis `docs/qualitaet/gegenlesen/frage-design-monatsrest-1a.md` usw.), Astra-Entwürfe `frage-design-monatsrest-entwurf-1`. Blinde Zweitbewertung
  (Unter-Agent) → `entwuerfe/pruefer_runde1.json`. Bau mit Platz 1 läuft (Unter-Agent).
- 14.12.2026 ca. 20:15 Wien: Leitbild (`LEITBILD.md`: Finanzguru gesamt, Money Manager für Hand-Eingabe, YNAB US-Maßstab), Soll (`SOLL.md`),
  Proxy-Rezept `proxy/src/recipes/receipt.ts` + `proxy/test/receipt.test.ts` (95 Proxy-Tests grün), Rechenlogik `Sources/Budget.swift`
  (Abrechnungsmonat ab Gehaltstag, Monatsrest, pro Tag, Fixkosten-Fälligkeiten, Kündigungsfrist, Betrag-Eingabe), `Sources/BudgetStore.swift`
  (JSON lokal, Dateischutz, CSV), `Tests/MonatsrestTests.swift` (8 Tests, nicht kompiliert). Entwürfe laufen (Unter-Agent, `entwuerfe/`),
  Astra-Entwurfsauftrag `frage-design-monatsrest-entwurf-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1) → Ergebnis
  `docs/qualitaet/gegenlesen/frage-design-monatsrest-entwurf-1.md`; danach Astra-HTML nach `entwuerfe/astra/` rendern.
- 14.12.2026 19:45 Wien: Start, Name Monatsrest (Annahme), Projektseite, Hürde (Bonfoto → KI) in `koordination/HUERDEN.md`.

## Nächste Schritte
1. Entwürfe prüfen (Bilder ansehen), zweiter Bewerter blind (Unter-Agent), Stilregister-Zeilen eintragen (cznay1), Frage
   `koordination/projektseite/fragen/haushaltsbuch-entwuerfe.json` (status „erledigt – vorab freigegeben“ nach Abstimmung).
2. Astra Runde 1 blind über alle Entwürfe (eigene + Astra), bis zu 3 Runden → `entwuerfe/abstimmung.md`.
3. Bau mit Platz 1: `project.yml`, `Recipe.swift`, `L10n.swift`, eigener Stil (zentral, austauschbar), Monat/Buchungen/＋/Töpfe/Fix/Profil,
   Bon-Foto über Kern-Kamera + Rezept `receipt`, Bezahlseite, 8 Sprachen (`werkzeuge/texte.py` wie Wegbuch), check_strings.
4. Steuerung: `Monatsrest` in `scripts/aktive_apps.txt`, Zeile in `docs/VARIANTEN.md`; Proxy veröffentlichen (Rezept `receipt`).
5. Ein Prüflauf → Testversion.

## Meilensteine bis zum App Store (Schätzungen)
| Meilenstein | Datum | Status |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | erledigt |
| Entwürfe mit Astra, Platz 1 | ca. 16.12.2026 | in Arbeit |
| Bau erster Stand (8 Sprachen) | ca. 19.12.2026 | Rechenlogik fertig |
| Erste Testversion (TestFlight) | ca. 23.12.2026 | offen |
| Rückmeldung eingearbeitet | ca. 10.1.2027 | offen |
| Store-Texte, Fotos, Datenschutz | ca. 20.1.2027 | offen |
| Ja des Inhabers, Einreichen | ca. 27.1.2027 | offen |
| Veröffentlichung im App Store | ca. 3.2.2027 | offen |
