# Leitbild aus Videos: SchlafTagebuch

Grundlage: 26 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:19 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Schlaf-Tagebuch-Apps (Produktrecherche)

**Pfad im Projekt-Repository:** `docs/leitbild/videos/SchlafTagebuch/`  
**Kontext:** Chat „1 App-Programmierung › Schlaf-Tagebuch“ (Konto 1, Zweig `claude/schlaf-leitbild`), Recherchestand 14.12.2026.

---

## ## Kurzurteil
Die analysierten Videos zeigen am Beispiel von *Sleep Cycle* (sowie punktuell *Pillow* und *AutoSleep*) etablierte, hochgradig benutzerfreundliche Schlaftracking-Konzepte, die den Spagat zwischen schneller Abend-Bedienung und datenreicher Langzeit-Statistik meistern. Während die Kombination aus intelligentem Wecker und automatischen Sensormessungen das visuelle Alleinstellungsmerkmal bildet, offenbaren wissenschaftliche Tests und Nutzerberichte deutliche Schwächen bei der Messgenauigkeit (insbesondere durch Fremdgeräusche und falsche Schlafphasen-Klassifizierungen) sowie einen erheblichen Akkuverbrauch. Ein rein manuell geführtes Tagebuch kann diese Schwachstellen umgehen, indem es den Fokus konsequent auf die korrelationsbasierte Auswertung subjektiver Befindlichkeiten legt.

---

## ## Menüleiste

Die Menüleiste am unteren Bildschirmrand (bzw. im Ausnahmefall am oberen Rand) hat sich im Laufe der Jahre und Betriebssystem-Versionen gewandelt. Die neuere App-Fassung konsolidiert die Struktur auf 4 bis 5 Reiter, während in älteren Versionen eigenständige Tabs für Anleitungen oder Tests existierten.

| Position | Name original | Deutsch (Soll-Übersetzung) | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **Reiter 1** | `Sleep` / `Alarm` / `Schlaf` / `Wecker` | Schlaf / Wecker | Startseite zur Weckzeit-Auswahl, Modus-Konstruktion und Aktivierung. | Video 1 (00:35), Video 5 (06:50), Video 6 (01:02), Video 11 (02:53), Video 18 (01:56) |
| **Reiter 2** | `Journal` / `Protokoll` | Tagebuch / Protokoll | Detail-Auswertung der vergangenen Nacht mit Schlafphasen-Kurve, Notizen und Messwerten. | Video 1 (00:48), Video 6 (01:02), Video 10 (01:08), Video 18 (04:20) |
| **Reiter 3** | `Statistics` / `Statistik` / `Trends` | Statistik / Trends | Langzeitanalysen, Filter (Tage/Wochen/Monate), Ländervergleiche und Einflussfaktoren. | Video 1 (00:49), Video 5 (14:08), Video 6 (01:02), Video 11 (05:47), Video 18 (04:58) |
| **Reiter 4** | `Profile` / `Profil` / `Settings` | Profil / Einstellungen | Benutzereinstellungen (Töne, Weckphase), Kontoverwaltung, Cloud-Sicherung und Premium-Status. | Video 1 (00:54), Video 5 (14:08), Video 6 (01:02), Video 10 (01:08), Video 18 (06:54) |
| **Reiter 5** *(optional)* | `Mehr` / `Programs` / `Instructions` | Mehr / Programme / Anleitung | *Nur in bestimmten Versionen:* Detaileinstellungen (Sensoren) oder geführte Entspannungsprogramme. | Video 11 (08:19), Video 1 (00:43), Video 4 (03:18 - alt), Video 22 (00:33 - alt) |

