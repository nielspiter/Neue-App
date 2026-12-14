# Fahrtenbuch · Video 8: Vimcar Review 2025

Link: https://www.youtube.com/watch?v=YK5lJ8KXeEs · Zweck: Abgleich deutsche Fristen-Logik (7 Tage) · ausgewertet 2026-12-14 12:58 UTC mit gemini-3.5-flash (Google, Video direkt über den Link) · Tokens 99062 ein / 2725 aus.
Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.

Hier ist die strukturierte Auswertung des Videos gemäß deinen Vorgaben.

---

Ablage des Berichts: `docs/leitbild/videos/Wegbuch/`

## Steckbrief

- **Länge:** 18:01 Minuten
- **Sprache:** Deutsch
- **Art:** Testbericht / Produktvorstellung mit Sponsoring-Kennzeichnung („Werbung“)
- **Sichtbares Datum / App-Fassung:** Titel nennt „2025“, in der App ist das Datum „Sonntag, 3. August 2025“ zu sehen (05:54).
- **Gerät:** iPhone (iOS-Oberfläche im Mockup gezeigt) (05:48)
- **Gezeigte App(s):** Vimcar Fahrtenbuch (Mobile App), kurz Vimcar Firmenwagenrechner (Webseite, 16:17)

---

## Prüfung

1. **00:00** Melchior Neumann sitzt vor einer grünen Mooswand in einem dunklen Pullover und spricht in die Kamera.
2. **00:20** Einblendung einer Grafik/Tabelle auf weißem Grund zur „Berechnung betrieblicher Nutzungsanteil“ („mit 1%-Methode“ vs. „mit Fahrtenbuch“).
3. **00:36** Melchior hält ein physisches, blaues Papier-Fahrtenbuch der Marke Herlitz (Artikel 601) in der Hand und blättert darin.

---

## Befunde

### Menüleiste (Zahl, Namen und Reihenfolge der Reiter)
Am unteren Bildschirmrand befindet sich eine Menüleiste mit **3 Reitern** (05:54):
1. `"Fahrtenbuch"` (Fahrtenbuch) [Icon: Notizbuch/Liste]
2. `"Garage"` (Garage) [Icon: Auto]
3. `"Profil"` (Profil) [Icon: Personen-Silhouette]

### Startseite / Posteingang
- **Hauptansicht (Reiter `"Fahrtenbuch"`) (05:54):**
  - **Kopfbereich:** Dropdown zur Fahrzeugauswahl (aktuell `"Audi A3"`), oben rechts drei Icons (Export/Dokument, Statistiken/Diagramm, Filter/Suche).
  - **Fahrten-Liste:** Nach Datum gruppiert (z. B. `"Sonntag, 3. August 2025"`).
  - **Aufbau einer Fahrt-Karte (05:54):**
    - Abfahrtszeit und Ankunftszeit (z. B. `23:15`, `20:27`).
    - Start- und Zieladresse (z. B. `Am Friedrichshain 99, 10407 Berlin, Deutschland` und `Baskenland 1, 20457 Hamburg, Deutschland`).
    - Gefahrene Strecke in Kilometer (z. B. `292 km`).
    - Status-Icon rechts (z. B. rotes Schloss/Ordner-Icon für noch unkategorisiert oder privat, rotes Auto-Icon).
  - **Schalter Auto-Erfassung:** Nicht im Video (die Erfassung erfolgt automatisch über den Hardware-OBD-Stecker).
  - **Knopf „Alle prüfen“:** Nicht im Video.

### Deutsche Fristen-Logik (7 Tage)
- **Fristen-Logik (13:58–14:15):** Melchior erklärt explizit die GoBD-Konformität von Vimcar: Wenn Fahrten nach Ablauf einer gesetzlich relevanten Frist (7 Tage) vom Nutzer nicht kategorisiert wurden, bucht Vimcar diese Fahrten **automatisch unumkehrbar als Privatfahrt** ein. Damit wird verhindert, dass Fahrten nachträglich manipuliert werden, und die GoBD-Vorgabe (zeitnahe Erfassung) bleibt erfüllt.

