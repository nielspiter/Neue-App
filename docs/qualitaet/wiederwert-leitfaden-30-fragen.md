# Wiederwert: die 30 Fragen des Leitfadens am Code-Stand

Stand 3.12.2026. Pflicht Nr. 10 aus `wiederwert-luecken-2026-12-03.md`, vorbereitet ohne Bau. Fragen aus
`docs/design/PREMIUM_LEITFADEN.md` (Fassung 2, Abschnitt 8, Schleifen-Zweig). Das ist eine Selbstauskunft am Code, kein
Urteil: Für die Freigabe zählt nur das Urteil des Prüfers an den neuen Bildern.

## Kurzfassung

1. Am Code-Stand sind **10 von 30 Fragen mit Ja** beantwortet, **13 mit Nein**, **7 sind erst nach dem Bau oder am Gerät prüfbar**. Bestanden ist der Leitfaden mit 30 Ja; unter 26 gilt er als nicht erfüllt.
2. Von den fünf Sperrpunkten (4, 6, 7, 8, 29) sind zwei Ja (4, 7), einer ist Nein (8) und zwei sind offen (6, 29).
3. Die wichtigste neue Lücke ist Frage 8: Wer das Ergebnis mit „Schließen“ verlässt, bevor er teilt, verliert es ohne Rückfrage; das Gratis-Teil ist dann trotzdem verbraucht. Das braucht eine Entscheidung (Vorschlag unten).
4. Die meisten Nein liegen im Aussehen (Fragen 14 bis 17, 19) und kommen zum Teil aus dem Kern: Rand 20 statt 16, mehr als vier Schriftgrößen, Schatten auf Karten.
5. Heute direkt behoben: fünf kleine Fehler (Liste am Ende). Nichts davon ist gebaut.

Lesart der Spalte „Stand“: **Ja** und **Nein** gelten für den Code. „Bild fehlt“ heißt: Der Code spricht dafür, der Beleg
entsteht erst mit dem Bau. **Offen** heißt: ohne Bau oder Gerät nicht zu beantworten. Bilder mit Namen `Wiederwert-…`
sind vom Bau df532d9e, also vor den Änderungen vom 3.12.

