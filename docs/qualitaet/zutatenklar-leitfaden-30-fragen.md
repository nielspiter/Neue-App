# Zutatenklar: die 30 Fragen des Leitfadens am Code-Stand

Stand 4.12.2026, Zweig `claude/project-thread-0mjr95`. Fragen aus `docs/design/PREMIUM_LEITFADEN.md` (Fassung 2,
Abschnitt 8). Das ist eine Selbstauskunft am Code, kein Urteil: Für die Freigabe zählt nur das Urteil des Prüfers an
Bildern. Swift wurde hier nicht übersetzt, es gibt keinen Mac. Bilder dieser App zu den Fragen gibt es nicht
(`docs/qualitaet/Zutatenklar/` enthält nur `kennzahlen.md`, 1 von 18 Kennzahlen gemessen). Darum steht „Ja“ nur mit
Code-Beleg, und was ein Bild oder ein Gerät braucht, steht als „Ja, Bild fehlt“ oder „Offen“.

Die Fragen sind für Fotos von Tellern und Gebrauchtware geschrieben. Für Zutatenklar sind sie so gelesen: „Eintrag“ =
eine geprüfte Packung (`Check`), „gezählter Wert“ = die Stufe je Ernährungsweise und die Zahl der gelesenen Zutaten,
„Tag, Woche, Widget“ = Start, Regal, Einkaufsliste, Export und Teilen-Karte (ein Widget gibt es nicht), „Diagramm“
gibt es in der App nicht.


**Nachtrag 4.12. (Commit nach dieser Fassung):** App-eigene Änderungen 1 (strenge Gestaltung, gefüllte Karten, Radius 16,
Systemschrift), 4 (nur eine Haupttaste im Ergebnis), 5 (Kontrast Stufenfarben, Bernstein, Taste im Dunkeln), 7 (Teilen-Karte
neu bei Korrektur), 8 (Entwurf im Eintippen-Blatt bleibt) und 9 (Doppeltipp-Schutz) sind umgesetzt, aber noch ohne Bild und
ohne Messung. Die Tabellen unten zeigen den Stand davor.

## Kurzfassung

1. **10 von 30 mit Ja, 14 mit Nein, 6 offen.** Bestanden ist der Leitfaden mit 30 Ja; unter 26 gilt er als nicht
   erfüllt. Zutatenklar liegt heute klar darunter.
2. Von den 10 Ja haben 5 noch kein Bild (1, 3, 4, 9, 18). Sie gelten erst, wenn der Bau grün ist und Bilder es zeigen.
   Die 5 anderen (11, 12, 13, 20, 28) sind am Code belegt; die 20 gilt nur, weil die App kein Diagramm hat.
3. **Sperrpunkte (4, 6, 7, 8, 29):** 4 Ja, Bild fehlt; 6 offen (nur am Gerät, mit einem bekannten Risiko im
   Eintippen-Weg); **7 Nein** (die Teilen-Karte zeigt nach einer Korrektur den alten Stand); **8 Nein** (eine halb
   getippte Zutatenliste geht beim Wegwischen des Blattes verloren; der Foto-Weg ist am Code in Ordnung); 29 offen
   (nur am Gerät mit echten Store-Preisen).
4. Der Hauptgrund für die vielen Nein ist ein Schalter: Die App nutzt noch die alte Gestaltung des Kerns
   (`Recipe.swift:19`, kein `system = .premium`), mit Schatten auf Karten, Systemschrift-Rollen ungenutzt, Serifenschrift
   und gemischten Maßen. Ein Teil von Nein 14, 16, 17 hängt an dieser einen Stelle (Abschnitt „Änderungen“, Nr. 1).
5. **Was die App selbst erledigen kann:** Mit den Änderungen unten wechseln 13 Fragen von Nein auf Ja (2, 5, 7, 8, 10,
   14, 15, 16, 17, 19, 23, 25, 27; die 25 und die 27 brauchen dazu Bilder und eine Messung). Das ergäbe 23 Ja. Die 24
   (Bewegung reduzieren) liegt zum großen Teil im Kern. Selbst wenn alle 6 offenen Fragen mit Ja ausgehen, sind es
   29 von 30, solange die 24 nicht im Kern erledigt ist.
6. Was seit dem Wiederwert-Stand anders ist: Der Kern hat inzwischen „Bewegung reduzieren“ im Analyse-Ablauf
   (`ScanFlow.swift:400`, `:419`) und Startschalter für Fehlerseite und „ohne Netz“ (`QA.swift:66`). Die App nutzt beides
   noch nicht (`screenshots.txt` hat keine Zeilen dafür).

Lesart der Spalte „Stand“: **Ja** und **Nein** gelten für den Code. „Bild fehlt“ heißt: Der Code spricht dafür, der
Beleg entsteht erst mit Bau und Bildern. **Offen** heißt: ohne Bau oder Gerät nicht zu beantworten. Zeilennummern gelten
für diesen Zweig. Pfade ohne Ordner liegen in `Apps/Zutatenklar/Sources/` oder, mit „Kern“, in
`Packages/PhotoCore/Sources/PhotoCore/`.

