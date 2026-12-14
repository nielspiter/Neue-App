# Leitbild aus Videos: BibelGlaube

Grundlage: 26 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:13 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Bibel & Glaube

Ablage: `docs/leitbild/videos/BibelGlaube/`

---

## Kurzurteil (3 Sätze)
Die analysierten Videos präsentieren die YouVersion Bible App als eine überaus funktionsreiche, komplett kostenlose und stark gemeinschaftsorientierte Plattform, die durch eine hervorragende Leseergonomie und vielseitige Audio-Funktionen überzeugt. Flankierend zeigt die Hallow-App, wie eine klar strukturierte, ästhetische Meditations-Anwendung durch flexible Sitzungslängen, atmosphärische Soundkulissen und direktes Journaling eine tiefe spirituelle Routine aufbauen kann, dafür jedoch ein hochpreisiges Abonnement verlangt. Für das eigene App-Projekt bieten beide Vorlagen wertvolle UX-Muster, decken aber auch Optimierungspotenziale bei der intuitiven Leseplan-Synchronisierung und der feinfühligen Vers-Interaktion auf.

---

## Menüleiste

Für die YouVersion Bible App existiert ein Versionsunterschied: Ältere Fassungen (Video 20 bei 01:16, Video 25 bei 00:00) nutzen ein seitliches Ausklappmenü (Navigation Drawer) mit 6 Menüpunkten. Neuere Versionen nutzen durchgehend eine **feste 5-Reiter-Menüleiste** am unteren Bildschirmrand. Diese neuere Fassung gilt als maßgeblich.

Ebenso verhält es sich bei der Hallow App: Die ältere Version (Video 17 bei 01:17) zeigt nur 3 Reiter, während die neuere Version (Video 16 bei 02:08) eine moderne 5-Reiter-Navigation besitzt.

