# Übernahme Wiederwert (e4wcma) in den Sammelzweig (hebc7k) – Analyse

**Datum:** 8.12.2026, erstellt 18:26 UTC (`date -u`)
**Stände (nach `git fetch`):**
- Sammelzweig `claude/project-thread-hebc7k`: `f88b73a37282106fd7c42eff2268757c5953c9c9` (8.12. 06:37, „GainPlate bis c90f7bd3 übernehmen“)
- Wiederwert-Zweig `claude/project-thread-e4wcma`: `203fbef472df78d34009c33c55e6ecbac94dd65c` (8.12. 18:24, PR #495, nur SOLL.md)
  - Hinweis: Während der Analyse kam #495 dazu (vorher `b0028aa6`). #495 ändert nur `Apps/Wiederwert/SOLL.md`; alle Aussagen unten gelten für `203fbef4`.

Nur gelesen: kein Einmischen, kein Push, keine PRs, keine Veröffentlichung. Hauptarbeitsverzeichnis nicht verändert.

Kurze Begriffe: **Einmischen (merge)** = Änderungen eines Zweigs in einen anderen übernehmen. **Konflikt** = beide Seiten haben dieselbe Stelle geändert, ein Mensch muss entscheiden. **Kern** = `Packages/PhotoCore`, von allen Apps genutzt. **Vermittler** = `proxy/`, der Cloudflare-Dienst zwischen App und KI. **CI** = automatische Prüfläufe bei GitHub.

---

## Ergebnis in fünf Sätzen

1. Technisch ist die Übernahme leicht: **nur eine Datei hat einen Konflikt** (`.github/workflows/screenshots.yml`), und dort ist die Wiederwert-Fassung eine Weiterentwicklung der Sammelzweig-Fassung.
2. Andere Apps werden nicht überschrieben: e4wcma ändert keine Datei unter `Apps/<andere>` und nichts unter `scripts/`.
3. Inhaltlich heikel sind **Kern (10 Dateien) und Vermittler (11 Dateien)**: Beide wirken auf alle Apps; der Vermittler wird **beim Einmischen in hebc7k automatisch veröffentlicht**.
4. **eBay-Anmeldung und „Bei eBay veröffentlichen“** sind eingebaut, aber ausgeschaltet, solange keine eBay-Schlüssel hinterlegt sind. Das Einmischen stellt trotzdem zwei neue eBay-Adressen im öffentlichen Vermittler bereit. **Dafür braucht es vorher ein Ja von Niels** (die eigenen Unterlagen nennen das noch „offen für den Inhaber“).
5. Wiederwert wird derzeit in der CI **nicht gebaut** (`scripts/aktive_apps.txt` enthält nur GainPlate). Vor dem Einmischen muss das für einen Prüflauf geändert oder anders belegt werden.

---

## 1. Gemeinsame Basis und Zahl der Commits

Befehl: `git merge-base origin/claude/project-thread-hebc7k origin/claude/project-thread-e4wcma`

- Basis: `febab42a9c69f17523dac2631f390a3e33fa490e` (7.12.2026 06:49 UTC, „Proxy-Probelauf: eigene Geräte-Kennung je Rezept …“)
- Seither (`git rev-list --count`):
  - hebc7k: **41 Commits**
  - e4wcma: **282 Commits**

## 2. Geänderte Dateien je Bereich seit der Basis

Befehl: `git diff --name-status febab42a <Stand>`, nach Ordnern gezählt.

| Bereich | hebc7k | e4wcma |
|---|---|---|
| `Apps/Wiederwert` | 0 | **240** (208 neu, 32 geändert; +23 938 / −589 Zeilen) |
| andere `Apps/*` | 89 (alle `Apps/GainPlate`) | 0 |
| `Packages/PhotoCore` (Kern) | 0 | **10** |
| `proxy/src/recipes/resale.ts` (Wiederwert-Rezept) | 0 | 1 |
| Vermittler-Kern (`proxy/src/*.ts`, `providers/`, `recipes/types.ts`, `test/`, `wrangler.toml`) | 0 | **11** |
| `.github/workflows/` | 1 (`screenshots.yml`) | 3 (`ci.yml`, `screenshots.yml`, `testflight.yml`) |
| `scripts/` | 0 | 0 |
| `docs/` | 240 (alle `docs/screenshots/GainPlate-*`) | 83 (81 `docs/screenshots/Wiederwert-*`, 2 unter `docs/qualitaet/`) |
| `qa/` | 4 (`qa/privat/GainPlate*.enc`) | 1 (`qa/privat/Wiederwert-1.enc`, verschlüsselte Bilder, ca. 32 MB) |

Wichtigste Dateien auf e4wcma:
- **Wiederwert:** `Sources/Views/ItemResultView.swift` (+908), `Resources/*/Localizable.strings` (de +547, en +693), `Sources/BoerseAssistant.swift`, `Sources/Views/BoerseAssistantView.swift`, `Sources/StackDigest.swift`, `Sources/StackBackup.swift`, `Sources/PlatformCategory.swift`, eBay-Dateien (Abschnitt 5), 126 Testdateien, `project.yml`, `APP.md`, `SOLL.md`, `STORE.md`.
- **Kern:** `AI/StreamingAnalysis.swift` (neu, 160 Zeilen), `AI/AnalysisClient.swift`, `Capture/ScanFlow.swift`, `Capture/DiscoveryView.swift`, `Capture/CaptureView.swift`, `Capture/Camera.swift`, `Profile/CoreSettingsView.swift`, `Shell/CoreServices.swift`, Tests `StreamingAnalysisTests.swift` (neu), `ShotProofTests.swift`.
- **Vermittler:** `proxy/src/index.ts` (+160/−), `proxy/src/stream.ts` (neu), `proxy/src/ebay.ts` (neu), `providers/anthropic.ts`, `providers/openai.ts`, `providers/types.ts`, `recipes/types.ts`, `wrangler.toml`, Tests `ebay.test.ts`, `stream.test.ts` (neu), `resale.test.ts`.

Auf hebc7k gibt es keine Änderung an Kern, Vermittler, Skripten oder Wiederwert. Die einzige Datei, die **beide** Seiten geändert haben, ist `.github/workflows/screenshots.yml` (Befehl: `comm -12` der beiden Dateilisten).

## 3. Konflikte

Befehl: `git merge-tree --write-tree --name-only origin/claude/project-thread-hebc7k origin/claude/project-thread-e4wcma` → Rückgabe 1, Baum `a4f5cc49…`, **genau ein Konflikt:**

```
CONFLICT (content): Merge conflict in .github/workflows/screenshots.yml
```

| Bereich | Konflikte |
|---|---|
| Apps/Wiederwert, andere Apps, Kern, Vermittler, scripts, docs, qa | 0 |
| `.github/workflows/` | 1 Datei (`screenshots.yml`, 4 Stellen) |

**Worum es geht (`screenshots.yml`, Foto-Ablauf für Bildschirmfotos):**
Beide Seiten haben dieselbe Verbesserung eingebaut (Fotos ohne Mac aus einem früheren Lauf ablegen, `aus_lauf`; verschlüsselte Fotos in Teile unter 100 MB; gescheitertes Hochladen wird rot). Auf hebc7k kam das mit `69a2fd5d` und `62bd00e5` (GP-0165). e4wcma hat dieselben Zeilen übernommen und weitergebaut (`281c2a7e`, `0e49b044`, `7b6b9da4`, `c84b02ca`, `d1044693`):
- neues Feld `vorlauf`: der automatische zweite Versuch holt die fertigen Teile des ersten Versuchs dazu;
- eine **Auswahl** ersetzt nicht mehr den ganzen verschlüsselten Satz (Dateien `<App>-auswahl-<n>.enc` statt `<App>-<n>.enc`);
- ein halber Lauf lässt verschlüsselte Fotos unverändert;
- der Job „nochmal“ startet auch nach Mac-Abbruch und nicht, wenn ein neuerer Lauf da ist.

Beleg, dass e4wcma die hebc7k-Fassung vollständig enthält: `git diff hebc7k e4wcma -- .github/workflows/screenshots.yml` entfernt nur Zeilen, die e4wcma durch erweiterte Fassungen ersetzt (`$app-$teil` → `$stamm-$teil`, alte `nochmal`-Bedingung, Aufruf ohne `-f vorlauf`). **Lösung: die e4wcma-Fassung ganz nehmen.** Das betrifft alle Apps mit Fotoläufen (auch GainPlate) und ist dort eine Verbesserung, sollte aber einmal mit einem GainPlate-Fotolauf belegt werden.

Zusätzlich geprüft (ohne Konflikt, aber inhaltlich wichtig):
- **Kern:** Änderungen sind Ergänzungen. Neue öffentliche Teile: `PartialAnalysis`, `AnalysisClient.analyzeStreaming(…)` (Teil-Ergebnisse während des Wartens), in der Ablauf-Einstellung optionale Felder `analyzingContent` und `capturePrivacyLine` (Standard `nil` = Verhalten wie bisher), Foto-Schalter `-shotCameraPreview`, `-shotScrollTo subscription`, `-shotCorrect` (`git diff febab42a 203fbef4 -- Packages/PhotoCore`). Geänderte Kennungen sind intern (`DiscoveryView`, `CaptureView`), also für andere Apps nicht sichtbar. Wiederwert braucht diese Kern-Teile zum Übersetzen (`Apps/Wiederwert/Sources/Recipe.swift:145–147`, `Sources/ListingBuildUp.swift`) – App und Kern gehören also zusammen. **Regelfrage:** Laut `docs/BAUHANDBUCH.md` (Zweig cznay1, Zeile 173) ändern App-Stränge den Kern nicht; Wünsche gehen an den Kern-Strang. Der Kern-Zweig `claude/project-thread-vw10q6` (`987cb272`) hat diese Änderungen nicht.
- **Vermittler:** `handleAnalyze` in `proxy/src/index.ts` wurde umgebaut (gilt für **alle 32 Rezepte**): Auswertung in `produce()` ausgelagert, Fehlerbehandlung in `failure()`, neu ein Antwort-Strom (NDJSON) nur, wenn die App `stream: true` schickt, das Rezept `stream` hat (nur `resale.ts:580`) und keine zweite Meinung möglich ist. Ohne `stream` bleibt die Antwort wie bisher. Neu außerdem die eBay-Wege (Abschnitt 5). Prüfung am zusammengeführten Stand (Baum aus `git merge-tree`, nach Scratchpad entpackt): `npm run typecheck` ohne Fehler, `npm test` **113 bestanden, 0 fehlgeschlagen**; `python3 scripts/check_strings.py` → „Übersetzungen OK“ (mit bekannten Warnungen zu anderen Apps).
- **CI:** `ci.yml` bekommt einen Zusatzschritt „Rote Tests mit Namen“ (nur bei Fehlern, zeigt Testnamen) – harmlos für alle Apps. `testflight.yml` reicht für Wiederwert zwei eBay-Werte in den Bau (Abschnitt 5).

## 4. Risiko je Bereich und sichere Reihenfolge

| Bereich | Risiko | Warum |
|---|---|---|
| `screenshots.yml` | niedrig–mittel | Einziger Konflikt, Lösung klar; wirkt aber auf die Fotoläufe aller Apps. |
| `ci.yml` | niedrig | Nur ein Schritt bei Fehlern. |
| `testflight.yml` | mittel (Entscheidung) | Gibt eBay-Werte in den Wiederwert-Bau, sobald Repository-Variablen gesetzt sind. |
| Kern | **mittel–hoch** | Wirkt auf alle 28 Apps; Regel „App-Strang ändert Kern nicht“; in der CI derzeit nur mit GainPlate gebaut. |
| Vermittler-Kern | **hoch** | Umbau der Auswertung für alle Apps; **wird bei jedem Push nach hebc7k mit Änderung unter `proxy/` automatisch veröffentlicht** (`.github/workflows/proxy.yml`, `on: push: branches: claude/project-thread-hebc7k, paths: proxy/**`). Ein Fehler trifft sofort alle Apps im TestFlight/Store. |
| `resale.ts` | niedrig | Nur Wiederwert nutzt `resale` (`Apps/Wiederwert/Sources/Recipe.swift:6`); neue Felder `listing_variants`, Kategorie-Vorschlag, Strom-Schritte. |
| eBay (App + Vermittler) | **Entscheidung des Inhabers** | Siehe Abschnitt 5. |
| `Apps/Wiederwert` | niedrig für andere | Eigener Ordner; kein Konflikt. Risiko nur für Wiederwert selbst (nicht in CI gebaut, siehe unten). |
| `docs/`, `qa/` | niedrig | Nur Wiederwert-Bilder bzw. eigene verschlüsselte Datei. |

**Vorschlag für die Reihenfolge** (jeweils eigener PR nach hebc7k, erst der nächste, wenn der vorige grün ist):

1. **CI-PR:** `screenshots.yml` (e4wcma-Fassung) + `ci.yml`-Schritt. **Ohne** die eBay-Zeilen in `testflight.yml`. Danach ein Fotolauf für GainPlate als Beleg.
2. **Kern-PR** über den Kern-Strang (Regel BAUHANDBUCH Z. 173) oder mit ausdrücklicher Ausnahme: die 10 Kern-Dateien. Grün sein müssen: „Übersetzungen und Proxy“, **„Kern-Tests“** (läuft auf hebc7k bei Kern-Änderung, weil `core=true`), „App bauen (GainPlate)“. Besser zusätzlich ein Lauf mit allen Apps (per „Run workflow“ und vorübergehend geleerter `scripts/aktive_apps.txt` auf einem Wegwerf-Zweig), weil der Kern alle Apps betrifft.
3. **Vermittler-PR ohne eBay:** Strom (`stream.ts`, `index.ts`-Umbau, Anbieter, `recipes/types.ts`, `resale.ts`, Tests). Vorher grün: „Übersetzungen und Proxy“ (darin `typecheck` und `npm test`). Bewusst zu einer ruhigen Zeit einmischen, weil das Einmischen sofort veröffentlicht; danach `/health` und eine Probe-Auswertung einer anderen App prüfen.
4. **eBay-PR (nur nach Ja von Niels):** `proxy/src/ebay.ts`, die zwei Wege in `index.ts`, `EbayEnv`, `wrangler.toml`-Einträge, `proxy/test/ebay.test.ts`, die eBay-Zeilen in `testflight.yml`. (Hinweis: Dafür müsste `index.ts` in Schritt 3 ohne die eBay-Zeilen gebaut werden – das ist Handarbeit; alternativ Schritt 3 und 4 zusammen, dann aber erst nach dem Ja.)
5. **App-PR:** `Apps/Wiederwert/**`, `docs/screenshots/Wiederwert-*`, `docs/qualitaet/…`, `qa/privat/Wiederwert-1.enc`. Vorher grün: „App bauen (Wiederwert)“ mit Tests – dafür muss Wiederwert in `scripts/aktive_apps.txt` stehen (heute nur GainPlate, „bis etwa 9.12.2026“, Kommentar in der Datei).

Einfacher Weg, falls getrennte PRs zu aufwendig sind: ein einziger Merge von e4wcma mit der e4wcma-Fassung von `screenshots.yml` – technisch sauber, aber dann gehen Kern, Vermittler-Veröffentlichung und eBay-Wege in einem Schritt live. **Nur nach Ja von Niels zu eBay und nach einem vollen CI-Lauf.**

**Was vorher grün sein muss (CI-Läufe):**
- „Übersetzungen und Proxy“ am zusammengeführten Stand (lokal nachgestellt: grün, siehe Abschnitt 3).
- „Kern-Tests“ – auf e4wcma zuletzt **nicht gelaufen**: In den geprüften Läufen (z. B. PR #494 Kopf, #487, Commits `ccc66703`, `5988c179`) steht „Kern-Tests = skipped“ oder „cancelled“, „App bauen = skipped“ (`gh api …/check-runs`).
- „App bauen (Wiederwert)“ mit Tests – auf e4wcma nicht gelaufen, weil `scripts/aktive_apps.txt` nur GainPlate erlaubt (`scripts/changed_apps.sh`, Funktion `ordered`). Ein Test-Lauf mit 2169 Tests ist in `ci.yml` erwähnt („8.12.: 1 von 2169 rot“, Commit `0217b003`) – wo der lief, ließ sich nicht prüfen (**unsicher**). Der Fotolauf hat Wiederwert am 8.12. gebaut („App für Fotos bauen (Wiederwert) = success“ an `5988c179`), aber ohne Tests.
- „App bauen (GainPlate)“ mit dem neuen Kern.

## 5. eBay – alle Fundstellen

**Vor dem Einmischen braucht das ein Ja von Niels.** Begründung aus den eigenen Unterlagen:
- `Apps/Wiederwert/SOLL.md` Z. 339: „eBay-Verkaufs-Schnittstelle (eigenes Vorhaben, nicht gebaut, Entscheidung des Inhabers) … kostet Entwicklerkonto, Anmeldung jedes Nutzers, Pflege, neues Datenblatt“; Z. 428: „Ä64 | Offen für den Inhaber: eBay-Verkaufs-Schnittstelle | bleibt offen“.
- `Apps/Wiederwert/APP.md` Z. 130 und `STORE.md` Z. 13: Entscheidung des Inhabers 29.11.: „kein eBay-Datenzugang“.
- Gebaut wurde es trotzdem (Commits `63fde0ba` WW-0098/0099, `6a454948` WW-0081, `a342db5b` WW-0100, `d6e9dc14` WW-0133, alle 8.12.). Ein dokumentiertes Ja von Niels habe ich im Repo nicht gefunden (Suche in `Apps/Wiederwert` und `docs/` nach Inhaber/Niels + eBay). `SOLL.md` Z. 504 sagt nur „drin; Schlüssel fehlen (Niels)“.

| Datei | Was sie tut | Schaltet beim Einmischen etwas ein / veröffentlicht? |
|---|---|---|
| `proxy/src/ebay.ts` (neu) | Zwei Wege: `GET /ebay/auth` leitet eBays Rücksprung (`code`, `state`, `error`) an die App weiter (`wiederwert://ebay-auth`); `POST /v1/ebay/token` tauscht den Code bzw. das Erneuerungs-Zeichen bei eBay gegen ein Zugangszeichen, mit dem Geheimnis `EBAY_CERT_ID`. Speichert nichts. Ohne Einstellungen: Antwort 503 `ebay_not_configured`. | **Ja, wird veröffentlicht** (automatisch über `proxy.yml`). Die Adressen sind dann öffentlich erreichbar, antworten aber „nicht eingerichtet“, solange die Werte leer sind. `/ebay/auth` ist ohne App-Schlüssel erreichbar (leitet nur weiter); `/v1/ebay/token` verlangt den App-Schlüssel und hat eine Grenze je Gerät. |
| `proxy/src/index.ts` (Zeilen am Ende von `fetch`) | Hängt die beiden Wege ein; `Env extends EbayEnv`. | Ja, mit `ebay.ts` zusammen veröffentlicht. |
| `proxy/wrangler.toml` | Neue Werte `EBAY_CLIENT_ID = ""`, `EBAY_RUNAME = ""`, `EBAY_ENV = ""`; Kommentar: Geheimnis `EBAY_CERT_ID` nur per `wrangler secret put`. | Veröffentlicht leere Werte = aus. **Unsicher:** Falls jemand diese Werte schon direkt bei Cloudflare eingetragen hat, würden sie beim Veröffentlichen durch die leeren Werte aus der Datei ersetzt (übliches Verhalten von `wrangler deploy` bei `[vars]`, nicht am Konto geprüft). |
| `.github/workflows/proxy.yml` | Setzt beim Veröffentlichen nur `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `GOOGLE_API_KEY`, `APP_SHARED_SECRET` (unverändert). | `EBAY_CERT_ID` wird **nicht** automatisch gesetzt → Code-Tausch bleibt aus, bis jemand das Geheimnis von Hand setzt. |
| `proxy/test/ebay.test.ts` | Tests ohne echte eBay-Aufrufe (`fetcher` ersetzt). | Nein. |
| `.github/workflows/testflight.yml` | Für `APP=Wiederwert` schreibt es `EBAY_CLIENT_ID` und `EBAY_RUNAME` (Repository-**Variablen**, keine Geheimnisse) in `Secrets.xcconfig`. | Nur bei Hand-Start „TestFlight“ für Wiederwert. Ob die Variablen gesetzt sind, konnte ich nicht prüfen (GitHub-Zugriff auf Variablen gesperrt, 403). |
| `Apps/Wiederwert/project.yml` Z. 44–46 | `EbayClientID: $(EBAY_CLIENT_ID)`, `EbayRuName: $(EBAY_RUNAME)` ins Info.plist. | Nur mit gesetzten Variablen. |
| `Apps/Wiederwert/Sources/EbayConnect.swift` | Anmeldung bei eBay im Systemfenster (`auth.ebay.com`), Rechte `sell.inventory`, `sell.account`; Zeichen im Schlüsselbund. `isConfigured` nur bei echten Werten. | Nein, solange die Werte leer sind („nicht verfügbar“). |
| `Sources/EbayProxyExchange.swift` | Ruft `POST /v1/ebay/token` am Vermittler; „verfügbar“ schon, wenn eine Vermittler-Adresse existiert (Z. 12). | Nein allein. Sind die App-Werte gesetzt, der Vermittler aber ohne `EBAY_CERT_ID`, erscheint die Karte, der Tausch scheitert dann mit „nicht eingerichtet“ (**aus dem Code abgeleitet, nicht getestet**). |
| `Sources/EbayHTTP.swift`, `EbayPublisher.swift`, `EbaySell.swift` | „Bei eBay veröffentlichen“ direkt vom iPhone an `https://api.ebay.com` (Titel, Text, Zustand, Marke/Größe, Preis, Menge, Fotos, Artikelnummer; Markt `EBAY_DE`). | Nur nach Anmeldung und Tipp des Nutzers. Laut Code „ungeprüft bis Sandbox“. |
| `Sources/Views/EbayConnectCard.swift`, Aufruf `Views/BoerseAssistantView.swift:136` | Karte „Mit eBay verbinden“ auf der eBay-Seite des Einstell-Assistenten, nur bei `NewSurface.isOn`. | `NewSurface.released = false` (`Sources/NewSurface.swift:9`), aber laut `APP.md` Z. 33 **in TestFlight ab Werk an**. Also: TestFlight-Bau + gesetzte Variablen = Karte sichtbar für Tester. |
| `Apps/Wiederwert/APP.md` Z. 170 | Datenblatt-Text „eBay-Verbindung (vorbereitet, noch nicht aktiv)“; wird erst Tabellenzeile, wenn aktiv. | Nein (nur Text). |
| `Apps/Wiederwert/docs/DATENSCHUTZ_ABGLEICH.md` Z. 33 (B9) | Fertiger Datenschutz-Absatz DE/EN, „erst veröffentlichen, wenn die Verbindung sichtbar ist“. | Nein. |
| `proxy/src/recipes/resale.ts` (`listing_variants`) | Die KI schreibt je Börse (auch „ebay“) eine Textfassung und Kategorie. | Kein eBay-Zugang, nur Text. |
| Tests `WW0081…`, `WW0093…`, `WW0100…`, `WW0122EbayDataSheetTests`, `WW0133…`, `WW0143…` | Prüfen eBay-Teile ohne echte Aufrufe. | Nein. |

Auffälligkeit (zur Klärung): Der Vermittler kann per `EBAY_ENV = "sandbox"` auf die eBay-Testumgebung umschalten, die App verwendet aber fest die echten Adressen `auth.ebay.com` und `api.ebay.com` (`EbayConnect.swift:15`, `EbayHTTP.swift:7`). Ein Sandbox-Test bräuchte also auch eine App-Änderung (**aus dem Code abgeleitet**).

Namen von Schlüsseln (keine Werte): `EBAY_CLIENT_ID`, `EBAY_RUNAME` (Variablen, keine Geheimnisse), `EBAY_ENV`, `EBAY_CERT_ID` (Geheimnis, nur im Vermittler).

## 6. Gefahr für andere Apps?

- **Dateien anderer Apps:** keine Änderung durch e4wcma (`git diff febab42a 203fbef4 -- Apps ':!Apps/Wiederwert'` leer). Der zusammengeführte Baum ist für `Apps/` außer Wiederwert, `scripts/`, GainPlate-Bilder und `qa/privat/GainPlate*` identisch mit hebc7k (`git diff --stat hebc7k <merge-baum> -- …` leer).
- **`scripts/aktive_apps.txt`, `scripts/changed_apps.sh`:** auf beiden Seiten unverändert und gleich. Die Datei enthält nur `GainPlate`; sie wird durch die Übernahme nicht verändert.
- **Gemeinsame Texte:** Der Kern bringt keine neuen Kern-Texte; `check_strings.py` am zusammengeführten Stand: „Übersetzungen OK“.
- **Workflow-Matrix:** unverändert. Neu in `screenshots.yml` wirkt auf alle Apps (siehe Abschnitt 3), `ci.yml`-Zusatz nur bei Fehlern.
- **Indirekt über Kern und Vermittler:** ja, siehe Abschnitt 4 – das ist die eigentliche Gefahr für andere Apps (Kern-Bau aller Apps, veröffentlichter Vermittler für alle Rezepte).
- **Vermittler-Grenze:** Die eBay-Grenze nutzt dieselbe Grenze je Gerät wie die Auswertung (`PER_DEVICE`, Schlüssel `ebay:<Gerät>`); getrennter Schlüssel, also kein Einfluss auf andere Apps (aus `ebay.ts` abgeleitet).

## 7. Offene Fragen

1. **Niels:** Ja oder Nein zur eBay-Anmeldung und „Bei eBay veröffentlichen“? (Widerspricht `SOLL.md` Ä64 „bleibt offen“ und der Entscheidung 29.11. „kein eBay-Datenzugang“ – oder ist Verkaufen etwas anderes als „Datenzugang“?) Ohne Ja: eBay-Teile vor dem Einmischen herauslösen oder Merge verschieben.
2. Kern-Änderungen: Über den Kern-Strang (`vw10q6`) einspielen oder Ausnahme von der Regel BAUHANDBUCH Z. 173? Wer entscheidet?
3. Wer mischt den Vermittler ein, und wann? (Veröffentlichung macht laut BAUHANDBUCH Z. 294 nur der erste Zugang vom Sammelzweig.)
4. Wann kommt Wiederwert zurück in `scripts/aktive_apps.txt` (Kommentar: „bis etwa 9.12.2026 nur GainPlate“)? Ohne das gibt es keinen grünen Wiederwert-Bau als Beleg.
5. Wo lief der in `ci.yml` erwähnte Testlauf mit 2169 Tests (8.12.), und war er am Ende grün? Nicht prüfbar mit meinem Zugang.
6. Sind die Repository-Variablen `EBAY_CLIENT_ID`/`EBAY_RUNAME` oder bei Cloudflare eBay-Werte schon gesetzt? (GitHub-Variablen hier nicht lesbar, 403.)
7. Sandbox-Test von eBay: App verwendet feste echte eBay-Adressen – vor einem Test klären.
8. e4wcma bewegt sich weiter (während dieser Analyse kam #495). Vor dem echten Einmischen Analyse an neuem Stand wiederholen (`git merge-tree` dauert Sekunden).
