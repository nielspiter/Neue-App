# VPN · Video 6: Einfach sicher surfen: WireGuard VPN mit FRITZ!Box

Link: https://www.youtube.com/watch?v=Tc3H9NHRFtc · Zweck: deutsch, WireGuard · ausgewertet 2026-12-14 16:48 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 28801 ein / 2537 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die sachliche Auswertung des Videos gemäß den vorgegebenen Richtlinien.

---

## Steckbrief

* **Länge:** 05:06 (5 Minuten, 6 Sekunden)
* **Sprache:** Deutsch
* **Art:** Einrichtungs-Tutorial / Test-Demonstration
* **Sichtbares Datum / App-Fassung:** FRITZ!OS 7.57 (01:19, oben rechts im Webinterface sichtbar). App-Version der WireGuard iOS App im App Store (02:06) Versionsnummer nicht ablesbar.
* **Gerät:** Desktop-Webbrowser (Chrome auf Mac/PC) für das FRITZ!Box Web-Interface sowie iPhone (iOS) für die WireGuard-App.
* **Gezeigte App(s):** FRITZ!Box Webinterface (`fritz.box`), Apple App Store, WireGuard iOS App, Safari Browser, iOS Kontrollzentrum.

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video:
1. **00:00** Title-Folie mit Text „FRITZ!Box 7530 WireGuard Einrichten“ sowie Logos von AVM FRITZ! und Easy TEC.
2. **00:17** Animiertes Kanal-Intro des Erstellers „Easy TEC“.
3. **00:29** Präsentationsfolie mit der Überschrift „WireGuard - Was ist das?“ und den Stichpunkten „Hohe Geschwindigkeit“, „Sicherheit“, „Einfach“, „Plattformübergreifend“.

---

## Befunde

### Menüleiste der WireGuard iOS App
* **02:10** In der WireGuard iOS App gibt es **keine untere Navigationsleiste / Menüleiste (Tab-Bar)** (0 Reiternamen unten).
* Am oberen Bildschirmrand befindet sich eine Kopfleiste (Top Bar) mit folgenden Elementen:
  1. Links: „Einstellungen“ („Settings“)
  2. Mitte: „WireGuard“ (Titel der App)
  3. Rechts: „+“ (Plus-Symbol zum Hinzufügen von Tunnel-Konfigurationen)

### Startseite der WireGuard iOS App (von oben nach unten)
* **02:10** Bei noch leerer App:
  * Top Bar mit „Einstellungen“, „WireGuard“ und „+“.
  * Zentrierter blauer Button: „Tunnel hinzufügen“ („Add a tunnel“).
* **02:25** Sobald mindestens ein Tunnel angelegt ist:
  * Top Bar wie oben.
  * Liste der gespeicherten Tunnel-Verbindungen. Im Video zu sehen: Ein Listeneintrag mit der Bezeichnung „FRITZ!Box“ und einem Kippschalter (Toggle Switch, An/Aus) auf der rechten Seite.

### Einstieg / Konto / Anmeldung / Fragebogen / Bezahlseite
* **Konto / Anmeldung:** nicht im Video (die Nutzung der WireGuard-App erfordert keine Registrierung und kein Konto).
* **Fragebogen / Onboarding:** nicht im Video.
* **Bezahlseite / Preise / Abos:** nicht im Video (WireGuard wird kostenfrei aus dem App Store heruntergeladen).

### Hauptaufgabe: WireGuard VPN auf FRITZ!Box & iPhone einrichten und testen
Der gesamte Ablauf im Video umfasst **18 Einzelschritte / Tipps (Klicks und Interaktionen)**:

1. **01:17** Im Desktop-Browser die Adresse `fritz.box` aufrufen (Tipp 1).
2. **01:20** Im linken Hauptmenü der FRITZ!Box auf „Internet“ und dann auf „Freigaben“ klicken (Tipp 2).
3. **01:22** Den Reiter „VPN (WireGuard)“ in der oberen Tab-Leiste der Freigaben auswählen (Tipp 3).
4. **01:25** Auf den Button „Verbindung hinzufügen“ klicken (Tipp 4).
5. **01:34** Radio-Button „Einzelgerät verbinden“ („Richten Sie eine WireGuard®-Verbindung zu dieser FRITZ!Box für ein Smartphone, Tablet oder einen einzelnen Computer ein.“) auswählen und auf „Weiter >“ klicken (Tipp 5).
6. **01:37** Im Feld „Name der WireGuard®-Verbindung“ den Namen „iPhone von Benedikt“ eingeben und auf „Fertigstellen“ klicken (Tipp 6).
7. **01:45** Die von der FRITZ!Box geforderte Zwei-Faktor-Bestätigung durchführen (im Video per Anruf an ein angeschlossenes Telefon mit Tastenfolge `*15387`) (Tipp 7).
8. **01:56** Nach erfolgreicher Bestätigung im Pop-up „Ausführung bestätigt“ auf „OK“ klicken (Tipp 8). Die FRITZ!Box generiert daraufhin einen QR-Code auf dem Bildschirm (02:00).
9. **02:04** Auf dem iPhone den App Store öffnen, nach „WireGuard“ suchen und die App öffnen/installieren (Tipp 9).
10. **02:10** In der WireGuard App auf den Button „Tunnel hinzufügen“ (oder das „+“-Icon oben rechts) tippen (Tipp 10).
11. **02:12** Im aufpoppenden Menü die Option „Aus QR-Code erstellen“ auswählen (Tipp 11).
12. **02:14** Mit der iPhone-Kamera den am PC-Bildschirm angezeigten QR-Code der FRITZ!Box scannen (Tipp 12).
13. **02:16** Im Dialog „Bitte den gescannten Tunnel benennen“ den Namen „FRITZ!Box“ eingeben und auf „Speichern“ tippen (Tipp 13).
14. **02:20** Den iOS-Systemdialog „„WireGuard“ möchte VPN-Konfigurationen hinzufügen“ mit „Erlauben“ bestätigen (Tipp 14).
15. **02:23** Den iPhone-Passcode zur Freigabe des VPN-Profils eingeben (Tipp 15).
16. **02:40** Im FRITZ!Box Webinterface auf „Schließen“ und anschließend auf „Weiter zur Übersicht“ klicken (Tipp 16).
17. **03:05** In der WireGuard-App auf dem iPhone den Kippschalter neben „FRITZ!Box“ aktivieren (Schalter wird grün, Statusleiste zeigt „VPN“-Icon) (Tipp 17).
18. **03:11** Funktionstest: In Safari eine lokale IP-Adresse im Heimnetzwerk (`192.168.178.56`, Unraid-Server) über das mobile Netz (5G/Vodafone, WLAN deaktiviert) aufrufen. Die Seite lädt erfolgreich über den VPN-Tunnel (Tipp 18).

