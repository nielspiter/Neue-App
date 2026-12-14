# Video-Auswertung: Konkurrenz gegen Kilovia (Apps/Wegbuch)

Stand 14.12.2026 · Grundlage: `docs/leitbild/videos/Wegbuch/` auf `claude/project-thread-cznay1` (ZUSAMMENFASSUNG.md und
32 Einzel-Auswertungen `video-NN-*.md`; 4 Videos sind doppelt ausgewertet, also **28 verschiedene Videos**), verglichen mit dem
Code in `Apps/Wegbuch/Sources/` sowie `SOLL.md`, `LEITBILD.md` und `RECHERCHE.md`.
Die Video-Auswertungen sind maschinell (Gemini). Zahlen und wörtliche Texte vor dem Übernehmen ins Soll stichprobenartig prüfen.
Gezeigte Apps: vor allem **Driversnote** (Leitbild), dazu MileIQ (Wischen), Vimcar und Lexware/AutoLogg (Stecker, deutsche 7-Tage-Frist),
UZYTAK (Kacheln, Einmalkauf) und Voice Expense (Sprache).

---

## 1. Die wichtigsten Abläufe der Konkurrenz, Bild für Bild

### 1.1 Menüführung
- **Driversnote heute (Video 5, 14, 23):** 5 Plätze unten: **Posteingang · Alle Fahrten · ＋ (Mitte, rund, grün) · Bericht · Einstellungen**.
  Ältere Fassung (Video 1, 2, 4, 25): Fahrten · Berichte · ＋ · Orte · Einstellungen, oben zwei Reiter „Zu prüfen 21“ und „Alle“.
  Der erste Reiter wurde also von „Fahrten“ zu „Posteingang“ umgebaut. Kilovia hat genau diese neue Ordnung (Eingang · Fahrten · NEU · Bericht · Mehr).
- **MileIQ:** früher nur ein Seitenmenü, seit 2025 4 Reiter mit Symbolen ohne Beschriftung (Routen, Orte, Fahrzeuge, Einstellungen).
- **Vimcar:** Seitenmenü (Hamburger) mit 8 bis 9 Punkten (Fahrtenbuch, Kosten, Export, Statistik, Fahrzeug, Profil …).

### 1.2 Startseite Driversnote (oben nach unten)
1. Schalter **„Auto-Erfassung“** (grün, wenn an) und daneben **„Einrichten“** (Video 1, 2, 3, 5, 23, 25).
2. **Fahrzeug-Auswahl** oben rechts (Video 25; bei Vimcar/UZYTAK mit Kennzeichen und Tachostand).
3. Kopf **„Posteingang 32“** mit Zähler und rechts **„Alle prüfen“**.
4. Optional: Summe der letzten 7 Tage mit Kurve (Video 25) oder Kilometer-Kacheln je Zweck (UZYTAK, Video 22).
5. **Fahrt-Karten**, nach Tag gruppiert: kleine Karte der Strecke, km und Betrag, Start/Ziel mit Uhrzeit, Schalter
   Geschäftlich/Privat, Papierkorb, „Notiz schreiben“, grüner Knopf **„Als geprüft markieren“**.
6. Ganz unten **„Alle bestätigen“**.
7. Leerer Posteingang (Video 23): Hinweis „Neue Fahrten erscheinen hier“ und Karte **„Frühere Fahrt nachtragen“** mit „Jetzt nicht“ / „Von Hand anlegen“.

### 1.3 Fahrt erkannt → einordnen (Driversnote, Video 1, 2, 3, 10, 14)
| Bild | Was passiert | Tipps |
| --- | --- | --- |
| 1 | Auto fährt los, App erkennt es im Hintergrund | 0 |
| 2 | Mitteilung auf dem Sperrbildschirm: „Fahrt wird aufgezeichnet“ | 0 |
| 3 | Nach dem Parken (bis ca. 5 Min. später): „Fahrt beendet – tippen zum Einordnen“ | 0 |
| 4 | Mitteilung antippen → App öffnet direkt den Posteingang | 1 |
| 5 | Auf der Karte „Geschäftlich“ oder „Privat“ tippen | 1 |
| 6 | „Als geprüft markieren“ → kurze Meldung „1 Fahrt bestätigt“ mit **„Rückgängig“** | 1 |
| | **Summe** | **3** (2, wenn der Zweck schon stimmt) |

