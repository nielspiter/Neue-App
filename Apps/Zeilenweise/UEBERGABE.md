# Übergabe Zeilenweise (Übersetzer, Projekt-id uebersetzer)

## Stand 28.12.2026, Runde nach der Prüfung (Q1–Q9, K1–K7) – gilt vor allem Älteren unten
- **Unsicherheit in Textform steht an einer Stelle** (`Sources/Doubt.swift`): „[?]“ hinter jedem offenen Wort, „[unleserlich]“ für Lücken, dazu eine
  Zeile Erklärung. Kopie, Teilen, PDF und „Liste kopieren“ nutzen sie; unter einer Übersetzung stehen die unsicheren Wörter ebenso.
  Der Wächter-Test (`Tests/DoubtTests.swift`) prüft das mit Zufallstexten. Neue Ausfuhren immer über `written` und `writtenTranslation`.
- **Spalten:** Jede Zeile hat `left` und `right` (Rezept Fassung 3). Die Werte sind geschätzt: `ColumnPlace` (`Sources/Columns.swift`) erkennt
  damit nur, ob daneben eine Spalte steht, und trennt an der Lücke. Ohne Nachbarspalte bleibt die ganze Breite. Ohne Lage werden Wörter nur markiert, wenn sie sicher passen (`WordLayout.find`).
- **Lesestelle:** Die Rechnung „Rollstand zu Zeile“ steht ohne Ansicht in `Sources/ReadingFollow.swift` (`ReadingFollowTests`); mit echter
  Ansicht gibt es genau einen Test. Die App wird auch in Debug optimiert gebaut (`project.yml`), weil das Freistellen sonst auf dem GitHub-Mac zu lange dauert.
- **Entwurf:** Eine frische Lesung liegt sofort in `DraftStore` und wird nach einem Neustart angeboten (`Sources/Draft.swift`).
- Ohne KI-Adresse zeigt die App eine ehrliche Meldung; das Beispiel als Ergebnis gibt es nur noch in Fotoläufen.
- **Vor dem Hochladen:** Rezept `zeilenweise` (Fassung 3) auf den Sammelzweig bringen und veröffentlichen. `zeilenweise_uebersetzen` nicht.
- Kern: zwei eigene Commits. Die Drehung beim Auslösen gilt auch auf dem iPhone, nur für die Rückkamera; dazu der Knopf „Foto drehen“
  (`ScanFlowConfig.offersRotation`, Standard aus, hier an). Beides am Gerät prüfen.


## Stand Meisterentwurf (25.12.2026) – gilt vor allem Älteren unten
Oberfläche nach dem Meisterentwurf neu gebaut (Einzelheiten `APP.md`, „Bau“). Leselineal und erfundene Beispielseite „Feldpost 1916“ sind entfernt.
Hier nur auf Schreibfehler geprüft (kein Mac): Bau, Tests und Fotos stehen aus. `LineTranslator.isSwitchedOn` bleibt aus.
Am Gerät besonders ansehen: Lage der Streifen bei echten Fotos, Öffnen an der gemerkten Zeile, Wort-Unterstreichung, größte Schrift.

## Stand 24.12.2026 (gilt vor allem Älteren unten, noch nicht gebaut)
- Lauf 51120941200 war rot wegen eines echten Fehlers: „Weiterlesen“ auf Seite 4 landete auf Seite 2. SwiftUI nahm das Nachrücken mitten im
  Bildaufbau zurück. Jetzt rückt `ReadingDesk` erst danach nach und prüft am Ende, dass die gemerkte Zeile oben steht.
- Kern-Sprache über `CoreText.apply` (`CoreWording.apply()`); Schrift wächst höchstens auf 36 pt; Inhalt läuft nicht mehr unter die Uhr.

## Stand 22.12.2026, Lauf 1b
- Funde der Vorprüfung P8–P15, Lücken P2–P6 und N1–N3, N5, N6 behoben, je mit Test (`Tests/CorrectionTests.swift`, `Tests/PageLogicTests.swift`).
  N4 (`detail: "high"`) bewusst nicht: kostet mehr je Seite, Entscheidung des Inhabers steht aus.
