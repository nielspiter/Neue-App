# Handfest · Video 21: Collect Deposits with Invoice Simple Payments

Link: https://www.youtube.com/watch?v=jJQe_0Em7g4 · Zweck: Anzahlung und Zahlungen · ausgewertet 2026-12-14 18:44 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 9693 ein / 5743 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Ablage: `docs/leitbild/videos/Handfest/`

---

## Steckbrief

*   **Länge:** 01:39 (01:39)
*   **Sprache:** Englisch (00:01)
*   **Art:** Erklärvideo / Feature-Rundgang (00:01)
*   **Sichtbares Datum oder App-Fassung:** Rechnungsdatum „Aug 22, 2022“ (00:33) sichtbar, App-Version nicht genannt.
*   **Gerät:** Web-App (Desktop-Browser) (00:08)
*   **Gezeigte App:** Invoice Simple (Web-Version) (00:01)

---

## Prüfung

1.  **00:00** – Titelbildschirm mit dem orangefarbenen Häkchen-Logo von „Invoice Simple“ und dem Text „How to Accept Deposits With Invoice Simple Payments“.
2.  **00:08** – Die Benutzeroberfläche der Web-App unter der URL `https://apps.invoicesimple.com/invoices/new` wird geladen; im Formular ist als Absender „Jesse's Bee Farm“ eingetragen.
3.  **00:11** – Auf der rechten Seite erscheint eine rote Umrandung um den Kasten „DEPOSIT“ (Anzahlung) mit der Erklärung „Start accepting Online Payments to request a deposit on this invoice.“ (Online-Zahlungen aktivieren, um eine Anzahlung für diese Rechnung anzufordern).

---

## Befunde

### Menüleiste
*   **Zahl der Reiter:** 7 Hauptreiter (ohne Logo und Profilbereich) (00:08).
*   **Namen und Reihenfolge (links nach rechts):**
    1.  „Invoices“ (Rechnungen) (00:08)
    2.  „Estimates“ (Angebote) (00:08)
    3.  „Clients“ (Kunden) (00:08)
    4.  „Items“ (Artikel) (00:08)
    5.  „Payments“ (Zahlungen) (00:08)
    6.  „Reports“ (Berichte) (00:08)
    7.  „Settings“ (Einstellungen) (00:08)
*   **Profilbereich (rechts oben):** Zeigt den Namen des angemeldeten Benutzers „Jesse“ (mit einem kleinen Profil-Icon daneben) sowie die Schaltfläche „Logout“ (Abmelden) (00:08).

### Startseite / Rechnungsliste
*   **Ansicht von oben nach unten:**
    *   Oben links: Reiter-Navigation (00:47).
    *   Darunter eine Zeile mit Filtern (Tabs): „All Invoices“ (Alle Rechnungen), „Outstanding“ (Ausstehend), „Paid“ (Bezahlt) (00:47).
    *   Rechts daneben: Ein grüner Button „New Invoice“ (Neue Rechnung) (00:47).
    *   Darunter die Tabelle mit den Spalten: „Invoice“ (Rechnungsnummer), „Client“ (Kunde), „Date“ (Datum), ein Spaltenkopf mit Sternen (Status/Favorit), „Balance Due“ (Fälliger Saldo) (00:47).
*   **Summen:** Es sind nur die fälligen Salden pro Tabellenzeile zu sehen (z. B. „$500.00“ für INV0025); eine Gesamtsumme über alle Rechnungen ist auf dieser Seite nicht im Video sichtbar (00:47).

### Einstieg / Fragebogen
*   *Nicht im Video.*

### Hauptaufgabe: Anzahlung anfordern (Schritt für Schritt)
**Voraussetzung:** Online-Zahlungen müssen in den Einstellungen der App aktiviert sein (00:12).

1.  **Schritt 1 (00:20):** In der Rechnungs-Erstellungsmaske auf der rechten Seite zum Bereich „DEPOSIT“ (Anzahlung) navigieren.
2.  **Schritt 2 (00:24):** Auf das Dropdown-Menü unter „Amount“ (Betrag) klicken. *(Tipp 1: Das Dropdown bietet direkt fertige Prozentstufen an, sodass man nicht manuell rechnen muss).*
3.  **Schritt 3 (00:26):** Die gewünschte Prozentstufe auswählen. Zur Verfügung stehen: „None“ (Keine), „10%“, „20%“, „30%“, „40%“, „50%“ (00:27). Im Video wird „10%“ gewählt.
4.  **Schritt 4 (00:33):** Die App aktualisiert automatisch im Rechnungsfuß den Wert bei „Balance Due“ (Fälliger Saldo) auf den entsprechenden Teilbetrag (hier: $500.00 von $5.000.00 Gesamtsumme) (00:35).
5.  **Schritt 5 (00:41):** Der primäre Aktionsbutton oben rechts ändert seine Beschriftung automatisch von „Email Invoice“ (Rechnung per E-Mail senden) zu „Email Invoice for Deposit“ (E-Mail-Rechnung für Anzahlung). Auf diesen Button klicken, um die Anzahlung anzufordern (00:41). *(Tipp 2: Der Button passt sich dynamisch dem Rechnungsstatus an, um Fehlbedienungen zu vermeiden).*

