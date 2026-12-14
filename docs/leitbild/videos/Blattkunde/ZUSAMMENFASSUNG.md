# Leitbild aus Videos: Blattkunde

Grundlage: 25 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:13 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: KI-gestützte Pflanzenbestimmungs-Apps

**Ablagepfad:** `docs/leitbild/videos/Blattkunde/`  
**Kontext:** Analyse im Rahmen des Projekt-Chats „1 App-Programmierung › Pflanzen bestimmen“ (Konto 1, Zweig `claude/pflanzen-leitbild`). Stand der Daten: 14.12.2026.

---

## Kurzurteil (3 Sätze)
Die Auswertung der Videos zeigt, dass PictureThis der marktbeherrschende Standard bei den kommerziellen Pflanzen-Apps ist, während Pl@ntNet und Flora Incognita als wissenschaftliche, kostenfreie Alternativen überzeugen. Während kommerzielle Apps mit Zusatzfunktionen wie Lichtmessern und automatischen Diagnosen punkten, leiden sie oft unter aggressiven Paywalls und regional ungenauen Trivialnamen. Für ein eigenes Leitbild bietet diese Marktanalyse wertvolle Ansatzpunkte zur Optimierung von Benutzerführung, Transparenz und Offline-Fähigkeit.

---

## Menüleiste

Die Navigationsstruktur unterscheidet sich je nach App-Fassung, Plattform und lokalisierter Version. Die folgende Tabelle bildet die am häufigsten gezeigte und aktuellste 5-teilige Struktur von **PictureThis** ab (basierend auf Video 7, 17, 20, 27, 28):

| Position | Name original (en / es) | Name deutsch | Inhalt / Funktion | Quelle Video-Nr. |
| :--- | :--- | :--- | :--- | :--- |
| 1 (links) | Home / Inicio / Para ti | Startseite / Für dich | Suchleiste, Premium-Banner, Themen-Tabs, Pflanzentrends der Region | V7, V17, V27, V28 |
| 2 | Explore / Comunidad | Erkunden / Community | Interaktive Fundort-Karte („Explore“) oder Community-Beiträge | V17, V28 |
| 3 (Mitte) | [Kamera-Icon ohne Text] | Kamera / Bestimmen | Zentraler, farblich hervorgehobener runder Auslöser für Scans | V7, V17, V27, V28 |
| 4 | My Plants / Diagnóstico | Meine Pflanzen / Diagnose | Liste gesammelter Funde („Snap History“) oder direkter Diagnose-Aufruf | V27, V28 |
| 5 (rechts) | Me / Más / Mi jardín | Profil / Mehr / Mein Garten | Einstellungen, Zusatz-Tools (Lichtmesser etc.) oder eigene Gartensammlung | V7, V17, V27, V28 |

### Widersprüche und Abweichungen bei der Menüleiste:
* **Zahl der Reiter:** Es gibt einen Widerspruch bezüglich der Anzahl der Navigationselemente bei PictureThis. 
  * **3 Elemente:** *Video 10 (02:25)* und *Video 29 (00:39)* zeigen eine vereinfachte Leiste mit 3 Buttons (Kamera mittig, links Einstellungen/Explore, rechts Profil/Garten).
  * **5 Elemente:** *Video 4 (00:01)*, *Video 6 (00:14)*, *Video 7 (00:24)*, *Video 13 (03:25)*, *Video 17 (01:35)*, *Video 20 (00:02)*, *Video 27 (00:08)* und *Video 28 (00:10)* zeigen eine 5-teilige Struktur. 
  * *Abwägung:* Da die neueren, detaillierten Versionen (V27, V28) einheitlich die 5-teilige Navigation nutzen, gilt diese als aktuelle Standard-Fassung.
* **Flora Incognita (Sonderfall):** *Video 15 (00:14)* zeigt keine klassische Tab-Bar, sondern eine vertikale Anordnung der Funktionen als Blütenknospen an einem Pflanzenstängel auf der Startseite.

---

## Startseite (von oben nach unten)

Am Beispiel des Marktführers **PictureThis** (V7, V13, V17, V20, V27, V28) gliedert sich die Startseite wie folgt:

1. **Kopfzeile:**
   * Links: Standort-Anzeige (z. B. "Santiago") mit Dropdown-Pfeil zur Anpassung (V7, V28) oder App-Titel.
   * Mitte/Rechts: Suchleiste ("Buscar plantas" / "Search plants") mit Lupe (V7, V27, V28) und optional ein Benachrichtigungsglocken-Symbol sowie ein Kachel-Icon (V5, V20).
