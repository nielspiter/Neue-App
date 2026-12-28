# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Zweig `claude/pruefung-stilfaden`, Stand `f0ee402b4dca5014a179cc5a2a43f593e094f6ee`. Quelltext gelesen; Kombi-Planer, Woche, Reise, Kauf-Vergleich, Korrektur-Text und Preise mit den echten Regeln unter Linux gerechnet (20.000 Zufallsschränke, dazu je Anlass rund 550 bis 1.300 volle Schränke). Kein iPhone, kein Mac, keine echte KI-Antwort.

**Prüflauf:** Bei GitHub gibt es zu diesem Zweig keinen einzigen. „71 Tests grün“ steht nur im Commit-Text von `91c8e4f3f` (26.12.); danach kamen sechs Commits, heute sind es 72 Tests im Quelltext. **Ältere Aufgaben:** `koordination/pruefung-apps/Stilfaden.md` gibt es nicht, nur den Design-Bericht.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Sechs mittlere Mängel (M1 bis M6). Der wichtigste ist M1: Etwa zwei Wochen nach dem Eintragen achten die Vorschläge kaum noch auf den Anlass.

Pfade ohne Ordner liegen unter `Apps/Stilfaden/Sources/` oder `Sources/Views/`.

## Mittlere Mängel

### M1: Vorschläge vergessen den Anlass, sobald Teile länger im Schrank liegen (alt, schon vor dem Umbau)
- **Alltag:** täglich, für fast jeden Nutzer ab der dritten Woche. Am ersten Tag fällt es nicht auf.
- **Ablauf (gerechnet):** Anlass Arbeit, Hemden und Anzughose sind da. Zuerst kommt „Rotes T-Shirt + Chino + Lederschuhe“, für die Verabredung „Hoodie + Chino + Sneaker“, für den Alltag „Schwarzes Kleid + Winterstiefel“.

| Schrank (16 bis 29 Teile, genug Passendes vorhanden), mild | Erster Vorschlag enthält ein Teil, das nicht zum Anlass gehört: Arbeit | Verabredung | Alltag |
|---|---|---|---|
| gerade eingetragen (bis 13 Tage) | 0 von 828 | 0 von 552 | 0 von 1272 |
| 3 Wochen alt, noch nie getragen | **689 von 862** | **467 von 569** | **897 von 1296** |
| gemischt: frisch, vor 3 bis 20 Tagen, lange nicht getragen | **426 von 842** | **265 von 559** | **465 von 1282** |

- **Reise ist immer betroffen:** Sie streicht den letzten Tragetag (Planner:391-394), dann gilt jedes Teil nach 14 Tagen als „lange nicht getragen“. Reise nur für die Arbeit: 1.698 von 2.388 Tagen mit einem Teil, das nicht zur Arbeit gehört.
- **Ursache:** Der Zuschlag für lange nicht Getragenes ist bis 0,18 groß und die Summe wird bei 1 abgeschnitten (Planner:223-227). Viele Kombis haben dann genau 100 Punkte, und es entscheidet die zufällige Kennung (Planner:168). Der volle Anlass-Anteil ist nur 0,2.
- **Lösung:** nicht abschneiden und den Zuschlag klein halten, sodass er nur zwischen ähnlich guten Kombis entscheidet; für die Reise „nie getragen“ nicht als Zuschlag werten. Zur Probe mit Zuschlag höchstens 0,04 und ohne Abschneiden gerechnet: 0, 0 und 0 statt 689, 467 und 897; gemischt 14, 24 und 8; Reise 14 statt 1.698.
- **Test:** Schrank mit 20 Teilen, alle 60 Tage alt und nie getragen, zwei volle Arbeits-Kombis vorhanden: Der erste Vorschlag für Arbeit besteht nur aus Arbeits-Teilen. Dasselbe für `TripPlanner`. Die heutigen Tests legen die Teile frisch an oder rechnen mit wenigen Teilen, darum fiel es nie auf.

### M2: „Dazu fehlt eine Jacke. Im Schrank ist noch keine.“, obwohl eine da ist
- **Alltag:** häufig im Winter: Woche bei „Mild“ geplant, dann wird es kalt; oder eine selbst gebaute Kombi ohne Jacke.
- **Ablauf:** Der Satz prüft nur, ob die gezeigte Kombi eine Jacke enthält, nie den Schrank (TodayView:310). Bei Schuhen ebenso (TodayView:313): Eigene Kombi ohne Schuhe ergibt „Im Schrank sind noch keine passenden“, auch mit fünf Paaren. Alle 8 Sprachen sagen dasselbe.
- **Lösung:** die Zahl je Art (`owned`, TodayView:204) mitprüfen. Ist etwas da: „Es ist kalt. Nimm eine Jacke dazu.“ mit Knopf „Jacke dazu“ (ebenso Schuhe).
- **Test:** Kombi ohne Jacke, kalt, einmal mit und einmal ohne Jacke im Schrank: Nur im zweiten Fall steht „noch keine“.