### 1.4 Wisch-Einordnung (MileIQ, Video 6, 7, 12, 15, 16, 17, 21)
- Wisch nach rechts = geschäftlich, nach links = privat; Karte färbt sich und verschwindet: **1 Geste**.
- **Wischen und halten:** Kachelraster mit Unterzwecken (Besprechung, Kundenbesuch, Zwischen Büros, Besorgung, Bewirtung,
  Flughafen; privat: Arbeitsweg, Arzt, Ehrenamt, Umzug) → 1 Tipp. Zusammen 2 Schritte für Zweck **und** Anlass.

### 1.5 Deutsche Frist (Vimcar/Lexware, Video 8, 14, 15, 19)
- Fahrt landet im Posteingang. Privat: Fahrt antippen → „Privat“ = **2 Tipps**, keine Pflichtfelder.
- Betriebsfahrt: antippen → „Betriebsfahrt“ → Geschäftspartner (Vorschläge beim Tippen) → **„Anlass“ aus fester Liste**
  (Besprechung, Einkauf, Kundengespräch) → Speichern = **5 bis 7 Tipps**.
- Nach **7 Tagen** wird eine offene Fahrt gesperrt und als privat gebucht (ältere Fassung: nach 24 Std., aber noch änderbar).
- Mischfahrt: Schieberegler für Prozent/Kilometer in den Fahrtdetails (Video 8).

### 1.6 Fahrt von Hand (Driversnote, Video 1, 3, 14)
＋ → „Fahrt von Hand“ → Startadresse (Vorschläge beim Tippen) → Zieladresse → **App rechnet Strecken und bietet 2 bis 3 Routen
mit km zur Wahl** (z. B. 17,5 / 18,9 / 23,8 km) → „Auswählen“ → Zweck → „Fertig“. Etwa **7 bis 9 Tipps** plus Tippen der Adressen.
Vimcar: reine Felder für Datum, Uhrzeit, Start- und Zieladresse.

### 1.7 Kilometerstand (Driversnote, Video 23; UZYTAK, Video 22)
＋ → „Kilometerstand eintragen“ → Fahrzeug, Datum → **7-stellige Ziffernwalze** → Sichern = 4 bis 5 Tipps plus Drehen.
Im Fahrzeug einstellbar: „Frag mich monatlich / wöchentlich / täglich / nie“. UZYTAK fragt nach jeder Fahrt:
„GPS hat 2,9 km gemessen – mit dem Tacho vergleichen“.

### 1.8 Bericht (Driversnote, Video 4, 11, 13, 14)
Bericht → Zeitraum (Monat, „dieses Jahr“, „letztes Jahr“, Kalender) → Fahrtart (alle/geschäftlich/privat) → Fahrzeug →
Schalter „Tachostand ausblenden“, „0-km-Fahrten ausblenden“ → Vorschau mit Summen → **„Als PDF“ / „Als Excel“** → teilen
oder per E-Mail senden. 6 bis 8 Tipps. Dazu „Berichts-Erinnerung“ (z. B. monatlich). PDF: Kopf mit Fahrer und Zeitraum,
Summentabelle, Fahrtenliste, Unterschriftszeilen, bei Driversnote ein QR-Code zur Echtheitsprüfung.
UZYTAK: PDF + Excel zusammen als ZIP für den Steuerberater.

