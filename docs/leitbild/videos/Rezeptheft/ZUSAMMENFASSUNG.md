# Leitbild aus Videos: Rezeptheft

Grundlage: 35 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:18 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Rezeptheft-App

**Ablage-Pfad:** `docs/leitbild/videos/Rezeptheft/`

---

## ## Kurzurteil (3 Sätze)
Die untersuchte App ReciMe fungiert als zentraler, hochgradig spezialisierter Rezept-Organizer, dessen größte Stärke im unkomplizierten Importieren von Kochideen direkt aus sozialen Medien und Web-Browsern liegt. Während nützliche Komfortfunktionen wie die automatische Gang-Sortierung der Einkaufsliste und der ablenkungsfreie Kochmodus überzeugen, erzeugen Schwächen bei der automatischen Zutatenkonsolidierung und sehr aufdringliche Registrierungs- sowie Bewertungsabfragen Frust bei den Anwendern. Im Vergleich zu Branchen-Benchmarks wie Paprika 3 oder Pestle zeigt das System eine hohe funktionale Bandbreite, muss jedoch in puncto Design-Minimalismus und datenbasierter Synchronisation optimiert werden.

---

## ## Menüleiste (Tabelle: Position, Name original, deutsch, Inhalt; Quelle Video-Nr.)

In den verschiedenen Versionen und Plattformen der App existieren widersprüchliche Angaben zur Struktur der Navigationsleiste. Die aktuellste Fassung aus dem Jahr 2026 zeigt eine 5-teilige Fußzeile auf Mobilgeräten.

| Position | Name original | Name deutsch | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| 1 (links) | Cookbooks | Kochbücher | Übersicht aller eigenen Rezeptordner und Sammlungen im Kachel-Design. | Video 1 (01:42), Video 2 (01:51), Video 5 (03:28) |
| 2 | Meal Plan / Plan / Planner | Wochenplan | Chronologische Tagesübersicht der geplanten Mahlzeiten. | Video 1 (01:42), Video 5 (04:59), Video 11 (00:34), Video 13 (01:38) |
| 3 (Mitte) | + | Hinzufügen / Import | Zentraler, farblich hervorgehobener Aktionsknopf zum Importieren oder Erstellen von Rezepten. | Video 1 (01:42), Video 2 (01:51), Video 5 (03:28) |
| 4 | Groceries / Shopping / Grocery List | Einkäufe / Einkaufsliste | Liste der benötigten Zutaten, automatisch nach Supermarktgängen vorsortiert. | Video 2 (01:51) / Video 1 (01:42) / Video 4 (03:09) |
| 5 (rechts) | More / Profile | Mehr / Profil | Profilbereich, Einstellungen, Community-Trends und Hilfe. | Video 2 (01:51) / Video 5 (04:57) |

### Widersprüche in der Menüleiste:
* **Anzahl der Reiter:** Während die meisten Videos (u. a. Video 1, 2, 5, 7, 10, 11) eine **5-Tab-Struktur** zeigen, weicht **Video 4 (00:20)** mit einer **4-Tab-Struktur** ohne Textbeschriftung ab (Reihenfolge dort: Cookbooks, +, Grocery List, Meal Plan).
* **Reiter 4 Benennung:** Dieser wird in Video 1 (01:42) als „Shopping“ bezeichnet, während Video 2 (01:51) und Video 5 (08:08) ihn als „Groceries“ aufführen. Video 13 (01:38) betitelt ihn wiederum als „Grocery“.
* **Reiter 5 Benennung:** Video 1 (01:42), Video 2 (01:51) und Video 7 (00:26) benennen den letzten Reiter „More“, wohingegen Video 5 (04:57) und Video 14 (Grocery List, 00:27) dort direkt ein „Profile“-Tab anzeigen.
* **Web-App-Struktur (Video 28, 01:23):** Die Desktop-Web-Version besitzt anstelle einer Fußzeile eine linke vertikale Seitenleiste mit nur **3 Elementen**: 1. Runder Plus-Button („Add Recipe“ inkl. Speicherlimit-Anzeige „1/8 used“), 2. Haus-Symbol („Home“), 3. Kochmützen-Symbol.

