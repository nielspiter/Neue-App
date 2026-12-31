# Etikami: Store-Paket (Entwurf, Stand 24.12.2026)

Ladenname **Etikami** (so heißt die App auf dem iPhone); im Repo und in den Produkt-Kennungen bleibt der Arbeitsname `wiederwert`.

Inhalt: Regeln, Botschaften aus der Marktrunde, Store-Text DE/EN, Abo-Angaben mit Preisvorschlag, Store-Bilder, Hinweise für
die Apple-Prüfung, Prüfliste Abo am iPhone, vorgemerkte Funktionen, offene Punkte. Nichts hiervon ist eingereicht. Eingereicht
wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.

**Stand 6.12.2026 (WW-0030):** Untertitel, Werbetext, Beschreibung, Stichwörter (DE und EN) und die Bildtexte sind auf die **neue
Oberfläche** (`NewSurface`, Formular, Preisart, Vorschau, „Übergeben, noch nicht online“, Stapel-Zeilen, Antworten) und auf die
Befunde der Datenschutz-Prüfung vom 6.12. abgestimmt. Sie gelten erst, wenn die neue Oberfläche im App Store ist
(`NewSurface.released = true`). Bleibt es bei der alten Oberfläche, fallen die Sätze der Tabelle „Nur mit neuer Oberfläche“ weg;
der bisherige Text steht in der Git-Geschichte (Stand `3405fb80`). Die Zählung je Feld steht unter „Zeichenzählung“. Preise sind unverändert.

Grundlage: Entscheidung des Inhabers vom 29.11.2026 14:20 UTC (Orientierung plus Weg zu echten Verkäufen, kein eBay-Datenzugang),
Gegenprüfung Runde 5 und 6, App-Stand im Sammelzweig `ee3b6f7c`; überarbeitet am 3.12.2026 nach der Marktrunde
`docs/branche/wiederwert-marktrunde-2026-12.md` und dem Lücken-Bericht `docs/qualitaet/wiederwert-luecken-2026-12-03.md`.
Regeln für diesen Text:
- Der Preis heißt überall „grobe Orientierung“. Kein „Preis aus dem Foto“, kein „Wert erkennen“.
- Den Preis legt der Nutzer selbst fest.
- Keine Erlös-Versprechen, keine Bestwerte.
- Keine Verbindung zu Vinted, Kleinanzeigen oder eBay behaupten.
- Keine fremden Marken, Plattform- oder App-Namen in den Stichwörtern (Richtlinie 2.3.7). Kein Konkurrent wird genannt, auch
  nicht in den Bildern.
- Übergabe so beschreiben, wie sie technisch läuft: Text kopieren und Teilen-Menü. Kein „stellt für dich ein“,
  solange der Gerätetest das nicht belegt.
- W-12: Beworben wird nur, was die Tabelle „Gerätetest Übergabe“ in `APP.md` trägt. Solange sie leer ist (Stand 3.12.2026: leer),
  heißt es nur „Titel, Text und Foto zum Einfügen vorbereitet“. Kein „automatisch übertragen“, kein „füllt das Inserat aus“, kein
  „mit einem Tipp bei Vinted“. Erst wenn für eine Plattform bei beiden Teilen „richtig angekommen“ steht, darf der Text
  für genau diese Plattform und genau dieses Feld mehr sagen.
- W-13: Kein „fertig zum Veröffentlichen“, kein „fertiges Inserat“. Es heißt „Inseratsentwurf“ oder „geprüftes Inserat zum
  Einfügen“. Fehlt der Plattform eine Pflichtangabe (Preis, bei Kleidung die Größe), nennt die App sie und erfindet sie nicht;
  der Nutzer ergänzt sie dort.
- Bestand (Befund 6.12.): nie „nur auf dem iPhone gespeichert“, sondern „liegt in der App auf deinem iPhone; ein
  iPhone-Backup kann ihn enthalten“ (Entscheidung Niels 6.12.: kein „von uns keine Kopie“, kein „nichts gespeichert“,
  kein Satz zu Training/Vorhalten im Store-Text) (wie `core.consent.stays.title.new` und `core.settings.privacy.body.new`).
- Fotos werden zur Auswertung übertragen, das steht im Store-Text ausdrücklich (nicht „bleibt lokal“ als Gesamtaussage).
- Datenschutz mit dem A17-Satz (`q.welcome.b3`) und nie pauschal „alles bleibt auf dem iPhone“: Der Bestand bleibt lokal; zur Auswertung gehen Fotos und bestimmte Angaben über den Vermittler an OpenAI; bei der Suche geht ein Suchbegriff an eBay (Astra 4, Fertig-Liste).
- Die faire Obergrenze (25 am Tag, 150 im Monat, Testwoche 10 am Tag und 30 insgesamt) steht im Store-Text. Kein „unbegrenzt“.
- Keine festen Euro-Beträge in der Beschreibung, solange der Preis nicht entschieden und in App Store Connect bestätigt ist.
- Abo-Angaben genau wie in App Store Connect angelegt (siehe „Abo-Angaben“).
- Nur Zustände zeigen und beschreiben, die die App wirklich hat. Stand 3.12.2026: Die Änderungen vom 3.12. sind geschrieben,
  aber nicht gebaut und nicht fotografiert; am echten iPhone sind Kauf, Übergabe und Auswertung noch nicht geprüft.

Den Store-Namen legt der Inhaber in App Store Connect fest. Längen sind am 24.12.2026 nachgezählt (Name und Untertitel höchstens
30, Werbetext höchstens 170, Beschreibung höchstens 4000, Stichwörter höchstens 100); Tabelle unten.

### Zeichenzählung (24.12.2026 mit dem Namen Etikami, per Skript mit Python `len`; Bytes in UTF-8 dazu, weil Umlaute zwei Bytes sind)

| Feld | Zeichen | Bytes (UTF-8) | Grenze | Ergebnis |
| --- | --- | --- | --- | --- |
| Name DE „Etikami: Inserat aus Foto“ (Vorschlag) | 25 | 25 | 30 | ok |
| Name EN „Etikami: Photo to Listing“ (Vorschlag) | 25 | 25 | 30 | ok |
| Untertitel DE | 28 | 28 | 30 | ok |
| Untertitel EN | 26 | 26 | 30 | ok |
| Werbetext DE | 155 | 156 | 170 | ok |
| Werbetext EN | 143 | 143 | 170 | ok |
| Beschreibung DE | 3778 | 3890 | 4000 Zeichen | ok (Bytes sind für Apple nicht maßgeblich) |
| Beschreibung EN | 3728 | 3776 | 4000 Zeichen | ok |
| Stichwörter DE (mit Kommas) | 96 | 97 | 100 | ok, auch nach Bytes |
| Stichwörter EN (mit Kommas) | 92 | 92 | 100 | ok |

Die bisherige deutsche Beschreibung hatte 4125 Zeichen, also über der Grenze; sie ist mit dieser Fassung gekürzt.

## Botschaften aus der Marktrunde (ohne Konkurrenten zu nennen)

Was Nutzer an anderen Apps ärgert, und was wir dagegen sagen dürfen. Belege in `docs/branche/wiederwert-marktrunde-2026-12.md`.

