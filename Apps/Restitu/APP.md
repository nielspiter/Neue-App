# Restitu (Projekt-id sammelklagen, früher „Mitklage“)

Geld zurückholen ohne Provision: Fahrgastrechte (Flug VO 261/2004, Bahn VO 2021/782, Fernbus VO 181/2011) nach Gesetz auf dem iPhone berechnen,
eigener Brief, Fristen-Wache mit Erinnerung, Schlichtung (Schlichtungsstelle Reise & Verkehr); Verbandsklagen (Abhilfe-/Musterfeststellungsklage, VDuG) finden und Anmeldung vorbereiten
(Registerfelder zum Kopieren, kein Brief, keine Zahlfrist). Keine Foto-KI, kein Proxy: Bordkarten-Strichcode (IATA BCBP) wird mit VisionKit auf dem Gerät gelesen. Daten nur lokal (SwiftData).

- Bundle com.nielspiter.restitu · Abos restitu.plus.yearly 19,99 € / restitu.plus.monthly 2,99 €, 7 Tage gratis · gratis: Prüfen + 1 offene Akte
- Grundstil „Tinte“ #1D3C8F (Stilregister), Platz 1 laut `Apps/Sammelklagen/entwuerfe/v2/` (Fristen V5, Prüfen V4, Verfahren V2, Fall V2, Akten V3, Bezahlseite V2, Ich V2)
- Reiter: Fristen · Prüfen · Verfahren · Akten · Ich (eigene Leiste, RootView)
- Sprachen: de en fr es it pt nl pl, Auswahl unter Ich → Sprache
- Katalog `Resources/verfahren.json` (`updated` + `proceedings`, Texte je Sprache in `i18n`, Registerlink `register`): nur Einträge mit Quelle; `verified: true` nur nach Vergleich mit der Einzelseite im BfJ-Verbandsklageregister; `registrationUntil` = letzter Anmeldetag.
  Die App lädt dieselbe Datei von `nielspiter.github.io/Neue-App/restitu/verfahren.json` (Quelle `docs/restitu/verfahren.json`) nach (nur Abruf, keine Nutzerdaten); offline gilt die mitgelieferte oder zuletzt geladene Fassung.
  **Nach jeder Änderung: beide Dateien gleich halten, `updated` erhöhen (Tagesdatum), `python3 Apps/Restitu/tools/pruefe_verfahren.py` laufen lassen, Seiten veröffentlichen**: die App übernimmt nur einen strikt neueren Stand. Einträge mit unbekannter Art/Stand oder ohne https-Quelle werden übersprungen.
- Flughäfen: `Resources/flughaefen.csv`, erzeugt mit `tools/flughaefen.py` (OurAirports, gemeinfrei)
- Tests: `Tests/RulesTests.swift` (Gesetzessätze), `Tests/RechtTests.swift` (Prüfbericht 24.12.2026), `Tests/RestituTests.swift` (Bordkarte, Prüfung, Akten, Katalog, Erinnerungen, Brief)
- Motiv: der eigene Brief als Blatt (`Views/Sheet.swift`), mit Stempel bei „Geld ist da“; klein in den Listen. Eigene Begrüßung (`WelcomeView`) und Bezahlseite (`PlusView`), `CoreRoot` wird nicht benutzt
- Bildschirmfotos: Startargumente `-seedDemo YES`, `-shotEmpty YES`, `-shotDraft YES`, `-shotPaid YES`, `-startTab deadlines|check|proceedings|files|me`
