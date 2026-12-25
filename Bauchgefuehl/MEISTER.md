# Trinota (Bauchgefuehl): Meisterentwurf 25.12.2026

## Leitidee: die Bauchlinie
Eine einzige Linie, der Bauch von der Seite, trägt jede Seite. Nur eine Schwangerschafts-App kann sie haben, und sie wächst jede Woche.
- **Wie weit** die Linie steht, sagt die Woche. Der dünne Strich davor ist Woche 40.
- **Wo etwas liegt**, sagt, ob es passt: im Bauch = Passt, auf der Linie = Je nachdem, draußen = Lieber nicht. Wort und Farbe stehen immer dabei, nie nur die Lage.
- **Was sich bewegt**: Ein Tritt beult die Linie kurz aus, eine Wehe läuft als Welle durch den Bauch.

Verworfen: Blick von oben auf den Bauch mit abgestelltem Teller (`quelle/skizze.mjs`, B). Lustig, sah aber wie irgendein Hügel aus. Nur die Liegefassung der Linie an der Kamera blieb übrig.

## Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | Darf ich das essen? |
| 02 Heute, 08 dunkel | Du bist 23+4, dein Baby ist so schwer wie eine Grapefruit. |
| 03 Fotografieren | Teller ganz ins Bild, dann drücken. |
| 04 Ergebnis | Alles passt, nur beim Ei kommt es auf dich an. |
| 05 Essen | Was in den Bauch darf, liegt drin. |
| 06 Bezahlseite | Jedes Essen prüfen, 7 Tage gratis. |
| 07 Heute, größte Schrift | wie 02 |
| 09 Woche | An der Linie ziehen, die Woche ändert sich. |
| 10 Tritte | Auf den Bauch tippen, wenn es sich bewegt. |
| 11 Werkzeuge | Links der Stand, rechts das Werkzeug. |
| 12 Ich | Dein Termin und deine Angaben. |
| 13 Wehen | Eine Wehe läuft seit 48 Sekunden (gezeichnet für Woche 38). |
| 14, 15 | Heute in Woche 8 und 38: Beleg, dass Linie und Frucht mitwachsen. |

## Farben
Malve `#B23A7A` heißt nur noch „Bauch“, hell und dunkel gleich. Woche-40-Strich `#E3BBD1`, dunkel `#6B3552`. Knöpfe, Schalter, Auswahl: Tinte `#111827`, dunkel `#F3F4F6` mit dunkler Schrift. Grund `#FFFFFF`, dunkel `#0B0B0F`; Flächen `#F6F8FB`. Stufen wie bisher `#1F7A4D`, `#B45F00`, `#B3263F`. Früchte in ihren echten Farben, das nimmt der App das Rosa.

## Maße (393 × 852)
- Schrift SF Pro: Zahl 72 leicht, Titel 35 halbfett (Unterseiten 28 bis 30), Text 16/17, Nebentext 13 bis 15. Rand 20. Knopf 54 bis 56, Pille; Wehenknopf 66.
- Bauchlinie: Formel in `quelle/lib.mjs`, `linie(a, …)`. x als Funktion der Höhe (Rumpf + Brust + Bauchbogen, geglättet), a = (Woche − 4) / 36, begrenzt auf 0 bis 1. In Swift als `Shape` mit `animatableData = a`, rund 115 Stützpunkte. In den Quellen der Wochenseite ergänzen: Die Linie ist ein Schema, kein Maß für den eigenen Bauch.
- Oben ist die Linie höchstens 43 pt breit: Die Uhrzeit (ab 52 pt) steht dadurch immer frei auf Weiß. Auf schmaleren iPhones prüfen.
- Untere Kante des Bauchs gerade, darunter beginnt der ruhige Teil. Frucht mittig im Bauch, Höhe des weitesten Punkts.
- Frucht wächst wie bisher mit der Woche (Woche 8: 62 pt, 23: 150 pt, 38: 212 pt).

