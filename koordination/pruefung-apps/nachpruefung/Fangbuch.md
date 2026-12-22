# Nachprüfung Fangbuch (Finmetra) · Zweig claude/fangbuch-leitbild

## Lauf 1 · 22.12.2026 · Code 8d8c236cc · CI 51001827821 grün (83 Tests) · nur Funktion, neue Bilder fehlen → keine Noten
**Ergebnis: nicht bestanden → Lauf 2.**

# Fangbuch (Finmetra), Nachprüfung Funktion, Lauf 1
Stand 8d8c236cc, CI-Lauf 51001827821, Job 157457367326: 83 Tests, 0 Fehler, TEST SUCCEEDED. Das Protokoll zeigt nur die letzten 120 Zeilen, `LeitbildTests` (25) stehen darin vollständig. `scripts/check_strings.py`: Übersetzungen OK (8 Sprachen). Neue Bilder: keine (Fotolauf 51002048289 abgebrochen, 51039243030 wartet). Alle Tests prüfen Rechenlogik und Speicher; keine Ansicht wird bedient.

| ID | Urteil | Beleg |
|---|---|---|
| P1 | **durchgefallen** | Die genannten Einzelfälle stimmen (testUnlistedSpeciesIsNeverGreen, testBelowEveryMinimumIsUndersized, testHesseCarpIsWildFormOnly, testStoredGreenIsCorrectedAtStart). Trotzdem Grün ohne Messung: „Messwert eintragen“ füllt die KI-Schätzung oder erfundene 30 cm vor und wertet sie sofort als gemessen (P9). Bodensee fehlt ganz (P10). |
| P2 | teilweise | Ohne Foto wird keine Länge erfunden (testManualEntryNeverInventsALength), Ort und Notiz bleiben (testPlaceSurvivesWithoutWeather). Fehlermeldung beim Speichern, Mediathek-Bild und Auswahl des Bundeslands nur im Quelltext (ManualEntryView.swift). |
| P3 | bestanden | testBackupSurvivesNewPhoneAndRestart: Datei, leeres Fangbuch auf der Platte, Neustart, Bild/Ort/Notiz gleich, zweites Einlesen 0 neu. testForeignFileIsRefused, testTableExport, testYearsForTheCatchList. Nicht getestet: alte Fänge ohne Kennung, halb beschädigte Datei (laut Quelltext wird sie ganz abgelehnt, nichts geändert). Apples Dateifenster: am Gerät ungeprüft. |
| P4 | bestanden | testSharingNamesNoWaterByDefault, testStoredPhotoHasNoLocation (Vorlage mit GPS, Ergebnis ohne). Fangliste und Tabelle nennen Gewässer, das steht dabei. |
| P5 | teilweise | testRemindersArePlannedAndCounted, testReminderSwitchGoesBackWhenNothingIsPlanned mit Ersatz-Zugang. Termine werden über das Ablaufdatum der Tabelle hinaus geplant (P11). Echte Mitteilung: am Gerät ungeprüft. |
| P6 | bestanden | testBestTimeOnlyFromFiveCatches. Rest: Die Vorlese-Beschreibung des 24-Stunden-Bilds nennt schon unter 5 Fängen ein bestes Fenster (BiteView.swift, `BiteClock.accessibilityText`). |
| P7 | nicht gebaut | braucht den Inhaber, wie vereinbart |
| P8 | teilweise | testSamplePricesMatchDecision, testLanguageChoiceReachesCorePages. testDeleteAllClearsEverythingItNames prüft nur Einstellungen, nicht Fänge, Bilder oder Erinnerungen (P14). Antworten, Zwischenspeicher und Zustimmung löscht der Kern (CoreServices.swift:202). Datenschutzseite passt zum Quelltext; Verantwortlicher ist noch Platzhalter (Inhaber). |
| D1 | teilweise, Bild fehlt | Nur noch der runde Knopf, 32 pt Abstand (WaterView.swift) |
| D2 | teilweise, Bild fehlt | MeasureTape.swift: 72 pt, volle Breite, Kerbe; testMeasureTape |
| D3 | teilweise, Bild fehlt | Köder unter der Art, „zurück“ als Wort, 24 pt; testCatchRowSubline |
| D4 | teilweise, Bild fehlt | FangStyle.swift `fangTopBar`, deckend bis unter die Uhr |
| D5 | teilweise, Bild fehlt | SeasonPlanView.swift, Streifen statt Karten; testPlanPromisesTableOnlyWhereThereIsOne |

Ampel, geprüft und in Ordnung: nicht gelistete Art, Schätzung nie Grün, unbestätigte Art nie Grün, Gebietsregeln (Aal Bayern/NRW, Äsche NRW), Vereinsregel nur strenger, abgelaufene Tabelle gibt keine Auskunft (testExpiredTableGivesNoAnswer), alte Fänge werden beim Start neu gerechnet. KI-Bestimmung: KI ungeprüft.

## Neue Aufgaben

**P9 Nachmessen erfindet keinen Messwert (Sperrfehler)**
Problem: `prepare()` in CatchResultView.swift setzt `measuredLength` auf die KI-Schätzung, ohne Bezug auf 30 cm. Ein Tipp auf „Nachmessen“ oder „Messwert eintragen“ macht daraus sofort `.measured`. Beispiel Bayern, 1. Juli, Regenbogenforelle, Art bestätigt, kein Maßband im Bild: ein Tipp ergibt „30 cm gemessen“, Grün, „Entnommen“ vorgewählt. Gespeichert gilt das als Messwert und kann Rekord werden.
Änderung: Startwert 0, Feld leer, Schätzung nur als Hinweis daneben; ohne Eingabe bleibt es bei Schätzung/unbekannt. Im Detail (CatchDetailView.swift, `lengthBinding`) bei unbekannter Länge nicht bei 30 beginnen, sondern `LengthEntry` leer zeigen.
Abnahme: Test: Nachmessen an ohne Eingabe ergibt nie `.legal` und speichert `measured == false`, mit und ohne Schätzung. Inhaber: nein.

