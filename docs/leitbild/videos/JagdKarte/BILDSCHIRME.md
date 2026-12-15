# Bildschirm-Katalog aus Videos: JagdKarte

Grundlage: 39 Video-Auswertungen (video-NN-*.md). Geschrieben von Claude aus den vorhandenen Auswertungen, 15.12.2026 (ohne neue Gemini-Aufrufe). Vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

**Zuordnung der Videos:**
- **Nr. 1 Jagdgefährte** (international „MyHunt“, in Großbritannien „MyFieldsports“, Hunter & Companion GmbH; V1 nennt im System-Dialog „MyHunt“, V27 bestätigt MyFieldsports = MyHunt): V1, V2, V3, V7, V8, V9, V17–V26, V27 (MyFieldsports-Teil) – 17 Videos. Web-Fassung: V7, V8, V9, V19. Ältere iOS-Fassung mit Plus-Knopf in der Mitte der Menüleiste: V2, V20, V24 (französisch), V25 (spanisch). Android-Fassungen mit schwebendem Plus-Knopf: V1, V3, V17, V21 (Januar 2024, neueste datierte Fassung), V22, V23 (Formular-Datum 01-11-2023). V26 ist ein spanisches Werbevideo ohne Menüleiste, V27 ein englischer Vergleichstest (März 2021).
- **Nr. 2 onX Hunt:** V4, V5, V14, V15, V28, V29, V30–V38, V40, V41, V42 – 18 Videos. Fassungen nach Datum: V29 (Android, v19.40, Oktober 2019), V38 (iOS, Februar 2020), V14 (Web + iOS, Juli 2022), V40 (iOS, Oktober 2022), V33 (Web, Februar 2023), V31 (Mai 2023), V15 (Juli 2023), V5 (Web, September 2023), V4 (Web + Android, April 2024), V36 (iOS, Juni 2024), V35 (iOS, Juli 2024), V34 (iOS, März 2025), V37 (Oktober 2025, neueste). V28, V41 ohne Datum. V30 (nur Verkaufsverpackungen) und V32 (nur Sprecher, kein Bildschirm) zeigen keine App-Oberfläche und dienen nur als Beleg für Abo-Stufen.
- **Nr. 3 HuntStand:** nur V27 (Vergleichstest März 2021, HuntStand-Teil) und V29 (26:20, geteiltes Bild beim Tracker-Vergleich). Die eigens für HuntStand vorgesehenen Videos 43–52 sind in diesem Ordner nicht ausgewertet.
- **Aussortiert (anderes Produkt):** V6 (Google Maps und Google My Maps als kostenloser Behelf), V11 (Revierwelt-Webportal), V12 (QGIS am PC), V13 (OÖ Jagd App mit „Jagdplaner“). Sie fließen nicht in die Bildschirme ein; Kurzbefund unter „Lücken“.
- **Keine Auswertung im Ordner:** V10, V16, V39 (laut Auftragsliste onX-Videos).

Schreibweise der Belege: „V21 (00:29)“ = Video 21, Zeitmarke 00:29. „Tipps“ zählt ab geöffneter Hauptkarte, ohne Tastatureingaben. Wörtliche Texte stehen in Originalsprache in Anführungszeichen, die deutsche Bedeutung in Klammern.

---

## Übersicht

| Nr. | App | Name | Zweck in 1 Satz | Erreichbar über | Belege Video-Nr. |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **B1** | Nr. 1 | Konto erstellen | Registrierungsformular mit AGB-Haken beim ersten Start. | Erster App-Start | V1 |
| **B2** | Nr. 1 | Einstiegsfragen und Einführung | Fragt Jäger-Status und eigenes Revier ab, drei Einführungsseiten, Standortfreigabe. | Nach B1 | V1 |
| **B3** | Nr. 1 | Erstes Revier per Ortssuche | Legt beim Ersteinstieg ein Rechteck-Revier um einen gesuchten Ort an. | Nach B2 | V1 |
| **B4** | Nr. 1 | Hauptkarte | Satellitenkarte mit Reviergrenze, Einrichtungen, Plus-Knopf und Kartenknöpfen. | Reiter „Karte“/„Map“ | V1–V3, V17, V18, V20–V27 |
| **B5** | Nr. 1 | Revierauswahl | Wechsel zwischen eigenen Revieren und der „Weltkarte“. | B4 → Reviername oben | V18, V21, V22, V26 |
| **B6** | Nr. 1 | Plus-Menü | Sammelstelle für alle Erstell-Aktionen (Revier, Einrichtung, Abschuss, Sichtung). | B4 → „+“ | V2, V3, V7, V17–V19, V21–V25 |
| **B7** | Nr. 1 | Kurzmenü beim Tippen auf die Karte | Schnellwahl nach Antippen einer Kartenstelle. | B4 → Karte antippen | V20, V27 |
| **B8** | Nr. 1 | Revier zeichnen: Erklärung und Ortssuche | Gesten-Erklärung vor dem Zeichnen und optionale Ortssuche. | B6 → „Revier erstellen“ | V2, V24, V25 |
| **B9** | Nr. 1 | Revier zeichnen: Grenzpunkte oder Flurstück | Grenze per Antippen von Eckpunkten oder durch Wahl eines Flurstücks. | Nach B8 | V2, V17, V24, V25 |
| **B10** | Nr. 1 | Revier benennen und abschließen | Name eingeben, Revier speichern, Erfolgsmeldung. | Nach B9 | V2, V17, V24, V25 |
| **B11** | Nr. 1 | Revier-Info | Revierdaten, Mitglieder, Aufgaben, Einrichtungen, Einladungscode. | B4 → Revier-Info-Symbol bzw. Leiste hochziehen | V1, V17, V26 |
| **B12** | Nr. 1 | Reviergrenzen bearbeiten | Grenzpunkte verschieben, löschen, rückgängig machen. | B11 → „Reviergrenzen bearbeiten“ | V1, V17 |
| **B13** | Nr. 1 | Einrichtungsart wählen | Liste bzw. Karussell der Einrichtungstypen, Standard oder PRO. | B6 → „Einrichtung erstellen“ | V1, V3, V18, V26 |
| **B14** | Nr. 1 | Einrichtung platzieren | Position per Tipp auf die Karte oder per Fadenkreuz festlegen. | Nach B13 (bzw. davor) | V1, V3, V18, V26 |
| **B15** | Nr. 1 | Einrichtung benennen und Details | Name, Notiz, Bild; Speichern. | Nach B14 | V1, V3, V18 |
| **B16** | Nr. 1 | Einrichtungs-Detail | Einchecken, Aufgaben, Buchen, Schusswinkel, Bearbeiten an einem Hochsitz. | B4 → Einrichtungssymbol | V3, V23 |
| **B17** | Nr. 1 | Eintrag platzieren und Typ wählen | Fadenkreuz-Position, dann Typ Abschuss/Sichtung/Punkt/Hochsitz. | B6 → „Add a harvest, sighting or point of interest“ | V3, V21–V23 |
| **B18** | Nr. 1 | Wildart wählen | Art, Unterart und Anzahl als Kacheln. | Nach B17 | V21, V22 |
| **B19** | Nr. 1 | Mehr Details | Zusatzfelder zu Abschuss, Sichtung oder Notiz; Speichern. | Nach B18 | V20–V23, V26, V27 |
| **B20** | Nr. 1 | Erfolgsmeldung mit Abzeichen | Lob und Abzeichen nach dem Speichern einer Sichtung. | Nach B19 | V22 |
| **B21** | Nr. 1 | Eintrag bearbeiten (Langdruck) | Kurzmenü auf einem Karten-Eintrag mit „Edit“. | B4 → Eintrag lange drücken | V21–V23 |
| **B22** | Nr. 1 | Tagebuch | Chronologische Liste aller Einträge und Fotogalerie. | Reiter „Logbook“/„Agenda“/„Tagebuch“ | V2, V20, V23, V26, V27 |
| **B23** | Nr. 1 | Revier-Chat mit Aktivitätsprotokoll | Automatische Meldungen zu allen Revier-Aktionen. | Reiter „Chat“ → Revier | V3, V23 |
| **B24** | Nr. 1 | Feed „Neues“ | Beiträge der Jäger-Gemeinschaft mit Bild, Herz, Kommentar. | Reiter „Feed“/„News“ | V20, V21, V22, V27 |
| **B25** | Nr. 1 | Wetter-Panel | Wetter, Wind, Mond, Aktivitätszeiten am Revier. | B4 → Wetter-Leiste hochziehen bzw. Wetter-Symbol | V20, V26, V27 |
| **B26** | Nr. 1 | Profil | Nutzerdaten, Ausrüstung, Dokumente, Abzeichen, Abo-Stand. | Reiter „Profil“/„Profile“ | V17, V21–V23 |
| **B27** | Nr. 1 | Web: Profilseite mit Abo-Karte | Startseite der Web-Fassung mit Nutzerdaten, Abo und App-Download. | Anmeldung im Browser | V7, V8, V9, V19 |
| **B28** | Nr. 1 | Web: Jagdkarte, Revier zeichnen und löschen | Revier am PC zeichnen, bearbeiten, löschen. | B27 → Karten-Symbol | V7, V19 |
| **B29** | Nr. 1 | Web: Revier importieren | Reviergrenze aus KML/GPX-Datei laden und anpassen. | B28 → „+“ → „REVIER IMPORTIEREN“ | V19 |
| **B30** | Nr. 1 | Web: Reviermenü, Einladungscode, Rollen | Code kopieren, Mitglieder verwalten, Rollen erklären. | B28 → „Wähle ein Revier“ → Revier → „Reviermenü“ | V8 |
| **B31** | Nr. 1 | Web: Revier beitreten | Zugangscode eingeben, Karte springt ins Revier. | B28 → „Wähle ein Revier“ → „REVIER BEITRETEN“ | V9 |
| **B32** | Nr. 2 | Hauptkarte | Vollbild-Karte mit Wetter, Ebenen-Knopf, Ortung und Menüleiste. | App-Start | V4, V14, V15, V29, V34–V38, V40, V42 (Web: V5, V14, V28, V31, V33) |
| **B33** | Nr. 2 | Seitenmenü | Konto, Abo-Stand, „Upgrade“. | B32 → Drei-Striche-Menü | V29 (Web: V14) |
| **B34** | Nr. 2 | Bezahlseite und Abo-Stufen | Premium (1 Bundesstaat) und Elite (alle Staaten) mit Preisen und Testzeit. | B33 → „Upgrade“ bzw. Webseite | V4, V14, V28–V32, V38, V41 |
| **B35** | Nr. 2 | Kartenebenen | Ein- und Ausschalten von Grenz-, Wild-, Baum-, Wetter-Ebenen. | Reiter „Map Layers“ bzw. Knopf „Layers“ | V4, V14, V28, V29, V33, V38 |
| **B36** | Nr. 2 | Basiskarten | Wahl Satellit, Hybrid, Topo, 2D/3D. | B32 → Kartenart-Knopf | V28, V29, V33, V40, V42 |
| **B37** | Nr. 2 | Grundstücks-Info | Eigentümer und Fläche eines Flurstücks. | B32 → Grundstück antippen | V28, V29, V38, V15 |
| **B38** | Nr. 2 | Werkzeuge-Menü | Raster mit Wegpunkt, Fläche, Linie, Route, Kompass, Jagdkalender. | Reiter „Tools“/„Map Tools“ | V15, V29, V33, V38, V40 |
| **B39** | Nr. 2 | Wegpunkt anlegen | Name, Typ-Symbol, Farbe, Notiz, Foto, Ordner. | B38 → „Add Waypoint“ oder Langdruck auf Karte | V5, V14, V15, V29, V33–V35, V40 |
| **B40** | Nr. 2 | Wegpunkt-Detail | Untere Karte mit Reitern, Bearbeiten, Teilen, Ordner. | B32 → Wegpunkt antippen | V4, V15, V29, V33, V34, V40 |
| **B41** | Nr. 2 | Wind am Wegpunkt und Radius | Optimaler Wind als Ampel, 7-Tage-Windkalender, Entfernungsring. | B40 → „Wind Calendar“/„Waypoint Tools“ | V4, V14, V15, V33, V40 |
| **B42** | Nr. 2 | Fläche zeichnen | Polygon mit Flächen- und Umfangsangabe speichern. | B38 → „Area Shape“/„Area“ | V4, V14, V29, V33, V42 |
| **B43** | Nr. 2 | Linie, Route und Distanz | Strecke messen, Route mit Höhenprofil, Zwei-Finger-Messung. | B38 → „Line Distance“/„Build Route“ oder zwei Finger | V4, V33, V35, V37, V38, V42 |
| **B44** | Nr. 2 | Kompass-Modus und Entfernungsmesser | Blickrichtungskegel und Distanzskala vom eigenen Standort. | B32 → Ortungsknopf zwei- bis dreimal | V34, V35, V40 |
| **B45** | Nr. 2 | Meine Inhalte und Ordner | Übersicht aller Wegpunkte, Spuren, Flächen; Ordner, Filter. | Reiter „My Content“ | V4, V5, V14, V33, V34 |
| **B46** | Nr. 2 | Teilen | Wegpunkt oder Ordner als Nur-Ansicht-Link versenden. | B40 bzw. B45 → „Share“ | V5, V14, V29, V40 |
| **B47** | Nr. 2 | Offline-Karten: Liste | Gespeicherte Offline-Karten mit Größe, Fortschritt, Offline-Schalter. | Reiter „Offline Maps“/„Off-Grid“ | V4, V29, V36, V37, V40 |
| **B48** | Nr. 2 | Offline-Karten: neue Karte | Ausschnitt, Detailstufe, Name, Speicherbedarf, Herunterladen. | B47 → „+ New Map“ | V29, V31, V36, V37, V40 |
| **B49** | Nr. 2 | Tracker | Laufweg aufzeichnen mit Zeit, Strecke, Tempo. | Reiter „Tracker“ | V29, V35, V38, V40 |
| **B50** | Nr. 2 | Wetter-Panel | Vorhersage, Wind, Luftdruck, Sonne, Mond, Wildaktivität. | B32 → Wetter-Knopf | V4, V15, V29, V33, V40, V42 |
| **B51** | Nr. 2 | Web: Orts-Info beim Klick | Linkes Panel mit Wetter, Jagdzone, „Add Waypoint“. | Web-Karte → Punkt anklicken | V5, V33 |
| **B52** | Nr. 2 | Web: Hunt Research Tools, Profil | Wohnsitz-Bundesstaat für Lizenz-Chancen festlegen (nur Elite). | Web → „...“ → „My Profile“ | V41 |
| **B53** | Nr. 3 | Dashboard | Kachel-Startseite mit Werkzeugen, Karten, Medien, Sozialem. | App-Start | V27 |
| **B54** | Nr. 3 | Kartenmodus mit Marker-Leiste | Abschüsse, Sichtungen, Kameras, Reservierungen auf der Karte setzen. | B53 → Karte | V27 |
| **B55** | Nr. 3 | Grundstück übernehmen | Flurstück antippen, Fläche berechnen, speichern. | B54 → „Property Info“ | V27 |
| **B56** | Nr. 3 | Wetter, Wind und Ebenen | Wetterwerte, Duftausbreitung, große Ebenenauswahl. | B53 → Kachel „WEATHER“/„HUNTZONE“/„MAPS“ | V27 |

