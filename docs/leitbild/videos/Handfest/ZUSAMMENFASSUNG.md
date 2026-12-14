# Leitbild aus Videos: Handfest

Grundlage: 5 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:09 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammengefasste Leitbild-Beschreibung auf Basis der ausgewerteten YouTube-Videos zur App *Invoice Simple*.

---

## Kurzurteil

*Invoice Simple* ist ein fokussiertes Abrechnungswerkzeug für Web-Browser und Mobilgeräte, das auf eine direkte WYSIWYG-Dokumentenbearbeitung mit seitlichen bzw. integrierten Konfigurationsleisten setzt. Das Geschäftsmodell basiert auf einer strikten Begrenzung der monatlich erstellbaren Rechnungen, wobei der PDF-Export oder E-Mail-Versand ohne kostenpflichtiges Abonnement durch harte Bezahlschranken blockiert wird. Während die schnelle Erstellung und intuitive Formularstruktur gelobt werden, führen nachträgliche Tarifdeckelungen, Abo-Abbuchungsprobleme und fehlende Exportmöglichkeiten in der Gratis-Fassung zu deutlicher Kritik.

---

## Menüleiste

Die Menüstruktur unterscheidet sich zwischen der Desktop-Webanwendung und der Android-App sowie im Zeitverlauf der Web-Versionen:

| Position | Name original | Deutsch | Inhalt | Quelle |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop Web (Fassung 2023)** | | | | |
| 1 | Invoices | Rechnungen | Rechnungsliste, Filter, Erstellung | Video 1 (00:47), Video 5 (05:53) |
| 2 | Estimates | Angebote | Angebotsliste und Erstellung | Video 1 (00:54), Video 5 (05:53) |
| 3 | Clients | Kunden | Kundenliste und Kundenanmeldung | Video 1 (00:55), Video 5 (05:53) |
| 4 | Items | Artikel | Artikel- und Dienstleistungsliste | Video 1 (00:56), Video 5 (05:53) |
| 5 | Payments | Zahlungen *(nur Video 5)* | Übersicht der Zahlungseingänge | Video 5 (05:53) |
| 6 | Reports | Berichte | Auswertungen nach Jahr/Kunden/Artikeln | Video 1 (00:57), Video 5 (05:53) |
| 7 | Settings | Einstellungen | Firmendaten, Steuer, Vorlagen | Video 1 (00:57), Video 5 (05:53) |
| **Desktop Web (Fassung 2024)** | | | | |
| 1 | Invoices | Rechnungen | Rechnungsübersicht | Video 2 (07:01) |
| 2 | Estimates | Angebote | Angebotsübersicht | Video 2 (07:13) |
| 3 | Expenses | Ausgaben | Ausgaben-Tracker | Video 2 (07:17) |
| 4 | Reports | Berichte | Berichts-Dashboard | Video 2 (07:16) |
| 5 | More | Mehr | Dropdown für weitere Menüpunkte | Video 2 (07:01) |
| *Kopf rechts*| Settings / Logout / Upgrade | Einstellungen / Abmelden / Upgrade | Profil, Einstellungen, Paywall | Video 2 (07:01) |
| **Android Mobile App** | | | | |
| 1 (Unten) | Invoices (`INV`) | Rechnungen | Hauptliste der Rechnungen | Video 4 (00:08) |
| 2 (Unten) | Estimates (`EST`) | Angebote | Liste der Angebote | Video 4 (01:42) |
| 3 (Unten) | Expenses | Ausgaben | Ausgaben-Tracker & Scannen | Video 4 (01:24) |
| 4 (Unten) | Clients | Kunden | Kontakte & Kundenverwaltung | Video 4 (00:08) |
| 5 (Unten) | Items | Artikel | Gespeicherte Artikel | Video 4 (00:08) |
| 6 (Unten) | Settings (`...`) | Einstellungen | System- & Formular-Optionen | Video 4 (01:44) |

