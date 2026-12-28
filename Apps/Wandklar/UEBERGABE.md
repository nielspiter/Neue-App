# Wandklar – Übergabe (Stand 14.12.2026)

Zweig: `claude/wandklar-leitbild` (von `claude/project-thread-hebc7k`). Chat: „1 App-Programmierung › Wandklar“ (beide Konten;
Startauftrag `koordination/start/wandklar.md` auf `cznay1`). Startsatz für einen Nachfolger:
„Lies Apps/Wandklar/UEBERGABE.md auf deinem Zweig claude/wandklar-leitbild und mach weiter.“

## Funktion (28.12.2026)

- FM1: Das erste Foto wird sofort ausgewertet (6 statt 7 Tipper beim Erststart, danach 2 statt 3; am Quelltext gezählt). „Nah- und Raumfoto dazu“ steht unter dem
  Auslöser und schaltet auf bis zu drei Fotos um (`AppRecipe.scanConfig(morePhotos:)`). Unscharf, unbrauchbar und Folgefoto kosten weiter nichts.

## Stand 28.12.2026 (Mängel der Nachprüfung vom 27.12.)

- Eine Entscheidungsstelle zum Selbst-Entfernen: `Sources/RemovalDecision.swift`. Alle Ansichten und die Rückfrage lesen nur sie.
- Fotos kommen nur noch über `Sources/SpotStore.swift` in den Verlauf: mit Befund, ohne Befund (kein Netz) und beim Nachholen.
- Aufnahmedatum (`Sources/PhotoDate.swift`) aus dem Foto oder erfragt; ältere Fotos gelten als nicht bestätigt („?“ am Datum).
- Ohne Dienst-Adresse kein Beispiel-Ergebnis mehr (nur Debug-Bildschirmfotos). Ein nachgefordertes Foto ist frei.
- Lauf 2 (P1 bis P7): `Spot.decision` rechnet Gründe (`Rules.Reason`) aus allen Fotos und Antworten; der Haken „Fachleute“ merkt sich seinen Stand
  (`visitReasonsRaw`, `visitCheckID`). Wasser-Hinweis bleibt bis „Ursache ist behoben“ (`Spot.markCauseFixed`,
  zurück mit `undoCauseFixed`) oder bis die Antwort berichtigt ist (`Spot.saveAnswers`, Frage in `CauseCheckView`).
- Ein nicht ausgewertetes Foto liegt sofort als Datei auf dem iPhone (`KeptDraft`), bis es gespeichert oder verworfen ist; „Alle Daten löschen“ entfernt es.
- Vor dem Hochladen: Rezept `mold.ts` dieses Zweigs veröffentlichen (Sammelzweig hat die alte Fassung) und prüfen, dass der Bau die Dienst-Adresse trägt.

## Stand 24.12.2026 (Prüfrunde)

- Sicherheit: Sah ein früheres Foto nach Fachleuten aus, bleibt die Selbst-Anleitung zu (`Rules.earlierNeedsProfessional`). Messfelder starten leer.
- Kringel und Messung überstehen eine Rückfrage (`FindingDraft`), der eigene Brieftext das Schließen (`Spot.letterDraft`).
- Sprachwechsel gilt sofort überall (`AppLanguage.applyToCore`). Neu: Stelle umbenennen, einzelnes Foto und einzelnen Messwert löschen.
- Rezept `mold` duzt jetzt auf Deutsch und behandelt Tapete und Silikon nach dem Umweltbundesamt: wirkt erst nach Veröffentlichen des Vermittlers.
- `PrivacyInfo.xcprivacy` nennt auch Freitext, Haushaltsangaben und Gerätekennung; dieselben Angaben gehören in App Store Connect.
- Hier nicht gebaut (kein Mac): Bau, Tests und Bildschirmfotos stehen aus.

## Stand 22.12.2026 (Funktions- und Gestaltungsrunde)

