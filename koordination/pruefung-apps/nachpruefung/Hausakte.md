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
