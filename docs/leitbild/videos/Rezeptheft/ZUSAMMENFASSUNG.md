# Leitbild aus Videos: Rezeptheft

Grundlage: 7 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:14 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

## Kurzurteil (3 Sätze)
ReciMe ist eine Rezept- und Wochenplaner-App, deren Hauptfokus auf dem automatisierten Importieren und Strukturieren von Rezepten aus Webseiten und sozialen Netzwerken (Instagram, TikTok) liegt. Die Anwendung verbindet Rezeptsammlungen in Kochbüchern mit einem chronologischen Wochenplan, automatisch nach Supermarktgängen sortierten Einkaufslisten und einem aktiven Schritt-für-Schritt-Kochmodus. Während der nahtlose Import-Ablauf gelobt wird, stehen harte Import-Limits im Gratis-Modell, die fehlende Zusammenfassung doppelter Zutaten und unübersichtliche Abo-Modelle in der Kritik.

---

## Menüleiste

Die Hauptnavigation befindet sich am unteren Bildschirmrand. Die gezeigten Oberflächen unterscheiden sich je nach App-Version und Aufnahmezeitraum: Die neueren Versionen (2026) verwenden eine 5-teilige Leiste mit zentralem Plus-Button, während einzelne Darstellungen abweichende Reiter zeigen.

| Position | Name original | Deutsch | Inhalt | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Cookbooks | Kochbücher | Rasteransicht aller Rezeptordner, Sammlungen und Suchfunktion | Video 1 (01:42), Video 2 (01:51), Video 5 (03:28), Video 7 (00:26) |
| 2 | Meal Plan | Wochenplan | Chronologische Listenansicht geplanter Mahlzeiten nach Tagen | Video 1 (01:42), Video 2 (01:51), Video 5 (04:59), Video 7 (00:26) *(In Video 4 auf Pos. 4: 03:09)* |
| 3 | + | Hinzufügen | Orangefarbener zentraler Plus-Button für Rezept-Import und Erstellung | Video 1 (01:42), Video 2 (01:51), Video 5 (03:28), Video 7 (00:26) *(In Video 4 auf Pos. 2: 00:20)* |
| 4 | Groceries / Shopping | Einkaufsliste | Nach Supermarktgängen gruppierte Zutatenliste | Video 1 (01:42: „Shopping“), Video 2 (01:51: „Groceries“), Video 5 (08:08), Video 7 (00:26) *(In Video 4 auf Pos. 3: 00:20)* |
| 5 | Profile / More | Profil / Mehr | Einstellungen, Import-Anleitungen, Community, Desktop-Link, Upgrade-Banner | Video 1 (01:42: „More“), Video 2 (01:51: „More“), Video 5 (04:57: „Profile“), Video 7 (00:18: „More“) |

**Widersprüche und Versionsabweichungen:**
* **Video 3 (00:10):** Zeigt in einem Web-Mockup eine abweichende 4-Reiter-Struktur: `Cookbooks | Meal plan | Groceries | Share`.
* **Video 4 (00:20, 03:09):** Zeigt eine neuere iOS-Ansicht mit einer reinen Icon-Leiste (ohne Textbeschriftung) in geänderter Reihenfolge: `Cookbooks (Lesezeichen) | + (Plus) | Groceries (Einkaufswagen) | Meal Plan (Kalender)`. Das Profil wird hier über ein Icon oben links aufgerufen.
* **Video 1 (01:42) vs. Video 2/5/7:** Video 1 benennt den vierten Reiter „Shopping“, während neuere Aufnahmen (Video 2, Video 5, Video 7) die Bezeichnung „Groceries“ verwenden.
* **Video 5 (04:57) vs. Video 1/2/7:** In Video 5 ist der fünfte Reiter direkt mit „Profile“ beschriftet, in den übrigen Fassungen mit „More“. Die neuere Fassung (Video 5) gilt.

---

## Startseite (von oben nach unten)

Beim Öffnen der App landet der Nutzer im Standard-Reiter „Cookbooks“ (Video 1 01:41, Video 2 01:51, Video 5 03:28, Video 7 00:26):

