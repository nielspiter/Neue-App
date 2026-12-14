# Leitbild aus Videos: Startbahn

Grundlage: 46 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:37 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Dieses Dokument fasst die maschinellen Auswertungen der analysierten Videoquellen zu einer sachlichen Leitbild-Beschreibung für das geplante Flug-Tracker-App-Projekt zusammen.

---

## Kurzurteil
Flighty etabliert sich in den vorliegenden Berichten als ein visuell herausragender und extrem schneller Flug-Tracker für iOS, der vor allem durch seine proaktiven Verspätungswarnungen ("Where's my plane") und sein spielerisches Statistik-Logbuch ("Passport") überzeugt. Im direkten Vergleich zu den funktionsstarken, jedoch werbeüberlasteten Wettbewerbern Flightradar24 und FlightAware zeichnet sich die App durch einen hürdenfreien Einstieg ganz ohne Registrierungszwang aus. Dank der nahtlosen Integration moderner iOS-Systemfeatures (Live-Aktivitäten, Dynamic Island) und innovativer sozialer Freigaben ("Flighty Friends") liefert die App das ideale Design- und Usability-Fundament für ein zeitgemäßes Flug-Tracking-Leitbild.

---

## Menüleiste

Die Menü- und Navigationsstrukturen weisen zwischen den verschiedenen Versionen und den Konkurrenz-Apps deutliche Unterschiede auf:

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **Unten (Haupt-Tab-Bar)** | `My Flights` | Meine Flüge | Chronologische Liste der eigenen aktiven und zukünftigen Flüge | Video 11, 29 (Flighty) |
| **Unten (Haupt-Tab-Bar)** | `Friends` (oder `Friends' Flights`) | Freunde / Flüge von Freunden | Karte und Liste mit den geteilten Live-Flügen verknüpfter Kontakte | Video 11, 29 (Flighty) |
| **Unten (Haupt-Tab-Bar)** | `Passport` | Reisepass | Allzeit-Statistiken des Nutzers (Meilen, Airlines, Flugzeuge etc.) | Video 11, 29 (Flighty) |
| **Unten (Haupt-Tab-Bar)** | *Lupen-Symbol* (ohne Text) | Suche | Globale Suche nach Flügen, Flugnummern oder Routen | Video 11 (Flighty) |

### Widersprüche und Abweichungen bei der Menüleiste:
* **Flighty-Tab-Bar:** Es gibt signifikante Widersprüche zwischen den Video-Fassungen bezüglich der Menüleiste. 
  * In älteren Fassungen und Standard-Tutorials (z. B. **Video 4** aus 2021, sowie den Videos **12, 18, 20, 21, 22, 23, 24, 26, 30, 31**) besitzt die App **keine klassische untere Menüleiste** (Tab-Bar). Die Steuerung erfolgt dort ausschließlich über eine vollflächige Hintergrundkarte mit einem verschiebbaren Inhalts-Overlay ("Sheet") namens "My Flights".
  * Neuere bzw. spezifische Programmversionen aus 2025/2026 zeigen hingegen eine feste untere Menüleiste. In **Video 29** (00:39) besitzt diese **3 Reiter** (`My Flights`, `Friends`, `Passport`). In **Video 11** (00:14) besitzt sie **4 Reiter** (zusätzlich ein Lupe-Symbol am rechten Rand). *Abwägung:* Die Fassung mit integrierter Tab-Bar (3 oder 4 Reiter) gilt als die neuere und für die App-Strukturierung übersichtlichere Variante.
* **Flightradar24 (Mobile):** Verwendet eine klassische 5-Teiler-Leiste unten: `Map`, `Weather`/`Settings`, `Alerts`/`Filters`, `Playback` (Widersprüche in der genauen Symbol-Belegung zwischen den Videos **32, 33, 36, 37, 39**).
* **FlightAware (Tablet/Mobile):** Besitzt in älteren Versionen (**Video 47**) gar keine Tab-Bar (nur ein Hamburger-Menü oben links), in neueren Versionen (**Video 51**) eine obere Reiterleiste mit `Details`, `Flight Times`, `Track Log` und `Activity`.

