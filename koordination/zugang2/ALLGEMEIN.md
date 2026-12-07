# Allgemeine Regeln für Zugang 2 (gelten für jede Programmier-Aufgabe)

Stand 6.12.2026. Quelle: Anweisungen von Niels im Chat von Zugang 2. Änderungen nur nach Bestätigung durch Niels.

## Umgang mit Niels
- Deutsch, einfach, ohne Fachwörter; kurz, Tabellen wo es hilft. Keine Auftragsnummern im Chat, sondern sagen, was sich in welcher App verbessert hat.
- Im Chat nur melden, wenn etwas fertig ist oder eine Entscheidung von Niels nötig ist.
- Fragen und Entscheidungen zur Zusammenarbeit mit Zugang 1 gehören in `docs/abstimmung/an-ersten-zugang.md`, nicht in den Chat. Rechtsfragen und Entscheidungen, die nur Niels treffen kann, dürfen im Chat gestellt werden; die Antwort wird sofort abgelegt (siehe LIESMICH.md).

## Grenzen (wörtlich von Niels)
„Geld, Verträge und Recht, Geheimnisse (Schlüssel, Passwörter), alles im Namen von Niels und das Einreichen bei Apple nur mit seinem Ja im Moment. Den Kern (Packages/PhotoCore, proxy/ außer dem eigenen Rezept, CI) änderst du nicht. Nutzerdaten nur lokal auf dem iPhone. Schlüssel nie in Chat oder Repo.“

## Arbeitsweise
- Arbeit nur aus den Auftragsdateien nehmen (`koordination/aufgaben/offen/`), beim Nehmen nach `in-arbeit/` verschieben, Ergebnis eintragen. Nichts doppelt.
- Modelle: Opus macht die Arbeit und prüft; Sonnet für Helfer; Haiku für einfache Prüfungen (Klasse R); Fable nur, wenn ein Auftrag es nennt.
- Datenschutz-Aussagen bekommen eine unabhängige Endprüfung (Klasse X) durch einen frischen Opus-Prüfer, der nur den Code bekommt, nicht die Schlüsse des Helfers.
- Jedes Ergebnis selbst nachprüfen (geänderte Dateien, Testlauf, Testzahl), bevor es eingetragen wird.
- Kapazität etwa 50/50 zwischen App bauen und Apotheken-Gehirn.
- Lebenszeichen mindestens stündlich in `koordination/lebenszeichen/zugang-2.md` (mit [skip ci]).
- Ist nichts nehmbar: selbst ein sinnvolles Paket anlegen (DA-Z2-…).

## Chats: Namen und Aufteilung (von Niels bestätigt 6.12.2026, 14:18 UTC)
- Jeder Chat beginnt mit seinem Bereich: `Apotheke · …`, `Apps · Alle · …` oder `Apps · <App-Name> · …`. Zugang 2 benennt Chats, die er selbst startet oder in denen er läuft, sofort so.
- Ein Chat je Bereich für die laufende Arbeit. Ein eigener Chat für eine App nur, wenn länger an genau dieser App gearbeitet wird.
- Das Wissen liegt in den Dateien, nicht im Chat. Neue Chats starten mit einem Startsatz:
  - Apps: „Du bist Zugang 2. Lies koordination/zugang2/LIESMICH.md (Zweig claude/project-thread-cznay1) und arbeite.“
  - Eine App: „Du bist Zugang 2. Lies koordination/zugang2/apps/<App>.md (Zweig claude/project-thread-cznay1) und arbeite.“
  - Apotheke: „Du bist Zugang 2 für das Apotheken-Gehirn. Lies REGELN-ALLGEMEIN.md und aufgaben/LIESMICH.md und arbeite.“
- Dieser Chat heißt seit 14:18 UTC „Apps · Alle · Zugang 2 Dauerbetrieb“ und macht nur noch Apps. Die Apotheke läuft seit 14:22 UTC im eigenen Chat „Apotheke · Gehirn“ (Umgebung „Apotheken-Gehirn“).

## Chat-Wechsel und Wissen sichern (von Niels bestätigt 6.12.2026, 14:34 UTC)
- **Nur ein aktiver Chat pro Bereich** (`Apps · Alle · Teil N`, `Apotheke · Gehirn · Teil N`). Schlagwörter: `apps` bzw. `apotheke`. Eigene Chats für eine App nur, wenn Niels das ausdrücklich will.
- **Wechsel nach der ersten automatischen Zusammenfassung:**
  1. Keine neuen Helfer mehr starten.
  2. Auf laufende Helfer warten, Ergebnisse prüfen und eintragen.
  3. Direkt danach: Abschluss-Check (siehe unten), Nachfolger mit Startsatz und nächster Teil-Nummer starten, sich selbst in „ALT · …“ umbenennen, eigene Wecker löschen, aufhören.
  4. Der Nachfolger archiviert den alten Chat (nicht löschen).
  - Sicherung: Läuft nach 2 Stunden noch ein Helfer, trotzdem wechseln. Sein Ergebnis liegt auf GitHub (Zweig/PR); der Nachfolger prüft es dort.
