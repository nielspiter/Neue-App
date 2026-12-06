# Habgut: Store-Text-Entwurf aus dem echten Funktionsumfang (DA-0019)

- Datum: 6.12.2026
- Stand des Codes: Sammelzweig `claude/zugang2-habgut-nah`, Commit `61245581` (enthält HG-0003 bis HG-0007)
- Methode: Jede Aussage gegen den Quelltext in `Apps/Habgut/Sources`, `Resources`, `proxy/src/recipes/inventory.ts` und den Kern geprüft (nicht nur gegen `APP.md`). Nichts gebaut, nichts gestartet; Swift läuft hier nicht, also nur Lesen und Suchen.
- Nur ein Entwurf. Nichts in App Store Connect eingetragen, kein Code geändert.
- Grenze: Preise, Gratiszeit je Abo und Preisstufen stehen nur in App Store Connect; der Code belegt nur die Konfiguration (`Recipe.swift`). Ob die Funktionen am echten iPhone laufen, belegt erst ein Gerätetest; belegt ist hier nur, dass sie im Code vorhanden und erreichbar sind.

## Wichtigste Befunde vorweg

1. **Zwei Fassungen der Oberfläche.** `NewSurface.released = false` (`Sources/NewSurface.swift`): Die nahe Fassung (HG-1 bis HG-6) ist ab Werk aus. Der Entwurf nennt deshalb nur, was in **beiden** Fassungen vorhanden ist. Nur mit Schalter: Suche innerhalb eines Raums, Erfassungsdatum je Eintrag, Filter „Unsicher geschätzt“, Warnfarbe in `ItemEditView`. Sie stehen **nicht** im Text (siehe „Bewusst weggelassen“). Wird die nahe Fassung freigegeben, können sie ergänzt werden. Die Serienaufnahme gibt es in beiden Fassungen, nur an anderer Stelle (sichtbar bzw. unter „Andere Wege“).
2. **Beschreibung nahe an der Grenze.** DE hat 3967 von 4000 Zeichen; ein weiterer Satz passt nicht mehr, ohne an anderer Stelle zu kürzen.
3. **Hinweis in `APP.md` veraltet.** Dort steht, der Zustimmungs-Bildschirm vor dem ersten Foto (A21) sei „noch nicht im Sammelzweig“. Im Code ist er da: `ScanFlow.swift:336-351` zeigt `AIConsentView`, und `AnalysisClient.swift:129` wirft `consentMissing`, solange keine Zustimmung vorliegt. Der Satz „nachdem du zugestimmt hast“ ist deshalb belegt. `APP.md` selbst bleibt unverändert (nicht Teil dieses Pakets).
4. **Bezahlseite und Texte stimmen überein.** Gratis-Raumfotos `freeScans: 5`, `trialDays: 7`, nur Jahres- und Monatsabo, kein Wochenabo (`Recipe.swift`). Gezählt wird nur eine gelungene, neue Auswertung mit erkanntem Hausrat (`RootView.swift:48` `countsAsScan: { $0.isUsable }`, `ScanFlow.swift:639`); neu Auswerten und Fotos ohne Hausrat zählen nicht (`result.none.free`).
5. **Nicht belegt, deshalb nicht im Text:** „nicht zum Training verwendet“ und „von uns nicht gespeichert“ stehen in den App-Texten (`q.welcome.b3`, `privacy.photo`). Der Vermittler speichert nach dem Code nichts (kein KV/R2/D1/`put` in `proxy/src`), aber was der KI-Dienst mit dem Foto macht, kann der Code nicht belegen. Der Entwurf sagt nur, was der Code zeigt: Die Fotos gehen zur Auswertung an einen KI-Dienst, nach Zustimmung.
6. **Datenschutz-Datei `PrivacyInfo.xcprivacy`** meldet „Fotos oder Videos“, nicht verknüpft, kein Tracking, Zweck App-Funktion. Das passt zum Text. Offen für Niels (aus `APP.md`): Name und Anschrift in `docs/habgut/privacy.html` und die Support-Adresse; die Store-Seite verlinkt beide (`LegalLinks` in `Recipe.swift`).

## Texte Deutsch

**Name** (nicht Teil dieses Entwurfs): Habgut

**Untertitel** (25 von 30 Zeichen)

> Hausrat per Foto erfassen

**Werbetext** (140 von 170 Zeichen)

> Räume fotografieren, Vorschläge abhaken, Belege ablegen. PDF, Tabelle und Sicherung bleiben gratis. 5 Raumfotos gratis, danach Abo für mehr.

