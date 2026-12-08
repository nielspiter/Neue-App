# GP-0165 Fotolauf: privaten Fotosatz in Teile unter 100 MB aufteilen und Fehler sichtbar machen

| Feld | Inhalt |
| --- | --- |
| Ziel | `.github/workflows/screenshots.yml` (Zeilen ~176–207) verschlüsselt alle privaten Fotos einer App in eine Datei `qa/privat/<App>.enc`. Für GainPlate sind das 126,87 MB, GitHub lehnt über 100 MB ab, der Push scheitert still und der Lauf bleibt grün (Befund Zugang 2, `docs/abstimmung/an-ersten-zugang.md` 7.12. 02:00 UTC). Damit fehlen die Bildpaare für Blindurteile (GP-0160, D214). |
| Abnahmekriterien | 1. Private Fotos je App in Teile zu höchstens ~80 MB verschlüsseln (`qa/privat/<App>-1.enc`, `-2.enc` …), alte Einzeldatei beim Schreiben entfernen. 2. Das Entschlüsseln (`scripts/qa_geheim.py` und jede Stelle, die `qa/privat/<App>.enc` liest) nimmt alle Teile. 3. Scheitert der Push, wird der Lauf rot (nicht mehr still grün). 4. Gleiche Änderung in `fotoauswahl.yml`/`ki-testfotos.yml`, falls dort dieselbe Falle steckt. 5. Ein Lauf für GainPlate legt die Teile ins Repo; danach GP-0160 wieder nach offen/. Schlüssel bleiben, wo sie sind; nichts Unverschlüsseltes ins Repo. |
| Eingaben | Zweig, auf dem der Fotolauf läuft (rszyxa), Workflow-Änderung als PR; Zusammenführen durch den GainPlate-Strang. |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine; entsperrt GP-0160 |
| Bearbeiter und Prüfer | Zugang 1 (Koordinator), vorgezogen 8.12. 03:25 UTC (Niels: keine Pausen; größter Hebel der Messlatte) |
| Ergebnis | PR 347 (https://github.com/nielspiter/Neue-App/pull/347), Zweig claude/konto1-gp-0165. Teile ≤75 MB Fotos, Push-Fehler rot. Lokal mit Probedateien geprüft. |

Angelegt von Zugang 1 (Koordinator) am 2026-12-07 05:14 UTC.

- 8.12. 05:45 UTC, Zugang 1: erledigt. Lauf 47980906195 scheiterte beim Ablegen (git rm entfernte den leeren Ordner), behoben in PR 369; abgelegt ohne Mac mit Lauf 47996121281 (aus_lauf): qa/privat/GainPlate-1.enc 153 Fotos 68,3 MB, -2.enc 150 Fotos 68,5 MB, -3.enc 13 Fotos 7,0 MB.
