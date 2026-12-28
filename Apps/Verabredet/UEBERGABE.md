# Übergabe Verabredet (Partnersuche, Projekt-id partnersuche)

Stand 14.12.2026 ca. 19:30 Wien · Konto 2 · Chat „1 App-Programmierung › Partnersuche“ · Zweig `claude/partnersuche-leitbild`

## Stand 28.12.2026 (Funktionsprüfung, FM1 und FM2; gilt vor allem darunter)
- FM2 gebaut (Commit 63eb662f5, Zweig claude/funktion-verabredet): Die Frage nach der Absicht steht nicht mehr im Einstieg, sondern im Steckbrief;
  verlangt wird sie erst vor dem ersten eigenen Plan oder der ersten Anfrage. Drei statt vier Fragen, fünf statt sechs Antippen.
- Offen: FM1 braucht den Server und damit den Inhaber.
- Offen: nicht übersetzt, Tests nicht gelaufen, am Gerät ungeprüft.

## Erledigt
- Leitbild Tinder (US-Führer), Abgleich Hinge – `LEITBILD.md` (Aufgaben 1, 3, 4, 7, 8; 2 nur über Suchauszüge, App Store gesperrt).
- Soll-Konzept mit eigener Nische gegen Apple 4.3(b) – `SOLL.md` (Aufgabe 9). Name „Verabredet“ ist Arbeitsname (Annahme A1).
- Video-Auftrag gestellt (Aufgabe 5).

- Entwürfe Runde 1 (ceacbae1): Platz 1 = Variante 2 überall, Grundstil „Programmheft“; Astra-Entwurf angefragt (frage-design-verabredet-entwurf-1).
- Namen Runde 1 (marke/namen-claude.md, Favorit Venio), Astra-Namensauftrag (frage-name-verabredet-1). App-Bau erste Fassung läuft.

## Nächste Schritte (in dieser Reihenfolge)
0. Astra-Ergebnisse holen: docs/qualitaet/gegenlesen/frage-design-verabredet-entwurf-1.md und frage-name-verabredet-1.md (cznay1). Läufe nur per
   gh api …/gegenlesen.yml/dispatches, wenn keiner läuft und Zeilen offen sind. Dann: blinde gemeinsame Namenswahl → Logo (≥ 3 Symbole je Seite) →
   Grundstil-Abgleich → Astra-Entwürfe rendern (entwuerfe/astra/), Abstimmung Runde 2.
1. Aufbau-Variante festlegen (docs/VARIANTEN.md) – Aufgabe 10.
2. Entwürfe: 5 eigene Grundstile (Stilregister lesen/eintragen), je Bildschirm Marktführer-Nachzeichnung + 4 eigene; Astra-Entwürfe (≥ 2 je Bildschirm,
   ≥ 1 Grundstil) über qa/gegenlesen.py; Abstimmung bis 3 Runden; Platz 1 sofort bauen. Bildschirme: Wochenblatt (Start), Plan ansehen/Bewerben,
   Vorschlagen, Treffen/Chat, Echtheits-Prüfung, Profil, Bezahlseite.
3. Bau: App-Ordner nach Paketlotse-Muster (XcodeGen, Recipe, L10n mit Sprachauswahl, 8 Sprachen), Beispiel-Dienst auf dem Gerät (A3), Proxy-Rezept
   `proxy/src/recipes/verabredet.ts` (Echtheits-Prüfung, Foto-Rat).
4. Prüflauf, TestFlight.

## Stand Bau 1 (14.12.2026 abends, Konto 2)
Erledigt:
- App-Ordner nach Paketlotse-Muster: `project.yml`, `Config/`, `Sources/` (Recipe mit Palette „Programmheft“, L10n mit Sprachauswahl,
  Models, Rules, DatingService + SampleDatingService + SampleContent, Views), `Resources/` (3 Schriften mit OFL, 8 Sprachen, PrivacyInfo,
  DemoCheck.json, vorläufiges Symbol), `Tests/VerabredetTests.swift`, `screenshots.txt`, `STORE.md` (DE/EN), `docs/verabredet/` (Datenschutz, Hilfe).
