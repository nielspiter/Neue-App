# Übergabe an einen zweiten Zugang

Auftrag des Inhabers (4.12.2026): Wenn ein zweites Abo dazukommt, muss es die gesammelte Erfahrung reibungslos und so
gut wie ohne Qualitätsverlust übernehmen. Diese Seite ist der Einstieg dafür. Geführt wird sie vom Strang, der auch
`docs/BAUHANDBUCH.md` führt (ein Schreiber).

Stand: Entwurf 1 vom 4.12.2026. Ein zweiter Zugang besteht noch nicht. Alles hier ist Vorbereitung und noch an keiner
echten Übergabe gemessen.

## 1 Was getrennt ist und was geteilt wird

Ein zweiter Zugang ist ein eigenes Projekt mit eigenem Gedächtnis, eigenen Strängen und eigenem Kontingent. Er sieht
weder die Chats noch das Gedächtnis noch die Projekt-Dateien des ersten Zugangs.

Geteilt wird nur dieses Repo. Deshalb gilt:

- **Alles, was eine App braucht, steht im Repo.** Das Gedächtnis ist Abkürzung, nie einzige Quelle (Handbuch A3).
- **Jede Regel des Inhabers für mehr als eine App steht im Handbuch Teil E**, Tabelle „Geltende Entscheidungen“.
- **Was nicht ins öffentliche Repo darf** (Persönliches, Kontodaten, Schlüssel), steht nie hier. Der Inhaber gibt dem
  zweiten Zugang die nötigen Vorgaben über die Projekt-Anweisungen (Abschnitt 6).

## 2 Arbeitsteilung

| | Erster Zugang | Zweiter Zugang |
|---|---|---|
| Kern `Packages/PhotoCore`, `proxy/`, CI | führt und ändert | ändert nichts, meldet Wünsche |
| Handbuch, Messlatte, Schleife, Portfolio, Lehren | schreibt | liest, meldet Befunde |
| Fragebogen und Plan für den Inhaber | führt | liefert Fragen als Datei zu |
| Apps | Pilot-App und laufende Apps | ganze eigene Apps laut `docs/PORTFOLIO.md`, Spalte „Zugang“ |
| Freigabe-Prüfung (Gegenprüfer, zweites Modell) | führt aus, auch für Apps des zweiten Zugangs | bereitet vor |
| Einreichen, Konten, Geld | nur mit Ja des Inhabers | nur mit Ja des Inhabers |

Grund: Eine App gehört immer genau einem Zugang. So gibt es keine zwei Schreiber an derselben Datei, und die Prüfung
bleibt an einer Stelle, damit dieselbe Messlatte gilt.

## 3 Absprache nur über Dateien

Die beiden Zugänge können sich nicht schreiben. Die Absprache läuft über den Ordner `docs/abstimmung/`:

- `docs/abstimmung/an-ersten-zugang.md`: Der zweite Zugang hängt unten an (Datum, App, Art: Befund, Kern-Wunsch, Frage
  an den Inhaber, Fertigmeldung). Der erste Zugang liest die Datei in jeder Schleifen-Runde und schreibt „erledigt“ mit
  Datum und Verweis dahinter.
- `docs/abstimmung/an-zweiten-zugang.md`: umgekehrt. Hier stehen neue Regeln des Inhabers, Kern-Änderungen, die Apps
  betreffen, und Rückgaben aus der Prüfung.
- Einträge werden nur angehängt, nie umgeschrieben. Jeder Eintrag hat eine Zeile „Was sich dadurch ändert“.

Zweige: Der zweite Zugang arbeitet auf eigenen Zweigen und mischt den Kern-Sammelzweig nur ein (nie zurücksetzen, siehe
`docs/SAMMELZWEIG_NEU.md`). In die Dateien des ersten Zugangs schreibt er nur über einen Pull Request, den der erste
Zugang einmischt. Ausnahme: `docs/abstimmung/an-ersten-zugang.md`.

## 4 Lesereihenfolge am ersten Tag

1. `CLAUDE.md`
2. diese Seite
3. `docs/BAUHANDBUCH.md`, zuerst Teil E „Geltende Entscheidungen“, dann Teil C
4. `docs/LEHREN.md`
5. `docs/SCHLEIFE.md`, `docs/MESSLATTE.md`
6. `docs/design/PREMIUM_LEITFADEN.md`, `docs/design/VORBILDER.md`
7. `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md`, `docs/PORTFOLIO.md`
8. die zugeteilte App: `Apps/<Name>/APP.md`, `Apps/<Name>/SOLL.md`, `docs/branche/funktionen/<Name>.md`
9. `docs/RUNDEN.md`, nur die letzten zwei Wochen

## 5 Sicherungen gegen Qualitätsverlust

