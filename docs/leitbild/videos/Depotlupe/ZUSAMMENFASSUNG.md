# Leitbild aus Videos: Depotlupe

Grundlage: 45 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:31 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Portfolio- und Depot-Tracker

## Kurzurteil
Die analysierten Videoauswertungen bieten eine detaillierte technische und konzeptionelle Grundlage für die Entwicklung eines modernen Multi-Asset-Portfolio-Trackers. Während spezialisierte Analyseplattformen wie TradingView durch eine hohe Interaktivität und Echtzeit-Charts überzeugen, fokussieren sich getquin, Parqet und der Finanzfluss Copilot auf das nutzerfreundliche Konsolidieren unterschiedlicher Depot- und Anlageklassen. Das reibungslose Zusammenspiel zwischen automatisierten Banken-Schnittstellen, robusten PDF-Uploads und tiefgehenden Analyse-Dashboards definiert hierbei den Branchenstandard für den langfristigen Vermögensaufbau.

---

## Menüleiste

Die Navigationsstrukturen unterscheiden sich stark zwischen den jeweiligen Plattformen sowie zwischen den Versionen (Mobile App vs. Desktop-Webanwendung). Die folgende Tabelle fasst die in den Videos gezeigten Menüleisten zusammen:

| App / System | Position | Name original | Deutsch | Inhalt | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TradingView (Mobile Standard 2026)** | Unten | `Watchlist` | Beobachtungsliste | Eigene Listen und Standard-Indizes | V1 (00:00), V4 (00:49), V6 (00:43), V17 (00:29), V18 (01:03), V19 (06:30), V23 (00:00) |
| | Unten | `Chart` | Diagramm / Kursverlauf | Interaktive Zeichenfläche & Indikatoren | V1 (00:34), V4 (00:49), V6 (00:44), V17 (03:47), V18 (01:41), V19 (06:30), V23 (00:45) |
| | Unten | `Explore` | Entdecken | Markttrends, Brokerverzeichnis, News | V1 (01:20), V4 (00:49), V6 (00:45), V17 (08:51), V18 (07:51), V19 (06:30), V23 (01:11) |
| | Unten | `Community` | Gemeinschaft | Ideen-Feed, Diskussionsrunden | V1 (02:01), V4 (00:49), V6 (00:47), V17 (09:32), V18 (05:41), V19 (06:30), V23 (01:11) |
| | Unten | `Menu` | Menü | Profileinstellungen, Abos, Support | V1 (03:07), V4 (00:49), V6 (00:48), V17 (09:58), V18 (01:03), V19 (06:30), V23 (01:11) |
| **getquin (Mobile)** | Unten | `HOME` / `Dashboard` | Startseite / Feed | Live-Nettovermögen, Community-Beiträge | V2 (04:40), V8 (00:56), V9 (17:26), V33 (01:33), V37 (00:19) |
| | Unten | `WATCHLIST` / `Feed` | Beobachtungsliste / Feed | Kursüberwachung & Social Interaktionen | V2 (04:40), V8 (00:56), V9 (19:07), V33 (01:33), V37 (00:19) |
| | Unten | `PORTFOLIO` / `Search` | Portfolio / Suche | Aggregierte Depots, Asset-Suche | V2 (04:40), V8 (00:56), V9 (19:04), V33 (01:33), V37 (00:19) |
| | Unten | `SUCHE` / `Watchlist` | Suche / Watchlist | Globales Suchfeld, eigene Kurslisten | V2 (04:40), V8 (00:56), V9 (19:10), V33 (01:33), V37 (00:19) |
| | Unten | `LEARN` / `Profile` | Lernen / Profil | Experten-Depots, Profil & Einstellungen | V2 (04:40), V8 (00:56), V9 (19:12), V37 (00:19) |
| **getquin (Web - Sidebar-Layout)** | Links | `Overview` | Übersicht | Gesamtnettovermögen, verbundene Depots | V26 (01:29), V28 (00:00), V29 (00:00), V38 (00:00) |
| | Links | `Investments` | Investitionen | Vermögenswerte, Performance, Diagramm | V26 (01:29), V28 (00:00), V29 (00:00), V38 (00:00) |
| | Links | `Cash balance` / `Cashflow` | Bargeldbestand / Geldfluss | Girokonten, Einnahmen- & Ausgabendetails | V26 (01:29), V28 (00:00), V38 (00:00) |
| | Links | `Liabilities` | Verbindlichkeiten | Schulden- und Kreditübersicht | V26 (01:29), V28 (00:00), V29 (00:00) |
| **getquin (Web - Topbar-Layout)** | Oben | `Net worth` | Nettovermögen | Dropdown für Depots, Cashflow, Kredite | V27 (00:00), V31 (00:00), V33 (02:18) |
| | Oben | `Wealth` | Vermögen | Finanzplanung, Sparziele | V27 (00:00), V31 (03:30), V33 (05:41) |
| | Oben | `Feed` | Community-Feed | Social Media und Nutzertrends | V27 (00:00), V31 (04:02), V33 (05:41) |
| | Oben | `Watchlist` | Beobachtungsliste | Eigene Beobachtungslisten | V27 (00:00), V31 (04:20), V33 (05:41) |
| **Parqet (Web - Standard)** | Links | `Dashboard` | Dashboard | Gesamtguthaben, Kennzahlen, Assetverteilung | V3 (04:11), V11 (11:13), V13 (06:25), V15 (01:42), V45 (01:10), V48 (04:02) |
| | Links | `Analyse` | Analyse | Aufteilungen, Steuern, X-Ray-Fondsanalysen | V3 (04:11), V11 (15:02), V13 (06:25), V15 (05:04), V45 (01:10), V48 (04:05) |
| | Links | `Aktivitäten` | Aktivitäten | Transaktionshistorie (Käufe, Verkäufe, Splits) | V3 (09:41), V11 (11:16), V13 (06:25), V15 (05:22), V45 (01:10), V48 (04:05) |
| | Links | `Dividenden` | Dividenden | Erhaltene und prognostizierte Dividenden | V3 (10:21), V11 (18:43), V13 (06:25), V15 (06:10), V45 (01:10), V48 (04:05) |
| | Links | `Dividendenkalender` | Dividendenkalender | Jahrestermine geordnet nach Monaten | V11 (19:49), V15 (09:00), V45 (01:10), V48 (14:53) |
| **Parqet Terminal (Web)** | Unten (Dock) | `Research` | Forschung / Startseite | Kacheln zuletzt angesehener Werte, News | V46 (00:23), V47 (00:56) |
| | Unten (Dock) | `Screener` | Filter / Screener | KI-gestütztes Aktienscreening | V46 (02:19) |
| **Finanzfluss Copilot (Mobile v1.0)** | Unten | `Dashboard` | Dashboard | Gesamtvermögensübersicht | V12 (04:47) |
| | Unten | `Investments` | Investments | Reine Wertpapierdepots & Performance-Chart | V12 (04:47) |
| | Unten | `Budget` | Budget | Haushaltsbuch (In v1.0: "Coming soon") | V12 (04:47) |
| | Unten | `Account` | Konto | Einstellungen, Sicherheit & Profil | V12 (04:47) |
| **Finanzfluss Copilot (Web)** | Links | `Dashboard` | Dashboard | Gesamtvermögen, Donut, Liniendiagramm | V14 (02:42) |
| | Links | `Investments` | Investments | Wertpapier-Depotwerte & Performance | V14 (05:34) |
| | Links | `Analyse` | Analyse | Portfolioaufteilung (Branchen, Sektoren) | V14 (05:34) |
| | Links | `Dividenden` | Dividenden | Dividendenhistorie & Terminkalender | V14 (05:34) |
| | Links | `Budget` | Budget | Haushaltsbuch & Geldfluss (Sankey-Charts) | V14 (05:34) |