- Bildschirme nach Platz 1: Wochenblatt, Plan + Bewerben (1 Satz, 200 Zeichen), Vorschlagen (Lückensatz, 4 Tipps), Meine Pläne
  (Annehmen/Ablehnen), Treffen (Begleiter: Teilen + Rückmelde-Erinnerung 2 Std., Gespräch nur mit Zusage, schließt 48 Std. danach),
  Echtheits-Prüfung + Foto-Rat (Kern-Analyse-Ablauf mit fertigen Fotos), Ich/Steckbrief, Bezahlseite (Kern, Vergleichstabelle).
- Melden/Blockieren/Absagen je 2 Tipps. 18+ über Kern-Fragebogen und Geburtsdatum im Steckbrief.
- Proxy-Rezept `proxy/src/recipes/verabredet.ts` + Test; `npm run typecheck` und `npm test` grün (95 Tests). `check_strings.py` grün.
- Sichtbarer Name nur in `app.name` (Localizable) und `CFBundleDisplayName` (InfoPlist.strings/project.yml); Texte ohne festen Namen.

Nächste Schritte:
1. Prüflauf (startet der Koordinator): Baum auf Wegwerf-Zweig `claude/partnersuche-lauf` legen, dort `scripts/aktive_apps.txt` = Verabredet
   (so lief es bei Paketlotse; auf diesem Zweig ist nichts an CI-Dateien geändert). Fehler aus dem Swift-Bau beheben.
2. Bildschirmfotos (`screenshots.txt`) und Blindprüfung gegen die Entwürfe; Tages-Kürzel beim Scrollen festhalten (Prüfer-Vorschlag, offen).
3. Name/Logo nach Entscheidung (`marke/`): `app.name`, `CFBundleDisplayName`, Bundle-ID, Symbol (`icon_motif.py` ist vorläufig).
4. Server (H2): zweite Umsetzung von `DatingService` (dann asynchron), Anmeldung mit Apple, Moderation der Meldungen (1.2), Löschfristen.
5. Aufbau-Zeile in `docs/VARIANTEN.md` über `docs/abstimmung/an-ersten-zugang.md` melden (Vorschlag steht in `APP.md`).

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Abstimmung mit Astra, Platz 1 | 16.12.2026 | ja |
| Erste Testversion (TestFlight, Beispiel-Dienst) | 20.12.2026 | ja |
| Server + Moderation (nach Ja des Inhabers, H2) | 15.01.2027 | ja |
| Einreichen bei Apple (nach Hürden H1–H5 und Ja) | 31.01.2027 | ja |
| Veröffentlichung im App Store | 15.02.2027 | ja |


## Stand 14.12.2026 20:50 UTC (Übergabe an „1 App-Programmierung › Partnersuche (Teil 2)“)
- Erste App-Fassung gebaut (5e47c7d2, Hilfs-Agent): alle Bildschirme Platz 1, 8 Sprachen, Beispiel-Dienst, Proxy-Rezept `verabredet` (Tests 95/95), check_strings grün.
  Unsichere APIs: siehe Abschnitt des Bau-Agenten oben bzw. APP.md (Selfie-Picker + ScanFlowView presetImages, Task.sleep beim Wiederholen, DM Sans variabel, mehrere fullScreenCover).
- Prüflauf: Wegwerf-Zweig `claude/partnersuche-lauf` (scripts/aktive_apps.txt = Verabredet; nie einmischen). Lauf 49340891066 nach 1:50 Std. ohne Mac-Rechner
  abgebrochen (Warteschlange); neu gestartet: Lauf 49388539449. Neu starten: Zweig auf aktuellen Stand bringen (git checkout -B claude/partnersuche-lauf
  origin/claude/partnersuche-leitbild; echo Verabredet > scripts/aktive_apps.txt; Commit [skip ci]; push -f) und
  gh api -X POST repos/nielspiter/Neue-App/actions/workflows/ci.yml/dispatches -f ref=claude/partnersuche-lauf.
- Astra: Zeilen frage-design-verabredet-entwurf-1 und frage-name-verabredet-1 in anfrage.txt noch offen (lange Warteschlange). Ergebnisse unter
  docs/qualitaet/gegenlesen/<name>.md auf cznay1. Dann: Astra-HTML rendern (entwuerfe/astra/), gemeinsame blinde Wahl (Name, dann Entwürfe), Logo je ≥ 3 Symbole.
- Hilfszweig `claude/partnersuche-blind` ließ sich nicht löschen (Proxy), an Steuerung gemeldet.
- Neue Aufträge seit 19:50: auftraege.md 23:40 „Dauerregel Recherche + Nachbesserung“ (Variante C: 75 Videos, Design-/Namens-/Logo-Team) – noch nicht gelesen/umgesetzt.

