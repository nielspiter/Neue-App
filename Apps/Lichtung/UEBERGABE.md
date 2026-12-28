# Übergabe Lichtung (Projekt „speicher“, Konto 2)

Chat „1 App-Programmierung › Handy-Speicher aufräumen“ · Zweig `claude/speicher-leitbild` (von hebc7k) · Koordination auf `cznay1`
(koordination/projektseite/projekte/speicher.json, entscheidungen/speicher.md, HUERDEN.md).

## Stand 28.12.2026 (Funktion FM1, FM2; ohne Mac geschrieben, CI und Gerät stehen aus)
- **Große Videos verkleinern** (`Engine/VideoShrinker.swift`, `Views/ShrinkSheet.swift`): `ShrinkJob.save()` ist die einzige Stelle, die ein Original zum
  Löschen freigibt, und erst nach geprüfter Sicherung (`VideoFacts.keeps`: Bildspur bis zum Ende wirklich entschlüsselt, Bilder über die ganze Länge verglichen,
  Auflösung, Länge, Ton, Datum, Ort, Alben) und nur, wenn das Original seither nicht geändert wurde. `LibraryStore.replace` sieht direkt vor der
  iOS-Rückfrage nach, ob es die neue Fassung noch gibt; bleibt das Original, sagt die App, dass beide da sind (`bothKept`). `removeCopy` löscht
  die neue Fassung nur, solange es das Original gibt. Gratis-Grenze: `mayReplace` vor dem Verkleinern. Gelöscht wird weiter nur über
  `LibraryStore.delete`. Am Gerät ungeprüft: lange, HDR- und Hochformat-Videos (im Zweifel „nicht verkleinert“, das Original bleibt).
  Die Bilanz zählt nur den Unterschied. Zeitlupe, Kino-Modus, räumliche und nur in iCloud liegende Videos bleiben außen vor.
- **Bereich „Unscharf“** (`AreaKind.blurry`, `Engine/BlurCheck.swift`): zählt nicht zur großen Zahl, nie vorgewählt. Schwelle 0,34 an 1.323 Bildern
  nachgerechnet; nicht höher setzen, das nächste scharfe Bild lag bei 0,41. Höchstens 20 Sekunden je Durchsicht, Ergebnis je Bild gemerkt.
- `ReportArchive.version` = 3.

## Stand 27.12.2026 (siebter Durchgang, F1–F5, E1–E6, G1) – ZUERST LESEN
- **Farben je Bereich fest** (`LStyle.tone(_:)`), nicht nach Rang. `SpaceBand.selected` macht den gewählten Abschnitt höher.
- **Leerer Bereich**: `EmptyArea` + `EmptyFoot` (`Style/EmptyPage.swift`). Der Hauptknopf führt über `StartView.next` nur zu einem Bereich, nie zum Löschen.
- **Kein `TabView` mehr** (`RootView.main`): Seiten entstehen beim ersten Öffnen und bleiben dann stehen.
- **Kleine iPhones** (Höhe unter 700, `LStyle.isShort`): Bezahlseite ohne Bilder, Start mit niedriger Vorschau, Bordkarte als `BoardingStub`.
- **Fotos** löst der fertige Zustand aus (`ShotCurtain`): neue Ansichten mit `.shotReady(...)` melden, sonst hebt sich der Vorhang erst nach 12 s.
  `-shotState areaEmpty` leert nur den gezeigten Bereich.
- **Eigene Wahl bleibt nach Rückgängig** (`choose` ändert auch `passHistory`); Verschontes zählt nicht in `proposal`. `ReadingCache.version` = 9.
- Garantie und Gültigkeit über Monate oder Jahre werden nie als „vorbei“ vorgeschlagen (`ExpiryParser`).
- **„Deine neuesten Bilder bleiben“** (`StartView.newest`) zeigt nie Vorgeschlagenes, Vorgemerktes oder „zum Prüfen“ und füllt nicht mit älteren auf.
- **Seiten bleiben stehen**: `.task` läuft nur einmal. Was bei jedem Besuch zu prüfen ist, an `.task(id:)` hängen (`MeView.isShown`).
- **Tests** geben `LibraryStore` immer `folder: ownFolder` mit (`Tests/TestOrdner.swift`), sonst schreibt ein früherer Test verspätet in den laufenden.
- **Dateien früherer Fassungen** berechnen `ReportArchive.old` und `ReadingCache.old` selbst; beim Erhöhen der Fassung ist nichts nachzutragen.
- **Zahl nach „Sommer“, „Anfang“, „Vignette“** (`ExpiryParser.season`) zählt nur ohne Einheit und höchstens zehn Jahre voraus als Jahr.
- **Striche** gelten in `SureRule` nur zwischen zwei Orten und vor einer Uhrzeit als verstanden, sonst „zum Prüfen“ (Zufallslauf 28.12.2026).
- **Verdeckte Hauptseiten** brauchen `.hiddenWithItsPage()` im `NavigationStack`; `accessibilityHidden` außen herum wirkt dort nicht.
- **Gezeichnete Screenshots** (`ExpirySafetyTests`): im Simulator rund 15 s je Bild, darum sechs. Alle mit `TEST_RUNNER_LICHTUNG_ALLE_BILDER=1`.
- Bleibt nur Verschontes (`StartView.reviewed`), gilt der Start als aufgeräumt; die Zeile dorthin bleibt.

