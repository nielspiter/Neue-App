# Bildschirm-Katalog aus Videos: Fangbuch

Grundlage: 21 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos:**
- **Nr. 1 Fishbrain** (Leitbild laut `docs/BAUHANDBUCH.md`): Video 1, 4–8, 10, 17–20, 22–27, dazu Fishbrain-Teil von Video 12.
  - Mit App-Bildschirmen: V1, V5, V6, V7, V10, V12, V17, V18, V19, V20, V25, V27.
  - Nur Werbe- oder Store-Bilder, keine Bedienung: V4 (Review 2025 aus Werbematerial), V26 (eingeblendetes Werbevideo).
  - Nur Web, nicht die App: V22 (Fishbrain-Karte auf `takemefishing.org`).
  - **Ohne jeden Bildschirm, aussortiert für den Katalog** (nur mündliche Aussagen, als Randbeleg genutzt): V8, V23, V24.
  - Fassungen: V1 (undatiert, älteste Oberfläche, Menüleiste oben), V17 (um 2019), V18 (Beiträge Juni/Juli 2019), V19 (September 2019), V7/V6/V25 (gleicher Kanal, ab April 2022), V10 (undatiert, neuere Oberfläche), V20 (Januar 2023), V5 (März 2023), V12 (August 2024, **neueste datierte Fassung**), V27 (undatiert, Oberfläche wie V12).
- **Mitbewerber** (die Auswertungen legen nicht fest, wer Nr. 2 und wer Nr. 3 ist; hier nach Zahl der Belege geordnet):
  - **FishAngler:** V13 (Android, Fangdaten 2022), V14 (iPhone, undatiert).
  - **OnWater Fish** und **Navionics/Garmin Boating:** nur V12 (Vergleichsvideo, August 2024).
  - **Beissindex** (deutsche Beißzeit-App): nur V15; zeigt keine Fangbuch-App, sondern eine Wetter-/Beißzeit-Tabelle. Aufgenommen, weil der Zweck der Datei („Angel-App deutsch Beißzeit“) es so vorsieht.
- Nicht vorhanden: Video 2, 3, 9, 11, 16, 21 (keine Datei im Ordner). Fishbuddy, in `Apps/Fangbuch/SOLL.md` als Mitbewerber genannt, kommt in keinem Video vor.

Schreibweise der Belege: „V20 (01:15)“ = Video 20, Zeitmarke 01:15. „Tipps“ zählen ab geöffneter Startseite bzw. ab dem genannten Bildschirm. Wo die Auswertung nur „ca.“ angibt, steht hier ebenfalls „ca.“.

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Fishbrain | Bezahlseite beim ersten Start | Abo-Angebot mit Testzeit, noch vor dem Fragebogen. | Erster App-Start | V20 |
| **B2** | Fishbrain | Einstieg-Fragebogen (4 Seiten) | Lieblingsarten, Gewässer, Angler zum Folgen, Arterkennung ausprobieren. | Nach Schließen von B1 | V20 |
| **B3** | Fishbrain | Startseite „Community“ / „Feed“ | Fang-Knopf und Beiträge anderer Angler. | Reiter „Community“/„Feed“/„Home“ | V1, V6, V7, V12, V17, V18, V20, V27 (Werbung: V26) |
| **B4** | Fishbrain | Feed-Unterreiter „My Area“ | Fänge aus einem selbst gewählten Gebiet. | B3 → „My Area“ | V12, V20 |
| **B5** | Fishbrain | Gruppen („Groups“) | Gruppen finden, beitreten, anlegen. | B3 → „Groups“ | V6, V7, V12, V20 (Werbung: V26) |
| **B6** | Fishbrain | Aktivität / Mitteilungen | Wer hat geliked, wer folgt neu, was tun Gefolgte. | B3 → Sprechblase bzw. Glocke | V18, V1 |
| **B7** | Fishbrain | Karte („Map“) | Satellitenkarte mit Fangpunkten, Suche, Filter, Ebenen. | Reiter „Map“ | V1, V5, V6, V7, V10, V12, V17, V18, V19, V25, V27 |
| **B8** | Fishbrain | Fänge im Kartenausschnitt | Fotoraster aller Fänge im sichtbaren Ausschnitt, sortierbar. | B7 → „N catches“/„Catches“ | V1, V5, V6, V7 |
| **B9** | Fishbrain | Kartenlisten „Top Baits“ und „Fish Species“ | Beste Köder und Arten mit Fangzahlen im Ausschnitt. | B7 → Knopf am unteren Rand | V1, V5, V7, V19 (Werbung: V26) |
| **B10** | Fishbrain | Beißzeit („Forecast“ / „BiteTime“) | Vorhergesagte Fischaktivität nach Uhrzeit und Art. | B7 → „Forecast“/„BiteTime“ oder Reiter „BiteTime“ | V1, V5, V12, V18, V19 (Werbung: V26) |
| **B11** | Fishbrain | Gewässer-Infokarte / Gewässerprofil | Name, Folgen, Route, Teilen, Arten, Bestenlisten, Köder. | B7 → Gewässer oder Pin antippen | V5, V12, V19, V27 |
| **B12** | Fishbrain | „BiteGuide“ (Köder je Art) | Köder-Rangliste für eine Art an einem Gewässer. | B11 → Art unter „Trending species“ | V12 |
| **B13** | Fishbrain | Kartenebenen und Tiefenkarte | Kartentyp, Fangpositionen, Navionics-Tiefenlinien. | B7 → „LAYERS“ | V6, V7, V10, V17, V25 |
| **B14** | Fishbrain | Bestimmungen („Regulations“) und Schutzgebiet | Angelregeln am Kartenmittelpunkt, Artenliste, Warnung bei Schutzgebiet. | B7 → „Regulations“ / „Protected area“ | V10 |
| **B15** | Fishbrain | Regel-Detail einer Art | Bilder, Regel-Kacheln, Zusatzbestimmungen. | B14 → Art antippen | V10 |
| **B16** | Fishbrain | Fang-Detail (fremder oder eigener Fang) | Foto, Art, Maße, Köder, Zeit, Wetter. | B3, B7, B8 oder B19 → Fang antippen | V17, V18, V20, V8 (mündlich) |
| **B17** | Fishbrain | Fang eintragen („Catch overview“ / „Add new catch“) | Formular für einen neuen Fang. | B3 → „Log catch“, Reiter „+“, B19 → „Add new catch“ | V7, V20, V12 |
| **B18** | Fishbrain | Unterseiten beim Eintragen | Köder wählen („Tag gear“), Sichtbarkeit („Catch privacy level“), Hinweisfenster. | B17 → jeweilige Zeile | V7, V20, V23 (mündlich) |
| **B19** | Fishbrain | Fangbuch („Logbook“) | Eigene Fänge, Ausflüge, Auswertung, Ausrüstung, Uploads. | Reiter „Logbook“ | V20, V6, V7, V25, V4 (Werbebild) |
| **B20** | Fishbrain | Profil („Me“ / „Profile“) | Kennzahlen, Knöpfe zu Statistik und Fangkarte, eigene Fänge. | Reiter „Profile“/„Me“ bzw. Profilbild | V1, V12, V17, V18 |
| **B21** | Fishbrain | Shop | Ausrüstung kaufen, nach Zielart gefiltert. | Reiter „Shop“ | V1, V20 (Werbung: V26) |
| **B22** | Fishbrain | Pro-Hinweise und Sperren | Banner und Sperrflächen, die zum Abo führen. | Oben auf B3/B7, in B19 „Insights“ | V5, V6, V7, V19, V20, V17 |
| **B23** | Fishbrain | Umfrage-Einblendung | Fenster „We want your help“ beim Start. | Automatisch beim Öffnen | V17 |
| **B24** | Fishbrain (Web) | Web-Karte „Places to Fish & Boat“ | Fishbrain-Fangdaten mit Bootsrampen, Läden, Schutzgebieten im Browser. | `takemefishing.org` → „VIEW MAP“ | V22 |
| **B25** | FishAngler | Anmeldung | Anmelden per Facebook, Google, E-Mail. | Erster Start | V13 |
| **B26** | FishAngler | Registrierung (Name, Benutzername, Passwort, E-Mail, Bestätigung) | Konto in fünf Formularseiten anlegen. | B25 → „Create account“ | V13 |
| **B27** | FishAngler | Angelregion wählen | Heimatgebiet mit Radius auf der Karte festlegen. | Nach B26 | V13 |
| **B28** | FishAngler | Startseite „Feed“ | Beiträge GLOBAL / LOCAL / FOLLOWING. | Reiter „Feed“ | V13, V14 |
| **B29** | FishAngler | Fang-Detail | Fangzeit, Art, Köder, exakte Position, Wasser- und Wetterdaten. | B28 oder B32 → Beitrag | V13 |
| **B30** | FishAngler | Vorhersage („Forecast“) | Solunar-Beißzeit und Wetter für einen Ort. | Reiter „Forecast“ | V13 |
| **B31** | FishAngler | Plus-Menü | Wahl: Fang, Bericht, Foto, Angelplatz. | Mittlerer Knopf „+“ | V14 |
| **B32** | FishAngler | Karte („Map“) | Gewässer (blau) und Fänge (grün). | Reiter „Map“ | V13 |
| **B33** | FishAngler | Angelplatz markieren (2 Schritte) | Foto, Name, Beschreibung, exakte Position, Typ, Tiefe, Sichtbarkeit. | B31 → „MARK A FISHING SPOT“ | V14 |
| **B34** | FishAngler | Profil und „Angler Intel“ | Profil mit Kennzahlen und eigene Fangstatistik. | B35 → Profil | V13 |
| **B35** | FishAngler | Mehr („More“) | Liste aller Nebenbereiche. | Reiter „More“ | V13 |
| **B36** | OnWater Fish | Karte „Explore“ mit „Map Layers“ | Karte mit Ebenen für Tiefe, Wetter, Landgrenzen, Netzabdeckung. | Reiter „Explore“ | V12 |
| **B37** | OnWater Fish | Messwerkzeug „Snap to River“ | Entfernung entlang des Flusslaufs messen. | B36 → Lineal-Symbol | V12 |
| **B38** | OnWater Fish | Tagebuch („Journal“) | Privater Fang mit Daten aus dem Foto und Wetter des Fangmoments. | Reiter „Journal“ | V12 |
| **B39** | Navionics/Garmin Boating | Bootskarte | Navigationskarte mit Tiefenlinien und Gezeiten. | Startansicht | V12 |
| **B40** | Beissindex | Stunden-Tabelle „Beissindex“ | Beißindex 0–10 je Stunde mit Wetterdaten. | Mittlerer Reiter | V15 |