---

## Startseite

Der Startbildschirm (Hauptansicht) ist bei der Leitbild-App Flighty von oben nach unten wie folgt strukturiert:

1. **Hintergrund (Vollbild):** Eine interaktive, dreidimensionale Satelliten-Weltkugel (Erdkarte) mit eingezeichneten, gestrichelten Flugroutenlinien (Video 11, 20, 21, 22). Oben rechts befinden sich kleine, runde Schaltflächen für Karteneinstellungen (z. B. Wetter/Satellit, Kompass) (Video 11, 17, 21, 29).
2. **Inhalts-Karte ("My Flights" Bottom-Sheet):** Schiebt sich flexibel von unten über die Erdkugel (Video 4, 17, 20, 21).
   * **Karten-Header:** Titel "My Flights" (mit Dropdown-Pfeil zur schnellen Umschaltung auf "Friends' Flights"). Rechts daneben befinden sich ein Teilen-Symbol, ein Koffer-Symbol (Video 20) und ein Profilbild-Icon (Silhouette) (Video 12, 21, 22, 30).
   * **Suchleiste:** Direkt unter dem Header platziert: "Search to add flights" (oder "Search & Add Flights") mit Lupe und Tastatursymbol (Video 4, 12, 17, 18, 20, 21).
   * **Leerzustand (Zustand ohne eingetragene Flüge):** Eine minimalistische Illustration mit einem geschwungenen, gestrichelten Pfeil, der nach oben auf das Suchfeld zeigt, ergänzt durch die fette Überschrift "Let's Fly Somewhere" und den Untertitel "Tap the search bar to add your next flight" (Video 19, 21, 22, 23, 30, 31).
   * **Aktive Flugliste (Zustand mit Flügen):** Chronologisch sortierte Ticket-Karten. Jede Karte zeigt links einen auffälligen Zeit-Countdown (z. B. "23 DAYS" oder "23 HOURS"), in der Mitte die Flugnummer (z. B. "AA 100") und Route ("New York to London"), das Abflugdatum und rechts den aktuellen Status (z. B. "On Time" oder "Departs On Time" in Grün/Gelb) inklusive exakter Ortszeiten (Video 4, 20, 24, 26, 27).

---

## Kernabläufe

### 1. Flug manuell suchen und hinzufügen
1. Auf das Suchfeld "Search to add flights" auf der Startseite tippen (1 Tipp).
2. Über die Tastatur die Fluggesellschaft (Airline-Code wie "BA" oder Name) und die Flugnummer (z. B. "BA112") in die Maske "Enter airline, airport, or flight" eintippen (ca. 4–6 Tastatur-Tipps). *Nützlicher System-Hinweis direkt unter dem Feld:* "Just the Numbers. Not including airline code" (Video 22, 01:01).
3. Den passenden automatischen Treffer in der Vorschlagsliste ("British Airways 112") auswählen (1 Tipp).
4. Auf der Seite "Enter departure date" auf die Schaltfläche "Pick from Calendar" tippen (1 Tipp).
5. Im interaktiven Kalender das gewünschte Abflugdatum durch Antippen auswählen (1 Tipp).
6. Auf der Bestätigungsseite den konkreten Flug mit den verifizierten Zeiten antippen, um ihn zu speichern und zur Hauptliste hinzuzufügen (1 Tipp).
* **Zahl der Tipps:** Ca. 9 bis 11 Interaktionen.
* **Quelle:** Video 4, 20, 22.

### 2. Flug per Schütteln hinzufügen ("Shake for random flight")
1. Auf der Startseite das Suchfeld "Search & Add Flights" antippen (1 Tipp).
2. Das Smartphone physikalisch schütteln. Ein Ladebildschirm mit dem Text "Scanning... Random flights include Flighty Pro free of charge" erscheint (0 Tipps, physische Bewegung).
3. Ein zufälliger Flug wird vollautomatisch geladen und direkt in die Flugliste "My Flights" eingepflegt (0 Tipps).
* **Zahl der Tipps:** 1 Tipp (plus Bewegung).
* **Quelle:** Video 4 (03:01–03:09).

