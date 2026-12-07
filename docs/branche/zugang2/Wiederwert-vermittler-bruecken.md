# Wiederwert: Brückentechnik der Vermittler-Apps (Crossposter), DE und international

Stand: 7.12.2026. Nur gelesen und ausgewertet, im Repo wurde nichts geändert, kein Konto angelegt, nichts gekauft. Das ist eine Einordnung und keine Rechtsberatung.

**Vergleichsrahmen (Wunsch des Inhabers):** Hier werden **nur Vermittler** verglichen, also Apps und Werkzeuge, die Inserate für mehrere Börsen vorbereiten und weiterreichen. Die Börsen selbst (Kleinanzeigen-KI, eBay „Kamera zuerst“) sind kein Vergleichsgegenstand. Sie tauchen nur auf, wenn es um ihre Schnittstellen und Partnerprogramme geht.

**Grundlage, nicht wiederholt:** `gesamtvergleich.md` [GV], `technik-uebergabe.md` [TU], `erstellen-uebergeben.md` [EU], `recherche-teil2.md` [R2], `vertiefung.md` [R3], `clasify-recht.md` [R4] (alle im selben Ordner). Was dort zu clasify, Kleidio, Listed AI, FlipFast, Vendly, VintSnap, PreLoved, YapLens, Vintly, Vendoo, List Perfectly, Crosslist, SellRaze, FLUF, Nifty, Closo, Flyp, Hero und 3Dsellers steht, wird hier nur in der Tabelle kurz aufgegriffen und wo nötig berichtigt.

**Neu in dieser Runde:**
- 8 Videos über Gemini (X1–X8, Rohantworten in `plattformen/v5/`).
- 30 App-Store-Einträge über die Apple-Suchschnittstelle (US, DE, AT, CH), Rohdaten in `plattformen/vb/`.
- Etwa 45 Websuchen.

**Kennzeichnung:**
- **[belegt]** = Primärquelle: Anbieterseite, Store-Text, Doku der Börse oder Video mit Zeitstempel.
- **[Suchauszug]** = Wortlaut aus der Websuche, Seite selbst nicht abrufbar.
- **[vermutet]** = Schluss aus Indizien oder aus Werbeaussagen eines Wettbewerbers.

Gemini beschreibt die Videos. Ein Mensch hat sie nicht nachgeprüft.

**Grenzen:**
- Direkt abrufbar waren nur `itunes.apple.com`/`apps.apple.com` und `github.com`.
- Diese Seiten waren gesperrt („403“ oder „ENOTFOUND“): crosslist.com, listperfectly.com, vendoo.co, oneshop.com, nifty.ai, primelister.com, developers.facebook.com, partnerapi.depop.com, vinted.co.uk, help.ricardo.ch, chromewebstore.google.com, youtube.com, reddit.com, friptadium.com und alle Börsen. Von dort gibt es nur Suchauszüge.
- **Gesucht und nicht gefunden:** Zu **ListingBott, Reeva und Selleo** gibt es keinen Treffer, weder im Store noch im Web. Zu **„Plentymarkets/Afterbuy/magnalister/Hood/brickfox → Kleinanzeigen“** gibt es keine Anbindung (siehe 2.4).

---

## 0. Kurzfazit

1. **Weltweit nutzen die Vermittler vier Brücken. Offiziell ist davon fast nur eine, die eBay-API.** Für den Rest wird die Börsen-Webseite im Browser des Nutzers ausgefüllt. Am häufigsten füllt eine Chrome-Erweiterung aus und der Mensch klickt. Seltener postet eine Erweiterung oder ein Server selbst [belegt, Videos X1–X7].
2. **Echte Partnerschaften mit Börsen gibt es nur dort, wo die Börse ein Programm aufgelegt hat:**
   - eBay (Selbstbedienung, für jeden)
   - Etsy (Prüfung von Hand)
   - Depop (nur auf Einladung, Vendoo seit 7/2026)
   - Mercari (Vendoo, Weg unklar)
   - Ricardo (Partner-ID nach „kommerziellem Potenzial“)
   - Vinted (nur ausgewählte Pro-Händler)
   - Facebook (nur für Börsen, nicht für Vermittler)
3. **Für Kleinanzeigen, willhaben und tutti hat kein einziger Vermittler eine belegte Schnittstelle.** clasify verlangt für seine Shopify-App ausdrücklich **Kleinanzeigen PRO** [belegt, Suchauszug Shopify-Store] und spricht nur von „abgestimmt“. Alle anderen füllen Webformulare aus oder lassen kopieren.
4. **Auf dem iPhone gibt es neue Brücken, die frühere Runden nicht gefunden hatten:**
   - eine **eigene Tastatur mit Feld-Knöpfen** (Marketplace Manager, für Facebook, Kijiji, Craigslist, OfferUp)
   - ein **Safari-Seitenfeld zum Kopieren** (Ziplist Bridge)
   - **ausgefüllte Börsenformulare im App-eigenen Browser** (Underpriced AI, GradeThread)
   - **Vinted-Entwürfe über einen Login in der App** (SnapBot für Vinted, DE)

   Alles belegt mit Store-Text bzw. Video. **[TU]/[EU] sind damit zu berichtigen.**
5. **Ein neues Muster: Das Handy steuert, eine Chrome-Erweiterung am Computer führt aus.** Beispiele sind FillSell (FR, mit Leboncoin), Flip Press und Dropstitch. Es spart dem Anbieter den Server mit Passwörtern, verlangt aber einen eingeschalteten Computer [belegt, Store-Texte].
6. **Facebook Marketplace:** Für Privatverkäufer gibt es keine API. Das EU-Partnerprogramm von Meta steht nur **Kleinanzeigen-Börsen** offen (eBay, Catawiki, Vendora, Tradera, Jofogas) [belegt, Suchauszüge Meta/heise]. Alle Vermittler (Vendoo, List Perfectly, PrimeLister, Kleinanzeigen-Enhanced, Crosslisty) füllen das Facebook-Formular per Chrome-Erweiterung aus, der Mensch klickt [belegt X2, X4, X5]. In DACH lohnt sich das für Wiederwert kaum. Ein Nebeneffekt: eBay-Angebote können über die eBay-Meta-Partnerschaft auf Facebook in Deutschland erscheinen [belegt 2025, Stand 2026 offen].
7. **Belastbar für private Verkäufer in DACH sind nur:**
   - die eBay-API (ob Privatkonten dürfen, ist weiter zu klären)
   - alle Wege, bei denen der Mensch selbst einfügt (Kopieren, geführtes Einfügen, Album, Tastatur, Safari-Seitenfeld)
8. **Zielbild des Inhabers ([f]):**
   - **eBay.de vollautomatisch:** technisch ja. Nach dem eBay.de-Grundsatz id=4710 können aber „nur gewerbliche Verkäufer … von Drittanbieter-Tools und APIs profitieren“ (zwei Suchauszüge). Vor dem Bauen mit einem privaten Testkonto prüfen und eBay schriftlich fragen.
   - **willhaben automatisch:** für Privatleute nicht realistisch. Es gibt nur eine kostenpflichtige Händler-Schnittstelle, individuell über das Marktplatz-Team. Halbautomatisch per Safari-Ausfüller oder Tastatur ist möglich.
   - **Ricardo:** nur mit Partnervertrag.
   - **Vinted:** nein.
9. **Kleinanzeigen ([g]):**
   - Kein Vermittler hat eine offizielle Schnittstelle. Der Feed ist nur fürs Werbegeschäft, PRO-Pakete enthalten keine API.
   - clasify knüpft die Automatik an PRO.
   - **Unser bester Weg:** Album + Wiederwert-Tastatur, zusammen mit der Kleinanzeigen-KI (~10–12 Tipper, AGB grün). Vorher 5-Minuten-Gerätetests für Universal Link und Teilen-Erweiterung.

---

## (a) Tabelle Vermittler × Merkmale

Abkürzungen für die Brücke:
- **API** = offizielle Schnittstelle der Börse mit Kontofreigabe
- **Erw-F** = Chrome-Erweiterung füllt das Formular aus, der Mensch klickt „Veröffentlichen“
- **Erw-A** = Erweiterung postet selbst im Hintergrund
- **Srv** = Server oder Cloud-Browser postet mit gespeicherter Sitzung oder Passwort
- **WebV** = Börsenseite im App-eigenen Browser, die App füllt aus
- **H→PC** = Handy steuert, Erweiterung am Computer führt aus
- **Saf** = Safari-Erweiterung auf dem iPhone
- **Tast** = eigene Tastatur
- **Kop** = Kopieren und Börse öffnen

Tipper/Klicks gelten je Artikel und Börse ab dem fertigen Entwurf.

### A.1 Neu in dieser Runde (international)

