# Projekt: Familie von Foto-KI-iOS-Apps

Ein gemeinsamer, für Kunden unsichtbarer Kern (`Packages/PhotoCore`, SwiftUI, iOS 17+) und viele
spezialisierte Apps darauf (`Apps/<Name>`). Prinzip: Foto rein, KI-Auswertung raus.

- `Packages/PhotoCore`: Design (`Theme` + `LayoutVariants`: Menüleiste, Fragebogen, Einstieg, Bezahlseite, Analyse-Moment,
  Fahrplan jeweils in mehreren Ausführungen), Fragebogen (`OnboardingFlow`), Bezahlseite + StoreKit 2 (`PaywallView`,
  `Purchases`, `AccessGate`), Kamera + Analyse-Ablauf mit bis zu vier Fotos (`ScanFlowView`), Fahrplan (`RoadmapView`),
  Preis-Baustein (`Pricing/`: `PriceEstimate`, `Marketplaces`, `MarketComparison`), Abzeichen/Serien,
  Vertrauens-Bausteine (`Components/Trust.swift`: Spanne, Sicherheitsstufe, Begründung, Quelle, Ergänzen),
  Schutz (Alter, Essstörungs-Hilfe, Hinweis, Zustimmung zur KI-Auswertung), Profil (`CoreSettingsView`), Menüleiste (`TabShell`).
  Einstieg jeder App: `CoreRoot` + `CoreServices`.
- `Apps/<Name>`: XcodeGen (`project.yml`, kein .xcodeproj im Repo), Rezept in `Sources/Recipe.swift`, Texte über `T()`.
- `proxy/`: Cloudflare Worker, vermittelt Fotos an die KI (Anbieter per `PROVIDER`: openai | anthropic), Prompts und
  JSON-Schemas je App in `proxy/src/recipes/<id>.ts` (werden automatisch gefunden). Speichert nichts.
- CI (`.github/workflows/ci.yml`): Übersetzungen, Proxy-Tests, Kern-Tests, Build + Tests jeder App auf macOS.
  `testflight.yml` lädt eine App hoch, `proxy.yml` veröffentlicht den Proxy.
- Es gibt keinen Mac in der Arbeitsumgebung: Swift wird nur in der CI kompiliert. Nach jedem Push die CI prüfen.

Neue App: zuerst `docs/BAUHANDBUCH.md` (Einstieg und Reihenfolge aller Regelwerke), dann `docs/NEUE_APP_HINZUFUEGEN.md`, Aufbau-Zuteilung je App: `docs/VARIANTEN.md`, Steckbrief je App: `Apps/<Name>/APP.md`.
Basis-Zweig für neue Apps: `claude/project-thread-t4magn`. Neue Apps legen nur eigene Dateien an und ändern den Kern nicht. Einrichtung durch den Inhaber: `docs/EINRICHTUNG.md`.
Der Inhaber (Niels) ist kein Entwickler: mit ihm Deutsch, einfach, ohne Fachbegriffe.

Regeln: Nutzerdaten werden nur lokal gespeichert (zur Auswertung übertragen wird nur, was im Datenblatt der App steht). Texte DE + EN (`scripts/check_strings.py`). Ehrliche Bezahlseite.
Jede App braucht echten eigenen Nutzen (Apple-Regel 4.3) und eine eigene Aufbau-Variante.

Optimierung: Jede Arbeit an Apps, Kern und Tests folgt der Schleife in `docs/SCHLEIFE.md` (Markt lesen, Soll-Konzept,
bauen, testen, übertragen, Messlatte anheben). Marktberichte: `docs/branche/`, Soll-Konzept je App: `Apps/<Name>/SOLL.md`
(Vorlage `docs/SOLL_VORLAGE.md`), gemeinsame Messlatte: `docs/MESSLATTE.md`. Punktzahl und Freigabe sind getrennt: Einreichen nur nach der
Freigaberegel der Messlatte (Fassung 3.1 Nr. 11) und mit dem Ja des Inhabers, kein Zeitdruck. Welche Apps es gibt, welche
zusammengelegt oder zurückgestellt sind und welche die Pilot-App ist: `docs/PORTFOLIO.md` (einzige gültige Liste).
