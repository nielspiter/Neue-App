# clasify komplett: Produkte, Privat-App, Börsen-Anbindung, Recht, Lücken

Stand: 7.12.2026. **Grundlage nur die bereits geladenen Dateien** in `scratchpad/clasify-web/` (keine Netzabrufe):
`index.html` (Startseite), `app.html` (App-Seite inkl. JSON-LD), `verkaeufer.html` („Für Verkäufer“), `plattformen.html`
(„Für Plattformen“, **keine** Rechtsseite, sondern Werbung an Marktplätze), `business_kleinanzeigen-api.html`, `agb.html` (Stand 05.03.2026),
`llms-full.txt` (KI-Kontextdatei von clasify, „Last updated: 2026-12-07“, enthält die komplette Business-Hilfe).
Kennzeichnung: **[belegt]** = wörtlich/sinngemäß in diesen Dateien; **[nicht belegt]** = steht dort nicht; **[Zweitquelle]** = nur aus
`plattformen/clasify-recht.md` (frühere Websuche), hier nicht neu geprüft. Keine Rechtsberatung.

**Wichtigste Einschränkung vorab:** Die gesamte ausführliche Hilfe (rund 3.000 Zeilen) betrifft **clasify Business**. Zur **Privat-App** gibt es
nur die App-Seite (3 Schritte, 3 Bereiche, Plattformliste, 4 FAQ) und wenige Sätze auf der Verkäufer-Seite. Vieles zur App lässt sich daher
nur aus Business ableiten und muss in der App getestet werden (siehe Abschnitt 7).

---

## 1. Produktlandkarte

| Produkt | Zielgruppe | Form | Plattformen (Veröffentlichen) | Preis |
|---|---|---|---|---|
| **clasify App** | „private Verkäuferinnen und Verkäufer“ | Android (Google Play, öffentlich), iOS nur **TestFlight-Beta** | App-Seite: Kleinanzeigen **Live**, Flinkanzeigen **Live**, willhaben **Live/Experimental**, Vinted **Live/Experimental**, eBay **Bald verfügbar** | **kostenlos** („Beide Varianten sind kostenlos“; JSON-LD `price 0 EUR`) |
| **clasify Business** | Händler, „Sortiment, Shop oder hohem Anzeigenvolumen“ | Web-App (SaaS), `business.clasify.com` | Kleinanzeigen **Live**, Flinkanzeigen **Live**, eBay **Beta**; Roadmap WooCommerce, Shopware (als Quellen) | netto/Monat: Starter 39,90 €, Plus 59,90 €, Pro 119,90 €, Premium 199,90 € (jährlich 31,90/47,90/95,90/159,90 €/Monat); Enterprise und „AR-Pakete“ auf Anfrage; PayPal, Kreditkarte, SEPA; auch Abrechnung über Shopify möglich |
| **Kleinanzeigen-API / MCP** (Teil von Business) | Händler mit Software / KI-Assistent | MCP-Server `mcp.clasify.com/mcp` (Beta), REST-API „noch nicht verfügbar“ (Warteliste) | Kleinanzeigen, Flinkanzeigen, eBay (Beta) | ab Pro (119,90 € netto) |
| **Kleinanzeigen-Enhanced** | Kleinanzeigen-Händler (Altkunden) | Browser-Erweiterung, „mehr als 16.000 wöchentlichen Nutzern“ | nur Kleinanzeigen | in diesen Dateien **[nicht belegt]**; „ab 4,99 €/Monat“ **[Zweitquelle]**. Wird durch Business abgelöst (Hilfeartikel „Umstieg von Kleinanzeigen-Enhanced“) |
| **Kleinanzeigen-Experten by clasify** | Firmen, „Done-for-you statt do-it-yourself“ | Dienstleistung: Audit/Strategie, Setup/Launch, Testen/Optimieren, Skalieren/Reporting | Kleinanzeigen-Marketing | **[nicht belegt]** („Package configuration and consultation request“) |

**Widersprüche bei den Plattform-Angaben (alle in den eigenen Dateien):**
- `app.html`: willhaben und Vinted „Live – Experimental“; FAQ: „willhaben und Vinted sind ebenfalls live, aber zunächst experimentell angebunden. eBay ist noch nicht angebunden und folgt später.“
- `llms-full.txt` (gleiches Datum): „Upcoming platforms shown on the App page: eBay, willhaben, Vinted (Status: "Bald verfügbar").“
- `plattformen.html`: „Aktuell veröffentlicht clasify auf Kleinanzeigen und Flinkanzeigen.“
- `verkaeufer.html`: „In der App sind willhaben und Vinted zusätzlich experimentell angebunden. In clasify Business kommen eBay als Beta und Shopify hinzu.“
→ eBay gibt es nur in Business (Beta), **nicht** in der App. willhaben/Vinted nur in der App, „experimentell“.