---

## Bildschirme

### B1: Fishbrain – Bezahlseite beim ersten Start
- **Zweck:** Abo verkaufen, bevor die App benutzt wurde.
- **Inhalt von oben nach unten:**
  1. Kopf mit `"Try 3 days for free!"` (3 Tage kostenlos testen) (V20 00:49).
  2. Stufe `"1 month"` (1 Monat): 12,99 USD im Monat (V20 00:49).
  3. Stufe `"12 months"` (12 Monate), markiert `"POPULAR"` (beliebt): 6,25 USD im Monat, 74,99 USD jährlich abgerechnet (V20 00:49).
- **Knöpfe und Gesten:** `"X"` oben rechts schließt die Seite (V20 00:49); danach folgt B2.
- **Weg dorthin:** 0 Tipps (erscheint von selbst beim ersten Öffnen).
- **Widersprüche zu Preisen (neuere Fassung gilt):** V12 (August 2024) nennt 12,99 USD im Monat oder **79,99 USD im Jahr** (27:46) – gilt als aktuellster Stand. Ältere oder mündliche Angaben: 8 USD für einen Monat (V18 02:49, 2019), „almost 13 bucks a month“ (fast 13 Dollar im Monat, V5 10:13, 2023), „60 or 70 a year“ (60 oder 70 im Jahr, V8 00:19, geschätzt). V4 (02:06) nennt nur den Namen `"Fishbrain Pro subscription"` (Fishbrain-Pro-Abo).
- **Bewertung im Video:** „sehr aggressive“ Verkaufsweise, Bezahlseite sofort beim ersten Öffnen (V20 00:51).
- **Belege:** V20 (00:49–00:51), Preise: V12 (27:46).

### B2: Fishbrain – Einstieg-Fragebogen (4 Seiten)
- **Zweck:** Feed und Karte vorab auf Arten, Gewässer und Angler in der Nähe einstellen.
- **Inhalt Seite für Seite:**
  1. `"What are your favorite species?"` (Was sind deine Lieblingsarten?), Untertext `"Pick as many as you like."` (Wähle so viele, wie du willst.); scrollbare Liste mit Bildern („Largemouth bass“, „Northern pike“, „Bluegill“, „Smallmouth bass“ …); `"Next"` (Weiter) (V20 01:15–01:24).
  2. `"Now let's follow some fishing spots near you."` (Lass uns Angelplätzen in deiner Nähe folgen.), `"Pick at least one."` (Wähle mindestens einen.); Gewässer mit Satellitenbild, Land und Fangzahl (z. B. „Austin Lake, United States, Michigan, 515 catches“); `"Next"` (V20 01:29–01:37).
  3. `"Pick a few local anglers and fishing experts to follow."` (Wähle ein paar Angler und Experten aus der Nähe zum Folgen.), `"You'll see updates on what they're catching."` (Du siehst, was sie fangen.); Profilbilder mit Fangstatistik; `"Next"` (V20 01:40–01:54).
  4. `"Try species recognition"` (Arterkennung ausprobieren), `"Select a photo of your recent catch. Fishbrain species recognition will guess what your catch is."` (Wähle ein Foto deines letzten Fangs; die Erkennung schätzt die Art.); Knopf `"Select your catch"` (Fang auswählen) → System-Abfrage `"Allow Fishbrain to access photos and videos on this device?"` (Zugriff auf Fotos erlauben?) → Seite `"Select each catch"` (Jeden Fang auswählen) mit `"Camera"` (Kamera), `"Image"` (Bild) und `"Skip"` (Überspringen) oben rechts (V20 01:58–02:12).
- **Knöpfe und Gesten:** Mehrfachauswahl durch Antippen; `"Next"` je Seite; `"Skip"` auf Seite 4.
- **Weg dorthin:** 1 Tipp (`"X"` auf B1). Fragebogen selbst: ca. 3 + 2 + 2 + 3 = ca. 10 Tipps (Auswertung V20).
- **Lücke:** Ein Ergebnis der Erkennung auf Seite 4 wird nicht gezeigt (Schnitt im Video).
- **Belege:** V20 (01:15–02:12).

