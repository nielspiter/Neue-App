# Urteil Wandklar, Runde 1 (Claude statt Astra)

Stand 29.11.2026, 20:40 UTC. Geurteilt hat Claude Fable 5.2 nach dem Muster A bis G aus `qa/gegenlesen.py`. Anlass: Entscheidung des
Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“. Kosten: keine. Wandklar ist der Champion der Familie 4 (Schaden und Rat).

**Vorbehalt (vom Prüfer-Strang):** Ein Urteil desselben Modells ist kein zweites unabhängiges Paar Augen. Vor einer Freigabe braucht die App
ein Urteil eines anderen Modells. Das kostet Geld und ist Sache des Inhabers.

Grundlage: Sammelzweig `7484769a`, `Apps/Wandklar/SOLL.md` (Gegenprüfung dort veraltet: 50,9 Punkte, damals ohne Bildschirmfotos),
Vorlagen-Blatt in `docs/branche/funktionen/Wandklar.md`, sechs der zwölf Bildschirmfotos. Es gibt keinen Lauf mit echten Fotos gegen die KI.

## A. Urteil in drei Sätzen

Gegen die Schimmel-Erkenner im Store (Mold Finder AI und seine Kopien) ist Wandklar schon jetzt die bessere App: Stellen je Raum, Fotoverlauf
mit Fläche, Nachkontrollen, Lüftungsplan, Mängelanzeige. Funktionen: ja, knapp. Bedienung: fast. Aussehen: fast, mit eigenem ruhigem Stil
(Grün, Serifenschrift). Nicht beurteilbar ist das Herzstück: Der Befund ist auf dem Foto ein Platzhalter, und kein Lauf belegt, was die KI
an echten Wänden erkennt.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **nicht beurteilbar** (kein Lauf, Befund-Foto ist ein Platzhalter). Die Anlage ist gut:
   „Schimmel wahrscheinlich“, „Das könnte es auch sein“, keine Schimmelart, keine Prozentzahl.
2. Schneller und einfacher, Drumherum: **2.** Das Drumherum ist der Kern der App und trägt: fällige Nachkontrollen auf dem Start, Verlauf,
   Lüften, PDF. Für eine Stelle, die man über Wochen beobachtet, ist ein Chat deutlich umständlicher.
3. Beste Vorlage: **2.** 75 % Abdeckung, und die Vorlagen sind schwach. Es fehlen Messgerät fotografieren und die Rückfrage zum Befund.
4. Schmal, aber Spitzenklasse: **2–3.** Im schmalen Feld vorn, sobald der Befund belegt ist.
5. Aussehen: **2–3.** Hochwertig und eigenständig. Abzüge: abgeschnittene Titel, Platzhalter-Bilder, die Dringlichkeits-Leiste sieht aus wie
   ein Schalter.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** „2 Nachkontrollen heute fällig“ mit Foto-Knopf je Stelle ist genau richtig.

## C. Bildschirm für Bildschirm

- `Wandklar-3-start.jpg`: stark. Mängel: Titel brechen ab („Silikonfuge an der D…“, „Außenwan…“). Vorschlag: zweizeilig, Raum klein darüber,
  Stelle groß darunter. Die drei Kacheln oben (Offen, Wird besser, Erledigt) sind Zahlen ohne Handlung und nehmen den besten Platz.
  Vorschlag: kleiner als eine Zeile unter die Überschrift, die fälligen Fotos direkt darunter, Lüften danach.
- `Wandklar-2-befund.jpg`: Statt eines Wandfotos steht eine grüne Fläche mit Kreis. Der wichtigste Bildschirm ist damit nicht beurteilbar.
  Vorschlag: lizenzfreies echtes Foto einer Schimmelecke für die Beispieldaten. Text und Aufbau sind gut. „Gut erkennbar“ und „Schimmel
  wahrscheinlich“ als zwei gleich aussehende Pillen sind schwer zu unterscheiden (das eine ist die Bildgüte, das andere das Ergebnis).
  Vorschlag: Ergebnis groß in die Überschrift („Wahrscheinlich Schimmel“), Bildgüte klein darunter.