### M3: Ab etwa 15 Teilen erkennt „Outfit prüfen“ eigene Teile nicht wieder und legt sie doppelt an
- **Alltag:** häufig; der Fragebogen rechnet selbst mit 40 bis über 100 Teilen.
- **Ablauf:** An die KI gehen höchstens 290 Zeichen Teilenamen (Planner:286), die meistgetragenen zuerst (RootView:89). Gerechnet: 15 von 30 üblichen Namen. Ein Teil dahinter kann die KI nicht als eigenes melden; heißt es bei ihr anders („Blaues Hemd“ statt „Hellblaues Hemd“), passt auch der Namensvergleich nicht (Wardrobe:127-130). Es ist als neu vorausgewählt (OutfitResultView:421) und zählt dort als getragen.
- **Folge:** doppeltes Teil, falsche Kosten pro Tragen, das echte Teil bleibt „lange nicht getragen“. Auch die Tipps nennen nie die selten getragenen Teile, dabei verspricht die App „Vergessene Teile kommen wieder dran“. Unter „Etwas stimmt nicht“ lässt sich kein eigenes Teil auswählen, nur der Name abtippen.
- **Lösung:** den Vergleich wie beim Kauf-Check auf dem iPhone machen (Art, Farbe, Schnitt) und bei ähnlichen Teilen fragen: „Ist das dein Hellblaues Hemd?“ mit Auswahl. Mehr Namen mitschicken (mehrere Felder oder höhere Grenze im Vermittler). Datenblatt anpassen.
- **Test:** 30 Teile, erkannt wird „Blaues Hemd“ in der Farbe des 25. Teils „Hellblaues Hemd“: Es ist nicht als neues Teil vorausgewählt, die Auswahl nennt das vorhandene.

### M4: „So etwas hast du schon“ bei Rock und Hose, Gürtel und Mütze
- **Alltag:** häufig bei Schwarz und Dunkelblau. „Vor dem Kauf“ ist die Hauptfunktion des Abos.
- **Ablauf (gerechnet):** Schwarzer Rock gegen schwarze Stoffhose, Jeansrock gegen Jeans, schwarzer Gürtel gegen schwarze Mütze, schwarze Stiefel gegen schwarze Sneaker, schwarzer Blazer gegen schwarze Lederjacke, dunkelblaue gegen schwarze Stoffhose: immer „So etwas hast du schon“. Die neuen Kombis stehen dann nur noch klein.
- **Ursache:** Verglichen werden nur grobe Art, Farbe, Wärme und Schick-Stufe (Planner:504-512). „Hose oder Rock“ und „Zubehör“ sind je eine Art.
- **Lösung:** den Schnitt mitvergleichen, den die App schon aus dem Namen bestimmt (`GarmentCut.best`, GarmentCuts:266); bei Zubehör und Schuhen, deren Schnitt sie nicht kennt, höchstens „Farblich ähnlich“. Farbgrenze für dunkle Töne enger.
- **Test:** die sechs Paare oben ergeben nicht `similarOwned`, schwarze Stoffhose gegen schwarze Stoffhose schon.

### M5: Eingetippter Text geht bei „Noch einmal prüfen“ und „Frag nach“ verloren
- **Alltag:** gelegentlich: „Hochzeit im Garten“ eintippen, danach eine Farbe berichtigen oder nachfragen.
- **Ablauf:** Beim ersten Mal kommt der Satz an (Kern ScanFlow:657, outfit.ts:98). Bei der zweiten Prüfung baut die App die Angaben ohne ihn neu (RootView:73, OutfitResultView:334 und 351). Die KI beurteilt den Anlass dann für „Alltag“, und das neue Ergebnis ersetzt das alte.
- **Dazu:** „Sonst noch etwas?“ steht hinter den Teilen und fällt ohne Hinweis weg, wenn 290 Zeichen voll sind (Corrections:85-92). Gerechnet: drei berichtigte Teile und ein Satz mit 93 Zeichen, der Satz fehlt.
- **Lösung:** die Beschreibung aus dem Ergebnis des Kerns (`userDescription`, ScanFlow:204) in beide Anfragen legen; die Notiz als eigenes Feld schicken. In der KI-Anweisung: Der eigene Satz geht dem gewählten Anlass vor.
- **Test:** Anfrage abfangen: `description` steht in der ersten Prüfung, in „Noch einmal prüfen“ und in „Frag nach“; die Notiz kommt auch bei drei geänderten Teilen an.

