# Wiederwert: Store-Texte nach Masterplan Nr. 1 (ENTWURF)

> **ENTWURF, nicht in App Store Connect eingetragen.** Freigabe durch den Inhaber nötig („Store-Seite ansehen, Ja zum
> Einreichen“ ist laut Masterplan Block 3, 2.–6.1.). Einreichen erst nach der Freigaberegel der Messlatte (Nr. 11) und erst,
> wenn die neue Oberfläche in der App-Store-Fassung ab Werk an ist (Abschnitt „Was nur mit der neuen Oberfläche gilt“).

- Datum: 8.12.2026
- Ablage später: `docs/wiederwert/store-texte-masterplan-1.md` (Gegenstück: `docs/wiederwert/testflight-block-2.md`)
- Grundlage: Wiederwert · Masterplan Nr. 1 (7.12.2026, 23:50 Uhr; E1 bis E12, offene Fragen F1 bis F5),
  `docs/masterplan/Wiederwert-Masterplan.html` auf `claude/project-thread-cznay1`
- Code-Stand: `28132e54` (`git log -1 origin/claude/project-thread-e4wcma -- Apps/Wiederwert`, WW-0165, 8.12.2026 22:43).
  Alle Zeilenangaben beziehen sich auf diesen Stand.
- Gelesen: `Apps/Wiederwert/STORE.md` (Store-Paket 6.12., bleibt unverändert, hier nur Quelle), `Apps/Wiederwert/SOLL.md`
  (Abschnitt 0, 0.2 F1–F5, Abschnitte 5, 7, 8), `Apps/Wiederwert/APP.md` (Datenblatt, Gerätetest-Punkte),
  `Apps/Wiederwert/Sources/Recipe.swift`, `Sources/NewSurface.swift`, `Sources/FairCap.swift`, die Börsen-, Stapel- und
  Preis-Dateien unter `Sources/`, `Resources/de.lproj` und `en.lproj/Localizable.strings`, `proxy/wrangler.toml`,
  `docs/MESSLATTE.md` auf `cznay1` (A17, Nr. 38, Grenze „keine erfundenen Angaben“)
- Vorbild für Aufbau und Ton: `Apps/GainPlate/docs/store-texte-masterplan-1.md` auf `claude/project-thread-rszyxa`

## Regeln, nach denen geschrieben wurde

- Nur, was im Code der Fassung steht, die eingereicht würde. Fast alles Neue seit 6.12. hängt an der neuen Oberfläche
  (`NewSurface.isOn`); im App Store ist sie heute ab Werk **aus** (`Sources/NewSurface.swift:9`, `released = false`).
  Deshalb gilt der ganze Text erst mit `released = true` (siehe unten).
- Nicht beworben: das Anmelden bei einer Börse im Fenster der App (Masterplan E2, Probe E6 bei Zugang 2, nicht in diesem
  Zweig gebaut) und das automatische Hochladen der Fotos zur Börse (E10, offen). Heute legt die App die Fotos nur in der
  Mediathek ab; einstellen tut der Nutzer selbst.
- „Bei eBay veröffentlichen“ steht nur als leerer Platzhalter `{EBAY_DIREKT}`: Ohne eBay-Schlüssel ist es unsichtbar und es ist
  „ungeprüft bis Sandbox“ (`Sources/EbayPublisher.swift:5-6`, `Sources/EbayConnect.swift:8-9`).
- W-13 aus `STORE.md:29-31`: kein „fertiges Inserat“, kein „fertig zum Veröffentlichen“; es heißt „Inseratsentwurf“. Der
  Masterplan-Satz „Foto rein, fertiges Inserat raus“ ist ein Ziel, kein Store-Satz.
- W-12 aus `STORE.md:25-28`: Die Tabelle „Gerätetest Übergabe“ in `APP.md:93-100` ist leer. Darum kein „füllt aus“, kein
  „automatisch übertragen“, kein „mit einem Tipp bei …“; nur „kopiert Feld für Feld“ und „öffnet die Börse“.
- Messlatte A17: nie pauschal „bleibt auf dem iPhone“; was hinausgeht, steht dabei (Datenblatt `APP.md:145-173`). Der Satz zu
  Training und Vorhalten steht als Platzhalter `{A17_ZUSATZ}` (siehe Widerspruch unten).
- Messlatte Nr. 38 und Grenze „keine erfundenen Angaben“: keine Nutzerzahlen, keine Bewertungen, keine Zeitangaben in
  Sekunden, keine Trefferquote, kein Betrag als Erlös.
- Keine Erfolgs- oder Preisversprechen („verkauft sich schnell“, „bester Preis“, „mehr Geld“), keine Konkurrenz-Apps, keine
  Vergleiche mit „anderen Apps“. Die Namen der Börsen stehen nur sachlich als Ziel des Einstellens, dazu der Satz, dass
  Wiederwert unabhängig ist (`Resources/de.lproj/Localizable.strings:109`, `result.disclaimer`).
