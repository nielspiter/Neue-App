# Übergabe Handfest → „Angebote & E-Rechnung“ (Bau-Chat, Konto 2) · Stand 14.12.2026

Auftrag (Steuerung Konto 2, 14.12.): Umbau von Handfest zu „Angebote & E-Rechnung“ nach `docs/LEITBILD_VERFAHREN.md`
(Tabelle Nr. 9, Zweig `claude/project-thread-cznay1`): Branchenführer bestimmen und erforschen, `Apps/Handfest/LEITBILD.md`,
Soll mit Kernfunktionen und Menüführung des Branchenführers, eigenes Aussehen, Entwurfsseite (Design-Artifact) mit Platz 1–4
je Bildschirm, danach mit Platz 1 als vorläufiger Wahl bauen (Vorbild: Fangbuch, Zweig `claude/fangbuch-leitbild`,
`Apps/Fangbuch/entwuerfe/`). Zielgruppe: Handwerker und Kleinbetriebe; E-Rechnung (XRechnung; ZUGFeRD nicht gebaut), Normen aus
öffentlichen Quellen belegen; steuerliche/rechtliche Zusagen sind FRAGE an den Inhaber.

Arbeitszweig: `claude/handfest-erechnung` (von `claude/project-thread-hebc7k`). Commits nur mit `[skip ci]`.

## Stand 24.12.2026, Build 21 (noch nicht gebaut) – NEUESTER STAND
- Tests: `Tests/FeinschliffTests.swift`. Schrift: `Sources/AppFont.swift` (immer `.app(…)` statt `.font(.body)`). Kern-Texte in Sie-Form: `Sources/CoreTexts.swift`.
- `BillingStore.today` ist der Tag für alles („überfällig“, „heute“); `refreshDay()` läuft beim Öffnen und um Mitternacht. Daten liegen auf 12 Uhr (`Day.noon`).
- „Alle Daten löschen“ steht gesammelt in `AppReset`. Nebeneinander/untereinander bei großer Schrift: `SideBySide`.
- `Planner.swift`, `QuoteReader.swift` und ihre Texte sind weg (Reparatur-App von früher, nirgends mehr sichtbar).

## Stand 22.12.2026, Build 20
- Unabhängige Vorprüfung P9–P16 und kleinere Funde behoben, Tests `Tests/VorpruefungTests.swift` und `Tests/BlattTests.swift`.
- Regeln im Speicher: Abschläge zählen nur gesendet und nicht storniert; nach der Schlussrechnung geht kein Abschlag mehr raus.
  Kopie einer stornierten Rechnung tritt an ihre Stelle. Zahlung sperrt. „Kleinunternehmer“ umschalten zieht Artikel, Angebote
  und Entwürfe mit. Was erlaubt ist, sagt `BillingStore.rights(for:)`; wohin „Senden“ führt, sagt `SendSituation`.
- Gesendete PDF und XML liegen unverändert in Application Support/Handfest/Gesendet (`SentArchive`).
- Unlesbare Datei: je Fall eine Kopie `handfest-billing.gesichert[-n].json`, Hinweis oben in der App (`StorageNotices.swift`).
- Offen beim Inhaber: Platzhalter auf der Datenschutzseite; Übergang Abschlag mit Steuer → Kleinunternehmer dem Steuerberater zeigen.

## Stand (14.12.2026, Teil 2)
- Teil 1 erledigt: `LEITBILD.md`, `SOLL.md`, Entwürfe Satz A/B, Rangliste, Entwurfsseite
  **https://claude.ai/artifact/3QgzBoV8aDph2KFRJavBgA** (Konto 2; sonst `entwuerfe/auswahl.html`), Rechenlogik + XRechnung + Tests.
  **Platz 1 (vorläufige Wahl):** Start-A1 · Rechnung-B1 · Leiste-B1 · Angebote-A1 · Senden-B1 · Mehr-A1 · Gesamtbild-A1.
- **Teil 2 gebaut (nicht kompiliert, kein Mac/CI-Lauf):** Bauplan Schritte 1–10 umgesetzt.
  - Speicher `Sources/Billing/BillingStore.swift` (JSON in Application Support, nur Gerät; Nummern AN-/RE-JAHR-NNN,
    Umwandeln, Abschlag 30 %, Duplizieren, Zahlungen, Kunden merken, Artikel, Firma). `Input.swift` (Zahlen „2,5“/„1.234,50“).
    `DocumentPDF.swift` (PDF über Kern-`ReportPDF`). `Billing.swift`: neu `OfferDecision`, `decision`, Zustand `.declined`.
  - Menü `Views/RootView.swift`: Kern-Leiste `.dock`, Plus „Neu“ → `NewDocumentSheet` (Rechnung, Angebot, Aus Foto).
    Bildschirme unter `Views/Billing/`: `InvoiceListView` (+ `OfferListView`), `DocumentEditorView` (Formular, Positionen,
    Artikel, Aus Foto, Rabatt, Summen, Zahlungen, Vorschau), `SendView` (Prüfliste, XRechnung-Schalter, ShareLink PDF+XML,
    „Als gesendet markieren“), `CustomersView`, `MoreView` (Firma, Steuer, Bank, § 19, Zahlungsziel, Artikel, Übersicht,
    Kern-`CoreSettingsView`), `PhotoSuggestionView` (Vorschläge aus `RepairAnalysis`, Proxy-Rezept `repair` unverändert),
    nach dem Fragebogen direkt die App; „Sichern und Einlesen“ (`BusinessBackup`, `BackupView`, `SichernTests`). Gratis 3 Dokumente (`NewDocument.mayCreate`), dann Bezahlseite.
  - Alte Mieter-Bildschirme gelöscht (CaseDetail, Home, OtherViews, Parts, ProblemResult, QuickQuestions, Report).
    `Models.swift`, `Planner.swift`, `QuoteReader.swift` bleiben (Foto-Auswertung, alte Tests). SwiftData-Container entfernt.
  - Fragebogen (das Gewerk fragt seit 12/2026 erst `TradeGate` vor dem ersten „Aus Foto“): Kleinunternehmer (Ja setzt § 19 in den Firmendaten), Kunden, Info E-Rechnung.
    Bezahlseite-Vorteile neu. Texte DE+EN komplett neu (`check_strings.py` OK), Kamera-Text neu.
  - Tests: `Tests/BillingStoreTests.swift` neu (Nummern, Umwandeln, Abschlag, § 19, Summen/Zahlungen, Speichern+Laden,
    Duplizieren, Beispieldaten, Eingaben), `HandfestTests` angepasst (Kontext, Aus-Foto-Vorschläge, Jahreszeiten-Test entfernt).
  - `APP.md` (Zweck, Bildschirme, Datenblatt: nur Fotos bei „Aus Foto“) und `screenshots.txt` neu.
  - Offline-Prüfungen: `kernimport.py` 0 Treffer; `quellwaechter.py` meldet nur die 2 DataSheet-Prüfungen, die es bei
    Handfest nicht gibt (kein `DataSheetTests`) → 0 echte Treffer.