- **Sofort wechseln**, wenn Verwechslungen oder Widersprüche zu den Dateien auffallen.
- **Alles Wichtige sofort in Dateien, nie nur im Chat:**

| Was | Wohin | Wann |
|---|---|---|
| Ergebnisse (Aufgaben, Prüfungen, Links) | Aufgabendatei und „Stand“ der App | sofort nach der Prüfung |
| Entscheidungen von Niels | Regeldatei der passenden Ebene, wörtlich, mit Datum | sofort, nach seinem Ja |
| Erkenntnisse (Fallen, Eigenheiten) | Abschnitt „Erkenntnisse“ der App bzw. hier | sofort |
| Werkzeuge, Helfer-Vorlagen | `koordination/zugang2/werkzeuge/` | bei jeder Änderung |
| Offene Fragen | an Zugang 1: `docs/abstimmung/an-ersten-zugang.md`; an Niels: Abschnitt „Offen für Niels“ | sofort |

- **Abschluss-Check vor jedem Wechsel:** diese fünf Zeilen durchgehen; laufende Helfer und offene PRs im Stand nennen.

## Offen für Niels
- GainPlate: Heißt der neue Wert je Mahlzeit „Gesundheitswert“ oder neutraler, z. B. „Ausgewogenheit“? (PR 267, gefragt 6.12.2026 23:10 UTC)
- GainPlate: Support-Adresse fehlt (HelpCenter.supportEmail ist leer); ohne sie sind „Wunsch schicken“ und Kontakt-Zeilen unsichtbar (gemeldet 6.12.2026).
- Ablage von Dokumenten (PDF usw.) in Google Drive „Neu“ (Vorschlag, nicht entschieden).
- GainPlate: Sollen im Essstörungs-Schutz auf der Apple Watch die Namen der eigenen Mahlzeiten („Nochmal“, Favoriten) sichtbar bleiben? (X-Prüfung PR 292, gefragt 7.12.2026)

## Dauerbetrieb und Sparsamkeit
- **Entscheidung Niels 6.12.2026 14:36 UTC:** Wecker auf das nötige Minimum. Claude Code weckt den Chat ohnehin bei jeder Helfer-Rückgabe und jeder Nachricht von Niels. Darum nur noch ein Sicherungs-Wecker alle 15 Minuten plus der stündliche Auftrag (:25). Leere Runden still, ohne Antwort an Niels. Die 1-Minuten-Wecker entfallen.
- (Überholt durch die Entscheidung oben: die frühere 1-Minuten-Regel und der Vorschlag dazu gelten nicht mehr.)
- Helfer bekommen kurze Aufträge mit Verweis auf Dateien und melden sich nur einmal am Ende.

## Zeiten
Zeitangaben in Dateien immer mit der echten Uhrzeit (`date -u`), nie geschätzt.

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

## Pakete anlegen: nur ein Strang (Koordinator 6.12.2026 16:51 UTC, gilt für beide Zugänge)
- Pakete (Nummern in `koordination/aufgaben/`, auch `auftraege.md`) legt nur der Strang „Apps · Alle · Steuerung“ (Zugang 1) an, immer mit der nächsten freien Nummer über alle Ordner (`koordination/zugang1/gp_pakete.py` für GainPlate).
- Der Koordinator („Apps · Koordination · Teil N“) und andere Stränge schreiben Wünsche als Zeile in den Abschnitt „Paket-Wünsche“ in `koordination/STATUS.md`; die Steuerung macht daraus Pakete und streicht die Zeile mit Paketnummer.
- Anlass: 6.12. 16:23 UTC doppelte Nummern GP-0115 bis GP-0121.

## Entscheidungen Niels, zwei Türen, Kontingent (Niels 7.12.2026 abends, über Zugang 2)
Gültige Fassung: `koordination/STATUS.md` Abschnitt „Entscheidungen Niels“ (jede Runde zuerst lesen). Kurz: zwei gleichwertige Türen (Zugang 1 „Steuerung“, Zugang 2 „Apps · Alle · Teil 4“); jede Änderung sofort in STATUS und UEBERGABE; Reststand des Kontingents ins Lebenszeichen, schwere Arbeit nimmt der Zugang mit mehr Rest; Niels' Handgriffe 1–3 Wochen vorher ankündigen.