- Verbotene Wörter aus SOLL F9 (`SOLL.md:202`): „Anzeige aufgeben“, „Kleinanzeigen KI“, „Scanner“, „Pur“, „Top-Anzeige“.
  Mit Python geprüft (ganze Wörter, ohne Groß/klein): keine Treffer in den Texten unten. Ebenso nicht enthalten: „fertig“,
  „genau“, „präzise“, „garantiert“, „schnell verkauft“, „bester“.
- Keine Euro-Beträge im Text, solange der Preis nicht entschieden ist (Regel aus `STORE.md:38`); Platzhalter `{PREIS_SATZ}` bleibt
  leer, bis F3 entschieden und in App Store Connect eingetragen ist.

## Widerspruch, den der Inhaber auflösen muss: Satz zu Training und Vorhalten

- Messlatte A17 (`docs/MESSLATTE.md:75` auf `cznay1`): „Das Foto wird zur Auswertung übertragen, von uns nicht gespeichert und
  nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Nie ‚nicht gespeichert‘ ohne diesen Zusatz.“ Der Auftrag
  zu dieser Datei verlangt diesen Zusatz.
- Entscheidung Niels 6.12. (`STORE.md:32-34` und `:482-483`): im Store-Text **kein** Satz zu Training/Vorhalten, kein „von uns
  keine Kopie“, kein „nichts gespeichert“.
- Beides ist mit A17 vereinbar, solange ohne den Zusatz auch „nicht gespeichert“ fehlt. Darum Platzhalter `{A17_ZUSATZ}`:
  - **Variante A** (Messlatte-Wortlaut wie in der App, `q.welcome.b3.new`, `Localizable.strings:13`):
    DE „Von uns wird davon nichts gespeichert und nichts zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten.“
    EN „We store none of it and do not use it for training; the AI service may keep requests briefly.“
  - **Variante B** (Entscheidung 6.12.): leer lassen.
- Vorschlag: B, weil es die jüngste Entscheidung des Inhabers zum Store-Text ist; der Satz steht ohnehin in der App vor dem
  ersten Foto. Nicht entschieden.

## Platzhalter (vor dem Einfügen ersetzen)

| Platzhalter | Heute im Code | Hängt an | Was eintragen |
| --- | --- | --- | --- |
| `{APPNAME}` | `displayName: "Wiederwert"` (`Sources/Recipe.swift:45`); Vorschlag „Wiederwert: Inserat aus Foto“ (28) in `STORE.md:80` | Namenswahl, ob frei in App Store Connect (`STORE.md:470-471`) | im Fließtext nur der Kurzname (z. B. „Wiederwert“), höchstens 30 Zeichen im Namensfeld |
| `{BOERSEN}` | DE vorausgewählt: Kleinanzeigen, Vinted, eBay (`Sources/Boerse.swift:131-133`); wählbar sind alle sieben (`:101`, `:125`), darunter Flinkanzeigen | F2 „Erste Fassung schmal mit Kleinanzeigen und eBay?“ (Masterplan Abschnitt 6, `SOLL.md:57`) | Vorschlag nach Code: DE „Kleinanzeigen, Vinted oder eBay“, EN „Kleinanzeigen, Vinted or eBay“. Bei F2 = ja: „Kleinanzeigen oder eBay“ |
| `{EBAY_DIREKT}` | leer. Knopf „Bei eBay veröffentlichen“ nur mit eBay-Schlüssel sichtbar (`EbayConnect.swift:8-9`, `:72`), ungeprüft bis Sandbox (`EbayPublisher.swift:5-6`) | eBay-Entwicklerkonto (Masterplan Block 1), Vermittler-Route, Sandbox-Test, Datenblatt-Zeile (`APP.md:171`) | erst danach: DE „Bei eBay kannst du dich auch verbinden: Die Anmeldung läuft bei eBay, veröffentlicht wird nur auf deinen Tipp.“ EN „You can also connect eBay: you sign in at eBay, and the listing goes live only when you tap.“ Dann den Datenschutz-Absatz um eBay ergänzen |
| `{GRATIS_TEILE}` | `freeScans: 3` (`Recipe.swift:47`) | F3 (Preismodell, `SOLL.md:58`) | Zahl der Gratis-Teile ohne Abo |
| `{TESTTAGE}` | `trialDays: 7` (`Recipe.swift:51`); die Bezahlseite zeigt die Testzeit aus Apples Angebot (`STORE.md:224-226`) | F3; Einführungsangebot in App Store Connect | Zahl, die in App Store Connect als Einführungsangebot steht |
| `{PREIS_SATZ}` | nur Beispielpreise 39,99 €/Jahr, 4,99 €/Monat für Bildschirmfotos (`Recipe.swift:54-55`); `STORE.md:196-199`: App Store Connect laut Annahme noch 30,99 €, Vorschlag Monat 7,99 €; `SOLL.md:58`: Prüfliste 8,99 €/Monat oder 62,99 €/Jahr | F3 | Vorschlag: leer lassen (Apple zeigt die Preise selbst). Sonst „{PREIS_JAHR} im Jahr oder {PREIS_MONAT} im Monat. “ |
| `{ABO_TAG}`, `{ABO_MONAT}`, `{TEST_TAG}`, `{TEST_GESAMT}` | 25, 150, 10, 30 (`Sources/FairCap.swift:19-25`, „vorläufig, Fragebogen 7.12.“) | Antwort des Inhabers zur fairen Grenze; F3 | Werte aus `FairCap.swift` am Einreich-Stand |
| `{KI_DIENST}` | OpenAI: kein `AIProvider` in `Apps/Wiederwert/project.yml`, Kern nimmt dann OpenAI (`Packages/PhotoCore/Sources/PhotoCore/Config/AppConfig.swift:80-87`); `proxy/wrangler.toml:9` `PROVIDER = "openai"` | Modellwahl (SOLL 0.2, „Stärkeres KI-Modell“) | Name des Dienstes, an den der Vermittler am Einreich-Stand wirklich weitergibt |
| `{A17_ZUSATZ}` | – | Abschnitt „Widerspruch“ oben | Variante A oder leer (B) |