| Ärgernis im Markt | Unsere Aussage | Wo sie steht | Darf nur stehen, weil |
| --- | --- | --- | --- |
| Abo-Falle, Wochenabo, viele Stufen, Zusatzkäufe | „Zwei klare Preise. Kein Wochenabo, keine Zusatzkäufe.“ | Beschreibung, Werbetext | im Rezept genau zwei Produkte stehen; Kauf am iPhone noch prüfen |
| Preisschätzung liegt daneben | „Preis nur als grobe Orientierung. Du legst ihn fest.“ | Bild 3, Beschreibung | die App nirgends einen Einzelpreis aus dem Foto nennt |
| „Einstellen“ scheitert, leere Anzeige | „Text und Foto zum Einfügen vorbereitet.“ | Bild 4, Beschreibung | wir kein Einstellen versprechen; Gerätetest steht aus |
| KI-Text erfindet oder beschönigt | „Ins Inserat kommt nur, was du abhakst.“ | Bild 2, Beschreibung | die Belegregel in App und Vermittler gilt |
| Konto-Zwang, Spam | „Kein Konto. Keine E-Mail-Adresse nötig.“ | Beschreibung, Werbetext | die App kein Konto kennt |
| Konto bei der Plattform gesperrt wegen fremder Werkzeuge | „Etikami meldet sich nicht bei deiner Plattform an und stellt dort nichts ein.“ | Beschreibung | die App nur Kopieren und das Teilen-Menü nutzt. Kein Versprechen, dass eine Plattform nie sperrt |
| Nur eine Plattform | „Ein Stapel für alle deine Plattformen.“ | Bild 5, Beschreibung | Text je Plattform gebaut ist |
| Grenzen trotz Bezahlung, erst nach dem Kauf sichtbar | „Mit Abo bis zu 25 Teile am Tag und 150 im Monat.“ | Beschreibung, Abo-Text | die Grenze vor dem Kauf genannt wird |

## Deutsch

**Name, Vorschlag (25):** Etikami: Inserat aus Foto

**Untertitel (28):** Inseratsentwurf aus dem Foto

Bisheriger Untertitel „Second Hand leichter verkaufen“ (30) war allgemeiner; „Vom Foto zum fertigen Inserat“ entfiel wegen W-13 („fertig“). „Entwurf“ sagt, was die App liefert.

**Werbetext (155):** Foto machen, Angaben abhaken, Preis selbst festlegen. Etikami bereitet Entwurf, Text und Foto zum Einfügen vor. Kein Konto, kein Wochenabo, 3 Teile gratis.

**Beschreibung (3778 von 4000):**

Etikami macht aus einem Foto einen Inseratsentwurf für deine gebrauchte Kleidung, Schuhe und Taschen. Du prüfst und bestätigst ihn selbst. Auch Spielzeug und Bücher gehen.

SO GEHT'S
• Foto machen: bis zu drei Fotos (Teil, Etikett, Mängel). Marke, Größe oder Mängel kannst du dazu tippen oder diktieren. Art, Marke, Größe und Zustand liest Etikami, soweit sichtbar, und zeigt, woran.
• Ein Formular von oben nach unten: Fotos, Titel, Text, Angaben, Preis, Versand. Marke, Größe und Zustand wählst du aus; was die App nicht sicher erkennt, steht als „bitte wählen“ da.
• Preis: eine grobe Orientierung als Spanne, dazu mit einem Tipp verkaufte Artikel bei eBay. Den Preis legst du selbst fest, dazu die Preisart (Festpreis, VB, zu verschenken; sie steht nur im Text für Kleinanzeigen).
• Vorschau und Übergabe: Erst eine Vorschau (bei der Plattform kann es anders aussehen), dann liegen Titel und Text zum Kopieren und das Foto zum Sichern oder Teilen bereit. Einstellen tust du selbst in der App deiner Plattform (Vinted, Kleinanzeigen, eBay). Fehlt dort eine Angabe, etwa der Preis, sagt Etikami es dir und erfindet nichts. Vorher siehst du, was nach Gebühren etwa bleibt.
• Danach steht es als „Übergeben, noch nicht online“ im Stapel, online erst auf dein Wort.
• Antworten an Käufer: feste Textbausteine (noch da?, Preis, Versand, Abholung) zum Kopieren. Nur Vorschläge, ohne KI.

FÜR VIELE TEILE
• Stapel: mehrere Teile nacheinander fotografieren, später einstellen. Jede Zeile zeigt Foto, Titel, Preis und Stand; lange drücken öffnet Bearbeiten, Verkauft, Löschen. Eine Arbeitsliste für alle Plattformen.
• Fahrplan je Teil (eingestellt, verkauft, verschickt) und Einnahmen mit Sparziel: Deine eigenen Verkäufe („geschätzt → erzielt“) werden dein Richtwert.
• Angebot prüfen: Vor dem Kauf trägst du verlangten Preis und eigenen Vergleichspreis ein; dann sagt Etikami, ob das Angebot darüber oder darunter liegt.

WAS ETIKAMI NICHT TUT
• Es stellt nichts für dich ein und meldet sich nicht bei deiner Plattform an.
• Es nennt keinen sicheren Preis, nur eine grobe Orientierung.
• Es prüft keine Echtheit. Bei oft gefälschten Marken zeigt die App eine Prüfliste.

GUT ZU WISSEN
• Kein Konto, keine E-Mail-Adresse. Dein Bestand (Teile, Inserate, Preise, Einnahmen) liegt in der App auf deinem iPhone. Ein iPhone-Backup kann ihn enthalten. Löschst du die App, ist er auf dem iPhone weg; vorher kannst du ihn als Tabelle teilen.
• Vor der ersten Auswertung zeigt dir die App, was an wen geht: Deine Fotos und bestimmte Angaben (Sprache, Land, Antworten zu Marktplätzen und Ziel, Text zum Foto) gehen über unseren Vermittler an OpenAI, dazu eine zufällige Gerätekennung gegen Missbrauch. Ohne Zustimmung wird nichts gesendet.
• Nur bei „Verkaufte Artikel ansehen“ geht ein Suchbegriff an eBay, kein Foto.
• Die KI kann sich irren, darum hakst du jede Angabe selbst ab.
• Etikami ist unabhängig und nicht mit Vinted, Kleinanzeigen oder eBay verbunden.

PREMIUM
• Ohne Abo: 3 Teile gratis, ohne Testzeit und ohne Ablaufdatum. Gespeicherte Teile bleiben auch ohne Abo.
• Zwei Preise: jährlich (neue Abonnenten: 7 Tage gratis) oder monatlich. Kein Wochenabo, keine Zusatzkäufe. Preis und Tag der ersten Abbuchung siehst du vor dem Kauf in der App.
• Mit Abo bis zu 25 Teile am Tag und 150 im Monat, in der Testwoche 10 am Tag und 30 insgesamt. Gezählt werden nur gelungene Auswertungen.
• Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf kündigst. Nach den 7 Gratistagen wird der Jahrespreis abgebucht. Kündigen: iPhone-Einstellungen, Abonnements. Zahlung über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/wiederwert/privacy.html

**Stichwörter (96):** kleidung,ausmisten,flohmarkt,gebraucht,kleiderschrank,anzeige,verkaufstext,schuhe,taschen,trödel

Nicht in den Stichwörtern, weil schon in Name und Untertitel: Inserat, Inseratsentwurf, Foto, verkaufen. Bleibt der Name bei
„Etikami“ allein, „inserat“ statt „verkaufstext“ einsetzen (dann 91 Zeichen).

## English

**Name, proposal (25):** Etikami: Photo to Listing

**Subtitle (26):** Listing draft from a photo

**Promotional text (143):** Take a photo, tick the facts, set your own price. Etikami prepares draft, text and photo for pasting. No account, no weekly plan, 3 items free.

**Description (3728 of 4000):**

Etikami turns a photo into a listing draft for your used clothes, shoes and bags. You check and confirm it yourself. Toys, books or household items work too.

HOW IT WORKS
• Take a photo: up to three (item, label, flaws). You can type or dictate brand, size or flaws. Etikami reads item type, brand, size and condition as far as visible and shows what it based them on.
• One form, top to bottom: photos, title, text, facts, price, shipping. You pick brand, size and condition; whatever the app is not sure about shows as "please choose". Flaws stay in the text.
• Price: a rough guide as a range, plus sold items on eBay with one tap. You set the price yourself, plus the price type (fixed, negotiable, free; it appears only in the Kleinanzeigen text).
• Preview and hand-over: First a preview (on the platform it may look different), then title and text to copy and the photo to save or share. You post it yourself in your platform's app (Vinted, Kleinanzeigen or eBay). If the platform needs a detail, such as the price, Etikami tells you and does not make it up. You see roughly what you keep after fees.
• Afterwards the item sits in your stack as "Handed over, not online yet", online only when you say so.
• Replies to buyers: fixed text snippets (still available?, price, shipping, pickup) to copy. Suggestions only, no AI.

