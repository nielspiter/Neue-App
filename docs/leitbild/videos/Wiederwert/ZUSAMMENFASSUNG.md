# Leitbild aus Videos: Wiederwert

Grundlage: 20 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:20 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil

Die analysierten Plattformen Vinted und Kleinanzeigen setzen auf einseitige, hochgradig strukturierte Einstellformulare, die durch automatische Kategorie- und Preisempfehlungen den Verkaufsprozess für Nutzer beschleunigen. Zur Vertrauensbildung dienen prominente Verkäufer-Badges, integrierte Käuferschutz-Optionen bei Treuhandzahlungen sowie ein transparenter, papierloser Versand per In-App-QR-Code. Technische Schwächen wie Formular-Resets beim Auswählen von Paketgrößen und verschachtelte Support-Pfade bieten Optimierungspotenzial für ein eigenes App-Projekt.

## Menüleiste

Die folgende Tabelle zeigt die in den Videos dokumentierten Navigationsleisten für die mobilen App-Versionen sowie die Web-Schnittstellen.

| Position | Name original | Name deutsch | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Vinted App (unten, Reiter 1)** | Home | Startseite | Startseite mit personalisiertem Newsfeed, Suchleiste und Artikeln. | V1 (00:00), V5 (00:05), V11 (00:15), V15 (00:08) |
| **Vinted App (unten, Reiter 2)** | Search / Browse / Favs (*Widerspruch*) | Suche / Durchsuchen / Favoriten | Suche nach Artikeln und Mitgliedern oder Favoriten-Übersicht. | V1 (00:00), V5 (00:05), V11 (00:15) (*Favs*), V15 (00:37) |
| **Vinted App (unten, Reiter 3)** | Sell | Verkaufen | Aufrufen des Erstellungsformulars für neue Inserate (Plus-Symbol). | V1 (00:00), V5 (00:05), V11 (00:15), V15 (00:41) |
| **Vinted App (unten, Reiter 4)** | Inbox | Posteingang | Nachrichtenübersicht, Chatverläufe und Systembenachrichtigungen. | V1 (00:00), V5 (00:05), V11 (00:15), V15 (00:46) |
| **Vinted App (unten, Reiter 5)** | Profile | Profil | Eigenes Profil, Guthaben, Bestellungen, Artikelverwaltung. | V1 (00:00), V5 (00:05), V11 (00:15), V15 (00:49) |
| **Kleinanzeigen App (unten, Reiter 1)** | Suchen (Haus-Icon) | Suchen | Hauptseite mit Suche, Kategorien und Empfehlungen. | V14 (00:00), V16 (00:00), V20 (00:00) |
| **Kleinanzeigen App (unten, Reiter 2)** | Favoriten (Herz-Icon) | Favoriten | Liste der vom Nutzer gemerkten Anzeigen. | V14 (00:00), V16 (00:00), V20 (00:00) |
| **Kleinanzeigen App (unten, Reiter 3)** | Inserieren (Plus-Icon) | Inserieren | Formular zum Erstellen einer neuen Anzeige. | V14 (00:00), V16 (00:00), V20 (00:00) |
| **Kleinanzeigen App (unten, Reiter 4)** | Nachrichten (Sprechblase) | Nachrichten | Postfach für Käufer- und Verkäufer-Anfragen. | V14 (00:00), V16 (00:00), V20 (00:00) |
| **Kleinanzeigen App (unten, Reiter 5)** | Meins (Personen-Icon) | Meins | Eigene Anzeigen, Bewertungen, Verkaufsstatistiken. | V14 (00:00), V16 (00:31), V20 (00:10) |
| **Desktop Web Kleinanzeigen (oben rechts)** | Anzeige aufgeben / Meins | Anzeige aufgeben / Meins | Direktes Erstellen; Profil-Dropdown (Nachrichten, Anzeigen, Einstellungen, Favoriten, Nutzer, Suchaufträge). | V4 (00:00), V8 (05:22), V12 (00:22) |