- Netz: `apps.apple.com`, `invoicesimple.com`, `download.swift.org` gesperrt; kein Swift-Compiler in der Umgebung.

## Stand Konto 1 (16.12.2026, nach der Pause)
- Store-Texte `STORE.md` in 8 Sprachen von zweitem Modell gegengelesen (55 Korrekturen: Stichwort-Dopplungen, „ohne Anmeldung“,
  Datenschutz-Satz um Sprache/Region ergänzt). Offen: 7-Tage-Test nur beim Jahresabo in App Store Connect einstellen (Punkt 5 in STORE.md).
- **E-Rechnung geprüft** mit Mustang-CLI 2.27.0 (EN 16931 + XRechnung 3.0 Schematron): Test `ZZXRechnungExportTests` schreibt drei
  Beispiel-Rechnungen ins CI-Protokoll; Standard und Rabatt/Teilzahlung gültig; Kleinunternehmer ohne USt-IdNr. war ungültig (BR-CO-26)
  → `XRechnung.swift` setzt Steuernummer als Verkäufer-Kennung, jetzt gültig. Ergebnisse: `ergebnisse/xrechnung/` (PRUEFUNG.md + XML).
- Build 4: Prüflauf 49798251397 grün (40 Tests); TestFlight 1.0.0 (4) hochgeladen (Run 49812115775). Nächste Testversion: Build 5.
- Bildschirmfotos v2: alle 16 neu (`docs/screenshots/Handfest-*.jpg`, Lauf 49860449324; erster Lauf scheiterte teils an fehlenden Mac-Rechnern).
- Name „Metriva“ und Symbol sind schon mit Astra abgestimmt (Konto 2, `marke/`). Nachbesserung nach 46 Videos: Analyse `entwuerfe/nachbesserung-46-videos.md`, 3 Punkte gebaut (Nummern nie doppelt, Bezahlt mit einem Tipp, XRechnung je Kunde), Build 5 grün (Lauf 49877061025, 43 Tests), **TestFlight 1.0.0 (5) hochgeladen** (Lauf 49878745132). Danach: **direkt per E-Mail senden** (`MailComposer.swift`: Kundenadresse vorbelegt, PDF/XML angehängt, nach dem Senden automatisch „gesendet“; Erinnerung ebenfalls per Mail; ohne Mail-Konto bleibt das Teilen-Menü), Build 6 grün (Lauf 49888607580), **TestFlight 1.0.0 (6) hochgeladen** (Lauf 49890283238). Danach: **Zahlcode (GiroCode, EPC-QR)** oben links auf dem Rechnungs-PDF (`Billing/GiroCode.swift`, Test), **Kunden aus Kontakten** (`ContactPicker.swift`, ohne Kontakte-Freigabe), bekannte Kunden zuerst in der Kundenwahl; Build 7 grün (Lauf 49901005032, 44 Tests), **TestFlight 1.0.0 (7)** (Lauf 49903783391). Danach: **Mitteilung bei Fälligkeit** (`Billing/InvoiceReminders.swift` über Kern-`DueReminders`, Schalter in „Mehr“, standardmäßig aus, Text nur mit Rechnungsnummer), Test `InvoiceRemindersTests`; Build 8 grün (Lauf 49912926051, 45 Tests), **TestFlight 1.0.0 (8)** (Lauf 49916261209). Danach: **CSV-Export für den Steuerberater** (Mehr → Übersicht, `Billing/CSVExport.swift`, Jahr wählbar, Semikolon/Komma, Kopfzeile in 8 Sprachen), Build 9 grün (Lauf 49924424509, 46 Tests), **TestFlight 1.0.0 (9)** (Lauf 49927210313). Danach: **Rechnung stornieren** („…“ → Stornieren bei gesendeten Rechnungen): Stornorechnung mit eigener Nummer, gleichen Positionen, Verweis auf das Original, E-Rechnung Typ 381 + InvoiceReferencedDocument, ohne Zahlungsaufforderung/Zahlcode; Original und Storno = Zustand `cancelled`, zählen nicht als offen. Test `testCancelCreatesStornoAndClosesOriginal`, vierte Beispiel-E-Rechnung „storno“. Build 10 grün (Lauf 49953884039, 47 Tests; vorher ein Kompilierfehler „duplicate attribute“ behoben), Storno-E-Rechnung mit Mustang gültig (`ergebnisse/xrechnung/storno.xml`), **TestFlight 1.0.0 (10)** (Lauf 49954844478). Danach: **Abschlag frei wählbar** (Mehr → Abschlag 10–50 %, `DepositSetting`), Build 11 grün (Lauf 49962061011, 47 Tests), **TestFlight 1.0.0 (11)** (Lauf 49963356309). Danach: Freigabe-Bestandsaufnahme `FREIGABE.md` (einreichbar: nein, ca. 65 Punkte); Soll mit Anspruch, Pflicht P1–P8, Freigabetest (10 Abläufe, Sperrfehler a–e); Sicherheitshinweis bei „Aus Foto“; STORE.md korrigiert. Build 12 grün (Lauf 50014344607, 47 Tests), **TestFlight 1.0.0 (12)** (Lauf 50015981541, 3. Versuch). Danach: Datenblatt-Tests (`DataSheetTests`, Build 13 grün, 49 Tests) und Barrierefreiheit im Code (`entwuerfe/barrierefreiheit.md`: Dynamic Type für Beträge, Tippflächen, VoiceOver-Texte), Build 14 grün (Lauf 50035231346), **TestFlight 1.0.0 (14)** (Lauf 50037688004). Danach: **Sperrfehler-Tests** (`Tests/SperrfehlerTests.swift`: Vorschlag nie in CSV oder Storno, Storno ohne Zahlcode, Nummern einmalig nach Storno und Löschen, Kleinunternehmer ohne USt in Summe und XML, gemischte Sätze mit Rabatt und Teilzahlung) und Foto-Vorschläge ohne „19 % MwSt.“ beim Kleinunternehmer; Build 15 grün (Lauf 50045656903), **TestFlight 1.0.0 (15)** (Lauf 50050962387). Danach: **Hauptknopf nicht mehr hinter der Menüleiste** auf Senden, Rechnung schreiben und Auftrag (`Views/ShellClearance.swift`: Reiter setzen Platz 84 pt, Fenster von unten 0; Kern unverändert), Build 16 grün (Lauf 50056337925), auf neuen Fotos bestätigt (`docs/screenshots/Handfest-5-senden.jpg`, `Handfest-12-en-2-rechnung-schreiben.jpg`). Foto „6-angebot-umwandeln“ kam leer, alte Fassung zurückgelegt; beim nächsten Fotolauf prüfen. Fotos Teil 2 zweimal ohne Mac-Rechner abgebrochen. **TestFlight 1.0.0 (16)** (Lauf 50066853785, 3. Versuch). Danach: „(19 % / 7 %)“ mit festen Leerzeichen (bricht nicht mehr mitten im Text um), Build 17 grün (Lauf 50068058887, 2. Versuch), alle Fotos neu und geprüft (auch „6-angebot-umwandeln“ wieder richtig), **TestFlight 1.0.0 (17)** (Lauf 50074202988). Bezahlseite: das angeschnittene dritte Element ist die Kern-Bezahlseite (scrollbar, Kern nicht ändern) – als Hinweis für den Kern-Strang belassen. Danach (18.12., ENTSCHEIDUNGSWEG 9–11): **`BEGRUENDUNG.md`** (jeder Bildschirm: Ziel, Belege, Annahmen, Alternativen mit Bild aus `entwuerfe/alternativen/`, Vorbereitetes) und **`VORSTELLUNG.md`**; „1 Dokument“ statt „1 Dokumente“. Build 18 grün (Lauf 50190236709), Fotos neu, **TestFlight 1.0.0 (18)** (Lauf 50191844204). Für-Niels-Liste in `koordination/FUER_NIELS_AM_ENDE.md` (handfest). Nächste Testversion: Build 19.
- **Nächste Schritte ohne Inhaber (aus FREIGABE.md):** Test „Vorschläge nie in CSV/Mail“, Datenblatt-Test im Code, Technik-Rundgang (große Schrift, VoiceOver-Beschriftungen) im Code prüfen. **Nur Inhaber:** Freigabetest auf dem iPhone (10 Abläufe), Testkauf, App Store Connect, Name/Anschrift Datenschutz, Markenprüfung Metriva, OpenAI-Guthaben.
- **Store-Fotos je Sprache:** 21 Fotos (je 3 in EN, FR, ES, IT, PT, NL, PL; `docs/screenshots/Handfest-12-*`, Lauf 49986424527). Beispieldaten werden je Foto neu angelegt und erscheinen in der Sprache des Fotos (Lauf 49994941248).
- Datenschutz-/Hilfeseite `docs/handfest/` auf Metriva umgeschrieben (Platzhalter Name/Anschrift/Support für den Inhaber); Datenblatt in APP.md ergänzt. Punkte 1–9 gebaut und geprüft; Nr. 10 (ZUGFeRD) bewusst zurückgestellt (Annahme 17.12., koordination/entscheidungen/handfest.md); Astra-Gegenprüfung NACHHOLEN (OpenAI-Guthaben leer, Frage astra-guthaben-1512).

