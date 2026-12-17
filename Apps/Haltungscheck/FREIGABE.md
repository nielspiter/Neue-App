# Freigabe-Selbstprüfung: Setfolio (App-Ordner Haltungscheck)

Stand: 17.12.2026 (vierte Runde) · Zweig `claude/training-leitbild` · **Code-Stand `228f905b`** (letzter Code-Commit;
danach nur Fotos und Unterlagen bis `34a8ffba`) · Prüflauf CI 50057743140 grün mit **94 Tests** · Fotos: Lauf
50067175985 am Stand `228f905b`, Commit `f0a3140f` · TestFlight: Lauf 50074112469 am Stand `34a8ffba` (Code wie
`228f905b`) lief bei dieser Prüfung noch; TestFlight 10 (Lauf 50042633361) ist ein älterer Code-Stand ·
Maßstab: `docs/MESSLATTE.md` **Fassung 3.2** auf `claude/project-thread-cznay1`, Freigaberegel **Fassung 3.1 Nr. 11**
(ergänzt um Nr. 12, 24, 27, 30, 35–40) · Soll: `SOLL.md` Abschnitte 3, 3a, 5–7b und Anhang 1c.

**Art der Bewertung:** Selbstbewertung des App-Strangs, also **vorläufig** (gilt erst nach unabhängiger Gegenprüfung).
Grundlage: Quelltext und Tests (gelesen), Texte in `Resources/*.lproj`, `store/*.md`, `docs/haltungscheck/*.html`,
`Resources/PrivacyInfo.xcprivacy`, `APP.md`, `SOLL.md` und die Bildschirmfotos `docs/screenshots/Haltungscheck-*.jpg`.
In dieser Runde **einzeln angesehen**: `1c-fragebogen-letzte-frage-preis`, `3-training`, `3d-pausen-uhr`,
`4g-video-abweichung`, `4h-video-ohne-abweichung`, `4i-video-nicht-erkannt`, `4j-fehlerbilder-nach-video`,
`6c-statistik`, `6d-koerpermasse`, `6e-einstellungen`, `7b-uebungsliste-filter`, `7c-uebung-so-gehts`,
`7d-uebung-technik`, `8-speichern`, `8b-zusammenfassung`, `s-en-1` bis `s-en-5`. Aus der dritten Runde übernommen:
`s-de-1` bis `s-de-5`, `s-fr-4`, `s-pl-5`, `9-bezahlseite`, `3c`, `10-training-dunkel`. Kein iPhone, kein Testkauf,
kein Video-Lauf mit echten Menschen.

**Was sich seit der dritten Runde (Code-Stand `ac06d049`, 76,0 / streng 76,0 Punkte) geändert hat:**
- **13 neue Belegfotos** (Commit `f0a3140f`, alle am Code-Stand `228f905b`): Pausen-Uhr, Video-Bericht mit und ohne
  Abweichung, „nicht erkannt“, Fehlerbilder-Seite nach Video, Statistik, Körpermaße, Einstellungen, Übungs-Liste mit
  Filtern, Übungs-Seite („So geht's“ und Technik-Reiter), Speichern, Zusammenfassung; dazu `1c` (letzte
  Fragebogen-Frage mit Preis).
- **`3-training` ist nicht mehr leer:** zeigt „Als Nächstes · Ganzkörper A · Starten“, die Kacheln „Leeres Training“
  und „Technik prüfen · Video, Winkel auf dem iPhone“, Routinen im Ordner „Plan 3×“ und das Menü Verlauf · Training · Ich.
- **Englisch behoben** (Blocker a2 der dritten Runde): `s-en-4` zeigt „Checked yesterday“, „Checked 3 days ago“,
  „Checked last week“, „Not checked yet“ (kein „Last last week“ mehr); `s-en-2` „52.5 kg“, „47.5 kg“, `s-en-3`
  „77.9 kg“ neben „24.4 t“, `s-en-1` „4,140 kg“: Dezimal- und Tausenderzeichen jetzt einheitlich nach der App-Sprache.
- **Test `testNoRequestWhenPhotoCheckIsOff`** (`Tests/DataSheetTests.swift:115`, Blocker a3): Bei
  `Features.aiPhotoCheck == false` gibt es keine Vermittler-Adresse und kein Beispiel-Ergebnis; Foto-, Text- und
  Rückfrage-Auswertung brechen mit `.notConfigured` ab, der Abfänger sieht **keine** Anfrage; Gegenprobe mit
  eingeschaltetem Schalter erreicht den Abfänger genau einmal. Im grünen Lauf 50057743140 enthalten.

**Neue Befunde an den Fotos dieser Runde** (Einzelheiten in Abschnitt 5a):
- **`4h` (Video ohne Abweichung, A12):** Sichtbar ist oben nur die Überschrift „Keine Abweichung bei den geschätzten
  Winkeln“, darunter „Auf deinem iPhone aus dem Video geschätzt, auf 5 Grad gerundet. Keine Note für dich …“ und über
  der Karte „Tiefe in diesem Foto · erreicht“. Der Satz **„das ist keine Bestätigung sauberer Technik“** und der
  **Grenz-Satz** („… einen runden Rücken, einknickende Knie … erkennt es nicht“) stehen **nicht auf dem Bildschirm**:
  Laut `VideoReportView.swift:171–199` kommen sie erst nach den Abschnitten „Winkel“ und „Bewegungsumfang“, also weit
  unterhalb der Falz, während der Knopf „Im Verlauf speichern“ fest unten steht. Wer nur den ersten Bildschirm liest
  und speichert, sieht weder Vorbehalt noch Grenze. Dazu heißt die Tiefen-Zeile im Video-Bericht „in diesem **Foto**“.
- **`4g` (Video mit Abweichung, A19):** Die Überschrift ist abgeschnitten: „Winkel außerhalb des Z…“ (Text
  „Winkel außerhalb des Ziels: 2“, die Zahl fehlt im Titel, nur im Kreis daneben).
