# Freigabe-Selbstprüfung: Setfolio (App-Ordner Haltungscheck)

Stand: 17.12.2026 (dritte Runde) · Zweig `claude/training-leitbild` · **Code-Stand `ac06d049`** (letzter Code-Commit;
danach nur Unterlagen und Fotos bis `a3dd2839`) · Prüflauf CI 50027884609 grün mit 93 Tests · TestFlight 10 (Lauf
50042633361) · Fotos: Lauf 50051309321 am Stand `2d006421` (Code wie `ac06d049`), Commit `a3dd2839` vom 17.12. 12:38 ·
Maßstab: `docs/MESSLATTE.md` **Fassung 3.2** auf `claude/project-thread-cznay1`, Freigaberegel **Fassung 3.1 Nr. 11**
(ergänzt um Nr. 12, 24, 27, 30, 35–40) · Soll: `SOLL.md` Abschnitte 3, 3a, 5–7b und Anhang 1c.

**Art der Bewertung:** Selbstbewertung des App-Strangs, also **vorläufig** (gilt erst nach unabhängiger Gegenprüfung).
Grundlage: Quelltext und Tests (gelesen), Texte in `Resources/*.lproj`, `store/*.md`, `docs/haltungscheck/*.html`,
`Resources/PrivacyInfo.xcprivacy`, `APP.md`, `SOLL.md` und die Bildschirmfotos `docs/screenshots/Haltungscheck-*.jpg`
(angesehen: `s-de-1` bis `s-de-5`, `s-en-1` bis `s-en-4`, `s-fr-4`, `s-pl-5`, `9-bezahlseite`, `3-training`,
`3c-training-groesste-schrift`, `10-training-dunkel`). Kein iPhone, kein Testkauf, kein Video-Lauf mit echten Menschen.

**Was sich seit der zweiten Runde (Code-Stand `6a918a2f`, 76,0 / streng 66,7 Punkte) geändert hat:**
- **Video-Prüfung ohne falsche Entwarnung** (Commit `79f4ace0`, `Sources/VideoHonesty.swift`, 6 Tests in
  `Tests/VideoHonestyTests.swift`): Fehlerbilder-Seite zeigt nach Videos kein grünes „Keine offenen Fehler“ mehr, sondern
  „Im Video keine Abweichung bei den geschätzten Winkeln erkannt – das ist keine Bestätigung sauberer Technik“
  (`FaultsView.swift`, `video.noDeviation`); aus dem Video nie „Behoben“ mit grünem Haken, sondern „Im letzten Video im
  Zielbereich“ mit Hinweis (`faults.fixed.video`); Video-Ergebnisse werden als `estimate` gespeichert und als „Aus dem
  Video geschätzt“ angezeigt, auch ältere mit „high“ (`VideoHonesty.certainty`, `Shared.swift` `FaultCard`); der Satz zur
  Grenze („… einen runden Rücken, einknickende Knie oder die Ursache einer Abweichung erkennt es nicht“, `video.limits`)
  steht jetzt immer im Video-Bericht, auf der Fehlerbilder-Seite und im Technik-Reiter (`LiftDetailView.swift:290–293`).
  Geprüft: `TechniqueResultView` (zeigt „Sicher gesehen“ weiter ohne `estimated`) ist nur über den Foto-Ablauf erreichbar,
  der in 1.0 aus ist.
- **`PrivacyInfo.xcprivacy` für 1.0 ohne erfasste Datenarten**; Rückdreh-Punkt für 1.1 in `Features.swift` und im
  Datenblatt von `APP.md` genannt; `APP.md`-Kopf ohne „3 KI-Foto-Checks“ für 1.0.
- **Freigabetest für den Video-Weg** im Soll festgelegt (`SOLL.md` Abschnitt 3a: 36 Videos plus Fallen, 7 Bestehensregeln,
  richtige Antworten von einer Trainerin oder einem Trainer).
- **Hevy-Lücken** im Soll entschieden (`SOLL.md` 6b) und sechs davon gebaut: Filter nach Gerät, Pausenzeit je Übung,
  Anstrengung (RPE) je Satz (wahlweise), Statistik-Umschalter Volumen · Dauer · Wdh. · Trainings, mehrere Körpermaße mit
  Verlauf, Anleitung „So geht's“ je Übung (`Instructions.strings`, 8 Sprachen); Bibliothek von 61 auf **120 Übungen**
  (gezählt in `ExerciseLibrary.swift`; Test verlangt mindestens 115). Alte Daten bleiben lesbar (Tests zu allen neuen Feldern).
- **Fotolauf vollständig:** Lauf 50051309321 hat alle 59 Fotos aus `screenshots.txt` neu aufgenommen (im Protokoll
  geprüft). Dass `git` nur 32 Dateien als geändert zeigt, liegt daran, dass die übrigen Bilder Byte für Byte gleich
  herauskamen. **Damit gibt es keine veralteten Store-Fotos mehr**, und die Zahlen „mit Fotos“ und „streng“ fallen zusammen.
  Einzige Ausnahme: `3-training` ist **leer** (weißes Bild, Warnung im Lauf: „App läuft, Ansicht bleibt leer“); derselbe
  Bildschirm ist auf `s-de-5` richtig zu sehen.

**Store-Fotos gegen den Bau geprüft (alle 40 `s-*` aus diesem Lauf):** Keine Foto-Funktion mehr zu sehen („Video
aufnehmen oder wählen“, „Record or choose a video“, „Filmer ou choisir une vidéo“), „Letztes Mal 65 kg × 8“ passt zu
Satz 1 mit 65 kg (`s-de-2`, `s-en-2`, `10-training-dunkel`), Training-Kacheln „Video, Winkel auf dem iPhone“ (`s-de-5`,
`s-pl-5`), „Ich“ mit neuer Zeile „Körpermaße“ (`s-de-3`, `s-en-3`), Bezahlseite mit neuer Überschrift „Mehr Routinen und
eigene Übungen“ (`9-bezahlseite`). Zwei kleine Text-Befunde auf englischen Store-Fotos (siehe Blocker a2):
`s-en-4` „Last yesterday“ / „Last last week“; `s-en-2` „52,5 kg“ und `s-en-3` „77,9 kg“ mit Komma neben „24.4 t“.
Die neuen Funktionen (Gerät-Filter, Anleitung, RPE, Statistik-Umschalter, Körpermaße-Seite) zeigt **kein** Store-Foto.