---

## ## Startseite (von oben nach unten)

Die Startseite der App ist standardmäßig im ersten Reiter „Cookbooks“ angesiedelt und von oben nach unten wie folgt aufgebaut:
1. **Kopfzeile:**
   * Oben links: ReciMe-Logo (gelb-orange).
   * Oben rechts: Gelbe Schaltfläche „Subscribe“ (Abonnieren) [Video 1, 01:41; Video 10, 00:00] bzw. „Subscribe to Plus“ in der Web-Version [Video 28, 01:23].
2. **Obere Banner-Bereiche:**
   * Gelbes Tutorial-Feld: „Import recipes faster 🚀 1 min tutorial“ [Video 1, 01:41].
   * Kontingent-Hinweisbalken (nur im Free-Tier sichtbar): Zeigt verbleibende Importe an (z. B. „You have 7 imports remaining“ [Video 7, 00:26] oder „You have 1 imports remaining“ [Video 10, 00:00]).
3. **Such- und Filterleiste (neuere 2026er-Fassung):**
   * Suchfeld „Search recipe titles“ (Rezepttitel suchen).
   * Filter-Chips zur Schnellkategorisierung: „Ingredients“ (Zutaten) und „Total time“ (Gesamtzeit) sowie ein „Sort“-Button (Sortieren) [Video 5, 03:28].
4. **Hauptbereich (Kochbuch-Ordner im Kachel-Layout):**
   * Überschrift „Cookbooks“ (mit Dropdown-Auswahlpfeil) [Video 10, 00:00].
   * Erste Kachel: Gestrichelte Karte mit großem Plus-Symbol und der Aufschrift „New cookbook“ (Neues Kochbuch) zum Erstellen eigener Ordner.
   * Weitere Kacheln: Bestehende Ordner (z. B. „Dinner“, „Uncategorized“, „Breakfast“) inklusive Coverbild (falls befüllt) und Anzeige der Rezeptanzahl (z. B. „6 recipes“ oder „0 recipes“) [Video 11 (Cookbook), 00:34].

---

## ## Kernabläufe (je Ablauf nummerierte Schritte, Zahl der Tipps, Quelle)

### 1. Import via System-Teilen (Mobilgerät → iOS/Android Share-Sheet)
*Dieser Ablauf beschreibt den direkten Import aus Drittanbieter-Apps wie Instagram, TikTok oder Web-Browsern, ohne den Link manuell kopieren zu müssen.*
1. Der Nutzer befindet sich in einer externen App (z. B. Safari, Instagram oder TikTok) auf einem Rezept-Beitrag [Video 4, 00:41].
2. Tippen auf das jeweilige **Teilen-Symbol** (Papierflieger in Instagram, Pfeil in TikTok, System-Teilen im Browser) [Tipp 1] [Video 4, 00:47 / 01:31].
3. Scrollen im System-Share-Sheet und Tippen auf **„More“ (Mehr)** [Tipp 2] [Video 4, 00:52 / 01:34].
4. Auswählen des App-Icons **„ReciMe“** aus der App-Liste [Tipp 3] [Video 4, 00:55 / 01:37].
5. Die App öffnet sich automatisch mit dem Ladebildschirm „Importing...“ und analysiert den Inhalt im Hintergrund (0 Tipps) [Video 4, 00:57].
6. Die strukturierte Rezeptkarte öffnet sich. Tippen auf das Dropdown **„Select cookbook“** und Auswählen des Zielordners [Tipp 4] [Video 4, 01:01].
7. Tippen auf den orangefarbenen Button **„Save“ (Speichern)** [Tipp 5] [Video 4, 01:08].
* **Zahl der Tipps:** Ca. 5 Tipps.
* **Quelle:** Video 2 (01:34), Video 4 (00:41–02:58), Video 5 (03:01–03:10).