## Kernablauf

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Beantwortet der Startbildschirm seine Frage ohne Scrollen? | Ja | „2 Teile brauchen dich“ steht ganz oben und öffnet das erste offene Teil (`StackView.swift:207`, Bild `Wiederwert-3-start.jpg`). |
| 2 | Kernhandlung von jedem Hauptbildschirm einen Tipp entfernt und die einzige farbige Taste dort? | Nein | Ein Tipp: ja, die Kamera ist die Mitteltaste auf allen vier Reitern (`RootView.swift:34`). Einzige farbige Taste: nicht auf „Angebot prüfen“, dort ist „Foto oder Screenshot wählen“ ebenfalls gefüllt (`BargainView.swift:23`, Bild `Wiederwert-4-angebot.jpg`). |
| 3 | Vom Foto bis zum gespeicherten Eintrag höchstens drei Handlungen? | Ja, Bild fehlt | Kamera-Taste, Auslöser, fester Knopf: Der Knopf legt das Teil ab und öffnet das Teilen-Menü (`ItemResultView.swift`, `handOver`). Die Messung vom 28.11. zählte 4 bis 5 Tipper bis Vinted im Teilen-Menü gewählt ist; abgelegt ist das Teil beim dritten. Nach dem Bau mit Folge 10 nachzählen. |
| 4 | Kann man vor dem Speichern den gezählten Wert nennen? **Sperrpunkt** | Ja | Über dem festen Knopf steht „Du bestätigst: … · Preis 30 €“ (`ItemResultView.swift:404` und `:378`), der Preis steht mit Herkunft in der Karte „Preis“. Vor einer Preiswahl gibt es keinen Einzelpreis, der Knopf heißt dann „Inserat ohne Preis teilen“. |
| 5 | Erscheint nach dem Speichern genau dieser Eintrag an seinem Ort, mit „Rückgängig“? | Nein | Der Eintrag erscheint im Stapel, und oben steht „Im Stapel abgelegt. Noch nicht online.“ Ein „Rückgängig“ gibt es nicht. Löschen geht nur über Teil › Fahrplan › Menü › „Teil löschen“ (`SellPlanView.swift:68`). |
| 6 | Erzeugt ein Doppeltipp genau einen Eintrag, und ist er nach Neustart genau einmal da? **Sperrpunkt** | Offen | Der Code legt je Ergebnis höchstens ein Teil an (`ItemResultView.swift:895`). Ein Test oder Bild dazu fehlt. Nach dem Bau: Doppeltipp auf den festen Knopf, App beenden, Stapel zählen. |
| 7 | Wirken Korrektur und Löschen überall gleich? **Sperrpunkt** | Ja, Bild fehlt | Es gibt eine Quelle: das gespeicherte Teil. Stapel, Fahrplan, Einnahmen und Tabelle lesen daraus (`StackView.swift:11`, `OtherViews.swift`, `Selling.csv`). Ein Widget gibt es nicht. Beleg nach dem Bau: Folge 12 (Verkauf erscheint in Einnahmen und Stapel). |
| 8 | Bleibt bei Netzfehler, Abbruch und Hintergrund der Entwurf erhalten? **Sperrpunkt** | Nein | Netzfehler: Die Fehlerseite des Kerns behält das Foto und bietet „Noch einmal“ (`ScanFlow.swift:402`). Abbruch: „Schließen“ im Ergebnis vor dem Teilen verwirft die Auswertung ohne Rückfrage (`ItemResultView.swift:98`); das Gratis-Teil ist gezählt. Hintergrund: Der Stand bleibt, solange die App läuft; beendet das iPhone sie, ist ein nicht abgelegtes Ergebnis weg. |
| 9 | Bleibt bei verweigerter Kamera ein anderer Weg erreichbar? | Ja, Bild fehlt | Der Kern zeigt den Hinweis mit Weg in die Einstellungen und die Foto-Auswahl aus der Mediathek (`CaptureView.swift:148` und `:280`). Ein Bild dieses Zustands fehlt. |
| 10 | Lässt sich ein früherer Eintrag mit einem Tipp übernehmen und anpassen? | Nein | Es gibt nur den Preis „Wie letzter Verkauf“ (`ItemResultView.swift:744`). „Noch einmal so ein Teil“ fehlt (steht im ersten Update). |
| 11 | Nennt jede „noch nicht“-Stelle den Grund und den nächsten Schritt? | Ja | Gesperrte Schritte: „Bestätige zuerst die Angaben …“ (`StackView.swift:712`). Fehlende Angabe: „Bei Vinted noch ergänzen: Preis“. Grenze erreicht: Satz mit „Zum Stapel“. Neu: Plattform gewechselt und Foto nicht gesichert sagen jetzt, was fehlt und was hilft. Rest: Kurve und Monatsbalken der Einnahmen erscheinen erst ab zwei Verkäufen, ohne das zu sagen. |
| 12 | Bleibt Fehlendes „nicht erfasst“ und eine einzelne Messung ein Punkt ohne Trend? | Ja | Kurve erst ab zwei Verkäufen, Monatsbalken erst ab zwei Monaten (`OtherViews.swift:164` und `:169`). Ein Teil ohne Preis zählt nicht als 0 € in der Summe. |
| 13 | Zählt nichts Geplantes oder Vorgeschlagenes ohne Bestätigung? | Ja | Die Summe im Stapel zählt nur selbst gesetzte Preise (`Selling.swift:606`); „Bisher eingenommen“ nur eingetragene Verkäufe. Die Orientierung zählt nie. |

## System

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 14 | Höchstens eine vollflächige Akzent-Taste je Ansicht, kein Verlauf, kein Leuchten? | Nein | Ergebnis: ja, ein fester Knopf. Teil im Stapel: eine Haupttaste (`StackView.swift:621`) und bis zu vier hell gefüllte Tasten darunter (`:427`, `:649`, `:795`, `:804`). Angebot prüfen: zwei gefüllte Tasten. Fahrplan: Der aktive Schritt leuchtet im Kern (`Roadmap.swift:255`). |
| 15 | Alle Texte in den vier Rollen, Einheit an jeder Zahl? | Nein | Einheit: ja. Rollen: Es gibt eigene Größen daneben, zum Beispiel 26 (Preis im Ergebnis), 30 (Zahlen im Stapel-Kopf), 40 (Einnahmen), 52 und 34 (Verkauf eintragen). |
| 16 | Gemeinsame Kante mit den Abständen 16, 8, 12, 24? | Nein | Außenrand ist in allen Hauptansichten 20 (`padding(.horizontal, 20)` in `Sources/Views`), Abstände 18, 14 und 10. In sich einheitlich, aber nicht die Startwerte des Leitfadens. Eine Umstellung betrifft jedes Bild. |
| 17 | Höchstens drei Eckenradien, keine Schatten auf Listen? | Nein | Radien: der des Kerns für Karten, dazu 10, 12, 5 und 22 (Teilen-Karte). Schatten: Die Karten des Kerns tragen einen (`Components.swift:44`), ebenso die Meldung „… kopiert“ im Fahrplan (`SellPlanView.swift:90`). |
| 18 | Sind Zustände im Graustufenbild unterscheidbar? | Ja, Bild fehlt | Jeder Stand trägt ein Wort und ein Symbol, Orange ist nie das einzige Zeichen (`StackView.swift:82` bis `:85`, Zeilen mit „Preis festlegen“, „Bei Vinted ergänzen“). Ein Graustufenbild wurde nicht erzeugt. |
| 19 | Erkennt man dasselbe Teil von Ergebnis zu Liste am gleichen Bildausschnitt? | Nein | Ergebnis 104 × 138 (`ItemResultView.swift:579`), Liste im Verhältnis 1 zu 1,25 (`SellPlanView.swift:550`): fast, aber nicht derselbe Ausschnitt. Das Foto im Ergebnis ist außerdem klein, der Leitfaden will es groß. |
| 20 | Trägt jedes Diagramm Messgröße und Zeitraum am Wert, mit sichtbaren Lücken? | Offen | Kurve mit Titel und Untertitel, Monatsbalken mit Betrag und Monat (`OtherViews.swift:169` bis `:190`, `EarningsExtras.swift`). Ob Monate ohne Verkauf als Lücke sichtbar sind, zeigt erst ein Bild mit mehreren Monaten. |

