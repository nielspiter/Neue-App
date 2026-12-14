# VPN · Video 5: WireGuard auf der Fritz!Box 7590 einrichten in unter 5 Minuten

Link: https://www.youtube.com/watch?v=WgGyk2zK-74 · Zweck: deutsch, WireGuard · ausgewertet 2026-12-14 16:47 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 23263 ein / 2740 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die Auswertung des Videos gemäß deinen Vorgaben.

---

## Steckbrief

* **Länge:** 04:06 (mm:ss)
* **Sprache:** Deutsch
* **Art:** Einrichtungstutorial / Anleitung
* **Sichtbares Datum / App-Fassung:** FRITZ!OS 7.57 (sichtbar bei 00:15 oben rechts: „FRITZ!OS: 7.57 - Version aktuell“); Anrufliste zeigt Daten vom 09./10. Nov (00:15).
* **Gerät:** Desktop-PC (Windows / Web-Browser für FRITZ!Box Web-Oberfläche), WireGuard Windows Client-App.
* **Gezeigte App(s):** FRITZ!Box Web-Oberfläche (FRITZ!OS 7.57), WireGuard Client für Windows (v0.5.3, (unsicher)).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:00** – Sprechender Moderator in beigefarbenem Hoodie auf schwarzem Bürostuhl vor weißer Wand und Regal mit Grafikkarten-Karton („ROG STRIX RTX 4070“).
2. **00:15** – FRITZ!Box 7590 Web-Oberfläche (Hauptseite „Übersicht“) im Browser.
3. **00:21** – Unterseite „Freigaben“ (Reiter „Portfreigaben“) in der FRITZ!Box Web-Oberfläche.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
* **Linke Hauptmenüleiste der FRITZ!Box-Oberfläche (00:15):** 10 Menüpunkte in folgender Reihenfolge:
  1. „Übersicht“ (Übersicht)
  2. „Internet“ (Internet)
  3. „Telefonie“ (Telefonie)
  4. „Heimnetz“ (Heimnetz)
  5. „WLAN“ (WLAN)
  6. „Smart Home“ (Smart Home)
  7. „NAS“ (NAS)
  8. „System“ (System)
  9. „Diagnose“ (Diagnose)
  10. „Assistenten“ (Assistenten)
* **Reiter im Bereich „Internet“ › „Freigaben“ (00:21):** 5 Reiter in folgender Reihenfolge:
  1. „Portfreigaben“ (Portfreigaben)
  2. „FRITZ!Box-Dienste“ (FRITZ!Box-Dienste)
  3. „DynDNS“ (DynDNS)
  4. „VPN (IPSec)“ (VPN (IPSec))
  5. „VPN (WireGuard)“ (VPN (WireGuard))

### Startseite von oben nach unten
* **FRITZ!Box Hauptseite „Übersicht“ (00:15):**
  * **Kopfzeile:** Logo „FRITZ!Box 7590“, Schaltflächen „MyFRITZ!“, „FRITZ!NAS“, Menüpunkt (Drei Punkte), Versionsangabe „FRITZ!OS: 7.57 - Version aktuell“.
  * **Hauptbereich links:** Kasten „Verbindungen und Anschlüsse“ (Internet, IPv6, WLAN, Telefonie, USB, NAS, Smart Home mit Statusanzeigen).
  * **Hauptbereich rechts oben:** Kasten „Anrufe“ (Liste der letzten Anrufe).
  * **Hauptbereich rechts unten:** Kasten „Komfortfunktionen“ (u. a. Anrufbeantworter, Zeitschaltung).
  * **Unten:** Grafische Übersicht „Vom Heimnetz genutzt“ (Geräte im 2,4 GHz / 5 GHz WLAN und LAN).

