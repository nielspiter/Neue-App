# Übergabe: Wohnidee (Projekt „einrichten“)

Stand 15.12.2026 ca. 02:30 Wien · Chat „1 App-Programmierung › Einrichten mit KI“ (Konto 2, übernommen von Konto 1; Wecker stündlich bis Mi 16.12. 9:00) · Zweig `claude/einrichten-leitbild` (von `claude/project-thread-hebc7k`).

## Stand 25.12.2026 (gilt vor allem Älteren)
Zweite Gestaltungsrunde, noch nicht gebaut: Schritte als Nummern im eigenen Foto (`Sources/Etappen.swift`, `Sources/Views/RaumFoto.swift`),
Budgetstrecke, Seite „Geschafft“, eigene Bezahlseite (`Sources/Views/EtapioPaywall.swift`, über den Kern-Haken `paywallPage`), Anrede „Sie“ auch in Kern-Texten (`Sources/CoreWording.swift`).
Leiste ist jetzt `.classic`, Bezahlseite eine eigene Seite: in `docs/VARIANTEN.md` nachtragen. Der Proxy muss neu veröffentlicht werden (Rezept `interior`, Version 2),
sonst liefert die KI keine Stellen; die App läuft auch ohne, der Nutzer setzt die Marken dann selbst.

## Stand 24.12.2026
Großer Ausbau, noch nicht gebaut: zuerst bauen, Tests laufen lassen, Fotos nach `screenshots.txt` machen. Funktionen in `APP.md`.
Texte nur über `qa/strings_gen.py`, Beispiel-Vorschlag über `qa/demo_gen.py`, Store über `qa/store_gen.py`, Bilder über `marke/szenen`.
Beim Inhaber: App-Eintrag bei Apple, Kontaktangaben in Datenschutz und Hilfe, Entscheidung über Bild-KI (Kosten).

## Wo was liegt
- Leitbild: `Apps/Wohnidee/LEITBILD.md` (Home AI statt AI Decor als Führer, Begründung Abschnitt 1)
- Soll: `Apps/Wohnidee/SOLL.md`, Steckbrief `Apps/Wohnidee/APP.md`, Video-Auftrag `Apps/Wohnidee/VIDEOS_AUFTRAG.md` (auch in `docs/leitbild/videos/auftraege.md` auf cznay1)
- Entscheidungen: `koordination/entscheidungen/einrichten.md` (cznay1); Projektseite: `koordination/projektseite/projekte/einrichten.json` (cznay1)

## Aufgaben (Stand)
| Nr. | Aufgabe | Stand |
|---|---|---|
| 1–4 | Branchenführer, App-Store-Seite, Hilfe, Bewertungen | erledigt 14.12. (nur Suchauszüge, Seiten gesperrt) |
| 5 | 7 Videos an den Video-Chat | erledigt 14.12. |
| 6 | Video-Auswertungen lesen | wartet |
| 7–8 | Funktionsliste, LEITBILD.md | erledigt 14.12. |
| 9–10 | Soll, Aufbau-Variante | erledigt 14.12. |
| 11–13 | Entwurfsseite Platz 1–4 | erledigt 14.12., https://claude.ai/artifact/C21NMDe3RLAZa12C8oCNRa (Quelle `entwuerfe/`) |
| 14 | Wahl des Inhabers | Frage `einrichten-entwurf`; Bau mit Platz 1 |
| 15–20, 22 | Bau Fassung 1: Ordner, Leiste, Start, Kernablauf (Stil+Budget → Kamera → Vorschlag), Räume, Fahrplan, Profil mit Sprachauswahl, 8 Sprachen; Proxy-Rezept `interior` + Tests | erledigt 14.12. (noch nicht kompiliert) |
| 21 | Gegenlesen der Übersetzungen (zweites Modell) | erledigt 14.12. (71 Korrekturen) |
| 13.1 | Marktführer-Marke + Empfehlung (Auftrag 14:40) | erledigt 14.12.; Bau mit Empfehlung |
| 30 | Fassung 4 nach Nachträgen 16:30–18:15: 5 eigene Grundstile, je Bildschirm 5 Varianten (`entwuerfe/v4/`), Grundstil „Grundriss“ | erledigt 14.12. (Konto 2) |
| 31 | Bewertung A–F mit blindem Zweitbewerter, Kopie-Probe, KI-Look (`entwuerfe/bewertung.md`) | erledigt 14.12.: einig 7/7, „klar andere App“, „eher Agentur“ |
| 32 | Astra-Abstimmung (bis 3 Runden, `entwuerfe/abstimmung.md`) | Runde 1 ausgewertet (einig 5/7), Runde 2 eingereicht; App-Fahrplan entspricht schon „M“, Start noch an M angleichen (IdeasView) |
| 34 | Start und Fahrplan auf Zusammenführung M umgebaut (Erststart mit Beispielplan, Erledigtes einklappbar, „geschätzt“ statt „ausgegeben“); neues Feld SavedRoom.editedAt – im Prüflauf Laden alter Räume prüfen | erledigt 14.12., nicht kompiliert |
| 33 | Umbau aller Bildschirme auf Grundriss (Funktionen bleiben; `Sources/Views/Grundriss.swift` hält alle Stilwerte) | erledigt 14.12., nicht kompiliert. Offen: Nummern im Foto und Wochenplan brauchen Positions-/Zeitangaben der KI (Proxy-Rezept); Schriften als Systemschrift (Schriftdateien fehlen); VARIANTEN.md-Zeile (Leiste jetzt classic) durch Steuerung |
| 23 | Prüflauf | wartet: CI baut nur Apps aus `scripts/aktive_apps.txt` (Steuerung gefragt) |