### Tabelle 1: Hauptmenüleiste YouVersion (Neuere Fassung)
| Position | Name original | Name deutsch | Inhalt | Quelle (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `Home` | Startseite | "Daily Refresh"-Bereich, Aktivitäts-Serien (Streaks), Tagesvers, personalisierter Community-Feed der Freunde | V5, V6, V7, V8, V9, V10, V14, V21, V22, V26, V27 |
| 2 | `Read` / `Bible` / `Biblia` | Lesen / Bibel | Reine Text-Leseansicht mit Kapitelauswahl, Formatierungsoptionen ("Aa"), Audio-Bibel und Fußnoten-Umschaltung | V2, V5, V10, V22, V26, V27 |
| 3 | `Plans` / `Planes` | Pläne / Lesepläne | Verwaltung eigener aktiver Pläne ("My Plans") sowie Such- und Stöberbereich für neue Lesepläne ("Find Plans") | V3, V6, V7, V9, V10, V11, V12, V21, V22, V24, V27 |
| 4 | `Discover` / `Explore` / `Search` / `Descubra` | Entdecken / Suche | Allgemeine Freitextsuche, Filter nach Inhaltstypen, thematische Suche nach Emotionen oder Bibelgeschichten | V5, V6, V7, V8, V9, V10, V14, V15, V21, V22, V26, V27 |
| 5 | `More` / `Más` | Mehr | Liste mit weiterführenden Links (Videos, Events, Gebetsliste), Spracheinstellungen und tiefen App-Systemeinstellungen | V2, V3, V5, V6, V7, V8, V9, V10, V13, V14, V15, V18, V21, V22, V26, V27 |

*Hinweis zu Abweichungen:* In Video 11 (Pos. 4: "Me") und Video 12 (Pos. 4: "Search") weichen die Namen der Reiter leicht ab – die neuere, konsistente Fassung etabliert hier das weitaus funktionsreichere "Discover/Explore".

### Tabelle 2: Hauptmenüleiste Hallow App (Neuere Fassung, Video 16)
| Position | Name original | Name deutsch | Inhalt | Quelle (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `Home` | Startseite | Empfohlenes nächstes Gebet, Neujahrs-Herausforderungen, Morgen- und Abendroutinen, Musik-Kacheln | V16 |
| 2 | `Meditate` | Meditieren | Stöberbereich für geführte Meditationen, Rosenkranz-Gebete und Kurse | V16 |
| 3 | `Sleep` | Schlafen | Einschlaf-Geschichten, sanfte Meditationsübungen und beruhigende Naturgeräusche | V16 |
| 4 | `Community` | Gemeinschaft | Gruppenbereich ("Family") zum Teilen von Gebetsanliegen und gemeinsamen Herausforderungen | V16 |
| 5 | `Me` | Ich / Profil | Persönliche Gebets-Statistiken (Minuten, Ziele, Streaks), Bibliothek der Favoriten und verfasste Tagebucheinträge | V16 |

---

## Startseite (von oben nach unten)

Die Startseite der YouVersion Bibel-App (Reiter `Home`) gliedert sich in der neuesten Fassung wie folgt:

1.  **Kopfzeile (Top-Bar):** 
    *   Zwei obere Reiter: `Today` (Heute) und `Community` (Gemeinschaft).
    *   Rechts oben positioniert: Aktivitäts-Zähler (Streak-Blitz), Benachrichtigungs-Glocke und das runde Profilbild-Symbol (V5, V9, V14, V22).
2.  **Tägliche Begrüßung & Story-Einstieg:** 
    *   Schriftzug „Good Morning/Afternoon, [Nutzername]“ mit Angabe des aktuellen Wochentags und Datums.
    *   Visualisiertes Vorschaubild mit dem Button `Open Story` (Story öffnen) zum Starten des täglichen "Instagram-Style" Medien-Feeds (V21, V22, V26).
3.  **Offline-Vorbereitungsbanner:** 
    *   Hinweis-Box zum lokalen Herunterladen einer Übersetzung (z. B. „Ready for offline? Download NIV“) mit den Optionen „Download“ und „Not Now“ (V7, V10, V22, V26, V27).
4.  **Bereich „DAILY REFRESH“ (Tägliche Erfrischung):**
    *   *Verse of the Day (Tagesvers):* Präsentation des täglichen Verses auf einer gestalteten Bildkarte mit Interaktions-Schaltflächen (Gefällt mir, Teilen, Bild erstellen) (V5, V9, V14, V22, V27).
    *   *Guided Scripture (Geführte Schrift):* Kurzes, audio-visuelles Erklär-Widget (Dauer: 2–5 Min.) (V5, V9, V14, V22, V27).
    *   *Guided Prayer (Geführtes Gebet):* Kachel für ein angeleitetes Gebet (Dauer: 4–6 Min.) (V5, V9, V14, V22, V27).
    *   *Daily Refresh Streak:* Eigener Fortschrittszähler für die lückenlose Absolvierung der täglichen Erfrischung (V5, V14).
5.  **Bereich „MY PLANS“ (Meine Pläne):** 
    *   Horizontal scrollbare Kachel-Übersicht aller vom Nutzer aktiv gestarteten Lesepläne (V5, V14, V22).
6.  **Featured Plans (Hervorgehobene Pläne):** 
    *   Eine scrollbare Reihe von Leseplan-Empfehlungen der App (V5, V9, V22, V27).
7.  **Verse of the Day Images (Tagesvers-Bilder):** 
    *   Bilderstrecke mit grafisch gestalteten Bibelversen, die direkt in sozialen Netzwerken geteilt werden können (V5, V9, V21).
8.  **Badges (Abzeichen):** 
    *   Widget mit den zuletzt errungenen Meilenstein-Erfolgen (V10, V22).
9.  **Suggested Friends (Vorgeschlagene Freunde):** 
    *   Profilbilder von potenziellen Kontakten mit dem Schnellknopf „Add Friend“ (V6, V22, V26, V27).
10. **Prayer (Gebet):** 
    *   Kachel „How can we pray for you?“ mit den Schaltflächen „Request Prayer“ und „Prayer List“ (V22, V26).
11. **Kids Bible Experience (Kinder-Bibel-Erlebnis):** 
    *   Farbiges Medien-Widget für Kinder mit einem integrierten Abspielknopf (V9, V22, V26).
12. **Personalisierungs-Abschluss:** 
    *   Ganz unten platzierter Knopf `Rearrange These Sections` (Diese Bereiche neu anordnen) zur individuellen Umsortierung oder Ausblendung der Startseiten-Module (V22).

---

## Kernabläufe

### Ablauf 1: Bibelstelle aufrufen, Übersetzung wechseln und Audio abspielen (YouVersion)
1.  Unten in der Hauptmenüleiste auf den Reiter `Read` (oder `Bible`) tippen (V2, V10, V21, V22).
2.  Ganz oben links auf die aktuelle Buch- und Kapitelanzeige (z. B. „Luke 15“) tippen, um das Auswahlmenü zu öffnen (V5, V10, V21, V22).
3.  Im Tab `Books` das gewünschte Bibelbuch auswählen (alphabetisch oder traditionell sortiert) (V2, V5, V10, V21).
4.  Im sich automatisch öffnenden Kapitel-Raster die Kapitelnummer (z. B. „15“) auswählen (V10, V21, V22).
5.  *(Optional bei aktiviertem Vers-Picker)*: Im Vers-Raster die genaue Versnummer (z. B. „16“) antippen (V10, V18).
6.  Oben links auf das Übersetzungs-Kürzel (z. B. „NIV“) tippen, um das Menü `Versions` zu öffnen (V2, V5, V10, V21).
7.  Eine Übersetzung aus der Historie („Recently Used“) oder der Gesamtliste auswählen; optional das Wolken-/Pfeil-Symbol anklicken, um die Übersetzung für die Offline-Nutzung herunterzuladen (V2, V5, V10, V21, V22, V27).
8.  Oben rechts in der Kopfzeile auf das Lautsprecher-Symbol tippen, um die Audio-Steuerung zu öffnen (V2, V7, V10, V22).
9.  Auf das grüne Play-Symbol tippen, um die Vorlesestimme zu starten (V10, V13, V15, V21).
*   **Zahl der Tipps:** ca. 7–9 Tipps (je nach Vers-Picker-Aktivierung und Offline-Download).
*   **Quelle:** Videos 2, 5, 7, 10, 13, 15, 18, 21, 22, 27.

### Ablauf 2: Leseplan suchen und starten (YouVersion)
1.  In der Menüleiste unten auf das Häkchen-Icon `Plans` (Pläne) tippen (V3, V10, V12, V21).
2.  Oben auf den Reiter `Find Plans` / `Discover` (Entdecken) wechseln (V10, V11, V12, V21).
3.  Entweder das obere Suchfeld nutzen und ein Stichwort (z. B. „teenager“) eingeben (V11, V12, V21) oder eine der farbigen Themenkacheln (z. B. „Anxiety“ / Angst) anwählen (V10, V11, V21, V22).
4.  Einen Plan aus der Trefferliste anklicken, um die Detailseite mit Dauer, Bewertung und Beschreibung zu öffnen (V10, V11, V12, V22).
5.  *(Optional)*: Auf den Knopf `Sample` (Leseprobe/Beispiel) tippen, um den Schreibstil und die Lektüre vorab zu prüfen (V1, V3, V11, V14, V27).
6.  Auf den großen, farbigen Button `Start Plan` (Plan starten) tippen (V3, V10, V12, V13, V22).
7.  Im Abfrage-Dialog die Leseart wählen: `By Myself` (Für mich allein) oder `With Friends` (Mit Freunden) (V3, V10, V12, V13, V22).
8.  Die gewünschte Sichtbarkeit festlegen: `Visible to Friends` (Öffentlich für Freunde) oder `Private` (Privat) (V10, V12, V13, V22).
9.  *(Bei Auswahl "Mit Freunden")*: Ein zukünftiges Startdatum im Kalenderrad festlegen und Freunde aus der Freundesliste per Häkchen einladen (V3, V12).
*   **Zahl der Tipps:** ca. 7–9 Tipps (bei Einzelstart) / bis zu 12 Tipps (bei Gruppenstart mit Einladungen).
*   **Quelle:** Videos 3, 10, 11, 12, 13, 14, 21, 22, 23, 27.

### Ablauf 3: Einen Leseplan-Tag absolvieren und manuell abhaken (YouVersion)
1.  Unter dem Reiter `Plans` im Tab `My Plans` den aktiven Leseplan öffnen (V3, V6, V11, V12).
2.  Den aktuellen Tag im horizontalen Tageskalender auswählen (V11, V12, V13).
3.  Auf den Listeneintrag `Devotional` (Andacht) oder unten rechts auf `Start Reading` (Lesen starten) tippen (V3, V11, V12, V13).
4.  Den Andachtstext lesen und unten rechts auf das grüne Pfeilsymbol `>` tippen, um fortzufahren (V3, V11, V12, V13).
5.  Die verknüpften Bibelverse lesen und jeweils mit dem Pfeilsymbol `>` bestätigen (V3, V11, V13).
6.  *(Optional bei Gruppenplänen)*: Im Bereich `Talk It Over` (Darüber sprechen) eine persönliche Antwort in das Textfeld eingeben und auf `Post` (Veröffentlichen) tippen (V3, V12).
7.  Am Ende der Tageslektüre verwandelt sich der grüne Pfeil automatisch in ein Häkchen-Symbol `✓`. Dieses Häkchen anklicken, um die Tagesaufgabe als abgeschlossen zu markieren (V3, V13).
*   **Zahl der Tipps:** ca. 5–6 Tipps.
*   **Quelle:** Videos 3, 11, 12, 13, 21, 22.

### Ablauf 4: Startdatum eines Leseplans korrigieren / Verpasste Tage aufholen (YouVersion)
*Abwägung der Versionen:* Video 25 (iOS 5, skeuomorphes Design aus dem Jahr 2012) zeigt einen extrem umständlichen Workaround zur Startdatumskorrektur unter Manipulation der Handy-Systemzeit (Datum in den iPhone-Einstellungen manuell auf den 1. Januar zurückstellen, App starten, Plan abonnieren, App schließen, Datum wieder auf Automatik stellen). Die neuere, gültige Version in Video 24 zeigt die moderne In-App-Lösung über den „Catch Me Up“-Mechanismus, die im Folgenden beschrieben wird.

1.  Den fehlerhaften/verspäteten Leseplan unter `My Plans` öffnen (V24).
2.  In der horizontalen Tages-Leiste nach links wischen und den Tag *direkt vor* dem heutigen realen Kalendertag auswählen (z. B. Tag 37 bei realem Tag 38) (V24).
3.  Die Lesungen dieses Vortages durch Antippen der leeren Checkbox-Kreise manuell als erledigt markieren (V24).
4.  Oben rechts auf die drei Punkte (Menü) tippen (V24).
5.  Im aufklappenden Menü auf `Catch Me Up` (Aufholen) tippen. Die App verschiebt die Daten automatisch im Hintergrund, sodass der heutige Kalendertag exakt auf den aktuellen Plantag fällt (V24).
6.  Auf den grünen Hinweistext „[X] Missed Days“ (z. B. „36 verpasste Tage“) tippen (V24).
7.  In der geöffneten, kompakten Liste verpasster Tage von oben nach unten durchscrollen und jeden Tag durch Antippen der Kreise sequentiell abhaken (V24).
8.  Sobald das Ende der Liste erreicht ist, springt die App zurück; der Leseplan wird nun als „On Track!“ (Auf Kurs!) deklariert (V24).
*   **Zahl der Tipps:** ca. 10–12 Tipps (je nach Anzahl verpasster Tage).
*   **Quelle:** Video 24 (neuere Fassung) in Abwägung zu Video 25 (veraltet).

### Ablauf 5: Eine Meditations-Sitzung starten und anpassen (Hallow App)
1.  Auf der Startseite oder unter `Meditate` eine geführte Sitzung (z. B. „Opening the door to God“) anklicken (V16, V17).
2.  Die gewünschte Dauer am unteren Bildschirmrand auswählen: `5 min`, `10 min` oder `15 min` (V16, V17).
3.  Den zentralen Play-Button antippen, um die Sitzung im Vollbild-Player zu starten (V16, V17).
4.  Während der Wiedergabe unten links oder unten rechts auf das Noten-Symbol tippen, um das Menü `Background Music` zu öffnen (V16, V17).
5.  Hintergrundmusik (z. B. „Ocean Waves“, „Gregor. Chant“) wählen und die Lautstärke über den Schieberegler anpassen; mit `Close` schließen (V16, V17).
6.  *(Optional)*: Auf das Drei-Punkte-Menü tippen, um einen Schlaf-Timer zu setzen oder die Sitzung als Favorit zu markieren (V16, V17).
7.  Nach dem Ende der Sitzung öffnet sich das `Prayer Journal` (Gebetstagebuch). Gedanken unter der Frage „What are some thoughts...?“ eingeben und auf `Post` tippen (oder oben rechts auf `Skip` zum Überspringen tippen) (V16, V17).
*   **Zahl der Tipps:** ca. 5–6 Tipps.
*   **Quelle:** Videos 16, 17.

---

## Weitere Bildschirme

### Lesen (Tipps)
*   **Textformatierung („Aa“):** Über ein zentrales Symbol `Aa` (oder `AA`) oben rechts in der Leseansicht öffnet sich ein direktes Pop-up-Formatierungsmenü. Hier können die Schriftgröße vergrößert oder verkleinert, der Zeilenabstand in 3 Stufen reguliert (V2), verschiedene Schriftarten (z. B. San Francisco, Avenir, Georgia, Roboto Serif) gewählt (V2, V5, V7, V8, V27) und unterschiedliche Hintergrundfarben (Weiß, Sepia/Beige, Hellgrau, Dunkelblau, Schwarz für den Nachtmodus) eingestellt werden (V5, V7, V22, V27). Ein Schalter ermöglicht zudem das Aktivieren von „Continuous Scrolling“ (Endlos-Scrollen) (V8).
*   **Bücher-Sortierung:** Am unteren Rand des Buch-Auswahlfensters kann der Nutzer flexibel zwischen der klassischen, kanonischen Buchreihenfolge („Traditional“) und einer alphabetischen Sortierung („Alphabetical“) umschalten, was die Navigation für Bibeleinsteiger erheblich erleichtert (V2, V5, V21, V27).
*   **In-Text-Pop-ups für Fußnoten:** Fußnoten und alternative Übersetzungsvarianten sind direkt im Bibeltext als kleine Sprechblasen-Symbole eingebettet. Ein Tippen darauf öffnet am unteren Bildschirmrand ein kompaktes Hinweisfeld mit Querverweisen oder Worterklärungen, ohne dass der Nutzer die aktuelle Leseansicht verlassen muss (V5, V7, V10).
*   **Ausblendung von Bedienelementen:** Während des Scrollens im Bibeltext werden die obere Steuerungsleiste und die Navigationspfeile automatisch ausgeblendet, um ein ablenkungsfreies Lesen im Vollbildmodus zu ermöglichen. Ein einfacher Tipp in den oberen Bildschirmbereich holt alle Bedienelemente sofort wieder zurück (V2, V7).
*   **Audio-Synchronisation:** Während des Abspielens der Audio-Hörbibel scrollt der Text automatisch synchron mit. Der jeweils gesprochene Vers wird visuell markiert – entweder durch eine rote Texthervorhebung (V15, V18) oder eine vertikale, schwarze Linie am linken Textrand (V13). Zudem kann über die Einstellungen ein Timer (Schlaf-Timer) für eine automatische Audio-Abschaltung nach 5, 15, 30 oder 60 Minuten definiert werden (V9, V10, V22).

### Vers-Leiste (Werkzeuge bei Vers-Auswahl)
Sobald ein Nutzer im Lese-Text einen oder mehrere Bibelverse direkt anklickt, werden diese gestrichelt oder gepunktet unterstrichen und am unteren Bildschirmrand schiebt sich die **Vers-Aktionsleiste** herein. Diese bietet folgende Funktionen (V2, V5, V10, V19, V27):
*   **Highlighting (Farbige Textmarker):** Eine Reihe farbiger Kreise oder Quadrate (Gelb, Grün, Blau, Rosa, Orange etc.) zur farblichen Unterstreichung des Textes. Erneutes Tippen auf dieselbe Farbe entfernt die Markierung wieder (V1, V5, V9, V10, V19, V27).
*   **Share (Teilen):** Übergibt den markierten Vers-Text direkt an das native Teilen-Menü des Betriebssystems zur schnellen Weitergabe via SMS, WhatsApp oder Social Media (V1, V10, V19).
*   **Image (Versbild erstellen):** Öffnet einen integrierten Bildeditor. Der Nutzer kann ein Hintergrundbild (eigene Fotos oder Vorlagen von Designern unter "Artist Created") wählen, Schriftart, Textgröße, Deckkraft, Ausrichtung und das Bildformat (1:1 oder 3:4) anpassen und das fertige Versbild direkt abspeichern (V5, V7, V9, V19, V27).
*   **Compare (Übersetzungsvergleich):** Öffnet die Vertikalansicht „Compare Versions“, in der der gewählte Vers untereinander in allen vom Nutzer bevorzugten Bibelübersetzungen dargestellt wird (V2, V5, V7, V8, V9, V10, V27).
*   **Note (Notiz hinzufügen):** Öffnet ein Freitextfeld für persönliche Gedanken zu der Bibelstelle. Die Notiz kann auf "Privat", "Nur Freunde" oder "Öffentlich" gestellt werden (V5, V9, V10, V27).
*   **Pray (Beten):** Wandelt den Vers in ein Gebetsanliegen um und fügt ihn direkt zur persönlichen Gebetsliste hinzu (V5, V9, V10).
*   **Bookmark (Lesezeichen):** Speichert den Vers ab; ermöglicht das Versehen mit Titeln und thematischen Schlagworten („Labels“ / „Etiquetas“) zur besseren Organisation (V5, V9, V10, V27).
*   **Copy (Kopieren):** Übernimmt den exakten Bibeltext samt Stellenangabe in die Zwischenablage des Geräts (V1, V5, V9, V10).
*   **Related (Verwandte Inhalte):** Listet thematisch verknüpfte Inhalte sowie Notizen anderer Community-Mitglieder auf, die zu genau diesem Vers verfasst wurden (V5, V9, V10, V27).

### Suche
Die Suche der Bibel-App (unter dem Reiter `Discover` oder `Explore`) gliedert sich in folgende Bereiche:
*   **Suchleiste & Verlauf:** Ein oberes Freitext-Suchfeld zeigt beim Fokussieren automatisch den Verlauf der letzten Suchanfragen („Recent Searches“) an (V1, V20).
*   **Vorschläge & Trends:** Unter dem leeren Suchfeld werden populäre Suchbegriffe („Trending Searches“, z. B. „EarthDay“, „Creation“) oder Standard-Stichworte (z. B. Frieden, Sorgen, Geduld) vorgeschlagen (V8, V11, V14).
*   **Kategorie-Filter-Chips:** Suchergebnisse lassen sich über Reiter direkt nach Inhaltstyp filtern (z. B. `All`, `Bible`, `Plans`, `Churches`, `Videos`, `Images`) (V8, V9, V14, V22). Der Bereich `Bible` erlaubt feingranulare Zusatzfilter für Testamente (AT/NT), Bibelbücher und Übersetzungen (V8).
*   **Suche nach Emotionen (Search by Emotion):** Ein strukturierter Bereich mit farbigen Kacheln oder Emojis für emotionale Befindlichkeiten (z. B. „Ängstlich“, „Einsam“, „Wütend“, „Besorgt“, „Glücklich“). Ein Klick liefert dem Nutzer seelsorgerisch passende Bibelstellen, Andachten und Lesepläne zu seiner aktuellen Gefühlslage (V10, V22, V26, V27).
*   **Bibelgeschichten (Bible Stories):** Eine Liste mit biblischen Charakteren (Adam, Noah, Mose, Jesus, Paulus) zum schnellen Auffinden der dazugehörigen biblischen Berichte (V10).

### Profil
Das persönliche Profil (aufrufbar über das Profilbild oben rechts auf der Startseite oder im Menü `More`) bietet eine übersichtliche Struktur der Nutzerdaten:
*   **Kopfdaten:** Zeigt das Profilbild, den vollständigen Namen, den aktuellen Streak-Zähler (Nutzungsserie in Tagen) sowie den Standort (V5, V9, V27).
*   **Inhalts-Raster (Kachel-Matrix):** Ein geordnetes Kachelmenü für den direkten Zugriff auf alle selbst erstellten Inhalte:
    *   `Bookmarks` (Lesezeichen)
    *   `Highlights` (Markierungen)
    *   `Notes` (Notizen)
    *   `Images` (erstellte Versbilder)
    *   `Friends` (Freundesliste und ausstehende Anfragen)
    *   `Badges` (erhaltene Erfolgsabzeichen)
    *   `Prayer List` (persönliche Gebetsliste)
    *   `History` (Verlauf der gelesenen Stellen) (V5, V9, V12, V27).
*   **Persönliche Chronik (Aktivitäts-Feed):** Unterhalb der Kacheln listet ein vertikaler Feed alle eigenen Aktivitäten chronologisch auf (z. B. „Du hast vor 10 Min. ein Versbild für Galater 5 erstellt“) (V5, V9, V19).

---

## Einstieg und Bezahlseite

### 1. YouVersion Bible App
*   **Einstieg & Onboarding:** Nach dem Download zeigt die App ein vierschrittiges Onboarding-Karussell zur Erklärung der Hauptfeatures (Synchronisierung, Freunde, Lesepläne) (V13). Der Registrierungsbildschirm bietet Social-Logins via Facebook, Google, Apple-ID oder die klassische Registrierung per E-Mail (Vorname, Nachname, E-Mail-Adresse und Passwort) (V12, V21). Nach Absenden wird eine zwingend erforderliche Verifizierungs-E-Mail generiert (V12). Die Registrierung kann jedoch über die Schaltfläche „Not Now“ (Jetzt nicht) komplett übersprungen werden (V21).
*   **Bezahlseite & Preise:** Es gibt **keine Bezahlseite**, keine In-App-Käufe, keine Abonnements und keinerlei Werbeeinblendungen (V1, V6, V13, V15, V21). Die App ist dauerhaft zu 100 % kostenlos (V1, V6).
*   **Spenden-Modell:** Im Hauptmenü und Profil ist der Button „Give Now“ (Jetzt spenden) oder „Giving“ platziert, über den Nutzer freiwillige finanzielle Beiträge zur Unterstützung des Projekts leisten können (V8, V9, V22, V27).

### 2. Hallow App (Vergleichs-App für spirituelle Inhalte)
*   **Einstieg:** Startet mit dem interaktiven Fragebogen „How do you want to pray?“ (Wie möchtest du beten?). Der Nutzer wählt mindestens zwei oder mehr Interessen (z. B. „Einführung“, „Tägliche Meditation“, „Herausforderungen“) aus illustrierten Kacheln aus (V16).
*   **Bezahlseite & Schloss-Symbol:** Fast alle tiefergehenden Inhalte (Meditationskurse, Playlists etc.) sind in der Benutzeroberfläche mit einem Schloss-Symbol („Lock“) gekennzeichnet (V17). Klickt der Nutzer auf einen gesperrten Inhalt, öffnet sich die Bezahlseite mit der Überschrift „Subscribe Now“ (V17).
*   **Stufen & Preise:**
    *   **Monatlich („Monthly“):** 8,99 $ (monatlich abgerechnet) (V17).
    *   **Jährlich („Yearly“):** 59,99 $ (jährlich abgerechnet) (V17).
    *   **Lebenslang („Lifetime“):** 199,99 $ (einmalige Einmalzahlung) (V17).
*   **Testzeit:** Bei Abschluss eines Abonnements erhält der Nutzer eine **1-monatige kostenlose Testphase** („1 Month Free Trial“) (V16, V17).
*   **Gratis-Grenze:** Lediglich sehr rudimentäre Einführungskurse (z. B. die 9-teilige „Intro“-Serie zur christlichen Meditation) sind kostenlos abspielbar (V17).

---

## Stärken und Beschwerden laut Videos

### Stärken (YouVersion & Hallow)
*   **Perfekte Lese-Ergonomie (YouVersion):** Herausragende Anpassbarkeit von Schriftarten, Hintergrundfarben (von augenschonendem Sepia bis zu echtem OLED-Schwarz) und Zeilenabständen (V2, V5, V7, V27).
*   **Umfangreiche Vorlese-Features (YouVersion):** Eine qualitativ hochwertige Audio-Bibel mit mitlaufender Texthervorhebung, wählbaren Sprecherstimmen, stufenlosem Geschwindigkeitsregler (0.75x bis 2x) und Schlaf-Timer (V7, V8, V9, V10, V22).
*   **Starke Gruppen- und Motivationsdynamik (YouVersion):** Das gemeinsame Absolvieren von Leseplänen („With Friends“) mit integriertem Kommentarbereich („Talk It Over“) und die gegenseitige Belohnung durch „Herzen“ fördern die regelmäßige App-Nutzung (V12, V23, V26).
*   **Niedrige Einstiegshürde durch "Daily Refresh" (YouVersion):** Kuratierte Tages-Stories im Instagram-Format (Creator-Video, Tagesvers, interaktive Reflexionsfrage, Kurzgebet) erleichtern den täglichen spirituellen Einstieg (V5, V21, V26, V27).
*   **Brücke zur Offline-Welt (YouVersion):** Die „Events“-Funktion listet lokale Kirchengemeinden auf einer GPS-Karte auf und stellt deren Predigtnotizen und Liedtexte direkt zum Ausfüllen und Mitlesen in der App bereit (V6, V9, V10, V22).
*   **Atmosphärische Flexibilität (Hallow):** Nutzer loben die Möglichkeit, die Länge einer Audio-Meditationssitzung vor dem Start flexibel (5, 10 oder 15 Min.) anzupassen und die Hintergrund-Audiospur (Naturgeräusche, Choralgesang, Klaviermusik) stufenlos beizumischen (V16, V17).

### Beschwerden & Schwachstellen (YouVersion & Hallow)
*   **Mangelnde Vers-Navigation beim Einstieg (YouVersion):** Beim regulären Öffnen der Bibel springt die App standardmäßig nur zum Kapitelanfang. Der Nutzer muss bei langen Kapiteln mühsam bis zum gewünschten Vers scrollen (V18, V26). Die Direktnavigation über ein Vers-Zahlenraster lässt sich nur über einen tief in den Einstellungen versteckten Schalter („Show Verse Picker“) aktivieren (V18).
*   **Umständlicher Leseplan-Datumsfehler (YouVersion):** Tritt ein Nutzer einem Leseplan mitten im Jahr bei, zwingt die App ihn standardmäßig an Tag 1 (Januar-Lesung) zu starten. Die In-App-Verschiebung des Startdatums ist unstrukturiert gelöst und erfordert mühsame, unintutive Klick-Ketten über die Funktion „Catch Me Up“ (V24) oder veraltete Manipulationen der Handy-Systemzeit (V25).
*   **Fehlerhafte Bedienelemente (YouVersion):**
    *   *Versehentliches Auslösen:* Der Lese-Bildschirm reagiert überempfindlich; fast jede ungewollte Textberührung unterbricht den Lesefluss durch das Aufklappen der Vers-Markierungsleiste (V7).
    *   *Fehlerhafter Vollbildmodus:* Auf Android-Geräten wird im Vollbildmodus die schwarze System-Navigationsleiste nicht ausgeblendet, wodurch wertvolle Bildschirmfläche verschwendet wird (V20).
    *   *Audio-Schnittstellenfehler:* Die Audio-Wiedergabe stoppt beim Schließen der App teilweise nicht automatisch im Hintergrund weiter, sofern man nicht zuvor manuell auf Pause gedrückt hat (V10).
*   **Formatierungs- und Systemkonflikte (YouVersion):** Gelegentliche störende Formatierungsfehler im Bibeltext (z. B. fehlende Leerzeichen bei Wörtern wie „SelahHiggaion“ in V20 bei 11:56). Bei sehr großen System-Schriftarten überlappen zudem Textlisten in den App-Menüs unschön (V8).
*   **Verwirrender App-Store-Auftritt (YouVersion):** Die App wird im Marketing als „YouVersion“ beworben, heißt im App Store aber schlicht nur „Bible“ von „Life.Church“, was bei neuen Nutzern zu Verwirrung führt (V26).
*   **Technische Instabilitäten (Hallow):** FAQs des Supports weisen auf schwerwiegende Bugs hin, wie das Sperren von Premium-Inhalten trotz aktivem Abonnement, Abstürze nach einer Minute Gebet oder den Verlust ungespeicherter Tagebucheinträge bei automatischen System-Abmeldungen (V16).

---

## Empfehlungen für unsere App

*   **1. Dreistufiger Direkt-Selektor für Stellen:** Wir sollten bei der Navigation im Bibeltext standardmäßig die Kette *Buch → Kapitel → Vers* als einheitliches Raster anbieten. Das löst das von Testern bemängelte Problem, mühsam durch lange Kapitel scrollen zu müssen, um einen bestimmten Vers zu finden.
*   **2. Kalender-Wizard für Lesepläne:** Beim Starten eines Leseplans fragen wir den Nutzer direkt in einem übersichtlichen Dialog: „Wann möchtest du diesen Plan beginnen?“ (z. B. „Heute“, „Zum 1. Januar“ oder „Frei wählen“). Das verhindert jeglichen umständlichen Workaround zum Verschieben von Startdaten im Nachhinein.
*   **3. Erschütterungsfreie Vers-Auswahl:** Um das lästige und versehentliche Öffnen der Vers-Markierungsleiste beim Scrollen zu verhindern, führen wir eine feinfühligere Interaktionsgeste ein. Erst durch ein langes Drücken (Long Press) auf einen Vers oder über eine dedizierte Auswahltaste im Header wird der Bearbeitungsmodus für Markierungen, Bilder und Notizen gestartet.
*   **4. Seelsorgerischer Gefühls-Kompass:** Wir integrieren eine prominente Kategorie „Wie fühlst du dich heute?“ direkt im Suchbereich. Über Emojis oder prägnante Gefühlsbegriffe (z. B. einsam, gestresst, dankbar) leiten wir Nutzer direkt zu einer kuratierten Auswahl an aufbauenden Versen und passenden Leseplänen weiter.
*   **5. Integriertes Audio-Mitlesen mit Auto-Scroll:** Unsere optionale Vorlesefunktion sollte den aktuell gesprochenen Text synchron im Fließtext farblich hervorheben und den Bildschirm sanft mitscrollen. Zudem muss technisch garantiert sein, dass die Audiowiedergabe beim Schließen oder Minimieren der App augenblicklich und verlässlich beendet wird.
*   **6. Verlustfreies Offline-Tagebuch (Local-First):** Da Tagebucheinträge bei Verbindungsabbrüchen oft verloren gehen, speichern wir Notizen, Gebete und Journal-Einträge lokal auf dem Gerät des Nutzers ab (Local-First-Prinzip). Erst bei stabiler Internetverbindung erfolgt im Hintergrund die Synchronisation mit dem Benutzerkonto.
*   **7. Transparente Offline-Kommunikation:** Das Herunterladen von Bibelübersetzungen für die Offline-Nutzung sollte über ein klares, transparentes Zustimmungs-Pop-up gelöst werden, das dem Nutzer den genauen Speicherbedarf anzeigt, bevor der Download startet.
*   **8. Flexibler Sitzungs-Konfigurator für Audio:** Wenn wir eigene Andachten oder Meditationsübungen als Audio anbieten, sollte der Nutzer vor dem Start der Sitzung per Klick die Länge (z. B. 5, 10 oder 15 Minuten) sowie optionale, regelbare Hintergrundgeräusche (z. B. sanftes Klavierspiel oder Naturtöne) frei konfigurieren können.
*   **9. Kontext-Sensitiver Push-Schutz:** Wir verzichten auf pauschale Push-Abfragen direkt beim ersten App-Start. Stattdessen fragen wir Berechtigungen nur dann ab, wenn der Nutzer ein konkretes Feature aktiviert (z. B. eine tägliche Erinnerung für einen neu abonnierten Leseplan einrichtet).

---

## Lücken (was kein Video zeigt)

Die Video-Auswertungen weisen folgende Informationslücken auf, die in keinem der Clips visuell oder inhaltlich vorgeführt werden:

*   **Der Registrierungs-Fragebogen (Onboarding-Prozess) im Detail:** Kein Video zur YouVersion-App zeigt den tatsächlichen, visuellen Ablauf der Onboarding-Fragen nach persönlichen Vorlieben, Interessen oder dem spirituellen Hintergrund bei der Erstregistrierung (es wird stets nur die nackte Registrierungsmaske gezeigt oder der bereits vollständig angemeldete Zustand präsentiert).
*   **Administration von Gruppen-Leseplänen:** Es wird zwar gezeigt, wie man einen Leseplan mit Freunden startet, aber kein Video demonstriert die laufende Verwaltung einer solchen Gruppe (z. B. wie man Mitglieder nachträglich entfernt, den Lese-Administrator wechselt, den gemeinsamen Leseplan vorzeitig abbricht oder unangebrachte Kommentare im „Talk It Over“-Diskussions-Feed moderiert).
*   **Umgang mit hebräischen und griechischen Urtexten:** Keines der Videos zeigt die Einbindung oder das Aufrufen von linguistischen Werkzeugen wie Interlinearübersetzungen, Urtext-Analysen (Hebräisch/Griechisch) oder Strong-Nummern (dies wird in Video 26 ausdrücklich als fehlende Funktion der YouVersion-App kritisiert).
*   **Verbindung mit externen Smart-Devices:** Es gibt keinen Nachweis darüber, wie die Audio-Bibel- oder Meditations-Funktionen mit Smartwatches (z. B. Apple Watch) oder Smart-Home-Lautsprechern gekoppelt und gesteuert werden.
*   **Offline-Plan-Synchronisierung im Detail:** Obwohl das Herunterladen von Bibelübersetzungen gezeigt wird, fehlt die Vorführung, wie die App im reinen Offline-Modus mit Leseplänen agiert (z. B. ob abgehakte Tage offline im Profil lokal gesichert und beim nächsten Netzwerkkontakt fehlerfrei hochgeladen werden).
*   **Echter Bezahlvorgang in Hallow:** Obwohl in Video 17 die Bezahlseite mit den Tarifen gezeigt wird, wird der reale, zweistufige In-App-Bezahlvorgang oder das direkte Verwalten und Kündigen des Abonnements innerhalb der App in keinem Video demonstriert.
