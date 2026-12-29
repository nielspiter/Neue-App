# Spurenfrei: Übergabe

## Prüfrunde 26.12., Lauf 1 (Zugang 2)
Grundlage: Funktionsbericht `koordination/pruefung-apps/Spurenfrei.md` (P1–P8) und Designbericht
`koordination/pruefung-apps/design/Spurenfrei.md` (D1–D5) auf `claude/project-thread-cznay1`. Zweig `claude/pruefung-spurenfrei`.
Swift ist in diesem Lauf nicht gebaut worden (kein Mac, keine CI angestoßen). Der Hauptchat startet den Mac-Lauf und die Fotos.

### Geändert
- **P1 keine falsche Entwarnung nach „Text berichtigen“:** `AllergenAnalysis.corrected(text:traces:checkedWhole:appLanguage:)`
  (Models.swift). „Ganz gelesen“ nur mit neuem Häkchen „Ich habe die ganze Liste mit der Packung verglichen“
  (CorrectionView). KI-Befunde bleiben (zählen als „möglich“). Geänderte Zeilen eines fremdsprachigen Etiketts werden in
  `untranslated` vermerkt, das Urteil bleibt dann „unklar“. Ohne gewählte Allergene nie „Keine deiner Allergene gefunden“.
  Tests: `testCorrectionChecksAgainOffline` (umgeschrieben: teilweise gelesen bleibt teilweise, Haselnüsse bleiben „möglich“),
  `testItalianCorrectionNeverClearsMilk` („latte scremato in polvere“), `testEmptyProfileNeverNothingFound`, `testRecipeChanges`
  (Milch: enthält → möglich statt still verschwunden).
- **P2 Fehlalarme:** Detector.swift: Mais-/Reis-/Hirsegrieß, Emmentaler, Maltit (Gluten); Austernpilze, Zimt-/Nuss-/Mohnschnecken
  (Weichtiere); Kokosnussmilch, Kokossahne, Hafer-/Sojasahne, Soja-/Kokosjoghurt, Butterbohnen, Leber-/Fleischkäse (Milch);
  Erdmandeln/Tigernüsse (Schalenfrüchte); Lachsschinken (Fisch); „Eiweiss“ und alle ss-Schreibungen. Test
  `testEverydayFalseAlarms` mit 42 Fällen: 22 Alltagszutaten ohne Treffer, 20 Gegenproben mit Treffer (Weizengrieß, Emmer, Austernsoße, Weinbergschnecken, Butter,
  Bergkäse, Magermilchpulver, Mandeln, Hühnereiweiss, Räucherlachs …). Vorher mit einem Python-Nachbau von `Detector.find`
  geprüft (mit und ohne ß→ss-Faltung): 0 Fehler. Gegenlesen durch eine Fachperson bleibt offen.
- **P3 „Fehler melden“:** MistakeReport.swift. Text mit Produkt, Urteil, gelesenem Text, Spuren-Satz und Listenstand, ohne Foto.
  Keine App hat eine echte Support-Adresse (alle 28 support.html: „[Support-E-Mail eintragen]“), darum `MistakeReport.address = nil`:
  Der Knopf heißt dann „Prüfung teilen, z. B. mit dem Hersteller“ und öffnet das Teilen-Menü mit demselben Text. Mit Adresse
  öffnet er eine Mail. Test `testMistakeReportText`. **Braucht Inhaber:** Support-Adresse (in MistakeReport.swift und support.html).
- **P4 Modus-Knöpfe:** Art wird wirklich mitgeschickt (`AppRecipe.scanContext`, `context["mode"]`), jede Art hat eigenen Titel,
  Tipps und Schritte; Proxy `allergy.ts` nimmt `mode` (nur label/dish/menu, sonst ignoriert) als Hinweis in den Nutzertext.
  Begründung: Der Designbericht D1 will die drei Wege (Sucher, „Speisekarte“, „Gericht erfragen“); zusammenlegen hätte den Weg
  „Gericht erfragen“ versteckt. Tests: `testScanModeIsSent`, Proxy `proxy/test/allergy.test.ts` (5 Tests, `npm test` 166/166 grün).
  Die Proxy-Änderung wirkt erst nach Veröffentlichung des Proxys (Hauptchat).
- **P5 Beschreibungsfeld** entfernt (kein `descriptionPrompt`), `sendsFineDetail` für Zutatenliste und Speisekarte an.
  Datenblatt (APP.md) nennt jetzt Art der Prüfung und `X-Device-Id`; privacy.html nennt die Art.
- **P6 Erinnerung:** ProfileScreen fragt beim Öffnen und bei Rückkehr in die App die Mitteilungs-Erlaubnis ab
  (`RecheckReminder.permission`, `displayedState`): verboten = Schalter aus + Hinweis. Jede Prüfung wird nur einmal gemeldet
  (`announcedKey`, `plans(…announced:)`, `updatedAnnounced`); eine geplante Meldung wird nicht täglich verschoben.
  Tests `testReminderAnnouncesOnlyOnce`, `testReminderSwitchFollowsPermission`.
- **P8 Sprachen:** fr, es, it, pt, nl, pl (Localizable.strings je 303 Texte, InfoPlist.strings mit Kamera-Text),
  `CFBundleLocalizations` erweitert. `python3 scripts/check_strings.py`: OK. 31 nicht mehr benutzte Texte entfernt.
- **D1 Grundstil:** Weiß, Schrift #15151B, Aktion Violett #5B2BB5 flach (kein Verlauf), Farbe sonst nur als Urteil
  (Palette in Parts.swift). Start = großer Satz „Für mich ohne …“ (Person antippbar) + Sucher 220 pt mit vier Ecken +
  Textverweise „Speisekarte“ / „Gericht erfragen“. Flache Leiste mit Namen, kein Kamera-Zusatzknopf. Allergene als Text.
  Test `testStartSentence`.
- **D2 Markenzeichen „angestrichenes Etikett“:** LabelMarks.swift + CheckReport.swift. Kopf „Nicht für dich“ 34 fett rot + eine
  Zeile „Schalenfrüchte, Kiwi · Spuren: Erdnüsse, Sesam“. Zutatenliste als Fließtext 20 pt, Treffer rot, Spuren gelb, Rest grau,
  nicht gelesene Stelle als schraffierte Lücke. Die alten Treffer-Kästen, Pillen und der Verlaufskasten sind weg.
  Tippen auf einen Balken: PhotoSpotView.swift sucht das Wort mit der Texterkennung des iPhones (Vision) und rahmt die Zeile rot.
  Test `testLabelMarking` (auch: „milk“ in „coconut milk“ wird nicht markiert).
- **D3 Bilder:** screenshots.txt neu: `3-ergebnis-stelle-im-foto` (-shotSpot), `5-karte-vollbild` (-shotCardFull). Beispielfoto
  `Resources/Samples/demo-scan.jpg` (Kopie des Müsli-Beispiels) statt lila Platzhalter. Analyse jetzt „Scan-Linie über dem Foto“.
- **D4 Produkte:** Liste sofort, keine Kennzahlen, kein Nachprüf-Block; Zeile 56-pt-Foto, Name, Treffer als rotes Wort,
  „Erneut prüfen“ in der Zeile. Filter Alle / Meiden / Ohne Treffer, Merkliste als Stern oben. „Meiden“ folgt jetzt dem Urteil
  (Spuren nur bei schwerer Allergie, vorher auch bei leichter). Test `testShelfAvoidFilterFollowsVerdict`.
- **D5 Karte:** „Vorzeigen“ öffnet Vollbild: weiß, Allergene 34 fett untereinander, roter Spuren-Satz, Sprache unten
  umschaltbar, Bildschirm hell. Nur Zielsprache im Vollbild; im Tab steht, was auf der Karte steht, in der eigenen Sprache.
  Test `testCardContentOnlyTargetLanguage`.

### Offen
- **P7 liegt im Kern:** Rückfrage bei „Alle Daten löschen“ (Text kommt aus CoreSettingsView/Kern-Strings). Die App löscht
  zusätzlich die neue Meldeliste der Erinnerung. Wunsch an den Kern steht in APP.md.
- **D3 Analyse auf Weiß liegt im Kern** (DiscoveryView hat immer schwarzen Grund). In der App nur auf „Scan-Linie“ umgestellt.
- Braucht Inhaber: Support-Adresse (P3), internationaler Name (P8), App-Symbol noch im alten Lila-Orange (nicht neu gezeichnet).
- Polnisch fehlt als Sprache der Allergie-Karte (erledigt in Lauf 2).

### Am Gerät / KI ungeprüft
- Alles Swift ist ungebaut; CI und Fotos stehen aus.
- KI ungeprüft: ob die KI den neuen Hinweis `mode` befolgt.
- Am Gerät ungeprüft: „Stelle im Foto“ (Texterkennung am echten Foto, Rahmenlage), Helligkeit im Vollbild,
  Mitteilungs-Erlaubnis nach Verbot in den Einstellungen, Mail/Teilen-Menü.

## Prüfrunde 26.12., Lauf 2 (Funktion)
Grundlage: unabhängige Nachprüfung von Lauf 1 (P1–P8 nachgeprüft, neue Fehler F1–F7). Zweig `claude/pruefung-spurenfrei`.
Swift wieder nicht gebaut (kein Mac, keine CI angestoßen). Erkennung vorher mit einem Python-Nachbau von `Detector.find`
geprüft (Tabellen direkt aus Detector.swift gelesen, mit und ohne ß→ss-Faltung): 298 Positivfälle in sieben Sprachen,
419 Alltagszutaten/Gegenproben, 63 bestehende Test-Erwartungen, alles ohne Fehler.

### Geändert
- **F1 + F7 keine falsche Entwarnung in fremden Sprachen:** Proxy `allergy.ts` liefert je Zutat `match_en` und `traces_en`
  (englische Fassung fürs Abgleichen, Pflichtfelder im strengen Schema; Proxy-Test, `npm test` 167/167). Die App gleicht immer
  Original + Übersetzung + `matchEN` ab (`Detector.texts`, `Detector.traces`). Fehlt die englische Fassung oder ist sie leer und
  ist das Etikett nicht de/en (auch: Sprache unbekannt), gibt es nie „nichts gefunden“ (`AllergenAnalysis.linesWithoutMatchText`,
  `Verdict.unmatched`, neue Texte `next.unmatched`, `verdict.unclear.unmatched`). Zweite Sicherung: `AllergenTable.foreign`
  mit den Grundwörtern der 14 Allergene auf fr/es/it/pt/nl/pl (kurze Wörter nur als ganzes Wort/Wortanfang, z. B. „lait“ nicht in
  „laitue“, „œuf“ nicht in „bœuf“; Ausnahmen wie „lait de coco“, „noix de muscade“, „grano saraceno“, „kwas mlekowy“).
  Übersetzungssprache = `AppLanguage.current` (erste Gerätesprache, das schickt der Kern), nicht mehr die App-Sprache.
  Alte gespeicherte Prüfungen ohne die Felder laden weiter (`matchEN`/`tracesEN` optional).
  Tests: `testForeignLabelSameLanguageNeverClears`, `testMatchTextIsAlwaysChecked`, `testDeviceLanguageDiffersFromAppLanguage`,
  `testStoredChecksWithoutMatchFieldStillLoad`, `testForeignWordListFalseAlarms`.
- **F2 Gruppen per Kennung:** gespeichert wird `group:lactose` usw.; Titel in allen acht Sprachen werden beim Laden umgestellt
  (`AllergyProfile.cleanedCustom`, eigenes `init(from:)` für weitere Personen). Gezeigt wird immer der Titel
  (`AllergyProfile.displayName`, auf der Karte in Kartensprache). Test `testGroupsStoredByIDInAllLanguages`.
- **F3 Decknamen:** Topfen, Schlagobers, Obers, Emmentaler, Gouda, Edamer, Feta, Pecorino, Grana Padano, Cheddar, Crème fraîche,
  Skyr, Halloumi, Paneer, Lactalbumin, dairy; Trockenei, Flüssigei, Frischei, Eischnee, Eiprodukte, Albumin, Baiser, Rührei;
  Seehecht, Pangasius, Zander, Rotbarsch, Scholle, hake, tilapia; Schalentiere, shellfish; Weichtiere, abalone, whelks;
  Graupen, Freekeh; bisulphite. Test `testHiddenNamesRound2`.
- **F4 ae/oe/ue:** zweite Suchfassung in Umschrift (`Detector.foldedUmlauts`). Test `testUmlautSpelling`.
- **F5 > 80 Zutaten:** abgeschnitten → „teilweise gelesen“ (`cleaned`). Test `testMoreThan80IngredientsIsPartial`.
- **F6 Bindestrich-Fehlalarme:** Wörter mit Bindestrich werden zusammengeschrieben, wenn sie zusammen eine Ausnahme bilden und
  diese das zweite Wort ganz abdeckt (`joiningHyphenated`); „Haselnuss-Milchschokolade“ bleibt Milch. Neue Ausnahmen
  (Cashewmilch, Mangobutter, Butterpilze, Schneckennudeln, Nussschinken, pine nuts …), „cod“ nur als ganzes Wort.
  Test `testHyphenFalseAlarms`.
- **P1 Rest:** geänderte Zeilen werden auch vermerkt, wenn App und Etikett dieselbe nicht-de/en-Sprache haben
  (`correctionNeedsCare`); geänderter Spuren-Satz ebenso. Test `testCorrectionSameForeignLanguageIsMarked`.
- **P5 Rest:** APP.md-Datenblatt nennt die erste Gerätesprache und die englische Fassung je Zutat.
- **P6 Rest:** nach Verbot bleibt der Wunsch gemerkt (`RecheckReminder.pausedKey`, `synced`), nach späterer Erlaubnis ist
  der Schalter von selbst wieder an. Test `testReminderComesBackAfterPermission`.
- **P7:** eigener Text über `AppConfig(texts: ["settings.delete.message": …])` in 8 Sprachen, Kern unverändert.
  Test `testDeleteMessageIsOwnText`.
- **P8:** Allergie-Karte auf Polnisch (jetzt 10 Sprachen, „neun“ in den Texten auf „zehn“). `testCardLanguagesAreComplete`.

### Geänderte bestehende Tests (fachlich überholt)
- `testItalianCorrectionNeverClearsMilk`: „latte scremato“ erkennt jetzt die Wortliste → Milch „enthält“ statt „unklar“;
  der Hinweis auf die unübersetzte Zeile wird mit einem Fisch-Profil geprüft.
- `testLabelMarking`: „Latte“ wird jetzt als Wort markiert; das Beispiel „Treffer nur über die Übersetzung“ nutzt „Besciamella“.
- `testCardLanguagesAreComplete`: 10 statt 9 Sprachen.

### Offen / ungeprüft
- Swift ungebaut; CI steht aus. Proxy-Änderung wirkt erst nach Veröffentlichung des Proxys (Hauptchat).
- KI ungeprüft: ob `match_en` zuverlässig und vollständig kommt (ohne bleibt das Urteil bei fr/es/it/pt/nl/pl nur „unklar“).
- Wortlisten der sechs Sprachen und die polnische Karte: Muttersprachler gegenlesen.

## Prüfrunde 26.12., Lauf 3 (Funktion)
Grundlage: unabhängige Nachprüfung von Lauf 2 (Stand af5bca713, neue Fehler G1–G10, Reste D7/D10). Swift nicht gebaut (kein
Mac, keine CI angestoßen). G1–G4 vorher im Python-Nachbau von `Detector.find`/`findCustom` geprüft (Tabellen und Sperrliste
direkt aus Detector.swift gelesen): alte Sätze 298 Positiv / 419 Gegenproben / 129 englische Alltagszutaten / 97 bestehende
Test-Erwartungen weiter ohne Fehler; neu 78 Treffer-Fälle und 99 Gegenproben in acht Sprachen; Vergleich alt/neu über
1169 Alltagswörter: 55 neue Treffer (alle gewollt bis auf „Creme“ allein, s. u.), 23 entfallene (alle Fehlalarme);
eigene Einträge: 54/54 Komposita/Mehrzahl (vorher 27/54), 138 typische Einträge × 956 Alltagswörter → 94 neue Treffer,
davon rund 11 Namensvettern (Süßkartoffel, Kreuz-/Schwarzkümmel, Sternanis, Kichererbsen, „cherry tomatoes“ bei „Cherries“).

### Geändert
- **G1 eigene Einträge** (`Detector.customStem`, `findCustom`): Endungen -n/-en/-e/-s, engl. -es/-ies/-y werden abgeschnitten
  (Grundform mindestens 4 Buchstaben, „Mais“ bleibt). Ab 5 Buchstaben irgendwo im Wort („Röstzwiebeln“), bei 4 am Wortanfang
  oder Wortende („Zuckermais“, „Bierhefe“), kürzer nur am Wortanfang. Sperrliste `customClashes` gegen Wörter, in denen die
  Grundform zufällig steckt (Ananas/bananas, Apfel/Granatapfel, Wein/Wildschwein, Reis/Wassereis, Erbsen/herbs, Hirse/Hirsch …).
  Hinweis in `profile.custom.footer` (8 Sprachen). Test `testCustomEntriesInCompoundsAndPlural`.
- **G2 Ausnahme mitten im Wort:** neue Liste `overrides` („Milchschokolade“, „milk chocolate“) gilt trotz Ausnahme, aber nur
  innerhalb eines Abschnitts (`Detector.sections`: Komma, Klammer usw. trennen). „Kokosmilchschokolade“, „coconut milk chocolate“
  → Milch; „Kokosmilch“, „Kokos-Milch“, „Füllung (Kokosmilch, Schokolade)“ → nichts. Auch für die Laktose-Gruppe.
  Abweichung vom Vorschlag „nur am Wortende“: der hätte „Buchweizenmehl“ zu Gluten gemacht und „coconut milk chocolate“ nicht
  erkannt. Test `testExclusionInsideWordKeepsMilk`.
- **G3 Decknamen:** Camembert, Brie (ganzes Wort), Raclette, custard, Eischaum, Mayo, Aioli, meringue, Brot/Brote/bread (ganzes
  Wort) + Zwieback, Croutons, Weißbrot, Toastbrot, Brötchen u. a.; Matjes, Heilbutt, Karpfen, Wels (ganzes Wort), Barsch, Dorade,
  Sprotten, Kaviar, bonito, halibut, sea bass, plaice, carp (ganzes Wort), catfish, caviar, „sole“ nur als dover/lemon sole,
  sole fillet; Kaisergranat, mollusk, „schweflig“; fremd crème/comté (ganzes Wort), latticell, calmar, amendoin, kasza manna.
  Gegenproben: Brotaufstrich, Brotgewürz, glutenfreies Brot, breadfruit, pomodori secchi al sole, girasole, Carpaccio, Welsh,
  Auberginen-/Linsenkaviar, Kaviarlinsen, custard powder/apple, crème de marrons/cassis/coco, creme vegetal, vegane Mayo.
  Test `testHiddenNamesRound3`.