FOR MANY ITEMS
• Stack: photograph several items in a row, list them later. Each row shows photo, title, price and status; press and hold to edit, mark as sold or delete. It is your to-do list for all platforms.
• A plan for each item (listed, sold, shipped) and earnings with a savings goal: your own sales ("estimated → received") become your guide.
• Check an offer: before buying, enter the asking price and your own comparison price; Etikami tells you whether the offer is above or below it.

WHAT ETIKAMI DOES NOT DO
• It does not post anything for you and does not sign in to your platform.
• It does not give a reliable price; the guide is rough.
• It does not verify authenticity. For often-faked brands the app shows a checklist.

GOOD TO KNOW
• No account, no email address. Your inventory (items, listings, prices, earnings) lives in the app on your iPhone. An iPhone backup may include it. If you delete the app, it is gone from the iPhone; you can share it as a table before.
• Before the first analysis the app shows you what goes to whom: your photos and certain details (language, country, answers on marketplaces and goal, text with the photo) go through our relay to OpenAI, plus a random device ID against misuse. Without your consent nothing is sent; stack, plan and earnings still work.
• Only "See sold items" sends a search term to eBay, no photo.
• The AI can be wrong, so you tick every fact yourself.
• Etikami is independent and not affiliated with Vinted, Kleinanzeigen or eBay.

PREMIUM
• Without a subscription: 3 items free, no trial period, no expiry. Saved items, listings and plans stay available.
• Two prices: yearly (new subscribers: 7 days free) or monthly (no free trial). No weekly plan, no add-on purchases. The app shows the price and the date of the first charge before you buy.
• With a subscription up to 25 items a day and 150 a month, in the trial week 10 a day and 30 in total. Only successful analyses count.
• The subscription renews automatically unless you cancel at least 24 hours before the end of the period. After the 7 free days the yearly price is charged unless you cancel before. Cancel: iPhone Settings, your name, Subscriptions. Payment is charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/wiederwert/privacy.html

**Keywords (92):** sell clothes,resale,closet,declutter,thrift,preloved,used,shoes,bags,flea market,description

## Abo-Angaben (abgeglichen am 30.11.2026, Preisvorschlag vom 3.12.2026)

### Preis: Vorschlag, Entscheidung im Fragebogen

Regel des Inhabers: 7 Tage Test, Preis etwa der Preis des wichtigsten Konkurrenten minus rund 10 %. Maßgeblich ist eine kleine
deutsche App für Privatverkäufer mit denselben drei Plattformen, Wert-Orientierung und Inseratstext: 4,99 € im Monat, 44,99 € im
Jahr; zwei weitere Apps verlangen im deutschen Store ebenfalls 44,99 € im Jahr. Herleitung, Namen und Quellen:
`docs/branche/wiederwert-marktrunde-2026-12.md`, Abschnitt 3.

| Produkt | Kennung | **Vorschlag** | bisherige Annahme | Gratiszeit | bleibt je Monat (nach 19 % USt. und 15 % Apple) |
| --- | --- | --- | --- | --- | --- |
| Jahresabo | `wiederwert.premium.yearly` | **39,99 € pro Jahr** | 30,99 € pro Jahr | 7 Tage, nur für neue Abonnenten | 2,38 € (bisher 1,84 €) |
| Monatsabo | `wiederwert.premium.monthly` | **4,49 € pro Monat** | 4,99 € pro Monat | keine | 3,21 € (bisher 3,56 €) |

- Gegen die Kosten geprüft (Obergrenze 25 am Tag, 150 im Monat): An der Grenze kosten die Auswertungen 0,86 € im Monat, mit
  drei Fotos je Teil gerechnet 1,50 €. Beim Jahresabo für 39,99 € bleiben dann 1,52 € beziehungsweise 0,88 € im Monat, beim
  Monatsabo 2,35 € beziehungsweise 1,71 €. Ein Test-Nutzer, der nie zahlt, kostet höchstens 17 Cent.
- Die 15 % gelten nur mit Apples Programm für kleine Entwickler. Mit 30 % bleiben vom Jahresabo 1,96 € im Monat; auch das trägt.
- Alternative: Monat bei 4,99 € lassen (gleichauf mit dem Konkurrenten statt darunter).
- **Entschieden 4.12.2026 (Autonomie-Regel, Einspruch des Inhabers bis 8.12.): Jahr 39,99 € mit 7 Tagen Test, Monat 4,99 €**
  (Monat also die Alternative „gleichauf“). Grenze: Abo 25 am Tag und 150 im Monat, Test 10 am Tag; alle drei stehen ehrlich auf
  der Bezahlseite. Umgesetzt in `Recipe.swift` und `APP.md`; App Store Connect steht noch auf 30,99 € und ist auf 39,99 € umzustellen (Apple-Einrichtung).
- Neu 4.12. mittags (Preis-Regel des Inhabers: bis zu 10 % unter dem Marktführer): Monat **7,99 €**, Jahr 39,99 €, Einspruch bis 11.12. Bis dahin bleiben Bezahlseite, Beispielpreise und App Store Connect unverändert; die Umstellung im Store ist das eigene Ja des Inhabers.
- Vorher galt die bisherige Annahme (30,99 € und 4,99 €). Nach der
  Entscheidung: zuerst diese Tabelle, dann App Store Connect, `APP.md`, die Beispielpreise in `Recipe.swift`
  (`sampleYearlyPrice`, `sampleMonthlyPrice`), die Prüfhinweise und die Prüfliste unten. Der Store-Text nennt bewusst keinen Betrag.
- Ob 39,99 € und 4,49 € als Preisstufe für Deutschland wählbar sind, in App Store Connect nachsehen.

### Stand bis 4.12. (bisherige Annahme, überholt)

**Einzige Preisquelle für Etikami** (APP.md, Store-Text und die Beispielpreise in `Recipe.swift` richten sich nach dieser Tabelle).
So in App Store Connect angelegt laut Angabe des Inhaber-Strangs vom 30.11.2026 (beide in 175 Ländern). Gilt als **Annahme, bis
der Inhaber sie in App Store Connect bestätigt**; weicht dort etwas ab, zuerst hier ändern, dann APP.md, Store-Text und Rezept:

| Produkt | Kennung | Preis Deutschland (bisherige Annahme) | Gratiszeit |
| --- | --- | --- | --- |
| Jahresabo | `wiederwert.premium.yearly` | 30,99 € pro Jahr | 7 Tage, nur für neue Abonnenten |
| Monatsabo | `wiederwert.premium.monthly` | 4,99 € pro Monat | keine |

Abgleich mit der App:
- `Sources/Recipe.swift`: beide Kennungen stimmen, `trialDays: 7`, 3 Gratis-Teile (`freeScans: 3`).
- Die Bezahlseite und der Preis-Satz am Ende der Begrüßung enthalten keinen fest eingetragenen Preis. Preis, Zeitraum,
  Gratiszeit und Abbuchungstag kommen zur Laufzeit von Apple. Passt also von selbst zu App Store Connect.
- Nur die Bildschirmfotos aus dem Simulator zeigen Beispielpreise (Zeile „Beispielpreise, nur für Bildschirmfotos“). Dort stand
  29,99 € (Vorgabe des Kerns). Seit 30.11. sind in `Recipe.swift` 30,99 € und 4,99 € als Beispielpreise eingetragen; die
  Bildschirmfotos zeigen das nach dem nächsten Lauf.