### Ablauf „Fahrt erkannt → Mitteilung → Posteingang → Zweck wählen → Bestätigen“
- **Ablauf im Video:**
  1. *Fahrt-Erkennung:* Erleichtert durch den OBD-Stecker im Auto, welcher Fahrten selbstständig aufzeichnet (03:09). Push-Erinnerungen der App werden erwähnt (05:11), aber nicht live als Mitteilung im Video gezeigt („nicht im Video“).
  2. *Posteingang/Liste:* Fahrt erscheint automatisch in der Liste des Reiters `"Fahrtenbuch"` (06:48).
  3. *Fahrt auswählen (1 Tipp):* Tippen auf die Fahrt-Karte in der Liste öffnet die Detailansicht mit Karte und Kategorie-Schaltern (06:55).
  4. *Zweck/Kategorie wählen (1 Tipp):* Auswahl zwischen den Knöpfen `"Geschäftlich"`, `"Arbeitsweg"`, `"Privat"` oder `"Mischfahrt"` (07:58).
     - **Variante Privat:** Ein Tipp auf `"Privat"` schließt die Einordnung sofort ab (Gesamtaufwand: 2 Tipps) (10:13).
     - **Variante Geschäftlich / Betriebsfahrt (08:27):**
       - Formular `"Details zur Betriebsfahrt"` öffnet sich (08:27).
       - Felder: `"Firma"` (`"Firma hinzufügen"`), `"Partner"` (z. B. `Benjamin Esser`), `"Anlass"` (z. B. `Kundengespräch`), Schalter `"Kontakt speichern"`, `"Fahrer"` (z. B. `Maxim Mustermann`), `"Einen Kommentar hinzufügen"`.
       - Bei Tipp auf `"Anlass"` (09:18) öffnet sich eine Auswahlliste mit vordefinierten Begriffen (`Besprechung`, `Einkauf`, `Geschäftsessen`, `Inspektion`, `Kundengespräch`, `Reifenwechsel`, `Tanken`, `Umparken`, `Werkstatt`) oder Knopf `"+ Einen neuen Anlass hinzufügen"`.
       - Bei Tipp auf `"Fahrer"` (09:43) öffnet sich eine Fahrer-Liste oder `"+ Einen neuen Fahrer hinzufügen"`.
       - Tipp auf blauen Knopf `"Kategorisieren"` am unteren Rand (10:01).
       - Bestätigung im Dialog `"Aktualisieren oder neu erstellen?"` durch Tipp auf `"Als neuen Kontakt speichern"` oder `"Bestehenden Kontakt aktualisieren"` (10:02).
  - **Zahl der Tipps (geschätzt):** Privatfahrt = 2 Tipps. Betriebsfahrt = ca. 5–7 Tipps.

### Wisch-Einordnung (MileIQ)
- Nicht im Video (die Einordnung erfolgt ausschließlich über Antippen der Buttons `"Geschäftlich"`, `"Arbeitsweg"`, `"Privat"`, `"Mischfahrt"`).

### Fahrt von Hand
- Nicht im Video (Fahrten werden automatisch vom OBD-Stecker aufgezeichnet).

### Kilometerstand eintragen
- Nicht im Video (wird automatisch über die Fahrzeug-Diagnoseschnittstelle/OBD ausgelesen).

### Bericht erstellen (Filter, Vorschau, PDF/Excel, Aussehen des PDF, Änderungsprotokoll)
- **Ablauf Export (11:14):**
  1. Tipp auf das Dokumenten-Icon oben rechts im Fahrtenbuch-Reiter (1 Tipp).
  2. Bildschirm `"Fahrtenbuch Export"` öffnet sich (11:15).
  3. Tipp auf blauen Knopf `"Beispiel-Export anzeigen"` (1 Tipp).
- **Filter:** Im Hauptbereich `"Statistiken"` (10:41) gibt es Zeitfilter: `"Dieses Jahr"`, `"Letztes Jahr"`, `"Diesen Monat"`, `"Letzter Monat"`. Beim Export-Screen selbst werden keine separaten Filtermasken gezeigt.
- **Vorschau & Aussehen des PDF (11:18):**
  - Öffnet ein mehrseitiges PDF-Dokument (im Video steht oben `2 von 9`).
  - Zeigt Logo `"Vimcar BY SHIFTVM"`, Titel `"Fahrtenbuch"`, Datumszeitraum (z. B. `01.01.2025 - 08.08.2025`).
  - Enthält Tabellen mit Spalten für Datum, Adressen, KM-Stände, gefahrene KM, Fahrtzweck, Kontaktperson/Partner und Fahrer.