2. **Werbe-/Premium-Hinweis:**
   * Ein gelb-oranges, horizontales Banner: *"Tu prueba gratuita de 7 días de Premium aún no ha sido reclamada..."* (Dein kostenloser 7-Tage-Test wurde noch nicht beansprucht. Tippe zum Anfordern) (V7, V28) bzw. *"Try For Free"* (V17).
3. **Schnellstart-Kacheln (2 bis 3 Spalten):**
   * Drei runde Schaltflächen nebeneinander: „Identificar“ (Bestimmen), „Diagnosticar“ (Diagnostizieren), „Mi jardín“ (Mein Garten) (V7, V13, V28). 
   * In anderen Versionen als zweispaltiges Raster gelöst: „Take a Photo“ (Foto machen) und „Photo Album“ (Fotoalbum) sowie ein darunterliegender Querbalken „Plant Care“ (Pflanzenpflege) (V5, V20).
4. **Lokale Trends & Themen-Filter:**
   * Horizontal scrollbare Galerie: „Trends in [Stadt]“ (z. B. Camelia, Hortensia) mit der Option „Alle anzeigen“ (V7, V28).
   * Themen-Tabs (Hashtags) wie „# Houseplant Care“, „# Garden Plant Care“, „# Useful Tips“ zur Filterung von Beiträgen (V27).
5. **Artikel- und Ratgeber-Feed:**
   * Vertikal scrollbare Inhalts-Karten (z. B. „Flower of the Week“, „How to build a cold frame“) mit Bildern und Text (V3, V24, V27).
6. **Menüleiste:** Fixierter unterer Navigationsbereich (siehe Kapitel Menüleiste).

---

## Kernabläufe

### 1. Ablauf „Bestimmen“ (Pflanzenidentifikation)

Der Bestimmungsprozess läuft über folgende Schritte ab:

1. **Einstieg:** Tippen auf den zentralen Kamera-Button in der Menüleiste oder auf das Schnellstart-Icon „Bestimmen“ auf der Startseite (V7, V13, V17, V19).
2. **Kamera-Fokus & Ausrichtung:** Die Kamera-Ansicht öffnet sich. Im Zentrum wird eine gestrichelte Blüten- oder Hilfskontur zur optimalen Positionierung eingeblendet (V3, V5, V7, V10, V17, V21).
   * **Zahl der Tipps im Sucher:** 
     * In der Regel **1 bis 2 Tipps** als Text-Overlay: *"When shooting, make sure the subject is in focus"* (Achten Sie auf Scharfstellung) (V3, V4, V19, V24, V26) und *"place the plant/leaf in the center"* (Pflanze mittig platzieren) (V21).
     * **Sonderfall Flora Incognita (V15):** Hier muss der Nutzer vorab zwingend eine von 4 Pflanzengruppen wählen (Wildblume/Strauch, Baum, Gras, Farn) (00:20) und erhält danach eine spezifische Schemagrafik mit perspektivischer Anweisung (z. B. „Blüte oben – Draufsicht“) (**4 Tipps** im Fluss).
3. **Auslösen / Import:** Aufnahme von **genau 1 Foto** über den runden grünen Kamera-Knopf (V7, V17) oder alternativer Import eines Bildes aus der Galerie (V5, V7, V13, V19).
4. **Analyse-Animation:** Ein abgedunkelter Ladebildschirm zeigt eine rotierende Pflanzen- oder Kreisgrafik mit prozentual hochzählendem Fortschritt (*„Identifying 52%...“*) (V4, V5, V15, V20, V24, V26).
5. **Ergebnisseite:** Laden der Detailansicht (V3, V17).

#### Ergebnis-Abschnitte auf der Ergebnisseite:
* **Kopfbereich:** Großes Referenzfoto mit kleinem Overlay des eigenen Fotos (V5, V10, V21), Name der Pflanze (trivial und botanisch), alternative Namen (*„Also known as“*), wissenschaftliche Klassifikation/Taxonomie (Gattung, Familie) (V3, V4, V6, V17).
* **Zustands-Banner:** Direktes Feedback zur Pflanzengesundheit (z. B. *"Esta planta está sana pero..."* / V7) oder integrierte Krankheitswarnungen (*„Leaf rot detected“* / V11).
* **Reiterstruktur (V7, V16):** Aufteilung in „Resumen“ (Zusammenfassung/Basis-Info), „Cuidado“ (Pflege) und „Descubre“ (Entdecken/Kultur).
* **Pflege-Details:** Licht- und Wasserbedarf, Winterhärte, Bodenart, Blütezeit (V4, V6, V7, V17).
* **Wissens-Bereich:** Beschreibung, Namensgeschichte, Symbolik, Gedichte, häufige Fragen (*„People Often Ask“* / FAQs) (V3, V6, V7, V10).
* **Speichern & Teilen:** Fixer unterer Balken mit Button „+ Save to My Garden“ und Teilen-Optionen (V4, V6, V10, V17).

