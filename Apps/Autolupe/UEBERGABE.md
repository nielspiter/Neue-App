# Übergabe Autolupe (Projekt fahrzeugcheck) – Konto 2 → „1 App-Programmierung › Fahrzeug-Check (Teil 3)“

Stand 14.12.2026 ~23:45 Wien (Ende Teil 2). Zuerst koordination/WUENSCHE_INHABER.md (cznay1) lesen. Zweig `claude/fahrzeugcheck-leitbild` (von `hebc7k`), Lauf-Zweig `claude/fahrzeugcheck-lauf` (Wegwerf: `scripts/aktive_apps.txt` = nur
Autolupe; nach jedem Fix `git checkout claude/fahrzeugcheck-lauf && git merge --no-edit claude/fahrzeugcheck-leitbild && git push`, dann
`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/ci.yml/dispatches -f ref=claude/fahrzeugcheck-lauf`; höchstens 3 echte Bau-Läufe am Tag).
Projektseite: `koordination/projektseite/projekte/fahrzeugcheck.json` (cznay1, Listen vollständig überschreiben). Entscheidungen/Annahmen: `koordination/entscheidungen/fahrzeugcheck.md`.

## Erledigt
- APP.md, VERLAUF.md, LEITBILD.md (carVertical DE 4,7★; US CARFAX 4,9★), SOLL.md (Nische Foto-Rundgang + VIN offline, ohne Datenkauf; Variante classic|segments|tiles|mittig|
  straightToScan|calm|checklist|none|timeline|filled|rounded,solid|grouped|default,heavy; §11 Marke und Gestaltung), Hürden in koordination/HUERDEN.md.
- Entwürfe `entwuerfe/` (5 Stile, Empfehlung „Prüfbericht“ #D9381E Bai Jamjuree/Antonio/Fragment Mono; 7 Bildschirme × 5; Platz 1 überall Variante 2; blinder Zweitprüfer;
  bewertung.md, theme-platz1.md), Frage `fragen/fahrzeugcheck-entwuerfe.json` (erledigt – vorab freigegeben), Stilregister eingetragen.
- Testversion 1 Quelltext (Sources/, Tests 21, 8 Sprachen 303 Schlüssel, proxy/src/recipes/autolupe.ts + 7 Tests, docs/autolupe/). Offline grün.
- Prüflauf 1 (49343009122): App-Code übersetzt, nur Tests rot (Hilfsfunktion mit Vorgabewerten) → behoben (Commit auf leitbild), Prüflauf 2 = 49390760386 gestartet.
- Teil 2: Kamera-Scan der FIN (`Sources/Model/VinScan.swift` reine Logik + `Sources/Views/VinScannerView.swift` VisionKit DataScanner, Knopf in VinView,
  3 Tests), Beispiel-Bestand 8 Sprachen (`demo.N.t/r/q`), `ZAHLEN.md` (feste Zahlen mit Quelle/Stand). Noch NICHT im Lauf-Zweig (Lauf 2 läuft auf älterem Stand).

## Sofort als Nächstes
0. Auftrag 23:05 „Varianten überarbeiten“ (SOLL 22:55 leicht/modern, 23:00 kein Beige) läuft: alte Entwürfe in `entwuerfe/alt/`, neu 3 Stile in `entwuerfe/gen.py`
   (Signal, Glasklar, Frischluft; `--ink/--onink/--draw/--lt` neu), Bilder `entwuerfe/bilder/`, Bewertung `entwuerfe/bewertung-v2.md`. App-Stil zentral in
   `Sources/Style/Pruefbericht.swift`: neue Fälle `.signal/.glasklar/.frischluft`, Standard **.frischluft**, `light`-Modus (Systemschrift, keine Versalien, Zahlen mit
   gleich breiten Ziffern), `Lupe.draw/ink/onInk`. **Ungeprüft kompiliert** (Lauf 3 enthält das noch nicht).
   Nächster Schritt v2.2: die 6 Pflicht-Verbesserungen aus bewertung-v2.md in gen.py UND in den Swift-Bildschirmen (FinStrip ohne Kastengitter, Segmente fein,
   Warnfarbe ≠ Mint: eigenes `warnHex` #FF5A4E für Befunde statt `Lupe.ac`, flache Menüleiste ohne schwebenden Knopf in RootView, Garage entschlacken),
   neu rendern (`python3 gen.py && node render.js`), erneut blind prüfen (Unter-Agent), dann Frage `koordination/projektseite/fragen/fahrzeugcheck-entwuerfe-v2.json`
   (cznay1) neu aus entwuerfe.json erzeugen. Astra-Auftrag `frage-design-autolupe-v2-1` steht in anfrage.txt; Ergebnis einarbeiten, gemeinsame Abstimmung ≤ 3 Runden.
1. Prüflauf 3 = 49392083950 (Lauf-Zweig 5cdc8ecb, Kamera-Scan der FIN; Lauf 2 abgebrochen) auswerten: `gh api repos/nielspiter/Neue-App/actions/runs/<id>/jobs`,
   Log „App bauen (Autolupe)“, `grep error:`. VinScannerView (VisionKit) ohne Mac geschrieben. Heute 3 Läufe verbraucht → nächster Lauf ab 15.12. (dann mit Stil v2.2).
   Grün → TestFlight-Workflow (`testflight.yml`, Ordner Autolupe; App-Store-Connect-Eintrag fehlt evtl. → Hürde).
2. Astra Name/Entwürfe v1 (`frage-name-autolupe-1`, `frage-design-autolupe-entwurf-1`): Ergebnisse `docs/qualitaet/gegenlesen/frage-*-autolupe-*.md` abholen
   (Name gegen `marke/namen-claude.md`, Platz 1 Revisio); Einigung → Name, Markenidee, Logo, dann Ordner/Anzeigename. Läufe nie parallel dispatchen.
3. Videos: 44 da, Auftrag 22:15 in docs/leitbild/videos/auftraege.md (Nr. 2 CARFAX, Nr. 3 „Gebrauchtwagen selbst besichtigen“). Neue video-47… einarbeiten.
4. Offen im Code: ZAHLEN.md (WMI-Liste, VW-Werke, USA-Laufleistung offen; Diesel ≈ 17.000 km/Jahr → Spanne je Kraftstoff, Feld Kraftstoff fehlt);
   Ampel-Statuskarten/Bericht-Reiter aus Videos prüfen; Datenschutzseite: Verantwortlicher/Kontakt fehlen (Hürde Inhaber).
5. Freie Modelle (qa/frei_llm.py, Auftrag 23:15) für Übersetzungs-Gegenlesen nutzen.

## Meilensteine (Schätzung)
Testversion 1 TestFlight 18.12. (Stil v2.2) · Name+Logo mit Astra, Testversion 2 21.12. · Store-Texte 30.12. · Einreichen (nach Ja, Hürden erledigt) 8.1.2027 · Veröffentlichung 15.1.2027

## Werkzeuge (Scratchpad geht verloren – neu anlegen)
cznay1 als Worktree: `git worktree add <pfad> origin/claude/project-thread-cznay1`, dort Commits mit [skip ci], vor Push `git fetch` + `git rebase`; Konflikte in
HUERDEN.md/an-steuerung.md/anfrage.txt durch Behalten beider Seiten lösen.