### 3. Flug als "Freundesflug" markieren und auf dem Sperrbildschirm tracken
1. Den gewünschten Flug in der aktiven Startliste der App antippen, um die Flugdetails zu öffnen (1 Tipp).
2. In der Detailansicht auf das blaue Feld "My Flight" tippen (1 Tipp).
3. Im sich öffnenden Dropdown-Menü die Option "Friend's Flight" (Zwei-Personen-Symbol) auswählen (1 Tipp).
4. Auf das neu erschienene Feld "Live Activities" tippen (1 Tipp).
5. Im Berechtigungs-Pop-up der App auf "Show" tippen, um die dauerhafte Statusanzeige auf dem Sperrbildschirm und der Dynamic Island zu aktivieren (1 Tipp).
* **Zahl der Tipps:** 5 Tipps.
* **Quelle:** Video 18 (00:39–00:58).

### 4. Einen "Flighty Friend" einladen (Sender-Ablauf)
1. Auf das Profil-Symbol oben rechts auf der "My Flights"-Karte tippen (1 Tipp).
2. Auf die Schaltfläche "Flighty Friends" tippen (1 Tipp).
3. Auf der Informationsseite den blauen Button "Invite Flighty Friend" auswählen (1 Tipp).
4. Im systemeigenen iOS-Teilen-Menü den gewünschten Kontakt anklicken (1 Tipp).
5. Auf den Senden-Pfeil in iMessage tippen, um den generierten Einladungslink zu verschicken (1 Tipp).
* **Zahl der Tipps:** 5 Tipps.
* **Quelle:** Video 12 (00:37–00:51).

### 5. Einen Flug löschen
1. Auf der Startseite in der Flugliste auf der Karte des zu löschenden Fluges von rechts nach links wischen (1 Wischgeste).
2. Auf den rot eingeblendeten Button "Delete" tippen, um den Flug endgültig zu entfernen (1 Tipp).
* **Zahl der Tipps:** 2 Interaktionen.
* **Quelle:** Video 4 (05:47), Video 16 (00:34).

---

## Weitere Bildschirme

### Flug-Detailansicht (mit "Where's my plane?")
Die Detailansicht bündelt alle relevanten Fluginformationen auf einer einzigen, übersichtlichen und vertikal scrollbaren Seite (Video 27):
* **Header-Bereich:** Großflächige Karte mit der Flugroute. Darunter die Aktionsbuttons "Live Share" (Teilen-Link für Personen ohne App), "Friend's Flight" (Status-Einstellung) und "Everything" (Benachrichtigungs-Umfang) (Video 4, 27).
* **Status-Meldung:** Großes Feld "Gate Departure in..." sowie der aktuelle Inbound-Status (z. B. "Inbound aircraft is 4 stops away with no issues expected") (Video 27).
* **"Good to Know" (Gut zu wissen):** Kompakte Kacheln zum Zeitzonenwechsel, dem Ankunftswetter (Temperatur, Bewölkung) und der Umsteigezeit mit Bewertung (z. B. "Relaxed Connection" mit grünem Kaffeetassen-Symbol) (Video 4, 27).
* **"Arrival Forecast" (Ankunftsvorhersage):** Visuell aufbereitete Statistik der Pünktlichkeit der letzten 60 Tage (Prozentangaben für Early, On Time, Late, Cancelled sowie durchschnittliche Verspätung in Minuten) (Video 4, 27).
* **"Where's My Plane?" (Wo ist mein Flugzeug?):** Zeigt den Live-Standort, die historische Tagesroute der physischen Maschine, ein Bild des Flugzeugs in der Airline-Lackierung, die Registrierungsnummer (Tail-Nummer) sowie ein Sicherheitslabel (z. B. "NO ISSUE" in Grün) (Video 4, 27).
* **"Detailed Timeline / Timetable":** Tabellarische Gegenüberstellung von "Scheduled" (Geplant), "Estimated" (Geschätzt) und "Actual" (Tatsächlich) für die Phasen Gate-Abflug, Rollen (Taxi), Start, Landung und Gate-Ankunft (Video 4, 27).
* **Technische Spezifikationen:** Flugzeugmodell (z. B. Boeing 757-200), ICAO-Code, Alter des Flugzeugs, Reisegeschwindigkeit und Reichweite (Video 4).
* **Manuelle Eingaben:** Felder für Buchungscode ("PASTE"-Button) und Sitzplatz-Eingabe (Sitznummer, Sitzposition wie Gang/Mitte/Fenster sowie Klasse) (Video 4, 27).
* **Verlauf & Updates:** Historie der eigenen Flüge auf der Route sowie ein technisches "Updates"-Protokoll des Fluges am Ende der Seite (Video 4, 27).

