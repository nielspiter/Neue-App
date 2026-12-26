# Übergabe Flug-Tracker (Arbeitsname „Startbahn“) · Stand 15.12.2026 04:00 Wien (Teil 3, Konto 2)

Startauftrag `koordination/start/flugtracker.md` (cznay1). Projekt-id `flugtracker`, Projektseite …PY2xeB2Wor974HWYvf41ii#p-flugtracker.
Zweig `claude/flugtracker-leitbild` (von `claude/project-thread-hebc7k`), Commits `[skip ci]`. Entscheidungen: `koordination/entscheidungen/flugtracker.md`.
Kein Wecker (auftraege.md 18.12. 09:00): Chat arbeitet durchgehend; bleibt er stehen, startet die Steuerung einen Nachfolger.

## Stand
- Leitbild **Flighty** (`LEITBILD.md`, Suchauszüge 14.12.). Soll (`SOLL.md`) mit eigenem Nutzen **Fluggastrechte-Prüfer EU 261**, Logbuch, Umsteige-Zeitstreifen; „Kein KI-Look“.
- Entwürfe Runde 1 (`entwuerfe/`, 5 Grundstile, 6 Bildschirme × 4); Platz 1 = Variante A je Bildschirm im Stil **Bordkarte** (`bewertung.md`).
- Blindprüfung durch Unter-Agent: Ergebnis in `entwuerfe/abstimmung.md`. Astra: Zeile `frage-design-flugtracker-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1).

## Stand 14.12.2026 17:55 Wien (Ende Teil 1)
- Astra-Zeile `frage-design-flugtracker-1` steht in `anfrage.txt`; ein Gegenlesen-Lauf (49339915189) war um 16:50 UTC in der Schlange → Ergebnis
  `docs/qualitaet/gegenlesen/frage-design-flugtracker-1.md` abholen, nie parallel einen Lauf starten (auftraege.md 20:20).
- Projektseite, Fragen `flugtracker-entwuerfe` (erledigt) und `flugtracker-flugdaten` (offen), Hürden, Stilregister, Video-Auftrag: alles auf cznay1.
- Nachfolger-Chat: „1 App-Programmierung › Flug-Tracker (Teil 2)“, Wecker auf ihn umgestellt.

## Stand 14.12.2026 18:10 Wien (Teil 2)
- **App-Gerüst gebaut** (`Apps/Startbahn`, wie Paketlotse): project.yml, Recipe (Aufbau-Variante SOLL 10, Grundstil „Bordkarte“ in `Palette`),
  Schriften Hepta Slab ExtraBold + Geist Regular/SemiBold/ExtraBold + Geist Mono Bold (OFL, feste Schnitte aus den variablen Dateien, `Resources/Fonts`),
  App-Symbol (`icon_motif.py`), `Airports.swift` (61 Flughäfen mit Koordinaten/Zeitzone, 30 Airlines, Flugnummern),
  `Eu261.swift` (Rechner: Geltung Art. 3, Stufen 250/400/600, 3-h-Regel, 50-%-Kürzung, 14-Tage-Regel, Grund, Frist DE),
  `FlightData.swift` (Protokoll `FlightDataSource`, `SampleFlightSource`, Gratis-Grenze 3, Umsteige-Puffer, Logbuch + CSV), `Models.swift` (SwiftData `Flight`).
- Bildschirme: Flüge (Klappziffer + Bordkarte + Zeitstreifen + Abflugtafel), Suche/Hinzufügen (Nummer, Tag, Treffer, von Hand), Detail, Rechte (Liste + Betrag/Stempel/
  Warum/Frist/Schreiben kopieren), Logbuch (Zähler, „Runde … um die Erde“, CSV mit Plus), Ich (Sprache 8 + „Wie das iPhone“, Erinnerungen, Aussehen, Datenblatt).
- Beispielflüge beim ersten Start, überall „BEISPIEL“ markiert. Erinnerungen (Check-in 24 h, 3 h) nur mit Plus.
- Texte: 188 Schlüssel × 8 Sprachen in `Resources/*.lproj/Localizable.strings` (dort direkt ändern); `scripts/check_strings.py` grün. Tests: `Tests/StartbahnTests.swift` (Entfernung, alle EU-261-Stufen und Ausnahmen, Frist, Quelle, Logbuch, Erinnerungen).
- **Nicht kompiliert** (kein Mac, CI-App-Bau pausiert durch scripts/aktive_apps.txt, Commits [skip ci]). Unter-Agent hat den Code gelesen: alle Kern-Aufrufe passen, Tests von Hand nachgerechnet, nur `Self.` in Eu261 ergänzt. Erster echter Bau: Prüflauf (Schritt 5 unten).
- Astra `frage-design-flugtracker-1`: Lauf 49339915189 wurde abgebrochen; Lauf 49337277988 läuft, 49342735267 wartet → Ergebnis-Datei abwarten, nicht parallel starten.

## Stand 14.12.2026 21:55 Wien
- Astra-Design-Ergebnis noch nicht da (Läufe 49385352801 läuft, 49389332431 wartet). Nicht parallel starten.
- Marke begonnen: `marke/namen.md` (8 Namen, vorläufig Platz 1 Paxly, 2 Boarda, 3 Volaro, ungeprüft). Astra-Auftrag `frage-name-flugtracker-1` in anfrage.txt (cznay1).

## Stand 14.12.2026 23:25 Wien
- Aufträge 22:55/23:00/23:05 umgesetzt: Grundstil „Bordkarte“ fiel durch (Creme, Serife, Stempel) → Runde 2 mit 3 hellen Stilen (`entwuerfe/gen2.py`, Bilder in `entwuerfe/bilder/`),
  Platz 1 **Höhenluft** in der App eingebaut (Palette, Brand-Bausteine, Schriften nur noch Geist Light/Regular/SemiBold, App-Symbol blau/weiß). Runde 1 in `entwuerfe/alt/`.
- Astra: Auftrag `frage-design-flugtracker-2` (≥ 3 eigene Stile + Blindurteil) in anfrage.txt; Entwurfs-Frage `fragen/flugtracker-entwuerfe-v2.json` (cznay1).

## Stand 15.12.2026 02:55 Wien
- Astra-Ergebnisse da und eingearbeitet (`entwuerfe/abstimmung.md`): **Name Avinota** (Paxly vergeben), **Grundstil Taktlinie** (Höhenluft laut Astra „KI-Look“ → gesperrt),
  Himbeere #C8175F, Onest/Outfit, Zweistrich-Doppelpunkt, Umstieg als Zeitachse, Detail mit Infozeile, Rechte mit „Ursache noch offen“. Bundle `com.nielspiter.avinota`.
- Symbol neu (`marke/symbol-avinota.svg`, `node marke/render_symbol.js`). Ordner/Ziel heißen weiter `Startbahn` (nur Arbeitsname, kein Kundentext).
- Offen aus Astra: größere Datumswahl beim Hinzufügen; Rechte-Hinweis in FR–PL an DE/EN angleichen; Marken-Registerprüfung Avinota.

## Übergabe an Teil 3 (15.12.2026 03:55 Wien)
- Nachfolger-Chat „1 App-Programmierung › Flug-Tracker (Teil 3)“ (session_017o49zCvcFRRytqmm2YZM9s) gestartet; neuer Wecker trig_01BtfLuxd3ZVdAW8CVAuzFA8 zeigt auf ihn.
- Alter Wecker trig_017GmHAKupsTgGmH4kWQThaJ (auf Teil 2) ließ sich nicht automatisch löschen → Inhaber/Steuerung bitte löschen; bis dahin weckt er Teil 2, der dann still endet.

## Stand 15.12.2026 04:00 Wien (Teil 3)
- Datumswahl größer: Tageskarten gestern bis +6 Tage (oben Heute/Morgen/Wochentag, darunter Datum) + „Anderer Tag“ mit Kalender (Astra-Punkt 7 erledigt).
- Rechte-Hinweis und Frist-Titel FR–PL an DE/EN angeglichen; Store-Beschreibungen FR–PL geschrieben (Gegenlesen durch zweites Modell offen; freie Modelle hier nicht erreichbar).
- Marke: Vorprüfung Avinota per Websuche (`marke/namen.md`): kein Treffer, ähnlich Avinode (Charter-Software) und Avinor → amtliche Recherche bleibt Hürde.
- Hilfe- und Datenschutzseite `docs/avinota/` (Links in Recipe.swift), `screenshots.txt`.
- **Bordkarte scannen** eingebaut: `BoardingPass.swift` (IATA-BCBP, mehrere Teilstrecken, Datum ohne Jahr → nächstliegendes), `BoardingPassScanView.swift`
  (VisionKit-Kamera + Foto/Bildschirmfoto mit Vision), in „Suche“; Treffer nur bei passender Strecke, sonst „Von Hand“ vorbelegt. Tests `BoardingPassTests`.
- Alter Wecker von Teil 2 abgeschaltet; aktiv ist nur „Wecker › Flug-Tracker (stündlich)“ auf Teil 3.
- Blindprüfung des eingebauten Stands (DESIGN_STANDARD 4) in 3 Claude-Runden (62 → 66 → 64, nicht bestanden; Details `entwuerfe/abstimmung.md`).
  Ursache vor allem die Farbe: Himbeere und danach Orchidee lagen zu nah an Pulsbuch/Pakuno bzw. ManuLinea/Fonotinta. Jetzt **Rollfeld-Grün #2F7A14**
  (größte freie Lücke im Stilregister), nur ein Akzent, schlanke Knöpfe, Status als Punkt + Wort, Logbuch ohne Kasten, „Jetzt fordern“. Symbol grün.
  Nachbildung der Swift-Bildschirme: `entwuerfe/gebaut/` (`node entwuerfe/gebaut/render.js`; nach jeder Swift-Änderung mitziehen).
- Astra `frage-design-flugtracker-3` (eingebauter Stand + Gegenlesen Store FR–PL) steht in anfrage.txt; Astra-Guthaben laut Meldung 03:05 UTC leer → Lauf erst starten,
  wenn Guthaben da ist und kein anderer Lauf läuft. Ergebnis einarbeiten, Farbe endgültig festlegen.
- Kern-Hinweise an die Steuerung gemeldet: Abo-Block im Ich-Reiter (KI-Look), Fragebogen-Text „Auswertungen gehören zu Premium“.

## Stand 15.12.2026 07:55 Wien (Teil 3, Wecker-Runde)
- Astra weiter ohne Guthaben (mehrere Chats melden 429). Erster **Prüflauf** gestartet: `scripts/aktive_apps.txt` auf diesem Zweig = nur Startbahn
  (wie Kartenwert/JagdKarte; nicht in den Sammelzweig übernehmen), CI per workflow_dispatch, Lauf 49482924522.

## Stand 18.12.2026 Wien (Konto 1, Besitzer; Auftrag ENTSCHEIDUNGSWEG.md: bis TestFlight durcharbeiten, kein Wecker)
- Prüflauf 49937982434 (17.12.) scheiterte an 3 Baufehlern → behoben (PhotoCore-Import in `BoardingPassScanView`, Hilfsfunktion im `ConnectionStrip` als Closure).
  Sammelzweig eingemischt. Neuer Prüflauf 50253390455 (workflow_dispatch; Mac-Warteschlange lang).
- **Apple:** Lauf „Apple einrichten“ 50253428570: App-ID `com.nielspiter.avinota` angelegt; **App-Eintrag in App Store Connect fehlt** → TestFlight-Upload scheitert, bis Niels ihn anlegt (`koordination/FUER_NIELS_AM_ENDE.md`).
- `BEGRUENDUNG.md` (je Bildschirm, Alternativen mit Bildern), `VORSTELLUNG.md`, Farb-Alternativen `entwuerfe/farben/` (`node …/farben/render.js`),
  Start-Variante B im Code (`-startVariant board`), Detail-Foto (`-openNext YES`), `screenshots.txt` ergänzt.
- Astra entfällt (Inhaber 17.12.): Rollfeld-Grün ist endgültig (Entscheidungsweg 18.12.).
- Daten-/Hilfeseiten `docs/avinota/` liegen nur auf diesem Zweig; GitHub Pages zeigt sie erst nach Übernahme in den Sammelzweig.

## Stand 18.12.2026 15:15 Wien – vorläufiger Abschluss
- Prüfläufe grün (50261317787, 50294595013: Bau + 60 Tests). Bildschirmfotos `docs/screenshots/Startbahn-*.jpg` (Läufe 50273749475, 50294836474).
- Größte Schrift: Bordkarte und Rechte-Betrag repariert; ganze Beträge ohne Nachkommastellen.
- App-Eintrag in App Store Connect existiert („Avinota – Flug-Tracker“). **TestFlight Build 261 hochgeladen** (Lauf 50297557755, Commit 4dfb19b4).
- Offen bei Niels (FUER_NIELS_AM_ENDE.md): Flugdaten-Anbieter, Abos, Rechtstexte, Markenprüfung, Anbieter-Angaben, Einreichen.
- Nächster Schritt danach: echte Flugdaten-Quelle als neue Datei neben `SampleFlightSource` (Protokoll `FlightDataSource`), Datenblatt „Flugnummer + Datum“.

## Nächste Schritte (in dieser Reihenfolge)
1. Astra-Ergebnis `frage-design-flugtracker-3` abholen (sobald Guthaben), einarbeiten; Store-Texte FR–PL nach Astra korrigieren.
2. Marke: Vorprüfung ✓; amtliche EUIPO/USPTO-Recherche bleibt Hürde. Abschnitt „Marke und Gestaltung“ in SOLL.md ausbauen.
3. STORE.md 8 Sprachen ✓, Hilfe/Datenschutz `docs/avinota/` ✓, screenshots.txt ✓ (Gegenlesen offen).
4. Bordkarte scannen ✓ (15.12.); als Nächstes Startargumente für Bildschirmfotos (Detail, Scan), Live-Aktivität später.
5. Prüflauf auf GitHub (eine App: Startbahn) – erst wenn die Steuerung/Inhaber die Pause in scripts/aktive_apps.txt für Startbahn freigibt oder per Mac-Bauer; dann TestFlight.
6. Recherche-Mindestumfang (auftraege 19:30): ≥ 15 Videos, ≥ 40 Bewertungen nachholen (Video-Auftrag docs/leitbild/videos/auftraege.md).

## Meilensteine (Schätzung)
| Meilenstein | Datum |
|---|---|
| Leitbild + Soll | 14.12.2026 ✓ |
| Entwürfe + Abstimmung | 15.12.2026 |
| App-Gerüst mit Beispieldaten + EU-261-Rechner | 14.12.2026 ✓ (ungeprüft gebaut) |
| Testversion (TestFlight) | 21.12.2026 |
| Flugdaten-Schnittstelle (nach Ja zu Kosten) | 08.01.2027 |
| Einreichung App Store (nach Ja des Inhabers) | 20.01.2027 |