### Einstieg / Fragebogen Seite für Seite
* **Assistent „Willkommen im WireGuard-Assistenten“ (01:24):** Kein Fragebogen im klassischen Sinn, sondern ein 2-Optionen-Auswahlfenster:
  1. Radiobutton „Einzelgerät verbinden“ („Richten Sie eine WireGuard-Verbindung zu dieser FRITZ!Box für ein Smartphone, Tablet oder einen einzelnen Computer ein.“) – im Video gewählt.
  2. Radiobutton „Netzwerke koppeln oder spezielle Verbindungen herstellen“ („Richten Sie eine WireGuard-Verbindung zwischen zwei FRITZ!Box-Netzwerken, dieser FRITZ!Box und einem WireGuard-Server oder andere spezielle WireGuard-Verbindungen ein.“).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
**Einrichtung von WireGuard VPN auf der FRITZ!Box und Einrichtung des Clients (Insgesamt 6 Tipps im Video):**

1. **Schritt 1 (00:21–00:53):** In der FRITZ!Box unter „Internet“ › „Freigaben“ › „Portfreigaben“ alte/nicht mehr genutzte VPN-Portfreigaben (z. B. OpenVPN) entfernen.
   * *Tipp 1 (00:31):* Vorhandene Portfreigaben anderer VPN-Dienste löschen, da diese von der FRITZ!Box reserviert sein können und Konflikte verursachen.
2. **Schritt 2 (00:54–01:17):** DynDNS oder MyFRITZ! prüfen. Unter Reiter „DynDNS“ einen Dienst eintragen oder unter „Internet“ › „MyFRITZ!-Konto“ die MyFRITZ!-Funktion aktivieren.
   * *Tipp 2 (00:54):* Eine dynamische DNS-Adresse (DynDNS oder MyFRITZ!) ist zwingend erforderlich, damit die FRITZ!Box von außen erreichbar bleibt.
3. **Schritt 3 (01:18–01:23):** Reiter „VPN (WireGuard)“ anwählen und auf den Knopf „Verbindung hinzufügen“ (Verbindung hinzufügen) klicken.
4. **Schritt 4 (01:24–01:46):** Option „Einzelgerät verbinden“ auswählen und auf „Weiter“ klicken.
   * *Tipp 3 (01:26):* Für Laptops, Desktops oder Smartphones immer die Option „Einzelgerät verbinden“ nutzen.
5. **Schritt 5 (01:47–01:52):** Namen für die Verbindung im Textfeld „Name der WireGuard-Verbindung“ eingeben (im Video: „Flock“) und auf „Fertigstellen“ klicken.
6. **Schritt 6 (01:53–01:58):** Die Ausführung direkt an der FRITZ!Box bestätigen (Knopf an der FRITZ!Box drücken oder über angeschlossenes Telefon Code eintragen). Danach im Browser auf „OK“ klicken.
7. **Schritt 7 (01:59–02:37):** Einrichtungsfenster erscheint mit zwei Pfaden:
   * **Pfad A (Smartphone/Tablet):** QR-Code mit der WireGuard-App scannen.
     * *Tipp 4 (02:10):* Bei Smartphones/Tablets einfach die WireGuard-App öffnen, neue Verbindung hinzufügen und den angezeigten QR-Code abscannen.
   * **Pfad B (Desktop/Laptop):** Auf „Einstellungen herunterladen“ klicken und `.conf`-Datei speichern.
8. **Schritt 8 (02:38–03:00):** WireGuard Windows-Client öffnen.
   * *Tipp 5 (02:44):* Wenn in der WireGuard-App bereits eine gleichnamige Konfiguration existiert, muss die heruntergeladene Datei vor dem Import umbenannt werden.
   * Datei über „Tunnel hinzufügen“ auswählen und auf den Button „Aktiviert“ / „Aktivieren“ klicken.
9. **Schritt 9 (03:10–03:29):** Im Browser auf „Schließen“ klicken. Im Warnfenster „Zugangsdaten gesichert?“ auf „Weiter zur Übersicht“ klicken.
   * *Tipp 6 (03:24):* QR-Code abfotografieren und Konfigurationsdatei sofort speichern, da diese nach dem Verlassen der Seite aus Sicherheitsgründen nie wieder angezeigt werden.