- Größenvergleich ist nicht mehr geraten: Umriss mit dem Finger (`Sources/Outline.swift`), Reihenfolge und Schwellen in `Rules.swift` (`Growth`) und `APP.md`.
- Erinnerungen an einer Stelle (`Sources/Reminding.swift`), Löschen an einer Stelle (`Sources/LocalData.swift`).
- Sprachwahl setzt auch `AppleLanguages` (gemeinsame Seiten und KI ab dem nächsten Start).
- Neue Gestaltung nach `design/Wandklar.md` (cznay1): Tinte statt Akzentknöpfe, Himmelblau nur für den Kringel, keine Pillen, keine Riesenzahlen.
- Rezept `mold` geändert (Sprachen, Anrede, kein Anfassen/Riechen): wirkt erst nach neuem Veröffentlichen des Vermittlers (`proxy.yml`).
- Nur am Gerät prüfbar: echte Mitteilungen samt Antippen, Kamera mit Vorlage, Qualität der KI-Antworten, Einkreisen mit dem Finger.

## Stand 23.12.2026 ca. 17:50 Wien (Konto 1, Besitzer)

- Inhaber: Ansprache „du“ (Frage wandklar-ansprache). Die Umstellung auf „Sie“ vom 22.12. (966fe1b0) ist zurückgenommen: deutsche Texte duzen,
  Brief an den Vermieter bleibt höflich; Test `testGermanIsInformal` (Commit d3fd67e8).
- Prüflauf 51366359401 zweimal ohne Mac-Rechner abgebrochen („not acquired by Runner“, kein Code-Fehler). Beim nächsten Wecker einmal
  `rerun-failed-jobs`, danach TestFlight.
- Astra-Guthaben wieder da; `frage-design-murento-blind-1` wartet in der Warteschlange (Bilder vom 17.12., Gestaltung seit 22.12. neu).

## Stand 17.12.2026 ca. 09:30 Wien (Konto 1, Besitzer)

- Bildschirmfotos endlich da (6. Versuch, `docs/screenshots/Wandklar-*.jpg`, 17.12. 07:23 UTC).
- Blindtest Claude-Unter-Agent: (a) ja, (b) **KI-Standard** (nicht bestanden), (c) nein. Einzelheiten und Umsetzung: `entwuerfe/abstimmung.md`.
- Sofort behoben: Stufen-Schild abgeschnitten, enge rechte Spalte der Stellen-Zeilen, zu viel Text oben im Befund. Push ohne `[skip ci]` = Prüflauf.
- Testversion 4 auf TestFlight (Lauf 50017664673, 2. Versuch). Astra-Blindtest eingereiht, wartet auf OpenAI-Guthaben (Frage astra-guthaben-1512).
- Nächste Schritte: eigene Handschrift ausbauen (Kreidekreis als Illustration auf Zustimmung/
  leeren Zuständen, statt Symbol-Kacheln); Kern-Wünsche (Zustimmungsseite, Knopffarbe, Mittelknopf) an die Steuerung.

## Stand 16.12.2026 ca. 13:15 Wien (Konto 1, Besitzer)

- Besitzer Konto 1 (projekte/wandklar.json). Nächster Schritt nach Design-Standard Nr. 4: Blindtest (Claude-Unter-Agent + Astra) mit echten
  Bildschirmfotos der Testversion 3 (TestFlight 170).
- Bildschirmfotos (screenshots.yml, apps=Wandklar, auswahl 2-,3-,4-,6-,7-): Lauf 49783005360 und automatische Wiederholung 49790531272
  ohne Mac-Rechner abgebrochen („not acquired by Runner“, GitHub-Engpass). Weitere Versuche 49804489533 und 49829133922 (16.12. 13:10 und
  15:10 UTC) und ein Nachtversuch 17.12. 00:10 UTC ebenso abgebrochen (Bau-Mac kam, Foto-Mac nicht). Nicht weiter häufen; der Steuerung gemeldet.

## Design-Standard + Murento (15.12.2026, Konto 2)

