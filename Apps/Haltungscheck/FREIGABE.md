# Freigabe-Selbstprüfung: Setfolio (App-Ordner Haltungscheck)

Stand: 16.12.2026 (zweite Runde) · Zweig `claude/training-leitbild` · **Code-Stand `6a918a2f`** (letzter Code-Commit;
danach nur Unterlagen und Fotos bis `a93a6678`) · Prüflauf CI 49798952916 grün mit 72 Tests · TestFlight 5 (Lauf
49830987265) · Maßstab: `docs/MESSLATTE.md` **Fassung 3.2** auf `claude/project-thread-cznay1`, Freigaberegel
**Fassung 3.1 Nr. 11** (ergänzt um Nr. 12, 24, 27, 30, 35–40) · Soll: `SOLL.md` Abschnitte 3 und 5–7b und Anhang 1c.

**Art der Bewertung:** Selbstbewertung des App-Strangs, also **vorläufig** (gilt erst nach unabhängiger Gegenprüfung).
Grundlage: Quelltext und Tests (gelesen), Texte in `Resources/*.lproj`, `store/*.md`, `docs/haltungscheck/*.html`,
`Resources/PrivacyInfo.xcprivacy` und die Bildschirmfotos `docs/screenshots/Haltungscheck-*.jpg` (angesehen). Kein
iPhone, kein Testkauf, kein Video-Lauf mit echten Menschen.

**Was sich seit der ersten Runde (Code-Stand `60f08ea1`, 75,6 / 56,7 Punkte) geändert hat:**
- Commit `58efea90` hat die Blocker (a) 1–6 und 9 behoben: „Letztes Mal“ und Startwerte nach Satz-Art
  (`LogMath.previousSet`, Tests `testPreviousSetMatchesByKind`, `testRoutineStartIgnoresWarmupsLikeFocusRow`),
  Überschrift der Bezahlseite, „Schätzungen“ statt „Messungen“ (8 Sprachen), ehrlicher Datenschutz-Satz, Pausen-Uhr
  übersteht Neustart (Test `testDraftAndRestTimerSurviveRestart`), `PrivacyInfo` mit „Sonstige Nutzerinhalte“,
  keine Verläufe mehr in app-eigenen Bildschirmen, keine getönten Quadrate auf den Training-Kacheln.
- Commit `6a918a2f`: **Version 1.0 ohne KI-Foto-Prüfung** (`Sources/Features.swift`, `aiPhotoCheckRelease = false`).
  Jeder Weg zu Kamera-Foto, Selbstauslöser-Foto und Standbild an die KI ist verborgen (`RootView.swift:159`, `:196–206`,
  `:233`, `:333–352`, `VideoReportView.swift:79–85`, `:190–201`); die Video-Prüfung auf dem iPhone bleibt. Gratis-KI-Checks 0,
  Bezahlseite und Preis-Hinweis ohne KI-Checks (Tests in `Tests/FeatureSwitchTests.swift`), Store-Texte, Kamera-Text
  und `privacy.html` angepasst. Geprüft: Der einzige Netzaufruf der App liegt im Kern (`AnalysisClient`) und wird nur
  aus dem Foto-Ablauf (`ScanFlow.swift:665`) aufgerufen, der mit ausgeschaltetem Schalter nicht erreichbar ist.
  Das ist laut `koordination/projektseite/fragen/training-veroeffentlichung.json` (cznay1) eine **Annahme**; die
  Antwort des Inhabers ist offen.

**Wichtig zu den Fotos vom 16.12. 15:17 (Commit `554df277`): Der Fotolauf war unvollständig.** Nur 17 Fotos sind neu;
die übrigen stammen aus dem Lauf vom 13:48 (Code-Stand `60f08ea1`, also vor beiden Commits) oder vom 15.12. Belege
dafür beim Ansehen:
- `9-bezahlseite` zeigt noch die alte Überschrift „Mehr Routinen und Technik-Checks für deine 3 Übungen“ und
  „KI-Technik-Checks“ (das neue `bezahlseite-groesste-schrift` zeigt richtig „Mehr Routinen und eigene Übungen“).
- `s-en-2`, `s-es-2`, `s-pl-2`, `s-pt-2` zeigen noch den alten Vorwert-Fehler („Last time 40 kg × 10“ bei 65 kg);
  `s-de-2`, `s-fr-2`, `s-it-2`, `s-nl-2` sind neu und richtig („Letztes Mal 65 kg × 8“).
- `s-en-4`, `s-es-4`, `s-pl-4`, `s-pt-4` (vom 15.12.) zeigen „Take photo“, also eine Funktion, die es in 1.0 nicht
  gibt; `s-de-4`, `s-fr-4`, `s-it-4`, `s-nl-4` und `7-uebung-waehlen` zeigen richtig nur „Video aufnehmen oder wählen“.
- `s-de-5`, `s-fr-5`, `s-it-5`, `s-nl-5` zeigen noch „Foto oder Video, Winkel und Hinweise“ und getönte Quadrate;
  `3-training`, `s-en-5`, `s-es-5`, `s-pl-5`, `s-pt-5` sind neu und richtig („Video, Winkel auf dem iPhone“, freie Symbole).

Deshalb stehen unten wieder zwei Zahlen: **mit Fotos** (ältere Fotos zählen, wenn sich der gezeigte Bildschirm seit
ihrem Stand nachweislich nicht geändert hat) und **streng** (nur die 17 Fotos aus `554df277` zählen).