### Dokumentierte Widersprüche und Abweichungen:
* **Menüführung Kleinanzeigen-App:** In Video 6 (00:30) wird eine ältere/andere App-Version gezeigt, bei der auf der Startseite *keine untere Reiter-Menüleiste* existiert. Die Navigation erfolgt dort ausschließlich über ein Hamburger-Menü oben links mit 8 Unterpunkten. In den neueren App-Versionen (V14, V16, V20) ist durchgehend eine feste 5-Reiter-Bottom-Navigation vorhanden. Die neuere Fassung gilt.
* **Zweiter Reiter Vinted-App:** In Video 11 (00:15) ist der zweite Reiter der iOS-Menüleiste als „Favs“ (Favoriten) statt „Search“ (Suche) oder „Browse“ (Durchsuchen) deklariert. Da es sich um eine abweichende Sprach-/Länderversion handelt, gilt für das deutsche Standard-Leitbild die Navigation aus Video 1 („Suche“) bzw. Video 15 („Search“).

---

## Startseite (von oben nach unten)

### Vinted Mobile App (V1 00:00, V5 00:02, V15 00:08)
1. **Suchleiste:** Platzhaltertext „Q Suche Artikel oder Mitglieder“ (bzw. „Search for items or members“) inklusive Lupe und integriertem Kamera-Symbol für Bildersuche.
2. **Kategorie-Auswahl (Filter-Pills):** Horizontal scrollbare Schnellauswahl-Buttons (z. B. „All“, „Women“, „Men“, „Designer“, „Kids“, „Home“, „Electronics“).
3. **Personalisierungs-Bereich:** Dunkelgrünes Banner „See only good fits“ mit dem Button „Personalise“ zur Größen- und Marken-Vorauswahl.
4. **Promotion-Banner:** Blaues Banner zur Bewerbung von Luxusmode („Discover luxury fashion“) mit „Shop now“-Button.
5. **Haupt-Feed (Newsfeed):** Zweispaltige Rasteransicht (Grid) mit Produktkarten. Jede Karte enthält:
   * Großes Artikelbild mit einem Favoriten-Herz-Icon (inklusive Like-Zähler).
   * Markenname.
   * Zusatzangaben wie Größe, Maße oder Zustand (z. B. „Very good“).
   * Preis (z. B. in €, £ oder PLN) inklusive der Angabe „incl. [Schild-Symbol]“ für den integrierten Käuferschutz beim Checkout.
6. **Statische Zusatzinformation (V1 00:00):** Fest über der Menüleiste fixierter Hinweistext: „Versandkosten fügen wir beim Checkout hinzu“.

### Kleinanzeigen Mobile App (V16 00:00, V20 00:00)
1. **Kopfzeile:** Grünes/dunkles Suchfeld „Suchen in Deutschland“ mit Lupe, Standort-Pin-Symbol zur Umkreissuche und einer Benachrichtigungsglocke.
2. **Kategorien-Leiste:** Horizontal scrollbare, runde, gelb umrandete Icons für Hauptkategorien (z. B. „Für dich“, „Auto, Rad & Boot“, „Garten & Baumarkt“, „Mode & Beauty“, „Immobilien“).
3. **Werbe-Slot:** Großflächiges, wechselndes Werbebanner (z. B. Sky-Promotion oder interne Käuferschutz-Werbung).
4. **Galerie-Bereich:** Horizontale Sektion „Galerie“ mit quadratischen Kacheln für bezahlte Premium-Anzeigen (Bild, Preis, Ort).
5. **Empfehlungs-Feed:** Zweispaltige Liste unter der Überschrift „Für dich empfohlen“ mit aktuellen Artikeln.

---

## Kernabläufe

### Ablauf 1: Artikel einstellen und verkaufen (Vinted App)
*(Quellen: V1 00:12, V5 00:05, V7 01:36, V15 00:41, V19 00:20)*

