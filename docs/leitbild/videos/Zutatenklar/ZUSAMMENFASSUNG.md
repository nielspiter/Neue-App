# Leitbild aus Videos: Zutatenklar

Grundlage: 33 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:21 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

Dieses Dokument fasst die maschinellen Video-Auswertungen der Apps Yuka, CodeCheck und Open Food Facts zu einer einheitlichen Leitbild-Beschreibung für das Projekt **Zutatenklar** zusammen.

**Ablagepfad:** `docs/leitbild/videos/Zutatenklar/`  
**Projekt-Chat-Zweig:** `claude/zutatenklar-leitbild` (Konto 1, Stand: 14.12.2026)

---

## ## Kurzurteil (3 Sätze)
Die analysierten Smartphone-Apps ermöglichen eine unmittelbare Gesundheits- und Inhaltsstoffbewertung von Lebensmitteln und Kosmetika direkt am Point of Sale per Barcode-Scan. Die Auswertung erfolgt über hochgradig visuelle Ampelsysteme, numerische Scores von 0 bis 100 sowie eine strukturierte Gegenüberstellung von Vor- und Nachteilen inklusive gesünderer Alternativprodukte. Während die Kern-Scanfunktionen kosten- und werbefrei sind, werden erweiterte Komfortfunktionen wie Freitextsuche, Offline-Modi oder personalisierte Allergen- und Diätfilter über faire Premium-Abonnements monetarisiert.

---

## ## Menüleiste

In den untersuchten Videos zeigen sich deutliche Unterschiede im Layout der Menüleisten zwischen den verschiedenen Apps, Betriebssystemen und App-Versionen. 

*Widerspruch & Abwägung (Yuka):* 
* **Position:** In der älteren Android-Version von 2021 (**Video 2**, 00:21) lag die Menüleiste am **oberen** Bildschirmrand. In allen neueren Versionen ab 2024 (z. B. **Video 13**, 00:50; **Video 28**, 05:47) befindet sich die Menüleiste am **unteren** Bildschirmrand. Die neuere Platzierung unten gilt als aktueller Standard.
* **Reiteranzahl und -namen:** Die Reiter variieren zwischen 3, 4 und 5 Symbolen. Die aktuellste Version von August 2026 (**Video 28**, 05:47; **Video 33**, 00:17) nutzt **5 Reiter am unteren Rand**. Ältere Reduktionen auf 3 Reiter (**Video 23**, **Video 29**) oder 4 Reiter (**Video 21**, **Video 31**) sind durch neuere Versionen überholt.

| Position (App) | Name original | Deutsch (sinngemäß) | Inhalt / Funktion | Quelle (Video-Nr.) |
| :--- | :--- | :--- | :--- | :--- |
| **Unten (Yuka - Aktuellste Version)** | | | | |
| Reiter 1 | History | Verlauf | Chronologische Liste aller gescannten Produkte | V28 (05:47), V33 (00:17) |
| Reiter 2 | Recs | Empfehlungen | Gegenüberstellung von schlechten Produkten und guten Alternativen | V28 (05:47), V33 (00:17) |
| Reiter 3 | Scan | Scannen | Zentraler, visuell hervorgehobener Kamera-Scanner | V28 (05:47), V33 (00:17) |
| Reiter 4 | Top / Tops | Spitzenprodukte | Bestenlisten gesunder Produkte nach Kategorien | V28 (05:47), V33 (00:17) |
| Reiter 5 | Search | Suche | Manuelle Freitextsuche nach Produkten (Premium) | V28 (05:47), V33 (00:17) |
| **Unten (CodeCheck)** | | | | |
| Reiter 1 | News / Newsfeed | Neuigkeiten | Magazin-Artikel rund um Konsum und Gesundheit | V13 (03:36), V15 (00:23) |
| Reiter 2 | Produkte / Kategorien | Produkte | Kategoriensuche und Entdecken-Sektion | V13 (03:36), V15 (00:30) |
| Reiter 3 | Scanner | Scanner | Zentraler Barcode-Scanner | V13 (03:36), V15 (00:23) |
| Reiter 4 | Suchen | Suchen | Freitextsuche für Produkte und Marken | V13 (03:36) |
| Reiter 5 | Mehr | Mehr | Einstellungen, Profil und "CodeCheck Pro" | V13 (03:36), V15 (00:50) |
| **Unten (Open Food Facts)**| | | | |
| Reiter 1 | Scanner | Scanner | Barcode-Scanner über die Kamera | V16 (04:01) |
| Reiter 2 | Comparer | Vergleichen | Produkt-Vergleichstool | V16 (04:01) |
| Reiter 3 | Accueil | Startseite | Allgemeine Infos zur Datenbank und Umfragen | V16 (04:01) |
| Reiter 4 | Historique | Verlauf | Liste der gescannten Produkte mit Score-Icons | V16 (04:01) |
| Reiter 5 | Vos listes | Ihre Listen | Erstellte Produktlisten des Nutzers | V16 (04:01) |

