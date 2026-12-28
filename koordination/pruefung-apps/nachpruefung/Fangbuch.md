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

---

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Aussage zum Aussehen. Vergleich mit Lauf 1 oben (8d8c236cc).

| Stand | Commit | Beleg |
| --- | --- | --- |
| Zweig claude/fangbuch-leitbild | 5c9afb76f01f59c86f9d760682136a753d152bbe | **Kein Prüflauf auf GitHub** zu diesem Stand (`[skip ci]`); „189 Tests grün“ steht nur im Commit-Text |
| Letzter grüner Lauf | 18f6776757b7c6e9fde0408e13f42bded70664d1 (22.12.) | Lauf 51091216692 |
| Eigene Probe | `Rules.swift`, `Fish.swift`, `Models.swift` aus dem Stand, unter Linux übersetzt (SwiftData und Apple-Dienste durch Platzhalter ersetzt) | Zahlen unten |

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, sechs mittlere (N1 bis N6), alle mit kleinem Aufwand zu beheben. Die Regel-Tabellen rechnen richtig und zeigen nirgends „erlaubt“. Die Aufgaben P9 bis P14 aus Lauf 1 sind umgesetzt; P15 (amtlicher Vergleich) braucht weiter den Inhaber.

Pfade ohne Zusatz liegen unter `Apps/Fangbuch/Sources`.

## 1. Funktionen vorher und heute

| Funktion | Heute | Urteil |
| --- | --- | --- |
| Foto, Art, Verwechslungsart, Länge als Spanne | da | bestanden, außer N1 und N3 |
| Nachmessen, Messwert nur nach Bestätigung (P9) | da, `MeasureDraft`, `MeasurePage` | bestanden |
| Schonmaß und Schonzeit für 5 Bundesländer, Kalender, Vereinsregel | da | bestanden, außer N3 |
| Schonzeit-Erinnerung | ohne belegte Tabelle kein Schalter und keine Termine | bestanden, ehrlich |
| Fangbuch, Suche, Rekorde, Köder, Beißzeit, Gewässer, Jahresliste | da | bestanden, außer N2 |
| Fang ohne Foto, Teilen, Tabelle, Sicherung, Löschen, 8 Sprachen | da | bestanden |
| Vorauswahl „zurückgesetzt“, solange nichts belegt ist | heute „Entnommen“, sobald die Zahlen passen | geändert, siehe N3 |

Keine Funktion verloren. Einheiten: nur cm, °C und hPa, auch auf Englisch; Zoll und Pfund gab es nie und verspricht die App nicht.

## 2. Neue Mängel

### N1, mittel: Ohne KI-Adresse kommt eine Beispiel-Forelle als Ergebnis des eigenen Fotos und kostet eine Gratis-Prüfung
Ablauf: Bau ohne Adresse, eigenes Foto. Nach etwa 2,6 s steht dort „Bachforelle, 49–55 cm“, Sicherheit hoch. Eines der drei Gratis-Fotos ist weg. Speichern geht, im Fangbuch fehlt danach jeder Beispiel-Hinweis.
Ursache: `PROXY_BASE_URL` ist in `Config/Base.xcconfig:4` leer; `FangbuchApp.swift:16` gibt das Beispiel auch im Store-Bau mit; `FairCap.swift:93–95` liefert „brauchbar“ auch beim Beispiel, der Kern zählt dann. `testflight.yml` warnt bei fehlender Adresse nur und baut weiter. Einziger Hinweis ist eine kleine Zeile bei der Art (`CatchResultView.swift:341`).
Häufigkeit: jedes Foto, solange die Adresse fehlt; mit Adresse nie.
Lösung: Beispiel nur im Testbau; sonst „Zurzeit nicht möglich, es wurde nichts verschickt“. `return usable && !isDemo`. Beispiel nicht speicherbar.
Test: `XCTAssertFalse(FairCap.noteResult(good, isDemo: true, …))`. Der vorhandene Test `testFailureAndDemoDoNotCount` ruft das auf, wirft die Antwort aber mit `_ =` weg und sieht den Fehler deshalb nicht.