### M6: Datenschutz-Datei unvollständig
- `Resources/PrivacyInfo.xcprivacy`: **C617.1 fehlt** (nur CA92.1). Der Kern liest Dateidaten (`ResultCache`:40-41, 62-65) und bringt keine eigene Datei mit. Apple beanstandet das beim Hochladen.
- **Geräte-Kennung fehlt:** Mit jeder Prüfung geht `X-Device-Id` mit (AnalysisClient). Datenschutzseite und Datenblatt nennen sie, das Manifest nur Fotos. Auch die eingetippten Texte und Namen der Teile (sonstige Nutzerinhalte) fehlen.
- **Lösung:** ergänzen, die Store-Angaben gleich ausfüllen. **Test:** Datei im Bau lesen und die Einträge prüfen.

## Kleine Mängel

| Nr. | Punkt | Lösung |
|---|---|---|
| K1 | Das Wetter wählt man von Hand, und es bleibt für immer stehen (TodayView:18). Wer im Oktober „Mild“ tippt, bekommt im Januar Kombis ohne Jacke. Oben steht „Mild“, die App behauptet also nichts Falsches | morgens einmal nachfragen, wenn die Wahl älter als ein Tag ist; später Apple Wetter |
| K2 | Blazer und Jacken kommen nur bei „Kalt“ vor (Planner:150, 195), auch für Arbeit bei „Mild“. Taschen und Zubehör kommen nie vor, zählen in der Bilanz aber als nicht getragen | bei Mild leichte Jacken und Blazer zulassen, Zubehör in „Du trägst x von y“ getrennt |
| K3 | Kalt mit Sandalen, obwohl andere Schuhe da sind (762 von 46.399 Vorschlägen), dicker Strick mit kurzer Hose bei „Mild“ (771) | leichte Schuhe bei Kalt nur ohne andere; Strick und kurze Hose nicht zusammen |
| K4 | Der dritte Vorschlag meidet jedes schon gezeigte Teil, auch wenn dann nur Unpassendes bleibt (kleiner Schrank, Arbeit: Pullover mit Jogginghose und Lederschuhen) | lieber dieselbe Hose noch einmal als ein unpassendes Teil |
| K5 | „In den letzten zwei Tagen getragen“ zählt Stunden (Planner:209, 248): Vorgestern 7:30 getragen gilt heute um 7:15 noch, um 7:45 nicht mehr | Kalendertage zählen |
| K6 | Über Nacht offen: Morgens bleibt die zuletzt gezeigte Kombi vorn, wenn sie noch in der Liste ist; die für heute geplante steht dann dahinter (TodayView:134-137) | bei neuem Tag auf die erste Kombi gehen |
| K7 | Die Erinnerung sagt immer „Deine Kombis für heute liegen bereit“, auch bei leerem Schrank oder nur Oberteilen | erst anbieten, wenn es eine Kombi gibt, sonst anderer Satz |
| K8 | Vergangene Tage lassen sich weder nachtragen noch berichtigen; bei zwei Kombis am Tag ist nach dem Neuaufbau nur die letzte zurücknehmbar (TodayView:135) | im Kalender Tag antippen: ändern, löschen, nachtragen |
| K9 | „Mit anderem Teil zusammenlegen“ geschieht mit einem Tipp, ohne Nachfrage und ohne Zurück (ClosetView:426-439) | Nachfrage mit beiden Bildern |
| K10 | Mehrere Personen im Bild: Die KI-Anweisung sagt nicht, wessen Kleidung gilt, die Teile aller kämen in den Schrank. Zu Kindern und zu Fragen wie „Macht mich das schlank?“ fehlt eine klare Antwortregel; das allgemeine Verbot gilt auch dort | „nur die Person in der Mitte, sonst nachfragen“; bei Fragen zum Körper freundlich ablehnen; Proxy-Test |
| K11 | Vor der Kamera und unter „Ich“ steht „das Foto“, aber nicht, dass das Gesicht mitgeht, wenn es im Bild ist, und dass das Foto mit Gesicht im Verlauf bleibt. Der eigene Satz fehlt dort auch (auf der Datenschutzseite steht er) | einen Satz ergänzen: „Dein Gesicht muss nicht mit aufs Bild“ |
| K12 | Tabelle: Datum in Weltzeit. Um 0:30 Uhr in Wien eingetragen steht der Vortag, in Amerika abends der nächste Tag (Planner:323) | Zeitzone des iPhones |
| K13 | „In den letzten Tagen nicht getragen“ kann bei gemischten Kombis stehen, wenn nur ein Teil lange lag (Planner:232, TodayView:327) | Satz nur, wenn es für alle Teile stimmt |
| K14 | Bau ohne KI-Adresse: Die Meldung kommt erst nach Foto und Zustimmung, und das Abo ließe sich trotzdem kaufen. `testflight.yml` warnt nur | Knopf vorher sperren; Hochladen ohne Adresse abbrechen |