---

## Kurzurteil

**Noch nicht freigabereif**, weil (Einzelheiten in Abschnitt 5):

1. Die Punktzahl liegt bei **76,0** (streng ebenfalls **76,0**, vorher 66,7), also unter 85. Der Abstand zu 85 besteht
   fast nur aus **fehlenden Belegfotos**: Video-Bericht, Übungs-Liste, Übungs-Seite, Speichern, Pausen-Ring, Statistik,
   Einstellungen. Mit diesen Fotos wären etwa 86–88 erreichbar (Rechnung in Abschnitt 4).
2. **6 von 13 Pflichtpunkten** sind nur „teilweise“ belegt (P3, P5, P6, P8, P11, P12), alle wegen fehlender Fotos oder
   des fehlenden Rundgangs am iPhone, keiner wegen eines Fehlers im Code.
3. Die Sperrpunkte **A1, A4, A12, A19 und A20** sind nicht voll erfüllt. Der A12-Befund der zweiten Runde ist **im Code
   behoben und durch Tests abgesichert**; offen ist der Beleg am Foto und mit echten Videos.
4. Der **Freigabetest der Video-Prüfung** ist jetzt festgelegt (`SOLL.md` 3a), aber **nicht gelaufen**: Es fehlen echte
   Test-Videos und die richtigen Antworten einer Trainerin oder eines Trainers.
5. Es fehlen der **Vergleich mit Hevy** (Nr. 12) oder ein Beschluss „Marktversuch“, der Rundgang am Gerät, eine
   unabhängige Gegenprüfung und das **Ja des Inhabers** (auch zur Annahme „1.0 ohne KI-Foto-Prüfung“, Frage
   `training-veroeffentlichung` weiter „offen“).

**Was für 1.0 entfällt** (weil kein Foto und keine Angabe das iPhone verlässt): A21 (Zustimmung vor dem KI-Dienst),
Nr. 24 und 25 (Direktvergleich mit allgemeiner KI, Modellwahl), Nr. 36d (bezahlter Messlauf), der KI-Teil des
Freigabetests (verdeckter Fotosatz 4 × 20), die Rechtsfrage zur Übertragung in die USA, die Fragen 1–3 des Datenblatts
(Abfangtest der Foto-Felder) als Freigabebedingung. Alles das gilt wieder, sobald 1.1 den Schalter einschaltet.

---

## 1. Messlatte Teil A (Sperrpunkte mit ⛔)

Legende: **erfüllt** / **teilweise** / **offen** / **entfällt für 1.0**. „Code“ = im Quelltext gelesen, „Test“ =
Unit-Test im grünen Prüflauf 50027884609, „Foto“ = Foto aus dem vollständigen Lauf vom 17.12. (`a3dd2839`).