### 1.9 Einstieg (Driversnote, Video 5, 23)
Konto (Apple/Google/E-Mail) → Standort **„Immer“** mit Erklärung → Bewegung & Bluetooth → „Geschafft, dein Fahrtenbuch füllt sich
von selbst“ → sofort **„+ Zuhause“ / „+ Büro“** anlegen → Startseite.

---

## 2. Funktions-Vergleich

Aufwand: S = bis 1 Tag, M = 2 bis 3 Tage, L = länger. Priorität: 1 = sofort, 2 = bald, 3 = später/vielleicht.

| Funktion | Konkurrenz (Video) | Kilovia heute (Datei) | Lücke? | Vorschlag | Aufwand | Prio |
| --- | --- | --- | --- | --- | --- | --- |
| Menü: Posteingang · Fahrten · ＋ · Bericht · Einstellungen | Driversnote neu (5, 14, 23) | genau so, eigener Stil, Zähler am Reiter (`RootView.swift` `WegDock`) | nein | – | – | – |
| Mitteilung „Fahrt beendet, jetzt einordnen“ | Driversnote, Voice Expense (1, 3, 10) | **fehlt**: erkannte Fahrt landet still im Eingang (`AutoTracker.swift` `save`), Mitteilungen nur zur Frist (`LogbookStore.swift` `DeadlineReminders`) | **ja, groß** | Mitteilung nach Fahrtende, Tipp öffnet Einordnen; dazu Knöpfe „Geschäftlich“ / „Privat“ direkt in der Mitteilung (0 Mal App öffnen) | M | 1 |
| Einordnen per Wisch | MileIQ (6, 7, 17) | ja: Eingang rechts = geschäftlich, links = privat/Arbeitsweg (`InboxView.swift`), Einordnen-Stapel mit Wisch (`ClassifyView.swift`) | nein | – | – | – |
| „Rückgängig“ nach Einordnen | Driversnote Meldung mit Undo (2) | **fehlt**: Wisch und „Alle bestätigen“ schreiben sofort eine Zeile in die Kette | **ja** | 5 Sek. Leiste „3 Fahrten eingeordnet · Rückgängig“; Eintrag erst danach in die Kette schreiben, damit kein Korrektur-Müll entsteht | S–M | 1 |
| Anlass aus Schnellauswahl, Partner-Vorschläge | Vimcar „Anlass“-Liste (8, 14), MileIQ Unterzwecke (6, 12) | Vorschlag nur aus Ort / früherer Fahrt (`Rules.suggestion`), sonst freies Textfeld (`ClassifyView.swift`, `TripEditorView.swift`) | **ja** | Chips unter „Reisezweck“: zuletzt benutzte Anlässe + feste Liste (Kundentermin, Besprechung, Material, Baustelle, Bank/Steuerbüro); Partner-Vorschläge beim Tippen aus eigenen Fahrten | S | 1 |
| Auto-Erfassung an/aus auf der Startseite | Driversnote Schalter + „Einrichten“ oben (1, 2, 23, 25) | nur unter Mehr (`MoreView.swift` `autoRule`) | ja, klein | Statuszeile oben im Eingang: „Automatik an · zuletzt 08:41“ bzw. „aus – einschalten“, Tipp springt zur Einstellung | S | 2 |
| Fahrt von Hand mit Routen-km | Driversnote rechnet 2–3 Routen (14) | Felder Start/Ziel, Orte-Chips, **km nur aus Tachoständen**; ohne Tacho = 0 km (`TripEditorView.swift`, `Trip.distance`) | **ja, groß** | Adressvorschläge beim Tippen und Streckenberechnung über Apples Karten (MapKit), Route wählen, km als Vorschlag; Tacho bleibt maßgeblich. Vorher Datenblatt prüfen (Adressen gehen an Apple, wie heute schon beim Ortsnamen der Automatik) | M–L | 2 |
| Fahrten zusammenführen (kurzer Halt) | Klage: Stopp an Schranke/Bäcker teilt Fahrt (16, 18) | Aufteilen ja, **Zusammenführen nein**; Automatik wartet 3 Min. Stillstand (`AutoTrip.swift` `stopAfter = 180`) | ja | „Mit nächster Fahrt zusammenführen“ im Fahrt-Editor (nur offene oder mit Grund), Regel `Rules.merge` | M | 2 |
| Rückfahrt anlegen | – (nicht gezeigt) | ja, ein Tipp (`Rules.returnTrip`, Editor) | nein, Vorsprung | – | – | – |
| Mischfahrt / Umweg | Vimcar Schieberegler (8) | Aufteilen nach km + Feld „Umweg“ (`Rules.split`, Editor) | nein | – | – | – |
| Fahrzeug wechseln | Driversnote/Vimcar Auswahl auf der Startseite (8, 25) | Auswahl in Fahrten, im Editor nachträglich mit Grund (`TripsView.swift`, `TripEditorView.swift`) | klein | bei mehr als 1 Fahrzeug: Fahrzeugname oben im Eingang, antippbar | S | 3 |
| Kilometerstand | Walze, 4–5 Tipps, Erinnerung monatlich/wöchentlich (23) | Zahl tippen, 3 Tipps, gelbe Unstimmigkeit (`OdometerView` in `TripEditorView.swift`); **keine Tacho-Erinnerung**, Tacho-Foto noch nicht („odo.photoLater“) | ja | Erinnerung „Tachostand am Monatsende“ (über `DueReminders`), später Tacho-Foto | S (Erinnerung), L (Foto) | 2 / 3 |
| Tacho-Abgleich nach Fahrt | UZYTAK „GPS hat 2,9 km gemessen“ (22) | GPS-km werden gespeichert (`gpsKm`), aber nicht als Abgleich angeboten | ja, klein | im Einordnen: „GPS 12,4 km – Tachostand Ende vorschlagen: 84 542“ (Start + GPS-km) | S | 2 |
| 7-Tage-Frist | Vimcar sperrt und bucht privat (14, 19) | Fristzähler, älteste oben, Erinnerung 2 Tage vorher, spät eingeordnet sichtbar markiert (`Rules.deadline`, `classifiedLate`) | nein (bewusst anders, s. 4) | Erinnerung zusätzlich am Tag 6 und 7 („noch 3 Fahrten offen“) | S | 3 |
| Bericht | Zeitraum, Fahrtart, Fahrzeug, PDF/Excel, E-Mail, Erinnerung (4, 14) | letzte 4 Monate + Jahr, Fahrzeug, Prüfzeilen, PDF + CSV teilen, Protokoll im PDF (`ReportView.swift`, `Report.swift`) | klein | freier Zeitraum (Vorjahr!), Bericht-Erinnerung zum Monatsersten; ZIP für Steuerberater optional | S–M | 3 |
| Orte / Zuhause + Büro im Einstieg | Driversnote Einstieg „+ Zuhause / + Büro“ (23) | Orte nur unter Mehr (`PlacesView`), Einstieg fragt nur Fahrzeug (`FirstSetupView`) | ja | im Einstieg nach dem Fahrzeug: „Zuhause“ und „Büro“ (je mit Zweck); aus einer Fahrt heraus „Ziel als Ort merken“ | S | 2 |
| Arbeitszeiten | je Wochentag eigene Uhrzeit (2, 12, 16) | ein Zeitfenster für gewählte Tage (`WorkHours`) | klein | genügt für Testversion 1 | M | 3 |
| Karte der Strecke | Driversnote Mini-Karte (2, 5); Vimcar nur Luftlinie | keine Karte, nur Adressen | – | bewusst weggelassen (s. 4) | – | – |
| Kosten/Belege | Vimcar (14, 15) | nicht vorhanden | ja | außerhalb des Solls; erst nach Freigabe des Inhabers | L | 3 |
| Bluetooth-Plakette, OBD-Stecker, Konto, Web, Teams | Driversnote, Vimcar | bewusst nicht | – | – | – | – |

