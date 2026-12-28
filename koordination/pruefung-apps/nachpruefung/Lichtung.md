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

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Ganz gelesen und zum Teil nachgerechnet: Die App-Logik ohne Oberfläche (Erkennung, Löschschutz, Speicher, Vorschläge) lief hier unter Linux mit nachgebauter Mediathek. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter nachgeprüfter Stand (Lauf 2) | `933b70cbf` (22.12.) | Bericht oben; 95 Tests im Quelltext |
| Fehler 4.1 bis 4.8 bearbeitet | `bb1769548` (22.12.), `20b780aed` (24.12.) | Commit-Texte |
| Neue Gestaltung | ab `9e2e30db4` (25.12.) | Commit-Text |
| Letzter Stand mit grünen Tests laut Commit-Text | `72ba5af0f` (26.12., 07:25) | „163 Tests grün“ |
| Heute | `54dc3ead4` (26.12., 17:41) | elf Commits seitdem, noch ohne grünen Mac-Lauf; 173 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Lichtung/Sources/`, `Engine/` oder `Views/`. „alt“ = `933b70cbf`.

**Urteil: noch nicht bestanden.** Keine Hauptfunktion ist verloren, kein schwerer Fehler gefunden. Alle im Lauf 2 genannten Ticket-Sätze sind behoben. Offen sind drei mittlere Mängel (N1 bis N3) und der Mac-Lauf 52142493676. Bis er grün ist, gilt der heutige Stand als ungetestet.

## 1. Funktionen vorher und heute

`VERLAUF` endet am 19.12.; was absichtlich entfiel, steht deshalb nur in Commit-Texten und `UEBERGABE.md`.

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Reiter „Abgelaufen“ im Menü | verschoben: nur noch über den Start; Menü ist Start, Serien, Durchgang, Ich | bestanden, StartView:143-145, RootView |
| Weg zu den Duplikaten im Reiter „Serien“ | verschoben: nur noch über den Start | bestanden |
| Eine einzelne Serie sofort löschen | verändert: vormerken, am Ende gesammelt löschen; „Alle löschen“ steht am Listenende | bestanden, SeriesViews:45-49, `markSeries` LibraryStore:215 |
| Bestes Bild selbst wählen, „Alle behalten“ | da, dazu Zurücknehmen | bestanden, LibraryStore:238-246; Rest N1 |
| Abgelaufen: „Alle sicheren wählen“ und „Keine wählen“ | weg; Sichere sind vorgewählt, einzeln abwählen geht | klein, bei vielen Tickets mehr Tippen |
| Abgelaufen: nach Art geordnet (Reise, Pakete …), Titelzeile aus dem Bild | weg; zwei Gruppen „sicher“ und „zum Prüfen“, Art steht am Bild, Titelzeile nur vorgelesen | bestanden, ExpiredView |
| Duplikate löschen | da, neu: einzelne Kopien verschonen | bestanden; Rest K1 |
| Große Videos wählen, abspielen, löschen | da; Länge am Bild, Schärfe (4K) nur vorgelesen | bestanden, AreaViews:138-141 |
| Alte Screenshots, „Weitere lesen“, Ungelesene ausgelassen | da | bestanden; Rest N3 |
| Durchgang: Monat wählen, wischen, Stapel, Zurücknehmen | da; „Durchgang: Monat, N offen“ steht nicht mehr auf dem Start | bestanden; Rest N1 |
| Gelöscht: Beleg mit einzelnen Posten je Bereich und Datum | weg; Balken je Bereich, Monatsbalken jetzt unter „Ich“ | klein, einzelne frühere Löschungen sind nicht mehr nachzulesen |
| Von wie viel Speicher, Stand der Durchsicht | verschoben hinter das „i“ auf dem Start | bestanden |
| „Behaltenes wieder vorschlagen“ | verschoben unter „Abo, Datenschutz und Hilfe“, jetzt mit Rückfrage | bestanden, MeView:201 |
| Abo verwalten, Wiederherstellen, Datenschutz, Hilfe, Bedingungen, Sprache, Monats-Erinnerung, Daten löschen | da, auf eigener Seite | bestanden, MeView |
| Gratis-Grenze 150 im Monat, „nur die ersten N löschen“ | da | bestanden, `FreeAllowance`, MeView:338-417 |

Neu seit dem Umbau: „Doch behalten“ im Stapel, Kopien verschonen, Zurücknehmen bei Serien, Wechsel um Mitternacht, Schutz für Serienaufnahmen der Kamera, eigene Begrüßung und Bezahlseite, Bereich im Balken antippen, Ergebnis als Bild teilen.

## 2. Neue Mängel

### N1, mittel: Gerettetes Bild wird durch „Zurücknehmen“ still wieder vorgemerkt
- **Ablauf:** Durchgang: Bild X „Weg“, Bild Y „Weg“, Stapel öffnen, X groß ansehen, „Doch behalten“, zurück, Pfeil „Zurücknehmen“. Erwartet: Y ist wieder offen, X bleibt behalten. Tatsächlich: X ist wieder vorgemerkt, das „Behalten“ ist vergessen. Nachgerechnet mit dem echten Code: vorgemerkt danach `x`, behalten leer; „Löschen“ entfernt X. Auch nach den Serien möglich, wo der Pfeil direkt auf der Stapelseite steht.
- **Ursache:** „Zurücknehmen“ stellt einen ganzen früheren Stand her (LibraryStore:209-235). „Doch behalten“ (PassView:50, SeriesViews:397) ändert die früheren Stände nicht. Alt gab es „Doch behalten“ nicht. Milderung: X steht sichtbar im Stapel, iOS fragt noch einmal, 30 Tage zurückholbar.
- **Lösung:** eigener Weg `rescue(id)` für „Doch behalten“, der das Bild auch in allen gemerkten Ständen (`passHistory`) als behalten einträgt. Nicht in `keep` selbst, sonst ließe sich ein normales „Behalten“ nicht mehr zurücknehmen.
- **Test:** X und Y mit `decideInPass` vormerken, X retten, `undoPass`: X nicht vorgemerkt und behalten, Y offen. Dasselbe nach `markSeries`.

### N2, mittel: Ticket mit Hin- und Rückstrecke gilt als „sicher vorbei“
- **Ablauf:** Screenshot „Zugticket / Wien nach Graz / Abfahrt 18.10.2026 08:12 / Platz 61 / Graz nach Wien“. Zwei Tage nach der Hinfahrt ist er vorgewählt, obwohl die Rückfahrt offen sein kann.
- **Ursache:** Bekannte Orte werden beliebig oft gestrichen (SureRule:41-60, 99-103, 157-161); zwei Strecken fallen nicht auf. Nachgerechnet „sicher = ja“ auch für „Paris à Lyon … Lyon à Paris“, „Amsterdam naar Parijs … Parijs naar Amsterdam“, „VIE BER … BER VIE“ (Bordkarte) und „VIE BER … BER JFK“ (Weiterflug). Steht „Rückfahrt“, „return“ oder ein zweites Datum dabei, bleibt es richtig bei „zum Prüfen“.
- **Lösung:** „sicher“ nur bei höchstens einer Strecke: höchstens zwei verschiedene Orte, und keiner kommt nach dem Ziel noch einmal vor. Sonst „zum Prüfen“.
- **Test:** diese Sätze in `GegenbeispieleTests.tricky`; die 17 klaren Tickets müssen sicher bleiben.

### N3, mittel: „ohne Datum in der Zukunft“ stimmt bei „12/27“ nicht (Rest von 4.2)
- **Ablauf:** Über ein Jahr alter Screenshot „gültig bis 12/27“, „VALID THRU 12/27“, „EXP 09/28“, „bis 12.27“, „valable jusqu’au 12/27“ oder „läuft ab 04.31“. Er steht unter „Alte Screenshots“, zählt zur großen Zahl, und „Alle wählen“ nimmt ihn mit. Darüber steht „ohne Datum in der Zukunft“ (`old.detail`).
- **Ursache:** Monat mit zweistelligem Jahr liest `furthestDay` nicht (ExpiryParser:431-455); nur vierstellige Jahre und volle Daten. „gültig bis Dez 27“ wird sogar als 27. Dezember gelesen und landet unter „Abgelaufen, zum Prüfen“. Ein Gutschein mit „12/27“ ebenso. Vorgewählt ist nichts davon.
- **Lösung:** Monat/Jahr zweistellig (`12/27`, `12-27`, `12.27`, „Dez 27“, „Dezember ’27“) als mögliches Monatsende mitzählen, wenn es nach der Aufnahme liegt. Im Zweifel nicht vorschlagen.
- **Test:** diese Sätze in `testFutureDateIsNeverAnOldScreenshot`, mit Gegenprobe „Seite 12/27“ (darf ruhig ausgelassen werden).

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Verschonte Kopien (AreaViews:151) und abgewählte „sichere“ Tickets (ExpiredView:9-10, 58-63) werden nicht gemerkt: Seite verlassen, wiederkommen, alles ist wieder vorgewählt | Auswahl im Speicher der App halten; Test: verschonen, Seite neu öffnen, Kopie bleibt |
| K2 | Nirgends steht, dass Löschen bei iCloud-Fotos auf allen Geräten wirkt (Suche in 8 Sprachen: leer); gesagt wird nur, dass es kaum Platz spart (`expired.hint`) | einen Halbsatz in `expired.hint` ergänzen |
| K3 | Nach dem Kauf aus dem Grenz-Blatt bleibt es offen und bietet weiter „nur die ersten N löschen“ und den Kauf an (MeView:338-417); war alt auch so | bei aktivem Abo schließen und die gemerkte Auswahl anbieten; Test mit `hasAccess` |
| K4 | Hilfeseite beschreibt blaue Striche (support.html:9, 16), englischer Ladentext „blue line“ (STORE.md:76); die App ist seit 25./26.12. rot. „Ein Strich je Bild unter der großen Zahl“ stimmt auch nicht mehr, dort ist jetzt ein Balken | Texte anpassen; Testwort „Blau“ in `testWebPagesMatchTheApp` verbieten |
| K5 | „Alle Daten löschen“ entfernt geplante, aber nicht schon angezeigte Mitteilungen (LibraryStore:673-675) | auch zugestellte Mitteilungen entfernen |
| K6 | Kommt während des Durchgangs ein neues Bild in die Mediathek, kann es unter dem Finger nach vorn rutschen; es würde nur vorgemerkt (Quelltext, am Gerät ansehen) | Reihenfolge beim Öffnen festhalten |
| K7 | Beim Löschen einer Kopie gehen ihre Alben und Beschriftung verloren, die App sagt es nicht | Kopie mit Album bevorzugt behalten oder Hinweis |
| K8 | Kamera-Erlaubnistext vorhanden, obwohl die App keine Kamera nutzt; nötig wegen des gemeinsamen Kerns (project.yml) | nur Hinweis |

### Löschwege im Einzelnen

| Weg | Ergebnis | Beleg |
|---|---|---|
| Eine Prüfung vor jedem Löschen, gegen die echte Mediathek | bestanden | DeletionGuard:41-73; Tests hier nachgerechnet |
| Serie, Kopien: ein Bild bleibt immer | bestanden | ebenda, `testBestInStackThenSeriesThenStackLeavesOnePhoto`, Zufallsabläufe |
| Alles auf einmal, Teil bis zur Gratis-Grenze | bestanden | `testUndoAfterPartialDeletion` |
| Abbrechen in der iOS-Rückfrage | bestanden, nichts gezählt, kein Fehler | DeletionGuard:76-79 |
| Zurücknehmen nach dem Löschen | bestanden | LibraryStore:231-235; Lücke vor dem Löschen: N1 |
| Favoriten, auch nachträglich gesetzt | bestanden | DeletionGuard:49-64 |
| Mediathek ändert sich währenddessen | bestanden, „Nichts gelöscht“ und neue Vorschläge | `libraryChanged`, UI-Test |
| Geteilte Alben | bestanden, kommen nicht vor | PhotoSource:103 |
| Begrenzter Zugriff | bestanden, nur Freigegebenes | Quelltext; am Gerät offen |
| iCloud | bestanden, kein Herunterladen, Größe dann „ca.“ | PhotoSource; Rest K2 |
| Angezeigte Größe und Summe | bestanden: jedes Bild zählt einmal, gezählt wird nur wirklich Gelöschtes, „frei“ erst nach „Zuletzt gelöscht“ | DeletionGuard:118-130, `balance.free` |

## 3. Übersetzungsfehler und Tests

- **Swift-Code:** im Vergleich `72ba5af0f` zu heute kein Übersetzungsfehler gefunden. Die Logik ohne Oberfläche ließ sich unter Linux übersetzen; eine lange, seit dem grünen Stand unveränderte Zeile (DemoLibrary:216) musste dafür geteilt werden. Die Oberfläche übersetzt nur der Mac.
- **Tests unter Linux:** 155 der 170 App-Tests ohne Bedienung ließen sich rechnen, 151 grün. Die vier übrigen scheitern nur an der Umgebung (Zahlenformat unter Linux, Texte des Kerns, zwei Tests mit festem Dateipfad; diese beiden von Hand geprüft und erfüllt). Dabei sind auch die geänderten Tests zu Balken, Start und Beispielbildern grün. Nicht rechenbar: Schrift, Texterkennung, Bezahlseite, Bildladen.
- **Texte:** 325 Texte in jeder der 8 Sprachen, gleiche Platzhalter, kein fester Textschlüssel ohne Text; `check_strings.py` meldet OK.
- **Etwas abgeschwächt?** Tests stiegen von 95 auf 173. Entfallen ist die Forderung, dass alle abgelaufenen Beispiele „sicher“ heißen; das folgt aus der strengeren Regel. Umbenannt: Balken-Summe, Löschzeilen, Gigabyte mit zwei Stellen. Keine Sicherheitsprüfung entfernt.
- **Mac-Lauf 52142493676** (`claude/pruef-lichtung1`, App-Code gleich `54dc3ead4`): **Lauf offen.** „Übersetzungen und Proxy“ grün, der App-Bau wartete noch auf einen Rechner, Kern-Tests übersprungen.
- **Bilder in docs/screenshots:** `bfbfbc396` und `48780a96b` (22./23.12.), also vor der neuen Gestaltung. Sie belegen den heutigen Stand nicht.
- **Nicht durch Tests abgedeckt:** N1, N2, N3, K1, K3, K5, K6.

## 4. Offene Punkte der letzten Nachprüfung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| 4.1 gültige Tickets „sicher“ | im Kern bestanden, Rest N2 | Regel umgedreht: Bleibt ein Wort unverstanden, ist es nicht sicher. Alle acht Sätze aus Lauf 2 nachgerechnet: keiner mehr sicher; dazu rund 60 Gegenbeispiele in 8 Sprachen und rund 20 eigene. Vorbei erst nach einem vollen Tag Abstand |
| 4.2 Datum in der Zukunft | teilweise | genannte Sätze bestanden; Monat/Jahr zweistellig offen (N3) |
| 4.3 Zurücknehmen nach dem Löschen | bestanden | LibraryStore:231-235, `testUndoAfterKeepOneBringsNothingBack` |
| 4.4 Favorit löschbar | bestanden | DeletionGuard:62-64, `testNewFavoriteLeavesTheStack` |
| 4.5 Durchgang ohne Zugriff | bestanden im Code | PassView:22-26; Bild nicht geprüft |
| 4.6 Daten löschen während der Durchsicht | bestanden | `testResetDuringScanStartsANewOne` |
| 4.7 Webseiten | bestanden, Rest K4 | Merker wird gelöscht (LibraryStore:722-725) |
| 4.8 Schrift und Rückfrage | bestanden im Code | `testLinkContrast` (Mac), MeView:201 |
| Fehler 13 Kontaktdaten | **offen, braucht Inhaber** | Name, Anschrift, E-Mail in privacy.html und support.html sind Platzhalter |
| P1 mit 20 echten Screenshots | offen | liegen nicht vor |
| Serienaufnahmen der Kamera | bestanden | Models:43, `testBurstsAreNeverSuggested` |
| Französisch Mo und Go | bestanden | ByteFormat:15-16, `testFrenchUnits` |

## 5. Funde für alle Apps

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Datenschutz-Datei | nicht bestanden, klein | Der Kern liest Dateizeiten (`PhotoCore/AI/ResultCache.swift`:40-41, 62-65), gemeldet ist nur CA92.1. Eintrag C617.1 fehlt in den Dateien aller Apps. Diese App selbst liest nur Dateigrößen |
| Private iOS-Felder | bestanden | Suche leer, `testNoPrivateInterfaces` |
| Alles löschen | bestanden, Rest K5 | LibraryStore:710-732; Rückfrage nennt, was bleibt |
| Bezahlseite | bestanden | Preis, Verlängerung, Kündigung bis 24 Stunden vorher, Wiederherstellen, Bedingungen, Datenschutz; Preise nur von Apple, Erinnerung zwei Tage vor Ende und nur, wenn erlaubt |
| Muster „Doch behalten“ und „Zurücknehmen“ | prüfen | Wo eine App ganze frühere Stände zurückholt, droht derselbe Fehler wie N1 |
| Bezahlseite nach dem Kauf | prüfen | Grenz-Blatt darunter muss sich schließen (K3) |

## 7. Nicht prüfbar

Bau und Mac-Tests des heutigen Stands (Lauf offen), Texterkennung mit echten Screenshots, iCloud „Speicher optimieren“, geteilte Mediathek, begrenzter Zugriff am Gerät, Tempo bei großer Mediathek, Kauf und Wiederherstellen, Mitteilungen, Bilder des heutigen Stands (gibt es noch nicht).

# 27.12., Funktion nach N1–N3

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Zuletzt nachgeprüfter Stand `54dc3ead4`, heute `6d2a55815` (ein Commit dazwischen, ganz gelesen). Pfade wie oben. Ein Bericht des Bauers lag nicht vor.

**Urteil: Funktion bestanden.** N1 bis N3 und K1 bis K7 sind behoben, K8 war nur ein Hinweis. Keine verlorene Funktion, kein schwerer oder mittlerer neuer Mangel. F1 bis F5 sind klein und gehören in den nächsten Lauf. Offen bleiben die Fotos und die Kontaktdaten des Inhabers.

## 1. Prüflauf

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Geprüfter Stand | gleich | App-Ordner `bdd68ff96` und `Packages` `a8a98a40c` sind in `6d2a55815` und `b3549c3e8` identisch; anders sind nur zwei CI-Dateien und die App-Liste |
| Mac-Lauf 52161963213 | grün | Schritt „Bauen und testen“ mit Erfolg beendet; er bricht bei jedem roten Test ab (`pipefail`), „Rote Tests mit Namen“ übersprungen |
| Testzahl im Protokoll | **nicht belegt** | Das Protokoll endet mitten im letzten Bedien-Test („Nichts gelöscht“ gefunden). Die Zeilen „Executed … tests“ und „TEST SUCCEEDED“ fehlen; bei Boerse 14, Startbahn 16 und Heimtunnel 12 stehen sie da |
| Tests im Quelltext | 187 (vorher 173) | 184 App-Tests, 3 Bedien-Tests; Kern-Tests in diesem Lauf übersprungen, der Kern ist unverändert |
| Tests abgeschwächt oder entfernt? | nein | 14 neue; seit `54dc3ead4` kein Test entfernt, nur Sätze ergänzt; kein übersprungener Test (`XCTSkip`) |
| Unter Linux gerechnet | 140 App-Tests, 132 grün | Einer der acht roten ist einzeln sechsmal grün (Nebenläufigkeit meines Nachbaus). Sieben scheitern an der Umgebung (Zahlenformat, fehlende Bilder und Texte im Paket, Dateipfade); Texte, Datenschutz-Datei und Webseiten davon von Hand geprüft |

## 2. N1 bis N3, K1 bis K8

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Gerettetes bleibt gerettet | bestanden | `rescue` LibraryStore:232, benutzt in PassView:52, SeriesViews:399 und bei „je ein Bild behalten“ (:643). Gegenprobe: ohne diese Änderung werden drei neue Tests rot, und die Zufallsfolgen melden 464 Fälle |
| N2 nur eine Strecke | bestanden, Rest F2 | `isOneWay` SureRule:149, `testOneWayOnly`, sechs neue Sätze in `tricky`; Wien–Graz–Wien, „und zurück“, „2 Fahrten“ selbst nachgerechnet: nicht sicher |
| N3 Monat mit kurzem Jahr | bestanden, Rest F3 | alle Sätze aus N3 und „Dez 27“ geschützt; ExpiryParser:433-494, `testFutureDateIsNeverAnOldScreenshot`; Gelesenes wird neu gelesen (`ReadingCache.version` 5) |
| K1 Abgewähltes bleibt abgewählt | bestanden, Folge F4 | `Choices.spared`, alte Daten bleiben lesbar (`testChoicesOfEarlierVersionsAreKept`) |
| K2 iCloud auf allen Geräten | bestanden | `expired.hint` in 8 Sprachen gelesen; steht am Ende jeder Löschliste (`AfterNote`) |
| K3 Grenz-Blatt nach dem Kauf | bestanden im Code | MeView:379-386, `testLimitSheetClosesOnceUnlocked`; der Kauf löscht nichts. Echter Kauf nicht prüfbar |
| K4 Farben in Hilfe und Laden | bestanden | support.html, STORE.md: kein „blau“ oder „blue“ mehr, Test verbietet es |
| K5 angezeigte Mitteilungen | bestanden | LibraryStore:702-706, `testReminderIsRemovedPlannedAndShown` |
| K6 feste Reihenfolge im Durchgang | bestanden im Code | `steady` Models:473, PassView:206-212, `testOrderStaysWhileThePassIsOpen` |
| K7 Kopie im Album bleibt | bestanden, Rest F5 | `albumsFirst` Models:248, `testCopyInAnAlbumIsKept`; Hinweis in 8 Sprachen |
| K8 Kamera-Text | unverändert, nur Hinweis | project.yml:35 |

## 3. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Nie ein Bild löschen, das nicht vorgemerkt oder vorgewählt gelassen wurde | bestanden, Rest F1 | 80 000 Zufallsfolgen am echten Speicher der App (rund 69 000 Löschungen): Vormerken, Serien, Wählen, Retten, Zurücknehmen, Abwählen, Neustart, Löschen und Favoriten in der Fotos-App, Zugriff entzogen und wieder erteilt. Drei Meldungen: zweimal F1 (in einer Reihenfolge, die die App selbst kaum zulässt), einmal gewollt (Herz gesetzt und wieder entfernt, die Vormerkung galt noch) |
| Von jedem Motiv bleibt ein Bild, sonst Frage | bestanden | dieselben Folgen, kein Verstoß |
| Neuer Favorit, noch nicht abgeglichen | bestanden | steht kurz noch in der Vorwahl, die letzte Prüfung löscht ihn nie (DeletionGuard:49-64) |
| Geteilte Alben | bestanden | kommen nicht vor, `fetchOptions` in PhotoSource, unverändert |
| „Sicher vorbei“ nur bei belegtem Datum | bestanden, Rest F2 | 10 Datumsformen je Sprache in 8 Sprachen: „18.–20.10.“ und zwei Tage nie sicher; „08/10“ im Englischen nie sicher |
| Jahreswechsel | bestanden | Aufnahme 28.12.2026 mit „3.1.“ gilt bis 3.1.2027; Aufnahme 2.1.2027 mit „28.12.“ gilt bis Dezember 2027 |
| Gutscheine und Garantien | bestanden | nie „sicher“, nie vorgewählt (SureRule lässt nur Bordkarte und Ticket zu); Rest F3 |
| Anzahl, Größe, Summe der Bereiche nach dem Löschen | bestanden | in jeder der rund 69 000 Löschungen nachgerechnet; Rest auf dem Start: F4 |
| Texte zu iOS | bestanden | „30 Tage in Zuletzt gelöscht“, „bis zu … werden frei, sobald …“, iCloud-Satz |
| Was das Gerät verlässt | bestanden | kein Netzaufruf im Code der App; Datenblatt „keine Daten erfasst“, neue Merker stehen in privacy.html |
| C617.1 | bestanden | `Resources/PrivacyInfo.xcprivacy`, Test `testPrivacyFileNamesFileTimes` |
| 8 Sprachen | bestanden | je 325 Texte, `check_strings.py` meldet OK |

## 4. Neue Mängel, alle klein

### F1: Selbst gewähltes Bild einer Serie geht durch „Zurücknehmen“ verloren (gab es schon vorher)
- **Ablauf:** Serie 1 „vormerken“. In Serie 2 ein anderes Bild antippen, damit es bleibt. Menü, „Zurücknehmen“, Serie 1 noch einmal vormerken. Serie 2 zeigt wieder den Vorschlag der App; „vormerken“ legt jetzt das selbst gewählte Bild auf den Stapel. Nachgerechnet: `keepers` ist leer, vorgeschlagen wird `d`, das gewählte Bild.
- **Warum klein:** Die Seite zeigt vor dem Tippen groß, was bleibt; danach kommen Stapel, iOS-Rückfrage und 30 Tage.
- **Ursache:** `choose` (LibraryStore:256) ändert die gemerkten früheren Stände nicht, dasselbe Muster wie N1.
- **Lösung:** `choose` auch in allen `passHistory`-Ständen eintragen.
- **Test:** `markSeries(1)`, `choose("d", in: 2)`, `undoPass()`: `d` bleibt gewählt, Serie 2 schlägt `c` vor.

### F2: Zeichen für Hin und Zurück, die nicht in der Liste stehen (Rest von N2)
- **Ablauf:** Zugticket mit einem Datum und „Wien ⟺ Graz“, „⇵“, „🔄“, „⭤“ ist nach zwei Tagen vorgewählt, ebenso „Wien = Graz“, „Wien ≥ Graz“, „Wien z Graz“. Das sind denkbare Lesefehler für „⇄“; ob die Texterkennung sie macht, ist hier nicht prüfbar. Auch zwei Zugnummern („RJ 653“, „RJ 760“) gelten als sicher.
- **Ursache:** SureRule:145 zählt verbotene Zeichen auf, statt nur bekannte zu erlauben; `leftover` (:111) sieht nur Buchstaben, Ziffern und wenige Zeichen. Für Züge gibt es keine Grenze wie bei der Flugnummer.
- **Lösung:** zwischen zwei Orten nur Leerraum, Zeilenwechsel, „-“, „–“, „/“, „→“, „>“ und die eindeutigen Wörter erlauben („z“ nur mit „do“); höchstens eine Zugnummer.
- **Test:** diese Sätze in `tricky`; die 17 klaren Tickets bleiben sicher.

### F3: Weitere Schreibweisen für ein Datum in der Zukunft (Rest von N3)
- **Ablauf:** Über ein Jahr alter Screenshot „gültig 01/25-12/27“, „válido até dezembro de 27“, „diciembre de 27“, „bis Ende 27“, „gültig bis Q3 27“, „KW 45/27“ oder „EXP 12 27“ steht unter „Alte Screenshots“ mit „ohne Datum in der Zukunft“, und „Alle wählen“ nimmt ihn mit. Ebenso „24 Monate Garantie, Kauf 03.05.2025“. „Gutschein, 3 Jahre gültig“ steht unter „Abgelaufen, zum Prüfen“. Vorgewählt ist nichts davon.
- **Ursache:** Bei „01/25-12/27“ greift `looseYear` und liest 2012 (ExpiryParser:431, 465), `shortMonthYear` (:434) schließt einen Strich davor aus. „de“ fehlt in `nameShortYear` (:436). Zeiträume liest die App gar nicht.
- **Lösung:** Bereich Monat/Jahr bis Monat/Jahr lesen, „de“ zulassen; bei „Garantie“, „warranty“, „gültig“ mit „Monate“ oder „Jahre“ nicht vorschlagen.
- **Test:** diese Sätze in `testFutureDateIsNeverAnOldScreenshot`.

### F4: Verschonte Kopien und abgewählte Tickets zählen weiter zu „können weg“ (Folge von K1)
- **Ablauf:** Einzige Kopie (3 MB) antippen, damit sie bleibt, zurück zum Start: Dort steht weiter „3 MB können weg“, ebenso auf „Gelöscht“ als Rest. Nachgerechnet: vorher und nachher 3 000 000. „Hier ist schon aufgeräumt“ kommt so nie.
- **Ursache:** `proposal` (Models:383) kennt `spared` nicht. Früher galt das Abwählen nur auf der Seite, jetzt dauerhaft.
- **Lösung:** `spared` in den Summen abziehen; auf der Seite der Kopien und Tickets weiter zeigen.
- **Test:** `spare("k", true)`: `proposedBytes` ist 0, die Kopie steht weiter in `duplicates`.

### F5: „Das Original bleibt immer“ stimmt nicht mehr immer (Folge von K7)
- **Ablauf:** Die neuere Kopie liegt in einem Album, das ältere Original nicht. Jetzt bleibt die Kopie, das ältere Bild ist vorgewählt; darüber steht „Das Original bleibt immer“ (`dups.count`, 8 Sprachen). Der Inhalt ist gleich, das Datum in der Mediathek kann abweichen.
- **Lösung:** „Ein Bild bleibt immer“ in 8 Sprachen. Nebenbei fehlt in privacy.html:16 ein Komma („gewählt, zum Löschen vorgemerkt“).
- **Test:** `dups.count` enthält in keiner Sprache „Original“.

## 5. Wartet auf Fotos (Lauf 52171077317, bei der Prüfung noch im Bau)

- Neuer Satz in `expired.hint` und `dups.hint`: ganz lesbar, auch Polnisch, Französisch, größte Schrift und kleines iPhone.
- Vorgemerkt mit „Doch behalten“ (22b), Gratis-Grenze ganz und zum Teil (23, 23b), „Nichts gelöscht“ (24b), „Kein Bild bliebe“ (10b).
- Begrenzter und abgelehnter Zugriff (01d, 02c, 02d, 09c), ungelesene Screenshots (21c), Rückfragen unter „Ich“ (25c bis 25e).

## 6. Nicht prüfbar

Texterkennung mit echten Screenshots, echter Kauf und das Schließen des Grenz-Blatts danach, Mitteilungen, iCloud, geteilte Mediathek und begrenzter Zugriff am Gerät, Alben-Abfrage von iOS bei K7, Tempo bei großer Mediathek. **Weiter offen, braucht Inhaber:** Name, Anschrift und E-Mail in privacy.html und support.html.

# 28.12., Funktion nach Lauf 3

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüft `a388330cb` gegen `6d2a55815`, nur die Änderungen, alle Quelltext-Änderungen gelesen. Pfade wie oben.

**Urteil: Funktion noch nicht bestanden, ein mittlerer Mangel (M1).** Kein Weg zu ungewolltem Löschen gefunden, keine verlorene Funktion. F1, F2, F4 und F5 sind behoben, F3 bis auf seltene Schreibweisen. S1 bis S4 sind klein.

## 1. Prüflauf

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Bau mit Xcode | **offen** | Lauf 52192180031 (`1264e9f8d`, App-Code gleich `a388330cb`): „Übersetzungen und Proxy“ grün, „App bauen (Lichtung)“ wartete bei der Prüfung noch |
| Übersetzungsfehler beim Lesen | keine gefunden | alle geänderten Ansichten gelesen, Aufrufe und Parameter verglichen; das ersetzt keinen Bau |
| Unter Linux gerechnet | 178 Prüfungen (mit eigenen), 172 grün | Die sechs roten scheitern am Nachbau (Beispielbilder, Kern-Texte, Webseiten und Quelltext fehlen dort, Zahlenformat), keine davon ist neu |
| Tests abgeschwächt? | nein | Es kamen nur Tests und Sätze dazu; keine Erwartung gelockert |
| 8 Sprachen, C617.1 | bestanden | `check_strings.py` OK; `Resources/PrivacyInfo.xcprivacy`:26 |

## 2. F1 bis F5

| Punkt | Ergebnis | Beleg |
|---|---|---|
| F1 eigene Wahl nach „Zurücknehmen“ | bestanden | LibraryStore:273-277; 3000 Zufallsfolgen (75 000 Schritte, 9388-mal zurückgenommen, mit Neustart): nie lag ein gewähltes oder gerettetes Bild ungefragt auf dem Stapel oder in den Vorschlägen |
| F2 nur eine eindeutige Strecke | bestanden | `route` SureRule:154. 38 eigene Sätze: alle Zeichen für Hin und Zurück, zwei Züge, dritter Ort, „Tageskarte“, „gültig 7 Tage“ sind nicht sicher |
| F3 weitere Datumsformen | bestanden für die genannten, Rest S3 | ExpiryParser:443-451, 506-510; Gelesenes wird neu gelesen (`ReadingCache.version` 6) |
| F4 Verschontes zählt nicht mit | bestanden, Rest S2 | Models:387-392, `testSparedCopyIsNotCounted`, `testSparedTicketIsNotCounted` |
| F5 „Original“ | bestanden | vier Texte in 8 Sprachen; Komma in privacy.html steht |

## 3. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Hauptknopf leerer Bereiche löscht nie | bestanden | EmptyPage:61 öffnet nur einen Bereich oder den Durchgang. Ein Doppeltipp auf den Löschknopf der nächsten Seite führt höchstens zur Rückfrage von iOS |
| „Alle wählen“ bei alten Screenshots | bestanden | nimmt weiter nur Gelesene (AreaViews:273, 284); Ungelesene tragen ihr Schild, der Hinweis steht am Seitenende; nichts vorgewählt |
| Kurzfassung der Bordkarte | bestanden | nur ein Bild auf der Begrüßung, nicht antippbar (IntroView:49) |
| Zurücknehmen und erneutes Öffnen | bestanden | Zufallsfolgen oben; Abgewähltes bleibt abgewählt (`restore`) |
| Noch gültige Tickets und Belege | bestanden | „sicher“ wurde nur strenger; Garantie und Gültigkeit über Monate oder Jahre werden nie angeboten |
| G1 eigene Seitenwahl: Stand bleibt | bestanden im Code | RootView:55-61, 88-96: Seiten bleiben stehen, Pfade und Rollstelle auch; Rückkehr in die App gleicht weiter ab (:75) |
| G1 Wischen und Bedienhilfen | im Code richtig, am Gerät offen | verdeckte Seiten sind durchsichtig, nicht antippbar und für VoiceOver verborgen; Rückwisch-Geste läuft unverändert über die Navigation |
| Bezahlseite kleines iPhone | bestanden im Code | Preis, Zeitplan, Verlängerung, Kündigung, Wiederherstellen, Bedingungen, Datenschutz alle da. Der Wegfall der Bilder und flachere Karten sparen 66 Punkt; im alten Bild klein-13 fehlte rund eine Zeile. Neues Bild steht aus |
| Verlorene Funktion | keine | weggefallen sind nur Erklärtexte (S4) |

## 4. Mängel

### M1 (mittel): Leere Seiten zeigen Bilder mit „bleibt“, die die App zugleich zum Löschen vorschlägt
- **Ablauf:** Ein Bereich ist leer, zum Beispiel „Abgelaufen“, andere haben Funde. Unter „Deine neuesten Bilder bleiben“ stehen die acht neuesten Bilder mit schwarzem Haken. Sind darunter Bilder einer frischen Serie, tragen dieselben Bilder einen Tipp weiter („Serien durchsehen“) den roten Papierkorb. Nachgerechnet mit einer Serie aus sechs neuen Bildern: Fünf der acht „bleibenden“ sind Löschvorschläge.
- **Auch in den Beispieldaten:** Bei vier von fünf leeren Bereichen steht die abgelaufene Bordkarte `demo-exp-0` mit Haken unter „bleiben“; das ist auf den neuen Fotos 03c, 07b, 08c und 21d zu erwarten.
- **Häufigkeit:** im Alltag oft: Ein leerer Bereich ist normal, und frische Serien liegen bei den neuesten Bildern. Gelöscht wird dadurch nichts, aber die Aussage ist falsch, und der schwarze Haken heißt überall sonst „bleibt“.
- **Ursache:** EmptyPage:46 übernimmt `StartView.newest` vom ganz leeren Start. Dort gab es keine Vorschläge; ausgenommen wird nur Vorgemerktes (StartView:358).
- **Lösung:** in `newest` auch alles aus `candidates` der gezählten Bereiche und alle „zum Prüfen“ auslassen; bleiben zu wenige, das Raster kürzen oder weglassen.
- **Test:** für jeden leeren Bereich der Beispieldaten und für eine Serie aus den neuesten Bildern: `newest` und die Vorschläge haben kein Bild gemeinsam. `testEmptyAreaShowsTwoRowsOfPhotos` prüft heute nur Anzahl und „kein Video“.

### S1 (klein): Schalter „Monatssaldo“ prüft seltener, ob er noch stimmt (Folge von G1)
- **Ablauf:** „Ich“ öffnen, Mitteilungen in den iPhone-Einstellungen ausschalten, in die App zurück, Seite wechseln und wieder „Ich“. Der Schalter bleibt „ein“, bis die App neu startet oder man von „Abo, Datenschutz, Hilfe“ zurückkommt. Früher prüfte jeder Wechsel auf „Ich“ neu. Dasselbe gilt für das Nachladen des Preises nach einem Start ohne Netz; die Bezahlseite lädt selbst.
- **Ursache:** MeView:31-33 (`.task`) läuft bei einer stehen bleibenden Seite nur beim ersten Öffnen. Aus dem Code geschlossen, nicht am Gerät gesehen.
- **Lösung:** `.task(id:)` an Reiter und Rückkehr in die App binden.
- **Test:** Bedien-Test: Reiter wechseln, Prüfung läuft erneut.

### S2 (klein): Ist alles Übrige verschont, steht „0 MB, können weg, 0 Bilder“ (Rest von F4)
- **Ablauf:** Einzige Kopie abwählen, sonst kein Fund: Der Start zeigt die Null, „1 Kopie“ und „Duplikate durchsehen“ statt „Hier ist schon aufgeräumt“. Ein abgewähltes sicheres Ticket heißt dort „1 zum Prüfen“, auf seiner Seite aber „Sicher vorbei“ (StartView:335).
- **Lösung:** bleibt nur Durchgesehenes (`isDone`), den leeren Start zeigen und die Zeile darunter lassen.
- **Test:** `spare("k", true)`: `primary` ist nil, `duplicates` bleibt erreichbar.

### S3 (klein): seltene Schreibweisen eines künftigen Datums (Rest von F3)
- **Ablauf:** Über ein Jahr alter Screenshot mit „Garantie 24 Mon.“, „2 J. Garantie“, „expires in 24 months“, „bis Mitte 27“, „bis Herbst 27“, „MHD 03 28“ oder „Vignette 27“ steht unter „Alte Screenshots“, und „Alle wählen“ nimmt ihn mit. Vorgewählt ist nichts.
- **Lösung:** „Mon.“ und „J.“ als Dauer, „expires“ und „läuft“ als Zusage, „Mitte“, „Anfang“ und Jahreszeiten mit kurzem Jahr, „MHD“ vor Monat und Jahr.
- **Test:** diese Sätze in `testFutureDateIsNeverAnOldScreenshot`.

### S4 (klein): zwei Erklärungen fehlen jetzt ganz
- Der Hinweis „Ziehe nach unten, um neu zu suchen“ und der Satz, dass „ca.“ eine geschätzte Größe heißt, sind weg. Beides wirkt noch, steht aber nirgends mehr.
- **Lösung:** je ein kurzer Satz auf der Hilfeseite. **Test:** beide Schlüssel in 8 Sprachen vorhanden und benutzt.

## 5. Wartet auf Bau und Fotos

- Ergebnis von 52192180031 (Bau, alle Tests, drei Bedien-Tests) und Fotolauf 52192178693.
- klein-13 (Kündigungssatz ganz lesbar), klein-01, klein-02, klein-08, leere Bereiche 03c, 06c, 07b, 08c, 21d, Start ohne helle Kapsel (G1).

## 6. Nicht prüfbar

Seitenwahl mit VoiceOver und Wischen am Gerät, echter Kauf, Texterkennung mit echten Screenshots, Mitteilungen, iCloud, begrenzter Zugriff, Tempo bei großer Mediathek. **Weiter offen, braucht Inhaber:** Name, Anschrift und E-Mail in privacy.html und support.html.

# 28.12., Nachbesserung Lauf 3

Derselbe Prüfer wie „Funktion nach Lauf 3“, nichts gebaut. Geprüft `872417c3d` gegen `a388330cb` (ein Commit), nur die Änderungen.

**Urteil: Funktion bestanden, sobald der Bau mit Xcode grün ist.** M1 ist behoben, S1 bis S4 im Kern auch. Neu sind nur kleine Punkte (R1 bis R3); dazu T1, ein wackliger Test, der den Mac-Lauf rot machen kann.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 „bleiben“ zeigt nur, was bleibt | bestanden | StartView `newest`. Frische Serie aus 6 Bildern: gezeigt werden nur das beste und die zwei freien. 20 000 Zufallsbestände mit Serien, Kopien, Tickets, alten und ungelesenen Screenshots, Vorgemerktem und Verschontem: kein Bild zugleich „bleibt“ und Vorschlag. In 1104 davon bleibt nichts zu zeigen, dann entfällt der Block samt Überschrift |
| S1 Schalter „Monatssaldo“ | bestanden im Code, Rest R2 | MeView: Prüfung bei jedem Wechsel auf „Ich“ und bei jeder Rückkehr. Sie schaltet nur aus, nie ein. Preise lädt der Kern nur nach, wenn noch keine da sind |
| S2 nur Verschontes übrig | bestanden | `reviewed`, `testOnlySparedCopiesMeansNothingToDo`; der Bereich bleibt über eine Zeile erreichbar, „zum Prüfen“ zählt nur Unsicheres |
| S3 seltene Datumsformen | bestanden, Folge R1 | alle genannten Sätze geschützt |
| S4 zwei Erklärungen | bestanden | `help.pull`, `help.estimate` in 8 Sprachen, auf der Hilfeseite benutzt |
| Tests | nicht abgeschwächt | 200 → 204. `testEmptyAreaShowsTwoRowsOfPhotos` ist durch zwei strengere Tests ersetzt |
| Unter Linux gerechnet | 181 Prüfungen (mit eigenen), 175 grün | dieselben sechs roten wie zuvor, sie scheitern am Nachbau; zeitweise dazu T1 |
| Bau mit Xcode | **offen** | Lauf 52192180031 wurde abgebrochen, ohne Ergebnis. Lauf 52194056041 (App-Code gleich `872417c3d`) wartete noch, ebenso der Fotolauf 52192178693 |

## Neue Punkte

### R1 (klein): S3 verschont jetzt auch Altes ohne künftiges Datum
- **Ablauf:** Ein Wort aus der Liste vor einer Zahl von 27 bis 55 gilt als Jahr 2027 bis 2055. Betroffen sind nachgerechnet „Zimmer 28“, „Hotel Post Zimmer 42“, „Zimt 50 g“, „Winter 35 €“, „Sommer 30 Grad“, „Fall 40% off“, „Anfang 45 Minuten“, „Mi 28. Mai“ und „Mi 30. April“. Auch „Läuft seit 3 Jahren“ und „valid Sun 18 Mon 19“ werden verschont.
- **Folge:** Solche Screenshots stehen nie unter „Alte Screenshots“. Eine Bordkarte mit „Mi 28. Oktober 2026“ steht auch nicht mehr unter „Abgelaufen“, dieselbe mit „Do 29. Oktober 2026“ schon. Es wird zu wenig vorgeschlagen, nie zu viel. „Vignette 24“, „Sommer 24“, „Kapitel 28“ und „Akku 45 %“ bleiben richtig alt.
- **Ursache:** ExpiryParser:447: `mi` ist auch Mittwoch, `zim\p{L}+` trifft „Zimmer“ und „Zimt“, das Jahr darf 30 Jahre voraus liegen, Einheiten danach sind erlaubt.
- **Lösung:** `mi` streichen; statt `zim\p{L}+` nur „zima“, „zimy“, „zimą“, „zimie“; bei diesen Wörtern höchstens 10 Jahre voraus; nicht vor €, $, %, Grad, Minuten, Gramm, Zentimeter; „Mon“ nur mit Punkt oder direkt bei Garantie.
- **Test:** diese Sätze in die Gegenprobe von `testFutureDateIsNeverAnOldScreenshot`; die Bordkarte vom Mittwoch steht unter „Abgelaufen“.

### R2 (klein): Erstes Einschalten des „Monatssaldo“ kann sich mit der neuen Prüfung überschneiden
- **Ablauf:** Schalter an, iOS fragt nach Mitteilungen, „Erlauben“. Die Rückkehr aus dieser Frage startet die Prüfung aus S1. Läuft sie, bevor die Erinnerung eingetragen ist, stellt sie den Schalter auf „aus“, obwohl die Erinnerung danach geplant ist. Im Normalfall ist das Eintragen schneller. Aus dem Code geschlossen, nicht gesehen.
- **Ursache:** MeView:118-125 setzt den Schalter nach Erfolg nicht noch einmal.
- **Lösung:** nach Erfolg `reminderOn = on` setzen und nicht prüfen, solange das Einschalten läuft.
- **Test:** Einschalten mit verzögertem Eintragen, dazwischen prüfen: Schalter bleibt „ein“.

### R3 (klein): Alte Zwischendatei fehlt in der Aufräumliste
- `ReadingCache.version` ist jetzt 7, in PhotoSource:397 fehlt aber `durchsicht-v2-6.plist`. Auf einem Gerät mit der vorigen Fassung bliebe sie nach „Alle Daten löschen“ liegen, samt erkannter Titelzeilen. Betrifft nur Testgeräte, die App ist nicht veröffentlicht.
- **Lösung:** Namen ergänzen. **Test:** für jede frühere Nummer der Lese-Fassung steht die Datei in der Liste.

### T1: `testResetLeavesOnlyTheFreeCounter` ist zeitweise rot: Fehler im Test, nicht in der App
- **Befund:** in 20 Läufen 12-mal rot, immer nur Zeile 328 (`ReportArchive.load()` ist nicht leer). Gefunden wird der Bericht eines **anderen** Tests (Bilder „a1“ …, dieser Test hat „a“ und „b“).
- **Ursache:** Frühere Tests löschen über einen eigenen `LibraryStore`. Der speichert danach verzögert im Hintergrund (LibraryStore:638 und 455) in dieselbe Datei im gemeinsamen Zwischenspeicher. Kommt das Speichern erst nach dem Zurücksetzen dieses Tests an, ist die Datei wieder da.
- **Warum die App nicht betroffen ist:** Dort gibt es nur einen Speicher. Läuft bei „Alle Daten löschen“ noch ein Speichern, erkennt `remember` das am geänderten `epoch` und löscht die Datei wieder.
- **Folge:** Der Nachbau macht es häufiger, möglich ist es auch auf dem Mac. Ein roter Lauf nur mit dieser Zeile ist kein App-Fehler.
- **Lösung:** `remember` nur mit der echten Mediathek speichern lassen oder den Tests einen eigenen Ordner geben; die Prüfung auf Zeile 328 bleibt.

## Nicht prüfbar

Bau und Bedien-Tests auf dem Mac, neue Fotos, Verhalten der Mitteilungsfrage am Gerät (R2).
