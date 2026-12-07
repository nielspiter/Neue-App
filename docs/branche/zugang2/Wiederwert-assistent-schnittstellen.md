# Teil 3: Vertiefung – Assistent (Weg 1), offizielle Schnittstellen (Weg 2), Empfehlung

Stand 7.12.2026. Baut auf `recherche.md` und `recherche-teil2.md` auf und wiederholt deren Inhalt nicht. Methode: Websuche,
App-Store-Seiten (apps.apple.com war als einzige Quelle direkt abrufbar) und 4 YouTube-Videos (über Gemini ausgewertet).
Nicht direkt abrufbar waren kleidio.com, chromewebstore.google.com, ebayinc.com, techbook.de, giga.de und themen.kleinanzeigen.de.
Dazu gibt es nur Suchauszüge. **[unsicher]** = nicht belegt oder nur Herstellerangabe. Belegstärke: **B** = belegt (Primärquelle),
**W** = wahrscheinlich (Indiz oder Zweitquelle), **U** = unsicher.

## Kurzfassung

1. Auf dem iPhone gibt es **keinen** Anbieter, der Kleinanzeigen oder Vinted vorausfüllt. Alle iPhone-Apps lösen es mit **Kopieren pro
   Feld und „App öffnen“** (Listed AI, PreLoved AI, VintSnap, AI Listing Assistant, Sell AI) [A1–A5]. Echtes Vorausfüllen gibt es nur am
   Computer über Chrome-Erweiterungen (Kleidio Publish, Kleinanzeigen-Enhanced, List Perfectly) [A6–A8].
2. Die stärkste Konkurrenz sind die Börsen selbst. Die Kleinanzeigen-App macht aus einem Foto Titel, Kategorie und Beschreibung und
   schätzt seit 11/2026 auch den Preis [A9–A11]. eBay bietet in Deutschland seit 11/2026 „Kamera zuerst“ für Privatverkäufer an, mit
   Preisempfehlung [A12]. Für Vinted wurde keine eigene Foto-KI gefunden [U] [A13].
3. **Offizielle Einstell-Schnittstellen für jeden Entwickler gibt es nur bei eBay.** Etsy hat eine, aber für fremde Shops nur nach
   manueller Prüfung („Commercial Access“) [B1]. Vinted, Ricardo und Facebook öffnen sie nur für Firmen oder Partner [B2–B4]. Kleinanzeigen,
   willhaben, Shpock, tutti und anibis haben keine gefundene Schnittstelle [B5–B7].
4. Alle großen Crosslister (Crosslist, Closo, Vendoo, Nifty, SellRaze) nutzen für eBay die **offizielle API mit Kontofreigabe**. Für
   alle anderen Börsen arbeiten sie mit Browser-Erweiterungen [B8–B12].
5. Für eBay braucht Wiederwert keine Sonder-Zustimmung von eBay, solange es bei normalen Aufrufmengen bleibt. Die offene Frage sind die
   Rahmenbedingungen privater eBay.de-Konten. Ausweg: die ältere Trading API mit Versand- und Rückgabeangaben direkt im Angebot [C1–C3] [W].
6. **Anmeldung:** Am einfachsten ist auf dem iPhone, sich gar nicht bei den Börsen anzumelden. Wiederwert öffnet die Börsen-App, in der
   der Nutzer schon eingeloggt ist. Nur für eBay kommt einmalig ein OAuth-Systemfenster dazu (gilt bis zu 18 Monate). Einrichtung
   insgesamt ca. 5–8 Tipper (Teil D).

## Teil A – Weg 1 „Assistent“

### A.1 Anbieter × Merkmal