- **`7d` (Technik-Reiter, V1):** Das Foto zeigt eine **Foto-Prüfung** („Foto · Seitenansicht“, Demo-Daten), die es in
  1.0 nicht gibt. Den 1.0-Zustand des Reiters (Video-Ergebnis mit „Im Video keine Abweichung … keine Bestätigung“ und
  Grenz-Satz, `LiftDetailView.swift:266, 293–295`) zeigt kein Foto. Außerdem überlappen die Winkel-Marken „75–85°“
  und „80–90°“ im Bild.
- **`4j` (Fehlerbilder nach Video):** gut: Grenz-Satz oben sichtbar, kein Grün, Video-Karte „Geschätzt etwa
  115–125°, Ziel etwa 50–100°“ mit „Aus dem Video geschätzt“. Aber die erste Karte (Liegestütz, aus einer Foto-Prüfung
  der Demo-Daten) trägt „Sicher gesehen“. In 1.0 entsteht so ein Eintrag nur aus Daten älterer TestFlight-Stände;
  auf dem Belegfoto für 1.0 ist er irreführend.

---

## Kurzurteil

**Noch nicht freigabereif**, weil (Einzelheiten in Abschnitt 5):

1. Die Punktzahl liegt rechnerisch bei **85,2** (vorher 76,0), wird aber nach der Stufentabelle der Messlatte auf
   **85,0 gedeckelt**, solange die Bedingungen der Stufe „Einreichbar“ (Freigabetest, Datenblatt-Prüfung am Gerät,
   Erlebnis-Kennzahlen) nicht belegt sind. Die Zahl ist damit an der Schwelle, aber die Freigabe hängt an den übrigen
   Bedingungen.
2. **2 von 13 Pflichtpunkten** sind nur „teilweise“ belegt (P5 Ton und Vibration der Pausen-Uhr, P12 Training übersteht
   Schließen), beide nur am iPhone prüfbar. P3, P6, P8 und P11 sind jetzt durch Fotos belegt.
3. Die Sperrpunkte **A1, A4, A12, A19 und A20** sind nicht voll erfüllt. Bei **A12** ist ein neuer, im Code
   behebbarer Befund dazugekommen: Auf `4h` stehen Vorbehalt und Grenz-Satz unterhalb der Falz (Blocker a1). Bei A19
   ist die abgeschnittene Überschrift auf `4g` neu (a2).
4. Der **Freigabetest der Video-Prüfung** (`SOLL.md` 3a) ist festgelegt, aber **nicht gelaufen** (echte Test-Videos
   und Trainer-Antworten fehlen).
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
Unit-Test im grünen Prüflauf 50057743140, „Foto“ = Foto aus Commit `f0a3140f` (bzw. aus `a3dd2839`, wenn dort genannt,
Bildschirm seither unverändert).

