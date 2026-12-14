# Flug-Tracker · Video 36: Mobile tutorial: using Flightradar24 filters

Link: https://www.youtube.com/watch?v=Lm0WlmT5UkE · Zweck: Nr. 2 Flightradar24: Filter in 60 Sekunden, Handy · ausgewertet 2026-12-14 19:12 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 6211 ein / 8491 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die strukturierte Auswertung des bereitgestellten Videos gemäß Ihren Vorgaben für das Projekt-Repository.

**Ablagepfad:** `docs/leitbild/videos/Startbahn/video_36_flightradar24_filters.md`

---

## Steckbrief

*   **Länge:** 01:00 Minute (60 Sekunden)
*   **Sprache:** Englisch
*   **Art:** Tutorial (Mobile Tutorial / Schnellanleitung)
*   **Sichtbares Datum / App-Fassung:** Keine Versionsnummer oder Datumsangabe direkt im Video sichtbar (nicht im Video). Die Uhrzeit auf dem Smartphone-Display zeigt dauerhaft "8:02" (00:00).
*   **Gerät:** iPhone (sichtbar an der typischen Notch am oberen Bildschirmrand und der iOS-Tastatur).
*   **Gezeigte App:** Flightradar24.

---

## Prüfung

Die ersten drei sichtbaren Elemente im Video zur eindeutigen Identifikation:
1.  **00:00** – Eine interaktive 2D-Weltkarte, fokussiert auf Nordamerika, dicht besiedelt mit gelben Flugzeugsymbolen.
2.  **00:00** – Eine obere Suchleiste mit dem Text „AR“ (Augmented Reality) links und „Search Flightradar24“ (Suche Flightradar24) in der Mitte.
3.  **00:00** – Die untere Menüleiste mit fünf Icons: „Map“ (Karte), „Follow“ (Folgen), „Filters“ (Filter), „Alerts“ (Warnungen) und „Playback“ (Wiedergabe).

---

## Befunde

### Menüleiste
*   **Obere Menüleiste (00:00):** Besteht aus drei Elementen. Ganz links ein kreisrundes Symbol „AR“ (Augmented Reality), mittig das Suchfeld „Search Flightradar24“ (Suche Flightradar24) mit einer Lupe, ganz rechts ein goldenes Profilbild-Icon für das Benutzerkonto.
*   **Untere Menüleiste (00:00):** Besteht aus genau 5 Reitern in folgender Reihenfolge von links nach rechts:
    1.  „Map“ (Karte) – aktiv/weiß hervorgehoben
    2.  „Follow“ (Folgen) – inaktiv
    3.  „Filters“ (Filter) – inaktiv, trägt eine kleine rote „0“ als Badge für aktive Filter
    4.  „Alerts“ (Warnungen) – inaktiv
    5.  „Playback“ (Wiedergabe) – inaktiv

### Startseite von oben nach unten (00:00)
1.  **iOS-Statusleiste:** Uhrzeit „8:02“ ganz links, Empfangsstärke und Akku-Symbol ganz rechts.
2.  **Obere Menüleiste:** (AR-Button, Suchschlitz, Profil-Icon).
3.  **Kartenbereich:** Eine vollflächige, zoombare 2D-Karte mit blauen Gewässern und hellgrünen Landmassen, auf der sich hunderte gelbe Flugzeug-Icons befinden.
4.  **Karten-Overlays:** Auf der linken Seite befindet sich ein Fadenkreuz-Symbol zur Ortung des Nutzers. Unten rechts über der Menüleiste befindet sich ein runder Button mit drei Punkten „...“ (weitere Kartenoptionen).
5.  **Untere Menüleiste:** (Die 5 Haupt-Reiter).

### Einstieg / Fragebogen Seite für Seite
*   **Nicht im Video:** Das Video startet direkt auf der aktiven Karte. Ein Onboarding, Login-Screen oder ein Fragebogen wird nicht gezeigt.

### Hauptaufgabe: Filter anwenden, kombinieren und speichern (Schritt für Schritt)
Die Kernaufgabe wird in folgenden Einzelschritten durchgeführt (insgesamt **6 wertvolle Tipps/Hinweise** im Video enthalten):