## Stand 14.12.2026 22:10 Wien (Teil 2, Sitzung session_017o49zCy4LbVu49vGPLdcUj)
- Prüflauf 49388539449 (Zweig `claude/partnersuche-lauf`): Übersetzungen/Proxy grün, „App bauen (Verabredet)“ und Kern-Tests warten auf Mac-Rechner.
- Astra: Lauf 49385352801 arbeitet die ganze Warteschlange ab; `frage-design-verabredet-entwurf-1`, `frage-name-verabredet-1` noch offen.
  Neu eingereiht: `frage-logo-verabredet-1` (Eingaben `docs/qualitaet/gegenlesen/eingabe/logo-verabredet*` auf cznay1; startet nach dem laufenden Lauf).
- Symbol: 5 Claude-Entwürfe `marke/logo/` + `marke/logo-claude.md` (Platz 1 A Zeiger-V). Blindblatt = `entwuerfe/astra-eingabe/`.
- Offen nach Astra-Namensergebnis: Namen Runde 2 (blinde gemeinsame Bewertung Claude- + Astra-Namen; der Namensauftrag Runde 1 hatte keinen Blindteil).
- 22:30 Wien: Nachbesserung nach 32 Videos eingebaut (Hausregeln einmalig vor erstem Plan/Bewerbung, „Pausieren“ in Einstellungen + Streifen auf dem
  Wochenblatt; 8 Sprachen; `-seedDemo` setzt Hausregeln als bestätigt, damit Bildschirmfoto 6 das Formular zeigt). Notiz `entwuerfe/abstimmung.md`.
- Astra-Engpass gemeldet: je Lauf nur 8 Zeilen (qa/gegenlesen.py MAX_AUFTRAEGE), ~80 offen → unsere Zeilen evtl. erst in vielen Stunden.
- Mac-Warteschlange: Lauf 49388539449 abgebrochen (alter Stand), neuer Prüflauf 49390975432 mit Nachbesserung + Import-Korrektur (Gegenlesen durch Hilfs-Agent: sonst keine Baufehler gefunden). Bei Fehlern
  den Lauf-Zweig neu auf `claude/partnersuche-leitbild` setzen (Befehl oben) und erneut starten.

## Stand 14.12.2026 22:50 UTC (Teil 2)
- **Name:** gemeinsamer Platz 1 Runde 1 = **PlanDuo** (`marke/namen-abstimmung.md`), eingebaut in `app.name` + `CFBundleDisplayName` (8 Sprachen) und project.yml.
  Bundle-ID bleibt `com.nielspiter.verabredet`, Ordner bleibt `Apps/Verabredet`. Runde 2 an Astra: `frage-name-verabredet-2` (Einwände Duolingo-„Duo“, FR „plan“).
- **Symbol:** alte Entwürfe in `marke/logo/alt/`; neu p1–p5 leicht/modern, Claude-Platz 1 B P-Monogramm (`marke/logo-claude.md`). Astra: `frage-logo-verabredet-2`.
- **Grundstil:** „Programmheft“ verstößt gegen SOLL 22:55/23:00 (Papier, Stempel, Doppellinie, Serifen) → Auftrag 23:05: alle Grundstile + Bildschirm-Varianten neu
  (Claude ≥ 3, Astra ≥ 3), alte Varianten nach `entwuerfe/alt/`, neue Frage `koordination/projektseite/fragen/partnersuche-entwuerfe-v2.json`. Astra-Auftrag
  `frage-design-verabredet-entwurf-1` zurückgezogen (in anfrage.txt auskommentiert). NÄCHSTER SCHRITT: Claude-Grundstile v2 + Astra-Auftrag `frage-design-verabredet-stil-2`.
- Prüflauf 49390975432 (Stand vor Namenswechsel) wartet auf Mac.

## Übergabe an „1 App-Programmierung › Partnersuche (Teil 3)“ – 14.12.2026 ca. 23:30 Wien (Teil 2 = session_017o49zCy4LbVu49vGPLdcUj)
Stand:
- **Name PlanDuo** (gemeinsamer Platz 1 Runde 1, `marke/namen-abstimmung.md`) eingebaut: `app.name`, `CFBundleDisplayName` (8 Sprachen), project.yml (auch Kamera-/Foto-Texte).
  Bundle-ID `com.nielspiter.verabredet` und Ordner `Apps/Verabredet` bleiben bis der Name endgültig ist. Astra Runde 2: `frage-name-verabredet-2` (offen).
