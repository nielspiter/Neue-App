# Nachprüfung Wortlaut (Fonotinta) · Zweig claude/mitschrift-leitbild

## Lauf 1 · 22.12.2026 · Code 632f06c90 · CI 50991302829 grün (40 App-Tests) · Fotos 50979785060 (Stand 8eb9560ff)
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8,5 |
| menschlich statt KI | 7 | 8 |
| eigenständig | 7 | 8,5 |
| Klarheit | 8 | 8 |
| Handwerk | 5 | 7 |

Grundlage: 58 Bilder (Stand 8eb9560ff), Quelltext 632f06c90, Lauf 50991302829: 40 App-Tests und 105 Kern-Tests grün. Es gibt keinen einzigen UI-Test. Pfade ohne Zusatz: `Apps/Wortlaut/Sources`.

### 1. Noten (vor Teil B festgelegt)
- **Leicht/modern 8,5:** 3-start und 2-aufnahme sind luftig, mit feinen Linien, einer Farbe und einem Hauptknopf.
- **Menschlich 8:** Das Gesprächsband wirkt gestaltet (5-ordner). Einstieg und Bezahlseite (1-einstieg, 8-bezahlseite) sind Standard mit Häkchenliste und Systemschrift.
- **Eigenständig 8,5:** Band mit Fähnchen in Liste, Ordner und Abschrift; keine andere App des Hauses sieht so aus.
- **Klarheit 8:** Start und Aufnahme sind sofort klar. „Mehr Werkzeug“ (8-bezahlseite) sagt nicht, was man kauft.
- **Handwerk 7:** nl-3 kürzt die Abschrift („opnieuw…“), fr-5/pt-5 zeigen „Franç…“/„Portu…“, deutsche Anführungszeichen in allen Sprachen, „21. Dec“ in en-4.

### 2. Gestaltungsaufgaben
1. **8-bezahlseite:** Kein Vorteil ohne Scrollen sichtbar. Titel „Unbegrenzt mitschreiben“, darunter 3 Zeilen (unbegrenzt, PDF/Untertitel, Zusammenfassung); die drei Verweise in eine Zeile (spart rund 110 pt). Abnahme: 3 Vorteile, beide Preise und Knopf auf einem Bild.
2. **4-abschrift (Markenzeichen):** Alle Bilder zeigen fertig benannte Sprecher. Echte Aufnahmen beginnen mit grauem Band und „Wer?“ an jedem Absatz. Diesen Zustand gestalten: Band in #8C1C9A statt Grau, eine Zeile „Wer spricht? Namen vergeben“, danach färbt sich das Band. Abnahme: Bild „frisch aufgenommen, ohne Namen“.
3. **1-einstieg:** Sprechblase durch das Gesprächsband ersetzen, das sich füllt; Titel in Gantari statt Systemschrift. Abnahme: Band auf Bild 1.
4. **store-en/fr/…-1, -3, -4:** Datum in deutscher Form („Saturday, 19. December“, „Tue 22.12.“). Fotos mit passender Region aufnehmen. Abnahme: „Saturday 19 December“.
5. **2-aufnahme:** Ältere Zeilen #8B93A0 haben nur 2,97:1. Auf #6F7785 abdunkeln. Abnahme: mindestens 4,5:1.
6. **6-suche-leer, 0-start-leer:** rund 400–550 pt leer. In der Suche häufige Namen/Ordner als Einstieg zeigen. Abnahme: mindestens 3 antippbare Vorschläge.

### 3. Aufgaben
| ID | Urteil | Beleg |
|---|---|---|
| P1 | bestanden in der Simulation, Anruf nur am Gerät prüfbar | testCallInterruptsAndContinues, testHeadsetChangeRestartsMicrophone, testBlockedMicrophone… grün; Lücken siehe Fehler 4 |
| P2 | bestanden | testSilenceDoesNotEndTheTranscript, testNoRecognitionWhilePaused; wären mit dem alten Fehler rot |
| P3 | halb | 10+2 Wörter und Stopp-Warten grün; 60-Minuten-Datei mit ≥ 90 % fehlt (Gerät) |
| P4 | halb | testCrashedRecordingIsRescued grün, aber die Rettung kann Ton löschen (Fehler 1) |
| P5 | halb | testLateFactReachesTheSummary grün mit nachgebautem Modell; Fehleranzeige nur im Quelltext; echtes Modell ungeprüft |
| P6 | halb | testFileIsTranscribedAgain grün; Menü ohne Bild; Textverlust möglich (Fehler 2) |
| P7 | halb | 20.000 Wörter < 5 ms grün; „Speicher voll“ hat keinen Test |
| P8 | halb | testSubtitlesAreShort, testSpeakerScopes grün; „Einstellungen öffnen“ ohne Bild oder Lauf |
| D1, D2 | bestanden | 3-start: eine Kante bei 20 pt, genau ein Aufnahmeknopf |
| D3 | bestanden | 3-start, 4-abschrift-mitte (Zeiger), testBandIsToScale; ohne Namen nur grau |
| D4, D5, D6 | bestanden | 4-abschrift; 2-aufnahme; 5-ordner |

Nach den Bildern geändert, also gebaut ohne Bild: Anführungszeichen je Sprache, Sprachname ohne Kürzung, nl-Abschrift ohne „…“, „3 Gespräche je Woche“ statt „Gratis-Auswertungen zum Start: 3“. Die nl-Korrektur stellt nur die Textsprache auf Englisch; ob das wirkt, muss ein Bild zeigen.

### 4. Neue Fehler, schwerster zuerst
1. **Rettung kann den Ton endgültig löschen (aus dem Quelltext gelesen).** Scheitert das Zusammensetzen der Teilstücke, etwa bei vollem Speicher, legt `Rescue.swift:123-127` das Gespräch ohne Ton an oder gar nicht und löscht danach die noch guten Teilstücke. Ohne Text verschwindet alles stumm, mit Text steht dort „Zu diesem Beispiel gibt es keinen Ton“ (`TranscriptView:168`). Auch `RootView.swift:91` löscht die Teilstücke, ohne zu prüfen, ob die Hauptdatei lesbar ist; „Bis hierher ist alles gesichert“ ist damit nicht belegt. Abnahme: Test mit scheiterndem Zusammensetzen und mit kaputter Hauptdatei; Teilstücke bleiben, die App sagt es.
2. **„Abschrift neu erstellen“ kann vorhandenen Text verlieren.** Erst drei gescheiterte Stücke in Folge brechen ab (`FileTranscriber.swift:27-28`). Ein oder zwei (je rund 50 s) werden übersprungen, dann wird die alte Abschrift ohne Hinweis ersetzt (`TranscriptView:489`). Abnahme: Test mit einem gescheiterten Stück; alter Text bleibt dort oder Hinweis erscheint.
3. **„Alle Gespräche löschen“ ist unvollständig und unsicher.** Die letzten Suchbegriffe (z. B. Krankheiten) und der Rettungsordner bleiben (`ProfileView:239-244`). Fehler werden verschluckt, der Ton wird trotzdem gelöscht. Der eigene Kommentar in `RootView:152` nennt das benutzte Sammel-Löschen unzuverlässig. Rückfrage ist vorhanden, Test fehlt. Abnahme: Test, danach 0 Gespräche, 0 Ordner, 0 Dateien, 0 Suchbegriffe.
4. **Lücken ohne Spur.** Nach Anruf oder belegtem Mikrofon läuft die Aufnahme weiter, das fertige Gespräch zeigt die Lücke nirgends. Um die Erlaubnis für die Mitteilung „angehalten“ wird ohne Abo erst nach der zweiten Aufnahme gebeten (`RootView:95`), vorher kommt keine. Setzt die Erkennung ab dem 6. Fehler in Folge 16–24 s aus, werden nur 12 s Ton nachgeholt (`AudioTap:86`, `Recorder:429`); der Hinweis verschwindet mit dem nächsten Wort. Abnahme: Zeile „Hier fehlen n Minuten“ in der Abschrift und Angebot, sie neu zu erstellen.
5. **App-Sprache anders als iPhone-Sprache: Bezahlseite gemischt.** Kern-Texte folgen immer dem iPhone (`PhotoCore/Config/L10n.swift:16`; steht auch in `screenshots.txt`). Titel und Vorteile bleiben nach einem Wechsel bis zum Neustart in der alten Sprache (`Recipe.swift:105, 141`). Es gibt kein Bild der Bezahlseite außer Deutsch. Abnahme: Bezahlseite nach Wechsel auf Französisch, ein Bild, eine Sprache.
6. **Falsche Erkennungssprache ist nicht heilbar.** „Neu erstellen“ nimmt immer die Sprache der Aufnahme (`TranscriptView:485`). Abnahme: Sprachauswahl im Dialog.
7. **„Keine Cloud“ ist zu absolut.** Ton und Text gehen bei eingeschalteter iCloud-Sicherung mit. Die Datenschutzseite sagt das ehrlich, Einstieg und Datenblatt in der App nicht. Abnahme: ein Satz im Datenblatt.
8. **Kleiner:** Der Kern-Text ohne Preis duzt („Prüfe deine Internetverbindung“), die App siezt. Nach Löschen eines Gesprächs gibt es das Gratis-Kontingent zurück. 3-start blendet die Gratis-Zeile aus, die echte Nutzer sehen (`ConversationsView:23`).

