# Spurenfrei – Nachprüfungen

# Spurenfrei Nachprüfung Lauf 1 · Funktion (frischer Prüfer, Stand e564ec971, CI 51935824855: 32 Tests grün, Proxy 166/166)
| ID | Urteil | Kern |
|---|---|---|
| P1 | teilweise | Lesestand hängt an isForeignLabel (Models.swift:93-96,114): App auf it + italienisches Etikett + berichtigte Zeile „latte scremato in polvere“ + Häkchen → nichts vermerkt, Abgleich findet „latte“ nicht → .nothingFound (Models.swift:281). Tests nur appLanguage "de". |
| P2 | bestanden | testEverydayFalseAlarms; Rest siehe F6 |
| P3 | braucht Inhaber | Support-Adresse fehlt (MistakeReport.swift:10 address=nil, Teilen-Menü als Ersatz) |
| P4 | bestanden | mode bis allergy.ts, testScanModeIsSent + Proxy-Tests |
| P5 | bestanden | kein descriptionPrompt; APP.md:77 sagt „Sprache der App“, gesendet wird Gerätesprache (L10n.swift:33) |
| P6 | bestanden | Rest: nach Verbot bleibt reminderOn=false gespeichert, nach späterer Erlaubnis Schalter neu nötig |
| P7 | nicht bestanden | NICHT Kern: AppConfig(texts:) / CoreText.overrides gibt es (AppConfig.swift:26,40; L10n.swift:3-17), Bauchgefuehl/Formwerk/Fundwert nutzen es. Recipe.swift:41 setzt texts nicht. → texts: ["settings.delete.message": T("delete.message")] mit eigenem Text in 8 Sprachen |
| P8 | teilweise | 8 Sprachen da, aber F1/F2; Allergie-Karte ohne Polnisch (CardTexts.swift:31, Test fest 9) |
Neue Fehler (schlimmste zuerst):
F1 FALSCHE ENTWARNUNG in fr/es/it/pt/nl/pl: KI übersetzt in Gerätesprache (allergy.ts:70), Detector kennt nur de/en (Detector.swift:27-121). „latte scremato“, „lait écrémé“, „leche“, „leite“, „melk“, „mleko“, „farina di frumento“, „farine de blé“, „harina de trigo“, „tarwebloem“, „mąka pszenna“, „uova“, „œufs“, „huevo“, „jaja“, „nocciole“, „arachidi“, „formaggio“, „queso“, „soia“ → nil. KI-„enthält“ wird zu „möglich“ (Models.swift:236), ohne KI-Befund „nichts gefunden“. Lösung: zusätzlich Übersetzung ins Englische/Deutsche fürs Abgleichen anfordern (Schemafeld z. B. translation_en) und immer dagegen prüfen, oder Wortlisten je Sprache. Abnahme: it-Etikett, App it, Milch-Profil, findings [] → .contains.
F2 Unverträglichkeits-Gruppen in anderen Sprachen verloren: ProfileScreen.swift:182 speichert group.title in App-Sprache, IntoleranceGroup.group(for:) (Detector.swift:172) kennt nur de/en names. „Lattosio“, „Laktoza“, „Lactosa“, „Glutammato“ … → nur Einzelwort, Molke/Magermilchpulver/E 621 nicht gefunden. Lösung: Gruppen-id speichern (group:lactose) oder alle 8 Titel in names; Migration bestehender Einträge. Abnahme: Test group(for: T("group.lactose")) für alle 8 .lproj.
F3 Verpasste Decknamen de/en: Milch Topfen, Schlagobers, Emmentaler, Gouda, Edamer, Feta, Pecorino, Grana Padano, Cheddar, Crème fraîche, Skyr, Halloumi, Paneer, Lactalbumin, dairy; Eier Trockenei, Flüssigei, Frischei, Eischnee, Eiprodukte, Albumin, Baiser; Fisch Seehecht, Pangasius, Zander, Rotbarsch, Scholle, hake, tilapia; Krebstiere Schalentiere, shellfish (auch Spurensatz); Weichtiere „Weichtiere“ selbst (Detector.swift:114-115, auch Spurensatz), abalone, whelks; Gluten Graupen, Freekeh; Sulfite potassium bisulphite. Abnahme: sure==true in testHiddenNamesAndExclusions.
F4 ae/oe/ue-Umschrift („Kaese“, „Haselnuesse“, „Erdnuesse“, „Schalenfruechte“, „Gruenkern“) → nil. normalize ergänzen.
F5 >80 Zutaten: cleaned schneidet ab (Models.swift:74), listReadable bleibt .full → beim Abschneiden .partial.
F6 Fehlalarme mit Bindestrich: „Kokos-Milch“, „Soja-Joghurt“, „Hafer-Sahne“, „Kokosnuss-Sahne“ → Milch; „Cashewmilch“, „Cashew-Joghurt“, „Mangobutter“, „Butterpilze“ (Milch), „Schneckennudeln“/„Nudelschnecken“ (Weichtiere), „Nussschinken“ (Schalenfrüchte), „Codex“ (Fisch über cod). Ausnahmen auch ohne Leerzeichen abgleichen.
F7 Gerätesprache ≠ App-Sprache: Übersetzung in Locale.preferredLanguages.first, Fremdsprachprüfung mit Bundle.main.preferredLocalizations (Models.swift:88-91); Gerät ja/tr → Übersetzung ja/tr, Abgleich findet nichts (wie F1).

# Spurenfrei Design-Nachprüfung Lauf 1 (frischer Prüfer, Bilder 8c2b807ae aus Stand e564ec971)
Noten vorher (Blindprüfung 22.12.): 4 · 4 · 4 · 6 · 5 → nachher: leicht/modern 6 · menschlich 5 · eigenständig 6 · Klarheit 7 · Handwerk 5.
Aufgaben (Details vom Prüfer):
D6 SICHERHEIT: Spuren bei schwerer Allergie (profile.severity.tracesMatter, Allergens.swift:83) rot statt gelb; „möglich“ nicht oliv. FindingStatus-Farbe profilabhängig (Views/Parts.swift:155-167), Spur vs. enthält über 1 pt gestrichelte weiße Innenlinie (dash [3,2]); Aufrufer CheckReport.wordView (~126), reasonsList (~165), ShelfView.swift:162 amberInk→redInk bei tracesMatter. Gelb nur ohne schwere Allergie. Abnahme: 3-ergebnis (Ich, schwer) Erdnüssen/Sesam rot #C81E2C, 0 Pixel #F2B705; neues Bild 3-ergebnis-mia (nicht schwer) gelb; Pad Thai in 4-produkte rot.
D7 Begrüßung: statt Schild + 3 Haken-Kreise das Markenzeichen: Recipe.swift:132-133 .info → .showcase(imageName: "welcome_label", lines:…, footnote:) (Kern-Fall OnboardingModel.swift:44). Asset = Ausschnitt angestrichenes Etikett; 2 Ergebniszeilen; Fußnote einzeilig; Datenschutz-Satz q.welcome.b3 hier weg (steht in Zustimmung); Untertitel 1 Satz. „neun/zehn Sprachen“ stimmig.
D8 Prüfen-Start: Satz 28 pt bold, lineLimit 3, minimumScaleFactor 0.85, keine Silbentrennung; Allergen.shortTitle („Nüsse“) nur hier; Sucher-Ecken 2 pt #15151B, Sucher 220 pt, Oberkante ≤ y 280; home.recheck.sub Einzahl/Mehrzahl („Du hast es …“).
D9 Bezahlseite: paywall .spotlight → .calm (vorher docs/VARIANTEN.md auf cznay1 prüfen, sonst .timeline); Violett ≤ 8 %; beide Abos ohne Scrollen; X-Kontrast ≥ 4,5:1. Größte Schrift X/Untertitel liegt im Kern.
D10 Handwerk: Stärke-Auswahl ohne Symbole (Allergens.swift:68-73); Symbole Eier/Erdnüsse/Weichtiere (Allergens.swift:41,43,52) eindeutig, kein Doppel; ShieldPlanView.swift:21-25,60 eigene Zeilen statt RoadmapView(.cards), Ziffer 17 semibold #5B2BB5, Titel 17 semibold #15151B, Text 15 #5E6370, ohne Deaktiviert-Optik; Recipe.swift:17 onAccent dunkel #15151B (Kontrast ≥ 4,5:1). Deaktivierter Weiter-Knopf im Fragebogen liegt im Kern.
D11 Produkte: nach Marke+Name gruppieren („4× geprüft · zuletzt …“), Vorschaubild 44 pt hell beschnitten, Stern/Teilen in .toolbar topBarTrailing; Titel ≤ y 110.
Nebenbei: 3-ergebnis-stelle-im-foto 314 px leer (Bild größer oder .presentationDetents([.medium,.large]) in PhotoSpotView.swift); Kontrast nicht markierter Zutaten #8A8F9A 3,9:1 → dunkler (≥ 4,5:1); Abzeichen im Profil fraglich.

# Spurenfrei Nachprüfung Lauf 2 · Funktion (frischer Prüfer, Stand af5bca713, CI 51993486720: 51 Tests grün, Proxy 167/167)
Bestanden: P1, P2, P4, P5, P6, P7, P8, F1, F2, F3, F4, F5, F6, F7, D6, D8, D11. Braucht Inhaber: P3 (Support-Adresse). Teilweise: D7 (APP.md:90 + SOLL.md:85 „neun/9 Sprachen“ → zehn), D9 (VARIANTEN.md:82 auf cznay1 nennt noch spotlight u. a. – Meldung an Steuerung), D10 (ProfileScreen.swift:209-211 Stärke-Auswahl zeigt noch Symbole → Text statt Label).
Nachbau: de/en-Treffer 276 (39 verpasst), Alltag 378 (10 Fehlalarme), fremdsprachig 318 (9 verpasst).
Neue Fehler (Lauf 3):
G1 FALSCHE ENTWARNUNG eigene Einträge: Detector.swift:527-531 nur Wortanfang, keine Mehrzahl; ohne KI-Sicherung (Models.swift:292-297,306-310). Zwiebel/„Röstzwiebeln“, Zwiebeln/„Zwiebelpulver“, Zwiebeln/„Zwiebel“, Erdbeeren/„Erdbeerpüree“, Erdbeere/„Walderdbeeren“, Kiwi/„Goldkiwi“, Tomate/„Cocktailtomaten“, Tomaten/„Tomate“, Banane/„Trockenbananen“, Apfel/„Bratapfelstücke“, Mais/„Zuckermais“, Paprika/„Gemüsepaprika“, Kiwis/„Kiwi“, Hefe/„Bierhefe“ → kein Treffer. Lösung: ab 4 Buchstaben auch im Wort suchen, Endungen -n/-en/-e/-s abschneiden (+ engl. -s/-es), Hinweis in profile.custom.footer. Abnahme: „Röstzwiebeln“ + Profil „Zwiebeln“ → .contains; „Kiwi“ trifft „Himbeere“ nicht.
G2 Ausnahme löscht Milch im Wort (Detector.swift:428-436): „Kokosmilchschokolade“, „Mandelmilchschokolade“, „Reismilchschokolade“, „coconut milk chocolate“ ohne Milch. Ausnahme nur am Wortende (≤2 Buchstaben Endung), wie joinsIntoExclusion. Abnahme: diese → Milch sicher; „Kokosmilch“, „Kokos-Milch“ ohne Treffer.
G3 Verpasst: Milch Camembert, Brie, Raclette, custard; Eier Eischaum, Mayo, Aioli, meringue; Gluten Brot, Zwieback, Croutons; Fisch Matjes, Heilbutt, Karpfen, Wels, Barsch, Dorade, Sprotten, Kaviar, Bonito, halibut, sea bass, sole, plaice, carp, catfish; Krebstiere Kaisergranat; Weichtiere mollusks; Sulfite „Schweflige Säure“; fremd crème, emmental, comté, latticello, calmar, amendoins, kasza manna. (Vorsicht Fehlalarme: „Wels“ als ganzes Wort, „sole“ nur engl. Fisch-Kontext/ganzes Wort, „Brie“ ganzes Wort, „Brot“ nicht in „Brotaufstrich“? – Brotaufstrich enthält kein Gluten zwingend: lieber ganzes Wort/Wortende.)
G4 Fehlalarme: Gluten „Schmalz“, „Schweineschmalz“, „Gänseschmalz“ (malz :36), „Meersalz, feinkörnig“ (einkorn :35), „café en grano“ (:162); Eier „Eierschwammerl“ (:52); Soja „Tamarinde“, „tamarind“ (:81); Milch „Wasserkefir“ (:88), „Butterfly pea flower“; Sulfite „ungeschwefelte Aprikosen“ (:133); Krebstiere „crab apple“ (:49); Weichtiere „Schokoschnecke“, „Quarkschnecke“ (:143-148). → nil, Gegenproben bleiben.
G5 match_en = unveränderter Fremdtext zählt als abgeglichen (Models.swift:77-83): bei nicht-de/en Etikett Matching.key(matchEN)==Matching.key(text) als fehlend werten. Abnahme: it „besciamella“ mit gleichem matchEN → .unclear.
G6 Sammel-Erinnerung zerfällt nach Mitternacht vor 10 Uhr in N Einzelmitteilungen (RecheckReminder.swift:46-62, Vergleich mit „morgen“ statt gespeichertem Tag). Abnahme: 2 fällige, plans am Folgetag 08:00 mit announced → 1 Plan.
G7 Bei verbotenen Mitteilungen werden Prüfungen trotzdem als gemeldet vermerkt (RecheckReminder.swift:132-135); Erlaubnis nur im Profil-Tab abgeglichen (ProfileScreen.swift:71-74). Ohne Erlaubnis nichts in announcedKey; Abgleich auch beim App-Start.
G8 Löschen in Produkte: Kontextmenü löscht alle Prüfungen ohne Rückfrage (ShelfView.swift:117-119) → Rückfrage mit Anzahl; Detail löscht nur neueste (ShelfView.swift:230-235) → klar benennen oder alle.
G9 Alte, vor 936d8bfa5 berichtigte Prüfungen: beim Laden, wenn berichtigt und Urteil „nichts gefunden“, auf „unklar“ setzen (Umstellung).
G10 ShieldView.swift:204 „Erneut prüfen“-Symbol bernstein auch bei schwerer Allergie → Ton wie D6.
Tests fehlen: eigene Einträge Komposita/Mehrzahl, Ausnahme mitten im Wort, Sammel-Erinnerung Folgetag, Inhalt Lösch-Text.

# Spurenfrei Design-Nachprüfung Lauf 2 (frischer Prüfer, Bilder b6c37b099 aus Stand af5bca713)
Noten vorher (Lauf 1): 6 · 5 · 6 · 7 · 5 → nachher: leicht/modern 7 · menschlich 7 · eigenständig 8 · Klarheit 7 · Handwerk 6.
D12 Prüfbericht: Markier-Balken umfassen Leerzeichen/Komma und kleben am Folgewort (LabelMarks.swift:39/55, CheckReport.swift:128-135). MarkedWord um tail ergänzen, Balken nur ums Wort (+3 pt Innenabstand, Ecke 3 pt), tail unmarkiert. Abnahme: ≥4 px Weiß zwischen Balken und Folgewort, kein Komma im Balken.
D13 Begrüßung: welcome_label.py:10 Creme #FBF7F4 → #F6F7F9 (Palette.surface), „ZUTATEN“ → „Zutaten“ oder weg; Bild neu erzeugen. Abnahme: kein Warmstich, keine Großbuchstaben-Wörter.
D14 Begründungen: Maschinensprache („„erdnuss““, Doppelklammern). reason.contains = „%3$@ zählt zu %2$@“, reason.traces = „Spuren von %@ angegeben“ (EN „… counts as …“, „May contain traces of …“, alle 8 Sprachen); Models.swift:302/:322 Anzeigenamen statt match.term; Prozentklammer weg. Abnahme: „Haselnüsse zählt zu Schalenfrüchte (Nüsse)“.
D15 Prüfen-Start: 9 Gruppen → ≤ 6; Leistentitel „Prüfen“ weg (ShieldView.swift:47-48, .toolbar(.hidden…) + 16 pt oben); Gratis-Zähler in den Sucher unter den Untertitel (Footnote, readableSecondary); Erneut-prüfen-Symbol ShieldView.swift:209 in Palette.ink (Farbe heißt nur Urteil); emergencyLine vor quietLines. Abnahme: keine angeschnittene Zeile y 790–812, kein Erdton.
D16 Schutzplan Kontrast: ShieldPlanView.swift:65/:93 .secondary → Color.readableSecondary (≥4,5:1).
Zusätzlich (Klarheit 3-ergebnis): Begründungen fallen unter die Fertig-Leiste; Karte „Gleiche Allergene wie bei deiner Prüfung am <heute>“ bei gleichem Tag leer wirkend → nur zeigen, wenn die frühere Prüfung an einem anderen Tag war, und unter die Begründungen. 3-ergebnis-zutaten: Leiste ohne Hintergrund, gescrollter Text scheint unter Uhr durch → Leiste mit Hintergrund (.toolbarBackground(.visible)).
D17 liegt im Kern: Zustimmung (Symbole im Kreis), Profil-Grund #F3F2F7, Bezahlseite Erinnerungszeile unter fester Leiste, größte Schrift X/„Günstiger“, Onboarding-Preisfuß 3,19:1 und fehlender Knopf auf Stärke-Seite.

# Spurenfrei Nachprüfung Lauf 3 · Funktion (frischer Prüfer, Stand 4a7e72284, CI 52037348669: 65 Tests grün)
Bestanden: P1, P2, P4–P8, F1–F7, G2–G10, D6–D16 (Code). Braucht Inhaber: P3. Teilweise: G1. D9 Code bestanden, VARIANTEN.md:82 muss Steuerung nachziehen.
Nachbau: de/en 624 Treffer-Fälle (51 verpasst), fremd 530 (45 verpasst), Alltag 1255 Zutaten in 8 Sprachen: 0 echte Fehlalarme (nur in Zusammensetzungen, N5).
N1 (=G1-Rest) Eigene Einträge: 4-Buchstaben-Grundformen nur Wortanfang/-ende (Detector.swift:621-628). Muss treffen: Hefe/„Bierhefeextrakt“, Wein/„Rotweinessig“, Malz/„Gerstenmalzextrakt“, Kiwi/„Goldkiwisaft“, Mais/„Zuckermaiskörner“, Zimt/„Ceylonzimtpulver“, Feige/„Trockenfeigenstücke“, Anis/„Sternanisöl“, Rübe/„Zuckerrübensirup“, Rüben/„Rübe“, Senfkörner/„Senfkorn“, Tee/„Grünteeextrakt“. Darf nicht: Ente/„Pigmente“, Mango/„Mangold“, Honig/„Honigmelone“, Corn/„acorn“, Rice/„licorice“/„price“, Lime/„sublime“, Gin/„ginger“, Ham/„hamburger“ (Abwägung: bei eigenem Eintrag lieber treffen als entwarnen – aber offensichtliche Fehlfreunde ausschließen; „möglich“ statt „enthält“ bei Treffer mitten im Wort ist ein guter Mittelweg).
N2 FALSCHE ENTWARNUNG Gruppe Laktose (Detector.swift:359-360): fehlen Käse, Frischkäse, Butter, Mozzarella, Mascarpone, Ricotta, Hüttenkäse, cheese, butter (und alle Milch-Decknamen sinnvoll übernehmen: Laktose-Gruppe sollte Milch-Begriffe einschließen, außer Ghee/Butterschmalz-Hinweis „sehr wenig“?). „Frischkäse, Salz“ + Laktose → nichtsGefunden.
N3 Nebenwirkung G5: gleichlautende Zutaten (nl „water“, es/pt „chocolate“, fr/nl „dextrose“, „glucose“, fr „caramel“, nl/pl „paprika“) gelten als nicht übersetzt → fast jedes nl-Etikett dauerhaft „unklar“, „next.unmatched“ bittet um Neuprüfung = Schleife (Models.swift:81-85). Lösung: Liste gleichlautender Wörter bzw. als übersetzt werten, wenn Wort in einer bekannten Lebensmittel-/Zutatenliste (en) steht. Test nl „water“.
N4 Verpasst (nur KI fängt): Milch Gorgonzola, Roquefort, Provolone, Manchego, Gruyère, Appenzeller, Tilsiter, Harzer, Eiscreme, Béchamel; Ei Spiegelei, Eiprotein; Gluten Panko, Teigwaren, Nudeln, Spätzle, Gnocchi, Brezel, Lebkuchen, beer; Fisch Hecht, Aal, Saibling, Steinbutt, Seeteufel, Brasse, Rogen, Katsuobushi; Soja Natto, Yuba; foreign: pt „polvo“, „ovoalbumina“, „maionese“/„mayonesa“/„majonez“, „marzapane“/„mazapán“/„marsepein“/„marcepan“, „torrone“/„turrón“, nl „aardnoten“, pl „masło orzechowe“; it „grano del/dell'…“ von Ausnahme „grano de“ gelöscht (Detector.swift:206). (Vorsicht: „Aal“ nur ganzes Wort; Nudeln: Reisnudeln/Glasnudeln ausnehmen; Gnocchi ok.)
N5 Fehlalarme: „…freier“ → Eier („glutenfreier“, „zuckerfreier“, „laktosefreier Joghurt“, Detector.swift:69); „Arachidonsäure“/„arachidonic acid“ → Erdnuss (:237); „Galactose“ → Milch; „Maltol“ → Gluten; „egg-free“, „nut-free“, „non-dairy creamer“ → Treffer (Verneinung „-frei/-free/non-“ als Ausnahme; aber „milchfrei“ auf Etikett heißt nicht automatisch sicher – nur das Wort selbst nicht als Treffer zählen).
N6 Milchschokolade mit Bindestrichen („Reis-Milch-Schokolade“, „Kokos-Milch-Schokolade“, „Mandelmilch-Schokolade“) nicht Milch, „Reismilchschokolade“ schon – vereinheitlichen.
N7 PrivacyInfo.xcprivacy deklariert X-Device-Id nicht (Geräte-Kennung) → NSPrivacyCollectedDataTypeDeviceID ergänzen (nicht Tracking, App-Funktion).
N8 „Alle Daten löschen“: context.delete(model:) – ob externalStorage-Fotos mitgelöscht werden, unbelegt; einzeln löschen (fetch + delete je Objekt) und Test, dass danach 0 Checks.
N9 Demo-Ergebnis als echte Prüfung, falls Build ohne Proxy-Adresse (CheckResultView.swift:121-129): Demo nie speichern bzw. bei eigenem Foto nie „nichts gefunden“ zeigen.
N10 Alte Prüfungen >80 Zutaten mit KI-Befund bleiben „ganz gelesen“ (Models.swift:193) → auch dann teilweise.
N11 Karte: TR/EL Gruppentitel fallen auf App-Sprache zurück (Detector.swift:349-354) → Gruppentitel für Kartensprachen in CardTexts mitführen; nl group.histamine „Histamine (hint)“ übersetzen; bei Unverträglichkeit nicht „Lebensmittelallergie“ sagen.
N12 Produkte: gleiche Marke+Name verschiedener Sorten verdecken sich; Gruppierung zusätzlich nach Urteil/Zutatenliste (gleiche Zutaten = gleiches Produkt), sonst getrennt.
Fehlende Tests: eigene Einträge 4 Buchstaben im Wort, Laktose mit Käse/Butter, gleichlautend nl/es, „…freier“, Löschen löscht alles.

