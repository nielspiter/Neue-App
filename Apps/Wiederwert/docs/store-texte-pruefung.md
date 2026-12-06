# Wiederwert: Store-Texte gegen den Funktionsumfang geprüft (DA-0013)

- Datum: 6.12.2026
- Geprüft: `Apps/Wiederwert/STORE.md` (Stand 3.12.2026), Abschnitte Deutsch, English, Abo-Angaben, Hinweise für die Apple-Prüfung
- Stand des Codes: Sammelzweig `claude/zugang2-wiederwert-nah`, Commit `36d55bca`
- Vorbild: `Apps/GainPlate/docs/store-texte-pruefung.md` (DA-0010)
- Methode: Jede Aussage der deutschen Fassung (die englische sagt dasselbe, Abweichungen stehen extra) mit dem Code verglichen, durch Lesen und Suchen. Nichts gebaut, nichts gestartet; Swift läuft hier nicht, Wiederwert ist in der CI pausiert (nicht kompiliert).
- Nicht geändert: `STORE.md`, Code, Kern. Dies ist nur die Prüfung.
- Urteil: **belegt** = Funktion vorhanden und im Code erreichbar, Aussage stimmt. **teilweise** = stimmt nur mit Einschränkung oder ist enger/weiter als der Code. **nicht belegt** = im Code nicht gefunden oder falsch.
- Grenze der Prüfung: Was nur in App Store Connect steht (Preise, Gratiszeit je Abo, Preisstufen) oder nur am echten iPhone prüfbar ist (Gerätetest Übergabe W-12, Kauf), kann der Code nicht belegen. Es steht als „teilweise“ mit dem Hinweis dazu.

## Wichtigste Befunde vorweg

1. **Beschreibung DE ist zu lang.** `STORE.md` zählt nur Untertitel, Werbetext und Stichwörter nach. Die deutsche Beschreibung hat nachgezählt **4125 Zeichen** (Grenze 4000), die englische 3818 (passt). Vor dem Einfügen muss die deutsche um mindestens 125 Zeichen kürzer werden. Vorschlag, ohne eine Aussage zu verlieren: im Block „Was Wiederwert nicht tut“ den ersten Punkt („Es stellt nichts für dich ein …“, 113 Zeichen) streichen, weil derselbe Sachverhalt schon unter „Übergeben“ und „Gut zu wissen“ steht, und den Satz „Wiederwert ist unabhängig …“ (85 Zeichen) behalten; dazu die Zeile „Nutzungsbedingungen: …“ (89 Zeichen) in das Feld „Nutzungsbedingungen“ von App Store Connect verlegen, wenn Apple die eigene Adresse dort annimmt (sonst bleibt sie). Das spart etwa 200 Zeichen; nach dem Kürzen neu zählen.
2. **„nach den Gebühren der Plattform“ stimmt nur dem Wort nach.** Im Kern ist die Gebühr für Vinted, Kleinanzeigen und eBay mit `fee: .none` hinterlegt (`Packages/PhotoCore/.../Pricing/Marketplace.swift`). „Dir bleiben“ ist also Preis minus Porto, das der Verkäufer selbst trägt. Nr. 18.
3. **Knopfname „Verkaufte Artikel ansehen“ stimmt nur an einer Stelle.** Im Preis-Schritt des Ergebnisses heißt der Knopf „Verkäufe ansehen“ (`price.step.sold`, DE); „Verkaufte Artikel ansehen“ steht nur im Angebot prüfen (`result.soldProof`, `BargainView.swift:210`) und in der Zustimmungs-Seite. Auf Englisch heißen beide „See sold items“. Nr. 12 und 34.
4. **Der Satz „3 Teile gratis“ ist enger als er klingt.** Es zählt jede gelungene Auswertung, auch „Angebot prüfen“ (offener Punkt 3 in `STORE.md`). Nr. 6 und 37.
5. **Datenschutzseite hat noch einen Platzhalter.** `docs/wiederwert/privacy.html` nennt unter „Verantwortlich“ noch „[Vor- und Nachname, Anschrift, E-Mail-Adresse eintragen]“. Der Store-Text verlinkt genau diese Seite. Siehe Abschnitt „Fehlende Aussagen“.
6. **„Erst nach Beleg“-Tabelle in `STORE.md`:** Versand nach Paketgröße ist inzwischen gebaut (`Sources/Shipping.swift`, `ShippingSection`), also in der Tabelle der einzige Eintrag mit Code. Strichcode, „mehrere Teile auf einem Foto“ und „ohne Foto eintippen“ gibt es nicht (der Text zum Foto ist nur eine Zugabe, das Foto bleibt Pflicht). Sie dürfen weiter nicht in den Store-Text.
7. **Stand der Oberfläche:** `NewSurface.released = false` (`Sources/NewSurface.swift`). Die neuen Auswahlzeilen für Marke, Größe, Zustand (`FactPick`) sind ab Werk aus; in der Store-Fassung gilt die bisherige Abhak-Liste (`FactsCheckSection`). Keine Aussage im Store-Text hängt daran, daher unten kein eigenes Zeichen.

