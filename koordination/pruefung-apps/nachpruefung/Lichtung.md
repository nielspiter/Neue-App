# Nachprüfung Lichtung (FotoSaldo) · Zweig claude/speicher-leitbild

## Lauf 2 · 22.12.2026 · Code 933b70cbf · App-Tests in 51036452343 grün (92 + 3), Kern-Tests ohne Mac abgebrochen · Fotos 51011918367
Nachprüfer: neuer frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 3.** Design kommt mit Einzelkorrekturen kaum voran (Summe 39 → 40): in Lauf 3 Weg wechseln.

| Note | vorher | Lauf 1 | Lauf 2 |
|---|---|---|---|
| leicht/modern | 7 | 8,5 | 8,5 |
| menschlich statt KI | 6 | 8 | 8 |
| eigenständig | 7 | 8 | 7,5 |
| Klarheit | 7 | 7,5 | 8,5 |
| Handwerk | 6 | 7 | 7,5 |

Alle 37 Bilder einzeln angesehen, Noten vor Teil B festgelegt. A = Apps/Lichtung, S = A/Sources. „Nachbau“ = Ablauf-Regeln in Python nachgebaut; er liefert bei allen Beispielen aus ExpirySafetyTests dasselbe wie dort verlangt.
**1. Noten**
- Leicht/modern **8,5**: 3-start hat viel Luft, eine große Zahl, einen Knopf; 4-abgelaufen ist deutlich dichter.
- Menschlich statt KI **8**: Kassenzettel (7-bilanz) und echte Fotos wirken gemacht; 9-ich und 1-fragebogen sind Standardware.
- Eigenständig **7,5**: Der Zettel ist ein echtes Markenzeichen, kommt aber nur nach dem Löschen; Start und Ich ähneln den iOS-Einstellungen.
- Klarheit **8,5**: 3-start und 6-durchgang versteht man sofort; 4-abgelaufen nennt „abgeholt?“ zugleich „sicher vorbei“.
- Handwerk **7,5**: 5-serie-grosse-schrift hat eine leere weiße Fläche und keinen Grund am bleibenden Bild; 9-ich hat andere Ränder; 9g zeigt „GB“ auf Französisch.
**2. Gestaltungsaufgaben**
1. **3-start (Markenzeichen)**: Saldo als Auszug zeigen: Doppellinie (2 × 1,5 pt) unter „2,4 GB“, Zeilenkarte mit 6-pt-Zahnkante wie in 7-bilanz. Abnahme: Start ohne Namen als FotoSaldo erkennbar.
2. **3-start**: Serien, Duplikate und Alte Screenshots haben denselben Punkt (#8DBDF8). Drei Stufen (#4A95F5, #8DBDF8, #B5D3FA), gleich im Balken. Abnahme: jede Zeile im Balken zuordenbar.
3. **4-abgelaufen**: „Im Bild: 23.11. – abgeholt?“ ist vorgewählt und zählt zu „12 sicher vorbei“. Abholcodes nicht vorwählen oder „Abholfrist 23.11. – vorbei“ schreiben. Abnahme: keine Frage in einer blau angehakten Zeile.
4. **5-serie-grosse-schrift**: Rund 75 pt Leere unter „Löschen …“ entfernen, dafür „Schärfstes“ ans große Bild. Abnahme: Grund sichtbar, keine Leerfläche.
5. **9-ich**: Titel sitzt rund 30 pt tiefer und 5 pt weiter links als bei 4 und 5b; „Unbegrenzt löschen“ und „FotoSaldo Voll freischalten“ sind doppelt. Abnahme: gleiche Titelhöhe, ein Abo-Weg im ersten Bild.
6. **9g**: Französisch „6,1 Go“ statt „GB“ (S/Engine/ByteFormat.swift:15). Abnahme: 9g zeigt Go/Mo.
**3. Aufgaben**
| ID | Urteil | Beleg |
| --- | --- | --- |
| G1, G3, G4 | bestanden | 3-start (20 MB + 1,0 + 1,0 + 0,36 = 2,4 GB), 5b, 4-abgelaufen |
| G2 | bestanden | 5-serie-grosse-schrift: zwei Bilder mit Grund sichtbar |
| G5 | halb | Grund gleich; Knopf in 1-fragebogen rund 49 pt, in 2-fotozugriff 54 pt (Kern) |
| G6 | bestanden | 9b, 8-videos |
| P1, Fehler 1 | **halb** | Genannte Sätze geschützt (ExpirySafetyTests), „0 falsch sicher“ erneut widerlegt (4.1); 20 echte Screenshots fehlen |
| P2, Fehler 2 | bestanden | Test der genauen Reihenfolge, 120 Zufallsabläufe, UI-Test (98 s) passed. Rest: 4.3, 4.4 |
| P3 | bestanden | testFirstOfMonthShowsLastMonth; Mitteilung öffnet den Durchgang (nur Quelltext) |
| P4 | bestanden | testUnreadScreenshotIsMarked…, 8d; aber 4.2 |
| P5 | bestanden | UI-Test spielt Video; über 100 MB und iCloud nur am Gerät |
| P6 | bestanden | testSixThousandPhotosAreAllChecked, testMoreThanTwelveCopiesAreFound, testTimeLimitIsReported |
| P7 | nur am Gerät prüfbar | Zeitgrenzen nur künstlich getestet |
| P8 | bestanden | 9d, testMoreThanFreeLimitOffersPart, testUserCancelIsNoError |
| D1–D6 | bestanden | 3-start, 6, 7, 5, 9c, auch 9c-französisch ohne angeschnittene Karte |
| Fehler 3, 4 | bestanden | testKeptInPassIsInNoProposal, testOwnChoiceIsSaved… (mit Neustart) |
| Fehler 5, 6 | bestanden | testCopiesNeedSameContent, testChainOfSimilarShotsIsNotOneSeries; echte Prüfsumme über alle Dateiteile |
| Fehler 7 | bestanden | testNoPrivateInterfaces, eigene Suche ebenfalls leer |
| Fehler 8, 9 | bestanden | testBigNumberIsTheSum…, testEstimatesAreAlwaysMarked; keine Stelle ohne „ca.“ gefunden |
| Fehler 10–12 | bestanden | testParcelShowsDateFromImage; 9b ohne Beispielpreis (Preise nur von Apple, Quelltext) |
| Fehler 13 | halb, **braucht Inhaber** | Speicherliste ergänzt; Name, Anschrift, Support-E-Mail sind Platzhalter; dazu 4.7 |
| Fehler 14 | bestanden | 9a |
| Fehler 15 | halb | Eigene Daten weg (testResetLeavesOnlyTheFreeCounter); Rest 4.6, 4.7 |
| Fehler 16 | bestanden | 9f, 9g, 9h. Mangel im Kern: Abbuchungstag nur in iPhone-Sprache, daher fehlt er in 9f |
| Fehler 17 | bestanden | testLastScanIsRemembered |
**4. Fehler in der App, schwerster zuerst** (iOS fragt immer noch einmal, 30 Tage zurückholbar)
1. **Noch gültige Tickets weiter „sicher“ und vorgewählt** (S/Engine/ExpiryParser.swift, Nachbau, Aufnahme 1.10.2026). Zeitraum: „Conference ticket / Event Oct 18–20, 2026“ gilt nur bis 18.10. Mehrtägig: „Hotel Reservierung / Anreise 18.10.2026 / drei Nächte“ und „Abreise Sonntag“. Weiter gültig: „Einlass 18.10.2026 / gültig 1 Jahr“, „Einlass ab 18.10.2026“, „Deutschlandticket / Beginn 01.10.2026“, „entfällt, Ticket behält Gültigkeit“. Geldwert: „Gutschein 25 € / gültig bis 31.10.2026“. Die Wortlisten fangen nur bekannte Sätze. Lösung: Vorwahl nur bei positiver Regel (z. B. Bordkarte mit genau einem Flugtag), alles andere „zum Prüfen“. Abnahme: diese Sätze als Test, nicht `isSure`.
2. **„Kein Datum erkannt“ stimmt nicht**: „Garantie bis 12.03.2028“, „Arzttermin 12.03.2027“, „Vertrag Laufzeit bis 31.12.2027“ ergeben keinen Befund (evaluate, Zweig `.other`). Über 1 Jahr alt zählen sie zu „können weg“, und „Alle wählen“ nimmt sie mit. Abnahme: Datum in der Zukunft → nie in Alte Screenshots.
3. **Rückgängig nach dem Löschen**: Der Verlauf wird nach „Je ein Bild behalten“ oder „Nur die ersten 112 löschen“ nicht geleert (PassView.swift:194). Der Pfeil holt Gelöschtes als „vorgemerkt“ zurück; der Start zählt es dauerhaft mit, weil sync es nicht mehr kennt. Das eben behaltene letzte Bild ist wieder vorgemerkt; nach neuer Durchsicht fragt nur noch iOS. Abnahme: Test, danach Vormerkungen leer und Bild behalten.
4. **Favorit löschbar**: Im Durchgang vorgemerkt, danach in der Fotos-App zum Favoriten gemacht: DeletionGuard.swift:58–65 prüft Favoriten dort nicht. Abnahme: Test, App fragt oder nimmt ihn vom Stapel.
5. **Durchgang ohne Fotozugriff** sagt „Hier gibt es keine Bilder. Wähle oben einen anderen Monat.“ (RootView ohne Zugriffsprüfung); ebenso während der ersten Durchsicht. Abnahme: Zugriffsseite bzw. Fortschritt, mit Bild.
6. **„Alle Daten löschen“ während einer Durchsicht**: Die alte wird verworfen, eine neue startet nicht (LibraryStore.swift:255, 272). Der Start zeigt „sieht deine Mediathek durch …“, bis man die App verlässt und zurückkommt. Abnahme: Test, neue Durchsicht startet.
7. **Webseiten**: privacy.html sagt, auch der Bewertungs-Merker werde gelöscht; `core.reviewAskedVersion` bleibt. support.html rät „Alle löschen“ in „Zuletzt gelöscht“, die App warnt genau davor.
8. Klein: Blaue 14-pt-Schrift auf Weiß hat 4,2 : 1 (Ziel 4,5). „Wieder vorschlagen“ in Ich hebt alles Behaltene ohne Rückfrage auf.
**5. Nicht geprüft oder nicht belegt**
- „TEST SUCCEEDED“ steht im Protokoll; die 92 Einzeltests sind dort nicht namentlich belegt, Kern-Tests liefen nicht. Punkte 4.3–4.6 folgen aus dem Quelltext, nicht aus einem Lauf.
- Ohne Bild: leerer Zustand, Durchsicht läuft, Fehler beim Löschen, Sprachen außer DE/EN/FR (Übersetzungen vollständig), Neustart nur als Test. Kein Netz ist kaum betroffen.
- Nur am Gerät: iCloud „Speicher optimieren“, Tempo bei großer Mediathek, Serienaufnahmen der iPhone-Kamera und geteilte Mediathek (kommen im Quelltext nicht vor), nicht löschbare Bilder in einer Auswahl.
- Größte fehlende Funktion (eigenes Wissen): Videos verkleinern statt löschen, wie es führende Aufräum-Apps anbieten.
Urteil: Noch nicht freigeben. Die Lösch-Reihenfolgen vom letzten Mal sind behoben, aber gültige Tickets werden weiter als „sicher“ vorgewählt (4.1); danach 4.2 bis 4.6 beheben, und der Inhaber muss die Kontaktdaten eintragen.


## Lauf 1 · 22.12.2026 · Code 5f297bff8 · CI 50960147661 grün (65 + 2 Tests) · Fotos 50960683259
Nachprüfer: frischer Unter-Agent, hat nicht gebaut, kannte weder alte Noten noch Ziel.
**Ergebnis: nicht bestanden → Lauf 2.**

| Note | vorher | Lauf 1 |
|---|---|---|
| leicht/modern | 7 | 8,5 |
| menschlich statt KI | 6 | 8 |
| eigenständig | 7 | 8 |
| Klarheit | 7 | 7,5 |
| Handwerk | 6 | 7 |

Teil A nur aus den Bildern, Noten vor aufgaben.md und Quelltext festgelegt. Pfade: `S/` = code/Apps/Lichtung/Sources, `K/` = code/Packages/PhotoCore/Sources/PhotoCore.

### 1. Noten
- Leicht/modern **8,5**: 3-start ist luftig, eine Zahl, ein Knopf; 4-abgelaufen und 9-ich sind deutlich textlastiger.
- Menschlich statt KI **8**: Der Kassenzettel (7-bilanz) und echte Fotos tragen; 2-fotozugriff und 9-ich sind Karten-Baukasten.
- Eigenständig **8**: Zettel und Balken gibt es im Haus sonst nicht; Blau und Listen (3-start) könnten iOS-Standard sein.
- Klarheit **7,5**: 3-start sagt „9,5 GB können weg“, der Knopf darunter aber „20 MB“; „Durchgang“ und „Serien“ haben fast dasselbe Symbol.
- Handwerk **7**: 5-serie-grosse-schrift zeigt nicht, was gelöscht wird; 9b-grenze halb leer; zwei Knopfformen (1-fragebogen und 9c eckig, sonst Pille).

### 2. Gestaltungsaufgaben (nach Wirkung)
1. **3-start**: Zahl und Knopf passen nicht zusammen. Groß nur „2,4 GB“ (ohne Videos), darunter 15 pt „+ 7,1 GB große Videos zum Auswählen“. Abnahme: Zahl = Summe der Zeilen ohne Videos.
2. **5-serie-grosse-schrift**: Großes Bild bei Bedienhilfen-Schrift 180 statt 260 pt. Abnahme: mindestens zwei der übrigen Bilder samt Grund über der Löschleiste sichtbar.
3. **3-start, 5b-serien**: Durchgang bekommt ein Wisch-Symbol (z. B. `hand.draw`), Serien behält den Stapel. Abnahme: fünf klar verschiedene Symbole.
4. **4-abgelaufen**: Dreizeiliger Hinweis über dem Knopf auf eine Zeile 13 pt kürzen („Danach 30 Tage in ‚Zuletzt gelöscht‘“), Rest hinter Info. Abnahme: „Abholcode Paketshop“ ganz lesbar.
5. **1-fragebogen, 2-fotozugriff, 9c**: Überall derselbe Grund wie auf dem Start und Pillen-Knopf 54 pt; bei 2 den Knopf unten verankern. Abnahme: nebeneinander gleicher Grund und gleiche Knopfform.
6. **9b-grenze, 8-videos**: Blatt auf Inhaltshöhe, bei 0 kein blauer Punkt im Balken; Titel „Große Videos“ 28 pt wie bei Duplikate. Abnahme: keine leere untere Blatthälfte, gleiche Titelgröße.

### 3. Aufgaben
| ID | Urteil | Beleg |
| --- | --- | --- |
| P1 | halb | Genannte Sätze abgedeckt (ExpirySafetyTests). „0 falsche in Sicher weg“ ist widerlegt (Fehler 1); 20 echte Screenshots fehlen, geprüft wurden nur Text und gezeichnete Bilder. |
| P2 | halb | Abnahme echt erfüllt: `testDurchsichtUndLoeschenMitEchtenBildern` passed (291,9 s), „Nichts gelöscht“ erscheint. Das letzte Bild einer Serie geht aber über den Durchgang weiter verloren (Fehler 2). |
| P3 | bestanden | `testFirstOfMonthShowsLastMonth`. Rest: Ein von Hand gewählter Monat bleibt stehen, solange die App läuft (S/Engine/LibraryStore.swift:147); Antippen der Mitteilung öffnet nicht den Durchgang. |
| P4 | bestanden | `testUnreadScreenshotIsMarkedAndNothingIsPreselected`; 8c zeigt 0 gewählt. Kein Bild mit „ungelesen“. |
| P5 | bestanden | UI-Test spielt ein Video ab. Es war ein 3-Sekunden-Clip; über 100 MB und iCloud nur am Gerät. In der Serie fehlt ein Hinweis auf „gedrückt halten“. |
| P6 | halb | Grenze 5000 ist weg, aber kein Test mit 6000. Serien enden bei 1500 (wird gesagt), Duplikate bei 12 je Gruppe (wird nicht gesagt, LibraryScanner.swift:122). |
| P7 | nur am Gerät prüfbar | TimedImageTests prüfen die Zeitgrenze künstlich, nicht „Speicher optimieren“. |
| P8 | bestanden | `testUserCancelIsNoError`, `testRealErrorIsReported`, `testMoreThanFreeLimitOffersPart`, `testReasonsAreOnlyClaimedWhenTrue`. Kein Bild vom Teil-Löschen. |
| D1, D2 | bestanden | 3-start, auch dunkel und englisch. |
| D3 | bestanden | 6-durchgang, 6b. |
| D4 | bestanden | 7-bilanz; „Gelöscht“ statt „Frei“ laut Vorgabe. |
| D5 | bestanden | 5-serie. |
| D6 | halb | Deutsch sauber; in 9c-französisch ragt eine angeschnittene Karte über den Knopfbereich. |

Einzelne Namen der 65 Kern-Tests stehen nicht im Protokoll; ihr Ergebnis folgt nur aus „TEST SUCCEEDED“.

### 4. Fehler, schwerster zuerst
**Ungewolltes Löschen** (iOS fragt immer noch einmal, und 30 Tage lang ist alles zurückholbar)
1. **Noch gültige Tickets gelten als „sicher“ und sind vorgewählt** (S/Engine/ExpiryParser.swift; beide Muster nachgebaut und geprüft).
   a) „Zugticket / Hinfahrt 18.10.2026 / Rückfahrt 25.10.2026 / € 59,80“: Der Preis in der nächsten Zeile verwirft das Rückfahrt-Datum (Z. 133, 173–182). Ab 19.10. gilt das Ticket als abgelaufen.
   b) „Concert ticket / Doors 04/03/2027“: Kein Wort der Englisch-Liste (Z. 148), also 4. März statt 3. April, trotzdem sicher. Abnahme: beide Texte als Test, nicht `isSure`.