#### Sicherheit, Alternativen & Giftigkeit:
* **Alternativen:** Bei unklaren Bildern zeigt PictureThis eine Wisch-Galerie (*„Other choices“*) zum manuellen Abgleich (V19, V24) oder listet ähnliche Arten auf (V3). Pl@ntNet (V11, V12, V13) gibt einen Prozent-Score (z. B. „0.76“ / 76 %) sowie eine Liste alternativer Treffer aus.
* **Giftigkeit:** Prominente Warnhinweise zur Giftigkeit für Menschen („Human“) und Haustiere („Pet“ - Hunde/Katzen) direkt im Kopfbereich (V2, V3, V7, V16, V29).

---

### 2. Ablauf „Diagnose“ (Krankheitserkennung)

Es existieren zwei unterschiedliche Diagnose-Wege in den Apps:

#### Weg A: Automatisierte Erstdiagnose beim normalen Scan (V3, V11, V29)
Wenn beim Standard-Bestimmungsschnitt Schäden erkannt werden, blendet die Ergebnisseite direkt eine farbige Warnkarte ein (z. B. *"Leaf-eating pests detected"* oder *"Leaf blight detected"* mit dem Button *"Check for causes"* / Ursachen prüfen).

#### Weg B: Gezielter Diagnose-Fluss (V2, V7, V9)
1. **Einstieg:** Aufruf über die Schaltfläche „Diagnose“ auf der Startseite oder in der Menüleiste.
2. **Anleitung / Foto-Tipps:** Einblendung einer dreistufigen Foto-Anleitung (**3 Tipps**) (V2, V7):
   * *Schritt 1:* Foto der gesamten Pflanze (Totalaufnahme).
   * *Schritt 2:* Nahaufnahme der Schadstelle (Problembereich).
   * *Schritt 3:* Foto der betroffenen Stelle aus einem anderen Winkel.
3. **Aufnahme & Analyse:** Fotografieren der kranken Pflanzenteile in 3 separaten Foto-Slots.
4. **Ergebnisseite (V9):**
   * *Visuelle Schadstellenmarkierung:* Das hochgeladene Foto wird mit farbigen Kreisen versehen, welche die erkannten Flecken markieren (z. B. *"3 spots detected"*).
   * *Krankheitsname & Status:* Angabe des wahrscheinlichen Problems (z. B. *"Bacterial leaf spot"*), des Schweregrads (*"Severity: moderate"*) und des Ansteckungsverhaltens (*"Spreads when wet"*).
   * *Behandlungsplan:* Genau **3 nummerierte, kurze Handlungsschritte** (z. B. 1. Befallene Blätter entfernen, 2. Nur Boden gießen, 3. Luftzirkulation erhöhen).
   * *Aktionsbutton:* „Save to My Garden“ zur Verfolgung der Genesung.

---

## Weitere Bildschirme

### Mein Garten + Erinnerungen
* **Mein Garten / Eigene Sammlung:** Unterteilt in „My Garden“ (aktive Pflege) und „Collected“ / „Snap History“ (Chronik aller Scans) (V6, V17, V29). Die Funde werden als kompaktes, dreispaltiges Bilder-Raster chronologisch nach Datum mit Namen und optionalem Ort gelistet (V17, V19).
* **Erinnerungen & Pflege-Routinen:** Erstellung automatischer, an die Jahreszeit angepasster Pflegepläne für Gießen, Düngen, Besprühen und Umtopfen (V2, V16, V20). 
* **Wassermengen-Rechner:** Ermittlung des genauen Bedarfs auf Basis von Pflanzentyp, Topfgröße und Lichtbedingungen (V2, V7).
* **Widersprüche & Mängel bei Erinnerungen:**
  * **Fehlender Snooze-Button:** *Video 2 (05:58)* kritisiert bei der App *Blossom*, dass eine fehlende Schlummerfunktion das Verpassen eines Gießtages bestraft und den gesamten Pflegeplan durcheinanderbringt.
  * **Gieß-Faktoren:** Während Planta, PlantIn und PictureThis Standard-Intervalle nutzen, berechnet *Greg (V2)* Gießpläne dynamisch via Machine Learning basierend auf Standortfaktoren.

