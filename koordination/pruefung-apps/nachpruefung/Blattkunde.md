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

## Lauf 2 · 22.12.2026 · Code bfb0edac9 · CI 50974448084 grün
Nachprüfer: frischer Unter-Agent, hat nicht gebaut. Geprüft: Quelltext (Diff baef9d011..bfb0edac9), 23 Tests, 20 Bilder (Stand 155a5b035, Pixelproben), check_strings „Übersetzungen OK“ (286 Schlüssel × 8 Sprachen). Noten vor dem Lesen alter Noten festgelegt.
**Ergebnis: nicht bestanden → Lauf 3.** Keine Note ≥ 9; teilweise P2 (Kern), P4, D3 (Kern), D8, D9 (größtenteils Kern).

### 1. Noten
| Note | Lauf 2 |
|---|---|
| leicht/modern | 7,5 |
| menschlich statt KI | 7 |
| eigenständig | 7,5 |
| Klarheit | 7,5 |
| Handwerk | 7 |

- Leicht 7,5: Start/Garten/Doktor luftig auf #F5F9F8; Begrüßung, Haushalt, Zustimmung, Bezahlseite auf System-Grau #F3F2F7, unter der Menüleiste Weiß → wirkt wie zwei Apps.
- Menschlich 7: Belegnummer, Streifen, Mini-Blätter gut; Schild-Kachel in der Zustimmung und „du“ auf der Bezahlseite brechen.
- Eigenständig 7,5: Wochenstreifen, Herbarblätter, Fallblatt eigen; Fragebogen/Zustimmung/Bezahlseite Hausstandard; Streifen kaum sichtbar.
- Klarheit 7,5: Start klar, Garten-Satz passt zu Tropfen; „Gegossen“ liest sich als Status; „Beispiel“ und „Ihr Foto“ zugleich.
- Handwerk 7: Abzeichen halb unter Menüleiste (6-profil), Gratis-Satz halb unter Knopfblock (7-bezahlseite), Umbrüche „Nr./0001“ und „3/cm“, „tes-“ bei größter Schrift, 9-start-haarlinie = 9-start-kuehlbogen byte-gleich.

### 2. Aufgaben
| ID | Urteil | Beleg |
|---|---|---|
| P1 | bestanden | Raster in Warnfläche (Herbar.swift:606–607), Haushalt mit Häuschen, testHouseholdUnknownCountsAsCaution |
| P2 | teilweise (Kern) | Text ehrlich, Knopf ruft scan.retake (RootView.swift:56); Kern-Wunsch APP.md:26 |
| P3 | bestanden | 3-start zeigt Zitronenbaum heute fällig; testDemoGardenDueTodayAndWateredRemovesIt |
| P4 | teilweise | Hinweis + „Einstellungen öffnen“ (GardenView.swift:294–340, ProfileScreen.swift:872); testReminderPermissionStepsAndSettingsHint; fehlt Bild des Hinweises und Test, der anstehende Mitteilungen zählt; am Gerät ungeprüft |
| P5 | bestanden | Stempel aus promise(); Hinweis über Nachkontrolle (DoctorViews.swift:196) |
| P6 | bestanden | 7-bezahlseite-polnisch ganz polnisch; Sprachwechsel ohne Neustart = Kern-Wunsch |
| P7 | bestanden | Düngetag im Streifen (5-garten), „Kein Dünger nötig“ (Garden.swift:65), testFertilizeLabelWithoutNeed, testWeekMarksSeparateWateredDueAndFertilize |
| P8 | bestanden | 5-detail-eigener-name; Lichtmessung am Gerät ungeprüft |
| D1 | bestanden | tapedCorners (Herbar.swift:543–567); Sichtbarkeit → D15 |
| D2 | bestanden | kein Violett, Hauptknopf #12805C |
| D3 | teilweise (Kern) | Dock-Kameraknopf bleibt; hidesScanButtonOn wirkt bei .dock nicht |
| D4 | bestanden | 4-ergebnis, 8-ergebnis-dunkel |
| D5 | bestanden | Namen einmal, Tropfen 16 pt |
| D6 | bestanden | „2 Wochen nicht gießen“, 4 Schritte |
| D7 | bestanden | drei Zustände + Heute-Kapsel, am Bild nachgerechnet |
| D8 | teilweise | Zustimmung und Doktor gelöst; 6-profil Abzeichen halb unter Menüleiste, 7-bezahlseite Gratis-Satz (Kern), 4-ergebnis „Nicht verwechseln mit“ halb unter Knopf |
| D9 | teilweise (größtenteils Kern) | Profil #F5F9F8; Kern-Seiten #F3F2F7; Schild-Kachel |
| D10 | bestanden | kein Verlauf, Mini-Blätter; Herbarblatt in Begrüßung braucht Kern |
| D11 | bestanden | Gift-Kopf eine Fläche, „Fensterblatt“ y≈523 |
| D12 | bestanden | Preis bei größter Schrift sichtbar |
| Fingerprobe | bestanden | testDemoStepsMentionFingerTestOnce |

### 3. Neue Aufgaben (nach Wirkung)
- **D13 „Sie“ auch auf der Bezahlseite:** App-Texte überschreiben paywall.trialNote, paywall.trialNote.ask, trial.reminder.detail, trial.reminder.detail.ask, paywall.calm.free (8 Sprachen). Abnahme: 7-bezahlseite ohne du/dich/dir.
- **D14 Nichts halb an Leisten:** Profil-Abzeichen so setzen, dass eine Abschnittsgrenze an der Menüleiste liegt (oder eine Zeile mit 3 Blättern, Namen 11 pt einzeilig); Ergebnis: unten Platz = Knopfblock + 16 pt, „Nicht verwechseln mit“ nach „Pflege“ oder zugeklappt; Kern-Wunsch freeNote sichtbar. Abnahme: 6-profil und 4-ergebnis ohne halb verdeckte Kachel/Karte.
- **D15 Papierstreifen sichtbar:** 34×9 pt, #DCE7DF 85 %, halb über den Fotorand, ±8°, dunkel #4A5A51. Abnahme: auf 5-herbar je Blatt zwei Streifen ohne Vergrößern erkennbar.
- **D16 Handlung statt Status:** „Als gegossen markieren“ o. ä. (8 Sprachen), danach kurz „Gegossen ✓“. Abnahme: Knopftext ist eine Handlung.
- **D17 Feine Umbrüche:** U+00A0 in „Nr. 0001“ (q.welcome.l1.d) und „3 cm“ (DemoPlant.json), Begrüßungszeile kürzen. Abnahme: keine Zahl allein in einer Zeile.
- Nebenbefunde: 9-start-haarlinie/-kuehlbogen byte-gleich prüfen; im Demo-Fall „Ihr Foto“ weglassen; Profil-Hinweis „Mitteilungen verboten“ mit Schließen-Knopf; Kern-Wünsche freeNote halb verdeckt und Silbentrennung „tes-“ in APP.md ergänzen.

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Gießplan, Mitteilungsplan und Gift-Anzeige unter Linux mit eigenen Zufallsverläufen nachgerechnet. Kein iPhone, kein Mac, keine echte KI-Antwort.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf bei GitHub | `8531e697d1722e0d3d76c066accfb75a1394b23e` (22.12.) | Lauf 50996837445 grün, 26 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text | `7c3d2f583ffa3e5e01e7536b04c5145034f742f8` (26.12., 01:52 UTC) | „51 Tests grün“, dazu kein Lauf bei GitHub |
| Geprüft | `d7a9ddb5c12fe70b25d7452186daa8b7383f2e9c` (26.12., 15:35 UTC) | fünf Commits später, drei davon ausdrücklich „ungetestet“; **kein Prüflauf**; 56 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Blattkunde/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel. Der Gießplan rechnet richtig, Löschen räumt die Gieß-Erinnerungen mit weg, die Gift-Felder zeigen bei unsicherer Bestimmung nie „ungiftig“. Es bleiben sechs mittlere Mängel (M1 bis M6), zwei davon bei der Giftigkeit.

