# Nachprüfung Blattkunde (Sepalio) · Zweig claude/pflanzen-leitbild

## Lauf 1 · 22.12.2026 · Code ea2b3a689 · CI 50934408059 grün
Nachprüfer: frischer Unter-Agent, hat nicht gebaut. Tests: 18 von 18 grün (Job 157263545880, „App bauen (Blattkunde)“), keine UI-Tests vorhanden. Fotos: 18 Bilder docs/screenshots/Blattkunde-*.jpg (Stand f083b1661).
**Ergebnis: nicht bestanden → Lauf 2** (Handwerk 6,5; P3, P4, P7 teilweise).

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | – | 8 |
| menschlich statt KI | – | 7 |
| eigenständig | – | 7,5 |
| Klarheit | – | 7,5 |
| Handwerk | – | 6,5 |

### 1. Noten (vor dem Lesen der alten Noten festgelegt)
- **Leicht/modern 8:** `3-start`, `5-garten`: kühler Grund #F5F9F8, eine Frage, ein Knopf #127F5F, Haarlinien statt Karten. Bruch: `1-begruessung`, `1-haushalt`, `3-zustimmung`, `6-profil`, `7-bezahlseite` auf System-Grau #F3F2F7.
- **Menschlich 7:** Belegnummer „Nr. 0044“ und Herbarblätter (`5-herbar`) wirken gesammelt, nicht generiert. Schablone: `1-begruessung` (Verlaufs-Blatt + drei Häkchen), `3-zustimmung` (Schild im Kästchen, Symbole in runden Tönungen), `6-profil` (Abzeichen als Verlaufskreise).
- **Eigenständig 7,5:** Wochenstreifen mit Tropfen (`5-garten`) und Herbar-Nummern hat der Marktführer nicht (`mf-5-garten`: Kachelraster mit Etikett). Bezahl-, Zustimmungs- und Fragebogenseiten sind Hausstandard.
- **Klarheit 7,5:** `3-start` versteht man sofort. `5-garten`: jede Zeile hat einen Tropfen am heutigen Dienstag (= zuletzt gegossen, Garden.swift:26), Kopf sagt „Donnerstag: eine Pflanze gießen“, Fensterblatt „29. Dez.“ trägt trotzdem einen Tropfen. `4-doktor-ergebnis`: Fingerprobe steht doppelt (DemoPlant.json:63–64).
- **Handwerk 6,5:** `3-zustimmung`: Zeile „Mehr…“ halb unter dem Knopfblock. `6-profil`: Abzeichen-Namen unter der Menüleiste abgeschnitten. `4-doktor-ergebnis`: Hinweis bricht bei „Hat ein Kind oder Tier von der“ ab. `bezahlseite-groesste-schrift`: Untertitel ein Wort je Zeile, Preise nicht sichtbar.

### 2. Aufgaben P und D
| ID | Ergebnis | Beleg |
|---|---|---|
| P1 | bestanden | Raster immer unter der Warnung (Herbar.swift:288), Haushalt zuerst (Garden.swift:148), „unbekannt“-Zeile (:153–161), Filter `needsCaution` (GardenView.swift:25). `testHouseholdUnknownCountsAsCaution` grün; Hervorhebung des Felds nur im Code (Herbar.swift:333), kein Bild mit Haushalt. |
| P2 | teilweise | Sofort-Teil erfüllt: „Neu aufnehmen … zählt als neue Bestimmung“ in 8 Sprachen (lproj:124–125), Kern-Wunsch in APP.md. Knopf ruft weiter `scan.retake` (RootView.swift:56); zweiter Teil der Abnahme offen bis Kern-Umbau. |
| P3 | teilweise | „Gegossen“ setzt Datum + plant neu (StartView.swift:18–22, 111), Foto-Plätze weg. Abnahme verlangt UI-Test: keiner vorhanden; kein Bild mit fälliger Pflanze (`3-start`: „Heute muss nichts gegossen werden“). |
| P4 | teilweise | Nachfrage beim ersten Garten-Speichern (Garden.swift:105, PlantResultView.swift:232), überfällig → nächster Morgen + 2 Nachfragen (`testReminderDatesForOverdueAndToday`), Stepper plant neu (GardenView.swift:345), „seit n Tagen“ (`testOverdueLabel`). Fehlt: verweigert → Hinweis mit Einstellungen-Link (kein `openSettingsURL`; ProfileScreen.swift:36 stellt still auf aus); einmal abgelehnt wird nie wieder gefragt (Garden.swift:107). UI-Test fehlt. Zustellung am Gerät ungeprüft. |
| P5 | bestanden | Stempel aus `Reminders.promise()` (DoctorViews.swift:232–238), `4-doktor-ergebnis` zeigt „wenn Mitteilungen erlaubt“. Kontrollfoto + Vorher/Nachher mit Datum (:311–356), Löschen storniert recheck (ProfileScreen.swift:87). Kein Test; nur ein Kontrollfoto je Fall (überschreibt). Am Gerät ungeprüft. |
| P6 | teilweise | Kern-lproj in 8 Sprachen (je 265 Schlüssel), Neustart-Hinweis im Picker (L10n.swift:94–98, 8 Sprachen). Abnahme „Bezahlseite polnisch“: kein Bild, kein Test. |
| P7 | teilweise | Felder, CareEvent, Proxy-Feld (pflanzen.ts:27), Verlauf (GardenView.swift:304); `testMarkWateredAndFertilizedWritesCareLog` prüft nur JSON, keinen Neustart. **Düngetermin fehlt im Streifen** (GardenRow nur Gießen, GardenView.swift:161). Fehler: Pflanze ohne Düngebedarf zeigt „seit n Tagen fällig“ (`max(…,1)`, GardenView.swift:357–358). |
| P8 | bestanden | `LightMath.fits` + `testLightFitsPlant`, LightMeterView(target:) (GardenView.swift:273), Name/Standort (:277–296), `testNicknameIsDisplayName`. Simulator-Bild mit eigenem Name fehlt; Messung am Gerät ungeprüft. |
| D1 | teilweise | `5-herbar`, `3-start`: echtes Foto, Name, kursiv, „Nr.“. Klebestreifen fehlen („ohne Darstellung“, Herbar.swift:164), Foto nicht freigestellt. |
| D2 | bestanden | Kein Violett auf 18 Bildern; Hauptknopf #127F5F überall. Grund #F5F9F8 nur in den Reitern (siehe D9). |
| D3 | teilweise | `3-start`: eine Frage 30 pt, ein Knopf, eine Karte. Mittelknopf im Dock bleibt → zwei Kameraknöpfe (Kern-Wunsch 5b4df8e25, offen). |
| D4 | bestanden | `4-ergebnis`, `8-ergebnis-dunkel`: Foto, ein Hauptknopf, „Ins Herbar“ als Textlink, kein Berühren. |
| D5 | bestanden | `5-garten`: jeder Name einmal, Bild 52 pt, Satz oben. Tropfen 14 statt 16 pt (GardenView.swift:180). |
| D6 | bestanden | `4-doktor-ergebnis`: „2 Wochen nicht gießen“ (4 Wörter, `testDemoQuickFixIsShort`), „Weitere Ursachen (2)“, 5 Abhak-Schritte sichtbar. |

