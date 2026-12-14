# Leitbild aus Videos: Fangbuch

Grundlage: 21 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:14 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die sachliche Zusammenfassung der maschinellen Videoauswertungen zur Erstellung eines Leitbilds für das eigene App-Projekt.

## Kurzurteil
Die untersuchten Anwendungen zeigen, dass moderne Angler-Apps das klassische Fangbuch erfolgreich mit interaktiven Kartenwerkzeugen, hydrologischen Daten und sozialen Netzwerkfunktionen verknüpfen. Während die automatisierte Erfassung von Umweltdaten und die detaillierte Spot-Filterung den Nutzwert maximieren, birgt das exakte Offenlegen von Fangplätzen („Spot-Burning“) erhebliches Konfliktpotenzial in der Community. Für eine erfolgreiche Eigenentwicklung ist daher eine feingliedrige Kontrolle der Privatsphäre bei gleichzeitig schlanker und unaufdringlicher Menüführung entscheidend.

## Menüleiste
Die Menüleisten variieren stark je nach Anbieter und App-Fassung. In älteren Versionen von Fishbrain lag die Menüleiste am oberen Bildschirmrand, was sich in neueren Versionen jedoch standardmäßig nach unten verlagert hat.

| App-Hersteller / Version | Position | Name original | deutsch | Inhalt | Quelle |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Fishbrain** *(Ältere Fassung)* | Oben | Feed / Home, Karte, Shop, Entdecken, Aktivität / Mitteilungen, Profil | Feed / Startseite, Karte, Shop, Entdecken, Aktivität / Mitteilungen, Profil | 6 Reiter für die Hauptbereiche. Unten rechts schwebt ein zusätzlicher blauer „+“-Button zur Fangerfassung. | Video 1 (00:00) |
| **Fishbrain** *(Fassung ~2019)* | Unten | Feed, Map, Log, Discover, Me | Feed, Karte, Eintragen, Entdecken, Ich | 5 Reiter. In der Mitte ein großer, auffälliger orangefarbener Kreis mit einer Fisch-Silhouette für das Logging. | Video 18 (00:29), Video 17 (00:40) |
| **Fishbrain** *(Neuere Fassungen ab 2022)* | Unten | Community, Map, Logbook, Shop, Profile / Pro / BiteTime | Gemeinschaft, Karte, Fangbuch, Shop, Profil / Pro-Bereich / Beißzeiten | 4 oder 5 Reiter (je nach exakter Version). Der zentrale Button dient meist dem direkten Fang-Logging oder trägt ein „+“-Symbol. | Video 5 (00:24), Video 6 (00:10), Video 7 (00:13), Video 10 (00:14), Video 12 (06:34), Video 20 (02:14), Video 25 (00:12), Video 27 (03:03) |
| **OnWater Fish** | Unten | Explore, Community, My Water, Journal, You | Erkunden, Gemeinschaft, Mein Gewässer, Tagebuch, Du | 5 Reiter zur Kombination aus Navigation, Gewässer-Journal und Nutzerprofil. | Video 12 (13:48) |
| **FishAngler** | Unten | Feed, Forecast / Discover, +, Map, More | Feed, Vorhersage / Entdecken, +, Karte, Mehr | 5 Reiter mit zentralem, runden blauen „+“-Knopf zum Erfassen von Fängen oder Spots. | Video 13 (03:28), Video 14 (00:06) |
| **Beissindex** | Unten | [Sonne/Wolke-Icon], Beissindex, [Zahnrad-Icon] | Wetter, Beißindex, Einstellungen | 3 Reiter zur schnellen Navigation zwischen stündlichen Aktivitätstabellen und Optionen. | Video 15 (00:26) |

