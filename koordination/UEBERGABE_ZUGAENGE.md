# Übergabe zwischen Zugang 1 und Zugang 2 (zuerst lesen)

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Eine Seite, immer aktuell. Jeder Zugang zieht seine Zeilen am Ende jeder Runde nach (`[skip ci]`, vorher `git pull --rebase`).
Einzelheiten je App: `koordination/pruefung-apps/ABLAUF.md`. Feste Wünsche: `koordination/WUENSCHE_INHABER.md`.
Dieses Repo ist öffentlich: nichts Privates hier, das gehört in Google Drive „Claude Google/Zentrale“.

## Wer arbeitet woran

| Zugang | Zuletzt | Belegt | Nächster Schritt |
|---|---|---|---|
| Zugang 2 | 28.12.2026, 13:10 UTC | Apps Nr. 2–56 und 59 sowie 57 und 58 (eigener Chat) | Funktion am Quelltext bestanden (55 von 59): 1–20, 22–54, 56, 59; offen 21 und 55 (kleiner Nachbau) sowie 57 und 58 (eigener Chat). Nr. 1 (Wiederwert): Funktion Lauf 8 am 27.12. bestanden, Design-Fotos nur mit Schlüssel aus Zugang 1. Prüfläufe, Fotos und Design-Noten folgen; GitHub-Macs sind der Engpass (rund 90 Läufe warten). Nächster Schritt: Übergaben der Bauer aufnehmen, Nachprüfer wecken, bei fertigen Fotos drei neue blinde Design-Prüfer. Kern: Zwischenspeicher (vier Commits) wartet auf Kern-Tests 52258647057; Aufnahmezeit, Schwärzung, Preisspannen (dab72d723, 68782e85f, 91811470e) geprüft, Lauf 52271569919; alles kommt gebündelt als Kern-Paket (claude/pruef-kern-paket1, KERN-PAKET.md). Kauf-Test: Vergleichslauf 52258653616, erst Wortlaut mehrfach grün, dann alle. Stand je App immer in pruefung-apps/ABLAUF.md, Funde für alle Apps dort Nr. 5–41. Übersicht für Niels: Leitstand Zugang 2, Drive „02 Stand der Apps“ |
| Zugang 1 | bis 27.12.2026 vormittags | nichts (keine Tokens bis 30.12., 11:00 Wien) | siehe unten |

## Wechsel der Hauptarbeit (Inhaber, 28.12.2026, bindend)

- Zugang 2 ist am 28.12. bei rund 90 % seines Kontingents. Es erneuert sich erst am **Samstag, 02.01.2027, 9:00 Wien**.
- **Zugang 1 übernimmt die Hauptarbeit ab Mittwoch, 30.12.2026, 11:00 Wien.** Bis dahin arbeitet Zugang 2 nur noch sparsam weiter: laufende Umbauten sichern, prüfen, testen, Stand hier nachziehen.
- Alles, was der andere Zugang braucht, liegt hier oder in der Drive-„Zentrale“. Nichts bleibt nur in einem Chat, Arbeitsordner oder Konto-Gedächtnis.

**Lesereihenfolge für den übernehmenden Zugang**
1. `WUENSCHE_INHABER.md`: alle Regeln und Wünsche (die untersten Abschnitte sind die neuesten).
2. Diese Datei.
3. `pruefung-apps/ABLAUF.md`: Stand der Prüfrunden je App (richtig, stabil, Design).
4. `FUNKTION_STAND.md`: Stand des Funktionsumbaus je App samt nächstem Schritt; Kriterien in `FUNKTION_MESSWERTE.md`, Aufträge und Testskript in `werkzeuge/funktion/`.
5. `design-elemente/VORTEILE.md`: Schwächen des Marktführers, Platz 2 und 3, drei bis fünf eigene Vorteile je App mit Abnahme. **Nächster Bauschritt nach den offenen Mac-Tests:** je App zuerst die Vorteile mit Aufwand „klein“, dann „mittel“.
6. `FUNKTION_ENTSCHEIDUNGEN.md` und `FUER_NIELS_AM_ENDE.md`: was ein Ja des Inhabers braucht. Ohne Ja nicht tun, nicht warten, weiterarbeiten.
7. Design: `docs/design/DESIGN_ARBEITSANWEISUNG.md` und `design-elemente/SOLL_IST.md`.

## Leitstand (eine Seite für alles, gleich in beiden Zugängen)

| Zugang | Link | Wird erneuert |
|---|---|---|
| Zugang 2 | https://claude.ai/artifact/CNRWXAwLdTypesp1qvvz1d (slug `5c123fa5-7830-4233-91da-3632744fb740`) | täglich morgens von selbst |
| Zugang 1 | noch anlegen (Start-Schritt 6), Link hier eintragen | danach täglich von selbst |

Er zeigt Stand, Zeitplan und zu jeder App alle Bildschirme mit Datum. Quelle und Anleitung: `koordination/leitstand/README.md`. Die weiteren Softwareprojekte stehen in Drive „Zentrale/05 Weitere Softwareprojekte“.

## Start von Zugang 1 am 30.12.2026

1. Diese Datei, ABLAUF.md und die neuen Zeilen in WUENSCHE_INHABER.md lesen. Alte Chats nicht aus dem Gedächtnis fortsetzen: Der Stand hier ist neuer.
2. **Alles nachtragen, was nur in Zugang 1 liegt:** Leitstand samt Antworten von Niels, Projektseite, Aufgaben und Projekte seit dem 14.12., Projekt-Dateien und Konto-Gedächtnis. Technisches hierher, Privates in die Drive-„Zentrale“.
3. Prüfen, ob dort dasselbe Google Drive verbunden ist. Wenn nicht, das Niels in einem Satz sagen.
4. Wiederwert (Etikami): Design-Fotos entschlüsseln und die Design-Prüfung abschließen. Der Schlüssel liegt nur in Zugang 1.
6. **Leitstand anlegen** nach `koordination/leitstand/README.md` (erstes Mal `--alles`), Link oben eintragen, Niels den Link schicken und eine tägliche Aufgabe „Leitstand aktualisieren“ einrichten.
5. **Funktionsumbau fortsetzen** nach `FUNKTION_STAND.md` (Zweige `claude/funktion-<app>`): erst fehlende Mac-Tests und Nachkontrollen, dann in die App-Zweige übernehmen.
7. **Neue Regeln vom 28.12. beachten** (WUENSCHE_INHABER.md, unterste Abschnitte): nichts veröffentlichen, sparsam mit dem Kontingent, gemeinsamer Leitstand.
8. Danach weitere freie Apps übernehmen, von hinten her (ab Nr. 43 abwärts), damit sich die Zugänge nicht treffen. Apps, die oben als belegt stehen, nicht anfassen. Vor Beginn die eigene Zeile oben eintragen.

## Regeln gegen Doppelarbeit

- Eine App gehört immer nur einem Zugang. Belegt gilt, solange es oben steht.
- Fällt ein Zugang aus, übernimmt der andere dessen Apps mit dem letzten hochgeladenen Stand und ändert die Tabelle.
- Der Leitstand jedes Zugangs wird aus diesen Dateien erzeugt. Antworten von Niels aus dem Leitstand noch in derselben Runde in WUENSCHE_INHABER.md eintragen (Privates in Drive).
