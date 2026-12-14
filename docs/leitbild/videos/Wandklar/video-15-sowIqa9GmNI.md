# Wandklar (Schimmel) · Video 15: Schimmelprävention mit Home Assistant: Schimmel-Indikator

Link: https://www.youtube.com/watch?v=sowIqa9GmNI · Zweck: Vorbeugung Sensoren · ausgewertet 2026-12-14 18:32 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 46450 ein / 5219 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

## Steckbrief

* **Länge:** 08:25 (08 Minuten, 25 Sekunden)
* **Sprache:** Deutsch
* **Art:** Tutorial / Einrichtungsleitfaden (Rundgang durch die Konfiguration)
* **Sichtbares Datum oder App-Fassung:** Im Verlaufschart ist das Datum „2. Januar 2023“ zu sehen (07:05). App-Fassung: Home Assistant (Web-Oberfläche, Version nicht explizit genannt).
* **Gerät:** PC / Web-Browser
* **Gezeigte Apps:** Home Assistant (Web-Interface), Amazon (Web-Browser, 03:35), Google-Suche (Web-Browser, 04:05).

---

## Prüfung

Die ersten drei sichtbaren Dinge im Video zur Identifikation:
1. **00:00** – Der Sprecher Thomas Wiesner (bärtiger Mann mit Glatze) ist vor einer Holzwand mit einem R2-D2-Modell im Hintergrund zu sehen. Am linken unteren Rand wird sein Name und der Kanaltitel „THOMAS WIESNER – STEUER DEIN LEBEN“ eingeblendet.
2. **00:11** – Ein Intro-Bildschirm mit dem kreisförmigen Logo und dem Text „STEUER DEIN LEBEN – HOME ASSISTANT & SMART HOME“ auf dunklem Hintergrund.
3. **00:17** – Ein Webbrowser zeigt die offizielle Dokumentationsseite von Home Assistant mit der großen Überschrift „Mold Indicator“ (Schimmel-Indikator).

---

## Befunde

### Menüleiste
Die Menüleiste von Home Assistant ist als vertikale Seitenleiste am linken Bildschirmrand dargestellt (sichtbar ab 04:58). Sie enthält Symbole und folgende Reiter (von oben nach unten):
1. „Karte“ (Map)
2. „LAB Dashboard“ (Labor-Dashboard)
3. „Energie“ (Energy)
4. „Logbuch“ (Logbook)
5. „Verlauf“ (History)
6. „Kalender“ (Calendar)
7. „Medien“ (Media)
8. „To-do“
9. „Entwicklerwerkzeuge“ (Developer Tools)
10. „Einstellungen“ (Settings) – mit einem Zahnrad-Symbol versehen.
11. „Benachrichtigungen“ (Notifications)
12. Benutzerprofil „Thomas“ (ganz unten)

### Startseite von oben nach unten
Im Video wird direkt auf die Unterseite „Einstellungen“ gewechselt (04:59). Diese zeigt folgende Struktur von oben nach unten:
* Suchleiste („Einstellungen suchen“)
* „WallPanel“
* „Home Assistant Cloud“
* „Geräte & Dienste“ (Devices & Services)
* „Automatisierungen & Szenen“ (Automations & Scenes)
* „Bereiche, Labels & Zonen“ (Areas, Labels & Zones)
* „Add-ons“
* „Dashboards“
* „Sprachassistenten“ (Voice Assistants)
* „Tags“
* „System“
* „Über“ (About)

### Einstieg/Fragebogen Seite für Seite
*Nicht im Video.* (Es handelt sich um eine Systemkonfiguration in Home Assistant, es gibt keinen geführten Einstiegs-Fragebogen für Endnutzer).

### Hauptaufgabe Schritt für Schritt mit Zahl der Tipps
Die Hauptaufgabe ist die Einrichtung des „Mold Indicator“ (Schimmel-Indikators) als virtueller Sensor („Helfer“).

**Ablauf der Einrichtung (ab 04:58):**
1. **04:58** – Klick auf „Einstellungen“ in der linken Menüleiste.
2. **04:59** – Klick auf den Menüpunkt „Geräte & Dienste“.
3. **05:02** – Wechsel auf den oberen Reiter „Helfer“ (Helpers).
4. **05:04** – Klick auf den blauen Button unten rechts: „+ HELFER ERSTELLEN“ (+ Create Helper).
5. **05:06** – Auswahl des Typs „Schimmelindikator“ aus der Liste.
6. **05:30** – Eingabe des Namens: „Schimmelindikator Schlafzimmer“.
7. **05:47** – Eingabe des berechneten Kalibrierungsfaktors im Feld „Kalibrierungsfaktor“ (im Video: `1.3`).
8. **05:59** – Auswahl des Innentemperatur-Sensors: „Temperatur Schlafzimmer“.
9. **06:05** – Auswahl des Innen-Luftfeuchtigkeit-Sensors: „Luftfeuchtigkeit Schlafzimmer“.
10. **06:11** – Auswahl des Außentemperatur-Sensors: „Temperatur Garten“.
11. **06:24** – Klick auf „Anlegen“ / „Erstellen“ und Bestätigen mit „Fertig“.

