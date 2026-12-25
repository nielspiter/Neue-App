# Wiederwert: die 30 Fragen des Leitfadens am Code-Stand

Stand 3.12.2026 (nachgeführt 4.12.), zweite Fassung nach dem Umbau „Leitfaden“ (Zweig `wt-q-leitfaden`). Pflicht Nr. 10 aus
`wiederwert-luecken-2026-12-03.md`. Fragen aus `docs/design/PREMIUM_LEITFADEN.md` (Fassung 2, Abschnitt 8,
Schleifen-Zweig). Das ist eine Selbstauskunft am Code, kein Urteil: Für die Freigabe zählt nur das Urteil des Prüfers
an den neuen Bildern. Swift wurde hier nicht übersetzt; der Umbau ist ungebaut und ohne Bild.

## Kurzfassung

00. Nachtrag 4.12. (Zweig `wt-r-leitfaden2`, ungebaut, Tests ungelaufen): Frage 6 hat jetzt einen Test (`ResultSave`, Doppeltipp = ein Teil), Frage 20 ein Bildschirmfoto mit Monaten ohne Verkauf (`16a`, Schalter `-shotMonths YES`), Frage 27 eine Kontrastrechnung mit behobenen App-Verstößen (Tabelle unten), Frage 26 Bildzeilen in größter Schrift (`16b` bis `16d`) und ausgeblendete Schmuck-Symbole. Neuer Stand: **25 Ja (6, 20, 27 neu, alle „Bild fehlt“), 0 Nein, 5 offen (21, 22, 26, 29, 30).** Für „bestanden“ (30) fehlen die fünf offenen; für „teilweise erfüllt“ (26 Ja) fehlt nur noch eine davon, am ehesten 26 (Bilder ansehen, VoiceOver-Rundgang) oder 30 (Store-Bilder). Die ehrliche Lesart: Alle drei neuen Ja stützen sich auf Code, Test oder Rechnung, nicht auf ein gesehenes Bild.
0a. Nachtrag 4.12. früh: Bilder 16a–16e und 17a–17e liegen vor (c61c83a2, CI grün). Größte Schrift ist für Ergebnis, Preis und Stapel belegt; die Stapel-Zahlen stehen dabei untereinander statt mitten im Wort getrennt. Frage 26 bleibt offen, bis jemand den Ablauf mit VoiceOver bedient hat (am iPhone, mit dem TestFlight-Test). Stand: **25 Ja, 0 Nein, 5 offen.** Für 26 reicht ein Ja bei 26 (VoiceOver) oder 29 (Bezahlseite am Gerät), beides fällt in den Gerätetest.
0. Nachtrag 3.12. abends: Der Kern-Schub (vw10q6 115c5cb3, ruhiger Fahrplan, Textrollen der Kern-Bausteine, Bewegung reduzieren im Analyse-Ablauf, Startschalter für Fehlerseite und ohne Netz) ist eingemischt und gebaut (e4wcma effd9850, CI grün). Damit wechseln 14, 15, 24 und 25 von Nein auf Ja (25 mit Bildern 15a–15e, die anderen „Ja, Bild fehlt“ bis zur nächsten vollen Fotorunde). Neuer Stand: **22 Ja, 1 Nein (27, Kontrast nicht neu gemessen), 7 offen.** Für 26 fehlen noch vier: Kontrast messen (27) und drei der offenen Punkte belegen (6, 20, 26 lassen sich am Simulator zeigen).
1. Vorher (Code-Stand): **18 von 30 Fragen mit Ja** beantwortet (vorher 10), **5 mit Nein** (vorher 13), **7 sind erst nach dem Bau oder am Gerät prüfbar**. Bestanden ist der Leitfaden mit 30 Ja; unter 26 gilt er als nicht erfüllt.
2. Von den 18 Ja haben 12 noch kein Bild (3, 7, 9, 18 wie bisher; neu 2, 5, 8, 10, 16, 17, 19, 23). Sie gelten erst, wenn der Bau grün ist und die Bilder es zeigen.
3. Von den fünf Sperrpunkten (4, 6, 7, 8, 29) sind jetzt drei Ja (4, 7, 8; die 8 nur am Code), zwei sind offen (6, 29).
4. Von den fünf verbleibenden Nein liegen drei nur noch im Kern (14, 15, 24), eines braucht einen Startschalter im Kern (25), eines eine neue Messung (27).
5. Selbst wenn alle offenen Fragen mit Ja ausgehen, sind es 25 von 30. Für „teilweise erfüllt“ (26) muss mindestens ein Kern-Wunsch dazukommen (Liste am Ende).

Lesart der Spalte „Stand“: **Ja** und **Nein** gelten für den Code. „Bild fehlt“ heißt: Der Code spricht dafür, der Beleg
entsteht erst mit dem Bau. **Offen** heißt: ohne Bau oder Gerät nicht zu beantworten. Bilder mit Namen `Wiederwert-…`
sind vom Bau df532d9e, also vor den Änderungen vom 3.12. Zeilennummern gelten für den Stand dieses Zweigs.

