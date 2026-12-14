# Leitbild aus Videos: Zutatenklar

Grundlage: 5 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 13:55 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Hier ist die zusammengefasste Leitbild-Beschreibung der Yuka-App auf Basis der vorliegenden Video-Auswertungen für das Projekt **Zutatenklar** (Ablagepfad: `docs/leitbild/videos/Zutatenklar/`).

---

## Kurzurteil
Die analysierte App (Yuka) bewertet Lebensmittel und Kosmetika anhand eines transparenten 0–100-Punktesystems, das mit Ampelfarben und klaren Textbewertungen kombiniert wird. Der Kernablauf basiert auf einem schnellen Barcode-Scan mit direkter Bottom-Sheet-Vorschau, detaillierten Positiv-/Negativ-Listen, wissenschaftlich belegten Zusatzstoff-Informationen und gesünderen Produktalternativen. Während ältere App-Fassungen die Menüleiste am oberen Bildschirmrand führten, zeigt die neuere Fassung eine 4-teilige Fußleiste (inklusive Profil-Reiter), wobei die Monopolisierung der Textsuche und des Offline-Modus hinter einer flexiblen Pay-what-you-want-Schranke erfolgt.

---

## Menüleiste

Es besteht ein Versionsunterschied zwischen der älteren Fassung (Video 2: Stand Sep. 27, Android, Menüleiste oben) und der neueren Fassung (Video 6: Stand 2026/App Store, iOS, Menüleiste unten). Die neuere Fassung gilt als maßgeblich.

| Position | Name original | Deutsch | Inhalt | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| **1 (Neu)** / 1 (Alt) | History / Karotten-Icon | Verlauf / Historie | Chronologische Liste aller gescannten Produkte | Video 6 (00:21), Video 2 (00:21) |
| **2 (Neu)** / - | Scan / Barcode-Icon | Scanner | Direkter Aufruf der Barcode-Kamera | Video 6 (00:21) |
| **3 (Neu)** / 4 (Alt) | Search / Lupen-Icon | Suche | Manuelle Produktsuche in der Datenbank | Video 6 (00:21), Video 2 (06:50) |
| **4 (Neu)** / - | Profile / Person-Icon | Profil | Profil und Benutzereinstellungen | Video 6 (00:21) |
| *Veraltet (Oben 2)* | Zwei-Pfeile-Icon | Alternativen | Direktvergleich gescannter Produkte mit Alternativen | Video 2 (04:04) |
| *Veraltet (Oben 3)* | Top Products / Diagramm | Bestenlisten | Kategoriereine Produkt-Bestenlisten | Video 2 (04:30) |
| *Veraltet (Oben R)*| 3-Punkte-Menü | Weitere Optionen | Zusatzmenü oben rechts | Video 2 (00:21) |

**Widersprüche zwischen den Videos:**
*   **Position der Menüleiste:** Video 2 (00:21, 04:01) zeigt eine obere Kopf-Navigationsleiste. Video 6 (00:21–01:40) zeigt eine untere Fuß-Navigationsleiste (Bottom Navigation). Die neuere Fassung (Video 6) ersetzt die obere Leiste.
*   **Profil-Reiter:** In Video 2 (00:21) fehlt ein Profil-Reiter in der Menüleiste komplett. In Video 6 (00:21) ist der Profil-Reiter an 4. Stelle fest integriert.

---

## Startseite (von oben nach unten)

Je nach App-Fassung und Startzustand unterscheidet sich die Startseite:
1.  **Onboarding-Ersteinstieg (Video 4, 01:08):** Karotten-Logo mit Häkchen $\rightarrow$ Überschrift „Welcome!“ $\rightarrow$ Unabhängigkeitserklärung („Yuka is a completely independent app...“) $\rightarrow$ Aktionsaufruf „Slide to continue >“.
2.  **Standard-Startbildschirm (Video 2, 00:21):** Öffnet auf Reiter 1 (Verlauf) mit der Verlaufsliste. Die Kamera öffnet sich **nicht** automatisch beim Start. Unten rechts schwebt ein grüner Auslöser-Knopf (Floating Action Button) mit Scanner-Symbol.
3.  **Kamera-Direktstart (Video 5, 01:21):** Die App öffnet direkt im Vollbild-Kameramodus mit einem zentralen Rechteck-Sucher zur Barcode-Erfassung.