| Nr. | Status | Beleg und Begründung |
| --- | --- | --- |
| A1 ⛔ | teilweise | Code: Bezahlseite erst nach dem ersten gespeicherten Training, genau einmal (`RootView.swift`, Schlüssel `satzbuch.paywallAfterFirst`); Eintragen, Verlauf und Video-Prüfung ohne Grenze. Foto `8b` zeigt die Zusammenfassung nach dem Speichern, aber den Ablauf bis zur Bezahlseite belegt nur ein Rundgang auf dem Gerät |
| A2 | **erfüllt** (neu) | Foto `1c`: letzte Frage („Hast du Schmerzen bei Bewegung?“, Fortschritt voll) mit dem Satz „Eintragen und Verlauf bleiben gratis. Mehr Routinen und eigene Übungen mit Premium: 7 Tage gratis testen, danach 29,99 € pro Jahr, jederzeit kündbar. Vorher wird nichts abgebucht.“ (Beispielpreis im Foto-Modus; Store-Preis laut `APP.md` 21,99 €, siehe b5) |
| A3 ⛔ | erfüllt | Foto `9-bezahlseite`: Überschrift „Mehr Routinen und eigene Übungen“, „Jährlich 29,99 € pro Jahr“, „7 Tage kostenlos testen“, „Erste Abbuchung am 24. Dezember 2026“, „Verlängert sich automatisch. Jederzeit kündbar“, Schließen-Kreuz oben links, „Käufe wiederherstellen“. Hinweis: Die Monats-Option liegt unter der Knopfleiste (Kern-Bezahlseite, scrollbar) |
| A4 ⛔ | teilweise | Code: nur Jahres- und Monatsabo, kein Wochenabo, Bezahlseite von selbst nur einmal. Ob angezeigter und abgebuchter Preis gleich sind, zeigt erst ein Testkauf (Nr. 10). Preise in App Store Connect nicht angelegt |
| A5 | erfüllt | Code: keine weiteren Kaufstellen, keine Wartezeit; Gratis-KI-Zähler in 1.0 aus (`freeScans` 0) |
| A6 | **erfüllt** (neu) | Foto `6e`: Abschnitt „Abo“ mit „Premium freischalten“, „Käufe wiederherstellen“, „Abo verwalten oder kündigen“ und Erklärung „Abos schließt und kündigst du immer direkt bei Apple: iPhone-Einstellungen, dein Name, Abonnements.“ Kleinigkeit: Die Seite heißt „Profil“, der Menüpunkt „Ich“ bzw. die Zeile „Einstellungen“ |
| A7 | **erfüllt** (neu) | Foto `4g`, `4h`: Winkel als Spanne („30–40°“, „115–125°“), Karte „Auf deinem iPhone aus dem Video geschätzt, auf 5 Grad gerundet“, „17 Bilder ausgewertet“; Foto `4j`: „Geschätzt etwa 115–125°, Ziel etwa 50–100°“ mit Einstufung „Aus dem Video geschätzt“ statt „Sicher gesehen“; Foto `7d`: „etwa 80–90°“ mit „Zielbereich etwa 50–100°“. Test `testCertaintyOfVideoIsAlwaysEstimate`. Rest: Die Marken im Bild stehen ohne „etwa“ (Herkunft steht in der Karte darunter) |
| A8 | erfüllt | Foto `s-de-2`, `3d`: „Steigern? Letztes Mal alle 3 Sätze mit mind. 8 Wdh. bei 65 kg geschafft. Heute 70 kg probieren.“; Foto `4j`: Fehler mit Grund („Mehr Druck auf die Schultern, weniger Kraft aus der Brust“) und Ist- und Zielspanne |
| A9 | teilweise | Video-Auswertung mit Apples Bilderkennung auf dem Gerät, Ergebnisse gespeichert. Nie gemessen, ob dasselbe Video zweimal dasselbe Ergebnis gibt (Regel 6 im Freigabetest `SOLL.md` 3a) |
| A10 | teilweise | Foto `4i`: „Im Video war die Person nicht gut genug zu erkennen“ mit Tipp „Film von der Seite, auf Hüfthöhe, zwei bis drei Meter entfernt, mit dem ganzen Körper im Bild und gutem Licht.“, ohne Gradzahlen. Teilweise, weil das Foto mit vorbereiteten Daten entstand; ob echte schlechte Videos abgelehnt werden, zeigt erst der Freigabetest (Fallen-Videos) |
| A11 | teilweise | Sätze im laufenden Training und im Tagebuch bearbeiten (Foto `s-de-2`, `3d`: „Alle Sätze bearbeiten“), Pause je Übung nachträglich änderbar; Technik: andere Übung wählen, neu filmen. Kein Rundgang-Beleg |
| A12 ⛔ | teilweise (**neuer Befund am Foto `4h`**) | Gut: keine grüne Entwarnung, kein „Sicher gesehen“ an Video-Werten (Foto `4j`: „Aus dem Video geschätzt“), Grenz-Satz auf der Fehlerbilder-Seite oben sichtbar (Foto `4j`), Überschrift ohne Abweichung neutral „Keine Abweichung bei den geschätzten Winkeln“ mit grauem Augen-Symbol (Foto `4h`), Tests `VideoHonestyTests`. **Befund:** Auf `4h` sind der Vorbehalt „das ist keine Bestätigung sauberer Technik“ (`video.noDeviation`) und der Grenz-Satz (`video.limits`) **nicht auf dem Bildschirm**, sie stehen im Bericht erst nach „Winkel“ und „Bewegungsumfang“ (`VideoReportView.swift:171–199`); der Knopf „Im Verlauf speichern“ ist ohne Scrollen erreichbar. Sichtbar ist dagegen „Tiefe in diesem Foto · erreicht“. Für einen Sperrpunkt reicht „steht irgendwo weiter unten“ nicht (Blocker a1). Dazu: Freigabetest mit Fallen-Videos nicht gelaufen; Foto `4j` zeigt an einer Karte aus einer Foto-Prüfung „Sicher gesehen“ (Demo-Daten, in 1.0 nur aus Alt-Daten möglich, Blocker a4) |
| A13 | **erfüllt** (neu) | Foto `4g`, `4h`: „Auf deinem iPhone aus dem Video geschätzt“, „Standbild bei 3,0 s“, „17 Bilder ausgewertet“; Foto `4j`: „Aus dem Video geschätzt“ getrennt von „Sicher gesehen“ (Foto-Prüfung); Foto `6d`: „Dein Verlauf bleibt auf deinem iPhone“. Geschätztes und Eingetragenes sind getrennt gekennzeichnet |
| A14 | erfüllt | Foto `s-de-2`, `3d`: „Heute 70 kg probieren“; Foto `4j`: „Liegestütz an der Wand oder Bank, 3 × 10 langsam.“ |
| A15 | erfüllt | Foto `s-de-1-verlauf`, `8b`: „4 Wochen in Folge“, Karten nach Datum mit „Rekorde: 2“; Foto `6d`: Körpermaße mit Verlauf; Erinnerungen (Code) |
| A16 | erfüllt | Rechnet auf dem Gerät: Volumen, Dauer, Wiederholungen je Woche (Foto `6c`), Rekorde (Foto `8b`), Epley, Scheibenrechner, Aufwärmsätze, „Steigern?“ (Tests); CSV-Export ohne Abo mit RPE-Spalte. Nr. 24 entfällt für 1.0, weil die App keine KI-Auswertung anbietet. **Auslegung**, der Prüfer muss sie bestätigen |
| A17 | teilweise | **Verbessert:** Test `testNoRequestWhenPhotoCheckIsOff` belegt, dass bei ausgeschaltetem Schalter keine Anfrage hinausgeht (mit Gegenprobe); `PrivacyInfo.xcprivacy` ohne erfasste Datenarten; Foto `s-de-4`, `s-en-4`: „Das Video bleibt auf deinem iPhone und wird nur dort ausgewertet.“; Export frei. Teilweise, weil die Datenblatt-Prüfung am gebauten Stand (Flugmodus-Rundgang, Messlatte 3.0 Nr. 4: „bis das geprüft ist, höchstens teilweise“) fehlt |
| A21 ⛔ | **entfällt für 1.0** | Kein Foto geht an einen KI-Dienst (jetzt auch durch Test belegt); der Zustimmungs-Bildschirm des Kerns ist nicht erreichbar. Gilt wieder ab 1.1 (Foto `3-zustimmung`) |
| A18 | erfüllt | Foto `1c`, `2-plan`: 5 Fragen; Ort und Tage bestimmen den Startplan, Erfahrung den Einsteiger-Plan, Schmerzen lösen einen Hinweis aus („Ja · Bitte zuerst ärztlich abklären lassen“) |
| A19 ⛔ | teilweise | Bau und 94 Tests grün; Englisch jetzt einheitlich (Foto `s-en-1` bis `s-en-4`); größte Schrift ohne Abschneiden auf `3c`, `6b`, `bezahlseite-groesste-schrift`; dunkel `10-training-dunkel`. **Neu:** Foto `4g` schneidet die Überschrift ab („Winkel außerhalb des Z…“), Foto `7d` zeigt überlappende Winkel-Marken. Offen: Stufe-1-Rundgang, Absturzfreiheit am Gerät, Kern-Bildschirme (Bezahlseite, Einstellungen) nur Deutsch und Englisch bei 8 Store-Sprachen |
| A20 ⛔ | teilweise | Eigener Nutzen (Tagebuch plus Video-Technik), eigener Name, eigene Schriften, Farben und Texte. Kein Fotovergleich mit Schwester-Apps am heutigen Aussehen; Altersfreigabe in App Store Connect nicht gesetzt (App: ab 16) |