# Spurenfrei Design-Nachprüfung Lauf 3 (frischer Prüfer, Bilder 3719b4968 aus Stand 4a7e72284)
Noten vorher (Lauf 2): 7 · 7 · 8 · 7 · 6 → nachher: leicht/modern 8 · menschlich 7 · eigenständig 8 · Klarheit 8 · Handwerk 7.
D18 Prüfbericht gedrängter: CheckReport.swift:95/:101 WordFlow(lineSpacing: 6→2); :159/:139 .padding(.vertical, 3→1); Parts.swift:232 Strich lineWidth 1.25, dash [4,3], inset 2. Abnahme: Zeilenabstand ≤ 31 px, letzte Begründung + Hinweis oberhalb y 790, „Gelesenen Text berichtigen“ in 3-ergebnis-mia über dem Knopf.
D19 Prüfen-Start eine Textspalte: lineRow (ShieldView.swift:224) Symbolspalte 56 pt; emergencyLine (:238-249) gleiche Form, Palette.ink; modeLinks (:168-174) in den Sucher unter den Gratis-Zähler („Speisekarte · Gericht erfragen“, 15 pt semibold #5B2BB5, mittig), eigenen Bereich (:35) weg. Abnahme: Zeilentitel gleiche x (±1 px), unter Sucher ≤ 2 Bereiche.
D20 Karte-Vorschau als echtes Kärtchen: AllergyCardView.swift:63-79 weiß #FFFFFF (auch dunkel), Rand 1 pt #ECEDF0, Ecke 20, Innen 20, oben 13 pt semibold #5E6370 „Allergie-Karte · Deutsch“, Allergene 24 pt bold #15151B, roter Satz 15 pt semibold #C81E2C, rotationEffect -1.5°, Schatten y 6 r 16 8 %; „Das steht auf der Karte“ weg. Abnahme: weiße Fläche mit Rand, auch dunkel.
D21 Produkte eine Steuerzeile: ShelfView.swift:102-106 Segment weg → Menu mit line.3.horizontal.decrease in der Werkzeugleiste (:53-70); Personen-Chips bleiben, Abstand 8. Abnahme: erstes Produkt y ≤ 250 px.
D22 Profil: Abzeichen-Abschnitt (ProfileScreen.swift:65-67) entfernen oder ans Ende mit einfarbigen Linien-Symbolen #15151B. Abnahme: kein violetter Fleck > 20 px unter „Decknamen nachschlagen“.
Weitere Handwerk-Punkte: Titel-Linkskanten uneinheitlich (Fragebogen 26–27, Prüfen/Ergebnis/Produkte 21–22, Karte/Profil 19 px) – App-eigene auf gleiche Kante; Bezahlseite „7 Tage gratis“ 4× (Kern?).
D23 liegt im Kern: Zustimmung (Kreise #FFEEFF, zweiter Knopf gefüllt), Fragebogen-Untertitel 3,54–3,84:1, Preis-Fuß 3,11:1, ✕ bei größter Schrift, Bezahlseite Mitteilungszeile zerschnitten.

# Spurenfrei Nachprüfung Lauf 4 · Funktion (frischer Prüfer, Stand 9baf0b660, CI 52055020985: 82 Tests grün)
Bestanden: P1, P2, P4–P8, F1–F7, G1–G10, N1–N3, N6–N11, D6–D8, D10–D16, D18–D22. Braucht Inhaber: P3. Kern: D17. Teilweise: N4, N5, N12, D9 (VARIANTEN – Steuerung).
Nachbau 122/122 Swift-Prüfungen gleich; eigene Proben: 234 Treffer (32 Abweichungen, davon 9 durch Verneinungs-Regel), 416 Alltag (5 Fehlalarme).
K1 FALSCHE ENTWARNUNG Verneinungs-Regel (Detector.swift:555-557) läuft auf normalisiertem Text (Komma/Klammer = Leerzeichen), „\w+ free“ schluckt das Wort vor „free-…“ der nächsten Zutat. Keine Treffer bei: „Seasoning (salt, whey, free-flowing agent)“, „Spices (mustard, free-flowing agent)“, „Eggs (free-roaming hens)“, „Whole milk, free of additives“, „Crab, free-caught“, „Salmon (free-swimming)“, „Peanuts (free of aflatoxin)“. Lösung: Verneinung nur innerhalb eines Abschnitts (Komma, Klammer, Strichpunkt, Doppelpunkt; je Detector.sections); „free“ nicht als Verneinung vor of/flowing/roaming/caught/swimming/living/range/run/from. Abnahme: diese Fälle → find(...)?.sure == true; bisherige N5-Gegenproben bleiben ohne Treffer.
K2 Beruhigendes Gelb bei unvollständiger Liste: Lesestand/untranslated/unmatched nur bei .nothingFound geprüft (Models.swift:404-417), Hinweis fehlt bei .traces (CheckReport.swift:61-63). → .traces bei teilweise/ungeprüften Zeilen auf .unclear heben (oder Spuren + „Liste unvollständig“). Abnahme: teilweise gelesen + Spuren Milch + Milch-Profil (Allergie) → nicht .traces ohne Hinweis.
K3 Andere Person gewählt: „Keine deiner Allergene gefunden“ ohne Namen (Parts.swift:114-117, de.strings:333) → Namen in jedem Urteil nennen, wenn nicht „Ich“ (8 Sprachen).
K4 Wortlücken en: swordfish, monkfish, whitefish (Detector.swift:106); crawfish (:72); cockles (:203); filberts (:168); „monkey nuts“ auch Erdnuss (:170); graham, farina, noodles, udon, matzo (:50-53), Pumpernickel; Sesam hummus, halva; Fisch „Worcestershire sauce“; Milch Laktoglobulin/lactoglobulin. N4: pt „polvo“ als ganzes Wort mit Ausnahmen „en polvo“, „polvo de“, „polvo para“, „polvos“ (Abnahme „polvo cozido“ → Weichtiere; „leche en polvo“, „polvo para hornear“ nicht).
K5 Fehlalarme: „Butternusskürbis“ → Milch + Schalenfrüchte (nur „butternut“ ausgenommen, :145/:172); „buttercup squash“ → Milch; „Ei-Ersatz“, „egg replacer“ → Eier; eigener Eintrag „Erbse“ trifft „Kichererbsen“, „Nuss“ trifft „Muskatnuss“ (bei eigenen Einträgen höchstens „möglich“ – prüfen; Kichererbse als Fehlfreund für „Erbse“, Muskatnuss für „Nuss“ nur wenn nicht Schalenfrucht-Allergie).
K6 N12 Rest: „Rezeptur geändert“ (Models.swift:579-585), Erinnerungen (Models.swift:612-615, RecheckReminder.swift:44), „Alle löschen“ im Detail (ShelfView.swift:318-322) über denselben Schlüssel wie ShelfGroup.make (Marke+Name+Sorte). Abnahme Test Müsli Beere/Schoko.
K7 Household.combined (Household.swift:48-54) toter Code mit falschem Kommentar → entfernen.
Tests fehlen: Verneinung in ganzen Sätzen, Mitteilungs-Erlaubnis/Planung mit iOS (soweit testbar).

# Spurenfrei Design-Nachprüfung Lauf 4 (frischer Prüfer, Bilder e21d74328 aus Stand 9baf0b660)
Noten vorher (Lauf 3): 8 · 7 · 8 · 8 · 7 → nachher: leicht/modern 8 · menschlich 7 · eigenständig 7 · Klarheit 7 · Handwerk 7. (Stillstand um 7–8; laut ABLAUF nach zwei Läufen ohne Fortschritt Entwürfe statt Flicken.)
D24 Prüfbericht Fußleiste: CheckResultView.swift:123 .background(.bar) → Color(.systemBackground) + 0,5-pt-Linie Palette.line oben; Innenabstand 12/8; :92 .padding(.bottom, 24→40). Abnahme: kein grauer Streifen, keine angeschnittene Zeile y 700–790.
D25 Begründungen nur, wenn Deckname („Haselnüsse zählt zu …“), Klammer-Zutat oder KI-Vermutung (!hit.fromText); Spuren-Zeilen weg (gestrichelte Kästen zeigen sie). CheckReport.swift:181-195. Abnahme: 3-ergebnis ≤ 2 Zeilen, -mia ≤ 1; „Gelesenen Text berichtigen“ über der Knopfleiste.
D26 Prüfen: Sucher-Symbol text.viewfinder (ShieldView.swift:155-158) → gefüllter Auslöser Kreis 64 pt #5B2BB5 (dunkel #9E83EC) mit camera.fill 24 pt weiß/#15151B; Untertitel home.scan.sub (:162-166) weg. Abnahme: eine gefüllte violette Fläche im Sucher, ≤ 4 Elemente, Höhe ≤ 220 pt.
D27 Produkte: ShelfView.swift:52 .inline → .large; Marke vor Unterzeile, wenn zwei Gruppen gleichen productName; prüfen, warum zwei „Knusper-Müsli Beere“ nicht zusammenfallen (Matching.key :196 / Sorten-Schlüssel). Abnahme: großer Titel wie „Karte“, keine zwei gleichen Zeilen.
D28 Profil/Karte: ProfileScreen.swift:33 person.fill für jede Person; Fußtexte profile.people.footer, reminder.footer, lookup.link.footer je ≤ 60 Zeichen, 8 Sprachen; AllergyCardView.swift:54 .padding(.bottom, 24→40). Kern: violetter Abo-Block, graues Formular.
D29 Fragebogen-Stärke Hinweis auf eine Zeile kürzen (App-Text, falls von der App gesetzt). Kern: Farbe 3,8:1, Rand 24 vs 20 pt, Zustimmung (Kreise, zwei Kapseln).
Weitere Beobachtung des Prüfers: Violett #5B2BB5 wirkt wie KI-Standardfarbton; SF Default-Schrift; ohne Anstreichungen kaum wiedererkennbar.

# Spurenfrei Design-Nachprüfung Lauf 5 (frischer Prüfer, Bilder aus Stand 819c26997, neuer Entwurf „Beleg“)
Noten vorher (Lauf 4): 8 · 7 · 7 · 7 · 7 → nachher: leicht/modern 7 · menschlich 7,5 · eigenständig 8 · Klarheit 7 · Handwerk 6,5.
D30 Rangfolge Markierung (3-ergebnis-mia): Spur voll gelb (#F2B705, 1,82:1) lauter als „enthält“ (rosa 1,35:1). Parts.swift :271 .yellow ohne Fläche, :279 Unterstrich #B88400 2 pt gestrichelt, :296 dashed auch für .yellow, Schrift amberInk #805A00 semibold; .paleYellow (:272) gepunktet ohne Fläche; nur „enthält“ Fläche #FBD5D8 + durchgezogen #C4161C. Abnahme: hinter „Erdnüssen“ kein #F0B400, „Süßmolkenpulver“ einziges hinterlegtes Wort. (Zusätzlich: kein Leerraum vor Komma/Klammer hinter markiertem Wort – „Kiwi ,“.)
D31 Prüfen: Sucher-Slot hell (Parts.swift:44 slot 0x1D242C → 0xE9EDF1, dunkel 0x2A3038), Eckwinkel Petrol #0E5A6E (ShieldView.swift:160); lineRow-Unterzeilen lineLimit(1) (:273ff); detail(severity:) (:211-217) Speisekarte/Gericht ohne Unterzeile; Notfall-Text „Rettungsdienst 112“. Abnahme: dunkle Fläche ≤ 4 %, Zeilen ≤ 4×56 pt.
D32 Produkte: recheckTint (ShieldView.swift:266-270, :447) → Palette.secondaryInk #5E6370 mit arrow.triangle.2.circlepath 11 pt. Abnahme: rote Zeilen = Produkte mit Treffer.
D33 Ränder: ShelfView.swift:50 eigener Titel (largeTitle bold, padding AppLayout.edge) wie AllergyCardView.swift:29. Abnahme: Titelkante gleich ±1 px.
D34 Karte: card.custom.hint (AllergyCardView.swift:47-50) nur bei unübersetzten eigenen Einträgen, eine Zeile; MedicalDisclaimer (:53) in die Vollbild-Karte; unten 24 pt über der Leiste. Abnahme: höchstens eine graue Zeile, nichts unter der Leiste.
Kern (D35): gesperrter Weiter-Knopf 2,18:1; Zustimmung Kästchen/Kreise; CoreSettingsView sparkles, Textkante, Reihenfolge; Paywall größte Schrift; Rand 24/16/20.

# Spurenfrei Nachprüfung Lauf 5 · Funktion (frischer Prüfer, Stand 819c26997 „Beleg“, CI 52061994022: 95 Tests grün)
Bestanden: P1, P2, P5–P8, F1–F7, G1–G10, N2–N12, K2, K4–K7, D6–D16, D18–D22, D24, D26–D29. Braucht Inhaber: P3. Kern: D17, D23. Teilweise: P4 (Proxy nicht veröffentlicht), N1, K1, K3, D25.
Beleg-Entwurf hat alle Funktionen behalten außer dem Warnsatz (M3).
M1 FALSCHE ENTWARNUNG eigener Eintrag „Rind“: Detector.swift:778 "rind": ["rinde"] verschluckt „Rinderbrühe“, „Rinderhackfleisch“, „Rinderfett“ → durch ["zimtrinde","baumrinde","kaserinde","brotrinde","eichenrinde","weidenrinde"] ersetzen; auch „Rindfleisch“ soll „Rinderhackfleisch“ treffen. Abnahme customStatus("Rind","Rinderbrühe") == .contains (auch Rinderhackfleisch, Rinderfett), ("Rind","Zimtrinde") == nil.
M2 FALSCHE ENTWARNUNG doppelte Verneinung (Detector.swift:616-631): „Cannot guarantee nut free“, „May not be nut free“, „Cannot guarantee peanut free“, „Nicht glutenfrei“, „not milk free“ → keine Verneinung, wenn im Abschnitt vorher not/cannot/can't/no guarantee/may not/nicht/kein/ohne Garantie steht (oder im Spuren-Satz nie verneinen). Abnahme: find(.nuts,"Cannot guarantee nut free")?.sure == true usw.; „nut free“ allein nil.
M3 Warnsatz bei „Kein Treffer“ fehlt im Beleg (CheckReport.swift:82-83 showsSummary: !showsLabel; Parts.swift:215-220; report.ask.source bei nothingFound unterdrückt :464) → „Das ist keine Garantie. Bei schwerer Allergie das Etikett immer selbst lesen.“ (verdict.none.sub) wieder sichtbar im Beleg, report.ask.source auch bei nothingFound.
M4 Spur im Text überstimmt KI-„enthält“ (Models.swift:330-339): KI contains + Text nur Spur → nicht „Spuren möglich“, sondern „unklar“ (oder enthält-möglich). Test.
M5 Verpasst: Bier, Pils (Gluten; Detector.swift:57 nur beer), Keks, Oblaten, Waffel, whitebait, sprats.
M6 Fehlalarme: „Emulgator: Lecithine (Sonnenblume)“, „E 322 (Raps)“ → Soja (Herkunft im eigenen Klammer-Abschnitt; Detector.swift:144-147); „Lupineneiweiß“ → Eier (:100); „Butterscotch“, „milk thistle“ → Milch.
M7 Berichtigen Spuren-Feld: nur aus tracesStatement gefüllt (CorrectionView.swift:71); bei leerem Statement aus tracesOriginal füllen; Tippen löscht Original nicht (Models.swift:197-199).
M8 Schwere Allergie + Spuren + unvollständige Liste: Hinweis „Liste unvollständig“ zusätzlich zeigen (CheckReport.swift:72-74).
M9 „Stelle im Foto“ im Verlauf auf 640-px-Vorschau (CheckResultView.swift:150, ShelfView.swift:309): Foto in höherer Auflösung speichern (z. B. 1600 px lange Kante, nur lokal) oder Hinweis.
K3-Rest: Export (ShelfView.swift:97), Fehlermeldungstext (CheckReport.swift:477), VerdictDot (Parts.swift:466) → VerdictStyle.headline(verdict, personName:).
D25-Rest: Begründung weglassen, wenn Quelle = Allergen-Titel/Suchwort selbst („Sesam (12 %)“ → keine Zeile; „Haselnussmark“ behält sie; CheckReport.detail(for:) :276-280).
Tests fehlen für M1–M4.

# Spurenfrei Nachprüfung Lauf 6 · Funktion (frischer Prüfer, Stand 4c620e545, CI 52067109952: 108 Tests grün)
Bestanden: P1, P2, P5–P7, N1, K1, K3, D25, M1, M3–M9, D30–D32, D34 (Code). Teilweise: M2, D33. Inhaber: P3 (Support-Adresse), P4 (Proxy veröffentlichen), P8 (Name). Steuerung: D9 (VARIANTEN). Kern: D17/D23/D35.
Nachbau py7/det.py: 155/155 Swift-Prüfungen gleich.
M2-Rest Zweifel hinter der Verneinung und „unable/impossible“: „Nut free cannot be guaranteed“, „Nut-free status cannot be guaranteed“, „Peanut free is not guaranteed“, „Glutenfrei kann nicht garantiert werden“, „Unable to guarantee dairy free“, „Impossible to guarantee nut free“ → Treffer (Detector.swift:643, 652-661).
Q1 Eigene Einträge in it/es/pt/nl/pl ohne Beugung (Detector.swift:833-849): Pomodori|passata di pomodoro, Pomodoro|pomodori pelati, Pesche|pesca, Cipolla|cipolle, Funghi|fungo, Mele|mela, Piselli|pisello, Peperoni|peperone; Melocotones|melocotón, Champiñones|champiñón; Limões|limão, Pimentões|pimentão; Tomaten|tomaat, Tomaat|tomatenpuree, Bananen|banaan, Uien|ui; Truskawki|truskawek/truskawkowy, Truskawka|truskawki, Cebula|cebuli, Jabłka|jabłek → Treffer (Endungen je Sprache; hilfsweise gleiche Grundform ≥ 4 Buchstaben mit ≤ 3 abweichenden Endbuchstaben → „möglich“).
Q2 Englisch kurze Grundform (Detector.swift:845): Peas|pea protein/pea starch/pea fibre, Figs|dried fig paste/fig, Yams|yam flour → enthält.
Q3 Meeresfrüchte/seafood/fruits de mer/marisco(s)/frutti di mare/frutos do mar/zeevruchten/owoce morza → Krebs- und Weichtiere „möglich“; Schalentiere/shellfish zusätzlich Weichtiere „möglich“ (Detector.swift:92-93, 249-253).
Q4 Ergänzungsstrich (Detector.haystacks :590): „Erd- und Haselnüssen“, „Erd-, Hasel- und Walnüsse“, „Weich- und Krebstiere“, „Milch- und Eibestandteile“, „Schalen- und Krustentiere“ vor normalize ergänzen.
Q5 Krustentiere, Krustentierextrakt, Langustinen (Detector.swift:91).
Q6 Freilandei, Bodenhaltungsei, Wachtelei, Gänseei, Entenei, Eibestandteile, Eimasse einzeln (nicht „-ei“ allgemein).
Q7 Gluten-Grundwörter (Detector.swift:41-61): de Blätterteig, Mürbeteig, Hefeteig, Pizzateig, Strudelteig, Biskuit, Spekulatius, Baguette, Croissant, Semmel, Sauerteig; en biscuit(s), crackers, cookies, pastry, puff pastry, pie crust, dough, pasta, spaghetti, pita, bagel, sponge cake, crispbread, rusk.
Q8 Milch: weiße Schokolade, white chocolate, cioccolato bianco, chocolat blanc, chocolate blanco/branco, witte chocolade, biała czekolada, Stracciatella, Ayran, Lassi, Labneh (Detector.swift:16, 164-177).
Q9 Fisch: Seezunge, Pollack, Köhler, Wittling, Rotzunge, Bückling; eel, pilchards, whiting, coley, snapper, sea bream, bream, turbot, perch, pike, shark, skate, mullet, roe, dashi, Caesar dressing, taramasalata; lieu, boquerón, nasello, baccalà, bottarga, dorada/orata/dourada, lubina/branzino/robalo/zeebaars, sola/linguado/tong, raie/raya, stoccafisso/stokvis („sole“, „bar“ nur in Verbindungen).
Q10 Soja: bean curd, textured vegetable protein, TVP, Okara, Bohnenquark; Nüsse: Frangipane, Amaretti, Florentiner, pralinato, maçapão, torrão, paranoten; Sesam: Za'atar, Dukkah, Furikake, ajonjolí.
Q11 Weich-/Krebstiere fremdsprachig: palourdes, bulots, berberechos, navajas, chipirones, totani, moscardini, seppiola, kokkels, zeekat, mątwa, molho de ostra; langusta, rak/raki, mazzancolle, canocchie, percebes, centolla, santola.
Q12 ß → ss ausdrücklich in Matching.key (Allergens.swift:206-211), Test „Haselnuß“.
K1-Rest „Skipjack tuna free school caught“ → Fisch („school“ nach „free“, Detector.swift:625-627).
P2-Rest Fehlalarme: Austernseitlinge → Weichtiere (Detector.swift:255), butterhead lettuce → Milch.
D31-Rest en „Emergency: call 112“ wieder „in the EU“ (en :378).
D33-Rest .searchable nicht über dem eigenen Titel (ShelfView.swift:44, 53-55).
K3-Rest VerdictDot (Parts.swift:487) ungenutzt → nutzen oder entfernen; verdict.unclear.sub „deine Allergene“ → Name der Person.
D34-Rest Haftungshinweis im Vollbild in Kartensprache.
Tests fehlen: eigene Einträge it/es/pt/nl/pl, Zweifel hinter Verneinung, Ergänzungsstrich, Meeresfrüchte, ß.

# Spurenfrei Design-Nachprüfung Lauf 6 (frischer Prüfer, Bilder 5502a6c0f aus Stand 4c620e545)
Noten vorher (Lauf 5): 7 · 7,5 · 8 · 7 · 6,5 → nachher: leicht/modern 7,5 · menschlich 6,5 · eigenständig 8 · Klarheit 8 · Handwerk 6,5.
D40 Bezahlseite: „Beispielpreise, nur für Bildschirmfotos.“ sichtbar (y≈632); drei Links je 56 px untereinander; „Günstiger pro Monat“ ohne Zahl → Hinweis weg (falls Kern: notieren), Links eine Zeile, „spart 50 %“.
D41 Bezahlseite größte Schrift: Untertitel 5 Zeilen, kein Preis sichtbar, Abzeichen abgeschnitten, Knopftext wächst nicht, X 46 px fett (Kern? prüfen).
D42 Start (2-pruefen): „Letzter Beleg“ von Menüleiste abgeschnitten, „…geprüf…“ abgeschnitten, Titel „Für mich ohne …“ bricht bei vielen Allergenen → Sucher 185 → ~130 px, Zweitzeile 2 Zeilen, Titel „Für mich“ + Allergen-Chips.
D43 Ergebnis: vier Markierungsarten (rosa Fläche, rote Linie, rot gestrichelt, gelb gestrichelt); Legende je Person verschieden („gestrichelt = Spur“ vs „gelb = Spur“) → zwei Codes (Fläche = enthalten, gestrichelt = Spur), Farbe nur nach Stärke, eine Legende direkt unter der Zutatenliste.
D44 Begründungszeilen 11–12 pt Mono grau #8A8F99 (≈3,3:1) → SF 13–15 pt, ≥ 4,5:1; Mono nur Kopf und Leitlinien.
D45 Schwarzer Druckerschlitz 3–4 px x 16–398 breiter als Beleg (x 20–394), dunkel unsichtbar → kartenbreit mit Verlauf/Innenschatten oder weg.
D46 Ergebnis gescrollt: großer Titel scheint unscharf hinter Kopfleiste durch; unten Text vom Fertig-Knopf überdeckt → Material-Kopfleiste beim Scrollen, 24-px-Verlauf über dem Knopf.
D47 Fragebogen Allergene: Weiter-Knopf auf Kante der 5. Karte, kein Scroll-Hinweis, eckige 18-px-Kästchen, Symbole ungleich schwer → Verlauf + „+9 weitere“, runde 24-px-Häkchen, Symbole einheitlich.
D48 Fragebogen Stärke: kein Auswahlzustand, kein Knopf, 190 px leer, Karten ohne Symbole, Preistext angeklebt → Stufen-Symbole/Farbbalken, Vorauswahl, Weiter-Knopf wie Schritt 2 (Kern-Fragebogen? prüfen).
D49 Schutzplan: Rand 21 statt 25 px, keine Schrittanzeige, Knopf bis y≈897 auf Home-Balken, drei dichte Absätze → Rand 24, ≥ 34 px unten, Schritte je eine Zeile mit Symbol.
D50 Karte: Neigung −1,5° macht Leitlinien schräg, Nummern 01–04 10 pt hellgrau, „Dazu: Schon Spuren sind gefährlich…“ holprig, dunkel reinweiß blendet, Begriffe uneinheitlich („Schalenfrüchte (Nüsse)“ vs „Nüsse (Mandeln …)“) → Neigung nur Schatten, dunkel #EDEDED, ein Begriff, Warnfeld mit Symbol.
D51 Karte Vollbild: Nüsse-Eintrag 4 Zeilen à 36 pt, Text läuft unter Sprachleiste, leere Fläche darunter → Oberbegriff groß, Beispiele 20 pt, Warnung als rotes Band oben, Leiste in Sicherheitsabstand.
D52 Produkte: Werkzeugleiste über Suche, Titel darunter (y≈210), Vorschaubilder 44 px unscharf, möglich/Spuren/enthalten gleiches Rot → Titel → Suche → Chips, 56 px mit Urteils-Badge, Symbol für Spur/möglich.
D53 Begrüßung: „Blick“ allein in Zeile 2, 110 px leer, kein Motiv → zwei ausgewogene Zeilen, Beleg größer/animiert anstreichen.
D54 Schließen-X auf eckigem grauem Feld (Bezahlseite, Zustimmung); Erinnerungssatz abgeschnitten (Kern? prüfen).
D55 Profil: Textanfänge x≈74 vs 33, 60 px leer über Titel, Allergene 12 pt grau, „Gratis-Analysen“ statt „Prüfungen“ (Kern CoreSettingsView; App-Text über CoreText.overrides möglich).

# Spurenfrei Nachprüfung Lauf 7 · Funktion (frischer Prüfer, Stand 8f43efcd6, CI 52075476323: 130 Tests grün)
Bestanden: P1, P2, P5–P7, M2-Rest, Q1–Q3, Q5–Q12, K1-Rest, P2-Rest, D31-Rest, D33-Rest, K3-Rest, D34-Rest, fehlende Tests; Code: D42, D43, D44, D52. Teilweise: Q4. Inhaber: P3 (Support-Adresse), P4 (Proxy veröffentlichen), P8 (Name).
Nachbau py10/det.py: 452/452 Swift-Prüfungen gleich.
R1 Ergänzungsstrich bei Beeren (Detector.swift:709-742): Eintrag Erdbeere | „Erd- und Himbeeren“, Himbeere | „Him- und Brombeeren“, Johannisbeeren | „Johannis- und Stachelbeeren“ → enthält; Fehlalarm Erdnüsse bei „Erd- und Himbeeren“ weg (Erdnüsse nur, wenn Grundwort -nüsse/-früchte/-nusskerne …). Grundwort = letztes Wort ohne seinen ersten Wortteil, oder beere(n), kirsche(n) ergänzen.
R2 Zusammengesetzte eigene Einträge (Detector.swift:1177-1215): Kokosnuss | Kokosraspeln/Kokosöl/Kokosmilch, Kiwifrucht | „Kiwi (12 %)“/Goldkiwi, Kiwifruit | kiwi, Sonnenblumenkerne | Sonnenblumenöl/Sonnenblumenlecithin → mindestens „möglich“ (Grundwort nuss/frucht/fruit/kerne/samen/beere abtrennen, Rest ≥ 4 Buchstaben).
R3 Sicherer Spuren-Treffer verdrängt unsicheren Zutaten-Treffer (Detector.match :1240-1249, matchCustom :1262-1266): „Emulgator: Lecithin“ + „Kann Spuren von Soja enthalten“ → „möglich“/unklar statt nur „Spuren“; ebenso Meeresfrüchte + Spuren von Krebstieren.
R4 Ergänzungsstrich nimmt kürzesten Wortteil (:729-730): „Hasel- und Erdnusskerne“, „Hasel- und Erdnussstücke“, „Hasel- oder Erdnussöl“, „Hasel- und Erdnussmus“, „Wal- und Erdnusskerne“, „Wal-, Hasel- und Erdnusskerne“, „Pekan- und Erdnusskerne“ → Schalenfrüchte enthält; „Pekankerne“ → Schalenfrüchte.
R5 Zweifel bei -freiheit und fremdsprachig (:685-692, Ausnahmen :94, :234, :273, :351-352): „Nussfreiheit kann nicht garantiert werden“, „Glutenfreiheit kann nicht garantiert werden“, „Milchfreiheit nicht garantiert“; nl „Glutenvrij kan niet worden gegarandeerd“, es „No se puede garantizar sin gluten“, it „Non si può garantire senza glutine“, fr „Ne peut garantir sans gluten“ (auch pt, pl) → Treffer.
R6 Wortlücken (Gluten :47-75, Milch :208-228): Brioche, Donut, sourdough, flatbread, shortbread, gingerbread, breadsticks, Grissini, tagliatelle, penne, fusilli, Naan, wholemeal/plain/self-raising flour; Leerdammer, Maasdamer, Limburger; Worcestersauce (ein Wort, Fisch); Ausnahme „pasta d“ (:105) schluckt „pasta dough“.
R7 Fehlalarm „melk“ mitten im Wort (:417): Kümmelkörner, Kreuzkümmelkörner, Schwarzkümmelkerne, Semmelknödel, Karamelkern → kein Milch-Treffer (nur Wortanfang oder nach „-“).
R8 Fehlalarme neuer Wörter: gibier/fond de gibier → Gluten („bier“ :59); „Lieu d'abattage“, „lieu de naissance“ → Fisch (:393); „Roe deer“ (:179); „dorada“ (golden) außerhalb „cebolla dorada“; Halwa/carrot halwa → Sesam (:292; Halva aus Sesam ja, Halwa aus Karotte nein – nur „möglich“?); Bohnenquark → Milch (Ausnahme :229-257); pl „pasta jajeczna/warzywna“, „pasta wasabi/harissa/tahini“ → Gluten (:75); es „puede ser“, pt „pode ser“ → Milch („ser“ :424); Tamarillo → Soja (:198); Eierfrucht → Eier; Butterbirne → Milch.
R9 Eigene Einträge fremdsprachig über Wortanfang (:1190, :1154): Fehlalarme it Mela|melanzane, es Ajo|ajonjolí, fr Ail|ailes de poulet, it Pesca|es pescado; verpasst it Uva|uve (Endungstausch erst ab 4 Buchstaben :1028); nur „möglich“ statt enthält: Druif|druiven, Arancia|arance, Jabłko|jabłek, Marchew|marchwi.
R10 Zusicherung + Zweifel im Satz heben alle Verneinungen auf (:810-812): „Guaranteed gluten free and not from concentrate“ → kein Gluten-Treffer; pl „nie“ (:788) testen.
K3-Rest2 report.noProfile bei anderer Person „Du hast noch keine Allergene gewählt“ (Parts.swift:147) → Name der Person.

# Spurenfrei Nachprüfung Lauf 8 · Funktion (frischer Prüfer, Stand 38a27058a, CI 52080583377: 141 Tests grün)
Bestanden: P1, P2, P5–P7, Q4, R2, R3, R4 (Abnahme), R5 (Abnahme), R6–R10. Teilweise: R1, K3-Rest2. Inhaber: P3, P4 (Proxy veröffentlichen), P8 (Name).
Bewertung Prüfer: mit KI-Feldern für die 14 Hauptallergene falsche Entwarnung bei üblichen Etiketten praktisch ausgeschlossen (eigene Einträge ausgenommen); ohne KI-Felder fremdsprachig nie „nichts gefunden“, bei de/en seltene Lücken (T1, T4, T2).
Nachbau py14/det.py: 611 Test-Prüfungen ohne echte Abweichung.
T1 Zweifel vor Komma (Detector.swift:910-921): „Wir können nicht garantieren, dass das Produkt glutenfrei ist“ (auch nussfrei, laktosefrei, milchfrei), pl „Nie możemy zagwarantować, że produkt jest bezglutenowy“, en „We cannot guarantee, that … nut free“ → Treffer (Zweifel/Zusicherung je Satz vor dem Komma-Teilen).
T2 Ergänzungsstrich äußeres Grundwort (:778-808): „Erd- und Himbeerstücke/-püree/-fruchtzubereitung/-saftkonzentrat/-konfitüre“ → Erdbeere enthält, kein Erdnuss-Fehlalarm; „Him- und Brombeermark“ → Himbeere; „Sauer- und Süßkirschsaft“ → Sauerkirsche; „Hasel- und Erdnussgranulat/-stückchen“, „Wal- und Erdnusshälften“ → Schalenfrüchte; „Weich- und Krebstierextrakt“ → Weichtiere (Rest des letzten Worts auf beere/beer/kirsch/nuss/tier übernehmen; Hasel/Wal/Para ohne bekanntes Grundwort + „nuss“).
T3 Eigene Einträge hängen an translation (:1367-1369; Models.swift:81-91): it „fragole | (leer) | strawberries“, Eintrag Erdbeere → nil → bei eigenen Einträgen und fremdem Etikett ohne Übersetzung je Zeile „unklar“; auch match_en gegen englische Form der eigenen Einträge?
T4 en Ein-Wort-Formen (:66, :80): wholewheat flour, oatmilk, oatcakes → Gluten.
T5 Zweitliste: it formaggi; nl paneermeel (:367 falsch „paniermeel“), schalenvruchten, mayonaise, moutextract; pl soi (śladowe ilości soi, lecytyna z soi; :442); pt pão ralado, anidrido sulfuroso, chocos, berbigão; fr encornets, pétoncles, coques; es abadejo, quisquillas.
T6 Eigene Einträge ohne Synonyme: Karotte|Möhren, Huhn|Hähnchenbrust, Palmöl|Palmfett/Palmkernöl, Rosinen|Sultaninen, corn|maize starch → Synonymliste oder Hinweis im Profil (de :180) „Schreib Varianten einzeln dazu“.
T7 Eigener Eintrag „Alkohol“ | „alkoholfreies Bier“ → mindestens „möglich“ (≤ 0,5 %; :845).
T8 en: Stilton, Wensleydale, Red Leicester, Double Gloucester, Edam (Milch); lager, ale, stout, pretzel, Laugengebäck (Gluten); basa, kipper (Fisch), SO2 (Sulfite), winkles (Weichtiere), benne seeds (Sesam).
R1-Rest siehe T2. K3-Rest2 Hauptschritt „Wähle im Profil deine Allergene …“ bei anderer Person (Models.swift:505, CheckReport.swift:163) → mit Namen.
R9-Rest Uva|uvetta.

# Spurenfrei Design-Nachprüfung Lauf 8 (frischer Prüfer, Bilder ca4c85c53 aus Stand 38a27058a)
Noten vorher (Lauf 6): 7,5 · 6,5 · 8 · 8 · 6,5 → nachher: leicht/modern 7,5 · menschlich 6,5 · eigenständig 7,5 · Klarheit 7,5 · Handwerk 7. Sicherheitsgrundsatz eingehalten. Stillstand (Mittel L5 7,2 · L6 7,3 · L8 7,2) → zweite Entwurfsrunde (drei neue Entwürfe, Blindwahl).
F1 Legende widerspricht dem Text (Muster grau, Text rot/gelb; drei Zeilen, 70 px) → eine Zeile mit farbigen Mustern oder hinter „i“.
F2 Trefferzusammenfassung unter dem sichtbaren Bereich (ab y≈705, abgeschnitten); Mia-Spur RGB 196,189,173 ≈1,9:1 → Chips-Zeile unter dem Urteil, dann Zutatenliste.
F3 Geistertext zwischen Beleg und Fertig-Knopf (3-ergebnis-zutaten y 775–795) → Abstand ≥ Knopfhöhe + 16 oder deckender Fuß.
F4 Start überladen: 4 Zeilen unter Foto-Knopf, „Letzter Beleg“ von Leiste abgeschnitten, Zeilen ungleich hoch → eine Haupt- + ≤ 2 Nebenaktionen, Notfall-Karte nur im Tab.
F5 Produkte: möglich/Spuren gleiches Rot wie enthalten, Miniaturen unlesbar, Abzeichen 16 px → Abstufung rot/gelb/grau wie im Bericht.
F6 Karte dunkel RGB 237 mit Leuchtrand, Textschatten verschwimmen, Warnkasten mit eigenem Schatten → reinweiß, 1-px-Rand, flacher Warnkasten (auch hell).
F7 Karte Vollbild: Fußtext von Sprachleiste halb verdeckt, „Español“ ohne Ausblendkante → Abstand ≥ 12, Leiste mit Grund und Verlauf.
F8 Bezahlseite größte Schrift: kein Tarif sichtbar (Kern).
F9 Bezahlseite: Rechtszeile doppelt (y 490, 645), „Günstiger“ ohne Zahl, Links gestapelt (Kern; App-Untertitel prüfen).
F10 Profil: Einrückungen x 33/62/74, Titel-Grundlinie y≈145 statt 100, Rand 16 statt 21 (Kern CoreSettingsView; App-Teil prüfen).
F11 Fragebogen Allergene: 5 von 14 sichtbar, kein Verlauf, inaktiver Knopf ohne Kontrast, Symbole uneinheitlich, Kästchen 18 px (Kern-Fragebogen; Symbole App).
F12 Fragebogen Stärke: Tacho-Symbole kaum unterscheidbar, 180 px leer, Preistext im Fragebogen (Kern; Symbole App → 1/2/3 Balken).
F13 Stelle im Foto: Rahmen schneidet Nachbarzeilen, Blatt unten abgeschnitten, kein Zoom → 4 px Innenabstand, Rest abdunkeln, Zoom.
F14 Schließen-X auf grauer 40-px-Fläche (Zustimmung, Bezahlseite; Kern) vs Glas-Kreisknöpfe.
F15 Dunkel: Petrol → Hellcyan mit dunkler Schrift (Fertig, Chips), Tab-Auswahl grau → gedämpftes Petrol ~#28828C… (40,130,150) mit Weiß, Tab in Akzent.

# Spurenfrei – zweite Entwurfswahl 27.12. (Stillstand L5–L8 ~7,2 → drei Entwürfe, blinde Wahl)
Entwürfe: D „Küchenbeleg“ (Beleg weiter, Leinen #F3ECE2, Papier #FFFCF6, Petrol #1C5966, Stempel), E „Familientisch“ (Aprikose, Pflaume, Figuren), F „Klartext“ (Schwarz-Weiß, Urteil als Farbfeld). Blind als 1=E, 2=F, 3=D.
Blinde Noten (leicht · menschlich · eigenständig · Klarheit · Handwerk): E 8·9·7·6,5·8 = 38,5 · F 8,5·7·6·8,5·8 = 38 · D 8·8·9,5·8,5·8,5 = 42,5. Sieger D „Küchenbeleg“. E beruhigt bei „Kein Treffer“ zu stark (Funkeln) – nicht übernehmen.
Übernehmen: (1) aus F Urteil als Farbfläche: oberer Bon-Teil bis zur Trennlinie rot getönt #FCE8E8 (dunkel #3A1E1E), „Kein Treffer“ Schiefer #E6ECF2, nie grün. (2) aus F „4 Treffer“ 15 pt semibold über den Chips, rechts „8 Zutaten gelesen“. (3) aus E Knopf „Teilen“ unter der Allergiekarte, 52 pt, Kapsel, gleich breit wie „Vorzeigen“.
Verbesserungen am Sieger:
1 Mono-Beschriftungen SF Mono 12 medium #5E584F (≥ 6:1), Laufweite +0,5; dunkel #B5AC9F.
2 Menüleiste inaktiv #6B655C 11 pt, aktiv Petrol #1F5A66 + gefülltes Symbol.
3 „Enthalten“-Chip Fläche #F7CFCF, 2-pt-Unterkante #B3141F, fett, xmark.octagon.fill 12 pt; „Spur“-Chip ohne Fläche, 1,5 pt gestrichelt (4/3). Liste: enthalten Markierung + 2,5 pt Unterstrich, Spur nur 1,5 pt gestrichelt. Vorsicht hell #9A6200, dunkel #F2B84B.
4 Stempel bei „Kein Treffer“ ohne Haken, Schiefer #4A6378 85 %, 88 pt, −8°; Ring + Figur, Datum gerade darunter (oder Buchstaben einzeln drehen).
5 „Kein Treffer“: darunter „Gesucht: Milch, Milcheiweiß, Laktose, Butter, Molke, Sahne, Käse …“ 13 pt #5E584F (aus den tatsächlichen Suchwörtern).
6 Start: Personen-Chip zeigt Stärke („Erdnüsse (schwer) +3“ oder roter 6-pt-Punkt); Bon-Karte ~40 pt kürzer.
7 Dunkel: Bon #312B25 auf #1E1A17 mit 0,5-pt-Haarlinie #FFFFFF1A; Hauptknopf einheitlich (Petrol hell #4FA3AF mit #0F2226 oder in beiden Modi Sand) – kein Hellcyan.
8 Zackenrand als eine Shape (Zahn 8×5 pt, oben/unten), Schatten y 1 r 2 6 %; für alle Bons und die Karte; Uhrzeit = echte Prüfzeit.
Bauanleitung Sieger: entwuerfe2/D.md; Bilder D-1…D-5.png; Gesichter common.js face().

# Spurenfrei Nachprüfung Lauf 9 · Funktion (frischer Prüfer, Stand 645fd37b1 „Küchenbeleg“, CI 52090540463: 157 Tests grün)
Bestanden: P1, P2, P5–P7, T1–T8, K3-Rest2, R9-Rest; Entwurfswahl 2: Übernahmen 1–3, Punkte 1, 3–8; F2–F7, F13, F15 (Code). Teilweise: F1. Kern: Punkt 2 (Menüleiste inaktiv). Inhaber: P3 (Support-Adresse), P4 (Proxy veröffentlichen), P8 (Name).
Keine Funktion durch „Küchenbeleg“ verloren. Sicherheit bestanden: „Kein Treffer“ nie grün, immer „keine Garantie“, „Gesucht“ aus echten Suchwörtern, Stempel ohne Haken, Farbe nur nach Stärke; -shotNoHit nur mit Startschaltern im Demo-Bau, echter Nutzer sieht nie ein Beispiel mit „Kein Treffer“.
Nachbau py18: 142/142 T-Fälle, 60 Alltagsproben 0 falsche Entwarnungen.
V1 „Durchatmen.“ + frohes Gesicht bei „Kein Treffer“ (Parts.swift:310, verdict.none.breathe) → bei schwerer Allergie weg bzw. sachlich („Nichts gefunden.“); allgemein: Erleichterung nicht vor dem Garantie-Hinweis.
V2 „möglich“ sieht aus wie Spur, Legende nennt gestrichelt nur „Spur“ (Parts.swift:626-627, :846) → Legende „Spur oder möglich“ (bon.legend.trace) oder eigene Form.
V3 Start bei schwerer Allergie: 3 Kacheln nebeneinander, ≈60 pt Text, „Speisekarte“/„Notfall-Karte zeigen“ brechen/abgeschnitten (ShieldView.swift:403-408, :431, :437) → Notfall-Kachel volle Zeile über den beiden anderen.
V4 „Gesucht“ höchstens 9 Wörter, spätere Allergene fehlen, andere Sprachen englisch (CheckReport.swift:194-215, :207) → zuerst jeden Allergen-Namen, dann Beispiele; fremde App-Sprache nur Namen.
V5 HitChip lineLimit 1 schneidet Ergebnis bei großer Schrift (Parts.swift:479-484) → Umbruch oder Ergebnis vorne.
V6 Querverweis bei „Kein Treffer“ nur für Personen mit Treffern (CheckReport.swift:284) → auch „unklar“ mit 0 Treffern zeigen.
V7 Stelle im Foto beim fremdsprachigen Spuren-Satz sucht übersetztes Wort (LabelMarks.swift:65, :78) → Originalwort wie :57.
F1-Rest Legende bricht in fr/pl um (≈311/313 pt) → kürzer oder zweizeilig sauber.
Notfall: 112 nur bei schwerer Allergie sichtbar; Karte ohne 112 (CardTexts) → Notfallzeile „Notfall in der EU: 112“ auch auf der Allergiekarte für alle (Entscheidung Chat: sicherere Wahl, kein Inhaber-Punkt).
Aufräumen: ungenutzt lastReceipt/receiptStub (ShieldView.swift:565-600), home.emergency.body.

# Spurenfrei Design-Nachprüfung Lauf 9 „Küchenbeleg“ (frischer Prüfer, Bilder 484cd2784 aus Stand 645fd37b1 – also VOR Lauf 10)
Noten vorher (Lauf 8): 7,5 · 6,5 · 7,5 · 7,5 · 7 → nachher: leicht/modern 7,5 · menschlich 7,5 · eigenständig 8 · Klarheit 7,5 · Handwerk 7.
H1 Kein Treffer: „Durchatmen.“ (in Lauf 10 schon entfernt) + runder Stempel „FÜR MIA GELESEN“ wirkt wie Prüfsiegel/Freigabe → Stempel weg oder neutraler Datumsvermerk ohne Siegelform; Garantie-Hinweis ohne Scrollen ganz sichtbar (Fertig-Knopf schneidet bei y≈780).
H2 Änderungskarte „Anders als bei deiner Prüfung am …“ (190 px) steht ÜBER dem Urteil; Pfeile nach unten lesen sich als Entwarnung; Datum = heute, „deiner“ obwohl Mia → Urteil zuerst, Änderung darunter als Bernstein-Warnung „Rezeptur geändert – Etikett selbst prüfen“, ohne Pfeil nach unten, Datum/Person richtig.
H3 Grammatik „Nichts von Milch, Eier und Erdnüsse gefunden“ → „Gesucht und nicht gefunden: Milch, Eier, Erdnüsse“ (8 Sprachen ohne Beugung).
H4 Produkte: enthalten/möglich/Spuren gleiche rote Schrift, Abzeichen 16 px → Farblogik wie im Bericht (Rot meiden, Bernstein Vorsicht/unklar, Grau kein Treffer), Abzeichen ≥ 20 px.
H5 Start: Notfall-Kachel abgeschnitten (in Lauf 10 eigene Zeile – prüfen); Start zu dicht → Personenwahl, Kamera, höchstens ein Nebenelement; „Produkt erneut prüfen“ und „Zuletzt“ nach Produkte.
H6 Hintergründe uneinheitlich (Kern-Bausteine grau 243,242,247 vs App-Creme) – Kern.
H7 Menüleiste hell reinweiß auf Creme, dunkel reinschwarz auf Dunkelbraun (TabShell = Kern; App-Teil prüfen: toolbarBackground/UITabBarAppearance).
H8 Legende „steht drin“ grau statt rote Fläche + Linie; Legende verschwindet unter dem Verlauf über Fertig → Legendenfelder exakt wie Markierungen, ganz sichtbar.
H9 Profil (Kern): generische Personen-Symbole statt Gesichter, Abo vor Personen, Titel-Abstand (App-Teil prüfen).
H10 Bezahlseite größte Schrift (Kern).
H11 Bezahlseite: Hinweis doppelt, Abzeichen ohne Zahl, Links gestapelt (Kern).
H12 Fragebogen Stärke: gleiche Tacho-Symbole, kein Weiter, Preiszeile (Symbole App: gauge.33/67/100 offenbar zu ähnlich → 1/2/3 Punkte o. ä.; Rest Kern).
H13 Fragebogen Allergene: kein Scroll-Hinweis, eckige Häkchen (Kern).
H14 Karte: „Teilen“ von Menüleiste halb verdeckt, „Español“ ohne Verlauf, „Nüsse“ vs „Schalenfrüchte (Nüsse)“ → Abstand über der Leiste, Verlauf, einheitliche Namen.
H15 Karte Vollbild: Hinweis von Sprachleiste abgeschnitten, Karte reinweiß statt Papier, Ordnungszahlen 01–04 → Hinweis sichtbar, Papier wie Vorschau, Zahlen weg.
Kern-Liste für Steuerung: H6, H7 (TabShell), H9–H13.

# Spurenfrei Design-Nachprüfung Lauf 11 (frischer Prüfer, Bilder e0b99d783 aus Stand ec83dc7b1)
Noten gesamt (vorher L9 7,5 · 7,5 · 8 · 7,5 · 7): leicht/modern 7,5 · menschlich 7,5 · eigenständig 8 · Klarheit 8 · Handwerk 7.
Noten nur App-eigene Bildschirme (ohne Fragebogen, Zustimmung, Bezahlseite, Profil): 8 · 8 · 8,5 · 8,5 · 7,5. Sicherheitsgrundsatz erfüllt; Restrisiko L2, L3.
L1 Farbwelt-Bruch: Kern-Seiten iOS-Grau vs App-Beige (Kern: Theme.Backdrop).
L2 „Kein Treffer für Mia“: Zeile „Für dich: Nicht für dich · 2 Treffer“ (y≈785) unter dem Verlauf über Fertig → roter Hinweis in der Kopfkarte direkt unter der Überschrift oder roter Punkt am Ich-Schalter.
L3 „Kein Treffer für Mia“ 30 pt fett wie „Nicht für dich“, Garantie 15 pt → Überschrift eine Stufe kleiner/halbfett mit Lupe; „Keine Garantie“ als erste Zeile gleich gewichtet.
L4 Fragebogen Stärke ohne Weiter-Knopf (Kern).
L5 Karte Vollbild: „Vielen Dank!“ bei y≈755 durchgeschnitten → vollständig (Schrift kleiner) oder Verlauf + Scroll-Hinweis, Fuß einklappen.
L6 Sprachauswahl: „Español“ hart abgeschnitten → Ausblendung rechts sichtbar machen, „Alle 10“-Knopf oder Gerätesprache vorschlagen.
L7 Fragebogen Allergene (Kern).
L8 Menüleiste: „Produkte“ 2–3 px tiefer, Stapel-Symbol größer, reinweiß auf Beige (Kern TabShell; App: Symbolwahl angleichen).
L9 Treffer-Chips untereinander (4 Zeilen, 150 px), Zutatenliste rutscht unter den Knopf; Unterstreichung am Chip wirkt wie Fehler → Chips fließend nebeneinander, Unterstreichung nur im Fließtext.
L10 Stelle im Foto: Zeilen überlagern, Schrift 9 px nicht vergrößert, 20 px graue Fläche → 2–3-fach Zoom auf Fundstelle, sauberer Rahmen, Pinch-Zoom, gelesene Zeile als Text darunter.
L11/L12 Bezahlseite (Kern).
L13 Profil (Kern; Titelhöhe, Personen zuerst).
L14 Produkte: drei Symbole oben rechts → Stern+Filter in Menü; Vorschau unlesbar → Packungsfarbe/Markenbuchstabe; Abzeichen ~18 px mit hellem Ring; Trennlinien ab Text.
L15 Schutzplan: 110 px leer, Schritte ohne Nummern/Erklärung, Fortschritt blass → nummeriert mit Unterzeile, Vorschau des ersten Prüfberichts.

# Spurenfrei Nachprüfung Lauf 10/11 · Funktion (frischer Prüfer, Stand ec83dc7b1, CI 52105257861: 175 Tests grün)
Bestanden: P1, P2, P5–P7, V1–V6, F1-Rest, Notfall, Aufräumen L10; Code: H1, H2, H4, H5, H8, H9/H12 (App-Teil), H14, H15. Teilweise: V7, H3. Inhaber: P3, P4 (Proxy veröffentlichen), P8 (Name). Sicherheit bestanden.
Nachbau py23: 142/142; 95 Alltagsproben ohne falsche Entwarnung bei Einzelzutaten.
Y1 Antippen der Erinnerung führt ins Leere (kein UNUserNotificationCenterDelegate; App öffnet „Prüfen“; Start ohne fällige Produkte; Hinweisfeld in Produkte nicht antippbar; volle Liste ohne Kamera-Knopf, ShelfView.swift:46, RootView.swift:36) → Antippen öffnet Produkte; Hinweisfeld/Detail mit Knopf „Jetzt neu fotografieren“ (scan(.label)).
Y2 Änderungskarte ganz unten nach dem Beleg (CheckReport.swift:53-58) → im oberen Bon-Teil Bernstein-Zeile „Rezeptur geändert – unten“.
Y3/H3-Rest Listenkopf „nach Milch, Eier und Erdnüsse durchsucht“ (bon.list.searched, CheckReport.swift:301) → ohne Beugung („Zutatenliste · Gesucht: Milch, Eier, Erdnüsse“).
Y4/V7-Rest Stelle im Foto bei mehrteiligem Original-Allergen (frutta a guscio, fruits à coque, frutos de cáscara; Demo-Pesto RootView.swift:109-110) → Wortgruppe im Original suchen.
Y5 Vergleich über verschiedene Marken ohne Marke (Models.swift:663-667, ShelfView sameRecipe) → ohne Marke nur bei gleichem Namen UND ≥ 80 % gleichen Zutaten; neutrale „gleich“-Karte nur bei gleicher Marke.
Y6 > 50 % geänderte Zutaten → neue Sorte ohne „Rezeptur geändert“, alte Zeile bleibt fällig → bei gleichem Namen+Marke immer als Änderung werten; alte Zeile nicht mehr erinnern.
Y7 Zahl im Hinweisfeld ignoriert Suche/Filter (ShelfView.swift:166) → passend zur Ansicht oder „insgesamt“.
Y8 „Gelesen für Mia“ im Detail einer alten Prüfung nennt aktive statt damalige Person (ReadNote(personName:)) → damalige Person speichern/zeigen.
Aufräumen L11: home.last.short/all (8 Sprachen), ShieldView.onShowShelf (ungenutzt, ggf. für Y1 nutzen), ProfileScreen.personSymbol, ShieldView.stubWords, symbolColumn, detailLineLimit (nur Tests).
Randfälle: Ramen → Gluten; Gemüsebrühe → Sellerie „möglich“; Dijon → Senf; Pesto → Schalenfrüchte „möglich“ (Cashew/Pinie).

# Spurenfrei Nachprüfung Lauf 12 · Funktion (frischer Prüfer, Stand fa6a5160f, CI 52113281757: 192 Tests grün)
Bestanden: P1, P2, P5–P7, Y1–Y5, Y7, Y8, Aufräumen L11, Randfälle; Code: L2, L3, L5, L6, L9, L15. Teilweise: Y6, L10, L14. Inhaber/Steuerung: P3 (Support-Adresse), P4 (Proxy), P8 (Name), Fach-Gegenlesen Decknamen, Messlauf KI-Lesequalität, Freigabe nach Messlatte 3.1 Nr. 11. Kern: L1, L4/L7, L8/H7, L11/L12/H10/H11, L13/H9, H6, F8–F12.
Sicherheit bestanden; Chips ohne „schwer“ ausreichend (Überschrift, Form, VoiceOver). App-seitig kein freigabe-blockierender Mangel; empfohlen Z1, Z2.
Nachbau py25: 7084 Proben, 0 verloren.
Z1 Veraltetes „Kein Treffer“ bleibt als „Sorte mit …“ stehen, wenn neue Prüfung gleicher Marke+Name < 50 % gleiche Zutaten hat (ShelfView.swift:366-372, :213-216; Models.swift:735-740) → mit Marke eine Zeile pro Marke+Name, oder alte Zeile „Ältere Rezeptur – am … neu geprüft“ (Bernstein), kein ruhiges Urteil.
Z2 Fotostelle: PhotoSpot.normalized(image) + crop bei jedem Neuzeichnen/Pinch, 12-MP-Kamerafoto auf Hauptthread (PhotoSpotView.swift:141; Camera.swift:246) → einmal in .task berechnen, als @State, vorher ≤ 2048 px.
Z3 Produkte-Vorschau: UIImage(data:) + 1×1-Zeichnen pro Zeile bei jedem Neuzeichnen (ShieldView.swift:593-594, :626-639) → Farbe beim Sichern berechnen und speichern oder Zwischenspeicher.
Z4 Buchweizennudeln, buckwheat noodles, Soba → Gluten „möglich“ (Detector.swift:96).
Z5 Suppengemüse, Hühnerbrühe, Fleischbrühe, Mirepoix → Sellerie „möglich“ (Detector.swift:335).
Z6 readFor wird bei Personenwechsel überschrieben (CheckResultView.swift:112-117) → nur beim Sichern setzen.
Z7 Zwei Sorten mit gleichem KI-Namen: nur neueste erinnert (Models.swift:726-741) → Erinnerung je Zeile, wenn Zutaten < 50 % gleich.
Daten: readForID/readForName lieber String? (Umstellung alter Datenbank sicherer, wie formatVersion: Int?).

# Spurenfrei Nachprüfung Lauf 13 · Funktion (frischer Prüfer, Stand 52841d18c, CI grün 200 Tests)
Bestanden: P1, P2, P5–P7, Z1, Z3, Z4, Z5 (genannte Wörter), Z6, Daten, Sicherheit. Teilweise: Z2, Z7. Inhaber: P3, P4 (Proxy), P8 (Name).
Prüfer-Urteil: aus Funktions-Sicht einreichbar, sobald Inhaber-/Steuerungspunkte erledigt (P3, P4, P8, Fach-Gegenlesen, Messlauf, Freigabe Messlatte 3.1 Nr. 11). AB1, AB2 vorher beheben (nicht blockierend).
Nachbau py29: 7148 Proben, 0 verloren.
AB1 „Erneut prüfen“ bleibt nach Rezepturänderung (< 50 % gleich, neue Zeile) für immer bei der alten Zeile (Models.swift:717, :733; Test :3822-3825) → bei recheckedLater Fälligkeit nach neuester Prüfung gleicher Marke+Name.
AB2 Fundstelle im Foto: Texterkennung jetzt auf 2048 px statt Original (PhotoSpotView.swift:109, :239) → Kleingedrucktes (≈ 7–9 px x-Höhe) schlechter gefunden → find auf Originalbild (abseits Hauptthread), nur Anzeige 2048 px; Koordinaten sind Anteile.
AB3 Sellerie „möglich“ auch: Hühnerfond, Rinderfond, Kalbsfond, Wildfond, Knochenbrühe, Rinderkraftbrühe/Kraftbrühe, Hühnersuppe, chicken bouillon, bone broth; fremdsprachig bouillon de poulet, brodo di pollo, caldo de pollo, kippenbouillon, rosół (Detector.swift:354; „fond“ mit Ausnahme Fischfond/fondant/Fondue).
AB4 Zwei echte Sorten gleicher Marke+Name: ältere heißt „Ältere Rezeptur – neu geprüft“ → neutral „Gleicher Name, andere Zutaten – zuletzt am … geprüft“ (ShieldView.swift:511, ShelfView.swift:220).
Empfehlung vor erstem Release: VersionedSchema + SchemaMigrationPlan (SpurenfreiApp.swift:30), Test notesReadForOnlyOnSave prüft nur Konstante.

# Spurenfrei Design-Nachprüfung Lauf 14 (frischer Prüfer, Bilder 67f74c406 aus Stand d8a1e7152)
Noten gesamt (vorher L11 7,5 · 7,5 · 8 · 8 · 7): 7,5 · 7,5 · 8 · 8 · 7. Nur App-eigene: 8 · 8 · 8,5 · 8 · 7. Sicherheit: graublau statt grün, „Keine Garantie“ in Überschrift; Verletzung nur O3 (grüne Kachel) und O1 (gekürzte Allergenliste).
O1 SICHERHEIT Karte Vollbild: „Mandeln, Haselnüsse, Walnüsse, Cashews …“ einzeilig mit Auslassungspunkten → Beispiele nie kürzen, mehrzeilig, alle 10 Kartensprachen.
O2 Sprachauswahl: „Français“ hart von „Alle 10“ überdeckt (Karte, Vollbild, dunkel) → scrollbare Reihe mit weichem Ausblenden, „Alle 10“ eigene Zeile oder fest links.
O3 Produkte: Pesto-Kachel sattgrün trotz „Spuren: Nüsse“; Kachelfarben zufällig; Pad Thai Gabel statt Buchstabe; Urteils-Abzeichen ≈12 px → Kacheln neutral beige (nie Grün; Packungsfarbe nur gedämpft/entsättigt ohne Grünton) oder Packungsfoto; Urteil ≥ 20 px Zeichen oder farbige Kante; einheitlich Buchstabe.
O4 Kein Treffer: dreimal „keine Garantie“ auf 480 px, drei Flächenfarben, „Für dich: Nicht für dich · 2 Treffer“ holprig/umbrochen, Lupe wirkt wie Suchfeld → eine Überschrift „Kein Treffer für Mia – keine Garantie“ + ein kurzer Hinweis; Querverweis „Ich: nicht geeignet (2 Treffer) ›“; Symbol ohne Lupe (neutral).
O5 Kern-Bildschirme grau (Kern).
O6 Fragebogen Stärke (Kern); App-Teil: Stufen-Symbole „! / !! / !!!“ roh → 1–3 gefüllte Punkte/Balken (eigene Symbole oder SF „circle.fill“-Reihen).
O7 Legende vier Zeichen, Punkte meiden/Vorsicht nicht im Text; Chips uneinheitlich; Dunkel ohne rosa Fläche → Legende zwei Zeichen (Fläche = enthalten, gestrichelt = Spur), Farbe ohne eigene Punkte; dunkle Fläche hinter „enthalten“.
O8 Zutaten: Grammatik „Haselnüsse zählt zu Schalenfrüchte (Nüsse)“ → „gehört zu den Schalenfrüchten“ (8 Sprachen prüfen); „Weitere Allergene im Produkt (3)“ außerhalb der Karte, letzte Zeile vom Fertig-Knopf abgeschnitten; Kopf beim Scrollen ohne Material → eigene Karte, Abstand/Ausblendung unten, Material-Kopf.
O9 Stelle im Foto: roter 60-px-Block links im Ausschnitt; überflüssige Bildunterschrift; Foto unten abgeschnitten; drei Schließen-Formen → Ausschnitt zentriert ohne Füllblock, Unterschrift weg, Foto ganz, eine Schließen-Form.
O10 Menüleiste weiß auf Beige (Kern TabShell); Prüfen 95 px leer → „Zuletzt geprüft“ (2 Produkte) zurück, Zackenkante oben+unten oder keine.
O11 Schutzplan: Schritt 3 18 px über Knopf → ≥ 32 px; Kiwi fehlt in „Darauf achtet Spurenfrei“ → eigene Einträge zeigen oder Hinweis „Eigene Zutaten fügst du im Profil hinzu“.
O12 Profil/Bezahlseite (Kern).

## Lauf 15 Design (29.12., frischer Prüfer, Bilder 9cfc2d534 aus Stand 1a40ca5c4, Mac grün 212 Tests)
Gesamt: 1 Klarheit 8,0 · 2 Ästhetik 7,5 · 3 Handwerk 7,0 · 4 Eigenständigkeit 8,0 · 5 Durchgängigkeit 6,5 → Ø 7,4
Nur App-eigene Bildschirme: 1 8,5 · 2 8,0 · 3 7,5 · 4 8,5 · 5 7,5 → Ø 8,0
Q1 (Sicherheit) 3-ergebnis + 3-ergebnis-zutaten y≈330 vs. y≈395–480: Kopf sagt „4 Treffer“, Begründungszeilen gibt es nur für Kiwi und Schalenfrüchte; Erdnüsse/Sesam-Spur stehen nur als Fließtext unten (y≈750). → Je Treffer eine Zeile (Erdnüsse … Spur, Sesam … Spur), Anzahl Zeilen = Trefferzahl.
Q2 (Sicherheit) 4-produkte y≈475: „Hafer-Kekse · Kein Treffer“ ohne „keine Garantie“, grauer Minus-Kreis liest sich wie „neutral/ok“. → Zeile „Kein Treffer – keine Garantie“, Symbol wie im Bericht mit Wort, nicht nur Zeichen.
Q3 (Sicherheit) 3-ergebnis-mia-kein-treffer: geprüft, nicht grün, „keine Garantie“ in Überschrift, Hinweis bei y≈500, Ich-Warnung rot oben (y≈340) – in Ordnung. Mängel: Banner bricht „(2 / Treffer)“ um (y≈335–355) → kürzer „Ich: nicht geeignet · 2 Treffer“; Uhrzeit doppelt (Kopf 22:59 und Plakette y≈397) → Plakette nur „Gelesen für Mia“.
Q4 (Sicherheit) 3-ergebnis-zutaten y≈690: „Weitere Allergene im Produkt (3)“ zugeklappt kürzt eine Allergenliste. → Namen direkt in der Zeile zeigen (z. B. „Gluten, Milch, Soja“), Aufklappen nur für Details.
Q5 3-ergebnis-mia y≈485/635: Gelb-ocker gestrichelte Spur bei „Allergie“ – Farbe nach Schwere korrekt, aber Legende y≈445 zeigt Ocker, im Ich-Bericht rot: Legende ist je Person anders, ohne Erklärung. → Legende „rot = meiden, ocker = Warnung“ einmal fest erklären.
Q6 3-ergebnis-stelle-im-foto y≈200 und y≈405: Ausschnitt oben schneidet „Fruch…“ rechts ab; roter Rahmen im Foto überdeckt die Oberkante der Zeile „Kiwi, Himbeere)“. → Ausschnitt auf ganze Zeile, Rahmen 3–4 pt Innenabstand. Großer bordeauxroter Fotohintergrund wirkt wie Warnfläche → neutral dunkel.
Q7 2-pruefen y≈790–815: „Zuletzt geprüft“-Zeile von Menüleiste angeschnitten, rote Schrift halb sichtbar. → Abstand so, dass die erste Zeile ganz oder gar nicht sichtbar ist (Inhalt höher setzen oder Notfall-Karte kompakter).
Q8 4-produkte y≈380–720: Buchstaben-Kacheln (H, B, P, S, K) wirken generisch, Farbe ohne Bedeutung. → Ausschnitt des Fotos oder Beleg-Symbol im Küchenbeleg-Stil.
Q9 1-schutzplan y≈760–780: Schritt 3 hinter Verlauf abgeschnitten, Name „Schalenfrüchte (Nüsse)“ y≈305 vs. „Nüsse“ in Karte/Profil. → Liste kürzer oder scrollbar sichtbar machen; überall dieselbe Bezeichnung.
Q10 (Kern) 1-begruessung, 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: kühles Grau-Weiß statt Creme/Beleg der App; Bruch zwischen Fragebogen (grau) → Schutzplan (creme) → Zustimmung (grau). → Kern-Hintergrund/Karten aus Theme der App übernehmen.
Q11 (Kern) 1-fragebogen-staerke y≈325–555: Nummern 1/2/3 sehen aus wie Schritte, kein Auswahlkreis, kein Weiter-Knopf; Preis-Kleingedrucktes y≈800 steht mitten im Fragebogen. → Auswahlkreis rechts wie bei Allergenen, Preis erst auf Bezahlseite.
Q12 (Kern) 7-bezahlseite y≈490 und y≈650: „7 Tage gratis. Erste Abbuchung am 4. Januar 2027“ doppelt. → Einen der beiden Texte streichen. Nur Schild-Symbol, kein App-Bezug (Beleg/Zutatenliste) → Kopfbild im Küchenbeleg-Stil.
Q13 (Kern) bezahlseite-groesste-schrift y≈775–855: Knopfschrift wächst nicht mit, Plakette „Günstiger…“ vom Fußbereich halb verdeckt, Preise erst nach Scrollen. → Knopf mit Dynamic Type, Untertitel bei großer Schrift kürzen.
Q14 (Kern) 6-profil y≈349: „Käufe wiederherstellen“ ohne Symbol, Text springt gegenüber Zeilen mit Symbol nach links; Überschrift y≈143 mit großem Leerraum darüber. → Symbol ergänzen oder alle Zeilen auf eine Kante.
Q15 8-ergebnis-dunkel: Lachsrot auf Bordeaux y≈250–410 ausreichend lesbar; Ich-Wahlschalter hell auf dunkel gut. 8-karte-dunkel y≈840: schwarze Menüleiste gegen braunen Grund sichtbarer Bruch → Menüleiste im Dunkel-Braun.
Q16 5-karte / 5-karte-vollbild: klar, Spurenwarnung oben rot, Nüsse im Vollbild aufgeschlüsselt – gut. Sprach-Leiste y≈280 schneidet „Françai“ (gewollt), Karte y≈470 zeigt „Nüsse“ ohne Aufschlüsselung, Vollbild mit → in beiden gleich.
Für 9+ fehlt: Trefferzahl = Begründungszeilen (Q1), „keine Garantie“ auch in der Produktliste (Q2), Kern-Bildschirme im App-Theme (Q10), Fragebogen-Auswahl eindeutig (Q11), Foto-Ausschnitt sauber (Q6), Produktkacheln mit Eigenleben (Q8).

## Lauf 16 Design (29.12., frischer Prüfer, Bilder dce267af6 aus Stand 7b0b762de, Mac grün 222 Tests)
Gesamt (19 Bilder): 1 Klarheit 8,5 · 2 Ästhetik 8,0 · 3 Handwerk 7,5 · 4 Eigenständigkeit 8,5 · 5 Durchgängigkeit 7,0 → Schnitt 7,9
Nur App-eigen (Prüfen, Schutzplan, Begrüßung, 4× Bericht, Stelle, Produkte, 2× Karte, 2× dunkel): 8,5 · 8,5 · 7,5 · 9,0 · 8,0 → Schnitt 8,3
R1 (Sicherheit) 4-produkte y≈465 vs 3-ergebnis-mia-kein-treffer y≈335: „Hafer-Kekse“ für „Ich“ = „Kein Treffer – keine Garantie“, im Bericht aber „Ich: nicht geeignet, 2 Treffer“ (Haselnüsse 6 %). Zwei verschiedene Beispiel-Datensätze gleichen Namens (RootView.swift:144 ohne Nüsse, CheckResultView.swift:44-47 mit Haselnüssen). Ein Datensatz für beide Bilder, sonst wirkt die App widersprüchlich.
R2 (Sicherheit) 3-ergebnis-mia-kein-treffer y≈537-553: „Suchwörter: … Arachis“ ohne „…“ wirkt wie vollständige Liste, Molke/Laktose/Kasein fehlen (Süßmolkenpulver wird woanders als Milch erkannt). Beschriften als „Beispiele für Suchwörter:“ oder immer mit „… und N weitere“ + Link zur Liste.
R3 (Sicherheit) 2-pruefen y≈167: Chip „Erdnüsse (schwer) +3“ legt nahe, nur Erdnüsse seien schwer; Bericht bewertet Sesam ebenfalls „Spur · schwer“. Stärke als Personen-Merkmal zeigen („Schwere Allergie · 4 Allergene“).
R4 (Sicherheit, ok) 3-ergebnis/-mia/8-dunkel: Trefferzahl 4/4 bzw. 2/2 passt zu Chips und Begründungen; Farbe nach Schwere korrekt (Mia-Spur bernstein, Ich-Spur rot); „Kein Treffer“ schiefer, nie grün, „keine Garantie“ in der Überschrift. Bei Treffer-Berichten fehlt „keine Garantie“ im ersten Bildschirm – Fußzeile (y≈640 in -zutaten) um „Keine Garantie: Rezepturen ändern sich“ ergänzen.
R5 3-ergebnis-mia-kein-treffer y≈395-460: doppelt – „Gelesen für Mia“-Chip wiederholt Überschrift, „Gesucht und nicht gefunden: Milch, Eier, Erdnüsse“ wiederholt Anfang der Suchwörter und den Kopf „GESUCHT: MILCH, EIER, ERDNÜSSE“ (y≈605). Chip streichen, Zutaten-Kopf nur „ZUTATENLISTE“.
R6 3-ergebnis y≈504 Legende „● Vorsicht“ obwohl kein Bernstein-Treffer im Bild; nur verwendete Farben zeigen.
R7 3-ergebnis-stelle-im-foto y≈170-245: Fundstelle dreifach (Streifen mit rotem Rahmen, „Im Foto gelesen“-Text, Rahmen im Foto); Streifen-Rahmen links am Rand angeschnitten (x≈20). Streifen weg, Foto größer; y 640-900 leer → Foto füllen oder Begründung („Haselnüsse = Schalenfrüchte“) darunter.
R8 5-karte + 8-karte-dunkel y≈795-812: Aktionsknöpfe ragen halb unter die Menüleiste (nur Oberkante sichtbar). Abstand unter Karte verkleinern oder Knöpfe über die Karte/als feste Leiste.
R9 5-karte y≈625 vs 5-karte-vollbild y≈527: Kiwi in der kleinen Karte ohne „Außerdem:“, im Vollbild mit – gleiche Gliederung in beiden.
R10 1-fragebogen-allergene y≈741 (Kern): Erdnuss-Symbol sieht aus wie Virus/Keim – mehrdeutig; echte Erdnussschale verwenden.
R11 1-fragebogen-staerke y≈326/435/553 (Kern): Nummern 1-2-3 wirken wie Schritte, nicht wie Auswahl; keine Auswahl-Andeutung (Kreis/Haken). Leerraum y 620-790; Preis-Fußtext grau 12 pt, Kontrast knapp.
R12 (Kern) 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: kühles iOS-Grau + Systemschrift, App-Bildschirme warmes Papier + Mono-Beleg – Bruch im Ablauf (Fragebogen → Schutzplan). Papierton und Beleg-Kopf auf Kern-Bildschirme übertragen.
R13 (Kern) 7-bezahlseite y≈490 und y≈650: „7 Tage gratis. Erste Abbuchung am 4. Januar 2027“ zweimal; „Günstiger pro Monat“ ohne Zahl (2,50 € statt 4,99 €). Einmal nennen, Ersparnis beziffern.
R14 (Kern) bezahlseite-groesste-schrift y≈750-780: Plan-Karte vom Knopfbalken abgeschnitten, Preis 29,99 € nur im Knopf sichtbar; Untertitel kürzen/kleiner skalieren, damit erster Plan samt Preis über dem Knopf steht.
R15 (Kern) 6-profil y≈60-125 leerer Kopf; „Abo“ steht vor „Personen“ – für Allergie-App falsche Reihenfolge, Personen/Allergene nach oben.
R16 1-schutzplan y≈745-775: Schritt 3 vom Knopf überdeckt („…in zehn Sprachen ist“), kein Scroll-Hinweis; Schritte kürzer oder Knopf mit Verlauf + sichtbarem Rest.
R17 8-ergebnis-dunkel y≈828: „Fertig“ sandfarben, hell teal – Hauptknopf-Farbe pro Modus uneinheitlich; Rot-Tönung Kopf ok, Kontrast Chips/Strichel ausreichend.
R18 2-pruefen y≈805 / 4-produkte y≈735: „Erneut prüfen“ zweifach (Banner + Zeilenvermerk Sesam-Cracker); „?“-Symbol Pad Thai (y≈565) rot mehrdeutig – „möglich“ eigenes Strichel-Symbol wie im Bericht.
Für 9+: R1-R3 beheben (widerspruchsfreie Beispiele, ehrliche Suchwort-Angabe, Schwere je Person), Kern-Bildschirme im Papier-/Beleg-Stil (R12), Handwerk-Schnitte R7/R8/R14/R16 sauber, Doppelungen R5/R13 streichen.

## Lauf 17 Funktion (29.12., frischer Prüfer, Stand d17328364, Mac grün 231 Tests)
**Urteil:** Aus Funktionssicht einreichbar: ja, nach G1 und G2 (beide mittel, keine hohe Schwere). Kein Weg gefunden, der „Kein Treffer“ zeigt, obwohl ein Treffer oder etwas Unklares vorliegt. Geprüft: Urteil (Models.swift:457–480, alle 7 Sperren), Zeile in der Liste, Filter „Ohne Treffer“, Querverweis, Export. Einreichen bleibt Sache des Inhabers (Freigaberegel).
Ohne Befund: Verneinungen („ohne Milch“ und „frei von“ bleiben Treffer; bei „-frei“, „free“ und „non“ fällt nur das verneinte Wort weg; Zweifel hebt die Verneinung auf), Spuren gegenüber „möglich“, Pflicht zur englischen Fassung (`match_en`) bei fremden Sprachen, Rückfall auf die KI-Vermutung, Umstellung älterer Prüfungen, DemoProducts (Liste und Bericht gleich), personLine, showsHitGuarantee, showsReadNote, actionsPinned. Datenblatt und Proxy: Profil wird nicht gesendet. Übersetzungen OK (check_strings.py).

**G1** Detector.swift:816 (`haystacks`) und :1189 (`find`): Ein Trennstrich mitten im Allergen-Wort ergibt lokal keinen Fund: „Wei-zenmehl“, „Sel-lerie“ (Zeilenumbruch-Trennung) und „Erd-Nüsse“ (Python-Nachbau py34/l17_hyphen.py: KEIN FUND). Bei „Erd-Nüsse“ verbindet nur die Nüsse-Ausnahme „erdnuss“ die Wortteile (Schalenfrüchte: richtig nichts), die Erdnuss-Liste nicht. Abgefangen nur durch `match_en` oder die KI-Vermutung. Nach dem Berichtigen eines deutschen Etiketts (`match_en` fällt weg) bleibt nur noch die KI-Vermutung. Ungetestet. **mittel**. Vorschlag: zusätzlich die Fassung ohne Bindestriche je Abschnitt durchsuchen (wie `overrideSections`, :1174), nur Treffer hinzufügen, plus Tests.
**G2** Detector.swift:697 (Gruppe Fruktose): Es fehlen Isoglukose, Fruchtsüße, Apfel- und Birnensaft(-konzentrat), Dattelsirup und Trockenfrüchte. Folge: „Kein Treffer“ bei Fruktose-Unverträglichkeit für typische Etiketten. **mittel**. Vorschlag: Liste ergänzen, unsichere Wörter (Obstsaft) als „möglich“.
**G3** Models.swift:464: Das „unklar“ bei schlechter Lesung hängt allein an `list_readable` der KI. Es gibt keinen unscharfen Abgleich für Tippfehler oder Lesefehler („Weizn“, „Milsch“) und keine Plausibilitätsprüfung auf dem iPhone („…“, „?“, „[“ in Zutaten). Für eigene Einträge gibt es keinen KI-Rückfall. **niedrig** (match_en und KI-Vermutung decken die Hauptallergene ab). Vorschlag: solche Zeichen in Zutaten → „teilweise gelesen“.
**G4** Detector.swift:282 (Milch, `wordStart`): Englische Einwort-Zusammensetzungen „wholemilk“, „skimmilk“, „goatmilk“ ergeben lokal keinen Fund (Nachbau). **niedrig**. Vorschlag: „wholemilk“, „skimmilk“, „goatmilk“, „cowmilk“ unter `anywhere` aufnehmen.
**G5** CheckReport.swift:747 (`spotReason`, Lauf 17): Der Treffer wird schon über seine Zutat (`source`) erkannt, auch wenn das Wort zu einem anderen Treffer gehört. Bei „Vollmilchschokolade (Zucker, Haselnüsse)“ zeigt das Tippen auf „Haselnüsse“ „Treffer für Milch: enthalten“. In der Übersetzungsansicht ist der Begriff die ganze Zutat (LabelMarks.swift:61), dann gewinnt immer der erste Treffer. **niedrig**. Vorschlag: erst über das Wort (`term`) über alle Treffer suchen, die Zutat nur als Rückfall, mehrere Treffer nennen.
**G6** LabelMarks.swift:87/126 (`originalTraceTerm`): In einem übersetzten Spurensatz bekommt jedes Wort den ersten Originalbegriff gleicher Stufe. Bei „Sesam und Erdnüsse“ zeigt das Tippen auf Erdnüsse die Stelle und die Begründung von Sesam. **niedrig**.
**G7** CheckReport.swift:320 (`searchedGroups`) und `SearchedWordsView` (Lauf 17): Der Text verspricht „alle Suchwörter, nichts gekürzt“. Es fehlen `AllergenTable.foreign`, `unsure` (Lecithin, Eiweiß, Pesto, Brühen), `unsureExact` und `overrides`. Die Laktose-Gruppe zeigt die Milch-Wörter nicht, die mitzählen. „… und N weitere“ ist zu klein. **niedrig** (zeigt zu wenig, nicht zu viel). Vorschlag: `combined` plus `unsure` (mit Vermerk „möglich“) anzeigen.
**G8** RootView.swift:144: Das Beispiel „Hafer-Kekse“ steht auf der Merkliste von „Ich“. Seit Lauf 17 ist es mit Haselnüssen und Sesam-Spur „Ich: nicht geeignet“ (APP.md:36 nennt die Merkliste „passt für mich“). Allgemein gibt es keinen Hinweis beim Merken oder in der Merkliste, wenn das Produkt jetzt einen Treffer hat. **niedrig**.
**G9** CheckReport.swift:1124 (`CrossCheck.flagged`): Der Hinweis auf andere Personen erscheint nur bei „Kein Treffer“. Ist die gewählte Person gelb (Spur oder unklar), fehlt „Mia: nicht geeignet“. **niedrig**. Vorschlag: rote Personen immer zeigen.
**G10** Household.swift:29 (`extras`): Ist eine Person nicht lesbar (unbekannte Allergen-Kennung oder Stärke), verschwinden alle weiteren Personen. Das nächste Speichern überschreibt sie. **niedrig**. Vorschlag: jede Person einzeln einlesen.
**G11** Allergens.swift:213: `AllergyProfile.context` (Profil als Text für die KI) wird nicht genutzt und ist eine Datenschutz-Falle → entfernen. APP.md:75 nennt „bis zu 3“ Fotos, gebaut sind höchstens 2 (Recipe.swift:137). APP.md:79 nennt „Tagesgrenze“, eingestellt sind 30 pro Minute (proxy/wrangler.toml:41). **niedrig**, nur Doku.
Kern: keiner betroffen. Steuerung: G2 (Umfang der Fruktose-Gruppe) ist ein Gesundheits-Inhalt → mit der Messlatte abstimmen. Inhaber: keine Entscheidung nötig.

## Lauf 17 Design (29.12., frischer Prüfer, Bilder 75a176dc2 aus Stand d17328364, Mac grün 231 Tests)
Gesamt (1 Klarheit / 2 Ästhetik / 3 Handwerk / 4 Eigenständigkeit / 5 Kern+Durchgängigkeit): 8,5 / 8 / 7,5 / 8,5 / 7 – Mittel 7,9
Nur App-eigene Bildschirme: 8,5 / 8,5 / 8 / 9 / 8 – Mittel 8,4
Sicherheitsprüfung Ergebnisbilder bestanden: Trefferzahl = Kärtchen = Begründungen (Ich 4/4/4, Mia 2/2/2), „Kein Treffer“ schiefergrau mit „keine Garantie“, Farbe nach Schwere (Erdnüsse Spur rot bei Ich-schwer, bernstein bei Mia). Mängel stecken in Liste, Ausschnitt und Kern.
T1 (Sicherheit) 4-produkte y375–490 + 2-pruefen y755: „Knusper-Müsli: enthalten: Kiwi, Nüsse“, aber der Bericht hat 4 Treffer (+ Erdnüsse, Sesam Spur); „Hafer-Kekse: enthalten: Nüsse“, aber 2 Treffer (+ Sesam Spur). ShieldView.swift `line()` lässt die Spuren weg, sobald etwas „enthalten“ ist; `names()` kürzt mit prefix(3) ohne „+n“. Vorschlag: zweite Zeile „Spuren: Erdnüsse, Sesam“ oder Anhang „+2 Spuren“, kein Kürzen ohne „+n“.
T2 (Sicherheit) 3-ergebnis-stelle-im-foto y585: „Haselnüsse (8 %), Fruchtmischung (Erdbeere,“ bricht mitten im Satz ab, ohne Zeichen für die Kürzung. Vorschlag: „…“ vorne und hinten oder die ganze Zeile zeigen. Leere Fläche y640–900: dort Begründung + „Gelesenen Text berichtigen“ zeigen.
T3 (Sicherheit) 3-ergebnis-mia-kein-treffer y315–355: im Kasten „Ich: nicht geeignet · 2 Treffer“ stehen keine Namen. Vorschlag: „Nüsse · Sesam (Spur)“ direkt in den Kasten.
T4 (Sicherheit) 4-produkte + 2-pruefen: in Listen fehlt „keine Garantie“ / „Rezepturen ändern sich“ (nur im Bericht). Vorschlag: eine Fußzeile unter der Liste, klein, aber dauerhaft sichtbar.
T5 3-ergebnis-mia y362: Kärtchen „Erdnüsse Spur“ in Bernstein auf Rosa, geringer Kontrast (geschätzt < 4,5:1). Vorschlag: dunkleres Bernstein (amberInk ~#7A5200) oder weißen Grund im Kärtchen.
T6 3-ergebnis y210 / -mia / dunkel: „0:57“ im Belegkopf ist unklar (Uhrzeit? Dauer?). Vorschlag: Datum + Uhrzeit „29.12. · 09:41“ oder weglassen. Stern oben rechts (y87): Bedeutung unklar (merken? bewerten?), Vorschlag: Lesezeichen-Symbol oder Beschriftung „Merken“.
T7 3-ergebnis y87 + y828: „Schließen“ oben und „Fertig“ unten machen dasselbe (doppelt). Bei Stelle-im-Foto steht „Schließen“ rechts, im Bericht links. Vorschlag: im Bericht nur „Fertig“, Schließen einheitlich auf einer Seite.
T8 3-ergebnis y778 / -mia-kein-treffer y790 / 8-ergebnis-dunkel y778: Zeilen der Begründung verblassen hinter „Fertig“ und sind halb lesbar. Vorschlag: Hinweis „Begründung ↓“ oder Verlauf erst unterhalb der letzten ganzen Zeile.
T9 5-karte + 8-karte-dunkel y800: die Knöpfe unter der Karte sind von der Menüleiste angeschnitten (nur Oberkante sichtbar). Vorschlag: Platz unten freilassen oder die Knöpfe über die Karte setzen.
T10 5-karte y625 vs 5-karte-vollbild y530: Kiwi steht in der Vorschau gleichrangig, im Vollbild unter „Außerdem:“. Vorschlag: in beiden Fassungen gleich aufbauen.
T11 2-pruefen y145 x395: angeschnittener dritter Personen-Chip wirkt wie ein Pixelfehler. Vorschlag: mindestens 30 pt zeigen oder als „+“-Chip „Person hinzufügen“. y812: Strich über dem aktiven Reiter liegt auf der Listenzeile „Hafer-Kekse“.
T12 4-produkte y103 x370: Filter-Symbol ≡ sieht aus wie ein Menü. Vorschlag: Symbol für Filter/Sortieren (line.3.horizontal.decrease).
T13 (Kern) 1-begruessung, 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: grau-weißer Systemgrund, App und Schutzplan dagegen warmes Beige → Bruch beim Übergang Fragebogen → Schutzplan und Prüfen → Profil. Vorschlag: Theme-Grund (Beige) im Kern durchreichen.
T14 (Kern) 1-fragebogen-staerke y325–555: Ziffern 1–3 sehen aus wie Schritte, nicht wie Auswahl. Weiter-Knopf fehlt. Fußtext y800–845 grau 11 pt, geringer Kontrast. Vorschlag: Auswahlkreis wie bei den Allergenen, Fußtext dunkler.
T15 (Kern) 1-fragebogen-allergene y778/787: letzte Karte stößt an den Weiter-Knopf, kein Zeichen, dass 9 weitere folgen. Vorschlag: Verlauf + „9 weitere ↓“.
T16 (Kern) 7-bezahlseite y490 + y648: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ steht zweimal. Hinweis zur Erinnerung y535–560 wird vom festen Fußteil angeschnitten. Abzeichen „Günstiger pro Monat“ ohne Zahl, Vorschlag „2,50 €/Monat · 50 % gespart“.
T17 (Kern) bezahlseite-groesste-schrift y700–780: Preis und Tarif sind im ersten Bild nicht sichtbar, das Abzeichen „Günstiger“ ist am festen Fußteil abgeschnitten. Vorschlag: Untertitel bei großer Schrift kürzen, Tarif-Karten umbrechen.
T18 (Kern) 6-profil y60–125: oben mehr Leerraum als bei Produkte/Karte, die Überschrift springt beim Reiterwechsel. Vorschlag: gleiche Kopfhöhe wie die App-Reiter.
T19 1-schutzplan y80: Fortschritt „3 Striche ✓ Fragebogen fertig“, davor „1/2/3 von 3“: zwei Zählweisen. Vorschlag: eine Darstellung.
Für 9+ fehlt: Listen zeigen alle Treffer samt Spuren und keine Garantie (T1, T4). Gekürzte Stellen sind gekennzeichnet (T2). Kern-Bildschirme in Beige wie die App (T13). Saubere Unterkanten bei Karte, Bericht und großer Schrift (T8, T9, T17). Doppelte Angaben auf der Bezahlseite weg (T16).

## Lauf 19 Design (29.12., frischer Prüfer, Bilder 86f0f797a aus Stand 0e9223b30, Mac grün 253 Tests)
Gesamt: 1 Klarheit 8 · 2 Ästhetik 7,5 · 3 Handwerk 7 · 4 Eigenständigkeit 8 · 5 Kern/Durchgängigkeit 6,5 → Ø 7,4
Nur App-eigene Bildschirme: 1 8,5 · 2 8 · 3 7,5 · 4 8,5 · 5 7,5 → Ø 8,0
Sicherheit geprüft: Kein Treffer grau-blau mit „keine Garantie“ im Titel (nicht grün); „Keine Garantie“ auf Prüfen y710, Produkte y360, Bericht y438; Trefferzahl Ich 4 = 4 Abzeichen = 4 Begründungen = Liste (Prüfen/Produkte), Mia 2 = 2, Hafer-Kekse 2 im Bericht = Produkte; Spur für Mia gelb (Vorsicht), für Ich rot (schwer) – nach Schwere korrekt. Kein harter Sicherheitsverstoß.
U1 3-ergebnis-mia-kein-treffer y318–405 (Sicherheit): Rote „Ich: nicht geeignet“-Karte steckt in Mias neutraler Kopfkarte und ist lauter als Mias Titel; wer kurz hinsieht, ordnet Rot/Grau falsch zu. Vorschlag: Hinweis auf andere Person aus der Kopfkarte lösen, als eigene Zeile unter der Karte („Für Ich: nicht geeignet ›“) mit Personenbild links, nicht verschachtelt.
U2 4-produkte y585–690 (Sicherheit): Drei Symbole ✕ / ? / ⚠ alle in derselben Rotstufe – Unterschied enthalten/möglich/Spur nur am Symbol, ? und ⚠ mehrdeutig. Vorschlag: Symbol-Legende einmal über der Liste (wie im Bericht y512) oder Wort statt Symbol in Abzeichenform („möglich“, „Spur“).
U3 3-ergebnis y363/485 + stelle-im-foto y113: Ein Treffer heißt „Nüsse“ (Abzeichen), „Schalenfrüchte (Nüsse)“ (Begründung), „Haselnüsse“ (Blatt-Titel). Vorschlag: überall „Nüsse (Haselnüsse)“ – Gruppe + gefundenes Wort.
U4 3-ergebnis-stelle-im-foto y278–297, y400–540: Rahmen markiert die ganze Zeile statt nur „Haselnüsse“; darunter ~140 px leeres Schwarz, unter y690 leere Fläche. Vorschlag: Rahmen auf Wortbreite, Foto auf Inhalt zuschneiden, Begründungszeile größer nach oben.
U5 5-karte y462: Restaurantkarte zeigt als Namen „Ich“ – für Personal sinnlos. Vorschlag: Vorname aus Profil oder Namenszeile weglassen (Vollbild zeigt zu Recht keinen Namen).
U6 1-fragebogen-allergene y700–790 (Kern): Nur 5 von 14 Allergenen sichtbar, Liste läuft ohne Hinweis unter den Weiter-Knopf (Abstand Karte–Knopf ~8 px). Vorschlag: Ausblend-Verlauf über dem Knopf + „14 Allergene, weiter scrollen“; Knopf-Abstand 16 px.
U7 2-pruefen y145–175: Personen-Chip „Mi… / Mil…“ hart angeschnitten am Rand. Vorschlag: Chips kleiner, damit zwei ganz passen, oder rechter Rand-Verlauf.
U8 5-karte y280, 5-karte-vollbild y831, 8-karte-dunkel y280: Sprachwahl „Françai“ hart abgeschnitten. Vorschlag: Verlauf am rechten Rand oder nur „Alle 10“ + aktuelle Sprache zeigen.
U9 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite (Kern): kühles Grau-Weiß, App sonst warmes Creme/Beleg – Bruch nach Schutzplan und beim Wechsel in Profil. Vorschlag: Kern-Hintergrund und Kartenfarbe aus dem App-Thema übernehmen.
U10 1-fragebogen-staerke y620–790 (Kern): ~170 px Leere, kein Weiter-Knopf, unklar ob Tippen sofort weiterführt; Preistext 11 pt grau. Vorschlag: Auswahl markieren + Weiter-Knopf wie Schritt 2, Preiszeile kontrastreicher.
U11 1-schutzplan y80: „3 von 3 ✓“ links statt mittig wie Schritte 1–3; y300 „Nüsse heißt alle Schalenfrüchte“ holprig. Vorschlag: Fortschritt mittig; „Nüsse = alle Schalenfrüchte: …“.
U12 7-bezahlseite y490 + y650 (Kern): „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt. Vorschlag: obere Zeile streichen, Erinnerungs-Zeile behalten. Haken-Schild y128 wirkt in Allergie-App wie Freigabe – neutrales Symbol.
U13 bezahlseite-groesste-schrift y700–780 (Kern): Tarif-Karten und Preise erst nach Scrollen, „Günstiger“ vom Knopfbalken abgeschnitten; Knopftext wächst nicht mit. Vorschlag: Untertitel bei großer Schrift kürzen, Tarifkarten vor Untertitel, Knopftext mitskalieren.
U14 8-ergebnis-dunkel y780 + 3-ergebnis-mia-kein-treffer y630–740: Begründungs-Bezeichner „Kiwi“ grau auf dunkel knapp lesbar; violette Randlinie links an der Zutatenliste ohne Bedeutung. Vorschlag: Bezeichner heller (≥4,5:1), Linie weglassen oder erklären.
U15 6-profil y60–125 (Kern): ~65 px Leerraum über „Profil“, Titel größer/anders als „Produkte“/„Karte“. Vorschlag: Titelstil und Abstand der App-Reiter übernehmen.
Für 9+ fehlt: Kern-Bildschirme im warmen App-Thema (U9/U15), keine hart abgeschnittenen Chips/Listen (U6–U8), eindeutige Symbol- und Namensführung bei Treffern (U2/U3), Mehrpersonen-Hinweis entschachtelt (U1), Foto-Stelle wortgenau (U4).

## Lauf 20 Design (29.12., frischer Prüfer, Bilder c51cf6f84 aus Stand 08390a85c, Mac grün 261 Tests)
Gesamt (1 Eindruck / 2 Ästhetik / 3 Handwerk / 4 Eigenständigkeit / 5 Durchgängigkeit): 8,0 / 7,5 / 7,0 / 8,0 / 7,0 – Mittel 7,5
Nur App-eigene Bildschirme: 8,5 / 8,0 / 7,5 / 8,5 / 8,0 – Mittel 8,1
Sicherheit geprüft (3-ergebnis, -zutaten, -mia, -mia-kein-treffer, 4-produkte, 2-pruefen, 8-ergebnis-dunkel): keine grüne Freigabe; „Kein Treffer“ neutral blaugrau mit Info-Symbol und „keine Garantie“ im Titel; „Keine Garantie“ in Bericht, Prüfen-Liste und Produkte sichtbar; Ich/Müsli 4 Treffer = 4 Chips = 4 Begründungen = Liste (Kiwi, Nüsse, Erdnüsse, Sesam); Mia/Müsli 2 = 2; Ich/Hafer-Kekse 2 Treffer in Kein-Treffer-Bild = Produkte-Liste; Farbe folgt Schwere (Ich schwer: Spur rot, Mia: Spur gelb). Kein harter Verstoß.
W1 (Sicherheit) 3-ergebnis-zutaten y≈420–575: Chip heißt „Spur“, Begründung „Spur · schwer“, Zutatenliste markiert „Haselnüsse“, Chip „Nüsse“. Vorschlag: überall dieselbe Bezeichnung „Nüsse (Haselnüsse) · Spur, schwer“ in Chip und Zeile.
W2 (Sicherheit) 3-ergebnis-stelle-im-foto y≈220–240: weißer Kasten deckt Text rechts neben dem roten Rahmen ab („(8 %), Fruchtmischung …“), wirkt wie Fehlmarkierung; Kiwi im selben Ausschnitt ungekennzeichnet. Vorschlag: nur der rote Rahmen, Rest abdunkeln; weitere Treffer im Ausschnitt dünn mitmarkieren.
W3 3-ergebnis-stelle-im-foto y≈460–900: Blatt zur Hälfte leer. Vorschlag: mittlere Höhe (halbes Blatt) oder Begründung/Quelle/„Text berichtigen“ hier zeigen.
W4 4-produkte y≈355–405: Erklärzeile dreizeilig, 5 Symbole + 2 Farben + Hinweis in Grau 12 pt – überladen, schwer lesbar. Vorschlag: „Keine Garantie“ als eigene Zeile behalten, Legende hinter ein (i) bzw. einmalig einblenden.
W5 4-produkte/2-pruefen y≈480/770: Spur-Symbol (gepunkteter Kreis) wirkt wie Sonne/Zahnrad, mehrdeutig. Vorschlag: gestrichelter Kreis oder Tropfen-Symbol passend zur gestrichelten Unterstreichung.
W6 4-produkte y≈430–800: alle Vorschaubilder identisch (Beleg-Symbol), Produkte nicht unterscheidbar. Vorschlag: Ausschnitt des eigenen Fotos als Vorschaubild, Plakette bleibt.
W7 2-pruefen y≈150: roter Punkt hinter „Ich“ ohne Bedeutung (Warnung? ungelesen?); Auswahl-Stil weiß-umrandet, auf 3-ergebnis/4-produkte/5-karte schwarz gefüllt. Vorschlag: einheitlich schwarz gefüllt, Punkt streichen oder erklären.
W8 2-pruefen y≈805: Eintrag „Hafer-Kekse“ halb unter der Menüleiste abgeschnitten, Titel wirkt wie „Hafer-Kokos“. Vorschlag: Liste so kürzen, dass nur ganze Einträge plus „Alle zeigen“ sichtbar sind.
W9 5-karte y≈500 und 5-karte-vollbild y≈320: „Erdnüsse“ ohne Unterzeile neben „Nüsse“ mit Aufzählung – Verwechslungsgefahr für Kellner. Vorschlag: Zeile „auch Erdnussöl, -butter, Arachis“ ergänzen.
W10 (Kern) 1-fragebogen-allergene, -staerke, 3-zustimmung, 6-profil, 7-bezahlseite: kühles Lila-Grau statt Küchenbeleg-Beige; Bruch beim Wechsel zu 1-schutzplan/2-pruefen. Vorschlag: Hintergrund und Karten aus App-Theme übernehmen.
W11 (Kern) 1-fragebogen-staerke y≈800–845: Preistext 11 pt hellgrau mitten im Fragebogen, kein Weiter-Knopf, Auswahl nicht erkennbar. Vorschlag: Preis auf Bezahlseite, Hinweis „Antippen zum Fortfahren“.
W12 (Kern) 7-bezahlseite y≈490 und y≈650: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt. Vorschlag: obere Zeile streichen, Erinnerungszeile behalten.
W13 (Kern) bezahlseite-groesste-schrift y≈760–780: „Günstiger…“-Plakette unter der Knopfleiste abgeschnitten, Preis erst nach Scrollen; Knopftext wächst nicht mit, Schließen-X übergroß. Vorschlag: Untertitel ab Größe XXL kürzen, Preis über die Falz, Knopf mit Schrift skalieren.
W14 (Kern) 6-profil y≈60–120: leerer Kopfbereich, Standard-iOS-Liste ohne Markenbezug. Vorschlag: Personen-Abschnitt nach oben, Abo nach unten, App-Karten-Stil.
W15 8-ergebnis-dunkel/8-karte-dunkel: Kontrast gut; heller Beleg im Dunkeln auf 8-karte-dunkel ohne Rand-Schatten wirkt hart. Vorschlag: feiner Rand/Schatten.
Für 9+: Kern-Bildschirme (Fragebogen, Zustimmung, Bezahlseite, Profil) im Küchenbeleg-Stil, einheitliche Benennung Chip = Zeile = Foto-Markierung, eigene Produktfotos statt Einheitssymbol, entschlackte Listen-Legende, Fotoausschnitt ohne Fehlkasten, Bezahlseite bei größter Schrift ohne Abschneiden.
Hinweis (Bauer): App-Noten seit L14 8,0–8,4 (7 Läufe). Jeder Lauf behebt die genannten Punkte, neue Prüfer finden neue Kleinigkeiten, teils durch Zusätze des Vorlaufs (z. B. Legende W4 aus Lauf 20). Lauf 21 deshalb mit Vorgabe „vereinfachen statt hinzufügen“. Haupt-Abzug bleibt Kern (Meldung 29.12.).

## Lauf 21 Design (30.12., frischer Prüfer, Bilder dd4d519f4 aus Stand 3213f9f1f, Mac grün 271 Tests)
Gesamt (1 Klarheit / 2 Ästhetik / 3 Handwerk / 4 Eigenständigkeit / 5 Durchgängigkeit): 8,5 / 8 / 7,5 / 8 / 7 – Schnitt 7,8
Nur App-eigene Bildschirme: 9 / 8,5 / 8 / 8,5 / 8,5 – Schnitt 8,5
Sicherheit geprüft, eingehalten: Kein Treffer blaugrau, nicht grün, „keine Garantie“ im Titel; Trefferzahl 4 = 4 Chips = 4 Begründungen (Ich), 2 = 2 = 2 (Mia); Müsli und Hafer-Kekse gleich in Prüfen, Produkte, Bericht und Personen-Karte; „Nüsse“ heißt überall „Nüsse“ (mit „gefunden als Haselnüsse“); Spur rot bei schwerer Allergie, gelb bei Mia; Kürzung im Foto-Auszug mit „…“ gekennzeichnet.
Y1 4-produkte y≈600 (Sicherheit): Pad Thai „möglich: Erdnüsse“ hat ein drittes Symbol (rote Raute mit ?), das in keiner Legende steht; im Bericht gilt „Spur oder möglich“ = gestrichelter Kreis. Vorschlag: gleiches gestricheltes Symbol wie „Spuren“, Wort „möglich“ reicht zur Unterscheidung.
Y2 2-pruefen/4-produkte/5-karte Menüleiste y≈832 (Sicherheit, Kern): Tab „Prüfen“ zeigt Schild mit Häkchen, ebenso Bezahlseite y≈128 und Zustimmung y≈162 – Häkchen liest sich als Freigabe. Vorschlag: Lupe oder Beleg-Symbol ohne Haken für Spurenfrei.
Y3 3-ergebnis-stelle-im-foto y≈470–790 (Sicherheit): Fundstellen-Blatt ohne „keine Garantie“, unten ≈70 px leer. Vorschlag: Hinweiszeile unter dem Auszug in den freien Platz.
Y4 3-ergebnis-mia y≈785 und 3-ergebnis-mia-kein-treffer y≈780: Begründungszeile „Erdnüsse … Spur“ bzw. Trennlinie wird von der Fertig-Leiste mitten in der Schrift hart abgeschnitten. Vorschlag: Verlauf (≈24 px) über der Leiste oder unteren Innenabstand so, dass beim Öffnen eine ganze Zeile endet.
Y5 3-ergebnis-mia-kein-treffer y≈545–610: Personen-Karte bricht „Spuren:“ / „Sesam“ auf zwei Zeilen um, Treffer-Zeile wirkt gedrängt. Vorschlag: „enthalten: Nüsse“ und „Spuren: Sesam“ je eigene Zeile, gleiche Symbole wie in Produkte (✕ / gestrichelter Kreis).
Y6 3-ergebnis-mia-kein-treffer y≈440–470: „… und 280 weitere“ in kleiner, blasser Schrift auf Blaugrau, Kontrast knapp. Vorschlag: Schrift eine Stufe dunkler, Verweis als eigene Zeile mit Pfeil.
Y7 4-produkte y≈390–750: Zusatzzeile uneinheitlich (Müsli „7× geprüft · zuletzt …“, Sesam-Cracker „vor über drei Monaten“, Rest nichts). Vorschlag: jede Zeile mit Datum der letzten Prüfung in gleicher Form.
Y8 4-produkte y≈85–120: Großtitel plus zwei Pillen („Neu prüfen“, „Filter“) auf einer Zeile, Titel und Knöpfe stoßen fast an. Vorschlag: Filter als Symbol neben die Suche, „Neu prüfen“ allein rechts.
Y9 1-begruessung, 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite (Kern): kühles Grauweiß und System-Schrift, ab Schutzplan warmes Beige mit Beleg-Schrift – sichtbarer Bruch. Vorschlag: Kern-Farbfläche und Überschrift-Schrift aus dem App-Thema übernehmen (Beige, Beleg-Kante).
Y10 1-fragebogen-allergene y≈700–790 (Kern): 5 von 14 Allergenen sichtbar, letzte Karte stößt an „Weiter“ (≈9 px), kein Hinweis auf mehr. Vorschlag: Verlauf über dem Knopf und „14 Allergene – scrollen“ bzw. halbe Karte anschneiden.
Y11 1-fragebogen-staerke y≈280–610 (Kern): drei Stufen ohne Auswahlzustand und ohne Weiter-Knopf; Fußtext y≈800–845 grau, klein, kontrastarm. Vorschlag: Auswahlring wie im Allergen-Schritt, Fußtext dunkler.
Y12 6-profil y≈190–490 (Kern): „Abo“ steht vor „Personen“; großer Leerraum über dem Titel (y≈60–125). Vorschlag: Personen und Allergien zuerst, Abo nach unten.
Y13 7-bezahlseite y≈490 und y≈655 (Kern): „Erste Abbuchung am 5. Januar 2027“ doppelt; Links y≈720–835 weit gestreut. Vorschlag: einmal unter dem Knopf, Links in einer Zeile.
Y14 bezahlseite-groesste-schrift y≈128 und y≈770 (Kern): Schild bleibt winzig neben riesiger Schrift, Preis nur im Knopf, „Günstiger“-Pille angeschnitten. Vorschlag: Untertitel bei großer Schrift kürzen, Preis direkt unter „Jährlich“.
Y15 8-karte-dunkel y≈810–900: Menüleiste reines Schwarz gegen braunen Grund, Karte bleibt hellcreme (gewollt, aber blendet). Vorschlag: Leiste im Braunton, Karte leicht abgedunkeltes Creme.
Y16 5-karte y≈320–377: „Teilen“ ≈4 px niedriger als „Vorzeigen“; rosa Kasten y≈805 nur angeschnitten. Vorschlag: gleiche Höhe, Kasten-Rand erst unterhalb des sichtbaren Bereichs.
Für 9+: Kern-Bildschirme ins Beleg-Thema holen (Y9), Häkchen-Schild ersetzen (Y2), ein einheitliches Symbol für „möglich“ (Y1), keine hart abgeschnittenen Zeilen über der Fertig-Leiste (Y4), Profil nach Personen ordnen (Y12).
Hinweis (Bauer): Erster Lauf mit Vorgabe „vereinfachen“ (Legende, Vorschaubilder, Abdunklung, doppelte Personenanzeige entfernt): App-Noten von Ø 8,1 auf 8,5, erste 9 (Klarheit).

## Lauf 22 Design (30.12., frischer Prüfer, Bilder 42adf76e3 aus Stand eba12e863, Mac grün 280 Tests)
Gesamt: 1 Klarheit 8,0 · 2 Ästhetik 7,5 · 3 Handwerk 7,5 · 4 Eigenständigkeit 8,0 · 5 Kern/Durchgängigkeit 6,5 → Ø 7,5
Nur App-eigene Bildschirme: 1 8,5 · 2 8,0 · 3 8,0 · 4 8,5 · 5 8,0 → Ø 8,2
Sicherheit geprüft (2-pruefen, 3-ergebnis*, 4-produkte, 8-dunkel): Knusper-Müsli überall 4 Treffer (Kiwi, Nüsse enthalten; Erdnüsse, Sesam Spur), Hafer-Kekse überall 2 (Nüsse/Sesam), „Kein Treffer“ blaugrau, nicht grün, „keine Garantie“ in Bericht, Liste, Fundstelle vorhanden, Kürzung im Fundstellen-Blatt mit „…“ gekennzeichnet, Mia-Spur orange (Vorsicht) und Ich-Spur rot (schwer) folgerichtig. Kein Verstoß gegen die Pflichtregeln gefunden.
Z1 3-ergebnis-mia-kein-treffer y≈265 und alle „Keine Garantie“-Zeilen: dasselbe ⓘ steht für den Status „Kein Treffer“ und für Hinweiszeilen → Zeichen je Stufe nicht eindeutig (Sicherheit). Vorschlag: eigenes Status-Zeichen für „Kein Treffer“ (z. B. Lupe mit Strich/leerer Kreis), ⓘ nur für Hinweise.
Z2 4-produkte y≈638: „möglich: Erdnüsse“ (Pad Thai) und „Spuren: …“ tragen dasselbe gestrichelte Zeichen; dritter Begriff neben „enthalten/Spur“ (Sicherheit). Vorschlag: „möglich“ in „Spur/möglich“ vereinheitlichen wie in der Legende oder eigenes Zeichen; Gericht (Pad Thai) als Gericht kennzeichnen (Besteck-Symbol), nicht als Packung.
Z3 4-produkte: Liste zeigt kein einziges Produkt ohne Treffer; Leerzustand/Kein-Treffer-Zeile in der Liste nicht belegt (Sicherheit). Vorschlag: Bild mit Kein-Treffer-Zeile (blaugrau, „kein Treffer – keine Garantie“) nachliefern.
Z4 3-ergebnis-zutaten y≈418–566: Treffernamen in der Begründungsliste in kleiner Schreibmaschinenschrift, in den Kärtchen oben fett serifenlos – gleicher Treffer, zwei Schriftbilder. Vorschlag: Namen in der Begründung in derselben fetten Schrift wie die Kärtchen.
Z5 3-ergebnis-stelle-im-foto y≈87: Stern ohne Kreis-Hintergrund, in 3-ergebnis mit weißem Kreis; Kreis ragt in 3-ergebnis über die Titelleiste (y≈65–110). Vorschlag: einheitliche 44-pt-Schaltfläche innerhalb der Leiste.
Z6 3-ergebnis-zutaten y≈775 / 3-ergebnis-mia y≈785: „Weitere Allergene im Produkt (3)“ bzw. „Erdnüsse … Spur“ halb unter der Fertig-Leiste, ohne Verlauf. Vorschlag: weicher Verlauf über dem Fertig-Feld oder unteren Innenabstand ≥ Höhe der Leiste.
Z7 2-pruefen y≈208: „FÜR: ICH“ doppelt zur Personenwahl darüber (y≈145). Vorschlag: streichen oder durch Profilbild ersetzen; „Zuletzt geprüft“ (y≈720) fehlt Datum – wie in Produkte ergänzen.
Z8 2-pruefen/4-produkte/5-karte y≈812: Menüleiste reinweiß auf beigem Grund, harte Kante (Kern). Vorschlag: Leiste im App-Grundton bzw. Material mit Haarlinie.
Z9 1-begruessung, 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: kühler Grau-Lila-Grund (#F2F2F7) gegen warmes Beige der App ab 1-schutzplan – Bruch im Markengefühl genau am Übergang (Kern). Vorschlag: Theme-Hintergrund des Kerns auf App-Grundton setzen; Karten cremeweiß statt reinweiß.
Z10 1-fragebogen-allergene y≈700–780: nur 5 von 14 Allergenen sichtbar, letzte Karte stößt an „Weiter“, kein Hinweis auf mehr (Kern). Vorschlag: Verlauf + „9 weitere“ oder zweispaltig kompakte Liste.
Z11 1-fragebogen-staerke y≈300–610: keine Auswahl, kein Weiter-Knopf – unklar, ob Tippen sofort weitergeht; Preiszeile y≈800–845 in ~11 pt Hellgrau, schwacher Kontrast (Kern). Vorschlag: sichtbarer Weiter-Knopf wie auf 2 von 3, Preiszeile ≥13 pt, dunkleres Grau.
Z12 1-schutzplan y≈80: „3 von 3 ✓ Fragebogen fertig“ linksbündig, vorher Schrittanzeige mittig. Vorschlag: gleiche Position/Gestaltung wie Fragebogen-Kopf.
Z13 7-bezahlseite y≈490 und y≈648: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt; Erinnerungszeile y≈555 klebt an der Kante der unteren Tafel; Fußlinks y≈720–835 mit übergroßem Abstand (Kern). Vorschlag: obere Zeile streichen, Tafel-Oberkante mit Schatten/Abstand, Links in eine Zeile.
Z14 bezahlseite-groesste-schrift y≈760: „Günstiger …“-Abzeichen von der unteren Tafel abgeschnitten; Knopfschrift wächst nicht mit, Preis/Plan erst nach Rollen (Kern). Vorschlag: Untertitel bei großer Schrift kürzen, Abzeichen umbrechen, Knopftext mit Schriftgröße skalieren.
Z15 6-profil y≈755: „Zum Löschen nach links wischen“ – versteckte Geste als einziger Weg (Kern). Vorschlag: Bearbeiten-Knopf bzw. Löschen in der Personen-Detailseite.
Z16 8-karte-dunkel y≈405–810: Karte bleibt cremeweiß auf Schwarz, blendet; Kopfzeile Vollbild (5-karte-vollbild y≈95) nennt nicht, wessen Karte. Vorschlag: im Dunkelmodus leicht gedämpftes Creme mit Rand; im Vollbild Name/Profilbild zeigen.
Z17 5-karte y≈805: rosa Warnfeld nur als Streifen unter der Menüleiste angeschnitten. Vorschlag: Warnung (schwere Allergie) oben in die Karte ziehen, wie im Vollbild.
Für 9+: einheitlicher warmer Grund in Kern-Bildschirmen (Z8, Z9), eindeutige Status-Zeichen und Begriffe (Z1, Z2), belegter Kein-Treffer-Zustand in der Liste (Z3), sauberes Ende der Rolllisten über Fertig/Menüleiste (Z6, Z17) und große Schrift auf der Bezahlseite (Z14).

## Lauf 23 Design (30.12., frischer Prüfer, Bilder a6490701e aus Stand 08e2f2dee, Mac grün 290 Tests)
Gesamt: Klarheit 8 · Ästhetik 7,5 · Handwerk 7,5 · Eigenständigkeit 8 · Durchgängigkeit 6,5 → Ø 7,5
Nur App-eigene Bildschirme: Klarheit 8,5 · Ästhetik 8 · Handwerk 8 · Eigenständigkeit 8,5 · Durchgängigkeit 7,5 → Ø 8,1
Sicherheitsprüfung: bestanden (kein Grün; „Kein Treffer“ blaugrau mit i; „Keine Garantie“ in Bericht, Liste, Fundstelle, Prüfen; Ich 4 Treffer = 4 Chips = 4 Begründungen; Knusper-Müsli/Hafer-Kekse in Prüfen, Produkte, Bericht gleich; Kürzung mit „…“ gekennzeichnet). Restpunkte AB1–AB3.
AB1 (Sicherheit) 4-produkte y715 / 3-ergebnis y430: Liste hat je Stufe eigenes Zeichen (⊗ enthalten, gestrichelter Kreis Spur, ? möglich), Bericht-Chips für Spur haben gar kein Zeichen und die Legende y540 fasst „Spur oder möglich“ in ein Zeichen. Vorschlag: dieselben drei Zeichen in Chips, Legende und Liste; „möglich“ eigener Chip-Stil.
AB2 (Sicherheit) 3-ergebnis-mia y745: von 2 Treffern ist nur 1 Begründung sichtbar, Erdnüsse-Begründung erst nach Scrollen; bei „Ich“ dito (3-ergebnis endet y772). Vorschlag: Hinweis „2 Begründungen unten“ am Trefferzeile y333 oder Chips antippbar → springt zur Begründung.
AB3 (Sicherheit) 3-ergebnis-stelle-im-foto y450/678: Titel „Nüsse“, Text „Treffer für Nüsse“, markiert ist „Haselnüsse“ – Zusammenhang nur implizit. Vorschlag: Unterzeile „gefunden als ‚Haselnüsse‘“ direkt unter Titel, wie in Begründungsliste (3-ergebnis-zutaten y500).
AB4 2-pruefen y540 / Menü „Karte“ / 5-karte y443: dieselbe Sache heißt „Notfall-Karte“, „Karte“, „Allergie-Karte“. Vorschlag: überall „Allergie-Karte“, Tab „Allergie-Karte“ oder Symbol+„Karte“ nur im Tab.
AB5 3-ergebnis, -mia, -zutaten y0–118: Navigationsleiste grau-weiß über beigem Papiergrund, sichtbare Kante y118. Vorschlag: Leistenhintergrund = Papierton, Trennlinie nur beim Scrollen.
AB6 3-ergebnis-stelle-im-foto y815–890: ~80 px leerer Blattfuß, Blatt endet nicht am Inhalt. Vorschlag: Blatthöhe an Inhalt (.presentationDetents fit) oder Foto größer.
AB7 2-pruefen y600–640: „Speisekarte“ vs. „Gericht erfragen“ unklar abgegrenzt, beide ohne Unterzeile (Notfall-Karte darüber hat eine). Vorschlag: Unterzeilen „Foto der Karte prüfen“ / „Gericht beschreiben lassen“.
AB8 8-ergebnis-dunkel, 8-karte-dunkel y810–900: Menüleiste reinschwarz unter warm-dunkelbraunem Grund, harter Bruch. Vorschlag: Leiste im dunklen Papierton. (Kern)
AB9 1-begruessung, 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: kühles Grau/Weiß statt Papierbeige von Schutzplan/Prüfen/Bericht → Marke bricht 5× ab. Vorschlag: Theme-Hintergrund des Kerns auf App-Papierton. (Kern)
AB10 1-fragebogen-staerke y300–580: Antwortkarten mit Ziffern 1/2/3 wirken wie Schritte, keine Auswahlmarke; Preistext y800–845 grau 11 pt, schwacher Kontrast. Vorschlag: Auswahlkreis rechts wie bei Allergenen; Preistext dunkler. (Kern)
AB11 1-begruessung y97 / 1-schutzplan y97: Begrüßung zählt als „1 von 3“, ist aber keine Frage; Fragebogen hat real 2 Fragen. Vorschlag: Begrüßung ohne Zähler, Fragen „1 von 2“. (Kern)
AB12 1-schutzplan y615/690: Trennlinien der Schritte beginnen bei x≈65 statt am Text (x≈68 Icon) und enden ungleich; Schritt-Icons stehen vor Titeln, nicht in Zeile mit Kreisziffer. Vorschlag: Linien an Titelkante ausrichten, Icon weglassen oder statt Ziffer.
AB13 7-bezahlseite y490 + y645: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt. Vorschlag: oberen Eintrag streichen oder kürzen; Badge „Günstiger pro Monat“ durch konkrete Ersparnis „spart 50 %“ ersetzen. (Kern)
AB14 bezahlseite-groesste-schrift y70–120 / y760–780: Schließen-X überdimensioniert, Plan-Karte und Badge unter fester Kaufleiste abgeschnitten, kein Preis/Plan oberhalb sichtbar außer im Knopf. Vorschlag: Untertitel bei großer Schrift kürzen, X nicht skalieren. (Kern)
AB15 6-profil y60–125: ~65 px Leerraum über „Profil“, andere Tabs beginnen y100. Vorschlag: Titel auf Tab-Raster der App (y≈100). (Kern)
AB16 5-karte / 8-karte-dunkel y810: „Außerdem:“ halb unter Menüleiste angeschnitten, Kiwi nicht sichtbar. Vorschlag: Abstand unten oder Ausblendverlauf wie im Bericht.
Für 9+ fehlt: durchgehender Papierton in allen Kern-Bildschirmen inkl. dunkler Menüleiste (AB8/AB9), einheitliche Stufenzeichen Liste=Bericht=Legende (AB1), eine Benennung „Allergie-Karte“ (AB4), Bericht-Feinschliff Leiste/Blatt (AB5/AB6) und doppelte Bezahlangabe weg (AB13).
Stillstand (Bauer): App-Noten L14–L23 Ø 8,0–8,5. Entscheidung: erst prüfen, ob die neue Entwurfsrunde bei Restlos (Lauf 20) die Noten tatsächlich hebt; dann ggf. dritte Entwurfsrunde für Spurenfrei. Bis dahin Lauf 24 auf AB1–AB6, AB16.

## Lauf 24 Design (30.12., frischer Prüfer, Bilder cebab20d2 aus Stand c59a7d795, Mac grün 297 Tests)
Gesamt (19 Bilder): 1 Klarheit 8,5 · 2 Ästhetik 8,0 · 3 Handwerk 7,5 · 4 Eigenständigkeit 8,0 · 5 Durchgängigkeit 7,5 = Ø 7,9
Nur App-eigene (Prüfen, Ergebnis ×5, Produkte, Karte ×3, Schutzplan, Begrüßung): 8,5 · 8,5 · 7,5 · 8,5 · 8,0 = Ø 8,2
Sicherheit geprüft, bestanden: „Kein Treffer“ blau-grau + i-Zeichen, nie grün; „keine Garantie“ in Bericht, Fundstelle, Prüfen-Liste (y≈688), Produkte (y≈362); Treffer Ich 4 = 4 Marken = 4 Begründungen = Liste; Hafer-Kekse (Ich) in Produkte = Karte im Mia-Bericht (Nüsse enthalten, Sesam Spur); Farbe nach Schwere (Erdnuss-Spur Ich rot, Mia gelb); Zeichen ✕/gestrichelt/?/i eindeutig; Suchwörter-Kürzung gekennzeichnet („… und 280 weitere“).
AE1 3-ergebnis + 8-ergebnis-dunkel, y≈732: Knopf „4 weitere Begründungen ↓“ liegt auf dem Satz „Kann Spuren von Erdnüssen“ und verdeckt genau das Spur-Wort (Sicherheit). Knopf unter den Text setzen oder Text vorher enden lassen, nie über markierten Wörtern.
AE2 3-ergebnis-mia, y≈733–766: „2 weitere Begründungen“, aber die Begründung „Milch … Süßmolkenpulver“ ist darunter schon halb sichtbar → Zahl wirkt falsch (Sicherheit). „2 Begründungen ↓“ ohne „weitere“ oder Knopf erst zeigen, wenn keine sichtbar ist.
AE3 3-ergebnis/-mia/-dunkel/-stelle, y≈214: Produktname gekürzt „Knusper-Müsli Bee…“ im Belegkopf; Bericht-Uhrzeit 10:39 vs. 10:40 vs. 10:42 für dieselbe Prüfung. Name zweizeilig oder Datum in eigene Zeile; Zeit aus der Prüfung, nicht aus dem Öffnen.
AE4 3-ergebnis-stelle-im-foto, y≈470–495: Titel „Nüsse / gefunden als …“ bei x≈75 eingerückt, Rest bei x≈25 – leerer Platz wie fehlendes Zeichen. Links bündig oder ✕-Marke „enthalten“ davor setzen.
AE5 Benennung (Sicherheit, leicht): Bericht „Erdnüsse Spur“, Listen „Spuren: Erdnüsse, Sesam“, Legende „Spur“; Begründungen mal „gefunden als“, mal „Steht in der Zutat:“. Ein Wort („Spur“) und eine Satzform überall.
AE6 4-produkte + 2-pruefen, y≈420–800: Listen ohne Zeichen-Erklärung; „möglich: Erdnüsse“ (Pad Thai, y≈719) rot mit ? – ohne Legende unklar, ob Warnung oder Hinweis. Einzeilige Legende über „Zuletzt geprüft“/Liste wie im Bericht.
AE7 1-begruessung, 1-fragebogen-* vs. 1-schutzplan: Begrüßung und Fragen auf Systemgrau, Schutzplan und App auf Papier-Beige – Farbsprung mitten im Einstieg (Kern). Hintergrund aus dem App-Thema auch im Fragebogen.
AE8 1-fragebogen-allergene, y≈778–787: letzte Karte (Erdnüsse) stößt ohne Abstand/Verlauf an „Weiter“ (Kern). 16 pt Abstand oder Verlauf wie im Bericht.
AE9 1-fragebogen-staerke: kein Weiter-Knopf, keine Auswahl sichtbar, Kreise 1–3 wirken wie Reihenfolge statt Wahl; Preistext unten (y≈800–845) grau 11 pt, Kontrast knapp (Kern). Radiokreis + Knopf, Preistext ≥13 pt dunkler.
AE10 1-schutzplan, y≈555–760: Trennlinien der Schritte beginnen bei x≈70 und berühren die Zahlenkreise (y≈615, 690). Linien weg oder bei Textkante beginnen lassen.
AE11 8-karte-dunkel, y≈410–810: Allergie-Karte bleibt im Dunkelmodus hellbeige Fläche, der Bericht wird dunkel – uneinheitlich, blendet. Entscheiden: Karte bewusst hell (dann Hinweis „zum Vorzeigen hell“) oder wie Bericht dunkel.
AE12 6-profil, y≈60–130 und y≈349: Systemgrau statt Beige, 60 px Leerraum über „Profil“, „Käufe wiederherstellen“ ohne Zeichen bei x≈33, die anderen Zeilen bei x≈74 (Kern). Gleiche Einrückung, App-Hintergrund.
AE13 7-bezahlseite, y≈490 und y≈650: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt; Seite generisch weiß, kein Küchenbeleg-Bezug (Kern). Einmal nennen; Papier-Hintergrund + Beleg-Motiv.
AE14 bezahlseite-groesste-schrift, y≈760–790: „Günstiger pro Monat“ wird von der Knopfleiste abgeschnitten, Knopftext wächst nicht mit; Preis erst nach Scrollen (Kern). Leiste mit Schriftgröße mitwachsen lassen, Preis vor dem Fließtext.
AE15 3-zustimmung: sauber, aber Systemgrau/Generik, kein App-Bezug (Kern).
Für 9+ fehlt: AE1/AE2 (nichts Markiertes verdecken, Zahl stimmig), Kern-Bildschirme (Einstieg, Profil, Bezahlseite, Zustimmung) im Küchenbeleg-Papierlook, eine Legende in Listen, einheitliche Benennung „Spur“, Dunkelmodus-Karte klären.
Hinweis (Bauer): AE6 (Legende in Listen) wurde in Lauf 21 als Überladung entfernt (W4) – Prüfer widersprechen sich hier; bleibt ohne Legende, Wörter stehen in den Zeilen. Lauf 25 auf AE1–AE5, AE10, AE11.

## Lauf 25 Design (31.12., frischer Prüfer, Bilder 896efaa23 aus Stand 54d472e78, Mac grün 304 Tests)
Gesamt (1 Eindruck/2 Ästhetik/3 Handwerk/4 Eigenständigkeit/5 Kern+Durchgängigkeit): 8,5 / 8,0 / 7,5 / 8,5 / 7,0 – Mittel 7,9
Nur App-eigene Bildschirme: 8,5 / 8,5 / 8,0 / 9,0 / 8,5 – Mittel 8,5
Sicherheitsprüfung bestanden: Trefferzahl Prüfen-Liste = Bericht = Begründungen (4/4/4; Mia 2/2), Hafer-Kekse in Produkte und Kein-Treffer-Karte gleich (Nüsse enthalten, Sesam Spur), „Kein Treffer“ blaugrau mit i statt grün, „Keine Garantie“ in Bericht, Listen und Fundstelle, Farbe nach Schwere (Erdnuss-Spur rot bei Ich, gelb bei Mia), Kürzung im Foto-Ausschnitt mit „…“ markiert.
AG1 3-ergebnis y≈540–560: Legende „Spur“ (gestrichelt) und „möglich“ (gepunktet) bei 14 pt kaum unterscheidbar, dazu eine zweite Legendenzeile „Farbe“ → überladen. Vorschlag: „möglich“ wellig unterstreichen, nur Legenden-Einträge zeigen, die im Bericht vorkommen, und beide Zeilen zu einer zusammenfassen. (Sicherheit)
AG2 3-ergebnis y≈720–745: Die Zutatenliste läuft unter die feste Leiste „Weitere Begründungen ↓“. Der Spurenhinweis (Erdnüsse, Sesam) ist im ersten Bild nicht zu sehen, also nur 2 von 4 Treffern belegt. Vorschlag: Leiste mit Zahl „2 weitere Fundstellen ↓“ oder Satz „Kann Spuren von …“ über die Zutaten setzen. (Sicherheit)
AG3 3-ergebnis-zutaten y≈118–130: Die Karte rutscht ohne Trennlinie oder Unschärfe unter den Titel „Prüfbericht“, „ZUTATENLISTE“ klebt an der Kante. Vorschlag: Kopfzeile mit Material-Hintergrund und Haarlinie.
AG4 3-ergebnis-stelle-im-foto y≈655–705: „Ganzes Foto zeigen“ sitzt nur 8 px unter dem Foto, „Treffer für Nüsse: enthalten“ wiederholt den Kopf „Nüsse gefunden als …“. Vorschlag: Kopf als „Nüsse · enthalten“, Doppelzeile streichen, 16 px Abstand.
AG5 3-ergebnis-mia y≈352–382: gelber Chip „Erdnüsse Spur“ auf Rosa, Kontrast geschätzt < 3:1. Vorschlag: dunkleres Bernstein (≈#7A5200) für Text und Rand. (Sicherheit)
AG6 3-ergebnis-mia-kein-treffer y≈553: Die Querkarte nennt „Ich: nicht geeignet“, der Bericht für Ich „Nicht für dich“ → zwei Namen fürs selbe Urteil. Vorschlag: „Nicht für dich · 2 Treffer“. (Sicherheit)
AG7 3-ergebnis-mia-kein-treffer y≈430–478: Die Suchwort-Beispiele stehen in 4 dichten Zeilen in 13 pt, dazu ein Titel über 2 Zeilen mit Gedankenstrich → Kopf ist überladen. Vorschlag: Beispiele hinter „Wonach gesucht wurde ›“ einklappen.
AG8 4-produkte y≈263–300 + y≈362: „Rezepturen ändern sich“ steht doppelt (im Banner und in der Garantie-Zeile). Vorschlag: im Banner streichen.
AG9 4-produkte y≈718 / 2-pruefen y≈760: „möglich“ (? im Kreis) und „enthalten“ (× im Kreis) sind beide rot und bei 12 pt fast gleich. Vorschlag: für „möglich“ eine andere Form, etwa ein Dreieck. (Sicherheit)
AG10 5-karte y≈805 / 8-karte-dunkel: „Außerdem: Kiwi“ ist unter der Menüleiste abgeschnitten, ohne Verlauf, sodass Kiwi in der Vorschau zu fehlen scheint. Vorschlag: Verlauf mit „+1 weitere ↓“ oder Kurzliste aller 4 im Kartenkopf. (Sicherheit)
AG11 5-karte y≈500–535 vs 5-karte-vollbild y≈145–220: Der Warntext ist unterschiedlich formuliert („Bitte saubere Geräte verwenden.“ vs. „… Geräte und Arbeitsflächen“). Vorschlag: in der Vorschau denselben Wortlaut wie im Vollbild.
AG12 8-ergebnis-dunkel y≈828: Der Hauptknopf wechselt von Petrol (hell) zu Sand (dunkel), damit bricht die Markenfarbe. Vorschlag: Petrol aufgehellt beibehalten. Der Rest des dunklen Modus ist sauber, Treffer bleiben unterscheidbar.
AG13 (Kern) 1-fragebogen-*, 3-zustimmung, 6-profil, 7-bezahlseite: kühles Grau/Weiß statt des warmen Beleg-Beige, sichtbarer Bruch zwischen 1-fragebogen-staerke und 1-schutzplan. Vorschlag: Theme-Hintergrund und Kartenfarbe aus dem Rezept an diese Kern-Bildschirme weitergeben.
AG14 (Kern) 1-fragebogen-allergene y≈775–790: Der Weiter-Knopf liegt bündig auf der 5. Karte, ohne Verlauf, und 9 der 14 Allergene sind unsichtbar. Vorschlag: Verlauf plus „9 weitere ↓“.
AG15 (Kern) 1-fragebogen-staerke y≈300–610: Die Kreise 1–3 lesen sich wie Schritte statt wie Auswahl, kein Weiter-Knopf. Der Preistext y≈800–845 ist in 11 pt Grau gedrängt. Vorschlag: Auswahlkreise mit Markierung, Preiszeile auf 13 pt und 2 Zeilen.
AG16 (Kern) 6-profil y≈60–125: leerer Kopfraum, Titel bei x=17 statt x=21 wie in den App-Titeln. Vorschlag: Titelhöhe und Rand an die App-Bildschirme angleichen.
AG17 (Kern) 7-bezahlseite y≈490 + y≈645: „Erste Abbuchung am 5. Januar 2027“ steht doppelt. „Günstiger pro Monat“ steht ohne Zahl. Die Links ab y≈720 stehen 55 px auseinander → leer. Vorschlag: eine Zeile streichen, „≈ 2,50 € pro Monat“ zeigen, Links in eine Zeile setzen.
AG18 (Kern) bezahlseite-groesste-schrift y≈750–790: Der Badge „Günstiger …“ ist unter der festen Leiste abgeschnitten, der Monatsplan erst nach langem Scrollen sichtbar, das X (≈44 pt) beherrscht die Ecke. Vorschlag: Untertitel bei größter Schrift kürzen, Badge umbrechen lassen, X-Größe deckeln.
Für 9+ fehlt: Kern-Bildschirme im Beleg-Beige (AG13), Fundstellen aller Treffer im ersten Bild belegt (AG2), eindeutige Zeichen für möglich/Spur (AG1, AG9), sichtbarer Rest bei abgeschnittenen Listen (AG10, AG14), Bezahlseite ohne Doppelungen und mit Monatspreis (AG17, AG18).

## Lauf 26 Design (31.12., frischer Prüfer, Bilder 6b7c8cb54 aus Stand f143a7ba1, Mac grün 315 Tests)
Gesamt (1 Klarheit / 2 Ästhetik / 3 Handwerk / 4 Eigenständigkeit / 5 Durchgängigkeit): 8,5 / 8 / 7,5 / 8,5 / 7 – Schnitt 7,9
Nur App-eigene Bildschirme: 8,5 / 8,5 / 8 / 9 / 8 – Schnitt 8,4
Sicherheit geprüft in 3-ergebnis, -zutaten, -stelle-im-foto, -mia, -mia-kein-treffer, 2-pruefen, 4-produkte, 8-ergebnis-dunkel: „Kein Treffer“ nie grün (blaugrau + ⓘ), „Keine Garantie“ überall sichtbar, Treffer 4 = 4 Chips = 4 Begründungen (Mia 2 = 2), Hafer-Kekse „Ich: Nüsse + Spur Sesam“ in Bericht und Liste gleich, Farbe nach Schwere (Spur rot bei schwer, ocker bei Mia). Keine harten Sicherheitsverstöße.
AH1 3-ergebnis/-mia/8-dunkel, y≈735–750: erste Begründungszeile („Kiwi … enthalten“) halb unter Verlauf/Fußleiste angeschnitten, im Dunkelmodus kaum lesbar; wirkt wie Kürzung (Sicherheit). Vorschlag: Begründungsblock komplett unter die Grenze schieben oder Verlauf erst nach ganzer Zeile; „Weitere Begründungen ↓ (4)“ mit Zahl.
AH2 3-ergebnis-mia-kein-treffer, y≈783: „Gelesenen Text berichtigen“ von Fußleiste verdeckt (Hinweis verdeckt Inhalt). Vorschlag: unteren Inhaltsabstand = Höhe Fußleiste + 16 pt.
AH3 4-produkte vs. 3-ergebnis-mia-kein-treffer, y≈497 / y≈203: Hafer-Kekse Liste „Geprüft am 27. Dez.“, Bericht „29.12. · 9:41“ – gleiches Produkt, verschiedene Daten (Sicherheit/Vertrauen). Vorschlag: eine Datumsquelle, im Bericht „geprüft 27.12.“ oder Liste auf letzte Prüfung setzen.
AH4 4-produkte, y≈700: viertes Zeichen „?“ für „möglich“ (Pad Thai) rot wie „enthalten“, nirgends erklärt; Legende im Bericht kennt nur enthalten/Spur (Sicherheit). Vorschlag: „möglich“ in Legende aufnehmen, eigene Form (z. B. Raute) und Schwerefarbe festlegen.
AH5 4-produkte, y≈262: „1 Produkt erneut prüfen – vor über drei Monaten“ ohne erkennbares Produkt; sichtbare Einträge alle Dez. 2026. Vorschlag: Produktname im Hinweis nennen, Tipp springt zum Eintrag.
AH6 3-ergebnis, y≈203: Kopfzeile „Hofgold · Knusper-Müsli Beere 29.12. · 9:41“ ohne Trenner vor Datum, längere Namen kollidieren. Vorschlag: Datum rechtsbündig eigene Spalte, Name mit „…“ + voller Name darunter.
AH7 3-ergebnis-stelle-im-foto, y≈750–805: Auszug mit „…“ an beiden Enden gekürzt, ohne Hinweis, dass ganzer Text im Bericht steht. Vorschlag: Zeile „Auszug – ganzer Text im Prüfbericht“.
AH8 1-fragebogen-staerke, y≈280–610 (Kern): Optionen mit 1/2/3-Nummern wirken wie Schritte, kein Auswahlkreis, kein „Weiter“; Preistext unten y≈800–845 klein und grau (Kontrast < 4,5:1). Vorschlag: Auswahlkreis rechts wie in 2 von 3, Preistext dunkler.
AH9 1-fragebogen-allergene, y≈705–845 (Kern): Liste (14 Einträge, 5 sichtbar) endet ohne Hinweis aufs Scrollen, Erdnüsse-Karte dicht an deaktiviertem „Weiter“. Vorschlag: Verlauf + „noch 9 weitere“, 16 pt Abstand.
AH10 1-begruessung/Fragebogen/3-zustimmung/6-profil/7-bezahlseite (Kern): kühles Systemgrau/Weiß, App-Bildschirme warmes Beleg-Creme – sichtbarer Bruch im Ablauf. Vorschlag: Kern-Hintergrund aus Theme der App (Creme) beziehen.
AH11 7-bezahlseite, y≈490 und y≈645 (Kern): „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt. Vorschlag: obere Zeile streichen, Erinnerung behalten.
AH12 bezahlseite-groesste-schrift, y≈700–780 (Kern): Planwahl angeschnitten („Günstiger…“ unter Fußleiste), Preis/Monatsplan erst nach Scrollen, Schließen-X übergroß. Vorschlag: Untertitel bei großer Schrift kürzen, Pläne vor Text, X auf 44 pt begrenzen.
AH13 6-profil, y≈60–120 und y≈800 (Kern): leere Fläche über Titel, nächster Abschnitt von Menüleiste angeschnitten; „Jede Prüfung gilt für alle“ missverständlich. Vorschlag: Abstand angleichen, Text „Jede Prüfung zeigt das Ergebnis für alle Personen“.
AH14 8-karte-dunkel/8-ergebnis-dunkel, y≈810–900: Menüleiste reines Schwarz, Seite warmes Dunkelbraun – Kante; Karte bleibt hell (gewollt, ok). Vorschlag: Menüleiste aus Theme-Dunkelton.
AH15 5-karte, y≈790–810: Kartenende (112-Zeile) liegt direkt an Menüleiste, Zackenrand unten nicht sichtbar. Vorschlag: 24 pt Abstand unten, damit Beleg vollständig endet.
Für 9+ fehlt: Kern-Bildschirme im Creme-Beleg-Look (AH10–13), keine angeschnittenen Begründungen/Links unter Fußleisten (AH1, AH2), ein Datum und ein Zeichensatz mit Legende für alle Stufen inkl. „möglich“ (AH3, AH4).

## Lauf 27 Design (31.12., frischer Prüfer, Bilder af7e0f61d aus Stand 09d2f9e4a, Mac grün 323 Tests)
Gesamt: 1 Klarheit 8,5 · 2 Ästhetik 8 · 3 Handwerk 7,5 · 4 Eigenständigkeit 8,5 · 5 Kern/Durchgängigkeit 7 (Schnitt 7,9)
Nur App-eigene: 1 8,5 · 2 8,5 · 3 8 · 4 9 · 5 8 (Schnitt 8,4)
Sicherheit bestanden: Kein Treffer blaugrau mit ⓘ und „keine Garantie“ im Titel; Trefferzahl Liste = Bericht = Begründungen (Ich 4/4/4, Mia 2/2/2, Hafer-Kekse 2 in Liste und Fremdkarte); Daten gleich (29.12./27.12.); „Nüsse“ überall gleich benannt; Spur-Farbe nach Schwere (Ich rot, Mia ocker); „Stand 29.12.2026“ = fester Tabellenstand (Detector.swift:13), kein Fehler.
AK1 (Sicherheit) 4-produkte y 700: viertes Zeichen „?“ („möglich: Erdnüsse“, Pad Thai) wird in der Liste nirgends erklärt; Listen haben gar keine Legende (Bericht nur ⊗/◌). Vorschlag: eine Legendenzeile ⊗ enthalten · ◌ Spur · ? möglich · ⓘ kein Treffer unter „Keine Garantie“ (y 345), auch im Bericht, wenn „möglich“ vorkommt.
AK2 (Sicherheit) 3-ergebnis-stelle-im-foto y 492: Kopf des Fundstellen-Blatts „Nüsse · enthalten“ ohne ⊗-Zeichen und ohne Stufenfarbe, anders als Chips/Liste. Vorschlag: gleiche Chip-Form (⊗ rot / ◌ gestrichelt) als Blatt-Titel.
AK3 3-ergebnis-mia-kein-treffer y 750–790: Fußtext „…29.12.2026). Dein Profil wird nicht verschickt.“ unter der unteren Leiste angeschnitten, hier ohne „Weitere Begründungen ↓“ (anders als 3-ergebnis). Vorschlag: Hinweis immer zeigen, wenn Inhalt darunter liegt, oder Verlauf + 16 px Luft über der Leiste.
AK4 3-ergebnis y 737 / 3-ergebnis-zutaten y 740 / 8-ergebnis-dunkel y 737: Zeile „Kiwi … enthalten“ bzw. Karte „Weitere Allergene (3)“ halb unter der Leiste abgeschnitten. Vorschlag: weicher Verlauf (24 px) an der Leistenkante, damit nichts wie abgehackt wirkt.
AK5 3-ergebnis-stelle-im-foto y 548–675: Fotoausschnitt links/rechts beschnitten, Markierungsrahmen um „Haselnüsse“ überdeckt „(8 %)“. Vorschlag: Ausschnitt um Fundstelle zentrieren, Rahmen 3 px Innenabstand.
AK6 (Kern) Durchgängigkeit: Fragebogen, Zustimmung, Profil, Bezahlseite kühles Grau (#F2F2F7-Art), App-Bildschirme warmes Creme mit Beleg-Kante; Bruch sichtbar beim Wechsel 1-fragebogen-staerke → 1-schutzplan. Vorschlag: Theme-Hintergrund/Kartenfarbe der App in alle Kern-Bildschirme durchreichen.
AK7 (Kern) 1-fragebogen-staerke y 305–555 und 1-schutzplan y 560–740: gleiche nummerierte Kreise 1/2/3 einmal als Auswahl, einmal als Schritte; Auswahl wirkt wie Anleitung, kein Auswahlzustand erkennbar. Vorschlag: Stufen mit eigenem Zeichen (Kreis leer/halb/voll) und Auswahlring.
AK8 (Kern) 1-fragebogen-staerke y 800–850: Preis-/Abo-Kleingedrucktes mitten im Fragebogen, 11 pt grau. Vorschlag: auf Schutzplan oder Bezahlseite verlegen; dort ist es ohnehin.
AK9 (Kern) 1-fragebogen-allergene y 778–790: letzte Karte „Erdnüsse“ stößt an den Weiter-Knopf; dass 14 Einträge folgen, ist nicht erkennbar. Vorschlag: Verlauf über dem Knopf + Zähler „5 von 14“.
AK10 (Kern) 6-profil y 190–490: Abo-Block steht vor Personen/Allergenen; y 60–120 leerer Kopf. Vorschlag: Personen zuerst, Abo nach unten.
AK11 (Kern) 7-bezahlseite y 490 und y 645: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt; Abzeichen „Günstiger pro Monat“ (y 327) ohne Zahl; y 700–850 drei Links mit 55 px Lücken; kein App-Bezug (kein Beleg/Allergen-Bild). Vorschlag: eine Zeile streichen, „2,50 €/Monat · spart 50 %“, Links in eine Zeile, Beleg-Vorschau statt Symbol.
AK12 (Kern) bezahlseite-groesste-schrift y 750–790: Abzeichen „Günstiger“ unter der Kaufleiste angeschnitten, Preis erst nach Scrollen; Kaufknopf-Schrift (y 812/836) wächst nicht mit. Vorschlag: Kopftext bei großer Schrift kürzen, Knopfschrift dynamisch.
AK13 4-produkte y 160: Filter-Symbol (Kreis mit Linien) mehrdeutig; „Sesam-Cracker erneut prüfen“ (y 263) nennt Produkt, das im sichtbaren Teil fehlt. Vorschlag: Symbol mit Beschriftung „Filter“, Erinnerungskarte mit Datum der letzten Prüfung.
AK14 8-ergebnis-dunkel y 828 / 8-karte-dunkel y 265: hellpetrol Knopf mit dunkler Schrift wirkt wie deaktiviert. Vorschlag: kräftigeres Petrol mit heller Schrift wie im Hellmodus.
AK15 1-begruessung y 650–760: 110 px Leerraum; Beispielbeleg zeigt Stufen, aber nicht die Leerzustand-Optik „Kein Treffer – keine Garantie“. Vorschlag: dritte Zeile im Beleg mit ⓘ-Beispiel, Abstand schließen.
Für 9+ fehlt: Kern-Bildschirme in Creme/Beleg-Sprache (AK6), Legende aller vier Zeichen in Listen und Fundstellen-Blatt (AK1/AK2), keine angeschnittenen Zeilen an der unteren Leiste (AK3/AK4), Bezahlseite ohne Doppelung und mit Zahlen statt „Günstiger“ (AK11/AK12).
Hinweis (Bauer): Legende in Listen – Prüfer L20 (W4) nannte sie Überladung, L24 (AE6) und L27 (AK1) verlangen sie. Lauf 28: eine einzeilige Mini-Legende nur mit den Zeichen, die in der Liste vorkommen.

## Lauf 28 Design (31.12., frischer Prüfer, Bilder 9525a8aa1 aus Stand 5ac888f56, Mac grün 330 Tests)
Gesamt: 1 Eindruck 8,5 · 2 Gestaltung 8,0 · 3 Handwerk 7,5 · 4 Eigenständigkeit 8,0 · 5 Kern/Durchgängigkeit 7,0 – Schnitt 7,8
Nur App-eigene: 1 Eindruck 9,0 · 2 Gestaltung 8,5 · 3 Handwerk 8,0 · 4 Eigenständigkeit 9,0 · 5 Durchgängigkeit 8,5 – Schnitt 8,6
Sicherheitsprüfung bestanden: kein Grün; „Kein Treffer“ grau-blau mit ⓘ und „keine Garantie“ im Titel; Garantie-Hinweis in Bericht, Prüfen-Liste, Produkte, Fundstelle; Trefferzahl 4 = 4 Chips = 4 Begründungen = Liste (Ich), 2 = 2 = 2 (Mia); Datum 29.12./27.12. überall gleich; Spur-Farbe nach Schwere (Ich rot, Mia ocker); Kürzung im Foto-Ausschnitt mit „…“ und „Ausschnitt“ markiert.
AL1 3-ergebnis-mia-kein-treffer y775 vs 3-ergebnis y775: Fußhinweis heißt einmal „Weiterer Inhalt ↓“, einmal „Weitere Begründungen ↓“; dazu läuft Text (y752 „Abgleich auf deinem iPhone…“, y738 „Kiwi … enthalten“) halb abgeschnitten unter die Leiste. Vorschlag: einheitlich „Mehr unten ↓“ und weichen Verlauf über 24 pt statt harter Kante, damit keine halbe Zeile stehen bleibt. (Sicherheit)
AL2 4-produkte y372 / 2-pruefen y706 / Bericht y498: Legende ist dreimal verschieden (3 / 2 / 2 Zeichen); ⓘ „Kein Treffer“ wird nirgends erklärt, „? möglich“ fehlt auf Prüfen. Vorschlag: eine feste Legende mit allen vier Zeichen (⊗ enthalten · ◌ Spur · ? möglich · ⓘ kein Treffer) überall gleich. (Sicherheit)
AL3 3-ergebnis-zutaten y640: „EU-Verordnung 1169/2011, Stand 29.12.2026“ – Stand gleich Prüfdatum wirkt wie Platzhalter, nicht wie Listenstand. Vorschlag: echtes Datum der Decknamen-Liste (z. B. „Liste vom 01.12.2026“) getrennt vom Prüfdatum. (Sicherheit)
AL4 4-produkte y508/y710 vs 2-pruefen y757: Zeitangabe einmal „7× geprüft · zuletzt 29.12.2026“, einmal „Geprüft am 29.12.2026“ für dasselbe Produkt. Vorschlag: überall gleiche Zeile „Geprüft am 29.12.2026 (7×)“.
AL5 4-produkte y725: „? möglich: Erdnüsse“ steht in derselben Rotstufe wie „enthalten“, obwohl schwächer. Vorschlag: „möglich“ nach Schwere wie Spur färben (rot nur bei schwerer Allergie, sonst ocker) – oder begründen, warum gleich rot. (Sicherheit)
AL6 3-ergebnis-stelle-im-foto y548–675: Foto-Ausschnitt mit dunkelgrauen Seitenbalken (Letterbox) wirkt unfertig. Vorschlag: Ausschnitt randlos auf Kartenbreite zuschneiden, Markierung mit 2 pt Rahmen + leichter Füllung.
AL7 3-ergebnis y330 / -mia y310: „4 Treffer“ und „10 Zutaten gelesen“ gleich klein wie Fließtext, Chips darunter dicht (8 pt). Vorschlag: Zeile als eigene Kopfzeile mit 12 pt Abstand zu Chips.
AL8 2-pruefen y800, 6-profil y800: letzte Karte schneidet ohne Abstand an der Menüleiste ab. Vorschlag: 16 pt Innenabstand unten + Verlauf. (Kern beim Profil)
AL9 6-profil y349: „Käufe wiederherstellen“ beginnt bei x33, die Nachbarzeilen mit Symbol bei x75 – Kante springt. Vorschlag: Symbol (Pfeil-Kreis) ergänzen oder alle Zeilen ohne Symbol bündig. (Kern)
AL10 7-bezahlseite y490 + y645: „7 Tage gratis. Erste Abbuchung am 5. Januar 2027“ doppelt; Erinnerungszeile y553 klebt an der Trennkante der Knopfleiste. Vorschlag: obere Zeile streichen, 12 pt Luft über der Leiste. (Kern)
AL11 bezahlseite-groesste-schrift y760: Plakette „Günstiger …“ wird von der Knopfleiste angeschnitten, Preis im Planfeld erst nach Scrollen; X-Knopf y95 überdimensioniert. Vorschlag: Plakette bei großer Schrift umbrechen, Preis unter Planname stapeln, X auf 44 pt begrenzen. (Kern)
AL12 Fragebogen/Zustimmung/Bezahlseite/Profil: kaltes Grau-Weiß, App-eigene Bildschirme warmes Beleg-Beige – Bruch im Markengefühl ab Schutzplan. Vorschlag: Kern-Hintergrund aus Theme der App (Beige) übernehmen. (Kern)
AL13 1-fragebogen-staerke y795–845: Preiszeile grau 11 pt, Karten ohne Auswahlzustand/Weiter-Knopf – unklar, dass Tippen weiterführt. Vorschlag: Weiter-Knopf wie auf 2 von 3, Preiszeile in eigenen Block. (Kern)
AL14 1-fragebogen-allergene y330–780: nur 5 von 14 sichtbar, kein Hinweis auf mehr. Vorschlag: „14 Allergene – weiter unten mehr“ oder angeschnittene sechste Karte zeigen. (Kern)
AL15 8-ergebnis-dunkel y198–450: Kopfblock Dunkelrot auf Fast-Schwarz, Chips mit rosa Text – lesbar, aber Kontrast der Chip-Rahmen gering; ausgewähltes „Ich“ y147 hell statt dunkel (umgekehrt zu Hell). Vorschlag: Chip-Rahmen 1,5 pt heller, Auswahl-Optik in beiden Modi gleich (Akzent statt Inversion).
AL16 5-karte-vollbild y775: Fußhinweis klein grau unter Trennlinie, darunter Sprachwahl dicht. Vorschlag: 8 pt mehr Luft, Hinweis 13 pt.
Für 9+ fehlt: eine einheitliche Zeichen-Legende inkl. ⓘ/?, saubere Unterkanten an Scroll-Leisten ohne halbe Zeilen, Kern-Bildschirme im Beleg-Design (Farbe, Bezahlseite ohne Doppelangabe, Ausrichtung Profil, große Schrift) und Feinschliff Abstände (Trefferzeile, Foto-Ausschnitt, Dunkelmodus-Auswahl).