---

## Bildschirme

### B1: Nr. 1 – Konto erstellen
- **Zweck:** Registrierung beim ersten Start der App.
- **Inhalt von oben nach unten:** Überschrift `"Konto erstellen"`; Formularfelder (Einzelheiten nicht ausgewertet); Haken für die AGB; Knopf `"Los geht's"` (V1 00:10).
- **Knöpfe und Gesten:** `"Los geht's"` führt zu B2.
- **Weg dorthin:** 0 Tipps (erster Start).
- **Unterschiede:** Nur Nr. 1 belegt. V25 (00:07) zeigt in der spanischen Fassung, dass die App auch ohne Konto startet: Hinweisleiste `"Regístrate para asegurar tus territorios"` (Registriere dich, um deine Reviere zu sichern). Web-Profil bietet Verknüpfung mit `"Apple ID"` und `"Google"` (V19 00:11). Nr. 2: Anmeldung nur mündlich (Konto auf onxmaps.com anlegen, dann in der App anmelden, V31 01:43; Code von Gutscheinkarte eingeben, V30 03:08).
- **Belege:** V1 (00:10); V25 (00:07); V19 (00:11).

### B2: Nr. 1 – Einstiegsfragen, Einführung, Standortfreigabe
- **Zweck:** Kurzer Fragebogen und Einführung vor dem ersten Revier.
- **Inhalt von oben nach unten:**
  1. Frage mit Antwort `"Ja, ich bin Jäger."` (V1 00:20).
  2. Frage mit Antwort `"Ja, ich habe ein eigenes Revier."` (V1 00:26).
  3. Drei Einführungsseiten, jeweils mit `"Weiter"` (V1 00:31–00:41).
  4. System-Abfrage `"Allow MyHunt to access this device's location?"` (MyHunt den Standort erlauben?) mit `"Allow while using the app"` (Bei Nutzung der App erlauben) (V1 00:42).
- **Knöpfe und Gesten:** Je ein Tipp pro Seite.
- **Weg dorthin:** Nach B1, 6 Tipps bis zur Standortfreigabe, 7 mit Freigabe.
- **Belege:** V1 (00:20–00:42).

### B3: Nr. 1 – Erstes Revier per Ortssuche und Bereichsregler
- **Zweck:** Schneller Ersteinstieg: Revier als Rechteck um einen Ort, ohne Zeichnen.
- **Inhalt von oben nach unten:**
  1. Suchleiste `"Suche nach einem Ort..."` mit Vorschlagsliste (V1 00:49–01:02).
  2. Satellitenkarte mit orangefarbenem Rechteck (V1 01:03).
  3. Schieberegler `"kleinerer Bereich"` / `"größerer Bereich"` (V1 01:03–01:09).
  4. Grüner Knopf `"Jagdrevier speichern"` (V1 01:10).
  5. Danach Meldung `"Dein Jagdrevier ist bereit!"` mit Knopf `"Hochsitz hinzufügen"` (V1 01:19), der direkt zu B14 führt.
- **Knöpfe und Gesten:** Ort wählen, Regler schieben, speichern. Die genaue Grenze wird später in B12 gezogen.
- **Weg dorthin:** Nach B2; 3 Tipps bis gespeichert (Suchfeld, Vorschlag, speichern) plus Regler.
- **Belege:** V1 (00:48–01:19).

### B4: Nr. 1 – Hauptkarte
- **Zweck:** Mittelpunkt der App: Revier, Einrichtungen und Einträge auf dem Luftbild.
- **Inhalt von oben nach unten (Android-Fassung 2023/2024):**
  1. Oben links Revier-Dropdown mit Reviername, z. B. `"Hunting Ground 01"` (Jagdrevier 01) (V21 00:21), `"Hunting Area 03"` mit Wochentag `"Tue 26 Dec"` und kleinem Wetterwert (V23 00:15). Deutsche Fassung: `"Jagdgebiet"` mit `"Private Jagdkarte"` und Pfeil (V17 00:34); iOS: `"Eigenes Revier"` über `"Dein Revier"` (V18 00:13).
  2. Rechts übereinander runde Knöpfe: Wetter, Ebenen, GPS-Ortung (V21 00:21); bzw. Kompass, Ebenen, Ortung (V22 00:20); bzw. Lupe und Ebenen (V17 00:34); bzw. Ebenen und Filter (V18 00:13).
  3. Satellitenkarte mit grüner Reviergrenze und farbigen Symbolen für Einrichtungen (V18 00:13, V21 00:21). Google-Schriftzug unten links (V18 00:13).
  4. Plus-Knopf: orange unten rechts (V17 00:34, V21 00:29, V22 00:32), gelb unten rechts (V3 00:16, V23 00:18), grün unten Mitte auf der Karte (V18 00:13).
  5. Menüleiste unten (siehe Unterschiede).
- **Ältere iOS-Fassung (V2, V24, V25):** Kopf `"Weltkarte"` (V2 00:07) bzw. `"Carte du monde"` mit Zeile `"Édition sans attribution de territoire"` (Bearbeitung ohne Revierzuordnung) (V24 00:07) bzw. `"Mapamundi"` (V25 00:07); rechts drei Knöpfe Standort, Ebenen, Wetter/Wind (V2 00:07, V25 00:07).
- **Werbefassung (V20 00:06):** Reviername `"Glocknerspitz"` mit Dropdown; schwebender Kasten `"Wetter"` mit Stundenleiste (`"13"`, `"14"`, `"15"`; `"12°"`, `"11°"`, `"10°"`).
- **Knöpfe und Gesten:** Zwei-Finger-Zoom (V21 00:25); Tipp auf Karte öffnet B7 (V20 00:16); Langdruck auf Eintrag öffnet B21.
- **Weg dorthin:** 0–1 Tipp (Reiter „Karte“/„Map“).
- **Unterschiede (Menüleiste von links nach rechts):**
  - V2 (iOS, älter): `"Profil"`, `"Meldung"`, grünes `"+"`, `"Tagebuch"`, `"Mehr"`.
  - V24 (französisch): `"Profil"`, `"Mappemonde"` (Weltkarte), grünes `"+"`, `"Territoire"` (Revier), `"Carnet de..."` (abgeschnitten, vermutlich Abschussbuch).
  - V25 (spanisch): `"Mapa"`, `"Territorio"`, grünes `"+"`, `"Agenda"`, `"Perfil"`.
  - V20 (Werbung): Neues, Karte, grünes `"+"`, Gemeinschaft, Profil/Zahnrad (nur Symbole).
  - V1 (Android): fünf Symbole ohne Text: Karte, Liste, gelbes `"+"` in der Mitte schwebend, Fernglas (unsicher), Profil.
  - V3 (Android): `"Karte"`, `"Revier"`, `"Chat"`, `"Bücher"`, `"Profil"`; Plus unten rechts.
  - V17 (Android): `"Karte"`, `"Aktivität"`, `"Wetter"`, `"Jagdzeiten"`, `"Profil"`.
  - V21 (Android, Januar 2024): `"Map"`, `"Feed"`, `"Hunts"`, `"Chat"`, `"Profile"`.
  - V22: `"Map"`, `"News"`, `"Hunt"`, `"Profile"` (4 Reiter). V23: `"Map"`, `"Chat"`, `"Logbook"`, `"Profile"` (4 Reiter).
  - V27 (MyFieldsports, 2021): `"Profile"`, `"Magazine"`, `"Area"`, `"Diary"`, `"Feed"`; Kopf `"Own Area"` (Eigenes Revier) und `"Last drive"` (Letztes Treiben).
  - **Widerspruch:** Die Leisten unterscheiden sich in jedem Video. Neueste datierte Fassung ist V21 (Januar 2024, 5 Reiter, Plus schwebend unten rechts); sie gilt. Der Wechsel vom Plus in der Leistenmitte (ältere iOS-Fassung) zum schwebenden Plus auf der Karte ist durchgängig belegt.
- **Belege:** V1 (01:58, 02:47), V2 (00:07), V3 (00:12–00:20), V17 (00:12, 00:34), V18 (00:13), V20 (00:06, 00:15, 00:35), V21 (00:12–00:29), V22 (00:11–00:32), V23 (00:10–00:18), V24 (00:07), V25 (00:07), V26 (00:01–00:02), V27 (00:20, 10:06).

### B5: Nr. 1 – Revierauswahl
- **Zweck:** Zwischen Revieren wechseln.
- **Inhalt von oben nach unten:** Liste der Reviere; in V22 erst `"Hunting Ground 03"`, dann ein Teilgebiet `"GJ Gellersberg unterer Teil"` (00:20–00:30). Spanische Werbefassung: Dropdown oben rechts mit `"Abrir vista general"` (Übersicht öffnen), `"Filtrar territorio"` (Revier filtern), `"Buscar un lugar"` (Ort suchen) (V26 00:01).
- **Knöpfe und Gesten:** Revier antippen.
- **Weg dorthin:** 1 Tipp (Reviername oben auf B4).
- **Belege:** V21 (00:21), V22 (00:20–00:30), V18 (00:13), V26 (00:01).