### 2. Import via URL-Erkennung aus der Zwischenablage (Clipboard)
*Dieser Ablauf greift, wenn der Nutzer einen Link kopiert und anschließend die App manuell öffnet.*
1. In der Quell-App (z. B. Pinterest, Facebook, YouTube) das Teilen-Menü öffnen [Tipp 1] [Video 11 (Pinterest), 00:38].
2. Tippen auf **„Copy link“ (Link kopieren)** [Tipp 2] (Bestätigung „Copied“ erscheint) [Video 11 (Pinterest), 00:44].
3. Quell-App verlassen und die App **„ReciMe“** öffnen [Tipp 3] [Video 11 (Pinterest), 00:54].
4. ReciMe erkennt die URL im Clipboard automatisch und schiebt ein Pop-up-Overlay „Save your recipe“ von unten hinein. Tippen auf den orangefarbenen Button **„Paste“ (Einfügen)** [Tipp 4] [Video 11 (Pinterest), 01:10].
5. Einblendung der iOS-Sicherheitsabfrage („ReciMe would like to paste from...“). Bestätigen mit **„Allow Paste“ (Einfügen erlauben)** [Tipp 5] [Video 11 (Pinterest), 00:55].
6. Eine In-App-Browser-Vorschau lädt die Ziel-URL. Tippen auf den fixierten Footer-Button **„Import to ReciMe“** [Tipp 6] [Video 11 (Pinterest), 01:18].
7. Nach dem Ladevorgang öffnet sich die extrahierte Rezeptkarte. Tippen auf den orangefarbenen Button **„Save“ (Speichern)** [Tipp 7] [Video 11 (Pinterest), 01:45]. (Das Rezept wird standardmäßig im Ordner „Uncategorized“ abgelegt).
* **Zahl der Tipps:** Ca. 7 Tipps.
* **Quelle:** Video 8 (00:23–01:33), Video 9 (TikTok, 00:16–01:08), Video 11 (Pinterest, 00:19–01:46), Video 12 (Facebook, 00:18–01:35).

---

## ## Weitere Bildschirme (je Punkt des Auftrags)

### 1. Aufbau der Rezeptseite (Reihenfolge der Blöcke)
Die Rezeptdetailseite gliedert sich von oben nach unten in folgende feste Sektionen [Video 2, 01:36; Video 5, 03:41]:
1. **Kopfbereich:** Großes Rezept-Hauptbild. Oben links befindet sich der „Zurück“-Pfeil, oben rechts Symbole für Lesezeichen, Bearbeiten („Edit“) und das Drei-Punkte-Menü („...“) [Video 7, 00:47].
2. **Titel & Quelle:** Rezeptname (Fett) und darunter liegender anklickbarer Link zur Originalquelle (z. B. Pinterest oder Blog-URL) [Video 15, 00:48].
3. **Schnell-Aktionsleiste:** Vier nebeneinanderliegende Buttons: „Cookbooks“ (Zuweisen), „Meal Plan“ (Einplanen), „Groceries“ (Zutaten auf Einkaufsliste), „Share“ (Teilen) [Video 2, 01:36; Video 7, 00:47].
4. **Block „RECIPE NOTES“:** Vorbereitungs- und Kochzeit (z. B. „Prep: 20 mins · Cook: 30 mins“), eigene Sternebewertung („Your rating“) und freies Notizfeld [Video 7, 00:47].
5. **Kategorie-Zuweisung:** Kacheln der zugeordneten Kochbücher (z. B. „Sides / Extras“) [Video 5, 03:41].
6. **Block „INGREDIENTS“:**
   * **Portionen:** Stepper-Schaltflächen (`-` / `+`) zur Anpassung (z. B. „5 servings“) [Video 7, 00:47].
   * **Umrechnung:** Button „Convert“ zur Maßeinheiten-Konvertierung [Video 2, 01:36].
   * **Zutaten-Liste:** Unterteilt nach Komponenten (z. B. „For the Meatballs:“) mit Mengenangaben und kleinen Ankreuz-Kreisen [Video 7, 00:47].
   * **Aktions-Button:** „Add to groceries“ (Zur Einkaufsliste hinzufügen) [Video 4, 03:00].
