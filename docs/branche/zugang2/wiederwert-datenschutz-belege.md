# Wiederwert: Belege für fünf Datenschutz-Fragen vor dem Einreichen

Paket DA-0032, Zugang 2, Abrufdatum aller Quellen: 2026-12-06. Nur Fakten und Quellen, keine Rechtsberatung.
Code-Stand: Zweig `claude/project-thread-e4wcma`, Spitze `eb37cf41` (enthält `6c4895c9`); Proxy auf `claude/project-thread-hebc7k`: `proxy/wrangler.toml` und `proxy/src/providers/openai.ts` gleich, aber `proxy/src/recipes/resale.ts` nicht: Nur auf e4wcma gibt das Rezept `mode: "check_offer"` an die KI weiter (Zeilen 533 bis 534, WW-0033 `d3ca3493`); auf hebc7k fehlt das. Welcher Stand veröffentlicht ist, steht nicht im Repo (offen). Zeilen unten beziehen sich auf e4wcma.

## Grenzen dieser Belege (bitte zuerst lesen)

- Aus der Arbeitsumgebung waren nur die Apple-Entwicklerseiten abrufbar. Die Seiten von OpenAI, Cloudflare und eBay ließen sich nicht öffnen (Netz gesperrt). Deren Aussagen stammen aus Auszügen einer Websuche. Sie sind unten als „Suchauszug“ gekennzeichnet und sollten vor der Entscheidung einmal auf der Seite selbst nachgelesen werden (Link steht dabei). Wörtliche Kurzzitate stehen nur dort in Anführungszeichen, wo der Auszug sie wörtlich enthielt.
- Was nicht belegt werden konnte, steht als **offen**.
- Regel von Niels (6.12.2026): im Store-Text kein Satz zu Training oder Vorhalten durch den KI-Dienst, kein „von uns nichts gespeichert / keine Kopie“. Alle Sätze in (d) halten das ein. Wo ein Satz davon abweicht, steht er ausdrücklich als „Entscheidung für Niels“.
- Wichtig für Niels: In der App und auf der Datenschutzseite stehen diese Sätze heute noch (`q.welcome.b3` in `Localizable.strings` Zeile 12, `core.consent.who.lead` Zeile 607, `core.consent.stays.lead.new` Zeile 611 („von uns wird keine Kopie angelegt“), `core.settings.privacy.body(.new)` Zeilen 617/618, `docs/wiederwert/privacy.html` Zeilen 21 und 54; dazu die Überschriften `core.consent.stays.title` und `core.settings.privacy.title` Zeilen 608/615 „nur auf dem iPhone gespeichert“, die gelten, solange `NewSurface.released = false` ist, `NewSurface.swift` Zeile 9). Seine Entscheidung vom 6.12. gilt laut `STORE.md` Zeilen 32 bis 34 für den Store-Text. Ob App und Datenschutzseite genauso angepasst werden sollen, ist offen (siehe Frage 1). `docs/MESSLATTE.md` A17 (Zeile 75, Fassung auf cznay1) verlangt dagegen genau diese Sätze und nennt den Wortlaut „eine Rechtsfrage für den Inhaber“. Beides passt nur zusammen, wenn Niels entscheidet, welcher Text wo gilt.

---

## Frage 1: Nutzt der KI-Dienst Fotos und Texte zum Training?

**(a) Code-Stand**
- Anbieter und Modell: `proxy/wrangler.toml` Zeile 9 `PROVIDER = "openai"`, Zeile 10 `OPENAI_MODEL = "gpt-5.4-mini"`. `MODELS = ""` (Zeile 16), `SECOND_OPINION = ""` (Zeile 22): Wiederwert nutzt also das Standard-Modell und keinen zweiten Anbieter.
- Aufruf: `proxy/src/providers/openai.ts` Zeilen 44 bis 65 (Responses-Schnittstelle), mit `store: false` in Zeile 61 („nichts beim Anbieter speichern“). Das betrifft das Speichern der Antwort beim Anbieter (siehe Frage 2), es ist keine Aussage zum Training.
- Es gibt im Proxy keine Einstellung zu Training oder Datenfreigabe. Der Code kann das nicht steuern; es hängt an den Bedingungen von OpenAI und an der Einstellung im OpenAI-Konto des Inhabers (nicht im Repo; Stand offen).
- Heutige Texte: `q.welcome.b3` (de/en Zeile 12) „von uns nicht gespeichert und nicht zum Training verwendet“; `core.consent.details.text` Zeile 612 „Nach den Bedingungen des Dienstes werden Anfragen nicht zum Training der KI genutzt“; `privacy.html` Zeile 21 und englisch Zeile 54.

