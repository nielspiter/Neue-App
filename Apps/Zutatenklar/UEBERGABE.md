# Zutatenklar: Übergabe

> Stand 25.12.2026: Meisterentwurf umgesetzt (APP.md, LEITBILD.md Nachtrag). `AppMark`, `SurfaceStyle` und `ZKLabel` gibt es nicht mehr; neu sind `IntroView`, `ListintaPaywall`, `DemoIngredients.json` und `NoFalseClearanceTests`.
> Runde „auf 8“ (25.12.2026, noch nicht kompiliert): eigene Fragenseiten `QuestionsView` (Stand 0 des Kerns), gemeinsamer Seitenkopf `zkPageHead`, Einkaufsliste mit angestrichenen Zutaten, Hinweise im Ergebnis in einem Feld.

Stand 14.12.2026 (Nachfolger-Chat) · Konto 1, Chat „1 App-Programmierung › Zutatenklar“ · Zweig `claude/zutatenklar-leitbild` (von `claude/project-thread-hebc7k`,
Arbeit von Konto 2 aus `claude/zugang2-zutatenklar-nah` eingemischt: neue Oberfläche hinter Schalter, Einstellungs-Zeile, 168 Tests).
Projektseite: https://claude.ai/artifact/PY2xeB2Wor974HWYvf41ii#p-zutatenklar · Entscheidungen: `koordination/entscheidungen/zutatenklar.md` (cznay1).

## Wo es steht (14.12.2026, ca. 14:30 Wien)
- Bau Platz 1 im Code (SOLL.md Abschnitt 15): Start mit großer Kamera-Fläche, Leiste Prüfen · Verlauf · [Kamera] · Lexikon · Profil
  (neue Oberfläche ab Werk an), Ergebnis mit großem Urteil und zwei Gruppen, acht Sprachen (DE, EN, FR, ES, IT, PT, NL, PL),
  Sprachauswahl Profil → Sprache (`AppLanguageChoice` in `Sources/L10n.swift`), Test `LanguageChoiceTests`.
- Entwurfsseite Platz 1–4 veröffentlicht: https://claude.ai/artifact/Td6WuSyd21owJrV8UgoKR5 (Quelle `entwuerfe/`, Satz B von einem zweiten Modell).
- Leitbild fertig: `LEITBILD.md` (Yuka für Aufbau und Bedienung, TagHalal nur fachlich für Halal; Funktionsliste F1–F15).
- Videos beauftragt: `docs/leitbild/videos/auftraege.md` (cznay1), Block „Zutatenklar“ (4 Links). Auswertung kommt nach `docs/leitbild/videos/Zutatenklar/`.
- Offene Frage an Niels: `fragen/zutatenklar-leitbild` (Empfehlung gilt bis zur Antwort).

## Stand 14.12.2026 ca. 16:00 Wien
- Prüflauf grün (Lauf 49297224991: App gebaut, 175 Tests bestanden). `scripts/aktive_apps.txt` auf diesem Zweig = Zutatenklar (nicht in den Sammelzweig übernehmen).
- Entwurfs-Frage nach SOLL.md 15:40: `koordination/projektseite/fragen/zutatenklar-entwuerfe.json` (cznay1), erzeugt mit `entwuerfe/gen_frage.py`,
  Vorschau `entwuerfe/auswahl.html` (Stil umschaltbar). Empfehlung: Stil „Klar und kühl“, Varianten = bisheriger Platz 1.
- Stil „Klar und kühl“ als Theme umgesetzt (Recipe.swift `ink`/`signal`, serifenlos, AccentColor), noch ohne Prüflauf. App-Symbol noch alte Farben.

## Stand 14.12.2026 ca. 16:50 Wien (Konto 2 hat übernommen)
- Konto 2 übernimmt bis Mi 16.12. 9:00 Wien (Startauftrag `koordination/start-konto2/zutatenklar.md`, cznay1). Stündlicher Wecker
  „Wecker › Zutatenklar (stündlich)“ trig_01MSxVkqATyA4c3V3W5A7QZZ weckt „Zutatenklar (Teil 2)“ (session_017o49zBCvDi9w6N2AUzRd5T).
  Der alte Wecker trig_012dVNb8kEE7UeqKSU8DqSkn (weckt Teil 1, session_017o49zCF2zW1MK8LoGxYyBr) ließ sich nicht löschen; Teil 1 arbeitet bei
  diesem Wecken nicht mehr, sondern verweist auf Teil 2. Der Inhaber oder die Steuerung kann ihn löschen.
