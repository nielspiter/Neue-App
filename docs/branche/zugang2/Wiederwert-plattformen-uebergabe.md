# Wiederwert als „Meta-Anbieter“: Inserate an eBay, Kleinanzeigen, Vinted (und willhaben) weitergeben

Stand der Recherche: 7.12.2026. Methode: Websuche (Entwicklerdokus, AGB, Hilfeseiten, Foren, Anbieterseiten). Das direkte Abrufen
der Seiten war in dieser Umgebung gesperrt (developer.ebay.com, vinted.com usw. nicht erreichbar). Alle Aussagen stützen sich deshalb auf
Suchergebnisse mit Ausschnitten aus den genannten Quellen. **[unsicher]** heißt: nicht belegt oder nur aus Zweitquellen; vor dem Bauen im
Browser oder auf dem iPhone selbst nachprüfen.

## 1. Kurzfassung

- **Nur eBay hat eine offene Schnittstelle zum Einstellen**, die auch für Privatkonten taugt (Inventory API). Sie verlangt aber einen
  geheimen Schlüssel beim Anmelden, also einen kleinen Server. Den haben wir schon, nämlich den Cloudflare-Proxy. Außerdem braucht es
  einmalige Vorarbeiten im eBay-Konto des Nutzers.
- **Kleinanzeigen und willhaben** haben keine öffentliche Schnittstelle zum Einstellen. Ihre Nutzungsbedingungen verbieten Automatik,
  soweit die Quellen das zeigen.
- **Vinted** hat eine Schnittstelle nur für ausgewählte gewerbliche Pro-Verkäufer. Für Privatleute gibt es keine. Seit Oktober 2026
  geht Vinted nach Zweitquellen deutlich gegen fremde Crosslisting-Werkzeuge vor.
- **Empfehlung:** Ohne Server sofort einen „Einstell-Assistenten“ bauen: Fotos geordnet in ein eigenes Album, Felder je Plattform mit
  passenden Auswahlwerten vorbereiten, Kopieren per Tippen, die Verkaufsseite der Plattform per Knopf öffnen. Danach als einzige
  „echte“ Kontoverbindung eBay über den bestehenden Proxy anbinden. Keine Automatik für Kleinanzeigen, Vinted oder willhaben.

## 2. Übersicht Plattform × Möglichkeit

| Möglichkeit | eBay.de | Kleinanzeigen | Vinted | willhaben (AT) |
|---|---|---|---|---|
| Öffentliche Schnittstelle zum Einstellen | **Ja**, Inventory API (Sell APIs) [1][2] | **Nein**, nur Werbe-/Produktfeed für Anzeigenkunden [10][11] | **Nur Vinted Pro, auf Antrag, ausgewählte Firmen** [14][15] | **Nein gefunden** [unsicher] [20] |
| Für Privatverkäufer nutzbar | Ja, technisch. Voraussetzung: „Rahmenbedingungen“ (Business Policies) im Konto [3] | – | Nein (Pro setzt Gewerbe voraus) [16] | – |
| Kontoverbindung (OAuth) | Ja, Anmeldung über eBay, Schlüssel ca. 2 Std., Erneuerung ca. 18 Monate [4] | – | Pro: Zugangsschlüssel aus Portal [14] | – |
| Eigener Server nötig | **Ja, klein**: Token-Tausch braucht Client-Secret [4]. Dazu Pflicht-Adresse für Kontolöschungs-Meldungen oder Befreiung [6] | – | – | – |
| „Entwurf“ statt sofort live | Listing API `item_draft`: nur für freigegebene Partner [5] | – | – | – |
| Automatik/Bots laut AGB | Verboten ohne Erlaubnis („robot, spider, scraper … or other automated means“) [7] | Verboten ohne schriftliche Zustimmung („Crawler, Spider, Scraper oder andere automatisierte Mechanismen“), Ziffer 5 [12] [unsicher: Wortlaut über Zweitquelle] | Verboten: „external software tools (including … bots …)“ [17]. Seit 5.10.2026 strengere Durchsetzung [18][19] | Wortlaut nicht gefunden [unsicher] [21] |
| Verkaufsseite per Link öffnen | ja: `https://www.ebay.de/sl/sell` [unsicher] | ja: `https://www.kleinanzeigen.de/p-anzeige-aufgeben.html` [unsicher] | ja: `https://www.vinted.de/items/new` [unsicher] | ja: `https://www.willhaben.at/iad/anzeigenaufgabe` [22] (Zweitquelle) |
| Felder per Link vorausfüllen | Nicht dokumentiert, nur über die API | Nicht dokumentiert | Nicht dokumentiert | Nicht dokumentiert |

