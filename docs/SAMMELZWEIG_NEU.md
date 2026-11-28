# Neu im Sammelzweig (für alle App-Stränge)

Wer den Sammelzweig `claude/project-thread-hebc7k` einmischt, liest hier, was sich geändert hat. Neueste oben.

## 28.11.2026, 19:25 Wien (b73a74e)
- **Messlatte 2.1** (`docs/MESSLATTE.md`): Pflicht-Belegfotos je App. „Steht im Code“ zählt nicht als erfüllt.
  Der Prüf-Strang „Apps unabhängig gegenprüfen“ hat Welle-2-Selbstnoten um 15 bis 25 Punkte gesenkt
  (`docs/qualitaet/gegenpruefung.md`). In der Fortschrittsübersicht zählt nur seine Zahl.
- **Neuer A17-Satz**: „von uns nicht gespeichert, nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten“.
- **Neue Marktfunde** je App unter „Neue Marktfunde (Runde 3)“ in `docs/soll/<Name>.md` bzw. `Apps/<Name>/SOLL.md`.
- **Test-Werkzeuge**: `qa/testfotos` (KI-Testfotos, Ablauf `ki-testfotos.yml`), Rundgang im Simulator nur über
  `qa/anfrage.txt` (App-Namen eintragen), Kennzahlen in `docs/qualitaet/kennzahlen.json`. Damit lassen sich A19
  und die Stufe „Gemessen“ belegen.
- **Wochen-Abo** (`weeklyID`) nur anbieten, wo das eigene Soll es ausdrücklich verlangt.

## 28.11.2026, 19:20 Wien (5af485a)
- **Kern-Runde 1**: Zustimmungs-Seite vor der ersten Auswertung (A21); `.planThenPaywall` zeigt die Bezahlseite erst
  nach dem ersten Ergebnis. Neue Standard-Fotozeile `3-zustimmung (-shotScan YES -shotConsent YES)` in
  `scripts/screenshots.default.txt`; bei eigener `screenshots.txt` übernehmen.

## 28.11.2026, 18:55 Wien (6d1df28)
- **Bildschirmfotos** entstehen im CI-Job „App bauen“ direkt nach dem Bau (nur bei push). Der Ablauf
  „Bildschirmfotos“ läuft nur noch per Hand. Pushes bündeln: es gibt nur 5 Mac-Server.

## 28.11.2026, 18:35 Wien (481894d)
- **Proxy** wird nur noch vom Sammelzweig veröffentlicht. Neue Rezepte wirken live erst nach dem Einmischen.