1. **Kopfzeile:** App-Logo „ReciMe“ oben links (Video 1 01:41) oder Profil-Icon (Video 4 03:19, Video 5 04:57) bzw. Suchfeld „Search recipe titles“ (Video 5 03:28, Video 7 00:40). Oben rechts befindet sich der Button „Subscribe“ (Video 1 01:41, Video 7 00:26).
2. **Hinweis- & Import-Banner:** Gelbes Banner mit dem Text „Import recipes faster 🚀 1 min tutorial“ (Video 1 01:41, Video 4 00:20, Video 7 00:26) sowie (im Gratis-Status) eine Anzeige des verbleibenden Import-Kontingents, z. B. „You have 7 imports remaining“ (Video 7 00:26) bzw. „8 smart imports left“ (Video 1 02:22).
3. **Filter-Leiste:** Schaltflächen zur Filterung nach „Ingredients“ (Zutaten), „Total time“ (Gesamtdauer) und der Sortier-Button „Sort“ (Video 5 03:28).
4. **Ordner-Raster:** Überschrift „Cookbooks“ (mit Dropdown-Auswahl). An erster Stelle steht eine gestrichelte Kachel „+ New cookbook“ zum Erstellen neuer Ordner (Video 1 01:41, Video 4 00:20, Video 5 03:28, Video 7 00:26). Es folgen Ordner-Kacheln mit Coverbild, Name (z. B. „Dinner“, „Breakfast“, „Sweets“, „Uncategorized“) und der Anzahl enthaltenen Rezepte („0 recipes“) (Video 1 01:41, Video 2 01:51, Video 4 00:20, Video 5 03:28).

---

## Kernabläufe

### Ablauf 1: Import aus Social Media / Browser über die Teilen-Funktion (Share Sheet)
*(Quellen: Video 2 01:34–02:02, Video 4 00:41–02:58, Video 5 03:01–03:10)*

1. **Rezept öffnen:** Beitrag/Reel/Webseite in Instagram, TikTok oder dem mobilen Browser (Safari) aufrufen. (Video 2 01:42, Video 4 00:41, Video 5 03:01)
2. **Teilen aufrufen:** Auf das Teilen-Symbol (Papierflieger / Pfeil) der jeweiligen App tippen. **[Tipp 1]** (Video 4 00:47, Video 5 03:01)
3. **ReciMe wählen:** Im iOS-Teilen-Menü („Share Sheet“) auf „Mehr“ und anschließend auf das App-Icon „ReciMe“ tippen. **[Tipp 2]** (Video 2 01:34, Video 4 00:55, Video 5 03:05)
4. **Automatische Extraktion:** ReciMe öffnet sich automatisch mit der Meldung „Importing...“. Das System liest Bild, Titel, Zutaten und Schritte aus. Fehlt der Text in einer TikTok-Caption, sucht ein KI-Fallback auf der verlinkten Website des Erstellers (Video 4 02:08). **[0 Tipps]** (Video 2 01:35, Video 5 03:08)
5. **Kochbuch wählen & Speichern:** In der erstellten Rezeptkarte optional auf „Select cookbook“ tippen, Zielordner wählen und auf „Save“ tippen. Erfolgt keine Ordnerauswahl, wird das Rezept automatisch im Ordner „Uncategorized“ abgelegt (Video 5 03:02). **[Tipp 3–4]** (Video 1 02:24, Video 4 01:01, Video 5 03:09)

*Gesamtzahl der Tipps:* Ca. 3 bis 4 Tipps.

### Ablauf 2: In-App Browser-Import (Direkt-Import aus der App)
*(Quelle: Video 1 01:44–02:30)*

1. Auf den zentralen Plus-Button „+“ in der unteren Menüleiste tippen. **[Tipp 1]** (Video 1 01:44)
2. Auf den Button „+ Add your first recipe“ tippen. **[Tipp 2]** (Video 1 01:46)
3. Im Dialog „Import recipe“ die Option „Browser“ auswählen. **[Tipp 3]** (Video 1 01:47)
4. Im integrierten Browser nach dem Rezept suchen und die Zielseite antippen. **[Tipp 4]** (Video 1 02:15–02:18)
5. Die generierte Rezeptkarte prüfen, ein Kochbuch wählen („Select cookbook“) und auf „Save“ tippen. **[Tipp 5]** (Video 1 02:20–02:28)