**Teil A** (20 Punkte zählen, A21 entfällt, höchstens 40): erfüllt 11 (A2, A3, A5, A6, A7, A8, A13, A14, A15, A16,
A18), teilweise 9 → 31 von 40 → **31,0 von 40** (vorher 27,0).

## 2. Messlatte Teil B (Gruppe B3, Baustein Technik)

| Nr. | Status | Beleg |
| --- | --- | --- |
| B3.1 Aufnahme-Schablone | erfüllt | Foto `s-de-4`, `s-en-4`: „So stellst du das Handy auf“ mit Handy, 2–3 m, Person von der Seite; Foto `4i`: derselbe Tipp bei „nicht erkannt“; Selbstauslöser-Video mit Umriss (`TimerCamera.swift`) |
| B3.2 Vergleich nebeneinander, Zeitstrahl mit Erinnerung | teilweise | Code: „Vorher und nachher“ mit Gelenkpunkten (`ProgressScreen.swift`), auch für Video-Ergebnisse; Erinnerungen. **Weiter kein Foto** von Vorher/Nachher |
| B3.3 Keine Gesamtnote, ab 16 | erfüllt | Foto `4g`, `4h`: „Keine Note für dich, nur was du ändern kannst“; Altersfrage „ab 16“ |
| B3.4 Keine medizinisch klingenden Messwerte ohne Einordnung | **erfüllt** (neu) | Foto `4g`, `4h`, `4j`, `7d`: alle Winkel als Spanne mit „geschätzt“/„etwa“ und Herkunft „aus dem Video“; „Schätzungen aus 2D-Bildern, keine medizinischen Werte“ (Code, 8 Sprachen) |

**Teil B:** 7 von 8 → **17,5 von 20** (vorher 15,0).

## 3. Eigenes Soll (`SOLL.md`)

### Pflicht P1–P13

| Nr. | Status | Beleg |
| --- | --- | --- |
| P1 Menü Verlauf · Training · Ich, Start auf „Training“ | erfüllt | Foto `3-training` (jetzt richtig, nicht mehr leer), `s-de-5`, `s-en-5`: Start auf Training, drei Plätze mit Wörtern |
| P2 Leeres Training 1 Tipp, Routine 2 Tipps | erfüllt | Foto `3-training`: Kachel „Leeres Training“, Start-Knopf je Routine. Tipps am Gerät nicht gezählt |
| P3 Bibliothek (ca. 120), Suche, Muskel-Filter, eigene (gratis 7) | **erfüllt** (neu) | Foto `7b`: Muskel-Filter („Brust“ gewählt) und Gerät-Filter („Langhantel“) zugleich, „Eigene Übung anlegen“, Suchfeld „Übung suchen“; 120 Übungen (gezählt), Test `testPickerFilterCombinesMuscleEquipmentAndSearch`. Kleinigkeit: unter „Brust“ erscheinen „Landmine-Drücken · Schultern“ und „Enges Bankdrücken · Trizeps“ (offenbar Nebenmuskel; die Zeile nennt nur den Hauptmuskel) |
| P4 Satz-Zeilen mit Vorwert, Satz-Art, Tipp übernimmt Vorwert | erfüllt | Foto `s-de-2`, `s-en-2`, `3d`: „Letztes Mal 65 kg × 8 · übernehmen“ passt zu 65 kg |
| P5 Pausen-Uhr nach Haken, ±15 s, überspringen, Standard, Ton/Vibration | teilweise | **Neu Foto `3d`:** nach Satz 1 läuft unten der Pausen-Ring „Pause 1:24“ mit „−15“, „+15“, „Weiter“; Foto `6e`: „Standard-Pause 1:30“, „Mitteilung am Ende der Pause erlauben“. Pause je Übung (Tests). Teilweise nur noch wegen Ton und Vibration im Hintergrund (nur am Gerät prüfbar, c3) |
| P6 Beenden → Speichern (Titel, Notiz, Gefühl 1–5) → Zusammenfassung | **erfüllt** (neu) | Foto `8`: Dauer, Volumen, Sätze, Hinweis „Sätze ohne Haken, die nicht gespeichert werden: 6.“, Titel, Notiz, „Wie war es?“ mit 5 Stufen (Zäh bis Stark); Foto `8b`: „Dein 6. Training ist gespeichert“, Serie, Kennzahlen, neue Rekorde, Übungen |
| P7 Routinen in Ordnern, 6 Einsteiger-Pläne, gratis 3 | erfüllt | Foto `3-training`, `s-de-5`: Ordner „Plan 3×“, „Einsteiger-Pläne · gratis“; Test `testStarterPlansUseLibraryExercises` |
| P8 Übungs-Seite: Übersicht · Verlauf · Technik · Rekorde | **erfüllt** (neu) | Foto `7c`: vier Reiter, Muskel und Gerät, Diagramm „Schwerster Satz je Training“, „So geht's“ mit 4 Schritten, „Häufiger Fehler“, „Achtung“; Foto `7d`: Reiter Technik |
| P9 Verlauf: Serie, Karten (Dauer, Volumen, Übungen, Rekorde) | erfüllt | Foto `s-de-1-verlauf`, `s-en-1-verlauf` |
| P10 Ich: Kopf, Statistik, Übungen, Kalender, Technik, Einstellungen | erfüllt | Foto `s-de-3`, `s-en-3` |
| P11 Statistik: Volumen je Woche, Muskeln, Rekorde mit Datum, ganzer Zeitraum gratis | **erfüllt** (neu) | Foto `6c`: Zeiträume „4 Wo. · 3 Mon. · Jahr · Alles“ ohne Schloss, Umschalter „Volumen · Dauer · Wdh. · Trainings“, „Volumen je Woche (t)“, „Sätze je Muskelgruppe“ mit Anteil, Abschnitt „Rekorde“ (Inhalt unter der Falz, Code) |
| P12 Laufendes Training übersteht Schließen | teilweise | Tests `testDraftAndRestTimerSurviveRestart`, `testOldDraftWithoutRestFieldsDecodes`. Der Abnahme-Schritt „App beenden, neu öffnen“ ist nur am Gerät möglich |
| P13 DE + EN, Daten nur auf dem iPhone, CSV-Export | erfüllt | `check_strings.py`, 8 Sprachen, CSV-Export (Tests), Test `testNoRequestWhenPhotoCheckIsOff`; Englisch jetzt mit einheitlichem Zahlenformat |

