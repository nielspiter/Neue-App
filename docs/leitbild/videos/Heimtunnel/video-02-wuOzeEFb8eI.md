# VPN · Video 2: Fritz!Box VPN auf iPhone erfolgreich einrichten - So geht's!

Link: https://www.youtube.com/watch?v=wuOzeEFb8eI · Zweck: deutsch, iPhone · ausgewertet 2026-12-14 16:44 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 20155 ein / 2003 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die Auswertung des Videos gemäß deinen Vorgaben.

---

## Steckbrief

- **Länge:** 03:30 (3 Minuten 30 Sekunden)
- **Sprache:** Deutsch
- **Art:** Anleitung / Tutorial
- **Sichtbares Datum oder App-Fassung:** Nicht im Video (iOS-Oberfläche im Stil von iOS 12/13)
- **Gerät:** iPhone (sowie iMacs in der Moderation)
- **Welche App(s) gezeigt werden:** Apple iOS-System-App „Einstellungen“ (keine Drittanbieter-App im Video)

---

## Prüfung

1. **00:00** – Ein Moderator mit Brille und gestreiftem Hemd sitzt an einem Schreibtisch vor zwei iMacs.
2. **00:18** – Im Intro dreht sich ein oranger Würfel vor blauem Hintergrund.
3. **00:22** – Das Sender-Logo „apfelcast“ (mit rotem Apple-Logo und Play-Symbol) erscheint auf weißem Hintergrund.

---

## Befunde

### Menüleiste / Reiter
- **Reiter-Namen & Reihenfolge:** nicht im Video (es wird die iOS-Einstellungen-App genutzt, keine Tab-Menüleiste vorhanden).

### Startseite (der gezeigten Einstellungen-App)
- **00:48:** Überschrift ganz oben: „Einstellungen“ („Settings“).
- **00:48:** Sichtbare Menüpunkte von oben nach unten:
  - „Flugmodus“ („Airplane Mode“) mit Umschalter
  - „WLAN“ („Wi-Fi“) mit Wert „FRITZ!Box 7430 DQ >“
  - „Bluetooth“ mit Wert „Ein >“ („On >“)
  - „Mobiles Netz“ („Cellular >“)
  - Darunter nach dem Scrollen (00:51): „Allgemein“ („General >“).

### Einstieg / Fragebogen
- nicht im Video.

### Hauptaufgabe: IPSec-VPN auf iPhone einrichten (Schritt für Schritt)
Das Video zeigt das Einrichten einer nativen IPSec-VPN-Verbindung zu einer FRITZ!Box in den iOS-Einstellungen.

- **Schritt 1 (00:48):** In den iOS-Einstellungen auf „Allgemein“ („General“) tippen. *(Tipp 1)*
- **Schritt 2 (00:52):** Nach unten scrollen und auf den Menüpunkt „VPN“ (Status: „Nicht verbunden“) tippen. *(Tipp 2)*
- **Schritt 3 (00:55):** Auf die Schaltfläche „VPN hinzufügen...“ („Add VPN Configuration...“) tippen. *(Tipp 3)*
- **Schritt 4 (01:00):** Auf „Typ“ („Type“, Standard: „IKEv2 >“) tippen. *(Tipp 4)*
- **Schritt 5 (01:02):** In der Liste den Typ „IPsec“ („IPsec“) durch Antippen auswählen. *(Tipp 5)*
- **Schritt 6 (01:04):** Oben links auf „< Konfiguration“ („< Configuration“) tippen, um zum Formular zurückzukehren. *(Tipp 6)*
- **Schritt 7 (01:06):** Das Feld „Beschreibung“ („Description“, Anzeige: „Erforderlich“) antippen und einen beliebigen Namen eingeben (im Video: „FritzBox“). *(Tipp 7)*
- **Schritt 8 (01:15):** Das Feld „Server“ („Server“, Anzeige: „Erforderlich“) antippen und die Dynamic-DNS-Adresse der FRITZ!Box eingeben (im Video: „apfelcastvpn.zapto.org“). *(Tipp 8)*
- **Schritt 9 (01:33):** Das Feld „Account“ („Account“, Anzeige: „Erforderlich“) antippen und den FRITZ!Box-VPN-Benutzernamen eingeben (im Video: „Daniel“). *(Tipp 9)*
- **Schritt 10 (01:43):** Das Feld „Passwort“ („Password“, Anzeige: „Jedes Mal fragen“) antippen und das Kennwort des Benutzers eingeben. *(Tipp 10)*
- **Schritt 11 (01:48):** Der Schalter „Zertifikat verwenden“ („Use Certificate“) wird nicht verändert (bleibt auf „Aus“).
- **Schritt 12 (01:51):** Das Feld „Gruppenname“ („Group Name“) antippen und erneut denselben Benutzernamen wie bei Account eingeben (im Video: „Daniel“). *(Tipp 11)*
- **Schritt 13 (02:07):** Das Feld „Shared Secret“ („Shared Secret“, Anzeige: „Erforderlich“) antippen und den Pre-Shared Key aus der FRITZ!Box-Konfiguration eingeben. *(Tipp 12)*
- **Schritt 14 (02:13):** Die Option „PROXY“ bleibt unverändert auf „Aus“ („Off“) stehen.
- **Schritt 15 (02:18):** Oben rechts auf „Fertig“ („Done“) tippen, um die Konfiguration zu speichern. *(Tipp 13)*