1. In der unteren Menüleiste auf den mittleren Reiter **„Verkaufen“** (Plus-Symbol) tippen.
2. Auf **„+ Fotos hochladen“** tippen. Es erscheint ein Warnhinweis, nur Originalfotos zu verwenden.
3. Bis zu 20 Fotos aus der Galerie wählen oder direkt aufnehmen. Fotos können im Editor gedreht, zugeschnitten oder gelöscht werden (V5 06:40) sowie per Drag-and-Drop verschoben werden (V19 00:00).
4. Feld **„Titel“** antippen und Artikelbezeichnung eingeben.
5. Feld **„Beschreibung“** ausfüllen (Details zu Maßen, Mängeln, Passform und Materialien eingeben).
6. Feld **„Kategorie“** wählen. Die App schlägt automatisch passende Kategorien basierend auf dem Titel vor.
7. Feld **„Marke“** und **„Größe“** bestimmen (auch hier werden populäre Marken vorgeschlagen).
8. Feld **„Zustand“** wählen (Auswahl aus: „Neu mit Etikett“, „Neu ohne Etikett“, „Sehr gut“, „Gut“, „Zufriedenstellend“).
9. **Farben** (maximal 2) und optional **Material** (maximal 3) aus vordefinierten Listen wählen.
10. Feld **„Preis“** antippen. Das System zeigt eine visuelle Preisempfehlung („Schnäppchen“, „Optimal“, „Premium“) sowie eine Liste mit ähnlich verkauften Artikeln.
11. **„Paketgröße“** wählen (Optionen: „Klein/Umschlag“, „Mittel/Schuhkarton“, „Groß/Umzugskarton“, „Schwer“).
12. Optional die kostenpflichtige Zusatzoption **„Push / Bump“** aktivieren.
13. Ganz unten auf **„Hinzufügen“** (bzw. „Upload“) tippen. Vor dem ersten Einstellen muss ggf. die Postleitzahl für die Steuerberechnung eingegeben werden (V7 03:13).
* **Zahl der Tipps:** 5 Tipps in V1, 7 Tipps in V5, 5 Tipps in V7, 9 Tipps in V19.

### Ablauf 2: Anzeige aufgeben (Kleinanzeigen App & Web)
*(Quellen: V4 00:14, V6 00:34, V8 00:38)*

1. Auf **„Anzeige aufgeben“** (App: mittlerer Reiter; Web: grüner Button oben rechts) tippen.
2. Anzeigenart via Radio-Button wählen: **„Ich biete“** (Verkauf) oder **„Ich suche“** (Kauf).
3. Medien hinzufügen: Auf das Kamera-Symbol tippen und bis zu 20 Bilder hochladen (erstes Bild wird automatisch als Galerie-/Titelbild definiert).
4. **„Titel“** eingeben (mindestens 10 Zeichen).
5. **„Kategorie“** festlegen (Vorschläge erfolgen automatisiert per KI anhand des Titels).
6. Produktdetails (z. B. Farbe, Zustand) via Dropdowns bestimmen.
7. **„Beschreibung“** ausfüllen (mindestens 10 Zeichen, maximal 4.000 Zeichen).
8. **„Preis“** eingeben und Preistyp festlegen: „Festpreis“, „VB“ (Verhandlungsbasis) oder „Zu verschenken“. Das System zeigt eine geschätzte Preisspanne für ähnliche Artikel an (V6 03:45).
9. **„Versandmethoden“** festlegen (z. B. DHL-Paket oder Hermes-Paket in verschiedenen Größen) und optional die „Direkt kaufen“-Funktion aktivieren.
10. Standortdaten eingeben: Postleitzahl (Pflichtfeld) und optional Straße/Hausnummer.
11. Name und Kontaktdaten überprüfen; Privatsphäre-Umschalter für Telefonnummer/Adresse aktivieren oder deaktivieren.
12. Optional Bezahl-Zusatzoptionen („Hervorheben“) wählen.
13. Auf den grünen/blauen Button **„Anzeige aufgeben“** tippen.
* **Zahl der Tipps:** 4 Formular-Tipps in V4, ca. 10 persönliche und System-Tipps in V8.

### Ablauf 3: Sicher bezahlen / Direktkauf einrichten (Kleinanzeigen)
*(Quellen: V12 00:21, V20 00:52)*

1. Über den Profil-Reiter „Meins“ auf **„Einstellungen“** zugreifen.
2. In der Navigation den Unterpunkt **„Zahlungen“** auswählen.
3. Bei „Auszahlungskonto (OPP)“ auf **„Einrichten“** oder „Deine Bankverbindung“ tippen.
4. Auf der externen Verifizierungsseite des Partners *Online Payment Platform (OPP)* das Land (Deutschland) und die Bank auswählen.
5. Name des Kontoinhabers sowie die IBAN eintragen.
6. Ein **Nachweisdokument** (Kontoauszug oder EC-Karten-Vorderseite; maximal 25 MB; Dateiformate: JPG, PNG, PDF, HEIC etc.) hochladen.
7. Daten absenden. Nach erfolgreicher Dokumentenprüfung durch den Support ist die „Direkt kaufen“-Funktion für eigene Anzeigen freigeschaltet.
* **Zahl der Tipps:** 5 Tipps in V12.

### Ablauf 4: Versandabwicklung & Etikettierung (Vinted)
*(Quellen: V9 05:24, V13 00:10, V17 01:56)*