### Chronologische Abwägung und Widersprüche:
*   **Widerspruch (Zahl der Reiter):** Ältere App-Fassungen (z. B. Video 4 von 2015 oder Video 22/24 von 2016) nutzen 4 Reiter mit einem dedizierten `Instructions`- oder `News`-Tab. Neuere Versionen (Video 1, 5, 11 von 2024–2026) ersetzen diesen durch `Profile` bzw. `Mehr` und spalten dafür die Historie oft in `Journal` (Einzelnacht) und `Statistics/Trends` (Langzeitverlauf) auf. **Es gilt die neuere Fassung:** Ein modernes Layout sieht 4 bis 5 Reiter vor, wobei Anleitungen in die Einstellungen bzw. das Profil integriert werden.
*   **Widerspruch (Platzierung der Navigation):** Video 9 (2026) zeigt eine *obere* 5-Icon-Symbolleiste im Auswertungsbildschirm (Wecker, Statistik, Tagebuch, Kalender, Einstellungen). Dies widerspricht der klassischen unteren Tab-Leiste aller anderen Videos (z. B. Video 11, 13). **Abwägung:** Die untere Tab-Leiste hat sich als Standard für die Daumenbedienung auf Smartphones etabliert; obere Symbolleisten treten nur in spezifischen Unteransichten auf.

---

## ## Startseite

Die Startseite (Reiter „Sleep“ / „Wecker“) ist minimalistisch aufgebaut, um die Bedienung vor dem Schlafen so einfach wie möglich zu halten. Der Aufbau von oben nach unten:

1.  **Kopfbereich:**
    *   *Oben links/rechts:* Verknüpfung zur „Einschlafhilfe“ (`Sleep aid`) mit Play-Symbol (Video 1, 00:34; Video 5, 06:50; Video 11, 03:00) oder ein Glockensymbol (Video 19, 00:39).
    *   *Nur Premium-Nutzer:* Hinweisbanner auf Premium-Upgrade am oberen Rand (Video 18, 01:48).
2.  **Zentraler Bereich (Zeitauswahl):**
    *   Ein großes, vertikal scrollbares digitales Auswahlelement (Uhrzeit-Picker / Rädchen) für Stunden, Minuten und AM/PM (Video 1, 00:34; Video 5, 06:50; Video 18, 01:48; Video 19, 00:39).
3.  **Bereich unter dem Uhrzeit-Rädchen (Weckfenster & Modus):**
    *   Ein dynamisches Textfeld, das den gewählten Weckmodus und das berechnete Aufwachfenster anzeigt (z. B. *„Problemlos aufwachen zwischen 6:20 AM - 7:00 AM“* bei einem eingestellten 30-minütigen Fenster) (Video 5, 06:50; Video 11, 03:27; Video 18, 01:48).
    *   Durch horizontales Wischen (Swipe) auf dieser Fläche lassen sich drei verschiedene Modi durchwechseln (Video 1, 00:34–00:39; Video 11, 03:27–04:06; Video 18, 02:03; Video 29, 01:24):
        *   *Modus 1 (Smart Alarm):* Intelligentes Weckfenster (Standard: 30 Minuten).
        *   *Modus 2 (Fester Wecker):* Wecker klingelt exakt zur eingestellten Zeit, kein Aufwachfenster.
        *   *Modus 3 (Kein Wecker):* Reine Schlafanalyse im Hintergrund ohne Alarmfunktion.
4.  **Unterer Bereich (Aktion):**
    *   Ein großer, prägnanter orangefarbener (in älteren Versionen grüner oder blauer) Knopf mit der Aufschrift „Start“ (Video 1, 00:35; Video 5, 07:07; Video 18, 01:48; Video 20, 00:04; Video 23, 04:03).
    *   *Nur ältere Versionen (Video 23):* Ein zusätzlicher Lautstärkeregler am unteren Bildschirmrand mit der Empfehlung zur maximalen Weckerlautstärke.

---

## ## Kernabläufe