**Widersprüche & Abweichungen zur Menüleiste:**
* **Position (Fishbrain):** In Video 1 (00:00) befindet sich die Navigationsleiste am oberen Bildschirmrand. In allen neueren Videos (u. a. Video 6, 10, 12, 20) liegt sie einheitlich am unteren Bildschirmrand. *Abwägung:* Die neuere Fassung gilt; das Standard-Layout ist eine untere Navigationsleiste.
* **Anzahl und Bezeichnungen der Reiter (Fishbrain):** Die Benennungen wechseln zwischen „Logbook“ (Video 6, 20, 25), „Log“ (Video 18), „Pro“ (Video 7), „Catches“ (Video 10) und „BiteTime“ (Video 12). Auch die Belegung schwankt zwischen 4 (Video 25) und 5 Reitern (Video 10, 12, 20). *Abwägung:* Die Kernfunktionen (Community/Home, Karte, Logging-Zentrum, Profil, Shop) bleiben über alle Generationen hinweg erhalten, die genaue Aufteilung variiert mit den Funktions-Updates.
* **Sonderfall (Video 26, 00:56):** Hier wird eine geteilte Navigation mit 5 oberen Reitern (Profil, HOME, GROUPS, SPECIES, Lupe) und 5 unteren Werkzeug-Icons (Karte, Entdecken, +, Glocke, Shop/Settings) gezeigt.

---

## Startseite (von oben nach unten)

Die Startseiten der analysierten Apps weisen folgende Strukturen auf:

### 1. Fishbrain (Community / Feed)
* **Kopfzeile:** Ganz oben das Marken-Logo oder das runde Profilbild des Nutzers (links), ein Suchfeld (Mitte), eine Benachrichtigungsglocke und ein Sprechblasen-Icon für den Chat (rechts) (Video 6, 12, 17, 18, 20).
* **Unterreiter-Leiste (Tabs):** Drei Filter-Reiter zur Eingrenzung des Feeds: „Feed“ (aktiv), „My Area“ (Mein Bereich) und „Groups“ (Gruppen) (Video 12, 18, 20).
* **Werbe- / Paywall-Banner:** Ein grünes Band „Unlock Pro to access exact catch locations“ mit dem Button „Unlock“ (Video 7, 20) oder Aktions-Banner wie „Celebrate that lost fish // Log a catch“ (Video 12).
* **Vorschau-Box Fangerkennung:** Eine graue Box mit der Überschrift „We may have detected some catches!“ und dem Untertext „Tap a photo to log a catch.“ inklusive Foto-Galerie des Smartphones. Links ein Schloss-Symbol mit dem Hinweis „Only you can see these photos.“ (Video 1, 18).
* **Aktions-Knöpfe:** Zwei nebeneinander liegende Direkt-Buttons: „Log Catch“ (grüner Angelhaken mit Plus) und „Add Post“ (lila Plus-Symbol) (Video 18).
* **Social Feed (vertikal scrollbar):** Beiträge anderer Angler mit:
  * Name, Profilbild, Gewässername, Fischart und Fangdatum.
  * Beschreibungstext des Fangs (z. B. „5 of 9 largies caught!...“).
  * Quadratisches Fangfoto oder eingebettetes Video.
  * Ausrüstungshinweis „Gear used“ (Köderbild und Markenname).
  * Interaktionsleiste mit Icons für Like, Kommentar, Teilen, Standort und Ausrüstung.
* **Vorschlags-Sektion:** Integrierte Widgets wie „SUGGESTED PEOPLE TO FOLLOW“ mit Profilen und „FOLLOW“-Buttons (Video 18).

### 2. FishAngler
* **Kopfzeile:** App-Name „FishAngler“, Lupe (Suche) und Benachrichtigungsglocke mit rotem Zähler-Badge (Video 13).
* **Reiterleiste:** Drei globale Feed-Kategorien: „GLOBAL“, „LOCAL“ und „FOLLOWING“.
* **Story-Leiste:** Horizontales Band mit runden Profilbildern („Anglers“) und dem Button „Discover More“.
* **Inhalts-Feed:** Chronologische Beiträge mit Standortangabe (z. B. „at Orange Reservoir“), Zeit („1 week ago“), „Staff Pick“-Plakette, Fotos/Videos, Tags („1 Gear Used“), Beschreibung und Interaktionsleiste. Gelegentlich unterbrochen durch Werbebanner (Video 13).