- **G4 Fehlalarme:** Ausnahmen schmalz, feinkörnig, en grano/grano de, eierschwamm, tamarind, wasserkefir/water kefir,
  butterfly, ungeschwefelt/nicht geschwefelt, crab apple, 15 Gebäckschnecken. Gegenproben bleiben Treffer (Butterschmalz =
  Milch, Malzextrakt, geschwefelte Aprikosen, Kefir, Tamari, Austernsoße). Test `testFalseAlarmsRound3`.
- **G5** (`AllergenAnalysis.linesWithoutMatchText`): englische Fassung = fremder Text zählt wie keine (außer reine E-Nummern,
  `isENumber`), auch beim Spuren-Satz. Test `testCopiedMatchTextCountsAsMissing`.
- **G6** (`RecheckReminder.plans`): Sammel-Mitteilung je geplantem Tag statt „morgen“; erste behält die Kennung `overdue`.
  Test `testCollectiveReminderNextMorning`.
- **G7:** `reschedule` fragt die Erlaubnis ab und vermerkt ohne Erlaubnis nichts (`announcedToStore`); Abgleich von Schalter und
  Erlaubnis (`syncPermission`) jetzt auch beim App-Start und bei jeder Rückkehr (RootView), nicht nur im Profil.
  Test `testReminderNotMarkedWithoutPermission`.
- **G8:** Kontextmenü in „Produkte“ fragt nach und nennt die Anzahl (`shelf.delete.*`); im Detail „Nur diese Prüfung löschen“
  oder „Alle löschen (n)“, Text sagt, dass ältere bleiben (`detail.delete.*`). Test `testDeleteTextsNameTheCount`.
- **G9:** neues Feld `Check.formatVersion` (neue Prüfungen 3, ältere ohne). Beim Laden einer älteren Packung, ganz gelesen und
  ohne KI-Befund (so sah jede vor Lauf 1 berichtigte Prüfung aus), gilt die Liste als teilweise gelesen → „unklar“ statt „nichts
  gefunden“ (`AllergenAnalysis.migratedLegacy`). Berichtigte und unberichtigte sind nicht zu unterscheiden; Treffer bleiben.
  Test `testLegacyCorrectedChecksNeverClear`.
- **G10:** „Erneut prüfen“-Symbol rot bei schwerer Allergie (`ShieldView.recheckTint`). Test `testRecheckToneFollowsSeverity`.
- **D7:** APP.md und SOLL.md: Allergie-Karte in zehn Sprachen. **D10:** Stärke-Auswahl im Profil nur Text.

### Offen / ungeprüft
- Swift ungebaut; CI steht aus.
- „Creme“ allein (deutsch, ohne Akzent) zählt jetzt als Milch, weil „crème“ ohne Akzent verglichen wird; mögliche Fehlalarme
  bei pflanzlicher „Creme“. „Mayonnaise vegan“ (Reihenfolge) bleibt Ei. Verpasst: „Welse“-Zusammensetzungen außer Welsfilet,
  „Kiwi“ mitten im Wort („Goldkiwistücke“), „sole“ allein im Englischen.
- Am Gerät ungeprüft: Rückfragen beim Löschen, Abgleich der Erlaubnis beim Start, Umstellung älterer Prüfungen.
- D9 (VARIANTEN.md auf cznay1) und P3 (Support-Adresse) liegen nicht bei diesem Zweig.

## Prüfrunde 26.12., Lauf 2 (Design)
Grundlage: Design-Nachprüfung Lauf 1 (Bilder 8c2b807ae), Aufgaben D6–D11 und „Nebenbei“. Kern unverändert. Swift ungebaut
(kein Mac, keine CI angestoßen). `scripts/check_strings.py`: OK.

### Geändert
- **D6 Farbe beruhigt nie:** neuer Ton je Befund `MarkTone` (`Parts.swift`): bei `tracesMatter` (schwere Allergie) sind Spuren
  und „möglich“ rot mit gestrichelter weißer Innenlinie 1 pt (Strich 3, Lücke 2, `MarkFill`/`MarkDot`), „enthält“ rot ohne Linie.
  Ohne schwere Allergie Spuren gelb #F2B705, „möglich“ deckend hellgelb #FBE38E (kein durchscheinendes Oliv mehr).
  Aufrufer: `CheckReport.wordView`, `reasonsList`; Urteil „unklar“ mit Treffern bei schwerer Allergie rot (`VerdictStyle`);
  Listenzeile „Möglich: …“ (Pad Thai) rot (`CheckRow.line`); „Erneut prüfen“ in Zeile und Detail rot bei schwerer Allergie.
  Neues Bild `3-ergebnis-mia` (Startargument `-spurenfrei.activePerson mia`, wird nicht gespeichert); Mias Beispielprofil hat
  dafür Erdnüsse dazu (Milch, Eier, Erdnüsse, nicht schwer). Test `testMarkColorFollowsSeverity`.
- **D7 Begrüßung:** `.showcase(imageName: "welcome_label", …)` statt Schild + drei Haken; Bild selbst gezeichnet
  (`welcome_label.py`, 1080×570, Asset `welcome_label.imageset`, deutsches Etikett mit Haselnüsse/Kiwi rot, Erdnüssen gelb),
  zwei Zeilen (`q.welcome.l1/l2`), Fußzeile einzeilig (`q.welcome.foot`), Untertitel ein Satz. Datenschutz-Satz `q.welcome.b3`
  entfernt (steht in der Zustimmung vor dem ersten Foto). „zehn Sprachen“ steht nur noch im Schutzplan (stimmt: 10 Kartensprachen).
  Test `testWelcomeShowsMarkedLabel`.
- **D8 Prüfen-Start:** Satz 28 pt fett (mit Dynamic Type), höchstens 3 Zeilen (bei Bedienungshilfen-Größen unbegrenzt),
  `minimumScaleFactor(0.85)`, keine Silbentrennung (Wortverbinder U+2060 zwischen den Buchstaben, `ShieldView.unhyphenated`;
  VoiceOver liest den Satz ohne). `Allergen.shortTitle` („Nüsse“) nur hier. Sucher-Ecken 2 pt. „Du hast es …“ bei einem
  Produkt (`home.recheck.sub.one`, `ShieldView.recheckDetail`). Test `testStartSentenceShortNamesAndSingular`.
- **D9 Bezahlseite:** `.spotlight` → `.calm` (VARIANTEN.md auf cznay1: `.calm` für weitere Apps mit eigener Farbe, Menüleiste und
  Einstieg; Spurenfrei: Violett, `classic`, `planThenPaywall`, anders als Wiederwert). Untertitel auf einen Satz gekürzt, „was gratis
  bleibt“ als eigener Satz (`freeNote` = `paywall.free`). Test `testPaywallIsCalm`.