- `APP.md` nannte 29,99 € und 6,99 €: auf 30,99 € und 4,99 € berichtigt.
- In der App selbst steht nirgends ein fester Preis (geprüft im Kern, nur gelesen, 30.11.): `PaywallView` baut die Tarife aus den
  von StoreKit geladenen Produkten (`product.displayPrice`, Zeitraum aus dem Abo, Testtage aus `introductoryOffer` und nur bei
  Anspruch auf einen Test, `Purchases.trialDays`), ebenso Kaufknopf, Kleingedrucktes und ersten Abbuchungstag. Das Schild
  „Günstiger pro Monat“ wird aus den geladenen Preisen gerechnet. **Ohne geladenes Produkt** zeigt die Seite keinen Tarif und keinen
  Preis, sondern „Die Abos konnten gerade nicht geladen werden …“ mit „Erneut versuchen“; der Kaufknopf ist dann gesperrt. Die
  Beispielpreise erscheinen nur in Entwicklungs-Bauten mit dem Schalter `-showPaywall YES` (Bildschirmfotos), nie in der App aus
  dem App Store. Der Preis-Satz am Ende der Begrüßung nennt ebenfalls den geladenen Preis, sonst nur die Gratis-Teile.
- Gratis-Teile und Testtage stehen getrennt (Astra 4, Nr. 8): Unterzeile „Ohne Abo erfasst du 3 Teile gratis, ohne Testzeit und
  ohne Ablaufdatum. Mit Abo erfasst du bis zu 25 Teile am Tag.“ (faire Obergrenze, siehe unten); Zeile mit Kalender „Mit Abo: 7 Testtage gratis. Erste Abbuchung am …“
  (Testtage aus dem Apple-Angebot); Zeile mit Geschenk „… auch nach den 3 Gratis-Teilen“. Gleiches im Preis-Satz der Begrüßung.
- Gerechnet: 30,99 € im Jahr sind 2,58 € im Monat, also günstiger als 4,99 €. Das Schild „Günstiger pro Monat“ ist damit wahr.
- Nicht in der App und nicht im Store-Text: Wochenabo, Rabatt, Zeitdruck.
- Faire Obergrenze (vorläufig, Fragebogen 7.12.; Werte nur in `Sources/FairCap.swift`): mit Abo bis zu 25 Auswertungen am Tag und
  150 im Monat, in der Testwoche bis zu 10 am Tag und 30 insgesamt. Gezählt wird nur auf dem iPhone, nur gelungene Auswertungen.
  Kurz vor der Grenze steht im Stapel „Heute noch 5 Auswertungen“; an der Grenze öffnet sich statt der Kamera ein ruhiger Satz
  („Heute sind 25 Teile ausgewertet. Morgen geht es weiter. Bis dahin: Preise festlegen und Teile teilen.“). Stapel, Fahrplan,
  Teilen und Export gehen weiter. Bezahlseite: „bis %d/Tag“ in der Vergleichszeile.

### Abo-Texte für App Store Connect (Vorschlag, Stand 3.12.2026)

Anzeigename und Beschreibung je Abo. Die Beschreibung nennt die Grenze, damit sie niemand erst nach dem Kauf erfährt.

| Feld | Deutsch | English |
| --- | --- | --- |
| Name der Abo-Gruppe | Etikami Premium | Etikami Premium |
| Jahresabo, Anzeigename (22) | Etikami Premium (Jahr) | Etikami Premium (yearly) |
| Jahresabo, Beschreibung (36 / 33) | Bis zu 25 Teile am Tag, 150 im Monat | Up to 25 items a day, 150 a month |
| Monatsabo, Anzeigename (23) | Etikami Premium (Monat) | Etikami Premium (monthly) |
| Monatsabo, Beschreibung (36 / 33) | Bis zu 25 Teile am Tag, 150 im Monat | Up to 25 items a day, 150 a month |
| Einführungsangebot | Jahresabo: 7 Tage gratis, nur neue Abonnenten. Monatsabo: keines | same |

Sätze der Bezahlseite (stehen so in der App, `Resources/de.lproj/Localizable.strings`; hier nur zum Abgleich, nicht ändern):
- Überschrift: „Schneller zum fertigen Inserat“ (`paywall.headline`). **Offen:** „fertig“ passt nicht zu W-13; Vorschlag für den
  nächsten Bau: „Schneller zum geprüften Inserat“.
- Unterzeile: „Ohne Abo erfasst du 3 Teile gratis, ohne Testzeit und ohne Ablaufdatum. Mit Abo erfasst du bis zu 25 Teile am Tag.“
- Vier Zeilen: „Teile erfassen“ (mit „bis 25/Tag“), „Weg zu echten Verkaufspreisen“, „Fertiger Inseratstext“, „Verkaufs-Fahrplan für
  jedes Teil“. **Offen:** Die Monatsgrenze (150) steht auf der Bezahlseite nicht, nur die Tagesgrenze. Im Store-Text steht
  beides; für den nächsten Bau die 150 auch auf die Bezahlseite nehmen.
- Unten: „Ohne Abo bleiben Stapel, Inserate und Verkaufsplan für deine gespeicherten Teile erhalten, auch nach den 3 Gratis-Teilen.“

## Store-Bilder für die neue Oberfläche (Stand 6.12.2026, WW-0030)

Gilt ab Freigabe der neuen Oberfläche; die Tabelle „Plan vom 3.12.2026“ darunter beschreibt die bisherige Oberfläche. Jede
Überschrift hat höchstens sechs Wörter und sagt nur, was das Bild zeigt. Aufnahmen: Die privaten Zeilen `privat-w01` bis
`privat-w06` in `screenshots.txt` (Schalter `-newSurface YES`) zeigen die Bildschirme; sie sind noch nicht für den Store
vorgesehen und die Bilder müssen vor dem Verwenden angesehen werden (Überschrift passt zum Bild? EN nicht abgeschnitten?).

| Nr. | Zeile in `screenshots.txt` | Zeigt | Überschrift DE | Überschrift EN |
| --- | --- | --- | --- | --- |
| 1 | `privat-w01-ergebnis-formular` | Formular: Fotoleiste, Titel, Text, Angaben | Vom Foto zum Inseratsentwurf | From photo to listing draft |
| 2 | `privat-w02-ergebnis-angaben-zeilen` | Auswahlzeilen, „bitte wählen“ | Unsicheres bleibt offen | Unsure stays open |
| 3 | `privat-w03-ergebnis-preis-preisart` | Preisspanne „etwa“, Preisart, eigener Preis | Preis: Spanne, du entscheidest | Price: a range, you decide |
| 4 | `privat-w04-vorschau-inserat` | Vorschau von Titel, Text, Foto | Erst Vorschau, dann Teilen | Preview first, then share |
| 5 | `privat-w05-erfolgsmoment-uebergabe` | „Übergeben, noch nicht online“ | Online erst, wenn du es sagst | Online only when you say so |
| 6 | `privat-w06-stapel-meine-inserate` | Stapel-Zeilen mit Foto, Titel, Preis, Stand | Viele Teile, eine Arbeitsliste | Many items, one to-do list |
| 7 | `5-einnahmen` (Schalter plus `-newSurface YES` prüfen) | Einnahmen, Sparziel | Deine Verkäufe im Blick | Keep track of your sales |

Zweite Zeile (klein): Bild 3 „Den Preis legst du selbst fest.“ / „You set the price yourself.“; Bild 4 „Einstellen tust du selbst in der App
deiner Plattform.“ / „You post it yourself in your platform's app.“; Bild 7 „Beispielzahlen“ / „Sample figures“.
Nicht verwenden: Bild mit „Antworten an Käufer“ als Hauptbild (nur Textbausteine, ohne KI; kein Versprechen von Antworten oder
Verkäufen). Keine Überschrift nennt Betrag, Gewinn, Marke, Plattform oder eine andere App; „Vorschau“ nie als „so sieht es bei der
Plattform aus“ (die Vorschau sagt selbst, dass es dort anders aussehen kann).

