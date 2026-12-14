# VPN · Video 7: Fritzbox VPN für iOS iPadOS on demand

Link: https://www.youtube.com/watch?v=1Lgcg8-Beo8 · Zweck: deutsch, automatisch verbinden · ausgewertet 2026-12-14 16:49 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 71941 ein / 3321 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die strukturierte Auswertung des Videos gemäß den vorgegebenen Regeln und dem geforderten Aufbau.

---

# Video-Auswertung: Fritzbox VPN für iOS iPadOS on demand

**Ablagepfad:** `docs/leitbild/videos/Heimtunnel/`

## Steckbrief
* **Länge:** 13:00 Minuten
* **Sprache:** Deutsch
* **Art:** Anleitungs- / Tutorial-Video
* **Sichtbares Datum / App-Fassung:** FRITZ!OS 7.x (auf FRITZ!Box 7590), Apple Configurator 2 (macOS), iOS 15 (sichtbar im Einstellungsmenü bei 12:34)
* **Gerät:** Mac (macOS), iPhone (iOS)
* **Gezeigte Apps / Oberflächen:** FRITZ!Box 7590 Web-Oberfläche, Mac App Store, Apple Configurator 2, Text-Editor (macOS), iOS-Einstellungen („Einstellungen“)

## Prüfung
Die ersten drei sichtbaren Dinge im Video:
1. **00:00** – Der Moderator (Roland) spricht vor blauem Hintergrund direkt in die Kamera.
2. **00:06** – Weisser Text oben links im Bild: „1. FritzBox & VPN“.
3. **00:44** – Umschaltung auf den Bildschirm mit der Web-Oberfläche einer „FRITZ!Box 7590“.

---

## Befunde

### Menüleiste (Reiter-Namen, Zahl, Reihenfolge)
* **FRITZ!Box Web-GUI (00:44):** Linke Navigation mit den Hauptpunkten „Übersicht“, „Internet“ (Unterpunkte: „Online-Monitor“, „Zugangsdaten“, „Filter“, „Freigaben“, „MyFRITZ!-Konto“, „DSL-Informationen“), „Telefonie“, „Heimnetz“, „WLAN“, „Smart Home“, „System“, „Diagnose“, „Assistenten“. Im Bereich „Freigaben“ befinden sich oben 4 Tab-Reiter: „Portfreigaben“, „FRITZ!Box-Dienste“, „DynDNS“, „VPN“ (00:59).
* **Apple Configurator 2 (05:07):** Linke Seitenleiste im Profil-Editor mit den Abschnitten „Allgemein“, „Passcode“, „WLAN“, „VPN“, „Zertifikate“ u. a.
* **iOS-Einstellungen (12:31):** Menüstruktur unter „Einstellungen“ > „Allgemein“ > „VPN und Geräteverwaltung“.
* **Kommerzielle VPN-App / Eigene App-Menüleiste:** nicht im Video.

### Startseite (von oben nach unten)
* **FRITZ!Box VPN-Reiter (00:44):** 
  1. Header: „FRITZ!Box 7590“, Pfadangabe „Internet > Freigaben“, Tabs („Portfreigaben“, „FRITZ!Box-Dienste“, „DynDNS“, „VPN“).
  2. Erklärungstext zur VPN-Funktion.
  3. Tabelle „VPN-Verbindungen zur FRITZ!Box“ (Spalten: Aktiv-Häkchen, „Name“, „Adresse im Internet“, „Virtuelle IP-Adresse“, „VPN-Einstellungen“, „Löschen“).
  4. Buttons unten rechts: „VPN-Verbindung hinzufügen“, „Übernehmen“, „Aktualisieren“.
* **Kommerzielle App-Startseite:** nicht im Video.

### Einstieg / Fragebogen Seite für Seite
* Kein Konsumenten-App-Onboarding enthalten.
* **FRITZ!Box VPN-Einstieg (01:05):** Fenster „VPN-Verbindung“ mit Auswahloptionen über Radio-Buttons:
  1. „Fernzugang für einen Benutzer einrichten“ (ausgewählt bei 01:06)
  2. „FRITZ!Box mit einem anderen FRITZ!Box-Netzwerk verbinden (LAN-LAN-Kopplung)“
  3. „FRITZ!Box mit einem Firmen-VPN verbinden“
  4. „Eine VPN-Konfiguration aus einer vorhandenen VPN-Einstellungsdatei importieren“

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
**Hauptaufgabe im Video:** Einrichten einer IPSec-VPN-Verbindung zur FRITZ!Box auf iOS/iPadOS mit automatischem Verbindungsaufbau („VPN-on-Demand“).