### Systematische Widersprüche & Abweichungen zwischen den Videos

1. **TradingView Navigationsreiter**: 
   * *Widerspruch:* In älteren/spezifischen iOS-Fassungen wie Video 21 (10:11) und Video 22 (00:11) lautet die Navigationsleiste `Watchlist`, `Chart`, `Ideas`, `News`, `Menu`. In Video 5 (01:12) wird verbal `Watchlist`, `Chart`, `News`, `Ideas`, `Notifications` benannt. Die neueren 2026-Fassungen (Videos 1, 4, 6, 17, 23) standardisieren die 5 Reiter jedoch einheitlich auf: `Watchlist`, `Chart`, `Explore`, `Community`, `Menu`. *Abwägung:* Das neuere Layout (2026) gilt.
2. **getquin Web-Navigation (Sidebar vs. Topbar)**:
   * *Widerspruch:* getquin nutzt in den Videos zwei grundlegend verschiedene Navigationskonzepte im Web. Einige Videos (V26, V28, V29, V38 – Datenstand 2024–2026) zeigen eine feste linke vertikale Seitenleiste mit `Overview`, `Investments`, `Cashflow` etc. Andere Videos des gleichen Zeitraums (V27, V31, V33 – Datenstand 2024–2026) zeigen eine horizontale Kopfzeilen-Navigation mit den Menüpunkten `Net worth` (Dropdown), `Wealth`, `Feed` und `Watchlist`. *Abwägung:* Da beide Konzepte parallel in aktuellen Tutorials vorkommen, handelt es sich um unterschiedliche Oberflächen-Modi oder Responsive-Layouts (z. B. Desktop-Breite vs. Tablet-Breite). Beide sind als Referenz zulässig.
3. **Parqet Web-App vs. Parqet Terminal**:
   * *Abweichung:* Parqet verfügt neben der klassischen Web-App mit 12-teiliger linker Seitenleiste (V11, V15, V45, V48) über eine spezialisierte Zweitplattform namens **Parqet Terminal** (V46, V47). Diese bricht mit der Sidebar-Navigation und führt eine schwebende Menüleiste am unteren Bildschirmrand (Floating Bottom Dock) mit 5 Icons (`Research`, `Screener`, `Suche`, `Lesezeichen`, `Feedback`) und eine ausziehbare rechte Seitenleiste für Watchlists/Depots ein.

---

## Startseite (von oben nach unten)

### 1. TradingView (Standard-Watchlist-Startseite)
* **Kopfzeile:** System-Statusleiste (Uhrzeit, WLAN, Akku). Darunter links das Listen-Symbol zum Wechseln der Beobachtungslisten, mittig der Name der aktiven Watchlist, rechts daneben Umschalter/Plus-Button (`+`) für neue Instrumente oder Steuerungs-Icons (`...`).
* **Banner-Bereich:** Gelegentliche Bewertungsaufforderungen oder Werbebanner.
* **Markt-Liste (Inhaltsbereich):** Vertikal scrollbare, kategorisierte Markt-Sektionen (z. B. `Indices`, `Stocks`, `Futures`, `Forex`, `Crypto`). Jede Zeile zeigt das Asset-Logo, das Tickersymbol, den vollen Unternehmensnamen, den aktuellen Kurs in einer Box (farbcodiert: grün für steigend, rot für fallend) sowie darunter die prozentuale/absolute Tagesveränderung.
* **Fußbereich:** Am Ende der Liste ein zentrierter Button `+ Add symbol`, gefolgt von der 5-teiligen Bottom-Navigationsleiste.

