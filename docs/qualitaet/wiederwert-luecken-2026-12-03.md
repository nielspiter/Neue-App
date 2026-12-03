# Wiederwert: Was aus GainPlate noch fehlt (Stand 3.12.2026)

## Kurzfassung in 5 Sätzen

1. Wiederwert ist beim Kern (ehrliches Inserat, Preis nur als grobe Spanne, nichts wird als „online“ behauptet) schon nah am Maßstab von GainPlate; die meisten Lehren sind erfüllt.
2. Die kleinen Design- und Text-Lücken sind heute im Code behoben: Violett nur noch für Tasten, kein Konfetti, ruhigere Preiswahl, Knöpfe sagen genau, was der Tipp tut, und nach dem Teilen steht „Im Stapel abgelegt. Noch nicht online.“
3. Die größte echte Lücke sind die Kosten: Es gibt keine Obergrenze für Abonnenten; empfohlen werden 25 Teile am Tag und 150 im Monat im Abo sowie 10 am Tag und höchstens 30 in der Testwoche.
4. Vor dem Einreichen fehlen außerdem Dinge, die niemand am Schreibtisch erledigen kann: ein grüner Bau mit neuen Bildschirmfotos, die Bildfolgen echter Aufgaben, dein Gerätetest der Übergabe an Vinted, Kleinanzeigen und eBay, der verdeckte KI-Lauf und das Urteil des Prüfers.
5. Ins erste Update gehören die Wege ohne KI (Teil eintippen, „noch einmal so ein Teil“), mehrere Teile pro Foto und der Feinschliff der Bewegung.

Grundlage: `/mnt/project-files/lehren-aus-gainplate.md`, vom Schleifen-Zweig `docs/design/PREMIUM_LEITFADEN.md` (Fassung 2), `docs/LEHREN.md`, `docs/MESSLATTE.md` (Nr. 37, 38, 38a, 40, 41) und die gültige Anforderungsliste `docs/qualitaet/gegenlesen/stellungnahme-gainplate-wiederwert-1.md` (Nachträge 1 und 2). Angesehen: alle 40 Bildschirmfotos `docs/screenshots/Wiederwert-*.jpg` vom Bau df532d9e und der Code in `Apps/Wiederwert/Sources`.

Wichtig zum Lesen: Die Bildschirmfotos zeigen den Stand **vor** den heutigen Änderungen. Die Änderungen sind nicht gebaut und nicht fotografiert. „Behoben im Code“ heißt also: geschrieben und gegengelesen, aber erst nach dem nächsten Bau wirklich belegt.

## 1. Stand je Lehre