### Vorsprung, Vermeiden, Aussehen

| Nr. | Status | Beleg |
| --- | --- | --- |
| V1 Technik-Reiter auf der Übungs-Seite | teilweise | Foto `7d` zeigt den Reiter mit „Letzte Prüfung · gestern“, Gelenkbild und Winkelkarten („etwa 80–90°“, Zielbereich). **Aber:** gezeigt wird eine Foto-Prüfung („Foto · Seitenansicht“), die es in 1.0 nicht gibt; der 1.0-Zustand mit Video-Ergebnis, Vorbehalt und Grenz-Satz ist nicht belegt; Winkel-Marken überlappen (Blocker a3) |
| V2 „Steigern?“ mit Begründung | erfüllt | Tests; Foto `s-de-2`, `3d` |
| V3 Kein Konto, Verlauf und Diagramme immer gratis | erfüllt | Foto `9-bezahlseite`, `1c`, `6c` (Zeitraum „Alles“ ohne Schloss) |
| V4 Bezahlseite erst nach Training 1, genau einmal | teilweise | Code; kein Rundgang |
| X1–X5 | erfüllt | Keine Netzaufrufe in `Sources/` (erneut gesucht), jetzt zusätzlich durch Test belegt; keine Schranke vor Eintragen oder Verlauf, Endzeit-Uhr, keine Versprechen „in X Wochen“, kein Vergleich mit anderen |
| K1 Kein KI-Standardmuster | teilweise | Rest unverändert: Verlauf im Kopf der Bezahlseite (Kern „spotlight“), Übungsauswahl als Kachelraster mit Symbol im getönten Kreis (Foto `s-de-4`, `s-en-4`); auch die Übungs-Liste `7b` hat getönte Symbol-Kreise |
| K2 Eigene Schriften, mindestens 3 Stufen | erfüllt | Plus Jakarta Sans, Outfit; auf allen neuen Fotos |
| K3 Eigenes Diagramm (Bögen statt Ring) | erfüllt | Foto `s-de-1`, `s-de-3`, `3d` (Bögen je Satz) |
| K4 Zwei Markenzeichen auf dem Start | erfüllt | Foto `s-de-1` |
| K5, K6 Abstand zu Hevy, Blindprüfung | erfüllt (an Entwürfen) | `entwuerfe/bewertung.md` |
| K7 Stil zentral | erfüllt | `Brand.swift`, `Recipe.swift` |
| K8 Leicht und modern | erfüllt | Fotos hell, ein Akzent; Dunkel nur als Dunkelmodus |

**Eigenes Soll:** P 24/26 · V 6/8 · X 10/10 · K 15/16 = 55 von 60 → **36,7 von 40** (vorher 34,0).

### Freigabetest (Soll Abschnitt 3, 3a und Anhang 1c)

| Teil | Stand |
| --- | --- |
| Tagebuch (rechnet nur Eingetragenes) | durch Tests belegt (Volumen, Dauer, Wiederholungen, Rekorde, Epley, Einheiten, Vorwert nach Satz-Art, Pause je Übung, RPE) |
| Technik, KI-Foto-Weg | **entfällt für 1.0** (nicht erreichbar, jetzt durch Test belegt). Gilt mit 1.1 wieder vollständig |
| Technik, Video-Weg | **festgelegt, nicht gelaufen.** `SOLL.md` 3a: 7 Bestehensregeln. Regel 2 („Grenze sichtbar“) ist nach dem Foto `4h` **im Bericht ohne Abweichung nicht auf dem ersten Bildschirm erfüllt** (Blocker a1); Regel 1 im Code und durch `VideoHonestyTests` abgesichert; der Lauf mit echten Videos fehlt (Inhaber, b8) |

## 4. Punktzahl (Messlatte, Abschnitt „Punktzahl“)

| Teil | vierte Runde (`228f905b`) | dritte Runde (`ac06d049`) | zweite Runde (`6a918a2f`) mit Fotos / streng | erste Runde (`60f08ea1`) |
| --- | --- | --- | --- | --- |
| Teil A (40) | 31,0 | 27,0 | 27,0 / 24,0 | 28,6 / 20,0 |
| Teil B3 (20) | 17,5 | 15,0 | 15,0 / 10,0 | 15,0 / 10,0 |
| Eigenes Soll (40) | 36,7 | 34,0 | 34,0 / 32,7 | 32,0 / 26,7 |
| **Summe** | **85,2 rechnerisch, gedeckelt 85,0** (streng gleich) | 76,0 (streng gleich) | 76,0 / 66,7 | 75,6 / 56,7 |

