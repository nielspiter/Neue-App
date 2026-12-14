# Bildschirm-Katalog aus Videos: Depotlupe

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:35 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Übersicht

| Nr. | Name | Zweck in 1 Satz | Erreichbar über | Belege (Video-Nr.) |
|---|---|---|---|---|
| **B1** | Startseite / Dashboard (Gesamtübersicht) | Aggregiert das Gesamtvermögen, zeigt die tagesaktuelle Performance und die Vermögensentwicklung als zentraler Einstiegspunkt. | App-Start / Hauptreiter „Dashboard“ bzw. „Overview“ | V1, V2, V4, V6, V7, V8, V9, V10, V11, V12, V14, V15, V16, V17, V18, V19, V21, V22, V23, V25, V26, V27, V28, V29, V31, V33, V34, V35, V37, V38, V39, V41, V43, V45, V48 |
| **B2** | Portfolio- / Depot-Detailansicht | Listet alle Einzelpositionen (Holdings) eines Brokers oder Depots mit Kaufkursen, Live-Performances und Gewichtungen auf. | Klick auf ein spezifisches Depot oder Asset im Dashboard (B1) | V8, V11, V12, V14, V15, V31, V48 |
| **B3** | Onboarding & Registrierung / Fragebogen | Führt Neunutzer durch die Erstellung eines Kontos und sammelt optionale Sparziele, Alter oder Interessen zur Personalisierung. | Klick auf „Registrieren“ / „Jetzt loslegen“ auf der Landingpage | V2, V3, V10, V11, V12, V14, V27 |
| **B4** | Transaktionserfassung / Buchungsmaske | Ermöglicht die manuelle Erfassung von Transaktionen wie Käufen, Verkäufen oder Dividenden für verschiedene Anlageklassen. | Klick auf „+ Transaktion hinzufügen“ (bzw. „+ Add transaction“ / „Neue Aktivität“) | V1, V3, V8, V10, V11, V14, V19, V26, V28, V29, V31, V42, V48 |
| **B5** | Datenimport-Auswahl & Import-Schnittstelle | Reguliert die automatische Synchronisation über PSD2/API-Schnittstellen oder den belegbasierten Drag-and-Drop-Import von Broker-PDFs. | Klick auf „Konto hinzufügen“ / „Vermögen hinzufügen“ / „+ Import“ | V2, V3, V8, V11, V12, V14, V15, V33, V34, V35, V48 |
| **B6** | Dividenden-Dashboard / Kalender | Visualisiert historische und prognostizierte Ausschüttungen über monatliche Balken-Charts, Tabellen und Kalender-Kacheln. | Klick auf den Menüpunkt „Dividenden“ (bzw. „Dividends“) | V2, V9, V10, V11, V14, V15, V16, V41, V43, V45, V48 |
| **B7** | Portfolio-Analyse / Allokation | Analysiert Klumpenrisiken durch die Aufteilung des Vermögens nach Branchen, Ländern, Regionen und realen ETF-Einzelwerten. | Klick auf „Analyse“ oder „Show more“ im Allokations-Widget | V2, V9, V10, V11, V12, V31, V39, V45, V48 |
| **B8** | Watchlist-Verwaltung | Überwacht potenzielle Investitionen in flexibel sortierbaren Listen mit farbcodierten Tagesveränderungen und Watchlist-News. | Klick auf den Reiter „Watchlist“ (bzw. „Watchlists“) | V4, V6, V11, V15, V17, V21, V22, V31, V48 |
| **B9** | Profil & Einstellungen | Verwaltet das Nutzerkonto, Sicherheitsstufen (Face ID, Passkeys), Design-Modi (Dark/Light) und Schnittstellen-Kopplungen. | Klick auf den Reiter „Menu“ / „Account“ / Profil-Icon | V4, V6, V12, V15, V17, V33, V48 |
| **B10** | Bezahlseite / Paywall | Präsentiert die kostenpflichtigen Abonnements (Premium, Plus, Investor), Testzeiträume und Bezahlschranken. | Klick auf „Upgrade“ / „Get Pro“ / blockierte Premium-Funktionen | V3, V7, V10, V11, V14, V15, V16, V25, V33, V48 |
| **B11** | Research-Ansicht / Screener | Bietet Werkzeuge zur Aktienrecherche über KI-gestützte Filter, interaktive Super-Charts, Indikatoren und G&V-Sankey-Diagramme. | Klick auf „Märkte“ / „Explore“ / „Screener“ / „Chart“ | V4, V6, V17, V18, V23, V25, V46, V47 |

---

## Bildschirme

### B1: Startseite / Dashboard (Gesamtübersicht)
* **Zweck:** Zentrale Anlaufstelle für den Nutzer zur Überwachung des Gesamtvermögens, des Netto-Worths und der täglichen Wertentwicklung.
* **Inhalt von oben nach unten:**
  * **getquin-Variante (Web/Desktop, V26/V38):**
    1. Kopfzeile mit Suchleiste *„Search for stocks, etfs or profiles“* („Suche nach Aktien, ETFs oder Profilen“) und Button *„+ Import“* / *„+ Add account“* („Konto hinzufügen“).
    2. Kachel *„Overview“* („Übersicht“) mit dem Gesamtwert *„Net worth“* (z. B. *„€ 8,865.19“*).
    3. Live-aktualisierende Performance-Zeile in grüner/roter Schrift (z. B. *„+€204.07 (+2.36%)“*).
    4. Sektion *„Investments“* („Investitionen“) mit verknüpften Konten (z. B. *„Degiro“*, *„OKX“*).
    5. Rechte Widgets: *„Goals“* („Ziele“), *„Financial plan“* („Finanzplan“) mit Liniendiagramm, und *„Allocation PREMIUM“* (Donut-Diagramm).
  * **Parqet-Variante (Web/Desktop, V11/V15/V45):**
    1. Suchzeile *„Name, WKN, ISIN...“*, Portfolio-Auswahl-Dropdown und Profil-Badge (z. B. *„Der Sparplaner“*).
    2. Kreisdiagramm (Donut) zur Allokationsverteilung links; rechts daneben Portfolioname, Anzahl der Holdings (z. B. *„4 Assetklassen · 41 Holdings“*) und Live-Gesamtwert (z. B. *„149.406,99 €“*).
    3. Zeitraumschalter (*„Heute“*, *„7T“*, *„30T“*, *„1J“*, *„YTD“*, *„Max“*).
    4. Drei-Spalten-Layout unten: *„Rendite“* (Wert, Investiert, Cashflow, IZF), *„Letzte Aktivitäten“*, *„Top Mover“* (Tagesgewinner/Verlierer).
  * **Finanzfluss Copilot-Variante (Mobil-App, V12):**
    1. Kopfbereich mit Text *„Dein Vermögen“* (z. B. *„208.223 €“*) und Performance-Badge (*„+10,38%“*).
    2. Interaktiver Linien-Chart mit Zeitbereichs-Schaltflächen (*„1W“*, *„1M“*, *„YTD“*, *„1Y“*, *„Max“*).
    3. Ausklappbare Kategorien-Liste: *„Depots“*, *„Konten“*, *„Kreditkarte“*.
    4. Buttons: *„Vermögen hinzufügen“*, *„Dashboard anpassen“*.
