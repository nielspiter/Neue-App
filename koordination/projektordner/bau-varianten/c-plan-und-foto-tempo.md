# Variante C (MacBook baut mit) und schnellere Bildschirmfotos

Stand 2.12.2026, 18:30 UTC. Vorbereitung, nichts umgestellt.

## 1. Was ändert sich, wenn das Repo privat wird

Gemessener Verbrauch (alle Läufe 1.–2.12., Minuten je Job aufgerundet, wie GitHub abrechnet):
Mac 489 Min, Linux 148 Min in etwa 1,5 aktiven Tagen. Davon Mac grob zwei Drittel Bildschirmfotos.

Hochrechnung je Monat bei heutigem Takt, mit B (Fotos nicht mehr in jedem Lauf):

| | je Monat | Gratis bei privatem Repo* | Rest |
|---|---|---|---|
| Linux-Jobs (Übersetzungen, Apps finden, KI-Testfotos, Gegenlesen) | ca. 3.000–4.500 Min | 2.000 (Free) / 3.000 (Pro über Studenten-Paket) | 0–2.500 Min |
| Mac-Jobs (Bauen + Testen + Fotos auf Abruf) | ca. 4.000–6.000 Min | Mac zählt 10-fach: ca. 200 / 300 Mac-Min | ca. 4.000–5.700 Min |

\* GitHub-Kontingente laut bisherigen Plänen; GitHub hat die Abrechnung 2026 umgestellt, Werte unsicher. Prüfen im Browser unter Settings → Billing.

Was das bei Niels' Regel „nie Kosten“ (Ausgabengrenze 0 $) heißt:
- Mac an (ca. 50 % der Zeit): Mac- und, wenn umgestellt, auch Linux-Jobs laufen auf dem MacBook, 0 €.
- Mac aus: GitHub-Mac-Kontingent reicht nur für ca. 1–2 Tage im Monat. Danach Ersatz Xcode Cloud: 25 Std. = 1.500 Min im Monat inklusive, reicht für ca. 8–10 Mac-freie Tage (ohne Fotos). Danach wartet der Bau, bis der Mac wieder an ist.
- Linux-Kontingent reicht allein nicht für den ganzen Monat. Darum die kleinen Linux-Jobs ebenfalls auf das MacBook legen, wenn es an ist (Python/Node laufen dort auch). Ist der Mac aus, laufen sie auf GitHub-Linux, bis das Kontingent leer ist.
- Gesamtrechnung je Monat: **0 €** bei Grenze 0 $. Preis dafür: an Tagen ohne Mac langsamer, am Monatsende ggf. Warten.
  Zum Vergleich ohne Grenze: Mac-Ersatz ca. 2.000–3.000 Min × 0,062 $ ≈ 125–185 $, Linux-Rest ≈ 0–15 $.

Ehrliche Einordnung: Mit B ist ein Lauf schon bei ca. 8 Min. C bringt 8 → 3–6 Min, also wenige Minuten je Lauf. Solange das Repo öffentlich ist, ist GitHub unbegrenzt gratis. Wer C nur für Tempo will, gewinnt wenig; der eigentliche Grund für privat ist der Code-Schutz vor dem Einreichen.

## 2. Reihenfolge der Schritte