| Vermittler (Herkunft) | Plattform | Stapel | Börsen | Brücke je Börse | Klicks / Zeit | Preis | Nutzer / Bewertung | Hauptklagen | Rechtsgrundlage | Belege |
|---|---|---|---|---|---|---|---|---|---|---|
| **OneShop** (US, Inventory Systems) | iOS, Web | ja (Relisting im Zeitplan) | eBay, Poshmark, Depop, Mercari; nur US/CA | eBay API [vermutet]; Rest **Srv** (Automatik „auf dem Handy“, Poshmark-Sharing) [vermutet] | k. A. | 45 $/Monat, ein Tarif [Suchauszug] | iOS **3,3 ★ (472)** [belegt] | „overpriced, buggy app that never works“ (App-Store-Zitat bei Nifty) [Suchauszug, Quelle Wettbewerber] | keine Partnerschaft belegt | [OS1][OS2][AS] |
| **PrimeLister** (UK, ByteBlast Digital) | Chrome-Erw., seit 2024 iOS-App „Poshmark Bot“ | **ja**: v1.0.33 „Post to Poshmark in batches right from your phone … Cross-listing now starts automatically when a phone batch finishes“ [belegt] | Poshmark, Mercari, eBay, Etsy, Depop, Facebook (US/CA/AU) | Poshmark **Srv/Bot** (Auto-Share, Relist, Offers) [belegt]; Facebook **Erw-F** [belegt X5]; eBay [vermutet API] | Facebook: **13 Klicks**, 26 s für 1 Artikel (X5 00:11–00:37) | Erw. gratis, Abo [Suchauszug] | iOS **4,9 ★ (2.433)**; Chrome 4,7 ★, ca. 8.000 Nutzer [belegt/Suchauszug] | Wettbewerber: „no mobile app“ (veraltet) | keine; Poshmark-Bots verstoßen nach mehreren Quellen gegen Poshmark-Regeln, Sperren selten berichtet [Suchauszug] | [PL1][X5][AS] |
| **Sidekick Tools / „Posh Sidekick“** (US, M. Chierchio, gleicher Entwickler wie die verschwundene „Crosslisting“-App) | iOS | – | Poshmark (Automatik), neu eBay | **Srv**: „Link your closet. Turn on your service“ [belegt] | – | 7 Tage gratis | **4,7 ★ (2.410)** [belegt] | – | keine | [AS] |
| **Lista** (US) | iOS (ab iOS 26) | k. A. | eBay, Mercari, Poshmark, Depop, Grailed | „post … instantly. No copy-paste“ → **Srv/WebV** [vermutet]; Versionshinweise „fixes to several marketplaces“ deuten auf Automatik, die oft bricht | k. A. | Abo | **4,6 ★ (165)** | – | keine | [AS] |
| **VendorSnap** (US, RJ Provisions) | iOS | ja (Regal-Scan, Import) | eBay, Etsy, Facebook, Vinted, Depop | eBay/Etsy **API** („update in place“) [belegt]; Facebook/Vinted „in one tap“, Depop mit Kategorie, Größe, Versand → **Srv/WebV** [vermutet]; Notiz „Facebook, Vinted, Depop and Poshmark can list an item your phone hasn't loaded yet“ deutet auf **Server** | 1 Tipper (Werbetext) | Abo | **4,9 ★ (74)** | – | eBay/Etsy-API; für Facebook/Vinted keine | [AS] |
| **Flip Press** (US) | iOS + Chrome-Erw. | ja (Zeitplan) | eBay, Mercari, Poshmark, Etsy, Depop; Facebook nur am Computer | eBay/Etsy **API** [vermutet]; „Mercari, Poshmark and Depop connect through the free FlipPress Chrome extension on a computer … list, delist … with the computer off“ → **H→PC + Srv** [belegt Wortlaut]; Facebook **Erw-F** am Computer [belegt] | k. A.; KI-„Mitarbeiterin“ Kelly wartet auf „Approve“ | 7 Tage gratis | 4,8 ★ (4) | – | keine | [AS] |
| **GradeThread** (US) | iOS | „Bulk … cross-list and AI fill for many items“ [belegt] | eBay + „other marketplaces“ | eBay **API** („Connect eBay once … Sync runs both ways“); „For marketplaces with no seller API it opens their own site **in the app, signed in as you**“ → **WebV** [belegt Wortlaut] | k. A. | Abo | neu, 0 Bewertungen | – | eBay-API | [AS] |
| **Underpriced AI** (US) | iOS-App (ab v2.4.0), Chrome/Edge-Erw., Firefox Android | nein (Einzelartikel) | eBay, Bonanza, Discogs direkt; Poshmark, Mercari, Facebook, Depop, Vinted, OfferUp, Craigslist, Etsy u. a. | eBay (auch **eBay.de**), Bonanza **API** [belegt Hilfe]; iPhone: „Börsenformular öffnet sich in der App“, Felder und Fotos gefüllt → **WebV** [belegt X3 00:46–01:02]; Computer **Erw-F**; Handy-Browser „paste kit“ (**Kop**) | 4–5 Klicks mit App/Erw. (X3 00:38–01:07); 10+ beim Kopieren | ab 5 $/Monat | k. A. | – | Sprecher: „eBay lets us publish for you. Poshmark, Mercari and Facebook don't let apps post“ (X3 00:14–00:18) | [UP1][X3] |
| **CrossFlip** (US) | iOS | „Bulk list“ [belegt] | „supported platforms“; Versionshinweis „Vinted fixes, Mercari fixes“ | [vermutet Srv/WebV] | k. A. | Abo | 4,9 ★ (16) | – | keine | [AS] |
| **Secnd** (CA) | iOS, auf Deutsch | „Massen-Inserate“ [belegt] | nicht genannt | „Sichere Marktplatz-Verbindungen“ [belegt], Technik offen | „mit einem Tipp“ | Abo | US 4,2 ★ (31) | – | keine | [AS] |
| **Ziplist Bridge** (US) | **Safari-Erweiterung auf dem iPhone** | – | Facebook Marketplace, Craigslist, Poshmark | **Saf**: „open the site in Safari and the Bridge panel appears with your draft alongside the form. Tap [copy] next to any field … Ziplist Bridge never fills forms behind your back and never submits anything“ [belegt]; Fotos über das Album | ca. 1 Tipper je Feld | gratis + Konto | neu | – | bewusst keine Automatik | [AS] |
| **Ivy Crosslisting** (US) | **Safari-Erweiterung** (iPhone laut Gerätedaten), Chrome-Erw. | – | Facebook, OfferUp, Craigslist | „Safari Extension that makes it easy to publish listings“ → **Saf/Erw-F** [belegt Store, Funktionsweise vermutet] | k. A. | k. A. | iOS 3,5 ★ (2); Chrome „5 of 52“ (niedrig) [Suchauszug] | schwache Bewertungen | keine | [AS][IV1] |
| **Marketplace Manager** (US) | iOS | – | Facebook, Kijiji, Craigslist, OfferUp | **Tast**: „Custom keyboard with field buttons: Title, Price, Description, Tags … Tap buttons to paste into marketplace form fields — no more copy-paste and app switching“; Fotos wählt der Nutzer in der Börsen-App; „All data stored locally“ [belegt] | 1 Tipper je Feld, kein App-Wechsel | k. A. | 0 Bewertungen | – | keine Automatik | [AS] |
| **Crosslisty** (?) | Erweiterung im Browser | 1 Artikel → alle Börsen | eBay, Poshmark, Mercari, Depop, Etsy, Vinted, Facebook | **Erw-F**: „Each form opens with your details filled in … You press post. Nothing is ever posted for you … No marketplace passwords“ (X8 00:24–00:53) | 1 Klick je Börse + Prüfen | k. A. | k. A. | – | keine, wirbt mit „Mensch klickt“ | [X8] |
| **FlowLister** (US) | Chrome-Erw. | – | eBay → Depop u. a. | eBay **API**; Depop **Erw-A** im eingeloggten Browser, Verkaufsprüfung höchstens alle 12 h, nur bei offenem Chrome; **Depop-API beantragt 11/2026, wartet** [Suchauszug, Anbieterseite] | – | – | – | – | gibt selbst zu, dass Crosslisting gegen die AGB von Poshmark, Mercari, Depop und Vinted verstößt [Suchauszug] | [FL1] |
| **ExportYourStore** (UK, Threecolts) | Web, iOS | ja (hunderte auf einmal) | Shop → Marktplätze, auch Depop, Vinted [Suchauszug] | API, wo vorhanden [vermutet]; für Händler mit Shop | – | Abo | – | – | Händler-Werkzeug | [AS] |

### A.2 Neu in dieser Runde (Europa, DACH-nah)

| Vermittler (Herkunft) | Plattform | Stapel | Börsen | Brücke je Börse | Klicks / Zeit | Preis | Nutzer / Bewertung | Rechtsgrundlage | Belege |
|---|---|---|---|---|---|---|---|---|---|
| **FillSell** (FR) | iOS + Chrome-Erw. am Computer; Option „Cloud“ | ja (Relisting im Zeitplan) | Vinted, eBay, Depop; in FR auch Leboncoin, Beebs | **H→PC**: „A free Chrome extension, installed once on your computer, is what acts on the marketplaces — inside the accounts you are already signed in to, never with your passwords.“ Ohne Cloud: „publishing … need Chrome open on a computer“. **FillSell Cloud (nur FR)**: „runs them for you in a browser reserved for you, hosted in Europe, with a French IP address dedicated to your account“ → **Srv** [belegt] | k. A. | gratis mit Kontingent, Premium/Pro/Business | neu | „not affiliated with Vinted, eBay, Depop, Leboncoin or Beebs“ [belegt]; Leboncoin erlaubt laut FR-Vergleichen kein automatisches Crosslisting [Suchauszug] | [AS][FR1] |
| **Ruit** (ES) | iOS (auch Deutsch), Chrome-Erw. | Inventar | Vinted, eBay, Shopify, WooCommerce, PrestaShop | eBay/Shop **API** [vermutet]; Vinted **Erw-A**: „only works while Chrome is open, you are signed in and the extension is active“ [Suchauszug Chrome-Store] | – | – | 5 ★ (5) | keine | [AS][RU1] |
| **Dropstitch** (NL) | iOS (nur Erfassen) + Desktop | Fotos hintereinander, AR-Maße | „finish crosslisting on desktop“ | **H→PC** (Erfassen am Handy, Veröffentlichen am Computer) [belegt] | – | – | neu | – | [AS] |
| **SnapBot für Vinted** (RO?, D. Culda) | iOS, Deutsch | **ja**: „Füge einen ganzen Stapel Fotos hinzu: SnapBot erkennt, welche Bilder zu welchem Artikel gehören“ [belegt] | nur Vinted | **WebV/Login in der App**: „speichert sie als **Entwurf in deinem eigenen Vinted-Konto** … Du meldest dich in der App bei Vinted an. Deine Zugangsdaten bleiben auf deinem iPhone“; dazu Preis-Automatik und Antworten „mit eingebauten Tageslimits“ [belegt] | Entwurf ohne Tipper, Veröffentlichen in Vinted | Starter/Pro/Business | neu (11/2026) | keine; Vinted-AGB verbieten Bots (siehe c) | [AS] |
| **VintBay**, **AI Listing Assistant** (DE-Store) | iOS | VintBay 5 Fotos/Artikel | Vinted | **Kop** („Text kopieren und selbst … veröffentlichen“; „Nach Vinted kopieren“) [belegt] | wie von Hand | Abo | 4,7 ★ (3) / 4,8 ★ (15) | – | [AS] |
| **Dotb, Clemz, VintedCRM, Vault, Vintex** (FR/EU) | Chrome-Erw. | Relisting/Automatik | Vinted (Vault auch Facebook, Vestiaire) | **Erw-A**: VintedCRM „applique des délais aléatoires … pour imiter un comportement humain“; Dotb „not affiliated with … Vinted“ [Suchauszug] | – | VintedCRM 6,99 €/Monat | Clemz „10.000+“ (Eigenangabe) | keine; Tarnung gegen Bot-Erkennung | [VB1] |
| **FlowDino** (FR) | Web + Chrome-Erw., Shopify-App | ja | Vinted, Leboncoin, eBay, Etsy, Vestiaire | **Erw-A** [Suchauszug] | – | gratis bis 50 Artikel | 342 Nutzer, 5,0 ★ (6) [Suchauszug] | „aucun outil ne crossliste Vinted + Leboncoin de façon officielle“ [Suchauszug] | [FR1] |
| **Kleinanzeigen-Enhanced** (DE, Dresden, Vorläufer von clasify) | Chrome-Erw. | nein (einzeln aus Vorlagenliste) | **von Kleinanzeigen nach** Facebook, Shpock, markt.de, Quoka, **willhaben**, eBay | Alle außer eBay **Erw-F**: Tab öffnet z. B. `facebook.com/marketplace/create/item`, `willhaben.at/…`, Felder füllen sich (X4 00:51–02:42); **eBay API** („zu eBay geleitet, um unsere Berechtigungen zu akzeptieren“, X4 03:18–03:27) | 1–3 Klicks + Kategorie von Hand; eBay 8–10 (X4) | ab 4,99 €/Monat; „private Jahreslizenzen“ [Suchauszug mydealz] | k. A. | „in direktem Kontakt mit Kleinanzeigen“ [R4] | [X4][R4] |
| **„Kleinanzeigen Tool“** (DE) | Chrome-Erw., gratis | Neu-Einstellen | Kleinanzeigen → Vinted, eBay | Erw-F; ein Nutzer: Vinted „funktioniert nicht“ [Suchauszug mydealz] | – | gratis | – | – | [KT1] |
| **clasify Shopify-App** (DE) | Shopify | ja (Sync alle 6/12/24 h) | Kleinanzeigen, Flinkanzeigen | **Srv**; „Requires a Kleinanzeigen PRO or real estate package“; „clasify is not a Kleinanzeigen product“ [belegt Suchauszug Store] | – | 69,90–229,90 $/Monat | keine Bewertungen | nur PRO (gewerblich) | [CS1] |

