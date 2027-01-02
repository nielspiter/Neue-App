# Wortfang – Steckbrief
Sprachen lernen aus dem eigenen Alltag: Foto → Wörter mit Satz und Aussprache → tägliche Runde nach Plan. Projekt-id: sprachen. Zweig: claude/sprachen-leitbild.
Leitbild: Duolingo. Soll: SOLL.md. Stand und Übergabe: UEBERGABE.md.

Bundle-ID: `com.nielspiter.wortfang` · Proxy-ID: `wortfang` · Abos: `wortfang.premium.yearly` (Vorschlag 49,99 €/Jahr), `wortfang.premium.monthly`
(Vorschlag 8,99 €/Monat), 7 Tage Gratis-Test, kein Wochenabo · Gratis: Startpaket, Tagesrunde, 3 Fotos.
Aufbau-Variante: Menü floating (eigene Fünfer-Leiste) · Fortschritt counter · Antworten rows · Titel links · Bezahlseite eigene (`PictolexPaywall`) · Analyse rings.

## Aussehen (Meisterentwurf 25.12.2026)
Das Wort hängt am Ding. Rotes leeres Schild = fehlt heute; weißes Schild = wird gelernt; Haken = sitzt; Fragezeichen am Schild = KI unsicher.
Rot heißt nur „fehlt heute“, nie „daneben“ und nie „heute“; Schwarz ist Bedienung. Ein Schild steht neben seinem Ding und verdeckt nie das gefragte (`Schilder.anordnen`, mit Tests).
Es verdeckt auch kein anderes benanntes Ding, solange Platz ist (`Schilder.tabu`); in der Runde zeigt das Foto dafür notfalls mehr Umgebung (`Schilder.nahsicht`). Kein Faden läuft hinter einem fremden Schild durch (`Schilder.hinterFremden`, mit Test); Fäden kreuzen sich möglichst nicht und sind zusammen möglichst kurz, dafür werden alle Schilder gemeinsam gesetzt (`Schilder.gemeinsam`, mit Test); eher bleibt bei einem bekannten oder geübten Wort nur der Punkt. Rote Linien haben eine weiße Kontur.
Kleine Bilder zeigen das ganze Ding (`DingBild`); leere Flächen wie Himmel stehen nie vorn auf einem Stapel (`Bildkontrast`).
Foto und genannte Zahl passen zusammen: Was nicht im Ausschnitt liegt, zählt „+1 außerhalb“ (`Bildfeld.passend`, `Aussenzahl`).
Auf „Heute“ tragen höchstens drei Lücken je Foto ein rotes Schild, die übrigen einen roten Punkt auf ihrem Ding (`Schild.begrenzt`); so passen Bild und Zahl („6 fehlen“) zusammen, und keine Fäden kreuzen sich. Bekannte Wörter stehen weiß daneben.
Neue Gestaltung (`LookVariant.bold`, nur Testversionen): „Heute“ zeigt ein Foto randlos bis unter die Uhr (`HeuteFoto.swift`, helle Uhr über `ClockTone`) mit einer Frage am Ding; darüber liegt eine weiße Fläche mit runden Ecken: Satz, Orte der Runde mit ihren Wörtern („Im Park“, darunter „3 Wörter“, `HeuteFragen.swift`) und Knopf. Vorn steht vorgewählt „Alle, 8 Wörter“, der Knopf heißt „Alle 8 Wörter üben“; ein Tipp auf einen Ort zeigt sein Foto, der Knopf heißt „3 Wörter üben“ und übt nur diese. Die Orte stehen in einer Zeile, immer in der Reihenfolge der Fotos; passt sie nicht hinein, läuft sie rechts weich aus und ist wischbar; ab fünf Orten stehen drei da und „Weitere Orte“. Ein einzelner Ort ist ein Teil der Tagesrunde (`RundenPlan.teil`): Jede Antwort zählt für den Plan, aber „geschafft“, Ziel und Serie erst, wenn auch der Rest geübt ist; bis dahin zeigt „Heute“ genau die übrigen Wörter (`AngefangeneRunde`). Die Frage ist ein weißes Schild mit feiner roter Kante und dünner weißer Linie, der Punkt am Ding ist rot. Die Dauer folgt der Wortzahl (8 Wörter 5 Minuten, 12 Wörter 8). Der Titel sagt, was zu tun ist („Heute 8 Wörter üben.“).
Das Motiv beginnt immer unter der Uhr (`HeuteFeld`, mit Tests): Hat das Foto oben zu wenig Luft, steht es tiefer, und sein weichgezeichneter oberer Rand füllt den Streifen darüber. Schilder, Punkte und Frage stehen nur zwischen Uhr und weißer Fläche. Ist alles geübt, zeigt dieselbe Seite das Foto mit Haken an den geübten Wörtern, mehrere Fotos des Tages über die Orte; darunter steht ein Satz mit einer Zahl (morgen), „Noch eine Runde“ ist dort ein Umriss-Knopf (`WortUmrissTaste`). Das Foto endet an der weißen Fläche, nicht darunter (Pfoten sichtbar); der Verlauf hinter der Uhr ist nur so dunkel, wie das Foto es verlangt (`UhrSchatten`).
Das Schild ist auch Bedienung: Die Antworten der Runde sind dieselben weißen Schilder, das gewählte fliegt in die Lücke (`FliegendesSchild`; bei „Bewegung reduzieren“, VoiceOver und größter Schrift nur der Wechsel). Beim Tippen wird direkt ins rote Schild geschrieben (`SchreibSchild`), in größter Schrift in ein Feld darunter.
Kleine Fotos tragen nur rote Punkte für fehlende Wörter. Den Rest sagt der Text darunter: „3 fehlen“, „4 von 6 sitzen“ (`Tagesstand.text`).
Im Ergebnis ist nur das gefragte Schild dunkel. Der Knopf nennt die Zahl der Wörter, die in die Runde kommen; ein offenes bleibt im Foto und wartet auf das OK.
Die Serie unter „Ich“ zeigt die letzten sieben Tage, heute ganz rechts (`Serie.letzteSieben`).
Bei größter Schrift steht der Hauptknopf fest über Leiste oder Tastatur (`festerFuss`), das Foto gibt nach (`Bildfeld.aufgabe`).
Lernsprache (`SprachFrageView`) und Grund (`GrundFrageView`) fragt die App vor dem Fragebogen des Kerns; die Antworten liegen bei dessen Antworten.
Gesichter bleiben frei: in Beispielfotos nach `SceneEntry.frei` (Hundekopf und Anhänger, Gericht), in eigenen Fotos sucht das iPhone sie selbst (`Gesichter`, nichts davon wird gespeichert).
Fäden setzen seitlich in der Mitte des Schilds an, nie an einer Ecke. Sie laufen möglichst genau gerade oder mindestens 14 Grad schräg (`Schilder.begradigt`), aber nie dafür lang über andere Dinge.
Der Abschluss zeigt je neu sitzendem Wort einen Ausschnitt aus seinem Foto, höchstens so nah, wie es scharf bleibt; das breite Feld bekommt das Foto mit den meisten Bildpunkten. Beispielbilder: Heute Hund, Runde Supermarkt, Tippen und größte Schrift Garten.
Ist das Tagesziel erreicht, zeigt „Heute“ (Fassung „Bisher“) alle Fotos der heutigen Runden mit einem Haken an jedem geübten Wort (`HeuteGeschafft.swift`); Bildschirmfoto mit `-shotHeute fertig`.
Seiten: Heute · Fotos · Kamera · Wörter · Ich. Alle Zahlen (fehlt heute, Runde, Stufen, morgen) kommen aus `Tagesstand` in `Lernlogik.swift`.