2. **Ganze Serie weg**: Im Durchgang das beste Bild auf „Weg“, dann unter Serien die übrigen löschen (dort steht es weiter als „Bleibt“), dann den Weg-Stapel löschen. `passTrash` wird bei Serien und in DeletionGuard nicht beachtet. Abnahme: Test mit genau dieser Reihenfolge, ein Bild bleibt.
3. **„Behalten“ im Durchgang schützt nicht**: `passKept` wirkt nur im Durchgang und auf der Startzeile. „Alle Vorschläge löschen“, Duplikate und Abgelaufen schlagen dasselbe Bild weiter vor. Abnahme: behaltenes Bild in keinem `proposal`.
4. **Eigene Wahl geht verloren**: Wer in der Serie ein anderes Bild antippt und zurückgeht, verliert sie (`keepID`, SeriesViews.swift:175). Der Sammelknopf löscht dann genau das gewählte Bild. Abnahme: Wahl gespeichert, Sammel-Löschen beachtet sie.
5. **„Gleiche Pixel, gleiche Datei“ ist nicht geprüft**: Verglichen werden Maße, Dateigröße und Ähnlichkeit einer kleinen Fassung (LibraryScanner.swift:102–131), auch bei nur verkleinert vorliegendem Bild. Nennt iOS keine Größe, sind alle Schätzgrößen gleicher Maße gleich. Lösung: Dateiinhalt vergleichen (Prüfsumme), sonst nicht vorschlagen.
6. **Serien können ketten**: Jedes Bild wird nur mit dem vorigen verglichen (SeriesGrouping.swift:51), ohne Obergrenze; Anfang und Ende können verschiedene Motive sein. Der Streifen zeigt höchstens 5 Bilder. Lösung: auch mit dem bleibenden Bild vergleichen.