* **Knöpfe und Gesten:**
  * Tipp auf *„+ Import“* / *„+ Add account“* / *„Vermögen hinzufügen“* -> Öffnet Datenimport-Auswahl (B5).
  * Tipp auf Zeitbereichs-Schalter -> Aktualisiert den Linien-Chart im Hintergrund live.
  * Tipp auf Auge-Icon (*„Hide“*) -> Verbirgt/verschleiert alle absoluten Geldbeträge auf dem gesamten Dashboard (getquin, Parqet, Finanzfluss).
  * Tipp auf ein spezifisches Depot -> Wechselt zur Depot-Detailansicht (B2).
* **Weg dorthin:** 0 Tipps (Startseite beim Öffnen der App).
* **Unterschiede:**
  * **TradingView (Nr. 1):** Besitzt kein klassisches Gesamtvermögens-Dashboard; die Startseite ist standardmäßig die aktive Beobachtungsliste (B8) (V1, V4, V6).
  * **getquin (Nr. 2):** Integriert stark Gamification-Widgets direkt im Dashboard (*„You've been active for 2 days. Be active on 5 different days to claim your gift.“*, V38) und verknüpft die Startseite eng mit dem Community-Social-Feed (V16, V26).
  * **Parqet (Nr. 3):** Fokussiert sich im Dashboard rein auf die finanzielle Visualisierung (Donut-Diagramm, IZF-Kennzahlen und Rendite-Widget liegen „above the fold“, V11, V15).
* **Belege:** Video 1 (00:00), Video 2 (05:24), Video 4 (00:49), Video 6 (00:37), Video 8 (04:05), Video 10 (02:37), Video 11 (12:37), Video 12 (05:36), Video 14 (06:21), Video 15 (01:42), Video 26 (05:01), Video 31 (01:56), Video 33 (00:50), Video 38 (00:00), Video 45 (01:10), Video 48 (03:51).

### B2: Portfolio- / Depot-Detailansicht
* **Zweck:** Listet detailliert alle gehaltenen Vermögenswerte eines einzelnen, verknüpften Depots oder Brokers auf.
* **Inhalt von oben nach unten:**
  * **getquin (V31/V33):**
    1. Kachel *„Positions“* („Positionen“) mit Tabelle: Spalten *„Title“* (Wertpapiername/Logo), *„Buy in / Current“* (Kaufpreis / Aktueller Preis), *„Position / Performance“* (Gesamtwert der Position und G&V in Euro und %), *„Allocation“* (Aufteilung/Gewichtung).
    2. Sektion *„Sold“* („Verkauft“) zur Ansicht geschlossener Werte.
    3. Sektion *„Transactions“* („Transaktionen“) – chronologische Liste aller Käufe, Verkäufe und Dividenden, sortiert nach Monaten (z. B. *„March 2024“*).
  * **Parqet (V11/V15/V48):**
    1. Tabelle *„Wertpapiere“* mit Spalten: Name des Wertpapiers, Einstiegspreis, aktuelle Position, Kursgewinn, Dividenden, IZF, TTWROR und Allokation.
    2. Zahnrad-Icon oben rechts an der Spaltenüberschrift zum Ausblenden/Einblenden von Metriken.
    3. Tabelle *„Cash“* für Verrechnungs- und Tagesgeldkonten.
* **Knöpfe und Gesten:**
  * Tipp auf Spaltenkopf -> Sortiert die Wertpapier-Tabelle nach der ausgewählten Metrik.
  * Tipp auf *„+ Add transaction“* / *„+ Transaktion hinzufügen“* -> Öffnet die Buchungsmaske (B4) mit automatischer Vorauswahl dieses Depots.
  * Wischen nach links auf einem Eintrag -> Ermöglicht das schnelle Löschen oder Editieren der Position.
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf spezifischen Depot-Eintrag in der Liste „Investments“ / „Depots“).
* **Unterschiede:**
  * **getquin (Nr. 2):** Bietet direkt im Desktop-Depot-Schnittstellen-Widget eine umschaltbare Ansicht für *„Value“* (Absolutwert) und *„Performance“* (V27).
  * **Parqet (Nr. 3):** Ermöglicht das detaillierte Einblenden von zeitgewichteten (TTWROR) und geldgewichteten Renditen (IZF) direkt in einer Spalte der Holdings-Tabelle (V15, V48).
* **Belege:** Video 8 (03:25 / 05:32), Video 11 (14:15), Video 12 (06:16), Video 14 (06:38), Video 15 (05:57), Video 27 (00:00), Video 31 (02:00), Video 48 (18:37).

### B3: Onboarding & Registrierung / Fragebogen
* **Zweck:** Führt Neunutzer durch die Accounterstellung und erfasst grundlegende Anlagepräferenzen, Sparziele oder Stammdaten.
* **Inhalt von oben nach unten:**
  * **getquin (V2/V10/V27):**
    1. Registrierungsmaske *„Jetzt Registrieren“* / *„Start now“* mit Feldern für E-Mail und Passwort oder Social-Logins (*„Continue with Google“*, *„Continue with Apple“*, *„Continue with Facebook“*).
    2. Seite *„Profile“* (Fortschrittsanzeige „1 out of 1“): Frage *„How should we call you?“* („Wie sollen wir Sie nennen?“) mit Eingabefeldern für Name und Username.
    3. Seite *„Goals“* („Ihre Ziele“): Frage *„Mark, what would you like to use getquin for?“* mit Mehrfachauswahl-Kacheln.
    4. Seite *„What are you interested in?“* mit personalisierbaren Interessen-Tags (z. B. *„Risk Management“*, *„Dividends“*, *„Crypto“*).
    5. Seite *„What's your date of birth?“* (unter Wealth, Fortschrittsanzeige „2 out of 8“) zur Altersabfrage.
  * **Parqet (V3/V11):**
    1. Schritt *„Dein Profil“*: Frage *„Wie dürfen wir dich nennen?“* mit Namens-Textfeld und Button *„Speichern“*.
    2. Schritt *„Portfolio-Name“*: Textfeld *„Gib deinem Portfolio einen Namen“* und Button *„Speichern“*.
    3. Schritt *„Portfolio-Währung“*: Dropdown-Menü zur Währungsauswahl (z. B. *„EUR - Euro“*).
    4. Schritt *„Erste Aktivität“*: Abfrage zur Importmethode (Kacheln *„Importieren“* oder *„Manuell“*).
  * **Finanzfluss Copilot (V12):**
    1. Registrierungs-Formular mit Feldern für Nutzername, Email, Passwort und Passwort-Wiederholung.
    2. Seite *„Wie nennst du dich?“* -> Seite *„Wie lautet deine E-Mail?“* -> Seite *„Erstelle ein Passwort“* mit Passwort-Kriterien-Häkchen.
    3. Seite *„Wähle deinen Modus“* mit den Design-Optionen *„System Modus“*, *„Light Modus“*, *„Dark Modus“*.