### B6: Nr. 1 – Plus-Menü (Aktionsmenü)
- **Zweck:** Alle Erstell-Aktionen an einer Stelle.
- **Inhalt (je Fassung):**
  - V2 (iOS): Menü über dem Plus mit Symbol `"Revier erstellen"` (00:11). V24: `"Créer un territoire"` (00:10). V25: `"Crear territorio"` (00:10).
  - V3 (Android): Kachelmenü mit `"Abschuss, Sichtung oder Einrichtung hinzufügen"` und `"Grenze/Revier hinzufügen"` (00:25).
  - V17: `"Revier erstellen"`, `"Einrichtung erstellen"` (inaktiv) (00:52).
  - V18 (iOS): einzige Option `"Einrichtung erstellen"` direkt über dem Plus (00:23).
  - V21–V23 (Android): vier Kacheln, oben rechts `"Add a harvest, sighting or point of interest"` (Abschuss, Sichtung oder Punkt hinzufügen) (V21 00:34); `"Create New Area"` (Revier erstellen) ausgegraut (V23 00:23).
  - Web (V7 00:50): `"Neues Revier erstellen"`, `"Einrichtung hinzufügen"`, `"Abschuss eintragen"`, `"Sichtung eintragen"`, `"Jagdzeiten"`. Web (V19 00:27): zusätzlich `"REVIER IMPORTIEREN (KML / GPX)"`.
- **Knöpfe und Gesten:** Eintrag antippen.
- **Weg dorthin:** 1 Tipp (Plus auf B4).
- **Unterschiede:** Bei Nr. 2 übernimmt das Werkzeuge-Menü (B38) diese Rolle; Nr. 3 nutzt die Marker-Leiste (B54).
- **Belege:** V2 (00:08–00:11), V3 (00:21–00:25), V7 (00:46–00:50), V17 (00:47–00:52), V18 (00:21–00:23), V19 (00:25–00:27), V21 (00:29–00:34), V22 (00:32–00:37), V23 (00:18–00:23), V24 (00:07–00:10), V25 (00:07–00:10).

### B7: Nr. 1 – Kurzmenü beim Tippen auf die Karte
- **Zweck:** Ohne Plus-Knopf direkt an einer Kartenstelle etwas anlegen.
- **Inhalt von oben nach unten:** Helles Fenster von unten mit `"Ansitz hinzufügen"`, `"Beitrag hinzufügen"`, `"Tierart hinzufügen"`, `"Abbrechen"` (V20 00:18).
- **Knöpfe und Gesten:** Tipp auf die Karte öffnet das Fenster.
- **Weg dorthin:** 1 Tipp.
- **Unterschiede:** Nur im Werbevideo V20 und kurz im Vergleichstest V27 (04:50, Menü „Eintrag hinzufügen“, unsicher) belegt; die Anleitungsvideos nutzen das Plus-Menü.
- **Belege:** V20 (00:16–00:18), V27 (04:50).

### B8: Nr. 1 – Revier zeichnen: Erklärung und Ortssuche
- **Zweck:** Vor dem Zeichnen Gesten erklären und optional zum Ort springen.
- **Inhalt von oben nach unten:**
  1. Erklärfenster `"Trage die Reviergrenzen ein"` (Tippen setzt Eckpunkte, langes Drücken fügt Zwischenpunkte ein) mit Knopf `"Los geht's"` (V2 00:17). FR: `"Créer les limites du territoire"` / `"C'est parti !"` (V24 00:14); ES: `"Crear los límites de tu territorio"` / `"Allá vamos"` (V25 00:14).
  2. Seite `"Ort suchen"` mit Suchfeld (Platzhalter `"Munich, Paris, New York, Lon..."`), Meldung `"Aucun emplacement trouvé"` (Kein Ort gefunden) und Knopf `"Überspringen"` / `"Passer"` / `"Saltar"` (V2 00:28, V24 00:25, V25 00:25).
- **Knöpfe und Gesten:** `"Los geht's"`, dann Ort wählen oder überspringen.
- **Weg dorthin:** 2 Tipps (Plus → „Revier erstellen“).
- **Belege:** V2 (00:17–00:28), V24 (00:14–00:25), V25 (00:14–00:25).

