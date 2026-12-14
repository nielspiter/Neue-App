# Übergabe Handfest → „Angebote & E-Rechnung“ (Bau-Chat, Konto 2) · Stand 14.12.2026

Auftrag (Steuerung Konto 2, 14.12.): Umbau von Handfest zu „Angebote & E-Rechnung“ nach `docs/LEITBILD_VERFAHREN.md`
(Tabelle Nr. 9, Zweig `claude/project-thread-cznay1`): Branchenführer bestimmen und erforschen, `Apps/Handfest/LEITBILD.md`,
Soll mit Kernfunktionen und Menüführung des Branchenführers, eigenes Aussehen, Entwurfsseite (Design-Artifact) mit Platz 1–4
je Bildschirm, danach mit Platz 1 als vorläufiger Wahl bauen (Vorbild: Fangbuch, Zweig `claude/fangbuch-leitbild`,
`Apps/Fangbuch/entwuerfe/`). Zielgruppe: Handwerker und Kleinbetriebe; E-Rechnung (XRechnung/ZUGFeRD), Normen aus
öffentlichen Quellen belegen; steuerliche/rechtliche Zusagen sind FRAGE an den Inhaber.

Arbeitszweig: `claude/handfest-erechnung` (von `claude/project-thread-hebc7k`). Commits nur mit `[skip ci]`.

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
    `BusinessPlanView` (nach dem Fragebogen). Gratis 3 Dokumente (`NewDocument.mayCreate`), dann Bezahlseite.
  - Alte Mieter-Bildschirme gelöscht (CaseDetail, Home, OtherViews, Parts, ProblemResult, QuickQuestions, Report).
    `Models.swift`, `Planner.swift`, `QuoteReader.swift` bleiben (Foto-Auswertung, alte Tests). SwiftData-Container entfernt.
  - Fragebogen: Gewerk, Kleinunternehmer (Ja setzt § 19 in den Firmendaten), Kunden, Info E-Rechnung.
    Bezahlseite-Vorteile neu. Texte DE+EN komplett neu (`check_strings.py` OK), Kamera-Text neu.
  - Tests: `Tests/BillingStoreTests.swift` neu (Nummern, Umwandeln, Abschlag, § 19, Summen/Zahlungen, Speichern+Laden,
    Duplizieren, Beispieldaten, Eingaben), `HandfestTests` angepasst (Kontext, Aus-Foto-Vorschläge, Jahreszeiten-Test entfernt).
  - `APP.md` (Zweck, Bildschirme, Datenblatt: nur Fotos bei „Aus Foto“) und `screenshots.txt` neu.
  - Offline-Prüfungen: `kernimport.py` 0 Treffer; `quellwaechter.py` meldet nur die 2 DataSheet-Prüfungen, die es bei
    Handfest nicht gibt (kein `DataSheetTests`) → 0 echte Treffer.
- Netz: `apps.apple.com`, `invoicesimple.com`, `download.swift.org` gesperrt; kein Swift-Compiler in der Umgebung.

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