| Lehre oder Regel | Stand | Beleg und Bemerkung |
| --- | --- | --- |
| **A1** Der erste Bildschirm beantwortet sofort eine Frage; die Kamera ist überall einen Tipp entfernt | erfüllt | `Wiederwert-3-start.jpg`: „2 Teile brauchen dich“ steht ganz oben und öffnet das erste offene Teil. Die Kamera ist die Mitteltaste der Menüleiste auf allen vier Hauptseiten. |
| **A2** Erfassen vor Empfehlen; die einzige farbige Taste dient der Kernhandlung | erfüllt, zwei kleine Reste | Start: einzige gefüllte Taste ist die Kamera. Rest 1: Der Saison-Hinweis „Zeit für Warmes“ (ein Vorschlag) steht über der Arbeitsliste (`StackView.swift:53`). Rest 2: Auf „Angebot prüfen“ gibt es mit „Foto oder Screenshot wählen“ und der Kamera-Mitteltaste zwei gefüllte violette Tasten (`Wiederwert-4-angebot.jpg`); die Mitteltaste gehört dem Kern. |
| **Eine farbige Haupttaste je Bildschirm** (Leitfaden Frage 14, Auftrag „Cal-AI-Ruhe“) | teilweise, heute verbessert | Ergebnis: ein fester Knopf unten, das war schon so. Heute behoben im Code: zwei der vier violett hinterlegten Flächen der Preiswahl („Verkäufe ansehen“, „Ohne Preis weiter“) sind jetzt ruhige Textzeilen (`ItemResultView.swift`, Preis-Schritt; vorher `Wiederwert-4-ergebnis-frage-preis.jpg`). Offen: Am Teil im Stapel stehen unter der Haupttaste bis zu vier hell-violette Tasten („Ja, ist online“, „Nächstes offenes Teil“, „Weiter fotografieren“, „Verkauf weiter begleiten“; `StackView.swift:403, 619, 764, 773`, Bild `Wiederwert-3-stapel-teil-uebergabe.jpg`). |
| **Farbe nur mit Bedeutung** (Leitfaden Stufe B) | heute behoben im Code | Vorher violett ohne Bedeutung: der eigene Preis „30 €“ (`Wiederwert-4-ergebnis-inserat.jpg`), „83 €“ bei den Einnahmen (`Wiederwert-5-einnahmen.jpg`), die geschätzte Zahl „Inserieren für“ im Fahrplan, die Marke in Großbuchstaben (`Wiederwert-4-ergebnis.jpg`, „LINDHOLM STRICK“), die Abschnittstitel im Stapel. Jetzt alle in ruhigem Schwarz oder Grau. Orange bleibt und heißt überall „noch offen“. |
| **Ruhe: wenige Zahlen, viel Luft, wenige graue Erklärsätze** | Lücke (mittel) | Der Ergebnis-Bildschirm bleibt der dichteste. Mit gewähltem Preis und Versand stehen sechs graue Erklärzeilen in einer Karte (`Wiederwert-4-ergebnis-versand.jpg`). Heute nur gekürzt: der Satz zum Handeln. Die Kopfkarte im Stapel zeigt bis zu sechs Zahlen (`Wiederwert-3-start.jpg`). Ein Umbau („Rechnung auf Wunsch aufklappen“) braucht einen Bau und neue Fotos. |
| **Kaskaden-Prinzip** (Messlatte 41): drei Ebenen, ein Stammplatz je Funktion, Tiefe angekündigt | teilweise | Ebene 1 stimmt (Stapel, Kamera). Lücken: (a) Es gibt keine Navigationskarte für Wiederwert, also keinen Nachweis. (b) Preis festlegen hat zwei Plätze: am Teil im Stapel und im Fahrplan (`SellPlanView.swift`, Schritt 1); Übergabe ebenfalls (Teil und Fahrplan Schritt 2). (c) „Verkauf weiter begleiten“ kündigt nicht an, was dahinter liegt (Fahrplan, Preis senken, Verkauf eintragen). (d) Das Profil hat keine Suche; bei sechs Einstellungen noch vertretbar (`Wiederwert-6-profil.jpg`). |
| **Bewegungsregeln B-1 bis B-10** | nicht geprüft, zwei bekannte Abweichungen | Aus Standbildern nicht prüfbar. Bekannt aus dem Code: (a) Wertwechsel federn nach (`withAnimation(.spring)` in `SellPlanView.swift:221, 315, 535, 563, 595`), der Leitfaden verlangt „ohne Nachfedern“. (b) Die Einnahmen-Zahl zählt hoch (`OtherViews.swift:97`), B-4 verlangt: Zahl steht sofort, nur der Ring läuft. Heute behoben: Konfetti nach dem Verkauf entfernt (steht auf der Verbotsliste). B-3 (eine Hauptaktion unten) und B-9 (Bestätigung nur nach echtem Speichern) sind im Ergebnis erfüllt. B-10 (Kamera) liegt im Kern. |
| **Kosten und Tagesgrenze** | Lücke (groß) | Es gibt keine Tages- oder Monatsgrenze, weder für den Test noch für das Abo. Im Vermittler zählt nur eine Bremse je Minute (`proxy/src/index.ts:235`). Rechnung und Empfehlung in Abschnitt 3. |
| **Wer nicht zahlt, verursacht nach dem Test keine KI-Kosten** | weitgehend erfüllt, zwei Löcher | Ohne Abo gibt es 3 Gratis-Teile ohne Ablauf (`Recipe.swift:39`), danach kommt die Bezahlseite; Stapel, Fahrplan und Einnahmen bleiben nutzbar und kosten nichts. Löcher: (a) Jedes Teil lässt sich bis zu dreimal neu bewerten (Kern, `ScanFlow.swift:617`), das wird nicht mitgezählt: schlimmstenfalls 12 statt 3 Aufrufe, etwa 7 Cent je Nichtzahler. (b) Der Zähler liegt nur auf dem iPhone; wer die App löscht und neu lädt, hat wieder 3 Gratis-Teile. Beides ist klein, aber offen. |
| **Wege ohne KI** | teilweise | Vorhanden: Größe eintippen ohne neue Auswertung, eigener Preis, „Wie letzter Verkauf“, Text im Inserat selbst ändern, Angebot prüfen mit eigenem Vergleichspreis. Fehlt: ein Teil ganz ohne Foto-Auswertung anlegen (eintippen) und „noch einmal so ein Teil“ (ein vorhandenes Teil als Vorlage kopieren). Eintippen und Strichcode sind fertig gebaut, aber nicht eingemischt (`/mnt/project-files/wiederwert-korb2/`). |
| **Schätzung bleibt Schätzung, überall** (Messlatte 38 und 38a) | erfüllt | Die Orientierung steht überall als Spanne mit „etwa“ und Herkunft: Ergebnis (`Wiederwert-4-ergebnis-orientierung.jpg`), Stapelzeile „etwa 29–53 €, nur geschätzt“ (`Wiederwert-3-start.jpg`), Fahrplan, Angebot prüfen, Teilen-Karte. Ein Einzelpreis steht nur, wenn du ihn gesetzt hast, und trägt seine Herkunft („Von dir festgelegt“, „Aus grober Orientierung von dir gewählt“). Die Summe im Stapel zählt nur bestätigte Preise. Hinweis: 38a (eine Zahl mit „ca.“) ist eine Entscheidung nur für GainPlate; bei Wiederwert gilt weiter die Spanne. Offen bleibt offen (Nr. 37): unverändert, die heutigen Änderungen fassen keinen Zustand an. |
| **Aktion nennt Ziel und bestätigt mit Ergebnis** | heute verbessert, ein Rest | Behoben im Code: Nach dem Teilen steht oben „Im Stapel abgelegt. Noch nicht online.“ (neu, `result.handedOver.done`); „Ablegen und nächstes Teil“ heißt „Im Stapel ablegen und nächstes Teil“; „Prüfung merken“ heißt „Unter „Zuletzt geprüft“ merken“; statt „Geschafft“ steht „Abgeschlossen“. Rest: Am Teil im Stapel fehlt nach dem Teilen eine eigene Bestätigungszeile; dort zeigt nur die Zeile unter dem Namen den neuen Stand. Ein „Rückgängig“ nach „Ja, ist online“ gibt es nur über „Einen Schritt zurück“ im Fahrplan. |
| **Texte versprechen nichts, was der Tipp nicht tut** | heute behoben im Code, ein Rest | Vorher: „An Vinted übergeben“ öffnete das Teilen-Menü des iPhones, nicht Vinted (`Wiederwert-3-stapel-teil-uebergabe.jpg`). Jetzt: „Inserat für Vinted teilen“, „Ohne Preis für Vinted teilen“, im Ergebnis „Inserat ohne Preis teilen“. „Zu Vinted wechseln und einfügen“ heißt jetzt „Vinted öffnen“ (das Einfügen machst du selbst). Der Hinweis „das Foto liegt in Fotos ganz oben“ stand schon da, bevor das Foto gesichert war; jetzt: „Der Tipp sichert das Foto in Fotos und öffnet Vinted.“ Rest: Wechselst du nach dem Teilen die Plattform, leert die App die Zwischenablage, der Hinweis spricht aber weiter vom „kopierten Text“ (`ItemResultView.swift`, Karte nach der Übergabe). Und: Scheitert das Sichern des Fotos, öffnet der Knopf die Plattform trotzdem ohne Meldung. |
| **Blätter deckend, Titel nie abgeschnitten, Entscheidendes vor der Haupttaste** | teilweise | Die festen Leisten im Ergebnis und bei „Angebot prüfen“ sind deckend. Lücke 1: Hinter der Menüleiste scheint die Liste durch („Dunkles Sakko“, `Wiederwert-3-start.jpg`); die Menüleiste gehört dem Kern. Lücke 2: Im Stapel-Bild ist der Abschnittstitel „In Wiederwert fertig, bei der Plattform ergänzen“ von der Menüleiste angeschnitten (`Wiederwert-3-stapel-bei-plattform.jpg`). Lücke 3: Im Ergebnis steht über dem Knopf in kleiner Schrift, was noch fehlt und was du bestätigst, auf zwei bis fünf Zeilen (`Wiederwert-4-ergebnis.jpg`); das ist vollständig, aber eng. |
| **Prüfung an Bildfolgen echter Aufgaben** | Lücke | Es gibt eine Bildfolge vom 28.11. (`docs/qualitaet/Wiederwert/hauptablauf.md`), aber von einem älteren Stand (Knöpfe und Preis-Schritt sind seither anders) und nur für eine Aufgabe. Die 40 Belegbilder sind Einzelbilder mit vorbereiteten Zuständen, keine Folgen. Nötig: lückenlose Folgen mit demselben Datenbestand für die Aufgaben in Abschnitt 2, Punkt 3. |
| **Getrennte CI-Läufe** | erfüllt | Bauen und Testen laufen ohne Fotos; Fotos nur auf Abruf mit „[fotos]“ in der Nachricht (`.github/workflows/ci.yml:101–107`). Zurzeit baut die CI wegen der Pause nur GainPlate (`scripts/aktive_apps.txt`); für einen Wiederwert-Bau muss der Inhaber die Pause aufheben. |
| **Bezahlte Tests nur nach Gesamtplan** | Lücke (klein, nur Papier) | Für Wiederwert gibt es keinen Plan mit Zweck, Anzahl, Summe und festem Ende. Bisher ausgegeben laut Messberichten: rund 0,50 € (`docs/qualitaet/Wiederwert/messung-2026-11-29.md`, `ki-lauf-2026-11-29.md`). Vorschlag in Abschnitt 2, Punkt 2. |
| **Signatur-Moment** (Leitfaden Abschnitt 6) | Lücke (mittel) | Das eigene Foto steht im Ergebnis klein (104 × 138 Punkte) und in der Liste als Miniatur. Es gibt keinen einen, besonders gut gemachten Moment. Naheliegend: das fertige Inserat als „Karte“, die beim Ablegen sichtbar in den Stapel wandert. Das ist ein Umbau, kein Text. |
| **Schutz-Ansichten filtern überall** | nicht anwendbar | Wiederwert hat keine Schutzfälle wie GainPlate. Das Gegenstück ist die Belegregel (kein Material, keine Marke ohne Beleg in jeder Ausgabe); sie ist umgesetzt und getestet (`Tests/ExportCasesTests.swift`). |
| **Messen nur an Fällen mit bekannter Wahrheit, Modellwahl einmal** | teilweise | Verdeckter Satz vorhanden (zuletzt 26 von 28, 1 Sperrfehler, seither behoben, aber nicht neu gemessen; `SOLL.md`, „Stand bei der Pause“). Der Lauf am Einreich-Stand fehlt. |