### N2, mittel: Neuer Rekord wird beim Speichern als „Erster Fang“ gemeldet
Ablauf: Brachse 40 cm ist im Fangbuch. Neues Foto, Brachse 50 cm, Art bestätigt, gemessen, gespeichert. Es erscheint „Erster Fang: Brachse“, kein Rekord, kein Rekord-Abzeichen. In der Detailseite steht beim selben Fang „neuer Rekord“.
Ursache: `CatchResultView.swift:56–59` nimmt den Namen der KI („Brachse“), gespeichert ist der feste Name („Brachse (Blei)“). Zeile 514 und 515 vergleichen die beiden Texte.
Eigene Probe mit üblichen KI-Namen: falsch bei Brachse, Döbel, Barsch, Renke, Quappe, Aland (6 von 13); richtig bei Hecht, Zander, Karpfen, Wels, Aal, Schleie, Bachforelle. Barsch und Brachse sind Alltagsfische.
Lösung: über die Kennung der Art vergleichen (`item.speciesName` statt `speciesName`).
Test: gespeicherter Barsch 30 cm, neuer Fang mit KI-Name „Barsch“ 35 cm: Rekord muss wahr sein.

### N3, mittel: Unsichere Art bekommt Haken und die Vorauswahl „Entnommen“
Ablauf: Bayern, 20. Oktober. Eine Bachforelle (Schonzeit) wird mit Sicherheit „niedrig“ als Regenbogenforelle erkannt, die KI nennt keine Verwechslungsart. Nach dem Messen (40 cm) steht „über dem Schonmaß, laut Tabelle heute keine Schonzeit“ mit Haken, „Entnommen“ ist vorgewählt. Die Aufforderung, die Art zu bestätigen, kommt nie. Beim Barsch genügt das Foto, ganz ohne Messen.
Ursache: `RuleCheck.evaluate(… confidence …)` gibt bei unbelegter Tabelle sofort zurück (`guard primary.verdict.isGreen`), und unbelegt sind derzeit alle Tabellen. `VerdictText.isClear` (`VerdictBlock.swift:197`) kennt die Sicherheit der Art nicht.
Eigene Probe: gleiche Antwort bei „niedrig“, „mittel“, „hoch“ und „bestätigt“. Nennt die KI die Bachforelle als Verwechslungsart, kommt richtig „Schonzeit“. Vor diesem Umbau war ohne Grün „zurückgesetzt“ vorgewählt.
Lösung: Haken und „Entnommen“ nur bei bestätigter Art; sonst „Art bestätigen“ und „Zurückgesetzt“. Bei Forellen und Lachs die festen Doppelgänger immer mitprüfen, auch wenn die KI keine nennt.
Test: Regenbogenforelle „low“, 40 cm, Bayern, 20.10.: `isClear` muss falsch sein.

### N4, mittel: Foto aus der Mediathek bekommt „jetzt“ und „hier“ als Fangzeit und Ort
Ablauf: Morgens am See fotografiert, abends zu Hause über die Mediathek ausgewertet. Der Fang trägt die Abendzeit, das Wetter und den ungefähren Ort von zu Hause. Folge: falsche Beißzeit, falscher Luftdruck, „Route in Karten“ führt nach Hause, am Rand einer Schonzeit das Urteil für den falschen Tag.
Ursache: `CatchResultView.swift:54` setzt immer die aktuelle Zeit. Der Kern bietet die Mediathek an (`CaptureView.swift:367`), gibt das Aufnahmedatum aber nicht weiter. Die Prüfung „nur frische Fänge“ (`CatchWeather.swift:20, 90`) sieht deshalb immer „gerade eben“. Die Ergebnisseite zeigt keinen Tag. Wird der Tag später berichtigt, bleiben Wetter und Ort stehen.
Lösung: Aufnahmedatum des Fotos lesen (bleibt auf dem Gerät) und als Fangzeit zeigen, änderbar; ohne Datum fragen „Jetzt gefangen?“. Bei älteren Fotos kein Wetter und kein Ort. Beim Berichtigen des Tages automatisches Wetter entfernen.
Test: Bild mit Aufnahmedatum gestern: Fangdatum gestern, kein Wetter, kein Ort.