*Gesamtzahl der Tipps:* 5 Tipps.

---

## Weitere Bildschirme

### Aufbau der Rezeptseite
Die Rezeptansicht gliedert sich von oben nach unten wie folgt (Video 2 01:36, Video 4 01:01, Video 5 03:41, Video 7 00:47):
* **Kopfbereich:** Rezeptbild, Zurück-Button, Optionen/Drei-Punkte-Menü `...` (enthält: Edit, Share, Export PDF, Print, Delete) (Video 7 00:47, 00:52).
* **Titel & Quelle:** Rezeptname und Link zur Original-Website („Open website“) (Video 2 01:36, Video 5 03:41).
* **Schnell-Aktionsleiste:** Vier Icons direkt unter dem Titel: „Cookbooks“, „Meal Plan“, „Groceries“, „Share“ (Video 2 01:36, Video 5 03:41, Video 7 00:47).
* **Block „RECIPE NOTES“:** Vorbereitungs- und Kochzeit („Prep“, „Cook“), Sternebewertung („Your rating“) und Freitext-Notizen (Video 2 01:36, Video 5 03:41, Video 7 00:47).
* **Block „INGREDIENTS“:**
  * Portionen-Einstellung („Servings“) mit `+`/`-`-Schaltflächen (Video 2 01:36, Video 5 03:44, Video 7 00:47).
  * Button „Convert“ zur Umrechnung von Maßeinheiten (Video 2 01:36, Video 7 00:47).
  * Zutatenliste mit Mengenangaben und Checkboxen/Abhakkreisen (Video 1 02:22, Video 2 01:36, Video 7 00:47).
  * Button „Add to groceries“ (Video 4 03:00, Video 5 03:47).
* **Block „INSTRUCTIONS“ / „METHOD“:** Button „Start“ / „Cook step by step“ sowie nummerierte Zubereitungsschritte (Video 2 01:36, Video 5 03:47).
* **Block „NUTRITION“:** On-Demand-Button „Calculate nutrition“. Nach Bestätigung der Portionsgröße werden Gesamtkalorien sowie Makronährstoffe (Protein, Kohlenhydrate, Fett in Grammangaben) visualisiert (Video 4 01:14–01:25, Video 5 03:49).
* *Abweichung:* In älteren/anderen App-Demonstrationen (Video 2, Video 7) wird der Nährwertblock auf der Detailseite nicht angezeigt. Die neuere Fassung (Video 4, Video 5) zeigt die Nährwertberechnung auf Anforderung.

### Kochmodus
* Wird über „Start“ (Video 2 01:39) bzw. „Cook step by step“ (Video 5 03:47) gestartet.
* Öffnet eine ablenkungsfreie Vollbildansicht fokussiert auf einzelne Schritte („Step X of Y“) mit einem Fortschrittsbalken oben und einem „Next“-Button unten (Video 2 01:39).
* Hält die Bildschirmsperre des Smartphone-Displays während des Kochens aktiv („keeps phone awake“) (Video 5 05:50, Video 6 01:41).

### Wochenplan (Meal Plan)
* **Format:** Chronologische vertikale Tagesliste mit Datumsnavigation oben (`< Datum - Datum >`) (Video 2 01:57, Video 3 00:39, Video 4 03:11, Video 5 04:59).
* **Mahlzeiten & Farbleitsystem:** Rezepte sind den Tagen zugewiesen und farblich nach Mahlzeit-Typen kategorisiert: Gelb = Breakfast, Blau = Lunch, Violett/Lila = Dinner, Orange = Snack (Video 3 00:39, Video 5 07:05–07:18).
* **Rezept hinzufügen:** Über ein Plus-Symbol `+` neben dem jeweiligen Tag im Wochenplan oder direkt aus der Rezeptdetailseite über den Button „Meal Plan“ (Video 2 01:57, Video 3 00:39, Video 4 03:11, Video 5 06:47).

