# Teil 2: Wie andere die „Brücke“ zur Plattform bauen, die Schweiz und Österreich, und was Wiederwert daraus macht

Stand 7.12.2026. Methode wie in Teil 1: Websuche (direktes Abrufen der Seiten war gesperrt). Dazu kamen vier YouTube-Videos über
Gemini (zwei Kurz-Reviews, ein Werbeclip, ein Play-Store-Überblick); sechs weitere Videos ließen sich nicht abrufen (Fehler 403).
**[unsicher]** = nicht belegt oder nur Herstellerangabe.

## 1. SellRaze genau

**Was es ist:** eine US-App mit KI für iPhone und Android: Foto, Barcode oder Suche → KI erzeugt Titel, Beschreibung, Preis, Zustand,
Marke und Größe → „auf allen Marktplätzen veröffentlichen“ [1][2][3]. Die App ist kostenlos mit In-App-Käufen [2]. Dazu gibt es eine
Chrome-Erweiterung „SellRaze Marketplace Crosslister“ für Facebook Marketplace, Mercari, Poshmark „and more“ [4]. SellRaze betreibt
außerdem einen eigenen Marktplatz und bietet Versandetiketten und „KI-Feilschen“ an [2][3].

**Plattformen (je nach Quelle):** eBay, Facebook Marketplace, Mercari, Poshmark, Depop, GOAT, dazu teils Amazon, StockX und OfferUp
[1][5][V2][V3]. **Vinted, Europa oder Kleinanzeigen kommen in keiner Quelle und keinem Video vor** [V1–V3].

**Technik der Übergabe (aus Indizien erschlossen):**

| Plattform | Wahrscheinlicher Weg | Beleg |
|---|---|---|
| eBay | Offizielle eBay-API mit Kontofreigabe (OAuth). SellRaze legt eigene „Business Policies“ (Versandregeln) im eBay-Konto an. | eBay-Forum: SellRaze überschreibt die Versandeinstellungen; die Lösung ist, die Drittanbieter-Freigabe zu entziehen [6] |
| Facebook, Mercari, Poshmark | Chrome-Erweiterung im angemeldeten Browser des Nutzers | Erweiterung im Chrome Web Store [4] |
| Depop, GOAT u. a. | [unsicher]: Partner-API (Depop hat eine) oder Erweiterung | – |
| In der App | Schalter je Marktplatz, dann „List“ | Videos zeigen Schalter, aber keinen Login-Vorgang [V2] |

Facebook bietet nur ein Partnerprogramm (Product Item API, Seller API) für „eligible partners“ an, keine offene Schnittstelle für
Privatleute [7]. Ein Einstellen bei Facebook direkt aus der App ist daher ohne Partnervertrag kaum möglich [unsicher].

**Was der Nutzer tut (Werbeclip und Reviews):** 1. Foto aufnehmen. 2. KI füllt die Felder. 3. Marktplätze anschalten. 4. Veröffentlichen
[V1][V2]. Wie die Konten verbunden werden, zeigt kein Video.

**Bewertungen:** Trustpilot 3,2 bei nur einer Bewertung („misleading“, ungelöste Fehler, Support aber freundlich) [8]. Ein Review-Video
nennt Einfrieren der App, Verbindungsprobleme zu Marktplätzen und gelegentliche Fehler beim Einstellen [V2]. Berichte über
Kontosperren durch SellRaze gibt es nicht. Ein eBay-Nutzer hatte aber falsche Versandregeln im Konto [6].

**Lehre für uns:** Auch SellRaze schafft das Einstellen per Knopf „auf dem Handy“ nur dort, wo es eine offizielle Schnittstelle gibt
(eBay). Alles andere läuft über den Computer-Browser. Und: Wer bei eBay per API einstellt, muss die Versandregeln im Konto des Nutzers
anlegen. Das muss sauber und rückgängig zu machen sein, sonst ärgert man Nutzer.

## 2. Weitere Vermittler (Crosslister)