---

## Kurzurteil

**Noch nicht freigabereif**, weil (Einzelheiten in Abschnitt 5):

1. Die Punktzahl liegt bei **76,0** (mit Fotos) bzw. **66,7** (streng), also unter 85.
2. **6 von 13 Pflichtpunkten** sind nur „teilweise“ belegt (P3, P5, P6, P8, P11, P12), meist weil Fotos oder der
   Rundgang am iPhone fehlen. Den echten Fehler (Vorwert, P4) gibt es nicht mehr.
3. Die Sperrpunkte **A1, A4, A12, A19 und A20** sind nicht voll erfüllt (streng auch A3). **Neuer Befund zu A12:**
   Der Video-Weg zeigt nach Videos ohne Abweichung grün „Keine offenen Fehler“ und markiert Video-Schätzungen als
   „Sicher gesehen“; den Hinweis, dass das Video keinen runden Rücken erkennt, sieht man in 1.0 nicht mehr.
4. Der Freigabetest des Bausteins Technik **entfällt für den KI-Teil**, aber nicht für die Video-Prüfung: Auch sie
   kann „Entwarnung bei durchhängender Hüfte“ oder eine Auswertung trotz falscher Person geben. Mit echten Videos ist
   sie nie geprüft worden.
5. Der Fotolauf vom 15:17 war unvollständig. **12 der 40 App-Store-Fotos zeigen einen alten Stand**, 4 davon die
   KI-Foto-Funktion, die es in 1.0 nicht gibt.
6. Es fehlen der **Vergleich mit Hevy** (Nr. 12) oder ein Beschluss „Marktversuch“, der Rundgang am Gerät, eine
   unabhängige Gegenprüfung und das **Ja des Inhabers** (auch zur Annahme „1.0 ohne KI-Foto-Prüfung“).

**Was für 1.0 entfällt** (weil kein Foto und keine Angabe das iPhone verlässt): A21 (Zustimmung vor dem KI-Dienst),
Nr. 24 und 25 (Direktvergleich mit allgemeiner KI, Modellwahl), Nr. 36d (bezahlter Messlauf), der KI-Teil des
Freigabetests (verdeckter Fotosatz 4 × 20), die Rechtsfrage zur Übertragung in die USA, die Fragen 1–3 des Datenblatts
(Abfangtest der Foto-Felder) als Freigabebedingung. Alles das gilt wieder, sobald 1.1 den Schalter einschaltet.

---

## 1. Messlatte Teil A (Sperrpunkte mit ⛔)

Legende: **erfüllt** / **teilweise** / **offen** / **entfällt für 1.0**. „Code“ = im Quelltext gelesen, „Test“ =
Unit-Test im grünen Prüflauf 49798952916, „Foto neu“ = Foto aus `554df277`, „Foto alt“ = älteres Foto, dessen Bildschirm
sich seitdem nicht geändert hat.