**Ablehnungsrisiko bei Apple**
7. **Nicht öffentliches Feld `fileSize`** per `value(forKey:)` (LibraryScanner.swift:185–190); alle Größen hängen daran. Öffentlich: `PHAssetResourceManager.requestData` ohne Netz und Bytes zählen; bei Videos `requestAVAsset` und Dateigröße der URL; bei Fotos `requestContentEditingInput` und `fullSizeImageURL`. Das ist langsamer, also zuerst für Vorschläge, Rest als „ca.“. Auch `photos-redirect://` (BalanceView.swift:75) ist nicht dokumentiert.

**Aussagen, die nicht stimmen**
8. **„9,5 GB können weg“** enthält alle Videos über 100 MB (auch Favoriten) und ungelesene Screenshots. Vorgelesen wird bei Videos „nicht mitgezählt“ (`detail.videos`), und die Bilanz nennt „Kann noch weg 2,5 GB“ (ohne Videos). Abnahme: eine Rechenregel überall.
9. **„Summe echter Dateigrößen“** gilt auch, wenn geschätzt wurde (LibraryScanner.swift:191–193).
10. **„Abholfrist 27.11.“**, obwohl im Bild 20.11. steht: 7 Tage Puffer werden als gelesenes Datum gezeigt (ExpiryParser.swift:340, `why.parcelCode`). „14 Screenshots mit erkanntem Datum“ zählt auch geschätzte ohne Datum.
11. **Grenze-Blatt**: „vor Ende des Gratis-Tests erinnern wir dich“ gilt nur mit erlaubten Mitteilungen; „7 Tage gratis“ steht auch bei Leuten ohne Anspruch. Die Bezahlseite macht beides richtig.
12. **Beispielpreise**: Lädt Apple keine Preise, zeigen „Ich“ und Grenze-Blatt 19,99 €/2,99 € ohne Kennzeichnung (MeView.swift:141–147, 241–247).
13. **Datenschutzseite unvollständig**: Erkannte Titelzeile und Datum jedes Screenshots (`ReadingCache`) und die „Behalten“-Listen werden gespeichert, stehen aber nicht dort. Name, Anschrift und Support-E-Mail sind noch Platzhalter: **braucht Inhaber**.

