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