| Anbieter | Plattformen | Technik der Übergabe | iPhone | Preis | Besonderheit |
|---|---|---|---|---|---|
| **Vendoo** (US) | eBay, Poshmark, Mercari, Depop, FB, Grailed, Vinted, Vestiaire, Etsy, Shopify, Whatnot [9] | Chrome-Erweiterung v3 [10] | App vorhanden [unsicher] | Abo | Bewertungen: Fehler bei Poshmark, Sperre bei Vinted [11] |
| **List Perfectly** (US) | eBay, Poshmark, Mercari, FB, Vinted (Beta) u. a. [12] | Erweiterung füllt Formulare, **Nutzer veröffentlicht selbst** [12] | nein [unsicher] | 29–149 $/Monat [13] | hält Vinted so für regelkonform |
| **Crosslist** (UK/US) | 11+ Marktplätze, auch Vinted UK [14] | Web, Erweiterung, Mobil-App [15] | ja (nach eigener Angabe) | Abo | Vinted für Neukunden abgeschaltet [16] |
| **Nifty** (US) | Poshmark, eBay, Mercari, Depop u. a. | „Cloud“: handelt auf dem Server, auch bei ausgeschaltetem Computer [15] | App | 19–40 $/Monat [15] | höchstes Kontorisiko (Zugangsdaten beim Anbieter) [17] |
| **PrimeLister** | Poshmark, Depop, eBay (Automatik) | Desktop-Chrome + Cloud-Bots [15] | nein | Abo | |
| **Flyp** | eBay, Poshmark, Mercari, FB, Depop, Etsy (+Vinted?) | Chrome-Erweiterung, nur Desktop [18] | App ohne Crosslisting [unsicher] | ca. 9 $/Monat [18] | |
| **Closo** | Poshmark, eBay, Mercari, Depop, Vinted, Shopify | eBay/Shopify über die Server (API), Rest über Erweiterung [15] | nein | kostenlos | Mischmodell |
| **OneShop** | mehrere | Mobil-App mit Automatik [15] | ja | Gebühren pro Verkauf [15] [unsicher] | |
| **„Crosslisting“** (iOS, M. Chierchio) | Poshmark, Depop, Mercari, eBay, Grailed, Kidizen, Vinted; US/CA/UK [19] | Login in der App; Versionshinweis „Fixed Vinted login & publish issue“ → steuert vermutlich die Webseiten im eingebetteten Browser [19] | **ja** | Abo | einzige echte iPhone-Brücke mit Vinted; nicht für DE |
| **Reeva** | – | nichts gefunden | – | – | – |
| **Kleidio** (DE) | Vinted, Kleinanzeigen, eBay, Marko; willhaben geplant [20] | Kostenlose Chrome-Erweiterung **füllt nur vor, Nutzer klickt selbst „Anzeige aufgeben“** [21]; auch Desktop-Programm | Web/KI | Pro 14,99 €/Monat [21] | DACH-Vorbild für die Kopierhilfe |
| **clasify** (DE) | Kleinanzeigen, Flinkanzeigen, Vinted; willhaben „experimentell“; eBay geplant [22] | Konto verbinden durch Anmeldung „im angezeigten Fenster“ (eingebettetes Login) [23]. Für Kleinanzeigen **PRO-Konto/-Paket nötig**. Laut Anbieter keine offizielle API, aber „mit Kleinanzeigen abgestimmt“ [24] | App (Android belegt, iOS [unsicher]) | Pro/Premium | wichtigster DACH-Wettbewerber |
| **Kleinanzeigen-Enhanced** (DE) | Kleinanzeigen ↔ eBay, Vinted, willhaben | Chrome-Erweiterung [25] | nein | ab 4,99 €/Monat [25] | |
| **FlipFlow** | Vinted → eBay, Kleinanzeigen | Chrome-Erweiterung | nein | Lizenz | |
| **Listed AI** | Kleinanzeigen, Vinted, eBay | KI-Texte, bis 15 Artikel gleichzeitig [26] | ja | – | übergibt vermutlich per Kopieren [unsicher] |
| **kleinanzeigen-bot** | Kleinanzeigen | Open-Source-Skript, das den Browser fernsteuert | nein | frei | |
| **FlowDino** (FR) | Vinted, Leboncoin, eBay, Etsy, Vestiaire | Automatik ohne Plattform-Vertrag [27] | Web | Gratis bis 50 Artikel [27] | |
| **Crosslee** (BE/NL) | Vinted → Marktplaats/2dehands | Erweiterung, liest Vinted, postet nur auf Marktplaats [28] | nein | 9,99 €/Monat [28] | |