**Aussagen geprüft und in Ordnung:** Erkennung streng auf dem Gerät (`requiresOnDeviceRecognition`), sonst nur Ton; kein Netzaufruf im App-Code; „Ich“ nennt keinen KI-Dienst (eigene Seite, nur im Quelltext geprüft). § 201 StGB ist richtig wiedergegeben, die anderen Sprachen sagen „in vielen Ländern“. Ohne Antwort von Apple steht kein erfundener Preis da, der Kaufknopf ist gesperrt, „Erneut“ ist vorhanden. Keine nicht öffentlichen iOS-Felder; nur undokumentierte Fehlernummern werden ausgewertet (`Speech.swift`, 203/1110). Automatische Sprecher-Trennung gibt es nicht; die Store-Texte sagen ehrlich „von Hand“, die Store-Bilder legen mehr nahe. Abschrift, Namen und Zusammenfassung in den Bildern sind Beispieldaten.

**Rundum belegt:** leerer Start, 8 Sprachen (5 Ansichten), dunkel (3 Ansichten), Bezahlseite Deutsch, größte Schrift nur auf der Bezahlseite. **Nur per Test, ohne Bild:** verweigertes Mikrofon, Absturz, Unterbrechung. **Nicht belegt:** abgelehnte Spracherkennung, „Ich“ unterer Teil, Löschen, große Schrift in Aufnahme und Abschrift.
**Größte fehlende Funktion (aus meinem Wissen):** automatische Sprecher-Erkennung wie bei Otter.

### 5. Nicht prüfbar
Echtes Mikrofon, Anruf, Sperrbildschirm, 60-Minuten-Aufnahme, Qualität von Abschrift und Zusammenfassung, Kauf bei Apple. **Braucht Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind noch Platzhalter.

Urteil: Noch nicht freigeben. Gestaltung stark (D1–D6 bestanden), aber Fehler 1–5 vorher beheben, dann Gerätetest mit Anruf und 60 Minuten.

---

# Nachprüfung 24.12.: Wortlaut (Fonotinta): unabhängige Funktionsprüfung

Stand 24.12.2026 · Worktree `/home/user/wt/ton`, Zweig `claude/mitschrift-leitbild`, HEAD 76bbd7ac (App-Code aus 28a20815, danach nur Kern geändert)
Pfade ohne Zusatz: `Apps/Wortlaut/Sources`. „Views“ = `Apps/Wortlaut/Sources/Views`.

**Wie geprüft:** Quelltext vollständig gelesen, vier Regeln in Python nachgebaut (Rücksprung der Erkennung, Gratis-Zähler, Stimmenfarben, Kontrast), 8 × 308 Texte abgeglichen, 40 Store-Felder nachgezählt, CI-Protokoll gelesen. Nicht gebaut, nicht am iPhone ausprobiert. „geht“ heißt: Weg im Code vollständig, kein Fehler gefunden; bei Mikrofon, Anruf und Sperre bleibt der Gerätetest nötig.

## Urteil

**Noch nicht freigeben, aber deutlich besser als in Lauf 1.** Von den acht Fehlern sind sechs behoben und zwei halb (Nr. 3 Löschen, Nr. 7 „keine Cloud“). Die sechs Gestaltungsaufgaben sind im Code umgesetzt, aber ohne ein einziges neues Bild belegt. Keine versprochene Funktion ist nur Schein.

Der Ton ist gut geschützt. Einen Weg, auf dem fertiger Ton stumm verschwindet, habe ich nicht gefunden, einen Restfall für das ganze Gespräch schon (M5). Beim **Text** und beim **Löschen** gibt es noch echte Fehler: Kurze Sätze können ohne Hinweis verschwinden (M1), und ein gelöschtes Gespräch kann nach „Alles gelöscht“ wieder auftauchen (M2). Dazu kommt die Test-Erinnerung einen Tag zu spät (M3). M1 bis M7 vor dem Einreichen beheben, danach Gerätetest.

**Beleglage**
- CI 51089281938 auf 28a20815: grün. Die echte Erkennung lief dabei nicht. Der dafür gebaute Test meldet: „de-DE: auf diesem Gerät nicht ohne Internet verfügbar“, ebenso en-US. Er gilt trotzdem als bestanden.
- **HEAD 76bbd7ac ist mit dieser App nie gebaut** (Commit mit `[skip ci]`, nur örtlich vorhanden).
- Der wartende TestFlight-Lauf 51664225520 baut 28a20815, also ohne Kern-Änderung und mit allen Mängeln unten.
- Fotolauf 51182790209 für den neuen Stand: abgebrochen, „Keine Fotos entstanden“. Die Fotos im Repo sind vom 22.12., 06:31 Uhr, also **vor** Einstieg, Bezahlseite, Lücken und Suchvorschlägen in heutiger Form.

## Die acht Fehler aus Lauf 1

| Nr. | Heute | Beleg |
|---|---|---|
| 1 Rettung löscht Ton | **behoben** | `Rescue.swift:108-129` setzt daneben zusammen, prüft Länge und Lesbarkeit; Aufräumen erst danach (`:206-212`). Tests `testFailedJoiningKeepsEveryPart`, `testDamagedMainFileIsNeverTrusted`. Restfall: M5 |
| 2 Neu erstellen verliert Text | **behoben** | `Gaps.swift` `merge` ersetzt nur gelungene Stücke; vorige Fassung zurückholbar (`Models.swift:80-86`). Restfall: M7 |
| 3 Alles löschen unvollständig | **halb** | `Rescue.swift:321-340` löscht Einträge, Ton, Rettung, Suche und Zwischendateien und prüft nach. Offen: M2 und M6 |
| 4 Lücken ohne Spur | **behoben**, am Gerät offen | Lücken in Abschrift, Band, Text und PDF; Vorrat 30 s bei höchstens 24 s Wartezeit (`AudioTap.swift:93`); leise Mitteilung ab der ersten Aufnahme (`AlertPermission.swift:19`). SRT nennt Lücken nicht (K6) |
| 5 Bezahlseite gemischt | **behoben** | eigene `PlusView`, alle Texte über `T(...)`; Test für Französisch. Kein Bild |
| 6 Falsche Erkennungssprache | **behoben** | `RedoSheet`, `Views/TranscriptView.swift:760-812`; UI-Test bestanden |
| 7 „Keine Cloud“ zu absolut | **halb** | In der App ergänzt (`me.sheet.backup`, `data.backup`). **Store-Texte in allen 8 Sprachen unverändert**, siehe M4 |
| 8 Kleineres | **behoben** | Siezen; Zähler überlebt Löschen (`Transcript.swift:182`); Bild `3-start-gratis` vorgesehen |

## Die sechs Gestaltungsaufgaben

| Nr. | Im Code | Beleg |
|---|---|---|
| 1 Bezahlseite: 3 Vorteile, Preise, Knopf | umgesetzt | `Views/PlusView.swift:63-125`, Verweise in einer Zeile `:245`. Ob alles auf ein Bild passt, ist unbelegt |
| 2 Abschrift ohne Namen | umgesetzt | „Wer spricht? Namen vergeben“ `Views/TranscriptView.swift:281-300`; Band in Kopiertinte `Band.swift:41-43` |
| 3 Einstieg mit Band und Gantari | umgesetzt | `Views/WelcomeView.swift:66-93` |
| 4 Datum je Sprache | umgesetzt | `L10n.swift:28-34` mit Test |
| 5 Blasse Zeilen | erfüllt | #6A7280 auf #FAFAFB = 4,65 : 1 (gerechnet), dunkel 6,13 : 1 |
| 6 Leere Suche und leerer Start | umgesetzt | Vorschläge `Views/SearchView.swift:93-114`, Tipps `Views/ConversationsView.swift:134-143` |

Alle sechs: **kein Bild vom heutigen Stand**, Abnahme daher offen.

## Funktionen