### 3. Beissindex
* **Header:** Titel-Balken der aktuellen Ansicht (Video 15).
* **Hauptinhalt (Stündliche Tabelle):** Chronologische Liste nach Uhrzeiten gegliedert mit Spalten für:
  * Uhrzeit in Stunden.
  * Farbiges Balkendiagramm zur Fischaktivität (gelb, orange, grün).
  * Luftdruck in hPa.
  * Numerischen Beißindex-Wert (Skala 0–10).
  * Temperatur in °C.
  * Wetter-Symbol und Wetter-Zustandstext (z. B. „bedeckt“).
  * Windgeschwindigkeit (km/h) und Windrichtungspfeil.
  * Niederschlagsmenge (mm/h).
  * Mondphasen-Symbol.

---

## Kernabläufe

### 1. Auswerten von Fangdaten und Filtern über die Karte (Fishbrain)
* **Schritte:**
  1. Auf den Reiter „Karte“ in der Menüleiste tippen (Tipp 1) (00:08).
  2. Auf die Schaltfläche „Catches“ (Fänge) am unteren Kartenrand tippen (Tipp 2) (00:14). Es öffnet sich das Ladefenster „Catches / Within the map area“.
  3. Auf das Schließen-Symbol „X“ tippen, um das Fenster zu verlassen (Tipp 3) (00:16).
  4. Auf die Schaltfläche „Top Baits“ (Beste Köder) tippen (Tipp 4) (00:19).
  5. Auf das Schließen-Symbol „X“ tippen (Tipp 5) (00:20).
  6. Auf die Schaltfläche „Fishing Forecast“ (Angelprognose) tippen (Tipp 6) (00:21).
  7. Auf das Schließen-Symbol „X“ tippen (Tipp 7) (00:22).
  8. Auf die Schaltfläche „Fish Species“ (Fischarten) tippen (Tipp 8) (00:23). Es öffnet sich die Liste mit konkreten Fangzahlen im Ausschnitt.
  9. Auf das Schließen-Symbol „X“ tippen, um zur Karte zurückzukehren (Tipp 9) (00:27).
* **Zahl der Tipps:** 9 Tipps (Video 1).

### 2. Wegpunkt ansteuern und externe Navigation starten (Fishbrain)
* **Schritte:**
  1. Auf ein Gewässer oder Pin-Symbol auf der Karte tippen (Tipp 1) (Video 5, 00:44 / Video 19, 06:32).
  2. Im unten eingeblendeten Detailmenü auf „Directions“ (Wegbeschreibung) tippen (Tipp 2) (Video 5, 00:46 / Video 19, 06:33).
  3. Im Popup-Auswahlfenster auf die externe App „Maps“ (Apple Maps) tippen (Tipp 3) (Video 5, 00:47 / Video 19, 06:35).
  4. In der Apple Maps App auf den grünen Button „GO“ (Los) tippen, um die Routenführung zu starten (Tipp 4) (Video 19, 06:42).
* **Zahl der Tipps:** 3 bis 4 Tipps (Video 5, Video 19).

### 3. Registrierung bei FishAngler
* **Schritte:**
  1. Im Startbildschirm auf „Create account“ (Konto erstellen) tippen (Tipp 1) (02:00).
  2. Auf „SIGN UP WITH EMAIL“ tippen (Tipp 2) (02:03).
  3. Vorname und Nachname in die Eingabefelder eintragen und auf „SIGN UP & ACCEPT“ tippen (ca. 3 Tipps) (02:04).
  4. Den vorgeschlagenen Benutzernamen mit Tipp auf „CONTINUE“ bestätigen (Tipp 6) (02:16).
  5. Ein Passwort eingeben und auf „CONTINUE“ tippen (ca. 2 Tipps) (02:28).
  6. E-Mail-Adresse eintragen und auf „CREATE ACCOUNT“ tippen (ca. 2 Tipps) (02:40).
  7. Die Kontoverifizierung durch Tipp auf „SKIP“ überspringen (Tipp 11) (02:45).
  8. Bei der Auswahl der Angelregion auf „CONTINUE“ tippen (Tipp 12) (02:45).
  9. Auf der interaktiven Karte den Schieberegler auf den gewünschten Radius in Meilen (z. B. 90 Meilen) ziehen und auf „CONFIRM FISHING REGION“ tippen (ca. 2 Tipps) (03:01).
* **Zahl der Tipps:** Ca. 14 Tipps (Video 13).