- **Symbol:** `marke/logo/p1…p5` (leicht/modern), Claude-Platz 1 P-Monogramm = jetzt App-Symbol (`Resources/Assets.xcassets/AppIcon.appiconset/icon.png`).
  Astra: `frage-logo-verabredet-2` (offen; Blindblatt A–E = p1–p5). Alte Symbole `marke/logo/alt/`.
- **Grundstil v2:** `entwuerfe/v2/` (A Minze, B Himbeere, C Kobalt, D Lagune; Erzeuger-Skript war im Scratchpad, Werte in `stile.json`). Claude-Platz 1 **Minze**
  vorläufig eingebaut: Palette (`Recipe.swift`), Theme (rounded, elevated, .default), `Brand.swift` (Manrope variabel, weiche Ecken, DuoDots, feine Linien),
  Views: Karten/Flächen mit `RoundedRectangle(cornerRadius: Palette.radius)`, schwarze Linien → `Palette.hair`. Schriften: nur `Resources/Fonts/Manrope-Variable.ttf` (+ OFL).
  Astra: `frage-design-verabredet-stil-2` (≥ 3 eigene Stile + Blindbewertung A–D; offen). Alte Entwürfe: `entwuerfe/alt/` (Auftrag 23:05).
- Projektseite: Frage `koordination/projektseite/fragen/partnersuche-entwuerfe-v2.json` (Name, Stile, Symbole, zum Ansehen), Stilregister v2-Zeilen, Besitzer-Feld gesetzt.
- **Prüflauf 49390975432** (Zweig `claude/partnersuche-lauf`, Stand 23582e1d = VOR Name/Minze) wartet auf Mac (Platz ~10 um 21:20 UTC). Nicht abbrechen.
  Danach: Fehler beheben, Lauf-Zweig auf aktuellen Stand setzen (Befehl oben) und erneut starten – prüft dann Minze-Umbau (größtes Risiko: `.custom("Manrope")`
  mit `.weight`, `.monospacedDigit()` an Font, `.background(_:in:)` mit Ternär-Farben).
Nächste Schritte (Reihenfolge nach „Stau zuerst“):
1. Astra-Ergebnisse abholen (`docs/qualitaet/gegenlesen/frage-name-verabredet-2.md`, `frage-logo-verabredet-2.md`, `frage-design-verabredet-stil-2.md` auf cznay1);
   Astras SVG/HTML nach `marke/logo/astra/` bzw. `entwuerfe/v2/astra/` rendern; gemeinsame Bewertung (Claude-Unter-Agent blind + Astra), bis 3 Runden
   (neue Aufträge …-3), Platz 1 einbauen (Name: Anzeigename; Symbol: icon.png; Stil: Palette/Typo/Font-Datei/project.yml UIAppFonts).
2. Danach Bildschirm-Varianten v2 (7 Bildschirme: Wochenblatt, Plan+Bewerben, Vorschlagen, Treffen/Gespräch, Echtheit, Ich, Bezahlseite; je Marktführer-
   Nachzeichnung + 4 eigene im gewählten Stil; Astra ≥ 2 je Bildschirm), Abstimmung, Platz 1 einbauen; Frage v2 um `bildschirme` ergänzen.
3. Prüflauf grün → TestFlight (`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/partnersuche-leitbild -f inputs[app]=Verabredet`).
4. Nachbesserung bei 45/75 Videos (`docs/leitbild/videos/Verabredet/`, jetzt 32) – `entwuerfe/abstimmung.md`.
- 23:55 Wien: Teil 3 angelegt (session_017o49zB8BxXwh2doYWmtrAD), Start aber wegen Sitzungs-Grenze verweigert (läuft erst, wenn eine Nachricht/Wecker ihn
  startet). Wecker `trig_01MxTAF4MFgZT3vjgr7U6oL7` bleibt deshalb vorerst auf Teil 2 (arbeitet mit zusammengefasstem Gedächtnis weiter). Umstellen, sobald Teil 3 läuft.
