# NotaVolta (Arbeitsname Notenpult; Ordner `Notenpult`, Projekt „instrument“)

**Zweck:** Der Übe-Begleiter für die eigenen Noten. Notenblatt fotografieren, Notenpult teilt das Stück in Abschnitte
und schlägt ein langsames Starttempo vor; dann Abschnitt für Abschnitt üben mit Metronom und Tempo-Leiter
(sauber gespielt: +4, zweimal daneben: −4), Stimmgerät, Aufnahme zum Vergleich, Übe-Tagebuch mit Lehrer-Notizen und
Fahrplan bis zum Auftritt.

**Zielgruppe:** Wer schon ein Instrument spielt oder singt und Unterricht, Orchester, Chor oder ein Vorspiel hat,
dazu Wiedereinsteiger. Jedes Instrument. Kein Kurs, keine Liedbibliothek (Abgrenzung zum Leitbild Simply Piano).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Notenpult` / „Notenpult“ (Arbeitsname, Marke noch nicht geprüft) |
| Bundle-ID | `com.nielspiter.notenpult` |
| Proxy-ID | `sheetmusic` (`proxy/src/recipes/sheetmusic.ts`) |
| Abos | `notenpult.premium.yearly` (Vorschlag 29,99 €, nur hier 7 Tage gratis), `notenpult.premium.monthly` (4,99 €); **kein Wochenabo**. Preise sind Annahme (SOLL.md Abschnitt 4, Hürde „Preis festlegen“) |
| Gratis | 1 eigenes Stück (das Beispielstück zählt nicht), 1 Foto-Auswertung, Metronom, Stimmgerät, Tagebuch, Aufnahme (jeweils die letzte hörbar) |
| Plus | beliebig viele Stücke, Fahrplan bis zum Auftritt, Vergleich aller früheren Aufnahmen |
| Leitbild | Simply Piano (`LEITBILD.md`), Soll Fassung 1 (`SOLL.md`) |
| Menü | Pult · Stücke · Werkzeuge · Tagebuch (eigene Leiste `TabLeiste`), Profil oben rechts auf dem Pult, „Neues Stück“ unter Stücke |
| Aufbau | Eigene Seiten für Einstieg (3 Seiten), Menüleiste, Profil und Bezahlseite; vom Kern nur Kamera, Zustimmung, Auswertung, Käufe |
| Aussehen | Nur über `Sources/NotenpultStyle.swift` (`Stil`): Weiß, Text #1F2A3A, Blau #2563EB, Schrift Readex Pro mit großen leichten Ziffern. Eine Treppe heißt überall nur: Das Tempo steigt (`LadderStaff`); der Schlag ist die flache Taktlinie (`BeatLine`). Ein Stück mit Foto als eigenes Notenblatt mit Klammern, die sich mit dem Tempo füllen (`SheetCard`), ohne Foto als Band (`SectionBand`) |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache („Wie das iPhone“ + 8), sofort wirksam |

## Eigener Nutzen (Apple 4.3)
- Arbeitet mit dem Notenblatt, das auf dem Pult liegt (bis 4 Seiten), für jedes Instrument und jede Stimme.
- Band: jeder Abschnitt ein Strich, so breit wie seine Takte, so weit gefüllt wie sein Tempo steht. Tempo-Leiter als Treppe
  aus Notenlinien vom Start- zum Zieltempo.
- Stück auch ohne Foto und ohne Netz (Takte, Taktart, Zieltempo); Abschnitte benennen, teilen, verbinden, verschieben.
- Üben: Die Noten stehen in Reihen von wenigen Takten, die Linien rund 9 Punkte auseinander (`NoteRows.swift`), umgebrochen an Taktstrichen.
  Beim Spielen nur Noten, Tempo, Taktlinie und „Stopp“; danach die Frage „War es sauber?“, zwei Antworten und „Ohne Urteil weiter“.
- Mitlaufen (`SheetStaves.barsToFollow`): Ein Strich liegt unter dem laufenden Takt, und die Reihen rücken weiter, hochkant und quer. Nur, wenn die Auswertung das Stück als
  durchgehend gelesen hat (`bar_flow` = „straight“: keine Wiederholung, Volta, D. C., kein Auftakt, kein Taktwechsel), jeder Takt gefunden ist und kein
  Wiederholungszeichen auf dem Blatt steht. Sonst, auch bei älteren und selbst angelegten Stücken, blättert der Spieler, und die Seite sagt es. Ein Tipp oder Wisch gilt immer; danach
  läuft bis „Stopp“ nichts mehr mit. Jeder Takt ist auf seiner Seite ganz zu sehen (`NotePages`).
- Notenzeilen und Taktstriche liest `PrintMap.swift` auf dem iPhone, auch bei Schatten, Schräglage und Tisch im Bild. Gelingt es nicht sicher,
  steht das ganze Blatt da, ab dem Abschnitt, dazu ein Satz und „Takte markieren“: gerade gedreht und ohne Tisch (`SheetCut`, gemessen am Druck, damit nie
  Noten fehlen) und als Druckseite, wenn beides sicher geht (`PlainSheet`); sonst das Foto bis an die Bildkanten, dunkel gedämpft.
- Querformat (`PracticeLandscape.swift`, `Drehung.swift`): ganze Notenzeilen über die Breite; per Drehen oder Tippen (auch mit Ausrichtungssperre). Auch
  „Ganzes Notenblatt“ dreht; alles andere bleibt hochkant. „Ganz durchspielen“, wenn alles sauber ist: vorher das ganze Blatt auf einen Blick.
- Ganzes Notenblatt beim Üben, zum Vergrößern; die Takte eines Abschnitts lassen sich auf dem Foto einfassen. Seiten lassen sich
  hinzufügen (bis vier), tauschen und entfernen.
- Notenfotos werden auf dem iPhone gerade gerichtet und zugeschnitten (`SheetStraightener`), nur wenn alle vier Blattkanten sicher
  erkannt sind; sonst bleibt das Foto, wie es ist. Das Foto vor dem Richten liegt daneben („Foto zeigen“) und geht mit der Seite.
  Gezeigt wird das Papier in der Farbe der Seite (`SheetPaper.swift`), im dunklen Modus umgekehrt; „Foto zeigen“ tauscht gegen das Foto. Die Klammern werden mit umgerechnet und enden im weißen Zwischenraum.
- Das Tempo kennt seinen Notenwert (`TempoUnit`): 6/8 mit punktierter Viertel = 60 klickt zweimal je Takt. Alte Stücke ohne Angabe
  klicken wie bisher, damit sich kein geübtes Tempo über Nacht ändert.
- Feste Übe-Regel auf dem Gerät (`TempoLadder`), keine KI-Bewertung des Spiels. Die App hört beim Üben nicht mit.
- Fahrplan bis zum Auftritt: offene Abschnitte auf die Tage verteilt, wackelige und schwere zuerst, letzter Tag Durchspielen.
- Stimmgerät mit deutschen Notennamen (H/B), Do-Re-Mi in FR/ES/IT/PT, Bes/B in NL, Kammerton 430–450 Hz.

## Neue Gestaltung des Pults (nur Testversionen)
Voreingestellt ist „Bisher“. Umschalten: Profil, Zeile „Gestaltung zum Testen“ unter „Aussehen“, oder `-lookVariant bold` (`LookVariant.swift`). Vor dem Einreichen
`LookVariant.inThisBuild` auf `false`; in einer Fassung aus dem App Store gilt immer die bisherige.
- Das Stück als Säulen (Runde 21, `PultPlan.swift`, `Views/PultSaeulen.swift`): je Abschnitt eine, so hoch wie sein Tempo, oben die Linie des Zieltempos;
  Zahl, Name und Takte stehen darin (mindestens 13 Punkt). Ein Tipp wählt den Abschnitt, seine Säule ist breiter und trägt die Note; bis zum ersten Tipp steht in
  den anderen „Tippen“. Passen die Namen nicht oder sind es mehr als vier, rollen die Säulen seitlich. Sehr niedrige Tempi: alle auf gleichem Sockel.
- Darunter der Anfang der Noten zur gewählten Säule (`NoteStart`, `PultNoten`), eine Reihe in Lesegröße; ein Tipp beginnt das Üben. Ohne Foto, bei unsicheren
  Zeilen oder wenn der Ausschnitt andere Takte zeigt, entfällt er ganz.
- Überschrift „Läufe: noch 44 Schläge bis zum Zieltempo“ und der Vorlesetext jeder Säule kommen aus `TempoGap`.
- „Alles sauber“: eine Fläche mit dem Tempo, darauf die Note, unten je Abschnitt ein Haken; ein Tipp legt ihn aufs Pult, „Ganz durchspielen“ unter der
  Überschrift führt von dort zum ganzen Stück. „Zieltempo erreicht“ nur, wenn es für alle Abschnitte stimmt (das Ziel kann danach höher gestellt sein).
- Sehr große Schrift: dieselben Säulen liegend, je Abschnitt eine Zeile (`PultBalken`), ohne Notenreihe (sie steht auf der Übe-Seite).
- Leeres Pult (`Views/PultZustaende.swift`): drei Bilder mit je einem Satz, vom Blatt über die Abschnitte zur Treppe; der Knopf bleibt derselbe.
- Nicht mehr auf dem neuen Pult: „1 von 4 Abschnitten sauber“ (unter „Stücke“, vorgelesen beim Titel), der Rat und alle Noten (Übe-Seite: „Tipps“, „Ganzes Notenblatt“), „Foto hinzufügen“ (unter „Stücke“ und im Notenblatt),
  Datum des Auftritts (beim Stück; der Tipp auf „Auftritt in 41 Tagen“ führt hin).
- Ein Stück ohne Abschnitte zeigt weiter die bisherige Seite mit „Abschnitte festlegen“.

In der bisherigen Gestaltung (31.12.2026): Das Band auf dem Pult trägt den ersten Takt je Abschnitt; auf hohen iPhones steht über der Treppe der Rat zum
Abschnitt. In beiden: Ist alles sauber und ein Abschnitt gewählt, führt das Menü mit „Ganz durchspielen“ zurück.

## Datenblatt
- Zur Auswertung (nach Zustimmung, an den KI-Dienst über den Proxy): **die Fotos der Noten**, dazu Instrument und Niveau aus
  Einstieg/Profil, der freiwillige Satz an der Kamera, Sprache, Land und eine zufällige Kennung. Der Proxy speichert nichts, der
  KI-Dienst kann Anfragen kurz vorhalten.
- Hintergrund: nur Metronom und eine gestartete Aufnahme laufen weiter; das Stimmgerät lässt das Mikrofon los (`APPREVIEW.md`).
- Nur auf dem iPhone: Stücke, Übe-Stand, Tagebuch, Lehrer-Notizen (JSON in „Application Support/Notenpult“),
  Aufnahmen (eine laufende Aufnahme wird bei „Fertig“ oder einem Anruf gesichert; Dateien in „Application Support/Notenpult/Takes“), Notenfotos des Stücks (verkleinerte JPEG in
  „Application Support/Notenpult/Pages“, für die Rahmen auf dem Foto und den Ausschnitt beim Üben; werden mit dem Stück gelöscht), Einstellungen. Stimmgerät und Metronom rechnen nur auf
  dem Gerät. Kein Konto, kein Server-Speicher.
- `PrivacyInfo.xcprivacy`: Fotos, Geräte-ID und Andere Nutzerinhalte (der freiwillige Satz; alle App-Funktion, nicht verknüpft; dieselben Angaben gehören in App Store Connect), UserDefaults CA92.1, Datei-Zeitstempel C617.1 (Zwischenspeicher des Kerns). Zwecktexte Kamera und Mikrofon in 8 Sprachen.
- Datenschutz- und Hilfeseite: `docs/notenpult/privacy.html`, `support.html` (Name, Anschrift, E-Mail noch eintragen).

## Startargumente für Bildschirmfotos
`-seedDemo YES` (Etüde in C mit Übe-Stand, Auftritt in 41 Tagen, eine Woche Tagebuch, zwei erzeugte Aufnahmen), dazu
`-shotDemo many|second|clean|six|sixClean|near|long|longSection|own|bare|hand|shadow|blurred|tilted` (anderer Zustand des Beispiels), `-demo leer`, `-startTab pieces|tools|diary`,
`-shotOpen practice|whole|sheet|piece|date|editor|new|profile|add|entry|undo|teacher|tuner|reading|rejected|offline`,
`-shotPractice click1|click2|click3|clickLast|clickLater|silent|stopped|again|againStopped|againClick|again2|clean|target|record|recordStopped|wholeLater|byHand` (Übe-Seite, nur Debug),
`-shotTool tips|takes|tune|note`, `-shotNote YES`, `-shotLandscape YES` (quer), `-shotPlace YES`, `-shotPhoto YES`, `-shotSection YES`, `-shotColumn 4` (Säule auf dem neuen Pult),
`-shotDelete YES`, `-shotBeat 3`, `-shotBeats 6`, `-shotBpm 96`, `-shotHertz 444.6`, `-shotScroll YES`, `-shotHop 3.5` und `-shotShare 0.87` (Note mitten im Sprung), `-app.language fr`.
Liste: `screenshots.txt` (Nummern wie im Entwurf H2).

## Wünsche an den Kern
- Sprache der KI-Auswertung (`AppLanguage.current`): folgt noch der Sprachliste des iPhones. Notenpult setzt bei der Wahl im Profil
  `AppleLanguages` der App; das wirkt erst nach einem Neustart (Hinweis steht im Profil). Kern-Texte (Kamera, Zustimmung) folgen seit
  30.12.2026 sofort (`CoreText.apply`).

## Offene Punkte
- Metronom-Klick, Stimmgerät und Aufnahme nur am echten iPhone prüfbar (Simulator ohne echtes Mikrofon-Signal).
- Beispiel-Antwort `Resources/DemoSheetMusic.json` (Demo-Modus ohne Proxy, Ergebnis-Bildschirmfoto) ist deutsch;
  das Beispielstück auf dem Pult ist in allen 8 Sprachen.
- Name/Marke, Preise, VARIANTEN-Zeile, Abos in App Store Connect (Inhaber, `docs/EINRICHTUNG.md`).
- App-Symbol vorläufig (`icon_motif.py`).