| Nr. | Status | Beleg und Begründung |
| --- | --- | --- |
| A1 ⛔ | teilweise | Code: Bezahlseite erst nach dem ersten gespeicherten Training, genau einmal (`RootView.swift`, Schlüssel `satzbuch.paywallAfterFirst`); Eintragen, Verlauf und Video-Prüfung ohne Grenze. Kein Rundgang auf dem Gerät, kein Foto vom Ablauf |
| A2 | teilweise | Code: Preis-Hinweis unter der letzten Fragebogen-Frage (Kern `OnboardingFlow.swift`, für 1.0 eigener Text in `Recipe.swift`, Test `testNoFreeAIChecksWithoutPhotoCheck`). Foto fehlt: `1-fragebogen` zeigt Frage 3, nicht die letzte |
| A3 ⛔ | erfüllt | Foto `9-bezahlseite` (17.12.): Überschrift „Mehr Routinen und eigene Übungen“, „Jährlich 29,99 € pro Jahr“, „7 Tage kostenlos testen“, „Erste Abbuchung am 24. Dezember 2026“, „Verlängert sich automatisch. Jederzeit kündbar“, Schließen-Kreuz oben links, „Käufe wiederherstellen“. Beispielpreis nur im Foto-Modus (so beschriftet); Store-Preis laut `APP.md` 21,99 €. Hinweis: Die Monats-Option liegt unter der Knopfleiste und ist auf dem Foto nicht zu sehen (Kern-Bezahlseite, scrollbar) |
| A4 ⛔ | teilweise | Code: nur Jahres- und Monatsabo, kein Wochenabo, Bezahlseite von selbst nur einmal. Ob angezeigter und abgebuchter Preis gleich sind, zeigt erst ein Testkauf (Nr. 10). Preise in App Store Connect nicht angelegt |
| A5 | erfüllt | Code: keine weiteren Kaufstellen, keine Wartezeit; Gratis-KI-Zähler in 1.0 aus (`freeScans` 0) |
| A6 | teilweise | Code: „Abo verwalten oder kündigen“ unter Ich → Einstellungen (Kern `CoreSettingsView`). Kein Foto der Einstellungen (Belegfoto 5 fehlt) |
| A7 | teilweise | Video-Bericht: Spanne „Geschätzt etwa …“, auf 5° gerundet; **behoben:** Video-Ergebnisse werden als `estimate` gespeichert und als „Aus dem Video geschätzt“ gezeigt, nie mehr „Sicher gesehen“ (`VideoReportView.swift:243–249`, `VideoHonesty.certainty`, Test `testCertaintyOfVideoIsAlwaysEstimate`). Teilweise, weil es **kein Foto vom Video-Bericht** gibt (`screenshots.txt` hat keinen Eintrag dafür); `4-ergebnis` zeigt den KI-Weg, den es in 1.0 nicht gibt |
| A8 | erfüllt | Foto `s-de-2`: „Steigern? Letztes Mal alle 3 Sätze mit mind. 8 Wdh. bei 65 kg geschafft. Heute 70 kg probieren.“; Video: Abweichung mit Ist- und Zielspanne (Code) |
| A9 | teilweise | Video-Auswertung mit Apples Bilderkennung auf dem Gerät, Ergebnisse gespeichert. Nie gemessen, ob dasselbe Video zweimal dasselbe Ergebnis gibt (jetzt Regel 6 im Freigabetest `SOLL.md` 3a) |
| A10 | teilweise | Code: „Im Video war die Person nicht gut genug zu erkennen“ mit Aufnahme-Tipp. Kein Foto, keine echten Fehlvideos gelaufen |
| A11 | teilweise | Sätze im laufenden Training und im Tagebuch bearbeiten (Foto `s-de-2`: „Alle Sätze bearbeiten“, jetzt auch mit RPE-Spalte), Pause je Übung nachträglich änderbar; Technik: andere Übung wählen, neu filmen. Kein Rundgang-Beleg |
| A12 ⛔ | teilweise (**Befund der zweiten Runde im Code behoben**) | Behoben: keine grüne Entwarnung nach Videos, kein „Behoben“ mit grünem Haken aus Videos, kein „Sicher gesehen“ an Video-Schätzungen, Grenz-Satz `video.limits` immer im Bericht, auf der Fehlerbilder-Seite und im Technik-Reiter; Tests `testVideoWithoutDeviationGivesNoAllClear`, `testMixedSourcesWithVideoGiveNoAllClear`, `testVideoFaultsAreNeverFixedOrSure`, `testHonestVideoTextsInAllLanguages` (Nr. 37/38). Der Kopf des Berichts heißt ohne Abweichung „Keine Abweichung bei den geschätzten Winkeln“ statt „sauber“. Teilweise, weil (1) kein Foto des Berichts und der Fehlerbilder-Seite den Stand zeigt, (2) der Freigabetest mit Fallen-Videos (`SOLL.md` 3a, Regel 1 und 5) nicht gelaufen ist |
| A13 | teilweise | Code: Video „Auf deinem iPhone aus dem Video geschätzt, auf 5 Grad gerundet“, Verlauf „(iPhone-Schätzung)“, 1-Wdh.-Maximum „geschätzt (Epley)“. Kein Foto dieser Stellen für 1.0 |
| A14 | erfüllt | Foto `s-de-2`: „Heute 70 kg probieren“ |
| A15 | erfüllt | Foto `s-de-1-verlauf` (17.12.): Wochen-Serie „4 Wochen in Folge“, Karten nach Datum mit „Rekorde: 2“; Erinnerungen in den Einstellungen (Code) |
| A16 | erfüllt | Rechnet auf dem Gerät: Volumen, Dauer, Wiederholungen je Woche, Rekorde, Epley, Scheibenrechner, Aufwärmsätze, „Steigern?“ (Tests; Foto `s-de-2`); CSV-Export ohne Abo, jetzt mit RPE-Spalte (Test `testCSVHasRPEColumn`). Nr. 24 entfällt für 1.0, weil die App keine KI-Auswertung anbietet. **Auslegung**, der Prüfer muss sie bestätigen |
| A17 | teilweise | **Verbessert:** `PrivacyInfo.xcprivacy` meldet für 1.0 keine erfassten Datenarten und widerspricht der App nicht mehr; `APP.md`-Kopf und Datenblatt mit Vermerk „1.0: keine Daten erfasst“; der Satz „Die App überträgt keine Fotos oder Videos“ ist überall gleich (Store, `privacy.html`, App); Foto `s-de-4`: „Das Video bleibt auf deinem iPhone und wird nur dort ausgewertet.“; Export frei. Teilweise, weil (1) kein Test prüft, dass bei ausgeschaltetem Schalter keine Anfrage hinausgeht (`DataSheetTests` prüft nur den Foto-Weg direkt am `AnalysisClient`), (2) die Datenblatt-Prüfung am gebauten Stand (Flugmodus-Rundgang) fehlt (Messlatte 3.0 Nr. 4) |
| A21 ⛔ | **entfällt für 1.0** | Kein Foto geht an einen KI-Dienst; der Zustimmungs-Bildschirm des Kerns ist nicht erreichbar. Gilt wieder ab 1.1 (Foto `3-zustimmung` zeigt den Stand für dann) |
| A18 | erfüllt | 5 Fragen; Ort und Tage bestimmen den Startplan (Foto `2-plan`, 17.12. neu aufgenommen), Erfahrung wählt den Einsteiger-Plan (`DiaryPlanView.swift`), Schmerzen lösen einen Hinweis aus |
| A19 ⛔ | teilweise | Bau und 93 Tests grün; größte Schrift ohne Abschneiden (Foto `3c`, `6b`, `bezahlseite-groesste-schrift`); dunkel Foto `10-training-dunkel` (17.12.). Offen: Stufe-1-Rundgang, Absturzfreiheit am Gerät, Kern-Bildschirme (Bezahlseite, Einstellungen) nur Deutsch und Englisch bei 8 Store-Sprachen; Zahlenformat im Englischen uneinheitlich (`s-en-3`: „24.4 t“ neben „77,9 kg“) |
| A20 ⛔ | teilweise | Eigener Nutzen (Tagebuch plus Video-Technik), eigener Name, eigene Schriften, Farben und Texte. Kein Fotovergleich mit Schwester-Apps am heutigen Aussehen; Altersfreigabe in App Store Connect nicht gesetzt (App: ab 16) |