Bewusst nicht im Text: Anmelden im App-Fenster (E2/E6), Fotos automatisch an die Börse (E10), Österreich/Schweiz und
willhaben, Ricardo, tutti (E7; Länder vorbereitet, aber nicht beworben), iPad/Mac/iCloud (nicht gebaut), Maße bei Kleidung als
Vorschlag der KI (die App nimmt Maße nur aus der Eingabe, `Sources/ItemQuantity.swift:56`), „Deine Handschrift“ (klein, erst ab
dem 3. Inserat, `Sources/ListingSignature.swift:3-6`), Kategorie je Börse (Vorschlag, ungeprüft, `Sources/PlatformCategory.swift:7-8`).

## Zählweise

Mit Python nachgezählt (`len` = Unicode-Zeichen; Bytes = UTF-8, Umlaute zählen doppelt). Alle Zahlen und die drei Fälle
(wie geschrieben, Vorschlag, ungünstigster Fall) stehen im Abschnitt „Zeichenzählung“ unter den englischen Texten.

## Deutsch

**App-Name (höchstens 30):** `{APPNAME}` · Vorschlag aus `STORE.md:80`: „Wiederwert: Inserat aus Foto“ (28)

**Untertitel (Vorschlag, höchstens 30):**
```text
Inseratsentwurf aus dem Foto
```

**Werbetext (höchstens 170):**
```text
Fotos machen, Angaben bestätigen, Preis selbst festlegen. {APPNAME} bereitet den Inseratsentwurf für deine Börsen vor. Kein Konto, kein Wochenabo, {GRATIS_TEILE} Teile gratis.
```

**Beschreibung (höchstens 4000):**
```text
{APPNAME} macht aus Fotos deiner gebrauchten Sachen einen Inseratsentwurf: Kleidung, Schuhe, Taschen, auch Spielzeug, Bücher oder Haushaltsdinge. Du bestätigst die Angaben, legst den Preis fest und stellst selbst ein.

SO GEHT'S
• Fotos: mit der Kamera das Teil, auf Wunsch Etikett und Mängel. Oder viele Fotos aus der Galerie: {APPNAME} sortiert sie auf deinem iPhone zu Artikeln, du prüfst die Zuordnung.
• Während der Auswertung entsteht der Entwurf Stück für Stück.
• Ein Formular: Fotos, Titel, Text, Angaben, Preis, Versand. Marke, Größe und Zustand wählst du aus; was die App nicht sicher erkennt, steht als „bitte wählen“ da.
• Preis: grobe Orientierung als Spanne, mit Sicherheitsstufe, Grund und Herkunft. Die Mitte ist vorgewählt und gilt erst, wenn du sie bestätigst oder änderst. Ein Tipp zeigt verkaufte Artikel bei eBay. Preisart: Festpreis, VB oder zu verschenken.
• Versand: Paketgröße, Porto mit Quelle und Stand, und was dir nach Gebühren etwa bleibt.
• Mit gewählten Börsen führt der Knopf zur Einstell-Hilfe je Börse (die Vorschau bleibt über „Teilen“): Sie kopiert Feld für Feld in der Reihenfolge der Börse, öffnet deren App oder Webseite und legt auf deinen Tipp die Fotos in deiner Mediathek ab. Einstellen tust du selbst, etwa bei {BOERSEN}. {EBAY_DIREKT}
• Danach steht das Teil als „Übergeben, noch nicht online“ im Stapel, online erst auf dein Wort.

FÜR VIELE TEILE
• Stapel mit Foto, Titel, Preis und Stand je Zeile, Filter nach Stand.
• Mehrere Teile bei mehreren Börsen in einer Tafel abhaken und nacheinander einstellen.
• „Alle prüfen“: offene Angaben mehrerer Teile hintereinander bestätigen.
• Preise mehrerer Teile gemeinsam senken oder erhöhen, mit Rückgängig; ohne deinen Tipp ändert sich nichts.
• Verkauft: Die App nennt die Börsen, bei denen das Teil noch steht. Löschen tust du dort selbst.
• Antworten an Käufer: feste Textbausteine zum Kopieren, ohne KI.
• Fahrplan je Teil, Einnahmen mit Monatsziel, Gewinn nur mit eingetragenem Einkaufspreis.
• Angebot prüfen: verlangter Preis gegen deinen Vergleichspreis.
• Sicherung als Datei, Export als Tabelle.

WAS {APPNAME} NICHT TUT
• Es kennt kein Passwort deiner Börse und stellt nichts ohne deinen Tipp ein.
• Es nennt keinen sicheren Preis und prüft keine Echtheit; bei oft gefälschten Marken gibt es eine Prüfliste.

GUT ZU WISSEN
• Kein Konto. Deine Teile, Entwürfe, Preise und Verkäufe liegen in der App auf deinem iPhone; ein iPhone-Backup kann sie enthalten.
• Zur Auswertung gehen deine Fotos und bestimmte Angaben (Sprache, Land, deine Antworten zu Marktplätzen und Ziel, dein Text zum Foto, eine Korrektur beim Neu-Bewerten) über unseren Vermittler an {KI_DIENST}, dazu eine zufällige Gerätekennung gegen Missbrauch. Erst nach deiner Zustimmung; ohne sie wird nichts gesendet. {A17_ZUSATZ}
• Nur bei „Verkäufe ansehen“ (bei „Angebot prüfen“: „Verkaufte Artikel ansehen“) geht ein Suchbegriff an eBay, kein Foto. Kopiertes liegt nur in der Zwischenablage dieses iPhones.
• {APPNAME} ist unabhängig und nicht mit den genannten Börsen verbunden.

PREMIUM
• Ohne Abo: {GRATIS_TEILE} Teile gratis, ohne Testzeit und Ablaufdatum. Gespeichertes bleibt auch ohne Abo.
• Jahresabo (neue Abonnenten: {TESTTAGE} Tage gratis) oder Monatsabo. Kein Wochenabo, keine Zusatzkäufe. {PREIS_SATZ}Preis und erste Abbuchung siehst du vor dem Kauf.
• Mit Abo bis zu {ABO_TAG} Teile am Tag und {ABO_MONAT} im Monat, in der Testzeit {TEST_TAG} am Tag und {TEST_GESAMT} insgesamt. Es zählen nur gelungene Auswertungen.
• Das Abo verlängert sich automatisch, wenn du nicht mindestens 24 Stunden vor Ablauf kündigst (iPhone-Einstellungen, Abonnements). Zahlung über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/wiederwert/privacy.html
```

