# Wegbuch · Video 15: Digitales Fahrtenbuch - VIMCAR im Test

Link: https://www.youtube.com/watch?v=EE8ZXuCkPeM · Zweck: Abgleich Vimcar Test · ausgewertet 2026-12-14 19:00 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 52885 ein / 11662 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

# Video-Analyse: „Digitales Fahrtenbuch - VIMCAR im Test“
**Dokumentenpfad:** `docs/leitbild/videos/Wegbuch/`  
**Kontext:** Produktrecherche für das eigene App-Projekt „Wegbuch“ (Zweig `claude/fahrtenbuch-leitbild` / Stand: 14.12.2026). Diese Analyse dient dem Abgleich mit dem Vimcar-Test. Da App-Stores und Hilfeseiten gesperrt sind, dient dieses Video als Primärquelle für die Benutzeroberfläche.

---

## Steckbrief

*   **Länge:** 09:33 (09 Minuten, 33 Sekunden)
*   **Sprache:** Deutsch
*   **Art:** Review / App-Rundgang
*   **Sichtbares Datum / App-Fassung:** App-Version „v. 2.12.0 (1538)“ (08:20); die gezeigten Fahrten stammen aus dem Zeitraum Oktober/November 2019 (00:48, 04:34).
*   **Gerät:** iPhone (iOS) (00:05)
*   **Gezeigte App:** Vimcar (Fahrtenbuch-App)

---

## Prüfung

Die ersten drei sichtbaren Elemente zur Verifizierung des korrekten Videos:
1.  **00:00** – Ein sich drehendes rotes Quadrat auf schwarzem Hintergrund (Intro-Animation).
2.  **00:02** – Schriftzug „MEINTESTUMGEBUNG IT-LÖSUNGEN & MEHR“ im Intro.
3.  **00:05** – Der iOS-Startbildschirm mit einem VW-Hintergrundbild und drei App-Icons: „Vimcar“, „ryd“ und „We Connect Go“.

---

## Befunde

### Menüleiste (Zahl, Namen und Reihenfolge der Reiter)
Die App besitzt **keine klassische Menüleiste** mit Reitern am unteren Bildschirmrand. Die Navigation erfolgt stattdessen über ein Seitenmenü (Hamburg-Menü oben links, 05:18). Dieses Menü enthält **8 Einträge** in folgender Reihenfolge (05:18):
1.  „FAHRTENBUCH“ *(Fahrtenbuch)*
2.  „KOSTEN“ *(Kosten)*
3.  „EXPORT“ *(Export)*
4.  „STATISTIKEN“ *(Statistiken)*
5.  „FAHRZEUGE“ *(Fahrzeuge)*
6.  „MEIN PROFIL“ *(Mein Profil)*
7.  „FRAGEN & FEEDBACK“ *(Fragen & Feedback)*
8.  „FAHRZEUGSUCHE“ *(Fahrzeugsuche)*

### Startseite / Posteingang
*   **Aufbau:** 
    *   Die Startseite entspricht dem Menüpunkt „FAHRTENBUCH“ (00:23).
    *   In der Kopfzeile befinden sich von links nach rechts: Das Hamburg-Menü, die Statusanzeige der unkategorisierten Fahrten (z. B. „15 OFFEN“, 00:23), ein Ketten- bzw. Verbindungs-Symbol sowie ein Symbol für die Mehrfachauswahl („Auswahl aufteilen“, 03:17).
    *   Die Fahrten werden tagesweise gruppiert gelistet (z. B. „Montag, 28. Oktober“, 00:48).
    *   Eine Fahrt-Karte enthält die Start- und Endzeit (z. B. „17:49“, „17:05“), die Start- und Zieladresse (im Video verpixelt) sowie rechts ein Statussymbol (grauer Kreis mit drei Punkten für unkategorisierte Fahrten).
    *   Bereits kategorisierte Fahrten sind ausgegraut (00:56), während noch zu buchende Fahrten in kräftiger, schwarzer Schrift dargestellt werden (01:02).
*   **Schalter Auto-Erfassung:** Nicht im Video (die Fahrtaufzeichnung läuft automatisch über OBD-Hardware im Hintergrund).
*   **„Alle prüfen“:** Nicht im Video.
*   **Aktualisierung:** Über eine klassische Pull-to-Refresh-Geste von oben nach unten wird die Aktualisierung ausgelöst; dabei erscheint das Wort „Laden...“ (04:29).

### Ablauf „Fahrt erkannt → Mitteilung → Posteingang → Zweck wählen → Bestätigen“
Der Erhalt einer Push-Mitteilung direkt nach Fahrtende ist im Video **nicht zu sehen**. Die Klassifizierung im Posteingang erfolgt über drei unterschiedliche Wege:

#### Variante A: Wisch-Geste direkt in der Liste
1.  Der Nutzer wählt eine offene Fahrt in der Liste und wischt auf der Fahrt-Karte nach links (01:16) [1 Wischgeste].
2.  Drei Schnellwahl-Buttons werden sichtbar: Ein grünes Aktenkoffer-Symbol für Betriebsfahrten, graue Doppelpfeile für den Arbeitsweg und ein rotes Haus-Symbol für Privatfahrten (01:18).
3.  Der Nutzer tippt auf die gewünschte Kategorie, z. B. das rote Haus für eine Privatfahrt (01:56) [1 Tipp].
4.  Ein rotierender Ladekreis signalisiert die Verarbeitung (01:59). Die Fahrt wird ausgegraut und verbucht.
*Geschätzte Anzahl Tipps (Aktionen): 2 (1 Wischen, 1 Tippen).*

#### Variante B: Über die Detail- und Kartenansicht
1.  Der Nutzer tippt direkt auf eine Fahrt-Karte in der Liste (02:18) [1 Tipp].
2.  Es öffnet sich die Detailseite mit einer Karte, auf der Start und Ziel mit einer roten Luftlinie verbunden sind (02:20).
3.  Am unteren Bildschirmrand stehen vier Kategorien zur Auswahl: „Betriebsfahrt“, „Arbeitsweg“, „Privatfahrt“ und „Mischfahrt“ (02:39).
4.  Der Nutzer tippt auf die gewünschte Schaltfläche (z. B. „Privatfahrt“, 03:08) [1 Tipp]. Die App verbucht die Fahrt und wechselt automatisch zurück in die Listenansicht.
*Geschätzte Anzahl Tipps (Aktionen): 2.*

#### Variante C: Über die Mehrfachauswahl („Auswahl aufteilen“)
1.  Der Nutzer tippt oben rechts auf das Mehrfachauswahl-Symbol (03:17) [1 Tipp]. Die Kopfzeile färbt sich blau und zeigt den Text „Auswahl aufteilen“.
2.  Der Nutzer wählt eine oder mehrere Fahrten aus, indem er die Checkboxen auf der rechten Seite markiert (03:42) [X Tipps].
3.  Der Nutzer tippt unten auf die gewünschte Kategorie, z. B. „Privatfahrt“ (03:49) [1 Tipp].
4.  Eine Erfolgsmeldung „Alle ausgewählten Fahrten wurden erfolgreich kategorisiert“ erscheint (03:53).
*Geschätzte Anzahl Tipps (Aktionen): Mindestens 3.*

### Wisch-Einordnung (MileIQ)
Durch Wischen nach links auf einer Fahrt-Karte (01:16) wird ein farbiges Schnellmenü freigelegt:
*   **Grün:** Aktenkoffer-Symbol („Betriebsfahrt“)
*   **Grau:** Doppelpfeile („Arbeitsweg“)
*   **Rot:** Haus-Symbol („Privatfahrt“)  
Ein Wischen nach rechts wird im Video nicht demonstriert (nicht im Video).

### Fahrt von Hand
**Nicht im Video.** Es wird keine manuelle Erstellung oder Eingabe einer Fahrt gezeigt.

### Kilometerstand eintragen
*   Der Kilometerstand wird über das Seitenmenü unter „FAHRZEUGE“ (07:44) verwaltet.
*   Nach Auswahl des gewünschten Fahrzeugs (07:57) erscheint die Detailseite mit dem Punkt „Kilometerstand aktualisieren“ (mit Zahnrad-Symbol) sowie dem Hinweis auf den letzten Eintrag (z. B. „Letzter Eintrag: 39.297 km am 05.10.2019“, 07:57).
*   Die eigentliche manuelle Eingabe eines neuen Kilometerstands über ein Tastenfeld wird **nicht im Video** gezeigt.

### Bericht erstellen
Über den Menüpunkt „EXPORT“ (07:03) gelangt man zur Export-Schnittstelle:
*   **Filter/Eingabefelder:**
    *   „Fahrzeug“ (Auswahl des Fahrzeugs)
    *   „Senden an“ (E-Mail-Adresse)
    *   „Anschrift“ (Textfeld)
    *   „Format“: Steht standardmäßig auf „PDF“ (07:03). Eine Option für Excel ist **nicht im Video** zu sehen.
    *   „Zeitraum“: Steht auf „Individuell“ (07:03).
    *   „Von“ / „Bis“: Eingabe des Start- und Enddatums.
    *   Hinweistext: „Wir empfehlen das PDF-Format zur Weitergabe an die Finanzbehörden.“ (07:03).
    *   Grüner Button: „EXPORT“ (07:03).
*   **Vorschau:** Nicht im Video.
*   **Aussehen des PDF:** Das exportierte Dokument selbst ist **nicht im Video** zu sehen.
*   **Änderungsprotokoll:** Nicht im Video.

### Fahrzeuge / Orte / Arbeitszeiten
*   **Fahrzeuge:** Unter dem Menüpunkt „FAHRZEUGE“ (07:44) ist das aktive Fahrzeug gelistet. Über das „+“-Symbol (07:49) öffnet sich die Maske „FAHRZEUG AUSWÄHLEN“ mit der Aufforderung „Bitte legen Sie ein Profil für Ihr neues Fahrzeug an.“. Die Pflichtfelder sind „Marke“, „Modell“ und „Kennzeichen“ (07:50). In den Fahrzeugeinstellungen (07:57) finden sich Angaben zur „Stecker-ID“, dem aktuellen „Kilometerstand“ sowie Schalter für „Tankkarten“, „Benachrichtigungen“ und „Ortserkennung“ (07:57).
*   **Orte:** Keine eigene Ortsdatenbank sichtbar. Im Profil existiert jedoch ein Schalter für die „Umkreiserkennung“ (08:13).
*   **Arbeitszeiten:** Nicht im Video.