- **Excel:** Nicht im Video.
- **Änderungsprotokoll:** Nicht als eigene PDF-Seite gezeigt, jedoch erwähnt Melchior die GoBD-Zertifizierung durch KPMG (14:40), die Lückenlosigkeit und Unveränderbarkeit garantiert.

### Fahrzeuge / Orte / Arbeitszeiten
- **Fahrzeuge:**
  - Auswählbar oben links über ein Dropdown im Reiter `"Fahrtenbuch"` (06:09): Zeigt z. B. `"Audi A3"` (`B-JK 123`) und `"BMW 2er"` (`B-VI 456`).
  - Alternativ Verwaltung über den Reiter `"Garage"` (06:18) mit Auflistung der Fahrzeuge, Status (`"Eingerichtet"`) und Button `"Kompatibilität prüfen"`.
- **Orte:** Adressen können in den Fahrtdetails über ein Stift-Icon (07:18) manuell angepasst/geändert werden (`"Adresse manuell eingeben"`). Kontakte/Partner werden im Telefon-Adressbuch oder der App gespeichert (08:55).
- **Arbeitszeiten:** Nicht im Video.

### Einstieg (Land, Fahrzeug, Berechtigungen, Konto)
- Nicht im Video (die App ist im Video bereits fertig installiert und angemeldet).
- *Hardware-Einrichtung:* Es wird das Auspacken und Einstecken des OBD-Steckers („Vimcar OBD-Stecker“) sowie die Nutzung eines Verlängerungskabels/Adapters gezeigt (02:12–02:39).

### Bezahlseite (wann, Stufen, Preise, Gratisgrenze)
- **Wann gezeigt:** Bei 15:20 als Webseiten-Overlay („Vimcar Fahrtenbuch“ / „Direkt zur Bestellung“).
- **Stufen & Preise (genau wie gezeigt) (15:20):**
  - **12 Monate Vertragslaufzeit:** `24,90 € pro Monat zzgl. 19% MwSt.`
  - **24 Monate Vertragslaufzeit:** `21,90 € pro Monat zzgl. 19% MwSt.` („24% günstiger“)
- **Gratisgrenze / Testphase:** Nicht im Video.

---

## Was für unsere App wichtig ist

- **7-Tage-Zwangs-Privatbuchung als GoBD-Schutz:** Das automatische Umschalten unbearbeiteter Fahrten auf „Privat“ nach 7 Tagen schützt den Nutzer vor GoBD-Verstößen (Verlust der Steueranerkennung). Dies ist ein zentrales rechtliches Sicherheitsfeature für den deutschen Markt.
- **Mischfahrt-Aufteilung per Schieberegler:** Das UI-Muster für `"Mischfahrtdetails"` (08:13) mit Prozent/KM-Schiebereglern und `+`/`-`-Knöpfen löst das komplexe Problem der Aufteilung einer Fahrt in Geschäftlich, Arbeitsweg und Privat sehr anschaulich.
- **Extreme Zeiteffizienz bei Privatfahrten:** Privatfahrten benötigen genau **1 Tipp auf den Button „Privat“** ohne Pflichtfelder. Das minimiert Frustration bei alltäglichen Fahrten.
- **Luftlinien-Darstellung auf der Karte:** Die Karte zeigt lediglich eine direkte Verbindung (Luftlinie) zwischen Start- und Zielpunkt (07:34). Dies reicht dem Finanzamt aus und schützt die Privatsphäre (keine Aufzeichnung exakter Zwischenrouten/Straßen).
- **Vorlagen für Fahrtanlässe:** Eine integrierte Schnellauswahl für häufige Anlässe (`Kundengespräch`, `Tanken`, `Werkstatt`, `Einkauf`) reduziert Tipparbeit bei geschäftlichen Fahrten erheblich.