7. **Block „INSTRUCTIONS“ / „METHOD“:**
   * Grüner Button „Start“ oder „Cook step by step“ zum Aktivieren des **Kochmodus** [Video 2, 01:36; Video 5, 03:47].
   * Durchnummerierte Zubereitungsschritte [Video 7, 00:47].
8. **Block „NUTRITION“ (Nährwerte):**
   * Enthält initial den Button „Calculate nutrition“ [Video 4, 01:14].
   * Nach dem Antippen öffnet sich ein Pop-up „Confirm serving size“ zur Portionsbestätigung [Video 4, 01:18].
   * Nach der Berechnung werden im Kreis die Gesamtkalorien (z. B. „520 kcal“) sowie Grammangaben für Protein, Kohlenhydrate (Carbs) und Fett (Fats) angezeigt [Video 4, 01:23].

**Kochmodus:** Der Kochmodus öffnet eine ablenkungsfreie Vollbildansicht, die sich jeweils auf einen einzelnen Schritt konzentriert (z. B. „Step 3 of 5“). Ein Fortschrittsbalken signalisiert den Status. Über den Button „Next“ gelangt der Nutzer zum nächsten Schritt [Video 2, 01:39]. Eine integrierte Displaysperren-Verhinderung hält den Bildschirm während des gesamten Kochvorgangs aktiv [Video 5, 05:50; Video 6, 01:41].

### 2. Wochenplan (Meal Plan)
* **Darstellung:** Der Wochenplan ist als vertikale chronologische Liste aufgebaut (kein Raster) [Video 2, 01:57; Video 3, 00:39].
* **Kopfzeile:** Zeigt den aktuellen Datumsbereich (z. B. „23 Mar 2026 - 29 Mar 2026“) mit Navigationspfeilen sowie den Button „Add to groceries“ [Video 5, 04:59].
* **Struktur & Mahlzeiten-Farbcode [Video 5, 07:05–07:18]:**
  Unter jedem Wochentag (z. B. „Monday 23“) werden die zugeordneten Rezeptkarten inklusive Miniaturbild mit farbigen Kategorisierungs-Tags aufgelistet:
  * **Frühstück (Breakfast):** Gelber Tag.
  * **Mittagessen (Lunch):** Blauer Tag.
  * **Abendessen (Dinner):** Violetter/Lila Tag.
  * **Snack:** Oranger Tag.
* **Rezept hinzufügen:** Über ein orangefarbenes Plus-Symbol `+` neben dem jeweiligen Wochentag [Video 2, 01:57]. Dies öffnet die Such- und Ordnerübersicht „Search your recipes“ [Video 4, 03:12]. Der Nutzer wählt einen Ordner und tippt das gewünschte Rezept an, welches daraufhin dem Tag hinzugefügt wird [Video 4, 03:15].