## Teil 1: Was in der App selbst entschieden wird (App-eigen)

### Kernablauf

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Beantwortet der Startbildschirm seine Frage ohne Scrollen? | Ja, Bild fehlt | Der Start zeigt oben die Profilkarte und gleich darunter „Zutaten prüfen“ mit Prüfen-Taste und Eintippen-Weg (`Views/HomeView.swift:28`–`:31`, `:79`–`:94`). Bildschirmfoto `3-pruefen` ist in `screenshots.txt` vorgesehen, das Bild gibt es nicht. Ob alles ohne Scrollen auf ein kleines iPhone passt, zeigt erst das Bild. |
| 2 | Kernhandlung von jedem Hauptbildschirm einen Tipp entfernt und die einzige farbige Taste dort? | Nein | Ein Tipp: ja, auf Start ist es die Prüfen-Taste, auf Lexikon und Profil die Kamera-Taste der Menüleiste (`Views/RootView.swift:39`, nur Start und Regal blenden sie aus), auf dem Regal ein Kamera-Symbol oben links (`Views/ShelfView.swift:45`). Aber nicht die einzige farbige Taste: Auf dem Start steht unter der Prüfen-Taste die zweite, ebenfalls in Akzentfarbe getönte Taste „Zutaten eintippen“ (`HomeView.swift:86`, `:94`), im leeren Start kommt eine dritte im Fahrplan dazu (`HomeView.swift:156`). Im Ergebnis stehen sogar zwei volle Haupttasten gleichzeitig (`Views/ResultViews.swift:37` und `:253`/`:259`), das widerspricht auch B-3. |
| 3 | Vom Foto bis zum gespeicherten Eintrag höchstens drei Handlungen? | Ja, Bild fehlt | Prüfen-Taste (`HomeView.swift:83`), Auslöser (Kern `Capture/CaptureView.swift:288`), Pfeil „Jetzt auswerten“ (Kern `CaptureView.swift:328`). Der Eintrag legt sich beim Erscheinen des Ergebnisses selbst an (`ResultViews.swift:63`, `:66`–`:72`), „Ins Regal“ ist nur das Merken. Beim ersten Mal kommt die Zustimmung dazu (Kern `ScanFlow.swift:335`), ohne Test und Abo die Bezahlseite. |
| 4 | Kann man vor dem Speichern den gezählten Wert nennen? **Sperrpunkt** | Ja, Bild fehlt | Es gibt keinen Zwischenschritt „Speichern“: Ergebnis und Eintrag erscheinen im selben Moment, mit Stufe je Ernährungsweise (`ResultViews.swift:158`) und der Zahl der gelesenen Zutaten (`:236`). Gezählt wird nur, was brauchbar gelesen ist und kein Beispiel ist (`countsAsScan: { $0.cleaned.isUsable }` in `RootView.swift:76`, `ResultViews.swift:75`). Grenze: Die Zahl der Tages-Prüfungen sieht man erst ab der 4. (`CheckGate.swift:21`, `HomeView.swift:98`). |
| 5 | Erscheint nach dem Speichern genau dieser Eintrag an seinem Ort, mit „Rückgängig“? | Nein | Der Eintrag erscheint sofort im Regal und im Start unter „Zuletzt“ (`@Query` in `HomeView.swift:9`, `ShelfView.swift:9`). „Rückgängig“ gibt es nicht: Das Ergebnis hat nur „Schließen“ und „Ins Regal“ (`ResultViews.swift:47`–`:60`), löschen geht nur per Wischen im Regal (`ShelfView.swift:98`–`:102`). |
| 6 | Erzeugt ein Doppeltipp genau einen Eintrag, und ist er nach Neustart genau einmal da? **Sperrpunkt** | Offen | Foto-Weg: je Ergebnis höchstens ein Eintrag (`guard check == nil`, `ResultViews.swift:67`), gespeichert mit `context.save()` (`:71`). Risiko im Eintippen-Weg: „Prüfen“ ruft `onCheck` und dann `dismiss()` ohne Sperre (`Views/Sheets.swift:371`), `onCheck` legt je Aufruf einen Eintrag an (`HomeView.swift:48`–`:52`). Ein zweiter Tipp, bevor das Blatt zu ist, kann zwei Einträge ergeben. Nach dem Bau am Gerät prüfen: Doppeltipp, App beenden, Regal zählen. |
| 7 | Wirken Korrektur und Löschen in Tag, Woche und Widget gleich? **Sperrpunkt** | Nein | Es gibt eine Quelle (`Check`, `Models.swift:233`). Start, Regal, Einkaufsliste, Export und Detail rechnen daraus bei jedem Zeichnen neu (`Rules.results`, `ResultViews.swift:147`), eine Korrektur („Ich weiß mehr“) wirkt sofort überall, getestet in `Tests/ZutatenklarTests.swift:103`, `:123`. **Aber:** Die Teilen-Karte wird nur neu gezeichnet, wenn sich das Profil ändert (`.task(id: "\(dietsRaw)\|\(strictRaw)")`, `ResultViews.swift:120`). Nach einer Korrektur oder einer Textberichtigung zeigt das geteilte Bild den alten Stand, das geteilte Textformat dagegen den neuen. Ein Widget gibt es nicht. |
| 8 | Bleibt bei Netzfehler, Abbruch und Hintergrund der Entwurf erhalten? **Sperrpunkt** | Nein | Foto-Weg, am Code in Ordnung: Die Fehlerseite des Kerns behält das Foto und bietet „Noch einmal“ (Kern `ScanFlow.swift:611`–`:645`), ein Wechsel in den Hintergrund während der Auswertung wird wiederholt (Kern `ScanFlow.swift:532`, `:715`). Ein fertiges Ergebnis ist schon gespeichert (`ResultViews.swift:66`). **Nein im Eintippen-Weg:** Name und Liste liegen nur in `@State` (`Views/Sheets.swift:351`–`:352`); Wegwischen des Blattes verwirft sie ohne Rückfrage. Ebenso geht ein halb getippter Text im „Text berichtigen“-Blatt verloren (`Sheets.swift:77`). |
| 9 | Bleibt bei verweigerter Kamera ein anderer Weg erreichbar? | Ja, Bild fehlt | Der Kern zeigt den Hinweis mit Weg in die Einstellungen (`CaptureView.swift:148`–`:153`) und eine Mediathek-Auswahl (`CaptureView.swift:280`). Der eigene Weg der App („Zutaten eintippen“) ist dort **nicht** angeboten, weil `scanConfig()` keinen `alternateEntry` setzt (`Recipe.swift:83`–`:96`; der Kern würde ihn im verweigerten Zustand und unter dem Auslöser zeigen, `CaptureView.swift:158`, `:327`). Vom Start aus ist er erreichbar (`HomeView.swift:87`). Ein Bild des verweigerten Zustands fehlt. |
| 10 | Lässt sich ein früherer Eintrag mit einem Tipp übernehmen und anpassen? | Nein | Wird dasselbe Produkt wieder geprüft, erkennt die App es am Namen (`ResultViews.swift:79`–`:87`) und zeigt nur „Schon geprüft am …, Stufe“ (`:227`–`:233`). Die damals eingetragenen Herstellerantworten (`overrides`) gehen nicht mit; man trägt sie neu ein. Ein Tipp „wie beim letzten Mal“ fehlt. |
| 11 | Nennt jede „noch nicht“-Stelle den Grund und den nächsten Schritt? | Ja | Tagesgrenze: Grund und zwei freie Wege (`Views/Sheets.swift:327`–`:342`, Texte `cap.body`). Liste nicht ganz gelesen: „Der Rest der Liste fehlt. Noch ein Foto?“ mit Taste (`ResultViews.swift:247`–`:256`). Leeres Regal: Satz und Taste (`ShelfView.swift:32`). Kein Foto-Treffer: Satz und „Neu fotografieren“ (`ResultViews.swift:27`). Rest: „Prüfen“ im Eintippen-Blatt ist ohne Hinweis grau, solange die Liste leer ist (`Sheets.swift:372`); „Nachfragen“ fehlt im Beispiel ohne Hinweis (`ResultViews.swift:173`). |
| 12 | Bleibt Fehlendes „nicht erfasst“ und eine einzelne Messung ein Punkt ohne Trend? | Ja | Fehlendes wird nie zu „passt“: unvollständig gelesene Liste ist eigener Zustand „nicht vollständig gelesen“ (`Rules.swift:251`, `:295`), unbekannte Zutat ist „fraglich“ (`Rules.swift:154`), abgelaufene Tabelle gibt keine Entwarnung (`Rules.swift:256`). Getestet: `Tests/ZutatenklarTests.swift:145`, `:178`. Eine Trendlinie gibt es nicht. |
| 13 | Zählt nichts Geplantes oder Vorgeschlagenes ohne Bestätigung? | Ja | Vermutungen der KI sind als „vermutet“ gekennzeichnet und von Tabelle und Packung getrennt (`Rules.swift:25`–`:33` Basis `ai`, `listLabel` in `Rules.swift:87`; Test `ZutatenklarTests.swift:206`). Eigene Angaben („Ich weiß mehr“) zählen erst, wenn man speichert (`ResultViews.swift:189`–`:196`). Die Einkaufsliste ändert keine Stufe und keine Zählung (`ShelfView.swift:214`). |