* **Knöpfe und Gesten:**
  * Tipp auf *„Next“* / *„Weiter“* / *„Speichern“* -> Validiert die Eingabe und wechselt zur nächsten Onboarding-Seite.
  * Tipp auf *„Continue without“* -> Überspringt das kostenpflichtige Premium-Upgrade-Angebot (B10) während des Onboarding-Flows (getquin, V10).
* **Weg dorthin:** 1 Tipp ab Start (Klick auf *„Portfolio anlegen“* / *„Account erstellen“* / *„Jetzt loslegen“*).
* **Unterschiede:**
  * **getquin (Nr. 2):** Erfasst sehr detailliert persönliche Interessen-Tags und Ziele, um den integrierten Community-Feed und das Forum personalisiert vorzufiltern (V10, V27).
  * **Parqet (Nr. 3):** Das Onboarding findet direkt auf der Haupt-Dashboard-Fläche statt und erfragt ausschließlich technische Parameter zur Portfolio-Konfiguration (V3, V11).
* **Belege:** Video 2 (01:59 / 02:54), Video 3 (04:11), Video 10 (01:28), Video 11 (10:21), Video 12 (02:02), Video 14 (02:10), Video 27 (01:21).

### B4: Transaktionserfassung / Buchungsmaske (Manuell)
* **Zweck:** Ermöglicht die manuelle Erfassung einer Transaktion (Kauf, Verkauf, Dividende) für Wertpapiere, Kryptowährungen oder physische Vermögenswerte.
* **Inhalt von oben nach unten:**
  * **getquin-Variante (V31/V42):**
    1. Obere horizontale Tableiste zur Auswahl der Anlageklasse: *„Security“* (Aktien/ETFs), *„Crypto“*, *„Bond“*, *„Cash“*, *„Real Estate“*, *„NFT“*, *„Commodities“*, *„P2P/Loans“*.
    2. Transaktionstyp-Segmente: *„Buy“* (Kauf) und *„Sell“* (Verkauf).
    3. Suchzeile *„Search by name, ISIN, ticker...“* („Add Security“).
    4. Eingabefeld *„Quantity“* (Stückzahl / Einheiten).
    5. Kalenderfeld *„Transaction date“* (Transaktionsdatum) und Feld *„Price per unit“* (Einzelpreis).
    6. Ausklappbares Akkordeon *„Advanced transaction input (optional)“* für *„Time“*, *„Trading costs/fee“* (Gebühren) und *„Taxes“* (Steuern).
    7. Schwarzer Button *„Add transaction“* (Transaktion hinzufügen) oder *„Save and Add Another“*.
  * **Parqet-Variante (V3/V11/V48):**
    1. Modal-Fenster *„Neue Aktivität hinzufügen“*.
    2. Textfeld *„Holding“* (*„Asset Suche“*).
    3. Dropdown *„Typ“* (*„Kauf“*, *„Verkauf“*, *„Dividende“*, *„Einbuchung“*, *„Ausbuchung“*, *„Zinsen“*).
    4. Kalenderauswahl für Datum und Uhrzeit.
    5. Eingabefelder für Preis, Anzahl (inklusive Bruchstücke) und automatische Summenberechnung.
    6. Grüne Buttons *„Speichern“* oder *„Abbrechen“*.
* **Knöpfe und Gesten:**
  * Tipp auf Anlageklassen-Reiter -> Wechselt die Eingabefelder dynamisch (z. B. zeigt *„Real Estate“* Felder für Kaufpreis und aktuellen Wert statt Stückzahl/Kurs, getquin V9).
  * Tipp auf Kalenderfeld -> Öffnet den Datums-Picker.
  * Tipp auf *„Add transaction“* / *„Speichern“* -> Verbucht die Transaktion, schließt das Overlay und zeigt ein grünes Erfolgs-Toast-Banner (z. B. *„Transaction was successfully added!“*, getquin).
* **Weg dorthin:** ca. 5–7 Tipps ab Start (Dashboard -> Klick auf *„+ Transaktion hinzufügen“* / *„+ Add transaction“* / *„Aktivität hinzufügen“* -> Manuellen Pfad wählen).
* **Unterschiede:**
  * **TradingView (Nr. 1):** Besitzt keine private Depotpflege; die Buchungsmaske ist ein reines Paper-Trading-Order-Ticket mit Parametern wie Limit/Market-Order und direkten „Take Profit“- und „Stop Loss“-Schwellenwerten (V1, V19).
  * **getquin (Nr. 2):** Zieht sich bei Auswahl eines historischen Kaufdatums im Kalender automatisch den tagesgenauen historischen Schlusskurs des ausgewählten Wertpapiers und befüllt das Feld *„Price per unit“* selbstständig (V26, V28).
  * **Parqet (Nr. 3):** Bietet eine optimierte Maske zur Anlage physischer Edelmetalle (z. B. Goldbarren), bei der das Gewicht in Gramm oder Unzen eingetragen wird und der Wert live anhand von Spot-Kursen umgerechnet wird (V45).
* **Belege:** Video 1 (02:56 / 04:19), Video 3 (04:54), Video 8 (03:57), Video 9 (05:57), Video 10 (03:56), Video 11 (11:16), Video 14 (10:06), Video 19 (26:52 / 28:05), Video 26 (04:12), Video 28 (00:38), Video 29 (00:41), Video 31 (01:41), Video 42 (01:36), Video 48 (08:15).