## 3. Die Plattformen im Einzelnen

### 3.1 eBay.de

**Schnittstelle.** Für neue Anbindungen empfiehlt eBay die REST-basierte Inventory API [8]. Der Ablauf:

1. Artikel anlegen (`createOrReplaceInventoryItem` mit Titel, Zustand, Merkmalen und Bild-Adressen).
2. Angebot anlegen (`createOffer`).
3. Angebot veröffentlichen (`publishOffer`). eBay gibt dann die Angebotsnummer zurück [3].

Fotos lädt man vorher über die Media API (`createImageFromFile`) zu eBay hoch und erhält eine Bild-Adresse. Erlaubte Formate sind unter
anderem JPG, HEIC und WEBP. Es gelten Mengengrenzen von 50 Hochladevorgängen je 5 Sekunden pro Nutzer [9]. Für die Kategorie gibt
es die Taxonomy API: `getCategorySuggestions` schlägt aus einem Stichwort Kategorien vor, `getItemAspectsForCategory` liefert die
Pflicht- und Wahlmerkmale samt erlaubter Werte [13]. Das passt gut zu „Auswahl statt Tippen“. Die Zustände sind feste Nummern, zum
Beispiel 1000 = Neu, 3000 = Gebraucht, 7000 = Als Ersatzteil/defekt. Sie hängen aber von der Kategorie und vom Marktplatz ab [23].
Die Grundgrenze liegt bei 2 Millionen Aufrufen pro Tag für die Inventory API [24]; für uns spielt sie keine Rolle.

**Hürden:**
- **Rahmenbedingungen:** Das eBay-Konto muss „Rahmenbedingungen“ (Business Policies) für Versand, Rückgabe und Zahlung haben, sonst
  scheitert `publishOffer`. Ein Standort (`merchantLocationKey`) ist ebenfalls Pflicht [3]. Ob ein *privates* eBay.de-Konto
  Rahmenbedingungen anlegen kann, ist nicht belegt [unsicher] [25]. Die Opt-in-Anfrage geht laut Doku auch per API (`optInToProgram`) [3].
  Das ist der wichtigste Punkt, der vor dem Bauen mit einem echten Privatkonto im Testsystem geprüft werden muss.
- **Server:** Der Tausch „Anmeldecode gegen Schlüssel“ und jede Erneuerung des Schlüssels brauchen Client-ID **und Client-Secret** [4].
  Das Secret darf nicht in die App. PKCE (das übliche Verfahren für Apps ohne Secret) wird in den Quellen nicht erwähnt [unsicher].
  → Der bestehende Cloudflare-Proxy kann den Tausch *ohne Speichern* erledigen: Code rein, Schlüssel raus, Speicherung nur im
  iPhone-Schlüsselbund. Das passt zur Regel „Proxy speichert nichts“.
- **Kontolöschungs-Meldungen:** Ohne eine https-Adresse für „Marketplace Account Deletion“ (oder eine Befreiung „I do not persist eBay
  data“) wird der Produktivschlüssel gesperrt. Entwickler berichten von hakeligen Befreiungsanträgen [6]. Auch das lässt sich im Worker lösen.