**Gezählte Tipps im Video (insgesamt 4 Tipps):**
* *Tipp 1 (02:00):* Wenn der berechnete Wert an der Wand über 70 % liegt, sollte gelüftet werden, um die Schimmelgefahr zu senken.
* *Tipp 2 (03:15):* Zur präzisen Messung der Wandtemperatur (kritischer Punkt) sollte ein Infrarot-Thermometer verwendet werden.
* *Tipp 3 (04:05):* Man kann die mathematische Formel zur Kalibrierung einfach in die Google-Suchzeile eingeben, um das Ergebnis schnell berechnen zu lassen.
* *Tipp 4 (04:20):* Da in Home Assistant nur eine Nachkommastelle für den Kalibrierungsfaktor erlaubt ist, muss das Ergebnis mathematisch gerundet werden.

### Ergebnis/Fortschritt/Verlauf
* **Ergebnis-Vorschau (06:15):** Bereits während der Einrichtung wird im Konfigurationsfenster eine Live-Vorschau des berechneten Werts angezeigt (im Video: `70 %`).
* **Verlaufsgrafik (06:58 bis 07:34):** In der Detailansicht des erstellten Helfers wird ein Liniendiagramm („Verlauf“ / History) angezeigt. Es visualisiert den Schimmel-Indikator-Wert in Prozent über den Tagesverlauf (Werte schwanken im gezeigten Beispiel zwischen 49 % und 70 %).

### Einstellungen/Profil
*Nicht im Video.* (Abgesehen von der allgemeinen Einstellungsseite von Home Assistant wird kein spezifisches Nutzerprofil oder eine Kontoeinstellung gezeigt).

### Bezahlseite
* **Bezahlseite der App:** *Nicht im Video.* (Die gezeigte Software Home Assistant ist kostenfrei).
* **Hardware-Kosten (03:35):** Es wird eine Amazon-Produktseite eingeblendet. Gezeigt wird ein „Infrarot Thermometer, Eventek IR-Laser Thermometer“ zum Preis von `16,99 €` (inkl. Prime-Versandoption).

### Konto/Anmeldung
*Nicht im Video.* (Es wird lediglich der Benutzername „Thomas“ unten links in der Ecke ohne Anmeldeprozess eingeblendet).

### Stärken und Beschwerden
* **Stärken:**
  * **Präzision (01:11):** Die Berechnung basiert auf der physikalischen Tatsache, dass die relative Luftfeuchtigkeit an kalten Außenwänden höher ist als in der Raummitte.
  * **Verlaufskontrolle (06:31):** Der zeitliche Verlauf zeigt dem Nutzer genau, ob Lüftungsmaßnahmen oder Luftentfeuchter langfristig wirken.
* **Beschwerden / Hürden:**
  * **Komplexität (02:35):** Der Nutzer muss den Kalibrierungsfaktor über eine mathematische Formel selbst berechnen: `x = (Innentemperatur - Außentemperatur) / (kritischer Punkt Wand - Außentemperatur)`.
  * **Zusatz-Hardware erforderlich (03:14):** Um den „kritischen Punkt“ (Temperatur der Außenwand) exakt zu bestimmen, benötigt der Nutzer zwingend ein separates Infrarot-Thermometer.

---

## Was für unsere App wichtig ist

1. **Wand-spezifische Feuchtigkeitsberechnung statt nur Raumfeuchte:** Das Video verdeutlicht physikalisch, dass Schimmel an der kältesten Stelle (Außenwand) entsteht (01:15). Unsere App *Wandklar* muss dem Nutzer erklären, dass die gemessene Raumluftfeuchtigkeit (z. B. 61 %) nicht der realen Feuchtigkeit an der Wandoberfläche (z. B. 70 %) entspricht.
2. **Automatisierung des Kalibrierungsfaktors:** In Home Assistant muss der Nutzer den Faktor kompliziert selbst berechnen (02:35) und eingeben. Für *Wandklar* sollte die App diese Formel im Hintergrund unsichtbar lösen. Der Nutzer gibt nur die Temperaturen (innen, außen, Wand) ein, und die App kalibriert sich selbst.
3. **Umgang mit der Hardware-Hürde:** Da für die exakte Wandtemperatur ein Infrarot-Thermometer empfohlen wird (03:15), sollte unsere App entweder eine Schnittstelle/Empfehlung für günstige Messgeräte bieten oder eine Schätzfunktion integrieren (z. B. basierend auf Baujahr und Außentemperatur), wenn kein Messgerät vorhanden ist.
4. **Klare visuelle Grenze ab 70 %:** Ab 70 % relativer Feuchte an der Wand besteht Schimmelgefahr (02:00). Dieser kritische Schwellenwert muss in unserer App visuell sofort ins Auge springen (z. B. durch Farbwechsel von Grün auf Rot).
5. **Verlaufscharts zur Erfolgskontrolle:** Ein zeitlicher Verlauf (wie in 07:00 gezeigt) ist essenziell, damit der Nutzer sieht, ob sein Lüftungsverhalten den Schimmelindikator dauerhaft senkt.
