# Übergabe Rondaro (Ordner Autolupe, Projekt fahrzeugcheck) – Konto 2, „1 App-Programmierung › Fahrzeug-Check (Teil 3)“

Stand 15.12.2026 ~05:00 Wien (Teil 3 läuft). Zuerst koordination/WUENSCHE_INHABER.md (cznay1) lesen. Zweig `claude/fahrzeugcheck-leitbild` (von `hebc7k`), Lauf-Zweig `claude/fahrzeugcheck-lauf` (Wegwerf: `scripts/aktive_apps.txt` = nur
Autolupe; nach jedem Fix `git checkout claude/fahrzeugcheck-lauf && git merge --no-edit claude/fahrzeugcheck-leitbild && git push`, dann
`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/ci.yml/dispatches -f ref=claude/fahrzeugcheck-lauf`; höchstens 3 echte Bau-Läufe am Tag).
Projektseite: `koordination/projektseite/projekte/fahrzeugcheck.json` (cznay1, Listen vollständig überschreiben). Entscheidungen/Annahmen: `koordination/entscheidungen/fahrzeugcheck.md`.

## Stand 24.12.2026 (Prüfung mit frischem Blick)
- Datenverlust: Ist `garage.json` beim Start da, aber gesperrt, schreibt `GarageStore` nichts darüber, liest beim Öffnen erneut und führt beides zusammen
  (`isLocked`, `reloadIfLocked`, `merged`).
- Sprache des Kerns über `CoreText.apply` (statt `CoreStrings`); die Auswertung antwortet in der Sprache, die iOS für die App zeigt (`LupeLanguage.shownCode`).
- Bezahlseite nennt die Tagesgrenze (`paywall.b.walks`, `Rules.dailyAnalysisCap`); kein „∞“ mehr.
- Größte Schrift: `LupeStack`/`LupeSpacer` stellen Zeilen untereinander, `LupeType.largestSize` begrenzt Titel, die App insgesamt endet bei der Stufe
  „accessibility3“. Lange Wörter tragen weiche Trennstriche (`\U00AD` in den .strings); beim Vergleichen von Texten daran denken.
- Farben: Knopfgrün #00846C (D5 nannte #008F75, das liegt mit weißer Schrift unter 4,5:1), Punkt „ohne Befund“ dunkler (über 3:1).
- `scripts/aktive_apps.txt` nennt auf diesem Zweig jetzt nur Autolupe (Regel im BAUHANDBUCH); der Wegwerf-Lauf-Zweig ist dafür nicht mehr nötig.
- Offen: Beispielbild ist weiter selbst gerechnet (D4). Ein echtes, frei nutzbares Foto braucht Quelle und Lizenz in `qa/beispielfotos/Autolupe/LIZENZEN.md`.

## Stand 22.12.2026 abends (Vorprüfung Teil B, N1–N8 behoben)
- Sätze zu Station und Bericht nur über `Model/StationText.swift`; Messwert-Auffälligkeiten (Warnleuchte, Profil, Tacho) über `Inspection.issues`.
  So sagen Station, Karte, Bericht, PDF und Vergleich dasselbe. `Inspection.listedKm` füllt der Speicher aus dem Auto.
- Rundgang aus Karte oder Bericht öffnen: `resumeInspection(Rundgang-ID)`, nie über das Auto.
- FIN-Tabellen nur mit Beleg (`ZAHLEN.md`); „passt nicht“ nur bei eindeutigem Widerspruch, sonst „konnten wir nicht abgleichen“.
- Proxy-Rezept Fassung 3 (Warnleuchten nur bei laufendem Motor, Tacho-Toleranz), Schema unverändert. Muss veröffentlicht werden (`proxy.yml`).

## Stand 22.12.2026 (Funktions- und Designprüfung umgesetzt)
- Karte: `Views/TopViewMap.swift` (Zeichnung `CarDrawing` im Raster 100 × 220, `CarMap`), Bausteine: `Views/Bausteine.swift` (Urteil, Betrag, Kapsel-Schalter,
  Befund-Zeile, Foto mit Ring, Fortschrittslinie). Farben nur in `Style/Pruefbericht.swift` (Stil `frischluft`; neu `btn`, `pin`, `dot`, `ring`, `thumb`).
