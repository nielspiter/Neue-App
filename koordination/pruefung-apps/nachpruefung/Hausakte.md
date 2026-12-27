# Nachprüfung Hausakte (Folenda) · Zweig claude/scanner-leitbild

## Lauf 1 · 22.12.2026 · Code d3f2f1e68 · CI 50950355855 grün (39 Tests) · Fotos 50939004747, 50954122475
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8 |
| menschlich statt KI | 6 | 7,5 |
| eigenständig | 7 | 8 |
| Klarheit | 7 | 7,5 |
| Handwerk | 6 | 6,5 |

Vor der Einreichung müssen die Fehler 1–3 behoben sein. Tests: 39 von 39 grün (tests.txt).

### 1. Noten (vor Teil B festgelegt, danach nicht geändert)
- **Leicht/modern 8:** `2-akte` hat hellen kühlen Grund, feine Karten und ein großes leichtes Datum. Unten wird es mit Ausschnitt, Mappenliste und Leiste dicht.
- **Menschlich statt KI 7,5:** Die Klammer am echten Papier (`2-akte`, `11-papier`) ist eine eigene Idee. `1-begruessung` ist dagegen Schablone: Symbol mit Farbverlauf und drei Häkchen.
- **Eigenständig 8:** Klammer, Papierausschnitt und Titelblatt (`4-notfallmappe`) hat keine der vier geöffneten Vergleichs-Apps. Begrüßung und Bezahlseite sind Hausstandard.
- **Klarheit 7,5:** `12-ablegen` und `2-akte` versteht man sofort. `3-fristen` zeigt „Erinnerungen aktiv: 0“ und zugleich „Erinnerung: 29.01.2027“.
- **Handwerk 6,5:** In `4-notfallmappe` ist „Kontaktblatt (2) ändern“ halb vom Knopf verdeckt. In `6-bezahlseite` verdeckt der untere Block die Vorteile.

### 2. Gestaltungsaufgaben (nach Wirkung)
1. **`6-bezahlseite`, `16-fr`:** Drei Verweise untereinander füllen fast ein Viertel der Seite. Lösung: eine Zeile, 11 pt, kurze Wörter („Wiederherstellen · AGB · Datenschutz“), Tippfläche 44 pt. Abnahme: Vorteilskarte ohne Scrollen sichtbar.
2. **`4-notfallmappe`:** Die Zeile „Kontaktblatt“ ist angeschnitten. Lösung: als letzte Zeile in die Karte oder Titelblatt 180 → 150 pt. Abnahme: keine halbe Textzeile über dem Knopf.
3. **`3-fristen`:** Die Erlaubnis ist eine unscheinbare Karte ohne Folge. Lösung: „Erinnerungen sind aus“ mit Knopf „Erlauben“; ohne Erlaubnis kein Erinnerungsdatum. Abnahme: kein Widerspruch im Bild.
4. **`1-begruessung`:** Lösung: Verlaufssymbol weg, stattdessen Papierausschnitt mit Klammer (96 pt), Häkchen in #4A5060. Abnahme: höchstens zwei violette Stellen.
5. **`1`, `6`:** Der Grund ist etwa #F2F2F7, im Rest der App etwa #F7F8FB. Lösung: überall #F7F8FB. Abnahme: gleicher Farbwert.
6. **`3-fristen`:** Die Filter brechen auf zwei Zeilen um, und die Karte hat drei Knöpfe. Lösung: Filter in einer schiebbaren Zeile, „Original ansehen“ streichen (der Ausschnitt ist schon antippbar). Abnahme: zweite Frist ganz lesbar.

### 3. Aufgaben
| ID | Urteil | Beleg |
|---|---|---|
| P1 | halb | `testReportedWrongDeadlines` grün, genau die 4 Sätze. Derselbe Fehlertyp besteht weiter (Fehler 2). |
| P2 | bestanden | `testPermissionPlansAtOnce`, `testMissedLeadIsCaughtUpOnce` grün, aber mit Attrappe. Echte Mitteilung und Rückkehr in den Vordergrund nur am Gerät prüfbar. |
| P3 | bestanden | `testLockCoversOpenSheet` grün, `13-sperre` zeigt bei offenem Papier nur das Sperrbild. Der Test ruft die Sperre direkt auf; App-Umschalter und Face ID nur am Gerät. |
| P4 | bestanden | `testBrokenIndexIsNeverOverwritten`, `testFailedSaveLeavesNothingBehind` grün. Lücke beim zweiten Schaden (Fehler 6). |
| P5 | bestanden | `testPendingTextIsReadLater`, `testLateTextKeepsOwnChoices` grün. „Art ändern“ und „Text neu erkennen“ nur im Quelltext (DocumentView:131–153). |
| P6 | bestanden (Kern) | `testImportedPDFBecomesDocument` grün. Der Weg über Menü und Auswahl ist ungetestet, nur am Gerät prüfbar. |
| P7 | halb | Der genannte Satz ist in allen 8 Sprachen weg. Unter „Ich“ steht eine schlimmere KI-Aussage (Fehler 1). |
| P8 | bestanden | `testExportContainsEveryPDF` grün (3 PDFs, volle Größe, fehlende PDF scheitert), `15-export`; iCloud-Zeile weg. Unterschrift: braucht Inhaber. |
| D1 | bestanden | `2-akte`, `3-fristen`, `7-akte-dunkel`; `testSnippetFromScan` grün. Einrasten nur am Gerät. |
| D2 | halb | Ausweis, Mietvertrag, Pass und Bon sind unterscheidbar. Police und Protokoll sind auf keinem Bild; der Test prüft nur Quer- oder Hochformat. |
| D3 | bestanden | Je drei violette Stellen in `2`, `3`, `4`; weniger in `5`. `1` und `6` liegen darüber, waren aber nicht genannt. |
| D4 | bestanden | `2-akte`, `14-mappen`: Liste ohne Auslassungspunkte, „1 fehlt“ in Bernstein. Versicherung nicht im Bild. |
| D5 | bestanden | `4-notfallmappe`: Familie vorgewählt, „6 Seiten: …“, Knopf aktiv und ganz sichtbar. |

### 4. Fehler, schwerster zuerst (alt oder neu lässt sich ohne Vorstand meist nicht trennen)
1. **Falsche Datenschutz-Aussage in der App.** Der Datenschutz-Block des Kerns unter „Ich“ sagt: „Ein Foto wird nur zur Auswertung an den KI-Dienst OpenAI übertragen“, dazu „Vor dem nächsten Foto wirst du gefragt“ und ein Verweis auf OpenAI. Das widerspricht „Nur auf diesem iPhone“ auf derselben Seite, der Datenschutzseite und dem Store-Text.
   - Ort: MeView:24, CoreSettingsView:218–243, AppConfig:85, Kern-Texte de:93/94/182; Recipe.swift überschreibt nur `paywall.calm.cancel`. `5-ich` endet vor dieser Stelle.
   - Abnahme: Bild von „Ich“ ganz unten, ohne KI und OpenAI, in 8 Sprachen.
2. **Falsche Kündigungsfristen mit „hoher Sicherheit“.** „Kündigungsfrist 4 Wochen zum Monatsende. Nächste Rechnung: 01.04.2027“ ergibt 04.03.2027 sicher. „3 Monate zum Quartalsende“ mit „Nächste Zahlung 01.07.2027“ in der Folgezeile ergibt 01.04.2027 wahrscheinlich.
   - Ursache: „zum“ gilt als Bezug, auch wenn danach ein anderes Ziel als das Datum steht (DeadlineFinder:335–353). Ermittelt mit einem Python-Nachbau der Regeln, nicht in Swift.
   - Abnahme: beide Sätze als Test → keine Frist.