---

## Kernabläufe

### Ablauf 1: „Scan $\rightarrow$ Ergebnis“
*   **Ablauf A (mit Floating Button, Video 2, 00:40–00:50) – 2 Tipps:**
    1. Tippen auf den grünen Scanner-Knopf unten rechts (*1. Tipp*, 00:40).
    2. Kamera fokussiert das Produkt-Barcode-Rechteck; automatische Erfassung (*0 Tipps*, 00:45).
    3. Eine Vorschau-Karte schiebt sich von unten hinein (Bild, Name, Marke, Note z. B. „35/100“, Wort z. B. „Poor“) (*0 Tipps*, 00:46).
    4. Tippen/Hochziehen der Vorschau-Karte öffnet das Detail-Ergebnis (*2. Tipp*, 00:50).
*   **Ablauf B (Direktstart Kamera, Video 5, 01:21–01:29) – 1 Tipp / 0 Klicks bis Vorschau:**
    1. Barcode in den Sucher halten; automatische Erfassung (*0 Tipps*, 01:21).
    2. Ergebnis-Vorschaukarte poppt am unteren Rand auf (*0 Tipps*, 01:22).
    3. Hochziehen/Tippen der Karte öffnet die Ergebnisseite im Vollbild (*1 Tipp*, 01:29).

### Ablauf 2: „Zusatzstoff-Drilldown“ (Video 2, 02:07–02:37; Video 5, 03:00, 07:06)
1. Auf der Ergebnisseite unter „Additives“ auf die Zusammenfassung tippen (*1. Tipp*).
2. Übersicht „List of additives“ öffnet sich mit Risikoeinstufung (rot, orange, gelb, grün) (*0 Tipps*).
3. Tippen auf einen spezifischen Zusatzstoff (z. B. „E621 Monosodium glutamate“) (*2. Tipp*).
4. Detailseite des Zusatzstoffs öffnet sich: Name, E-Nummer, Risikostufe, Kategorie (z. B. Geschmacksverstärker), Erläuterungstext zu Risiken (z. B. „Suspected carcinogen“) sowie Schaltflächen für „LEARN MORE“ und „SCIENTIFIC SOURCES“ (*0 Tipps*).

---

## Weitere Bildschirme

### Aufbau der Ergebnisseite (von oben nach unten)
1.  **Kopfbereich / Produktkarte:** Produktbild, Produktname, Marke/Hersteller, Punktewert (0–100), Farbindikator-Punkt und Bewertungswort (Video 2, 00:51; Video 5, 01:29; Video 6, 00:21).
2.  **Hauptblock 1 (Nährwerte / Nachteile & Vorteile):**
    *   **Nachteile („Negatives“):** Rot/orange markierte Zeilen für kritische Werte (z. B. Natrium, Kalorien, gesättigte Fette, Zucker) inklusive Ampel-Balkenskalen (Video 2, 00:51; Video 5, 04:38).
    *   **Vorteile („Positives“):** Grün markierte Zeilen für gute Werte (z. B. Proteine, Ballaststoffe, Gemüseanteil) (Video 2, 01:13; Video 5, 05:52).
3.  **Hauptblock 2 (Inhaltsstoffe / Zusatzstoffe):**
    *   Lebensmittel: „Additives“-Zeile mit Anzahl und Risikopunkten (Video 2, 02:07; Video 6, 00:21).
    *   Kosmetika: „Ingredients“-Block mit Farb-Kategorisierung aller Inhaltsstoffe nach Risiko (Video 5, 02:23).
4.  **Empfehlungsblock („Recommendations“):** Karussell/Liste gesünderer Alternativen derselben Produktkategorie (Video 2, 01:29; Video 5, 03:29; Video 6, 00:46).