---

## 3. Bedienwege: wo Kilovia mehr oder weniger Schritte braucht

| Aufgabe | Konkurrenz | Kilovia heute | Kilovia nach Umbau |
| --- | --- | --- | --- |
| Erkannte Fahrt einordnen | 3 (Mitteilung → Zweck → bestätigen) | App selbst öffnen (man weiß nicht, dass eine Fahrt da ist) + **1 Wisch** = 2 | **1** (Knopf in der Mitteilung) |
| Geschäftsfahrt mit Anlass + Partner | Vimcar 5–7, MileIQ 2 (Wisch + Kachel) | Wisch, dann Fahrt öffnen, Anlass und Partner tippen = 4–6 + Tastatur (wenn kein Ort-Vorschlag) | 3 (Fahrt öffnen, Anlass-Chip, Partner-Vorschlag) |
| Alle offenen bestätigen | 2 | **1** (Knopf unten im Eingang) | 1 + Rückgängig |
| Fahrt von Hand | 7–9, km automatisch | ca. 8–10 + zwei Tachostände tippen; ohne Tacho keine km | 6–8, km aus Route |
| Kilometerstand | 4–5 | **3** + Zahl | 3, mit Erinnerung |
| Monats-PDF | 6–8 | **3** (Bericht → Monat → PDF teilen) | 3 |
| Fahrt am Bäcker zerteilt | nicht lösbar in der App | nur löschen/ändern mit Grund | 2 (Fahrt öffnen → zusammenführen) |