---

## ## Startseite (von oben nach unten)

### 1. Yuka-App
*Widerspruch & Abwägung:* Ältere Versionen (**Video 2**, 00:21; **Video 20**, 04:06; **Video 33**, 00:17) starten standardmäßig im Reiter "History" (Verlauf). Neuere Live-Demonstrationen (**Video 5**, 01:21; **Video 9**, 01:45; **Video 12**, 00:24; **Video 27**, 03:31; **Video 28**, 05:47) belegen, dass die App **direkt im aktiven Kamera-Suchmodus** startet, sofern dieser Reiter beim Schließen aktiv war oder die App-Einstellung dies erzwingt.

**Aufbau im direkten Kamera-Startmodus (oben nach unten):**
* **Kopfzeile:** Blitz-Symbol (Taschenlampe) zur Ausleuchtung in dunklen Geschäften (oben links/rechts; **Video 20**, 04:58; **Video 28**, 05:47) und optional ein Ton-Symbol (oben rechts; **Video 22**, 00:17).
* **Zentrum:** Quadratischer Kamera-Suchbereich mit weißem Rahmen (beschriftet mit dem Scan-Engine-Dienstleister "SCANDIT") zum präzisen Anvisieren des Barcodes (**Video 20**, 05:00; **Video 28**, 05:47).
* **Fußbereich:** Ein hochschiebbares Info-Sheet ("Bottom Sheet") mit dem Ergebnis des allerletzten Scans (**Video 18**, 00:46) über der standardmäßigen 5-Reiter-Menüleiste.

**Aufbau im Verlaufs-Startmodus (oben nach unten - falls kein Scan vorhanden, V33, 00:17):**
* **Kopfzeile:** Titel "History" mit Papierkorb-Symbol (rechts) zum Leeren des Verlaufs sowie Info-Symbol.
* **Mitte:** Comic-Illustration einer Karotte mit Einkaufswagen und dem Text "NO PRODUCTS - Scan a product's barcode to begin."
* **Aktionsknopf:** Auffälliger, grüner Button "Scan a product" zum manuellen Aktivieren der Kamera.

### 2. CodeCheck-App
Die App öffnet sich **nicht** direkt in der Kamera, sondern startet im Newsfeed (**Video 14**, 00:20; **Video 15**, 00:00):
* **Kopfzeile:** App-Logo "codecheck" (mittig) und Profil-Icon (rechts).
* **Werbeblock:** Festes Werbebanner mit "Anzeige abschalten x" (führt zur Bezahlseite).
* **Hauptbereich:** Vertikal scrollbare Kacheln mit Magazin-Artikeln und integrierten Werbe-Bannern.
* **Scanner-Aufruf:** Die Kamera wird über den markierten mittleren Menüreiter oder einen unten rechts schwebenden blauen Knopf (Floating Action Button) mit Lupe/Barcode-Symbol gestartet (**Video 14**, 00:20).

---

## ## Kernabläufe

### Ablauf 1: Scan → Ergebnis (Yuka)
1. **Schritt 1:** Der Nutzer richtet die aktive Kamera ohne Klick auf den Barcode aus (**Video 5**, 01:21). *[0 Tipps]*
2. **Schritt 2:** Der Barcode wird automatisch erfasst (akustisches Signal ertönt). *[0 Tipps]*
3. **Schritt 3:** Am unteren Bildschirmrand schiebt sich sofort eine kompakte Vorschau-Karte ("Bottom Sheet") hinein, die das Produktbild, den Namen, die Marke, die Punktzahl (0–100) und das farbige Bewertungswort zeigt (**Video 5**, 01:22; **Video 20**, 05:34). *[0 Tipps]*
4. **Schritt 4:** Der Nutzer wischt die Karte nach oben oder tippt sie an, um die vollständige Detail-Ergebnisseite zu öffnen (**Video 5**, 01:29; **Video 20**, 05:59). *[1 Tipp/Geste]*  
*Gesamtzahl der Interaktionen:* **1 Geste/Tipp** (Quelle: **Video 5**, **Video 20**, **Video 28**).