### B3: Fishbrain – Startseite „Community“ / „Feed“
- **Zweck:** Einstieg nach dem Öffnen; Fang eintragen und Beiträge anderer sehen.
- **Inhalt von oben nach unten (neueste Fassung, V12 2024 / V27):**
  1. Kopfzeile: links Profilbild, rechts Lupe (Suche), Glocke (Mitteilungen); V12 zusätzlich Chat-Symbol (V12 06:34, V27 03:03).
  2. Begrüßung `"Good afternoon, Bryan..."` (Guten Nachmittag, Bryan) (V27 01:07).
  3. Unterreiter `"Feed"`, `"My area"` (Mein Gebiet), `"Groups"` (Gruppen) (V12 06:34).
  4. Fang-Knopf: V12 Banner `"Celebrate that lost fish // Log a catch"` (Feiere auch den verlorenen Fisch // Fang eintragen) mit dunklem Knopf `"Log a catch"`; V27 dunkler Knopf `"Log a catch"` (V12 06:34, V27 01:07).
  5. Beiträge: Profilbild, Name, Datum, Fangfoto, Gewicht und Länge (z. B. `"5 oz 9 in"`), Knöpfe Gefällt mir, Kommentieren, Teilen (V12 06:34).
- **Fassung 2022–2023 (V6, V7, V20):** Ganz oben grünes Banner `"Unlock Fishbrain Pro to access exact catch locations"` bzw. `"Unlock Pro to access exact catch locations"` (Pro freischalten, um exakte Fangorte zu sehen) mit `"Unlock"` (V7 02:16, V20 02:14); Kopfzeile Profilbild, Lupe, Glocke; zwei Knöpfe `"Log catch"` (Fang eintragen) und `"Add post"` (Beitrag hinzufügen); Unterreiter `"Feed"`, `"Groups"` (V6, V7) bzw. `"Feed"`, `"My Area"`, `"Groups"` (V20); Beiträge mit `"Catch details"` (Fangdetails), Likes, Kommentaren (V20 02:14–02:30); Beispiel „rickblalock“, `"posted 17h"` (vor 17 Stunden), Video „Return 'Em Right“ (V6 00:10).
- **Fassung 2019 (V17, V18):** Kopf mit Profilbild bzw. Logo `"FISHBRAIN"`, Sprechblase, Zahnrad (V17 00:38); Storys-Leiste mit runden Profilbildern (V17 00:38); Knöpfe `"Log Catch"` (grüner Haken-Plus) und `"Add Post"` (lila Plus) (V18 00:11); graue Box `"We may have detected some catches!"` (Wir haben vielleicht Fänge erkannt!), `"Tap a photo to log a catch."` (Tippe auf ein Foto, um einen Fang einzutragen.), Fotovorschau, Schloss mit `"Only you can see these photos."` (Nur du siehst diese Fotos.) (V18 00:11; gleiche Box in V1 00:00); Beiträge mit Art, Gewässer, Name, Text, Foto, Zeile `"Gear used"` (Verwendete Ausrüstung) mit Köderbild, Leiste Like/Kommentar/Teilen/Standort/Köder (V18 00:14–00:38); dazwischen `"SUGGESTED PEOPLE TO FOLLOW"` (Vorgeschlagene Personen) mit `"FOLLOW"` (V18 00:33).
- **Älteste Fassung (V1):** Menüleiste mit 6 Reitern **oben**, schwebender blauer `"+"`-Knopf unten rechts (V1 00:00); Feed-Text `"this is the feed to anglers, fish and waters ur following"` (Feed zu Anglern, Fischen und Gewässern, denen du folgst) (V1 00:07).
- **Werbevideo (V26 00:56):** obere Leiste Profil, `"HOME"`, `"GROUPS"`, `"SPECIES"` (Arten), Lupe; Beitrag `"alec caught a Largemouth bass at Jordan Creek"` (alec fing einen Forellenbarsch am Jordan Creek).
- **Knöpfe und Gesten:** `"Log a catch"`/`"Log catch"` → B17; Foto in der Erkennungs-Box → Fang eintragen (V1, V18); Glocke/Sprechblase → B6; `"Unlock"` → Abo (B22); Beitrag → B16.
- **Weg dorthin:** 0 Tipps; die App startet nach dem Anmelden im Feed (V6 00:14 mündlich). Ausnahme: V5 und V19 öffnen direkt auf der Karte.
- **Unterschiede zu Mitbewerbern:** FishAngler B28 mit GLOBAL/LOCAL/FOLLOWING und Werbung im Feed.
- **Belege:** V1 (00:00–00:07), V6 (00:10), V7 (02:16), V12 (06:34), V17 (00:38), V18 (00:11–00:38), V20 (02:14–02:30), V26 (00:56), V27 (01:07, 03:03).

### B4: Fishbrain – Feed-Unterreiter „My Area“
- **Zweck:** Fänge aus einem selbst gewählten Gebiet zeigen.
- **Inhalt:** Ohne Auswahl: `"No area selected"` (Kein Gebiet ausgewählt), Weltkarte, `"Select an area to see catches from the waters within your selection."` (Wähle ein Gebiet, um Fänge aus den Gewässern darin zu sehen.), Knopf `"Select area"` (Gebiet auswählen) (V20 02:32).
- **Knöpfe und Gesten:** `"Select area"`; weiterer Ablauf nicht im Video.
- **Weg dorthin:** 1 Tipp ab B3.
- **Belege:** V20 (02:32); Reiter sichtbar V12 (06:34).

### B5: Fishbrain – Gruppen („Groups“)
- **Zweck:** Angelgruppen finden und beitreten.
- **Inhalt:** Knopf `"Create group"` (Gruppe erstellen); Liste `"Recommended groups"` (Empfohlene Gruppen), z. B. „Midwest Lip Rippers“, je mit `"Join"` (Beitreten) (V20 02:39).
- **Weg dorthin:** 1 Tipp ab B3.
- **Belege:** V20 (02:39); Reiter sichtbar V6 (00:10), V7 (02:16), V12 (06:34); V4 (01:13) nennt Gruppen mündlich.

### B6: Fishbrain – Aktivität / Mitteilungen
- **Zweck:** Rückmeldungen auf eigene Beiträge und Aktivität der Gefolgten.
- **Inhalt:** Zwei Reiter: `"YOU"` (Du) – wer eigene Beiträge geliked hat oder neu folgt; `"FOLLOWING"` (Folge ich) – Aktivitäten der gefolgten Angler (V18 04:30–04:52).
- **Weg dorthin:** 1 Tipp (Sprechblase oben rechts in der Fassung 2019, V18; in V1 eigener Reiter mit Glocke, 00:50).
- **Belege:** V18 (04:30–04:52), V1 (00:50).

### B7: Fishbrain – Karte („Map“)
- **Zweck:** Gewässer und Fänge in der Umgebung finden; Ausgangspunkt für Beißzeit, Köder, Regeln und Tiefenkarte.
- **Inhalt von oben nach unten (Fassung ab 2022):**
  1. Pro-Banner: `"See all 1.2k catch locations in the area"` (Alle 1,2 Tsd. Fangorte in der Gegend sehen) mit `"Unlock"` (V7 00:13).
  2. Suchfeld `"Search locations, waters..."` (Orte, Gewässer suchen …) (V7 00:13, V10 00:14); daneben `"Filter"` bzw. `"Filter (21)"` (V5 00:25, V10 01:20, V25 00:12); Arten-Filter oben, im Video `"Bullseye Snakehead"` gewählt (V27 01:24, 03:12).
  3. Rechter Rand, schwebend: `"LAYERS"` (Ebenen) mit drei runden Vorschauen, Standort-Knopf, Zahnrad (Einstellungen) (V7 00:13, V10 00:14, V25 00:12); in V25 roter Ortungs-Knopf oben links.
  4. Karte: Satellitenbild mit Punkten; grün = Fänge (exakte Orte nur mit Pro), rot/orange = neueste Fänge (V6 00:37, 02:02), cyanfarbene Wegpunkte `"Marker 31"` (V5 00:44). Beim Verschieben ein weißes Fadenkreuz in der Mitte (V10 00:25). Dichte grüne Haufen zeigen Stellen, wo es „grün leuchtet wie ein Weihnachtsbaum“ (V27 03:22).
  5. Unten rechts: `"Regulations"` (Bestimmungen) mit Zahl bzw. rotes `"Protected area"` (Schutzgebiet) (V10 00:43, 03:45).
  6. Leiste über der Menüleiste: `"Top Baits"` (Top-Köder), `"732 catches"` (Zahl der Fänge im Ausschnitt), `"Forecast"` (Vorhersage) (V7 00:13); als hochziehbares Feld mit Fotogalerie (V5 00:35, 01:09); in V25 `"Your waypoints"` (Deine Wegpunkte) mit Pfeil nach oben (00:12); in V27 Spot-Kacheln mit Namen, z. B. `"Whiskey Canal"` (07:01).
- **Fassung 2019 (V18, V19):** Ladehinweis `"Loading catches from the map..."` (Fänge werden geladen …) (V18 02:09); grauer Balken mit gelbem Schloss `"Unlock 5 catch positions"` bzw. `"Unlock 50 catch positions"` (5 bzw. 50 Fangpositionen freischalten) (V19 05:24, 06:35); obere Leiste Lupe, `"BiteTime™"`, `"Weather"` (Wetter), Ebenen (V19 05:28); blaue Kreise mit Zahlen (Fänge an der Stelle) (V19); blaue Punkte als Fänge (V17 01:53).
- **Älteste Fassung (V1):** unten Knöpfe `"Catches"`, `"Top Baits"`, `"Fishing Forecast"` (Angelvorhersage), `"Fish Species"` (Fischarten), je mit `"X"` zum Schließen (V1 00:14–00:27).
- **Knöpfe und Gesten:** Ziehen/Spreizen zum Verschieben und Zoomen; Gewässer oder Pin antippen → B11; `"N catches"` → B8; `"Top Baits"` → B9; `"Forecast"`/`"BiteTime™"` → B10; `"LAYERS"` → B13; `"Regulations"` → B14; `"Unlock"` → Abo.
- **Weg dorthin:** 1 Tipp (Reiter `"Map"`).
- **Widerspruch Farben der Fangpunkte:** blau (V17, V19, 2019) gegen grün (V5, V6, V7, V27, ab 2022). Neuere Fassung gilt: grün für Fänge, rot/orange für neueste Fänge.
- **Gratis-Grenze:** Ohne Pro nur Bereiche bzw. „blue spots“ (blaue Flecken), keine exakten Fangorte; Liste und Fotos der Fänge im Ausschnitt sind auch ohne Pro sichtbar (V5 00:18–00:32, V7 00:12, 02:03; mündlich V8 00:19, V17 01:54, V23 15:32). V17 (01:54): ohne Premium auch keine Tiefenlinien.
- **Unterschiede zu Mitbewerbern:** FishAngler B32 trennt blau = Gewässer, grün = Fänge; OnWater B36 mit `"Filter Map by Species"` und 3D-Ansicht.
- **Belege:** V1 (00:08–00:30), V5 (00:24–00:44, 01:06–01:15), V6 (00:21–02:03), V7 (00:13–01:45), V10 (00:14–00:52), V12 (06:51), V17 (00:51–03:12), V18 (02:08–02:53), V19 (05:24–06:35), V25 (00:12), V27 (01:14–03:36, 07:01).

### B8: Fishbrain – Fänge im Kartenausschnitt
- **Zweck:** Alle gemeldeten Fänge im sichtbaren Kartenteil als Fotos durchsehen.
- **Inhalt:** Zähler `"215 catches"`, `"2133 catches"`, `"10000 catches"` usw., der sich beim Verschieben ändert (V6 00:24–02:03, V7 01:33); Fotoraster der Fische (z. B. „Goliath grouper“, „Tarpon“, „Barracudas“) (V6 01:03); Sortier-Reiter `"Date"` (Datum), `"Weight"` (Gewicht), `"Length"` (Länge) (V6 01:03, V7 00:35). Älteste Fassung: Fenster `"Catches / Within the map area"` (Fänge / im Kartenbereich) mit Ladeanzeige (V1 00:14).
- **Knöpfe und Gesten:** Wischen durch das Raster; Foto antippen → B16; Karte verschieben und erneut auf den Zähler tippen.
- **Weg dorthin:** 2 Tipps (Reiter `"Map"` → Zähler) plus Zoom-Gesten; V7: ca. 7–9 Tipps und Gesten für zwei Regionen.
- **Belege:** V1 (00:14), V5 (00:35), V6 (01:01–01:03), V7 (00:34–01:34).

### B9: Fishbrain – Kartenlisten „Top Baits“ und „Fish Species“
- **Zweck:** Welche Köder und Arten im Ausschnitt oder am Gewässer am häufigsten gefangen werden.
- **Inhalt:**
  1. `"Top Baits"`: Liste nach Art (z. B. „Largemouth bass“, „Channel catfish“) (V1 00:19). Werbevideo: `"TOP BAITS"` mit `"D Bomb"` – `"43 catches"`, Köder-Detail `"58 variants"` (58 Ausführungen) und Bewertungen, Kopfzahl `"6.2M CATCHES"` (6,2 Mio. Fänge) (V26 01:03–01:04).
  2. `"Fish Species"`: Arten mit Fangzahl im Ausschnitt, z. B. `"Largemouth bass: 53"`, `"Channel catfish: 5"`, `"Common carp: 4"` (V1 00:23).
  3. `"Fishing Forecast"` ohne Treffer: `"No fishing locations within the visible map area"` (Keine Angelplätze im sichtbaren Bereich) (V1 00:21).
- **Knöpfe und Gesten:** `"X"` schließt (V1).
- **Weg dorthin:** 2 Tipps (Reiter `"Map"` → Knopf).
- **Belege:** V1 (00:19–00:27), V5 (00:35), V7 (00:13), V19 (05:25, Reiter auf B11), V26 (01:03–01:04, Werbung).

### B10: Fishbrain – Beißzeit („Forecast“ / „BiteTime™“)
- **Zweck:** Vorhergesagte Fischaktivität über den Tag je Art.
- **Inhalt:**
  - Fassung 2019 (V18): Titel `"BiteTime™ – The best time to fish in the area"` (Die beste Zeit zum Angeln in der Gegend); Reiter `"Today"` (Heute) und `"Tomorrow"` (Morgen); Uhrzeit-Schieber oben (z. B. 10 PM bis 5 AM); Liste der Arten („Largemouth bass“, „Bluegill“, „Channel catfish“, „Northern pike“, „Yellow perch“ …) mit prozentualer Beißwahrscheinlichkeit als Balken (V18 03:00–03:38).
  - Fassung 2023 (V5): nach Antippen eines Gewässers Reiter `"Forecast"` im hochziehbaren Feld; Temperatur `"41°"`, Art „Largemouth bass“, Balken nach Uhrzeit für `"Today"`, Höchstwert um 14 Uhr (V5 01:09–01:15).
  - Fassung 2024 (V12): eigener Reiter `"BiteTime"` in der Menüleiste; Aktivitätskurven nach Uhrzeit und Art (V12 09:34, 11:16).
- **Knöpfe und Gesten:** Reiter Heute/Morgen; Schieber; Scrollen durch die Arten.
- **Weg dorthin:** V18: 2 Tipps (Reiter `"Map"` → `"BiteTime™"`); V5: ca. 2–3 Tipps (Gewässer → Feld hochziehen → `"Forecast"`); V12: 1 Tipp (Reiter).
- **Bezahlung:** Detaillierte Beißzeit-Diagramme nur mit Abo (V18 04:18, V12 27:46).
- **Unterschiede:** FishAngler B30 (Solunar-Prozent, Major/Minor Activity), Beissindex B40 (Tabelle 0–10 je Stunde), Web B24 (Kurven je Art).
- **Kritik:** Vorhersage stimmte im Praxistest nicht (Kältefront, V5 03:40, 09:27); Beissindex-Test „BUSTED“ (V15 29:47).
- **Belege:** V1 (00:21), V5 (01:06–01:15), V12 (09:34, 11:16), V18 (02:53–03:38), V19 (05:28, Knopf), V26 (00:57, Werbung).

### B11: Fishbrain – Gewässer-Infokarte / Gewässerprofil
- **Zweck:** Ein Gewässer genauer ansehen, ihm folgen, hinfahren.
- **Inhalt von oben nach unten (V19, 2019):** Name des Gewässers („Marvin Howard Lake“) und Region („Missouri, United States“); drei Knöpfe `"Follow"` (Folgen, blau), `"Directions"` (Route), `"Share"` (Teilen); waagerechte Reiter `"Species"` (Arten), `"Leaderboards"` (Bestenlisten), `"Top Baits"` (Beste Köder) (V19 05:25).
- **Fassung 2024 (V12):** Gewässerprofil „W. Kerr Scott Reservoir“ mit Bereich `"Trending species"` (Arten im Trend) (V12 07:44).
- **Wegpunkt (V5):** Pin `"Marker 31"` antippen → unten Detailfeld mit `"Directions"` (V5 00:44–00:46).
- **Knöpfe und Gesten:** `"Directions"` → System-Auswahl `"Get directions to Marvin Howard Lake - Open with"` (Route zu … – öffnen mit) → `"Maps"` → Apple Karten mit `"GO"` (V19 06:33–06:42); Art unter `"Trending species"` → B12.
- **Weg dorthin:** 2 Tipps (Reiter `"Map"` → Gewässer).
- **Beschwerden:** Gewässer fälschlich als öffentlich angegeben, vor Ort gesperrt (V19 03:41, 05:28); Gewässer ohne eingetragenen Fang hat keine Infokarte (V19 06:00–06:20); ausgetrockneter Bach nicht vermerkt (V19 10:07).
- **Belege:** V5 (00:43–00:48), V12 (07:44), V19 (05:25–06:42), V27 (07:01).

### B12: Fishbrain – „BiteGuide“ (Köder je Art)
- **Zweck:** Beste Köder für eine Art an einem Gewässer.
- **Inhalt:** Köder-Rangliste, z. B. `"Floating jerkbait"`, `"Spinnerbait"`, `"Curly tail jig"` (V12 07:44–08:04).
- **Weg dorthin:** 2 Tipps ab B7 (Gewässer-Pin → Art unter `"Trending species"`); öffnet sich ohne weiteren Tipp.
- **Belege:** V12 (07:44–08:04).

### B13: Fishbrain – Kartenebenen und Tiefenkarte
- **Zweck:** Kartentyp wählen, Fangpositionen und Tiefenlinien einblenden.
- **Inhalt:** `"LAYERS"`-Feld mit drei runden Symbolen (Satellit, Navionics-Konturen u. a.) (V25 00:12); Schalter `"Catch positions"` (Fangpositionen) am rechten Kartenrand (V6 00:31); Navionics-Tiefenlinien mit Tiefenzahlen, z. B. Abfall von `"7 foot"` auf `"16"` und `"42"` Fuß, Rinne bis `"100 feet"` (V25 00:31–01:12).
- **Knöpfe und Gesten:** Ebene antippen; Zoomen und Verschieben, um Kanten, Kuppen und Rinnen zu finden (V17 01:02–01:25, V25 00:17–01:35).
- **Weg dorthin:** 2 Tipps (Reiter `"Map"` → `"LAYERS"` bzw. `"Catch positions"`).
- **Bezahlung:** Tiefenlinien und exakte Fangpunkte nur mit Premium (V17 01:54; V12 27:46: „Tiefenkarten“ kostenpflichtig). V4 (00:38) nennt Navionics/Garmin- und C-Map-Daten.
- **Belege:** V6 (00:31), V7 (00:13), V10 (00:14), V17 (01:02–01:54), V25 (00:12–01:35).

### B14: Fishbrain – Bestimmungen („Regulations“) und Schutzgebiet
- **Zweck:** Geltende Angelregeln am gewählten Kartenpunkt.
- **Inhalt:** Zonenname oben, z. B. `"FL Atlantic State Waters"`, antippbar zu `"Current regulation zones"` (Aktuelle Regelzonen) (V10 01:03); Suchfeld `"Search species"` (Arten suchen) (V10 01:31); Filter-Reiter `"All species"` (Alle Arten), `"Saltwater"` (Salzwasser), `"Freshwater"` (Süßwasser) (V10 02:05); Artenkarten, z. B. `"Amberjack, Greater"`. Farbstatus laut Auswertung: grün `"Season open"` (Saison offen), rot `"Species prohibited"` (Art verboten).
- **Schutzgebiet:** Knopf wird rot `"Protected area"`; rotes Fenster mit Verboten zum Fischen und Ankern (V10 03:45–03:49, Beispiel Dry Tortugas National Park).
- **Knöpfe und Gesten:** Karte so verschieben, dass das Fadenkreuz auf dem Gewässer liegt; Regeln passen sich an (V10 00:25–00:28).
- **Weg dorthin:** 2 Tipps (Reiter `"Map"` → `"Regulations"`) plus 1 Wischgeste; Zonenliste 1 Tipp mehr.
- **Hinweis:** V4 (01:04) nennt Regeln für „über 30 US-Bundesstaaten“ und rät, sie außerhalb der App zu prüfen (02:21).
- **Belege:** V10 (00:17–03:49).

### B15: Fishbrain – Regel-Detail einer Art
- **Zweck:** Alle Regeln und Bestimmungsmerkmale einer Art.
- **Inhalt von oben nach unten:** Bild-Karussell mit Zeichnungen und Pfeilen auf Merkmale (Kiemen, Knochenkrümmung) (V10 02:38); Regel-Kacheln (Saison, Fanglimit, Mindestmaß, `"Measurement"` (Messart)) mit Info-Symbol `(i)` und Erklärfenster (V10 03:05–03:10); Klappzeilen `"Additional Regulations"` (Weitere Bestimmungen) und `"Information"` (V10 03:17).
- **Weg dorthin:** 1 Tipp ab B14 (Art antippen); gesamt ca. 5–9 Aktionen laut Auswertung.
- **Belege:** V10 (02:34–03:17).

### B16: Fishbrain – Fang-Detail
- **Zweck:** Alles zu einem einzelnen Fang.
- **Inhalt:** Fremder Fang (V17, um 2019): `"Catch details"` (Fangdetails) mit Art, Gewicht, Köder, Uhrzeit, Lufttemperatur, Wind (V17 03:34). Eigener Fang (V18): genaue Zeit `"7:45 AM 03 Jun 2019"`, Methode `"Casting"` (Werfen), Köder `"Hula Stickz"`, Zahl der Likes (V18 01:46). Fassung 2023 (V20): großes Bild, Titel des Fangs, Profilname („dan3809“) (V20 03:52). Kommentare werden laut V8 (00:33–00:38, mündlich) nach Park- und Zugangshinweisen gelesen.
- **Weg dorthin:** V17: 3 Tipps ab Start (Karte → Fangpunkt → Eintrag); V18: 2 Tipps (Reiter `"Me"` → Beitrag).
- **Unterschiede:** FishAngler B29 zeigt deutlich mehr (exakte Koordinaten, komplette Wetter- und Monddaten, Ausrüstung).
- **Belege:** V17 (03:12–03:34), V18 (01:45–01:46), V20 (03:52), V8 (00:33, mündlich).

### B17: Fishbrain – Fang eintragen („Catch overview“ / „Add new catch“)
- **Zweck:** Einen Fang mit Foto und Daten speichern.
- **Inhalt von oben nach unten (V20, Januar 2023):**
  1. Foto (aus Galerie oder Kamera) (V20 02:51).
  2. Textfeld `"Write something about your catch..."` (Schreib etwas über deinen Fang …) (V20 02:53).
  3. Art: automatische Erkennung; im Video Fehlschlag `"Unable to detect species. Select species"` (Art nicht erkannt. Art auswählen) (V20 02:51).
  4. `"Weight"` (Gewicht) in lb, `"Length"` (Länge) in in (V20 02:58–03:01).
  5. `"Catch & Release?"` (Zurücksetzen?) mit Ja/Nein (V20 03:04).
  6. Datum und Uhrzeit, vorausgefüllt („Jan 20, 2023“, „12:35 PM“) (V20 03:04).
  7. `"Bait and gear used"` (Köder und Ausrüstung) mit Plus → B18 (V20 03:04).
  8. `"Select catch location"` (Fangort wählen), rot markiert, wenn leer (V20 03:33).
  9. Wetter automatisch: 32 °F, 1011.00 hPa, 4 kn NW (V20 03:36); V7: `"Weather data is automatically fetched from location and time"` (Wetterdaten werden aus Ort und Zeit automatisch geholt) (V7 02:23).
  10. Bereich `"Location & privacy"` (Ort und Privatsphäre) mit Zeile `"Location privacy"` → B18 (V7 02:27–02:42).
  11. Blauer Knopf `"Log Catch"` (Fang eintragen) (V20 03:40).
- **Fassung 2022 (V7):** Titel `"Catch overview"` (Fangübersicht) mit Foto, Art, `"Weight"`, `"Length"`, `"Catch time"` (Fangzeit, z. B. `Apr 28, 2022 at 1:43 PM`) (V7 02:23).
- **Knöpfe und Gesten:** Felder antippen und tippen; nach unten wischen; `"Log Catch"`.
- **Weg dorthin:** V7: 3 Tipps (Reiter `"Community"` → `"Log catch"` → Foto). V20: über Reiter `"Logbook"` → `"Add new catch"` (2 Tipps). V12/V27: `"Log a catch"` auf der Startseite (1 Tipp) oder mittlerer Reiter `"+"`.
- **Ganzer Eintrag:** ca. 15 Tipps inklusive Ködersuche und Schließen von Fenstern (V20).
- **Belege:** V7 (02:16–02:48), V20 (02:49–03:44), V12 (06:34, Knopf), V27 (01:07, Knopf).

### B18: Fishbrain – Unterseiten beim Eintragen
- **Zweck:** Köder wählen, Sichtbarkeit festlegen, Hinweise nach dem Speichern.
- **Inhalt:**
  1. `"Tag gear"` (Ausrüstung markieren): Kategorien `"Natural baits"` (Naturköder) → `"Worm"` (Wurm), `"Baits & Lures"` (Köder) → `"Crankbaits"` → `"Berkley Crankbaits"`; Auswahlkreis rechts, `"Done"` (Fertig); ca. 6 Tipps (V20 03:10–03:31).
  2. `"Catch privacy level"` (Sichtbarkeit des Fangs) mit drei Stufen (V7 02:42–02:48):
     - `"Public"` (Öffentlich): `"Share name of fishing water"` (Gewässername teilen) + `"Share catch position"` (Fangposition teilen).
     - `"Competitive"` (Wettbewerb): Gewässername teilen + `"Don't share catch position"` (Fangposition nicht teilen).
     - `"Private"` (Privat): `"Don't share name of fishing water"` + `"Don't share catch position"`.
  3. Hinweisfenster beim Speichern ohne Ort: `"Some information is missing. Add location, water and species for detailed logbook insights."` (Einige Angaben fehlen. Ort, Gewässer und Art ergänzen für genaue Auswertungen.), Knopf `"Log Catch"` speichert trotzdem (V20 03:40).
  4. Fenster nach dem Speichern: `"What do you think of the Digger? Rate this product"` (Was hältst du vom Digger? Produkt bewerten), schließen über `"X"` (V20 03:44).
- **Weg dorthin:** je 1 Tipp ab B17; Sichtbarkeit: 1 Wischgeste + 1 Tipp.
- **Kritik:** Hinweisfenster und Bewertungsfenster stören (V20 03:40–03:44). Spot-Angst („Spot Burning“) und Lösung „privat“ mündlich in V23 (15:48–15:51).
- **Belege:** V7 (02:27–02:48), V20 (03:04–03:44), V23 (15:48–15:54, mündlich).

### B19: Fishbrain – Fangbuch („Logbook“)
- **Zweck:** Eigene Fänge und Auswertungen an einem Ort.
- **Inhalt (V20, 2023):** Knopf `"Add new catch"` (Neuen Fang hinzufügen) (02:49); Reiter:
  1. `"Catches"` (Fänge): Liste nach Datum; Eintrag mit Vorschaubild, „January 20“, rot `"No species"` (Keine Art), „2 lb - 56 in“, „12:35 PM“, rot `"No location"` (Kein Ort) (03:48).
  2. `"Trips"` (Ausflüge): Touren planen und speichern (03:57).
  3. `"Insights"` (Auswertungen): Statistik nach Monat, Tageszeit, Mondphase, Lufttemperatur; gesperrt mit `"Try Fishbrain Pro for free"` (Fishbrain Pro gratis testen) (03:59–04:02).
  4. `"Gear"` (Ausrüstung): benutzte Köder, löschbar über Minus (04:03–04:10).
  5. `"Uploads"`: Status hochgeladener Fänge (04:11).
- **Werbebild (V4 02:21):** `"Your statistics"` (Deine Statistik) mit Bereich `"Catches"` und Liste, z. B. `"Steelhead"` – `"26 in - 7 lb"` am `"Madison River"`.
- **Weg dorthin:** 1 Tipp (Reiter `"Logbook"`).
- **Widerspruch Reiter-Lage:** V6/V7/V25 (2022): `"Logbook"` an 3. Stelle; V20 (2023): an 4. Stelle hinter `"Add"`; V10: `"+" Logbook` als mittlerer Knopf; V12 (2024, neueste): kein Reiter `"Logbook"` mehr, stattdessen `"+"` und `"BiteTime"` – wo das Fangbuch dort liegt, zeigt die Auswertung nicht (Profilreiter verwaltet laut V12 11:48 „eigene Fänge, Statistiken“).
- **Belege:** V20 (02:49–04:11), V4 (02:21), V6/V7/V25 (Reiter), V12 (11:48).

### B20: Fishbrain – Profil („Me“ / „Profile“)
- **Zweck:** Eigene Kennzahlen, Fänge und Werkzeuge.
- **Inhalt von oben nach unten:**
  - V1 (älteste Fassung): Titelbild, Profilbild, Name („SurfBenderFishing7“); `"18 Catches"`, `"13 Followers"`, `"6 Following"`; Knöpfe `"Tackle Box"` (Köderkiste), `"Catches map"` (Fangkarte), `"Statistics"` (Statistik); Raster der eigenen Fänge mit Art, Gewicht, Ort, Likes (V1 00:54–01:04).
  - V18 (2019): Hintergrundbild, Profilbild, Name („Jake Vegas“), Kürzel, US-Flagge; `"10 Catches"`, `"29 Followers"`, `"13 Following"`; vier Knöpfe `"Species"` (Arten), `"Gear"` (Ausrüstung), `"Catches map"`, `"Statistics"`; Liste eigener Beiträge (V18 01:18–01:24). Orangefarbener Stern am Profilbild bei persönlichem Rekord (V18 02:04).
  - V17 (um 2019): Banner mit Link („youtube.com/georgiabassmasters“), Name und `"@georgiabassmasters"`, `"Edit Profile"` (Profil bearbeiten, unsicher), `"Invite Friends"` (Freunde einladen), Zahnrad; Werte mit Pokal `72`, Medaille `123`, Pin `313`; Raster der Fänge (V17 05:13–05:15).
  - V12 (2024): Profilreiter zur Verwaltung eigener Fänge, Statistiken und Beiträge (V12 11:48), ohne Einzelheiten.
- **Weg dorthin:** 1 Tipp (Reiter bzw. Profilbild oben links).
- **Belege:** V1 (00:54–01:04), V12 (11:48), V17 (00:41, 05:13–05:15), V18 (01:18–02:04).

### B21: Fishbrain – Shop
- **Zweck:** Ausrüstung kaufen.
- **Inhalt:** Bereich `"Buy gear & baits"` (Ausrüstung und Köder kaufen) mit Amazon-Anbindung und Preisen, z. B. `"Complete Starter Package (Size 5/6)"` 95,00 USD, `"Landing Net for Fly Fishing"` 24,99 USD (V1 00:33–00:39); Filter nach Zielart, z. B. „Bass“ (V20 04:22). Werbung: „deals“ (Angebote) (V26 02:32, mündlich).
- **Weg dorthin:** 1 Tipp (Reiter `"Shop"`).
- **Belege:** V1 (00:32–00:39), V20 (04:22), V26 (02:32).

### B22: Fishbrain – Pro-Hinweise und Sperren
- **Zweck:** Zum Abo führen, ohne die Nutzung ganz zu sperren.
- **Inhalt:** grüne Banner `"Unlock Fishbrain Pro to access exact catch locations"` (V7 02:16), `"Unlock Pro to access exact catch locations"` (V20 02:14), `"See all 1.2k catch locations in the area"` (V7 00:13), je mit `"Unlock"`; 2019 grauer Balken mit Schloss `"Unlock 5 catch positions"` (V19 05:24); Sperre `"Try Fishbrain Pro for free"` in `"Insights"` (V20 04:00); Reiter `"Pro"` in der Menüleiste (V7 00:13).
- **Was Pro freischaltet (laut Videos):** exakte Fangorte (V5, V6, V7, V8, V17, V19, V20, V23), Tiefenkarten (V12, V17), Beißzeit-Diagramme (V18, V12), Auswertungen (V20). Gratis bleiben Fang eintragen, Feed, Gewässer finden (V12 27:46, V18 04:10).
- **Weg dorthin:** 0 Tipps (stehen oben auf B3/B7); `"Unlock"` → Bezahlseite (Inhalt nach dem Tipp nicht im Video).
- **Belege:** V5 (00:18–00:32), V6 (00:35, 02:23), V7 (00:13, 02:16), V19 (05:24, 06:35), V20 (02:14, 04:00).

### B23: Fishbrain – Umfrage-Einblendung
- **Zweck:** Nutzer zu einer Umfrage einladen.
- **Inhalt:** `"We want your help"` (Wir wollen deine Hilfe), blauer Knopf `"TAKE SURVEY"` (Umfrage starten), `"X"` oben rechts (V17 00:39).
- **Weg dorthin:** 0 Tipps (erscheint beim Öffnen); 1 Tipp zum Schließen.
- **Kritik:** unterbricht den Start (V17 00:39).
- **Belege:** V17 (00:39).

### B24: Fishbrain (Web) – Web-Karte „Places to Fish & Boat“
- **Zweck:** Fishbrain-Fangdaten mit staatlichen Ortsdaten im Browser.
- **Inhalt:** Startseite `takemefishing.org`: `"Welcome to your one-stop resource for everything fishing and boating."` (Deine zentrale Anlaufstelle für Angeln und Bootfahren), Knöpfe `"GET YOUR FISHING LICENSE"` (Angelschein holen), `"REGISTER YOUR BOAT"` (Boot anmelden), Bereich `"PLACES TO BOAT AND FISH NEARBY"` mit `"VIEW MAP"` (Karte anzeigen) (V22 00:01). Karte: Suchfeld `"Search locations..."`; links unten Knöpfe `"Logged Catches"` (Eingetragene Fänge), `"Fish Species"` (Arten, z. B. „Largemouth Bass“: 2842), `"Fishing Forecasts"` (Beißzeit-Kurven je Art von 12 AM bis 12 PM); rechte Leiste `"FILTER BY SPECIES"` mit `"Pick a species"` (Art wählen) und Schaltern `"Boat Ramp"` (Bootsrampe), `"Marina"` (Hafen), `"Bait Shop"` (Köderladen), `"License Vendor"` (Angelschein-Verkauf); Gewässer-Fenster `"Explore catches that have been caught at this location..."` (Fänge an diesem Ort ansehen); Schutzgebiet-Fenster mit Adresse, Telefon, Webseite und `"GET DIRECTIONS"` (V22 00:15–00:57).
- **Weg dorthin:** im Browser; Suche bis Gewässer 3 Schritte (Feld, Eingabe, Treffer).
- **Hinweis:** Keine Anmeldung und keine Bezahlschranke sichtbar (V22).
- **Belege:** V22 (00:01–01:04).

### B25: FishAngler – Anmeldung
- **Zweck:** Anmelden oder zum Konto-Anlegen wechseln.
- **Inhalt:** Kopf `"Welcome back to FishAngler"` (Willkommen zurück bei FishAngler); `"SIGN IN WITH FACEBOOK"`, `"SIGN IN WITH GOOGLE"`, `"SIGN IN WITH EMAIL"`, `"MORE OPTIONS"` (Weitere Wege); unten `"Not yet a member? Create account"` (Noch kein Mitglied? Konto erstellen) (V13 01:54). Ladebild mit `"CONNECT. CATCH. COMPETE."` (Verbinden. Fangen. Wetteifern.) (V14 00:01).
- **Weg dorthin:** 0 Tipps (erster Start).
- **Unterschied zu Fishbrain:** Fishbrain-Anmeldung ist in keinem Video zu sehen; dort steht beim ersten Start die Bezahlseite (B1).
- **Belege:** V13 (01:54), V14 (00:01).

### B26: FishAngler – Registrierung
- **Zweck:** Konto per E-Mail anlegen.
- **Inhalt Seite für Seite:**
  1. `"Get started with FishAngler"` (Los geht's) mit `"SIGN UP WITH FACEBOOK"`, `"SIGN UP WITH GOOGLE"`, `"SIGN UP WITH EMAIL"` (V13 02:01).
  2. `"What's your name?"` (Wie heißt du?): `"First Name"`, `"Last Name"`, Knopf `"SIGN UP & ACCEPT"` (Registrieren und zustimmen) (V13 02:04).
  3. `"Create a username"` (Benutzernamen wählen) mit Vorschlag, `"CONTINUE"` (V13 02:16).
  4. `"Create a password"` (Passwort wählen) mit Regeln `"at least a number"`, `"at least an alphabetic character"`, `"at least 6 characters long"` (mindestens eine Zahl, ein Buchstabe, 6 Zeichen) (V13 02:28).
  5. `"What's your email?"` (Deine E-Mail?), `"CREATE ACCOUNT"` (Konto erstellen) (V13 02:40).
  6. `"Verify your account"` (Konto bestätigen) mit `"EMAIL"`, `"PHONE"`, `"SKIP"` (Überspringen) (V13 02:42).
- **Weg dorthin:** 1 Tipp ab B25 (`"Create account"`).
- **Hinweis:** Ohne bestätigte E-Mail kein Liken (V13 09:26).
- **Belege:** V13 (02:00–02:45, 09:26).

### B27: FishAngler – Angelregion wählen
- **Zweck:** Heimatgebiet für den lokalen Feed festlegen.
- **Inhalt:** `"Select Fishing Region"` mit `"CONTINUE"`; danach `"Select your Fishing Region"` mit Karte und Schieber in Meilen (`"mi"`), Knopf `"CONFIRM FISHING REGION"` (Angelregion bestätigen) (V13 02:45–03:01). Danach automatisch B28 (V13 03:27).
- **Weg dorthin:** nach B26 (`"SKIP"`).
- **Gesamter Einstieg B25–B27:** ca. 14 Tipps (V13).
- **Belege:** V13 (02:45–03:27).

### B28: FishAngler – Startseite „Feed“
- **Zweck:** Beiträge der Gemeinschaft, weltweit, lokal oder von Gefolgten.
- **Inhalt von oben nach unten:** Kopf `"FishAngler"`, Lupe (`"Search"`), Glocke mit roter Zahl („70“) (V13 03:28) bzw. Lupe, Titel, Sprechblase (V14 00:06); Reiter `"GLOBAL"`, `"LOCAL"`, `"FOLLOWING"`; Leiste `"Anglers"` mit Profilkreisen (`"FishAngler team"`, `"Discover More"`); Beiträge mit Ort (`"KEPTI Fishing at Orange Reservoir"`), Zeit (`"1 week ago • New Jersey"`), Plakette `"Staff Pick"`, Fotos, Marken `"1 Gear Used"` und Art, Text mit Hashtags, Like/Kommentar/Teilen; Werbebanner im Feed (z. B. `"KALESAFE UP TO 50% OFF"`) (V13 03:28–04:10).
- **Weg dorthin:** 0 Tipps.
- **Widerspruch Menüleiste:** V13: `"Feed"`, `"Forecast"`, `"+"`, `"Map"`, `"More"`; V14: `"Feed"`, `"Discover"`, `"+"`, `"Map"`, `"More"`. Beide undatiert; welche neuer ist, ist nicht belegt.
- **Belege:** V13 (03:28–04:21), V14 (00:06).

### B29: FishAngler – Fang-Detail
- **Zweck:** Vollständige Daten eines Fangs.
- **Inhalt von oben nach unten:** `"CATCH DATE & TIME"` (`"06/15/22 5:56 AM"`); `"CATCH DETAILS"` mit Art, Gewässer, Schalter `"Trophy Catch"` (Trophäenfang); `"GEAR USED"` (`"Comet Mino 1/2 oz - Silver Rainbow Trout"`); Karte `"Exact Catch Position"` mit Koordinaten (`"33.515923, -111.678873"`); `"CATCH INFO"` (Gewicht `"1.3 lbs"`); `"WATER CONDITIONS"` (Mondphase `"Waning Gibbous"`, Sonnenauf- und -untergang, Mondauf- und -untergang); `"WEATHER CONDITIONS"` (Luft `"78.8 °F"`, Druck `"29.74 inHg"`, Feuchte `"20 %"`, Taupunkt, Wind, Sicht, Niederschlag …) (V13 04:31–05:25).
- **Weg dorthin:** 2 Tipps (`"LOCAL"` → Beitrag) bzw. über die Karte 2 Tipps (Fang-Pin → Vorschaukarte, V13 08:10–08:18).
- **Belege:** V13 (04:21–05:25, 08:18).

### B30: FishAngler – Vorhersage („Forecast“)
- **Zweck:** Beißzeit und Wetter für einen Ort.
- **Inhalt:** Ort mit `"Change"` (Ändern); `"Fish Forecast (Solunar)"` mit Prozent (z. B. `"82.8% Major Activity"`), Zeitfenster `"Minor Activity"` und `"Major Activity"`, Mond- und Sonnendaten; Datumsleiste (z. B. `"SUN 19"`); `"Weather Forecast"` mit Temperaturkurve und Stundenwerten (V13 06:23–07:35).
- **Weg dorthin:** 1 Tipp (Reiter `"Forecast"`); bis Solunar-Ansicht eines anderen Gewässers 5 Tipps; Ablauf gesamt 7 Tipps.
- **Belege:** V13 (06:23–07:35).

### B31: FishAngler – Plus-Menü
- **Zweck:** Wahl, was angelegt wird.
- **Inhalt:** `"LOG A CATCH"` (Fang eintragen), `"LOG A REPORT"` (Bericht eintragen), `"POST A PHOTO"` (Foto posten), `"MARK A FISHING SPOT"` (Angelplatz markieren) (V14 00:08).
- **Weg dorthin:** 1 Tipp (mittlerer `"+"`).
- **Belege:** V14 (00:07–00:08).

### B32: FishAngler – Karte („Map“)
- **Zweck:** Gewässer und Fänge in der Nähe.
- **Inhalt:** Blaue Punkte = Gewässer, grüne Punkte = Fänge (V13 07:53); Fang-Pin antippen → Vorschaukarte unten mit Bild, Name, Datum, Entfernung (V13 08:10); kleines Wetter-Symbol im Pin führt zur Vorhersage für diese Stelle (V13 08:47).
- **Weg dorthin:** 1 Tipp (Reiter `"Map"`); bis Fang-Detail 3 Tipps, bis Vorhersage am Punkt 4 Tipps.
- **Belege:** V13 (07:42–09:20).

### B33: FishAngler – Angelplatz markieren (2 Schritte)
- **Zweck:** Eigenen Platz mit genauer Lage speichern.
- **Inhalt:**
  1. `"Step 1 of 2 (Select a posting photo)"` (Schritt 1 von 2: Foto wählen): `"LIBRARY"` (Mediathek) oder `"TAKE PHOTO"` (Foto aufnehmen), `"Next"` (V14 00:16).
  2. `"Fishing Spot: 2 of 2 (General Info)"` (Angelplatz 2 von 2: Allgemeines): `"FISHING SPOT DETAILS"` mit `"Fishing spot title"` (Name) und `"Tell us about this fishing spot"` (Beschreibung); `"EXACT POSITION"` (Genaue Lage) → Karte `"EXACT LOCATION"` mit Fadenkreuz, Formate `"DMS"`, `"DD"`, `"DDM"`, `"Done"`; `"FISHING SPOT INFO"` → `"Type of Fishing Spot"` (Art des Platzes: „Fishing Spot“, „Reef“ (Riff), „Shipwreck“ (Wrack)) im Auswahlrad; `"WATER CONDITION"` → `"Water Depth"` (Wassertiefe) mit Einheiten `m`, `ft`, `ftm`; `"POST PRIVACY"` → `"Visibility"` (Sichtbarkeit, im Video `"Public"`); blauer Knopf `"POST"` (V14 00:19–01:03).
- **Weg dorthin:** 2 Tipps (`"+"` → `"MARK A FISHING SPOT"`).
- **Zahl der Tipps:** 7 Schritte laut Auswertung; einzeln aus den Zeitmarken gezählt etwa 13 Tipps plus zwei Texteingaben (eigene Zählung).
- **Belege:** V14 (00:07–01:05).

### B34: FishAngler – Profil und „Angler Intel“
- **Zweck:** Eigene Daten und Fangstatistik.
- **Inhalt Profil:** Banner, Profilbild, Name, Plakette `"FishAngler Ambassador"`; `"286 Posts"`, `"337 Followers"`, `"291 Following"`; Knöpfe `"EDIT"`, `"SHARE"`, `"INVITE"`; Reiter `"ABOUT"`, `"FEED"`, `"BRANDS"`, `"GEAR"`, `"GROUPS"`, `"CATCHES"`; Schnellknöpfe `"Angler Intel"`, `"+ Post"`, `"+ Gear"`; Info mit Status `"Junior Angler"`, Geschlecht, Geburtsdatum, `"Member Since: 08/19/20"` (V13 09:58–10:40).
- **Inhalt „Angler Intel“:** Balken `"Catches by Species"` (Fänge nach Art) über Jan–Dec; `"226 Catches"`; Liste `"Catches by Species (12)"` (z. B. „Largemouth black bass“: 170); Reiter `"Species"`, `"Gear"`, `"Method"` (Methode), `"Waters"` (Gewässer) (V13 11:04).
- **Weg dorthin:** 2 Tipps (`"More"` → Kopf mit Profilname); „Angler Intel“ 1 Tipp mehr.
- **Unterschied zu Fishbrain:** Statistik bei FishAngler im Video frei sichtbar; bei Fishbrain `"Insights"` hinter Pro (B19).
- **Belege:** V13 (09:56–11:04).

### B35: FishAngler – Mehr („More“)
- **Zweck:** Alle Nebenbereiche.
- **Inhalt:** Kopf mit Profilname und `"Edit Profile"`; `"FISHING LOGS"`: `"My Catches"`, `"My Fishing Spots"`, `"My Fishing Reports"`, `"My Gear"`; `"DISCOVER"`: `"FishAngler Store"`, `"Find Anglers"`, `"Explore Groups"`, `"Lookup Fish Species"` (Fischarten nachschlagen), `"Nearby Waters"` (Gewässer in der Nähe), `"My Favorites"`; `"PREFERENCES"`: `"Invite Friends"`, `"Privacy"`, `"Help"`, `"Leave a Review"`; `"ACCOUNT"`: `"Log out"` (V13 09:40–09:43).
- **Weg dorthin:** 1 Tipp (Reiter `"More"`).
- **Bezahlung:** App laut Video ganz kostenlos, mit Werbung finanziert (V13 04:51, 07:39, 12:44); `"Download Today FREE"` (V14 01:06).
- **Belege:** V13 (09:40–09:43).

### B36: OnWater Fish – Karte „Explore“ mit „Map Layers“
- **Zweck:** Karte mit vielen Ebenen für Fluss- und Uferangler.
- **Inhalt:** oben Suchfeld und Schalter `"Filter Map by Species"` (Karte nach Art filtern); rechts `"3D"`, Kompass, Ortung; unten aufschiebbares Feld `"Map Layers"` (Kartenebenen) (V12 13:48). Ebenen: `"Depth Charts"` (Tiefenkarten), `"Conditions"` (Bedingungen, mit Schalter `"Wind Flow"` für Windlinien), `"Land & Property"` (Landgrenzen), `"Cell Coverage"` (Mobilfunkabdeckung); Kartenart `"Dark"`, `"Satellite"`, `"Topographic"` (V12 14:21, 18:50). Pegelstände `"Stream Flow"` über 7 Tage bis 5 Jahre und Chat `"Angler Intelligence Chat"` werden genannt (V12).
- **Menüleiste:** `"Explore"`, `"Community"`, `"My Water"` (Mein Gewässer), `"Journal"` (Tagebuch), `"You"` (Du) (V12 13:48).
- **Weg dorthin:** 0 Tipps; Windlinien einschalten 4 Tipps.
- **Bezahlung:** `"OnWater Plus"` 49,99 USD im Jahr; Pro-Teile: Garmin-HD-Tiefenkarten, `"Land Ownership"`, Netzabdeckung, erweiterte Wetter-Ebenen (V12 28:43).
- **Belege:** V12 (13:48–19:15, 28:43).

### B37: OnWater Fish – Messwerkzeug „Snap to River“
- **Zweck:** Strecke entlang eines Flusses statt Luftlinie messen.
- **Inhalt:** Lineal-Symbol, Modus `"Snap to River"` (am Fluss einrasten), Start- und Zielpunkt; Ergebnis z. B. `"5.2 mi"` (V12 24:05–24:15).
- **Weg dorthin:** 4 Tipps ab B36.
- **Belege:** V12 (24:05–24:15).

### B38: OnWater Fish – Tagebuch („Journal“)
- **Zweck:** Privates Fangbuch.
- **Inhalt:** Fangfoto hochladen; Ort und Zeit werden aus den Fotodaten gelesen und mit Wetter-, Temperatur- und Flussdaten des Fangmoments verknüpft (V12 25:21).
- **Weg dorthin:** 1 Tipp (Reiter `"Journal"`).
- **Belege:** V12 (25:21).

### B39: Navionics/Garmin Boating – Bootskarte
- **Zweck:** Bootsnavigation mit Tiefenlinien.
- **Inhalt:** Karte mit Tiefenlinien; am unteren Rand drei grüne Knöpfe `"Route"`, `"Start"`, `"Menu"`; Gezeitenkurven an Bojen (`"Tide Data"`) (V12 02:01, 03:55).
- **Bezahlung:** 49,99 USD im Jahr (USA und Kanada), 100 USD im Jahr weltweit, `"7 day trial"` (7 Tage Test) (V12 27:04).
- **Belege:** V12 (02:01, 03:55, 27:04).

### B40: Beissindex – Stunden-Tabelle
- **Zweck:** Beißzeit pro Stunde mit Wetter.
- **Inhalt:** Tabelle je Stunde (`5h` … `12h`) mit Farbbalken (gelb, orange, grün), Luftdruck (`1011 hPa`), `"Beissindex 9"`/`"Beissindex 4"` (Skala 0–10), Temperatur (`12 °C`), Wettertext (`"bedeckt"`, `"wolkig"`, `"leicht bewölkt"`), Wind (`9 km/h` mit Pfeil), Niederschlag (`0.2 mm/h`), Mondphase (V15 00:26, 01:24).
- **Menüleiste:** 3 Reiter (unsicher): Sonne/Wolke, `"Beissindex"`, Zahnrad (V15 00:26).
- **Weg dorthin:** laut Auswertung 3 Schritte (Ort festlegen, Tabelle öffnen, ablesen).
- **Praxistest:** Index 9 → 1 Hecht; Index 4 → 3 Hechte; Index 10 am Folgetag → lange kein Biss; Ergebnis „BUSTED“, keine Unterscheidung nach Fischart (V15 01:42–32:23, 29:33–29:47).
- **Belege:** V15 (00:26–01:35, 29:03–32:23).

---

## Menüleisten im Vergleich (Widersprüche nach Fassung)

| Fassung | Reiter von links nach rechts | Beleg |
| :--- | :--- | :--- |
| Fishbrain, älteste (undatiert) | **oben**, 6: Feed, Karte, Shop, Entdecken, Glocke, Profil; schwebendes „+“ unten rechts | V1 (00:00) |
| Fishbrain, um 2019 | Feed, Discover, „+“, Map, Profil (nur Symbole) | V17 (00:40) |
| Fishbrain, 2019 | Feed, Map, Log (orangener Kreis mit Fisch), Discover, Me | V18 (00:29) |
| Fishbrain, ab 2022 | Community, Map, Logbook, Shop, Profile | V6 (00:10) |
| Fishbrain, ab 2022 | Community, Map, Logbook, Shop, Pro | V7 (00:13) |
| Fishbrain, ab 2022 | Community, Map, Logbook, Shop (4 Reiter) | V25 (00:12) |
| Fishbrain, undatiert | Community, Map, „+“ Logbook, Catches, Shop | V10 (00:14) |
| Fishbrain, Januar 2023 | Community, Map, Add („+“), Logbook, Shop | V20 (02:14) |
| Fishbrain, März 2023 | Karte, Feed, „+“, Vorhersage, Profil (Beschriftung unlesbar) | V5 (00:24) |
| **Fishbrain, August 2024 (gilt)** | **Community, Map, „+“, BiteTime, Profile** | V12 (06:34) |
| Fishbrain, undatiert | Home, Map, „+“, Shop, Profile | V27 (03:03) |
| FishAngler | Feed, Forecast, „+“, Map, More | V13 (03:28) |
| FishAngler | Feed, Discover, „+“, Map, More | V14 (00:06) |
| OnWater Fish | Explore, Community, My Water, Journal, You | V12 (13:48) |

Fest über alle Fishbrain-Fassungen: Karte als eigener Reiter, Gemeinschaft/Feed vorn, ein Eintrage-Knopf in der Mitte. Was wechselt: Shop, Logbook, Pro und BiteTime auf den übrigen Plätzen.

---

## Wege

| Nr. | Ablauf | Bildschirm-Folge | Tipps | Beleg |
| :--- | :--- | :--- | :--- | :--- |
| W1 | Fishbrain: erster Start bis Feed | B1 (`"X"`) → B2 Seite 1 (Arten, `"Next"`) → Seite 2 (Gewässer, `"Next"`) → Seite 3 (Angler, `"Next"`) → Seite 4 (Erkennung / `"Skip"`) → B3 | ca. 11 (1 + 3 + 2 + 2 + ca. 3) | V20 (00:49–02:14) |
| W2 | Fishbrain: Fang vollständig eintragen | B19 (`"Add new catch"`) → B17 (Foto, Text, Gewicht, Länge, Zurücksetzen) → B18 `"Tag gear"` (ca. 6) → B17 `"Log Catch"` → B18 Hinweisfenster (`"Log Catch"`) → B18 Köder-Bewertung (`"X"`) → B19 Liste | ca. 15 plus Eingaben | V20 (02:49–03:48) |
| W3 | Fishbrain: Fang eintragen mit eigener Sichtbarkeit | B3 (`"Log catch"`) → Foto → B17 (nach unten wischen) → `"Location privacy"` → B18 Stufe wählen | ca. 6 (5 Tipps + 1 Wischen) | V7 (02:16–02:48) |
| W4 | Fishbrain: Fänge in einer Gegend ansehen | B3 → B7 (Reiter `"Map"`, zoomen) → B8 (`"N catches"`, sortieren) → B16 | 2 Tipps + 2–3 Gesten bis Raster; ca. 7–9 mit zweiter Region | V6 (00:21–01:03), V7 (00:13–01:34) |
| W5 | Fishbrain: Gewässer finden und hinfahren | B7 → Gewässer antippen (B11) → `"Directions"` → System-Auswahl `"Maps"` → Apple Karten `"GO"` | 4 (davon 3 in Fishbrain) | V19 (06:32–06:42), V5 (00:44–00:47) |
| W6 | Fishbrain: Beißzeit prüfen | Fassung 2019: B7 → `"BiteTime™"` → B10 (Heute/Morgen) = 2–3 Tipps; Fassung 2023: B7 → Gewässer → Feld hoch → `"Forecast"` = ca. 2–3; Fassung 2024: Reiter `"BiteTime"` = 1 | 1–3 | V18 (02:08–03:01), V5 (01:06–01:15), V12 (06:34) |
| W7 | Fishbrain: beste Köder an einem Gewässer | B7 → Gewässer-Pin (B11) → Art unter `"Trending species"` → B12 | 2 | V12 (07:44–08:04) |
| W8 | Fishbrain: Angelregeln am Gewässer | B7 (Fadenkreuz aufs Gewässer schieben) → `"Regulations"` (B14) → Art (B15) → `(i)` | 3–4 bis Regel-Kachel; Schutzgebiet: 2 | V10 (00:17–03:49) |
| W9 | FishAngler: Konto anlegen bis Feed | B25 (`"Create account"`) → B26 (E-Mail, Name, Benutzername, Passwort, E-Mail, `"SKIP"`) → B27 (Radius, `"CONFIRM FISHING REGION"`) → B28 | ca. 14 plus Eingaben | V13 (01:54–03:27) |
| W10 | FishAngler: Angelplatz markieren | B28 → `"+"` (B31) → `"MARK A FISHING SPOT"` → B33 Schritt 1 (Foto, `"Next"`) → Schritt 2 (Name, Text, Lage, Typ, Tiefe, Sichtbarkeit) → `"POST"` | 7 Schritte laut Auswertung, etwa 13 Tipps einzeln gezählt | V14 (00:07–01:03) |

---

## Lücken

1. **Rangfolge der Mitbewerber offen:** Keine Auswertung legt Nr. 2 und Nr. 3 fest. FishAngler (2 Videos) und OnWater Fish (1 Video, nur im Vergleich) sind hier nach Belegen geordnet. Fishbuddy, in `Apps/Fangbuch/SOLL.md` als Mitbewerber geführt, ist in keinem Video belegt.
2. **Fishbrain-Anmeldung und Konto:** Kein Video zeigt Anmeldung, Registrierung, Konto löschen oder Abmelden (V18 01:33 sagt nur, ein Profil sei nötig).
3. **Fishbrain-Einstellungen:** Zahnrad auf Karte und Profil sichtbar (V5, V6, V10, V17, V25), aber nie geöffnet. Keine Einheiten-, Sprach- oder Datenschutz-Einstellungen belegt.
4. **Bezahlseite nach „Unlock“:** Nur die Bezahlseite beim ersten Start (V20, 2023) ist zu sehen; was nach `"Unlock"` erscheint, Kündigung und Abo-Verwaltung fehlen. Preise widersprechen sich (siehe B1; V12 2024 gilt).
5. **Arterkennung:** Nur ein Fehlschlag (`"Unable to detect species"`, V20) und die Einladung im Fragebogen; eine erfolgreiche Erkennung mit Ergebnis, Sicherheit oder Verwechslungsarten ist in keinem Video zu sehen.
6. **Neueste Fassung dünn belegt:** Für Fishbrain 2024 (V12) gibt es nur Menüleiste, Feed-Kopf, BiteGuide und Preise; Fangbuch, Profil und Eintragen in dieser Fassung fehlen. V4 (2025) zeigt nur Werbematerial.
7. **„Trips“ und „Uploads“** im Fangbuch (V20) nur als Reiter genannt, Inhalt nicht gezeigt; ebenso `"Leaderboards"` (V19) und Suche (Lupe) in keinem Video geöffnet.
8. **Fang-Detail, eigener Fang in neuer Fassung:** Felder des fertigen Eintrags 2023/2024 kaum belegt (V20 03:52 nur Bild, Titel, Name).
9. **Ohne Netz:** Kein Video zeigt Eintragen ohne Verbindung oder Kartenspeicher für unterwegs (nur Wunsch in V12 zur Netzabdeckung).
10. **Sprache und Land:** Alle Fishbrain-Bildschirme englisch und US-bezogen (Pfund, Zoll, US-Regeln). Keine deutsche Oberfläche, keine deutschen Regeln oder Schonzeiten belegt; einzige deutsche App ist Beissindex (V15).
11. **iPad, Widgets, Benachrichtigungen:** nicht belegt.
12. **Aussortiert:** V8, V23, V24 ohne App-Bildschirm (nur Gerede über Fishbrain); V26 nur Werbevideo; V22 Web, nicht App. Dateien für Video 2, 3, 9, 11, 16, 21 fehlen im Ordner.
13. **Zählweise der Tipps:** Mehrere Auswertungen schätzen („ca.“) oder zählen Gesten mit; V22 zählt „Tipps“ als eingeblendete Hilfen (0) statt als Antippen. Vor Übernahme ins Soll am Video nachzählen.