**Wo Kilovia heute mehr Schritte braucht:** (1) keine Mitteilung nach der Fahrt, (2) Anlass/Partner nur per Tastatur,
(3) Fahrt von Hand ohne Kilometer-Rechnung, (4) Auto-Erfassung nur über Mehr erreichbar, (5) kein Rückgängig – ein falscher Wisch
kostet eine Korrektur mit Begründung (Fahrt öffnen, Zweck ändern, Grund tippen, sichern = 4 + Tastatur).

---

## 4. Was Kilovia bewusst anders oder besser macht

1. **Änderungsverlauf in der App, nicht nur im PDF,** mit Prüfsummen-Kette; jede Korrektur bleibt sichtbar (Driversnote: nur Anhang im PDF).
2. **Keine Zwangs-Sperre nach 7 Tagen:** statt „automatisch privat“ wie bei Vimcar bleibt die Fahrt einordbar, wird aber im Buch
   und im Bericht als „nach Frist eingeordnet“ markiert. Ehrlicher, und niemand verliert Geschäftsfahrten.
3. **Ein Wisch mit Begründung:** der Vorschlag nennt den Grund („gespeicherter Ort Büro“, „in Arbeitszeit 8–17“), der Nutzer sieht, warum.
4. **„Alle bestätigen“ mit 1 Tipp** statt 2; Monats-PDF in 3 statt 6–8 Tipps; Kilometerstand in 3 statt 4–5.
5. **Ohne Konto, alles auf dem iPhone,** keine Cloud, kein Web. Startet immer (Klagen über Anmeldung bei der Konkurrenz).
6. **Keine Karte, keine gespeicherte Route:** nur Start, Ziel und km (wie Vimcars Luftlinie, Schutz der Privatsphäre).
7. **Sparsame Automatik:** Ortswechsel + Bewegungssensor, genaue Ortung nur während der Fahrt (`AutoTracker.swift`) – Antwort auf die häufigste Klage (Akku).
8. **Rückfahrt mit einem Tipp, Aufteilen nach km, Fahrzeug nachträglich wechseln** – zeigt kein Konkurrenz-Video.
9. **Lücken im Tachostand** werden in Fahrten und im Bericht gezeigt (Fahrten gehen bei der Konkurrenz unbemerkt verloren).
10. **Ehrliche Gratisgrenze** (15 neue Fahrten im Monat, Lesen und Export immer frei) und deutlich niedrigerer Preis als 150 €/Jahr.
11. **Kurzstrecken unter 500 m** werden bewusst verworfen (Umparken); keine Datenflut, kein verbrauchtes Gratis-Kontingent.