## Gestaltung zum Testen (31.12.2026)
In Entwicklungsfassungen und TestFlight steht unter „Mehr“ der Schalter „Bisher / Neu“ (`LookVariant`), im App Store gilt immer „Bisher“. „Neu“ ändert zwei Zustände:
„Wörter“ am ersten Tag zeigt die Wörter der ersten Runde als Ausschnitte mit rotem Punkt und beide Knöpfe (`ErsteWoerter`); der Abschluss einer Runde, in der
höchstens die Hälfte saß, zeigt genau die Wörter, die morgen wiederkommen, zum Anhören (`SchwacheRunde`, Bildschirmfoto mit `-shotTask schwach`).
Noch nicht gebaut oder blind verglichen. Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen oder entscheiden, welche Fassung bleibt.

## Abstand zu Schwester-Apps (Apple 4.3, Stand 24.12.2026)
- **Zeilenweise** liest alte Handschrift (Kurrent, Sütterlin) und übersetzt sie: Familienforschung, ein Dokument, eine Mappe. Kein Lernen, kein Plan.
  Pictolex liest zwar auch Schilder und Speisekarten, aber nur gedruckten Text von heute und immer mit dem Ziel, daraus Lernwörter zu machen.
- **MedizinWissen** macht aus Skriptfotos Prüfungskarten bis zu einem Prüfungstermin. Gemeinsam ist nur das Prinzip der wachsenden Abstände.
  Pictolex hat keine Karten und keinen Prüfungstermin: Wörter hängen als Schild am Gegenstand im eigenen Foto, geübt wird mit Hören, Nachsprechen,
  Sätze legen und Paaren; dazu 20 Startszenen, Artikel-Prüfung, Reise-Modus und acht Lernsprachen.
