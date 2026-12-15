# Bildschirm-Katalog aus Videos: Schaltpult

Grundlage: 32 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos** (Leitbild laut Soll-Konzept Schaltpult: Nr. 1 „Smart Fernbedienung Universal“, Nr. 2 „TV Remote – Universal Control“, Nr. 3 laut `docs/leitbild/videos/nachsuche.md` Samsung SmartThings):
- **Nr. 1 Smart Fernbedienung Universal:** in keinem der 32 Videos unter diesem Namen belegt. Keine Bildschirme.
- **Nr. 2 TV Remote – Universal Control:** nur V7 (App 2, 02:00–03:05, App-Store-Fassung 2.0.0, Video „2026“). Zusätzlich nur als App-Store-Eintrag in V13 (00:41, Entwickler „EVOLV APP“, Bildschirmfotos mit Reitern „Remote“, „Touchpad“, „TV Channels“; nicht ausgewertet).
- **Nr. 3 Samsung SmartThings:** V9 (App-Store-Datum „Dec 19“), V22. Nur erwähnt: V30.
- **Vergleichs-Apps (kein Leitbild, aber gleiche Kategorie):** TVRem (V1, V6, V7 App 1, V11, V17, V19, V20 App 1, V21 – meistbelegte App), ControlMeister (V8, V10), Smart Remote Plus für LG (V12), werbefinanzierte Universal-App mit „VIERA E6“-Liste (V2, V3, V25 – vermutlich dieselbe App, Name schwankt), Universal TV Remote Control + von TVSMART.APP (V18), Remote for Android TV (V4), Remote control for LG (V13), 2Kit Remote for Roku & Fire TV (V14, V15), Amazon-Fire-TV-App (V23), Apple TV Remote im Kontrollzentrum (V24), VIZIO (V31), IR-Apps (V26, V30, V32), Cast-Apps (V5, V27, V29), Panasonic TV Remote 2 (V16), Smartify (V32), weitere Apps in V7 (App 3–5), V11 (Remote for LG), V20 (App 2, 3).
- **Aussortiert:** V28 zeigt keine App, sondern eine physische Ersatz-Fernbedienung (ab 02:57 zudem fremde Tonspur über Ohrhörer). Nur Randbelege: V24 (Systemfunktion, keine App), V30 (Ratgeber mit Ausschnitten mehrerer Apps), V4 (Titel nennt iPhone, gezeigt wird Android).

**Widersprüche (neuere Fassung gilt):**
- V6 nennt TVRem auch „TV Remote Universal Control“; V7 zeigt beide als getrennte Apps mit verschiedener Oberfläche und Bezahlmodell. V7 ist der direkte Vergleich, daher gilt: TVRem ≠ Nr. 2.
- TVRem-Menüleiste: 5 Symbole (V1, V6, V11, V20), 4 Symbole (V17, V19), keine Menüleiste (V7 „2026“, V21 „2026“, mit „TestFlight“-Hinweis). Neueste Fassung: keine Menüleiste.
- TVRem-Einführung: „STEP 1 OF 2“ (V6, „2025“) gegen „STEP 1 OF 3“ (V11, V17, V19, V21). Neuere Fassung: 3 Schritte.
- Einschalten per WLAN: V2 (00:57) und V3 (01:21) „geht nicht“; V12 (Version 1.3, 01:14) schaltet einen LG-Fernseher ein. Neuere Fassung: möglich (je nach Fernseher).

