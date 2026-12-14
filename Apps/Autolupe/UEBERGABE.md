# Übergabe Autolupe (Projekt fahrzeugcheck) – Konto 2 → „1 App-Programmierung › Fahrzeug-Check (Teil 2)“

Stand 14.12.2026 ~22:05 Wien (Teil 2). Zweig `claude/fahrzeugcheck-leitbild` (von `hebc7k`), Lauf-Zweig `claude/fahrzeugcheck-lauf` (Wegwerf: `scripts/aktive_apps.txt` = nur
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
1. Prüflauf 3 = 49392083950 (Lauf-Zweig 5cdc8ecb, enthält Kamera-Scan; Lauf 2 wurde dadurch abgelöst) auswerten (`gh api repos/nielspiter/Neue-App/actions/runs/<id>/jobs`, Log des Jobs „App bauen (Autolupe)“, `grep error:`), Fehler beheben.
   VisionKit-Code (VinScannerView) ist ohne Mac geschrieben → zuerst auf `error:` darin achten. Heute 3. Lauf – weitere erst morgen.
   Grün → TestFlight-Workflow (`testflight.yml`, Ordner Autolupe; vorher Handbuch-Schritt TestFlight lesen; App-Store-Connect-Eintrag fehlt evtl. → Hürde „alle Apps“).
2. Astra (Guthaben wieder da, SOLL 20:20): Zeilen `frage-design-autolupe-entwurf-1` und `frage-name-autolupe-1` stehen in docs/qualitaet/gegenlesen/anfrage.txt (cznay1).
   Ergebnisse `docs/qualitaet/gegenlesen/frage-*-autolupe-*.md` abholen; Astra-HTML nach `entwuerfe/astra/` rendern (Muster `entwuerfe/render.js`), alle Entwürfe blind
   gemeinsam bewerten (bis 3 Runden), Platz 1 bauen. Name: Claude-Vorschläge `marke/namen-claude.md` (Platz 1 Revisio) gegen Astras; Einigung → Name, Markenidee, Logo
   (`marke/`), dann Ordner/Anzeigename umstellen (Name steht fest im Code; Werkzeug zum Tauschen fehlt). Lauf nur dispatchen, wenn kein Konzept-Gegenlesen-Lauf läuft.
3. Videos (SOLL 23:40, Variante C 45+15+15): 44 da; Auftrag 22:15 in docs/leitbild/videos/auftraege.md (Nr. 2 CARFAX, Nr. 3 „Gebrauchtwagen selbst besichtigen“).
   Neue video-47… abholen und in SOLL/Rundgang-Stationen einarbeiten. Bei 45/75 Videos + BILDSCHIRME.md: Funktionsliste, Bedienwege, Stile, Platz 1, Name, Logo nachprüfen (Notiz entwuerfe/abstimmung.md).
   Aus Videos schon sichtbar: Barcode-Scan der Fahrgestellnummer (bei uns fehlt Kamera-Scan → einbauen), Ampel-Statuskarten, Bericht-Reiterleiste.
4. Offen im Code: Kamera-Scan auch im Auto-Formular (CarFormView) anbieten; ZAHLEN.md: Profil + KBA belegt; offen WMI-Liste, VW-Werke, USA-Laufleistung; Diesel fahren ≈ 17.000 km/Jahr → Kilometer-Spanne je Kraftstoff (Feld Kraftstoff fehlt im Auto); Ampel-Statuskarten/Bericht-Reiter
   aus den Videos prüfen; Datenschutzseite: Verantwortlicher/Kontakt fehlen (Hürde Inhaber). VARIANTEN.md-Zeile ist bei der Steuerung gemeldet.

## Meilensteine (Schätzung)
Testversion 1 TestFlight 17.12. · Name+Logo mit Astra, Testversion 2 21.12. · Store-Texte 30.12. · Einreichen (nach Ja, Hürden erledigt) 8.1.2027 · Veröffentlichung 15.1.2027

## Werkzeuge (Scratchpad geht verloren – neu anlegen)
cznay1 als Worktree: `git worktree add <pfad> origin/claude/project-thread-cznay1`, dort Commits mit [skip ci], vor Push `git fetch` + `git rebase`; Konflikte in
HUERDEN.md/an-steuerung.md/anfrage.txt durch Behalten beider Seiten lösen.