## Meilensteine (Schätzung)
Entwurfsseite 15.12. · Bau erster Stand 19.12. · Prüflauf + Testversion 22.12. · Rückmeldung 29.12. · Store-Texte 8 Sprachen 8.1.2027 · Freigabe 13.1. · Einreichen 15.1. · Veröffentlichung ca. 22.1.2027.

## Offen / für den Nachfolger
- Vor dem Prüflauf: Wohnidee in `scripts/aktive_apps.txt` (nur Steuerung), App-Eintrag in App Store Connect, Proxy mit Rezept `interior` veröffentlichen.
- ✅ 15.12.: Niederländisch angeglichen (Store-Texte jetzt „u“ wie die App).
- Texte: `qa/strings_gen.py` ist die Quelle aller 8 Sprachen (danach `python3 qa/strings_gen.py`).
- Quelltext-Wächter meldet 2 Treffer, die nur Wandklar-Tests (DataSheetTests) betreffen; Wohnidee hat diese Tests nicht.
- Bild der Umgestaltung (Fassung 2) braucht Bild-Ausgang im Proxy (zentrale Aufgabe) + Ja des Inhabers zu laufenden Kosten (Frage `einrichten-bildki`).

## Nächste Schritte (Konto 2)
000. Nachprüfung 15 Videos erledigt (`entwuerfe/abstimmung.md`): neu bauen „Stil aus Inspirationsfoto“ (zweites Foto, Proxy-Rezept interior) und „Farbkarte mit Farbcodes teilen“; Bewertungsbitte-Zeitpunkt prüfen.
00. Name: Annahme „Etapio“ (`marke/namen.md`), Astra-Bestätigung `frage-name-wohnidee-2` eingereiht; danach Logo (je ≥ 3 Symbole Claude + Astra) und App-Anzeigename umstellen. Danach blind gemeinsam bewerten, Markenidee, Logo (je ≥ 3 Symbole Claude + Astra), Grundstil gegen Namen prüfen.
0. Astra-Entwürfe (SOLL.md 18:35): Antwort `docs/qualitaet/gegenlesen/frage-design-wohnidee-entwurf-1.md` (cznay1) → HTML in `entwuerfe/astra/` ablegen, rendern, alle Entwürfe blind von Claude-Unter-Agent und Astra bewerten lassen. Warteschlange staut (Meldung SPERRE an Steuerung 14.12.).
1. Astra-Antwort `docs/qualitaet/gegenlesen/frage-design-wohnidee-1.md` (cznay1) lesen; bei Abweichung Erwiderung (Runde 2, Name `frage-design-wohnidee-2`), höchstens 3 Runden; Ergebnis in `entwuerfe/abstimmung.md`.
2. Umbau auf Grundriss fertig prüfen und pushen (ohne Compiler: sorgfältig gegen Kern-Schnittstellen lesen).
3. Prüflauf, sobald Wohnidee in `scripts/aktive_apps.txt` steht (nur Steuerung).