### System

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 14 | Höchstens eine vollflächige Akzent-Taste je Ansicht, kein Verlauf, kein Leuchten? | Nein | Verlauf: erledigt, `buttonFill: .solid` (`Recipe.swift:28`). Leuchten: Die Menüleiste (klassisch) legt der Kamera-Taste einen farbigen Schatten unter (Kern `Shell/TabShell.swift:331`; entfällt erst mit `theme.system == .premium`, `Design/Premium.swift:111`). Mehr als eine Akzent-Taste: zwei Haupttasten im Ergebnis (`ResultViews.swift:37` und `:253`/`:259`), Prüfen-Taste plus getönte Zweittaste und im leeren Start eine dritte (`HomeView.swift:86`, `:94`, `:156`). |
| 15 | Alle Texte in den vier Rollen, Einheit an jeder Zahl? | Nein | Alle App-Texte laufen über `theme.font(...)` und `theme.heading(...)`: 91 Stellen (Result 35, Sheets 16, Home 15, Lexikon 9, Plan 7, Components 5, Regal 4). Das sind die Systemgrößen 11 bis 28 in Serifenschrift (`Recipe.swift:23`, `fontDesign: .serif`), nicht die vier Rollen aus `Design/Premium.swift:51`–`:86`. Großbuchstaben als Schmuck: `ResultViews.swift:340`. Einheit: an Zahlen steht ein Wort („Zutaten“, `result.count`); die Kacheln im Regal tragen nur ein Wort ohne Zeitraum (`ShelfView.swift:73`–`:75`). |
| 16 | Titel, Karten und Listen an einer gemeinsamen Kante mit den Abständen 16, 8, 12, 24? | Nein | Außenrand 20 (`HomeView.swift:39`, `ResultViews.swift:184`, `Views/PlanView.swift:52`, `Sheets.swift:164`), Kartenpolster 18, 16 und 14 (`HomeView.swift:103`, `:71`, `ResultViews.swift:163`), Abstände zwischen Karten 20 und 18 (`HomeView.swift:28`, `ResultViews.swift:156`). Die gemeinsame Kante fehlt. |
| 17 | Höchstens drei Eckenradien und keine Schatten auf Listen? | Nein | Schatten: Die App wählt `surface: .elevated` (`Recipe.swift:26`), damit tragen alle Karten einen Schatten (Kern `Design/Components.swift:41`–`:45`); `APP.md` nennt „Karten mit Schatten“ ausdrücklich als Aufbau. Radien: 7 (`Views/LexiconViews.swift:92`), 10 (`Views/Components.swift:128`, `HomeView.swift:118`), 12 (`Sheets.swift:86`), 14 (`Recipe.swift:24`), 16 (klassische Tasten, Kern `Design/Theme.swift:113`), 20 plus Schatten (`Views/RootView.swift:61`–`:62`, nur Bildschirmfoto der Teilen-Karte). |
| 18 | Sind Zustände im Graustufenbild unterscheidbar? | Ja, Bild fehlt | Jede Stufe trägt Wort und Symbol, Farbe ist nie das einzige Zeichen: `VerdictMark`, `StatusMark`, `DietDot` (`Views/Components.swift:16`, `:41`, `:57`), Symbole je Stufe (`Rules.swift:18`–`:24`, `:58`–`:65`), Produktbild mit Zeichen (`Components.swift:109`). Ein Graustufenbild wurde nicht erzeugt. |
| 19 | Erkennt man dasselbe Produkt von Ergebnis zu Liste am gleichen Bildausschnitt? | Nein | Das Ergebnis zeigt das Foto der Packung gar nicht: `CheckResultContent` hat keinen Bildbaustein (`ResultViews.swift:126`–`:240`); nur Liste, Regal und Karte nutzen das quadratische Vorschaubild (`Components.swift:109`–`:128`). Der Signatur-Moment aus `SOLL.md` (M5: Foto mit markierten Zutaten) ist nicht gebaut. |
| 20 | Trägt jedes Diagramm Messgröße und Zeitraum am Wert, mit sichtbaren Lücken? | Ja (trifft nicht zu) | Die App hat kein Diagramm und keine Kurve; die drei Kacheln im Regal sind Zahlen (`ShelfView.swift:73`–`:75`). Die Frage ist leer erfüllt; sie lebt auf, sobald es ein Diagramm gibt. |