3. **Löschen untertreibt und ist unvollständig.** Die Rückfrage nennt nur „Verlauf, Fortschritt und Einstellungen“, gelöscht werden aber alle Papiere (Kern-Text de:98). Die geteilte Notfallmappe (Ausweise, Gesundheit) bleibt im Zwischenspeicher, weil weder das Schließen noch „Alle Daten löschen“ sie entfernt (EmergencyView:225, MeView:256). Die Datenschutzseite verspricht das Löschen aller Papiere.
   - Abnahme: Rückfrage nennt die Papiere; Test: nach dem Löschen liegt keine PDF mehr im Zwischenspeicher.
4. **Erinnerungen aus, Anzeige sagt an.** Bei ausgeschaltetem Schalter unter „Ich“ und erteilter Erlaubnis zeigt „Fristen“ weiter „Erinnerungen aktiv: n“ und Daten, geplant ist nichts (DeadlinesView:21, Reminders:123 fragen den Schalter nicht ab). `9-en-fristen` zeigt zudem „Active reminders: 5“ neben „Allow reminders“; Ursache aus dem Quelltext nicht erklärbar.
   - Abnahme: Schalter aus → 0 und „keine Erinnerung“; Bild 9 neu.
5. **Sprachwahl wirkt nur halb.** Kern-Texte (Bezahlseite, Abo, Datenschutz) folgen der iPhone-Sprache, nicht der Wahl in der App (Kern-L10n:14–16). `16-fr` verdeckt das, weil dort auch die iPhone-Sprache umgestellt wird (screenshots.txt:18). Dazu mischt der Kern „du“ mit „Sie“ und „Premium“ mit „Voll“.
   - Abnahme: iPhone Deutsch, App Französisch → Bezahlseite ganz französisch.
6. **Zweiter Verzeichnisschaden ohne Sicherung.** `index.bak` wird nur angelegt, wenn noch keine existiert (DocStore:225). Beim zweiten Mal überschreibt „Neu aufbauen“ das Verzeichnis, obwohl der Text eine Kopie verspricht.
   - Abnahme: Test mit zwei Schäden, beide Fassungen erhalten.
7. **Unlesbares Verzeichnis löscht alle Erinnerungen.** `start()` und die Rückkehr planen dann mit leerer Liste (RootView:135, 276). Abnahme: unlesbar → Geplantes bleibt.
8. **Kleinere Textfehler:**
   - „Ich“ zeigt ohne Antwort von Apple den Beispielpreis 9,99 € als echten Preis (MeView:236).
   - Ein Fehler beim Notfall-PDF meldet „Ablegen hat nicht geklappt“ (EmergencyView:106).
   - Die Hilfeseite nennt „Frist nicht erkannt – bitte eintragen“; im Papier steht „Bitte eintragen“.
   - „Nur auf diesem iPhone“ stimmt mit iCloud-Backup nicht ganz: Die Ablage ist nicht vom Backup ausgenommen, die Datenschutzseite erwähnt es nicht.
9. **Braucht Inhaber:** Name, Anschrift und E-Mail fehlen auf Datenschutz- und Hilfeseite (Platzhalter).

### 5. Nicht prüfbar
- Kamera, echte Scans, Face ID, App-Umschalter, zugestellte Mitteilungen, Käufe mit echten Preisen.
- Fotos- und Dateien-Auswahl am Gerät, Tempo bei vielen Seiten, Öffnen der ZIP.
- „Ich“ unterhalb von „Haushalt“, zweite Frage der Begrüßung, leere App, große Schrift außerhalb der Bezahlseite: keine Bilder.
- Übersetzungen nur stichprobenartig gelesen. Sieben der elf Vergleichsbilder habe ich nicht geöffnet.


## 27.12., Funktion nach Umbau

Code 2eff39bad (claude/scanner-leitbild). Nur Funktion, keine Noten. Verglichen mit d3f2f1e68 (Lauf 1, 22.12.) und 910b59989 (24.12. abends, letzter Stand vor der neuen Gestaltung).
Pfade: V = `Apps/Hausakte/Sources/Views`, L = `…/Logic`, M = `…/Model`, T = `Apps/Hausakte/Tests/HausakteTests.swift`.

**Urteil: noch nicht bestanden.** Kein schwerer Fehler gefunden. Ein mittlerer (N1), drei kleine (N2 bis N4), dazu drei kleine Verluste. Der Prüflauf fehlt noch.

**Beleglage:** Prüflauf CI 52113322385 auf `claude/pruef-hausakte`: „Übersetzungen und Proxy“ grün, „App bauen (Hausakte)“ wartete beim Schreiben noch. „112 Tests grün“ steht nur im Titel von ba98d49b7 (26.12., 07:25), ohne Laufnummer. Die sechs Stände danach nennen keinen Testlauf. Deshalb heißt es unten „im Quelltext“, nicht „bestanden“. Endgültig bestanden erst, wenn der Lauf grün ist.

### 1. Funktionen: vorher gegen heute (im Quelltext)
| Funktion | Heute | Beleg |
|---|---|---|
| Scannen aus Leiste, Mappe, Lücke | da; neu auch „Nächstes Papier scannen“ | V/RootView:handle, V/FolderView:132, V/FiledView:130 |
| Fotos und Dateien einlesen | da | V/RootView (Menü am Scannen-Knopf), V/ArchiveView (Importieren) |
| Gratis-Grenze 15 Papiere, Bezahlseite, Wiederherstellen, Abo verwalten | da | T:341, V/FullAccessView, V/MeView:476 |
| Ablegen: Art, Mappe, Person, Frist, Vorlauf | da | V/FilingView:295–351 |
| Titelbausteine zum Antippen (Aussteller, Datum) | **verloren**; Titel wird vorgeschlagen und lässt sich nur noch tippen | früher `titleChips`, heute V/FilingView:424 |
| Unsicherer Absender wird nachgefragt | da | V/FilingView:379, T:1192 |
| Ablegen vor Ende der Erkennung, Nachlesen beim Start | da, siehe N2 und N3 | L/Scanning:286, T:710 |
| Papier: Original, Text, Teilen, Umbenennen, Art, Mappe, Person, Text neu lesen, Löschen | da | V/DocumentView |
| Frist ändern, „Datum stimmt“, „Hat keine Frist“, erledigt, zurückholen | da | V/DocumentView, T:1033, T:1341 |
| Knöpfe „Frist ändern“ und „Erledigt“ bei der nächsten Frist in „Fristen“ | **verändert**: nur noch langes Drücken oder auf dem Papier | V/DeadlinesView:49–63, 310 |
| Fristen nach Art filtern | **verloren**; dafür nach Jahren gruppiert | V/DeadlinesView:36, T:1357 |
| Erinnerungstag je Zeile in „Fristen“ | **verändert**: steht auf dem Papier; in der Liste nur ein Hinweis, wenn etwas fehlt | V/DeadlinesView:75–88, V/DocumentView:224 |
| Abgelaufen, Frist fehlt, Erledigt | da | V/DeadlinesView:108–187 |
| Akte: Suche, nächste Frist, alle Mappen | da | V/ArchiveView |
| Akte: „Zuletzt abgelegt“ | **verloren** | in V/ArchiveView nicht mehr vorhanden |
| Akte: „x von 7 vollständig“ und fehlende Papiere je Mappe | **verändert**: sichtbar erst in der Mappe und in der Notfallmappe | V/ArchiveView (`status`), T:1163, T:1324 |
| Notfallmappe: Familie gratis, weitere mit „Voll“, Kontakte, PDF | da | V/EmergencyView, T:359, T:1076 |
| Haushalt, Personen, Sperre, Sprache, Aussehen, Export, Datenblatt, Löschen, Hilfe | da | V/MeView, T:559, T:772 |
| Tipp auf eine Mitteilung öffnet das Papier; Neuzeichnen nach Mitternacht | da | HausakteApp:179, T:1089, T:1101 |