### Ergebnis / Fortschritt / Verlauf
* **In der FRITZ!Box (03:29):** Unter „VPN (WireGuard)“ erscheint die erstelle Verbindung „Flock“ in der Liste mit Remote-Netzwerk `192.168.178.202`, Endpunkt-IP, Erstelledatum (`31.03.2024`) und Status-Icon.
* **Im WireGuard Windows Client (02:59):** Status wechselt auf „Aktiviert“, Übertragung zeigt gesendete und empfangene Datenpakete (Bytes).

### Einstellungen / Profil
* Unter „Internet“ › „MyFRITZ!-Konto“ (01:10) befindet sich die Einstellungsseite für die MyFRITZ!-Registrierung (E-Mail-Adresse, Status).

### Bezahlseite
* **Nicht im Video** (WireGuard und FRITZ!OS sind kostenlos / Open Source, wie der Sprecher bei 04:00 explizit erklärt).

### Konto / Anmeldung
* Der Login-Bildschirm der FRITZ!Box wird im Video nicht gezeigt (Browser startet direkt auf der eingeloggten Übersicht bei 00:15).
* Die Registrierungsmaske für ein MyFRITZ!-Konto wird bei 01:12 kurz eingeblendet (E-Mail-Feld).

### Stärken und Beschwerden
* **Stärken (im Video genannt/gezeigt):**
  * Schnelle und unkomplizierte Einrichtung in unter 5 Minuten (00:00).
  * Bequemes Anbinden von Mobilgeräten per QR-Code-Scan (02:18).
  * WireGuard ist Open Source und komplett kostenlos (03:57).
* **Beschwerden / Stolpersteine (im Video genannt/gezeigt):**
  * **Stolperstein 1 (00:44):** Alte VPN-Portfreigaben können die Funktion blockieren und müssen manuell gelöscht werden.
  * **Stolperstein 2 (00:54):** Erfordert zwingend eine externe Erreichbarkeit (DynDNS oder MyFRITZ!).
  * **Stolperstein 3 (01:53):** Physische Bestätigung per FRITZ!Box-Taste oder Telefoncode notwendig.
  * **Stolperstein 4 (02:44):** Namenskonflikte in der WireGuard-Client-Software, wenn Konfigurationsdateien denselben Namen tragen.
  * **Stolperstein 5 (03:11):** Einmalige Anzeige der Zugangsdaten / QR-Codes. Wer sie vor dem Verlassen der Seite nicht sichert, muss den Tunnel neu anlegen.

---

## Was für unsere App wichtig ist

1. **Zwei-Wege-Einrichtung anbieten (QR-Code vs. Datei):** Der direkte Wechsel zwischen QR-Code (für Mobilgeräte) und Dateiexport (`.conf` für Desktop) deckt alle Anwendungsfälle optimal ab.
2. **Warnung vor Einmal-Anzeige von Schlüsseln:** FRITZ!OS weist sehr deutlich darauf hin, dass private Schlüssel/QR-Codes nach dem Schließen nicht mehr einsehbar sind. In einer eigenen App sollte man Schlüssel entweder sicher im Keychain speichern oder den Nutzer explizit vor dem Schließen warnen.
3. **Physische/Zwei-Faktor-Bestätigung einplanen:** Beim Anlegen von VPN-Schnittstellen verlangt das System eine explizite Nutzerbestätigung (Hardware-Taste / Biometrie), was in der Menüführung als eigener Zwischenschritt einkalkuliert werden muss.
4. **Klarheit bei Namenskonflikten:** Wenn der Nutzer Tunnel importiert/anlegt, sollte die App doppelte Namen automatisch erkennen oder nummerieren (z. B. `Home-VPN (1)`), um Fehler beim Import zu vermeiden.