**(b) Öffentliche Quelle**
- OpenAI, Seite „Enterprise privacy“ (Suchauszug, Stand der Seite laut Auszug 8.1.2026), gilt laut Auszug auch für die API-Plattform: https://openai.com/enterprise-privacy/ , abgerufen über Suche am 2026-12-06. Zitat: „we do not train our models on your data by default“.
- Ergänzend laut Suchauszug (nicht wörtlich geprüft): Wer ausdrücklich zustimmt (Opt-in im API-Dashboard), kann Daten zur Verbesserung freigeben. Die Standardeinstellung ist also „nicht zum Training“.
- Offen: Ob im OpenAI-Konto von Niels irgendeine Freigabe zum Teilen von Daten eingeschaltet ist, ist aus dem Repo nicht erkennbar.

**(c) Was Niels tun oder entscheiden muss**
1. Im OpenAI-Konto (Bereich für Daten und Datenschutz, genauer Menüpfad nicht belegt) nachsehen, dass nichts zum „Teilen von Daten zur Verbesserung“ eingeschaltet ist. Ein Bildschirmfoto dazu in die Ablage legen.
2. Entscheiden: Soll „nicht zum Training“ in der App und auf der Datenschutzseite stehen bleiben, obwohl er es im Store-Text weggelassen hat? Und wenn ja, soll es als Aussage über OpenAIs Bedingungen formuliert sein („nach den Bedingungen von OpenAI“) und nicht als eigenes Versprechen?

**(d) Vorschlag Datenschutz-Satz (Store-Text und überall, wo Niels bei der bisherigen Regel bleibt; sagt nichts zu Training oder Vorhalten)**
- DE: „Zur Auswertung werden deine Fotos und bestimmte Angaben über unseren Vermittler an den KI-Dienst OpenAI übertragen. Dort gelten die Bedingungen und Datenschutzhinweise von OpenAI.“
- EN: „For the analysis, your photos and certain details are sent through our relay to the AI service OpenAI. OpenAI’s terms and privacy notices apply there.“
- Entscheidung für Niels, nur falls er den Satz in App und Datenschutzseite behalten will: „Nach den Bedingungen von OpenAI werden Anfragen über die Schnittstelle nicht zum Training verwendet.“ / „Under OpenAI’s terms, requests through the API are not used for training.“ Das ist dann ausdrücklich das Gegenteil seiner Regel für den Store-Text und darf dort nicht stehen.

---

## Frage 2: Wie lange hält der KI-Dienst Daten vor? Gibt es Null-Vorhaltung?

**(a) Code-Stand**
- `store: false` (`proxy/src/providers/openai.ts` Zeile 61): die Antwort soll nicht beim Anbieter als Zustand gespeichert werden. Das ersetzt nicht die Missbrauchs-Protokolle des Anbieters (siehe (b)).
- Der Proxy schreibt keine Fotos oder Texte in Protokolle: im ganzen `proxy/src` gibt es nur `console.warn` mit Modellnamen (`openai.ts` Zeile 24, `google.ts` Zeilen 48/52, `anthropic.ts` Zeile 24). Die Gerätekennung `x-device-id` geht nur an die Begrenzung (`proxy/src/index.ts` Zeilen 246 bis 249).
- `proxy/wrangler.toml` hat keinen Block `[observability]` (Zeilen 1 bis 39). Welche Protokolle Cloudflare für den Worker dennoch führt, siehe Frage 3.
- Foto-Aufbereitung vor dem Senden: `Packages/PhotoCore/Sources/PhotoCore/AI/ImagePrep.swift` Zeilen 13 bis 16 und 51 bis 61 (Neuzeichnen und neu als JPEG speichern, lange Seite höchstens 1280 oder 2048 Pixel). Beim Neuzeichnen werden Bild-Metadaten nicht mitgenommen; ein Lauf mit echtem Foto zum Gegenprüfen steht im Repo nicht in diesem Paket (nicht nachgeprüft).
- Heutige Texte: `core.consent.who.lead` (Zeile 607) „kann Anfragen kurz vorhalten, um Missbrauch zu erkennen“; `core.settings.privacy.body` (617/618) „kann sie kurz vorhalten“.