*Widerspruch/Entwicklung in der Navigationsleiste:* 
In der Desktop-Webfassung von 2023 (Video 1, 00:47 & Video 5, 05:53) waren „Clients“ und „Items“ direkt in der Hauptmenüleiste platziert. In der neueren Web-Fassung von 2024 (Video 2, 07:01) wurden diese Reiter durch „Expenses“ und ein Dropdown-Menü „More“ ersetzt. In der Mobil-App (Video 4, 00:08) bleiben alle 6 Symbole in einer unteren Fußleiste erhalten.

---

## Startseite (von oben nach unten)

1. **Kopfbereich / Status-Banner:**
   - In der Gratis-Fassung Einblendung von Hinweisen zum Restkontingent, z. B. „You can create 2 free documents“ (Video 4, 00:08) oder Testphasen-Aufforderungen (Video 5, 03:37).
   - Schaltflächen zum direkten Erstellen: „New Invoice“ (schwarzer Button oben rechts in Web-Listen, Video 2, 07:01; Video 5, 04:07) bzw. blauer Plus-Button (`+`) unten rechts in der Mobil-App (Video 4, 00:23).
2. **Filter-Reiter:**
   - Rechnungsfilter: „All Invoices“ / „ALL“ (*Alle*), „Outstanding“ / „OUTSTANDING“ (*Offen*), „Paid“ / „PAID“ (*Bezahlt*) (Video 1, 00:47; Video 2, 07:01; Video 4, 00:08; Video 5, 04:07).
   - Angebotsfilter: „ALL“, „OPEN“, „CLOSED“ (Video 4, 01:42).
3. **Suchfeld:**
   - Eingabefeld „Search by Client Name“ (*Nach Kundenname suchen*) oben rechts in der Tabellenansicht (Video 1, 00:47; Video 2, 07:01; Video 5, 04:07).
4. **Rechnungsliste / Tabelle:**
   - *Web-Spalten:* „Invoice“ (*Nummer*), „Client“ (*Kunde*), „Date“ (*Datum*), „Balance Due“ (*Fälliger Betrag*) bzw. „Total“ (Video 1, 00:47; Video 2, 07:02; Video 5, 04:07).
   - *Mobil-Listenansicht:* Gruppierung nach Jahr (z. B. „2025“) mit Jahressumme; einzelne Zeilen enthalten Kundenname, Rechnungsnummer und Fälligkeitsdatum (Video 4, 01:17).
   - *Zeilen-Aktionen:* Drei-Punkte-Menü an jeder Zeile mit Optionen wie „Mark Paid“, „View History“, „Get Link“, „Email“, „Print“, „Delete“ (Video 2, 07:04).
5. **Summenanzeige (Listenende):**
   - Anzeige der Gesamtsumme ausstehender Beträge unter der Tabelle, z. B. „Balance Due $450.00“ (Video 1, 07:15) oder „Balance Due ₱2,530.00“ (Video 5, 04:07).

---

## Kernabläufe

### Ablauf „Rechnung erstellen & senden“
Der Ablauf umfasst im Schnitt **3 bis 9 Klicks/Tipps** (Video 1: 5 Tipps; Video 2: 3 Tipps/Workarounds; Video 4: 9 Klicks/Tipps; Video 5: 5 Tipps):

