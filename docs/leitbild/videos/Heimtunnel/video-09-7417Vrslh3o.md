# VPN · Video 9: VPN über Fritz!Box einrichten - Smartphone mit Fritzbox verbinden

Link: https://www.youtube.com/watch?v=7417Vrslh3o · Zweck: deutsch, IPSec · ausgewertet 2026-12-14 16:53 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 27721 ein / 2723 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die detaillierte Auswertung des Videos gemäß deinen Vorgaben.

---

## Steckbrief

* **Länge:** 04:55 (4 Minuten 55 Sekunden)
* **Sprache:** Deutsch
* **Art:** Tutorial / Schritt-für-Schritt-Anleitung
* **Sichtbares Datum / App-Fassung:** 
  * FRITZ!OS-Version im Webinterface: „FRITZ!OS: 07.28 - Version aktuell“ (04:11)
  * Datum in den Ereignis-Logs: 07.10.21 (7. Oktober 2021, 04:21)
  * iOS-Version: Nicht im Video genannt (englische System-Spracheinstellung)
* **Gerät:** PC / Web-Browser (Windows 10 mit Microsoft Edge) und iPhone (iOS)
* **Gezeigte App(s):** Microsoft Edge (FRITZ!Box Webinterface der FRITZ!Box 6590 Cable), iOS-Systemeinstellungen („Settings“).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:00** Moderator (Jan) steht im weißen T-Shirt mit dem Logo „JAN'S TECHNIK CHANNEL - TECHNIK FÜR DAHEIM“ an einem weißen Tisch und spricht in die Kamera.
2. **00:19** Einblendung des Kanallogos und Intros mit dem Text „JANS TECHNIK CHANNEL - TECHNIK FÜR DAHEIM!“.
3. **00:24** Moderator spricht erneut in die Kamera vor einer Wand mit Zahnrad-Bildern und einer bedruckten Kaffeetasse auf dem Tisch.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
* **FRITZ!Box Webinterface (01:43):** 3 Reiter oben im Bereich „FRITZ!Box-Benutzer“:
  1. „Benutzer“
  2. „Zusätzliche Bestätigung“
  3. „Apps“
* **iOS Einstellungen (03:14):** Keine klassische Reiter-Menüleiste vorhanden. Es handelt sich um die native iOS-Einstellungen-Listenansicht.

---

### Startseite von oben nach unten
* **FRITZ!Box Anmeldeseite (01:30):**
  * Header: Logo „FRITZ!“, Überschrift „FRITZ!Box 6590 Cable“
  * Box „Willkommen bei Ihrer FRITZ!Box“:
    * Hinweistext „Bitte melden Sie sich mit Ihrem Kennwort an.“
    * Eingabefeld „FRITZ!Box-Kennwort“
    * Link „Kennwort vergessen?“
    * Button „Anmelden“
* **FRITZ!Box Übersicht (04:11):**
  * Kopfbereich: Modell „FRITZ!Box 6590 Cable“, „Aktueller Energieverbrauch: 30 %“, „FRITZ!OS: 07.28 - Version aktuell“
  * Kachel „Verbindungen“: „Internet“ (verbunden seit 04.10.2021, 14:58 Uhr), „Telefonie“, „Fernzugang“ („Jan“)
  * Kachel „Anschlüsse“: „Kabel“, „LAN“, „WLAN“, „DECT“, „USB“
  * Kachel „Anrufe heute: 1“
  * Kachel „Anrufbeantworter heute: 0“
  * Kachel „Heimnetz aktiv: 24“