Nur mit neuer Oberfläche (fällt bei der alten weg): Satz zu Formular und „bitte wählen“, Preisart, Vorschau, „Übergeben, noch nicht
online“, Stapel-Zeilen mit langem Drücken, Antworten an Käufer, Tippen oder Diktieren („Diktieren“ ist das Mikrofon der Tastatur
des iPhones, nicht eine eigene Funktion), Bilder 1 bis 6 oben.

## Store-Bilder (Plan vom 3.12.2026, bisherige Oberfläche)

Sieben Bilder, Hochformat, ein achtes als Ersatz. Reihenfolge so, dass die ersten drei den Kern zeigen (sie stehen in der Suche
neben dem Namen). Quelle sind die Bildschirmfotos aus `Apps/Wiederwert/screenshots.txt`; „Schalter“ sind die Startargumente der
Zeile. Jede Überschrift hat höchstens sechs Wörter und sagt nur, was auf dem Bild wirklich zu sehen ist.

| Nr. | Zeile in `screenshots.txt` | Schalter | Zeigt | Überschrift DE | Überschrift EN | Antwort auf welches Ärgernis |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `4-ergebnis` | `-shotStage 2 -seedDemo YES -shotScan YES` | Foto, erkanntes Teil, grobe Orientierung, Knopf zu verkauften Artikeln | Vom Foto zum geprüften Entwurf | From photo to checked draft | (Kern) |
| 2 | `4-ergebnis-angaben` | `… -shotScrollTo facts -shotFactsOpen YES` | Angaben zum Abhaken mit dem, woran sie erkannt wurden | Nur was du abhakst, zählt | Only what you tick counts | KI-Texte, die erfinden oder beschönigen |
| 3 | `4-ergebnis-orientierung` | `… -shotOrientation YES -shotScrollTo price` | Spanne mit „etwa“ und Herkunft, Weg zu verkauften Artikeln | Preis: ehrlich nur eine Spanne | Price: honestly just a range | Preisschätzungen, die danebenliegen |
| 4 | `4-ergebnis-inserat` | `… -shotScrollTo listing -shotOwnPrice 30` | Inseratstext, Plattform-Wahl, „Dir bleiben“, Knopf zum Teilen | Text und Foto zum Einfügen | Text and photo, ready to paste | „Einstellen“, das scheitert |
| 5 | `3-start` | `-shotStage 2 -seedDemo YES` | Stapel als Arbeitsliste: „… Teile brauchen dich“, Stände, nächster Schritt | Viele Teile, eine Arbeitsliste | Many items, one to-do list | nur eine Plattform; Verlauf verschwindet |
| 6 | `3-stapel-bei-plattform` | `… -startTab home -shotStackAtPlatform YES` | Abschnitt „In Etikami fertig, bei der Plattform ergänzen“ | Online erst, wenn du es sagst | Online only when you say so | Apps, die „eingestellt“ melden, obwohl nichts online ist |
| 7 | `5-einnahmen` | `… -startTab earnings` | Einnahmen, Sparziel, „geschätzt → erzielt“ | Deine Verkäufe im Blick | Keep track of your sales | (Nutzen nach dem Verkauf) |
| Ersatz | `4-angebot-vergleich` | `… -shotBargain YES -shotAsking 45 -shotCompare 38` | Verlangter Preis gegen eigenen Vergleichspreis, Gegenangebot | Vor dem Kauf: Angebot prüfen | Before you buy: check the offer | (eigene Alleinstellung) |

Zweite Zeile unter der Überschrift (klein, nur wo nötig):
- Bild 1: „Mit grober Preis-Orientierung. Den Preis legst du selbst fest.“ / „With a rough price guide. You set the price yourself.“
- Bild 4: „Einstellen tust du selbst in der App deiner Plattform.“ / „You post it yourself in your platform's app.“
- Bild 5: „Kein Konto. 3 Teile gratis, ohne Testzeit.“ / „No account. 3 items free, no trial needed.“
- Bild 7: „Beispielzahlen“ / „Sample figures“ (klein in einer Ecke, weil die 83 € Beispieldaten sind und kein Versprechen sein dürfen).

Was vor dem Verwenden noch fehlt (ehrlich):
- Alle vorhandenen Fotos in `docs/screenshots/` zeigen den Stand **vor** den Änderungen vom 3.12. (Farben, Knopf-Texte, Satz „Im
  Stapel abgelegt. Noch nicht online.“). Für den Store nur Fotos eines neuen, grünen Baus nehmen und jedes der sieben Bilder
  vorher ansehen: Stimmt die Überschrift noch mit dem, was zu sehen ist?
- Bild 4 heißt „zum Einfügen“ und nicht mehr, solange der Gerätetest (W-12) leer ist.
- Bild 6: am neuen Foto prüfen, dass der Abschnitt ohne Scrollen sichtbar ist; sonst `3-stapel-teil-bei-plattform` nehmen.
- Englische Bilder: Jede der sieben Zeilen hat jetzt eine englische Zeile in `screenshots.txt` (gleiche Schalter plus
  `-AppleLanguages (en) -AppleLocale en_US`): Bild 1 `17a-ergebnis-englisch`, Bild 2 `17b-ergebnis-angaben-englisch`, Bild 3
  `9-ergebnis-orientierung-englisch`, Bild 4 `17c-ergebnis-inserat-englisch`, Bild 5 `9-start-englisch`, Bild 6
  `17d-stapel-bei-plattform-englisch`, Bild 7 `17e-einnahmen-englisch` (Abruf: `[fotos:17,9]`). Das Ersatzbild
  (`4-angebot-vergleich`) hat keine englische Zeile. Aufgenommen sind die Bilder noch nicht; vor dem Verwenden ansehen, ob die
  englischen Texte nicht abgeschnitten sind (Überschriften EN sind länger als DE).

Regeln für die Bilder:
- Keine Überschrift nennt einen Betrag, einen Gewinn oder eine fremde Marke oder Plattform.
- Nicht verwenden: die Bezahlseite (`7-bezahlseite`, zeigt Beispielpreise), die Zustimmung, Bilder mit Tastatur oder Dialog,
  die Grenz-Bilder (`8-grenze-erreicht`, `8-grenze-hinweis`). Die Grenze steht im Text, nicht im Bild.
- Kein Bild und keine Überschrift nennt eine andere App oder vergleicht mit „anderen Apps“.
- Die jetzigen Fotos in `docs/screenshots/` zeigen im Titel noch „Demo:“. Das ist seit 30.11. aus `Resources/DemoItem.json`
  entfernt; für die Store-Bilder die Fotos des nächsten Laufs nehmen.
- In den Fotos stehen die Namen Vinted, Kleinanzeigen und eBay als Auswahl und im Knopf. Das ist eine sachliche Nennung, kein
  Logo. Bild 4 zeigt sie am deutlichsten; falls Apple das beanstandet, Bild 4 durch das Ersatzbild tauschen.
- Das Beispielteil trägt den echten Markennamen „Lindholm Strick“ (Bild 1 bis 4). Siehe „Offene Punkte“.

Werkzeug: Das Repo hat kein Werkzeug, das Store-Bilder mit Rahmen und Überschrift baut (gesucht in `scripts/`, `qa/`,
`.github/workflows/`). Vorhanden ist nur der Schritt davor:
- `scripts/screenshots.sh Wiederwert <Ordner>` macht auf einem Mac-Server die rohen Bildschirmfotos nach `screenshots.txt`. Es läuft
  in der CI bei jedem Push, der die App ändert (Job „App bauen“ in `ci.yml`), oder von Hand über den Ablauf „Bildschirmfotos“
  (`.github/workflows/screenshots.yml`, „Run workflow“).
- Die Fotos in voller Größe liegen danach unter dem Lauf als Download „screenshots“ (PNG). In `docs/screenshots/` liegen nur
  verkleinerte Fassungen (414 × 900 Punkte, JPG), die für den Store zu klein sind.