**Teil A** (20 Punkte zählen, A21 entfällt, höchstens 40): erfüllt 7 (A3, A5, A8, A14, A15, A16, A18), teilweise 13
→ 27 von 40 → **27,0 von 40** (streng gleich; vorher streng 24,0, weil A3, A15 und A18 nur alte Fotos hatten).

## 2. Messlatte Teil B (Gruppe B3, Baustein Technik)

| Nr. | Status | Beleg |
| --- | --- | --- |
| B3.1 Aufnahme-Schablone | erfüllt | Foto `s-de-4`, `s-en-4`, `s-fr-4` (17.12.): „So stellst du das Handy auf“ mit Handy, 2–3 m, Person von der Seite; Selbstauslöser-Video mit Umriss (`TimerCamera.swift`). Das durchscheinende letzte Foto in der Kamera entfällt für 1.0 |
| B3.2 Vergleich nebeneinander, Zeitstrahl mit Erinnerung | teilweise | Code: „Vorher und nachher“ mit Gelenkpunkten (`ProgressScreen.swift`), auch für Video-Ergebnisse; Erinnerungen. Kein Foto |
| B3.3 Keine Gesamtnote, ab 16 | erfüllt | Video: „Keine Note für dich, nur was du ändern kannst“ (`video.head.d`); Altersfrage „ab 16“; keine Note auf den Store-Fotos (17.12.) |
| B3.4 Keine medizinisch klingenden Messwerte ohne Einordnung | teilweise | Behoben: „Schätzungen aus 2D-Bildern, keine medizinischen Werte“ in 8 Sprachen, „Aus dem Video geschätzt“ statt „Sicher gesehen“, Grenz-Satz immer sichtbar. Rest: kein Foto vom Video-Bericht |

**Teil B:** 6 von 8 → **15,0 von 20** (streng gleich; vorher streng 10,0).

## 3. Eigenes Soll (`SOLL.md`)

### Pflicht P1–P13

| Nr. | Status | Beleg |
| --- | --- | --- |
| P1 Menü Verlauf · Training · Ich, Start auf „Training“ | erfüllt | Foto `s-de-5`, `s-pl-5` (Start auf Training, drei Plätze mit Wörtern). `3-training` ist in diesem Lauf leer (Blocker a1) |
| P2 Leeres Training 1 Tipp, Routine 2 Tipps | erfüllt | Foto `s-de-5`: Kachel „Leeres Training“, Start-Knopf je Routine. Tipps am Gerät nicht gezählt |
| P3 Bibliothek (Soll jetzt ca. 120), Suche, Muskel-Filter, eigene (gratis 7) | teilweise | **120 Übungen** (gezählt), Suche, Muskel- und neu **Gerät-Filter** (`LiftPickerSheet.swift:17–44`, Test `testPickerFilterCombinesMuscleEquipmentAndSearch`), Grenze 7. **Kein Foto der Übungs-Liste** (`7-uebung-waehlen` und `s-*-4` zeigen die Technik-Auswahl mit 6 Übungen) |
| P4 Satz-Zeilen mit Vorwert, Satz-Art, Tipp übernimmt Vorwert | erfüllt | `LogMath.previousSet` nach Satz-Art; Foto `s-de-2`, `s-en-2`, `10-training-dunkel`: Satz 1 mit 65 kg und „Letztes Mal 65 kg × 8 · übernehmen“ passen zusammen |
| P5 Pausen-Uhr nach Haken, ±15 s, überspringen, Standard, Ton/Vibration | teilweise | Endzeit statt Zähler, Mitteilung, Standard, Haptik, **neu Pause je Übung** (Tests `testRestSelectionPerExercise`, `testSessionUsesExerciseRest`). Pausen-Ring ohne Foto; Ton im Hintergrund nur am Gerät prüfbar |
| P6 Beenden → Speichern (Titel, Notiz, Gefühl 1–5) → Zusammenfassung | teilweise | Code (`FinishViews.swift`). Kein Foto |
| P7 Routinen in Ordnern, 6 Einsteiger-Pläne, gratis 3 | erfüllt | Foto `s-de-5` (Ordner „Plan 3×“, „Einsteiger-Pläne · gratis“); Test `testStarterPlansUseLibraryExercises` |
| P8 Übungs-Seite: Übersicht · Verlauf · Technik · Rekorde | teilweise | `LiftDetailView.swift`, neu mit Karte „So geht's“ (`ExerciseHowTo`, Tests `ExerciseHowToTests`). Kein Foto |
| P9 Verlauf: Serie, Karten (Dauer, Volumen, Übungen, Rekorde) | erfüllt | Foto `s-de-1-verlauf`, `s-en-1-verlauf` (17.12.): „52 min · 4.140 kg · Sätze: 12“, Bögen je Übung, „Rekorde: 2“ |
| P10 Ich: Kopf (Zahl, Wochenziel als Bögen), Statistik, Übungen, Kalender, Technik, Einstellungen | erfüllt | Foto `s-de-3`, `s-en-3` (17.12.): Wochenziel-Bögen 1/3, „Trainings gesamt: 6“, Statistik, Übungen, **Körpermaße**, Kalender, Technik, Einstellungen |
| P11 Statistik: Volumen je Woche, Muskeln, Rekorde mit Datum, ganzer Zeitraum gratis | teilweise | Code: Zeiträume bis „Alles“, keine Abo-Sperre, neu Umschalter Volumen · Dauer · Wdh. · Trainings (`MeScreen.swift:349–410`, Tests `testWeeklyDurationRepsAndCount`, `testPercentChange`). Kein Foto |
| P12 Laufendes Training übersteht Schließen | teilweise | Entwurf samt Pausen-Endzeit gespeichert (Tests `testDraftAndRestTimerSurviveRestart`, `testOldDraftWithoutRestFieldsDecodes`). Der Abnahme-Schritt „App beenden, neu öffnen“ ist nur am Gerät möglich |
| P13 DE + EN, Daten nur auf dem iPhone, CSV-Export | erfüllt | `check_strings.py`, 8 Sprachen (Test, auch für Anleitungen und Übungsnamen), CSV-Export (Test `testExportCSV`, `testCSVHasRPEColumn`); in 1.0 verlässt nichts das iPhone, `PrivacyInfo` leer |