**Stichwörter** (98 von 100 Zeichen, mit Komma, ohne Leerzeichen)

```
Hausrat,Inventar,Inventarliste,Schadensliste,Belege,Haushalt,Wertsachen,Garantie,Seriennummer,Raum
```

**Beschreibung** (3967 von 4000 Zeichen)

```
Habgut hilft dir, deinen Hausrat Raum für Raum festzuhalten: Du fotografierst einen Raum, Habgut schlägt eine Liste der erkannten Gegenstände vor, und du hakst ab, was stimmt. Die Liste hast du danach als PDF, Tabelle und Sicherungsdatei.

SO GEHT'S
• Räume anlegen und die Versicherungssumme eintragen, wenn du sie kennst (sonst 0 lassen und später ergänzen).
• Einen Raum fotografieren, wahlweise mit einem zweiten Foto der anderen Raumseite oder eines Typenschilds.
• Vorschläge prüfen: pro Auswertung bis zu 25 Gegenstände, jeweils mit einer Spanne für den heutigen Neuwert, einer Angabe, wie sicher die Erkennung ist, und einem kurzen „Warum?“. Gleiche Dinge sind zusammengefasst, etwa vier Stühle. Haken weg, was nicht stimmt.
• Einträge ergänzen: Marke und Modell, Seriennummer, Anzahl, Zustand, Kaufdatum, Kaufpreis, Notiz, Fotos, Beleg. Das Ende der Garantie kannst du eintragen und dich erinnern lassen.

EHRLICH GEKENNZEICHNET
• Jeder Wert zeigt, woher er kommt: eigene Angabe, KI-Schätzung oder nur Kaufpreis.
• Schätzungen aus einem Foto sind kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum. Das steht auch in jedem PDF.
• Solange geschätzte Werte in der Summe stecken, zeigt Habgut eine Spanne statt einer genauen Zahl.
• Eine Marke steht nur da, wenn die KI sie erkennen konnte. Bei Schmuck, Uhren, Kunst und Sammlungen weist die App auf Beleg oder Gutachten hin.
• Die Liste ist nie vollständig: Was in Schränken liegt, trägst du von Hand nach.

BELEGE
• Belegfoto zu jedem Eintrag ablegen. Datum, Betrag und Händler liest die App dabei auf deinem iPhone und schlägt sie vor; du bestätigst oder lehnst ab.

LISTE UND VERSICHERUNGSSUMME
• Deine Liste steht neben der Versicherungssumme aus deinem Vertrag, mit Anteil in Prozent und den Wertsachen gesondert.
• Habgut sagt nicht, ob deine Summe reicht. Das hängt von deinem Vertrag ab und davon, was in der Liste noch fehlt.

SCHADENSFALL
• Tag des Schadens wählen, betroffene Stücke antippen: Habgut erstellt eine Schadensliste als PDF, eine Liste für die Polizei mit denselben Stücken und die Belege im Anhang. Welche Fristen gelten, steht in deinem Vertrag.

EXPORT UND SICHERUNG
• Inventarliste als PDF, nach Raum, Warengruppe oder Wert geordnet.
• Tabelle (CSV) für Excel und Numbers; Fotos und Belege als ZIP-Datei.
• Sicherungsdatei mit allen Einträgen, Fotos und Belegen. Auf einem anderen iPhone mit Habgut liest du sie ein, ohne dass Einträge doppelt entstehen.
• Eine automatische Sicherung liegt zusätzlich auf dem iPhone. Sie schützt nicht, wenn das iPhone verloren geht: Leg die Sicherungsdatei außerhalb der Wohnung ab, z. B. in iCloud Drive.

WEITERES
• Suche und Filter: ohne Beleg, Wertsachen, ohne Wert, mit laufender Garantie.
• Von Hand eintragen oder nur Fotos ablegen und später ordnen, ohne Mengengrenze.
• Serienaufnahme: ein Foto je Gegenstand, ohne KI-Auswertung.
• Sperre mit Face ID oder Code, auf Wunsch jährliche Erinnerung.

DEINE DATEN
• Liste, Fotos, Belege, Preise und Versicherungssumme werden nur auf deinem iPhone gespeichert. Es gibt kein Konto.
• Nur für die Auswertung gehen die Raumfotos (bis zu drei) an einen KI-Dienst, nachdem du zugestimmt hast, dazu die Raumart, deine freiwillige Beschreibung und die Namen der Einträge, die der Raum schon hat. Belegfotos, Kaufpreise, Seriennummern, Notizen und die Versicherungssumme werden nie übertragen.
• Bitte ohne Personen und ohne Briefe oder Unterlagen im Bild fotografieren.

GRATIS UND ABO
• Gratis: 5 Raumfotos mit Auswertung. Immer gratis und ohne Mengengrenze: von Hand eintragen, ändern, Abgleich mit der Versicherungssumme, Schadensliste, PDF, Tabelle und Sicherung.
• Ein Abo braucht nur, wer mehr Raumfotos auswerten lassen will: Jahresabo mit 7 Tagen gratis oder Monatsabo. Preis und Tag der ersten Abbuchung siehst du vor dem Kauf auf der Bezahlseite. Kündigen geht jederzeit direkt bei Apple.

Habgut ersetzt keinen Gutachter und keine Rechtsberatung. Es ordnet deine Angaben und Belege.
```