Schreibweise der Belege: „V7 (02:08)“ = Video 7, Zeitmarke 02:08. „Tipps“ zählt Fingertipps in der App ab geöffneter App, ohne App-Store-Schritte, sofern nicht anders gesagt.

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Nr. 2 | Geräteauswahl „Select a TV Device“ | Netzwerk erlauben und Fernseher aus Liste wählen. | Erster App-Start | V7 |
| **B2** | Nr. 2 | Bezahlseite „Unlock Full Access“ | Sperrt die Fernbedienung bis zum Abo (Wochenabo mit Testzeit). | Automatisch nach B1 | V7 |
| **B3** | Nr. 2 | Fernbedienung (Reiter 1) | Hauptbedienung mit lila Steuerkreuz und 5 Reitern unten. | Reiter „Remote“ | V7 |
| **B4** | Nr. 3 | Startseite „Home“ | Haushalts-Übersicht mit Favoriten-Kachel des Fernsehers. | Reiter „Home“ | V9, V22 |
| **B5** | Nr. 3 | Reiter „Devices“ | Liste der verbundenen Geräte, Plus zum Hinzufügen. | Reiter „Devices“ | V9 |
| **B6** | Nr. 3 | Gerät hinzufügen | Kategorien, Suche „Scan nearby“ oder QR-Code. | B4 → „Add device“ / „+“ | V22 |
| **B7** | Nr. 3 | Verbinden und PIN | Ladebalken, dann 8-stellige PIN vom Fernseher eintippen. | B6 → Fernseher wählen | V22 |
| **B8** | Nr. 3 | Erfolg „Success!“ | Bestätigung mit Ort, Raum und Favorit. | Automatisch nach B7 | V22 |
| **B9** | Nr. 3 | TV-Steuerseite (Karte) | Suche, Empfehlungen, App-Leiste, Bedienleiste und Touchpad. | B5 → Kachel des Fernsehers | V9, V22 |
| **B10** | Nr. 3 | Vollbild-Fernbedienung | Steuerkreuz, wischbare Layouts, Lautstärke, Kanal, App-Leiste. | B9 → Fernbedienung | V22 |
| **B11** | TVRem | Einführung | 2–3 Info-Seiten mit gelbem „Continue“. | Erster App-Start | V1, V6, V7, V11, V17, V19, V21 |
| **B12** | TVRem | Fernbedienung (Startseite) | Gelber Verbindungsbalken bzw. TV-Name, Steuerkreuz, Tasten, App-Logos. | Nach B11 / Reiter 1 | V1, V6, V7, V11, V17, V19, V20, V21 |
| **B13** | TVRem | Vorschaltseite Netzwerkzugriff | Erklärt die Erlaubnis vor dem iOS-Dialog. | B12 → „Tap to connect“ | V1, V11, V19 |
| **B14** | TVRem | Suche und Liste „Choose Smart TV“ | Sucht im WLAN, listet Fernseher mit Markenlogo; auch TV-Wechsel. | Nach B13 bzw. B12 → TV-Name | V1, V6, V7, V17, V19, V20, V21 |
| **B15** | TVRem | Verbinden-Fenster / PIN | Zeigt „Allow Connection“-Hilfe oder PIN-Eingabe. | B14 → Fernseher | V1, V7, V11, V17, V20, V21 |
| **B16** | TVRem | Touchpad | Wischfläche für Mauszeiger. | Reiter 2 | V1, V6, V11, V17 |
| **B17** | TVRem | Tastatur | Text an Suchfeld des Fernsehers senden, mit Mikrofon. | B12 → Tastatur-Symbol | V1, V6, V7, V11, V17, V20, V21 |
| **B18** | TVRem | Mikrofon | Spracheingabe „Listening...“. | B12 bzw. B17 → Mikrofon | V1, V7, V11 |
| **B19** | TVRem | App-Starter | Kachelraster der TV-Apps. | Reiter 3 (Raster) | V1, V6, V17 |
| **B20** | ControlMeister | Einführung (4 Seiten) | Willkommen und 3 Erklärkarten. | Erster App-Start | V8 |
| **B21** | ControlMeister | Suche, Liste, Zulassen | Fehlerfall „No device found“, Liste, Warten auf TV-Freigabe. | Nach B20 | V8 |
| **B22** | ControlMeister | Fernbedienung | Samsung-Tastenbild mit SOURCE/TOOLS. | Reiter „Remote“ | V8, V10 |
| **B23** | ControlMeister | Touchpad | Farbtasten, Medientasten, große Wischfläche. | Reiter „Touchpad“ | V8, V10 |
| **B24** | ControlMeister | Tastatur-Fenster „TV Keyboard found“ | Öffnet sich von selbst, wenn am TV ein Textfeld aktiv ist. | Automatisch / Reiter „Keyboard“ | V8, V10 |
| **B25** | Smart Remote Plus | Fernbedienung | Lautstärke mit echtem TV-Wert, Touchpad/D-Pad, HDMI-Namen. | App-Start | V12 |
| **B26** | Smart Remote Plus | „Select TV“ | Liste gekoppelter Fernseher, „+ Add New TV“. | B25 → TV-Name | V12 |
| **B27** | Smart Remote Plus | „Launch App“ | Raster der LG-Apps. | B25 → „Apps“ | V12 |
| **B28** | Smart Remote Plus | „Edit Widget“ | Belegung der Widget-Tasten. | iOS-Widget bearbeiten | V12 |
| **B29** | Werbe-Universal-App | Fernbedienung | Kopfleiste (TV, 9 Punkte, Power), Tasten, Werbebanner. | App-Start | V2, V3, V25 |
| **B30** | Werbe-Universal-App | Suchseite mit Voraussetzungen | Zwei Bedingungen und „SCAN“/„START“. | B29 → TV-Symbol | V2, V3, V25 |
| **B31** | Werbe-Universal-App | Gefundene Geräte | Liste mit „Retry“ und „Use TV IP address“. | B30 → Scan | V2, V3, V25 |
| **B32** | Werbe-Universal-App | Menü | Einstellungen, Premium, Support, Social. | B30 → Drei-Striche | V3 |
| **B33** | Vergleich | Weitere Bezahlseiten | „GET PRO ACCESS“, „Ready to Use“, Store-Abo. | Gesperrte Funktion / Start | V7, V18 |
| **B34** | TVSMART (V18) | Einführung „Select Themes“ / „Access to network“ | Design wählen, Netzwerk erklären. | Erster App-Start | V18 |
| **B35** | TVSMART (V18) | „Devices List“ und PIN | Suche, Gerät wählen, 5-stellige PIN. | Nach B34 | V18 |
| **B36** | TVSMART (V18) | Fernbedienung mit „Control / App / Cast“ | Segmente über dem Steuerkreuz, App-Raster mit Suche. | Nach B35 | V18 |
| **B37** | Remote for Android TV | Kopplung und Layout-Wahl | Passcode, Spitzname, Touchpad oder D-Pad. | App-Start | V4 |
| **B38** | Remote for Android TV | Fernbedienung | App-Leiste mit „+“, Steuerkreuz, 5 Funktionstasten. | Nach B37 | V4 |
| **B39** | Remote control for LG | Einrichtungs-Folge | Zustimmung, Modellwahl, Standort, Liste, 8-stellige PIN. | App-Start | V13 |
| **B40** | Remote control for LG | Fernbedienung (Nachbildung) | Abbild einer echten LG-Fernbedienung. | Nach B39 | V13 |
| **B41** | 2Kit Roku & Fire TV | Fernbedienung und „Pick a device“ | Kompakte Tasten, Gerät über Power-Knopf wählen. | App-Start | V14, V15 |
| **B42** | 2Kit Roku & Fire TV | Kanäle und Spiegeln | Seitenmenü „Channels“, Spiegeln nur per QR-Code zu Fremd-App. | B41 → Raster-Symbol | V14, V15 |
| **B43** | Amazon Fire TV | Geräteauswahl und 4-stelliger Code | Gerät wählen, Code vom TV eintippen. | App-Start | V23 |
| **B44** | Amazon Fire TV | Touchpad mit Gesten-Hinweisen | Wischfläche, Tastatur, Mikrofon, „Meine Apps und Spiele“, Zahnrad. | Nach B43 | V23 |
| **B45** | Apple TV Remote | Passcode und Touchpad | Kopplung per Code am Apple TV, Wischfläche. | Kontrollzentrum | V24 |
| **B46** | VIZIO | Anmeldung und Zustimmungen | Konto-Pflicht, Tracking-, Bluetooth-, Datenschutz-Abfragen. | Erster App-Start | V31 |
| **B47** | VIZIO | „SELECT A DEVICE“ und „ENTER PIN“ | Liste mit Filter TV/Soundbar, PIN mit „REQUEST A NEW CODE“. | Reiter „Remote“ | V31 |
| **B48** | VIZIO | Fernbedienung | App-Leiste oben, Steuerkreuz, Lautstärke/Kanal in einer Zeile. | Nach B47 | V31 |
| **B49** | IR-Apps | Infrarot-Einrichtung | Kategorie, Marke, Signaltest „Ja/Nein“, Name mit Raum. | „Remote Device“ / „Add remote“ / „IR TV Remotes“ | V26, V30, V32 |
| **B50** | Cast-Apps | Übertragen und Spiegeln | Fotos, Videos, Bildschirm spiegeln, TV aufs Handy. | Reiter „Cast“ u. ä. | V5, V27, V29 |
| **B51** | CShare | Maus-Touchpad mit Leuchtspur | Wischfläche zeichnet blaue Spur. | Reiter „Remote“ → „Mouse“ | V29 |
| **B52** | Panasonic TV Remote 2 | Seitenleiste und Geräteauswahl | iPad-Menü links, Suche mit Fehlermeldung. | App-Start | V16 |
| **B53** | Smartify | Willkommen, Liste, PIN | „CONNECT“, „Discovered devices“, „Pairing with device“. | App-Start | V32 |

---

## Bildschirme

### B1: Nr. 2 – Geräteauswahl „Select a TV Device“
- **Zweck:** Erster Schritt nach dem Start: Netzwerk-Erlaubnis und Wahl des Fernsehers.
- **Inhalt von oben nach unten:** iOS-Abfrage zum lokalen Netzwerk mit „Allow“ (Erlauben); danach Liste „Select a TV Device“ (Fernseher-Gerät wählen) mit gefundenen Geräten. Weitere Texte nicht belegt.
- **Knöpfe und Gesten:** „Allow“; Eintrag antippen.
- **Weg dorthin:** App-Start, 0 Tipps.
- **Unterschiede:** TVRem schaltet eine eigene Erklärseite vor (B13); Nr. 3 braucht Konto und PIN (B6–B7).
- **Belege:** V7 (02:07).

