# Nachprüfung Rotstift (Margino)

## Lauf 1 · 22.12.2026 · Funktion (frischer Prüfer, Stand 2a7c85921, CI 50963788964 grün, 38 Tests)
# Nachprüfung Funktion Margino (Rotstift) · Stand 2a7c85921 (Quellen = 16367f8c4) · CI 50963788964 grün
Belegt im Protokoll: AbnahmeTests 9/9, DataSheetTests 4/4, Rotstift gesamt 38 Tests, 0 Fehler. check_strings: „Übersetzungen OK“, alle neuen Schlüssel in 8 Sprachen.

| ID | Urteil | Beleg / schlimmster Befund |
|---|---|---|
| P1 | bestanden | RootView.swift:43 `scan.images` (Kern: nach dem Schwärzen, ScanFlow.swift:430/436); SourceCompareSheet zeigt jede Seite mit „Seite n von m“ (OpenCheck.swift:174-186); Bild 4p-zwei-seiten zeigt Seite 1 und 2. Kein Test in der App, nur das Bild (2. Seite ist ein Beispielbild aus dem Bündel, RootView.swift:136). |
| P2 | bestanden | `merging(reply:)` (Models.swift:102), ResultDraft.swift:52/80; Tests testReplyOnlyAddsTheAnswer, testSaveAskSaveGivesExactlyOneCorrection (genau 1 Arbeit, Entscheidung bleibt). Geprüft wird ResultDraft, nicht die Verdrahtung in RootView (`.id(scan.question)`, RootView.swift:73). |
| P3 | teilweise | Datenschutz: Die Rückfrage aus der Mappe sendet die gespeicherten Seiten erneut (CorrectionDetailView.swift:182 `analyze(imagesJPEG: pages)`). APP.md (unverändert) sagt: `user_question` nur „im Ergebnis“ (APP.md:55), „Nicht gesendet: … Fotos aus dem Verlauf“ (APP.md:61), „Ein gespeichertes Ergebnis wird … ohne neuen Versand“ (APP.md:47). Abnahme verlangte „0 Bilder“; der Test erwartet 2 (DataSheetTests.swift `testFolderAskSendsOnlyTheDataSheetFields`, `expectImages: 2`). Keine Zugangsprüfung (`core.gate`) vor dem Senden: auch ohne Abo 3 KI-Aufrufe je gespeicherter Arbeit. |
| P4 | bestanden | `pagesData` mit externalStorage (Models.swift:310); testAllPagesSurviveReload (Datei-Speicher, 2 Seiten nach Neuladen); Bild 5e-mappe-blatt zeigt „Blatt ansehen“. Umzug: neue Felder optional oder mit Standardwert (`asksUsed = 0`, `lastQuestion = ""`), kein VersionedSchema (RotstiftApp.swift:39); kein Test mit einem alten Speicher (testOldWorkWithoutPagesShowsPreview legt nur ein neues Objekt an). Alte Arbeiten: der Text „Das ganze Blatt, wie es gesendet wurde“ (source.hint) steht über einer 640-px-Vorschau nur von Seite 1. |
| P5 | teilweise | Text in 8 Sprachen „Seite 4 oder Lösungsblatt“ (de:297 usw.), Test testFourthSlotIsPageFourOrAnswerKey prüft nur, ob „4“ im Titel steht (eine Sprache). Verlangtes Bildschirmfoto der Kamera nach dem 3. Foto fehlt (keine Zeile in screenshots.txt). |
| P6 | teilweise | Löschen per Wischen, in der Mappe und bei „Alle Daten“ über `FollowUp.delete` (Grading.swift:184, OtherViews.swift:62/483, CorrectionDetailView.swift:102). Verlangt war ein Simulator-Test mit `pendingNotificationRequests`; die Tests ersetzen `cancel` durch eine Attrappe (testDeletingCancelsTheRepeatReminder, testDeleteAllFindsEveryRepeatReminderAndClearsGoalLog). Der Teil, der die offenen Erinnerungen abfragt (Grading.swift:202-206), ist ungetestet. |
| P7 | bestanden | close() fragt bei `saved == nil` (CorrectionResultView.swift:96-105, 147-153); Bild 4q-schliessen-rueckfrage. Bild 4q stammt von 03:30, also vor 16367f8c4 (Knöpfe mit Umbruch „Ist richtig“). Im Beispiel-Modus sagt close.body „schon gezählt“, obwohl nichts gezählt wird. |
| P8 | bestanden | `usesPassMark`/`passLine` (Grading.swift:54-68); Stepper mit eigenem Schlüssel ausgeblendet, Hinweis profile.pass.custom (OtherViews.swift:428-433); Test testCustomKeyIgnoresPassMarkAndDrivesThePassLine (Note bei 40/50/60 % gleich, Linie 51). Kleinigkeit: ProgressScreen beobachtet die `rotstift.limits.*`-Schlüssel nicht (OtherViews.swift:260), die Linie wird erst beim nächsten Neuzeichnen neu berechnet. |

## Neue Aufgaben
- **Rotstift-P3b (Inhaber: ja).** Entweder APP.md:47/55/61 ehrlich anpassen („Frag nach“ auch aus der Mappe: die gespeicherten, geschwärzten Seiten gehen erneut hinaus) und den Inhaber fragen; oder CorrectionDetailView.swift:182 auf `AnalysisClient.followUp` umstellen (0 Bilder, `previous_result`) und `previous_result` ins Datenblatt aufnehmen, Test auf `expectImages: 0`. Zusätzlich vor dem Senden `core.gate`/`purchases.hasAccess` prüfen oder die Entscheidung begründen.
- **Rotstift-P4b.** AbnahmeTests: Test für den Umzug (Speicher mit Schema ohne `pagesData/asksUsed/lastQuestion` anlegen, mit dem aktuellen Modell öffnen; Arbeit lesbar, `sheetPages` = Vorschau). source.hint für ältere Arbeiten ohne Seiten abschwächen (CorrectionDetailView.swift:180, eigener Text in 8 Sprachen).
- **Rotstift-P5b.** screenshots.txt: Bild der Kamera nach dem 3. Foto (4. Platz „Seite 4 oder Lösungsblatt“) aufnehmen.
- **Rotstift-P6b.** Test im Simulator: echte Erinnerung mit `repeatReminderID` anlegen, `FollowUp.delete` mit echtem `Reminders.cancel`, danach fehlt die id in `pendingNotificationRequests()`; ebenso `cancelAllReminders()`.
- **Rotstift-P7b.** Bilder 4-ergebnis, 4b, 4q nach 16367f8c4 neu aufnehmen; close.body im Beispiel-Modus ohne „schon gezählt“.

Reaktion: P3b – Frag nach in der Mappe abgeschaltet (FolderAsk.enabled = false), bis der Inhaber das Datenblatt entscheidet. Design-Noten folgen mit neuen Bildern.

## Lauf 1 · 22.12.2026 · Design (frischer Prüfer, 34 Bilder, Stand 5137c425f)
Noten vorher (Blindprüfung 22.12.): 6 · 7 · 6 · 6 · 5 → nachher: leicht/modern 7 · menschlich 6 · eigenständig 4 · Klarheit 8 · Handwerk 4. Ziel 9 nicht erreicht → Lauf 2.

# Margino (Rotstift) – Design-Blindprüfung 22.12.2026
Grundlage: docs/screenshots/Rotstift-*.jpg (34 Bilder). Gauth-Bilder fehlen im Repo (entwuerfe/bilder = eigene Entwürfe); Gauth aus Kenntnis:
startet direkt in der Kamera mit Zuschneide-Rahmen, dunkle Fläche + Limetten-Akzent, Lösung als Schritt-Karten. Eindeutig wiedererkennbar.

## Noten
| Kriterium | Note | Begründung am Bild |
|---|---|---|
| leicht/modern | 7 | 3-heute, 4-ergebnis: weißer Grund #FFFFFF (gemessen), SF Pro, ein schwarzer Pillenknopf, feine Karten – sauber wie Cal AI. Abzug: graues Band hinter dem Knopf (4-ergebnis unten), 8-bezahlseite mit 5 Absätzen Grautext in ~11 pt. |
| menschlich statt KI | 6 | 2-schwaerzen (schwarze Balken übers Blatt) und 1-begruessung (rot/blau korrigierter Satz) wirken gemacht. Sonst iOS-Standardliste: 3-zustimmung Symbol im runden Grau-Kästchen je Absatz, 8-bezahlseite schwarzes Squircle mit Haken, Prüf-Chips in Pastell (4-ergebnis). |
| eigenständig | 4 | Reines Schwarz/Weiß ohne eigene Akzentfarbe; Heute/Mappe/Lernstand könnten jede Foto-App sein. Das Foto auf 4-ergebnis/4g bleibt unmarkiert – der „Rotstift“ aus 1-begruessung taucht im Produkt nicht mehr auf. |
| Klarheit | 8 | 3-heute: ein Knopf „Neue Arbeit fotografieren“ oben, klar. 4-ergebnis: „4 von 6 richtig“ + „Erst diese Stelle prüfen“ mit drei Antworten – in 2 s verstanden. Abzug: 5e-mappe-blatt Schritt 1 durchgestrichen, schwebender Knopf verdeckt Schritt 2. |
| Handwerk | 4 | 10-heute-grosse-schrift „Rech-/nen: Ein…“, „Mathe · 22.…“; 10b Achse „23.… 30.… 7. D…“ + abgeschnittene „2“; bezahlseite-groesste-schrift Plan-Karte und „Günstiger“ abgeschnitten, X 40 pt; 4q Hinweisblase überdeckt „Schließ…“; 6-lernstand Achsenlabel „2“ am Rand; 6b Titel unter Menüleiste abgeschnitten; 5-mappe.jpg zeigt den Home-Bildschirm statt der Mappe; Vorschaubilder in Listen (3-heute, 5d) graue, unlesbare 44-pt-Fotos. |

## Verbesserungen
**Rotstift-D1 Markenzeichen „Rotstift auf dem Foto“** – 4-ergebnis, 4g, 4h, 4i, 4p. Stört: Foto ist totes Bild, Ergebnis nur als Liste darunter.
Lösung: Auf dem Foto neben jeder erkannten Aufgabe eine handgezeichnete Marke in Akzent Koralle #FF5A4E: Haken (richtig), Strich-Kreuz (falsch), Kreis mit „?“ (offen); Strich 2.5 pt, runde Enden, leicht unregelmäßiger Pfad (3 Varianten je Typ), beim Öffnen 0,25 s nacheinander „gezeichnet“. Tippen auf eine Marke springt zur Aufgabe. Koralle nur hier, für „offen“ und den aktiven Reiter – sonst Schwarz bleibt.
Abnahme: 4-ergebnis neu zeigt 6 Marken auf dem Blatt (✗ bei a, ? bei e), keine andere Fläche ist koralle.

**Rotstift-D2 Große Schrift** – 10-heute-grosse-schrift, 10b, bezahlseite-groesste-schrift. Lösung: ab Schriftgrad XL Zeilen senkrecht stapeln (Titel bis 3 Zeilen ohne Silbentrennung, Prozent unter dem Titel, Vorschaubild weg); Diagramm nur 3 Datumsmarken, Achsenzahlen innerhalb 16 pt Rand; Bezahlseite ganz scrollbar, Etikett „Günstiger pro Monat“ eigene Zeile, X fest 30 pt.
Abnahme: kein „…“ und kein Trennstrich mitten im Wort auf den drei Bildern, Plan-Karte vollständig sichtbar.