Empfehlung zu den Verlusten: „Erledigt“ bei der nächsten Frist wieder sichtbar machen. Die übrigen sind vertretbar, wenn sie gewollt sind.

### 2. Offene Punkte aus Lauf 1
| Nr. | Ergebnis | Beleg |
|---|---|---|
| 1 Falsche KI-Aussage | im Quelltext behoben | eigene Seite V/MeView:5–8; Test T:846 über 8 Sprachen |
| 2 Falsche Kündigungsfristen | im Quelltext behoben | beide Sätze aus dem Bericht stehen in T:165 mit „keine Frist“, dazu 31 weitere; Gegenprobe T:210 |
| 3 Löschen unvollständig | **teilweise** | Rückfrage nennt Papiere und PDFs in 8 Sprachen (T:870), PDF- und ZIP-Kopien werden entfernt (L/ArchiveExport:101, T:650). Zugestellte Mitteilungen bleiben: N1 |
| 4 Erinnerungen aus, Anzeige sagt an | im Quelltext behoben | L/Reminders:187, T:482, T:499 |
| 5 Sprachwahl wirkt nur halb | im Quelltext behoben | eigene Ansichten mit `T()`, T:858. iPhone Deutsch, App Französisch: kein Bild gesehen. Die Systemfragen zu Kamera und Face ID folgen der iPhone-Sprache |
| 6 Zweiter Verzeichnisschaden | im Quelltext behoben | M/DocStore:317, T:632 |
| 7 Unlesbares Verzeichnis löscht Erinnerungen | im Quelltext behoben | L/Reminders:128, T:513 |
| 8 Beispielpreis | im Quelltext behoben | T:881 |
| 8 Fehlertext beim Notfall-PDF | im Quelltext behoben | V/EmergencyView:91 |
| 8 Hinweis auf iCloud-Backup | im Quelltext behoben | `sheet.backup.1`, `me.stamp.body` in 8 Sprachen, `docs/hausakte/privacy.html` |
| 8 Hilfeseite | **nicht bestanden** | nach dem Umbau wieder falsch: N4 |
| 9 Name, Anschrift, E-Mail | **offen, braucht den Inhaber** | Platzhalter in `docs/hausakte/privacy.html` und `support.html` |

### 3. Funde „für alle Apps“
| Fund | Ergebnis |
|---|---|
| Zahlenfelder | entfällt, keine Zahleneingabe |
| Aussage zum KI-Dienst, Beispielergebnis auf eigenes Foto, Zustimmungssatz | entfällt, kein KI-Dienst; T:846 |
| Mikrofon im Hintergrund | entfällt, kein Ton (`project.yml`) |
| Apples Datenschutz-Datei | im Quelltext in Ordnung: C617.1 und CA92.1, keine erhobenen Daten |
| Ladentext gegen Bezahlseite | stimmt überein: Jahresabo oder Einmalkauf, „kein Wochenabo“ (`Apps/Hausakte/docs/store-texte.md:44–46`) |
| Löschen: Test über alle Schlüssel | **fehlt**; T:650 prüft nur die Sperre. Im Kern bleiben `core.positiveMoments` und `core.reviewAskedVersion` stehen (nichts Persönliches) |
| Zugestellte Mitteilungen | **nicht bestanden**: N1 |
| iCloud-Satz | vorhanden; „nur auf diesem iPhone“ steht aber weiter in `filing.storedHere` und im Kamera-Hinweis |
| Schlüsselbund-Zähler, Erinnerung vor Testende | entfällt, kein Zähler für Auslesungen und kein Gratis-Test vorgesehen |

### 4. Neue Mängel
**N1 · mittel · Zugestellte Mitteilungen überleben das Löschen.**
- Ablauf: Eine Erinnerung ist zugestellt und liegt in der Mitteilungszentrale. Papier löschen oder „Alle Daten löschen“. Titel des Papiers und Frist bleiben dort lesbar, auch auf dem Sperrbildschirm. Ebenso nach „Erledigt“.
- Ursache: `SystemReminderCenter.remove` (L/Reminders:25) ruft nur `Reminders.cancel` im Kern, und der entfernt nur Geplantes. `run` (L/Reminders:147) kennt nur geplante Kennungen. `removeDeliveredNotifications` kommt in App und Kern nicht vor. Kein Fehler des Umbaus.
- Lösung: In der App zugestellte Kennungen mit `akte.` abfragen und entfernen, wenn das Papier weg oder die Frist erledigt ist; bei „Alle Daten löschen“ alle.
- Test: `FakeCenter` um zugestellte Kennungen erweitern. Nach `eraseEverything`, nach dem Löschen eines Papiers und nach „Erledigt“ darf die zugehörige nicht mehr da sein, eine fremde bleibt.

**N2 · klein · Unterbrochene Texterkennung läuft nach „Erneut versuchen“ nicht weiter.**
- Ablauf: Verzeichnis beim Start unlesbar, danach „Erneut versuchen“ oder Rückkehr in die App. Papiere ohne Text bleiben bis zum nächsten App-Start ohne Text und Frist.
- Ursache: `store.load()` ohne `recognizePending()` (V/ArchiveView:92, V/RootView:155, HausakteApp:180); nur Start und Neuaufbau rufen es auf.
- Lösung: nach jedem gelungenen Nachladen `recognizePending()` starten. Test: Verzeichnis unlesbar, wiederherstellen, nachladen; `needsText` ist danach falsch.

**N3 · klein · Früh abgelegt: Die Person fehlt.**
- Ablauf: Papier mit dem Namen einer Person ablegen, bevor die Erkennung fertig ist. Titel, Art, Mappe und Frist werden nachgetragen, die Person bleibt „Ganzer Haushalt“.
- Ursache: `applyText` (L/Scanning:299–316) setzt keine Person; nur die Ablegen-Seite tut es (V/FilingView:422).
- Lösung: Person als offenes Feld führen und nachtragen, wenn sie nicht selbst gewählt wurde. Test: wie T:726, mit Person im Text.

**N4 · klein · Hilfeseite nennt einen Knopf, den es nicht gibt.**
- `docs/hausakte/support.html` sagt: auf „Bitte eintragen“ tippen (Englisch „Please enter“). Der Knopf heißt „Frist eintragen“ / „Add a deadline“ (V/DocumentView:353).
- Lösung: Text angleichen. Test: beide Knopfnamen kommen in der Hilfeseite vor.

**Am Gerät ansehen (nicht belegt):** Tipp auf eine Erinnerung, während Ablegen-Seite oder Bezahlseite offen ist. Aus dem Quelltext bleibt offen, ob das Papier danach erscheint (V/RootView:94–110).

### 5. Übersetzbarkeit und Tests
- Kein sicherer Übersetzungsfehler gefunden. Geprüft durch Lesen, vor allem `PaperFeature.swift`, `QuoteLocator.swift` und die Änderungen seit ba98d49b7. Swift lief hier nicht.
- Texte: 376 Schlüssel in jeder der 8 Sprachen, gleiche Platzhalter, kein benutzter Schlüssel fehlt; `scripts/check_strings.py` meldet „Übersetzungen OK“.
- Tests durchgelesen: keine Stelle gefunden, die erkennbar nicht mehr zum Code passt. Die neue Aufteilung der Notfallmappe (T:1702) nachgerechnet: alle 48 Fälle stimmen.
- Die Tests, die mit echter Texterkennung oder an Bildpunkten messen (T:913, T:1521, T:1682, T:1760, T:1799), lassen sich nur im Lauf beurteilen.