* **iOS „Settings“ (Startseite Einstellungen bei 03:14):**
  * Profilkachel: „JK Apple ID, iCloud, Media & Purchases“
  * Gruppe 1: „Airplane Mode“ (Flugmodus-Schalter), „Wi-Fi“ (WLAN-Name: „BLACK-BOX“), „Bluetooth“ („On“ / Ein), „Cellular“ (Mobilfunk), „Personal Hotspot“, „VPN“ („Not Connected“ / Nicht verbunden).
  * Gruppe 2: „Notifications“ (Mitteilungen), „Sounds & Haptics“ (Töne & Haptik), „Focus“ (Fokus), „Screen Time“ (Bildschirmzeit).
  * Gruppe 3: „General“ (Allgemein).

---

### Einstieg / Fragebogen Seite für Seite
* **Nicht im Video:** Es gibt keinen Fragebogen und keinen geführten App-Assistenten. Die Einrichtung erfolgt komplett manuell über das Router-Webinterface und die iOS-Systemeinstellungen.

---

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps

**Ersteinrichtung einer IPSec-VPN-Verbindung auf FRITZ!Box und iPhone (geschätzt ca. 17 Klicks/Tipps):**

1. **01:24 (1 Klick/Tipp):** Im Webbrowser die Adresse `fritz.box` aufrufen.
2. **01:31 (1 Klick/Tipp):** In das Feld „FRITZ!Box-Kennwort“ tippen und das Passwort eingeben.
3. **01:34 (1 Klick/Tipp):** Auf den Button „Anmelden“ tippen.
4. **01:39 (1 Klick/Tipp):** Im linken Hauptmenü auf den Menüpunkt „System“ tippen.
5. **01:42 (1 Klick/Tipp):** Auf den Unterpunkt „FRITZ!Box-Benutzer“ tippen.
6. **01:46 (1 Klick/Tipp):** Auf den Button „Benutzer hinzufügen“ tippen.
7. **01:49 (1 Klick/Tipp):** In das Feld „Benutzername“ tippen und Namen vergeben (im Video: „Jan“).
8. **01:52 (1 Klick/Tipp):** In das Feld „Kennwort“ tippen und ein Benutzer-Passwort eingeben.
9. **02:00 (1 Klick/Tipp):** Die Checkbox „VPN“ („VPN-Verbindungen zur FRITZ!Box können hergestellt werden.“) aktivieren.
10. **02:03 (1 Klick/Tipp):** Auf den Button „Übernehmen“ tippen.
11. **02:14–02:20 (1 Klick/Tipp):** Vorgang an einem verbundenen Telefon (z. B. FRITZ!Fon) durch Eingabe des angezeigten Tastencodes (`*16514*`) bestätigen.
12. **02:23 (1 Klick/Tipp):** Im Bestätigungs-Pop-up „Ausführung bestätigt“ auf den Button „OK“ tippen.
13. **02:32 (1 Klick/Tipp):** Im Hinweisfenster „VPN-Einstellungen wurden aktiviert“ auf den Button „OK“ tippen, um die Verbindungsdaten (Serveradresse, Shared Secret etc.) anzuzeigen.
14. **03:16 (1 Klick/Tipp):** Auf dem iPhone die Einstellungen („Settings“) öffnen und auf den Eintrag „VPN“ tippen.
15. **03:20 (1 Klick/Tipp):** Auf den Button „Add VPN Configuration...“ (VPN-Konfiguration hinzufügen) tippen.
16. **03:24–03:50 (ca. 2 Klicks/Tipps):** Konfigurationsdaten eingeben:
    * „Type“ von „IKEv2“ auf „IPsec“ umstellen.
    * „Description“ (Beschreibung): Name eingeben (z. B. „Fritz Home“).
    * „Server“: Serveradresse aus der FRITZ!Box einfügen.
    * „Account“: Benutzernamen („Jan“) eintragen.
    * „Password“: Benutzer-Passwort eintragen.
    * „Group Name“: Benutzernamen („Jan“) eintragen.
    * „Secret“: Den von der FRITZ!Box generierten IPSec-Schlüssel („Shared Secret“) einfügen.
    * Oben rechts auf „Done“ (Fertig) tippen.