*   **Schritt 1 (00:02):** Der Nutzer tippt unten auf das Symbol „Filters“ (Filter). Ein halbes Overlay (Bottom-Sheet) schiebt sich nach oben. Es enthält die zwei Reiter „Filter“ (aktiv) und „Saved filters“ (Gespeicherte Filter) sowie die Parameter „AIRLINE“, „AIRCRAFT“, „AIRPORT“, „REGISTRATION“, zwei Schieberegler für „ALTITUDE“ und „SPEED“ sowie die Sektion „APPEARANCE“.
*   **Schritt 2 (00:03):** Tippen auf das Feld „AIRLINE“ (Fluggesellschaft). Es öffnet sich das Menü „Filter by airline“ (Nach Fluggesellschaft filtern) mit einem Suchschlitz „Enter ICAO code“ (ICAO-Code eingeben) und einer alphabetischen Liste aller Fluggesellschaften inklusive Logos.
    *   *Tipp 1 (00:06):* Man muss nicht zwingend den exakten ICAO-Code kennen, sondern kann die Fluggesellschaft auch einfach per Freitext aus der Liste heraussuchen.
*   **Schritt 3 (00:08):** Der Nutzer gibt über die Tastatur „AAL“ ein, wählt „American Airlines“ aus und tippt unten rechts auf den blauen Button „Apply“ (Anwenden) (00:10).
*   **Schritt 4 (00:12):** Die Karte schließt das Filtermenü und zeigt sofort ausschließlich Flugzeuge von American Airlines an.
*   **Schritt 5 (00:14):** Der Nutzer öffnet das Filtermenü erneut, tippt unten links auf „Clear“ (Löschen) und wählt „AIRCRAFT“ (Flugzeug) aus. Aus der Liste wählt er die „Airbus A220 family“ aus (was den Code `BCS1,BCS3` einfügt) (00:16) und tippt auf „Apply“ (00:21). Die Karte filtert nun live nur noch diese Flugzeugtypen (00:22).
*   **Schritt 6 (00:23):** Der Filter wird zurückgesetzt. Tippen auf „AIRPORT“ (Flughafen). Der Nutzer sucht nach dem IATA-Code „FCO“ und wählt „Rome Leonardo da Vinci Fiumicino Airport“ aus (00:27).
    *   *Tipp 2 (00:29):* Unter dem ausgewählten Flughafen erscheinen drei Buttons: „Inbound“ (Ankommend), „Outbound“ (Abfliegend) und „Both“ (Beide). Der Nutzer kann die Flugrichtung somit exakt eingrenzen (gezeigt wird das Durchwechseln der Optionen).
*   **Schritt 7 (00:33):** Zurücksetzen des Filters. Tippen auf „REGISTRATION“ (Registrierung).
    *   *Tipp 3 (00:35):* Man kann auch nur Fragmente einer Registrierung eingeben. Der Sprecher gibt „D-“ ein, um gezielt alle in Deutschland registrierten Flugzeuge zu filtern. Nach dem Klick auf „Apply“ (00:39) sind nur noch deutsche Flugzeuge sichtbar (00:40).
*   **Schritt 8 (00:42):** Filterung nach Flughöhe („ALTITUDE“). Der Nutzer zieht den linken Schieberegler von 0 auf „42,000 ft“ (42.000 Fuß) hoch, während das Maximum bei „65,000 ft“ bleibt.
    *   *Tipp 4 (00:45):* Durch das Filtern auf eine sehr hohe Flughöhe (über 40.000 Fuß) lassen sich auf der Karte fast ausschließlich Privatjets isolieren (gezeigt am Beispiel einer selektierten „Bombardier Global 6000“ bei 00:46).
*   **Schritt 9 (00:47):** Filterung nach Geschwindigkeit („SPEED“). Der Sprecher verweist darauf, dass dies analog zur Flughöhe über den Schieberegler funktioniert.
*   **Schritt 10 (00:49):** Filter kombinieren und speichern.
    *   *Tipp 5 (00:49):* Jede beliebige Kombination der obigen Filter ist gleichzeitig anwendbar.
    *   *Tipp 6 (00:53):* Der Nutzer gibt unter Airline „UAL“ (United Airlines) ein und tippt unten links auf den gelblichen Button „Save & Apply“ (Speichern & Anwenden). Im Popup „Save filter“ (Filter speichern) gibt er im Feld „Filter name“ den Namen „united“ ein und bestätigt mit „Save“ (00:55).