### Ergebnis / Fortschritt / Verlauf

*   **Verlauf in der Rechnungsliste (00:48):** Nach dem Senden der Anzahlung wird in der Spalte „Balance Due“ (Fälliger Saldo) für diese Rechnung nur der fällige Anzahlungsbetrag (z. B. „$500.00“) statt der Gesamtsumme ausgewiesen.
*   **Kundensicht - E-Mail (00:57):** Der Kunde erhält eine E-Mail mit dem Betreff „Deposit request from Jesse's Bee Farm“ (Anzahlungsanforderung von Jesse's Bee Farm). Im E-Mail-Text wird der Anzahlungsbetrag („USD 500.00“) groß angezeigt, darunter befindet sich ein grauer Button „REVIEW AND PAY“ (Prüfen und Bezahlen).
*   **Kundensicht - Checkout (01:05):** Nach Klick auf den E-Mail-Link öffnet sich die Checkout-Seite unter `pay.invoicesimple.com`. Sie zeigt links die Zahlungsarten („Debit or Credit Card“, „PayPal“) und rechts eine Zusammenfassung mit der Rechnungskennung („INV0025“), dem fälligen Betrag („DEPOSIT DUE USD $500.00“) und dem Prozentsatz („DEPOSIT % 10%“).
*   **Kundensicht - PDF (01:11):** Auf dem eigentlichen Rechnungsdokument steht unten in den Summenfeldern: „TOTAL $5,000.00“ und als fälliger Betrag „BALANCE DUE USD $500.00“.
*   **Status nach erfolgter Anzahlung (01:19):**
    *   In der Rechnungsliste des Ausstellers springt der fällige Saldo („Balance Due“) automatisch auf den verbleibenden Restbetrag von „$4,500.00“ um (01:21).
    *   In der Rechnungs-Detailansicht (01:24) wird im Summenblock nun aufgeschlüsselt: „TOTAL $5,000.00“, „PAID -$500.00“ (Bezahlt) und „BALANCE DUE USD $4,500.00“.
*   **Restzahlung anfordern (01:29):** Um den verbleibenden Betrag einzufordern, klickt der Nutzer einfach erneut auf den normalen Button „Email Invoice“ (01:31).

### Einstellungen / Profil
*   *Nicht im Video* (die Aktivierung der Zahlungen wird nur mündlich für den Reiter „Payments“ erwähnt, aber nicht im Detail gezeigt) (00:15).

### Bezahlseite (der App selbst)
*   *Nicht im Video.* Gezeigt wird lediglich die Zahlungsseite für den *Kunden* des Nutzers (01:05), nicht jedoch die Preise, Stufen oder Testzeiten für den App-Nutzer selbst.

---

### Was nicht im Video vorkommt
*   Ablauf „Plus → Rechnung → Kunde → Position → Rabatt/Steuer → Unterschrift/Foto → Vorschau → Senden“ (wird übersprungen; das Rechnungsformular ist zu Beginn bereits vollständig vorausgefüllt).
*   Angebot in Rechnung umwandeln.
*   Zahlungserinnerungen.
*   Kunden- und Artikellisten-Verwaltung.
*   Berichte.
*   Einstellungen für Firmendaten, Steuern oder Vorlagen.
*   Preise, Testzeiträume oder Gratis-Grenzen der Invoice Simple App selbst.

---

## Was für unsere App wichtig ist

1.  **Dynamische Button-Beschriftung:** Der Sende-Button ändert sich von „Email Invoice“ zu „Email Invoice for Deposit“, sobald eine Anzahlung aktiv ist (00:41). Das gibt dem Nutzer sofortiges visuelles Feedback, dass er gerade eine Anzahlung anfordert und nicht die Gesamtrechnung.
2.  **Transparente Saldo-Verschiebung in der Liste:** Dass die Rechnungsliste nach dem Senden der Anzahlungsaufforderung nur den Anzahlungssollwert anzeigt (00:48) und nach dessen Begleichung auf den Restbetrag umspringt (01:20), verhindert Verwirrung über noch ausstehende Gelder.
3.  **Vordefinierte Prozentsätze statt freier Eingabe:** Die Einschränkung auf feste Stufen (10 % bis 50 % in 10er-Schritten) im Dropdown (00:27) vereinfacht die Bedienung und verhindert Eingabefehler des Nutzers.
4.  **Zweistufiger Zahlungsbeleg:** Im Rechnungsbeleg wird nach der ersten Zahlung die Anzahlung explizit als Abzug („PAID -$500.00“) aufgeführt (01:24). Das sorgt für eine saubere, nachvollziehbare Buchhaltung für beide Parteien.
5.  **Kein separater „Restbetrag anfordern“-Workflow nötig:** Der Nutzer kann für die Einforderung der Restsumme denselben bekannten E-Mail-Sende-Button nutzen (01:31). Das hält die Benutzeroberfläche extrem schlank.
