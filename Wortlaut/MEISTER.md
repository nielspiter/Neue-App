# Fonotinta: Meisterentwurf, Runde 2
Bilder in `bilder/`, Übersicht `tafel.png`, alle Maße in `entwurf.html`, Messung `node pruef.js`. Punkt-Maße für 393 × 852. BAU.md gilt weiter, wo hier nichts anderes steht. Alter Stand und Urteile: `runde1/`.

## Der eine Gedanke
**Aus einem Stück Ton läuft ein Faden zu genau dem Satz, der dort gesagt wurde.** Neu: Die Bilder erzählen eine Geschichte. Der Satz „Machen Sie vorn bitte einen Termin in drei Monaten“ entsteht bei der Aufnahme (03), steht als Aufgabe in der Zusammenfassung (05) und ist das Beispiel der Bezahlseite (07).

| Bild | Satz in drei Sekunden | Große Stelle |
|---|---|---|
| 01 Einstieg | Sie reden, Ihr iPhone schreibt mit. | Satz der Ärztin |
| 02 Gespräche | Das Markierte aus dem letzten Gespräch steht da; unten nehme ich auf. | markierter Satz mit Sprecher |
| 03 Aufnahme | Es läuft, und was gerade gesagt wird, steht schon da. | laufender Satz |
| 04 Abschrift | Diesen Satz höre ich gerade. | gespielter Absatz |
| 05 Zusammenfassung | Das ist zu tun, und dort wurde es gesagt. | offene Aufgabe |
| 06 Ordner | Meine Gespräche nach Thema, jedes mit seinem Muster. | die vier Streifen |
| 07 Bezahlseite | Danach weiß ich, was zu tun ist. | dieselbe Aufgabe wie 05 |
| 08, 09 größte Schrift (AX5) | wie 02, darunter gerollt | markierter Satz |

## Feste Bedeutungen
- Ring mit hellem Rand: diese Stelle gehört zum Satz (überall gleich, 18 breit). Voller Punkt mit Hof: hier wird aufgenommen. Fähnchen: markiert; es schwebt 5 über dem Streifen, mittig über seinem Stück, und berührt den Ring nie.
- Faden: dieser Ton ist dieser Satz. Oben die anderen (Kopiertinte), unten Ich (dunkel), dritte Stimme heller (`voiceThird`), ohne Namen grau.
- **Ein Streifen je Gespräch, überall derselbe:** volle Breite, ein Stück je Absatz, Länge = echte Dauer des Absatzes. Kein „Länge = Dauer des Gesprächs“ mehr; die Minuten stehen als Zahl daneben. In 06 ohne Fähnchen. Ausnahmen: 01 zeigt die ersten 67 Sekunden vergrößert; bei der Aufnahme gilt die Skala 2/5/10/20 Minuten (`RecordingTrack.span`), deshalb liegen die Stücke dort anders.
- Kästchen (rund-eckig, 24): Aufgabe. Kreis mit Haken: gewählter Tarif. Kopiertinte nur für gesprochenes Wort; alles zum Tippen `111827`.

## Maße
- Rand 20. Titel 34/40. Kopfknöpfe 44. Hauptknopf 56. Untere Leiste 170, Fuß beim Abspielen 142.
- Spur 14 (01: 28, 03 und 08: 16), Abstand der Stücke 1,8, Radius 3,5 (01: 6), Mindestbreite 2. Letztes Stück endet genau am Rand.
- Ring: Rand 11 in Grundfarbe, Scheibe 9, Kern 4,7. Faden 3, Bogen 14, waagerecht 16 unter dem Streifen (01: 22, 03: 26). Ende = Unterkante der letzten Textzeile.
- Großer Satz Gantari Regular: 30/39 (01), 27/35 (02, 05, 07), 34/42 (03), 26/34 (04). Sprecherzeile darüber 13.
- 03: von oben Zeit 60, Zustand 15, drei ältere Sätze 19/26, Streifen, darunter der laufende Satz. So berührt der Faden nur diesen Satz, das Loch ist weg, und die Lesefolge stimmt.
- 07: zwei Tarife nebeneinander, Radius 18, gewählt 2 dunkel, sonst 1 `B4B9C3`. Passen die Preise nicht nebeneinander (andere Sprachen, große Schrift), untereinander wie bisher.
- AX5: Titel des Gesprächs 53/58, Satz 53/60, Tag und Sprecher 40/46. „Gespräche“ bleibt 34, Leiste und Leistenwörter wachsen nicht. Satz höchstens 3 Zeilen, dann „…“ an der Wortgrenze. Lange Namen trennen nur an der Wortfuge (Eltern-gespräch). Dauer nur in VoiceOver und im Gespräch.