| # | Schritt | Wer | Dauer |
|---|---|---|---|
| 1 | macOS auf 26.6+ aktualisieren, Xcode aus dem App Store, einmal öffnen (Lizenz bestätigen, iOS-Simulator laden) | Niels | ca. 1–2 Std. Laden, 5 Min Klicken |
| 2 | Remote-Control-Freigabe für einen Ordner auf dem Mac (z. B. ~/Claude) | Niels, 1 Klick | 1 Min |
| 3 | Bau-Programm (GitHub Actions Runner) in ~/Claude/actions-runner einrichten, XcodeGen als Einzeldatei, Xcode-Version an CI angleichen, als Hintergrunddienst starten, Label `gainplate-mac` | Claude | 15 Min |
| 4 | Ruhezustand am Netzteil aus (Systemeinstellungen → Batterie → Optionen) | Niels | 2 Min |
| 5 | Workflows umbauen: kleiner Wähler-Job prüft, ob das MacBook erreichbar ist; ja → `runs-on: [self-hosted, gainplate-mac]`, nein → GitHub-Mac solange Kontingent, sonst Xcode-Cloud-Lauf über die vorhandenen App-Store-Connect-Schlüssel starten | Claude | 1–2 Std. |
| 6 | Lesezugriff für den Wähler: fein eingeschränkter GitHub-Schlüssel (nur „Administration: lesen“ für dieses Repo) als Geheimnis `RUNNER_STATUS_TOKEN` | Niels (Geheimnis) | 3 Min |
| 7 | Xcode Cloud mit GitHub verbinden und einen Ablauf „GainPlate prüfen“ anlegen (App Store Connect → Xcode Cloud) | Claude im Browser, Niels bestätigt GitHub-Zugriff | 10 Min |
| 8 | Ausgabengrenze prüfen: Settings → Billing → Budgets, Actions 0 $, „Stop usage“ an | Niels (Geld) | 2 Min |
| 9 | Studenten-Paket (GitHub Pro gratis, mehr Kontingent) beantragen, optional | Niels | 10 Min |
| 10 | Repo privat schalten (Settings → General → Danger Zone → Change visibility) | Niels | 1 Min |
| 11 | Probe: ein Lauf mit Mac an, einer mit Mac aus | Claude | 20 Min |

Schritte 3, 5, 7 gehen vor dem Privat-Schalten, aber der Runner wird erst nach Schritt 10 mit Arbeit belegt (öffentliches Repo + eigener Mac = Fremde könnten Befehle auf dem Mac starten).

Was beim Privat-Schalten sonst passiert: Links auf Dateien im Repo (z. B. docs/screenshots für die Ansicht im Browser) sind für Fremde nicht mehr sichtbar; Claude-Stränge lesen weiter. TestFlight, Proxy, Geheimnisse bleiben unberührt.

## 3. Bildschirmfotos schneller

Befund: GainPlate hat 205 Fotos in Apps/GainPlate/screenshots.txt. Je Foto: App beenden, neu starten, feste 7 s warten (+4 s bei Analyse-Fotos), aufnehmen, Banner-Prüfung. ≈ 14 s je Foto → 48 Min. Bauen selbst ≈ 1 Min davon.

| Vorschlag | Umbau | Erwartung (GainPlate, GitHub-Mac) |
|---|---|---|
| F1 Auswahl statt alle: Fotos nach Bereich/Muster wählen (`[fotos:3s,4-]` in der Commit-Nachricht oder Eingabe beim Start), volle Liste nur einmal am Tag | nur Skript + Workflow | Teil-Lauf 2–6 Min statt 48 |
| F2 Warten bis fertig statt feste 7 s: alle 0,5 s ein Bild, aufnehmen, sobald zwei gleiche hintereinander kommen (kein Kern-Eingriff nötig) | nur Skript | 48 → ca. 25–30 Min |
| F3 Aufteilen auf 4 Macs gleichzeitig (Liste in 4 Teile, je Teil ein Job; solange öffentlich gratis) | nur Workflow | volle Liste ca. 15–18 Min (inkl. je 5 Min Bau) |
| F4 Mehrere Simulatoren auf einem Mac | Skript | auf GitHub-Mac (3 Kerne, 7 GB) kaum Gewinn, riskant; auf dem MacBook später 2–3 Simulatoren sinnvoll |
| F5 App nicht je Foto neu starten | braucht Steuerung in der App (Kern) | groß, aber Kern-Umbau; erst nach F1–F3 |
| F6 Eigener Lauf statt im Bau-Lauf | erledigt mit B | – |

Empfehlung: F1 + F2 + F3 zusammen, alles kostenlos und umkehrbar. Ergebnis: gezielte Fotos 2–6 Min, volle Liste ca. 10 Min. Zwei Foto-Läufe hintereinander vermeiden: gleiche Concurrency-Gruppe, neuer Lauf bricht alten ab.
