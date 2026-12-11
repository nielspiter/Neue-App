# Übergabe Koordinator Apps (Zugang 1)

Stand 11.12.2026 ~14:20 UTC. Vorgänger: Chat „Apps · Koordination · Teil 1“ (session_01MbRKuBkEy8VzVofEastSnz), gewechselt nach der
Regel des Inhabers vom 11.12. (Chat ab ~150.000 Tokens selbst wechseln; Volltext `koordination/SOLL.md`, Nachträge 11.12.).
Diese Datei ersetzt den Chatverlauf. Stände werden hier ERSETZT, nicht angehängt.

## Rolle

Koordinator der App-Entwicklung (Zugang 1, Konto 1). Steuert die Bau-Chats für GainPlate und Wiederwert, startet Prüfläufe und
Testversionen, merged, hält die gemeinsamen Notizen auf `claude/project-thread-cznay1`. Nicht zuständig: Apotheke (eigener Chat
„Apotheke · Gehirn“), Mac-Einrichtung (Chat „Mac Bau-Rechner Einrichtung“, session_01MbRKuBqLZVScZVGKrEtnQ2, läuft auf dem Mac).

## Mit Niels

Einfaches Deutsch, Sie-Form, keine Fachwörter, keine Auftragsnummern. Nur schreiben bei Fertigem, Sperre oder Entscheidung; nie
unaufgefordert 22–7 Uhr Wien. Zustimmungsfragen als eigener letzter Absatz. Er ist kein Entwickler.

## Verbindliche Regeln (Wortlaute in den Dateien)

- **10.12. Prüfläufe:** kein Lauf ohne benannten Zweck. Ein Lauf = eine neue Testversion für Niels, höchstens ein Lauf je App und
  Testversion plus höchstens ein Reparaturlauf; weitere nur mit seinem Ja. Zu jedem Lauf zwei Sätze: wofür, was er ergab. Vorher offline
  `kernimport.py` und `quellwaechter.py` (GP: `quellwaechter_gp.py`) = 0. Ziel 0 eigene Fehlläufe. (`docs/LEHREN.md`, `docs/BAUHANDBUCH.md` Teil E)
- **11.12. Hochladen vor Prüfen erlaubt:** Niels sagte „jetzt ohne Prüflauf hochladen, danach Prüflauf“. Wenn er so will: TestFlight
  vom -lauf-Zweig, Prüflauf parallel.
- **11.12. Zähl-Annahmen in Tests** vor dem Lauf gegen Quelltext nachspielen; roten Test erst als Befund melden, wenn geklärt ist, ob
  Daten oder Test falsch sind (`docs/LEHREN.md`).
- **11.12. Sparen:** leere Runden still beenden; eigene Wecker höchstens 1× täglich, wenn nichts zu tun ist; Nachrichten wecken ohnehin.
  Konto 1 behält ca. 20 % Reserve für Niels privat; ab ca. 80 % Wochenverbrauch nur kurze Runden, Projektarbeit trägt Zugang 2.
  Chats ab ~150.000 Tokens wechseln (Übergabe ins Repo, Nachfolger, Archiv). (`koordination/SOLL.md`)
- **Feste Grenzen:** Geld, Verträge/Recht, Geheimnisse, alles in Niels' Namen und Einreichen bei Apple (auch die TestFlight-Beta-Prüfung
  für externe Tester) nur mit seinem Ja. Nutzerdaten nur lokal. Schlüssel nie in Chat/Repo. Keine erfundenen Zahlen. Keine Cal-AI-Bilder,
  -Logos, -Texte kopieren. Nicht „Mehr Nutzungsvolumen erhalten“ klicken. Auto-Modus-Sperren nicht umgehen. Vermittler mit eBay-Daten nur
  mit Ja. Rechtstexte nur mit Ja. Private Fotos („privat-“) nie offen ins Repo (Repo ist ÖFFENTLICH). PR 222 und PRs mit „[ZURÜCKHALTEN …]“
  nie anfassen (357, 359, 360, 361, 363, 364, 365, 367, 390, 392, 403, 438).
- **Sicherheit (Niels 9.12.):** Mindestalter, Schutzempfehlungen, untere Grenzen bleiben; Abnehmen bleibt gesperrt (LoseRules.released = false).
- **Marktplätze:** kein Passwort-Login und kein automatisches Einstellen für Kleinanzeigen, Vinted, willhaben, Ricardo, tutti (Entscheidung
  bei Niels offen). Gebaut: eBay direkt (hinter Sperre), sonst Übergabe an die Marktplatz-App.