**(b) Öffentliche Quelle**
- OpenAI, „Your data“ (Suchauszug; Seite selbst nicht abrufbar): https://developers.openai.com/api/docs/guides/your-data , abgerufen über Suche am 2026-12-06. Zitat: „retained for up to 30 days“ (Missbrauchs-Protokolle, außer wenn Gesetz oder Schutz vor Schaden länger verlangt).
- Laut Suchauszug derselben Seite, nicht wörtlich geprüft:
  - Null-Vorhaltung (Zero Data Retention) und „geänderte Missbrauchsüberwachung“ gibt es nur nach vorheriger Genehmigung durch OpenAI und mit zusätzlichen Auflagen, je Organisation oder Projekt.
  - Bei Null-Vorhaltung wird `store` bei `/v1/responses` immer wie `false` behandelt.
  - Der Zustand der Responses-Schnittstelle wird standardmäßig 30 Tage gehalten oder wenn `store` wahr ist. Der Code setzt `store: false`.
  - Manche Funktionen sind für Null-Vorhaltung nicht zugelassen und können trotzdem Zustand speichern. Ob das Bild-Eingaben mit dem Modell `gpt-5.4-mini` betrifft, ist offen.
  - Bilder, die als möglicher Kindesmissbrauch markiert werden, bleiben auch bei Null-Vorhaltung zur Prüfung gespeichert.
- Zur Frage Kosten und Verlangtes: Ein Preis für Null-Vorhaltung wurde nicht gefunden. **Offen.** Belegt ist nur: Genehmigung durch OpenAI und zusätzliche Auflagen (Inhalt der Auflagen: offen). Ein Suchtreffer berichtet, dass OpenAI für sehr leistungsfähige Modelle 30 Tage Aufbewahrung verlangen will; ob das `gpt-5.4-mini` betrifft, ist nicht belegt (offen).
- Apple, App-Datenschutz-Angaben: https://developer.apple.com/app-store/app-privacy-details/ , abgerufen 2026-12-06. Inhaltlich (nicht wörtlich): Als „erhoben“ gilt, wenn Daten das Gerät verlassen und für dich oder deine Drittpartner länger zugänglich sind, als es für die Anfrage in Echtzeit nötig ist. Bei bis zu 30 Tagen Vorhaltung beim KI-Dienst spricht das dafür, dass „Fotos oder Videos“ bei Apple anzugeben sind. Das steht schon so in `Apps/Wiederwert/Resources/PrivacyInfo.xcprivacy` Zeilen 9 bis 24 (Fotos, nicht verknüpft, kein Tracking, Zweck App-Funktion). Weitere Typen (eingetippter Text zum Foto, zufällige Gerätekennung) stehen dort nicht; `STORE.md` Punkt 4 (Zeilen 462 bis 464) vermerkt nur die Gerätekennung als offen, den eingetippten Text nennt er nicht.

**(c) Was Niels tun oder entscheiden muss**
1. Entscheiden, ob er Null-Vorhaltung bei OpenAI anfragen will (Weg und Kosten sind offen; die Anfrage geht an OpenAI, den Kontakt nennt die Seite „Your data“). Ohne Genehmigung bleibt es bei bis zu 30 Tagen Missbrauchs-Protokoll. Das ist eine Geschäftsentscheidung, kein Muss.
2. Entscheiden, ob „kann Anfragen kurz vorhalten“ in App und Datenschutzseite bleibt. Faktenlage: bis zu 30 Tage ist die Standardangabe von OpenAI (Zitat oben). „Kurz“ ist eine Wertung.
3. In App Store Connect bei „App-Datenschutz“ Fotos angeben (passt zum Stand in `PrivacyInfo.xcprivacy`).

**(d) Vorschlag Datenschutz-Satz**
- Wie bei Frage 1 (ohne Aussage zum Vorhalten): DE: „Zur Auswertung werden deine Fotos und bestimmte Angaben über unseren Vermittler an den KI-Dienst OpenAI übertragen. Dort gelten die Bedingungen und Datenschutzhinweise von OpenAI.“ EN: „For the analysis, your photos and certain details are sent through our relay to the AI service OpenAI. OpenAI’s terms and privacy notices apply there.“
- Entscheidung für Niels, nur für Datenschutzseite und App, nicht für den Store-Text: „OpenAI kann Anfragen nach seinen Bedingungen bis zu 30 Tage zur Missbrauchserkennung vorhalten.“ / „Under its terms, OpenAI may keep requests for up to 30 days to detect abuse.“ Faktisch gedeckt durch das Zitat oben, aber es verletzt seine Regel für den Store-Text.
- Nicht verwenden: „Von uns wird nichts gespeichert“ und „von uns keine Kopie“ (Entscheidung Niels 6.12.). Fakt dazu: Der Code speichert im Proxy nichts; Cloudflare und OpenAI verarbeiten die Anfrage trotzdem (Fragen 2 und 3).

