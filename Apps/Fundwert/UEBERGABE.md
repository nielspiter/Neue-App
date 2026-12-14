# Übergabe Fundwert (Antiquitäten) · Stand 14.12.2026

Auftrag: `koordination/start/fundwert.md` und Leitbild-Verfahren (`docs/LEITBILD_VERFAHREN.md`, beide auf `claude/project-thread-cznay1`).
Projekt-id: `fundwert` (https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-fundwert). Zweig `claude/fundwert-leitbild` (von `claude/project-thread-hebc7k`),
Commits `[skip ci]`. Entscheidungen: `koordination/entscheidungen/fundwert.md` (cznay1). Projektseite nur über `koordination/projektseite/projekte/fundwert.json`.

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

## Nächster Schritt (Bauplan, Swift nur in der CI prüfbar)
0. (Teil 3) HINWEIS Teil 2, 16:15 UTC: Job „App bauen (Fundwert)“ in Lauf 49322723320 wurde in der Warteschlange ABGEBROCHEN (cancelled, nicht von uns) → neuen Lauf mit Push ohne [skip ci] starten. Lauf 49322723320 („App bauen (Fundwert)“, Job 151771218666) prüfen: Fehler beheben (Logs: gh api repos/nielspiter/neue-app/actions/jobs/<id>/logs).
   Die Commits „Fragen“ und „Drei Märkte“ sind gepusht, aber mit [skip ci] dahinter → nach dem Lauf einen Push OHNE [skip ci] machen, damit sie gebaut werden.
   Ein Push mit [skip ci] bricht keinen laufenden Bau ab (es entsteht kein neuer Lauf); ein Push ohne [skip ci] schon.
0b. Neue Aufträge 19:15–19:50 (auftraege.md, SOLL.md cznay1): (a) Marke und Gestaltung: Abschnitt „Marke und Gestaltung“ in SOLL.md; Name „Fundwert“
   ist deutsch → internationalen Namen suchen (je ≥ 8 Namen + ≥ 3 Symbole von Claude und Astra, Prüfung Marken/App Store/Domains/8 Sprachen,
   blinde Bewertung, bis 3 Runden, Ergebnis ohne Rückfrage übernehmen; Ablage Apps/Fundwert/marke/; Astra-Rahmen gesamt 80 $).
   (b) Recherche-Mindestumfang (≥ 15 Videos, App Store DE/US, ≥ 40 Bewertungen, Hilfeartikel, Funktionsliste) prüfen und nachholen.
   (c) Hürden als To-do in koordination/HUERDEN.md, nie anhalten.
Punkte 1 und 3 unten gelten weiter, Punkt 2 ist erledigt.
1. Astra-Ergebnis lesen (`git show FETCH_HEAD:docs/qualitaet/gegenlesen/frage-design-fundwert-1.md`), Abweichungen in `entwuerfe/abstimmung.md` mit
   Stellungnahme; bei Abweichung Runde 2 (Zeile `frage-design-fundwert-2: <stellungnahme.md> <bilder>`), höchstens 3 Runden; Kosten in docs/qualitaet/kosten.md prüfen.
2. Bau Aufgabe 14.5 (Grundstil):
   - `project.yml`: `UIAppFonts: [Archivo-Variable.ttf, IBMPlexMono-Regular.ttf, IBMPlexMono-SemiBold.ttf]`; `CFBundleLocalizations` um fr, es, it, pt, nl, pl ergänzen.
   - Neue Datei `Sources/Views/Inventar.swift`: `enum Inv` (Farben hell/dunkel: Papier #E8ECEE/#12161B, Karte #F7F9FA/#1A1F26, Tinte #14171C/#E6EAEE,
     Linie #A9B3BC/#3A434E, Stempel #D0312D/#FF6B66, Tintenblau #1F3A93/#8FA6F0), `InvFont.head/text` = `Font.custom("Archivo", size:, relativeTo:)`,
     `InvFont.mono` = „IBMPlexMono-Regular“/„IBMPlexMono-SemiBold“ (PostScript-Namen geprüft mit fc-scan), `Stempel`-View, `WertLineal(estimate:asking:)`
     (Band auf Skala mit Teilstrichen, Standpreis-Dreieck; Vorbild `lineal()` in `entwuerfe/v2/gen.py`), `Inventar.nummer(find, in: finds)` (Rang nach createdAt, 4-stellig).
   - `Recipe.swift` Theme: accent Stempelrot (dynamisch), accentSecondary Tintenblau, fontDesign .default, cornerRadius 2, surface .outlined, buttonShape .block,
     backdrop .plain; `AppRecipe.brass` → Tintenblau, `oxblood` → Stempelrot (Namen behalten, viele Stellen nutzen sie).
   - `DiscoverView`: oben breiter Balken „Neues Stück aufnehmen“ (Tinte gefüllt, Gratis-Rest rechts), darunter „Zuletzt eingeordnet“ als Karteikarte des neuesten
     Funds (Nummer, Titel, Zeit/Herkunft, Spanne + Stempel + WertLineal), Werkzeug als Registerliste A–D statt `ModeTile`-Raster (2×2 ist verboten), dann Bestand-Zeile,
     nächste Prüfung, Leitfäden, Zuletzt.
   - `ValueRange`: Mono SemiBold in Stempelrot; `FindResultView` unter der Spanne `WertLineal` (Standpreis bei Flohmarkt-Funden); `CatalogHeading` als Mono-Feldname mit Linie.
   - Neue Texte in allen 8 `Localizable.strings` (gleiche Schlüssel, `python3 scripts/check_strings.py`).
3. Push ohne [skip ci] (Prüflauf), CI prüfen, Fehler beheben. Danach Aufgabe 14.6 (übrige Bildschirme), dann TestFlight (testflight.yml).
4. Nach jeder Aufgabe `koordination/projektseite/projekte/fundwert.json` (cznay1) nachziehen.
