# Leitbild aus Videos: Preiswacht

Grundlage: 38 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:18 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Preisalarm-App

## Kurzurteil
Die analysierten Plattformen idealo, Keepa und Geizhals bieten hochgradig funktionale Werkzeuge zur Preisüberwachung, unterscheiden sich jedoch stark in ihrer Zielgruppe und visuellen Komplexität. Während idealo und Geizhals durch intuitive Verbraucher-Features wie Versandkosten-Inklusion und Händler-Splits für Wunschzettel überzeugen, bietet Keepa professionelle Analysetiefe mit Graphen-Legenden und registrierungsfreien Alarmen. Für eine optimale App-Konzeption gilt es, die anwenderfreundlichen Einstiegshürden von idealo mit der präzisen Daten- und Kanalvielfalt von Keepa zu verschmelzen.

---

## Menüleiste

Die Menüstrukturen unterscheiden sich stark zwischen Consumer-Apps (idealo) und professionellen Analyse-Widgets (Keepa) bzw. Desktop-Ansichten (Geizhals).

| Position | Name original | Deutsch | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **idealo App (Version 21.49.0 – 2026)** | | | | |
| 1 | Start | Start | Haus-Symbol; Suche, Storys, Schnäppchen-Feeds | Video 20 (13:58) |
| 2 | Merkzettel | Merkzettel | Herz-Symbol; Favoritenlisten, Produktvergleiche | Video 20 (15:20) |
| 3 | Produkte | Produkte | Lupe-Symbol; Produktsuche | Video 20 (15:43) |
| 4 | Preiswecker | Preiswecker | Wecker-Symbol; aktive Preisalarme verwalten | Video 20 (15:52) |
| 5 | Mein idealo | Mein idealo | Person-Symbol; Profil, Push-Einstellungen | Video 20 (16:19) |
| **Keepa-Widget (2026)** | | | | |
| 1 | Price history | Preisverlauf | Interaktive Preisdiagramme, Legenden, Zeitfilter | Video 27 (03:12) |
| 2 | Track product | Produkt überwachen | Maske zum Anlegen von Preisalarmen | Video 27 (03:12) |
| 3 | Data | Daten | Produktdetails, Händlerbestände, Buy-Box-Stats | Video 27 (03:12) |
| 4 | Variations | Varianten | Vergleichstabelle für Produktvarianten | Video 27 (03:12) |
| 5 | Settings | Einstellungen | Konfiguration des Diagrammlayouts | Video 27 (03:12) |
| **Geizhals Desktop** | | | | |
| Header-Links | Wunschlisten / Mein Geizhals / Deals | Wunschlisten / Konto / Deals | Listenverwaltung, Registrierung, Schnäppchen | Video 40 (00:23) |
| Kategorien | Hardware, Software, Spiele, etc. | Hardware, Software, Spiele, etc. | 12 Hauptkategorien zur Filterung | Video 40 (00:23) |

### Widersprüche in der Menüleiste:
*   **idealo App (2026):** In Video 1 (2026-12-14, 01:01) besteht die Menüleiste aus: `1. Start, 2. Merkzettel, 3. Preisradar, 4. Prospekte, 5. Mein idealo`. In Video 20 (2026-12-14, 15:20, App-Version 21.49.0) besteht sie aus: `1. Start, 2. Merkzettel, 3. Produkte, 4. Preiswecker, 5. Mein idealo`. Da Video 20 eine konkrete, neuere Versionsnummer ausweist, gilt diese Variante als führend für eine dedizierte Preiswecker-App.
*   **Keepa-Widget (Reiteranzahl):** In älteren Videos (z. B. Video 10 bei 03:44 und Video 11 bei 02:23) werden 6 bis 7 Reiter (inklusive „eBay“ oder „Earn Money“) direkt im Widget-Header gelistet. Das neuere Video 27 (2026-02-13, 03:12) zeigt eine bereinigte Struktur mit 5 Hauptreitern (`Price history`, `Track product`, `Data`, `Variations`, `Settings`) und lagert „eBay“ als externen Link aus.

---

## Startseite (von oben nach unten)