- **Entwicklerkonto:** Freischaltung laut eBay ca. 1 Werktag. Es gibt aber Berichte über automatische Ablehnungen [1][26].
- **„Entwurf an eBay übergeben“** (Listing API, `item_draft`, Nutzer prüft und veröffentlicht selbst in der eBay-App) wäre ideal.
  Diese Schnittstelle ist aber „Limited Release … only to select developers approved by business units“ [5]. Antrag möglich, Erfolg ungewiss.

**AGB.** Seit 20.1.2026 verbietet die eBay-Nutzervereinbarung ausdrücklich auch KI-Agenten. Grundsätzlich bleibt „any robot, spider,
scraper … or other automated means to access our Services“ ohne Erlaubnis verboten [7]. Die offizielle API ist genau diese Erlaubnis.
Browser-Automatik ist es nicht.

**Konkurrenz im Haus:** eBay überarbeitet das Einstellen per Foto mit KI in der eigenen App (Bericht vom 12.11.2026) [27].

### 3.2 Kleinanzeigen

- **Schnittstelle:** Keine öffentliche Schnittstelle zum Anzeigen-Einstellen. Die „Technical Documentation“ betrifft nur
  Werbe-/Produktfeeds für Anzeigenkunden [10]. Eine ältere Auskunft sagt, die API sei nicht öffentlich und werde intern für die eigenen
  Apps genutzt [11] [alt, unsicher]. Auch für PRO-Händler wurde kein Import gefunden; neu sind dort nur Vorlagen [28].
- **AGB:** Ziffer 5 (Fassung 17.2.2024) verbietet nach Zweitquellen „Crawler, Spider, Scraper oder andere automatisierte Mechanismen“
  ohne schriftliche Zustimmung [12]. Trotzdem gibt es Open-Source-Bots wie den „kleinanzeigen-bot“ (Konsole, stellt Anzeigen ein) [29]
  und Chrome-Erweiterungen (FlipFlow: Vinted → eBay/Kleinanzeigen) [30]. Belege für Sperren gerade wegen solcher Bots fanden sich nicht.
  Kleinanzeigen sperrt aber schon bei Logins von fremden Geräten/VPN wegen Verdacht auf Kontoübernahme [31]. Ein Dienst, der sich
  stellvertretend einloggt, ist deshalb doppelt riskant.
- **Konkurrenz:** Kleinanzeigen erstellt Anzeigen in der eigenen App per Foto mit KI (Titel, Beschreibung, Kategorie, Preisvorschlag) [32].
  Den reinen Textvorschlag kann Wiederwert also nicht als Alleinstellung verkaufen. Unser Vorteil ist „einmal erfassen, überall einstellen“.
- **Deep Link:** Der Link „Anzeige aufgeben“ ist sicher vorhanden; die genaue Adresse oben ist nicht belegt [unsicher]. Die App kennt
  App-Links (iOS-App-ID 382596778, Pfade `ebayk/…`) [33]. Ein dokumentiertes Vorausfüllen gibt es nicht.

### 3.3 Vinted

- **Schnittstelle:** „Vinted Pro Integrations“ kann Artikel anlegen, prüfen, ändern und löschen. Zugang gibt es nur „for a select few
  businesses“ über eine Freigabeliste. Dazu braucht es API-Kenntnisse, 4–6 Wochen Einrichtung und eine Zuordnung zu Vinteds
  Kategorien [14][15]. Pro setzt in Deutschland ein Gewerbe voraus [16]. **Für Wiederwert-Nutzer (Privatleute) nicht nutzbar.**
- **AGB:** Verbot externer Software („bots, scraping programs …“) [17]. Seit Oktober 2026 (EU ab 5.10.) wird das nach Anbieterblogs
  strenger durchgesetzt, auch wenn der Nutzer selbst auf „Veröffentlichen“ drückt. Die Folgen reichen je nach Quelle von einer
  Auszeit bis zur Sperre [18][19]. Crosslist.com nimmt keine neuen Vinted-Nutzer mehr auf [19]. List Perfectly betont, nichts
  automatisch zu veröffentlichen [34]. Die robots.txt untersagt automatisierte „transaktionale“ Aktionen [17].