**Rotstift-D3 Überdeckungen** – 4q, 5e-mappe-blatt. Lösung: 4q Rückfrage als Blatt von unten (Speichern schwarz 52 pt, Verwerfen Text #E5484D), keine Blase über der Kopfzeile. 5e schwebenden Knopf „Arbeit korrigieren“ in festen Fußbereich (weiß, Linie oben 1 px #ECEDF0), Liste mit 96 pt Innenabstand unten; erledigte Schritte mit Haken statt Durchstreichen.
Abnahme: „Schließen“ ganz lesbar, Schritt 2 voll sichtbar.

**Rotstift-D4 Listen-Vorschau** – 3-heute, 5d, 9-heute-dunkel. Lösung: graues Foto-Kästchen 44 pt ersetzen durch Ergebnis als Zahl in SF Pro Rounded 17 pt semibold in 40-pt-Kreis, Linie 1.5 pt #ECEDF0, Füllstand als Bogen in Schwarz (offen: Koralle-Punkt). Prozent rechts entfällt.
Abnahme: drei Zeilen auf 3-heute unterscheidbar ohne Lesen des Titels.

**Rotstift-D5 Fußbereich und Prüf-Chips** – 4-ergebnis, 4i. Lösung: graues Band unten weg, weißer Grund + Linie #ECEDF0; Chips gleich: 36 pt hoch, Linie 1 px #D9DBE0, Text #111; gewählter Chip gefüllt #111/weiß. Kein Pastellgrün/-rot.
Abnahme: drei gleich schwere Chips, Fußbereich weiß.

**Rotstift-D6 Bezahlseite + Zustimmung leichter** – 8-bezahlseite, 3-zustimmung. Lösung: Squircle-Symbol durch Marke aus D1 (Haken in Koralle, 56 pt) ersetzen; Kleintext min. 13 pt #6B7280, höchstens 2 Absätze; 3-zustimmung runde Grau-Kästchen weg, Linien-Symbole 20 pt ohne Fläche. 5-mappe.jpg neu aufnehmen.
Abnahme: keine Schrift unter 13 pt auf 8-bezahlseite, kein Symbol-Kästchen auf 3-zustimmung.

## Lauf 2 · 22.12.2026 · Funktion + Design (neuer frischer Prüfer, Stand 37465e8ab, CI 50980276144 grün)
Noten vorher (Lauf 1): 7 · 6 · 4 · 8 · 4 → nachher: 7 · 6 · 5 · 8 · 6. Ziel 9 nicht erreicht → Lauf 3.

# Nachprüfung Margino (Apps/Rotstift), Lauf 2 – unabhängig
Stand 37465e8ab (Zweig claude/hausaufgaben-leitbild). CI 50980276144 grün, headSha 0f8418a23; danach nur Bilder und UEBERGABE.md geändert. `cd proxy && npm test`: 93/93 bestanden.

## a) Funktion
| ID | Urteil | Beleg / Widerlegungsversuch |
|---|---|---|
| P1 | bestanden | SourceCompareSheet zeigt alle Seiten mit „Seite n von m“ (OpenCheck.swift:324-328); RootView.swift:44 gibt `scan.images` weiter; Bild Rotstift-4p-zwei-seiten.jpg zeigt Seite 1 von 2 und Seite 2 von 2. Die Mini-Vorschau in OpenCheckCard zeigt nur Seite 1 (:34), öffnet aber alle. |
| P2 | bestanden | `merging(reply:)` + ResultDraft.save (ResultDraft.swift:47-67); Tests testReplyOnlyAddsTheAnswer, testSaveAskSaveGivesExactlyOneCorrection (genau 1 Arbeit, Entscheidung bleibt). |
| P3 | aus (bestätigt) | `FolderAsk.enabled = false` (ResultDraft.swift:83); AskCard nur hinter diesem Schalter (CorrectionDetailView.swift:53), `ask()` sonst nicht erreichbar. Kein neues Feld: testFolderAskSendsOnlyTheDataSheetFields (kein `previous_result`, kein Name). Braucht Inhaber. |
| P4 | bestanden | `pagesData` externalStorage (Models.swift:325); testAllPagesSurviveReload (2 Seiten nach Neuladen aus Datei); Knopf „Blatt ansehen“ auf Rotstift-5e-mappe-blatt.jpg. |
| P4b | bestanden | testStoreFromBeforePagesOpensWithCurrentModel: alter Speicher (AlterSpeicher.Correction, ohne pagesData/asksUsed/lastQuestion/mark) öffnet, 6 Aufgaben, keine Zeichen, `hasStoredPages == false`; ehrlicher Hinweis `source.hint.preview` in allen 8 Sprachen, genutzt in CorrectionDetailView.swift:89. Kein Bild davon. |
| P5 | teilweise | `scan.key` = „Seite 4 oder Lösungsblatt“ in 8 Sprachen; testFourthSlotIsPageFourOrAnswerKey. Abnahme-Bild „Kamera nach dem 3. Foto“ fehlt (nicht in screenshots.txt). |
| P6 | teilweise | FollowUp.delete bestellt ab (Grading.swift:188-194, OtherViews.swift:62, CorrectionDetailView.swift:107), deleteAll → cancelAllReminders (OtherViews.swift:516-517). Tests nur mit eingespritztem `cancel`; der geforderte Simulator-Beleg über `pendingNotificationRequests` fehlt, der asynchrone Teil in Grading.swift:206-210 ist ungetestet. |
| P7 | bestanden | Alert bei `saved == nil` (CorrectionResultView.swift:103-113, close() :150); Bild Rotstift-4q-schliessen-rueckfrage.jpg. |
| P7b | teilweise | Text ohne „schon gezählt“ in 8 Sprachen (`close.body.demo`). Aber die neue Aussage „Hier wird nichts gezählt“ stimmt laut Kern nicht: im Beispiel-Modus liefert AnalysisClient.swift:116 `fromCache: false`, ScanFlow.swift:672-673 ruft `recordSuccessfulScan()` ohne isDemo-Prüfung → Gratis-Zähler sinkt (Purchases.swift:222). Nur ohne Proxy relevant; Text neutral fassen („Beispiel-Ergebnis. Ohne Speichern …“). |
| P8 | bestanden | Stepper bei eigenem Schlüssel ersetzt durch Hinweis (OtherViews.swift:460-472); Linie aus Schlüssel (:274, Grading.swift:60); testCustomKeyIgnoresPassMarkAndDrivesThePassLine. |
| mark | bestanden | Schema `mark {page,x,y}` + cleanMark (correction.ts:36, :146-162), Proxy-Test „mark im Schema und bereinigt“; App liest tolerant (Models.swift:172, page 0/außerhalb/Text → nil), testInvalidMarkIsIgnored, testMarksFollowTheSheetAndTheDecisions; Seite außerhalb der Fotos verworfen (OpenCheck.swift:183). Offen: Proxy noch nicht veröffentlicht (UEBERGABE.md), bis dahin keine Zeichen im echten Betrieb. |
| Datenschutz | bestanden | Gesendet nur app/locale/region/context(description,user_question,role,level)/images + X-Device-Id (DataSheetTests, 4 Tests); `mark` kommt nur in der Antwort; gespeichert nur geschwärzte Seiten, lokal. Nichts über APP.md:49-57 hinaus. |

## b) Design (Bilder docs/screenshots/Rotstift-*.jpg, 34 Stück angesehen)
| Note | Wert | Begründung am Bild |
|---|---|---|
| leicht/modern | 7 | Weiß, SF Pro, eine schwarze Pille (4-ergebnis, 3-heute). Schwer: 2-pt-Schwarzrahmen um „Fehler verstehen“ (5e), graue Gruppenflächen im Profil (7-profil), grauer Sheet-Grund (2b). |
| menschlich statt KI | 6 | Handgezogene Koralle-Haken/Kreuz/„?“ auf dem Blatt (4-ergebnis) wirken echt; Rest ist iOS-Standard: Symbole im grauen Kreis (3-heute „?“, Zielscheibe), Prozentringe 78/65, Liste an Liste. |
| eigenständig | 5 | Graphit + Schwarz-Pille = Cal-AI-Kopie; Koralle nur im Foto. Gegen Gauth (blau/türkis, Chat-Lösungskarten) anders, aber ohne eigenes Wiedererkennungsbild außerhalb des Fotos. |
| Klarheit | 8 | 4-ergebnis: „4 von 6 richtig“ → „Erst diese Stelle prüfen“ → 3 gleich schwere Chips → 1 Hauptknopf. Schwach: „Punkte stimmen so“ sieht deaktiviert aus (4j, 5e). |
| Handwerk | 6 | Zeichen überdecken Antworten und einander (4-ergebnis: Haken b/d/f auf „162“, „155“, „54“, „?“ und Haken bei e/d berühren sich); „1 Aufgaben mit Fehlern“ (5e, follow.understand.d); ~48 pt tote Fläche zwischen „Blatt ansehen“ und „Punkte sind geschätzt“ (5e); Badge „Günstiger“ abgeschnitten (bezahlseite-groesste-schrift); drei Farbsysteme: Koralle #FF5A4E (Foto), Rot #D7263D/Grün #1F9D55 (Liste 4h), Bernstein (offen, 4b). |

## Verbesserungen
1. **Rotstift-D7 Zeichen am Rand (4-ergebnis, 4f, 4p).** Größe 26→18 pt, Strich 2,5→2 pt; x nicht „Antwort + 34 pt“, sondern eigene Randspalte rechts der längsten Antwort der Seite (max(mark.x)+0,06, OpenCheck.swift:207), Mindestabstand senkrecht 20 pt, sonst nach rechts versetzen. Abnahme: auf 4-ergebnis berührt kein Zeichen eine Ziffer oder ein anderes Zeichen.
2. **Rotstift-D8 Markenzeichen „Rotstift-Note“ (3-heute, 5-mappe, 5e).** Prozentringe (80/78/65) ersetzen durch die handgezogene Koralle-Einkreisung (HandMark-Strich, #FF5A4E, 2 pt, 36 pt) um Note bzw. Punkte, leicht schief wie vom Lehrer; dieselbe Kreisform groß (72 pt) im Kopf von 5e statt leerer Fläche. Abnahme: auf 3-heute/5-mappe kein grauer Ring mehr, jede Zeile trägt die eingekreiste Zahl.
3. **Rotstift-D9 Ein Farbsystem (4b, 4h, 4m).** Kreuz und „?“ in der Aufgabenliste in Koralle #FF5A4E, Haken Graphit #1C1C1E statt Grün #1F9D55/Rot #D7263D; offene Karte: Rand 1 pt #FF5A4E statt Bernstein-Fläche. Abnahme: auf 4h keine grünen/roten Symbole mehr, Liste und Foto gleiche Farbe.
4. **Rotstift-D10 Mappe-Detail ruhiger (5e).** Lücke unter „Blatt ansehen“ auf 16 pt; aktueller Schritt: Rand 1 pt #ECEDF0 + 3 pt Koralle-Strich links statt 2 pt Schwarz; „Punkte stimmen so“ als Chip weiß, Rand 1 pt #D1D5DB, Text #111827; „%d Aufgabe(n)“ per Plural-Regel in 8 Sprachen. Abnahme: 5e zeigt „1 Aufgabe mit Fehlern“, kein schwarzer Kasten.
5. **Rotstift-D11 Blatt zuschneiden (4-ergebnis).** Fotohöhe 300→220 pt und oben auf Inhalt zuschneiden (leere Heftlinien unten ~40 % der Fläche). Abnahme: „4 von 6 richtig“ und „Erst diese Stelle prüfen“ samt Chips ohne Rollen über dem Hauptknopf.
6. **Rotstift-D12 Größte Schrift Bezahlseite.** Badge „Günstiger pro Monat“ unter den Titel, mehrzeilig. Abnahme: bezahlseite-groesste-schrift ohne abgeschnittenen Text.

## Lauf 3 · 22.12.2026 · Funktion (neuer frischer Prüfer, Stand 7b4aef7e5, CI 51029889409: App-Bau + App-Tests grün, Kern-Tests abgebrochen/Wartezeit)
| ID | Urteil | Kurzbeleg |
|---|---|---|
| P1 | bestanden | alle Seiten „Seite n von m“ (OpenCheck.swift:419-423) |
| P2 | bestanden | testReplyOnlyAddsTheAnswer, testSaveAskSaveGivesExactlyOneCorrection |
| P3 | braucht Inhaber | aus (FolderAsk.enabled=false); Weg (a) nur Text + previous_result ins Datenblatt oder (b) APP.md ändern |
| P4 | bestanden | testAllPagesSurviveReload, testStoreFromBeforePagesOpensWithCurrentModel |
| P5 / P5b | teilweise / nicht bestanden | Text da; Kamera-Bild fehlt, ohne Kern machbar über -qaShutter + UI-Test |
| P6 / P6b | bestanden | RepeatReminderCenter + 2 Tests mit Attrappe |
| P7 / P7b | bestanden | Rückfrage beim Schließen; Demo-Text ohne Zähler-Aussage (8 Sprachen) |
| P8 | bestanden | testCustomKeyIgnoresPassMarkAndDrivesThePassLine |
| mark | bestanden | cleanMark + testInvalidMarkIsIgnored |
| Datenschutz | teilweise | Kern sendet zusätzlich `services` (AnalysisClient.swift:140), nicht im Datenblatt; Test ohne consentService |
| D7 Code | teilweise | Spalte nach Antwort-Mitte; breite Antworten überdeckt, Ausweichen nach innen, Zeichen still verworfen |
| D9 Code | teilweise | Bernstein 0xE0A400 (CorrectionResultView.swift:506); PDF-Haken Koralle statt Graphit (SheetExport.swift:84) |
| D10 Plural | bestanden | follow.understand.d.one in 8 Sprachen |
Neu: close.body „schon gezählt“ falsch bei Abo/Zwischenspeicher; Einzahl fehlt bei ask.left, result.practice.title, en text.count; Leseprüfung zeigt immer Seite 1 statt mark.page; SheetPhotoStrip-Höhe nur nach Seite 1; FolderAsk.perWork doppelt zu ScanLimits.reanalyses; ask.none verspricht Speichern vor dem Speichern; Risiko Speichern→Löschen→erneut Speichern ungetestet.
→ Lauf 4 (Bau), Design-Prüfung Lauf 3 folgt mit neuen Bildern.

## Lauf 3 · 22.12.2026 · Design (neuer frischer Prüfer, Bilder ef032e0fb aus Stand 7b4aef7e5, Maßstab Cal AI)
Noten vorher (Lauf 2): 7 · 6 · 5 · 8 · 6 → nachher: leicht/modern 7 · menschlich 7 · eigenständig 6 · Klarheit 6 · Handwerk 5. Ziel 9 nicht erreicht → Lauf 5 (Bau).
Hauptbefunde: abgeschnitten „Ohne We…“ (4i), „Sachkun…“ (6/6b/10b), Achse „19.…“; Kindertext „mit Kreuz“ ohne Kreuz-Chip (4g/4k); doppelter Offen-Punkt (3-heute); Zählung dreifach (4-ergebnis); zwei Hauptknöpfe (6b); Kopfleiste mit 4 Teilen (4); Heute ohne große Zahl, 124 px leer; „Plus/|Minus“-Umbruch; Fragebogen-Zeilen nicht antippbar (Kern-Variante); Liste-Haken schwarz statt Koralle; Paywall-Symbol generisch; Untergrund uneinheitlich (7-profil, 2b, 4p); 215 px leer unter Korrekturbogen; Bilddaten uneinheitlich.
Verbesserungen Rotstift-D13 … D30 (D26, D27, Teile von D23/D25/D28 liegen im Kern).


# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts an der App geändert. Nur Funktion, keine Design-Noten. Quelltext gelesen; Rechenprüfung, Lese-Auswahl und Übungsblatt-Lösungen unter Linux nachgerechnet, Nachschritt des Vermittlers mit eigenen Antworten ausgeführt. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Heute geprüft | `02f0a7a24f23743c38df173f618ec960c8d24c9a` (26.12.) | **kein Prüflauf** zu diesem Stand (`gh run list --commit`) |
| Letzte Läufe auf dem Zweig (22.12.) | CI 51138535584 und 51095166418 | beide rot; Bildschirmfotos 51087385296 grün |
| Letzter Stand mit grünen Tests laut Commit-Text | `9a6e3a2ae` (26.12.) | „129 Tests grün“, kein Lauf dazu bei GitHub; danach fünf Commits ohne Nachweis |

Pfade ohne Ordner liegen unter `Apps/Rotstift/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Nichts Schweres, keine Hauptfunktion verloren, aber sieben mittlere Mängel (N1 bis N7). Am wichtigsten: Die App rechnet einfache Aufgaben selbst nach, benutzt das aber nicht, um das Urteil der KI zu prüfen (N1).

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Eigenes Nachrechnen des KI-Urteils | **nicht bestanden** | N1 |
| Rückfrage bei unsicherer Lesung | Rückfrage da, Note gesperrt, bis entschieden; Folge der Antwort fehlerhaft | Models:180-193, correction.ts:133, `testOpenTaskIsNeitherRightNorWrongUntilDecided`; N2 |
| Zahlen- und Kommaschreibweise | bestanden | nachgerechnet: „1.200“, „1 200“, „1'200“, „1,200“, „0,5“, „-3“, „56,0“ gelten; Mehrdeutiges bekommt kein Eingabefeld (AnswerCheck); Rest K1 |
| Noten je Land | bestanden | `testSuggestedScaleFitsTheCountry`, `testLinearScales`, `testPortugueseLevels` |
| Lernhilfe statt Lösung bei Aufgaben | bestanden | Frage, eigener Versuch oder Tipp, erst dann der Weg; `testThinkPageNeverOpensTheSolutionByItself` |
| Lernhilfe statt Lösung bei freien Texten | **nicht bestanden** | N5 |
| Übungsblatt | Lösungen auf eigener Seite, aber teils falsch | N4 |
| Mehrseitige Blätter | bestanden | bis vier Seiten, alle gespeichert, Zeichen je Seite; Sheet:36-46, Recipe:108-114 |
| Verlauf je Kind | bestanden | ProgressScreen:20-35, `testLearnerFilterEndsWhenTheProfileIsGone`; Rest K3 |
| Name, Klasse, Datum schwärzen | bestanden | nur auf dem iPhone, Vorschau „So geht es hinaus“; `testRedactionKnowsNameFieldsInEveryLanguage`; Rest K4 |
| Zustimmung | bestanden | ohne sie keine Anfrage, `testNoRequestWithoutConsent`; Zurücknehmen im Profil. Dass Erwachsene zustimmen sollen, steht als Satz da, eine Altersabfrage gibt es nicht (Recipe:65, privacy.html) |
| Was das Gerät verlässt | bestanden | APP.md, consent.note, privacy.html und `DataSheetTests` stimmen überein, auch `services` |
| C617.1 in PrivacyInfo.xcprivacy | **nicht bestanden** | N7 |
| Text „noch nicht möglich“ | bestanden | kommt in App und Kern nicht vor |
| Gratis-Grenzen | bestanden, außer ohne KI-Adresse | 3 gratis; unlesbar, Fehler und Rückfrage zählen nicht (ScanFlow:676-678) |
| Ohne Netz | bestanden | eigener Satz, Fotos bleiben, „Noch einmal“, nichts gezählt (ScanFlow:583-598) |
| Ohne KI-Adresse | **nicht bestanden** | N3 |
| Erinnerung vor Ende des Gratis-Tests | bestanden | zwei Tage vorher, PremiumPage:344-348 |
| Alle Daten löschen | bestanden | Arbeiten, Zwischenergebnisse, PDFs, Erinnerungen, Lernziele; ProfileScreen:543-554, Grading:313-336 |
| 8 Sprachen | bestanden | `scripts/check_strings.py`: „Übersetzungen OK“ |
| Vermittler-Tests zur Korrektur | bestanden | 6 von 6 |
| Tests abgeschwächt oder entfernt | teilweise | 136 Tests statt 44 (`7b4aef7e5`). Weggefallen sind sechs Prüfungen (`ba6a798fd`): vier zu alter Zeichen-Spalte, Kopfzeile und Achse, dazu `testOpenCheckPreviewShowsThePageOfTheOpenTask` und `testStripHeightFollowsTheShownPage`. Das Verhalten der beiden letzten gibt es noch (Sheet:36-46, `pagerHeight`), es ist jetzt ohne Test: bitte nachziehen |

## 2. Mittlere Mängel

### N1: Ein falsches KI-Urteil wird nicht bemerkt, obwohl die App selbst rechnen kann
- **Ablauf:** Antwortet die KI zu „7 · 8 =“ mit „56, falsch, sicher“ oder „54, richtig, sicher“, steht das so auf dem Blatt, in Punkten, Note, Mappe und PDF. Nachgerechnet: Die App kommt selbst auf 56, die Aufgabe bleibt trotzdem nicht offen. Der Nachschritt im Vermittler lässt beide Fälle durch.
- **Ursache:** `AnswerCheck` wird nur für das Eingabefeld des Kindes benutzt, nie für das Urteil. `finalizeCorrection` (correction.ts:127-151) vergleicht Antwort und Lösung nur bei freien Texten.
- **Häufigkeit:** selten je Aufgabe, bei vielen Rechenblättern im Alltag aber zu erwarten. Es ist der Kern der App.
- **Lösung:** Nach dem Einlesen jede nachrechenbare Aufgabe prüfen. Passt das Urteil nicht zur eigenen Rechnung, oder ist die Lösung der KI falsch, Aufgabe auf „prüfen“ setzen. Ebenso, wenn Antwort und Lösung dieselbe Zahl sind, das Urteil aber „falsch“ heißt. Nur offen stellen, nie still umdrehen: Auch die Abschrift kann falsch sein.
- **Test:** „56/56/falsch“, „54/56/richtig“, „56/54/falsch“ und „2,5/2.5/falsch“ sind danach offen; „54/56/falsch“ bleibt entschieden. Dasselbe für `finalizeCorrection`.

### N2: Nach „Was steht da?“ bleibt die alte Lesart stehen
- **Ablauf A:** „124 oder 144?“, man tippt 144. Danach steht bei den richtigen Aufgaben „12 · 12 = 124“ mit Haken, ebenso im Korrekturbogen (nachgerechnet).
- **Ablauf B:** Die KI liest 144, unsicher ist 124. Dann gibt es nur „Ist richtig / Ist falsch“. Bei „falsch“ steht da: „12 · 12 = 144“, falsch.
- **Ursache:** `decide` ändert Urteil und Punkte, nie `studentAnswer` (Models:186-193, OpenCheck:104-111). Anzeige in CorrectionResultView:400, Pieces:198, SheetExport:209.
- **Häufigkeit:** bei jeder so geklärten Stelle, also regelmäßig.
- **Lösung:** Die gewählte Lesart als Antwort übernehmen; beide Lesarten auch dann anbieten, wenn die KI die richtige gelesen hat.
- **Test:** nach Wahl von 144 ist `studentAnswer` 144; im Fall B stehen beide Zahlen zur Wahl, und nach 124 lautet die Antwort 124. `testOpenTaskIsNeitherRightNorWrongUntilDecided` prüft heute nur Urteil und Punkte.

### N3: Ohne KI-Adresse erscheint ein Beispiel als Ergebnis des eigenen Fotos
- **Ablauf:** Eigenes Blatt fotografieren, es erscheint die Beispiel-Auswertung („4 von 6 richtig“). Eine der drei Gratis-Korrekturen ist verbraucht. Der Hinweis „Beispiel“ steht nur ganz unten. Nach dem Speichern liegt das Beispiel unter dem eigenen Foto in der Mappe des Kindes, dort mit Zeichen auf dem Blatt und ohne jeden Hinweis.
- **Ursache:** Das Beispiel wird in jedem Bau mitgegeben (RotstiftApp:18-22, AnalysisClient:110-116); gezählt wird trotzdem (ScanFlow:678); die Mappe kennt „Beispiel“ nicht (CorrectionDetailView:229). `testflight.yml` warnt nur.
- **Häufigkeit:** nur in einem Bau ohne Adresse, dort bei jedem Foto.
- **Lösung:** Beispiel nur für Bildschirmfotos und Testbau mitgeben. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen, nichts speichern.
- **Test:** ohne Adresse kommt `.notConfigured`, und die Zahl der freien Korrekturen bleibt gleich.

### N4: Lösungen auf dem Übungsblatt sind bei Texten falsch
- **Ablauf:** Satz mit zwei Fehlern: „Yesterday I go to school and he dont like it.“ Als Lösung druckt das Blatt „Yesterday I went to school and he dont like it.“ Der zweite Fehler steht also in der Lösung, die Aufgabe dazu fällt als doppelt weg. Außerdem ersetzt die App jedes Vorkommen: aus „good“ wird „wentod“, aus „das das“ wird „dass dass“ (nachgerechnet).
- **Ursache:** MistakeCollection, `items(of:)`: `replacingOccurrences` mit nur einer Korrektur; gleiche Frage gilt als dieselbe Aufgabe.
- **Häufigkeit:** oft bei Diktat und Aufsatz, sobald ein Satz zwei Fehler hat.
- **Lösung:** je Satz eine Aufgabe, darin alle Korrekturen an ihrer genauen Stelle (`markedRanges` gibt es schon).
- **Test:** die drei Sätze oben; die Lösung enthält keinen der gemeldeten Fehler mehr.

### N5: Freie Texte zeigen dem Kind sofort die fertige Lösung
- **Ablauf:** Eltern landen nach dem Foto in der Kinderansicht, die laut Kommentar „ohne Lösungen“ ist (CorrectionResultView:56). Bei einem Aufsatz stehen dort sofort jede Verbesserung, der ganze berichtigte Text und die bessere Fassung zum Kopieren.
- **Ursache:** Bei freien Texten gibt es keine Denkfragen (CorrectionResultView:94), die Schlussseite zeigt `TextReviewCard` ungekürzt (Pieces:473-499).
- **Häufigkeit:** jeder freie Text.
- **Lösung:** Dem Kind nur die gelben Stellen mit Fehlerart und Regel zeigen, die Verbesserung je Stelle auf Tippen; berichtigte und bessere Fassung nur in der Elternansicht.
- **Test:** Kinderansicht mit `DemoText` enthält zu Beginn weder `correctedText` noch `improvedText`.

### N6: Bei Eltern ist die Antwort auf „Frag nach“ nicht zu sehen
- **Ablauf:** Eltern stellen eine Frage und warten. Danach stehen sie wieder bei der ersten Denkfrage des Kindes. Die Antwort erscheint erst nach allen Denkfragen oder nach dem Wechsel zu „Eltern“. Versprochen ist: „Die Antwort steht dann oben im Ergebnis“ (`ask.body`).
- **Ursache:** Die Seite wird neu aufgebaut (RootView:79) und beginnt für Eltern immer mit der Kinderansicht (CorrectionResultView:52-59, 211, 372).
- **Häufigkeit:** jede Rückfrage von Eltern zu einem Blatt mit Fehlern. Eine von drei Rückfragen wirkt verloren.
- **Lösung:** Liegt eine neue Antwort vor, in der Elternansicht oben bei der Antwort beginnen.
- **Test:** `startAudience(role: "parent", openCount: 0)` mit Frage ergibt `.adult`.

### N7: C617.1 fehlt in Resources/PrivacyInfo.xcprivacy
- **Ablauf:** Der Kern liest das Änderungsdatum eigener Dateien (ResultCache:40-65). Angegeben ist nur CA92.1. Apple kann das Hochladen beanstanden.
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen. **Test:** Datei im gebauten Paket lesen und beide Gründe verlangen.

## 3. Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | „.5“ statt „0,5“ gilt im Eingabefeld als falsch, in englischen Schulen üblich (AnswerCheck:27) | führenden Punkt oder Komma zulassen. Test in `testAnswerIsReadTolerantly` |
| K2 | Stehen im Hinweis der KI beide Lesarten anders geschrieben als in der Antwort („1,5“ und „1.5“), fehlt die Auswahl der Zahlen | über `readings` vergleichen |
| K3 | Bei mehreren Lernprofilen ist nach jedem Foto wieder das erste gewählt (CorrectionResultView:64). Wer nicht hinsieht, legt die Arbeit beim falschen Kind ab | zuletzt gewähltes Profil vorschlagen |
| K4 | Ein Gesicht auf dem Blatt (Klassenfoto, Ausweis) wird nicht erkannt, und kein Text nennt es. Von Hand abdecken geht. Der freie Hinweis und die Rückfrage gehen ungeprüft hinaus | Gesichter auf dem iPhone suchen (Kern) oder im Tipp nennen; am Textfeld „bitte keine Namen“ |

## 4. Funktionen vorher und heute

Alle da: Foto bis vier Seiten, Lösungsblatt, Schwärzen, Rückfrage, Punkte ändern, Aufgabe nicht werten, Notenschlüssel, Mappe, Fehlersammlung, Übungsblatt, Korrekturbogen, Wiederholen nach einer Woche, Lernziel, Lernprofile, Abo verwalten, Löschen. Verlorene Hauptfunktion: keine gefunden. „Frag nach“ aus der Mappe ist wie vorher aus (Entscheidung des Inhabers).

Vor der Freigabe: Die Zeichen auf dem Foto brauchen die Fassung des Rezepts von diesem Zweig. Auf dem Sammelzweig `870de4ef4` fehlt die Stelle der Antwort (`mark`) in `proxy/src/recipes/correction.ts`. Wird von dort veröffentlicht, bleiben die Blätter ohne Zeichen.

## 5. Nicht prüfbar

- Ob dieser Stand gebaut werden kann und die 136 Tests grün sind: kein Prüflauf.
- Wie oft die KI falsch liest oder falsch urteilt: braucht echte Blätter. Fotos gehen verkleinert hinaus (`sendsFineDetail` aus, Entscheidung offen); bei kleiner Schrift ist das ein Risiko.
- Texterkennung beim Schwärzen, Kamera, Kauf, Mitteilungen: nur auf dem Gerät.
- Wartet auf Fotos: Ergebnis mit geklärter Lesung, freier Text in der Kinderansicht, mehrseitiges Blatt.


# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts an der App geändert. Nur Funktion, keine Design-Noten. Geprüft: `ef5caf17a9b85519fb42cf011117edc8c1d62c6b` gegen `02f0a7a24`. Rechen-, Lesart- und Satzlogik mit dem echten Quelltext unter Linux ausgeführt; nur die Satztrennung war nachgebaut. Prüflauf 52193451971: Übersetzungen und Proxy grün, App-Bau lief beim Schreiben noch. **Es gibt also noch keinen Nachweis, dass dieser Stand baut und die Tests grün sind.** Beim Lesen der geänderten Oberfläche und Tests keinen Übersetzungsfehler gefunden.

**Urteil: nicht bestanden.** N3, N4, N6, N7, K1 bis K4 behoben. N1 behoben bis auf einen neuen schweren Fehler bei Brüchen (P1). N2 und N5 nur teilweise (P2, P3).

## 1. Eigene Liste mit 277 Aufgaben (N1)

| Gruppe | Aufgaben | richtiges Urteil unnötig offen | falsches Kreuz bemerkt | falscher Haken bemerkt |
|---|---|---|---|---|
| Grundrechnen | 60 | 0 | 60 | 60 |
| Große Zahlen je Land | 20 | 0 | 20 | 12 |
| Brüche und gemischte Zahlen | 46 | **20** | 46 | 29 |
| Dezimalzahlen je Land | 37 | 0 | 37 | 35 |
| Rest, nicht aufgehend | 34 | 0 | 34 | 2 |
| Prozent | 12 | 0 | 12 | 0 |
| Einheiten, Uhrzeit | 20 | 0 | 20 | 0 |
| Gleichungen, Platzhalter | 12 | 0 | 12 | 0 |
| Ketten, Punkt vor Strich | 20 | 0 | 20 | 19 |
| Andere Schreibweise der Aufgabe | 16 | 0 | 16 | 3 |
| Summe | 277 | **20** | 277 | 160 |

- „Falsches Kreuz bemerkt“: Antwort und Lösung sind richtig, die KI sagt „falsch“. Das wird immer bemerkt, auch wo die App nicht rechnen kann, weil beide Texte gleich sind.
- „Falscher Haken bemerkt“: Die Lösung der KI ist richtig, die Antwort falsch, die KI sagt „richtig“. Das geht nur bei Aufgaben, die die App rechnen kann.
- Zu viel „bitte nachsehen“ gibt es außerhalb der Brüche in dieser Liste nicht. Rest, Einheiten, Prozent und Uhrzeit stören nicht. Zwei Sonderfälle: P5.

## 2. Mängel

### P1 (schwer, neu): Brüche und gemischte Zahlen werden falsch gerechnet, und das falsche Ergebnis ersetzt die richtige Lösung
- **Ablauf:** „6 : 1/2 =“, Kind schreibt 12, KI sagt richtig. Die App rechnet 6 : 1 : 2 = 3 und meldet „Selbst nachgerechnet: Das Urteil der KI passt hier nicht“. Auf „Ist richtig“ steht dann „6 : 1/2 = **3**“ mit Haken, Lösung 3. Stehen „12 oder 17?“ zur Wahl und man tippt 12, gilt die richtige 12 als **falsch**, „Richtig ist 3“. Danach nimmt auch das Eingabefeld des Kindes die 3 an und die 12 nicht.
- **Weitere:** „2 1/2 · 2“ ergibt 21 statt 5 (das Leerzeichen fällt weg, aus 2 1/2 wird 21/2), „1/2 : 1/4“ ergibt 0,125 statt 2, „1 1/2 + 1/2“ ergibt 6 statt 2, „5 1/2 + 2 1/2“ ergibt 36 statt 8.
- **Ursache:** AnswerCheck `value`/`tokens` behandeln „/“ wie „:“ von links; `clean` entfernt Leerzeichen zwischen Zahlen; Models `settle` schreibt das Ergebnis als Lösung hinein. Vorher war das harmlos, weil die Rechnung nur galt, wenn sie zur Lösung passte.
- **Häufigkeit:** jedes Blatt mit Teilen durch Brüche oder mit gemischten Zahlen (etwa 5. bis 7. Klasse), wenn die KI „1/2“ schreibt und das Ergebnis eine ganze Zahl oder Dezimalzahl ist. Mit „½“ rechnet die App nicht, dort passiert nichts.
- **Lösung:** Bruch als eine Zahl lesen (Zähler/Nenner bindet stärker als „:“ und „·“), „2 1/2“ als gemischte Zahl. Einfacher und sicher: nicht rechnen, wenn „/“ neben „:“, „÷“ oder „/“ steht oder zwei Zahlen nur durch ein Leerzeichen getrennt sind und danach „/“ folgt.
- **Test:** die fünf Aufgaben oben mit richtigem Urteil bleiben unangetastet; nach „Ist richtig“ und nach Wahl von 12 bleiben Antwort und Lösung 12. Ebenso „3/4 : 3/8 = 2“, „4 : 1/4 = 16“, „3 1/2 − 1/2 = 3“. „3/4 − 1/4“ und „35 000 : 7“ gehen weiter.

### P2 (mittel, Rest von N2): Außerhalb reiner Rechnungen widersprechen sich Text und Zeichen weiter
- **Ablauf A:** Diktat, die KI liest „Dort ligt ein Stein.“, Hinweis „'ligt' oder 'liegt'?“. Auf dem Blatt steht „liegt“, man tippt „Ist richtig“. Ergebnis: „Dort **ligt** ein Stein.“ mit Haken, in Ergebnis, Mappe und PDF.
- **Ablauf B:** „5 + __ = 12“, gelesen 1, Lösung 7, „Ist richtig“: „1“ mit Haken, Lösung 7. Ebenso „x = 1“ und „24 cm“.
- **Ablauf C:** Gelesen wurde das Richtige, auf dem Blatt steht es falsch, „Ist falsch“: Kreuz bei „Dort liegt ein Stein.“, darunter „Richtig ist Dort liegt ein Stein.“
- **Ursache:** Auswahl nur, wenn eine Lesart genau die ganze Antwort und höchstens 12 Zeichen lang ist (`options`, `alternative`); sonst gibt `answer(for:correct:)` ohne eigene Rechnung die alte Lesung zurück.
- **Häufigkeit:** bei jedem unsicheren Wort in einem Satz und jeder unsicheren Ziffer in Gleichung oder Platzhalter, die so entschieden wird.
- **Lösung:** Lesarten auch als Teil der Antwort anbieten und nur diese Stelle ersetzen. Bleibt es bei „Ist richtig“ und passt die gelesene Antwort nicht zur Lösung, nicht als Abschrift ausgeben: bei einem Lesehinweis die Lösung übernehmen, sonst „von dir als richtig bestätigt“. Für C siehe P4.
- **Test:** A, B und C; Antwort, Zeichen und Lösung widersprechen sich danach nicht. Auch über `CorrectionSheet` (PDF), das bisher keinen Test dazu hat.

### P3 (mittel, Rest von N5): Die Fehlersammlung zeigt bei freien Texten sofort die Lösung
- **Ablauf:** Lernstand oder Lernziel antippen, Fehlersammlung öffnet sich. Bei Rechnungen steht die Lösung erst nach Tippen da, bei Texten sofort „go → went“ samt Regel (MistakeCollection:104-111).
- **Häufigkeit:** jeder freie Text mit Fehlern. Der Kommentar im Quelltext verspricht das Gegenteil („die Lösung erst auf Tippen“).
- **Lösung:** wie in `TextReviewCard(forChild: true)`: gelbe Stelle, Fehlerart, geprüfte Regel, Verbesserung auf Tippen.
- **Test:** Fehlersammlung mit `DemoText` enthält zu Beginn weder „went“ noch eine verratende Regel.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| P4 | „Ist falsch“, obwohl die gelesene Zahl stimmt: überall steht „Antwort: ?“ und „Geschrieben: ?“ ohne Erklärung. Für Eltern im Moment der Wahl noch zu erraten, später in Mappe und PDF nicht. Bei „17 : 5 = 3,4“ (verlangt war 3 Rest 2) verschwindet sogar die echte Antwort des Kindes. Selten | Statt „?“: „anders als gelesen“ oder kurz nach der Zahl fragen. Steht in der Lösung etwas anderes als die eigene Rechnung (3 Rest 2), die Antwort behalten |
| P5 | Gerundet oder überschlagen: „7 : 8 = 0,88“ und „398 + 204 = 600“ werden offen; nach „Ist richtig“ steht 0,875 und 602 da, was das Kind nie schrieb | Stimmen Antwort und Lösung der KI überein, bei „Ist richtig“ beide lassen. Test mit beiden Aufgaben |
| P6 | Nachgerechnet wird nur mit „=“ am Ende. „7 · 8“, „7 · 8 = __“, „= …“, „= □“, „a) 7 · 8 =“, „7•8 =“ und „1.200 + 300 =“ bleiben ungeprüft, ein falscher Haken fällt dort nicht auf. Das Rezept verlangt nur „the task in a few words“ | Diese Formen in `normalized` aufnehmen oder im Rezept vorgeben. Vor der Freigabe an echten Antworten zählen, wie oft gerechnet wird |
| P7 | Gleiches Wort zweimal falsch im selben Satz, von der KI nur einmal genannt (das Rezept sagt „Do not list the same error twice“): Lösung auf dem Übungsblatt „Mein Hund ist ein guter hund.“ | Liegt der berichtigte Text vor, den Satz daraus nehmen. Test mit diesem Satz |
| P8 | Spanisch: „¿124 o 144?“ bietet keine Auswahl, wenn 144 gelesen wurde (`bare` kennt „¿“ nicht) | „¿“ und „¡“ ergänzen |
| P9 | „Teilweise richtig“ mit gleicher Zahl (Antwortsatz fehlt): wird offen, danach gibt es nur volle oder null Punkte; die Teilpunkte der KI sind weg, lassen sich aber von Hand setzen | Teilpunkte als dritte Wahl anbieten |

## 3. Punkte des Berichts

| Punkt | Urteil | Beleg |
|---|---|---|
| N1 | teilweise | Liste oben; alle vier Fälle des Berichts richtig; Beispieldateien unverändert; P1 |
| N2 | teilweise | reine Rechnungen in 8 Sprachen nachgerechnet, außer P8 richtig; Ergebnis, Mappe, PDF und Fehlersammlung lesen `studentAnswer` (Pieces:198, 237, SheetExport:209, MistakeCollection:136); P2 |
| N3 | bestanden | `demoResult` nur mit `-shotScan`; sonst `.notConfigured` vor jedem Zählen und Speichern (AnalysisClient:110, ScanFlow:670-680), kein „Noch einmal“ |
| N4 | bestanden | 12 eigene Texte mit 1 bis 4 Fehlern je Satz: keine falsche Einsetzung, auch „das das“, „the the“, Kommas, Wortstellung, Französisch; Rest P7 |
| N5 | teilweise | Ergebnis und Mappe gut: erst gelbe Stellen, Fassungen nur für Eltern, verratende Regeln fallen weg; P3 |
| N6 | bestanden | Elternansicht, Antwort vor allem anderen (CorrectionResultView:210-216) |
| N7 | bestanden | C617.1 neben CA92.1 |
| K1 bis K4 | bestanden | Quelltext und Tests; K2 außer P8 |
| Alte Mappen | bestanden | alte Aufgaben ohne die neuen Felder laden, Urteil und Punkte gleich, nichts wird nachträglich offen; am gespeicherten Modell nichts geändert |
| Tests | bestanden | kein alter Test geändert oder entfernt, 290 Zeilen neu. Keiner enthält einen Bruch, deshalb blieb P1 unbemerkt |
| 8 Sprachen, Datenblatt | bestanden | `check_strings.py` OK; APP.md nennt Gesichter, Namen und Nachrechnen |

Verlorene Funktionen: keine gefunden.

## 4. Nicht prüfbar
- Bau und Tests: Ergebnis von 52193451971 abwarten.
- Wie die KI Brüche und Aufgaben wirklich schreibt („1/2“ oder „½“, mit oder ohne „=“): braucht echte Antworten.
- Wartet auf Fotos (52193450477): Schwärz-Seite mit längerem Hinweis, offene Stelle mit „Selbst nachgerechnet“, freier Text in der Kinderansicht.


# 28.12., Funktion nach Lauf 2

Derselbe Prüfer wie nach Lauf 1, nichts an der App geändert. Geprüft nur die Änderungen: `a00be14d372f15f1d06b854711fa7af896c5b583` gegen `ef5caf17a9b85519fb42cf011117edc8c1d62c6b`. Rechen-, Lesart- und Satzcode unter Linux ausgeführt (Satztrennung nachgebaut), Oberfläche und Tests nur gelesen. Prüflauf 52196750967: Übersetzungen und Proxy grün, **der App-Bau lief beim Schreiben noch**. Bau und Tests sind also weiter ohne Nachweis; beim Lesen keinen Übersetzungsfehler gefunden.

**Urteil: noch nicht bestanden, nur wegen Q1 (mittel, neu in Lauf 2).** P1 bis P9 sind behoben. Kein schwerer Mangel mehr.

## 1. 162 neue Aufgaben (keine aus der Liste von Lauf 1)

| Gruppe | Aufgaben | richtig, Haken: unnötig offen | richtig, nur anders geschrieben: offen | falscher Haken unbemerkt | Kreuz an Richtigem unbemerkt, Lösung der KI richtig | dasselbe, Lösung der KI falsch |
|---|---|---|---|---|---|---|
| Brüche | 30 | 0 | 0 | 0 | 0 | 0 |
| Gemischte Zahlen | 14 | 0 | 0 | 0 | 0 | 0 |
| Einheiten | 28 | 0 | 0 | 0 | 0 | 7 |
| Prozent | 20 | 0 | 1 | 0 | 0 | 4 |
| Ketten, Klammern, Minuszahlen | 22 | 0 | 0 | 0 | 0 | 2 |
| Rest, nicht aufgehend | 18 | 0 | 4 | 0 | 0 | 1 |
| Schreibweisen aus mehreren Ländern, Lücken | 30 | 0 | 0 | 0 | 0 | 4 |
| Summe | 162 | **0** | 5 | **0** | **0** | **18** |

- Bei allen 162 Aufgaben und jeder Entscheidung blieben Antwort und Lösung wörtlich stehen, das Zeichen folgte der Entscheidung. Nichts wird umgeschrieben oder ersetzt.
- „Falscher Haken unbemerkt 0“ gilt, wenn die Lösung der KI richtig ist. Macht sie in Antwort und Lösung denselben Fehler, bleiben 17 von 162 unbemerkt.
- Das Eingabefeld des Kindes nahm nie eine falsche und lehnte nie die übliche richtige Zahl ab.
- Sieben „falsche“ Werte meiner Liste waren beim ersten Durchlauf vertippt oder in Wahrheit gleichwertig („3 h 75 min“ ist 4 h 15 min). Ich habe sie berichtigt und alles neu gerechnet; die Tabelle zeigt den zweiten Durchlauf.
- **„6 : 1/2“:** wie entschieden. 12 mit Haken bleibt zu, 12 mit Kreuz und jede 3 werden offen. „12 oder 17?“, 12 gewählt: richtig, Lösung bleibt 12.

## 2. Mängel

### Q1 (mittel, neu): Nicht gekürzt oder nicht umgewandelt gilt als „Antwort und Lösung sind gleich“
- **Ablauf:** „Kürze 12/18“, das Kind schreibt 6/9, Lösung 2/3, die KI sagt zu Recht „falsch“. Die App stellt die Aufgabe offen: „Antwort und Lösung sind gleich, die KI hat sie trotzdem nicht als richtig gewertet.“ Bei „Ist richtig“ gibt es volle Punkte ohne Vermerk. Bei „Ist falsch“ steht in Mappe und PDF: „So gelesen, auf dem Blatt stimmt es aber nicht“, obwohl 6/9 genau so auf dem Blatt steht.
- **Ebenso:** „Simplify 6/8“ mit 6/8, „Schreibe als Dezimalzahl: 3/4“ mit 3/4, „Schreibe als gemischte Zahl: 7/2“ mit 3,5. Im Stand davor blieben alle zu (beide Stände verglichen).
- **Ursache:** AnswerCheck `same` vergleicht jetzt den Wert von Brüchen; die Ausnahme `isUnreduced` gilt nur bei „teilweise richtig“, nicht bei „falsch“.
- **Häufigkeit:** Nicht fertig gekürzt ist der übliche Fehler auf Kürzen- und Umwandeln-Blättern (5. bis 7. Klasse). Es tritt auf, wenn die KI „falsch“ statt „teilweise“ sagt; wie oft, zeigen nur echte Antworten.
- **Lösung:** Gleicher Wert, aber andere Schreibweise ist nur dann ein Zweifel, wenn die App die Aufgabe selbst rechnet („2/8 + 4/8 =“). Bei `same` ohne eigene Rechnung nur wörtliche Gleichheit oder dieselbe Zahl als Dezimalzahl („1,5“ und „1.5“), nicht Bruch gegen Bruch oder Bruch gegen Dezimalzahl.
- **Test:** die vier Aufgaben oben mit „wrong“ bleiben zu; „2/8 + 4/8 = 6/8“, „2,5 / 2.5 / wrong“ und „56 / 56 / wrong“ bleiben offen.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| Q2 | Zwei zulässige Zahlen, die KI sagt richtig, die App fragt trotzdem: „2 : 3“ mit 0,67 und Lösung 2/3; 66,7 % und 67 %; „Miss die Strecke“ 4,9 cm und 5 cm; Kreisumfang 18,84 und 18,85 cm; „Nenne eine gerade Zahl“ (`differs`). Neu in Lauf 2, der Satz dazu stimmt | Passt die Antwort gerundet zur eigenen Rechnung oder zur Lösung, zu lassen. Bei gemessenen Größen erst ab deutlichem Abstand fragen |
| Q3 | Der Vermerk „So gelesen, auf dem Blatt stimmt es aber nicht“ steht auch, wenn richtig gelesen wurde und nur die Form nicht genügt („17 : 5 = 3,4“ statt 3 Rest 2) | Neutral: „Von Hand als falsch gewertet“ |
| Q4 | „10 : 3 = 3“ (auf Ganze gerundet), „8.30 + 0.45 = 9.15“ (Uhrzeit mit Punkt), „23 h 30 min + 45 min = 0 h 15 min“ und eine Nummer wie „3: 7 · 8 =“ gelten als falsch gerechnet. Selten, wird nur offen | Mit Q2 zusammen; Nummer mit Doppelpunkt abtrennen |
| Q5 | Unsichere Ziffer innerhalb einer Zahl („4 oder 8?“ bei 24 cm): keine Auswahl. „Ist richtig“ lässt 24 cm stehen, jetzt ehrlich mit Vermerk | Ziffer einsetzen, wenn sie nur einmal vorkommt |

## 3. Unbemerkte falsche Kreuze (26 im Bericht, 18 bei mir)

- **Einordnung: klein, kein Hindernis.** Es braucht dafür zwei Dinge zugleich: Die KI löst die Aufgabe selbst falsch, und die Aufgabe gehört zu einer Art, die die App nicht rechnet (Flächen, Uhrzeit, Hochzahl, „+ 20 %“, £, $ vor der Zahl, „por“, „24:6“ ohne „=“). Bei richtiger Lösung der KI bleibt kein einziges Kreuz an einer richtigen Antwort unbemerkt.
- **Sagt die App es ehrlich?** Für Erwachsene ja: „Vorschlag der KI“ mit Herkunft in jeder aufgeklappten Aufgabe, „Vorschlag der KI, ohne Gewähr. Es gilt die Bewertung der Lehrkraft.“ unter Ergebnis und Mappe und auf dem PDF (Pieces `originText`, CorrectionResultView:463, SheetExport:275).
- **Lücke beim Kind (Q6, klein):** Eltern beginnen in der Kinderansicht. Dort steht nach „Lösungsweg ansehen“ nur „Richtig ist 34 cm²“; der Hinweis kommt erst auf der Schlussseite. Vorschlag: Bei Aufgaben, die die App nicht nachrechnen konnte, unter dem Lösungsweg „Vorschlag der KI. Kommt es dir komisch vor? Rechnet zusammen nach.“
- Leicht nachzurüsten: „24:6“ ohne „=“, „£“ und „$“ vor der Zahl, „por“, „²“ bei Zahlen.

## 4. Punkte aus Lauf 1

| Punkt | Urteil | Beleg |
|---|---|---|
| P1 | bestanden | 44 neue Bruch- und gemischte Aufgaben ohne Fehler; eigene Werte kommen nie in Antwort oder Lösung |
| P2 | bestanden | „ligt/liegt“ im Satz, „x = 1/7“, „Rest 3/8“, englisch „had/hat“: Text, Zeichen und Lösung passen zusammen. Nicht zu beurteilen: offen mit „Gewählt: …“, bleibt auf derselben Seite. Vermerk in Ergebnis, Mappe, Fehlersammlung, Kinderansicht und PDF |
| P3 | bestanden | Fehlersammlung zeigt gelbe Stelle, Art und geprüfte Regel, Verbesserung erst auf Tippen (gelesen, nicht gelaufen) |
| P4 | bestanden | gelesene Zahl bleibt, auch „3,4“; Wortlaut Q3 |
| P5, P6 | bestanden | 0,88 bleibt zu, 600 bleibt stehen; alle genannten Schreibweisen geprüft; Rest Q2, Q4 |
| P7, P8 | bestanden | doppelter Fehler im Satz in drei eigenen Texten berichtigt; Spanisch über den neuen Test gelesen |
| P9 | bestanden | Teilpunkte als dritte Wahl |
| Zwei geänderte Erwartungen | berechtigt | Lösung bleibt 54 statt 56, Antwort 56 statt „?“: genau das verlangten P1 und P4. Beide sind durch neue Prüfungen ergänzt (Lösung gilt als zweifelhaft; Vermerk), also nicht abgeschwächt |
| Alte Mappen, Beispieldateien, 8 Sprachen | bestanden | laden unverändert, nichts wird nachträglich offen; `check_strings.py` OK; Kern, Proxy und Skripte unverändert |

Wurde mit dem Stand aus Lauf 1 eine falsche Zahl gespeichert („6 : 1/2 = 3“), bleibt sie stehen. Der Stand war nie veröffentlicht, deshalb kein Mangel.

## 5. Nicht prüfbar
- Bau und Tests: Lauf 52196750967 abwarten.
- Ob die KI bei nicht gekürzten Brüchen „falsch“ oder „teilweise“ sagt (Q1) und wie oft sie selbst falsch rechnet: braucht echte Blätter.
- Wartet auf Fotos: neue Vermerke, „Gewählt: …“, drei Knöpfe mit Teilpunkten bei großer Schrift.

# 28.12., Nachbesserung Lauf 2

Stand b048eff02 gegen a00be14d3, nur Q1 bis Q6. Die Rechenteile der App unter Linux übersetzt und mit beiden Ständen gerechnet: 124 eigene Einzelfälle, dazu die alten Listen (277 und 162 Aufgaben). Oberfläche und Tests der App sind nur gelesen.

**Urteil: bestanden.** Kein schwerer und kein mittlerer Mangel mehr. Fünf kleine; R1 sollte vor dem Einreichen behoben werden.

## Q1 bis Q6

| Punkt | Urteil | Beleg |
|---|---|---|
| Q1 | bestanden | 40 Aufgaben mit verlangter Form, nur die Form fehlt, KI „falsch“ oder „teilweise“: 29 behalten das Urteil mit richtigem Grund, 4 fragen neutral nach, 7 behalten das Urteil ohne Grund (wie vorher). Der irreführende Satz „Antwort und Lösung sind gleich“ kommt bei keiner mehr. Ohne verlangte Form („3/8 + 1/8 = 4/8“) fragt die App weiter nach, falsche Werte bleiben falsch |
| Q2 | bestanden, aber zu weit | 0,67 und 2/3, 4,9 und 5 cm bleiben zu; siehe R2 und R3 |
| Q3 | bestanden | „So gelesen, von Hand als falsch gewertet.“; fehlt nur die Form, steht dort der Grund |
| Q4 | bestanden bis auf den Rest | Uhrzeit mit Punkt, über Mitternacht und Nummer stimmen; siehe R1 |
| Q5 | bestanden | 8 eigene Fälle mit einer unsicheren Ziffer (24/28 cm, 136/186, 1,75/1,25 €, 12.3./12.8.): Zahl, Zeichen und Lösung passen zusammen |
| Q6 | bestanden | Satz steht unter dem Lösungsweg (gelesen) |

Gegenprobe: In beiden alten Listen ist keine richtige Antwort unnötig offen, kein Text wird umgeschrieben. Unbemerkte falsche Haken: 7 von 277 (vorher 2) und 1 von 162 (vorher 0, „2 : 11 = 0,2“).

## Empfehlung zu den zwei gelockerten Stellen

- **„50 : 6 = 8“: nachfragen.** In der Grundschule heißt „50 : 6 =“ fast immer „mit Rest“, und der vergessene Rest ist ein typischer Fehler. Ein Haken wäre dort falsch, eine Rückfrage kostet einen Fingertipp. Auch „10 : 3 = 3“ soll wieder offen werden. Dass es zu bleiben soll, war mein eigener Vorschlag in Q4; ich nehme ihn zurück.
- **„2 : 3 = 0,7“: Haken lassen**, solange die Aufgabe keine Genauigkeit nennt. Es ist richtig gerundet. Nennt sie eine („auf zwei Stellen“, „auf Hundertstel“), nachfragen.
- **Geänderte Testerwartung:** Für die fünf Rundungen berechtigt, nicht abgeschwächt. Nicht berechtigt ist die Erwartung, dass „10 : 3 = 3“ ohne Zweifel bleibt.

## Kleine Mängel

R1 bis R4 brauchen eine KI, die eine falsche Antwort als richtig wertet; das dürfte selten sein. Neu durch die Nachbesserung sind R1 (erster Teil), R2, R3 und R4.

| Nr. | Ablauf | Lösung und Test |
|---|---|---|
| R1 | „50 : 6 = 8“ und „17 : 5 = 3“ mit gleicher Lösung behalten den Haken (vorher offen). Steht „mit Rest“ in der Aufgabe, bleibt der Haken sogar bei Lösung „8 Rest 2“ (schon vorher so). Ohne diese Wörter fragt die App bei „8 Rest 2“ richtig nach | `isRoundedToWhole` nur bei „≈“, „runde“, „ungefähr“. Hat die Lösung einen Rest und die Antwort keinen, immer nachfragen. Test: „50 : 6 =“ 8/8 offen, „Rechne mit Rest: 50 : 6 =“ 8 / 8 Rest 2 offen, „50 : 6 ≈“ 8/8 zu |
| R2 | „Runde auf zwei Stellen: 2 : 3“ mit 0,7 statt 0,67, „Runde 3,14159 auf zwei Stellen“ mit 3,1; auch „Ergebnis“ 5,6 statt 5,64 bleibt mit Haken zu | Rundung nur zulassen, wenn keine Genauigkeit genannt ist; ohne eigene Rechnung nur bei Prozent oder Bruch gegen Dezimalzahl |
| R3 | Die 2,5 % Spielraum gelten für jede Länge, jedes Gewicht und jeden Inhalt, auch gerechnete: „Wie weit fährt der Zug?“ 98 statt 100 km, „Umfang des Rechtecks“ 82 statt 80 cm, 40 statt 41 l | Nur bei „miss“, „zeichne“, „schätze“ und Kreisaufgaben (dort höchstens 1 %) |
| R4 | „Finde einen gemeinsamen Nenner von 1/4 und 1/6“ mit 10 statt 12, „Find a number that is half of 18“ mit 8 gelten als freies Beispiel | Nur „nenne/name“ mit gerader, ungerader Zahl, Primzahl oder „Beispiel“ |
| R5 | Nicht erkannt: „in Metern“, „in Minuten“, „in Euro“, „in Prozent“ (Grund fehlt), „Vereinfache“, „unechter Bruch“, „Dezimalzahl: 1/2“ (Rückfrage). Ohne verlangte Einheit bleibt „2 m“ bei Lösung „200 cm“ und KI „falsch“ falsch, ohne Rückfrage (schon vorher) | Wörter ergänzen; bei gleicher Größe in anderer Einheit ebenfalls `sameValue` |

## Nicht prüfbar
- Bau und Tests dieses Standes: Lauf 52199022692 war beim Schreiben noch in der Warteschlange (Übersetzungen und Proxy grün). Der vorige Lauf 52196750967 ist grün.
- Wie oft die KI eine falsche Antwort als richtig wertet: braucht echte Blätter.
- Wartet auf Fotos: Gründe zur Form, Satz unter dem Lösungsweg bei großer Schrift.

# 28.12., Lauf 3

Stand 89394d0cf gegen b048eff02 (R1 bis R5, Extras, Schwärzung, übernommene Kern-Teile). Rechen- und Schwärzungscode beider Stände unter Linux ausgeführt, mit neuen eigenen Listen. Oberfläche, KI-Rezept und Datenschutzseite gelesen. Lauf 52260704469: Übersetzungen und Proxy grün, Kern-Tests und App-Bau noch in der Warteschlange. **Bau und Tests dieses Standes sind damit unbelegt.**

**Urteil: am Quelltext nicht bestanden, nur wegen S1 (mittel).** S1 ist nicht neu, fiel aber bisher nicht auf. R1 bis R5 sind behoben. Kein schwerer Mangel.

## 1. Rechnen

115 neue Aufgaben (7 weitere gestrichen, weil sie schon in den alten Listen standen):

| Gruppe | Zahl | richtige Antwort, KI sagt richtig: unnötig offen | richtige Antwort, KI sagt falsch: unbemerkt | falsche Antwort, KI sagt richtig: unbemerkt | gleicher Fehler in Antwort und Lösung, Haken: unbemerkt |
|---|---|---|---|---|---|
| Plus, Minus, Mal, Geteilt | 24 | 0 | 0 | 0 | 0 |
| Mit Rest | 12 | 0 | 0 | 0 | 3 |
| Komma | 12 | 0 | 0 | 0 | 0 |
| Brüche | 10 | 0 | 0 | 0 | 0 |
| Einheiten, Geld, Zeit | 20 | 0 | 0 | 0 | 3 |
| Prozent | 7 | 0 | 0 | 0 | 2 |
| Klammern, Hochzahl | 12 | 0 | 0 | 0 | 0 |
| Runden, Schätzen | 7 | 0 | 0 | 0 | 7 |
| Andere Schreibweisen | 11 | 0 | 0 | 0 | 3 |
| Summe | 115 | **0** | **0** | **0** | 18 |

- Spalte 3 und 4 gelten, wenn die Lösung der KI stimmt. Die 18 brauchen eine KI, die denselben Fehler wie das Kind macht, bei Aufgaben, die die App nicht rechnet (Text, Runden, Flächen). Wie bisher klein.
- Andere richtige Schreibweisen blieben zu, kein Text wurde umgeschrieben, das Eingabefeld des Kindes urteilte immer richtig.
- Alte Liste mit 277 Aufgaben: unnötig offen 0, gleicher Fehler bemerkt 249. Die Zahlen des Bauers stimmen.

| Punkt | Urteil | Beleg (128 gezielte Einzelfälle zu R1 bis R5 und den Extras, 107 wie erwartet, Rest unten) |
|---|---|---|
| R1 | behoben | vergessener Rest wird in allen 7 eigenen Fällen gefragt, auch „mit Rest“ und bei gleicher Lösung; Rest T1 |
| R2 | behoben | 14 von 14, auch „auf 2 Nachkommastellen“, „2 d.p.“ |
| R3 | behoben | gerechnete Größen fragen ab jeder Abweichung; jetzt etwas zu eng, T2 |
| R4 | behoben | „Finde das Doppelte“, „die nächste Primzahl“ fragen; zu eng, T2 |
| R5 | behoben | 23 von 25; die zwei übrigen („In wie vielen Minuten“, „Wie viele Meter“) sind vertretbar |
| Extras | behoben | Hochzahl, £, $, „por“, „24:6“; Uhrzeit, Maßstab und Verhältnis bleiben in Ruhe |

## 2. Schwärzung

Eigene, erfundene Zeilen im oberen Drittel. Geprüft ist die Regel, nicht die Texterkennung auf Handschrift.

| | vorher (b048eff02) | jetzt |
|---|---|---|
| Name mit Feldwort | 16 von 18 | **18 von 18** |
| Name ohne Feldwort („Emil Sandner“, „Finn Ott 7b“, „Schüler Mia“) | 3 von 12 | **1 von 12** |
| Klasse | 7 von 11 | 7 von 11 |
| Schule | 0 von 15 | 7 von 15 |
| Anschrift, Telefon, Geburtstag | 1 von 18 | 9 von 18 |
| Lehrkraft, Unterschrift | 1 von 7 | 4 von 7 |
| Kopfzeilen in anderen Sprachen | 20 von 32 | 27 von 32 |
| **Persönliches überdeckt, Einzelzeilen** | 48 von 113 | **73 von 113** (40 bleiben offen) |
| Gewöhnliche Aufgaben und Lösungen frei | 60 von 62 | **62 von 62** |
| Sätze mit Feldwort frei | 5 von 38 | **8 von 38** (30 überdeckt) |

- Die 55 von 59 des Bauers gelten für Zeilen mit Feldwort. Zählt man übliche Zeilen ohne Feldwort mit, sind es rund zwei Drittel.
- Der Balken reicht bis zum rechten Rand. In zwei Spalten verdeckt „a) Die Klasse hat 24 Kinder“ auch „b) 7 · 8 = 56“ daneben.
- Unter einem leeren „Name:“ wird die erste kurze Lösung verdeckt („83“, „Hund“, „a) 48“).
- **Folge für den Nutzer:** Er sieht jede Seite mit den Balken, bevor etwas hinausgeht, kann mit dem Finger weitere ziehen und Balken antippen; „So geht es hinaus“ zeigt genau das gesendete Bild (Redaction.swift `RedactionView`, `OutgoingPreview`). Ein offener Name ist damit sichtbar und von Hand zu überdecken.
- **Versprechen:** stimmt. Die App sagt „wo wir sie gefunden haben“ und „Schau in der Vorschau nach“, die Datenschutzseite „eine Hilfe, keine Garantie: Bitte prüfe die Vorschau“. APP.md nennt die Lücke ohne Feldwort. Nirgends steht, dass alles gefunden wird.

## 3. Mängel

### S1 (mittel, schon vorher so): Eine verdeckte Aufgabe wird nicht bemerkt
- **Ablauf:** Englischblatt, oben „What is your name? My name is Ben.“ Die App legt einen Balken darüber, der Nutzer hält ihn für richtig und tippt „So senden“. Die KI erfährt nicht, dass schwarze Balken von der App stammen. Das Rezept kennt für ein leeres Feld nur „unanswered“; „check“ verlangt es bei schwer lesbarer Schrift. Kommt „unanswered“ mit „sure“, zeigt die App ein Kreuz, 0 Punkte und „Nicht bearbeitet“, obwohl das Kind geantwortet hat. Punkte und Note werden zu niedrig. Ist nur der Aufgabentext verdeckt („Die Klasse 4b sammelt 120 Euro“), urteilt die KI ohne die Frage.
- **Häufigkeit:** 30 von 38 Sätzen mit „Klasse“, „Name“, „Datum“, „class“ im oberen Drittel. „My name is …“ und „Ich gehe in die 3. Klasse“ sind typische erste Sätze. Was die KI genau antwortet, ist nicht geprüft (kein echtes Blatt).
- **Fundstelle:** proxy/src/recipes/correction.ts (Regeln zu `student_answer`, `certainty`, kein Wort zu Balken); Recipe.swift `scanConfig`; Models.swift `needsCheck`; Text `scan.redact.hint`; `task.noAnswer`.
- **Lösung (klein, ohne Kern):** (1) Im Rezept: „Schwarze Balken hat die App zum Schutz gelegt. Verdeckt einer eine Aufgabe oder Antwort ganz oder teilweise: nie als nicht bearbeitet oder falsch werten, certainty ‚check‘, in reading_note sagen, dass die Stelle verdeckt ist.“ (2) In `scan.redact.hint` in 8 Sprachen: „Liegt ein Balken über einer Aufgabe, tippe ihn weg, sonst kann sie nicht bewertet werden.“
- **Test:** Proxy-Test, dass der Satz im Rezept steht; Rezepttest mit einem Blatt, auf dem „My name is Ben.“ verdeckt ist: Aufgabe offen statt 0 Punkte.

### Kleine Mängel

| Nr. | Ablauf und Fundstelle | Lösung |
|---|---|---|
| T1 | Unnötig offen: „80 : 9 = 8,89“ bei Lösung „8 Rest 8“, „80 : 9 ≈ 9“ bei Lösung 8,9. Ohne „=“ bleibt „24:5“ mit 4/4 zu, „8 R“ ohne Zahl ebenso (AnswerCheck `forgetsRemainder`, `doubt`) | Gerundete Kommazahl wie „3,4“ zulassen; „≈“ nicht vergleichen |
| T2 | Unnötig offen seit R3/R4: „Nenne ein Vielfaches von 7“, „einen Teiler von 12“, „eine Zahl größer als 50“ (vorher zu); „Bitte miss“, „Miss nach“ am Ende. Schon vorher: Winkel 44° und 45°, Kreisfläche in cm² (`asksForExample`, `tolerance`, `isClose`) | „Vielfaches“, „Teiler“, „Zahl größer/kleiner/zwischen“ bei „nenne“ zulassen; „miss“ auch im Satz; ° und cm² vergleichen |
| T3 | Offen trotz Feldwort: „Tel. 0664 …“, „Tel: …“, „Telefonnummer:“, „E-Mail:“, „geb. am“, „Unterschrift:“, „Kl 5b“, „Wohnhaft in“, „Schule“ ohne Doppelpunkt mit Eintrag darunter (Recipe `redactionKeywords`) | „tel:“, „telefonnummer“, „e-mail“, „geb.“, „geburtstag“, „unterschrift“ ergänzen |
| T4 | Schlechter als vorher: „Schüler Mia“, „Schülerin Nele 4a“, „Leerling Daan“ (Preis dafür, dass „Ein Schüler kauft 3 Hefte“ frei bleibt; der Tausch ist richtig) | Im Kern: Feldwort am Zeilenanfang, danach nur Name und höchstens Klasse |
| T5 | Schulen ohne Listenwort: „VS“, „NMS“, „GS“, „Schule am Park“, „Pestalozzischule“, „Montessorischule“ | Kürzel am Zeilenanfang ergänzen; Rest bleibt Handarbeit |
| T6 | „Lindenweg 12“ unter „Anschrift“ bleibt offen (Kern `looksLikeEntry`); bestätigt, auch „5400 Hallein“ darunter | Im Kern: unter Anschrift keine Aufgabennummer annehmen |
| T7 | Datenschutzseite und Hinweis nennen nur Name, Klasse, Datum; Schule, Lehrkraft und Anschrift werden jetzt auch gesucht. Untertrieben, nicht falsch | Bei der nächsten Textrunde ergänzen |

Nur oberes Drittel: Ein Name weiter unten (ab 35 % der Höhe) wird nie gefunden. Die Datenschutzseite sagt „oben auf dem Blatt“, also ehrlich.

## 4. Geänderte Test-Erwartungen

Beide richtig, nicht abgeschwächt: „10 : 3 = 3“ steht jetzt in `testForgottenRemainderIsAsked` und muss offen werden (strenger, von R1 verlangt); „Miss in Minuten“ verlangt die Einheit min (R5). Kern-Tests nur ergänzt. `testTasksAndSolutionsStayReadable` prüft bei Sätzen mit „Klasse“, „Name“, „Datum“ nichts; das Thema fehlt dort also, statt als bekannte Lücke dazustehen. Der alte `testRedactionKnowsNameFieldsInEveryLanguage` sucht nur Wortteile und prüft die neue Regel nicht; das übernimmt `SchwaerzungTests`.

## 5. Was verloren ging

Keine Funktion. Nur weniger stiller Spielraum (T2) und drei Schreibweisen ohne Doppelpunkt (T4). Dazugekommen: Schule, Anschrift, Lehrkraft; Antworten auf Niederländisch und Polnisch; Zwischenergebnisse nicht mehr in der Geräte-Sicherung.

## 6. Baubarkeit von `SchwaerzungTests`

Beim Lesen kein Fehler. `Redaction.rects` und `covers` sind intern, `AppRecipe.redactionKeywords` auch; `@testable` macht beide sichtbar, weil der Test im Debug-Bau läuft und der Kern als Quelltext-Paket mitgebaut wird. Das Testziel in project.yml hängt nur an der App; andere Tests dort importieren den Kern schon so. Unter Linux mit dem echten Regelcode: 7 Prüfungen, 0 rot. Gleiches Muster in Briefklar (`NachpruefungKernTests`), dort wurden aber alle Läufe abgebrochen, also kein Beleg. Gewissheit gibt erst der App-Bau in 52260704469.

## 7. Nicht prüfbar
Bau und Tests, Texterkennung auf echten Heften, Verhalten der KI bei verdeckten Stellen, Übersetzungen von `form.improper` und `form.percent` durch Muttersprachler.

## Nachtrag, 28.12.: Stand b7d0abf67 gegen 89394d0cf

Rechnen, Schwärzung, Balkensuche und der Weg KI-Antwort → Nachschritt im Proxy → App unter Linux mit eigenen Fällen ausgeführt, Oberfläche gelesen. Lauf 52264791785: Übersetzungen und Proxy grün, Kern-Tests und App-Bau noch in der Warteschlange.

**Urteil: am Quelltext nicht bestanden, nur wegen U1.** Der Testteil der App lässt sich nicht übersetzen. An der App selbst kein schwerer und kein mittlerer Mangel mehr, S1 ist behoben. U1 ist eine Zeile.

### U1 (schwer für den Prüflauf, kein Schaden für Nutzer): Typfehler in `VerdeckteAufgabenTests`
- `testCoveredAnswerIsAskedWhateverTheAiSays` (Zeile 21) ruft `ScreenshotSupport.load` auf. `ScreenshotSupport` ist `@MainActor` (RootView.swift:117), Test und Klasse sind es nicht. Dasselbe Muster unter Linux nachgestellt (Swift 6.0.3, Sprachstufe 5): „error: call to main actor-isolated static method 'load' in a synchronous nonisolated context“. `testResultAsksForTaskUnderBar` ist richtig ausgezeichnet.
- Folge: Kein einziger App-Test läuft, Lauf 52264791785 wird im App-Bau rot. Die Linux-Prüfung des Bauers konnte das nicht zeigen, weil die Umgebung dort nachgebaut ist.
- **Lösung:** `@MainActor` vor `final class VerdeckteAufgabenTests` und den Prüflauf neu starten. Sonst kein Typfehler gefunden; alle anderen Tests, die `ScreenshotSupport` benutzen, sind ausgezeichnet.

### S1: verdeckte Aufgaben: behoben, kleiner Rest

13 eigene Fälle, je für geschlossene und freie Arbeiten (Aufgabe 2 von 3):

| Fall | Ergebnis |
|---|---|
| KI setzt `covered` (nicht bearbeitet, falsch oder richtig; auch wenn die App keinen Balken findet; auch wenn nur die Frage verdeckt ist) | immer **offen**, Note gesperrt |
| `covered` fehlt, nichts gelesen, Balken zwischen den Nachbarn oder über der ersten Aufgabe | **offen** |
| `covered` fehlt, nur die Frage verdeckt, Antwort darunter lesbar | **bleibt falsch, 0 Punkte** |
| `covered` fehlt, ein Teil der Antwort gelesen, ohne Stelle oder Stelle neben dem Balken | **bleibt falsch, 0 Punkte** |
| `covered` fehlt, KI nennt eine Stelle knapp unter dem Balken | **bleibt „Nicht bearbeitet“, 0 Punkte** |
| KI lässt die Aufgabe weg | fehlt in Liste, Summe und Höchstpunkten; kein Abzug, aber auch kein Hinweis |
| Aufgabe wirklich leer, nur der Kopf schwarz | „nicht bearbeitet“, richtig so |

- **Punkte und Note:** Eine offene Aufgabe zählt bei den erreichten Punkten nicht, bei den Höchstpunkten schon (2 von 3). Der Notenvorschlag ist gesperrt, auf dem Bogen stehen „richtig, falsch, offen“ statt Punkten. Nach „ohne diese Aufgabe werten“ fällt sie ganz heraus.
- **Der Rest ist klein:** Er braucht zwei Dinge zugleich, der Nutzer übergeht den deutlichen Hinweis vor dem Senden, und die KI missachtet die ausdrückliche Regel im Rezept. Wie oft sie das tut, zeigen nur echte Blätter. Günstige Verbesserung: Bei „falsch“ und „nicht bearbeitet“ auch fragen, wenn ein Balken bis etwa eine Zeile über oder neben der Stelle liegt.

### S1c: Suche der Balken im Foto

25 gezeichnete Seiten (19 ohne, 6 mit echtem Balken) und 13 Beispielfotos dieser App:

| Bild | Balken gefunden | Folge |
|---|---|---|
| schwarze Schrift, fette Schrift, Tabellenlinien, Schatten bis 5 % Helligkeit, dunkler Tisch, Tafel auf Foto | keine | keine |
| 16 Pixel dicke Tabellenlinien, sehr dunkle Tafel, Bildschirm im Dunkelmodus, fast schwarzer schiefer Rand | 11 bis 109 | **leere** Aufgaben werden gefragt (4 von 4), beantwortete höchstens 2 von 16 |
| gedruckter schwarzer Tabellenkopf, Klaviertasten, Balkendiagramm, Quadrat, Kreis | 0 bis 9 | im Versuch keine Rückfrage |
| dick mit Filzstift durchgestrichen | 1 | diese Aufgabe wird gefragt, vertretbar |
| 13 Beispielfotos dieser App (Schulblätter ohne Balken) | keine | keine |

- **Was der Nutzer sieht:** „Hier liegt vielleicht ein schwarzer Balken. Schau bitte aufs Blatt …“ mit richtig, falsch, nicht lesbar. Nie ein Urteil, nie Punktabzug. Kostet einen Fingertipp je leerer Aufgabe. Für normale Fotos unkritisch.
- **Nicht gefunden:** ein einzelner Balken über mehr als 30 % der Seitenhöhe und sehr kleine, schmaler als 4 % der Breite. Dann hilft nur das Rezept.

### T1 bis T7 und Zahlen

| Punkt | Urteil |
|---|---|
| T1 | behoben. Neu: Bei „≈“ gelten 10 % Abstand, „22 : 7 ≈ 3,41“ (Zahlendreher) und „398 + 203 ≈ 660“ bleiben still, wenn die KI „richtig“ sagt. Klein; 5 % genügen |
| T2 | behoben. Kehrseite: „Vielfaches von 7: 20“ und „Teiler von 12: 5“ mit Haken der KI bleiben still, ebenso „Zeichne das Rechteck und berechne die Fläche“ mit 27,5 statt 28 cm². Klein |
| T3 | behoben, mit neuem Fehler U2 |
| T4, T6 | offen im Kern, wie gemeldet |
| T5 | behoben, soweit sinnvoll |
| T7 | behoben. Hinweis, Tipp und Startseite nennen in allen 8 Sprachen dieselben Angaben. **Die Datenschutzseite gibt es nur auf Deutsch und Englisch** (schon immer so); beide sagen dasselbe. Die Angabe ist dort vollständiger als in der App (auch Lehrkraft, Telefon), kein Widerspruch |

115 eigene Aufgaben: unnötig offen 0, richtige Antwort mit Kreuz unbemerkt 0, falscher Haken unbemerkt 1 (22 : 7, siehe T1). 277 alte Aufgaben unverändert. Schwärzung, dieselbe Liste: Persönliches **87 von 113** (vorher 73), gewöhnliche Aufgaben frei 62 von 62, Sätze mit Feldwort frei weiter 8 von 38.

### Neue kleine Mängel

| Nr. | Ablauf | Lösung |
|---|---|---|
| U2 | Das Feldwort „kl“ trifft jetzt Wörter, die mit „Kl“ beginnen, wenn ein großgeschriebenes Wort und danach noch eines oder eine Zahl folgt: „Klebe Bild 3 ein“, „Kläre Aufgabe 4“, „Klammern: Rechne 3 · (4 + 5)“, „Kleidung: Hose, Hemd“, „Klee, Rose, Tulpe“ werden verdeckt, vorher frei. Ursache ist die Kern-Regel „Anfang eines Worts, wenn ein Name folgt“ (`announces`) | „kl“ wieder streichen; „Kl.“ bleibt. „Kl 5b“ ist den Verlust nicht wert. Die fünf Zeilen in `testTasksAndSolutionsStayReadable` aufnehmen |
| U3 | „geb. 1756“, „Unterschrift“ im Satz, „Email: Write …“, „Geburtstag: Wie alt …“ werden ebenfalls verdeckt | hinnehmbar, nur festhalten |
| U4 | Entscheidet der Erwachsene eine ganz verdeckte Aufgabe, steht danach „Nicht bearbeitet“ neben dem Haken oder Kreuz, auch im PDF (Pieces.swift:212 und 252, SheetExport `lines`) | bei `doubt == .covered` „Verdeckt“ statt „Nicht bearbeitet“ |
| U5 | Kommentar in `SchwaerzungTests`: „Bis dahin fragt die App nach“. Das gilt nicht, wenn nur die Frage verdeckt ist und die KI es nicht meldet | „meist“ und Verweis auf Nachtrag 3 |

### Die 20 erwarteten Fehlschläge
**Ehrlich, kein Versteck.** Erwartet wird das richtige Verhalten („bleibt frei“), der Grund steht dabei, und der Bericht nennt sie. Jeder der 20 schlägt einzeln fehl; behebt der Kern einen, wird der Test rot und meldet es (nachgestellt: 27 Prüfungen, 0 rot, 20 erwartete Fehlschläge). Sie zählen in der Testausgabe nicht als Fehler, deshalb darf „alle Tests grün“ nicht als „keine Lücke“ gelesen werden.

### Verloren
Keine Funktion. Der Satz „Tippe einen Balken an, um ihn zu entfernen“ ist im neuen Hinweis aufgegangen.

### Nicht prüfbar
Bau und Tests; `testResultAsksForTaskUnderBar` mit echtem Bild; ob die KI `covered` zuverlässig setzt; der längere Hinweis bei großer Schrift (wartet auf Fotos).

## Zweiter Nachtrag, 28.12.: Stand c8b94deed gegen b7d0abf67

**Urteil: am Quelltext bestanden.** Kein schwerer, kein mittlerer Mangel. Bau und Tests auf dem Mac sind weiter ohne Nachweis: Lauf 52267847731 hat Übersetzungen und Proxy grün, Kern-Tests und App-Bau warten noch.

### U1 bis U5

| Nr. | Urteil | Beleg |
|---|---|---|
| U1 | behoben | `@MainActor` steht vor der Klasse. Unter Linux mit den echten Testdateien übersetzt und gelaufen: `VerdeckteAufgabenTests` (ohne den Bild-Test und den Hinweis-Test) und `SchwaerzungTests`, zusammen 11 Tests, 100 Prüfungen, 0 rot, 24 erwartete Fehlschläge. Gegenprobe ohne die Zeile: wieder der Übersetzungsfehler |
| U2 | behoben | alle fünf „Kl…“-Zeilen frei, „Kl 5b“ weiter überdeckt |
| U3 | hingenommen | vier Zeilen ehrlich als bekannte Lücke im Test |
| U4 | behoben | „Verdeckt“ in App und PDF, vor und nach der Entscheidung (`TaskResult.answerText`); wirklich leere Aufgaben heißen weiter „Nicht bearbeitet“ |
| U5 | behoben | Kommentar stimmt jetzt |

**Übrige Testdateien:** `Nachpruefung2Tests` unter Linux auf Typen geprüft: gemeldet werden nur Namen aus der Oberfläche, die dort fehlen, kein echter Typfehler. Im geänderten Stück ist nichts auffällig. Die anderen sieben Testklassen sind seit a00be14d3 unverändert, dem Stand des grünen Laufs 52196750967. In keiner ruft ein nicht ausgezeichneter Test einen `@MainActor`-Typ auf (alle 10 Klassen durchsucht). Oberfläche und Bild-Test lassen sich hier nicht übersetzen.

### Zahlen neu gemessen
- **Schwärzung: weiter 87 von 113**, Zeile für Zeile gleich wie zuvor. Gewöhnliche Aufgaben frei 62 von 62, Sätze mit Feldwort frei 8 von 38. In der Zusatzliste mit schwierigen Zeilen 16 von 28 frei (zuvor 8).
- **Rechnen, 115 eigene Aufgaben:** unnötig offen 0, richtige Antwort mit Kreuz unbemerkt 0, falscher Haken unbemerkt 0 (zuvor 1). 277 alte Aufgaben unverändert.

### Neue Teile

| Teil | Ergebnis |
|---|---|
| „≈“ mit 5 % | „22 : 7 ≈ 3,41“ und „398 + 203 ≈ 660“ werden gefragt, „80 : 9 ≈ 9“ und „≈ 601“ bleiben zu. Kein verlorenes richtiges Urteil |
| Rückfrage dicht unter einem Balken | wirkt nur bei „falsch“ und „nicht bearbeitet“; eine richtige Aufgabe an derselben Stelle behält ihren Haken. Die erste Aufgabe unter dem Kopf bleibt in Ruhe. Preis: Eine wirklich falsche Aufgabe unter einem geschwärzten Datum mitten auf der Seite wird einmal gefragt, vertretbar |
| Hinweis auf weggelassene Aufgabe | „1, 3“ mit Balken dazwischen: Hinweis. „3, 5, 7“ ohne Balken oder nur mit schwarzem Kopf: keiner. Punkte, Note und Urteile bleiben gleich. Der Satz behauptet nichts („vielleicht“, „Steht darunter eine Aufgabe“) |

- **Fehlalarme auf normalen Bildern:** keine (Schrift, Tabelle, Schatten, dunkler Tisch, Tafelfoto).
- **V1 (klein, selten):** Bei sehr dicken Tabellenlinien, fast schwarzer Tafel oder Bildschirm im Dunkelmodus findet die Suche 11 bis 109 „Balken“. Dort werden jetzt auch falsch gelöste Aufgaben gefragt (8 bis 15 von 16, vorher nur leere), und bei „Nr. 1, 3, 5 …“ steht in jeder Lücke ein Hinweis (7 von 7). Kein falsches Urteil, aber viele Fingertipps. Lösung: Findet die Suche auf einer Seite mehr als etwa 10 Balken, die Seite nicht auswerten; mehr legt der Nutzer kaum. Test: Seite im Dunkelmodus ergibt keine Balken.
- **Bekannter Rest, klein:** Meldet die KI `covered` nicht, bleiben unbemerkt: verdeckte Frage der ersten Aufgabe, Balken mehr als 4 % der Seitenhöhe über der Antwort, teilweise gelesene Antwort neben dem Balken oder ohne Stelle.

### Vor dem Einreichen
1. Grüner App-Bau mit Tests (52267847731).
2. Rezept mit `mark` und `covered` vor der App veröffentlichen.
3. Ein echtes Blatt mit verdeckter Aufgabe an der KI prüfen; die Datenschutzseite neu veröffentlichen.
4. Fotos ansehen: längerer Hinweis beim Schwärzen und der neue Hinweis bei großer Schrift.