### 1. idealo App (2026, Video 20)
*   **Kopfzeile / Suchfeld:** Blaue oder weiße Suchleiste mit dem Platzhalter „Ich suche...“. Am rechten Rand ist ein quadratisches Icon für den QR- und Barcode-Scanner integriert.
*   **Story-Bereich:** Horizontale Reihe kreisförmiger Icons (Social-Media-Stil) mit Titeln wie „Fit ins neue Jahr“ oder „Unsere 3 Tipps“.
*   **Zuletzt angesehen:** Sektion mit kürzlich geöffneten Artikeln (Bild, Name, Preis) und einem Link „Alle anzeigen“.
*   **Vorschläge:** Karussell mit Sektion „Vorschläge für dich“ für Alternativprodukte.
*   **Beliebte Kategorien:** Horizontale Liste mit Schnelleinstiegen (z. B. „Handys & Smartphones“).
*   **Schnäppchen-Raster:** Zweispaltige Kacheln reduzierter Artikel inklusive prozentualer Ersparnis-Badges (z. B. „-36%“).
*   **Trends:** Sektion „Aktuell im Trend“ für saisonale Produktkategorien.
*   **Reisen-Banner:** Teaser „Günstiger reisen mit idealo“ für Flüge und Hotels.
*   **Footer:** TÜV-Certified-Siegel und Qualitäts-/Nachhaltigkeits-Hinweise.

### 2. Keepa.com Web-Plattform (Video 9, 25, 39)
*   **Kopfzeile:** Keepa-Logo (links), 7 Hauptreiter (mittig), Währungs-/Länder-Flaggen-Dropdown (amazon.com/.de) und Benutzermodul (rechts).
*   **Kategorie-Navigation:** Mittige, horizontale Buttons zur Auswahl von Haupt- und Unterkategorien (z. B. „Lebensmittel“).
*   **Seitenleiste (links):** Komplexe Filter-Eingabemasken für Preisnachlässe („Price Drop Range“), Zeitintervalle und Produktzustände.
*   **Hauptbereich (rechts):** Raster („Grid“) von Produktkarten. Jede Karte zeigt ein Produktbild, Rabatt-Prozente (z. B. „50% OFF“), aktuellen Preis („Now $...“), alten Preis („Was $...“) und eine interaktive Diagramm-Vorschau bei Mouseover.

---

## Kernabläufe

### 1. Preiswecker einrichten (idealo Web/App)
*(Quelle: Video 20 bei 07:09 (Web) und 15:20 (App); Video 19 bei 00:08 (FR))*
1. Das gewünschte Produkt suchen oder aus dem Merkzettel aufrufen (1 Tipp).
2. Die Schaltfläche **„Preiswecker stellen“** unter dem Produkt anklicken/antippen (1 Tipp).
3. Es öffnet sich die Eingabemaske **„Wunschpreis“**:
    * Entweder den Zielpreis manuell im Ziffernfeld eingeben.
    * Oder eine der vorgegebenen Ersparnis-Schnellwahltasten (**-5%**, **-10%**, **-15%**) antippen (Tipps im Ablauf: 3).
4. Den optionalen Toggle-Schalter **„inkl. Versand“** aktivieren (1 Tipp).
5. Auf die blaue Bestätigungsschaltfläche (**„Wunschpreis ändern“** bzw. **„Activer“**) tippen (1 Tipp).
*   **Gesamtzahl der Tipps:** ca. 4–5 Aktionen. Ein Login ist im Gast-Modus nicht zwingend erforderlich (Video 19).

### 2. Preiswecker einrichten (Keepa-Widget)
*(Quelle: Video 27 bei 22:30; Video 11 bei 03:52; Video 37 bei 00:40)*
1. Im integrierten Widget unter dem Amazon-Produkt auf den Reiter **„Track product“** klicken (1 Tipp).
2. Gewünschten Zielpreis manuell eintragen (z. B. im Feld „Buy Box“ oder „Amazon“) oder im Dropdown ein prozentuales Rabatt-Preset (**-3%**, **-5%**, **-10%**, **-20%**) auswählen (1 Tipp).
3. Über das Dropdown-Menü **„Track for“** die Laufzeit des Alarms festlegen (z. B. „3 Monate“, „1 Jahr“) (1 Tipp).
4. (Optional) Im Freitextfeld **„Memo“** persönliche Einkaufsnotizen oder Einkaufspreise („Walmart 5.00“) hinterlegen (Video 9, 27) (1 Tipp).
5. (Optional) Kontrollkästchen **„Include shipping costs“** (Versandkosten einbeziehen) aktivieren (Video 27) (1 Tipp).
6. Auf die blaue Schaltfläche **„START TRACKING“** klicken (1 Tipp).
7. (Optional) Bei anonymer Nutzung im Pop-up auf **„Continue as Guest“** klicken (Video 11) (1 Tipp).
8. Gewünschte Benachrichtigungskanäle (E-Mail, Telegram, RSS, App-Push) via Schieberegler oder Eingabefeld aktivieren (1 Tipp).
*   **Gesamtzahl der Tipps:** ca. 5–7 Aktionen.

