# VPN · Video 8: FritzBox IPsec VPN einrichten und zugriff via iPhone

Link: https://www.youtube.com/watch?v=qFdJKQiE0pY · Zweck: deutsch, IPSec iPhone · ausgewertet 2026-12-14 16:51 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 63370 ein / 3078 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die systematische Auswertung des YouTube-Videos gemäß Ihren Vorgaben für das App-Projekt (VPN / Heimtunnel).

---

## Steckbrief
* **Länge:** 11:26
* **Sprache:** Deutsch
* **Art:** Tutorial / Anleitung (Screencast mit Kamera-Einblendung des Sprechers)
* **Sichtbares Datum / App-Fassung:** FRITZ!OS 07.29 (01:17), iOS 15.2.1 (08:35)
* **Gerät:** PC-Webbrowser (FRITZ!Box Web-Oberfläche) & iPhone (iOS-Einstellungen & Safari)
* **Welche App(s) gezeigt werden:** Webbrowser Microsoft Edge / Chrome (FRITZ!Box Web-Oberfläche `fritz.box`), iOS System-App „Einstellungen“ (`Preferences`), iOS Webbrowser Safari.

---

## Prüfung
1. **00:00** – Der Sprecher sitzt vor dunklem Hintergrund mit beleuchtetem Regal und trägt ein schwarzes T-Shirt mit weißem „NASA“-Logo.
2. **00:24** – Einblendung des Kanal-Intros mit dem Text „#medic INFORMATION TECHNOLOGY Channel medic-daniel.de Video-Blog IT-Tutorials“.
3. **00:29** – Einblendung des Videotitels im Intro vor Wolkenhintergrund: „FritzBox IPsec VPN einrichten“.

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
* **FRITZ!Box Web-Oberfläche Hauptmenü (01:17, links vertikal, 12 Punkte):**
  1. „Übersicht“
  2. „Internet“
  3. „Telefonie“
  4. „Heimnetz“
  5. „WLAN“
  6. „Smart Home“
  7. „NAS“
  8. „Diagnose“
  9. „System“
  10. „Assistenten“
  11. „Info-LED“ (unsicher)
  12. „Inhalt“ / „Handbuch“ / „Tipps & Tricks“ (Fußzeile)
* **Unterpunkte unter „Internet“ (01:27, links vertikal):**
  1. „Online-Monitor“
  2. „Zugangsdaten“
  3. „Filter“
  4. „Freigaben“
  5. „MyFRITZ!-Konto“
  6. „DSL-Informationen“
* **Reiter unter „Internet > Freigaben“ (02:40, horizontal oben, 4 Reiter):**
  1. „Portfreigaben“
  2. „FRITZ!Box-Dienste“
  3. „DynDNS“
  4. „VPN“
* **iOS Einstellungen App (04:36, vertikale Liste):**
  * „Flugmodus“, „WLAN“, „Bluetooth“, „Mobilfunk“, „Persönlicher Hotspot“, „Mitteilungen“, „Töne & Haptik“, „Fokus“, „Bildschirmzeit“, „Allgemein“, „Kontrollzentrum“ u. a.

### Startseite von oben nach unten
* **FRITZ!Box Web-Oberfläche „Übersicht“ (01:17):**
  * Top-Leiste: FRITZ!Box-Logo, Modellbezeichnung „FRITZ!Box 7530“, Subheader mit FRITZ!OS-Version „FRITZ!OS: 07.29“.
  * Hauptbereich in Spalten:
    * Links: Verbindungsstatus („FRITZ!Box Produktiv“, Energieverbrauch, Internetverbindung, WLAN-Status).
    * Mitte: Anschlüsse (LAN, WLAN, USB), Anrufliste.
    * Rechts: Komfortfunktionen (Anrufbeantworter, MyFRITZ!-Dienst, Kindersicherung).
* **iOS Einstellungen Startseite (04:36):**
  * Suchleiste „Suchen“.
  * Benutzer-Profilkarte („Daniel Medic“, Apple-ID, iCloud, Medien & Käufe).
  * System-Einstellungsoptionen untereinander.

### Einstieg / Fragebogen Seite für Seite
* nicht im Video (Es gibt keinen App-Onboarding-Fragebogen; die Ersteinrichtung erfolgt manuell in den System-Menüs von Router und Smartphone).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
Die Hauptaufgabe ist das Einrichten einer IPsec-VPN-Verbindung zwischen der FRITZ!Box und einem iPhone.