### Einstieg und Bezahlseite
*   **Setup / Einstieg:** Nicht im Video. Der Sprecher erwähnt nur mündlich (09:07), dass die Installation sehr einfach war und in seinem Blog nachgelesen werden kann.
*   **Bezahlseite / Stufen / Preise / Gratisgrenze:** Nicht im Video. Es wird lediglich eingangs erwähnt, dass der Tester die OBD-Hardware für eine 30-tägige Testphase kostenfrei nutzen durfte (00:26). Preise oder Tarifoptionen werden in der App nicht gezeigt oder genannt.

### Konto / Anmeldung
Unter „MEIN PROFIL“ (08:13) befindet sich im unteren Bereich die Rubrik „KONTO“ (08:19). Gezeigt werden:
*   Name des Kontoinhabers
*   E-Mail-Adresse („tobias.plagge@meintestumgebung.de“)
*   Ein maskiertes Passwortfeld
*   Die rote Schaltfläche „Logout“ (Abmelden)

### Stärken und Beschwerden
*   **Stärken:**
    *   **Dongle-Sicherheitswarnung (Diebstahl-/Werkstattschutz):** Sobald der OBD-Stecker aus dem Fahrzeug entfernt wird (z. B. bei Servicearbeiten), erhält der Nutzer sofort eine Push-Benachrichtigung und eine Aufforderung, dies zu prüfen (08:39).
    *   **Standortspeicherung:** Die App speichert den letzten bekannten Parkplatz des Fahrzeugs (08:55).
    *   **Automatisches Verrechnen (24-Stunden-Regel):** Nicht kategorisierte Fahrten werden nach 24 Stunden automatisch als Privatfahrt deklariert (04:09), um die steuerliche Konformität zu wahren. Diese können nachträglich vom Nutzer editiert werden.
    *   **Intelligente Routen-Kategorisierung:** Häufig gefahrene Strecken können so konfiguriert werden, dass sie zukünftig automatisch als Arbeitsweg oder Geschäftsweg verbucht werden (05:01).
    *   **Effiziente Massenverarbeitung:** Das Feature zur Mehrfachauswahl erleichtert das schnelle Kategorisieren zahlreicher Fahrten (03:17).
*   **Schwächen / Beschwerden:**
    *   **Eingeschränkte Kartendarstellung:** Auf der Detailkarte wird der Fahrtverlauf lediglich als direkte Luftlinie (rote gerade Linie) zwischen Start und Ziel dargestellt, anstatt den realen Straßenverlauf abzubilden (02:27).

---

## Was für unsere App wichtig ist

1.  **Masseneditierung als Kernfunktion:** Die Mehrfachauswahl („Auswahl aufteilen“) bei Vimcar (03:17) spart enorm viel Zeit. Für unsere App „Wegbuch“ sollten wir eine ähnliche Option anbieten, um Fahrten gesammelt als „privat“ oder „dienstlich“ zu markieren.
2.  **Die 24-Stunden-Automatisierung:** Die automatische Buchung als Privatfahrt nach 24 Stunden (04:09) sichert die finanzamtskonforme Erfassung, ohne dass der Nutzer täglich aktiv werden muss. Ein exzellenter Usability-Ansatz, den wir übernehmen sollten.
3.  **Schnelles Kategorisieren durch Wischen:** Das Wisch-Menü (01:16) mit eindeutigen Farbcodes (Grün für Dienstlich, Rot für Privat) ist intuitiv und beschleunigt den Workflow auf der Startseite im Vergleich zu MileIQ (wo nur in zwei Richtungen gewischt werden kann), da hier drei Optionen sofort wählbar sind.
4.  **Hardware-Überwachung:** Sollten wir jemals einen OBD-Stecker verwenden, ist eine Alarmierung bei Stecker-Entnahme (08:39) ein wichtiges Sicherheitsfeature für den Nutzer.
5.  **Realer Fahrtverlauf statt Luftlinie:** Die Darstellung als bloße Luftlinie (02:27) wird vom Tester negativ hervorgehoben. Für „Wegbuch“ sollten wir versuchen, den echten, gefahrenen Streckenverlauf auf der Karte zu visualisieren, um eine bessere Nachvollziehbarkeit zu gewährleisten.
6.  **Kosten- und Tankbelege direkt verknüpfen:** Die übersichtliche Belegerfassung unter „KOSTEN“ (05:47) mit Feldern für Tankstelle, Literanzahl, Preis pro Einheit und Belegfoto im Anhang ist ein sinnvolles Zusatzfeature, das das Fahrtenbuch sinnvoll ergänzt.