- `Wandklar-4-stellen.jpg`: klar. „Erst ein Foto“ ist als Stand unverständlich. Vorschlag: „Noch kein Vergleich“.
- `Wandklar-5-verlauf.jpg`: Fotoverlauf mit Fläche ist das beste Element der App. Drei Fragen: (1) Die Leiste „Beobachten / Bald handeln /
  Jetzt handeln“ sieht tippbar aus; ist sie ein Stand, dann als eine farbige Zeile zeigen. (2) „Bald handeln“ und daneben „Wird kleiner“
  widersprechen sich für den Leser; ein Satz muss beides verbinden („Wird kleiner, bleib bei den Schritten“). (3) „900 cm²“ wirkt genau.
  Woher stammt die Zahl? Wenn geschätzt, dann „etwa 900 cm²“ und Herkunft („aus dem Foto geschätzt“ oder „selbst gemessen“) je Foto
  (Messlatte Nr. 37). Beispieldaten: letzte Fotos im Wochenabstand, „Nächstes Foto am 29. Nov.“ einen Tag nach dem letzten passt nicht.
- `Wandklar-6-lueften.jpg`: ordentlich, aber starr: fünf feste Uhrzeiten. Die bessere Idee der Vorlage („Bringt Lüften jetzt etwas?“ aus
  Innen- und Außenwerten) steht unter dem sichtbaren Bereich. Vorschlag: diese Frage nach oben, der Plan darunter.
- `Wandklar-8-bezahlseite.jpg`: ruhig und ehrlich. „Alles andere bleibt auch ohne Abo frei“ ist gut.

## D. Vergleich mit den Vorlage-Apps

Fehlt: Messgerät fotografieren statt abtippen, Außenwerte automatisch (Wetter für den Ort wäre eine neue Datenübertragung und bräuchte ein
neues Datenblatt, also vorerst nicht), Rückfrage zum Befund. Unnötig übernommen: nichts. Besser: keine Schimmelart und keine Prozentzahl aus
dem Foto, Ursache mit festen Fragen, feste Grenze zum Fachbetrieb, Mängelanzeige für den Vermieter, Nachkontrollen frei.

## E. Die zehn wichtigsten Änderungen

1. **Echtes Beispielfoto im Befund** und in den Stellen, kein Platzhalter. Ohne das ist die App weder zu beurteilen noch im Store zu zeigen.
2. **Herkunft der Fläche** je Foto („etwa“, geschätzt oder selbst gemessen), und „wird kleiner“ nur, wenn zwei Werte gleicher Herkunft
   verglichen werden. Sonst „nicht vergleichbar“. Mit Test.
3. **Dringlichkeit als eine Zeile** mit Begründung, nicht als Dreier-Leiste. Widerspruch zu „Wird kleiner“ in einem Satz auflösen.
4. **Start straffen**: fällige Fotos direkt unter die Überschrift, Zähler klein, Titel zweizeilig.
5. **„Bringt Lüften jetzt etwas?“** als erste Karte im Reiter Lüften.
6. **Befund-Kopf**: Ergebnis in die Überschrift, Bildgüte klein.
7. **Bildschirmfotos ergänzen**: Ursachen-Fragen, Schritte mit Schutz, Mängelanzeige als PDF, Vergleich zweier Fotos nebeneinander. Diese vier
   Funktionen tragen den Wert und sind auf keinem Foto.
8. **Vergleichsansicht**: altes und neues Foto nebeneinander mit Schieber, beim Aufnehmen das letzte Foto halb durchscheinend als Hilfe
   (Familien-Baustein, Wunsch an den Kern, falls nicht vorhanden).
9. **Messgerät fotografieren** (eigenes kleines Rezept, liest zwei Zahlen), sobald wieder KI-Läufe möglich sind.
10. **Texte**: „Erst ein Foto“ wird „Noch kein Vergleich“; Beispieldaten in sich stimmig.

## F. Nur am echten Gerät oder mit KI-Lauf zu beurteilen

Was die KI an echten Wänden erkennt (Schimmel gegen Schmutz, Schatten, Stockflecken) und ob sie harmlose Flecken nicht dramatisiert und
ernste nicht verharmlost. Das ist der Sperrpunkt dieser App und braucht einen kleinen Satz echter Fotos, sobald Guthaben da ist. Dazu:
Mitteilungen zum Lüften, PDF-Versand, Aufnahme-Hilfe im dunklen Eck.

## G. Wo ich dem Prüfer widerspreche

Die geprüfte Zahl (50,9) stammt aus einer Zeit ohne Bildschirmfotos und mit Wochenabo und ist überholt. Ich schätze den Stand auf 75 bis 80
und bitte den Prüfer um eine neue Prüfung nach Fassung 3.2. Für den Inhaber offen: Schimmel ist ein Problem auf Zeit; ob ein Abo oder ein
Einmalkauf je Fall besser passt, gehört zur offenen Frage „Einzelkauf“.