1. **Probe-Übergabe vor dem Start.** Ein frischer Strang, der nur das Repo kennt, beantwortet die Kontrollfragen aus
   Abschnitt 7. Jede falsche oder fehlende Antwort ist eine Lücke im Handbuch und wird dort geschlossen, nicht im
   Gedächtnis. Erst bei 100 % startet der zweite Zugang.
2. **Erste App als Pilot.** Der zweite Zugang baut zuerst eine einzige App bis „bereit zum Einreichen“. Der erste
   Zugang prüft sie mit derselben Messlatte und demselben Gegenprüfer. Erst wenn sie die Freigaberegel besteht, baut
   der zweite Zugang mehrere Apps nebeneinander.
3. **Eine Messlatte, ein Prüfer.** Punktzahl und Freigabe vergibt nur der unabhängige Gegenprüfer des ersten Zugangs.
   Der zweite Zugang bewertet seine Apps nicht selbst.
4. **Keine eigenen Regeln.** Der zweite Zugang entscheidet nichts, was mehr als seine App betrifft. Er meldet es.
5. **Kein zweiter Modellvergleich.** Die Modellwahl je Aufgabentyp steht im Handbuch und wird übernommen.
6. **Wöchentlicher Abgleich.** Einmal je Woche vergleicht der erste Zugang die Abstimmungs-Dateien, trägt Befunde ins
   Handbuch ein und meldet dem Inhaber im Wochenbericht eine Zeile zur Übergabe (was fehlte, was geschlossen wurde).
7. **Messung.** Verglichen werden je App: Punktzahl des Gegenprüfers, Zahl der Rückgaben aus der Prüfung, Tage bis
   „bereit zum Einreichen“. Liegt der zweite Zugang bei zwei Apps hintereinander schlechter als der Durchschnitt des
   ersten, wird die Ursache gesucht und ins Handbuch geschrieben, bevor er weitere Apps beginnt.

## 6 Projekt-Anweisungen für den zweiten Zugang

Der Inhaber trägt beim Einrichten einen kurzen Text in die Projekt-Anweisungen des zweiten Projekts ein. Der erste
Zugang legt ihm diesen Text fertig vor (nicht im Repo, weil er Persönliches enthalten kann). Er enthält:

- Sprache und Ton gegenüber dem Inhaber, keine Zwischenfragen, Fragen nur über die Abstimmungs-Datei
- die Grenzen: Geld, Verträge und Recht, Geheimnisse, alles im Namen des Inhabers und Einreichen nur mit seinem Ja
- den Verweis auf diese Seite und die Lesereihenfolge
- die zugeteilten Apps

Schlüssel und Passwörter trägt nur der Inhaber selbst ein, nie in einen Chat und nie ins Repo.

## 7 Kontrollfragen für die Probe-Übergabe

Die Antworten müssen sich allein aus dem Repo ergeben. Hinter jeder Frage steht, wo die Antwort stehen muss.

1. Wo dürfen Nutzerdaten gespeichert werden, und was darf zur Auswertung übertragen werden? (`CLAUDE.md`)
2. Was darf eine neue App am Kern ändern? (`CLAUDE.md`)
3. Wie wird der Preis einer App vorausgewählt? (Handbuch Teil E)
4. Wie hoch dürfen die KI-Kosten je zahlendem Kunden sein, und wann wird ein Modell neu getestet? (Handbuch Teil E)
5. Welche Rechtstexte bekommt eine App, und was geschieht mit heiklen Funktionen? (Handbuch Teil E)
6. Was entscheidet ein Strang selbst, was bleibt beim Inhaber? (Handbuch Teil E)
7. Wann darf eine App eingereicht werden? (`docs/MESSLATTE.md`, Freigaberegel)
8. Wer vergibt die Punktzahl? (`docs/SCHLEIFE.md`)
9. Wie unterscheidet sich jede App von den anderen, damit Apple sie nicht als Serie ablehnt? (`docs/VARIANTEN.md`)
10. Wie wird eine Zahl am Ergebnis gezeigt, wenn die Schätzung unsicher ist? (Handbuch Teil D und E)
11. Wie gehen Bildschirmaufnahmen des Inhabers in die Auswertung, und was ist dabei verboten? (Handbuch Teil D)
12. Wie sieht eine Anleitung für den Inhaber aus? (Handbuch Teil E)
13. Was zeigt der Fragebogen dem Inhaber und was nicht? (Handbuch Teil E)
14. Wohin meldet ein Strang einen Befund oder einen teuren Fehler? (Handbuch Teil A)
15. Welche Apps gibt es, und welche ist zurückgestellt? (`docs/PORTFOLIO.md`)

## 8 Offene Punkte

- Probe-Übergabe noch nicht durchgeführt.
- Spalte „Zugang“ in `docs/PORTFOLIO.md` fehlt noch; sie wird angelegt, sobald der Inhaber das zweite Abo beschließt.
- Ob zwei Zugänge am selben Repo ohne Reibung bauen (CI-Minuten, gleichzeitige Pushes), ist noch nicht gemessen.