### Einstellungen & Zusatzfunktionen (On-Demand / Automatische Verbindung)
* **03:18** Tipp auf den Listeneintrag „FRITZ!Box“ öffnet die Detailansicht der Verbindung.
  * Angezeigte Abschnitte:
    * Status: „Aktiv“ (Kippschalter)
    * „SCHNITTSTELLE“ („Interface“): „Öffentlicher Schlüssel“, „Adresse“, „DNS-Server“
    * „PEER“: „Öffentlicher Schlüssel“, „Symmetrischer Schlüssel“, „Endpunkt“, „Zulässige IPs“, „Dauerhafter Keepalive“
    * „AKTIVIERUNG AUF WUNSCH“ („On-Demand“): Status „Aus“, Roter Button „Tunnel löschen“.
* **03:25** Tipp auf „Bearbeiten“ (oben rechts) -> iOS führt Face-ID-Authentifizierung durch.
* **03:28** Es öffnet sich der Bildschirm „Konfiguration bearbeiten“. Ganz unten im Bereich „AKTIVIERUNG AUF WUNSCH“ befinden sich zwei Schalter:
  * „Mobilfunk“
  * „WLAN“
* **03:31** Tipp auf „WLAN“ öffnet das Untermenü „SSIDs“ mit folgenden Auswahlmöglichkeiten:
  * „Alle SSIDs“
  * „Nur diese SSIDs“
  * „Ausgenommen dieser SSIDs“
  * Abschnitt „SSIDS HINZUFÜGEN“: „Verbundene hinzufügen“, „Neue hinzufügen“.
* **04:20** Tipp auf „Sichern“ (oben rechts) speichert die geänderten On-Demand-Einstellungen.

### Stolpersteine, Stärken und Beschwerden
* **Stolpersteine:**
  * **Zwei-Faktor-Bestätigung an der Router-Hardware:** Die FRITZ!Box bricht die VPN-Erstellung ab bzw. wartet, bis der Vorgang physikalisch (Telefonanruf oder Druck auf die Hardware-Taste der Box) bestätigt wurde (01:40).
  * **System-Berechtigungen unter iOS:** Die App kann das VPN erst nutzen, nachdem der iOS-Systemdialog bestätigt und der Geräte-Code eingegeben wurde (02:20–02:23).
  * **Sicherheitsabfrage beim Bearbeiten:** Das Bearbeiten einer bestehenden VPN-Konfiguration erfordert eine erneute biometrische Bestätigung per Face ID (03:26).
  * **Kein Zugriff auf lokale Ressourcen ohne VPN:** Wenn das Smartphone im Mobilfunknetz ist und kein VPN aktiv ist, scheitert der Aufruf lokaler IP-Adressen (02:55).
* **Stärken:**
  * Sehr unkomplizierte Einrichtung des Mobilgeräts durch Scannen eines QR-Codes (02:14).
  * Leistungsfähige automatische Aktivierung („On-Demand“) anhand von Mobilfunk-Status oder spezifischen WLAN-SSIDs (03:28–04:15).
  * Sehr minimalistische, fokussierte Benutzeroberfläche ohne störende Banner oder Werbung.
* **Beschwerden:** nicht im Video (der Ersteller äußert keine Kritikpunkte an der Software).

---

## Was für unsere App wichtig ist

1. **Einrichtung per QR-Code als Standard anbieten:** Die Möglichkeit, eine komplexe VPN-Konfiguration einfach durch Abscannen eines am Desktop erzeugten QR-Codes zu importieren, reduziert die Eingabefehler auf Null und verkürzt die Einrichtung drastisch.
2. **On-Demand-Regeln für vertraute WLANs integrieren:** Das Muster, VPN automatisch einzuschalten (z. B. im Mobilfunknetz oder in fremden WLANs) und in vertrauten Heim-WLANs (per SSID-Ausschluss) automatisch zu pausieren, bietet eine hervorragende UX.
3. **Erklärung von System-Dialogen vorab:** Da iOS bei der VPN-Erstellung zwingend einen System-Dialog und die Eingabe des Passcodes verlangt, sollte die eigene App den Nutzer idealerweise kurz vor dem Auslösen darauf vorbereiten.
4. **Schlanke Listenstruktur statt überladener Navigation:** Bei Apps mit wenigen Kernaufgaben (wie der reinen Verbindungsverwaltung) reicht eine einfache Liste mit Status-Toggles aus; eine komplexe untere Tab-Bar ist nicht zwingend erforderlich.
