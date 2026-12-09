# Wiederwert: Abgleich Inhaber-Video 9.12.2026 (Antwort Zugang 1, Dauerlauf Wiederwert)

Bezug: `docs/auftraege/wiederwert-soll-video-2026-12-09.md` (8dde4975). Code-Stand: e4wcma 9628f4e3 + Zweige WW-0190–0193.

## 1) Abgleich A–E

| Punkt | Stand | Wo |
|---|---|---|
| A1 Logo „Wiederwert“ oben | **neu, vorbereitet** | WW-0193 (Zweig `claude/konto1-ww-0193`): Kopfzeile „Wiederwert“ statt „Dein Stapel“ (neue Oberfläche) |
| A2 anderer Name für „Stapel“ | neu | Entwurf (Reiter heißt „Stapel“, Titel „Dein Stapel“) |
| A3 Übersicht mit Zahlen | **teilweise** | Filterleiste mit Zählern „Angaben prüfen / Übergeben / Online / Verkauft“ (`StackFilterBar`), große Zahl „liegen bereit“ (Summe selbst bestätigter Preise). Werte je Stand (Wert online, Wert verkauft) fehlen |
| A4 Tätigkeiten als Ablauf | **teilweise** | „n Teile brauchen dich“, je Zeile eine Aufgabe; „Verkaufs-Fahrplan“ je Teil. Kein durchgehender Fluss auf der Startseite |
| B1–B2 Fotos aus Mediathek in Behälter | **steht** | „Fotos sortieren“ (bis 40 Artikel / 120 Fotos, `PhotoStackSheet`) |
| B3 Zuordnung Artikel × Börsen | **steht** | Häkchen-Tafel „Teile wählen“ → „Wo einstellen?“ (alle vorgewählt, je Teil Zeile umschaltbar) |
| B4 OK, dann App aktiv | **teilweise** | „Inserate erstellen (n)“ führt der Reihe nach durch die Einstell-Hilfe; kein Erstellen im Hintergrund |
| B5 Anzeige je Börse mit deren Feldern | **teilweise** | Felder je Börse (`Boerse.fields`, Einstell-Hilfe kopiert Feld für Feld); Kleinanzeigen, Vinted, eBay ausgebaut, willhaben/Ricardo/tutti angelegt; 1:1-Vollständigkeit gegen die echten Formulare **unbelegt** |
| B6 empfohlener Text und **Preis** | **teilweise** | Text-Vorschlag ja, änderbar. Preis: App schlägt bewusst **keinen** Preis vor (Messung: Orientierung traf 6/20 an neuen Teilen, `APP.md`); nur „grobe Orientierung“. Ein empfohlener Preis braucht die Entscheidung des Inhabers |
| B7 Bestätigen → Veröffentlichen | **teilweise** | Heute Übergabe (Kopieren + Börse öffnen). Veröffentlichen nur eBay gebaut (`EbayPublisher`), **nicht aktiv** (Schlüssel fehlen) |
| B8 Status „übergeben“ oben | **steht** | Stand „Übergeben“ in der Filterleiste |
| C1 Ursprungsfotos ändern | **teilweise** | „Foto zuschneiden“, „Weitere Fotos hinzufügen“; Austausch aller Fotos nach dem Ergebnis nicht geprüft |
| C2 Anzeige ändern | **steht** | Angaben im Stapel bearbeiten (`StackItemEditCard`), Texte neu |
| C3 „Aktualisieren“ bei der Börse | **neu** | Nicht gebaut (auch bei eBay kein updateOffer im Code). Bei anderen Börsen nur von Hand |
| D Einnahmen aus Rückmeldungen | **teilweise** | Einnahmen aus eigenen Eingaben („verkauft für“), Sparziel-Ring, Kennzahlen, Abzeichen. Rückmeldung der Börsen: nur eBay technisch möglich (siehe 2) |
| E1 Börsen „verbinden“ mit Zustand | **teilweise** | „Verbinden mit Börsen“ (Notschalter, Ausschalter je Börse, Zustimmung, Tagesgrenze, `BoerseSafety`); „Mit eBay verbinden“ gebaut, erscheint erst mit Schlüssel; „Börsen und Angaben“ = nur Auswahl |
| E2 Grafik/Reihenfolge Börsen | neu | Entwurf |
| E3 „Einmal fragen statt jedes Mal“ | steht, Rückfrage | Überschrift der Börsen-Einrichtung (`boerse.setup.once`); Inhaber unentschieden |
| E4 Abend-Runde raus | **vorbereitet** | WW-0193 (geplante Erinnerung wird beim Start zurückgenommen) |
| E5 Sparziel raus | **vorbereitet (Profil)** | WW-0193. Achtung: Sparziel steckt noch im Einnahmen-Ring und in der Startfrage „monthgoal“ → gehört zu D |
| E6 Ladenhüter | bleibt | – |
| E7 Abo-Bereich | bleibt | Kern |
| E8 Datenschutz überarbeiten | neu | Wortlaut nur mit Ja des Inhabers |
| E9/E11 Zustimmung, Hilfe, Sprache, Rechtstexte | bleiben | – |
| E10 „Begrüßung neu starten“ raus | **vorbereitet** | WW-0193 (nur noch in Test-Bauten) |
| E12 feste Einstellungen **je Börse** | **teilweise** | Heute einmal für alle: Versandart, PLZ, Preisart (VB), fester Satz am Ende. Je Börse getrennt: neu |