**Befund:** Weltweit gibt es drei Arten, an die Plattform zu übergeben:
1. **Offizielle API.** In unserem Raum nur eBay; für Ricardo eine Partner-API (siehe Abschnitt 3).
2. **Browser fernsteuern** (Erweiterung, eingebetteter Browser oder Cloud). Das ist der Normalfall, aber gegen die AGB von
   Vinted, Kleinanzeigen und eBay und am riskantesten [Teil 1].
3. **Vorausfüllen und der Mensch klickt** (List Perfectly, Kleidio). Das ist der heutige Trend, weil Vinted im Oktober 2026 strenger
   wurde [16]. Französische Vergleiche sagen klar, dass kein Tool Vinted und Leboncoin offiziell und AGB-konform bedient [27].

## 3. Schweiz und Österreich

| Land | Plattform | Rolle | Schnittstelle zum Einstellen | Regeln |
|---|---|---|---|---|
| CH | **Ricardo** (SMG) | Marktführer C2C, ca. 70 % der Verkäufe Second-Hand [29][30] | **Ja, alte Partner-API** (JSON/SOAP, `SellService…/CreateArticle`). Nutzer meldet sich auf Ricardos Seite an, die App tauscht ein Kurzzeit-Token gegen ein Dauer-Token [31][32]. Partner-Zugangsdaten nötig; Ricardo prüft Anfragen nach „kommerziellem Potenzial“ [33] | Einstellen gratis (außer Fahrzeuge) [33]. AGB zu Bots nicht gefunden [unsicher] |
| CH | **tutti.ch / anibis.ch** (SMG) | Kleinanzeigen, tutti 2 Mio. Inserate (2022) [34] | keine gefunden | Tamedia/SMG wehrte sich gegen das Kopieren von Inseraten (Preso.ch) [35] |
| CH | eBay | Schweizer kaufen auf ebay.de; keine eigenständige Plattform laut einer Quelle von 2026 [36] [widersprüchlich] | eBay-API (Marktplatz-Kennung für CH [unsicher]) | eBay-AGB |
| CH | Facebook Marketplace | Ergänzung für Abholware [34] | nur Partnerprogramm [7] | |
| CH | Vinted | Mode, Marktanteil CH unbekannt | wie DE | wie DE |
| AT | **willhaben** | Nr. 1 Kleinanzeigen | keine (Teil 1); clasify bindet „experimentell“ an [22] | Teil 1 |
| AT | **eBay.at** | wie eBay.de | eBay-API (EBAY_AT) | eBay-AGB |
| AT | **Shpock** | Flohmarkt-App DE/AT, Firmensitz Wien, stark geschrumpft [37] | keine gefunden | [unsicher] |
| AT | **Vinted** | DE und AT seit 2025 zu einem Markt verbunden (Teil 1) | wie DE | wie DE |

**Folgerung Schweiz:** Ricardo ist die einzige Schweizer Plattform mit einer Schnittstelle zum Einstellen für Drittanbieter. Die
Anmeldung läuft über Ricardo selbst, was zu „Daten nur lokal“ passt. Ein Partnerzugang ist aber ein Geschäftsgespräch mit SMG
(Antrag, Prüfung). Ob die alte API für neue Partner noch offen ist, ist [unsicher]. tutti und anibis: nur Kopierhilfe.