## Kernablauf

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 1 | Beantwortet der Startbildschirm seine Frage ohne Scrollen? | Ja | „2 Teile brauchen dich“ steht ganz oben und öffnet das erste offene Teil (`StackView.swift:228`, Bild `Wiederwert-3-start.jpg`). |
| 2 | Kernhandlung von jedem Hauptbildschirm einen Tipp entfernt und die einzige farbige Taste dort? | Ja, Bild fehlt | Ein Tipp: die Kamera ist die Mitteltaste auf allen vier Reitern (`RootView.swift:34`). Einzige farbige Taste: „Foto oder Screenshot wählen“ auf „Angebot prüfen“ ist jetzt eine ruhige Zeile (`BargainView.swift:23`), der große Knopf im leeren Stapel ist neutral, die Schritt-Nummern und das Symbol dort sind grau. Lesart wie bisher: Auf den vier Reitern ist die Kamera die eine Akzent-Taste; in einer Detailansicht (Teil, Fahrplan) ist es deren Haupttaste. Die Menüleiste mit der Kamera bleibt dort sichtbar (Kern); ob der Prüfer das als zweite Akzent-Taste wertet, zeigt erst das Bild. |
| 3 | Vom Foto bis zum gespeicherten Eintrag höchstens drei Handlungen? | Ja, Bild fehlt | Kamera-Taste, Auslöser, fester Knopf: Der Knopf legt das Teil ab und öffnet das Teilen-Menü (`ItemResultView.swift`, `handOver`). Die Messung vom 28.11. zählte 4 bis 5 Tipper bis Vinted im Teilen-Menü gewählt ist; abgelegt ist das Teil beim dritten. Nach dem Bau mit Folge 10 nachzählen. |
| 4 | Kann man vor dem Speichern den gezählten Wert nennen? **Sperrpunkt** | Ja | Über dem festen Knopf steht „Du bestätigst: … · Preis 30 €“ (`ItemResultView.swift:434` und `:463`), der Preis steht mit Herkunft in der Karte „Preis“. Vor einer Preiswahl gibt es keinen Einzelpreis, der Knopf heißt dann „Inserat ohne Preis teilen“. |
| 5 | Erscheint nach dem Speichern genau dieser Eintrag an seinem Ort, mit „Rückgängig“? | Ja, Bild fehlt | Die Bestätigung „Im Stapel abgelegt. Noch nicht online.“ trägt jetzt „Rückgängig“ (`ItemResultView.swift`, `openPlatformCard` und `undoHandover`): Das Teil wird wieder entfernt, Preiswahl und Haken stehen wie vor dem Ablegen, darunter steht „Wieder aus dem Stapel genommen. Die Auswertung bleibt gezählt.“ Rückgängig gibt es, bis das Teil als online bestätigt ist (`ResultUndo`, getestet). Im Stapel löscht ein langer Druck auf die Zeile das Teil nach Rückfrage (`StackView.swift`, Kontextmenü). Grenze: Nach „Schließen › Im Stapel ablegen“ und nach „Im Stapel ablegen und nächstes Teil“ gibt es kein „Rückgängig“ an Ort und Stelle (die Ansicht ist dann zu), nur das Löschen im Stapel. |
| 6 | Erzeugt ein Doppeltipp genau einen Eintrag, und ist er nach Neustart genau einmal da? **Sperrpunkt** | Ja, Bild fehlt (Test, ungelaufen) | Die Anlege-Logik ist als `ResultSave.store` herausgezogen (`ResultFlow.swift`, Verhalten unverändert; `ItemResultView.saveOnly` ruft sie auf und hat zusätzlich die Sperre `savedItem == nil`). Test `testDoubleTapStoresExactlyOneItem` (`Tests/ResultFlowTests.swift`) ruft sie zweimal auf einem Speicher nur im Arbeitsspeicher auf und zählt genau 1; ein frischer Zugriff auf denselben Speicher („Neustart“) findet das Teil genau einmal. Der Test ist geschrieben, aber noch nicht gelaufen (kein Mac); ein echter Neustart am Gerät ist damit nicht gezeigt. Dazu: Eine Sicherung beim Verlassen der App wird durch eine Neubewertung derselben Aufnahme ersetzt statt verdoppelt (`ResultDrafts`, getestet). Alt und unverändert: Wer nach dem Teilen „Ändern“ nutzt, bekommt nach der Neubewertung ein zweites Teil. |
| 7 | Wirken Korrektur und Löschen überall gleich? **Sperrpunkt** | Ja, Bild fehlt | Es gibt eine Quelle: das gespeicherte Teil. Stapel, Fahrplan, Einnahmen und Tabelle lesen daraus (`StackView.swift:12`, `OtherViews.swift`, `Selling.csv`). Ein Widget gibt es nicht. Beleg nach dem Bau: Folge 12 (Verkauf erscheint in Einnahmen und Stapel). |
| 8 | Bleibt bei Netzfehler, Abbruch und Hintergrund der Entwurf erhalten? **Sperrpunkt** | Ja, Bild fehlt | Netzfehler: Die Fehlerseite des Kerns behält das Foto und bietet „Noch einmal“ (`ScanFlow.swift:402`). Abbruch: „Schließen“ fragt nach (ablegen oder verwerfen, `ResultClose.shouldAsk`). Hintergrund: Verlässt der Verkäufer die App mit einem brauchbaren, nicht abgelegten Ergebnis, legt die App es im Stapel ab, Stand „Angaben prüfen“, und sagt das bei der Rückkehr (`ItemResultView.swift:396`, `ResultClose.shouldKeepOnBackground`, getestet). Nicht gesichert wird ein Beispiel-Ergebnis und ein Teil, das gerade bewusst rückgängig gemacht wurde. Rest: eine halb getippte Größe oder ein halb getippter Preis; die laufende Auswertung im Hintergrund gehört dem Kern. Am Gerät prüfen: App wechseln, App beenden, Stapel ansehen. |
| 9 | Bleibt bei verweigerter Kamera ein anderer Weg erreichbar? | Ja, Bild fehlt | Der Kern zeigt den Hinweis mit Weg in die Einstellungen und die Foto-Auswahl aus der Mediathek (`CaptureView.swift:148` und `:280`). Ein Bild dieses Zustands fehlt. |
| 10 | Lässt sich ein früherer Eintrag mit einem Tipp übernehmen und anpassen? | Ja, Bild fehlt | Am Teil im Stapel steht „Noch einmal so ein Teil“ (`StackView.swift:459`): ein Tipp öffnet die Kamera, im nächsten Ergebnis sind Plattform, Paketgröße mit „Versand inklusive“ und Verkaufstempo des Vorbilds vorbelegt, eine Zeile sagt „Übernommen von …“, alles bleibt änderbar (`RepeatTemplate`, getestet). Die Vorlage gilt für eine Foto-Runde und endet mit dem Schließen der Kamera. Grenze, ehrlich: Art, Zustand und Preis werden nicht übernommen, sie kommen aus dem neuen Foto; die Vorlage geht auch nicht an die KI (das Datenblatt bleibt unverändert). Ob dem Prüfer das als „übernehmen“ reicht, ist offen. Daneben wie bisher der Preis „Wie letzter Verkauf“. |
| 11 | Nennt jede „noch nicht“-Stelle den Grund und den nächsten Schritt? | Ja | Gesperrte Schritte: „Bestätige zuerst die Angaben …“ (`StackView.swift:749`). Fehlende Angabe: „Bei Vinted noch ergänzen: Preis“. Grenze erreicht: Satz mit „Zum Stapel“. Plattform gewechselt und Foto nicht gesichert sagen, was fehlt und was hilft. Rest: Kurve und Monatsbalken der Einnahmen erscheinen erst ab zwei Verkäufen, ohne das zu sagen. |
| 12 | Bleibt Fehlendes „nicht erfasst“ und eine einzelne Messung ein Punkt ohne Trend? | Ja | Kurve erst ab zwei Verkäufen, Monatsbalken erst ab zwei Monaten (`OtherViews.swift:108` und `:113`). Ein Teil ohne Preis zählt nicht als 0 € in der Summe. |
| 13 | Zählt nichts Geplantes oder Vorgeschlagenes ohne Bestätigung? | Ja | Die Summe im Stapel zählt nur selbst gesetzte Preise (`Selling.swift:606`); „Bisher eingenommen“ nur eingetragene Verkäufe. Die Orientierung zählt nie. |