### B5: Datenimport-Auswahl & Import-Schnittstelle
* **Zweck:** Steuert die Synchronisation von Portfolios über regulierte Open-Banking-Schnittstellen ( wealthAPI, finAPI, Flanks) oder den manuellen PDF-Abrechnungsimport.
* **Inhalt von oben nach unten:**
  * **getquin-Variante (V2/V8/V33/V35):**
    1. Seite *„Depotbank Auswählen“* (*„Add new account“*) mit Logos von Banken und Brokern (Trade Republic, comdirect, Scalable Capital, Consorsbank, flatex, ING).
    2. Suchfeld *„Oder andere Bank suchen“*.
    3. Bei Wahl von API: Schnittstellen-Maske (finAPI/Flanks) mit Feldern für *„Zugangsnummer“*, *„PIN“* und Button *„Bankdaten abrufen“*.
    4. Bei Wahl von PDF: Import-Maske *„Importiere Dein Portfolio Mit PDFs“* mit lila gestrichelter Drag-and-Drop-Fläche *„Drop it like its hot“* und Button *„Dateien hochladen“*.
  * **Parqet-Variante (V3/V11/V15/V48):**
    1. Übersicht beliebter Importquellen und Broker (z. B. Trade Republic, Scalable Capital, ING, comdirect, Coinbase).
    2. Option *„AutoSync über Smartphone App“* zur direkten Verknüpfung.
    3. Option *„Datei-Import (PDF, CSV)“* mit Drag-and-Drop-Feld zum gleichzeitigen Hochladen mehrerer PDF-Belege (Batch-Upload, V11).
  * **Finanzfluss Copilot-Variante (V12/V14):**
    1. Kachel-Auswahl: *„Automatisierter Import“* oder *„Manueller Import“*.
    2. Banking-Login-Formular mit Feldern für *„E-Mail-Adresse“*, *„Passwort“* und Checkbox *„Zugangsdaten speichern“*.
    3. Statusanzeige *„Synchronisierung läuft...“*.
* **Knöpfe und Gesten:**
  * Drag & Drop einer PDF-Datei auf das Browserfenster -> Löst das automatische, clientseitige Parsing des Belegs im Hintergrund aus.
  * Tipp auf *„Jetzt importieren“* / *„Dateien auswählen“* -> Öffnet das lokale Dateisystem zur Auswahl von Broker-PDFs.
  * Tipp auf *„Überspringen“* -> Umgeht die automatische API-Verbindung für den manuellen Import.
* **Weg dorthin:** 2 Tipps ab Start (Dashboard -> Klick auf *„Konto hinzufügen“* / *„+ Import“* -> Auswahl der gewünschten Import-Methode).
* **Unterschiede:**
  * **getquin (Nr. 2):** Erlaubt den direkten Import einer aus dem Desktop-Tool *Portfolio Performance* exportierten CSV-Datei per Drag-and-Drop (*„Sven.csv“*, V34).
  * **Parqet (Nr. 3):** Bietet einen „Zero-Click“ PDF-Import. Der Beleg kann direkt in den Browser gezogen werden, ohne dass der Nutzer vorab manuell den ausstellenden Broker aus einer Liste heraussuchen muss (V11, V15).
  * **Finanzfluss Copilot:** In der mobilen App-Version 1.0 ist **kein** PDF- oder CSV-Import integriert. Belege können ausschließlich über die Desktop-Webseite eingelesen werden (V12).
* **Belege:** Video 2 (03:39), Video 3 (05:34), Video 8 (01:29 / 02:24), Video 11 (11:43), Video 12 (02:47), Video 14 (05:34 / 08:30), Video 15 (01:21 / 17:15), Video 33 (01:07), Video 34 (01:57), Video 35 (02:49 / 03:45), Video 48 (07:33 / 08:52).

### B6: Dividenden-Dashboard / Kalender
* **Zweck:** Detaillierte Analyse aller Dividendenzuflüsse, visualisiert über monatliche Ertrags-Charts, künftige Cashflow-Prognosen und Terminkalender.
* **Inhalt von oben nach unten:**
  * **getquin (V9/V10/V41/V43):**
    1. Kennzahlen in Kacheln: *„Total received“* („Gesamterhalt“), *„Dividend Yield (TTM)“*, *„YoC (TTM)“* (Yield on Cost), *„CAGR (Payouts)“*.
    2. Gestapeltes Balkendiagramm (Stacked Bar Chart) der monatlichen Ausschüttungen. Jede Farbe innerhalb eines Balkens steht für ein anderes Wertpapier.
    3. Interaktives Pop-up bei Mouseover (Desktop): Zeigt die genauen Zahler des ausgewählten Monats an (z. B. *„Realty Income £1.58“*).
    4. Gestreifte/schraffierte Monatsbalken (*„Forecasted“*) zur Visualisierung künftiger, prognostizierter Dividenden im direkten Vergleich zu voll ausgefüllten Balken (*„Paid“*) für bereits erhaltene Zahlungen.
    5. Dividendentransaktionen-Tabelle mit Status-Labels (*„Paid“* [grün], *„Forecasted“* [blau], *„Announced“* [lila]).
  * **Parqet (V11/V15/V45/V48):**
    1. Top-Daten: *„Erhaltene Dividenden“* (z. B. *„6.081,25 €“*), *„Pers. Div.-Rendite“*, *„Jahresinkommen (letzte 12 Monate)“*, *„Ø mtl. Einkommen“*.
    2. Diagramm-Tabs: *„Monatlich (fortl.)“*, *„Monatlich (Vergl.)“* (Jahresvergleich), *„Akkumuliert“*, *„Akkumuliert (pro Jahr)“*, *„Breakdown“*.
    3. Sektion *„Angekündigte Dividenden“* (Vorschau kommender Zahlungen mit Ex- und Zahltagen).
    4. Tabelle *„Dividenden-Aktien und -Fonds“* mit Metriken wie Dividendenwachstum (3 und 5 Jahre) und *„Yield on Cash“* (Rendite auf das eingesetzte Anschaffungskapital).
    5. Sektion *„Dividendenkalender“*: Jahresübersicht (Januar bis Dezember) in Kachelform, die für jeden Monat die ausschüttenden Unternehmen mit Logo und dem jeweiligen Einzelbetrag anzeigt.
  * **Finanzfluss Copilot (V14):**
    1. KPI-Karten: *„Div. Rendite (netto)“*, *„Dividenden 2024“*, *„Div. Rendite 2025“*, *„CAGR“*.
    2. Balkendiagramm der 12 Monate zur Unterscheidung von erhaltenen (dunkelblau) und noch erwarteten Dividenden (hellblau).
    3. Unter-Reiter *„Dividendenkalender“*: Detaillierte Liste nach Monaten mit Unternehmen, Ex-Datum, Zahltag, Dividende pro Aktie, Positionsgröße und erwartetem Gesamtbetrag.