**Stichwörter (höchstens 100):**
```text
kleidung,ausmisten,flohmarkt,gebraucht,kleiderschrank,anzeige,verkaufstext,schuhe,taschen,trödel
```
Unverändert aus `STORE.md:125`. Nicht drin, weil in Name/Untertitel: Inserat, Inseratsentwurf, Foto. Keine Börsen- oder
App-Namen (Richtlinie 2.3.7). Bleibt der Name „Wiederwert“ allein, „verkaufstext“ durch „inserat“ ersetzen (`STORE.md:127-128`).

**Neu in dieser Version (Erstveröffentlichung):**
```text
Erste Fassung im App Store.
```
Bei der allerersten Fassung fragt App Store Connect das Feld meist nicht ab; dann entfällt es.

## English

**App name (max. 30):** `{APPNAME}` · proposal from `STORE.md:132`: "Wiederwert: Photo to Listing" (28)

**Subtitle (proposal, max. 30):**
```text
Listing draft from a photo
```

**Promotional text (max. 170):**
```text
Take photos, confirm the details, set your own price. {APPNAME} prepares the listing draft for your marketplaces. No account, no weekly plan, {GRATIS_TEILE} items free.
```

**Description (max. 4000):**
```text
{APPNAME} turns photos of your used things into a listing draft: clothes, shoes, bags, also toys, books or household items. You confirm the details, set the price and post the listing yourself.

HOW IT WORKS
• Photos: the item with the camera, plus label and flaws if you like. Or many photos from your library: {APPNAME} sorts them into items on your iPhone, and you check the grouping.
• While the analysis runs, the draft takes shape piece by piece.
• One form: photos, title, text, details, price, shipping. You pick brand, size and condition; whatever the app is not sure about shows as "please choose".
• Price: a rough guide as a range, with confidence level, reason and source. The middle is preselected and only counts once you confirm or change it. One tap shows sold items on eBay. Price type: fixed, negotiable or free.
• Shipping: parcel size, postage with source and date, and roughly what you keep after fees.
• Preview first, then the listing helper for each marketplace: it copies field by field in that marketplace's order, opens its app or website and, when you tap, saves the photos to your photo library. You post the listing yourself, for example on {BOERSEN}. {EBAY_DIREKT}
• Afterwards the item sits in your stack as "Handed over, not online yet", online only when you say so.

FOR MANY ITEMS
• Stack with photo, title, price and status in each row, filters by status.
• Tick several items for several marketplaces in one board and post them one after another.
• "Check all": confirm open details of several items in a row.
• Lower or raise the prices of several items together, with undo; nothing changes without your tap.
• Sold: the app names the marketplaces where the item is still listed. You delete it there yourself.
• Replies to buyers: fixed text snippets to copy, no AI.
• A plan for each item, earnings with a monthly goal, profit only with a purchase price entered.
• Check an offer: asking price against your own comparison price.
• Backup as a file, export as a table.

WHAT {APPNAME} DOES NOT DO
• It does not know any marketplace password and posts nothing without your tap.
• It gives no reliable price and does not verify authenticity; for often-faked brands there is a checklist.

GOOD TO KNOW
• No account. Your items, drafts, prices and sales live in the app on your iPhone; an iPhone backup may include them.
• For the analysis, your photos and certain details (language, country, your answers on marketplaces and goal, your text with the photo, a correction when you re-analyse) go through our relay to {KI_DIENST}, plus a random device ID against misuse. Only after you agree; without consent nothing is sent. {A17_ZUSATZ}
• Only "See sold items" sends a search term to eBay, no photo. Copied text stays on this iPhone's clipboard.
• {APPNAME} is independent and not affiliated with the marketplaces named.

PREMIUM
• Without a subscription: {GRATIS_TEILE} items free, no trial, no expiry. Saved items stay available.
• Yearly plan (new subscribers: {TESTTAGE} days free) or monthly plan. No weekly plan, no add-on purchases. {PREIS_SATZ}You see the price and the first charge date before you buy.
• With a subscription up to {ABO_TAG} items a day and {ABO_MONAT} a month, in the trial {TEST_TAG} a day and {TEST_GESAMT} in total. Only successful analyses count.
• The subscription renews automatically unless you cancel at least 24 hours before the period ends (iPhone Settings, Subscriptions). Payment is charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/wiederwert/privacy.html
```