### B2: Nr. 2 – Bezahlseite „Unlock Full Access“
- **Zweck:** Sperrt die Fernbedienung, bevor sie benutzt wurde.
- **Inhalt von oben nach unten:**
  - Titel „Unlock Full Access“ (Vollzugriff freischalten).
  - Liste: „Unlock Remote Control“ (Fernbedienung freischalten), „Unlock Channels Switching“ (Senderwechsel freischalten), „Cast All Media to TV“ (Alle Medien auf den Fernseher übertragen), „100% No Ads“ (100 % ohne Werbung).
  - „3-DAY FREE TRIAL, auto-renewed. Then $9.99/week, cancel anytime.“ (3 Tage gratis, verlängert sich selbst, dann 9,99 $ pro Woche, jederzeit kündbar).
  - Hauptknopf „Start Free Trial“ (Gratis-Test starten).
  - Weitere Stufen „Yearly“ (24,99 $/Jahr) und „Lifetime“ (einmalig 59,99 $).
  - Fußzeile „Restore“ (Wiederherstellen), „Privacy Policy“ (Datenschutz), „Terms of Use“ (Nutzungsbedingungen).
- **Knöpfe und Gesten:** Schließen möglich; danach kurz nutzbar, dann erscheint rasch wieder ein Erinnerungsfenster.
- **Weg dorthin:** automatisch nach B1, 2 Tipps ab Start (Erlauben, Fernseher).
- **Unterschiede:** TVRem, Nr. 3 und die Hersteller-Apps zeigen keine Bezahlseite; weitere Bezahlseiten der Kategorie in B33.
- **Belege:** V7 (02:08–02:12); Einordnung des Sprechers als Abo-Zwang beim Erststart V7 (Fazit).

### B3: Nr. 2 – Fernbedienung (Reiter „Remote“)
- **Zweck:** Hauptbedienung.
- **Inhalt von oben nach unten:** Statusanzeige „living room tv“ (Wohnzimmer-Fernseher), roter Power-Knopf; auffälliges lila Steuerkreuz mit „OK“; darunter Lautstärke „VOL“ +/–, Stumm, Kanal „CH“ +/–, Home, Menü, „SOURCE“ (Quelle) und App-Starter (Netflix, YouTube, Apple TV).
- **Menüleiste unten (5 Symbole):** Remote, Touchpad, Cast, Apps, Settings.
- **Weg dorthin:** nach B1/B2; 2 Tipps plus Bezahlseite.
- **Unterschiede:** App-Store-Bilder in V13 (00:41) zeigen die Reiter „Remote“, „Touchpad“, „TV Channels“ (nicht ausgewertet). Touchpad-, Cast-, Apps- und Einstellungs-Seite von Nr. 2 sind in keinem Video gezeigt.
- **Belege:** V7 (02:26, 02:40); V13 (00:41).

### B4: Nr. 3 – Startseite „Home“ (SmartThings)
- **Zweck:** Übersicht des Haushalts, Einstieg zum Fernseher.
- **Inhalt von oben nach unten:** Ortswahl „My home“ (Mein Zuhause) mit Pfeil, „+“, Drei-Punkte-Menü; Vorschlagsfeld „Let SmartThings know more about the household status...“ (Lass SmartThings mehr über den Haushalt wissen) mit „Start“ und „Dismiss“ (Verwerfen); Hinweis „Learn more“ (Mehr erfahren); „Favorites“ (Favoriten) mit Kachel „Living room - 55" Crystal UHD“.
- **Menüleiste (5 Reiter):** „Home“, „Devices“ (Geräte), „Life“ (Leben), „Routines“ (Routinen), „Menu“ (Menü).
- **Knöpfe:** „+“ bzw. „Add device“ (Gerät hinzufügen) → B6.
- **Weg dorthin:** App-Start, 0 Tipps (Konto angemeldet, Anmeldebildschirm nicht gezeigt).
- **Belege:** V9 (00:47, 00:49); V22 (00:06, 00:09).

### B5: Nr. 3 – Reiter „Devices“
- **Zweck:** Alle Geräte; der Fernseher als Kachel.
- **Inhalt:** Geräteliste mit Kachel „55" Crystal UHD“; „+“ oben rechts.
- **Weg dorthin:** 1 Tipp (Reiter 2).
- **Belege:** V9 (00:49–00:59).

### B6: Nr. 3 – Gerät hinzufügen
- **Zweck:** Fernseher neu einbinden.
- **Inhalt von oben nach unten:** Gerätekategorien; unten „Scan nearby“ (In der Nähe suchen), alternativ „Scan QR code“ (QR-Code scannen); danach Liste mit „[TV] Samsung AU7000 55 TV“.
- **Hinweis aus dem Video:** Handy und Fernseher im selben WLAN mit aktiver Internetverbindung, sonst scheitert es.
- **Weg dorthin:** B4 → „+“ (1 Tipp) → „Scan nearby“ (2) → Fernseher (3).
- **Belege:** V22 (00:09–00:28, Hinweis 00:19).

### B7: Nr. 3 – Verbinden und PIN
- **Zweck:** Kopplung absichern.
- **Inhalt in Folge:** Ladebildschirm „Experience your Screen anytime, anywhere“ (Erlebe deinen Bildschirm immer und überall) bis 100 %; „Connecting to device“ / „Connecting to your Screen...“ (Verbinde mit Gerät); „Verify your device“ (Gerät bestätigen) mit „Check the PIN shown on your Screen, then enter it below.“ (Prüfe die PIN auf dem Fernseher und gib sie unten ein); Ziffernfeld, „Done“ (Fertig); „Processing...“, „Registering your device“ (Gerät wird registriert).
- **Am Fernseher:** „SmartThings 35827011 Enter the PIN on your device.“ (8-stellig, verschwindet schnell).
- **Weg dorthin:** 3 Tipps (B6), dann 8 Ziffern + „Done“.
- **Belege:** V22 (00:30–00:51, Zeitdruck 00:43).

### B8: Nr. 3 – Erfolg „Success!“
- **Inhalt:** „Success!“ (Erfolg); „Location: My home“, „Room: Living room“; Schalter „Set as favourite“ (Als Favorit); „Done“. Am Fernseher: „You were registered with SmartThings successfully.“ mit „OK“.
- **Weg dorthin:** automatisch; 1 Tipp „Done“, dann Gerät antippen (B9).
- **Belege:** V22 (00:58–01:07).

### B9: Nr. 3 – TV-Steuerseite (Karte des Fernsehers)
- **Zweck:** Fernseher-Seite mit Inhalten und Bedienung.
- **Inhalt von oben nach unten:** Zurück-Pfeil, Gerätename „55" Crystal UHD“, darunter „My home › Living room“, Profil-Symbol, Drei-Punkte; Suchfeld „Search“; Karussell „Holiday Movie Magic“; App-Leiste (YouTube, Netflix, Prime Video, Apple TV, Sling, Hulu); Bedienleiste Power (rot), Quelle, „Share“ (Teilen), „123“; großes dunkles Touchpad mit roten Pfeilen an den Rändern; unten Zurück, Home, Zahnrad, Mikrofon. V22 zeigt hier den Bereich „Sources & Apps“ (Quellen und Apps) und ausgegraut „Camera sharing“.
- **Gesten:** Wischen auf dem Touchpad bewegt die Auswahl am TV.
- **Weg dorthin:** 2 Tipps ab Start (Devices, Kachel).
- **Unterschiede:** V9 zeigt Touchpad statt Steuerkreuz; V22 zeigt Steuerkreuz (B10). Sprecher V9 unsicher, ob Mikrofon funktioniert.
- **Belege:** V9 (00:04, 01:04–01:15); V22 (01:06).