Ersetzt den Kreidekreis-Stil nach `koordination/DESIGN_STANDARD.md` (cznay1, Inhaber 14.12. 23:25). Commit 1b9a5ad8, CI-Lauf 3355
(49405667173): 1. Versuch ohne Mac-Rechner abgebrochen („not acquired by Runner“, kein Code-Fehler), Wiederholung **grün** (29 Tests).
TestFlight: Lauf 170 (49448181216) **erfolgreich hochgeladen** (15.12. 02:58 UTC; erscheint nach 5–15 Min. Verarbeitung).
- `Sources/Style.swift`: Grund #F6F7F9 / dunkel #0B0B0F, weiße Karten #FFFFFF / #16171C (Radius 20, Schatten 0 4 16 5 %), Text #111318,
  Nebentext #6B7280, Akzent Himmelblau #0EA5E9 (Tönung #E6F6FD, für kleine Schrift #0369A1), Systemschrift (große Zahlen leicht, gerundet,
  `@ScaledMetric`; Titel halbfett), Stufe als weiche Pille + feine Treppe, Kleinüberschriften grau/regular, „Auch möglich“ als hellgraue Fläche,
  Kreidekreis fein (2 pt) in Himmelblau, Hauptknopf schwarze Pille (im Dunkelmodus hell), Zweitknopf hellgraue Pille. Keine Rahmen, Stempel, Striche.
- Theme: accent 0x0EA5E9, accentSecondary 0xE6F6FD, cornerRadius 20, surface .elevated, buttonShape .capsule, backdrop .grouped, Titel semibold;
  AccentColor-Asset. Eigene Schriften samt `UIAppFonts` und `Resources/Fonts` entfernt.
- Name **Murento**: `displayName`, `CFBundleDisplayName`, Kamera-Text (project.yml + InfoPlist.strings 8 Sprachen), alle Texte in 8 Sprachen,
  Titel der Erinnerungen. Unverändert: Bundle-ID, Ordner/Target „Wandklar“, Abo-IDs, Proxy-Rezept `mold`.
- App-Symbol: weißer Grund, dunkler Fleck #111318, feiner himmelblauer Kreidekreis, flach (`icon_motif.py` über `scripts/make_icon.py`,
  Aufruf im Kopf der Datei); Vektor `marke/symbole/murento-symbol.svg`.
- Offen: Hauptknopf der Kern-Bildschirme (Bezahlseite, Kamera, Mittelknopf) ist Himmelblau mit Weiß – Kontrast nur ca. 2,8:1 (eigene Knöpfe
  deshalb schwarz); Vorschlag: im Kern einen dunkleren Ton oder schwarze Schrift erlauben. Du/Sie: App bleibt bei „du“ (Frage an den Inhaber).
  STORE.md und App-Store-Texte nennen noch „Wandklar“. Blindtest nach Standard Nr. 4 (Claude + Astra) steht aus; keine Bildschirmfotos erzeugt.

## Bau Kreidekreis (14.12.2026 ca. 23:00 Wien, Konto 2)

Umgesetzt (Commit a7e8a942, CI-Lauf 3318 / 49395135897 **grün**, 29 Tests ohne Fehler):
- `Sources/Style.swift`: Farben (hell + dunkel), Schriften über `Font.custom(…, relativeTo:)`, Bausteine `Stamp`, `StageSteps` („Stufe n/3“),
  `UrgencyMark`, `ChalkCircle`/`ChalkPhoto`, `Hairline`, `MonoLabel`, Knopfstile `.chalkPrimary`/`.chalkOutline`, `.wandBackground()`.
  Theme in `Recipe.swift`: accent #5B3CC4, accentSecondary #F2C230, cornerRadius 2, surface .outlined, backdrop .plain; AccentColor ebenso.
- Schriften (OFL) in `Resources/Fonts/` + `OFL.txt`, `UIAppFonts` in `project.yml`. Bricolage Grotesque gibt es bei google/fonts nur als
  variable Schrift: daraus mit fontTools zwei feste Schnitte erzeugt (Bold, ExtraBold; kein reservierter Name).
- Start: große Zahl („2 Stellen wirken größer.“), Knopf „Kontrollfoto <Raum> jetzt“, Wandliste mit Kreidekreis-Foto, Stempel, Stufen-Treppe,
  Trend in Worten, „seit …“, Kontroll-Leiste 14 Tage, Mediathek-Link. Erster Start (keine Stelle): Raumwahl → Kamera, „Ohne Raum fotografieren“,
  „Foto auswählen“. Der gewählte Raum geht wie bei Kontrollfotos als `room` mit (steht im Datenblatt) und ist beim Speichern vorgewählt.