**Keywords (max. 100):**
```text
sell clothes,resale,closet,declutter,thrift,preloved,used,shoes,bags,flea market,description
```
Unchanged from `STORE.md:175`.

**What's New (first release):**
```text
First release on the App Store.
```

## Zeichenzählung (Python, 8.12.2026)

Spalten: **wie geschrieben** = mit den Platzhaltern als Text; **Vorschlag** = `{APPNAME}` „Wiederwert“, `{BOERSEN}` mit drei
Börsen, Zahlen wie heute im Code (3, 7, 25, 150, 10, 30), `{KI_DIENST}` „Anthropic“ (längerer Name als OpenAI), `{EBAY_DIREKT}`,
`{PREIS_SATZ}` und `{A17_ZUSATZ}` leer (Variante B); **ungünstigster Fall** = wie Vorschlag, aber `{EBAY_DIREKT}`, `{PREIS_SATZ}`
(„62,99 €“/„8,99 €“) und `{A17_ZUSATZ}` (Variante A) gefüllt, Testtage zweistellig.

| Feld | Grenze | wie geschrieben | Vorschlag | ungünstigster Fall | Bytes (ungünstigst) | Ergebnis |
| --- | --- | --- | --- | --- | --- | --- |
| Name DE/EN (Vorschlag `STORE.md`) | 30 | – | 28 / 28 | 28 / 28 | 28 / 28 | ok |
| Untertitel DE | 30 | 28 | 28 | 28 | 28 | ok |
| Untertitel EN | 30 | 26 | 26 | 26 | 26 | ok |
| Werbetext DE | 170 | 175 | 163 | 163 | 166 | ok, sobald `{APPNAME}` ersetzt ist |
| Werbetext EN | 170 | 168 | 156 | 156 | 156 | ok |
| Beschreibung DE | 4000 | 3733 | 3665 | 3929 | 4059 | ok nach Zeichen (Apple zählt Zeichen) |
| Beschreibung EN | 4000 | 3648 | 3580 | 3797 | 3857 | ok |
| Stichwörter DE | 100 | 96 | 96 | 96 | 97 | ok, auch nach Bytes |
| Stichwörter EN | 100 | 92 | 92 | 92 | 92 | ok |
| Neu DE / EN | 4000 | 27 / 31 | – | – | – | ok |

**Wichtig:** Im Fließtext steht `{APPNAME}` 1-mal im Werbetext und 4-mal in der Beschreibung. Dort nur den Kurznamen
(„Wiederwert“, 10 Zeichen) einsetzen, nie den langen Store-Namen: Mit 30 Zeichen wären Werbetext DE (183) und Beschreibung DE
im ungünstigsten Fall (4009) zu lang.
Wortprüfung (Python, ganze Wörter, ohne Groß/klein) auf „Anzeige aufgeben“, „Kleinanzeigen KI“, „Scanner“, „Pur“,
„Top-Anzeige“, „fertig“, „genau“, „präzise“, „garantiert“, „bester“, „best price“, „sells fast“: keine Treffer in DE und EN.

## Was nur mit der neuen Oberfläche gilt

`Sources/NewSurface.swift:9`: `released = false`. Ab Werk ist die neue Oberfläche nur in TestFlight an (`NewSurface.swift:17-23`,
`sandboxReceipt`); im App Store und in Entwicklungs-Läufen ist sie aus. Gespeicherte Wahl geht vor dem Ab-Werk-Wert
(`NewSurface.swift:30`). Ohne `released = true` bekäme ein Käufer die alte Oberfläche: kein Formular mit „bitte wählen“, keine
Vorschau, keine Einstell-Hilfe je Börse, keine Galerie-Sortierung, keine Tafel, kein „Alle prüfen“, keine Preis-Anpassung für
mehrere Teile, keine Antwort-Bausteine, keine Sicherung (Kennzeichen **NO** in der Tabelle).