- **Deep Link:** `vinted.de/items/new` [unsicher]. Auf der Webseite heißt der Knopf „Artikel verkaufen“ [35].

### 3.4 willhaben (Österreich)

- Keine öffentliche Schnittstelle für den Marktplatz gefunden. Es gibt nur Feed-Lösungen für Shops und eine Spezialschnittstelle mit
  landwirt.com [20] [unsicher]. AGB-Wortlaut zu Bots nicht gefunden. willhaben prüft Anzeigen teilautomatisch [21].
- Einstiegsseite `willhaben.at/iad/anzeigenaufgabe` (Zweitquelle) [22]. Versand über PayLivery mit der Post [36].
- Vinted verbindet Deutschland und Österreich bereits zu einem Markt [37]. Für Österreich deckt Vinted Mode also schon ab;
  willhaben ist ein sinnvoller Zusatz für Möbel, Technik und Haushalt.

## 4. Wie es die Crosslisting-Anbieter machen

| Anbieter | Technik | Plattformen DE | Risiko |
|---|---|---|---|
| Vendoo | Chrome-Erweiterung, die im angemeldeten Browser die Formulare bedient [38]; eBay vermutlich per API [unsicher] | eBay, Vinted u. a.; **kein Kleinanzeigen** [39] | Vinted-Regeln seit 10/2026 |
| List Perfectly | Erweiterung füllt Formulare, Nutzer veröffentlicht selbst [34] | Vinted (Beta), eBay; kein Kleinanzeigen | gering bis mittel |
| Crosslist | Web + Erweiterung; Vinted für Neukunden eingestellt [19] | eBay, Vinted u. a. | eigener Rückzug bei Vinted |
| FlipFlow, Ruit | Chrome-Erweiterung im angemeldeten Browser [30] | Vinted, eBay, Kleinanzeigen | AGB-Verstoß möglich |
| kleinanzeigen-bot | Skript, das den Browser fernsteuert [29] | Kleinanzeigen | AGB-Verstoß, Konto |

Muster: Außer bei eBay arbeiten **alle** mit Browser-Fernsteuerung, also mit einer Erweiterung am Computer. Das gibt es auf dem iPhone
nicht. Safari-Erweiterungen wären denkbar, verstoßen aber gegen dieselben AGB. Am riskantesten sind Dienste, die das Passwort auf
ihrem Server speichern und selbst handeln [40]. **Für Wiederwert ist das keine Option:** Es widerspricht „Daten nur lokal“ und gefährdet
Nutzerkonten, und Apple würde ein Werkzeug zur Umgehung fremder Bedingungen ablehnen können [unsicher].

## 5. Feld-Liste je Plattform (für Auswahllisten und Kopierhilfe)

| Feld | eBay.de | Kleinanzeigen | Vinted | willhaben |
|---|---|---|---|---|
| Titel | max. **80** Zeichen [41] | Länge nicht belegt [unsicher; vermutl. 65] | keine harte Grenze belegt [35] | nicht belegt |
| Beschreibung | lang, HTML möglich | max. **4.000** Zeichen [42] | keine harte Grenze belegt [35] | nicht belegt |
| Fotos | bis **24** [41] | bis **20** [43] (Blog) | bis **20** [35] | nicht belegt |
| Kategorie | Baum, per API vorschlagbar [13] | Baum (fest) | Baum, Mode-Schwerpunkt | Baum |
| Zustand | je Kategorie, z. B. Neu / Neu: Sonstige / Gebraucht / Als Ersatzteil–defekt (IDs 1000…7000) [23] | Neu mit Etikett, Neu, Sehr gut, Gut, In Ordnung, Defekt [44] | Neu mit Etikett, Neu ohne Etikett, Sehr gut, Gut, Zufriedenstellend [unsicher] | nicht belegt |
| Marke / Größe / Farbe | Artikelmerkmale je Kategorie (teils Pflicht) [13] | je Kategorie optional (Farbe, Material) [44] | Marke, Größe, Farbe, Material (Mode) [unsicher] | je Kategorie |
| Preis | Festpreis oder Auktion, Preisvorschlag möglich | Festpreis / **VB** / Zu verschenken [44] | Festpreis (Käufer kann Angebot machen) | Preis / VB [unsicher] |
| Versand | Versandart + Kosten (Rahmenbedingungen) [3] | „Versand möglich“ / Abholung; Paketgrößen bei Bezahlfunktion [unsicher] | Paketgröße klein/mittel/groß [unsicher] | Abholung / PayLivery [36] |
| Ort | Artikelstandort (PLZ) | PLZ Pflicht | – | PLZ |

