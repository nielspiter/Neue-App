# Übergabe Paket-Verfolgung (Arbeitsname „Paketlotse“) · Stand 14.12.2026 (Abend, Konto 2)

Auftrag: Startauftrag `koordination/start/paket.md` und Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md`, beide auf `claude/project-thread-cznay1`).
Projekt-id auf der Projektseite: `paket` (https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-paket). Zweig `claude/paket-leitbild`
(von `claude/project-thread-hebc7k`), Commits nur `[skip ci]`. Entscheidungen: `koordination/entscheidungen/paket.md` (cznay1).

## Stand
- Leitbild **pkge** (`LEITBILD.md`; App Store und pkge.net aus der Umgebung gesperrt → Suchauszüge, Unbelegtes „vermutet“).
- Video-Auftrag: 6 Videos in `docs/leitbild/videos/auftraege.md` (cznay1), Ablage `docs/leitbild/videos/Paketlotse/`.
- Inhaber-Ja: Sendungsnummer + Paketdienst dürfen zur Abfrage hinaus. Fehlt: Abfrage-Schlüssel (Frage `paket-schluessel`).
  Befund: DHL-Schnittstelle gibt Dritten nur 250 Abfragen/Tag und keine Erhöhung (DHL-Hilfe, Suchauszug 14.12.) → für die
  Veröffentlichung ein Sammeldienst (z. B. 17TRACK, Jahreskontingent ab ca. 119 $/Jahr laut Mitbewerber-Angabe, ungeprüft).
- `SOLL.md`: Menü Sendungen · Abholen · [＋] · Rücksendungen · Ich; Vorsprung Rücksende-Wächter + Abholen; Preis-Vorschlag
  9,99 €/Jahr, 1,99 €/Monat, gratis 5 offene Sendungen; Variante floating · segments · tiles · links · straightToScan · timeline ·
  calm · none · cards · outlined · block, gradient · grouped · default, heavy.

## Stand Bau (14.12.2026, Konto 1 Nachfolger)
- Annahme Paketdienst-Frage: Fassung 1 ohne Schlüssel (Erkennung am Muster, offizielle Seite auf Tipp, Stand per Fingertipp); Abfrage-Baustein später.
- Entwurfsseite Platz 1–4: https://claude.ai/artifact/9g6QJHjatFsMKWmnQCo28S (`entwuerfe/README.md`); neu aufgebaut 15:30 (5 Grunddesigns, je Bildschirm 5 Varianten inkl. pkge); gebaut mit den Empfehlungen, Grunddesign „Kontrast-Violett“.
- Code: `Sources/` (Carriers, Models, Recipe, L10n mit Sprachauswahl, 8 Bildschirme), `Tests/PaketlotseTests.swift`,
  8 Sprachen (Übersetzung zweites Modell). Prüflauf grün (Lauf 49292561459, Wegwerf-Zweig `claude/paket-lauf`, nie einmischen). App-ID `com.nielspiter.paketlotse` bei Apple angelegt;
  TestFlight wartet auf den App-Eintrag (Frage `paket-appstore-eintrag`), dann `testflight.yml` mit app=Paketlotse auf `claude/paket-lauf`.

## Stand Übergabe an Konto 2 (14.12.2026, 16:25 Wien)
- Store-Texte in 8 Sprachen (`STORE.md`), Datenschutz- und Hilfeseite `docs/paketlotse/` (Name/Adresse des Inhabers fehlen noch).
- Bildschirmfotos: Liste `screenshots.txt`; erster Lauf 49308387951 abgebrochen (BlobNotFound beim Hochladen), automatischer zweiter
  Versuch 49317510848 ebenfalls abgebrochen (App-Bau „cancelled“, vermutlich von einem anderen Lauf verdrängt) – Fotos noch nicht da, Lauf neu starten. Läufe nur über den Wegwerf-Zweig `claude/paket-lauf` (vorher `claude/paket-leitbild` einmischen).
- TestFlight wartet auf den App-Eintrag (Frage `paket-appstore-eintrag`); danach `testflight.yml`, app=Paketlotse, ref `claude/paket-lauf`.
- Offen: automatische Abfrage (Aufgabe 32, wartet auf Schlüssel), Inhaber-Wahl Entwurf (Frage `paket-entwurf`; laut Steuerung 14:56 „überall Platz 1“ = Empfehlungen).

## Stand Konto 2 (ab 14.12.2026 ca. 16:10 Wien, Übernahme bis Mi 16.12. 9:00)
- Übernahme gemeldet (VERLAUF, `koordination/meldungen/an-steuerung.md`). Wecker „Wecker › Paket-Verfolgung (stündlich)“ kommt von der Steuerung.
- Entwürfe Runde 2 nach SOLL.md 16:30–18:15: `entwuerfe/stil2/` (`gen_stil2.py` → `index.html`, `render.js` → Bilder). 5 eigene Grundstile
  (Briefmarke = Empfehlung, Frachtbrief, Packstation bei Nacht, Luftpost, Sortierband) im Stilregister (cznay1). Platz 1 je Bildschirm neu:
  Wochen-Ankunftsband, Abholschein, Stationen-Strich, Frist-Lineal, flache Menüleiste. Bewertung + Abstand: `entwuerfe/stil2/bewertung.md`.
- Blinde Gegenprobe (Claude-Unter-Agent): alle 8 Bildschirme „klar andere App“ als pkge, „Agentur“; Einwände eingearbeitet (Violett raus → Briefmarke).
- Astra Runde 1: Zeile `frage-design-paket-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1), wartet in der Schlange (max. 8 je Lauf).
  Nächste Runde: Ergebnis `docs/qualitaet/gegenlesen/frage-design-paket-1.md` lesen, eigene Zeile auf `# erledigt:` setzen, Stellungnahme
  bzw. Verbesserung, Runde 2 (höchstens 3), Ergebnis in `entwuerfe/stil2/abstimmung.md`, Entwurfs-Frage auf „erledigt – vorab freigegeben“.