| Nr. | Status | Beleg und Begründung |
| --- | --- | --- |
| A1 ⛔ | teilweise | Code: Bezahlseite erst nach dem ersten gespeicherten Training, genau einmal (`RootView.swift`, Schlüssel `satzbuch.paywallAfterFirst`); Eintragen, Verlauf und Video-Prüfung ohne Grenze. Kein Rundgang auf dem Gerät, kein Foto vom Ablauf |
| A2 | teilweise | Code: Der Kern zeigt den Preis unter der letzten Fragebogen-Frage (`OnboardingFlow.swift:156–163`), für 1.0 mit eigenem Text „Mehr Routinen und eigene Übungen mit Premium …“ (`Recipe.swift` `kernTexts`, Test `testNoFreeAIChecksWithoutPhotoCheck`). Foto fehlt: `1-fragebogen` zeigt Frage 3, nicht die letzte. (Erste Runde „offen“: zu streng, der Kern-Hinweis war übersehen) |
| A3 ⛔ | erfüllt (mit Fotos) / teilweise (streng) | Foto alt `9-bezahlseite`: Preis, Zeitraum, „7 Tage kostenlos testen“, Datum der ersten Abbuchung, Schließen-Kreuz, „Käufe wiederherstellen“ (dieser untere Teil kommt aus dem Kern und ist unverändert; die Überschrift auf dem Foto ist veraltet). Foto neu `bezahlseite-groesste-schrift`: Überschrift neu, Kreuz, Preis im Knopf; Abbuchungstag und Wiederherstellen dort nicht im Bild. Beispielpreise, kein Store-Preis |
| A4 ⛔ | teilweise | Code: nur Jahres- und Monatsabo, kein Wochenabo, Bezahlseite von selbst nur einmal. Ob angezeigter und abgebuchter Preis gleich sind, zeigt erst ein Testkauf (Nr. 10). Preise in App Store Connect nicht angelegt |
| A5 | erfüllt | Code: keine weiteren Kaufstellen, keine Wartezeit; Gratis-KI-Zähler in 1.0 aus (`freeScans` 0) |
| A6 | teilweise | Code: „Abo verwalten oder kündigen“ unter Ich → Einstellungen (Kern `CoreSettingsView.swift:149–158`). Kein Foto (Belegfoto 5 fehlt) |
| A7 | teilweise | Für 1.0 ist das Ergebnis der Video-Bericht: Spanne „Geschätzt etwa 75–85°, Ziel etwa …“, auf 5° gerundet (`VideoReportView.swift:225–229`, `video.head.d`). **Kein Foto vom Video-Bericht.** Gespeicherte Video-Ergebnisse tragen fest `confidence: "high"` (`VideoReportView.swift:235`, `:240`) und erscheinen auf der Fehlerbilder-Seite als „Sicher gesehen“ (`Shared.swift:166`). Das Foto `4-ergebnis` zeigt den KI-Weg, den es in 1.0 nicht gibt |
| A8 | erfüllt | Foto neu `s-de-2`: „Steigern? Letztes Mal alle 3 Sätze mit mind. 8 Wdh. bei 65 kg geschafft“; Video: Abweichung mit Ist- und Zielspanne (Code) |
| A9 | teilweise | Video-Auswertung läuft mit Apples Bilderkennung auf dem Gerät, Ergebnisse werden gespeichert. Nie gemessen, ob dasselbe Video zweimal dasselbe Ergebnis gibt (`kennzahlen.md`) |
| A10 | teilweise | Code: „Im Video war die Person nicht gut genug zu erkennen“ mit Aufnahme-Tipp (`VideoReportView.swift:76–85`). Kein Foto, keine echten Fehlvideos gelaufen |
| A11 | teilweise | Sätze im laufenden Training und im Tagebuch bearbeiten (Foto neu `s-de-2`: „Alle Sätze bearbeiten“); Technik: andere Übung wählen, neu filmen. Die KI-Wege (Beschreibung, Rückfrage) entfallen für 1.0. Kein Rundgang-Beleg |
| A12 ⛔ | teilweise, **Befund** | Texte jetzt richtig „Schätzungen“, Tests zu Nr. 37/38 vorhanden. **Befund:** (1) Fehlerbilder-Seite zeigt nach Videos ohne Abweichung grün „Keine offenen Fehler. Prüfe eine weitere Übung!“ (`FaultsView.swift:41–46`, `faults.none`), und „Behoben“ mit grünem Haken. Das ist eine Entwarnung aus 2D-Winkeln, die einen runden Rücken nicht sehen können (Sperrfehler 1 im Soll Anhang 1c). (2) Video-Fehlerbilder stehen als „Sicher gesehen“ da (siehe A7). (3) In 1.0 ist die Karte mit dem Satz „… zeigt geschätzte Winkel, aber keine Ursachen wie runden Rücken oder einknickende Knie“ ausgeblendet (`VideoReportView.swift:190–201`); der Bericht sagt nur noch „gilt nur für diesen Blickwinkel“. (4) Durchhängende Hüfte im Unterarmstütz misst das Video (Test `testSaggingPlankFoundAnywhereInVideo`), mit echten Videos nie geprüft |
| A13 | teilweise | Code: Video „Auf deinem iPhone aus dem Video geschätzt, auf 5 Grad gerundet“, Verlauf „(iPhone-Schätzung)“, 1-Wdh.-Maximum „geschätzt (Epley)“. Für 1.0 kein Foto dieser Stellen (`4-ergebnis` zeigt den KI-Weg) |
| A14 | erfüllt | Foto neu `s-de-2`: „Heute 70 kg probieren“ |
| A15 | erfüllt (mit Fotos) / teilweise (streng) | Foto alt `s-de-1-verlauf` (Wochen-Serie, Karten nach Datum; Bildschirm seit `60f08ea1` unverändert); Erinnerungen in den Einstellungen (Code) |
| A16 | erfüllt | Rechnet auf dem Gerät: Volumen, Rekorde, Epley, Scheibenrechner, Aufwärmsätze, „Steigern?“ (Tests; Foto neu `s-de-2`); CSV-Export ohne Abo. Nr. 24 (Direktvergleich mit allgemeiner KI) entfällt für 1.0, weil die App keine KI-Auswertung anbietet. **Auslegung**, der Prüfer muss sie bestätigen |
| A17 | teilweise | Ehrlich und überall gleich: „Die App überträgt keine Fotos oder Videos“ (Store, `privacy.html`, `me.footer.video`, Kamera-Text); Foto neu `s-de-4`: „Das Video bleibt auf deinem iPhone …“; Export frei. Teilweise, weil (1) `PrivacyInfo.xcprivacy` weiterhin „Fotos oder Videos“ und „Sonstige Nutzerinhalte“ als **erfasst** meldet, was für 1.0 nicht stimmt und dem Satz in der App widerspricht, (2) das Datenblatt in `APP.md` (Zeilen 52–72) und der Kopf von `APP.md` (Zeile 8, Zeile 21: „3 KI-Foto-Checks“) noch den Foto-Weg beschreiben, (3) kein Test prüft, dass bei ausgeschaltetem Schalter keine Anfrage hinausgeht |
| A21 ⛔ | **entfällt für 1.0** | Kein Foto geht an einen KI-Dienst; der Zustimmungs-Bildschirm des Kerns ist nicht erreichbar. Gilt wieder ab 1.1 (Foto `3-zustimmung` vom 15.12. zeigt den Stand für dann) |
| A18 | erfüllt (mit Fotos) / teilweise (streng) | 5 Fragen; Ort und Tage bestimmen den Startplan (Foto alt `2-plan`), Erfahrung wählt den Einsteiger-Plan (`DiaryPlanView.swift:22`), Schmerzen lösen einen Hinweis aus. Die Erfahrung geht in 1.0 nicht mehr an eine KI, hat aber weiter sichtbaren Nutzen |
| A19 ⛔ | teilweise | Bau und 72 Tests grün; größte Schrift ohne Abschneiden (Foto neu `3c`, `bezahlseite-groesste-schrift`); dunkel nur Foto alt `10-training-dunkel`. Offen: Stufe-1-Rundgang, Absturzfreiheit am Gerät, Kern-Bildschirme (Bezahlseite, Einstellungen) nur Deutsch und Englisch bei 8 Store-Sprachen |
| A20 ⛔ | teilweise | Eigener Nutzen (Tagebuch plus Video-Technik), eigener Name, eigene Schriften, Farben und Texte. Kein Fotovergleich mit Schwester-Apps am heutigen Aussehen; Altersfreigabe in App Store Connect nicht gesetzt (App: ab 16). `APP.md` ist inzwischen auf „Bogen“ nachgezogen |

