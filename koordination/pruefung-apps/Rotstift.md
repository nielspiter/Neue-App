# Funktionsprüfung Margino (Ordner Rotstift)
App: Apps/Rotstift · Zweig: claude/hausaufgaben-leitbild · Commit: 5f83a2c15 · nur Quelltext und Tests gelesen, kein Simulator.
**Urteil:** Der Kern (Wertung, offene Lesung, Note, Nachbereitung) ist echt und mit Tests belegt. „Foto vergleichen“ zeigt bei mehreren Seiten nur Seite 1, obwohl der Text „das ganze Blatt“ verspricht. „Frag nach“ überschreibt die Entscheidungen der Eltern und kann eine Arbeit doppelt ablegen.
Der Text „noch nicht möglich“ steht auf diesem Stand nirgends (Suche in App, Kern und docs). Am nächsten kommt `ask.none` (de:341, Pieces.swift:766), siehe Rotstift-P3 (unsicher, ob dieser Text gemeint war).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Bis zu 4 Seiten je Arbeit | paywall.b.pages, VORSTELLUNG | halb | Der 4. Platz heißt „Lösungsblatt“ (Recipe.swift:122-128); `scan.page.4` (de:47) wird nirgends benutzt; die Seiten kommen der Reihe nach (CaptureView.swift:52-56) |
| Lösungsblatt freiwillig | SOLL Vorlagen (teachify) | halb | Nur als 4. Foto erreichbar; die KI rät, ob das letzte Foto ein Lösungsblatt ist (correction.ts:66) |
| Namen schwärzen vor dem Senden | SOLL, VORSTELLUNG, scan.tip.2 | halb | Recipe.swift:136; nur ein Kern-Test prüft die Pixel (CoreTests.swift:431), kein Test in der App |
| Zustimmung vor dem ersten Senden | SOLL (teachify) | halb | AnalysisClient.swift:129 (Kern); kein Test in der App |
| Nur Felder laut Datenblatt gesendet | APP.md Datenblatt | geht | DataSheetTests.swift:84-107 (fängt die echte Anfrage ab; prüft die Felder, nicht den Bildinhalt) |
| Aufgabe für Aufgabe: Haken, halb, Kreuz, Fehlerart | LEITBILD 2d, STORE | halb | CorrectionResultView.swift:174-178, Pieces.swift:159-231; Tests prüfen nur das Einlesen der Daten |
| Offene Lesung: richtig, falsch, unlesbar, ohne Wertung; Note gesperrt | SOLL Nr. 37, VORSTELLUNG | geht | Models.swift:165-189; RotstiftTests.swift:207, :289 |
| Punkte ändern, Note rechnet neu | SOLL (Korektly) | geht | Models.swift:192-202, Pieces.swift:332; RotstiftTests.swift:149 |
| Notenvorschlag DE/AT/0-15, Bestehensgrenze, eigener Schlüssel | SOLL (Notenwürfel), STORE | geht | Grading.swift:46-110; RotstiftTests.swift:58-92, :174. Fehler: Mit eigenem Schlüssel wirkt die Bestehensgrenze nicht (P8) |
| Keine Note bei Aufsatz oder geschätzten Punkten | SOLL „Eigenes“ | geht | Models.swift:70-75; RotstiftTests.swift:124, :141 |
| „Für mich“ / „Fürs Kind“ mit Denkfrage und Tipp | VORSTELLUNG, APP.md | halb | CorrectionResultView.swift:322-367, Pieces.swift:284-311; Test prüft nur das Einlesen (RotstiftTests.swift:26) |
| Freier Text: Fehler im Text markiert | SOLL (ChatGPT-Maßstab), q.welcome.b1 | geht | Models.swift:408-433; RotstiftTests.swift:186 |
| Foto und Abschrift vergleichen | source.hint (de:375), SOLL Astra 3/4 | **Schein ab Seite 2** | Gezeigt wird nur `scan.image` = images[0] (ScanFlow.swift:159, RootView.swift:44, CorrectionResultView.swift:147); der Text sagt „Das ganze Blatt, wie es gesendet wurde“ |
| Frag nach | LEITBILD 2d, ask.body | halb | Nur im frischen Ergebnis (CorrectionResultView.swift:196); fehlt in der Mappe (CorrectionDetailView.swift). Die Antwort ersetzt die Arbeitskopie (RootView.swift:65) |
| Speichern, Mappe nach Fach, bleibt nach Neustart | SOLL (GradeUp), VORSTELLUNG | halb | Wird dauerhaft gespeichert (RotstiftApp.swift:39), aber nur Seite 1 als 640-px-Vorschau (CorrectionResultView.swift:450, ImagePrep.swift:20); „Schließen“ verwirft ohne Rückfrage (:67) |
| Lesung später in der Mappe prüfen | SOLL Urteil 2 Nr. 6 | halb | Entscheidungsknöpfe vorhanden (Pieces.swift:258-261); in der Mappe kein Foto und kein Vergleich (CorrectionDetailView.swift:21-45) |
| Nachbereitung als Fahrplan (4 Schritte) | APP.md | geht | CorrectionDetailView.swift:112-152; RotstiftTests.swift:94 |
| Erinnerung nach einer Woche | VORSTELLUNG | halb | Grading.swift:143-151; Wischen-Löschen und „Alle Daten löschen“ bestellen sie nicht ab (OtherViews.swift:57-60, :456-464) |
| Fehler-Sammlung je Kind und Fach | SOLL (GradeUp) | halb | MistakeCollection.swift:25-30; kein Test |
| Übungsblatt-PDF, Lösungen getrennt | SOLL (GradeUp), STORE | halb | MistakeCollection.swift:196-289; Tests prüfen nur Tipp und Schreibweise (RotstiftTests.swift:249, :316), nicht die Auswahl und nicht das PDF |
| Korrekturbogen als PDF mit Vorschau | SOLL (Rotfeder) | halb | SheetExport.swift:11-47; kein Test |
| Lernziel „Diese Woche üben“ | SOLL Astra Nr. 8 | geht | Grading.swift:269-277; RotstiftTests.swift:262 (Erinnerung selbst ungetestet) |
| Lernstand: Verlauf, Fächer, Strichliste | VORSTELLUNG | halb | OtherViews.swift:252-380; kein Test für Insights.subjects/errorCounts |
| Mehrere Kinder als Tier-Symbole, Filter | APP.md, VORSTELLUNG | halb | Models.swift:269-283, OtherViews.swift:137-153; kein Test |
| 3 gratis, unlesbare Fotos zählen nicht | APP.md, result.none.free | halb | RootView.swift:40, ScanFlow.swift:668-670; Test prüft nur isUsable (RotstiftTests.swift:37) |
| Kamera verweigert, ohne Netz | Prüfauftrag | halb | Kern: Mediathek als Ausweg (CaptureView.swift:174-190), Meldung offline (AnalysisClient.swift:167); kein Test in der App |
| Start direkt in der Kamera | LEITBILD 2d („haben“) | halb | Nur nach dem Fragebogen (CoreServices.swift:169); danach öffnet „Heute“ (RootView.swift:16). Das LEITBILD übertreibt |
| Erinnerung vor Ende der Probezeit | LEITBILD 2b/2d | halb | PaywallView.swift:664 (Kern), nur wenn Mitteilungen erlaubt sind |
| 8 Sprachen, Sprachwahl im Profil | SOLL Marke Nr. 2 | halb | L10n.swift, OtherViews.swift:440; check_strings prüft nur, ob die Texte vorhanden sind |
| Fehler direkt im Foto anstreichen | SOLL Vorlagen (Rotfeder), RedMarker | fehlt | Kein Code; laut SOLL bewusst offen |
| Anmelden mit Apple, Abgleich über iCloud | LEITBILD 1 (2. Schritt) | fehlt | Kein Code |