## Stand 27.12.2026 (sechster Durchgang, Nachprüfung N1–N3, K1–K7)
- **„Doch behalten“** läuft über `LibraryStore.rescue`, nicht über `keep`: Es gilt auch in allen Ständen von `passHistory`.
- **„Sicher vorbei“ nur bei höchstens einer Strecke** (`SureRule.isOneWay`): nach dem Ziel darf kein Ort mehr folgen. Neue Orte auch in `sameTown` eintragen.
- **Monat mit zweistelligem Jahr** („12/27“, „Dez 27“) zählt in `ExpiryParser.furthestDay`. `ReadingCache.version` = 5: Screenshots werden einmal neu gelesen.
- **Abgewählt bleibt abgewählt**: `Choices.spared` (Kopien, sichere Tickets). Neue Felder in `Choices` immer mit nil möglich, sonst gehen alte Entscheidungen verloren.
- **Kopien**: Die Fassung im Album bleibt (`DuplicateGroup.albumsFirst`), Favoriten gehen vor. Reihenfolge im offenen Durchgang: `LibraryReport.steady`.
- **Fotos**: `-shotDialog`, `-shotPicked`, `-shotMarked`, `-startTab marked`; `klein` in `screenshots.txt` wechselt auf das kleine iPhone.

## Stand 24.12.2026 (vierter Durchgang)
- **Vorbei erst nach einem vollen Tag Abstand** (`ExpiryFinding.isOver`): Nachtflug, Konzert nach Mitternacht, andere Zeitzone.
- **Letzte Prüfung** (`DeletionGuard`) stoppt Favoriten und Behaltenes jetzt in jedem Bereich, auch bei alten Screenshots und Videos.
- **Serienaufnahmen** (`LibItem.isBurst`) sind in der Fotos-App ein Stapel: nie Kopie, nie schwächeres Bild, im Durchgang steht es dabei.
  `ReportArchive.version` = 2.
- **Abfrage der Mediathek** nur noch über `SystemPhotoSource.fetchOptions()`; Zählen und Durchsehen müssen dieselbe benutzen.
- **Neuer Tag**, während die App offen ist: `LibraryStore.dayChanged` (Abgelaufenes, Gratis-Zähler, Monat des Durchgangs).
- **Schrift** IBM Plex Sans (`Resources/Fonts`, SIL OFL 1.1, `LType`): in den Kern über `theme.typeface`. Systemschrift nur noch in gezeichneten Beispielen.
- **Wiederherstellen** über `restorePurchases()` mit Antwort (`RestoreNote`); Mitteilung vor Testende sagt nicht mehr „morgen“.
- Tests: `VierterDurchgangTests`. Ohne Mac geschrieben, der erste CI-Lauf steht aus, ebenso neue Bildschirmfotos mit der neuen Schrift.

## Stand 22.12.2026 nachts (Zugang 2, dritter Durchgang nach „Lauf 2“)
- **„Sicher vorbei“ ist umgedreht** (`Engine/SureRule.swift`): nicht mehr „kein verdächtiges Wort gefunden“, sondern „alles verstanden“. Sicher ist nur eine
  Bordkarte mit genau einer Flugnummer oder ein Ticket mit Sitzplatz, mit genau einem benannten Tag, und nach dem Streichen aller bekannten Angaben darf kein
  Buchstabe und keine Ziffer übrig bleiben. Neue Wörter in `labels` nur, wenn sie nichts über Dauer, Gültigkeit, Preis, Umbuchung oder Rückweg sagen können.
  Folge: wenige sichere Treffer, der Rest steht unter „Zum Prüfen“ und ist nie vorgewählt. Tests: `GegenbeispieleTests` (75 Gegenbeispiele, jede dritte Zeile
  an jedes klare Ticket gehängt). Nach Änderungen `ReadingCache.version` erhöhen.