## 2. Bis zur Einreichbereitschaft (Pflicht, in dieser Reihenfolge)

| Nr. | Was | Aufwand | Bau nötig? |
| --- | --- | --- | --- |
| 1 | **Bau und Tests für den heutigen Stand grün**, dann neue Bildschirmfotos ansehen. Swift wurde hier nicht übersetzt. Dafür muss die Pause in der CI für Wiederwert aufgehoben werden (Entscheidung des Inhabers). | klein | ja, mit Fotos |
| 2 | **Gesamtplan für bezahlte Tests** aufschreiben: ein verdeckter Lauf am Einreich-Stand (28 Fälle, dreifach, rund 0,50 €), eine Reserve für eine Wiederholung nach einer Korrektur, eine Gegenlese-Runde des zweiten Modells. Vorschlag: 4 € fest, danach Schluss. | klein | nein |
| 3 | **Bildfolgen echter Aufgaben** mit demselben Datenbestand, vom Einstieg bis zum Rücksprung: (a) Teil fotografieren bis geteilt und zurück im Stapel, (b) Teil ohne Preis teilen, Preis bei der Plattform ergänzen, „Ja, ist online“, (c) Verkauf eintragen und in den Einnahmen wiederfinden, (d) Angebot prüfen und unter „Zuletzt geprüft“ wiederfinden, (e) nach drei Gratis-Teilen: Bezahlseite, schließen, Bestand lesen und als Tabelle teilen. | mittel | ja, Lauf „Hauptablauf“ |
| 4 | **Kostengrenze einbauen** (Abschnitt 3): Zähler je Tag und Monat auf dem iPhone, ruhiger Satz statt Kaufhinweis, Wege ohne KI daneben; Neubewertungen und „Angebot prüfen“ zählen mit. In der App allein machbar (wie bei GainPlate vor dem Öffnen der Kamera); sauberer wäre es im Kern. | mittel | ja |
| 5 | **Kern-Wünsche, die das Bild betreffen:** Liste endet über der Menüleiste (nichts scheint durch); Neubewertungen zählen zum Gratis-Kontingent. Zuständig ist der Kern-Strang. | klein bis mittel | ja |
| 6 | **Verdeckter KI-Lauf am Einreich-Stand** (W-11: geprüft wird der ausgegebene Text; kein erfundenes Merkmal, kein verlorener Mangel). Erst nach Punkt 2. | klein | nein, aber KI-Kosten |
| 7 | **Gerätetest Übergabe durch den Inhaber** (W-12, Tabelle in `Apps/Wiederwert/APP.md`): je zwei Teile für Vinted, Kleinanzeigen und eBay. Dabei auch prüfen, ob „Inserat für Vinted teilen“ so stimmt, wie es jetzt heißt, und ob das Sichern des Fotos klappt. | klein für dich, etwa 20 Minuten | TestFlight-Bau |
| 8 | **Zwei Reste aus der Tabelle oben schließen:** Hinweis nach Plattformwechsel (nach dem Teilen) und Meldung, wenn das Foto nicht gesichert werden konnte. | klein | ja |
| 9 | **Navigationskarte** für Wiederwert mit Ebene und Stammplatz je Funktion; dabei entscheiden, ob Preis und Übergabe im Fahrplan nur noch als Verweis auf das Teil stehen. | klein (Karte), mittel (Fahrplan bereinigen) | Karte nein, Bereinigung ja |
| 10 | **Abnahme:** die 30 Fragen des Leitfadens am neuen Stand, Prüfer-Urteil, eine Runde des zweiten Modells, Datenschutzseite mit dem Verantwortlichen, echte Store-Preise, dann das Ja des Inhabers (Messlatte Fassung 3.1 Nr. 11). | mittel | nein |