## 2) Machbarkeit je Börse

Recherche über Suchergebnisse; die Entwickler- und Hilfeseiten (developer.ebay.com, themen.kleinanzeigen.de, pro-docs.svc.vinted.com, help.ricardo.ch) sind von hier gesperrt und nicht direkt gelesen. Vor jeder Zusage direkt nachlesen.
a = amtliche Schnittstelle, b = nur Übergabe von Hand (Schnittstelle höchstens für Händler/Partner), c = nicht möglich oder durch die Bedingungen verboten.

| Börse | Verbinden | Veröffentlichen | Aktualisieren | Rückmeldung online/verkauft/Erlös |
|---|---|---|---|---|
| **eBay** | a: OAuth (Nutzer stimmt bei eBay zu, App sieht kein Passwort). Entwicklerkonto + Schlüssel; Pflicht-Benachrichtigung bei Kontolöschung (sonst kein Zugang) | a: Sell Inventory API (createOffer → publishOffer), Lagerort nötig | a: updateOffer (über die Inventory API erstellt → nicht mit ReviseItem änderbar) | a: Fulfillment API getOrders; Erlös über Finances API nur nach zusätzlicher eBay-Prüfung |
| **Kleinanzeigen** | b/c: keine öffentliche Schnittstelle gefunden | b; Automatik wahrscheinlich c (Crawler-/Scraper-Verbot laut Drittquelle, Originaltext unbelegt; Kontosperren belegt) | b/c | b/c |
| **Vinted** | b: Schnittstelle nur für ausgewählte gewerbliche Pro-Konten (Freigabeliste) | b (nur Pro) | b (nur Pro) | b (nur Pro); für Privatkonten c: Bedingungen verbieten „bots, scraping programs …“ |
| **willhaben** | b: keine öffentliche Schnittstelle gefunden; Händler-Schnittstelle unbelegt; Bot-Klausel unbelegt | b | b | b |
| **Ricardo** | a nur mit Partnerschaft (Partner-Kennung, Anmeldung auf ricardo.ch-Seite, Token 180 Tage); Zugangsdaten außerhalb Ricardo-Anwendungen einzugeben ist verboten | a mit Partnerschaft (Einzelheiten unbelegt; ob neue Partner aufgenommen werden: unbelegt) | wie links | wie links |
| **tutti.ch** | b: keine öffentliche Schnittstelle gefunden; Bot-Klausel unbelegt | b | b | b |

Quellen (Auszug): developer.ebay.com/develop/guides/authorization; …/sell/marketplace-user-account-deletion; …/api-docs/sell/inventory/resources/offer/methods/createOffer und updateOffer; …/develop/api/sell/fulfillment_api.md; …/api-docs/sell/finances/resources/payout/methods/getPayouts; vinted.co.uk/pro/integrations; vinted.com/old-terms-and-conditions; help.ricardo.ch/hc/fr/articles/115002974805-Authentication; heise.de/ratgeber/kleinanzeigen-de-sperrt-Kunden-aus-10437073.html. Apple 5.2.2 (fremde Dienste nur mit deren Erlaubnis) aus Wissen, nicht nachgelesen.

Kurz: Voll machbar ist nur **eBay** (mit Schlüssel und Prüfungen). **Ricardo** nur mit Partnerschaft (Anfrage nötig). **Vinted** nur für Händler; für Privatkunden verboten. **Kleinanzeigen, willhaben, tutti** bleiben Übergabe von Hand. Ein ferngesteuertes Anmelden oder Einstellen im App-Fenster wäre bei Vinted sicher und bei Kleinanzeigen wahrscheinlich ein Verstoß (Kontosperre für die Nutzer, Risiko in der App-Prüfung).

## 3) Ehrliche Zustände ohne Schnittstelle

- Profil, je Börse ein Zustand mit Quelle:
  - eBay: „Verbunden“ / „Nicht verbunden“, erst wenn wirklich angemeldet.
  - Alle anderen: „Übergabe von Hand“ (kein Schalter „verbinden“). Darunter: „Wiederwert bereitet die Anzeige vor, einstellen tust du bei <Börse>.“
- Stände je Teil und Börse, immer mit Herkunft:
  - „Vorbereitet“
  - „An <Börse> übergeben“ (Börse von dir geöffnet)
  - „Online – von dir bestätigt“
  - „Verkauft – von dir eingetragen, <Erlös>“
  - Nur bei eBay: „Online laut eBay“ und „Verkauft laut eBay“.