### 2. getquin (Web-Dashboard „Overview“)
* **Kopfzeile:** getquin-Logo (links), Suchleiste („Suche nach Aktien, ETFs...“), Aktionsbuttons `+ Update` / `+ Import` (oder `+ Konto hinzufügen`), rechts oben das Profilbild-Icon.
* **Hauptbereich (Zweispaltiges Layout):**
  * **Linke Spalte:**
    * Titel `Overview` und Gesamtsaldo des Nettovermögens (`Net worth`) in Euro mit Ausblend-Auge (`Hide`) und absoluter/prozentualer Tages- und Gesamtperformance.
    * Sektion `Investments` mit den eingebundenen Einzel-Depots (z. B. Degiro, OKX) samt Wert und Tagesrendite.
    * Sektion `Bankguthaben` (Girokonto, Tagesgeld).
    * Haupt-Linienchart zur historischen Wertentwicklung (Zeiträume: 1D, 1W, 1M, YTD, 1Y, Max) – Linie färbt sich grün (Gewinn) oder rot (Verlust).
    * Positionsliste (`Positions`) mit Spalten für Title, Buy in/Current, Position, P/L, Allokation.
    * `Dividends PREMIUM` und Transaktionsliste (`Transactions`) am Fußende.
  * **Rechte Spalte (Widgets):**
    * Gamification-Aktivitäts-Widget („Sei an 5 Tagen aktiv für ein Geschenk“).
    * Premium-Teaser-Box mit Button zum Freischalten der Testphase.
    * `Allocation PREMIUM`: Donut-Diagramm zur Portfolioaufteilung mit dem Gesamtguthaben in der Mitte.
    * KI-Widget `getquin AI PREMIUM` („Start analysis“).
    * `Goals`: Fortschrittsringe für Rente, Erbe oder Notgroschen.
    * `Financial plan`: Chart-Vorschau zur langfristigen Vermögensentwicklung.

### 3. Parqet (Web-Dashboard)
* **Kopfzeile:** Suchleiste („Name, WKN, ISIN...“), Portfolio-Auswahldropdown, Währungsauswahl (EUR), rechts oben der Name des Investors mit Profilbild.
* **Haupt-Asset-Allokation (Oberer Bereich):**
  * Links: Großer Donut-Chart der Vermögensverteilung. Bei Mouseover wird der Name und Wert des Assets im Zentrum des Kreises eingeblendet.
  * Mitte/Rechts: Portfolioname, Anzahl der Holdings, Sichtbarkeitsstatus (Öffentlich/Privat) und der Gesamtguthabenwert.
  * Rechts: Kennzahlen-Blöcke für Kursgewinn, IZF (Interner Zinsfuß), Dividenden und Realisiert.
* **Mittlerer Bereich (Verlaufsgraphen):**
  * Linke Karte: Umschaltbare Tabs für Wertentwicklung (Kapitallinie vs. Portfoliowert), Drawdown (maximaler Verlust, Bezahlschranke) und Dividenden (monatliche Balken).
  * Rechte Karte: Performance-Linienchart mit zeitgewichteter Rendite (TTWROR) im direkten Benchmarkvergleich (DAX, S&P 500, MSCI World).
* **Unterer Bereich (Dreispaltig):**
  * Links: Detaillierte Rendite-Tabelle (Käufe, Steuern, Gebühren, Netto-Summe).
  * Mitte: Letzte Aktivitäten (chronologischer Verlauf jüngster Transaktionen).
  * Rechts: Top Mover (Tagesgewinner und -verlierer per Umschalter).
* **Fußbereich:** Umfassende Liste der gehaltenen „Wertpapiere“ (Holdings-Tabelle), „Cash“ (Tagesgeld, Verrechnungskonto) und „Verkaufte Wertpapiere“.

### 4. Finanzfluss Copilot (Web-Dashboard)
* **Kopfzeile:** Logo, PLUS-Badge/Upgrade-Button, Buttons „Teilen“ und „+ Portfolio hinzufügen“ oben rechts.
* **Hauptbereich (Zweispaltig):**
  * Links: Großes Donut-Chart zur Allokation mit Gesamtwert im Zentrum sowie einer Übersicht über Bargeld, Dividenden und Gewinne.
  * Rechts: Liniendiagramm zur historischen Wertentwicklung (1M, 1J, MAX) mit Toggles für investiertes Kapital und Benchmarks (MSCI World).
* **Unterer Bereich:** Listen-Sektionen für „Depots“ (z. B. Scalable Capital Depot, Trade Republic Depot), „Konten“ (Bankkonten, Girokonten), „Kreditkarte“ (Negativ-Salden) und Tabellen für Holdings sowie Cash.

---

## Kernabläufe

### 1. Depot / Portfolio anlegen
* **getquin (Automatische API-Schnittstelle, z. B. Scalable Capital / comdirect):**
  1. Klick auf den lila Button `+ Import` oder `+ Konto hinzufügen` oben rechts im Dashboard *(1 Klick)*. [V26 (03:15), V33 (01:07)]
  2. Klick auf die Kategorie `Investments` *(1 Klick)*. [V26 (03:17)]
  3. Den gewünschten Broker aus der Liste beliebter Anbieter auswählen (z. B. Scalable Capital, comdirect) *(1 Klick)*. [V26 (03:37), V33 (01:08)]
  4. Unter „Import Options“ auf „Automatic Connection“ klicken *(1 Klick)*. [V9 (04:36)]
  5. Im Login-Formular E-Mail-Adresse und Passwort eingeben und auf „Weiter“ klicken *(1 Klick + Texteingabe)*. [V33 (01:09)]
  6. Freigabe der Anmeldung per Zwei-Faktor-Authentifizierung (2FA/FaceID) in der separaten Broker-App auf dem Smartphone bestätigen *(1 Klick)*. [V33 (01:12)]
  * **Zahl der Tipps:** ca. 6 Tipps. (Quellen: V9, V26, V33)