## 3. Kostenrechnung (wie bei GainPlate)

**Ausgangswerte**

- Eine Auswertung kostet rund 0,57 Cent (`docs/qualitaet/Wiederwert/kennzahlen.md`; in der Messung vom 29.11. 0,52 Cent). Das ist aus gezählten Tokens mit einer Preis-Annahme gerechnet, nicht von der Rechnung des Anbieters abgelesen.
- Nicht gemessen ist, was eine Auswertung mit drei Fotos (Teil, Etikett, Mangel) kostet. Ich rechne zur Sicherheit zusätzlich mit 1 Cent.
- Vom Jahresabo (30,99 €) bleiben nach 19 % Umsatzsteuer und 15 % Apple-Anteil 22,14 € im Jahr, also **1,84 € im Monat**. Vom Monatsabo (4,99 €) bleiben 3,56 € im Monat.

**Was verschiedene Nutzer kosten (Jahresabo, je Monat)**

| Nutzer | Auswertungen im Monat | Kosten bei 0,57 Cent | Anteil am Erlös von 1,84 € |
| --- | --- | --- | --- |
| Üblich: Schrank ausmisten, 20 Teile | 20 | 0,11 € | 6 % |
| Viel: 60 Teile | 60 | 0,34 € | 19 % |
| An der empfohlenen Grenze: 150 Teile | 150 | 0,86 € | 46 % |
| Dieselbe Grenze, alle mit drei Fotos (1 Cent) | 150 | 1,50 € | 81 % |
| Ohne Grenze, 30 Teile an jedem Tag | 900 | 5,13 € | 278 %, also 3,29 € Minus |