### A.3 Schon bekannte Vermittler (Kurzfassung mit Ergänzungen)

| Vermittler | Brücke (Stand 12/2026) | Neu belegt in dieser Runde |
|---|---|---|
| **Vendoo** (US) | eBay/Etsy API; **Depop API seit 21.7.2026** („official Depop API integration … without the browser extension“, Nutzer muss neu verbinden) [Suchauszug Vendoo-Blog]; Mercari „direct API“ seit 4/2026 [Suchauszug]; Facebook, Poshmark u. a. **Erw-F** | Facebook: „List On Facebook“ → neuer Tab, „Vendoo Copy and Paste in progress…“, Mensch klickt „Publish“, danach URL von Hand zurück in Vendoo (X2 01:38–02:28, Stand 2021). iOS **4,5 ★ (2.965)**. Chrome-Erw. v3 ca. 3,6 ★ [Suchauszug] |
| **List Perfectly** (US) | **Erw-F** auf allen Börsen, auch Vinted (Beta) | Vinted: 3 Artikel → 3 Tabs `vinted.com/items/new`, Fotos, Titel, Text und Preis gefüllt in ca. 12 s; Kategorie, Marke, Größe, Zustand und Paketgröße von Hand, **7 Klicks je Artikel** (X1 00:25–00:55, Stand 2024). LP wirbt damit, Vinted-konform zu sein, weil der Mensch klickt [Suchauszug] |
| **Crosslist** (UK/US) | eBay API; Vinted **Erw-A** über Tabs | Stapel: **12 Artikel eBay → Vinted mit 4 Klicks in ca. 2 Min.**, Fehler „The value is required“ für Größe, Farbe, Zustand; Sprecher: „I don't know how it does it with Vinted“ (X7 06:50–11:39, Stand 12/2024). Seit 2026: Vinted für Neukunden eingestellt, 24-h-Sperren bei Bestandskunden [Suchauszug]. iOS **4,7 ★ (603)** |
| **Nifty, Closo, Flyp, SellRaze, FLUF, Hero, 3Dsellers** | wie [EU]/[GV]: eBay API, sonst Erw/Srv | SellRaze iOS 4,7 ★ (244) [AS] |
| **clasify-App** (DE) | Kleinanzeigen/Flinkanzeigen **Srv** mit gespeicherten Zugangsdaten; willhaben/Vinted „experimentell“ | Shopify-Fassung verlangt PRO [CS1] |
| **Kleidio** (DE) | **Erw-F** am Computer, Mensch klickt | nichts Neues gefunden |
| **Listed AI, FlipFast, Vendly, VintSnap, PreLoved, YapLens, Vintly** | **Kop** (VintSnap: geführtes Einfügen) | Bewertungen DE: Listed AI 4,6 ★ (42), Vendly 4,6 ★ (11), PreLoved 4,2 ★ (5), Vintly 5 ★ (14) [AS] |

**Berichtigung früherer Runden:**
- [EU] T6 und [TU] 3.2 sagen „Safari-Erweiterung für iOS bei keinem Anbieter gefunden“. Inzwischen gibt es zwei: **Ziplist Bridge** (Kopier-Seitenfeld) und **Ivy Crosslisting** (Facebook, OfferUp, Craigslist).
- [EU] T12 sagt „eigene Tastatur hat noch niemand gebaut“. Inzwischen gibt es eine: **Marketplace Manager** (Tastatur mit Feld-Knöpfen).
- Beide Gegenbeispiele kommen aus den USA, sind ganz neu und haben kaum Bewertungen. Für Kleinanzeigen, Vinted und willhaben gibt es weiter keine [belegt: Store-Suche DE ohne Treffer].

---

## (b) Brücken-Matrix Börse × Technik

Die Ampel bewertet die **Belastbarkeit für einen Vermittler mit privaten Nutzern**, also AGB, Kontorisiko und Stabilität zusammen:
- 🟢 offiziell oder regelkonform
- 🟡 verbreitet, aber ohne Erlaubnis oder wackelig
- 🔴 vertragswidrig, Sperren berichtet
- ⚪ gibt es nicht oder nur für Händler

| Börse | 1 Offizielle API / Partner | 2 Erw-F (Mensch klickt) | 3 Erw-A / Srv (postet selbst) | 4 WebV in der App | 5 H→PC | 6 iPhone ohne Automatik (Saf-Kopierfeld, Tastatur, Kop) |
|---|---|---|---|---|---|---|
| **eBay (.de/.at)** | 🟢 Developer Program, Selbstbedienung. **Nutzer:** Vendoo, Crosslist, Nifty, Closo, SellRaze, 3Dsellers, Underpriced AI (eBay.de belegt), Kleinanzeigen-Enhanced, GradeThread, VendorSnap, FLUF. 🟡 Offen bleibt, ob Privatkonten in DE dürfen [TU] | 🟢 überflüssig | 🔴 verboten, die Nutzervereinbarung erlaubt Automatik nur über die API [R1] | 🟡 | – | 🟢 |
| **Kleinanzeigen** | ⚪ nur Werbe-/Produkt-Feeds (XML/TSV, „API: TBD“) für Werbekunden [belegt Suchauszug]. Kein Partnerprogramm gefunden | 🟡 Kleinanzeigen-Enhanced, Kleidio, „Kleinanzeigen Tool“ (nur Computer). Kein Fall von Sperren gefunden | 🔴/🟡 clasify (Srv, **nur PRO**, „abgestimmt“ ohne Vertrag); kleinanzeigen-bot (README: „could violate the terms“) | 🟡 kein Anbieter gefunden | – | 🟢 Listed AI, FlipFast, Vendly (Kop). **Tastatur oder Safari-Feld: niemand** |
| **Vinted** | ⚪ Vinted Pro Integrations: nur Allowlist, „Only selected Pro sellers may apply“, Einrichtung 4–6 Wochen, eher großer Bestand oder Luxus [belegt Suchauszug Vinted/JDN] | 🟡 List Perfectly (Beta), Crosslisty, Kleidio. Laut Crosslist-Lesart der AGB vom 8.10.2026 nicht erlaubt [Suchauszug, Lesart umstritten] | 🔴 Crosslist (für Neukunden eingestellt, 24-h-Sperren), Ruit, Dotb, VintedCRM (mit „zufälligen Pausen“ zur Tarnung), FlowDino, FillSell | 🔴/🟡 SnapBot für Vinted (Login in der App, Entwürfe), Underpriced AI, VendorSnap [vermutet] | 🔴/🟡 FillSell | 🟢 VintSnap (geführtes Einfügen), PreLoved, VintBay, AI Listing Assistant (Kop) |
| **willhaben** | ⚪ nur Branchen-Schnittstellen (landwirt.com, Makler) [R4] | 🟡 Kleinanzeigen-Enhanced (X4 02:28) | 🟡 clasify „experimentell“ | – | – | 🟢 Kop |
| **Ricardo** | 🟡→🟢 Partner-API mit **Partnership-ID** (Header `Ricardo-Username`) [belegt Suchauszug Hilfe]; neuere „Shops API“ mit OAuth über Händler-Connector Zunapro [Suchauszug]. **Kein Vermittler für Privatleute gefunden** | – | – | – | – | 🟢 Kop |
| **tutti / anibis** | ⚪ nichts gefunden, nur Scraper [Suchauszug Apify] | – | – | – | – | 🟢 Kop |
| **Facebook Marketplace** | ⚪ für Vermittler: Partner Item/Seller API nur für **Kleinanzeigen-Börsen** (EU-Programm) bzw. Commerce-Partner [belegt Suchauszug Meta] | 🟡 **Standard aller US-Vermittler**: Vendoo (X2), PrimeLister (X5), List Perfectly, Crosslisty (X8), Kleinanzeigen-Enhanced (X4), Flip Press, Underpriced AI (Erw.). Meta verbietet „automated means“ ohne Erlaubnis [Suchauszug] | 🔴 Vault, VendorSnap [vermutet] | 🟡 Underpriced AI (iPhone) | 🟡 Flip Press | 🟢 **Tastatur (Marketplace Manager)**, **Safari-Feld (Ziplist Bridge, Ivy)** |
| *Zum Vergleich: Depop* | 🟢 Selling API, **nur auf Einladung** (developers@depop.com). Vendoo seit 7/2026, FlowLister wartet seit 11/2026 | 🟡 | 🟡 | – | 🟡 | – |
| *Mercari (US)* | 🟡 keine öffentliche API; Vendoo meldet „direct API“ 4/2026 [Suchauszug] | 🟡 | 🟡 | – | 🟡 | – |
| *Poshmark (US)* | ⚪ | 🟡 | 🟡 Bots (PrimeLister, Sidekick, OneShop) weit verbreitet. „Share jail“ statt Sperre, Regeln widersprüchlich [Suchauszug] | – | – | – |
| *Etsy* | 🟢 Open API v3, „Commercial Access“ wird von Hand geprüft [R3] | – | – | – | – | – |