## Feinschliff

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 21 | Druckreaktion am ältesten iPhone höchstens 0,1 Sekunde? | Offen | Nur am Gerät mit Zeitlupe messbar. |
| 22 | Bleibt das Foto bei langer Auswertung stehen, ohne dass etwas springt? | Offen | Der Analyse-Moment gehört dem Kern. Beleg: Bildfolge mit verzögerter Antwort nach dem Bau. |
| 23 | Genau ein Signatur-Moment, auch im Fehlerfall? | Nein | Es gibt keinen (Lücken-Bericht: „Lücke (mittel)“; Vorschlag dort: das Inserat als Karte, die in den Stapel wandert). |
| 24 | Entfallen bei „Bewegung reduzieren“ alle räumlichen Übergänge? | Nein | Die App fragt die Einstellung nirgends ab. Eigene räumliche Bewegung hat nur die Meldung „… kopiert“ im Fahrplan (von unten); die Übergänge des Analyse-Moments liegen im Kern. |
| 25 | Sind leer, Laden, Fehler und ohne Netz je Kernansicht gestaltet und belegt? | Nein | Gestaltet: leerer Stapel (`StackView.swift:76`), leeres „Angebot prüfen“ (`BargainView.swift:32`), Fehlerseite des Kerns. Belegt ist davon kaum etwas: Es gibt kein Bild vom leeren Stapel, von der Fehlerseite und von „ohne Netz“. |
| 26 | Größte Schrift lesbar und erreichbar, Kernablauf mit VoiceOver bedienbar? | Offen | Bilder mit großer Schrift gibt es für Start, Ergebnis, Orientierung und Bezahlseite (vor den Änderungen). Der Rundgang fand 0 Knöpfe ohne Beschriftung. Mit VoiceOver bedient hat den Ablauf niemand. |
| 27 | Kontrast mindestens 4,5:1 hell und dunkel, Tippflächen 44 × 44? | Nein | Der Rundgang vom 28.11. zählt 3 Kontrast-Verstöße (`Wiederwert/kennzahlen.md`), seither nicht neu gemessen. Tippflächen: Die Schritte „Einzeln übergeben“ waren 40 hoch, heute auf 44 gesetzt; kleine Textknöpfe wie „Ändern“ sind nicht geprüft. |
| 28 | Ergebnis ohne vollständigen Plan möglich, Kamera-Frage erst beim Auslöser? | Ja | Nach der Begrüßung kommt sofort das erste Foto, es gibt keine Plan-Seite (`WiederwertApp.swift:24`). Die Kamera fragt erst, wenn sie geöffnet wird (Kern). |
| 29 | Zeigt die Bezahlseite Preis, Zeitraum, erste Abbuchung und was ohne Abo bleibt, deckungsgleich mit dem Systemdialog? **Sperrpunkt** | Offen | Die Seite liest Preis, Testzeit und Abbuchungstag aus dem Apple-Angebot (`APP.md`, Zeile „Abos“). Deckungsgleich mit dem Systemdialog ist nur am Gerät mit echten Store-Preisen prüfbar. |
| 30 | Zeigen die ersten drei Store-Bilder den echten Kernablauf mit den Worten der App? | Offen | Die Store-Bilder entstehen aus den neuen Bildschirmfotos (`STORE.md`, anderer Strang). |