### 6. Nicht prüfbar
- Kamera, echte Scans, Face ID, zugestellte Mitteilungen, Käufe mit echten Preisen, Tempo bei vielen Seiten.
- Neue Bildschirmfotos dieses Standes lagen nicht vor. Übersetzungen nur in Stichproben gelesen.

## 27.12., Funktion nach N1–N4

Code 8e3f61054 (claude/scanner-leitbild). Nur Funktion, keine Noten. Verglichen mit 2eff39bad (letzter Abschnitt).
Pfade wie oben: V, L, M, T; dazu `docs/hausakte`.

**Urteil: noch nicht bestanden.** N1 bis N4 sind behoben. Neu gefunden: ein mittlerer Mangel (N5, schon vor diesem Umbau da) und fünf kleine (N6 bis N10). Kein schwerer.

**Beleglage:** CI 52141410784 auf 22b3a5b12 selbst gelesen: „Executed 130 tests, with 0 failures“, „TEST SUCCEEDED“. `Apps/Hausakte` und `Packages` sind dort Datei für Datei gleich mit 8e3f61054 (gleiche Git-Kennungen); der Prüfzweig ändert nur zwei Abläufe und die App-Liste. Das Protokoll ist gekürzt: Die 13 neuen Tests stehen nicht einzeln darin, nur in der Summe (117 + 13 = 130). Kern-Tests liefen in diesem Lauf nicht; der Kern ist seit 2eff39bad unverändert.

### 1. Offene Punkte
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Zugestellte Mitteilungen | **bestanden** (mit Attrappe) | L/Reminders:126, 194, 205–210; L/ArchiveExport:110. T:1952 Löschen, T:1959 „Erledigt“, T:1967 mehrere, T:1976 geändert, T:2015 „Alle Daten löschen“, fremde bleiben. Gegenprobe T:1995: Was noch stimmt, bleibt |
| N2 Texterkennung nach „Erneut versuchen“ | **bestanden** | `reload()` L/Scanning:296, benutzt in V/ArchiveView:92, V/RootView:155, HausakteApp:180; T:2074, T:2095 |
| N3 Person bei früher Ablage | **bestanden** | M/Models:303, M/DocStore:222, L/Scanning:327; T:2110 mit vier Fällen |
| N4 Hilfeseite | **bestanden** | `support.html:6, 8`; T:2142 vergleicht beide Knopfnamen in Deutsch und Englisch |
| „Erledigt“ bei der nächsten Frist | **bestanden**, siehe N6 | V/DeadlinesView:64; T:2172 liest den Knopf am gezeichneten Bild |
| „Nur auf diesem iPhone“ | **bestanden** in der App | 8 Sprachen und Kamera-Hinweis; T:2154 |
| Löschen: Test über alle Schlüssel | **teilweise** | T:2015 prüft die Schlüssel der App. `core.positiveMoments` und `core.reviewAskedVersion` bleiben stehen (Kern, nichts Persönliches) |
| Titelbausteine, Filter nach Art, „Zuletzt abgelegt“ | weiter weg | unverändert; vertretbar, wenn gewollt |
| Name, Anschrift, E-Mail | **offen, braucht den Inhaber** | `privacy.html:5`, `support.html:3` |

### 2. Schwerpunkte
| Frage | Ergebnis | Beleg |
|---|---|---|
| Papier geht beim Ablegen nicht verloren | bestanden | erst PDF, dann Verzeichnis; scheitert eins, bleiben die Seiten offen (M/DocStore:192, V/FilingView `file`); T:717 |
| Seiten bei Abbruch oder App-Ende | **nicht bestanden** | N5 |
| Verzeichnis beschädigt | bestanden | T:621, T:648; „Neu aufbauen“ nennt die Verluste vorher |
| Löschen | bestanden, ohne Rückgängig | Rückfrage „Papier und PDF … löschen?“ (V/DocumentView:48); scheitert das Sichern, bleibt die PDF (M/DocStore:229). Ein Rückgängig gibt es nur für „Erledigt“ |
| Zusammenführen, Seiten umordnen | entfällt | gibt es in der App nicht und wird nicht versprochen |
| PDF: alle Seiten, Reihenfolge, Ausrichtung | im Quelltext richtig | L/Scanning:137, V/RootView:468, L/EmergencyBinder:106; Seitenzahl T:359. Reihenfolge und Drehung prüft kein Test. Für Fotos siehe N8 |
| Texterkennung und Suche | bestanden | T:726, T:1563, T:1864, T:2074 |
| Fristen und Datum | bestanden, Lücke N9 | T:1014 (Kalendertag in jeder Zeitzone). Zusätzlich hier mit Swift unter Linux gerechnet: 22 Zeilen aus 8 Sprachen in drei Zeitzonen. Kein falsches Datum, vier nicht erkannt |
| Teilen gibt das gewählte Papier weiter | bestanden, Name siehe N7 | V/DocumentView:82, 166 nehmen die PDF genau dieses Papiers; Notfallmappe und ZIP scheitern laut, wenn eine PDF fehlt (T:699, T:788) |
| Was das iPhone verlässt | bestanden | kein Netzaufruf in der App; `sheet.out.1–3`, `sheet.backup.1` und `privacy.html` nennen Teilen, ZIP, Käufe und Backup |
| 8 Sprachen | bestanden | je 376 Schlüssel, `check_strings.py` meldet „Übersetzungen OK“ |
| C617.1 | **steht drin** | `Apps/Hausakte/Resources/PrivacyInfo.xcprivacy`, dazu CA92.1 |
| Tests abgeschwächt oder entfernt | nein | nur die Attrappe der Mitteilungen wurde erweitert; alle 117 alten Tests sind da, 13 neue |

### 3. Neue Mängel
**N5 · mittel · Nach einem Abbruch kann ein Papier mit fehlenden Seiten erscheinen, ohne Hinweis.**
- Ablauf: Viele Seiten scannen. Während die Seiten gesichert werden, endet die App (Speicher knapp, beendet) oder das iPhone ist voll. Beim nächsten Start öffnet sich „Ablegen“ mit nur einem Teil der Seiten. Wer ablegt, hat ein unvollständiges Papier; die Zwischenablage wird danach gelöscht.
- Ursache: `ScanInbox.save` schreibt Seite für Seite, Fehler werden verschluckt (L/Scanning:252–268). `load` nimmt, was da ist, und lässt auch unlesbare Seiten still weg (L/Scanning:270–276). Die erwartete Seitenzahl steht nirgends. Nachbau der Dateilogik: 20 gescannt, Abbruch nach 7, geladen 7. Am Gerät nicht nachgestellt.
- Beim Einlesen von Fotos gilt schon die richtige Regel: „Lieber sagen, dass etwas fehlt“ (V/RootView:289).
- Lösung: Seitenzahl zuerst mitschreiben. Fehlen beim Laden Seiten, das deutlich sagen („7 von 20 Seiten gerettet“) und „Neu scannen“ anbieten.
- Test: drei Seiten sichern, die dritte Datei entfernen, laden: Ergebnis meldet 2 von 3. Dasselbe mit einer kaputten Datei. Vollständig gesichert: kein Hinweis.

