# VPN · Video 4: VPN einrichten mit WireGuard [FritzBox Tutorial]

Link: https://www.youtube.com/watch?v=D0lNuJDtRQs · Zweck: deutsch, WireGuard · ausgewertet 2026-12-14 16:46 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 26611 ein / 2339 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die Auswertung des Videos gemäß den vorgegebenen Kriterien und Regeln für das Projekt **Heimtunnel** (Ablage: `docs/leitbild/videos/Heimtunnel/`).

---

## Steckbrief
* **Länge:** 04:41 Minuten
* **Sprache:** Deutsch
* **Art:** Tutorial / Einrichtungsanleitung
* **Sichtbares Datum / Version:** 03.03.2024 (Datum in der Windows-Taskleiste unten rechts bei 00:23 visible); FRITZ!OS auf einer „FRITZ!Box 6660 Cable“ (00:34)
* **Gerät:** PC (Windows 11, Chrome-Browser, Windows-Eingabeaufforderung/CMD, WireGuard Windows-App) sowie iPhone (iOS mit WireGuard-App)
* **Gezeigte App(s):** FRITZ!Box Web-Oberfläche (FRITZ!OS), WireGuard (iOS-App), WireGuard (Windows-App), Windows Eingabeaufforderung (`cmd.exe`)

---

## Prüfung
Die ersten drei sichtbaren Dinge im Video:
1. **00:00** – Der Sprecher (Luis) ist in einem kreisförmigen Video-Ausschnitt mittig vor weißem/hellem Hintergrund zu sehen.
2. **00:06** – Das rote/gelbe Logo „FRITZ!“ wird oben rechts im Kreis eingeblendet.
3. **00:23** – Ein Windows-Desktop mit Strand/Palmen-Hintergrundbild und einem geöffneten schwarzen CMD-Fenster („Eingabeaufforderung“) erscheint.

---

## Befunde

### Menüleiste / Navigation
* **FRITZ!Box Web-Oberfläche (01:24):** Vertikales Hauptmenü am linken Bildschirmrand mit den Punkten:
  * „Übersicht“ *(Hauptseite)*
  * „Internet“ *(aufgeklappt)*
  * „Telefonie“
  * „Heimnetz“
  * „WLAN“
  * „Smart Home“
  * „DVB-C“
  * „Diagnose“
  * „System“
  * Horizontaler Reiter-Bereich unter „Internet“ › „Freigaben“ (01:27): „Portfreigaben“, „FRITZ!Box-Dienste“, „DynDNS“, „VPN (IPSec)“, „VPN (WireGuard)“.
* **WireGuard App auf dem iPhone (03:09):**
  * Kopfzeile mit „Einstellungen“ (links oben), „WireGuard“ (Titel mittig) und einem „+“-Symbol (rechts oben).
  * Menü nach Tippen auf „+“ (03:21): Auswahlmenü von unten mit den Optionen „Aus Datei oder Archiv“, „Aus QR-Code“, „Eingabe von Grund auf“.
* **WireGuard App auf Windows (04:09):**
  * Fenster mit linker Seitenleiste für Tunnel-Liste, Button „Tunnel hinzufügen“ unten links und rechte Detailansicht.

### Startseite
* **FRITZ!Box Startseite („Übersicht“, 00:34 / 01:23):**
  * Zeigt von oben nach unten: Modellbezeichnung „Modell: FRITZ!Box 6660 Cable“, Auslastung, Verbindungsstatus (Internet, Telefonie, WLAN, Smart Home), Anschlüsse sowie Komfortfunktionen.
* **WireGuard iPhone App Startseite (03:16):**
  * Liste der gespeicherten Tunnel-Verbindungen („Fritzbox“, „hosting“, „hosting.de“, „uo“) jeweils mit einem Kippschalter (Toggle) rechts neben dem Namen.

### Einstieg / Fragebogen
* Nicht im Video (es gibt keinen Registrierungs-Fragebogen; der Einrichtungs-Assistent in der FRITZ!Box startet direkt bei Klick auf „Verbindung hinzufügen“).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps / Klicks
**Aufgabe:** WireGuard-VPN in der FRITZ!Box einrichten und auf iPhone und PC verbinden.