### Ablauf 2: Zusatzstoff-Detail (Yuka)
1. **Schritt 1:** Auf der Ergebnisseite im Block "Negatives" oder "Additives" auf den Zusatzstoff-Bereich tippen (**Video 2**, 02:12; **Video 22**, 00:24). *[1 Tipp]*
2. **Schritt 2:** In der geöffneten Zusatzstoff-Liste auf einen spezifischen Zusatzstoff (z. B. "E341" oder "Aspartam") tippen (**Video 2**, 02:19; **Video 22**, 00:25). *[1 Tipp]*
3. **Schritt 3:** Die Detailseite öffnet sich und zeigt den Namen, die E-Nummer, die Risikostufe mit Farbpunkt, die funktionelle Kategorie (z. B. Geschmacksverstärker), Erläuterungstexte sowie ausklappbare Links zu wissenschaftlichen Quellen ("SCIENTIFIC SOURCES") (**Video 2**, 02:19; **Video 5**, 03:00; V20, 08:49). *[0 Tipps]*  
*Gesamtzahl der Interaktionen:* **2 Tipps** (Quelle: **Video 2**, **Video 22**).

### Ablauf 3: Unbekanntes Produkt erfassen (Community-Funktion am Beispiel CodeCheck & Yuka)
1. **Schritt 1:** Barcode eines nicht in der Datenbank vorhandenen Produkts scannen (**Video 11**, 02:59; **Video 15**, 07:35).
2. **Schritt 2:** Es erscheint die Meldung "Unbekanntes Produkt" mit der Schaltfläche "INFORMATIONEN HINZUFÜGEN" bzw. "Produkt jetzt erfassen" (**Video 11**, 03:04; **Video 15**, 07:35). *[1 Tipp]*
3. **Schritt 3:** Auswahl der Erfassungsmethode: "Kategorie auswählen" (Lebensmittel / Kosmetik) oder "Produkt fotografieren" (**Video 11**, 03:08; **Video 15**, 07:35). *[1 Tipp]*  
*Gesamtzahl der Interaktionen:* **2 Tipps** (Quelle: **Video 11**, **Video 15**).

---

## ## Weitere Bildschirme

### Aufbau der Ergebnisseite (am Beispiel Yuka)
Die Ergebnisseite ist modular aufgebaut und priorisiert Informationen dynamisch je nach Bewertung (**Video 23**, 00:27):
* **Kopfbereich:** Produktbild, Name, Marke, kreisrunde Gesamtpunktzahl (0 bis 100), Farbindikator und Bewertungswort (**Video 5**, 01:29; **Video 20**, 06:04).
  * **Noten, Farbstufen und Wörter:**
    * **Dunkelgrün / "Excellent" (Ausgezeichnet):** 75–100 Punkte (z. B. **Video 19**, 01:02).
    * **Hellgrün / "Good" (Gut):** 50–74 Punkte (z. B. **Video 19**, 01:08).
    * **Orange / "Poor" (Mittelmäßig/Mangelhaft):** 25–49 Punkte (z. B. **Video 19**, 01:13).
    * **Rot / "Bad" (Schlecht):** 0–24 Punkte (z. B. **Video 19**, 01:17).
* **Dynamische Block-Priorisierung:** 
  * Bei *gut* bewerteten Produkten folgt der Block **"Positives"** an erster Stelle, gefolgt von "Negatives" (**Video 23**, 00:55).
  * Bei *schlecht* bewerteten Produkten steht der Block **"Negatives"** (Zusatzstoffe mit hohem Risiko, Fett, Salz, Zucker) ganz oben (**Video 23**, 00:27).
* **Nachteile / Vorteile:** Einzelne Zeilen mit Symbolen, konkreten Werten und farbigen Fortschrittsbalken oder Punkten (z. B. Natrium 125 mg "Too salty" in Rot; Protein 2g "Excellent quantity" in Grün) (**Video 2**, 00:51; **Video 5**, 04:38).
* **Zusatzstoffe (Additives):** Kennzeichnung von Risiko-Klassen über farbige Punkte: *High risk* (Rot/Hazardous), *Moderate risk* (Orange), *Limited risk* (Gelb), *Risk-free* (Grün) (**Video 5**, 02:23; **Video 8**, 21:31).