## Geprüft und bestanden

| Punkt | Ergebnis, Beleg |
|---|---|
| Unmögliche Kombinationen | 0 von 46.399: immer Oberteil mit Hose oder Rock, oder ein Kleid allein; nie zwei Teile einer Art; nie dieselbe Kombi doppelt; bei Kalt immer eine Jacke, wenn eine da ist |
| Ein Teil, nur Oberteile, nur Schuhe | leer mit ehrlichem Satz, was fehlt; Kleid allein geht; ein Oberteil und eine Hose geben genau eine Kombi. Die App verspricht „eine Kombi“, nicht drei |
| Gestern getragen | rutscht nach hinten; Platz 1 nie, wenn anderes ging. 116-mal auf Platz 2 oder 3, obwohl noch andere Teile da waren |
| Farbregeln | Rot mit Grün wird abgewertet, Neutrales passt zu allem; ungültige Farbe stürzt nicht ab |
| Wäsche | gibt es nicht und wird nirgends versprochen |
| Woche | kein Hauptteil an zwei Tagen hintereinander (14 Teile gerechnet); Geplantes bleibt (Auswahl leidet unter M1) |
| Trage-Zähler | je Teil einmal am Tag, Zurücknehmen stellt Zahl und Datum genau wieder her, auch bei zwei Einträgen (Wardrobe:12-52, Test) |
| Zusammenlegen, Löschen | gemeinsame Tage nur einmal gezählt; Pläne und eigene Kombis werden mit bereinigt (Wardrobe:56-89, Test) |
| Kosten pro Tragen, Preise | „49,90“, „1.299“, „1.299,00“, „120 €“ richtig gelesen |
| Unsicher erkannte Teile | nie vorausgewählt, überall „bitte ansehen“ |
| Nur Kleidung | Anweisung verbietet jede Aussage zu Körper, Gewicht, Figur, Gesicht, Haut, Alter, Attraktivität, auch Lob; gilt ausdrücklich für Nachfragen (outfit.ts:59, 79); keine Zahl als Note; nur ein Gesicht im Bild gilt nicht als Outfit |
| KI-Anweisung auf dem Sammelzweig | gleich mit diesem Stand (`870de4ef4`); 6 Proxy-Tests grün |
| Bau ohne KI-Adresse | im echten Bau nie ein Beispiel (Recipe:36-41): ehrliche Meldung, keine Gratis-Prüfung verbraucht. Nur die Testfassung zeigt ein Beispiel, klar beschriftet |
| Gratis-Zähler | keine Kleidung erkannt, Nachfragen und zweite Prüfung zählen nicht |
| Erinnerung am Morgen | folgt der Ortszeit des iPhones, auch auf Reisen und bei der Zeitumstellung; abgelehnte Mitteilungen werden gesagt; „Alles löschen“ nimmt sie mit |
| Wetterquelle und Standort | keine Quelle, kein Standort; gesendet wird nur die gewählte Stufe, steht im Datenblatt |
| Was das Gerät verlässt | Datenblatt, Datenschutzseite und Quelltext stimmen überein; Fotos ohne Ort und Kameradaten; Serie und Kauf-Vergleich laufen auf dem iPhone |
| Gespeichert | Foto des geprüften Outfits verkleinert nur auf dem iPhone, einzeln löschbar |
| Sicherung | mit Fotos, Plänen und eigenen Kombis; doppeltes Einlesen verdoppelt nichts |
| Bezahlseite | Preise nur von Apple, erste Abbuchung mit Tag und Betrag, Erinnerung zwei Tage vorher |
| Sprachen | alle acht da, auch der Kamera-Text; `check_strings.py` ohne Fehler. Keine Bauaufgabe |

## Verlorene Funktionen
Keine Hauptfunktion. Weggefallen sind kleine Anzeigen: Schrankwert, Tage in Folge, Zahl der Tage im Monat, „Zuletzt getragen“ am Teil. „Das passt schon“ (Stärken des Outfits) liefert die KI weiter, gezeigt wird es nirgends; oben steht jetzt nur noch, was man ändern soll. Bitte wieder zeigen oder nicht mehr anfordern.

## Tests
Vor dem Umbau 32, heute 72. Nicht abgeschwächt; ein Test entfiel mit der Anzeige „Zahl der Einträge je Tag“ und ist durch `testMonthShowsLastEntryOfADay` ersetzt. Es fehlen Tests zu M1 bis M6. `DataSheetTests` prüft Angaben, die der Test selbst einsetzt, nicht die echte zweite Anfrage; darum fiel M5 nicht auf.