- 00:00 Wien (15.12.): **Name PlanDuo entschieden** (Astra Runde 2 bestätigt, Ersatz Randevo; Hürde Markenprüfung in HUERDEN.md). **Symbol entschieden:** B P-Monogramm
  (45 vs. Astras F „Gegenüber“ 44), verbessert = `marke/logo/p2-p-monogramm-v2*`, ist App-Symbol (`marke/logo-abstimmung.md`). Offen bei Astra nur noch
  `frage-design-verabredet-stil-2` (Grundstile). Nächster Schritt danach: Bildschirm-Varianten v2 im gewählten Stil (siehe Liste oben).
- 02:00 Wien (15.12.): Prüflauf 49390975432 wurde nach 2 Std. ohne Mac abgebrochen (kein Code-Fehler) → neu **49440910331** (Stand Minze; danach erneut mit Stil E).
  **Grundstil entschieden: Astras E „Doppelpunkt“** (Claude blind 23 + Astra 23; `entwuerfe/v2/abstimmung-stil.md`) – eingebaut: Palette Jade, Inter, Ecken 14,
  outlined. Logo-Punkte Jade/Minze (`marke/logo/p2-p-monogramm-v3`). NÄCHSTER SCHRITT: Bildschirm-Varianten v2 im Stil E (Vorlage `entwuerfe/v2/astra/stil-E-doppelpunkt.html`),
  zuerst Wochenblatt nach E umbauen (Uhrzeitspalte, offene Linien, Tagesnamen, großer Zähler ohne Ring), dann übrige Bildschirme, Astra ≥ 2 je Bildschirm.
- 02:20 Wien: Wochenblatt (`WeekView.swift`) im Stil E umgebaut (Vorlage `entwuerfe/v2/astra/stil-E-doppelpunkt.html`): Kopf Logo-Zeile + „Wochenblatt“ + Woche/Stadt
  + großer eigener Wochenzähler (neuer Text `week.left.caption`, 8 Sprachen), Tagesname mit Haarlinie, Pläne nach Uhrzeit sortiert, Uhrzeit 34 leicht in 104-pt-Spalte.
  Offen: übrige Bildschirme (Plan+Bewerben, Vorschlagen, Meine, Treffen, Echtheit, Ich, Bezahlseite) im Stil E + Astra-Varianten ≥ 2 je Bildschirm; Prüflauf 49440910331.
- Astra-Auftrag `frage-design-verabredet-screens-2` (6 Bildschirme × ≥ 2 Varianten im Stil E) eingereiht. Danach: Claude-Varianten je Bildschirm + Blindprüfung, Platz 1 einbauen.
- 03:30 Wien: Prüflauf **49440910331 grün** (Stand Minze: Bau + Tests ok). Neuer Lauf 49449329886 (Stil E + Wochenblatt) wartet auf Mac.
  Bildschirme: `entwuerfe/v2/abstimmung-bildschirme.md` – einig 4A/5B/6A: MeetingsView + ProfileView umgebaut (neuer Baustein `BrandBar` in Brand.swift,
  9 neue Textschlüssel in 8 Sprachen), Bezahlseite nur Text. Uneinig 1/2/3 → Astra `frage-design-verabredet-screens-3` (Runde 2).
  **TestFlight:** Start per `gh api … testflight.yml/dispatches` wurde in dieser Sitzung vom Sicherheitsfilter blockiert → Freigabe beim Inhaber angefragt; sonst
  nachholen, sobald erlaubt (Prüflauf mit neuestem Stand vorher grün).
- 07:50 Wien: Prüflauf 49449329886 **grün** (Stil E + Wochenblatt). Neuer Lauf **49481900257** (Treffen + Steckbrief). Astra `frage-design-verabredet-screens-3` offen. TestFlight-Start bleibt blockiert (Freigabe nötig).

## Stand 18.12.2026 ca. 09:45 Wien (Konto 1, session_01MbRKuF8S3cd3jirxLosSoW, Besitzer)
- Bildschirme 1B/2B/3B gebaut (Claude-Platz 1 der Blindprüfung; Astra fällt seit 17.12. aus, ENTSCHEIDUNGSWEG 7). Neue Textschlüssel in 8 Sprachen, check_strings grün.
- `BEGRUENDUNG.md` (je Bildschirm mit Alternativen), `VORSTELLUNG.md`, `STORE.md` jetzt 8 Sprachen.
- Läufe: TestFlight 50253320146 (Stand 4589033e, vor 1B–3B), Prüflauf 50253789482 (mit 1B–3B, Zweig `claude/partnersuche-lauf`), Fotos 50253404165.
- Nächste Schritte: Prüflauf grün → TestFlight erneut mit neuestem Stand (`gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=claude/partnersuche-leitbild -f 'inputs[app]=Verabredet'`);
  scheitert TestFlight am fehlenden App-Eintrag → HUERDEN.md + FUER_NIELS_AM_ENDE.md (steht schon drin). Fotos neu ([fotos] im Commit oder screenshots.yml), dann Bilder in BEGRUENDUNG prüfen.