**P10 Bodensee und Küste ausnehmen**
Problem: Für den Bodensee gelten eigene Verordnungen (Bayern BoFiV, Baden-Württemberg Bodenseefischereiverordnung mit eigenen Schonzeiten und Maßen). Die App kennt das Wort Bodensee nicht. Felchen ab 31 cm im Juli in BW oder Bayern: Grün, obwohl laut Presse am Obersee seit 1.1.2024 bis 31.12.2026 Fangverbot gilt, danach nur eingeschränkt. Ebenso gilt die Tabelle Niedersachsen nur für Binnengewässer.
Quellen (nur Suchtreffer, Volltexte hier gesperrt): gesetze-bayern.de/Content/Document/BayBoFiV/true, srf.ch „Felchen-Fangverbot im Bodensee wird leicht gelockert“, bodenseekreis.de bodenseefischerei-verordnung.pdf.
Änderung: Rules.swift: Renke in BW und Bayern nie Grün, sondern „Gewässer prüfen“ mit Hinweis Bodensee; für alle Arten in BW/Bayern sichtbarer Satz „Gilt nicht für den Bodensee“, in Niedersachsen „nur Binnengewässer“; steht im Gewässernamen Bodensee, Obersee, Untersee oder Überlinger See: „Regeln nicht geprüft“. Texte in 8 Sprachen.
Abnahme: Test Renke 40 cm, 1. Juli, BW und BY nicht `.legal`; Hecht mit Gewässer „Bodensee“ `.notVerified`. Inhaber: nein.

**P11 Erinnerungen enden mit der Tabelle**
Problem: `upcomingSeasonEvents` (Rules.swift) prüft das Ablaufdatum nur zum Zeitpunkt des Planens. Wer die App im Dezember 2027 zuletzt öffnet, bekommt im Frühjahr 2028 „Schonzeit vorbei … laut Tabelle“ aus einer abgelaufenen Tabelle.
Änderung: Termine nach `reviewDeadline` weglassen. Abnahme: Test mit Datum 1.12.2027, kein Termin in 2028. Inhaber: nein.

**P12 Alte Fänge nicht mit neuem Recht beurteilen**
Problem: `evaluate` rechnet jedes Fangdatum mit der heutigen Tabelle. Ein nachgetragener Zander aus NRW von 2024 bekommt „Laut Tabelle maßig“, obwohl die Tabelle erst ab 03.07.2026 gilt. Außerdem enden Schonzeiten in BW fest am 28. Februar; ein Fang vom 29. Februar ist damit frei (ältere Fassungen sagen „Ende Februar“).
Änderung: `RegionTable` bekommt `validFrom`; frühere Fangtage ergeben „Regeln nicht geprüft“. 29. Februar zählt zur Schonzeit, die am 28. endet. Abnahme: Test je Fall. Inhaber: nein.

**P13 Vereinsregel wirkt sofort auf alle Fänge**
Problem: Neue oder geänderte Vereinsregel rechnet nur den gerade offenen Fang neu (CatchDetailView.swift, `onChange(of: clubRaw)`). Andere gespeicherte Fänge zeigen bis zum Neustart die alte, günstigere Ampel; im Detail kann Grün neben dem Hinweis „Nach deiner eigenen Vereinsregel“ stehen.
Änderung: Nach `ClubRules.set` im `ClubRuleEditor` `Achievements.refreshVerdicts` aufrufen. Abnahme: Test: Hecht 55 cm grün, Regel 60 cm setzen, gespeicherte Ampel ist „untermaßig“. Inhaber: nein.

**P14 Löschen nachweisen und Fehler zeigen**
Problem: `deleteAll()` (ProfileScreen.swift) verschluckt Fehler mit `try?`; scheitert das Löschen der Fänge, wirkt es trotzdem erledigt. Kein Test löscht echte Fänge mit Bild. Eine laufende Wetterabfrage (bis 12 s) schreibt danach noch in einen gelöschten Fang (Folge am Gerät ungeprüft).
Änderung: Bei Fehler Meldung und nichts weiter löschen; vor `store`/`apply` in CatchWeather prüfen, ob der Fang noch besteht. Beim Einlesen einer Sicherung (CatchBackup.swift) Speicherfehler nicht als „keine lesbare Sicherung“ melden.
Abnahme: Test auf der Platte: zwei Fänge mit Bild, löschen, neu öffnen, 0 Fänge; Erinnerungen abgesagt. Inhaber: nein.

**P15 „Geprüft am 28.11.2026“ belegen**
Problem: Die App nennt dieses Datum für alle fünf Länder. Laut Aufgabenliste waren Baden-Württemberg, Niedersachsen und die Schonzeiten NRW nicht bestätigbar; auch hier waren amtliche Volltexte gesperrt. Zander Hessen „keine Schonzeit“: nur für die Fassung 2016 gefunden, nicht für 2023.
Änderung: Verordnungen im Volltext Zeile für Zeile vergleichen, danach Datum setzen; bis dahin unbestätigte Länder nicht als geprüft führen. Abnahme: Vergleichsliste mit Fundstelle je Zeile. Inhaber: **ja** (amtliche Seiten freigeben oder Volltexte liefern).