1. Nach einem Verkauf den Transaktionschat oder den Bestellbereich **„Meine Bestellungen“** öffnen.
2. Auf die Schaltfläche **„Versandetikett herunterladen“** (bzw. „Get shipping label“) tippen.
3. Versandart wählen: Abholung an der eigenen Adresse (Kurier) oder Abgabe an einer Paketstation / einem Shop („Drop-off point“).
4. Etikett-Typ bestimmen: **„Digitales Etikett (QR-Code)“** zur Nutzung auf dem Smartphone oder **„Druckbares Etikett (PDF)“**.
5. Pflicht-Telefonnummer im Pop-up eingeben (V17 03:00).
6. PDF-Etikett generieren, herunterladen und ausdrucken.
7. Artikel transportsicher verpacken (Tipp: Verpackungsfotos vom Inhalt im Karton machen und über den Button „Add packaging photos“ hochladen, um sich gegen Transportschäden abzusichern).
8. Paket mit dem ausgedruckten Etikett versehen oder den QR-Code in der Postfiliale scannen lassen, um das Label drucken zu lassen.
9. Paket abgeben und stets die physische Quittung als Nachweis aufbewahren.
* **Zahl der Tipps:** ca. 10 Tipps in V9, 7 Tipps in V17.

### Ablauf 5: Artikel manuell als verkauft markieren (Vinted)
*(Quelle: V11 00:16)*

1. Den Profil-Reiter „Profile“ aufrufen und oben auf **„Meine Angebote anzeigen“** tippen.
2. Den aktiven Artikel aus der Liste auswählen.
3. Auf das Drei-Punkte-Menü-Symbol `...` (oben rechts) tippen.
4. Aus dem Menü die Option **„Als verkauft markieren“** (Mark as sold) wählen.
5. Im geöffneten Suchfeld nach dem Namen des Käufers suchen.
6. Das entsprechende Mitglied aus der Kontaktliste auswählen und bestätigen.
* **Zahl der Tipps:** 6 Klicks/Interaktionen im Video gezeigt.

### Ablauf 6: Anzeige als Vorlage speichern und wiederverwenden (Kleinanzeigen-Extension)
*(Quellen: V10 00:07, V18 00:11)*

1. In der Liste „Meine Anzeigen“ unter dem gewünschten Inserat auf den Button **„Speichern“** klicken (Bestätigungs-Banner „Anzeige erfolgreich gespeichert!“ erscheint).
2. Ein neues „Anzeige aufgeben“-Formular öffnen.
3. Auf der Erstellungsseite oben auf den Button **„Vorlagen öffnen“** oder das Dropdown **„Inventar“** klicken.
4. Die gewünschte Vorlage aus der Liste heraussuchen und auf **„Laden“** bzw. „Öffnen“ klicken.
5. Die Erweiterung befüllt das Formular (Titel, Kategorie, Zustand, Versand, Preis, Beschreibung, Bilder) vollautomatisch.
* **Zahl der Tipps:** 4 Klicks in V10, 2 Tipps in V18.

---

## Weitere Bildschirme

### 1. Profil- und Verwaltungsbildschirm (Vinted)
*(Quellen: V5 06:29, V11 00:21, V15 00:49)*
* **Kopfbereich:** Benutzername, Profilbild, erreichbare Abzeichen („Badges earned“), Link zu den Angeboten und ein Einladungsbanner („Freunde werben“).
* **Inserats-Übersicht:** Aufgeteilt in vier Reiter:
  * *Aktiv (Active):* Zeigt aktive Angebote mit Aufrufe- und Favoritenzahlen sowie die Option „Pushen“ (Bump).
  * *Ausgeblendet (Hidden):* Für Käufer unsichtbare Inserate.
  * *Entwürfe (Drafts):* Gespeicherte, unvollständige Angebote mit Button „Bearbeitung abschließen“.
  * *Verkauft (Sold).*
* **Profilmenü-Optionen:** Guthaben-Anzeige („Balance“), Meine Bestellungen („My orders“), Paket-Rabatte („Bundle discounts“), Urlaubsmodus, Spenden, Cookie-Einstellungen und Hilfe-Center.