| Funktion | Stufe | Beleg |
|---|---|---|
| Aufnahme, Pause, Markieren, Stopp | geht | `Recorder.swift:144-231` |
| Absturz, leerer Akku | geht | 10-s-Teilstücke `AudioTap.swift:133-145`, Zwischenstand alle 10 s `Recorder.swift:394-418`, Rettung `Rescue.swift:216-258`, Test |
| Anruf, Siri, Kopfhörer | geht in der Simulation | `Recorder.swift:309-382`. Ob iOS nach einem langen Anruf bei gesperrtem iPhone weiter aufnehmen lässt, zeigt nur das Gerät; danach bleibt eine sichtbare Lücke |
| Voller Speicher | geht | Start unter 50 MB verweigert, Halt unter 20 MB, Schreibfehler hält an (`Recorder.swift:159, 384-405`), 3 Tests |
| Speichern des Gesprächs | halb | M5 |
| Live-Abschrift nur auf dem Gerät | halb | `requiresOnDeviceRecognition = true` `Speech.swift:97`; Textverlust M1 |
| Neue Erkennung ab iOS 26 | halb | eingebaut, wird in der App aber fast nie angeboten, M8 |
| Lange Gespräche | halb | Bauart passt; nie mit 60 Minuten geprüft; Risiko M9 |
| Abschrift neu erstellen | geht | mit Fortschritt und Abbruch, Sprache wählbar; Grenzen M7, K1 |
| Einzelne Lücke nachholen | geht | `Views/TranscriptView.swift:626-650`, Test |
| Abspielen, Sprung, Tempo, 15 s | geht | `Player.swift`, `Views/TranscriptView.swift:195-215` |
| Sprecher von Hand | halb | geht, zerfällt aber nach Sprachwechsel, M10 |
| Text korrigieren, Titel, Ordner | geht | leerer Absatz bleibt stehen, K2 |
| Suche mit Sprung | geht | `Transcript.swift:108-135` |
| Teilen Text, PDF, SRT, Ton | geht | `Export.swift`; K5, K6 |
| Zusammenfassung ab iOS 26 | geht im Code | abschnittsweise `Summary.swift:61-90`, Fehler sichtbar. Echtes Modell ungeprüft; veraltet nach Neuschreiben, K3 |
| Ein Gespräch löschen | halb | M6 |
| Alles löschen | halb | M2 |
| Sprachwechsel | halb | Texte sofort umgestellt, Stimme „Ich“ nicht (M10); Rettungshinweis geht verloren (K4) |
| Tageswechsel und Jahreswechsel | halb | M11 |
| Gratis 3 je Woche | geht | Aufnahme über Mitternacht zählt zum Startzeitpunkt; Doppelzählung nur bei M5 |
| Kauf | geht im Code | Preis nur von Apple, ohne Preis kein Kauf (`Views/PlusView.swift:222, 278-299`); nie mit Apple-Testkonto gelaufen |
| Wiederherstellen | halb | M12 |
| Erinnerung vor Ende der Probezeit | halb | M3 |
| Hinweis Einwilligung | geht | ab Werk an (`Views/RootView.swift:198-203`), feste Zeile in der Aufnahme |
| Texte in 8 Sprachen | geht | je 308 Schlüssel, keiner fehlt, alle Platzhalter gleich, keine doppelten; Mikrofon-Erklärungen in 8 Sprachen |
| Datenschutzseite und Datenschutz-Datei | geht, Betreiber fehlt | stimmt mit dem Code überein; Gründe CA92.1, C617.1, E174.1 passen |
| Store-Texte | halb | Längen in Ordnung; Aussage M4 |
| Live-Aktivität, Widget, Kurzbefehl | fehlt | im Soll, im Store nicht behauptet, also kein Täuschungsproblem |

## Mängel

Schwere: **H** = vor dem Einreichen zwingend, **M** = vor dem Einreichen, **K** = klein.

**M1 · H · Kurze Antworten verschwinden ohne Hinweis**
- Ort: `Assembler.swift:125`. Ein Neubeginn der Erkennung ohne Zeiten wird nur erkannt, wenn vorher mindestens 3 Wörter standen und jetzt höchstens halb so viele kommen.
- Beispiel (in Python nachgerechnet): „Nein danke“, Pause, dann „Und wann ist der Termin“ ergibt nur „Und wann ist der Termin“. „Zehn Milligramm morgens nüchtern“, dann gleich „Bitte nicht mit Milch“ ergibt nur „Bitte nicht mit Milch“. Es entsteht keine Lücke, weil die Stelle als abgeschrieben gilt (`Recorder.swift:465-466`). Auch „Abschrift neu erstellen“ nutzt dieselbe Regel.
- Einschränkung: Tritt nur auf, wenn Apples bisherige Erkennung nach einer Pause ohne Endergebnis neu beginnt. Der Code nennt dieses Verhalten selbst (`Assembler.swift:6`). Wie oft es vorkommt, zeigt nur das Gerät. Der Ton bleibt erhalten.
- Änderung: Zusätzlich als Neubeginn werten, wenn das erste Wort ein anderes ist, die neue Meldung nicht mit dem alten Anfang übereinstimmt und seit der letzten Meldung mindestens 1 Sekunde vergangen ist (`now` liegt vor, Zeit der letzten Meldung mitführen). Im Zweifel den alten Text behalten.
- Abnahme: Tests mit den zwei Beispielen und mit „Ja“ → „Die Werte sind gut“: alle Wörter da. `testCorrectionReplacesInsteadOfAdding` bleibt grün.

**M2 · H · Gelöschte Aufnahme taucht nach „Alles gelöscht“ wieder auf**
- Ort: `Rescue.swift:216-248`. `run` liest die Liste einmal, setzt dann im Hintergrund zusammen und legt das Gespräch danach an, ohne zu prüfen, ob es inzwischen gelöscht wurde. `settle` prüft das (`:198`), entfernt aber eine gerade eingesetzte Tondatei nicht.
- Beispiel: App stürzt bei Minute 90 ab. Nach dem Neustart setzt die App den Ton zusammen. Währenddessen tippt der Nutzer Ich › Alle Gespräche löschen und liest „Alles gelöscht“. Sekunden später steht das Gespräch mit Text wieder in der Liste. Bei zwei wartenden Aufnahmen genügt ein Löschen während der ersten.
- Änderung: `deleteEverything` und `delete` erhöhen einen Löschzähler. `run` und `settle` merken ihn sich vor dem Zusammensetzen, vergleichen danach und entfernen bei Abweichung Tondatei und Ordner, statt anzulegen. Alternativ das Löschen warten lassen, bis `busy` leer ist.
- Abnahme: Test mit `join`, das wartet; dazwischen `deleteEverything`. Danach 0 Gespräche und 0 Dateien. Gleicher Test mit zwei wartenden Aufnahmen.

**M3 · H · Erinnerung kommt, wenn die Kündigungsfrist schon endet**
- Ort: `Views/PlusView.swift:317-318, 332`: Tag `trialDays - 1`.
- Beispiel: Kauf 24.12. um 20 Uhr, 7 Tage gratis. Die Mitteilung kommt am 30.12. um 20 Uhr. Direkt über dem Knopf steht „Kündbar bis 24 Stunden vor Ablauf“, das ist derselbe Zeitpunkt. Wer die Mitteilung abends liest, wird belastet. Der Kern hat genau das eben auf zwei Tage geändert (`Reminders.swift:88-90`), Soll verlangt es ebenfalls (SOLL.md, Bezahlseite).
- Änderung: an beiden Stellen `Reminders.trialReminderDay(trialDays:)` verwenden.
- Abnahme: Bei 7 Tagen steht „an Tag 5“ in allen 8 Sprachen, geplant sind 5 × 24 Stunden. Test, der angezeigten und geplanten Tag vergleicht.

**M4 · H · Store-Text sagt mehr, als stimmt**
- Ort: `docs/store-texte.md`, Werbetext und erster Satz in 8 Sprachen (deutsch Zeile 84 und 102): „Ton und Abschrift verlassen das Gerät nicht: kein Konto, keine Cloud, kein Server.“
- Widerspruch: Datenblatt und Datenschutzseite sagen richtig, dass Apple Ton und Text bei eingeschalteter iCloud-Sicherung mitsichert.
- Änderung: „Die App überträgt weder Ton noch Abschrift: kein Konto, kein eigener Server.“ Unter „Privatsphäre“ ergänzen: „Nur Ihre eigene iPhone-Sicherung, z. B. iCloud, enthält die Daten mit.“ Quelle ist `docs/werkzeug/store_texte.py`, auch dort ändern.
- Abnahme: Kein Text enthält „verlässt das Gerät nicht“ oder „keine Cloud“ ohne den Sicherungs-Satz; alle Längen weiter innerhalb der Grenzen.