### Vorsprung, Vermeiden, Aussehen

| Nr. | Status | Beleg |
| --- | --- | --- |
| V1 Technik-Reiter auf der Übungs-Seite | teilweise | Code: Reiter mit Video-Text und Grenz-Satz für 1.0 (`LiftDetailView.swift`); kein Foto des Reiters |
| V2 „Steigern?“ mit Begründung | erfüllt | Tests; Foto `s-de-2`; neu mit RPE-Zusatz „noch Luft“ (Test `testAllSetsEasyNeedsRPEOnEveryWorkingSet`) |
| V3 Kein Konto, Verlauf und Diagramme immer gratis | erfüllt | `hasAccess` nur bei Routinen und eigenen Übungen; Foto `9-bezahlseite`: „Eintragen, dein ganzer Verlauf und die Video-Prüfung bleiben immer gratis“ |
| V4 Bezahlseite erst nach Training 1, genau einmal | teilweise | Code; kein Rundgang |
| X1–X5 | erfüllt | Keine Netzaufrufe in `Sources/` (erneut gesucht: kein `URLSession`/`URLRequest`), keine Schranke vor Eintragen oder Verlauf, Endzeit-Uhr, keine Versprechen „in X Wochen“, kein Vergleich mit anderen |
| K1 Kein KI-Standardmuster | teilweise | Training-Kacheln mit freiem Symbol (Foto `s-de-5`). Rest unverändert: Verlauf im Kopf der Bezahlseite (Kern „spotlight“, Foto `9-bezahlseite`), Übungsauswahl als Kachelraster mit Symbol im getönten Kreis (Foto `s-de-4`) |
| K2 Eigene Schriften, mindestens 3 Stufen | erfüllt | Plus Jakarta Sans, Outfit; auf allen Fotos vom 17.12. |
| K3 Eigenes Diagramm (Bögen statt Ring) | erfüllt | Foto `s-de-1`, `s-de-3`, `s-de-2` (Bögen je Training und je Satz) |
| K4 Zwei Markenzeichen auf dem Start | erfüllt | Foto `s-de-1` (17.12.): Wochenziel-Bögen mit „Als Nächstes · Starten“ und Zeitleiste mit Datumsspalte und Rekord-Marke |
| K5, K6 Abstand zu Hevy, Blindprüfung | erfüllt (an Entwürfen) | `entwuerfe/bewertung.md` |
| K7 Stil zentral | erfüllt | `Brand.swift`, `Recipe.swift` |
| K8 Leicht und modern | erfüllt | Fotos hell, ein Akzent; Dunkel nur als Dunkelmodus (`10-training-dunkel`) |

**Eigenes Soll:** P 20/26 · V 6/8 · X 10/10 · K 15/16 = 51 von 60 → **34,0 von 40** (streng gleich; vorher streng 32,7).

### Freigabetest (Soll Abschnitt 3, 3a und Anhang 1c)

| Teil | Stand |
| --- | --- |
| Tagebuch (rechnet nur Eingetragenes) | durch Tests belegt (Volumen, Dauer, Wiederholungen, Rekorde, Epley, Einheiten, Vorwert nach Satz-Art, Pause je Übung, RPE) |
| Technik, KI-Foto-Weg | **entfällt für 1.0** (nicht erreichbar). Gilt mit 1.1 wieder vollständig (verdeckter Fotosatz, mindestens 4 × 20) |
| Technik, Video-Weg | **festgelegt, nicht gelaufen.** `SOLL.md` 3a: 6 Übungen × sauber/fehlerhaft × mindestens 3 Videos plus je 2 Fallen-Videos, richtige Antworten von einer Trainerin oder einem Trainer, 7 Bestehensregeln (keine falsche Entwarnung, Grenze sichtbar, Winkel ±15° in 80 %, messbare Fehler 4 von 5, Fallen ohne Gradzahlen, wiederholbar, Wiederholungen ±1). Regel 1 und 2 sind im Code umgesetzt und durch `VideoHonestyTests` abgesichert; der Lauf mit echten Videos fehlt (Inhaber, b8) |

## 4. Punktzahl (Messlatte, Abschnitt „Punktzahl“)

| Teil | dritte Runde (`ac06d049`) | zweite Runde (`6a918a2f`) mit Fotos / streng | erste Runde (`60f08ea1`) |
| --- | --- | --- | --- |
| Teil A (40) | 27,0 | 27,0 / 24,0 | 28,6 / 20,0 |
| Teil B3 (20) | 15,0 | 15,0 / 10,0 | 15,0 / 10,0 |
| Eigenes Soll (40) | 34,0 | 34,0 / 32,7 | 32,0 / 26,7 |
| **Summe** | **76,0** (streng gleich) | 76,0 / 66,7 | 75,6 / 56,7 |

Stufe: **Grundniveau** (ab 70), jetzt auch streng. Warum die Zahl trotz vieler Verbesserungen nicht steigt: Die
behobenen Punkte (A7, A12, A17, B3.4) und die neuen Funktionen (P3, P5, P8, P11) sind im Code und in Tests belegt, aber
nicht auf einem Foto. Nach der Belegstufen-Regel zählt „erfüllt nur aus Code“ als „teilweise“, solange ein Foto möglich
wäre. Gewonnen hat diese Runde die **strenge** Zahl (+9,3), weil jetzt alle Fotos aus einem vollständigen Lauf am
aktuellen Stand stammen.