### Einkaufsliste (Groceries)
* **Aufbau:** Kopfbereich mit Karten der verknüpften Rezepte, aus denen die Liste generiert wurde (Video 2 01:54, Video 3 02:54, Video 5 08:08).
* **Gänge / Kategorien:** Zutaten werden automatisch nach Supermarktgängen sortiert („Sort by Aisle“): z. B. „FRESH PRODUCE“, „MEAT & SEAFOOD“, „DAIRY, EGGS & FRIDGE“, „HERBS & SPICES“, „PANTRY“ (Video 2 01:54, Video 3 02:54, Video 4 03:10, Video 5 08:08).
* **Abhaken:** Checkboxen/Kreise rechts oder links neben den Zutaten (Video 2 01:54, Video 3 02:54, Video 4 03:10, Video 5 08:08).
* **Zusammenfassen gleicher Zutaten:** **Fehlt in der App.** Identische Zutaten aus verschiedenen Rezepten werden nicht automatisch addiert, sondern stehen mehrfach als separate Einträge auf der Liste (Video 3 01:55–02:22, Video 6 01:50–01:56).
* **Online-Bestellung:** Button „Order online“ leitet die Einkaufsliste direkt an Lieferdienste/Supermärkte (z. B. Instacart, Aldi, Kroger, Walmart, Target) weiter (Video 5 08:08, 09:26).

### Kochbücher (Cookbooks)
* Kachel-Raster im ersten Reiter mit Vorschaubild, Ordnernamen („Dinner“, „Breakfast“, „Uncategorized“) und der Anzahl enthaltener Rezepte (Video 1 01:41, Video 2 01:51, Video 4 00:20, Video 5 03:28).
* Erstellen neuer Ordner über die Kachel „+ New cookbook“ (Video 1 01:41, Video 4 00:20, Video 5 03:28, Video 7 00:26).
* Scan-Funktion zum Fotografieren und Digitalisieren gedruckter Kochbuchseiten via OCR (Video 3 01:02–01:16).

### Profil
* Erreichbar über den Reiter „Profile“/„More“ (Video 1 01:42, Video 5 04:57, Video 7 00:18) oder das Icon oben links (Video 4 03:19).
* Enthält: Profilbearbeitung („Edit profile“), Upgrade-Banner („ReciMe Plus“), „Trending recipes“ (beliebte Community-Importe), „Add shortcut“, „Import guides“, Desktop-Version-Link, Freunde einladen, Hilfe, Einstellungen und App-Versionsnummer (z. B. v4.0.0 / v4.0.4) (Video 4 03:19, Video 5 04:57, Video 6 00:46, Video 7 00:18).

---

## Einstieg und Bezahlseite

### Einstieg / Onboarding (Fragebogen)
Der Fragebogen wird direkt nach dem ersten App-Start durchlaufen (Video 1 00:21–01:33, Video 2 01:01–01:28):
1. **Willkommen & Social Proof:** „Welcome to ReciMe“ und Hinweis „We've helped 5+ million cooks“ (Video 1 00:21, 00:24).
2. **Abfragen:** Zielen („Eat healthier“, „Save money“, „Plan meals“) (Video 1 00:26, Video 2 01:01), Rezeptquellen (Video 1 00:41, 00:55), Kochhäufigkeit pro Woche („1-2“, „3-4“, „5-6“, „7+“) (Video 1 00:47, Video 2 01:07), Ernährungsform („Vegetarian“, „High-protein“, etc.) (Video 1 00:51), Alter (Video 1 01:17) und bisherige Organisation (Video 1 01:18).
3. **Erinnerung & Erst-Import:** iOS-Berechtigungsabfrage für Erinnerungen vor Testende (Video 1 01:28) und Aufforderung zum ersten Rezept-Import mit Überspringen-Option („Skip“) (Video 2 01:10).

### Bezahlseite, Preise und Gratis-Grenzen
Die Paywall erscheint im Anschluss an den Fragebogen (Video 1 01:34) oder beim Überschreiten des Import-Limits (Video 1 02:22).