### Alternativen
* **Direkt im Produkt-Ergebnis:** Schlecht bewertete Produkte zeigen ganz unten den Block "Recommendations" (Empfehlungen) mit horizontal wischbaren Alternativen (Bild, Name, Score, Bewertungswort) (**Video 5**, 03:29).
* **Gegenüberstellungs-Reiter (Yuka "Recs" / "Alternativen"):** Zeigt eine fortlaufende, zweispaltige Liste aller gescannten Produkte mit direkt zugewiesenen gesünderen Alternativen (Rotes Kreuz für das gescannte Produkt, grüner Haken für die Empfehlung) (**Video 2**, 04:04; **Video 13**, 01:29; **Video 20**, 11:21).

### Verlauf (Liste, Filter)
* **Darstellung:** Chronologische, zeitlich gegliederte Liste gescannter Artikel (z. B. "Yesterday", "2 hours ago") mit Produktbild, Name, Marke, Punktzahl und Farblabel (**Video 2**, 00:21; **Video 20**, 04:07).
* **Filter/Optionen:** Ganz oben kann zwischen den Reitern "Favorites" (Favoriten) und "History" (Verlauf) umgeschaltet werden (**Video 8**, 25:28; V18, 02:04). In der Kopfzeile befinden sich Symbole für Suche/Filter und ein Papierkorb zum Löschen (**Video 9**, 00:54; **Video 18**, 02:04).

### Suche
* **Yuka:** Für Gratis-Nutzer ist die Freitextsuche über den Such-Reiter gesperrt (Schloss-Symbol mit Hinweis auf Premium; **Video 20**, 17:17). Premium-Mitglieder nutzen eine obere Suchleiste ("Search for a product"), die bei der Eingabe Treffer nach "History" und "Other products" (inkl. Bild und Bewertung) filtert (**Video 2**, 06:50; **Video 8**, 34:50).
* **CodeCheck:** Eine Suchmaske ist direkt im Scanner-Bildschirm oben integriert (**Video 13**, 03:46; **Video 15**, 01:23).

### Profil / Vorlieben und Warnungen
* **Ernährungsvorlieben (Yuka Premium):** Im Profil unter "Food preferences" lassen sich Filter wie "PALM OIL FREE", "GLUTEN-FREE", "LACTOSE-FREE", "VEGETARIAN" und "VEGAN" aktivieren (**Video 20**, 17:29).
* **CodeCheck:** Bietet ähnliche persönliche Ratings im Profil (Vegan, Laktosefrei, Glutenfrei, ohne Palmöl; **Video 15**, 08:40).
* **Open Food Facts:** Blendet beim Öffnen einer Ergebnisseite automatische, farbige Warn-Overlays ein (z. B. "Non végétalien" in Rot; **Video 16**, 04:25).
* **Aktivismus-Funktion ("Call out the brand"):** Bei Produkten mit risikoreichen Zusatzstoffen generiert Yuka eine E-Mail-Vorlage an den Hersteller oder leitet den Nutzer mit einem kopierten Beschwerdetext direkt auf das Instagram-Profil des Herstellers weiter, um dort zu kommentieren (**Video 12**, 02:02; **Video 28**, 12:34).

---

## ## Einstieg und Bezahlseite

### 1. Einstieg und Onboarding
* **Yuka:** Der Erststart führt durch ein Onboarding aus 3-4 Wisch-Bildschirmen, die die Unabhängigkeit und Funktionsweise der App betonen (**Video 10**, 00:18). Danach öffnet sich eine zwingende Registrierungsmaske ("Sign up / Log in") mit den Optionen "Continue with email" oder "Continue with Facebook" (**Video 10**, 00:23; **Video 20**, 03:45).
* **CodeCheck:** Ermöglicht das Scannen direkt ohne Anmeldung (**Video 15**, 01:23). Die Registrierung über Facebook oder Google ist optional (**Video 14**, 07:18).

### 2. Bezahlseite und Preismodelle

#### Yuka Premium
* **Wann:** Aufrufbar bei Klick auf gesperrte Funktionen (z. B. Freitextsuche, Diät-Präferenzen) oder über Menü-Links ("Become a member") (**Video 20**, 16:54).
* **Modell:** "Pay what you want" (Zahle, was du willst) über einen jährlichen Schieberegler (Slider) ohne feste Bindung (**Video 2**, 06:26; **Video 20**, 16:54).
* **Preise:** 
  * *USA/Kanada:* Empfohlene Spanne von 10 $ bis 20 $ pro Jahr (**Video 2**, 06:28; **Video 8**, 00:32). Eine Nutzerin in Kanada zahlte 25 CAD pro Jahr (**Video 29**, 02:58).
  * *Europa:* Im System-Text werden 15 € pro Jahr genannt (**Video 8**, 28:05).