## Bewegung (bei „Bewegung reduzieren“ sofort im Endzustand)
- 03: Hof atmet mit dem Pegel. Ein fertiger Satz wandert in 0,3 s nach oben über den Streifen und wird klein und grau.
- 04: Ring wandert mit; der neue Absatz wächst in 0,25 s und rückt unter den Faden. Blättert jemand selbst, verschwindet der Faden, alle Absätze sind 17; Abspielen oder Tipp auf den Streifen holt ihn zurück.
- 05: Tipp auf eine Zeit rechts oder auf die Aufgabe springt zur Stelle. Abgehakte Aufgaben rücken ans Ende, die nächste offene bekommt den Faden. Sind alle erledigt: Streifen ohne Faden, nur die Liste.
- 02 nach 04, 04 nach 05: Streifen bleibt an Ort und Stelle.

## Am Code geprüft (`Apps/Wortlaut/Sources`)
| Behauptung im Bild | Fundstelle |
|---|---|
| 3 Gespräche je Woche gratis, Länge unbegrenzt | `Transcript.swift` 211–223 `Allowance` |
| 2 Ordner gratis | `Views/FoldersView.swift` 133 |
| PDF und Untertitel nur mit Plus | `Views/TranscriptView.swift` 762 |
| Zusammenfassung nur mit Plus | `Views/TranscriptView.swift` 774 |
| Apple Intelligence, ab iOS 26, auf dem Gerät | `Summary.swift` 63–70 `isAvailable` |
| Aufgaben zum Abhaken, „Besprochen“, Sprung zur Stelle | `Views/TranscriptView.swift` 516–600, `Summary.swift` 24–34 |
| Erinnerung an Tag 5, Abbuchung nach 7 Tagen | `Views/PlusView.swift` 32–75, `Recipe.swift` 118 |
| Skala der Aufnahme | `Views/RecordingTrack.swift` `span(for:)` |
| Sprecher von Hand, bei der Aufnahme unbekannt | `Models.swift` `Segment.speaker` |

Die Fundstellen in 05 sind nicht gesetzt: `entwurf.html` rechnet sie mit derselben Regel aus wie `SummaryLine.time` (mindestens zwei gemeinsame Wörter ab 4 Buchstaben, eindeutig).

## Was sich im Code ändert
- **Neu `SoundThread`** (aus `RecordingTrack` und `WelcomeView.sampleThread`): Streifen, Ring, Faden, Inhalt als `ViewBuilder`; Höhe des Inhalts messen. Für 01 bis 05 und 07, 08.
- `ConversationBand`: ein Stück je Absatz nach echter Zeit statt 90 Feldern. Bei mehr als 80 Absätzen dürfen nur Nachbarn derselben Stimme verschmelzen; reicht das nicht, bleibt `BandLayout`. `pointer` wird Ring.
- `PillButtonStyle`, `RoundKey(isMain)`, Schalter, Haken, `AppShell`: `P.brick` durch `P.ink`, `P.onBrick` durch `P.paper`. `AppShell`: Kapsel und Rundknopf weg, Knopf „Aufnehmen“ über vier Bereichen.
- `ConversationsView`: neuestes Gespräch mit `SoundThread` an der ersten markierten Stelle, darüber „Name, markiert“. Ohne Markierung: erster Absatz ab 15 Zeichen, nur der Name. Ohne Namen: „Noch ohne Namen“, grau. Ohne Text: Streifen ohne Faden. Zeilen darunter ohne Streifen. Gratis-Zeile bleibt für Leute ohne Plus.
- `RecordView`: ältere Sätze über die Spur (nur ganze Sätze, `ViewThatFits` 3/2/1/0), keine Maske mehr. Zustand und Einverständnis eine Zeile; ohne Bestätigung „Nimmt auf. Sind alle einverstanden?“. Sprache ins „…“-Menü. Laufender Satz höchstens 5 Zeilen, der Anfang wird gekürzt. Nach 10 Minuten springt die Skala auf 20 (0,4 s), kein Höchstwert im Bild.
- `TranscriptView`: Streifen aus `playerCard` unter die Reiter, Fuß nur Bedienung. `summaryText`: erste offene Aufgabe in `SoundThread`, ohne eindeutige Fundstelle ohne Faden und ohne Zeit. Kein Aufgabentext: erster Stichpunkt groß. `playerCard`-Fundstellen (`summaryTimes`) entfallen.
- `FolderRow`: Name und Anzahl, darunter neuestes Gespräch mit Tag und Minuten, darunter sein Streifen. `folders.hint` neu. „Bearbeiten“ und „Ohne Ordner“ ins „…“-Menü, „Neuer Ordner“ als „+“.
- `PlusView`: `TrialBand` entfällt. **Zwei Fassungen, weil nicht jedes iPhone zusammenfassen kann:** `OnDeviceSummary.isAvailable` wahr: wie Bild 07. Sonst Titel „Unbegrenzt mitschreiben“, Beispiel ist der markierte Satz aus 02 mit „Dr. Brandt, markiert“, und unter „Teilen“ steht „Zusammenfassung: mit Apple Intelligence, ab iOS 26“. Erinnerung nur, wenn `Reminders.Promise` es hergibt (`.ifAllowed`: „…, wenn Sie Mitteilungen erlauben“). Monatlich gewählt: `plus.cta`, `plus.fine`.

