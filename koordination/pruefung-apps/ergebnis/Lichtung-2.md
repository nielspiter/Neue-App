# Lichtung (FotoSaldo): Ergebnis Runde 2
App-Zweig `claude/speicher-leitbild`, Programmstand `6d2a55815`, Fotos-Commit `ec5b6e795` (danach nur Bilder und Papiere). Kern unverändert; `scripts/screenshots.sh` auf die Fassung von Preiswacht gebracht (kann kleines iPhone). Pfade ab `Apps/Lichtung/`, E = `Sources/Engine/`, V = `Sources/Views/`. Tests ohne Zusatz stehen in `Tests/SechsterDurchgangTests.swift`.

| Punkt | Stand | Beleg |
|---|---|---|
| N1 Gerettetes Bild nach „Zurücknehmen“ wieder vorgemerkt | umgesetzt | `rescue` in E`LibraryStore` gilt in allen gemerkten Ständen, auch bei „Je ein Bild behalten“. `testRescuedPhotoStaysAfterUndo`, `…InSeries`, `testKeepOneStaysAfterCancelAndUndo` |
| N2 Hin- und Rückfahrt „sicher vorbei“ | umgesetzt, Rest siehe F2 | E`SureRule.isOneWay`: höchstens eine Strecke, sonst nichts vorgewählt. `testOneWayOnly`, neue Sätze in `GegenbeispieleTests` |
| N3 „12/27“ nicht als Datum erkannt | umgesetzt, Rest siehe F3 | E`ExpiryParser`: zählt als Monatsende. `testFutureDateIsNeverAnOldScreenshot` erweitert |
| K1 Abgewähltes wieder gewählt | umgesetzt | `Choices.spared`, alte Daten bleiben lesbar. `testSparedCopyStaysSpared`, `testChoicesOfEarlierVersionsAreKept` |
| K2 iCloud-Hinweis | umgesetzt | 8 Sprachen; Bilder 03d, 06d, 07c, 07-polnisch, 07c-größte-Schrift. `testHintNamesAllDevices` |
| K3 Grenz-Blatt nach dem Kauf | umgesetzt | Blatt schließt, Auswahl bleibt, der Kauf löscht nichts. `testLimitSheetClosesOnceUnlocked` prüft die Regel, kein echter Kauf |
| K4 Hilfe-Seite und Store-Text | umgesetzt | Rot statt Blau. `testWebPagesMatchTheApp` |
| K5 angezeigte Erinnerung bleibt | umgesetzt | `testReminderIsRemovedPlannedAndShown` |
| K6 Reihenfolge springt im Durchgang | umgesetzt | `testOrderStaysWhileThePassIsOpen` |
| K7 Kopie im Album | umgesetzt, Folge siehe F5 | Fassung im Album bleibt, Hinweis zu Alben und Beschriftung. `testCopyInAnAlbumIsKept` |
| K8 | nur vermerkt, nichts geändert | |
| Datenschutz-Datei | umgesetzt | Grund C617.1 ergänzt, in `STORE.md` vermerkt. `testPrivacyFileNamesFileTimes` |

| Lauf | Ergebnis |
|---|---|
| CI 52161963213 (`6d2a55815`) | grün: Schritt „Bauen und testen“ ohne Fehler. **Testzahl nicht belegt:** Im Protokoll fehlen „Executed“ und „TEST SUCCEEDED“, es endet im Bedien-Test bei „nichts-geloescht“ |
| Fotos 52171077317 | grün, ein Mac, 112 Aufnahmen, davon 8 unbrauchbar |

**Tests:** 184 Prüfungen im Quelltext (`Tests/`), vorher 170, dazu 3 Bedien-Tests. Unter Linux ließen sich 167 nachrechnen, 161 ohne Fehler. Sechs scheiterten dort an der Umgebung (Bilder, App-Dateien und Webseiten nicht auffindbar, Linux rundet „2,433 GB“): `testBadExposureIsReal`, `testEveryDemoPhotoExists`, `testWebPagesMatchTheApp`, `testDemoNumbersFit`, `testNoPrivateInterfaces`, `testCoreTextsExistInEveryAppLanguage`. Sie und die übrigen 17 liefen nur im CI-Lauf. Jede Änderung zu N1–N3, K1, K3, K5–K7 einzeln zurückgenommen: der zugehörige Test wurde jedes Mal rot. K2, K4 und die Datenschutz-Datei wurden so nicht gegengeprüft. Kein Test abgeschwächt.

**Fotos:** alle 112 als Übersicht angesehen, 104 abgelegt, alle 55 alten entfernt. Acht kamen zu früh und liegen nicht im Satz:
- falscher Bildschirm: 05-geloescht, 10-durchgang-fertig, 10b-durchgang-kein-bild-bliebe, 23b-gratis-grenze-teil, klein-23-gratis-grenze; bei 05b-geloescht-hilfe fehlt das Hilfe-Blatt
- richtiger Bildschirm, aber mit leerer Leiste (siehe G1): 07-duplikate-franzoesisch, 21-alte-screenshots-groesste-schrift

Ersatz im Satz: 05-dunkel, klein-05, klein-10, 23-dunkel. **Ganz ohne Bild sind 10b und 05b.**

**An den Fotos gefunden, nicht behoben**
- **G1 (klein):** Direkt nach dem Start steht kurz eine leere helle Kapsel über der Menüleiste, der blaue Knopf sitzt so lange höher (7 der 8 Bilder). Vermutlich die Leiste von iOS, bevor `.toolbar(.hidden, for: .tabBar)` greift (V`RootView`:50–56). Ob das auf einem iPhone sichtbar ist, ist nicht geprüft; der Intel-Mac ist langsam.
- **G2 (klein):** klein-01: Die Bordkarte ist oben und unten angeschnitten („211“ halb verdeckt).
- **G3 (klein):** Auch die Begrüßung sagt „das Original bleibt“ (01, klein-01). Gehört zu F5.

**Offen**
- F1–F5 der Nachprüfung und G1–G3: noch nicht gebaut, gehen mit den Design-Punkten in einen Lauf, F5 zuerst.
- Nächster Lauf: Testzahl belegen (nur auf dem Wegwerf-Zweig einen Schritt anfügen, der die Zeilen „Executed“ aus der Protokoll-Datei ausgibt) und die acht Bilder neu aufnehmen.
- Inhaber: Name, Anschrift und E-Mail in `privacy.html` und `support.html`.

**Nicht geprüft:** echtes iPhone, echter Kauf, Mitteilungen, iCloud, Alben-Abfrage von iOS, Texterkennung mit echten Screenshots, VoiceOver, Tempo bei großer Mediathek. Neue Texte nicht muttersprachlich gelesen. Gebaut auf Intel-Macs, Kern-Tests übersprungen.

**Regel verletzt:** `sed` zweimal nur zum Lesen und `awk` einmal zum Prüfen der Zeilenlänge benutzt, obwohl der Auftrag beides ausschließt; geändert wurde damit nichts.