**Zählung:** geht 8 · halb 20 · Schein 1 · fehlt 2.
**Tests:** 28 Tests. Die 3 in DataSheetTests prüfen die echte Anfrage (also Wirkung). RotstiftTests prüfen die Wirkung im Datenmodell (Note, offene Lesung, Punkte, Fahrplan, Lernziel, Markierung im Text). Kein Test für Bildschirme, PDF, Speichern über einen Neustart (nur Speicher im Arbeitsspeicher), Erinnerungen, den Ablauf „Frag nach“ oder Löschen.

## Aufgaben
1. **Rotstift-P1 (Schein).** Problem: Vergleich und Lupe zeigen bei mehreren Seiten nur Seite 1. Änderung: CorrectionResultView bekommt `images` statt `image` (RootView.swift:44 `scan.images`); SourceCompareSheet (OpenCheck.swift:84) zeigt alle Seiten mit „Seite n“. Abnahme: Bildschirmfoto mit 2-Seiten-Beispiel zeigt beide Seiten. Inhaber: nein.
2. **Rotstift-P2.** Problem: „Frag nach“ ersetzt die Auswertung (RootView.swift:65): Entscheidungen und Punkte gehen verloren; nach vorherigem Speichern legt „Speichern“ eine zweite Arbeit an (CorrectionResultView.swift:449). Änderung: nur `answer` aus der neuen Antwort übernehmen (neu `CorrectionAnalysis.merging(reply:)`); die gespeicherte Arbeit in RootView festhalten. Abnahme: Test: Entscheidung bleibt nach der Rückfrage; Speichern → Rückfrage → Speichern ergibt genau 1 Arbeit. Inhaber: nein.
3. **Rotstift-P3.** Problem: In der Mappe gibt es kein „Frag nach“; nach 3 Fragen rät `ask.none` (de:341) zum neuen Foto, das kostet eine Gratis-Korrektur und verwirft die Entscheidungen. Änderung: AskCard in CorrectionDetailView über `AnalysisClient.followUp` (nur Text); `previous_result` in APP.md und DataSheetTests.swift:60 aufnehmen; `ask.none` in 8 Sprachen ehrlich fassen. Abnahme: DataSheetTests-Fall „Rückfrage aus der Mappe“: 0 Bilder, nur erlaubte Felder. Inhaber: **ja** (Datenblatt).
4. **Rotstift-P4.** Problem: Gespeichert wird nur Seite 1 als 640-px-Vorschau; Lesungen aus der Mappe lassen sich nicht am Foto prüfen. Änderung: Correction (Models.swift:299) bekommt `pagesData` (externalStorage, alle geschwärzten Seiten); CorrectionDetailView bekommt „Blatt ansehen“. Abnahme: Test: 2 Seiten speichern und neu laden ergibt 2 Seiten; Bildschirmfoto mit dem Knopf. Inhaber: nein.
5. **Rotstift-P5.** Problem: „Bis zu 4 Seiten“ stimmt nicht, weil der 4. Platz „Lösungsblatt“ heißt. Änderung: Recipe.swift:127 Titel „Seite 4 oder Lösungsblatt“ in 8 Sprachen, oder den Kern um einen eigenen Platz für das Lösungsblatt bitten. Abnahme: Bildschirmfoto der Kamera nach dem 3. Foto. Inhaber: nein.
6. **Rotstift-P6.** Problem: Nach dem Löschen kommt die Erinnerung für die gelöschte Arbeit trotzdem. Änderung: OtherViews.swift:59 vor dem Löschen `FollowUp.cancelRepeatReminder` aufrufen; `deleteAll` (:456) bestellt alle `rotstift.repeat.*` ab und leert GoalLog. Abnahme: Simulator-Test: in `pendingNotificationRequests` fehlt danach die id. Inhaber: nein.
7. **Rotstift-P7.** Problem: „Schließen“ verwirft eine ungespeicherte Arbeit ohne Rückfrage, die Gratis-Korrektur ist trotzdem verbraucht. Änderung: CorrectionResultView.swift:67 bei `saved == nil` fragen: „Speichern“ oder „Verwerfen“. Abnahme: Bildschirmfoto der Rückfrage. Inhaber: nein.
8. **Rotstift-P8.** Problem: Mit eigenem Schlüssel wirkt die Bestehensgrenze nicht (Grading.swift:47), der Stepper bleibt trotzdem sichtbar (OtherViews.swift:407); die Linie im Verlauf bleibt bei 50 % (:257). Änderung: Stepper ausblenden oder Hinweis zeigen; die Linie aus dem Schlüssel ableiten. Abnahme: Test: Mit eigenen Grenzen ändert die Bestehensgrenze die Note nicht. Inhaber: nein.

## Design-Aufgaben
Aus [design/Rotstift.md](design/Rotstift.md): Rotstift-D1 bis D6 (Blindprüfung 22.12.: 6/7/6/6/5). Umsetzung zusammen mit P1–P8 in einem Mac-Lauf.