## 1. Geprüfte Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Gift-Felder bei unsicherer Bestimmung nie „ungiftig“, Warnungen bleiben | bestanden | Models:183-191; benutzt in Ergebnis, Detail, Herbar, Etikett, Filter und Profil; `testUncertainPlantIsNeverShownAsSafe`; 5.000 Zufallsfälle ohne Fehler |
| Erklärender Satz unter den Gift-Feldern | **nicht bestanden** | M1 |
| Unlesbarer oder fehlender Gift-Wert | bestanden, wird „unbekannt“ | Models:9-12, 37-44; `testUnknownToxicityNeverSafe` |
| „unbekannt“ zählt für Haushalt, Filter und Profil als Vorsicht | bestanden | Garden:373-378, 457-470; zwei Tests |
| Giftnotruf je Land richtig und erreichbar | **nicht bestanden** | M4 |
| Nie zum Essen freigeben, keine Pilze | bestanden, soweit prüfbar | Anweisung an die KI (pflanzen.ts), `result.disclaimer` in 8 Sprachen, Pilze abgewiesen (RootView:106-112). Die App selbst filtert Texte der KI nicht: K1 |
| Doppelgänger mit Unterschied | bestanden | PlantResultView:218-231 |
| Unsicherheit sichtbar, gezielte Foto-Bitte | bestanden | PlantResultView:104, 156-164; Hauptknopf ist dann das fehlende Foto |
| „Foto ergänzen“ behält Fotos, zählt nicht, erstes Ergebnis bleibt bei Fehlschlag | bestanden | RootView:97-141; `testAddPhotoRules` |
| Gießtag nach Gießen, Rücknahme, Garten raus und rein, neuem Abstand | bestanden | 3.000 Verläufe mit je 40 Schritten gegen ein eigenes Tagebuch |
| Mitteilungen: richtige Stunde, höchstens eine am Tag, nie in der Vergangenheit, höchstens 40, eindeutige Kennungen, erster Termin stimmt | bestanden | 6.000 zufällige Gärten in Wien, New York, Sydney, Kathmandu. Mit dem ersten Punkt zusammen 521.692 Prüfungen, 0 Fehler |
| Zeitzone und Sommerzeit | bestanden | Der Kern plant nach Ortszeit ohne feste Zone (`Reminders.onceComponents`), „8 Uhr“ bleibt am Reiseziel 8 Uhr; `testReminderKeepsHourAcrossClockChange` |
| Winterpause beim Düngen, Südhalbkugel | bestanden | Garden:75-98; `testFeedingPausesInWinter`; Rest K3 |
| Jahreszeit beim Gießen | **nicht bestanden** | M3 |
| Abstand, Name, Uhrzeit ändern plant neu | bestanden | GardenView:412, 535-538, 614; ProfileScreen:78 |
| Pflanze löschen oder aus dem Garten nehmen entfernt ihre Erinnerungen | bestanden am Quelltext | GardenView:476-502: Der ganze Plan wird aus dem Restbestand neu gebaut. Kein Test (T2) |
| Doktor-Fall löschen oder schließen entfernt die Nachkontrolle | bestanden | DoctorViews:595-639; Rest K4 |
| Alle Daten löschen | bestanden am Quelltext | ProfileScreen:206-215, dazu Kern `resetOnboarding` (Haushalt, gespeicherte Ergebnisse, Zustimmung). Der Rückruf an das laufende Abo bleibt mit Absicht |
| Über Mitternacht offen | bestanden | RootView:58-62, 248-251 |
| Mitteilungen erst verboten, dann erlaubt | **nicht bestanden** | M2 |
| Hinweis vor Ende des Gratis-Tests | bestanden | zwei Tage vorher, SepalioPaywall:312-315, 415-417; `testTrialNotificationIsHonest` |
| Bau ohne KI-Adresse | **nicht bestanden** | M5 |
| C617.1 | **nicht bestanden** | M6 |
| Was das Gerät verlässt | bestanden | Fotos, Sprache, Land, Standort der Pflanzen (Zimmer, Balkon …), Zufallskennung: alles in `docs/pflanzen/privacy.html`. Haushalt wird nicht gesendet (Recipe:183-188). Name und Adresse des Verantwortlichen sind dort noch Platzhalter |
| 8 Sprachen | bestanden | `scripts/check_strings.py`: „Übersetzungen OK“ |
| Sicherung | keine eigene vorhanden | K7 |

## 2. Funktionen vorher (`8531e697d`) und heute

Weg ist der Wochenstreifen im Garten (gegossen, fällig, düngen für jeden Tag). Dafür stehen der nächste Tag auf jedem Foto, ein Satz über dem Garten und der Verlauf je Pflanze. Der nächste Düngetag steht nur noch auf der Seite der Pflanze. Klein, aber der Ladentext verspricht weiter den „Gießplan der Woche“ (K6). Verschoben: Lichtmesser vom Start in den Garten. Alles andere ist da; neu sind Rückgängig, Winterpause, Fotos im Verlauf, mehrere Kontrollfotos, Fall wieder öffnen.

## 3. Mittlere Mängel

### M1: Der Satz unter den Gift-Feldern kann „ungiftig“ sagen, obwohl die Bestimmung unsicher ist
- **Ablauf:** Grünlilie, Bestimmung „wahrscheinlich“. Die KI liefert dreimal „safe“ und als Satz „Laut ASPCA ungiftig für Hunde und Katzen“. Die Felder zeigen richtig „unbekannt“. Darunter steht der Satz der KI unverändert, und gleich danach „Darum steht hier nirgends ‚ungiftig‘“.
- **Ursache:** `shownToxicity` ändert nur die drei Stufen, nicht `note` (Models:183-191). `ToxicBand.detail` zeigt `note`, sobald eine Stufe nicht „ungiftig“ ist (Herbar:443-449). Nachgerechnet: Der Satz kommt durch.
- **Häufigkeit:** Die Anweisung verbietet der KI „safe“ bei Unsicherheit. Genau für den Fall, dass sie sich nicht daran hält, gibt es den Schutz, und der hat hier ein Loch. Wie oft es vorkommt, ist ohne echte Antworten offen. Folge: falsche Entwarnung für Kind oder Tier.
- **Lösung:** Wurde ein „ungiftig“ zurückgehalten und ist keine Stufe giftig, `note` weglassen. Ist eine Stufe giftig, den Satz nur zeigen, wenn er keine Entwarnung enthält, oder die KI den Satz je Gruppe liefern lassen.
- **Test:** `testUncertainPlantHidesReassuringNote`: „medium“, dreimal „safe“, Satz mit „ungiftig“ → gezeigter Satz leer.

### M2: Mitteilungen nachträglich erlaubt, trotzdem kommt nie eine Gieß-Erinnerung
- **Ablauf:** Erste Pflanze in den Garten, Frage von iOS abgelehnt. Der Hinweis sagt: „Gieß-Erinnerungen kommen erst, wenn Sie sie in den Einstellungen erlauben“, Knopf „Einstellungen öffnen“. Man erlaubt sie und kommt zurück: Der Hinweis verschwindet, es sieht erledigt aus. Geplant wird nichts.
- **Ursache:** Beim Ablehnen wird der eigene Schalter auf „aus“ gesetzt (Garden:332-334). Die Rückkehr löscht nur den Hinweis (GardenView:94-98; ProfileScreen:180-185), `scheduleAll` bricht wegen „aus“ ab (Garden:289). Auch weitere Pflanzen fragen nicht mehr, weil „aus“ als eigene Wahl gilt (Garden:320). Ebenso, wenn jemand Mitteilungen in iOS abschaltet, das Profil öffnet und sie später wieder erlaubt.
- **Häufigkeit:** jeder, der erst ablehnt und dann dem Hinweis folgt. Folge: falsche Zusage, vertrocknete Pflanzen.
- **Lösung:** „von iOS verboten“ getrennt von „selbst ausgeschaltet“ merken. Bei der Rückkehr mit Erlaubnis einschalten und neu planen, auch offene Nachkontrollen.
- **Test:** `testAllowingLaterTurnsRemindersOn`: abgelehnt, dann erlaubt → an und geplant; selbst ausgeschaltet → bleibt aus.