- App umgebaut auf Platz 1 „Briefmarke“: `Sources/Views/Brand.swift` (Typo, Zackenrand, ArrivalBand, PickupTicket, StationStrip, DeadlineRuler),
  `Palette` in `Recipe.swift`, Start/Abholen/Retouren/Menüleiste/Zeilen neu, Schriften `Resources/Fonts` (OFL, `UIAppFonts` in project.yml),
  neue Texte in 8 Sprachen. Prüflauf: Wegwerf-Zweig `claude/paket-lauf` (Commit 9c1a3594, `scripts/aktive_apps.txt` dort nur Paketlotse).
- Sendung (Detail) umgebaut (Etikett-Kasten, `RouteStations`, Fahrplan-Zeilen), Commit nach dem Prüflauf 9c1a3594 – noch nicht gebaut:
  beim nächsten Prüflauf mit prüfen (Baum von claude/paket-leitbild auf claude/paket-lauf legen, dort `scripts/aktive_apps.txt` = Paketlotse lassen).
- Astra-Entwürfe (SOLL.md 18:35): Zeile `frage-design-paket-entwurf-1` (cznay1) gestellt; Bericht `docs/qualitaet/gegenlesen/frage-design-paket-entwurf-1.md`
  → HTML-Blöcke nach `entwuerfe/astra/` legen, mit Stil-Variablen rendern, dann alle Entwürfe gleichberechtigt bewerten (Claude + Unter-Agent + Astra, bis 3 Runden).
  Schlange staut (14 Zeilen, je Lauf 8) – an Steuerung gemeldet.
- Offen danach: Hinzufügen (Stempel „Erkannt“), Ich-Bildschirm, Einstieg; Bildschirmfotos neu.

## Stand 14.12.2026 17:30 Wien (Konto 2) – HIER WEITERMACHEN
1. **Astra Runde 1 ist da** (Bericht `docs/qualitaet/gegenlesen/frage-design-paket-1.md` auf cznay1, Zeile auf `# erledigt` gesetzt):
   Gesamtsieger unser Entwurf A „Briefmarke“, aber „zur Überarbeitung freigegeben“. Einigung + vollständige **Bau-Liste: `entwuerfe/stil2/abstimmung.md`**
   (9 Punkte: Start konkrete heutige Sendungen, Hinzufügen „Ändern“, Detail Quelle/Abrufzeit, Abholen Datum + Vollbild, Retouren ohne Lineal mit zwei Summen
   und nächster Handlung, Ich/Einstieg Wortwahl und ehrlicher Datensatz, Plus als Aktionsblatt, Zackenrand sparsamer).
   → Diese Liste zuerst in `entwuerfe/stil2/gen_stil2.py` (Entwurf) UND in der App umsetzen; dann Runde 2 an Astra (mit Astras eigenen Entwürfen).