* **Parqet (Auto-Sync über Mobile App):**
  1. Klick auf den Reiter „Portfolios“ in der Menüleiste *(1 Klick)*. [V48 (07:33)]
  2. Auf den Button „Neues Portfolio anlegen“ oben rechts klicken *(1 Klick)*. [V48 (07:33)]
  3. Broker aus der Liste wählen und die Importmethode „AutoSync über Smartphone App“ anklicken *(1 Klick)*. [V15 (01:21)]
  4. Die Broker-Zugangsdaten (E-Mail und Passwort) eingeben und auf „Weiter“ klicken *(1 Klick + Texteingabe)*. [V15 (01:30)]
  5. Auf den Button „Öffne Scalable Capital App“ tippen, in der Broker-App per Face ID autorisieren und auf „Freigeben“ tippen *(2 Klicks)*. [V15 (01:30)]
  * **Zahl der Tipps:** ca. 6 Tipps. (Quellen: V15, V48)
* **Finanzfluss Copilot (Automatisierter API-Import im Web):**
  1. Auf dem Dashboard auf den Button `+ Portfolio hinzufügen` bzw. `Vermögen hinzufügen` klicken *(1 Klick)*. [V14 (05:35)]
  2. Option „Automatisierter Import“ auswählen *(1 Klick)*. [V14 (05:35)]
  3. Den gewünschten Anbieter (z. B. Trade Republic) aus der Bankenliste wählen *(1 Klick)*. [V14 (05:44)]
  4. Telefonnummer, PIN/Passwort im Banking-Login eingeben und auf „Weiter“ klicken *(1 Klick + Texteingabe)*. [V14 (05:48)]
  5. Den per SMS oder Broker-App generierten 2FA-TAN-Code eingeben und mit „Weiter“ bestätigen *(1 Klick)*. [V14 (06:10)]
  * **Zahl der Tipps:** ca. 5 Klicks. (Quelle: V14)

### 2. Buchung manuell erfassen
* **getquin (ETF / Aktie manuell hinzufügen):**
  1. Klick auf den lila Button `+ Import` oben rechts im Dashboard *(1 Klick)*. [V28 (00:18)]
  2. Im Pop-up-Menü „Add account“ auf `Investments` klicken *(1 Klick)*. [V28 (00:19)]
  3. Broker-Auswahl (z. B. DEGIRO) anklicken *(1 Klick)*. [V28 (00:27)]
  4. Bei den Import-Optionen auf „Manual Import“ klicken *(1 Klick)*. [V28 (00:29)]
  5. Auf die Kategorie „Securities“ klicken und Name/ISIN/Ticker des Wertpapiers in der Suchmaske eingeben und auswählen *(2 Klicks + Eingabe)*. [V26 (04:12), V28 (00:31)]
  6. Gewünschte Stückzahl im Feld „Units“ eingeben; der historische Wechselkurs des Tages wird im Feld „Price per unit“ automatisch vorausgefüllt *(1 Klick + Eingabe)*. [V26 (04:35), V28 (00:38)]
  7. Klick auf das Kalenderfeld „Transaction date“, um das Kaufdatum im Kalender-Overlay auszuwählen *(2 Klicks)*. [V26 (04:27), V28 (00:41)]
  8. Auf den schwarzen Button „Add transaction“ ganz unten klicken *(1 Klick)*. [V26 (04:45), V28 (00:51)]
  * **Zahl der Tipps:** ca. 10 Tipps. (Quellen: V26, V28)
* **Parqet (Manuelle Buchung):**
  1. Klick auf den allgegenwärtigen grünen Button „Aktivität hinzufügen“ unten rechts *(1 Klick)*. [V45 (10:02), V48 (08:15)]
  2. Im Pop-up-Menü auf „Manuell“ klicken *(1 Klick)*. [V48 (08:15)]
  3. Im Suchfeld „Holding“ nach dem Wertpapier suchen und das Suchergebnis anklicken *(2 Klicks + Eingabe)*. [V48 (08:21)]
  4. Transaktionstyp (z. B. Kauf) wählen und Datum im Kalender anklicken *(2 Klicks)*. [V48 (08:28)]
  5. Preis pro Stück und Stückzahl eintragen *(1 Klick + Eingabe)*. [V48 (08:34)]
  6. Klick auf den grünen Button „Speichern“ *(1 Klick)*. [V48 (08:18)]
  * **Zahl der Tipps:** ca. 8 Tipps. (Quellen: V45, V48)
* **Finanzfluss Copilot (Manuelle Buchung Web):**
  1. Klick auf „+ Neue Transaktion“ oder „Investment hinzufügen“ *(1 Klick)*. [V14 (10:08)]
  2. Asset-Kategorie wählen (z. B. Aktie oder Krypto) *(1 Klick)*. [V14 (10:10)]
  3. Wertpapier suchen und in der Ergebnisliste anklicken *(1 Klick + Eingabe)*. [V14 (10:13)]
  4. Transaktionsart bestimmen (Klick auf „Kauf“) *(1 Klick)*. [V14 (10:24)]
  5. Ziel-Depot auswählen und auf „Weiter“ klicken *(2 Klicks)*. [V14 (10:26)]
  6. Orderdaten (Datum, Stückzahl, Gebühren) eintragen und auf „Weiter“ klicken *(1 Klick + Eingabe)*. [V14 (10:35)]
  7. Zusammenfassung kontrollieren und auf „Speichern“ klicken *(1 Klick)*. [V14 (10:56)]
  * **Zahl der Tipps:** ca. 8 Klicks. (Quelle: V14)