„Streng“ (nur Fotos am aktuellen Code-Stand) ist gleich, weil alle verwendeten Fotos aus dem Lauf am Stand
`228f905b` stammen oder denselben unveränderten Bildschirm zeigen.

**Deckel:** Nach der Stufentabelle der Messlatte zählt über 85 nur, was die Stufe „Einreichbar“ belegt (kein offener
Sperrpunkt, Freigabetest bestanden, Datenblatt geprüft, N2/F1/G4). Das ist nicht der Fall, deshalb **85,0**.

Gewonnen hat diese Runde durch die neuen Belegfotos: A2, A6, A7, A13, B3.4, P3, P6, P8, P11 von „teilweise“ auf
„erfüllt“ (+9,2). **Nicht** gestiegen sind A12 (neuer Befund am Foto `4h`), V1 (Foto zeigt den Foto-Weg statt 1.0),
B3.2 (kein Foto), P5 (Ton nur am Gerät). Die Zahl ist knapp: Fällt ein einziger der neu erfüllten Punkte bei der
Gegenprüfung auf „teilweise“, liegt sie unter 85 (z. B. A7 wegen der Bildmarken ohne „etwa“: 84,2).

### Freigaberegel Nr. 11, Punkt für Punkt

| Bedingung | Stand |
| --- | --- |
| mindestens 85 Punkte | **knapp ja** (85,2 rechnerisch, gedeckelt 85,0; vorläufig bis zur Gegenprüfung) |
| alle Pflichtpunkte bestanden | **nein** (P5, P12 teilweise; nur am Gerät prüfbar) |
| kein offener Sperrpunkt | **nein** (A1, A4, A12, A19, A20 teilweise; Nr. 27, Nr. 30 und die Fragen 4, 6, 7, 8, 29 aus Nr. 40 nicht geprüft; Nr. 24 entfällt für 1.0) |
| kein Sperrfehler im Freigabetest, Mindestleistung erreicht | **nicht geprüft** (Video-Weg festgelegt, nicht gelaufen); KI-Teil entfällt für 1.0 |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | **teilweise**: Datenblatt, `PrivacyInfo.xcprivacy` und jetzt der Test „Schalter aus → keine Anfrage“ stimmen mit 1.0 überein; Rundgang und Flugmodus-Prüfung am Gerät fehlen |
| Vergleich mit der stärksten Alternative (Hevy) oder Ausnahme nach Nr. 12 | **nein** (`docs/PORTFOLIO.md`: Haltungscheck „ruht“, Trainings-Tagebuch „Status offen“) |
| Erlebnis-Kennzahlen N2, F1, G4 | nicht gemessen |
| Ja des Inhabers | fehlt (auch zur Annahme „1.0 ohne KI-Foto-Prüfung“) |

## 5. Blocker vor dem Einreichen

### (a) Hier im Code oder Text behebbar (App-Strang)

1. **A12, Video-Bericht ohne Abweichung (Foto `4h`, Sperrpunkt):** Vorbehalt und Grenze gehören auf den ersten
   Bildschirm, vor den Knopf „Im Verlauf speichern“. Vorschlag (`VideoReportView.swift`): Bei `findings.isEmpty` in der
   Kopf-Karte unter „Keine Abweichung bei den geschätzten Winkeln“ statt bzw. zusätzlich zu `video.head.d` den Satz
   „… das ist keine Bestätigung sauberer Technik“ zeigen und den Grenz-Satz `video.limits` direkt in diese Karte oder
   unmittelbar darunter (vor „Winkel“ und „Bewegungsumfang“) ziehen; ebenso im Bericht mit Abweichung. Die Tiefen-Zeile
   im Video-Bericht „Tiefe in diesem **Foto**“ → „Tiefe im Standbild“ (eigener Schlüssel, 8 Sprachen) und „erreicht“
   als Schätzung kennzeichnen („erreicht (geschätzt)“ oder „etwa erreicht“). Danach `4h` neu aufnehmen und prüfen,
   dass beide Sätze ohne Scrollen sichtbar sind; als Test eine Reihenfolge-Prüfung der Bericht-Bausteine erwägen.
2. **A19, abgeschnittene Überschrift (Foto `4g`):** „Winkel außerhalb des Ziels: 2“ wird zu „Winkel außerhalb des Z…“.
   Überschrift umbrechen lassen (`lineLimit(nil)` bzw. `fixedSize(horizontal: false, vertical: true)`) oder kürzer
   fassen („2 Winkel außerhalb des Ziels“); auch bei größter Schrift aufnehmen.
3. **V1, Technik-Reiter (Foto `7d`):** Demo-Daten für das Foto auf ein **Video-Ergebnis** umstellen
   (`source = video`), damit der 1.0-Zustand mit „Video · Seitenansicht“, Vorbehalt und Grenz-Satz belegt ist; Grenz-Satz
   dort ebenfalls über die Falz holen. Überlappende Winkel-Marken im Gelenkbild („75–85°“ und „80–90°“) auseinanderziehen.
4. **Demo-Daten ohne Foto-Prüfung (Foto `4j`, Nr. 37):** Die Liegestütz-Karte aus einer Foto-Prüfung zeigt „Sicher
   gesehen“. In 1.0 gibt es diesen Weg nicht; für die Belegfotos Video-Daten verwenden. Für Alt-Daten aus früheren
   TestFlight-Ständen prüfen, ob „Sicher gesehen“ dort bleiben darf (Vorschlag: „Aus einem Foto (ältere Version)“).