### 3. Einkaufsliste (Groceries)
* **Visualisierung verknüpfter Rezepte:** Ganz oben auf der Einkaufsliste werden die zugrundeliegenden Rezepte als Miniaturkarten aufgeführt [Video 2, 01:54; Video 5, 08:08].
* **Supermarkt-Gänge (Kategorisierung):** Die Zutaten werden automatisch nach Abteilungen gruppiert (Sortiermodus „Sort by Aisle“ oben rechts voreingestellt) [Video 2, 01:54]. Die Gänge umfassen Kategorien wie „Fresh Produce“ (Obst & Gemüse), „Meat & Seafood“, „Dairy, Eggs & Fridge“ (Molkereiprodukte & Kühlung), „Herbs & Spices“ sowie „Pantry“ (Vorratskammer) [Video 2, 01:54; Video 4, 03:10; Video 5, 08:08; Video 14 (Grocery List), 00:36].
* **Wichtigster Kritikpunkt – Kein automatisches Zusammenrechnen:** Mehrere Videos belegen eine signifikante Schwäche der Einkaufsliste: **Gleiche Zutaten aus unterschiedlichen Rezepten werden von ReciMe nicht aufaddiert** [Video 3, 01:55–02:22; Video 6, 01:50–01:56]. Wenn beispielsweise drei geplante Rezepte Eier benötigen, stehen „Eggs“ an drei getrennten Stellen auf der Liste, anstatt zu einer Gesamtmenge zusammengefasst zu werden.
* **Abhaken:** Neben jeder Zutat befindet sich eine Checkbox zum Abhaken [Video 2, 01:54].
* **Online-Bestellung (Instacart-Integration):** Über einen Button „Order online“ öffnet sich eine Instacart-Schnittstelle, über die der gesamte Warenkorb direkt an Händler wie Aldi, Walmart, Target oder Kroger übertragen werden kann [Video 5, 09:26–09:35].

### 4. Kochbücher (Sammlungen)
Die Kochbücher werden als visuelles Kachel-Raster dargestellt [Video 1, 01:41]. Jede Kachel visualisiert ein Vorschaubild der enthaltenen Rezepte, den Ordnernamen sowie die exakte Anzahl der gespeicherten Einträge (z. B. „Dinner - 0 recipes“ oder „Uncategorized - 1 recipe“) [Video 1, 01:41; Video 2, 01:51]. Über eine gestrichelte Kachel „+ New cookbook“ lassen sich neue Sammlungen anlegen [Video 1, 01:41]. Standardmäßig werden alle importierten Rezepte im Sammelordner „Uncategorized“ abgelegt, von wo aus sie nachträglich einsortiert werden können [Video 5, 03:02].

### 5. Profil (Bereich „More“)
Unter dem Reiter „More“ (bzw. „Profile“) befindet sich das Benutzermenü [Video 4, 03:19; Video 5, 04:57]:
* **Kopfbereich:** Zeigt Profilbild, Benutzername und den Button „Edit profile“.
* **Wichtigste Menüpunkte:**
  * **„Trending recipes“:** Öffnet eine Community-Übersicht beliebter Rezepte der Woche inklusive der globalen Import-Zahlen (z. B. „3.0K imports“) [Video 4, 03:21].
  * „Add the ReciMe shortcut“ (Verknüpfung zu iOS-Kurzbefehlen) [Video 4, 03:19].
  * „Read our import guides“ (Import-Anleitungen) [Video 4, 03:19].
  * „Use ReciMe on desktop“ (Desktop-Nutzung per Web-App) [Video 4, 03:19].
  * „Settings“: Öffnet Untermenüs für Kontoeinstellungen, Sprache, Hilfe und den „Log out“-Button [Video 31, 00:20].

---

## ## Einstieg und Bezahlseite (wann, Stufen, Preise mit Währung, Testzeit, Gratis-Grenze; Quelle)