Sonstiges: Clasify GmbH, Bautzner Str. 179, 01099 Dresden; „DSGVO-konform und mit Infrastruktur in der EU“; Datenverarbeiter laut
Datenschutz-Zusammenfassung: MongoDB Atlas, Hetzner, Cloudflare, AhaSend, Brevo, Typeform. Leitsatz „Where Pre-Loved Finds a New Home.“
Branchenseiten (Gabelstapler, Baumaschinen, Landtechnik, Nutzfahrzeuge, Gastro, Autoteile, Stellenanzeigen) zeigen: Schwerpunkt Geschäft ist B2B.

---

## 2. App für Privatverkäufer

### 2.1 Belegter Ablauf (App-Seite + JSON-LD „HowTo“, `totalTime PT2M` = 2 Minuten)

1. **Foto aufnehmen** – „Artikel fotografieren oder Bilder aus der Galerie wählen.“ (Bildschirme: „Screen zum Aufnehmen von Artikelfotos“, `foto-aufnehmen.webp`)
2. **KI erstellen lassen** – „clasify erkennt den Artikel und bereitet die Anzeige vor.“ (Bildschirme „während der Bildanalyse“, `analyse-loading.webp`, `mit-ki-erstellen.webp`)
3. **Inserieren** – „Fertige Anzeige prüfen und auf verbundenen Plattformen veröffentlichen.“ (`artikel-erstellt.webp`)

Was die KI liefert (wörtlich): „passende Kleinanzeigen mit Titel, Beschreibung und weiteren Anzeigeninformationen“ (App-FAQ);
„fertige Anzeige mit Titel, Beschreibung und Preisvorschlag“ und „Der KI-Preisvorschlag orientiert sich am Markt“ (Verkäufer-Seite);
allgemein „KI-Unterstützung bei Titel, Beschreibung, Kategorie und Preis“ (Für-Plattformen-Seite).

### 2.2 Belegte Verwaltungsfunktionen der App

| Funktion | Wortlaut | Quelle |
|---|---|---|
| Startbildschirm | „Alles im Blick – Artikel, Status und Wert direkt auf dem Startscreen.“ / „Home Screen mit Artikel- und Plattformübersicht“ | app.html |
| Artikelliste | „Artikel verwalten – Gespeicherte, aktive und pausierte Anzeigen sauber sortiert.“ | app.html |
| Plattformen | „Plattformen steuern – Live-Anzeigen und verbundene Marktplätze an einem Ort.“ | app.html |
| Profil | Bild-Alt: „Profilbereich mit Live-Anzeigen“ | app.html |
| Gesamtwert | „…was online ist, was pausiert, was verkauft wurde und welchen Wert deine Artikel insgesamt haben“ | verkaeufer.html |
| Zentral pflegen | „Du verwaltest deine Artikel und Anzeigen zentral in clasify: erstellen, veröffentlichen, pausieren, bearbeiten und löschen.“ (gilt für clasify allgemein, nicht ausdrücklich nur App) | verkaeufer.html |
| Mehrfach-Veröffentlichen | „veröffentlichst du aus clasify heraus auf mehreren Marktplätzen gleichzeitig“ | verkaeufer.html |
| featureList (JSON-LD) | „KI-gestützte Anzeigenerstellung aus Fotos“, „Artikelverwaltung für gespeicherte, aktive und pausierte Anzeigen“, „Veröffentlichung auf verbundenen Kleinanzeigen-Plattformen“, „Übersicht über Artikel, Status, Wert und Plattformen“ | app.html |

### 2.3 Gefragte Punkte, für die es zur **App** keinen Beleg gibt

