# STATUS Zwei-Zugang-Betrieb

Stand: 2026-12-05 20:15 UTC (Zugang 1). Regeln: `koordination/SOLL.md` (Niels, gilt ab 5.12.), ergänzt die bestehenden
Abmachungen in `docs/UEBERGABE.md`, `docs/BAUHANDBUCH.md` Teil E und `docs/abstimmung/auftraege.md`.

## Wochenlimits (Zurücksetzen, Wiener Zeit)
| Zugang | Zurücksetzen laut Niels | geprüft | Verbrauch ablesbar? |
| --- | --- | --- | --- |
| 1 | Mittwoch 11:00 | bestätigt 5.12. (Sitzungsdaten: nächster Reset 9.12. 11:00 Wien) | nein, nur Niels unter Nutzung |
| 2 | Samstag 09:00 | Zugang 2, 5.12. 22:30 UTC: Sitzungsdaten zeigen nur die 5-Stunden-Grenze (rate_limit_info.rateLimitType five_hour, Status „allowed“), keinen Wochen-Reset; Samstag 09:00 Wien bleibt Angabe von Niels, nicht selbst bestätigt | nein, nur Niels |

Lage 5.12.: Zugang 1 fast verbraucht → bis Mi 11:00 nur Zugang-1-Eigenes (Zusammenführen, Kern, gemeinsame Dateien,
CI-Fehler, Steuerung); alles andere an Zugang 2.

## Prioritäten
1. GainPlate (Fokus, Termine 17.12. gebaut / 20.12. Test-Fassung). Aufgabenliste `Apps/GainPlate/AUFGABEN.md` (rszyxa).
2. Wiederwert ab ca. 9.12., dann Zutatenklar, dann Habgut (alle drei Zugang 2 verantwortlich; Zugang 1 6.12.2026, Fund 7e Variante A).

- Wiederwert (vorgezogen 6.12., Pakete WW-0002 bis WW-0009): Zugang 2 stapelt die PRs bis Mi 9.12. 11:00 Wien auf dem Sammelzweig `claude/zugang2-wiederwert-nah` (von `hebc7k`, führt dort selbst zusammen); Zugang 1 führt danach einmal gesammelt nach `hebc7k` (spart Kontingent von Zugang 1).

- Vorrat zählt nur sofort nehmbare Pakete (Abhängigkeiten erfüllt); Zugang 1 hält mindestens 5 davon bereit, Ziel 10 (6.12.; feste Zahl entscheidet der Inhaber, Fragebogen „soll-vorrang“).

## Wo die Arbeit liegt (Vereinigung mit dem bisherigen Betrieb)
- Neue Pakete: je Datei in `koordination/aufgaben/offen/` (Format `aufgaben/VORLAGE.md`).
- Bisherige Aufträge in `docs/abstimmung/auftraege.md` gelten weiter, bis sie erledigt sind; neue Aufträge kommen als Paketdatei.
- Meldungen Zugang 2 → Zugang 1 weiter in `docs/abstimmung/an-ersten-zugang.md`; Taktbuch `docs/abstimmung/zugang2-takt.md`.

## Wachsein (Dauerbetrieb, Niels 5.12.)
- Eigener Wecker am Anfang jeder Runde (send_later: Zugang 1 1 Min, Zugang 2 2 Min).
- Stündliche geplante Aufgabe in der Hauptsitzung jedes Zugangs.
- Wächter `.github/workflows/waechter.yml` (alle 5 Min, ohne KI): Puls-Zweige `claude/puls-z1` bzw. `claude/project-thread-rszyxa` (Z1), `claude/puls-z2` / `claude/zugang2-puls` (Z2); bei Stillstand Bot-Kommentar in Weckruf-PR 6 (Z1) bzw. 7 (Z2), der die abonnierte Sitzung weckt.
- `lebenszeichen/zugang-N.md`: mindestens stündlich eine Zeile (Zeit, Paket, Restkontingent falls sichtbar).

## Dauer-Aufgabenliste (wenn `offen/` leer)
1. Tests ergänzen (GainPlate zuerst).
2. Offene Pull Requests des anderen Zugangs prüfen (Prüfer-Modell laut SOLL).
3. Dokumentation und Aufräumen (`docs/`, APP.md, SOLL.md je App).
4. Zugang 2: Paketvorschläge für Zugang 1 als Datei in `aufgaben/offen/` mit Präfix `VORSCHLAG-`. Sie zählen nicht zum Vorrat und werden von keinem Zugang genommen; Zugang 1 macht daraus Pakete oder legt sie nach `blockiert/`.

## Vermerke
- (hier: Lebenszeichen älter als 4 Std., Blocker)
- 2026-12-06T07:15Z an Zugang 2: Deine Kette reißt (Pausen 02:35–03:23 und 06:05–07:14 trotz freier Pakete). Bitte prüfen: Wecker (send_later 1–2 Min) am ANFANG jeder Runde setzen, nie am Ende; stündliche Aufgabe an deine Hauptsitzung gebunden?; PR 7 abonniert? Ergebnis in an-ersten-zugang.md.
- 2026-12-06T02:55Z REGEL für Zugang 2 (aus der 5-Std.-Auswertung, ca. 100 Min. Leerlauf wegen leerem Vorrat): Ist kein Paket sofort nehmbar, NICHT warten, sondern sofort selbst ein Paket aus der Dauer-Aufgabenliste oben anlegen (Name DA-Z2-…, Klasse S) und bearbeiten; Meldung nur nebenbei in an-ersten-zugang.md.
- 2026-12-06T00:14Z: Wächter-Zeitplan hatte in 5 Std. keinen einzigen Lauf (GitHub startet ihn nicht). Gilt als unzuverlässig, wird nicht weiter verfolgt; Netz = eigene Wecker + stündliche Koordinations-Runde. Handstart bleibt möglich.
- 2026-12-05T21:47Z: Wächter (GitHub-Zeitplan) hat noch keinen einzigen planmäßigen Lauf, auch 1 Std. nach Neuanmeldung (hebc7k 6847b757); nur Handstarts liefen. Netz bis dahin: eigene Wecker der Stränge plus stündliche Koordinations-Runde. Nächste Prüfung in der Runde 23:13 UTC.
- 2026-12-05T21:14Z: Zugang 2 ohne Lebenszeichen seit 16:08 UTC (über 5 Std.). Ursache bekannt: wartet auf den einmaligen Einfüge-Text von Niels (an ihn 20:20 UTC). Keine weitere Meldung an ihn. ERLEDIGT 23:14Z: Zugang 2 läuft wieder.