### Ablauf 1: „Schlafen gehen“ (Mobilgerät)
1.  **Weckzeit einrichten:** Im Reiter „Schlaf“ / „Wecker“ über das Scrollrad die gewünschte Uhrzeit einstellen (Video 1, 00:35; Video 6, 13:29).
2.  **Weckmodus festlegen:** Per horizontalem Wischen zwischen intelligentem Weckfenster, Festalarm oder reinem Analysemodus wählen (Video 11, 03:27; Video 18, 02:03).
3.  **Starten:** Auf den großen orangefarbenen Button „Start“ tippen (Video 1, 00:35; Video 6, 13:34).
4.  **Schlafnotizen erfassen (sofern aktiv):** Es öffnet sich direkt nach dem Starten automatisch das Fenster „Schlafnotizen hinzufügen“ (Video 6, 13:35; Video 13, 05:00; Video 20, 01:11). Der Nutzer wählt relevante Ereignisse (z. B. Sport, Kaffee, Alkohol) aus und bestätigt mit „Fertig/OK“ (Video 20, 01:15).
5.  **Hinweise quittieren:** Bei den ersten Nutzungen öffnet sich ein „Remember“-Sicherheitsfenster (Gerät an das Ladekabel anschließen und richtig lagern) sowie ggf. ein Schlummer-Hinweis (Video 18, 02:27–02:46; Video 20, 01:18). Mit „OK“ bestätigen.
6.  **Gerät ablegen:** Das Smartphone mit laufender App flach und mit dem Bildschirm nach unten (`face-down`) auf den Nachttisch (bei Mikrofonmessung) oder direkt auf die Matratze neben dem Kopfkissen legen (Video 1, 00:43; Video 2, 04:16; Video 4, 03:18; Video 6, 06:37).
7.  **Nachtbildschirm:** Der Bildschirm dunkelt ab. Er zeigt die aktuelle Uhrzeit, das Weckfenster, einen „Stop“-Button (oft als Swipe-Up/Schieberegler realisiert) und ggf. eine dezente Wellenlinie zur Visualisierung der Audiomessung (Video 18, 02:53–03:03; Video 20, 01:24; Video 27, 00:36).

*   **Zahl der Tipps/Interaktionen:** Mindestens **2 Tipps** (Scrollen + Start) bei inaktiven Zusatzfunktionen (Video 19, 00:40; Video 21, 00:49); bis zu **5 Tipps** bei aktiver Notizeneingabe und Hinweisfenstern (Video 20, 00:10–00:23; Video 23, 04:03–04:26).
*   **Zahl der Tipps/Hinweise zur Platzierung:** Ca. 3 bis 4 konkrete Hinweise (Ladekabel anschließen, Flugmodus aktivieren, Bildschirm nach unten legen, nicht mit dicken Decken abdecken) (Video 2, 04:16; Video 4, 04:24; Video 20, 01:26).

### Ablauf 2: „Schlafen gehen“ (Apple Watch)
1.  Die „Sleep Cycle“-App auf der Apple Watch öffnen (Video 26, 01:08).
2.  Die gewünschte Weckzeit durch Drehen der physischen Digitalen Krone (`Digital Crown`) an der Seite der Uhr einstellen (das 30-minütige Weckfenster berechnet sich automatisch mit) (Video 26, 01:10).
3.  Auf den orangefarbenen Button „Start“ tippen (Video 26, 01:10).
4.  Die Erfassung läuft nun lautlos am Handgelenk; das Wecken erfolgt morgens haptisch über Vibrationssignale (Video 5, 17:02).

*   **Zahl der Tipps/Interaktionen:** **2 Interaktionen** (1 Drehung der Krone, 1 Tipp auf Start) (Video 26, 01:10).

### Ablauf 3: „Platzierungstest“ (Ältere App-Fassungen)
*Hinweis: Dieser Ablauf existiert nur in Versionen, die auf die Messung über den Beschleunigungssensor im Bett angewiesen sind.*
1.  Den Reiter „Test“ oder „News“ aufrufen und zum Bereich „Placement test“ navigieren (Video 23, 02:13; Video 24, 00:54).
2.  Auf den orangefarbenen Button „Start test“ tippen; dieser färbt sich rot zu „Stop test“ (Video 24, 00:55).
3.  Das Smartphone wie in der Anleitung gezeigt auf die Matratze neben das Kissen legen (Video 23, 02:22).
4.  Sich ins Bett legen und von einer Seite auf die andere rollen (Video 23, 03:10). Bei jeder erfassten Bewegung gibt das Gerät ein akustisches Klicken/einen Gong ab, und ein Kreis auf dem Display leuchtet grün auf (Video 23, 03:15; Video 24, 00:58).
5.  Nach erfolgreichem Test auf „Stop test“ tippen (Video 24, 00:56).