## System

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 14 | Höchstens eine vollflächige Akzent-Taste je Ansicht, kein Verlauf, kein Leuchten? | Ja, Bild fehlt (Kern-Schub e4wcma effd9850) | App-eigen erledigt: Die App nutzt die strenge Gestaltung des Kerns (`Recipe.swift`, `system = .premium`): Haupttaste einfarbig ohne Federn, Nebentasten neutral statt hell-violett. Teil im Stapel: eine Haupttaste (`StackView.swift:660`), darunter eine Gruppe „Als Nächstes“ mit ruhigen Zeilen; „Ja, ist online“ ist ein Textknopf. Angebot prüfen: keine gefüllte Taste mehr. Fahrplan: Die Plattform-Wahl zeigt Haken und Rand statt gefüllter Akzentfläche. Früher als „Rest im Kern“ offen: Der aktive Fahrplan-Schritt leuchtet und trägt einen Verlauf (`Roadmap.swift:244` bis `:255`), die Kamera-Taste der Menüleiste trägt einen farbigen Schatten (`TabShell.swift`). ; im Kern-Schub erledigt (Beleg erst am neuen Bildsatz). |
| 15 | Alle Texte in den vier Rollen, Einheit an jeder Zahl? | Ja, Bild fehlt (Kern-Schub e4wcma effd9850) | Einheit: ja. App-eigene Texte liegen jetzt in vier Größen: Titel 34 fett (Fragen in Blättern), Kennzahl 32 halbfett (`textRole(.figure)`: Preis, Zahlen im Stapel-Kopf, Einnahmen, Verkauf eintragen), Inhalt 17 (betont halbfett), Zusatz 13 normal. Eigene Punktgrößen (26, 30, 40, 52, 34, 28, 22) gibt es nicht mehr. Ausnahme: die Teilen-Karte (ein exportiertes Bild, keine Ansicht). Früher als „Rest im Kern“ offen, auf denselben Bildern sichtbar: Abschnittstitel 20, Angaben-Marken 15, Kennzahl-Kacheln 22 und 12, Fahrplan, Ergänzen-Blatt, Menüleiste. ; im Kern-Schub erledigt (Beleg erst am neuen Bildsatz). |
| 16 | Gemeinsame Kante mit den Abständen 16, 8, 12, 24? | Ja, Bild fehlt | Außenrand und Kartenpolster sind in allen App-Ansichten 16 (vorher 20, 18 und 14), Abstände 8, 12 und 16, Rand in Blättern 24; innerhalb eines Textblocks 4. Listenzeilen 12. Rest im Kern: Kennzahl-Kacheln mit Polster 14, Marken mit 12 und 7. Betrifft jedes Bild, deshalb erst mit dem neuen Bildsatz belegt. |
| 17 | Höchstens drei Eckenradien, keine Schatten auf Listen? | Ja, Bild fehlt | Radien: Karten und großes Foto 16, Tasten und Eingabefelder 12, kleine Bilder und Balken 8; 10, 5 und 22 gibt es nicht mehr. Schatten: Die Meldung „… kopiert“ im Fahrplan hat keinen mehr (feine Linie, `SellPlanView.swift:92`). Berichtigung der ersten Fassung: Die Karten des Kerns tragen bei Wiederwert keinen Schatten, weil die App gefüllte Flächen nutzt (`Recipe.swift`, `surface: .filled`; der Schatten in `Components.swift:44` gilt nur für `.elevated`). Die alte, nie gezeigte Startseite mit Schatten und Verlauf ist gelöscht (`HomeView.swift`). Rest: Marken des Kerns sind Kapseln; die Menüleiste trägt einen Schatten (keine Liste). |
| 18 | Sind Zustände im Graustufenbild unterscheidbar? | Ja, Bild fehlt | Jeder Stand trägt ein Wort und ein Symbol, Orange ist nie das einzige Zeichen (Abschnittstitel und Zeilen in `StackView.swift`: „Preis festlegen“, „Bei Vinted ergänzen“). Die offene Zeile ist nicht mehr zusätzlich halbfett (Rolle „Zusatz“ ist 13 normal); Wort und Farbe bleiben. Ein Graustufenbild wurde nicht erzeugt. |
| 19 | Erkennt man dasselbe Teil von Ergebnis zu Liste am gleichen Bildausschnitt? | Ja, Bild fehlt | Ein Seitenverhältnis für alle Stellen (`ItemPhoto.aspect` = 1 zu 1,25, mittig beschnitten): Ergebnis 128 × 160 (vorher 104 × 138), Liste, Teil, Fahrplan, Einnahmen, „Angebot prüfen“ und die Karte auf dem Stapel (`ItemResultView.swift:687`, `SellPlanView.swift:560`). Das Foto im Ergebnis ist größer, aber kein Vollbild wie beim Teller-Etikett von GainPlate. |
| 20 | Trägt jedes Diagramm Messgröße und Zeitraum am Wert, mit sichtbaren Lücken? | Ja, Bild fehlt | Kurve mit Titel und Untertitel (Stufenkurve: zwischen zwei Verkäufen bleibt sie waagerecht, nichts wird erfunden). Monatsbalken (`OtherViews.swift`): Es werden immer die letzten 6 Monate gezeichnet, ein Monat ohne Verkauf bleibt als Lücke stehen (kleiner grauer Stummel, kein Betrag, Monatsname darunter), nichts wird übersprungen; für VoiceOver sagt die Spalte jetzt „<Monat>: Kein Verkauf“ (`months.none`). Die Monatsbalken erscheinen erst, wenn mindestens zwei Monate Verkäufe haben. Beleg vorbereitet: `16a-einnahmen-monate` und `16e-einnahmen-monate-dunkel` (Schalter `-shotMonths YES`: Verkäufe vor 4, 2 und 0 Monaten, Lücken dazwischen; `TaskScreenshots.swift`) und `-shotScrollTo months`. Bild noch nicht aufgenommen. |