**M5 · M · Sicherung wird gelöscht, obwohl das Gespräch nicht gespeichert ist**
- Ort: `Rescue.swift:206-211` und `Views/RootView.swift:99-111`. Scheitert das Speichern, bleibt das Gespräch nur im Arbeitsspeicher. `run` findet es dort (`:219`) und ruft `settle`. Ohne Änderung an Länge oder Lücken wird nicht gespeichert, die Sicherung aber gelöscht.
- Beispiel: Speicher voll, eine ältere Aufnahme wartet noch. Neues Gespräch stoppen, Meldung „ließ sich nicht speichern“. Auf „Erneut versuchen“ tippen, während weiter kein Platz ist, dann App beenden. Beim Neustart gibt es keinen Eintrag mehr, der Text ist weg, die Tondatei liegt unauffindbar im Ordner. SwiftData kann zwischendurch selbst speichern, darum selten.
- Zweite Folge: `Allowance.note` läuft auch beim gescheiterten Speichern (`Views/RootView.swift:101`) und bei der Rettung erneut (`Rescue.swift:249`). Nachgerechnet: ein Gespräch zählt als zwei von drei.
- Änderung: In `settle` vor `store.clear` immer `context.save()` verlangen, sonst `false`. In `Allowance.note` einen schon gemerkten Zeitpunkt (weniger als 1 Sekunde Abstand) nicht doppelt eintragen.
- Abnahme: Test mit scheiterndem Speichern und anschließendem `run`: Teilstücke und Zwischenstand bleiben. Zweimal `note` mit demselben Datum ergibt einen Eintrag.

**M6 · M · „Endgültig löschen“ lässt geteilte Kopien liegen**
- Ort: `Export.swift` `file(...)` legt M4A, PDF, Text und SRT im Zwischenordner ab. `Removal.delete` (`Rescue.swift:309-318`) räumt sie nicht weg, nur „Alles löschen“ tut das.
- Beispiel: Arztgespräch als Ton teilen, danach das Gespräch löschen. Die vollständige Tondatei „Arzttermin Dr Brandt.m4a“ bleibt, bis iOS irgendwann aufräumt.
- Änderung: Dateien in `tmp/share/<Kennung des Gesprächs>/` ablegen; beim Schließen des Teilen-Fensters und in `Removal.delete` löschen.
- Abnahme: Test: exportieren, löschen, Ordner ist weg.
- Dazu: `Views/TranscriptView.swift:669` verwirft das Ergebnis des Löschens. Schlägt es fehl, erfährt der Nutzer nichts; die Startseite meldet es (`Views/ConversationsView.swift:185`). Gleich behandeln.

**M7 · M · Zweimal neu erstellt: Handkorrekturen unwiederbringlich weg**
- Ort: `Models.swift:80-86` hebt nur die letzte Fassung auf.
- Beispiel: Abschrift von Hand korrigiert, neu erstellt in falscher Sprache, dann noch einmal in richtiger. „Vorherige Abschrift zurückholen“ bringt jetzt den Unsinn der ersten Runde zurück, nicht die Korrekturen.
- Änderung: Fassung mit Handänderungen kennzeichnen und getrennt aufheben oder die letzten drei Fassungen führen; `me`-Datenblatt und Datenschutzseite („vorige Fassung“) anpassen.
- Abnahme: Test: korrigieren, zweimal ersetzen, die korrigierte Fassung ist zurückholbar.

**M8 · M · Die bessere Erkennung ab iOS 26 wird kaum je benutzt**
- Ort: `Views/ProfileView.swift:357-361`. Das Laden des neuen Sprachpakets wird nur angeboten, wenn die **alte** Erkennung die Sprache nicht kann. Kann sie es, bleibt es bei der alten (`Speech.swift:66`, `:196`), solange nicht zufällig schon ein Paket da ist.
- Folge: Gerade für lange Gespräche läuft meist die alte Erkennung mit dem Risiko aus M1. Soll: „ab iOS 26 SpeechAnalyzer“.
- Änderung: Auf iOS 26 auch dann „Bessere Erkennung für lange Gespräche laden (Paket von Apple)“ anbieten, unter Ich und einmal nach der ersten Aufnahme. Nie ungefragt laden.
- Abnahme: iPhone mit iOS 26 und Deutsch: Angebot sichtbar, nach dem Laden nutzt die nächste Aufnahme `AnalyzerSession`.

**M9 · M · Vollständigkeit des Tons: feste Toleranz von 1 Sekunde (unsicher, am Gerät prüfen)**
- Ort: `Rescue.swift:112, 116, 127`. Die Hauptdatei gilt nur als vollständig, wenn sie höchstens 1 s kürzer ist als die Summe der Teilstücke.
- Rechnung: 60 Minuten sind 360 Teilstücke. Ist jedes beim Lesen nur 2,8 ms länger als geschrieben, kippt die Prüfung; ein einziges AAC-Paket dauert 23 ms. Dann würde nach jedem langen Gespräch unnötig neu zusammengesetzt oder „Ton ist gesichert, aber noch nicht abspielbar“ gemeldet. Verloren geht nichts. Getestet sind höchstens 35 s.
- Änderung: Hauptdatei auch dann annehmen, wenn sie höchstens 1 s kürzer ist als die mitgezählte Aufnahmezeit (`draft.elapsed`, nach Stopp genau bekannt). Die Summe der Teilstücke nur noch nach einem Absturz als Maß nehmen. Keine größere feste Toleranz, sonst bliebe echter Verlust unbemerkt.
- Abnahme: Test mit 400 Teilstücken (kurze `partSeconds`): Ergebnis `.ready` ohne Zusammensetzen; eine um 5 s gekürzte Hauptdatei wird weiter abgelehnt.

**M10 · M · Nach dem Sprachwechsel ist „Ich“ ein Fremder**
- Ort: `Views/TranscriptView.swift:487`, `Band.swift` `voices(in:me:)`, `SearchSuggestions.swift:14`. Gespeichert wird das übersetzte Wort, verglichen wird mit dem Wort der neuen Sprache.
- Beispiel (nachgerechnet): Band mit „Dr. Brandt“ und „Ich“, App auf Englisch gestellt: „Ich“ wechselt von der eigenen Farbe zur dritten Stimme. In der Auswahl stehen „Me“ und „Ich“, die Suche schlägt „Ich“ als Person vor.
- Änderung: festen Wert (z. B. `#me`) speichern und nur beim Anzeigen, Suchen und Teilen übersetzen. Vorhandene Einträge mit einem der 8 Wörter beim Lesen als „Ich“ behandeln.
- Abnahme: Test: Band vor und nach dem Wechsel gleich; „Ich“ nie in den Personenvorschlägen.

**M11 · M · Tag und Jahr**
- Kein Auffrischen um Mitternacht oder beim Zurückkehren: In `Sources` gibt es keinen Beobachter für den Tageswechsel. „Heute 2 Gespräche“, „Heute“ und „Diese Woche noch 0 gratis“ bleiben am nächsten Morgen stehen, wenn die App nur im Hintergrund war (`Views/ConversationsView.swift:81-88, 154-178`). Das Starten rechnet dagegen richtig.
- Kein Jahr: Tagesüberschrift, Abschrift und Suche zeigen nie das Jahr (`Views/ConversationsView.swift:175`, `Views/TranscriptView.swift:169`, `Views/SearchView.swift:244`). Gespräche vom 24. Dezember 2026 und 2027 heißen gleich.
- Änderung: auf `NSCalendarDayChanged` und Wechsel in den Vordergrund neu zeichnen; Jahr zeigen, wenn es nicht das laufende ist.
- Abnahme: Test der Überschrift mit festem „jetzt“ am 1.1.; Simulator-Uhr über Mitternacht stellen, zurück in die App: „Gestern“.

**M12 · M · Wiederherstellen behauptet ohne Internet „Kein Abo gefunden“**
- Ort: `Views/ProfileView.swift:118-119`, `Views/PlusView.swift:345`. Beide nutzen `restore()` mit Ja/Nein. Der Kern unterscheidet inzwischen gefunden, nicht gefunden, abgebrochen und nicht erreichbar (`Purchases.swift:136-150`).
- Beispiel: zahlender Nutzer im Flugmodus auf neuem iPhone liest, er habe kein Abo. Auch wer die Apple-Anmeldung abbricht, liest das.
- Änderung: `restorePurchases()` verwenden; bei „nicht erreichbar“ eigener Satz in 8 Sprachen, bei Abbruch nichts zeigen.
- Abnahme: je Ausgang die richtige Meldung.

**M13 · M · Fremde Zugangsdaten im App-Paket**
- Ort: `project.yml` (`ProxyBaseURL`, `AppSharedSecret`), gefüllt in `.github/workflows/testflight.yml:58-62`. Fonotinta braucht keinen KI-Dienst, liefert aber Adresse und gemeinsames Geheimnis der Foto-Apps lesbar aus und widerspricht damit dem Bild „kein Server“.
- Änderung: beide Zeilen entfernen; prüfen, dass der Kern mit fehlenden Werten startet.
- Abnahme: Info.plist im Archiv enthält keinen der beiden Schlüssel; App startet.

