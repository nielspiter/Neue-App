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
