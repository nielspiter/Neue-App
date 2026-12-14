# Leitbild aus Videos: Handfest

Grundlage: 6 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:54 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil (3 Sätze)

Das analysierte Anwendungskonzept von Invoice Simple basiert auf einer Formular- und Dashboard-Struktur für Web und Mobile, die eine schnelle Rechnungs- und Angebotserstellung im Live-Layout ermöglicht.
Während die Bedienung durch WYSIWYG-Editoren, direkte Vorschaufunktionen und flexible Stammdatenintegration im Workflow überzeugt, zeigen neuere Fassungen deutliche Änderungen in der Menüstruktur sowie strittige Einschränkungen bei Gratis-Kontingenten und Abo-Obergrenzen.
Aus der Gegenüberstellung der Video-Auswertungen ergeben sich klare Hinweise für ein transparentes Preismodell, eine plattformübergreifend konsistente Nutzerführung und den Verzicht auf aggressive Export-Paywalls.

---

## Menüleiste

Die Videos zeigen Unterschiede zwischen Desktop-Web- und Mobile-Oberflächen sowie zwischen älteren und neueren Software-Ständen.
* **Web-App-Widerspruch:** In älteren App-Fassungen (Video 1 [00:47], Video 5 [05:53]) besteht das Hauptmenü aus 6 bis 8 festen Reitern (`Invoices`, `Estimates`, `Clients`, `Items`, `[Payments]`, `Reports`, `Settings`). In der neueren Web-Fassung (Video 2 [07:01]) wurden die Reiter auf 5 reduziert (`Invoices`, `Estimates`, `Expenses`, `Reports`, `More`), während `Settings` in den rechten Kopfbereich verlegt wurde.
* **Mobile-App-Widerspruch:** Die ältere iOS-Fassung (Video 6 [00:01], Stand 2017) nutzt eine Aufteilung in eine untere Hauptleiste (`Projects`, `Clients`, `My Items`, `Settings`) und obere Status-Reiter (`Estimates`, `Invoices`, `Paid`). Die neuste Android-Fassung (Video 4 [00:08], Stand 2025) nutzt eine 6-teilige untere Hauptleiste (`Invoices`, `Estimates`, `Expenses`, `Clients`, `Items`, `Settings`).

Gemäß Vorgabe gilt für die Leitbild-Beschreibung die neuere Fassung (Web: Video 2; Mobile: Video 4).

### Neuere Web-Hauptmenüleiste (Video 2 [07:01])

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Invoices | Rechnungen | Rechnungsübersicht, Statusfilter und Tabellenliste | Video 2 |
| 2 | Estimates | Angebote | Übersicht ersteller Angebote und Kostenvoranschläge | Video 2 |
| 3 | Expenses | Ausgaben | Erfassung und Auflistung von Geschäftsausgaben | Video 2 |
| 4 | Reports | Berichte | Geschäftsberichte und Einnahmenauswertungen | Video 2 |
| 5 | More | Mehr | Dropdown-Menü für weitere Unterpunkte | Video 2 |
| (Kopf rechts) | Settings | Einstellungen | App-Konfiguration, Vorlagen und Unternehmensdaten | Video 2 |
| (Kopf rechts) | Logout | Abmelden | Abmelden aus dem Benutzerkonto | Video 2 |
| (Kopf rechts) | Upgrade Now | Jetzt upgraden | Auffälliger Button zur Abo-Erweiterung | Video 2 |

### Neuere Mobile-Hauptmenüleiste (Video 4 [00:08])

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Invoices (INV) | Rechnungen | Liste und Erstellung von Rechnungen | Video 4 |
| 2 | Estimates (EST) | Angebote | Liste und Erstellung von Angeboten | Video 4 |
| 3 | Expenses | Ausgaben | Beleg-Scan und Ausgaben-Tracker | Video 4 |
| 4 | Clients | Kunden | Verwaltung der Kundenkontakte | Video 4 |
| 5 | Items | Artikel | Produkt- und Dienstleistungskatalog | Video 4 |
| 6 | Settings (...) | Einstellungen | App-, Steuer-, Vorlagen- und Exportoptionen | Video 4 |

---

## Startseite (von oben nach unten)

Die Startseite (Haupt-Dashboard im Reiter „Rechnungen“) gliedert sich vertikal wie folgt:

1. **Kopfbereich & System-Banner:**
   * **Web:** Schwarze/dunkle Navigationsleiste mit Logo, Hauptreitern, Profilnamen, Abmelde-Knopf und dem farblich hervorgehobenen Button „Upgrade Now“ (Video 1 [00:47], Video 2 [07:01], Video 5 [05:53]).
   * **Mobile:** Oberer Hinweis-Banner zum Testkontingent („You can create 2 free documents. Subscribe to create and send more“, Video 4 [00:08]).
2. **Aktions- & Filterzeile:**
   * **Filter-Reiter:** 
     * Web: „All Invoices“ (*Alle Rechnungen*), „Outstanding“ (*Offen*), „Paid“ (*Bezahlt*) (Video 1 [00:47], Video 2 [07:01], Video 5 [04:07]).
     * Mobile: „ALL“, „OUTSTANDING“, „PAID“ (Video 4 [00:08]).
   * **Suchfeld:** Suchmaske „Search by Client Name“ (Video 1 [00:47], Video 2 [07:01], Video 5 [04:07]).
   * **Haupt-Button:** Button „New Invoice“ / „+“ zur Neuerstellung (Video 2 [07:01], Video 4 [00:23], Video 5 [04:07], Video 6 [00:02]).
3. **Haupt-Rechnungsliste:**
   * **Leerzustand:** Anzeige von Vorlagen-Hinweisen („Your invoices will show up here...“, Video 4 [00:08]).
   * **Gefüllter Zustand:** 
     * **Web-Tabelle:** Spalten „Invoice“ (*Rechnungsnummer*), „Client“ (*Kunde*), „Date“ (*Datum*), „Balance Due“ (*Fälliger Betrag*) bzw. „Total“ (*Gesamtsumme*) (Video 1 [00:47], Video 2 [07:02], Video 5 [04:07]).
     * **Zeilen-Aktionen:** Drei-Punkte-Menü am Zeilenende mit den Aktionen „Mark Paid“, „View History“, „Get Link“, „Email“, „Print“, „Delete“ (Video 2 [07:04]).
     * **Mobile-Liste:** Gruppierung nach Kalenderjahren mit Summenanzeige im Header (z. B. „2025“ mit „$500.00“, Video 4 [01:17] oder „2017“ mit „$23,591.94“, Video 6 [00:01]). Listeneinträge zeigen Kundenname, Rechnungsnummer, Fälligkeit und Betrag.
4. **Fußbereich / Summenanzeige:**
   * Am Ende der Liste wird der Gesamtsummen-Betrag ausgewiesen (z. B. „Balance Due $450.00“, Video 1 [07:15], Video 5 [04:07]).

---

## Kernabläufe

### Ablauf 1: Standard-Rechnungserstellung (Plus → Kunde → Position → Rabatt/Steuer → Unterschrift/Foto → Vorschau → Senden)

Der Ablauf umfasst 10 nummerierte Hauptschritte und beinhaltet je nach Video-Fassung 3 bis 9 Klicks/Tipps:

1. **Erstellung starten:** Klick auf das Plus-Symbol `+` bzw. „New Invoice“ / „add your first invoice“ (Video 1 [01:48], Video 2 [07:01], Video 4 [00:23], Video 6 [00:02]).
2. **Kopfdaten & Absender:** Eingabe/Prüfung des Dokumententitels („Invoice 1“ / „DD Invoice# 0001“) sowie der Absenderdaten im Feld „From“ (Name, E-Mail, Adresse, Telefon, Business Number / Steuernummer) (Video 1 [02:21], Video 2 [01:58], Video 5 [01:28]). *(Tipp 1: Absender-Kürzel/Logos erhöhen die Wiedererkennung, Video 1 [02:13], Video 2 [02:04]).*
3. **Kunde festlegen:** Tippen auf „To“ / „Bill To“. Auswahl eines gespeicherten Kunden oder Neueingabe. Auf Mobilgeräten Option „Import from contacts“ (Video 1 [02:30], Video 2 [02:39], Video 4 [00:27], Video 5 [01:48]). *(Tipp 2: Gespeicherte Kunden sparen Zeit beim Ausfüllen, Video 1 [02:35]).*
4. **Rechnungsdetails:** Eingabe von Rechnungsnummer („Number“), Ausstellungsdatum („Date“) und Zahlungsziel („Terms“, z. B. „Due On Receipt“, „7 Days“) (Video 1 [02:41], Video 2 [03:04], Video 5 [02:18]).
5. **Positionen hinzufügen:** Eingabe unter „DESCRIPTION“, Einzelpreis („RATE“ / „Unit Cost“), Menge („QTY“) und Einheit („Unit“). Hinzufügen weiterer Zeilen über `+`. Auf Mobilgeräten Schalter „Save to 'My Items'“ (Video 1 [03:03], Video 2 [03:27], Video 4 [00:35], Video 5 [02:29], Video 6 [00:05]).
6. **Rabatt & Steuer konfigurieren:** Einstellung in der Seitenleiste/Formular:
   * **Steuer („TAX“):** Modi „None“, „On Total“, „Deducted“, „Per Item“ sowie Eingabe von Label und Prozentwert (Video 1 [04:41], Video 2 [05:27], Video 5 [04:25], Video 6 [00:06]).
   * **Rabatt („DISCOUNT“):** Typ „Percent“ oder „Flat Amount“ (Video 1 [04:54], Video 2 [05:44]). *(Tipp 3: Währung und Steuer-Neuberechnungen erfolgen live, Video 1 [05:07], Video 5).*
7. **Zusatzfelder (Notizen, Unterschrift, Foto):** Freitext in „Notes“ eingeben. Tipp auf „Signature +“ (Zeichenfenster zum Signieren). Tipp auf „Add Photo“ bzw. „Scan Receipt“ zum Anfügen von Belegen (Video 1 [03:57], Video 2 [03:58], Video 4 [01:24], Video 5 [03:12], Video 6 [00:13]).
8. **Farbe / Design wählen:** Anpassen der Farbe/Vorlage unter „COLOR“ / „TEMPLATE“ / „Change theme“ (Video 1 [04:31], Video 2 [05:23], Video 5 [03:21], Video 6 [00:14]).
9. **Vorschau prüfen:** Umschalten auf den Reiter „Preview“ / „Vorschau“ im Formular-Header, um das gerenderte PDF zu prüfen (Video 1 [05:24], Video 2 [01:45], Video 4 [00:59], Video 5 [05:13], Video 6 [00:14]). *(Tipp 4: Vor dem Versand eine Test-E-Mail über „PREVIEW VIA EMAIL“ nutzen, Video 5).*
10. **Versenden / Exportieren:** Klick auf „Email Invoice“, „PDF“, „Get Link“ (Web-Link erzeugen) oder Teilen per SMS/Share-Dialog (Video 1 [05:36], Video 2 [05:06], Video 4 [01:03], Video 5 [05:24], Video 6 [00:15]). *(Tipp 5: Link-Sharing ermöglicht Teilen ohne E-Mail-Programm, Video 1 [06:08]).*

*Gesamtzahl der Tipps/Schritte laut Videos:* Video 1 (5 Tipps / 17 Schritte), Video 2 (3 Tipps/Workarounds / 10 Schritte), Video 4 (ca. 9 Klicks), Video 5 (5 Tipps / 12 Schritte), Video 6 (ca. 6 Klicks).

---

### Ablauf 2: Angebot → Rechnung umwandeln

1. Reiter **„Estimates“** (*Angebote*) in der Menüleiste aufrufen (Video 1 [06:27], Video 2 [07:13], Video 4 [01:42], Video 5 [05:53], Video 6 [00:20]).
2. Vorhandenes Angebot (z. B. `EST0018`) auswählen und öffnen (Video 6 [00:20]).
3. Auf die Schaltfläche **„Make Invoice“** (*Rechnung erstellen*) im Kopfmenü (Web, Video 1 [06:27]) bzw. am Ende des Formulars (Mobile, Video 6 [00:22]) klicken.
4. Das Dokument wechselt den Typ unmittelbar zu **„Invoice“** unter Übernahme aller Positionen, Kundendaten, Rabatte und Steuern (Video 6 [00:23]).

*Hinweis zu Abweichungen:* Während Video 1, 2, 4 und 5 das Umwandlungs-Feature nur erwähnen oder die Schaltfläche zeigen, wird der aktive Klick-Ablauf ausschließlich in Video 6 [00:22] live demonstriert.

---

## Weitere Bildschirme

### „Bezahlt“ / Teilzahlung
* **Status Bezahlt:** Filter-Reiter „Paid“ in der Liste (Video 1 [07:23], Video 2 [07:01], Video 4 [00:19], Video 5 [04:07], Video 6 [00:01]). Schnell-Markierung über das Drei-Punkte-Menü („Mark Paid“, Video 2 [07:04]) oder im Formular („Mark paid“, Video 6 [00:14]).
* **Zahlung erfassen („Record Payment“):** Button im Editor-Header (Video 1 [05:28], Video 2 [01:45], Video 5 [08:31]). Öffnet eine Eingabemaske mit den Feldern „Amount“ (*Betrag*), „Date“ (*Datum*), „Method“ (*Zahlungsart*: Cash, Check, Bank Transfer, Credit Card, PayPal, Other) und „Notes“ (Video 5 [08:33]).
* **Teilzahlung & Anzahlung:** In der rechten Seitenleiste existiert das Feld „DEPOSIT“ (*Anzahlung*) mit den Einstellungen „None“, „Percent“, „Flat Amount“ (Video 2 [05:08]). In Video 4 [00:24] ist die Option „Payment Scheduling“ enthalten. Teilzahlungen werden durch freie Eingabe eines Teilbetrags im Fenster „Record Payment“ verbucht; der verbleibende Restbetrag („BALANCE DUE“) aktualisiert sich automatisch (Video 5 [09:01]).

### Erinnerungen
* In der Rechnungs-Seitenleiste ist die Option „Due in X Days / Send Reminder“ vorhanden (Video 2 [05:06]).
* Lesebestätigungen („Read receipts“) zeigen an, wenn der Kunde ein Dokument öffnet (Video 3 [01:08]).
* Echtzeit-Benachrichtigungen informieren den Nutzer, wenn Kunden Dokumente öffnen, bezahlen oder diese überfällig („overdue“) werden (Video 4 [01:08–01:12]).
* Das Feature „Due date reminders“ ist in der Leistungsübersicht enthalten (Video 3 [03:08]); ein interaktiver Einstellungsdialog für Mahnläufe wird in keinem Video gezeigt.

### Kunden- und Artikelliste
* **Kundenliste („Clients“):**
  * Reiter in Web und Mobile (Video 1 [01:03], Video 4 [00:08], Video 5 [06:01], Video 6 [00:01]).
  * Tabelle mit Spalten: „Name“, „Email“, „Address“, „Phone“, „Total Billed“ (Video 1 [01:03], Video 5 [06:01]).
  * Maske „New Client“ mit Feldern für Name, E-Mail, Adresse, Mobil, Fax sowie Import-Funktion aus Smartphone-Kontakten („Import from contacts“, Video 1 [01:13], Video 4 [00:29]).
* **Artikelliste („Items“ / „My Items“):**
  * Reiter in Web und Mobile (Video 1 [06:52], Video 4 [00:08], Video 5 [06:09], Video 6 [00:04]).
  * Tabelle mit Spalten: „Description“, „Additional details“, „Rate“, „Taxable“ (Video 1 [06:52], Video 5 [06:09]).
  * Maske „New Item“ (Description, Rate, Unit, Taxable-Checkbox) sowie Schalter „Save to 'My Items'“ direkt im Rechnungseseditor (Video 1 [06:55], Video 4 [00:49]).
* **Widerspruch:** In Video 2 fehlen eigene Stammdaten-Reiter für Kunden und Artikel vollständig; Daten werden dort ausschließlich direkt in das Rechnungsformular eingetippt.

### Berichte
* Reiter **„Reports“** in der Hauptleiste vorhanden (Video 1 [07:47], Video 2 [07:01], Video 5 [05:53]).
* Beinhaltet drei Unter-Reiter: „Paid“, „Clients“, „Items“ (Video 1 [07:47]).
* Die Ansicht „Paid“ zeigt eine Jahresübersicht nach Monaten mit den Spalten „Clients“, „Invoices“, „Paid“ und erlaubt das Umschalten des Steuerjahres (Video 1 [07:50]).
* Exportfunktionen: „Export Expense Summary“ und „Export as Spreadsheet“ (Video 4 [01:48]).

### Einstellungen (Firmendaten, Steuer, Vorlagen)
* **Firmendaten:** Konfigurierbar im Bereich „Business Details“ (Video 4 [01:44]) oder direkt auf dem Formular im Feld „From“ (Name, E-Mail, Adresse, Telefon, Business Number, Logo) (Video 1 [02:21], Video 2 [02:15], Video 5 [01:28]).
* **Steuer:** Einstellbar im Menü (Video 4 [01:46]) oder in der Formular-Seitenleiste („TAX“: None, On Total, Deducted, Per Item, Prozentwert) (Video 1 [04:41], Video 2 [05:28], Video 5 [04:25]). Steuerpflichtigkeit einzelner Artikel über „Taxable?“-Toggle (Video 6 [00:06]).
* **Vorlagen / Design:** Menüpunkt „Template“ (Video 4 [01:45]). Bietet Farbpaletten („COLOR“ / „Custom Color“) sowie Design-Stile („Classic“, „Sharp“, „Redmond“, „Clean“, „Bold“, „Wave“) (Video 4 [01:09]). Layout-Wechsel im Formular über „Change theme“ (Video 6 [00:14]).
* **Weitere Einstellungen:** Nummernkreis-Definition („Invoice Number“: INV0001 / EST0000), PayPal-Anbindung („Invoice Simple PAYMENTS“), Unterschriften-Anforderung für Angebote („Request clients to sign estimates“), Standard-Notizen („Default Notes“) und Standard-E-Mail-Texte (Video 4 [01:44–01:51]).

---

## Einstieg und Bezahlseite

### Auslöser (Wann gezeigt)
Die Bezahlseite bzw. Upgrade-Aufforderung wird aufgerufen über:
* Den Button „Upgrade Now“ oben rechts (Video 1 [00:47], Video 2 [07:01], Video 5 [06:24]).
* Aufruf von `invoicesimple.com/pricing` (Video 2 [00:44], Video 3 [01:42]).
* Versuchten Export (PDF / E-Mail) ohne aktives Abo/Konto (Video 2 [05:54], Video 5 [05:30]).
* Aktivierung von Online-Zahlungen („Accept Online Payments“, Video 5 [03:37]).

### Gratis-Grenze & Testzeit
* **Mobil-App:** Ein Banner gewährt **2 kostenlose Dokumente** („You can create 2 free documents“, Video 4 [00:08], Video 4 [01:34]).
* **Web-Generator:** Anmeldefreier Test im Browser möglich, jedoch wird der Export/Versand ohne Registrierung/Abo blockiert (Video 2 [01:28], Video 5 [06:46]).
* **Testzeitraum:** Laut Video 2 [01:23] existiert keine kostenlose Testphase für die kostenpflichtigen Tarife. In Video 3 [01:42] und Video 5 [06:46] wird eine eingeschränkte „Free Trial“ mit 1 bis max. 3 freien Rechnungen genannt.

### Tarifstufen, Preise & Obergrenzen
Die Preisgestaltung unterscheidet zwischen monatlicher und jährlicher Abrechnung („2 Months Free!“ bei jährlicher Zahlung, Video 2 [00:44], Video 3 [01:42]). 

Unter Abwägung der Fassungen gilt der **neuere Preisstand aus Video 3 (August 2026)** gegenüber älteren Ständen (Video 2 / Video 5):

| Tarifstufe | Preis monatlich (Video 3, Stand Aug 2026) | Älterer Preis (Video 2 & 5, 2023/2024) | Rechnungs-Obergrenze (Volume Cap) | Angebote-Obergrenze | Quelle |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Essentials** | **$6.99 / Monat** | $6.99 / Monat | Bis zu **3 Rechnungen** pro Monat | Unbegrenzt | Video 2, 3, 5 |
| **Plus** | **$14.99 / Monat** | $13.49 / Monat | Bis zu **10 Rechnungen** pro Monat | Unbegrenzt | Video 2, 3, 5 |
| **Premium** | **$21.99 / Monat** | $19.99 / Monat | **Unbegrenzte Rechnungen** | Unbegrenzt | Video 2, 3, 5 |

*Transaktionsgebühren:* Bei Nutzung der integrierten PayPal-Zahlung fallen Gebühren von `2.9% + $0.30` pro Zahlung an (Video 4 [01:28]).

---

## Stärken und Beschwerden laut Videos

### Stärken
1. **WYSIWYG-Editor:** Bearbeitung im echten Dokumenten-Layout vermittelt unmittelbare visuelle Kontrolle (Video 1, 5).
2. **Kontextuelle Seitenleiste:** Steuern, Rabatte, Währungen und Farben sind direkt neben dem Formular gebündelt (Video 1, 2, 5).
3. **In-Place Stammdaten-Erfassung:** Kunden und Artikel können direkt im Rechnungseditor neu angelegt und gespeichert werden (Video 4 [00:49], Video 5).
4. **Schnelle Umwandlung:** Angebote lassen sich mit einem Klick („Make Invoice“) in Rechnungen überführen (Video 6 [00:22]).
5. **Flexible Zahlungsaufzeichnung:** „Record Payment“-Funktion erlaubt das Erfassen verschiedener Zahlungsarten und Anzahlungen inklusive Restwertberechnung (Video 4 [00:24], Video 5 [08:33]).

### Beschwerden & Schwächen
1. **Nachträgliche Tarif-Deckelung:** Nutzer beschweren sich über nachträglich eingeführte Rechnungs-Limits mitten in laufenden Jahresabos („Capped mid contract“, Video 3 [03:33]).
2. **Kündigungs- & Abbuchungsprobleme:** Berichte über Weiternutzung/-abbuchung nach Kündigung sowie automatische Upgrades bei Versehen („Charged after cancelling“, Video 3 [04:34]).
3. **Harte Paywall provoziert Workarounds:** Da PDF-/E-Mail-Exports ohne Abo blockiert werden, nutzen Anwender Screenshots der Vorschau als kostenlosen Behelf (Video 2 [06:01], Video 5 [05:30]).
4. **Aufdringliche In-App-Werbung:** Upgrade-Popups werden selbst Nutzern mit aktivem Premium-Abo angezeigt (Video 3 [05:03]).
5. **Technische Mängel & Usability:** Synchronisationsprobleme zwischen Geräten, fehlerhafte Foto-Anhänge und langes Formular-Scrollen auf Smartphones, da Speicher-/Sende-Buttons ganz unten stehen (Video 3 [05:03–05:25], Video 6 [00:14]).

---

## Empfehlungen für unsere App

1. **Hybrides Formular- und Live-Vorschau-Design:** Den Editor als optische Dokumentenansicht auslegen, kombiniert mit einer schnellen Konfigurations-Seitenleiste für Steuern, Rabatte und Währung.
2. **Nahtlose 1-Klick-Umwandlung:** Angebote über einen prominent platzierten Button („In Rechnung umwandeln“) ohne Datenverlust direkt in Rechnungen überführen.
3. **In-Line Stammdaten-Übernahme:** Eine Option („Als Artikel/Kunde speichern“) im Erstellungsformular anbieten, damit Nutzer Datensätze ohne Wechsel in Stammdatenlisten anlegen können.
4. **Fixed-Positioning für Mobil-Aktionen:** Haupt-Aktionen (Speichern, Vorschau, Senden) auf Smartphones in einer feststehenden Fuß- oder Kopfleiste verankern, um langes Scrollen zu vermeiden.
5. **Transparente Zahlungs- & Anzahlungserfassung:** Eine einfache Dialogmaske („Zahlung erfassen“) mit Teilbetragseingabe, Zahlungsart-Auswahl und automatischer Restbetrag-Aktualisierung integrieren.
6. **Eindeutige Icon- und Button-Beschriftungen:** Export- und Sende-Aktionen (E-Mail, PDF, Web-Link) im Header klar mit Text-Labels oder eindeutigen Symbolen kennzeichnen.
7. **Verlässliche Vertragstreue & faire Testmodelle:** Keine nachträglichen Limitierungen in laufenden Abos durchführen und eine faire Gratis-Nutzung ohne versteckte Export-Paywalls anbieten.
8. **Integrierte Status-Verfolgung:** Lesebestätigungen und Fälligkeits-Updates direkt in einer Dokumenten-Historie („History“) anzeigen.

---

## Lücken (was kein Video zeigt)

* **Rechtssichere Korrekturworkflows:** Kein Video demonstriert die GoBD-/DSGVO-konforme Stornierung oder die Erstellung von Korrekturrechnungen / Gutschriften.
* **E-Rechnungs-Standards:** Der Export strukturierter E-Rechnungsformate (wie ZUGFeRD, XRechnung oder EU-XML-Standards) wird in keinem Video gezeigt.
* **Mehrbenutzer- & Rechteverwaltung:** Konfigurationen für mehrere Mitarbeiter, Rollenrechte oder unterschiedliche Zugriffsstufen sind nicht zu sehen.
* **Mahnlauf-Konfiguration:** Die genaue Einrichtung und Terminierung automatisierter Mahnstufen und Zahlungserinnerungsschreiben wird nicht vorgeführt.
* **Vollständiges Ausgaben-Tracking:** Die detaillierte funktionale Tiefe des Ausgaben-Reiters („Expenses“) über den Beleg-Scan hinaus wird in den Videos nicht behandelt.
