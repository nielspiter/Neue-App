# Prüfung Spurenfrei: Tut jede Funktion, was sie verspricht?
App: Spurenfrei (Apps/Spurenfrei, Proxy-ID `allergy`) · Zweig `claude/project-thread-hebc7k` · Commit `45eaf44f0` · nur gelesen, 26.12.2026
Soll-Quellen: SOLL.md, APP.md (LEITBILD, BEGRUENDUNG, VORSTELLUNG, UEBERGABE gibt es nicht). Eine Entscheidungsdatei `koordination/entscheidungen/<id>.md` gibt es für Spurenfrei nicht; die Wünsche stammen aus WUENSCHE_INHABER.md.
**Urteil:** Der Abgleich auf dem iPhone ist sorgfältig gebaut und gut getestet. Über „Text berichtigen“ kann aber eine falsche Entwarnung entstehen, und drei Bedienelemente sind nur Schein (Modus-Knöpfe, Beschreibungsfeld, „Fehler melden“).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| 14 EU-Allergene + eigene Einträge im Profil | P1, Fig | geht | ProfileScreen.swift:139-180; Test testProfileRoundTripAndCleaning |
| Mehrere Personen, Urteil je Person | P2, Fig (Familie) | geht | ProfileScreen.swift:76-92, CheckResultView.swift:29-31; testHouseholdCombinedAndActive |
| Zutatenliste per Foto lesen | V1, Soosee | halb | Lesen durch die KI ist im Repo nicht getestet (Messlauf nur laut SOLL, unsicher); `sendsFineDetail` fehlt → 1280 px bei Kleingedrucktem (Recipe.swift:70-81, ImagePrep.swift:13-16) |
| Decknamen-Abgleich auf dem Gerät | P6, V3, SafeBite | halb | testHiddenNamesAndExclusions gut. Nachgerechnet (Python-Nachbau von Detector.find) gibt es Fehlalarme: „Maisgrieß“/„Reisgrieß“ → enthält Gluten (Detector.swift:29), „Austernpilze“ → Weichtiere (:105), „Kokosnussmilch“, „Butterbohnen“ → Milch (:66). „Eiweiss“ (Schweizer Schreibung) wird nicht einmal als „möglich“ erkannt (:44) |
| „Spuren“ als eigene Stufe, bei schwerer Allergie meiden | P4 | geht | Detector.swift:234-237, Models.swift:167; testTracesOnlyAndSeverity |
| Nie „nichts gefunden“ ohne ganz gelesene Liste | P5, A12, F1 | halb | Models.swift:246-249 + testNothingFoundOnlyWithFullReadableLabel. ABER „Berichtigen“ setzt die Liste immer auf „ganz gelesen“ und löscht alle KI-Befunde (Models.swift:96-99); dieser Test schreibt das sogar fest (Tests:76-87). Bei leerem Profil heißt es „Keine deiner Allergene gefunden“ (:246) |
| Gelesenen Text berichtigen, offline neu prüfen | P3, A11 | halb | Funktioniert (CorrectionView.swift:50-51), aber geänderte fremdsprachige Zeilen verlieren ihre Übersetzung (Models.swift:87-91). Beispiel: „latte scremato“ ergibt keinen Milch-Treffer → **falsche Entwarnung** |
| Gelesene Liste mit Markierung, Buchstaben je Allergen | P3, B2.1 | geht | CheckReport.swift:238-295; testOthersAndIngredientMarking |
| Gericht: nur Fragen, nie Entwarnung | F3 | geht | Models.swift:198-206, 249; testAIGuessIsOnlyPossibleOnLabels |
| Speisekarte mit Buchstaben A–R | SafeBite | halb | Die Buchstaben liest nur die KI (allergy.ts:71-73); in der App getestet ist nur die Zuordnung (testMenuDishHits) |
| Knöpfe „Zutatenliste / Gericht: Fragen / Speisekarte“ | P3, F3 | **Schein** | Alle drei rufen dasselbe `onScan` auf, die gewählte Art wird nicht übergeben (ShieldView.swift:99-101, 111) |
| Feld „Optional: z. B. Rückseite der Packung“ | Kern-Ablauf | **Schein** | Der Text wird gesendet (ScanFlow.swift:653), aber `userText` im Rezept nutzt ihn nicht (allergy.ts:83-87) |
| „Fehler melden“ | P8 | **Schein** | Führt auf support.html, dort steht „[Support-E-Mail eintragen]“ (CheckReport.swift:344-350, docs/spurenfrei/support.html) |
| Warnsatz „Etikett selbst lesen“, Notfall-Hinweis | P8, B2.3 | halb | CheckReport.swift:334-343, ShieldView.swift:181-191; nur Code, kein Test |
| Allergie-Karte in 9 Sprachen, offline, gratis | V2, Soosee | geht | CardTexts.swift:31; testCardLanguagesAreComplete. Eigene Einträge bleiben unübersetzt (mit Hinweis) |
| Verlauf, Suche, Filter | P7 | halb | ShelfView.swift:28-43, kein Test; „Meiden“ und „Zum Meiden“ zählen auch Spuren bei leichter Allergie (:38, :136), anders als das Urteil |
| Merkliste je Person | P7, ALLiCANEAT | geht | Models.swift:331-343; testFavoritesPerPerson |
| Rezeptur-Vergleich beim erneuten Prüfen | APP.md | geht | Models.swift:379-403; testRecipeChanges, testPreviousAndRecheck (abhängig vom Produktnamen, den die KI liest) |
| Erinnerung „erneut prüfen“ nach 90 Tagen | SOLL §13 | halb | Planung getestet (testRecheckReminderPlans). Der Schalter bleibt „an“, wenn Mitteilungen später in iOS verboten werden: der Status wird nie geprüft (ProfileScreen.swift:48-52, 94-107). Überfällige Produkte werden bei jedem Öffnen neu auf morgen gelegt → täglich dieselbe Mitteilung (RecheckReminder.swift:26-38, RootView.swift:56) |
| Export der Prüfungen als Text | A17 | halb | ShelfView.swift:60-89, kein Test |
| Decknamen nachschlagen | ALLiCANEAT | halb | AliasLookupView.swift nutzt dieselbe Tabelle; getestet ist nur `pretty` |
| Fehlversuch kostet keine Gratis-Prüfung | A10, AllergySnap | geht | RootView.swift:41, Models.swift:57-60; testWrongSideDoesNotCount |
| Unverträglichkeiten als Gruppen | ALLiCANEAT | geht | Detector.swift:123-157; testIntoleranceGroups |
| Viele Ernährungsformen (vegan usw.) | Fig (Marktführer) | fehlt | Nur 5 Gruppen + freie Wörter |
| Barcode-Scan | Fig | fehlt | Bewusst weggelassen (SOLL §13) |
| „Zeigt auch, was geht“ (Alternativen) | Fig | fehlt | Keine Vorschläge |
| Datenschutz: nur Datenblatt-Felder gesendet | APP.md | halb | Das Profil wird nicht gesendet (`AllergyProfile.context` wird nirgends benutzt, Allergens.swift:158). Gesendet, aber nicht im Datenblatt: Geräte-Kennung X-Device-Id (AnalysisClient.swift:136) und Freitext `description` (ScanFlow.swift:653) |
| „Ich“-Seite: Foto geht an OpenAI | Kern | geht | Kein `AIProvider` in project.yml → .openAI (AppConfig.swift:80-86); Proxy `PROVIDER = "openai"`, MODELS leer (wrangler.toml:9) |
| „Alle Daten löschen“ | Kern | halb | Löscht wirklich alles: Prüfungen, Personen, Profil, Zwischenspeicher, Zustimmung, Mitteilungen (ProfileScreen.swift:109-117, CoreServices.swift:202-206). Die Rückfrage nennt aber nur „Verlauf, Fortschritt und Einstellungen“ (Kern de.strings:98), nicht das Allergieprofil, die Personen und die Zustimmung |
| Proxy-Schema passt zum Lesecode | Technik | geht | allergy.ts:27-41 ↔ Models.swift:50-54, Allergen-Kennungen gleich; es gibt keinen Proxy-Test für `allergy` |
| Ohne Netz, Neustart | Kern | halb | Fehler „offline“ kommt aus dem Kern (AnalysisClient.swift:167); Daten in SwiftData/UserDefaults; kein Test |
| 8 Sprachen (DE EN FR ES IT PT NL PL) | Wunsch Inhaber | fehlt | Nur de.lproj und en.lproj |
| Internationaler Name | Wunsch Inhaber | fehlt | „Spurenfrei“ |