| Punkt | Stand in den Texten | Was Business dazu sagt (nur Hinweis, nicht übertragbar ohne Test) |
|---|---|---|
| Fotos: Anzahl | App: **[nicht belegt]** | Business-KI: „bis zu 10 Bilder“ pro Durchgang; KI-Bildsortierung wählt Hauptbild; Bilder/Artikel Pro 20, Premium 40 |
| Galerie | belegt („aus der Galerie wählen“) | – |
| Mehrere Artikel aus einem Foto / Stapel | **[nicht belegt]** | Business: KI nur „wenige Erstellungen pro Minute“, „in Blöcken arbeiten“ |
| Hinweise an die KI (Marke, Mängel) | App: **[nicht belegt]** | Business: „kurze Hinweise“, KI-Vorgaben Prefix/Suffix/Instruktionen |
| Preis anpassen | nur „Preisvorschlag“, „Prüfen, anpassen, veröffentlichen“ | Business: Preis im Artikel ändern, dann „mit Live-Aktualisierung“ speichern |
| Preis automatisch senken/erhöhen | **[nicht belegt]** (keine Preisautomatik irgendwo) | Business-Massenbearbeitung: „relative adjustment including percentages“ (ab Plus), nur manuell ausgelöst |
| Aktualisieren / Neu einstellen („Hochschieben“) | App: **[nicht belegt]** | Business: „Neu inserieren“ = „Bestehende Anzeigen entfernen und neu einstellen“; Wiederholung: „Zu jedem Termin wird die bestehende Anzeige gelöscht und neu eingestellt … Die alte Anzeige inklusive ihrer bisherigen Aufrufe verschwindet dabei.“ |
| Status | belegt: gespeichert, aktiv, pausiert, (verkauft) | Business-Status: Aktiv, Pausiert, In Bearbeitung/Ausstehend, Fehler, Gelöscht; Flinkanzeigen zusätzlich archiviert/abgelehnt |
| „Verkauft“ und überall entfernen | nur Marketing: „Nach dem Verkauf daran denken, überall zu löschen“ (Ohne-clasify-Szenario) | Business: eBay-Ausverkauf pausiert Kleinanzeigen-Anzeige automatisch |
| Zähler / Gamification / Abzeichen | **[nicht belegt]** – nur „Wert“ der Artikel auf dem Startbildschirm | Business-Statistik: Aufrufe, Favoriten, Nachrichten, Profilbesuche (nur Kleinanzeigen) |
| Nachrichten / Antworten in der App | **[nicht belegt]**; Verkäufer-Seite: Autoantworten ausdrücklich „für Händler“ | Business: Posteingang nur Kleinanzeigen, bis 3 Bilder anhängen, Textvorlagen, Autoresponder (Plan-Limits) |
| Konto bei clasify nötig | AGB 3.1: Vertrag „mit der Registrierung und Freischaltung eines Kontos“ → ja, Konto nötig | – |
| Speicherung | AGB 10.1: „Datensicherungen der in der SaaS-Plattform **und der App** gespeicherten Daten“ → App-Daten liegen auf clasify-Servern | – |

### 2.4 App-Preise und Grenzen
- **Preis:** kostenlos; kein Abo, keine In-App-Käufe genannt. AGB 2.3 erlaubt aber „kostenlose Basisversionen mit eingeschränktem Funktionsumfang“, AGB 3.3: „Kostenpflichtige Abonnements werden über die Webseite des Anbieters abgeschlossen.“ → späteres Bezahlmodell möglich, Geschäftsmodell der App derzeit unklar (vermutlich Zubringer zu Business).
- **Grenzen (belegt):** iOS nur TestFlight-Beta (nicht im App Store); eBay fehlt in der App; willhaben/Vinted „experimentell“; KI-Fehler: Business-Hilfe warnt „Die KI erkennt nicht jedes Detail zuverlässig.“
- **Grenzen (offen):** ob Kleinanzeigen in der App mit **Privatkonto** geht (siehe 3.2), Mengen-Limits, Bilderzahl, Nachrichten.

---

## 3. Verbindung zu den Börsen

### 3.1 Wie verbunden wird (belegt nur für Business)

**Kleinanzeigen** (Hilfe „Kleinanzeigen-Konto verbinden“):
> „Klicke auf **Konto hinzufügen** oder **Verbinden**. Melde dich im angezeigten Fenster mit deinem Kleinanzeigen-Konto an. Schließe die Verbindung ab und warte, bis clasify Business das Konto anzeigt.“

→ Anmeldung in einem von clasify angezeigten Fenster mit Kleinanzeigen-Zugangsdaten. **Kein OAuth** erwähnt (bei eBay dagegen ausdrücklich Weiterleitung). Ob Passwort oder nur Sitzung gespeichert wird: **[nicht belegt]**. Wo die Sitzung liegt: Die Aktionen laufen als Hintergrund-Aufgaben und geplante Jobs (auch wiederkehrend ohne Nutzer), Nachrichten werden abgerufen, Autoresponder antwortet → die Verbindung muss **auf dem Server** gehalten werden (Ableitung, nicht wörtlich). AGB 2.4: „stellt die Software auf seinen Servern oder bei einem externen Hosting-Dienstleister bereit“.