## Nicht prüfbar
- Bau und Tests auf dem Mac (kein Lauf bei GitHub). Vor der nächsten Runde einen vollen Lauf starten.
- Echte KI-Antworten: Teile erkennen, Wiedererkennen, Einhalten der Körper-Regel in acht Sprachen, Bilder mit mehreren Personen oder Kindern.
- Freistellen und Farbe schätzen auf echten Fotos, Mitteilungen am iPhone, Kauf bei Apple.
- Inhaber: Name, Anschrift und Support-Adresse fehlen auf Datenschutz- und Hilfeseite.
- Wartet auf Fotos: Heute mit eigener Kombi bei Kalt (M2), Vor dem Kauf mit ähnlichem Teil (M4).

# 28.12., Funktion nach Lauf 1

Nachprüfung, nichts gebaut. Stand `5a48e2c8f11494761c1a9257bfd646d078988b5b` gegen `f0ee402b4dca5014a179cc5a2a43f593e094f6ee`. Jede Änderung gelesen; Planer, Woche, Reise, Kauf-Vergleich, „Ist das dein …?“, Kalender-Einträge und Zusammenlegen mit den echten Regeln unter Linux gerechnet, mit eigenen Schränken und eigener Gegenprüfung (nicht den Regeln des Bauers).

**Laufstand: offen.** Prüflauf 52216157483 und Fotos 52216194935 warteten am 28.12. noch auf einen Mac; fertig und grün war nur „Übersetzungen und Proxy“. Die Oberfläche ist also noch nie übersetzt. Beim Lesen der neuen Ansichten kein Typfehler gefunden.

**Urteil: noch nicht bestanden.** M1 bis M6 sind behoben (M3 bis auf einen kleinen Rest). Neu sind zwei mittlere Mängel (N1, N2), beide durch diesen Lauf entstanden und mit wenig Aufwand zu lösen. Nichts Schweres.

## Alte Mängel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Anlass | **behoben** | 4.500 eigene Schränke (klein, groß, nur Sommer, nur Winter, fast nur Kleider), alle Anlässe und Wetter: 0 unpassende Teile, wenn eine ganz passende Kombi möglich war. Woche und Reise ebenso 0. 0 unmögliche und 0 doppelte Kombis |
| M2 Jacke, Schuhe | **behoben** | 6.300 genannte Lücken, 0 davon falsch. „Jacke dazu“ und „Schuhe dazu“ legen das beste Teil dazu, auch im Plan |
| M3 eigene Teile | **behoben, Rest klein** (R1) | rund 75 Namen gehen mit, das iPhone fragt nach, Auswahl unter „Etwas stimmt nicht“. Bei wirklich neuen Teilen fragt es in 213 von 900 Fällen, das ist erträglich |
| M4 Kauf | **behoben** | alle sechs Paare nicht mehr „So etwas hast du schon“, gleiche Hose weiterhin schon |
| M5 eigener Satz | **behoben**, Rest R2 | Satz geht bei „Noch einmal prüfen“ und „Frag nach“ mit und geht dem Anlass vor; Notiz ist ein eigenes Feld. **Auflage:** Das geht erst, wenn das Rezept Fassung 2 veröffentlicht ist |
| M6 Datenschutz-Datei | **behoben** | C617.1, Geräte-Kennung, Nutzerinhalte |
| K1 bis K13 | **behoben** | K1 fragt nach zwei Tagen; K8 siehe unten; Rest gelesen oder gerechnet |
| K14 | **behoben**, soweit in der App | alle Wege zur Kamera gehen durch dieselbe Sperre (RootView:102), kein Abo ohne Dienst. `testflight.yml` ist gemeinsame Datei und bleibt außen vor |
| „Das passt schon“ | **wieder da** | steht nach der Begründung, auch im Verlauf; bei leerer Liste keine Überschrift |

## Bleibt „Heute“ nützlich?
- **Nie leer, wenn eine Kombi möglich ist** (0 Fälle). Leer nur, wenn für das Wetter Oberteil oder Hose wirklich fehlt (nur Sommersachen bei Kalt, nur dicke bei Warm), mit ehrlichem Satz.
- **Drei oder mehr Vorschläge:** 5 bis 10 Teile in 152 von 500 Schränken, 11 bis 20 Teile in 376, ab 25 Teilen in 483. Nur einer: 146, 49 und 4.
- **Dieselben Hauptteile wie gestern** (14 Tage, immer den ersten tragen): bei 8 Teilen die Hälfte der Tage, bei 14 Teilen 67 von 350, bei 24 Teilen 4 von 350.
- Das ist der Preis der Regel und in Ordnung. Wunsch siehe R3.

## Neue Mängel