## Übergabe an Teil 2 (15.12.2026 ca. 02:30 Wien)
Erledigt in Teil 1 (Konto 2): Fassung 4 der Entwürfe (Grundstil Grundriss), 2 Astra-Runden + Claude-Zweitbewerter → einig; App komplett auf Grundriss umgebaut (Start/Fahrplan = Variante M); Nachprüfung gegen 15 Videos; Name **Etapio** mit Astra einig (`marke/namen.md`).
Nächste Schritte in dieser Reihenfolge:
1. ✅ erledigt 15.12. (Teil 2): Anzeigename „Etapio“: `project.yml` (Anzeigename/INFOPLIST), Store-Texte `STORE.md`/`qa/store_gen.py`, Untertitel DE/EN aus `marke/namen.md` (übrige 6 Sprachen übersetzen), Datenschutz-/Hilfe-Seite `docs/wohnidee/`; Ordner und Bundle-ID nicht umbenennen.
2. ✅ 15.12.: Logo E „Stufenregal“ (Astra-Entwurf, Claude + Astra einig) als App-Symbol gesetzt (hell + dunkel), Astra-Runde 2 zur Bestätigung eingereiht (marke/logo.md): Markenidee + Logo (SOLL.md 19:40/19:50): Claude ≥ 3 SVG-Symbole im Grundriss-Stil (Ultramarin #2B3BE8, Tusche #14161A, Pauspapier #ECEEEF; Idee „nummerierte Etappenmarke / Maßkette“), Astra-Auftrag `frage-logo-wohnidee-1` (eigene ≥ 3 Symbole), blinde gemeinsame Bewertung, bis 3 Runden, dann App-Symbol setzen (`Resources/Assets.xcassets/AppIcon`). Ablage `marke/`.
3. ✅ alle-2/-3 ausgewertet und eingebaut 15.12. (abstimmung.md; alle-1/-4 fehlen noch): Gemeinsame Astra-Wahl aller Entwürfe `frage-design-wohnidee-alle-1…4` (von Konto 1 eingereiht; alle-2/-3 liegen vor) lesen; nur übernehmen, was die Wahl aus Runde 2 schlägt.
4. ⏳ teilweise 15.12.: Farbkarte mit Farbcodes teilen/kopieren ✅, Bewertungsbitte erst nach erledigten Schritten ✅ (Schritt abhaken = gelungener Moment), Stil aus Inspirationsfoto ✅ (Stil-Auswahl „Stil aus einem Foto“, zweites Foto, Proxy `style_source=photo` + Test; Datenblatt, Datenschutz, Profil ergänzt). Neue Funktionen aus der Video-Nachprüfung: Stil aus Inspirationsfoto (Proxy-Rezept `interior` + zweites Foto), Farbkarte mit Farbcodes teilen, Zeitpunkt der Bewertungsbitte prüfen.
5. ✅ Prüflauf 49437807275 GRÜN (Bau + Tests Wohnidee, @98ed5203). Eigene scripts/aktive_apps.txt nur auf diesem Zweig (BAUHANDBUCH-Regel, wie Fundwert/Pulsbuch; beim Einmischen NICHT übernehmen), erster Prüflauf gestartet. Früher: wartet darauf, dass die Steuerung Wohnidee in `scripts/aktive_apps.txt` aufnimmt; dann CI prüfen (neues Feld `SavedRoom.editedAt`, Unsicherheiten aus den Umbau-Berichten in VERLAUF.md).
Hinweise: Eine Konto-1-Sitzung hat parallel an diesem Zweig gearbeitet (Frage an Steuerung gestellt) – vor jedem Schritt `git log` prüfen, nichts doppelt. Astra-Aufträge nur mit `[skip ci]` eintragen, wenn gerade ein Lauf läuft; erledigte Zeilen in anfrage.txt auskommentieren.

## Stand Teil 2 (15.12.2026 ca. 03:30 Wien)
Erledigt: Anzeigename Etapio; Logo Runde 1 (Claude, Astra eingereiht); gemeinsame Wahl alle-2/-3 eingebaut; Stil aus Foto, Farbkarte teilen, Bewertungsbitte; erster Prüflauf grün.
Nächste Schritte: (1) ✅ Logo gesetzt; Astra `frage-logo-wohnidee-2` nur noch auf abweichenden Feinschliff prüfen; (2) ✅ alle-1/-4 ausgewertet, Stil & Budget auf E umgebaut (Bau-Lauf 2 grün, 49445450154); ✅ Profil auf V2 (D) umgebaut, Bau-Lauf 3 grün (49453375516) – Bild `entwuerfe/v4/bilder/grundriss-Profil-V2.jpg`, Astra-Verbesserung in `frage-design-wohnidee-alle-4.md` (cznay1); (3) TestFlight vorbereiten (Aufgabe 22.3 App-Eintrag wartet auf Steuerung/Inhaber); (4) Store-Bildschirmfotos. Höchstens 3 Bau-Läufe am Tag; reine Text-Stände mit [skip ci].

## Übergabe an Teil 3 (15.12.2026 ca. 08:40 Wien)
Erledigt in Teil 2: Anzeigename Etapio (App, 8 Sprachen, Store, Hilfe); App-Symbol „Stufenregal“ (Claude + Astra einig, hell + dunkel, `marke/logo.md`);
ALLE Bildschirme nach gemeinsamer Wahl Claude + Astra gebaut (`entwuerfe/abstimmung.md`: Start M, Stil & Budget E, Ergebnis P1 + Budget-Vergleich, Menüleiste P1,
Meine Räume E, Fahrplan M + „Als erledigt abhaken“, Profil V2); neue Funktionen Stil aus Foto (Proxy `style_source=photo`), Farbkarte teilen/kopieren,
Bewertungsbitte nach erledigten Schritten; 3 Bau-Läufe grün (49437807275, 49445450154, 49453375516); Bildschirmfotos `docs/screenshots/Wohnidee-*` (Läufe 49477685122, 49479822140).
Eigene `scripts/aktive_apps.txt` (nur Wohnidee) gilt NUR auf diesem Zweig – beim Einmischen nicht übernehmen.
Nächste Schritte:
1. Astra `frage-logo-wohnidee-2` (cznay1 docs/qualitaet/gegenlesen/) lesen, sobald da: nur abweichenden Feinschliff übernehmen (SVG `marke/logo/etapio-E-*.svg`, PNG neu mit Playwright wie in VERLAUF, `Resources/Assets.xcassets/AppIcon.appiconset/icon*.png`), Zeile in anfrage.txt auskommentieren.
2. Store-Foto „Ergebnis“: Etikett „Beispiel-Vorschlag (Demo)“ und blauer Platzhalter statt Raumfoto – für Store-Fotos ein echtes Beispiel-Raumbild (eigene Grafik, keine fremden Bilder) zeigen; prüfen, ob der Kern ein Beispielfoto je App erlaubt (nicht am Kern ändern; sonst als Wunsch an Steuerung). Profil: „3 von 3 übrig“ steht doppelt (Kopfzeile + Kästchen) – Kästchen-Beschriftung im Gratis-Block weglassen.
3. TestFlight: wartet auf App-Eintrag bei Apple (BITTE an Steuerung c187a6ac auf cznay1). Danach `testflight.yml` für Wohnidee.
4. Store-Texte gegenlesen lassen (zweites Modell / `qa/frei_llm.py`), Proxy-Rezept beim nächsten Proxy-Veröffentlichen mitnehmen (Steuerung).
Grenzen: höchstens 3 Bau-Läufe am Tag; reine Text-Stände [skip ci]; Kern nie ändern; Apple-Einreichung nur mit Ja des Inhabers.

## Stand Teil 3 (15.12.2026 ca. 08:00 Wien)
- ✅ Nr. 2: Profil-Doppelangabe entfernt; Store-Foto „Ergebnis“ mit eigenem gezeichnetem Beispiel-Wohnzimmer (Asset `DemoRoom`, Quelle `marke/beispielbild/demo-room.svg`), Demo-Etikett nur im Bildschirmfoto-Lauf ausgeblendet. **Noch nicht kompiliert** → am 16.12. erster Bau-Lauf, danach Bildschirmfoto-Lauf (Foto 4 + 7 neu).
- ✅ Nr. 4: Store-Texte 8 Sprachen gegengelesen (Claude-Unter-Agent; freie Modelle hier gesperrt: Netz verbietet groq/mistral/cerebras/nvidia): ~30 Korrekturen, neuer Absatz „Stil aus einem Foto“ + Farbkarte, Datenschutz-Satz nennt Vorbild-Bild; NL auf „u“.
- Offen: Nr. 1 Astra `frage-logo-wohnidee-2` (noch nicht da); Nr. 3 TestFlight (App-Eintrag bei Apple, Steuerung).
