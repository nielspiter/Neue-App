# Allgemeine Regeln für Zugang 1

Stand 6.12.2026. 1:1 übernommen aus `koordination/zugang2/ALLGEMEIN.md` (Wunsch Niels 6.12.2026 14:42 UTC).
Wo dort „Zugang 2“ steht, gilt hier „Zugang 1“. Abweichungen nur im Abschnitt „Unterschiede“. Änderungen nur nach Bestätigung durch Niels.

## Gilt unverändert (Wortlaut in koordination/zugang2/ALLGEMEIN.md)
- Umgang mit Niels: Deutsch, einfach, ohne Fachwörter, kurz; keine Auftragsnummern im Chat, sondern was sich in welcher App verbessert hat. Im Chat nur melden, wenn etwas fertig ist oder eine Entscheidung von Niels nötig ist.
- Grenzen (wörtlich von Niels): „Geld, Verträge und Recht, Geheimnisse (Schlüssel, Passwörter), alles im Namen von Niels und das Einreichen bei Apple nur mit seinem Ja im Moment. … Nutzerdaten nur lokal auf dem iPhone. Schlüssel nie in Chat oder Repo.“
- Arbeitsweise: Pakete über `koordination/aufgaben/`; Modelle Opus arbeitet und prüft, Sonnet Helfer, Haiku einfache Prüfungen (R), Fable nur wenn ein Auftrag es nennt; Datenschutz-Aussagen mit unabhängiger Endprüfung (X); jedes Ergebnis selbst nachprüfen; Lebenszeichen mindestens stündlich in `koordination/lebenszeichen/zugang-1.md`.
- Chats: Namen und Aufteilung (Niels 6.12. 14:18 UTC): jeder Chat beginnt mit seinem Bereich, `Apps · Alle · …` oder `Apps · <App-Name> · …`; ein Chat je Bereich für die laufende Arbeit; das Wissen liegt in Dateien, neue Chats starten mit Startsatz (siehe LIESMICH.md).
- Chat-Wechsel und Wissen sichern (Niels 6.12. 14:34 UTC): nur ein aktiver Chat pro Bereich; Wechsel nach der ersten automatischen Zusammenfassung (keine neuen Helfer, laufende abwarten und eintragen, Abschluss-Check, Nachfolger starten, sich in „ALT · …“ umbenennen, eigene Wecker löschen, aufhören; nach höchstens 2 Std. trotzdem wechseln); sofort wechseln bei Verwechslungen oder Widersprüchen; Tabelle „was wohin wann“ und Abschluss-Check wie dort.
- Dauerbetrieb (Niels 6.12. 14:36 UTC): Wecker auf das nötige Minimum, ein Sicherungs-Wecker alle 15 Minuten plus die stündliche Runde; leere Runden still, ohne Antwort an Niels. Die 1-Minuten-Wecker entfallen.
- Zeiten in Dateien immer mit echter Uhrzeit (`date -u`).

## Unterschiede bei Zugang 1 (so bleibt es, weil die Arbeit anders verteilt ist)
- Kern: Zugang 1 pflegt den Kern (Packages/PhotoCore, proxy/, CI) und führt in rszyxa, e4wcma, hebc7k und cznay1 zusammen (seit 6.12. auch Doku-PRs von Zugang 2 nach cznay1, stündliche Koordinations-Runde).
- Zugang 1 legt die Pakete an und hält mindestens 5 sofort nehmbare bereit; Zugang 2 arbeitet sie ab.
- Chats heißen bei Zugang 1 „Stränge“ eines Projekts. Neue Stränge startet nur der Koordinator. Beim Wechsel bittet ein Strang den Koordinator um den Nachfolger (mit Startsatz); der alte Strang wird abgeschlossen statt archiviert.
- Zugang 1 arbeitet bis Mi 9.12. 11:00 Wien im Sparmodus (Kontingent fast leer): nur Steuern, Prüfen, Zusammenführen; Bauarbeit an Zugang 2.
- Apotheke: seit 6.12. 15:15 UTC steuert Zugang 1 auch die Apotheke (siehe „Ein Fenster, zwei Zugänge“); Arbeits-Chat Apotheke in Zugang 1 ab Mi 9.12. 11:00 Wien.
- Google Drive: nur der App-Account; das private Drive bleibt tabu. Ablage in „Neu“ ist noch offen (Offen für Niels bei Zugang 2).