**Was die fehlenden Fotos bringen würden** (Schätzung, nicht bewertet): Mit Fotos von Video-Bericht (mit und ohne
Abweichung), Fehlerbilder-Seite, letzter Fragebogen-Frage, Einstellungen, Übungs-Liste, Übungs-Seite mit Reitern,
Speichern/Zusammenfassung, Statistik und Vorher/Nachher würden A2, A6, A7, A13, B3.2, B3.4, P3, P6, P8, P11 und V1
„erfüllt“: Teil A 31,0 + Teil B 20,0 + Soll 37,3 = **etwa 88**. A12 bliebe ohne echte Videos „teilweise“. Die Freigabe
hängt aber an den Sperrpunkten, nicht an der Zahl.

### Freigaberegel Nr. 11, Punkt für Punkt

| Bedingung | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein** (76,0) |
| alle Pflichtpunkte bestanden | **nein** (P3, P5, P6, P8, P11, P12 teilweise; Fotos bzw. Gerät fehlen) |
| kein offener Sperrpunkt | **nein** (A1, A4, A12, A19, A20 teilweise; Nr. 27, Nr. 30 und die Fragen 4, 6, 7, 8, 29 aus Nr. 40 nicht geprüft; Nr. 24 entfällt für 1.0) |
| kein Sperrfehler im Freigabetest, Mindestleistung erreicht | **nicht geprüft** (Video-Weg festgelegt, aber nicht gelaufen); KI-Teil entfällt für 1.0 |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise**: Datenblatt (`APP.md`) und `PrivacyInfo.xcprivacy` stimmen jetzt mit 1.0 überein; Rundgang und Flugmodus-Prüfung am Gerät fehlen |
| Vergleich mit der stärksten Alternative (Hevy) oder Ausnahme nach Nr. 12 | **nein** (`docs/PORTFOLIO.md`: Haltungscheck „ruht“, Trainings-Tagebuch „Status offen“) |
| Erlebnis-Kennzahlen N2, F1, G4 | nicht gemessen |
| Ja des Inhabers | fehlt (auch zur Annahme „1.0 ohne KI-Foto-Prüfung“) |

## 5. Blocker vor dem Einreichen

### (a) Hier im Code oder Text behebbar (App-Strang)

1. **Belegfotos ergänzen** (`screenshots.txt`, größter Hebel, etwa +12 Punkte): Video-Bericht (mit Abweichung, ohne
   Abweichung mit dem neutralen Satz und dem Grenz-Satz, „nicht erkannt“), Fehlerbilder-Seite nach einem Video,
   letzter Fragebogen-Schritt mit Preis (A2), Übungs-Liste mit Suche, Muskel- und Gerät-Filter (P3), Übungs-Seite mit
   den vier Reitern und „So geht's“ (P8, V1), Speichern und Zusammenfassung (P6), Pausen-Ring (P5), Statistik mit
   Umschalter (P11), Körpermaße, Einstellungen mit „Abo kündigen“ und RPE-Schalter (A6), Vorher/Nachher (B3.2).
   Dazu `3-training` neu aufnehmen (im Lauf 50051309321 leer).
2. **Kleine Text- und Formatfehler auf englischen Store-Fotos** (Swift bzw. `Localizable.strings`, nicht in dieser
   Runde geändert):
   - `picker.last` = "Last %@" ergibt „Last yesterday“, „Last last week“ (`s-en-4`). Vorschlag: "Checked %@".
   - Dezimalzeichen: `s-en-2` „52,5 kg“, `s-en-3` „77,9 kg“ mit Komma neben „24.4 t“ mit Punkt. Gewicht und Körpermaße
     (`LogMath.kg`, `BodyMeasureKind.format`) folgen offenbar der Geräte-Region, das Volumen (`oneDecimal`) der
     App-Sprache. Einheitlich nach der App-Sprache formatieren, dann alle `s-en-*` neu aufnehmen.
3. **Test „Schalter aus → keine Anfrage“** (A17): mit dem Abfang-Werkzeug aus `DataSheetTests` prüfen, dass kein
   erreichbarer Weg bei `Features.aiPhotoCheck == false` den `AnalysisClient` aufruft.
4. **Store-Fotos zeigen keine der neuen Funktionen** (Gerät-Filter, Anleitung, RPE, Statistik-Umschalter, Körpermaße).
   Kein Fehler, aber vergeben: Vorschlag, `s-*-4` (Technik-Auswahl) oder ein sechstes Store-Foto durch Übungs-Seite mit
   „So geht's“ oder Statistik zu ersetzen.
5. **K1 Rest:** Verlauf im Kopf der Bezahlseite kommt aus dem Kern (Wunsch an den Kern: „spotlight“ ohne Verlauf);
   Übungsauswahl ohne getönte Kreise prüfen.
6. **Kern-Aufgabe (nicht in diesem Zweig):** Bezahlseite und Einstellungen gibt es nur auf Deutsch und Englisch
   (`Packages/PhotoCore/.../Resources` hat nur `de.lproj`, `en.lproj`). Entweder der Kern bekommt FR/ES/IT/PT/NL/PL,
   oder der Start bleibt auf DE/EN-Storefronts (Entscheidung b).
7. **Nr. 27 vorlegen:** Die Hevy-Lücken sind im Soll entschieden (6b). Ob die verbleibenden „später“-Punkte (über 400
   Übungen, Pause auf dem Sperrbildschirm, Teilen-Karten, mehr Programme, Watch, Health) Muss-Funktionen sind, muss der
   Prüfer bewerten (Abschnitt 6).
8. ~~Fotolauf vollständig~~ erledigt (Lauf 50051309321). ~~Video-Weg ehrlich machen~~ erledigt (`VideoHonesty`).
   ~~`PrivacyInfo` und Datenblatt für 1.0~~ erledigt. ~~Freigabetest Video im Soll festlegen~~ erledigt (`SOLL.md` 3a).
   ~~Hevy-Lücken im Soll eintragen~~ erledigt (`SOLL.md` 6b).

### (b) Braucht den Inhaber (Niels)