## Stand Teil 6 (Konto 2, 15.12.2026 ca. 04:30 Wien) – NEUESTER STAND
- Besitzer: Teil 6, Sitzung session_017o49zATEegrG3oKcr4Barw, Wecker trig_01VfgtW8Wd16d9aXB5BpZ7Q3 (Teil-5-Wecker abgeschaltet).
- **Schlussfassung v2 in SwiftUI umgesetzt (Schritte 1–6, noch NICHT kompiliert):**
  - Farben zentral: `AppRecipe.Palette` in `Sources/Recipe.swift` (canvas, card, line, muted, faint, alert, limeSoft, limeInk, ink; hell/dunkel).
  - Bausteine `Views/Billing/MetrivaParts.swift`: `BigAmount` (leichte Zahl + Limetten-Strich), `GroupTitle`, `LedgerRow` (Liste ohne Karte),
    `OutlinePillStyle`, `InkPillStyle`, `LimeSoftStyle`, `.softCard()`, `StatusDotLabel` (Punkt + Wort, „abgerechnet“ mit Haken).
  - Start (`InvoiceListView`): Summe + `AmountBar` + Legende, Gruppen Überfällig/Offen/Zuletzt bezahlt (5, Monatssumme `paidThisMonth`).
  - Angebote (`OfferListView`): Karte „dran“ (angenommen & nicht abgerechnet, sonst neuestes gesendetes) mit Umwandeln + „Erst 30 % Abschlag“,
    darunter „Alle Angebote“; Filter-Leiste entfällt (Suche bleibt).
  - Neu (`NewDocumentSheet`): zwei Karten mit nächster Nummer, „Zuletzt: …“.
  - Rechnung (`DocumentEditorView`): Kundenkarte (Leistung/Zahlbar in), Positionen-Liste (Kontextmenü: übernehmen/löschen), „+ Position
    hinzufügen“ + „oder aus Artikeln“, hellgrüner Foto-Knopf, Summen ohne Karte, unten „Weiter zum Senden“; Angaben/Notiz/Fotos/Zahlungen
    eine Ebene tiefer (`DocumentDetailsSheet`, `PaymentsView`). Vorschau oben rechts, „…“ mit Duplizieren/Löschen.
  - Senden (`SendView`): `MiniSheet` mit „+ XML“, Prüfkarte (n von m, erste Lücke rot, aufklappbar), Schalter „XRechnung beilegen“, EIN Hauptknopf
    (Lücke eintragen / teilen / bei Überfälligkeit erinnern), Textweg „Schon verschickt? …“, „Nur PDF teilen“ im „…“-Menü.
  - Mehr: Briefkopf als Blatt mit Raster (Steuernummer, USt-IdNr., Zahlungsziel, Kleinunternehmer, IBAN); Rest unverändert (Kern-Einstellungen).
  - 42 neue Texte in 8 Sprachen (`check_strings.py` OK).
  - s7 „Auftrag im Verlauf“ gebaut: `Billing/JobTimeline.swift` (Rechenlogik + Test `testJobTimelineFollowsOfferPartialAndFinalInvoice`),
    `Views/Billing/JobTimelineView.swift` (Zeitleiste, Mengenleiste bezahlt/im Ziel/überfällig, Knopf Erinnern bzw. Umwandeln),
    beim Kunden Abschnitt „Aufträge“ (`CustomerJobsSection`). 16 weitere Texte in 8 Sprachen.
  - Unter-Agent-Durchsicht auf Kompilierfehler: keine gefunden.