Ab **10,8 Auswertungen an jedem Tag** (rund 324 im Monat) macht ein Jahres-Abonnent Minus. Heute gibt es keine Grenze.

**Empfehlung**

- **Abo: höchstens 25 Teile am Tag und 150 im Monat.** Eine reine Tagesgrenze wie bei GainPlate (8 am Tag) passt hier schlecht: Wer ausmistet, fotografiert an einem Nachmittag 20 Teile und dann zwei Wochen keines. 8 am Tag würde genau diesen Kunden bremsen und trotzdem bis zu 240 im Monat erlauben (1,37 €, 74 % des Erlöses). Mit 25 am Tag und 150 im Monat bleibt selbst im teuersten Fall (drei Fotos je Teil) ein Plus von 0,34 € im Monat, im Normalfall von rund 1 €.
- **Test (7 Tage): höchstens 10 Teile am Tag und 30 insgesamt.** Ein Test-Nutzer kostet dann höchstens 17 Cent (30 mal 0,57 Cent), auch wenn er nie zahlt.
- **Ohne Abo:** wie heute 3 Teile, danach keine Auswertung mehr. Neubewertungen sollen mitzählen (heute bis zu 12 Aufrufe statt 3).
- **Gezählt wird jede Auswertung:** neues Teil, „neu bewerten“ und „Angebot prüfen“.
- **An der Grenze** steht ein ruhiger Satz ohne Kaufhinweis („Für heute sind 25 Teile ausgewertet. Morgen geht es weiter. Größe, Preis und Text kannst du weiter selbst ändern.“).
- Vor dem Einbau einmal messen, was eine Auswertung mit drei Fotos wirklich kostet (ein Aufruf, ablesen). Liegt sie über 1 Cent, sinkt die Monatsgrenze auf 120.

