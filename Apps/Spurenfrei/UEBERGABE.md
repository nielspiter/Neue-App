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
- Polnisch fehlt als Sprache der Allergie-Karte (Karte hat weiter 9 Sprachen; polnische App-Nutzer bekommen Englisch vorbelegt).

### Am Gerät / KI ungeprüft
- Alles Swift ist ungebaut; CI und Fotos stehen aus.
- KI ungeprüft: ob die KI den neuen Hinweis `mode` befolgt.
- Am Gerät ungeprüft: „Stelle im Foto“ (Texterkennung am echten Foto, Rahmenlage), Helligkeit im Vollbild,
  Mitteilungs-Erlaubnis nach Verbot in den Einstellungen, Mail/Teilen-Menü.