### B10: Nr. 3 – Vollbild-Fernbedienung
- **Inhalt von oben nach unten:** Power (rot), drei Punkte (Layouts wischen), Lupe; großes graues Steuerkreuz mit schwarzer Mitte; Zurück, Home, „Guide“ (unsicher); „1 2 3“-Taste und vier Farbtasten; beim Scrollen: „VOL“-Wippe, Stumm, „CH“-Wippe; App-Leiste (Disney+, Apple TV, YouTube, Samsung Internet, Google Play Movies & TV, Prime Video).
- **Gesten:** seitlich wischen zwischen Layouts; nach unten scrollen.
- **Belege:** V22 (01:09–01:17).

### B11: TVRem – Einführung
- **Inhalt von oben nach unten:**
  - Seite 1: „Welcome to TVRem“ (Willkommen bei TVRem), Untertitel je nach Fassung „Turn your iPhone into a smart TV remote.“ (V6) bzw. „Turn your iPhone into a universal TV remote in one tap.“ (V11, V21) bzw. „Turn your phone into an universal TV remote. Quick connection - up to seconds.“ (V19); in V1 Folgeseite „Compatible with major TV brands“ (kompatibel mit bekannten Marken).
  - Seite 2: „Essential features in one place“ (Wichtigste Funktionen an einem Ort), „Switch channels, control volume, and use voice commands — all in seconds.“ (Sender wechseln, Lautstärke, Sprachbefehle – in Sekunden).
  - Gelber Knopf „Continue“ (Weiter); Fortschritt „STEP 1 OF 3“ (Schritt 1 von 3).
- **Weg dorthin:** erster Start; 2 Tipps bis zur Fernbedienung (Seite 3 in keinem Video zu sehen).
- **Widerspruch:** „STEP 1 OF 2“ nur V6; neuere Fassung 3 Schritte.
- **Belege:** V1 (00:52–00:53), V6 (00:57–00:59), V7 (00:58), V11 (00:55), V17 (00:34), V19 (00:10–00:12), V21 (00:11–00:12).

### B12: TVRem – Fernbedienung (Startseite)
- **Zweck:** Hauptbedienung auf einer Seite.
- **Inhalt von oben nach unten (Fassung V21/V19):**
  - Kopfzeile: nicht verbunden gelber Balken „Choose a TV“ / „Tap to connect“ (Fernseher wählen / Tippen zum Verbinden); verbunden grüner Punkt + „living room tv >“; rechts Zahnrad (V19 zusätzlich Tastatur-Symbol; V6 Power, Stumm, Lupe).
  - Reihe Power, Home, Stumm (V17 zusätzlich Input).
  - Großes rundes Steuerkreuz mit „OK“, rechts „EXIT“.
  - Zurück, Play/Pause, Info bzw. Menü; Rücklauf/Vorlauf.
  - Links Wippe „+ VOL -“, rechts „^ CH v“, dazwischen „CH LIST“ (Senderliste), „GUIDE“ (Programmführer), Tastatur-Symbol, Eingang.
  - V1, V11: vier Farbtasten.
  - Unten App-Logos Netflix, YouTube, Prime Video.
- **Menüleiste:** siehe Widerspruch oben (5, 4 oder keine).
- **Unterschiede:** Ziffern nicht auf der Hauptseite (V6: eigener Reiter Ziffernfeld). Sprecher: kostenlos, ohne Werbung (V6, V7, V11, V20).
- **Belege:** V1 (01:13–01:18), V6 (00:24, 01:02–01:06), V7 (00:38), V11 (01:11–01:19), V17 (00:13–00:18), V19 (00:02, 00:48), V20 (00:39), V21 (00:01, 00:36).

### B13: TVRem – Vorschaltseite Netzwerkzugriff
- **Inhalt:** „Local network access is required“ (Zugriff auf das lokale Netzwerk ist nötig), gelber Knopf „Allow Access“ (Zugriff erlauben); danach iOS-Dialog „Allow 'TVRem' to find devices on local networks?“ mit „Allow“.
- **Weg dorthin:** B12 → gelber Balken (1 Tipp).
- **Unterschiede:** V6, V7, V21 zeigen nur den iOS-Dialog (V6 mit Text „Information from networks can be used to determine your location and create a profile of you.“).
- **Belege:** V1 (01:00), V11 (01:01–01:02), V19 (00:23–00:24); V6 (01:09), V7 (01:01), V17 (00:40), V20 (00:52), V21 (00:20).

