# Erster Tag: für Zugang 2 und jeden neuen Strang

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Kurzfassung der Fallen und Formen. Regeln selbst stehen in `docs/BAUHANDBUCH.md` (Rangfolge im Kopf und in Teil E).
Stand 4.12.2026, nach der Schlussprüfung durch Zugang 2 (`docs/abstimmung/pruefung-handbuch-2026-12-04.md`).

## 1 Wo du startest

- Standard-Zweig des Repos ist seit 4.12.2026 17:57 UTC der Sammelzweig `claude/project-thread-hebc7k` (Kern und alle Apps).
- Regelwerke (Handbuch, Übergabe, Erfahrung, Lehren, Messlatte, Portfolio, Schleife, `docs/abstimmung/`) liegen auf
  `claude/project-thread-cznay1`. Dort gilt die neueste Fassung, auch wenn gleichnamige Dateien auf dem Sammelzweig liegen.
- Regeln nur lesen, nie einmischen (der Code auf `cznay1` ist alt):
  `git fetch origin claude/project-thread-cznay1` und dann `git show FETCH_HEAD:docs/BAUHANDBUCH.md`
  (oder `git show origin/claude/project-thread-cznay1:docs/PORTFOLIO.md`, ebenso jede andere Datei unter `docs/`).
- Jede Sitzung zuerst: `koordination/SOLL.md` und `koordination/STATUS.md` (nur auf `cznay1`). Danach Lesereihenfolge: `docs/UEBERGABE.md` Abschnitt 4.

## 2 Checkliste: was Neue am ersten Tag falsch machen

1. [ ] Nicht von `t4magn` starten. Basis ist der Sammelzweig `hebc7k`, eigener Zweig davon, vor jedem Bau einmischen.
2. [ ] Regelwerke auf `cznay1` lesen (Abschnitt 1), nicht nur, was der Sammelzweig zeigt.
3. [ ] `docs/PORTFOLIO.md`, `MESSLATTE.md`, `SCHLEIFE.md`, `VARIANTEN.md`, `RUNDEN.md` aus dem eigenen App-Zweig sind
       oft alt. Maßgeblich ist die Fassung auf `cznay1`.
4. [ ] `cznay1` nie in einen App-Zweig einmischen.
5. [ ] Kopiervorlage `Apps/Restlos` nutzt noch `theme.font`. Nach dem Kopieren auf `theme.system = .premium` und nur
       `textRole` umstellen (Handbuch Schritt 6), sonst fällt die Design-Abnahme durch.
6. [ ] Zwei Abos (Jahr, Monat), kein Wochenabo (Messlatte Nr. 23).
7. [ ] Mac-Läufe nicht verbrennen: Bild-Auswahl `[fotos:6-,9-]` nach Bild-Namen, nie `[fotos:<App-Name>]`; nie von Hand
       über `workflow_dispatch` bauen; kein Push während des eigenen Baus oder während ein Bau wartet (auch nicht nur
       `.md`); Text-Stände mit `[skip ci]` bündeln; nichts unter `scripts/` ändern (baut alle Apps, Prüfskripte nach
       `qa/`); kein `git pull --rebase`, sondern `fetch` und `merge --no-edit` (Handbuch Schritt 5 „Fallen“, ERFAHRUNG G3).
8. [ ] Den Inhaber nie im Chat fragen und ihm keine Klick-Anleitung schreiben. Zugang 2: Frage als Datei (Abschnitt 3).
9. [ ] Nicht selbst messen oder bewerten: kein Modellvergleich, Astra nicht selbst aufrufen, keine eigene Punktzahl
       (Handbuch Teil E „Schluss mit Modellvergleichen“, UEBERGABE Abschnitt 5 Nr. 3 und 5).
10. [ ] Preise nicht aus `scripts/asc_preise.json` oder App Store Connect übernehmen. Es gilt Handbuch Teil E
        („Geltende Entscheidungen“, Preis-Regel) und `Apps/<Name>/APP.md`; Abweichungen melden.
11. [ ] Werkzeuge: `scripts/ci_zeiten.py` liegt nur auf `claude/project-thread-4juzhg`, `scripts/mac-bauer/` nur auf
        `claude/project-thread-4szrjx`. Der Mac-Bauer bleibt aus; der Mac des Inhabers baut nur bei Bedarf über die
        Gerätesitzung (Handbuch Teil E).
12. [ ] Ein „fest“ an alter Stelle kann überholt sein. Zuerst Handbuch Teil E „Vorrang bei Widersprüchen“ und
        ERFAHRUNG „Überholt“ prüfen.

## 3 Form „Frage als Datei“ (Zugang 2)

Eintrag unten in `docs/abstimmung/an-ersten-zugang.md` anhängen, direkt auf `cznay1` hochladen:

```
## 2026-12-08 | Wiederwert | Frage an den Inhaber
Frage: in einfachen Worten, ohne Fachwörter
Warum jetzt: ein Satz
Empfehlung: was Zugang 2 vorschlägt (bis zur Antwort arbeitet er damit weiter)
Vorteile: …
Nachteile: …
Frist: Datum, bis wann die Antwort nötig ist, sonst gilt die Empfehlung (außer Geld, Recht, Sicherheit)
Was sich dadurch ändert: ein Satz
```

Gleiche Form für „Entscheidung mit Frist“ (eigene Entscheidung, Einspruch sieben Tage), „Bitte ans zweite Modell“ und
„Entwurf einer Anleitung“ (dann der Entwurf als Text darunter). Der erste Zugang macht daraus die Karte im Fragebogen.

## 4 Begriffe kurz

| Begriff | Bedeutung |
|---|---|
| Vorrang | GainPlate: geht bei Engpässen vor (`docs/PORTFOLIO.md`) |
| Pilot | Wiederwert: erste Einreichung (Messlatte Nr. 22). „Pilot-App“ in Messlatte Nr. 9 meint die App für Kern-Änderungen; „erste App als Probe“ (UEBERGABE Abschnitt 5) ist die erste App von Zugang 2 |
| Prioritäts-Apps | GainPlate, Wiederwert, Zutatenklar (Fokus bis 31.12.) |
| Test-Fassung | eine Fassung der App bei TestFlight (RUNDEN, Durchlauf 4); GainPlate: Termin 20.12. (`koordination/STATUS.md`). Ein Wechsel des Zugangs bei der Test-Fassung entfällt (Inhaber 4.12. abends: ein Zugang je App von Anfang bis Ende, `docs/UEBERGABE.md` Abschnitt 2) |
| Strang | Arbeitsfaden von Zugang 1; Liste in UEBERGABE „Begriffe“ |
| Astra | Prüfmodell von OpenAI (`gpt-6.2-astra`), nur Zugang 1 ruft es auf |
| Terra | siehe UEBERGABE „Begriffe“ (`gpt-6.1-terra`) |
| Paket | Arbeitseinheit als Datei in `koordination/aufgaben/` (offen, in-arbeit, fertig, blockiert), Kennung wie `GP-0003` oder `A-2026-12-05-13`. „Auftrag“ meint die älteren Blöcke in `docs/abstimmung/auftraege.md` (seit 5.12. Geschichte) |
| Fristen | Einspruch gegen Entscheidung von Zugang 2: sieben Tage; Antwort des Inhabers auf eine Frage: meist ein bis drei Tage; Frist einer Karte: steht in der Karte |