#### Teil 1: FRITZ!Box Vorbereitung & MyFRITZ!-Adresse prüfen (01:24–02:35)
1. In der FRITZ!Box-Oberfläche auf „Internet“ (01:27) klicken.
2. Auf Unterpunkt „MyFRITZ!-Konto“ (01:29) klicken.
3. Prüfen, ob MyFRITZ!-Konto angemeldet ist und die kryptische „MyFRITZ!-Adresse“ (`...myfritz.net`) aktiv ist (01:58).

#### Teil 2: VPN-Benutzer in der FRITZ!Box anlegen (02:37–04:34)
4. Auf „Freigaben“ (02:38) klicken.
5. Auf den Reiter „VPN“ (02:40) klicken.
6. Auf die Schaltfläche „VPN-Verbindung hinzufügen“ (03:03) klicken.
7. Option „Fernzugang für einen Benutzer einrichten“ (03:07) wählen und unten rechts auf „Weiter“ (03:15) klicken.
8. Im Menü „System > FRITZ!Box-Benutzer“ auf die Schaltfläche „Benutzer hinzufügen“ (03:26) klicken.
9. Feld „Benutzername“ ausfüllen (im Video: „medic“) (03:31).
10. Feld „Kennwort“ ausfüllen (im Video: „Fritz1234“) (03:40).
11. Kontrollkästchen ganz unten bei „VPN“ (03:45) aktivieren („VPN-Verbindungen zur FRITZ!Box können hergestellt werden“).
12. Unten rechts auf „Übernehmen“ (03:50) klicken.
13. Im Hinweisfenster „VPN-Einstellungen wurden aktiviert“ auf „OK“ (04:20) klicken.
14. Das Pop-up-Fenster „VPN-Einstellungen“ erscheint mit den notwendigen Zugangsdaten (Server/Host, IPsec-Gruppenname, IPsec-Schlüssel/Shared Secret, Benutzername, Passwort) (04:21).

#### Teil 3: IPsec-VPN im iPhone einrichten (04:35–07:44)
15. Auf dem iPhone die App „Einstellungen“ öffnen (04:36).
16. Auf den Menüpunkt „Allgemein“ (05:02) tippen.
17. Ganz nach unten scrollen und auf „VPN und Geräteverwaltung“ (05:11) tippen.
18. Auf die Zeile „VPN“ (05:17) tippen.
19. Auf „VPN hinzufügen...“ (05:20) tippen.
20. Auf die Zeile „Typ“ tippen und von „IKEv2“ auf „IPsec“ (05:29) umstellen, danach zurück zu „Konfiguration“.
21. Feld „Beschreibung“ ausfüllen (im Video: „FritzVPN“) (05:43).
22. Feld „Server“ ausfüllen (Eingabe der MyFRITZ!-Adresse `...myfritz.net`) (06:04).
23. Feld „Account“ ausfüllen (Eingabe des Benutzernamens, z. B. „medic“) (06:21).
24. Feld „Passwort“ ausfüllen (Eingabe des Kennworts, z. B. „Fritz1234“) (06:33).
25. Feld „Gruppenname“ ausfüllen (im Video identisch mit Benutzername: „medic“) (06:59).
26. Feld „Shared Secret“ ausfüllen (Einfügen des „IPsec-Schlüssel / Shared Secret“ aus der FRITZ!Box) (07:08).
27. Oben rechts auf „Fertig“ (07:39) tippen.

#### Teil 4: VPN-Verbindung aktivieren und testen (07:45–09:41)
28. Bei der neu erstellten Verbindung „FritzVPN“ den Schieberegler bei „Status“ auf Ein stellen (07:49).
29. Prüfen, ob der Status auf „Verbunden“ umschaltet (07:50).
30. Safari-Browser öffnen und die lokale IP-Adresse der FRITZ!Box (`192.168.11.1`) aufrufen (08:03).
31. Webseite `wieistmeineip.de` auf dem iPhone (08:35) und auf dem PC (09:32) aufrufen, um zu überprüfen, ob beide Geräte dieselbe öffentliche IP-Adresse anzeigen.