- Entwürfe Fassung 2 nach SOLL.md 16:30–18:15: `entwuerfe/gen_frage2.py` → `auswahl2.html`, Bilder `entwuerfe/bilder2/`, Frage
  `koordination/projektseite/fragen/zutatenklar-entwuerfe.json` (cznay1). 5 eigene Stile (Zutatenverzeichnis = Empfehlung, Kassenbon, Kreidetafel,
  Prüfstempel, Gewürzregal), im Stilregister eingetragen. Fassung 1 (`gen_frage.py`) bleibt erhalten.
- Platz 1 (Mittel Claude + blinder Unter-Agent, `entwuerfe/bewertung.md`): Start „Etikett-Rahmen“, Ergebnis „Angestrichene Zutatenliste“,
  Verlauf „Antworten zuerst mit Zählleiste“, Profil „Prüfauftrag als Formular“. Gegenproben: „klar andere App“, „Agentur“.
- Astra Runde 1 eingereicht (`frage-design-zutatenklar-1`, Antwort kommt nach `docs/qualitaet/gegenlesen/frage-design-zutatenklar-1.md` auf cznay1;
  Buchstaben-Zuordnung `entwuerfe/astra-zuordnung.json`; Verlauf-Bild dort ist noch die Fassung vor der Zählleiste). Protokoll `entwuerfe/abstimmung.md`.
- Code: `Sources/Design/ZKStyle.swift` (Farben, Linien 8/3/1, Schriften Archivo Narrow + Libre Franklin, Anmeldung zur Laufzeit, `ZKRule`, `ZKLabel`),
  Schriften in `Resources/Fonts/` (OFL), Theme in `Recipe.swift` auf Stil umgestellt (schwarz, 0 px, Linien statt Schatten, Block-Knöpfe, einfarbig),
  AccentColor schwarz/hell, Test `Tests/ZKStyleTests.swift`. NOCH NICHT KOMPILIERT (heute 3 Prüfläufe erreicht).

## Stand 14.12.2026 ca. 17:00 Wien (Konto 2, Teil 2)
- Bildschirme auf Platz 1 umgebaut (Ablauf unverändert, nur Aussehen/Anordnung, Werte aus `ZKStyle`), NOCH NICHT KOMPILIERT:
  - `HomeView.swift`: Titel „Was steht drin?“, Etikett-Rahmen „Zutaten:“ (schwere Oberlinie) als Kamera-Knopf, Prüfstreifen „Geprüft für“,
    offene Herstellerfragen, „Zuletzt geprüft“ als Textzeilen (`CheckLine`, `VerdictWord`), E-Nummer-Suche unten. Navigationsleiste ausgeblendet.
  - `ResultViews.swift`: großes Urteilswort, je Ernährungsweise ein Wort, angestrichene Liste (`markedText`: Text-Verkettung, Textmarker als
    AttributedString-Hintergrund, Fußnoten hochgestellt, Tippen auf Zutat = „Ich weiß mehr“ über Link-Schema `zutatenklar-zutat://<index>`),
    Fußnoten (`FootnoteRow`), Kasten „Nächster Schritt“, unten „Hersteller fragen“ (Rahmen) / „Nächstes Produkt prüfen“ (schwarz).
    `VerdictHero`, `DietVerdictCard`, `IngredientCard` entfernt.
  - `ShelfView.swift`: Kasten „Warten auf Antwort“, Zählleiste je Urteil als Filter, Tabelle mit Datumsspalte (`ShelfRow` neu), Wischen bleibt.
  - `ProfileScreen.swift`: Ankreuzfelder / Zweiwahl (`ZKChoiceRow`), Hintergrund Papier.
  - Neu `Sources/Design/ZKButtons.swift` (`ZKBlockButtonStyle`, `ZKLinkButtonStyle`). Neue Texte in 8 Sprachen, `check_strings.py` grün.