- Was noch fehlt: (1) Apple verlangt für das große iPhone 1320 × 2868 oder 1290 × 2796 Pixel. `scripts/pick_simulator.sh` nimmt
  das erste verfügbare iPhone; welche Größe dabei herauskommt, ist am Download zu prüfen. (2) `screenshots.sh` startet die App
  zuerst auf Deutsch; die englischen Zeilen in `screenshots.txt` überstimmen die Sprache mit eigenen Startargumenten (noch nicht aufgenommen). (3) Überschrift und Hintergrund müssen noch auf die Fotos gesetzt werden.
  Vorschlag: ein kleines Werkzeug im Test-Strang, das aus dem Download und der Tabelle oben die sieben Bilder je Sprache baut
  (Hintergrund Violett `#5B3DF5`, Überschrift weiß, Foto mit runden Ecken darunter). Nicht in diesem Auftrag gebaut, weil
  `scripts/` hier nicht geändert wird.

## Hinweise für die Apple-Prüfung (App Review Notes)

Zum Einfügen in App Store Connect, Feld „Notizen“ der App-Prüfung. Englisch ist die Fassung für Apple, Deutsch zum Mitlesen.

### English

No account or login is needed.

How to see everything without buying:
1. Start the app and go through the three intro screens (tap "Weiter"/"Continue"; the questions can be skipped).
2. Tap the round camera button "Erfassen"/"Add" in the middle of the tab bar. Before the first photo the app asks for consent to the AI analysis (see below). Tap "Einverstanden, weiter zur Kamera".
3. Take a photo of any piece of clothing, a shoe or a bag, or choose one from the photo library (button at the bottom left of the camera screen). The first 3 items are free; no purchase is needed.
4. The result shows the recognised item, a rough price guide, a button that opens sold items on eBay in an in-app browser, and the listing facts to tick. The large button at the bottom copies the listing text and opens the iOS share sheet with the photo.
5. The other tabs (stack, check an offer, earnings, profile) are free and work without a subscription. Saved items, listings and plans stay usable without a subscription.
6. The paywall appears when adding a fourth item, or at any time under Profile > "Premium freischalten". It can be closed with the X at the top left.

AI consent and data: Photos are analysed by a third-party AI service (OpenAI), reached through our own relay server, which stores nothing. Before the first photo the app shows a consent screen that names the service and what is sent; without consent nothing is transmitted, and consent can be withdrawn under Profile. The consent screen also states separately that tapping "See sold items" sends only a search term to eBay. What is sent: the photo(s) (re-encoded as JPEG, without location data), language and country of the device, the user's answers about marketplaces and selling goal, and optional text the user typed. No name, no account, no saved items or prices. The statement shown in the app is: "No account. The photo is sent for the analysis, not stored by us and not used for training; the AI service may keep requests briefly. Only language, country and your answers on marketplaces and goal go along with the photo".

Third parties: Etikami is independent and has no connection to, integration with or access to Vinted, Kleinanzeigen or eBay. The app does not post anything on these platforms. It prepares title, text and photo for pasting (copy buttons and the standard iOS share sheet); the user posts the listing themselves. If a field the platform requires is missing (price, size for clothing), the app names it and does not invent it; an item counts as online only after the user confirms it. "Sold items" opens a public eBay search page in an in-app browser. The platform names are used only to describe where the user may post. The app states this on the result screen and in the profile.

Prices: The app shows a rough price guide only and says so. The user sets the price. The app makes no promise about sale prices or earnings.

Subscriptions (auto-renewable, one group, two products, no weekly plan, no consumables): wiederwert.premium.yearly, [PRICE AS SET IN APP STORE CONNECT] per year with a 7-day free trial for new subscribers; wiederwert.premium.monthly, [PRICE AS SET IN APP STORE CONNECT] per month, no trial. The paywall shows price, period, trial length, the date of the first charge, "Käufe wiederherstellen" (restore), terms of use and privacy policy. Restore and "Abo verwalten oder kündigen" (manage or cancel) are also under Profile. Premium removes the limit of 3 items; to keep AI costs fair, subscribers can analyse up to 25 items a day and 150 a month (trial week: up to 10 a day, 30 in total). The paywall states this ("up to 25 items a day").

The app does not verify authenticity; for often-faked brands it shows a checklist instead.

### Deutsch

Kein Konto und keine Anmeldung nötig.

So sieht der Prüfer alles ohne Kauf:
1. App starten und die drei Seiten der Begrüßung durchgehen („Weiter“; die Fragen lassen sich überspringen).
2. In der Menüleiste unten in der Mitte den runden Kamera-Knopf „Erfassen“ antippen. Vor dem ersten Foto fragt die App nach der Zustimmung zur KI-Auswertung (siehe unten). „Einverstanden, weiter zur Kamera“ antippen.
3. Ein Kleidungsstück, einen Schuh oder eine Tasche fotografieren oder ein Foto aus der Mediathek wählen (Knopf unten links im Kamerabild). Die ersten 3 Teile sind gratis, ein Kauf ist nicht nötig.
4. Das Ergebnis zeigt das erkannte Teil, eine grobe Preis-Orientierung, einen Knopf, der verkaufte Artikel bei eBay im Browser der App öffnet, und die Angaben zum Abhaken. Der große Knopf unten kopiert den Inseratstext und öffnet das Teilen-Menü von iOS mit dem Foto.
5. Die übrigen Bereiche (Stapel, Angebot prüfen, Einnahmen, Profil) sind gratis und gehen ohne Abo. Gespeicherte Teile, Inserate und Fahrplan bleiben ohne Abo nutzbar.
6. Die Bezahlseite erscheint beim vierten Teil oder jederzeit unter Profil > „Premium freischalten“. Sie lässt sich mit dem X oben links schließen.

Zustimmung zur KI-Auswertung und Daten: Die Fotos wertet ein fremder KI-Dienst (OpenAI) aus, erreicht über unseren eigenen Vermittler, der nichts speichert. Vor dem ersten Foto zeigt die App eine Zustimmungs-Seite mit dem Namen des Dienstes und dem, was gesendet wird. Ohne Zustimmung wird nichts übertragen; die Zustimmung lässt sich im Profil zurücknehmen. Die Zustimmungs-Seite nennt getrennt, dass bei „Verkaufte Artikel ansehen“ nur ein Suchbegriff an eBay geht. Gesendet werden: das Foto oder die Fotos (als JPEG neu gespeichert, ohne Ortsangaben), Sprache und Land des iPhones, die Antworten zu Marktplätzen und Verkaufsziel und ein freiwillig eingetippter Text. Kein Name, kein Konto, keine gespeicherten Teile oder Preise. Der Satz in der App lautet: „Kein Konto. Das Foto wird zur Auswertung übertragen, von uns nicht gespeichert und nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Mit dem Foto gehen nur Sprache, Land und deine Antworten zu Marktplätzen und Ziel mit“.

Fremde Plattformen: Etikami ist unabhängig und hat keine Verbindung, keine Anbindung und keinen Zugang zu Vinted, Kleinanzeigen oder eBay. Die App stellt dort nichts ein. Sie bereitet Titel, Text und Foto zum Einfügen vor (Kopier-Knöpfe und das übliche Teilen-Menü von iOS); einstellen tut der Nutzer selbst. Fehlt eine Pflichtangabe der Plattform (Preis, bei Kleidung die Größe), nennt die App sie und erfindet sie nicht; als online gilt ein Teil erst, wenn der Nutzer das bestätigt. „Verkaufte Artikel ansehen“ öffnet eine öffentliche eBay-Suchseite im Browser der App. Die Namen der Plattformen stehen nur da, um zu sagen, wo der Nutzer einstellen kann. Die App sagt das im Ergebnis und im Profil.

Preise: Die App zeigt nur eine grobe Orientierung und sagt das auch. Den Preis legt der Nutzer fest. Die App verspricht keinen Verkaufspreis und keinen Erlös.