* **Testzeit:** Keine Probezeit erwähnt.
* **Gratis-Grenze:** Kamera-Scanning, der Verlauf und Produktempfehlungen sind unbegrenzt gratis (**Video 20**, 17:49; **Video 24**, 00:19). Freitextsuche, Offline-Modus und personalisierte Diät-Warnungen erfordern Premium (**Video 20**, 16:54).

#### CodeCheck Pro
* **Wann:** Aufrufbar über den Link "abschalten X" neben Werbebannern oder im Menü (**Video 14**, 00:48).
* **Stufen und Preise:** 
  * 1 Monat: 2,99 € (**Video 14**, **Video 15**).
  * 6 Monate: 10,99 € (**Video 14**, **Video 15**).
  * 12 Monate: *Widerspruch & Abwägung:* In Video 14 (2020) werden 14,99 € genannt. Im neueren Video 15 (2020/2021) werden 19,99 € aufgerufen. Der neuere Preis von **19,99 € pro Jahr** gilt.
* **Gratis-Grenze:** 
  * *Widerspruch & Abwägung:* In Video 15 ist die Gratis-Version zeitlich unbegrenzt nutzbar, enthält jedoch massive Werbebanner. In Video 13 (04:14) wird im Scanner eine strenge Limitierung eingeblendet ("Noch 5 Gratis-Aufrufe / 5 Scans in 4 Tagen"). Da Video 13 jünger ist (2024), gilt: Die Gratis-Version schränkt die Anzahl aufeinanderfolgender Scans pro Woche aktiv ein.

---

## ## Stärken und Beschwerden laut Videos

### Stärken
1. **Glaubwürdigkeit durch Unabhängigkeit:** 100 % werbefrei (Yuka) und unbeeinflusst von Markenbudgets (**Video 10**, **Video 24**, **Video 29**).
2. **Hervorragende Scan-Geschwindigkeit:** Automatische Erfassung in Bruchteilen einer Sekunde ohne manuelles Auslösen (**Video 5**, **Video 9**, **Video 11**, **Video 18**).
3. **Wissenschaftliche Transparenz:** Direkt verlinkte Primärquellen (z. B. EFSA-Studien) bei bedenklichen Inhaltsstoffen (**Video 2**, **Video 20**, **Video 28**).
4. **Didaktische Zusatzstoff-Aufbereitung:** Zuordnung von E-Nummern zu verständlichen Risikoklassen und funktionellen Klassen (**Video 5**, **Video 20**, **Video 33**).
5. **Ergonomische Datenstruktur:** Nutzung von Bottom-Sheets für schnelle Scan-Folgen und logische Reiter auf der Detailseite (**Video 16**, **Video 18**, **Video 20**).

### Beschwerden & Kritikpunkte
1. **Dogmatische Fett- und Kalorienabwertung:** Der Nutri-Score führt zu absurden Verzerrungen. Reichhaltige Naturprodukte (wie Parmesan- oder Cheddar-Käse) werden schlechter bewertet (30/100) als hochgradig verarbeitete Schoko-Cerealien (36/100) (**Video 29**, **Video 30**).
2. **Ignorieren der Verzehrmenge (Dosis):** Unbedenkliche Süßungsmittel (wie Stevia oder Mönchsfrucht) oder Hilfsstoffe werden pauschal als "High-risk" eingestuft, ohne die im Alltag verzehrte Dosis zu berücksichtigen (**Video 29**, **Video 30**).
3. **Pauschalierte Notendeckelung:** Sobald ein einziger Zusatzstoff als "High-risk" gilt, wird das gesamte Produkt automatisch auf maximal 49/100 Punkte abgewertet, selbst wenn es biologisch und nährwerttechnisch makellos ist (**Video 28**, 03:35).
4. **Fehler in der Produktdatenbank:** Falsch interpretierte Portionsgrößen (z. B. Kalorien einer Familienpizza als Einzelportion gewertet; **Video 28**, 10:04) sowie identische Produkte mit stark abweichenden Bewertungen (Doppeleinträge; **Video 29**, 07:45).
5. **Unerreichbare Alternativvorschläge:** Empfohlene Produkte sind teilweise extrem teuer oder im Land des Nutzers gar nicht im Handel verfügbar (**Video 29**).
6. **Fehlende Allergenwarnungen in der Gratisversion:** Essenzielle Gesundheitsdaten (wie Gluten- oder Laktosewarnungen) sind bei Yuka hinter einer Bezahlschranke gesperrt (**Video 24**).