**Teil A** (20 Punkte zählen, A21 entfällt, höchstens 40): mit Fotos erfüllt 7 (A3, A5, A8, A14, A15, A16, A18),
teilweise 13 → 27 von 40 → **27,0 von 40**. Streng: erfüllt 4 (A5, A8, A14, A16), teilweise 16 → 24 von 40 → **24,0**.

## 2. Messlatte Teil B (Gruppe B3, Baustein Technik)

| Nr. | Status | Beleg |
| --- | --- | --- |
| B3.1 Aufnahme-Schablone | erfüllt (mit Fotos) / teilweise (streng) | Aufstell-Hilfe mit Video-Schritten (Foto neu `s-de-4`, `7-uebung-waehlen`: „So stellst du das Handy auf“), Selbstauslöser-Video mit Umriss (`TimerCamera.swift:6`, `:72`; Foto alt `4e-selbstausloeser` zeigt dieselbe Ansicht im Foto-Modus). Das durchscheinende letzte Foto in der Kamera entfällt für 1.0 |
| B3.2 Vergleich nebeneinander, Zeitstrahl mit Erinnerung | teilweise | Code: „Vorher und nachher“ mit Gelenkpunkten (`ProgressScreen.swift:226–229`, `:274`), auch für Video-Ergebnisse; Erinnerungen. Kein Foto |
| B3.3 Keine Gesamtnote, ab 16 | erfüllt (mit Fotos) / teilweise (streng) | Video: „Keine Note für dich, nur was du ändern kannst“ (`video.head.d`); Altersfrage „ab 16“; keine Note auf den Store-Fotos |
| B3.4 Keine medizinisch klingenden Messwerte ohne Einordnung | teilweise | Behoben: „Schätzungen aus 2D-Bildern, keine medizinischen Werte“ in 8 Sprachen. Rest: „Sicher gesehen“ an Video-Schätzungen (A7), kein Foto vom Video-Bericht |

**Teil B:** mit Fotos 6 von 8 → **15,0 von 20**. Streng: 4 von 8 → **10,0**.

## 3. Eigenes Soll (`SOLL.md`)

### Pflicht P1–P13

| Nr. | Status | Beleg |
| --- | --- | --- |
| P1 Menü Verlauf · Training · Ich, Start auf „Training“ | erfüllt | Foto neu `3-training` (Start auf Training, drei Plätze mit Wörtern) |
| P2 Leeres Training 1 Tipp, Routine 2 Tipps | erfüllt | Foto neu `3-training`: Kachel „Leeres Training“, Start-Knopf je Routine. Tipps am Gerät nicht gezählt |
| P3 Bibliothek ca. 60, Suche, Muskel-Filter, eigene (gratis 7) | teilweise | 61 Übungen, Suche, Muskel-Filter, Grenze 7 (Code, Tests). **Kein Foto der Übungs-Liste** |
| P4 Satz-Zeilen mit Vorwert, Satz-Art, Tipp übernimmt Vorwert | **erfüllt** (Befund behoben) | `LogMath.previousSet` ordnet Vorwert-Spalte, „Letztes Mal“ und Startwerte gleich nach Satz-Art zu (`ActiveWorkoutView.swift:291`, `:398`, `WorkoutSession.swift:85–95`); zwei neue Tests; Foto neu `s-de-2`, `s-fr-2`: Satz 1 mit 65 kg und „Letztes Mal 65 kg × 8“ passen zusammen |
| P5 Pausen-Uhr nach Haken, ±15 s, überspringen, Standard, Ton/Vibration | teilweise | Endzeit statt Zähler, Mitteilung, Standard, Haptik (Code). Pausen-Ring ohne Foto; Ton im Hintergrund nur am Gerät prüfbar |
| P6 Beenden → Speichern (Titel, Notiz, Gefühl 1–5) → Zusammenfassung | teilweise | Code (`FinishViews.swift`), Siegel jetzt einfarbig. Kein Foto |
| P7 Routinen in Ordnern, 6 Einsteiger-Pläne, gratis 3 | erfüllt | Foto neu `3-training` (Ordner „Plan 3×“, „Einsteiger-Pläne · gratis“); Test `testStarterPlansUseLibraryExercises` |
| P8 Übungs-Seite: Übersicht · Verlauf · Technik · Rekorde | teilweise | `LiftDetailView.swift:32`. Kein Foto |
| P9 Verlauf: Serie, Karten (Dauer, Volumen, Übungen, Rekorde) | erfüllt (mit Fotos) / teilweise (streng) | Foto alt `s-de-1-verlauf`, jetzt mit „Rekorde: 2“ / „Rekorde: 1“ (Mehrzahl-Fehler behoben) |
| P10 Ich: Kopf (Zahl, Wochenziel als Bögen), Statistik, Übungen, Kalender, Technik, Einstellungen | erfüllt | Soll ist nachgezogen (12-Wochen-Diagramm steht in Statistik). Foto neu `s-pt-3-ich`: Wochenziel-Bögen, „Treinos no total: 6“, alle Einträge |
| P11 Statistik: Volumen je Woche, Muskeln, Rekorde mit Datum, ganzer Zeitraum gratis | teilweise | Code (Zeiträume bis „Alles“, keine Abo-Sperre). Kein Foto |
| P12 Laufendes Training übersteht Schließen | teilweise | Lücke im Code geschlossen: Pausen-Endzeit wird mit dem Entwurf gespeichert und beim Start wieder aufgenommen (`WorkoutSession.swift:54–58`, `:62–66`), Tests `testDraftAndRestTimerSurviveRestart`, `testOldDraftWithoutRestFieldsDecodes`. Der Abnahme-Schritt „App beenden, neu öffnen“ ist nur am Gerät möglich |
| P13 DE + EN, Daten nur auf dem iPhone, CSV-Export | erfüllt | `check_strings.py`, 8 Sprachen (Test), CSV-Export (Test `testExportCSV`); in 1.0 verlässt gar nichts das iPhone |