* **Schritt 1: VPN-Benutzer auf FRITZ!Box anlegen (00:44–03:30)**
  1. In FRITZ!Box zu `Internet > Freigaben > VPN` navigieren (00:52).
  2. Auf „VPN-Verbindung hinzufügen“ klicken (01:03).
  3. Option „Fernzugang für einen Benutzer einrichten“ wählen und auf „Weiter“ klicken (01:06).
  4. Im Menü „FRITZ!Box-Benutzer“ auf „Benutzer hinzufügen“ klicken (01:21).
  5. „Benutzername“ (im Video: `Test`) eingeben (01:31).
  6. „Kennwort“ vergeben (01:44).
  7. Berechtigungshäkchen bei „VPN“ setzen (02:35).
  8. Auf „Übernehmen“ klicken (02:37).
  9. Bestätigungsvorgang der FRITZ!Box durchführen (Telefon-Wahl von `*12836` am Festnetztelefon) (02:59).
  10. Nach Bestätigung im Pop-up „Ausführung bestätigt“ auf „OK“ klicken (03:19).
  * *Zahl der Tipps in Schritt 1:* ca. 5 Tipps (Passwort-Eselsbrücke wählen, Telefon für Zwei-Fakor-Bestätigung bereitlegen, VPN-Häkchen zwingend setzen, Benutzerkonto aktivieren).

* **Schritt 2: VPN-Zugangsdaten aus FRITZ!Box auslesen (03:37–04:17)**
  1. Unter `Internet > Freigaben > VPN` den neuen Benutzer suchen (03:41).
  2. Auf „VPN-Einstellungen“ klicken (03:48).
  3. Pop-up zeigt Daten an: Server/Address („MyFRITZ!-Adresse“), Gruppenname („Test“), Shared Secret (Pre-Shared Key), Account-Name („Test“) (03:54).
  * *Zahl der Tipps in Schritt 2:* ca. 2 Tipps (Daten exakt herauskopieren, Kennwort aus Schritt 1 merken).

* **Schritt 3: Basis-Profil mit Apple Configurator 2 erstellen (04:34–07:10)**
  1. Mac App Store öffnen und nach „Apple Configurator“ suchen (04:40).
  2. Gratis-App herunterladen und öffnen (04:57).
  3. Menüleiste: `Ablage > Neues Profil` wählen (05:07).
  4. Reiter „Allgemein“: Name (`Test für iPhone`) und Identifier eintragen (05:14).
  5. Reiter „VPN“ wählen und auf „Konfigurieren“ klicken (05:35).
  6. Verbindungsname (`Test Verbindung`) eingeben (05:46).
  7. Verbindungstyp „IPSec“ auswählen (05:52).
  8. Server-Adresse (MyFRITZ!-Adresse), Account-Name, Passwort, Gruppenname und Shared Secret aus Schritt 2 eintragen (06:05–06:51).
  9. Profil auf dem Desktop als `.mobileconfig` speichern (07:01).
  * *Zahl der Tipps in Schritt 3:* ca. 4 Tipps (Apple Configurator ist kostenlos, Profilname und Identifier müssen zwingend gefüllt sein, Verbindungstyp IPSec wählen).

* **Schritt 4: XML-Datei für „VPN-on-Demand“ editieren (07:11–12:23)**
  1. Gespeicherte `.mobileconfig`-Datei in einem Text-Editor öffnen (07:11).
  2. Vor dem schließenden `</dict>`-Tag freie Zeilen einfügen (08:21).
  3. Vorgefertigten XML-Codeblock für VPN-on-Demand einfügen (09:04).
  4. Regel 1 („VPN bei Zugriff auf Heimnetz-Adressen aufbauen“): Domain-Endungen wie `.local`, `fritz.box` eintragen; Aktion: `EvaluateConnection` / `ConnectIfNeeded` (09:37–10:20).
  5. Regel 2 („VPN bei ausgewählten WLAN-Netzen deaktivieren“): Eigene Heim-WLAN-SSIDs (`My Home Network`) eintragen; Aktion: `Disconnect` (10:28–11:08).
  6. Regel 3 („VPN bei aktiver WLAN-Verbindung aktivieren“): Für fremde WLANs; Aktion: `Connect` (11:10–11:35).
  7. Regel 4 („VPN im Mobilfunknetz nicht aktivieren“): Interface `Cellular`; Aktion: `Disconnect` (11:39–12:02).
  8. Standard-Zustand (`Default state`): `Disconnect` (12:08).
  9. Datei speichern (12:22).
  * *Zahl der Tipps in Schritt 4:* ca. 6 Tipps (Codeblock aus Videobeschreibung nutzen, XML-Struktur/Tags beibehalten, Heim-WLAN-Namen exakt eintragen, Mobilfunk-Disconnect zur Dateneinsparung nutzen).