### N1, mittel: Selbst gebaute Kombis erscheinen nie mehr auf „Heute“
- **Alltag:** häufig. Von Hand baut man gerade das, was die App nicht vorschlägt.
- **Ablauf (gerechnet):** „Weißes T-Shirt“ (Alltag) mit „Schwarzer Rock“ (Arbeit, Verabredung) bauen, „Kombi behalten“. Die Kombi kommt bei keinem Anlass und keinem Wetter. Von 63 Kombis aus dem Prüfschrank betrifft das **29**, vorher 0. Von Hand eingetragene Teile haben anfangs nur „Alltag“, dann trifft es fast jede Mischung mit einem Arbeitsteil.
- **Folge:** Unter „Kombi bauen“ kann man Gespeichertes nur ansehen und löschen (PlanViews:340-362). „Heute“ ist der einzige Ort, an dem eine eigene Kombi getragen oder vorgemerkt werden kann. Sie ist also nutzlos, ohne Hinweis.
- **Ursache:** `TodayList.fits` verlangt jetzt, dass jedes Hauptteil zum Anlass gehört (Planner:670). Vorher genügte eines.
- **Lösung:** für eigene Kombis die alte Regel (ein Hauptteil genügt); sie ist Absicht des Nutzers. Zusätzlich unter „Deine Kombis“ „Heute tragen“ oder „Vormerken“ anbieten.
- **Test:** T-Shirt nur Alltag, Rock nur Arbeit, als eigene Kombi gespeichert: erscheint bei Alltag und bei Arbeit, nicht bei Sport.

### N2, mittel: Antwort auf „Ist das dein …?“ speichert ungefragt das ganze Outfit
- **Alltag:** häufig. Die Zeile mit dem Fragezeichen lädt zum Antippen ein.
- **Ablauf:** Outfit geprüft, die Zeile eines Teils antippen, „Ja, das ist es“ wählen. Ist es die letzte offene Frage, speichert die App sofort: Alle gewählten Teile gelten als heute getragen, neue liegen im Schrank, das Foto im Verlauf. „Etwas stimmt nicht“ ist danach weg. „Speichern“ hat niemand getippt. Die beiden Knöpfe direkt unter der Zeile tun das nicht, nur das Fenster.
- **Ursache:** Zeile und Speichern-Knopf öffnen dasselbe Fenster, und dessen Antworten speichern immer (`asking = index` in `pieceRow`; `answer(…, thenSave: true)`).
- **Lösung:** merken, ob das Fenster vom Speichern-Knopf kam; nur dann weitermachen.
- **Test:** Frage über die Zeile beantworten: kein Eintrag „getragen“, kein neues Teil. Über „Speichern“: gespeichert nach der letzten Antwort.

## Reste und Kleines

| Nr. | Punkt | Lösung |
|---|---|---|
| R1 | Keine Nachfrage, wenn die Art aus dem Namen anders gelesen wird: „Schwarze Hose“ und „Schwarze Stoffhose“, „Stiefel“ und „Stiefeletten“, „Poloshirt“ und „T-Shirt“, „Handtasche“ und „Rucksack“. Das Teil ist dann als neu vorausgewählt, wenn auch die KI es nicht wiedererkennt. „Hose“ allein gilt je nach Schick als Chino, Jeans oder Stoffhose | für die Nachfrage nur bei klar verschiedener Art schweigen (Rock und Hose); verrät der Name nichts, gilt „offen“ |
| R2 | Die Notiz von „Noch einmal prüfen“ und die Korrekturen fehlen bei der nächsten zweiten Prüfung und bei „Frag nach“; der eigene Satz bleibt | Notiz und Korrekturen am Ergebnis merken und mitschicken |
| R3 | Bei nur einem passenden Vorschlag bietet „Heute“ nichts Weiteres an | die nächstbesten mit dem ehrlichen Satz „Nicht alles davon ist für diesen Anlass eingetragen“ dahinter |
| R4 | Neue Nutzer werden „Passt ‚Mild‘ heute noch?“ gefragt, ohne je gewählt zu haben. Solange die Frage steht, fehlen „Jacke dazu“ und Meldungen wie „Für morgen vorgemerkt“ | beim ersten Mal „Wie ist das Wetter?“; Meldungen gehen vor |
| R5 | Mehrere Personen ohne klare Hauptperson: Überschrift „Keine Kleidung erkannt“, darunter die richtige Bitte um ein Foto mit einer Person | eigene Überschrift |
| R6 | Zusammenlegen (K9) und „Das passt schon“ haben weiter keinen Test für die Ansicht | Test: Zusammenlegen erst nach dem Knopf, Stärken stehen im Ergebnis |