## Texte English

**Name** (not part of this draft): Habgut

**Subtitle** (26 of 30 characters)

> Home inventory from photos

**Promotional text** (142 of 170 characters)

> Photograph rooms, tick the suggestions, add receipts. PDF, spreadsheet and backup stay free. 5 room photos free, then a subscription for more.

**Keywords** (92 of 100 characters, comma-separated, no spaces)

```
home inventory,household,inventory list,claim list,receipts,valuables,warranty,serial number
```

**Description** (3802 of 4000 characters)

```
Habgut helps you record your household contents room by room: you photograph a room, Habgut suggests a list of the items it recognises, and you tick what is right. Afterwards you have the list as a PDF, a spreadsheet and a backup file.

HOW IT WORKS
• Set up your rooms and enter your sum insured if you know it (otherwise leave 0 and add it later).
• Photograph a room, optionally with a second photo of the other side of the room or of a type plate.
• Check the suggestions: up to 25 items per analysis, each with a range for today's replacement value, a note on how sure the recognition is, and a short "Why?". Identical things are grouped, such as four chairs. Untick what is wrong.
• Complete the entries: brand and model, serial number, quantity, condition, purchase date, purchase price, note, photos, receipt. You can enter the end of a warranty and be reminded of it.

HONESTLY LABELLED
• Every value shows where it comes from: your own entry, AI estimate or purchase price only.
• Estimates from a photo are not proof. Photos, invoices and purchase dates count as evidence. This is also printed in every PDF.
• While estimated values are part of a total, Habgut shows a range instead of an exact figure.
• A brand is only shown if the AI could recognise it. For jewellery, watches, art and collections the app points to a receipt or an expert opinion.
• The list is never complete: add what is inside cupboards by hand.

RECEIPTS
• Add a receipt photo to any entry. The app reads date, amount and shop on your iPhone and suggests them; you confirm or decline.

LIST AND SUM INSURED
• Your list sits next to the sum insured from your policy, with the share in percent and valuables shown separately.
• Habgut does not say whether your sum is enough. That depends on your policy and on what is still missing from the list.

CLAIMS
• Choose the date of the loss and tap the affected items: Habgut creates a claim list as a PDF, a list for the police with the same items, and the receipts in an appendix. Which deadlines apply is stated in your policy.

EXPORT AND BACKUP
• Inventory list as a PDF, ordered by room, category or value.
• Spreadsheet (CSV) for Excel and Numbers; photos and receipts as a ZIP file.
• Backup file with all entries, photos and receipts. On another iPhone with Habgut you restore it without duplicate entries.
• An automatic backup also stays on the iPhone. It does not protect you if the iPhone is lost: keep the backup file outside your home, e.g. in iCloud Drive.

MORE
• Search and filters: without receipt, valuables, without value, warranty still running.
• Add by hand or just file photos and sort them later, with no item limit.
• Series capture: one photo per item, without AI analysis.
• Lock with Face ID or passcode. Optional yearly reminder.

YOUR DATA
• List, photos, receipts, prices and sum insured are stored only on your iPhone. There is no account.
• Only for the analysis, the room photos (up to three) go to an AI service after you have agreed, together with the room type, your optional description and the names of the entries the room already has. Receipt photos, purchase prices, serial numbers, notes and the sum insured are never sent.
• Please photograph without people and without letters or documents in the picture.

FREE AND SUBSCRIPTION
• Free: 5 room photos with analysis. Always free, with no limit: adding by hand, editing, comparison with the sum insured, claim list, PDF, spreadsheet and backup.
• You only need a subscription to have more room photos analysed: yearly with 7 days free, or monthly. You see the price and the date of the first charge on the payment screen before you buy. You can cancel at any time directly with Apple.

Habgut does not replace an appraiser or legal advice. It organises your entries and receipts.
```