- **Steht irgendwo im Bild ein Tag in der Zukunft** (`ExpiryParser.furthestDay`), wird der Screenshot nirgends zum Löschen angeboten.
- **Formensprache „Fläche ist Speicherplatz“** (`Style/Page.swift`, `Style/SpaceField.swift`, seit 25.12.2026): jede Seite ist `LPage`; Flächen im Feld
  rechnet `SpaceLayout`. Neue Seiten nur damit bauen; Ränder, Radien und Farben stehen in `LStyle`.
- **Akzent**: Fläche #1D7CF2, Knopf und blaue Schrift #1167D6, dunkel #4C9AFF.
- **Am Kern vorbei, weil er nicht geändert wird:** eigene Begrüßung (`IntroView`, Schlüssel `core.stage`, geprüft in `EinstiegTests`) und eigenes „Ich“
  (`MeView` statt `CoreSettingsView`). Kommt im Kern ein neuer Pflicht-Eintrag dazu (Abo, Datenschutz, Hilfe), muss er in `MeView` nachgezogen werden.
  Die Bezahlseite ist die eigene (`SaldoPaywall`), der Kauf läuft über den Kern.
- **Durchgang:** `LibraryStore.passHistory` (Rückgängig) ist nach jedem Löschen leer. Wird Vorgemerktes in der Fotos-App zum Favoriten, fällt es vom Stapel.
- Braucht weiter den Inhaber: Name, Anschrift, Support-E-Mail auf den Webseiten.

## Stand 22.12.2026 abends (Zugang 2, zweiter Durchgang nach der Nachprüfung)
- Grundlage: `koordination/pruefung-apps/nachpruefung/Lichtung.md` (cznay1), Fehler 1–17, Gestaltung 1–6. Code 933b70cbf: App-Auftrag im CI-Lauf 51036452343 grün (92 Logik-Tests, 3 UI-Tests; die von Hand mitgestarteten Kern-Tests bekamen keinen Mac, der Kern ist unverändert), Bilder: Lauf 51011918367 (37 Bilder, alle durchgesehen).
- **Grundregel:** im Zweifel nicht vorschlagen und nie vorwählen.
- **Zwei Fassungen des Berichts:** `LibraryStore.base` = Ergebnis der Durchsicht, `report`/`shown` = `base.applying(choices)`. Entfernen und ergänzen nur
  in `base`, entscheiden nur über `keep`, `mark`, `choose`, `keepSeries`, `restore` (→ `Choices`, gemerkt unter `lichtung.choices`). So gilt jede
  Entscheidung in allen Bereichen. Ansichten merken sich keine eigene Wahl mehr.
- **Eine letzte Prüfung** vor jedem Löschen: `DeletionGuard.check` mit `motifs` (Serie + Kopien verbunden, bleibt auch nach dem Löschen stehen).
  Aus Vorschlägen nie das letzte Bild eines Motivs, nie Favorit oder Behaltenes. Durchgang: bliebe nichts übrig, fragt die App (`WipeWarning`).
  Zufallstest: `ReihenfolgenTests.testNoOrderOfStepsRemovesTheLastPhoto`. Neue Lösch-Wege dort als weiteren Schritt eintragen.
- **Größen:** nur öffentliche Schnittstellen, ohne Netz (`PhotoSource.swift`). Alles startet geschätzt; gemessen werden Videos und Vorschläge
  (je 90 s, `dateien-v1.plist` merkt Gemessenes). `ByteSum.isEstimate` → `Fmt.size` schreibt „ca.“. Nie `Fmt.bytes` für Größen aus der Mediathek.
- **Kopien:** Vorauswahl über Vorschaubild, Entscheidung nur über SHA-256 des ganzen Inhalts. **Serien:** jedes Bild muss allen anderen ähneln.
- **Rechenregel:** `LibraryReport.sum(_:)`/`proposed`: ohne große Videos, ohne ungelesene Screenshots, jedes Bild einmal. Start, Balken, Zeilen und Bilanz.
- **Letzte Durchsicht** ist beim Start sofort da (`ReportArchive`), erneuert wird im Hintergrund. Bei Änderungen am Aufbau `version` erhöhen.
- **Sprache:** Kern-Texte der App-Sprache kommen über `CoreStrings` in `texts:`; beim Wechsel entsteht `CoreServices` neu. Im Kern fehlt: Datum/Zahlen in der
  App-Sprache (APP.md, Wunsch 4a). Bis dahin steht bei gemischter Sprache kein Abbuchungsdatum, sondern „erst danach“.
