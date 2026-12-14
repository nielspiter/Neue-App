# Leitbild aus Videos: Paketlotse

Grundlage: 17 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:18 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammenfassende Leitbild-Beschreibung für das App-Projekt „Paketlotse“, basierend auf der Auswertung der vorliegenden YouTube-Videos.

**Ablage:** `docs/leitbild/videos/Paketlotse/`

---

## Kurzurteil
Die Videoanalysen zeigen einen Markt, der von hochgradig minimalistischen Benutzeroberflächen ohne klassische untere Reiterleisten dominiert wird, wobei Apps wie *Parcel* und *Deliveries* als funktionale Vorbilder dienen. Der Erfassungsprozess wird durch automatische Zwischenablagen-Erkennung, System-Share-Sheets und direkte E-Mail- oder Amazon-Konto-Integrationen optimiert, um dem Nutzer manuelle Tipparbeit fast vollständig zu ersparen. Zur Monetarisierung setzen die erfolgreichsten Lösungen auf ein faires Freemium-Modell, das Gelegenheitsnutzer werbefrei bis zu einer strikten Paketgrenze tracken lässt und Push-Benachrichtigungen sowie unbegrenztes Tracking an ein günstiges Jahresabonnement koppelt.

---

## Menüleiste

Die führenden mobilen Apps (*Parcel*, *Deliveries*) verzichten auf eine klassische untere Menüleiste (Tab-Bar) und setzen stattdessen auf eine kompakte Kopfzeile. Web-Dashboards (*17TRACK*) hingegen nutzen klassische tabellarische Filterleisten.

| App / Video-Nr. | Position | Name original | Name deutsch (Übersetzung) | Inhalt / Funktion | Quelle |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Parcel** (V5, V6, V7, V10, V19) | Oben | Settings / "SENDUNGEN" / "Deliveries" / `+` / `...` | Einstellungen / "Sendungen" / "Lieferungen" / Hinzufügen / Optionen | Zahnrad (Einstellungen/Filter) links, Titel in der Mitte, Plus-Symbol und Optionen/Filter rechts. | Video 5 (02:30), Video 6 (00:54), Video 7 (03:38), Video 10 (00:21), Video 19 (00:48) |
| **Deliveries** (V7, V11, V12, V15) | Oben | Search / "Deliveries" / Settings / `+` | Suche / "Lieferungen" / Einstellungen / Hinzufügen | Lupe für Suche (links), Titel (Mitte), Zahnrad für Einstellungen (rechts), Plus-Zeichen (ganz rechts). *Hinweis: Ältere Versionen hatten die Lupe ganz rechts (V12).* | Video 7 (01:39), Video 11 (02:01), Video 12 (02:57), Video 15 (01:12) |
| **Deliveries** Mac (V11, V12) | Oben links | All / Archived / Active | Alle / Archiviert / Aktiv | Filter-Reiter für die Sendungsliste am Desktop. | Video 11 (04:29), Video 12 (04:41) |
| **Deliveries Package Tracker** (V8) | Seitlich (Hamburger-Menü) | By status (Active, Completed) / By provider / Sync website / Settings / About | Nach Status (Aktiv, Abgeschlossen) / Nach Anbieter / Website synchronisieren / Einstellungen / Über | Vollständiges Navigationsmenü, das von links hineinwischt. | Video 8 (01:21) |
| **17TRACK** Web-Dashboard (V14) | Oben rechts | Overview / Parcel Tracking / Archived / Upgrade account / Deals / Settings / English | Übersicht / Paket-Verfolgung / Archiviert / Konto upgraden / Angebote / Einstellungen / Englisch | Hauptnavigation des angemeldeten Benutzerkontos im Browser. | Video 14 (00:07) |
| **17TRACK** Status-Filter (V14) | Mitte (über Liste) | `+` Track / All status / In transit / Pick up / Undelivered / Delivered / Alert / Expired | + Verfolgen / Alle Status / Unterwegs / Abholbereit / Nicht zugestellt / Zugestellt / Warnung / Abgelaufen | Horizontale Reiter-Filterleiste zur schnellen Statusfilterung. | Video 14 (00:23) |
| **Post App** (V16) | Unten | Start / Standorte / Menü | Start / Standorte / Menü | 3 Reiter: Startseite (Haus-Symbol), Standorte (Karten-Pin), Menü (Drei-Striche-Symbol). | Video 16 (00:01) |
| **myDPD-App** (V17) | Oben & Mitte | Hamburger-Menü / dpd / Profil / Suche / "Empfangen" / "Versenden" | Hamburger-Menü / DPD / Profil / Suche / "Empfangen" / "Versenden" | Kopfzeile mit Menü/Profil/Suche; mittige Reiter trennen eingehende von ausgehenden Paketen. | Video 17 (00:05) |
| **AfterShip** (V18) | Unten | Shipments (Icon) / `+` (orange) / My Account (Icon) | Sendungen / Hinzufügen / Mein Konto | 2 Hauptreiter am Rand, in der Mitte liegt der prominente, hervorstehende Hinzufügen-Knopf. | Video 18 (00:45) |