Nutzbar für die App: Zustand intern einmal erfassen (z. B. 5 Stufen) und je Plattform auf deren Begriffe abbilden. Titel je Plattform
automatisch kürzen (eBay 80). Beschreibung für Kleinanzeigen auf 4.000 Zeichen begrenzen. Höchstens 20 Fotos, damit alle drei passen.

## 6. Möglichkeiten auf dem iPhone ohne Server

| Baustein | Machbar? | Anmerkung |
|---|---|---|
| Teilen-Blatt mit Fotos und Text | Ja (UIActivityViewController) | Ob die Plattform-Apps geteilte Fotos direkt in „Verkaufen“ übernehmen, ist nicht belegt [unsicher]. Selbst testen. |
| Fotos geordnet in eigenes Album „Wiederwert – Artikel X“ | Ja (Photos-Rahmen, Album anlegen) | Braucht Schreibrecht für die Mediathek („nur hinzufügen“ genügt). In der Plattform-App wählt man dann das Album. |
| Zwischenablage je Feld („Titel kopieren“, „Beschreibung kopieren“) | Ja | Mit Ablaufzeit und „nur dieses Gerät“ (`expirationDate`, `localOnly`) [45]. iOS zeigt beim Einfügen ggf. einen Hinweis. |
| Knopf „Bei Kleinanzeigen einstellen“ öffnet Verkaufsseite | Ja, über Web-Adresse; öffnet die App, falls sie Universal Links dafür hat [unsicher] | Kein Vorausfüllen. |
| Eigene Tastatur, die Felder nacheinander einfügt | Technisch ja (Tastatur-Erweiterung) | Apple 4.4.1: Tastatur muss echte Eingabefunktion bieten und auch ohne „Voller Zugriff“ tippen können. Auf die Daten der Haupt-App greift sie nur über eine App Group zu, und das braucht unter iOS 26 „Vollen Zugriff“ [46]. Das schreckt viele Nutzer ab. Aufwand hoch, Prüfrisiko mittel. **Später, nicht zuerst.** |
| „Kopier-Leiste“ als Bild-in-Bild/Live-Activity | Eingeschränkt | Live Activity kann Text anzeigen, aber nicht kopieren [unsicher]. |

## 7. Empfehlung in Stufen

### Stufe A – sofort, ohne Server (Aufwand ca. 1–2 Wochen, Risiko gering)
„Einstell-Assistent“ je Plattform:
1. Nutzer wählt Plattformen (eBay, Kleinanzeigen, Vinted, willhaben in AT).
2. Wiederwert passt Titel, Beschreibung, Zustand, Preisart und Kategorie-Vorschlag je Plattform an (Auswahllisten, Längen aus Abschnitt 5).
3. Fotos werden in der richtigen Reihenfolge in ein Album gelegt.
4. Ein Bildschirm „Schritt für Schritt“: Knopf „Plattform öffnen“, daneben große Kopier-Knöpfe in der Reihenfolge des Formulars der Plattform.
5. Häkchen „eingestellt“ je Plattform, lokal gespeichert (passt zur Datenregel).