### 1. Einstieg & Onboarding-Fragebogen
Der Einstieg beim ersten Start der App erfolgt über einen detaillierten, circa 14 bis 18 Tipps umfassenden Onboarding-Flow zur Personalisierung [Video 16, 01:22; Video 21, 01:21]:
1. **Willkommensseite:** „Welcome to ReciMe“ mit Button „Get started“ [Video 16, 00:18].
2. **Social Proof:** „We've helped 10+ million cooks...“ (ältere Versionen in Video 1 und Video 21 zeigen noch „5+ million cooks“) [Video 16, 00:33].
3. **Ziele-Abfrage:** „What are your goals?“ (z. B. Gesünder essen, Geld sparen, Rezepte organisieren) [Video 16, 00:46].
4. **Planungs-Gewohnheiten:** „When do you usually think about what to cook?“ [Video 16, 01:01].
5. **Kochhäufigkeit:** „How many days do you cook per week?“ [Video 16, 01:07].
6. **Ernährungsform:** „Do you follow a specific diet?“ [Video 21, 00:51].
7. **Rezeptquellen:** „Where do you get your recipes from?“ [Video 16, 01:11].
8. **Altersabfrage:** „How old are you?“ [Video 16, 01:15].
9. **Lade-/Setup-Bildschirm:** „We're setting everything up for you“ [Video 16, 01:16].

### 2. Bezahlseite (Paywall)
* **Zeitpunkt der Einblendung:** Die Paywall wird dem Nutzer **unmittelbar im Anschluss an den Onboarding-Fragebogen** (noch vor dem Betreten der eigentlichen App-Oberfläche) präsentiert [Video 1, 01:34; Video 21, 01:25]. Im laufenden Betrieb ist sie zudem jederzeit über den gelben Button „Subscribe“ oben rechts auf der Startseite [Video 10, 00:00] oder über den Menüpunkt „Settings -> My subscription“ [Video 31, 00:23] aufrufbar.
* **Gratis-Grenze (Kostenloses Limit):** 
  * *Widerspruch:* Das kostenlose Import-Kontingent variiert stark zwischen den Videoquellen. Während **Video 1 (02:22), Video 21 (02:22) und Video 28 (01:23)** ein hartes Limit von insgesamt **8 intelligenten Importen** aufzeigen, nennt **Video 3 (01:28)** eine Grenze von insgesamt **5 kostenlosen Importen**. **Video 5 (04:16)** spricht hingegen von einer monatlichen Limitierung von **5 bis 6 Rezepten pro Monat**.
* **Preise, Stufen & Probezeit:**
  Auch bei den Abo-Preisen existieren erhebliche Widersprüche im Datenmaterial, was auf intensive A/B-Tests oder regionale Unterschiede hindeutet:
  * **Modell A (Video 1, 01:34; Video 21, 01:34):** 7 Tage kostenlose Testphase, danach **$4.99/Monat** oder **$59.99/Jahr** im Jahresabo.
  * **Sonderangebot / One-Time-Offer (Video 1, 01:36; Video 21, 01:36):** Unmittelbar nach der Standard-Paywall erscheint ein einmaliges Rabatt-Angebot („75% OFF FOREVER“) für das Jahresabo zum Preis von **$29.99/Jahr** (entspricht $2.50/Monat) [Video 21 zeigt hier $29.95/Jahr].
  * **Modell B (Video 3, 01:40):** Jahresabonnement für **$60.00/Jahr** (umgerechnet $5.00/Monat) nach einer 7-tägigen Testphase.
  * **Modell C (Video 4, 03:28):** Dreistufige Paywall:
    1. *Free Trial Experience:* 7 Tage kostenlos, danach **$34.99/Jahr**.
    2. *Extended Trial:* 30 Tage Testphase für einmalig **$1.99**.
    3. *Monthly Plan:* **$7.99/Monat** (ohne Testphase).
  * **Modell D (Video 13 (Shortcuts), 01:40):** Einmaliges Angebot von „76% OFF FOREVER“ für ein Jahresabo von **$19.99/Jahr** ($1.67/Monat).
  * **Modell E (Video 31, 00:24):** 7 Tage kostenlos, danach **$29.99/Jahr** ($2.50/Monat).

---

## ## Stärken und Beschwerden laut Videos