## Längen der Felder (nachgezählt)

| Feld | Grenze | Zählung in `STORE.md` | Nachgezählt | Urteil |
| --- | --- | --- | --- | --- |
| Name DE „Wiederwert: Inserat aus Foto“ | 30 | 28 | 28 | belegt |
| Name EN „Wiederwert: Photo to Listing“ | 30 | 28 | 28 | belegt |
| Untertitel DE „Second Hand leichter verkaufen“ | 30 | 30 | 30 | belegt (genau an der Grenze) |
| Untertitel EN „Sell second-hand, less typing“ | 30 | 29 | 29 | belegt |
| Werbetext DE | 170 | 149 | 149 | belegt |
| Werbetext EN | 170 | 139 | 139 | belegt |
| Stichwörter DE | 100 | 96 | 96 | belegt |
| Stichwörter EN | 100 | 92 | 92 | belegt |
| Beschreibung DE | 4000 | nicht gezählt | **4125** | **nicht belegt (zu lang)** |
| Beschreibung EN | 4000 | nicht gezählt | 3818 | belegt |
| Abo-Beschreibung DE / EN (je Abo) | 45 | 36 / 33 | 36 / 33 | belegt |
| Abo-Anzeigename Jahr DE / EN | 30 | „(25)“ | 25 / 27 | belegt (die Zählung in der Tabelle nennt nur die DE-Zahl; EN hat 27) |
| Abo-Anzeigename Monat DE / EN | 30 | „(26)“ | 26 / 28 | belegt (EN hat 28) |

Hinweis: Die Grenze für Abo-Beschreibung (45) und Anzeigename (30) ist der übliche Wert von Apple; die Aufgabe nennt nur Untertitel 30 und Stichwörter 100.

## Tabelle der Aussagen

Fundstellen sind unter `Apps/Wiederwert/` angegeben, sofern nicht „Kern“ (`Packages/PhotoCore/Sources/PhotoCore/`) dasteht. „Ersatz“ ist nur bei „teilweise“ und „nicht belegt“ ausgefüllt.

### Felder (Untertitel, Werbetext)

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 1 | Untertitel „Second Hand leichter verkaufen“ | teilweise | Die Funktion (Entwurf, Preis-Orientierung, Stapel) ist vorhanden; „leichter“ ist eine Wertung, im Code nicht messbar | DE: „Inseratsentwurf aus dem Foto“ (28). EN: „Sell second-hand, less typing“ kann bleiben, die App bereitet Text vor (`Selling.listing`). Hinweis: Der Name enthält schon „Inserat aus Foto“ |
| 2 | Werbetext „Foto machen, Angaben abhaken, Preis selbst festlegen.“ | belegt | `ListingCheckCard.swift` (Abhaken, Kopieren erst nach Haken: `allConfirmed`); `PriceChoice.swift`, `ItemResultView.swift` `openPrice` (eigener Preis) | |
| 3 | Werbetext „Wiederwert bereitet Text und Foto zum Einfügen vor.“ | belegt | `Selling.handoverPayload`; `Localizable.strings` `steps.copyTitle/copyText/savePhoto`, `result.handover` | Gerätetest W-12 steht aus, das Wort „zum Einfügen“ ist trotzdem das vorsichtige |
| 4 | Werbetext „Kein Konto“ | belegt | Im Code keine Anmeldung (Suche nach login, sign in, E-Mail: kein Treffer in `Sources/`); `core.consent.stays.lead` „Ohne Konto“ | |
| 5 | Werbetext „kein Wochenabo“ | belegt | `Sources/Recipe.swift` `AppRecipe.config.subscriptions`: nur `yearlyID` und `monthlyID` | |
| 6 | Werbetext „3 Teile gratis“ | teilweise | `Recipe.swift` `freeScans: 3`. Gezählt wird jede gelungene Auswertung inkl. „Angebot prüfen“ (`Selling.countsAsFreeItem`, `RootView.swift:59`); Neubewertung und Fehler zählen nicht | DE: „3 Auswertungen gratis“ (Länge Werbetext dann 154). EN: „3 analyses free“ |

