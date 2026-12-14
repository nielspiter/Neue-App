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

## Nächste Schritte
1. Wahl des Inhabers abholen (Meldungsdatei/Steuerung); bis dahin Platz 1.
2. Bauen mit Platz 1 als vorläufiger Wahl: Menü umstellen (`Recipe.swift`, `RootView.swift`), Modelle für Rechnung/Angebot/
   Kunde/Artikel, PDF, XRechnung-CII-Export mit Tests, „Aus Foto“ über Rezept `repair` (Proxy-Rezept ggf. `quoteitems`).
   Offline prüfen (kernimport, check_strings). Kein CI-Lauf ohne Ja.
3. `APP.md` (Zweck, Datenblatt) auf den Umbau umschreiben.

## Offene Fragen an den Inhaber (noch nicht gestellt)
- Steuerliche/rechtliche Zusagen (z. B. „GoBD-konform“, „erfüllt E-Rechnungspflicht“) nur nach seinem Ja; Vorschlag: keine
  solche Zusage in der App, nur „erzeugt Dateien nach Norm X, Prüfung durch Steuerberater empfohlen“.
