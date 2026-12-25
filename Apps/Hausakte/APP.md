# Hausakte (Arbeitsname, Projekt-id: scanner)

Scanner für die wichtigen Papiere eines Haushalts: Ausweis, Verträge, Policen, Zeugnisse, Garantien fotografieren, als saubere PDF
ablegen, automatisch in die richtige Mappe sortieren und an Ablaufdaten und Kündigungsfristen erinnern. Dazu die „Notfallmappe“ als
ein PDF für Angehörige. Alles bleibt auf dem Gerät, es gibt kein KI-Auslesen. Alle Papiere lassen sich als ZIP exportieren.
Zweig: `claude/scanner-leitbild` (von `claude/project-thread-hebc7k`). Leitbild CamScanner. Soll: `SOLL.md`. Stand: `UEBERGABE.md`.
Abgrenzung zur Schwester-App Briefklar: Briefklar erklärt eingehende Briefe und schreibt Antworten; Hausakte verwahrt Dokumente auf Dauer.
Begrüßung, Bezahlseite und „Ich“ sind eigene Ansichten (WelcomeView, FullAccessView, MeView), weil die Kern-Fassungen die iPhone-Sprache nutzen
und Foto-Auswertung durch einen KI-Dienst beschreiben. Kauf und Wiederherstellen laufen über `Purchases` des Kerns.

Gestaltung seit 25.12.2026, Entwurf „Klammer“: kühler heller Grund, darauf nur die echten Papiere. Das Papier öffnet sich an der Fundstelle, sie steht
vergrößert in der violetten Klammer, darunter das Datum groß mit Rechenweg („3 Monate vor dem 31.03.2028“). Violett heißt lesen (Klammer, Scannen), Rot
nur Fristen, der Hauptknopf ist dunkel. Was in einer Mappe fehlt, ist ein leerer Platz. Farben in `Recipe.swift` (`Palette`), Bausteine in
`Views/Brand.swift` und `Views/Paper.swift`, Suche der Fundstelle in `Logic/QuoteLocator.swift`.
Funktionen dazu: Namensfrage mit beiden Lesarten, „Als gekündigt markieren“ oder „Als erledigt markieren“ mit Zurückholen, „Papiere fehlen noch“ in der Notfallmappe,
Weiteres Papier direkt in eine Mappe. Beispiel-Akte nur im Testbau (`-seedDemo YES`, Datum fest 11.01.2027), ersetzt bei jedem Start die alte.
Aufbau-Variante (docs/VARIANTEN.md auf cznay1): classic · counter · rows · links · straightToScan · calm · calm · portrait · stepper · filled · block/solid · grouped · serif/semibold.