* **Knöpfe und Gesten:**
  * Tipp/Hover auf einen Monatsbalken -> Öffnet das Detail-Popup mit den Einzelzahlern des Monats.
  * Schalter „Prognostizierte Dividenden inkludieren“ -> Schaltet die Zukunfts-Balken im Diagramm an/aus.
  * Klick auf „Calendar“ / „Dividendenkalender“ -> Wechselt zwischen der tabellarischen Jahresliste und einer interaktiven Kachel-Kalender-Übersicht.
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf den Reiter „Dividenden“ bzw. „Dividends“ in der Navigation).
* **Unterschiede:**
  * **getquin (Nr. 2):** Dividenden sind im Basis-Tarif vollständig kostenlos trackbar, erweiterte Kennzahlen (IRR, CAGR) erfordern das Premium-Abo (V10, V16, V33). Besitzt keine klassische Kachel-Kalenderansicht für exakte Zahltage (V33).
  * **Parqet (Nr. 3):** Integriert den sehr beliebten, interaktiven Kachel-Dividendenkalender (V48) und bietet die Metrik *„Yield on Cash“* (Rendite auf das historische Anschaffungskapital, V45, V48).
  * **Finanzfluss Copilot:** In Version 1.0 der Mobile-App noch nicht aktiv; wird lediglich als Vorschau mit dem Schriftzug *„Coming soon...“* dargestellt (V12). Das Dividenden-Dashboard ist an das kostenpflichtige PLUS-Abonnement im Web gebunden (V14).
* **Belege:** Video 2 (04:55), Video 9 (11:48), Video 10 (02:57), Video 11 (18:43), Video 14 (17:45), Video 15 (06:10), Video 16 (02:03), Video 41 (02:58), Video 43 (10:33), Video 45 (18:35), Video 48 (13:38 / 14:53).

### B7: Portfolio-Analyse / Allokation
* **Zweck:** Visualisiert die Diversifikation des Portfolios und legt Klumpenrisiken durch automatische Aufteilung der Bestände offen.
* **Inhalt von oben nach unten:**
  * **getquin (V2/V9/V31/V39):**
    1. Kreisdiagramm (Donut) mit dem Gesamtwert *„Total Net Worth“* im Zentrum.
    2. Reiter-Auswahl: *„Type“* (Anlageklassen), *„Positions“* (Einzelwerte), *„Regions“* (Länder), *„Sectors“* (Branchen), *„Industries“* (Wirtschaftszweige), *„Assets“*, *„Currencies“*.
  * **Parqet-Variante (V45/V48):**
    1. Analyse-Kategorie mit Sektor- und Länderverteilung.
    2. Karte *„Parqet X-Ray“*: Durchleuchtet ETFs vollautomatisch und bricht sie in ihre realen Einzelaktien-Gewichtungen herunter (zeigt z. B. an, wie viel Prozent man tatsächlich an Nvidia über alle ETFs und Einzelaktien hinweg besitzt).
  * **Finanzfluss Copilot-Variante (V12):**
    1. Analysebereich mit Donut-Diagramm und den Filter-Optionen: *„Assetklassen“*, *„Regionen“*, *„Branchen“*, *„Volatilität“* (Risikoklassen), *„Währungen“*.
* **Knöpfe und Gesten:**
  * Hover / Tippen auf ein Kreisdiagramm-Segment -> Blendet den prozentualen Anteil und den absoluten Geldbetrag dieser spezifischen Gewichtung dynamisch ein.
  * Tippen auf einen Allokations-Reiter -> Berechnet das Diagramm im Hintergrund live neu.
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf das Allokations-Widget oder den Reiter „Analyse“).
* **Unterschiede:**
  * **getquin (Nr. 2):** Erlaubt die Integration alternativer Vermögenswerte im Kreisdiagramm (V9, V31), leidet jedoch unter gelegentlichen Sektoren-Fehlklassifizierungen (z. B. JinkoSolar als IT-Unternehmen zugeordnet, V37). Die detaillierte Allokation ist an das Premium-Abo gebunden (V16, V31).
  * **Parqet (Nr. 3):** Setzt sich durch das exklusive *„X-Ray“*-Feature (ETF-Durchleuchtung) ab (V45, V48). Allokation ist nur im Plus-Abo für 9,99 €/Monat freigeschaltet (V11, V15).
  * **Finanzfluss Copilot:** Bietet eine detaillierte Aufteilung nach Risikoklassen über das Filter-Segment *„Volatilität“* (V12).
* **Belege:** Video 2 (04:51), Video 9 (02:43), Video 10 (02:37), Video 11 (15:02), Video 12 (06:49), Video 31 (02:38), Video 39 (01:35), Video 45 (11:02), Video 48 (10:24).

### B8: Watchlist-Verwaltung
* **Zweck:** Erleichtert die Überwachung potenzieller Investments in flexibel sortierbaren Beobachtungslisten mit tagesaktuellen Kursen und relevanten Nachrichten.
* **Inhalt von oben nach unten:**
  * **TradingView No. 1 (V4/V21/V22):**
    1. Kopfzeile mit Listen-Symbol oben links (Umschalter der Listen), Watchlist-Name in der Mitte, Plus-Symbol `"+"`, Suchlupe und Drei-Punkte-Menü oben rechts.
    2. Kleines Zeitungs-Icon (blinkend bei neuen relevanten Nachrichten).
    3. Sektionen-Einteilung mit grauen Überschriften (z. B. *„US EQUITIES“*, *„COMMODITIES“*, *„CRYPTO“*).
    4. Listen-Einträge: Logo, Ticker-Kürzel (z. B. *„AAPL“*), vollständiger Name, aktueller Kurs in einer farbigen Performance-Box (grün bei Kursgewinnen, rot bei Kursverlusten), prozentuale/absolute Tagesänderung.
    5. Blauer Button *„+ Add symbol“* am Ende der Liste.
  * **Parqet-Variante (V11/V15):**
    1. Liste aller angelegten Watchlists.
    2. Liniendiagramm zum direkten, prozentualen Performancevergleich aller Watchlist-Werte über Zeiträume (1T bis Max).
