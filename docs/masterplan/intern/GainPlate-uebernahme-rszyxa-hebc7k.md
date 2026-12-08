# Übernahme GainPlate (rszyxa) in den Sammelzweig (hebc7k) – Analyse

**Datum:** 8.12.2026, erstellt 23:05 UTC (`date -u`), Zugang 1, Dauerlauf GainPlate (Paket GP-0257)
**Stände (nach `git fetch`):**
- Sammelzweig `claude/project-thread-hebc7k`: `f88b73a37282106fd7c42eff2268757c5953c9c9` (8.12. 06:37, „GainPlate bis c90f7bd3 übernehmen“)
- GainPlate-Zweig `claude/project-thread-rszyxa`: `ce863b0c7fb50d5e50e586ea31aa21d7e467b29b` (8.12. 23:02, PR #514, nur LIESMICH)
- Wiederwert-Zweig `claude/project-thread-e4wcma`: `941c9c267c39bee8472bbcc6a210b50b35b95988` (8.12. 22:20, PR #513)

Ich habe nur gelesen: nichts eingemischt, nichts auf die drei Zweige gepusht, keinen CI-Lauf gestartet. Die Prüfbäume sind nur lokal entstanden
(`git merge-tree`, ein Hilfs-Commit mit `git commit-tree`, nicht gepusht). Vorbild: `docs/branche/zugang2/Wiederwert-uebernahme-e4wcma-hebc7k.md`.

Kurze Begriffe wie dort: **Einmischen** = Änderungen eines Zweigs in einen anderen übernehmen; **Konflikt** = beide Seiten haben dieselbe Stelle
geändert; **Kern** = `Packages/PhotoCore`; **Vermittler** = `proxy/`.

---

## Ergebnis in fünf Sätzen

1. **rszyxa → hebc7k ist konfliktfrei** (`git merge-tree` Rückgabe 0) und berührt weder Vermittler noch andere Apps.
2. Der Kern-Anteil ist klein und rein ergänzend: 5 Kern-Dateien und 2 Kern-Tests. 4 dieser Dateien sind auf e4wcma **wortgleich**, 1 ist dort
   in der Sache gleich (CaptureView). Neu gegenüber e4wcma ist nur `alternateEntries` aus PR 488.
3. Wenn danach e4wcma folgt, bleibt **genau ein Konflikt**: `ScanFlow.swift`, drei Stellen, jeweils „beide Zeilen behalten“
   (`alternateEntries` von rszyxa neben `analyzingContent` von e4wcma). `screenshots.yml`, also der Konflikt aus der Wiederwert-Analyse,
   löst sich dann von selbst, weil rszyxa dort schon die e4wcma-Fassung trägt.
4. Am Prüfbaum mit allen drei Zweigen (Konflikt von Hand gelöst) sind `check_strings.py` („Übersetzungen OK“) und die Vermittler-Tests
   (113 von 113 bestanden) grün. Swift ist dort nicht übersetzt, weil es hier keinen Mac gibt.
5. **Empfehlung: rszyxa zuerst.** Diese Übernahme braucht keine Entscheidung des Inhabers, veröffentlicht den Vermittler nicht und nimmt den
   Konflikt aus der Wiederwert-Übernahme vorweg. e4wcma folgt danach, sobald dort das Ja zu eBay und zum Vermittler vorliegt.

---

## 1. Basis und Umfang

Befehl: `git merge-base hebc7k rszyxa` → `c90f7bd3fdb7d187a1282853df4dd153f38eab68` (8.12. 05:44, GP-0194, PR #370). Das ist genau der
Stand, den hebc7k am Morgen übernommen hat. `git rev-list --count` zählt auf hebc7k 3 421 Commits, weil das Einmischen alte Geschichte
mitbringt. Der Inhalt zählt: hebc7k hat seit der Basis **9 Dateien** geändert, rszyxa **75 Commits** gemacht.

| Bereich | hebc7k seit Basis | rszyxa seit Basis |
|---|---|---|
| `Apps/GainPlate` | 0 | **108** |
| andere `Apps/*` | 5 (Habgut, Wiederwert, Zutatenklar: nur `SOLL.md` und `docs/en-pruefung-…`) | 0 |
| Kern `Packages/PhotoCore` | 0 | **7** (5 Quellen, 2 Tests) |
| Vermittler `proxy/` | 1 (`proxy/scripts/smoke.mjs`) | 0 |
| `.github/workflows/` | 1 (`waechter.yml`, neu) | 2 (`ci.yml`, `screenshots.yml`) |
| `scripts/` | 0 | 1 (`scripts/screenshots.sh`) |
| `docs/` | 0 | 1 (`docs/qualitaet/GainPlate/LIESMICH.md`, neu) |
| `qa/` | 2 (`qa/testfotos/zutatenklar-*`) | 1 (`qa/privat/GainPlate-auswahl-1.enc`, neu, ca. 51 MB, verschlüsselt) |

Keine Datei wurde auf beiden Seiten geändert (`git diff --name-only` beider Seiten, Schnittmenge leer).

## 2. Konflikte (mit `git merge-tree` nachgeprüft)

| Prüfung | Befehl | Ergebnis |
|---|---|---|
| rszyxa allein in hebc7k | `git merge-tree --write-tree --name-only hebc7k rszyxa` | Rückgabe 0, Baum `460bc529…`, **kein Konflikt** |
| e4wcma allein in hebc7k (zum Vergleich) | `git merge-tree --write-tree --name-only hebc7k e4wcma` | 1 Konflikt: `.github/workflows/screenshots.yml` (wie in der Wiederwert-Analyse) |
| rszyxa und e4wcma gegeneinander | `git merge-tree --write-tree --name-only rszyxa e4wcma` | 1 Konflikt: `Packages/PhotoCore/Sources/PhotoCore/Capture/ScanFlow.swift`; `ci.yml`, `screenshots.yml`, `CaptureView.swift` laufen ohne Konflikt zusammen |
| **erst rszyxa, dann e4wcma** | Hilfs-Commit `72534b29` = Baum `460bc529` mit Eltern hebc7k und rszyxa; dann `git merge-tree --write-tree 72534b29 e4wcma` | Rückgabe 1, **1 Konflikt: `ScanFlow.swift`**. `screenshots.yml` ohne Konflikt. |

**Der eine Konflikt (`ScanFlow.swift`, Ablauf-Einstellung `ScanFlowConfig`), drei Stellen:** Feld, Parameter in `init` und Zuweisung. Jede
Seite fügt an derselben Stelle **eine eigene, neue Zeile** ein: rszyxa `alternateEntries` (PR 488), e4wcma `analyzingContent` (Wartezeit mit
Teil-Ergebnissen). **Lösung: beide Zeilen behalten.** Probe im Prüfbaum: Nach dem Lösen gibt es keine Konfliktmarken mehr; `alternateEntries` und
`analyzingContent` stehen je einmal als Feld, Parameter und Zuweisung. Beide haben Standardwerte (`[]` bzw. `nil`), deshalb ändert sich für
Apps, die sie nicht setzen, nichts.

Gegenprobe `CaptureView.swift` im zusammengeführten Baum: `privacyText`, `isShotPreview` und `liveCameraLayer` stehen je **einmal** da,
denn beide Zweige tragen dieselbe Übernahme (#409 auf rszyxa). Es gibt also nichts doppelt.

## 3. Kern: Abweichungen gegenüber e4wcma

Basis rszyxa/e4wcma: `df3d2d87` (GP-0164). Vergleich je Datei (`git rev-parse <Zweig>:<Datei>`):

| Kern-Datei | rszyxa | e4wcma | Verhältnis |
|---|---|---|---|
| `Capture/Camera.swift` | +2 | +2 | **wortgleich** (Foto-Startschalter `-shotCameraPreview`) |
| `Profile/CoreSettingsView.swift` | +15 | +15 | **wortgleich** (`-shotScrollTo subscription`) |
| `Shell/CoreServices.swift` | +2 | +2 | **wortgleich** |
| `Tests/ShotProofTests.swift` (neu) | +18 | +18 | **wortgleich** |
| `Capture/CaptureView.swift` | +71/−2 | +24/−2 | Gemeinsamer Teil gleich (eigener Datenschutz-Satz `privacyText`, Beispielfoto statt Kamera). **Nur rszyxa:** Reihe `alternateEntries` unter dem Auslöser (PR 488, ca. +45 Zeilen). |
| `Capture/ScanFlow.swift` | +29/−1 | +51/−5 | Gemeinsam: `capturePrivacyLine`. **Nur rszyxa:** `alternateEntries`, `AlternateEntry.systemImage`. **Nur e4wcma:** `analyzingContent`, `partial` an `DiscoveryView` (Strom-Teil). |
| `Tests/AlternateEntriesTests.swift` (neu) | +38 | – | nur rszyxa (PR 488) |
| `AI/StreamingAnalysis.swift` (neu, 160), `AI/AnalysisClient.swift`, `Capture/DiscoveryView.swift`, `Tests/StreamingAnalysisTests.swift` | – | ja | **Strom-Teil nur auf e4wcma** |

Herkunft der rszyxa-Kern-Teile:
- `366127fa` (#409, „Kern-Belege: Kamera-Datenschutz-Satz je App und Foto-Startschalter“) ist die Übernahme der Teile, die e4wcma auch hat.
- `be73c1b9` (#488, „Kern: mehrere Ausweich-Wege in der Kamera (alternateEntries) für GainPlate G-23“), Zweig `claude/konto1-kern-ausweichwege`.
  „Kern-Tests“ grün im Lauf 48126395776 (Zweig `claude/konto1-kern-ausweichwege-lauf`, `a58d1577`).
- Auf dem Kern-Zweig `claude/project-thread-vw10q6` habe ich `alternateEntries` nicht gefunden (`git grep`). **Regelfrage wie bei Wiederwert:**
  Laut BAUHANDBUCH ändern App-Stränge den Kern nicht. Der Koordinator hat 488 nach rszyxa eingemischt. Ob dafür eine Ausnahme dokumentiert
  ist, habe ich nicht geprüft.

Wirkung auf andere Apps: Alle neuen öffentlichen Teile haben Standardwerte (`alternateEntries: [] `, `capturePrivacyLine: nil`,
`AlternateEntry(… systemImage: nil)`). Der Kern wird aber für alle Apps neu übersetzt, deshalb gehört er in denselben Prüflauf (Abschnitt 6).

## 4. CI-Dateien und Skripte

| Datei | rszyxa gegen hebc7k | rszyxa gegen e4wcma | Bemerkung |
|---|---|---|---|
| `.github/workflows/screenshots.yml` | geändert (Zeitzeile je Foto, höchstens 75 Min. je Teil, PR 506/508; `vorlauf`, Auswahl-Dateien) | e4wcma hat nur **+2 Zeilen** mehr: `VORRANG_MAX_MIN: "10"` mit Kommentar „Niels 7.12.: … Wiederwert Vorrang“ | Damit enthält rszyxa die Weiterentwicklung, die in der Wiederwert-Analyse der Grund für deren Konflikt war. **Belegt durch den grünen GP-Fotolauf 48175146681** (8.12., 101 Fotos, abgelegt `e3fc9b0e`). |
| `.github/workflows/ci.yml` | geändert | e4wcma **+2 Zeilen** (`VORRANG_MAX_MIN: "10"`, PR 504) | Nach dem Einmischen beider Zweige stehen sie drin (Prüfbaum: je 1 Treffer in `ci.yml` und `screenshots.yml`). |
| `.github/workflows/testflight.yml` | gleich | e4wcma +8 (eBay-Werte für Wiederwert) | Für GainPlate unverändert. |
| `.github/workflows/proxy.yml` | gleich | gleich | Wird bei einem Push nach hebc7k nur ausgelöst, wenn sich etwas unter `proxy/**` ändert. **rszyxa ändert nichts unter `proxy/`, also keine Veröffentlichung des Vermittlers.** |
| `.github/workflows/waechter.yml` | nur hebc7k (neu) | – | Bleibt erhalten. |
| `scripts/screenshots.sh` | geändert | **wortgleich** | – |

## 5. `scripts/aktive_apps.txt`

Auf hebc7k, rszyxa und e4wcma ist die Datei gleich. Sie enthält nur `GainPlate`, mit dem Kommentar „Bis etwa 9.12.2026 nur GainPlate … danach
Wiederwert wieder dazu.“ Was das für die Übernahme heißt:
- **Für rszyxa allein reicht das**, weil nur GainPlate neuen App-Code bringt. Der Kern-Anteil betrifft aber alle Apps. Bei einem Push nach hebc7k
  mit Kern-Änderung setzt `ci.yml` `core=true` (Zeile 54–56) und lässt „Kern-Tests“ laufen. Gebaut wird trotzdem nur, was in der Liste steht.
- **Spätestens mit e4wcma** muss `Wiederwert` in die Liste, sonst gibt es keinen grünen Wiederwert-Bau auf dem gemeinsamen Kern. Am besten
  in einem eigenen kleinen PR direkt nach der GainPlate-Übernahme. So baut der erste Lauf mit beiden Kern-Teilen auch GainPlate mit.
- Wer `aktive_apps.txt` ändert, entscheidet der Koordinator bzw. die Pause des Inhabers. Diese Analyse ändert sie nicht.

## 6. Reihenfolge zusammen mit e4wcma (Empfehlung)

**rszyxa zuerst**, weil:
- konfliktfrei gegenüber hebc7k (Abschnitt 2),
- keine Änderung am Vermittler, also keine automatische Veröffentlichung (Abschnitt 4),
- keine offene Entscheidung des Inhabers. Bei e4wcma sind eBay (Wiederwert-Analyse, Abschnitt 5) und die Veröffentlichung des
  Vermittler-Umbaus offen,
- kleinerer Kern-Anteil (nur Ergänzungen, Kern-Tests für 488 grün),
- es nimmt den `screenshots.yml`-Konflikt der Wiederwert-Übernahme vorweg: Danach bleibt für e4wcma nur `ScanFlow.swift` mit „beide behalten“.

Schritte (jeweils ein PR nach hebc7k; der nächste erst, wenn der vorige grün ist):

1. **GainPlate-PR:** rszyxa → hebc7k. Kein `[skip ci]`, damit „Übersetzungen und Proxy“, „Kern-Tests“ (`core=true`) und „App bauen (GainPlate)“
   mit Tests auf genau dem Merge-Stand laufen. Höchstens ein GP-CI-Lauf gleichzeitig, also nicht parallel zu einem GP-Fotolauf.
2. **aktive_apps-PR** (falls der Koordinator die Pause dann aufhebt): `Wiederwert` dazu. Das gibt einen grünen Bau beider Apps auf dem Kern von
   Schritt 1.
3. **e4wcma-PR(s)** nach dem Plan der Wiederwert-Analyse (Kern, Vermittler ohne eBay, eBay nur nach Ja, App), mit der Lösung „beide Zeilen
   behalten“ in `ScanFlow.swift`. Danach müssen „Kern-Tests“, „App bauen (GainPlate)“ **und** „App bauen (Wiederwert)“ grün sein, weil
   `ScanFlowConfig` beide Felder bekommt.

Falls e4wcma doch zuerst geht: Dann löst dessen PR den `screenshots.yml`-Konflikt (e4wcma-Fassung nehmen). Die GainPlate-Übernahme hat danach
wieder genau den `ScanFlow.swift`-Konflikt mit derselben Lösung. Machbar, aber GainPlate wartet dann auf die Entscheidungen zu eBay und zum
Vermittler.

## 7. Was auf genau dem Stand vor dem Upload laufen muss

Für TestFlight Block 2 von GainPlate (Bauweg `testflight.yml`, nur von Hand). Die Liste stimmt mit
`Apps/GainPlate/docs/testflight-block-2.md` Abschnitt 3 überein, hier auf den hebc7k-Stand bezogen:

1. **Grüne CI auf dem hebc7k-Kopf, der gebaut wird:** „Übersetzungen und Proxy“, „Kern-Tests“, „App bauen (GainPlate)“ mit Tests (und
   „App bauen (Wiederwert)“, sobald Wiederwert in `aktive_apps.txt` steht). Heute gibt es **auf dem rszyxa-Kopf keinen eigenen grünen
   Push-Lauf**: Die letzten Push-Läufe auf rszyxa (z. B. 48090015044, 48081446407) sind abgebrochen bzw. rot, die Einmisch-Commits danach tragen
   `[skip ci]`. Grün sind die PR-Läufe der einzelnen Pakete, z. B. PR 502 (`7f86a160`): „App bauen (GainPlate)“ und „Übersetzungen und Proxy“
   erfolgreich. Der Lauf aus Schritt 1 in Abschnitt 6 schließt diese Lücke.
2. **Frischer Fotolauf auf demselben Stand** mit derselben Auswahl wie 48175146681. Danach die Namen im Protokoll prüfen und LIESMICH
   nachtragen. Er ist nur nötig, wenn sich nach 48175146681 App- oder Kern-Code geändert hat. Bei reiner Übernahme ohne Änderung reicht der
   Nachweis „Baum `Apps/GainPlate` gleich“.
3. **Schalter nach den Antworten des Inhabers aus Block 1:** `NewSurface.released = false` (TestFlight ab Werk an über `testDefault`) und die
   Stufe-2-Voreinstellung (`Sources/Design/SurfaceStyle.swift`, `stage2DefaultsKey`) sowie E5 (Testzeit 14 vs. 7 Tage in `scripts/asc_abos.py`),
   F1 und F13. Siehe `testflight-block-2.md` Abschnitt 2.
4. **Fassungsnummer:** `Apps/GainPlate/project.yml` Zeile 19–20 (`MARKETING_VERSION 1.0.0`, `CURRENT_PROJECT_VERSION 1`). Die Nummer setzt der
   TestFlight-Ablauf; zuletzt lief er am 8.12. 06:38 auf hebc7k `f88b73a3` (48003904544, erfolgreich).
5. **Datenblatt-Gerätetest-Punkte** (`Apps/GainPlate/APP.md`, 6 Punkte, GP-0251) im Technik-Rundgang.
6. **Danach erst** den TestFlight-Lauf von hebc7k starten (Koordinator bzw. erster Zugang). Hochgeladen wird nichts im Namen des Inhabers
   ohne dessen Ja.

## 8. Offen / unsicher

1. Kern-Regel: Ist die Ausnahme für #409/#488 (Kern-Änderung über GainPlate) dokumentiert, oder soll der Kern-Anteil vorher über `vw10q6` laufen?
2. Wann wird `aktive_apps.txt` geöffnet (Kommentar „bis etwa 9.12.“)? Davon hängt ab, ob Schritt 1 schon Wiederwert mitbaut.
3. Swift ist im Prüfbaum nicht übersetzt (kein Mac). Konfliktfrei heißt noch nicht übersetzbar. Den Beleg liefert erst Schritt 1 bzw. 3 in der CI.
4. Alle Zweige bewegen sich weiter. Vor dem echten Einmischen `git merge-tree` am neuen Stand wiederholen (dauert Sekunden).