## Zählung

| | Anzahl | Fragen |
| --- | --- | --- |
| Ja | 10 | 1, 3, 4, 7, 9, 11, 12, 13, 18, 28 (davon 3, 7, 9, 18 noch ohne Bild) |
| Nein | 13 | 2, 5, 8, 10, 14, 15, 16, 17, 19, 23, 24, 25, 27 |
| Offen bis Bau oder Gerät | 7 | 6, 20, 21, 22, 26, 29, 30 |

Selbst wenn alle offenen Fragen mit Ja ausgehen, sind es 17 von 30. Für „teilweise erfüllt“ (26) müssen mindestens neun
der dreizehn Nein behoben werden.

## Was aus den Nein folgt, nach Gewicht

| Rang | Frage | Was nötig ist | Aufwand | Wer |
| --- | --- | --- | --- | --- |
| 1 | 8 (Sperrpunkt) | Entscheidung: Beim „Schließen“ eines brauchbaren Ergebnisses das Teil im Stapel ablegen (Stand „Angaben prüfen“) und das mit „Im Stapel abgelegt“ bestätigen. Empfehlung: ja, weil die Auswertung bezahlt und gezählt ist. Andere Möglichkeit: Rückfrage „Verwerfen oder ablegen?“. | klein | App, nach dem Ja des Inhabers |
| 2 | 5 | „Rückgängig“ in der Karte „Im Stapel abgelegt“ (löscht genau dieses Teil) und „Teil löschen“ als Wischgeste im Stapel. | klein | App |
| 3 | 14 | Am Teil im Stapel nur eine Haupttaste und eine Zeile „Als Nächstes“; auf „Angebot prüfen“ die obere Taste ruhig. | mittel | App |
| 4 | 2 | Folgt aus Rang 3 (Angebot prüfen). | klein | App |
| 5 | 25 | Bilder für leeren Stapel, Fehlerseite und „ohne Netz“ in `screenshots.txt` aufnehmen; braucht Startschalter im Kern für die Fehlerseite. | klein bis mittel | App und Kern |
| 6 | 27 | Rundgang neu laufen lassen, die drei Kontrast-Stellen beheben, Textknöpfe auf 44 Höhe bringen. | klein | App, Test-Strang |
| 7 | 24 | „Bewegung reduzieren“ abfragen: Meldung nur überblenden. | klein | App und Kern |
| 8 | 19, 23 | Foto im Ergebnis groß, derselbe Ausschnitt in der Liste; daraus der Signatur-Moment. | mittel bis groß | App |
| 9 | 15, 16, 17 | Schriftrollen, Abstände, Radien und Schatten nach Leitfaden. Betrifft den Kern und jedes Bild. | groß | Kern-Strang |
| 10 | 10 | „Noch einmal so ein Teil“. | mittel | App, erstes Update |

## Heute direkt behoben (im Code, nicht gebaut)

| Was | Wo | Frage |
| --- | --- | --- |
| Hinweis nach Plattformwechsel spricht nicht mehr vom „kopierten Text“, sondern sagt, dass der Text für die neue Plattform noch nicht kopiert ist, mit dem Knopf „Inserat für … teilen“. | `ItemResultView.swift`, Karte nach dem Teilen; Regel in `AfterShare.swift` | 11 |
| Foto nicht gesichert: Die Plattform öffnet sich nicht mehr still. Die Karte sagt, dass das Foto fehlt, und bietet „… ohne Foto öffnen“. | wie oben | 8, 11 |
| Tippfläche der Schritte „Titel kopieren“, „Text kopieren“, „Foto sichern“, „… öffnen“ von 40 auf 44. | `StackView.swift:772` | 27 |
| Teilen-Karte: Marke nicht mehr in Großbuchstaben und nicht mehr violett. | `ItemResultView.swift`, `ShareCard` | 14, Verbotsliste |
| Fahrplan: vor „online“ steht „Dein Preis … · Vinted“ statt „Inseriert für … bei Vinted“. | `SellPlanView.swift`, `headerDetail` | 4, Ton |
| Bewegung: Wertwechsel ohne Nachfedern (0,18 Sekunden), Meldung 0,28 Sekunden; die Einnahmen-Zahl steht sofort, nur der Ring läuft. | `SellPlanView.swift`, `StackView.swift:147`, `OtherViews.swift:98` | Bewegungsregeln B-4 und Stufe C |
| Ruhe: Rechnung, Porto-Quelle und andere Plattformen im Ergebnis hinter einer angekündigten Zeile. | `ItemResultView.swift`, `chosenPrice` | Lücke „Ruhe“ |
