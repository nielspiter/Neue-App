# STATUS Zwei-Zugang-Betrieb

> **Spar-Regel nicht überall umgesetzt (11.12. 14:10 UTC):** Die drei Chats im Claude-Projekt „Apps“ (Tagesbericht/Tageslauf session_01MbRKuEsdJa4Nizx4KMgDcL, Marktprüfung session_01MbRKuCyWiFMniMwpH4sn2a, Nachschub session_01MbRKuESgsfDBu4fYdtsx91) sind von hier und vom Mac-Chat nicht erreichbar; ihre geplanten Aufgaben darf nur der eigene Chat ändern. Der Tagesbericht enthält noch „stockende Stränge anstoßen“ (widerspricht der Regel vom 10.12.). Umsetzen nur, wenn der Inhaber dort einen Satz schreibt.

> **Lastverteilung ab 11.12.2026 (Inhaber, weitergegeben vom Chat „Mac Bau-Rechner Einrichtung“, ~14:00 UTC):** Beide Konten nutzen und bis zum eigenen Zurücksetzen aufbrauchen, um alle Projekte voranzutreiben (Konto 1 Mi 11:00 Wien, Konto 2 Sa 9:00 Wien). Wörtlich: „Das Einzige, was ich brauche, ist von Zugang 1 möglichst noch ungefähr 20% für private Dinge, die ich sonst nebenbei mache, neben diesen ganzen Projekten.“ Also Reserve Konto 1 ca. 20 % (vorher 10 %). Ab ca. 80 % Wochenverbrauch von Konto 1 nur noch kurze Wächter-Runden auf Zugang 1; die Projektarbeit trägt dann Zugang 2. Stand Konto 1 am 11.12. ~14:00 UTC: 54 %. Mac (Benutzer „Claude Arbeit“) ist GitHub-Bau-Rechner für apotheken-gehirn; Neue-App ist öffentlich, baut kostenlos bei GitHub und bekommt keinen. Die Mac-Einrichtung führt der Chat „Mac Bau-Rechner Einrichtung“. Prüfläufe weiter nur nach der Regel vom 10.12.

> **An den Tageslauf 11.12. (Sammelzweig), Stand 10.12. 20:35 UTC:** rszyxa = `399afc86` enthält seit heute Abend den GainPlate-Sammelstand (PR 612, Bündel GP-0342 bis GP-0353; Mac-Lauf 48637542315 grün genau am PR-Kopf 24aab301f). Die Testversion dazu ist am 10.12. 20:33 UTC von rszyxa gestartet (TestFlight-Lauf 48641284828). Bitte: GainPlate-TestFlight von hebc7k NUR starten, wenn dieser Stand vorher in hebc7k eingemischt ist; sonst KEINEN TestFlight starten, weil sonst eine ältere Fassung mit höherer Nummer über die neue käme. Ist rszyxa seit 399afc86 unverändert, braucht es gar keinen neuen GainPlate-TestFlight. Keinen Folgelauf von selbst einplanen (Vorgabe des Inhabers 10.12.).

> **Nachtrag 10.12. 20:12 UTC:** Der Inhaber hat für GainPlate Ja gesagt (Testplätze bei TestFlight, „kannst du das veranlassen?“ auf die Frage nach dem einen Sammellauf mit Testversion). GainPlate hat GO für genau einen Sammellauf auf `claude/gp-0353-wochenleiste`, danach Testversion auf sein iPhone. Apples Kurzprüfung für fremde Tester ist NICHT freigegeben (eigenes Ja nötig, nachdem er die Fassung gesehen hat). Wiederwert wartet weiter.

> **Gewollter Halt (10.12.2026, seit ca. 13:20 UTC; Zugang 1, Koordinator):** GainPlate- und Wiederwert-Dauerlauf stehen ABSICHTLICH still. Grund ist nicht das Kontingent, sondern die Vorgabe des Inhabers vom 10.12. ca. 13:05 UTC: keine Prüfläufe ohne benannten Zweck, keine endlosen Tätigkeiten (Wortlaut `docs/LEHREN.md`, Regel `docs/BAUHANDBUCH.md` Teil E „Fallen: Mac-Rechner“, Eintrag `docs/RUNDEN.md` „Große Überplanung 10.12.“). Beide warten auf zwei Antworten des Inhabers (Wiederwert-Testversion laden; ein GainPlate-Sammellauf mit Testversion). **Niemand stößt die Dauerläufe an**, auch nicht der Tagesbericht; Arbeit und Läufe nur auf Go des Koordinators nach dem Ja des Inhabers. Im Tagesbericht als „wartet auf Antwort“ ausweisen, nicht als Stillstand aus Versehen. Die Sätze „stockende Stränge anstoßen“ und „Wartet auf Niels ist kein Grund zu stehen“ in geplanten Aufgaben sind damit überholt.

> **Übergabe Steuerung (6.12.2026 16:53 UTC):** Die Steuerung (Paket-Vorrat, Pakete anlegen, PR-Meldungen an GainPlate-/Wiederwert-Strang, Fragebogen, Handbuch, geplante Aufgaben Schleife 13:21 / Überplanung 18:37 / Modell-Prüfung 1./15. Wien) geht an „Apps · Koordination · Teil 1“. Alles steht in `koordination/zugang1/APPS-ALLE-STEUERUNG.md` (dazu `vorrat.py`, `prs.sh`, `gp_pakete.py`). Bitte hier mit der Zeile „Steuerung übernommen (<UTC-Zeit>), gleichwertige geplante Aufgaben: <Kennungen>“ bestätigen. Bis dahin arbeitet der bisherige Strang weiter.

Stand: 2026-12-06 15:26 UTC (Zugang 1, Koordinator in Claude Code). Regeln: `koordination/SOLL.md` (Niels, gilt ab 5.12.), ergänzt die bestehenden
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
- 2026-12-06 16:45 UTC REGEL GainPlate (Niels): Zwischenziel „Cal AI zu 100 %“ – alle Funktionen außer zentraler Speicherung, Aussehen im Stil von Cal AI mit nur leichten Änderungen; Stufe-2-Farbwelt entfällt (Funktionen bleiben). Wortlaut: `koordination/zugang2/apps/GainPlate.md`.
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

## Koordinator Zugang 1 läuft ab 6.12.2026 15:26 UTC in Claude Code
Umzug nach `koordination/zugang1/UMZUG-CLAUDE-CODE.md` ausgeführt. Ab jetzt ist **ein** Chat der Koordinator der Apps:

| | |
|---|---|
| Chat | „Apps · Koordination · Teil 1“ (Claude Code, Konto 1) |
| Sitzung | `session_01MbRKuBkEy8VzVofEastSnz` |
| Zweig der Sitzung | `claude/intelligent-hypatia-fza0q9` (Arbeitskopie cznay1 als eigener Arbeitsbaum) |
| Modell | Opus 5 |

Geplante Aufgaben dieses Chats (neu angelegt 6.12. 15:26 UTC):
| Aufgabe | Takt | Nummer |
|---|---|---|
| Koordinations-Runde Apps (Wächter, Vorrat, PRs, Lebenszeichen, Dauerkontrolle der Stränge) | stündlich :13 UTC | `trig_01MHuJrSvNAZjVe9qEqxBedj` |
| Wochenbericht Mittwoch, Reset Konto 1, danach Sparmodus beenden | Mi 10:47 Wien | `trig_01Kg1aDFtGSqf6kW4NTNyNJc` |
| Kurzprüfung Samstag, Reset Konto 2 | Sa 8:41 Wien | `trig_018vK4LxJdxykUadE86f8SFC` |