## Feinschliff

| Nr. | Frage | Stand | Beleg |
| --- | --- | --- | --- |
| 21 | Druckreaktion am ältesten iPhone höchstens 0,1 Sekunde? | Offen | Nur am Gerät mit Zeitlupe messbar. |
| 22 | Bleibt das Foto bei langer Auswertung stehen, ohne dass etwas springt? | Offen | Der Analyse-Moment gehört dem Kern. Beleg: Bildfolge mit verzögerter Antwort nach dem Bau. |
| 23 | Genau ein Signatur-Moment, auch im Fehlerfall? | Ja, Bild fehlt | Beim Ablegen wandert das Foto des Teils als kleine Karte aus dem Kopf des Ergebnisses auf einen Stapel in der Bestätigung „Im Stapel abgelegt“ (`StackDropMark.swift`, `StackDrop`): eine Bewegung, 0,28 Sekunden, ohne Nachfedern. Es ist die einzige eigene räumliche Bewegung der App. Fehlerfall: Liegt das Teil im Stapel, steht die Karte auf dem Stapel, auch wenn die Bewegung ausfällt; lässt sich nichts ablegen, erscheint keine Bestätigung. Belegt erst mit Bild 10e und einer Bildfolge der Bewegung; ob sie ruhig genug ist, entscheidet das Gerät. |
| 24 | Entfallen bei „Bewegung reduzieren“ alle räumlichen Übergänge? | Ja, Bild fehlt (Kern-Schub e4wcma effd9850) | App-eigen erledigt: Die Meldung „… kopiert“ blendet dann nur über (`SellPlanView.swift:95`), der Signatur-Moment ebenfalls (`StackDrop.start(reduceMotion:)`, getestet). Andere eigene räumliche Bewegung hat die App nicht. Früher als „Rest im Kern“ offen: Die Übergänge des Analyse-Ablaufs (von unten, mit Feder, `ScanFlow.swift:392` und `:411`) und der Ring in den Einnahmen (Feder) fragen die Einstellung nicht ab. ; im Kern-Schub erledigt (Beleg erst am neuen Bildsatz). |
| 25 | Sind leer, Laden, Fehler und ohne Netz je Kernansicht gestaltet und belegt? | Ja (Bilder 15a bis 15e vorbereitet, Schalter des Kerns vorhanden) | Gestaltet: leerer Stapel, leeres „Angebot prüfen“, Einnahmen ohne Verkauf, Fehlerseite des Kerns. Vorbereitet: drei neue Zeilen für die leeren Zustände (`screenshots.txt`, 15a bis 15c, Schalter `-shotEmpty YES`). Es fehlt: ein Startschalter im Kern für die Fehlerseite und „ohne Netz“ (als auskommentierte Zeilen 15d und 15e vorgemerkt). Bilder gibt es noch keine. |
| 26 | Größte Schrift lesbar und erreichbar, Kernablauf mit VoiceOver bedienbar? | Offen | Neu vorbereitet in der größten Stufe der Bedienungshilfen (`AccessibilityXXXL`): `16b-ergebnis-groesste-schrift`, `16c-ergebnis-preis-groesste-schrift`, `16d-stapel-groesste-schrift` (dazu die älteren Bilder in Stufe AccessibilityM, vor dem Umbau). Bilder noch nicht aufgenommen, also nicht angesehen. VoiceOver: Jeder eigene Knopf der App hat ein Textwort (alle `Button` haben ein `Label` oder `Text`; der einzige Knopf nur mit Symbol, das Menü im Fahrplan, hat `accessibilityLabel(T("plan.more"))`); reine Schmuck-Symbole und Fotos in Knöpfen und Karten sind jetzt für VoiceOver ausgeblendet, damit nicht Symbolnamen vorgelesen werden. Mit VoiceOver bedient hat den Ablauf niemand; deshalb bleibt die Frage offen. |
| 27 | Kontrast mindestens 4,5:1 hell und dunkel, Tippflächen 44 × 44? | Ja, Bild fehlt (nur App-eigene Farben) | Gerechnet mit `docs/qualitaet/wiederwert-kontrast.py` (WCAG 2.x, Tabelle unten). App-eigene Verstöße, jetzt behoben (`Views/Tone.swift`): Zweittext hell (System-Grau 3,3 bis 3,4:1, jetzt `Color.quietText` 5,1 bis 5,7:1; ersetzt `.foregroundStyle(.secondary)` in allen App-Ansichten), Grün hell (2,2:1, jetzt `goodText`), Rot hell (3,6:1, jetzt `badText`), Schrift auf der Haupttaste dunkel (Weiß auf dem vom Kern aufgehellten Akzent nur 3,1:1, jetzt Schwarz über `onAccent` in `Recipe.swift`), Orange-Zeichen im Urteilskasten. Akzent #5B3DF5 und „offen“-Orange waren schon in Ordnung. Tippflächen am Code: Textknöpfe, aufklappbare Zeilen, Haken-Zeilen und helle Tasten im Preis-Schritt mindestens 44 hoch (`Quiet.swift`, `tapTarget`). Nicht geprüft: die kleine System-Auswahl „Original / freigestellt“, die Bausteine des Kerns (dort stehen auch `.secondary` und feste Weiß-Schrift, z. B. Kamera-Ansicht) und gemessen am Bild ist nichts. Der Rundgang vom 28.11. zählte 3 Verstöße, ohne Stellen zu nennen; ob es dieselben sind, zeigt erst ein neuer Rundgang. |
| 28 | Ergebnis ohne vollständigen Plan möglich, Kamera-Frage erst beim Auslöser? | Ja | Nach der Begrüßung kommt sofort das erste Foto, es gibt keine Plan-Seite (`WiederwertApp.swift:24`). Die Kamera fragt erst, wenn sie geöffnet wird (Kern). |
| 29 | Zeigt die Bezahlseite Preis, Zeitraum, erste Abbuchung und was ohne Abo bleibt, deckungsgleich mit dem Systemdialog? **Sperrpunkt** | Offen | Die Seite liest Preis, Testzeit und Abbuchungstag aus dem Apple-Angebot (`APP.md`, Zeile „Abos“). Deckungsgleich mit dem Systemdialog ist nur am Gerät mit echten Store-Preisen prüfbar. |
| 30 | Zeigen die ersten drei Store-Bilder den echten Kernablauf mit den Worten der App? | Offen | Die Store-Bilder entstehen aus den neuen Bildschirmfotos (`STORE.md`, anderer Strang). |