> „Ist das Konto bereits mit einem anderen clasify-Business-Zugang verbunden?“ (Fehlerliste) → ein Kleinanzeigen-Konto nur an einen clasify-Zugang.
> „Über **Übernehmen aus** oben rechts holt clasify Kontaktname, PLZ, Ort und Impressum aus einem verbundenen Kleinanzeigen-Konto.“

**Selbstauskunft zum Status gegenüber Kleinanzeigen** (wörtlich, zweimal):
> „Die Kleinanzeigen API ist ein Angebot von clasify Business, also der Clasify GmbH, nicht von Kleinanzeigen. … **Wir gehen keinen offiziellen Weg, unser Vorgehen ist aber mit Kleinanzeigen abgestimmt und wir stehen mit Kleinanzeigen in Kontakt.**“
> „Die Kleinanzeigen API ist ein Angebot der Clasify GmbH aus Dresden, nicht von Kleinanzeigen selbst.“
> „Kann ich damit Anzeigen anderer Nutzer durchsuchen, Preise beobachten oder Suchagenten bauen? Nein. Die Kleinanzeigen API arbeitet nur mit deinem eigenen Konto. Für Marktdaten, Suchalarme oder Preisvergleiche ist sie nicht gedacht.“

Wunschbild an die Börsen (plattformen.html), zeigt, dass es **heute keine** offizielle Anbindung gibt:
> „Die Anbindung erfolgt **idealerweise** über eine offizielle API mit OAuth, sodass Verkäufer ihre Konten sicher verbinden und clasify Inserate in ihrem Namen erstellen und verwalten kann.“
> „Statt unkoordinierter Einzeltools und Scraping-Lösungen erhalten Sie einen Ansprechpartner, transparente Zugriffe und die Möglichkeit, Regeln und Limits gemeinsam zu definieren.“

### 3.2 Kleinanzeigen PRO: Business ja, App unklar
- **Business (wörtlich):** „Für Kleinanzeigen.de ist ein Kleinanzeigen PRO-Konto bzw. ein passendes PRO-Paket für dein Kleinanzeigen-Konto erforderlich.“ / „All plans require a Kleinanzeigen Pro or real-estate (Immobilien) package on kleinanzeigen.de.“ / „Setzt ein Kleinanzeigen-Pro-Paket voraus.“ Dazu Pflicht-Impressum im Inserierungsprofil („Ohne diese Angaben können Anzeigen fehlerhaft oder gar nicht erstellt werden“). „Freie Inserierungen“ kommt „aus dem Kontingent deines Kleinanzeigen-Pakets, nicht aus deinem clasify-Paket“.
- **App:** **Kein Wort** zu PRO, Impressum oder Kontotyp. Die App richtet sich an Privatleute und nennt Kleinanzeigen „Live“. Ob ein **privates** Kleinanzeigen-Konto in der App verbunden werden kann, ist aus den Texten **nicht** zu klären. Die frühere Websuche ([Zweitquelle], `clasify-recht.md`) ging von „nur mit PRO“ aus – das stützt sich aber auf die Business-Hilfe. **Wichtigste Testfrage.**

### 3.3 eBay (nur Business, Beta) – einzige echte OAuth-Anbindung
> „Du brauchst ein eBay-Konto, privat oder gewerblich. Pro clasify-Konto verbindest du ein eBay-Konto.“
> „Klicke auf **Mit eBay verbinden**. Du wirst zu eBay weitergeleitet. Melde dich bei eBay an und bestätige den Zugriff.“
> „eBay beendet den Zugriff nach einiger Zeit. Kurz vorher erscheint **Verbindung läuft bald ab**.“
Festpreis, „gültig bis auf Widerruf“, Titel max. 80 Zeichen, bis 24 Bilder, Kategorie/Zustand aus Titel+Beschreibung ermittelt, Marktplätze .de/.at/.fr/.it/.es/.nl/.be; „Ist ein Artikel durch eBay-Verkäufe ausverkauft, pausiert clasify seine aktive Kleinanzeigen-Anzeige“; „eBay kennt kein Pausieren“; geplante Artikel nur Kleinanzeigen. In der App: „eBay ist noch nicht angebunden und folgt später.“