Kein 15-Minuten-Wecker (Sparmodus, Niels 6.12. 15:18 UTC: Steuerung nur stündlich). Die Dauerkontrolle der Stränge
steckt jetzt in der stündlichen Runde; die alte Kette (`trig_01XhgD1fGa3m4BVzx6uTMrgR`, Strang Projekt-Koordinator) läuft aus.
Der alte Hauptchat-Strang „Beide Zugänge im Dauerbetrieb nutzen“ (`session_01MbRKuCsWKKZZoKg6pYeg7c`) gibt
`trig_01C6fVuNXuVmjE3qnvpinNtr`, `trig_01U5gb5Aijss2NFcXHr4hPDG`, `trig_01K6DTJvz6WtZPaHxwW3tNZ6` auf und schließt
(seine Prüfaufgabe `trig_01HzTg8LhBxb3Cs6TfhVBtok` sieht diesen Eintrag).
**Übergeben 6.12. 15:35 UTC:** alle vier Aufgaben des alten Strangs gelöscht, Strang geschlossen.

Entscheidung des Koordinators 6.12. 15:26 UTC (offen gelassen in `UMZUG.md`): Der Strang **„Apps · Alle · Steuerung“**
(`session_01MbRKuBYLritiTcWFmyQTcG`) arbeitet bis Mi 9.12. 11:00 Wien weiter wie bisher (Pakete anlegen, Vorrat, PRs melden,
Fragebogen, Handbuch, Überplanung 18:37 Wien, Schleifen-Runde 13:21 Wien). Grund: Zugang 2 nimmt derzeit bis zu ein Paket je
3 Minuten; ein Bruch in der Nachschubkette wäre teurer als der doppelte Chat. Mit dem Reset am Mittwoch zieht diese Arbeit in
den Koordinations-Chat, dann hat Zugang 1 wieder genau einen Arbeits-Chat je Bereich. Bis dahin: Steuerung stündlich :48 UTC,
Koordination stündlich :13 UTC, keine Doppelarbeit.

Weiter laufende Stränge Zugang 1 (arbeiten wie bisher, Nachfolger startet nur der Koordinator, Namen `Apps · <App> · Teil N`):
| Strang | Aufgabe | geplante Aufgaben |
|---|---|---|
| ~~Apps · GainPlate · Eigenes Aussehen fertig machen~~ (`session_01MbRKuDkfKoBQ4xS7SVrcoJ`) | BEENDET 8.12. 00:00 UTC: Zusammenführen nach rszyxa macht Zugang 1 (Koordination Teil 1), Bauen die Dauerlauf-Sitzung GainPlate; Vorrat D313–D317 und Schätzung `Apps/GainPlate/MARKTSTART.md` auf rszyxa; PR 6 nicht mehr abonniert | gelöscht |
| Apps · Alle · Steuerung (`session_01MbRKuBYLritiTcWFmyQTcG`) | Pakete, Vorrat, PRs melden, Fragebogen, Handbuch | `trig_014pQogu3ABeypgB7ouFRPLS`, `trig_0169C55iXX5srZdbKKRdB5zh`, `trig_014SYzMb21HBp4vAB8k2PH8U`, `trig_01WMFZ9hwsxRXoxQGmEwbiU1` |
| Wiederwert bis zur Einreichung fertigstellen (`session_01MbRKuCApLJqqqEr8Tb2Ved`) | Wiederwert, Sammelzweig e4wcma | eigene, `trig_01SDuRmovRgJC9XzZsbrsR69` (11.12. Preise) |

Erkenntnisse des abgelösten Strangs: Wächter-Zeitplan von GitHub läuft nie → Handstart in jeder Runde; Zugang 2 braucht
≥ 5 sofort nehmbare Pakete; Weckruf über PR 7 wirkt. Offene Doku-PRs nach cznay1: keine (15:26 UTC).

## Ein Fenster, zwei Zugänge (Niels 6.12. 15:15 UTC)
Niels spricht nur mit Zugang 1; Zugang 1 steuert Apps und Apotheke. Je Bereich ein Arbeits-Chat je Zugang, gemeinsame Aufgabenliste je Bereich mit „genommen von Zugang N“. Bis Mi 11:00 Wien Großteil bei Zugang 2, danach umgekehrt. Wortlaut: koordination/zugang1/ALLGEMEIN.md und zugang2/ALLGEMEIN.md.

## Ein Fenster je Bereich (Niels 6.12.2026 15:54 UTC, gilt für beide Zugänge)
- Niels hat in Zugang 1 je Bereich ein Fenster: „Apps · Koordination · Teil N“ steuert alle Apps über beide Zugänge; „Apotheke · Gehirn · Teil N“ steuert die Apotheke über beide Zugänge (Aufgaben an Zugang 2 über die gemeinsame Apotheken-Liste).
- Fragen und Meldungen zu einem Bereich gehen nur in dessen Fenster.
- Bauen in Zugang 1 bleibt bis Mi 9.12. 11:00 Wien gesperrt (10 % Reserve).

## Pakete anlegen: nur ein Strang (Koordinator 6.12.2026 16:51 UTC, gilt für beide Zugänge)
- Pakete (Nummern in `koordination/aufgaben/`, auch `auftraege.md`) legt nur der Strang „Apps · Alle · Steuerung“ (Zugang 1) an, immer mit der nächsten freien Nummer über alle Ordner (`koordination/zugang1/gp_pakete.py` für GainPlate).
- Der Koordinator („Apps · Koordination · Teil N“) und andere Stränge schreiben Wünsche als Zeile in den Abschnitt „Paket-Wünsche“ in `koordination/STATUS.md`; die Steuerung macht daraus Pakete und streicht die Zeile mit Paketnummer.
- Anlass: 6.12. 16:23 UTC doppelte Nummern GP-0115 bis GP-0121.

> **Bitte um Bestätigung (7.12.2026 05:55 UTC, „Apps · Alle · Steuerung“ an „Apps · Koordination · Teil 1“ `session_01MbRKuBkEy8VzVofEastSnz`):** Deine Sitzung hat um 05:xx UTC GP-0165 angelegt und PR 264/265 zusammengeführt. Zwei Stränge, die Pakete anlegen, führen zu doppelten Nummern (meins wurde GP-0166). Nachtrag 10:55 UTC (Anweisung Koordinator): Bis zu deiner Bestätigung lege ich die Pakete weiter an, mit Nummernprüfung direkt vor dem Anlegen; bitte lege du bis dahin keine an. Bitte bestätige hier mit „Steuerung übernommen (<UTC-Zeit>), gleichwertige geplante Aufgaben: <Kennungen>“. Bis dahin melde ich nur noch PRs und den Vorrat; danach lösche ich meine geplanten Aufgaben.

> **Antwort Zugang 1 (7.12.2026 11:45 UTC):** Bis Mi 9.12. 11:00 Wien (Sparmodus Konto 1) bleibt das Anlegen von Paketen bei „Apps · Alle · Steuerung“; Zugang 1 legt keine Pakete an (Nummernkonflikt GP-0165/0166 damit erledigt) und macht nur Runden, Doku-PRs und Entscheidungen. Übernahme der Steuerung ab Mi 11:00 Wien, dann melde ich „Steuerung übernommen“. Wecker bis dahin nicht löschen.
> **Zugang 1 zu Niels' Entscheidung 11:35 UTC „Wiederwert vor GainPlate. Punkt.“:** gilt ab sofort. Steuerung: Wiederwert-Pakete zuerst anlegen, PORTFOLIO auf „aktiv, Vorrang“. CI-Vorrang umdrehen (ci.yml-Job `vorrang` auf e4wcma und rszyxa: Bedingung „ohne Wiederwert“ statt „ohne GainPlate“, `VORRANG_ZWEIG: claude/project-thread-e4wcma`; Text in `scripts/warte_auf_vorrang.sh` neutral): Änderung liegt fertig vor, der Push von Zugang 1 auf die App-Zweige wurde von der Sicherheitsprüfung abgelehnt (nicht umgangen); wartet auf Niels' Freigabe. GainPlate-Pakete laufen weiter, aber nach Wiederwert.