* **Zahl der Tipps/Interaktionen für die Kernaufgabe:** ca. 31 Klicks, Taps und Tastatureingaben.

### Ergebnis / Fortschritt / Verlauf
* Im iOS-Einstellungen-Screen unter VPN wechselt der Status-Schieberegler auf grün und zeigt den Text „Verbunden“ (07:50).
* In der iOS-Statusleiste oben rechts wird für einen kurzen Moment ein kleines rechteckiges Symbol „VPN“ (07:53) eingeblendet.
* Der Aufruf der internen Router-IP-Adresse (`192.168.11.1`) im Mobile Safari lädt erfolgreich die FRITZ!Box-Anmeldeseite aus der Ferne/dem Heimnetz (08:04).
* Der Test über die externe Webseite `wieistmeineip.de` zeigt auf iPhone und PC exakt dieselbe IPv4-Adresse (`217.92.244.181`) (08:40 / 09:33).

### Einstellungen / Profil
* **FRITZ!Box:** Benutzer-Profilverwaltung unter „System > FRITZ!Box-Benutzer“ (03:17).
* **iPhone:** Manuelle VPN-Profilverwaltung unter „Einstellungen > Allgemein > VPN und Geräteverwaltung > VPN“ (05:11).

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
* nicht im Video (Es wird keine Bezahlseite gezeigt; die gezeigten Funktionen nutzen kostenlose Bordmittel von AVM FRITZ!OS und Apple iOS).

### Konto / Anmeldung
* **MyFRITZ!-Konto:** Registrierung/Anmeldung in der FRITZ!Box unter „Internet > MyFRITZ!-Konto“ (01:29) zur Nutzung des kostenlosen DynDNS-Dienstes.
* **FRITZ!Box-Benutzerkonto:** Anlegen eines lokalen Benutzers („medic“) mit gesetztem Haken bei „VPN“ (03:28).

### Stärken und Beschwerden
* **Stärken:**
  * Keine zusätzliche Drittanbieter-App auf dem iPhone erforderlich.
  * Tunnelung des gesamten Datenverkehrs sowie lokaler Zugriff auf Heimnetz-Geräte (z. B. Synology NAS, Router-Oberfläche).
* **Stolpersteine / Beschwerden:**
  * Der lange, kryptische MyFRITZ!-Servername (`...myfritz.net`) sowie der sehr lange IPsec Shared Secret Key müssen händisch vom PC-Bildschirm auf das Smartphone übertragen/abgetippt werden (im Video beholfen über Notizen-App/Copy-Paste) (06:10).
  * Hinweistext/Warnung des Sprechers (10:35): Manche öffentlichen WLAN-Hotspots (z. B. in Hotels) blockieren das IPsec-Protokoll, sodass kein Tunnel aufgebaut werden kann.

---

## Was für unsere App wichtig ist
1. **Hohe Hürde bei manueller Konfiguration:** Die Einrichtung von IPsec über die nativen iOS-Systemeinstellungen erfordert viele Einzelfelder (Server, Account, Passwort, Gruppenname, Shared Secret). Für eine eigene App bedeutet dies: Ein automatisierter Import (z. B. via Konfigurationsprofil oder QR-Code) bietet gegenüber der nativen iOS-Einrichtung einen enormen UX-Vorteil.
2. **Klarer Status-Indikator:** Da iOS das „VPN“-Icon in der Statusleiste bei neueren iPhones teils schnell wieder ausblendet (07:53), muss eine eigene App den Verbindungszustand („Verbunden“ / „Getrennt“) und die aktuelle IP-Adresse innerhalb der App-Startseite unmissverständlich darstellen.
3. **DynDNS-/Host-Auflösung:** Heimtunnel-Lösungen benötigen zwingend eine dynamische DNS-Adresse (wie MyFRITZ!). Die UX einer eigenen App sollte diesen Einrichtungsschritt verständlich erklären oder direkt integrieren.
4. **Fallback-Hinweise bei Protokoll-Sperren:** Da klassisches IPsec in manchen Gast-WLANs/Hotspots gesperrt wird (10:35), sollte ein App-Konzept entweder modernere Protokolle (wie WireGuard) nutzen oder dem Anwender bei Verbindungsfehlern verständliche Diagnose-Hinweise liefern.