## 4. Schritt für Schritt: vom Foto zur Anzeige auf drei Plattformen

**Bestlösungen heute (DE, Fall eBay + Kleinanzeigen + Vinted):**

| Schritt | SellRaze (US) | Kleidio (DE) | clasify (DE) | Wiederwert-Ziel |
|---|---|---|---|---|
| 1 Foto | in App | in App/Web | in App | in App (vorhanden) |
| 2 KI-Felder | ja | ja | ja | ja (vorhanden) + je Plattform angepasst |
| 3 Konten verbinden | einmalig, eBay per OAuth, Rest per Erweiterung | keins nötig | einmalig, Login im eingebetteten Fenster; Kleinanzeigen nur mit PRO | eBay per OAuth (Stufe B); Ricardo per Partner-Login (Stufe C) |
| 4 Übergabe eBay | Knopf | Erweiterung füllt vor, Mensch klickt | geplant | **Knopf** (API) |
| 5 Übergabe Kleinanzeigen | – | Erweiterung füllt vor, Mensch klickt | Knopf (inoffiziell, PRO) | **Assistent: App öffnen + Kopierknöpfe + Album** |
| 6 Übergabe Vinted | – (nicht in EU) | Erweiterung füllt vor, Mensch klickt | Knopf (Risiko seit 10/2026) | **Assistent** |
| Klicks/Minuten je Artikel | wenige | mittel, nur am Computer | wenige | eBay wenige; sonst ca. 1–2 Min. je Plattform [unsicher, zu messen] |

Zum Vergleich: Manuelles Einstellen kostet nach einer französischen Schätzung 5–15 Minuten je Artikel und Plattform [27].

**Was wir auf dem iPhone legal nachbauen können:**

| Plattform | DE | AT | CH | Weg |
|---|---|---|---|---|
| eBay | ✔ Knopf | ✔ Knopf | ✔ Knopf (Kennung prüfen) | Offizielle API über den bestehenden Proxy (Teil 1, Stufe B) |
| Ricardo | – | – | ✔ Knopf, nur mit Partnervertrag | Ricardo-API, Login auf Ricardos Seite (Stufe C) |
| Kleinanzeigen | Assistent | – | – | App/Web öffnen, Album, Kopierknöpfe |
| Vinted | Assistent | Assistent | Assistent | dito; **keine** Automatik (AGB 10/2026) |
| willhaben | – | Assistent | – | dito |
| tutti/anibis | – | – | Assistent | dito |
| Facebook Marketplace | Assistent | Assistent | Assistent | dito (nur Partnerprogramm für Firmen) |

**Nicht nachbauen:** einen eingebetteten Browser, der sich mit dem Passwort des Nutzers bei Kleinanzeigen oder Vinted anmeldet und
Formulare ausfüllt (Weg von „Crosslisting“ und clasify). Gründe: Die AGB verbieten es (Vinted ausdrücklich, auch wenn der Nutzer selbst
klickt) [16]. Die Nutzerkonten wären gefährdet. Und Zugangsdaten bei uns widersprechen der Datenregel. Auch wenn clasify sagt, es sei
„abgestimmt“: Das gilt nur für Kleinanzeigen-PRO-Konten (gewerblich) und nicht für unsere Privatnutzer.

## 5. Empfehlung: So baut Wiederwert die Brücke

1. **„Einstell-Assistent“ als Kern (sofort, kein Server).** Je Artikel eine Liste der gewählten Plattformen. Je Plattform: Felder
   automatisch auf deren Regeln zugeschnitten (Titellänge, Zustandsbegriffe, Preisart, Fotoanzahl), Fotos als eigenes Album in der
   richtigen Reihenfolge, ein Knopf „Plattform öffnen“ und darunter große Kopierknöpfe **in der Reihenfolge des Plattform-Formulars**.
   Nach jedem Kopieren wird das Feld abgehakt, am Ende kommt „Als eingestellt markieren“. Das ist auf dem iPhone die gleiche Idee wie
   Kleidios „vorausfüllen, Mensch klickt“, nur ohne Computer.