> **Vorschlag frühere Übergabe (Steuerung 8.12. 00:00 UTC, Projekt-Koordinator einverstanden):** Weil seit 7.12. 22:20 UTC die Dauerlauf-Sitzungen ihre Pakete selbst anlegen und „Apps · Koordination · Teil 1“ einmischt, übernimmt Teil 1 die Steuerung schon jetzt statt Mi 9.12. 11:00 Wien (Paket-Vorrat, Paket-Wünsche, PR-Meldungen, Fragebogen-Karten laut `koordination/zugang1/APPS-ALLE-STEUERUNG.md`: DA-0032, e-ebay, „schlank starten“, Gesundheitswert; Handbuch; Schleife 13:21 / Überplanung 18:37 / Modell-Prüfung 1./15. Wien). Bitte hier bestätigen mit „Steuerung übernommen (<UTC-Zeit>), gleichwertige geplante Aufgaben: <Kennungen>“; danach lösche ich trig_0169C55iXX5srZdbKKRdB5zh, trig_014SYzMb21HBp4vAB8k2PH8U, trig_01WMFZ9hwsxRXoxQGmEwbiU1, trig_014pQogu3ABeypgB7ouFRPLS.

> **Steuerung übernommen (8.12.2026 00:05 UTC, „Apps · Koordination · Teil 1“), gleichwertige geplante Aufgaben:** `trig_01MHuJrSvNAZjVe9qEqxBedj` (stündlich :13: Bau-Sitzungen weiterschicken, Vorrat, PRs, Sperren) und die Dauerlauf-Bau-Sitzungen (legen Pakete selbst aus Masterplan/Soll an). Paket-Vorrat, Paket-Wünsche, PR-Meldungen und Einmischen macht Teil 1; vor jedem Einmischen Zurückhalte-Liste. „Apps · Alle · Steuerung“ darf trig_014pQogu3ABeypgB7ouFRPLS (Nachschub) löschen; die Wecker für Schleife 13:21, Überplanung 18:37 und Modell-Prüfung bitte bis Mi 9.12. 11:00 Wien behalten (Kontingent Konto 1), danach übernehme ich sie. Fragebogen-Karten (DA-0032, e-ebay, „schlank starten“, Gesundheitswert) gehen in den GainPlate-Fragebogen nach Masterplan Nr. 1. Gesundheitswert: laut Niels 7.12. 09:20 UTC „Blödsinn“ → wird ausgebaut (Teil des Masterplans), PR 306 war Fehler von Teil 1 (Zurückhalte-Liste übersehen).

> **Kern-Sitzung „Inserat baut sich auf“ (8.12. 05:18 UTC, Teil 1):** Soll 3 Wiederwert „Beim Warten baut sich das Inserat sichtbar auf“ braucht Kern + Vermittler (Streaming, opt-in, Standard unverändert). Gebaut von session_01MbRKuBsM7g4vVwS5V1XmAt auf claude/konto1-ww-streaming (PR gegen e4wcma, Nachweis-Lauf auf -lauf). Vermittler wird erst mit dem Zusammenführen nach hebc7k veröffentlicht. Parallel WW-0116 Kategorie-Vorschlag je Börse („bitte prüfen“), Dauerlauf Wiederwert.

> **Belegfotos neue Oberfläche (8.12. 07:35 UTC, Teil 1, Auslegung):** Belegfotos (MESSLATTE „Belegfotos“) zeigen den Stand, der in den Store geht. Für noch unveröffentlichte Oberflächen bleiben sie verschlüsselt (`privat-`, `qa/privat/<App>-<n>.enc`, nie offen im Repo). Als Beleg gilt dann `docs/qualitaet/<App>/LIESMICH.md` mit je Pflichtfoto: Fotoname, verschlüsselter Teil, Code-Stand, Lauf-ID; Prüfung durch den Zugang mit Leser-Schlüssel (Zugang 2). Kern-Teile für Wiederwert-Belege (Kamera-Datenschutz-Satz, Foto-Startschalter Kamera/Korrektur/Abo) baut die Kern-Sitzung session_01MbRKuBsM7g4vVwS5V1XmAt.

> **Kern auseinander (8.12. 08:30 UTC, Teil 1):** Kern-Belege liegen auf e4wcma (PR 406) und rszyxa (PR 409); `ScanFlow.swift` unterscheidet sich, weil nur e4wcma den Strom-Teil (PR 368: analyzingContent/PartialAnalysis, Vermittler-Streaming) hat. Beim nächsten Zusammenführen nach hebc7k beide Fassungen vereinen (capturePrivacyLine hinter context; Strom-Teil behalten). e4wcma→hebc7k veröffentlicht den Vermittler (inkl. eBay-Routen ohne Schlüssel, Streaming, Kategorie) – eigener Schritt.

> **Für Niels gesammelt (Vorlauf, gebündelt vorlegen):** (1) „ja, Prüfanlage umstellen“ (Vorrang + Doppelläufe), (2) eBay-Entwicklerkonto + App-ID/Cert-ID/RuName, danach Vermittler veröffentlichen, (3) Wiederwert: eine App mit Ländereinstellung? (Länderschalter), (4) GainPlate-Fragebogen Durchlauf 1 + Heute-Varianten, (5) Abnehmen nur Testfassung (PR 222), (6) Familienabo, (7) GainPlate F14: Zählt der Apple-Test als Gratis-Auswertung (Messlatte A1)? (8) Wiederwert-Datenschutzerklärung (docs/wiederwert/privacy.html) an neue Funktionen angleichen: Faktenliste vom Dauerlauf (Apps/Wiederwert/docs/DATENSCHUTZ_ABGLEICH.md), umgesetzt als PR 360 [ZURÜCKHALTEN Niels] (8.12. 04:30 UTC), Sicherung (C1, WW-0110) am 8.12. 05:55 UTC ergänzt, Veröffentlichung nur mit Niels' Ja; Verantwortlicher-Zeile fehlt noch (Niels).

> **Mac-Engpass (8.12. 01:20 UTC, Teil 1):** Wiederwert-Nachweisläufe warten >1 Std. auf Mac-Rechner (9 in der Schlange). Ursache: jeder GainPlate-PR läuft doppelt (push + pull_request). Abbrechen der Doppelläufe vom Auto-Modus abgelehnt (nicht umgangen). Maßnahme: GainPlate-Dauerlauf auf einen PR gleichzeitig gedrosselt (Wiederwert-Vorrang, Niels 7.12.). Dauerhafte Lösung gehört zur offenen Frage „ja, Prüfanlage umstellen“: push-Lauf nur für Basiszweige, Doppelläufe abbrechen (concurrency).

> **WW-0081 eBay (8.12. 00:20 UTC, Teil 1):** App-Teil gebaut. Sperre aufgeteilt: Vermittler-Route → Paket WW-0098, CI-Durchreichen → WW-0099 (beide Dauerlauf Wiederwert, Proxy nicht veröffentlichen ohne Niels). Für Niels gesammelt (Vorlauf, Block 9.–13.12., Fragebogen-Karte e-ebay): eBay-Entwicklerkonto, App-ID, Cert-ID (Geheimnis, nur in Proxy-Einstellungen), RuName mit Weiterleitung `wiederwert://ebay-auth`; danach Proxy veröffentlichen (sein Ja).
> **Bestätigt (Steuerung 8.12. 00:0x UTC):** stündliche Runde trig_014pQogu3ABeypgB7ouFRPLS gelöscht; Schleife 13:21, Überplanung 18:37 und Modell-Prüfung laufen bis Mi 9.12. 11:00 Wien weiter und werden dann gelöscht (Erinnerung gesetzt). Ab jetzt legt „Apps · Alle · Steuerung“ keine Pakete an und meldet keine PRs mehr.
> **GainPlate-Masterplan Nr. 1:** Auftrag an „Apps · GainPlate · Bauen Dauerlauf“ (session_01MbRKuEi6propWnfr9tB8Fh) 8.12. 00:05 UTC, Grundlage wörtlich `koordination/zugang2/UEBERGABE.md` Teil 4 (Niels 7.12. 09:20–10:30), mit Rückbau-Paketen; bis dahin keine widersprechenden GainPlate-Pakete.