| Anbieter | Plattform | Börsen | Fotos zur Börse | Texte zur Börse | Auswahlfelder | Preisvorschlag | Preis | Bewertung |
|---|---|---|---|---|---|---|---|---|
| **Listed AI** (WIL7, Paris) | iOS 17.6+, Android | 49-Plattform-Katalog; Kleinanzeigen, Vinted, eBay, Shpock genannt | Nutzer lädt selbst hoch; Hintergrund-Entferner auf dem Gerät | „Copy and open in…“: kopiert und öffnet die Börsen-App | KI-Text, keine Börsen-Auswahllisten belegt | Preisspanne | gratis mit Werbung; Pro 4,99 €/Woche, 6,99 €/Monat, 59,99 €/Jahr | DE-LU 4,6 (42), US 4,0 (11) [A1] |
| **PreLoved AI** (UK) | iOS | nur Vinted | KI-Modellfotos im App-Album, Export nicht genannt | Kopieren je Feld + Knopf „Sell on Vinted“ | KI erkennt Marke, Größe, Stoff, Farbe, Zustand | nicht erwähnt | 1 Inserat/Monat gratis; 4,99–29,99 £/Monat | 4,2 (28) [A2] |
| **VintSnap** (PL) | iOS 16.4+ | nur Vinted | Speichern in Kamerarolle | Kopierknopf je Feld; geführtes Einfügen Schritt für Schritt | Marke, Größe, Farbe, Zustand per KI; Kategorie wählt Nutzer; Paketgröße-Vorschlag | „Quick / Fair / Max“ | Guthaben: 20 für 2,99 $ | 4,3 (29) [A3] |
| **AI Listing Assistant** | iOS | nur Vinted | bis 5 Bilder, keine Übergabe | Kopieren je Feld | nicht beschrieben | ja | 1/Tag gratis; 34,99 $/Jahr | 4,9 (17) [A4] |
| **Sell AI** (UK) | iOS | Vinted, Depop, eBay, Grailed, Etsy u. a. | Album „Sell“ in Fotos | Kopieren, Verkaufsseite öffnen, Teilen; **eBay: 1 Tipper, Konto verbunden** | Marke aus Suchliste, Größe, Zustand, Material | marktbasierte Spanne | 6,99 $/Monat | 4,4 (7) [A5] |
| **List My Closet** | iOS + Laptop-Erweiterung | Vinted, eBay, Poshmark u. a. | über Erweiterung | über Erweiterung (Rechte für alle Webseiten) | Marke, Größe, Zustand | Spanne | 9,99 $/Monat | 4,3 (12) [A14] |
| **Kleidio** (DE) | Web, Windows-Programm, Chrome/Edge-Erweiterung | Vinted, Kleinanzeigen, eBay, Marko; willhaben geplant | Erweiterung trägt Fotos ein | **Erweiterung füllt das Formular, Nutzer klickt** | Kategorie, Marke, Größe, Zustand, Preis werden eingetragen | DE-Spanne aus eigener Verkaufsdatenbank (Zahl erst ab 15 Verkäufen) | Pro 14,99 €/Monat; 7 Tage Test [U] | keine unabhängigen Bewertungen [A6][A15] |
| **Kleinanzeigen-Enhanced** | Chrome | Kleinanzeigen (+ Übertragung zu eBay, Vinted) | Erweiterung lädt hoch | KI füllt den Editor | Titel, Kategorie, Art, Marke, Größe, Farbe, Zustand, Preis (VB) | ja | ab 4,99 €/Monat | – [A7][V1] |
| **JustSell.it** (DE) | iOS | „alle Plattformen“ | – | Kopieren | Marke, Größe, Zustand per KI | [U] | [U] | Store-Seite nicht abrufbar (404) [A16] |
| **Kleinanzeigen-KI** (eigen) | Kleinanzeigen-App iOS + Android | Kleinanzeigen | direkt | direkt | Kategorie, Titel, Beschreibung; nur das 1. Foto wird ausgewertet [W] | seit 11/2026 [W] | gratis | App 4,7 (ca. 4 Mio.) [A9–A11] |
| **eBay Magical Listing** (eigen) | eBay-App | eBay | direkt | direkt | Titel, Kategorie, Artikelmerkmale | ja | gratis | 800.000 KI-Angebote/Tag [A12] |
| **Vinted** (eigen) | – | – | – | – | keine eigene Foto-KI gefunden; Vinted zeigt aber eine eigene Preisspanne [V3] | – | – | [U] [A13] |

Typische Schwächen laut Rezensionen: Vinted-Übertragung bei Listed AI „leer“ (der Entwickler verweist auf die Plattform-Regeln),
Werbung trotz Pro, Spam nach der Anmeldung [A1]. SellRaze: Abstürze, verlorene Fotos, doppelte Inserate [A17].
List My Closet: Erweiterung mit Zugriff auf alle Webseiten [A14].
**Kein iPhone-Anbieter bildet die Auswahllisten der Börse wörtlich ab** (z. B. Vinted-Zustandsbegriffe oder Kleinanzeigen-Kategorienpfad).
Das ist die Lücke.

### A.2 Schritte bis zur Anzeige (Vinted, ein Artikel)

| Weg | Schritte | Tipper/Klicks | Beleg |
|---|---|---|---|
| ChatGPT + Vinted-App (Basis) | 5 Fotos in ChatGPT, Prompt tippen, Titel kopieren, App wechseln, Fotos erneut wählen, einfügen, zurück, Beschreibung kopieren, einfügen, 7 Auswahlfelder, veröffentlichen | ca. 25–35 plus Tippen; 4:36 Min. Video | [V3] |
| iPhone-Kopier-App (VintSnap, PreLoved) | Foto → KI → je Feld „kopieren“ → Vinted öffnen → Fotos wählen → einfügen → Auswahlfelder → veröffentlichen | nicht gezählt; vermutlich ca. 20–30 [U] | [A2][A3] |
| Kleinanzeigen-Enhanced (Computer) | „Mit KI inserieren“, Fotos wählen, Stichworte, „KI-Vorschlag & Editor“, (Anzeige aufgeben) | **4–5 Klicks** + Dateiauswahl; 1:05 Min. | [V1][V2] |
| Kleidio Publish (Computer) | Artikel in Kleidio, Erweiterung starten, Formular gefüllt, „Anzeige aufgeben“ | nicht belegt [U] | [A6] |
| Kleinanzeigen-App mit eigener KI | Foto, KI-Vorschlag prüfen, Preis, veröffentlichen | nicht belegt [U] | [A9] |