- Am Gerät ungeprüft: Dauer bei großer Mediathek (Vorschaubilder aller Fotos, Prüfsummen), nur in iCloud liegende Bilder, echte Tickets, Preise von Apple,
  Mitteilung antippen → Durchgang.
- Braucht Inhaber: Name, Anschrift, Support-E-Mail auf Datenschutz- und Hilfeseite.

## Stand 22.12.2026 (Zugang 2, Umsetzung der Prüfung)
- Umgesetzt: P1–P8 und D1–D6 aus `koordination/pruefung-apps/Lichtung.md` und `design/Lichtung.md` (cznay1). CI grün: Lauf 50960147661 (65 Logik-Tests, 2 UI-Tests), Bilder: Lauf 50960683259.
- **Löschen** geht nur über `LibraryStore.delete`: Gratis-Grenze → `DeletionGuard.check` (bleibendes Bild noch da? kein neuer Favorit?) →
  iOS-Rückfrage → `PhotoLibraryServing.delete` gibt zurück, was wirklich weg ist. Bilanz und Zähler nur daraus. Nie an dieser Stelle vorbei löschen.
- **Mediathek-Abgleich:** Beobachter + `refresh()` bei jeder Rückkehr. `sync` nimmt Gelöschtes und neue Favoriten heraus; neue Bilder → neue Durchsicht.
- **Ablauf-Erkennung:** nur ein Datum neben Flug-/Einlass-/„gültig bis“-Wort ist „sicher“. Neue Wörter in `ExpiryParser` immer mit Beispiel in
  `Tests/ExpirySafetyTests.swift`, danach `ReadingCache.version` erhöhen.
- **UI-Test mit echten Bildern:** `UITests/EchteMediathekUITests.swift` legt Bilder in der Simulator-Mediathek an (`Engine/UITestSupport.swift`, nur DEBUG).
- Bewusst anders als im Designbericht: Die Summe heißt „Gelöscht“, nicht „Frei“ (Entscheidung 15.12.: Dateigröße ist nicht freier Speicher, 30 Tage „Zuletzt gelöscht“).
- Am Gerät ungeprüft: Mediathek mit „iPhone-Speicher optimieren“, sehr große Mediathek (Dauer), Schwellen für Serien und Augen an echten Fotos,
  20 echte fremde Screenshots.

## Stand 14.12.2026 21:20 Wien (Teil 1)
- Entwürfe v1: Apps/Lichtung/entwuerfe/ (lichtung-entwuerfe.json, auswahl.html, bilder/, bewertung.md, werkzeug/build.py+render.js zum Neu-Erzeugen).
  Zweitbewertung blind fertig (Mittel in bewertung.md). Platz 1: Stil Kontaktbogen; Start = V5 + MB-Maßstab aus V2, Ich = V5, sonst V2.
- Ablauf-Erkennung: Sources/Engine/ExpiryParser.swift + Tests/ExpiryParserTests.swift.
- Bau der Testversion: lief bei Übergabe als Unter-Agent von Teil 1 (Ergebnis siehe Abschnitt Bau unten bzw. git log / CI-Läufe des Zweigs).
- Offen: (1) Astra-Entwürfe abholen (docs/qualitaet/gegenlesen/ auf cznay1, Name frage-design-lichtung-entwurf-1), HTML rendern nach
  Apps/Lichtung/entwuerfe/astra/, (2) Astra-Bewertung aller Entwürfe blind (Auftrag design-lichtung-auftrag.md, ≤ 16 Bilder je Lauf, Zeile in anfrage.txt),
  bis 3 Runden, Ergebnis abstimmung.md, Platz 1 ggf. tauschen (Stil zentral in Sources/Style.swift), (3) CI grün machen, TestFlight (1×/Tag),
  (4) Übersetzungen gegenlesen lassen, (5) Lichtung in scripts/aktive_apps.txt + docs/VARIANTEN.md: bei der Steuerung beantragt (Meldung), nicht selbst ändern.

## Stand 19.12.2026 ~10:05 Wien (Konto 2, Teil 4)
- Nichts Neues zu bauen: Konto-1-Chat hat FotoSaldo am 18.12. fertig gemacht (siehe unten). Einziger Blocker bleibt der App-Eintrag in App Store Connect (Niels).
- Stündlicher Wecker Konto 2 (trig_012ujHAPivswSKgX2ycCndVr, Ziel war „bis 16.12. 9:00“) lief weiter und hatte sich 102-mal aufgestaut → abgeschaltet
  (enabled=false, nicht gelöscht). Besitzer ist jetzt der Konto-1-Chat.