### Note, Farbstufen und Wörter
*   **Punktsystem:** 0 bis 100 Punkte (100 = optimal, 0 = sehr schlecht) (Video 2, 00:54; Video 3, 02:08).
*   **Farbstufen & Bewertungswörter:**
    *   **Dunkelrot / Rot:** `0/100` bis `35/100` $\rightarrow$ Englisch: „Bad“ / „Poor“ $\mid$ Deutsch: „Schlecht“ (Video 2, 00:51; Video 3, 02:14; Video 5, 07:29; Video 6, 00:21).
    *   **Orange / Gelb:** ca. `33/100` bis `60/100` $\rightarrow$ Englisch: „In-between“ / „Moderate risk“ $\mid$ Deutsch: „Mittelmäßig“ (Video 2, 03:38; Video 3, 02:14; Video 5, 06:02).
    *   **Hellgrün / Grün:** `65/100` bis `100/100` $\rightarrow$ Englisch: „Good“ / „Excellent“ $\mid$ Deutsch: „Gut“ / „Super“ / „Ausgezeichnet“ (Video 2, 01:39; Video 3, 02:14; Video 5, 01:29; Video 6, 00:21).

### Alternativen
*   **Im Detail-Ergebnis:** Wischbares Horizontal-Karussell („Recommendations“) am Ende der Seite mit Foto, Name, Punkteanzahl und Schnelllink zum Alternativprodukt (Video 2, 01:29; Video 5, 03:29).
*   **Im Verlaufs-Reiter (nur ältere Fassung):** Direktvergleichs-Liste (gescannte Produkte mit rotem X direkt gegenübergestellt mit grüner Alternative) (Video 2, 04:04).

### Verlauf (Liste, Filter)
*   Vertikal chronologische Liste gescannter Produkte (Lebensmittel und Kosmetik).
*   **Eintragszeile:** Produktbild, Produktname, Marke, farbiger Punkte-Kreis (`X/100`), Textbewertung („Schlecht“, „Gut“) und Zeitstempel (z. B. „2 hours ago“) (Video 2, 00:21; Video 3, 02:14; Video 6, 00:21).
*   Eine Such-/Filterleiste im Verlauf ist im Screenshot in Video 6 (00:21) angedeutet, spezifische Filterfunktionen werden in keinem Video aktiv vorgeführt.

### Suche
*   Eigener Menüreiter (Lupe) öffnet eine Suchmaske mit Tastatur (Video 2, 06:50; Video 6, 00:21).
*   Ergebnisse gliedern sich in „History“ (bereits gescannte Produkte) und „Others products“ (Datenbank-Treffer) mit Bild, Name, Marke und Punktwert (Video 2, 07:01).

### Profil / Vorlieben und Warnungen
*   **Fehlende Personalisierung:** Laut Video 6 (01:06–01:16) bietet die App **keine** Möglichkeit zur Anpassung an persönliche Gesundheitsbedürfnisse, Allergenfilter oder Diäten (z. B. kein Filter für Glutenfrei oder Low-FODMAP).

---

## Einstieg und Bezahlseite

*   **Erststart & Konto:** Installation aus dem App Store umfasst ca. 6 Schritte (Video 4, 00:27–01:01). Die App betont sofort ihre Unabhängigkeit (Video 4, 01:08). Ein Registrierungs- oder Login-Zwang wird nicht gezeigt.
*   **Monetarisierungsmodell:** „Pay what you want“ (Zahle, was du willst) über einen wählbaren Schieberegler (Video 2, 06:26).
*   **Preise & Währung:** Der Sprecher nennt Beispiele von **10 $ bis 20 $ pro Jahr** ( Video 2, 06:28). In Video 3 (04:10), Video 5 (03:09) und Video 6 (01:31) wird das kostenpflichtige Abo mündlich bestätigt.
*   **Gratis-Grenze vs. Premium-Features:**
    *   *Gratis:* Barcode-Scan an physischen Produkten und Anzeige der Detailseite/Alternativen (Video 2, 06:14; Video 3, 04:15).
    *   *Premium (kostenpflichtig):* Freischaltung der manuellen Freitext-Suche in der Datenbank (Video 2, 06:49; Video 3, 04:27) sowie des Offline-Scannens ohne Mobilfunknetz (Video 2, 06:34; Video 6, 01:31).
*   **Probezeit / Bezahlbildschirm:** Eine konkrete Paywall-Seite oder Testphasen werden in keinem Video aufgerufen.

---

## Stärken und Beschwerden laut Videos