### 3.4 Flinkanzeigen (Live in App und Business)
> „Für Flinkanzeigen reicht ein normaler Flinkanzeigen-Account. Ein Kleinanzeigen PRO-Konto ist nur für die Nutzung von Kleinanzeigen.de in clasify Business relevant.“
> „Starte die Verbindung und melde dich bei Flinkanzeigen an.“ (Art der Anmeldung offen)
> „Flinkanzeigen kann für Anzeigen genutzt werden. Nachrichten und Statistiken in clasify Business zeigen aktuell aber Daten aus Kleinanzeigen.de.“
Status u. a. „abgelehnt“, „archiviert“: „Manche Status kommen von der Plattform.“

### 3.5 willhaben / Vinted (nur App, „experimentell“)
Einziger Wortlaut: „willhaben und Vinted sind ebenfalls live, aber zunächst experimentell angebunden.“ Verbindungsart, Kontotyp, Funktionsumfang: **[nicht belegt]**. „Session-Handling“ laut Forum **[Zweitquelle, unsicher]**.

### 3.6 Zusammenfassung
- Offiziell (OAuth, vom Anbieter gewährt): **nur eBay** (Business).
- Kleinanzeigen: Login-Fenster, nach eigener Aussage „kein offizieller Weg“, nur mit PRO (Business). Duldung, kein Vertrag einsehbar.
- Alles läuft über clasify-Server (Jobs, Autoresponder, Abgleich), nicht nur auf dem Gerät.

---

## 4. Recht und Haftung (wörtliche Zitate)

**Hinweis:** `plattformen.html` ist keine Rechtsseite, sondern die Werbeseite „Für Plattformen“. Rechtstexte stehen nur in den AGB (Stand 05.03.2026; gelten für Business **und** App, 1.1). Datenschutzerklärung und Impressum liegen nicht als Datei vor, nur die Zusammenfassung in `llms-full.txt`.

**Verantwortung des Nutzers**
- 5.2: „Die Software darf nur für gesetzlich zulässige Zwecke und **im Einklang mit den Nutzungsbedingungen der jeweils angebundenen Plattformen** verwendet werden.“
- 9.2: „Der Kunde ist für die Rechtmäßigkeit der über die Software erstellten und veröffentlichten Inhalte selbst verantwortlich. Er stellt den Anbieter von sämtlichen Ansprüchen Dritter frei, die aus einer rechtswidrigen Nutzung der Software durch den Kunden resultieren.“
- 9.3: „…nur im Rahmen der geltenden gesetzlichen Bestimmungen und der Nutzungsbedingungen der jeweils angebundenen Plattformen zu nutzen. Insbesondere darf die Software nicht für Spam, Betrug oder sonstige missbräuchliche Handlungen eingesetzt werden.“
- 9.1: Zugangsdaten geheim halten; 4.2: „Eine Weitergabe von Zugangsdaten an Dritte ist unzulässig.“

**Sperren durch Börsen – Risiko beim Nutzer**
- 5.2 Satz 2: „**Wird der Kunde bei einer angebundenen Plattform aufgrund einer Nutzung der Software gesperrt, befreit ihn dies nicht von der Zahlung der Vergütung.**“
- 14.1: „**Die Nutzung der Software erfolgt auf eigenes Risiko. Der Anbieter haftet nicht für etwaige Ansprüche angebundener Plattformen gegenüber dem Kunden für die Nutzung der Software.**“

**Abhängigkeit von den Börsen**
- 3.6: Fristlose Kündigung durch clasify, wenn „der Anbieter seine Software aufgrund von Änderungen oder Einschränkungen der angebundenen Plattformen nicht mehr oder nur mit unverhältnismäßigem Aufwand erbringen kann.“
- 3.7: Dann „Ein Anspruch des Kunden auf Schadensersatz ist ausgeschlossen, es sei denn …vorsätzlich oder grob fahrlässig“.
- 8.1: Änderungsrecht, „wenn sich angebundene Plattformen einschließlich ihrer Schnittstellen und Funktionen ändern“.
- 13.2: „Keine Mängel … sind Funktionseinschränkungen, die auf Änderungen der angebundenen Plattformen, der Betriebssysteme oder der Browser zurückzuführen sind“.

**Haftung allgemein**
- 14.2 unbeschränkt bei Leben/Körper/Gesundheit, Vorsatz, grober Fahrlässigkeit; 14.3 leichte Fahrlässigkeit nur bei wesentlicher Vertragspflicht, begrenzt auf „vorhersehbaren und vertragstypischen Schaden“; 14.4 Ausschluss bei Mitverschulden.