- Verlauf: Stellenwahl oben, früher/heute nebeneinander, Urteil in Worten („Wirkt größer als am …“), ohne Zentimeter (außer beide selbst gemessen),
  Kontrollfoto + PDF für Vermieter, „Andere Stellen“; Vergleichs-Schieber, Ursachen-Check, Fahrplan bleiben in der Stelle.
- Befund: Protokollblatt (Ort · Datum, Hauptsatz „Die Flecken könnten Schimmel sein.“ + „Am Foto allein … nicht sicher“, kleines Foto mit
  Kreidekreis, Stempel + Stufe, „Sicherheit: mittel“, Schritte, gestrichelte Box „Auch möglich“ mit „Fehlender Geruch schließt Schimmel nicht aus.“,
  Grenzen in normaler Schrift); Ursachen/Größe/Gesundheit weiter aufklappbar, Rückfrage, Nachmessen, Speichern unverändert.
- Profil: zwei Reiter „Wohnung“ (Steckbrief, Gelüftet heute, Fragebogen neu, Grenzen) / „App“ (Kern-Einstellungen mit Sprache, Abzeichen, Löschen).
- Lüften: Lüft-Band 6–24 Uhr mit Plan-Zeiten, gelber Jetzt-Strich, „Jetzt gelüftet“ (hakt die passende Zeit ab), „So wirkt es“; Plan, Messwerte usw. darunter.
- Menüleiste: Kern-Leiste `.dock` bleibt, Mittelknopf jetzt „+“ mit Wort „Neue Stelle“.
- 71 neue Texte in 8 Sprachen, `check_strings.py` grün.

Nicht umgesetzt / offen:
- Prüfen „Foto + freiwillige Frage“ (Frage während der Auswertung) braucht eine Kern-Änderung (ScanFlow) → weggelassen, Kern-Wunsch.
- Menüleiste als reine Wort-Leiste mit gelbem Strich und eckigem Block: Kern-Arbeit (`.dock` zeichnet runden Knopf, Akzent-Markierung).
- Kern-Bildschirme (Fragebogen, Bezahlseite, Kamera, Einstellungsliste) nutzen weiter die Systemschrift; Stelle-Detail nur Farben/Ecken angepasst.
- Profil-Steckbrief ohne Baujahr/Räume: die App kennt diese Angaben nicht (nichts erfunden).
- Anrede: Entwürfe siezen, die App duzt überall → neue Texte duzen (einheitlich); Entscheidung des Inhabers offen.
- Nach dem Fragebogen geht die App direkt zur Kamera (`entry: .straightToScan`); die Raumwahl sieht man, solange noch keine Stelle gespeichert ist.
- App-Symbol unverändert (Vorschläge in `marke/`). Nächster Schritt: TestFlight (`testflight.yml`, app=Wandklar), Bildschirmfotos mit `[fotos]`.

## NEU 14.12.2026 ca. 20:00 Wien (Konto 2 übernimmt bis Mi 16.12. 9:00, Startauftrag koordination/start-konto2/wandklar.md)

Erledigt (Vorrang a):
- Neue Entwurfs-Frage nach SOLL.md 15:40/16:30/17:00/17:15/17:30/18:15: `entwuerfe/gen_stile.py` → `entwuerfe/stile/frage.json`
  (= `koordination/projektseite/fragen/wandklar-entwuerfe.json` auf cznay1) und Vorschau `entwuerfe/stile/auswahl.html`;
  Bilder `entwuerfe/stile/bilder/` (`render_stile.py`, braucht `NODE_PATH=$(npm root -g)`).
- 5 eigene Grundstile (Kreidekreis = Platz 1, Feuchtemesser, Lichtpause, Taupunkt, Fliesenfuge), im Stilregister eingetragen.
- 7 Bildschirme × 5 Varianten (V1 = Marktführer-Nachzeichnung, V2 = Platz 1), Bewertung `entwuerfe/bewertung.md`.
- Blinder Claude-Prüfer: gleiche Wahl auf 7/7, „eher Agentur“; seine 5 Verbesserungen eingebaut (Runde 2). `entwuerfe/abstimmung.md`.
- Astra Runde 1 (blind, Fassung Runde 0) gestartet: anfrage.txt Lauf 39 `frage-design-wandklar-1`, per Workflow-Dispatch
  (kein CI-Lauf). Ergebnis kommt nach `docs/qualitaet/gegenlesen/frage-design-wandklar-1.md` (cznay1); Kosten in docs/qualitaet/kosten.md.