### 3. Neue Gestaltungsaufgaben (nach Wirkung)
**Blattkunde-D7 Gegossen ≠ fällig im Streifen** (`5-garten`) · Stört: derselbe Tropfen für „zuletzt gegossen“ und „fällig“; heute hat jede Zeile einen Tropfen. · Lösung: Garden.swift `week` liefert drei Zustände; gegossen = Punkt 6 pt #1687C9, fällig = Tropfen 16 pt #1687C9, Heute-Spalte mit Kapsel 16×120 pt #E3F3EC hinter allen Zeilen; Düngetag als Blatt 12 pt #127F5F (P7). · Abnahme: Fensterblatt „29. Dez.“ zeigt in dieser Woche keinen Tropfen; Kopf und Tropfen sagen dasselbe.
**Blattkunde-D8 Nichts abgeschnitten** (`3-zustimmung`, `6-profil`, `4-doktor-ergebnis`) · Lösung: Scroll-Inhalt unten Abstand = Höhe des Knopfblocks + 16 pt; Profil `contentMargins(.bottom, 110)`; Hinweistext im Fall über die Nachkontrolle. · Abnahme: keine halbe Zeile an Knopfblock oder Menüleiste.
**Blattkunde-D9 Ein Grund, kein Kästchen-Standard** (`1-begruessung`, `1-haushalt`, `3-zustimmung`, `6-profil`, `7-bezahlseite`) · Lösung: Grund überall #F5F9F8 (heute #F3F2F7); Zustimmung: Schild-Kachel und runde Symbol-Tönungen weg, drei Zeilen mit Haarlinie, Symbol 18 pt #127F5F frei. · Abnahme: gemessener Grund auf allen 18 Bildern #F5F9F8 ±2.
**Blattkunde-D10 Markenzeichen Herbarblatt zu Ende bauen** (`1-begruessung`, `5-herbar`, `6-profil`) · Lösung: zwei Klebestreifen 6×28 pt #E4ECE7 schräg (±8°) über den Fotoecken jedes Blatts; Begrüßung zeigt statt Verlaufs-Blatt ein Herbarblatt 200 pt (Monstera, „Nr. 0001“), Häkchen-Kreise weg; Abzeichen als Mini-Blätter 56 pt statt Verlaufskreise. · Abnahme: kein Farbverlauf auf `1` und `6`, Streifen auf jedem Blatt.
**Blattkunde-D11 Ergebnis-Kopf in einer Fläche** (`4-ergebnis`) · Stört: Warnfläche, drei Kästen und „Beispiel“ übereinander, der Name steht erst bei y≈665. · Lösung: Raster als Zeile in die Warnfläche #FFF6F4 (Trennlinie 1 pt #F3D9D3, Werte 15 pt), „Beispiel“ als Marke aufs Foto oben links, Foto 4:3 → 16:10. · Abnahme: „Fensterblatt“ oberhalb y=560 auf dem Bild.
**Blattkunde-D12 Größte Schrift** (`bezahlseite-groesste-schrift`) · Lösung: Untertitel linksbündig, `dynamicTypeSize(...accessibility2)`, Pläne direkt unter dem Titel. · Abnahme: mindestens ein Preis ohne Scrollen sichtbar.