---

## Startseite (von oben nach unten)

Die Startseiten der Apps folgen einer klaren Hierarchie:

1.  **Header- & Navigationsbereich:**
    *   **Parcel & Deliveries:** Sehr flach gehalten. Enthält nur Steuerungs-Icons (Zahnrad, Lupe, Plus) und den zentrierten App-Namen.
    *   **Post App (Österreichische Post):** Kombiniert ein Marken-Header mit einem Begrüßungs-Hintergrundbild ("Guten Tag, Maxi Muster"), das sich abends in einen Dark-Mode-Gruß ("Guten Abend...") ändert (Video 16, 00:01/00:13).
    *   **myDPD-App:** Fokussiert das obere Drittel komplett auf die Suchmaske "Wo ist mein Paket?" inklusive Barcode-Scanner-Icon im Eingabefeld (Video 17, 00:05).
    *   **17TRACK (Web):** Ein einzelnes, massives Freitextfeld zur Eingabe von bis zu 40 Sendungsnummern (eine pro Zeile) dominiert die Startseite (Video 13, 00:00).
2.  **Kontextuelle Hinweiskarten (direkt unter dem Header):**
    *   *Post App:* Zeigt dynamische Aktionskarten wie „Sendung in der Zwischenablage gefunden“ mit Schnellsuche-Button oder „Ihr Paket ist da! 1 Sendung liegt zur Abholung bereit“ mit direktem Abholschein-Link (Video 16, 00:01/00:13).
3.  **Filter- & Sortierleiste:**
    *   *AfterShip:* Bietet direkt unter dem Titel die Schnellfilter-Tabs "All", "Shipping", "To be shipped" und "Delivered" (Video 18, 00:45).
    *   *myDPD-App:* Trennt die Liste direkt unter der Suche in die Reiter „Empfangen“ und „Versenden“ (Video 17, 00:05).
4.  **Sendungsliste / Zeilenaufbau (Was steht in jeder Zeile?):**
    *   **Deliveries:** Verwendet auffällige, farbcodierte Kacheln basierend auf der Markenfarbe des Zustellers (Braun für UPS, Blau für USPS, Violett für FedEx, Gelb für Amazon). Ein Kreis-Badge links zeigt entweder die verbleibenden Tage ("2 Days") oder ein weißes Häkchen für gelieferte Pakete. Daneben stehen Artikelname, detaillierter Zwischenstatus, voraussichtliches Lieferdatum und der Paketdienst (Video 11, Video 15).
    *   **Parcel:** Ähnlich minimalistisch. Links ein Kreis mit verbleibender Tageszahl (z. B. "2") oder ein orangefarbenes/blaues Häkchen bei erfolgter Zustellung. Rechts daneben stehen in Fettschrift der Paketname (z. B. "Dell U2723QE"), darunter der Statusort und das Lieferdatum (Video 10, Video 19).
    *   **AfterShip:** Gliedert die Liste strikt in die Sektionen „Shipping“ (mit blauem Kreis-Symbol) und „Delivered“ (mit grünem Kreis-Symbol und Haken) (Video 18, 00:45).
5.  **Fußzeile / Statusbar:**
    *   *Deliveries / AfterShip:* Zeigt Synchronisations- und Aktualisierungs-Status an (z.B. "Synchronisiere mit iCloud..." oder "Vor einem Moment aktualisiert") (Video 15, 01:12; Video 18, 00:45).