## Stand 18.12.2026 ~19:15 Wien (Konto 1) – ZUERST LESEN
- FERTIG bis auf den Upload: CI grün (Lauf 50350338063, 35 Tests), Lichtung in scripts/aktive_apps.txt NUR auf diesem Zweig.
  TestFlight-Lauf 50260265847: ARCHIVE SUCCEEDED, Upload „Error Downloading App Information“ = App-Eintrag fehlt in App Store Connect
  (App-ID com.nielspiter.lichtung ist angelegt). Aufgabe für Niels: cznay1 koordination/projektseite/fragen/speicher-appstoreconnect.json,
  FUER_NIELS_AM_ENDE.md Abschnitt „speicher“. Sobald angelegt: `gh api -X POST repos/nielspiter/neue-app/actions/workflows/testflight.yml/dispatches -f ref=claude/speicher-leitbild -f inputs[app]=Lichtung`.
- BEGRUENDUNG.md (je Bildschirm, Alternativen, Blindprüfung R1 6/10 → R2 7/10), VORSTELLUNG.md, STORE.md (8 Sprachen) fertig.
- Neu: Sources/Views/DockInset.swift (Fußleisten lagen hinter der Kern-Leiste; Befund an Steuerung gemeldet), farbige Beispielbilder,
  gesperrte Knöpfe grau. Astra wird nicht mehr abgewartet (Inhaber 17.12.).
- Mac-Warteschlange: wartende Aufträge werden nach ~15 min abgebrochen → `rerun-failed-jobs` und erneut warten.
- Offen für Fassung 2: Video verkleinern, eigene Menü-Symbole/Illustration, ggf. Akzent Kobalt (BEGRUENDUNG A3).

## Stand 15.12.2026 ~04:10 Wien (Teil 4, Wecker 1) – ZUERST LESEN
- ASTRA-GUTHABEN LEER: alle Konzept-Gegenlesen-Läufe seit 02:27 UTC scheitern mit 429 insufficient_quota → an Steuerung gemeldet
  (koordination/meldungen/an-steuerung.md). Astra-Aufträge frage-prio-design-lichtung-v2-1 / frage-logo-fotosaldo-1 bleiben in anfrage.txt und
  werden nachgeholt, sobald es geht (Ergebnisdateien prüfen). Keine Läufe starten, solange das Guthaben leer ist.
- SYMBOL vorläufig: blinder Claude-Prüfer Platz 1 S2 = C2 Waage (27 Pkt., marke/symbole-fotosaldo/bewertung-runde1-claude.md); verbessert als C2b
  (weißer Grund, dicker Azur-Balken, großes Foto links unten, 3 Screenshot-Kacheln rechts, schwarzer Drehpunkt) → icon_motif.py neu, AppIcon icon.png
  erzeugt (scripts/make_icon.py ... "#FFFFFF" "#F6F7F9" icon_motif.py). Runde 2 mit Astra offen.

## Stand 15.12.2026 ~03:45 Wien (Teil 4) – ZUERST LESEN
- Umbau nach Platz 1 FERTIG (alles ungebaut): BalanceView = Auszug (Kopf „Gelöscht“, Posten −MB aus DeletionResult.lines, „Kann noch weg“ =
  remaining, Karte „Noch 30 Tage zurückholbar“ + Weg + Fotos öffnen, 6-Monats-Säulen, „tatsächlich frei: nicht gemessen“); ExpiredView = Karten je Art,
  Kreis rechts, „Datum im Bild erkannt · MB“, Alle wählen, Hinweis iOS/30 Tage/iCloud über großem Knopf „N löschen · MB“; PassView = Monat, „noch N von M ·
  K gesehen“, Bild mit Chips, Pillen ← Weg / Behalten →, Weg-Stapel „vorgemerkt – noch nichts gelöscht“; MeView = Gratis-Karte „114 von 150 frei“,
  FotoSaldo Voll mit Jahr/Monat-Kacheln, Verlängerungstext, Abo verwalten; Serie „Alle behalten“ (LibraryStore.seriesKept, dauerhaft).
- Astra-Hinweis erledigt: proposedBytes zählt jedes Bild nur einmal (+ Tests). passKept-Init-Reihenfolge korrigiert (Observable-Init).
- Entwurfs-Frage koordination/projektseite/fragen/speicher-entwuerfe-v2.json (cznay1) gepusht, projekte/speicher.json nachgezogen.
- OFFEN: Astra frage-prio-design-lichtung-v2-1 + frage-logo-fotosaldo-1 (noch keine Ergebnisdatei; Gegenlesen-Lauf lief 02:13 UTC); Symbol-Runde 2;
  Bau-Liste (Lichtung nicht in scripts/aktive_apps.txt). Datenschutzsätze auf „lädt nichts hoch“ umgestellt. fileSize per KVC = Hürde.