### 2. Profil- und Einstellungsbildschirm (Kleinanzeigen)
*(Quellen: V6 04:48, V10 00:05, V12 00:28, V16 00:31, V20 00:11)*
* **Verkäuferprofil:** Name, Profilbild-Platzhalter, Registrierungsdatum („Aktiv seit...“), Nachhaltigkeits-Badge, Aktivitätsstatistiken (Antwortrate, übliche Antwortzeit) sowie erhaltene Vertrauens-Badges („TOP Zufriedenheit“, „Sehr freundlich“, „Sehr zuverlässig“, „Besonders nachhaltig“).
* **Einstellungsmenü (Seitenleiste/Liste):**
  * *Profilinformationen:* Name, Postleitzahl/Ort, gewerblicher/privater Anbieter.
  * *Kontoeinstellungen:* E-Mail-Adresse, verifizierte Telefonnummer, Passwort.
  * *Zahlungen:* Hinterlegtes Auszahlungskonto.
  * *Weitere Punkte:* Kleinanzeigen PRO/Pur (werbefreies Abo), Datenschutz, Benachrichtigungen, Design, Hilfe und Feedback.
* **Privatsphäre-Sektion:** Schalter für „Telefonnummer anzeigen“ und „Adresse vollständig anzeigen“ (beide standardmäßig ausgeschaltet).

### 3. Käuferschutz-Problembehebung (Kleinanzeigen)
*(Quelle: V16 00:32)*
* **Chat-Ebene:** Direkte Einblendung des Buttons „Ich habe ein Problem“ während einer aktiven Transaktion.
* **Support-Ebene (verschachtelt):** Falls der Chat-Button fehlt, führt ein Pfad über Profil („Meins“) $\rightarrow$ Zahnrad $\rightarrow$ „Hilfe und Feedback“ $\rightarrow$ „Hilfe & Support“ zu einem Formular, über welches der Support manuell kontaktiert werden kann.

### 4. Transaktions- und Auszahlungsübersicht (Kleinanzeigen)
*(Quelle: V3 00:58)*
* Mockup-Ansicht einer abgeschlossenen Transaktion mit dem Status „Geld ausgezahlt“ (grünes Häkchen).
* Genaue Aufschlüsselung der Summen (z. B. „Betrag 50,00 €“, „Versand 4,99 €“, „Gesamtbetrag 54,99 €“).
* Kurzer Erklärungstext: „Der Käufer hat den Artikel erhalten, dein Geld wurde ausgezahlt.“

---

## Einstieg und Bezahlseite

Die Plattformen finanzieren sich über optionale Verkäufer-Hervorhebungen, integrierte Käuferschutzgebühren für Käufer sowie Versandkostenbeteiligungen.

### 1. Vinted (Gebühren, Bumps, Käuferschutz)
*(Quellen: V1 02:27, V5 05:51/06:37, V7 00:33/02:49, V9 10:36, V15 00:20, V19 01:51)*
* **Einstiegs- und Einstellgebühren:** 100 % kostenlos für Verkäufer („with no fees“). Verkäufer erhalten bei einem Verkauf den exakten Verkaufspreis ohne Provisionsabzug auf ihr In-App-Guthabenkonto ausgezahlt.
* **Käuferschutz-Gebühr (vom Käufer zu zahlen):** 
  * *Wann:* Wird direkt auf der Produktseite und beim Checkout transparent aufgeschlagen (z. B. „+ €4.05 includes Buyer Protection“ bei 70,00 € Artikelpreis in V15; ca. 0,54 £ bei einem 2,99 £ Artikel in V5; ca. 1,00 $ Pauschale in V9).
* **Versandkosten (vom Käufer zu zahlen):**
  * *Preise:* Abhängig von der Paketgröße. Z. B. ab 1,75 £ (V5); ab 4,69 € (V15); kleine Artikel ca. 0,99 $, mittlere/große Artikel ca. 2,99 $ (V9).
* **Zusatzleistung für Verkäufer („Artikel pushen“ / „Bump“):**
  * *Wann:* Optional aktivierbar beim Erstellen oder Verwalten eines Artikels.
  * *Preise/Währungen:* ab 1,35 € (V1); ab 1,00 £ (V5); ab 1,51 $ (V7); ab 1,55 $ (V19).