### B14: TVRem – Suche und Liste „Choose Smart TV“
- **Inhalt:** Ladebild „Connect both your iPhone and Smart TV to the same Wi-Fi...“ (iPhone und Fernseher ins selbe WLAN) mit „Searching for devices...“ (Suche nach Geräten); dann „Choose Smart TV“ (Smart-TV wählen) mit Kacheln samt Markenlogo und Modell („SAMSUNG / living room tv / UN55CU7000FXZC“, „firetv / Kashie's Fire TV / AFTKA“); unten „Can't find TV?“ (Fernseher nicht gefunden?) und „Refresh“ (Aktualisieren).
- **Weg dorthin:** Ersteinrichtung nach B13; TV-Wechsel: TV-Name antippen → anderen Fernseher (2 Tipps), Oberfläche passt sich der Marke an (V20).
- **Belege:** V1 (01:02), V6 (01:12–01:14), V7 (01:04), V17 (00:40–00:43), V19 (00:25–00:27), V20 (00:54, 01:28–01:32), V21 (00:23).

### B15: TVRem – Verbinden-Fenster / PIN
- **Inhalt:** Fenster „Connecting...“ mit „Allow Connection. If the Grant Permission window appears on your TV, please click the Allow button.“ (Wenn am Fernseher das Freigabefenster erscheint, dort „Allow“ drücken) und kleiner Grafik des TV-Fensters (V17). Bei Sony/LG stattdessen „Enter PIN Code“ (PIN eingeben) mit „Pair“ (Koppeln); am TV „Device pairing request“ mit 6-stelligem Code, danach „TV Remote is paired successfully“.
- **Weg dorthin:** B14 → Fernseher. Gesamt Ersteinrichtung 5 Tipps (V6, V21) bis 7 (V1).
- **Belege:** V1 (01:06), V7 (01:05), V11 (01:06–01:10), V17 (00:48), V20 (00:56–01:02), V21 (00:26).

### B16: TVRem – Touchpad
- **Inhalt:** große dunkelgrau gepunktete Fläche; darunter „RETURN“, „EXIT“, Spulen, Play/Pause, App-Logos.
- **Gesten:** Wischen bewegt einen Mauszeiger am TV.
- **Weg dorthin:** Reiter 2, 1 Tipp.
- **Belege:** V1 (01:16), V6 (02:08–02:13), V11 (00:20, 01:22), V17 (00:15).

### B17: TVRem – Tastatur
- **Inhalt von oben nach unten:** Titel „Keyboard“ (Tastatur), gelb „Cancel“ (Abbrechen); Hinweis „Keyboard input is available only in text fields on your TV“ (Tastatur geht nur in Textfeldern am Fernseher); gelbe Eingabelinie mit „X“ und gelbem Mikrofon; iOS-Tastatur.
- **Weg dorthin:** 1 Tipp (Tastatur-Symbol), dann Text („stranger things“).
- **Widerspruch:** V20 liest „is matching only to text fields“; vermutlich Lesefehler, die Mehrheit (6 Videos) gilt.
- **Belege:** V1 (01:22–01:24), V6 (01:58–02:03), V7 (01:18), V11 (01:26–01:31), V17 (00:22), V20 (01:08–01:11), V21 (00:29–00:34).

### B18: TVRem – Mikrofon
- **Inhalt:** Titel „Microphone“, gelb „Cancel“, großes gelbes Mikrofon, „Listening...“ (Hört zu).
- **Weg dorthin:** 1 Tipp.
- **Belege:** V1 (01:28–01:35), V7 (01:21), V11 (01:42).

### B19: TVRem – App-Starter
- **Inhalt:** Kachelraster: Netflix, YouTube, Internet, Spotify, Prime Video, Disney+, Hulu, Apple TV, Max, Pluto TV, Plex, Tubi.
- **Weg dorthin:** Reiter 3 (1 Tipp) + Kachel (2). Schneller: App-Logo unten auf B12 (1 Tipp).
- **Unterschiede:** Universal TV Remote Control IQ (V5 00:13) „Launch TV Apps – Your favorites, one tap away“ (TV-Apps starten – deine Favoriten einen Tipp entfernt).
- **Belege:** V1 (01:45, 02:42), V6 (01:33–01:42), V17 (00:27).

### B20: ControlMeister – Einführung
- **Inhalt (4 Seiten):** „Get started with ControlMeister“ / „Get Started“; „Connect to your TV on your Wi-Fi network“ (Verbinde dich im WLAN mit dem Fernseher) / „Next“; „All the remote control options you need“ (Alle Fernbedienungs-Funktionen) / „Next“; „Navigating has never been easier“ / „Next“ bzw. „Skip“ (Überspringen).
- **Weg dorthin:** erster Start, 4 Tipps.
- **Belege:** V8 (01:41–01:50).

### B21: ControlMeister – Suche, Liste, Zulassen
- **Inhalt in Folge:** iOS-Abfrage „“ControlMeister“ would like to find and connect to devices on your local network“ / „OK“; „No device found“ (Kein Gerät gefunden) mit blauem „TRY AGAIN“ (Erneut versuchen); Liste „Connect to TV“ mit „Samsung 8 Series (43)“; Hinweis „TV 'UE43TU8000WXXN' is waiting for approval“ (Fernseher wartet auf Freigabe) mit „Continue“; am TV „Allow“/„Deny“ mit der echten Fernbedienung.
- **Weg dorthin:** nach B20; ca. 16 Schritte gesamt inkl. WLAN-Prüfung am Handy und TV.
- **Belege:** V8 (01:54–02:18).

### B22: ControlMeister – Fernbedienung
- **Inhalt von oben nach unten:** „[TV] Samsung 8 Series (43)“, „X“; Power (rot), „SOURCE“; „TOOLS“, „INFO“; Steuerkreuz um „ENTER“; „RETURN“, „EXIT“; „MENU“, Smart-Hub-Würfel, „GUIDE“; Lautstärke +/– mit Stumm, Kanal +/– mit „CH LIST“. Ziffernfeld als Umschaltung.
- **Menüleiste:** V8 5 Reiter „Remote“, „Touchpad“, „Keyboard“, „Apps“, „Settings“; V10 (Werbevideo) 4 Symbole ohne Apps.
- **Belege:** V8 (02:27, 03:43, 03:53); V10 (00:15–00:30).

### B23: ControlMeister – Touchpad
- **Inhalt:** vier Farbtasten (V10 „A/B/C/D“); Medientasten; große Fläche mit Hand-Symbol, Text „Use the touchpad to have full control of the mouse pointer on your TV“ (Mit dem Touchpad steuerst du den Mauszeiger am TV).
- **Belege:** V8 (03:13–03:20); V10 (00:40–00:47).

### B24: ControlMeister – Tastatur-Fenster „TV Keyboard found“
- **Zweck:** Öffnet sich selbst, sobald am Fernseher ein Textfeld aktiv ist.
- **Inhalt:** „TV Keyboard found“ (TV-Tastatur gefunden), „Enter your text and press Send.“; Eingabefeld; „Cancel“, „Send“ (Senden); iOS-Tastatur.
- **Weg dorthin:** 0 Tipps (automatisch).
- **Belege:** V8 (03:21–03:32); V10 (00:31–00:39).

### B25: Smart Remote Plus – Fernbedienung
- **Inhalt von oben nach unten:** TV-Name („Games Room PS5 Pro“), Status „Connected“ / „Reconnecting...“ / „Sending...“; Lautstärke-Schieber mit echtem TV-Wert („16“), darunter –, Stumm, +; Umschalter „Touchpad“ / „D-Pad“; Touchpad mit „Swipe to move cursor / Tap to click“ (Wischen bewegt Zeiger / Tippen klickt) und Scroll-Pfeilen; „Home“, „Back“, „Menu“, „Apps“; vier HDMI-Tasten mit TV-Namen („1 / PS5“, „2 / Xbox“, „3 / Switch2“, „4 / PC“); roter Power-Knopf unten.
- **Menüleiste:** keine.
- **Bezahlung (mündlich):** gratis mit Werbung, einmalig 2.99 (Währung nicht genannt) für werbefrei und unbegrenzt.
- **Belege:** V12 (00:00, 00:50, 01:46–01:56, 06:22–06:41).

### B26: Smart Remote Plus – „Select TV“
- **Inhalt:** Liste gekoppelter Fernseher, „Edit“ oben links, „+ Add New TV“ unten.
- **Weg:** TV-Name (1) → Fernseher (2) → Power (3), Fernseher schaltet sich ein.
- **Belege:** V12 (00:59–01:14).

### B27: Smart Remote Plus – „Launch App“
- **Inhalt:** Raster: Netflix, YouTube, Prime Video, Apple TV, Disney+, Rakuten TV, Live TV.
- **Weg:** „Apps“ (1) → App (2).
- **Belege:** V12 (02:21–02:29).

### B28: Smart Remote Plus – „Edit Widget“
- **Inhalt:** „TV“ (Ziel-Fernseher), Schalter „Show TV Name“, „Button 1“ bis „Button 10“, „HDMI 1 Label“ bis „HDMI 4 Label“. Dazu Sperrbildschirm-Widgets und Kontrollzentrum-Knöpfe.
- **Belege:** V12 (03:44, 03:59–04:20, 05:18, 05:44).

### B29: Werbe-Universal-App – Fernbedienung
- **Inhalt von oben nach unten:** Kopfleiste TV-Symbol mit Wellen, 9-Punkte-Raster (Ziffernblock), rotes Power; „SMART“ bzw. „HOME“ und „INPUT“; Steuerkreuz mit „OK“; „BACK“, „EXIT“; vier Farbtasten; Lautstärke-Wippe, „MENU“, Programm-Wippe „P“; Stumm, „INFO“, Aufnahme-Punkt; Werbebanner unten („Remove ADS“, „VPN One“).
- **Gesten:** 9-Punkte → Ziffern 1–9, 0 (V25 zusätzlich „TOOLS“, „GUIDE“). Helles und dunkles Design.
- **Unterschiede:** Name „Universal“ (V2), „Universal Remote Controller“ (V3), „universal fernbedienung“ (V25); gleiche Oberfläche.
- **Belege:** V2 (00:00, 00:44, 01:08); V3 (00:20, 00:37, 01:27, 01:52); V25 (00:51–00:52).

### B30: Werbe-Universal-App – Suchseite mit Voraussetzungen
- **Inhalt:** „Find your TV“ (Finde deinen Fernseher) bzw. „Smart TV“; „Your Television must have been on for at least 30 seconds“ (Fernseher seit mindestens 30 Sekunden an), „Your TV and Phone must be on the same network.“ (selbes Netz); blauer Knopf „SCAN“ / „START A SCAN“ / „START“. V25 auf Deutsch, drei Hinweise.
- **Danach:** ganzseitige Werbung (V3 Video-Werbung, V25 Parfum-Werbung, mit „X“ schließen).
- **Belege:** V2 (01:38); V3 (00:47–00:51); V25 (00:38–00:42).

### B31: Werbe-Universal-App – Gefundene Geräte
- **Inhalt:** „Devices found“ (Gefundene Geräte) bzw. „Pick a compatible device“ bzw. „Geräte“; Einträge („VIERA E6 Series“, „[TV] Samsung 6 Series (55)“ mit IP); Status „Connected“; unten „Retry“ und „Use TV IP address“ (IP-Adresse von Hand); Werbebanner. V25: roter Balken „Verbindung zum Fernseher“.
- **Weg:** TV-Symbol (1) → Scan (2) → Werbung schließen (3) → Gerät (4).
- **Belege:** V2 (01:46); V3 (01:06); V25 (00:43–00:52).

### B32: Werbe-Universal-App – Menü
- **Inhalt:** „Settings“: „Disable Haptic Feedback“, „Enable Dark Mode“, „Get a new remote“; „Premium“: „Remove ads“, „Restore purchasing“; „Technical support“: „Contact“, „More apps“, „Rate the application“; „Social“: „Website“, „Like us on Facebook“, „Chat with us“, „Follow us on Twitter“.
- **Weg:** B30 → Drei-Striche (2 Tipps ab Start).
- **Belege:** V3 (01:46–01:51).

### B33: Vergleich – weitere Bezahlseiten
- **„TV Remote - Universal“ (V7 App 3):** „GET PRO ACCESS“; „UNLOCK REMOTE CONTROL“, „HANDY TV KEYBOARD“, „SWITCH APPS & CHANNELS“, „AD-FREE EXPERIENCE“; hervorgehoben „YEARLY ACCESS Just $24.99 per year“ („$0.48 per week“); „3-DAY FREE TRIAL then $6.99 per week“; „Continue“. Tastatur, Ziffern, App-Starter gratis ausgegraut.
- **„TV Control Remote“ (V7 App 5, Android):** „Ready to Use“; „Weekly access: Only $2.99/month“ (Text widersprüchlich, Jahr 29,99 $); „Lifetime access: Only pay once and enjoy for $59.99“; Tastatur gratis.
- **TVSMART (V18):** nur im App Store „Weekly Smart TV Remote control, trackpad & cast...“ und „FREE TRIAL“, ohne Preis.
- **Belege:** V7 (03:38–03:45, 05:41–05:58); V18 (00:08).

### B34: TVSMART (V18) – Einführung
- **Inhalt:** Seite 1 „Select Themes“ (Designs wählen), „Swipe & choose your favorite themes“, Karussell, blau „CONTINUE“; Seite 2 „Access to network“, „Ensure the app has access to the local network“ mit Bild des iOS-Schalters, „CONTINUE“.
- **Belege:** V18 (00:13–00:19).

### B35: TVSMART (V18) – „Devices List“ und PIN
- **Inhalt:** Lupe „Searching...“, „X“, Link „You can't find your TV?“; Eintrag „[TV] webOS TV UK6540PTD / LG Electronics.“; Hinweis „Scroll down to refresh“; Fenster „Pairing with device“, „Please enter the pin code“, 5-stellige PIN, „OK“/„Cancel“.
- **Weg:** 2 Tipps Einführung + Gerät + PIN + OK.
- **Belege:** V18 (00:20–00:28).

### B36: TVSMART (V18) – Fernbedienung mit „Control / App / Cast“
- **Inhalt:** Hamburger, Dropdown „Roku Living Room“ / „Connected“, Diamant (Premium), Herz; Segmente „Control“, „App“, „Cast“; Power, Zahnrad, Home, Stern; lila Steuerkreuz; Medientasten; breiter „VOL“-Regler. Reiter „App“: Suchfeld „Search app/channel“, Raster (Netflix, Youtube, Hulu, Apple TV, Prime Video, ESPN); nach Antippen springt die App zurück auf „Control“.
- **Unterschied:** Einführungs-Vorschau zeigt 5 Reiter unten („Control“, „Touchpad“, „Channels“, „Cast“, „Theme“).
- **Belege:** V18 (00:15, 00:29–00:35).

### B37: Remote for Android TV – Kopplung und Layout-Wahl
- **Inhalt in Folge:** „Choose a TV“, Liste „Televisions“ mit IP, „Connect“; „Enter passcode displayed on your television.“ / „Submit“ (6-stelliger Code am TV „Device pairing request“); „Give a nickname to this device.“ / „Done“; „Please select your preferred layout“: „Touchpad – Swipe based control, quick and convenient.“ oder „D-pad – Tap based control, based on physical remote.“, „Next“.
- **Belege:** V4 (01:14–01:45).

### B38: Remote for Android TV – Fernbedienung
- **Inhalt:** Zahnrad, Gerätename, Power; App-Leiste (Netflix, YouTube, Prime Video, Disney+, „+“); Steuerkreuz; links „VOL 24“, Mitte Stumm, Zurück, Home, Mikrofon, Tastatur, rechts „CH 4“; schmaler Werbebanner oben (03:07). Tastatur-Fenster „Start typing...“.
- **Belege:** V4 (01:45–03:07).

### B39: Remote control for LG – Einrichtungs-Folge
- **Inhalt in Folge:** Datenschutz-Fenster mit „Consent“; „Select a remote“ (Fernbedienung wählen, Karussell echter Modelle); „Let's locate your TV“ / „Continue“; iOS Standort „Allow While Using App“ und Netzwerk „Allow“; „Select a device“ mit Kasten „Make Sure“ (TV an, selbes WLAN), „AVAILABLE DEVICES“, unten „Having Trouble?“ und „Add TV manually“; „Input Request“ für 8-stellige PIN, „Submit“.
- **Tipps:** ca. 21 Aktionen inkl. App-Store.
- **Belege:** V13 (00:55–01:41).

### B40: Remote control for LG – Fernbedienung
- **Inhalt:** Nachbildung einer LG-Fernbedienung: Power, „RATIO“, „INPUT“; Ziffern 1–0 mit „LIST“, „Q.VIEW“; „VOL“, „FAV“, „PAGE“; „MUTE“, „GUIDE“, „INFO“; „TEXT“, „T.OPT“, „Q.MENU“; Steuerkreuz mit „SETTINGS“, „BACK“, „EXIT“; Farbtasten; Medientasten. Kopf: Zurück, „Remote...“, Mikrofon, Zahnrad.
- **Belege:** V13 (01:44).

### B41: 2Kit Roku & Fire TV – Fernbedienung und „Pick a device“
- **Inhalt:** Kopf Raster, Power/Verbinden, Menü (V15: Tastatur, Power); Status „Not Connected“; Steuerkreuz; Zurück, Home, Stern; Wiederholen, Mikrofon („Use your voice to open a channel! Press and hold to speak.“), Raster; Lautstärke –, Stumm, +; Fußzeile „Connected to: Bob's Fire TV“. Fenster „Pick a device“; bei Fire TV 4-stellige PIN + „Confirm“, bei Roku ohne PIN. Hell/dunkel nach System. Tastatur-Hinweis „Keyboard inputs are only possible if an input is required and a virtual keyboard appears on your connected ... device.“
- **Weg:** Roku 2 Tipps; Fire TV ca. 7.
- **Belege:** V14 (00:15–00:54, 01:13–01:29); V15 (00:13–00:20, 01:09).

### B42: 2Kit Roku & Fire TV – Kanäle und Spiegeln
- **Inhalt:** Seitenmenü „Channels“ von rechts mit Segmenten Remote, „Video & TV Cast“, „Screen Mirroring“; Kanalliste. Spiegeln zeigt nur QR-Code „Please scan the QR Code and download Screen Mirroring for Roku...“ (Fremd-App).
- **Weg:** Raster (1) → Kanal (2).
- **Belege:** V15 (00:38–00:55); V14 (00:56–01:00, 01:23–01:25).

### B43: Amazon Fire TV – Geräteauswahl und Code
- **Inhalt:** „Gerät zum Verbinden auswählen“; unten „Anmelden“ mit „Melden Sie sich auf Ihrem Amazon-Konto an, um mehr über Ihr Fire TV oder Ihren Stick zu erfahren“ (freiwillig); „Geben Sie den 4-stelligen Code ein, der auf Ihrem Amazon Fire TV angezeigt wird“.
- **Belege:** V23 (00:35–00:49).

### B44: Amazon Fire TV – Touchpad mit Gesten-Hinweisen
- **Inhalt:** oben 5 Symbole (Tastatur, Zahnrad, Mikrofon, Raster, Fernbedienung); großes Touchpad; Zurück, Home, Menü; Spulen, Play/Pause. Erst-Hinweise „Tippen, um auszuwählen 1/2“, „Streichen, um zu navigieren 2/2“. Tastatur: Eingabezeile mit gelber Linie. Raster → „Meine Apps und Spiele“. Zahnrad → „Ruhemodus“, „Einstellungen“. Mikrofon durch Herunterziehen.
- **Belege:** V23 (00:52–02:01).

### B45: Apple TV Remote – Passcode und Touchpad
- **Inhalt:** „Enter Passcode on Apple TV“, „To use your iPhone as a remote, enter this code on your Apple TV“ (4-stellig); danach Dropdown „Apple TV“, großes Touchpad, Zurück, Taste mit Pfeil, Home, Play/Pause.
- **Weg:** 9 Schritte am Handy + Eingabe am TV mit vorhandener Fernbedienung; Code unter Zeitdruck.
- **Belege:** V24 (00:17–01:33).

### B46: VIZIO – Anmeldung und Zustimmungen
- **Inhalt in Folge:** iOS „Allow 'VIZIO' to track your activity...“; „VIZIO – The ultimate entertainment companion.“ / „GET STARTED“; „Stay in the know“ / „GOT IT“; Bluetooth-Abfrage; „EMAIL“, „PASSWORD“, „SIGN IN“, Google/Facebook/Apple, „CREATE AN ACCOUNT“; „Review Policy – Mobile Streaming Data Collection“ / „ACCEPT“.
- **Belege:** V31 (00:22–00:51).

### B47: VIZIO – „SELECT A DEVICE“ und „ENTER PIN“
- **Inhalt:** Liste mit Filtern „Soundbar“, „TV“; „ENTER PIN“, „Look for the four digits displayed on your VIZIO TV“, Knopf „REQUEST A NEW CODE“ (Neuen Code anfordern).
- **Menüleiste:** „Home“, „Remote“, „Search“, „WatchFree“, „My Devices“.
- **Belege:** V31 (00:54–01:03).

### B48: VIZIO – Fernbedienung
- **Inhalt:** „FIX369'S VIZIO TV >“, rot „TURN OFF“; App-Leiste (Hulu, Prime Video, WatchFree+, Philo, Netflix); „INPUT“, „MENU“, Mikrofon, Home, Zurück; quadratisches Steuerkreuz mit „OK“; Stumm, –, +, Kanal ab/auf, Tastatur.
- **Belege:** V31 (01:08).

### B49: IR-Apps – Infrarot-Einrichtung
- **Inhalt (V26):** Start „REMOTE CONTROL“ mit „Remote Device“ und „Screen Mirroring“; Android-Abfrage Geräte in der Nähe; „Your Remotes“ mit „+“; „Remote Category“ → „TV Remote“; „TV Brand“ (alphabetisch) → „Acer“; Hinweis „There are 3 remotes for your Acer TV...“ / „OK“; „TV Remote (01/03)“, Power, „Is Acer Remote (1) is working?“ / „Yes“; „Edit Remote“ mit „Device name“ und Raum-Schnellwahl „Living Room“, „Bedroom“, „Dining Room“, „Office“; „Paired“. Ergebnis: Fernbedienung mit Steuerkreuz, VOL/CH, Farbtasten und Ziffernblock auf einer Seite.
- **Unterschiede:** Mi Remote (V30): „Is TV on?“, „Point the remote at TV and tap the button. Make sure TV responds.“, „Checking available configurations 1/19“. Codematics (V32): „Smart TV Remotes“ / „IR TV Remotes“, „Select your TV brand“ mit Suche, 2 Tipps, Werbebanner.
- **Tipps:** 7 (V26), 2 (V32). Nur mit Infrarot-Sender (Android).
- **Belege:** V26 (00:29–00:52); V30 (02:02–02:11); V32 (02:37–03:48).

### B50: Cast-Apps – Übertragen und Spiegeln
- **Inhalt:** V5 Reiter „Cast“: „Cast Photos & Videos“ mit Kacheln „Photos“, „Videos“, „Screen Mirroring“, „Available on supported TVs*“, „*Compatibility and features vary by TV model“. V27: „Cast Photos“ und „Cast Videos“ mit grünem Cast-Knopf und Galerie unten. V29: Reiter „TV Mirror“ (TV-Bild aufs Handy), „Mirroring“ (Handy auf TV, Android-Abfrage „START NOW“), „Camera“.
- **Unterschied:** TVRem und Nr. 2 haben Cast-Reiter, Inhalt in keinem Video gezeigt.
- **Belege:** V5 (00:16–00:19); V27 (00:06–00:13); V29 (03:16–03:49).

### B51: CShare – Maus-Touchpad mit Leuchtspur
- **Inhalt:** rot „Close“; große Fläche mit Gitter; Unterreiter „Mouse“, „Touch“, „Keys“, „Apps“; Regler „VOL-“/„VOL+“; Leiste Home, Zurück, Tastatur, Menü, Gerätewechsel. Finger zeichnet blaue Spur.
- **Belege:** V29 (02:05–02:35).

### B52: Panasonic TV Remote 2 – Seitenleiste und Geräteauswahl
- **Inhalt:** „Willkommen bei TV Remote 2“; „Geräteauswahl“ / „Suche VIERA TVs“ → „VIERA ET5 Series“; iOS-Abfrage Fotos. Fehler (Android): „Kein VIERA TV gefunden. Alle Geräte müssen am selben drahtlosen Netzwerk angemeldet sein.“ mit „Test Modus“. Seitenleiste: „TV Steuerung“ (Fernsteuerung, Tastatur, Gamepad), „Swipe & Share“ (Swipe & Share, Web Browser), „Einstellungen“ (Einstellungen, Geräteauswahl). Fernbedienung mit wischbaren Seiten (Tasten, Sondermenü, Ziffern, Medien, Steuerkreuz).
- **Belege:** V16 (02:13–02:41, 03:15–03:48, 04:03–05:15).

### B53: Smartify – Willkommen, Liste, PIN
- **Inhalt:** „Welcome! Start connecting your devices“ / „Smart TV and device must be located in the same Wi-Fi network.“, rot „CONNECT“; „Discovered devices“ → „[TV][LG]32LN570B-UH“; „Pairing with device“ mit 6-stelliger PIN. Fernbedienung: Power, VOL/CH-Spalten, Home, „MUTE“, „APPS“, „123“, „CHANNELS“, „LIST“, „INPUT“, „Q.VIEW“, „SETTINGS“, „Q.MENU“, Steuerkreuz, „BACK“, „EXIT“.
- **Belege:** V32 (01:24–01:50).

---

## Wege

1. **Nr. 2 – Erststart bis Fernbedienung:** Start → iOS „Allow“ (1) → Fernseher in B1 (2) → B2 Bezahlseite sperrt; nach Schließen kurz B3, dann erneut Erinnerung. 2 Tipps bis zur Sperre, Fernbedienung ohne Abo nicht dauerhaft nutzbar. (V7 02:07–02:12)
2. **Nr. 3 – Fernseher hinzufügen:** B4 → „+“ (1) → „Scan nearby“ (2) → Fernseher (3) → B7 PIN 8 Ziffern + „Done“ (4) → B8 „Done“ (5) → Gerät antippen (6) → B9. 6 Tipps + 8 Ziffern, Konto und Internet nötig. (V22 00:09–01:07)
3. **Nr. 3 – Fernbedienung öffnen (schon gekoppelt):** B4 → „Devices“ (1) → Kachel (2) → B9. 2 Tipps. (V9 00:49–01:04)
4. **TVRem – Ersteinrichtung:** B11 „Continue“ (1, 2) → B12 gelber Balken (3) → B13 „Allow Access“ (4) → iOS „Allow“ (5) → B14 Fernseher (6) → B15, ggf. „Allow“ am TV mit alter Fernbedienung oder PIN. 5–7 Tipps. (V1, V6, V17, V19, V21)
5. **Text am Fernseher eingeben:** TVRem B12 → Tastatur-Symbol (1) → tippen (B17). ControlMeister: 0 Tipps, Fenster öffnet sich selbst (B24). Fire TV: Tastatur-Symbol (1) (B44). (V1, V8, V23)
6. **TV-App starten:** TVRem App-Logo auf B12 (1 Tipp) oder Raster + Kachel (2); Smart Remote Plus „Apps“ + App (2); 2Kit Raster + Kanal (2); TVSMART Reiter „App“ + Kachel (2, springt zurück auf „Control“). (V6, V12, V15, V18)
7. **Fernseher wechseln:** TVRem TV-Name + anderer TV (2 Tipps, Oberfläche passt sich an); Smart Remote Plus TV-Name + TV + Power (3, schaltet ein). (V20 01:28, V12 00:59)
8. **Kopplung mit PIN am Fernseher (Vergleich):** Fire TV 2Kit: Power (1) + Gerät (2) + 4 Ziffern + „Confirm“ (3); VIZIO: Reiter „Remote“ (1) + Gerät (2) + 4 Ziffern, mit „REQUEST A NEW CODE“; LG-Apps: 5- bis 8-stellige PIN. Roku ohne PIN: 2 Tipps. (V14, V31, V13, V18)
9. **Werbe-Universal-App – Kopplung:** TV-Symbol (1) → „START A SCAN“ (2) → Vollbild-Werbung schließen (3) → Gerät (4). (V3, V25)
10. **Infrarot-Einrichtung (Android):** „Remote Device“ → „+“ → „TV Remote“ → Marke → „OK“ → Power testen → „Yes“ → Name/Raum → „Paired“: ca. 7 Tipps (V26); Codematics: „IR TV Remotes“ → Marke: 2 Tipps (V32).

---

## Lücken

- **Nr. 1 (Smart Fernbedienung Universal) fehlt ganz:** kein Video zeigt die App unter diesem Namen. Menüleiste, Startseite, Einrichtung und Bezahlseite des Leitbilds sind unbelegt.
- **Nr. 2 nur in einem Videoabschnitt (V7, ca. 1 Minute):** Touchpad, Cast, Apps, Einstellungen, Tastatur, Fehlerfall, Kündigung und deutsche Oberfläche nicht gezeigt; App-Store-Bilder in V13 nicht ausgewertet.
- **Nr. 3 SmartThings:** Anmeldung/Konto, Tastatur, Fehlerfall und Einstellungen nicht gezeigt. Die in `nachsuche.md` gelisteten Videos 33–53 (Nr. 2 ersatzweise, Nr. 3 SmartThings) sind noch nicht ausgewertet.
- **Kein Video zeigt Einstellungsseiten** der Universal-Apps außer V3 (B32); TVRem-Einstellungen, -Cast und -Ziffernfeld nie geöffnet.
- **Fehlerfall** nur in V8 („No device found“) und V16 („Kein VIERA TV gefunden“) durchgespielt; „Can't find TV?“ (TVRem) nie geöffnet.
- **Fassungen:** Für TVRem fehlen Versionsnummern; die Reihenfolge der drei Menüleisten-Fassungen ist nur über das genannte Jahr („2025“, „2026“) erschlossen.
- **Preise in Euro** und deutsche Bezahlseiten: kein Beleg; alle Preise in US-Dollar aus V7.