---

## Kernabläufe

### 1. Manueller Hinzufüge-Ablauf in *Parcel* (ca. 3–5 Tipps)
1. Tipp auf das „+“-Symbol in der Kopfzeile oben rechts (1 Tipp) [Video 10, 00:21].
2. Die App liest optional im Hintergrund die Zwischenablage aus („Einsetzen erlauben“-Abfrage) und fügt die Nummer automatisch in das Feld „Number“ ein [Video 6, 00:56] (*spart Tastatureingabe*). Alternativ manuelle Eingabe oder Barcode-Scanner-Knopf über der Tastatur drücken (1 Tipp) [Video 5, 12:09].
3. Der Paketdienst („Carrier“) wird anhand des Nummernformats automatisch erkannt (z. B. FedEx/DHL) [Video 10, 00:22] (*0 Tipps*). Bei manuellem Wechsel Tipp auf „Carrier“ und Auswahl aus über 100 Anbietern (1 Tipp) [Video 5, 11:39].
4. In das Feld „Description“ tippen und den Namen eingeben (1 Tipp + Texteingabe) [Video 10, 00:24].
5. Tipp oben rechts auf „Done“ / „Fertig“ (1 Tipp) [Video 10, 00:24].

### 2. Manueller Hinzufüge-Ablauf in *Deliveries* via Clipboard (ca. 5–9 Tipps)
1. Tipp auf das „+“-Symbol oben rechts (1 Tipp) [Video 15, 01:12].
2. Unter dem Bereich „FROM YOUR CLIPBOARD“ wird die automatisch erkannte Sendungsnummer vorgeschlagen. Tipp auf diesen Vorschlag (1 Tipp) [Video 15, 01:14].
3. Der erkannte Paketdienst (z. B. „From: UPS“) wird automatisch eingesetzt [Video 15, 01:15] (*0 Tipps*).
4. Tipp in das Feld „Item Name“ und Texteingabe des gewünschten Namens (z. B. „Coffee“) (~6 Tastatur-Tipps) [Video 15, 01:16].
5. Tipp oben rechts auf „Save“ (1 Tipp) [Video 15, 01:18].

### 3. Hinzufügen über Safari-Share-Sheet in *Deliveries* (ca. 12 Tipps)
1. Auf einer Händler-Webseite (z. B. Amazon/UPS) im Safari-Browser auf das iOS-Teilen-Symbol tippen (1 Tipp) [Video 15, 02:08].
2. Im Teilen-Menü die Option „Add to Deliveries“ auswählen (1 Tipp) [Video 15, 02:09].
3. Die App extrahiert die Tracking-ID und schlägt den passenden Dienst vor. Tipp auf den Vorschlag unter „BEST GUESSES“ (1 Tipp) [Video 15, 02:10].
4. In das Feld „Item Name“ tippen und Namen eingeben (z. B. „AirPods“) (~8 Tastatur-Tipps) [Video 15, 02:14].
5. Tipp auf „Save“ oben rechts (1 Tipp) [Video 15, 02:21].

### 4. Hinzufügen via Android-System-Teilen in *Deliveries Package Tracker* (7 Tipps)
1. Tracking-Nummer in einer beliebigen App markieren und auf „Share“ (Teilen) tippen (2 Tipps) [Video 8, 04:48].
2. Die App „Deliveries“ aus dem System-Teilen-Menü wählen (1 Tipp) [Video 8, 04:49].
3. Im sich öffnenden Fenster „New delivery“ das Feld „Provider“ (steht auf „Unknown“) anklicken (1 Tipp) [Video 8, 04:51].
4. Aus der Anbieter-Liste den passenden Dienst (z. B. „FedEx“) wählen (1 Tipp) [Video 8, 04:55].
5. In das Feld „Delivery name“ tippen und Namen eingeben (1 Tipp + Tastatureingabe) [Video 8, 04:58].
6. Oben rechts auf „SAVE“ tippen (1 Tipp) [Video 8, 05:00].

---

## Weitere Bildschirme