**Gemessene Klicks aus Videos (Computer, nach dem Entwurf):**
- **Erw-F:** 2 Klicks bei Vendoo→Facebook, wenn das Vendoo-Formular schon vollständig ist (X2). 7 Klicks bei List Perfectly→Vinted je Artikel (X1). 13 Klicks bei PrimeLister→Facebook (X5). 1–3 Klicks + Kategorie bei Kleinanzeigen-Enhanced→willhaben/Facebook (X4).
- **Erw-A im Stapel:** 4 Klicks für 12 Artikel bei Crosslist→Vinted, danach Nacharbeit je Artikel mit fehlenden Pflichtfeldern (X7).
- **Lehre:** **Kategorie, Größe, Zustand und Paketgröße** muss bei allen Füll-Erweiterungen der Mensch wählen. Die Erweiterungen sparen vor allem **Fotos und Text**.

---

## (c) Kooperationen und Wege dahin

| Börse | Programm | Für wen | Belegte Vermittler-Partner | Weg, Voraussetzungen, Dauer | Wie kamen die Anbieter dazu | Für Wiederwert |
|---|---|---|---|---|---|---|
| **eBay** | eBay Developers Program (Sell/Inventory/Trading API); das frühere „Compatible Application Check“ heißt heute „Application Growth Check“ und betrifft nur höhere Aufrufmengen [R3] | jeder Entwickler; Klickvertrag | alle großen Crossposter (siehe Matrix); eine öffentliche Partnerliste mit ihnen gibt es nicht [belegt: nicht gefunden] | Konto anlegen, Freischaltung ca. 1 Werktag, Pflicht-Endpunkt für Kontolöschungen, OAuth über Server [R3][TU] | Selbstbedienung, keine Verhandlung | **sofort möglich**. Vorher klären: Rahmenbedingungen im Privatkonto, eBay.de-Klausel zu Drittanbieter-Tools [TU] |
| **eBay → Facebook** | eBay-Meta-Partnerschaft (seit 1/2025, Test in DE, FR, US) | eBay entscheidet, welche Angebote auf Facebook erscheinen: „there's nothing a seller can do to opt in or out“ [Suchauszug] | – | – | Folge des EU-Kartellverfahrens gegen Meta | **Nebeneffekt:** Wer über die eBay-API einstellt, kann ohne Zutun auch auf Facebook sichtbar werden. Stand 2026 offen |
| **Facebook Marketplace (EU)** | Marketplace Partner Program, Partner Item/Seller API | nur „online classified ad services“ mit C2C-Bestand (Definition der EU-Kommission); Bezahlung je Klick; erste Zeit gebührenfrei [Suchauszug] | eBay, Catawiki, Vendora, Tradera, Jofogas; **kein Vermittler** | Antrag bei Meta, Meta-API | erzwungen durch die EU-Kommission (Strafe 11/2024) | **nein**: Wiederwert ist keine Börse |
| **Depop** | Selling API (Partner-API) | „access is by invitation via developers@depop.com“ [Suchauszug Depop-Doku] | **Vendoo** (seit 21.7.2026, Angabe von Vendoo) | Einladung; FlowLister hat sich 11/2026 beworben und wartet [Suchauszug] | großer US-Crossposter mit vielen Depop-Verkäufern [vermutet] | in DACH unwichtig |
| **Mercari** | keine öffentliche API; Partner-API „not self-serve“ [Suchauszug apis.io] | Partner mit Vertrag | Vendoo („direct API“ 4/2026) [Suchauszug, nur Vendoo-Angabe] | Einzelvertrag [vermutet] | wie Depop [vermutet] | nicht in DACH |
| **Vinted** | Vinted Pro Integrations API | „Only selected Pro sellers may apply“; Allowlist; Kenntnisse der API-Anbindung, 4–6 Wochen, Kategorien-Zuordnung; je API-Nutzer feste Zahl an Artikelplätzen [Suchauszug] | **kein Crossposter**; Beispiele sind Händler mit großem Bestand oder Luxus (z. B. Omaj) [Suchauszug JDN] | Bewerbung als Pro-Händler (Einzelunternehmer, Verein oder Firma) | Vinted wählt Händler mit Volumen | **nein** für Privatnutzer; kein Weg für Vermittler bekannt |
| **Ricardo (CH)** | Partner-API (alt: Partnership-ID; neu: „Shops API“ mit OAuth über Zunapro) | Partner nach Prüfung „kommerziellen Potenzials“ [R2]; Shops-API mit Handelsregister [R3] | nur Händler-Connectoren (Zunapro); **kein Privat-Vermittler gefunden**; plentyONE hat seine Anbindung 31.8.2024 abgeschaltet [TU] | Anfrage bei Ricardo/SMG, Firma nötig | Geschäftsbeziehung mit Händlern | **nach Firmengründung** anfragen; gleichzeitig nach tutti fragen (gleiche Gruppe SMG) |
| **Kleinanzeigen** | Werbe-Feeds (Technical Account Manager); PRO-Pakete für Gewerbe | Werbekunden / gewerbliche Händler | **keiner**; clasify nur „abgestimmt“, Shopify-App **nur mit PRO** [CS1]; Kleinanzeigen-Enhanced „in direktem Kontakt“ | kein Programm; nur Einzelgespräch | Duldung durch Kontakt, ohne nachlesbaren Vertrag [R4] | nur **schriftliche Duldung** für ein Ausfüllen ohne Abschicken anfragen ([TU] 6) |
| **willhaben** | Branchen-Schnittstellen (landwirt.com, Makler) | Fachhändler | keiner | Vertrieb | – | Duldung anfragen wie bei Kleinanzeigen |
| **tutti / anibis** | nichts gefunden | – | keiner | – | – | über Ricardo/SMG fragen |
| **Etsy** | Open API v3, Commercial Access | Prüfung von Hand | Vendoo, VendorSnap u. a. | Antrag | Selbstbedienung + Prüfung | passt kaum (Handgemachtes, Vintage) |

**Was sich aus den Kooperationen ablesen lässt:**
1. **Offene Selbstbedienung gibt es nur bei eBay und Etsy.** Dort sind alle Vermittler angebunden. Ein „Partnerstatus“ hat dort keinen Wert für die Werbung, weil ihn jeder bekommt.
2. **Geschlossene Partner-APIs** (Depop, Mercari, Vinted, Ricardo, Meta) bekommen **Firmen mit Masse**. Belege: Vendoo bei Depop, Vinted wählt große Händler, Meta wurde zur Öffnung gezwungen und öffnet nur für Börsen. Ein kleiner Neuling wartet (FlowLister bei Depop seit 11/2026).
3. **Keine einzige DACH-Kleinanzeigenbörse** (Kleinanzeigen, willhaben, tutti) hat für Vermittler eine Tür. Die deutschen Anbieter (clasify, Kleinanzeigen-Enhanced) berufen sich auf **Kontakt oder Abstimmung ohne Vertrag**. clasify macht seine Automatik nur für **PRO-Händler**.

---

## (d) Fazit: Was geht in DACH für Privatleute wirklich, was nur mit Kooperation, was gar nicht

### Geht wirklich (belastbar, ohne Vertrag)

| Weg | Börsen | Wer es vormacht | Tipper je Artikel | Bemerkung |
|---|---|---|---|---|
| **eBay-API**, Nutzer tippt in Wiederwert „Bei eBay veröffentlichen“ | eBay.de/.at | Underpriced AI (eBay.de belegt), Kleinanzeigen-Enhanced (private Lizenzen, eBay per Freigabe, X4), Crosslist | ca. 2 + einmal verbinden | einzige regelkonforme Ein-Tipper-Brücke. Vorher Privatkonto-Frage klären [TU]. Nebeneffekt: Sichtbarkeit auf Facebook über eBay [vermutet] |
| **Eigene Tastatur mit Feld-Knöpfen** | alle, auch in den Börsen-Apps | Marketplace Manager (US) [belegt] | ca. 1 je Feld, kein App-Wechsel | AGB 🟢, Apple 🟡 (voller Zugriff, 4.4.1). In DACH **niemand** |
| **Safari-Seitenfeld zum Kopieren** (kein Ausfüllen) | Webformulare von Kleinanzeigen, willhaben, tutti, Ricardo, Vinted | Ziplist Bridge (US) [belegt] | ca. 1 je Feld | AGB 🟢 (Mensch fügt ein). Wirkt nur im Web, nicht in den Börsen-Apps. In DACH **niemand** |
| **Geführtes Kopieren + Fotos ins Album** | alle | VintSnap, FlipFast, Listed AI | ca. 15–25 | heutiger DACH-Standard |

### Grauzone (verbreitet, aber ohne Erlaubnis)