5. **Belegfoto Vorher/Nachher** (B3.2) fehlt weiter; dazu ein Foto des Video-Berichts bei größter Schrift.
6. **Store-Fotos zeigen keine der neuen Funktionen** (Gerät-Filter, Anleitung, RPE, Statistik-Umschalter, Körpermaße).
   Die Belegfotos `6c`, `7b`, `7c` wären gute Kandidaten für ein Store-Foto statt `s-*-4`.
7. **K1 Rest:** Verlauf im Kopf der Bezahlseite kommt aus dem Kern (Wunsch an den Kern: „spotlight“ ohne Verlauf);
   Übungsauswahl und Übungs-Liste ohne getönte Kreise prüfen.
8. **Kern-Aufgabe (nicht in diesem Zweig):** Bezahlseite und Einstellungen gibt es nur auf Deutsch und Englisch. Entweder
   der Kern bekommt FR/ES/IT/PT/NL/PL, oder der Start bleibt auf DE/EN-Storefronts (Entscheidung b).
9. **Nr. 27 vorlegen:** Ob die verbleibenden „später“-Punkte (über 400 Übungen, Pause auf dem Sperrbildschirm,
   Teilen-Karten, mehr Programme, Watch, Health) Muss-Funktionen sind, muss der Prüfer bewerten (Abschnitt 6).
10. Kleinigkeiten: Muskel-Filter „Brust“ zeigt Übungen mit anderem Hauptmuskel ohne Hinweis (Foto `7b`); auf `8` steht
    „Titel“ als Abschnitt und als Platzhalter; Einstellungen heißen „Profil“, der Weg dorthin „Ich → Einstellungen“.
11. Erledigt: ~~Belegfotos ergänzen~~ (bis auf a3–a5), ~~`3-training` leer~~, ~~„Last last week“ und Dezimalzeichen
    im Englischen~~, ~~Test „Schalter aus → keine Anfrage“~~ (A17), dazu aus früheren Runden Fotolauf, ehrlicher
    Video-Weg, `PrivacyInfo`, Freigabetest im Soll, Hevy-Lücken im Soll.

### (b) Braucht den Inhaber (Niels)

1. **Ja zu „Version 1.0 ohne KI-Foto-Prüfung“** (Frage `training-veroeffentlichung`, Punkt 4, Status weiter offen; die
   App ist so gebaut, das ist bisher eine Annahme).
2. **Datenschutzseite**: Vor- und Nachname, Anschrift und E-Mail (`docs/haltungscheck/privacy.html`, Platzhalter).
3. **Hilfeseite**: Support-E-Mail (`docs/haltungscheck/support.html`, deutsch und englisch).
4. **Name „Setfolio“**: Markenprüfung (DPMA, EUIPO, USPTO), App-Store-Namen reservieren, Domain (siehe unten).
5. **Preis bestätigen**: 2,99 €/Monat und 21,99 €/Jahr mit 7 Tagen gratis (Annahme vom 14.12.). Die Fotos zeigen den
   Beispielpreis 29,99 € des Foto-Modus; der echte Preis kommt aus App Store Connect.
6. **App Store Connect**: App-Eintrag, Name und Untertitel aus `store/*.md`, beide Abos in einer Gruppe, Kategorie
   Gesundheit & Fitness, Datenschutz-Etikett „Keine Daten erfasst“ für 1.0, Datenschutz- und Support-URL,
   Altersfreigabe passend zu „ab 16“, Händler-Angaben (DSA), Prüfhinweise für Apple.
7. **Vergleich mit Hevy** (Nr. 12) beauftragen oder „Marktversuch, Vorsprung ungeprüft“ beschließen und in
   `docs/PORTFOLIO.md` eintragen, dazu den Status der App dort festlegen.
8. **Video-Freigabetest** (`SOLL.md` 3a): echte Test-Videos (mindestens 36 plus Fallen, eigene oder mit schriftlichem
   Einverständnis) und eine Trainerin oder einen Trainer für die richtigen Antworten und die Zielwinkel. Keine
   KI-Kosten. Ausweg, falls das zu lange dauert: 1.0 als reines Tagebuch, Technik-Reiter erst mit 1.1.
9. **Ja zum Einreichen**.

Für 1.0 nicht mehr nötig (erst wieder mit 1.1): Rechtsfrage zur Übertragung von Körperfotos in die USA, Modellwahl
mit Zahlen (Nr. 25, 36d), bezahlter Freigabe-Lauf des KI-Bausteins.

### (c) Braucht einen Test am echten iPhone (TestFlight aus Lauf 50074112469, Code wie `228f905b`, sobald fertig)

1. Testkauf in der Sandbox: Probezeit, angezeigter Preis gleich Abbuchung, Datum der ersten Abbuchung, Abbrechen,
   Wiederherstellen, Kündigen über Ich → Einstellungen (A3, A4, A6).
2. Bezahlseite erscheint genau einmal nach dem ersten gespeicherten Training und nicht vorher, auch wenn man zuerst
   die Technik prüft (A1, V4).
3. Pausen-Uhr: im Hintergrund richtig, Mitteilung mit Ton, Vibration am Ende, ±15 s, überspringen, eigene Pause je
   Übung und Rückschreiben in die Routine (P5, X3).
4. Laufendes Training mit laufender Pause: App ganz beenden, neu öffnen, alles noch da, Pausen-Uhr auch (P12).
5. **Kein Foto-Weg erreichbar:** alle „Technik prüfen“-Knöpfe führen nur zur Video-Auswahl; im Flugmodus funktioniert
   die ganze App (Datenblatt-Prüfung am gebauten Stand, A17).
6. Video aufnehmen, aus der Mediathek, Selbstauslöser; Auswertung mit echten Menschen (Erkennung, „nicht erkannt“,
   Wiederholungen, Unterarmstütz mit durchhängender Hüfte); im Bericht **ohne Scrollen** Vorbehalt und Grenz-Satz
   sichtbar (nach a1), danach Fehlerbilder-Seite und Technik-Reiter: kein Grün, Grenz-Satz sichtbar.