## Aufgaben (nach Wirkung)
1. **Spurenfrei-P1** Berichtigen kann falsch entwarnen. Änderung in Models.swift `corrected()`: `listReadable` nur auf `.full` setzen, wenn der Nutzer in CorrectionView.swift ein neues Häkchen „Ich habe die ganze Liste geprüft“ setzt. KI-Befunde als „möglich“ behalten. Hat eine geänderte Zeile eines fremdsprachigen Etiketts keine Übersetzung mehr → „unklar“. Test Tests:76-87 umschreiben. Abnahme: Neuer Test mit italienischer, nur teilweise gelesener Liste: eine Zeile auf „latte scremato in polvere“ berichtigt, Milch-Profil → Urteil ist nicht `.nothingFound`. Braucht Inhaber: nein.
2. **Spurenfrei-P2** Fehlalarme bei Alltagszutaten. Änderung in Detector.swift: „maisgrieß“, „reisgrieß“, „hirsegrieß“ bei Gluten ausschließen, „austernpilz“/„oyster mushroom“ bei Weichtieren, „kokosnussmilch“ und „butterbohne“ bei Milch. „eiweiss“ und „milcheiweiss“ mit ss ergänzen. Abnahme: Neue Fälle in testHiddenNamesAndExclusions laufen in der CI grün. Braucht Inhaber: nein (Gegenlesen durch eine Fachperson laut SOLL bleibt offen).
3. **Spurenfrei-P3** „Fehler melden“ führt ins Leere. Änderung in CheckReport.swift:344-350: eine Mail öffnen mit Produkt, Urteil und gelesenem Text, ohne Foto; dazu die Adresse in docs/spurenfrei/support.html eintragen. Abnahme: Im Simulator öffnet der Knopf eine Mail mit ausgefülltem Text. Braucht Inhaber: ja (Support-Adresse).
4. **Spurenfrei-P4** Modus-Knöpfe ohne Wirkung. Änderung: In ShieldView.swift die gewählte Art an RootView geben und über `ScanFlowConfig.context` als `mode` mitschicken; in allergy.ts `userText` den `mode` als Hinweis aufnehmen. Oder die drei Knöpfe zu einem zusammenlegen. Abnahme: Neuer Proxy-Test `allergy.test.ts`: `mode=dish` steht im Nutzertext. Im Simulator zeigt „Gericht: Fragen“ den Gericht-Ablauf. Braucht Inhaber: nein.
5. **Spurenfrei-P5** Beschreibungsfeld wird gesendet und nicht genutzt. Änderung: `descriptionPrompt` in Recipe.swift:75 entfernen; im Datenblatt von APP.md die Geräte-Kennung nachtragen. Abnahme: Im Simulator gibt es vor dem Prüfen kein Freitextfeld mehr; das Datenblatt nennt X-Device-Id. Braucht Inhaber: nein (Entfernen). Ja nur, wenn der Text stattdessen an die KI gehen soll.
6. **Spurenfrei-P6** Erinnerung zeigt „an“, obwohl keine Mitteilung kommt, und wiederholt sich täglich. Änderung in ProfileScreen.swift: beim Öffnen die Mitteilungs-Erlaubnis abfragen; ist sie verboten, Schalter aus und Hinweis „reminder.denied“ zeigen. In RecheckReminder.swift schon gemeldete Produkte merken und nur einmal melden. Abnahme: Im Simulator Mitteilungen in den Einstellungen ausschalten → Schalter steht auf aus. Ein Test zeigt, dass ein schon gemeldetes Produkt nicht erneut geplant wird. Braucht Inhaber: nein.
7. **Spurenfrei-P7** Die Rückfrage bei „Alle Daten löschen“ ist ungenau. Änderung: Wunsch an den Kern, den Text je App einstellbar zu machen (CoreSettingsView.swift:78); für Spurenfrei: „Allergieprofil, Personen, Prüfungen, Fotos und KI-Zustimmung werden gelöscht.“ Abnahme: Im Simulator nennt die Rückfrage das Allergieprofil und die Personen. Braucht Inhaber: nein (Kern-Strang).
8. **Spurenfrei-P8** Es fehlen 6 Sprachen. Änderung: fr, es, it, pt, nl und pl .lproj anlegen (Localizable + InfoPlist), check_strings.py erweitern. Abnahme: Die CI-Übersetzungsprüfung ist grün; im Simulator mit iPhone-Sprache Italienisch ist die App italienisch. Braucht Inhaber: nein (der Name: ja).

## Zählung
geht 12 · halb 13 · Schein 3 · fehlt 5 (zusammen 33)