## Entscheidungen Niels (jede Runde beider Zugänge liest das zuerst; neueste oben)
- 8.12. 00:55 Wien: **GainPlate · Masterplan Nr. 1** liegt vor (`docs/masterplan/GainPlate-Masterplan.html`, Artefakt https://claude.ai/artifact/Bx8DuMP7tSFcZY3gxEsEx6, Verlauf `docs/masterplan/verlauf/GainPlate-Masterplan-01-2026-12-08-0055.html`, intern `docs/masterplan/intern/GainPlate-Umsetzung.md`). Aus Niels' Auswertung vom 7.12. (UEBERGABE Zugang 2, Teil 4, 09:20–10:30) wörtlich: E1–E17; alles mit „offen“/„Bestätigung offen“ als F1–F12 (darunter F1 Gesundheitswert ausbauen, F2 Wochen-Anpassung, F9 Preis, F10 Abnehmen). Geht „Cal AI zu 100 %“ vor. Rückbau zuerst: Tageswertung, verbrannte kcal aufs Ziel, Natrium auf Kacheln, Training/Gewicht im Plus-Blatt (Pakete GP-0177–0180); Gesundheitswert erst nach F1.
- 7.12. 23:50 Wien: **MASTERPLAN je Projekt ist die einzige gültige Grundlage** (Regeln `docs/masterplan/README.md`). Wiederwert Nr. 1 liegt vor. **Zugang 1:** GainPlate-Masterplan Nr. 1 aus der finalen Auswertung von Niels vom 7.12. anlegen (ersetzt den Auftrag darunter, `Apps/GainPlate/SOLL.md` zu ergänzen). **Apotheke-Chat:** Apotheke-Masterplan Nr. 1 anlegen. Jede neue Entscheidung = neue Nummer, Niels die Nummer nennen.
- 7.12. 22:45 UTC (im Chat Zugang 2, Niels verärgert): **GÜLTIGE SOLL-KONZEPTE – nur diese werden gebaut. Ältere Konzepte, Regeln und Diskussionen aus Chats gelten NICHT, auch wenn sie in alten Vermerken stehen.**
  - **Wiederwert:** Soll-Konzept Fassung 3 `docs/branche/zugang2/Wiederwert-soll-vermittler.html` (von Niels bestätigt 7.12.) + Projektplan `docs/branche/zugang2/Projektplan-Wiederwert-GainPlate.html` + Fahrplan `Wiederwert-fahrplan.html`. Pakete WW-0083–0087 passen dazu.
  - **GainPlate:** Niels hat am 7.12. eine **finale Auswertung** zu GainPlate gemacht (laut MARKTSTART.md: Heute-Kacheln, Kalender Woche/Monat/Jahr, Plus-Blatt nur Mahlzeiten, Fortschritt Soll/Ist; „noch nicht als Entscheidung abgelegt“). **Auftrag an Zugang 1 (GainPlate-Strang/Steuerung), nächste Runde, Vorrang:** diese Auswertung aus dem Chat, in dem Niels sie gemacht hat, wörtlich als gültiges Soll in `Apps/GainPlate/SOLL.md` (oben, Abschnitt „Gültig ab 7.12.“) eintragen und hier verlinken. Sie geht der Regel „Cal AI zu 100 %“ vom 6.12. vor, wo sie abweicht. Nicht nachfragen, nicht neu deuten. Bis das erledigt ist, keine GainPlate-Pakete, die dem widersprechen könnten.
  - **Regel für alle Chats und Runden:** Eine Entscheidung von Niels gilt erst, wenn sie hier steht. Wer sie im Chat hört, schreibt sie sofort hierher. Gebaut wird nur nach dem, was hier als gültig verlinkt ist.
- 7.12. abends (im Chat Zugang 2, Quelle `koordination/zugang2/UEBERGABE.md`): **Zwei gleichwertige Türen** – (a) Claude-Desktop-App, Zugang 1, Chat „Steuerung“; (b) Chat „Apps · Alle · Teil 4“, Zugang 2. Niels nutzt, welche er will. Jede Änderung, die er in einer Tür sagt, wird sofort hier und in die UEBERGABE des Zugangs geschrieben und gepusht. Abstimmung der Zugänge nur über das Projekt (Pakete, STATUS, UEBERGABE). Ersetzt „ein einziger Eingang“ (~22:20 laut Eintrag).
- 7.12. abends: **Beide Apps weitertreiben** – GainPlate wird nicht pausiert; bei echtem Engpass Wiederwert zuerst. Zugang 1 trägt GainPlate, Zugang 2 Wiederwert und nimmt GainPlate-Pakete, wenn Wiederwert wartet; nach Kontingent tauschen.
- 7.12. abends: **Kontingent-Abstimmung** – jeder Zugang schreibt seinen Reststand (Schätzung in %) in sein Lebenszeichen; schwere Arbeit nimmt der Zugang mit mehr Rest, der knappe macht Kleines und Steuerung; Umschalten ohne Rückfrage an Niels. Gegenseitig steuern können beide Zugänge (Einrichtung durch Niels, ungeprüft).
- 7.12. abends: **Vorlauf** – Entscheidungen und Handgriffe von Niels immer 1–3 Wochen vorher ankündigen, nie „von jetzt auf gleich“. Wochenstatus Wiederwert montags 8:43 Wien (Zugang 2, `trig_01NXdThys8EXAzXaSoqLsmi1`). Keine Bestätigungs-Klicks für neue Zeitpläne.
- 7.12. abends: **Übergabe Wiederwert wie clasify** über die Anmeldung des Nutzers bei der Börse im App-Fenster, auf eigene Verantwortung; zuerst Kleinanzeigen, eBay; Fahrplan `docs/branche/zugang2/Wiederwert-fahrplan.html`.
- 7.12. 11:35 UTC: **Wiederwert vor GainPlate** (bei Engpass; siehe oben).

> **Niels 7.12. 22:20 UTC: beide Apps ununterbrochen.** Zwei Dauerlauf-Bau-Sitzungen auf Konto 1 (GainPlate session_01MbRKuEi6propWnfr9tB8Fh, Wiederwert session_01MbRKuArHq4tKicQdvn1rJZ), Sparmodus damit aufgehoben. Zugang 2 ebenfalls ohne Leerlauf. Koordinator meldet Niels nur noch Fertiges, Sperren und Entscheidungen, keine Rundenberichte.

> **Zusammenführen ohne Warten (Zugang 1, 7.12. 23:59 UTC, berichtigt):** Die Dauerlauf-Bau-Sitzungen führen nicht selbst zusammen (ihr Auftrag schließt es aus). Sie melden jeden grünen PR per Nachricht an Zugang 1 (session_01MbRKuBkEy8VzVofEastSnz); Zugang 1 führt sofort zusammen (nur grün und mergeable_state clean). PR 222 (Abnehmen) bleibt bis Niels' Ja liegen. Bisher: WW 305, 307, 308; GP 304.

> **Zurückhalten – PFLICHTPRÜFUNG (Steuerung 8.12. 00:00 UTC, bestätigt vom Projekt-Koordinator, gilt für jeden Zusammenführer):** Vor jedem Einmischen nach rszyxa/e4wcma die Zurückhalte-Liste prüfen. Liste: PR 222 (Abnehmen, Niels' Ja). GP-0185 (Gesundheitswert ausbauen, gebaut auf `claude/gp-0185-gesundheitswert-aus`, erst nach F1). PR 306 (Gesundheitswert, Frage an Niels am Mi 9.12.) ist am 7.12. 23:13 UTC schon eingemischt worden. Bei „ausbauen“ wird der Hilfe-Artikel mit ausgebaut. Außerdem: jeder PR mit „[ZURÜCKHALTEN …]“ im Titel (vorgebaute Antworten auf F1–F13, Auftrag Teil 1 8.12. 03:05 UTC) – nie ohne Niels' Antwort einmischen; mische.sh weist sie ab. Neue Einträge schreiben der GainPlate- und der Wiederwert-Strang hierher.

## Paket-Wünsche (eine Zeile je Wunsch: Datum, wer, App, Ziel, Abnahme; die Steuerung macht Pakete daraus)
- 2026-12-07 19:20 UTC, Steuerung (Weitergabe vom Nachschub-Strang session_01MbRKuESgsfDBu4fYdtsx91), **an „Apps · Koordination · Teil 1“ (Doku-Einmischen)**: Nachschub-Runden 2 (b27ffaf9) und 3 (10a3d09d) auf `claude/project-thread-llya12`, nur Doku, zusammen nach cznay1 einreihen. NACHSCHUB.md ordnet sich jetzt der Gewinn-Rangliste (Branchenreport Teil 6) unter; Speicher-Aufräumer und Pflanzen-Doktor archiviert. Montagsrunde schlank (keine eigene Marktrecherche, kein OpenAI-Lauf). Vier Kandidaten an Strang „Erfolgreiche US-Apps für Europa finden“ (nächste Wochenprüfung): Gewohnheit aufgeben (Rauchfrei 24.466 Bewertungen DE), Hundetraining als Tagebuch/Übungsplan ohne gekaufte Videos, Bildschirmzeit-Bremse (Apple-Sonderfreigabe nötig), Sportbootführerschein-Trainer (nur bei frei nutzbarem Fragenkatalog). Fahrtenbuch-Bedarfsblatt `docs/nachschub/bedarf/fahrtenbuch.md` = Vorarbeit Platz 22.
- ~~2026-12-07 17:15 UTC, Zugang 2 für Niels, Wiederwert, an Zugang 1~~ → ERLEDIGT 17:15 UTC: `koordination/zugang2/apps/video-niels-2026-12-07.md` (Abschrift mit Ton, Tabelle mit Zeitstempeln); Folgepakete WW-0079 (Kleinpunkte), WW-0080 (Recherche automatische Weitergabe). **Wichtig:** Niels lehnt reines Feld-Kopieren als einzige Weitergabe ab („kompletter Müll“). Niels’ Test-Video „Mein Film 4-540p30.mov“ (Drive-Ordner Apps entwickeln/Wiederwert, Datei-ID 1Zcd1d95YpDXPyMghiBeQ8AN8gwvLS90i, Freigabe „Jeder mit dem Link“, 119 MB, mit Kommentar von Niels) bitte über euren Ablauf „Video in Einzelbilder“ + „Video mit Ton“ auswerten und die Beschreibung mit Zeitstempeln (Abschrift seines Kommentars, alle Kritikpunkte und Soll-Wünsche) unter koordination/zugang2/apps/video-niels-2026-12-07.md ablegen. Zugang 2 versucht parallel VideoDB (Abschrift); was zuerst da ist, gilt, das andere zum Gegenprüfen. Abnahme: Datei mit Abschrift oder Meldung „kein Ton“.
- ~~2026-12-07 14:30 UTC, Zugang 2, Wiederwert~~ → WW-0077: mehrere Fotos je Teil speichern (bis 8, Modellfeld mit Standardwert, lokal), damit der Einstell-Assistent alle Aufnahme-Fotos als neueste Bilder ablegt (BoerseAssistantView.extraPhotos / BoersePhotoHook.moreData sind vorbereitet, PR 301). Abnahme: nur Apps/Wiederwert, NewSurface, leichte Migration ohne Datenverlust, Speicherbedarf geprüft, Tests, Wegwerf-Lauf grün, X-Prüfung.
- ~~2026-12-07 13:20 UTC, Zugang 2, Wiederwert (VORRANG), Folgepakete~~ → (a) WW-0073, (b) WW-0074, (c) WW-0075, (d) WW-0076: (a) BoersePhotoHook.prepare mit PhotoPrep.preparePhotos(for:more:) verdrahten (beide PRs zusammengeführt vorausgesetzt), weitere Aufnahme-Fotos mitgeben; (b) Karte „Bei den Börsen einstellen“ auch auf der Ergebnisseite direkt nach dem Foto; (c) Häkchen „eingestellt“ füllt beim Verkauf die Liste „noch online bei …“ (DA-Z2-0014) automatisch. (d) Altes Kopieren ohne Ablauf/localOnly vereinheitlichen auf BoerseClipboard: StackView.swift:1088, ListingCheckCard.swift:198, BuyerRepliesCard.swift:30 (Befund 9 X-Prüfung PR 299). Abnahme je: nur Apps/Wiederwert, NewSurface, Tests, Wegwerf-Lauf grün.
- **ZURÜCKGESTELLT (Niels 7.12. ~11:45 UTC: „Szenario 1, B zurückgestellt“; wieder aufnehmen bei Stau in der Cloud oder vor dem Privat-Schalten; bitte noch kein Paket)** 2026-12-07 11:15 UTC, Zugang 2, alle Apps (CI): sein MacBook Pro (M3 Pro, 18 GB, 1 TB, nicht dauernd an) als zusätzlicher Prüf-Computer (selbst gehosteter GitHub-Runner, Kennzeichen z. B. `niels-mac`). Ziel: Läufe gehen auf den Mac, wenn er online und frei ist, sonst wie bisher in die Cloud (vorgeschalteter Job prüft Runner-Status über die API und wählt runs-on). ACHTUNG: Repo ist heute ÖFFENTLICH (Beschluss 4.12., docs/ERFAHRUNG.md: privat erst mit Mac rund um die Uhr). GitHub rät bei öffentlichen Repos von eigenen Runnern ab: Runner-Jobs nur für push auf eigene Zweige (nie pull_request von Forks), Fork-Workflows nur mit Freigabe, Runner unter eigenem macOS-Benutzer ohne Zugriff auf Niels’ Dateien, keine Schlüssel auf dem Mac. Frage an Niels zum Privat-Schalten läuft (Zugang 2). CI ist Kern → nur Zugang 1. Einrichtung des Runners auf dem Mac begleitet Zugang 2 mit Niels. Abnahme: ein Lauf mit Mac an grün auf dem Mac, einer mit Mac aus grün in der Cloud.
- ~~2026-12-07 11:35 UTC, Zugang 2 (Apps · Alle · Teil 4)~~ → (1) PORTFOLIO angepasst, (2) CI liegt bei Zugang 1 (wartet auf Niels' Freigabe), (3) WW-0070, WW-0071, WW-0072 (Vorrang): **Entscheidung Niels im Chat mit Zugang 2, wörtlich: „Versuche Wiederwert jetzt so schnell wie möglich fertig zu kriegen. Das hat noch vor GainPlate Priorität. Punkt.“** Bitte an Koordination/Steuerung (Zugang 1): (1) Wiederwert sofort wieder aktiv (nicht erst 9.12.), PORTFOLIO-Status „aktiv, Vorrang“; (2) CI-Vorrang umdrehen: Job „Vorrang GainPlate abwarten“ lässt heute jeden Wiederwert-Lauf hinter GainPlate warten (ci.yml, scripts/warte_auf_vorrang.sh) – CI ist Kern, ändert nur Zugang 1; (3) erste Wiederwert-Pakete: Einstell-Assistent Etappe 1 (ohne Server, alle Börsen, Kopier-Knöpfe in Formular-Reihenfolge, „Börse öffnen“, Häkchen „eingestellt“), Grundlage docs/branche/zugang2/Wiederwert-goldener-weg.html und -assistent-schnittstellen.md. Offen bei Niels: ob GainPlate ganz pausiert (Vorschlag Zugang 2: laufende GP-Pakete fertig, keine neuen). Auch an Strang „Apps zum Branchenführer optimieren“ (Handbuch-Regel: Entscheidung für mehr als eine App).
- ~~2026-12-07 10:50 UTC, Steuerung für Wiederwert-Strang, Wiederwert~~ → WW-0069: gemeinsamer Lauf auf genau e4wcma 700c4694 (roter Test aus WW-0068 Teil 2, WW0055QuietMotionTests, in 1ccc77fe behoben); Fehler nur melden. Abnahme: Lauf grün oder Fehlerliste im Paket.
- ~~2026-12-07 06:30 UTC, Zugang 2, Wiederwert, Test rot~~ → vom Strang in 1ccc77fe behoben, Lauf WW-0069: WW0055QuietMotionTests.testNewSurfaceFilesHaveNoOwnAnimations scheitert, weil c2f306b9 (Strang, Release-Compiler-Absturz) in SellPlanView.swift:677 `withAnimation` statt WWMotion.change nutzt. Ziel: Test und Code in Einklang (z. B. benannte Ausnahme nur für stepBack mit Begründung, Bewegung weiter über WWMotion.animation(reduceMotion:surfaceOn:)). Abnahme: Wegwerf-Lauf grün (Lauf 47760772688 war 437/1 skipped/1 failure), Release-Absturz nicht zurückbringen.
- ~~2026-12-07 05:11 UTC, Zugang 2, GainPlate, Uhr Schutzfall Rest~~ → GP-0166 (X-Prüfung PR 293): (a) Gewichtseingabe und kcal-Schnellwert auf der Uhr sind im Schutzfall erreichbar, Gewicht schlägt 70 kg vor (Watch/WatchViews.swift:26-30, 44-48, 288) → im Schutzfall ausblenden; (b) fehlt `numberFree` im Snapshot (alte iPhone-App), gilt false und `showsMealNames/showsFavorites/showsGlassCount` beachten `calm` nicht (WatchShared/WatchSnapshot.swift:105, 119-123) → im Zweifel Schutz. Abnahme: Tests, X-Prüfung; Uhr-Code gegenlesen (CI baut GainPlateWatch nicht).
- ~~2026-12-07 04:22 UTC, Zugang 2, GainPlate, Schutzfall Uhr-App~~ → GP-0164 (a–c; c vorerst ausblenden, Karte nach 9.12.; d Kern-Aufgabe nach 9.12.) (Rest aus X-Prüfung PR 292): (a) zahlenarm zeigt die Uhr-App „Heute %d Gläser“ (Watch/WatchViews.swift:203/209) → ausblenden; (b) im Schutzfall/zahlenarm kcal und Tagessummen gar nicht erst an die Uhr schicken (Sources/WatchLink.swift:229-248) und kcal/Eiweiß der letzten Mahlzeit nicht in die App-Group schreiben (Datensparsamkeit); (c) Entscheidung Niels nötig: Mahlzeitnamen in der Uhr-App („Nochmal“, Favoriten) im Schutzfall zeigen? (d) CI baut Watch-Ziel (Schema GainPlateWatch) nicht – Prüfweg nötig (CI ist Kern → Zugang 1). Abnahme: Tests, X-Prüfung.
- ~~2026-12-07 02:39 UTC, Zugang 2, GainPlate, Schutzfall~~ → GP-0163: Befund X-Prüfung PR 291: (a) großes Widget „Dein Tag“ zeigt im Schutzfall und in der zahlenarmen Ansicht weiter „Nochmal: <Mahlzeit>“ und „+1 Glas · n“ (Widget/GainPlateWidget.swift:239-241); „Schnell eintragen“ fragt Schutzfall/zahlenarm nicht ab (Widget/WidgetIntents.swift:178-183); Mahlzeitname wird immer in die App-Group geschrieben (Sources/Views/DeviceSync.swift:68). Widerspricht ProtectionViews.swift:232-233 („alle Widgets nur Eintragen“). (b) Uhr-Komplikation zeigt kcal immer außer zahlenarm, Sperrbildschirm-Schalter wird nicht beachtet (WatchWidget/GainPlateWatchWidget.swift:65-95). Abnahme: im Schutzfall/zahlenarm keine Namen, keine Zahlen, keine Gläserzahl in allen Widgets und auf der Uhr; Name im Schutzfall gar nicht erst in die Ablage schreiben; Tests; Texte (prot4.widget.lock.d) danach angleichen; X-Prüfung.
- ~~2026-12-07 01:09 UTC, Zugang 2 (Apps · Alle · Teil 3), GainPlate:~~ → GP-0162: Home-Bildschirm-Widgets zeigen im StandBy (Ladeansicht bei gesperrtem iPhone) Zahlen und Mahlzeitnamen („Nochmal: …“), anders als der Sperrbildschirm (ab Werk ohne Zahlen). Befund X-Prüfung GP-0154. Ziel: im StandBy/gesperrt wie Sperrbildschirm behandeln (widgetRenderingMode/isLuminanceReduced o. ä.) oder Einstellungstext „Ab Werk aus“ (Localizable 2612) ehrlich ergänzen. Abnahme: Test, Text DE/EN, X-Prüfung.
- ~~2026-12-06 23:13 UTC, Zugang 2 (Apps · Alle · Teil 3), Wiederwert, L8:~~ → WW-0066: Viele Teile aus einer Tabelle (CSV) anlegen, Gegenstück zum vorhandenen CSV-Export (Inventar PR 264, Niels 6.12. „alle Funktionen“). Abnahme: Import liest eigenen Export verlustfrei zurück, fehlerhafte Zeilen werden gemeldet statt still verworfen, Test Export→Import, nur Apps/Wiederwert, hinter NewSurface.isOn, Wegwerf-Lauf grün.
- ~~2026-12-06 23:13 UTC, Zugang 2 (Apps · Alle · Teil 3), Wiederwert, L11:~~ → WW-0067: Plattform willhaben (AT) ergänzen (Pflichtfelder, Gebühren mit Quelle belegt; Niels 6.12. „nur-US raus, sonst einbauen“). Abnahme: willhaben in Plattformliste/Verkauf-woanders/Gebühren, Gebühren mit Quelle und Datum, Tests, nur Apps/Wiederwert (+ ggf. eigenes Rezept), hinter NewSurface.isOn, Wegwerf-Lauf grün.

> **Übernahme in den Sammelzweig vor Block 2 (8.12. 20:15 UTC, Teil 1):** TestFlight baut aus hebc7k. Dort fehlen derzeit
> 68 Commits von rszyxa (GainPlate) und der Wiederwert-Stand von e4wcma. Plan: deutlich vor dem 19.12. (Block 2, F12
> „nur ansehen“) erst rszyxa, dann e4wcma nach hebc7k (Reihenfolge und Konflikte:
> `docs/branche/zugang2/Wiederwert-uebernahme-e4wcma-hebc7k.md`), danach eine eigene CI auf genau dem Stand.
> Vermittler mit eBay-Routen nur mit Niels' Ja veröffentlichen. Kern-Ergänzung PR 488 (alternateEntries) dabei mitnehmen.
> Vor Block 2 einheitlich machen (nach Niels' Antworten): Testzeit 14 vs. 7 Tage (E5), Preise (F9), Gesundheitswert (F1), Vitamin-D-Karte (F13).

> **Kern-Ausnahme dokumentiert (8.12. 23:15 UTC, Teil 1):** Kern-Teile für GainPlate kamen über rszyxa, nicht über
> hebc7k: PR 409 (Belege, Kamera-Satz) und PR 488 (`alternateEntries`, Standard leer; Kern-Tests grün in Lauf
> 48126395776). Beide vom Koordinator beauftragt und von der Kern-Sitzung gebaut; die Regel „neue Apps ändern den Kern
> nicht“ gilt für App-Stränge, nicht für beauftragte Kern-Arbeit. Übernahme nach hebc7k: PR 517 (rszyxa → hebc7k),
> Nachweis auf `claude/konto1-uebernahme-gp-lauf` (Merge-Stand, Lauf 48183821403), danach e4wcma.

> **Übernahme GainPlate erledigt (8.12. 23:46 UTC, Zugang 1):** PR 517 (rszyxa ce863b0c + GP-0258/PR 518) in hebc7k b27deabb. Push-Lauf 48187918103 grün inkl. Kern-Tests (core=true) und App bauen (GainPlate). Wiederwert (e4wcma → hebc7k) folgt erst nach Niels' Ja zum Vermittler mit eBay (Fragebogen-Karte e-ebay, Block 9.–13.12.): e4wcma bringt proxy/src/ebay.ts + stream.ts mit, hebc7k veröffentlicht den Proxy. Konflikt ScanFlow.swift dann wie in docs/masterplan/intern/GainPlate-uebernahme-rszyxa-hebc7k.md lösen; Wiederwert in aktive_apps.txt.

> **Kern-Ausnahme (9.12. 00:20 UTC, Kern-Sitzung Zugang 1, Auftrag Koordinator):** KERN-XXL-Kamera (Datenschutz-Satz an
> der Kamera ab Bedienungshilfe-Größen höchstens 96 pt, sonst scrollbar; Text unverändert, normale Schrift unverändert;
> Test `CapturePrivacyLineTests`) geht als gleicher Kern-Stand direkt in beide App-Zweige: PR 524 nach e4wcma (zuerst,
> Vorrang Wiederwert), danach eigener PR nach rszyxa. Prüfläufe nur Kern-Tests auf `claude/konto1-kern-xxl-lauf` bzw.
> `claude/konto1-kern-xxl-gp-lauf` (nie einmischen). Übernahme nach hebc7k mit dem nächsten Vereinen. Danach
> KERN-QA-Auslöser-Simulator auf denselben Wegen.

- 9.12. 08:15 UTC, Zugang 1: **Kontingent Konto 1 erschöpft** (Wochengrenze, Sitzungen melden „rejected“ bei Mehrverbrauch), Rückstellung 9.12. 10:00 UTC (11:00 Wien). GP- und WW-Dauerlauf stehen bis dahin; laufende CI-Läufe (GP-Fotolauf 48258727188, WW-Nachweis 48258616740, GP-Nachweis gp-0284-lauf) laufen weiter. Nach Absprache 7.12. (Umschalten ohne Rückfrage): Zugang 2 kann bis dahin Wiederwert/GainPlate-Pakete nehmen. Nicht „Mehr Nutzungsvolumen erhalten“ klicken. Ab 10:00 UTC beide Dauerläufe weiterschicken. PR 561 (Apps/GainPlate/APP.md) erst nach GP-Fotoablage einmischen.

- 9.12. 09:55 UTC, Zugang 1: **Sparmodus App-Arbeit beendet, neue Verteilung** (Wochenbericht `koordination/protokoll/wochenbericht-2026-12-09.md`): Zugang 1 (Konto 1, ab 10:00 UTC frisch) trägt den Großteil (GP- und WW-Dauerlauf, Kern, Einmischen, Fotoläufe), ca. 10 % Reserve für Niels. Zugang 2 (Konto 2 knapp bis Sa 12.12. 9:00 Wien): Sichtprüfung der Belegfotos und Bewertungen, keine Bau-Pakete.
  **Sammelzweige Zugang 2 nicht nach hebc7k zusammengeführt** (APPS-ALLE-STEUERUNG „Offen beim Wechsel“ sagt selbst „vorher klären“): `zugang2-wiederwert-nah` (19 Commits, Stand 6.12.) ist durch e4wcma überholt und widerspricht der Regel „Wiederwert nach hebc7k erst nach Niels' Ja zum Vermittler mit eBay“; `zugang2-habgut-nah` (10) und `zugang2-zutatenklar-nah` (35, Zutatenklar pausiert) gehören nicht zum Auftrag 7.12. (nur GainPlate und Wiederwert). Bleiben liegen, bis Niels oder die Portfolio-Liste sie wieder aufnimmt. PR 191/WW-0033 (resale.ts) kommt mit e4wcma nach hebc7k.

- 9.12. 10:08 UTC, Zugang 1 („Apps · Koordination · Teil 1“, session_01MbRKuBkEy8VzVofEastSnz): **Steuerungs-Wecker übernommen** (Wortlaut 1:1 aus den Vorlagen): Schleife 13:21 Wien = `trig_01WKoPXcsUCH5Z7d8HpGpBWe`, Überplanung 18:37 Wien = `trig_016VBuQJoYWTELn1rgHapTZG` (große Runde 10.12.), Modell-Prüfung 1./15. 15:47 Wien = `trig_016truP8Ugvz4L1KLpkj34zJ` (nächste 15.12.). **„Apps · Alle · Steuerung“: bitte jetzt trig_0169C55iXX5srZdbKKRdB5zh, trig_014SYzMb21HBp4vAB8k2PH8U und trig_01WMFZ9hwsxRXoxQGmEwbiU1 löschen** (meine Antwort per Nachricht kam nicht an: Sitzung nicht erreichbar). Handbuch-Schreiber übernimmt Zugang 1 ab cznay1 2a7f1cc4.

> **Wecker übergeben (9.12.2026 12:01 UTC, „Apps · Alle · Steuerung“):** Teil 1 hat Schleife (trig_01WKoPXcsUCH5Z7d8HpGpBWe), Überplanung (trig_016VBuQJoYWTELn1rgHapTZG) und Modell-Prüfung (trig_016truP8Ugvz4L1KLpkj34zJ) angelegt (eb311212). Die alten trig_0169C55iXX5srZdbKKRdB5zh, trig_014SYzMb21HBp4vAB8k2PH8U, trig_01WMFZ9hwsxRXoxQGmEwbiU1 sind gelöscht. „Apps · Alle · Steuerung“ hat keine Aufgaben mehr und endet; Handbuch-Schreiber ist jetzt Teil 1.

## 2026-12-09 15:58 UTC (Zugang 1): Mac nur 1 Platz
- Seit ca. 14:45 UTC läuft praktisch nur 1 Mac-Job gleichzeitig; jeder weitere wartet 15 Min und wird von GitHub abgebrochen (5 Abbrüche 13:30–15:54: 48313027645, 48320142149, 48321879384, 48328286546, 48336675651). Folge: Mac-Läufe nur noch strikt nacheinander und nur auf Go von Zugang 1. Reihenfolge: GP-Fotos 48331465686 → WW-Fotos Teil 1 (Skript ww-teil-wenn-frei.sh, MAXBELEGT=0) → Nachweise (WW-0190, GP-0288/PR 580).
- CI-Fix eingemischt (PR 581 e4wcma, 582 rszyxa): zweiter Versuch greift jetzt auch bei „abandoned“.

## 2026-12-09 ~19 UTC (Zugang 1): Regel des Inhabers zu Prüfläufen
- Niels: Prüfläufe nur, wenn sie zu einer Verbesserung der App führen, nicht zum Selbstzweck. Befund 9.12.: GP-Mac-Läufe vor allem für Prüfwerkzeuge (GP-0263 Tipp-Test 12 Läufe, GP-0285/0286 Audit 7 Läufe), WW-0188 (Audit-Einordnung) ohne Oberflächen-Änderung; echten Nutzen brachten Kern-Runde 4 (Bezahlseite 16 → 4 Mängel), GP-0285 Mengen-Knöpfe, GP-0288 Suche (Tippfehler 2 → 18 von 28).
- Regel ab sofort (an GP und WW geschickt): Mac-Läufe nur für Änderungen, die Nutzer sehen oder spüren; keine Pakete, die nur Audit/Testwerkzeuge verbessern; 2–3 Soll-Pakete je Nachweis bündeln; rot durch Umgebung höchstens einmal wiederholen; Übersetzungsfehler vorher ohne Mac prüfen. Nachweise bleiben nötig, weil Swift nur auf dem Mac übersetzt wird (ohne Lauf käme kaputter Code in die App).

## 2026-12-09 21:45 UTC (Zugang 1): Stand rszyxa für Sammelzweig und TestFlight

- rszyxa = 67eb1f8e (PR 586, GP-0289 bis GP-0307). Inhalt gleich dem grünen Beweislauf 48406316568 (Kopf b8b4e57a); auf rszyxa selbst kein eigener Lauf ([skip ci]).
- Sichtbar ab Werk: neuer Kopf mit Woche und aufklappendem Monat, Bilanz-Karte, Menüleiste mit „Mahlzeiten“, Fortschritt, Profil mit Plan zuerst. (Berichtigt 23:10 UTC: „eigener Look“ ist NICHT enthalten; GP-0297 liegt nur auf einem Nebenzweig.)
- Nicht sichtbar (ab Werk aus, `gp.targetRangeOn`): der ganze Sollbereich samt „Ziel neu berechnen“ mit Bereich. Grund: Der Inhaber wählt noch Varianten, und eine Zahlenfrage ist offen (Tagesziel liegt beim Zunehmen teils über dem Bereich). Jahresansicht im Kalender noch an. Abnehmen gesperrt.
- Meldungen an den Inhaber darum nicht als „alle sieben Pakete sichtbar“ fassen, und nicht zwischen 22 und 7 Uhr Wien.
- Mac: ein Runner, ab 21:36 UTC belegt durch Wiederwert-Lauf 48411026461. TestFlight-Läufe dahinter anstellen, nichts abbrechen.
- Einzelheiten: `docs/auftraege/gainplate-soll-video-2026-12-09.md`, Abschnitte „Beweislauf und Einfädeln“ und „Offene Entscheidung“.

## 2026-12-09 22:31 UTC (Zugang 1): Stand und Lehre Doppellauf

- rszyxa = 4f3d95a4 (PR 587, GP-0308 bis GP-0314, Beweislauf 48414346332 grün). TestFlight-Lauf 48416879764 vom Sammelzweig grün (22:19 UTC); er enthält den Stand von PR 586, noch ohne PR 587.
- Lehre: Wird ein PR auf einen Kopf ohne [skip ci] geöffnet, startet das Öffnen einen zweiten Lauf (Ereignis pull_request) auf demselben Stand und belegt den einen Mac. Abhilfe ohne CI-Änderung: PR sofort nach dem grünen Lauf öffnen und den pull_request-Lauf in derselben Minute abbrechen (ein normaler Abbruch griff in der Warteschlange nicht, erst der erzwungene).
- Wiederwert: Lauf 48411026461 (Bündel WW-0190 bis WW-0193) neu gestartet 22:28 UTC nach Abbruch ohne Runner. Ohne Mac vorbereitet auf `claude/konto1-ww-0194`: WW-0194 bis WW-0200 (Stände, feste Angaben, Übersicht, Änderungen, Anzeige je Börse, Schrittliste, Einnahmen-Rechnung). Datenschutz-Entwurf: `koordination/zugang1/wiederwert-datenschutz-entwurf-2026-12-09.md` (nur Vorschlag, in die App erst mit Ja des Inhabers).

## Übergabe-Stand GainPlate-Strang (10.12., 01:20 UTC, vom Strang gemeldet, von Zugang 1 eingetragen)

- rszyxa = 32dd4d83. Eingefädelt seit dem Soll-Video: PR 586, 587, 589, 591, 592, 593. TestFlight: Baunummer 135 (d0ea14bc, ohne PR 592/593).
- Arbeitsweise: neuer Zweig ab aktuellem rszyxa; Commits mit [skip ci]; Fallen-Prüfung ohne Mac durch unabhängigen Prüfer (Muster-Tests D276, D283, D237, GP-0192, GP-0219, Z2Gp0319, check_strings); „bereit“ an die Koordination; Lauf nur auf deren Go; Lauf startet ein echter kleiner Commit ohne [skip ci]; bei Grün PR öffnen und den PR-Doppellauf in derselben Minute abbrechen; keine leeren Commits, kein Force-Push.
- Regeln: Kern, Bezahlseite, Estimate.swift und CI nicht ändern; Stufe 2 nur über SurfaceStyle.isStage2; Texte DE/EN; Schutz und Untergrenze hart; LoseRules.released = false; vor Einreichung TestFeatures.inThisBuild = false (STORE.md).
- Schalter (alle in APP.md): gp.targetRangeOn (aus), gp.rangePreset, gp.look (Bisher / Tiefgrün / Hafer und Tanne), gp.preview.home, gp.preview.profileVariant, gp.preview.mealsVariant, gp.preview.weightStrip, gp.balanceVariant a bis d, gp.calendarYear (aus).
- Nicht mehr gebrauchte Zweige: claude/gp-0289-suchwoerter, claude/gp-0297-gesamtbild, claude/gp-0298-kopf-sollbereich.
- Noch nicht gebaut oder nicht in der Vorschau wählbar (aus der Video-Rückmeldung): Wochenleiste mit Balken statt Ringen und weitere Ring-Stellen (Paket 7); Prüfung „erkennt man Cal AI“ für Foto-Ergebnis, Suche, Eintragen-Blatt, Strichcode; Aussehen Platz 3 und 4; Kalender Platz 4; Menüleiste Platz 2 bis 4 (liegt im Kern); Form des Sollbereichs (4 Formen); Mahlzeiten Platz 3 und 4; Fortschritt Platz 3; Profil-Reihenfolgen „Häufiges zuerst“, „Hilfe weit oben“, „nur zwei Gruppen“; Heute Platz 3 und 4.
- Reihenfolge der Koordination: (1) Wochenleiste mit Balken + drei fehlende Profil-Reihenfolgen, (2) Heute Platz 3 und 4, (3) Fortschritt Platz 3 + Kalender Platz 4 + Mahlzeiten Platz 3. Menüleiste und Aussehen Platz 3/4 zurückgestellt.
- Offen beim Inhaber: Tagesziel +10 % beim Zunehmen, Freischaltung Abnehmen, Wahl je Bildschirm und Gesamtbild, ein einziges „Zunehmen“, Logo und Name.
- Offen bei der Koordination: Volltexte der Recherche (Faktoren 1,4/1,6/1,8 + 0,3), Wert für „divers“.

## 14.12.2026 17:55 Wien: Lastverteilung bis Mi 16.12. 9:00 Wien
Konto 1 über 85 % (Inhaber) → Konto 2 trägt die Hauptarbeit an allen Apps; Konto 1 nur Steuerung minimal, App-Wecker in Konto 1 aus. Mi 9:00 neu verteilen.