| Weg | Wer | Warum gelb |
|---|---|---|
| **Erweiterung füllt, Mensch klickt** (Erw-F) | List Perfectly, Kleinanzeigen-Enhanced, Kleidio, Crosslisty, Vendoo/PrimeLister bei Facebook | Läuft **nur am Computer** und gilt bei den AGB als „automatisiert“. Bisher keine Sperren gegen Ausfüll-Helfer gefunden. Bricht bei jedem Umbau der Börsenseite |
| **Börsenformular im App-eigenen Browser ausfüllen** (WebV) | Underpriced AI, GradeThread, SnapBot (Vinted-Entwürfe) | Das Passwort wird in einer fremden App eingegeben. Apple 5.2.2 verlangt die Erlaubnis der Börse. Vinted 🔴 |
| **Handy steuert, Computer-Erweiterung führt aus** (H→PC) | FillSell, Flip Press, Dropstitch | Kein Passwort beim Anbieter, aber ein Computer muss laufen. Für Wiederwert-Nutzer (iPhone, kein Händler) unpassend |

### Nur mit Kooperation

| Börse | Weg | Realistisch? |
|---|---|---|
| Ricardo (+ vielleicht tutti) | Partner-ID/Shops-API über SMG | nach Firmengründung; ob SMG einen Vermittler für **Privatleute** aufnimmt, ist offen |
| Kleinanzeigen, willhaben | schriftliche Duldung für Erw-F oder Safari-Ausfüllen | Anfrage lohnt, aber kein Vorbild mit Vertrag |
| Vinted | Pro Integrations | **nein**: nur Pro-Händler, kein Vermittler |
| eBay `item_draft` (Entwurf mit Sprung in die eBay-App) | nur „select developers approved by business units“ [EU] | später, mit Nutzerzahlen |

### Geht gar nicht (für Vermittler mit Privatnutzern)
- **Facebook Marketplace per API.** Das Partnerprogramm ist nur für Börsen. Für Privatleute in DACH bleibt nur das Ausfüllen am Computer oder Kopieren.
  - **Lohnt sich für Wiederwert nicht:** Facebook ist in DE eine Abhol-Börse, Checkout/Versand ist unklar oder eingestellt [Suchauszug, widersprüchlich]. Die Reichweite kommt über eBay ohnehin teilweise hin.
- **Kleinanzeigen-, willhaben- und tutti-API.**
- **Vinted-Automatik.** Crosslist hat Vinted für Neukunden eingestellt, es gibt Sperren. Bot-Erweiterungen tarnen sich mit „zufälligen Pausen“.

### Wo liegt der Mehrwert der deutschen Vermittler, wenn sie nur kopieren lassen?
Belegt ist bei den Kopier-Apps (Listed AI, FlipFast, Vendly, VintSnap, PreLoved, VintBay):
1. **Text je Börse** und Preisvorschlag
2. **Stapel**: mehrere Artikel, Fotos werden zugeordnet (Listed AI 15, VintSnap 30, SnapBot „ganzer Stapel“)
3. **Fotos aufbereiten** und in die Mediathek legen
4. **Bestand**: online, verkauft, Gewinn

Die **Übergabe selbst ist bei ihnen nicht besser als von Hand** (ca. 20–30 Tipper). Das verbreitete „Vinted kommt leer an“ (Listed AI) zeigt: Gerade an der Brücke sind sie schwach.

**Die Lücke, die niemand in DACH füllt:**
- Tastatur oder Safari-Feld, um ohne App-Wechsel einzufügen
- Voreinstellungen je Börse (Versand, VB, PLZ), wie sie die US-Crossposter haben
- „Verkauft → überall entfernen“-Liste

Das ist ohne Automatik möglich und damit regelkonform [vermutet, Ableitung].

**Folge für Wiederwert:**
- **Jetzt:** eBay-API prüfen und bauen. Tastatur (T12) **oder** Safari-Kopierfeld (wie Ziplist, nicht Ausfüllen) als DACH-Neuheit. Stapel mit Fotozuordnung.
- **Kein** Server mit Passwörtern, **keine** Vinted-Automatik, **kein** Facebook.
- **Nach Firmengründung:** Ricardo/SMG anfragen. Kleinanzeigen und willhaben um schriftliche Duldung eines **Ausfüll-Helfers ohne Abschicken** bitten.

---

## (f) Nachtrag Inhaber: Zielbild „Deutschland eBay vollautomatisch, Österreich willhaben automatisch“, dazu Vinted und Schweiz

### f.1 eBay.de: Kann ein privates Konto über die offizielle API von einer Dritt-App beliefert werden?

| Frage | Befund | Stärke |
|---|---|---|
| Technisch: Sell/Inventory API für fremde Konten | Ja. Der Nutzer gibt per OAuth frei, die App ruft `createOrReplaceInventoryItem` → `createOffer` → `publishOffer` auf. Ausweg ohne Rahmenbedingungen: Trading API `AddFixedPriceItem` mit Versand und Rücknahme direkt im Angebot [TU 3.4] | belegt (eBay-Doku) |
| Rahmenbedingungen (Business Policies) | Die Inventory API braucht das Opt-in `SELLING_POLICY_MANAGEMENT`. Es geht per `optInToProgram` über die API oder unter „Mein eBay → Verkaufen“. Ohne Opt-in lassen sich Policies zwar per API anlegen, aber die Oberfläche bleibt dem Konto verschlossen [Suchauszug eBay-Doku]. Für Privatkonten auf eBay.de soll das Opt-in nur „in Ausnahmefällen“ gehen [R3 C11, vermutet] | belegt / vermutet |
| **eBay.de-Grundsatz zu gewerblichen Verkäufern (id=4710)** | Zwei voneinander unabhängige Suchauszüge geben ihn so wieder: externe Tools und Schnittstellen dürfen nur Händler mit gewerblichem Status nutzen, „Nur gewerbliche Verkäufer können von der Nutzung von Drittanbieter-Tools und APIs profitieren“. Den vollen Wortlaut (Ausnahmen, Geltungsbereich) konnte ich nicht lesen, ebay.de ist hier gesperrt | **Suchauszug, zweimal bestätigt** |
| Durchsetzung | Es gibt Berichte, dass eBay private EU-Konten auffordert, auf gewerblich umzustellen („Please upgrade your account to business … to continue listing on the German site“) [Suchauszug eBay-Community]. Ein Blog meldet, dass API-Warnungen seit 10/2025 zu echten Sperren wurden (ohne Bezug auf privat/gewerblich) [Suchauszug wortfilter] | Suchauszug |
| Gegenbeispiele | Kleinanzeigen-Enhanced verkauft „private Jahreslizenzen“ und bindet eBay per Freigabe an (X4 03:18). Underpriced AI veröffentlicht auf eBay.de. **Ob dabei Privatkonten auf eBay.de erfolgreich einstellen, ist nicht belegt** | belegt / offen |

**Bewertung:**
- Technisch ist „eBay vollautomatisch“ machbar, mit 2 Tippern je Artikel nach dem Prüfen in Wiederwert.
- **Vertraglich steht es auf der Kippe:** Nach dem eBay.de-Grundsatz sind APIs und Drittanbieter-Tools Sache der Gewerblichen. Eine Dritt-App, die gezielt **privaten** eBay.de-Verkäufern die API anbietet, bewegt sich damit gegen den Wortlaut, selbst wenn die Technik geht. Ampel **gelb bis rot**, bis eBay schriftlich antwortet.

**Prüfweg vor dem Bauen (2–3 Tage, ohne Firma):**
1. Den vollen Text von id=4710 auf einem Gerät mit Netz lesen.
2. Developer-Konto anlegen.
3. Mit einem **echten privaten eBay.de-Konto** Freigabe, Opt-in und ein Test-Angebot über die Trading API probieren. Danach sofort beenden.
4. Beim eBay Developer Support schriftlich fragen: „Darf eine App für private Verkäufer auf eBay.de die Sell APIs nutzen?“

Fällt die Antwort negativ aus, bleibt für Privatleute der **Kopier-/Tastatur-Weg**. Gewerbliche Nutzer könnten in einem eigenen „Händler-Modus“ die API bekommen.

### f.2 willhaben (Österreich): Gibt es eine automatische oder halbautomatische Übergabe?

| Weg | Befund | Für wen | Privatnutzer über Vermittler? | Stärke |
|---|---|---|---|---|
| **Händler-/Shop-Schnittstelle Marktplatz** | Pressemitteilung willhaben 12/2020: „Unternehmen mit einem größeren Produktsortiment haben zudem die Möglichkeit, ihre Produkte via (API-)Schnittstelle zu importieren“, Pakete schnürt das Marktplatz-Team individuell. Ein Anbieter-Blog nennt eine „offizielle Marktplatz-Shop-Schnittstelle“, Zugang über Vertrieb oder Support, keine Selbstbedienung. Ein Forennutzer berichtet, der willhaben-Support habe ihm gesagt, er brauche „eine zusätzlich kostenpflichtige Schnittstelle“ | **gewerbliche Händler mit Sortiment** | **nein**: Der Zugang hängt am eigenen Händlerkonto, ein Programm für Vermittler mit Fremdkonten ist nicht bekannt | Suchauszug (PM 2020, Forum) |
| Branchen-Schnittstellen | landwirt.com (Landmaschinen), Makler-Software, Auto/Immo | Fachhändler | nein | [R4] |
| Öffentliche API | „no public listings API“ [Suchauszug Scraper-Anbieter]. ReefAPI und Apify lesen nur öffentliche Anzeigen | – | – | Suchauszug |
| SyncSpider (Integrationsplattform) | wirbt mit „adds products to Willhaben“ als Ziel. Technik und Zugangsdaten nicht dokumentiert. Vermutlich über die kostenpflichtige Shop-Schnittstelle des Händlers | Händler | nein [vermutet] | Suchauszug |
| **Kleinanzeigen-Enhanced** | **Erw-F** am Computer: öffnet `willhaben.at/…`, füllt Titel, Text, Preis und Bilder, Kategorie von Hand (X4 02:26–02:39). Laut Anbieterseite „unterstützt sowohl private als auch gewerbliche Anzeigen … kostenlos“. Im Forum hieß es aber, die Übertragung sei „nur für Privat ausgelegt“, gewerbliche Anzeigen bräuchten laut willhaben die kostenpflichtige Schnittstelle | privat und gewerblich | ja, aber nur halbautomatisch am Computer | belegt (Video) + Suchauszug |
| clasify | willhaben „experimentell“, vermutlich Sitzungs-Automatik [R4] | – | unklar | Suchauszug |
| Kleidio | willhaben „geplant“ [R2]; diesmal keine neuen Treffer | – | – | – |
| AGB willhaben zu Bots | Wortlaut nicht gefunden [offen]. Vergleichbare Börsen (AutoScout24, mobile.de) verbieten automatisierte Abfragen. willhaben gehört wie Kleinanzeigen zum Adevinta-Umfeld [vermutet], ähnliche Klauseln sind wahrscheinlich | – | – | offen |