**„Ich“, Daten löschen, Sprache**
14. Der **Datenschutz-Block stimmt**: Der KI-Dienst-Text des Kerns ist ersetzt (S/Recipe.swift:57–62), genannt wird Apple auf dem iPhone ohne Hochladen. Unruhig: Sprache und Abo-Verwaltung stehen doppelt, „Premium“ neben „FotoSaldo Voll“.
15. **„Alle Daten löschen“ fragt nach** (K/Profile/CoreSettingsView.swift:72), hält aber nicht Wort: Sprache, Monats-Erinnerung samt geplanter Mitteilung und Gratis-Zähler bleiben (LibraryStore.swift:366–373). Abnahme: Test, dass alles weg ist; bleibender Zähler steht im Text.
16. **App-Sprache anders als iPhone-Sprache ergibt ein Gemisch**: Kern-Texte (Fragebogen-Rahmen, Bezahlseite, Löschrückfrage, unterer Teil von „Ich“) folgen nur dem iPhone (K/Config/L10n.swift:16); die ersetzten Texte bleiben bis zum Neustart alt (`static let config`), die geplante Mitteilung ebenso. 9c-französisch verdeckt das, weil dort die iPhone-Sprache umgestellt ist. Abnahme: Bilder von Bezahlseite und „Ich“ unten mit `-app.language fr` auf deutschem iPhone.
17. **Jeder Kaltstart sieht alles neu durch**; gemerkt wird nur der gelesene Text. Bei vielen Bildern laut App „ein paar Minuten“. Abnahme: letztes Ergebnis sofort zeigen, im Hintergrund erneuern.

### 5. Nicht prüfbar
- Echtes iPhone: iCloud-only, „Speicher optimieren“, Dauer bei großer Mediathek, Videos über 100 MB, Trefferquote mit echten Screenshots und Gesichtern.
- Kein Bild vorhanden: „Ich“ ab „Sprache“ abwärts, Löschrückfrage, Teil-Löschen, „ungelesen“, begrenzter oder abgelehnter Zugriff. Dazu nur Quelltext gelesen.
- Echte Preise und Kauf. Fehler 2–4 und 15–16 stammen aus dem Quelltext, nicht aus einem Lauf.

**Urteil: noch nicht einreichen.** Zuerst 1–5 (falsches Löschen), 7 (Apple) und 8–13 (Aussagen).