- **Übersetzen gelesener Seiten ist abgeschaltet** (`LineTranslator.isSwitchedOn = false`): Es schickt gelesenen Text zusätzlich an den KI-Dienst
  und braucht das Ja des Inhabers. Vor dem Einschalten: Ja einholen, Rezept `zeilenweise_uebersetzen` veröffentlichen, dann Zustimmungsseite
  (`consent.note`), „Ich“ (`me.data.text`), `docs/zeilenweise/privacy.html`, `STORE.md` und `PrivacyInfo.xcprivacy` (gelesener Text) ergänzen
  und `testNothingIsSentWhileTheSwitchIsOff` anpassen.
- Offen, braucht den Inhaber: Erkennungstest mit echten Seiten (P1), App-Eintrag (P7), das Übersetzen (oben), Anbieter-Angaben auf der Datenschutzseite.
- Das Proxy-Rezept `zeilenweise.ts` (Fassung 2) muss auf den Sammelzweig und veröffentlicht werden. Bis dahin liest die App wie bisher.

Stand 15.12.2026 ca. 03:45 Wien · Konto 2 · Chat „1 App-Programmierung › Übersetzer (Teil 4)“ (session_017o49zDpHGbiZ7AWfKZoS9p) · Zweig `claude/uebersetzer-leitbild` (von hebc7k)

## Stand 18.12.2026 ~12:45 Wien – Konto 1 (Besitzer), zuerst lesen
- **Vorläufiger Abschluss nach ENTSCHEIDUNGSWEG 11 erreicht, bis auf den TestFlight-Upload:** `BEGRUENDUNG.md` (9 Bildschirme + App, je 2–3 Alternativen als Bild,
  35 Entwürfe neu im Stil UV-Licht unter `entwuerfe/bilder-uv/`), `VORSTELLUNG.md`, `STORE.md` (8 Sprachen + Prüfnotiz 4.3).
- Blindtest der gebauten App (Claude-Unter-Agent) → Korrekturen 8f4564db + f732e6cc: Wort-Ausschnitt, Umbrüche, Platz unter dem Foto-Knopf,
  „Ich“ ohne Preistabelle, Bezahlseite „Weiterlesen, Seite für Seite“ / „300“ statt „∞“. CI 50254460290 grün, Bildschirmfotos 50254623222 grün (2529bbbc).
- **TestFlight 50271372785: Bau grün, Upload „Error Downloading App Information“ = App-Eintrag bei Apple fehlt** (Niels, `koordination/FUER_NIELS_AM_ENDE.md`
  Abschnitt uebersetzer). Sobald angelegt: Workflow „TestFlight“, Ordner `Zeilenweise`, Zweig `claude/uebersetzer-leitbild` starten.
  macOS-Läufe hängen oft stundenlang in der Warteschlange; „not acquired by Runner“ = kein Code-Fehler, neu starten (rerun ging nicht → neu dispatchen).
- Offen ohne Niels nicht lösbar: Erkennungs-Probe (OpenAI-Guthaben), Markenprüfung, Anbieter-Angaben, Abos anlegen.
- Kern-Hinweise (Zustimmungsseite „nach Vorlage“, du/Sie) an die Steuerung gemeldet.

