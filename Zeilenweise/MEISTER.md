# ManuLinea (Zeilenweise): Meisterentwurf
Leitidee: **Der Brief geht zwischen den Zeilen auf, und in der Öffnung steht, was da steht.** Nur diese App hat Original und Lesung auf der Zeile genau übereinander. Der Schnitt folgt der Tinte: Schleifen und Unterlängen bleiben ganz, darum ist jede Kante anders.
Verworfen (quelle/skizze.png, Aufbau B): senkrechtes Lineal, links Druck, rechts Handschrift. Es verdeckt genau das Original, mit dem man vergleichen will.

## Satz je Seite
| Bild | Satz |
|---|---|
| 01-einstieg | Dieses Gekritzel heißt „Lieber Wilhelm, Mutter will fahren.“ |
| 02-lesen / 09 dunkel / 10 größte Schrift | Hier haben Sie aufgehört. |
| 03-wort | Welches Wort ist das? Das Wort steht groß darüber. |
| 04-ergebnis | Fanny kommt nur mit, wenn Wilhelm kommt; Zeile für Zeile belegt. |
| 05-mappe | Jede Seite erkennt man an ihrer eigenen Handschrift. |
| 06-namen | Jede Angabe steht unter der Stelle, an der sie geschrieben ist. |
| 07-bezahlseite / 11 größte Schrift | 300 Seiten im Monat, so wie diese Zeile. |
| 08-ich | Die gewählte Sprache steht sofort in der Zeile. |
| 12-woerterbuch | Alte Begriffe aus den eigenen Seiten, mit Fundstelle. |

## Maße, Farben, Zeichen
- Rand 20, Titel 32/38 halbfett, Lesung groß 28/35 (Einstieg 34/42), Ergebniszeile 17/24, Nebentext 15/21, Knopf 54, runde Kopfknöpfe 44.
- Papier läuft randvoll (393). Öffnung: groß 132, Ergebnis 38 je Zeile. Papierkante: Schatten 0/0,6/0,6 mit 32 %, dunkel: Papier 84 % hell, kein Schatten.
- Orchidee #A0219B (dunkel #B444AF, Schrift #E08BDC) heißt „tippen“ oder „gewählt“, sonst nichts. Bernstein, gepunktet, heißt „unsicher“, sonst nichts. Papier kommt nur als echtes Dokument vor.
- Schrift im Bild ist Inter, in der App SF Pro (schmaler, die 17er Zeile passt dann bequemer).

## Bewegung
Lesen fertig: Der ganze Brief liegt da, dann rücken die Streifen von oben nach unten auseinander (je 60 ms versetzt, 350 ms), die Lesung erscheint in der Lücke. Tippen auf eine Zeile in „Lesen“ schließt die offene und öffnet diese. „Weiterlesen“ öffnet von der gemerkten Zeile aus alle übrigen. Reduzierte Bewegung: nur Überblenden.

## Bauauftrag gegenüber dem Code
1. **Schnittkante** (neu, neben `Sources/Ink.swift`): Vorlage `quelle/schnitt.py`. Zusammenhängende Tinte der Zeile zuordnen, in deren Mittelband sie steht; Bögen und Punkte zur Zeile darunter; dann der Weg mit den wenigsten falsch getrennten Bildpunkten, höchstens 3 px Höhe je Spalte. Ergebnis je Zeile: Bild mit durchsichtigem Rand, einmal mit Schnittkante, einmal unten 4 px länger (geschlossene Zeilen ohne Naht). Einmal rechnen, speichern. Rückfall, wenn die Zeilenlage unsicher ist: gerader Schnitt mit Überlappung.
2. `Views/ReadingView.swift`, `RulerLine.swift`: Streifen über Lesung statt Wisch-Lineal. Umschalter oben: Abschrift, heutiges Deutsch, Übersetzung. Vorlesen, PDF, Kopieren liegen unter Teilen. „Zeile ändern“ bleibt auf langem Druck.
3. `Views/HomeView.swift`: ganzer Brief, offen an der gemerkten Zeile. Das Lesbarkeits-Lineal und „Zuletzt“ entfallen, die Seiten stehen in der Mappe.
4. `Views/WordDetailView.swift`: Wort groß, höchstens drei Lesarten, eigenes Wort, Vorschau der Zeile.
5. `Views/FolderView.swift`: Liste aus Streifen; Zusammenfassung nach Person über Menü im Kopf, wenn es mehr als eine Person gibt. „Namen und Daten“ als eigene Seite je Dokument oder Person.
6. Bezahlseite: Beispielstreifen statt Symbol und Liste, eine Preisliste für Abo und Paket. Texte kommen aus dem Kern (`PaywallView`, Ausführung `calm`); ohne Kernänderung nur mit eigener Bezahlseite machbar. Bei Wahl „100 Seiten“ heißt der Knopf „100 Seiten kaufen“ und der Kleintext ist `paywall.fine.pack`. Das Datum der ersten Abbuchung wird gerechnet.
7. `Recipe.swift` / Menüleiste: vier Reiter, „Seite fotografieren“ als breiter Knopf auf Lesen und Mappe statt Mittelknopf (Kern `TabShell`, sonst Mittelknopf behalten und den breiten Knopf weglassen).
8. Wörterbuch: „dritthalb“ und „Conclusum“ fehlen in `Resources/glossary.json` (8 Sprachen ergänzen). Kategorien bleiben unter den Funden.

