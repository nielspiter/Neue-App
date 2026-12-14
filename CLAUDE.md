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

Regelwerke (`docs/ERSTER_TAG.md`, `docs/BAUHANDBUCH.md`, `docs/UEBERGABE.md`, `docs/ERFAHRUNG.md`, `docs/LEHREN.md`, `docs/abstimmung/` und die
gültigen Fassungen von `docs/PORTFOLIO.md`, `docs/MESSLATTE.md`, `docs/SCHLEIFE.md`, `docs/VARIANTEN.md`) liegen auf dem Zweig `claude/project-thread-cznay1`.
Nur lesen, nie in App-Zweige einmischen: `git fetch origin claude/project-thread-cznay1` und `git show FETCH_HEAD:docs/BAUHANDBUCH.md`.
Gleichnamige Dateien auf diesem Zweig sind ältere Fassungen.

Neue App: zuerst `docs/ERSTER_TAG.md` (Fallen am ersten Tag), dann `docs/BAUHANDBUCH.md` (Einstieg und Reihenfolge aller Regelwerke), dann `docs/NEUE_APP_HINZUFUEGEN.md`, Aufbau-Zuteilung je App: `docs/VARIANTEN.md`, Steckbrief je App: `Apps/<Name>/APP.md`.
Basis für neue Apps: Sammelzweig `claude/project-thread-hebc7k` (Standard-Zweig seit 4.12.2026; siehe `docs/UEBERGABE.md` Abschnitt 0 auf `cznay1`). Neue Apps legen nur eigene Dateien an und ändern den Kern nicht. Einrichtung durch den Inhaber: `docs/EINRICHTUNG.md`.
Der Inhaber (Niels) ist kein Entwickler: mit ihm Deutsch, einfach, ohne Fachbegriffe.

Regeln: Nutzerdaten werden nur lokal gespeichert (zur Auswertung übertragen wird nur, was im Datenblatt der App steht). Texte DE + EN (`scripts/check_strings.py`). Ehrliche Bezahlseite.
Jede App braucht echten eigenen Nutzen (Apple-Regel 4.3) und eine eigene Aufbau-Variante.

Handbuch-Regel (Inhaber, 4.12.2026): `docs/BAUHANDBUCH.md` zuerst lesen. Entscheidungen des Inhabers für mehr als eine App, überlegene Befunde aus
Tests und Vergleichen (mit Zahlen und Quelle) und teure Fehler noch in derselben Runde an den Strang „Apps zum Branchenführer optimieren“
melden, der sie dort einträgt (Einzelheiten `docs/SCHLEIFE.md`, Abschnitt „Handbuch-Regel“).

Optimierung: Jede Arbeit an Apps, Kern und Tests folgt der Schleife in `docs/SCHLEIFE.md` (Markt lesen, Soll-Konzept,
bauen, testen, übertragen, Messlatte anheben). Marktberichte: `docs/branche/`, Soll-Konzept je App: `Apps/<Name>/SOLL.md`
(Vorlage `docs/SOLL_VORLAGE.md`), gemeinsame Messlatte: `docs/MESSLATTE.md`. Punktzahl und Freigabe sind getrennt: Einreichen nur nach der
Freigaberegel der Messlatte (Fassung 3.1 Nr. 11) und mit dem Ja des Inhabers, kein Zeitdruck. Welche Apps es gibt, welche
zusammengelegt oder zurückgestellt sind und welche die Pilot-App ist: `docs/PORTFOLIO.md` (einzige gültige Liste).

Zweiter Zugang (zweites Abo, eigenes Projekt am selben Repo): zuerst `docs/ERSTER_TAG.md`, dann `docs/UEBERGABE.md` (beide auf `cznay1`). Absprache zwischen den Zugängen nur über `docs/abstimmung/` auf `cznay1`.


## Gedächtnis des Inhabers (zuerst lesen)
Alle festen Wünsche des Inhabers in Kurzform: `koordination/WUENSCHE_INHABER.md` auf `claude/project-thread-cznay1` (`git fetch origin claude/project-thread-cznay1 && git show FETCH_HEAD:koordination/WUENSCHE_INHABER.md`). Neue Wünsche dort sofort ergänzen, damit der Inhaber nichts zweimal sagen muss.

## Werkzeuge für alle Chats (Inhaber 14.12.2026, Einzelheiten `koordination/WERKZEUGE.md` auf cznay1)
Liegen als feste, geprüfte Kopien unter `.claude/skills/` (keine Hooks, kein Nachladen, keine Erlauben-Fenster):
- **design-taste-frontend** (Taste-Skill) für jedes Design (Apps, Webseiten, Entwurfsseiten). Zuerst `.claude/skills/design-taste-frontend/ZUSATZ_PROJEKT.md` – unsere Stilregeln (leicht/modern, Cal AI, kein Beige, nichts Dunkles/Schweres) haben Vorrang.
- **Superpowers** (brainstorming, writing-plans, executing-plans, systematic-debugging, test-driven-development, verification-before-completion u. a.) nach Bedarf nutzen.
  Vorrang dieser Datei: nie den Inhaber fragen, nie auf Freigabe warten – Brainstorming, Pläne und Optionen selbst entscheiden, Annahme notieren, weiterarbeiten.
- **caveman-intern**: Kurzsprache nur für Unter-Agenten-Aufträge und interne Zwischenstände. Nie im Chat an den Inhaber, nie in Dateien, die er liest, nie in Commits.
- **Freie KI-Modelle**: `qa/frei_llm.py` (auf cznay1) nur für interne Hilfsarbeit, nie Nutzer-/Patientendaten.
- Gedächtnis über Chats hinweg: `koordination/WUENSCHE_INHABER.md` (statt claude-mem). Ruflo ist nicht eingerichtet (Gründe in WERKZEUGE.md).