## Bewegung
- Start am Tag: Linie wächst in 0,5 s von gestern auf heute (fast unsichtbar), beim Wochenwechsel deutlich, mit neuer Frucht.
- Woche: seitlich ziehen, Linie, Zahl und Frucht folgen dem Finger.
- Ergebnis: Ja lässt den Teller über die Linie in den Bauch gleiten, die Zutat rückt in die Passt-Liste. Nein schiebt ihn nach draußen, Überschrift wird „Lieber nicht“. Das ist der Moment, den man zeigt.
- Tritt: Beule 0,25 s heraus, 0,4 s zurück, leichte Haptik. Wehe: Welle alle 2 s, solange sie läuft.
- „Bewegung reduzieren“: nur Überblendung.

## Änderungen im Code
- `Style.swift`: `Pass.fill` nur noch für den Bauch; neue Farbe für Knöpfe; `PassButtonStyle` als Pille in Tinte. `Recipe.swift`: Akzent des Kerns für Knöpfe = Tinte, `buttonShape` Pille, Grund Weiß.
- Neu `BellyLine.swift` (Shape, Weite je Woche, Lage innen/auf/außen).
- `RootView.swift`: Reiter **Heute · Essen · Werkzeuge · Ich**, Leiste `.classic` mit `hidesScanButtonOn` für alle vier. „Woche“ öffnet man durch Tippen oder Ziehen am Bauch auf Heute. „Essen“ ist neu und vereint Geprüftes Essen (`HistoryView`) und Lebensmittel-Liste. Folge: von Werkzeuge und Ich sind es zwei Tipps zur Kamera, sonst einer.
- `HomeView.swift`: Kopf nach Bild 02. Die zwei zuletzt benutzten Werkzeuge entfallen. Ohne Termin: Linie in Weite 0, ohne Frucht, „Wann ist dein Termin?“. Ab Woche 40 kein Strich mehr.
- `WeekView.swift`: Wochenleiste entfällt, die Linie ist der Regler; VoiceOver als einstellbarer Regler „Woche 23“. Vorsorge-Hinweis der Woche und volle Quelle folgen beim Rollen.
- `FoodResultView.swift`, `CheckDetailContent`: nach Bild 04. Beim Rollen folgen unverändert: Grund und Quelle je Zutat, So sinkt das Risiko, Bitte selbst prüfen, Gut für dich, Koffein, Berichtigen, Melden, `BauchSourceNote`. Mehr als vier passende Zutaten: vier zeigen, dann „und 3 weitere“. „Lieber nicht“: Teller ganz außerhalb, roter Titel. Speisekarte und Etikett: gleiche Lage-Regel, Gerichte als Zeilen.
- `HistoryView.swift`: Bild 05 zeigt höchstens sechs Prüfungen der letzten 7 Tage, „Alle Prüfungen“ führt zur Liste nach Tagen mit Filter. Ohne Foto: Name im weißen Kreis. Mehr als eins auf der Linie oder draußen: untereinander, sonst überspringen und in der Liste zeigen.
- `ToolsView.swift`: Zeilen folgen der Linie, Stand weiß im Bauch. Ohne Abo steht dort „Plus“. Ab Woche 36 bleibt der Wehen-Timer die erste Zeile, der Balken entfällt. In großen Schriften und langen Sprachen normale Liste mit gerader Kante.
- `TimerTools.swift`: Bild 10, 13. Die Meldungen `ctr.early`, `ctr.call`, `ctr.noweek` stehen unverändert ganz oben statt der Zahl; `ctr.rule` und `ctr.forgotten` folgen beim Rollen. Nachtragen und Löschen im Menü oben rechts.
- `ProfileScreen.swift`: Bild 12; Fußtexte zu Termin, Toxoplasmose und Präparaten stehen auf der jeweiligen Unterseite. Abzeichen auf eine Unterseite.
- `ClosingView.swift`: nach Geburt oder Verlust **keine** Bauchlinie, keine Frucht, kein Malve. Weiß und Tinte.
- `UrgentView.swift`: ganz ohne Bild, nur Text und Anruf-Knopf; Inhalt unverändert.
- Einstieg und Bezahlseite: der Kern braucht einen Platz für ein eigenes Kopfbild. Falls es den nicht gibt, eigene Seite in der App.
- `ScreenshotSupport.swift`: „Toast mit Obst und Frischkäse“ liegt heute auf dem Foto mit Spiegelei. Das ist falsch beschriftet, bitte wie Bild 05 ändern. Demo-Prüfung für Bild 04 neu anlegen.