## Stand Apps

| App | Hauptzweig | Kopf | Testversion | Inhalt |
|---|---|---|---|---|
| GainPlate (Anzeigename Kalorama) | claude/project-thread-rszyxa | 78c5573a6 | 139 (11.12.) | Umbau nach Video „Mein Film 10“ |
| Wiederwert | claude/project-thread-e4wcma | acb3b2eab | 140 (11.12.) | Umbau nach Video „Mein Film 12“ |

Beide Hauptzweige = grüner Laufkopf. Auf beiden steht in `Apps/<App>/project.yml` eine Wegwerf-Kommentarzeile („Sammellauf …“ bzw.
„Reparaturlauf …“), die im nächsten Bündel entfernt wird. Sammelzweig/Standard: claude/project-thread-hebc7k.
Aufträge aus den Videos: `docs/auftraege/gainplate-soll-video-2026-12-10.md`, `docs/auftraege/wiederwert-soll-video-2026-12-10.md`
(mit Nachträgen zu offenen Fragen). Endziel je App: Niels' Wunschliste aus seinen Videos; ein Punkt ist fertig, wenn gebaut und von ihm
auf dem iPhone gesehen und abgenommen.

## Offen bei Niels (er wurde gefragt, Antwort ausstehend)

1. Rückmeldung zu Testversion 139 (GainPlate) und 140 (Wiederwert).
2. Externe Tester: für welche App die Apple-Beta-Prüfung einreichen (GP, WW, beide) und welche E-Mail-Adresse für Rückmeldungen.
   Seine Linie vom 4.12.: wenige Bekannte einzeln per E-Mail, kein offener Link; die alte Stufe-1-GP-Fassung nie an externe Tester.
   Achtung: Die geplante Aufgabe „Weihnachts-Test bei Apple einreichen“ (trig_01EDXF1pg281twtyQf9o6ak1, 15.12., gehört dem Projekt-Chat
   session_01MbRKuEsdJa4Nizx4KMgDcL) spricht von „öffentlichem Link mit Grenze 100“ – widerspricht der Linie; nur nach Niels' Antwort.
3. Fragen aus den Video-Aufträgen (Namen/Logo beider Apps, „Übergabe an die App“ statt Passwort, eBay direkt, vierter Reiter „Inserate“,
   Formularlücken je Marktplatz) – stehen in den Auftragsdateien; beim Ansehen der Testversionen mitfragen.
4. Drei Chats im Claude-Projekt „Apps“ (Tagesbericht/Tageslauf session_01MbRKuEsdJa4Nizx4KMgDcL, Marktprüfung session_01MbRKuCyWiFMniMwpH4sn2a,
   Nachschub session_01MbRKuESgsfDBu4fYdtsx91) sind per Nachricht nicht erreichbar; ihre Wecker darf nur der eigene Chat ändern (Versuch
   abgelehnt). Niels wurde ein Satz zum Einfügen dort angeboten. Sie können aber DIR schreiben (z. B. Build-Nummer des Tageslaufs).

## Chats

- GainPlate-Bau: archiviert 11.12. Übergabe `Apps/GainPlate/docs/papiere-2026-12-10/UEBERGABE-konto1.md` auf
  `claude/gp-papiere-2026-12-10` (3c481e30d). Hinweis: Beim Archivieren meldete die Sitzung „unpushed_work“; die Arbeitszweige
  claude/gp-0355-video10 (6bc4d6e72) und die Übergabe waren gepusht. Neuer GP-Chat erst, wenn Niels zu 139 Rückmeldung gibt.
- Wiederwert-Bau: archiviert 11.12. Übergabe `koordination/zugang1/wiederwert-uebergabe-2026-12-11.md` (3112e3ebe). Wegwerfzeile entfernt auf
  `claude/konto1-ww-0278-aufraeumen` = 45a2f2b60 (mit dem nächsten Bündel einmischen). Offene Zweige: konto1-ww-0273 = 371c63477 (Stufe A,
  kein PR), konto1-ww-0276 = 8f04aec3a (zurückgestellt). Neuer WW-Chat bei Rückmeldung zu 140.