## Stand 15.12.2026 ~04:45 Wien (Ende Teil 3) – ZUERST LESEN
- Seit 04:15 erledigt (ungebaut): StartView im Saldo-Aufbau (große Zahl Summe inkl. Videos + Hinweis Dateigröße≠frei, Saldo-Balken, Gruppen
  start.group.safe/check/big in lCard, Buchungszeilen „−MB“, Vorschaubilder bei Abgelaufen, schwarzer Hauptknopf); SeriesDetailView als 3er-Raster
  „Welches bleibt?“ (series.ask/ask.why/keepBadge, Messwerte als Karte darunter; hero/rest entfernt). Texte 8 Sprachen ergänzt, check_strings grün.
- Videos: schon ohne Vorauswahl (passt). OFFEN beim Umbau: BalanceView (Auszug-Posten −MB, „Kann noch weg“, 6-Monats-Balken, Zuletzt-gelöscht-Karte in ac2),
  ExpiredView-Zeilen als Karte mit Grund „Datum im Bild erkannt“ + iCloud-Hinweis über dem Knopf, PassView (Pillen „← Weg“/„Behalten →“, „vorgemerkt – noch
  nichts gelöscht“), MeView (Gratis-Zähler „114 von 150 frei“ + Jahr/Monat-Kacheln + Verlängerungstext/Links), „Alle behalten“ in Serie (braucht Speicher-Funktion).
- Astra: frage-prio-design-lichtung-v2-1 und frage-logo-fotosaldo-1 stehen in anfrage.txt (cznay1), ein Gegenlesen-Lauf wartete (02:10 UTC); keinen parallel starten.

## Stand 15.12.2026 ~04:15 Wien (Teil 3) – ZUERST LESEN
- DESIGN Fassung 2 (DESIGN_STANDARD 23:25): Astra-Entwürfe gerendert (entwuerfe/astra/ Original, v2/astra/ im Projektstil), Claude neu (Markenidee „Saldo“,
  3 Grundstile, 7×2 Varianten, v2/claude/, Werkzeug werkzeug/v2_claude.py + v2_astra_reskin.py + v2_tafeln.py + render_v2.js). Fassung 1 → entwuerfe/alt/.
- Blinde Tafeln v2/tafeln/ (Schlüssel v2/schluessel.json). Claude-Unter-Agent blind: Grundstil G1 „Saldo Karten“, Platz 1 Start c2, Abgelaufen c1, Serie c2,
  Durchgang c1, Bilanz c1, Videos c1, Ich c1 + Übernahmen aus Astra (Liste in entwuerfe/abstimmung.md, Abschnitt Fassung 2).
- Astra blind: frage-prio-design-lichtung-v2-1 (cznay1 anfrage.txt) OFFEN → Ergebnis docs/qualitaet/gegenlesen/frage-prio-design-lichtung-v2-1.md abholen,
  mit Schlüssel auflösen, Summe mit Claude bilden, ggf. Runde 2 (Erwiderung).
- Stil zentral umgestellt (Sources/Style/Style.swift: #F6F7F9, Karten weiß, SF Pro leicht, Azur #1D7CF2, Pillenknöpfe, Kreis-Auswahl, Chips statt Stempel,
  lCard()/lEdge() neu; dicke Rahmen in Views → lEdge()). UNGEBAUT. Offen: Bildschirm-AUFBAU nach Platz 1 umbauen (StartView → Saldo-Kontoauszug mit Gruppen
  Sicher weg/Kurz prüfen/Groß + gestapeltem Balken; SeriesViews → 3er-Raster „Welches bleibt?“ mit Grund je Bild + „Alle behalten“; BalanceView → Auszug
  mit Posten −MB + 6-Monats-Balken; Videos ohne Vorauswahl; Ich: Gratis-Zähler „114 von 150 frei“ + Jahr/Monat-Kacheln + Verlängerungstext/Links).
- Übersetzungen: sprachen-lichtung-1 eingearbeitet (4 hohe + mittlere Punkte), check_strings grün. Annahme pt-PT/es-ES.
- SYMBOL: 4 Claude-Ideen marke/symbole-fotosaldo/ (C1 Auszug, C2 Waage, C3 Minus-Karte, C4 Säulen; Schlüssel S1–S4 in schluessel-runde1.txt),
  Astra frage-logo-fotosaldo-1 OFFEN (bewertet blind + entwirft ≥ 3 SVG). Danach Runde 2: alle blind (Claude-Prüfer + Astra), Sieger als AppIcon (icon_motif.py ersetzen).