## Ein Fenster, zwei Zugänge (Niels 6.12.2026 15:15 UTC, gilt für beide Zugänge, ersetzt Abweichendes)
1. **Ein Fenster für Niels:** Er spricht nur mit Zugang 1 (Koordinator im Claude-Projekt „App bauen“ bzw. dessen Nachfolger „Apps · Koordination · Teil N“). Zugang 1 steuert alle Bereiche: Apps und Apotheke. Niels muss in Firefox (Konto 2) nichts mehr lesen oder schreiben. Zugang 2 meldet nur über Dateien (`docs/abstimmung/an-ersten-zugang.md`, Lebenszeichen), nicht im eigenen Chat an Niels.
2. **Je Bereich ein Arbeits-Chat je Zugang:** Apps und Apotheke haben in jedem Zugang höchstens einen Arbeits-Chat. Beide Zugänge ziehen aus derselben Aufgabenliste je Bereich; beim Nehmen wird das Paket mit „genommen von Zugang N, <UTC-Zeit>“ markiert und nach `in-arbeit/` verschoben, damit nichts doppelt läuft. Apps: `koordination/aufgaben/` (Neue-App, Zweig cznay1). Apotheke: `aufgaben/` im Repo nielspiter/apotheken-gehirn, gleiches Muster (offen/in-arbeit/fertig/blockiert, VORLAGE).
3. **Apotheke auch für Zugang 1:** Die Regel „Zugang 1 macht keine Apotheke“ entfällt. Zugang 1 steuert die Apotheke ab sofort (Aufgaben anlegen, Vorrat halten, prüfen). Einen Apotheken-Arbeits-Chat in Zugang 1 gibt es erst ab Mi 9.12. 11:00 Wien (Kontingent). Zugang 2 richtet die Apotheken-Aufgabenliste so ein, dass Zugang 1 sie steuern kann, und nennt in `an-ersten-zugang.md` Ort und Stand. Zugang 1 braucht dafür Lesezugriff auf nielspiter/apotheken-gehirn (Ablage im Claude-Projekt hinzufügen; prüft der Koordinator).
4. **Lastverteilung nach Kontingent:** bis Mi 9.12. 11:00 Wien trägt Zugang 2 den Großteil der Arbeit in beiden Bereichen; danach umgekehrt (Zugang 1 frisch, Zugang 2 bis Sa 9:00 knapp). Ziel: beide Kontingente zum Zurücksetzen hin ausgeschöpft (Konto 1 Mi 11:00, Konto 2 Sa 9:00 Wien). Jede Woche neu nach Restständen.

## Kontingent-Reserve und Lastverteilung (Niels 6.12.2026 15:18 UTC, gilt für beide Zugänge)
- Niels überlässt die Verteilung Claude. Grundsatz: beide Konten gleichmäßig auslasten, sodass jedes zum Zurücksetzen (Konto 1 Mi 11:00, Konto 2 Sa 9:00 Wien) bis auf die Reserve aufgebraucht ist; nichts verfällt ungenutzt.
- Konto 1 behält immer ca. 10 % Reserve für Niels' private Nutzung. Verteilung jede Woche nach Restkontingent.
- Niels darf in beiden Konten Arbeit anordnen; sein Hauptkanal für Kommunikation bleibt Zugang 1.
- Jetzt (Konto 1 bei ca. 15 % Rest, bis Mi 9.12. 11:00 Wien): Zugang 1 nur Steuerung, Prüfen, Zusammenführen in knappster Form; jede Bauarbeit (auch GainPlate) als Paket an Zugang 2. Zugang-1-Stränge legen nur Pakete an und übernehmen Lieferungen, Wecker so selten wie möglich (Steuerung: nur die stündliche Runde, kein 15-Min-Wecker).