- Kern: archiviert 11.12. Übergabe `koordination/zugang1/gedaechtnis/kern-und-ci.md` (76094b48).
- Neue Bau-Chats: mit `create_session` (Quelle Repo, Zweig der App), Prompt = „Lies <Übergabe-Datei> und koordination/SOLL.md; Auftrag: …“.
  Bau-Chats können nur mit [skip ci] pushen und keine PRs öffnen; Läufe und PRs macht der Koordinator.

## Ablauf Prüflauf + Testversion (bewährt)

1. Offline: `python3 koordination/zugang1/kernimport.py <ref> <App>` (erwartet „auffaellig 0“), `quellwaechter.py <ref> Wiederwert`
   bzw. `quellwaechter_gp.py <ref> GainPlate` (Treffer 0). Basis = aktueller Hauptzweig (ancestor prüfen).
2. Wegwerf-Zweig `<arbeitszweig>-lauf` = Kopf + eine Kommentarzeile in `Apps/<App>/project.yml`, pushen → CI (nur diese App).
3. Grün: PR vom -lauf-Zweig auf den Hauptzweig öffnen, ausgelösten pull_request-Lauf sofort abbrechen
   (`gh api -X POST repos/nielspiter/Neue-App/actions/runs/<id>/cancel`), `bash koordination/zugang1/bin/mische2.sh <PR> <Lauf-ID>`
   (erwartet „lauf=success abweichend=[]“, dann „eingemischt: true“), `git diff <Laufkopf> origin/<Hauptzweig>` muss leer sein.
4. TestFlight: `gh api -X POST repos/nielspiter/Neue-App/actions/workflows/testflight.yml/dispatches -f ref=<Zweig> -f 'inputs[app]=<App>'`;
   Build-Nummer = run_number des TestFlight-Laufs (zuletzt 139 GP, 140 WW). Dauer ~10 Min.
5. Rot: Joblog lesen (`gh api repos/nielspiter/Neue-App/actions/jobs/<job>/logs`), Ursache in zwei Sätzen an Niels und Strang, offline
   beheben, der eine Reparaturlauf.

Kosten: Repo ist öffentlich → GitHub-Standard-Rechner (auch macOS) kostenlos (GitHub-Doku, Quelle github/docs
`content/billing/concepts/product-billing/github-actions.md`). Der Mac ist als Runner nur für apotheken-gehirn eingerichtet.

## Werkzeuge

`koordination/zugang1/bin/`: `hoch.sh` (cznay1 abgleichen + pushen; `CZNAY1_DIR` setzen), `beide.py`, `mische2.sh` (`REPO_DIR`),
`abschrift.py` (Video-Ton → Text, faster-whisper; `HF_HUB_DISABLE_XET=1`). `koordination/zugang1/prs.sh` (offene PRs),
`kernimport.py`, `quellwaechter.py`, `quellwaechter_gp.py`. Videos von Niels (Google Drive): Download über
`https://drive.usercontent.google.com/download?id=<ID>&export=download&confirm=t`, ffmpeg Ton 16 kHz mono + Kontaktbögen; Rohdaten nur
im Scratchpad, nie ins Repo.

## Geplante Aufgaben dieses Koordinators (vom Nachfolger neu anlegen, an sich gebunden; alte löschen)

- Koordinations-Runde Apps: `CRON_TZ=Europe/Vienna 13 8 * * *` (Spartakt; Normaltakt 8,11,14,17,20 nur bei Arbeit ohne Nachrichten).
- Überplanung: `CRON_TZ=Europe/Vienna 37 18 1,4,7,10,13,16,19,22,25,28 * *` (nur große Runde, kurz).
- Kurzprüfung Samstag (Reset Konto 2): `CRON_TZ=Europe/Vienna 41 8 * * 6`.
- Wochenbericht Mittwoch (Reset Konto 1): `CRON_TZ=Europe/Vienna 47 10 * * 3`.
- Modell-Prüfung am 1. und 15.: `CRON_TZ=Europe/Vienna 47 15 1,15 * *`.
Prompts: wie bei den alten Aufgaben (list_triggers zeigt sie, solange sie bestehen); Wortlaut der Regeln oben übernehmen.

## Eigene offene Punkte

Angebote Geschäftsadresse als Karte im Fragebogen (bis 14.12.), Gewerbe-Klick-Anleitung in Karte s-gewerbe (bis 15.12.),
Übergabe 15/15 (`docs/UEBERGABE.md` Abschnitt 8). Fragebogen: Artifact 5661a7ab-7571-411c-8071-d4a9e86c54cd, 8 Abgaben, letzte runde-10.