7. VoiceOver und größte Schrift bedienen (Nr. 10, A19); Dunkelmodus; neue Bildschirme (Video-Bericht, Körpermaße,
   Statistik-Umschalter, RPE-Chips, „So geht's“) bei größter Schrift.
8. CSV teilen (mit RPE-Spalte), Sprache wechseln (Zahlen und „Checked …“ in der App-Sprache auch bei abweichender
   Geräte-Region), kg/lb wechseln (auch Körpermaße in Zoll), „Alle Daten löschen“ (auch Körpermaße).
9. Update über eine bestehende Installation (TestFlight 5 oder älter) mit gefülltem Tagebuch, altem Trainings-Entwurf,
   Routinen ohne Pause je Übung, Körpergewicht ohne Art und alten Foto-Prüfungen, ohne Datenverlust (Nr. 9).
10. Kurze Durchsicht durch den Inhaber (etwa 20 Minuten, Handbuch Schritt 10).

## 6. Lücken gegenüber dem Branchenführer Hevy (Messlatte Nr. 27)

Grundlage: `LEITBILD.md` Abschnitte 2 und 3 (Recherche aus Suchauszügen und Hilfe-Texten, Hevy selbst nicht bedient),
`SOLL.md` 6b und der Quelltext am Stand `228f905b`; neu durch Fotos belegt: Anleitung (`7c`), Filter (`7b`),
Pausen-Uhr (`3d`), Körpermaße (`6d`), Statistik (`6c`), RPE-Schalter (`6e`).

| Hevy (laut Leitbild) | Setfolio heute | Stand der Lücke |
| --- | --- | --- |
| Anleitung je Übung | Karte „So geht's“ für alle 120 Übungen, 8 Sprachen (Foto `7c`) | **geschlossen** |
| Filter nach Gerät und Muskel | Muskel- und Gerät-Filter mit Suche (Foto `7b`) | **geschlossen** |
| über 400 Übungen | 120 Übungen plus eigene | **teilweise** (Soll: „später“) |
| RPE je Satz (einschaltbar) | Anstrengung (RPE) 6–10, Standard aus (Foto `6e`) | **geschlossen** |
| Pausen-Uhr je Übung einstellbar | im Training und im Routinen-Editor (Foto `3d`, Tests) | **geschlossen** |
| Pausen-Uhr auf dem Sperrbildschirm | nur die Mitteilung am Ende | offen (Soll: „später“, braucht Live-Aktivität) |
| Körpermaße (mehrere) | Gewicht, Körperfett, Umfänge mit Verlauf (Foto `6d`) | **geschlossen** |
| Statistik: Volumen, Dauer, Wiederholungen, Muskel-Verteilung, Maße | Umschalter und Muskelgruppen (Foto `6c`) | **geschlossen** |
| Fotos am gespeicherten Training (bis 3) | fehlt | bewusst weggelassen (Soll: „nie“) |
| Teilen-Karten nach dem Training | fehlt; Teilen nur als CSV | offen (Soll: „später“) |
| 26 fertige Programme | 6 Einsteiger-Pläne | offen (Soll: „später“) |
| Plan-Generator (Pro) | fehlt | bewusst weggelassen (Soll: „nie“) |
| Uhr-App, Apple Health | fehlt | offen (Soll: „später“) |

**Ergebnis:** unverändert 6 von 13 Lücken geschlossen (jetzt alle sechs auch am Foto belegt), 1 teilweise, 2 bewusst
weggelassen, 4 auf „später“. Ob die „später“-Punkte Muss-Funktionen im Sinn von Nr. 27 sind, entscheidet der Prüfer.

## 7. In dieser Runde direkt geändert (nur Text, kein Swift, nicht committet)

| Datei | Änderung | Grund |
| --- | --- | --- |
| `FREIGABE.md` | neu bewertet am Code-Stand `228f905b` mit Fotos aus `f0a3140f` (alle 15 neuen bzw. geänderten Fotos und `s-en-1` bis `s-en-5` einzeln angesehen) | Auftrag |

Nicht geändert (Swift bzw. App-Texte, Sache des App-Strangs): Blocker a1 bis a4 und a10.

## Namens-Vorprüfung „Setfolio“ (16.12.2026, Websuche, keine Rechtsprüfung)
- Kein Treffer für „Setfolio“ als App, Produkt oder Marke (Suchen „"Setfolio" app“, „"Setfolio" trademark OR workout OR fitness“).
- Nächste Treffer: **FITFOLIO** (US-Marke, Arbeitshefte zu Fitness/Ernährung, https://trademarks.justia.com/975/04/fitfolio-97504570.html) – anderes Wort, andere Ware;
  **Setio** (Trainings-Tagebuch im App Store, Sätze + Pausen-Uhr, https://apps.apple.com/app/setio/id6760195855) – ähnlicher Klang im selben Feld, Verwechslungsgefahr gering bis mittel.
- Offen vor dem Einreichen: EUIPO/DPMA-Suche (Klassen 9, 41, 42), App-Store-Namensreservierung in App Store Connect (Inhaber), Domain.

## Nachtrag 17.12.2026 18:20 Wien (nach Prüflauf 50075884267 grün, 95 Tests; Fotos f29ac611; TestFlight 11 = 50103049794)
- A12 auf `4h-video-ohne-abweichung` jetzt sichtbar auf dem ersten Bildschirm, über dem Speichern-Knopf: „… das ist keine Bestätigung sauberer Technik“ und der Grenzen-Satz; Tiefe als „Tiefe im Standbild · geschätzt erreicht“. (a)-Punkte 1–4 der 4. Runde damit im Code und auf dem Foto erledigt; offene Punkte (b)/(c) unverändert.
