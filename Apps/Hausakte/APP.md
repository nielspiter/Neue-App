# Hausakte (Arbeitsname, Projekt-id: scanner)

Scanner für die wichtigen Papiere eines Haushalts: Ausweis, Verträge, Policen, Zeugnisse, Garantien fotografieren, als saubere PDF
ablegen, automatisch in die richtige Mappe sortieren und an Ablaufdaten und Kündigungsfristen erinnern. Dazu die „Notfallmappe“ als
ein PDF für Angehörige. Alles bleibt auf dem Gerät, es gibt kein KI-Auslesen. Alle Papiere lassen sich als ZIP exportieren.
Zweig: `claude/scanner-leitbild` (von `claude/project-thread-hebc7k`). Leitbild CamScanner. Soll: `SOLL.md`. Stand: `UEBERGABE.md`.
Abgrenzung zur Schwester-App Briefklar: Briefklar erklärt eingehende Briefe und schreibt Antworten; Hausakte verwahrt Dokumente auf Dauer.
Begrüßung, Bezahlseite und „Ich“ sind eigene Ansichten (WelcomeView, FullAccessView, MeView), weil die Kern-Fassungen die iPhone-Sprache nutzen
und Foto-Auswertung durch einen KI-Dienst beschreiben. Kauf und Wiederherstellen laufen über `Purchases` des Kerns.

Gestaltung seit 25.12.2026, Entwurf „Klammer“ in der Meister-Fassung: kühler heller Grund, darauf nur die echten Papiere. Das Papier öffnet sich an
der Fundstelle, sie steht vergrößert in der violetten Klammer, das Datum groß und leicht. Violett heißt lesen (Klammer, Scannen in der Leiste), Rot nur Fristen,
Hauptknöpfe sind überall dunkel, auch zum Scannen. Im Dunkelmodus ist der Streifen dunkelviolett mit heller Schrift. Start: Suche, die nächste Frist mit großem Datum und gleich darunter der Zeile aus dem Papier in der Klammer (die Rechnung „15. Mai minus 3 Monate“ steht in „Fristen“), Mappen zweispaltig mit dem Merkmal des neuesten Papiers (Passfoto oder farbiges Firmenzeichen, `PaperFeature`, sonst der Kopf des Papiers) und der nächsten Frist, ohne Frist der Papierzahl. „Fristen“: die nächste
Frist groß mit ihrer Originalzeile in der Klammer, darunter die Zeitliste nach Jahren, je Zeile der Ausschnitt mit der Fundstelle in der Klammer. Die Klammer steht nur um echte Funde; auf dem Sperrbild ist sie geschlossen und damit das Schloss. Nach dem Ablegen zeigt `FiledView`, wann Folenda wirklich erinnert. Bezahlseite: höchstens fünf Papiere als Fächer und was gratis bleibt.
Musterpapiere tragen leichte Scan-Spuren, die Ausweise erfundene Passfotos (BILDNACHWEISE.md). Farben in `Recipe.swift` (`Palette`), Bausteine in `Views/Brand.swift` und `Views/Paper.swift`,
Suche der Fundstelle und Zuschnitt der Vorschau (`PaperHead`) in `Logic/QuoteLocator.swift`.
Funktionen dazu: Namensfrage mit beiden Lesarten, „Als gekündigt markieren“ oder „Als erledigt markieren“ mit Zurückholen, „Papiere fehlen noch“ in der Notfallmappe,
Weiteres Papier direkt in eine Mappe. Beispiel-Akte nur im Testbau (`-seedDemo YES`, Daten wandern mit dem Tag des Geräts, `AppClock.demoShift`), ersetzt bei jedem Start die alte.
Neue Gestaltung zum Testen (1.1.2027, ersetzt den Papierstapel, der am Gerät gegen „Bisher“ verlor): „Akte“ wie bisher, aber ohne Klammerkasten
(die Fundstelle steht nach dem Antippen der Frist auf dem Papier in der Klammer), fehlende Fristen als Zeile direkt unter der großen Frist (`OpenPoint`)
Abgelaufenes steht oben, aber klein (36 statt 60), mit „vor 4 Tagen“ in einer Zeile,
darunter die Frage mit beiden Antworten („Schon verlängert oder gekündigt?“ „Ja, erledigt“ / „Noch nicht“, das zweite öffnet das Papier; `Kind.overdueQuestion`, `overdueAnswer`). Alles Übrige ist höchstens eine Zeile: eine einzelne Frist mit Namen (`NextLine`, `OpenPoint`), mehrere gebündelt („Noch 1 abgelaufen, 5 weitere“, rechts der nächste Tag, führt zu „Fristen“; `OtherDeadlines`). „Erinnerungen einschalten“ steht in dieser Zeile, wenn sie frei ist, sonst als Glocke neben „Importieren“ (`ReminderSwitch.Look`); auf dem iPhone SE bleiben so vier Mappen sichtbar. Neben einem Passfoto endet die Vorschau mit einer ganzen Angabe (`TileFace.blank`); Daten immer mit ausgeschriebenem Monat, und Mappen-Bilder als oberer Ausschnitt der echten ersten Seite, Bögen auf zwei Drittel der Breite herangeholt, damit der Titel lesbar ist (`TileFace.zoom`), Karten ganz, flach ohne Schatten; leere Mappe: ein Zeichen (`Logic/TileFace.swift`). Umschalten unter „Ich“, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`).
Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
Aufbau-Variante (docs/VARIANTEN.md auf cznay1): classic · counter · rows · links · straightToScan · calm · calm · portrait · stepper · filled · block/solid · grouped · serif/semibold.