**Datenschutz / Datenverarbeiter**
- 12.1: „Bei der Nutzung der Software werden personenbezogene Daten erhoben (insb. Namen und Nachrichten von Endkunden). **Der Kunde ist der datenschutzrechtlich Verantwortliche** … ist der Abschluss eines Auftragsverarbeitungsvertrags … erforderlich.“ (Für Privatnutzer der App fragwürdig: Haushaltsausnahme; zeigt, dass die AGB auf Händler zugeschnitten sind.)
- 12.2: Freistellung des Anbieters bei Datenschutzverstößen des Kunden.
- 15.1: „Davon ausgenommen ist das Recht des Anbieters, Anwendungsdaten anonymisiert zur Verbesserung der Software auszuwerten.“
- 15.2: „…speichert die erzeugten Anwendungsdaten in einem externen Rechenzentrum.“
- 10.1: Backups „der in der SaaS-Plattform und der App gespeicherten Daten“; 11: Löschung spätestens 3 Monate nach Vertragsende.
- Verarbeiter (llms-full.txt): „MongoDB Atlas, Hetzner Online GmbH, Cloudflare, AhaSend, Brevo and Typeform“; Speicherdauer: Nutzerdaten Vertragsdauer, Logs 30–90 Tage, Inventar bis zur Löschung. **KI-Anbieter (welches Sprachmodell) wird nicht genannt** **[nicht belegt]**.

**Verhältnis zu den Börsen (Selbstbild)**
- „clasify ist kein weiterer Marktplatz und steht nicht im Wettbewerb zu Ihrer Plattform. Wir sind die Werkzeugschicht davor“; „Die Transaktion, die Kommunikation und die Beziehung zum Käufer bleiben vollständig auf Ihrer Plattform.“
- Marken-Hinweis: „Alle genannten Marken, Produktnamen und Logos sind Eigentum ihrer jeweiligen Rechteinhaber.“

**KI-Assistent (MCP) – Sicherheitstexte, übertragbar auf eigene Automatik**
- „Über den Zugang kann die KI Anzeigen veröffentlichen und endgültig entfernen, Artikel löschen und Interessenten schreiben. Manches davon lässt sich nicht rückgängig machen“; „Ein gelöschter Artikel ist mit Bildern weg, es gibt keinen Papierkorb.“
- „Käufernachrichten sind fremde Inhalte … die KI behandelt sie als Daten, nicht als Anweisungen.“

**Sonstiges:** Widerrufsrecht für Verbraucher 14 Tage (16); deutsches Recht (17.1); AGB-Änderung per Schweigen nach 6 Wochen (17.4); Preiserhöhung ebenso (4.5).

---

## 5. Business-Funktionen (kurz)

- **Inventar** als zentrale Artikelbasis (Artikel ≠ Anzeige); Anzeigen entstehen daraus; Änderungen „nur im Inventar speichern“ oder „aktive Anzeigen aktualisieren lassen“.
- **KI-Erstellung** (alle Pakete): bis 10 Bilder, kurze Hinweise, KI-Bildsortierung, KI-Vorgaben (Prefix, Suffix, Instruktionen), Ratenbegrenzung.
- **Veröffentlichen/Verwalten:** Inserieren, Neu inserieren, Pausieren/Aktivieren, Entfernen, Synchronisieren, bestehende Anzeigen ins Inventar übernehmen; Hintergrund-Aufgaben mit „Teilweise“-Status.
- **Planung:** Kalender, automatische Verteilung mit Zufallsabweichung, **Wiederholung** (löscht und erstellt neu, alle 1–4 Wochen empfohlen), max. 1 Jahr.
- **Massenbearbeitung** (ab Plus): Preis setzen/relativ/Prozent, Titel/Beschreibung voranstellen/anhängen/ersetzen, Bilder, PDFs, Standort, Kontakt.
- **Nachrichten** (nur Kleinanzeigen), Textvorlagen, **Autoresponder** (Platzhalter `{Sender}`, `{Titel}`, Verzögerung 0–120 min, Regeln ab Plus).
- **Statistik** (nur Kleinanzeigen): Aufrufe, Favoriten, Nachrichten, Profilbesuche, PDF-Report.
- **Quellen:** Shopify (Import ab Plus, Auto-Sync ab Pro), Feed CSV/JSON/XML/Google Sheets, coveto-Jobfeed.
- **MCP-Zugang** für Claude/Claude Code/Codex (Beta, ab Pro), REST-API geplant.
- Limits je Paket: aktive Anzeigen, Inventar, Team, Autoresponder-Antworten, geplante Jobs; plus Kleinanzeigen-Kontingent.