- Mögliche Baufehler beim ersten Prüflauf: `word.backgroundColor = marker` (AttributedString, SwiftUI-Bereich; bei Mehrdeutigkeit
  `AttributeContainer().backgroundColor` oder `word[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self]` nehmen).

## Stand 14.12.2026 ca. 17:30 Wien
- Astra Runde 1 da: EINIGUNG auf allen vier Bildschirmen (gleich wie unser Platz 1), Graustufen „klar andere App“. Verbesserungen eingebaut,
  Stellungnahme in `entwuerfe/abstimmung.md`. Offene Folgeaufgabe daraus: Strenge als „Bei unbekannter Herkunft“ (Regeln + Tests).

## Stand 14.12.2026 ca. 21:30 Wien (Konto 2 Teil 2 → Teil 3)
- Teil 2 war ca. 17:30–21:15 Wien angehalten (Neustart der Arbeitsumgebung); Konto 1 hat in der Zeit den Astra-Entwurfsauftrag eingereicht
  und die Video-Auswertung (33 Videos) in LEITBILD.md 4a eingearbeitet. Astras eigene Entwürfe sind noch nicht da (Lauf „Konzept-Gegenlesen“ 20:10 UTC).
- Neue Aufträge (koordination/auftraege.md): 19:30 Recherche-Mindestumfang; 19:40/19:50 Name + Logo + Marke mit Astra (Abschnitt
  „Marke und Gestaltung“ in SOLL.md, internationaler Name, Reihenfolge Name → Markenidee → Logo → Stile → Bildschirme); 20:20 Astra wieder da
  (Läufe nur einzeln per workflow dispatch, wenn kein „Konzept-Gegenlesen“ läuft); 23:40 Dauerregel Recherche (75 Videos) und Nachbesserung
  gegen den Bildschirm-Katalog.
- Nachfolger: Chat „1 App-Programmierung › Zutatenklar (Teil 3)“ (session_017o49zAitykwtCK5pjxAuE4), Wecker
  „Wecker › Zutatenklar (Teil 3) (stündlich)“ (trig_011QkQm1k8sNiBSUc16bBjSF, Minute 20). Die zwei alten Wecker von Teil 2
  (trig_01FJNZujFQ7g5hsERqojBdVK, trig_01MSxVkqATyA4c3V3W5A7QZZ) ließen sich nicht löschen (Freigabe nötig); sie wecken nur Teil 2,
  der nicht mehr an der App arbeitet. Teil 3 arbeitet allein.

## Stand 14.12.2026 ca. 21:50 Wien (Konto 2, Teil 3, session_017o49zAitykwtCK5pjxAuE4)
- Name/Logo begonnen (SOLL.md 19:40/19:50, eigener Abschnitt 17 in SOLL.md): `marke/namen-claude.md` (10 Namen, Platz 1 Komposa, 2 Sigla, 3 Margo;
  Etiqo/Labelens/Ingredo/Glosa/Stria belegt), `marke/logo-claude-A/B/C.svg` (Empfehlung C „Fußnote“), `marke/LIESMICH.md`.
  Astra-Auftrag `frage-name-zutatenklar-1` (cznay1, anfrage.txt + eingabe/name-zutatenklar-auftrag.md) eingereicht. Nicht selbst starten, solange ein
  „Konzept-Gegenlesen“-Lauf läuft. Antwort: `docs/qualitaet/gegenlesen/frage-name-zutatenklar-1.md` → blinde Bewertung `marke/bewertung-name.md`.
- Videos: 34 ausgewertet (docs/leitbild/videos/Zutatenklar/), Bildschirm-Katalog BILDSCHIRME.md fehlt (Video-Chat). Projektseite: Aufgaben 30–33 neu.
- App-Store-Suche (itunes.apple.com) und Domain-Abfrage sind in dieser Umgebung gesperrt → Websuche nehmen; Marken-/Domainprüfung als Hürde vor Veröffentlichung.