2. **eBay per Knopf (kleiner Server = bestehender Proxy).** Wie SellRaze über die offizielle API, aber besser: vor dem Anlegen von
   Versandregeln im eBay-Konto deutlich fragen und eigene Regeln klar benennen („Wiederwert Standardversand“). So lässt sich der Ärger
   aus [6] vermeiden. Gilt für eBay.de und eBay.at.
3. **Schweiz später:** Ricardo-Partnerzugang anfragen; bis dahin Assistent für Ricardo, tutti und anibis.
4. **Kontrolle der Qualität:** Zeit je Plattform messen (Ziel: unter 2 Minuten mit dem Assistenten, gegenüber 5–15 Minuten von Hand [27]).
   Das wäre ein Befund mit Zahl für den Strang „Branchenführer“.

**Was der Inhaber entscheiden muss:**
- ob Wiederwert bewusst auf Automatik für Kleinanzeigen und Vinted verzichtet (Empfehlung: ja; Abgrenzung zu clasify über
  Regeltreue und Datenschutz);
- ob eBay-Kontoverbindung gebaut wird;
- ob Ricardo (CH) und willhaben (AT) angefragt werden (Geschäftskontakt, ggf. Vertrag);
- ob die Schweiz überhaupt Zielmarkt wird (Franken, andere Plattformen).

## Videos (Gemini-Auswertung)

- V1: „sell anything in SECONDS with @sellraze“, Werbeclip ca. 48 s: https://www.youtube.com/shorts/66PgqaoGJQ8
- V2: „SellRaze App Honest Review“, ca. 2:28: https://www.youtube.com/watch?v=srXYIhV75Xc
- V3: „Sellraze App Review 2025! (UPDATED Guide)“, ca. 1:10: https://www.youtube.com/watch?v=G2z-NPHAEYY
- Nicht abrufbar (403): MZcTj3LWT-4, KIGeuedEptk, jeTub3lijuU, UbteobZxsV4, Go4gJYn2F5A.

## Quellen