### Vorsprung, Vermeiden, Aussehen

| Nr. | Status | Beleg |
| --- | --- | --- |
| V1 Technik-Reiter auf der Übungs-Seite | teilweise | Code: Reiter mit Video-Text für 1.0 (`LiftDetailView.swift:163–169`); kein Foto des Reiters |
| V2 „Steigern?“ mit Begründung | erfüllt | Tests; Foto neu `s-de-2` |
| V3 Kein Konto, Verlauf und Diagramme immer gratis | erfüllt | `hasAccess` nur bei Routinen und eigenen Übungen |
| V4 Bezahlseite erst nach Training 1, genau einmal | teilweise | Code; kein Rundgang |
| X1–X5 | erfüllt | Keine Netzaufrufe in `Sources/`, keine Schranke vor Eintragen oder Verlauf, Endzeit-Uhr, keine Versprechen „in X Wochen“, kein Vergleich mit anderen |
| K1 Kein KI-Standardmuster | teilweise | Verbessert: keine Verläufe mehr in app-eigenen Bildschirmen (nur noch Bildschirmfoto-Hilfsbilder), Training-Kacheln mit freiem Symbol (Foto neu `3-training`). Rest: Verlauf im Kopf der Bezahlseite (Kern „spotlight“, Foto neu `bezahlseite-groesste-schrift`), Übungsauswahl als Kachelraster mit Symbol im getönten Kreis (Foto neu `s-de-4`) |
| K2 Eigene Schriften, mindestens 3 Stufen | erfüllt | Plus Jakarta Sans, Outfit; auf allen neuen Fotos |
| K3 Eigenes Diagramm (Bögen statt Ring) | erfüllt | Soll ist auf „Bogen“ nachgezogen; Foto neu `s-pt-3`, `s-de-2` (Bögen je Training und je Satz) |
| K4 Zwei Markenzeichen auf dem Start | erfüllt (mit Fotos) / teilweise (streng) | Foto alt `s-de-1` |
| K5, K6 Abstand zu Hevy, Blindprüfung | erfüllt (an Entwürfen) | `entwuerfe/bewertung.md` |
| K7 Stil zentral | erfüllt | `Brand.swift`, `Recipe.swift` |
| K8 Leicht und modern | erfüllt | Neue Fotos hell, ein Akzent |

**Eigenes Soll:** mit Fotos P 20/26 · V 6/8 · X 10/10 · K 15/16 = 51 von 60 → **34,0 von 40**.
Streng (P9, K4 nur teilweise): P 19/26 · V 6/8 · X 10/10 · K 14/16 = 49 von 60 → **32,7**.

### Freigabetest (Soll Abschnitt 3 und Anhang 1c)

| Teil | Stand |
| --- | --- |
| Tagebuch (rechnet nur Eingetragenes) | durch Tests belegt (Volumen, Rekorde, Epley, Einheiten, Vorwert nach Satz-Art) |
| Technik, KI-Foto-Weg | **entfällt für 1.0** (nicht erreichbar). Gilt mit 1.1 wieder vollständig (verdeckter Fotosatz, mindestens 4 × 20) |
| Technik, Video-Weg: Sperrfehler (1) Entwarnung bei durchhängender Hüfte im Unterarmstütz bzw. rundem Rücken, (2) Auswertung trotz falscher Übung, mehrerer Personen oder Person nicht ganz im Bild, (3) Gradzahl ohne sichere Erkennung, (4) Tipp trotz Schmerzen | **nicht geprüft.** (3) durch Tests abgesichert, (4) über den Schmerz-Hinweis. (1) und (2) brauchen echte Test-Videos (Vorschlag: je Übung mindestens 5 saubere, 5 fehlerhafte und 5 Fallen-Videos, Antworten von einer Trainerin oder einem Trainer). Dazu der Befund aus A12 |
| Zielwert | für den Video-Weg im Soll noch nicht festgelegt (Anhang 1c spricht von Fotos) |