* **Testzeitraum:** Standardmäßig 7 Tage kostenlose Testphase („7-Day Free Trial“) (Video 1 01:34, Video 3 03:07, Video 4 03:28, Video 6 01:58). In Video 4 (03:29) wird alternativ eine 30-Tage-Testphase für 1,99 USD gezeigt.
* **Preise & Stufen (Widersprüche nach Quellen):**
  * *Video 1 (2026):* Standard-Abo $ 4,99 / Monat bzw. $ 59,99 / Jahr (01:34). Nachfolgendes Rabatt-Popup („One Time Offer - 75% OFF FOREVER“): Jahresabo für $ 29,99 ($ 2.50/Monat) (01:36).
  * *Video 3 (2026):* $ 60 / Jahr (entspricht $ 5 / Monat) (01:40).
  * *Video 4 (2026):* 7-Tage-Test mit $ 34,99 / Jahr danach; 30-Tage-Test für $ 1,99; Monatsabo $ 7,99 / Monat (03:28–03:33).
  * *Video 5 (2026):* $ 59,99 / Jahr für Premium (04:07).
  * *Video 6 (2025):* Jahresabonnement für $ 60 / Jahr ($ 5 / Monat) (01:58, 02:22).
  * *Einordnung:* Der reguläre Standard-Jahrespreis liegt einheitlich bei ca. **$ 59,99 – $ 60,00 / Jahr** ($ 4,99 – $ 5,00 / Monat), wobei in der App dynamische Rabatt-Angebote ($ 29,99 oder $ 34,99 / Jahr) ausgespielt werden.
* **Gratis-Grenze (Widersprüche nach Quellen):**
  * *Video 1 (02:22):* Zeigt ein Kontingent von „8 smart imports left“.
  * *Video 3 (01:28):* Nennung von insgesamt 5 kostenlosen Importen („5 imports total“).
  * *Video 5 (04:16):* Mündliche Angabe: Begrenzung auf ca. 5 bis 6 Rezepte pro Monat.
  * *Video 7 (00:26):* Anzeige „You have 7 imports remaining“.
  * *Einordnung:* Die Gratis-Version ist strikt kontingentiert (zwischen 5 und 8 Importen insgesamt bzw. pro Monat). Bei Überschreitung wird der Import gesperrt.

---

## Stärken und Beschwerden laut Videos

### Stärken
1. **Nahtloser Social-Media- & Web-Import:** Rezept-Extraktion aus Instagram, TikTok und Webseiten über das Share Sheet ohne manuelles Abtippen (Video 2 01:34, Video 4 00:41, Video 5 03:01).
2. **KI-Fallback bei fehlenden Captions:** Automatisches Auslesen der Ersteller-Website, falls im Social-Media-Text kein Rezept steht (Video 4 02:08).
3. **Display-Aktivierung im Kochmodus:** Der Schritt-für-Schritt-Kochmodus verhindert das Erlöschen des Bildschirms beim Kochen („keeps phone awake“) (Video 5 05:50, Video 6 01:41).
4. **Supermarkt-Gang-Kategorisierung:** Automatisches Sortieren der Einkaufsliste nach Abteilungen („Fresh Produce“, „Dairy“, „Pantry“) (Video 2 01:54, Video 4 03:10, Video 5 08:08).
5. **Farbliches Mahlzeiten-Leitsystem:** Farbcodierung im Wochenplan (Frühstück, Mittag, Abend, Snack) sorgt für visuelle Klarheit (Video 5 07:05).
6. **Integrierter Browser:** Ermöglicht die Suche und den Import von Rezepten direkt in der App (Video 1 02:14).
7. **Buch-Scan-Funktion:** Digitalisierung gedruckter Kochbücher via Kamera/OCR (Video 3 01:02).