**N6 · klein · Doppeltipp auf „Erledigt“ kann zwei Fristen abhaken.**
- Ablauf: „Erledigt“ bei der nächsten Frist schnell zweimal tippen. Nach dem ersten Tipp steht an derselben Stelle sofort die folgende Frist mit demselben Knopf; der zweite Tipp hakt sie auch ab. Ihre Erinnerung entfällt. Zu sehen ist das nur unter dem zugeklappten „Erledigt“.
- Ursache: V/DeadlinesView:49–71, keine Sperre und keine eigene Kennung je Papier. Neu durch den sichtbaren Knopf. Aus dem Quelltext geschlossen, nicht am Gerät gesehen.
- Lösung: Block mit `.id(doc.id)` versehen, Knopf nach dem Abhaken kurz sperren, am besten „Zurückholen“ einige Sekunden daneben zeigen.
- Test: zwei Fristen, zweimal sofort nacheinander auslösen; nur die erste ist erledigt.

**N7 · klein · Geteilte PDF hat einen unlesbaren Dateinamen.**
- Ablauf: Papier öffnen, „Als PDF teilen“. Weitergegeben wird die gespeicherte Datei selbst, und die heißt wie die interne Kennung (`<Kennung>.pdf`), nicht „Reisepass Jana.pdf“. Der Titel steht nur in der Vorschau.
- Ursache: V/DocumentView:82, 166 mit M/Models:327. ZIP und Notfallmappe haben lesbare Namen. Kein Fehler des Umbaus.
- Lösung: beim Teilen einen Namen aus `ArchiveExport.clean(titel)` mitgeben. Kopien danach entfernen, wie bei der Notfallmappe. Test: Dateiname und Inhalt der geteilten Datei.

**N8 · klein · Reihenfolge gewählter Fotos ist nicht zu sehen.**
- Ablauf: Bis zu 10 Fotos werden zu einem Papier. Die Auswahl zeigt keine Nummern, die Ablegen-Seite nur die erste Seite. Eine falsche Reihenfolge fällt erst nach dem Ablegen auf und lässt sich in der App nicht ändern.
- Ursache: V/RootView:93 ohne geordnete Auswahl. Ob iOS dabei je anders sortiert, ist hier nicht belegt.
- Lösung: `selectionBehavior: .ordered`, dann nummeriert iOS die Fotos. Test: drei unterscheidbare Seiten, eine davon gedreht, als PDF; Reihenfolge und Ausrichtung am Text prüfen.

**N9 · klein · Einige übliche Schreibweisen des Datums werden nicht erkannt.**
- Mit Swift nachgerechnet, Ergebnis jeweils „keine Frist“: „Valable jusqu'au 1er mars 2039“, „Valid until 1st March 2039“, „Valido fino al 1° marzo 2039“, „Date of expiry 03 MAR/MARS 2039“ (zweisprachiger Ausweis). Es entsteht nie ein falsches Datum.
- Ursache: L/DeadlineFinder, `writtenDMY` erlaubt nach dem Tag nur einen Punkt und nur einen Monatsnamen.
- Lösung: „er“, „st/nd/rd/th“, „°/º“ und einen zweiten Monatsnamen nach „/“ zulassen. Test: diese vier Zeilen.

**N10 · klein · PDF ohne Eintrag bleibt unsichtbar liegen.**
- Ablauf: Endet die App genau zwischen dem Schreiben der PDF und dem Verzeichnis, oder scheitert beim Löschen das Entfernen der Datei, bleibt eine PDF ohne Eintrag zurück. Niemand sieht sie; nur „Alle Daten löschen“ entfernt sie. „Neu aufbauen“ überspringt unlesbare PDFs ebenso still.
- Ursache: M/DocStore:198–208, 232, 339.
- Lösung: Beim Start vergleichen; Dateien ohne Eintrag wieder zum Ablegen anbieten oder, wenn das Papier gelöscht wurde, entfernen. Test: PDF ohne Eintrag in den Ordner legen, laden.

### 4. Am Gerät ansehen (nicht belegt)
- Tipp auf eine Erinnerung, während Ablegen-Seite oder Bezahlseite offen ist (weiter offen).
- iPhone-Speicher voll und Änderung bei offenem Papier: Der Hinweis hängt an der Hauptseite (V/RootView `Notices`). Erscheint er über dem offenen Blatt oder erst danach?

### 5. Wartet auf Fotos (Lauf 52141418928, beim Schreiben noch in der Warteschlange)
- Knopf „Erledigt“ unter der nächsten Frist: Platz, große Schrift, lange Wörter (Niederländisch, Polnisch), dunkel.
- Alle übrigen Seiten dieses Standes, auch die Bilder in Englisch, Französisch und Polnisch.

### 6. Nicht prüfbar
- Kamera, echte Scans, Face ID, Käufe mit echten Preisen, Tempo und Speicher bei vielen Seiten.
- Ob iOS zugestellte Mitteilungen wirklich vom Sperrbildschirm nimmt: Alle Tests zu N1 laufen mit einer Attrappe.
- Ob Datenschutz- und Hilfeseite im Netz schon diesen Stand zeigen (von hier nicht erreichbar).

## 27.12., Funktion nach N5–N10

Code 3030cfbff (claude/scanner-leitbild). Nur Funktion, keine Noten. Verglichen mit 8e3f61054 (letzter Abschnitt).
Pfade wie oben: V, L, M, T.

**Urteil: bestanden unter Vorbehalt eines grünen Laufs.** N5 bis N10 sind behoben. Sieben neue kleine Mängel (N11 bis N17), kein schwerer, kein mittlerer. N11 und N12 zuerst: Dort fehlt noch ein Hinweis auf verlorene Seiten.

**Beleglage:** Für 3030cfbff gibt es keinen Mac-Lauf; ob die App baut und die Tests dort grün sind, ist offen. Ein Bericht des Bauers lag nicht vor. Geprüft am Quelltext und mit Swift unter Linux: `ScanInbox`, `Recovery`, `DocStore`, `PaperShare` und `DeadlineFinder` im Original übersetzt; Bild, PDF und Dateischutz sind Attrappen. Alle Swift-Dateien der App lassen sich fehlerfrei einlesen (nur Schreibweise, nicht die Typen).

### 1. Offene Punkte
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N5 Unterbrochenes Sichern | **bestanden**, Rest siehe N11, N12 | L/Scanning:276–326, V/FilingView:138–145, 189. Nachgestellt: Abbruch nach jeder von 20 Seiten. Von 1 bis 19 stimmen Seiten, Reihenfolge und Hinweis, auch beim zweiten Start; bei 20 kein Hinweis. T:2241–2336 |
| N6 Doppeltipp | **bestanden** | V/DeadlinesView:72, 355–361; T:2450. Der zweite Tipp innerhalb von 0,8 Sekunden zählt nicht |
| N7 Dateiname | **bestanden** | L/ArchiveExport:32–40, 98, V/DocumentView:97; T:2468. 15 Titel nachgerechnet (leer, nur Punkte, Schrägstriche, Zeilenumbruch, 300 Umlaute, 90 Emojis, Umkehrzeichen): immer ein gültiger Name unter 255 Bytes. Gleiche Namen: einzeln geteilt wird immer nur eine Datei, in der ZIP wird nummeriert |
| N8 Reihenfolge der Fotos | **bestanden**, Bedienungshilfen siehe N15 | V/RootView:104, 342, V/PageOrderView; T:2492, T:2501, T:2525 |
| N9 Datumsformen | **bestanden** | L/DeadlineFinder:596–662; T:2561–2582. 13.212 Zeilen in 8 Sprachen gerechnet, alte gegen neue Fassung: kein falsches Datum, nichts Erkanntes ging verloren, alle vier gemeldeten Zeilen erkannt. Rest siehe N17 |
| N10 PDF ohne Eintrag | **bestanden**, Absicherung siehe N14 | M/DocStore:203–214, 240–267, 345, L/Scanning:377; T:2361–2435 |