## Stand 14.12.2026 ca. 22:30 Wien (Teil 3)
- Code vorab gelesen (Unter-Agent): 2 sichere Baufehler in ResultViews behoben, sonst keine gefunden; check_strings grün. Prüflauf ab 00:00 UTC.
- Internet-Recherche: `docs/recherche-internet.md` (65 Bewertungen, nur 9 mit sichtbaren Sternen; 26 Hilfeartikel; 10 Tests). Sterne nachholen, wenn itunes.apple.com/apps.apple.com/trustpilot.com erreichbar.

## Stand 14.12.2026 ca. 23:55 Wien (Teil 3) – PROJEKTSTANDARD DESIGN 23:25 umgesetzt
- „Zutatenverzeichnis“ fällt nach koordination/DESIGN_STANDARD.md durch (dicke Linien, schmale Großbuchstaben). Neu zentral in `Sources/Design/ZKStyle.swift`:
  Grundstil „Leicht“ – Grund #F6F7F9, Karten weiß Radius 20 mit feiner Linie (`.zkCard()`), SF Pro (eigene Schriften entfernt), schwarze Pillen-Knöpfe,
  Akzent Mandarine #F2610D (Stilregister), Tönung #FFE2CC hinter angestrichenen Zutaten. Start, Ergebnis, Verlauf, Profil darauf umgestellt (ohne Großbuchstaben,
  ohne Unterstreichungen, Ankreuzfelder rund in Mandarine). Test `ZKStyleTests` angepasst. NOCH NICHT KOMPILIERT.
- Offen dazu: Entwurfs-Frage `fragen/zutatenklar-entwuerfe-v2.json` mit Bildern, Blindtest (Claude-Unter-Agent + Astra, Standard Nr. 4), App-Symbol in Mandarine,
  Lexikon/Blätter/ShareCard (nutzen noch `theme`, wirken aber durch das Theme schon heller).
- Name: Astra Runde 1 da (Platz 1 Listinta, dann Scanota, Alimodo). Anonymisierte Liste aller 13 Namen `marke/namen-blind.md`; Astra Runde 2 (blinde Bewertung)
  `frage-name-zutatenklar-2` eingereicht; Claude-Blindbewertung läuft → `marke/bewertung-name-claude-blind.md`. Danach Summen zusammenführen, Platz 1 übernehmen.
  Margo gestrichen (zu nah an unserer App „Margino“).

## Stand 15.12.2026 ca. 2:50 Wien (Teil 3) – NAME LISTINTA, PRÜFLAUF GRÜN
- Name: Einigung Claude + Astra auf **Listinta** (Astra Runde 2 blind 26/30, Claude blind 25/30). Sichtbarer Name überall umgestellt (Texte 8 Sprachen,
  CFBundleDisplayName, Kamera-Hinweis, Erinnerung, Test). Interne Namen/Bundle-ID bleiben `Zutatenklar`/`com.nielspiter.zutatenklar`.
- Prüflauf 49437434698 GRÜN: gebaut, 177 Tests bestanden (Grundstil „Leicht“ + Listinta). Heute 1 von 3 Prüfläufen verbraucht.
- TestFlight ERFOLGREICH hochgeladen (Lauf 49438537401, 15.12. 2:39 Wien, „Upload succeeded“). Hinweis Apple: ab April 2027 iOS-27-SDK nötig (Hürde, später).
- Symbol: 6 anonyme Entwürfe S1–S6; Claude blind Platz 1 S1 = Astra „L mit Fußnoten-Stern“ (`marke/logo-astra-r2-5.svg`); Astra-Bewertung `frage-logo-zutatenklar-1`
  läuft. Danach AppIcon (Assets.xcassets/AppIcon.appiconset, 1024 px PNG aus SVG) ersetzen.
- Danach: Entwurfs-Frage v2 mit Bildschirmfotos (DESIGN_STANDARD Nr. 5), Blindtest „leicht/menschlich/ähnlich?“ (Nr. 4), Strenge „Bei unbekannter Herkunft“.