- Annahme Kreidekreis in `koordination/entscheidungen/wandklar.md`; Soll-Punkt „5a. Kein KI-Look“ in `SOLL.md`.

**Stand 14.12. ca. 17:15 UTC:** Astra Runde 1 ist da (einig nur bei Befund und Lüften). Stellungnahme mit allen Übernahmen und Ablehnungen
steht in `entwuerfe/abstimmung.md` – als Erstes umsetzen: gen_stile.py je strittigem Bildschirm eine zusammengeführte V6 (Start V2+V4 Erststart,
Prüfen V5 + Foto, Verlauf V4 + Stellenliste ohne cm, Profil V4 einspaltig, Befund mit Hauptsatz oben), Kreidekreis-Akzent #5B3CC4 statt #3346E0,
Bilder neu, Stellungnahme als eigene Datei `docs/qualitaet/gegenlesen/stellungnahme-design-wandklar-1.md` auf cznay1, dann Runde 2 einreihen.
Zusätzlich Nachtrag 18:35: Astra-Entwurfsauftrag `design-wandklar-entwurf-auftrag.md` (Vorbild: andere Apps in anfrage.txt, z. B. design-paket-entwurf).
Hürden stehen in koordination/HUERDEN.md (4 Zeilen wandklar). Warteschlange in anfrage.txt ist lang (max. 8 Zeilen je Lauf) – eigene Zeile nach Ergebnis auskommentieren.

**Stand 14.12. ca. 17:35 UTC:** Runde-2-Entwürfe fertig (V6, abstimmung.md). Eingereiht in anfrage.txt: `frage-design-wandklar-entwurf-1` (Astra entwirft
selbst, 14 HTML + 1 Stil) und `frage-name-wandklar-1` (Name + 3 SVG-Symbole). Wenn da: Astras HTML nach `entwuerfe/astra/` legen, mit unseren rendern,
alle blind bewerten lassen (Claude-Unter-Agent + Astra-Erwiderung), Name/Symbol gemeinsam wählen (marke/), dann Bau. Eigene Zeilen nach Ergebnis mit `# erledigt:` auskommentieren.

Nächste Schritte (in dieser Reihenfolge):
1. Astra-Ergebnis lesen, in `abstimmung.md` eintragen. Bei Abweichung: Stellungnahme schreiben oder Entwurf verbessern, Runde 2 an Astra
   (neue Bilder aus `stile/bilder/` + `grau-*.png` nach `docs/qualitaet/gegenlesen/eingabe/design-wandklar/` auf cznay1, neue Zeile
   `frage-design-wandklar-2: <auftrag> docs/qualitaet/gegenlesen/frage-design-wandklar-1.md <stellungnahme> <bilder>` in anfrage.txt,
   alte Zeile mit `# erledigt:` auskommentieren, Commit `[skip ci]`, dann `gh api -X POST repos/nielspiter/neue-app/actions/workflows/gegenlesen.yml/dispatches -f ref=claude/project-thread-cznay1`).
   Höchstens 3 Runden; Ergebnis gilt als vom Inhaber freigegeben (18:15 A). Fragen-Datei dann auf status „erledigt – vorab freigegeben“.
2. Bau (parallel erlaubt): Grundstil Kreidekreis in die App. Schriften (OFL) als TTF nach `Resources/Fonts/` (Bricolage Grotesque,
   Atkinson Hyperlegible Regular/Bold, IBM Plex Mono Medium), `UIAppFonts` in `project.yml`; neue Datei `Sources/Style.swift`
   (Farben, `Font.custom(..., relativeTo:)`, Stempel, Stufen-Treppe, Kreidekreis-Form, Haarlinie). Theme in `Recipe.swift`: accent #3346E0,
   accentSecondary #F2C230, cornerRadius 2, surface .outlined, backdrop .plain. Dann HomeView (Wandliste), SpotsView (Wachstumsmaß),
   FindingResultView (Protokollblatt), AirView (Lüft-Band), ProfileScreen (Steckbrief) nach V2. Kern nicht ändern: Menüleiste bleibt `shell: .dock`
   (reine Wort-Leiste wäre Kern-Arbeit), Prüfprotokoll-Zeilen im Kernablauf ebenso → als Kern-Wunsch melden.