- Prüflauf 49439928416 (ce751a02, Metriva-Grundstil): **Handfest Bau + Tests grün**.
- Prüflauf 49441964454 (92eaff42): Handfest rot – nur „Ausdruck zu komplex“ in SendView (MiniSheet), behoben (34e8e2f7).
- Reparaturlauf 49448421110 (34e8e2f7): **Handfest Bau + 39 Tests grün.** Build-Nummer auf 3; **Testversion 1.0.0 (3) auf TestFlight hochgeladen** (Lauf 49451017802 grün). Nächste Testversion: Build 4.
- Store-Texte in 8 Sprachen: `STORE.md` (Entwurf, Gegenlesen durch zweites Modell offen). APP.md auf v2.
- Nächste Schritte: Gegenlesen STORE.md (qa/frei_llm.py oder Astra), Bildschirmfotos v2 (screenshots.txt), XRechnung mit KoSIT-Prüfer (CI-Weg nur mit Ja der Steuerung).
- Danach: `CURRENT_PROJECT_VERSION` 3 + TestFlight (testflight.yml, App Handfest); Bildschirmfotos neu. XRechnung mit KoSIT-Prüfer weiter offen.

## Für Teil 6 (Konto 2) – ZUERST LESEN (Stand 15.12.2026 ca. 03:15 Wien)
- Du bist Besitzer: `koordination/projektseite/projekte/handfest.json` → `besitzer` auf deine Sitzung umschreiben, Wecker übernehmen.
  Dein Wecker: **trig_01VfgtW8Wd16d9aXB5BpZ7Q3** (stündlich :37, schon auf deine Sitzung session_017o49zATEegrG3oKcr4Barw gestellt). Der alte Wecker von
  Teil 5 (trig_01F63s8YUkjHnFvKxoXg7HHd) ließ sich nicht löschen (Sicherheitsprüfung) – bitte abschalten, wenn möglich, sonst der Steuerung melden.
- **Erledigt in Teil 5:** Entwürfe v2 nach Projektstandard (3 Runden Claude-Prüfer + Astra, Protokoll `entwuerfe/abstimmung.md` Abschnitt v2),
  Schlussfassung `entwuerfe/v2/metriva-v2.html` + Bilder `metriva-v2-s1..s7.png`; App-Symbol C2 „Gelenk-M auf Limette“ eingebaut (AppIcon);
  Frage `fragen/handfest-entwuerfe-v2.json` (vorab freigegeben), Stilregister, Meldung Limetten-Doppelung mit Satzbuch (Annahme: Metriva bleibt Limette).