### Verspätungs-Vorhersage
Die App zapft direkt die Rohdaten von Piloten und der Flugsicherung (FAA in den USA) an. Dadurch kann sie sogenannte Kaskaden-Verspätungen (hervorgerufen durch Verspätungen des ankommenden Vorflugzeugs) 25 bis 30 Minuten vor den offiziellen Airline-Meldungen berechnen und an den Nutzer pushen (Video 13).

### Live-Aktivität / Dynamic Island
* **Sperrbildschirm (Lock Screen):** Ein kompaktes Widget zeigt die Flugnummer, Route, Gate-Änderungen (z. B. "Gate 8 -> Gate 12"), den Status ("On Time") sowie einen präzisen Countdown bis zum Abflug oder der Landung (Video 26).
* **Dynamic Island:** Permanente, dezente Anzeige am oberen Bildschirmrand bei geschlossener App (Video 26). Durch langes Drücken klappt sie auf und präsentiert eine detaillierte Statusanzeige inklusive Verspätung ("11m early"), einem Fortschrittsbalken und der verbleibenden Zeit auf die Sekunde genau (z. B. "50 min, 41 secs until Gate Arrival") (Video 18).
* *Darstellungsfehler:* Im iOS-StandBy-Modus besitzt die Live-Aktivität einen grauen statt eines echten schwarzen Hintergrunds, was auf OLED-Bildschirmen unsauber wirkt (Video 6, 07:14).

### Passport (Reisepass) & Statistik
Der Passport dient als spielerisches, visuelles Archiv für die gesamte persönliche Flughistorie des Nutzers im Profil-Sheet (Video 11, 21):
* **Globus-Ansicht:** Eine rotierende 3D-Weltkugel am oberen Rand zeichnet alle jemals absolvierten Flugstrecken als Linien auf (Video 11, 21).
* **All-Time-Statistiken:** Kacheln für Flüge (Gesamtanzahl und Langstrecken), Distanz (Meilen/Kilometer mit Vergleichen wie "2.7x um die Erde" oder "Flüge zum Mond/Mars"), gesamte Flugzeit (Tage/Stunden), besuchte Flughäfen, genutzte Fluggesellschaften und Länder (Video 11, 21).
* **Verspätungsbericht:** Eine rote Karte bilanziert die durch Verspätungen "verlorene Zeit" (z. B. "19 hours lost from delays"), die durchschnittliche Verspätungszeit sowie die am häufigsten verspätete Airline (Video 11).
* **Flugzeugtyp-Statistik:** Eine blaue Karte visualisiert das am häufigsten genutzte Flugmodell mit einer schematischen Zeichnung (Standard-Platzhalter: "Papercraft 747") (Video 11, 19).
* **Historische Liste:** Auflistung aller vergangenen Flüge ("Past Flights"), filterbar nach Jahren (Video 11, 21).

---

## Einstieg und Bezahlseite

### Einstieg und Onboarding-Prozess
Die Leitbild-App Flighty setzt konsequent auf das Prinzip "No account required" (Kein Konto erforderlich) (Video 2, 7, 21). Nach der Installation startet die App ohne jegliche Onboarding-Fragen, Registrierungsmasken oder Kreditkartenabfragen direkt auf der Hauptseite. 