**Bedingung zum Einreichen:** Diese Texte gehen erst in App Store Connect, wenn im ausgelieferten Stand
`NewSurface.released = true` gilt (Ja des Inhabers, `SOLL.md:61`). Bis dahin beschreiben sie eine App, die Käufer so nicht
bekommen. Dasselbe gilt für die Store-Bilder (`STORE.md:264-289`).

Kennzeichen in der Tabelle: **alle** = gilt mit beiden Oberflächen; **NO** = nur mit neuer Oberfläche; **eBay** = nur mit
eBay-Schlüssel (im Text nur als leerer Platzhalter); **nicht gebaut** = nicht beworben.

## Belegtabelle (DE-Beschreibung; EN sagt dasselbe)

Pfade ab `Apps/Wiederwert/`, Zeilen am Stand `28132e54`. `de` = `Resources/de.lproj/Localizable.strings`, `en` =
`Resources/en.lproj/Localizable.strings` (gleiche Zeilennummern).

| Nr. | Aussage | Fundstelle | Gilt | Hinweis |
| --- | --- | --- | --- | --- |
| 1 | Inseratsentwurf aus Fotos; Kleidung, Schuhe, Taschen, auch Spielzeug, Bücher, Haushalt | `de:8` `q.welcome.title.new` („Ein Entwurf für dein Inserat“); `proxy/src/recipes/resale.ts:519` (auch andere gebrauchte Gegenstände); `SOLL.md:115-118` | alle (Wort „Entwurf“: NO) | |
| 2 | Angaben bestätigen, Preis selbst festlegen, selbst einstellen | `de:498` `boerse.card.lead` („Einstellen tust du selbst“); `Sources/ResultPreselect.swift:27-29` | NO | |
| 3 | Kamera: Teil, dazu Etikett und Mängel | `Sources/Recipe.swift:123-126` (`extraShots`) | alle | |
| 4 | Viele Fotos aus der Galerie, auf dem iPhone zu Artikeln sortiert, Nutzer prüft | `Sources/PhotoStack.swift:6-12` (bis 40 Fotos), `:88-92`; `Sources/PhotoGrouping.swift:5-11` („nichts wird übertragen“, „unsicher“ → Nutzer prüft); `de:429` | NO | Zahl 40 bewusst nicht im Text. Zur Auswertung höchstens 4 Fotos je Artikel (`PhotoStack.swift:13-14`) |
| 5 | Entwurf entsteht während der Auswertung (Art, Marke, Titel, Text, Zustand) | `Sources/ListingBuildUp.swift:4-6`; `Recipe.swift:143-145`; `de:1195` | NO | nicht bei „Angebot prüfen“ |
| 6 | Formular Fotos, Titel, Text, Angaben, Preis, Versand; „bitte wählen“ | `Sources/ResultForm.swift` (`sections`, laut `APP.md:37`); `Sources/FactPick.swift` (`APP.md:38`); `de:1076` `pick.choose` | NO | |
| 7 | Grobe Orientierung als Spanne mit Sicherheitsstufe, Grund und Herkunft | `Sources/PriceChoice.swift:79` (`price.range.line`), `:89` (`price.source.*`); `de:692-696`, `:709`; `de:694` „Nur grobe Orientierung …“ | alle für Spanne; Stufe/Herkunft-Zeile: am Gerät nachsehen | Ob die Zeile aus WW-0144/0147 auch in der alten Oberfläche erscheint, nicht einzeln geprüft |
| 8 | Mitte vorgewählt, gilt erst nach Bestätigen oder Ändern | `Sources/ResultPreselect.swift:15-17`, `:27-29` (WW-0102); `de:730` | NO | Vorliebe „etwas günstiger/teurer“ bewusst weggelassen |
| 9 | Ein Tipp: verkaufte Artikel bei eBay | `de:658` `result.soldProof`; `Views/ItemResultView.swift:1444`; Datenblatt `APP.md:156` | alle | |
| 10 | Preisart Festpreis, VB, zu verschenken | `Sources/PriceKind.swift`; `de:1067-1069`; `APP.md:39` | NO | steht nur im Kleinanzeigen-Text (`APP.md:39`); darum im Store ohne Börsenbezug |
| 11 | Paketgröße, Porto mit Quelle und Stand, „Dir bleiben“ nach Gebühren | `Sources/Shipping.swift` (`Postage`, `APP.md:115`); `de:812` `ship.note.source`; `de:804`, `:857` | alle | Gebühren Stand 11/2026, vor dem Start prüfen (`APP.md:110`) |
| 12 | Vorschau vor dem Weitergeben | `Sources/ListingPreview.swift`; `de:1082`; `APP.md:40` | NO | |
| 13 | Einstell-Hilfe je Börse: Feld für Feld in Reihenfolge der Börse kopieren, App oder Webseite öffnen | `Sources/BoerseAssistant.swift:5-14`; `de:498`, `:503`, `:505` | NO | W-12 leer: kein „füllt aus“. Titel kopiert die App bei Börsen mit eigenem KI-Titel nicht (`de:504`) |
| 14 | Fotos auf Tipp in der Mediathek ablegen | `Sources/PhotoPrep.swift:4-7` (nur hinzufügen, erst bei Nutzung gefragt); `APP.md:173` | NO | ist „Fotos“ mit iCloud abgeglichen, lädt iOS sie hoch (`APP.md:173`) |
| 15 | Börsen-Namen `{BOERSEN}` | `Sources/Boerse.swift:131-133`; `:125` | NO | F2 offen |
| 16 | `{EBAY_DIREKT}` (leer) | `EbayConnect.swift:8-9`, `:72`; `EbayPublisher.swift:5-6`; `APP.md:171` | **eBay** | nicht bewerben, bis Schlüssel, Vermittler-Route und Sandbox-Test belegt sind |
| 17 | „Übergeben, noch nicht online“, online erst auf dein Wort | `de:1059`; `Sources/AfterShare.swift` (`APP.md:41`); `APP.md:69` | NO | |
| 18 | Stapel-Zeilen mit Foto, Titel, Preis, Stand; Filter nach Stand | `Sources/StackRowContent.swift` (`APP.md:42`); `de:355-364`; `Sources/StackFilter.swift` | NO | |
| 19 | Mehrere Teile × mehrere Börsen in einer Tafel, nacheinander einstellen | `Sources/BoerseBoard.swift:3-8`; `de:417`, `:425` | NO | „nacheinander“: je Paar die Einstell-Hilfe, kein automatisches Einstellen |
| 20 | „Alle prüfen“ | `Sources/AllCheck.swift:3-6`; `de:1179` | NO | ab zwei Teilen |
| 21 | Preise mehrerer Teile senken/erhöhen, Rückgängig, Vorschlag bei langen Online-Zeiten, nichts ohne Tipp | `Sources/BulkPrice.swift:4-9`, `:60`; `Sources/BulkSuggest.swift:3-6`; `de:601`, `:604`, `:619` | NO | Börse erfährt die Änderung erst, wenn der Nutzer sie dort ändert (`BulkPrice.swift:6`) |
| 22 | Verkauft: andere Börsen genannt, dort selbst löschen | `Sources/SoldElsewhere.swift:4-6`; `Views/SellPlanView.swift:569-572`; `de:200` | NO | |
| 23 | Antwort-Bausteine ohne KI | `Sources/BuyerReplies.swift:4-6`; `de:1114` | NO | |
| 24 | Fahrplan, Einnahmen mit Monatsziel, Gewinn nur mit Einkaufspreis | `Views/SellPlanView.swift`; `Sources/EarningsPeriods.swift:3-4`, `:44-46`, `:80-82`; `de:235`, `:237` | Fahrplan/Sparziel: alle; Monat und Gewinn: NO | |
| 25 | Angebot prüfen mit eigenem Vergleichspreis | `Views/BargainView.swift`; `de:657`; `SOLL.md:168` (P7) | alle | zählt wie ein erfasstes Teil (`STORE.md:458-461`, offen) |
| 26 | Sicherung als Datei, Export als Tabelle | `Sources/StackBackup.swift:4-7`; `de:1142-1143`; `Views/StackView.swift:215` (`csv.export`), `de:561` | Sicherung: NO; Tabelle: alle | Sicherung am Gerät unter iOS 17 ungeprüft (`APP.md:55`) |
| 27 | Kein Passwort der Börse, nichts ohne Tipp | `Sources/BoerseSetup.swift:7`; `Sources/BoerseSafety.swift:3-8`; `EbayConnect.swift:4-6` (Anmeldung im Systemfenster bei eBay); Masterplan E5 | alle | |
| 28 | Kein sicherer Preis, nur grobe Orientierung | `de:694`; `de:251` | alle | |
| 29 | Keine Echtheitsprüfung, Prüfliste bei oft gefälschten Marken | `de:286`; `Views/ItemResultView.swift:1724`; `de:576-583` | alle | |
| 30 | Kein Konto; Bestand in der App auf dem iPhone; iPhone-Backup kann ihn enthalten | `de:951`, `:960` (`.new`); `APP.md:163`, `:165` | Wortlaut: NO | alte Oberfläche sagt noch „nur auf dem iPhone gespeichert“ (`de:950`, `:957`) |
| 31 | Was gesendet wird: Fotos, Sprache, Land, Fragebogen-Antworten, eigener Text, Korrektur; über Vermittler an `{KI_DIENST}`; Gerätekennung; erst nach Zustimmung | Datenblatt `APP.md:147-163`; `de:947-949`, `:954-955`, `:960`; `Recipe.swift:131-141` | alle | A17; Korrektur nur bei „neu bewerten“ (`APP.md:152`). `stream: true` ist kein Inhalt (`APP.md:161`) |
| 32 | `{A17_ZUSATZ}` | `de:13`; `docs/MESSLATTE.md:75` (`cznay1`); `STORE.md:32-34` | alle | Rechtsfrage des Inhabers (A17) |
| 33 | Suchbegriff an eBay nur bei Tipp, kein Foto | `de:956` `consent.note.ebay`; `APP.md:156` | alle | |
| 34 | Kopierte Felder nur in der Zwischenablage dieses iPhones | `Sources/BoerseAssistant.swift:325-329` (`localOnly`, 10 Minuten); `de:526`; `APP.md:173` | NO | |
| 35 | Unabhängig, nicht verbunden | `de:109`, `:251` | alle | |
| 36 | `{GRATIS_TEILE}` Teile gratis, ohne Testzeit und Ablauf; Gespeichertes bleibt | `Recipe.swift:47`; `de:255`, `:624` | alle | |
| 37 | Jahres- oder Monatsabo, `{TESTTAGE}` Tage nur für neue Abonnenten; kein Wochenabo, keine Zusatzkäufe; Preis und erste Abbuchung vor dem Kauf | `Recipe.swift:48-51`; `de:840`; `SOLL.md:195`, `:205` (WW-0148); `STORE.md:224-230` | alle | ob das Monatsabo eine Testzeit hat, steht nur in App Store Connect |
| 38 | Faire Grenze `{ABO_TAG}`/`{ABO_MONAT}`, Test `{TEST_TAG}`/`{TEST_GESAMT}`; nur gelungene Auswertungen | `Sources/FairCap.swift:5-12`, `:19-25`; `de:255`; `APP.md:14` | alle | gezählt nur auf diesem iPhone |
| 39 | Verlängerung, Kündigung, Zahlung; Links | `Recipe.swift:57-60` (Datenschutz-Adresse, Apple-Standardbedingungen); `STORE.md:121-123` | alle | Inhalt der Datenschutzseite beim Inhaber (Rechtstexte-Abo, E9, `SOLL.md:63`) |