## Beispieldaten (`DemoData`)
- Heute ist der 17.12.2026 (Donnerstag). Daraus: Montag 14., 10. Dezember, Erinnerung 22., erste Abbuchung 24.
- Arzttermin neu: 8:24 statt 18:42, 33 einzeln geschriebene Absätze, kein Fülltext, keine Unterbrechung im Standardbild. Text, Zeiten und Marken (02:06, 06:06) stehen als `arzt` in `entwurf.html`; so übernehmen. Zusammenfassung: `ZF`, letzter Punkt wie bisher „Anrufen, wenn schwindelig“.
- Übrige Gespräche: Dauer und Tage wie bisher, Streifen aus `talk`.

## Neue Texte (8 Sprachen)
Sie reden. Ihr iPhone schreibt mit. · Alles bleibt auf diesem iPhone. Wer spricht, tragen Sie selbst ein. · markiert · Nimmt auf. Alle sind einverstanden. · Nimmt auf. Sind alle einverstanden? · Pausiert. Alle sind einverstanden. · Oben sprechen die anderen, unten Sie. · Danach wissen, was zu tun ist · aus dem Arzttermin · Mit Apple Intelligence, ab iOS 26 · unbegrenzt statt %d je Woche · unbegrenzt statt %d · auch als PDF und Untertitel · Erinnerung am %@. · Erinnerung am %@, wenn Sie Mitteilungen erlauben.
Titel nie verkleinern, umbrechen lassen (`fixedSize`).

## Gemessen
171 Texte: nichts am Rand abgeschnitten, keine Überlappung, Kontrast überall ab 4,5:1, Tippflächen 44 ohne Überschneidung. Einziger Treffer: Die große Zeit in 03 rückt 3 nach links, damit die runde Null optisch auf der Kante steht. Die Leisten in 08 und 09 schneiden rollenden Inhalt an, das ist Absicht.

## Offen
- Dunkle Fassung und „Wer spricht?“ sind nicht gezeichnet; für „Wer spricht?“ gilt der Abschnitt in `runde1/MEISTER.md` weiter.
- Heute deckelt der Code die Schrift bei AX2 (`pageText()`); für 08 und 09 muss diese Grenze auf der Startseite weg.

## Nachtrag vor dem Bau (25.12.2026)
Alle Punkte „muss vor dem Programmieren“ und „echte Fehler“ sind im HTML behoben und neu gerendert; der Stand davor liegt in `runde2/`. Neu: 07b (iPhone ohne Apple Intelligence) und 10 (erstes Gespräch mit Erklärung des Streifens). Der Schreibpunkt in 03 steht fest am rechten Rand (letzte 5 Minuten), Hellviolett fehlt, Stücke folgen den echten Zeiten der 33 Absätze (504 s), Ordner nach letztem Gespräch, Einstieg sagt, dass man die Namen selbst einträgt. Die Grenze AX2 bleibt im Code: Satz 42, Titel 41 und Knopf 31 sind damit erreicht. Es gilt der Text in den Bildern, nicht der ältere Abschnitt „Neue Texte“.