- **D10 Handwerk:** Stärke-Auswahl ohne Symbole; Symbole Eier `frying.pan.fill`, Weichtiere `fossil.shell.fill`, Stärke „Allergie“
  `exclamationmark.circle.fill` (kein Doppel mehr mit Erdnüssen `allergens`). Schutzplan: eigene Zeilen statt `RoadmapView(.cards)`
  (Ziffer `.headline` violett, Titel `.headline` #15151B, Text `.subheadline` #5E6370, nichts ausgegraut). `onAccent` dunkel #15151B
  im Dunkelmodus (auf #9E82EC 5,9:1; Weiß war 3,1:1), hell weiter Weiß (8,5:1). Test `testSymbolsUniqueAndSeverityWithoutSymbols`
  (prüft auch, dass es die Symbole auf dem Gerät gibt).
- **D11 Produkte:** eine Zeile je Produkt (Marke + Name, `ShelfGroup.make`), neueste Prüfung zählt für Urteil und Filter,
  „3× geprüft · zuletzt …“ (`shelf.row.count`); Löschen in der Zeile löscht alle Prüfungen des Produkts. Vorschaubild 44 pt mit
  hellem Rand, Titel klein (`.inline`), Stern/Teilen `.topBarTrailing`. Test `testShelfGroupsByBrandAndName`.
- **Nebenbei:** „Stelle im Foto“ öffnet halbhoch (`.presentationDetents([.medium, .large])`); nicht markierte Zutaten hell
  #6B7080 (4,9:1 statt 3,2:1), dunkel unverändert #8A8F9A.

### Offen / liegt im Kern
- Kern: deaktivierter Weiter-Knopf im Fragebogen, größte Schrift von X/Untertitel der Bezahlseite, X-Kontrast (Kern zeigt
  `readableSecondary` auf `.thinMaterial`), ob beide Abos bei `.calm` ohne Scrollen sichtbar sind und Violett ≤ 8 % bleibt.
- Abzeichen im Profil („fraglich“): nicht geändert, Entscheidung offen.
- VARIANTEN.md-Zeile für Spurenfrei (floating/checklist/none/gradient) passt seit Lauf 1 nicht mehr zum Code; Eintrag macht der
  führende Strang.
- Am Gerät ungeprüft: Wortverbinder verhindert die Trennung wirklich; Symbole `frying.pan.fill`/`fossil.shell.fill` (Test prüft);
  Lage des roten Rahmens in „Stelle im Foto“ bei halber Höhe; Abnahme per Pixel (0 Pixel #F2B705 in 3-ergebnis) erst mit neuen Bildern.

## Prüfrunde 27.12., Lauf 3 (Design)

Grundlage: Design-Nachprüfung Lauf 2 (Bilder b6c37b099, Noten 7 · 7 · 8 · 7 · 6). Umgesetzt D12–D16 und „Zusätzlich“; D17 liegt im Kern.

- **D12 Prüfbericht:** `MarkedWord` hat `lead` (Satzzeichen davor), `text` (nur das Wort) und `tail` (Satzzeichen, Komma,
  Leerzeichen); `MarkedWord.split`, `full` = Fließtext wie vorher. Balken nur ums Wort, 3 pt Innenabstand, Ecke 3 pt
  (`MarkFill.cornerRadius`), Rest unmarkiert daneben. Test `testMarkedWordKeepsPunctuationOutsideTheBar`; `testLabelMarking`
  prüft das Komma jetzt im `tail` (Fließtext unverändert).
- **D13 Begrüßung:** `welcome_label.py` Grund #F6F7F9 (Palette.surface, vorher #FBFAF6), „Zutaten“ statt „ZUTATEN“, Balken wie D12
  (3 pt, runde Ecke 3 pt); Bild neu erzeugt.
- **D14 Begründungen:** `reason.contains` = „%1$@ zählt zu %2$@“ (Zutat ohne Prozentklammer, `AllergenCheck.shownName`; Allergen
  mit Anzeigenamen), `reason.traces` = „Kann Spuren enthalten: %@“ (Anzeigename; DE bewusst mit Doppelpunkt statt „Spuren von %@
  angegeben“, sonst „Spuren von Erdnüsse“), EN „May contain traces of %@“, `reason.unsure` ohne Anführungszeichen, alle 8 Sprachen.
  Test `testReasonsUseDisplayNames`.
- **D15 Prüfen-Start:** Leistentitel weg (`.toolbar(.hidden, for: .navigationBar)`, oben 16 pt), Gratis-Zähler im Sucher unter dem
  Untertitel (Sucher `minHeight` 220), Notfall vor den ruhigen Zeilen, „Alle Prüfungen“ nur ohne Erneut-Zeile → höchstens 6 Gruppen.
  Symbol der Erneut-Zeile in Tinte (`ShieldView.recheckSymbolColor`); der Hinweis in der Produktzeile bleibt rot/bernstein
  (`recheckTint`). Test `testRecheckSymbolIsInk`.
- **D16 Schutzplan:** `plan.sub`, `plan.watch.empty`, `plan.footer` in `Color.readableSecondary` statt `.secondary`.
- **Zusätzlich:** Karte „Gleiche Allergene wie am …“ steht unter den Begründungen und nur bei einer früheren Prüfung an einem
  anderen Tag (`CheckReport.showsSameCard`, Test `testSameCardOnlyForEarlierDay`); „Rezeptur geändert“ bleibt oben. Ergebnis-Leiste
  mit Hintergrund (`.toolbarBackground(.visible, for: .navigationBar)`).

### Offen
- D17 (Kern): Zustimmung, Profil-Grund, Bezahlseite, Onboarding-Preisfuß, Knopf auf Stärke-Seite.
- Am Gerät/in neuen Bildern ungeprüft: ≥ 4 px Weiß zwischen Balken und Folgewort, keine angeschnittene Zeile y 790–812 auf dem Start,
  Zurück-Knopf aus dem Start in den Verlauf trotz ausgeblendeter Leiste.

## Prüfrunde 27.12., Lauf 4 (Funktion)

Grundlage: Funktions-Nachprüfung Lauf 3 (Stand 4a7e72284, N1–N12). Alle Punkte umgesetzt; Regeln vorher im Python-Nachbau
geprüft (546 Erwartungen der Swift-Tests grün, de/en 624 Treffer-Fälle: 17 statt 51 verpasst, davon 5 bewusst „möglich“;
fremd 530: 12 statt 45 verpasst; Alltag 1255 Zutaten: 1 neuer Treffer „Gnocchi aus Kartoffeln“ (Gnocchi enthalten fast immer
Weizenmehl, gewollt); eigene Einträge 170 × 1328 Alltagswörter und 175 fremdsprachige Einträge × 1283 fremde Wörter: 0 neue
Fehlalarme als „enthält“, 17 neue „möglich“, alle geprüft).

- **N2 Laktose:** `IntoleranceGroup.allergen = .milk`: Die Gruppe zählt jeden sicheren Milch-Treffer mit (Käse, Frischkäse,
  Butter, Mozzarella, fremdsprachige Wörter). Ghee/Butterschmalz zählen mit (lieber Treffer). Galaktose ausgenommen.
  Test `testLactoseGroupIncludesCheeseAndButter`.
- **N1 eigene Einträge:** `Detector.customStatus` (enthält/möglich/nichts). Grundform mit 4 Buchstaben mitten in einer
  Zusammensetzung (mind. 3 Buchstaben davor) = „möglich“, mit 3 Buchstaben nur mit mind. 3 Buchstaben davor und danach
  („Grünteeextrakt“, nicht „Kreuzkümmel“ für „Mel“). `customStem` versucht die nächste Endung („Rüben“ → „rube“) und kürzt
  „-körner“ → „korn“. Fehlfreunde in `customClashes` (Ente/Pigmente, al dente; Mango/Mangold; Honig/Honigmelone; Corn/acorn;
  Rice/licorice, price; Lime/sublime; Gin/ginger, virgin; Ham/hamburger; Malz/Schmalz; Kohl/Kohlensäure; Oat/coating; …).
  Neue Begründung `reason.custom.possible` (8 Sprachen), Markierung „möglich“ im Etikett. Test `testCustomShortStemsInsideWords`.
- **N3 gleichlautend:** `AllergenAnalysis.sameInEnglish`/`isSameInEnglish`: „water“, „chocolate“, „dextrose“, „paprika“ …
  gelten als übersetzt. Nicht darin: Wörter, hinter denen ein Allergen stecken kann (pasta, pesto, hummus, curry, wasabi).
  Test `testSameSpellingCountsAsTranslated`.
- **N5 Fehlalarme:** `Detector.withoutNegations` (nach den Ausnahmen): Wörter auf „-frei…“, „… free“ (nicht „free range/run/
  from“), „non …“. Eier: „freier“; Erdnuss: „arachidon“; Milch: „galactos“; Gluten: „maltol“. „non-dairy creamer“ bleibt
  über „creamer“ Milch (oft Caseinat). Test `testFreeWordsAndLookalikesAreNoHits`.
- **N4 Decknamen:** Milch (Gorgonzola … Béchamel), Ei (Spiegelei, Eiprotein, ovoalbumina, maionese/mayonesa/majonez), Gluten
  (Panko, Teigwaren, Nudeln mit Ausnahmen Reis-/Glas-/Hülsenfrucht-/Gemüsenudeln, Spätzle, Gnocchi, Brezel, Lebkuchen, „beer“
  als ganzes Wort, Paniermehl fr/es/it/nl/pl), Fisch (Hecht, Aal/Rogen ganzes Wort, Saibling, Steinbutt, Seeteufel, Brasse,
  Katsuobushi), Soja (Natto, Yuba), Nüsse (Marzipan/Nougat it/es/nl/pl/fr), Erdnuss (aardnoten, masło orzechowe).
  „grano de“ auf spanische Wendungen eingeengt (italienisch „grano del/dell'…“ ist wieder Weizen). **Offen:** pt „polvo“
  (spanisch „en polvo“ = Pulver, Test `testForeignWordListFalseAlarms`), it „besciamella“ (Tests nutzen es als unbekanntes Wort).
  Test `testHiddenNamesRound4`.
- **N6:** `Detector.overrideSections` prüft die Milchschokolade auch ohne Bindestriche. Test `testHyphenatedMilkChocolate`.
- **N7:** `PrivacyInfo.xcprivacy` nennt `NSPrivacyCollectedDataTypeDeviceID` (nicht verknüpft, kein Tracking, App-Funktion).
  Test `testPrivacyManifestDeclaresDeviceID`.
- **N8:** `Check.deleteAll(in:)` löscht jede Prüfung einzeln (Foto vorher auf nil). Test `testDeleteAllRemovesEveryCheck`.
- **N9:** Beispiel-Ergebnis: `AllergenAnalysis.isExample` (nicht gespeichert) → nie „nichts gefunden“; gespeichert wird es nur
  mit `-seedDemo YES` (Bildschirmfotos unverändert). Test `testExampleResultNeverClears`.
- **N10:** `migratedLegacy`: ältere Prüfung mit ≥ 80 Zutaten gilt als teilweise gelesen, auch mit KI-Befund.
  Test `testLegacyLongListsArePartial`.
- **N11:** `CardLanguage.groups` (10 Kartensprachen) und `introIntolerance` („Lebensmittelunverträglichkeit“ statt „-allergie“);
  nl `group.histamine` = „Histamine (aanwijzing)“ (alter Titel bleibt erkannt). Test `testCardGroupTitlesAndIntoleranceIntro`;
  `testGroupsStoredByIDInAllLanguages` erwartete für Türkisch den Titel der App-Sprache – das war der Fehler, jetzt „Laktoz“.
- **N12:** `ShelfGroup.make`: gleiche Marke und gleicher Name, aber weniger als die Hälfte gleicher Zutaten → eigene Zeile
  (`Key.variant`); eine geänderte Rezeptur mit überwiegend gleichen Zutaten bleibt eine Zeile. Test
  `testShelfSplitsVariantsWithOtherIngredients`. „Rezeptur geändert?“ und die Erinnerung vergleichen weiter nur Marke und Name.

### Offen
- pt „polvo“, it „besciamella“ (siehe N4); weitere fremde Lücken laut Nachbau: kwark, helado, mout, choco, raki, sola.
- Kompiliert nur in der CI: `NSRegularExpression` mit Lookahead (ICU), `CheckResultView.savesResult` (View-Static, Test @MainActor).

## Prüfrunde 27.12., Lauf 4 (Design)

Grundlage: Design-Nachprüfung Lauf 3 (Bilder 3719b4968, Noten 8 · 7 · 8 · 8 · 7). Umgesetzt D18–D22 und die gemeinsame
Linkskante; D23 liegt im Kern.

- **D18 Prüfbericht gedrängter:** `CheckReport.lineSpacing` 2 (vorher 6), `CheckReport.wordVerticalPadding` 1 (vorher 3) für markierte
  und unmarkierte Wörter; gestrichelte Innenlinie `MarkFill.dashLineWidth` 1,25, `dashPattern` [4, 3], `dashInset` 2. Test
  `testReportIsDenser`.
- **D19 Prüfen-Start eine Textspalte:** „Speisekarte · Gericht erfragen“ steht im Sucher unter dem Gratis-Zähler (15 pt halbfett,
  Violett, mittig, `ShieldView.modeLinkSize`); eigener Bereich darunter weg. Der Sucher ist jetzt ein `ZStack`: Fläche per
  `onTapGesture` und der Inhalt als Knopf starten die Zutatenliste, die beiden Verweise sind eigene Knöpfe (`.borderless`).
  Notfall-Zeile hat dieselbe Form wie die Erneut-Zeile (`lineRow` ohne Pfeil, Tinte) und steht mit ihr in einer Spalte
  (`lines`); Symbolspalte `ShieldView.symbolColumn` 56 pt = Packungsfoto der `CheckRow`. Test `testStartLinesShareOneColumn`.
- **D20 Karte-Vorschau:** `AllergyCardScreen.PreviewStyle`: weiß #FFFFFF auch dunkel (`.environment(\.colorScheme, .light)`),
  Rand 1 pt #ECEDF0, Ecke 20, Innen 20, oben 13 pt halbfett #5E6370 „Allergie-Karte · Deutsch“ (`card.preview` in 8 Sprachen neu,
  „Das steht auf der Karte“ weg), Allergene 24 pt fett #15151B, roter Satz 15 pt halbfett #C81E2C, −1,5°, Schatten y 6 r 16 8 %.
  Größen per `@ScaledMetric`. Test `testCardPreviewIsWhiteCard`.
- **D21 Produkte eine Steuerzeile:** Segment-Filter weg, `Menu` mit `line.3.horizontal.decrease` in der Leiste (gefüllt
  `…circle.fill`, solange ein Filter gilt; `ShelfView.filterSymbol`). Personen-Chips nur bei mehreren Personen, Abstand 8
  (`ShelfView.chipSpacing`). Test `testShelfFilterMenuSymbol`.
- **D22 Profil:** Abzeichen-Abschnitt entfernt (`ProfileScreen.showsBadges = false`). `BadgeStore`, `Achievements`, die Feier
  beim Freischalten und das Zurücksetzen beim Löschen bleiben. `profile.section.badges` ist jetzt unbenutzt (nur Hinweis).
- **Linkskante:** `AppLayout.edge` = 20 für Prüfen, Schutzplan, Ergebnis, Produkte, Produkt-Verlauf und Karte. Die Karte setzt ihren
  Titel selbst in den Inhalt (Systemleiste ausgeblendet, oben 16 pt) wie Prüfen. Test `testProfileWithoutBadgesAndCommonEdge`.

### Offen
- D23 (Kern): Zustimmung, Fragebogen-Untertitel-Kontrast, Preis-Fuß, ✕ bei größter Schrift, Bezahlseite Mitteilungszeile.
- Profil-Titel (19 px) und Fragebogen (26–27 px) kommen aus dem Kern (`CoreSettingsView`, `OnboardingFlow`): nicht angeglichen.
- Bezahlseite „7 Tage gratis“ 4× (Kern).
- In neuen Bildern ungeprüft: Zeilenabstand ≤ 31 px, letzte Begründung oberhalb y 790, Produkte erstes Produkt y ≤ 250 px,
  Titel-Kanten gleich (±1 px), Tippfläche des Suchers neben den Verweisen.

## Prüfrunde 27.12., Lauf 5 (Funktion)

Grundlage: Funktions-Nachprüfung Lauf 4 (Stand 9baf0b660), Befunde K1–K7. Alle umgesetzt, mit Tests. Nicht kompiliert (kein Mac,
CI nicht angestoßen).

- **K1 Falsche Entwarnung durch Verneinung:** `Detector.haystacks` arbeitet jetzt je Abschnitt (`Detector.sections`: Komma,
  Klammer, Strichpunkt, Doppelpunkt, Schrägstrich, „|“); Ausnahmen und Verneinungen greifen nie über eine Abschnittsgrenze.
  „free-…“ als Wortverbindung wird vorher zu „free0 “ (`markingFreeCompounds`) und verneint nichts; ohne Bindestrich gilt „free“
  vor `freeContinuations` (of, from, flowing, roaming, caught, swimming, living, range, run …) nicht als Verneinung. Die
  Ausnahmen „milk free“, „dairy free“, „lactose free“, „soy free“, „soya free“, „gluten free“ (und „lactose free“ der
  Laktose-Gruppe) sind entfernt: Als Teilwort-Ausnahme schluckten sie „milk free of antibiotics“; die Verneinungs-Regel deckt
  sie ab. Test `testNegationStaysInsideItsSection`; N5-Gegenproben (`testFreeWordsAndLookalikesAreNoHits`) unverändert.
- **K2 Spuren bei unvollständiger Liste:** `AllergenCheck.verdict` hebt „Spuren möglich“ auf „unklar“, wenn die Liste nicht ganz
  geprüft ist (`AllergenCheck.listIncomplete`: teilweise/nicht lesbar, keine Zutaten, Gericht/Speisekarte, Zutatenzeilen ohne
  Übersetzung oder Abgleich-Fassung; der Spuren-Satz selbst zählt nicht). Bei schwerer Allergie bleibt es „meiden“ (rot).
  Test `testTracesWithIncompleteListAreUnclear`.
- **K3 Name der Person:** `VerdictStyle.personHeadline` nennt bei jeder anderen Person den Namen in jedem Urteil
  (`verdict.none.for`, `verdict.traces.for`, `verdict.unclear.for`, `verdict.noProfile.for`, 8 Sprachen). Test
  `testOtherPersonNamedInEveryVerdict`.
- **K4 Wortlücken:** swordfish, monkfish, whitefish, Worcestershire (Fisch); crawfish; cockles; filberts; monkey nuts (Erdnuss,
  bei Schalenfrüchten ausgenommen); graham, farina (mit Ausnahmen für italienisches Mehl aus Reis, Mais, Kichererbsen …),
  noodle (mit Ausnahmen für Reis-, Glas-, Buchweizen-, Gemüsenudeln), udon, matzo/matzah, Pumpernickel; hummus, halva (Sesam);
  Laktoglobulin/lactoglobulin, kwark (Milch); pangrattato; pt „polvo“ als ganzes Wort (ohne „en polvo“, „polvo de/para“).
- **K5 Fehlalarme:** Butternusskürbis (Milch, Schalenfrüchte), buttercup squash, Ei-Ersatz/Eiersatz, egg replacer („egg substitute“
  bleibt Treffer, oft Eiklar); eigene Einträge: „Erbse“ nicht in Kichererbsen, „Nuss“ nicht in Muskatnuss, „Nut“ nicht in
  nutmeg (`customClashes`). Test `testHiddenNamesAndFalseFriendsRound5`.
- **K6 Sorten überall getrennt:** `ShelfGroup.group(of:in:)`/`others(of:in:)`; „Rezeptur geändert“ (`ShelfInsights.previous`),
  Erinnerungen (`latestPerVariant`, Mitteilungs-Kennung je Zeile, `RecheckReminder.plans`), `recheckedProducts` und „Alle
  löschen“ im Detail laufen über dieselbe Gruppierung. Test `testVariantsStaySeparateEverywhere`.
- **K7:** `Household.combined` entfernt; Test heißt jetzt `testHouseholdActive` (Prüfungen dazu entfallen mit dem Code).
- **Nachbau** (Python, `port.py` angepasst): 129/129 einzeln lesbare Swift-Prüfungen gleich; Prüfer-Proben 234 → 4 Abweichungen (vorher 32;
  übrig: „frei von Gluten“ und „dairy-free cheese alternative“ als Fehlalarm, it „pasta“, „pane“ ohne Treffer); Alltag 416 →
  0 der 5 Fehlalarme (9 Treffer sind echte Allergene, dazu „senza formaggio“); 55 Verneinungs-Proben ohne Fehler; Vergleich alt/neu
  über 1456 Texte: kein Treffer verloren außer den 6 gewollten (K5, monkey nuts bei Schalenfrüchten).

### Offen
- Mitteilungs-Erlaubnis und Planen mit iOS selbst bleiben ohne Test (nur die reine Rechenlogik ist getestet).
- „Rezeptur geändert“ vergleicht nur noch innerhalb einer Sorte: Eine Rezeptur, bei der sich mehr als die Hälfte der Zutaten
  ändert, gilt als neue Sorte und löst keinen Hinweis „Rezeptur geändert“ aus.
- Untertitel wie „Etwas könnte deine Allergene enthalten“ nennen noch keinen Namen (nur die Überschrift).

## Prüfrunde 27.12., Lauf 5 (Design: Entwurf Beleg)

Grundlage: Stillstand Design nach zwei Läufen → drei Entwürfe, blinde Wahl (B „Beleg“ 36 vor A 33, C 31), Pflicht-
Verbesserungen 1–6 und „Übernehmen“ (`entwurf-wahl.md`), offene Punkte D24–D29 der Nachprüfung Lauf 4. Nicht kompiliert
(kein Mac, CI nicht angestoßen).

- **Farben (Punkt 4):** Akzent Petrol `#0E5A6E` (dunkel `#62B8CC`, Schrift darauf `#0B1418`) statt Violett, in
  `Recipe.swift` (`petrolUI`/`onPetrolUI`) und `AccentColor`. Grund kühlgrau über `backdrop: .grouped` (Kern-Grau
  `#F2F2F7` statt `#F4F6F8`), Papier `Palette.paper` Weiß (dunkel `#1C1F24`) mit Schatten 1/3/6 %. Alle Werte als
  `PaletteValues` (UIColor hell/dunkel), damit Tests sie je Modus prüfen. Knöpfe abgerundet statt Kapsel (Ecke 16, 56 hoch).
- **Sicherheitsfarben:** Rot `#C4161C` nur für Treffer; enthalten = rosa Fläche `#FBD5D8` (dunkel `#5A1A1F`) mit 2-pt-
  Unterstrich; Spur bei schwerer Allergie rot gestrichelt (2 pt, 4/3) ohne Fläche; sonst Gelb wie bisher. „Kein Treffer“
  Blaugrau `#5B6B7D`, ohne Zeichen, nie Grün (`MarkTone`, `MarkFill`, `VerdictHeader`).
- **Prüfbericht als Beleg (Punkte 1–3, 5):** `CheckReport` ist ein Bon: Kopf in SF Mono 12 (`bon.head`, Datum · für wen,
  Sprachwechsel rechts), Urteil 40 pt heavy in Tinte mit rotem `xmark.octagon.fill` davor, Zutaten SF Pro 17 („Zutaten:“
  fett), Abgleich-Zeilen mit Punktlinie (`ReceiptLine`, Ergebnis 13 pt halbfett), „Kein Versprechen“-Kasten gerade,
  1 pt gestrichelt, Ecke 12, innen 16; Zackenkante 6×4 nur unten (`ReceiptShape`, wächst mit). Druckschlitz über dem
  frischen Beleg. Zusammenfassung unter dem Urteil nur noch ohne Zutatenliste (keine Wiederholung).
- **D24:** Knopfleiste ohne `.bar`, Seitengrund + 0,5-pt-Linie, innen 12/8, unten 40. **D25:** Begründung nur bei Deckname,
  Klammer-Zutat oder KI-Vermutung, Spuren-Zeilen ohne (`CheckReport.detail(for:)`), Berichtigen im Beleg unten.
- **Start (Punkt 6, D26):** weiße Karte mit dunklem Sucher (180 hoch), einzigem Hauptknopf und Guthaben in Mono; darunter
  Liste mit Zeilen ≥ 56 pt: Notfall-Karte oben (öffnet den Tab Karte; bei schwerer Allergie mit Notfall-Hinweis), Speisekarte,
  Gericht erfragen, ggf. erneut prüfen; „Letzter Beleg“ als Bon-Abriss mit bis zu drei Markierungen. D26 geht darin auf.
- **Karte (Übernehmen):** Untertitel „Zum Vorzeigen · n Sprachen · ohne Internet“, Nummern 01… in Mono, Allergene heavy,
  Punktlinien (Vorschau und Vollbild), Sprach-Kapseln in Petrol/Papier. **D28:** ein Personen-Symbol, drei Fußtexte ≤ 60
  Zeichen in 8 Sprachen, Abstand unten 40. **D29:** Stärke-Hinweis eine Zeile (≤ 48 Zeichen).
- **Produkte (D27):** großer Titel; zwei Sorten mit gleichem Namen zeigen „Sorte mit …“ (`ShelfGroup.variantNote`). Ursache der
  doppelten „Knusper-Müsli Beere“: die Beispieldaten (alte Fassung teilte nur 5 von 11 Zutaten → eigene Sorte); jetzt 7 von 11.
- **Begrüßungsbild:** `welcome_label.py` zeichnet den Beleg (Mono-Kopf, Textmarker, gestrichelte Spur); Bild neu erzeugt.
- **Tests:** `testReportIsDenser` (Strich 2 pt statt 1,25, Einzug entfällt), `testStartLinesShareOneColumn` (Spalte 32 statt
  56, Zeilen ≥ 56, Notfall-Karte oben) fachlich angepasst; neu: Petrol in beiden Modi, Sicherheitsfarben, Urteilsfarben,
  Abgleich-Zeilen/D25, Beleg-Kopf/Kasten, Sorten-Unterzeile, Fußtexte in 8 Sprachen, Bon-Abriss.

### Abweichungen von docs/VARIANTEN.md (Zeile Spurenfrei)
Menü classic (Zeile: floating), Einstieg planThenPaywall (planThenMain), Bezahlseite calm (spotlight), Analyse beam (checklist),
Rahmen corners (none), Karten outlined (filled), Knöpfe rounded, solid (capsule, gradient; rounded ist neu in Lauf 5),
Schrift default, bold (semibold). Hintergrund jetzt grouped = wie die Zeile. Eintrag in VARIANTEN.md nur über den führenden Strang.

### Offen / Kern-Wünsche
- Kern: eigene Grundfarbe statt `systemGroupedBackground` (Entwurf `#F4F6F8`); zweite Schriftart (Mono) für Kern-Bausteine;
  Menüleiste und Bezahlseite auf grauem Grund in den Bildschirmfotos prüfen.
- Teilen-Knopf „Beleg als Bild“ aus dem Entwurf ist nicht gebaut (App-Funktion, später).

## Prüfrunde 27.12., Lauf 6 (Funktion und Design)

Grundlage: Nachprüfung Lauf 5 (Stand 819c26997), Funktion M1–M9, K3-Rest, D25-Rest; Design D30–D34. Nicht kompiliert (kein Mac,
CI nicht angestoßen). Neue Tests heißen `testLauf6…`.

- **M1 (falsche Entwarnung):** `customClashes["rind"]` nur noch echte Rinden (Zimt-, Baum-, Käse-, Brot-, Eichen-, Weiden-,
  Orangen-, Zitronen-, Chinarinde, Tamarinde) statt „rinde“; Fleisch-Einträge suchen zusätzlich nach der Tierart
  (`Detector.customMeatBase`: „Rindfleisch“ → „rind“). `testLauf6CustomBeefNotSwallowed`.
- **M2 (falsche Entwarnung):** Zweifel vor einer Verneinung (not, cannot, can't/…n't, no guarantee, may not, nicht, kein…,
  ohne Garantie/Gewähr, never, nie) hebt „… frei/free/non …“ dahinter auf, je Satz eines Abschnitts
  (`Detector.negationSections`, `undoingDoubtedNegations`). „Kein Zuckerzusatz. Glutenfrei.“ bleibt glutenfrei.
  `testLauf6DoubtedNegationIsAHit`.
- **M3:** „Das ist keine Garantie …“ (`verdict.none.sub`) steht im Kasten „Kein Versprechen“ zuerst, in Tinte
  (`CheckReport.promiseLines`); „Bei schwerer Allergie immer das Etikett selbst lesen …“ auch bei „kein Treffer“
  (`showsAskSource`). `testLauf6NothingFoundShowsWarning`.
- **M4:** KI „enthält“ + Text nur Spur → „möglich“ (Urteil „unklar“) mit Begründung `reason.traces.ai`; bei schwerer Allergie
  bleibt „meiden“ (`AllergenCheck.tracesOverruledByAI`). `testLauf6AIContainsOverridesTextTraces`.
- **M5:** Bier (auch alkoholfrei), Pils/Pilsner, Keks, Oblate, Waffel, waffle, wafer (Gluten; ohne Ingwerbier, Bierschinken,
  Bierwurst, Reis-/Mais-/Hirsewaffeln, Reiskekse, Reisoblaten); whitebait, sprat (Fisch). `testLauf6MissedNames`.
- **M6:** Lecithin/E 322 mit Herkunft allein in eigener Klammer (Sonnenblume, Raps, sunflower, rapeseed, canola, fr/es/it/pt/nl/pl)
  zählt nicht als Soja (`Detector.withoutSettledLecithin`; „Lecithine (Soja, Sonnenblume)“ und „Sojalecithin“ bleiben);
  Lupinen-, Kartoffel-, Hanf-, Hafer-, Bohnen-, Linsen-, Ackerbohneneiweiß nicht Ei; „milk thistle“, „Butterscotch Aroma/flavour“
  nicht Milch (Butterscotch allein bleibt Milch). `testLauf6FalseAlarms`.
- **M7:** Spuren-Feld zeigt ohne Übersetzung das Original (`AllergenAnalysis.tracesForEditing`); verglichen wird mit dem
  Feldinhalt; zeigte das Feld die Übersetzung, bleibt das Original erhalten und wird weiter abgeglichen; leeres Feld = kein
  Spuren-Satz. `testLauf6CorrectionKeepsTraces`.
- **M8:** schwere Allergie + Spuren + unvollständige Liste: zusätzlich „Liste nicht vollständig geprüft …“
  (`CheckReport.showsIncompleteHint`, `report.incomplete`). `testLauf6SevereTracesIncompleteHint`.
- **M9:** gespeichertes Foto 1600 px lange Kante statt 640 (`CheckPhoto.storedJPEG`, nur lokal). `testLauf6StoredPhotoResolution`.
- **K3-Rest:** Export (`ShelfView.exportVerdict`), Fehlermeldung und `VerdictDot` nennen die Person über
  `VerdictStyle.headline`. `testLauf6ExportNamesPerson`.
- **D25-Rest:** keine Begründung, wenn die Zutat das Allergen oder das Suchwort selbst ist (`CheckReport.isSelfEvident`; `Hit`
  und `Detection` tragen jetzt `source`/`term`). `testLauf6NoSelfEvidentReason`.
- **D30 (Sicherheit):** nur „enthält“ hat eine Fläche; Spur = Bernstein-Unterstrich `#B88400` 2 pt gestrichelt, Schrift
  `amberInk` halbfett; „möglich“ gepunktet ohne Fläche (`MarkTone.fill/underline/weight/dash`). Kein Leerraum vor Komma oder
  Klammer hinter einem markierten Wort (`CheckReport.markPadding`). `testLauf6TraceNeverLouderThanContains`.
- **D31:** Sucher hell `#E9EDF1` (dunkel `#2A3038`, `Palette.viewfinder`), Ecken Petrol; Unterzeilen einzeilig; Speisekarte
  und Gericht ohne Unterzeile; schwere Allergie: „Notfall: Rettungsdienst 112“ (`home.emergency.short`).
- **D32:** „Erneut prüfen“ grau (`Palette.secondaryInk`) mit Kreispfeil 11 pt.
- **D33:** „Produkte“ mit eigenem großen Titel im Inhalt auf `AppLayout.edge`, Leiste klein ohne Titeltext (Filter, Stern,
  Export, Suche bleiben). Ungeprüft im Bild: Suchfeld steht über dem Titel.
- **D34:** Hinweis zu eigenen Einträgen nur bei nicht als Gruppe übersetzten Einträgen und anderer Kartensprache, eine Zeile
  (`card.custom.hint` gekürzt, 8 Sprachen); Haftungshinweis auf der Vollbild-Karte; unten 24 pt.
- **Geänderte Tests (fachlich, Design-Entscheid):** `testMarkColorFollowsSeverity` (Gelb jetzt gestrichelt),
  Sicherheitsfarben-Test (Gelb ohne Fläche, mit Unterstrich), `testRecheckToneFollowsSeverity` (grau statt rot/bernstein),
  Start-Zeilen (Speisekarte/Gericht ohne Unterzeile, Notfall kurz), Karte unten 24 statt 40.
- **Nachbau** (Python `py/det.py`, `py/custom.py` angepasst): 161/161 einzeln lesbare Swift-Prüfungen gleich; 67/67 Lauf-6-Proben;
  Vergleich alt/neu über 1634 Texte: 24 geändert, 16 neue Treffer (alle gewollt: Bier, Waffel, Oblate, Sprotten, whitebait …),
  8 Fehlalarme weg, kein echter Treffer verloren; Alltagszutaten ohne neuen Fehlalarm.

### Offen
- Kern (D35): gesperrter Weiter-Knopf, Zustimmung, `CoreSettingsView`, Paywall größte Schrift, Ränder.
- Der Haftungshinweis der Vollbild-Karte steht in der Sprache der App, nicht in der Kartensprache (erledigt in Lauf 7).

## Prüfrunde 27.12., Lauf 7

Grundlage: Nachprüfung Lauf 6 (Stand 4c620e545, CI grün mit 108 Tests): M2-Rest, Q1–Q12, K1-Rest, P2-Rest, D31-Rest, D33-Rest,
K3-Rest, D34-Rest, fehlende Tests. Nicht kompiliert (kein Mac, CI nicht angestoßen). Neue Tests heißen `testLauf7…` (14).

- **M2-Rest (falsche Entwarnung):** Zweifel auch hinter der Verneinung: Steht im Satz ein Zweifel (auch „unable“, „impossible“,
  „unmöglich“) und ein Wort fürs Zusichern (guarantee…, garantiert, gewährleistet, assured, ausgeschlossen …), zählt jede
  Verneinung des Satzes nicht („Nut free cannot be guaranteed“, „Glutenfrei kann nicht garantiert werden“).
  „Garantiert glutenfrei“ bleibt Entwarnung. `Detector.guarantee`, `undoingNegations`. `testLauf7DoubtAfterNegationIsAHit`.
- **Q1 (eigene Einträge):** `Detector.customForms`: Endvokal it/es/pt (pomodori/pomodoro, cipolla/cipolle, mele/mela),
  -che/-ca, -ghi/-go (pesche/pesca, funghi/fungo), es „-es“ (melocotones), pt „-ões“ → „-ão“, nl „-en“ mit Doppelvokal
  (tomaten/tomaat, bananen/banaan, uien/ui, tomaat → tomat…), pl „-ki/-ka“ → „-ek“ und Stamm (truskawki/truskawek/truskawkowy,
  jabłka/jabłek). Ab fünf Buchstaben auch in Zusammensetzungen, kürzer nur als ganzes Wort; Mehrzahl-Formen aus der Einzahl nur
  ganz („Wein“ + „es“ nicht in „Rotweinessig“). Hilfsweise `sharesBase` (gleiche Grundform ≥ 4, je ≤ 3 andere Endbuchstaben,
  Wort ≥ 5) → „möglich“. Neue Fehlfreunde in `customClashes` (pesce/pesca de…, lima beans, aus Chile, Schweizer, chickpeas,
  chicory, Zwieback, zucchero, Kaffir, cocoa/coconut). `testLauf7CustomEntriesForeignForms`.
- **Q2:** „Peas“, „Figs“, „Yams“ → „pea“, „fig“, „yam“ als ganzes Wort (nicht „Reis“, „Mais“, „-ss“, „-us“).
  `testLauf7CustomShortEnglishStem`.
- **Q3:** `AllergenTable.seafood` (Meeresfrüchte in 8 Sprachen) = Krebs- und Weichtiere „möglich“; Schalentiere/shellfish
  zusätzlich Weichtiere „möglich“. Ein offenes Wort im Spuren-Satz ergibt jetzt „Spuren“ statt nichts (`Detector.match`).
  `testLauf7SeafoodIsPossible`.
- **Q4:** Ergänzungsstrich vor allem anderen (`Detector.expandingSuspendedHyphens`, Grundwörter `compoundHeads`): „Erd- und
  Haselnüssen“ → „Erdnüssen und Haselnüssen“; „Erd-“ vor anderem Wortteil wird „Erdnüsse“ („Erd- und Schalenfrüchten“).
  `testLauf7SuspendedHyphen`.
- **Q5/Q6:** Krustentier, Langust(ine); Freilandei, Bodenhaltungsei, Wachtelei, Gänseei, Entenei, Eibestandteil, Eimasse einzeln.
  `testLauf7CrustaceansAndEggWords`.
- **Q7:** Teige und Gebäck (Blätter-, Mürbe-, Hefe-, Pizza-, Strudel-, Sauerteig, Biskuit, Spekulatius, Baguette, Croissant,
  Semmel, Ciabatta, Makkaroni, Tortellini, Ravioli, Lasagne), en biscuit, cracker, cookie, pastry, pie crust, dough, spaghetti,
  bagel, sponge cake, crispbread; ganz: pasta, pita, rusk. „pasta di/de/z/van …“, „pasta sauce“, Reis-/Mais-/Linsen-Pasta,
  rice crackers ausgenommen (Getreide dahinter prüft weiter). `testLauf7GlutenBaseWords`.
- **Q8:** weiße Schokolade in 8 Sprachen, Stracciatella, Labneh; Ayran, Lassi am Wortanfang. `testLauf7WhiteChocolateIsMilk`.
- **Q9:** Fische de/en/fr/es/it/pt/nl wie verlangt; kurze Wörter nur ganz (eel, perch, pike, skate, mullet, roe, lieu, orata,
  dorada, dourada, tong, raie, raya); „sole/sola/bar/lieu“ in Verbindungen; ausgenommen „cebolla dorada“, „au lieu“,
  „lieu de fabrication …“, „Pike Place“, Kombu-Dashi. `testLauf7MoreFish`.
- **Q10/Q11:** bean curd, TVP, Okara, Bohnenquark; Frangipane, Amaretti, Florentiner, pralinato, maçapão, torrão (nicht „torrão
  de açúcar“), paranoten; Za'atar, Dukkah, Furikake, ajonjolí; Weich- und Krebstiere fremdsprachig, „rak/raki“ nur ganz.
  Zusätzlich Hollandaise, Béarnaise, yolk (Ei), tarama (Fisch). `testLauf7MoreHiddenNames`.
- **Q12:** `Matching.key` macht „ß“/„ẞ“ ausdrücklich zu „ss“. `testLauf7SharpSIsDoubleS`.
- **K1-Rest:** „free school (caught)“ ist keine Verneinung (`freeContinuations`). **P2-Rest:** Austernseitlinge, butterhead,
  Buttersalat, Butterkopfsalat ausgenommen. `testLauf7FreeSchoolAndLookalikes`.
- **D31-Rest:** `home.emergency.short` in allen 8 Sprachen mit „in der EU“ („Emergency in the EU: call 112“).
  `testLauf7EmergencyNumberSaysEU`.
- **D33-Rest:** Suche als eigenes Feld unter dem Titel (`ShelfSearchField`, `shelf.search.clear`), kein `.searchable` mehr.
- **K3-Rest:** `VerdictDot` entfernt (unbenutzt); Unterzeile mit Namen (`VerdictStyle.subtitle`, `verdict.unclear/contains/
  traces.sub.for`, 8 Sprachen). **D34-Rest:** Haftungshinweis der Vollbild-Karte in der Kartensprache
  (`CardLanguage.disclaimers`, 10 Sprachen). `testLauf7PersonSubtitleSearchAndCardDisclaimer`.
- **Nachbau** (`py7b/det.py`): 187/187 einzeln lesbare Swift-Prüfungen gleich, 265/265 Lauf-7-Proben; Vergleich alt/neu über
  1668 Texte: 12 geändert (4 Fehlalarme weg, 8 neue gewollte Treffer), kein echter Treffer verloren; eigene Einträge 135 × 1668:
  73 Änderungen, alle gewollt oder „möglich“.

### Offen
- Kern (D35) unverändert.
- Bildschirmfoto „Produkte“ mit neuem Suchfeld prüfen.

## Prüfrunde 27.12., Lauf 7 Design

Grundlage: Design-Nachprüfung Lauf 6 (Bilder 5502a6c0f, Noten 7,5 · 6,5 · 8 · 8 · 6,5), Aufgaben D40–D55. Kern unverändert.
Nicht kompiliert (kein Mac, CI nicht angestoßen). Neue Tests heißen `testLauf7Design…` (8).

- **D40 (Bezahlseite):** „Beispielpreise, nur für Bildschirmfotos.“ kommt aus dem Kern (`PaywallView.finePrintAndLinks`,
  Schlüssel `paywall.fine.sample`, nur bei Beispielpreisen im Testbuild mit `-showPaywall YES`). App-Mittel: eigener Wortlaut
  über `AppConfig(texts:)`; leer geht nicht (leer = Kern-Standard), darum U+2060 (`AppRecipe.hiddenSampleNote`). Rest: ein
  Leerzeichen vor dem Kleingedruckten bleibt. Kern: Verweise in einer Zeile, „spart 50 %“ (nur aus echten Preisen
  berechnet ehrlich, App kennt nur Beispielpreise).
- **D42 (Start):** Titel „Für mich“/„Für Mia“ (`home.title.me/.for`) und Allergene als Chips (`ShieldView.chips`, Papier,
  Tinte, kein Rot); VoiceOver liest weiter den ganzen Satz. Sucher 130 statt 180 pt, Unterzeilen zwei Zeilen.
- **D43 (Ergebnis):** zwei Codes: Fläche + Unterstrich = enthalten, gestrichelt = Spur oder möglich („möglich“ nicht mehr
  gepunktet, `MarkTone.dash`). Farbe nur nach Stärke (enthalten immer rot; Spur/möglich rot bei schwerer Allergie, sonst
  Gelb/Bernstein). Eine Legende für alle (`ReceiptLegend`: gezeichnete Muster + „Rot heißt meiden, Gelb heißt Vorsicht.“)
  direkt unter der Zutatenliste; `bon.legend`/`bon.legend.severe` entfernt. „Kein Treffer“ bleibt Blaugrau ohne Symbol.
- **D44:** Begründung SF Pro 14 pt (`ReceiptFont.detailSize`), Fuß 13 pt, Farbe `secondaryInk` #5E6370 (6,0:1 auf Weiß,
  dunkel #A3A8B3 6,9:1 auf #1C1F24). Mono nur noch Beleg-Kopf und Leitlinien-Zeilen.
- **D45:** Druckschlitz entfernt; `PrintSlotShade` = 10-pt-Innenschatten genau papierbreit (hell 12 %, dunkel 55 % Schwarz).
- **D46:** Kopfleiste deckend im Seitengrund (`toolbarBackground(Color)`), 24-pt-Verlauf über dem Fertig-Knopf statt Linie.
- **D47/D48 (Fragebogen, App-Teil):** Allergen-Symbole alle als Umriss (gleich schwer); Stärke mit Stufen-Symbol
  `gauge.with.dots.needle.33/67/100percent` (`Severity.levelSymbol`); Preistext darunter sagt „Prüfungen“ (`core.price*`).
- **D49 (Schutzplan):** Rand 24, Schrittanzeige (drei volle Abschnitte + „Fragebogen fertig“), Schritte je eine Zeile mit
  Symbol (Erklärsatz als VoiceOver-Hinweis), Knopf fest unten über dem Home-Balken (`safeAreaInset`).
- **D50 (Karte):** keine Neigung (nur Schatten), dunkel #EDEDED statt Reinweiß, Nummern 13 pt #5E6370, Warnfeld mit Symbol,
  „Dazu:“ gestrichen (8 Sprachen); Begriffe wie auf der Vollbild-Karte (`AllergyCardScreen.previewTerm`, „Nüsse“).
- **D51 (Vollbild):** Oberbegriff 36 pt, Beispiele 20 pt darunter (`CardLanguage.split`), Warnung als rotes Band oben
  (#C4161C, Weiß), Sprachleiste mit Abstand (unten 16, Inhalt endet 32 darüber).
- **D52 (Produkte):** Systemleiste ausgeblendet; Titel mit Filter/Stern/Export rechts → Suche (`ShelfSearchField`, jetzt auf
  Papier) → Personen-Chips (`ShelfView.headerOrder`). Vorschaubild 56 pt mit Urteils-Abzeichen (`CheckRow.badge`),
  Symbol vor der Zeile (Kreuz/Dreieck/Fragezeichen, `CheckRow.lineSymbol`); „Kein Treffer“ Lupe in Blaugrau.
- **D53 (Begrüßung, App-Teil):** Titel in zwei ausgewogenen Zeilen (`q.welcome.title` mit Zeilenumbruch, 8 Sprachen);
  Unterzeile „Gestrichelt unterstrichen, rot bei schwerer Allergie“.
- **D55 (Profil, App-Teil):** Name und Allergene auf einer Kante (`Label` mit zweizeiligem Titel), Allergene 15 pt
  `secondaryInk`; „Gratis-Prüfungen übrig“ (`settings.freeLeft` über `core.freeLeft`).
- **Geänderte Tests (fachlich, Design-Entscheid, mit Kommentar):** `testLauf6TraceNeverLouderThanContains` („möglich“
  gestrichelt), `testSymbolsUniqueAndSeverityWithoutSymbols` (Stufen-Symbole), `testStartLinesShareOneColumn` (zwei Zeilen),
  `testCardPreviewIsWhiteCard` (Neigung 0).

### Offen / Kern-Wünsche (Lauf 7 Design)
- D40: Verweise der Bezahlseite in einer Zeile (`ViewThatFits` fällt auf untereinander zurück), Ersparnis als Zahl aus den
  echten Preisen, Beispielpreis-Satz ohne führendes Leerzeichen abschaltbar.
- D41: Bezahlseite größte Schrift (Untertitel 5 Zeilen, kein Preis sichtbar, Abzeichen abgeschnitten, X 46 px fett).
- D47: Weiter-Knopf über der 5. Karte, Verlauf + „+9 weitere“, runde 24-pt-Häkchen (Kern: `checkmark.square`).
- D48: Auswahlzustand/Vorauswahl und Weiter-Knopf bei `.choice` (Kern springt beim Tippen weiter), 190 px Leerraum,
  Preistext klebt am Seitenende.
- D49: Rand 24 nur hier; App-weit bleibt `AppLayout.edge` 20.
- D53: Bildhöhe der Begrüßung (Kern `ShowcaseContent.imageHeight` ≤ 220) und Animation des Anstreichens.
- D54: Schließen-X auf eckigem grauem Feld (Bezahlseite, Zustimmung) und abgeschnittener Erinnerungssatz: Kern.
- D55: 60 px über dem Titel und Abschnitts-Aufbau `CoreSettingsView`: Kern.
- D46: Unter iOS 26 kann der Kanten-Effekt der Leiste trotz deckendem Hintergrund weich bleiben (`scrollEdgeEffectStyle`
  ist iOS 26, nicht genutzt). Bildschirmfotos prüfen.

## Prüfrunde 27.12., Lauf 8

Grundlage: Funktions-Nachprüfung Lauf 7 (Stand 8f43efcd6, CI grün, 130 Tests), Aufgaben R1–R10, K3-Rest2. Kern unverändert.
Nicht kompiliert (kein Mac, CI nicht angestoßen). Neue Tests heißen `testLauf8…` (12); bestehende Tests unverändert.

Falsche Entwarnungen:
- **R1 Beeren mit Ergänzungsstrich:** `compoundHeads` + „beeren/beere/kirschen/kirsche“; „Erd-“ vor diesen Grundwörtern
  ist Erdbeere (`berryHeads`), sonst weiter Erdnuss („Erd- und Schalenfrüchte“). Fehlalarm Erdnüsse bei „Erd- und Himbeeren“ weg.
- **R4 Erdnusskerne:** Steht vor dem Grundwort „nuss“, bekommen Nuss-Wortteile (`nutPrefixes`: Erd, Hasel, Wal, Pekan,
  Para, Baum, Macadamia, Cashew) „nuss“ + Grundwort („Haselnusskerne“), andere nur das Grundwort („Pinienkerne“,
  „Kakaobutter“). „pekan“ als Schalenfrucht.
- **R5 Zweifel:** „-freiheit“ in Verneinung und Aufhebung; aufgehoben werden auch „sin/sans/senza/sem/bez …“, „…vrij“,
  „bez…“ („bezglutenowy“). Zweifel-Wörter der anderen Sprachen (no, non, ne, não, niet, geen) nur bei einer Zusicherung
  (garant…, gegarandeerd, gwarant…).
- **R2 eigene Einträge mit Grundwort:** `customCompoundBase` trennt frucht/fruit/kerne/nuss/samen/beere ab (Rest ≥ 4);
  Wortteil gefunden = „möglich“ (ab 5 Buchstaben am Wortanfang oder Wortende, mit 4 nur als Wortende mit Endung).
  Fehlfreunde `customBaseClashes` (Johannisbrot, Traubenzucker, Sternanis, „para“, Brot, bread, Eier, grape).
- **R3:** `Detector.match/matchCustom(…, tracesMatter:)`: unsicherer Zutaten-Fund geht sicherem Spuren-Fund vor
  („möglich“ statt „Spuren“); bei schwerer Allergie bleibt „Spuren“ (= meiden). `AllergenCheck.detect/detectCustom`
  reichen die Stärke aus `verdict` durch.
- **R6 Wortlücken:** Brioche, Donut, sourdough, flatbread, shortbread, gingerbread, breadstick, Grissini, Tagliatelle,
  Fusilli, penne/naan (ganz), wholemeal/plain flour, self raising; Leerdammer, Maasdam, Limburger; Worcestersauce/-soße.
  „pasta d“ ersetzt durch „pasta d a/e/i/o“ („pasta dough“ bleibt Gluten).
- **R9 verpasst:** Formen „uva/uve“ (3 Buchstaben nur -a→-e), „-cia/-ce“, „-gia/-ge“, nl „-f/-ven“, pl „-ko/-ek/-ka“,
  „-ew/-wi“: Druif/druiven, Arancia/arance, Jabłko/jabłek, Marchew/marchwi jetzt „enthält“.

Fehlalarme:
- **R7:** „melk“ nur am Wortanfang, niederländische Zusammensetzungen einzeln (magermelk, volmelk, karnemelk, melkpoeder …).
- **R8:** Ausnahmen gibier, lieu d'abattage/de naissance/d'élevage/de transformation/de vente, roe deer, „dorada“ als
  „golden“ (Rosinen, Leinsamen, Kartoffeln …), Bohnenquark/Sojaquark (Milch), polnische Pasten, „puede/pode/debe/deve ser“,
  Tamarillo, Eierfrucht, Eierpflaume, Butterbirne. Halwa nur „möglich“ (Halva bleibt sicher).
- **R9:** `customClashes` „mela“ (melanzane, melagrana, melassa), „ail“ (ailes), „ajo“ (ajonjolí), „pesca“ (pescado …).
- **R10:** Zusicherung + Zweifel hebt Verneinungen nur auf, wenn der Zweifel höchstens drei Wörter davor oder zwei danach
  steht (`doubtedGuarantee`); „Guaranteed gluten free and not from concentrate“ bleibt ohne Gluten.
- **K3-Rest2:** Unterzeile ohne gewählte Allergene nennt die Person (`report.noProfile.for`, 8 Sprachen).

Nachbau `py12/det.py` (aus `py10/det.py`, an Lauf 8 angepasst, mit `match`/`matchCustom`): alle Lauf-8-Proben 173/173;
Test-Erwartungen aus `SpurenfreiTests.swift` alt und neu gleich (keine neue Abweichung). Vergleich alt/neu über 3517 Texte
aus py7b/py10: 72 geändert – 28 Fehlalarme weg, 35 neue gewollte Treffer, 3 × Halwa „möglich“ statt sicher, Rest nur
anderes Fundwort (gleiches Allergen); kein echter Treffer verloren. Alltagszutaten in 8 Sprachen (1196): 26 Treffer vorher, 26 nachher. Eigene Einträge 173 × 3517: 76
Änderungen, alle gewollt oder „möglich“.

### Offen (Lauf 8)
- Zweifel über ein Komma hinweg („Nie gwarantujemy, że produkt jest bezglutenowy“) wirkt weiter nur im eigenen Abschnitt.
  (Erledigt in Lauf 9, T1.)

## Prüfrunde 27.12., Lauf 9

Grundlage: Funktions-Nachprüfung Lauf 8 (Stand 38a27058a, CI grün, 141 Tests), Aufgaben T1–T8, K3-Rest2, R9-Rest.
Kern unverändert, Aussehen unverändert (nur Texte). Nicht kompiliert (kein Mac, CI nicht angestoßen). Neue Tests
`testLauf9…` (10). Ein bestehender Test geändert (mit Kommentar): `testCustomEntriesInCompoundsAndPlural` ruft das Urteil
mit `appLanguage: "de"` (sonst hängt es nach T3 von der Gerätesprache ab).

Falsche Entwarnungen:
- **T1 Zweifel vor dem Komma:** `negationSections` teilt erst in Sätze (Punkt/!/? vor Leerzeichen, Zeilenumbruch, „|“),
  dann in Abschnitte. Steht in einem Abschnitt Zweifel + Zusicherung (`hasDoubtedGuarantee`), werden die Verneinungen im
  ganzen Satz aufgehoben („Wir können nicht garantieren, dass … glutenfrei ist“, pl „Nie możemy zagwarantować, że …
  bezglutenowy“, en „We cannot guarantee, that … nut free“). „Kein Zuckerzusatz, garantiert glutenfrei“ bleibt Entwarnung.
- **T2 / R1-Rest Ergänzungsstrich:** `innerHead` sucht im letzten Wort beer/berr/kirsch/nuss/nüss/tier (ab dem dritten
  Buchstaben) und hängt den Rest ab dort an („Erd- und Himbeerstücke“ → „Erdbeerstücke“, „Sauer- und Süßkirschsaft“,
  „Weich- und Krebstierextrakt“, „Hasel- und Erdnussgranulat“ → „Haselnussgranulat“; bei „nuss“ nur `nutPrefixes`).
  Ersetzt den Lauf-8-`nutTail`. Hasel/Wal/Para ohne bekanntes Grundwort + „nuss“ (`nutOnlyPrefixes`).
- **T3 eigene Einträge ohne Übersetzung:** `AllergenAnalysis.linesUncheckedForCustom` (Etikett in anderer oder unbekannter
  Sprache als die App, Zeile oder Spuren-Satz ohne Übersetzung, keine E-Nummer, Gruppen ausgenommen) → Zeilen kommen in
  `Verdict.unmatched`, also nie „nichts gefunden“ (Text „next.unmatched“). Haben alle eigenen Einträge eine Synonym-Gruppe
  (T6) und die Zeile eine echte englische Fassung (oder das Etikett ist englisch), gilt sie als geprüft.
  `AllergenCheck.verdict(…, appLanguage:)` (Standard `AllergenAnalysis.appLanguage`). `lacksMatchText` aus
  `linesWithoutMatchText` herausgezogen (gleiches Verhalten).
- **T4:** wholewheat, oatmilk, oatcake, oatdrink (Wortanfang).
- **T5 Zweitliste:** formaggi; paneermeel (statt falsch „paniermeel“; kein Paneer mehr), moutextract/-meel/-azijn/-siroop/
  -stroop, „mout“ nur ganz (nicht „moutarde“); schalenvrucht/schaalvrucht; mayonaise (vegan/plantaardig ausgenommen);
  pl „soi“ ganz; pt pão ralado, anidrido sulfuroso, chocos (ganz, nicht „choco“), berbigão; fr encornet, pétoncle, „coques“
  ganz (nicht „fruits à coques“); es abadejo, quisquilla.
- **T6 Synonyme:** `Detector.customSynonyms` (7 Gruppen: Karotte, Huhn, Palmöl, Rosinen, Mais, Paprika, Erdbeere; Namen in
  8 Sprachen; Leerzeichen am Rand = Wortgrenze; `maybe` = nur „möglich“: Geflügel/poultry …, Palm, Chili/Cayenne …, Polenta;
  eigene Fehlfreunde: pollock, raising, peppercorn, milho-painço, wortelpeterselie …). Gruppe über Name oder Grundform des
  Eintrags (`synonyms(for:)`). Profil-Fußzeile „Schreib Varianten ruhig einzeln dazu (z. B. …)“ in 8 Sprachen.
- **T7:** Eigener Eintrag nur verneint gefunden („alkoholfreies Bier“, „alcohol free“, „non-alcoholic“) → „möglich“
  (`customFoundNegated`). Gilt für alle eigenen Einträge (auch „zuckerfrei“ bei „Zucker“).
- **T8:** Stilton, Wensleydale, Red Leicester, Double Gloucester, Edam (ganz, nicht Edamame); lager/ale/stout (ganz;
  Ausnahmen ginger ale und polnisch „ale może/nie/bez/też …“ = „aber“), pretzel, Laugengebäck/-stange; basa (ganz),
  kipper; SO2 (ganz); winkle; benne seed.
- **R9-Rest:** `customForms`: kurze Wörter auf -a/-o bekommen „-ett“ („uva“ → „uvetta“, „uvette“).
- **K3-Rest2:** Hauptschritt ohne gewählte Allergene nennt die Person (`next.profile.for`, 8 Sprachen).

Weitere Fehlfreunde eigener Einträge: `customClashes` „raisin“ (raising agent), „kip“ (kipper, kipferl), „corn“ + cornichon.

Nachbau `py16/det.py` (aus `py14/det.py`, an Lauf 9 angepasst): Lauf-9-Proben 142/142, Lauf-8-Proben 173/173; Test-
Erwartungen aus `SpurenfreiTests.swift` alt/neu ohne neue Abweichung (73 neue Prüfungen erfüllt). Vergleich alt/neu über
4331 Texte (py7b/py10/py12/py14): 43 geändert, alle gewollt (neue Wörter, 6 × Erdnuss-Fehlalarm „Erd- und Himbeer…“ weg,
2 × Haselnuss dazu); kein echter Treffer verloren. Alltagszutaten in 8 Sprachen (1260): 26 Treffer vorher, 26 nachher.
Eigene Einträge 193 × 4331: 745 Änderungen – 702 neu „enthält“ (Synonyme, gewollt), 30 neu „möglich“ (Chili für Paprika,
Polenta für Mais, alkoholfrei), 3 „möglich“ → „enthält“, 10 Fehlalarme weg (Erdnuss bei Erd-/Himbeer, Raisins bei
self-raising, Corn bei cornichons, Kip bei kipper).

### Offen (Lauf 9)
- T3 zeigt den allgemeinen Text „next.unmatched“ / „verdict.unclear.unmatched“ (fehlende Abgleich-Fassung), keinen eigenen
  Text für fehlende Übersetzung bei eigenen Einträgen.
- Synonym-Gruppen nur für 7 häufige Einträge; andere Einträge bleiben bei der „unklar“-Regel ohne Übersetzung.

## Prüfrunde 27.12., Lauf 9 Design Küchenbeleg

Grundlage: zweite Entwurfswahl (Stillstand L5–L8 ≈ 7,2; blind D 42,5 · E 38,5 · F 38) – Sieger D „Küchenbeleg“ mit den
Übernahmen (1)–(3) und Verbesserungen 1–8, dazu offene Mängel F1–F15 aus der Design-Nachprüfung Lauf 8. Kern unverändert.
Nicht kompiliert (kein Mac, CI nicht angestoßen). Neue Tests `testLauf9Design…` (6).

- **Farben (`PaletteValues`):** Leinen #F3ECE2 / dunkel #1E1A17 (`linen`, `.linenBackground()` für alle app-eigenen Seiten),
  Papier #FFFCF6 / #312B25 (dunkel 0,5-pt-Haarlinie #FFFFFF1A), Tinte #2B2420 / #F3EBE0, Text 2 #685B51 / #BFB1A2, Mono
  #5E584F / #B5AC9F (6,9:1 bzw. 6,2:1 auf Papier), Trennlinie #E3D8C8 / #4A423A. Meiden: Linie #B3141F / #FF8A80, Fläche
  #F7CFCF / #4A2220, Schrift #8E1823 / #FFB4AC. Vorsicht: Linie #C08410 / #F0B550, Schrift #9A6200 / #F2B84B. Kein Treffer:
  Schiefer #4C5B6B / #AFBDCB, Stempel #4A6378 / #9DB3CB. Tönung oberer Bon-Teil (Übernahme 1): meiden #FCE8E8 / #3A1E1E,
  Vorsicht #FFF1D6 / #3E2F14, kein Treffer #E6ECF2 / #262D35 – nie Grün (getestet). Akzent hell Petrol #1F5A66 (Weiß 7,7:1),
  dunkel Sand #E9CFA6 mit #1B1714 (11,8:1) statt Hellcyan (F15).
- **Zackenrand (Verbesserung 8):** eine Form `ReceiptShape(top:bottom:)`, Zahn 8 × 5 pt; `ReceiptPaper` mit Schatten y 1,
  r 2, 6 %; für Prüfbericht, Start-Bon, Bon-Abriss und Karte. `PrintSlotShade` bleibt im Code, wird nicht mehr gezeigt.
- **Prüfbericht (`CheckReport`):** zwei Bon-Teile. Oben getönt nach Stärke (`VerdictTone`): Mono-Kopf „Hofgold ·
  Knusper-Müsli Beere“ + echte Prüfzeit (heute nur Uhrzeit), Stopp-Achteck + Urteil 36 pt heavy in Rot (meiden) bzw.
  Bernstein (Vorsicht), Begründung, dann **„4 Treffer“ 15 pt + „8 Zutaten gelesen“ und Chips** (`HitSummary`, `HitChip`:
  enthalten Fläche #F7CFCF + 2-pt-Kante + fett + Achteck; Spur ohne Fläche, 1,5 pt gestrichelt in Stärkefarbe) – direkt unter
  dem Urteil, ohne Scrollen (F2). Unten auf Papier: Mono-Kopf „ZUTATENLISTE“, Liste (enthalten 2,5 pt durchgezogen, Spur
  1,5 pt gestrichelt halbfett, auch rot), Legende in **einer** Zeile (Fläche/gestrichelt neutral, Punkte rot = meiden,
  bernstein = Vorsicht; F1), nur noch die Abgleich-Zeilen mit Begründung (Deckname, Klammer, KI), Fuß, Berichtigen.
- **„Kein Treffer“:** „Durchatmen.“ in Schiefer, „Kein Treffer für Mia“ (`verdict.none.short.for`) in Tinte, rechts
  `NoHitStamp` (88 pt, −8°, 85 %, Ring + Text auf der Kreisbahn mit einzeln gedrehten Buchstaben „FÜR MIA GELESEN · 27.12. ·“
  + frohes Gesicht, **ohne Haken**); „Nichts von Milch, Eier und Erdnüsse gefunden – weder als Zutat noch als Spur.“;
  „Gesucht: Milch, Butter, Sahne, …“ aus `AllergenTable.entries` (deutsch `anywhere`, sonst zuerst `wordStart`; je Allergen
  Name + 3 Wörter, höchstens 9, dann „…“; `CheckReport.searchedWords`); Kasten auf Papier mit Info-Zeichen und zuerst „Das ist
  keine Garantie …“ (`promiseLines` unverändert). Liste ohne Markierung mit 3-pt-Schieferleiste links. Querverweis je
  weiterer Person mit Treffern: „Für dich: Nicht für dich · 4 Treffer“ mit besorgtem Gesicht, Tippen wechselt die Person
  (`CrossCheck`, auch im Verlauf).
- **Gesichter:** `face_art.py` (nur Python-Standardbibliothek, Muster `Apps/Restlos/warm_art.py`) schreibt 6 Vektor-PDFs
  nach `Resources/Assets.xcassets/Faces` (`face_ich_/face_mia_` × `ok/sorry/happy`, „preserves-vector-representation“).
  Eigene Person = „ich“, jede weitere Person = „mia“-Figur. Brauen bei „besorgt“ innen hochgezogen (im Entwurf wirkten sie
  böse). `FaceView`, `FaceArt`.
- **Personen:** Umschalter im Ergebnis/Verlauf/Karte als Kapsel mit Gesicht 28 pt (gewählt Tinte gefüllt). Start mit mehreren
  Personen: „Für wen prüfen wir?“ + Kapseln 60 pt (Gesicht 44, Name, „Erdnüsse (schwer) +3“ und roter 6-pt-Punkt bei schwerer
  Allergie, Verbesserung 6), „+“ gestrichelt → Profil.
- **Start (F4):** Bon „NEUER BELEG · FÜR: ICH“ mit Leinen-Sucher, Petrol-Ecken, gezeichnetem Zettel (eine Zeile rot), „Halte die
  Zutatenliste ins Bild. / Ich lese jede Zeile für dich mit.“, einziger Hauptknopf; Guthaben in Mono darunter; Nebenaktionen
  Speisekarte und Gericht als Kacheln (bei schwerer Allergie dazu Notfall-Karte mit „112“, `ShieldView.visibleRows`);
  „Erneut prüfen“ als Zeile; „ZULETZT“ als eine Kachel mit Urteilszeichen.
- **Karte:** Vorschau als Bon (Zackenrand, Papier #FFFCF6 auch dunkel, 1-pt-Rand, flacher Warnkasten, F6), Gesicht + Name;
  Sprach-Kapseln gewählt in Tinte; rechts Ausblendkante (F7); **„Teilen“** 52 pt Kapsel unter „Vorzeigen“ (Übernahme 3,
  `AllergyCardScreen.shareText`, nur Kartensprache, `card.share`).
- **Stelle im Foto (F13):** Rahmen 4 pt um die Zeile, Rest des Fotos 45 % abgedunkelt, die Zeile vergrößert darunter.
- **Fertig-Leiste (F3):** deckend in Leinen (`CheckResultView.barBackground`).
- **Bildschirmfoto neu:** `3-ergebnis-mia-kein-treffer` (`-shotNoHit YES`, nur mit `-seedDemo YES`): Beispiel-Etikett
  „Hafer-Kekse“ ohne Milch/Ei/Erdnuss, mit Haselnüssen und Sesam-Spur → für Mia „Kein Treffer“, Querverweis für „Ich“.
  `isExample` dafür aus (sonst nie „Kein Treffer“, N9).
- **Texte:** 26 neue Schlüssel in 8 Sprachen (`verdict.none.breathe/.short.for/.reason`, `bon.searched`, `bon.hits.*`,
  `bon.read.done`, `bon.list.*`, `bon.legend.filled/dashed/avoid/caution`, `stamp.*`, `cross.*`, `home.who/new/for`,
  `home.person.severe/add`, `home.scan.lead/promise`, `home.last.short`, `card.share`). Alte Legenden-Schlüssel unbenutzt.
- **Geänderte Tests (gewolltes neues Aussehen, mit Kommentar):** `testReportIsDenser` (2,5/1,5 pt), `testStartLinesShareOneColumn`
  (zwei Nebenaktionen), `testCardPreviewIsWhiteCard` (#FFFCF6/#E3D8C8), `testAccentIsPetrolInBothModes` (#1F5A66/#E9CFA6),
  `testSafetyColorsBeleg` (neue Werte), `testVerdictHeadlineColors` und `testLauf7Design…Legend` (Urteil Rot / „Kein Treffer“
  Tinte, 4 Legenden-Einträge), `testReceiptHeadAndPromiseBox` (Zahn 8 × 5, Urteil 36), `testLauf6StartShelfCardLayout`
  (Sucher #F3ECE2), `testLauf7DesignPlanCardShelfWelcomeProfile` (Kartenpapier).

### Offen / Kern-Wünsche (Lauf 9 Design)
- Kern-Seiten (Fragebogen, Bezahlseite, Zustimmung, Kern-Teil des Profils, Analyse-Moment) bleiben kühlgrau: `Theme.Backdrop`
  kennt keine eigene Farbe (Kern-Wunsch: `.color(Color)`).
- Menüleiste: inaktiv #6B655C 11 pt und gefülltes Symbol für aktiv (Verbesserung 2) nur im Kern (`TabShell`); aktiv folgt dem
  Akzent (Petrol/Sand, getestet ≥ 4,5:1 auf System-Grund).
- Ergebnis-Kopf als Leiste „Schließen · Ich/Mia · Teilen“ (Entwurf D) nicht umgesetzt: Systemleiste mit Schließen und Stern
  bleibt, der Umschalter steht darüber im Inhalt; „Teilen“ im Ergebnis fehlt (Export im Tab Produkte).
- „Aus Fotos“ (Entwurf D) nicht auf dem Start: Bildwahl gehört zum Kern-Ablauf (`ScanFlowView`).
- Kein Begrüßungsname („Guten Morgen, Jana“): die App kennt keinen Namen.
- F5 Produkte: Spur/möglich bei schwerer Allergie bleibt rot (Sicherheitsregel); Unterscheidung über Symbol.
- F8–F12, F14: Kern (Bezahlseite größte Schrift, Rechtszeile doppelt, Profil-Einrückungen, Fragebogen-Liste/Stärke,
  Schließen-X). Begrüßungsbild `welcome_label` und App-Symbol noch im kühlen Ton (neu zeichnen).
- Stempel-Text auf der Kreisbahn: Buchstaben gleichmäßig über 360° verteilt; bei sehr langen Namen eng. Bei
  Bedienungshilfen-Schriftgrößen entfällt der Stempel (Platz für das Urteil).

## Prüfrunde 27.12., Lauf 10 (Nachprüfung Lauf 9 · Funktion)

Grundlage: Befund „Spurenfrei Nachprüfung Lauf 9 · Funktion“ (Stand 645fd37b1, CI 157 Tests grün). Kern unverändert.

- **V1 Keine Erleichterung vor dem Garantie-Hinweis:** „Durchatmen.“ entfällt ganz (sicherere Wahl). Bei „Kein Treffer“
  steht sachlich „Nichts gefunden.“ (`verdict.none.plain`), bei schwerer Allergie keine Zeile; Stempel-Figur bei schwerer
  Allergie neutral (`ok`), sonst froh. `VerdictHeader.kicker(for:)`, `NoHitStamp.mood(tracesMatter:)`.
- **V2 „möglich“ in der Legende:** `bon.legend.dashed` = „Spur oder möglich“ (8 Sprachen).
- **F1-Rest Legende:** zwei Zeilen (Form / Farbe, `ReceiptLegend.rows`), je Zeile ≤ 30 Zeichen in allen Sprachen
  (fr 24, pl 23); jede Zeile bricht bei großer Schrift für sich um.
- **V3 Start bei schwerer Allergie:** Notfall-Kachel allein in voller Zeile, darunter Speisekarte und Gericht
  (`ShieldView.tileRows`, höchstens 2 je Reihe).
- **V4 „Gesucht“:** zuerst alle Allergen-Namen und eigenen Einträge (nie gekürzt, auch > 9), dann Beispiele reihum je
  Allergen bis 9 Wörter; App nicht deutsch → nur Namen (`CheckReport.searchedNames`).
- **V5 Treffer-Chip:** ein Text, der umbricht (`HitChip.lineLimit = nil`), einzeilig weiter 32 pt.
- **V6 Querverweis:** bei „Kein Treffer“ auch Personen mit „unklar“ ohne Treffer (neutrales Gesicht, ohne „0 Treffer“;
  `CrossCheck.level/shownOnNoHit/flagged`).
- **V7 Stelle im Foto:** beim übersetzten Spuren-Satz sucht der Tipp das markierte Originalwort (z. B. „arachidi“ statt
  „Erdnüssen“), wie bei den Zutaten.
- **Notfall:** Zeile „Notfall in der EU: 112“ auf der Vollbild-Karte für jede Stärke in allen 10 Kartensprachen
  (`CardLanguage.emergencyLines`, `CardContent.emergency`, Symbol `phone.fill`), im geteilten Text, und in der Vorschau der
  Karte (Sprache der App) – damit hat auch, wer nicht schwer allergisch ist, die 112 auf der Karte.
- **Aufräumen:** `lastReceipt`, `receiptStub`, `stubLine` entfernt (`stubWords` bleibt, getestet); Texte
  `home.emergency.body/.title`, `home.last.title`, `verdict.none.breathe` entfernt.
- **Tests:** 10 neue (`testLauf10…`), bestehende unverändert.

### Offen (Lauf 10)
- Unbenutzte alte Legenden-Texte `bon.legend.contains/.trace/.color` noch in den Tabellen.
- Notfall-Zeile in der Vorschau steht in der Sprache der App, auf der Vollbild-Karte in der Kartensprache.

## Prüfrunde 27.12., Lauf 11 Design

Grundlage: Design-Nachprüfung Lauf 9 „Küchenbeleg“ (Bilder vom Stand 645fd37b1, also vor Lauf 10; Noten 7,5 · 7,5 ·
8 · 7,5 · 7). Kern unverändert, nur App-Mittel.

- **H1 Kein Treffer ohne Siegel:** runder Stempel „FÜR MIA GELESEN“ entfernt (`NoHitStamp` weg). Stattdessen unter dem
  Urteil ein eckiger Vermerk `ReadNote`: Gesicht 20 pt (neutral, auch ohne schwere Allergie) + „Gelesen für Mia ·
  27.12. · 08:51“ in Schiefer, Ecke 4 pt, feine Linie, nicht gedreht, keine Versalien, kein Haken. Garantie-Kasten
  steht jetzt direkt unter der Begründung, die Suchwörter danach (`CheckReport.noHitParts`); geschätzt endet der
  Kasten bei y ≈ 575 (Fertig-Leiste ab ≈ 756). „Durchatmen“ war schon in Lauf 10 weg.
- **H2 Änderung nach dem Urteil:** `CheckReport.leadSections` – Beleg immer zuerst, dann die Änderungskarte in Bernstein
  (Tönung #FFF1D6, Rand #C08410, Warndreieck): „Rezeptur geändert – Etikett selbst prüfen“, „Frühere Prüfung: <Datum>“
  (am selben Tag mit Uhrzeit, `previousDateText`), Zeilen „Spuren → nicht gefunden“ ohne Pfeile nach oben/unten.
  „deiner“ entfällt (auch in `report.same`). Ursache des falschen Datums im Bild: das Ergebnis verglich die Kekse des
  Bildschirmfotos mit dem heute angelegten Müsli; jetzt nur Vergleich mit derselben Ware (`CheckResultView.isSameProduct`).
- **H3 Grammatik:** „Gesucht und nicht gefunden: Milch, Eier, Erdnüsse“ (`verdict.none.searched`, Aufzählung nach dem
  Doppelpunkt, 8 Sprachen ohne Beugung); die Zeile darunter heißt jetzt „Suchwörter: …“ (`bon.searched`), damit nicht
  zweimal „Gesucht“ steht.
- **H4 Produkte:** „enthalten: Kiwi, Nüsse“ fett, Spur/möglich mittel, „Kein Treffer“ normal in Schiefer
  (`CheckRow.lineWeight`); Farbe wie im Bericht (Spur/möglich bei schwerer Allergie bleibt rot – Sicherheitsregel,
  sonst Bernstein). Abzeichen 26 pt mit 18-pt-Zeichen (vorher 22/≈14).
- **H5 Start ruhiger:** nur Personenwahl, Kamera (mit Guthaben-Zeile) und die Kacheln (`ShieldView.startParts`).
  „Produkt erneut prüfen“ jetzt als Hinweis über der Liste in „Produkte“ (`ShelfView.recheckBanner`), „Zuletzt“ ist die
  oberste Zeile der Liste; `lastTile`/`lineRow` entfernt. Notfall-Kachel in eigener Zeile war schon Lauf 10.
- **H8 Legende:** Musterfelder sind `MarkFill` selbst (rosa Fläche + rote 2,5-pt-Linie; gestrichelt rot bei schwerer
  Allergie, sonst Bernstein, `ReceiptLegend.sampleTones`). Legende steht über der Zutatenliste (vorher darunter am
  Verlauf über „Fertig“).
- **H14 Karte:** „Vorzeigen“ und „Teilen“ nebeneinander (Teilen nicht mehr halb unter der Menüleiste); Sprachreihe bis
  an den Bildschirmrand mit 44-pt-Ausblendung (`CardLanguagePicker.inset/fadeWidth`); kurze Namen überall
  („Nüsse“): Produktliste (`CheckRow.shortName`) und Profil wie Karte und Start.
- **H15 Vollbild-Karte:** Papier #FFFCF6 statt Reinweiß (`FullCardView.paper`), Ordnungszahlen 01–04 weg (auch in der
  Vorschau), Haftungshinweis fest über der Sprachleiste (`disclaimerPinned`), Sprachleiste randlos mit Ausblendung.
- **H9 (App-Teil):** Profil zeigt die gezeichneten Gesichter statt `person.fill` (`ProfileScreen.usesFaces`).
- **H12 (App-Teil):** Stärke-Symbole `exclamationmark` / `.2` / `.3` statt drei ähnlicher Tachos (`levelMarks` 1/2/3).
- **H7 (App-Teil):** geprüft – die App setzt keine eigene Menüleisten-Farbe; `TabShell` malt `systemBackground`
  selbst, `UITabBarAppearance` wirkt dort nicht (die System-Leiste ist versteckt). Nichts mit App-Mitteln möglich.
- **Texte:** neu `readnote.me/.for`, `verdict.none.searched`, `report.changed.title/.since`, `shelf.row.contains`;
  geändert `bon.searched`, `report.same` (ohne „deiner“); entfernt `stamp.*`, `report.changed`, `verdict.none.reason`,
  `bon.legend.contains/.trace/.color` (offen aus Lauf 10). `check_strings.py`: OK.
- **Geänderte Tests (gewollt, mit Kommentar):** `testLauf9DesignStampWithoutCheckmark` (prüft jetzt `ReadNote`: kein
  Ring/Haken/Siegel, nicht gedreht, keine Versalien), `testLauf10V1NoReliefBeforeGuarantee` (Gesicht neutral für jede
  Stärke statt `NoHitStamp.mood`). Neu: 8 Tests `testLauf11Design…`.
- **Bildschirmfotos:** Ablauf unverändert; nur Kommentar in `screenshots.txt` angepasst.

### Kern-Liste (Lauf 11, für die Steuerung)
- **H6** Hintergründe: Kern-Seiten (Fragebogen, Bezahlseite, Zustimmung, Profil-Teil von `CoreSettingsView`) grau
  243/242/247 gegen App-Leinen – braucht `Theme.Backdrop.color(Color)`.
- **H7** Menüleiste: `TabShell.barBackground` = `systemBackground` (hell reinweiß, dunkel reinschwarz) – braucht eine
  Theme-Farbe für die Leiste.
- **H9** Profil: Reihenfolge Abo vor Personen und Titelabstand in `CoreSettingsView`.
- **H10** Bezahlseite bei größter Schrift.
- **H11** Bezahlseite: Hinweis doppelt, Abzeichen ohne Zahl, Links gestapelt.
- **H12** Fragebogen Stärke: kein Weiter-Knopf, Preiszeile (Kern); Symbole sind App-Teil (erledigt).
- **H13** Fragebogen Allergene: kein Scroll-Hinweis, eckige Häkchen.

### Offen (Lauf 11)
- `home.last.short` / `home.last.all` sind seit H5 unbenutzt (noch in den Tabellen).
- Höhe des Garantie-Kastens ist geschätzt, nicht gemessen (kein Mac): im nächsten Bildschirmfoto
  `3-ergebnis-mia-kein-treffer` prüfen.
- Änderungskarte vergleicht alle 14 Allergene, nicht nur die der gewählten Person.

## Prüfrunde 27.12., Lauf 12 (Funktionen und Aussehen)

Grundlage: Nachprüfung Lauf 10/11 Funktion (Y1–Y8, Aufräumen L11, Randfälle) und Design-Nachprüfung Lauf 11
(L1–L15, Bilder vom Stand e0b99d783). Kern unverändert. Swift nicht gebaut (kein Mac, keine CI angestoßen).

### Funktionen
- **Y1 Erinnerung führt nach „Produkte“:** neu `ReminderTap.swift` (`ReminderTapRouter`, NSObject +
  `UNUserNotificationCenterDelegate`, in `SpurenfreiApp.init` eingehängt). Antippen merkt den Wunsch
  (`spurenfrei.reminder.openShelf`, übersteht den Kaltstart) und meldet ihn; `RootView` holt ihn beim Erscheinen, bei
  Rückkehr und bei der Meldung ab und wechselt auf „Produkte“ (nicht, solange die Kamera offen ist). Offene App: Banner
  trotzdem. Hinweisfeld in „Produkte“ ist ein Knopf mit „Jetzt neu fotografieren“ (Kamera, Zutatenliste); dasselbe im
  Detail einer alten Prüfung; Kopf der vollen Liste hat den Kamera-Knopf „Neu prüfen“.
- **Y8 Vermerk nennt die damalige Person:** `Check.readForID/readForName` (SwiftData, Standardwert "", nur auf dem
  Gerät). Gespeichert beim Sichern und bei jedem Personenwechsel im Ergebnis. Detail: `ReadFor.make` → „Gelesen für
  Mia · …“, bei anderer gewählter Person „· jetzt für dich bewertet“; ältere Prüfungen ohne Person: „Gelesen · …“.
- **Y5 ohne Marke:** dieselbe Zeile/Vergleich nur bei gleichem Namen und ≥ 80 % gleichen Zutaten
  (`ShelfGroup.sameRecipe(_:_:branded:)`, `unbrandedShare`); ohne gelesene Zutaten kein Vergleich. Neutrale
  „gleich“-Karte nur mit Marke (`CheckReport.leadSections(…hasBrand:)`); eine Änderung wird immer gezeigt.
- **Y6 gleiche Marke + Name = immer Änderung:** `ShelfInsights.previous` vergleicht bei gelesener Marke mit der letzten
  früheren Prüfung derselben Ware, auch aus einer anderen Zeile. `latestPerVariant` (Erinnerungen, „fällig“, Hinweisfeld)
  nimmt je Marke + Name nur die Zeile mit der neuesten Prüfung; die Zeile der Liste zeigt „Erneut prüfen“ nur noch dann
  (`CheckRow.due`). Die Zeilen der Liste und „Alle löschen“ bleiben nach Sorten getrennt.
- **Y2:** im oberen Bon-Teil Bernstein-Zeile „Rezeptur geändert – Details unten“ (`changeNotice`).
- **Y3:** Listenkopf „Zutatenliste · Gesucht: Milch, Eier, Erdnüsse“ (`CheckReport.listTitle`, 8 Sprachen ohne Beugung).
- **Y4:** `LabelMarking.phrase` sucht die kürzeste treffende Wortgruppe im Original („frutta a guscio“, „fruits à
  coque“, „frutos de cáscara“); `PhotoSpot.match` findet sie auch über einen Zeilenumbruch (zwei Zeilen), sonst das
  längste Wort.
- **Y7:** Zahl im Hinweisfeld passend zur Ansicht (Suche/Filter/Merkliste), sonst „Insgesamt 3 Produkte erneut prüfen“
  (`ShelfView.bannerCount`).
- **Randfälle (Detector, nur Tabellen):** Ramen → Gluten (Ausnahmen Reis/Konjak/glutenfrei, vor „glutenfrei“
  einsortiert); Gemüsebrühe/-fond/-bouillon, Suppengrün, vegetable stock/broth → Sellerie „möglich“; Dijon → Senf;
  Pesto → Schalenfrüchte „möglich“. Nachbau `scratchpad/py24` (Kopie py23, alt = Stand e0b99d783): 7015 Proben aus
  py7b…py23, 0 verloren, 0 schwächer, 19 neu (alle gewollt); Testnachbau 142/142.
- **Aufräumen L11:** entfernt `home.last.short/all` (8 Sprachen), `ShieldView.onShowShelf`, `stubWords`,
  `symbolColumn`, `detailLineLimit`, `ProfileScreen.personSymbol`.

### Aussehen
- **L2/L3 (Sicherheit):** „Kein Treffer für Mia“ 30 pt fett mit Lupe (vorher 36 pt schwarz-fett ohne Zeichen), darunter
  gleich groß und fett „Keine Garantie.“; direkt danach der Querverweis als getöntes Feld in der Farbe der Stärke
  (Rot = meiden, Rand und Achteck, `crossCheckAlerts`) – vorher ganz unten im Beleg. Dann Vermerk, Begründung,
  Garantie-Kasten, Suchwörter (`CheckReport.noHitTopOrder`). Farbe weiter nur nach Stärke, „Kein Treffer“ in Tinte.
- **L5:** Vollbild-Karte: `ViewThatFits` – groß, sonst kleiner (28/17 pt, engere Abstände), sonst scrollend mit
  Verlauf und Pfeil.
- **L6:** Sprachreihe mit festem Knopf „Alle 10“ (Menü mit Haken), Reihe blendet davor aus.
- **L8 (App-Teil):** Reiter „Produkte“ mit `rectangle.stack` statt `square.stack.3d.up` (`RootView.tabSymbols`).
- **L9:** Chips mit kurzem Namen („Nüsse“) und kurzem Ergebnis („Spur“), keine Unterstreichung; „enthalten“ = Fläche,
  Achteck, durchgezogene Kante; „Spur“ gestrichelt. Die Stärke („schwer“) zeigt die Farbe und die Legende.
- **L10:** „Stelle im Foto“: zuerst die Fundstelle 2,5-fach (Wortlage über Vision `boundingBox(for:)`), darunter die
  gelesene Zeile als Text, dann das ganze Foto mit Pinch-Zoom (1–4-fach, Doppeltippen); Ausschnitt ohne graue Fläche
  und mit wenig Rand.
- **L14:** Kopf: Kamera-Knopf + ein Menü (Filter, Merkliste, Export) statt drei Symbolen; Vorschau = Packungsfarbe
  (Mittelwert des Fotos) mit Markenbuchstabe; Abzeichen 20 pt mit hellem 2-pt-Ring. Trennlinien beginnen schon seit Lauf 7 an der Textkante (unverändert).
- **L15:** Schutzplan: Schritte 1–3 im Kreis mit Unterzeile, Fortschritt kräftiger (6 pt, Tinte mit Haken), darunter
  ein Beispiel-Bon „Nicht für dich“ mit dem ersten eigenen Allergen markiert.

### Texte und Tests
- Neu: `shelf.scan`, `shelf.recheck.scan`, `shelf.recheck.total(.one)`, `readnote.plain`, `readnote.now`,
  `verdict.none.noguarantee`, `bon.changed.below`, `spot.read`, `card.lang.all`, `plan.preview(.before/.after)`;
  geändert `bon.list.searched`; entfernt `home.last.short/all`. `check_strings.py`: OK.
- Neu 18 Tests `testLauf12…`. Gewollt geändert (mit Kommentar): `testVariantsStaySeparateEverywhere` (Y6: Vergleich und
  Erinnerung über Sorten), drei Prüfungen `VerdictHeader.symbol(for: none)` (L3: Lupe statt nil), Abzeichen-Größe in
  `testLauf11Design…` (L14), Aufräumen in `testStartLinesShareOneColumn`, `testShortFootersAndCardSubtitle`,
  `testLauf7DesignStartTitleAndChips`; `testLastReceiptStubWords` entfernt.
- Bildschirmfotos: Ablauf unverändert; Beispielprüfungen gelten als „für Ich gelesen“.

### Kern-Liste (Lauf 12, nur notiert)
- **L1** Kern-Seiten iOS-Grau gegen App-Leinen – braucht `Theme.Backdrop`.
- **L4** Fragebogen Stärke ohne Weiter-Knopf.
- **L7** Fragebogen Allergene (Scroll-Hinweis, Häkchen).
- **L8** `TabShell`: „Produkte“ 2–3 px tiefer, Leiste reinweiß auf Beige (Symbol in der App angeglichen).
- **L11/L12** Bezahlseite (Hinweis doppelt, Abzeichen, Links, größte Schrift).
- **L13** Profil: Titelhöhe, Personen vor Abo (`CoreSettingsView`).

### Offen (Lauf 12)
- Kompilieren nur in der CI: neue Teile `ReminderTapRouter` (Delegat-Signaturen), `MagnifyGesture`, `ViewThatFits`,
  Vision `boundingBox(for:)`, `CGContext` für die Packungsfarbe.
- Höhe des oberen Bon-Teils bei „Kein Treffer“ mit Querverweis ist geschätzt: im Bild `3-ergebnis-mia-kein-treffer`
  prüfen, ob der Garantie-Kasten ohne Scrollen sichtbar bleibt.
- Start zeigt weiter keine fälligen Produkte (H5 ruhig gelassen); der Weg dorthin ist das Antippen der Erinnerung.

## Prüfrunde 27.12., Lauf 13

Grundlage: Nachprüfung Lauf 12 Funktion (Z1–Z7, Daten; Stand fa6a5160f, CI 192 Tests grün). Kern unverändert. Swift
nicht gebaut (kein Mac, keine CI angestoßen).

- **Z1 Ältere Rezeptur nie ruhig:** Gibt es bei gleicher Marke und gleichem Namen eine neuere Prüfung in einer anderen
  Zeile (< 50 % gleiche Zutaten), trägt die alte Zeile „Ältere Rezeptur – am … neu geprüft“ in Bernstein mit Uhr statt
  „Sorte mit …“ (`ShelfGroup.recheckedLater`, `CheckRow.recheckedLater`). Ohne Treffer kein Urteil und kein Lupen-Abzeichen
  (Uhr in Bernstein, `CheckRow.hidesVerdict`); Treffer bleiben stehen. Nie unter „Ohne Treffer“. Detail: Bernstein-Hinweis
  über dem Beleg („gilt nur für die Packung von damals“, `ShelfInsights.recheckedLater`). Ohne Marke kein Hinweis (Y5).
- **Z2 Stelle im Foto:** Foto einmal in `.task` abseits des Hauptthreads aufrecht und auf höchstens 2048 px verkleinert
  (`PhotoSpot.prepared`, `preparedInBackground`, `@State upright`); Texterkennung und Ausschnitt auf diesem Bild, der
  Ausschnitt einmal nach dem Fund (`@State zoomed`). Vorher bei jedem Neuzeichnen/Pinch das 12-MP-Foto. Die Kamera im
  Kern liefert weiter 12 MP (Kern-Liste).
- **Z3 Packungsfarbe gespeichert:** `Check.packColorRGB: Int?` (Standard nil), beim Sichern aus dem 1600-px-Foto
  berechnet (`PackColor`, kein View-Typ); ältere Prüfungen rechnen einmal in der Zeile nach (`.task`, abseits des
  Hauptthreads) und speichern. -1 = kein Foto.
- **Z4 Buchweizennudeln/Soba → Gluten „möglich“:** neue Felder `Entry.unsureDespite` („möglich“ trotz Ausnahme, gesucht
  ohne die Ausnahmen, die im Wort stecken) und `Entry.unsureExact` („möglich“ nur als ganzes Wort). Buchweizennudeln,
  Buchweizen-Nudeln, buckwheat noodles, Soba → möglich; ausdrücklich glutenfreie Buchweizennudeln/Soba, Buchweizen(mehl),
  „sobald“, polnisch „sobą“ ohne Befund. Nachschlagen zeigt „Buchweizennudel“ unter „möglich“.
- **Z5 Sellerie „möglich“:** Suppengemüse, Hühner-, Fleisch-, Rinderbrühe, Mirepoix, chicken/beef stock/broth.
- **Nachbau Z4/Z5:** `scratchpad/py27` (Kopie py25, Nachbau um die zwei Felder ergänzt, alt = Stand fa6a5160f): 7120
  Proben (py7b…py23 + `py27/probe27`), 0 verloren, 0 schwächer, 27 neu (alle gewollt; Fehlalarme „sobald“, „Kasoba“,
  „sobar“, „przed sobą“ im ersten Entwurf erkannt und beseitigt). Gegenprobe: „glutenfreie Buchweizen-Nudeln“ bleibt
  „möglich“ (eine Ausnahme dafür hätte „Glutenfreie Buchweizen Nudeln“ von sicher auf nichts gesenkt).
- **Z6:** Der Vermerk „gelesen für“ wird nur beim Sichern gesetzt; der Personenwechsel im Ergebnis überschreibt ihn nicht
  mehr (`CheckResultView.notesReadForOnlyOnSave`).
- **Z7 Jede Sorten-Zeile erinnert:** `latestPerVariant` ohne den Y6-Filter (Lauf 12 erinnerte nur die neueste Zeile von
  Marke + Name). Die ältere Zeile zeigt dafür Z1.
- **Daten:** `Check.readForID/readForName` jetzt `String?` (Standard nil, wie `formatVersion`); gelesen mit `?? ""`.
- **Texte:** neu `shelf.row.older`, `detail.older` (8 Sprachen). `check_strings.py`: OK.
- **Tests:** neu 8 `testLauf13…` (Z1–Z7, Daten). Gewollt geändert (mit Kommentar): `testVariantsStaySeparateEverywhere`
  und `testLauf12Y6…` (Z7: jede Zeile erinnert), `testLauf12Y8…` (Daten: `?? ""`), `testLauf12EdgeCases` (Z5: Hühnerbrühe
  „möglich“), zwei Gegenproben-Listen ohne „Buchweizennudeln“/„buckwheat noodles“ (Z4).

### Kompilier-Risiken (Lauf 13, nur in der CI prüfbar)
- `Task.detached` mit `UIImage` als Ergebnis (`PhotoSpot.preparedInBackground`) – wie im Kern (`PhotoStudio`), Swift 5.
- `UIGraphicsImageRenderer`/`UIImage.draw` abseits des Hauptthreads.
- `.task(id:)` in `CheckRow.thumbnail` schreibt `check.packColorRGB` (SwiftData-Modell auf dem Hauptthread).
- SwiftData: Typwechsel `readForID/readForName` `String` → `String?` und neues Feld `packColorRGB` (leichte Umstellung).
- Neue Memberwise-Parameter in `AllergenTable.Entry` (Reihenfolge `unsure` vor `excluded` vor `unsureDespite`, `unsureExact`).

## Prüfrunde 28.12., Lauf 14

Grundlage: Nachprüfung Lauf 13 Funktion (AB1–AB4 und Empfehlung; Stand 52841d18c, CI 200 Tests grün). Kern unverändert.
Swift nicht gebaut (kein Mac, keine CI angestoßen).

- **AB1 „Erneut prüfen“ nach Rezepturänderung:** Die Frist einer Zeile zählt ab `ShelfInsights.recheckBase` (eigenes
  Datum, oder bei `recheckedLater` das Datum der neuesten Prüfung gleicher Marke + Name). `recheckRows` (einmal
  gruppiert) liefert Zeile, Kennung und Fristbeginn für `dueForRecheck` und `RecheckReminder.plans`; eine schon geplante
  Mitteilung rückt nach hinten, wenn eine solche Prüfung dazukommt (`max(planned, fällig)`). Detail-Hinweis „älter als
  drei Monate“ über `ShelfInsights.isDue` (Etiketten ohne Namen wie vorher). Ohne Marke unverändert.
- **AB2 Stelle im Foto:** Texterkennung auf dem Originalfoto (`PhotoSpot.searchImage`: aufrecht, volle Auflösung),
  Aufrichten jetzt mit im `Task.detached` (vorher auf dem Hauptthread); läuft per `async let` gleichzeitig mit dem
  Verkleinern der Anzeige (2048 px). Fundstelle als Anteil, Ausschnitt weiter aus dem Anzeigebild.
- **Schema (Empfehlung):** `Sources/Store.swift`: `SpurenfreiSchemaV1` (`VersionedSchema`, 1.0.0, Modell `Check`
  unverändert, kein Umbenennen), `SpurenfreiMigrationPlan` (nur V1, keine Stufe; Anleitung für V2 mit
  `MigrationStage.lightweight` im Kommentar), `SpurenfreiStore.container`/`appContainer` (gleicher Speicherort wie vorher
  `.modelContainer(for: Check.self)`; Rückfall ohne Plan, zuletzt nur im Speicher, nichts wird gelöscht).
  `SpurenfreiApp` nutzt `.modelContainer(container)`.
- **Z6 echter Test:** Konstante `notesReadForOnlyOnSave` ersetzt durch `CheckResultView.checkToSave(existing:…readFor:)`
  (nur ohne gesicherte Prüfung, setzt den Vermerk); `save()` nutzt sie.
- **AB4 neutraler Hinweis:** `shelf.row.older` = „Gleicher Name, andere Zutaten – zuletzt am … geprüft“, `detail.older`
  nennt „andere Sorte oder neue Rezeptur“ und „Vergleiche die Zutatenliste auf deiner Packung“ (8 Sprachen). Bernstein,
  kein ruhiges Urteil wie bisher.
- **AB3 Sellerie „möglich“:** Hühner-, Geflügel-, Rinder-, Kalbs-, Wild-, Lamm-, Enten-, Bratenfond; Knochen-, Kraftbrühe
  (auch Rinderkraftbrühe); Hühnersuppe; chicken/beef bouillon, bone broth, chicken soup; fremdsprachig bouillon de
  poulet/volaille, fond de veau/volaille, brodo di pollo/carne, caldo de pollo/carne/galinha, kippen-/runderbouillon,
  rosół (nur ganzes Wort, mit/ohne „ł“, auch „rosołowa“). Bewusst nicht „fond“ allein (eine Ausnahmeliste stünde im
  Nachschlagen unter „zählt nicht“, „Fischfond zählt nicht“ wäre falsch beruhigend).
- **Nachbau AB3:** `scratchpad/py31` (Kopie py29, `lib31.py`/`cmp31.py`, alt = Stand 52841d18c): 7212 Proben
  (py7b…py23, py27, py29), 0 verloren, 0 schwächer, 36 neu (alle gewollt). Gegenproben ohne Befund: Fischfond, Fondant,
  Fondue, fondu, fond de teint, Käsefondue, cioccolato fondente, rosolio, Brühe, Bouillon u. a.
- **Texte:** `check_strings.py`: Übersetzungen OK.
- **Tests:** neu 6 `testLauf14…` (AB1, AB2, Schema, AB4, AB3, Vermerk). Gewollt geändert (mit Kommentar):
  `testLauf12Y6…` (AB1: alte Zeile nicht mehr fällig, Mitteilung ≥ 89 Tage nach der neuen Prüfung),
  `testVariantsStaySeparateEverywhere` (AB1: beide Zeilen am selben Tag → Sammel-Mitteilung, beide Kennungen),
  `testLauf13Z6…` (Konstante entfallen).

### Kompilier-Risiken (Lauf 14, nur in der CI prüfbar)
- `VersionedSchema` mit `static var versionIdentifier = Schema.Version(1, 0, 0)` und `static var models` (Swift 5).
- `ModelContainer(for: Schema, migrationPlan:, configurations:)`, `ModelConfiguration(url:)`, `ModelContext(container)`.
- Öffnen einer unversioniert angelegten Datei mit Plan (Test `testLauf14SchemaVersionedContainer`); scheitert es, nimmt
  die App den alten Weg ohne Plan.
- `async let` in `.task` mit `UIImage`; `UIGraphicsImageRenderer` im `Task.detached` (`PhotoSpot.normalized`).
- Tupel `(id:check:base:)` aus `recheckRows`; `Schema.entities.map(\.name)` im Test.

### Bis fertig fehlt nur noch (Inhaber/Steuerung/Kern)
- **Inhaber:** Support-Adresse (P3); Name der App (P8); Ja zur Einreichung nach Messlatte 3.1 Nr. 11.
- **Steuerung:** Proxy veröffentlichen (P4); CI-Lauf für Lauf 14 und Bildschirmfotos (Zeile „Gleicher Name, andere
  Zutaten“); Fach-Gegenlesen der Decknamen (inkl. Z4/Z5/AB3); Messlauf KI-Lesequalität; Freigabe nach Messlatte 3.1 Nr. 11.
- **Am Gerät:** „Stelle im Foto“ mit Kleingedrucktem am echten 12-MP-Foto (AB2); Öffnen einer Datenbank aus einer
  älteren Fassung nach Update (Schema).
- **Kern:** L1 (`Theme.Backdrop`), L4/L7 (Fragebogen), L8/H7 (`TabShell`), L11/L12/H10/H11 (Bezahlseite), L13/H9
  (Profil), H6, F8–F12; Kamera liefert 12 MP auf den Hauptthread (Z2-Rest, `Camera.swift`).
- **App-seitig:** nichts Freigabe-Blockierendes offen.

## Prüfrunde 28.12., Lauf 15 Design

Grundlage: Design-Nachprüfung Lauf 14 (Bilder 67f74c406). Sicherheitsverletzungen O1 und O3 zuerst behoben. Erkennung
(`Detector`) unverändert, Kern unverändert.

- **O1 Karte kürzt nie (Sicherheit):** Ursache war kein `lineLimit`, sondern ein fester Text „Cashews …“ in allen 10
  Kartensprachen (sah aus wie abgeschnitten, vier Schalenfrüchte fehlten). Jetzt die volle EU-Liste (Anhang II: acht
  Schalenfrüchte) in de/en/fr/es/it/pt/nl/pl/tr/el, ohne Auslassungspunkte (`CardTexts.swift`, `CardLanguage.hasEllipsis`).
  Allergene/Beispiele in Vorschau und Vollbild mit `lineLimit(FullCardView.allergenLineLimit)` = nil; Platzmangel →
  kleinere Fassung, dann Scrollen (wie Lauf 12). Geteilter Text enthält die volle Liste.
- **O3 Kachel nie grün (Sicherheit):** `PackColor.tile` entsättigt (≤ 0,28) und ersetzt Grüntöne (50°–195°) durch
  gedämpftes Beige-Braun (35°); Helligkeit 0,42–0,88. Gespeicherte Farbe bleibt, gedämpft wird beim Zeichnen.
  Urteils-Abzeichen 28 pt mit 20-pt-Zeichen (vorher 20/12). Buchstabe einheitlich, auch bei Gericht/Speisekarte
  (`CheckRow.tileName`).
- **O4 Kein Treffer:** eine Überschrift „Kein Treffer für Mia – keine Garantie“ (`verdict.none.headline.for`), keine
  Zeile „Keine Garantie.“ mehr, kein „Nichts gefunden.“ darüber, Hinweis ein Satz ohne eigene Fläche
  (`verdict.none.hint`: „Bei schwerer Allergie das Etikett immer selbst lesen. Rezepturen ändern sich.“), sichtbar ohne
  Scrollen direkt unter der Begründung. Querverweis „Ich: nicht geeignet (2 Treffer) ›“ (`cross.status.*`), rot bei
  meiden. Zeichen „Kein Treffer“ überall `minus.circle` (`NoHitMark`) statt Lupe; nie Häkchen, nie Grün.
- **O7 Legende:** eine Zeile, zwei Zeichen (Fläche = steht drin, gestrichelt = Spur oder möglich), ohne Farbpunkte.
  Dunkle Treffer-Fläche `hitFill` #6A2A28 (vorher #4A2220, 1,03:1 zum dunklen Bon = unsichtbar; jetzt 1,31:1, Tinte
  darauf 9,0:1, Rot-Schrift 6,3:1).
- **O8:** `reason.contains` ohne Beugung: „Haselnüsse: Teil der Gruppe Schalenfrüchte (Nüsse)“ (8 Sprachen).
  „Weitere Allergene im Produkt“ als Karte auf Papier. Abstand unter dem Inhalt 64 statt 40 pt, Verlauf über „Fertig“
  32 statt 24 pt. Kopfleiste des Ergebnisses `.ultraThickMaterial` statt deckendem Leinen.
- **O2:** „Alle 10“ fest links, die Sprachreihe läuft rechts bis zum Rand mit 44-pt-Ausblendung, links 12-pt-Kante.
- **O9 Stelle im Foto:** Ausschnitt bleibt in der gelesenen Zeile (+ halbe Zeilenhöhe) und mittig auf dem Wort (kein
  roter Packungsblock mehr), keine Bildunterschrift bei Fund, Blatt gleich in voller Höhe ohne Griff (eine
  Schließen-Form).
- **O10 (App-Teil):** „Zuletzt geprüft“ mit zwei Produkten wieder auf „Prüfen“ (`ShieldView.recent`, Zeilen wie in
  „Produkte“, antippbar). Bon „Neuer Beleg“ mit Zacken oben und unten.
- **O11 Schutzplan:** eigene Einträge (Kiwi) unter „Darauf achtet Spurenfrei“; ohne eigene Einträge Hinweis
  „Eigene Zutaten wie Kiwi fügst du im Profil hinzu.“ Abstand Inhalt–Knopf 32 + 12 pt, Verlauf über dem Knopf.
- **O6 (App-Teil):** Stufen-Symbole `1/2/3.circle.fill` statt „! / !! / !!!“.
- **Nur notiert (Kern):** O5 Kern-Bildschirme grau; O6 Stufen als 1–3 Punkte bräuchte eigene Ansicht in
  `OnboardingFlow` (nimmt nur SF-Symbol-Namen); O10 Menüleiste weiß auf Beige (`TabShell`); O12 Profil/Bezahlseite.
- **Nicht geändert:** Chips „enthalten“ (Fläche, Achteck, volle Kante) vs. „Spur“ (gestrichelt) bleiben bewusst
  verschieden – „enthalten“ muss stärker wirken als „Spur“.
- **Texte:** neu `verdict.none.headline.for`, `verdict.none.hint`, `cross.status.avoid/traces/unclear`,
  `plan.watch.custom`, `home.recent`; geändert `reason.contains` (je 8 Sprachen). `check_strings.py`: Übersetzungen OK.
- **Tests:** neu 6 `testLauf15Design…` (Karte kürzt nie in allen 10 Kartensprachen inkl. geteiltem Text; Kachel nie
  grün über 120 Farbtöne × 3 Sättigungen × 3 Helligkeiten; Kein Treffer; Sprachreihe/Stufen/Legende; Begründung/Foto;
  Zuletzt/Schutzplan). Gewollt geändert (mit Kommentar): `testSafetyColorsBeleg` (hitFill dunkel),
  Beleg-Test (bottomPadding 64), `testLauf6NothingFoundShowsWarning`, Legende-Tests Lauf 7/10 (2 statt 4 Schlüssel,
  1 Zeile), `testLauf7DesignPrintSlotAndBars` (Verlauf 32), Lauf-9-Kein-Treffer- und Querverweis-Test, `testLauf10V1…`
  (kein Kicker), Lauf-11-Produkte-Test (Abzeichen 28/20), `testLauf11DesignStartCalm` (`.recent`),
  `testLauf12DesignNoHitHeaderAndCrossAlert` (Zeichen, keine Garantie-Zeile).

### Kompilier-Risiken (Lauf 15, nur in der CI prüfbar)
- `@Query` neu in `ShieldView` (SwiftData-Import vorhanden) und `NavigationLink` zu `CheckDetailView` dort.
- `.toolbarBackground(Material, for: .navigationBar)` mit `static let headerMaterial: Material` im View-Typ.
- `UIColor.getHue(_:saturation:brightness:alpha:)` in `PackColor.tile` und im Test; `ClosedRange<CGFloat>.contains`.
- `NoHitMark` (kein View-Typ) wird aus `CrossCheck` (nicht MainActor) gelesen; `VerdictTone.of` dort ebenso.
- `let`-Deklarationen in ViewBuildern (`ShieldView.body`, `ShieldPlanView`), `Text.lineLimit(Int?)` mit statischem Wert.
- Test legt `Check`-Objekte in einem In-Memory-`ModelContainer` an (wie bestehende Gruppentests).

## Prüfrunde 28.12., Lauf 16 Design

Grundlage: Design-Nachprüfung Lauf 15 (Bilder 9cfc2d534, Ø 7,4 / App-eigen 8,0). Erkennung (`Detector`) und Kern
unverändert; Kern-Befunde Q10–Q14 nicht bearbeitet.

- **Q1 (Sicherheit):** `CheckReport.reasonRows` – je gezähltem Treffer eine Zeile, auch Spuren („Im Spurenhinweis des
  Herstellers genannt“, `bon.reason.trace`); Zutat = Allergen „Steht als Zutat in der Liste“ (`bon.reason.listed`).
  `rows`/`detail(for:)` unverändert.
- **Q2 (Sicherheit):** Produktliste „Kein Treffer – keine Garantie“ (`shelf.row.none`, bis 2 Zeilen), Zeichen überall
  `info.circle` in Schiefer statt `minus.circle` (`NoHitMark`, `NoHitMark.forbidden`).
- **Q3:** Querverweis „Ich: nicht geeignet · 2 Treffer“ (`ViewThatFits`, sonst Trefferzahl ganz in Zeile 2); Vermerk
  im Bericht nur „Gelesen für Mia“ (`ReadNote.label`, `showsTime: false`).
- **Q4 (Sicherheit):** „Weitere Allergene im Produkt“ nie zugeklappt (`othersCollapsible = false`).
- **Q5 (Sicherheit):** Legende Zeile 2 fest „Farbe: ● meiden ● Vorsicht“ (`bon.legend.color`); Muster weiter in der
  Farbe nach Stärke der Person.
- **Q6:** Ausschnitt = ganze Zeile (`zoomRegion`), Rahmen 2 pt, oben/unten ≤ 15 % Zeilenhöhe Luft (12-pt-Zeile: 2,8 pt
  Reichweite statt 5,5), Foto in Graustufen (`photoSaturation = 0`).
- **Q7:** Start ≈ 55 pt kompakter (Sucher 104 statt 130, Abstände 12/11, Bon 14/18).
- **Q8:** Produktkachel als Mini-Beleg: Zeichen der Art, Rand und markierte Zeile in der Farbe der Stärke
  (`CheckRow.tileEdge`), kein Buchstabe, keine Packungsfarbe.
- **Q9:** Schutzplan „Nüsse“ (`shortTitle`) + „Nüsse heißt alle Schalenfrüchte: …“ (volle EU-Liste aus den Kartentexten,
  `plan.watch.nuts`); Seite enger (14/8/8), Rollbalken sichtbar und blinkt beim Öffnen.
- **Q16:** Kartenvorschau zeigt die Aufschlüsselung wie das Vollbild (`AllergyCardScreen.previewLine`).
- **Q15 offen (Kern):** Die Menüleiste malt der Kern mit `Color(uiColor: .systemBackground)` (`TabShell.barBackground`,
  dunkel Schwarz). App-seitig nicht änderbar → Kern-Befund.
- **Tests:** neu 10 `testLauf16…`. Gewollt geändert (Kommentar „Lauf 16“): Legende 4 Schlüssel/2 Zeilen (3 Tests),
  `lineSymbol(none)`, `viewfinderHeight` 104, `countSuffix` „ · “, D25-Kommentar.

### Kompilier-Risiken (Lauf 16, nur in der CI prüfbar)
- `ViewThatFits(in: .horizontal)` mit `Text`-Verkettung aus privater Funktion; `.scrollIndicatorsFlash(onAppear:)` (iOS 17).
- Neuer gespeicherter Parameter `ReadNote.showsTime` (Memberwise-Init-Reihenfolge personName, date, readFor, showsTime).
- `XCTAssertEqual` mit `Color?` gegen `Color` (Legende-Test); `UIColor.resolvedColor(with:)` im Kachel-Test.

## Prüfrunde 29.12., Lauf 18 Funktion

Grundlage: Funktions-Nachprüfung Lauf 17 (Stand d17328364, G1–G11). Kern und Proxy unverändert.

- **G1 (Erkennung):** Trennstrich mitten im Wort („Wei-zenmehl“, „Sel-lerie“, „Erd-Nüsse“, auch mit Zeilenumbruch):
  `Detector.joinedWords` (nur Strich zwischen zwei Buchstaben, nicht vor „free/frei/vrij“, nicht nach „non“).
  `find` und Gruppen (`IntoleranceGroup.status`) durchsuchen diese Fassung nur, wenn die Fassung wie gelesen nichts
  findet – ein bisheriges Ergebnis bleibt genau so („buckwheat-noodles“ bleibt „möglich“).
- **G2 (Erkennung):** Fruktose sicher auch „Isoglukose“, „isoglucose“, „fruit sugar“; neu „möglich“ (`IntoleranceGroup.unsure`):
  Fruchtsüße, Apfelsüße, Fruchtsaft, Apfel-/Birnensaft (auch -konzentrat), Dattelsirup, Datteln, Trockenfrüchte,
  Trockenobst, Dörrobst, Rosinen, Sultaninen und englisch. „Glukose-Fruktose-Sirup“ traf schon über „fruktose“.
  Ausnahme „raising“ (Backtriebmittel). **Fach-Gegenlesen nötig (Steuerung):** Umfang der Fruktose-Gruppe und was
  sicher bzw. „möglich“ ist (Gesundheits-Inhalt, mit der Messlatte abstimmen).
- **G4 (Erkennung):** Milch auch „wholemilk“, „skimmilk“, „goatmilk“, „cowmilk“, „sheepmilk“, „icecream“, „sourcream“ u. a.
  (`anywhere`); Pflanzendrinks („oatmilk“, „coconutmilk“) bleiben ohne Befund.
- **G5:** `CheckReport.spotReason` sucht zuerst über das Wort (gefundenes Wort oder `Detector.find` im Wort) über
  alle Treffer, mehrere Treffer je eine Zeile; die Zutat nur als Rückfall.
- **G6:** `LabelMarking`: Prüfungen tragen eine Kennung (`TaggedCheck`); im übersetzten Spurensatz bekommt jedes Wort das
  Originalwort desselben Allergens.
- **G7:** Suchwörter-Liste zeigt alle Wörter beider Tabellen samt `overrides`, „möglich“-Wörter getrennt
  (`SearchedGroup.possible`, Text `lookup.unsure`), Laktose mit allen Milch-Wörtern; Zahl = sicher + möglich.
  „Nachschlagen“ zeigt bei Gruppen die „möglich“-Wörter.
- **G8:** Beispiel „Hafer-Kekse“ auf Mias Merkliste (`DemoProducts.oatCookiesSavedFor`), nicht auf der von „Ich“;
  Zeile in „Produkte“ warnt rot „Auf der Merkliste, aber jetzt mit Treffer – passt nicht“ (`CheckRow.warnsSaved`,
  `favorite.nowHit`, 8 Sprachen).
- **G9:** `CrossCheck.flagged`: bei gelbem Urteil (Spur, unklar) stehen die roten anderen Personen da.
- **G10:** `Household.extras` liest jede Person einzeln; unlesbare Einträge bleiben beim Speichern erhalten
  (`Household.unreadable`, `encode(_:keeping:)`, alle Speicherstellen in `ProfileScreen`).
- **G11:** `AllergyProfile.context` entfernt (berechnet, kein gespeichertes Feld, kein `@Model`). APP.md: höchstens
  2 Fotos, 30 Prüfungen pro Gerät und Minute statt „Tagesgrenze“.
- **G3 nicht gebaut.** Ohne Risiko ginge: Zeichen wie „…“, „?“, „[“ in einer Zutat setzen „teilweise gelesen“ (nur strenger).
  Unscharfer Abgleich („Weizn“, „Milsch“) nicht ohne Fehlalarm-Prüfung.
- **Nachbau:** `py35/detector.py` (Tabellen direkt aus der Swift-Datei), alle Erkennungs-Testfälle 1067/1067 alt und
  neu gleich, neue Fälle 62/62; Vergleich alt/neu über 1991 Texte × 14 Allergene + 5 Gruppen: 0 Treffer entfernt, 42 hinzu.
- **Tests:** neu 9 `testLauf18…`; gewollt geändert (Kommentar „Lauf 18“): Zählung in `testLauf17R2…` (`group.count`).

### Kompilier-Risiken (Lauf 18, nur in der CI prüfbar)
- ICU-Muster mit `(?<!\bnon)` und `\p{L}` (`Detector.wordHyphen`); scheitert es, ist G1 still aus (Tests schlagen an).
- Tupel-Typalias mit Closure (`LabelMarking.TaggedCheck`); `LenientExtra` mit `try? ExtraPerson(from:)`.
- Memberwise-Init `IntoleranceGroup(…, excluded:, unsure:)` und `SearchedGroup(…, possible:)`.

## Prüfrunde 29.12., Lauf 24 Design
Grundlage: Design-Nachprüfung Lauf 23 (AB1–AB16; AB8–AB14 Kern, nicht bearbeitet). Leitlinie vereinfachen. Erkennung unverändert.
- **AB1 (Sicherheit):** `HitChip.style` – jeder Chip trägt `status.symbol` (vorher Spur/möglich ohne Zeichen).
  `ReceiptLegend`: drei Einträge „enthalten / Spur / möglich“ (Wörter der Chips, Wort selbst wie im Text markiert, davor
  `FindingStatus.symbol`); Sammeleintrag „Spur oder möglich“ entfernt (`bon.legend.filled`, `bon.legend.dashed` gelöscht).
  `VerdictHeader.symbol` ruft `CrossCheck.symbol` (vorher zwei gleiche Tabellen); Achteck-Literale → `FindingStatus.contains.symbol`.
- **AB2 (Sicherheit):** gemessen: Mia-Begründung 2 endet y ≈ 815, Kante y ≈ 762; Verdichten brächte ≈ 10 pt (Ich fehlen
  ≈ 190 pt). Darum `ReasonEdgeHint`: „n weitere Begründungen ↓“ über dem Verlauf, solange Begründungen darunter liegen,
  Tippen scrollt hin (Bericht nach dem Foto und gespeicherte Prüfung).
- **AB3:** Blatt „Stelle im Foto“ zeigt unter dem Titel „gefunden als „Haselnüsse““ (`PhotoSpotView.foundLine`, `bon.found`).
- **AB4:** überall „Allergie-Karte“ (Menü, Start-Zeile statt „Notfall-Karte“, Schutzplan, leere Karte), 8 Sprachen; fr einheitlich „carte d’allergie“.
- **AB5:** Kopfleiste `toolbarBackground(Palette.linen)`, Sichtbarkeit automatisch (in Ruhe keine Fläche/Kante).
- **AB6:** `PhotoSpotView.sheetChrome` 100 → 72 (gemessen 69 pt über dem Inhalt, 64 pt leerer Fuß).
- **AB16:** Karte: 24-pt-Verlauf über der Menüleiste, `bottomPadding` 24 → 48.
- **Tests:** neu 7 `testLauf24…`; gewollt geändert (Kommentar „Lauf 24“): Legenden-Tests (Lauf 9/10/11/16), Chip-Zeichen
  (Lauf 9, Lauf 22-Kommentar), `bottomPadding` der Karte.

### Kompilier-Risiken (Lauf 24, nur in der CI prüfbar)
- `ReasonEdgeHint` (ViewModifier mit `ScrollViewProxy`, `GeometryReader` mit `let` im Builder, `onPreferenceChange` mit Dictionary).
- `ToolbarItem(placement: .principal)` in `if let` im Toolbar-Builder (`PhotoSpotView`).
- Lage des Hinweises/der Verläufe am Gerät ungeprüft (Annahme: Overlay achtet den unteren Sicherheitsbereich der Knopf-/Menüleiste).

## Prüfrunde 29.12., Lauf 25 Design
Grundlage: Design-Nachprüfung Lauf 24 (AE1–AE15; AE6 Legende bewusst nicht, AE7–AE9/AE12–AE15 Kern, nicht bearbeitet).
Leitlinie vereinfachen. Erkennung unverändert.
- **AE1 (Sicherheit):** Hinweis schwebt nicht mehr über dem Inhalt (lag auf „Kann Spuren von Erdnüssen“). `ReasonEdgeHint`
  misst nur noch (`hasMore`), `ReasonMoreButton` steht in der Fertig-Leiste über dem Knopf bzw. in der gespeicherten
  Prüfung als eigene Leiste (`safeAreaInset`) unten. Entfernt: Kapsel-Overlay, `ReasonEdgeHint.bottomGap`.
- **AE2 (Sicherheit):** ohne Zahl: „Weitere Begründungen ↓“ (`bon.reasons.more`), solange eine Begründung nicht ganz lesbar
  ist. Entfernt: `bon.reasons.more.one`, `bon.reasons.more.many`.
- **AE3:** Belegkopf ohne Zeilengrenze (`headTitleLineLimit = nil`). Eine Uhrzeit je Prüfung: `CheckResultView.checkTime`
  vor und nach dem Sichern, gespeichert über `checkToSave(…, date:)`; Bildschirmfotos fest 9:41, Beispielprüfungen 9:40 (`seedTime`).
- **AE4:** Titel „Stelle im Foto“ immer als linksbündiges `principal`-Element (`titleAlignment = .leading`).
- **AE5:** „Spur“ (de) / „trace“ (en) in `status.traces`, `summary.traces`, `cross.status.traces`; Begründungen alle
  „gefunden …“: `bon.reason.trace`, `bon.reason.listed` umformuliert, eigene Einträge `bon.found` / neu `bon.found.part`
  statt „Steht in der Zutat: …“ (nur Anzeige; `hit.reason` unverändert).
- **AE10:** Trennlinien zwischen den Schutzplan-Schritten entfernt (`showsStepDividers = false`).
- **AE11:** Karte bleibt im Dunkelmodus hell (zum Vorzeigen besser lesbar), dunkler Rand bleibt; VoiceOver-Hinweis
  `card.preview.light.hint` nur im Dunkelmodus.
- **Tests:** neu 7 `testLauf25…`; gewollt geändert (Kommentar „Lauf 25“): `testLauf24AB2HiddenReasonsHint`, Kommentar Lauf 16 Q1.

### Kompilier-Risiken (Lauf 25, nur in der CI prüfbar)
- `onChange(of:initial:)` im ViewModifier; `safeAreaInset` innerhalb `ScrollViewReader` (Fertig-Leiste braucht den Proxy).
- `principal` mit `frame(maxWidth: .infinity, alignment: .leading)` – Lage am Gerät ungeprüft.