### Beschreibung, Einleitung und „So geht’s“

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 7 | „geprüften Inseratsentwurf für deine gebrauchte Kleidung, Schuhe und Taschen“ | belegt | `Selling.listing`, `ListingCheckCard.swift`; Gruppen in `proxy/src/recipes/resale.ts` (`item_group`: tshirt_top … bag) | |
| 8 | „Andere gebrauchte Dinge wie Spielzeug, Bücher oder Haushaltsgeräte gehen auch.“ | teilweise | `proxy/src/recipes/resale.ts` `is_fashion_item`: „toys, small electronics, home decor, books“; `item_group: other` mit Preisankern; `SOLL.md` Zeile 64 („Haushalt, kleine Elektronik, Spielzeug, Bücher …“). „Haushaltsgeräte“ (große Geräte) sind nicht genannt, Möbel werden „auch bewertet“ | DE: „Auch Spielzeug, Bücher oder kleine Elektrogeräte gehen, die Orientierung ist dort gröber.“ EN: „Toys, books or small electronics work too; the price guide is rougher there.“ (Das „gröber“ stützt sich auf `item_group: other` ohne feine Tabelle, `result.source.model`: „noch keine feste Preistabelle“) |
| 9 | „Wiederwert erkennt Art, Marke, Größe und Zustand, soweit sie im Bild zu sehen sind“ | belegt | `Selling.factsToConfirm` (Art, Marke, Größe, Material, Zustand); `isBacked(...)` mit Fundstelle; Prompt `resale.ts` | |
| 10 | „…und zeigt dir, woran es sie erkannt hat.“ | belegt | `Selling.hint` (`evidence.from` „Hinweis: %@“, `evidence.none` „nicht erkennbar“) | Der Hinweis zeigt die Fundstelle im Bild als Text, nicht als Markierung im Foto. Der Satz ist so in Ordnung |
| 11 | „Ins Inserat kommt nur, was du bestätigt hast. Steht etwas nicht fest, bleibt es weg. Mängel bleiben drin.“ | teilweise | Kopieren erst nach Haken (`Selling.requiredFacts`, `ListingCheckCard.swift:195`). Unsichere Angaben nur nach Einzelhaken (`Selling.listing` `include`). Mängel immer (`listing.f.flaws`). Aber: Beschreibung und Hashtags der KI stehen nach der Belegregel (`safeDescription`, `safeHashtags`) im Text, ohne dass man jeden Satz einzeln abhakt | DE: „Du bestätigst die Angaben, bevor du Titel und Text kopierst. Was im Bild nicht belegt ist, bleibt weg. Mängel bleiben drin.“ EN: „You confirm the facts before you copy title and text. Anything not backed by the photo is left out. Flaws stay in.“ |
| 12 | „Preis festlegen. Du bekommst eine grobe Orientierung als Spanne und mit einem Tipp die verkauften Artikel bei eBay zum Vergleich.“ | teilweise | Spanne mit „etwa“: `Selling.orientationRangeText`, `result.orientation.range`. eBay-Suche nur verkaufte: `Marketplace.swift` `LH_Sold=1&LH_Complete=1`, Aufruf `ItemResultView.swift:1133`. Knopfname DE im Preis-Schritt: „Verkäufe ansehen“ (`price.step.sold`) | Nur der Knopfname weicht ab. In „Hinweise für Apple“ und im Datenschutz-Satz „Verkaufte Artikel ansehen“ ebenfalls. DE: Knopfname „Verkäufe ansehen“ im Text verwenden oder die App auf „Verkaufte Artikel ansehen“ angleichen (Bau nötig) |
| 13 | „Den Preis legst du selbst fest.“ | belegt | `PriceChoice.swift` (`PriceDecision`), Eingabe `result.ownPrice.placeholder`; „Orientierung nehmen“ und „Wie letzter Verkauf“ sind eigene Taps | Ein Tipp auf „Orientierung nehmen“ setzt die Mitte der Spanne (`Selling.orientationPrice`), bleibt aber eine bewusste Wahl (`PriceOrigin.chosen`) |
| 14 | „Einzelne Teile verkaufen sich oft deutlich darüber oder darunter, darum sagt die App das auch so.“ | belegt | `Localizable.strings` `result.orientation.honest`: „Nur grobe Orientierung. Vergleichsverkäufe können deutlich abweichen.“ | Sinngleich, nicht wörtlich |
| 15 | „Übergeben. … Titel und Text zum Kopieren, das Foto zum Sichern oder Teilen.“ | belegt | `steps.copyTitle`, `steps.copyText`, `steps.savePhoto`; Teilen-Menü `ShareSheet` (`ItemResultView.swift:436`, `StackView.swift:571`) | Wie die Übergabe bei jeder Plattform ankommt, belegt erst der Gerätetest (W-12, Tabelle in `APP.md` leer) |
| 16 | „Einstellen tust du selbst in der App deiner Plattform (Vinted, Kleinanzeigen oder eBay).“ | belegt | Nur Kopieren, Teilen und Link öffnen (`result.open.platform`, `plan.open`); keine Anmeldung, keine Schnittstelle zu den Plattformen im Code | |
| 17 | „Fehlt dort noch eine Angabe, zum Beispiel der Preis, sagt Wiederwert dir das und erfindet nichts dazu.“ | belegt | `Selling.platformGaps`, `PlatformGap` (Preis, Größe), `StackTask.completeAtPlatform` | Die Liste der Pflichtangaben je Plattform ist Annahme Stand 11/2026 (`ListingPlatform.requiredFields`), im Gerätetest zu prüfen |
| 18 | „Vorher siehst du, was dir nach den Gebühren der Plattform etwa bleibt.“ | teilweise | `PriceChoice.keepText` „Dir bleiben %@“; `Marketplace.proceeds`. Gebühr für alle drei Plattformen `.none` (Kern `Marketplace.swift`); `result.keep`: „private Verkäufer zahlen meist keine Gebühr“. Porto geht nur bei „Versand inklusive“ ab (`Shipping.proceeds`) | DE: „Vorher siehst du, was dir etwa bleibt: Bei privaten Verkäufen meist ohne Plattform-Gebühr, das Porto zieht die App nur ab, wenn du es übernimmst.“ EN: „Before that, you see roughly what you keep: private sales usually carry no platform fee, and shipping is only deducted if you cover it.“ |