- Fundstelle je Befund: Proxy-Rezept Fassung 2 (`photo`, `spot_x`, `spot_y`); ältere App-Fassungen lesen die Felder nicht. Der Proxy muss dafür
  neu veröffentlicht werden (`proxy.yml`); ohne neue Fassung zeigt die App keinen Ring, alles andere geht.
- Urteil: `Rules.verdict` braucht 9 Stationen samt Motorraum, Innenraum, Reifen; Warnleuchte, Tacho-Abweichung oder unsicherer ernster Verdacht = „Erst klären“.
- Beispiel: nur Station „Kotflügel vorn rechts“ (`StationAnalysis.sample`), Bild `Resources/DemoPhotos/demo-scan.jpg` (mit KI erzeugt,
  siehe `BILDNACHWEISE.md`). Beim Austausch `DemoData.Sample.spot` neu vermessen.
- Texte direkt in `Resources/<sprache>.lproj` pflegen (das alte `werkzeuge/texte.py` ist entfernt). Kern-Texte der App: Schlüssel `core.*`, `AppRecipe.ownCoreKeys`.

## Stand 18.12.2026 17:00 Wien (Konto 1, besitzer, ohne Wecker)
Erledigt: Übersetzungen gegengelesen (UEBERSETZUNG_GEPRUEFT.md), STORE.md (8 Sprachen, `python3 store/pruefen.py`), BEGRUENDUNG.md, VORSTELLUNG.md,
APP.md Standardabfrage, ZAHLEN.md (WMI/Werke geprüft), 14 Bildschirmfotos (`docs/screenshots/Autolupe-*`, Schalter `-shotOpen report|vin`, `-al.stil`),
„1 Befund“ (Schlüssel `*.one`), Beispiel-Bestand frisch je Foto. Prüflauf 50313920732 grün. App-ID bei Apple angelegt (Lauf 50254042633).
**Einziger Rest vor TestFlight:** App-Eintrag in App Store Connect (nur Niels, koordination/FUER_NIELS_AM_ENDE.md). Danach:
`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/fahrzeugcheck-lauf -f inputs[app]=Autolupe`
(vorher prüfen mit Lauf „Apple einrichten“ auf claude/fahrzeugcheck-leitbild: Zeile „✓ Autolupe“).

## Erledigt
- APP.md, VERLAUF.md, LEITBILD.md (carVertical DE 4,7★; US CARFAX 4,9★), SOLL.md (Nische Foto-Rundgang + VIN offline, ohne Datenkauf; Variante classic|segments|tiles|mittig|
  straightToScan|calm|checklist|none|timeline|filled|rounded,solid|grouped|default,heavy; §11 Marke und Gestaltung), Hürden in koordination/HUERDEN.md.
- Entwürfe `entwuerfe/` (5 Stile, Empfehlung „Prüfbericht“ #D9381E Bai Jamjuree/Antonio/Fragment Mono; 7 Bildschirme × 5; Platz 1 überall Variante 2; blinder Zweitprüfer;
  bewertung.md, theme-platz1.md), Frage `fragen/fahrzeugcheck-entwuerfe.json` (erledigt – vorab freigegeben), Stilregister eingetragen.
- Testversion 1 Quelltext (Sources/, Tests 21, 8 Sprachen 303 Schlüssel, proxy/src/recipes/autolupe.ts + 7 Tests, docs/autolupe/). Offline grün.
- Prüflauf 1 (49343009122): App-Code übersetzt, nur Tests rot (Hilfsfunktion mit Vorgabewerten) → behoben (Commit auf leitbild), Prüflauf 2 = 49390760386 gestartet.
- Teil 2: Kamera-Scan der FIN (`Sources/Model/VinScan.swift` reine Logik + `Sources/Views/VinScannerView.swift` VisionKit DataScanner, Knopf in VinView,
  3 Tests), Beispiel-Bestand 8 Sprachen (`demo.N.t/r/q`), `ZAHLEN.md` (feste Zahlen mit Quelle/Stand). Noch NICHT im Lauf-Zweig (Lauf 2 läuft auf älterem Stand).

