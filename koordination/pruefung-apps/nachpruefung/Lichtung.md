# Nachprüfung Lichtung (FotoSaldo) · Zweig claude/speicher-leitbild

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
