# Funktionsumbau: Stand je App (zuerst lesen, wenn es um F1–F4 geht)
Erzeugt mit `werkzeuge/funktion/stand.py`, nicht von Hand ändern. Kriterien: `FUNKTION_MESSWERTE.md`. Entscheidungen des Inhabers: `FUNKTION_ENTSCHEIDUNGEN.md`.
Umgebaut: {n} · davon unabhängig geprüft und bestanden: {p} · davon Mac-Test grün auf dem letzten Stand: {m}.
Zweig je App: `claude/funktion-<app klein>`. Er enthält den Stand des App-Zweigs plus die Funktionspunkte und ist **noch nicht** in die App-Zweige übernommen.

## So geht es weiter (jeder Zugang)
1. Rot oder „älterer Stand“: letzten Stand auf dem Mac testen (`werkzeuge/funktion/mac-tests.sh`), Fehler beheben, `mac.json` ergänzen.
2. „nicht bestanden“: Mangel ist laut Spalte „Offen“ meist schon behoben; nur diese Korrektur noch einmal unabhängig prüfen (`2_NACHPRUEFEN.md`), Bericht ergänzen.
3. Geprüft und grün: Zweig in den App-Zweig der App übernehmen (ABLAUF.md, Zeile der App), dabei gemeinsam testen.
4. Danach die Aufgaben ohne Umbau (Spalte „Offen“) und die eigenen Vorteile aus `design-elemente/VORTEILE.md` nach `1_BAUEN.md`.
5. Vor TestFlight, nicht vorher: Kennungen und App-Gruppen der neuen Erweiterungen bei Apple, Eintrag in `scripts/asc_faehigkeiten.json`; neue Bildschirmfotos.

„Mac-Test“ umfasst auch Läufe auf den Macs von GitHub (seit 28.12. abends, Zweige `claude/pruef-<app>-end`).

| App | Letzter Commit | Nachprüfung | Mac-Test | Offen |
|---|---|---|---|---|
