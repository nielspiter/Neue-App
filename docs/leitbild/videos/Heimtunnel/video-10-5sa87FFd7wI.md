# VPN · Video 10: VPN: Mit Smartphone von unterwegs auf die FRITZ!Box

Link: https://www.youtube.com/watch?v=5sa87FFd7wI · Zweck: deutsch, unterwegs · ausgewertet 2026-12-14 16:54 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 35012 ein / 3260 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die sachliche Auswertung des Videos gemäß deinen Vorgaben und Regeln.

---

## Steckbrief

* **Länge:** 06:15 Minuten (00:00 bis 06:15)
* **Sprache:** Deutsch
* **Art:** Anleitungs- / Tutorial-Video („Frag FRITZ!“-Format von AVM)
* **Sichtbares Datum / App-Fassung:** FRITZ!OS 07.12 (00:43); MyFRITZ!App für Android (04:49); iOS-Version nicht explizit genannt (iOS 12/13 Optik, unsicher).
* **Gerät:** PC/Laptop (Windows 10 Web-Browser), Apple iPhone (rot, iOS), Samsung Smartphone (silber, Android).
* **Gezeigte Apps / Oberflächen:** FRITZ!Box Weboberfläche im Laptop-Browser, iOS-Systemeinstellungen, iOS Safari Browser, Android MyFRITZ!App.
* **Ablage-Pfad:** `docs/leitbild/videos/Heimtunnel/`

---

## Prüfung

1. **00:01** Moderator in rot-weißem Poloshirt steht vor einer gelochten Produktwand mit AVM-Geräten und Kabeln, hält ein rotes Smartphone.
2. **00:20** Einblenden der Zuschauerfrage in einer Sprechblase: „Sabine vor einer Woche: Wie kann ich mein Smartphone mit einem VPN verbinden, um auf die FRITZ!Box zugreifen zu können?“
3. **00:41** Bildschirmansicht der FRITZ!Box-Weboberfläche auf einem Laptop („Lochwand Übersicht“, FRITZ!OS 07.12).

---

## Befunde

### Menüleiste (Zahl, Namen, Reihenfolge der Reiter)
* **FRITZ!Box Weboberfläche (00:41):** Vertikale Menüleiste links mit 9 Hauptpunkten:
  1. „Übersicht“ (00:41)
  2. „Internet“ (00:52)
  3. „Heimnetz“ (01:54)
  4. „WLAN“ (01:54)
  5. „DECT“ (01:54)
  6. „Diagnose“ (01:54)
  7. „System“ (02:40)
  8. „Assistenten“ (01:54)
  9. „Ausfallschutz“ / Unterpunkte je nach Menü.
* **MyFRITZ!App Android (04:56):** Hamburger-Menü (links oben) mit 8 Menüpunkten:
  1. „Nachrichten“ (04:56)
  2. „FRITZ!NAS“ (04:56)
  3. „FRITZ!Box“ (04:56)
  4. „Heimnetz“ (04:56)
  5. „Smart Home“ (04:56)
  6. „Komfortfunktionen“ (04:56)
  7. „Einstellungen“ (04:56)
  8. „Feedback geben“ (04:56)
* **iOS Systemeinstellungen (03:21):** Vertikale Systemliste, darin der Pfad „Einstellungen“ -> „Allgemein“ -> „VPN“ (03:23–03:27).

### Startseite von oben nach unten
* **FRITZ!Box Web-Oberfläche (00:41):** Top-Leiste blau mit Gerätename „Lochwand“, Reitern „FRITZ!NAS“, „MyFRITZ!“ sowie 3-Punkte-Menü. Darunter Produktinfo „FRITZ!OS: 07.12 - Version aktuell“, Kacheln/Blöcke für „Anschlüsse“, „Vom FRITZ!Box-Komfort profitieren“, „Verbindungen“, „Anrufverlauf“, „Heimnetz“.
* **MyFRITZ!App Android (04:51):** Top-Leiste blau mit App-Titel „Nachrichten“, darunter Reiter „Anrufe“, „Ereignisse“. Hauptfläche zeigt Sprechblasen-Icon mit Text „Keine Nachrichten in den letzten 7 Tagen“ und Button „Ältere Nachrichten anzeigen“.

### Einstieg / Fragebogen Seite für Seite
* Nicht im Video (kein Registrierungs- oder Abfrage-Fragebogen bei Erstinstallation gezeigt).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps

#### Vorbereitung FRITZ!Box Weboberfläche (00:41–03:11) – 7 Schritte, 5 Tipps:
1. **00:45** In der Weboberfläche oben rechts auf die 3 Punkte tippen und Schalter „Erweiterte Ansicht“ aktivieren (*Tipp 1: Nur so werden alle VPN-Optionen sichtbar*).
2. **00:52** Auf „Internet“ -> „Online-Monitor“ klicken und „IP-Adresse“ prüfen (*Tipp 2: IP muss öffentlich aus dem Internet erreichbar sein, z. B. prüfen via `ping.eu`*).
3. **01:16** Auf „Internet“ -> „MyFRITZ!-Konto“ gehen und Konto mit E-Mail aktivieren (*Tipp 3: Der feste MyFRITZ!-Name gleicht dynamische IP-Änderungen aus*).
4. **01:54** Auf „Heimnetz“ -> „Netzwerk“ -> „Netzwerkeinstellungen“ -> „IPv4-Adressen“ klicken (02:04).
5. **02:08** Das heimische Subnetz von Standard `192.168.178.1` auf z. B. `192.168.188.1` ändern (*Tipp 4: Verhindert Subnetz-Konflikte, wenn man unterwegs aus einem fremden FRITZ!Box-WLAN zugreift*).
6. **02:27** Auf „Internet“ -> „Freigaben“ -> Reiter „VPN“ klicken, dann „VPN-Verbindung hinzufügen“ (02:31) -> „Fernzugang für einen Benutzer einrichten“ wählen (02:34).
7. **02:49** In der Benutzerverwaltung („System“ -> „FRITZ!Box-Benutzer“) beim gewünschten Benutzer auf Bearbeiten (Stift) klicken, ganz unten Haken bei „VPN“ („VPN-Verbindungen zur FRITZ!Box können hergestellt werden.“) setzen (02:53) und auf „Übernehmen“ klicken. Pop-up-Dialog mit „OK“ bestätigen (03:04), um die ausführliche Konfigurationsanleitung einzusehen (*Tipp 5: Zugangsdaten wie Shared Secret direkt für die Smartphone-Eingabe bereithalten*).

#### Variante A: Einrichtung iOS / iPhone Native IPsec VPN (03:12–04:35) – 8 Schritte, 4 Tipps:
1. **03:20** Auf dem iPhone „Einstellungen“ öffnen.
2. **03:23** Auf „Allgemein“ tippen.
3. **03:27** Auf „VPN“ tippen.
4. **03:34** Auf „VPN hinzufügen...“ tippen.
5. **03:37** Auf „Typ“ tippen und von vorausgewähltem „IKEv2“ auf „IPsec“ umstellen (*Tipp 6: Wichtiger Stolperstein, FRITZ!OS nutzt hier IPsec*).
6. **03:48** Felder ausfüllen: „Beschreibung“ (z. B. FRITZ!Box), „Server“ (MyFRITZ-Adresse), „Account“ (Benutzername), „Passwort“, „Group Name“ / „Shared Secret“ (*Tipp 7: Exakte Tipparbeit nötig*).
7. **04:15** Schalter „Status“ von „Nicht verbunden“ auf EIN („Verbunden“) stellen.
8. **04:18** Prüfen, ob in der Statusleiste oben das Icon „VPN“ erscheint (*Tipp 8: Nachweis der aktiven Tunnelverbindung*). Danach im Browser via IP (`192.168.188.1`) auf die FRITZ!Box zugreifen (04:23).

#### Variante B: Einrichtung Android via MyFRITZ!App (04:49–05:19) – 6 Schritte, 3 Tipps:
1. **04:49** MyFRITZ!App auf dem Android-Gerät öffnen (*Tipp 9: Gerät muss für die Ersteinrichtung im heimischen WLAN verbunden sein*).
2. **04:56** Hamburger-Menü öffnen und auf „Heimnetz“ tippen.
3. **05:00** Auf den blauen Button „HEIMNETZVERBINDUNG EINRICHTEN“ tippen.
4. **05:04** Im Pop-up „Heimnetzverbindung einrichten“ auf „EINRICHTEN“ tippen.
5. **05:06** Bildschirmanweisung für „Zusätzliche Bestätigung“ ausführen: Entweder Tastenanschluss wählen oder Taste an der FRITZ!Box drücken (05:11) (*Tipp 10: Physische Sicherheitsbestätigung an der Hardware erforderlich*).
6. **05:15** Bestätigungsscreen mit grünem Haken („Einrichtung bestätigt“) sehen und auf „BEENDEN“ tippen. Anzeige wechselt auf „Sie sind zuhause“ (05:18).

*Gesamtzahl der Tipps im Video:* 10 konkrete Schritte-Tipps / Hinweise gezählt.