Abos (verlängern sich automatisch, eine Gruppe, zwei Produkte, kein Wochenabo, keine Verbrauchskäufe): wiederwert.premium.yearly, [PREIS WIE IN APP STORE CONNECT] pro Jahr mit 7 Tagen gratis für neue Abonnenten; wiederwert.premium.monthly, [PREIS WIE IN APP STORE CONNECT] pro Monat, ohne Gratiszeit. Die Bezahlseite zeigt Preis, Zeitraum, Länge der Gratiszeit, den Tag der ersten Abbuchung, „Käufe wiederherstellen“, Nutzungsbedingungen und Datenschutz. „Käufe wiederherstellen“ und „Abo verwalten oder kündigen“ stehen auch im Profil. Premium hebt die Grenze von 3 Teilen auf; mit Abo gehen bis zu 25 Teile am Tag und 150 im Monat (Testwoche: bis zu 10 am Tag, 30 insgesamt). Die Bezahlseite nennt das („bis zu 25 Teile am Tag“).

Die App prüft keine Echtheit; bei oft gefälschten Marken zeigt sie stattdessen eine Prüfliste.

### Vor dem Einfügen prüfen
- **Vor Einreichung: Vorschau aus.** `Sources/PreviewPage.swift`: `allowedInSource = false` setzen (die Seite „Vorschau“ im Profil gibt es sonst in Test-Fassungen; der Belegname allein schützt nicht sicher vor Apples Prüfern, Lehre 9.12.). Ausgeschaltete Punkte (z. B. `NewFlow`) bleiben dann für alle aus.
- Die Preise in eckigen Klammern durch die Beträge aus App Store Connect ersetzen (bisherige Annahme 30,99 € und 4,99 €;
  Vorschlag vom 3.12.2026: 39,99 € und 4,49 €, Entscheidung im Fragebogen).
- Die Grenzen (25 am Tag, 150 im Monat, Test 10 und 30) sind vorläufig. Ändert der Inhaber sie, hier, im Store-Text und in
  `Sources/FairCap.swift` gleich ziehen.
- Die Auswertung muss beim Prüfer laufen: OpenAI-Guthaben aufgeladen, Vermittler veröffentlicht. Ohne Auswertung sieht der Prüfer kein Ergebnis und lehnt ab.
- Punkt 6 („Bezahlseite beim vierten Teil“) und „Knopf unten links im Kamerabild“ am iPhone nachsehen und den Wortlaut angleichen.
- Die Knopf-Namen stehen hier auf Deutsch; stellt der Prüfer sein Gerät auf Englisch, heißen sie anders. Vor dem Einfügen die englischen Namen aus der App übernehmen.

## Prüfliste für Niels: Abo am iPhone testen (TestFlight)

Du brauchst: dein iPhone, die App **TestFlight** und darin **Etikami**. In der TestFlight-Fassung kostet ein Kauf kein echtes
Geld, auch wenn ein Preis dasteht. Dauer: zweimal etwa fünf Minuten, mit einem Tag Abstand.

1. **Kaufen.** Öffne Etikami aus TestFlight. Tippe unten rechts in der Leiste auf **Profil**. Unter der grauen Überschrift
   **Abo** tippst du auf **Premium freischalten**. Es öffnet sich die Seite „Schneller zum fertigen Inserat“. Dort muss stehen:
   **Jährlich 30,99 € pro Jahr** mit „7 Tage gratis testen“ und **Monatlich 4,99 € pro Monat** (bisherige Annahme; nach deiner Preis-Entscheidung stehen dort die neuen Beträge). Lass **Jährlich** angehakt und
   tippe unten auf den großen violetten Knopf **7 Tage kostenlos testen**. Es erscheint das Kauf-Fenster von Apple; bestätige mit
   der Seitentaste oder deinem Code. Richtig ist es, wenn in dem Fenster ein Hinweis steht, dass es ein Test-Kauf ist und nichts
   berechnet wird. Steht statt der Preise „Testzugang freischalten (nur TestFlight)“ da: nicht antippen, Bildschirmfoto machen
   und schicken, dann sind die Abos noch nicht bei der App angekommen.
2. **Nachsehen, ob es geklappt hat.** Die Seite schließt sich. Tippe wieder unten rechts auf **Profil**. Unter **Abo** steht jetzt
   **Premium ist aktiv**. Wenn dort weiter „Gratis-Analysen übrig“ steht: App ganz schließen, neu öffnen, noch einmal nachsehen.
3. **Wiederherstellen.** Achtung, dabei gehen die Teile in der App verloren, also nur mit Test-Teilen machen. Lösche Etikami
   vom iPhone (lange auf das App-Symbol drücken, **App entfernen**, **App löschen**). Öffne **TestFlight**, tippe bei Etikami
   auf **Installieren**, dann auf **Öffnen**. Geh die Begrüßung durch, tippe unten rechts auf **Profil** und unter **Abo** auf
   **Käufe wiederherstellen**. Danach muss dort wieder **Premium ist aktiv** stehen.
4. **Ende der Gratiszeit.** In TestFlight läuft die Zeit stark verkürzt: Aus den 7 Tagen und dem Jahr werden ungefähr ein Tag
   oder weniger. Das Datum „Erste Abbuchung am …“ auf der Bezahlseite stimmt deshalb im Test nicht, im echten Store schon.
   Schau am nächsten Tag wieder unter **Profil**: Es muss weiter **Premium ist aktiv** stehen (das Abo hat sich nach der
   Gratiszeit verlängert, ohne echtes Geld).
5. **Kündigen.** Tippe unter **Profil** im Abschnitt **Abo** auf **Abo verwalten oder kündigen**. Es öffnet sich die Abo-Seite von
   Apple. Tippe auf **Etikami**, dann unten auf **Abo kündigen** und bestätige. Falls sich die Seite nicht öffnet: App
   **Einstellungen** des iPhones, ganz oben auf deinen Namen, dann **Abonnements**, dann **Etikami**.
6. **Kontrolle nach dem Ablauf.** Schau einen Tag später noch einmal unter **Profil**. Jetzt muss unter **Abo** wieder
   **Gratis-Analysen übrig** und **Premium freischalten** stehen, und deine Teile im **Stapel** (unten links in der Leiste) müssen
   noch da und zu öffnen sein. Schreib kurz zurück, was bei jedem der sechs Schritte zu sehen war, am besten mit Bildschirmfoto.

## Fassung „nach Freigabe“: Fenster der Börse (NOCH NICHT VERWENDEN)

**Gilt erst, wenn die neue Oberfläche mit dem Fenster der Börse im App Store ist** (`NewSurface.released = true`, `MarketWindow.available`
auch dort) **und** die Tabelle „Gerätetest Übergabe“ in `APP.md` für jede genannte Börse trägt. Bis dahin gelten die Texte oben; sie
beschreiben die App, wie sie im Laden steht. Diese Sätze ersetzen dann die genannten Stellen, sonst ändert sich nichts.

| Stelle | Deutsch | English |
| --- | --- | --- |
| „Vorschau und Übergabe“ / “Preview and hand-over” | • Einstellen: Etikami öffnet das Formular deiner Börse in einem Fenster in der App und trägt Titel, Text, Preis und Fotos ein, soweit die Seite es zulässt. Du prüfst, ergänzt und schickst selbst ab. Oder du kopierst alles und öffnest die App der Börse. | • Listing: Etikami opens your marketplace's form in a window inside the app and fills in title, text, price and photos as far as the page allows. You check, complete and submit it yourself. Or copy everything and open the marketplace's app. |
| „Es stellt nichts für dich ein und meldet sich nicht …“ / “It does not post anything …” | • Es schickt nichts von selbst ab: Einstellen tust immer du. Etikami kennt dein Passwort nicht; du meldest dich auf der Seite der Börse an. | • It never submits anything on its own: you always post it yourself. Etikami does not know your password; you sign in on the marketplace's page. |
| Zusatz unter „Gut zu wissen“ / “Good to know” | • Im Fenster der Börse gehen die eingetragenen Angaben und Fotos direkt an die Börse. Deine Anmeldung bleibt nur auf diesem iPhone und wird mit „Alle Daten löschen“ entfernt. | • In the marketplace window the filled-in details and photos go straight to the marketplace. Your sign-in stays on this iPhone only and is removed with “Delete all data”. |