17. **03:54 (1 Klick/Tipp):** Den Schieberegler bei „Status“ von Aus auf Ein schieben.

---

### Ergebnis / Fortschritt / Verlauf
* **03:56–04:00:** Status auf dem iPhone wechselt von „Connecting...“ auf „Connected“ (verbunden). In der Statusleiste oben rechts erscheint das Symbol „VPN“.
* **04:11:** Im FRITZ!Box-Webinterface steht unter „Übersicht“ -> „Verbindungen“ -> „Fernzugang“ der Benutzer „Jan“ mit einem grünen Statuspunkt.
* **04:21:** Unter „System“ -> „Ereignisse“ zeigt das Log-Buch den Eintrag: „VPN-Verbindung zu Jan wurde erfolgreich hergestellt.“

---

### Einstellungen / Profil
* **FRITZ!Box (01:43):** Benutzer- und Rechteverwaltung unter „System“ -> „FRITZ!Box-Benutzer“.
* **iOS (03:14):** System-VPN-Verwaltung unter „Settings“ -> „VPN“.

---

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
* **Nicht im Video:** Die VPN-Funktionalität ist fester, kostenfreier Bestandteil von FRITZ!OS. Es gibt keine Bezahlseite, Abonnements oder Preise.

---

### Konto / Anmeldung
* **01:30:** Anmeldung am Webinterface der FRITZ!Box mittels Anmeldekennwort.
* **01:46:** Erstellung eines individuellen Benutzerkontos („Benutzer hinzufügen“) mit Benutzername und Passwort für den VPN-Zugriff.

---

### Stärken und Beschwerden / Stolpersteine
* **Stolpersteine:**
  * **Zwei-Faktor-Bestätigung der Router-Hardware (02:07):** Beim Speichern von VPN-Rechten fordert FRITZ!OS eine Bestätigung an der Hardware (z. B. Tastencode an einem FRITZ!Fon oder Tastendruck am Router). Das kann den Einrichtungsfluss unterbrechen, wenn kein Telefon greifbar ist.
  * **Viele manuelle Datenübertragungen (02:34 & 03:24):** Serveradresse, IPSec Shared Secret, Gruppenname und Passwort müssen manuell per E-Mail/Messenger an das iPhone gesendet und dort in das Formular kopiert/eingetippt werden.
  * **Verwirrende Bezeichnungen unter iOS (03:42):** Für eine Standard-IPSec-Verbindung der FRITZ!Box muss in den iOS-Einstellungen das Feld „Group Name“ zwingend mit dem FRITZ!Box-Benutzernamen gefüllt werden und das Feld „Secret“ mit dem generierten IPSec-Schlüssel.

---

## Was für unsere App wichtig ist

1. **QR-Code-Statt-Kopieren:** Die manuelle Übertragung von Serveradresse, Shared Secret und Benutzernamen zwischen Web-Oberfläche und Mobilgerät ist extrem fehlerauslösend. Eine eigene App sollte VPN-Profile bevorzugt per QR-Code-Scan aktivieren.
2. **Klarheit bei Feldbezeichnungen:** NATIVE iOS-Dialoge nutzen technische Begriffe wie „Group Name“ und „Secret“, die nicht selbsterklärend sind. Eine eigene UI muss diese Felder verständlich benennen (z. B. „Pre-Shared Key / Verbindungsschlüssel“).
3. **Status-Feedback im Hauptscreen:** Sobald der VPN-Schieberegler aktiviert wird, braucht der Nutzer sofortiges Feedback über den Zwischenstatus („Connecting...“ vs. „Connected“) sowie eine visuelle Bestätigung im Header (VPN-Badge).
4. **Integration ohne 2FA-Hürden:** Wo möglich, sollte das Verbinden ohne externe Hardware-Bestätigungsschritte auskommen bzw. den Nutzer klar durch eventuelle Sicherheitsabfragen leiten.