Nicht belegt und darum nicht im Text: Trefferquote des Preises (gemessen 6 von 20, `SOLL.md:136-137`), Zeit bis zum Ergebnis,
dass die Börse übernimmt, was kopiert wurde (W-12 leer), Nutzerzahlen, Bewertungen, Anmelden im App-Fenster, Fotos direkt zur Börse.

## Abweichungen zur `STORE.md` (6.12.)

| Thema | `STORE.md` 6.12. | Neu | Grund |
| --- | --- | --- | --- |
| Übergabe | Teilen-Menü, Kopieren, „Foto sichern“ | Einstell-Hilfe je Börse, Fotos in die Mediathek, Vorschau | WW-0070 bis WW-0076, Masterplan „Kopieren nur Notweg“ (Ziel), heute noch Hauptweg |
| Fotos | „bis zu drei“ | Kamera mit Etikett/Mängeln, dazu Galerie-Sortierung ohne Zahl | WW-0088, WW-0111 |
| Viele Teile | Stapel, Fahrplan, Angebot | dazu Tafel, „Alle prüfen“, Preise anpassen, „verkauft, überall weg“, Sicherung | Masterplan „Kaskade“; WW-0082, 0091, 0092, 0110, DA-Z2-0014 |
| Preis | Spanne, eigener Preis | dazu Stufe, Grund, Herkunft; Mitte vorgewählt, offen bis zum eigenen Schritt | WW-0102, 0144, 0147 |
| Börsen | Vinted, Kleinanzeigen, eBay fest | `{BOERSEN}` | F2 offen; sieben Börsen im Code |
| eBay direkt | – | Platzhalter `{EBAY_DIREKT}`, leer | WW-0100 ungeprüft, ohne Schlüssel unsichtbar |
| „meldet sich nicht bei deiner Plattform an“ | so | „kennt kein Passwort deiner Börse, stellt nichts ohne deinen Tipp ein“ | bleibt auch mit eBay-Anmeldung wahr (E5) |
| Datenschutz | ohne Satz zu Training/Vorhalten | `{A17_ZUSATZ}` wählbar | Auftrag nach A17 gegen Entscheidung 6.12. |
| Zahlen | 3, 7, 25/150, 10/30 fest | Platzhalter | F3 und faire Grenze vorläufig |
| Antworten an Käufer | Hauptpunkt unter „So geht's“ | unter „Für viele Teile“ | Nebensache, kein Versprechen von Antworten |

## Offen vor dem Einreichen

1. Ja des Inhabers zu Wortlaut und Platzhaltern (F2, F3, faire Grenze, `{A17_ZUSATZ}`, Name) – laut Masterplan Block 1 (Fragen)
   und Block 3 (Store-Seite ansehen).
2. `NewSurface.released = true` im ausgelieferten Stand, sonst passt der Text nicht.
3. Am Gerät nachsehen (Zugang 2 / Rundgang, kein Auftrag an den Inhaber): Preis-Zeile mit Stufe und Herkunft, Einstell-Hilfe,
   Ablage der Fotos, Tafel, Galerie-Sortierung; Tabelle W-12 in `APP.md:93-100`.
4. Datenschutz-Angaben in App Store Connect und `privacy.html` mit dem Absatz „Gut zu wissen“ abgleichen (`STORE.md:462-464`).
5. `{EBAY_DIREKT}` erst nach Sandbox-Test und Datenblatt-Zeile füllen, dann Datenschutz-Absatz und „Was nicht tut“ prüfen.
6. Store-Bilder neu auf Stand der neuen Oberfläche (`STORE.md:264-289`), ohne Börsen-Logos.