3. Texte in 8 Sprachen (`scripts/check_strings.py`), Push ohne `[skip ci]` = ein Prüflauf, danach TestFlight (Testversion 3).

## Stand 14.12.2026 ca. 16:00 Wien (Konto 1, Chat „1 App-Programmierung › Wandklar“)

Leitbild-Verfahren Schritte 1–4 erledigt (Branchenführer **Mold Finder AI**, `LEITBILD.md`, 42 Entwürfe,
Entwurfsseite https://claude.ai/artifact/8VE8YvKPJKwNScyCvBhSwM). **Schritt 5 (Bau) läuft mit der Annahme Platz 1**
(Grundregel „Alles auf Auto“, `koordination/entscheidungen/wandklar.md` auf `cznay1`):

| Bildschirm | Platz 1 | Umsetzung |
|---|---|---|
| Start | B1: ein Satz, zwei große Knöpfe, zuletzt geprüft mit Stufe | `HomeView`: „Fleck prüfen“, Foto aufnehmen / Aus Fotos wählen (Mediathek startet die Prüfung direkt), fällige Kontrollfotos, Zeilen mit Stufen-Schild; Lüften-Karten nur noch im Bereich Lüften |
| Kernablauf | A2: Scan-Strahl mit Schritten | schon so (`discovery: .beam`, vier Schritte) |
| Menüleiste | A1: Symbole mit Wörtern, kantiger Mittelknopf | `shell: .dock`, Knöpfe „block“; Bereiche jetzt **Prüfen · Verlauf · [Kamera] · Lüften · Profil** |
| Verlauf | B1: Zeilen mit Stufe, Vergleichen, PDF für Vermieter | `SpotsView`: „N Stellen unter Beobachtung“, Stufen-Schild je Zeile, Knöpfe „Früher und heute vergleichen“ und „PDF-Bericht für Vermieter“ |
| Befund | B1: vier aufklappbare Blöcke + Sicherheit, zweite Erklärung, kein Gutachten | `FindingResultView`: Was ich sehe · Wie dringend · Größe und Ausbreitung · Was jetzt tun (`FoldBlock`) |
| Profil | A1: gruppierte Zeilen, Wohnsituation oben | schon so; neu Zeile **Sprache** |
| Gesamtbild | A1: hell und ruhig | schon so (`backdrop: .plain`) |

**Sprachen:** Sprachauswahl in der App (Profil → Sprache: Wie das iPhone, Deutsch, English, Français, Español, Italiano,
Português, Nederlands, Polski), sofort wirksam (`Sources/L10n.swift`, `AppLanguage`). Texte in 8 Sprachen
(`Resources/<sprache>.lproj`). Grenzen bis zur zentralen Kern-Aufgabe: Kern-Bildschirme (Fragebogen, Bezahlseite,
Kamera) und KI-Antworten folgen der Sprache des iPhones; Bezahlseite und Abzeichen-Namen wechseln erst beim nächsten Start;
der Proxy kennt NL/PL noch nicht (Antworten dann englisch, gemeldet von Fundwert).

**Prüflauf:** `scripts/aktive_apps.txt` enthält auf diesem App-Zweig zusätzlich `Wandklar` (beim Einmischen in den
Sammelzweig NICHT übernehmen). Ein Push ohne `[skip ci]` startet den einen Prüflauf. Danach TestFlight
(`testflight.yml`, app=Wandklar).

## Neu 14.12.2026 ca. 16:30 Wien: Entwurfsseite neu (Aufträge 14:40/14:50/15:00)

`entwuerfe/auswahl.html` (Erzeuger `entwuerfe/gen_auswahl.py`): oben „Grunddesign wählen“ mit 5 Farbwelten (Klarblau = Empfehlung,
Taupunkt-Nacht, Werkzeug-Gelb, Kalkweiß & Indigo, Petrol & Koralle), ein Klick färbt alle Bildschirme um; darunter 7 Bildschirme
(Start, Kernablauf, Menüleiste, Verlauf, Befund, Profil, Lüften) mit je 5 Varianten: 1 = „So macht es der Marktführer (Mold Finder AI)“,
2–5 eigene, eine „Empfehlung“. Gebaut sind jetzt die Empfehlungen (Annahme): **Grunddesign Klarblau** (Theme, AccentColor, App-Symbol)
und je Bildschirm Variante 2, beim **Befund Variante 3 „Stufe und Schritte zuerst“** (Stufe und Heute-Schritte immer oben, Blöcke
Was ich sehe · Größe und Ausbreitung · Gesundheit und Fachbetrieb). Die alte Seite (`entwuerfe/project/`, Platz 1–4) ist überholt.

## Meilensteine (Schätzungen)

| Meilenstein | Datum | Stand |
|---|---|---|
| Leitbild, Soll, 42 Entwürfe, Entwurfsseite | 14.12.2026 | erledigt |
| Bau nach Platz 1 + 8 Sprachen + Sprachauswahl | 14.12.2026 | erledigt (00739c72) |
| Prüflauf grün | 14.12.2026 | erledigt (CI-Lauf 49291503649) |
| Testversion auf TestFlight | 14.12.2026 | erledigt (Lauf 49295514019, hochgeladen) |
| Testversion 2: Empfehlungen (Klarblau, Befund V3) | 15.12.2026 | Prüflauf 49302622524 zweimal ohne Mac-Rechner abgebrochen (GitHub-Engpass „not acquired by Runner“, kein Code-Fehler); beim nächsten Wecker einmal `rerun-failed-jobs`, dann TestFlight |
| App-Store-Texte 8 Sprachen | 14.12.2026 | erledigt (`STORE.md`) |
| Rückmeldung des Inhabers eingearbeitet | 23.12.2026 | offen |
| App-Store-Texte und Bildschirmfotos in 8 Sprachen | 30.12.2026 | offen |
| Freigabe nach Messlatte + Ja des Inhabers | 8.1.2027 | offen |
| Veröffentlichung im App Store (Endziel) | 15.1.2027 | offen |

## Dateien

| Datei | Inhalt |
|---|---|
| `LEITBILD.md` | Leitbild, Soll, Stand der Entwurfsseite |
| `SOLL.md`, `APP.md` | älteres Soll-Konzept und Steckbrief |
| `entwuerfe/project/` | die veröffentlichten Dateien der Entwurfsseite (`canvas.json` + eine `.dc.html` je Bildschirm + `Auswahl.dc.html`) |
| `entwuerfe/brief.md` | Entwurfs-Auftrag (feste Farben, Schrift, Pflicht-Hinweise, Beispieldaten) |
| `entwuerfe/setA.html`, `setB.html`, `rank.json` | Satz A, Satz B, Rangliste |
| `entwuerfe/gen_a.py`, `build.py` | Bauskripte (Pfade zeigen auf einen alten Scratch-Ordner; vor Gebrauch anpassen) |

Seite ändern: Datei unter `entwuerfe/project/` bearbeiten und mit dem Artifact-Werkzeug an dieselbe Adresse veröffentlichen
(`url` wie oben, `root` = `Apps/Wandklar/entwuerfe`, nur geänderte Dateien schicken).

## Verlauf

- 2026-12-13 Konto 1: Leitbild, Soll, 42 Entwürfe, Rangliste (Commit 83d56a46); Veröffentlichung im Chat angehalten.
- 2026-12-14 Konto 2: Übernommen; Entwurfsseite veröffentlicht, Übergabe angelegt, gemeldet.
- 2026-12-14 Konto 1: Bau nach Platz 1 (Annahme), Sprachauswahl, 8 Sprachen; Prüflauf grün, Testversion auf TestFlight hochgeladen.

## Nächste Schritte

1. Rückmeldung des Inhabers zur Testversion abwarten, dabei weiter: Videos zu Mold Finder AI auswerten (Aufgaben 5/6), Übersetzungen gegenlesen lassen (Aufgabe 21).
2. App-Store-Texte und Bildschirmfotos in 8 Sprachen (Aufgabe 26).
3. Hinweis: Build-Warnung – ab April 2027 ist das iOS-27-SDK Pflicht (Xcode 27).