### 2. Kleinanzeigen (Hervorhebungen, Käuferschutz)
*(Quellen: V6 04:17, V8 04:23, V10 00:06, V12 03:04, V14 00:17, V16 00:15, V18 00:09, V20 01:33)*
* **Einstiegs- und Einstellgebühren:** Das Inserieren im Standard-Tarif ist kostenlos (inklusive bis zu 20 Bildern).
* **Käuferschutz-Gebühr („Sicher bezahlen“, vom Käufer zu zahlen):**
  * *Wann:* Wird auf der Produktdetailseite direkt unter dem Preis ausgewiesen.
  * *Preise:* 4,10 € Käuferschutz-Gebühr bei 80,00 € Artikelpreis (V16); 13,38 € Gebühr bei 299,00 € Artikelpreis (V20).
* **Versandkosten (im Formular auswählbar):**
  * *Hermes Päckchen:* 3,70 € (Haftung bis 50 €) (V14).
  * *Hermes S-Paket:* 4,95 € (Haftung bis 500 €) (V14); Hermes M-Paket: 6,75 € bis 6,95 € (V12).
  * *DHL Paket 2kg:* 6,19 € (V14); DHL Paket 5kg: 7,00 € bis 7,49 € (V12).
* **Verkaufsbeschleuniger / Promotion-Preise für Verkäufer (*Widerspruch*):**
  Die Preise für Anzeigen-Hervorhebungen weichen in den Videos stark voneinander ab. Es existieren folgende Tarife (jeweils für 7 Tage Laufzeit, Galerie für 10 Tage):

| Option | Video 6 (Android) | Video 10 (Web) | Video 14 (iOS) | Video 18 (Web) | Video 8 (Web - alt) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Highlight** | 2,95 € | 3,95 € | 4,99 € | 7,19 € | 2,95 € |
| **Hochschieben** | 6,95 € | 2,95 € | 2,99 € | 2,29 € | 10,95 € |
| **Top-Anzeige** | 7,95 € | 9,95 € | 9,99 € | 14,29 € | 13,95 € |
| **Galerie** | – | 24,95 € | – | 14,29 € | 29,95 € |

  * *Abwägung:* Da Video 18 die aktuellste Web-Fassung und Video 14 die aktuellste mobile iOS-Fassung repräsentiert, gelten diese Preise als maßgeblich für die jeweiligen Endgeräte.

---

## Stärken und Beschwerden laut Videos

### Vinted
* **Stärken:**
  * **Automatisierung:** Zuverlässige automatische Kategorisierung und Markenvorschläge beim Erfassen des Titels (V1, V5).
  * **Preisfindung:** Hilfreiche Preistendenzen („Bargain“, „Optimal“, „Premium“) inklusive direkter Anzeige ähnlich verkaufter Artikel zur Orientierung (V1, V5).
  * **Datenschutz/Sicherheit beim Versand:** Papierloser Versand per In-App-QR-Code (kein eigener Drucker nötig) (V9). Option zum Hochladen von Verpackungsfotos zur Beweisabsicherung bei Transportschäden (V17).
  * **Komfort:** Automatische Entwurfs-Speicherung beim Verlassen des Formulars (V5).
* **Beschwerden / Hürden:**
  * **UX-Fehler:** Importierte Bilder werden in der App gelegentlich falsch herum (gedreht) dargestellt und müssen im Editor manuell korrigiert werden (V5).
  * **Datenschutz-Kritik:** Erzwungene Angabe der Telefonnummer für den Etikettendruck (V17 03:10).
  * **Systemstarre:** Automatisch generiertes negatives Feedback für den Verkäufer, falls dieser den Versand nicht exakt über das systemseitig bereitgestellte Etikett abwickelt (V13).
  * **Adressen-Bug:** Die automatische Adressprüfung bei Heim-Abholungen stürzt ab bzw. erzeugt Fehler, wenn ein Postfach (PO Box) als Adresse hinterlegt ist (V17 02:11).

### Kleinanzeigen
* **Stärken:**
  * **Formularkomfort:** KI-Kategorievorschläge und direkt im Formular eingeblendete übliche Preisspannen für die gewählte Kategorie (V6, V20).
  * **Vertrauen:** Prominente Vertrauens-Badges („TOP Zufriedenheit“, „Nachhaltig“) und genaue Angabe der Käuferschutzgebühr direkt im Inserat (V16, V20).
  * **Sicherheit:** Treuhandabwicklung schützt Verkäufer vor Rückbuchungen, Kreditkartenbetrug und ungerechtfertigten Käuferbeschwerden (V3). Der Standort lässt sich auf PLZ-Ebene beschränken (V4).