1. **Ja zu „Version 1.0 ohne KI-Foto-Prüfung“** (Frage `training-veroeffentlichung`, Punkt 4, Status weiter offen; die
   App ist so gebaut, das ist bisher eine Annahme).
2. **Datenschutzseite**: Vor- und Nachname, Anschrift und E-Mail (`docs/haltungscheck/privacy.html`, Platzhalter).
3. **Hilfeseite**: Support-E-Mail (`docs/haltungscheck/support.html`, deutsch und englisch).
4. **Name „Setfolio“**: Markenprüfung (DPMA, EUIPO, USPTO), App-Store-Namen reservieren, Domain (siehe unten).
5. **Preis bestätigen**: 2,99 €/Monat und 21,99 €/Jahr mit 7 Tagen gratis (Annahme vom 14.12.). Das Abo schaltet in
   1.0 nur mehr Routinen und eigene Übungen frei; alle neuen Funktionen dieser Runde sind gratis.
6. **App Store Connect**: App-Eintrag, Name und Untertitel aus `store/*.md`, beide Abos in einer Gruppe, Kategorie
   Gesundheit & Fitness, Datenschutz-Etikett „Keine Daten erfasst“ für 1.0 (passt jetzt zu `PrivacyInfo.xcprivacy`),
   Datenschutz- und Support-URL, Altersfreigabe passend zu „ab 16“, Händler-Angaben (DSA), Prüfhinweise für Apple.
7. **Vergleich mit Hevy** (Nr. 12) beauftragen oder „Marktversuch, Vorsprung ungeprüft“ beschließen und in
   `docs/PORTFOLIO.md` eintragen, dazu den Status der App dort festlegen.
8. **Video-Freigabetest** (`SOLL.md` 3a): echte Test-Videos (mindestens 36 plus Fallen, eigene oder mit schriftlichem
   Einverständnis) und eine Trainerin oder einen Trainer für die richtigen Antworten und die Zielwinkel (`APP.md`
   „Tabelle Zielwinkel“, Ablaufdatum 2027-05-31). Keine KI-Kosten. Ausweg, falls das zu lange dauert: 1.0 als reines
   Tagebuch, Technik-Reiter erst mit 1.1.
9. **Ja zum Einreichen**.

Für 1.0 nicht mehr nötig (erst wieder mit 1.1): Rechtsfrage zur Übertragung von Körperfotos in die USA, Modellwahl
mit Zahlen (Nr. 25, 36d), bezahlter Freigabe-Lauf des KI-Bausteins.

### (c) Braucht einen Test am echten iPhone (TestFlight 10, Lauf 50042633361)

1. Testkauf in der Sandbox: Probezeit, angezeigter Preis gleich Abbuchung, Datum der ersten Abbuchung, Abbrechen,
   Wiederherstellen, Kündigen über Ich → Einstellungen (A3, A4, A6).
2. Bezahlseite erscheint genau einmal nach dem ersten gespeicherten Training und nicht vorher, auch wenn man zuerst
   die Technik prüft (A1, V4).
3. Pausen-Uhr: im Hintergrund richtig, Mitteilung mit Ton, Vibration am Ende, ±15 s, überspringen, **eigene Pause je
   Übung** und Rückschreiben in die Routine (P5, X3).
4. Laufendes Training mit laufender Pause: App ganz beenden, neu öffnen, alles noch da, Pausen-Uhr auch (P12).
5. **Kein Foto-Weg erreichbar:** alle „Technik prüfen“-Knöpfe (Training, Übungs-Seite, Fehlerbilder, Ich) führen nur
   zur Video-Auswahl; im Flugmodus funktioniert die ganze App (zeigt, dass nichts übertragen wird; A17, Datenblatt).
6. Video aufnehmen (Kamera- und Mikrofon-Frage), Video aus der Mediathek, Selbstauslöser-Video; Auswertung mit echten
   Menschen (Erkennung, „nicht erkannt“, Wiederholungen zählen, Unterarmstütz mit durchhängender Hüfte); danach
   Fehlerbilder-Seite und Technik-Reiter: kein Grün, Grenz-Satz sichtbar.