*   **Zahl der Tipps/Interaktionen:** **2 Tipps** (Test starten, Test beenden) (Video 23, 02:13–03:05).

---

## ## Weitere Bildschirme

### Morgen-Ansicht (Stimmung, Auswertung)
Nach dem Aufwachen bzw. nach dem Beenden der Aufzeichnung (durch Schieben des „Stop“-Reglers nach oben oder rechts, Video 18, 03:16; Video 22, 01:03) wird dem Nutzer im Reiter `Journal` / `Protokoll` die Auswertung präsentiert:
*   **Stimmungsabfrage:** Direkt nach dem Stoppen des Weckers öffnet sich bei einigen Versionen eine Abfrage der „Weckstimmung“ über 3 Smileys (Rot = schlecht, Gelb = neutral, Grün = gut) (Video 6, 14:39–14:51).
*   **Haupt-Kennzahlen (Kopfbereich):**
    *   Ein großer, farbkodierter Kreisbogen mit dem prozentualen Qualitätswert (z. B. *„87% Quality“*) (Video 5, 15:38; Video 10, 01:10; Video 18, 04:21).
    *   Daneben oder darunter die Gegenüberstellung von Zeit im Bett (z. B. *„8h 31min In bed“*) und geschätzter tatsächlicher Schlafzeit (z. B. *„7h 2min Asleep“*) (Video 5, 15:38; Video 18, 04:21; Video 26, 01:20).
*   **Schlafkurven-Diagramm:**
    *   Ein Liniendiagramm visualisiert den Verlauf der Schlafphasen über die Stunden der Nacht (Video 5, 15:38; Video 18, 04:42).
    *   Die Y-Achse ist vereinfacht in drei Stufen unterteilt: `Awake` / `Weck` (Wach), `Sleep` / `Schlaf` (Leichtschlaf), `Deep sleep` / `Tief` (Tiefschlaf) (Video 5, 15:38; Video 10, 01:10; Video 18, 04:42; Video 26, 01:20).
*   **Kennzahlen-Kacheln (beim Herunterscrollen):**
    *   `Regularity` (Regelmäßigkeit in %) (Video 5, 15:38; Video 18, 04:43).
    *   `Asleep after` (Eingeschlafen nach x Minuten) (Video 5, 15:38; Video 18, 04:43).
    *   `Went to bed` / `Woke up` (Exakte Uhrzeiten für Zubettgehen und Aufstehen) (Video 5, 15:38; Video 10, 01:25).
    *   `Snore` (Schnarchdauer in Minuten/Stunden) – Premium-Nutzer können sich hier kurze Audiosegmente ihrer Geräusche anhören (Video 11, 04:49; Video 18, 04:43; Video 27, 00:49).
    *   `Steps` (Schrittanzahl, synchronisiert aus Apple Health / Google Fit) (Video 5, 15:38; Video 6, 01:17).
    *   `Weather` (Wetterbedingungen der Nacht) (Video 6, 01:17; Video 29, 05:12).
    *   `Heart rate` (Herzfrequenz, sofern eine Smartwatch gekoppelt war) (Video 10, 01:25; Video 18, 04:43).
*   **Aktions-Button:** Ganz unten befindet sich der Button „+ Schlafnotizen hinzufügen“ (bzw. `+ Add sleep notes`), um abendliche Faktoren auch nachträglich einzutragen (Video 5, 15:41; Video 10, 01:25; Video 26, 01:20).

### Tagebuch / Verlauf (Woche, Monat, Statistiken)
Die Langzeit-Statistiken sind im Reiter `Statistics` / `Trends` gebündelt:
*   **Filter-Umschalter (oben):** Ermöglicht die Anzeige nach `Days` (Tage), `Weeks` (Wochen), `Months` (Monate) oder `All` (Gesamte Historie) (Video 5, 14:10; Video 10, 02:04; Video 29, 06:03).
*   **Wöchentliche Zusammenfassung (`Weekly summary`):**
    *   Zeigt Durchschnittswerte für Bettzeit, Regelmäßigkeit und Effizienz inklusive farbiger Trendpfeile (Rot für Verschlechterung, Grün für Verbesserung) (Video 29, 03:09).
    *   Ein Balkendiagramm schlüsselt Schlaf- und Wachphasen für jeden Wochentag (Mon–Sun) auf (Video 29, 03:09).
    *   *Gamification/Benchmark:* Dropdown-Menü „Vergleiche dich mit:“ (`Compare yourself to`), um die eigenen Durchschnittswerte mit Ländern wie Neuseeland, Saudi-Arabien oder Deutschland abzugleichen (Video 5, 14:18; Video 21, 00:20; Video 29, 03:41).