---

## 6. Stärken, Schwächen, Risiken – und was eine bessere Privat-App besser machen kann

**Stärken**
- Eine Erfassung, mehrere Börsen; echtes Einstellen statt nur Text kopieren (bei Flinkanzeigen ohne PRO).
- Erfahrung und Reichweite: 16.000+ wöchentliche Enhanced-Nutzer, sehr ausführliche, ehrliche Hilfe (z. B. „KI kann sich irren“, „kein Papierkorb“).
- Sauberes Datenmodell (Artikel vs. Anzeige), Status-Übersicht, Gesamtwert, Hintergrund-Aufgaben.
- Kostenlose App, Android öffentlich.

**Schwächen**
- Privat-App ist dünn beschrieben, iOS nur TestFlight; eBay fehlt in der App; willhaben/Vinted „experimentell“.
- Kleinanzeigen-Weg nach eigener Aussage „kein offizieller Weg“; in Business nur mit PRO + Impressum – für Privatleute vermutlich nicht nutzbar.
- Nachrichten, Statistik, Autoresponder nur für Kleinanzeigen (also nur PRO).
- „Hochschieben“ = löschen und neu einstellen, Aufrufe gehen verloren.
- Keine Belege für Preis-Beratung über einen Vorschlag hinaus (keine Spanne, keine Begründung, keine Quelle, keine Preissenkungs-Hilfe).
- AGB auf Händler zugeschnitten (Kunde = Datenschutz-Verantwortlicher, AV-Vertrag).

**Risiken (für clasify-Nutzer)**
- Kontosperre bei der Börse trägt allein der Nutzer (AGB 5.2, 14.1).
- Anbindung kann jederzeit wegbrechen; clasify darf dann fristlos kündigen ohne Schadensersatz (3.6, 3.7).
- Börsen-Zugang liegt auf clasify-Servern (Datenabfluss, Vertrauen); App-Daten werden serverseitig gespeichert.
- Duldung durch Kleinanzeigen nicht schriftlich belegt.

**Was eine bessere Privat-App besser machen kann**
1. **Ehrlich ohne Fernsteuerung:** Anzeige fertig machen und zum Einstellen übergeben (Teilen/Kopieren/Bilder speichern), Daten nur auf dem Gerät – kein Börsen-Passwort, kein Sperr-Risiko, keine PRO-Pflicht. Das ist für Privatleute ein klarer Vorteil gegenüber clasify.
2. **Bessere Preis-Hilfe:** Spanne statt Einzelwert, Begründung, Sicherheitsstufe, Quelle, Schnell-/Normal-/Geduldig-Preis; Erinnerung „nach 7 Tagen ohne Anfrage 10 % senken“ – bei clasify nicht belegt.
3. **Alle Börsen inkl. eBay, Vinted, willhaben** als zugeschnittene Texte (Titellängen: Kleinanzeigen 65, Flinkanzeigen 100, eBay 80 – clasify kürzt nur).
4. **„Verkauft“-Ablauf:** Checkliste „überall entfernen“, Erlös erfassen, Gesamtwert/Erlös-Zähler (clasify zeigt nur „Wert“).
5. **Antwort-Hilfen für Privatleute:** Textbausteine (noch da? Versand? letzter Preis?) zum Kopieren, Betrugswarnungen – clasify hat das nur für Händler und nur Kleinanzeigen.
6. **„Neu einstellen“ bewusst erklären:** Hinweis, dass Löschen + Neu Aufrufe kostet und Börsen-Regeln (Mehrfach-Anzeigen) zu beachten sind.
7. Sofort im App Store (iOS), klare Privatsphäre, KI-Anbieter offen nennen.

---

## 7. Lücken-Liste (aus den Texten nicht klärbar → Test in der App)

Legende Testart: **Video** = kurzes Bildschirmvideo der App reicht (ohne Börsen-Verbindung oder nur Ansicht); **Konto** = verbundenes Testkonto bei der Börse nötig (eigenes Wegwerf-Konto, keine echten Daten).