### Sendungs-Detail
*   **Zeitleiste / Verlauf:** Alle Apps zeigen eine chronologische Historie der Stationen (Datum, Uhrzeit, Ereignistext, Ort). *Parcel* bietet am Ende der Liste einen Button „View Full History“ [Video 10, 00:22]. *AfterShip* nutzt dafür die Schaltfläche „SEE ALL UPDATES“ [Video 18, 01:14].
*   **Karte:**
    *   *Deliveries* zeigt eine animierte Weltkarte mit der Flug-/Transitlinie zwischen Start- und Zielort im oberen Drittel [Video 12, 02:39; Video 15, 01:21].
    *   *Parcel* bettet eine Vorschau-Karte unter den Statusmeldungen ein [Video 10, 00:22], die sich durch Tippen auf „Find on map“ in eine Vollbild-Karte mit Wegpunkten und Transit-Routen vergrößern lässt [Video 10, 00:25; Video 19, 00:58].
    *   *AfterShip* bindet eine interaktive Straßenkarte (Google Maps) direkt oben im Detailbildschirm ein [Video 18, 01:14].
*   **Teilen-Funktion:** Bei *AfterShip* [Video 18, 01:14] und der *Post App* [Video 16, 00:04] liegt ein direktes Teilen-Symbol in der Kopfzeile. Bei *Parcel* ist diese Funktion im 3-Punkte-Optionenmenü (`...`) versteckt [Video 19, 00:58].
*   **Löschen-Funktion:** In *Parcel* löscht man Sendungen durch Wischen nach links direkt in der Hauptliste [Video 7, 04:17] oder über den roten Button „Delete Delivery“ im 3-Punkte-Detailmenü [Video 19, 00:58]. Die *Post App* bietet ein Mülleimer-Symbol in der Detail-Kopfzeile [Video 16, 00:04].
*   **Archivieren:**
    *   *Deliveries* besitzt einen dedizierten „Archive“-Button direkt unten in der Detailansicht [Video 12, 01:09] sowie eine Option „Automatisch archivieren“ nach 90 Tagen [Video 15, 01:49].
    *   *Post App / AfterShip / myDPD:* Bieten keine Archivierungs-Aktion in den gezeigten Details.
    *   *Parcel:* **Besitzt keine Archiv-Funktion** (Kritikpunkt in Video 7 und 19). Erledigte Sendungen können nur gelöscht werden. *(Widerspruch zu Video 6: Video 6 zeigt in den iOS-Einstellungen einen Schalter „Automatisch archivieren“ [Video 6, 01:37]. Die anderen Videos belegen jedoch, dass es in Parcel keinen separaten, manuell befüllbaren Archivordner gibt und gelöschte Sendungen unwiderruflich verloren gehen).*

### Mitteilungen (Wann, gratis oder Premium?)
*   **Auslöser:** Automatische Benachrichtigung auf das Smartphone oder Wearables bei jeder Statusänderung (z. B. Paket sortiert, in Zustellung, zugestellt, verzögert) [Video 8, 00:22; Video 12, 00:28; Video 19, 00:43].
*   **Kostenregelung:**
    *   *Parcel:* Push-Benachrichtigungen sind eine **reine Premium-Funktion** und erfordern ein kostenpflichtiges Abonnement [Video 5, 14:55; Video 6, 01:13; Video 10, 00:16; Video 19, 00:38].
    *   *Deliveries:* Mitteilungen sind in der kostenpflichtigen App integriert [Video 12, 04:06].
    *   *AfterShip / Deliveries Package Tracker (Oliver Reiss):* Push-Mitteilungen sind in der App generell enthalten und werden als kostenfrei beschrieben [Video 8, 00:22; Video 18, 01:49].

### Archiv (Aufbau und Funktionen)
*   *Deliveries:* Getrennte Ansicht. Auf dem Mac existiert ein eigener Reiter „Archived“ [Video 12, 04:41], unter iOS wird das Archiv über die Suchfunktion aufgerufen [Video 7, 02:56]. Das Archiv verfügt über eine voll funktionsfähige Volltextsuche und visualisiert alte Routen auf der Karte [Video 11, 04:29-04:45].
*   *17TRACK:* Das Web-Dashboard listet archivierte Sendungen in einer eigenen Registerkarte „Archived“ [Video 14, 00:07].
*   *Deliveries Package Tracker (Oliver Reiss):* Archivierte Sendungen liegen im Seitenmenü unter „Completed“ [Video 8, 02:07].