### 4. Angelplatz markieren (FishAngler)
* **Schritte:**
  1. Auf den zentralen Plus-Knopf `+` in der Menüleiste tippen (00:07).
  2. Im aufklappenden Menü „MARK A FISHING SPOT“ auswählen (00:08).
  3. Ein Foto aus der Bibliothek wählen oder neu aufnehmen („TAKE PHOTO“) und oben rechts auf „Next“ tippen (00:16).
  4. Im Feld „Fishing spot title“ den Namen eingeben (z. B. „My fishing spot“) und optional eine Beschreibung hinzufügen (z. B. „Lots of sailfish here. Shhhh“) (00:19).
  5. Auf die angezeigten Koordinaten unter „EXACT POSITION“ tippen. Den Zielpunkt auf der Karte per Fadenkreuz ausrichten, das Koordinatenformat (DMS, DD, DDM) wählen und oben rechts mit „Done“ bestätigen (00:31).
  6. Zusatzdetails ergänzen: Auf „Type of Fishing Spot“ tippen, Typ per Auswahlrad bestimmen und mit „Done“ sichern. Auf „Water Depth“ (Wassertiefe) tippen, Tiefe und Einheit (`m`, `ft`, `ftm`) einstellen und mit „Done“ bestätigen (00:41).
  7. Unter „POST PRIVACY“ die Sichtbarkeit festlegen (z. B. „Public“) und unten auf den blauen Knopf „POST“ tippen (01:00).
* **Zahl der Schritte:** 7 Schritte (Video 14).

### 5. Fang manuell loggen (Fishbrain)
* **Schritte:**
  1. Im Logbuch-Reiter auf „Add new catch“ tippen und ein Foto laden (02:49).
  2. Eine Beschreibung in das Textfeld eingeben (Tipp 1 + Tastatur) (02:53).
  3. Die fehlgeschlagene automatische Erkennung überspringen („Unable to detect species“) (02:51).
  4. Auf das Feld „Weight“ tippen, Wert eingeben (Einheit steht auf „lb“) (Tipp 2 + Tastatur) (02:58).
  5. Auf das Feld „Length“ tippen, Wert eingeben (Einheit steht auf „in“) (Tipp 3 + Tastatur) (03:01).
  6. Bei „Catch & Release?“ die Option „No“ wählen (Tipp 4) (03:04).
  7. Automatisch ausgefülltes Datum und Uhrzeit prüfen (03:04).
  8. Auf das Plus-Symbol bei „Bait and gear used“ tippen (Tipp 5). Über die hierarchischen Kategorien den Köder (z. B. „Berkley Crankbaits“ -> „Digger“) heraussuchen, den Auswahlkreis aktivieren und unten mit „Done“ bestätigen (ca. 6 Tipps) (03:12).
  9. Die optionale Gewässer- und Standortauswahl (rot markiertes Feld „Select catch location“) im Test überspringen (03:33).
  10. Auf den blauen Button „Log Catch“ tippen (Tipp 12) (03:40).
  11. Die unvollständige Datenwarnung quittieren und erneut auf „Log Catch“ tippen (Tipp 13) (03:40).
  12. Das automatische Produktbewertungs-Popup für den gewählten Köder über das „X“ oben rechts schließen (Tipp 14) (03:44).
* **Zahl der Tipps:** Ca. 15 Tipps (Video 20).

### 6. Windströmungs-Layer aktivieren (OnWater Fish)
* **Schritte:**
  1. In der Hauptansicht „Explore“ das Feld „Map Layers“ antippen (Tipp 1) (18:50).
  2. Das Menü „Conditions“ (Bedingungen) öffnen (Tipp 2) (18:52).
  3. Den Schalter „Wind Flow“ (Windströmung) auf ON stellen (Tipp 3) (19:00).
  4. Das Menü schließen, um die animierten Windlinien auf der Karte zu sehen (Tipp 4) (19:15).
* **Zahl der Tipps:** 4 Tipps (Video 12).

### 7. Flussdistanz messen mit „Snap to River“ (OnWater Fish)
* **Schritte:**
  1. Auf das Werkzeug-Symbol für Messen/Lineal tippen (Tipp 1) (24:05).
  2. Den Modus „Snap to River“ (An Fluss einrasten) aktivieren (Tipp 2) (24:08).
  3. Den Startpunkt auf dem Flusslauf auf der Karte antippen (Tipp 3) (24:10).
  4. Den Zielpunkt auf dem Flusslauf antippen (Tipp 4). Die App berechnet die Flussmeilen (z. B. „5.2 mi“) (24:15).