### Für viele Teile, Angebot prüfen, Was Wiederwert nicht tut

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 19 | „Stapel: mehrere Teile nacheinander fotografieren und später in Ruhe einstellen.“ | belegt | `StackView.swift`; `autoAnalyzeAfterFirstShot` und `stack.keepScanning` („Weiter fotografieren“) | |
| 20 | „Ein Stapel für alle deine Plattformen.“ | belegt | `ListingPlatform` (Vinted, Kleinanzeigen, eBay) je Teil wählbar (`Selling.handoverPlatform(of:)`); `Selling.listing(... for platform ...)` | |
| 21 | „Der Stapel ist deine Arbeitsliste: Er zeigt, welche Teile dich noch brauchen.“ | belegt | `Localizable.strings` `stack.needs.many` „%d Teile brauchen dich“; `Selling.nextTask` | |
| 22 | „Als online gilt ein Teil erst, wenn du es sagst.“ | belegt | `online.yes` „Ja, ist online“, `stack.online`; `APP.md`: „Die App setzt das nie selbst“ | |
| 23 | „Fahrplan je Teil: eingestellt, verkauft, verschickt.“ | belegt | `SellPlanView.swift`; `plan.s2.action` „Ist eingestellt“, `plan.s3.action`, `plan.s4.action` „Ist verschickt“ | Der Fahrplan hat vier Schritte (zuerst „Preis festlegen“) |
| 24 | „Einnahmen mit Sparziel.“ | belegt | `OtherViews.swift` (Einnahmen), `earn.goal.left`, `Achievements.goal` (Vorgabe 100 €, im Profil änderbar) | |
| 25 | „Deine eigenen Verkäufe („geschätzt → erzielt“) werden zu deinem Richtwert für das nächste Teil.“ | belegt | `OtherViews.swift:70-90` (erzielter Preis, darunter alte Orientierung); `Selling.ownComparables`, `result.ownPrice.useLastSale` „Wie letzter Verkauf“; `AccuracyCard` | Die Pfeil-Schreibweise „geschätzt → erzielt“ steht so nicht in der App. Als Zitat in Anführungszeichen entfernen (DE: geschätzt und erzielt nebeneinander; EN: estimate next to what you got) |
| 26 | „Angebot prüfen: verlangten Preis eintragen, verkaufte Artikel ansehen, Vergleichspreis eintragen. Erst dann … Urteil … Gegenangebot.“ | belegt | `BargainView.swift:204-223`; `Selling.bargainVerdict` (ohne Vergleichspreis `nil`), `Selling.counterOffer` | Zählt als Auswertung (Gratis-Teil und Tagesgrenze), siehe Nr. 34 |
| 27 | „Es stellt nichts für dich ein und meldet sich nicht bei deiner Plattform an.“ | belegt | siehe Nr. 16 | |
| 28 | „Es nennt keinen sicheren Preis. Aus einem Foto geht das nicht; die Orientierung ist grob.“ | belegt | `result.orientation.honest`, `profile.independent` („keine Vorhersage“) | Die Orientierung kommt aus einer festen Tabelle nach Warengruppe, Preisklasse und Zustand, „aus eBay-Daten gebildet, Stand 29.11.2026“ (`result.source.table`). Keine Live-Daten. Das fehlt im Store-Text, siehe „Fehlende Aussagen“ |
| 29 | „Es prüft keine Echtheit. Bei oft gefälschten Marken zeigt die App eine Prüfliste.“ | belegt | `Selling.oftenFaked` (30 Marken), `result.fakes`, `fakes.check.note` | Die Prüfliste gibt es nur für die fest hinterlegten Marken, nicht für jede |