* **Knöpfe und Gesten:**
  * Wischen nach links auf einem Eintrag (TradingView) -> Blendet Optionen zum Löschen (roter Mülleimer), Umbenennen (Stift) oder Kopieren ein (V21).
  * Wischen nach links und Klick auf blaues Chart-Icon -> Wechselt sofort in die interaktive Chartanalyse dieses Assets (V6).
  * Drücken und Halten (Gedrückthalten, Geste, V21) -> Ermöglicht das Verschieben der Positionen in der Liste per Drag-and-Drop oder das Öffnen des Kontextmenüs (*„Add section above“*, *„Add alert“*).
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf den Reiter „Watchlist“ bzw. „Watchlists“).
* **Unterschiede:**
  * **TradingView (Nr. 1):** Bietet das ausgereifteste Watchlist-System mit manueller Sektionstrennung, Drag-and-Drop-Sortierung und Watchlist-spezifischen gefilterten News-Feeds (V21, V22). Die Erstellung eigener Listen erfordert zwingend einen Login; anonyme Nutzer sehen nur Standard-Indizes (V22).
  * **getquin (Nr. 2):** Beschränkt die Nutzung mehrerer Watchlists auf die Premium-Stufe (V16, V31).
  * **Parqet (Nr. 3):** Ermöglicht einen direkten, prozentualen Performance-Gegenüberstellungs-Chart für alle Werte einer Watchlist (V15).
* **Belege:** Video 4 (00:49), Video 6 (02:23), Video 11 (20:41), Video 15 (07:29), Video 17 (00:16), Video 21 (00:08), Video 22 (00:11), Video 31 (04:20).

### B9: Profil & Einstellungen
* **Zweck:** Steuert die Accounteinstellungen, biometrische Barrieren (Face ID) und die Sichtbarkeit des Portfolios.
* **Inhalt von oben nach unten:**
  * **getquin (V33):**
    1. Sektion *„App-Einstellungen“* (Sprachwahl, Content-Filterung, Dunkelmodus Toggle).
    2. Sektion *„Kontodatenschutz“* (Sichtbarkeit des eigenen Profils: *„Für jeden sichtbar“*, *„Privat“*, *„Blockierte Nutzer“*).
    3. Untermenüs für persönliche Daten, Dokumenten-Archiv, Risikoprofil und Benutzerlöschung.
  * **Parqet (V15/V48):**
    1. Sektion *„Dein Parqet Abo“* (Abo-Verwaltung).
    2. Sektion *„Erscheinungsbild“* (Geräteeinstellung, Hell, Dunkel).
    3. Sektion *„Sicherheit“* (Schieberegler für PIN-Schutz und Face ID).
    4. Sektion *„Multi-Faktor-Authentifizierung“* (Passkeys / Apple Schlüsselbund).
  * **Finanzfluss Copilot (V12):**
    1. Sektion *„Persönliche Daten“*: Name ändern, E-Mail-Adresse ändern, Discord-ID verknüpfen (für Community-Vorteile), Schnittstellen-Verbindung verwalten (mit Button *„Löschen“* für einzelne Banken).
    2. Sektion *„Sicherheit“* (Passwort ändern, FaceID-Toggle).
    3. Sektion *„Darstellung“* (Light & Dark Modus, Textgröße).
* **Knöpfe und Gesten:**
  * Tipp auf Schieberegler „Darktheme“ / „Dunkles Thema“ -> Wechselt das App-Erscheinungsbild sofort systemweit von hell auf dunkel.
  * Tipp auf *„Löschen“* (Finanzfluss) -> Trennt die PSD2-Bank-Schnittstelle und entfernt alle automatischen Daten.
* **Weg dorthin:** 1 Tipp ab Start (Klick auf den Navigationsreiter „Menu“ / „Account“ / Profil-Icon).
* **Unterschiede:**
  * **getquin (Nr. 2):** Bietet in der Web-Version **keine** Zwei-Faktor-Authentifizierung (2FA) oder die Option zur Passwortänderung im App-Menü an (V33).
  * **Parqet (Nr. 3):** Unterstützt modernste Sicherheitsstandards wie Passkeys und biometrische Face-ID-Sperren direkt im Einstellungsmenü (V15, V48).
* **Belege:** Video 4 (34:50), Video 6 (15:15), Video 12 (08:02), Video 15 (16:22), Video 17 (20:20), Video 33 (12:21), Video 48 (20:46).

### B10: Bezahlseite / Paywall
* **Zweck:** Gegenüberstellung der Abonnements (Freemium-Modell), Preisstufen und Premium-Vorteile zur Gewinnung zahlender Kunden.
* **Inhalt von oben nach unten:**
  * **getquin (V10/V16/V33) – Widerspruch bei den Preisen:**
    * *Contradiction:* In Video 16 (Juni 2024) kostet Premium bei jährlicher Zahlung 5,83 € / Monat (69,90 € Jahressumme). In Video 10 (Jahr 2025) und Video 33 (August 2024) wird der Preis für Premium mit 89,99 € / Jahr (ca. 7,50 € / Monat) und der Wealth-Tarif mit 149,99 € / Jahr angegeben. *Neuere Fassung gilt:* Der Preis beträgt 89,99 €/Jahr (Premium) bzw. 149,99 €/Jahr (Wealth) (V10, V33).
    1. Überschrift: *„getquin premium“*.
    2. Testzeitraum-Hinweis: *„7 days free trial“* (7 Tage kostenlose Testphase).
    3. Toggle-Schalter für Zahlweise: *„Monthly“* (Monatlich) und *„Yearly“* (Jährlich).
    4. Vergleichstabelle der Vorteile (Basic vs. Premium, z. B. Dividend forecast, AI portfolio analysis, Multiple watchlists).
    5. Knöpfe *„Continue“* und *„Continue without“*.
  * **Parqet-Variante (V3/V11/V15/V48) – Widerspruch bei den Preisen:**
    * *Contradiction:* In Video 11 (2023) kostet der Plus-Tarif 7,99 € / Monat. In Video 15 (2024) und Video 48 (2026) kostet der Plus-Tarif 11,99 € bei monatlicher Abrechnung bzw. 99,99 € pro Jahr bei jährlicher Abrechnung. *Neuere Fassung gilt:* Der Plus-Tarif kostet 11,99 €/Monat (bzw. 99,99 €/Jahr) (V15, V48).
    1. Slogan: *„Simpler Preis. Keine Tricks. 14 Tage kostenlos testen.“*
    2. Drei-Spalten-Layout der Tarife:
       * *„Basis“* (0 €/Monat): 1 Portfolio, 1 Watchlist, 5 zusätzliche Assets (Krypto/Cash), Basis-Analyse.
       * *„Plus“* (11,99 €/Monat bzw. 99,99 €/Jahr): 5 Portfolios, 5 Watchlists, 25 zusätzliche Assets, Volle Analyse (Sektoren, X-Ray), Steuer-Dashboard, CSV-Export.
       * *„Investor“* (29,99 €/Monat): 15 Portfolios, 15 Watchlists, 50 zusätzliche Assets.
  * **Finanzfluss Copilot-Variante (V14):**
    1. Tarife:
       * *„Free“* (0 €): Unbegrenzt viele Portfolios & Bankkonten, unbegrenzte Auto-Imports, Haushaltsbuch, 1 Watchlist.
       * *„PLUS“* (8,99 € / Monat bei monatlicher Abrechnung bzw. 69,99 € / Jahr bei jährlicher Abrechnung): Unbegrenzte Watchlists, Benchmarking gegen Indizes (MSCI World), erweiterte Dividenden-Kennzahlen.