**Bewertung Zielbild „willhaben automatisch“:**
- **Für private Nutzer ist es heute nicht realistisch.** Es gibt keine API und kein Partnerprogramm für Vermittler. Die einzige offizielle Schnittstelle ist kostenpflichtig, wird individuell vergeben und gilt für das eigene Händlerkonto.
- **Realistisch ist „halbautomatisch“:**
  - **Safari-Erweiterung, die das willhaben-Webformular ausfüllt; der Nutzer tippt „Anzeige aufgeben“.** Ca. 5–8 Tipper statt ~25. AGB gelb, Pflegeaufwand mittel. Vorbild ist Kleinanzeigen-Enhanced am Computer. Auf dem iPhone macht es noch niemand.
  - **Oder eine Tastatur** (~14 Tipper). Sie wirkt auch in der willhaben-App.
- **Weg zur Automatik:** das willhaben-Marktplatz-Team anschreiben (Geschäftskunden/Partner). Anfrage: (a) Duldung eines Ausfüll-Helfers ohne Abschicken, (b) Schnittstelle mit Nutzer-Freigabe (OAuth) für private Konten. Voraussetzung ist in jedem Fall eine Firma. Dauer offen. Es gibt kein Vorbild, dass willhaben so etwas für Privatkonten gewährt hat.

### f.3 Vinted: Stand 2026 für Vermittler

| Punkt | Befund | Stärke |
|---|---|---|
| Neue Bedingungen | Gültig seit **5.10.2026** in den EU-Märkten (Irland-Seite nennt 5.10.) bzw. 8.10.2026 in UK/US/AU [Suchauszug Vinted-Seiten „old terms“ + sellercrate]. Verboten ist externe Software (Bots, Scraping, Automatik) ohne Erlaubnis von Vinted. Ausdrücklich genannt werden automatische Werkzeuge und wiederholtes Löschen und Neueinstellen | Suchauszug, mehrere Quellen |
| Durchsetzung | seit ca. 7/2026 24-Stunden-Sperren bei Verdacht auf Automatik, laut einem Anbieter auch bei Nutzern ganz ohne Werkzeug. Crosslist hat Vinted für Neukunden eingestellt | Suchauszug (Anbieterblogs) |
| „Mensch klickt“ (List Perfectly, Crosslisty) | Ob das als erlaubt gilt, ist **umstritten**. List Perfectly sagt ja, Crosslist und redrip sagen, kein Werkzeug sei autorisiert | Suchauszug |
| Vinted Pro Integrations | nur Allowlist, „Only selected Pro sellers may apply“, 4–6 Wochen, eher großer Bestand oder Luxus; Pro-Status nur für Einzelunternehmer, Vereine oder Firmen | Suchauszug Vinted-Doku/JDN |
| Für Privatleute | **nein**. Es gibt keinen offiziellen Weg und keinen Vermittler mit Erlaubnis | – |

**Folge:** Bei Vinted nur Wege ohne Automatik: geführtes Kopieren, Album, Tastatur. Eine Safari-Ausfüll-Erweiterung bei Vinted lieber **nicht**, Ampel rot.

### f.4 Schweiz: Ricardo, tutti, anibis

| Börse | Schnittstelle | Voraussetzungen | Private Verkäufer? | Vermittler | Stärke |
|---|---|---|---|---|---|
| **Ricardo** (SMG) | ricardo.ch API (JSON, früher SOAP; SOAP-Abschaltung 31.8.2024), Endpunkte wie `SellerAccountService.Json.svc` mit **Partnership-ID**. Laut Hilfe auch Produkt-Sync per Feed. Fahrzeuge (C&B) nicht über die API. Dazu eine „Shops API“ (REST, OAuth) laut Händler-Connector Zunapro | Partner-Zugang nach Prüfung „kommerziellen Potenzials“ [R2]; Shops-API mit Handelsregister [R3] | Das alte API-Konzept sieht vor, dass sich der **Nutzer bei Ricardo anmeldet** und die App ein Kurzzeit- gegen ein Dauer-Token tauscht [R2/TU]. Damit wäre die Anbindung **fremder, auch privater Konten** technisch vorgesehen. Ob Ricardo heute neue Partner für Privat-Apps aufnimmt: **offen** | nur Händler-Connectoren (Zunapro); plentyONE ausgestiegen; **kein Privat-Vermittler gefunden** | belegt (Hilfe) / Suchauszug |
| **tutti.ch** (SMG) | nichts gefunden; nur Scraper (Apify), Support `support@tutti.ch` | – | – | keiner | Suchauszug |
| **anibis.ch** (SMG) | nichts gefunden | – | – | keiner | – |

**Bewertung Schweiz:**
- Ricardo ist die **einzige** Börse in DACH neben eBay mit einer Schnittstelle, die für fremde Konten gedacht ist. Der Weg geht aber nur über einen Partnervertrag, also nach der Firmengründung.
- Bei der Anfrage an SMG gleich tutti und anibis mit ansprechen.
- Bis dahin für CH: Kopieren, Tastatur, Safari-Kopierfeld.

### f.5 Zielbild-Urteil in einem Satz je Land

| Land | Zielbild | Realistisch? | Warum |
|---|---|---|---|
| DE: eBay | vollautomatisch (1–2 Tipper) | **technisch ja, vertraglich offen**. Für private Konten gegen den Wortlaut des eBay.de-Grundsatzes | API vorhanden; id=4710 behält APIs/Tools Gewerblichen vor [Suchauszug]. Klärung durch Test und schriftliche Anfrage |
| DE: Kleinanzeigen | – | **nein (automatisch)**, halbautomatisch möglich | keine Schnittstelle, siehe (g) |
| AT: willhaben | automatisch | **nein für Privatleute**, halbautomatisch per Safari-Ausfüller oder Tastatur | nur kostenpflichtige Händler-Schnittstelle für eigene Händlerkonten; kein Vermittler-Programm |
| AT: eBay.at | wie DE | wie DE | gleiche API |
| CH: Ricardo | automatisch | **nur mit Partnervertrag** (Firma) | Partner-API mit Nutzer-Login vorhanden |
| Vinted (alle) | – | **nein** | AGB 10/2026, Sperren, Pro-API nur für Händler |

---

## (g) Kleinanzeigen: Stand der Technik und unser bester Weg

### g.1 Wie es alle Vermittler bei Kleinanzeigen machen

| Vermittler / Werkzeug | Technik | Wer schickt ab? | Gerät | Für wen | Rechtsgrundlage | Belege |
|---|---|---|---|---|---|---|
| **clasify-App** (Privat, Android/iOS-Beta) | Anmeldung bei Kleinanzeigen in einem Fenster der App, Zugangsdaten werden „encrypted“ gespeichert. clasify stellt ein, pausiert, bearbeitet, löscht → **Srv** mit gespeicherter Sitzung [vermutet: Server] | clasify | Handy | laut Werbung „made for private sellers“; ob PRO nötig ist, steht nicht da | „Wir gehen keinen offiziellen Weg, unser Vorgehen ist aber mit Kleinanzeigen abgestimmt“ [R4/EU] | [EU][R4] |
| **clasify Business / Shopify-App** | wie oben, dazu Feed- und Shopify-Import (ab Plus), Auto-Sync und MCP (ab Pro), REST-API (Beta) | clasify | Web | **nur mit Kleinanzeigen PRO** („Requires a Kleinanzeigen PRO or real estate package“) | wie oben; „clasify is not a Kleinanzeigen product“ | [CS1][C-API] |
| **Kleinanzeigen-Enhanced** (Vorläufer von clasify, Dresden) | Chrome-Erweiterung im eingeloggten Browser: Vorlagen, Neu-Einstellen, Übertragen zu anderen Börsen (**Erw-F**); **Feed-Import aus CSV/JSON/XML/XLSX ab Lizenz „Business 200“** mit Sync | bei Übertragungen der Mensch; beim Feed-Import [vermutet] die Erweiterung | nur Computer | privat (Jahreslizenz) und gewerblich | „in direktem Kontakt mit Kleinanzeigen … Probleme gibt es meist nur, wenn jemand gegen die Nutzungsbedingungen verstößt“ (Entwickler, mydealz) | [X4][KT1][KE1] |
| **Kleidio** | Chrome/Edge-Erweiterung + Windows-Programm, füllt das Formular, **Mensch klickt „Anzeige aufgeben“** [R3] | Mensch | Computer | privat | keine | [R3] (diesmal ohne neue Treffer) |
| **„Kleinanzeigen Tool“** (Chrome, gratis) | Neu-Einstellen ohne neues Hochladen; Übertragung zu Vinted/eBay | [vermutet] Erweiterung | Computer | privat | keine | [KT1] |
| **kleinanzeigen-bot** (Open Source) | Python steuert einen echten Browser (nodriver), füllt **und schickt ab**; 2026 etwa 15 Anpassungen an Umbauten der Seite | Bot | Computer | privat (Selbsthilfe) | README: „could violate the terms of service of kleinanzeigen.de“ | [TU 3.2, 8] |
| **KI-Agenten** (Claude für Chrome, ChatGPT „Control Chrome“) | Agent klickt im eingeloggten Browser; 3:45 Min. für 2 Artikel | Agent/Mensch | Computer | privat | Automatik-Klausel | [EU W3/W9] |
| **Shop-/Warenwirtschafts-Anbindungen** (Afterbuy, magnalister, plentymarkets, JTL, Shopware, brickfox, ChannelEngine) | **keine Kleinanzeigen-Anbindung gefunden**. Die Shopware-Foren-Treffer zu „Kleinanzeigen“ betreffen eigene Kleinanzeigen-Module, nicht kleinanzeigen.de | – | – | – | – | [Suchauszüge Shopware-Forum, Händlerbund] |
| **Offizieller Feed von Kleinanzeigen** | `ads.kleinanzeigen.de` / `advertising.kleinanzeigen.de`: Import als XML oder TSV (CSV empfohlen), „API: TBD“ bzw. „Beta“. Pflichtfelder Titel, Beschreibung, Preis, Bild-URL. Wird vom Technical Account Manager eingerichtet | Kleinanzeigen | – | **Werbekunden** (Produkt-/Stellen-Feeds im Werbegeschäft) | Werbevertrag | [Suchauszug Doku][R4] |
| **OpenImmo** | Makler-Software überträgt Immobilien | – | – | Makler | Vertrag | [R4] |

