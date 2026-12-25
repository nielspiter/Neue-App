# Klarilo (Nachgefragt): Meisterentwurf „Die Schnur“
Bilder `bilder/01…13`, `tafel.png`, neu rechnen und messen: `node quelle/shot.js`. Inter steht für SF Pro. Gezeichnet ist die Werkseinstellung „Groß“ (`xxxLarge`), 07, 12 und 13 „Am größten“ (`accessibility3`).

## Leitidee
Nur diese App macht aus etwas Unklarem klare Schritte und sagt, ob ein Haken daran ist. Der Gegenstand ist eine Kordel: **verschlungen = Frage, gerade = Antwort, Haken = Betrug.** Auf der Hauptseite bildet sie ein großes Fragezeichen, sein Punkt ist der Sprech-Knopf.
Verworfen: Lesebrille, deren Gläser die Knöpfe sind, und Lupe über der Nachricht (`quelle/skizze1.js`, Bild 3 und 4). Klischee über Ältere, trägt weder Liste noch Bezahlseite, Lupe gehört zu anderen Apps.

## Satz und große Stelle je Seite
| Bild | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Klarilo entwirrt Ihre Frage. | Knoten, der gerade wird |
| 02, 08 Fragen | Tippen und fragen. | Fragezeichen mit Sprech-Knopf |
| 03 Sprechen | Klarilo versteht mich, „Fertig“ schickt ab. | die eigenen Worte |
| 04 Vorsicht | Betrug, nicht klicken. | Haken, an dem die SMS hängt |
| 05 Meine Zettel | Alles hängt an einer Schnur. | Schnur mit Perlen und rotem Haken |
| 06 Bezahlseite | 40 Fragen am Tag statt 3. | 40 gezählte Perlen, 3 davon hell |
| 07 größte Schrift | wie 02 | Sprech-Knopf |
| 09 Betrug? | Nachricht zeigen, Klarilo sucht den Haken. | leerer Haken |
| 10 Antwort | Schritt 2 wird gerade vorgelesen. | gerade Schnur mit vier Schritten |
| 11 Profil | So groß ist die Schrift. | Schnur, die dicker wird |
| 12, 13 | wie 04 und 09, größte Schrift | „Vorsicht“ / Hauptknopf |

## Zeichen und Farben
- Grüne Perle = eine Frage (Liste, Bezahlseite; der Sprech-Knopf ist die größte). Auf dem Schriftregler ist sie der Griff, einzige Ausnahme. Weißer Kreis mit Zahl = Schritt, gefüllt = wird vorgelesen.
- Roter Haken = Urteil „Vorsicht“ und der Bereich „Betrug?“. **Rot heißt nur Gefahr**: „Fertig“ wird grün (heute rot), „Löschen“ im Zettel schwarz mit Rückfrage.
- „Unklar“ (nicht gezeichnet): kein Haken, die Kordel in Bernstein mit dem Knoten aus 01 über der Karte, in der Liste bernsteinfarbene Perle. „Wohl harmlos“ (nicht gezeichnet): gerade grüne Kordel läuft an der Karte vorbei. Das Wort steht immer dabei, der Satz „Ganz sicher ist das nie“ bleibt.
- Kordel (Kante / Fläche / Licht / Rille): grün 0A5C3D 0E7C53 3FA47C 075033; dunkel 1F7A56 5CCB98 A5EBCB 2C8F68; rot 8F1529 C5233B EE6E80 7C1022; rot dunkel B23A4C FF7A8A FFC0C8 C24C5D; Bernstein 744400 B26D08 E3A94C 6A3E00; grau B9C0CB D9DEE6 F3F5F8 A9B1BD. Notfallzeile FCEBEE / A8182F, dunkel 3A1219 / FFA3AE. Sonst `Look` wie bisher.

## Maße (pt)
- Rand 20. Titel 38/44, Text 23/30, Kleingedrucktes mindestens 18/25, Leiste 17 (größte Schrift 20). Hauptknopf 64, Notfallzeile mindestens 64, Kopfknöpfe 48 hoch.
- **Kordel:** Kante in voller Breite w, Fläche 0,86 w, Rillen im Abstand 0,62 w, Linie 0,1 w, daneben Lichtlinie 0,09 w. Kreuzungen abwechselnd drüber und drunter, Spalt 0,15 w je Seite in Grundfarbe. Ende umwickelt.
- w: 01 17, 02 19, 07 16, 03 10, Listen und Schritte 9, Bezahlseite 6, Angelschnur 9.
- **Fragezeichen:** Punkte in `quelle/lib.js` → `fragezeichen`, Maßstab 1,02. Sprech-Knopf 164, Mitte y 540; die Schlinge verschwindet 4 hinter dem Knopf. Größte Schrift: Maßstab 0,72, Knopf 190.
- **Haken:** Pfad in `haken`, Maßstab 1,1 (04), 1,06 (09), 0,38 mit weißem Hof (05). Karte hängt an einem Loch 15 unter ihrer Oberkante: Haken vor der Karte bis zum Loch, dahinter danach.
- Perle Radius 13 (06, Abstand 33 × 39), 12 (05). Schnur der Liste bei x 42, Text ab 80.

