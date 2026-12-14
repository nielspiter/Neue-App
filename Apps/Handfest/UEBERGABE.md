# Übergabe Handfest → „Angebote & E-Rechnung“ (Bau-Chat, Konto 2) · Stand 14.12.2026

Auftrag (Steuerung Konto 2, 14.12.): Umbau von Handfest zu „Angebote & E-Rechnung“ nach `docs/LEITBILD_VERFAHREN.md`
(Tabelle Nr. 9, Zweig `claude/project-thread-cznay1`): Branchenführer bestimmen und erforschen, `Apps/Handfest/LEITBILD.md`,
Soll mit Kernfunktionen und Menüführung des Branchenführers, eigenes Aussehen, Entwurfsseite (Design-Artifact) mit Platz 1–4
je Bildschirm, danach mit Platz 1 als vorläufiger Wahl bauen (Vorbild: Fangbuch, Zweig `claude/fangbuch-leitbild`,
`Apps/Fangbuch/entwuerfe/`). Zielgruppe: Handwerker und Kleinbetriebe; E-Rechnung (XRechnung/ZUGFeRD), Normen aus
öffentlichen Quellen belegen; steuerliche/rechtliche Zusagen sind FRAGE an den Inhaber.

Arbeitszweig: `claude/handfest-erechnung` (von `claude/project-thread-hebc7k`). Commits nur mit `[skip ci]`.

## Stand (14.12.2026 ~00:50 UTC)
- Steuerung Konto 2 hat „Weiter“ gegeben (ein Platz frei). Arbeit läuft.
- Erledigt: `LEITBILD.md` (Invoice Simple, 4,9 / ca. 123.000; Abgleich Invoice2go, sevdesk/Lexware; E-Rechnung-Normen mit Quellen).
  `SOLL.md` Abschnitt 0 (Menü Rechnungen · Angebote · [+] · Kunden · Mehr, Kernfunktionen K1–K9, Preis-Vorschlag 12,99 €/Monat,
  134,99 €/Jahr, 7 Tage Test). Video-Auftrag (5 Links) und FRAGE/INFO auf cznay1 eingetragen.
- Erledigt: Entwürfe Satz A (`entwuerfe/quellen/a/`) und Satz B (`entwuerfe/quellen/b/`, zweites Modell), Rangliste in
  `entwuerfe/README.md`. **Entwurfsseite: https://claude.ai/artifact/3QgzBoV8aDph2KFRJavBgA** (gehört Konto 2; Konto 1/Inhaber
  sieht sie erst, wenn sie über „Teilen“ freigegeben ist – sonst `entwuerfe/auswahl.html` im Repo).
  **Platz 1 (vorläufige Wahl):** Start-A1 · Rechnung-B1 · Leiste-B1 · Angebote-A1 · Senden-B1 · Mehr-A1 · Gesamtbild-A1 (hell, Karten mit Schatten).
- Erledigt (nicht kompiliert, kein Mac/CI): `Sources/Billing/Billing.swift` (Beträge in Cent, Steuer je Satz, Rabatt, Nummernkreis,
  Angebot→Rechnung, Zustand, Prüfliste Pflichtangaben) und `Sources/Billing/XRechnung.swift` (XRechnung 3.0, CII), Tests
  `Tests/BillingTests.swift`. XML noch nicht mit dem KoSIT-Prüfer geprüft (GitHub-Repo des Prüfers hier nicht freigegeben).
- Netz: `apps.apple.com`, `itunes.apple.com`, `invoicesimple.com`, `help.invoicesimple.com` gesperrt; nur Websuche.
- Projektseite (Artifact PY2xeB2Wor974HWYvf41ii) ist von Konto 2 nicht lesbar („no access“) → Stand nur hier und in der Meldungsdatei.

## Nächste Schritte (Bauplan mit Platz 1, für den Nachfolger)
Regeln: nur eigene Dateien unter `Apps/Handfest/` ändern (Kern `Packages/PhotoCore` und `scripts/` nie). Commits `[skip ci]`.
Kein CI-/Mac-Lauf ohne Ja (Steuerung). Vorbild Menü-Umbau: Zweig `claude/fangbuch-leitbild` (`Apps/Fangbuch/Sources/Views/RootView.swift`,
Kern-Leiste `.dock` mit Plus in der Mitte, `ScreenshotSupport.tabID`). Vor dem Bauen: `docs/NEUE_APP_HINZUFUEGEN.md` und
Handbuch Teil E (cznay1) lesen; offline prüfen wie dort beschrieben (kernimport, Quelltext-Wächter, `python3 scripts/check_strings.py`).
1. **Speicher:** `Sources/Billing/BillingStore.swift` – `@Observable` Klasse, hält `[BillingDocument]`, `[Party]` (Kunden),
   `[LineItem]` (Artikel), `Company`; speichert als JSON in Application Support (nur Gerät). Nummern über `Numbering.next`
   (Präfix AN für Angebote, RE für Rechnungen). Beispieldaten für Bildschirmfotos (`ScreenshotSupport`).