**Kleinere Mängel (K)**
1. **K1** Neu erstellen und Lücke nachholen brechen beim Verlassen der Abschrift stumm ab (`Views/TranscriptView.swift:107-113`). Hinweis „Bitte geöffnet lassen“ oder weiterlaufen lassen. Abnahme: 60-Minuten-Datei, Reiter wechseln, kein stummer Abbruch.
2. **K2** Leer gespeicherter Absatz bleibt als leere Zeile stehen, und Absätze lassen sich nicht löschen (`Views/TranscriptView.swift:129`). Abnahme: leer sichern entfernt den Absatz nach Rückfrage.
3. **K3** Nach Neuschreiben oder Korrigieren bleibt die alte Zusammenfassung ohne Hinweis stehen und geht so ins PDF (`:520-527`). Abnahme: Hinweis „Text wurde danach geändert“.
4. **K4** Sprachwechsel zeichnet die Hauptansicht neu und verliert den Rettungshinweis bis zum nächsten Start (`WortlautApp.swift:51` mit `Views/RootView.swift:15, 21`). Abnahme: Hinweis steht nach dem Wechsel noch da.
5. **K5** PDF: „Seite 1 von 3“ folgt der iPhone-Sprache, der Rest der App-Sprache (`ReportPDF.swift:110`). Abnahme: App auf Französisch, „Page 1 sur 3“.
6. **K6** SRT verschweigt Lücken, obwohl `Gaps.swift:3-4` das Gegenteil verspricht (`Export.swift` `srt`). Abnahme: Untertitel mit Lückenhinweis oder Kommentar berichtigen.
7. **K7** Während „Wird gesichert …“ (bis 3 s) ist „Verwerfen“ noch antippbar (`Views/RecordView.swift:99-108`). Beides zusammen löscht den Ton und speichert das Gespräch trotzdem. Abnahme: Menü in dieser Phase gesperrt.
8. **K8** Mitteilung bei vollem Speicher sagt „Tippen Sie, um weiter aufzunehmen“ (`Recorder.swift:389` mit `rec.stopped.body`); das geht ohne Platz nicht. Eigener Text.
9. **K9** Von Hand entfernte Markierungen kommen nach dem Neuerstellen zurück (`Views/TranscriptView.swift:610`).
10. **K10** Der Test `testSpokenFileIsTranscribed` ist grün, obwohl nichts erkannt wurde. Als „übersprungen“ werten (`XCTSkip`), sonst täuscht das Grün.
11. **K11** Hilfeseite beschreibt nur das Laden über Diktat, nicht den Knopf in der App ab iOS 26, und nennt weder „Abschrift neu erstellen“ noch die Rettung.

## Unterschied zu den anderen Apps (Apple 4.3)

**Klar verschieden, geringes Risiko.** 28 der 29 Apps gehen vom Foto aus. Keine andere nimmt Gespräche auf, schreibt sie ab, spielt sie ab oder verwaltet sie. Einzige Berührung: GainPlate hat einen Diktierknopf für Mahlzeiten (`Apps/GainPlate/Sources/P1Speech.swift`), speichert aber keinen Ton. Fonotinta hat eigenen Einstieg, eigene Bezahlseite, eigene Ich-Seite, eigene Schrift und das Gesprächsband.

Zu tun: Fonotinta fehlt in der Tabelle `docs/VARIANTEN.md`, obwohl Soll das verlangt. Nach der dortigen Zählung liegt es zu nah an Briefklar (5 von 15 Einstellungen verschieden) und Wiederwert (6 von 15), gefordert sind 7 (nachgezählt). Weil Einstieg und Bezahlseite inzwischen eigene Ansichten sind, ist der sichtbare Abstand größer als die Zahl. Bitte eintragen und so begründen.

## Was den Inhaber braucht

1. **Name, Anschrift und E-Mail** für Datenschutz- und Hilfeseite. Dort stehen Platzhalter; ohne sie nicht einreichen.
2. **Ein Gerätetest, rund 75 Minuten**, nach Behebung von M1 bis M7, möglichst mit iOS 26:
   - 60 Minuten aufnehmen, Bildschirm gesperrt. Danach abspielbar, kein Hinweis „noch nicht abspielbar“ (M9).
   - Bei Minute 2 einen Anruf annehmen und 5 Minuten sprechen. Die Aufnahme läuft danach weiter, oder eine Mitteilung kommt; die Lücke steht im Text.
   - Kopfhörer verbinden und trennen.
   - App während der Aufnahme gewaltsam schließen, neu öffnen.
   - Kurze Antworten mit Pausen sprechen („Nein danke“) und mit dem Text vergleichen (M1).
3. **Kauf mit Apple-Testkonto** (beide Tarife, Wiederherstellen). Dafür müssen die Abos und die 7 Gratis-Tage bei Apple angelegt sein; der Store-Text verspricht die Gratis-Tage für beide Tarife. Das habe ich nicht prüfen können.
4. **Name „Fonotinta“**: amtliche Markenprüfung steht noch aus.

Ohne Inhaber lösbar: M1 bis M13, K1 bis K11, neuer Prüflauf für HEAD und neue Fotos.