Manuell kostet ein Inserat nach einer französischen Schätzung 5–15 Min. je Börse (Teil 2, [27]).

## Teil B – Weg 2 „Offizielle Schnittstelle“

### B.1 Börse × Zugang

| Börse | Für Privatverkäufer-Apps | Nur gewerblich/Partner | Keine | Stärke | Beleg |
|---|---|---|---|---|---|
| eBay | **ja**: Sell APIs, OAuth, Developer Program (Freischaltung ca. 1 Werktag) | Listing API `item_draft` nur für ausgewählte Partner | | B | [C4][C5] |
| Etsy | eigener Shop: ja (Personal Access) | fremde Shops: „Commercial Access“, manuelle Prüfung, „nicht garantiert“ | | B | [B1] |
| Vinted | | Pro + Freigabeliste, 4–6 Wochen Einrichtung, Start mit 500 Artikeln | | B | [B2] |
| Ricardo (CH) | | Partner-ID / Shops-API mit Handelsregister | | W | [B3] |
| Facebook Marketplace | | Partner Item/Seller API | | B | [B4] |
| Kleinanzeigen | | | alte API „nicht mehr nutzbar“, nur Werbe-Feeds; kein Partnerprogramm gefunden | W | [B5] |
| willhaben | | evtl. „Marktplatz-Shop-Schnittstelle“ über den Vertrieb | | U | [B6] |
| Shpock | | | nichts gefunden | U | – |
| tutti / anibis | | | nichts gefunden (nur Scraper) | U | [B7] |

### B.2 Anbieter × Börse

Kürzel: **API** = offizielle Schnittstelle, **Erw** = Erweiterung oder Automatik im Browser, **Vor** = vorausfüllen, Mensch klickt,
**Kop** = kopieren, **–** = nicht unterstützt. In Klammern die Belegstärke.

| Anbieter | eBay | Kleinanz. | Vinted | willhaben | Ricardo | Etsy | FB | Shpock | tutti |
|---|---|---|---|---|---|---|---|---|---|
| SellRaze | API (W) [B12] | – | – | – | – | – | Erw (B) | – | – |
| Closo | API (B) [B9] | – | Erw (B) | – | – | – (U) | – (U) | – | – |
| List Perfectly | U | – | Vor (B) [A8] | – | – | Erw (U) | Erw (W) | – | – |
| Vendoo | API (W): „grant Vendoo permission“ [B10] | – | Erw (B) | – | – | Erw (U) | Erw (W) | – | – |
| Crosslist | API (B): „through eBay's API“ [B8] | – | Erw, für Neukunden gestoppt (B) | – | – | Erw (U) | Erw (U) | – | – |
| Kleidio | Vor (B) | Vor (B) | Vor (B) | geplant | – | – | – | – | – |
| clasify | geplant | Login im eingebetteten Fenster, „abgestimmt“ nur PRO (W) | experimentell (W) | experimentell (W) | – | – | – | – | – |
| Listed AI | Kop (B) | Kop (B) | Kop (B) | Kop (W) | Kop (U) | Kop (U) | Kop (W) | Kop (B) | Kop (U) |
| FlowDino | Erw (W) | – | Erw (W) | – | – | Erw (W) | – | – | – |
| Flyp | API (W): „authentication token“ [B13] | – | U | – | – | Erw (U) | Erw (U) | – | – |
| Nifty | API (B): „uses the eBay API“ [B11] | – | – | – | – | U | – | – | – |
| Sell AI / eProfit / Sell It! | API (W/B) [A5][A18] | – | Kop | – | – | Kop | – | – | – |

Belege für eBay-Kontofreigaben: Crosslist („in the pop-up log in … approve the connection“ und drei Rahmenbedingungen nötig,
„sonst kann externe Software nicht über eBays API zugreifen“), Closo („eBay and Shopify are API-connected, so they run server-side“),
SellRaze (eBay-Forum: Drittanbieter-Freigabe entziehen) [B8][B9][B12]. Eine öffentliche eBay-Partnerliste mit diesen Namen
wurde nicht gefunden. Die frühere „Compatible Application Check“ heißt heute „Application Growth Check“ und betrifft nur höhere
Aufrufmengen [C6].

## Teil C – Das Beste aus allen Welten

### C.1 Weg 1 auf dem iPhone besser als alle

Was es nirgends gibt und Wiederwert bauen kann:
1. **Felder in den Wörtern der Börse.** Zustand, Kategorie-Pfad, Paketgröße, VB/Festpreis stehen genau so da, wie die Börse sie
   anzeigt. Der Nutzer tippt dann nur noch dasselbe Wort an. Das sind 2 Tipper je Auswahlfeld, ohne Nachdenken.
2. **Fotos fertig sortiert.** Beim Tipper auf „Bei X einstellen“ legt Wiederwert die Fotos gleich als neueste Bilder ab, im Album
   „Wiederwert“, in der Reihenfolge des besten ersten Fotos. Höchstens 20 Fotos. Das erste Foto ist das, welches die
   Kleinanzeigen-KI auswertet.