### Feinschliff

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 21 | Druckreaktion am ältesten iPhone höchstens 0,1 Sekunde? | Offen | Nur am Gerät mit Zeitlupe messbar. Die Tasten des Kerns reagieren sofort auf Druck (`Design/Components.swift:58`–`:88`); ob 0,1 Sekunde gehalten wird, zeigt kein Code. |
| 22 | Bleibt das Foto bei langer Auswertung stehen, ohne dass etwas springt? | Offen | Der Analyse-Moment gehört dem Kern; die App wählt die Liste zum Abhaken (`Recipe.swift:38`, `discovery: .checklist`), die das Foto zeigt (Kern `Capture/DiscoveryView.swift:191`). Beleg nur mit Bildfolge bei verzögerter Antwort. |
| 23 | Genau ein Signatur-Moment, auch im Fehlerfall? | Nein | Die App hat keine eigene Bewegung (nur das Aufklappen in `PlanView.swift:90`). Der geplante Moment („Foto mit markierten Zutaten, klein im Regal wieder“, `SOLL.md` M5, Zeile 179) ist nicht gebaut; dazu fehlt auch das Foto im Ergebnis (Frage 19). |
| 24 | Entfallen bei „Bewegung reduzieren“ alle räumlichen Übergänge? | Nein (zum großen Teil Kern) | Im Analyse-Ablauf: Ja (Kern `ScanFlow.swift:400`, `:419`). Nicht gefragt wird die Einstellung in der Menüleiste (Kern `Shell/TabShell.swift:228`, Feder beim Wechsel), bei der Abzeichen-Feier (Kern `Gamification/Gamification.swift:139`–`:142`) und im Aufklappen „Genauer“ der App (`PlanView.swift:90`). |
| 25 | Sind leer, Laden, Fehler und ohne Netz je Kernansicht gestaltet und belegt? | Nein | Gestaltet: leeres Regal (`ShelfView.swift:32`), leerer Start (`HomeView.swift:33`–`:34`), leere Liste (`ShelfView.swift:229`), leeres Lexikon (`LexiconViews.swift:60`), kein Treffer (`ResultViews.swift:27`), Tagesgrenze (`Sheets.swift:327`), Fehler und „ohne Netz“ im Kern (`ScanFlow.swift:611`–`:645`, mit eigenem Symbol für „ohne Netz“). **Belegt:** nein. `screenshots.txt` hat keine einzige Zeile für diese Zustände, obwohl die Schalter da sind: `-shotStage 2` ohne `-seedDemo` (leer), `-shotError YES` und `-shotOffline YES` (Kern `Config/QA.swift:66`), `-shotDailyCap YES` (`CheckGate.swift:25`, in `RootView.swift:49` eingebaut). Für das Eintippen-Blatt fehlt ein Schalter. Laden: nur der Kern (`ResultViews.swift:43`). |
| 26 | Größte Schrift lesbar und erreichbar, Kernablauf mit VoiceOver bedienbar? | Offen | Alle Texte laufen über Systemstufen, wachsen also mit (`theme.font`). Risiko: Die E-Nummer-Marke im Lexikon hat feste Größe 54 × 30 (`LexiconViews.swift:90`) und kann bei größter Schrift abschneiden. VoiceOver: Zeilen sind zusammengefasst (`ShelfView.swift:142`, `Components.swift:32`), Zutaten-Chips tragen Beschriftung (`ResultViews.swift:295`); mit VoiceOver bedient hat den Ablauf niemand. Bilder mit großer Schrift gibt es nicht. |
| 27 | Kontrast mindestens 4,5:1 hell und dunkel, Tippflächen 44 × 44? | Nein | **Kontrast, nachgerechnet am Code:** „fraglich“ in Bernstein `(0.80, 0.55, 0.07)` als Schrift auf Weiß etwa 2,9:1 (`Views/Components.swift:9`), genutzt in `VerdictMark`, `StatusMark`, `DietDot`, `ReadabilityPill`; „Passt“-Grün etwa 4,6:1 auf Weiß, auf der getönten Marke darunter (`Components.swift:8`). Dunkle Ansicht: Tintenblau wird zu `#7E9ECF` (`Recipe.swift:15`) mit weißer Schrift auf der Taste (`onAccent: .white`, `Recipe.swift:22`), etwa 2,7:1. Bernstein als Textfarbe: `HomeView.swift:198`. **Tippflächen:** Textknöpfe in der Zutatenkarte „Mehr wissen / Lexikon / Nachfragen“ (`ResultViews.swift:419`–`:421`), Zutaten-Chips mit 5 Polster (`:284`–`:293`), „Fehler melden“ (`:316`), „Los“ im Lexikon-Feld (`HomeView.swift:119`), „Genauer“ (`PlanView.swift:90`) haben keine 44 Höhe. Gemessen wurde nie (`kennzahlen.md`, Kontrast „noch nicht gemessen“). |
| 28 | Ist beim ersten Start ein Ergebnis ohne vollständigen Plan möglich, und kommt die Kamera-Frage erst beim Auslöser? | Ja | Fragebogen mit nur zwei echten Fragen (Ernährungsweise, Strenge, `Recipe.swift:121`–`:132`), dann die Seite „Prüfprofil“ mit „Los“ und direkt in die App, ohne Bezahlseite (`ZutatenklarApp.swift:17`–`:29`, `PlanView.swift:54`–`:60`). Die Kamera-Frage kommt erst, wenn die Kamera geöffnet wird (Kern `Capture/Camera.swift:83`), nicht beim Start. Grenze: Das ist beim Öffnen der Kamera, nicht erst beim Auslöser. |