---

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App gelesen, Zusammensetzen des Textes, Lücken, Sprecher-Regeln, Untertitel und Zerlegen der Zusammenfassung unter Linux nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `28a208156` (22.12.) | Lauf 51089281938 grün, Kern-Tests übersprungen; 74 Tests im Quelltext |
| Mängel M1 bis M13 bearbeitet | `0771c0471` (24.12.) | Commit-Text |
| Letzter Stand mit grünen Tests laut Commit-Text | `f08323a93` (26.12., 02:28) | „164 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `e051eb036` (26.12., 07:56) | drei Commits später, alle „ungetestet“; 168 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Wortlaut/Sources/` oder `Sources/Views/`. „alt“ = `28a208156`.

**Urteil: noch nicht bestanden.** Keine Hauptfunktion ist verloren, und die Aufnahme selbst ist gut geschützt. Aber der Umbau von „Wer spricht?“ hat einen schweren Fehler gebracht (N1: neuer Text verschwindet still). Dazu drei mittlere Mängel (N2 bis N4). Der heutige Stand ist ungetestet.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Aufnehmen, mitlesen, Pause, Markieren, Verwerfen | da | bestanden, RecordView, Recorder |
| Name für einen Absatz, für alle gleichen, für alle folgenden ohne Namen | da, als Angebot nach der ersten Zuordnung; dazu Liste, „Mehrere wählen“, „Ab hier abwechselnd“, Zurücknehmen | Funktion da, Fehler N1 |
| Hinweis „Fonotinta erkennt Stimmen nicht selbst“ in der Abschrift | verschoben in den Einstieg: „Wer gesprochen hat, tragen Sie danach ein“ | bestanden, `q.welcome.names` |
| Text korrigieren, Absatz löschen, Titel ändern, Gespräch löschen | da | bestanden, TranscriptView:150-172 |
| Neu erstellen mit Sprachwahl, Lücke nachholen, frühere Fassung zurück | da, läuft jetzt beim Verlassen der Seite weiter; bis zu drei Fassungen statt einer | bestanden, TranscriptWork; Rest N1 |
| Suche mit Satz, Zeit, letzten Suchbegriffen, Personen | da | bestanden, Transcript:175-202, SearchView |
| Ordner anlegen, umbenennen, löschen | da | bestanden, FoldersView:47-90 |
| Teilen als Text, Ton, PDF, Untertitel; Sprecher und Zeiten an/aus | da, dazu Vorschau | bestanden, Export, ProfileView |
| „Heute N Gespräche“ auf der Startseite | weg | klein, ohne Folgen |
| Datenblatt, Sicherung, Abo verwalten, Wiederherstellen, Sprache, Löschen, Hilfe | da, Datenblatt auf eigenem Blatt | bestanden, ProfileView; Rest K5 |
| Gratis: 3 Gespräche je Woche, 2 Ordner, Text und Ton; Plus: PDF, Untertitel, Zusammenfassung | unverändert | bestanden, TranscriptView:1012-1026, FoldersView:137-141, Allowance |

Versprochen im SOLL, nie gebaut, im Ladentext ausdrücklich nicht behauptet: Live-Aktivität auf dem Sperrbildschirm, Widget, Kurzbefehl. Pause und Stopp gehen also nur in der App. Der gespielte Text wird absatzweise hervorgehoben, nicht Wort für Wort.

## 2. Neue Mängel

### N1, schwer: „Wer spricht?“ überschreibt neu erkannten Text (durch den Umbau entstanden)
- **Ablauf A:** Lücke „Text fehlt“ antippen, während des Nachholens „Wer spricht?“ öffnen. Der Text kommt an, die Lücke wird entfernt. Jetzt einen Namen vergeben: Der nachgeholte Text ist weg, und die Lücke steht auch nicht mehr da. Nachgerechnet: gespeichert bleiben „Guten Morgen.“ und „Bis bald.“, Lücken 0.
- **Ablauf B:** „Abschrift neu erstellen“ läuft, „Wer spricht?“ ist offen. Nach dem Ende ersetzt der nächste Name die neue Abschrift durch die alte. Sprache und Lücken gehören dann zur neuen, der Text zur alten Fassung. Die neue Fassung liegt nicht unter den früheren.
- **Ursache:** Das Blatt behält den Stand vom Öffnen (SpeakerPicker:81) und sichert bei jedem Namen und beim Zurücknehmen die ganze Liste (SpeakerPicker:849-855, 901; TranscriptView:147-149, 954-958). Alt wurde der Name auf den aktuellen Text gesetzt (alt TranscriptView:122-124). „Wer spricht?“ ist während der Arbeit nicht gesperrt (TranscriptView:520-533, 575).
- Milderung: Der Ton bleibt; wer es merkt, kann neu erstellen.
- **Lösung:** Das Blatt meldet nur Namen je Absatz-Kennung, die Abschrift setzt sie auf den aktuellen Text. Passen die Kennungen nach dem Neuerstellen nicht mehr, Blatt schließen und den Grund sagen.
- **Test:** Stand des Blattes merken, `fill` abschließen lassen, Namen sichern: nachgeholter Absatz und Name stehen beide da. Dasselbe mit `rewrite`.

### N2, mittel: Zusammenfassung macht aus gewöhnlichem Text Aufgaben
- **Ablauf:** Jede Zeile ohne Strich oder Punkt mit Leerzeichen davor erscheint unter „Zu erledigen“ mit Kästchen. Nachgerechnet: „1. Eisen niedrig“, „•Eisen niedrig“ (ohne Leerzeichen), „Das Gespräch drehte sich um Blutwerte.“, „## Aufgaben“ und sogar „Keine Aufgaben vereinbart.“ werden Aufgaben. Umgekehrt landet eine Aufgabe mit „• “ unter „Besprochen“.
- **Ursache:** Summary:11-19 und TranscriptView:690 schließen aus der Form auf die Bedeutung; die Anweisung (Summary:167-169) sagt nicht, wie Aufgaben aussehen sollen. Sie verlangt außerdem 3 bis 8 Punkte auch bei einem einzigen Satz, das lädt zum Erfinden ein. Dass im Gespräch Text fehlt, erfährt das Modell nicht und steht nicht in der Zusammenfassung.
- **Lösung:** festes Kennzeichen für Aufgaben verlangen („TODO: “), alles andere ist ein Punkt; Überschriften und Nummern abstreifen; „höchstens 8 Punkte, bei wenig Text weniger“; bei Lücken einen Satz dazu.
- **Test:** `testSummaryLines` um diese Zeilen erweitern. Er prüft heute nur die Musterform und legt die falsche Regel fest.

### N3, mittel: Ein ähnlich gebauter Satz ersetzt den vorigen (Rest von M1)
- **Ablauf:** Die Erkennung beginnt nach einer Pause neu und meldet nur den neuen Satz, ohne Zeiten. Nachgerechnet mit 3 Sekunden Pause: „Am Montag um zehn“, dann „Am Dienstag um elf“: übrig bleibt nur der Dienstag. „Ich nehme die Tabletten“, dann „Ich nehme sie abends“: der erste Satz ist weg. Keine Lücke, kein Hinweis. Beim Lesen einer Datei ebenso.
- **Ursache:** Kehrt die Hälfte der Wörter wieder, gilt es als Korrektur, auch nach langer Pause (Assembler:151).
- **Lösung:** Nach einer Sprechpause nur dann ersetzen, wenn der neue Text mit dem alten beginnt oder fast gleich ist. Im Zweifel beide Sätze behalten, so steht es auch im Kommentar.
- **Test:** beide Paare in `testShortAnswersSurviveARestart`; die Korrekturen („Hund“, „Blutwerte“) müssen grün bleiben. Wie oft iPhones so melden, zeigt nur das Gerät.

### N4, mittel: Der Satz zum Vorlesen fragt nicht nach der Aufnahme (war alt auch so)
- **Ort:** `q.consent.phrase`, gezeigt in StartPages:162. Deutsch „Darf ich mitschreiben lassen?“, Spanisch „¿Le importa si lo transcribo?“, Niederländisch „Mag ik dit laten uitschrijven?“. Wer zustimmt, weiß nicht, dass Ton aufgenommen wird. Englisch, Französisch, Italienisch, Portugiesisch und Polnisch nennen die Aufnahme.
- **Lösung:** zum Beispiel „Darf ich das Gespräch aufnehmen und mitschreiben lassen?“, ebenso Spanisch und Niederländisch.
- **Test:** Der Satz enthält in jeder Sprache das Wort für Aufnehmen.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Blatt „Text korrigieren“ offen, während neu erstellt wird: Die Korrektur geht still verloren, die Fassung gilt trotzdem als von Hand korrigiert (TranscriptView:917-939) | Text behalten und melden; Vermerk erst nach Erfolg. Test: `rewrite` bei offenem Blatt |
| K2 | Zusammenfassung bricht beim Verlassen der Seite ohne Meldung ab; bei kurzen Gesprächen wird nach der Antwort nicht geprüft, ob abgebrochen oder gelöscht wurde (TranscriptView:135-138, 1032-1041; Summary:94-97) | weiterlaufen lassen wie das Neuerstellen, vor dem Sichern prüfen. Test: Löschen während der Antwort |
| K3 | Lehnt das Modell den Inhalt ab, steht „Bitte noch einmal versuchen“, obwohl das nichts ändert (Summary:178-185) | eigener Satz. Test in `testSummaryErrorsAreExplained` |
| K4 | Pause oder Anruf, bevor die Erkennung wieder anläuft, dann „Stopp“: Der aufgehobene Ton wird nicht mehr abgeschrieben (Recorder:216, 441). Ab 1,5 hörbaren Sekunden steht dort eine Lücke, darunter nichts | vor dem Beenden noch abschreiben. Test: Stille, ein Wort, Pause, Stopp |
| K5 | Datenblatt und Datenschutzseite nennen die gespeicherte Zusammenfassung und abgehakte Aufgaben nicht (`data.stored.text`, privacy.html) | ergänzen, 8 Sprachen |
| K6 | Bleibt beim Neuerstellen ein von Hand korrigierter Absatz stehen, verliert die Fassung den Vermerk „von Hand korrigiert“ (TranscriptWork:67) und wird später eher verworfen | Vermerk behalten, wenn alter Text übernommen wurde |

### Schwerpunkte im Einzelnen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Anruf, Siri, Mikrofon belegt | bestanden | Recorder:318-376; `testCallInterruptsAndContinues`, `testResumeIsOfferedWhenTheCallNeverEnds` |
| Bildschirmsperre | bestanden im Code | project.yml `UIBackgroundModes: audio`, Dateischutz Models:204-215 |
| App-Ende, Absturz, leerer Akku | bestanden, höchstens rund 10 Sekunden fehlen und werden genannt | Rescue; `testCrashedRecordingIsRescued` |
| Voller Speicher | bestanden: Start erst ab 50 MB, Halt unter 20 MB, dann weiter | Recorder:162, 423; `testFullStorageStopsInTimeAndContinues` |
| Bluetooth, Kopfhörer | bestanden | Recorder:378-399; `testHeadsetChangeRestartsMicrophone` |
| Mikrofon verweigert oder entzogen | bestanden: Hinweis und Weg in die Einstellungen; beim Entziehen beendet iOS die App, dann greift die Rettung | RecordView:255-271, `testDeniedMicrophoneLeadsToSettings` |
| Reihenfolge, Zeitmarken, Lücken | teilweise | Tests grün gerechnet; N1, N3 |
| Sprecher | nicht bestanden | N1 |
| Korrekturen bleiben | bestanden, frühere Fassung zurückholbar; Rest K1, K6 | Models:97-173, `testHandCorrectedVersionSurvivesRewriting` |
| Suche | bestanden | `testSearchFindsSpeakerAndKeepsWholeWords` |
| Zusammenfassung erfindet nichts | nicht bestanden | N2 |
| Zusammenfassung nennt Fehler | bestanden für Sprache, Modell nicht bereit, zu lang (wird geteilt); kein Netz nötig; Rest K2, K3 | Summary:178-185, `testTooLongSectionIsHalved` |
| Einwilligung vor der Aufnahme, sichtbar | bestanden: vor der allerersten immer, danach abschaltbar, Zeile immer da | RootView:120-127, 265-271; RecordView:114-124 |
| Einwilligung in jeder Sprache richtig | nicht bestanden | N4; Hinweis auf Strafbarkeit in allen 8 Sprachen vorhanden |
| Was das Gerät verlässt | bestanden: nichts außer selbst Geteiltem; Erkennung nur auf dem Gerät | Speech:97, `data.sent.nothing`; Rest K5 |
| Löschen löscht alles | bestanden: Ton, Text, Teilstücke, geteilte Kopien; Zähler und Einstellungen bleiben und das steht da | Rescue:322-372; `testDeleteEverythingLeavesNothing`, `testSharedCopyGoesWithTheConversation` |
| Teilen und Export | bestanden, Lücken stehen mit drin | Export; `testSubtitlesNameGapsWithoutOverlapping` |
| Bezahlen, Gratis-Grenzen | bestanden im Code, Ladentext stimmt überein | PlusView, Recipe, store-texte.md |
| Datenschutz-Datei | bestanden: C617.1 für den Kern, dazu CA92.1 und E174.1 | Resources/PrivacyInfo.xcprivacy |

## 3. Übersetzung und Tests

- **Texte:** 362 Texte in jeder der 8 Sprachen, gleiche Platzhalter; `check_strings.py` meldet „Übersetzungen OK“. Für Fonotinta nur Hinweise auf angeblich unbenutzte Texte, die der Code zusammengesetzt aufruft.
- **Unter Linux gerechnet:** 21 Tests (alle 18 aus `AssemblerTests`, 3 aus `ReviewTests`), alle grün. Die übrigen brauchen Apples Bausteine und liefen hier nicht.
- **Abgeschwächt?** Nein. Tests stiegen von 74 auf 168. Entfallen ist nur `testTitleSuggestion`, ersetzt durch zehn Titel-Tests, und der Streifen über mehrere Gespräche, den es nicht mehr gibt. `testSpokenFileIsTranscribed` ist strenger: ohne Erkennung übersprungen statt grün.
- **Mac:** Für `e051eb036` gibt es keinen Prüflauf. TestFlight 51664225520 und Fotos 51182790209 (beide `28a208156`) endeten ohne Erfolg.
- **Kernabläufe ohne Test:** N1; Gratis-Schranke bei PDF, Untertiteln, Ordnern und Zusammenfassung; Aufgaben-Erkennung (N2); Einwilligungsblatt vor der ersten Aufnahme und abgeschalteter Hinweis; Abbruch der Zusammenfassung (K2); Kauf.

## 4. Offene Punkte der letzten Nachprüfung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 kurze Antworten | teilweise | die drei genannten Paare bleiben erhalten (nachgerechnet); Rest N3 |
| M2 Löschen während der Rettung | bestanden | Rescue:207-238, 320-348 |
| M3 Erinnerung vor Testende | bestanden | PlusView:692-702, `testReminderComesOnTheDayThePageNames` |
| M4 Ladentext zur Übertragung | bestanden | „Die App überträgt …“ und Satz zur iPhone-Sicherung |
| M5, M6 Sichern, geteilte Kopien | bestanden | Rescue:218-221, Export:174-182 |
| M7 Handkorrektur nach zweimal Neuerstellen | bestanden | Models:97-173, `testHandCorrectedVersionSurvivesRewriting` |
| M8 Sprachpaket anbieten | bestanden | SpeechPack |
| M9 lange Aufnahme gilt als unvollständig | bestanden | Rescue:112-116, `testManyPartsDoNotDoubtAGoodFile` |
| M10 „Ich“ nach Sprachwechsel | bestanden | Models:24-38 |
| M11 Datum über Mitternacht | bestanden | DayText |
| M12 Wiederherstellen ohne Netz | bestanden | `testRestoringSaysWhatHappened` |
| M13 fremde Zugangsdaten | bestanden | project.yml, `testNoProxySecretInTheApp` |
| K1 bis K11 | bestanden | K1 TranscriptWork, K10 `XCTSkipIf`, K11 support.html |

## 5. Funde für alle Apps

- Blätter, die beim Öffnen eine Kopie der Daten ziehen und am Ende die ganze Liste sichern, überschreiben alles, was inzwischen im Hintergrund entstand (N1). In jeder App mit Hintergrundarbeit prüfen.
- Aus der Form einer KI-Antwort nicht auf ihre Bedeutung schließen (N2); festes Kennzeichen verlangen und Gegenbeispiele testen.

## 6. Nicht prüfbar

- Alles am Gerät: echtes Mikrofon, 60 Minuten mit gesperrtem Bildschirm, Anruf, Bluetooth, leerer Akku, Güte der Abschrift und der Zusammenfassung mit Apple Intelligence.
- Ob die heutige Oberfläche übersetzt wird und die 168 Tests laufen: braucht einen Mac-Lauf für `e051eb036`.
- Kauf, Gratis-Tage und Wiederherstellen mit echtem Apple-Testkonto.
- Platzhalter für Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite sind weiter offen (Inhaber).

# Lauf 1, 27.12., Funktion

Frischer Prüfer, nichts gebaut. Stand `21e0ac1ae`, verglichen mit `e051eb036`. Nur Funktion, keine Design-Noten. **Prüfung am Quelltext: Der Prüflauf 52172221000 wartet noch auf einen Mac, das Urteil gilt erst, wenn er grün ist.** Pfade ohne Ordner liegen unter `Apps/Wortlaut/Sources/` oder `Sources/Views/`.

**Urteil: bestanden unter Vorbehalt.** N1, N2, N4 und K1 bis K6 sind behoben. N3 ist im beschriebenen Ablauf behoben, ein schmaler Rest bleibt (R1). Kein neuer schwerer oder mittlerer Mangel belegt, sechs kleine (R1 bis R6). R1 noch vor dem ersten Test am iPhone beheben: Dort könnte still ein Satz fehlen, und die Änderung ist eine Zeile.

**Wie geprüft:** alle Änderungen gelesen. Unter Linux die echten Dateien Edits, TranscriptWork, SummaryWork, Summary, Models, Gaps, Assembler und Transcript übersetzt; Apples Datenablage, Oberfläche, Erkennung und Sprachmodell waren dabei nachgebaut. Aufnahme, Ansichten und Kauf nur gelesen.

## 1. Die Mängel der letzten Prüfung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 „Wer spricht?“ überschreibt Text | **bestanden** | Das Blatt meldet nur Namen je Absatz (SpeakerPicker `apply`, `undo`), gesetzt wird auf den jetzigen Text (Edits:54-60, TranscriptView `change`). 6000 Zufallsfolgen zu je höchstens 60 Schritten: kein Text überschrieben, nichts Gelöschtes zurück, nach App-Ende alles Gesicherte da. Vier Folgen schlugen an: zwei sind R4, zwei waren ein Irrtum der Probe selbst (richtige, aber andere Meldung). Gegenprobe mit dem alten Verhalten: 356 von 1000 Folgen scheitern |
| N2 erfundene Aufgaben | **bestanden** | Nur „TODO:“ macht eine Aufgabe (Summary `SummaryLine.parse`), die Anweisung verlangt es, keine Mindestzahl mehr. Alle Beispiele der letzten Prüfung nachgerechnet, 8 Sprachen. Fehlt das Zeichen, bleibt die Zeile als Punkt stehen. Reste R2, R3 |
| N3 ähnlicher Satz ersetzt den vorigen | **bestanden im beschriebenen Ablauf**, Rest R1 | Assembler:134-181. Beide Beispiele bleiben ganz, mit richtiger Zeitmarke. Zufallsprobe Wort für Wort mit 1,7 s Abstand: kein Satz ab zwei Wörtern verloren |
| N4 Satz zum Vorlesen | **bestanden** | Alle 8 Sprachen fragen natürlich nach Aufnahme und Mitschrift; `testConsentPhraseAsksForRecordingAndTranscript` |
| K1 Korrektur beim Neuerstellen | **bestanden** | Blatt bleibt mit dem Text offen und bietet Kopieren an, Vermerk erst nach Erfolg (Edits:62-70, TranscriptView `EditSegmentView`) |
| K2 Zusammenfassung beim Verlassen | **bestanden** | SummaryWork läuft weiter und prüft vor dem Sichern auf Abbruch und Löschen; mitgerechnet in den Zufallsfolgen. Rest R5 |
| K3 Modell lehnt ab | **bestanden** | eigener Satz, 8 Sprachen; `testDeclinedSummaryLeavesAMessage` |
| K4 Rest-Ton bei „Stopp“ nach Pause | **bestanden im Code** | Recorder `transcribeRest`, AudioTap `hasBacklog`. Folge: „Stopp“ kann im seltensten Fall gut 6 statt 3 Sekunden dauern |
| K5 Datenblatt | **bestanden** | `data.stored.text` in 8 Sprachen, privacy.html deutsch und englisch |
| K6 Vermerk „von Hand korrigiert“ | **bestanden**, Rest R4 | TranscriptWork:69-73, `testKeptCorrectionKeepsItsNote` |

## 2. Neue Mängel und Reste

| Nr. | Schwere, Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| R1 | klein, solange kein iPhone es zeigt; sonst mittel. War alt auch so | Der nächste Satz beginnt mit demselben Wort, und zwischen zwei Meldungen der Erkennung liegt **weniger als 1 Sekunde**: „Nehmen Sie morgens eine halbe Tablette.“, dann „Nehmen Sie abends keine“ ergibt „Nehmen / Sie abends keine“. Der erste Satz fehlt ohne Hinweis. Die Sekunde zählt ab der letzten Meldung, nicht ab dem letzten Wort: Kommt der fertige Satz mit Satzzeichen spät, ist sie schnell unterschritten. Ursache Assembler:157-159 | Hat der alte Satz echte Zeiten, ist er abgeschlossen; schrumpft die Meldung dann auf die Hälfte, ist es ein neuer: `silence == nil \|\| oldLast.end > oldFirst.start \|\| …`. Ausprobiert: Beispiel richtig, alle 21 gerechneten Tests grün. Test: fertiger Satz mit Zeiten, 0,4 s später „Nehmen“, dann wachsend |
| R2 | klein, selten | „TODO: Es wurden keine Aufgaben vereinbart“, „TODO: No tasks were agreed“, „TODO: Rien“, „Nada“, „Niente“, „Niets“, „Nie ma zadań“, „Não há tarefas“ werden Aufgaben mit Kästchen; die Liste kennt nur wenige feste Formen (Summary `nothing`) | Liste ergänzen und Zeilen verwerfen, die mit „keine“, „no tasks“ usw. beginnen und das Wort für Aufgabe enthalten. Test: diese Zeilen |
| R3 | klein, selten | Weicht das Modell ab, steht das Kennzeichen sichtbar da und das Kästchen fehlt: „TODO : Termin“, „- [ ] TODO: Termin“, „TODO 1: Termin“, neu begonnene Nummer „1. TODO: Termin“. Eine ganz fett gesetzte kurze Zeile („**Eisen zu niedrig**“) gilt als Überschrift und verschwindet (Summary `isBoldHeading`). „1. Mai ist frei“ als erste Zeile verliert die Zahl | Nummer und Kästchen vor „TODO“ immer abstreifen, „TODO :“ zulassen; fette Zeile nur weglassen, wenn darunter Punkte folgen. Test: diese Zeilen |
| R4 | klein, sehr selten | Bleibt irgendein Absatz stehen, gilt die neue Fassung als von Hand korrigiert, auch wenn der korrigierte ersetzt wurde. Nach mehrfachem Neuerstellen (gefunden: 4-mal) verdrängen solche Fassungen die mit der echten Korrektur, und das Menü zeigt „von Hand korrigiert“ falsch an. Durch K6 entstanden (2 von 6000 Folgen, ohne K6-Änderung keine) | Vermerk nur, wenn ein stehen gebliebener Absatz wirklich korrigiert war (Kennungen der korrigierten Absätze merken). Test: Korrektur, 4-mal neu erstellen mit einem stummen Stück, Korrektur noch zurückholbar |
| R5 | klein, nur am Gerät messbar | Die Zusammenfassung läuft jetzt auch weiter, wenn eine Aufnahme beginnt; das Neuerstellen hält dagegen an (RootView:83 kennt nur TranscriptWork). Beides rechnet auf demselben iPhone, die Mitschrift könnte stocken. Der Ton ist nicht gefährdet. Hängt das Modell, gibt es keinen Abbruch, und jedes andere Gespräch meldet „Gerade wird ein anderes Gespräch zusammengefasst“ bis zum Neustart | Bei Beginn der Aufnahme anhalten und danach neu beginnen oder melden; Zeitgrenze. Test: Aufnahme öffnen während `job != nil` |
| R6 | klein, Häufigkeit zeigt nur das iPhone | Denkpause ab 1 s mitten in einem kurzen Satz und danach ein berichtigtes Wort: „Wir sehen ein“, „Wir sehen uns im Mai“ steht doppelt da. Ebenso „zwanzig Euro“ und „20 €“. Kein Verlust, gewollt nach „im Zweifel beide“. Vorher wurde ersetzt | so lassen, am iPhone zählen. Wird es häufig, das letzte Wort des alten Satzes von der Zählung ausnehmen |

## 3. Abwägung zu N3: Was ist am echten iPhone wahrscheinlicher?

- **iPhones ab iOS 26 mit geladenem Sprachpaket** sind gar nicht betroffen: Die neue Erkennung meldet fertige Stücke mit Zeiten, die Regel ist dort aus (Speech `needsRotation = false`).
- **Ältere iPhones und solche ohne Sprachpaket:** Neue Sätze wachsen üblicherweise Wort für Wort. Dann ist die Regel sicher, auch bei „Nehmen Sie morgens / abends eine halbe Tablette“. Käme so ein Satz ab fünf Wörtern **am Stück** nach der Pause, ersetzte er den vorigen noch; das ist unwahrscheinlich.
- Doppelte Sätze nach Denkpausen (R6) sind wahrscheinlicher als verlorene. Das ist die richtige Seite: Doppeltes sieht man und streicht es.
- **Nur am iPhone feststellbar:** wann genau die Erkennung nach einer Pause neu beginnt, ob vorher noch ein fertiger Satz mit Satzzeichen kommt (R1), wie oft sie nach Pausen noch Wörter berichtigt (R6), und dasselbe beim Neuerstellen aus der Datei.

## 4. Übrige Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Aufnahme geht nie verloren | bestanden im Code | Am Schreiben der Tondatei und an der Rettung ist nichts geändert; „Stopp“ schließt erst das Mikrofon, dann wartet es auf Text, der Absturzschutz bleibt bis zum Sichern |
| Löschen während Hintergrundarbeit | bestanden | Rescue `Removal` meldet es jetzt auch der Zusammenfassung; Zufallsfolgen, `testSummaryIgnoresADeletedConversation` |
| Schranken der Gratisfassung | unverändert | FreePlan: 2 Ordner, Text und Ton frei, PDF, Untertitel und Zusammenfassung nur mit Abo; 3 Gespräche je Woche unberührt |
| Einwilligung vor der ersten Aufnahme | unverändert | RootView `ConsentNote.asks`, gleiche Bedingung wie vorher |
| Ältere gespeicherte Zusammenfassungen | lesbar | Alle Sätze bleiben; frühere Aufgaben ohne Kennzeichen stehen unter „Besprochen“, ihr Haken ist nicht mehr zu sehen. Betrifft nur Testgeräte, solange die App nicht im Laden ist |
| Zusammenfassung bei Lücken | bestanden | Hinweis auf der Seite und im PDF, das Modell erfährt es |
| Verlorene Funktionen | keine gefunden | |

## 5. Übersetzung und Tests

- `check_strings.py`: „Übersetzungen OK“; 372 Texte in jeder der 8 Sprachen. Für Fonotinta nur die bekannten Hinweise auf Texte, die der Code zusammengesetzt aufruft. Der Weg „Vorherige Abschrift zurückholen“ heißt in allen 8 Sprachen wie im Menü.
- **Abgeschwächt oder entfernt? Nein.** App-Tests 162 → 185, Oberflächen-Tests 6 → 10, dazu die gemeinsame Kauf-Prüfung. Drei Tests wurden angepasst, weil Aufgaben jetzt ein Kennzeichen haben und eine vierte Fehlermeldung dazukam; jeder prüft mindestens so viel wie vorher.
- **Unter Linux gerechnet:** 21 Tests (18 aus `AssemblerTests.swift`, 3 aus `ReviewTests`), alle grün. Zwei aus `AssemblerTests.swift` ausgelassen, weil sie Apples Bausteine brauchen.
- **Scheitern die neuen ohne die Änderung?** Gerechnet für N3: `testShortAnswersSurviveARestart` und `testTimesOfTheFinalResultDecide` scheitern am alten Stand, `testCorrectionsAreStillReplaced` ist beide Male grün (Schutz gegen Übertreiben). Für N1 zeigt es die Gegenprobe oben. Übrige nur gelesen: Sie prüfen Wirkung, die es vorher nicht gab; `EditsTests` selbst lief hier nicht.
- **Lücke in den Tests:** Kein Test öffnet das Blatt „Wer spricht?“ in der laufenden App, während neu erstellt wird. Ob es schließt und danach die Meldung kommt, ist nur gelesen.

## 6. Wartet auf Fotos, Mac oder iPhone

- **Fotos:** Zusammenfassung mit Aufgaben, Punkten und dem Hinweis auf fehlende Teile; der längere Satz zum Vorlesen in allen Sprachen und bei großer Schrift; Meldung im Korrektur-Blatt mit zwei langen Knöpfen; Datenblatt mit längerer Zeile; PDF mit Aufgabenliste.
- **Mac:** ob alles übersetzt und alle Tests grün sind, vor allem Aufnahme (K4), Oberfläche und Kauf-Prüfung.
- **iPhone:** Abschnitt 3; ob Apples Modell „TODO:“ in allen Sprachen zuverlässig schreibt; Zusammenfassung während einer Aufnahme (R5); 60 Minuten bei gesperrtem Bildschirm, Anruf, Bluetooth; Kauf mit Apple-Testkonto.