3. **Ein Tipper kopiert und öffnet zugleich.** Der Titel liegt sofort in der Zwischenablage (nur auf diesem Gerät, mit Ablaufzeit).
   Die Börsen-App öffnet sich.
4. **Rücksprung mit Weiterkopieren.** Mit dem iOS-Zurück-Link oben links gelangt man zu Wiederwert. Dort steht das nächste Feld schon
   als großer Knopf bereit: „Beschreibung kopieren und zurück zu Vinted“. Ob das erneute Öffnen den Formularstand der Börsen-App
   behält, muss getestet werden [U].
5. **Weniger Felder zum Kopieren.** Bei Kleinanzeigen setzt die Börsen-KI den Titel ohnehin. Wiederwert kopiert dann nur die
   Beschreibung mit Zustand und Maßen [W].
6. **Später: eigene Tastatur.** Sie fügt Titel und Beschreibung nacheinander ein, ohne App-Wechsel (Teil 1, Abschnitt 6).

| Börse | Weg | Geschätzte Tipper je Artikel |
|---|---|---|
| Vinted | 1 (öffnen+Titel) + 1 (Verkaufen) + 1 (Album) + n Fotos + 2 (Titel einfügen) + 4 (Beschreibung: zurück, kopieren, einfügen) + 7×2 (Auswahlfelder) + 1 (Hochladen) | **ca. 24 + n**, kein Tippen [U, messen] |
| Kleinanzeigen | 1 + 1 + n Fotos + Börsen-KI übernehmen (1) + 4 (Beschreibung) + Preis/VB (2–3) + PLZ/Versand (2) + 1 | **ca. 13 + n** [U] |
| willhaben, tutti, Ricardo, Shpock | wie Kleinanzeigen, ohne Börsen-KI: + 4 (Titel) | **ca. 15–20 + n** [U] |
| eBay (Weg 2) | einmalig verbinden (ca. 4); je Artikel: „Bei eBay einstellen“, Prüfseite, „Jetzt einstellen“ | **2–3** |

Messziel: unter 2 Min. je Börse statt 5–15 Min. Das wäre ein Befund für den Strang „Branchenführer“. Vor dem Bau auf dem iPhone prüfen:
Öffnet `vinted.de/items/new` die App? Nimmt die Vinted-App Fotos über das Teilen-Blatt an? [U] [A13]

### C.2 Weg 2 eBay: was nötig ist und wer zustimmen muss

| Baustein | Was genau | Zustimmung von eBay nötig? | Beleg |
|---|---|---|---|
| Entwicklerkonto | Registrierung; Freischaltung ca. 1 Werktag, Ablehnungen kommen vor | **Ja (Formsache)** | [C4] |
| API-Lizenzvereinbarung | per Klick annehmen; eBay kann sie ändern oder den Zugang beenden | Nein (nur annehmen) | [C7] |
| Produktiv-Schlüssel | startet gesperrt, bis die Kontolöschungs-Frage beantwortet ist | Nein, wenn eine Melde-Adresse besteht | [C8] |
| Kontolöschungs-Meldungen | https-Adresse, die eBays Prüfcode beantwortet (Cloudflare-Worker). Befreiung nur, wenn man keine eBay-Daten speichert; Berichte über gesperrte Schlüssel trotz Antrag | Adresse: nein. Befreiung: wird geprüft | [C8][C9] |
| OAuth (Anmeldung des Nutzers) | Authorization Code mit RuName. Der Tausch braucht das Client-Secret, eBay empfiehlt dafür ein Backend. **Kein PKCE** gefunden | Nein | [C10] |
| Rechte (Scopes) | `sell.inventory`, `sell.account` (Rahmenbedingungen) [W] | Nein (Standard-Scopes) | [C10] |
| Rahmenbedingungen | Inventory API verlangt sie. Opt-in per API `optInToProgram`. Ohne Opt-in Fehler 20403 „not eligible for Business Policy“. Bei eBay.de laut Community-Antwort späte Aktivierung „nur in Ausnahmefällen“ [alt, U] | Nein, aber Konto des Nutzers muss teilnehmen dürfen | [C1][C11][C12] |
| Ausweg ohne Rahmenbedingungen | Trading API `AddFixedPriceItem` mit `ShippingDetails` und `ReturnPolicy` direkt im Angebot | Nein | [C2][C3] [W] |
| Fotos | Media API `createImageFromFile`, 50 Aufrufe je 5 s | Nein | [C13] |
| Kategorie und Merkmale | Taxonomy API, **5.000 Aufrufe/Tag für die ganze App** → Kategoriebaum zwischenspeichern | Nein; mehr nur per Growth Check | [C13] |
| Mengengrenzen | Inventory 2 Mio./Tag; Trading-Grundgrenze laut Forum ca. 5.000/Tag [U] | **Ja, ab Wachstum**: „Application Growth Check“ (kostenlos, Prüfung) | [C6][C13] |
| Entwurf an eBay übergeben | Listing API `item_draft`, Nutzer stellt in der eBay-App fertig | **Ja**: „only to select developers approved by business units“ | [C5] |

