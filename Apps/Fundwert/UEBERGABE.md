# Übergabe Estimaro (früher Fundwert, Antiquitäten) · Stand 14.12.2026 23:50 Wien

Auftrag: `koordination/start/fundwert.md` und Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md`, beide auf `claude/project-thread-cznay1`).
Projekt-id: `fundwert` (https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-fundwert). Zweig `claude/fundwert-leitbild` (von `claude/project-thread-hebc7k`),
Commits `[skip ci]`. Entscheidungen: `koordination/entscheidungen/fundwert.md` (cznay1). Projektseite nur über `koordination/projektseite/projekte/fundwert.json`.

## Stand 28.12.2026
- Vierte Runde (Gestaltung E1 bis E7, Klein 1 bis 3) gebaut, siehe `VERLAUF.md`. Prüflauf und Fotosatz über `claude/pruef-fundwert4`. Neue Texte in sieben Sprachen noch nicht von Muttersprachlern gelesen.
- Zweite Runde (M1 und 5 kleine Punkte): fester Satz an jedem Verkaufsweg und über jedem Anzeigentext, vierte Gruppe Ausgrabungsfunde/Kulturgut, Hinweis aufhebbar. Dritte Runde (Satz unter jeder Antwort, Hinweis aus Antworten übernehmen). Prüflauf über `claude/pruef-fundwert3`.
- App Store Connect, Datenschutz-Angaben: neben Fotos auch Geräte-Kennung und „Andere Benutzerinhalte“ (eigene Angaben, Fragen) angeben, jeweils nicht verknüpft, kein Tracking, Zweck App-Funktion.
- Nachbesserung N1 bis N4 und 11 kleine Punkte gebaut (siehe `VERLAUF.md`). Prüflauf über den Wegwerf-Zweig `claude/pruef-fundwert1`.
- Vor einer neuen Testversion: Rezepte `antique` und `furniture` veröffentlichen (neues Feld `clarify_before_sale`, Preisstufen ab 1). Ohne das greift in der App nur die feste Wortliste.

## Stand
- App ist schon weit (Sammelzweig): Bestimmen mit bis zu 4 Fotos, Flohmarkt-Urteil, Sammlung/Vitrine, Bereich Möbel, Fragen zum Stück, 908 Texte DE/EN.
- Leitbild **AntiqSnap** (Abgleich Curio), WorthPoint als vorläufiger Führer verworfen (Begründung `LEITBILD.md` Abschnitt 1).
- Soll-Nachtrag 14.12. in `SOLL.md` (oben): Menü Start · Fragen · [Kamera] · Sammlung · Profil, Sprachauswahl, 8 Sprachen.
- Video-Auftrag: `docs/leitbild/videos/auftraege.md` (cznay1), Ablage `docs/leitbild/videos/Fundwert/`.

## Meilensteine bis zur Veröffentlichung (Schätzungen)
| Meilenstein | Datum |
| --- | --- |
| Leitbild + Soll | 14.12.2026 (erledigt) |
| Entwurfsseite Platz 1–4 | ca. 15.12.2026 |
| Bau mit Platz 1 (Menü, Sprachauswahl), offline geprüft | ca. 17.12.2026 |
| Texte in 8 Sprachen + Gegenlesen | ca. 18.12.2026 |
| Prüflauf + erste Testversion | ca. 19.12.2026 |
| Rückmelderunde Inhaber | ca. 30.12.2026 |
| App-Store-Texte und Bilder in 8 Sprachen | ca. 08.01.2027 |
| Einreichen (nur mit Ja) | ca. 15.01.2027 |
| Veröffentlichung im App Store | ca. 22.01.2027 |

## Entwurfsseite und Bau (14.12.2026)
- Entwurfsseite (privat): https://claude.ai/artifact/3Kbfb3F3aGzpVo7PtvzBw9 · Quelle `entwuerfe/` (`gen_a.py` → `setA.html`, `setB.html` vom zweiten Modell,
  `rank.json`, `build.py` → `seite.html`). Ändern: `rank.json` anpassen, `python3 build.py`, gleiche Datei mit dem Artifact-Werkzeug veröffentlichen.
- Gebaut mit Platz 1: `Recipe.swift` shell `.dock`; `RootView.swift` Reiter `discover` (Start) · `questions` · [Kamera] · `collection` · `profile`,
  Flohmarkt als Blatt (`showFlea`, `-startTab flea` öffnet es); `QuestionsView.swift` neu; `DiscoverView.swift` Werkzeugkasten (4 Kacheln, „Zustand prüfen“
  öffnet die Checkliste des nächsten Stücks); `FindResultView.swift` „Original oder Nachbau?“ direkt unter der Spanne.
- Sprachen: `L10n.swift` `FundLanguage` (Wahl in UserDefaults `fundwert.language`, setzt zusätzlich `AppleLanguages` → Kern-Seiten und KI-Sprache
  spätestens nach Neustart), `LanguagePicker` im Profil, Wurzel `.id(language)`. Texte in 8 Sprachen (922 Schlüssel), übersetzt von einem Modell,
  gegengelesen von einem zweiten (`UEBERSETZUNG_GEGENLESEN.md`). Offen (gemeldet): Proxy kennt nl/pl nicht → KI antwortet dort englisch.
- Tests: `Tests/LeitbildTests.swift`. Offline geprüft: check_strings OK, kernimport 0 auffällig, Quelltext-Wächter wie Basis.

## Konto 2 (ab 14.12.2026 16:12 Wien, Übernahme bis Mi 16.12. 9:00)
Startauftrag: `koordination/start-konto2/fundwert.md` (cznay1). Wecker „Wecker › Fundwert (Antiquitäten) (stündlich)“ (trig_015dEMXz6WWNXjFHGuGDu8iy).
Meldung ÜBERNOMMEN steht in `koordination/meldungen/an-steuerung.md`.

### Erledigt (Konto 2)
- Prüflauf 8d51c8cc (Leitbild-Umbau, 8 Sprachen): CI grün.
- Entwurfsrunde 2 nach SOLL.md 15:40–18:15: `entwuerfe/v2/` – `gen.py` (erzeugt `stile.json`, `bildschirme.json`), `render.py` + `render.js`
  (PNG über Node-Playwright: `python3 render.py [stil]`), `tafel.js` (Übersichten in `tafeln/`), Bilder `bilder/inventar/`, Graustufen `grau/`.
  5 Grundstile: **Inventarkarte (Empfehlung)**, Losnummer, Vitrine bei Nacht, Preisschild, Messschieber (Stilregister eingetragen).
- Zweitprüfer blind: `entwuerfe/v2/pruefer-claude.md` („Agentur“, alle Graustufen-Paare „klar andere App“). Bewertung beider: `entwuerfe/v2/bewertung.md`.
- Astra Runde 1 angefragt: Zeile `frage-design-fundwert-1` in `docs/qualitaet/gegenlesen/anfrage.txt` (cznay1), Bilder `docs/qualitaet/gegenlesen/eingabe/design-fundwert/`,
  Ergebnis erscheint als `docs/qualitaet/gegenlesen/frage-design-fundwert-1.md` (cznay1).
- Entwurfs-Frage `koordination/projektseite/fragen/fundwert-entwuerfe.json` neu (Stile + alle 30 HTML), Status „erledigt“ (vorab freigegeben 18:15).
- SOLL.md Nachtrag „Inventarkarte“ + „Kein KI-Look“. Schriften liegen in `Resources/Fonts/` (Archivo-Variable.ttf, IBMPlexMono-Regular/SemiBold.ttf, OFL-Texte),
  **noch nicht** in `project.yml` eingetragen.

### Platz 1 (Zwischenstand, gilt bis Astra-Einigung)
Start Nr. 2 Karteikasten · Aufnahme Nr. 3 Schritt für Schritt („Foto 2 von 4: Boden“) · Ergebnis Nr. 5 Drei Märkte + Sicherheit je Zeile + „Original oder Nachbau?“
+ Wert-Lineal · Sammlung Nr. 2 Karteikasten mit waagrechten Registern · Fragen Nr. 3 Gespräch je Stück · Profil Nr. 2 Stammblatt. Details und Abstand in `bewertung.md`.

### Teil 3 (ab 14.12.2026 17:12 Wien)
Chat session_017o49zB27pywNAN6YCpBWCr, Wecker „Wecker › Fundwert (Antiquitäten) (Teil 3) (stündlich)“ (trig_01FuxN6Ln8bcNAbzMeThnXe2, :11).
Die alten Wecker von Teil 2 (trig_01717LDDQRBYygG5Wb6m8iRM, trig_01Hhdt5hnYRSwWkvfCjTcXSR) wecken noch Teil 2; Löschen wurde dort nicht zugelassen.
Teil 2 tut bei diesen Weckern nichts mehr.

### Teil 2 (Konto 2, 14.12.2026)
- Astra Runde 1 (`frage-design-fundwert-1.md`) lag beim Start noch nicht vor → mit Platz 1 weitergebaut (vorab freigegeben, Auftrag 18:15).
- Aufgabe 14.5 Grundstil gebaut: `Sources/Views/Inventar.swift` (`Inv`, `InvFont`, `Stempel`, `WertLineal`, `Inventar.nummer`), `Recipe.swift` Theme
  (Stempelrot/Tintenblau, Ecken 2, Rand-Karten, Block-Knöpfe, `brass`/`oxblood` zeigen jetzt auf Tintenblau/Stempelrot), `DiscoverView` neu
  (Aufnahme-Balken, Karteikarte „Zuletzt eingeordnet“, Register A–D, Bestand-Zeile), `ValueRange` und `CatalogHeading` in Mono,
  `FindResultView` Wert-Lineal statt `AskingBar` (Struktur noch vorhanden, unbenutzt). `project.yml`: `UIAppFonts`, 8 `CFBundleLocalizations`.
  Großbuchstaben nur im Stempel (Leitfaden verbietet Großbuchstaben als Schmuck; Feldnamen darum in normaler Schreibung).
- Test `Tests/InventarTests.swift` (Schriften geladen, neue Texte in 8 Sprachen). Prüflauf: siehe VERLAUF.md / CI des Zweigs.
- **Wichtig:** Fundwert steht nicht in `scripts/aktive_apps.txt` (Pause des Inhabers) → frühere „grüne“ Läufe (8d51c8cc, 2948b2b0) haben die App
  NIE gebaut („App bauen“ übersprungen). Seit 1ce40e4d steht auf DIESEM Zweig nur `Fundwert` in `aktive_apps.txt` (wie Schlaf/Wandklar/Pulsbuch);
  beim Einmischen in den Sammelzweig diese Datei NICHT übernehmen. Immer die Job-Liste prüfen („App bauen (Fundwert)“ muss laufen).
  Gemeldet in `koordination/meldungen/an-steuerung.md`. Erster echter Bau: Lauf 49322723320.
- 14.6 begonnen: Sammlung mit waagrechten Karteireitern (`RegisterTabs`) statt Segment-Schalter, Papier-Hintergrund, Gesamtwert in Mono;
  Reiter Fragen als Karteikarten je Stück (Inventarnummer, Fragenzahl); Ergebnis mit `DreiMaerkte` (schnell = unterer Wert, mit Geduld =
  üblich–oben, Händler = `dealerPrice`, Sicherheit je Zeile), Händlerpreis darum nicht mehr doppelt in `ValueEvidence` (`showsDealer: false`).
- Astra-Auftrag `design-fundwert-auftrag.md` (cznay1) um Teil 7 „eigene Entwürfe“ ergänzt (SOLL 18:35). Achtung: `qa/gegenlesen.py` nimmt nur die
  ersten 8 Zeilen von `anfrage.txt`; Fundwert war Zeile 9 → Ergebnis kann dauern (Steuerung räumt die Liste).
- Offen in 14.6: Aufnahme „Foto 2 von 4: Boden“ (Kern-`ScanFlowView`, nur über Texte der `ExtraShot`s machbar), Profil Stammblatt (Kern-Profil).

### Teil 3 erledigt (14.12.2026 18:13–21:30 Wien)
- Lauf 49322723320 war nur in der Warteschlange abgebrochen. Neuer Lauf **49345759957 grün: „App bauen (Fundwert)“ + Tests** (erster echter Bau mit Inventarkarte).
- Astra Runde 1 gelesen (`entwuerfe/astra1/antwort-runde1.md`), Stellungnahme in `entwuerfe/abstimmung.md`: Einigung auf allen 6 Bildschirmen (Start B Fundbuch,
  Aufnahme B, Ergebnis B, Sammlung A, Fragen A Anfragezettel, Profil A). Astra-Entwürfe „Scherenschnitt“ als HTML/PNG in `entwuerfe/astra1/`, von Claude bewertet.
  Grundstil bleibt vorerst Inventarkarte (ruhiger); endgültig mit dem neuen Namen.
- Gebaut: `DiscoverView` Fundbuch („Was hast du gefunden?“, Knopf „Stück fotografieren“, „Standpreis prüfen“, letzter Fund als Karteikarte + 2 Zeilen,
  Erststart ohne erfundene Funde, Werkzeuge A–D darunter); `FindResultView` mit `BezugsZeile` („Geschätzter Privatverkauf · Sicherheit“), aufklappbaren
  `InvAbschnitt`en (Woran erkannt? / Alter und Herkunft / Pflege und Verkauf mit Drei Märkten), „Bodenfoto ergänzen“ bei geringer Sicherheit;
  `QuestionsView` Anfragezettel mit Eingabefeld; Wert-Lineal ruhiger; Zusatzfotos „Foto 2 · freiwillig …“ mit Hinweis je Objektart. Alle Texte in 8 Sprachen.
- Name: `marke/NAME.md` (8 Namen, Platz 1 Valoro, 2 Provena, 3 Antiqo), Symbole `marke/logo/` (Empfehlung c2-lineal). Astra-Auftrag
  `docs/qualitaet/gegenlesen/eingabe/name-fundwert-auftrag.md`, Zeile `frage-name-fundwert-1` (cznay1). Hürden in HUERDEN.md eingetragen.

### Teil 3, späte Runden (22:20–23:50 Wien)
- Bau 49382143846 zweimal in der Warteschlange abgebrochen (kein Rechner frei, kein Code-Fehler). Neuer Prüflauf **49406218641** (Stand 1a33f133) mit allem.
- KI-Rezept: Antworten auf Fragen in drei Absätzen (Proxy-Tests 92/92), wirkt nach Proxy-Veröffentlichung.
- **Name Estimaro** übernommen (Astra `frage-name-fundwert-1`, Kopie `marke/astra-runde1.md`; Ergebnis `marke/NAME.md`). Anzeigename, Kamera-Text, Startseiten-Titel,
  alle „Fundwert“ in 8 Sprachen → Estimaro. Interne Namen (Ziel, Ordner, Bundle-ID, Sicherungs-Kennung `app = "Fundwert"`) bleiben absichtlich.
- **Projektstandard Design 23:25** (`koordination/DESIGN_STANDARD.md`, Fundwert dort Negativbeispiel!): Grundstil „Galerie“ gebaut – `Inventar.swift` Farben
  Weiß/#F6F7F9, Akzent Schwarz #111114, SF Pro (`InvFont` = Systemschrift, skaliert), `RoundedRectangle.invCard` Radius 20 mit feiner Linie, Stempel → leichte Pille,
  Karteireiter → Pillen, Kartenkanten entfernt, „INV.“ → „#“; `Recipe.swift` Theme Radius 20, elevated, capsule, grouped. Stilregister eingetragen. SOLL.md Abschnitt
  „Marke und Gestaltung“ oben. Schriftdateien Archivo/Plex liegen noch drin (UIAppFonts + Test), werden nicht mehr benutzt → später entfernen (Test anpassen).

### Teil 4 (ab 14.12.2026 23:15 Wien)
Chat session_017o49zEa4XheZUZHeFZq3Jh, Wecker „Wecker › Fundwert (Antiquitäten) (Teil 4) (stündlich)“ (trig_01YcV6KUuxd2nfHUHxvpWT2z, :11).
Der Wecker von Teil 3 (trig_01FuxN6Ln8bcNAbzMeThnXe2) weckt noch Teil 3; Löschen wurde nicht zugelassen. Teil 3 tut bei diesem Wecker nichts mehr.

### Teil 4 erledigt (14.12. 23:20 – 15.12. 00:25 Wien)
- Entwürfe v3 nach DESIGN_STANDARD §5 in `entwuerfe/v3/` (`gen.py` → `html/`, `png/` (nicht im Repo), `jpg/`, `tafel-*.jpg`; `pruefung.py` = §4 automatisch,
  `bewertung.md`, `LIESMICH.md`). 3 Grundstile Galerie (Schwarz), Kobalt, Auktionslicht (Orange) × 6 Bildschirme, Fotos aus `Resources/DemoPhotos`.
- Blindtest Claude-Unter-Agent 3 Runden: Runde 1 alle „KI-Standard“; nach Umbau (Losnummer, Studio-Grau, keine Kacheln, Kamera als normaler Reiter,
  Klartext-Urteil Standpreis) besteht nur **Auktionslicht** (ja / menschlich / nein, 4,00). Galerie = Cal-AI-nah und Schwarz doppelt mit Homevia.
- Astra: Zeile `frage-prio-design-fundwert-v2-1` (cznay1, Bilder `docs/qualitaet/gegenlesen/eingabe/design-fundwert-v2/`, Astra entwirft 3 eigene Stile mit).
  Ergebnis erscheint als `docs/qualitaet/gegenlesen/frage-prio-design-fundwert-v2-1.md` → einarbeiten (bis 3 Runden), Stilregister/Frage nachziehen.
- Frage `koordination/projektseite/fragen/fundwert-entwuerfe-v2.json` (erledigt, vorab freigegeben), Stilregister-Zeile Auktionslicht, Meldungen.
- **Eingebaut (Swift):** `Inventar.swift` Akzent `Inv.stamp` Orange #E5470F (dunkel #FF6A33), Grund #FAFAFB, Nebentext #4B5058, neutrale Tönung,
  `Inv.studio` (#ECEEF1) hinter Fotos/Platzhaltern (`FindThumb`), neue `LosMarke` („Los 0042“, Texte `inv.lot`/`inv.lot.a11y` in 8 Sprachen) in Start-Karte
  und Fragen; `Recipe.swift` onAccent weiß. Prüflauf: siehe unten/VERLAUF.
- CI: Mac-Warteschlange stand (≈30 CI-Läufe wartend, keiner lief); alter Lauf 49382143846 abgebrochen.

### Teil 4, Runde 2 (15.12. 02:10–02:40 Wien)
- Prüflauf 49408791065 **grün** inkl. „App bauen (Fundwert)“ (Auktionslicht, Losmarke, Symbol, Schriften entfernt).
- Astra Runde 1 (`entwuerfe/v3/astra/antwort-runde1.md`): Platz 1 Astras eigener Stil **Wertklammer** (Spanne in offenen Klammern). Übernommen.
  Runde 2 (`gen2.py` → `jpg2/`, Handyfotos): Wertklammer Kobalt (Astra) / Orange (Claude) / Galerie-Kontrolle. Claude-Prüfer: **Orange 4,15** Platz 1.
- Eingebaut: `WertKlammer` (+ `KlammerPaar`, `InvFont.wert`) in Ergebnis/Detail (groß), Start-Karte, Sammlungs-Summe; Akzent #CC3F0B, App-Symbol/AccentColor.
- Astra Runde 2 angefragt: `frage-prio-design-fundwert-v2-2` (cznay1) → Ergebnis `docs/qualitaet/gegenlesen/frage-prio-design-fundwert-v2-2.md`.

### Teil 4, Runde 3 (15.12. 03:10–03:30 Wien)
- Prüflauf 49436633723 grün (Wertklammer). Astra Runde 2 (`entwuerfe/v3/astra/antwort-runde2.md`): **EINIG auf Wertklammer Orange #CC3F0B**, keine weitere Stilrunde.
- Astras verbindliche Regel umgesetzt: `WertKlammer(estimate:)` mit `ViewThatFits` (Klammer → ohne Klammer → zweizeilig „von/bis“), nie abschneiden/verkleinern,
  VoiceOver „Geschätzter Wert: … bis …“ (`inv.value.from/to/a11y`, 8 Sprachen); Losnummern aus Start/Fragen entfernt (`LosMarke` bleibt ungenutzt).
- Stilregister „GEWÄHLT“, Frage v2 und Projektseite (Aufgabe 14.11 erledigt), Meldung an Steuerung.

### Teil 4, Runde 4 (15.12. 04:10 Wien)
- Prüflauf 49444779267 grün (adaptive Wertklammer). Start-Titel: Erststart „Was hast du gefunden?“, mit Stücken „Dein Fundbuch“ (`inv.start.title.book`, 8 Sprachen).
- KI-Rezept `proxy/src/recipes/antique.ts` (answer): keine allgemeinen Preisgrenzen/Käuferbehauptungen, bedingte Ratschläge (Astra Nr. 4). Wirkt nach Proxy-Veröffentlichung.
- Geprüft, nichts zu ändern: Wertgrundlage (`valueBasis`) wird schon unter der Spanne gezeigt; „Bodenfoto ergänzen“ bei geringer Sicherheit vorhanden;
  Standpreis-Urteil sagt schon „falls es kein Nachbau ist“; Sammlung ist eine Liste (kein Raster). Lokale Proxy-Tests: 8 Fehler auch ohne Änderung (Umgebung), CI maßgeblich.

### Teil 4, Runde 5 (15.12. 07:15 Wien)
- Prüflauf 49453099492 grün (a33a168a). **TestFlight gestartet:** Lauf 49477200528 (`testflight.yml`, app=Fundwert, Zweig claude/fundwert-leitbild).
- Geprüft: „Original oder Nachbau?“ ist schon als immer sichtbare `AuthenticityCard` mit Risikostufe im Ergebnis → kein „Offen“-Zusatz nötig.

## Konto 1 (ab 16.12.2026 11:00 Wien, Besitzer)
- Erledigt: Testversion 2 bei TestFlight (Lauf 49803727192); Rückfrage „Passt die Spanne?“ (`PlausibilityRow`, `Find.valueFeedback`); Profil `profile: .card`;
  Leitbild-Abgleich mit 31 Videos (`LEITBILD.md` 5); `BEWERTUNGEN.md`; Store-Texte 8 Sprachen (`STORE_8.md`); Beispieldaten je Sprache
  (`Resources/<sprache>.lproj/Demo*.json`, `FundLanguage.resource`); Store-Bilder 8 Sprachen (`screenshots.txt` Zeilen `9s-…`, Auswahl `[fotos:9s]`).
- Offen: Rückmeldung des Inhabers zur Testversion; Datenschutzangaben in App Store Connect; Hürden 14.9 (Name/Marke) und 14.10 (Wertangaben rechtlich);
  Freigabetest mit verdeckten Fotos (Messlatte); Proxy kennt nl/pl nicht (gemeldet).
- Mac-Engpass: abgebrochene Läufe („not acquired by Runner“) mit `rerun-failed-jobs` wiederholen; große Foto-Läufe nur bei kurzer Warteschlange.

## Nächster Schritt (Bauplan, Swift nur in der CI prüfbar)
1. Neuesten Prüflauf des Zweigs prüfen („App bauen (Fundwert)“ muss laufen; „cancelled“ ohne Rechner = Warteschlange → `rerun-failed-jobs`). Fehler beheben.
2. TestFlight-Lauf 49477200528 prüfen (bei „cancelled“ ohne Rechner: rerun-failed-jobs; bei Fehler Log lesen). Erfolg → Projektseite Aufgabe 24 „Testversion“
   erledigt, Ergebnis mit Build-Nummer eintragen, Meldung an Steuerung. Offen: Zusatzfoto-Hinweis je Objektart (Kern `ScanFlowView`, nur über Texte der ExtraShots).
3. ERLEDIGT 15.12.: App-Symbol `marke/logo/e2-estimaro-auktionslicht.svg` (weißes E auf #E5470F) als `AppIcon.appiconset/icon.png`, AccentColor Orange. Astra kann es noch mitbewerten.
4. ERLEDIGT 15.12.: Schriften Archivo/Plex entfernt (UIAppFonts, Resources/Fonts, Test).
5. Recherche-Mindestumfang (SOLL 19:30) nachholen, Stau-Regel beachten.
6. Danach TestFlight (`testflight.yml`), Projektseite nach jeder Aufgabe.
Regeln: kein Push ohne [skip ci] während „App bauen“ läuft; `scripts/aktive_apps.txt` dieses Zweigs nicht in den Sammelzweig übernehmen; Astra-Läufe nie parallel starten
(Aufträge mit Namen frage-name-/frage-logo-/frage-prio-… laufen zuerst, Auftrag 22:00).

## Weniger Antippen, schon erfasstes Stück (28.12.2026, Zweig claude/funktion-fundwert)
- Am Stand wertet die App das erste Foto gleich aus. Die Wörter unter dem Bild wählen vorher „Ein Foto“ oder „Mit Marke“ (dann nach dem zweiten Foto).
- `Bildvergleich.swift`: Vergleich des neuen Fotos mit eigenen Stücken gleicher Art und passender Spanne, nur auf dem iPhone. Treffer als Zeile
  „Vielleicht schon erfasst“ im Ergebnis. Streng eingestellt; erkennt dieselbe Aufnahme (leicht versetzt, näher, anderes Licht), nicht die andere Seite.
  Die Auswertung ist dann schon verbraucht: Vor der Auswertung hat der Kern keinen Haken dafür. Am Gerät ungeprüft.