### Zahlungsseite und Store

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 29 | Zeigt die Bezahlseite Preis, Zeitraum, erste Abbuchung und was ohne Abo bleibt, deckungsgleich mit dem Systemdialog? **Sperrpunkt** | Offen | Die Seite gehört dem Kern und liest Preis und Testzeit aus dem Apple-Angebot, nennt den Abbuchungstag und „jederzeit kündbar“ (Kern `Paywall/PaywallView.swift:284`–`:293`, `:630`–`:636`). Die App liefert: Überschrift, „7 Tage gratis, bis zu 5 am Tag“ und was frei bleibt (`Recipe.swift:73`–`:81`). Deckungsgleich mit dem Systemdialog nur am Gerät mit echten Store-Preisen prüfbar; ohne geladene Preise zeigt die Seite die Beispielpreise 19,99 und 2,99 (`Recipe.swift:60`–`:61`), die dann vom Store abweichen können. |
| 30 | Zeigen die ersten drei Store-Bilder den echten Kernablauf mit den Worten der App? | Offen | `STORE.md` Zeile 133 nennt die Reihenfolge aus `screenshots.txt`; „Bildüberschriften folgen nach der Design-Runde“ (Zeile 140). Es gibt noch keine Bilder. |

## Teil 2: Was nur im Kern liegt