**Fazit:** Bauen ohne Bittstellung geht. Sammelzweig-tauglich: Ein Worker-Endpunkt erledigt Code-Tausch, Erneuerung und
Kontolöschungs-Meldung, ohne etwas zu speichern. Zuerst mit einem **echten privaten eBay.de-Konto** testen, ob das Opt-in für
Rahmenbedingungen klappt. Falls nicht, die Trading API nutzen. Ob die Trading API OAuth-Schlüssel annimmt, ist [W].
Deshalb vor dem Bauen in der Sandbox prüfen. Lehre aus SellRaze: Eigene Versandregeln klar als „Wiederwert …“ benennen und vorher fragen.
Lehre aus Crosslist: Nicht alle Versandarten sind über die API verfügbar („Simple Delivery“ in den USA) [B8]. Für eBay.de-Privatversand
gilt das möglicherweise auch [U].

## Teil D – Anmeldung bei den Börsen und Einrichtung beim ersten Start (Zusatz des Inhabers)

### D.1 Anbieter × Anmeldung/Einrichtung

| Anbieter | Wie verbindet der Nutzer die Börse? | Ersteinrichtung (Klicks) | Neu anmelden? | iPhone | Kritik | Beleg |
|---|---|---|---|---|---|---|
| **clasify** | Kleinanzeigen: „Konto hinzufügen/Verbinden“ öffnet ein **Fenster mit dem Kleinanzeigen-Login**. Dann warten, bis clasify das Konto anzeigt. **PRO-Konto nötig** | ca. 3 + Login [W] | nicht belegt [U] | iOS nur TestFlight-Beta | keine Bewertungen gefunden. Kleinanzeigen verlangt bei Verdacht auf Fremdzugriff einen SMS-Code [D2] | [D1][B15] |
| **Kleidio** | Chrome/Edge-Erweiterung nutzt die **bestehende Vinted-Sitzung im Browser**. Kleidio-Konto prüft Beta-Zugang. Kein Börsen-Passwort | Erweiterung installieren + Kleidio-Login [U] | solange im Browser eingeloggt | nein (nur Computer) | keine unabhängigen | [A6] |
| **Listed AI** | **gar nicht**: „Copy and open in…“ öffnet die Börsen-App, in der man ohnehin angemeldet ist | 0 für Börsen; eigenes Listed-AI-Konto | nie | ja | Spam nach der Registrierung beim Listed-AI-Konto | [A1] |
| **SellRaze** | Schalter je Marktplatz in der App. eBay wohl über Freigabe (OAuth), Rest über Chrome-Erweiterung | nicht belegt (Videos 403) | [U] | ja (eBay), Rest Computer | „Probleme beim Verbinden und Entkoppeln“, Konto nach Löschung noch verbunden | [A17][B12] |
| **Vendoo** | eBay/Etsy: **Weiterleitung zur eBay-Seite**, „Sign In“, automatisch, wenn schon eingeloggt. Poshmark, Depop, Mercari: Erweiterung, Browser fragt „Read and change your data on all depop.com sites – Allow“, Hinweis „stay logged into depop.com in another tab“ | eBay **2**; Erweiterung **3** + je Börse **2** | Vinted trennt nach Inaktivität; veraltete Erweiterung → Neuinstallation (6 Klicks) | App 4,5 (ca. 3.000), Verbinden am Computer [W] | Importfehler, Doppel-Inserate | [D3][V5][V6][D4] |
| **List Perfectly** | Erweiterung + „Connection Wizard“: „Make sure you are logged into the account you want to connect“. „We do not need your marketplace password“ | **4** je Börse | bei Fehlern erst einloggen, dann neu verbinden | nein (Erweiterung nur am Computer) | – | [V7][D5] |
| **Crosslist** | eBay: **Pop-up mit eBay-Login, „approve the connection“**. Verbindung bleibt auf eBay-Konto-Ebene gespeichert. Vinted über Erweiterung, Entwurf, Nutzer veröffentlicht | [U] | eBay selten | App vorhanden | Vinted für Neukunden gestoppt | [B8] |
| **Closo** | eBay/Shopify: OAuth-Freigabe, läuft auf dem Server. Poshmark, Vinted u. a.: in der Börse einloggen, dann Erweiterung „Connect to Closo“. „never stores your password“ | 3 je Börse [W] | [U] | nein | „won't connect my Poshmark“ | [D6][B9] |
| **Nifty** | „Passwordless“-Erweiterung: **teilt die Browser-Sitzung einmalig mit Nifty**. Danach läuft alles in der Cloud, ohne Computer | 3 (Add to Chrome, einloggen, Connect) | [U] | danach ja | Sitzung liegt beim Anbieter (höchstes Kontorisiko) | [D7] |
| **„Crosslisting“** (iOS) | Login der Börsen **in der App** (eingebettetes Fenster) [W] | [U] | wiederholt „Fixed Vinted login & publish issue“ | ja (US/CA/UK) | 3,6 (265) | [D8] |
| **eBay-API-Apps** (Sell AI, eProfit, Sell It!) | „Connect your eBay account“, eBay-Login und Zustimmung | ca. 3–4 [W] | eBay-Schlüssel: Zugang 2 Std., Erneuerung bis **18 Monate**, dann neu zustimmen | ja | – | [A5][A18][D9] |