### 3. Wunschzettel-Optimierung für mehrere Produkte (Geizhals)
*(Quelle: Video 15 bei 00:30–03:25; Video 40 bei 05:07)*
1. Mehrere benötigte Artikel (z. B. PC-Komponenten) nacheinander aufrufen und jeweils über die Schaltfläche **„speichern“** auf der Wunschliste ablegen (ca. 5–6 Tipps).
2. Im oberen Header-Menü auf **„Wunschlisten“** klicken und die entsprechende Liste öffnen (2 Tipps).
3. Auf der Wunschlisten-Detailseite den blauen Button **„Günstigste Anbieter für alle Artikel ermitteln“** anklicken (1 Tipp).
4. Die Optimierungs-Parameter anpassen:
    * Toleranzgrenze einstellen (z. B. „Nie mehr bezahlen als [ 20 ] % über dem Bestpreis“) (1 Tipp).
    * Mindestdifferenz festlegen (z. B. „es sei denn, die Differenz beträgt weniger als [ 10 ] EUR“) (1 Tipp).
5. Erneut auf **„Günstigste Anbieter für alle Artikel ermitteln“** klicken (1 Tipp).
6. Das mathematisch optimierte Ergebnis ablesen: Die App splittet die Artikel automatisch auf 1 oder maximal 2 Händler auf und berechnet die Summe inklusive aller anfallenden Versandkosten.
*   **Gesamtzahl der Tipps:** ca. 11 Aktionen.

---

## Weitere Bildschirme

### 1. Preisverlauf-Darstellung
*   **idealo:** Zeigt einen klaren Liniengraphen (rot in Video 20, gelb auf dunklem Grund in Video 2). Am oberen Rand stehen die „Tendenz“ (z. B. „Fallend!“) und der „Aktuelle Preis“. Darunter befinden sich statistische Kennzahlen: „Durchschnittspreis“, „Tiefster Preis“ (mit Datumsangabe „vor X Tagen“) und „Höchster Preis“ (Video 19). Zeitbereiche sind filterbar (3M, 1J, Gesamt oder 1m, 3m, 6m, 1an, MAX).
*   **Keepa:** Ein interaktives, hochkomplexes Multi-Diagramm, das in drei übereinanderliegende Sektionen geteilt ist (Video 27, 29, 30):
    *   *Obere Sektion:* Farbcodierte Linien für Preistypen: **Orange Fläche** (Amazon Direktverkauf), **Lila Linie** (günstigster Dritthändler-Neupreis), **Pinke Rauten/Linie** (Gewinner der Buy Box), **Grüne Linie** (Bestseller-Rang/Sales Rank; sinkende Kurve bedeutet steigende Verkäufe).
    *   *Mittlere Sektion:* **Goldgelbe Linie** für geschätztes monatliches Verkaufsvolumen („Monthly Sold“) in gerundeten Schritten.
    *   *Untere Sektion:* **Violette/blaue Linie** für die Anzahl aktiver Händler im Angebot („New Offer Count“) sowie Kurven für Sternebewertungen und Review-Zahlen.
    *   *Steuerung:* Über eine rechte Sidebar-Legende können einzelne Datenlinien per Klick ein- und ausgeblendet werden. Zeitraumtasten (Day, Week, Month, 3 Months, Year, All) befinden sich unten rechts. Hovern/Berühren zeigt präzise Pop-ups mit historischen Tageswerten.
*   **Geizhals:** Einfache blaue Verlaufskurve auf weißem Grund. Zeiträume filterbar von 1T bis Max. Hover-Tooltip zeigt das genaue historische Datum und den Euro-Preis (Video 13, 40).