## Längen der Felder (nachgezählt mit Python, `len` auf den Text ohne äußere Leerzeilen)

| Feld | Grenze | DE | EN | Urteil |
| --- | --- | --- | --- | --- |
| Untertitel | 30 | 25 | 26 | passt |
| Werbetext | 170 | 140 | 142 | passt |
| Stichwörter | 100 | 98 | 92 | passt |
| Beschreibung | 4000 | 3967 | 3802 | passt |

Hinweis: Zeilenumbrüche und das Zeichen „•“ zählen je als ein Zeichen. Nach jeder Änderung neu zählen.

## Tabelle Aussage → Datei/Funktion

Fundstellen unter `Apps/Habgut/`, sofern nicht „Kern“ (`Packages/PhotoCore/Sources/PhotoCore/`) oder „Proxy“ (`proxy/src/recipes/inventory.ts`) dasteht. Spalte „Fassung“: beide = alte und nahe Fassung; Urteil: belegt / teilweise (mit Einschränkung im Text).

### Felder (Untertitel, Werbetext, Stichwörter)

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 1 | „Hausrat per Foto erfassen“ | belegt | beide | Raumfoto → Vorschlagsliste: `Recipe.swift` `scanConfig`, `Sources/Views/RoomResultView.swift`; „Hausrat“ so im Zweck der App (`APP.md`) und im Prompt (`Proxy` „household contents“) |
| 2 | „Vorschläge abhaken“ | belegt | beide | `RoomResultView.swift` (`result.tap`, `result.selected`: Haken weg, was nicht stimmt); `Recipe.swift` `discovery: .checklist` |
| 3 | „Belege ablegen“ | belegt | beide | `ItemEditView.swift` (`edit.receipt.add`), Beleg liegt am Eintrag (`Models.swift` `hasReceipt`) |
| 4 | „PDF, Tabelle und Sicherung bleiben gratis“ | belegt | beide | Kein Zugriffs-Check vor Export: `CheckView.swift` Export-Abschnitt (`export.pdf`, `export.csv`, `export.backup`); `Recipe.swift` `paywall` (`paywall.b.export`, `freeValue: "✓"`); `export.footer` „Immer gratis, auch ohne oder nach einem Abo“ |
| 5 | „5 Raumfotos gratis“ | belegt | beide | `Recipe.swift` `freeScans: 5`; `plan.free.body` |
| 6 | „danach Abo für mehr“ | belegt | beide | `Recipe.swift` `subscriptions` (Jahr, Monat); Kern `ScanFlow.swift:323` (`!core.gate.canScan` → Bezahlseite) |
| 7 | Stichwörter: Hausrat, Inventar, Inventarliste, Haushalt, Raum | belegt | beide | Titel `pdf.inventory.title` „Inventarliste Hausrat“; Räume `RoomKind` |
| 8 | Stichwörter: Schadensliste, Belege, Wertsachen, Garantie, Seriennummer | belegt | beide | `claim.create`; `edit.receipt.add`; `result.valuable`; `edit.warranty`; `edit.serial` |