2. **Astra-Entwürfe** (18:35): Zeile `frage-design-paket-entwurf-1` wartet in der Schlange (staut, gemeldet). Bericht → HTML nach `entwuerfe/astra/`, rendern, blind mitbewerten.
3. **NEU SOLL.md 19:40/19:50 (Marke und Gestaltung):** „Paketlotse“ ist ein deutscher Name → fällt durch. Reihenfolge: internationaler Name (Claude + Astra,
   SOLL.md 19:40 lesen) → Markenidee → Logo → Grundstile daraus → Bildschirme. Abschnitt „Marke und Gestaltung“ in SOLL.md anlegen, Ergebnis in `marke/`.
   Funktionen und Abläufe bleiben; Briefmarke-Aufbau bleibt Grundlage, Farben/Schrift ggf. an die Markenidee anpassen (nur `Palette`/`Typo`).
4. **Prüflauf grün** (14.12. 17:58 Wien, CI-Lauf 49339191382, Commit 34c8888d auf `claude/paket-lauf`): Bau + Tests mit Briefmarke-Umbau inkl. Sendungs-Bildschirm.
   Nächster Prüflauf genauso: Baum von claude/paket-leitbild per `git commit-tree` auf paket-lauf, dort `scripts/aktive_apps.txt` = nur Paketlotse, ohne [skip ci].

## Konto 1, 14.12. 20:25 Wien (ein Schritt)
- Bau-Liste Punkt 4 (Abholen) umgesetzt: `PickupFullscreen` in `Sources/Views/PickupView.swift`, Datum im `PickupTicket` (`Brand.swift`), 3 neue Texte in 8 Sprachen. **Noch nicht gebaut** – beim nächsten Prüflauf mitprüfen. Punkt 5 (Retouren: zwei Summen, nächste Handlung, Lineal raus; `Ledger.nextStep`) 21:25 umgesetzt, offen daraus: „angekommen“, Teilerstattung. Offene Punkte: 1–3, 6–9. Beides noch nicht gebaut.

## Stand 14.12.2026 22:50 Wien (Konto 2)
- Astra-Bau-Liste: 1 Start (Konto 2), 2 Hinzufügen (Konto 2), 4 Abholen und 5 Retouren (Konto 1, als Konto 2 3 h weg war) gebaut; offen 3 Detail-Feinheiten
  (Quelle/Abrufzeit, „Als erhalten markieren“), 6 Ich, 7 Einstieg, 8 Plus-Aktionsblatt, 9 Zackenrand sparsamer. Prüflauf 9ff6ffb0 (1/4/5) grün
  (Lauf 49384767943, 23:03 Wien); Punkt 2 (Hinzufügen) ist danach gekommen und noch nicht gebaut.
- Astras eigene Entwürfe: `entwuerfe/astra/` (16 Bilder). Nächster Schritt Design: blinde Runde 2 über ALLE (unsere überarbeiteten + Astras).
- NAME hat Vorrang (SOLL.md 22:00): Claude-Vorschläge `marke/namen-claude.md` (Platz 1 Stampo, 2 Paqo, 3 Colibox); Astra-Auftrag `frage-name-paket-1`
  (cznay1, eigene 8 Namen + Bewertung aller + 3 SVG-Symbole). Danach: Name übernehmen (ohne Rückfrage), Markenidee, Symbol, Stil anpassen, `marke/` füllen,
  Namensrisiko in koordination/HUERDEN.md.

## Stand 15.12.2026 00:05 Wien (Konto 2) – HIER WEITERMACHEN
- Name **Pakuno** (marke/README.md), Design „Leicht“ nach koordination/DESIGN_STANDARD.md (Palette in Recipe.swift, Typo = Systemschrift in Brand.swift),
  Prüflauf 47502a5b grün (Lauf 49408746454). Entwurf „Leicht“ in `entwuerfe/leicht/` blind geprüft (bewertung.md: bestanden, 5 Verbesserungen);
  Astra Runde 2 erledigt: Einigung auf unseren Entwurf in Pink (entwuerfe/stil2/abstimmung.md, Abschnitt „Runde 2 Leicht“);
  Teil davon eingebaut (15.12. 03:45). Plus-Aktionsblatt und Einstieg eingebaut; Astra Runde 3 (letzte) `frage-design-paket-leicht-3` gestellt (15.12. 07:35).
  Nächster Schritt: Ergebnis lesen, Einigung festhalten (sonst höhere Durchschnitts-Summe), letzte Änderungen einbauen, fragen/paket-entwuerfe-v2.json, App-Symbol.