## Regeln
- **Notfallzeile „Schon geklickt oder bezahlt?“** liegt fest unten (`safeAreaInset`), nie im rollenden Inhalt: auf „Betrug?“ über der Leiste, im Ergebnis bei „Vorsicht“ und „Unklar“ am unteren Rand. Große Schrift: zweizeilig, wächst in der Höhe, wird nie gekürzt oder verkleinert.
- 04: Auf der Karte steht der Text der Nachricht, höchstens zwei Zeilen, Antippen zeigt alles. Gab es nur ein Foto oder einen Anruf, steht dort der Titel aus der Antwort und „Dieses Foto …“ oder „Dieser Anruf hat einen Haken“. Darunter rollen: alle Gründe, „Was Sie jetzt tun“, Schicken an Anna, einfacher, ausführlicher, melden, löschen.
- 05: „Alle / Prüfungen“ erscheint beim Antippen der Suche. Titel kommen von der KI, zwei Zeilen sind normal.
- 06: Preise, Gratis-Tage und Datum aus StoreKit, sonst nichts. Bei Monatlich wechseln Satz und Knopf. Ist kein Gratis-Test möglich, entfallen „7 Tage gratis“ und das Datum. Erinnerungssatz nur, wenn der Kern ihn erlaubt. Bei größerer Schrift rollt die Seite, der Knopf bleibt fest.
- 10: Die Frage steht unter den Schritten, der ganze KI-Hinweis `note.mayErr` ebenfalls; die kurze Fassung bleibt sichtbar. Bei Gesundheit, Geld und Recht steht „Fragen Sie: …“ vor den Schritten. Notfall- und Krisenkasten bleiben ganz oben, ohne Schnur und ohne Haken.
- 02: „Seltsame Nachricht? Hier prüfen“ entfällt, der Reiter heißt dafür „Betrug?“. Nach dem Tipp auf Foto oder Schreiben wird das Fragezeichen auf Maßstab 0,4 klein, damit Feld und „Frage stellen“ über die Tastatur passen.
- 11: darunter alle Blöcke des Kerns wie bisher (Datenschutz, Kündigen, Hinweis zum Löschen der App, Daten löschen). Name der Schriftstufe für VoiceOver.
- VoiceOver überspringt Schnur, Perlen und Haken.

## Bewegung
01: Der Knoten zieht sich in 1,2 s gerade, einmal. 02→03: Das Fragezeichen streckt sich zur Linie, Schlingen wachsen mit der Lautstärke. 03→10: Die Linie dreht sich senkrecht, die Schritte erscheinen von oben, je 0,12 s. Warten: eine Schlinge läuft die Schnur entlang, darunter „Der Zettel wird geschrieben …“. 04: Haken zieht die Karte 12 pt hoch, dann steht „Vorsicht“, einmal Warn-Haptik. „Bewegung reduzieren“: nur einblenden.

## Änderungen im Code
| Datei | Änderung |
|---|---|
| neu `Views/Cord.swift` | `Cord` (Canvas, Punkte → Kordel mit Kreuzungen), `QuestionMark`, `Hook`, `Bead`, `HookedCard`. Kreuzungen einmal rechnen und merken |
| `Style.swift` | Farben oben, `small` nie unter 18, `foldFill`, `noteEdge`, `fold` entfallen |
| `Views/AskView.swift` | Fragezeichen, Sprech-Knopf, `scamRow` weg, eigener Zustand 03 ohne Leiste |
| `Views/ScamView.swift` | Haken neben dem Titel, `after.row` aus `advice` in `safeAreaInset`, „Zuletzt geprüft“ rollt darunter |
| `Views/NoteScreen.swift` | `HookedCard`, Schritte an der Schnur, Notfallzeile fest unten, Vorlesen bei Fragen fest unten |
| `Views/NotesView.swift` | Liste an der Schnur, Suche mit Filter erst bei Benutzung |
| `Views/Parts.swift` | `PaperNote`, `FoldedNoteMark`, `FoldCorner` entfallen |
| `Views/ProfileView.swift` | Schriftregler, übrige Einstellungen als Zeilen |
| `Views/RootView.swift` | Reiter „Betrug?“, Zeichen Fragezeichen, Haken, Schnur; Seitentitel statt App-Name im Kopf |
| `Recipe.swift` und Kern | Einstieg 01; `bars` durch Perlen als `paywallHero` ersetzen. **Kern-Wunsch:** `calmFact` und Fußzeile von `.footnote` auf mindestens 18 pt, je App einstellbar |
| `texte/texte.py` | neue Texte in 8 Sprachen |

„Hat einen Haken“ und „entwirrt“ sind deutsche Bilder. Andere Sprachen brauchen eigene Sätze; der Angelhaken versteht sich dort über Phishing.

## Fehler aus note.md
- Notfallzeile angeschnitten: feste Zeile, `ScamView.swift` und `NoteScreen.swift`, Bilder 04, 09, 12, 13.
- Kleingedrucktes der Bezahlseite zu klein: 18 bis 19 pt in voller Textfarbe, `PaywallView.swift` im Kern, Bild 06.
- Kein eigenes Element: Schnur, Perle und Haken auf jeder Seite.

## Fotos
Keine Seite zeigt ein Foto: Die App speichert gezeigte Fotos nicht. Für das Blatt nach „Foto“ (nicht gezeichnet) wird ein echtes Foto gebraucht: Fernseher im Wohnzimmer mit „Kein Signal“, leicht schräg von Hand aufgenommen, Fernbedienung im Vordergrund.

## Noch schwach
Größte Schrift auf 13 trägt die Idee nur mit kleinem Haken. Die Bezahlseite ist voll. Unklar, Wohl harmlos und die Hilfe-Seite nach einem Klick sind beschrieben, nicht gezeichnet.