### 2. Mitteilungen (Push- & Benachrichtigungskanäle)
*   **idealo App (Push-Zentrale):** Bietet dedizierte Ein/Aus-Toggle für separate Push-Kanäle (Video 20): „Infos zum Preiswecker“, „Preisupdates (für gemerkte Artikel)“, „Merkzettel-Updates“, „Schnäppchen des Tages“, „Produktempfehlungen“, „Aktionen“. Besitzt einen System-Mitteilungs-Sicherheitsgurt: Sind Push-Mitteilungen in iOS/Android global deaktiviert, blendet die App im Preiswecker-Reiter eine blaue Warnbox mit Direktlink in die Systemeinstellungen ein.
*   **Keepa (Kanal-Vielfalt):** Unterstützt neben klassischen In-App-Pushs und E-Mails auch unkomplizierte Telegram-Messenger-Bots und RSS-Feeds. Eine Anmeldung ist für den anonymen Alarm-Empfang im Browser nicht zwingend notwendig (Video 11, 31). Blitzangebote („Lightning Deals“) können mit 24-stündiger Vorwarnzeit abonniert werden (Video 39). Ein „Alert rearm timer“ blockiert mehrfache Fehlalarme innerhalb kurzer Zeit (Video 11, 37).
*   **Geizhals:** Benachrichtigt standardmäßig passiv per E-Mail, sobald der Wunschpreis erreicht ist. Filter für Mindest-Verfügbarkeit des anbietenden Händlers (z. B. „nur sofort lieferbar“) sind direkt an den Alarm gekoppelt (Video 40).

### 3. Merkzettel & Produktvergleiche
*   **idealo:** Ermöglicht das Erstellen mehrerer benannter Unterlisten (z. B. „Küche“, „Weihnachten“) (Video 20). Aus dem Merkzettel heraus können bis zu 3 Produkte markiert und über die Funktion **„Zum Produktvergleich“** in einer tabellarischen Matrix (technische Daten, Abmessungen, Akku, Preisspannen) direkt gegenübergestellt werden.
*   **Geizhals (Sammelliste):** Die Wunschliste fungiert als datenbasiertes Kalkulationswerkzeug. Sie berechnet kontinuierlich die Summe aller enthaltenen Bestpreise und füttert den Händler-Optimierungs-Algorithmus (Video 15, 40).
*   **Keepa (Tracking-Übersicht):** Tabellarische Übersicht aller aktiv überwachten ASINs mit Mini-Preisgraphen, Zielpreis und prozentualer Differenz. Importiert auf Wunsch öffentliche Amazon-Wunschlisten (Video 11).

---

## Einstieg und Bezahlseite

### Onboarding & Cookie-Einwilligung (2026)
Beim ersten Start auf iOS (Video 1) führt die App den Nutzer durch drei rechtlich getrennte Abfrageschritte:
1.  **Cookies:** Einwilligung zum Cookie-Einsatz mit den Optionen „Ablehnen“, „Annehmen“ und „Einstellungen“.
2.  **App-Tracking:** Systemdialog zur App-Tracking-Transparenz („Erlauben“ oder „App-Tracking ablehnen“).
3.  **Mitteilungen:** Aktivierungs-Screen, der die Vorteile von Push-Nachrichten konkret auflistet ( Wunschpreis-Alarme, Rabatt-Aktionen) mit den Optionen „Mitteilungen aktivieren“ und „Nein, danke“.

### Bezahlmodelle & Preisstufen