* **Zahl der Tipps:** 4 Tipps (Video 12).

---

## Weitere Bildschirme

### 1. Kartenansicht und Overlays (Layers)
* **Aufbau der Karte:** Satelliten- oder Standardkarte mit schwebenden Funktionselementen am Rand. Oben links befindet sich ein GPS-Ortungs-Icon, oben rechts Such- (Lupe) und Filter-Schaltflächen (Video 10, 25).
* **Ebenen-Steuerung (Layers):** Ein am rechten Kartenrand schwebendes Drei-Kreis-Symbol (Video 10, 25) erlaubt die Auswahl von Kartentypen und Overlays: Satellit, Topografisch, Dunkelmodus (Video 12) sowie bathymetrische Tiefenlinien (Navionics-Konturen) (Video 25).
* **Zusatz-Layer (OnWater Fish):** Einblendbare Ebenen für Wetter/Bedingungen („Conditions“), Windströmung („Wind Flow“), Mobilfunkabdeckung („Cell Coverage“) und Landbesitzgrenzen („Land Ownership“ / „Land & Property“) (Video 12).
* **Interaktives Fadenkreuz:** Beim Verschieben der Karte erscheint in der Bildschirmmitte ein weißes Fadenkreuz zur exakten Bestimmung von Spots oder zur standortbasierten Abfrage (Video 10, 14).
* **Unteres Ausklapp-Sheet (Bottom Sheet):** Ein von unten hochziehbares Informationsfeld zeigt Gewässerdetails, Fotos, Beißzeiten-Kurven („Forecast“) und Köder-Empfehlungen („Top Baits“) (Video 5, 7, 22).

### 2. Regulierungen und Schonzeiten (Regulations)
* **Standortbezogene Automatik:** Über einen schwebenden Button unten rechts („Regulations“) wird die Anzahl der Regeln am aktuellen Fadenkreuz-Punkt angezeigt (Video 10, 00:43). Bei Schutzgebieten färbt sich das Symbol rot („Protected area“) und warnt vor Angel- und Ankerverboten (Video 10, 03:45).
* **Filterung und Suche:** Arten können über ein Suchfeld („Search species“) oder Schnellfilter („All species“, „Saltwater“, „Freshwater“) selektiert werden (Video 10, 02:03).
* **Fisch-Detailkarten:** Bieten Kacheln zu Schonzeiten („Season“), Fanglimits („Bag limit“) und Mindestmaßen („Measurement“). Ein Info-Symbol `(i)` öffnet Erklärungs-Popups zu Fachbegriffen (z. B. Messmethoden) (Video 10, 03:10).
* **Visuelle Identifikationshilfe:** Bild-Karusselle zeigen anatomische Zeichnungen mit hervorgehobenen Pfeilen auf körperliche Merkmale (z. B. Kiemen, Knochenkrümmung) zur Unterscheidung ähnlicher Arten (Video 10, 02:38).

### 3. Profil- und Statistik-Bildschirme
* **Fishbrain Profil:** Zeigt ein individuelles Header-Banner (z. B. mit YouTube-Kanal-Verlinkung), das Profilbild, den echten Namen und den Benutzernamen (Video 17, 05:15). Ein orangefarbener Stern am Profilbild signalisiert einen persönlichen Rekordfang („personal best“) (Video 18, 02:04). Es listet Zähler (Catches, Followers, Following) und bietet Direkt-Buttons zu „Tackle Box“, „Catches map“ und „Statistics“ (Video 1, 18).
* **„Angler Intel“ (FishAngler):** Bietet visuelle Auswertungen eigener Fänge (Video 13, 11:04):
  * Balkendiagramme der Fänge nach Fischarten, aufgeschlüsselt über das Kalenderjahr (Monate Jan–Dez).
  * Listen der Gesamt-Fanganzahlen nach Spezies (z. B. „Largemouth black bass: 170“).
  * Unter-Tabs zur Analyse nach Arten („Species“), Ausrüstung („Gear“), Angelmethode („Method“) und Gewässern („Waters“).