1. **00:38** – Browser öffnen und `fritz.box` oder IP-Adresse aufrufen (Ermittlung der IP bei 00:47 in CMD via `ipconfig` unter „Standardgateway“: `192.168.178.1`). *(ca. 3–4 Tastatur-/Mauseingaben)*
2. **01:17** – FRITZ!Box-Passwort eingeben und auf „Anmelden“ klicken. *(2 Aktionen)*
3. **01:24** – Im linken Menü auf „Internet“ (01:24), dann „Freigaben“ (01:26) und oben auf den Reiter „VPN (WireGuard)“ (01:27) klicken. *(3 Klicks)*
4. **01:44** – Auf den Button „Verbindung hinzufügen“ klicken. *(1 Klick)*
5. **01:50** – Im „WireGuard-Assistenten“ die Option „Einzelgerät verbinden“ auswählen und auf „Weiter“ klicken. *(2 Klicks)*
6. **02:04** – Name für die Verbindung eingeben (im Video: „Luis“) und auf „Fertigstellen“ klicken. *(2 Aktionen)*
7. **02:10** – Bestätigungs-Aufforderung der FRITZ!Box: Der Sprecher steht auf und drückt physisch eine Taste direkt an der FRITZ!Box-Hardware (02:24–02:44). Danach auf dem Bildschirm auf „OK“ klicken (02:49). *(1 physischer Druck + 1 Klick)*
8. **02:57** – Bildschirm zeigt Erfolg an mit einem QR-Code für „Smartphone oder Tablet“ sowie dem Button „Einstellungen herunterladen“ für „Desktop oder Laptop“. *(0 Klicks)*
9. **03:09–03:37 (iPhone-Einrichtung):**
   * WireGuard-App auf dem iPhone öffnen (03:11). *(1 Tipp)*
   * Oben rechts auf das „+“-Symbol tippen (03:17). *(1 Tipp)*
   * „Aus QR-Code“ wählen (03:21). *(1 Tipp)*
   * Kamera auf den PC-Bildschirm richten und QR-Code scannen (03:28). *(1 Aktion)*
   * Name für den Tunnel auf dem Handy vergeben und speichern (03:34). *(2 Tipps)*
10. **03:58–04:15 (PC-Einrichtung):**
    * In der FRITZ!Box auf „Einstellungen herunterladen“ klicken (03:58), um die `.conf`-Datei zu speichern. *(2 Klicks)*
    * WireGuard Windows-App öffnen (04:05), auf „Tunnel hinzufügen“ klicken (04:09), heruntergeladene Datei auswählen und öffnen (04:13). *(3 Klicks)*

*Gesamtzahl der Aktionen/Klicks für die komplette Einrichtung:* ca. 25 Schritte/Tipps.

### Ergebnis / Fortschritt / Verlauf
* **03:42:** In der FRITZ!Box-Tabelle unter „VPN (WireGuard)“ erscheint die neu erstelle Verbindung „Luis“ mit einem grünen Statuspunkt, der IP-Adresse und der Spalte „Letzte Aktivierung“.
* **03:16 / 04:17:** In der WireGuard-App (iOS sowie Windows) wird die Verbindung als schaltbares Profil in der Liste aufgeführt.

### Einstellungen / Profil
* **03:54:** In der FRITZ!Box unter „WireGuard-Einstellungen Ihrer FRITZ!Box“ (Klick auf Stift/Zahnrad) werden technisches Detail-Profil angezeigt: „Öffentlicher Schlüssel“, „Internet-Adresse Ihrer FRITZ!Box“, „Schnittstelle“, „Adresse“, „DNS-Server“, „Preshared Key“ sowie die Schaltfläche „Einstellungen herunterladen“.

### Bezahlseite / Pricing
* Nicht im Video (FRITZ!OS-Funktionen und die WireGuard-App sind im Video ohne Bezahlung oder Abonnements zu sehen).

### Konto / Anmeldung
* **00:38:** Lokale Anmeldung an der FRITZ!Box über das Gerätekennwort („FRITZ!Box-Kennwort“). Ein Cloud-Benutzerkonto wird im Video nicht verwendet oder registriert.

### Stärken und Beschwerden
* **Stärken:** Sehr schnelle Kopplung des Smartphones durch automatisches Generieren eines QR-Codes im Browser (02:57–03:30).
* **Beschwerden / Hürden:** Die Sicherheitsbestätigung der FRITZ!Box zwingt den Nutzer, physisch zum Router zu laufen und einen Knopf zu drücken (02:11–02:45), was den digitalen Ablauf unterbricht.

---

## Was für unsere App wichtig ist

1. **QR-Code-Kopplung als Standard-Feature:** Der Nahtlose Wechsel von einer Konfigurationsquelle zum Smartphone per QR-Code-Scan (03:00) vermeidet Tippfehler bei langen Schlüsseln vollständig.
2. **Reibungslose Zwei-Faktor-Bestätigung:** Die Unterbrechung durch einen physischen Tastendruck am Router (02:11) zeigt, dass Sicherheitsabfragen innerhalb einer eigenen VPN-App möglichst ohne Raumwechsel auf dem Gerät selbst (z. B. via Biometrie/FaceID) gelöst werden sollten.
3. **Einfacher Datei-Import für Desktop-Clients:** Die Möglichkeit, eine `.conf`-Konfigurationsdatei herunterzuladen und mit einem Klick in den Client zu laden (03:58 / 04:09), stellt ein wichtiges Muster für Desktop-Formate dar.
4. **Minimalistisches Listendesign:** Die WireGuard-App zeigt Verbindungen extrem kompakt mit Titel und einfachem Ein-/Ausschalter (03:16) – ein bewährtes UI-Muster für schnelle Verbindungssteuerung.
5. **Klare Trennung der Anwendungsfälle:** Die Differenzierung im Assistenten zwischen „Einzelgerät verbinden“ und „Netzwerke koppeln“ (01:50) hilft Endanwendern, ohne Vorwissen die richtige Einrichtungsoption auszuwählen.