### Einstellungen / Profil / Konto
*   **Anmeldung & Konten-Integration:**
    *   *Parcel:* Unterstützt „Anmelden mit Apple“ und geräteübergreifende Synchronisation via iCloud [Video 5, 13:40; Video 10, 00:29].
    *   *Deliveries:* Synchronisiert über iCloud oder den hauseigenen Dienst „Junecloud“ [Video 15, 01:49]. Bietet die direkte Verknüpfung von Amazon- und Apple-Konten zur automatischen Bestellabfrage [Video 12, 01:57].
    *   *AfterShip:* Bietet die Integration von Gmail- und Outlook-Konten, um Bestätigungs-E-Mails im Hintergrund vollautomatisch nach Sendungsnummern zu scannen [Video 18, 01:30].
    *   *Deliveries Package Tracker (Oliver Reiss):* Ermöglicht die Verknüpfung mit Google-Konten sowie eBay- und Amazon-Accounts [Video 8, 03:05].
*   **Zusätzliche Optionen in den Einstellungen:**
    *   *Systemintegration:* Kalender-Abonnement. *Deliveries* trägt Liefertermine in einen vom Nutzer ausgewählten Kalender (z. B. Familienkalender) ein [Video 15, 01:50]. *Parcel* erstellt stattdessen einen separaten, eigenen lokalen Kalender in iOS [Video 5, 18:21].
    *   *Design & Personalisierung:* *Deliveries* und *Parcel* bieten die Auswahl alternativer App-Icons (Parcel bietet 10 verschiedene Icons) [Video 7, 05:25; Video 15, 01:49]. *AfterShip* und *Oliver Reiss' Deliveries* bieten verschiedene App-Themes (z. B. OLED-Schwarz) [Video 8, 03:20].

---

## Einstieg und Bezahlseite

### Einstieg / Onboarding
*   *Parcel* zeigt beim ersten Öffnen eine Willkommensseite („Welcome to Parcel“) mit einer Übersicht der Kernfunktionen (weltweite Zusteller, Barcode-Scanner, Karte, Premium-Hinweis) und einem direkten Button „Start Using Parcel“ [Video 10, 00:16].
*   Ein mehrstufiger, interaktiver Onboarding-Fragebogen wird von **keiner** der gezeigten Apps genutzt; alle starten nach der Begrüßung direkt in der Sendungsliste.

### Kaufmodell, Preise & Limits

*   **Parcel (Monetarisierung via Freemium/Abo):**
    *   *Wann erscheint die Paywall:* Beim Aktivieren der Push-Benachrichtigungen oder bei Auswahl von "Premium subscription" in den Einstellungen [Video 5, 14:55].
    *   *Gratis-Grenze:* Nutzer können eine begrenzte Anzahl an Sendungen kostenlos verfolgen – das Limit liegt bei **maximal 3 aktiven Paketen gleichzeitig** [Video 10, 01:12; Video 19, 00:27]. Keine Push-Mitteilungen in der Gratis-Version.
    *   *Premium-Stufe:* Schaltet unbegrenztes Tracking und Echtzeit-Push-Benachrichtigungen frei [Video 10, 01:14; Video 19, 00:38].
    *   *Preise & Währungen (Widerspruch in den Videos):*
        *   Video 5 (US-Fokus): **$4.99 / Jahr** [Video 5, 15:07].
        *   Video 6 (Deutschland-Fokus, ältere Fassung): **4,99 € / Jahr** [Video 6, 02:53].
        *   Video 19 (Frankreich-Fokus, neuere Fassung von 2025): **4,49 € / Jahr** [Video 19, 00:26].
        *   *Abwägung:* Da die neuere Fassung gilt (Video 19), betragen die aktuellen europäischen Premium-Gebühren **4,49 € pro Jahr**.
    *   *Testzeit:* Nicht im Video erwähnt.