### Beschreibung, So geht’s

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 9 | „Raum fotografieren, Habgut schlägt eine Liste vor, du hakst ab“ | belegt | beide | `RoomResultView.swift`; `result.save` „Einträge übernehmen“ |
| 10 | „Räume anlegen, Versicherungssumme eintragen, sonst 0 lassen“ | belegt | beide | `Recipe.swift` `questions` (`rooms`, `insured`, „0 heißt weiß ich nicht“); `Household.adopt`; `q.insured.sub` |
| 11 | „zweites Foto der anderen Raumseite oder eines Typenschilds“ | belegt | beide | `Recipe.swift` `extraShots` (`scan.extra.other`, `scan.extra.label`) |
| 12 | „bis zu 25 Gegenstände pro Auswertung“ | belegt | beide | Proxy „at most 25“ (Zeile 52) |
| 13 | „Spanne für den heutigen Neuwert“ | belegt | beide | Proxy `new_value_low`/`new_value_high`, „today in a normal German shop“; Anzeige `approx.range` „etwa … bis …“ |
| 14 | „Angabe, wie sicher die Erkennung ist“ | belegt | beide | `conf.low`/`conf.medium`/`conf.high` (`Models.swift` `aiConfidence`); Proxy Sicherheitsstufe je Gegenstand |
| 15 | „kurzes ‚Warum?‘“ | belegt | beide | `result.why`; Proxy `reason` „one short sentence why this range“ |
| 16 | „Gleiche Dinge zusammengefasst, etwa vier Stühle“ | belegt | beide | Proxy „Group identical small things … quantity (e.g. ‚Dining chairs‘, quantity 4)“; `scan.step.2` |
| 17 | „Haken weg, was nicht stimmt“ | belegt | beide | `result.tap` |
| 18 | „Marke und Modell, Seriennummer, Anzahl, Zustand, Kaufdatum, Kaufpreis, Notiz, Fotos, Beleg“ | belegt | beide | `ItemEditView.swift`: `edit.brand`, `edit.serial`, `edit.qty`, `edit.condition`, `edit.date`, `edit.price`, `edit.note`, `edit.photos.more`, `edit.receipt.add` |
| 19 | „Ende der Garantie eintragen und erinnern lassen“ | belegt | beide | `ItemEditView.swift` `edit.warranty`; `Search.swift` `WarrantyReminder` (Mitteilung nur nach Erlaubnis: `Reminders.isAuthorized()`; Text `edit.warranty.reminder` „wenn du Mitteilungen erlaubst“) |

### Ehrlich gekennzeichnet

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 20 | „Jeder Wert zeigt, woher er kommt: eigene Angabe, KI-Schätzung oder nur Kaufpreis“ | belegt | beide | `source.own`, `source.estimated`, `source.purchase`; `SourceTag` in `Views/Pieces.swift`; `Models.swift` `valueSource` (Fall „ohne Wert“ `source.none` kommt dazu, deshalb „jeder Wert“) |
| 21 | „Schätzungen aus einem Foto sind kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum. Steht in jedem PDF“ | belegt | beide | `pdf.honest` (in `Export.swift` `pdfData`); `result.honest`, `home.honest` |
| 22 | „Solange geschätzte Werte in der Summe stecken, eine Spanne statt einer genauen Zahl“ | belegt | beide | `Models.swift` `Totals` (`totals.estimated`), Anzeige `approx.range`/`approx.one` „etwa“; `APP.md` Abschnitt Ehrlichkeit |
| 23 | „Marke nur, wenn die KI sie erkennen konnte“ | belegt | beide | Proxy `brand_model`: „ONLY what you can actually read or recognise … Never guess a brand“; `result.nobrand` |
| 24 | „Bei Schmuck, Uhren, Kunst und Sammlungen Hinweis auf Beleg oder Gutachten“ | belegt | beide | `result.valuable.hint`; Proxy `valuable` (jewellery, watches … collections) und „expert opinion or receipt is needed“; `check.valuables.footer` |
| 25 | „Die Liste ist nie vollständig: Was in Schränken liegt, trägst du von Hand nach“ | belegt | beide | `result.honest` (wörtlich sinngleich); Proxy `missed_hint` |

### Belege

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 26 | „Datum, Betrag und Händler liest die App auf deinem iPhone“ | belegt | beide | `ReceiptReader.swift` (Vision `VNRecognizeTextRequest`, `read` / `parse`, `merchant`); kein Netzwerkaufruf in der Datei |
| 27 | „schlägt vor; du bestätigst oder lehnst ab“ | belegt | beide | `edit.receipt.read.apply` „Übernehmen“, `edit.receipt.read.ignore` „Nicht übernehmen“; `edit.receipt.read.check` „bitte prüfen“ |

### Liste und Versicherungssumme, Schadensfall

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 28 | „Liste neben der Versicherungssumme, Anteil in Prozent, Wertsachen gesondert“ | belegt | beide | `CheckView.swift` (`check.compare`, `check.coverage`, `valuablesSection`, `check.valuables.share`) |
| 29 | „Habgut sagt nicht, ob deine Summe reicht“ | belegt | beide | `check.noverdict` (wörtlich); kein „reicht/unterversichert“-Urteil im Code |
| 30 | „Tag des Schadens wählen, betroffene Stücke antippen“ | belegt | beide | `ClaimView.swift` (`claim.date`, `claim.open.footer`, `claim.summary`) |
| 31 | „Schadensliste als PDF, Liste für die Polizei mit denselben Stücken, Belege im Anhang“ | belegt | beide | `claim.create`; `pdf.police.title`, `pdf.police.sub` „gleiche Stücke und gleiche Anzahl“; `pdf.receipts.title` „Anhang: Belege“ |
| 32 | „Welche Fristen gelten, steht in deinem Vertrag“ | belegt | beide | `claim.deadline` (keine pauschale Frist im Code) |