## Geprüft und in Ordnung
- **Zusammenlegen:** Blatt mit beiden Bildern, „Geht weg“ und „Bleibt“ richtig herum, Abbrechen ändert nichts, danach zurück zum Schrank. 3.000 Zufallsfälle, danach alle Tage einzeln gelöscht: Zahl und Datum immer richtig.
- **Tage nachtragen, ändern, löschen:** 48.000 Zufallsschritte gegen eine unabhängige Zählung, auch mit alten Tragetagen ohne Eintrag: 0 falsche Zahlen, 0 falsche Daten. Kommende Tage gesperrt.
- **Nur Kleidung:** Körperfragen werden freundlich abgelehnt, auch im eigenen Satz und in Korrekturen. **Kinder:** Teile ja, Bewertung nein; der Vermittler leert Begründungen, Tipps und Antworten zusätzlich, die App blendet Bewertung, Nachfragen und Teilen-Text aus, auch im Verlauf. **Mehrere Personen:** nur eine Person, sonst Bitte um ein neues Foto. Ob die KI sich daran hält, ist ungeprüft.
- **Getippter Text (Nr. 15):** eigener Satz, Korrekturen, Notiz und Frage stehen alle im Text an die KI (Rezept gelesen, Tests grün).
- **Beispiele (Nr. 19):** Der Kauf-Vergleich und die Kombis im Beispiel sind gerechnet, nicht gemalt; das Beispiel gibt es nur in der Testfassung und ist beschriftet.
- **Erinnerung (Nr. 20):** eine tägliche Mitteilung mit fester Uhrzeit und fester Kennung. Ein täglicher Neustart ersetzt sie durch dieselbe; sie kommt weiter einmal und pünktlich. Bei leerem Schrank steht der andere Satz.
- **Gesicht:** Hinweis im Zustimmungs-Bildschirm vor dem ersten Senden, an der Kamera, unter „Ich“, auf der Datenschutzseite.
- **Sprachen:** alle acht mit je 539 Texten, keiner fehlt, `check_strings.py` ohne Fehler; die neuen Sätze sinngemäß richtig.
- **Tests:** 30 neue, keiner entfernt, keiner abgeschwächt. Im `DataSheetTests` kamen nur die neuen Felder dazu, sie stehen im Datenblatt. 41 Tests ohne Oberfläche (alte und neue) unter Linux ausgeführt: 37 grün, 4 brauchen die Beispieldatei der App und liefen dort nicht. Die 11 Vermittler-Tests des Rezepts grün.

## Nicht prüfbar
Bau und App-Tests (Lauf offen), echte KI-Antworten, Verhalten der neuen Blätter am iPhone. Wartet auf Fotos: „Ist das dein …?“, Zusammenlegen, Tag ändern, Wetterfrage, Zustimmung mit langem Gesicht-Hinweis auf dem iPhone SE. Der Inhaber muss noch Name, Anschrift und E-Mail eintragen.

---

# 28.12., Funktion nach Lauf 2

Geprüfter Stand: **60259f15b383e39ec80282d2e8e812009ea5c228**, verglichen mit 5a48e2c8f11494761c1a9257bfd646d078988b5b. Prüfer hat nichts daran gebaut. Quelltext gelesen, Rechenteile unter Linux nachgerechnet. Keine Design-Noten.

**Laufstand: offen.** Prüflauf 52219435333 und Fotolauf 52219438074 warten noch auf einen Mac. Grün ist bisher nur „Übersetzungen und Proxy“. Die App wurde also noch nie für das iPhone übersetzt.

**Urteil: Funktion bestanden** (am Quelltext und gerechnet). N1 und N2 behoben, R1 und R3 bis R6 behoben, R2 bis auf einen kleinen Rest. Keine schweren oder mittleren Mängel, zwei kleine. Endgültig erst, wenn der Prüflauf grün ist.

**Auflage:** Das Rezept `outfit` (Fassung 3, mit `proxy/src/recipes/types.ts`) muss vor der App veröffentlicht werden.

## Alte Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 eigene Kombis | behoben | Wieder genügt ein passendes Hauptteil. Dieselben 63 Kombis wie in Lauf 1: **0** erscheinen nie (vorher 29). Zusätzlich gibt es die Liste „Deine Kombis“ (PlanViews:399) mit Tragen, Vormerken, Zurücknehmen, Löschen; passt eine Kombi nicht zu Wetter oder Anlass, steht das dabei |
| N2 Nachfrage-Fenster | behoben | alle Wege verfolgt, siehe unten |
| R1 stille Verwechslung | behoben | Alle 13 geprüften Paare werden gefragt, auch „Schwarze Hose“ und „Stoffhose“, „Stiefel“ und „Stiefeletten“, „Poloshirt“ und „T-Shirt“, „Handtasche“ und „Rucksack“. Der Kauf-Vergleich urteilt unverändert. Preis: mehr Fragen, siehe unten |
| R2 Korrekturen merken | behoben, kleiner Rest | Korrekturen und Notiz gehen bei der nächsten Prüfung und bei „Frag nach“ mit. Rest: K1 |
| R3 nur ein Vorschlag | behoben | anders gelöst: Satz „Ein Teil mehr“, siehe unten |
| R4 Wetterfrage | behoben | Beim ersten Mal „Wie ist das Wetter heute?“. Meldungen gehen vor, „Jacke dazu“ bleibt neben der Frage stehen |
| R5 mehrere Personen | behoben | eigene Überschrift „Mehrere Personen im Bild“ in 8 Sprachen |
| R6 Tests der Ansicht | behoben | Stärken im Ergebnis und Zusammenlegen geprüft. Der Test tippt den Knopf nicht selbst, er ruft dessen Aktion auf |