- Prüflauf 49399542963 (8d088236): **Handfest Bau + Tests grün** (Gesamtlauf rot nur wegen abgebrochener Wiederwert-Jobs).
  Prüflauf **49439928416** (ce751a02, Metriva + Standard-Design) per workflow_dispatch gestartet – Ergebnis prüfen.
- **Nächster Schritt (Hauptarbeit): Schlussfassung in SwiftUI umsetzen**, Bildschirm für Bildschirm nach `entwuerfe/v2/metriva-v2.html`:
  1. Start (`InvoiceListView`): große leichte Summe „Noch offen“ mit schmalem Limetten-Strich darunter, Mengenleiste Schwarz (im Ziel)/Rot (überfällig)
     + Legende mit €, Gruppen Überfällig (rot markiert, „Erinnern“ als Umriss-Knopf)/Offen/Zuletzt bezahlt, Listen ohne Karten.
  2. Rechnung (`DocumentEditorView`): Kundenkarte mit Leistung/Zahlbar, Positionen als Liste, „+ Position hinzufügen“ als Zeile, „Positionen aus Foto
     vorschlagen“ als hellgrüner Knopf (Tönung #EFF9DD, Text #3F6212, Kamera-Symbol), Summen ohne Karte, unten ein schwarzer Knopf „Weiter zum Senden“.
  3. Neu (`NewDocumentSheet`): zwei Karten (Rechnung schwarz, Angebot hellgrau) mit „nächste Nummer“ (BillingStore liefert sie), Zeile „Zuletzt: …“.
  4. Angebote (`OfferListView`): Zustände als Punkt + Wort (angenommen = Limette, gesendet = Schwarz, Entwurf = Grau, abgelehnt = Rot, abgerechnet = Haken).
  5. Senden (`SendView`): kleines Beleg-Blatt als Vorschau mit „+ XML“, Prüfliste als eine Karte (7 von 8, fehlende Angabe rot mit Pfeil, Schalter),
     unten nur EIN Hauptknopf (fehlende Angabe eintragen bzw. Teilen) + Textweg „Als gesendet markieren“; „Nur PDF teilen“ ins „…“-Menü.
  6. Mehr (`MoreView`): Briefkopf als gesetztes Blatt mit Raster (Astras Gegenentwurf), darunter Liste Abo/Artikel/Sprache/Datenschutz.
  7. s7 „Auftrag im Verlauf“ ist eine NEUE Ansicht (Kunde → Auftrag mit Zeitleiste): als Aufgabe führen, erst nach 1–6.
  Texte DE+EN+6 Sprachen (`scripts/check_strings.py`), Farben zentral in `Sources/Recipe.swift`. Danach Prüflauf, dann `CURRENT_PROJECT_VERSION` 3 + TestFlight.
- **XRechnung mit KoSIT-Prüfer:** hier blockiert (das Ausführen des heruntergeladenen Prüfers wurde von der Sicherheitsprüfung der Sitzung
  gestoppt). Weg: Inhaber erlaubt es, oder Prüfung in der CI (Workflow-Änderung nur mit Ja der Steuerung, nichts unter scripts/). Python-Nachbau des
  Erzeugers für 6 Testfälle lag im Arbeitsordner (nicht im Repo).

## Für Teil 5 (Konto 2) – ZUERST LESEN (Stand 14.12.2026 23:55 Wien)
- Du bist Besitzer (koordination/projektseite/projekte/handfest.json → `besitzer` beim Start auf deine Sitzung umschreiben, SOLL 22:40).
- Prüflauf **49399542963** (Commit 8d088236: Senden/Umwandeln/Firmendaten festschreiben) wartet auf Mac. Danach EIN neuer Lauf für den Stand ab
  2e77e0c7 (Metriva + Standard-Design). Mac-Läufe hängen oft ~1 h und werden ohne Schritt abgebrochen → einfach neu starten (workflow_dispatch ci.yml).
  Blockiert ein alter Lauf die Gruppe („pending“ ohne Jobs): alten Lauf mit `force-cancel` beenden.
- Nächste Schritte in dieser Reihenfolge:
  1. **Entwürfe v2 im Projektstandard 23:25** (koordination/DESIGN_STANDARD.md): 7 Bildschirme (gewählte Varianten: Start V4, Rechnung V2, Neu V2 mit
     2 Wegen, Angebote V4, Senden V2, Mehr V3, Gesamtbild V2) als HTML in Weiß/#F6F7F9, Karten Radius 20, SF Pro, schwarze Pillenknöpfe, Limette nur als
     Fläche. Bilder mit Playwright (Skript-Muster: Seite laden, je Bildschirm-Element `screenshot`, deviceScaleFactor 2). Blindtest Claude-Unter-Agent
     + Astra (`frage-prio-design-metriva-1`, Präfix für Vorrang, SOLL 22:00) mit den 3 Fragen aus DESIGN_STANDARD Nr. 4. Ergebnis als
     `fragen/handfest-entwuerfe-v2.json` (vorab freigegeben) und `entwuerfe/`.
  2. **App-Symbol Metriva**: Astras SVG „Faltmaß-M“ (docs/qualitaet/gegenlesen/frage-name-handfest-1.md, Abschnitt 3.2) in Limette/Schwarz auf Weiß
     anpassen + 2 eigene Entwürfe, blind abstimmen, in AppIcon.appiconset einbauen (Muster: `icon_motif.py`).
  3. Offener Astra-Einwand: XRechnung mit KoSIT-Prüfer prüfen (Aufgabe 25.1).
  4. Nächste Testversion: `CURRENT_PROJECT_VERSION` in project.yml auf 3, TestFlight-Workflow nach grünem Prüflauf.

## Stand (14.12.2026, Teil 4, Konto 2) – NEUESTER STAND
- Konto 2 hat übernommen (Commit „Konto 2 übernimmt …“, Zeile ÜBERNOMMEN in an-steuerung.md).
- Prüflauf 49315746835 (Build 2) wurde nach 1 h ohne Mac-Rechner abgebrochen (kein Schritt lief, kein Codefehler). Neuer Prüflauf
  **49330093142** (workflow_dispatch, Commit 0f14659e, enthält Astra-Runde-1-Umbau) steht in der Schlange – während er läuft nicht pushen.
- Prüflauf 49330093142 grün (Bau + Tests); Konto 1 hat daraus 1.0.0 (2) auf TestFlight geladen. Danach (Konto 2, 20:40 UTC): Rechnung-Formular
  nach Astra – „+ Position“ als Hauptknopf, Artikel/Foto als Textverweise, Belegkopf als Datenzeile (Prüflauf neu gestartet).
- **Neu 14.12. 23:45 Wien:** Name **Metriva** (blinde Abstimmung: Schnitt 19,0, Astra 20/Claude-Prüfer 18; Protokoll `marke/abstimmung-name.md`),
  Anzeigename + Texte umgestellt (Ordner/Bundle bleiben „Handfest“). **Projektstandard Design 23:25** (koordination/DESIGN_STANDARD.md) ersetzt
  „Zollstock“: Akzent Limette #A3E635 reserviert (Gelb war vergeben), Theme Radius 20, schwarze Pillenknöpfe, Systemschrift, keine Großbuchstaben/
  Stempelrahmen mehr. Offen: Entwürfe v2 (HTML) im neuen Stil + Blindtest Claude/Astra, App-Symbol Metriva (Astra-SVG „Faltmaß-M“ als Basis).
- Astra Design Runde 2: **Einigung** (alle 7 Bildschirme). Ablauf-Einwände: 1 Senden, 3 Zustände, 4 Doppel-Umwandeln/Schlussrechnung,
  5 Firmendaten festschreiben erledigt; offen nur 2 (XML mit KoSIT-Prüfer prüfen). Besitzer-Eintrag in projekte/handfest.json (SOLL 22:40).
- **Name (SOLL 19:40/19:50):** „Handfest“ ist deutsch → neuer internationaler Name. Claude-Vorschläge `marke/namen-claude.md` (Platz 1 Fakto,
  2 Ofero), Astra-Auftrag `frage-name-handfest-1` (cznay1, mit 3 Symbolen). Danach: blinde gemeinsame Bewertung, Markenidee, Symbol, Stil prüfen.
  App-Store-/Domain-Prüfung hier gesperrt → Hürde in HUERDEN.md.
- Design-Abstimmung (SOLL 17:30/17:45/18:15) begonnen, Protokoll `entwuerfe/abstimmung.md`:
  - 35 Entwurfsbilder aus `auswahl.html` mit Playwright erzeugt (Skript: Seite laden, je `figure .sc` ein Bild, deviceScaleFactor 2),
    auf cznay1 unter `docs/qualitaet/gegenlesen/eingabe/design-handfest/`, Auftrag `design-handfest-auftrag.md`.
  - Runde 0 (Claude-Unter-Agent blind): Aufbau 5/6, 4/6, 5/6, 4/6, 6/6 anders; **Mehr 2/6 und Gesamtbild 0/6 durchgefallen**;
    KI-Look knapp „Agentur“. Plus-Blatt und Vorschlag-Etikett schon umgebaut (nicht kompiliert).
  - Runde 1 Astra fertig: Astra-Wahl übernommen (Start V4, Rechnung V2, Leiste V2 mit 2 Wegen, Angebote V4, Senden V2, Mehr V3,
    Gesamtbild V2) und im Quellcode umgesetzt (InvoiceListView, NewDocumentSheet, MoreView, SendView, Texte 8 Sprachen, check_strings OK).
  - Runde 2 angefragt (`design-handfest-2`, Stellungnahme auf cznay1). Wenn Astra zustimmt: Einigung, Ergebnis gilt als freigegeben (SOLL 18:15 A).
  - Offen aus Runde 1: Rechnung-Formular mit Belegkopf als Datenzeile und „+ Position“ als Hauptaktion; Stilregister-Eintrag
    (erledigt auf cznay1); auswahl.html/Frage-Datei mit neuer Wahl.
  - Bekannt: Angebot kann mehrfach umgewandelt werden (kein Verweis Rechnung→Angebot im Modell); Feld `sourceOfferID` ergänzen
    und Knöpfe danach ausblenden. Code-Durchsicht (Unter-Agent) fand keine Übersetzungsfehler; Prüflauf steht noch aus.
- Nächste Schritte: Astra-Ergebnis lesen → Stellungnahme/verbesserte Entwürfe (Mehr neu, Gesamtbild als Plakat, V1 neutral nachstellen)
  → Runde 2 (Dateien als Erwiderung: frühere Astra-Datei + stellungnahme-design-handfest-1.md + neue Bilder) → Einigung → in der App umsetzen
  (Mehr mit Briefkopf oben, Start-Summen als Band, Senden „7 von 8“ verdichtet) → Prüflauf → Stilregister (Startaufbau, Diagrammart) eintragen.

## Stand (14.12.2026, Teil 3, Konto 1)
- **Sprachauswahl** (Auftrag 04:40): `Sources/L10n.swift` (`LanguageSettings`, `AppLanguageChoice`), Mehr → „Sprache“ (`LanguageView` in
  `MoreView.swift`): Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL, sofort wirksam (Observation: `T()` liest `bundle`), Beträge/Datum
  über `LanguageSettings.shared.locale`. Kern-Bildschirme und KI-Sprache folgen ab dem nächsten Start (App setzt `AppleLanguages`).
  `project.yml`: `CFBundleLocalizations` mit allen 8 Sprachen.
- **Texte** FR/ES/IT/PT/NL/PL (422 Schlüssel je Sprache), übersetzt mit Sonnet, gegengelesen mit Opus (FR/ES/IT 51, PT/NL/PL 56 Korrekturen).
  `status.sent`/`row.draft` (für Angebot und Rechnung gemeinsam) in FR/ES/IT/PT geschlechtsneutral formuliert („envoi fait“, „à envoyer“ …).
- Soll Abschnitt 0: Sprachen und 2. Schritt (Webversion + Apple-ID + iCloud-Abgleich, weil Invoice Simple Web + Konto-Abgleich hat).
- `scripts/aktive_apps.txt` (nur auf diesem Zweig): Handfest ergänzt, damit der Prüflauf die App baut.
- **Prüflauf bestanden** (Run 49290618910, Commit 406d06a4): Übersetzungen, Bau und 33 Tests grün – erstes Mal kompiliert.
- **TestFlight hochgeladen** (Run 49292610365, „Uploaded Handfest“, 1.0.0 (1)). Nächster Bau erhöht `CURRENT_PROJECT_VERSION` in project.yml.
- **Nächste Arbeit (Bau-Chat):** Fotos + Unterschrift im Dokument (Modell hat `photoFileNames`, `hasSignature`), Logo im PDF, XRechnung mit KoSIT-Prüfer (Erinnerung erledigt: SendView-Abschnitt „Zahlungserinnerung“ bei Überfälligkeit, Text in 8 Sprachen, PDF hängt an; noch nicht kompiliert); Rückmeldung des Inhabers einarbeiten.
- Projektseite: `koordination/projektseite/projekte/handfest.json`, Fragen `handfest-erechnung-werbung`, `handfest-entwuerfe`, `handfest-preis` (cznay1).

## Nachtrag Konto 1 (14.12.2026 ca. 20:20 Wien)
- **Testversion 1.0.0 (2) auf TestFlight hochgeladen** (Run 49364250034, Stand 0f14659e mit Astra-Runde 1, Zollstock, Logo/Fotos/Unterschrift,
  Erinnerung; Prüflauf 49330093142 grün). Erster Versuch scheiterte nur an fehlenden Mac-Rechnern bei GitHub, Neustart erfolgreich.
  Nächste Testversion: `CURRENT_PROJECT_VERSION` auf 3 erhöhen.

## Übergabe Konto 1 → Konto 2 (14.12.2026 ca. 16:50 Wien, Auftrag 18:05 Lastverteilung)
Konto 2 hat übernommen (Meldung a3132b1d, Design-Abstimmung mit Astra läuft). Konto 1 ruht für diese App bis Mi 16.12. 9:00.
Offen aus Konto 1:
- Prüflauf 49315746835 (Commit 77f02bde, Stil Zollstock) wartete auf einen Mac-Rechner; der Lauf davor (01e6507b: Logo, Fotos,
  Unterschrift, Erinnerung) war grün mit 35 Tests. Nach Grün: TestFlight `testflight.yml` mit App `Handfest` für Build 2 starten
  (`CURRENT_PROJECT_VERSION` ist schon 2; danach für jede weitere Testversion erhöhen).
- Ergebnis der Astra-Abstimmung einbauen (Stil-Werte liegen zentral in `Sources/Recipe.swift`; Zollstock-Farben hell/dunkel dort).
- Eigene Schriften des Stils (Saira) noch nicht gebündelt; XRechnung-Prüfung mit KoSIT offen; App-Store-Texte in 8 Sprachen offen.
- Meine Bewertung (zwei Bewerter, Abstand, Kopie-Gegenprobe) steht in `entwuerfe/bewertung.md`; Generator-Skripte waren nur im Arbeitsordner.

## Stand (14.12.2026, Teil 6, Konto 1)
- Bewertung nach SOLL.md 17:00/17:15 (zwei Bewerter, Gewichte A25 B20 C15 D10 E20 F10, Mindestabstand, Gegenprobe „Kopie?“):
  `entwuerfe/bewertung.md`. 6 von 7 Bildschirmen bestätigen den heutigen Bau; „Rechnung schreiben“ Platz 1 = D „Foto zuerst“
  (= gebauter Weg „Aus Foto“), Formular B bleibt. Kein Platz 1 wirkt wie eine Kopie, alle ≥ 4 von 6 Punkten anders.
  Entwurfs-Frage auf „erledigt“ (Inhaber 17:00: überall Platz 1, Änderungen später).

## Stand (14.12.2026, Teil 5, Konto 1) – ersetzt die Stil-Angaben aus Teil 4
- Entwurfs-Frage nach SOLL.md 15:40/16:30: `koordination/projektseite/fragen/handfest-entwuerfe.json` (cznay1) mit 5 Grundstilen
  (Zollstock = Empfehlung, Baustellenschild, Durchschreibeblock, Farbfächer, Kanaldeckel; je eigene Google-Schriften, Inspiration,
  Gegenprobe durch unabhängiges Modell bestanden, „Innungssiegel“ dabei ersetzt) und 7 Bildschirmen × 5 HTML-Varianten
  (je 1 „marktfuehrer“ = Invoice Simple, 1 „empfehlung“ = heutiger Bau). Stilregister eingetragen. `entwuerfe/auswahl.html` aus derselben Datei erzeugt
  (Generator-Skripte lagen im Arbeitsordner, nicht im Repo).
- App im Grundstil „Zollstock“: hell schwarze Knöpfe mit gelber Schrift, dunkel gelbe Knöpfe mit schwarzer Schrift (Gelb auf Weiß wäre
  unlesbar), Ecken 3, kräftige Titel; neues Symbol (schwarzes Blatt, gelbe Zeilen, Meterstab-Striche auf Gelb). Eigene Schriften
  (Saira) noch nicht eingebunden – die App nutzt die Systemschrift; Schrift-Dateien bündeln wäre der nächste Schritt.

## Stand (14.12.2026, Teil 4, Konto 1)
- **Entwurfsseite neu** (SOLL.md 14:40/14:50/15:00): `entwuerfe/auswahl.html` – oben 5 Grunddesigns (Empfehlung „Kobalt & Signalgelb“
  #1D3FCF/#FFD21F, eckig), darunter 7 Bildschirme × 5 Varianten (Variante 1 = Nachzeichnung Invoice Simple zum Vergleich, Empfehlung
  jeweils Variante 2 = heutiger Bau). Klick auf ein Grunddesign färbt alle Bildschirme um. Alte Bilder in `bilder/`, `quellen/` = Vorrunde.
- **App auf Empfehlung umgestellt:** `Recipe.swift` Kobalt/Signalgelb, Ecken 6, Knöpfe einfarbig; AccentColor; neues Symbol
  (`icon_motif.py`: Rechnungsblatt + gelber Haken).
- **Logo im PDF** (Firma → Logo), **Fotos (bis 6) und Unterschrift** im Formular (`AttachmentsSection.swift`, PencilKit), im PDF als
  Anhang-Seiten (`DocumentPDF.decorate`, Kern unverändert). Bilder in `ImageStore` (Application Support, nur Gerät), werden beim
  Löschen mitgelöscht. `Company` lädt ältere Daten ohne Logo (eigener Decoder). Tests ergänzt. Build 2.
- **Zahlungserinnerung** bei überfälligen Rechnungen (Senden-Bildschirm, 8 Sprachen).
- Annahmen statt offener Fragen (Grundregel 14:00): E-Rechnung-Werbung (a), Preis-Vorschlag, Bau mit den Empfehlungen.

## Nächste Schritte (für den Nachfolger)
1. Gegenlese erledigt: Namensgleichheit `Money` (App) mit `PhotoCore.Money` behoben (Planner, Test qualifiziert), lange Textkette entschärft, „Aus Foto“ öffnet erst nach dem Blatt, leerer Entwurf wird beim Kamera-Öffnen nicht gelöscht.
2. Meldung „bereit für Prüflauf“ an die Steuerung ist geschickt; **Mac-/CI-Lauf nur mit deren Ja**. Danach rote Stellen beheben
   (höchstens ein Reparaturlauf, dann wieder fragen).
3. Fehlt noch aus Rechnung-B1: Fotos und Unterschrift im Dokument (`photoFileNames`, `hasSignature` sind im Modell, Oberfläche fehlt);
   Erinnerung für überfällige Rechnungen; Logo im PDF. XRechnung mit KoSIT-Prüfer prüfen (Mac-Lauf oder Zugang itplr-kosit).
4. Optional eigenes Proxy-Rezept „Positionen aus Foto“ (heute `repair` mit Kontext „Handwerker schreibt Angebot“), nur wenn die
   Vorschläge im Test zu verbraucherhaft sind.
5. Datenschutz-/Hilfeseite `docs/handfest/` auf den neuen Zweck (Inhaber/Website-Strang).

## Offene Fragen an den Inhaber
- GESTELLT 14.12. (Meldungsdatei): Steuerliche/rechtliche Zusagen (z. B. „GoBD-konform“, „erfüllt E-Rechnungspflicht“) nur nach seinem Ja; Vorschlag: keine
  solche Zusage in der App, nur „erzeugt Dateien nach Norm X, Prüfung durch Steuerberater empfohlen“.
- Wahl je Bildschirm auf der Entwurfsseite (bis dahin Platz 1).
- Preis-Vorschlag 12,99 €/Monat, 134,99 €/Jahr, 7 Tage Test (Preis-Regel; Inhaber kann widersprechen).

## Stand 22.12.2026: Prüfbericht P1–P6 und D1–D5 umgesetzt (Build 19)
- **E-Rechnung:** Prüfliste verlangt E-Mail des Kunden und bei § 13b seine USt-IdNr.; 13 Beispiele gültig nach KoSIT-Regelwerk, geprüft bei
  jedem Testlauf (`qa/e-rechnung-pruefen.sh`, Bauschritt von HandfestTests). ZUGFeRD ist **nicht** gebaut und wird nirgends versprochen (P7).
- **Schlussrechnung:** Abschläge einzeln (`BillingDocument.deductions`), stornierte zählen nicht; alte Entwürfe werden beim Laden berichtigt
  (`BillingData.migrated`), gesendete alte Rechnungen bleiben unverändert. Probe mit einer Datei der Fassung 18: `Tests/Altdaten`.
- **Sperre:** `BillingDocument.isLocked`; `BillingStore.save` nimmt danach nur Zahlungen, die Wahl XRechnung und eine fehlende E-Mail an.
- **Aufbau:** eigene Menüleiste `MetrivaShell` (weg auf Unterseiten), Blatt `PaperSheet`, Zollstock `Ruler`, Brief `LetterPDF`, Summen einmal
  gerechnet in `DocumentSums` (Blatt, Vorschau, PDF).
- **Offen (Inhaber):** P7 ZUGFeRD ja/nein, P8 Foto mit echter KI.