### Gut zu wissen (Datenschutz)

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 30 | „Kein Konto, keine E-Mail-Adresse.“ | belegt | siehe Nr. 4 | |
| 31 | „Dein Bestand wird nur auf dem iPhone gespeichert: Teile, Inserate, Preise und Einnahmen. Löschst du die App, ist er weg; als Tabelle kannst du ihn vorher teilen.“ | belegt | `WiederwertApp.swift:31` `.modelContainer(for: ClosetItem.self)` ohne iCloud (kein CloudKit im Code); `StackView.swift:146` `ShareLink(item: Selling.csv(items))`, `csv.export` „Als Tabelle teilen“ | Ein Löschen der App kann ein iPhone-Backup des Nutzers zurückspielen; der Text sagt das nicht, ist aber nicht falsch. Eine echte Sicherung gibt es nicht (offener Punkt 10) |
| 32 | „Vor der ersten Auswertung zeigt dir die App, was an wen geht: Fotos und bestimmte Angaben (Sprache, Land, deine Antworten zu Marktplätzen und Ziel, ein freiwillig eingetippter Text) über unseren Vermittler an OpenAI; von uns nicht gespeichert und nicht zum Training verwendet, der KI-Dienst kann Anfragen kurz vorhalten.“ | teilweise | Zustimmungs-Seite `core.consent.*` in `Localizable.strings` Zeilen 586-595. „Nicht zum Training“ steht in der App als „Nach den Bedingungen des Dienstes“ (`core.consent.details.text`, `core.settings.privacy.body`), im Store-Text klingt es wie eigene Zusicherung. Außerdem gehen mit: Korrekturen bei „neu bewerten“, die Rückfrage zum Ergebnis (höchstens 280 Zeichen), bei „Angebot prüfen“ der Vermerk Kaufangebot, und eine zufällige Gerätekennung (`APP.md` Datenblatt) | DE: „… über unseren Vermittler an OpenAI. Wir speichern davon nichts. Nach den Bedingungen von OpenAI werden die Anfragen nicht zum Training genutzt; OpenAI kann sie kurz vorhalten. Auch deine Korrekturen und Rückfragen zum Ergebnis gehen mit, dazu eine zufällige Gerätekennung als Schutz vor Missbrauch.“ EN: „… through our relay to OpenAI. We do not store any of it. Under OpenAI’s terms, requests are not used for training; OpenAI may keep them briefly. Your corrections and follow-up questions on a result go along too, plus a random device ID as protection against abuse.“ |
| 33 | „Stimmst du nicht zu, wird nichts gesendet; Stapel, Fahrplan und Einnahmen nutzt du trotzdem.“ | belegt | Kern `AI/AnalysisClient.swift:129` (`consentMissing`); `core.consent.fine`; Zustimmung zurücknehmen: Kern `Profile/CoreSettingsView.swift:176-183` | |
| 34 | „Getrennt davon die eBay-Suche: Nur wenn du ‚Verkaufte Artikel ansehen‘ antippst, geht ein Suchbegriff an eBay. Kein Foto.“ | teilweise | `consent.note.ebay`; `Selling.soldSearchQuery` (nur belegte Angaben, keine Preise). Die Seite öffnet in `SFSafariViewController` (`ItemResultView.swift:1481`), eBay sieht dabei wie bei jedem Seitenaufruf auch die Geräteadresse. Knopfname siehe Nr. 12 | DE: „… Nur wenn du ‚Verkäufe ansehen‘ oder ‚Verkaufte Artikel ansehen‘ antippst, öffnet sich eine eBay-Seite im Browser der App; ein Suchbegriff geht an eBay, kein Foto, keine Preise. Für die Seite gilt die Datenschutzerklärung von eBay.“ EN: „… Only when you tap ‚See sold items‘ does an eBay page open in the app’s browser; a search term goes to eBay, no photo, no prices. eBay’s privacy policy applies to that page.“ |
| 35 | „Die Auswertung macht eine KI. Sie kann sich irren, darum hakst du jede Angabe selbst ab.“ | belegt | `ListingCheckCard.swift`; `bargain.disclaimer` („KI-Schätzung aus dem Foto, kein Gutachten“) | Unsichere Angaben sind freiwillig (`isUnsure`); „jede“ ist etwas weit, siehe Nr. 11 |
| 36 | „Wiederwert ist unabhängig und nicht mit Vinted, Kleinanzeigen oder eBay verbunden.“ | belegt | `profile.independent` | |