### Ergebnis / Fortschritt / Verlauf
* **iOS:** Unter „Einstellungen“ -> „VPN“ steht Status auf grün „Verbunden“ (04:16) und in der iPhone-Statusleiste oben links/rechts erscheint das Text-Symbol „VPN“ (04:18).
* **Android MyFRITZ!App:** Anzeige schaltet auf eine Weltkugel-Grafik mit Haus und Text „Sie sind zuhause“ sowie der Einblendung „Heimnetzverbindung erfolgreich eingerichtet“ (05:18).

### Einstellungen / Profil
* **FRITZ!Box Weboberfläche:** Unter „System“ -> „FRITZ!Box-Benutzer“ (02:40) Verzeichnis der angelegten Konten (z. B. „Gordon“) mit Rechtevergabe für VPN, Smart Home, FRITZ!Box-Einstellungen und Zugriffsrechte aus dem Internet.

### Bezahlseite
* Nicht im Video (sämtliche gezeigte Funktionen und Apps sind kostenfreie Bestandteile der AVM FRITZ!Box).

### Konto / Anmeldung
* **MyFRITZ!-Konto:** Unter „Internet“ -> „MyFRITZ!-Konto“ (01:17) Eingabefeld für E-Mail-Adresse („Ihr MyFRITZ!-Konto“: `avm.fritz.talk@gmail.com`).
* **Mobile Anmeldung:** Im Safari-Browser auf dem iPhone (04:24) Weboberfläche „FRITZ!Box 7590“ mit Text „Bitte melden Sie sich mit Ihrem Kennwort an“ und Input-Feld „Kennwort“ sowie Button „Anmelden“.

### Stärken und Beschwerden
* **Stärken:**
  * Die MyFRITZ!App unter Android richtet den VPN-Tunnel vollautomatisch per Knopfdruck („HEIMNETZVERBINDUNG EINRICHTEN“) ohne manuelle IP-/Schlüsseleingabe ein (05:00).
  * FRITZ!OS generiert eine fertige Kopiervorlage/Textanleitung mit allen benötigten Serveradressen und Keys für iOS/Android (03:06).
* **Beschwerden / Stolpersteine (im Video angesprochen):**
  * *Subnetz-Konflikt (01:44):* Wenn das Heimatnetz und das Auslands-/Freunde-WLAN dieselbe IP-Range nutzen (`192.168.178.x`), bricht die VPN-Verbindung ab / funktioniert nicht.
  * *Falscher VPN-Typ unter iOS (03:37):* iOS setzt standardmäßig „IKEv2“, was manuell zwingend auf „IPsec“ geändert werden muss, sonst schlägt der Verbindungsaufbau fehl.
  * *Tippaufwand & Fehleranfälligkeit (03:57):* Manuelles Abtippen von kryptischen Shared Secrets/Schlüsseln auf dem Smartphone-Bildschirm.

---

## Was für unsere App wichtig ist

1. **Automatisierte Ein-Klick-Einrichtung bevorzugen:** Das Video zeigt deutlich den extremen UX-Unterschied zwischen manuellem Abtippen von Server-IPs/Shared Secrets in den iOS-Systemeinstellungen (03:48) und dem 1-Klick-Button der MyFRITZ!App (05:00). Für unsere eigene App *Heimtunnel* sollte die Ersteinrichtung so weit wie möglich über automatisierte Profile oder QR-Code-Scans erfolgen.
2. **Subnetz-Konflikt-Warnung einbauen:** Der Wechsel der Heim-IP (weg von Standard `192.168.178.1`) ist einer der wichtigsten Stolpersteine für Endanwender (01:44). Unsere App sollte das lokale Subnetz automatisch auslesen und den Nutzer frühzeitig warnen, falls ein IP-Konflikt droht.
3. **Klarer Status-Indikator:** Sobald der Tunnel steht, benötigt die App ein unmissverständliches visuelles Feedback (wie das „Sie sind zuhause“-Banner mit Weltkugel-Icon bei AVM, 05:18), damit der Nutzer sofort erkennt, ob der gesamte Datenverkehr geschützt wird.
4. **Unterscheidung der Routing-Modi erklären:** Der Moderator erklärt den Unterschied zwischen reinem Heimnetz-Zugriff (Smart Home/NAS) und vollständigem Internet-Tunneling (z. B. für sicheres Online-Banking im öffentlichen WLAN, 05:41–05:57). Unsere App sollte dem Nutzer transparent anzeigen, ob *alle* Datenpakete durch den Heimtunnel fließen („Full Tunnel“) oder nur lokale Heimnetz-Anfragen („Split Tunnel“).