* **Knöpfe und Gesten:**
  * Tipp auf *„Continue without“* -> Schließt die Paywall-Maske im Onboarding und führt direkt zur kostenfreien Dashboard-Nutzung (getquin, V10).
  * Schalter für jährliche Zahlung umlegen -> Rabattiert den Preis und rechnet die Ersparnis live vor.
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf „Upgrade“ / „Get Pro“ / Klick auf ein gesperrtes Premium-Feature, z. B. X-Ray).
* **Unterschiede:**
  * **getquin (Nr. 2):** Die kostenfreie Version limitiert nicht die Anzahl der verknüpfbaren Depots oder Krypto-Wallets (V16).
  * **Parqet (Nr. 3):** Die kostenfreie Version limitiert strikt die Anzahl der Portfolios (maximal 1 erlaubt, V48) sowie die Nutzung alternativer Assets (maximal 5, V11).
  * **Finanzfluss Copilot:** Ist das einzige Tool, das im Gratis-Tarif unbegrenzt viele Portfolios, Bankkonten und automatische API-Imports erlaubt und rein über Profi-Kennzahlen (CAGR), Benchmarks und Watchlist-Anzahl monetarisiert (V14).
* **Belege:** Video 3 (15:44), Video 7 (01:31), Video 10 (02:01), Video 11 (06:36), Video 14 (13:07), Video 15 (00:48), Video 16 (03:34), Video 25 (13:42), Video 33 (00:20), Video 48 (01:11).

### B11: Research-Ansicht / Screener
* **Zweck:** Ermöglicht die fundamentale Wertpapier-Recherche, Filterung und technische Chartanalyse.
* **Inhalt von oben nach unten:**
  * **Parqet Terminal-Variante (V46/V47):**
    1. Suchfeld *„Suchen...“* und Titel *„Research“* oben links.
    2. Sektion *„Zuletzt angesehen“* (Raster betrachter Kacheln mit Kurs und prozentualem Tages-Delta).
    3. Sektion *„Größte Unternehmen“* nach Marktkapitalisierung.
    4. Eingabefeld *„Mit KI suchen...“* (Screener): Übersetzt natürliche Sprach-Prompts (z. B. *„Dividendenaktien mit mehr als 3 Prozent Rendite...“*) in strukturierte Filter.
    5. Detail-Breakdown (Sankey-Diagramm) zur visuellen Aufteilung der Umsatzerlöse von den Segmenten bis zum Net Income (V47).
  * **TradingView-Variante (V4/V25):**
    1. Obere Menüleiste des Charts: Profil-Icon, Tickersymbol-Suchfeld, Intervall-Dropdown (z. B. *„1D“*), Kerzentyp, *„Indikatoren“*, *„Alarm“*, *„Wiedergabe“*.
    2. Linke vertikale Werkzeugleiste: Zeichen-Tools (Trendlinien, Fibonacci-Retracement, Rectangle).
    3. Rechte vertikale Seitenleisten-Steuerung: Watchlist-Schnittstelle (Uhr-Symbol) und Alarme (Wecker-Symbol).
    4. Chart-Hauptbereich mit Volumen-Indikator (*„VOL“*) und Kerzenverlauf.
* **Knöpfe und Gesten:**
  * Tastatur-Shortcut `Cmd` + `K` (Command-Bar, Geste, V47) -> Blendet sofort die globale Suchmaske über dem Terminal ein.
  * Doppelklick auf eine gezeichnete Linie -> Öffnet direkt das Koordinaten-Fenster zur numerischen Preiseingabe per Tastatur (V4, V25).
  * Doppelklick auf die Preisskala -> Setzt den Zoom des Charts sofort wieder auf die Standardansicht zurück (V25).
* **Weg dorthin:** 1 Tipp ab Start (Dashboard -> Klick auf „Märkte“ / „Explore“ / „Chart“).
* **Unterschiede:**
  * **TradingView (Nr. 1):** Bietet ein hochkomplexes, mobiles Analyse-Zentrum (*„Analysis hub“*, Bottom-Sheet von unten), in dem sich technische Indikatoren (EMA, Bollinger Bands), Zeichenwerkzeuge und Alarme konfigurieren lassen (V4, V23).
  * **Parqet (Nr. 3):** Fokussiert sich im „Terminal“ auf fundamentale Kennzahlen, KI-gestütztes Screening und visuelle Umsatz-Sankey-Diagramme (V46, V47).
* **Belege:** Video 4 (18:25), Video 6 (05:31), Video 17 (11:55), Video 18 (01:41), Video 23 (01:11), Video 25 (01:00), Video 46 (00:23), Video 47 (00:44).

---

## Wege

### Weg 1: Onboarding, Registrierung & Ersteinrichtung (getquin)
* **Ablauf:** B3 (Registrierung & Onboarding-Fragen) $\rightarrow$ B10 (Paywall im Onboarding, überspringen) $\rightarrow$ B5 (Konto-Verknüpfung) $\rightarrow$ B1 (Dashboard geladen)
* **Zahl der Tipps:** Ca. 11 Tipps (Registrierungsdaten eingeben, 3 Onboarding-Frageseiten durchklicken, Klick auf *„Continue without“* an der Paywall, Klick auf *„Investments“* -> Klick auf *„Custom Import“* -> *„Manual Import“* -> Dashboard).
* **Belege:** Video 10 (01:28–02:37).

### Weg 2: Manueller Depot-Beleg-Import (Parqet)
* **Ablauf:** B1 (Dashboard) $\rightarrow$ B5 (Import-Schnittstelle) $\rightarrow$ PDF-Drag-and-Drop $\rightarrow$ B2 (Aktualisierte Depot-Holdings-Liste)
* **Zahl der Tipps:** Ca. 3 Tipps (Klick auf den grünen Button *„Aktivität hinzufügen“* unten rechts -> Auswahl von *„Datei-Import (PDF/CSV)“* -> Drag-and-Drop-Geste der PDF-Datei in den Browser -> Dashboard aktualisiert sich automatisch).
* **Belege:** Video 11 (11:43), Video 48 (08:52).