### B9: Nr. 1 – Revier zeichnen: Grenzpunkte oder Flurstück
- **Zweck:** Reviergrenze festlegen.
- **Inhalt (Punkte-Modus):** Satellitenkarte; jeder Tipp setzt einen gelben (V2, V25) bzw. orangefarbenen (V24) Eckpunkt, Linien verbinden sich, eine gestrichelte Linie schließt zum Startpunkt; Knopf `"Weiter"` unten rechts (V2 00:34–00:41); Dialog `"Fertigstellen oder Auswählen?"` mit `"Fertig"` (V2 00:43), FR `"Terminer ou Sélectionner"` / `"Terminer"` (V24 00:38), ES `"¿Finalizar o seleccionar?"` / `"Listo"` (V25 00:36).
- **Inhalt (Flurstück-Modus, V17):** Unteres Menü `"Reviergrenzen"` mit orangefarbenem Knopf `"Landparzelle"`; nach Heranzoomen erscheinen weiße Flurstücksgrenzen; Flurstück wählen und grünen Knopf `"Landparzelle"` tippen; Fläche färbt sich orange; `"Beenden"` (V17 00:58–01:15). Laut Sprecher nur für Österreich, Schweiz, Spanien, Frankreich (V17 00:22).
- **Knöpfe und Gesten:** Tipp auf Karte setzt Punkt; langes Drücken fügt Zwischenpunkt ein (laut Erklärtext V2).
- **Weg dorthin:** 4 Tipps (Plus, Revier erstellen, Los geht's, Überspringen).
- **Unterschiede:** Nr. 2 zeichnet Flächen über „Area Shape“ (B42), Nr. 3 übernimmt Flurstücke per Tipp (B55, nur USA/Kanada).
- **Belege:** V2 (00:34–00:43), V17 (00:22, 00:58–01:15), V24 (00:31–00:38), V25 (00:29–00:36).

### B10: Nr. 1 – Revier benennen und abschließen
- **Zweck:** Namen vergeben und Revier speichern.
- **Inhalt von oben nach unten:**
  1. Grünes Polygon; unten Frage `"Comment voulez-vous nommer votre territoire ?"` (Wie möchten Sie Ihr Revier nennen?) mit Feld `"Saisir le nom..."` (Namen eingeben) (V24 00:41); deutsch Feld `"Namen eingeben..."` (V2 00:47).
  2. Tipp ins Feld öffnet Vollbild-Eingabe `"Renommer le territoire"` (Revier umbenennen) bzw. `"Reescribir nombre de un te..."` mit Knopf `"Ok"` / `"De acuerdo"` oben rechts (V24 00:44–00:52, V25 00:43–00:45).
  3. Zurück auf der Karte Knopf `"Weiter"` / `"Suivant"` / `"Siguiente"` unten rechts (V2 00:58, V24 00:54, V25 00:52).
  4. Flurstück-Weg: `"Weiter"` und Meldung `"Glückwunsch! Es hat alles erfolgreich geklappt!"` mit `"Weiter"` (V17 01:18–01:21).
- **Knöpfe und Gesten:** Linie wechselt von Orange/Gelb (Bearbeiten) zu Grün (gespeichert) (V24 00:41).
- **Weg dorthin:** Nach B9.
- **Unterschiede:** V25 wechselt mitten im spanischen Video auf französische Texte (`"Votre Territoire"`, 00:55) – Fehler im Video, nicht in der App belegt.
- **Belege:** V2 (00:47–00:58), V17 (01:15–01:21), V24 (00:41–00:57), V25 (00:40–00:55).

### B11: Nr. 1 – Revier-Info
- **Zweck:** Alles zu einem Revier: Daten, Mitglieder, Aufgaben, Einrichtungen.
- **Inhalt von oben nach unten:**
  1. Reiter `"Revier"`, `"Mitglieder"`, `"Aufgaben"`, `"Einrichtungen"` (V1 02:11, V17 01:33).
  2. Reiter „Revier“: Reviername (antippbar, Umbenennen mit `"OK"`, V1 02:04–02:10), Einladungscode z. B. `"R4R8VE"` mit Einladen-Knopf (V17 01:33), weiter unten grüner Knopf `"Reviergrenzen bearbeiten"` (V1 02:14, V17 01:42).
  3. Spanische Werbefassung als hochziehbare Leiste unten: `"Territorio propio"` (Eigenes Revier), `"Miembros del territorio"` (Mitglieder), `"Puntos de interés en el territorio"` (Einrichtungen), `"Invitaciones"` (Einladungen), Knopf `"+ Crear punto de interés"` (Punkt erstellen), roter Knopf `"Eliminar territorio"` (Revier löschen); oben Zahnrad und Teilen-Symbol (V26 00:02–00:04).
- **Knöpfe und Gesten:** Leiste hochziehen (V26).
- **Weg dorthin:** 1 Tipp (Revier-Info-Symbol oben rechts bzw. neben dem Reviernamen, V1 01:58, V17 01:30).
- **Belege:** V1 (01:58–02:14), V17 (01:30–01:42), V26 (00:02–00:04).

### B12: Nr. 1 – Reviergrenzen bearbeiten
- **Zweck:** Grenze nachträglich genau anpassen.
- **Inhalt von oben nach unten:** Karte mit Grenzpunkten (orangefarbene Kreise, V17 01:45); Knöpfe `"Alles löschen"` (rot), `"Rückgängig"`, `"Setzen"` (V1 02:17); unten grüner Knopf `"Beenden"` (V1 02:40, V17 01:50).
- **Knöpfe und Gesten:** V1: Punkt antippen → `"Bearbeiten"` → verschieben → `"Verschieben"` (4–6 Tipps je Punkt, 02:24–02:39). V17: Punkt direkt ziehen, mit Häkchen/`"setzen"` bestätigen (01:48, unsicher).
- **Weg dorthin:** 3 Tipps (Revier-Info, Reiter „Revier“, „Reviergrenzen bearbeiten“).
- **Unterschiede:** Widerspruch V1 (Bearbeiten-Knopf nötig) gegen V17 (direktes Ziehen); beide undatiert.
- **Belege:** V1 (02:11–02:46), V17 (01:30–01:50).

### B13: Nr. 1 – Einrichtungsart wählen
- **Zweck:** Typ der Reviereinrichtung festlegen.
- **Inhalt (Liste, V18 iOS):** Überschrift `"Einrichtungen"`, Reiter `"Standard"` und `"Eigene Einrichtungen"`; Einträge mit Zähler: `"Wetter (0/2)"`, `"Ansitz (0)"`, `"Wildkamera (0)"`, `"Futterstelle (0)"`, `"Kirrung (0)"`, `"Luderplatz (0)"`, `"Erdbau (0)"`, `"Falle (0)"` (00:07, 00:28). Spanisch: `"Seleccionar punto de interés"`, Reiter `"Puntos de interés"` / `"Instalaciones propias"`, Einträge `"Puesto de caza (0)"` (Hochsitz), `"Cámara de fauna (0)"`, `"Zona de alimentación (0)"`, `"Puesto de cebo (vegetal) (0)"`, `"Puesto de cebo (carnal) (0)"`, `"Construcción en tierra (0)"`, `"Trampa (0)"` (V26 00:05).
- **Inhalt (Karussell „Pin“, Android):** Typen `"Kanzel"`, `"Drückjagdstand"`, `"Ansitz"` und `"Weiter"` (V1 01:32–01:42). Reiter `"Standard"` / `"PRO-Einrichtungen"`; PRO: Farbpalette, Symbole (Hochsitz, Kanzel, Drückjagdbock, Jagdhütte, Kirrung), Schalter `"Aufgaben zuweisen für diese Einrichtung"`, `"Erstelle eine Reservierung"` (Schnellbuchung), `"Geben Sie die Schussrichtung an"`, Knopf `"Weiter"` (V3 00:38–01:13).
- **Knöpfe und Gesten:** Eintrag antippen; Zähler steigt nach dem Speichern auf `"Ansitz (1)"` (V18 00:54).
- **Weg dorthin:** V18: 2 Tipps (Plus, „Einrichtung erstellen“). V3/V1: nach B14 (Position zuerst).
- **Unterschiede:** Reihenfolge widersprüchlich: iOS-Fassung (V18, V26) erst Typ, dann Position; Android-Fassung (V1, V3) erst Position per Fadenkreuz, dann Typ. Nr. 2 wählt den Typ im Wegpunkt-Formular (B39).
- **Belege:** V1 (01:32–01:42), V3 (00:38–01:13), V18 (00:07, 00:28, 00:54), V26 (00:05).

### B14: Nr. 1 – Einrichtung platzieren
- **Zweck:** Genaue Position festlegen.
- **Inhalt (Tipp-Variante):** Blaues Banner unten `"Bitte berühre jetzt die Karte an der Position, an der du deine Einrichtung setzen möchtest."` mit `"Abbrechen"` und `"Weiter"` (V18 00:32–00:38); spanisch `"Por favor, toca ahora el mapa en la posición en la que te gustaría colocar tu instalación."` mit `"Confirmar"` (V26 00:07–00:08).
- **Inhalt (Fadenkreuz-Variante):** Karte unter festem Fadenkreuz verschieben, Knopf `"Setzen"` (V1 01:25–01:31, V3 00:31–00:36).
- **Knöpfe und Gesten:** Tipp auf Karte bzw. Karte verschieben.
- **Weg dorthin:** 3 Tipps (V18) bzw. 2 Tipps (V3: Plus, Kachel).
- **Unterschiede:** Neuere Android-Fassungen (V3, V21–V23) nutzen durchgehend das Fadenkreuz. Nr. 2 nutzt ebenfalls ein Fadenkreuz (V29 26:25, V40 01:28); V29 (24:09) kritisiert, dass beim Flächenzeichnen kein Fadenkreuz vorhanden ist.
- **Belege:** V1 (01:25–01:31), V3 (00:31–00:36), V18 (00:32–00:38), V26 (00:07–00:08).

### B15: Nr. 1 – Einrichtung benennen und Details
- **Zweck:** Namen und Zusatzangaben vergeben, speichern.
- **Inhalt von oben nach unten:** Fenster von unten mit vorausgefülltem Namen (`"Ansitz"`), Feld `"Namen eingeben..."`, Schalter `"Position ändern"` (V18 00:40); Tipp öffnet Vollbild `"Einrichtung benennen"` mit `"Ok"` (V18 00:43, V1 01:44); PRO-Einrichtung zusätzlich Notizen (Editor mit `"OK"`) und Bild (V3 01:16–01:27); grüner Knopf `"Speichern"` (V1 01:51, V3 01:30) bzw. `"Weiter"` (V18 00:51).
- **Weg dorthin:** Nach B14.
- **Unterschiede:** V18 bemängelt den Bruch durch die leere Vollbildseite beim Benennen (00:43). Nr. 2 hat alle Felder auf einer Seite (B39).
- **Belege:** V1 (01:44–01:56), V3 (01:16–01:30), V18 (00:40–00:51).

### B16: Nr. 1 – Einrichtungs-Detail
- **Zweck:** Zusammenarbeit an einem Hochsitz: wer sitzt wo, Aufgaben, Reservierung, sichere Schussrichtung.
- **Inhalt von oben nach unten:**
  1. Reiter `"Einchecken"`, `"Aufgaben"`, `"Buchungen"`, `"Bearbeiten"` (V3 01:50–02:55); englisch `"Check-in"`, `"Tasks"`, `"Booking"`, `"Shooting angle"` (Schusswinkel) (V23 01:47–02:08).
  2. Einchecken: Knopf `"Einchecken"`, Status `"Max Mustermann Eingecheckt vor 0 min"` (V3 01:58).
  3. Aufgaben mit Fälligkeitsdatum, Uhrzeit, Zuweisung an Mitglieder (V3 02:08).
  4. Buchungen: Einrichtung 24 Stunden buchen oder sperren; Kürzel des Buchenden (`"MM"`) erscheint am Symbol auf der Karte (V3 02:19–02:48).
  5. Bearbeiten: `"Position"`, `"Kategorie"` (V3 02:55).
  6. Ohne Abo: blauer Knopf mit Schloss `"Unlock More Features"` (Weitere Funktionen freischalten) unter den Reitern (V23 02:14).
  7. Detailkarte eines Punkts zeigt automatisch Wetter zum Erstellzeitpunkt: Symbol, `"+1°C"`, `"4 km/h"`, Windpfeil, Knopf `"Edit"` (V23 00:54, 03:05).
- **Weg dorthin:** 1 Tipp (Symbol auf B4).
- **Unterschiede:** Pro-Funktionen laut Abspann V18 (01:11–01:22): `"Ansitze im Team zuweisen oder buchen"`, `"Ansitze sperren – falls beschädigt"`, `"Aufgaben für Einrichtungen erteilen"`, `"Deine individuellen Einrichtungen erstellen"`. Nr. 2 hat stattdessen Wind-Werkzeuge am Wegpunkt (B41); Nr. 3 nennt Stand-Reservierungen (V27 00:30, 09:47).
- **Belege:** V3 (01:36–03:12), V18 (01:07–01:22), V23 (00:54, 01:47–02:14, 03:05).

### B17: Nr. 1 – Eintrag platzieren und Typ wählen
- **Zweck:** Gemeinsamer Einstieg für Abschuss, Sichtung, Notiz-Punkt und Hochsitz.
- **Inhalt von oben nach unten:**
  1. Karte mit festem blauem Fadenkreuz, Knopf `"Place"` (Platzieren) unten rechts (V21 00:41–00:45, V22 00:42–00:45, V23 00:28–00:30).
  2. Seite `"Pin"`: waagrechte Symbolleiste zum Wischen: `"Pin"`, `"Harvest"` (Abschuss), `"Sighting"` (Sichtung, Augen-Symbol), `"Point of Interest"`, `"High Seat"` (Hochsitz), weitere nach rechts; grüner Knopf `"Continue"` (Weiter) (V21 00:47–00:50, V22 00:48–00:51, V23 01:09–01:17).
- **Weg dorthin:** 2 Tipps (Plus, Kachel), dann `"Place"` (3).
- **Belege:** V21 (00:34–00:50), V22 (00:37–00:51), V23 (00:23–00:32, 01:05–01:17), V3 (00:25).

### B18: Nr. 1 – Wildart wählen
- **Zweck:** Art, Unterart und Anzahl festlegen.
- **Inhalt von oben nach unten:** Kacheln für Wildart (`"Roe deer"`, Rehwild), dann Unterart (`"Doe"`, Ricke), Anzahl `"1"`, Knopf `"Continue"` (V21 00:51–00:59, V22 00:53–01:01).
- **Weg dorthin:** 5 Tipps (Plus, Kachel, Place, Typ, Continue).
- **Unterschiede:** Spanische Werbefassung V26 hat alles auf einer Seite (siehe B19).
- **Belege:** V21 (00:51–00:59), V22 (00:53–01:01).

### B19: Nr. 1 – Mehr Details (Abschuss, Sichtung, Notiz)
- **Zweck:** Optionale Angaben und Speichern.
- **Inhalt von oben nach unten (Abschuss, V21):** Überschrift `"More Details"`; Feld `"Note"` mit `"Write your note here..."` (01:00); `"Date & Time"` vorausgefüllt (01:07); `"Cause of death"` (Todesursache) mit Mehrfachwahl, z. B. `"Harvested"` (Erlegt) und `"Road Accident"` (Wildunfall) (01:10–01:20); `"Weight, Age"` mit je eigenem Eingabefenster und `"Ok"` (01:24–01:38); `"Diseases"` (Krankheiten) (01:43); `"Shot position"` (Treffersitz) (01:53); `"Shooting position & stand"` mit `"Select location"` → Karte, Hochsitz wählen (`"High Stand, 80m Range Rings"`), `"Place"` (02:01–02:09); oranger Knopf `"Save"` (02:12).
- **Sichtung (V22):** `"Add a note"` (`"Looks Wounded!"`), `"Date & Time"` mit Drehrad, `"Weight, Age"` (`"25 kg"`, `"5 years"`), Schalter mit Augen-Symbol für Sichtbarkeit (aus = `"visible only to you"`, nur für dich sichtbar), Kamera/Galerie, `"Save"` (01:03–01:52).
- **Notiz-Punkt (V23):** `"Write a note"`, Datum/Uhrzeit (`"01-11-2023"`, `"11:26 AM"`), grünes `"Save"` (00:35–00:43). Hochsitz-Punkt: Namensfeld (`"High Seat"` → `"High Seat 10"`), Notiz (`"Lock code 3456"`), Kamera, `"Save"` (01:19–01:34).
- **Einseitige Fassungen:** Spanisch `"Crear registro"` (Eintrag erstellen): Notizfeld `"Escribe tus notas aquí..."`, Region `"Europa meridional"`, Typ `"Derribo"` (Abschuss) / `"Observación"` (Sichtung) / `"Otro"` (Anderes), Wildart (z. B. `"Ciervo común"`, Rothirsch), `"Cantidad"` mit +/-, `"Mostrar más"`, grünes `"Guardar"` (V26 00:12–00:16). Werbung V20: Titel `"Eintrag"` mit Beispielfoto und Kamera-Symbol, Symbolleiste Sichtung/Abschuss, kleine Karte mit Ortsname `"Großkitzstein"`, grüner Knopf (00:24–00:28).
- **Weg dorthin:** 6 Tipps (bis „Continue“ in B18).
- **Unterschiede:** Nr. 2 und Nr. 3 haben kein eigenes Abschussformular in den Videos; Nr. 2 nur Wegpunkt-Symbole wie `"Shot"`, `"Meat"`, `"Buck"` (V29 28:02–28:31). Nr. 3 (V27 01:47–02:26): Abschussort markieren, Art (`"Buck"`/`"Doe"`, europäische Arten fehlen), Notizen.
- **Belege:** V20 (00:24–00:28), V21 (01:00–02:12), V22 (01:03–01:52), V23 (00:35–00:43, 01:19–01:34), V26 (00:12–00:16), V27 (05:18–05:21, 15:15).

### B20: Nr. 1 – Erfolgsmeldung mit Abzeichen
- **Zweck:** Bestätigung und Belohnung nach dem Speichern.
- **Inhalt:** `"Sighting"`, `"Roe deer"`, `"Congratulations! You earned a new sighting badge!"` (Glückwunsch! Du hast ein neues Sichtungs-Abzeichen verdient!); danach grüner Pin mit Hirsch-Symbol auf der Karte (V22 01:54–01:58).
- **Weg dorthin:** Automatisch nach B19.
- **Unterschiede:** Abschuss erscheint als oranger Pin mit Rehkopf (V21 02:19), Notiz als blaue Nadel mit Info-Symbol (V23 00:50). Abzeichen-Reiter `"Badges"` im Profil (B26).
- **Belege:** V22 (01:54–01:58), V21 (02:19), V23 (00:50, 01:38).

### B21: Nr. 1 – Eintrag bearbeiten (Langdruck)
- **Zweck:** Eintrag später ergänzen (Foto, Gewicht).
- **Inhalt:** Kurzmenü nach langem Drücken auf den Pin mit `"Edit"` (V21 02:26–02:30, V22 02:04–02:08); Bearbeitungsseite wie B19 mit Kamera-Plus-Symbol für Fotos, `"Save"` (V21 02:32–02:35). V23: einfacher Tipp öffnet Detailfenster mit `"Edit"` (00:54).
- **Weg dorthin:** 1 Langdruck + 1 Tipp.
- **Belege:** V21 (02:26–02:35), V22 (02:04–02:20), V23 (00:54).

### B22: Nr. 1 – Tagebuch
- **Zweck:** Alle eigenen Einträge in zeitlicher Folge und als Bildergalerie.
- **Inhalt von oben nach unten:** Reiter `"Entries"` (Einträge) und `"Gallery"` (Galerie) (V23 03:02); spanisch `"Registros"` / `"Galería"` mit Profil-Symbol oben rechts (V26 00:22). Liste mit Datum (`"09 Jul"`, `"06 Jul"`), farbigem Tier-Symbol, Art des Eintrags (`"Observación Ciervo común..."`) und Name des Erfassers (V26 00:22). Tipp öffnet Detail mit Wetterdaten und `"Edit"` (V23 03:05) bzw. Notiz-Fenster `"Añadir una nota"` mit `"De acuerdo"` (V26 00:23–00:26).
- **Weg dorthin:** 1 Tipp (Reiter „Logbook“, „Agenda“, „Tagebuch“, „Hunts“ oder „Diary“ je Fassung).
- **Unterschiede:** In V21 heißt der Reiter `"Hunts"` (Inhalt nicht gezeigt). Nr. 2 hat statt Tagebuch „My Content“ (B45).
- **Belege:** V2 (00:07), V20 (00:25), V23 (02:56–03:07), V26 (00:22–00:27), V27 (10:06).

### B23: Nr. 1 – Revier-Chat mit Aktivitätsprotokoll
- **Zweck:** Alle Mitglieder sehen automatisch, was im Revier passiert.
- **Inhalt:** Revier wählen (`"Revier 03"`, `"Hunting Area 03"`); Verlauf mit Systemmeldungen wie `"Jagdhütte wurde von Ihnen hinzugefügt"`, `"Jagdhütte wurde von Max Mustermann gebucht"` (V3 03:13–03:41), `"High seat 10 has been added by John Smith"` (V23 02:44). Tipp auf eine Meldung öffnet den Punkt zum Bearbeiten (V23 02:44–02:54).
- **Weg dorthin:** 2 Tipps (Reiter „Chat“, Revier).
- **Belege:** V3 (03:13–03:41), V23 (02:32–02:54).

### B24: Nr. 1 – Feed „Neues“
- **Zweck:** Jagderlebnisse mit der Gemeinschaft teilen.
- **Inhalt:** Ansicht `"Neues"` mit Beitrag (Name `"Maria Peter"`, Foto eines Hirschs, Text `"Heuer fängt der Herbst wild an..."`, Herz, Kommentar-Symbol) (V20 00:35).
- **Weg dorthin:** 1 Tipp (Reiter „Feed“/„News“/Neues).
- **Unterschiede:** MyFieldsports hat zusätzlich `"Magazine"` (V27 10:06). Kein Gegenstück bei Nr. 2; Nr. 3 hat Kacheln `"FRIENDS"` und `"ACTIVITY"` (V27 00:20).
- **Belege:** V20 (00:35), V21 (00:12), V22 (00:11), V27 (10:06).

### B25: Nr. 1 – Wetter-Panel
- **Zweck:** Jagdwetter am Revier auf einen Blick.
- **Inhalt von oben nach unten (spanische Werbefassung):** Ort (`"San Vicente del Raspeig"`), `"Jueves 09.07"`, `"30°"`; Wind `"11.6 km/h"` mit drehendem Pfeil; Luftfeuchte (`"93 %"`, unsicher), Luftdruck (`"1016 hPa"`, unsicher); Sonnenauf- und -untergang; Mondphase `"Menguante gibosa"` (abnehmender Mond); `"Períodos solventes"` (beste Aktivitätszeiten, z. B. `"04:30 - 06:30"`); `"Actividad animal"` (Wildaktivität) mit 7-Tage-Vorhersage (V26 00:30–00:33).
- **Knöpfe und Gesten:** Leiste unten auf der Karte nach oben ziehen (V26 00:28).
- **Weg dorthin:** 1 Wischgeste.
- **Unterschiede:** V20 zeigt nur die Stundenleiste `"Wetter"` (00:06). In V17 ist `"Wetter"` ein eigener Reiter, in V2/V25 ein Knopf auf der Karte, in V18 eine Einrichtungsart `"Wetter (0/2)"` – Inhalt jeweils nicht gezeigt. Nr. 2: B50; Nr. 3: B56.
- **Belege:** V20 (00:06), V26 (00:28–00:33), V27 (02:56).

### B26: Nr. 1 – Profil
- **Zweck:** Nutzerdaten, Ausrüstung, Dokumente, Abzeichen, Kontostand.
- **Inhalt von oben nach unten (2023/2024):** Überschrift `"Profile"`; Reiter `"User"`, `"Gear"` (Ausrüstung), `"Documents"` (Dokumente), `"Badges"` (Abzeichen); rundes Profilbild mit Initialen `"JS"` und Kamera-Symbol; Felder mit Stift: `"First Name"`, `"Last Name"`, `"Language"`, `"Country"`, `"Measurements"` (`"Meter, Kilogram, Celsius"`), `"E-mail"`; ganz unten `"Account Status: Myhunt Basic"` (V21 00:09–00:10).
- **Ältere deutsche Fassung (V17 00:12):** Reiter `"Nutzer"`, `"Ausrüstung"`, `"Dokumente"`, `"Abmelden"`; Felder `"Vorname"`, `"Nachname"`, `"Sprache"`, `"Land"` (`"Österreich, Vorarlberg, Feldkirch"`), `"E-Mail"`.
- **Weg dorthin:** 1 Tipp (Reiter „Profil“).
- **Unterschiede:** Widerspruch V17 (`"Abmelden"` als Reiter) gegen V21–V23 (`"Badges"`); V21 ist neuer und gilt.
- **Belege:** V17 (00:12), V21 (00:09–00:10), V22 (00:09), V23 (00:10).

### B27: Nr. 1 – Web: Profilseite mit Abo-Karte
- **Zweck:** Startseite der Web-Fassung nach der Anmeldung.
- **Inhalt von oben nach unten:**
  1. Linke senkrechte Leiste: Karte, Profil (V7 00:19); Karte, Ordner/Liste, Profil/Zahnrad (V8 00:18); Logo, Profil, Karte, Jagd (Hirschkopf), Logbuch, Wetter, Zahnrad (V19 00:15).
  2. Überschrift `"Dein Jagdgefährte Profil"` (V7 00:19, V8 00:18).
  3. Initialen `"MM"`, Felder (`"Name"`, `"Nachname"`, `"Geburtsdatum"`, `"E-Mail"`, `"Rolle: Jagdaufseher"`, V8; Telefon, Straße, PLZ, Ort, V19), Verknüpfung `"Apple ID"`/`"Google"`, `"SPEICHERN"`, `"ABMELDEN"` (V19, unsicher).
  4. Rechts Abo-Karte: `"PRO"` mit `"38,99 €"` (V7); `"Aktiver Plan"`, Reviertyp `"DE-25-150"`, `"Abonnement verwalten"` (V8); `"Goldmitgliedschaft"` `"ab 24,99 €"` (V19).
  5. Knöpfe für App Store und Google Play.
- **Weg dorthin:** 0 Tipps nach Anmeldung.
- **Unterschiede:** Preise widersprechen sich (PRO 38,99 € gegen Goldmitgliedschaft ab 24,99 €; Zeitraum jeweils nicht lesbar); alle Videos undatiert. MyFieldsports: Pro etwa 60 £ pro Jahr, kostenlose Testzeit ohne genannte Dauer, 80 % der Funktionen dauerhaft kostenlos (V27 13:52–15:16). Eine Bezahlseite in der App ist für Nr. 1 nicht belegt.
- **Belege:** V7 (00:19), V8 (00:18), V9 (00:07), V19 (00:11–00:15), V27 (13:52–15:16).

### B28: Nr. 1 – Web: Jagdkarte, Revier zeichnen, bearbeiten, löschen
- **Zweck:** Revier am PC anlegen und pflegen.
- **Inhalt von oben nach unten:** Suchfeld `"Ort suchen..."` oben links; Klappmenü mit Reitern `"Jagdkarte"` / `"Optionen"` (V7 00:36) bzw. `"Karten"` / `"Wähle ein Revier"` (V8 00:27); Titel `"Private Jagdkarte"` (V19 00:22); Satellitenkarte; rechts oben Zoom, Vollbild, Ebenen (V19); unten rechts gelber `"+"`-Knopf und Zahnrad.
- **Zeichnen:** `"+"` → `"Neues Revier erstellen"` → Punkte klicken (grüne gestrichelte Linie; Klick auf Punkt zeigt gelben Papierkorb) → Textfeld `"Füge hier den Namen des Revieres ein"` → gelber Knopf `"Speichern"` (V7 00:46–01:10).
- **Bearbeiten/Löschen:** Menü → `"Wähle ein Revier"` → `"Optionen"` → `"Bearbeiten"` oder `"Grenzen verschieben / löschen"` (V7 01:31–01:45); oder Stift neben Reviername → gelber Knopf `"Löschen"` → Bestätigung `"Löschen"` (V7 01:50–02:00).
- **Weg dorthin:** 1 Klick (Karten-Symbol auf B27).
- **Belege:** V7 (00:19–02:04), V8 (00:22–00:27), V9 (00:11), V19 (00:19–00:22).

### B29: Nr. 1 – Web: Revier importieren (KML/GPX)
- **Zweck:** Bestehende Grenzen aus Datei übernehmen.
- **Inhalt:** Fenster mit `"DATEI AUSWÄHLEN..."` und englischem Hinweis `"Choose to drag and drop files or click"` (Datei hineinziehen oder klicken); grüner Knopf `"REVIER IMPORTIEREN"` (V19 00:32–00:40). Danach grüne Punktlinie; Punkte ziehen oder anklicken und löschen; automatischer Name `"revier_poly_3857"` oben links umbenennen; `"SPEICHERN"` (V19 00:42–01:06). Revier erscheint unter `"WÄHLE EIN REVIER"` mit grünem Haken (V19 01:18–01:21).
- **Weg dorthin:** 3 Klicks (Karte, `"+"`, „REVIER IMPORTIEREN“).
- **Unterschiede:** Sprachmischung im Dialog (V19 00:32).
- **Belege:** V19 (00:12–01:21).

### B30: Nr. 1 – Web: Reviermenü, Einladungscode, Mitglieder, Rollen
- **Zweck:** Mitjäger einladen und Rechte vergeben.
- **Inhalt von oben nach unten:** Unterreiter `"Reviermenü"` und `"Mitglieder"`; Bereich `"Einladungscode"` mit fünfstelligem Code (`"78534"`) und Kopier-Symbol (V8 00:41–00:46); Mitgliederliste (`"SJ Sarah Jane"`, Rolle `"Gast"`) mit `"Optionen"` → `"Als Admin befördern"`, `"Als Gast herabstufen"`, `"Aus Revier entfernen"` (V8 00:55–01:10); Knopf `"Mehr über die Rollen"` → Fenster `"Was ist die Gast Rolle?"` mit `"Weiter"` (V8 01:19–01:24).
- **Weg dorthin:** 5 Klicks (Karte, Menü, „Wähle ein Revier“, Revier, „Reviermenü“).
- **Unterschiede:** In der App steht ein sechsstelliger Buchstaben-Code (`"R4R8VE"`) im Reiter „Revier“ (V17 01:33) – Widerspruch zur fünfstelligen Zahl im Web (V8); beide undatiert.
- **Belege:** V8 (00:18–01:24), V17 (01:33).

### B31: Nr. 1 – Web: Revier beitreten
- **Zweck:** Mit Code einem Revier beitreten.
- **Inhalt:** Seitenleiste `"Wähle ein Revier"` mit gelbem Knopf `"REVIER BEITRETEN"`; Fenster mit Feld `"Zugangscode eingeben"` und `"BEITRETEN"`; Karte zoomt auf das Revier (`"EJ Bregenz"`); Hinweisfenster `"Was ist das JGP-Modell?"` mit `"Weiter"`; eigene Rolle in der `"Gästegruppe"` (V9 00:13–00:40).
- **Weg dorthin:** 3 Klicks (Karten, „Wähle ein Revier“, „REVIER BEITRETEN“) plus Code und „BEITRETEN“.
- **Belege:** V9 (00:07–00:40).

### B32: Nr. 2 – Hauptkarte
- **Zweck:** Vollbild-Karte als Start, alle Werkzeuge darüber.
- **Inhalt von oben nach unten (iOS 2024/2025):**
  1. Kopf: links Drei-Striche-Menü bzw. `"ELITE"`, Mitte `"onX HUNT"`, rechts Lupe und `"Weather"`-Knopf mit Temperatur (V34 01:10, V35 02:45, V36 00:00, V37 00:08).
  2. Oben links Maßstab und Höhe (`"7000 ft / 2601 ft elevation"`, V36 00:00).
  3. Karte mit farbigen Grenzen (gelb `"BUREAU OF LAND MANAGEMENT"`, grün `"STATE OF WYOMING"`, V36 00:00) und Wegpunkten.
  4. Schwebende Knöpfe: `"Layers"` / `"Hunt Map Layers"` unten links (V35, V36, V37, V40); rechts Ortung/Kompass, Entfernungsmesser, Kartenart `"Hybrid"`/`"3D"` bzw. `"Hyb 2D"` (V34, V35, V37); in V36 zusätzlich `"Offgrid"` links, `"Compass"` und `"3D"` rechts.
  5. Menüleiste unten (siehe Unterschiede).
- **Ältere Fassung (V29, 2019):** Ladebild `"HUNTING IS BETTER WITH FRIENDS. SHARE THE APP."` (Jagen ist besser mit Freunden. Teile die App.) (02:09); Kopf mit Menü und Suchleiste `"onX HUNT"`; rechts Kartenart `"Sat"` und Ortung; unten Kachel `"Temp / Wind"` (02:11–04:54). V38 (2020): rechts `"Sat"` und Kompass-Wind-Knopf mit `"81°"`; unten Maßstab, Koordinaten, `"Elevation 1024 ft"` (00:33).
- **Web:** Linke Leiste (Suche, Ebenen, Meine Inhalte, Offline-Karten, Werkzeuge, Elite, Hilfe, Konto; Reihenfolge je Video verschieden, V4 00:32, V5 00:38, V14 00:53, V28 04:19, V31 00:30, V33 01:00); rechte Werkzeugleiste `"Tools"`, `"Waypoint"`, `"Line"`, `"Area"`, `"Location"`, `"Share"`, `"3D"` (V33 08:37); Wetter-Kachel unten rechts (V14 00:53, V33 01:00).
- **Weg dorthin:** 0 Tipps.
- **Unterschiede (Menüleiste Handy, links nach rechts):**
  - V29 (2019): `"Map Layers"`, `"Off-Grid"`, `"My Content"`, `"Tools"`, `"Tracker"`. V38 (2020): gleich, aber `"Map Tools"`.
  - V14 (Juli 2022): `"Map Layers"`, `"Offline Maps"`, `"My Content"`, `"Tracker"`, `"Go Hunt"`.
  - V40 (Oktober 2022): `"Offline Maps"`, `"My Content"`, `"Tools"`, `"Tracker"` (4).
  - V15 (Juli 2023): Karte, `"Layers"`, `"Saved"`, Fernglas, `"More"` (Symbole, teils unsicher).
  - V4 (April 2024, Android): `"Offline Maps"`, `"My Content"`, `"Layers"`, `"Tools"`.
  - V36 (Juni 2024): `"Offline Maps"`, `"My Content"`, `"Map Layers"`, `"Search"`, `"Tracker"`.
  - V35 (Juli 2024): `"Offline Maps"`, `"My Content"`, `"Tools"`, `"Tracker"`, `"HuntCentral"`.
  - V34 (März 2025): `"Offline Maps"`, `"My Content"`, `"Map Tools"`, `"Trail Cameras"`, `"Tracker"`.
  - V37 (Oktober 2025): `"Offline Maps"`, `"My Content"`, `"Tools"`, `"Trail Cameras"`, `"Tracker"`.
  - **Neueste Fassung (V37, bestätigt durch V34) gilt:** Offline-Karten, Meine Inhalte, Werkzeuge, Wildkameras, Tracker; Ebenen sind ein schwebender Knopf auf der Karte. V42 zeigt keine Leiste.
- **Belege:** V4 (00:00, 10:56), V14 (00:53, 04:04), V15 (00:07), V29 (02:09–04:54), V34 (01:10), V35 (02:45), V36 (00:00), V37 (00:08), V38 (00:33), V40 (00:19–00:23), V42 (00:06).

### B33: Nr. 2 – Seitenmenü
- **Zweck:** Konto und Abo-Stand.
- **Inhalt:** Profilbild, Name, E-Mail, Status `"Premium User | Go Elite"`, Eintrag `"Upgrade"` (V29 02:12, 02:53). Web: `"Settings"`, `"My Account & Settings"`, `"The Benefits"`, `"Invite Friends"`, `"Help"` (V14 00:53).
- **Weg dorthin:** 1 Tipp (Drei-Striche-Menü).
- **Belege:** V29 (02:12, 02:53), V14 (00:53).

### B34: Nr. 2 – Bezahlseite und Abo-Stufen
- **Zweck:** Abo abschließen.
- **Inhalt (App, 2019):** Elite (alle US-Bundesstaaten) `"$14.99 /monthly"` oder `"$99.99 /yearly"` (V29 02:55); Premium (1 Bundesstaat) mündlich `"$24.99 a year"` (V29 03:12).
- **Inhalt (Webseite, undatiert):** `"Premium - 1 State"` 29,99 $ pro Jahr, `"Elite - 50 States"` 99,99 $ pro Jahr, Knopf `"Start Free Trial"`, `"Login"` (V28 13:29).
- **Testzeit:** `"Free 7-Day Trial"` mit Knopf `"See Pricing"`, ohne Vorauszahlung (V31 01:37–01:56).
- **Weitere Hinweise:** Elite-Sperre `"Welcome to onX Labs. Upgrade your membership to Elite to access our latest tools. See Upgrade Options"` (V4 09:37); Hinweis `"ONLY WITH ELITE"` (V41 00:01); Gutscheinkarten im Laden für 1 Jahr (V30 00:15–00:25); Rabattcode `"MWF20"` (20 %) (V32 02:16); Premium = ein Bundesstaat, Elite = alle Staaten und Kanada (V14 53:41–54:05).
- **Weg dorthin:** 2 Tipps (Menü, „Upgrade“).
- **Unterschiede:** Premium-Preis widersprüchlich: 24,99 $ (V29, mündlich, 2019) gegen 29,99 $ (V28, Bildschirmfoto); V38 (2020) nennt mündlich „ca. 10 $ pro Bundesstaat“ (unsicher). V28 zeigt den Preis im Bild und gilt. Nr. 3: HuntStand Pro 29,99 $ pro Jahr, eine Woche gratis (V27 02:00, 13:58); V29 nennt 24,99 $ (2019, mündlich) – V27 ist neuer und gilt.
- **Belege:** V4 (09:37), V14 (53:41–54:05), V28 (13:29–14:44), V29 (02:12–03:12, 28:44), V30 (00:15–03:17), V31 (01:37–01:56), V32 (02:16), V38 (02:08–02:20), V41 (00:01).

### B35: Nr. 2 – Kartenebenen
- **Zweck:** Zusatzinformationen ein- und ausschalten.
- **Inhalt von oben nach unten:** Aufteilung `"My Layers"` / `"Layer Library"` (V29 06:55); je Bundesstaat Schalter, z. B. `"AZ Private Lands"`, `"AZ Gov Lands"`, `"AZ GMUs"`, `"AZ Possible Access"`, `"AZ Game Distribution"` mit einzelnen Tierarten (V4 03:42–04:36); Kategorien `"Hunt"`, `"Trails & Rec"`, `"Water"` und alphabetische Staatenliste (V38 02:04–02:08); `"Land & Access"` (`"Slope Angle"` mit Deckkraft-Regler `"Opacity"`), `"Trees/Crops/Cover"` (`"US Crop Distribution"`, Laub- und Nadelbaum-Ebenen, `"Thermal Deer Cover"`, `"Acorn Producing Oaks"`), `"Wildlife Layers"`, `"Current Conditions"` (`"Active Wildfire"`, `"Drought Data"`, `"Air Quality"`, `"Precipitation Radar"`) (V4 04:59, V14 14:30–44:15, V33 03:38–05:59).
- **Knöpfe und Gesten:** Schalter je Ebene.
- **Weg dorthin:** 1 Tipp (Reiter bzw. Knopf „Layers“).
- **Unterschiede:** V14 (Juli 2022): neue einheitliche Ebenenliste, die alte galt als unübersichtlich (20:25). Nr. 1: Ebenen-Knopf überall sichtbar, Menü nie geöffnet; laut V27 (10:20) nur `"Yellow Map"`, `"Hybrid"`, `"Google"`. Nr. 3: B56.
- **Belege:** V4 (03:40–05:00), V14 (14:20–44:15), V28 (05:00–05:37), V29 (06:54–19:02), V33 (01:10–06:24), V38 (02:04–02:11).

### B36: Nr. 2 – Basiskarten
- **Zweck:** Kartenart wechseln.
- **Inhalt:** Fenster `"Basemaps"` von unten mit `"Satellite"`, `"Hybrid"`, `"Topo"` und `"2D Map"` / `"3D Map"` (V40 03:20, V42 00:33, V33 06:24); Web zusätzlich `"3D"` nur am PC (V28 06:12, 08:23). Ältere Fassung: Knopf `"Sat"` wechselt reihum zu `"Hybrid"` und `"Topo"` (V29 03:48).
- **Weg dorthin:** 1 Tipp (Kartenart-Knopf).
- **Unterschiede:** V28 (undatiert) bemängelt, dass 3D nur am PC geht; V35 (2024) und V36 zeigen einen `"3D"`-Knopf in der Handy-App mit Überhöhungsregler (V35 05:41–05:45). Neuere Fassung gilt: 3D auch am Handy.
- **Belege:** V28 (06:12–08:37), V29 (03:48), V33 (06:24), V35 (05:41), V36 (00:00), V40 (03:19–03:22), V42 (00:33).

### B37: Nr. 2 – Grundstücks-Info
- **Zweck:** Eigentümer und Grenzen eines Grundstücks erkennen.
- **Inhalt:** Rote Grenzlinien mit Eigentümernamen in weißer Schrift (`"CRANE JOSEPH"`, V38 00:33); beim Antippen Name, Steueradresse, Fläche in Acres (V29 07:05); Reiter `"Land Info"` im Wegpunkt-Detail (V15 00:31).
- **Weg dorthin:** 1 Tipp (Grundstück antippen) bei aktivierter Ebene „Private Lands“.
- **Unterschiede:** Nur USA/Kanada. Nr. 1 nutzt Flurstücke nur zum Revier-Anlegen (B9).
- **Belege:** V15 (00:31), V28 (05:00–05:06), V29 (07:05), V38 (00:33–01:00).

### B38: Nr. 2 – Werkzeuge-Menü
- **Zweck:** Alle Zeichen- und Markier-Werkzeuge.
- **Inhalt:** Raster mit `"Build Route"`, `"Line Distance"`, `"Area Shape"`, `"Add Photo"`, `"Add Waypoint"`, `"Mark My Location"`, `"Compass Mode"`, `"Hunt Calendar"` (V15 00:08); Überschrift `"Map Tools & Markups"` (V38 01:19).
- **Weg dorthin:** 1 Tipp (Reiter „Tools“/„Map Tools“).
- **Belege:** V15 (00:07–00:08), V29 (24:00), V33 (08:37), V38 (01:17–01:19), V40 (01:25).

### B39: Nr. 2 – Wegpunkt anlegen
- **Zweck:** Hochsitz, Kamera, Lager oder Wildzeichen markieren.
- **Inhalt von oben nach unten:** Fadenkreuz-Position (V29 26:25, V40 01:28); Name vorausgefüllt mit Datum (`"Waypoint 07/27/23 09:16"`); `"Type"` mit `"Recently Used"` und `"More"` → `"All Types"` (über 80 Symbole, z. B. `"Tree Stand"`, `"Ladder Stand"`, `"Blind"`, `"Trail Cam"`, `"Deer Feeder"`, `"Cabin"`, `"Bedding Area"`, `"Scrape"`, `"Rub"`, `"Blood"`, `"Buck"`); `"Color"`; `"Photos"` `"+ Add"` (Foto aufnehmen oder aus Mediathek); `"Folders"` `"+ Add"`; `"Notes"` (`"Start Typing..."`); roter Knopf `"Save"` (V15 00:10–00:30, V35 06:30–06:35, V40 01:31–01:40).
- **Knöpfe und Gesten:** Langdruck auf die Karte öffnet direkt „Add Waypoint“ (V35 06:30).
- **Weg dorthin:** 2 Tipps (Tools, Add Waypoint) oder 1 Langdruck.
- **Unterschiede:** Zahl der Farben widersprüchlich: 16 (V5 Web), 8 (V33 Web), 7 (V35), 5 (V40). V29 (26:41) bemängelt die ungeordnete Symbolliste. Kein Windfeld; Wind wird als Notiz eingetragen (V35 07:10). Nr. 1: B13–B15.
- **Belege:** V5 (00:43–01:49), V14 (01:26), V15 (00:07–00:31), V29 (26:24–30:09), V33 (08:37–09:00), V34 (01:30–01:49), V35 (06:30–07:10), V40 (01:25–01:40).

### B40: Nr. 2 – Wegpunkt-Detail
- **Zweck:** Infos und Aktionen zu einem Wegpunkt.
- **Inhalt von oben nach unten:** Name mit Zeitstempel; Reiter `"Overview"`, `"Wind Calendar"`, `"Land Info"`, `"Hunt U"` (Jagd-Anleitungen) (V15 00:31); Haken `"Hide on map"` (Auf Karte ausblenden); Koordinaten, `"Elevation"`; Löschen mit `"Are you sure you want to delete this waypoint?"` (V4 12:08–12:13); `"Edit"`, `"Share"`, `"Add to Folder"` (V34 02:18, 04:11; V40 02:16); Feld `"Shared With"` (V29 29:42); Fotos beim Hochwischen sichtbar (V34 04:39).
- **Weg dorthin:** 1 Tipp (Wegpunkt antippen).
- **Belege:** V4 (12:07–12:13), V15 (00:31), V29 (29:40–30:09), V34 (02:18, 04:00–04:39), V40 (02:15–02:16).

### B41: Nr. 2 – Wind am Wegpunkt und Radius
- **Zweck:** Prüfen, ob der Wind für einen Hochsitz passt.
- **Inhalt:** `"Waypoint Tools"` mit `"Wind Calendar"`, `"Wind Direction"` (`"See the current wind direction over this waypoint"`) und `"Waypoint Radius"` (`"Set a range radius around this waypoint by choosing a distance"`) (V33 09:09). Schalter `"Show Current Wind"` / `"Show Optimal Wind"`; Kreis mit 8 Himmelsrichtungen zum Anklicken der guten Windrichtungen; Symbol auf der Karte färbt sich grün (passt), gelb (grenzwertig), rot (schlecht) (V14 04:54–06:15). Windkalender: 7 Tage, je `"Sunrise"`, `"Midday"`, `"Sunset"` (V14 06:48). Radius in `"Yards"` oder `"Miles"` (V14 10:12).
- **Weg dorthin:** 2 Tipps (Wegpunkt, Reiter bzw. Werkzeug).
- **Unterschiede:** Nr. 1 speichert Wetter zum Erstellzeitpunkt am Punkt (B16), aber keine Windbewertung; Nr. 3 hat „HuntZone“/„ScentZone“ (B56).
- **Belege:** V4 (12:08), V14 (04:54–14:00), V15 (00:31), V33 (09:09), V40 (01:41).

### B42: Nr. 2 – Fläche zeichnen
- **Zweck:** Jagdgebiet oder Revier als Fläche markieren.
- **Inhalt:** `"Area Name"`; `"Area Type"` mit `"Free Draw"` (Freihand) oder `"Click to Draw"` (Klicken zum Zeichnen); `"Line Color"` / `"Area Color"`; Punkte auf der Karte; Live-Anzeige von Seitenlängen und Fläche (`"8.86 acres"`); `"Save"`; danach Fläche und Umfang (`"4068.91 ac"`, `"12.8 mi"`) (V29 25:03–25:40, V33 11:33–11:57, V14 44:35–45:00).
- **Weg dorthin:** 2 Tipps (Tools, Area Shape).
- **Unterschiede:** V29 (2019) bemängelt sehr dunkle Füllung und fehlendes Fadenkreuz (24:09, 25:42); V42 zeigt weiße, transparente Flächen (01:26). Nr. 1: B9.
- **Belege:** V4 (06:20–07:22), V14 (44:35–45:00), V29 (24:00–25:42), V33 (11:33–11:57), V42 (01:26).

### B43: Nr. 2 – Linie, Route und Distanz
- **Zweck:** Strecken messen und Wege planen.
- **Inhalt:** `"Line Distance"`: Startpunkt halten, ziehen, `"Total Length: 235 ft"`; Abbruch mit `"Are you sure you want to discard the changes to this line?"` und `"Discard"` (V38 01:19–01:50). Route: Menü `"Route"` mit `"Point Draw"` und `"Snap To"`, `"Route Name"`, `"Elevation Gain"`, `"Save"`/`"Cancel"` (V37 00:45–00:49); Web-Linie mit Höhenprofil (V33 10:34).
- **Knöpfe und Gesten:** Zwei Finger gleichzeitig auf die Karte legen zeigt sofort eine Messlinie (`"898.3 yd"`) (V35 04:43, V42 02:07).
- **Weg dorthin:** 2 Tipps (Tools, Line Distance) oder 0 (zwei Finger).
- **Belege:** V33 (10:34), V35 (04:27–05:29), V37 (00:45–00:49), V38 (01:17–01:50), V42 (02:04–02:07).

### B44: Nr. 2 – Kompass-Modus und Entfernungsmesser
- **Zweck:** Orientierung und Entfernung ohne Zusatzgerät.
- **Inhalt:** 1. Tipp auf Ortungsknopf: Karte zentriert; 2. Tipp: blauer Blickkegel dreht mit dem Handy (V40 04:24–04:31, V35 02:53); 3. Tipp: Entfernungsmarken entlang der Blickrichtung (V35 03:32); Visier-Knopf `"Rangefinder"`: rote Linie mit Distanz (`"31 yd"`), Messpunkt verschiebbar (V34 05:34–06:27, V35 03:56).
- **Weg dorthin:** 2–3 Tipps.
- **Belege:** V34 (05:34–06:27), V35 (02:39–04:26), V40 (04:24–04:35).

### B45: Nr. 2 – Meine Inhalte und Ordner
- **Zweck:** Viele Punkte ordnen und gezielt anzeigen.
- **Inhalt:** Zähler `"Folders (6)"`, `"Waypoints (1153 Waypoints)"`, `"Tracks (108 Tracks)"`, `"Lines"`, `"Areas"` (V34 03:24); `"+ Add Folder"` mit Fenster `"Add Folder"` und Hinweis `"Folder name must be 50 characters or less"` (V34 02:08–02:09); Auswahl `"Select Content"` mit `"Select All in Frame"` (Alle im Bildausschnitt) und `"+ Add to Folder"` (V34 02:22–02:30); im Ordner `"3 Items"`, Schalter `"hide folder on map"` und `"only show this folder on the map"` (V34 02:43–03:07); `"All Content"` → `"Show All"` (V34 03:25). Web: Auswahlwerkzeug, Haken, `"Add to Folder"` (V5 01:51–02:18); Ordnerliste (V4 02:44).
- **Weg dorthin:** 1 Tipp (Reiter „My Content“).
- **Belege:** V4 (02:44), V5 (01:50–02:29), V14 (04:35), V33 (10:34–11:57), V34 (02:05–03:36).

### B46: Nr. 2 – Teilen
- **Zweck:** Punkte oder Ordner an Mitjäger oder Familie senden.
- **Inhalt:** `"Share"` → `"Select Content"` → Hinweis `"View Only"` (Nur Ansicht) → `"Share Item"` → System-Teilen mit Link `"huntsmarter.app.link"` (V40 02:15–02:22). Ordner im Web: `"Share"` → Fenster `"Share Folder"` mit `"Copy"` (Link `"https://onxmaps.app.link/..."`) (V5 02:33–02:37).
- **Weg dorthin:** 3–4 Tipps (Wegpunkt, Share, Share, Share Item).
- **Unterschiede:** Live-Karte mit Freunden `"LiveMap Sharing"` nur erwähnt (V4 08:39). Nr. 1 teilt über Reviermitgliedschaft (B30/B31).
- **Belege:** V4 (08:39), V5 (02:21–02:44), V14 (03:17), V29 (30:09), V40 (02:15–02:22).

### B47: Nr. 2 – Offline-Karten: Liste
- **Zweck:** Gespeicherte Offline-Gebiete verwalten.
- **Inhalt:** Liste mit Namen (`"elk hunt 2024"`), Größe (`"3 MB"`) und Ladebalken in Prozent (V36 01:10–01:13); Schalter `"Only use offline maps"` (Nur Offline-Karten verwenden) (V37 00:14); Detail einer Karte im Web mit Fläche, Umfang, Datum, `"Note"`, `"Edit"`, `"Delete"` und Rückfrage `"Delete this map?"` (V4 01:14–01:42).
- **Weg dorthin:** 1 Tipp (Reiter „Offline Maps“, früher „Off-Grid“).
- **Belege:** V4 (01:12–01:42), V29 (20:36), V36 (00:08, 01:10), V37 (00:14), V40 (00:23).

### B48: Nr. 2 – Offline-Karten: neue Karte
- **Zweck:** Gebiet für die Jagd ohne Netz herunterladen.
- **Inhalt von oben nach unten (2024/2025):** roter Knopf `"+ New Map"` / `"+ New Offline Map"`; Rahmen auf der Karte; `"Choose Map Detail"` mit `"Low"`, `"Medium"`, `"High"` (Rahmengröße passt sich an: High 1,42 × 2,26 Meilen, Low 6,55 × 7,29 Meilen); `"Add Saved Map Details"` mit Vorschlag `"Map 06/14/24 10:29"`; `"Note"` (`"255 characters remaining"`); `"Estimated Download Size: 0.01 GB"`; `"You have 74.83 GB available on your device"`; grüner `"Save"` bzw. `"Next"`; bei Mobilfunk Hinweis `"You are online via your Cell Network. We recommend connecting to Wi-Fi..."` mit `"Download"` (V36 00:11–01:07, V37 00:09–00:14).
- **Weg dorthin:** 2 Tipps (Offline Maps, + New Map), dann Stufe, Name, Save (ca. 5–6).
- **Unterschiede:** Ältere Größenwahl: `"5 Miles Wide - High Resolution"`, `"10 Miles Wide - Med Resolution"`, `"100 Miles Wide - Low Resolution"` (V29, 2019) bzw. `"150 Miles Wide"` (V40, 2022); neueste Fassung (V36, V37) mit Low/Medium/High gilt. Nr. 1: Offline nur als Werbetext (`"Offline hunting district with personal entries"`, V20 00:07, V27 02:57); Nr. 3: Kachel `"OFFLINE MAPS"` (V27 19:41).
- **Belege:** V29 (20:36–21:25), V31 (01:55), V36 (00:08–01:14), V37 (00:09–00:51), V40 (00:23–01:01).

### B49: Nr. 2 – Tracker
- **Zweck:** Eigenen Weg aufzeichnen und zurückfinden.
- **Inhalt:** Fenster mit grünem `"Start"`, Werte `"Timer"`, `"Distance"`, `"Speed (mph)"`; blaue Punktspur; `"Stop"` → `"Add Track"` mit Speichern oder `"Delete"` (V40 02:42–03:00, V38 01:58).
- **Weg dorthin:** 1 Tipp (Reiter „Tracker“), Start = 2.
- **Unterschiede:** V29 (2019) bemängelt grobe Zickzack-Spur im Vergleich zu HuntStand (26:03–26:20).
- **Belege:** V29 (26:03–26:20), V35 (00:18–02:38), V38 (01:58), V40 (02:42–03:00).

### B50: Nr. 2 – Wetter-Panel
- **Zweck:** Jagdwetter am Standort.
- **Inhalt:** Wetterstation mit Entfernung (`"Powell Municipal Airport, 293.2 mi away"`); Temperatur und `"Feels like"`; Wind (`"6 mph Northwest"`); Luftdruck mit Tendenz (`"29.94 inHg Falling"`); `"Sunrise"`/`"Sunset"`; `"Moon Phases"` (`"98% Illumination, Waning Gibbous"`) (V40 03:55–04:03); Wildaktivitätskurve (V33 02:41); `"15 Day Forecast"`, `"Hourly Forecast"` (V29 05:20); `"Forecast"`, `"This Week"` mit Wind, `"Precip"` (V4 12:26–12:33).
- **Weg dorthin:** 1 Tipp (Wetter-Knopf).
- **Belege:** V4 (12:26–12:35), V15 (00:07), V29 (04:54–05:34), V33 (02:08–02:41), V40 (03:55–04:08), V42 (00:06).

### B51: Nr. 2 – Web: Orts-Info beim Klick
- **Zweck:** Infos zu einem beliebigen Kartenpunkt am PC.
- **Inhalt:** Linkes Panel mit Wetter (`"76° F"`, `"13 mph NW"`), Jagdzone (`"TX White-tailed Deer Hunt Zone"`), Knopf `"Add Waypoint"` (V5 00:45–00:47); Reiter `"Weather"` und `"Hunt Unit"` mit Abschussstatistik `"2021 Bull Harvest"` und Link `"2022 Hunting Regulations"` (V33 02:08–02:19).
- **Weg dorthin:** 1 Klick.
- **Belege:** V5 (00:43–00:47), V33 (02:08–02:31).

### B52: Nr. 2 – Web: Hunt Research Tools, Profil
- **Zweck:** Wohnsitz für Lizenz-Chancen eintragen (nur Elite, USA-spezifisch).
- **Inhalt:** Filterzeile (Wildart, Geschlecht, Staat, Jagdart, Waffe, `"Flexible"`); Liste der Jagdbezirke mit `"Draw Odds"`; Menü `"..."` mit `"My Profile"`, `"My Points"`, `"Guided Tour"`; Profil `"General"` mit `"Personal Information"`, `"Residency"` (`"Select a State"`, `"Save"`); gelbes Banner `"Showing results for nonresident draw odds. Update your residency"` (V41 00:15–00:58).
- **Weg dorthin:** 2 Klicks.
- **Belege:** V41 (00:01–00:58).

### B53: Nr. 3 – Dashboard
- **Zweck:** Kachel-Startseite statt Karte.
- **Inhalt von oben nach unten:** `"CURRENT HUNT AREA"` mit Dropdown; `"TOOLS"`: `"MAP EDITOR"`, `"HUNTZONE"`, `"WEATHER"`, `"SOLUNAR"`; `"MAPS"`: `"STREETS"`, `"SATELLITE"`; `"FEATURED"` (Videos); `"SOCIAL"`: `"FRIENDS"`, `"ACTIVITY"` (V27 00:20, 00:44).
- **Weg dorthin:** 0 Tipps.
- **Unterschiede:** Nr. 1 und Nr. 2 starten direkt auf der Karte.
- **Belege:** V27 (00:20, 00:44).

### B54: Nr. 3 – Kartenmodus mit Marker-Leiste
- **Zweck:** Abschüsse, Sichtungen, Kameras und Reservierungen setzen.
- **Inhalt:** Leiste unten `"OBJECTS"`, `"HARVESTS"`, `"SIGHTINGS"`, `"TRAILCAMS"`, `"RESERVE"` (V27 10:06). Sichtung: Tipp auf Karte `"Add Sighting here"`, Wildart (`"Deer, Buck"`), Standort `"MY LOCATION"` oder `"LAT, LON"`, `"ADD MARKER"` (V27 11:23). Abschuss: Ort markieren, Art `"Buck"`/`"Doe"`, weitere Symbole (Tauben, Kaninchen, Füchse, Kojoten), Notizen (V27 01:47–02:26).
- **Weg dorthin:** 1 Tipp (Reiter), dann ca. 3–4 Tipps bis gespeichert.
- **Unterschiede:** Europäische Arten wie Rothirsch fehlen (V27 02:20).
- **Belege:** V27 (01:47–02:26, 10:06, 11:23).

### B55: Nr. 3 – Grundstück übernehmen
- **Zweck:** Revier aus Katastergrenze statt Zeichnen.
- **Inhalt:** Werkzeug `"Property Info"`; weiße Katasterlinien; Grundstück antippen, farbig markiert mit Fläche (`"acreage"`); `"Save"`; alternativ Freihand-Werkzeug (V27 01:15, 12:21–13:04).
- **Weg dorthin:** ca. 3 Tipps.
- **Unterschiede:** Nur USA/Kanada (V27 12:21). Nr. 1 bietet Flurstücke für AT, CH, ES, FR (B9).
- **Belege:** V27 (01:15, 12:21–13:04).

### B56: Nr. 3 – Wetter, Wind und Ebenen
- **Zweck:** Jagdwetter, Duftausbreitung, Kartenvielfalt.
- **Inhalt:** Wetterwerte `"Wind speed"`, `"Wind gusts"`, `"Pressure"`, `"Visibility"`, `"Humidity"`, `"Cloud cover"` (V27 02:26); `"HuntZone"`/`"ScentZone"` zeigt Duftausbreitung je Stand (V27 07:31); Ebenen `"Satellite"`, `"Hybrid"`, `"Property Info"`, `"Public Lands"`, `"3D"`, `"Tree Cover"`, `"Outdoor"`, `"Quad Topo"`; Kachel `"OFFLINE MAPS"` (V27 19:41–19:44).
- **Weg dorthin:** 1 Tipp (Kachel).
- **Belege:** V27 (02:26, 07:31, 19:40–19:44).

---

## Wege

1. **Nr. 1 – Erststart bis Revier mit erstem Hochsitz (V1):** B1 Konto (1) → B2 Fragen und Einführung (5) → Standortfreigabe (1) → B3 Ortssuche, Bereich, `"Jagdrevier speichern"` (3) → `"Hochsitz hinzufügen"` (1) → B14 `"Setzen"` (1) → B13 Typ, `"Weiter"` (2) → B15 Name `"OK"`, `"Speichern"` (2). **Etwa 16 Tipps bis zum ersten Hochsitz;** mit genauer Grenze (B11 → B12) insgesamt 20–23 Tipps (V1).
2. **Nr. 1 – Revier zeichnen (V2, V24, V25):** B4 → `"+"` (1) → `"Revier erstellen"` (1) → B8 `"Los geht's"` (1), `"Überspringen"` (1) → B9 vier Eckpunkte (4), `"Fertig"` (1) → B10 Namensfeld, `"OK"` (2), `"Weiter"` (1). **Etwa 12 Tipps plus Tastatur** (V24); V2 zählt mit Tastatur etwa 22.
3. **Nr. 1 – Revier aus Flurstück (V17):** B4 → Lupe, Ort (2) → `"+"` (1) → `"Revier erstellen"` (1) → `"Landparzelle"` (1) → heranzoomen, Flurstück, `"Landparzelle"` (1) → `"Beenden"` (1) → `"Weiter"` (1) → `"Weiter"` (1). **Etwa 9 Tipps.**
4. **Nr. 1 – Einrichtung setzen:** iOS (V18): `"+"` → `"Einrichtung erstellen"` → `"Ansitz (0)"` → Tipp auf Karte → `"Weiter"` → Name, `"Ok"` → `"Weiter"`. **7 Tipps.** Spanische Werbung (V26): Leiste hoch → `"+ Crear punto de interés"` → Art → Karte → `"Confirmar"`. **4–5 Tipps.** PRO-Einrichtung (V3): **etwa 13 Tipps.**
5. **Nr. 1 – Abschuss eintragen (V21):** B4 → `"+"` (1) → Kachel (1) → B17 `"Place"` (1), `"Harvest"` (1), `"Continue"` (1) → B18 Art, Unterart (2), `"Continue"` (1) → B19 `"Save"` (1). **Mindestens 9 Tipps;** im Video mit Notiz, Todesursache, Gewicht, Alter und Hochsitz-Zuordnung etwa 25 Tipps.
6. **Nr. 1 – Sichtung eintragen (V22):** wie Weg 5 mit `"Sighting"`; zusätzlich Sichtbarkeits-Schalter; danach B20 Abzeichen. **Mindestens 9 Tipps.** Spanische Einseiten-Fassung (V26): Typ, Art, Anzahl, `"Guardar"` – **4 Tipps** nach Öffnen des Formulars.
7. **Nr. 1 – Mitjäger ins Revier holen (Web, V8 + V9):** Einladender: B27 → Karte → Menü → `"Wähle ein Revier"` → Revier → `"Reviermenü"` → Code kopieren (**6 Klicks**) und per Messenger senden. Eingeladener: B27 → Karten → `"Wähle ein Revier"` → `"REVIER BEITRETEN"` → Code → `"BEITRETEN"` → `"Weiter"` (**6 Klicks** plus Code).
8. **Nr. 2 – Hochsitz als Wegpunkt (V15, V40):** B32 → `"Tools"` (1) → `"Add Waypoint"` (1) → Karte unter Fadenkreuz schieben → `"More"`/Typ wählen (2) → Farbe (1) → `"Save"` (1). **6 Tipps** (V15); mit Namen etwa 8 (V40); per Langdruck einer weniger (V35).
9. **Nr. 2 – Offline-Karte laden (V36):** B32 → `"Offline Maps"` (1) → `"+ New Map"` (1) → Ausschnitt schieben, Detailstufe (1) → Name (1) → `"Save"` (1) → bei Mobilfunk `"Download"` (1). **5–6 Tipps.**
10. **Nr. 2 – Fläche zeichnen (V29, V33):** B32 → `"Tools"` (1) → `"Area Shape"` (1) → Zeichenart, Farbe (2) → Eckpunkte (4–5) → `"Save"` (1). **Etwa 9–10 Tipps.** Zum Vergleich Nr. 3 (V27): `"Property Info"` → Grundstück antippen → `"Save"` (**etwa 3 Tipps**, nur USA).

---

## Lücken

- **Nr. 1, Bezahlseite in der App:** nicht gezeigt. Nur Web-Profil mit widersprüchlichen Angaben (PRO 38,99 € in V7; „Goldmitgliedschaft ab 24,99 €“ in V19; „Aktiver Plan DE-25-150“ in V8), Abspann-Tafel zur Pro-Version (V18) und Schloss-Knopf `"Unlock More Features"` (V23). Laufzeit, Testzeit und Gratis-Grenze fehlen. MyFieldsports-Angaben (ca. 60 £/Jahr) nur mündlich (V27).
- **Nr. 1, Offline-Karten, Kartenebenen, Jagdzeiten, Wetter-Reiter, Einstellungen:** Knöpfe bzw. Reiter sichtbar, aber nie geöffnet (V2, V7, V17, V21, V25). Offline nur als Werbetext (V20, V27).
- **Nr. 1, Anmeldung und Passwort-Login:** nur Registrierung in V1; Login-Bildschirm fehlt.
- **Nr. 1, Fassungsstand:** Die Menüleiste ist in jedem Video anders; nur V21 (Januar 2024) ist datiert. Ob V22/V23 (4 Reiter) neuer oder älter sind, ist offen.
- **Nr. 1, Reihenfolge beim Einrichtung-Setzen:** iOS erst Typ, dann Ort (V18, V26); Android erst Ort, dann Typ (V1, V3). Ungeklärt, ob das heute je Plattform verschieden ist.
- **Nr. 2, Einstieg und Registrierung in der App:** nicht gezeigt; nur mündlich (V30, V31).
- **Nr. 2, In-App-Bezahlseite:** nur in der Fassung 2019 (V29); aktuelle Kaufseite in der App fehlt. Premium-Preis widersprüchlich (24,99 $ vs. 29,99 $ vs. ca. 10 $ je Staat).
- **Nr. 2, nie geöffnet:** `"Hunt Calendar"` (V15), `"Go Hunt"` (V14), `"HuntCentral"` (V35), `"Trail Cameras"` (V34, V37), Reiter `"Search"` (V36), `"Hunt U"` (V15).
- **Nr. 2, kein Abschuss- oder Sichtungsformular:** nur Wegpunkt-Symbole.
- **Nr. 3 HuntStand:** nur ein Vergleichsvideo von 2021 mit kurzen Einblendungen; Einstieg, Profil, Offline-Ablauf, Bezahlseite und Wegpunkt-Formular fehlen. Die vorgesehenen HuntStand-Videos 43–52 sind nicht ausgewertet.
- **Fehlende Auswertungen:** V10, V16 (onX-Nutzung) und V39 (onX-Kartenwerkzeuge) liegen nicht im Ordner.
- **Aussortierte Videos (Kurzbefund, nicht im Katalog):** V6 zeigt, wie Jäger mit Google Maps und My Maps kostenlos eine Revierkarte bauen (Punkte vor Ort sammeln, am PC Koordinaten einzeln übertragen; Hinweis, dass am Schreibtisch gesetzte Hochsitze im Wald oft 50 m daneben liegen, V6 03:02–08:28). V11 zeigt das Revierwelt-Webportal (Grenze aus mehreren Teilen „1. Grenzteil“, „2. Grenzteil“, etwa 78 Klicks). V12 zeigt eine Revierkarte in QGIS (etwa 55 Klicks für die Grenze, PDF-Export mit Legende, Nordpfeil, Maßstab). V13 zeigt die OÖ Jagd App mit Abschussformular als reiner Liste (`"Schalenwild"`/`"Raubwild"`, `"Wildart (erforderlich)"`, `"Alter (erforderlich)"`) und 30 Tagen Probezeit. Diese Videos sind für deutsche Erwartungen nützlich, gehören aber nicht zu Nr. 1–3.
- **Allgemein:** Alle Auswertungen sind maschinell; Zeitmarken, wörtliche Texte und Tipp-Zahlen vor Übernahme ins Soll stichprobenartig prüfen.