### 2. Schwerpunkte
| Frage | Ergebnis | Beleg |
|---|---|---|
| Abbruch vor und nach dem Gültigmachen | bestanden | alle Seiten geschrieben, noch nicht umbenannt: vollständig, kein Hinweis (T:2268, nachgestellt) |
| Speicher voll | bestanden, außer N11 | Die übrigen Seiten werden weiter gesichert, die Lücke wird gesagt (T:2277) |
| Neustart mit gesperrtem Gerät | bestanden | Ist das Verzeichnis nicht lesbar, wird nichts angeboten und nichts gelöscht; nach dem Entsperren erscheint das Papier (V/RootView:82, 161, nachgestellt). Am Gerät nicht belegt |
| Zwei Scans nacheinander | bestanden | je Papier ein eigener Ordner, geräumt wird nur das abgelegte (T:2325, nachgestellt) |
| Abbruch während der Übernahme alter Seiten | keine Seite verloren | siehe N16 |
| Nichts zeigen, was noch gesichert wird | bestanden | Sichern, Räumen und Lesen laufen nacheinander in einer Reihe (L/Scanning:246, 353) |
| Gelöschtes kommt nicht zurück | bestanden | `trashed` (M/DocStore:242, 251, 345); theoretische Lücke N14 |
| Daten früherer Fassungen | bestanden | Verzeichnis ohne `trashed` lesbar (nachgestellt), alte Seiten und alte PDF werden übernommen (T:2312) |
| Verlorene Funktionen | keine gefunden | Teilen jetzt über das gewohnte Teilen-Blatt mit einer Kopie; sie wird danach und beim Start entfernt |
| 8 Sprachen | bestanden | je 387 Schlüssel, `check_strings.py` meldet „Übersetzungen OK“ |
| Tests abgeschwächt oder entfernt | nein | alle 130 alten sind da, 21 neue. Zwei alte an die neue Zwischenablage angepasst (T:687, T:776), gleich streng |
| Scheitern die neuen Tests ohne die Änderung? | ja, soweit prüfbar | 17 der 21 unter Linux mit Attrappen ausgeführt: alle grün. Elf Änderungen einzeln zurückgenommen: Jedes Mal wurde mindestens ein passender Test rot |

Ohne Test bleibt der Ablauf in `RootView`: „Neu scannen“, alte Seiten räumen, wartende Papiere nacheinander zeigen. Auch die geordnete Auswahl der Fotos selbst prüft kein Test; T:2492 prüft nur das Umstellen einer Liste.

### 3. Neue Mängel
**N11 · klein · Ist keine einzige Seite gesichert, sagt die App nichts.**
- Ablauf: iPhone voll, 20 Seiten scannen, „Ablegen“ offen lassen oder Platz schaffen gehen; iOS beendet die App. Beim nächsten Start kommt weder das Papier noch ein Hinweis. Klein, weil das Papier nie als abgelegt galt. Dasselbe bei einem Abbruch vor der ersten Seite und wenn die einzige Seite kaputt ist.
- Ursache: `secure` übergeht das Ergebnis von `save` (V/RootView:368); leere Ordner werden still entfernt, Ordner ohne lesbares Bild bleiben unsichtbar liegen (L/Scanning:319, 322).
- Lösung: Scheitert das Sichern, sofort auf „Ablegen“ sagen („Noch nicht gesichert, bitte jetzt ablegen“). Beim Start auch „0 von 20 Seiten gerettet“ melden; dafür die Seitenzahl vor der ersten Seite schreiben.
- Test: Sichern scheitert ab Seite 1, neu laden: ein Hinweis mit 0 von 20. T:2241 hält heute das Gegenteil fest („ohne Seite kein Papier“).

**N12 · klein · Nach „Mit diesen Seiten weiter“ kann der Hinweis auf fehlende Seiten verschwinden.**
- Ablauf: 7 von 20 Seiten gerettet, „Mit diesen Seiten weiter“, „Ablegen“. Endet die App zwischen PDF und Verzeichnis, erscheint das Papier beim nächsten Start ohne Hinweis. Nachgestellt.
- Ursache: Die PDF geht vor und gilt „immer als vollständig“ (L/Scanning:375–381); hier hat sie nur 7 Seiten.
- Lösung: Liegt unter derselben Kennung eine Lücke und hat die PDF gleich viele Seiten wie der gerettete Rest, den Hinweis mitgeben.
- Test: 7 von 20 sichern, PDF mit 7 Seiten ohne Eintrag; `Recovery.next` nennt 7 von 20. Gegenprobe mit 20 Seiten: kein Hinweis.

**N13 · klein · Wartende Seiten erscheinen doppelt oder erst später.**
- Doppelt: „Neu scannen“ bei vollem Speicher. Das Sichern der neuen Seiten scheitert, abgelegt wird trotzdem; danach erscheint der alte Rest (7 von 20) wieder zum Ablegen. Nachgestellt.
- Später: „Neu scannen“ führt zur Bezahlseite (Gratis-Grenze) oder über „Fotos auswählen“ in eine abgebrochene Auswahl. Danach ist das wartende Papier nicht zu sehen, meist bis zum nächsten Start. Es geht nichts verloren. Aus dem Quelltext geschlossen.
- Ursache: `replacing` wird schon beim Sichern vergessen (V/RootView:364–370). `offerPending` läuft nicht nach dem Schließen von Bezahlseite, Fotoauswahl und Dateiauswahl.
- Lösung: die alte Kennung bis zum Ablegen merken und dann räumen; `offerPending` auch nach diesen drei Fenstern aufrufen.
- Test: Lücke, neues Sichern scheitert, neues Papier ablegen: Es wartet nichts mehr.

**N14 · klein · Absicherung fehlt: Kommt ein gelöschtes Papier aus der Zwischenablage zurück, löscht der nächste Start seine PDF.**
- Ablauf: App endet direkt nach dem Ablegen, bevor die Zwischenablage geräumt ist; das Papier wird gelöscht, bevor das Räumen nachgeholt wurde. Es erscheint wieder zum Ablegen. Wer es ablegt, verliert beim nächsten Start die PDF, der Eintrag bleibt. In der Dateilogik nachgestellt. In der App kaum erreichbar, weil der Start sonst sofort räumt; die Folge wäre aber schwer.
- Ursache: `Recovery.next` fragt nur nach vorhandenen Papieren (L/Scanning:383). `add` nimmt die Kennung nicht aus `trashed`, `load` löscht ohne Blick auf die Einträge (M/DocStore:208, 345).
- Lösung: beim Löschen auch die Zwischenablage dieser Kennung räumen; in `add` die Kennung aus `trashed` nehmen; in `load` nie die PDF eines vorhandenen Eintrags löschen.
- Test: ablegen, löschen, mit derselben Kennung wieder ablegen, neu laden: Die PDF ist da.

**N15 · klein · Reihenfolge der Fotos nur durch Ziehen, für VoiceOver sind die Seiten nicht zu unterscheiden.**
- Ursache: Vorgelesen wird nur „Seite 1“, „Seite 2“, das Bild ist ausgeblendet (V/PageOrderView:86, 104). Eigene Aktionen „Nach oben“ und „Nach unten“ gibt es nicht. Ob der Griff von iOS mit VoiceOver, Sprach- und Schaltersteuerung reicht, ist nur am Gerät zu sehen.
- Dazu: Mehrere Fotos werden erst nach „Weiter“ gesichert (V/RootView:343). Endet die App vorher, ist die Auswahl weg; die Fotos selbst bleiben in der Mediathek.
- Lösung: zwei Aktionen je Zeile, erste erkannte Textzeile als Beschreibung; Fotos schon vor dieser Seite sichern.
- Test: Aktion „Nach oben“ auf Seite 3 ergibt 1, 3, 2.

