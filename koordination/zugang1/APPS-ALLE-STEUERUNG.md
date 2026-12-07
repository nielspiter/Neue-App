# Übergabe: Strang „Apps · Alle · Steuerung“ (vorher „Apps zum Branchenführer optimieren“)

Stand 2026-12-06T14:46Z. Wechsel wegen Regel „nach der ersten automatischen Zusammenfassung wechseln“ (Niels 6.12. 14:34 UTC). Erst `LIESMICH.md`, `ALLGEMEIN.md`, dann diese Datei.

## Aufgaben dieses Strangs
1. **Vorrat für Zugang 2** (Auftrag Koordinator 6.12. 02:51): mindestens 5, Ziel 10 sofort nehmbare Pakete in `koordination/aufgaben/offen/`. Zählen: `python3 koordination/zugang1/vorrat.py` (gibt SOFORT/WARTEN aus). Zugang 2 nimmt bis zu ~1 Paket je 3 Min.
2. **Nachschub**: GainPlate-Strang (seit 6.12. 14:48 UTC: „Apps · GainPlate · Eigenes Aussehen fertig machen“, Strang cmsg_01CJj8g4D8aoGsqAKApq3tKoKYU2dxYUigDRauSBP4u52S, Sitzung cse_01MbRKuDkfKoBQ4xS7SVrcoJ, per `message_thread`; alter Strang abgeschlossen) schreibt Blöcke „Nachschub Z2 (…)“ in `Apps/GainPlate/AUFGABEN.md` auf rszyxa; daraus GP-Pakete machen (zuletzt D260–D267 → GP-0090 bis GP-0097). Wiederwert-Strang (session_01MbRKuCApLJqqqEr8Tb2Ved) nennt Pakete per Nachricht (zuletzt WW-0030 bis WW-0032, DA-0032). Bei Knappheit beide anfragen; eigene Übertragungen aus GainPlate nach Wiederwert sind möglich.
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
- Mi 9.12. 11:00 Wien: Sammelzweige nach hebc7k (Zusammenführen ist aus diesem Strang gesperrt, vorher klären). Dabei mitnehmen (Koordinator 6.12. 15:05 UTC): PR 191 / WW-0033, Änderung in `proxy/src/recipes/resale.ts` und `proxy/test/resale.test.ts` (e4wcma eb37cf41), danach prüfen, dass „Proxy veröffentlichen“ grün ist, und dem Wiederwert-Strang melden.
- Regeln an Zugang 2 weitergegeben (STATUS.md): `SurfaceStyle.isStage2` statt Roh-Schlüssel; `NewSurface.isOn` bei Wiederwert; Leistungsgrenzen mit Abstand zur CI-Schwankung.

## Geplante Aufgaben dieses Strangs (seit 6.12. 14:48 UTC, Sitzung session_01MbRKuBYLritiTcWFmyQTcG)
- Schleifen-Runde trig_0169C55iXX5srZdbKKRdB5zh (13:21 Wien), Überplanung trig_014SYzMb21HBp4vAB8k2PH8U (18:37 Wien), stündliche Runde trig_014pQogu3ABeypgB7ouFRPLS (:48 UTC), dazu ein 15-Min-Wecker per send_later.
- 14:48 UTC Nachschub angefragt: GainPlate (D268 ff.) und Wiederwert (WW-0033 ff.).
- 14:51 UTC: WW-0034–WW-0038 (Wiederwert) und GP-0098–GP-0105 (D268–D275) angelegt, Vorrat 23 sofort. Modell-Prüfung am 1./15. jetzt hier: trig_01WMFZ9hwsxRXoxQGmEwbiU1 (alte gelöscht). Wiederwert-Aufgabe trig_01SDuRmovRgJC9XzZsbrsR69 fragt am 11.12., ob Niels den Wiederwert-Preisen widersprochen hat: beantwortet dieser Strang (Fragebogen prüfen).
- 15:55 UTC: DA-0032 liegt als PR 204 (Doku nach cznay1, Zusammenführen nicht durch diesen Strang). Fragebogen-Karte „vor dem Einreichen von Wiederwert“ daraus: wegen Sparbetrieb und weil Einreichen nicht ansteht, nach Mi 9.12. 11:00 Wien. Inhalt: (1) OpenAI-Konto prüfen, dass kein Daten-Teilen an ist, Bildschirmfoto; (2) App-/Datenschutzseiten-Sätze zu Training/„kurz vorhalten“/„keine Kopie“ an Store-Regel 6.12. angleichen? (MESSLATTE A17 widerspricht); (3) Null-Vorhaltung bei OpenAI anfragen ja/nein (Standard bis 30 Tage); (4) Cloudflare-Zusatzvertrag (DPA) annehmen; (5) App-Datenschutz bei Apple: Fotos, ggf. eingetippter Text und Gerätekennung.