2. **Menü (Leiste-B1):** `RootView` → Reiter Rechnungen · Angebote · [+ Neu] · Kunden · Mehr. Plus öffnet Blatt
   „Was möchten Sie schreiben?“ mit Rechnung („mit E-Rechnung als XRechnung“), Angebot („später mit einem Tipp in Rechnung
   umwandeln“), Aus Foto („KI schlägt Positionen vor · Vorschlag – bitte prüfen“).
3. **Start-A1:** `InvoiceListView` – Segment Alle/Offen/Überfällig/Bezahlt, Karte „Noch offen / Überfällig“ mit Summen,
   Zeilen Kunde · Nummer · Fälligkeit · Betrag · Zustand-Schild (offen, überfällig, bezahlt, gesendet, teilbezahlt, Entwurf).
4. **Rechnung-B1:** `DocumentEditorView` ein Formular: Kunde (Auswahl/neu), Nummer, Leistungsdatum, Zahlungsziel,
   Positionen (Menge, Einheit, Preis, MwSt 19/7/0 %, bei § 19 automatisch steuerfrei), Knöpfe „+ Position“ und „Aus Foto“,
   Rabatt %, Netto/MwSt/Brutto, Fotos, Unterschrift, Notiz; unten „Vorschau“ und „Weiter zum Senden“.
5. **Angebote-A1:** `OfferListView` mit Filtern Alle/Offen/Angenommen/Abgelehnt; Angebot öffnen → großer Knopf
   „In Rechnung umwandeln“ (`Conversion.invoice`), dazu „Abschlag 30 %“ (DocumentKind.partialInvoice) und „Duplizieren“.
6. **Senden-B1:** `SendView` – PDF-Miniatur + Betrag, Prüfliste aus `Checklist.check` (grün/gelb, Text je Key), Schalter
   „XRechnung (EN 16931)“, Satz „Die Prüfliste hilft beim Ausfüllen. Steuerliche Fragen klärt Ihr Steuerberater.“, Knopf
   „PDF und XRechnung teilen“ (ShareLink mit PDF aus `ImageRenderer`/UIGraphicsPDFRenderer und XML-Datei
   `XRechnungCII.fileName`). Danach „Als gesendet markieren“ (`sentAt`). Zahlung erfassen (Teilzahlung) in der Rechnung.
7. **Mehr-A1:** Gruppen Betrieb (Firma und Logo, Steuernummer/USt-IdNr., Bankverbindung, § 19 Schalter), Arbeiten
   (Artikel und Preise, Übersicht), Konto (Abo verwalten oder kündigen, Hilfe und Datenschutz), Fußzeile
   „Ihre Daten bleiben auf diesem iPhone“. Kern-Einstellungen (`CoreSettingsView`) dort einhängen.
8. **Aus Foto:** bestehenden Scan (`ScanFlowView`, Rezept `repair`) weiterverwenden; aus `RepairAnalysis` Kostenposten als
   `LineItem(isSuggestion: true)` mit Spanne in `detail` übernehmen; Nutzer bestätigt je Zeile. Neues Proxy-Rezept nur, wenn nötig.
9. **Aufräumen:** alte Bildschirme (Mieter-Meldung, Bilanz „gespart“, Abzeichen-Ziele) aus dem Menü nehmen; Texte DE+EN
   (`Resources/*/Localizable.strings`), Fragebogen auf Betrieb umstellen (Gewerk, Kleinunternehmer ja/nein, Firmenkunden ja/nein),
   `Recipe.swift` Bezahlseite (Vorteile: unbegrenzt Rechnungen, E-Rechnung, Aus Foto), Gratis 3 Dokumente.
10. `APP.md` (Zweck, Zielgruppe, Datenblatt: nur Fotos bei „Aus Foto“ gehen zur KI) und `screenshots.txt` nachziehen.
11. XRechnung-Ausgabe einmal mit dem KoSIT-Prüfer prüfen (braucht Zugriff auf github.com/itplr-kosit oder einen Mac-Lauf).
12. Danach Meldung „bereit für Prüflauf“ an die Steuerung (ein Lauf nur mit Ja).

## Offene Fragen an den Inhaber
- GESTELLT 14.12. (Meldungsdatei): Steuerliche/rechtliche Zusagen (z. B. „GoBD-konform“, „erfüllt E-Rechnungspflicht“) nur nach seinem Ja; Vorschlag: keine
  solche Zusage in der App, nur „erzeugt Dateien nach Norm X, Prüfung durch Steuerberater empfohlen“.
- Wahl je Bildschirm auf der Entwurfsseite (bis dahin Platz 1).
- Preis-Vorschlag 12,99 €/Monat, 134,99 €/Jahr, 7 Tage Test (Preis-Regel; Inhaber kann widersprechen).