**N16 · klein · Übernahme alter Seiten: Text und Abbruch.**
- Der Hinweis zu Seiten aus der vorigen Fassung heißt „Vielleicht fehlen Seiten“, darunter steht aber „der Rest ist verloren“ (`inbox.gap.body`). Das ist oft falsch: Auch vollständige alte Seiten bekommen diesen Text. Betrifft nur die erste Öffnung nach der Aktualisierung.
- Bricht die Übernahme mittendrin ab, wird aus einem Papier zwei (nachgestellt nach 1 und 2 von 3 Seiten). Keine Seite fehlt, beide tragen den Hinweis.
- Ebenso sagt der Text „verloren“, wenn eine Seite nur gerade nicht lesbar ist, etwa weil das iPhone beim Laden sperrt (L/Scanning:329–332 trennt das nicht). Beim Ablegen würde sie dann gelöscht.
- Lösung: eigener Text ohne „verloren“ für unbekannte Gesamtzahl; einen angefangenen Übernahme-Ordner weiterbenutzen; bei Lesefehlern später noch einmal laden.
- Test: Übernahme nach einer Seite abbrechen, laden: ein Papier mit allen Seiten.

**N17 · klein · Weitere übliche Datumsformen bleiben unerkannt.**
- Jeweils „keine Frist“, nie ein falsches Datum: „1 March, 2039“ und „1st March, 2039“, „March the 1st, 2039“, „1 de marzo del 2039“, „1.März 2039“ ohne Leerzeichen, drei Monatsnamen („03 MAR/MARS/MRZ 2039“) und zweistellige Jahre auf zweisprachigen Ausweisen („03 MAR/MARS 39“). Alle waren schon vorher unerkannt.
- Lösung: Komma, „del“ und fehlendes Leerzeichen zulassen; zweistelliges Jahr nur bei zwei gleichen Monatsnamen. Test: diese Zeilen.

### 4. Am Gerät ansehen (nicht belegt)
- „Neu scannen“ aus dem Hinweis heraus: Schließt sich „Ablegen“ und öffnet sich danach die Kamera?
- Nach „Neu aufbauen“ mit defekten PDFs: Der Hinweis und ein wartendes Papier könnten gleichzeitig aufgehen (V/RootView:82, 450).
- Weiter offen aus dem letzten Abschnitt: Tipp auf eine Erinnerung bei offener Ablegen-Seite; Hinweis „Speicher voll“ über dem offenen Papier.

### 5. Wartet auf Fotos (für diesen Stand gibt es noch keine)
- 54 und 57 Reihenfolge, normal und größte Schrift: Griff, Nummern, Knopf „Weiter“.
- 55 und 56 fehlende Seiten: Hinweisfenster und stehender Hinweis über dem Papier.
- Neue Texte in langen Sprachen: Für diese Seiten sind nur deutsche Fotos bestellt.

### 6. Nicht prüfbar
- Bau und Tests auf dem Mac (kein Lauf), Teilen-Blatt, Kamera, echter Dateischutz bei gesperrtem Gerät, Speicher und Tempo bei zehn großen Fotos.
- Vier der 21 neuen Tests (Hinweistext in allen Sprachen, Umstellen, gezeichnete Reihenfolge, Drehung in der PDF): brauchen iOS.
- Name, Anschrift, E-Mail auf den Hilfeseiten: weiter offen, braucht den Inhaber.

## 27.12., Funktion nach N11–N17

Code 63448501a (claude/scanner-leitbild). Nur Funktion, keine Noten. Verglichen mit 3030cfbff (letzter Abschnitt). Bericht des Bauers: `ergebnis/Hausakte-3.md`.
Pfade wie oben: V, L, M, T.

**Urteil: bestanden am Quelltext, gilt erst mit grünem Prüflauf samt Kauf-Test.** N11 bis N17 sind behoben, auch die späte Korrektur an `acceptRest`. Fünf neue kleine Punkte (R1 bis R5), kein schwerer, kein mittlerer.

**Beleglage:** Zu diesem Stand gibt es keinen abgeschlossenen GitHub-Lauf. CI 52180959581 ist abgebrochen, der Fotolauf 52183203956 wartet; beide laufen auf fe87b838d, dort sind nur Ablauf-Dateien anders. Laut Bauer liefen auf dem Mac 166 Tests ohne Fehler, der Kauf-Test war ausgelassen; das habe ich nicht gesehen. Selbst geprüft unter Linux mit `ScanInbox`, `Intake`, `Recovery`, `DocStore` und `DeadlineFinder` im Original; Bild, PDF und Dateischutz sind Attrappen.

### 1. Offene Punkte
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N11 Keine Seite gesichert | **bestanden** | L/Scanning:294, 355; V/FilingView:124; V/RootView `LostNotice`. Abbruch nach 0 bis 20 von 20 Seiten: jedes Mal ein Papier mit der richtigen Zahl, auch beim zweiten Start; bei 20 kein Hinweis. T:2241, T:2590, T:2606, T:2620 |
| N12 Hinweis nach „Mit diesen Seiten weiter“ | **bestanden** | L/Scanning:367, 511; V/FilingView:492; siehe Abschnitt 2. T:2635 mit Gegenprobe, T:2358 |
| N13 Doppelt oder zu spät | **bestanden**, Reste R3 und Abschnitt 5 | L/Scanning:483; V/RootView:94–102, 165, 179. T:2657, T:2674 |
| N14 PDF nach Löschen und neuem Ablegen | **bestanden** | M/DocStore:210, 257, 359; T:2693, T:2710 |
| N15 Reihenfolge ohne Ziehen | **bestanden** | V/PageOrderView:54–76, 117–120; T:2721, T:2735. Rest R1. VoiceOver nur am Gerät |
| N16 Alte Seiten, gesperrtes iPhone | **bestanden** | L/Scanning:378, 399. Übernahme nach 0, 1, 2 und 3 Seiten abgebrochen: immer ein Papier mit allen Seiten in der richtigen Folge. T:2754, T:2773 |
| N17 Datumsformen | **bestanden**, Reste R2, R4 | L/DeadlineFinder:612–617, 664; T:2790, T:2579 |

### 2. Schwerpunkte
| Frage | Ergebnis | Beleg |
|---|---|---|
| App-Ende zwischen Vermerk, PDF und Verzeichnis | bestanden | Vier Fälle (7 von 20, 19 von 20, 3 von 3, 1 von 1), Ende nach jedem Schritt: vor und nach dem Vermerk, leeres Verzeichnis, PDF, Verzeichnis, Räumen Datei für Datei. Beim Rest bleibt der Hinweis mit den richtigen Zahlen, bei vollständigen Papieren kommt keiner. Danach steht genau ein Papier in der Akte und nichts wartet mehr |
| Ganze PDF, Zwischenablage unvollständig | bestanden | 20 Seiten als PDF, nur 7 gesichert: kein Hinweis |
| Geänderte Erwartung in `testStopAfterEveryPageIsReported` | **richtig, nicht abgeschwächt** | Früher „ohne Seite kein Papier“; das war der Mangel N11. Der Fall 0 von 5 läuft jetzt durch dieselben Prüfungen wie die übrigen |
| Papier verloren oder doppelt abgelegt | nein, außer R1 und R3 | nachgestellt |
| Reihenfolge der Seiten | bestanden | 1 bis 20, umgestellt, alter Bestand |
| Datum und Frist in 8 Sprachen | bestanden | 13.212 Zeilen, alte gegen neue Fassung: alle richtig, nichts Erkanntes verloren. Neu richtig unter anderem „1.März“, „1st March, 2039“, „March the 1st“, „del 2039“, zweistellige Jahre auf zweisprachigen Ausweisen |
| Tests entfernt oder abgeschwächt | nein | 151 alte alle da, 15 neue |
| Scheitern die neuen Tests ohne die Änderung? | ja, soweit prüfbar | 29 Tests zu Abbruch, Fristen und Ablage unter Linux grün. 13 Änderungen einzeln zurückgenommen: jedes Mal wurde ein passender Test rot. Auch die erste Fassung von N12 fällt auf (T:2358) |
| 8 Sprachen, Datenschutz-Datei, Übertragung | bestanden | je 392 Schlüssel, „Übersetzungen OK“; C617.1 steht drin; keine neue Übertragung |
| Verlorene Funktionen | keine gefunden | |