## Fehler aus note.md
- Werkzeuge und Wehen-Timer ohne Seitentitel: Titel steht fest auf der Seite, rechts der Linie (`ToolsView`, `ContractionTimerView`), nicht mehr in der Navigationsleiste.
- „Weiter“ schneidet den Zustimmungstext an: Begrüßung hat nur noch einen kurzen Hinweis; der volle Text `q.welcome.b4` öffnet sich unter „Was übertragen wird“ und steht vollständig auf der Zustimmungsseite vor dem ersten Foto. Knopf fest unten, Text rollt darüber. (`Recipe.questions`, Kern `OnboardingFlow`)
- Bezahlseite am Fuß angeschnitten: passt mit Fußzeile auf 852 pt; kleiner oder größere Schrift: Bauchbild schrumpft zuerst, Preise und Pflichttext rollen, Knopf und Fußzeile bleiben fest. (Kern `PaywallView`)

## Texte, die neu sind (Wortlaut fachlich prüfen)
„Spiegelei: Sind Eiweiß und Dotter fest?“ und „Eier braten, bis …“ sind aus `lex.softegg.d` abgeleitet; die Liste führt weiches Ei als Lieber nicht, festes als Passt. Neuer Eintrag mit Frage nötig (`Lexicon.swift`). „Teller ganz ins Bild“ und die Kurzfassung auf der Bezahlseite sind gekürzt. Die Warntexte bei Tritten und Wehen sind wörtlich übernommen. Gekürzt sind der Datenschutzsatz an der Kamera (`capture.private`, zweiter Satz hinter einem Tipp auf den Text) und der Hinweis der Begrüßung (`q.welcome.b3`: „Keine Medikamente; Gesundheitsfragen an Hebamme oder Ärztin“ muss mit unter „Was übertragen wird“ oder auf die Zustimmungsseite).

## Fotos
Freigestellt mit `quelle/fotos.py`, alle CC0 oder gemeinfrei: Frühstück, Bolognese (eigene App); Falafel-Teller, Kichererbsen-Curry (Gruenteller); Tofu-Pfanne (Ketoblick); Haferbrei (GainPlate). Herkunft in den LIZENZEN.md dieser Apps, beim Übernehmen mitkopieren.
**Es fehlt:** Bolognese oder Tiramisu senkrecht von oben auf rundem Teller, damit auch „Je nachdem“ freigestellt werden kann (jetzt runder Ausschnitt eines Schrägfotos); ein Teller Sushi mit rohem Fisch von oben für „Lieber nicht“. Echte Fotos der Nutzerin sind nie freigestellt: runder Ausschnitt mit 4 pt weißem Rand wie bei der Bolognese.

## Noch schwach
- Nur Grapefruit und Kürbis sind mit Licht und Fruchtfleisch gezeichnet, die Himbeere nutzt die vorhandenen Pfade in echten Farben. Die übrigen Früchte brauchen dieselbe Sorgfalt.
- Bild 09 ist unten textreich, Bild 12 unter dem Kopf eine normale Liste.
- Die Malve-Fläche ist groß. Auf dem Gerät prüfen, ob sie im Dunkeln zu hell leuchtet.