## 4. Punktzahl (Messlatte, Abschnitt „Punktzahl“)

| Teil | mit Fotos | streng (nur Fotos aus `554df277`) | erste Runde (`60f08ea1`) |
| --- | --- | --- | --- |
| Teil A (40) | 27,0 | 24,0 | 28,6 / 20,0 |
| Teil B3 (20) | 15,0 | 10,0 | 15,0 / 10,0 |
| Eigenes Soll (40) | 34,0 | 32,7 | 32,0 / 26,7 |
| **Summe** | **76,0** | **66,7** | 75,6 / 56,7 |

Stufe: **Grundniveau** (ab 70) mit Fotos; streng darunter. Teil A sinkt leicht, obwohl die Fehler behoben sind: Mit
dem Wegfall der KI-Foto-Prüfung belegt das Foto `4-ergebnis` A7 und A13 nicht mehr (es zeigt einen Weg, den 1.0 nicht
hat), und für den Video-Bericht gibt es noch kein Foto. Der neue A12-Befund kostet nichts zusätzlich, weil A12 schon
„teilweise“ war. Nach einem vollständigen Fotolauf mit den unten genannten neuen Fotos wären mit Fotos etwa 85–88
erreichbar; die Freigabe hängt aber an den Sperrpunkten, nicht an der Zahl.

### Freigaberegel Nr. 11, Punkt für Punkt

| Bedingung | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein** (76,0) |
| alle Pflichtpunkte bestanden | **nein** (P3, P5, P6, P8, P11, P12 teilweise) |
| kein offener Sperrpunkt | **nein** (A1, A4, A12, A19, A20 teilweise, streng auch A3; Nr. 27, Nr. 30 und die Fragen 4, 6, 7, 8, 29 aus Nr. 40 nicht geprüft; Nr. 24 entfällt für 1.0) |
| kein Sperrfehler im Freigabetest, Mindestleistung erreicht | **nicht geprüft** (Video-Weg); KI-Teil entfällt für 1.0 |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **nein**: Rundgang fehlt; Datenblatt in `APP.md` und `PrivacyInfo.xcprivacy` beschreiben noch den Foto-Weg |
| Vergleich mit der stärksten Alternative (Hevy) oder Ausnahme nach Nr. 12 | **nein** (`docs/PORTFOLIO.md`: Haltungscheck „ruht“, Trainings-Tagebuch „Status offen“) |
| Erlebnis-Kennzahlen N2, F1, G4 | nicht gemessen |
| Ja des Inhabers | fehlt (auch zur Annahme „1.0 ohne KI-Foto-Prüfung“) |

## 5. Blocker vor dem Einreichen

### (a) Hier im Code oder Text behebbar (App-Strang)

1. **Fotolauf vollständig wiederholen** (alle Teile, ohne Auswahl) und danach jedes `s-*`-Foto ansehen. Heute zeigen
   12 der 40 Store-Fotos einen alten Stand: `s-en/es/pl/pt-2` (Vorwert-Fehler), `s-en/es/pl/pt-4` („Take photo“,
   Funktion nicht in 1.0, Apple 2.3.3), `s-de/fr/it/nl-5` („Foto oder Video“). Dazu `9-bezahlseite` (alte Überschrift).
2. **Video-Weg ehrlich machen (A12, Sperrfehler 1, Nr. 37):**
   - Fehlerbilder-Seite: für Video-Ergebnisse kein grünes „Keine offenen Fehler“ und kein „Behoben“ mit grünem Haken,
     sondern „Keine Winkel außerhalb des Ziels in diesem Blick“ (`FaultsView.swift:41–46`, `faults.none`, `faults.fixed`).
   - Video-Fehlerbilder nicht als „Sicher gesehen“ speichern bzw. anzeigen (`VideoReportView.swift:235`, `:240`;
     Anzeige `Shared.swift:166`, `TechniqueResultView.swift:431`).
   - Den Satz „Das Video erkennt keinen runden Rücken und keine einknickenden Knie“ in 1.0 immer zeigen (heute nur in
     der ausgeblendeten KI-Karte `video.ai.body`), auch auf der Übungs-Seite im Reiter Technik.
   - Dazu ein Test, der für ein Video ohne Abweichung prüft, dass keine Ansicht eine Entwarnung zeigt.
3. **Datenschutz-Datei und Datenblatt für 1.0:** `PrivacyInfo.xcprivacy` für 1.0 ohne erfasste Datenarten (dann
   Etikett „Keine Daten erfasst“), für 1.1 zurück; im Kommentar von `Features.swift` als Rückdreh-Punkt nennen.
   `APP.md` Kopf (Zeile 8, Zeile 21 „3 KI-Foto-Checks“) und Datenblatt mit Vermerk „Version 1.0: nichts wird
   übertragen“. Ein Test, dass mit ausgeschaltetem Schalter keine Anfrage an den Vermittler geht (`DataSheetTests`
   fängt Anfragen schon ab).