---

## 5. Die 5 wichtigsten nächsten Bauaufgaben (in dieser Reihenfolge)

1. **Mitteilung nach erkannter Fahrt mit Einordnen-Knöpfen.** Nach Fahrtende: „Fahrt 12,4 km Büro → Meier GmbH · Vorschlag geschäftlich“;
   Knöpfe „Geschäftlich“ / „Privat“ ordnen ohne App-Öffnen ein (Korrekturzeile „Eingeordnet“ wie heute), Tippen auf die Mitteilung öffnet
   das Einordnen. Abschaltbar unter Mehr.
   Dateien: `Sources/AutoTracker.swift` (`save` → Mitteilung planen), `Sources/WegbuchApp.swift` (Mitteilungs-Empfänger, Knopf-Kategorie),
   `Sources/LogbookStore.swift` (`classify` von außen), `Sources/Views/RootView.swift` (Sprung ins Einordnen), `Sources/Views/MoreView.swift`
   (Schalter), Texte DE/EN (`Resources/…`, `scripts/check_strings.py`), Tests `Tests/WegbuchTests.swift`.
2. **„Rückgängig“ nach Wisch und nach „Alle bestätigen“.** 5 Sekunden Leiste; Schreiben in die Kette erst danach (oder beim Verlassen).
   Dateien: `Sources/Views/InboxView.swift`, `Sources/Views/ClassifyView.swift`, `Sources/LogbookStore.swift` (wartende Einordnungen),
   `Sources/Views/Components.swift` (Leiste), Texte, Tests.
3. **Anlass-Chips und Partner-Vorschläge.** Zuletzt benutzte Anlässe zuerst, dann feste Liste; Partner aus eigenen Fahrten beim Tippen.
   Dateien: `Sources/Logbook.swift` (`Rules.recentReasons`, `Rules.recentPartners`), `Sources/Views/ClassifyView.swift`,
   `Sources/Views/TripEditorView.swift`, Texte, Tests.
4. **Fahrt von Hand mit Adressvorschlägen und Routen-Kilometern.** Adresssuche beim Tippen, 1 bis 3 Routen mit km zur Wahl,
   km als Vorschlag (Tachostand bleibt maßgeblich), Tachostand-Anfang aus dem letzten Stand vorbelegt. Vorher Datenblatt/APP.md ergänzen
   (Adressen an Apples Kartendienst).
   Dateien: neu `Sources/RouteLookup.swift`, `Sources/Views/TripEditorView.swift`, `Sources/Logbook.swift` (km-Quelle), `APP.md`, Texte, Tests.
5. **Fahrten zusammenführen + Tacho-Abgleich aus GPS.** „Mit nächster Fahrt zusammenführen“ (gleiches Fahrzeug, Abstand unter 30 Min.)
   und beim Einordnen „Tachostand Ende vorschlagen = Anfang + GPS-km“. Dazu Auto-Erfassungs-Zeile oben im Eingang und „Zuhause/Büro“ im Einstieg
   als kleine Beigaben.
   Dateien: `Sources/Logbook.swift` (`Rules.merge`, Tacho-Vorschlag), `Sources/LogbookStore.swift` (`merge`), `Sources/Views/TripEditorView.swift`,
   `Sources/Views/ClassifyView.swift`, `Sources/Views/InboxView.swift`, `Sources/Views/MoreView.swift` (`FirstSetupView`), Texte, Tests.

Danach (Prio 2–3): Tacho-Erinnerung am Monatsende, freier Berichtszeitraum mit Vorjahr, Ort aus Fahrt merken, Tacho-Foto.