1. SellRaze Product Hunt: https://www.producthunt.com/products/sellraze
2. SellRaze App Store: https://apps.apple.com/us/app/-/id6455042085
3. SellRaze YC-Launch: https://www.ycombinator.com/launches/OhK-sellraze-sell-your-stuff-in-seconds
4. SellRaze Chrome-Erweiterung: https://chromewebstore.google.com/detail/sellraze-marketplace-cros/boddliddenilkmjjipicghgdcdapofhi
5. SellRaze Software-Verzeichnis: https://softwarefinder.com/ecommerce-software/sellraze ; https://www.toolify.ai/tool/sellraze
6. eBay-Forum „Sell raze shipping“: https://community.ebay.com/forum/seller-tools-57919/topic/sell-raze-shipping-451279/?focus_post=1694150
7. Facebook Marketplace Partnerships: https://developers.facebook.com/docs/marketplace/partnerships/ ; https://developers.secure.facebook.com/docs/marketplace/partnerships/itemAPI
8. Trustpilot SellRaze: https://nz.trustpilot.com/review/sellraze.com
9. Vendoo Marktplätze: https://vendoo.co/marketplaces
10. Vendoo-Erweiterung: https://chromewebstore.google.com/detail/vendoo-crosslist-extensio/mnampbajndaipakjhcbbaihllmghlcdf
11. Trustpilot Vendoo: https://uk.trustpilot.com/review/vendoo.co?page=10
12. List Perfectly Vinted: https://listperfectly.com/selling/list-perfectly-vinted-integration-compliant-crosslisting/
13. List Perfectly Preise (Vendoo-Vergleich): https://vendoo.co/vendoo-vs-listperfectly
14. Crosslist UK: https://crosslist.com/blog/best-cross-listing-apps-uk
15. Vergleiche Nifty/PrimeLister/Closo/OneShop: https://nifty.ai/post/nifty-vs-primelister ; https://crosslist.com/blog/best-crosslisting-apps-for-resellers ; https://resident.com/resource-guide/2026/11/24/6-best-vendoo-alternatives-crosslisting-software-for-2026
16. Crosslist zu Vinted: https://crosslist.com/blog/vinted-cross-listing
17. Sicherheit Crosslisting-Apps: https://crosslist.com/blog/are-cross-listing-apps-safe
18. Flyp: https://crosslist.com/blog/flyp-cost ; https://nifty.ai/post/flyp-review
19. „Crosslisting“ iOS-App: https://apps.apple.com/us/app/id1622734136
20. Kleidio: https://kleidio.com/
21. Kleidio Publish / Crosslisting: https://chromewebstore.google.com/detail/kleidio-publish/hkfanceghligfeboolafmhogdekdenpm ; https://kleidio.com/crosslisting
22. clasify App: https://clasify.com/en/app ; https://play.google.com/store/apps/details?id=com.clasify.app&hl=en
23. clasify Kleinanzeigen-Konto verbinden: https://clasify.com/business/help/kleinanzeigen-konto-verbinden
24. clasify Kleinanzeigen-API: https://clasify.com/business/kleinanzeigen-api ; https://kleinanzeigen-community.de/t/was-bei-clasify-gerade-passiert-neuausrichtung-als-multiplattform-provider-gatekeeper/2531
25. Kleinanzeigen-Enhanced: https://chromewebstore.google.com/detail/kleinanzeigen-enhanced-ze/ledhmcolmgjbkplfmppjfglgfpefmpbe ; https://kleinanzeigen-enhanced.de/en/
26. Listed AI: https://apps.apple.com/lu/app/listed-ai-anzeigen-ersteller/id6746462486?l=de-DE
27. Frankreich-Vergleiche: https://hackceleration.com/fr/labs/meilleur/logiciel-multi-publication-annonces ; https://margeoapp.com/blog/meilleur-app-revendeur-vinted-leboncoin
28. Crosslee: https://chromewebstore.google.com/detail/lgkgigalccacgeidcmipjnbnmlebnpof
29. Ricardo Marktführer: https://www.zunapro.com/switzerland/de/blog/ricardo-ch-marketplace-verkaeufer-guide
30. SMG Ricardo Second-Hand: https://swissmarketplace.group/media-release/ricardo-sees-post-christmas-boom-in-gift-resales/
31. Ricardo API Doku: https://help.ricardo.ch/hc/fr/articles/115002970529-Technical-documentation ; https://help.ricardo.ch/hc/fr/articles/115002970729-How-to-start-quickly
32. Ricardo Artikel einstellen per API: https://help.ricardo.ch/hc/fr/articles/115002433845-How-to-list-an-article
33. Ricardo Verkäufer/Partner: https://help.ricardo.ch/hc/en-ch/articles/115003832545-How-do-i-become-a-Ricardo-seller ; https://help.ricardo.ch/hc/en-ch/articles/20263328525084
34. Verkaufen in der Schweiz: https://thepoorswiss.com/de/sachen-verkaufen-online-schweiz/ ; https://swissmarketplace.group/wp-content/uploads/2025/10/251020_MM_Sustainabi-Report-2024_DE.pdf
35. Preso.ch/tutti: https://www.beobachter.ch/digital/presoch-kopiert-tutti-inserate-durfen-die-das-245115
36. eBay in der Schweiz: https://base.com/de-DE/blog/?p=19514 ; https://www.mckinsey.com/ch/our-insights/unlocking-switzerlands-potential-the-rise-of-online-marketplaces
37. Shpock: https://apps.apple.com/DE/app/id557153158 ; https://www.trendingtopics.eu/diese-startups-und-tech-firmen-bieten-gekuendigten-shpock-mitarbeitern-jobs-an