**Muster:** Am Computer ist die Erweiterung mit „schon eingeloggt im Browser“ die Regel. Das ist bequem, aber dauernd bruchanfällig
(Erweiterung veraltet, Sitzung abgelaufen, Vinted trennt) [D3][V6]. Auf dem iPhone gibt es nur drei Wege:
(a) **gar keine Anmeldung, die Börsen-App öffnen** (Listed AI, PreLoved, VintSnap),
(b) **OAuth über ein Systemfenster** (nur eBay, Etsy),
(c) **eingebettetes Login** (clasify, „Crosslisting“). Weg (c) gibt dem Anbieter Zugriff auf Passwort oder Sitzung, löst bei
Kleinanzeigen Sicherheitsprüfungen aus [D2] und bricht oft [D8].

**iPhone-Technik:** Das Systemfenster `ASWebAuthenticationSession` kann die Safari-Anmeldung mitbenutzen. Dann fragt iOS einmal
„… möchte ebay.com zum Anmelden verwenden“. Ist der Nutzer in Safari schon bei eBay eingeloggt, reicht ein Tipper auf „Zustimmen“.
Im „privaten“ Modus entfällt die Frage, aber der Nutzer muss sich jedes Mal neu einloggen [D10]. Die Börsen-Apps (Kleinanzeigen,
Vinted, willhaben) bleiben ohnehin dauerhaft angemeldet. Deshalb braucht Wiederwert für Weg 1 **keine** Anmeldung.

### D.2 Empfehlung: einmalige Einrichtung in Wiederwert

Kein Wiederwert-Konto, keine Passwörter, keine Sitzung auf dem Server. Die Einrichtung startet erst beim ersten „Weitergeben“, nicht beim App-Start:

1. **Börsen wählen** (1 Bildschirm, Häkchen, nach Land vorausgewählt: DE Kleinanzeigen, Vinted, eBay. AT willhaben, Vinted, eBay.
   CH Ricardo, tutti, Vinted). Etwa 1–3 Tipper.
2. **Einmal fragen statt jedes Mal:** PLZ, Versand ja/nein, VB ja/nein. Das wird nur lokal gespeichert und füllt den „Spickzettel“. Etwa 3 Tipper.
3. **Fotos-Recht „nur hinzufügen“** für das Album. 1 Tipper.
4. **Ist die Börsen-App da?** Wiederwert öffnet die Börsen-App, sonst Safari. Falls die App fehlt, gibt es einen Hinweis auf den App Store.
   Keine Anmeldung in Wiederwert: Der Nutzer ist in der Börsen-App ja schon angemeldet.
5. **Nur eBay (optional): „eBay verbinden“.** Systemfenster mit Safari-Anmeldung, iOS-Frage „Fortfahren“ und eBay-„Zustimmen“: etwa 2–4 Tipper.
   Der Worker tauscht den Code, ohne etwas zu speichern. Die Schlüssel liegen im iPhone-Schlüsselbund. Danach erneuert die App
   stillschweigend, bis zu 18 Monate lang [D9]. Gleich in diesem Schritt prüfen, ob das eBay-Konto Rahmenbedingungen nutzen kann.
   Wenn nicht, klar sagen, dass Wiederwert die eBay-Einstellungen nicht ändert (Lehre aus SellRaze [B12]). Anzeige „verbunden bis …“
   und ein Knopf „trennen“.

**Summe: ca. 5–8 Tipper einmalig, danach nie wieder** (eBay frühestens nach 18 Monaten). Das ist weniger als jeder Computer-Crosslister
(Vendoo 2 + 3 + 2 je Börse, List Perfectly 4 je Börse) und ohne deren Abbrüche. Nicht bauen: eingebettete Login-Fenster für Kleinanzeigen
oder Vinted und Sitzungen auf dem Server (Nifty-Muster).

## Quellen