### 3. PDF-Import durchführen
* **getquin (PDF-Import):**
  1. Klick auf den Button `+ Import` oder `PORTFOLIO VERBINDEN / ERSTELLEN` *(1 Klick)*. [V35 (03:39), V37 (01:34)]
  2. Abfrage im Pop-up mit „Ja“ (Ich habe bereits ein Portfolio) beantworten *(1 Klick)*. [V37 (01:34)]
  3. Broker-Logo (z. B. Trade Republic) auswählen und auf „Weiter“ klicken *(2 Klicks)*. [V37 (01:47)]
  4. Im Infobildschirm auf den orangefarbenen Button „Jetzt importieren“ klicken *(1 Klick)*. [V37 (01:57)]
  5. Drag-and-Drop der PDF-Bankbelege aus dem System-Ordner in die gestrichelte Upload-Fläche ziehen *(1 Drag-Aktion)*. [V35 (03:45)]
  6. Klick auf den orangefarbenen Button „Importieren“ zum Starten des Ladeprozesses *(1 Klick)*. [V37 (02:27)]
  * **Zahl der Tipps:** ca. 6 Tipps/Aktionen. (Quellen: V35, V37)
* **Parqet (PDF Drag-and-Drop „Null-Klick-Import“):**
  1. Klick auf den grünen Button „Aktivität hinzufügen“ unten rechts *(1 Klick)*. [V45 (10:02), V48 (08:50)]
  2. Option „Datei-Import (PDF, CSV)“ auswählen *(1 Klick)*. [V48 (08:52)]
  3. Die PDF-Abrechnungsdatei der Bank per Drag-and-Drop direkt vom Desktop in das markierte App-Fenster ziehen und loslassen *(1 Drag-Aktion)*. Die App liest das Dokument lokal im Browser aus und importiert die Transaktion automatisch. [V11 (11:56), V48 (08:56)]
  * **Zahl der Tipps:** ca. 3 Tipps/Aktionen. (Quellen: V11, V45, V48)
* **Finanzfluss Copilot (PDF-Batch-Import Web):**
  1. Im angelegten manuellen Depot oben rechts auf die Schaltfläche „PDF hochladen“ klicken *(1 Klick)*. [V14 (08:34)]
  2. Bis zu 10 PDFs gleichzeitig per Drag-and-Drop in das markierte Feld ziehen oder per Dateidialog auswählen *(1 Drag-Aktion)*. [V14 (08:38)]
  3. Erkannte Transaktionen prüfen und auf den blauen Knopf „Positionen importieren“ klicken *(1 Klick)*. [V14 (08:59)]
  4. Bestätigungsseite über „Zurück zum Depot“ schließen *(1 Klick)*. [V14 (09:03)]
  * **Zahl der Tipps:** ca. 4 Klicks/Aktionen. (Quelle: V14)

---

## Weitere Bildschirme

### 1. Dividenden-Ansicht (Spezifischer Fokus)
* **getquin (Premium/Free):**
  * *Balkendiagramm:* Monatsbalken visualisieren historische (erhaltene) und prognostizierte Ausschüttungen. Durch Bewegen der Maus über einen Monatsbalken (Hover) öffnet sich ein Pop-up-Fenster mit der genauen Liste aller ausschüttenden Unternehmen dieses Monats mit Logo und dem Einzelbetrag (V39, V43, V41). Die Balken sind farblich gestapelt (Stacked-Bar Chart), wobei jedes Kreissegment bzw. jede Farbe innerhalb eines Balkens für ein anderes Unternehmen steht (V41). Zukünftige Dividenden werden schraffiert bzw. halbtransparent dargestellt (V41, V43).
  * *Tabelle:* Listet Unternehmen mit Spalten für Name/Logo, Status (farblich codiert: „Paid“ in grün, „Forecasted“ in blau, „Announced“ in lila), Payments (Anzahl der Ausschüttungen p.a.), Payout (Gesamtbetrag), Yield und YoY growth (Dividendenwachstum im Jahresvergleich) (V10, V39, V43).
  * *Wertpapier-Detailseite:* Bietet ein Akkordeon-Menü „Frequently asked questions“ mit ausklappbaren Fragen wie „How often does Nvidia pay dividends?“ sowie Kennzahlen wie Dividendenrendite, Auszahlungsintervall und 5-Jahres-Wachstumsrate (V16, V26).
  * *Einschränkung:* getquin verfügt über keine echte Kalenderblatt-Rasterdarstellung, die anzeigt, an welchen konkreten Tagen im Monat die Dividenden fließen (V33).
* **Parqet (Standard):**
  * *Kennzahlen:* Zeigt im Header Portfolio-Wert, Erhaltene Dividenden, Pers. Div.-Rendite, Jahresinkommen (letzte 12 Monate) und das durchschnittliche mtl. Einkommen (V48).
  * *Umschalt-Diagramme:* „Monatlich (fortl.)“, „Monatlich (pro Jahr)“, „Akkumuliert“, „Akkumuliert (pro Jahr)“ und ein gestapelter „Breakdown“ mit Filteroptionen für Einzelaktien (V45, V48).
  * *Zukünftige Prognose:* Schalter für „Prognostizierte Dividenden inkludieren“ schätzt anstehende Cashflows (V48).
  * *Dividendenkalender:* Eine Jahresübersicht (Jan-Dez) in Kachelform, die für jeden Monat die ausschüttenden Unternehmen mit Logo und dem jeweiligen Einzelbetrag anzeigt. Umschaltbar zwischen „Zahltag“ und „Ex-Tag“ sowie Kachel-Kalender, klassischer Kalenderblatt-Ansicht oder Listen-Tabelle (V48).