**Zusammengefasst:**
- **Niemand** stellt bei Kleinanzeigen über eine offizielle Schnittstelle für Privatleute ein.
- Die zwei deutschen „Automatik“-Anbieter (clasify, Enhanced, selbe Herkunft) verlassen sich auf **Kontakt oder Abstimmung ohne nachlesbaren Vertrag**. clasify knüpft die Automatik in der Business-Fassung an **PRO**, also an Gewerbe.
- Alle übrigen füllen Webformulare am Computer aus oder lassen kopieren.
- **Auf dem iPhone füllt kein Vermittler Kleinanzeigen aus** [belegt: Store-Suche DE].

### g.2 Gibt es eine offizielle Händler-Schnittstelle, und kann ein Vermittler darüber Privatkonten anbinden?

- **PRO-Pakete** (seit 4.5.2026 Basic, Power, Premium; nur gewerbliche Konten) bringen mehr Anzeigen, Impressum-Feld und Statistik. **Eine öffentliche Einstell-API gehört nicht dazu** [R4, belegt nicht gefunden]. Die Seite `kleinanzeigen.de/pro/api-gmbh` ist nur das Profil einer Firma namens „API GmbH“, keine Schnittstelle [Suchauszug].
- **Feed-Import** gibt es nur im **Werbegeschäft** (Technical Account Manager). Er ist für Firmen gedacht, die eigene Ware oder Stellen bewerben [R4].
- **Partnerprogramm:** nicht gefunden.
- **Antwort:** Über diese Wege **können keine Privatkonten** angebunden werden. Ein Vermittler käme nur über eine **Einzelvereinbarung** mit Kleinanzeigen dahin. Davon gibt es kein öffentliches Beispiel. Seit 11/2026 hat Kleinanzeigen eigene Foto-KI in der App und damit wenig Grund, Dritte anzubinden [EU].

### g.3 Bestmöglicher Weg für private Nutzer auf dem iPhone ohne AGB-Verstoß

Die Tipper zählen von „Wiederwert fertig“ bis „veröffentlicht“, 3 Fotos, ohne einmalige Einrichtung. Alle Zahlen sind **Schätzungen** [vermutet], die Grundlage ist [TU 2].

| # | Weg | Wirkt in | Tipper | AGB | Apple | Pflege | Stand / Vorbild | Urteil |
|---|---|---|---|---|---|---|---|---|
| 1 | **Kopieren + Börse öffnen** (heute) | App + Web | ~25 | 🟢 | 🟢 | keine | Listed AI, FlipFast | Grundstufe |
| 2 | **A+**: Fotos zuerst in das Album „Wiederwert“ (stehen ganz oben im Auswähler), Kopierleiste Feld für Feld, Kategorie-Pfad als Text | App + Web | ~18 | 🟢 | 🟢 | keine | VintSnap (geführt) | **sofort** |
| 3 | **Eigene Tastatur** mit Knöpfen „Titel · Text · Preis · Mängel · Maße“ + normaler QWERTZ-Tastatur | **auch in der Kleinanzeigen-App** | ~12–14 | 🟢 (Mensch fügt ein) | 🟡 (voller Zugriff, 4.4.1: muss echte Tastatur sein) | gering | **Marketplace Manager (US) belegt**; in DE niemand | **bester App-weiter Weg** |
| 4 | **Safari-Kopierfeld** (Seitenfeld neben dem Formular, Tippen = kopieren) | nur Kleinanzeigen-Web in Safari | ~14 | 🟢 | 🟢/🟡 | gering | **Ziplist Bridge (US) belegt** | gut, aber nur Web |
| 5 | **Safari-Ausfüll-Erweiterung**: Ein Tipp füllt Titel, Text, Preis, evtl. Fotos und Kategorie; **der Nutzer tippt „Anzeige aufgeben“** | nur Web in Safari, Login im Browser nötig | ~5–8 (+ einmal 6–8 Einrichtung) | 🟡: „automatisierte Mechanismen“ ohne schriftliche Zustimmung; abgrenzbar wie Autofill | 🟡 (5.2.2 Erlaubnis der Börse) | **hoch**: ca. 1 Umbau der Seite im Monat, jede Korrektur braucht ein App-Update | Kleidio/Enhanced machen es am Computer; **auf dem iPhone niemand** | stärkster Sprung, nur **nach schriftlicher Anfrage** bei Kleinanzeigen und Anwaltsblick |
| 6 | **Universal Link mit Parametern** in die Kleinanzeigen-App | – | – | 🟢 falls vorhanden | 🟢 | – | **nicht dokumentiert**; die AASA-Datei war hier nicht abrufbar [TU 3.1] | Gerätetest (5 Min.), Erwartung: gibt es nicht |
| 7 | **Teilen-Erweiterung der Kleinanzeigen-App** (Fotos aus Wiederwert „teilen an Kleinanzeigen“) | App | ~15, falls sie Fotos in eine neue Anzeige übernimmt | 🟢 | 🟢 | keine | **nicht belegt**: keine Quelle, dass Kleinanzeigen im Teilen-Menü erscheint [Suchauszug ohne Treffer] | Gerätetest (5 Min.) |
| 8 | **Kurzbefehl / App Intents** | – | ~24 | 🟢 | 🟢 | – | Kleinanzeigen bietet keine Aktion „Anzeige aufgeben mit …“ [vermutet] | kaum Gewinn |
| 9 | **Kombination mit der Kleinanzeigen-KI**: Fotos aus dem Album in der Kleinanzeigen-App wählen; die KI schlägt Kategorie, Titel und Preis vor; **Wiederwert liefert per Tastatur nur die Ergänzungen**, die die Börsen-KI nicht kennt (Mängel, Maße, Abholort, VB) | App | ~10–12 | 🟢 | 🟡 (Tastatur) | gering | niemand | **unser bester Weg in der App** [vermutet, Gerätetest] |

**Unser bester Weg bei Kleinanzeigen:**
1. **Jetzt:** Weg 2 (A+) und die Gerätetests 6 und 7 (je 5 Minuten, kein Code). Findet sich ein Universal Link mit Parametern oder eine Teilen-Erweiterung, hat das Vorrang.
2. **Danach:** Weg 3/9, die **Wiederwert-Tastatur** im Zusammenspiel mit der Kleinanzeigen-KI.
   - Sie wirkt dort, wo die meisten Privatleute einstellen, in der App.
   - Sie verstößt gegen keine AGB, denn der Mensch fügt ein.
   - Sie hängt nicht vom Aufbau der Kleinanzeigen-Seite ab.
   - Dieselbe Tastatur hilft bei willhaben, Vinted, tutti und Ricardo.
   - In DACH hat das noch niemand. In den USA gibt es mit Marketplace Manager den Beleg, dass Apple so eine Tastatur zulässt.
3. **Optional:** Weg 4 (Safari-Kopierfeld) für Web-Nutzer, mit wenig Aufwand.
4. **Nur mit schriftlicher Duldung:** Weg 5 (Safari-Ausfüller). Er bringt die wenigsten Tipper, aber Pflegeaufwand und AGB-Restrisiko. Kleinanzeigen dazu konkret anfragen: „Nutzer löst aus, Nutzer schickt ab, eine Anzeige zur Zeit, kein Auslesen.“
5. **Nie:** gespeicherte Zugangsdaten oder ein Server, der einstellt (clasify-Weg). Das verlangt bei clasify Business ohnehin PRO, passt nicht zu „Daten nur lokal“ und ist ohne Vertrag gegen die AGB.

---

## (e) Quellen

### Videos (Gemini, Rohantworten `plattformen/v5/out_<ID>.txt`, Frage `v5/frage.txt`)

| Nr | Video | Inhalt |
|---|---|---|
| X1 | https://www.youtube.com/watch?v=TVksg4-TqvQ | List Perfectly → Vinted, Computer, 2024 |
| X2 | https://www.youtube.com/watch?v=GEOumFRsyvY | Vendoo → Facebook Marketplace, Erweiterung v1.6.0, 2021 |
| X3 | https://www.youtube.com/watch?v=3e6BtOmwp_s | Underpriced AI: iPhone-App, Erweiterung und Kopier-Modus, 2026 |
| X4 | https://www.youtube.com/watch?v=nhC22YJkvjo | Kleinanzeigen-Enhanced → Facebook, Shpock, markt.de, Quoka, willhaben, eBay, 2024 |
| X5 | https://www.youtube.com/watch?v=YTLsH41QOqw | PrimeLister → Facebook Marketplace |
| X6 | https://www.youtube.com/watch?v=pqEj603vULs | eBay/Vinted-Bestandsabgleich mit „Dressing Exporter“ + ChatGPT, 2025. **Thema verfehlt** (Löschen statt Einstellen). Nur Randbefund: Vinted-Datenexport „Sorry, something went wrong“ (01:48) |
| X7 | https://www.youtube.com/watch?v=kvv7hFZtcYk | Crosslist, Stapel eBay → Vinted, 12/2024 |
| X8 | https://www.youtube.com/watch?v=WaKyRzw_zmM | Crosslisty (Werbeclip) |

Verbrauch Gemini: ca. 249.000 Eingabe- und 9.000 Ausgabe-Tokens.

### App Store (Apple-Suchschnittstelle, 7.12.2026, Rohdaten `plattformen/vb/*.json`) [AS]
- Secnd id6754613112
- Ruit id6736901180
- Dropstitch id6520388727
- FillSell id6762152785
- Sidekick Tools id1589949924
- Ziplist Bridge id6806199663
- PrimeLister id6478108527
- ExportYourStore id6764057253
- OneShop id1577487407
- Lista id1634103692
- VendorSnap id6778664113
- Flip Press id6751864685
- Ivy Crosslisting id6747253063
- GradeThread id6774291633
- SellOut id6462701350
- CrossFlip id6745438570
- Marketplace Manager id6756617536
- SnapBot für Vinted id6818546126
- VintBay id6821854983
- AI Listing Assistant id6762225350
- Crosslist id6756124351
- Vendoo id1612168777
- SellRaze id6455042085

