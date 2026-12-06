# Übergabe: Strang „Apps · Alle · Steuerung“ (vorher „Apps zum Branchenführer optimieren“)

Stand 2026-12-06T14:46Z. Wechsel wegen Regel „nach der ersten automatischen Zusammenfassung wechseln“ (Niels 6.12. 14:34 UTC). Erst `LIESMICH.md`, `ALLGEMEIN.md`, dann diese Datei.

## Aufgaben dieses Strangs
1. **Vorrat für Zugang 2** (Auftrag Koordinator 6.12. 02:51): mindestens 5, Ziel 10 sofort nehmbare Pakete in `koordination/aufgaben/offen/`. Zählen: `python3 koordination/zugang1/vorrat.py` (gibt SOFORT/WARTEN aus). Zugang 2 nimmt bis zu ~1 Paket je 3 Min.
2. **Nachschub**: GainPlate-Strang (Sitzung session_01MbRKuEbMXQcR6kEfBPJUGf, per `send_message` der claude-code-remote-Werkzeuge) schreibt Blöcke „Nachschub Z2 (…)“ in `Apps/GainPlate/AUFGABEN.md` auf rszyxa; daraus GP-Pakete machen (zuletzt D260–D267 → GP-0090 bis GP-0097). Wiederwert-Strang (session_01MbRKuCApLJqqqEr8Tb2Ved) nennt Pakete per Nachricht (zuletzt WW-0030 bis WW-0032, DA-0032). Bei Knappheit beide anfragen; eigene Übertragungen aus GainPlate nach Wiederwert sind möglich.
3. **PRs melden** (Zusammenführen aus Zugang 1-Strängen ist für diesen Strang gesperrt, nicht umgehen): `bash koordination/zugang1/prs.sh`. GainPlate (rszyxa) nur mit eigenem grünem „App bauen (GainPlate)“ an den GainPlate-Strang. Wiederwert (e4wcma): CI überspringt den Bau; Zugang 2 legt Wegwerf-Zweig `claude/zugang2-ww-NNNN-lauf` an; prüfen, dass er = PR-Kopf plus nur `scripts/aktive_apps.txt` ist und „App bauen (Wiederwert)“ grün; dann an den Wiederwert-Strang. Doku-PRs nach cznay1 an den Dauerbetrieb-Strang (Thread cmsg_01CJj8g4D8aoGsqAKApq3tKo87cpMT57E4tGh5ErEtDHjF). Doku-PRs in Sammelzweige `claude/zugang2-…-nah` führt Zugang 2 selbst zusammen.
4. **Zusammengeführt → fertig/**: `gh api repos/nielspiter/Neue-App/pulls/N --jq .merged`, Paketdatei mit `git mv` nach `fertig/`.
5. **Gemeinsame Läufe Wiederwert**: nach mehreren übernommenen PRs wünscht der Wiederwert-Strang ein Paket „gemeinsamer Lauf auf genau <Stand>“ (Vorlage `fertig/WW-0029-*`), Fehler nur melden.
6. **Fragebogen** https://claude.ai/artifact/BffxDx4sMr9bX7HM8BgENY (DB `bogen/aktuell`, Version 81; nur mit url= veröffentlichen) und **Handbuch** (dieser Strang ist einziger Schreiber; Lehren in `docs/LEHREN.md`). Schleifen-Runde trig_01QiYgNz55yY8oihbN8uwZS4 (7:21/13:21 Wien) bringt die Fragebogen-Prüfung.
7. **Wecker**: Sicherungs-Wecker alle 15 Min (neue Regel 6.12. 14:36), immer genau einer offen; leere Runden still. Niels nie über Betrieb schreiben.

## Offen beim Wechsel
- PR 184 und 190 übernommen (e4wcma ffef5929). Neu: WW-0033 (Vermittler gibt `mode` check_offer nicht weiter; nur resale.ts + Tests, nicht ausrollen). Der Wiederwert-Strang schickt weitere Pakete, sobald WW-0033 läuft.
- PR 188 (GP-0094) baut noch; danach an den GainPlate-Strang.
- PR 125 (HG-0008) wartet seit Stunden auf Zugang 2 (Sammelzweig habgut-nah), ggf. erinnern.
- **DA-0032** (Belege zu 5 Datenschutz-Fragen Wiederwert): wenn fertig, daraus **eine** Fragebogen-Karte „vor dem Einreichen von Wiederwert“ (was belegt ist, was Niels tun/entscheiden muss; Cloudflare-Standardvertrag annehmen; Training/Vorhaltezeit des KI-Dienstes mit Link und Datum). Antwort an den Wiederwert-Strang.
- Fragebogen-Antworten weitergeben, wenn sie kommen: soll-vorrang, BLS, Name, Firmenname.
- Mi 9.12. 11:00 Wien: Sammelzweige nach hebc7k (Zusammenführen ist aus diesem Strang gesperrt, vorher klären).
- Regeln an Zugang 2 weitergegeben (STATUS.md): `SurfaceStyle.isStage2` statt Roh-Schlüssel; `NewSurface.isOn` bei Wiederwert; Leistungsgrenzen mit Abstand zur CI-Schwankung.