*Abweichendes Muster bei Mitbewerbern:* FlightAware fordert beim ersten Start zur Eingabe von Benutzerdaten oder "Continue as Guest" auf und schaltet direkt danach eine rollenbasierte Personalisierungsseite ("Really quick, I'm... an aviation enthusiast / a traveler / a flight crew member") (Video 48).

### Aufruf der Bezahlseite (Paywall)
Die Paywall wird manuell über *Profil -> Settings -> Flighty Pro -> View Flighty Pro* aufgerufen (Video 30, 31) oder automatisch ausgelöst, wenn ein Gratis-Nutzer gesperrte Pro-Features anwählt (z. B. das Hinzufügen von Flügen, die älter als 12 Monate sind, im Profil-Sheet, Video 19).

### Gratis-Grenze und Testzeitraum
Es gibt keinen klassischen, zeitbasierten Testzeitraum (z. B. 7 Tage). Stattdessen ist der **allererste in der App getrackte Flug komplett kostenlos als Pro-Version** nutzbar ("1 complimentary flight remaining", Video 21, 30, 31). Flüge werden erst gezählt, wenn sie tatsächlich stattfinden. In der Gratis-Version sind Live-Aktivitäten, automatische Imports (Kalender/TripIt) und die unbegrenzte Historie gesperrt (Video 2, 7, 31).

### Tarife und Preisstufen (Widersprüche und Abwägungen)

Die Tarife der Pro-Version weisen in den Quellvideos erhebliche Abweichungen auf:

* **Stufe 1: Unlimited Annual (Jährliches Abonnement)**
  * *Widersprüche:* In Video 5 (2023) wird der Preis mit $49.00 angegeben, in Video 6 (2023) mit $47.99, in Video 7 (2025) mit $49.99, in Video 13 (TV-Beitrag) mit $59.99/Jahr. In den neueren 2025er-Anleitungen (**Video 21, 30, 31**) wird der Preis einheitlich mit **$47.99** ausgewiesen (entspricht $3.99/Monat).
  * *Abwägung:* Der neuere, gültige Standardtarif für das Jahresabo beträgt **$47.99 / Jahr**.
* **Stufe 2: Pay-As-You-Go (Wöchentliches/Monatliches Abonnement)**
  * *Widersprüche:* In Video 5 (2023) wird ein Monatspass für $5.99 erwähnt. In Video 7 (2025) kostet die Option $8.99/Monat oder $4.99/Woche. In **Video 30** (2025) wird die wöchentliche Option für **$1.99/Woche** gezeigt. In **Video 31** (2025) kostet die wöchentliche Option hingegen **$3.99/Woche** (mit dem Hinweis, dass automatische Kalender- und E-Mail-Synchronisierungen in diesem Tarif ausgeschlossen sind).
  * *Abwägung:* Zwischen den 2025er-Quellen besteht ein ungelöster Preis-Widerspruch. Die Preisspanne für wöchentliche Tarife liegt nach neueren Daten zwischen $1.99 und $3.99 pro Woche.
* **Stufe 3: Lifetime (Einmalige Lizenz)**
  * *Widersprüche:* Video 5 (2023) zeigt $249.00 für Einzelnutzer sowie eine "Lifetime Family" für $449.00. Video 7 (2025) nennt $250.00. Die Videos **30 und 31** (2025) zeigen einheitlich **$249.00** als Einmalkauf.
  * *Abwägung:* Der gültige Preis für die lebenslange Lizenz beträgt **$249.00**.

---

## Stärken und Beschwerden laut Videos

### Flighty (Leitbild-App)