Aufruf: `https://itunes.apple.com/lookup?id=<id>&country=us|de`.

### Web (Suchauszüge, wo nicht anders vermerkt)
- **OS1** OneShop: https://selleraider.com/oneshop-review/ ; https://crosslist.com/blog/oneshop-vs-vendoo ; https://www.nifty.ai/post/oneshop-pricing (alle Wettbewerber)
- **OS2** https://nifty.ai/post/vendoo-vs-oneshop
- **PL1** PrimeLister Chrome: https://chromewebstore.google.com/detail/eepbhjeldlodgnndnjofcnnoampciipg ; Bewertung von Wettbewerber: https://blog.vendoo.co/primelister-review
- **UP1** Underpriced AI: https://underpricedai.com/help/chrome-extension-crosslisting ; https://underpricedai.com/features/crosslisting ; https://apps.apple.com/us/app/underpriced-ai/id6757161449
- **IV1** Ivy Crosslisting Chrome: https://chromewebstore.google.com/detail/ivy-crosslisting/fehabgcnhaffbpdhebnbllkbnomfadmg
- **FL1** FlowLister: https://flowlister.com/crosslisting/ebay-to-depop/ ; https://flowlister.com/how-crosslisting-works/
- **FR1** Frankreich: https://hackceleration.com/fr/labs/changer/crosslist ; https://margeoapp.com/blog/comparatif-applications-crosslisting-france-2026 ; https://friptadium.com/blogs/actualites/flowdino-avis-prix-outil-vinted
- **RU1** Ruit Chrome: https://chromewebstore.google.com/detail/hefanceoeobjfgbfgpglobdngmfeeceb
- **VB1** Vinted-Bots: https://chromewebstore.google.com/detail/dotb-automate-your-wardro/ancgmmmephcjikpmffmfinnlpamekedn ; https://vintedcrm.com/extension/ ; https://chromewebstore.google.com/detail/clemz-automatisez-votre-d/kjpggncklgopkhbfpohiaomjpljkbifg ; https://chromewebstore.google.com/detail/vault/amgdndfabpoddpebjanadfejghlkfdnp
- **KT1** Kleinanzeigen Tool / Enhanced: https://www.mydealz.de/deals/kleinanzeigen-enhanced-black-week-70-dauerhaft-auf-privaten-jahreslizenzen-17-21112025-2671887
- **CS1** clasify Shopify: https://apps.shopify.com/clasify?locale=de
- **Vendoo:** Depop-API https://blog.vendoo.co/new-depop-api-integration ; Mercari/Depop https://blog.vendoo.co/vendoo-product-update-for-april-2026 ; Chrome v3 https://chromewebstore.google.com/detail/vendoo-crosslist-extensio/mnampbajndaipakjhcbbaihllmghlcdf
- **List Perfectly Vinted:** https://help.listperfectly.com/en/articles/13187498-vinted-is-now-available-in-list-perfectly-beta-guide ; https://listperfectly.com/selling/list-perfectly-vinted-integration-compliant-crosslisting/
- **Crosslist Vinted:** https://crosslist.com/blog/vinted-cross-listing ; https://crosslist.com/blog/does-vinted-allow-resellers ; Gegenlesart https://selleraider.com/vinted-terms-and-conditions-update/
- **Vinted Pro:** https://vinted.co.uk/pro/integrations ; https://pro-docs.svc.vinted.com ; https://www.journaldunet.com/retail/1535535-vinted-fait-la-cour-aux-pros-de-la-seconde-main/
- **Depop:** https://partnerapi.depop.com/api-docs/ ; https://partnerapi.depop.com/api-docs/concepts/authentication/ ; Bedingungen https://depophelp.zendesk.com/hc/en-gb/articles/360001773148
- **Mercari:** https://apis.io/providers/mercari/
- **Facebook/Meta:**
  - https://developers.facebook.com/docs/marketplace/partnerships/ ; https://developers.secure.facebook.com/docs/marketplace/partnerships/itemAPI
  - https://about.fb.com/news/2024/11/our-response-to-the-european-commissions-decision-on-facebook-marketplace/ ; https://heise.de/-10281982 ; https://www.valueaddedresource.net/meta-expands-eu-facebook-marketplace-partnership/ ; https://checkout.ie/technology/meta-invites-online-classified-ad-services-to-list-on-marketplace-216066
  - eBay-Partnerschaft: https://community.ebay.de/t5/eBay-Mitteilungen/Neu-Unsere-Partnerschaft-mit-Facebook-Marketplace/ba-p/4903074 ; https://heise.de/-10232952 ; https://www.valueaddedresource.net/ebay-facebook-marketplace-partnership
  - Automatik-Verbot: https://developers.facebook.com/docs/development/terms-and-policies/automated-data-collection/
  - Checkout DE: https://www.antwort.net/a/tutorial/facebook-marketplace-verkaufen-nur-per-abholung-ohne-versand--kaufen-button.html ; https://www.alidrop.co/de/blogs/alles-uber-die-gebuhren-des-facebook-marktplatzes (widersprüchlich)
- **Ricardo:** https://help.ricardo.ch/hc/fr/articles/115002970729-How-to-start-quickly ; https://help.ricardo.ch/hc/fr/articles/115002974805-Authentication ; https://www.zunapro.com/switzerland/de/marktplatz/ricardo
- **Kleinanzeigen-Feeds:** https://advertising.kleinanzeigen.de/support/technical-documentation
- **tutti:** https://apify.com/reventadata/tutti-scraper.md (nur Scraper, keine API)
- **Händler-Software ohne Kleinanzeigen:** https://ebakery.de/en/hood-de-interface-and-connection-for-afterbuy/ ; https://brickfox.com/schnittstellen/hood-schnittstelle/ ; https://store.shopware.com/red4363948025224f/magnalister-ebay-amazon-co-schnittstelle.-upload-import-lagersync.html?c=1069
- **eBay Rahmenbedingungen:** https://www.developer.ebay.com/api-docs/sell/static/seller-accounts/business-policies.html
- **Poshmark-Bots:** https://blog.vendoo.co/poshmark-bots-what-you-need-to-know-about-using-bots ; https://nifty.ai/post/poshmark-jail ; https://listperfectly.com/selling/poshmark-in-2026-policies-enforcement/

### Nachtrag (f) und (g)

**eBay**
- https://www.ebay.de/help/policies/selling-policies/selling-practices-policy/business-seller-policy?id=4710 (zwei Suchauszüge zur Klausel über Drittanbieter-Tools und APIs)
- https://wortfilter.de/ebay-api-update/
- https://community.ebay.com/t5/Selling/Why-Please-upgrade-your-account-to-business-i-to-continue/m-p/34733980
- https://developer.ebay.com/devzone/business-policies/Concepts/BusinessPoliciesAPIGuide.html

**willhaben**
- https://www.ots.at/presseaussendung/OTS_20201202_OTS0123/mit-willhaben-digital-durchstarten-unkomplizierte-anzeigenpakete-und-enorme-reichweite-fuer-gewerbliche-anbieter
- https://kleinanzeigen-community.de/t/gewerbliche-anzeige-zu-willhaben-at-funktioniert-nicht/2097
- https://kleinanzeigen-enhanced.de/integrationen/willhaben/
- https://reefapi.com/de/willhaben-api
- https://syncspider.com/de/integrations/willhaben/
- https://www.octoparse.de/blog/willhaben-scraper

**Vinted**
- https://www.vinted.ie/old-terms-and-conditions
- https://www.vinted.co.uk/old-terms-and-conditions
- https://www.sellercrate.com/articles/vinted-vs-depop-crosslisting-guide
- https://www.redrip.app/en/blog/new-vinted-terms-2026/
- https://www.redrip.app/en/blog/vinted-automation-restriction-2026/
- https://stoflow.com/en/blog/automate-sales-without-getting-banned

**Ricardo, tutti**
- https://help.ricardo.ch/hc/fr/articles/115002970529-Technical-documentation
- https://help.ricardo.ch/hc/en-ch/articles/20263328525084
- https://whatsnew.plentyone.com/en/product-updates/eol-deprecation-of-marketplace-integration-ricardo-per-31-08-24
- https://www.zunapro.com/switzerland/de/marktplatz/ricardo
- https://apps.apple.com/ch/app/tutti-ch/id541858017

**Kleinanzeigen**
- **KE1** Kleinanzeigen-Enhanced Feed-Import: https://kleinanzeigen-enhanced.de/anleitung/feed-import-produkte-aus-csv-json-xml-als-kleinanzeigen-veroffentlichen/ ; https://kleinanzeigen-enhanced.de/anleitung/import/
- **C-API** clasify: https://clasify.com/business/kleinanzeigen-api
- Kleinanzeigen-Feeds: https://ads.kleinanzeigen.de/en/support/documentation ; https://advertising.kleinanzeigen.de/support/technical-documentation
- Shop-Anbindungen ohne Kleinanzeigen: https://forum.shopware.com/t/kleinanzeigen-shopware-6/89999 ; https://forum.shopware.com/t/kleinanzeigen-integrieren/89953 ; https://ohn.haendlerbund.de/themen/marktplaetze/140162-welcher-marktplatz-fuer-mein-business
- Nutzungsbedingungen: https://www.mobiflip.de/shortnews/kleinanzeigen-bekommt-neue-nutzungsbedingungen/ ; https://ohn.haendlerbund.de/recht/rechtsfragen/18615-ebay-kleinanzeigen-nutzungsbedingungen-erlaubt
- Kleinanzeigen-KI per Foto: https://www.mobiflip.de/kleinanzeigen-fuehrt-ki-gestuetzte-anzeigenerstellung-per-foto-ein/amp/
- kleinanzeigen-bot: https://github.com/Second-Hand-Friends/kleinanzeigen-bot

### Vorarbeiten
[GV] `gesamtvergleich.md` · [TU] `technik-uebergabe.md` · [EU] `erstellen-uebergeben.md` · [R1] `recherche.md` · [R2] `recherche-teil2.md` · [R3] `vertiefung.md` · [R4] `clasify-recht.md`