* **Finanzfluss Copilot (Web):**
  * *Balkendiagramm:* 12 Monatsbalken zur Unterscheidung von erhaltenen (dunkelblau) und noch erwarteten Dividenden (hellblau) (V14).
  * *Kennzahlen-Karten:* Div. Rendite (netto), Dividenden laufendes Jahr, Div. Rendite Folgejahr und CAGR (V14).
  * *Unter-Reiter:* Übersicht und ein detaillierter „Dividendenkalender“ (Liste nach Monaten mit Unternehmen, Ex-Datum, Zahltag, Dividende pro Aktie, Positionsgröße und erwartetem Gesamtbetrag) (V14).

### 2. Allokations- und Analyse-Ansichten
* **Parqet („Analyse“ & „X-Ray“):**
  * Dashboard bietet ein Donut-Diagramm zur Allokation. Sektoren-, Branchen- und Regionenanalysen sind weitgehend dem Plus-Tarif vorbehalten (V45).
  * „Parqet X-Ray“: Zerlegt ETFs vollautomatisch in ihre realen Einzelaktien-Bestandteile, um Klumpenrisiken präzise anzuzeigen (V45, V48).
* **Finanzfluss Copilot („Analyse“):**
  * Visualisiert die Vermögensaufteilung über ein Donut-Diagramm. Folgende Reiter stehen zur Auswertung bereit: Assetklassen, Regionen, Branchen, Volatilität (Risikoklassen) und Währungen (V12).
* **getquin („Breakdown“):**
  * Aufgeteilt in die Reiter REGIONS (Kreisdiagramm), ASSETS (Anlagewerte-Klassen), POSITIONS (Gewichtung aller Einzelpositionen als buntes Kreisdiagramm) und SECTORS (Balken-Auflistung der Branchen) (V39).

### 3. Recherche-Bereich / Screener / Detailseiten
* **Parqet Terminal („Screener“ & „Company-DNA“):**
  * Der Screener bietet ein Suchfeld „Mit KI suchen...“, in das Anleger natürliche Sprachkriterien eintragen können (z. B. „Dividendenaktien mit mehr als 3 Prozent Rendite...“). Die KI übersetzt dies in strukturierte Filter-Tags, die manuell angepasst werden können (V46).
  * Die Detailseite einer Aktie zeigt neben einem interaktiven Chart ein Sankey-Diagramm zur Visualisierung der Gewinn- und Verlustrechnung (Breakdown des Umsatzes in Brutto- und Nettogewinn) (V47).

---

## Einstieg und Bezahlseite

### 1. TradingView
* **Wann angezeigt:** Ein „Upgrade“-Button ist permanent in der Watchlist-Kopfzeile und im Profilbereich sichtbar (V1, V6, V7). Beim Hinzufügen von Pro-Funktionen oder Indikator-Limits blockieren Popups den Chart-Screen (V6).
* **Stufen & Preise (jährliche Abrechnung):**
  * *Essential:* ca. 12,95 USD / Monat (V25) (bzw. 35.500,00 ₦ / Jahr in Nigeria, V7).
  * *Plus:* ca. 24,95 USD / Monat (V25) (bzw. 71.500,00 ₦ / Jahr in Nigeria, V7).
  * *Premium:* ca. 49,95 USD / Monat (V25).
* **Testzeit:** 30 Tage kostenloser Testzeitraum („30-day free trial“) (V6, V7, V19).
* **Gratis-Grenze:** Der kostenlose Plan zeigt Werbung im Feed und beim Chart-Wechsel (V6, V25). Er limitiert den Funktionsumfang auf: Maximal 1 Chart pro Tab, maximal 2 bzw. 3 Indikatoren gleichzeitig auf einem Chart, maximal 2 Beobachtungslisten und maximal 5 Preisalarme. Bar-Replay ist nur für Tages-Kerzen (1D) freigeschaltet (V19, V25).

### 2. getquin
* **Wann angezeigt:** Integrierte Widgets und Analyse-Kacheln auf dem Dashboard sind direkt mit „PREMIUM“ gekennzeichnet (V10, V26, V31, V38). Bestimmte Klicks (z. B. Allokations-Tiefenanalyse) rufen eine Onboarding-Paywall auf (V10).
* **Stufen & Preise (Vergleich V16, V33):**
  * *Kostenlos / Basic:* 0 € (V13, V33).
  * *Premium:* 89,99 € / Jahr (entspricht 7,50 € / Monat) (V10, V33, V38).
  * *Wealth:* 149,99 € / Jahr (entspricht 12,50 € / Monat) (V33).
  * *(Widerspruch zu Video 16):* In Video 16 (Datenstand Juni 2024) wird der Preis für Premium mit 5,83 €/Monat (69,90 €/Jahr) angegeben. *Abwägung:* Da die Videos 10 und 33 aktueller sind (2025/2026), gilt die neuere Preisstufe von 89,99 € / Jahr für Premium und die Einführung des „Wealth“-Abos für 149,99 € / Jahr.
* **Testzeit:** 7 Tage kostenlose Testphase („7 days free trial“) (V10, V26, V38).
* **Gratis-Grenze:** Unbegrenzt viele Portfolios, Bankverknüpfungen und Echtzeit-Finanzdaten sind kostenlos (V16, V33, V38). Erweiterte Analyse-Metriken (IRR, TTWROR), der detaillierte Dividendenkalender, KI-Analysen sowie Index-Vergleiche (Benchmarking) sind erst in den Bezahl-Abonnements nutzbar (V10, V16, V33).