* **Beschwerden / Hürden:**
  * **UX-Bug:** Beim Speichern der Paketgröße im Versand-Modal wird der zuvor manuell eingetragene Artikelpreis im Hauptformular auf 0,00 € zurückgesetzt und gelöscht (V1 02:21).
  * **Verschachtelter Support:** Der Pfad zur Meldung von Transaktionsproblemen ist tief in den Untermenüs der Einstellungen vergraben (V16).
  * **Verzögerung:** Sicherheitsüberprüfungen führen dazu, dass neu eingestellte Inserate zeitweise nicht sofort online sind, sondern den Status „BALD ONLINE“ tragen (V8). Ggf. zusätzliche Verifizierungshürden bei der externen OPP-Plattform (V12).

---

## Empfehlungen für unsere App

1. **Zentrierter Schnellstart-Button:** Platzierung des primären Verkaufs-Buttons („Anzeige erstellen“) genau in der Mitte einer permanent sichtbaren 5-Reiter-Bottom-Navigation, um die Hürde zum Einstellen so gering wie möglich zu halten.
2. **Echtzeit-Formularerhalt bei Abbruch:** Implementierung einer automatischen Entwurfssicherung. Sobald ein Benutzer das Formular schließt, muss ein Popup-Dialog („Entwurf sichern?“) den Fortschritt retten, um Frust durch Datenverlust zu vermeiden.
3. **In-App-Fotobearbeitung:** Direkt in die Foto-Upload-Maske Werkzeuge zum schnellen Drehen (90-Grad-Schritte) und Zuschneiden integrieren, um fehlerhafte Bildausrichtungen aus dem Smartphone-Speicher direkt auszugleichen.
4. **Vermeidung von Daten-Resets:** Gewährleistung absoluter Datensicherheit innerhalb des Formulars. Das Öffnen von Modals (z. B. zur Auswahl von Versanddienstleistern oder Paketgrößen) darf niemals bereits ausgefüllte Felder wie den Artikelpreis zurücksetzen.
5. **Integrierte visuelle Preisfindung:** Direkt unter dem Preis-Eingabefeld eine dynamisch generierte Preisempfehlung (unterteilt in Spannen für schnellen Verkauf vs. Bestpreis) inklusive verlinkter Vorschaubilder bereits verkaufter, ähnlicher Artikel einblenden.
6. **Schadensschutz durch Verpackungsfotos:** Etablierung einer optionalen Funktion „Verpackungsfotos hinzufügen“ direkt im Versand-Dashboard. Verkäufer können den Zustand der Ware im offenen Karton dokumentieren, um sich gegen unberechtigte Transportschaden-Reklamationen zu schützen.
7. **Transparenter Support-Button im Chat:** Bei aktiven Treuhand-Zahlungen muss direkt im Transaktions-Chatverlauf ein gut sichtbarer Button „Problem melden“ platziert werden, um verschachtelte Support-Suchen im Einstellungsmenü zu verhindern.
8. **Echtheits- und Qualitätswarnungen beim Bilder-Upload:** Integration eines kurzen, freundlichen Popups direkt beim Klick auf „Fotos hochladen“, das den Nutzer an die Verwendung von Originalfotos (statt Stockfotos) erinnert und Tipps zur Belichtung gibt.

---

## Lücken

Die folgenden Aspekte des Verkaufsprozesses werden in keinem der ausgewerteten Videos visuell gezeigt oder behandelt:
* **Registrierungsprozess in der App:** Keines der Videos zeigt den vollständigen, ersten Registrierungs- und Verifizierungsvorgang Schritt für Schritt auf einem Mobiltelefon (Video 7 zeigt dies ausschließlich in der Desktop-Webansicht).
* **Support-Interaktion im Streitfall:** Es wird zwar gezeigt, wie man Probleme meldet (V16), der tatsächliche Ablauf, die Benutzeroberfläche und die Kommunikation mit dem Support während einer Schadensprüfung oder eines Käuferschutz-Falls fehlen völlig.
* **Gewerbliche Inserate:** Obwohl ein Umschalter für „Gewerbliche Anbieter“ im Einstellungsbereich sichtbar ist (V6), zeigt kein Video die abweichenden Formularfelder, Gebührenstrukturen oder Limits für gewerbliche Konten.
* **Wallet-Auszahlungsvorgang:** Die App-Ansicht und die genauen Schritte bei der Überweisung des Guthabens aus der In-App-Brieftasche (Wallet) auf ein reguläres Bankkonto werden nicht visuell dargestellt (nur mündliche Erwähnung in V9).