*   **Deliveries (Kauf-App / Paywall im Store):**
    *   Die App setzt auf einen einmaligen Kaufpreis direkt im App Store vor dem Download (mündlich beziffert auf „einige Dollar / Rupien“, ca. 2–3 USD) [Video 12, 04:06]. Keine In-App-Käufe oder Abos.
*   **17TRACK (Kontingent-Modell):**
    *   Das kostenlose Benutzerkonto („Free member“) erlaubt ein festes Limit von maximal **40 registrierten Sendungsnummern** gleichzeitig („TRACKING NUMBER 0 / 40“) [Video 14, 00:07]. Ein Upgrade-Button existiert, konkrete Abo-Preise werden jedoch nicht gezeigt.
*   **Deliveries Package Tracker - Oliver Reiss (Werbefinanziert):**
    *   Die Gratis-Version ist voll funktionsfähig, schaltet jedoch gelegentliche Pop-up-Werbebanner auf der Startseite [Video 8, 04:09]. Eine Pro-Version entfernt die Werbung.

---

## Stärken und Beschwerden laut Videos

### Stärken
*   **Tipp-Minimierung (Clipboard-Erkennung):** Das automatische Auslesen der Zwischenablage beim App-Start spart lästiges Copy-Paste und wird extrem positiv bewertet (*Parcel*, *Post App*, *Deliveries*) [Video 15, Video 16].
*   **E-Mail- und Account-Verknüpfung:** Der automatische Import von Bestellungen via Gmail, Outlook oder Amazon wird als herausragendes Komfort-Feature für Vielbesteller gelobt (*AfterShip*, *Parcel*) [Video 18, 01:30; Video 19, 00:13].
*   **Visuelle Marken-Farbcodes:** Die farbliche Hinterlegung der Listenelemente anhand der Corporate-Identity-Farben des Paketdienstes ermöglicht sofortiges Erfassen der Zusteller auf einen Blick (*Deliveries*) [Video 7, V11].
*   **Digitaler Abholschein:** Die Integration von Abholscheinen inklusive direkt an Terminals scanbaren Barcodes und PIN-Codes macht gelbe Papierzettel überflüssig (*Post App*) [Video 16, 00:13].
*   **Inline-Bearbeitung:** Die Möglichkeit, Memos oder Paket-Beschreibungen direkt in der Listenansicht einzugeben, ohne Untermenüs zu öffnen, erhöht die Bediengeschwindigkeit (*17TRACK*) [Video 14, 00:46].

### Beschwerden & Schwächen
*   **Fehlendes Archiv in *Parcel*:** Dass erledigte Sendungen in Parcel nur dauerhaft gelöscht werden können und dadurch jegliche Historie verloren geht, wird massiv kritisiert [Video 7, 04:16; Video 19].
*   **Harte Bezahlschranken:** Die Einschränkung, dass Push-Benachrichtigungen und unbegrenzte Sendungen nur im kostenpflichtigen Abonnement verfügbar sind, stößt bei Gratis-Nutzern auf Unmut (*Parcel*) [Video 10, 01:09].
*   **Ungenaue Update-Zeiten:** Im direkten Vergleich zu den Webseiten der Transportdienste aktualisieren die Apps den Status teilweise mit spürbarer Verzögerung (*pkge*, *Parcel*) [Video 2, 00:53; Video 10, 01:25].
*   **Verwirrende Fehlermeldungen bei neuen Nummern:** Frisch generierte Trackingnummern, die vom Postdienstleister noch nicht im System verarbeitet wurden, führen in der App sofort zu verwirrenden Fehlermeldungen („The Postal Service could not locate...“) [Video 11, 03:55].
*   **Unvorteilhafte Kalender-Integration:** Die Erstellung eines separaten, isolierten lokalen Kalenders anstatt des Exports in vorhandene Familien- oder Arbeitskalender wird bemängelt (*Parcel*) [Video 5, 18:21].

---

## Empfehlungen für unsere App