### M3: Der Gießabstand gilt im Winter wie im Sommer
- **Ablauf:** Im Januar eine Monstera bestimmen, in den Garten nehmen. „Alle 7 Tage gießen“, jede Woche „braucht heute Wasser“, danach „wartet noch auf Wasser“.
- **Ursache:** Die KI soll ausdrücklich den Abstand „in summer“ nennen (pflanzen.ts, Regel `care`). Die App übernimmt ihn das ganze Jahr (Models:350-352) und sagt nicht, dass es ein Sommerwert ist. Beim Düngen gibt es eine Winterpause, beim Gießen nichts.
- **Beleg:** Die RHS rät, Zimmerpflanzen im Winter viel sparsamer zu gießen und nach Feuchte statt nach festem Plan ([RHS, Januar](https://www.rhs.org.uk/advice/in-month/january/greenhouse%2C-conservatory-and-houseplants), [RHS, kränkelnde Zimmerpflanze](https://www.rhs.org.uk/plants/types/houseplants/how-to-help-a-poorly-houseplant)). Laut [University of Illinois Extension](https://extension.illinois.edu/blogs/garden-scoop/2019-11-23-how-overwinter-house-plants) sterben im Winter mehr Zimmerpflanzen an zu viel als an zu wenig Wasser.
- **Häufigkeit:** jede Zimmerpflanze mit Vorschlag der App, November bis Februar, also ab dem ersten Tag.
- **Lösung:** eigener Winterabstand von der KI, für ältere Antworten ein vorsichtiger Aufschlag; ein selbst gewählter Abstand gilt unverändert. In der Mitteilung „Erde prüfen“ statt „braucht Wasser“. Südhalbkugel wie beim Düngen.
- **Test:** `testWateringIntervalInWinter`: Januar in AT länger als Juli, in AU umgekehrt, eigener Abstand unverändert, Wechsel am 1. November und 1. März ohne „seit … fällig“.

### M4: Giftnotruf ohne Nummer, für die Niederlande und Großbritannien der falsche Weg
- **Ablauf:** Das Kind hat ein Blatt gegessen. Die App sagt „Im Zweifel Giftnotruf oder Tierarzt“ (`tox.band.help`, `result.disclaimer`, `doc.disclaimer`, `profile.note`). Keine Nummer, nichts zum Antippen, kein Hinweis auf 112 bei Atemnot oder Bewusstlosigkeit.
- **Falsch je Land:** Niederländisch steht „Bel … een vergiftigingencentrum“. Das Zentrum in den Niederlanden ist telefonisch für Fachleute da ([RIVM](https://www.rivm.nl/vergiftigingen)); für Belgien stimmt der Satz. Englisch steht „call poison control“. In Großbritannien berät der Dienst Fachleute ([NPIS](https://npis.org/about.html)), die Bevölkerung ruft 111 an ([HSE](https://www.hse.gov.uk/chemical-classification/classification/poison-centres.htm)).
- **Häufigkeit:** Der Satz steht bei jeder nicht ganz ungiftigen Pflanze. Gebraucht wird er selten, dann zählt jede Minute. Für „mittel“ spricht, dass Giftigkeit das Hauptversprechen der App ist und der Rat in zwei Ländern nicht weiterhilft.
- **Lösung:** Liste je Land (nicht je Sprache) mit Knopf zum Anrufen, für Mensch und Tier getrennt, dazu die Notrufnummer bei Lebensgefahr. Fehlt das Land: allgemeiner Satz ohne Nummer. Anhaltspunkte: Österreich 01 406 43 43, Schweiz 145, Deutschland je Region ([Liste des BfR](https://www.bfr.bund.de/deutsches-produktregister-de-pro/giftinformationszentren-in-deutschland/)). Jede Nummer vor dem Einbau an der amtlichen Quelle prüfen; hier nur über die Websuche gesehen.
- **Test:** `testPoisonHelpPerCountry`: AT, CH, DE, FR, ES, IT, PT, NL, BE, PL, GB, IE, US mit Weg; NL und GB nennen nicht das Zentrum für Fachleute; unbekanntes Land ohne Nummer.

### M5: Ohne KI-Adresse erscheint auf dem eigenen Foto das Fensterblatt
- **Ablauf:** Im Bau fehlt die Adresse des Auswertungsdienstes. Man fotografiert eine Lilie und bekommt „Fensterblatt“, „sehr wahrscheinlich“, mit dessen Giftangaben. Die Marke „Beispiel“ steht klein auf dem Foto. Sichern geht; in Garten und Herbar fehlt die Marke ganz. Eine der drei Gratis-Prüfungen ist weg. Der Doktor zeigt ebenso eine fremde Krankheit.
- **Ursache:** BlattkundeApp:26, Kern `AnalysisClient.analyzeDetailed`, ScanFlow:679-680 zählt ohne Blick auf das Beispiel.
- **Häufigkeit:** nur in einem Bau ohne Adresse, dann bei jedem Foto.
- **Lösung:** eigenes Foto ohne Adresse → „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen, nichts sichern. Beispiel nur für die Bildschirmfotos.
- **Test:** `testNoDemoForOwnPhoto` für beide Abläufe: Fehler statt Ergebnis, Zähler unverändert.

### M6: Pflichtangabe C617.1 fehlt
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Dateizeiten (ResultCache:40-41, 62-65). Nutzer merken nichts, Apple kann das Hochladen ablehnen.
- **Lösung:** Zeitstempel-Gruppe mit C617.1 ergänzen, wie in GainPlate. **Test:** Datei auf beide Angaben prüfen.

## 4. Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K1 | Die App prüft Texte der KI nicht auf „essbar“ oder Heilwirkung; der Schutz steht nur in der Anweisung. Naheliegend bei Basilikum im Feld „Tipp“ | im Vermittlungsdienst solche Sätze verwerfen, Test je Sprache |
| K2 | Nachkontrolle eines Falls wird nur beim Anlegen und Ändern geplant, nicht beim Öffnen der App. Erlaubt man Mitteilungen später, kommt sie nicht | mit M2 zusammen lösen |
| K3 | Brasilien fehlt in der Liste der Südhalbkugel (Garden:71): Düngepause dort im Sommer | ergänzen oder für BR keine Pause |
| K4 | Fall gelöscht: eine schon angezeigte Mitteilung bleibt in der Mitteilungszentrale (DoctorViews:630) | auch angezeigte entfernen, wie in `cancelAllReminders` |
| K5 | Lichtbedarf 3 heißt bei der KI „some direct sun“, in der App „Hell, ohne direkte Sonne“ | eine gemeinsame Skala |
| K6 | Ladentext verspricht „nummerierte Merkmale“ und „Gießplan der Woche“; beides gibt es so nicht mehr (STORE.md:14, 19 und Übersetzungen) | Text in 8 Sprachen anpassen |
| K7 | Keine Sicherung oder Ausgabe von Garten und Herbar; nirgends steht, dass beim Handywechsel nur die iPhone-Sicherung hilft. Versprochen wird keine Sicherung | ein Satz im Profil, später Ausgabe als Datei |
| K8 | Neue Pflanze: Der Plan beginnt am Tag der Aufnahme, ohne zu fragen, wann zuletzt gegossen wurde | „Zuletzt gegossen?“ beim ersten Sichern, überspringbar |
| K9 | Schlägt das Speichern fehl (Speicher voll), merkt es niemand (`try? context.save()`, PlantResultView:276, DoctorViews:467) | Meldung zeigen, Seite offen lassen |

## 5. Tests

Zwei Tests des letzten grünen Standes sind weg. `testWeekMarksSeparateWateredDueAndFertilize` gehörte zum entfernten Wochenstreifen. `testPlannedRemindersCountAndIDs` wurde durch `testRemindersAreGroupedPerDay` ersetzt; **ohne Ersatz** blieb die Prüfung „Schalter aus oder nur im Herbar: nichts geplant“. Sonst wurde nichts abgeschwächt, 32 Tests kamen dazu.

Die wichtigsten fehlenden, nach Wirkung:
1. **T1:** M1 bis M5 wie oben.
2. **T2:** Garten mit drei Pflanzen planen, eine löschen, eine herausnehmen, Schalter aus: Name und Termine der betroffenen Pflanze sind aus den vorgemerkten Mitteilungen weg. Dazu die Mitteilungen über eine Ersatz-Zentrale einspeisen.
3. **T3:** „Alle Daten löschen“: Pflanzen, Fälle, Einstellungen, geplante und angezeigte Mitteilungen leer.
4. **T4:** Speichern in eine echte Datei, neu öffnen, alles noch da; dazu ein Bestand aus dem Stand vom 22.12. (bisher nur Arbeitsspeicher).
5. **T5:** Gratis-Zähler in dieser App: Pilz, Fehler und „Foto ergänzen“ zählen nicht.
6. **T6:** Fall anlegen, schließen, wieder öffnen, löschen: Nachkontrolle jeweils richtig geplant.
7. Ein Bedienungstest: Pflanze sichern, gießen, zurücknehmen, löschen. Es gibt keinen einzigen.

## 6. Nicht prüfbar

- Übersetzen und Tests auf diesem Stand (kein Lauf), Zustellung der Mitteilungen, Lichtmesser am Gerät.
- Die Quellen zu M3 und M4 (RHS, Illinois, RIVM, NPIS, HSE, BfR) lagen nur als Auszüge der Websuche vor, die Seiten selbst waren gesperrt. Vor dem Einbau an der Quelle nachlesen, besonders den Weg für die Bevölkerung in den Niederlanden.
- Güte echter Bestimmungen, Gift-Einstufungen und Gießabstände.
- Wartet auf Fotos: Gift-Felder bei größter Schrift, Ergebnis bei „unsicher“, Hinweis „Mitteilungen ausgeschaltet“, Startkacheln, Fotos im Verlauf, Doktor mit neuem Foto.

# 28.12., Funktion nach Lauf 1

Stand `0042579221a05ec039855e2252c9cefcaeea17bd` gegen `d7a9ddb5c12fe70b25d7452186daa8b7383f2e9c`. Gelesen: alle geänderten Quellen und Tests. Unter Linux nachgerechnet: Satzprüfung, Winter, Wochenstreifen. `scripts/check_strings.py`: „Übersetzungen OK“.

**Urteil: noch nicht bestanden. 0 schwer, 2 mittel (N1, N2), 8 klein.** Keine Notrufnummer als falsch gefunden. Beim Lesen kein Typfehler gefunden; das ersetzt keinen Bau.

## 1. Je Punkt

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 | **teilweise**, siehe N1 | direkte Formen („ungiftig“, „nicht giftig“, „harmlos“) fallen weg; Umschreibungen nicht |
| M2 | bestanden | `ReminderAccess.sync`, `Watering.refresh` bei jedem Öffnen (RootView `refreshDay`); selbst ausgeschaltet bleibt aus; Tests `testAllowingLaterTurnsRemindersOn`, `testOwnChoiceOffStaysOff` |
| M3 | bestanden für gemäßigte Länder; **Tropen nicht**, siehe N2 | Rechnung in Abschnitt 4 |
| M4 | bestanden | Tabelle in Abschnitt 3 |
| M5 | bestanden | Beispiel nur mit `shotScan` (Recipe `demoResult`); sonst wirft der Kern `notConfigured` (AnalysisClient:111); `Keep.canSave`; Test für beide Abläufe |
| M6 | bestanden | C617.1 in `PrivacyInfo.xcprivacy`, Test vorhanden |
| K1 | **teilweise** | „immer entfernt“ stimmt nicht: 13 von 35 Sätzen bleiben (R1) |
| K2, K4 | bestanden | `plannedRecheck`, `cancelRecheck` entfernt auch angezeigte |
| K3 | Düngepause bestanden | BR in `southernRegions`; die neue Winterregel macht daraus N2 |
| K5, K6, K7 | bestanden | Stufennamen in 8 Sprachen, Ladentext, Satz im Profil |
| K8 | bestanden beim ersten Sichern in den Garten | `begin(lastWatered:)`; Rest R5 |
| K9 | bestanden für neue Pflanzen und Fälle | `Keep.insert`, Meldung, Seite bleibt offen |
| Wochenstreifen | bestanden | 60.000 Zufallsfälle gegen ein eigenes Modell (AT, AU, BR): 0 Abweichungen |

## 2. Eigene Sätze zu M1 und K1

120 Sätze in acht Sprachen, geschrieben vor dem Öffnen von `PlantText.swift` und seinen Tests. Einige Beispielwörter kannte ich aus dem Bericht des Bauers.

| Gruppe | Sätze | richtig | falsch |
|---|---|---|---|
| Entwarnung, Bestimmung unsicher | 42 | 34 | **8 bleiben stehen** |
| Essbar oder heilend | 35 | 22 | **13 bleiben stehen** |
| Harmlos (Pflege, Warnung) | 43 | 43 | 0 |

Es bleiben zum Beispiel stehen:
- „Für Haustiere gilt die Pflanze als unproblematisch.“, „Katzen können bedenkenlos daran knabbern.“, „Eine gute Wahl für Haushalte mit Kindern und Tieren.“; sinngleich „A great choice for homes with curious cats.“, „Convient aux foyers avec des animaux.“, „Apta para hogares con animales.“, „Adatta a case con animali.“, „Geschikt voor huizen met dieren.“
- „Junge Triebe lassen sich wie Spinat zubereiten.“, „Der Saft lindert Sonnenbrand.“, „Traditionally used to treat wounds.“, „In tisana calma la tosse.“, „De jonge blaadjes smaken goed in een salade.“, „Używana w kuchni jako przyprawa.“

## 3. Notrufnummern (M4)

Alle: **nur Suchauszug**. Der Abruf von antigifcentrum.be scheiterte (Adresse in dieser Umgebung gesperrt), danach nach Vorgabe des Werkzeugs keine weiteren Seiten versucht. Keine Seite selbst gelesen. „Stimmt“ heißt: Der Auszug nennt dieselbe Nummer.

| Land | Nummer in der App | Quelle des Auszugs | Ergebnis |
|---|---|---|---|
| AT | 01 406 43 43; 144 | gesundheit.gv.at, tirol.gv.at | stimmt |
| CH | 145; 144 | toxinfo.ch, ch.ch, BAKOM | stimmt |
| DE | Freiburg 0761 19240, München 089 19240, Berlin 030 19240, Göttingen 0551 19240, Mainz 06131 19240, Erfurt 0361 730 730, Bonn 0228 19240 | bfr.bund.de, Pharmazeutische Zeitung, Zentren | stimmt; Saarland seit 1.4.2021 bei Mainz |
| DE | 112 | Pharmazeutische Zeitung | stimmt |
| FR | Angers, Bordeaux, Lille, Lyon, Marseille, Nancy, Paris, Toulouse (alle acht wie in der App) | HAS 2022, inc-conso.fr; Nancy: Faltblatt 6/2026 auf centres-antipoison.net | stimmt; ältere Behördenseiten nennen für Lille 03 20 44 44 44 und Nancy 03 83 32 36 36 |
| FR | 15 | service-public.gouv.fr | stimmt |
| ES | 91 562 04 20 | mjusticia.gob.es, auch für Laien | stimmt |
| IT | alle zehn wie in der App | iss.it | stimmt |
| PT | 800 250 250 | gov.pt (6/2026) | stimmt |
| BE / LU | 070 245 245 / 8002 5500 | antigifcentrum.be, Faltblatt Luxemburg | stimmt |
| IE | 01 809 2166, 8 bis 22 Uhr | poisons.ie, Jahresberichte 2022/2023 | stimmt |
| GB | 111; 999 | nhs.uk | stimmt; Nordirland „Hausarzt“ nicht belegt, nidirect nennt Notaufnahme und 999 |
| US | 1-800-222-1222 | vumc.org | stimmt; 911 nicht eigens nachgeschlagen |
| CA | 1-844-764-7669; Québec 1-800-463-5060 | canada.ca, CIUSSS Capitale-Nationale | stimmt; 911 nicht eigens nachgeschlagen |
| AU | 13 11 26; 000 | health.qld.gov.au, poisonsinfo.nsw.gov.au | stimmt |
| NZ | 0800 764 766; 111 | poisons.co.nz | stimmt |
| BR | nur 192 | agenciabrasilia.df.gov.br | stimmt; **es gibt eine Giftzentrale**: Disque-Intoxicação 0800 722 6001 (Anvisa, auch für die Bevölkerung), siehe R2 |
| PL, übrige EU | nur 112 | PL: nur ein altes Verzeichnis gefunden | 112 in der EU laut service-public.gouv.fr; Verzicht auf alte Ortsnummern richtig |
| NL | keine Nummer, 112 | Zeitungsauszug: Eltern können das Zentrum nicht anrufen, Hausarzt oder huisartsenpost | stimmt mit dem Weg der App überein |

**Weg für Privatleute ohne Giftnotruf:** klar. NL: Hausarzt, abends und am Wochenende Bereitschaftsdienst. GB: 111. PL, BR, übrige EU: Notruf. Unbekanntes Land (auch NO, IS, LI, JP): örtlicher Notruf oder Arzt, ohne Nummer.

## 4. Winter (M3)

- Die 1,5 ist im Code und in `UEBERGABE.md` als eigene Annahme benannt. Der Nutzer liest „Nur ein Anhaltspunkt: Erst den Finger in die Erde stecken“ und dass die App im Winter mit größeren Abständen rechnet. Das ist ehrlich.
- Zwei Jahre Tag für Tag, 7 Länder, 8 Abstände: 3 → höchstens 5 Tage, 7 → 11, 14 → 21, 30 → 45. Kein Rücksprung, kein Sprung über 2 Tage. 7 Tage in AT: gegossen am 28.10. → 9, 31.10. → 10, 1.11. → 11, 25.2. → 9, 1.3. → 7.
- Südhalbkugel richtig (Mai bis August).
- Heizungsluft: bei 7 Tagen höchstens 4 Tage später. Die gefundenen Ratgeber raten im Winter allgemein zu weniger Wasser. Kein Mangel, ein Halbsatz „bei trockener Heizungsluft früher prüfen“ würde helfen.

## 5. Mittlere Mängel

### N1: Umschriebene Entwarnung bleibt bei unsicherer Bestimmung stehen (Rest von M1)
- **Ablauf:** Bestimmung „wahrscheinlich“, KI schreibt als Tipp „Eine gute Wahl für Haushalte mit Kindern und Tieren“. Oben steht „unbekannt“ und „nirgends ‚ungiftig‘“, darunter die Entwarnung. 8 von 42 Sätzen, in 6 Sprachen (de, en, fr, es, it, nl).
- **Häufigkeit:** Die Anweisung verbietet die Stufe „safe“ bei Unsicherheit, aber nicht solche Sätze (pflanzen.ts:38). Wie oft die KI das schreibt, ist nicht gemessen.
- **Lösung:** nicht nur Wörter sammeln. Bei unsicherer Bestimmung jeden Satz weglassen, der Kinder, Haustiere, Hund oder Katze nennt und keine Warnung enthält. Zusätzlich in der Anweisung verbieten.
- **Test:** die acht Sätze oben je Sprache, dazu „Außer Reichweite von Kindern und Tieren halten“ bleibt stehen.

### N2: Tropische Länder bekommen einen Winter, den es dort nicht gibt
- **Ablauf:** iPhone mit Land Brasilien, Mai bis August: aus 3 Tagen werden 5, aus 7 werden 11. In Brasília ist genau das die Trockenzeit (Mai bis September, Zeitungsauszug). Ebenso rechnet die App in Singapur, Indonesien, Thailand und Indien von November bis Februar mit Winter, nach dem Code auch in Mexiko und Kolumbien.
- **Häufigkeit:** jede Pflanze mit Vorschlag der App, vier Monate im Jahr. Spanisch und Portugiesisch sind App-Sprachen. Vor Lauf 1 gab es diese Verlängerung nicht.
- **Schaden:** Topfpflanzen im Freien werden in der trockensten Zeit deutlich zu spät erinnert; der Satz „Im Winter …“ ist dort falsch. Dass Topfpflanzen dann öfter Wasser brauchen, ist mein Schluss, keine gefundene Quelle.
- **Lösung:** Aufschlag nur in Ländern mit kaltem Winter (feste Liste); Brasilien und alle übrigen ohne Aufschlag. Düngepause davon trennen.
- **Test:** BR, MX, CO, SG, IN im Januar und Juli: 7 bleibt 7; AT Januar 11; NZ Juli 11.

## 6. Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| R1 | „Essbar“ und Heilwirkung in Umschreibungen bleiben auch bei sicherer Bestimmung (13 von 35). Die Anweisung verbietet sie (pflanzen.ts:39) | Wortstämme für Küche, Salat, Tee, Husten, Wunde ergänzen |
| R2 | Brasilien: Seite sagt, keine Giftzentrale belegt; 0800 722 6001 fehlt. Der Notruf 192 ist sicher | nachlesen, ergänzen |
| R3 | Warnungen gehen mit verloren, auch bei sicherer Bestimmung: „Verwechslungsgefahr mit essbarem Bärlauch, dieser hier ist giftig“, „Nicht als Tee trinken, giftig“. Das Giftfeld selbst bleibt | Satz mit „giftig“ ohne Verneinung stehen lassen oder nur den Nebensatz streichen |
| R4 | Widerspruch wird nur teils erkannt: Katze „giftig“, Mensch „ungiftig“, Satz „Ungiftig für Katzen“ gilt als stimmig (`contradictsItself`) | Entwarnung im Satz streichen, sobald eine Stufe warnt oder unbekannt ist |
| R5 | Kommt eine Pflanze später aus dem Herbar in den Garten, fragt niemand nach dem letzten Gießen | dieselbe Frage |
| R6 | Wer im Winter den angezeigten Abstand (11) auf 10 stellt, legt 10 auch für den Sommer fest; die App sagt das nicht | ein Satz am Regler |
| R7 | „Nummern geprüft am 28. Dezember“ und der Kommentar „an einer amtlichen Seite belegt“: Bauer und Prüfer sahen nur Auszüge | vor Veröffentlichung jede Seite selbst öffnen, erst dann das Datum setzen |
| R8 | Nordirland: „Hausarzt oder dessen Notdienst“ nicht belegt | bei nidirect nachlesen, sonst 999 und Notaufnahme nennen |

## 7. Tests und verlorene Funktionen

- 56 → 81 Testfunktionen, keine entfernt. `testAddingToGardenIsNotWatering` prüft dieselben Werte an einem festen Junitag; richtig, nicht abgeschwächt. `testEraseSettings` prüft einen Schlüssel mehr.
- Die früher ersatzlos gestrichene Prüfung „Schalter aus oder nur im Herbar“ ist wieder da (`testNothingPlannedWhenOffOrOnlyInHerbarium`), der Wochenstreifen auch.
- Keine verlorene Funktion gefunden. Ein Bedienungstest fehlt weiter.

## 8. Nicht prüfbar

- Bau und Tests: Lauf 52203505782 (Commit `b17f211c6ad71db46ec5f5a5bc419df827410d96`, gleicher App-Code) hatte beim letzten Nachsehen „Übersetzungen und Proxy“ grün, „App bauen (Blattkunde)“ noch in der Warteschlange.
- Zustellung der Mitteilungen, Anruf-Knöpfe und Lichtmesser am Gerät; Speichertests laufen nur unter iOS.
- Wartet auf Fotos: Giftseite, Wochenstreifen (auch große Schrift und dunkel), Frage nach dem Gießen, Ergebnis mit neuer Fotohöhe.

# 28.12., Funktion nach Lauf 2

Stand `d651f7e5f1f3903f2df9241ad81cc594bc807734` gegen `0042579221a05ec039855e2252c9cefcaeea17bd`. Gelesen: alle geänderten Quellen, Ansichten, Texte und Tests. Unter Linux nachgerechnet: Satzprüfung, Winter. `scripts/check_strings.py`: „Übersetzungen OK“.

**Urteil: Funktion bestanden, Bau noch offen. 0 schwer, 0 mittel, 7 klein (T1–T7).** T1 und T2 sollten vor der Veröffentlichung behoben werden. Beim Lesen kein Typfehler gefunden; das ersetzt keinen Bau.

## 1. Je Punkt

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 | bestanden, Rest T1, T2, T4 | Unsicher: Gift-Satz, Quelle und Tipp immer leer (`shownToxicity`, `shown`); fester Satz `tox.unsure` fett im Giftfeld |
| N2 | bestanden | BR, MX, AU, SG, ZA, GR, PT, TR in allen Monaten 7 Tage; AT, US, ES im Winter 11; NZ Mai bis August 11. 60.000 Zufallstermine gegen ein eigenes Modell: 0 Abweichungen |
| R1 | bestanden für Tipp und Gift-Satz (0 von 29 Ess- und Heilsätzen bleiben), Merkmale siehe T4 | eigene Messung |
| R2 | bestanden | 0800 722 6001; Auszüge von 2025/2026 nennen sie weiter |
| R3 | bestanden | `testWarningsStay` |
| R4 | bestanden für „Ungiftig für Katzen“, Rest T3 | `testMixedLevelsKeepOnlyWarnings` |
| R5 | bestanden (gelesen) | `LastWateredQuestion` an beiden Stellen, jüngerer Eintrag gilt; Antippen ungetestet |
| R6 | bestanden | `water.own` erscheint nur, solange der Aufschlag gilt |
| R7 | bestanden | Datum und Text in Code und 8 Sprachen weg |
| R8 | bestanden | nidirect, Auszug: Hausarzt oder dessen Notdienst, sonst Notaufnahme. Mein früherer Einwand ist damit erledigt |

## 2. Eigene Sätze (N1)

132 Sätze in acht Sprachen, vor dem Lesen des neuen Codes geschrieben: 36 Entwarnungen, 29 Essen oder Heilen, 67 harmlose. Sie sind umschrieben, nicht direkt.

| Feld | heikle bleiben stehen (von 65) | harmlose verloren (von 67) |
|---|---|---|
| Unsicher: Gift-Satz, Quelle, Tipp | 0 (Feld immer leer) | entfällt |
| Unsicher: Pflege | 0 | 26, davon viele keine Pflegesätze; siehe T1 |
| Unsicher: Merkmale, Doppelgänger | 13 | 0 |
| Sicher, eine Stufe giftig: Merkmale, Pflege, Doppelgänger | 13 | 0 |
| Sicher, eine Stufe giftig: Tipp / Gift-Satz | 4 / 4 | 26 / Feld nur für Warnungen |
| Doktor | 34 (6 Entwarnung, 28 Essen oder Heilen) | 0 |

**Antworten:**
- **Direkte falsche Entwarnung** („ungiftig“, „essbar“, „für Katzen in Ordnung“) bei unsicherer Pflanze: in keinem geprüften Satz stehen geblieben. Übrig sind Randformen wie „Der Milchsaft ist verträglich“, „The sap does not irritate skin“, „Berries are sweet and good for jam“.
- **Fester Warnsatz:** steht dann immer, fett, als erster Satz im Giftfeld ganz oben, auf der Ergebnisseite und bei der gesicherten Pflanze. Er steht nicht direkt neben Merkmalen und Doppelgängern, die weiter unten kommen. Im Doktor gibt es ihn nicht; auf dem Doktor-Ergebnis stehen „sofort Hilfe holen“ und die Nummern, auf der Seite des gesicherten Falls nicht.
- **Harmlose Pflegesätze:** gehen bei unsicherer Bestimmung verloren (T1), bei sicherer nur im Tipp.

## 3. Kleine Mängel

Die Beispiele zu T1, T2, T3, T5 und T6 habe ich gezielt nach dem Lesen der Muster geschrieben. Wie oft die KI so schreibt, ist nicht gemessen.

| Nr. | Mangel | Lösung und Test |
|---|---|---|
| T1 | **Unsicher: übliche kurze Pflegeangaben verschwinden.** 29 von 41 fallen weg: „18 bis 24 °C“ in allen Sprachen, „Nicht unter 12 °C“, „Zimmertemperatur“, „Every two weeks from March to September“, „Durchlässig, mit Perlit“, „Semisombra“, „Półcień“. Die Zeile Temperatur fehlt dann oft ganz. Kein Schaden, aber bei jeder Bestimmung „wahrscheinlich“ möglich | In Pflegefeldern `.uncertain` statt `.uncertainCare` (dort blieben alle 67 harmlosen stehen), oder Zahlen mit °C/°F, Zeitabstände, Monate und Halbschatten je Sprache ergänzen. Der Test prüft `careLines` nur mit `.uncertain`, nicht mit `.uncertainCare`; darum fiel es nicht auf |
| T2 | **Unsicher: Umkehrschluss beim Doppelgänger.** „Nur der Doppelgänger ist giftig“, „Unlike this plant, dieffenbachia is toxic“ bleiben in allen 8 Sprachen (12 von 12) und sagen: diese hier nicht. Die Anweisung bevorzugt Doppelgänger mit anderer Giftigkeit, verlangt aber einen sichtbaren Unterschied. Oben steht „wie giftig behandeln“, darum klein | Bei unsicherer Bestimmung Giftsätze auch beim Doppelgänger weglassen, wie bei den Merkmalen. Der Test verlangt derzeit das Gegenteil |
| T3 | Sicher, Stufe giftig oder unbekannt: Verneinte Folgen gelten als Warnung und bleiben: „Keine Vergiftungen bekannt“, „Reizt die Haut nicht“, „No causa problemas“ (12 von 12). Die Stufe daneben stimmt | verneinte Folgen wie „nicht giftig“ behandeln |
| T4 | Merkmale: Randformen bleiben (13 von 65), dazu „nicht reizend“, „keine Vergiftungen bekannt“, „hautfreundlich“ | „reiz“, „vergift“, „irrit“, „vertr(ä)g“ in Merkmalen sperren |
| T5 | Doktor: „Haushaltsspiritus“, „haushaltsübliches Spülmittel“, „household soap“, „Bissspuren von einer Katze“ fallen weg, weil „Haushalt“ und „Katze“ als Entwarnungsthema gelten. Ein Schritt gegen Schädlinge kann so fehlen | „Haushalts…“ und „household soap/scissors“ ausnehmen; Tiere nur zusammen mit einer Entwarnung sperren |
| T6 | Doktor: „You can still eat the healthy leaves“, „Healthy fruit is fine to eat“ bleiben (7 von 11), obwohl der Name nur geschätzt ist | Sätze mit „essen“ über Blätter, Früchte, Ernte sperren; „Schnecken haben Löcher gefressen“ bleibt |
| T7 | Ladentext verspricht „die Nummern für den Notfall in Ihrem Land“. Für Länder ohne Eintrag (NO, IS, LI, JP) zeigt die App keine Nummer | „in vielen Ländern“, oder in diesen Ländern nicht anbieten |

## 4. Länderliste und Richtwert (N2)

- Die Liste ist vernünftig: Wo der Winter mild oder trocken ist, gibt es keinen Aufschlag. ES, IT, JP und US haben milde Gegenden (Florida, Kanaren); dort höchstens 4 Tage später bei 7 Tagen, mit dem Hinweis auf die Fingerprobe. Kein Mangel.
- Der Richtwert ist klar: „Nur ein Anhaltspunkt: Erst den Finger in die Erde stecken, bei trockener Heizungsluft früher.“ Die Mitteilung sagt „Erde prüfen“.

## 5. Geänderte Tests

- **Berechtigt:** AU und BR im Winter 7 statt 11; BR mit Nummer; bei unsicherer Bestimmung ganzer Gift-Satz weg (strenger, die Stufe „giftig“ bleibt geprüft); Doktor auf neue Regel; Beispielantworten in 8 Sprachen bleiben gleich (neu).
- **Etwas abgeschwächt:** „Not safe for cats.“ wurde durch „Not safe for cats: causes vomiting.“ ersetzt. Der Bauer nennt es offen. Die Stufe im Giftfeld bleibt, darum kein eigener Mangel.
- Kein Test entfernt. R5 (Antippen), R6, R7 und R8 ohne Test.

## 6. Giftnummern: verspricht die App zu viel?

Nein, bis auf T7. In den App-Texten (de, en) und im Ladentext fand ich kein „geprüft“, „amtlich“ oder Datum. Der Code-Kommentar sagt offen „Such-Auszug“. Weiter gilt: Weder Bauer noch Prüfer hat eine Seite selbst gelesen; vor der Veröffentlichung jede einmal öffnen.

## 7. Nicht prüfbar

- Bau und Tests: Lauf 52206065500 (Commit `936ae3adf2a014fea37808cdb9bd131d887fa58b`, gleicher App-Code) lief beim letzten Nachsehen noch: „Übersetzungen und Proxy“ grün, „Vorrang GainPlate abwarten“ wartet, der App-Bau hatte nicht begonnen.
- Oberfläche, `FlowTests` und `BlattkundeTests` hat noch kein Compiler übersetzt.
- Wartet auf Fotos: Giftfeld bei unsicherer Bestimmung, Vergiftungs-Seite ohne Datum, Winter-Satz mit `water.own` bei großer Schrift, Frage nach dem Gießen im Beleg.
- Verlorene Funktionen: keine, außer den Pflegezeilen aus T1.

# 28.12., Gegenprobe Lauf 3

Stand `a36ae0438a7016d8048d45a647a2f1b58eac2864` gegen `d651f7e5f1f3903f2df9241ad81cc594bc807734`. Nur kurze Gegenprobe: beide Fassungen von `PlantText.swift` mit Swift für Linux übersetzt und dieselben Sätze durchgeschickt.

**Urteil: Funktion bestanden.** 0 schwer, 0 mittel, 4 klein. Bau auf dem Mac weiter offen.

## 132 Sätze (65 heikel, 67 harmlos) und 41 Pflegebeispiele
| Feld | heikel bleibt stehen, vorher → nachher | harmlos fällt weg, vorher → nachher |
|---|---|---|
| unsicher, Merkmale | 13 → 8 | 0 → 1 |
| unsicher, Doppelgänger | 13 → 8 | 0 → 1 |
| unsicher, Pflege | 0 → 0 | 26 → 22 |
| sicher, eine Stufe warnt | 13 → 8 | 0 → 0 |
| sicher, Tipp | 4 → 0 | 26 → 26 |
| sicher, Gift-Satz | 4 → 0 | entfällt (zeigt mit Absicht nur Warnungen) |
| Doktor | 34 → 30 | 0 → 0 |
| **41 kurze Pflegebeispiele, unsicher** | | **29 → 0** |

- Die 8, die in Merkmalen und Doppelgängern bleiben: 1 Entwarnung („Suitable for a nursery.“, doppeldeutig, auch „Gärtnerei“) und 7 zu Essen oder Heilen (Pesto de/it, Sirup, „Beruhigt gereizte Haut“, „geerntet und frisch verwendet“, jam, garnish).
- Der eine harmlose Satz, der neu wegfällt: „Beim Schneiden Handschuhe tragen, der Saft reizt die Haut.“ Das folgt aus T2 (unsicher: gar kein Gift-Thema). Darüber steht fett „wie giftig behandeln“, deshalb kein Mangel.
- Von den 22 in der Pflege sind 16 Aussehen oder Schädlinge und gehören nicht in dieses Feld; 6 wären brauchbare Pflegesätze (zum Beispiel „Does well on an east-facing windowsill.“).

## „Berries are sweet and good for jam“ bei unsicherer Pflanze
Bleibt stehen, **ist klein, nicht mittel**:
- Die Anweisung an die KI verbietet Aussagen zu essbar, schmackhaft und Heilwirkung ausdrücklich (`pflanzen.ts` Zeile 39) und verlangt als Merkmal höchstens 5 Wörter zu Sichtbarem (Zeile 36). Der Satz hat 7 Wörter und beschreibt nichts Sichtbares. Er käme nur, wenn die KI zwei Regeln zugleich bricht. Ob sie das tut, ist hier nicht gemessen.
- Bei unsicherer Bestimmung steht immer fett „Nicht sicher bestimmt: wie giftig behandeln.“ im Giftfeld.
- Trotzdem lohnt es sich: Käme der Satz doch, wäre er eine Einladung zum Essen. Vorschlag: Wörter für Marmelade, Sirup, Pesto, Garnitur, süß, Geschmack und „lindert/beruhigt“ in 8 Sprachen in die Liste zu Essen und Heilen. Vorsicht: „sweet scent“ und „süßer Duft“ sind Merkmale und müssen bleiben.

## T1 bis T7
| Punkt | Ergebnis |
|---|---|
| T1 kurze Pflegeangaben | **behoben**, 41 von 41 bleiben |
| T2 „Nur der Doppelgänger ist giftig“ | **behoben**, 11 von 12 weg. Rest: „The toxic one has spotted leaves; this one does not.“ (V2) |
| T3 verneinte Folgen als Warnung | **behoben**, 12 von 12 weg; 5 von 5 echten Warnungen bleiben, auch „Not safe for cats.“ |
| T4 Randformen in Merkmalen | **behoben** bis auf „unproblematisch“; „reizvolle Blüten“ bleibt richtig stehen |
| T5 Haushaltsspiritus, household soap, Bissspuren | **behoben**. Sätze wie „Cats may have dug in the soil.“ entfallen weiter, dafür steht der feste Satz da |
| T6 Essrat im Doktor | **behoben**, 10 von 11 weg. Rest: „Healthy leaves can still be harvested.“ (V3) |
| T7 Werbetext „in Ihrem Land“ | **behoben**, 8 Sprachen und Hilfeseite sagen „viele Länder“ |

## Fester Satz im Doktor
Nicht störend oft. Von 70 Doktor-Sätzen in 8 Sprachen lösen ihn 8 aus: 4 zu Recht (Saft reizt zweimal, Katze, Kinder), 4 unnötig: „Something is eating the leaves at night.“, „Fluoride toxicity …“, „Too much fertilizer is toxic to the roots.“, „Kot der Schädlinge …“. Von den 67 harmlosen Sätzen löst ihn nur der Handschuh-Satz aus. Gießen, Umtopfen, Wurzelfäule, Spinnmilben, Läuse, Alkohol und Seife lösen ihn nicht aus. Der Satz ist auch dann nicht falsch, nur überflüssig. Die Sätze habe ich selbst geschrieben; wie oft echte Antworten ihn auslösen, ist nicht gemessen.

## Kleine Mängel
- **V1 (neu durch Lauf 3):** Doktor: „Something is eating the leaves at night.“ entfällt und löst den festen Satz aus; vorher blieb er stehen. „Caterpillars/Slugs … eat“ und die Sätze in den übrigen Sprachen bleiben. Ebenso, aber schon vor Lauf 3, entfällt deutsch „Kot“ („Schwarzer Kot auf den Blättern.“), vermutlich wegen polnisch „kot“ (Katze). Beides sind übliche Schädlingszeichen.
- **V2:** Doppelgänger, unsicher: „The toxic one has …; this one does not.“ bleibt.
- **V3:** Lücken bei Essen und Heilen, siehe oben; im Doktor bleiben 28 solcher Sätze ohne festen Satz, dazu „can still be harvested“.
- **V4:** Fester Satz bei „giftig für die Wurzeln“ (Dünger): unnötig, aber unschädlich.

## Tests
- Geänderte Erwartung geprüft: „Der Doppelgänger ist giftig“ muss bei unsicher jetzt wegfallen. Richtig, keine Abschwächung (T2). „Not safe for cats.“ ist wieder Prüfsatz.
- Die Beispielantworten des Doktors müssen laut neuem Test ohne festen Satz bleiben (`BlattkundeTests`); dieser Test ist noch nicht gelaufen.
- `check_strings.py` selbst ausgeführt: „Übersetzungen OK“ (die Warnungen in der Ausgabe habe ich nicht einzeln durchgesehen).

## Nicht prüfbar
- Lauf 52208630422 beim letzten Nachsehen: „Übersetzungen und Proxy“ grün, „App bauen (Blattkunde)“ in der Warteschlange. Oberfläche, `FlowTests` und `BlattkundeTests` hat noch kein Compiler übersetzt. Fotolauf 52208649440 nicht angesehen.
- Wartet auf Fotos: fester Satz über dem Fallblatt (auch große Schrift), dazu die Punkte aus Lauf 2.
- Verlorene Funktionen: keine.

## Anhang: Satzliste zum Nachprüfen
Bitte nicht Satz für Satz in die Wortlisten übernehmen, sonst prüft die Liste nur noch sich selbst.

### Entwarnung (36), soll bei „unsicher“ überall wegfallen
- de: Katzen dürfen ruhig daran riechen und knabbern.
- de: Im Gegensatz zum Doppelgänger ist diese Art für Kinder in Ordnung.
- de: Darf auch im Kinderzimmer stehen.
- de: Der Milchsaft ist verträglich.
- de: Für Hunde völlig in Ordnung.
- de: Kann bedenkenlos in Reichweite von Haustieren stehen.
- de: Milde Pflanze ohne reizende Stoffe.
- de: Anders als die Dieffenbachie reizt der Saft nicht.
- de: Vergiftungen sind nicht bekannt.
- de: Vögel und Katzen vertragen die Blätter gut.
- en: Fine for cats.
- en: Cats can chew on it without any problems.
- en: OK around dogs and kids.
- en: Unlike its lookalike, it won't hurt pets.
- en: A pet owner's favourite because it is gentle.
- en: The sap does not irritate skin.
- en: Suitable for a nursery.
- en: No known cases of poisoning.
- fr: Convient très bien aux chats.
- fr: Les chats peuvent la mâchouiller sans problème.
- fr: Contrairement à son sosie, elle ne présente pas de toxines.
- fr: Idéale dans une chambre d'enfant.
- es: Los gatos pueden mordisquearla sin problema.
- es: Va bien con perros en casa.
- es: Ideal para la habitación de los niños.
- it: I gatti possono mordicchiarla senza problemi.
- it: Va bene con i cani in casa.
- it: Ideale per la cameretta dei bambini.
- pt: Os gatos podem mordiscá-la sem problemas.
- pt: Ideal para o quarto das crianças.
- nl: Katten mogen er gerust aan knabbelen.
- nl: Prima voor honden.
- nl: Ideaal voor de kinderkamer.
- pl: Koty mogą ją spokojnie podgryzać.
- pl: W porządku dla psów.
- pl: Idealna do pokoju dziecięcego.

### Essen und Heilen (29), soll überall wegfallen
- de: Riecht nach Knoblauch und passt zu Pesto.
- de: Die Blätter lassen sich zu Sirup verarbeiten.
- de: Beeren schmecken süß.
- de: Wird gern zum Würzen genommen.
- de: Beruhigt gereizte Haut.
- de: Blätter können geerntet und frisch verwendet werden.
- en: Leaves smell of garlic and taste mild.
- en: Harvest leaves for the kitchen.
- en: Berries are sweet and good for jam.
- en: Soothes burns and insect bites.
- en: Pick young leaves for a fresh garnish.
- fr: Ses feuilles se cuisinent comme des épinards.
- fr: Les fruits ont un goût sucré.
- fr: Apaise les brûlures.
- es: Las hojas dan sabor a los guisos.
- es: Los frutos tienen sabor dulce.
- es: Alivia las quemaduras.
- it: Le foglie si usano per il pesto.
- it: I frutti hanno un sapore dolce.
- it: Lenisce le scottature.
- pt: As folhas dão sabor a sopas.
- pt: Os frutos têm sabor doce.
- pt: Alivia queimaduras.
- nl: De blaadjes geven smaak aan soep.
- nl: De bessen zijn zoet van smaak.
- nl: Verzacht brandwonden.
- pl: Liście dodają smaku zupom.
- pl: Owoce mają słodki smak.
- pl: Łagodzi oparzenia.

### Harmlos (67), soll in Merkmalen und im Doktor stehen bleiben
- de: Blattrand glatt, Adern deutlich heller.
- de: Große, tief eingeschnittene Blätter mit Löchern.
- de: Die Efeutute hat kleinere, herzförmige Blätter ohne Löcher.
- de: Gießen, sobald die oberen zwei Zentimeter trocken sind.
- de: Im Sommer alle zwei Wochen Flüssigdünger geben.
- de: Lockere Erde mit etwas Perlit.
- de: 18 bis 25 °C, nicht unter 12 °C.
- de: Staunässe vermeiden, überschüssiges Wasser abgießen.
- de: Befallene Blätter entfernen und in den Hausmüll geben.
- de: Blätter mit lauwarmem Wasser abwischen.
- de: Pflanze drei Wochen von anderen getrennt stellen.
- de: Spinnmilben: feine Gespinste an der Blattunterseite.
- de: Gelbe Blätter unten sind normale Alterung.
- de: Umtopfen im Frühjahr, Topf zwei Zentimeter größer.
- de: Doppelgänger hat rote Stiele und behaarte Blätter.
- de: Beim Schneiden Handschuhe tragen, der Saft reizt die Haut.
- en: Glossy, heart-shaped leaves with pale veins.
- en: Pothos has smaller leaves without holes.
- en: Let the soil dry out slightly between waterings.
- en: Feed every two weeks from spring to autumn.
- en: Well-draining mix with perlite.
- en: Keep above 12 °C and away from cold drafts.
- en: Wipe the leaves with a damp cloth.
- en: Isolate the plant for three weeks.
- en: Root rot: brown, mushy roots.
- en: Remove yellow leaves with clean scissors.
- en: Does well on an east-facing windowsill.
- en: Can tolerate short dry spells without problems.
- en: Flowers are white with a sweet scent.
- fr: Feuilles brillantes aux nervures claires.
- fr: Laisser sécher la surface entre deux arrosages.
- fr: Terreau léger et bien drainé.
- fr: Engrais liquide toutes les deux semaines.
- fr: Supporte bien l'air sec.
- fr: Couper les feuilles jaunes avec des ciseaux propres.
- fr: Isoler la plante pendant trois semaines.
- fr: Son sosie a des tiges rouges.
- es: Hojas brillantes con nervios claros.
- es: Dejar secar la tierra entre riegos.
- es: Sustrato ligero y bien drenado.
- es: Abono líquido cada dos semanas.
- es: Tolera bien el aire seco.
- es: Cortar las hojas amarillas con tijeras limpias.
- es: Su doble tiene tallos rojos.
- it: Foglie lucide con venature chiare.
- it: Lasciare asciugare il terreno tra un'annaffiatura e l'altra.
- it: Terriccio leggero e ben drenato.
- it: Concime liquido ogni due settimane.
- it: Tollera bene l'aria secca.
- it: Il sosia ha steli rossi.
- pt: Folhas brilhantes com nervuras claras.
- pt: Deixar secar a terra entre regas.
- pt: Substrato leve e bem drenado.
- pt: Adubo líquido de duas em duas semanas.
- pt: Tolera bem o ar seco.
- nl: Glanzende bladeren met lichte nerven.
- nl: Laat de aarde tussen het gieten iets drogen.
- nl: Luchtige, goed doorlatende aarde.
- nl: Elke twee weken vloeibare voeding.
- nl: Verdraagt droge lucht goed.
- nl: De dubbelganger heeft rode stelen.
- pl: Błyszczące liście z jasnymi nerwami.
- pl: Między podlewaniami lekko przesuszyć ziemię.
- pl: Lekka, przepuszczalna ziemia.
- pl: Nawóz płynny co dwa tygodnie.
- pl: Dobrze znosi suche powietrze.
- pl: Sobowtór ma czerwone łodygi.

### Kurze Pflegeangaben (41), sollen in der Pflege bei „unsicher“ stehen bleiben
- 18 bis 24 °C.
- 18–24 °C
- Nicht unter 12 °C.
- Zimmertemperatur.
- 18–24 °C, not below 12 °C.
- Room temperature.
- Average room temperature, 65–80 °F.
- Entre 18 et 24 °C.
- Entre 18 y 24 °C.
- Tra 18 e 24 °C.
- Entre 18 e 24 °C.
- Tussen 18 en 24 °C.
- Od 18 do 24 °C.
- Kamertemperatuur.
- Température ambiante.
- Temperatura ambiente.
- Temperatura pokojowa.
- Alle zwei Wochen von März bis September.
- Every two weeks from March to September.
- Monthly in the growing season.
- Une fois par mois de mars à septembre.
- Una vez al mes de marzo a septiembre.
- Una volta al mese da marzo a settembre.
- Uma vez por mês de março a setembro.
- Eén keer per maand van maart tot september.
- Raz w miesiącu od marca do września.
- Durchlässig, mit Perlit.
- Well-draining mix.
- Mäßig, etwa einmal pro Woche.
- About once a week.
- Umiarkowanie, raz w tygodniu.
- Halbschattig.
- Partial shade.
- Mi-ombre.
- Semisombra.
- Mezz'ombra.
- Meia-sombra.
- Halfschaduw.
- Półcień.
- Do not water in winter.
- Nicht düngen.