4. **Belegfotos ergänzen** (`screenshots.txt`): Video-Bericht (ganzes Ergebnis, mit und ohne Abweichung, und „nicht
   erkannt“), letzter Fragebogen-Schritt mit Preis (A2), Übungs-Liste mit Suche und Filter (P3), Übungs-Seite mit
   den vier Reitern (P8, V1), Speichern und Zusammenfassung (P6), Pausen-Ring (P5), Statistik (P11), Einstellungen mit
   „Abo kündigen“ (A6), Fehlerbilder-Seite, Vorher/Nachher (B3.2).
5. **Freigabetest für den Video-Weg im Soll festlegen** (Anhang 1c gilt für Fotos): Fälle, Zielwert, Herkunft der
   richtigen Antworten; Test-Videos sammeln.
6. **K1 Rest:** Verlauf im Kopf der Bezahlseite kommt aus dem Kern (Wunsch an den Kern: „spotlight“ ohne Verlauf);
   Übungsauswahl ohne getönte Kreise prüfen.
7. **Kern-Aufgabe (nicht in diesem Zweig):** Bezahlseite und Einstellungen gibt es nur auf Deutsch und Englisch.
   Entweder der Kern bekommt FR/ES/IT/PT/NL/PL, oder der Start bleibt auf DE/EN-Storefronts (Entscheidung b).
8. **Lücken gegenüber Hevy (Nr. 27)**: siehe Abschnitt 6; jede Lücke im Soll als „jetzt / später / nie“ mit Grund eintragen.
9. **Unterlagen:** `SOLL.md` Abschnitt 9 (Punktzahl) auf diese Runde nachziehen. Store-Texte für en-US/en-GB
   optional „weight“ statt „kg“ (nur über `store/pruefen.py`).

### (b) Braucht den Inhaber (Niels)

1. **Ja zu „Version 1.0 ohne KI-Foto-Prüfung“** (Frage `training-veroeffentlichung`, Punkt 4, Status offen; die App
   ist so gebaut, das ist bisher eine Annahme).
2. **Datenschutzseite**: Vor- und Nachname, Anschrift und E-Mail (`docs/haltungscheck/privacy.html`, Platzhalter).
3. **Hilfeseite**: Support-E-Mail (`docs/haltungscheck/support.html`, deutsch und englisch).
4. **Name „Setfolio“**: Markenprüfung (DPMA, EUIPO, USPTO), App-Store-Namen reservieren, Domain (siehe unten).
5. **Preis bestätigen**: 2,99 €/Monat und 21,99 €/Jahr mit 7 Tagen gratis (Annahme vom 14.12.). Das Abo schaltet in
   1.0 nur noch mehr Routinen und eigene Übungen frei; ob das den Preis trägt, ist eine Frage für den Inhaber.
6. **App Store Connect**: App-Eintrag, Name und Untertitel aus `store/*.md`, beide Abos in einer Gruppe, Kategorie
   Gesundheit & Fitness, Datenschutz-Etikett „Keine Daten erfasst“ für 1.0 (siehe a3), Datenschutz- und Support-URL,
   Altersfreigabe passend zu „ab 16“, Händler-Angaben (DSA), Prüfhinweise für Apple.
7. **Vergleich mit Hevy** (Nr. 12) beauftragen oder „Marktversuch, Vorsprung ungeprüft“ beschließen und in
   `docs/PORTFOLIO.md` eintragen, dazu den Status der App dort festlegen.
8. **Video-Freigabetest**: Test-Videos mit echten Menschen erlauben (keine KI-Kosten, nur Zeit) und eine Trainerin oder
   einen Trainer die Zielwinkel gegenlesen lassen (`APP.md` „Tabelle Zielwinkel“, Ablaufdatum 2027-05-31). Ausweg,
   falls das zu lange dauert: 1.0 als reines Tagebuch, Technik-Reiter erst mit 1.1.
9. **Ja zum Einreichen**.

Für 1.0 nicht mehr nötig (erst wieder mit 1.1): Rechtsfrage zur Übertragung von Körperfotos in die USA, Modellwahl
mit Zahlen (Nr. 25, 36d), bezahlter Freigabe-Lauf des KI-Bausteins.

### (c) Braucht einen Test am echten iPhone (TestFlight 5, Lauf 49830987265)

1. Testkauf in der Sandbox: Probezeit, angezeigter Preis gleich Abbuchung, Datum der ersten Abbuchung, Abbrechen,
   Wiederherstellen, Kündigen über Ich → Einstellungen (A3, A4, A6).
2. Bezahlseite erscheint genau einmal nach dem ersten gespeicherten Training und nicht vorher, auch wenn man zuerst
   die Technik prüft (A1, V4).
3. Pausen-Uhr: im Hintergrund richtig, Mitteilung mit Ton, Vibration am Ende, ±15 s, überspringen (P5, X3).
4. Laufendes Training mit laufender Pause: App ganz beenden, neu öffnen, alles noch da, Pausen-Uhr auch (P12).
5. **Kein Foto-Weg erreichbar:** alle „Technik prüfen“-Knöpfe (Training, Übungs-Seite, Fehlerbilder, Ich) führen nur
   zur Video-Auswahl; im Flugmodus funktioniert die ganze App (zeigt, dass nichts übertragen wird).
6. Video aufnehmen (Kamera- und Mikrofon-Frage), Video aus der Mediathek, Selbstauslöser-Video; Auswertung mit echten
   Menschen (Erkennung, „nicht erkannt“, Wiederholungen zählen, Unterarmstütz mit durchhängender Hüfte).