* **Logbook Insights (Fishbrain):** Gegliedert in die Tabs „Trips“ (Ausflugsplanung), „Insights“ (Statistiken über Fänge nach Monat, Uhrzeit, Mondphase, Lufttemperatur), „Gear“ (Köderverwaltung mit Lösch-Option) und „Uploads“ (Video 20, 03:57).
* **Privates Journal (OnWater Fish):** Ermöglicht ein privates Fangtagebuch mit automatischem Foto-Metadaten-Import (GPS, Zeit, Wetter, Wassertemperatur und Pegelstände werden im Hintergrund verknüpft) (Video 12, 25:21).

---

## Einstieg und Bezahlseite

### 1. Einstieg & Onboarding
* **Registrierung:** Login- und Registrierungs-Bildschirme bieten Schnittstellen für Facebook, Google, E-Mail-Adresse sowie die Festlegung eines Heimat-Radius in Meilen (Video 13, 01:54). Zur Nutzung der Kernfunktionen ist die Erstellung eines Profils zwingend erforderlich (Video 18, 01:33).
* **Onboarding-Fragebogen (Fishbrain):** Startet direkt nach der ersten Paywall und umfasst 4 Schritte (Video 20, 01:15):
  * *Seite 1 (Lieblings-Fischarten):* Eine scrollbare Bild-Liste zum Auswählen der bevorzugten Fische.
  * *Seite 2 (Lokale Gewässer abonnieren):* Auswahl naheliegender Gewässer anhand von Satellitenbildern und Fangzahlen.
  * *Seite 3 (Lokale Angler abonnieren):* Vorschläge lokaler Profile zum Folgen.
  * *Seite 4 (Fisch-Erkennung):* Aufforderung zum Ausprobieren der KI-Fischarterkennung per Foto-Upload.

### 2. Bezahlseite / Paywall
* **Wann sie erscheint:** 
  * Sofort beim ersten Start der App, noch vor dem Onboarding-Assistenten (Video 20, 00:49).
  * Beim Versuch, gesperrte Premium-Funktionen aufzurufen (Tiefenlinien, exakte Fangpunkte, detaillierte Beißzeit-Diagramme) (Video 5, 6, 7, 12, 17, 18, 20).
  * Über Teaser-Banner am oberen Rand der Karte („Unlock Pro to access exact catch locations“) (Video 7, 19, 20).
* **Tarifstufen & Preise:**
  * **Fishbrain Pro:** 
    * *Monatlich:* **12,99 USD / Monat** (Video 12, 20) bzw. „fast 13 USD“ (Video 5). *(Widerspruch: In Video 18 von 2019 wird noch ein Preis von 8 USD genannt – dieser ist veraltet, es gilt der neuere Preis von ca. 13 USD).*
    * *Jährlich:* **74,99 USD / Jahr** (Video 20) bzw. **79,99 USD / Jahr** (Video 12). *(Widerspruch: In Video 8 schätzt der Moderator die Kosten mündlich aus dem Kopf auf „60 bis 70 USD“ – es gelten die exakten neueren UI-Preise bis 79,99 USD).*
  * **Navionics Garmin Boating:** **49,99 USD / Jahr** (USA & Kanada) bzw. **100 USD / Jahr** (weltweit) (Video 12, 27:04).
  * **OnWater Plus:** **49,99 USD / Jahr** (Video 12, 28:43).
  * **FishAngler:** **Vollständig kostenlos**; die App finanziert sich über Werbeeinblendungen (Banner und In-Feed-Anzeigen) (Video 13, 04:51).
* **Testzeitraum:** 
  * Fishbrain Pro: **3 Tage kostenlos** (Video 20, 00:49).
  * Garmin Boating: **7 Tage kostenlos** (Video 12, 27:04).
* **Gratis-Grenze:** 
  * In der kostenlosen Basisversion von Fishbrain können Fänge geloggt, der Feed genutzt und Gewässer auf der Karte gesucht werden. Auch die Liste regionaler Fänge inklusive Fotos im Kartenausschnitt ist einsehbar (Video 7, 12, 18, 20, 23).
  * *Gesperrt in der Gratis-Version:* Exakte Fangkoordinaten auf der Karte (grüne Punkte werden für Gratis-Nutzer als unscharfe blaue Bereiche oder gar nicht dargestellt), Navionics-Tiefenlinien und detaillierte „BiteTime“-Prognosen (Video 5, 6, 7, 12, 17, 18, 20).