- Astra-Hinweise (technisch, offen): fileSize per KVC (LibraryScanner.fileSize, abgesichert) als Hürde App-Review; Bereiche können sich überschneiden →
  Startsumme nur über eindeutige Bilder bilden (prüfen!); Datenschutzsatz „lädt sie nicht hoch“ statt „nichts verlässt das iPhone“.
- Bau-Liste: Lichtung weiterhin NICHT in scripts/aktive_apps.txt (cznay1, hebc7k) → kein Swift-Bau.

## Stand 15.12.2026 ~03:10 Wien (Ende Teil 2) – ZUERST LESEN
- NAME ENTSCHIEDEN: **FotoSaldo** (Claude+Astra 32 Pkt., marke/abstimmung-name.md). Anzeigename + Texte 8 Sprachen umgestellt, check_strings grün. Intern bleibt „Lichtung“.
- NEU DA auf cznay1 (noch NICHT verarbeitet): docs/qualitaet/gegenlesen/frage-design-lichtung-entwurf-1.md (Astra-Entwürfe → rendern nach entwuerfe/astra/,
  blinde Bewertung ≤ 16 Bilder/Lauf), sprachen-lichtung-1.md (Übersetzungsbefunde einarbeiten, check_strings).
- NEUER DESIGN-STANDARD (auftraege.md 23:25/23:35, koordination/DESIGN_STANDARD.md, Vorrang): weiß/kühl-hell wie Cal AI, feine Karten, SF Pro, eine eigene Akzentfarbe.
  Unser „Kontaktbogen“ (Papiergrau, keine Karten, Monoschrift) muss überarbeitet werden → Sources/Style/Style.swift + Entwürfe; mit Astra-Entwürfen zusammen neu bewerten.
- Symbol zu FotoSaldo fehlt (marke/symbole/ sind Lichtung-Ideen): neue Runde Claude + Astra.
- Bau-Liste: Lichtung weiterhin NICHT in scripts/aktive_apps.txt → kein Swift-Bau. Bitte steht (an-steuerung.md).
- Videos 40/75, Nachbesserung bei 40 erledigt (entwuerfe/abstimmung.md).

## Stand 14.12.2026 ~22:10 Wien (Teil 2)
- Bau-Liste: „Lichtung“ steht noch NICHT in scripts/aktive_apps.txt (cznay1, hebc7k, eigener Zweig) → kein Swift-Bau möglich; Bitte vom 21:45 an die Steuerung steht.
- Astra: Entwurfsauftrag frage-design-lichtung-entwurf-1 noch ohne Ergebnis (Konzept-Gegenlesen läuft, ein Lauf wartet; keinen weiteren starten).
- Neu gestellt (cznay1, anfrage.txt): frage-name-lichtung-1 (internationaler Name, Regel 19:50 – „Lichtung“ fällt als deutscher Name durch) und
  sprachen-lichtung-1 (245 Texte × 8 Sprachen gegenlesen, eingabe/sprachen-lichtung-texte.md).
- Eigene Namensliste: Apps/Lichtung/marke/namen-claude.md (Platz 1 Fewer, 2 Tria, 3 Ordo). App-Store-Abfrage hier gesperrt.
- NAME: Astra Runde 1 da (Kadruno, FotoRondo, FotoSaldo); blinde Runde 2 (15 Namen) als frage-name-lichtung-2 gestellt; Claude-Wertung marke/abstimmung-name.md (1 Fewer/Tria 16). Nach Astra-Antwort: Summe bilden, Sieger übernehmen (InfoPlist 8 Sprachen, Texte, Symbol).
- VIDEOS: 40 Auswertungen + ZUSAMMENFASSUNG.md in docs/leitbild/videos/Lichtung/ (cznay1) → Nachbesserung bei 40 erledigt (entwuerfe/abstimmung.md; „dauerhaft behalten“ in LibraryStore eingebaut, ungebaut). Nächste Nachbesserung bei 45/75 und sobald Bildschirm-Katalog vorliegt; Fassung 2: Video-Verkleinern. Zusatzmodell qa/frei_llm.py hier nicht erreichbar.
- Video-Nachtrag Variante C (SOLL.md 23:40) in docs/leitbild/videos/auftraege.md (cznay1): +10 Cleanup, 4 Swipewipe, 6 AI Cleaner; Ablage docs/leitbild/videos/Lichtung/ (noch leer). Nach Auswertung: Nachbesserung gegen Bildschirm-Katalog (abstimmung.md).
- Astra-Warteschlange: anfrage.txt hat ~94 offene Zeilen, Lauf nimmt 8; Lichtung-Entwurf an Platz 19.
- SOLL.md Abschnitt 15 „Marke und Gestaltung“ + 3 Symbol-Entwürfe (marke/symbole/, uebersicht.png).
- Nächste Schritte: Ergebnisse frage-design-lichtung-entwurf-1 / frage-name-lichtung-1 / sprachen-lichtung-1 abholen; Entwürfe rendern → entwuerfe/astra/,
  blinde Bewertung (≤ 16 Bilder je Lauf); Name blind gemeinsam wählen, dann in Texten/Recipe/Symbol übernehmen; Übersetzungsbefunde einarbeiten;
  sobald Bau-Liste: Push ohne [skip ci], CI grün, TestFlight.

