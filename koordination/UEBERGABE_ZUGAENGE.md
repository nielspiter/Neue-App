# Übergabe zwischen Zugang 1 und Zugang 2 (zuerst lesen)

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Eine Seite, immer aktuell. Jeder Zugang zieht seine Zeilen am Ende jeder Runde nach (`[skip ci]`, vorher `git pull --rebase`).
Einzelheiten je App: `koordination/pruefung-apps/ABLAUF.md`. Feste Wünsche: `koordination/WUENSCHE_INHABER.md`.
Dieses Repo ist öffentlich: nichts Privates hier, das gehört in Google Drive „Claude Google/Zentrale“.

**Vorrang seit 30.12.2026 (Inhaber, beide Zugänge, auch künftige Apps):** Alle Apps auf das Niveau preisgekrönter Apps bringen, je App mit Sollplan samt möglicher Fehler, ohne Unterbrechung bis zur Marktreife. Andere Aufgaben unterbrechen das nicht. Wortlaut und Regeln: `WUENSCHE_INHABER.md`, erster Abschnitt. Maßstab: `docs/design/MASSSTAB_PREISGEKROENTE_APPS.md`.

## Wer arbeitet woran

| Zugang | Zuletzt | Belegt | Nächster Schritt |
|---|---|---|---|
| Zugang 2 | 29.12.2026, 03:00 UTC | Apps Nr. 2–56 und 59 sowie 57 und 58 (eigener Chat) | Funktion am Quelltext bestanden: 57 von 59, offen 57 und 58 (eigener Chat). **Prüfläufe auf GitHub:** alle 11 Apps mit Kern-Paketen 1+2 grün; von den umgebauten Funktionsständen 47 von 47 grün (`koordination/FUNKTION_STAND.md`). **Kaufprüfung:** Ursache gefunden, bei Wortlaut vollständig grün; in die übrigen Apps übernehmen (ABLAUF, Punkt 9). GitHub-Warteschlange leer. Nächste Schritte für Zugang 1: 1. Umbau unabhängig prüfen bei Heimtunnel, Verabredet, Vorfahrt, Wortfang und die klare Zahl in GainPlate (c6e8a97bc). 2. Funktionszweige (`claude/funktion-<app>`) und Kern-Pakete in die App-Zweige zusammenführen. 3. Kaufprüfung in jede App einbauen (ABLAUF, Punkt 9), dann je App ein Prüflauf auf dem Endstand, nicht mehrere. 4. Design nach den neuen Sollbeschreibungen. |
| Zugang 1 | 30.12.2026, 18:10 UTC | alle Apps, seit 30.12. auch Nr. 57 und 58: Restlos auf `claude/pruef2-restlos` (aus `claude/pruefung-restlos` ed9ff1139), Spurenfrei auf `claude/pruef2-spurenfrei` (aus `claude/pruefung-spurenfrei` 9525a8aa1); die Zweige von Zugang 2 bleiben unberührt | Kern-Pakete 1+2, Preis- und Datenschutztexte, Kaufprüfung und eigene Vorteile („klein“ überall, „mittel“ in den zehn wichtigsten) eingebaut. Prüfläufe auf `claude/pruef2-<app>` (Stilfaden `claude/pruef-stilfaden-end`), grüne Stände gehen automatisch auf den App-Zweig und in die interne Testgruppe. Vermittlungsserver gesammelt auf `claude/proxy-sammel` (349 Tests grün, NICHT veröffentlicht). |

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
| Zugang 1 | Leitstand https://claude.ai/artifact/FcatFeVL9tLEhHzgtVDExB, Konkurrenzvergleich aus diesen Dateien https://claude.ai/artifact/XCsyJa6YLj4T1YUTx6JPGD (30.12.2026, nur mit Anmeldung von Zugang 1) | Leitstand täglich von selbst |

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
