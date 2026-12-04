# Aufträge an den zweiten Zugang

Nur der erste Zugang legt Aufträge an. Form und Ablauf: `docs/UEBERGABE.md`, Abschnitt 3 „Steuerung des zweiten Zugangs“.
Ort: Diese Datei und der ganze Ordner `docs/abstimmung/` liegen auf `claude/project-thread-cznay1` (Regelwerke), nicht
auf dem Sammelzweig. Status und Bericht schreibt der zweite Zugang direkt hier hinein und lädt auf `cznay1` hoch.

Status „wartet“ heißt: noch nicht abholen. Erste Runde = Probelauf der Steuerung: nur neue Dateien, kein Code, damit nichts mit den laufenden Strängen von
Zugang 1 kollidiert (die Wiederwert- und Zutatenklar-Stränge ändern `Apps/<Name>/` und `SOLL.md` weiter selbst).

## A-2026-12-04-1 | Wiederwert | wartet (erst nach A-2026-12-04-0)
Aufgabe: Abgleich mit dem Marktführer. Lies `Apps/Wiederwert/SOLL.md`, `APP.md`, `STORE.md` (Sammelzweig) und
`docs/branche/04-verkaufen-preise.md` (cznay1). Prüfe frisch im Netz die 3 stärksten Konkurrenz-Apps in Deutschland
(Preis mit Datum, Probezeit, Kernfunktionen, Bewertung im App Store mit Datum, Quelle als Link). Liefere eine Lückenliste:
was der Marktführer hat und Wiederwert laut SOLL nicht, je Punkt Nutzen für Nutzer, Aufwand (S/M/L), Empfehlung
(jetzt / Update / nie) mit Grund. Keine erfundenen Zahlen; Unbelegtes als „nicht belegt“ markieren.
Ergebnis: neue Datei `docs/branche/zugang2/Wiederwert-abgleich-2026-12.md` auf eigener Arbeitskopie
`claude/zugang2-wiederwert-a1`, dann per Pull Request nach `cznay1` (nicht selbst einmischen).
Reihenfolge: 1
Fertig, wenn: Datei mit mindestens 10 belegten Punkten, Quellen verlinkt, Pull Request offen, Bericht hier angehängt.
Modell: Opus 5.5, Recherche-Helfer Sonnet 5.5

## A-2026-12-04-2 | Zutatenklar | wartet (erst nach A-2026-12-04-0)
Aufgabe: wie A-2026-12-04-1, für Zutatenklar. Quellen: `Apps/Zutatenklar/SOLL.md`, `APP.md` (Sammelzweig),
`docs/branche/02-etiketten-familie.md` (cznay1). Zusätzlich: Welche Allergene und Zusatzstoff-Kennzeichnungen nach
EU-Recht (LMIV) zeigt der Marktführer, und welche fehlen laut SOLL? Keine Rechtsberatung, nur Abgleich mit Quelle.
Ergebnis: `docs/branche/zugang2/Zutatenklar-abgleich-2026-12.md`, Arbeitskopie `claude/zugang2-zutatenklar-a2`,
Pull Request nach `cznay1`.
Reihenfolge: 2
Fertig, wenn: wie bei A-2026-12-04-1.
Modell: Opus 5.5, Recherche-Helfer Sonnet 5.5