*Gesamtzahl der Tipps/Interaktionen für die Einrichtung:* **13 Tipps**.

### Ergebnis / Fortschritt / Verlauf
- **02:19:** Automatische Rückkehr zur VPN-Übersicht. Die erstelle Verbindung „FritzBox“ ist mit einem Häkchen ausgewählt (Status: „Unbekannt“).
- **02:22:** Nach dem Zurücknavigieren in die Hauptansicht der iOS-Einstellungen erscheint direkt unter „Mobiles Netz“ der neue Menüpunkt „VPN“ mit einem Umschalter.
- **02:29:** Den Schalter „VPN“ nach rechts schieben *(Tipp 14)*. Es erscheint kurz der Text „VPN verbinden ...“.
- **02:35:** Der Schalter wechselt auf Grün.
- **02:38:** In der iOS-Statusleiste ganz oben links erscheint dauerhaft das rechteckige „VPN“-Symbol zum Zeichen der aktiven Tunnelverbindung.

### Einstellungen / Profil
- Die Einstellungen werden direkt in das iOS-Systemprofil unter `Einstellungen > Allgemein > VPN` eingetragen (00:51–02:19).

### Bezahlseite
- nicht im Video.

### Konto / Anmeldung
- nicht im Video (es werden nur die in der FRITZ!Box erzeugten Zugangsdaten im iOS-Systemformular eingetragen).

### Stärken, Beschwerden & Stolpersteine
- **Stolperstein 1 (00:30–00:41):** Vorkonfiguration zwingend erforderlich. Das VPN kann am iPhone nur eingerichtet werden, wenn in der FRITZ!Box-Oberfläche zuvor bereits ein DynDNS-Dienst eingerichtet und ein VPN-Benutzer inkl. Shared Secret angelegt wurde.
- **Stolperstein 2 (01:51):** Feld „Gruppenname“: Bei FRITZ!Box-IPSec muss im iOS-Feld „Gruppenname“ exakt nochmals der FRITZ!Box-Benutzername („Account“) eingetragen werden.
- **Stolperstein 3 (02:07):** Das „Shared Secret“ ist eine lange, kryptische Zeichenkette, die manuell abgetippt oder kopiert werden muss.

---

## Was für unsere App wichtig ist

1. **System-Formular statt eigener App:** Das Video nutzt ausschließlich die integrierte iOS-VPN-Maske. Eine eigene App (wie unsere Heimtunnel-App) kann den Prozess drastisch vereinfachen, indem sie diese vielen manuellen Textfelder (DynDNS, Account, Gruppenname, Shared Secret) ersetzt.
2. **Kritischer Stolperstein „Gruppenname“:** Dass bei IPSec-Verbindungen zur FRITZ!Box im Feld „Gruppenname“ nochmals der Benutzername eingegeben werden muss, ist verwirrend. In einer eigenen App sollte dieser Wert im Hintergrund automatisch zugewiesen werden.
3. **Sehr hohe Anzahl an Interaktionen (14 Tipps):** Das native iOS-Formular erfordert 13–14 Einzelschritte und Tippgesten. Ziel für das Design der eigenen Heimtunnel-App muss es sein, die Einrichtung durch QR-Code-Scan oder Datei-Import auf 1–2 Tipps zu reduzieren.
4. **Visuelle Rückmeldung der Verbindung:** Die Bestätigung der aktiven Verbindung erfolgt im System über das grüne Schalter-Icon (02:35) sowie das „VPN“-Symbol in der Statusleiste (02:38). Diesen visuellen Connect-Status muss auch eine eigene VPN-App prominent auf der Hauptseite anzeigen.