### Export und Sicherung

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 33 | „PDF nach Raum, Warengruppe oder Wert geordnet“ | belegt | beide | `Export.swift` `Options.Grouping` (`room`, `category`, `value`); `report.group.*` |
| 34 | „Tabelle (CSV) für Excel und Numbers“ | belegt | beide | `Export.swift` `csv`, `writeCSV`; `export.csv` |
| 35 | „Fotos und Belege als ZIP-Datei“ | belegt | beide | `Export.swift` `photoArchive`, `ZipArchive`; `export.zip` |
| 36 | „Sicherungsdatei mit allen Einträgen, Fotos und Belegen“ | belegt | beide | `Backup.swift` `BackupFile.make`, `ItemRecord`; `export.footer` |
| 37 | „Auf einem anderen iPhone mit Habgut einlesen, ohne doppelte Einträge“ | belegt | beide | `Backup.swift` `restore(into:existing:)` gleicht über `id` ab (`knownRooms`, `knownItems`: vorhandene werden aktualisiert statt neu angelegt); Format versioniert (`version`, `Failure.newerVersion`); Tests in `Tests/HabgutTests.swift` |
| 38 | „Automatische Sicherung auf dem iPhone, schützt nicht bei Verlust des iPhones; Datei außerhalb ablegen“ | belegt | beide | `Views/SeriesCaptureView.swift` `AutoBackup` (schreibt beim Wechsel in den Hintergrund: `HabgutApp.swift:62`); `export.auto`, `next.backup.d`. Hinweis: Die Datei liegt in der App (Dateien-App), nicht in iCloud |

### Weiteres

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 39 | „Suche und Filter: ohne Beleg, Wertsachen, ohne Wert, mit laufender Garantie“ | belegt | beide | `Search.swift` `ItemFilter` (`noReceipt`, `valuables`, `noValue`, `warranty`), `ItemSearch.results`; `RoomsView.swift:20,38` |
| 40 | „Von Hand eintragen oder nur Fotos ablegen, ohne Mengengrenze“ | belegt | beide | `RoomsView.swift` (`roomdetail.manual`, `roomdetail.quick`, `PhotosPicker`); keine Zählung im Handweg; `roomdetail.manual.free` |
| 41 | „Serienaufnahme: ein Foto je Gegenstand, ohne KI-Auswertung“ | belegt | beide | `SeriesCaptureView.swift`: Kamera, `onPhoto`, kein Aufruf von `analysis`/`URLSession` in der Datei; `series.hint` „Name, Wert und Beleg trägst du später ein“ |
| 42 | „Sperre mit Face ID oder Code“ | belegt | beide | `Lock.swift` `AppLock` (`LocalAuthentication`); `HabgutApp.swift` (`lockIfEnabled` beim Hintergrund); `profile.lock`. Einschränkung (`APP.md`): deckt nur den Hauptbereich, nicht Kamera und Bezahlseite, darum steht im Text nur „Sperre“, nicht „alles gesperrt“ |
| 43 | „auf Wunsch jährliche Erinnerung“ | belegt | beide | `ProfileScreen.swift` `Yearly` (Schalter, `scheduleOnce` nach 365 Tagen, Erlaubnis angefragt); ab Werk aus (`@AppStorage(Yearly.key) = false`) |