---

## ## Empfehlungen für unsere App

Für die Konzeption von **Zutatenklar** lassen sich aus den Stärken und Schwachstellen der Konkurrenz folgende strategische Vorgaben ableiten:

1. **Dynamisches, dosisreguliertes Bewertungssystem:** Vermeidung starrer Nutri-Score-Inkonsistenzen. Hochwertige, naturbelassene Fette (z. B. Kokos- oder Olivenöl) und natürliche Süßstoffe (Stevia) dürfen nicht pauschal abgewertet werden. Die Zutatenqualität und der Verarbeitungsgrad (z. B. NOVA-Score) müssen schwerer wiegen als die reine Makronährstoff-Tabelle.
2. **Bottom-Sheet-Vorschau für schnelles Arbeiten:** Der Kamerasuchlauf muss extrem performant im Hintergrund laufen. Ergebnisse ploppen direkt als halboffenes Overlay-Fenster auf. Dies ermöglicht eine hohe Scan-Frequenz direkt am Verkaufsregal, ohne den Nutzer mit Vollbildwechseln zu blockieren.
3. **Kontextsensitive Detail-Anordnung:** Zeigt ein Produkt schlechte Werte, stehen die "Nachteile" und "Zusatzstoffe" oben, unmittelbar gefolgt von "Alternativen". Ist ein Produkt exzellent bewertet, rücken die "Vorteile" nach oben und die Alternativsuche entfällt zugunsten von Komfort-Optionen (Favorisieren, Teilen).
4. **Lokalisierte und bezahlbare Produkt-Alternativen:** Die vorgeschlagenen Ausweichprodukte müssen im selben regionalen Markt physisch verfügbar und preislich in einer ähnlichen Liga angesiedelt sein wie das gescannte Produkt.
5. **Wissenschaftlicher Beleg-Standard:** Jede Risiko-Abwertung eines Zusatzstoffs muss über ein ausklappbares Feld direkt mit Primärstudien oder Statements anerkannter Behörden (z. B. BfR, EFSA) belegt werden, um der App jegliche Willkür abzusprechen.
6. **Allergen- und Diät-Schutz im Free-Tier:** Essenzielle gesundheitliche Schutzfunktionen (Allergenwarnungen für Zöliakie, Laktoseintoleranz etc.) müssen für alle Nutzer kostenfrei zugänglich sein. Komfortfunktionen wie Offline-Datenbank-Downloads, Einkaufslisten-Exporte oder grafische Ernährungsstatistiken dienen als Monetarisierungs-Hebel.
7. **Niedrigschwelliges Crowdsourcing:** Erkennt die Kamera ein unbekanntes Produkt, wird dem Nutzer ein extrem einfacher, geführter 2-Schritt-Assistent (Foto der Nährwerttabelle + Barcode) angeboten, um die Datenbank organisch und fehlerfrei wachsen zu lassen.

---

## ## Lücken (was kein Video zeigt)

Folgende Aspekte werden in keinem der ausgewerteten Videos visualisiert oder erklärt:
* **Prüf- und Verifikationsprozesse der Datenbank:** Es wird nicht gezeigt, wie eingereichte Produkte der Community auf Richtigkeit geprüft und Freigaben erteilt werden.
* **Technischer Abgleich der Bio-Zertifizierung:** Wie die App im Hintergrund die Echtheit von Bio-Siegeln verifiziert, bleibt offen.
* **Algorithmus der Alternativ-Berechnung:** Die exakte mathematische Formel, nach welcher Gewichtung der Nährwert- und Zusatzstoff-Katalog zu einer Endnote zwischen 0 und 100 verrechnet wird, wird nicht offengelegt.
* **Offline-Modus in der Praxis:** Kein Video demonstriert den tatsächlichen Scan-Vorgang im Offline-Modus (ohne Netzverbindung) auf dem Smartphone-Bildschirm.
* **Datenschutz und Registrierungs-Sicherheit:** Wie die übermittelten E-Mail-Adressen, Namen oder Facebook-Verknüpfungen im Backend verschlüsselt und geschützt werden, wird nicht thematisiert.