## Teil 3 erledigt (15.12. ~00:45)
- Stil v2.2 + v2.3 in App UND Entwürfen: `Lupe.warn/warnSoft` (Korall nur für Mängel), FIN ohne Kästen, feine Linien, flache Leiste ohne
  schwebenden Knopf (Start = Hauptaktion Garage, laufender Rundgang als schmale Zeile), Garage leicht (Auto + große Zahl + Knopf, Rest „Einzelheiten“),
  heller Sucher, Vergleich 3 Kennzahlen, Label 13 pt, Checkliste grau statt durchgestrichen. Neue Texte `garage.newCar`, `garage.details` (8 Sprachen).
  Blinde Prüfung v2.2: 7/10 → Hinweise in v2.3 umgesetzt (bewertung-v2.md). **Ungeprüft kompiliert.**
- Name **Rondaro** (marke/einigung-name.md): Anzeigename, Kamera-Text, alle Texte, PDF-Name. Ordner/Target/Bundle bleiben „Autolupe“.
- cznay1: Frage fragen/fahrzeugcheck-entwuerfe-v2.json neu (v2.3-Bilder), Astra frage-symbol-rondaro-1 eingereiht, entwurf-1 überholt,
  projekte/fahrzeugcheck.json, entscheidungen, WUENSCHE, an-steuerung.

## Sofort als Nächstes
1. Prüflauf 5 = **49451461335** (Startseite Flanke + Symbol; 2 von 3 Läufen am 15.12.) auswerten. Lauf 4 = 49406153092 grün (Stil v2.3 + Name). TestFlight wartet auf den App-Eintrag bei Apple (Frage fahrzeugcheck-appstore-eintrag, Hürde
   eingetragen; Bundle com.nielspiter.autolupe, Name „Rondaro: Gebrauchtwagen prüfen“, SKU rondaro). Antwort in koordination/projektseite/antworten/ prüfen;
   bei „Erledigt“: `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/fahrzeugcheck-lauf -f inputs[app]=Autolupe`
   (Lauf-Zweig vorher mergen; Merge löst selbst einen CI-Lauf aus, NICHT zusätzlich ci.yml dispatchen; Läufe 15.12.: 1 von 3 verbraucht).
   Seit Lauf 4 nur noch Pillen-Knöpfe geändert (ungeprüft kompiliert, harmlos).
2. Astra erledigt (15.12. ~05:00): Startseite = gemeinsame Wahl „Flanke“ (entwuerfe/abstimmung.md, App GarageView.lightCarFile, ungeprüft kompiliert –
   neue Texte garage.lastWalk/newWalk; Menu im Kopf). App-Symbol = Synthese Astra A + 12-Punkte-Ring (marke/einigung-symbol.md, icon.png ersetzt).
   Weitere Bildschirme (Bericht, Rundgang) bei Bedarf mit Astra nach demselben Prinzip (eine Aufgabe je Bildschirm) – nächster Astra-Auftrag möglich.
3. Videos: 44 da; neue video-47… einarbeiten (Bildschirm-Katalog), Ampel-Statuskarten/Bericht-Reiter prüfen.
4. Offen im Code: ZAHLEN.md (WMI-Liste, VW-Werke, USA-Laufleistung; Feld Kraftstoff fehlt → Spanne je Kraftstoff); Datenschutz: Verantwortlicher fehlt (Hürde).
5. Freie Modelle (qa/frei_llm.py) für Übersetzungs-Gegenlesen (Aufgabe 21).

## Meilensteine (Schätzung)
Testversion 1 TestFlight 18.12. (Stil v2.2) · Name+Logo mit Astra, Testversion 2 21.12. · Store-Texte 30.12. · Einreichen (nach Ja, Hürden erledigt) 8.1.2027 · Veröffentlichung 15.1.2027

## Werkzeuge (Scratchpad geht verloren – neu anlegen)
cznay1 als Worktree: `git worktree add <pfad> origin/claude/project-thread-cznay1`, dort Commits mit [skip ci], vor Push `git fetch` + `git rebase`; Konflikte in
HUERDEN.md/an-steuerung.md/anfrage.txt durch Behalten beider Seiten lösen.