Kein AGB-Problem: Der Mensch stellt selbst ein, Wiederwert ist nur Schreibhilfe. Erfüllt den Wunsch „1:1 übernehmen, Auswahl statt
Tippen“ zu etwa 80 %. Vor dem Bau die vier Verkaufs-Adressen auf einem iPhone testen (öffnet sich App oder Webseite?).

### Stufe B – mit kleinem Server (Aufwand ca. 3–5 Wochen, Risiko mittel)
**eBay direkt einstellen** („Konto verbinden“ → „Bei eBay einstellen“):
- Cloudflare-Worker (bestehender Proxy) um eBay-Anmeldung erweitern: Code-Tausch, Schlüssel-Erneuerung, Kontolöschungs-Adresse.
  Nichts speichern, Schlüssel nur im iPhone-Schlüsselbund.
- In der App: Kategorie-Vorschlag und Pflichtmerkmale über eBay holen, Fotos zu eBay hochladen, Angebot veröffentlichen.
- Fallstrick prüfen: Funktioniert das mit einem privaten eBay.de-Konto (Rahmenbedingungen, Standort)? Falls nicht, bleibt für eBay
  Stufe A.
- Datenblatt der App und Datenschutzerklärung erweitern (Daten gehen an eBay, Schlüssel liegen auf dem Gerät).

### Stufe C – später / nur mit Vertrag
- eBay Listing API (Entwurf an eBay übergeben) beantragen. Das wäre die eleganteste Lösung ohne Rahmenbedingungen-Hürde.
- Kleinanzeigen und willhaben direkt nach einer Partner-Schnittstelle fragen (Geschäftskontakt). Ohne schriftliche Zustimmung keine Automatik.
- Vinted: Nur über Vinted Pro, und das passt nicht zu Privatnutzern. Nicht weiter verfolgen.
- Eigene Tastatur als Komfort-Zusatz, wenn Stufe A gut angenommen wird.

### Was der Inhaber entscheiden muss
- **Geld:** eBay-Entwicklerkonto kostenlos [1]. Der Worker läuft im bestehenden Cloudflare-Konto, voraussichtlich ohne Mehrkosten [unsicher].
- **Verträge:** eBay-API-Lizenz akzeptieren (Firma/Person als Vertragspartner) [26]. Ob ein Antrag für die Listing API gestellt
  wird und ob Kleinanzeigen/willhaben angeschrieben werden.
- **Recht:** Datenschutzerklärung und App-Datenblatt (Übermittlung an eBay). Klare Linie „keine Automatik bei Kleinanzeigen/Vinted/
  willhaben“, um Nutzerkonten nicht zu gefährden. Hinweis an Nutzer, dass Gewerbliche bei eBay/Vinted eigene Pflichten haben.
- **Marke:** Plattform-Namen und Logos nur beschreibend nutzen („für eBay“), keine Logos ohne Erlaubnis [unsicher].

## Quellen