- A1 Listed AI: https://apps.apple.com/de/app/listed-ai-anzeigen-ersteller/id6746462486 ; https://apps.apple.com/us/app/listed-ai-listing-generator/id6746462486
- A2 PreLoved AI: https://apps.apple.com/gb/app/id6749449859
- A3 VintSnap: https://apps.apple.com/app/id6761385561
- A4 AI Listing Assistant: https://apps.apple.com/app/id6762225350
- A5 Sell AI: https://apps.apple.com/app/id6758883858
- A6 Kleidio Publish/Kleidio (Suchauszüge): https://chromewebstore.google.com/detail/kleidio-publish/hkfanceghligfeboolafmhogdekdenpm ; https://kleidio.com/crosslisting ; https://kleidio.com/legal/extension-privacy
- A7 Kleinanzeigen-Enhanced: https://kleinanzeigen-enhanced.de/anleitung/anzeige-mit-ki-erstellen/
- A8 List Perfectly Vinted: https://listperfectly.com/selling/list-perfectly-vinted-integration-compliant-crosslisting/ ; https://help.listperfectly.com/en/articles/13187498-vinted-is-now-available-in-list-perfectly-beta-guide
- A9 Kleinanzeigen KI per Foto: https://www.mobiflip.de/kleinanzeigen-fuehrt-ki-gestuetzte-anzeigenerstellung-per-foto-ein/ ; https://themen.kleinanzeigen.de/medien/pressemitteilungen/vom-foto-zum-verkauf-der-neue-ki-assistent-von-kleinanzeigen-erstellt-anzeigen-in-sekunden/
- A10 Kleinanzeigen Preisermittlung (17.11.2026): https://www.mobiflip.de/?p=495467 ; https://www.t-online.de/digital/aktuelles/id_101538414/kleinanzeigen-neue-ki-verhandelt-mit-kaeufern-das-muessen-verkaeufer-wissen.html
- A11 Kleinanzeigen-App: https://apps.apple.com/de/app/id382596778 ; nur 1. Foto: https://kleinanzeigen-enhanced.de/anleitung/anzeige-mit-ki-erstellen/
- A12 eBay Kamera zuerst: https://www.ebayinc.com/stories/news/ebay-makes-selling-easier-with-a-new-camera-first-experience/ ; https://onlinemarktplatz.de/295548/ebay-angebotserstellung-foto-ki/ ; https://www.digitalcommerce360.com/2026/11/11/ebay-visual-identification-magical-listing-tool/
- A13 Vinted Hochladen (manuell): https://www.vinted.co.uk/help/4/375-uploading-step-by-step
- A14 List My Closet: https://apps.apple.com/us/app/id6758005659
- A15 Kleidio Windows-Programm: https://github.com/VintageLab61/kleidio-app-releases/releases/tag/v0.2.0-beta.110 ; https://www.vintagelab.org/blog/vinted-listing-erstellen-flipflow
- A16 JustSell.it: https://apps.apple.com/de/app/justsell-it-ki-inserate/id6759906119
- A17 SellRaze: https://apps.apple.com/us/app/-/id6455042085
- A18 eProfit / Sell It!: https://apps.apple.com/app/id1478307514 ; https://apps.apple.com/us/app/sell-it/id6759809682
- B1 Etsy Open API v3: https://developer.etsy.com/documentation ; https://developer.etsy.com/documentation/tutorials/listings ; https://github.com/etsy/open-api/discussions/1663
- B2 Vinted Pro Integrations: https://pro-docs.svc.vinted.com ; https://vinted.co.uk/pro/integrations ; https://github.com/rfair404/claude-ebay-prompts-etc/issues/182
- B3 Ricardo: https://help.ricardo.ch/hc/fr/articles/115002974805-Authentication ; https://www.zunapro.com/switzerland/de/marktplatz/ricardo
- B4 Facebook: https://developers.facebook.com/docs/marketplace/partnerships/ ; https://developers.secure.facebook.com/docs/marketplace/partnerships/itemAPI
- B5 Kleinanzeigen ohne API: https://clasify.com/business/kleinanzeigen-api ; https://kleinanzeigen-agent.de/ ; https://ads.kleinanzeigen.de/en/support/documentation
- B6 willhaben: https://www.octoparse.de/blog/willhaben-scraper ; https://reefapi.com/de/willhaben-api
- B7 tutti: https://apify.com/studio-amba/tutti-ch-scraper
- B8 Crosslist eBay: https://docs.crosslist.com/knowledge-base/marketplaces/ebay/ebay-account ; https://docs.crosslist.com/knowledge-base/marketplaces/ebay/ebay-policies ; https://docs.crosslist.com/knowledge-base/marketplaces/ebay/ebay-faq
- B9 Closo: https://help.closo.co/a/extension-vs-server-roles ; https://help.closo.co/a/why-closo-needs-an-extension
- B10 Vendoo: https://blog.vendoo.co/how-to-migrate-your-current-ebay-store-to-vendoo ; https://help.vendoo.co/en/articles/6260282-how-to-opt-into-ebay-s-business-policies ; https://help.vendoo.co/eu/en/articles/8856209-which-marketplaces-does-vendoo-support
- B11 Nifty: https://docs.nifty.ai/connections/connecting-ebay ; https://www.nifty.ai
- B12 SellRaze/eBay-Forum: https://community.ebay.com/forum/seller-tools-57919/topic/sell-raze-shipping-451279/?focus_post=1694150
- B13 Flyp: https://community.ebay.com/t5/Ask-a-Mentor/How-do-I-get-a-new-authentication-token-so-I-can-continue-to/td-p/33476668
- B14 FlowDino: https://hackceleration.com/fr/labs/meilleur/logiciel-multi-publication-annonces-revendeurs-de-seconde-main ; https://apps.shopify.com/flowdino-gestion-multiplatef
- B15 clasify: https://clasify.com/en/app ; https://clasify.com/business/help/kleinanzeigen-konto-verbinden
- C1 Fehler 20403 / Opt-in: https://github.com/HelpCode-ai/anythingmcp/pull/1504 ; https://community.ebay.com/t5/RESTful-Sell-APIs-Account/Cannot-Opt-In-New-Sandbox-User-to-Business-Policies-Catch-22/td-p/35376198
- C2 Trading API AddFixedPriceItem: https://developer.ebay.com/Devzone/XML/Docs/Reference/ebay/AddFixedPriceItem.html
- C3 Rückgabe inline vs. Rahmenbedingungen: https://edp.ebay.com/api-docs/user-guides/static/trading-user-guide/specify-return-policy.html
- C4 Registrierung: https://developer.ebay.com/develop/guides/get-started-with-ebay-apis
- C5 Listing API item_draft: https://central.ballerina.io/ballerinax/ebay.listing/latest ; https://developer.ebay.com/cms/files/connect-2020/consumerselling.pdf
- C6 Application Growth Check: https://developer.ebay.com/support/app-check ; https://developer.ebay.com/api-docs/static/gs_request-an-application-growth.html
- C7 API-Lizenz: https://developer.ebay.com/develop/api-license-agreement
- C8 Kontolöschung: https://developer.ebay.com/develop/guides/marketplace-user-account-deletion ; https://hackernoon.com/a-step-by-step-guide-to-ebay-api-integration-with-ai-agents
- C9 Befreiung abgelehnt: https://community.ebay.com/forum/ebay-developers-program-57950/topic/new-keyset-disabled-as-non-compliant-requesting-exemption-474102/
- C10 OAuth: https://developer.ebay.com/api-docs/static/oauth-auth-code-grant-request.html ; https://www.github.com/eBay/ebay-oauth-android-client ; https://developer.ebay.com/api-docs/static/oauth-credentials.html
- C11 eBay.de Rahmenbedingungen: https://www.ebay.de/help/selling/business-policies/business-policies?id=4212 ; https://community.ebay.de/t5/Mitglieder-helfen-Mitgliedern/Rahmenbedingungen-detaillierte-Erkl%C3%A4rung/m-p/4730066
- C12 Rahmenbedingungen für Privat: https://manual.iwascoding.com/gs8/de/Verschiedenes-eBay-Rahmenbedingungen.html
- C13 Aufrufgrenzen: https://developer.ebay.com/develop/get-started/api-call-limits ; https://developer.ebay.com/develop/api/sell/api_call_limits

