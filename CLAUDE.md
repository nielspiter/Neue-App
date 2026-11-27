# Projekt: Familie von Foto-KI-iOS-Apps

Ein gemeinsamer, für Kunden unsichtbarer Kern (`Packages/PhotoCore`, SwiftUI, iOS 17+) und viele
spezialisierte Apps darauf (`Apps/<Name>`). Prinzip: Foto rein, KI-Auswertung raus.

- `Packages/PhotoCore`: Design (`Theme`), Fragebogen (`OnboardingFlow`), Bezahlseite + StoreKit 2 (`PaywallView`, `Purchases`, `AccessGate`),
  Kamera + Analyse-Ablauf mit Entdecken-Moment (`ScanFlowView`), Fahrplan (`RoadmapView`), Abzeichen/Serien,
  Schutz (Alter, Essstörungs-Hilfe, Hinweis), Profil (`CoreSettingsView`), Menüleiste mit Kamera-Knopf (`TabShell`).
  Einstieg jeder App: `CoreRoot` + `CoreServices`.
- `Apps/<Name>`: XcodeGen (`project.yml`, kein .xcodeproj im Repo), Rezept in `Sources/Recipe.swift`, Texte über `T()`.
- `proxy/`: Cloudflare Worker, vermittelt Fotos an die KI (Anbieter per `PROVIDER`: openai | anthropic), Prompts und
  JSON-Schemas je App in `proxy/src/recipes/`. Speichert nichts.
- CI (`.github/workflows/ci.yml`): Übersetzungen, Proxy-Tests, Kern-Tests, Build + Tests jeder App auf macOS.
  `testflight.yml` lädt eine App hoch, `proxy.yml` veröffentlicht den Proxy.
- Es gibt keinen Mac in der Arbeitsumgebung: Swift wird nur in der CI kompiliert. Nach jedem Push die CI prüfen.

Neue App: `docs/NEUE_APP_HINZUFUEGEN.md`. Einrichtung durch den Inhaber: `docs/EINRICHTUNG.md`.
Der Inhaber (Niels) ist kein Entwickler: mit ihm Deutsch, einfach, ohne Fachbegriffe.

Regeln: Nutzerdaten nur lokal. Texte DE + EN (`scripts/check_strings.py`). Ehrliche Bezahlseite.
Jede App braucht echten eigenen Nutzen (Apple-Regel 4.3).