Keine Frage hängt allein am Kern, aber bei einigen liegt ein Rest dort (Wünsche unten).

| Nr. | Rest im Kern | Beleg |
| --- | --- | --- |
| 14 | Kamera-Taste der Menüleiste mit farbigem Schatten, solange die App nicht `system = .premium` setzt | `Shell/TabShell.swift:285`, `:331` |
| 15 | Bausteine des Kerns (`SectionHeader`, `Chip`, `InfoPill`, `EmptyStateView`, Fahrplan) nutzen die Rollen erst mit `.premium`; Serifenschrift ist mit den Rollen nicht vereinbar | `Design/Premium.swift:95`–`:108`, `Components/Roadmap.swift:126`–`:152` |
| 22 | Analyse-Moment, ob etwas springt | `Capture/DiscoveryView.swift` |
| 24 | Menüleiste (Feder beim Wechsel), Abzeichen-Feier fragen „Bewegung reduzieren“ nicht ab | `Shell/TabShell.swift:228`, `Gamification/Gamification.swift:139`–`:142` |
| 29 | Bezahlseite und Systemdialog | `Paywall/PaywallView.swift` |

## Zählung

| | Anzahl | Fragen |
| --- | --- | --- |
| Ja | 10 | 11, 12, 13, 20 (trifft nicht zu), 28; mit Bild fehlt: 1, 3, 4, 9, 18 |
| Nein | 14 | 2, 5, 7, 8, 10, 14, 15, 16, 17, 19, 23, 24, 25, 27 |
| Offen bis Bau oder Gerät | 6 | 6, 21, 22, 26, 29, 30 |

Sperrpunkte: 4 Ja, Bild fehlt · 6 offen · 7 Nein · 8 Nein · 29 offen.

## App-eigene Änderungen, nach Wirkung sortiert

Alle klein bis mittel, alle nur in `Apps/Zutatenklar`. Nichts davon ist umgesetzt; Swift wurde nicht übersetzt. Die
Reihenfolge richtet sich nach der Zahl der Fragen, die danach von Nein auf Ja wechseln können. Wichtig vor Nr. 1: Die
Aufbau-Variante der App (`layout` in `Recipe.swift:31`–`:41`, Regel „eigene Variante je App“) bleibt unverändert; es
ändert sich nur das System der Gestaltung.