1.  **Kontextueller Ein-Klick-Clipboard-Trigger:** Implementierung einer prominenten, temporären Hinweiskarte auf dem Homescreen, sobald eine gültige Sendungsnummer im Clipboard erkannt wird („Sendung in der Zwischenablage gefunden. Jetzt suchen?“). Dies reduziert den Suchprozess auf genau einen Tipp.
2.  **Verbindung mit Händler- und Mail-Schnittstellen (E-Mail-Sync):** Integration einer optionalen Anbindung für Gmail-, Outlook- und Amazon-Schnittstellen. Tracking-IDs werden dadurch vollautomatisch aus digitalen Rechnungen und Versandbestätigungen importiert – ganz ohne manuelles Zutun.
3.  **Farbcodierte Paket-Kacheln:** Jedes Paket in der Hauptliste sollte eine farbliche Umrandung oder Kachel passend zum Corporate-Design des Logistikers erhalten (z. B. Gelb für DHL, Rot für DPD, Orange für GLS), um dem Nutzer sofortige Orientierung beim vertikalen Scrollen zu bieten.
4.  **Tages-Countdown als primärer Status-Indikator:** Fokus auf ein extrem klares, optisches Zeitelement links in der Paketzeile (z. B. ein farbiges Badge mit einer großen „2“ für verbleibende Tage, das sich am Tag der Zustellung in einen LKW und bei Ablieferung in ein grünes Häkchen verwandelt).
5.  **Inline-Notizen direkt in der Liste:** Nutzer sollten Paketnamen oder Notizen direkt in der Hauptliste über ein kleines Stift-Symbol oder langes Drücken umbenennen können, ohne gezwungen zu sein, das Detailfenster zu öffnen.
6.  **Zweistufiges Archivsystem mit intelligenter Volltextsuche:** Gelieferte Pakete werden standardmäßig nach der Zustellung automatisch archiviert (einstellbar, z. B. nach 7 Tagen). Ein separater Archiv-Reiter ermöglicht es dem Nutzer, alte Sendungsverläufe zu durchsuchen und bei Bedarf auf einer Verlaufskarte zu betrachten.
7.  **Smarte Kalender-Synchronisation in Bestands-Kalender:** Unser Kalender-Export darf keinen isolierten Eigenkalender erstellen, sondern muss Termine direkt in einen vom Nutzer aktiv gewählten Systemkalender (z. B. geteilter Familien- oder iCloud-Kalender) einspeisen.
8.  **Verschleierungsschutz bei neuen IDs:** Wenn ein Nutzer eine brandneue Sendungsnummer eingibt, die der Paketdienst noch nicht im System führt, darf die App keine Fehlermeldung ausgeben. Stattdessen sollte eine beruhigende Statusmeldung erscheinen („Nummer registriert – Warte auf Erst-Erfassung durch den Zusteller“).
9.  **Integriertes Scan-Center über der Tastatur:** Direkt über der Standardtastatur wird ein permanentes Menü platziert, das neben dem normalen Tippen den direkten Zugriff auf den Barcode-Kamera-Scanner sowie einen OCR-Textscanner bietet.

---

## Lücken

Die folgenden Aspekte des Auftrags werden in keinem der ausgewerteten Videos visuell oder inhaltlich detailliert gezeigt:

*   **Mehrstufige Onboarding-Fragebögen:** Kein Video demonstriert einen Ersteinrichtungs-Fragebogen oder Onboarding-Assistenten, mit dem Präferenzen des Nutzers abgefragt werden.
*   **Registrierungsprozess:** Der genaue Ablauf einer Neuregistrierung oder Kontoerstellung (z. B. per E-Mail/Passwort) in einer mobilen App wird nicht vorgeführt (es wird stets nur der bereits eingeloggte Zustand oder „Mit Apple anmelden“ gezeigt).
*   **Live-Ansicht der Paywall / Bezahlseite:** Kein Video zeigt den tatsächlichen In-App-Kauf-Bildschirm (die Paywall-Seite) mit den konkreten grafischen Preisstufen, Bedingungen und rechtlichen Hinweisen im Detail.
*   **Abholoptionen und Rückgaben im Detail:** Obwohl das Fehlen von Rückgabe- und Abhol-Optionen in Video 2 bemängelt wird, zeigt kein Video, wie ein solcher Workflow innerhalb einer App abgewickelt werden könnte.
*   **Verhalten bei Offline-Zustand:** Keines der Videos thematisiert oder demonstriert, wie die Apps reagieren oder welche Daten sichtbar bleiben, wenn keine aktive Internetverbindung besteht.