## Bau der Testversion (14.12.2026, Unter-Agent von Teil 1)
- Gebaut (Commit 1fd29ccc): App-Ordner nach Vorlage Restlos, nur eigene Dateien. PhotoKit (voll + begrenzt), Vision auf dem Gerät:
  Texterkennung (8 Sprachen) + ExpiryParser → Abgelaufen; Serien (≤ 10 s + Bild-Merkmale Rev. 2, bestes Bild nach Augen offen,
  Gesichtsqualität, Schärfe = Laplace-Varianz) mit Grund-Etiketten; exakte Duplikate (gleiche Pixel + Dateigröße + Abstand ≈ 0);
  große Videos (≥ 100 MB); echte Dateigrößen (PHAssetResource fileSize, abgesichert). Löschen nur über performChanges/deleteAssets
  (iOS-Rückfrage), danach Bilanz mit „Zuletzt gelöscht 30 Tage“ und Weg in 4 Schritten. Durchgang: Monat wischen, „noch N“,
  Weg-Stapel gesammelt löschen. Ich: ruhiges Profil (Sprache 8 + „Wie das iPhone“, Monats-Erinnerung am 1. 9:00, Fotozugriff,
  Gratis-Zähler 150/Monat) + CoreSettingsView; Grenze erreicht → ruhiges Blatt, Kauf über die Bezahlseite des Kerns.
  Abos lichtung.premium.yearly 19,99 € / monthly 2,99 €, kein Wochenabo. Demo `-seedDemo YES` (2,4 GB, Bordkarte VIE→BER 3.11., 418-22,
  Konzert 12.5.), screenshots.txt, Stil zentral in Sources/Style/Style.swift, Symbol (icon_motif.py), docs/lichtung/privacy+support.
- Tests: ExpiryParserTests + LichtungTests (Megabyte-Format, Gratis-Zähler, Serien-Bildung, bestes Bild, Duplikate, Schärfe, Demo-Summe, Bilanz).
- check_strings: grün (244 Schlüssel × 8 Sprachen, keine Datenschutz-Warnung).
- CI-Lauf 49338829459: grün, aber **Swift nicht gebaut** („Zu bauen: []“), weil Lichtung nicht in scripts/aktive_apps.txt steht.
  Das Eintragen wurde dem Unter-Agenten verwehrt (scripts/ nicht ändern). Sobald die Steuerung „Lichtung“ dort einträgt, baut der nächste
  Push ohne [skip ci] die App; Kompilierfehler sind dann wahrscheinlich und müssen in 1–3 Runden behoben werden.
- Offen zusätzlich: Schriften Geist/Geist Mono nicht eingebunden (Systemschrift + Monospace); Einmalkauf 34,99 € aus SOLL.md nicht gebaut;
  Kern-Texte (Bezahlseite, Profil-Blöcke) nur DE/EN; Wünsche an den Kern in APP.md.

## Stand 14.12.2026 (Beginn)
- Erledigt: Branchenführer (Cleanup), Recherche (`LEITBILD-RECHERCHE.md`), `LEITBILD.md`, `SOLL.md`, `APP.md`.
- Läuft: Video-Auftrag (docs/leitbild/videos/auftraege.md, Ordner Lichtung), Astra-Entwurfsauftrag (anfrage.txt auf cznay1).
- Nächstes: eigene Entwürfe (5 Grundstile, 7 Bildschirme × 5 Varianten, HTML) → Apps/Lichtung/entwuerfe/, Stilregister, Entwurfs-Frage;
  dann gemeinsame Bewertung mit Astra, Platz 1 bauen (App-Ordner nach docs/NEUE_APP_HINZUFUEGEN.md, nur eigene Dateien).

## Meilensteine (Schätzung)
Soll 15.12. · Entwürfe+Astra 16.12. · Testversion 19.12. · 8 Sprachen+TestFlight 21.12. · Rückmeldung 30.12. · Texte/Hürden/Ja 8.1.2027 · App Store 15.1.2027