1. eBay Developers, Get started / Registrierung: https://developer.ebay.com/develop/guides/get-started-with-ebay-apis
2. eBay Inventory API: https://developer.ebay.com/develop/api/sell/inventory_api.md
3. eBay Publishing offers / Business Policies: https://developer.ebay.com/api-docs/sell/static/inventory/publishing-offers.html ; https://www.developer.ebay.com/api-docs/sell/static/seller-accounts/business-policies.html
4. eBay OAuth (Code-Tausch mit Client-ID/Secret, RuName, Lebensdauer): https://developer.ebay.com/api-docs/static/oauth-auth-code-grant-request.html ; https://developer.ebay.com/api-docs/static/oauth-redirect-uri.html ; https://community.ebay.com/t5/eBay-APIs-Talk-to-your-fellow/How-to-generate-a-new-refresh-token/m-p/33899955
5. eBay Listing API (Limited Release, item_draft): https://central.ballerina.io/ballerinax/ebay.listing/latest ; https://developer.ebay.com/cms/files/connect-2020/consumerselling.pdf ; https://github.com/zVPS/ebay-sell-listing-php-client/blob/HEAD/docs/Model/ItemDraftResponse.md
6. eBay Marketplace Account Deletion: https://developer.ebay.com/develop/guides/sell/marketplace-user-account-deletion ; https://community.ebay.com/forum/ebay-developers-program-57950/topic/new-keyset-disabled-as-non-compliant-requesting-exemption-474102/
7. eBay-Nutzervereinbarung / Agenten-Verbot 2026: https://www.ebay.com/help/policies/member-behaviour-policies/user-agreement?id=5414 ; https://www.theregister.com/2026/01/22/ebay_updates_legalese_to_ban/
8. eBay Listing creation guide: https://www.developer.ebay.com/develop/guides/sell/listing-creation
9. eBay Media API: https://www.developer.ebay.com/api-docs/commerce/media/resources/image/methods/createImageFromFile ; https://www.developer.ebay.com/api-docs/sell/static/inventory/managing-image-media.html
10. Kleinanzeigen Technical Documentation (Werbung): https://ads.kleinanzeigen.de/en/support/documentation
11. Stack Overflow (Archiv) zur Kleinanzeigen-API: https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/43802316/ebay-kleinanzeigen-api-access-ebay-classifieds-germany
12. Kleinanzeigen-AGB Ziffer 5 (Zweitquellen): https://github.com/expositions/kleinanzeigen-mcp ; https://quanticdata.io/blog/kleinanzeigen-proxies/
13. eBay Taxonomy API: https://www.developer.ebay.com/api-docs/sell/taxonomy/resources/category_tree/methods/getCategorySuggestions ; https://www.edp.ebay.com/api-docs/sell/taxonomy/resources/category_tree/methods/getItemAspectsForCategory
14. Vinted Pro Integrations Doku: https://pro-docs.svc.vinted.com
15. Vinted Pro Integrations: https://vinted.co.uk/pro/integrations
16. Vinted Pro Gewerbe (Zweitquelle): https://fripio.app/de/blog/vinted-pro-gewerblich ; https://www.vinted.com/help/918
17. Vinted AGB (ältere Fassung) und robots.txt: https://www.vinted.com/old-terms-and-conditions ; https://www.vinted.co.uk/robots.txt
18. Vinted-Bedingungen Oktober 2026 (Zweitquellen): https://vintsnap.app/guides/vinted-terms-october-2026-private-sellers/ ; https://www.resylr.com/blog/best-vinted-crosslisting-apps-for-resellers/
19. Crosslist zu Vinted: https://crosslist.com/blog/vinted-cross-listing ; https://crosslist.com/blog/does-vinted-allow-resellers
20. willhaben-Feeds/Schnittstelle: https://store.shopware.com/en/os-at26624803841m/marketplace-feeds-google-geizhals-willhaben-landwirt.html ; https://company.landwirt.com/wp-content/uploads/2024/07/Schnittstellenbeschreibung-V2.0.9.pdf
21. willhaben Nutzungsbedingungen (PDF, älter): https://a.storyblok.com/f/166916/x/7a05539665/nutzungsbedingungen.pdf
22. willhaben Anzeigenaufgabe (Zweitquelle): https://lobehub.com/skills/openclaw-skills-willhaben
23. eBay Condition IDs: https://developer.ebay.com/api-docs/sell/static/metadata/condition-id-values.html
24. eBay API call limits: https://developer.ebay.com/develop/get-started/api-call-limits
25. eBay.de Rahmenbedingungen: https://www.ebay.de/verkaeuferportal/angebote/rahmenbedingungen
26. eBay API-Lizenzvereinbarung: https://developer.ebay.com/develop/api-license-agreement ; https://community.ebay.com/forum/ebay-developers-program-57950/topic/developer-account-registration-and-appeal-auto-rejected-requesting-manual-review-465974/
27. eBay KI-Foto-Einstellen: https://www.techbook.de/shop-pay/shops-marktplaetze/ebay-angebot-ki-foto
28. Kleinanzeigen PRO Neuerungen: https://retail-news.de/kleinanzeigen-pro-neue-funktionen/
29. kleinanzeigen-bot: https://github.com/Second-Hand-Friends/kleinanzeigen-bot ; https://sourceforge.net/p/kleinanzeigen-bot
30. FlipFlow / Ruit (Chrome): https://chromewebstore.google.com/detail/flipflow/ocbfaaophchajmdlmgdkbeehlookbene ; https://chromewebstore.google.com/detail/hefanceoeobjfgbfgpglobdngmfeeceb
31. Kontosperren Kleinanzeigen: https://www.computerbase.de/forum/threads/kleinanzeigen-sperrt-mein-account.2245579/ ; https://www.giga.de/tech/kleinanzeigen-konto-gesperrt-oder-eingeschraenkt-und-jetzt--01K09Q4C710K6Z2Z7AXKBNERSN
32. Kleinanzeigen KI per Foto: https://www.mobiflip.de/kleinanzeigen-fuehrt-ki-gestuetzte-anzeigenerstellung-per-foto-ein/amp/ ; https://www.mobiflip.de/?p=495467
33. Kleinanzeigen App-Links (ios-app:/382596778/ebayk): https://www.kleinanzeigen.de/ios-app:/382596778/ebayk/s-seite:5
34. List Perfectly Vinted: https://listperfectly.com/selling/list-perfectly-vinted-integration-compliant-crosslisting/ ; https://help.listperfectly.com/en/articles/13187498-vinted-is-now-available-in-list-perfectly-beta-guide
35. Vinted Hilfe Hochladen/Fotos: https://www.vinted.co.uk/help/4/375-uploading-step-by-step ; https://www.vinted.com/help/48 ; https://www.t-online.de/leben/alltagswissen/id_100477826/wie-funktioniert-vinted-gebrauchte-kleidung-kaufen-und-verkaufen.html
36. willhaben PayLivery: https://www.leadersnet.at/news/100169,willhaben-und-post-bauen-ihre-paylivery-zusammenarbeit-weiter.html
37. Vinted verbindet DE/AT: https://ecommercegermany.com/blog/vinted-connects-germany-and-austria/
38. Vendoo Chrome-Erweiterung: https://chromewebstore.google.com/detail/vendoo-crosslist-extensio/mnampbajndaipakjhcbbaihllmghlcdf
39. Vendoo Marktplätze: https://vendoo.co/marketplaces ; https://help.vendoo.co/eu/en/articles/8856209-which-marketplaces-does-vendoo-support
40. Sicherheit von Crosslisting-Apps: https://crosslist.com/blog/are-cross-listing-apps-safe
41. eBay Verkäuferportal (80 Zeichen, 24 Fotos): https://www.ebay.de/verkaeuferportal/angebote
42. Kleinanzeigen 4.000 Zeichen: https://www.it-recht-kanzlei.de/ebay-kleinanzeigen-rechtstexte.html
43. Kleinanzeigen 20 Bilder (Blog): https://de.wix.com/blog/beitrag/auf-ebay-kleinanzeigen-verkaufen
44. Kleinanzeigen Zustandsfilter/VB: https://www.kleinanzeigen.de/android-app:/com.ebay.kleinanzeigen/ebayk/s-+global.farbe:silber+global.zustand:defect ; https://www.vodafone.de/business/blog/ebay-kleinanzeigen-gewerblich-97116/
45. Apple UIPasteboard Optionen: https://developer.apple.com/documentation/uikit/uipasteboard/optionskey.md
46. Apple Review Guidelines 4.4.1 / Tastatur Voller Zugriff: https://developer.apple.com/app-store/review/guidelines/ ; https://developer.apple.com/documentation/uikit/configuring-open-access-for-a-custom-keyboard.md ; https://developer.apple.com/forums/thread/843118