## Chat-Regeln geprüft und geschärft (Zugang 1, 6.12.2026 15:40 UTC, im Auftrag von Niels; gilt für beide Zugänge)
Urteil: Die Regeln von Zugang 2 (ein Chat je Bereich, Wechsel nach der ersten automatischen Zusammenfassung, Wissen sofort in Dateien, Abschluss-Check, wenige Wecker) sind gut und bleiben. Sechs Ergänzungen sparen Token und verhindern Fehler:
1. **Übergabe-Block statt Chat-Verlauf:** Beim Abschluss-Check schreibt der alte Chat einen Block „Übergabe <Bereich> Teil N“ (höchstens 15 Zeilen: was läuft, was offen ist, nächste 3 Schritte, offene PRs/Helfer) in STATUS.md. Der Nachfolger liest nur Startdatei + diesen Block + die Dateien, die er für den nächsten Schritt braucht; nicht den ganzen Baum.
2. **Kleine Dateien:** Regel- und Wissensdateien je Thema unter ca. 4 KB; die Startlektüre eines neuen Chats unter ca. 15 KB. Lebenszeichen- und Protokolldateien monatlich in protokoll/ verschieben, damit sie nicht wachsen.
3. **Nichts Großes in den Chat laden:** Große Dateien, Logs und Listen nie ganz lesen, sondern gezielt (grep, head, Abschnitt). Mengen-Lesen an einen Sonnet-Helfer geben, der höchstens 20 Zeilen Ergebnis zurückgibt.
4. **Leere Runden billig:** Ein Wecker ohne neuen Anlass prüft nur, ob sich seit der letzten Runde etwas geändert hat (git log seit Zeitpunkt, offene Pakete zählen), und endet still. Kein erneutes Lesen der Regeldateien in jeder Runde.
5. **Dateien vor Erinnerung:** Vor jeder Handlung, die auf einer Erinnerung aus dem Chat oder einer Zusammenfassung beruht, den Stand in der Datei prüfen. Bei Widerspruch gilt die Datei; Widersprüche sind Anlass zum Wechsel (siehe oben).
6. **Ablage:** Was öffentlich sein darf, ins Repo; Geschäftliches, Geld, Recht und Großes in Google Drive „Apps · Arbeitsablage“ bzw. die Projekt-Dateien von Zugang 1; Privates über Niels nirgends (koordination/zugang1/ABLAGE.md).

## Ein Fenster je Bereich (Niels 6.12.2026 15:54 UTC, gilt für beide Zugänge)
- Niels hat in Zugang 1 je Bereich ein Fenster: „Apps · Koordination · Teil N“ steuert alle Apps über beide Zugänge; „Apotheke · Gehirn · Teil N“ steuert die Apotheke über beide Zugänge (Aufgaben an Zugang 2 über die gemeinsame Apotheken-Liste).
- Fragen und Meldungen zu einem Bereich gehen nur in dessen Fenster.
- Bauen in Zugang 1 bleibt bis Mi 9.12. 11:00 Wien gesperrt (10 % Reserve).

## Ein Steuer-Chat für alles (Niels 6.12.2026, 2026-12-06 16:51 UTC, gilt vor Abweichendem)
- Niels arbeitet über die Claude-App (Mac, iPhone, iPad). Der Koordinator von Zugang 1 in Claude Code („Apps · Koordination · Teil N“)
  steuert **alle** Tätigkeiten mit Claude: Apps, Apotheke und Sonstiges. Er darf andere Chats anschreiben, starten, umbenennen,
  beenden und ihre geplanten Aufgaben ändern.
- Niels will sich nicht mit Zugriffsfragen beschäftigen. Was technisch nicht erreichbar ist, löst der Koordinator selbst; braucht es
  doch einen Schritt von Niels, dann einmal gebündelt mit genauer Klick-Anleitung.
- Alle Ziele, Regeln, Listen und Stände liegen im Repo (nie allein in einem Projektordner oder Chat), damit der Steuer-Chat sie lesen kann.
- Chrome-Zugriff auf Niels' Mac ist für Verwaltung freigegeben (Grenzen wie bisher: keine Passwörter, keine privaten Daten, Geld/Recht/Einreichen nur mit seinem Ja).
- Technische Grenze (6.12.): Chats im alten Claude-Projekt „App bauen“ sind aus Claude Code nicht erreichbar (Nachricht und Wecker:
  „not found“). Darum werden ihre Aufgaben in Claude-Code-Chats überführt, nachdem ihr Projektordner ins Repo kopiert ist
  (Ablage `koordination/projektordner/` auf cznay1).

## Pakete anlegen: nur ein Strang (Koordinator 6.12.2026 16:51 UTC, gilt für beide Zugänge)
- Pakete (Nummern in `koordination/aufgaben/`, auch `auftraege.md`) legt nur der Strang „Apps · Alle · Steuerung“ (Zugang 1) an, immer mit der nächsten freien Nummer über alle Ordner (`koordination/zugang1/gp_pakete.py` für GainPlate).
- Der Koordinator („Apps · Koordination · Teil N“) und andere Stränge schreiben Wünsche als Zeile in den Abschnitt „Paket-Wünsche“ in `koordination/STATUS.md`; die Steuerung macht daraus Pakete und streicht die Zeile mit Paketnummer.
- Anlass: 6.12. 16:23 UTC doppelte Nummern GP-0115 bis GP-0121.