---

## Stärken und Beschwerden laut Videos

### Stärken
* **Hohe Datenpräzision auf Karten:** Exakte, farbcodierte Fangpunkte (grün = historisch, rot/orange = aktuell) ermöglichen eine schnelle Hotspot-Recherche und visuelle Dichte-Analyse (Video 5, 6, 17, 27).
* **Spot-Planung & Navigation:** Die direkte, unkomplizierte Koordinatenübergabe aus der App an Apple Maps oder Google Maps erleichtert die Anfahrt (Video 5, 19).
* **Automatisierte Erfassung von Umweltdaten:** Durch das automatische Abrufen von Wetterbedingungen, Mondphasen und Luftdruck zum Fangzeitpunkt entfällt mühsames manuelles Tippen (Video 10, 13, 20, 23).
* **Präzise Lokalisierung durch Tiefenkarten:** Steile Kanten („Drop-offs“) und Unterwasser-Strukturen („Pinnacles“) lassen sich über Konturlinien im Süß- und Salzwasser exakt ablesen (Video 17, 25).
* **Feingliedriger Schutz der Privatsphäre:** Einstellbare Sichtbarkeitsstufen („Public“ mit Gewässername & GPS, „Competitive“ nur mit Gewässername, „Private“ komplett unsichtbar) schützen Geheimspots vor „Spot-Burning“ (Video 7, 23).
* **Umfangreiche Ausrüstungs- und Köderdatenbank:** Ermöglicht die statistische Auswertung und direkte Zuordnung fängiger Köder zu spezifischen Fischarten (Video 12, 20, 26).
* **Kompakte Regulierungs-Datenbank:** Automatische standortbasierte Schonzeiten- und Maßprüfung per Karten-Fadenkreuz mit visuellen Bestimmungshilfen für ähnliche Arten (Video 10).
* **Praktische Fluss-Werkzeuge (OnWater):** Hydrologische Echtzeit-Pegeldaten sowie Flussmeilen-Messung per „Snap to River“ (Video 12).

### Beschwerden und Probleme
* **Sehr aggressive Monetarisierung:** Unmittelbare Konfrontation mit einer Paywall direkt nach dem ersten App-Start (Video 20).
* **Fehlerhafte/Veraltete Zugangsrechte:** Gewässer werden in der App fälschlicherweise als öffentlich deklariert, sind in der Realität jedoch privatisiert, eingezäunt oder gesperrt (Video 19, 03:41).
* **Fehlende Gewässer-Markierungen:** Gewässer, an denen noch kein Nutzer einen Fang eingetragen hat, sind auf der Karte zwar optisch blau sichtbar, besitzen aber keine anklickbare Infokarte oder Namensmarkierung (Video 19, 06:00).
* **Unzuverlässige Beißzeit-Stundenprognosen:** Stündliche Pauschal-Aktivitätsskalen (0–10) stimmen in der Praxis oft nicht mit dem Beißverhalten überein, da sie lokale Wetterumschwünge (Sonne, Wind) nicht dynamisch für einzelne Fischarten berechnen (Video 15, 29:03).
* **Leistungseinbußen:** Verlangsamte Performance und lange Ladezeiten bei großen Kartendaten auf älteren Geräten (Video 4, 02:09).
* **Unterbrechung des Nutzerflusses:** Lästiges Aufpoppen von Produktbewertungs-Fenstern direkt nach dem Fang-Eintrag (Video 20, 03:44) sowie störende Warnmeldungen bei unvollständigen Log-Daten (Video 20, 03:40).
* **Fehlerhafte KI-Fischarterkennung:** Automatische Erkennung auf Fotos schlägt im Praxistest fehl (Video 20, 02:51).
* **Eingeschränkter Erlebnisfaktor:** Kritiker bemängeln, dass „pfannenfertige“ Köder- und Spot-Vorgaben dem Angeln den traditionellen Entdeckerdrang und den Nervenkitzel nehmen (Video 26, 03:01).