*   **Diagrammkarten untereinander:**
    *   Unter anderem für Schlafqualität (Balkendiagramm), Regelmäßigkeit, Zubettgehzeiten, Aufwachzeiten, Schnarchdauer und Schritte (Video 6, 06:48; Video 10, 02:04).
*   **Einflussfaktoren-Analyse (Notizen-Vergleich):**
    *   Die App wertet aus, wie sich eingetragene Notizen prozentual auf die Schlafqualität auswirken (Video 6, 07:20).
    *   Darstellung in zwei Listen: *„Gesteigerte Schlafqualität“* (z. B. Training +4 %, Nickerchen +4 %) und *„Verminderte Schlafqualität“* (z. B. Red Bull -41 %, Spät gegessen -9 %, Stressiger Tag) (Video 6, 07:20; Video 11, 05:47).
    *   Zusätzlich werden Korrelationen mit externen Faktoren wie Wetter (*„Sonnig“* +3 %, *„Schnee“* -25 %), Luftdruck oder Mondphasen ausgewiesen (Video 5, 14:22; Video 11, 05:47; Video 27, 02:37).

### Einstellungen Wecker (Töne, Fenster, Schlummern)
Die Konfiguration des Weckers erfolgt im Reiter `Settings` oder `Profile` unter den Systemeinstellungen:
*   **Wecktöne (`Sound` / `Ton`):**
    *   *Kostenlose Standard-Töne:* Eine sehr begrenzte Auswahl sanfter Melodien (z. B. „Warme Brise“ / `Warm breeze`, „Waldlichtung“ / `Forest glade`, „Morgennebel“ / `Morning mist`, „Sonnenaufgang“ / `Sunrise`) (Video 6, 08:11; Video 17, 03:07; Video 18, 08:08).
    *   *Premium-Töne:* Eine Liste aus über einem Dutzend zusätzlicher Klänge (z. B. „Nachtigall“, „Stadtgeräusche“, „Traum am Meer“) sowie die Option, eigene Musiktitel (`Use my music` / `Lied auswählen`) aus der Geräte-Mediathek zu laden (Video 6, 08:11; Video 17, 03:51; Video 18, 08:21).
*   **Weckfenster (`Wake up phase` / `Aufwachphase`):**
    *   Bestimmt das Zeitintervall vor der Weckzeit, in dem die App nach einer Leichtschlafphase sucht.
    *   Auswählbare Stufen über Radio-Buttons: `Off` (Deaktiviert, exakter Alarm), 10, 15, 20, 30 (empfohlen), 45, 60 oder 90 Minuten (Video 6, 08:30; Video 10, 05:35; Video 11, 07:31; Video 24, 01:26).
*   **Schlummern (`Snooze` / `Schlummerfunktion`):**
    *   *Option „Intelligent“:* Standardmäßig aktiv. Die Schlummer-Intervalle verkürzen sich bei jedem erneuten Auslösen automatisch schrittweise, um den Nutzer sanft an die Aufwachzeit heranzuführen (Video 6, 08:53; Video 10, 05:54; Video 22, 01:02; Video 24, 01:38).
    *   *Feste Intervalle:* Alternativ lassen sich starre Intervalle (z. B. 1, 2, 3, 5, 7, 9, 10, 15, 20 Minuten) einstellen oder die Funktion komplett ausschalten (`Off`) (Video 24, 01:39).

---

## ## Einstieg und Bezahlseite