7. VoiceOver und größte Schrift bedienen, nicht nur ansehen (Nr. 10, A19); Dunkelmodus.
8. CSV teilen, Sprache wechseln, kg/lb wechseln, „Alle Daten löschen“.
9. Update über eine bestehende Installation mit gefülltem Tagebuch und altem Trainings-Entwurf (ohne Pausen-Felder),
   ohne Datenverlust (Nr. 9, Test `testOldDraftWithoutRestFieldsDecodes` deckt nur das Lesen ab).
10. Kurze Durchsicht durch den Inhaber (etwa 20 Minuten, Handbuch Schritt 10).

## 6. Lücken gegenüber dem Branchenführer Hevy (Blocker a8, Messlatte Nr. 27)

Grundlage: `LEITBILD.md` Abschnitte 2 und 3 (Recherche aus Suchauszügen und Hilfe-Texten, Hevy selbst nicht bedient)
und der Quelltext. Ehrlich gezählt, ohne Bewertung, ob die Lücke Kunden stört.

| Hevy (laut Leitbild) | Setfolio heute | Art der Lücke |
| --- | --- | --- |
| über 400 Übungen, Filter nach Gerät und Muskel, Anleitung je Übung | 61 Übungen, Filter nur nach Muskel, keine Anleitung (der Reiter heißt „Technik“ statt „Anleitung“) | Umfang |
| RPE je Satz (einschaltbar) | fehlt | Funktion |
| Pausen-Uhr je Übung einstellbar; Anzeige und Abhaken auf dem Sperrbildschirm | nur ein Standard für alle Übungen plus ±15 s; auf dem Sperrbildschirm nur die Mitteilung am Ende | Funktion |
| Körpermaße (mehrere) | nur Körpergewicht | Funktion |
| Statistik: Volumen, Dauer, Wiederholungen, Muskel-Verteilung, Maße | Volumen je Woche, Sätze je Muskelgruppe, Rekorde; keine Diagramme für Dauer und Wiederholungen | Tiefe |
| Fotos am gespeicherten Training (bis 3) | fehlt (wäre auch nur auf dem iPhone möglich) | Funktion |
| Teilen-Karten nach dem Training | fehlt; Teilen nur als CSV-Tabelle (Soll nennt „Teilen als Bild optional“) | Funktion |
| 26 fertige Programme, Plan-Generator (Pro) | 6 Einsteiger-Pläne, kein Generator | Umfang |
| Uhr-App, Apple Health | im Leitbild nicht untersucht; Setfolio hat beides nicht | vor Nr. 27 klären |

Bewusst weggelassen und im Soll begründet (keine Lücke nach Nr. 27): Konto, sozialer Strom, Sichtbarkeit von
Trainings. Wo Setfolio mehr bietet: kein Konto, Verlauf und Diagramme ohne Zeitgrenze gratis, „Steigern?“ mit
Begründung, Video-Technik-Prüfung auf dem iPhone. Ob das die Lücken aufwiegt, zeigt erst der Vergleich nach Nr. 12.

## 7. In dieser Runde direkt geändert (nur Text, kein Swift, nicht committet)

| Datei | Änderung | Grund |
| --- | --- | --- |
| `FREIGABE.md` | neu bewertet am Code-Stand `6a918a2f` | Auftrag; Blocker behoben, Schalter für 1.0 |
| `LEITBILD.md` Abschnitt 3 | alte Farben (Fuchsia `#C026D3`, Violett `#6D28D9`) durch den gebauten Grundstil „Bogen“ ersetzt (Grund `#F3F6FA`, Akzent `#BE450F`, Rekorde Petrol `#087467`, Plus Jakarta Sans / Outfit); Name „Setfolio“; Gratis/Abo auf den gebauten Stand („alle Diagramme“ sind gratis, nicht Abo; 1.0 ohne KI-Foto-Checks); Technik-Reiter mit Vermerk „1.0 nur Video“ | Text war älter als der Bau (`Sources/Log/Brand.swift`, `Recipe.swift`, `Features.swift`) |

Die Text-Korrekturen der ersten Runde (`support.html`, `privacy.html`) sind mit Commit `117a91e6` übernommen; `privacy.html`
wurde mit `6a918a2f` für 1.0 umgeschrieben und geprüft (Version 1.0 überträgt nichts, Abschnitt zur Foto-Prüfung als
„gilt nicht für Version 1.0“ gekennzeichnet, englische Fassung gleich).

## Namens-Vorprüfung „Setfolio“ (16.12.2026, Websuche, keine Rechtsprüfung)
- Kein Treffer für „Setfolio“ als App, Produkt oder Marke (Suchen „"Setfolio" app“, „"Setfolio" trademark OR workout OR fitness“).
- Nächste Treffer: **FITFOLIO** (US-Marke, Arbeitshefte zu Fitness/Ernährung, https://trademarks.justia.com/975/04/fitfolio-97504570.html) – anderes Wort, andere Ware;
  **Setio** (Trainings-Tagebuch im App Store, Sätze + Pausen-Uhr, https://apps.apple.com/app/setio/id6760195855) – ähnlicher Klang im selben Feld, Verwechslungsgefahr gering bis mittel.
- Offen vor dem Einreichen: EUIPO/DPMA-Suche (Klassen 9, 41, 42), App-Store-Namensreservierung in App Store Connect (Inhaber), Domain.