Vor dem Einsetzen: Zeichen neu zählen (Beschreibung höchstens 4000), die Botschaft „meldet sich nicht bei deiner Plattform an“ in der
Tabelle oben, die Regeln zur Übergabe (W-12) und die Hinweise für die Apple-Prüfung („Fremde Plattformen“ / “Third parties”: Fenster der Börse, Anmeldung
durch den Nutzer, nichts wird von selbst abgeschickt) mitziehen, Datenschutz-Seite um das Fenster ergänzen.

## Erst nach Beleg aufnehmen (Entwurf, noch nicht im Store-Text)

Diese Funktionen werden gerade gebaut. Sie stehen oben bewusst nicht drin. Aufnehmen erst, wenn sie im Sammelzweig sind, die
CI grün ist und ein Bildschirmfoto sie zeigt. Die Sätze sind Vorschläge und werden am fertigen Stand geprüft.

| Funktion | Beleg, der vorliegen muss | Satz DE (Vorschlag) | Satz EN (Vorschlag) |
| --- | --- | --- | --- |
| Ohne Foto eintippen | Bildschirmfoto des Wegs, Test im Repo | Kein Foto zur Hand? Tipp ein, was du verkaufst, und bekomm den Inseratstext zum Abhaken. | No photo at hand? Type what you are selling and get the listing text to tick. |
| Strichcode für Bücher und Medien | Bildschirmfoto, Angabe im Datenblatt, wohin der Code geht | Bücher, Filme und Spiele: Strichcode scannen statt alles abzutippen. | Books, films and games: scan the barcode instead of typing it all. |
| Mehrere Teile auf einem Foto | Bildschirmfoto, Freigabe-Fälle mit mehreren Teilen | Mehrere Teile auf einem Foto: Etikami legt für jedes ein eigenes Inserat an. | Several items in one photo: Etikami creates a separate listing for each. |
| Versand nach Paketgröße | Bildschirmfoto, Quelle und Stand der Portopreise in der App | Versand: Paketgröße wählen und sehen, was der Versand etwa kostet. | Shipping: pick a parcel size and see roughly what shipping costs. |

Dabei beachten: Kommt mit dem Strichcode oder dem Eintippen eine neue Übertragung dazu, zuerst das Datenblatt in `APP.md`,
den A17-Satz und die Prüfhinweise oben anpassen. Portopreise nur mit „etwa“ und Stand nennen (Messlatte Nr. 38).

## Offene Punkte zum Store-Paket

1. Markenname im Beispiel: „Lindholm Strick“ ist eine echte Marke und stünde in drei Store-Bildern. Sicherer ist ein Beispiel ohne
   Markennamen (wie die anderen Beispiel-Teile). Das ändert die Begrüßung und das Beispiel-Ergebnis, darum Entscheidung offen.
2. Englische Store-Bilder: Die Zeilen stehen in `screenshots.txt` (`9-…` und `17a` bis `17e`); es fehlt die Aufnahme, das Ansehen und das Setzen der englischen Überschriften.
3. Zählt „Angebot prüfen“ oder „neu bewerten“ eine der 3 Gratis-Auswertungen? Der Store-Text sagt „3 Teile gratis“. Nach dem
   Code (Stand 30.11.2026, W-14): „Angebot prüfen“ zählt wie ein erfasstes Teil; „neu bewerten“, ein schon gespeichertes
   Ergebnis, ein Beispiel-Ergebnis, ein Fehler (Netz, Guthaben, Dienst) und eine unbrauchbare Antwort zählen nicht. Am iPhone
   nachzählen. Ob „Angebot prüfen“ mitzählen soll, entscheidet der Inhaber; der Store-Text nennt es bisher nicht.
4. Angaben zum Datenschutz in App Store Connect („App-Datenschutz“), gleich wie `Resources/PrivacyInfo.xcprivacy`: Fotos,
   Andere Nutzerinhalte (eingetippter Text, Korrekturen, Rückfrage) und Geräte-ID, alle nur für die App-Funktion, nicht mit der
   Person verknüpft, kein Tracking. Noch in App Store Connect einzutragen.
5. Gebühren der Plattformen (Stand 11/2026 im Kern) vor dem Start noch einmal prüfen, weil „Dir bleiben“ im Store-Bild 4 steht.
6. W-12: Die Tabelle „Gerätetest Übergabe“ in `APP.md` ist noch leer. Bis sie ausgefüllt ist, bleiben die vorsichtigen
   Formulierungen oben stehen.
7. Preis (3.12.2026): Vorschlag 39,99 € im Jahr und 4,49 € im Monat statt 30,99 € und 4,99 €. Entscheidung im Fragebogen; bis
   dahin bleibt alles bei der bisherigen Annahme. Siehe „Abo-Angaben“.
8. Name: Vorschlag „Etikami: Inserat aus Foto“ / „Etikami: Photo to Listing“. Ob der Name frei ist, zeigt erst App Store
   Connect. Bleibt es bei „Etikami“, die Stichwörter wie oben beschrieben anpassen.
9. Bezahlseite: Die Überschrift „Schneller zum fertigen Inserat“ und die Zeile „Fertiger Inseratstext“ sagen „fertig“ (W-13), und
   die Monatsgrenze 150 steht dort nicht. Beides braucht einen Bau, deshalb hier nur vorgemerkt.
10. Im Store-Text steht „Löschst du die App, ist der Bestand auf dem iPhone weg“ und „ein iPhone-Backup kann ihn enthalten“. Eine
    eigene Sicherung der App gibt es nicht, nur die Tabelle zum Teilen. Eine echte Sicherung ist fürs erste Update vorgemerkt
    (Marktrunde, Ärgernis 7).
11. Maße bei Kleidung (Länge, Breite) fragt die App nicht ab; im eBay-Forum ist genau das ein häufiger Vorwurf an KI-Inserate.
    Der Store-Text verspricht deshalb keine Maße. Vorschlag fürs erste Update (Marktrunde, Ärgernis 4).
12. Vor dem Start die Marktrunde wiederholen: Kleinanzeigen rollt seit 17.11.2026 einen eigenen Wert-Scanner mit Anzeige aus dem
    Foto aus. Sobald er bei allen angekommen ist, den Abschnitt „Für viele Teile“ noch weiter nach vorn ziehen.

13. **Fragen an Niels (WW-0030) – entschieden von Niels am 6.12.2026:** a) und b): die Sätze im Store-Text ganz weglassen (umgesetzt);
    c): so lassen (umgesetzt). Ursprüngliche Fragen:
    a) Der Store-Text sagt: „Der KI-Dienst nutzt Anfragen nach seinen Bedingungen nicht zum Training, kann sie aber kurz vorhalten.“
       Das entspricht dem Wortlaut in der App (`core.settings.privacy.body.new`). Darf diese Aussage im Store stehen, oder soll sie
       dort ganz entfallen (auf OpenAIs Bedingungen verweisen)? Der ältere Satz „von uns nicht zum Training verwendet“ (A17,
       `q.welcome.b3`) steht in der App und in den Prüfhinweisen weiter; er ist nicht mehr im Store-Text.
    b) Ist „Von uns wird nichts gespeichert / von uns keine Kopie“ rechtlich so zu sagen, solange Cloudflare den Vermittler betreibt
       und eine zufällige Gerätekennung mitgeht? Die Kennung nennt der Store-Text jetzt ausdrücklich.
    c) Reicht „ein iPhone-Backup kann ihn enthalten“, oder soll die Datenschutz-Seite (`privacy.html`) es ausführlicher sagen?
    d) Die Angaben zur Kategorie bei Kleinanzeigen und Vinted (WW-0011) stehen bewusst nicht im Store-Text, weil die Pfade nicht an
       den echten Seiten geprüft sind.