| Nr | Offene Frage | Wichtig fürs Soll-Konzept | Testart |
|---|---|---|---|
| 1 | Kann in der App ein **privates** Kleinanzeigen-Konto verbunden werden, oder kommt PRO-/Impressum-Pflicht? Was zeigt die App dann an? | **hoch** | Konto (privates Kleinanzeigen-Testkonto) |
| 2 | Wie sieht der Login aus (eingebettetes Fenster mit Passwort? Weiterleitung?), Hinweistexte, wird „angemeldet bleiben“ gespeichert, läuft er ab? | **hoch** | Video reicht für das Fenster; Ablauf/Ablaufen nur mit Konto |
| 3 | Ablauf am Gerät: Zahl der Tipper und Zeit von Foto bis fertiger Anzeige; Kamera vs. Galerie; Bilder-Höchstzahl; Hinweis-Feld für Marke/Mängel | **hoch** | Video |
| 4 | Qualität und Form der KI: welche Felder (Kategorie, Zustand, Versand, VB/Festpreis), Preisvorschlag als Zahl oder Spanne, Begründung/Quelle? Fehlerrate bei 5–10 Testartikeln | **hoch** | Video (mehrere Artikel) |
| 5 | Preis anpassen/erhöhen/senken in der App: nur Feld ändern oder Vorschläge/Automatik? Wird die Live-Anzeige direkt geändert? | **hoch** | Ansicht per Video; Wirkung auf der Börse nur mit Konto |
| 6 | „Aktualisieren“/„Neu einstellen“ in der App: gibt es das, wird gelöscht+neu erstellt (Aufrufe weg) oder nur bearbeitet? Planung/Wiederholung in der App? | mittel | Konto |
| 7 | Mehrere Artikel: ein Foto mit mehreren Gegenständen, Stapel-Erfassung, Entwürfe-Liste | mittel | Video |
| 8 | Statusmodell und „verkauft“: Wie markiert man verkauft, wird dann auf allen Börsen entfernt/pausiert? | **hoch** | Ansicht Video; Wirkung Konto |
| 9 | Zähler/Gamification: was zeigt „Wert“ (Summe Preisvorschläge? Erlös?), gibt es Abzeichen, Serien, Statistiken (Aufrufe) für Privatleute? | mittel | Video (Statistiken nur mit Konto) |
| 10 | Nachrichten in der App: Posteingang? Antworten, Vorlagen, Auto-Antwort für Privatleute? | mittel | Konto |
| 11 | Flinkanzeigen, willhaben, Vinted in der App: Verbindungsart, was „experimentell“ praktisch heißt, Fehlerquote | mittel | Konto je Börse |
| 12 | Design/Aufbau: Menüleiste, Startbildschirm, Leere Zustände, Erklär-Einstieg (Onboarding), Ton der Texte, Hell/Dunkel | mittel | Video |
| 13 | Konto bei clasify: Pflicht vor erster Nutzung? Welche Daten werden abgefragt, Einwilligungen, Zustimmung zur KI-Auswertung? | mittel | Video |
| 14 | Bezahlschranken/Limits in der App (Anzahl KI-Erstellungen, Anzeigen), Hinweise auf Business-Upsell, Werbung | mittel | Video (bei längerer Nutzung) |
| 15 | Datenschutz-Details: welcher KI-Anbieter, wo werden Fotos/Börsen-Zugänge gespeichert, Konto-Löschung in der App | mittel | nicht per Video; Datenschutzerklärung lesen (liegt nicht als Datei vor) |
| 16 | iOS-Fassung: Funktionsgleich mit Android? (iOS nur TestFlight) | niedrig | Video (Android reicht für Soll-Konzept) |
| 17 | Text-Anpassung je Börse (Titelkürzung, Kategorien) und Ergebnis auf der Börse | niedrig | Konto |
| 18 | Kleinanzeigen-Enhanced-/Experten-Preise | niedrig | kein App-Test, nur Webseite |

**Kurzfazit zur Testplanung:** Ein Bildschirmvideo (Android, ohne Börsen-Verbindung, 5–10 Artikel) klärt Nr. 3, 4, 7, 9, 12, 13, 14 und den Anblick von 2, 5, 8. Nur ein **verbundenes privates Testkonto** (Kleinanzeigen, ideal auch Flinkanzeigen/Vinted) klärt die strategisch wichtigste Frage Nr. 1 sowie 5, 6, 8, 10, 11 in ihrer Wirkung. Testkonten nur als Wegwerf-Konten ohne echte Daten anlegen; Sperr-Risiko beachten (AGB 5.2/14.1 schieben es auf den Nutzer).