- Nächste Schritte: (1) Prüflauf prüfen; (2) Entwürfe im Standard „Leicht“ neu (gen_stil2.py auf neue Variablen, oder neue stil3) und Blindtest
  Unter-Agent + Astra (DESIGN_STANDARD Nr. 4: leicht/modern? menschlich? ähnelt anderer App?) inkl. Astras Entwürfe (entwuerfe/astra, Violett → Pink);
  (3) App-Symbol Pakuno (Astra A–D in marke/namen-astra.md, eigene 3, Pink); (4) Bau-Liste 3 Detail-Feinheiten, 6 Ich, 7 Einstieg, 8 Plus-Aktionsblatt;
  (5) fragen/paket-entwuerfe-v2.json (vorab freigegeben) schreiben.

## Stand 16.12.2026 12:45 Wien (Konto 1, Besitzer) – HIER WEITERMACHEN
- Bau-Liste Punkt 3 (Detail) gebaut; Prüflauf 49785083669 grün. Punkt 6 (Ich) gebaut; Prüflauf 49795503238 grün. Punkt 6 Ich 13:25 gebaut. Bau-Liste 1–9 erledigt; Erinnerungen einzeln abschaltbar (14:25, Prüflauf 49806734334 grün). Runde-2-Wunsch „mehr Luft oben“ gebaut (16:25). Prüflauf 49831650012 (neues Symbol + Abstand) im dritten Versuch grün (vorher zweimal kein freier Mac-Rechner bei GitHub).
- Astra Runde 3 entfallen (Guthaben erschöpft, 17.12.); Runde-2-Ergebnis gilt. Entwurfsseite https://claude.ai/artifact/9g6QJHjatFsMKWmnQCo28S Version 3 zeigt das gebaute Design; `fragen/paket-entwuerfe-v2.json` gestellt. Kommt Astra zurück: Runde 3 nachholen. App-Symbol Pakuno erledigt (15:25, `marke/symbol.svg`).
- TestFlight wartet weiter auf den App-Eintrag (Frage `paket-appstore-eintrag`).

## Stand 17.12.2026 16:40 Wien (Konto 1) – HIER WEITERMACHEN
- Bevorzugte Fassung fertig, `BEGRUENDUNG.md` + `VORSTELLUNG.md` geschrieben. TestFlight 50087337101: Archiv gebaut, Upload „Error Downloading App Information“ = App-Eintrag fehlt (FUER_NIELS_AM_ENDE.md → paket). Sobald `apple-setup` „✓ Paketlotse“ zeigt oder Antwort `paket-appstore-eintrag` da ist: `testflight.yml` (app=Paketlotse, ref claude/paket-lauf) erneut.
- Nebenbefund: Antwort auf Einstiegsfrage „focus“ wird gespeichert, aber nicht genutzt (könnte Starttab wählen).

## Stand 18.12.2026 13:15 Wien (Konto 1)
- **Erste Testversion auf TestFlight: Build 256** (Lauf 50284901147), App-Eintrag „Pakuno: Paketverfolgung“ existiert. Nächster Schritt: Rückmeldung des Inhabers einarbeiten; öffentlicher TestFlight-Link nur mit seinem Ja (`asc_beta_link.py`).

## Meilensteine bis zur Veröffentlichung (Schätzungen)
| Meilenstein | Datum |
| --- | --- |
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwurfsseite Platz 1–4 | 14.12.2026 (erledigt) |
| Bau mit Platz 1, offline geprüft | ca. 15.12.2026 (Code steht) |
| Prüflauf + erste Testversion | 18.12.2026 (Build 256) |
| Automatische Abfrage (nach Schlüssel) | ca. 23.12.2026 |
| Rückmelderunde Inhaber | ca. 30.12.2026 |
| Einreichen (nur mit Ja) | ca. 10.01.2027 |
| Veröffentlichung im App Store | ca. 17.01.2027 |

## Nächster Schritt
Prüflauf-Ergebnis prüfen und Fehler beheben; Astra-Ergebnis einarbeiten; Detail und Hinzufügen im Runde-2-Aufbau; nach App-Eintrag TestFlight.
