# Restitu (Projekt-id sammelklagen, früher „Mitklage“)

Geld zurückholen ohne Provision: Fahrgastrechte (Flug VO 261/2004, Bahn VO 2021/782, Fernbus VO 181/2011) nach Gesetz auf dem iPhone berechnen,
eigenes Anschreiben, Fristen-Wache mit Erinnerung, Schlichtung (söp); Verbandsklagen (Abhilfe-/Musterfeststellungsklage, VDuG) finden und Anmeldung vorbereiten
(Registerfelder zum Kopieren, kein Brief, keine Zahlfrist). Keine Foto-KI, kein Proxy: Bordkarten-Strichcode (IATA BCBP) wird mit VisionKit auf dem Gerät gelesen. Daten nur lokal (SwiftData).

- Bundle com.nielspiter.restitu · Abos restitu.plus.yearly 19,99 € / restitu.plus.monthly 2,99 €, 7 Tage gratis · gratis: Prüfen + 1 offene Akte
- Grundstil „Tinte“ #1D3C8F (Stilregister), Platz 1 laut `Apps/Sammelklagen/entwuerfe/v2/` (Fristen V5, Prüfen V4, Verfahren V2, Fall V2, Akten V3, Bezahlseite V2, Ich V2)
- Reiter: Fristen · Prüfen · Verfahren · Akten · Ich (eigene Leiste, RootView)
- Sprachen: de en fr es it pt nl pl, Auswahl unter Ich → Sprache
- Katalog `Resources/verfahren.json` (`updated` + `proceedings`, Texte je Sprache in `i18n`, Registerlink `register`): nur Einträge mit Quelle; `verified: false` bis zur Prüfung im BfJ-Verbandsklageregister (Hürde).
  Die App lädt dieselbe Datei von `raw.githubusercontent.com/nielspiter/Neue-App/claude/project-thread-hebc7k/Apps/Restitu/Resources/verfahren.json` nach (nur Abruf, keine Nutzerdaten); offline gilt die mitgelieferte oder zuletzt geladene Fassung.
  **Wer die Datei auf hebc7k ändert, muss `updated` erhöhen** (Tagesdatum): die App übernimmt nur einen strikt neueren Stand. Einträge mit unbekannter Art/Stand oder ohne https-Quelle werden übersprungen.
- Tests: `Tests/RulesTests.swift` (Gesetzessätze), `Tests/RestituTests.swift` (Bordkarte, Prüfung, Akten, Katalog, Erinnerungen, Brief)
- Bildschirmfotos: Startargumente `-seedDemo YES`, `-startTab deadlines|check|proceedings|files|me`