**Videos (Gemini):** V1 Kleinanzeigen-Enhanced KI, 1:05: https://www.youtube.com/watch?v=8YPTUGLdg0U · V2 „Fotos rein, Formular fertig“, 0:20:
https://www.youtube.com/watch?v=68kpegKzThY · V3 ChatGPT + Vinted-App, 4:36: https://www.youtube.com/watch?v=jSm2YoTry3k ·
V4 eBay mit KI (Android/Web), 20:03, wenig ergiebig: https://www.youtube.com/watch?v=mRRJ9YhJSLk ·
V5 Vendoo Einrichtung, 4:06 (2020): https://www.youtube.com/watch?v=CUYWza6kFqQ · V6 Vendoo Neu verbinden, 1:31 (2020):
https://www.youtube.com/watch?v=43KbMSHgTbI · V7 List Perfectly Connection Wizard, 1:28 (2025): https://www.youtube.com/watch?v=hTCvgSwhWRQ ·
nicht abrufbar (403): SellRaze-Tutorial https://www.youtube.com/watch?v=jeTub3lijuU

**Quellen Teil D:**
- D1 clasify Konto verbinden: https://clasify.com/business/help/kleinanzeigen-konto-verbinden
- D2 Kleinanzeigen SMS-Prüfung bei Fremdzugriff: https://ohn.haendlerbund.de/ki-tech/cyberkriminalitaet/sicherheitsluecke-kleinanzeigen-plattform-warnt-phishing
- D3 Vendoo Abbrüche: https://help.vendoo.co/en/articles/6760069-why-do-i-keep-getting-disconnected-from-the-marketplace ; https://help.vendoo.co/en/articles/6778901-i-can-t-connect-my-poshmark-account
- D4 Vendoo iOS-App: https://apps.apple.com/app/id1612168777
- D5 List Perfectly Einrichtung: https://help.listperfectly.com/en/articles/11465703-list-perfectly-onboarding-guide
- D6 Closo: https://help.closo.co/a/how-the-closo-extension-works ; https://help.closo.co/a/connect-a-marketplace-video
- D7 Nifty: https://docs.nifty.ai/connections/passwordless-chrome-extension ; https://docs.nifty.ai/faqs
- D8 „Crosslisting“ iOS: https://apps.apple.com/us/app/id1622734136
- D9 eBay Schlüssel-Laufzeiten: https://developer.ebay.com/api-docs/static/oauth-refresh-token-request.html ; https://developer.ebay.com/api-docs/static/oauth-best-practices.html
- D10 ASWebAuthenticationSession: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession ; https://github.com/auth0/Auth0.swift/blob/master/FAQ.md ; https://developer.apple.com/forums/thread/801879