- Übersicht oben: Zahlen nach diesen Ständen. Werte nur aus eigenen Preisen und Erlösen, gekennzeichnet („deine Preise“, „laut eBay“).
- „Aktualisieren“:
  - eBay: echter Knopf „Bei eBay aktualisieren“.
  - Andere Börsen: „Änderung übernehmen“. Die Einstell-Hilfe öffnet das Inserat bei der Börse und hält die geänderten Felder zum Einfügen bereit. Sie behauptet nicht, dass es dort schon geändert ist.
- Der Satz „Wiederwert ist unabhängig und nicht verbunden“ bleibt. Sobald eBay aktiv ist, lautet er: „… nur mit eBay verbunden, wenn du zustimmst.“

## 4) Was ohne und was mit Ja des Inhabers geht

**Ohne sein Ja** (nur Code, Entwürfe, Tests):
- WW-0193 (schon gebaut).
- Zustände mit Herkunft wie in 3.
- Feste Einstellungen je Börse (Versand, Preisart, Abholung …), aufgebaut nach den öffentlich sichtbaren Formularen.
- Übersicht mit Zahlen aus eigenen Daten.
- Einstell-Hilfe für „Änderung übernehmen“.
- Varianten-Entwürfe für Name, Start, Ablauf und Profil.
- Abgleich der Felder je Börse gegen die Formulare, soweit öffentlich einsehbar.

**Nur mit seinem Ja:**
- eBay:
  - Entwicklerkonto und Schlüssel (in seinem Namen).
  - Endpunkt für die Kontolöschungs-Benachrichtigung über den Vermittler bzw. Cloudflare in seinem Konto.
  - Veröffentlichen des eBay-Vermittlers.
  - Zusätzliche eBay-Prüfung für Erlöse.
- Ricardo: Partner-Anfrage.
- Vinted Pro: gewerblich, passt nicht zu Privatkunden, nur zur Kenntnis.
- Empfohlener Preis: Politik ändern, KI-Preis trotz Messung 6/20.
- Neuer Wortlaut für Datenschutz, Nutzungsbedingungen und Store-Text (Satz „nicht verbunden“).
- Sparziel auch aus Einnahmen und Startfrage nehmen (gehört zur neuen Einnahmen-Rechnung D).
- Entscheidung zu „Einmal fragen statt jedes Mal“ (E3).

## Für die Entwürfe: heutige Bildschirme und Look

**Reiter** (Menüleiste, Kern `TabShell`):
- „Stapel“ (Titel „Dein Stapel“, neu WW-0193: „Wiederwert“)
- „Angebot prüfen“
- Mittelknopf „Fotografieren“ (alte Oberfläche „Erfassen“)
- „Einnahmen“
- „Profil“

**Bildschirme:**
- Kamera (Kern) und Ergebnis
- „Foto zuschneiden“
- Einstell-Hilfe („Bei <Börse> einstellen“)
- Börsen-Karte „Bei den Börsen einstellen“
- „Teile wählen“ und Häkchen-Tafel „Wo einstellen?“
- „Fotos sortieren“
- „Alle prüfen“
- „Preise anpassen“
- „Verkaufs-Fahrplan“
- Börsen-Einrichtung „Wo stellst du ein?“
- Profil-Unterseiten: „Börsen und Angaben“, „Verbinden mit Börsen“, „Sicherung“
- Fragebogen, Zustimmung und Bezahlseite (Kern)

**Stapel-Filter:** Alle · Angaben prüfen · Übergeben · Online · Verkauft.

**Look** (`Sources/Design/SurfaceStyle.swift` stage1, `Recipe.swift`), Werte als hell / dunkel:

| Rolle | Hell | Dunkel |
|---|---|---|
| Akzent (Violett) | #5B3DF5 | #A898FF |
| Akzent zweitrangig | #7B63F7 | – |
| Seitengrund | #F5F4F8 | #000000 |
| Karte | #FFFFFF | #1C1C1E |
| Kartenrand | #ECEAF2 | #38383A |
| Akzent-Tönung | #EEEAFE | #2A2342 |
| Text auf Tönung | #4A2FD9 | #B9ADFF |
| Haupttext | #15131C | #FFFFFF |
| Zweittext | #6B6B70 | #A1A1A6 |
| Zweittext bei hohem Kontrast | #48484D | #D1D1D6 |
| Haupttaste (Fläche / Schrift) | #5B3DF5 / #FFFFFF | #A898FF / #14112B |
| Zweittaste (Fläche / Schrift) | #FFFFFF / #5B3DF5 | #2C2C2E / #A898FF |

- Schrift: Systemschrift SF, Überschriften fett. Rollen: Titel 34 fett, Kennzahl 32 halbfett, Text 17, betont 17 halbfett, Zusatz 13.
- Ecken 16; Abstände 4 / 8 / 16 / 24 / 32; Tasten mindestens 44 hoch.
- Nie Kleinanzeigen-Grün oder Vinted-Türkis (Leitbild).
