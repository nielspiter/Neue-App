# Soll-Tabelle: Handfest

Stand 2026-11-30 · erzeugt aus `daten/Handfest.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Schaden in der Wohnung fotografieren: Was ist das, wie dringend, was kostet der Handwerker etwa, kann ich es selbst, ist das Angebot in Ordnung (für Mieter und Eigentümer)

Fast alle „Foto zu Kosten“-Apps sind für Handwerker gebaut, die damit Angebote schreiben; für Bewohner gibt es nur winzige Apps ohne nennenswerte Bewertungen. Verglichen wird deshalb mit den nächstähnlichen Apps: der einzigen eingeführten deutschen App mit dem gründlichsten Ablauf (BauSmart, Hauptvorlage, eigentlich für Betriebe), dem nächsten Verwandten für Bewohner (Toolbox, USA, klein), der deutschen App, die Angebote prüft (BauBudget, klein), dem größten deutschen Vermittler (MyHammer) und der größten Kosten-App (SimplyWise, für Betriebe). Weil es keinen direkten, eingeführten Konkurrenten gibt, zählt der Nischen-Zusatznutzen besonders: neutral, Spanne statt Scheinpreis, Hilfen für Mieter. Noten der kleinen Apps stammen fast nur aus Store-Text und Store-Fotos.

**Unser Preis:** Monat 6,99 €, Jahr 39,99 €, 7 Tage kostenlos, dazu 2 Gratis-Einschätzungen · **Geprüfte Punktzahl:** 56,4 von 100 (unabhängiger Prüfer, 28.11.), seither nicht neu geprüft; nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| BauSmart | Deutschland | 4,8 Sterne (106 DE) | 7,99, 17,99 und 44,99 €; Zusatz-Schätzungen 2,99–9,99 € | Hauptvorlage: Rückfragen, Positionen, lokale Preise |
| Toolbox | USA | 5,0 Sterne (7 USA) | keine Käufe gemeldet | Nächster Verwandter: Ursache, Kosten, Sicherheitsstufe |
| BauBudget | Deutschland | 5,0 Sterne (1 DE) | 29,99 € für 6 Monate | Angebot Posten für Posten prüfen |
| MyHammer | Deutschland | 4,6 Sterne (7.139 DE), geschrieben 4,2 | gratis für Auftraggeber | Größter deutscher Vermittler |
| SimplyWise | USA | 4,8 Sterne (43.564 USA), geschrieben 4,2 | 4,99 bis 299,99 $ | Größte Kosten-App (für Betriebe) |

## Design und Optik

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Antwort als eine ruhige Karte | ●● dunkles Grün, Profi-Werkzeug | ●●● Ursache, Kosten, Farbe in einer Karte | k. A. | k. A. | k. A. | Was ist es, wie dringend, was kostet es oben, Rest darunter | **Teilweise** | Prüfer (28.11.): Ergebnis hat mehr Karten als Toolbox; seither nicht neu geprüft |
| Erscheinungsbild | Nichts verdeckt Inhalte | k. A. | k. A. | k. A. | k. A. | k. A. | Kein schwebender Knopf über Text | **Teilweise** | Prüfer: Knopf verdeckte auf 5 von 11 Fotos Inhalte; Stand seither unbelegt |
| Erscheinungsbild | Sicherheitsstufe in Farbe | k. A. | ●●● „Rot heißt Fachbetrieb“ | k. A. | k. A. | k. A. | Drei Stufen, bei Gefahr Karte „Bitte vom Fachbetrieb“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Einschätzung gratis, ohne Konto und Telefonnummer | k. A. | k. A. | k. A. | ●● gratis, aber viele Anrufe | ● Telefonnummer Pflicht | 2 Gratis-Einschätzungen, kein Konto, keine Nummer | **Umgesetzt** |  |
| Einstieg | Deutsch | ●●● | – | ●●● | ●●● | – | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Überall nutzbar | ●● | – nur USA | ●● | ●● | – nicht im deutschen Store | Ganz Deutschland und Österreich | **Umgesetzt** |  |
| Ablauf | Mehrere Fotos je Schaden | ●● bis 12 Fotos | k. A. | k. A. | k. A. | k. A. | Schadensfoto plus Nahaufnahme und Überblick | **Umgesetzt** | Im Code gesehen: zwei freiwillige Zusatzfotos mit Ansage |
| Ablauf | Zwei Rückfragen zum Antippen | ●●● „Die KI fragt nach“ | k. A. | k. A. | k. A. | k. A. | Umfang und Eile vor dem Foto, überspringbar | **Umgesetzt** | Im Code gesehen: „Zwei kurze Fragen“ vor der Kamera, „Weiter zum Foto“ überspringt |
| Ablauf | Beschreibung sprechen statt tippen | ●● diktieren | ●●● filmen und sprechen | k. A. | k. A. | k. A. | Eigener Mikrofon-Knopf | **Teilweise** | Nur Diktat der Tastatur; eigener Knopf fehlt |
| Ablauf | Video statt Foto | k. A. | ●●● „Film it“ | k. A. | k. A. | k. A. | Kurzes Video (tropft es, wie klingt es) | **Geplant** | Nur als „später“ notiert |
| Ablauf | Wenige Tipper bis zur Schätzung | ● etwa 10–14 | k. A. | k. A. | k. A. | ● Telefonnummer nach vier Seiten | Kamera-Knopf, zwei Antworten, Foto | **Teilweise** | Nicht gemessen |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Erkennt den Schaden richtig | k. A. | ●●● „in 5 Minuten selbst behoben“ | k. A. | k. A. | k. A. | Richtige Art und Dringlichkeit; „Gut erkennbar“ statt „sicher“ | **Teilweise** | Keine Testfotos gegen die KI; Modellwahl vor dem Einreichen |
| Auswertung | Kosten treffen ungefähr | ●● genaue Summe auf den Cent | ●● | k. A. | k. A. | ● „mistake after mistake“ | Spanne, aufgeteilt in Anfahrt, Arbeit, Material | **Teilweise** | Spanne gebaut; Treffer nie mit echten Fällen verglichen |
| Auswertung | Sicherheitsgrenze unabhängig von der KI | k. A. | ●●● | k. A. | k. A. | k. A. | Strom, Gas, Statik, Asbest sperrt die App selbst | **Umgesetzt** |  |
| Auswertung | Wasser läuft heißt dringend | k. A. | k. A. | k. A. | k. A. | k. A. | Mindestens „dringend“, auch wenn die KI es anders sieht | **Umgesetzt** |  |
| Daten | Nur Nötiges verlässt das iPhone | k. A. | k. A. | k. A. | ● Sorge um Daten | k. A. | Foto und Lage, keine persönlichen Angaben; Fälle nur lokal | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Schaden verstehen | Was ist es, wie dringend | k. A. | ●●● | k. A. | k. A. | k. A. | Karte mit Ursache, Dringlichkeit, Stufe | **Umgesetzt** |  |
| Schaden verstehen | Was jetzt sofort zu tun ist | k. A. | ●● | k. A. | k. A. | k. A. | Karte „Jetzt sofort“ | **Umgesetzt** |  |
| Schaden verstehen | Wie sicher ist die Einschätzung | k. A. | k. A. | k. A. | k. A. | k. A. | Sicherheit in Worten statt Prozent | **Umgesetzt** |  |
| Kosten | Kosten als Spanne nach Arbeit, Material, Anfahrt | ●● jede Position, eine Summe | ●● | k. A. | k. A. | ●● | Zwei bis vier Teilposten, jeder als Spanne | **Umgesetzt** |  |
| Kosten | Lage und Preisstand am Ergebnis | ●● Ort oben | k. A. | k. A. | k. A. | k. A. | „Preise für Großstadt, Stand 2026“ | **Umgesetzt** | Im Code gesehen: Zeile mit Preisstand, Lage und Land unter der Schätzung |
| Kosten | Annahmen offenlegen | ●● Umfang je Position | k. A. | ●● | k. A. | k. A. | Karte „Davon gehe ich aus“ | **Teilweise** | Karte gebaut; Ändern per Antippen und neu schätzen fehlt |
| Kosten | Ergebnis per Satz anpassen | ●● „Anpassen per Chat“ | k. A. | k. A. | k. A. | ● Ändern mühsam | „Nimm bessere Fliesen“, Spanne rechnet neu | **Geplant** | Nur als „später“ notiert |
| Kosten | Reparieren oder ersetzen | k. A. | k. A. | k. A. | k. A. | k. A. | Eine Zeile bei Geräten und Armaturen | **Geplant** | Nur als „später“ notiert |
| Angebot | Angebot Posten für Posten prüfen | k. A. | k. A. | ●● Foto oder PDF | k. A. | k. A. | Angebot als Foto, Bildschirmfoto oder PDF; jede Zeile erklärt, Auffälliges markiert, Fehlendes genannt | **Teilweise** | Gebaut; Testfall mit echtem Angebotsfoto fehlt |
| Angebot | Sachliches Urteil statt „Abzocke“ | k. A. | k. A. | k. A. | k. A. | k. A. | „Über der üblichen Spanne“ mit möglichen Gründen | **Umgesetzt** | Im Code geändert: „Deutlich über der üblichen Spanne“ mit Gründen wie Notdienst oder versteckter Schaden |
| Angebot | Mehrere Angebote vergleichen | k. A. | k. A. | k. A. | ●● viele Angebote | k. A. | Angebote nebeneinander, bestes markiert | **Umgesetzt** |  |
| Angebot | Fragen an den Handwerker | k. A. | ●● Diagnose geht mit | ●● offene Rückfragen | k. A. | k. A. | Fragen aus Schaden und Angebot als fertiger Text | **Umgesetzt** |  |
| Selbst machen | Selbst oder Fachbetrieb im Vergleich | k. A. | ●●● | k. A. | k. A. | k. A. | Kosten, Zeit, Schwierigkeit beider Wege | **Umgesetzt** |  |
| Selbst machen | Anleitung, Werkzeug, Teile | k. A. | ●●● Teile mit Preis | k. A. | k. A. | k. A. | Schritte zum Abhaken, Einkaufsliste, „Aufhören, wenn …“ | **Umgesetzt** |  |
| Selbst machen | Rückfrage zu jedem Schritt | k. A. | ●●● „Ask about any step“ | k. A. | k. A. | k. A. | Frage je Schritt | **Geplant** | Wartet auf Nachfragen im Kern |
| Selbst machen | „Hat das geholfen?“ | k. A. | ●● | k. A. | k. A. | k. A. | Nach dem letzten Schritt fragen; wenn nein, Fachbetrieb vorschlagen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Bewusst nicht | Handwerker vermitteln | k. A. | ●● „Find a local pro“ | k. A. | ●● „konfus“, viele Anrufe | k. A. | Bewusst nicht: Neutralität ist der Kaufgrund | **Bewusst nicht** |  |
| Bewusst nicht | Angebote und Rechnungen für Kunden schreiben | ●●● Marge, Briefkopf | k. A. | k. A. | k. A. | ●● | Bewusst nicht: Produkt für Betriebe | **Bewusst nicht** |  |
| Bewusst nicht | Erzeugtes „Nachher“-Bild | k. A. | k. A. | k. A. | k. A. | ●● | Bewusst nicht: weckt Erwartungen, kostet | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verwalten | Alle Fälle gemerkt | ●● Projekt-Liste | ●● „My diagnoses“ | k. A. | k. A. | k. A. | Fälle mit Fahrplan und Fortschritt | **Umgesetzt** |  |
| Verwalten | Projekt als PDF | ●●● PDF oder Word | k. A. | k. A. | k. A. | ●● | PDF mit Foto, Schätzung, Angeboten, Kosten; frei teilen | **Umgesetzt** |  |
| Verwalten | Notizen je Fall | ●● eigener Reiter | k. A. | k. A. | k. A. | k. A. | Eigene Notiz je Fall | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Verwalten | Nach dem Ergebnis ergänzen und neu einschätzen | k. A. | ●● neue Aufnahme anhängen | k. A. | k. A. | k. A. | „Es ist schlimmer als gedacht“: Foto oder Angabe nachreichen | **Geplant** | Im Soll geplant (A11), nicht gebaut |
| Verwalten | Kosten und Fälligkeiten führen | k. A. | k. A. | ●● geplant, ausgegeben, offen | k. A. | k. A. | Was der Fall gekostet hat, offene Rechnung mit Datum | **Teilweise** | Bilanz „gekostet und gespart“ da; Fälligkeiten mit Erinnerung fehlen |
| Verwalten | Firmen merken | k. A. | k. A. | ●● Lieferanten einmal anlegen | k. A. | k. A. | Betrieb einmal anlegen, bei neuem Fall wiederverwenden | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Wiederkommen | Erinnerung an offene Projekte | ●● Mitteilungen | k. A. | k. A. | k. A. | k. A. | Samstags an offene Projekte erinnern, schaltbar | **Umgesetzt** |  |
| Wiederkommen | Saison-Check gegen teure Schäden | k. A. | k. A. | k. A. | k. A. | k. A. | Drei kleine Dinge je Jahreszeit | **Umgesetzt** |  |
| Wiederkommen | Gespart durch Selbermachen | k. A. | k. A. | k. A. | k. A. | k. A. | „Etwa … gespart“ als Spanne, nur bei fertiger Reparatur | **Teilweise** | Nur bei fertiger Reparatur, aber als eine gerundete Zahl mit „etwa“, nicht als Spanne |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 7,99 oder 17,99 € | 0 € | – | 0 € | 4,99–299,99 $ | 6,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Preis | Preis im Jahr | 44,99 € | 0 € | 29,99 € für 6 Monate | 0 € | ? | 39,99 € | **Gebaut, Test offen** | Im Code hinterlegt; Preise bei Apple noch nachsehen |
| Fairness | Kostenlos testen | k. A. | ●●● | k. A. | ●●● | ● | 2 Gratis-Einschätzungen, 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Kein Wochenabo, keine Guthaben-Pakete | ● Zusatz-Pakete | ●●● | ●● | ●●● | ● viele Stufen | Monat und Jahr | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ehrlichkeit | Schätzung, kein verbindlicher Preis | k. A. | k. A. | ●● | k. A. | k. A. | „Alle Preise sind Schätzungen, keine Zusagen“ an Ergebnis und Projekt | **Umgesetzt** |  |
| Ehrlichkeit | Keine Rechtsberatung bei „Wer zahlt?“ | k. A. | k. A. | k. A. | k. A. | k. A. | Allgemeiner Hinweis an der Stelle | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | BauSmart | Toolbox | BauBudget | MyHammer | SimplyWise | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Für Bewohner statt Betriebe | Neutral, und das offen gesagt | ● für Betriebe | ● vermittelt | k. A. | – lebt von Vermittlung | ● für Betriebe | „Handfest vermittelt nicht und verdient nichts an Handwerkern“ | **Umgesetzt** |  |
| Für Bewohner statt Betriebe | Schadensmeldung an den Vermieter | – | – | – | – | – | Fertiger Text mit Foto und „wer zahlt meist“ | **Umgesetzt** |  |
| Für Bewohner statt Betriebe | Spanne statt Summe auf den Cent | ● „22.937,15 €“ | k. A. | k. A. | k. A. | ● | Überall Spannen, auch bei „gespart“ | **Teilweise** | Schätzung und Teilposten als Spannen; „gespart“ ist eine gerundete Einzelzahl |

## Widersprüche und Auswahl

- Genaue Summe mit Positionen (BauSmart, SimplyWise) gegen Ehrlichkeit: Aus einem Foto ist keine Summe auf den Cent ableitbar. Wir zeigen Teilposten als Spannen und legen die Annahmen offen.
- Handwerker vermitteln (Toolbox, MyHammer) gegen Neutralität: Vermittlung bringt Anrufe und Interessenkonflikt. Wir vermitteln nicht und sagen das an jedem Angebotsvergleich.
- Angebots-Werkzeug für Betriebe (BauSmart: Marge, Briefkopf) gegen Sicht des Auftraggebers: Wir übernehmen den Ablauf mit Rückfragen und Positionen, aber prüfen fremde Angebote statt eigene zu schreiben.