- Was Pictolex deshalb nicht bekommt: Karteikarten zum Umdrehen, Prüfungsdatum, Dokumentenmappe, Abschrift ganzer Seiten.

## Regeln des Plans
Stufe 0 = noch unten, Stufe 1 bis 5 = wartet gerade 1, 3, 7, 14 oder 30 Tage. Aufsteigen nur zum Termin; früher geübt lässt den Plan stehen; ein Fehler
kostet eine Stufe und holt das Wort morgen. Termine und Runden sind Kalendertage (`dueDay`, `rundenTage`), keine Zeitpunkte: gleich in jeder Zeitzone.
Eine Runde zählt für den Tag, an dem sie begann. Zeit am Tag = Zahl der Runden (je 5 Minuten).
Eine Runde hat höchstens 12 Wörter und wird auf 8 aufgefüllt, soweit Wörter da sind; Paare gibt es ab 10. Gezählt werden Wörter, nicht Aufgaben.
Jede Antwort zählt sofort, nicht erst bei „Weiter“ (`Rundenwertung`). Bricht jemand ab, fehlt heute nur der Rest (`AngefangeneRunde`, gilt für diesen Tag). Runden zählen je Lernsprache, Serie und Erinnerung gemeinsam.
Dasselbe Wort heißt: gleicher Artikel, gleiche Schreibweise mit Akzenten, gleiche Übersetzung (`Eingabe.schluessel`). Beim Tippen bleibt Nachsicht; ein anderes gelerntes Wort mit derselben Übersetzung ist auch richtig.
Artikel, Geschlecht und Mehrzahl der KI werden gegen sicheres Wissen geprüft (`Wortpruefung.swift`); bei Widerspruch „bitte prüfen“, nie still ändern. Eine Korrektur von Hand zieht Geschlecht, Mehrzahl und Satz mit und gilt in allen Fotos.
Ohne Adresse des Netzdienstes gibt es kein Ergebnis, auch kein Beispiel. Das Beispiel erscheint nur in der Entwicklerfassung mit `-shotScan YES` und trägt oben die Marke.
„Weiß ich nicht“ zählt wie eine falsche Antwort. Ab Stufe 3 (7 Tage Pause) sitzt ein Wort.

## Fotos vor dem Store
- Startpaket: 20 Szenen mit je 8 Wörtern in 8 Sprachen. `stufe` 1 bis 3 folgt dem Niveau aus dem Fragebogen; weitere Szenen kommen zu je vier, sobald
  weniger als 24 neue Wörter warten, oder auf Wunsch unter „Szenen“. Neue Wörter tragen `ab`; `WortSpeicher.geliefert` merkt sich, was schon ankam (auch Gelöschtes).
- Startbilder: acht echte, freie Fotos und zwölf mit KI erzeugte (Dezember 2026), quer 4:3 (Küche 1,41:1), Lagen am Bild gemessen in `Startlagen.json` ([x, y, Breite, Höhe]).
  Querformate stehen auf „Heute“ ganz da (`Bildfeld.hoechsteHoehe`); sind es genau zwei, steht das andere groß darunter (`fotoKarten`).
- Beispielfotos: echt und frei, siehe `BILDNACHWEISE.md`.

## Wünsche an den Kern
- Gratis-Auswertungen je Tag (z. B. `freeScansPerDay: 3`) statt nur einer Gesamtzahl (SOLL V2).
- `TabShell` mit fünf Plätzen und Kamera als mittlerem Platz (jetzt eigene Leiste in `RootView`).
- Der Haken `\.paywallPage` (eigene Bezahlseite je App) ist im Kern ergänzt; ohne ihn bleibt die gemeinsame Seite unverändert.
