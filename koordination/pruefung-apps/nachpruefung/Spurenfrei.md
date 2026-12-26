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