### Lichtmesser
* Das Smartphone nutzt die Front- oder Hauptkamera als Lichtsensor zur Standortbeurteilung (V2, V7, V17).
* Der Bildschirm zeigt eine Skala in Lux und Foot-Candle (FC) sowie ein direktes qualitatives Ergebnis (z. B. „Oscuridad“ / Dunkelheit) (V7) mit einer Anleitung zur korrekten Ausrichtung zur Lichtquelle.

### Sonstige Werkzeuge & Spezial-Erkennungen (V7, V27)
Unter dem Reiter „Mehr“ / „Más“ befinden sich:
* **Pflege-Werkzeuge:** Umpflanz-Prüfer, Gießrechner, interaktiver Pflanzenberater.
* **Spezial-Scanner:** Unkraut-ID, Allergen-ID, Giftpflanzen-ID, Baum-ID, Baumring-ID, 360-Grad-Bestimmung, sowie Erkennungen für Vögel und Insekten.

---

## Einstieg und Bezahlseite

### Einstieg / Onboarding
* **Registrierungszwang:** Die meisten Apps bieten eine niedrige Einstiegshürde. Bei PictureThis (V3, V8, V28) und Flora Incognita (V15) kann die Profilregistrierung per „Überspringen“-Button komplett umgangen werden (**Gast-Modus**). Planta (V2) erfragt beim Einstieg zwingend das gärtnerische Vorkenntnis-Level (z. B. Option "hopeless").
* **Berechtigungen:** Beim ersten Start werden Standortdaten (V15, V7 zur Ermittlung regionaler Trends) und der Zugriff auf Kamera und Medienspeicher angefordert.

### Bezahlseite (Paywall)
* **Zeitpunkt:** Die Paywall erscheint in der Regel aggressiv direkt beim ersten Öffnen der App nach der Installation (V3, V7, V17, V29), nach dem Abschluss einer Bestimmung (V7) oder beim Zugriff auf die eigene Pflanzensammlung (V6).
* **Preise & Stufen (Widersprüche zwischen Videos):**
  * **PictureThis-Jahrespreis:** 
    * *Video 2, 3, 27, 29* nennen **29,99 USD/Jahr**.
    * *Video 8* nennt plattformabhängige Preise von **20 USD/Jahr für Android** und **30 USD/Jahr für iOS**.
    * *Video 16* verzeichnet **39,00 USD/Jahr** im Google Play Store.
    * *Video 17* zeigt **19,99 USD/Jahr**.
    * *Abwägung:* Da die App Store Versionen (V22: 5.11.0 / V28: Mai 2025) überwiegend bei **29,99 USD/Jahr** liegen, gilt dies als verlässlichster Richtwert. Plattform- und regionsspezifische Preisschwankungen (z. B. RON 159.99 in V6, CLP 29.900 in V7) existieren.
  * **Andere Apps:** Plant Lens ist mit $144/Jahr (V12) die teuerste App; PlantIn bietet einen wöchentlichen Tarif von $7.99 an (V2).
* **Testzeit:** Standardmäßig **7 Tage kostenlose Testphase** bei PictureThis (V2, V3, V6, V7, V12, V17, V26, V29) sowie bei Greg (V2).
* **Gratis-Grenze / Credit-System:**
  * PictureThis lässt sich über ein "X" oder den Link "Mit eingeschränkter Version fortfahren" kostenfrei nutzen (V17, V29).
  * Es gilt ein Guthaben-System für Gratis-Scans (*"Free IDs"*, z. B. Startguthaben "10/5" in V13). Nutzer können kostenlose IDs durch Boni aufladen (z. B. Video-Werbung ansehen für +0.5, täglicher Check-in für +0.5 oder Glücksrad-Spiele) (V17).
  * Pl@ntNet (V11, V12, V13) und Flora Incognita (V15) sind komplett gratis und werbefrei (spenden- bzw. öffentlich gefördert).

---

## Stärken und Beschwerden laut Videos

### Stärken:
* **Erkennungsrate:** Sehr hohe Treffsicherheit bei echten Pflanzen (88 % bis 95 % Genauigkeit im Praxistest, V8, V12, V17). Pl@ntNet schnitt bei wissenschaftlichen Tests mit 15/16 Punkten am besten ab (V11, V12).
* **Zusatz-Content:** Detailtiefe Steckbriefe mit medizinischer Nutzung, Symbolik, Lyrik und Pflegeanleitungen (V7, V10, V16).
* **Benutzerführung:** Hervorragende visuelle Hilfen im Kamerasucher (Blütenkontur, Fokushinweis) verhindern Fehlaufnahmen (V3, V5, V10).
* **Offline-Sicherheit:** Die Möglichkeit, Fotos bei Netzmangel im Wald lokal zu speichern und später aus der Galerie hochzuladen, wird stark gelobt (V8, V15).