---

## Empfehlungen für unsere App

1. **Konsequenter Privatsphäre-Standard:** Zum Schutz vor „Spot-Burning“ sollte beim Eintragen standardmäßig die Option bestehen, Fänge komplett privat zu speichern oder den exakten Standort zu verzerren (Sichtbarkeit: Nur Region/Gewässername).
2. **Foto-EXIF-Schnittstelle zur Erfassung:** Nutze ein Import-System, das beim Foto-Upload automatisch GPS-Daten, Zeitstempel sowie die dazu passenden Wetter-, Temperatur- und Pegeldaten im Hintergrund verknüpft, um den manuellen Aufwand zu minimieren.
3. **Fehlertoleranter „Schnell-Log“ am Wasser:** Das Eintragen eines Fangs darf den Nutzer am Wasser nicht blockieren. Ermögliche das schnelle Sichern von Foto und GPS mit einem einzigen Klick. Unvollständige Angaben dürfen keine Fehlermeldungen erzeugen, sondern werden offline für das spätere Nachtragen zwischengespeichert.
4. **Verzicht auf aggressive Workflows:** Umfragen, In-App-Bewertungen oder Paywall-Fenster dürfen niemals direkt beim App-Start oder unmittelbar im Logging-Prozess aufpoppen.
5. **Infrastruktur-Daten integrieren:** Werte die Gewässerkarte auf, indem neben Fangergebnissen auch Bootsrampen, Pegelstationen, Schongebiete, Parkplätze und Verkaufsstellen für Angelscheine als zu- und abschaltbare Ebenen (Layers) integriert werden.
6. **Fischartenspezifische Faktoren statt Pauschalwerte:** Vermeide irreführende, stündliche Beißzeit-Garantien für alle Fischarten gleichermaßen. Biete stattdessen Aktivitätstrends an, die die unterschiedlichen Vorlieben der Zielfische (z. B. Hecht bei Wind/Wellen vs. Barsch bei Sonne) berücksichtigen.
7. **Fluss-Routenplanung („Snap to River“):** Baue ein Messwerkzeug ein, das sich beim Setzen von Wegpunkten automatisch an den Windungen eines Flusslaufes ausrichtet und so eine realistische Streckenberechnung für Ufer- und Flussangler ermöglicht.
8. **Offline-Vorbereitung durch Netzabdeckungskarte:** Integriere eine optionale Ebene, die Mobilfunklöcher anzeigt, damit der Nutzer aktiv darauf hingewiesen wird, relevante Gewässerkarten vor dem Trip offline zu speichern.
9. **Köder-Favoritenliste statt Endlos-Suche:** Baue eine strukturierte Köderdatenbank auf, in der Angler ihre persönliche Ausrüstung hinterlegen können, um beim Loggen mit einem Klick den passenden Köder zuzuordnen.

---

## Lücken (was kein Video zeigt)

Folgende Aspekte und Funktionen werden in keinem der Videos demonstriert oder erläutert:
* **Offline-Funktionsweise im Detail:** Wie der Kartendownload technisch abläuft und wie sich die App verhält, wenn im tiefen Funkloch gearbeitet wird (z. B. Datenabgleich nach der Rückkehr ins Netz).
* **Nutzung mehrerer Fotos pro Fang:** Ob und wie das Fangbuch den Upload und die Darstellung von mehreren Bildern für einen einzigen Fangeintrag unterstützt.
* **Schnittstellen zu externer Hardware:** Keine Darstellung von Integrationen mit Wearables (z. B. Smartwatches) oder kabellosen Echoloten/Smart-Sonaren.
* **Rechtlicher Datenimport:** Woher die Apps ihre gesetzlichen Schonzeiten und Gewässer-Regulierungen beziehen und wie die Aktualität dieser empfindlichen Daten rechtlich gewährleistet wird.
* **Kontenverwaltung:** Wie der konkrete Löschprozess eines Profils aussieht und wie Daten im Sinne der DSGVO exportiert werden können.
* **Systemweite Einheiten-Umschaltung:** Wie global zwischen metrischem und imperialem System gewechselt wird (in den Videos sind oft wilde Mischungen aus Zentimetern, Zoll, Pfund und Celsius zu sehen).