| Rang | Datei, Zeile | Was genau | Fragen | Aufwand |
| --- | --- | --- | --- | --- |
| 1 | `Sources/Recipe.swift:19`–`:42` | `static let theme` als Block bauen und danach `system = .premium` setzen (`var t = Theme(...); t.system = .premium; return t`, siehe `Theme.premium` im Kern `Design/Theme.swift:185`–`:200`, `system` ist öffentlich). Dazu `:26` `surface: .filled` statt `.elevated` und `:24` `cornerRadius: 16`. Folge: kein Schatten auf Karten, kein farbiger Schatten an der Kamera-Taste, Zweittasten neutral, Tasten mit Radius 12 und 50 Höhe, Außenrand-Polster 16 in `Card`. `APP.md` („Karten mit Schatten“) nachziehen. | 14, 16, 17 (mit Nr. 3) | klein |
| 2 | `Sources/Views/*.swift` (91 Stellen) | Jedes `theme.font(.caption/.footnote/.subheadline/.headline, …)` durch `.textRole(.note / .body / .bodyStrong)` ersetzen, Titel durch `.textRole(.title)`, den Preis-/Zahlenwert durch `.figure`; `Text(...uppercased())` in `ResultViews.swift:340` ohne `uppercased()`; Serifenschrift in `Recipe.swift:23` entfällt mit den Rollen (Systemschrift laut Leitfaden). | 15 | mittel (mechanisch) |
| 3 | `Views/HomeView.swift:28`, `:39`, `:103`; `Views/ResultViews.swift:156`, `:163`, `:184`; `Views/PlanView.swift:52`; `Views/Sheets.swift:164` | Außenrand und Kartenpolster einheitlich 16 (statt 20, 18, 14), Abstände zwischen Karten 8 oder 24, Listenzeile 12. Radien auf 16 / 12 / 8: `Components.swift:128` 10 auf 8, `HomeView.swift:118` 10 auf 12, `Sheets.swift:86` bleibt 12, `LexiconViews.swift:92` 7 auf 8, `RootView.swift:61` 20 auf 16 und `:62` Schatten entfernen. | 16, 17 | klein |
| 4 | `Views/ResultViews.swift:37` und `:253`/`:259` | Im Ergebnis nur eine Haupttaste: die untere Taste „Nächstes Produkt“ auf `.secondary` stellen, sobald `nextStep` seine Haupttaste zeigt (Liste unvollständig oder offene Hersteller-Frage). Im Start die Taste „Zutaten eintippen“ (`HomeView.swift:94`) bleibt mit Nr. 1 neutral, im leeren Start die Fahrplan-Taste (`HomeView.swift:156`) entfernen (die Prüfen-Taste steht direkt darüber). | 2, 14 | klein |
| 5 | `Views/Components.swift:8`–`:10`; `Recipe.swift:13`–`:22`; `HomeView.swift:198`; `Components.swift:86` | Kontrast: Textfarben der Stufen abdunkeln, zum Beispiel „fraglich“ auf etwa `(0.55, 0.36, 0.00)` (etwa 5,6:1 auf Weiß, nachzurechnen und mit `Theme.contrast` zu prüfen), „passt“ auf etwa `(0.13, 0.45, 0.27)`; in der dunklen Ansicht helle Töne wählen. `onAccent` in der dunklen Ansicht dunkel statt `.white` (sonst 2,7:1 auf `#7E9ECF`). Bernstein nicht als Textfarbe (`HomeView.swift:198`, `Components.swift:86`: `.secondary` nehmen). | 27 | klein |
| 6 | `Views/ResultViews.swift:419`–`:421`, `:284`–`:293`, `:316`; `HomeView.swift:119`; `PlanView.swift:90`; `LexiconViews.swift:90` | Tippflächen mindestens 44 hoch: `.frame(minHeight: 44)` und `.contentShape(Rectangle())` an den Textknöpfen der Zutatenkarte, an den Zutaten-Chips (höher machen statt nur Polster), an „Fehler melden“, „Los“, „Genauer“. E-Nummer-Marke statt `.frame(width: 54, height: 30)` mit `.frame(minWidth: 54, minHeight: 30)`, damit sie bei größter Schrift mitwächst. | 27, 26 | klein |
| 7 | `Views/ResultViews.swift:120` | Teilen-Karte neu zeichnen, wenn sich der Eintrag ändert: `.task(id: "\(dietsRaw)\|\(strictRaw)\|\(check.overridesData?.hashValue ?? 0)\|\(check.readingData?.hashValue ?? 0)")`. Dazu ein Test, dass `ShareCard` nach einer Korrektur den neuen Stand trägt. **Löst den Sperrpunkt 7.** | 7 | klein |
| 8 | `Views/Sheets.swift:351`–`:352` (Eintippen), `:77` (Text berichtigen) | Entwurf erhalten: `@AppStorage("zutatenklar.draft.name")` und `...draft.text` statt `@State`, beim erfolgreichen „Prüfen“ löschen; alternativ `.interactiveDismissDisabled(!text.isEmpty)` mit Rückfrage. **Löst den Sperrpunkt 8.** | 8 | klein |
| 9 | `Views/Sheets.swift:371` | Doppeltipp-Schutz: `@State private var done = false`, im Knopf `guard !done; done = true`, dann `onCheck`, `dismiss`. **Nimmt dem offenen Sperrpunkt 6 das bekannte Risiko.** | 6 | klein |
| 10 | `Views/ResultViews.swift:66`–`:76`, `:47`–`:60` | „Rückgängig“: nach dem Anlegen für einige Sekunden eine Zeile „Im Regal abgelegt“ mit „Rückgängig“ (`context.delete(check)`, `check = nil`, `save()`); die Tageszählung bleibt, weil die Auswertung stattgefunden hat (ehrlich in einem Satz sagen). Löschen auch im Detail anbieten (heute nur Wischen im Regal, `ShelfView.swift:98`). | 5 | mittel |
| 11 | `Views/ResultViews.swift:79`–`:87`, `:227`–`:233` | „Wie letztes Mal“: Wenn `previous` eigene Angaben (`overrides`) hat, unter „Schon geprüft am …“ eine Taste „Antworten von damals übernehmen“, die `check.overrides = previous.overrides` setzt (nicht automatisch, weil sich Rezepturen ändern). | 10 | klein |
| 12 | `Recipe.swift:19`–`:42`, `Views/ResultViews.swift:126`–`:160` | Foto im Ergebnis: `check.photo` als eigener Baustein oben im Ergebnis, im Seitenverhältnis 1 zu 1,25 mittig beschnitten, und `ProductThumb` (`Components.swift:109`) im selben Seitenverhältnis (heute quadratisch). Voraussetzung für den Signatur-Moment. | 19 | mittel |
| 13 | `Views/ResultViews.swift` (neu), `Views/RootView.swift:79`–`:100` | Signatur-Moment: Das Foto der Packung wandert beim Anlegen als kleine Karte (0,28 s, ohne Nachfedern, bei „Bewegung reduzieren“ nur Überblendung) ins Regal; im Fehlerfall steht der Eintrag trotzdem im Regal. Nach Nr. 12. `SOLL.md` M5 nennt die große Fassung (markierte Zutaten im Foto) als späteren Ausbau. | 23 | mittel |
| 14 | `screenshots.txt` | Zeilen anfügen: `15a-leer-start -shotStage 2`, `15b-leer-regal -shotStage 2 -startTab shelf`, `15c-fehler -shotStage 2 -seedDemo YES -shotScan YES -shotError YES`, `15d-ohne-netz -shotStage 2 -seedDemo YES -shotScan YES -shotOffline YES`, `15e-tagesgrenze -shotStage 2 -seedDemo YES -shotDailyCap YES`. Dazu `HomeView.swift:17` `@State private var typing = UserDefaults.standard.bool(forKey: "shotTyping")` und die Zeile `15f-eintippen -shotStage 2 -shotTyping YES`. | 25 | klein |
| 15 | `Recipe.swift:83`–`:96` | Eintippen-Weg auch an der Kamera anbieten: `alternateEntry:` mit Titel `T("type.button")`, die Aktion schließt die Kamera und öffnet das Blatt (über einen Merker in `RootView`, ähnlich `core.wantsImmediateScan`). | 9 | mittel |
| 16 | `Views/PlanView.swift:90` | `withAnimation { open.toggle() }` ohne Animation (oder `@Environment(\.accessibilityReduceMotion)` abfragen). Der große Rest der 24 liegt im Kern. | 24 | klein |
| 17 | `kennzahlen.md`, `APP.md` | Rundgang laufen lassen und Kontrast benennen; in `APP.md` den veralteten Wunsch „Zustimmung vor dem ersten Foto“ streichen (der Kern hat sie, `ScanFlow.swift:335`, Bild `3-zustimmung`). | 27 | klein |