## Umzug in den Claude-Code-Koordinator (Koordinator 6.12. 16:52 UTC)
- Nachfolger: „Apps · Koordination · Teil 1“. Bestätigung in STATUS.md abwarten („Steuerung übernommen“), dann im alten Strang alle geplanten Aufgaben löschen: trig_0169C55iXX5srZdbKKRdB5zh, trig_014SYzMb21HBp4vAB8k2PH8U, trig_014pQogu3ABeypgB7ouFRPLS, trig_01WMFZ9hwsxRXoxQGmEwbiU1.
- Für den Nachfolger offen: DA-0032-Fragebogen-Karte (siehe oben, nach Mi 11:00), PR 191 beim Einmischen Mi 9.12., PR 125 HG-0008, PR 204 (Doku DA-0032 nach cznay1), GP-PRs 213/215/216 bauen noch, WW-0043 läuft, Wiederwert-Preise-Frage am 11.12. (trig_01SDuRmovRgJC9XzZsbrsR69), Kopf-CI rszyxa 102d8d84 prüfen (rot → Paket an Zugang 2).
- Kontakte: GainPlate-Strang und Wiederwert-Strang liegen im Claude-Projekt „App bauen“ (aus Claude Code laut ALLGEMEIN.md nicht erreichbar); Meldungen dann über Dateien bzw. den Projekt-Koordinator.
- 20:52 UTC: GP-0139 (D293) gestrichen (mit GP-0120 erledigt). GP-0140 (D294 Bitte um Bewertung) nach blockiert/: braucht Kern-Baustein `reviewPromptOnce` (Vorschlag in PR 243), Kern-Aufgabe für Zugang 1 nach Mi 9.12.
- 23:54 UTC: PR 270 (DA-Z2-0015) zurückgestellt bis Leitbild-Überarbeitung ab 9.12. (nicht schließen); WW-0066 blockiert (zurückgestellt); WW-0067 nur Konzeptnotiz; WW-0068 = 268/269 auf Kopf + gemeinsamer Lauf.
- 00:50 UTC: Kern/CI-Aufgabe nach Mi 9.12.: Release-Bau (`-configuration Release`, Simulator) als Option im Wegwerf-/App-Lauf von ci.yml (Wunsch Wiederwert, Lehre Build 124). Bis dahin gilt der TestFlight-Bau als Release-Prüfung.

### Nachtrag 7.12. 04:50 UTC
- Kern/CI nach Mi 9.12.: CI baut das Uhr-Ziel von GainPlate (Schema GainPlateWatch) nicht. Prüfweg in ci.yml ergänzen (zusammen mit der Release-Bau-Option).
- Fragebogen-Karte nach Mi 9.12.: Mahlzeitnamen in der Uhr-App („Nochmal“, Favoriten) im Schutzfall zeigen? Vorerst ausgeblendet (GP-0164), Empfehlung: ausgeblendet lassen.

### Nachtrag 7.12. 17:10 UTC – Fragebogen-Karte e-ebay (mit DA-0032 am Mi 9.12. nach 11:00 Wien)
- Inhalt: eBay-Entwicklerkonto in Niels' Namen anlegen (developer.ebay.com, Lizenzbedingungen = sein Ja), danach erledigt Claude im Chrome-Profil „Apps“: Production-Keyset, RuName (Rücksprung-Adresse), Pflicht „Marketplace Account Deletion“ (Ausnahme beantragen, da kein eBay-Nutzerdatum gespeichert wird; ohne das sperrt eBay das Keyset als „Non Compliant“), Schlüssel trägt Niels bei GitHub ein (EBAY_APP_ID, EBAY_CERT_ID, EBAY_RUNAME). Volle Klick-Anleitung in der Karte, vorher aktuellen Ablauf prüfen (developer.ebay.com/api-docs/static/gs_create-the-ebay-api-keysets.html).
- Grund für Mi: Fragebogen-Änderung braucht vollständiges Neuschreiben des Dokuments (Kontingent Konto 1); WW-0081 baut bis dahin mit Attrappen.
- Karte „schlank starten“ (Hebel 3, Überplanungs-Auftrag 4.12.) ebenfalls am Mi 9.12. mit DA-0032 und e-ebay.
- Fragebogen-Karte am Mi 9.12. (mit DA-0032, e-ebay, „schlank starten“): „GainPlate: Gesundheitswert je Mahlzeit ausbauen – ja/nein?“ (Niels nannte ihn am 7.12. „Blödsinn“, zugang2/UEBERGABE.md 09:20 UTC). Bei Nein übernimmt der GainPlate-Strang PR 306 (GP-0156), bei Ja wird D308 gestrichen und der Ausbau zum Paket. PR 306 bis dahin zurückgehalten.