### N5, mittel: Laden-Text verspricht eine Gewichts-Schätzung, die nirgends steht
`STORE.md:60` („Art, Länge und Gewicht sind Schätzungen aus dem Foto“), ebenso in allen sieben anderen Sprachen (Zeilen 112, 160, 208, 256, 304, 352, 400) und in den Hinweisen für Apple (535, 555). Die KI liefert das Gewicht, es wird gespeichert (`Models.swift:265`) und in der Sicherung mitgenommen, aber auf keiner Seite gezeigt; `CatchInsights.weight` wird nie aufgerufen.
Lösung: Gewicht als „ca. … aus dem Foto geschätzt“ zeigen und eintragbar machen, oder aus dem Laden-Text streichen.
Test: Ergebnis mit 1800 g zeigt „ca. 1,8 kg“, ohne Bezug im Bild kein Gewicht.

### N6, mittel: Angabe C617.1 fehlt in der Datenschutz-Datei
`Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Änderungsdaten von Dateien (`ResultCache.swift:62–65`) und hat keine eigene Datei. Folge: Apple kann den Upload beanstanden; für den Angler ohne Wirkung.
Lösung: `NSPrivacyAccessedAPICategoryFileTimestamp` mit `C617.1` ergänzen. Test: Datei im fertigen Paket lesen und den Eintrag prüfen.

## 3. Kleine Mängel

| Nr. | Mangel | Lösung |
| --- | --- | --- |
| K1 | 49,8 cm wird als „50 cm“ gezeigt und zugleich „unter dem Schonmaß 50 cm“ genannt (Probe). Urteil richtig, Anzeige rundet auf halbe cm. Nur bei getippten Zehnteln | Gemessenes mit einer Nachkommastelle zeigen |
| K2 | Jahresliste trennt „Ammersee“ und „ammersee“ in zwei Abschnitte, der Gewässer-Reiter fasst sie zusammen (Probe) | gleicher Schlüssel wie `CatchInsights.waters` |
| K3 | „Beste Tageszeit“ und „bester Köder“ werden auch bei Gleichstand genannt, der Köder kann „Anderer“ heißen (`BiteView.swift:142`, `RecordsView.swift:125`) | bei Gleichstand nichts oder beide nennen |
| K4 | „Der erste kommt über den Knopf unten“ (`me.summary.empty`), der Knopf steht oben neben dem Titel | Text ändern |
| K5 | Nachmessen beginnt mit der Schätzung als Zahl; ein Tipp macht daraus „selbst gemessen“ | Feld leer beginnen, Schätzung daneben |
| K6 | Sicherung wird als eine Datei samt Fotos im Speicher gebaut; Verhalten bei sehr vielen Fängen offen | am Gerät mit 1000 Fängen prüfen |

## 4. Schwerpunkte im Einzelnen

| Punkt | Ergebnis | Beleg |
| --- | --- | --- |
| Schonzeit je Tag, Jahreswechsel, Grenztage | bestanden | eigene Probe: 19 Gebiete, alle Arten, jeder Tag 2026 und 2027, je 0:01 und 23:56 Uhr, 1.081.860 Fälle, 0 Abweichungen von der eigenen Nachrechnung |
| Nie „erlaubt“ ohne Beleg | bestanden | dieselbe Probe mit bestätigter Art und 500 cm: 0-mal Grün. Offen bleibt N3 (Haken ohne Grün) |
| Mindestmaß an der Grenze | bestanden | 330 Fälle (0,5 und 0,1 darunter, genau, darüber), 0 Fehler |
| Gebiet, Stand und Quelle an der Aussage | bestanden | „Tabelle …, nicht amtlich bestätigt“ und amtliche Stelle stehen am Urteil und am Kalender; Tests `LieferstandTests` |
| Vor Beginn der Tabelle und nach Ablauf (31.12.2027) | bestanden | keine Auskunft, 6.954 Fälle; `testExpiredTableGivesNoAnswer`, `testOldCatchIsNotJudgedByANewerVersion` |
| 29. Februar | bestanden | `testLeapDayBelongsToTheSeason` (gelesen) |
| Bodensee, Küste | bestanden | `WaterScope`, `testLakeConstanceAndCoastGetNoAnswer` (gelesen) |
| Rekorde, Durchschnitt, Köder, Tageszeit, Monate | bestanden | 2.000 Zufallsverläufe mit bis zu 40 Fängen, 0 Abweichungen. Der Fehler N2 liegt davor, beim übergebenen Namen |
| Fangplätze bleiben privat | bestanden | Teilen ohne Gewässer als Standard, nie Koordinaten; Fotos neu geschrieben ohne Ort (`testStoredPhotoHasNoLocation`); Tabelle ohne Koordinaten; Sicherung enthält den gerundeten Ort und sagt es |
| Löschen | bestanden | Rückfrage, Fehlermeldung, spätes Wetter schreibt nicht mehr; Kern leert den Zwischenspeicher (`CoreServices.swift:211`) |
| Sicherung | bestanden | feste Kennung verhindert Doppelte; `testBackupSurvivesNewPhoneAndRestart` (gelesen) |
| Abgeschaltete Teile | bestanden | nur die Erinnerung; dafür gibt es keinen toten Schalter |
| Was das Gerät verlässt | bestanden | Datenblatt in `APP.md` und Datenschutzseite decken Foto, Sprache, Region, Zielfische, Notiz, Wetter-Ort |

**Tests:** 83 in Lauf 1, heute 189. Sechs entfielen (`testBoardScale`, `testBoardScaleStart`, `testLengthBarFractions`, `testMeSummary`, `testSeasonTodaySegments`, `testTodayPage`), alle zu Ansichten, die es nicht mehr gibt. Keine Prüfung zu Regeln, Rekorden oder Datenschutz entfernt. Lücken: N1 bis N4 haben keinen Test.
**Sprachen:** `scripts/check_strings.py`: „Übersetzungen OK“; die Warnungen zu pauschalen Datenschutz-Sätzen betreffen nicht Fangbuch.

## 5. Nicht prüfbar
- Die 189 Tests selbst (kein Lauf auf GitHub, hier kein Mac); Bedienung am Gerät, Wetterdienst, Kauf, echte Sicherungsdatei.
- Ob die Zahlen der Tabellen dem amtlichen Text entsprechen (P15). **Inhaber: ja**, Volltexte nötig.
- Treffsicherheit der KI bei Art und Länge und welche Artnamen sie wirklich schreibt (N2 mit üblichen Namen gerechnet).
- Ob für den Store-Bau eine KI-Adresse hinterlegt ist (N1).

**Wartet auf Fotos:** echtes Foto eines Fischs neben einem Maßband; Lage der Striche an Maul und Schwanzende auf echten Fotos.

---

# 28.12., Funktion nach Lauf 3

Derselbe Prüfer wie im Abschnitt davor, nichts gebaut. Nur Funktion. Geprüft: `7e319920a4901918359b99b159f92fb705dcdbf2` gegen `5c9afb76f01f59c86f9d760682136a753d152bbe`.

**Urteil: Funktion am Quelltext bestanden, vorbehaltlich des Mac-Laufs.** N1 bis N6 sind behoben, kein neuer schwerer oder mittlerer Mangel, acht kleine. Bau und Tests 52203475989 und Fotos 52203740105 standen beim letzten Nachsehen noch in der Warteschlange: **es gibt dort noch kein Testergebnis.** Der Prüfzweig (8026bd419d126d4e1c0985c8775ff78e86b69bdb) ändert nur Ablaufdateien und die App-Liste, nicht die App.

Eigene Probe: Regeln, Artliste, Namen und Auswertungen aus dem neuen Stand unter Linux übersetzt. Alles mit Oberfläche wurde nur gelesen; dabei fiel kein Typ- oder Übersetzungsfehler auf.

## 1. Gemeldete Mängel

| Punkt | Ergebnis | Beleg |
| --- | --- | --- |
| N1 Beispiel | behoben | Ohne Startargument kein Beispiel (`Recipe.swift`, `demoForThisRun`), im Store-Bau immer aus. Der Kern meldet dann „nicht eingerichtet“, der Text ist ersetzt. `FairCap.noteResult` gibt beim Beispiel falsch zurück, Sichern ist gesperrt (`canSave`) |
| N2 Artnamen | behoben | 304 eigene Namen in acht Sprachen, vor dem Blick in die Liste geschrieben. **Falsch zugeordnet: 0.** Ein Treffer wich von meiner Vorgabe ab, „Kaulbarsch“, und die App hat recht. Nicht zugeordnet: 5 („Lote de rivière“, „Troć jeziorowa“, „Palia“, „Carpe prussienne“, „Cacho plateado“). Sie zählen nur, wenn die KI keine Kennung nennt; dann gibt es keine Regel, also keine falsche. „Forelle“, „Trout“, „Saibling“, „Salmo trutta“ bleiben richtig offen. Rekorde vergleichen jetzt den gespeicherten Namen |
| N3 unsichere Art | behoben | 4.520.100 Fälle ohne bestätigte Art (19 Gebiete, alle Arten, jeder dritte Tag eines Jahres, fünf Sicherheiten, fünf Längen, mit und ohne genannte Verwechslungsart): 0-mal Grün, 0-mal Haken oder „Entnommen“. Ein Verbot der erkannten Art geht nie verloren. Zur Liste siehe Abschnitt 2 |
| N4 Mediathek | behoben | siehe Abschnitt 3 |
| N5 Gewicht | behoben | Kein Versprechen mehr in Store-Texten, App-Texten (acht Sprachen, damit auch Bezahlseite und Einstieg), Hinweisen für Apple und Datenschutzseite |
| N6 C617.1 | behoben | in `PrivacyInfo.xcprivacy`, mit Test |
| K1 Rundung | behoben | 49,8 bleibt „49,8 cm“, 49,999 wird „49,99“ |
| K2 bis K4 | behoben | Ein Abschnitt je Gewässer; Gleichstand nennt beide oder keinen; Text sagt „oben“ in acht Sprachen |
| K5 Nachmessen leer | behoben | `measureStart`; Knopf bleibt ohne Zahl gesperrt |
| K6 Sicherung | Test vorhanden | 1000 Fänge mit kleinen Bilddaten; am Gerät offen |

**Geänderter Test 31,4:** richtig, nicht abgeschwächt. Vorher verlangte er 31,5 für gemessene 31,4 cm, also genau den Fehler K1. `testFailureAndDemoDoNotCount` ist schärfer geworden. Kein Test entfernt.
**Rückschritt:** Die Proben aus dem Abschnitt davor laufen wieder ohne Fehler (1.081.860 Schonzeit-Fälle, 330 Maß-Fälle, 2.000 Zufallsverläufe).

## 2. Feste Verwechslungsliste
Die üblichen Paare aus Fischerprüfung und Bestimmungsheften sind da: Döbel/Aland/Hasel, Karausche/Giebel/Karpfen, Nase/Zährte, Brachse/Güster/Zährte, Rapfen/Ukelei/Döbel, Rotauge/Rotfeder, Forellen/Lachs, Barsch/Zander. Kein Paar ist unsinnig.

**Es fehlt Huchen bei Bach- und Regenbogenforelle** (K1 unten). Arten außerhalb der App-Liste (Frauennerfling, Perlfisch, Strömer, Schneider, Steinbeißer) kann die App nicht nennen (K2 unten).

Quellen: [Ratgeber Catchhub, Huchen](https://catchhub.app/angel-guide/fischarten/huchen/) (junger Huchen und Bachforelle), [Bayerische Prüfungsfragen](https://www.lfl.bayern.de/mam/cms07/ifi/dateien/fragenkatalog_2023-endversion.pdf) (Huchen und Regenbogenforelle), [Fischlexikon des Landesfischereiverbands Bayern](https://www.lfvbayern.de/fischlexikon) (Frauennerfling, Nerfling, Rotauge), [Blinker-Heft Friedfische](https://www.blinker.de/content/uploads/2016/03/Blinker_Booklet-Friedfische-sicher-bestimmen.pdf). Nur über die Zusammenfassung der Suche gelesen, nicht im Volltext.

## 3. Mediathek ohne Antwort
Neuer Weg: Zeit und grober Ort kommen aus der Datei. Mit fehlender, unlesbarer, künftiger oder unmöglicher Zeit fragt die App (zehn Fälle nachgerechnet). Knopf der Kamera im Kern: Bilder sind dort höchstens 2048 Punkte groß und aufgerichtet, deshalb wird er erkannt und die App fragt. Kamerafotos sind größer oder gedreht. Das Frageblatt lässt sich nicht wegwischen, „Diese Zeit nehmen“ ist gesperrt, bis jemand die Zeit anfasst. Wetter und Standort von jetzt kommen nur bei Kamera oder „Gerade eben, hier“. **Auf dem vorgesehenen Weg gelangt also nie still „heute“ in den Fang.** Eine zweite Sicherung dahinter fehlt (K3 unten).

## 4. Kleine Mängel

| Nr. | Mangel | Lösung und Test |
| --- | --- | --- |
| K1 | Bachforelle in Bayern, 10. Mai: kein Hinweis auf den Huchen (Schonzeit 15.2. bis 30.6. in der App-Tabelle). Er fehlt in beiden Listen. Auch bei der Seeforelle, wo er steht, bleibt er stumm, weil seine Schonzeit nur für bestimmte Gewässer gilt und solche Fälle herausfallen. „Art bestätigen“ kommt trotzdem, „Entnommen“ nie von selbst, darum klein | Huchen bei beiden Forellen ergänzen; Verwechslungsarten mit Gewässer-Schonzeit als Hinweis zeigen. Test: Bachforelle „low“, Bayern, 10.5. nennt den Huchen |
| K2 | Geschützte Arten außerhalb der Liste werden nie als Verwechslung genannt | Satz im Blatt zur Art: „Die App kennt nicht alle geschützten Arten“ |
| K3 | Startwert des Zeitpunkts ist „jetzt, Kamera“, und `save()` prüft nicht, ob die Frage noch offen ist. Erscheint das Blatt einmal nicht, würden heute und das jetzige Wetter gespeichert | Sichern sperren, solange `asksWhen` gilt; Startwert ohne Zeit. Test: Mediathek ohne Zeit, Sichern gesperrt |
| K4 | „Ohne Foto eintragen“: Wird gesichert, während ein Foto noch aus der iCloud lädt, fehlt das Foto, und Zeit und Wetter von jetzt gelten | Sichern sperren, bis das Foto da ist |
| K5 | „Foto aus der Mediathek“ zeigt beim Laden nichts an; bei Bildern aus der iCloud wirkt die App untätig | Ladezeichen |
| K6 | Bei Sicherheit „mittel“ oder „niedrig“ steht über jeder Bach- und Regenbogenforelle in Baden-Württemberg, Hessen, Niedersachsen und NRW das ganze Jahr „Ganzjährig geschont“, wegen Lachs oder Meerforelle. Der Grund steht darunter, eine Bestätigung löst es. Ohne Bestätigung bleibt der Vermerk bei einem entnommenen Fisch in der Fangliste | Überschrift „Art bestätigen“, die geschonte Art als deutlicher Hinweis |
| K7 | Fünf gebräuchliche Namen fehlen (siehe N2) | ergänzen |
| K8 | Der Absatz zu Fotos aus der Mediathek steht auf der Datenschutzseite nur auf Deutsch und Englisch; die sechs anderen Sprachen haben ihn nicht | übersetzen; es wird nichts gesendet, darum klein |

**Sprachen:** `scripts/check_strings.py`: „Übersetzungen OK“; die neuen Texte habe ich in allen acht Sprachen gelesen, sie sagen dasselbe.

## 5. Nicht prüfbar
- Bau und alle Tests (Lauf wartet noch); Verhalten auf dem iPhone: Frageblatt nach dem Foto-Fenster, Ort aus der Datei, Wetter, Sicherung mit 1000 echten Fotos.
- Wie oft die KI „mittel“ meldet (K6) und ob der laufende Dienst Maul und Schwanzende schon liefert.
- Tabellen gegen den amtlichen Text (P15). **Inhaber: ja.**

**Wartet auf Fotos:** voller Satz 52203740105.


# 28.12., Funktion nach der Fotorunde

**Stand:** `3c4d5a3e3bf85cef549052c4786cf91c0ded3f58` gegen `55aa9918697629e3f91af7ce1055cf9c157211e8` und gegen den zuletzt geprüften `7e319920a`.

**Urteil: am Quelltext bestanden.** 0 schwer, 0 mittel, 3 klein. Keine Funktion verloren. Bau und Tests fehlen noch: Die Läufe 52279522588 (Tests) und 52279715347 (Fotos) stehen in der Warteschlange, ebenso 52258053887 (alter Stand). Der Prüfzweig `e5125999a` enthält genau diesen App-Stand, verändert sind nur Ablaufdateien und die App-Liste.

## 1. Regeländerung, alt gegen neu
Regeln beider Stände unter Linux gebaut und Fall für Fall verglichen: alle Regionen und Arten, vier Sicherheiten, 92 Tage, sechs Längen, mit und ohne genannte Verwechslungsart, zusammen 3.188.352 Fälle.

| Frage | Ergebnis |
| --- | --- |
| Unbestätigte Art als erlaubt, mit Haken oder ohne „Art bestätigen“ | 0 |
| Verbot der eigenen Art verloren (Schonzeit, zu klein, zu groß) | 0 |
| Bestätigte Art anders beurteilt | 0 |
| Überschrift milder: „geschont“ wird „Art bestätigen“ | je 41.969 Fälle bei „mittel“ und „niedrig“, bei „hoch“ keiner |

**Behält jemand dadurch eher einen geschützten Fisch?** Die Überschrift ist milder, der Weg zum Mitnehmen aber gleich lang. „Zurückgesetzt“ bleibt vorgewählt, bei „Entnommen“ steht die Warnung, und der Fang trägt in der Liste „Art bestätigen“. Schon vorher löste eine Bestätigung das Verbot. Nennt die Auswertung die geschonte Art selbst, bleibt das Verbot.

**Untermaßig:** unverändert. Die feste Liste hat auch vorher nie vor dem Maß einer anderen Art gewarnt; nur eine von der Auswertung genannte Art tut das, und das gilt weiter.

**Paare:** Huchen steht jetzt bei Bach-, Regenbogen- und Seeforelle (Bayern, 10. Mai, alle Sicherheiten). Lachs, Meerforelle und Äsche sind in der Liste. **Maifisch kennt die App nicht**, wie andere geschützte Arten; dafür steht der neue Satz im Blatt zur Art. Sind mehrere Arten zugleich ganz geschont, wird nur eine genannt (F1).

## 2. Ortszeit
| Fall | Ergebnis |
| --- | --- |
| Schonzeit-Grenze Hecht in Bayern, 23:30 und 00:30 Uhr, iPhone auf Tokio, Weltzeit und Toronto | richtig |
| Tagesgrenze an 16 Tagen in drei Jahren, auch Zeitumstellung, alle zehn Minuten (6.912) | 0 Fehler |
| Sonne in Kiel, Garmisch und Helsinki gegen eigene Rechnung, auch am Tag der Umstellung | höchstens 3 Minuten daneben, Tromsø 5; Polartag und Polarnacht ohne Zeit |
| Orte der vier Sonnentests | Erwartungen stimmen |
| Ausland mit Ort | eigene Zeitzone, auch in Sicherung und Tabelle (gelesen) |
| Kein Ort, Region gewählt | deutsche Zeit, siehe F2 |
| Fang aus alter Fassung, alte Sicherung | bleibt lesbar; Uhr folgt aus Ort oder Region |

## 3. Nachmessen
Bestanden. Der Vorschlag ist nur Anzeige: Die eingegebene Zahl bleibt 0, der Hauptknopf gesperrt (`MeasurePage`, `LengthEntry.next`). „Als Schätzung speichern“ setzt keine Messung. Erst Ziehen, Tippen oder Minus und Plus **und** danach der Hauptknopf machen eine Messung daraus. Eine reine Schätzung wird kein Rekord und bekommt keinen Haken; über dem Schonmaß heißt es „Wohl über dem Schonmaß“ und „Vor dem Mitnehmen nachmessen“. Auf der Seite eines gespeicherten Fangs gibt es keinen Vorschlag.

## 4. Geänderte Tests
| Test | Urteil |
| --- | --- |
| `testFixedLookalikesCountWithoutTheAnswer` | berechtigt, folgt der Regeländerung; prüft zusätzlich, dass es keine Entwarnung gibt |
| `testTodayLeavesRoomForPhotos` | ersetzt, der Fotostreifen ist weg |
| Maße des Lineals auf „Heute“ | nachgerechnet, stimmen |
| Eine Zeile unter der Antwort | berechtigt; Erwartungen nachgerechnet, der Vorbehalt der Quelle wird jetzt auch beim Verbot geprüft |
| Schlüsselliste der Texte | berechtigt, ein gelöschter Text raus, sieben rein |

Nicht im Nachtrag genannt: `testEmptyProfilePointsToTheTop` erwartet auf Polnisch jetzt „u góry“ statt „górze“, und `testPrivacyFileNamesFileTimes` prüft zusätzlich die Geräte-Kennung. Beides ist keine Abschwächung.

Die Erwartungen zu Regeln, Texten, Schonzeit-Grenze und Sonne habe ich in 65 Prüfungen auf drei Geräte-Zeitzonen nachgerechnet: alle richtig.

## 5. Die acht kleinen Punkte aus Lauf 3
| Punkt | Stand |
| --- | --- |
| K1 Huchen, Schonzeit nur in bestimmten Gewässern | behoben |
| K2 Satz zu fehlenden Arten | behoben, acht Sprachen |
| K3 Sichern ohne Fangzeit | behoben, der Startwert ist offen und `save()` sperrt selbst |
| K4 Sichern, während ein Foto lädt | behoben, nur das zuletzt gewählte Bild zählt |
| K5 Ladezeichen | behoben, mit Abbrechen |
| K6 „Ganzjährig geschont“ über fast jeder Forelle | behoben |
| K7 fünf Namen | behoben; 304 Namen, 0 falsch, 0 nicht zugeordnet |
| K8 Datenschutzseite | behoben, alle acht Sprachen |

Dorsch wird nicht mehr zum Hecht. Steht „Dorsch“ neben der Kennung Hecht, gilt die Art als unsicher und „Dorsch“ steht zur Wahl.

## 6. Bezahlseite
Die Zahlen 25 am Tag und 150 im Monat, in der Testzeit 10 und 30, kommen direkt aus `FairCap` und gelten so in der App; der Store-Text nennt dieselben. **Der Vermittler kennt diese Grenzen nicht.** Er bremst nur bei 30 Anfragen je Minute und Gerät (`proxy/wrangler.toml`). Gezählt wird allein auf dem iPhone. Die Aussage auf der Seite ist richtig, ein Schutz gegen Missbrauch ist das nicht. Das war schon vorher so.

## 7. Kleine Mängel
| Nr. | Mangel | Lösung und Test |
| --- | --- | --- |
| F1 | Sind mehrere Verwechslungsarten zugleich ganz geschont, nennt der Hinweis nur die erste der Liste, manchmal die schwächere. Beispiel Hessen, Regenbogenforelle an 182 Tagen: genannt wird die Bachforelle (Schonzeit), nicht der ganzjährig geschützte Lachs. In NRW, Niedersachsen und Baden-Württemberg fehlt der Lachs neben der Meerforelle. Häufig, aber die Bestätigung wird immer verlangt und „Zurückgesetzt“ bleibt vorgewählt | Alle nennen wie bei `closedInArea`, ganzjährig geschützte zuerst. Test: Regenbogenforelle „mittel“, Hessen, im Winter nennt den Lachs |
| F2 | Reise außerhalb der deutschen Uhr ohne Standortfreigabe, Region noch Bayern: Ein Kamerafang um 06:14 Uhr in Kanada steht als 12:14 Uhr da und zählt zur falschen Beißzeit. Selten, die Schonzeit ist nicht betroffen | Weicht die Uhr des iPhones beim Kamerafang ab und fehlt der Ort, dessen Zeitzone merken. Vorsicht: Ein iPhone mit fest eingestellter fremder Uhr ist davon nicht zu unterscheiden. Test: Toronto ohne Ort bleibt 06:14 |
| F3 | Das Blatt, auf dem man die Art bestätigt, wiederholt den Hinweis auf die geschonte Art nicht. Er steht nur auf der Karte davor | Hinweis dort über den Knopf setzen. Test: Text im Blatt enthält die genannte Art |

## 8. Neue Fehler und Typfehler-Muster
Alle geänderten Stellen gelesen, auch Aufrufe aus Tests und `@MainActor`: nichts gefunden. `FangScreen` wird nur aus Ansichten benutzt, die neuen Testklassen laufen auf dem Haupt-Thread. Regeln, Namen, Urteilstexte, Ortszeit und Sonne ließen sich unter Linux bauen. Die Oberfläche hat noch niemand übersetzt. Alle fest geschriebenen Textschlüssel sind vorhanden, `scripts/check_strings.py`: „Übersetzungen OK“. C617.1 und Geräte-Kennung stehen in der Datenschutz-Datei.

## 9. Nicht prüfbar
- Bau und Tests, bis Lauf 52279522588 fertig ist.
- Verhalten auf dem iPhone: Ladeseite, Ziehen am Lineal, Uhr im Datumsfeld, verkleinertes Fenster für die Fotos 40 bis 48.
- Tabellen gegen den amtlichen Text (P15). **Inhaber: ja.**

**Wartet auf Fotos:** voller Satz 52279715347.