## Kern-Wünsche (nicht in der App lösbar)

| Wunsch | Stelle im Kern | Frage |
| --- | --- | --- |
| „Bewegung reduzieren“ in der Menüleiste (Feder beim Wechsel nur überblenden) und in der Abzeichen-Feier | `Shell/TabShell.swift:228`; `Gamification/Gamification.swift:139`–`:142` | 24 |
| Die Textrollen sollen die Schriftart des Themas annehmen können (Serifen), oder die App verzichtet auf Serifen. Heute ignorieren die Rollen `fontDesign` (`.system(.body)` in `Design/Premium.swift:65`–`:76`). | `Design/Premium.swift` | 15 |
| Bausteine mit strenger Gestaltung in den vier Rollen und ohne Akzenttönung (`SectionHeader`, `Chip`, `InfoPill`, `StatTile`, `EmptyStateView`, Fahrplan) prüfen, ob sie unter `.premium` überall die Rollen nehmen | `Design/Components.swift`, `Components/Roadmap.swift` | 15 |
| Startschalter für den Zustand „Kamera verweigert“ (zum Beispiel `-shotCamera denied`) für ein Bild der Frage 9 | `Capture/Camera.swift` | 9, 25 |
| Aufbau-Variante der Menüleiste ohne farbigen Schatten für klassische Apps, falls die App nicht auf `.premium` wechseln soll | `Shell/TabShell.swift:285`, `:331` | 14 |
| Bezahlseite: Beispielpreise nicht zeigen, solange der Store nichts geliefert hat (Zeile „Preis wird geladen“), damit sie nie vom Systemdialog abweichen | `Paywall/PaywallView.swift:794`–`:800` | 29 |
| Analyse-Moment: prüfen, ob in der Variante „Liste zum Abhaken“ beim Wechsel der Schritte etwas springt, und mit Bildfolge belegen | `Capture/DiscoveryView.swift:191` | 22 |
