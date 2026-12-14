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
- Läuft: Entwürfe Satz A (`entwuerfe/quellen/a/`, dieser Chat) und Satz B (`entwuerfe/quellen/b/`, zweites Modell, unabhängig),
  je 7 Bildschirme × 2; Bilder in `entwuerfe/bilder/`.
- Netz: `apps.apple.com`, `itunes.apple.com`, `invoicesimple.com`, `help.invoicesimple.com` gesperrt; nur Websuche.
- Projektseite (Artifact PY2xeB2Wor974HWYvf41ii) ist von Konto 2 nicht lesbar („no access“) → Stand nur hier und in der Meldungsdatei.

## Nächste Schritte
1. Entwürfe zusammenführen: Rangliste Platz 1–4 je Bildschirm, `entwuerfe/README.md`, `entwuerfe/auswahl.html`, Bilder
   `platz-1..7.jpg`; als Artifact veröffentlichen, Link hier und in der Meldungsdatei eintragen.
2. Bauen mit Platz 1 als vorläufiger Wahl: Menü umstellen (`Recipe.swift`, `RootView.swift`), Modelle für Rechnung/Angebot/
   Kunde/Artikel, PDF, XRechnung-CII-Export mit Tests, „Aus Foto“ über Rezept `repair` (Proxy-Rezept ggf. `quoteitems`).
   Offline prüfen (kernimport, check_strings). Kein CI-Lauf ohne Ja.
3. `APP.md` (Zweck, Datenblatt) auf den Umbau umschreiben.

## Offene Fragen an den Inhaber (noch nicht gestellt)
- Steuerliche/rechtliche Zusagen (z. B. „GoBD-konform“, „erfüllt E-Rechnungspflicht“) nur nach seinem Ja; Vorschlag: keine
  solche Zusage in der App, nur „erzeugt Dateien nach Norm X, Prüfung durch Steuerberater empfohlen“.