### Stärken
1.  **Glaubwürdigkeit & Unabhängigkeit:** Frühzeitige Kommunikation der Unabhängigkeit baut Nutzervertrauen auf (Video 4, 01:08; Video 6, 00:00).
2.  **Wissenschaftliche Fundierung:** Direkte Verlinkung von Zusatzstoffen zu wissenschaftlichen Studien („SCIENTIFIC SOURCES“) und klare Ausweisung von Risiken (z. B. Karzinogene) (Video 2, 02:19; Video 5, 07:06).
3.  **Schnelligkeit im Ablauf:** Instant-Vorschaukarte als Bottom-Sheet nach dem Scan spart Klicks (Video 5, 01:22).
4.  **Faires Preismodell:** Das freiwillige Jahres-Abo per Preisregler („Pay what you want“) zur Unterstützung der Entwickler wird positiv wahrgenommen (Video 2, 06:26; Video 3, 04:10).

### Beschwerden / Nachteile
1.  **Keine Diät- und Allergieanpassung:** Hauptkritikpunkt ist das Fehlen von Filtern für persönliche Unverträglichkeiten (z. B. Glutenfrei, FODMAP) (Video 6, 01:06).
2.  **Eingeschränkte Datenbank / Produktkategorien:** Bestimmte Nischen- oder Spezialprodukte (z. B. Proteinpulver) werden von der App nicht bewertet („does not rate this type of product“) (Video 5, 05:25).
3.  **Kostenpflichtige Textsuche:** Die Sperre der manuellen Texteingabe in der Gratisversion wird als Einschränkung empfunden (Video 2, 06:49; Video 3, 04:27).

---

## Empfehlungen für unsere App (Zutatenklar)

1.  **Konfigurierbare Allergen- und Diät-Filter:** Nutzen der größten Lücke des Mitbewerbers durch Implementierung eigener Filter (z. B. Laktose, Gluten, Vegan, FODMAP), die Produkte anhand des Benutzerprofils individuell als „Ungeeignet“ warnen.
2.  **Bottom-Sheet-Vorschau nach Scan:** Beibehalten des unterbrechungsfreien Ablaufs: Barcode scannen $\rightarrow$ sofortige Ergebnis-Karte am unteren Rand einblenden, ohne den Kamerabildschirm vollständig zu verlassen.
3.  **Dreistufiger Zusatzstoff-Drilldown mit Evidenz:** Aufbau der Zusatzstoff-Details in der Struktur: *Zusammenfassung $\rightarrow$ Zusatzstoff-Liste mit Ampelfarben $\rightarrow$ Detailseite mit Funktionsklasse und wissenschaftlichen Quellenangaben*.
4.  **Visuelle Nährwert-Grenzwerte:** Einsatz von farbigen Skalenbalken für Nährwerte (Salz, Zucker, Fette), damit Laien sofort erkennen, wo ein Wert im roten Bereich liegt.
5.  **Transparente Fehlerbehandlung:** Bei nicht in der Datenbank vorhandenen oder nicht bewertbaren Produktkategorien eine klare Hinweiskarte anzeigen (statt Absturz oder Endlosschleife).
6.  **Kontextuelle Alternativen-Vorschläge:** Direkt auf der Ergebnisseite schlechter Produkte mindestens 2–3 höher bewertete Alternativen der gleichen Kategorie anzeigen.
7.  **Transparente Haltung zur Unabhängigkeit:** Bereits im ersten Onboarding-Bildschirm klar zur Unabhängigkeit von Herstellern und Werbefreiheit Stellung beziehen.

---

## Lücken (was kein Video zeigt)

*   **Der tatsächliche Bezahlbildschirm (Paywall):** Kein Video zeigt das visuelle UI des Bezahlablaufs oder des Schiebereglers („Pay what you want“) auf dem Gerät.
*   **Probezeit / Gratis-Testphase:** Ob es einen kostenlosen Testzeitraum (Free Trial) für Premium-Funktionen gibt, wird in keinem Video gezeigt.
*   **Nutzer-Erfassung neuer Produkte:** Der Prozess, wie Nutzer fehlende Produkte oder Barcodes selbst einreichen/fotografieren können, ist in keinem Video zu sehen.
*   **Filteroptionen im Verlauf:** Wie die gescannten Produkte im Verlaufs-Reiter gefiltert oder sortiert werden können, wird nicht vorgeführt.
*   **Details der Profil-Einstellungen:** Die genaue Maske des Profil-Reiters (aus Video 6) wird nicht in ihren Untermenüs gezeigt.