### Premium und Abo

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 37 | „Ohne Abo: 3 Teile erfasst du gratis, ohne Testzeit und ohne Ablaufdatum.“ | teilweise | `Recipe.swift` `freeScans: 3`; `paywall.sub`; Kern-Zähler zählt nach `countsAsScan`. Zählweise siehe Nr. 6 | DE: „Ohne Abo wertest du 3 Teile gratis aus, ohne Testzeit und ohne Ablaufdatum. Auch ‚Angebot prüfen‘ zählt als Auswertung.“ (nur wenn der Inhaber so entscheidet, offener Punkt 3) EN: „Without a subscription you can analyse 3 items for free, with no trial period and no expiry. Checking an offer counts as an analysis too.“ |
| 38 | „Erfasste Teile, Inserate und Fahrplan bleiben auch ohne Abo erhalten.“ | belegt | `paywall.free` „Ohne Abo bleiben Stapel, Inserate und Verkaufsplan für deine gespeicherten Teile erhalten“; keine Sperre im Stapel (`StackView.swift`), `FairCap.start` greift nur mit Zugang | |
| 39 | „Zwei klare Preise: jährlich (für neue Abonnenten mit 7 Tagen gratis) oder monatlich (ohne Gratiszeit). Kein Wochenabo, keine Zusatzkäufe.“ | teilweise | Zwei Produkt-Kennungen und `trialDays: 7` in `Recipe.swift`; Testtage nur bei Anspruch aus Apples Angebot (Kern `Access/Purchases.swift` `isEligibleForIntroOffer`, `trialDays(for:)`). Keine Zusatzkäufe: keine weiteren Produkte im Rezept. Dass das Monatsabo in App Store Connect keine Gratiszeit hat, steht nur dort | Mit Code belegt bis auf das, was in App Store Connect liegt. Vor dem Einreichen dort nachsehen (Abo-Prüfliste in `STORE.md`) |
| 40 | „Den Preis in deinem Land und den Tag der ersten Abbuchung siehst du vor dem Kauf in der App.“ | belegt | `core.paywall.calm.charge` „Erste Abbuchung am %@“; `paywall.fine.trialDate`; Preis aus `product.displayPrice` (Kern `Paywall/PaywallView.swift:736`); Beispielpreise nur mit `-showPaywall YES` (Angabe in `STORE.md`, im Kern nicht nachgeprüft) | |
| 41 | „Mit Abo erfasst du bis zu 25 Teile am Tag und 150 im Monat, in der Testwoche bis zu 10 am Tag und 30 insgesamt.“ | belegt | `Sources/FairCap.swift` `subscriptionDaily = 25`, `subscriptionMonthly = 150`, `trialDaily = 10`, `trialTotal = 30`; angewendet in `RootView.swift:108, 120` (`FairCap.start`) | Die Zahlen sind vorläufig (Kommentar „Fragebogen 7.12.“): ändert der Inhaber sie, Store-Text, Abo-Beschreibungen und Prüfhinweise gleichziehen. Die Bezahlseite nennt die 150 (`paywall.sub`: „… und %d im Monat“), anders als `STORE.md` Abschnitt „Sätze der Bezahlseite“ noch schreibt (Alter Stand) |
| 42 | „Gezählt werden nur gelungene Auswertungen.“ | belegt | `FairCap.noteResult`, `Selling.countsAsFreeItem`; `APP.md` Tabelle „Gescheiterte Auswertung (W-14)“ | |
| 43 | „Stapel, Fahrplan, Teilen und Tabelle gehen immer weiter.“ | belegt | `cap.reached.*` („Bis dahin: Preise festlegen und Teile teilen“), `FairCap.swift` Kopfkommentar; die Sperre betrifft nur den Start einer neuen Auswertung | |
| 44 | „Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf kündigst. Nach den 7 Gratistagen wird der Jahrespreis abgebucht, wenn du nicht vorher kündigst.“ | belegt | Kern `paywall.fine.trialDate`: „Verlängert sich automatisch. Jederzeit kündbar, spätestens 24 Stunden vor Ablauf.“ | |
| 45 | „Kündigen und verwalten: iPhone-Einstellungen, dein Name, Abonnements.“ | belegt | Kern `Profile/CoreSettingsView.swift:42, 99` (`manageSubscriptionsSheet`); Wiederherstellen Zeile 96 | In der App heißt der Knopf „Abo verwalten oder kündigen“; der Weg über die Einstellungen ist der von Apple |
| 46 | „Die Zahlung läuft über dein Apple-Konto.“ | teilweise | Kauf über StoreKit 2 (Kern `Access/Purchases.swift`). Der Satz steht nicht in der App, er ist Apples Standardtext | Behalten; er ist wahr, aber nicht aus dem App-Code belegt |
| 47 | Nutzungsbedingungen-Link `…/stdeula/` | belegt | `Recipe.swift` `terms: LegalLinks.appleStandardTerms`; Kern `Config/AppConfig.swift:171` gleiche Adresse | |
| 48 | Datenschutz-Link `…/wiederwert/privacy.html` | teilweise | `Recipe.swift` `privacy`; Datei `docs/wiederwert/privacy.html` ist vorhanden, Inhalt deckt sich mit den Datenangaben. Aber: Platzhalter bei „Verantwortlich“ | Platzhalter vor dem Einreichen füllen (Inhaber) |