### Deine Daten

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 44 | „Liste, Fotos, Belege, Preise, Versicherungssumme nur auf dem iPhone gespeichert“ | belegt | beide | SwiftData (`Models.swift`), `UserDefaults` (`Household`), Sicherungen im App-Ordner. Einzige Netzverbindung der App ist `AnalysisClient` im Kern (einziger `URLSession`-Treffer in `Packages/PhotoCore/Sources`); in `Apps/Habgut/Sources` kein Netzwerkcode. StoreKit (Kauf) läuft über Apple |
| 45 | „Es gibt kein Konto“ | belegt | beide | Kein Login im Code (Suche nach login, sign in, Konto: kein Treffer in `Apps/Habgut/Sources`); `LegalLinks`, Fragebogen ohne Anmeldung |
| 46 | „Nur für die Auswertung gehen die Raumfotos (bis zu drei) an einen KI-Dienst“ | belegt | beide | `Recipe.swift` `scanConfig`; Proxy „one to three photos“; Kern `AnalysisClient.swift` (`prefix(4)` als Obergrenze, die App bietet 1 + 2 Zusatzfotos); `privacy.photo` |
| 47 | „nachdem du zugestimmt hast“ | belegt | beide | Kern `ScanFlow.swift:336-351` (`AIConsentView`), `AnalysisClient.swift:129` (`consentMissing`), `AIConsent.swift` |
| 48 | „dazu die Raumart, deine freiwillige Beschreibung und die Namen der Einträge, die der Raum schon hat“ | belegt | beide | `Recipe.swift` `scanConfig.context` (`room` = `kind.aiName`, `known_items` höchstens 20 Namen und 280 Zeichen); `description` über `descriptionPrompt` (optional). Der Kern sendet außerdem Land, Sprache und eine zufällige Gerätekennung (`APP.md` Datenblatt); der Text sagt „dazu“ ohne „nur“ und steht damit nicht im Widerspruch |
| 49 | „Belegfotos, Kaufpreise, Seriennummern, Notizen, Versicherungssumme werden nie übertragen“ | belegt | beide | `context` enthält nur `room`, `known_items`, `description` (`Recipe.swift`); `context(answers:)` liefert `[:]`; `ReceiptReader` lokal; `edit.receipt.local` |
| 50 | „Bitte ohne Personen und ohne Briefe oder Unterlagen im Bild“ | belegt | beide | `scan.tip.3`; Proxy „Never list people … papers, letters, documents“ |

### Gratis und Abo

| Nr. | Aussage | Urteil | Fassung | Fundstelle |
| --- | --- | --- | --- | --- |
| 51 | „Gratis: 5 Raumfotos mit Auswertung“ | belegt | beide | `freeScans: 5`; gezählt wird nur eine neue Auswertung mit erkanntem Hausrat (`RootView.swift:48`, `ScanFlow.swift:639`). Der Text sagt „Raumfotos mit Auswertung“, nicht „Fotos“ allgemein |
| 52 | „Immer gratis, ohne Mengengrenze: von Hand eintragen, ändern, Abgleich, Schadensliste, PDF, Tabelle, Sicherung“ | belegt | beide | `paywall.b.manual`, `.export`, `.check` mit `freeValue: "✓"`; `plan.free.body`; kein Zugriffs-Check in `CheckView`/`ClaimView`/`Export` |
| 53 | „Ein Abo braucht nur, wer mehr Raumfotos auswerten lassen will“ | belegt | beide | `paywall.sub`; Kern `ScanFlow.swift:323` sperrt nur Aufnahme/Auswertung |
| 54 | „Jahresabo mit 7 Tagen gratis oder Monatsabo“ | belegt | beide | `Recipe.swift` `yearlyID`, `monthlyID`, `trialDays: 7`, `weeklyID: nil`. Gratistage am Jahresabo: Einrichtung in App Store Connect nötig (`APP.md`: Jahr „7 Tage gratis“); dort vor dem Einreichen gegenprüfen |
| 55 | „Preis und Tag der ersten Abbuchung siehst du vor dem Kauf auf der Bezahlseite“ | belegt | beide | `APP.md` Bedarfsblatt; Kern `PaywallView` (Zeitleiste `paywall: .timeline`, Preise aus dem Store) |
| 56 | „Kündigen geht jederzeit direkt bei Apple“ | belegt | beide | Kern `paywall.calm.cancel`, `settings.cancel`, `settings.cancel.help` (`Resources/de.lproj/Localizable.strings` im Kern) |
| 57 | „Habgut ersetzt keinen Gutachter und keine Rechtsberatung“ | belegt | beide | Haltung des Codes: `check.noverdict`, `result.valuable.hint`, `claim.deadline`; Aussage ist eine Abgrenzung, kein Versprechen |

## Bewusst weggelassen