## Zählung

Stand 4.12. (nachgeführt, ungebaut):

| | Anzahl | Fragen |
| --- | --- | --- |
| Ja | 25 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 23, 24, 25, 27, 28 |
| Nein | 0 | – |
| Offen bis Bau oder Gerät | 5 | 21, 22, 26, 29, 30 |

Ehrlich gelesen: Kein Ja stützt sich auf ein Bild des heutigen Stands. Sie stützen sich auf Code, Test (ungelaufen), Rechnung oder ältere Bilder (Bau df532d9e, vor dem 3.12.). „Ja, Bild fehlt“ heißt genau das; wer streng zählt, wertet nur Fragen mit gesehenem neuem Bild.

Davor (3.12. abends): 22 Ja, 1 Nein (27), 7 offen. Neu Ja am 4.12.: 6 (Test), 20 (Code und Bildzeile), 27 (Rechnung und Behebung). Von der Vorfassung: 10 Ja, 13 Nein, 7 offen.

## Kontrast der App-eigenen Farben (Frage 27)

Gerechnet nach WCAG 2.x mit `docs/qualitaet/wiederwert-kontrast.py` (Formel: relative Helligkeit, (heller + 0,05) / (dunkler + 0,05)). Gründe: weiß (#FFFFFF) als Karte hell, #F2F2F7 als Seitengrund hell, #1C1C1E als Karte dunkel, #000000 als Seitengrund dunkel. Der Kern hellt den Akzent in der dunklen Ansicht auf Helligkeit 0,26 auf (`Theme.readableInDarkMode`), das ist mitgerechnet. Systemfarben mit den iOS-17-Werten. „Soll“ 4,5:1 für Text, 3:1 für Zeichen. Nichts davon ist am Gerät nachgemessen.

| Farbe | Ansicht | Vorher | Nachher | Grund | Soll |
| --- | --- | --- | --- | --- | --- |
| Akzent #5B3DF5 als Text/Textknopf (Karte) | hell | unverändert | #5B3DF5: 6.12:1 ok | #FFFFFF | 4.5:1 |
| Akzent als Text (Seitengrund) | hell | unverändert | #5B3DF5: 5.49:1 ok | #F2F2F7 | 4.5:1 |
| Akzent, vom Kern aufgehellt (Karte) | dunkel | unverändert | #9481F8: 5.47:1 ok | #1C1C1E | 4.5:1 |
| Akzent, aufgehellt (Seitengrund) | dunkel | unverändert | #9481F8: 6.75:1 ok | #000000 | 4.5:1 |
| Haupttaste: Schrift auf Akzent | hell | unverändert | #FFFFFF: 6.12:1 ok | #5B3DF5 | 4.5:1 |
| Haupttaste: Schrift auf aufgehelltem Akzent | dunkel | #FFFFFF: 3.11:1 (zu schwach) | #000000: 6.75:1 ok | #9481F8 | 4.5:1 |
| „Offen“-Orange `openText` (Karte) | hell | unverändert | #A84A00: 5.76:1 ok | #FFFFFF | 4.5:1 |
| „Offen“-Orange (Seitengrund) | hell | unverändert | #A84A00: 5.16:1 ok | #F2F2F7 | 4.5:1 |
| „Offen“-Orange (Karte) | dunkel | unverändert | #FFB240: 9.47:1 ok | #1C1C1E | 4.5:1 |
| „Offen“-Orange (Seitengrund) | dunkel | unverändert | #FFB240: 11.69:1 ok | #000000 | 4.5:1 |
| Zweittext (Karte) | hell | #8A8A8E: 3.44:1 (zu schwach) | #66666B: 5.71:1 ok | #FFFFFF | 4.5:1 |
| Zweittext (Seitengrund) | hell | #85858B: 3.29:1 (zu schwach) | #66666B: 5.12:1 ok | #F2F2F7 | 4.5:1 |
| Zweittext (Karte) | dunkel | unverändert | #98989F: 5.94:1 ok | #1C1C1E | 4.5:1 |
| Zweittext (Seitengrund) | dunkel | unverändert | #8D8D93: 6.36:1 ok | #000000 | 4.5:1 |
| Grün als Text/Zeichen („geschafft“, „günstig“, Haken) | hell | #34C759: 2.22:1 (zu schwach) | #1A692E: 6.77:1 ok | #FFFFFF | 4.5:1 |
| Grün als Text/Zeichen | dunkel | #30D158: 8.42:1  | #30D159: 8.42:1 ok | #1C1C1E | 4.5:1 |
| Rot als Text („zu teuer“) | hell | #FF3B30: 3.55:1 (zu schwach) | #B2261F: 6.58:1 ok | #FFFFFF | 4.5:1 |
| Rot als Text | dunkel | #FF453A: 4.99:1  | #FF6B61: 6.10:1 ok | #1C1C1E | 4.5:1 |
| Orange-Zeichen im Urteilskasten `VerdictCard` | hell | #FF9500: 2.02:1 (zu schwach) | #A84A00: 5.31:1 ok | #FFF4E6 | 3:1 |
| Teilen-Karte: Marke, Schwarz 60 % | beide | unverändert | #666666: 5.74:1 ok | #FFFFFF | 4.5:1 |
| Teilen-Karte: Mängel und Spanne, Schwarz 75 % | beide | unverändert | #404040: 10.37:1 ok | #FFFFFF | 4.5:1 |
| Teilen-Karte: „Wiederwert“ in Akzent | beide | unverändert | #5B3DF5: 6.12:1 ok | #FFFFFF | 4.5:1 |

Offen bei Frage 27: die Farben des Kerns (`.secondary` und feste Weiß-Schrift in den Kern-Ansichten) sind nur gelesen, nicht gerechnet; Änderungen dort liegen außerhalb dieser App.

## Was aus den verbleibenden Nein folgt, nach Gewicht

(Stand 3.12., überholt: Alle fünf sind seither Ja; die Tabelle bleibt als Verlauf stehen.)

| Rang | Frage | Was nötig ist | Aufwand | Wer |
| --- | --- | --- | --- | --- |
| 1 | 27 | Rundgang neu laufen lassen, die drei Kontrast-Stellen benennen und beheben; Tippflächen am Bild nachmessen. | klein | Test-Strang, danach App |
| 2 | 25 | Startschalter im Kern für die Fehlerseite und „ohne Netz“; dann Zeilen 15d und 15e einschalten und alle 15er-Bilder aufnehmen. | klein | Kern, danach App |
| 3 | 24 | Im Kern „Bewegung reduzieren“ abfragen: Übergänge des Analyse-Ablaufs nur überblenden, Ring ohne Feder. | klein | Kern |
| 4 | 14 | Im Kern für die strenge Gestaltung: aktiver Fahrplan-Schritt ohne Verlauf und Leuchten, Kamera-Taste der Menüleiste ohne farbigen Schatten. | klein | Kern |
| 5 | 15 | Im Kern für die strenge Gestaltung: Abschnittstitel, Marken, Kennzahl-Kacheln, Fahrplan und Ergänzen-Blatt in den vier Rollen. | mittel | Kern |

## Kern-Wünsche aus diesem Umbau (nicht in der App lösbar)

| Wunsch | Stelle im Kern | Frage |
| --- | --- | --- |
| Aktiver Fahrplan-Schritt ohne Verlauf und Leuchten, wenn `theme.system == .premium` | `Components/Roadmap.swift:244` bis `:255` | 14 |
| Kamera-Taste und Menüleiste „dock“ ohne farbigen Schatten bei strenger Gestaltung | `Shell/TabShell.swift:111`, `:125`, `:274` bis `:329` | 14, 17 |
| Menüleiste in Detailansichten ausblendbar oder Kamera dort ruhig, damit je Ansicht eine Akzent-Taste bleibt | `Shell/TabShell.swift` | 2, 14 |
| `SectionHeader`, `Chip`, `StatTile`, `InfoPill`, `EmptyStateView`, Fahrplan und Ergänzen-Blatt in den vier Textrollen; Marke ohne Akzent-Tönung | `Design/Components.swift`, `Components/Roadmap.swift` | 15 |
| `Card` mit Standard-Polster 16 statt 18 bei strenger Gestaltung; `StatTile` mit Polster 16 | `Design/Components.swift:9`, `:151` | 16 |
| „Bewegung reduzieren“ im Analyse-Ablauf (Übergänge nur überblenden) und im Ring (keine Feder) | `Capture/ScanFlow.swift:392`, `:411`, `Design/Components.swift` (`ProgressRing`) | 24 |
| Startschalter für Bildschirmfotos der Fehlerseite und von „ohne Netz“ (Vorschlag `-shotScanError offline` und `server`) | `Capture/ScanFlow.swift`, `AI/AnalysisClient.swift` | 25 |
| Laufende Auswertung beim Wechsel in den Hintergrund: Foto behalten und bei der Rückkehr fortsetzen oder „Noch einmal“ anbieten | `Capture/ScanFlow.swift` | 8 |
| Neubewertung nach dem Ablegen soll das abgelegte Teil ersetzen können (Kennung der Aufnahme ist schon da) | `Capture/ScanFlow.swift`, App `ItemResultView.swift` | 6 |

## Umbau „Leitfaden“ vom 3.12. (im Code, nicht gebaut)

| Was | Wo | Frage |
| --- | --- | --- |
| Strenge Gestaltung des Kerns eingeschaltet: Haupttaste einfarbig mit Radius 12, Nebentasten neutral. | `Sources/Recipe.swift` | 14, 17 |
| „Angebot prüfen“: obere Taste als ruhige Zeile, Symbol und Schritt-Nummern grau. Leerer Stapel: großer Knopf neutral. | `BargainView.swift`, `StackView.swift` | 2, 14 |
| Teil im Stapel: Gruppe „Als Nächstes“ mit ruhigen Zeilen statt heller Tasten; „Ja, ist online“ als Textknopf. | `StackView.swift`, `Quiet.swift` | 14 |
| „Rückgängig“ an der Bestätigung; „Teil löschen“ per langem Druck im Stapel. | `ItemResultView.swift`, `StackView.swift`, `ResultFlow.swift` | 5 |
| Sicherung im Stapel beim Verlassen der App, mit Hinweis bei der Rückkehr. | `ItemResultView.swift`, `ResultFlow.swift`, `RootView.swift` | 8, 6 |
| „Noch einmal so ein Teil“: Plattform, Versand und Tempo für das nächste Foto. | `StackView.swift`, `ItemResultView.swift`, `RootView.swift`, `ResultFlow.swift` | 10 |
| Vier Textrollen, Außenrand 16, Abstände 8/12/16/24, Radien 16/12/8, Meldung ohne Schatten, alte Startseite gelöscht. | alle Dateien in `Sources/Views` | 15, 16, 17 |
| Ein Bildausschnitt (1 zu 1,25), Foto im Ergebnis 128 × 160. | `ResultFlow.swift` (`ItemPhoto`), `ItemResultView.swift`, `SellPlanView.swift` | 19 |
| Signatur-Moment: Foto wandert als Karte auf den Stapel. | `StackDropMark.swift`, `ResultFlow.swift` (`StackDrop`) | 23 |
| „Bewegung reduzieren“ an beiden eigenen Bewegungen. | `SellPlanView.swift`, `StackDropMark.swift` | 24 |
| Leere Zustände für Bildschirmfotos (15a bis 15c), Schalter `-shotEmpty YES`. | `screenshots.txt`, `TaskScreenshots.swift` | 25 |
| Tippflächen 44 an Textknöpfen, aufklappbaren Zeilen und hellen Tasten. | `Quiet.swift` und die Ansichten | 27 |
| Tests für die neue Logik. | `Tests/ResultFlowTests.swift` | 5, 8, 10, 19, 23, 24 |

## Davor am 3.12. direkt behoben (im Code, nicht gebaut)

| Was | Wo | Frage |
| --- | --- | --- |
| Hinweis nach Plattformwechsel spricht nicht mehr vom „kopierten Text“, sondern sagt, dass der Text für die neue Plattform noch nicht kopiert ist, mit dem Knopf „Inserat für … teilen“. | `ItemResultView.swift`, Karte nach dem Teilen; Regel in `AfterShare.swift` | 11 |
| Foto nicht gesichert: Die Plattform öffnet sich nicht mehr still. Die Karte sagt, dass das Foto fehlt, und bietet „… ohne Foto öffnen“. | wie oben | 8, 11 |
| Tippfläche der Schritte „Titel kopieren“, „Text kopieren“, „Foto sichern“, „… öffnen“ von 40 auf 44. | `StackView.swift:772` | 27 |
| Teilen-Karte: Marke nicht mehr in Großbuchstaben und nicht mehr violett. | `ItemResultView.swift`, `ShareCard` | 14, Verbotsliste |
| Fahrplan: vor „online“ steht „Dein Preis … · Vinted“ statt „Inseriert für … bei Vinted“. | `SellPlanView.swift`, `headerDetail` | 4, Ton |
| Bewegung: Wertwechsel ohne Nachfedern (0,18 Sekunden), Meldung 0,28 Sekunden; die Einnahmen-Zahl steht sofort, nur der Ring läuft. | `SellPlanView.swift`, `StackView.swift:147`, `OtherViews.swift:98` | Bewegungsregeln B-4 und Stufe C |
| Ruhe: Rechnung, Porto-Quelle und andere Plattformen im Ergebnis hinter einer angekündigten Zeile. | `ItemResultView.swift`, `chosenPrice` | Lücke „Ruhe“ |