* **Schritt 5: Profil auf iPhone installieren (12:24–12:39)**
  1. Datei per AirDrop oder E-Mail an das iPhone senden (12:24–12:29).
  2. In iOS `Einstellungen` öffnen -> Meldung „Profil geladen“ antippen (12:27).
  3. Alternativ: `Einstellungen > Allgemein > VPN und Geräteverwaltung` aufrufen (12:32).
  4. Profil „Test für iPhone“ auswählen und oben rechts auf „Installieren“ tippen (12:36).
  * *Zahl der Tipps in Schritt 5:* ca. 3 Tipps (AirDrop ist am schnellsten, Profil muss in den iOS-Einstellungen manuell bestätigt/installiert werden).

* **Gesamtzahl der Tipps im Video:** ca. 20 Tipps.

### Ergebnis / Fortschritt / Verlauf
* **FRITZ!Box (03:40):** Der neu erstellte VPN-Benutzer „Test“ erscheint in der Übersichtstabelle unter `Internet > Freigaben > VPN`.
* **iOS (12:34):** Das Konfigurationsprofil „Test für iPhone“ ist unter `Einstellungen > Allgemein > VPN und Geräteverwaltung` geladen und aktivierbar.

### Einstellungen / Profil
* **iOS-Einstellungen (12:34):** Bildschirm „VPN und Geräteverwaltung“ zeigt oben den Status „VPN Nicht verbunden“, darunter das geladene Profil „Test für iPhone“ mit Details zur VPN-Konfiguration.

### Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze)
* Keine Bezahlseite im Video. 
* Der im Video genutzte „Apple Configurator 2“ ist kostenlos (04:57: „der kostet nichts“).
* Die VPN-Funktion der FRITZ!Box ist ohne Zusatzkosten enthalten.
* Bezahlseite: nicht im Video.

### Konto / Anmeldung
* **FRITZ!Box-Kontoerstellung (01:24–02:08):** Eingabe von Benutzername (`Test`) und Kennwort (`12E4S6789O`). 
* **Zwei-Faktor-Bestätigung (02:40):** Physische Bestätigung über ein angeschlossenes Telefon durch Eingabe eines Tastencodes (`*12836`).

### Stärken und Beschwerden / Schwächen
* **Stärken (im Video erwähnt/gezeigt):**
  * Automatischer Verbindungsaufbau ohne manuelles Einschalten (00:26, 09:40).
  * VPN schaltet sich bei Vertrauens-WLANs (z. B. zu Hause) automatisch ab und in fremden WLANs automatisch ein (10:28, 11:10).
  * Einsparung von Akku und Datenvolumen durch Abschalten im Mobilfunknetz (11:45–12:00).
* **Beschwerden / Schwächen (im Video erwähnt):**
  * Manuelles VPN-Einschalten in den iOS-Einstellungen ist umständlich und bricht nach gewisser Zeit ab (07:48).
  * Das Erstellen des On-Demand-Profils erfordert manuelles Bearbeiten von XML-Code in einer `.mobileconfig`-Datei (08:14).
  * Die Erstellung eines VPN-Benutzers in der FRITZ!Box erfordert eine physische Bestätigung am Router/Telefon (02:40).

---

## Was für unsere App wichtig ist

1. **Vertraute WLAN-Netzwerke (SSID-Whitelisting):** Das Video zeigt ein zentrales Nutzerbedürfnis: Nutzer wollen im eigenen Heimnetzwerk kein VPN. Unsere App sollte eine einfache Funktion bieten, um vertraute WLAN-Netzwerke per Antippen zu einer White-List hinzuzufügen.
2. **On-Demand-Steuerung im Hintergrund:** Das manuelle An- und Ausschalten von VPN-Verbindungen wird von Nutzern als nervig empfunden. Die App-Architektur sollte (über NetworkExtension-Framework / On-Demand-Regeln) automatische Auslöser unterstützen (z. B. automatisches Verbinden bei Zugriff auf bestimmte Domain-Muster oder in unsicheren WLANs).
3. **Komplexität vor dem Nutzer verbergen:** Das Erstellen von Apple-Konfigurationsprofilen (`.mobileconfig`) via XML ist extrem technisch und fehleranfällig. Unsere App muss diese Logik vollständig intern abbilden, ohne dass der Nutzer XML-Dateien oder den Apple Configurator anfassen muss.
4. **Mobilfunk-Option anbieten:** Viele Nutzer möchten VPN im Mobilfunk deaktivieren, um Overhead/Akkulaufzeit zu sparen. In den Einstellungen unserer App sollte es einen einfachen Schalter geben: „VPN im Mobilfunknetz aktiv halten [Ja/Nein]“.