### Beschwerden & Schwächen:
* **Unfähigkeit der Plastik-Erkennung (V16):** PictureThis erkennt künstliche Pflanzen nicht als solche, sondern ordnet sie echten Arten zu und attestiert einer Plastikblume den Zustand "Diese Pflanze sieht gesund aus!".
* **Aggressive Paywall & Dark Patterns (V12, V29):** Unmittelbares Blockieren beim App-Start; Deaktivierungs-Links für die Testphase sind farblich extrem unauffällig gestaltet, was zu unabsichtlichen Abos führt.
* **Kündigungshürden (V22, V28):** Nutzer kritisieren, dass die Kündigung automatischer Verlängerungen in der App fehlerhaft beschrieben ist und kompliziert über die iOS- bzw. Android-Systemeinstellungen erfolgen muss.
* **Sprachmix (V13):** Bei PictureThis sind Benutzeroberflächen zwar auf Deutsch, wichtige Detailtexte (wie "Description", "Uses") jedoch oft unübersetzt auf Englisch eingepflegt.
* **Ungenaue Trivialnamen (V13, V26):** Apps neigen dazu, unübliche deutsche oder veraltete Namen (z. B. "Augenblümchen" statt "Gänseblümchen" bei Pl@ntNet) oder unpassende US-Namen als Primärtreffer anzuzeigen.

---

## Empfehlungen für unsere App

1. **Plattformübergreifend einheitliche Tarife:** Vermeidung des PictureThis-Fehlers unterschiedlicher Preise für Android und iOS. Keine unfairen wöchentlichen Abofallen, sondern transparente Jahres- und Einmalkauf-Optionen.
2. **Intelligenter Offline-Puffer:** Da Bestimmungen primär im Wald und in der Natur stattfinden, muss ein Offline-Modus integriert werden, der Scans mit GPS-Koordinaten lokal zwischenspeichert und bei Netzverbindung automatisch im Hintergrund analysiert.
3. **Echtheitsprüfung für lebende Organismen:** Implementierung eines KI-Filters zur Erkennung von künstlichen Objekten (Plastik- und Stoffblumen), um fehlerhafte Gesundheits-Diagnosen auf totem Material zu verhindern.
4. **Schlummertaste für Pflegepläne:** Integration einer flexiblen "Snooze"-Funktion (1 Tag, 2 Tage, 1 Woche) für Gieß- und Düngeerinnerungen, damit ein verspätetes Pflegen nicht den gesamten rhythmisisierten Algorithmus zerstört.
5. **Lokalisierte Trivialnamen-Hierarchie:** Automatische Filterung der Namensdatenbank nach geographischer Relevanz. Der in der Region des Nutzers am weitesten verbreitete Name muss an erster Stelle stehen, gefolgt von einer übersichtlichen Synonym-Sektion („Auch bekannt als“).
6. **Durchgängige Sprachreinheit:** Verpflichtende und vollständige Lokalisierung aller System- und Fachtexte in der gewählten Nutzersprache. Kein unprofessioneller Sprachmix bei Detailberichten.
7. **Transparentes Kündigungs-Link-Widget:** Ein direkter, barrierefreier Button im Profilbereich, der den Nutzer ohne langes Suchen in die Abonnement-Verwaltung des jeweiligen Betriebssystems (App Store / Google Play) weiterleitet.

---

## Lücken (was kein Video zeigt)

Folgende essenzielle Aspekte werden in den Video-Analysen ausgespart und müssen im Rahmen der App-Entwicklung separat definiert werden:
* **Datenschutz & DSGVO-Konformität:** Wie die Apps mit den hochgeladenen Fotos umgehen, ob biometrische Daten oder Standortdaten DSGVO-konform auf EU-Servern gespeichert werden und wie der Prozess zur vollständigen Löschung des Nutzerkontos samt Fotohistorie abläuft.
* **Technische Schnittstellen (API & Backend):** Welche KI-Modelle im Hintergrund laufen, wie hoch die Server-Latenzzeiten unter realer Last sind und wie die Anbindung an die botanischen Referenzdatenbanken technisch realisiert ist.
* **Energie- und Speicherverbrauch:** Der Einfluss der permanenten Kameranutzung und der lokalen Offline-Datenbanken auf den Akkuverbrauch und den physischen Speicherbedarf des Endgeräts im Außeneinsatz.