### Stärken von ReciMe:
* **Hervorragende Clipboard-Erkennung:** Beim Öffnen der App wird eine kopierte URL in der Zwischenablage sofort registriert und dem Nutzer direkt als Pop-up-Dialog zum Importieren angeboten [Video 8, 00:48].
* **Visuelles Lade-Feedback:** Die animierten Grafiken während des Importierens („Importing...“) sorgen für ein gutes und transparentes System-Feedback [Video 8, 01:19].
* **Robuste Fehlerbehandlung (Graceful Degradation):** Kann die KI ein Rezept auf einer Webseite oder in einem Video nicht fehlerfrei parsen (z. B. bei unstrukturierten Social-Media-Captions), stürzt die App nicht ab. Sie zeigt stattdessen eine klare Fehlermeldung („Oh no! We couldn't find a full recipe...“) und bietet eine manuelle Nachbearbeitung („Review Import“) an [Video 8, 01:33; Video 10 (YouTube), 01:18].
* **In-App-Browser für autarke Suchen:** Über den integrierten Web-Browser können Nutzer Rezepte direkt in der App suchen und importieren, ohne die Anwendung verlassen zu müssen [Video 1, 02:15].
* **Praktische Zusatz-Exporte:** Die Möglichkeit, Rezepte mit nur 4 Klicks direkt als PDF zu exportieren oder auszudrucken, bietet hohen Nutzwert im Alltag [Video 15, 00:57].

### Beschwerden & Schwachstellen von ReciMe:
* **Keine automatische Zusammenführung identischer Zutaten:** Das Fehlen einer Konsolidierung gleicher Einkaufszettel-Zutaten (wie z. B. das Addieren von Eiern aus verschiedenen Rezepten) führt zu unübersichtlichen, redundanten Einkaufslisten [Video 3, 01:55; Video 6, 01:50].
* **Keine automatische Synchronisation zwischen Wochenplan und Einkaufsliste:** Wochenplan und Einkaufsliste synchronisieren sich nicht selbstständig; Rezepte müssen umständlich manuell vom Plan in die Einkaufsliste kopiert werden [Video 3, 01:55].
* **Aufdringliche Systemabfragen:** Die App fordert Berechtigungen (Tracking, Benachrichtigungen) und sogar eine App-Store-Bewertung bereits während des Onboardings ein, noch bevor der Nutzer die eigentliche Startseite gesehen hat [Video 16, 00:20 / 01:22; Video 18, 02:05].
* **Probleme mit dem Abonnement-Status:** Nutzer klagen darüber, dass die App trotz eines aktiv bezahlten Abonnements wiederholt Paywalls einblendet und zum erneuten Abschließen auffordert [Video 31, 00:05].
* **Fehlende Sprachübersetzung:** Rezepte werden starr in der Originalsprache des Quell-Posts importiert und nicht automatisch übersetzt [Video 4, 02:52].

---

## ## Empfehlungen für unsere App (5–10 Punkte, eigene Gestaltung, nichts kopieren)

1. **Intelligente Mengenkonsolidierung auf der Einkaufsliste:** Unsere App muss gleiche Zutaten aus unterschiedlichen eingeplanten Rezepten mathematisch korrekt addieren (z. B. 150g Butter + 250g Butter = 400g Butter), anstatt sie separat aufzuführen. Das verhindert fehlerhafte Einkäufe.
2. **Nahtlose Planer-zu-Einkauf-Synchronisation:** Rezepte, die im Wochenplaner hinterlegt werden, müssen ihre Zutaten vollautomatisch und ohne manuellen Zwischenschritt in die Einkaufsliste einspeisen. Jede Verschiebung oder Löschung im Kalender passt die Einkaufsliste in Echtzeit an.
3. **Kontextbasierte Berechtigungsabfragen (Permission Priming):** Wir fragen Systemberechtigungen für Benachrichtigungen oder Kamera-Zugriff erst dann ab, wenn der Nutzer die dazugehörige Aktion aktiv auslöst (z. B. beim ersten Rezept-Scan oder beim tatsächlichen Einrichten einer Kocherinnerung). Dies reduziert die Onboarding-Absprungrate erheblich.
4. **Interaktiver Kochmodus mit Inline-Zutatenprüfung:** Nach dem Vorbild von Pestle integrieren wir in den Kochmodus eine Funktion, bei der ein Tippen auf eine im Anleitungstext erwähnte Zutat sofort deren exakte Menge als kleines Pop-up anzeigt. Der Nutzer muss somit beim Kochen nie wieder zum Zutatenblock zurückscrollen.
5. **In-App-Zutatensubstituenten bei Importfehlern:** Da Rezept-Importe bei unvollständigen Social-Media-Quellen fehlschlagen können, bieten wir dem Nutzer ein intelligentes Ersetzungssystem an. Fehlt beispielsweise eine exotische Zutat im lokalen Supermarkt, schlägt die App direkt gängige Alternativen vor.
6. **Integrierter Schritt-Timer per Klick:** Zeitangaben in den Zubereitungsschritten (z. B. „20 Minuten köcheln lassen“) werden automatisch als klickbare Links formatiert. Ein Tippen darauf startet direkt einen präzise benannten In-App-Timer, der auch im Hintergrund weiterläuft.
7. **Kollaboratives Haushalts-Sharing in Echtzeit:** Um eine der größten Schwächen etablierter Konkurrenten wie Paprika zu beheben, führen wir ein einfaches Haushalts-Sharing ein. Partner oder Familienmitglieder können so denselben Wochenplan und dieselbe Einkaufsliste zeitgleich bearbeiten und abhaken.
8. **Transparenter „No-Trap“-Abo-Fahrplan:** Auf unserer Bezahlseite stellen wir einen klaren Zeitstrahl dar (z. B. Tag 1: Testphase startet -> Tag 5: Erinnerungs-Push-Nachricht -> Tag 7: Abbuchung). Dies baut Vertrauen auf und entkräftet die Angst vor einer klassischen „Abo-Falle“.

---

## ## Lücken (was kein Video zeigt)

Obwohl die Videos einen umfassenden Überblick über die Funktionen und Abläufe geben, lassen sie folgende Aspekte und technische Details vollständig offen:
* **Der tatsächliche OCR-Scanprozess im Bild:** Kein Video führt den visuellen Erfassungsprozess (das Fotografieren einer gedruckten Kochbuchseite, das Erkennen des Textes durch die OCR-Software und die anschließende Korrekturmaske) live auf dem Bildschirm vor. Es wird in Video 10 (Photo) und Video 11 (Cookbook) lediglich das Einstiegsmenü gezeigt und der restliche Ablauf rein verbal beschrieben.
* **Der Echtzeit-Synchronisationsprozess:** Kein Video demonstriert visuell, wie die Daten-Synchronisation zwischen verschiedenen Geräten (z. B. vom Smartphone zum Desktop-Browser oder iPad) im Hintergrund abläuft und wie hoch die Latenzzeit ist.
* **Die Registrierungsschritte für Neukunden:** Zwar wird in Video 29 (00:43) das Login-Fenster für Bestandskunden gezeigt, der exakte Ablauf einer Neuregistrierung (z. B. Verifizierung per E-Mail-Bestätigung oder die Erstellung eines Passworts) wird jedoch auf keinem Bildschirm abgebildet.
* **Die tiefe Integration von Einkaufsdienstleistern:** Der konkrete Bestellvorgang und die API-Schnittstelle nach dem Tippen auf „Order online“ (z. B. wie der Warenkorb bei Instacart befüllt wird) wird nicht live gezeigt.
* **Nährwert-Berechnungs-Algorithmus:** Es bleibt unklar, auf welchen Datenbanken die KI-basierte Nährwertberechnung („Calculate nutrition“) im Hintergrund aufbaut und wie zuverlässig die Schätzungen bei unpräzisen Mengenangaben (z. B. „eine Prise“) sind.
