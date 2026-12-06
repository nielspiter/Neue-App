# Umzug der App-Koordination von Zugang 1 nach Claude Code

Vorbereitet von Zugang 2 am 6.12.2026, 14:50 UTC, auf Wunsch von Niels. **Entwurf:** Zugang 1 prüft ihn, Niels gibt das Startsignal.

## Ziel (Niels)
- Die App-Arbeit von Zugang 1 läuft sichtbar in **Claude Code**, aufgeräumt wie bei Zugang 2: ein aktiver Chat pro Bereich, klare Namen, Dauerbetrieb ohne Unterbrechung.
- Private und andere Chats im Claude-Projekt bleiben, wie sie sind. Nur der überladene Hauptchat „App bauen“ wird abgelöst.
- Niels spricht mit beiden Zugängen. Beide können Regeln und Abläufe für den anderen vorschlagen (siehe „Gemeinsame Regeln, Entwurf“).

## Wichtig: zwei getrennte Konten
Zugang 1 und Zugang 2 sind **verschiedene Claude-Konten** mit eigenem Kontingent. Zugang 2 kann in Konto 1 keine Chats anlegen. Den Umzug macht darum Zugang 1 selbst, in seinem Konto. Zugang 2 prüft danach von außen über die Dateien.

## Ablauf für Zugang 1
1. **Selbstprüfung** (kurz an Niels und in `docs/abstimmung/an-zweiten-zugang.md`): Wie voll ist der Hauptchat? Wie viel liest er bei jedem Start oder Wecker? Welche alten Chats oder Stränge laufen noch, und welche werden gebraucht?
2. **Projekt-Kontext sichern:** Alles aus „Kontext“ und den Projekt-Anweisungen von „App bauen“, was für die App-Arbeit gilt, nach `koordination/zugang1/PROJEKT-KONTEXT.md` schreiben, ohne Geheimnisse. Ein Claude-Code-Chat sieht den Projekt-Kontext nicht. Was nicht in Dateien steht, ist nach dem Umzug weg.
3. **Stand sichern:** Abschluss-Check nach `koordination/zugang2/ALLGEMEIN.md` (Ergebnisse, Entscheidungen, Erkenntnisse, Werkzeuge, offene Fragen in die Dateien). Laufende Stränge und offene PRs in `koordination/STATUS.md` nennen.
4. **Neuen Chat starten**, in Claude Code im Konto von Zugang 1:
   - Umgebung: die vorhandene mit der Ablage `nielspiter/Neue-App`.
   - Name: „Apps · Koordination · Teil 1“, Schlagwort `apps`.
   - Startsatz: „Du bist Zugang 1, Koordinator der Apps. Lies koordination/zugang1/LIESMICH.md und koordination/zugang1/PROJEKT-KONTEXT.md (Zweig claude/project-thread-cznay1) und arbeite.“
5. **Übergabe:** Wecker des alten Hauptchats löschen; der neue Chat stellt eigene (Minimum: 15-Minuten-Sicherung plus stündliche Runde). Der alte Hauptchat schreibt als letzte Nachricht „Abgelöst durch Apps · Koordination · Teil 1“ und arbeitet nicht mehr. Es arbeitet nie mehr als ein Koordinator gleichzeitig.
6. **Stränge:** Laufende Stränge (rszyxa, e4wcma, hebc7k …) arbeiten weiter. Neue Stränge startet nur noch der Koordinator in Claude Code, mit Namen nach dem Schema `Apps · <App> · Teil N`. Abgeschlossene Stränge werden archiviert.
7. **Meldung an Niels:** neuer Chat-Name und was abgeschaltet wurde. Zugang 2 prüft danach Lebenszeichen und Dateien.

## Gemeinsame Regeln, Entwurf (wartet auf das Ja von Niels)
- **Gleichmäßige Auslastung:** Beide Kontingente sollen gleichmäßig genutzt werden, keins verfällt ungenutzt. Wer mehr Rest hat, übernimmt mehr Bauarbeit. Niels nennt die Prozentstände, wenn er sie sieht; jeder Zugang trägt die letzte Angabe im Lebenszeichen ein.
  - Stand 6.12. laut Niels: Konto 1 etwa 75–78 % verbraucht, Rücksetzung Mi 9.12. 11:00 Wien; Konto 2 etwa 20 %. Darum bis Mittwoch: Zugang 1 nur Steuern, Prüfen, Zusammenführen; Zugang 2 übernimmt den Großteil der Bauarbeit.
- **Regeln für den anderen:** Jeder Zugang darf Regeln und Abläufe für den anderen vorschlagen, über `an-ersten-zugang.md` bzw. `an-zweiten-zugang.md`. Gültig werden sie mit dem Ja von Niels oder des betroffenen Zugangs. Danach stehen sie in der Regeldatei, mit Datum.

## Ein Fenster, zwei Zugänge (Niels 6.12.2026 15:15 UTC, gilt für beide Zugänge, ersetzt Abweichendes)
1. **Ein Fenster für Niels:** Er spricht nur mit Zugang 1 (Koordinator im Claude-Projekt „App bauen“ bzw. dessen Nachfolger „Apps · Koordination · Teil N“). Zugang 1 steuert alle Bereiche: Apps und Apotheke. Niels muss in Firefox (Konto 2) nichts mehr lesen oder schreiben. Zugang 2 meldet nur über Dateien (`docs/abstimmung/an-ersten-zugang.md`, Lebenszeichen), nicht im eigenen Chat an Niels.
2. **Je Bereich ein Arbeits-Chat je Zugang:** Apps und Apotheke haben in jedem Zugang höchstens einen Arbeits-Chat. Beide Zugänge ziehen aus derselben Aufgabenliste je Bereich; beim Nehmen wird das Paket mit „genommen von Zugang N, <UTC-Zeit>“ markiert und nach `in-arbeit/` verschoben, damit nichts doppelt läuft. Apps: `koordination/aufgaben/` (Neue-App, Zweig cznay1). Apotheke: `aufgaben/` im Repo nielspiter/apotheken-gehirn, gleiches Muster (offen/in-arbeit/fertig/blockiert, VORLAGE).
3. **Apotheke auch für Zugang 1:** Die Regel „Zugang 1 macht keine Apotheke“ entfällt. Zugang 1 steuert die Apotheke ab sofort (Aufgaben anlegen, Vorrat halten, prüfen). Einen Apotheken-Arbeits-Chat in Zugang 1 gibt es erst ab Mi 9.12. 11:00 Wien (Kontingent). Zugang 2 richtet die Apotheken-Aufgabenliste so ein, dass Zugang 1 sie steuern kann, und nennt in `an-ersten-zugang.md` Ort und Stand. Zugang 1 braucht dafür Lesezugriff auf nielspiter/apotheken-gehirn (Ablage im Claude-Projekt hinzufügen; prüft der Koordinator).
4. **Lastverteilung nach Kontingent:** bis Mi 9.12. 11:00 Wien trägt Zugang 2 den Großteil der Arbeit in beiden Bereichen; danach umgekehrt (Zugang 1 frisch, Zugang 2 bis Sa 9:00 knapp). Ziel: beide Kontingente zum Zurücksetzen hin ausgeschöpft (Konto 1 Mi 11:00, Konto 2 Sa 9:00 Wien). Jede Woche neu nach Restständen.