### Abo-Angaben und Prüfhinweise in `STORE.md`

| Nr. | Aussage | Urteil | Fundstelle | Ehrlicher Ersatz DE / EN |
| --- | --- | --- | --- | --- |
| 49 | Jahresabo `wiederwert.premium.yearly`, Monatsabo `wiederwert.premium.monthly` | belegt | `Recipe.swift` `SubscriptionConfig` | |
| 50 | Beispielpreise 30,99 € und 4,99 € nur für Bildschirmfotos | belegt | `Recipe.swift` `sampleYearlyPrice: 30.99`, `sampleMonthlyPrice: 4.99`; `paywall.fine.sample` | `STORE.md` schlägt 39,99 € / 4,49 € vor; bis zur Entscheidung gilt die Annahme. Der Store-Text nennt keinen Betrag (richtig) |
| 51 | Bezahlseiten-Überschrift „Schneller zum fertigen Inserat“ | nicht belegt | `Localizable.strings` `paywall.headline` = „Mehr Teile fotografieren und inserieren“ (kein „fertig“ mehr) | `STORE.md` Abschnitt „Sätze der Bezahlseite“ und offener Punkt 9 sind veraltet: Überschrift ist bereits berichtigt. Offen bleibt nur die Zeile „Fertiger Inseratstext“ (`paywall.b.listing`; EN „Ready-made listing text“) |
| 52 | „Die Monatsgrenze (150) steht auf der Bezahlseite nicht“ | nicht belegt | `paywall.sub` enthält `%d Teile am Tag und %d im Monat` (`Recipe.swift` `subscriptionMonthly`) | Aussage in `STORE.md` streichen, sie ist erledigt |
| 53 | Prüfhinweis: „Die ersten 3 Teile sind gratis; ein Kauf ist nicht nötig“ und „Bezahlseite beim vierten Teil“ | teilweise | `freeScans: 3`, Bezahlseite im Kern (`Access/Purchases.swift:215` `canScan`: Zugang, solange Abo oder Gratis-Teile übrig). Wann genau die Seite erscheint, ist nur am iPhone prüfbar (steht schon so in „Vor dem Einfügen prüfen“) | |
| 54 | Prüfhinweis: „die Fragen lassen sich überspringen“ | teilweise | Nur die Frage zu den Marktplätzen hat `isSkippable: true` (`Recipe.swift` `questions`); „Was ist dir beim Verkaufen wichtiger?“ ist nicht überspringbar (Kern `OnboardingModel.swift:62`, Vorgabe `false`) | DE: „die Frage zu den Marktplätzen lässt sich überspringen“. EN: “the marketplaces question can be skipped” |
| 55 | Prüfhinweis: „Knopf unten links im Kamerabild“, Knopf-Namen „Erfassen“/„Add“, „Einverstanden, weiter zur Kamera“ | nicht prüfbar | Nur am iPhone nachsehbar; steht bereits als offen unter „Vor dem Einfügen prüfen“ | |
| 56 | Prüfhinweis: „Fotos als JPEG neu gespeichert, ohne Ortsangaben“; „Kein Name, kein Konto, keine gespeicherten Teile oder Preise“ | belegt | `APP.md` Datenblatt (Zeile „Fotos …“, „Nicht übertragen: …“); `core.consent.what.lead` „ohne Standort- und Kameradaten“; Test `Tests/DataSheetTests.swift` | Mitschnitt am echten iPhone laut `APP.md` offen |

## Fehlende Aussagen

### Datenschutz

Im Store-Text (Beschreibung, Abschnitt „Gut zu wissen“) fehlen, obwohl App und Datenschutzseite sie nennen:

1. **Zufällige Gerätekennung.** Mit jeder Auswertung geht eine zufällige Kennung (`X-Device-Id`) an den Vermittler (`core.consent.details.text`, `docs/wiederwert/privacy.html` „Gerätekennung“). Der Store-Text sagt nur „Fotos und bestimmte Angaben“. Vorschlag: in Nr. 32 einfügen.
2. **Korrekturen und Rückfragen** zum Ergebnis gehen bei der neuen Auswertung mit (Nr. 32).
3. **Übermittlung in die USA** und der Name des Vermittlers (Cloudflare) stehen nur in `privacy.html`, nicht im Store-Text. Für die Datenschutz-Seite reicht das; im Store-Text optional.
4. **Zustimmung zurücknehmen** (Profil) steht in den Apple-Hinweisen, aber nicht in der Beschreibung. Vorschlag DE: „Deine Zustimmung nimmst du jederzeit im Profil zurück.“ EN: “You can withdraw your consent at any time under Profile.”
5. **Woher die Preis-Orientierung kommt:** feste Tabelle nach Warengruppe, Preisklasse und Zustand, aus eBay-Daten gebildet, Stand 29.11.2026; keine Live-Preise (`result.source.table`, `APP.md` offener Punkt „Keine Live-Daten“). Vorschlag DE: „Die Orientierung stammt aus einer festen Tabelle (Stand 11/2026), nicht aus Live-Preisen.“ EN: “The guide comes from a fixed table (as of 11/2026), not from live prices.”
6. **Fotos und Mediathek:** „Foto sichern“ legt das Foto in die Mediathek des iPhones; das Original eines Teils bleibt gespeichert (`ClosetItem.photo`, `APP.md`). Fehlt im Store-Text. Vorschlag: im Satz zum Bestand „Teile (mit Foto)“.
7. **Verantwortlicher / Anbieter:** `docs/wiederwert/privacy.html` enthält noch den Platzhalter „[Vor- und Nachname, Anschrift, E-Mail-Adresse eintragen]“. Der Inhaber muss ihn füllen, sonst ist die verlinkte Seite unvollständig.
8. **App-Datenschutz in App Store Connect** ist laut offenem Punkt 4 noch nicht festgelegt. Die Datei `Resources/PrivacyInfo.xcprivacy` meldet bisher nur „Fotos oder Videos“, Zweck App-Funktion, nicht verknüpft, kein Tracking. Die zufällige Gerätekennung und Nutzerinhalte wie eingetippter Text, Korrekturen und Rückfragen sind dort nicht aufgeführt; ob das nötig ist, soll der Kern-Strang sagen.
9. **Support-Adresse:** `docs/wiederwert/support.html` existiert, ist im Rezept verlinkt (`legal.support`), taucht aber im Store-Text nicht auf. Für App Store Connect (Support-URL) mitnehmen.
10. **Alter:** `minimumAge: nil`, kein Mindestalter über die Einstufung hinaus (`Recipe.swift`, `APP.md`). Der Store-Text sagt dazu nichts; die Altersangabe in App Store Connect ist offen.

### Bezahlung

1. **Was zählt als Gratis-Teil:** „Angebot prüfen“ zählt, „neu bewerten“ nicht (offener Punkt 3). Der Text „3 Teile gratis“ verschweigt das. Siehe Nr. 6 und 37.
2. **„Käufe wiederherstellen“ und „Abo verwalten oder kündigen“ im Profil** (Kern `CoreSettingsView.swift:96-99`) stehen nur in den Apple-Hinweisen, nicht in der Beschreibung. Vorschlag DE: „Käufe wiederherstellen und Abo verwalten findest du im Profil.“ EN: “Restore purchases and manage your subscription under Profile.”
3. **Tagesgrenze-Verhalten:** An der Grenze öffnet sich keine Kamera, sondern ein ruhiger Satz (`RootView.swift:148`, `cap.reached.*`). Nur „Gezählt werden nur gelungene Auswertungen“ steht im Text. Der Text nennt nicht, dass die Grenze auch ohne Fehler erreicht werden kann und am nächsten Kalendertag (Monat: 1. des Monats) neu beginnt (`AnalysisQuota`). Vorschlag DE: „Die Zähler beginnen jeden Tag und jeden Monat neu und gelten nur auf diesem iPhone.“ EN: “The counters restart every day and every month and apply on this iPhone only.”
4. **Preis nur in der App:** Die Beschreibung nennt bewusst keine Beträge (Regel in `STORE.md`). Das ist richtig, solange der Preis offen ist (offene Punkte 7). Apple zeigt den Preis im Store selbst.

## Zusammenfassung

- Geprüft: 56 Aussagen (Nr. 1 bis 56) plus die Längen der Felder.
- belegt: 39, teilweise: 14, nicht belegt: 2 (Nr. 51 und 52, beides veraltete Aussagen über die Bezahlseite in `STORE.md`), nicht prüfbar ohne iPhone: 1 (Nr. 55). Dazu in der Längentabelle: Beschreibung DE zu lang (4125 statt höchstens 4000).
- Dringend vor dem Einreichen: Beschreibung DE um mindestens 125 Zeichen kürzen (Befund 1); „nach den Gebühren“ ersetzen (Nr. 18); „3 Teile gratis“ klarer fassen (Nr. 6, 37); Datenschutz-Satz um Gerätekennung und Rückfragen ergänzen (Nr. 32); Platzhalter in `privacy.html` füllen; veraltete Aussagen in `STORE.md` zur Bezahlseite (Nr. 51, 52) streichen.
- Nicht aufnehmen: Strichcode, mehrere Teile auf einem Foto, Eintippen ohne Foto (nicht gebaut). Versand nach Paketgröße ist gebaut, braucht aber ein Bildschirmfoto und die Quelle der Portopreise (Stand 11/2026, `Shipping.swift`), bevor er in den Text darf.