*   **idealo:** Komplett kostenlos für Endverbraucher. Keine In-App-Käufe, Premium-Abos oder Testzeiträume (Video 1, 2, 20).
*   **Geizhals:** Komplett kostenlos für Endverbraucher. Keine Bezahlseiten (Video 40).
*   **Keepa (Freemium-Modell):**
    *   *Gratis-Grenze:* Die Installation der Browser-Erweiterung, die Anzeige einfacher Preiskurven und das Basis-Tracking von Wunschpreisen sind kostenlos.
    *   *Kostenpflichtiges Abo:* Essenzielle historische Profi-Daten (vollständiger Verlauf des Bestseller-Rangs/Sales Ranks, historische Buy-Box-Preise, Product Finder, Bestseller-Listen ab Platz 5, Live-Konkurrenz-Lagerbestände „999-Technik“) sind hinter einer Paywall gesperrt (Video 11, 25, 30, 34, 39). Es gibt keine kostenlose Testphase für Premium-Funktionen.
    *   *Widerspruch bei den Abo-Kosten:* Das neuere Video 27 (2026-02-13, 01:09) dokumentiert eine Abo-Gebühr von **29 € / Monat**. Ältere Videos nennen abweichende Preise: Video 34 und 39 (2021) listen **19 € / Monat** (bzw. 189 € / Jahr) auf; die englischsprachigen Videos 25, 30, 31 und 33 zeigen Preise um **20 bis 25 USD / Monat** und das älteste Video 28 (2020) nennt **17 USD / Monat**. Gemäß den Richtlinien gilt der neuere Wert von **29 € / Monat** aus dem Jahr 2026.
    *   *API-Preise für Entwickler (Video 34):* Einstiegstarif für 49 € / Monat (20 Tokens/Min) bis zu 4.499 € / Monat (4.000 Tokens/Min).

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Echtzeit-Scans am Point of Sale:** Der integrierte Barcode-Scanner in den mobilen Apps von idealo (Video 2, 21) und Keepa (Video 23) ermöglicht den sofortigen Online-Abgleich direkt im Ladengeschäft.
*   **Vorteilskommunikation im Onboarding:** Bei der Berechtigungsabfrage für Push-Mitteilungen nennt idealo sofort den konkreten Nutzen („Preiswecker mit Wunschpreis“), was die Zustimmungsrate nachweislich erhöht (Video 1).
*   **Smarte Shortcuts für Wunschpreise:** Vorgefertigte Prozent-Buttons (-5%, -10%, -20%) beschleunigen das Erstellen von Preisalarmen erheblich (Video 20, 35, 37, 39).
*   **Schutz vor Schein-Rabatten:** Langfristige Verlaufscharts entlarven künstlich angehobene Streichpreise – beispielsweise bei vermeintlichen Black-Friday-Deals (Video 12, 29, 36, 37).
*   **Wunschlisten-Optimierung (Geizhals):** Der Kombinations-Algorithmus verhindert unnötige Mehrfach-Versandkosten beim Kauf mehrerer unterschiedlicher Artikel (Video 15, 40).
*   **Anonyme Nutzung (Gast-Modus):** Keepa erlaubt das Anlegen von Preisüberwachungen völlig barrierefrei und ohne Registrierungszwang (Video 11, 31, 37).

### Beschwerden & Schwächen
*   **Visuelle Überforderung („Overwhelming UI“):** Keepas Standard-Charts mit unzähligen sich überschneidenden Linien, schraffierten Flächen und kleinteiligen Tabellen verwirren Gelegenheitsnutzer extrem und führen zu Fehlinterpretationen (Video 12, 25, 30, 31, 33, 34).
*   **Ungenauigkeiten im Datenbestand:** Händler können ihre exakten Lagerbestände verschleiern, was Keepas „Offers“-Statistiken teilweise ungenau macht. Auch die „Bought in past month“-Zahlen sind mit Vorsicht zu genießen (Video 26).
*   **Unzuverlässige Kanäle:** Die Web-Push-Mitteilungen im Desktop-Browser bei Keepa gelten seit Jahren als technisch instabil und fehleranfällig (Video 27).
*   **Versteckte Kernfunktionen:** Die exzellente Wunschzettel-Optimierung von Geizhals ist tief in der Menüstruktur der Desktop-Webseite vergraben und schwer zu finden (Video 15).
*   **Unvollständige Lokalisierung:** Keepas Benutzeroberfläche leidet unter einem unsauberen Sprachgemisch aus Deutsch und Englisch (Video 37).

---

## Empfehlungen für unsere App