### Beschwerden / Schwächen
1. **Keine Zusammenfassung doppelter Zutaten:** Gleiche Zutaten aus mehreren Rezepten werden auf der Einkaufsliste **nicht** aufaddiert, sondern mehrfach untereinander aufgeführt (Video 3 01:55, Video 6 01:50).
2. **Fehlende Auto-Synchronisation:** Wochenplaner und Einkaufsliste synchronisieren sich nicht automatisch; Rezepte müssen manuell zur Einkaufsliste hinzugefügt werden (Video 3 01:55, Video 6 01:59).
3. **Harte Import-Sperre im Free-Tier:** Geringe Gratis-Importe (5–8 Rezepte) erzeugen Nutzungsdruck und Frust (Video 1 02:22, Video 3 01:28, Video 6 01:46).
4. **Zahlungsdaten-Pflicht & Kündigungsprobleme:** Kreditkartenpflicht ab Tag 1 der 7-Tage-Testphase und von Nutzern kritisierte Kündigungshürden (Video 3 02:42–03:07).
5. **Fehlende Sprachübersetzung:** Importierte fremdsprachige Beiträge werden nicht automatisch in die Nutzersprache übersetzt (Video 4 02:52).
6. **Langes Onboarding:** Der Erstbefragungs-Flow wird stellenweise als zu lang und aufdringlich empfunden (Video 6 02:05).

---

## Empfehlungen für unsere App

1. **Automatische Zutaten-Aggregation erzwingen:** Gleiche Zutaten aus unterschiedlichen Rezepten auf der Einkaufsliste zwingend mathematisch zusammenrechnen und konsolidieren (Lösung der Hauptbeschwerde aus Video 3 & 6).
2. **Nahtlose Wochenplan-Einkaufslisten-Kopplung:** Rezepte, die im Wochenplan eingetragen werden, automatisch auf Wunsch in die Einkaufsliste übernehmen, ohne dass ein manueller Kopiervorgang nötig ist.
3. **Integrierte Rezept-Übersetzung:** Beim Import fremdsprachiger Beiträge eine automatische Übersetzung der Zutaten und Zubereitungsschritte in die App-Sprache anbieten.
4. **Auffang-Ordner für schnelle Imports:** Importierte Rezepte primär in einem Standard-Ordner („Unkategorisiert“) ablegen, damit der Lesefluss beim Durchstöbern von Social-Media-Inhalten nicht unterbrochen wird.
5. **Farbcodiertes Mahlzeitensystem übernehmen:** Farbige Tags für Frühstück, Mittagessen, Abendessen und Snacks im Wochenplan zur schnellen visuellen Orientierung nutzen.
6. **Bildschirm-Aktivierung im Kochmodus:** Für die Vollbild-Kochansicht die automatische Displaysperre des Betriebssystems deaktivieren.
7. **Schnell-Aktionsleiste am Rezept:** Wichtige Aktionen (Wochenplan, Einkaufsliste, Teilen, Kochmodus) direkt unter dem Rezepttitel als Ein-Klick-Icons bereithalten.
8. **Transparente Gratis-Grenze ohne Sperre:** Statt einer harten Import-Sperre nach 5 Rezepten ein dauerhaft nutzbares Basiskontingent bereitstellen und Zusatzfunktionen (z. B. Nährwertberechnung oder unbegrenzte KI-Scans) als Premium kennzeichnen.

---

## Lücken (was kein Video zeigt)

* **Nährwert-Import im Standard-Ablauf:** Keines der Videos zeigt eine automatische Extrahierung von Nährwertdaten direkt beim Web-/Social-Media-Import (Nährwerte werden nur nachträglich per KI-Button berechnet).
* **Live-Zusammenführung von Zutaten:** Kein Video zeigt eine funktionierende automatische Aufsummierung identischer Zutaten auf der Einkaufsliste (wird in den Videos 3 und 6 explizit als fehlendes Feature benannt).
* **Manuelle Neuanordnung von Supermarkt-Gängen:** Die Anpassung oder benutzerdefinierte Sortierung der Einkaufslisten-Kategorien wird in keinem Video vorgeführt (in Video 6 als starr kritisiert).
* **Praktische Ausgabe von PDF-Exports:** Die Option „Export PDF“ bzw. „Print“ wird zwar im Menü gezeigt (Video 7 00:52), die Ausführung oder das visuelle Ergebnis einer PDF-Datei wird jedoch in keinem Video demonstriert.