7. VoiceOver und größte Schrift bedienen, nicht nur ansehen (Nr. 10, A19); Dunkelmodus; neue Bildschirme (Körpermaße,
   Statistik-Umschalter, RPE-Chips, „So geht's“) bei größter Schrift.
8. CSV teilen (mit RPE-Spalte), Sprache wechseln, kg/lb wechseln (auch Körpermaße in Zoll), „Alle Daten löschen“
   (löscht auch alle Körpermaße).
9. Update über eine bestehende Installation (TestFlight 5 oder älter) mit gefülltem Tagebuch, altem Trainings-Entwurf,
   Routinen ohne Pause je Übung und Körpergewicht ohne Art, ohne Datenverlust (Nr. 9; die Tests decken nur das Lesen ab).
10. Kurze Durchsicht durch den Inhaber (etwa 20 Minuten, Handbuch Schritt 10).

## 6. Lücken gegenüber dem Branchenführer Hevy (Messlatte Nr. 27)

Grundlage: `LEITBILD.md` Abschnitte 2 und 3 (Recherche aus Suchauszügen und Hilfe-Texten, Hevy selbst nicht bedient),
`SOLL.md` 6b (Entscheidung je Lücke) und der Quelltext am Stand `ac06d049`.

| Hevy (laut Leitbild) | Setfolio heute | Stand der Lücke |
| --- | --- | --- |
| Anleitung je Übung | Karte „So geht's“ auf der Übungs-Seite für alle 120 Übungen, 8 Sprachen, mit häufigem Fehler und Sicherheitshinweis wo nötig (`ExerciseHowTo`, Tests) | **geschlossen** |
| Filter nach Gerät und Muskel | Muskel- und Gerät-Filter, mit Suche kombinierbar (Test) | **geschlossen** |
| über 400 Übungen | 120 Übungen plus eigene | **teilweise** (von 61 auf 120; Soll: „später“) |
| RPE je Satz (einschaltbar) | Anstrengung (RPE) 6–10 je Satz, Standard aus, in Tabelle, Verlauf und CSV, „Steigern?“ nutzt sie | **geschlossen** |
| Pausen-Uhr je Übung einstellbar | im Training und im Routinen-Editor, Supersatz-Regel, Rückschreiben in die Routine (Tests) | **geschlossen** |
| Pausen-Uhr auf dem Sperrbildschirm (Anzeige, Abhaken) | nur die Mitteilung am Ende | offen (Soll: „später“, braucht Live-Aktivität) |
| Körpermaße (mehrere) | Körpergewicht, Körperfett, Taille, Brust, Hüfte, Oberarm, Oberschenkel mit Verlauf (Tests) | **geschlossen** |
| Statistik: Volumen, Dauer, Wiederholungen, Muskel-Verteilung, Maße | Umschalter Volumen · Dauer · Wdh. · Trainings je Woche, Sätze je Muskelgruppe, Rekorde, Maße mit Verlauf | **geschlossen** |
| Fotos am gespeicherten Training (bis 3) | fehlt | bewusst weggelassen (Soll: „nie“, keine Körperbewertung) |
| Teilen-Karten nach dem Training | fehlt; Teilen nur als CSV | offen (Soll: „später“) |
| 26 fertige Programme | 6 Einsteiger-Pläne | offen (Soll: „später“, fachliche Prüfung nötig) |
| Plan-Generator (Pro) | fehlt | bewusst weggelassen (Soll: „nie“, Überlastungsgefahr) |
| Uhr-App, Apple Health | fehlt | offen (Soll: „später“, Health braucht neues Datenblatt) |

**Ergebnis:** 6 von 13 Lücken geschlossen, 1 teilweise, 2 bewusst weggelassen, 4 auf „später“. Alle Lücken haben jetzt
eine Entscheidung mit Grund im Soll (Blocker a8 der zweiten Runde erledigt). Ob die „später“-Punkte Muss-Funktionen im
Sinn von Nr. 27 sind, entscheidet der Prüfer. Bewusst weggelassen und im Soll begründet: Konto, sozialer Strom,
Sichtbarkeit von Trainings. Wo Setfolio mehr bietet: kein Konto, Verlauf und Diagramme ohne Zeitgrenze gratis,
„Steigern?“ mit Begründung (jetzt auch mit RPE), Video-Technik-Prüfung auf dem iPhone mit ehrlicher Grenze. Ob das
die Lücken aufwiegt, zeigt erst der Vergleich nach Nr. 12.

## 7. In dieser Runde direkt geändert (nur Text, kein Swift, nicht committet)

| Datei | Änderung | Grund |
| --- | --- | --- |
| `FREIGABE.md` | neu bewertet am Code-Stand `ac06d049` mit Fotos aus `a3dd2839` | Auftrag |
| `store/pruefen.py` → `store/*.md` (8 Sprachen, neu erzeugt, alle Apple-Grenzen eingehalten) | Bibliothek: „Filter nach Muskelgruppe **und Gerät**, je Übung eine kurze Anleitung“; Pausen-Uhr: „die Pausenzeit stellst du je Übung ein“; Technik: neuer Punkt „Grenze: Das Video zeigt nur Winkel aus einem Blickwinkel. Einen runden Rücken oder einknickende Knie erkennt es nicht.“ | Store-Text war älter als der Bau (Gerät-Filter, Anleitung, Pause je Übung fehlten); Grenz-Satz wie in der App (A12, Nr. 37: Store sagt nicht mehr als die App) |
| `docs/haltungscheck/privacy.html` | Stand 17.12.; Tagebuch nennt RPE und **Körpermaße** (Gewicht, Körperfett, Umfänge) statt nur Körpergewicht; „Alle Daten löschen“ ebenso; englische Fassung „body measurements“ | neue Daten im Tagebuch (alle nur auf dem iPhone, `deleteAll` löscht `BodyMeasure` ganz) |
| `docs/haltungscheck/support.html` | „Technik-Check ungenau?“ sprach vom Fotografieren und vom Beschreibungsfeld (gibt es in 1.0 nicht) → Filmen von der Seite, Grenz-Satz; „Winkel wirken falsch?“ ohne „Foto von vorn“ und ohne KI, dafür „nicht gut genug zu erkennen → keine Gradzahlen, Tipp“; Pause je Übung erklärt; „Körpermaße“ statt „Körpergewicht“ beim Löschen | Text beschrieb den Foto-Weg, den 1.0 nicht hat; neue Funktionen |
| `SOLL.md` Abschnitt 9 | Punktzahl auf diese Runde nachgezogen | Blocker a9 der zweiten Runde |

Nicht geändert (Swift bzw. App-Texte, Sache des App-Strangs): `picker.last` im Englischen und das Dezimalzeichen
(Blocker a2).

## Namens-Vorprüfung „Setfolio“ (16.12.2026, Websuche, keine Rechtsprüfung)
- Kein Treffer für „Setfolio“ als App, Produkt oder Marke (Suchen „"Setfolio" app“, „"Setfolio" trademark OR workout OR fitness“).
- Nächste Treffer: **FITFOLIO** (US-Marke, Arbeitshefte zu Fitness/Ernährung, https://trademarks.justia.com/975/04/fitfolio-97504570.html) – anderes Wort, andere Ware;
  **Setio** (Trainings-Tagebuch im App Store, Sätze + Pausen-Uhr, https://apps.apple.com/app/setio/id6760195855) – ähnlicher Klang im selben Feld, Verwechslungsgefahr gering bis mittel.
- Offen vor dem Einreichen: EUIPO/DPMA-Suche (Klassen 9, 41, 42), App-Store-Namensreservierung in App Store Connect (Inhaber), Domain.