### 3. Neue Mängel
**R1 · klein · App-Ende beim Umstellen: falsche Lücke, und die fehlenden Seiten gehen beim Ablegen verloren.**
- Ablauf: mehrere Fotos wählen, Reihenfolge ändern, „Weiter“. Endet die App in dem kurzen Augenblick, in dem die alte Fassung gelöscht wird, meldet der nächste Start „2 von 3 Seiten gerettet, der Rest ist verloren“. Die neue Fassung liegt vollständig daneben, wird aber nicht angeboten. Wer mit den Seiten weitermacht und ablegt, löscht sie mit. Nachgestellt nach 1 und 2 von 3 gelöschten Seiten; sind alle gelöscht, kommt beim ersten Start gar nichts, beim zweiten das ganze Papier.
- Sehr selten (Bruchteil einer Sekunde), die Fotos selbst bleiben in der Mediathek.
- Ursache: Der alte Ordner wird Datei für Datei gelöscht, bevor der neue seinen Namen bekommt (L/Scanning:318–321); ein Ordner ohne `.teil` geht immer vor (L/Scanning:342). Ebenso kann ein gerade verworfenes Papier nach einem Abbruch beim Räumen mit Lücke wiederkommen (L/Scanning:420, schon vorher so).
- Lösung: alten Ordner in einem Schritt umbenennen (z. B. `.weg`), den neuen gültig machen, dann erst löschen; `.weg` beim Laden nur aufräumen. Beim Verwerfen genauso.
- Test: ganze neue Fassung als `.3.teil`, im alten Ordner fehlt eine Seite, laden: 3 Seiten in neuer Reihenfolge, kein Hinweis.

**R2 · klein · Ein Geburtsdatum mit zweistelligem Jahr kann als Ablaufdatum gelten.**
- Ablauf: Kanadischer Pass („01 AUG/AOÛT 45“). Liest die Erkennung „Date of birth“ und „Date of expiry“ direkt untereinander und erst danach die Daten, wird das Geburtsdatum zur Frist 01.08.2045. Betrifft Geburtsjahre 1927 bis 1956. Bei der üblichen Zeilenfolge kommt das richtige Datum. Das Datum steht vor dem Ablegen groß auf der Seite.
- Bei „01.08.45“ war das schon vorher so. Neu ist es für zweisprachige Monate, die bisher nie ein Datum ergaben. Vierstellige Jahre sind nicht betroffen.
- Ursache: L/DeadlineFinder:664 rechnet jedes Jahr bis 30 voraus als 20xx; die Zuordnung sieht nur das nächste Schlüsselwort.
- Lösung: Steht direkt vor dem Schlüsselwort eine Zeile mit „Geburt/birth/naissance“ ohne eigenes Datum, bei zweistelligem Jahr keine Frist nennen.
- Test: diese vier Zeilen („Date of birth“, „Date of expiry“, „01 AUG/AOÛT 45“, „14 JAN/JAN 33“): nie 2045.

**R3 · klein · „Neu scannen“ bei vollem Speicher und App-Ende: dasselbe Papier wartet zweimal.**
- Vor dem Ablegen beendet: Der nächste Start meldet „0 von 20“ für das neue und „7 von 20“ für das alte. Genau zwischen Verzeichnis und Räumen beendet: Das neue Papier ist abgelegt, der alte Rest erscheint trotzdem. Beides nachgestellt. Verloren geht nichts.
- Ursache: Was wodurch ersetzt wird, steht nur im Arbeitsspeicher (L/Scanning `Intake.old`).
- Lösung: die alte Kennung im neuen Ordner oder im Eintrag mitschreiben. Test: neues Papier in der Akte, altes nicht geräumt, neu starten: nichts wartet.

**R4 · klein · Zahl nach einem Komma kann als Jahr gelten.**
- „Kündbar bis 3. März, 2030 Uhr“ wird zum 03.03.2030, „Valable jusqu'au 3 mars, 2040 francs“ zum 03.03.2040. Vorher gab es hier kein Datum. „2000 euros“, „2040 zł“, „2050 CHF“ und „2040 dollars“ geben richtig nichts. Sehr selten.
- Ursache: Die Ausnahmen in L/DeadlineFinder:612 kennen „Uhr“ und „francs“ nicht.
- Lösung: nach dem Komma nur gelten lassen, wenn danach das Zeilenende, ein Satzzeichen oder kein Einheitenwort folgt; „uhr“, „h“, „hrs“, „chf“, „fr“, „franc“ ergänzen. Test: diese zwei Zeilen.

**R5 · klein · Der Aufruf des Vermerks beim Ablegen hat keinen Test.**
- T:2635 setzt den Vermerk selbst. Fällt die Zeile V/FilingView:492 weg, bleiben alle Tests grün und N12 ist wieder da. Ebenso bleibt unbemerkt, wenn der Vermerk nicht geschrieben werden kann (L/Scanning:367): Dann fehlt nach einem Abbruch der Hinweis (nachgestellt).
- Lösung: Vermerk und Ablegen in eine Funktion von `Intake` legen und diese testen.

### 4. Hinweise des Bauers, bestätigt
- Lässt sich nicht einmal ein Ordner anlegen, bleibt beim nächsten Start kein Hinweis. „Noch nicht gesichert“ steht dann nur auf „Ablegen“.
- Endet die App auf „Reihenfolge prüfen“, kommt das Papier in der Reihenfolge der Auswahl zurück, ohne erneut zu fragen.

### 5. Am Gerät ansehen (nicht belegt)
- Bezahlseite nach „Neu scannen“ schließen: Erscheint das wartende Papier? Es wird sofort beim Schließen angefordert (V/RootView:99), bei Foto- und Dateiauswahl erst nach 0,6 Sekunden. Zeigt iOS es während des Schließens nicht an, bliebe es bis zum nächsten Start verborgen. Dafür gibt es keinen Test.
- „0 von 20“, dann „Neu scannen“: Öffnet sich die Kamera?
- iPhone sperren, während gesicherte Seiten geladen werden; Umstellen mit VoiceOver.

### 6. Wartet auf Fotos (Lauf 52183203956, beim Schreiben in der Warteschlange)
- 54 bis 57, neu 58 („Noch nicht gesichert“) und 59 („0 von 20“); 05, 19, 38 (Vorschau, Art der Frist). Ob das Warten auf das Lesen wirkt, zeigt erst dieser Lauf.

### 7. Nicht prüfbar
- Bau und Tests auf dem Mac, Kauf-Test, Kamera, echter Dateischutz.
- Neue Tests, die iOS brauchen: Vorschau in „Fristen“, Art der Frist unter der Mappe, erste Zeile für VoiceOver, Texte in allen Sprachen.