### 3. Parqet
* **Wann angezeigt:** Über den Website-Reiter „Preise“ oder bei Klick auf gesperrte Funktionen (z. B. drawdowns, Analyse-Reiter) (V15, V45).
* **Stufen & Preise (Vergleich V3, V11, V15, V48):**
  * *Basis:* 0 € / Monat (dauerhaft kostenlos) (V11, V15, V45, V48).
  * *Plus:* 9,99 € / Monat bei jährlicher Abrechnung (99,99 € / Jahr) (V45, V48) bzw. 11,99 € / Monat bei monatlicher Abrechnung (V15, V48).
  * *Investor:* 29,99 € / Monat bei monatlicher Abrechnung (V15) bzw. 329,99 € / Jahr bei jährlicher Abrechnung (V48).
  * *(Widerspruch zu Video 3 und 11):* In älteren Aufnahmen aus 2022/2023 wird das Plus-Abo noch mit 7,99 €/Monat (87,99 €/Jahr) angegeben. *Abwägung:* Da die Videos 15, 45 und 48 neuer sind (2024–2026), gilt die angepasste Preisstufe von 9,99 € (jährlich) bzw. 11,99 € (monatlich).
* **Testzeit:** 14 Tage kostenlos testen („14 Tage kostenlos testen“) für alle kostenpflichtigen Abo-Stufen (V11, V15, V45, V48).
* **Gratis-Grenze:** Der Basis-Tarif erlaubt maximal 1 Portfolio, 1 Watchlist, unbegrenzte Wertpapier-Holdings und bis zu 5 zusätzliche Assets (z. B. Cash, Krypto). Erweiterte Analysen, X-Ray, das Steuer-Dashboard und der Dividendenkalender erfordern das Plus-Abo (V11, V15, V45, V48).

### 4. Finanzfluss Copilot
* **Wann angezeigt:** Unter „Account“ -> „Abo verwalten“ (V12).
* **Stufen & Preise (Web):**
  * *Free:* 0 € / Monat (Dauerhaft kostenlos) (V14).
  * *PLUS:* 8,99 € / Monat bei monatlicher Abrechnung oder 69,99 € / Jahr bei jährlicher Abrechnung (entspricht ca. 5,83 € / Monat) (V14).
* **Gratis-Grenze:** Keine Beschränkung bei der Anzahl verknüpfbarer Konten/Depots im Free-Tarif. Haushaltsbuch, Budget-Tools, grundlegende Analysen und der Dividendenkalender sind kostenlos. Gesperrt im Free-Tarif sind Index-Benchmarking, erweiterte Dividenden-Kennzahlen (CAGR) und unbegrenzte Watchlists (Limitiert auf 1 Watchlist) (V14).

---

## Stärken und Beschwerden laut Videos

### 1. TradingView
* **Stärken:** Enorme Vielfalt an Chart-Zeichenwerkzeugen und Indikatoren direkt auf Mobilgeräten (V6, V19). Zuverlässige und sekundenschnelle Push-Preisalarme auf das Smartphone (V25). Nahtlose Echtzeit-Synchronisation zwischen Web und Mobile (V18, V25). Integrierte Demokonto-Funktion (Paper Trading) (V1, V17). Gestensteuerung (Swipe nach links in der Watchlist zum Löschen/Chart-Wechsel) (V6).
* **Beschwerden:** Manuelles Zeichnen mit dem Finger auf kleinen Bildschirmen ist oft ungenau und fummelig (V4, V17). Multichart-Layouts (mehrere Charts gleichzeitig auf dem Smartphone) sind extrem unübersichtlich (V17). Die dauerhaften Premium-Popups beim Öffnen von Charts unterbrechen den Arbeitsfluss (V6).

### 2. getquin
* **Stärken:** Bündelung unbegrenzt vieler Broker und Kryptobestände an einem Ort in der Gratis-Version (V16, V33, V38). Automatischer Abruf des historischen Preises passend zum Kauftag (V28, V29). Automatisches Erkennen von Versicherungsverträgen anhand von Kontobewegungen (V33, V35). Teilen-Funktion mit Prozent-Anonymisierung zum Schutz der absoluten Euro-Werte (V34, V37).
* **Beschwerden:** Häufige Synchronisationsprobleme bei der automatischen Broker-Schnittstelle („broker sync glitches“) (V26, V30, V33). Keine Zwei-Faktor-Authentifizierung (2FA) in der Web-Version (V33). Die Hauptnavigation ist hinter einem unauffälligen Dropdown-Pfeil versteckt (V33). Ungenügende Banking-Details (keine Farbcodierung der Einnahmen/Ausgaben; Transaktionen mehrerer Konten werden ungefiltert in einer Liste zusammengefasst) (V33). Fehlerhafte Branchenzuordnungen (V37).

### 3. Parqet / Parqet Terminal
* **Stärken:** Äußerst intuitiver „Null-Klick-Import“ von PDF-Bankbelegen via Drag-and-Drop im Browser (V11, V15, V48). „Parqet X-Ray“ schlüsselt ETFs in reale Einzelaktien auf, um Klumpenrisiken anzuzeigen (V45, V48). Smarte Erfassung physischer Edelmetalle nach Gewicht inklusive Live-Kurs-Bewertung (V45). KI-Screener im Terminal ermöglicht natürliche Spracheingabe zur Suche (V46). Ästhetische Sankey-Diagramme zur G&V-Analyse (V47).
* **Beschwerden:** Keine integrierte Girokonto-/Ausgaben-Tracker-Funktion vorhanden (V15, V45). Fehlerhafter Watchlist-Vergleich (Vergleichs-Assets im Chart starten bei unterschiedlichen Prozentwerten statt bei 0 %) (V15). Fehlende Multi-Faktor-Authentifizierung (2FA) nach der Registrierung (V15).