## N2: jeder Weg

| Weg | Folge |
|---|---|
| Zeile antippen, antworten | nur die Antwort, nichts gespeichert, auch bei der letzten Frage |
| Knöpfe unter der Zeile | nur die Antwort |
| „Speichern“, antworten | nächste offene Frage, nach der letzten wird gespeichert |
| „Speichern“, dann Abbrechen, Wischen oder daneben tippen | nichts gespeichert; „Speichern“ beginnt von vorn |
| danach über die Zeile antworten | kein nachträgliches Speichern, der alte Wunsch wird beim Öffnen gelöscht |
| App im Hintergrund | nichts passiert, das Fenster steht danach noch da |
| Korrektur oder zweite Prüfung | offene Frage und Speicherwunsch sind gelöscht |
| „Speichern“ doppelt tippen | einmal gespeichert |

## „Ein Teil mehr“
- **Gerechnet:** 16.000 kleine Schränke (2 bis 9 Teile, alle Anlässe und Wetter). Der Satz käme in 245 Fällen. Das Teil danach wirklich dazugelegt und unabhängig gezählt: **0-mal zu viel, 0-mal zu wenig** versprochen.
- Er steht nie, wenn schon mehr als eine Kombi passt oder „Jacke dazu“ Vorrang hat. In 2 von 245 Fällen zeigt „Heute“ danach eine Kombi weniger, als möglich wäre; die genannte Zahl stimmt trotzdem.
- **Kein Kaufdruck:** kein Laden, keine Marke, kein Preis, kein Knopf. Der Satz endet mit „Vielleicht hast du so eines schon.“ Einzahl und Mehrzahl stimmen in allen 8 Sprachen.

## Kleine Mängel

| Nr. | Punkt | Häufigkeit | Lösung | Test |
|---|---|---|---|---|
| K1 | Wer in der Korrektur auch eine Notiz tippt und dann „Nur Angaben übernehmen“ wählt, verliert die Notiz ohne Hinweis (OutfitResultView:59, `note: ""`; CorrectPiecesView:129) | selten | Notiz mitgeben und merken | Notiz tippen, nur übernehmen, dann „Frag nach“: Notiz steht im Text an die KI |
| K2 | „Ein Teil mehr“ nennt selten ein Teil, das einem vorhandenen stark ähnelt („Blaues Hemd“ bei vorhandenem Hemd oder Funktionsshirt, das zu Anlass oder Wetter nicht passt). Die Zahl stimmt | 4 von 245 Sätzen | so lassen oder ähnliche Teile auslassen | nicht nötig |

**Beobachtung, kein Mangel:** Bei vollem Schrank fragt die App jetzt bei 285 von 900 wirklich neuen Teilen „Ist das dein …?“ (Lauf 1: 213). Das ist der Preis von R1; eine Frage zu viel ist harmloser als ein doppeltes Teil.

## Tests und neue Ansichten
- **Alte Tests:** kein vorhandener Swift-Test geändert, entfernt oder abgeschwächt; nur neue Dateien.
- **Ausgeführt:** 52 Tests ohne Oberfläche unter Linux: 48 grün, 4 brauchen die Beispieldatei der App und sind dort nicht lauffähig (wie in Lauf 1). Vermittler: 14 von 14 Tests zu `outfit` und Antwortsprachen grün; die übrigen hier nicht ausgeführt. Die Tests mit Oberfläche laufen nur auf dem Mac.
- **Typfehler:** neue Ansichten gelesen, keiner gefunden. Das Muster `a < b, c > (…)` kommt nicht vor. Lesen ersetzt das Übersetzen nicht.
- **Sprachen:** 8 mit je 545 Texten, `check_strings.py` ohne Fehler.

## Nicht prüfbar
Bau und App-Tests (Läufe offen), echte KI-Antworten, Verhalten am iPhone. **Wartet auf Fotos:** „Deine Kombis“, Nachfrage-Fenster, „Ein Teil mehr“, erste Wetterfrage, „Mehrere Personen im Bild“. Der Inhaber muss noch Name, Anschrift und E-Mail eintragen.