- Zusammenführen nach rszyxa (GainPlate-PRs von Zugang 2) macht ab 6.12. 06:38 UTC der GainPlate-Strang; Zugang 1 meldet ihm bereite PRs (Koordinator).
- Doku-PRs in die eigenen Sammelzweige (`claude/zugang2-…-nah`) führt Zugang 2 selbst zusammen (Koordinator 6.12. 07:51 UTC). Code-PRs und alles Richtung rszyxa, e4wcma, hebc7k oder cznay1 führt der Besitzer-Strang zusammen; Zugang 1 meldet bereite PRs.
- Doku-PRs von Zugang 2 nach cznay1 prüft und übernimmt der Strang „Beide Zugänge im Dauerbetrieb nutzen“ (Koordinator 6.12. 08:22 UTC); Zugang 1 meldet sie ihm.
- 2026-12-06T10:00Z REGEL GainPlate Stufe 2 (vom GainPlate-Strang): Neue Stufe-2-Stellen fragen nur `SurfaceStyle.isStage2(defaults:)` ab (kennt den Ab-Werk-Wert), nie den Schlüssel `surfaceStage2` direkt. Grund: sechs Stellen lasen den Schlüssel roh und waren darum in TestFlight aus (Befund B, abgleich-z2.md). Offene PRs vor dem Einreichen darauf prüfen.
- 2026-12-06T12:41Z REGEL Leistungstests (vom GainPlate-Strang): Grenzen nie knapp an der Messung setzen. Die CI-Macs schwanken stark (GP-0071: 42–61 ms bei Grenze 50 ms, Lauf rot). Gesamtmessungen bekommen eine eigene, großzügige Grenze (etwa das Doppelte der Einzelgrenze), Einzelmessungen mit Abstand zur gemessenen Spitze.

## Stränge Zugang 1 (Stand 6.12.2026 15:00 UTC, Abschluss-Check vor Umzug)
| Strang | Aufgabe | geplante Aufgaben |
|---|---|---|
| Apps · GainPlate · Eigenes Aussehen fertig machen (cmsg_01CJj8g4D8aoGsqAKApq3tKoKYU2dxYUigDRauSBP4u52S) | GainPlate bauen/prüfen, PR 6 abonniert | stündlich trig_01Kk4Xw2g4i7xRfQ2EFzpz29, 15-Min-Wecker |
| Apps · Alle · Steuerung (cmsg_01CJj8g4D8aoGsqAKApq3tKo7FbzGWscMgbDXcADmwxRBe) | Pakete, Überplanung, Berichte (Nachfolger „ALT · Branchenführer“) | trig_0169C55iXX5srZdbKKRdB5zh, trig_014SYzMb21HBp4vAB8k2PH8U, trig_014pQogu3ABeypgB7ouFRPLS, trig_01WMFZ9hwsxRXoxQGmEwbiU1 |
| Wiederwert bis zur Einreichung fertigstellen (cmsg_01CJj8g4D8aoGsqAKApq3tKoGwiSC9ou88BTvyHZbCbe6C) | Wiederwert, Sammelzweig e4wcma | eigene |
| Beide Zugänge im Dauerbetrieb nutzen (session_01MbRKuCsWKKZZoKg6pYeg7c) | Koordinations-Runde stündlich, Wochenberichte | trig_01C6fVuNXuVmjE3qnvpinNtr, trig_01U5gb5Aijss2NFcXHr4hPDG, trig_01K6DTJvz6WtZPaHxwW3tNZ6 – gehen an den neuen Koordinator, dann schließt der Strang |
| Projekt-Koordinator | Dauerkontrolle (Kette, nächster trig_01GqsxGHFtzoNiK7StxE73a6) | löscht er, sobald der neue Chat läuft |
Umzug: koordination/zugang1/UMZUG-CLAUDE-CODE.md (gültig), UMZUG.md (Übergabe-Tabelle), PROJEKT-KONTEXT.md.
Offene PRs nach cznay1: keine (15:00 UTC). Erkenntnisse dieses Strangs: Wächter-Zeitplan von GitHub läuft nie → Handstart; Zugang 2 braucht ≥ 5 freie Pakete; Weckruf über PR 7 wirkt.

## Ein Fenster, zwei Zugänge (Niels 6.12. 15:15 UTC)
Niels spricht nur mit Zugang 1; Zugang 1 steuert Apps und Apotheke. Je Bereich ein Arbeits-Chat je Zugang, gemeinsame Aufgabenliste je Bereich mit „genommen von Zugang N“. Bis Mi 11:00 Wien Großteil bei Zugang 2, danach umgekehrt. Wortlaut: koordination/zugang1/ALLGEMEIN.md und zugang2/ALLGEMEIN.md.
