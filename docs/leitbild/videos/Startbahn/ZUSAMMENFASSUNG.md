# Leitbild aus Videos: Startbahn

Grundlage: 36 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:19 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammenfassende Leitbild-Beschreibung für das App-Projekt „Startbahn“ (Flug-Tracker), basierend auf den vorliegenden maschinellen Videoauswertungen von *Flighty* sowie den Vergleichs-Apps *Flightradar24* und *App in the Air*.

---

## Kurzurteil (3 Sätze)
Die ausgewerteten Videoberichte zeichnen Flighty als einen hochpräzisen, benutzerfreundlichen und durch Live-Aktivitäten nahtlos in iOS integrierten Flug-Tracker aus, der wichtige Statusmeldungen oft deutlich schneller liefert als die offiziellen Apps der Fluggesellschaften. Während Flightradar24 vor allem durch technische 3D-Cockpit-Sichten und komplexe Filter-Overlays für Luftfahrt-Enthusiasten besticht, fokussiert sich Flighty auf ein modernes, kartenbasiertes Design mit innovativer sozialer Vernetzung im Freundeskreis. Das spielerisch gestaltete persönliche Flugtagebuch motiviert Vielflieger zur langfristigen Nutzung, wenngleich Lücken bei der Abdeckung kleinerer Billigflieger und die hohen Abo-Gebühren kritisiert werden.

---

## Menüleiste

In den Videos lassen sich deutliche Design-Iterationen im Laufe der Zeit erkennen. Ältere Versionen verzichteten auf eine feste untere Tab-Bar und nutzten ausschließlich ein hochziehbares Sheet. Die neueren Versionen führen feste Reiter ein.

| App / Version | Position | Name original | Deutsch | Inhalt | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Flighty (Fassung 2026)** | Unten | `My Flights` | Meine Flüge | Übersicht über die eigenen aktuellen und zukünftigen Flüge | Video 29 (00:39) |
| | Unten | `Friends` | Freunde | Übersicht und Karte der Flüge verknüpfter Kontakte | Video 29 (00:39) |
| | Unten | `Passport` | Reisepass | Allzeit-Statistiken und die grafische Flug-Historie des Nutzers | Video 29 (00:40) |
| *Flighty (Fassung 2025)* | Unten | `My Flights` | Meine Flüge | Eigene Flugliste | Video 11 (00:14) |
| | Unten | `Friends` | Freunde | Kontakte-Tracking | Video 11 (00:14) |
| | Unten | `Passport` | Reisepass | Statistiken | Video 11 (00:14) |
| | Unten | [Lupe-Symbol] | Suche | Globale Suche und Flug hinzufügen | Video 11 (00:14) |
| *Flightradar24 (Mobil)* | Unten | `Settings` / `Map` | Einstellungen / Karte | Wechsel der Kartenansicht oder globale Einstellungen (Positionierung variiert je nach Version) | Video 15 (00:14), Video 39 (01:34) |
| | Unten | `Weather` / `Bookmarks` | Wetter / Lesezeichen | Wetter-Overlays oder gespeicherte Flughäfen/Flüge | Video 15 (00:14), Video 37 (00:16) |
| | Unten | `Alerts` / `Filters` | Alarme / Filter | Benachrichtigungs-Verwaltung oder Kartenfilter (erhält bei aktiven Filtern eine Badge-Zahl) | Video 15 (00:14), Video 33 (00:06) |
| | Unten | `Weather` / `Alerts` | Wetter / Alarme | Wetter-Overlays oder Alarm-Konfiguration | Video 15 (00:14), Video 39 (01:34) |
| | Unten | `More` / `Playback` | Mehr / Wiedergabe | Zusatzdienste oder historisches Abspielen von Flugdaten | Video 15 (00:14), Video 39 (01:34) |
| *App in the Air (2013)* | Unten | `Timeline` | Zeitachse | Chronologischer Ablauf des Flugtages (Check-in, Boarding etc.) | Video 16 (01:38) |
| | Unten | `Alerts` | Benachrichtigungen | Konfiguration von Push-Meldungen | Video 16 (01:38) |
| | Unten | `Map` | Karte | Weltkarte mit eingezeichneter Flugroute | Video 16 (01:38) |
| | Unten | `Chat` | Chat | Kommunikationskanal für Reisende | Video 16 (01:38) |