## 4. Erstes Update (nach der Veröffentlichung)

| Was | Aufwand | Bau nötig? |
| --- | --- | --- |
| Wege ohne KI: Teil eintippen, Strichcode nur bei Bedarf (liegt fertig in `wiederwert-korb2`, muss eingemischt und geprüft werden) | mittel | ja |
| „Noch einmal so ein Teil“: vorhandenes Teil als Vorlage kopieren, ohne Auswertung | mittel | ja |
| Mehrere Teile pro Foto, Rückfrage mit Zusatzfoto (ebenfalls in `wiederwert-korb2`) | groß | ja |
| Eigene Vergleichswerte je Teil merken; verkauft und angeboten getrennt zeigen (W-A1 voll) | mittel | ja |
| Signatur-Moment: das Inserat als Karte, die beim Ablegen in den Stapel wandert | mittel bis groß | ja |
| Ergebnis ruhiger: Rechnung „Dir bleiben“ und Porto-Quelle auf Wunsch aufklappen; Kopfkarte im Stapel mit höchstens drei Zahlen | mittel | ja |
| Bewegung nach Leitfaden: kein Nachfedern, Zahlen stehen sofort; Prüfung am Gerät mit Zeitlupe | klein bis mittel | ja |
| Am Teil im Stapel nur eine Haupttaste und eine Zeile „Als Nächstes“ statt vier heller Tasten | mittel | ja |
| Saison-Hinweis unter die Arbeitsliste oder als Filter in die Suche | klein | ja |
| Schutz gegen Neuinstallation (Gratis-Teile je Gerät im Vermittler zählen); braucht eine Entscheidung zum Datenblatt, weil der Vermittler heute nichts speichert | mittel | Vermittler |
| Alte, ungenutzte Startseite aufräumen (`HomeView.swift`, mit Verlauf und Schatten, wird nicht mehr angezeigt) | klein | ja |

## 5. Was heute im Code geändert wurde (nicht gebaut)

Dateien: `Apps/Wiederwert/Sources/Views/ItemResultView.swift`, `StackView.swift`, `SellPlanView.swift`, `OtherViews.swift`, beide `Localizable.strings`, `APP.md`, ein Kommentar in `Tests/ResultOrderTests.swift`.

- Violett nur noch für Tasten und Verweise: eigener Preis, Einnahmen-Zahl, „Inserieren für“ im Fahrplan, Marke und Abschnittstitel sind jetzt schwarz oder grau. Die Marke steht nicht mehr in Großbuchstaben.
- Preiswahl im Ergebnis: „Verkäufe ansehen“ und „Ohne Preis weiter“ sind Textzeilen statt gefüllter Flächen. Alle vier Möglichkeiten bleiben da, keine Regel ändert sich.
- Preisfeld am Teil im Stapel ohne Rahmen, wie im Ergebnis.
- Kein Konfetti mehr nach dem Verkauf.
- Texte: Knöpfe nennen, was der Tipp tut („Inserat für Vinted teilen“, „Vinted öffnen“, „Foto sichern und Vinted öffnen“); Bestätigung „Im Stapel abgelegt. Noch nicht online.“; „Im Stapel ablegen und nächstes Teil“; „Unter „Zuletzt geprüft“ merken“; „Abgeschlossen“ statt „Geschafft“; der Satz zum Handeln ist kürzer; zwei Sätze, die einen Wert versprachen („was es einbringt“, „viele ungetragene Teile“), sind ersetzt.
- Nicht angefasst: Belegregel, Preis-Herkunft, Zustände im Stapel, Zählung der Gratis-Teile, Datenblatt, der Satz `q.welcome.b3`.