| Aussage | Grund |
| --- | --- |
| Preise (35,99 €, 4,99 €) und „etwa 10 % unter der Konkurrenz“ | Preise stehen nur in App Store Connect, die Bezahlseite zeigt sie aus dem Store. Der Konkurrenzvergleich ist ein Stand vom 28.11. und in der App nicht belegt. Beides gehört nicht in den Store-Text |
| „Anerkannt von Versicherern“, „rechtsgültig“, „Nachweis für die Versicherung“, „reicht für den Schadensfall“, „Versicherungswert“, „Gutachten“ | Versicherungs- und Rechtsaussagen sind verboten. Der Code vermeidet sie ebenfalls: Er sagt „Schätzung“ und „kein Nachweis“ (`pdf.honest`). Im Text steht nur, dass Habgut eine Liste und Belege ordnet |
| „Im Ernstfall in Minuten die Liste“ (aus `APP.md`) | Zeitversprechen ohne Messung. „Die meisten sind in zwei Minuten erfasst“ (`plan.sub`) ist eine Annahme, kein Beleg, deshalb auch nicht übernommen |
| „vorher wissen, ob die Versicherungssumme reicht“ (aus `APP.md` Zweck) | Der Code sagt ausdrücklich das Gegenteil (`check.noverdict`). Im Text steht nur der Vergleich |
| „von uns nicht gespeichert“, „nicht zum Training verwendet“ | Aus dem Code belegbar ist nur, dass der Vermittler nichts speichert. Das Verhalten des KI-Dienstes belegt der Code nicht. Im Text steht „Raumfotos gehen nach deiner Zustimmung an einen KI-Dienst“ |
| Name des KI-Dienstes (OpenAI) | Der Anbieter ist am Vermittler umschaltbar (`PROVIDER`: openai oder anthropic); die Zustimmungsseite nennt den Dienst aus `AppConfig.aiService` (`.fromInfoPlist()`). Der Text sagt „ein KI-Dienst“. Niels kann den Namen eintragen, wenn er fest steht |
| „Alles auf deinem iPhone gesperrt“ | Die Sperre deckt nur den Hauptbereich (`APP.md` Wünsche an den Kern), nicht Kamera und Bezahlseite |
| „Ein Foto je Gegenstand wird automatisch ausgeschnitten“ | Gibt es nicht: Jeder Eintrag bekommt heute das ganze Raumfoto (`APP.md`, Wünsche an den Kern) |
| „Neu schätzen mit geänderter Marke“ | Gibt es nicht (Wunsch an den Kern, Runde 2) |
| Nur mit der nahen Fassung (Schalter aus): Suche in einem Raum, Erfassungsdatum je Eintrag, Filter „Unsicher geschätzt“ (HG-0004, HG-0005) | `NewSurface.released = false`: In der Store-Fassung nicht sichtbar. Wird die Fassung freigegeben, kann ein Satz ergänzt werden, etwa „Filter: unsicher geschätzt“ (EN: „Filter: uncertain estimates“). In DE ist dafür Platz nur, wenn ein anderer Satz gekürzt wird (3967 von 4000) |
| „Wertsachen ... mit niedrigerer Grenze der Versicherung“ (Proxy-Kommentar) | Der Code sagt nur „in vielen Verträgen eine eigene Grenze, steht in deinen Bedingungen“ (`check.valuables.share`). Im Text kein Satz dazu, um nichts über Verträge zu behaupten |
| „Mieter und Eigentümer in Deutschland, Österreich und der Schweiz“ (Zielgruppe in `APP.md`) | Der Code kennt nur Euro und deutsche Preisklassen (Proxy „normal German shop“). Ein Länderversprechen wird nicht gemacht |
| Abzeichen (8 Stück, `Recipe.swift` `badges`) | Vorhanden, aber kein Verkaufsgrund; nicht im Text, um Platz zu sparen |
| „Wertsachen: Schmuck, Uhren, Kunst, Antiquitäten, Sammlungen und Pelze“ im Wortlaut | `check.valuables.footer` nennt es, der Text fasst es zu „Schmuck, Uhren, Kunst und Sammlungen“ zusammen (Platz) |

## Offene Punkte für die Freigabe

1. Zahlen im Text vor dem Einreichen gegenprüfen: 5 Raumfotos, 7 Tage (Einrichtung des Jahresabos in App Store Connect), bis zu 25 Gegenstände pro Auswertung.
2. Nach jeder Änderung die Längen neu zählen (Beschreibung DE 3967 von 4000).
3. Nach der Freigabe der nahen Fassung (`NewSurface.released = true`) prüfen, ob die Weglassungen oben noch gelten.
4. Datenschutzseite und Support-Seite (Platzhalter für Name, Anschrift, E-Mail) ausfüllen, bevor die Links im Store stehen (`APP.md`, „Offen für Niels“).
5. Gerätetest: Dieser Entwurf prüft nur den Code. Ob PDF, Sicherung einlesen und Sperre am echten iPhone wie beschrieben arbeiten, belegt erst ein Test auf dem Gerät.