### Widersprüche und Versionsabwägungen zur Menüleiste:
* **Feste Tab-Bar vs. Sliding-Sheet:** Ältere Flighty-Versionen und iPad/Mac-Schnittstellen besitzen keine feste Menüleiste am unteren Bildschirmrand, sondern steuern alle Funktionen über ein bewegliches Sheet auf der Karte *(Video 4, 12, 17, 21, 22, 31)*.
* **4-Reiter vs. 3-Reiter-Layout:** Die 2025er-Version in *Video 11 (00:14)* zeigt 4 Reiter (inkl. einer separaten Lupe). Die neuere Version in *Video 29 (00:39)* aus dem Jahr 2026 reduziert die Menüleiste auf 3 Reiter (`My Flights`, `Friends`, `Passport`). **Die neuere 3-Reiter-Fassung gilt für unser Leitbild als Standard.**

---

## Startseite (von oben nach unten)

Das Interface-Muster von Flighty basiert auf einem kartenfokussierten Ebenen-Aufbau:

1. **Geräte-Statusleiste (OS-Ebene):** Anzeige von Uhrzeit, Mobilfunksignal, WLAN und Akkustand *(Video 20, 27)*.
2. **Hintergrund-Ebene (Vollbild):** Eine interaktive 3D-Satellitenkarte (Erdkugel) mit visualisierten, bogenförmigen Flugrouten *(Video 20, 21)*. Bei leerem Datenbestand ist die Karte auf einen Standard-Ausschnitt zentriert *(Video 22, 23)*.
3. **Karten-Overlays (oben rechts):** Übereinanderliegende, transparente Kreissymbole für optionale Overlays (Wetter/Wolken-Schnittstelle, Kompass-Nordsuche und Ebenen-Auswahl) *(Video 17, 21, 29)*.
4. **Vordergrund-Ebene (Verschiebbares Inhalts-Sheet „My Flights“):** Ein modales, weißes Sheet, das sich flexibel von unten hochziehen lässt *(Video 4, 12, 17, 21)*.
   * **Karten-Header:** Links steht fett gedruckt die Überschrift „My Flights“ (oder „Friends“ bzw. „Friends' Flights“ im jeweiligen Tab) mit einem Chevron-Pfeilsymbol für Umschalt-Dropdowns. Rechts befinden sich Symbole für den Profil-Hub (Silhouette), Teilen (Viereck mit Pfeil nach oben) oder ein Koffer-Icon *(Video 12, 20, 21, 29)*.
   * **Filter-Pillen (nur im Friends-Tab):** Horizontale Schnellauswahltasten wie „Everyone“, „Today“ und „+ Add Friend“ *(Video 29)*.
   * **Zentrale Suchleiste:** Eingabefeld „Search to add flights“ mit Lupe *(Video 4, 12, 17, 21, 29)*.
   * **Visueller Leerzustand (Empty State):** Wenn keine Flüge eingetragen sind, erscheint eine gestrichelte, handgezeichnete weiße Linie, die per Pfeil nach oben auf die Suchleiste deutet, begleitet von den Slogans „Let's Fly Somewhere“ und „Tap the search bar to add your next flight“ *(Video 19, 21, 22, 23, 30, 31)*.
   * **Aktive Flugliste:** Vertikal scrollbare, chronologisch geordnete Ticket-Karten (z. B. gelabelt mit „5 DAYS“ oder „9 DAYS“ bis zum Start) *(Video 20, 24)*. Jede Karte enthält Flugnummer, Airline, Status („TAXIING“, „ON TIME“, „Departs On Time“), Reisedaten, IATA-Flughafencodes inklusive Abflug-/Ankunftszeiten sowie Aufenthaltsbewertungen (z. B. „2h 42m at DEN“ mit einer grünen Kaffeetasse für eine entspannte Umsteigeverbindung) *(Video 4, 18, 20, 24, 27)*.

---

## Kernabläufe

### 1. Flug manuell über die Flugnummer suchen und hinzufügen (Flighty)
1. Der Nutzer tippt auf der Startseite direkt in das Suchfeld „Search to add flights“ *(Video 20, 22)*.
2. Es öffnet sich das Fenster „Add Flight“ mit der Tastatur. Der Nutzer wählt die Option „Find by Flight Number“ *(Video 22)*. *(Tipp 1: Ein lilafarbenes Hinweisfeld warnt den Nutzer: „# Tip: Just the Numbers. Not including airline code“ (01:01))*.
3. Der Nutzer gibt die Ziffern ein. Die App erkennt die Fluggesellschaft anhand des IATA-Kürzels (z. B. „BA“ für British Airways) automatisch *(Video 20, 22)*. *(Tipp 2: Ist die Flugnummer nicht parat, kann nach dem ausgeschriebenen Namen der Airline gesucht werden (00:34))*.
4. Der Nutzer tippt auf den Suchtreffer unter „Detected flight number“ (z. B. „British Airways 112“) *(Video 20, 22)*.
5. Auf der Seite „Enter departure date“ tippt der Nutzer auf „Pick from Calendar“ *(Video 20, 22)*. *(Tipp 3: Diese Option verhindert fehlerhafte manuelle Datumsformate (00:49))*.
6. Im interaktiven Kalenderblatt wählt der Nutzer den Abflugtag aus (visualisiert durch einen blauen Kreis) *(Video 20, 22)*. *(Tipp 4: Das Abflugdatum muss besonders bei Flügen über Mitternacht oder Zeitzonenwechseln genau geprüft werden (00:57))*.
7. Auf der Bestätigungsseite („Tap which flight to add“) gleicht der Nutzer die Zeiten ab und tippt den korrekten Flug an *(Video 20)*. *(Tipp 5: Dies schützt vor Verwechslungen bei mehreren täglichen Verbindungen der Fluggesellschaft (01:14))*.
8. Der Flug ist gespeichert und erscheint an oberster Stelle der Liste auf der Startseite *(Video 20)*.
* **Zahl der Tipps/Gesten:** Ca. 7 bis 10 Interaktionen (je nach Tastatureingabe).
* **Quellen:** Video 20 (00:22–01:20), Video 22 (00:52–01:16).

### 2. Flug als Freundesflug markieren und Live-Aktivität starten (Flighty)
1. Der Nutzer tippt auf der Startseite auf einen eingetragenen Flug, um dessen Details zu öffnen *(Video 18, 26)*.
2. In der Detailansicht tippt er auf die blaue Schaltfläche „My Flight“ *(Video 18)*.
3. Im Dropdown-Menü wählt er „Friend's Flight“ (gekennzeichnet mit einem Zwei-Personen-Symbol) *(Video 18)*.
4. Neben dem nun geänderten Button tippt er auf „Live Activities“ *(Video 18)* oder nutzt alternativ das Drei-Punkte-Menü `„...“` am unteren Bildschirmrand und tippt dort auf „Live Activity“ *(Video 26)*.
5. Ein Pop-up fragt nach der Systemberechtigung; der Nutzer bestätigt mit „Show“ *(Video 18)* bzw. setzt die Option auf „On“ *(Video 26)*.
* **Zahl der Tipps:** Ca. 5 Tipps (nachdem der Flug bereits in der Liste existiert).
* **Quellen:** Video 18 (00:39–00:58), Video 26 (00:53–01:03).

### 3. Mitteilungen für einen einzelnen Flug stummschalten (Flighty)
1. Der Nutzer tippt auf der Startseite auf den gewünschten Flug *(Video 24)*. *(Tipp 1: Vorher Daten abgleichen, um nicht den falschen Flug stummzuschalten (00:43))*.
2. Auf der geöffneten Detailkarte sucht er das Glocken-Symbol mit der Beschriftung „Notifications“ *(Video 24)*.
3. Ein Tippen auf das Symbol stummschaltet den Flug, was durch einen diagonalen Schrägstrich durch die Glocke bestätigt wird *(Video 24)*. *(Tipp 2: Je nach App-Version erscheint zusätzlich eine kurze Bestätigungsmeldung auf dem Bildschirm (01:05))*.
* **Zahl der Tipps:** 3 Tipps (inklusive Öffnen).
* **Quelle:** Video 24 (00:34–01:05).

### 4. Flugverbindung per iMessage koppeln (Flighty Friends)
1. Der Nutzer tippt auf der Startseite oben rechts auf sein Profil-Icon *(Video 12)*.
2. Er wählt den Button „Flighty Friends“ *(Video 12)*.
3. Auf der Infoseite tippt er auf den blauen Button „Invite Flighty Friend“ *(Video 12)*.
4. Das iOS-Teilen-Menü („Invitation to Share Flights“) öffnet sich; der Nutzer wählt einen iMessage-Kontakt aus und sendet den iMessage-Link *(Video 12)*.
5. Der Empfänger tippt in iMessage auf die empfangene Nachrichten-Karte. Flighty öffnet sich mit der Meldung „Retrieving...“ und bestätigt mit „Invite Accepted“ am unteren Bildschirmrand *(Video 12)*.
* **Zahl der Tipps:** Sender: ca. 5 Tipps. Empfänger: 1 Tipp.
* **Quelle:** Video 12 (00:37–01:00).

### 5. Flugzeuge per Augmented Reality (AR) tracken (Flightradar24-Muster)
1. Auf der Hauptkarte tippt der Nutzer oben links auf die Schaltfläche „AR“ *(Video 15, 40)*.
2. Die Kamera öffnet sich; der Nutzer richtet das Gerät auf den Horizont („Point to horizon“) und kalibriert gegebenenfalls den Kompass *(Video 39, 40)*.
3. Beim Schwenken der Kamera in den Himmel oder auf das Rollfeld werden reale Flugzeuge direkt im Live-Kamerabild mit schwebenden Infokarten überlagert *(Video 15)*.
4. Der Nutzer tippt unten links auf „Details“, um technische Live-Werte (Flughöhe, Ground Speed, Registrierung, Rufzeichen) anzuzeigen *(Video 15)*.
5. Ein Tippen auf „Overview“ führt zurück zur einfachen Übersicht (Flugstrecke, Distanz, Typ) *(Video 15)*.
6. Unten rechts nutzt der Anwender das Mini-Radar und den Zoom-Schieberegler, um den Erfassungsradius im Raum anzupassen *(Video 15)*.
* **Zahl der Tipps:** 5 Tipps.
* **Quelle:** Video 15 (00:14–00:34).

---

## Weitere Bildschirme

### Flug-Detailansicht mit „Where's my plane“ & Verspätungs-Vorhersage
Diese Ansicht ist als eine einzige, kontinuierlich vertikal scrollbare Seite strukturiert:
* **Header & Status:** Ganz oben befindet sich die Schaltfläche „Live Share“ *(Video 4, 27)*. Darunter steht das Ticket mit Flugnummer und Route sowie ein großes, farbiges Status-Banner (z. B. „Gate Departure in 23h 15m“). Gelb hervorgehoben werden die Gate-Angaben (z. B. „Gate B18 -> B22“) und das Gepäckband *(Video 4, 6, 10, 27)*. Ein Text-Hinweis gibt an: „Inbound aircraft is 4 stops away with no issues expected“ *(Video 27)*.
* **Manuelle Buchungsdaten:** Felder für „Booking Code“ (inklusive „PASTE“-Button) und „Seat“ (öffnet ein Formular für Sitznummer, Position: Aisle/Middle/Window und Kabinenklasse) *(Video 4, 27)*.
* **„Good to Know“ (Gut zu wissen):** Drei Kacheln für den Reisekontext: „Relaxed Connection“ (z. B. „2h 42m in DEN, 45m recommended“ mit einer grünen Kaffeetasse), Zeitzonenunterschied („+1 Hour Timezone Change“) und das Ankunftswetter *(Video 4, 27)*.
* **„Arrival Forecast“ (Verspätungs-Vorhersage):** Eine visuelle Statistik der Pünktlichkeit auf dieser Route in den letzten 60 Tage (z. B. „Late 14%“, durchschnittliche Verspätung in Minuten, basierend auf der Anzahl der beobachteten Flüge) sowie Balkendiagramme für die Verteilung („Early“, „On Time“, „15m late“, „30m late“, „45m+ late“, „Cancelled“, „Diverted“) *(Video 4, 6, 27)*.
* **„Where's My Plane?“ (Flugzeug-Nachverfolgung):** Zeigt den physischen Status des Flugzeugs für die vorherigen 24 Stunden, da ein Drittel aller Verspätungen von Vorflügen herrührt *(Video 13)*. Der Bildschirm zeigt den Flugzeugtyp (z. B. „Boeing 737 MAX 8 - N8829Q“), ein reales Foto des Flugzeugs der Airline, das grüne Label „NO ISSUE“ und die historische Tagesroute der Maschine *(Video 4, 27)*.
* **„Detailed Timeline“ & Zusatzinfos:** Tabellarischer Zeitplan mit geplanten (Scheduled), geschätzten (Estimated) und tatsächlichen (Actual) Zeiten für alle Phasen (Gate-Abflug, Taxi-Out, Take-off, Landung, Taxi-In, Gate-Ankunft) sowie die Netto-Flugzeit *(Video 4, 18, 27)*. Es folgen Kontakt-Schaltflächen zur Fluggesellschaft (Telefon, Website, Twitter, Facebook) sowie die persönliche Strecken-Historie und ein Update-Protokoll *(Video 4, 27)*.

### Flugtagebuch und Reisepass („Passport“)
* **Statistik-Visualisierung:** Erreichbar über das „Passport“-Symbol. Es zeigt die Allzeit-Lebensstatistiken des Nutzers oder gefilterte Kalenderjahre (z. B. „2025 FLIGHTY PASSPORT“) *(Video 11, 21)*.
* **Kachel-Struktur:** Dargestellt werden die Gesamtzahl der Flüge (unterteilt in inländisch, international, Langstrecke), die Flugdistanz in Meilen/Kilometern inklusive spielerischer Vergleiche (z. B. „2.7x um die Welt“ oder „0x zum Mond/Mars“), die gesamte Flugsitzzeit (Tage, Stunden), die Anzahl besuchter Flughäfen, genutzter Airlines und das meistgeflogene Flugzeugmodell (mit Platzhalter-Zeichnung „Papercraft 747“ bei Null-Werten) *(Video 11, 19, 21)*. Fast jeder Statistik-Block besitzt einen direkten „Share“-Button für soziale Medien *(Video 21)*.
* **Allzeit-Verspätungsbericht:** Eine rote Karte mit Angaben zu der durch Verspätungen verlorenen Lebenszeit („19 hours lost from delays“), der durchschnittlichen Verspätung, der schlechtesten genutzten Fluggesellschaft („Worst Airline“) und dem schlimmsten Einzelfall („Worst Delay“) *(Video 6, 11)*.

### Live-Aktivitäten (Sperrbildschirm & Dynamic Island)
* **Dynamic Island:** Zeigt im geschlossenen Zustand links und rechts der Kamera-Aussparung die Flugnummer und den Countdown bis zum Abflug oder den Pünktlichkeitsstatus *(Video 6, 18, 26)*. Durch langes Drücken klappt sie auf und rendert Verspätungsminuten, einen Fortschrittsbalken und einen Live-Countdown bis zur Landung („50 min, 41 secs until Gate Arrival“) *(Video 18)*.
* **Sperrbildschirm (Lock Screen Widget):** Ein kompaktes Widget im Corporate Design mit Route (z. B. „PRG 7:30PM - 9:05PM AMS“), Live-Countdown („Departs Gate in 2h 25m“) *(Video 6)*, aktuellen Gate-Wechseln („Gate 8 -> Gate...“) *(Video 26)* und der Gepäckbandnummer *(Video 11, 18, 29)*.

---

## Einstieg und Bezahlseite

* **Einstiegshürde:** Es ist kein Registrierungs- oder Login-Zwang beim ersten Starten der App vorgeschaltet („No account required“) *(Video 2, 7, 21)*.
* **Gratis-Grenze:** Flighty gewährt dem Nutzer für den *allersten* Flug die Pro-Funktionen komplett kostenlos und ohne Eingabe von Zahlungsdaten („1 complimentary flight remaining“) *(Video 2, 7, 21, 30, 31)*. Danach greift für fortgeschrittene Funktionen (Live-Aktivitäten, Push-Mitteilungen, KI-Verspätungsprognosen, „Where's My Plane?“, historische Daten älter als 12 Monate) die Bezahlschranke *(Video 2, 7, 19)*. Die Gratis-Version ist werbefrei von Drittanbieter-Anzeigen; In-App-Pro-Banner lassen sich über ein großes „X“ schließen *(Video 6, 21)*.
* **Abonnement-Tarife und Preise (Flighty):**
  * **Unlimited Annual (Jahresabo):** 47,99 $ / Jahr (ausgewiesen als 3,99 $ pro Monat) *(Video 6, 21, 30, 31)*. *(Widerspruch: Ältere Videos nennen hier abweichend 49,00 $ (Video 5) oder 59,99 $ (Video 13) bzw. 48,00 $ (Video 7))*.
  * **Pay-As-You-Go (Wochenabo):** Wöchentliche Abrechnung für Gelegenheitsurlauber. *(Widerspruch: In Video 30 (01:17) wird dieses mit 1,99 $ / Woche ausgewiesen, während Video 31 (01:15) einen Preis von 3,99 $ / Woche zeigt, wobei hier automatische Synchronisationen wie Kalender/TripIt explizit ausgeschlossen sind. Der App-Store-Auszug in Video 7 (00:36) listet es wiederum mit 4,99 $ / Woche)*.
  * **Monatliche Tarife:** Ein Monats-Abo kostet 8,99 $ *(Video 7)*; alternativ wird ein einmaliger, nicht-verlängernder Monatspass für Gelegenheitsflieger für 5,99 $ erwähnt *(Video 5)*.
  * **Lifetime (Lebenslang):** Einmalzahlung von 249,00 $ *(Video 5, 30, 31)* *(Widerspruch: Sprecher in Video 7 nennt abgerundet 250,00 $)*.
  * **Lifetime Family:** Einmalzahlung von 449,00 $ für bis zu 5 Personen via Apple Family Sharing (jährliche Familien-Variante: 89,00 $) *(Video 5)*.
* **Vergleichstarife (Flightradar24):**
  * **Gold Plan:** 39,99 $ pro Jahr mit einer 14-tägigen kostenlosen Testphase *(Video 39)*.
* **Vergleichstarife (App in the Air, Stand 2013):**
  * 3 Monate für 8,99 $, 6 Monate für 16,99 $, 1 Jahr für 29,99 $ *(Video 16)*.

---

## Stärken und Beschwerden laut Videos

### Stärken (Flighty & Best Practices)
* **Informationsvorsprung:** Push-Benachrichtigungen erreichen den Nutzer oft Minuten früher als die offiziellen Infos der Airlines *(Video 5, 11, 27)*.
* **Perfekte visuelle Hierarchie:** Die wichtigsten Daten (Zeiten, Gate, Gepäckbänder) sind durch extreme Schriftgrößen und leuchtende Signalfarben (Gelb) sofort erfassbar *(Video 6)*.
* **Intelligente Offline-Berechnung:** Die App zählt die verbleibende Flugzeit auf dem Sperrbildschirm auch im Flugmodus ohne Internetverbindung exakt herunter *(Video 27)*.
* **Nahtlose System-Kopplung:** Automatische Synchronisation über E-Mail-Weiterleitung (`track@...`), Kalender- und TripIt-Importe minimieren manuellen Aufwand *(Video 4, 13)*.
* **Sozialer Mehrwert:** Freunde-Flüge tauchen automatisch im Feed auf; automatische Push-Mitteilungen informieren Kontakte sofort nach der Landung inklusive Angabe des korrekten Gepäckbands *(Video 12, 29)*.

### Beschwerden & Schwachpunkte (Flighty & Mitbewerber)
* **Fehlerhafte Synchronisationen:** Nutzer berichten über abgebrochene Kalender-Synchronisationen nach App-Updates *(Video 2, 7)*.
* **Lückenhafte Datenabdeckung:** Manche kleineren regionalen Fluggesellschaften oder Billigflieger (Low-Cost Carriers) bieten keine Daten-Schnittstellen an, weshalb Daten erst unmittelbar vor dem Start verfügbar sind *(Video 5, 10)*.
* **Karten-Sync-Fehler:** Das Flugzeugsymbol wird auf der Karte manchmal bereits fälschlicherweise im Flug („En Route“) dargestellt, obwohl die Maschine real wegen einer Verspätung noch auf der Rollbahn steht *(Video 4)*.
* **Fehlende Komfortmerkmale:** Kritisiert wird das Fehlen von Kabinen-Ausstattungsmerkmalen (Sitzabstand, Steckdosen, WLAN, Mahlzeiten), echten Sitzplan-Karten (z. B. SeatGuru-Integration) sowie die Unmöglichkeit, ungelistete Charterflüge manuell einzutragen oder eigene Reisedokumente und Fotos zu speichern *(Video 6)*.
* **Geringe Auffindbarkeit (Flightradar24):** Das Herunterzieh-Menü für die meistverfolgten Flüge ist durch einen extrem dünnen grauen Balken so unauffällig gestaltet, dass viele Nutzer es im Alltag übersehen *(Video 37)*.
* **Plattform-Einschränkungen:** Flighty ist ausschließlich im Apple-Ökosystem (iOS, iPadOS, macOS, watchOS) verfügbar; Android- und Windows-Nutzer sind ausgeschlossen *(Video 6)*. Android-Trittbrettfahrer-Kopien (z. B. von Planete Fourniture) verärgern Nutzer durch extreme Werbeüberflutung und Funktionsfehler *(Video 25)*.

---

## Empfehlungen für unsere App

1. **Konsequente Einhandbedienung über flexibles Bottom-Sheet:** Wir nutzen die Karte als emotionalen, vollflächigen Hintergrund. Alle aktiven Inhalte, Fluglisten und Suchen werden in einem flexiblen, nach oben ziehbaren Bottom-Sheet gebündelt, um die Einhandbedienung unterwegs am Flughafen zu maximieren.
2. **Klares Datenschutz-Versprechen ohne Drittanbieter-Tracker:** Wir verzichten vollständig auf Analyse- und Werbe-SDKs von Google oder Meta. Dieses Datenschutz-Versprechen kommunizieren wir aktiv, um ein hohes Vertrauensniveau bei Geschäftsreisenden zu etablieren.
3. **Automatisierte Import-Schnittstellen ab Tag 1:** Wir implementieren robuste, update-resistente Schnittstellen zur automatischen Synchronisation mit dem Systemkalender sowie eine E-Mail-Weiterleitung zur Flugerfassung, um manuelle Tipparbeit zu eliminieren.
4. **"Zero-Risk"-Testphase ohne automatische Abo-Verlängerung:** Wir verzichten auf zeitbasierte Probeabos, die Kreditkartendaten erfordern. Der erste echte Flug wird automatisch mit allen Premium-Features (Live-Aktivitäten, Push-Mitteilungen) freigeschaltet, um den Realnutzen risikofrei zu demonstrieren.
5. **Gamification durch den interaktiven „Reisepass“:** Wir bereiten die persönliche Flugstatistik visuell hochwertig auf. Durch spielerische Vergleiche (z. B. „Erdumrundungen“ oder „Flugdistanz zum Mond“) und optisch ansprechende Karten-Exportfunktionen generieren wir organische Mundpropaganda in sozialen Netzwerken.
6. **Fehlertolerante Suche mit kontextuellen Inline-Tipps:** Unser Suchfeld verarbeitet Flugnummern, Airlines und Flughäfen in einer einzigen Zeile. Sobald der Nutzer ansetzt, blenden wir kontextbezogene Tipps ein (z. B. „Bitte nur die Ziffern ohne den Airline-Code eingeben“), um Falscheingaben im Keim zu ersticken.
7. **Visueller Schutz für das eigene Logbuch (Flüge mitverfolgen):** Wenn Nutzer Flüge von Freunden oder Familie tracken, müssen diese explizit als „Beobachtung“ markiert werden können. Dadurch werden sie aus den persönlichen Allzeit-Flugstatistiken des Reisepasses ausgeschlossen.
8. **Präzises Vorflug-Tracking („Where's my plane?“):** Wir integrieren eine automatische Analyse des physischen Fluggeräts über die letzten 24 Stunden, um anbahnende Kaskadenverspätungen auf den Vorstrecken proaktiv zu berechnen und anzuzeigen.
9. **Spam-Schutz für Notfall-Alarme:** Um die Push-Überflutung bei globalen Flugsicherungsnotrufen (wie Squawk 7700) zu vermeiden, erlauben wir eine geografische Eingrenzung (z. B. Alarme nur für den eigenen Kontinent oder das Abflugland).
10. **Lücken der Konkurrenz als USP schließen:** Wir integrieren Features, die bei Flighty vermisst werden: Die Möglichkeit, ungelistete Charterflüge manuell anzulegen, einen digitalen Tresor für Reisedokumente/Fotos sowie detaillierte Sitzpläne und Kabinen-Ausstattungsinfos (Steckdosen, WLAN).

---

## Lücken (was kein Video zeigt)

* **Technische Vorhersage-Logik:** Kein Video zeigt die genaue algorithmische Funktionsweise oder die Datenquellen-Verarbeitung hinter der „94%igen Verspätungs-Vorhersagegenauigkeit“ sowie den Umgang mit Ausfällen der FAA-Schnittstellen.
* **Einrichtungsprozess der Automatisierungen:** Die detaillierten Einrichtungsschritte für den automatischen Kalender-Sync oder die TripIt-Verknüpfung werden in den App-Rundgängen visuell komplett übersprungen.
* **Manuelles Formular für Vergangenheitsdaten:** Wie das Eingabeformular zum manuellen Nachtragen historischer Flüge, die älter als 12 Monate sind, im Detail aussieht und welche Pflichtfelder es erfordert, wird in den Tutorials nicht demonstriert (Video 19 bricht an dieser Stelle im UI ab).
* **Umgang mit ungelisteten Flügen:** Es wird nicht gezeigt, wie die App im UI konkret reagiert, wenn ein eingegebener Charter- oder Privatflug in keiner offiziellen Datenbank gefunden wird.
* **Gruppenreisen und paralleles Tracking:** Keines der Videos zeigt die Handhabung von Gruppenbuchungen oder die parallele Darstellung mehrerer aktiver Flüge am selben Tag innerhalb der iOS-Live-Aktivitäten oder der Dynamic Island.