## Erledigt
- Leitbild iTranslate + Nischen-Abgleich Transkribus – `LEITBILD.md` (Aufgaben 1–4, 7, 8; App-Store-Seite nur über Suchauszüge).
- Nische „alte Handschrift lesen und übersetzen“ gewählt (Annahme A1, gegen Apple 4.3; Briefklar = Behördenbriefe und Menüwahl = Speisekarten sind schon belegt).
- Soll-Konzept – `SOLL.md` (Aufgabe 9). Name „Zeilenweise“ ist Arbeitsname (A2).
- Aufbau-Variante in `APP.md` (Aufgabe 10; Eintrag in docs/VARIANTEN.md bei der Steuerung beantragt).
- Proxy-Rezept `proxy/src/recipes/zeilenweise.ts` + `proxy/test/zeilenweise.test.ts` (npm test 94/94 grün).
- Eigene Entwürfe: `entwuerfe/auswahl.html`, `bewertung.md`, `bilder/1-1.jpg … 7-5.jpg` (x-1 = Marktführer, x-2 = Empfehlung), 5 Grundstile,
  Empfehlung „Lichttisch“ (Zinnober #D9401B auf #E3E7E9, Alegreya Sans / Alegreya Sans SC, Sometype Mono für Zahlen).
  Entwurfs-Frage `koordination/projektseite/fragen/uebersetzer-entwuerfe.json` (cznay1), Stilregister ergänzt.
  Erzeuger-Skripte nur im Scratchpad (nicht dauerhaft): bei Änderungen HTML direkt in der JSON/auswahl.html bearbeiten.
- Astra-Entwurfsauftrag: `docs/qualitaet/gegenlesen/eingabe/design-zeilenweise-entwurf-auftrag.md`, Zeile `frage-design-zeilenweise-entwurf-1`
  in anfrage.txt (cznay1). Ergebnis erscheint als `docs/qualitaet/gegenlesen/frage-design-zeilenweise-entwurf-1*.md`.
- Blinde Zweitbewertung durch Claude-Unter-Agent: siehe `entwuerfe/abstimmung.md` (sobald da).

- **Fassung 1 gebaut (Teil 2)**, Commit b8a37720: alle 7 Bildschirme nach Platz 1, Stil zentral (`Sources/Style.swift`), 8 Sprachen mit
  Sprachauswahl (`Sources/L10n.swift`, sofort wirksam über `.id`), Wörterbuch 40 Begriffe, Demo „Feldpost 1916“ (`beispielseite.py`),
  Tests (`Tests/ZeilenweiseTests.swift`), Bildschirmfoto-Liste, Symbol (Platzhalter), `docs/zeilenweise/privacy.html|support.html`.
  Proxy-Rezept: `target_language` (Tests 95/95). `scripts/aktive_apps.txt` auf diesem Zweig = nur Zeilenweise.
  Übersetzungen FR/ES/IT/PT/NL/PL von Unter-Agenten (Skripte im Scratchpad, nicht dauerhaft); zweites Gegenlesen steht noch aus.

## Stand Teil 4 (15.12. ~03:45 Wien) – für den Nachfolger zuerst lesen
- **Name ManuLinea eingebaut** (d5177684): CFBundleDisplayName, Kamera-Text, 8 × Localizable/InfoPlist, Startseite, Export-Name, privacy/support,
  `marke/store-texte.md` (Name + Untertitel 8 Sprachen). Ordner/Bundle-ID/Proxy/Kauf-IDs bleiben `zeilenweise`.
- Alegreya/Sometype-Schriften + UIAppFonts entfernt; dunkler Akzent #B444AF (Weiß 4,8:1). Stilregister: Zeile „ManuLinea … UV-Licht“ (Platz 1, reserviert).
- **Logo Runde 1** (`marke/abstimmung-logo.md`, `marke/logo/`): Astra A/C umgefärbt + 3 Claude-Symbole, blind bewertet (Unter-Agent: K1 25/30 vorn).
  Verbessert zu **K1b** `claude-3b-zeile-abschrift.svg` (Handschrift-Karte + Abschrift-Blöcke auf UV-Orchidee) = **vorläufiges AppIcon** (icon.png),
  `icon_motif.py` entfernt. Astra `frage-logo-manulinea-1` eingereiht (cznay1) → Ergebnis gemeinsam bewerten, bis 3 Runden, Platz 1 einsetzen.
  Render-Skript für Tafeln lag im Scratchpad (Playwright: SVG → PNG, Tafel mit 260/60/40 px) – bei Bedarf neu schreiben.
- **Astras Inhaltspunkte eingebaut**: Latein-Ebene „Aufgelöst“ (`layer.resolved`), Personen-Karte nimmt Ereignisse nur aus selbst zugeordneten Seiten
  (keine Verschmelzung gleicher Namen), Abo-Text „bis zu 300 Seiten im Monat“ statt „unbegrenzt“, Paket **100 Seiten** (`zeilenweise.pages100`),
  Wörterbuch: Fundstellen-Karte „In Ihren Seiten gefunden“ + „Gefunden in: <Seite>“ statt Daumenregister A–Z. Lineal hatte schon keine Prozentzahl.
  Offen: doppelter Foto-Einstieg (großer Knopf + Menü) prüfen; Ich ruhiger (Preistabelle raus aus Einstellungen).
- **Diese Swift-Änderungen sind noch NICHT gebaut** (alle [skip ci]). Bau-Lauf 49444337078 + Bildschirmfotos 49444422672 (Commit 94074554) und
  TestFlight 49443494803 – CI 49444337078 GRÜN (94074554, UV-Licht). Fotos-Lauf 49444422672 abgebrochen (veraltet), ersetzt durch Bau-Lauf 2: CI 49446059725 GRÜN (402fbd16, alle Teil-4-Änderungen); Fotos-Lauf 49446152641 läuft. **TestFlight 49443494803 gescheitert: App-Eintrag bei Apple fehlt** (Error Downloading App Information) → Frage `uebersetzer-appstore-eintrag` + HUERDEN (cznay1); nach Antwort „Erledigt“ TestFlight neu starten (Ordner Zeilenweise, 1×/Tag). Danach: nächster Bau-Lauf mit `[fotos]` über alles (Lauf 2 des Tages).
- Danach: Design-Blindtest mit den neuen Bildschirmfotos (Unter-Agent + Astra, Cal-AI-Bezug), App-Store-Beschreibung je Sprache.

## Stand Teil 3 (15.12. ~03:40 Wien) – für Teil 4 zuerst lesen
- **Name gewählt: ManuLinea** (`marke/abstimmung-name.md`; Claude + Astra + blinder Zweitbewerter). Noch NICHT in der App umgesetzt:
  `CFBundleDisplayName` in project.yml, Texte mit „Zeilenweise“ als App-Name in den 8 `Localizable.strings`/`InfoPlist.strings`
  (Funktionsname „zeilenweise“ darf bleiben), privacy/support-Seiten, Store-Untertitel aus abstimmung-name.md. Ordner/Bundle-ID/Proxy bleiben.
- **Grundstil neu „UV-Licht“** nach koordination/DESIGN_STANDARD.md (23:25/23:35): Weiß/#F6F7F9, Akzent UV-Orchidee #A3229E, SF Pro, Karten r18,
  Pillen-Knöpfe – `Sources/Style.swift`, Views angepasst, `entwuerfe/abstimmung.md` Runde 2 (Astra-Urteil + Antwort). Commit mit `[fotos]` = Bau-Lauf 1 am 15.12.
  Offen: Akzent im STILREGISTER eintragen; dunkler Akzent #C04DBB nur 4,2:1 mit Weiß → etwas dunkler wählen; ungenutzte Alegreya/Sometype-Schriften
  + UIAppFonts entfernen; Astras inhaltliche Punkte aus abstimmung.md (Wörterbuch Fundstellen statt A–Z, Ich ruhiger, Lineal ohne Prozent,
  „Aufgelöst“ bei Latein, Namen nicht automatisch zusammenlegen, Paketpreis).
- **Weitere Astra-Runde Design nötig** (Standard Abschnitt 4): neue Bildschirmfotos (aus dem [fotos]-Lauf) + Blindtest Unter-Agent und Astra mit Cal-AI-Bezug.
- **Logo**: Astra-Symbole A (beleuchtetes Zeilenfenster) und C (Klammer Original↔Abschrift, passt zu ManuLinea) in
  `docs/qualitaet/gegenlesen/frage-name-zeilenweise-1.md` Abschnitt 3 (SVG, Zinnober → auf UV-Orchidee umfärben). Claude: ≥ 3 eigene Symbole
  (`icon_motif.py` ist Platzhalter), blind gemeinsam bewerten, Astra-Auftrag `frage-logo-manulinea-1`, dann AppIcon ersetzen.
- **Übersetzungen**: Astra-Befunde eingearbeitet (`entwuerfe/sprachen-gegenlesen-1.md`); offen: Datenschutz-Wortlaut A17 (Inhaber-Frage).
- TestFlight-Lauf 49443494803 (Fassung 1, alter Stil) – Ergebnis prüfen.

## Nächste Schritte
1. Astra-Ergebnis lesen, Astras HTML zu Bildern rendern (entwuerfe/astra/), alle Entwürfe gemeinsam bewerten, bis 3 Runden → Platz 1 (vorab freigegeben).
2. (erledigt bis auf Astra) Entwürfe: STILREGISTER lesen; 5 eigene Grundstile (kein Sepia/Creme-Klischee); Bildschirme: Lesen (Start/Mappe-Übersicht), Fotografieren,
   Ergebnis zeilenweise, Wort-Detail, Wörterbuch, Ich/Sprache, Bezahlseite; je Bildschirm Marktführer-Nachzeichnung + 4 eigene;
   Astra-Entwürfe + Abstimmung (qa/gegenlesen.py, Workflow „Konzept-Gegenlesen“ – Zeile in docs/qualitaet/gegenlesen/anfrage.txt); Platz 1 bauen.
3. (erledigt, Fassung 1) Bau mit Platz 1 sofort beginnen (Stil Lichttisch, Empfehlungen x-2), nicht auf Astra warten: `cp -R Apps/Restlos Apps/Zeilenweise/…`-Muster
   nach docs/NEUE_APP_HINZUFUEGEN.md (Restlos als Vorlage, `.premium` + `.textRole`), appID `zeilenweise`, Models.swift passend zum Proxy-Schema
   (lines[].top/bottom für den Zeilen-Streifen), Views: Lesen, Ergebnis zeilenweise, Wort-Detail, Mappe, Wörterbuch (lokale JSON-Liste), Ich mit
   Sprachauswahl (L10n.swift, 8 Sprachen), Demo-JSON (Feldpost 1916). Theme zentral, damit Grundstil/Varianten austauschbar bleiben.
4. Erkennungs-Probe mit gemeinfreien Kurrent-/Latein-Seiten (H3), Kosten je Seite messen (H4).
5. check_strings (grün). Prüflauf 49338359914 (b8a37720) wurde nach 1,5 h ohne freien Mac-Rechner abgebrochen (kein Code-Fehler).
   Neuer Lauf per workflow_dispatch: 49392126209 (b31825e5, 14.12. 22:05 Wien, 2. Lauf des Tages). Durchsicht des Codes durch Unter-Agenten: keine Fehler gefunden.
   **Lauf 49392126209 GRÜN (Bau + Tests).** TestFlight-Lauf 49443494803 gestartet 15.12. ~03:05 Wien (Ordner Zeilenweise) – Ergebnis prüfen.
   Bildschirmfotos: nächster Bau-Commit mit `[fotos]` (nach Einbau Name/Design/Übersetzungen).
   (erledigt) dann TestFlight (Workflow „TestFlight“, Ordner Zeilenweise,
   höchstens 1×/Tag) und Bildschirmfotos (Commit mit `[fotos]`).
6. Name + Logo (Aufträge 19:40/19:50): eigene 8 Namen in `marke/claude-namen-1.md` (Platz 1 Ductus, 2 Lectio, 3 Tintra; Marken-/Domain-/App-Store-Prüfung
   noch offen). Astra-Auftrag `frage-name-zeilenweise-1` steht in anfrage.txt (cznay1, 14.12. ~18:05 Wien); Ergebnis `docs/qualitaet/gegenlesen/frage-name-zeilenweise-1*.md`
   → blind gemeinsam bewerten (bis 3 Runden), Ergebnis ohne Rückfrage übernehmen, dann Logo und ggf. Grundstil anpassen.
   Astra-Läufe nie parallel anstoßen (SOLL.md 20:20): nur dispatchen, wenn kein Lauf „Konzept-Gegenlesen“ läuft/wartet.
7. (erledigt, Teil 3) Wörterbuch-Bedeutungen in FR/ES/IT/PT/NL/PL (a1caceca, Test prüft alle 8 Sprachen). Astra-Gegenlesen aller Texte + Wörterbuch
   beantragt: `sprachen-zeilenweise-1` (cznay1, Ergebnis `docs/qualitaet/gegenlesen/sprachen-zeilenweise-1*.md`) → Befunde einarbeiten.
   Erzeuger der Textliste: Skript im Scratchpad (liest Resources/*.lproj + glossary.json), bei Bedarf neu schreiben.

## Meilensteine (Schätzung)
| Meilenstein | Datum | Schätzung |
| --- | --- | --- |
| Leitbild + Soll | 14.12.2026 | nein (erledigt) |
| Entwürfe + Astra-Abstimmung, Platz 1 | 17.12.2026 | ja |
| Erkennungs-Probe Kurrent/Latein | 18.12.2026 | ja |
| Erste Testversion (TestFlight) | 22.12.2026 | ja |
| Einreichen bei Apple (nach Hürden und Ja) | 15.01.2027 | ja |
| Veröffentlichung im App Store | 25.01.2027 | ja |