- (3:25 Wien) Symbol übernommen: S1 „L mit Fußnoten-Stern“ (Durchschnitt 21,5 vor S3 20,5), AppIcon ersetzt (kommt mit dem nächsten Prüflauf/TestFlight).

## Stand 15.12.2026 ca. 7:30 Wien (Teil 3)
- Bildschirmfotos neu (Lauf 49454210443, `docs/screenshots/Zutatenklar-*.jpg`): Aussehen „Leicht“ sichtbar, wirkt hell und ruhig.
- Danach behoben (noch ohne Prüflauf, harmlos): Verlauf-Trennlinien fein statt dunkel, Zählleiste ohne abgeschnittene Wörter (`ShelfView.swift`).
- Blindtest nach DESIGN_STANDARD Nr. 4 eingereicht: Astra `frage-prio-design-zutatenklar-v2` (5 Fotos), Claude-Unter-Agent → `entwuerfe/blindtest-v2-claude.md`.
  Danach: Verbesserungen beider einbauen, dann Prüflauf (heute 1 von 3 verbraucht) + TestFlight mit neuem Symbol.
- Auffällig, aber Kern (nicht ändern): Profil „Premium freischalten“ mit Funkel-Symbol – als Hinweis an die Steuerung melden.
- Astra-Entwürfe `frage-design-zutatenklar-entwurf-1` (alte Stilregeln) liegen vor; durch Standard 23:25 überholt, nur Aufbau-Ideen übernehmen.

## Stand 15.12.2026 ca. 7:45 Wien – ÜBERGABE AN TEIL 4 (Kontext von Teil 3 voll)
- Claude-Blindtest da (`entwuerfe/blindtest-v2-claude.md`): (a) teilweise, (b) gemischt, (c) etwas (Cal AI: schwarzer runder Mittelknopf + großer Titel).
  Verlauf schwächster Bildschirm. Top 3: Verlauf ohne Abschneiden (Status als Pille in Zeile 2, Datum ohne Jahr, „★ □“ → ein Mandarine-Stern, Zählleiste als Karte
  mit kurzen Wörtern); Ergebnis-Kopf ohne doppelte Zeile, Hinweis „früher geprüft“ als graue Infokarte, Symbol vor dem Urteil; Farben trennen (Mandarine nur für
  Antippbares, „fraglich“ eigenes Bernstein statt Senfgelb – Farben je Urteil in `CheckStatus`/`Verdict.color`). Fünf weitere Punkte in der Datei.
- Nachfolger: „1 App-Programmierung › Zutatenklar (Teil 4)“ session_017o49zBftS6TEiDSPs6Dhfw, Wecker trig_01DJH18pKXKV8DwMtphPgCJY (Minute 20).
  Der alte Wecker von Teil 3 (trig_011QkQm1k8sNiBSUc16bBjSF) ließ sich nicht löschen (Freigabe nötig); Teil 3 arbeitet beim Wecken nicht mehr, verweist auf Teil 4.
- Astra-Blindtest `frage-prio-design-zutatenklar-v2` abwarten (Antwort `docs/qualitaet/gegenlesen/frage-prio-design-zutatenklar-v2.md`, cznay1), beide zusammen einbauen.
- Dann Prüflauf (ohne [skip ci]; Tageszähler 15.12.: 1 von 3) → TestFlight (testflight.yml app=Zutatenklar, enthält neues Symbol) → Bildschirmfotos (screenshots.yml apps=Zutatenklar).
- Danach: Strenge „Bei unbekannter Herkunft“ (Nächste Schritte 2), Entwurfs-Frage `fragen/zutatenklar-entwuerfe-v2.json` mit den neuen Fotos (Standard Nr. 5).

## Stand 15.12.2026 ca. 7:50 Wien (Konto 2, Teil 4, session_017o49zBftS6TEiDSPs6Dhfw)
- Astra-Blindtest `frage-prio-design-zutatenklar-v2` ist eingereicht (anfrage.txt Zeile, cznay1), aber Astra hat KEIN Guthaben: alle Läufe „Konzept-Gegenlesen“
  seit ca. 03:00 UTC scheitern mit HTTP 429 insufficient_quota (zuletzt Lauf 49456253531). Kein eigener Lauf gestartet (wäre zwecklos). Nachholen, sobald Guthaben da ist.