### 4. Finanzfluss Copilot
* **Stärken:** Unbegrenztes Nettovermögens-Tracking und Banken-Schnittstellen (BaFin-regulierte Wealth API) sind im Free-Tarif kostenlos (V14). Sinnvolle Kombination aus Depot-Tracker und Haushaltsbuch (Sankey-Geldflussdiagramme im Budget-Bereich) (V14).
* **Beschwerden:** Zum Launch stand keine native Smartphone-App zur Verfügung (V14) (die Mobile App v1.0 hatte stark reduzierte Funktionen, z. B. nur "Coming soon" bei Dividenden) (V12). Krypto-Erfassung ist unübersichtlich gelöst (V14). PDF-Import auf Mobilgeräten nicht verfügbar (V12).

---

## Empfehlungen für unsere App

1. **Historische Kursermittlung bei manueller Erfassung:** Implementierung eines automatischen Datenabrufs, der beim manuellen Eintragen einer Transaktion anhand des ausgewählten Kaufdatums sofort den historischen Schlusskurs einträgt. Der Nutzer muss nur noch die Stückzahl eingeben, was die manuelle Buchung massiv vereinfacht.
2. **Batch-PDF-Import ohne Broker-Vorwahl:** Unser PDF-Import sollte dem Vorbild von Parqet folgen und mehrere Dokumente gleichzeitig per Drag-and-Drop verarbeiten. Dabei sollte das System die PDFs im Hintergrund analysieren und der richtigen Bank bzw. dem richtigen Broker selbstständig zuordnen, ohne dass der Nutzer den Broker vorher manuell auswählen muss.
3. **Zweistufiger „Privacy-Sharing-Modus“:** Beim Teilen des eigenen Portfolios per Link sollte der Nutzer über einen Toggle-Schalter entscheiden können, ob absolute Euro-Beträge vollständig verschleiert und nur prozentuale Verteilungen dargestellt werden. Das senkt die Hürde zum Teilen in Foren oder Chats erheblich.
4. **ETFs in Einzelwerte zerlegen (X-Ray):** Einbindung einer Analysefunktion, die ETF-Bestände in ihre realen Bestandteile aufdröselt. Hält ein Nutzer beispielsweise Microsoft als Einzelaktie und gleichzeitig im MSCI World, muss die App die tatsächliche Gesamtallokation über das gesamte Portfolio hinweg präzise addieren.
5. **Erweiterte Parameter standardmäßig einklappen:** Um Einsteiger nicht mit komplexen Eingabemasken zu überfordern, sollten Felder wie Steuern, Transaktionsuhrzeit, Wechselkurse oder persönliche Notizen standardmäßig in einer ausklappbaren Sektion („Erweiterte Eingaben“) versteckt sein.
6. **Zwei-Faktor-Authentifizierung (2FA) von Beginn an integrieren:** Da getquin für das Fehlen von 2FA kritisiert wird, sollte unsere App zur Sicherung der hochsensiblen Finanzdaten der Nutzer einen PIN-Schutz, biometrische Logins (Face ID) und 2FA standardmäßig anbieten und bei der Registrierung aktiv vorschlagen.
7. **Kombination aus Depot-Tracker und Haushaltsbuch:** Die Struktur des Finanzfluss Copilots zeigt, dass die Verknüpfung von langfristigen Investments und dem täglichen Geldfluss (Budgetierung mit Sankey-Diagrammen) ein gefragter All-in-One-Ansatz ist, um das gesamte Nettovermögen zu verwalten.
8. **Feste Navigation statt Dropdown-Sackgassen:** Die Hauptnavigation der App sollte durchgehend flach und direkt erreichbar sein. Verschachtelte Dropdown-Menüs zur Navigation in Kernbereiche (wie bei getquin kritisiert) sind zu vermeiden.

---

## Lücken (was kein Video zeigt)

Obwohl die vorliegenden Analysen sehr detailliert sind, weisen sie funktionale und technische Lücken auf, die in keinem der Videos demonstriert oder erläutert wurden:

* **Onboarding-Registrierung im Detail:** Für TradingView, getquin (V10, V26, V31, V37, V38) und Parqet (V11, V15, V48) wird die tatsächliche, schrittweise Erstregistrierung (z. B. Verifizierungsprozesse per E-Mail oder Sicherheitsabfragen) in den Videos nicht live durchgeklickt. Die Vorführenden sind meist bereits angemeldet.
* **Manuelle Transaktions-Eingabemaske von Parqet:** Während der PDF-Import bei Parqet ausführlich demonstriert wird, zeigt kein Video den vollständigen, schrittweisen Ausfüllprozess der manuellen Transaktionsmaske (V11, V15, V45).
* **Bank-Ident-Verfahren:** Es wird in keinem Video gezeigt, ob für die API-Bankverknüpfungen (Open Banking) regulatorische Verifizierungen wie VideoIdent oder PostIdent notwendig sind (es wird lediglich die reguläre 2FA-Freigabe der Bank-Apps gezeigt).
* **Echte Zwei-Faktor-Authentifizierung (2FA) Einrichtung:** Keines der getquin- oder Parqet-Videos zeigt den detaillierten Einrichtungspfad für 2FA oder Passkeys in den Kontoeinstellungen, obwohl Parqet diese Option anbietet.
* **Krypto-Schnittstellen-Details:** Die genaue API-Anbindung von Krypto-Börsen (z. B. Coinbase oder OKX) oder Krypto-Wallets (z. B. MetaMask) wird zwar in Onboarding-Screenshots angerissen (V10), der tatsächliche Datenfluss oder Verbindungsprozess wird jedoch in keinem Video live vorgeführt.
* **Mobile PDF-Import-Lösung:** Für den Finanzfluss Copilot wird der PDF-Import in der mobilen App komplett vermisst und für die Desktop-Version nur kurz beschrieben, ohne den mobilen Importpfad visuell darzustellen.