### Einstieg (Onboarding & Erst-Fragebogen)
Der Erststart der App verzichtet auf lange Pflichtformulare, führt den Nutzer jedoch durch eine informative Einrichtungssequenz (Video 1, 00:06–00:25):
1.  **Informations-Bildschirm:** Visuelle Erklärung der Leichtschlaf-Aufwachmethode.
2.  **Weckzeit-Ziel:** Aufforderung, die morgige Ziel-Weckzeit festzulegen (mit Option zum Überspringen).
3.  **Ziele definieren:** Anklicken von gewünschten positiven Veränderungen (z. B. erfrischter aufwachen).
4.  **Konto-Optionen:** Erste Registrierungsaufforderung (Google-Account, E-Mail-Registrierung, Apple-Login oder anonymer Einstieg) (Video 1, 00:21; Video 2, 02:13).
5.  **Berechtigungen & Datenschutz:** Abfrage der Mikrofon- und Bewegungssensor-Berechtigungen (Video 2, 02:13) sowie Bestätigung von zwei Checkboxen zur Einstufung der Schlafdaten als Gesundheitsdaten (Video 1, 00:25).

### Bezahlseite & Paywall-Trigger
*   **Wann eingeblendet:** Die Paywall blockiert den Zugriff sofort nach der Ersteinrichtung vor Erreichen der Startseite (Video 1, 00:26) sowie im laufenden Betrieb, sobald gesperrte Features wie Schlafnotizen, Langzeitstatistiken, zusätzliche Wecktöne oder eigene Musik angeklickt werden (Video 11, 05:07; Video 18, 05:24).
*   **Preismodelle und Abo-Stufen:**
    *   *Historische Einordnung (Widerspruch gelöst):* In alten Versionen (Video 4, 22, 23, 24) war die App ein kostenpflichtiger Einmalkauf für **0,99 $ / 1,00 $** im App Store / Play Store. In modernen Versionen ist die App kostenlos, setzt aber auf ein Premium-Abo.
    *   *Modernes Abonnement:*
        *   Jahresabonnement: Variiert je nach Rabatten und Währung zwischen **29,90 € / 29,99 $** (Video 6, 07:50; Video 11, 05:07; Video 18, 05:24) und **39,99 €** (Video 5, 15:54). Der reguläre Standardpreis ohne Rabatte wird vereinzelt mit **49,99 $** pro Jahr angegeben (Video 13, 08:21).
        *   Monatliches Abonnement: **9,99 $** (Video 13, 04:36) bzw. PKR 249 (pakistanische Rupie, Video 1, 00:27).
        *   VIP-Sonderkonditionen: **22,99 €** pro Jahr (Video 13, 04:36).
*   **Testzeitraum:** Standardmäßig wird eine **7-tägige kostenlose Testphase** angeboten (Video 1, 00:26; Video 5, 15:40; Video 18, 05:24). In Einzelfällen wird von einer 30-tägigen Testphase berichtet (Video 6, 07:08).
*   **Gratis-Grenze (Unterschied Free vs. Premium):**
    *   *Kostenlos nutzbar:* Grundlegendes sensorbasiertes Schlaftracking, der intelligente Wecker (mit anpassbarem Weckfenster), Standard-Wecktöne und die tagesaktuelle Journal-Auswertung der letzten Nacht (Video 11, 05:08; Video 16, 08:49; Video 18, 08:29).
    *   *Premium-exklusiv:* Alle Langzeit-Trends (Gratis-Nutzer sehen hier nur unbrauchbare „DEMO-DATEN“, Video 1, 00:49; Video 11, 06:30), Schlafnotizen und deren Einflüsse auf die Qualität, Audioaufnahmen von Schnarchen/Husten zum Anhören, Online-Backup, zusätzliche Wecktöne, eigene Musik und Wetter-Einflüsse (Video 11, 05:08; Video 17, 07:31).

---

## ## Stärken und Beschwerden laut Videos