## Fehler aus note.md
- **Lesbare Schreibschrift:** `Resources/demo-feldpost.jpg`, `DemoReading.json`, `DemoTranslations.json`, `beispielseite.py` ersetzen durch den Brief von 1829. Umschrift in `quelle/umschrift-1829.txt`, heutige Schreibweise der Zeilen 1 bis 9 in `quelle/lib.js` (von mir, gegenlesen lassen).
- **Zeile 6 unlesbar gegen unsicher:** kein Balken mehr, der Zustand steht nur noch am Wort. Unlesbar in der Zeile als „[unlesbar]“ schreiben, unten „1 Wort unlesbar“ getrennt von „unsicher“ zählen (`ReadingView.swift`, `PageLogic.swift`).
- **Heirat 1868 und Tod 1917 aus Taufeintrag 1843:** Ursache `Views/RootView.swift` Zeile 224 bis 236, alle drei Ereignisse hängen an einer Seite und haben leeres `quote`. Beispiel-Ereignisse entfernen; nur Angaben zeigen, deren `page`, `line` und `quote` gefüllt sind. `EventRow` nennt Zeile und zeigt den Ausschnitt statt nur `source: document.title`. Test: Jahr oder Name des Ereignisses muss in der genannten Zeile vorkommen.
- **Preise in größter Schrift:** Bild 11, alle drei Preise und der Knopf ohne Rollen; Rechtstext und die drei Verweise folgen darunter beim Rollen.

## Echte Dokumente, Herkunft und Lizenz
Alle aus https://github.com/13fragments/kurrent-pages (Ordner practice, Commit 1755f9f), Einzelangaben in `quelle/quellen.csv`. Die Änderungen dort stehen unter CC BY 4.0 (13fragments).
| Datei | Dokument | Bild | Umschrift |
|---|---|---|---|
| brief-1829.jpg | Fanny Mendelssohn (später Hensel) an Wilhelm Hensel, 1829; Staatsbibliothek zu Berlin, MA Depos. 3,5, Bl. 18r | Public Domain Mark 1.0 | Kuhn, Schmidt-Hensel, doi 10.5281/zenodo.15223355, CC BY 4.0 |
| brief-1864.jpg | Brief an Alfred Escher, Aarau, 6.3.1864; Staatsarchiv Zürich | doi 10.5281/zenodo.835489, CC BY 4.0 | gleiche Quelle |
| P04.jpg | Konzilsprotokoll Greifswald 1794/95; Universitätsarchiv | doi 10.5281/zenodo.215383, CC BY 4.0 | gleiche Quelle |
| P05.jpg | Mitschrift Humboldt-Vorlesung 1827/28; Staatsbibliothek zu Berlin, Ms. germ. qu. 2345 | Public Domain Mark 1.0 | Deutsches Textarchiv, CC BY 4.0 |
- CC BY verlangt Namensnennung und Hinweis „zugeschnitten“: Seite „Bildnachweise“ unter Ich, Rechtliches. Lizenz vor Einreichung an der Originalquelle nachsehen, hier war nur die Angabe des Repos erreichbar.
- Der Brief von 1829 trägt selbst kein Datum, das Jahr kommt aus dem Katalog. In der App gehört 1829 deshalb zum Beispiel, nicht zu „Namen und Daten“.
- „Heister“ ist laut Edition gesichert; „Geister“ und „Meister“ sind ausgedachte Lesarten für das Beispiel.
- Schriften geprüft, nicht verwendet: GL-GermanCursive (freie Nutzung) und Suetterlin HJZ (Freeware, keine Änderung erlaubt). Echte Briefe sind überzeugender.

## Noch schwach
- „Conclusum“, „dritthalb“ und die Beispiele der Mappe sind Archivgut, keine Familienpost. Gebraucht wird ein echtes Familienstück mit Freigabe: Feldpostkarte oder Brief um 1916 in Kurrent, eine Seite, ab 2400 px Breite, gerade von oben, mit geprüfter Umschrift.
- Der Brief von 1829 hat nur 1429 px Breite; im Wort-Bild ist er leicht weich.
- Sehr enge oder schiefe Zeilen trennt der Schnitt nicht immer sauber: Die letzten Zeilen des Briefs von 1829 und die F-Schleife in Zeile 6 brauchten Handarbeit (`fix` in `schnitt.py`). Vor dem Bau an zehn Seiten messen.