* **Stärken:**
  * **Extreme Benachrichtigungsgeschwindigkeit:** Push-Meldungen zu Verspätungen oder Gate-Wechseln kommen dank FAA-Direktleitung Minuten früher an als in offiziellen Airline-Apps (Video 2, 11, 13).
  * **Hervorragendes Interface & Design:** Strenges Befolgen der Apple-Designsprache, klare visuelle Hierarchien, gefällige Optik (Video 6, 29).
  * **Komfortable Automatisierungen:** Nahtloser Import von Flugdaten über Kalender, TripIt oder direkte E-Mail-Weiterleitung (Video 2, 4, 5).
  * **Echter Datenschutz:** Vollständiger Verzicht auf Werbe- und Tracking-SDKs von Drittanbietern (Google, Facebook) (Video 4). Keine störende Drittanbieter-Werbung in der Free-Version (eigene Pro-Banner sind sofort über ein großes "X" schließbar) (Video 6).
  * **Kombination aus "Personal & Social":** Getrennte Verwaltung von eigenen Flügen und Flügen von Freunden ("Friends' Flights") schützt die eigenen Passport-Statistiken vor Verfälschung (Video 12, 18).
  * **Offline-Nutzen:** Berechnung und Herunterzählen der verbleibenden Flugzeit im Sperrbildschirm funktioniert auch im Flugmodus ohne Internet (Video 27).

* **Beschwerden & Stolpersteine:**
  * **Sync-Probleme nach Updates:** Nutzer berichten wiederholt über Kalender- und TripIt-Schnittstellen, die nach App-Updates die Synchronisation einstellen (Video 2, 7).
  * **Eingeschränkte Daten bei Billigfliegern:** Kleinere europäische Airlines oder Billigflieger (Low-Cost-Carrier) besitzen oft keine stabilen Datenschnittstellen, weshalb Flüge erst kurz vor dem Start getrackt werden können (Video 5, 10).
  * **Hohe Pro-Preise:** Core-Funktionen (wie Live-Aktivitäten) setzen zwingend das teure Abonnement voraus, was Gelegenheitsflieger abschreckt (Video 2, 5, 10).
  * **UI-Regressionen:** Von Flighty 3 auf Flighty 4 wurden einige detaillierte Flugzeug-Spezifikationen in der UI entfernt (Video 6, 07:06).
  * **Unsauberer StandBy-Hintergrund:** Grauer statt schwarzer Live-Aktivitäten-Hintergrund im StandBy-Modus sieht auf OLED-Displays unschön aus (Video 6, 07:14).
  * **Komplizierte UI-Pfade beim Nachtragen:** Das Formular zum manuellen Eintragen historischer Flüge ist im Profil-Sheet für Laien schwer auffindbar (Video 19).
  * **Plattform-Einschränkung:** Nur für iOS verfügbar (Video 6); Gefahr von betrügerischen Trittbrettfahrer-Kopien auf Android (z. B. durch "PLANETE FOURNITURE" mit extrem schlechten Bewertungen und Werbeüberflutung) (Video 25).

---

## Empfehlungen für unsere App

Für die Konzeption unserer eigenen, maßgeschneiderten Flug-Tracker-App sollten folgende Gestaltungsrichtlinien aus den Stärken und Schwächen der analysierten Apps abgeleitet werden:

1. **Gleitendes Bottom-Sheet-Layout statt starrer Tabs:** Die Benutzeroberfläche sollte eine vollflächige, animierte 3D-Weltkarte als emotionalen Hintergrund nutzen. Menüs, Suchen und Detailansichten werden als kompaktes, von unten hochziehbares "Bottom-Sheet" über der Karte eingeblendet, um den räumlichen Kontext nie zu verlieren.
2. **"Gast-Start" als Standard-Einstieg:** Um die Conversion-Rate beim Erststart zu maximieren, verzichten wir auf Registrierungsformulare und Onboarding-Fragen. Die App startet direkt auf der Karte mit einer minimalistischen Suchaufforderung. Optionale Personalisierungs-Abfragen ("Ich bin Vielflieger / Abholer / Luftfahrt-Fan") werden erst nach einem freiwilligen Login geschaltet.
3. **Proaktives Inbound-Tracking ("Where is my plane now?"):** In der Flug-Detailansicht integrieren wir einen unkomplizierten, auffälligen Schnelllink zum Vorflug der physischen Maschine. Da ein Drittel aller Verspätungen durch Vorflüge entsteht, bietet diese transparente Analyse dem Nutzer einen unschätzbaren Mehrwert.
4. **Striktes "Clean Logbook"-Modell:** Da Nutzer häufig Flüge für Freunde oder Familie mitverfolgen, integrieren wir direkt beim Hinzufügen eine eindeutige Weiche ("Mein Flug" vs. "Flug eines Freundes"). Nur eigene Flüge fließen in das persönliche Statistik-Logbuch ein, um eine Verfälschung der Meilen- und Länderdaten zu verhindern.
5. **Gamification durch interaktiven Reisepass:** Die Allzeit-Statistiken werden in Form eines spielerischen "Reisepasses" visualisiert. Flugdistanzen werden in humorvolle Vergleiche übersetzt (z. B. "0,5-mal zum Mond") und mit einem prominenten "Share"-Button für soziale Medien versehen, um ein organisches App-Wachstum anzuregen.
6. **"Erster Flug gratis"-Testmodell:** Anstelle eines zeitbasierten Testabos (das ungenutzt verstreicht, wenn der Nutzer erst in zwei Wochen fliegt) schalten wir beim allerersten hinzugefügten Flug automatisch alle Pro-Funktionen (wie Live-Aktivitäten auf dem Sperrbildschirm) komplett kostenlos und ohne Angabe von Zahlungsdaten frei.
7. **Filter-Sicherheit durch visuelle Warnhinweise:** Um zu verhindern, dass Nutzer durch vergessene Filter eine komplett leere Karte sehen und an einen Systemfehler glauben, implementieren wir – analog zu Flightradar24 – ein deutliches visuelles Warnsymbol (z. B. ein kleines gelbes Dreieck oder eine rote Badge-Zahl) direkt auf dem Filter-Button in der Navigation, sobald Einschränkungen aktiv sind.
8. **Unterbrechungsfreies "Update-Management":** Im Gegensatz zu Konkurrenz-Apps verzichten wir beim App-Start konsequent auf blockierende Update-Aufforderungen ("Nag Screens"). Aktualisierungshinweise werden dezent im Profilbereich platziert, damit schnelle Flugabfragen unterwegs am Gate niemals blockiert werden.
9. **Fehlertolerante Single-Search-Leiste:** Die Suche wird über ein einziges, intelligentes Eingabefeld realisiert. Der Algorithmus muss IATA/ICAO-Codes, Registrierungsnummern, Flugnummern (mit automatischem Hinweis "Bitte nur die Ziffern eingeben") und Freitext-Airlinenamen parallel in Echtzeit verarbeiten und mit passenden Logos vorschlagen.

---

## Lücken

Die bereitgestellten Videoauswertungen lassen einige wichtige Detailbereiche offen, die in keinem der Videos demonstriert wurden:

* **Echter Registrierungs-Workflow bei Flighty:** Keines der Videos zeigt, wie ein Benutzerkonto bei Flighty konkret angelegt oder verifiziert wird (es werden lediglich "Sign in with Apple" oder der "No Account"-Zustand erwähnt).
* **Tatsächlicher Daten-Import:** Die automatische Datenübernahme aus TripIt oder die Kalender-Synchronisation wird in der Tonspur zwar wiederholt als Feature gelobt, der konkrete Einrichtungs-Bildschirm oder der technische Ablauf der Datenübernahme wird jedoch in keinem Video interaktiv vorgeführt.
* **Manuelle Eingabemasken für Privatflüge und Historie:** Die manuelle Erfassung von Privatflügen (Video 23) und das Nachtragen historischer Flüge (Video 19) werden von den Sprechern verbal beschrieben, die tatsächlichen Eingabeformulare und Speicherbestätigungen werden auf den Bildschirmen jedoch komplett ausgespart (Schnittfehler oder statische Profilansichten in den Videos).
* **Daten-Architektur im Hintergrund:** Es gibt keine detaillierten Informationen darüber, über welche APIs (Schnittstellen) die Live-Daten der Flugsicherung bezogen, berechnet und an die Client-Geräte übertragen werden.
* **Android-Kopie im Detail:** Video 25 warnt zwar vor einer missbräuchlichen Trittbrettfahrer-App im Google Play Store, zeigt aber keine realen In-App-Ansichten oder Detail-Screenshots dieser Kopie.