### Stärken der untersuchten Apps
*   **Hervorragende Usability am Abend:** Extrem einfache Aktivierung des Schlafmodus mit minimaler kognitiver Last („Ein-Knopf-Prinzip“) unmittelbar vor dem Schlafen (Video 16, 08:21; Video 19, 00:40).
*   **Barrierefreie Bedienung:** Vorbildliche und fehlerfreie VoiceOver-Integration auf iOS, die alle Regler und Diagramme auch für blinde/sehbehinderte Nutzer vollständig zugänglich macht (Video 17, 00:22).
*   **Nutzungsfreundliche Gestensteuerung:** Das Aktivieren von „Snooze“ im Halbschlaf durch einfaches Klopfen auf das Gehäuse oder das bloße Anheben des Telefons ist weitaus intuitiver als das Treffen kleiner Touchscreen-Buttons (Video 18, 02:46; Video 24, 01:47).
*   **Hoher Datenschutz (Pillow-App):** Möglichkeit der komplett anonymen Nutzung ohne Kontoerstellung sowie lokale Sicherung direkt im persönlichen iCloud-Speicher des Nutzers (Video 15, 01:34).
*   **Gamification und Motivation:** Die Integration von Länderstatistiken und Wetter-Korrelationen erhöht das Interesse an den Langzeitauswertungen (Video 19, 01:55; Video 27, 02:37).
*   **Abonnement-Alternative (AutoSleep):** Ein faires Einmalzahlungs-Modell (4,99 $) ohne Abofalle wird von Nutzern extrem positiv bewertet (Video 13, 08:24).

### Beschwerden und technische Schwachpunkte
*   **Physische Platzierung im Bett:** Die Notwendigkeit, das Smartphone bei Beschleunigungssensor-Messung direkt auf die Matratze neben das Kissen legen zu müssen, wird als unpraktisch und störend empfunden (Video 22, 01:29).
*   **Verfälschte Messdaten durch Umweltfaktoren:** Haustiere im Bett, Bewegungen des Partners oder konstante Nebengeräusche (z. B. Ventilatoren) führen zu massiven Fehlmessungen und ungenauen Schlafqualitäts-Scores (Video 6, 06:10; Video 8, 00:33).
*   **Wissenschaftliche Ungenauigkeit (Widerspruch zum Versprechen):** Der EEG-Laborvergleich offenbart, dass die App Spitzen in der Bewegungskurve fälschlicherweise als „Leichtschlaf“ einstuft, obwohl sie anatomisch mit dem REM-Schlaf (Traumphase) oder kurzen, unbemerkten Wachphasen korrelieren. Dadurch weckt der intelligente Wecker den Nutzer womöglich ungewollt mitten aus der REM-Schlafphase (Video 26, 08:54–09:07).
*   **Massiver Akkuverbrauch:** Die dauerhafte Nutzung von Mikrofon oder Beschleunigungssensoren im Hintergrund über Nacht entlädt den Telefonakku stark (Gefahr des Weckerausfalls, sofern kein Ladekabel angeschlossen ist) (Video 3, 00:58; Video 8, 00:33; Video 15, 01:29).
*   **Frustrierende Paywall-Einschränkungen:** Das vollständige Sperren von simplen Textnotizen oder grundlegenden Datenverläufen (Überblendung mit störenden Demodaten-Bannern) mindert den Nutzwert der Gratis-Version erheblich (Video 3, 00:52; Video 11, 06:20).
*   **Fehlerhafte Schnittstellen-Synchronisation:** Instabile Datenübernahme von Schritten oder Aktivitäten aus externen Diensten wie Google Fit sorgt für Unzufriedenheit (Video 6, 03:15).

---

## ## Empfehlungen für unsere App

Für die Konzeption und Entwicklung unserer App **„Schlaf-Tagebuch“** (unter der Vorgabe, dass unser Nachtbuch *keine* aktiven Sensormessungen über Nacht durchführt, sondern auf manuellen Einträgen basiert) ergeben sich folgende strategische Richtlinien:

1.  **Akkuschonung und Privatsphäre als USP vermarkten:** Da unsere App im Gegensatz zu *Sleep Cycle* keine ressourcenintensiven Mikrofon- oder Bewegungsmessungen durchführt, sollten wir dies aktiv als Vorteil bewerben: *„Kein Akkuverbrauch über Nacht, kein Datenrisiko – dein Handy bleibt entspannt auf dem Nachttisch.“*
2.  **Abendliche Hürden minimieren (Das Ein-Knopf-Prinzip):** Wenn der Nutzer müde ins Bett geht, darf er nicht mit langen Fragebögen überfordert werden. Der Einstieg am Abend muss mit einer einzigen Aktion erfolgen – beispielsweise durch das Tippen auf einen großen Button „Schlafen gehen“, gefolgt von maximal drei schnellen, visuell ansprechenden Ja/Nein-Tags (z. B. *Kaffee*, *Sport*, *Stress*).
3.  **Detaillierte Erfassung auf den Morgen verlegen:** Die qualitative Reflexion der Nacht (Befindlichkeit, Aufwach-Stimmung per Smiley, gefühlte Erholtheit) wird konsequent auf den Morgen verlegt, da der Nutzer zu diesem Zeitpunkt eine höhere Bereitschaft zur Interaktion aufweist.
4.  **Echte subjektive Korrelationen statt Scheingenauigkeit:** Da Smartphone-Sensoren medizinische Schlafphasen ohnehin nicht valide messen können, verzichten wir auf pseudowissenschaftliche Kurvengraphen. Unser Fokus liegt stattdessen auf der Verknüpfung manueller Daten: Die App zeigt dem Anwender im Verlauf präzise, wie sich bestimmte Verhaltensweisen (z. B. *Spätes Essen* oder *Koffein*) statistisch auf sein subjektives Wohlbefinden am Morgen auswirken.
5.  **Dauerhaft freier und transparenter Datenverlauf:** Wir vermeiden die Frustration der Konkurrenz-Paywalls. Der grundlegende Verlauf der letzten Wochen und Monate muss für den Nutzer kostenlos und unverschlüsselt einsehbar sein, um eine langfristige Bindung an das Tagebuch zu erzielen.
6.  **Barrierefreiheit von Anfang an mitdenken:** Alle Eingabeelemente (Uhrzeiträder, Stimmungssmileys, Tag-Schaltflächen) müssen konsequent mit eindeutigen Accessibility-Labels für Screenreader versehen werden.
7.  **Datenschutzkonformer Export statt Social-Media-Anbindung:** Wir verzichten auf Schnittstellen zu Facebook oder X. Stattdessen implementieren wir einen verschlüsselten PDF- oder CSV-Export, mit dem der Nutzer seine subjektiven Aufzeichnungen für ärztliche Konsultationen sauber aufbereiten kann.
8.  **Automatischer Daten-Import für Wetter und Schritte:** Um den manuellen Aufwand zu minimieren, integrieren wir optionale Systemschnittstellen (Apple Health / Google Fit / Wetter-API), die Faktoren wie die Tages-Schrittzahl oder Wetterbedingungen vollautomatisch im Hintergrund mit dem Schlafeintrag verknüpfen.

---

## ## Lücken

Die bereitgestellten maschinellen Video-Auswertungen weisen folgende Lücken auf, die für eine vollständige technische Spezifikation des Leitbilds noch geschlossen werden müssen:

*   **Der Onboarding-Fragebogen im Detail:** Kein Video zeigt den exakten, sequenziellen Ablauf des Onboarding-Fragebogens bei der Ersteinrichtung (die gezeigten Apps sind fast ausnahmslos bereits fertig eingerichtet oder überspringen diesen Teil).
*   **Die Live-Oberfläche der morgendlichen Stimmungserfassung:** Obwohl Weckstimmungen mit Smileys beschrieben werden (Video 6, 14:39; Video 24, 01:46), wird die tatsächliche visuelle Eingabemaske im Moment des Aufwachens in keinem Video live vorgeführt.
*   **Manuelle Dateneingabe für externe Parameter:** Es wird nicht gezeigt, ob und wie ein Nutzer Schritte oder Wetterbedingungen manuell nachtragen kann, falls die automatische Synchronisation fehlschlägt.
*   **Die Detailtiefe der Schlummer-Intervall-Konfiguration:** Es fehlt die visuelle Darstellung der Einstellungsmenüs für das „Intelligente Schlummern“ im Vergleich zu benutzerdefinierten, festen Intervallen.
