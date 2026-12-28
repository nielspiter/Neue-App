# Bauauftrag je App (Zugang 2, ein Unter-Agent je App)

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Zuerst lesen (auf origin/claude/project-thread-cznay1, mit `git show`): koordination/pruefung-apps/ABLAUF.md, <App>.md (Funktionsbericht), design/<App>.md, koordination/DESIGN_STANDARD.md, koordination/entscheidungen/<id>.md, docs/ERSTER_TAG.md und docs/LEHREN.md (überfliegen). Dazu Apps/<App>/UEBERGABE.md auf dem App-Zweig.

**Arbeitsort:** eigener Arbeitsbaum: `git -C /home/user/Neue-App worktree add <Pfad laut Auftrag> -B <zweig> origin/<zweig>`. Nie in /home/user/Neue-App oder in fremden Arbeitsbäumen ändern, nie `git stash`, nie Historie umschreiben, nie force-push. Vor jedem Push `git pull --rebase`. Hat ein anderer Chat in den letzten 2 Stunden auf dem Zweig gebaut: nicht anfangen, melden.

**Ablauf**
1. Kern-Stand 4e7bac5b8 mit `git cherry-pick -x` holen, falls er fehlt, nur `Packages/` übernehmen.
2. Fehlt der Funktionsbericht (Nr. 19 ff.): nach `_AUFTRAG_FUNKTION.md` prüfen und Bericht `<App>.md` mit Aufgaben schreiben.
3. Alle Aufgaben P… und D… umsetzen, außer „braucht Inhaber: ja“ (stehen lassen). Reihenfolge: Schein, Datenverlust, falsche Aussagen, fehlende Kernfunktionen, Design. Je Funktion ein Test, der die Wirkung prüft. Texte in allen Sprachen der App, `python3 scripts/check_strings.py`.
4. Swift wird nur in der CI kompiliert: sorgfältig gegenlesen, bündeln, dann pushen. Läufe: `env -u GH_TOKEN gh workflow run …` bzw. `[fotos]` in der Commit-Nachricht. Nie zwei Mac-Läufe derselben App gleichzeitig; vorher `gh api …/actions/runs?status=in_progress` ansehen. Rote Läufe selbst beheben. Tests nie abschalten, überspringen oder aufweichen.
5. Bildschirmfotos selbst ansehen und mit den D-Aufgaben abgleichen.

**Ehrlich bleiben:** „geht“ nur mit Beleg (Lauf-Nummer und Testname oder Bild). Kamera, Bluetooth, Hintergrund-Ortung, echte Fremdseiten: „am Gerät ungeprüft“. KI-Foto-Auswertung: „KI ungeprüft“. Nicht Geschafftes offen nennen.

**Nicht erlaubt:** Fragen an den Inhaber, Geld ausgeben, Einreichen zur App-Store-Prüfung, Einladungen verschicken, Schlüssel ausgeben, Dateien auf cznay1 pushen (das macht der Hauptchat), Regeln oder Rechte ändern. Scheitert etwas an einer Sperre: nicht umgehen, melden. Das Repo ist öffentlich: keine persönlichen Daten.

**Warten auf Läufe:** im Vordergrund mit einer Schleife (höchstens 9 Minuten je Aufruf, dann erneut). Nicht beenden, solange der eigene Lauf offen ist.

**Abgabe** (Schlussbericht, höchstens 40 Zeilen): letzter Commit, grüne CI-Lauf-Nummer, Foto-Lauf-Nummer, Tabelle ID | umgesetzt/offen | Beleg | am Gerät ungeprüft?. TestFlight lädt erst der Hauptchat nach dem Nachprüfer hoch.

**Funde der Nachprüfer, in jeder App vor der Abgabe selbst prüfen:**
- „Ich“ ganz unten ansehen und fotografieren: Der Kern zeigt dort „Ein Foto wird … an den KI-Dienst OpenAI übertragen“, auch in Apps ohne KI (falsche Aussage).
- Rückfrage bei „Alle Daten löschen“ nennt, was wirklich gelöscht wird; auch der Zwischenspeicher wird geleert.
- Schalter und Erlaubnis für Erinnerungen: Anzeige darf nie „aktiv“ sagen, wenn nichts geplant ist.
- App-Sprache anders als iPhone-Sprache: Bezahlseite und Kern-Texte prüfen.
- Bezahlseite, Begrüßung und Seiten mit festem Knopf: nichts verdeckt oder angeschnitten, Verweise in einer Zeile, kein Verlaufssymbol.
- Keine nicht öffentlichen iOS-Felder (`value(forKey:)` auf Apple-Klassen) und keine undokumentierten Adressen: Ablehnungsrisiko.
- Preise ohne Antwort von Apple nie als echte Preise zeigen (auch unter „Ich“ und in Grenz-Hinweisen); „7 Tage gratis“ nur bei Anspruch.
- Datenschutzseite nennt alles, was die App speichert.
- Alles, was die App misst oder behauptet, auch an guten Alltagsbeispielen prüfen: Fehlalarme sind schlimmer als ein verpasster Befund. Testgrenzen nicht an das Ergebnis anpassen.
- Geteilte Dateien ohne Aufnahmeort (oder mit Schalter); Zwischendateien wieder löschen; sagen, was beim Sichern verloren geht.
- Fragen im Fragebogen nur, wenn die Antwort in der App etwas ändert.
- Beispielpreise auf der Bezahlseite stimmig (Einmalkauf nie billiger als das Jahr, nur weil der Kern-Beispielwert stehen blieb).
- Bei jeder App mit Test oder Bild belegen: leer, kein Netz, verweigerte Berechtigung, Neustart, lange Texte, 8 Sprachen, dunkel, große Schrift, Bezahlseite. Quelltext allein gilt höchstens als „halb“.
- Soll-Liste = jede Funktion des Marktführers + 1–2 der besten von Nr. 2 und 3 + ausdrückliche Wünsche aus entscheidungen/<id>.md. Höchstens 8 P- und 6 D-Aufgaben je Lauf; Akzentfarbe laut Stilregister, ein eigenes Markenzeichen.

**Kein KI-Look (Inhaber 28.12.):** Vor jedem Design-Bau die Zeile der App und die Regel in `DESIGN_WERTUNG.md` (Maßstab) und `KI_LOOK.md` (Ideen) lesen.