1.  **Progressive Disclosure im Chart-Design:** Um die von Nutzern kritisierte visuelle Reizüberflutung (Keepa-Effekt) zu vermeiden, zeigt unsere App standardmäßig nur eine saubere, hochauflösende Hauptpreislinie. Zusätzliche Profi-Metriken (wie Händleranzahl oder Bestseller-Ränge) können optional über eine intuitive Wischgeste oder ein ausklappbares Menü zugeschaltet werden.
2.  **Der „Echte-Bestpreis“-Algorithmus:** Jede Preisanzeige und jeder Wunschpreis-Alarm muss standardmäßig die Versandkosten einbeziehen. Lockangebote mit extrem niedrigen Produktpreisen und überhöhten Versandkosten werden automatisch herausgefiltert, um Frustration beim Absprung zum Händler zu vermeiden.
3.  **Warenkorb-Optimierer als prominentes Core-Feature:** Wir integrieren die mächtige Wunschzettel-Berechnung von Geizhals als zentralen, leicht zugänglichen Menüpunkt direkt im Merkzettel. Nutzer können eine Einkaufsliste anlegen und mit einem Klick die günstigste Händler-Kombination (inklusive Versandkosten) für den gesamten Einkauf ermitteln lassen.
4.  **Hürdenfreier Gast-Einstieg:** Erste Preiswecker können direkt ohne Registrierung oder Account-Erstellung angelegt werden. Erst für zusätzliche Premium-Features (wie Geräte-Synchronisation oder unbegrenzte Alarme) wird ein optionaler Social-Login (Apple/Google) angeboten.
5.  **Präzise Rabatt-Shortcuts:** Bei der Eingabe des Wunschpreises bieten wir dem Nutzer interaktive Schnellwahltasten an (z. B. „-5%“, „-10%“, „Tiefstpreis der letzten 6 Monate“), um manuelle Rechenarbeit zu minimieren.
6.  **Sicherheitsgurt für Push-Berechtigungen:** Wenn der Nutzer die Push-Berechtigung im Betriebssystem entzieht, platzieren wir direkt im aktiven Preiswecker-Reiter eine unübersehbare, freundliche Warnmeldung inklusive einer Ein-Klick-Weiterleitung in die Systemeinstellungen.
7.  **Sättigungs-Warnsignal bei Preiskämpfen:** Wir nutzen die Händleranzahl-Metrik als Frühwarnsystem. Steigt die Händleranzahl für ein Produkt rasant an, warnt die App den Nutzer visuell vor einem bevorstehenden drastischen Preissturz („Achtung: Neuer Preiskampf im Gange – eventuell mit dem Kauf noch warten“).
8.  **Vollständige Lokalisierung und konsistente Begrifflichkeiten:** Alle Schaltflächen und Tooltips werden lückenlos in fehlerfreiem Deutsch bereitgestellt. Ein unschönes Sprachgemisch wird durch eine strikte Qualitätssicherung der Lokalisierungsdateien ausgeschlossen.

---

## Lücken (was kein Video zeigt)

*   **Keine Rundgänge im Sprachlern-Zweig (`Wortfang`):** Da die Websuche am 14.12.2026 im Chat „1 App-Programmierung › Sprachen lernen“ keine YouTube-Links für das Projekt „Wortfang“ liefern konnte, existieren zu diesem Zweig keinerlei Auswertungen. Gamification-Elemente wie Edelsteine, Energie-Limits, Ligen oder Lektionen-Abfolgen fehlen im bereitgestellten Material völlig.
*   **Keine realen Push-Mitteilungen auf dem Homescreen:** Kein Video zeigt eine tatsächliche, in Echtzeit auf dem Smartphone-Sperrbildschirm eingehende System-Push-Benachrichtigung in der Praxis. Diese werden stets nur in den App-Einstellungen konfiguriert oder als stilisierte Werbe-Overlays/Soundeffekte angedeutet.
*   **Keine native mobile Keepa-App im Live-Betrieb:** Die mobilen Smartphone-Apps von Keepa für iOS und Android werden in den Testberichten und Tutorials lediglich mündlich erwähnt oder als statischer Store-Link eingeblendet. Die gesamte gezeigte Keepa-Nutzung basiert ausschließlich auf der Desktop-Browser-Erweiterung.
*   **Preisverläufe für Varianten-Produkte bei idealo/Geizhals:** Es wird nicht gezeigt, wie idealo oder Geizhals die historische Preisentwicklung von Produkten mit extrem vielen Varianten (z. B. Schuhe in 10 Größen und 5 Farben) darstellen. Lediglich Keepa bietet hierfür einen eigenen, detaillierten Reiter „Variations“.
*   **Abwicklung von Rückgaben bei schnellen Preisstürzen:** Die Videos thematisieren nicht, wie die Apps verfahren, wenn ein Preis unmittelbar nach dem Kauf weiter fällt (z. B. automatisierte Rückgabe-Assistenten oder Preisgarantie-Meldungen).