### Weg 3: Automatisierter Bank-Import über Open Banking (Finanzfluss Copilot)
* **Ablauf:** B1 (Dashboard) $\rightarrow$ B5 (Anbieter-Auswahl & Banking-Login) $\rightarrow$ Freigabe in Bank-App $\rightarrow$ B1 (Aktualisiertes Dashboard)
* **Zahl der Tipps:** Ca. 9 Tipps (Klick auf *„Vermögen hinzufügen“* -> Auswahl *„Depots“* -> Klick auf *„Automatisierter Import“* -> Klick auf Broker *„Scalable Capital“* -> Zugangsdaten eintippen -> Klick auf *„Weiter“* -> Push-Benachrichtigung der Bank-App auf dem Smartphone antippen -> Klick auf *„Freigeben“* in der Bank-App -> Dashboard).
* **Belege:** Video 12 (02:47–03:34).

### Weg 4: Manuelle Transaktionsbuchung einer Aktie (getquin)
* **Ablauf:** B1 (Dashboard) $\rightarrow$ B5 (Import-Auswahl) $\rightarrow$ B4 (Manuelle Buchungsmaske) $\rightarrow$ B1 (Aktualisierter Net-Worth auf Startseite)
* **Zahl der Tipps:** Ca. 10 Tipps (Klick auf *„+ Import“* -> Klick auf *„Investments“* -> Klick auf Broker-Logo *„DEGIRO“* -> Auswahl *„Manual Import“* -> Wertpapiersuche fokussieren & Begriff eintippen -> Asset anklicken -> Stückzahl eingeben -> Kalender öffnen & Kaufdatum anklicken -> Klick auf *„Add transaction“* -> Dashboard).
* **Belege:** Video 28 (00:18–01:03).

### Weg 5: Zukünftige Dividendenerträge analysieren (getquin)
* **Ablauf:** B1 (Dashboard) $\rightarrow$ B6 (Dividenden-Dashboard) $\rightarrow$ Monatsbalken-Hover $\rightarrow$ Detailfenster-Analyse
* **Zahl der Tipps:** Ca. 1 Tipp (Klick auf den Navigationsreiter *„Dividenden“* -> Bewegen der Maus über einen zukünftigen, schraffierten Monatsbalken -> Detail-Popup öffnet sich ohne Klick und listet alle prognostizierten Zahler dieses Monats).
* **Belege:** Video 41 (02:58), Video 43 (10:33–11:15).

### Weg 6: Neue Watchlist anlegen und Symbol hinzufügen (TradingView)
* **Ablauf:** B1 (Startseite Watchlist) $\rightarrow$ B8 (Watchlist-Seitenleiste) $\rightarrow$ B8 (Listen-Erstellung) $\rightarrow$ B8 (Suchmaske) $\rightarrow$ B1 (Gefüllte Watchlist)
* **Zahl der Tipps:** Ca. 11 Tipps (Klick oben links auf das Listen-Menü-Symbol -> Klick oben rechts auf *„+“* in der Seitenleiste -> Namen über Tastatur eintippen -> Klick auf *„Create“* -> Klick auf den blauen Button *„Add symbol“* -> Suchleiste fokussieren & Tickersymbol eintippen -> Klick auf das *„+“*-Symbol neben dem Suchergebnis -> Klick auf *„Close“* oben rechts).
* **Belege:** Video 21 (05:41–07:04).

### Weg 7: Kurs-Alarm im Chart einrichten (TradingView)
* **Ablauf:** B1 (Watchlist) $\rightarrow$ B11 (Super-Charts-Ansicht) $\rightarrow$ B11 (Analysis hub) $\rightarrow$ Alarmerstellungs-Formular $\rightarrow$ B11 (Aktiver Alarm im Chart)
* **Zahl der Tipps:** Ca. 7 Tipps (Klick auf den Reiter *„Chart“* unten -> Klick auf das Drei-Punkte-Symbol *„...“* unten rechts -> Klick auf das Wecker-Symbol *„Alerts“* im Bottom-Sheet -> Klick auf den Button *„Create alert“* ganz unten -> Bedingungen & Preisschwelle konfigurieren -> Klick auf *„Create“* -> Alarm wird im Chart als gestrichelte Linie persistiert).
* **Belege:** Video 23 (00:45–02:34).

### Weg 8: KI-gestützte Aktien-Recherche im Screener (Parqet Terminal)
* **Ablauf:** B11 (Research-Desk) $\rightarrow$ B11 (Screener) $\rightarrow$ KI-Eingabe $\rightarrow$ Detailansicht des Assets
* **Zahl der Tipps:** Ca. 5 Tipps (Klick auf das Screener-Symbol im unteren Dock -> Klick in das Eingabefeld *„Mit KI suchen...“* -> Freitext über Tastatur eintippen -> Klick auf ein passendes Kachel-Suchergebnis -> Fundamentaldaten & Sankey-Breakdown werden auf der Detailseite geladen).
* **Belege:** Video 46 (02:19–03:29).

---

## Lücken

Die folgenden Bildschirme und Interaktionen werden in keinem der analysierten Videos gezeigt:

*   **Reale Kauf- oder Verkaufs-Orderausführung (Wertpapierhandel):** Die gezeigten Tracker-Apps (getquin, Parqet, Finanzfluss Copilot) dienen ausschließlich der Portfolio-Überwachung. Es existiert keine Live-Demonstration einer echten, kostenpflichtigen Transaktionsausführung über einen Broker (nur Paper-Trading-Simulationen bei TradingView in Video 1 & 19).
*   **Zwei-Faktor-Authentifizierungs-Einrichtung (2FA) im Onboarding:** Kein Onboarding-Prozess führt den Nutzer durch die Einrichtung von 2FA beim ersten Registrieren (getquin besitzt laut Video 33 in der Web-Version gar kein 2FA; bei Parqet ist es nur versteckt in den tiefen Profileinstellungen als Passkey-Option aktivierbar, Video 15).
*   **Manuelles Umkategorisieren im Haushaltsbuch:** Finanzfluss Copilot bietet ein Budget-Haushaltsbuch an (Video 14). Da das System noch im Beta-Status ist, wird erwähnt, dass die automatische Kategorisierung fehlerhaft sein kann (V14). Die genaue Bildschirmansicht, in der ein Nutzer eine fehlerhaft erkannte Transaktion manuell einer anderen Haushalts-Kategorie zuweisen kann, wird im Video ausgespart.
*   **Interaktives Ausfüllen steuerlicher Verlusttöpfe:** Obwohl Steuer-Dashboards (Parqet, getquin) als Premium-Features beworben werden, zeigt kein Video eine Eingabemaske, in der ein Nutzer seine steuerlichen Verlustvorträge, Freistellungsaufträge oder länderspezifische Steuersätze manuell konfiguriert.