1. **Erstellung starten:** Klick auf „+“ (Video 4, 00:23) oder „New Invoice“ (Video 2, 07:01; Video 5, 07:26).
2. **Rechnungsbezeichnung & Nummer:** Rechnungs-Titel anpassen („Invoice 1“ / „DD Invoice# 0001“) sowie Rechnungsnummer (`INV0001`), Ausstellungsdatum und Fälligkeit/Zahlungsziel („Terms“, z. B. *Due On Receipt* oder *7 Days*) festlegen (Video 1, 02:08–02:41; Video 2, 01:58–03:04; Video 5, 02:18).
3. **Absender („From“):** Eintragen von Name, E-Mail, Adresse, Telefonnummer, Steuernummer/Business Number und Hinzufügen eines Firmenlogos über „+ Add your logo“ (Video 1, 02:12–02:21; Video 2, 02:04; Video 5, 01:28).
4. **Empfänger („Bill To“ / „To“):** Kunden aus gespeicherter Liste wählen (Video 1, 02:30), manuell ausfüllen (Video 2, 02:39; Video 5, 01:48) oder über Smartphone-Kontakte importieren („Import from contacts“, Video 4, 00:27).
5. **Positionen hinzufügen („Add Item“):** Eingabe von Beschreibung („Description“), Einzelpreis („Rate“ / „Unit Cost“), Menge („QTY“) und Einheit („Unit“, z. B. `hours`, `20`) (Video 1, 03:03; Video 4, 00:35; Video 5, 02:29). Neue Zeilen werden über ein Plus-Symbol `+` hinzugefügt.
6. **Rabatt, Steuer & Währung:**
   - Steuer („TAX“): Modi *None*, *On Total*, *Deducted*, *Per Item* wählen, Label festlegen und Prozentsatz eingeben (Video 1, 04:41; Video 2, 05:27; Video 5, 04:25).
   - Rabatt („DISCOUNT“): Prozentsatz (*Percent*) oder Festbetrag wählen (Video 1, 04:54; Video 2, 05:44).
   - Währung („CURRENCY“): Live-Umschaltung im Editor (z. B. USD, PHP, JPY) mit automatischer Neuberechnung aller Beträge (Video 1, 03:41; Video 5, 04:25).
7. **Unterschrift & Foto / Anhang:** Unterschriftsfeld („Signature +“) zum digitalen Signieren direkt auf dem Bildschirm (Video 1, 04:08; Video 2, 03:58) sowie Foto-Anhang („Add Photo“) für Belege (Video 1, 04:16; Video 2, 05:04).
8. **Vorschau („Preview“):** Wechsel in die Live-Dokumentenansicht über den Reiter „PREVIEW“ (Video 1, 05:24; Video 2, 06:01; Video 4, 00:59; Video 5, 05:13).
9. **Versenden / Export:** Versand per „Email Invoice“ (E-Mail-Dialog), Abrufen eines Direktlinks („Get Link“), PDF-Download oder Drucken („Print Invoice“) (Video 1, 05:36–06:05; Video 2, 05:06; Video 4, 01:03; Video 5, 05:24).

### Angebot → Rechnung umwandeln
- Im Bearbeitungsmenü eines Angebots („Estimates“) ist eine Schaltfläche **„Make Invoice“** (*Rechnung erstellen*) vorhanden (Video 1, 06:27).
- In der Mobil-App weist ein Text darauf hin, dass Angebote später in Rechnungen umgewandelt werden können (Video 4, 01:42).
- *Lücke:* Der exakte interaktive Klick-Ablauf der Umwandlung wird in keinem der Videos vollständig vorgeführt.

### „Bezahlt“ / Teilzahlung
- **Zahlung erfassen:** Über die Schaltfläche **„Record Payment“** im Rechnungs-Header öffnet sich eine Eingabemaske für Betrag („Amount“), Datum („Date“), Zahlungsart („Method“: *Cash*, *Check*, *Bank Transfer*, *Credit Card*, *PayPal*, *Other*) und Notizen (Video 1, 05:28; Video 5, 08:33).
- **Status & Verlauf:** Nach dem Speichern verringert sich der offene Betrag („BALANCE DUE“) im Formular; im Dokument erscheint ein Bereich „PAID“ und der Eintrag wird unter „Payment History“ hinterlegt (Video 5, 08:46–09:01). Über das Drei-Punkte-Menü in der Liste kann eine Rechnung direkt als „Mark Paid“ markiert werden (Video 2, 07:04).
- **Teilzahlung / Anzahlung:** Durch freie Betragseingabe beim Verbuchen („Amount“) sind Teilzahlungen möglich (Video 5, 08:33). Zudem existieren Konfigurationsfelder für Anzahlungen („DEPOSIT“, Video 2, 05:08) und Zahlungspläne („Payment Scheduling“, Video 4, 00:24).

### Erinnerungen
- Im Editor existiert die Option „Due in 7 Days / Send Reminder“ (Video 2, 05:06).
- Die Anwendung unterstützt automatische Echtzeit-Benachrichtigungen („real-time notifications“) und Lesebestätigungen („read receipts“), die informieren, wenn Kunden Rechnungen öffnen, bezahlen oder diese überfällig („overdue“) werden (Video 3, 01:08; Video 4, 01:08–01:12).
- *Lücke:* Die Konfigurationsmaske zur Einrichtung automatischer Mahnabläufe wird in keinem Video im Detail durchgeklickt.

---

## Weitere Bildschirme

### Kundenliste („Clients“)
- Übersichtstabelle mit den Spalten: „Name“, „Email“, „Address“, „Phone“, „Total Billed“ (Video 1, 01:03; Video 5, 06:01).
- Button „New Client“ öffnet eine Eingabemaske mit Feldern für Name, E-Mail, Zweit-E-Mail, Hauptadresse, Festnetz, Mobilnummer und Fax (Video 1, 01:13; Video 4, 00:27).
- In der Mobil-App steht die Funktion „Import from contacts“ zur Verfügung (Video 4, 00:27).

### Artikelliste („Items“)
- Übersichtstabelle mit Spalten: „Description“, „Additional details“, „Rate“, „Taxable“ (Video 1, 06:52; Video 5, 06:09).
- Button „New Item“ öffnet Eingabemaske für Beschreibung, Einzelpreis, Einheit („Unit“, z. B. `hours`, `days`) und Zusatzdetails mit Kontrollkästchen für Steuerpflicht („Taxable“) (Video 1, 06:55).
- Artikel können beim Schreiben einer Rechnung über den Schalter „Save to 'My Items'“ direkt aus dem Editor in die Stammdaten übernommen werden (Video 4, 00:49).

### Berichte („Reports“)
- Die Web-App bietet drei Berichts-Unterreiter: „Paid“ (*Bezahlt*), „Clients“ (*Kunden*), „Items“ (*Artikel*) (Video 1, 07:47).
- Ansicht „Paid“ zeigt Jahrestabellen (z. B. Steuerjahr 2023), aufgeschlüsselt nach Monaten mit Spalten für Kunden, Rechnungsanzahl und bezahlte Summen (Video 1, 07:50).
- Die Mobil-App bietet Exportfunktionen unter Einstellungen: „Export Expense Summary“ und „Export as Spreadsheet“ (Video 4, 01:48).

### Einstellungen („Settings“)
In den Einstellungen (Video 4, 01:44–01:51) konfigurierbar:
- **Firmendaten:** „Business Details“ (Logo, Absenderadresse, Kontaktdaten).
- **Steuer:** Zentrale Steuereinstellungen („Tax“).
- **Vorlagen & Design:** Design-Stile („Classic“, „Sharp“, „Redmond“, „Clean“, „Bold“, „Wave“) und Akzentfarben über Farbraster oder Hex-Code („Custom Color“) (Video 1, 04:31; Video 2, 05:23; Video 4, 01:09).
- **Nummernkreise:** Startwerte für „Invoice Number“ (z. B. `INV0001`) und „Estimate Number“ (z. B. `EST0000`) (Video 4, 01:50).
- **Weitere Optionen:** PayPal-Anbindung („Invoice Simple PAYMENTS“), Freigabe von Angebots-Unterschriften („Request clients to sign estimates“), Standard-Notizen („Default Notes“) und Standard-E-Mail-Texte.

---

## Einstieg und Bezahlseite

- **Auslösung der Bezahlschranke:** Beim Versuch, Dokumente als PDF zu exportieren oder per E-Mail zu senden (Video 2, 05:54; Video 5, 05:30), bei Klick auf „Accept Online Payments“ (Video 5, 03:37) oder über den dauerhaften Button „Upgrade Now“ (Video 1, 00:47; Video 2, 07:01; Video 5, 06:24).
- **Gratis-Grenze / Testzeit:**
  - In der Mobil-App können maximal 2 Dokumente kostenlos erstellt/gesendet werden (Video 4, 00:08).
  - Im Web-Generator können Rechnungen ohne Konto ausgefüllt werden; der Export provoziert jedoch eine Registrierungs-/Paywall-Aufforderung (Video 2, 01:28, 05:54). In der kostenlosen Testversion sind nur 1 bis 3 Rechnungen frei (Video 5, 06:46). Es gibt keine kostenlose Testphase für die kostenpflichtigen Abos selbst (Video 2, 01:23).

### Tarifstufen und Preise

*Abwägung älterer vs. neuerer Fassungen:*
In älteren Screenshots aus 2023 und 2024 (Video 2, 00:44; Video 5, 06:31) betrugen die Monatspreise: Essentials $6.99 / Plus $13.49 / Premium $19.99. Laut der neueren Überprüfung aus **August 2026** (Video 3, 01:42) gelten folgende aktualisierte Monatspreise (bei jährlicher Zahlung gibt es 2 Monate gratis):

1. **„Essentials“:** **$6.99 / Monat**
   - *Obergrenze:* Bis zu **3 Rechnungen pro Monat** (Video 2, 00:44; Video 3, 01:42; Video 5, 06:31). Unbegrenzte Angebote (Video 5, 06:31).
2. **„Plus“:** **$14.99 / Monat** *(in älteren Video 2/5 noch $13.49)*
   - *Obergrenze:* Bis zu **10 Rechnungen pro Monat** (Video 2, 00:44; Video 3, 01:42; Video 5, 06:31). Unbegrenzte Angebote (Video 5, 06:31).
3. **„Premium“:** **$21.99 / Monat** *(in älteren Video 2/5 noch $19.99)*
   - *Obergrenze:* **Unbegrenzte Rechnungen** pro Monat (Video 2, 00:44; Video 3, 01:42; Video 5, 06:31).

---

## Stärken und Beschwerden laut Videos

### Stärken
- **Nahtlose WYSIWYG-Formularansicht:** Bearbeitung erfolgt direkt im optischen Endlayout des Dokuments (Video 1, 02:21; Video 5, 01:06).
- **Effiziente In-Place-Erfassung:** Neue Artikel oder Kunden können während der Rechnungserstellung eingegeben und per Häkchen („Save to My Items“) direkt in die Stammdaten übernommen werden (Video 4, 00:49).
- **Echtzeit-Berechnung & Multi-Währung:** Sofortige Neuberechnung aller Summen, Steuern und Rabatte bei Änderung der Währung im laufenden Formular (Video 1, 03:41; Video 5, 04:25).
- **Zahlungstracking am Dokument:** Übersichtliche Erfassung von Teil- und Vollzahlungen mit Zahlungsart und Historie direkt auf dem Beleg (Video 5, 08:33).

### Beschwerden & Kritikpunkte
- **Nachträgliche Vertragsänderungen / Tarifdeckelung:** Nutzer berichten in Reviews, dass unbegrenzte Jahresabos mitten in der Laufzeit nachträglich auf 10 Rechnungen pro Monat limitiert wurden („Capped mid contract“, Video 3, 03:33).
- **Abrechnungs- und Kündigungsprobleme:** Weiterlaufende Abbuchungen nach Kündigung sowie versehentliche Upgrades durch Klicks in der App (Video 3, 04:34).
- **Strikte Paywall & Exporthürden:** PDF- und E-Mail-Export ohne kostenpflichtiges Abo komplett gesperrt, was Nutzer zu Behelfslösungen wie Screenshots veranlasst (Video 2, 06:01; Video 5, 05:30).
- **Technische Mängel:** Synchronisationsfehler zwischen Browser und Mobil-App, über zwei Wochen fehlerhafte Foto-Anhänge sowie unklare Icon-Beschriftungen in der Navigationsleiste (Video 3, 05:03).

---

## Empfehlungen für unsere App

1. **WYSIWYG-Editor beibehalten, Paywall fair gestalten:** Die direkte Eingabe im Papierdokument ist extrem benutzerfreundlich. Um Screenshot-Workarounds wie bei *Invoice Simple* zu vermeiden, sollte ein faires Gratis-Kontingent mit klarem Wasserzeichen statt einer harten Exportsperre geboten werden.
2. **Volumenbasierte Limits vermeiden oder garantieren:** Vertraglich zugesicherte Rechnungs-Volumina dürfen bei laufenden Abos nicht nachträglich reduziert werden, um massiven Vertrauensverlust zu verhindern.
3. **Fließende Stammdaten-Speicherung („In-Place“):** Beim Tippen von Kundendaten oder Rechnungspositionen sollte eine direkte Option zum Abspeichern in die Stammdaten vorhanden sein, ohne dass der Editor verlassen werden muss.
4. **Mehrwerte beim Umwandeln von Angebot in Rechnung bieten:** Da Mitbewerber die Umwandlung im Video nicht demonstrieren, sollte ein transparenter 1-Klick-Workflow (Angebot -> Rechnung) mit Übernahme von Positionen und Restbeträgen als Kern-Feature hervorgehoben werden.
5. **Kompakte Seitenleiste für Berechnungslogik:** Rabatte, Steuersätze, Währungsauswahl und Anzahlungen gehören in eine übersichtliche Werkzeugleiste direkt neben das Formular, damit Summenänderungen in Echtzeit sichtbar bleiben.
6. **Integrierte Zahlungsverfolgung (Record Payment):** Teilzahlungen und Zahlungsarten (Bar, Überweisung, Karte) sollten direkt an der Rechnung verbuchbar sein und eine automatisierte Restbetragsanzeige ausweisen.
7. **Eindeutige Icon- und Menü-Beschriftungen:** Funktions-Icons im Formular-Header (z. B. E-Mail vs. Link-Generierung) müssen eindeutig benannt sein, um Fehlbedienungen zu vermeiden.
8. **Drei-Reiter-Struktur für die Belegerstellung:** Die Trennung des Bearbeitungsbildschirms in `EDIT` (Bearbeiten), `PREVIEW` (Vorschau) und `HISTORY` (Verlauf) bietet eine ideale Balance aus schneller Eingabe und Kontrolle.

---

## Lücken (was kein Video zeigt)

- **Vollständiger Umwandlungsprozess:** Keines der Videos zeigt den kompletten interaktiven Klick-Ablauf, wie ein Angebot („Estimate“) Schritt für Schritt in eine fertige Rechnung („Invoice“) umgewandelt und verbucht wird.
- **Detaillierte Mahn- und Erinnerungseinstellungen:** Das konkrete Konfigurationsmenü für automatisierte Zahlungserinnerungen (Intervalle, Texte, Eskalationsstufen) wird in keinem Video bedient.
- **Live-Zeichnen der Unterschrift:** Das interaktive Aufzeichnen einer Unterschrift im Unterschriften-Pop-up wird nicht live vorgeführt (es werden nur die Schaltflächen gezeigt).
- **System-Einstellungen im Web-Desktop:** Der Menüpunkt „Settings“ in der Web-Version (Video 1, 00:47; Video 2, 07:01; Video 5, 05:53) wird von keinem Erklärer angeklickt; Einstellungen werden nur in der Mobil-App (Video 4) oder direkt im Formular gezeigt.
- **Mobil-Berichte:** Eine spezifische Berichts- und Statistikansicht auf dem Smartphone-Bildschirm wird nicht vorgeführt (nur Export-Buttons).