*   **Schritt 11 (00:56):** Der gespeicherte Filter ist nun im Reiter „Saved filters“ (Gespeicherte Filter) abgelegt, mit dem Label „united - ACTIVE“ (united - AKTIV) versehen und kann dort über ein Kontrollkästchen jederzeit ein- oder ausgeschaltet werden.

### Ergebnis / Fortschritt / Verlauf
*   **Visuelles Feedback:** Sobald ein Filter aktiv ist, ändert sich die rote Zahl im Badge auf dem „Filters“-Button in der unteren Menüleiste von „0“ auf die entsprechende Anzahl aktiver Filter (im Video sichtbar als „1“ bei aktivem United-Filter bei 00:58).
*   **Einfaches Zurücksetzen:** Über den Button „Clear“ (Löschen) unten links im Filtermenü lassen sich alle gesetzten Parameter mit einem Klick entfernen (00:57).

### Einstellungen / Profil
*   **Nicht im Video:** Außer dem goldenen Profil-Icon oben rechts auf der Karte (00:00) wird kein Einstellungsmenü oder Benutzerprofil im Video geöffnet oder erklärt.

### Bezahlseite (Gratis vs. Pro)
*   **Nicht im Video:** Es wird keine Bezahlseite gezeigt. Es gibt keine Informationen zu Preisen, Abostufen, Testzeiträumen oder Gratis-Grenzen.

### Konto / Anmeldung
*   **Nicht im Video:** Es wird kein Registrierungs- oder Anmeldevorgang gezeigt.

### Stärken und Beschwerden
*   **Stärken:**
    *   **Echtzeit-Aktualisierung (00:12):** Die Karte reagiert extrem schnell auf Filteränderungen.
    *   **Flexible Eingabe (00:06, 00:35):** Die Suche akzeptiert sowohl ICAO/IATA-Codes als auch ausgeschriebene Namen oder Teilstrings (wie Länderpräfixe bei Registrierungen).
    *   **Intuitive Schieberegler (00:43):** Für kontinuierliche Werte wie Höhe und Geschwindigkeit sind visuelle Slider vorhanden, die Feineinstellungen erlauben.
    *   **Speicherfunktion (00:56):** Einmal konfigurierte Suchen müssen nicht neu eingegeben werden, sondern sind im Tab „Saved filters“ dauerhaft per Checkbox an- und abschaltbar.
*   **Beschwerden:** Keine Beschwerden im Video vorhanden. Der Sprecher beschreibt das Feature als nützlich und unterhaltsam („not only useful but quite fun as well“ bei 00:01).

---

## Was für unsere App wichtig ist

Folgende Erkenntnisse und Muster sollten für das eigene Flug-Tracker-Projekt (Leitbild-Entwicklung) berücksichtigt werden:

1.  **Kontextsensitives Bottom-Sheet:** Das Filtermenü sollte sich als halbes Overlay von unten über die Karte schieben. Der Nutzer behält so das Gefühl, die Karte nicht verlassen zu haben, und sieht sofort die räumlichen Auswirkungen im Hintergrund.
2.  **Filter-Status im Hauptmenü (Badges):** Unbedingt einen numerischen Badge auf dem Filter-Icon in der Haupt-Menüleiste implementieren (z. B. eine rote „1“ bei einem aktiven Filter). Nutzer vergessen oft, dass sie Filter aktiv haben, und wundern sich über eine leere Karte.
3.  **Logische Weichen für Flughäfen:** Das Feature, an einem Flughafen explizit nach „Inbound“ (Ankommend), „Outbound“ (Abfliegend) oder „Both“ (Beide) zu filtern, erhöht den Nutzwert für Spotter und Abholer massiv und ist einfach umzusetzen.
4.  **Teilstring-Suche bei Registrierungen:** Dem Nutzer erlauben, auch unvollständige Registrierungen (z. B. nur den Ländercode „D-“ oder „N-“) einzugeben, um Gruppen von Flugzeugen zu filtern.
5.  **Schnell-Löschtaste („Clear All“):** Ein prominenter, immer erreichbarer Button im Filtermenü, um alle Filter sofort zurückzusetzen, ist essenziell für die Usability.
6.  **Kombinieren und Benennen:** Die Möglichkeit, Filter nicht nur temporär anzuwenden, sondern sie mit einem individuellen Namen abzuspeichern (z. B. „Urlaubsflieger“ oder „Lieblings-Airlines“), schafft eine starke Nutzerbindung.