- Claude-Blindtest eingebaut (Commit 00621846), Prüflauf 49479253625 läuft (Tageszähler 15.12.: 2 von 3):
  - Nr. 1 Verlauf: Name zweizeilig, gemerkt = ein Mandarinen-Stern (statt „★ ☐“), Einkaufsliste = kleiner Wagen, Urteil als Pille (`StatusPill`, HomeView.swift)
    in Zeile 2, Datum ohne Jahr; Zählleiste als weiße Karte mit farbigem Punkt und kurzen Wörtern (`CheckStatus.shortWord`, Texte `status.short.*`).
  - Nr. 2 Ergebnis-Kopf: Symbol + Urteil 34 pt fett; bei einer Ernährungsweise graue Pille beim Namen statt doppelter Zeile; „früher geprüft“ als graue Infokarte.
  - Nr. 3 Farben: eigene Urteilsfarben in `ZKStyle.fits/unclear/conflicts` (Bernstein #B7791F / dunkel #E0A43A), Mandarine nur für Antippbares.
  - Nr. 4 Start: Etikett „Zutaten:“ weg, Karten für „Offene Fragen“ und „Zuletzt geprüft“, Abschnittstitel 15 pt halbfett (`SectionTitle`),
    Reiter links heißt „Start“ mit Haus-Symbol (`tab.home`).
  - Nr. 5/6: Hinweise in einer grauen Zeile, „Zutaten, wie gelesen“ 15 pt halbfett, Fußnoten als Karten mit rundem Abzeichen, Wege als Pillen
    (`ZKPillButtonStyle`), Originaltext + Berichtigen in einer Karte.
  - Nr. 7 Profil (Funkel-Symbol „Premium“, springende Textkante) liegt im Kern (`CoreSettingsView`) → nicht geändert, als Hinweis an die Steuerung.
  - Nr. 8: Kamera oben im Verlauf entfernt; Einkaufsliste + Teilen im Menü „…“; „Nur gemerkte“ als Filter-Pille.
- Danach: grün → TestFlight (testflight.yml app=Zutatenklar) → Bildschirmfotos (screenshots.yml apps=Zutatenklar).
- Strenge „Bei unklarer Herkunft“ (Nächste Schritte 2) gebaut, noch nicht kompiliert: Einstellung heißt jetzt „Bei unklarer Herkunft“ mit
  „Als fraglich anzeigen“ (normal) / „Vorsorglich ausschließen“ (strict); intern bleibt `Strictness`. Neu in `Rules.evaluate`: bei strict wird
  unbekannte/mehrdeutige Herkunft (auch Regel `.unclear`) zu „passt nicht“, Grund + „why.precaution“ bleibt sichtbar. Test
  `testUnknownOriginPrecautionKeepsUncertaintyVisible`. Texte 8 Sprachen (q.strict.*, strict.*, profile.strict, why.precaution).

## Stand 16.12.2026 ca. 12:45 Wien (Konto 1 ist wieder Besitzer, Auftrag 11:00)
- Pause vorbei; Konto 1 führt Zutatenklar/Listinta (Feld `besitzer` in projekte/zutatenklar.json). Konto 2 nur unterstützend.
- Astra weiter ohne Guthaben (Lauf 49783731176 heute 12:15 Wien: HTTP 429 insufficient_quota) → Astra-Blindtest v2 offen, an Steuerung gemeldet.
- Fehler aus den Bildschirmfotos behoben: Zählleiste im Verlauf brach Wörter mitten im Wort um („unvollstä-ndig“) → `ShelfView.tally`: Punkt neben der Zahl,
  Wort einzeilig, notfalls verkleinert (`ViewThatFits`). Prüflauf gestartet.
- Prüflauf 49787513773 GRÜN (Zählleiste). Bildschirmfotos neu (19107d02, Verlauf korrekt). Lexikon auf „Leicht“ (3e49fd6c, noch nicht kompiliert).
- TestFlight 3× in der Mac-Warteschlange abgebrochen (49795451269 zweimal, 49832748536; GitHub bricht Mac-Jobs ohne freien Mac ab, kein Code-Fehler).
  4. Versuch erfolgreich: Lauf 49847992779 (16.12. 17:56 Wien, Archiv + „Upload succeeded“, enthält Lexikon „Leicht“).
- Ansichts-Frage v2 mit den aktuellen Bildschirmfotos: `koordination/projektseite/fragen/zutatenklar-entwuerfe-v2.json` (DESIGN_STANDARD Nr. 5).

- (16.12. 21:45 Wien) Bildkarte + Blatt-Ansichten „Leicht“ grün (49861175063, 49873774059); TestFlight 49898768757 erfolgreich.
  Bildschirmfotos 9-/6- am 17.12. 01:04 Wien neu (49933072163): Zählleiste hell und dunkel korrekt, Bildkarte im neuen Stil.

- (17.12.) Store-Texte 8 Sprachen (`docs/store-texte-entwurf.md`, `docs/store-texte-sprachen.md`), App-Datenschutz-Vorschlag
  (`docs/datenschutz-angaben.md`, Manifest + „Andere Nutzerinhalte“), Prüflauf 50011661726 grün. Store-Bildschirmfotos je Sprache
  (`screenshots.txt` Zeilen `s-<sprache>-start/-ergebnis`) zweimal ohne Mac abgebrochen → nachts neu anfordern (auswahl „s-“).

- (17.12. 15:45 Wien) Inhaber: „Astra-Ausfall ignorieren.“ Blindtest v3 durch Claude-Unteragent (`entwuerfe/blindtest-v3-claude.md`):
  a teilweise, b gemischt, c etwas (nah an GainPlate). Eingebaut: Nr. 1 Urteil als getönte Fläche, Nr. 2 eine Hauptaktion je Zutat
  (übrige als Textlinks). Nr. 3 Start ruhiger (Chip-Leiste, Listen ohne Karten) eingebaut. Offen: Nr. 4 eigenes Formelement (Textmarker als Handschrift), Nr. 5 Verlauf: Zeilenabstand größer (17.12.), Profil liegt im Kern.

- (17.12. abends) TestFlight bevorzugte Fassung 50093497683 erfolgreich; BEGRUENDUNG.md, VORSTELLUNG.md fertig. Bildschirmfotos neu
  (55b29ab6, inkl. 14 Store-Bilder `s-<sprache>-*`). Danach: Textlinks je Zutat nebeneinander (Prüflauf 50159087896 grün, TestFlight 50174430220 erfolgreich).
  (18.12.) Store-Bilder je Sprache mit übersetzten Beispielprodukten (`DemoLabel.<code>.json`, `DemoNames.json`, Startargument `-reseedDemo YES`).
  Zutaten-Tabelle erkennt jetzt auch die übersetzten Namen (FR/ES/IT/PT/NL/PL, ab 4 Zeichen) und Aromen-Mehrzahl – hilft bei Importware.
  Textmarker-Strich unter Abschnittstiteln (Blindtest v3 Nr. 4). Prüflauf 50259845319 grün, TestFlight 50276208981 erfolgreich (18.12.).

## Nächste Schritte
1. Prüflauf (erst ab 15.12. UTC, höchstens 3 am Tag): Push ohne [skip ci]; Fehler beheben (siehe „Mögliche Baufehler“ oben).
2. (gebaut 15.12. Teil 4, siehe oben) Strenge-Einstellung als „Bei unbekannter Herkunft: als ungeklärt anzeigen / vorsorglich
   ausschließen“ (Rules.swift, Tests, Texte) – nach grünem Prüflauf.
3. (eingereicht 18:45 UTC durch Konto 1: Zeile `frage-design-zutatenklar-entwurf-1` in anfrage.txt, Auftrag + Soll-Kurzfassung in eingabe/; ein Gegenlesen-Lauf lief schon, darum kein eigener Start – Antwort kommt nach `docs/qualitaet/gegenlesen/frage-design-zutatenklar-entwurf-1.md`.) SOLL.md Nachtrag 18:35 (cznay1): Astra-Entwurfsauftrag `docs/qualitaet/gegenlesen/eingabe/design-zutatenklar-entwurf-auftrag.md`
   (≥ 2 eigene HTML-Varianten je Bildschirm + 1 Grundstil, ohne unsere Entwürfe, mit Soll, Marktführer-Bildern, Regeln 16:30/17:15/17:30/18:15 B),
   Zeile in `docs/qualitaet/gegenlesen/anfrage.txt`; Antwort rendern nach `entwuerfe/astra/`, dann gemeinsame Bewertung aller Entwürfe.
   Kostenrahmen 60 $ gesamt (docs/qualitaet/kosten.md). Vorbilder anderer Apps: `docs/qualitaet/gegenlesen/eingabe/design-*-entwurf-auftrag.md` (cznay1). Danach Aufträge 19:30 (Recherche-Mindestumfang), 19:40/19:50 (Name, Logo, Marke mit Astra) lesen und einplanen.
4. Offene Punkte aus der Zweitprüfung: App-Symbol mit Textmarker-Motiv (`icon_motif.py`), Textmarker-Bewegung beim Auswerten, leere untere Hälften,
   dunkle Ansicht und große Schrift prüfen; Bildkarte zum Teilen (`ShareCard`) am 16.12. auf „Leicht“ umgestellt; Blatt-Ansichten (Sheets.swift) am 16.12. mit hellem Grund; Lexikon am 16.12. auf „Leicht“ umgestellt (noch nicht kompiliert).
5. (Konto 1, 19:45 UTC) Video-Auswertung eingearbeitet: `LEITBILD.md` Abschnitt 4a. Offen daraus: halboffenes Ergebnis-Blatt nach dem Foto prüfen.
6. Danach Prüflauf grün → TestFlight (testflight.yml, App „Zutatenklar“). Video-Auswertung einarbeiten, sobald da.

## Meilensteine bis zur Veröffentlichung (Schätzungen „ca.“)
| Meilenstein | Datum | Status |
|---|---|---|
| Leitbild mit Funktionsliste | 14.12.2026 | erledigt |
| Video-Auswertung (Video-Chat) | ca. 16.12.2026 | wartet auf Video-Chat |
| Soll-Nachtrag + Entwurfsseite Platz 1–4 | 14.12.2026 | erledigt |
| Entwürfe Fassung 2 + Abstimmung mit Astra | 14.–15.12.2026 | läuft (Runde 1 eingereicht) |
| Erste Testversion auf TestFlight (Listinta, Stil „Leicht“, 8 Sprachen) | 15.12.2026 | erledigt (hochgeladen 2:39 Wien) |
| Rückmeldung Inhaber am iPhone, zweite Runde | ca. 23.12.2026 | offen |
| Fachkundiges Gegenlesen Lexikon halal/koscher | ca. 08.01.2027 | offen (braucht Ja des Inhabers, ggf. Kosten) |
| Einreichung bei Apple (nur mit Ja des Inhabers) | ca. 15.01.2027 | offen |
| Veröffentlichung im App Store | ca. 22.01.2027 | offen |

## 24.12.2026: Gestaltungsbericht und volle Funktionsprüfung (NOCH NICHT KOMPILIERT)
- Neu: `Views/MarkedList.swift` (Leuchtstift, eigenes `Layout`), `Design/AppMark.swift`, `Tests/ListintaResultTests.swift`,
  `tools/merge_strings.py` (Texte in acht Sprachen ändern; `make_strings.py` hätte die Texte zerstört und ist weg).
- Neu geschrieben: `ResultViews`, `HomeView`, `ShelfView`, `PlanView`, `Components`; geändert: `Rules`, `Lexicon`, `Sheets`, `ProfileScreen`, `RootView`.
- `Check.reminderID` ist neu im Datenmodell (Vorgabewert leer, leichte Umstellung durch SwiftData).
- Zuerst ansehen: Bilder `4-ergebnis-*` (Umbruch, Striche), `g-*` (größte Schrift), `d-*` (dunkel).