---

## Frage 3: Cloudflare als Auftragsverarbeiter: welcher Vertrag, wie annehmen?

**(a) Code-Stand**
- Der Vermittler ist ein Cloudflare Worker: `proxy/wrangler.toml` Zeilen 1 bis 4 (`name = "foto-ki-proxy"`, `main = "src/index.ts"`). Fotos und Angaben laufen im Anfragetext durch den Worker (`proxy/src/index.ts`, Anfrage ab Zeile 242; Weitergabe an OpenAI `providers/openai.ts` Zeilen 44 bis 60).
- Gerätekennung und Minutenzähler: `wrangler.toml` Zeilen 33 bis 36 (`[[ratelimits]]`, 30 pro Minute), `index.ts` Zeilen 246 bis 249.
- Kein `[observability]`-Block in `wrangler.toml`. Was für den bereits veröffentlichten Worker im Cloudflare-Dashboard eingestellt ist, steht nicht im Repo: **offen**.
- Datenblatt: `Apps/Wiederwert/APP.md` Zeilen 144 bis 160 nennt Cloudflare Worker („speichert nichts“) und OpenAI. `privacy.html` Zeile 12 nennt „Cloudflare Workers, Cloudflare, Inc.“.

**(b) Öffentliche Quelle**
- Cloudflare Customer DPA: https://www.cloudflare.com/cloudflare-customer-dpa/ (Suchauszug; Seite selbst nicht abrufbar), abgerufen über Suche am 2026-12-06. Laut Suchauszug: Der Zusatzvertrag („Data Processing Addendum“) sieht sich als Teil des Hauptvertrags, zu dem der Self-Serve-Abonnementvertrag, der Enterprise-Vertrag oder ein anderer schriftlicher oder elektronischer Vertrag zählt. Eine Version v6.3 (20.6.2025) wurde gefunden; eine deutsche Seite nennt laut Auszug Version 6.4 (gültig ab 3.4.2026). Welche Version heute gilt: offen, auf der Seite prüfen. Er verweist auf die EU-Standardvertragsklauseln (Beschluss 2021/914) und auf das EU-US Data Privacy Framework.
- Zitat (Cloudflare Enterprise-Vertrag, https://cloudflare.com/enterpriseterms/ , Suchauszug): „means the then current data processing addendum“. Das heißt: der Vertrag verweist auf die jeweils aktuelle Fassung der öffentlichen Seite.
- Self-Serve-Vertrag: https://www.cloudflare.com/terms/ (letzte Änderung laut Auszug 12.9.2025). Ob dort der Zusatzvertrag wörtlich eingebunden ist, wurde **nicht** bestätigt (offen).
- Protokolle: Laut Suchauszug der Cloudflare-Entwicklerseite („Workers Logs“, https://developers.cloudflare.com/workers/observability/logs/workers-logs/ , 2026-12-06) sollen neu angelegte Worker die Beobachtung („observability“) standardmäßig eingeschaltet haben, mit höchstens 7 Tagen Aufbewahrung im eigenen Konto; Aufrufprotokolle lassen sich abschalten. Ob das für den Worker von Niels zutrifft: **offen**.
- Wie man den Zusatzvertrag „annimmt“ oder ob eine Unterschrift/ein Klick nötig ist: **nicht belegt**. Die Quellen legen nahe (nicht wörtlich bestätigt), dass er bei Annahme der Vertragsbedingungen beim Anlegen des Kontos mit gilt und keine eigene Unterschrift verlangt. Konkrete Klicks im Dashboard sind offen, ich erfinde keinen Menüpfad.

**(c) Was Niels tun oder entscheiden muss**
1. Im Cloudflare-Konto nachsehen, welcher Vertragstyp gilt (kostenloses oder bezahltes Selbstbedienungs-Konto oder Enterprise). Das steht in den Kontoeinstellungen; der genaue Pfad ist nicht belegt. Die Datenschutz-Seite von Cloudflare (Link oben) herunterladen und mit Datum ablegen, das ist sein Beleg.
2. Beim Worker „foto-ki-proxy“ im Dashboard prüfen, ob Protokolle (Observability/Logs) an sind. Wenn ja: entscheiden, ob er sie abschaltet. Ob sie Anfragetexte oder Fotos enthalten, ist nicht belegt; der Code schreibt nur Modellnamen ins Protokoll. Änderungen am Proxy macht der Kern-Strang, nicht dieses Paket.
3. Den Namen des Auftragsverarbeiters („Cloudflare, Inc.“ und „OpenAI, L.L.C.“) so lassen, wie er auf der Datenschutzseite steht, bis er den Vertragsstand geprüft hat. Für OpenAI gibt es ebenfalls einen Zusatzvertrag (https://openai.com/policies/data-processing-addendum/, Suchauszug: Fassung 1.12.2025, gültig 1.1.2026, Teil des OpenAI-Dienstevertrags). Wie man ihn für ein API-Konto annimmt, wurde nicht gefunden (offen).

**(d) Vorschlag Datenschutz-Satz**
- DE: „Zwischen deinem iPhone und dem KI-Dienst läuft die Anfrage über einen Vermittler, der bei Cloudflare betrieben wird. Cloudflare verarbeitet sie dabei in unserem Auftrag.“
- EN: „Between your iPhone and the AI service, the request passes through a relay run on Cloudflare. Cloudflare processes it on our behalf.“
- Den Satz erst verwenden, wenn Niels den Vertragsstand (c1) geprüft hat. Der Satz sagt nicht „wir speichern nichts“.

---

## Frage 4: eBay im In-App-Safari: welche Daten gehen an eBay, was gehört in Text und Apple-Angaben?

**(a) Code-Stand**
- Zwei Wege zu eBay, beide nur nach Tipp des Nutzers:
  - In der App (Safari-Fenster): `Apps/Wiederwert/Sources/Views/ItemResultView.swift` Zeilen 1176 bis 1180 (Knopf im Preis-Schritt „Verkäufe ansehen“ setzt `soldURL`), Zeilen 428 bis 434 (Blatt), Zeilen 1522 bis 1525 (`SFSafariViewController(url:)`).
  - Im Safari-Programm: `Apps/Wiederwert/Sources/Views/BargainView.swift` Zeilen 208 bis 209 (`Link(destination:)` bei „Angebot prüfen“, öffnet außerhalb der App).
- Die Adresse entsteht aus `Packages/PhotoCore/Sources/PhotoCore/Pricing/Marketplace.swift` Zeile 127 (`https://www.ebay.de/sch/i.html?_nkw={q}&LH_Sold=1&LH_Complete=1`) und dem Suchbegriff aus `Apps/Wiederwert/Sources/Selling.swift` Zeilen 420 bis 435 (Marke, Modell nur mit Beleg, Art, Größe). Kein Foto, kein Preis in der Adresse. Der Suchbegriff und damit die Adresse kann Marke und Größe enthalten, bei „Angebot prüfen“ stammen die Angaben aus dem fremden Angebot.
- Weitere eBay-Seite: Verkaufsseite `https://www.ebay.de/sl/sell` (`Selling.swift` Zeilen 76 und 187), geöffnet mit `UIApplication.shared.open` (`ItemResultView.swift` Zeilen 778 und 790) bzw. `openURL` (`StackView.swift` Zeile 869). Ohne Suchbegriff, nur nach Tipp auf den Plattform-Knopf.
- Zustimmungsseite: `consent.note.ebay` (`Localizable.strings` Zeile 614) „geht nur ein Suchbegriff an eBay. Kein Foto, und nur bei diesem Tipp.“ `privacy.html` Zeilen 22 bis 23.

**(b) Öffentliche Quelle**
- Apple, SFSafariViewController: https://developer.apple.com/documentation/safariservices/sfsafariviewcontroller , abgerufen 2026-12-06. Zitat: „Interactions with the web interface aren’t visible to your app“. Ergänzend im selben Text (nicht als Zitat): Die App kann weder AutoFill-Daten noch Verlauf noch Website-Daten einsehen.
- eBay, Datenschutzerklärung für Nutzer: https://www.ebay.com/help/policies/member-behaviour-policies/user-privacy-notice-privacy-policy?id=4260 (Suchauszug, englische Fassung; die deutsche Fassung unter ebay.de wurde nicht geöffnet), abgerufen über Suche am 2026-12-06. Zitat: „The IP address from which your device accesses our Services.“ Laut Auszug nennt eBay auch Gerätemodell, Betriebssystem, Browsertyp und -einstellungen, Gerätekennungen und Cookie-Daten als erfasste Angaben; Vertragspartner für Nutzer in der EU ist laut Auszug eBay GmbH (Kleinmachnow).
- Daraus folgt (Fakt, keine Bewertung): Beim Öffnen der eBay-Seite sieht eBay wie bei jedem Browser-Aufruf die IP-Adresse, Browser- und Geräteangaben und die Adresse mit dem Suchbegriff, und kann Cookies setzen oder lesen. Das Safari-Fenster teilt laut Apple-Text seine Daten mit Safari (nicht wörtlich im abgerufenen Text bestätigt, offen).
- Apple, App-Datenschutz-Angaben: https://developer.apple.com/app-store/app-privacy-details/ , abgerufen 2026-12-06. Zum Abschnitt „Your app has web views“: „unless you are enabling the user to navigate the open web“ (der Satz davor: Daten aus Web-Verkehr sind anzugeben). Ob das Öffnen einer festen Seite (eBay mit vorgegebener Adresse) unter „offenes Web“ fällt, steht dort nicht; ein Entwicklerforen-Beitrag fragt dasselbe ohne verbindliche Antwort: **offen**.

**(c) Was Niels tun oder entscheiden muss**
1. Entscheiden, ob die Datenschutzseite zusätzlich nennt, dass eBay beim Öffnen der Seite IP-Adresse und Browserdaten sieht und eigene Cookies setzen kann (heute nennt sie nur den Suchbegriff, `privacy.html` Zeile 23). Der Vorschlag steht unten.
2. Bei „App-Datenschutz“ in App Store Connect entscheiden, ob er die eBay-Seite (Besuch einer Seite mit festem Ziel) angibt oder sich auf „offenes Web“ beruft. Das ist offen und lässt sich aus den Apple-Texten nicht sicher beantworten. Sicherer Weg: im Zweifel Apple im Prüfhinweis nachfragen oder den Eintrag großzügig machen.
3. Entscheiden, ob beide Wege (Safari-Fenster in der App und Safari-Programm) so bleiben. Für die Datenschutz-Aussage ist es gleich.

**(d) Vorschlag Datenschutz-Satz**
- DE: „Tippst du auf „Verkaufte Artikel ansehen“, öffnet sich eine Seite von eBay mit einem Suchbegriff aus deinem Teil (kein Foto). Dabei sieht eBay wie bei jedem Seitenaufruf deine IP-Adresse und Browserdaten; für diese Seite gilt die Datenschutzerklärung von eBay. Ohne diesen Tipp geht nichts an eBay.“
- EN: „If you tap “See sold items”, an eBay page opens with a search term from your item (no photo). As with any web page, eBay then sees your IP address and browser details; eBay’s privacy notice applies to that page. Without that tap, nothing goes to eBay.“

---

## Frage 5: Zwischenablage und iCloud-Fotos: was liest die App, was nicht?

**(a) Code-Stand (belegt am Quelltext, nicht am laufenden Gerät)**
- Zwischenablage, schreiben: `StackView.swift` Zeile 964 (`UIPasteboard.general.string = text`), `BuyerRepliesCard.swift` Zeile 30, `ListingCheckCard.swift` Zeile 188, `Packages/PhotoCore/.../Components/Handover.swift` Zeilen 11 und 88. Jeweils nach Tipp auf „Kopieren“.
- Zwischenablage, lesen: **kein Lesen des Inhalts.** Suche im ganzen Wiederwert- und Kern-Quelltext findet nur `changeCount` (Zählerstand, `StackView.swift` Zeilen 970 und 975) und das Leeren (`UIPasteboard.general.items = []`, Zeile 976). Kein `.string`-Lesen, kein `hasStrings`, kein `PasteButton`. Kommentar dazu in `StackView.swift` Zeilen 953 bis 958 und `Selling.swift` Zeilen 1477 bis 1481 („Gelesen wird die Zwischenablage dafür nie.“).
- Leeren: Wechselt der Nutzer zu einem anderen Teil oder einer anderen Plattform und der Zählerstand ist seit dem eigenen Kopieren unverändert (`Selling.clipboardIsStale`, Zeile 1479 bis 1482), leert die App die Zwischenablage. Das steht bisher nicht in der Datenschutzseite.
- Fotos auswählen: `CaptureView.swift` Zeile 280 (`PhotosPicker`), Zeilen 120 bis 132 (nur das gewählte Foto wird geladen, `loadTransferable`, dann auf höchstens 2048 Pixel verkleinert, `ImagePrep.swift` Zeilen 26 bis 36). Kein `PHAsset`, kein `fetchAssets`, kein Lese-Zugriff auf die Mediathek.
- Fotos sichern: `Handover.swift` Zeilen 25 bis 35: nur „Fotos hinzufügen“ (`.addOnly`). In `Apps/Wiederwert/project.yml` Zeilen 39 und 40 stehen nur Kamera und „Fotos hinzufügen“; keine Erlaubnis zum Lesen der Mediathek.
- iCloud-Fotos: Der Code unterscheidet nicht, ob ein gewähltes Foto lokal oder in iCloud liegt; die Auswahl-Oberfläche des iPhones liefert es aus (siehe (b)). Eigene iCloud-Zugriffe hat die App nicht: die Suche nach CloudKit, iCloud und NSUbiquitous in `Apps/Wiederwert` und `Packages/PhotoCore/Sources` findet nichts.

**(b) Öffentliche Quelle**
- Apple, UIPasteboard: https://developer.apple.com/documentation/uikit/uipasteboard , abgerufen 2026-12-06. Zitat: „notifies the user when an app gets general pasteboard content“ (voller Satz: ab iOS 14, wenn Inhalt aus einer anderen App ohne Nutzerabsicht gelesen wird). Der Text sagt auch, dass man Muster prüfen kann, ohne den Nutzer zu benachrichtigen. Dass `changeCount` keinen Hinweis auslöst, ist in dem abgerufenen Text nicht wörtlich zu belegen (Symbolnamen waren herausgefiltert): **offen**.
- Apple, Auswahl von Fotos (Beispielprojekt): https://developer.apple.com/documentation/photokit/selecting-photos-and-videos-in-ios , abgerufen 2026-12-06. Zitat: „Apps don’t need to request photo library permission when using either class“ (gilt für `PHPickerViewController` und `PhotosPicker`; beide zeigen die Auswahl außerhalb der App).
- Apple, PhotosPicker: https://developer.apple.com/documentation/photosui/photospicker , abgerufen 2026-12-06. Zitat: „tries to download data from iCloud Photos without a network connection“ (aus dem Beispiel eines Fehlers). Daraus folgt: Liegt das gewählte Foto in iCloud-Fotos, kann es beim Auswählen von dort geladen werden. Das passiert zwischen iPhone und iCloud des Nutzers, nicht über Wiederwert. Ob die App dabei den Originalnamen, den Aufnahmeort oder Metadaten sieht: nicht belegt (offen); die App verkleinert und sendet ein neu gespeichertes JPEG.

**(c) Was Niels tun oder entscheiden muss**
1. Entscheiden, ob die Datenschutzseite das Leeren der Zwischenablage nennt (sie sagt bisher nur „die andere App liest sie erst, wenn du dort einfügst“, `privacy.html` Zeile 27).
2. Ein kurzer Test am echten iPhone, den nur er machen kann: Teil A kopieren, zu Teil B wechseln, prüfen ob die Zwischenablage leer ist; dabei darf keine Mitteilung „Wiederwert hat eingefügt“ erscheinen. Ohne diesen Test bleibt „liest nie“ nur am Quelltext belegt.
3. Auswahl eines iCloud-Fotos einmal am iPhone mit schlechter Verbindung probieren (erwartet: Hinweis „Dieses Foto konnte nicht geladen werden“, `capture.loadFailed`). Wenn das Foto nicht ankommt, ist das eine Funktionsfrage, keine Datenschutzfrage.

**(d) Vorschlag Datenschutz-Satz**
- DE: „Wiederwert legt Titel und Text nur auf deinen Tipp in die Zwischenablage und liest ihren Inhalt nicht. Hat die App etwas kopiert und du öffnest ein anderes Teil oder eine andere Plattform, kann sie diesen Text wieder entfernen. Deine Fotomediathek liest die App nicht: Sie bekommt nur das Foto, das du aufnimmst oder auswählst; „Foto sichern“ legt nur Fotos hinzu.“
- EN: „Wiederwert puts a title and text on the clipboard only when you tap, and does not read its contents. If the app copied something and you open another item or platform, it may remove that text again. The app does not read your photo library: it only gets the photo you take or choose; “Save photo” only adds photos.“
- Mit Übertragungs-Hinweis bei Fotos (Pflicht laut Regel): „Das Foto, das du aufnimmst oder auswählst, wird zur Auswertung übertragen (siehe oben).“ / „The photo you take or choose is sent for the analysis (see above).“

---

## Weitere Beobachtungen (nicht Teil der fünf Fragen)

- `docs/wiederwert/privacy.html` (e4wcma, Stand 30.11.2026) sagt in Zeile 7 und englisch Zeile 40 noch „Dein Bestand wird nur auf dem iPhone gespeichert“ und in Zeile 21/54 „Das Ergebnis … wird nur dort gespeichert“. Das widerspricht der Regel „nie ‚nur auf dem iPhone gespeichert‘ als Gesamtaussage“ (Backup). Die neue Oberfläche formuliert die Überschrift schon anders (`core.consent.stays.title.new` und `core.settings.privacy.title.new`, Zeilen 609/616), ist aber nicht freigegeben (`NewSurface.released = false`); auch ihre Texte enthalten noch „von uns wird keine Kopie angelegt“ (611) und „Von uns wird davon nichts gespeichert“ (618). Die Seite ist die, die im Store verlinkt wird (`STORE.md` Zeile 123).
- Verantwortlicher auf der Datenschutzseite: noch Platzhalter (`privacy.html`, Abschnitt „Verantwortlich“). Niels muss Name, Anschrift und E-Mail eintragen.
- `mode` (Angebot prüfen): Das Datenblatt (`APP.md` Zeile 153, Stand WW-0031) sagt, der Vermittler gebe `mode` nicht an die KI weiter. Auf e4wcma stimmt das nicht mehr: `resale.ts` Zeilen 533 bis 534 gibt `mode: "check_offer"` weiter (WW-0033), auf hebc7k nicht. `privacy.html` Zeilen 18/51 („Vermerk, dass es um ein Kaufangebot geht“) passt also zum e4wcma-Stand; veraltet ist die Datenblatt-Zeile. Welcher Proxy-Stand veröffentlicht ist: offen.
- Rückfrage: `privacy.html` Zeilen 17/50 nennt „deine Rückfrage zum Ergebnis“ als gesendet, das Datenblatt (`APP.md` Zeile 154) sagt, Wiederwert sende `user_question` nie. Genauigkeitsfehler der Seite, kein fehlender Hinweis.

## Zusammenfassung für die Fragebogen-Karte „vor dem Einreichen von Wiederwert“

| Frage | Belegt | Offen | Niels |
| --- | --- | --- | --- |
| 1 Training | OpenAI: Standard „nicht zum Training“ (Suchauszug); Code ohne Freigabe-Schalter | Konto-Einstellung im OpenAI-Konto; Seite selbst nachlesen | Einstellung prüfen, entscheiden ob der Satz in App/Datenschutzseite bleibt |
| 2 Vorhalten | bis zu 30 Tage Missbrauchs-Protokoll; Null-Vorhaltung nur mit Genehmigung; Code `store:false` | Preis und Auflagen der Null-Vorhaltung; Eignung für `gpt-5.4-mini` | Null-Vorhaltung anfragen ja/nein; Satz „kurz vorhalten“ entscheiden |
| 3 Cloudflare | Zusatzvertrag öffentlich, gilt als Teil des Hauptvertrags (Suchauszug) | Klicks zum Annehmen; Protokoll-Einstellung des Workers | Vertragstyp prüfen, Datenschutz-Seite ablegen, Protokolle prüfen |
| 4 eBay | Adresse mit Suchbegriff; Apple: App sieht Aufruf nicht; eBay nennt IP und Browserdaten | Ob „offenes Web“ für eine feste Seite gilt | Satz erweitern; App-Datenschutz-Angabe entscheiden |
| 5 Zwischenablage, iCloud-Fotos | Kein Lesen des Inhalts, nur Zählerstand und Leeren; kein Lese-Zugriff auf Mediathek | `changeCount` ohne Hinweis (Wortlaut), Metadaten bei iCloud-Fotos | Test am iPhone, Satz zum Leeren aufnehmen |