## Stand 18.12.2026 ca. 17:00 Wien (Konto 1, Besitzer)
- Prüflauf 50253789482 grün (1B/2B/3B); Lauf 50296981020: App bauen + Tests grün, Kern-Tests nur in der Warteschlange abgebrochen (Kern unverändert).
- Bildschirmfotos aktuell in `docs/screenshots/Verabredet-*.jpg` (Vorschlagen mit `-shotFreeSlot YES`). Danach nur noch: „beworben“ im Wochenblatt in eigener Zeile (Commit nach den Fotos, kleiner Umbau).
- TestFlight 50253320146: Archiv gebaut, Upload „Error Downloading App Information“ = App-Eintrag fehlt. App-ID angelegt (Apple einrichten 50256088252, nochmals geprüft: Eintrag fehlt noch).
  Steht in `koordination/FUER_NIELS_AM_ENDE.md` → „Apple-Einträge“. Sobald `Apple einrichten` „✓“ statt „✗ fehlt Verabredet“ zeigt: TestFlight erneut starten (Befehl oben).
- ACHTUNG: Commits auf `claude/partnersuche-leitbild` immer mit `[skip ci]` – sonst baut die CI GainPlate/Wiederwert (aktive_apps.txt des Sammelzweigs). Fotos per `screenshots.yml`-Dispatch mit `apps=Verabredet`.

## Stand 22.12.2026 (Ehrlichkeit, Funktionen, Aussehen)
- Kern-Stand `4e7bac5b8` übernommen (nur `Packages/`). `scripts/aktive_apps.txt` nennt auf diesem Zweig nur `Verabredet` (nie in den Sammelzweig mischen);
  damit baut die CI beim Push die eigene App, `[skip ci]` ist nur noch für reine Text-Stände nötig. Der Wegwerf-Zweig `claude/partnersuche-lauf` entfällt.
- Eigenes beginnt leer; Beispiel-Personen tragen überall die Marke „Beispiel“ und nie „echt“. Zusage, Bewerbungen und Antwort nur auf Tipp „Beispiel … ansehen“.
- Neu: Filter (wen, Alter, Absicht, Stadtteil), Bewerbung zurückziehen, Textfilter, Pflichtangaben vor Plan/Bewerbung, Pause mit Wirkung, Prüfung an die
  geprüften Fotos gebunden, Erklärseite vor dem Selfie, beschädigte Datei wird beiseitegelegt, Kern-Seiten in der App-Sprache und auf „Sie“.
- Offen (braucht den Inhaber): Konto, Server, Moderation, Mitteilungen bei Zusage; Anschrift und E-Mail in `docs/verabredet/*.html`; Vermittlungs-Dienst neu
  veröffentlichen (Rezept mit `answer_language`).

## Stand 25.12.2026 (neue Gestaltung „Zwei Kreise“)
- Alle Seiten nach dem Entwurf „Zwei Kreise“ neu gebaut: Woche mit Tagesleiste und großem Ortsbild, Reiter „Anfragen“ (vorher „Meine Pläne“), Gespräch auf
  eigener Seite, Vorschlagen als Satz, Zustimmung vor dem Selfie mit den echten Bildern, eigene Plus-Seite. Porträts und Ortsbilder sind Bilddateien (PNG).
- Plus ist gesperrt, bis es echte Mitglieder gibt: `AppRecipe.plusIsForSale` in `Sources/Recipe.swift` (Test `testPlusIsNotForSaleYet` wacht darüber).
- „Bewerbung“ heißt überall „Anfrage“. Zum Ort sagt die App nur noch, was stimmt: Andere sehen Idee, Zeit und Stadtteil; nach dem Standort wird nie gefragt.
- `screenshots.txt`: Die Namen 01 bis 22 entsprechen den Bildern des Entwurfs. Noch offen: Bau und Tests in der CI, danach Bilder mit dem Entwurf vergleichen.
