# Gegenlesen: frage-design-zyklus-4

Stand: 2026-12-23 15:14 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zyklus-4-auftrag.md docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-1-begruessung.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-2-plan.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-3-heute.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-4-eintragen.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-5-kalender.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-6-verlauf.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-7-ich.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-8-bezahlseite.jpg docs/qualitaet/gegenlesen/eingabe/calendula/Zyklus-9-heute-dunkel.jpg · geschätzte Kosten: 0.39 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Blindtest

**Gesamturteil: Calendula sieht inzwischen nach einer ernst zu nehmenden iOS-App aus. Nach einer gestalterisch führenden Zyklus-App sieht sie noch nicht aus.** Der Umbau hat eine brauchbare Designsprache geschaffen. Die Schwächen liegen jetzt weniger in der grundsätzlichen Ästhetik als in der Art-Direction, der Informationshierarchie und der Ausarbeitung einzelner Komponenten.

**Kennzeichnung:**

- **[S] Sicher:** unmittelbar auf den Screenshots sichtbar oder rechnerisch überprüfbar.
- **[G] Gedächtnis:** Vergleich mit bekannten Apps und iOS-Gestaltungsrichtlinien, ohne aktuellen Live-Abgleich.
- **[E] Einschätzung:** mein gestalterisches Urteil und meine Verbesserungsvorschläge. Maßangaben sind Zielwerte, keine vorgetäuschten exakten Messungen.

| Frage | Urteil | Begründung |
|---|---|---|
| **(a) Leicht, modern, hochwertig wie eine aktuelle Spitzen-App?** | **Nein.** | Modern und überwiegend leicht: ja. Spitzenqualität: nein. Zu viel erklärender Kleindruck, zu wenig visuelle Führung, uneinheitliche Abstände, teilweise unfertig wirkende Diagramme und problematische Übergänge zur unteren Navigation. |
| **(b) Menschliches Design-Studio statt KI-Standard?** | **Nein.** | Die Gestaltung wirkt kompetent zusammengesetzt, aber zu selten bewusst komponiert. Besonders Begrüßung, Plan und Bezahlseite erinnern an generische, anhand einer Funktionsbeschreibung erzeugte Oberflächen. Heute und Verlauf haben dagegen bereits eine eigene Handschrift. |
| **(c) Zu ähnlich zu Flo?** | **Nein.** | Die sachliche Typografie, die schwarzen Hauptaktionen, das horizontale Zykluslineal und der Verzicht auf großflächige Illustrationen schaffen ausreichend Abstand. Flo ist mir wesentlich emotionaler, farbiger und stärker durch kreisförmige Zyklusdarstellungen geprägt in Erinnerung. [G] |

Die tatsächliche Urheberschaft lässt sich selbstverständlich nicht aus Screenshots bestimmen. Bei (b) bewerte ich den Eindruck.

### Abgleich mit dem eigenen Designstandard

| Vorgabe | Erfüllt? | Befund |
|---|---|---|
| Hell wie Cal AI | Teilweise | Die Grundhelligkeit stimmt. Die visuelle Konzentration und Prägnanz fehlen stellenweise. [E/G] |
| Feine Karten | Überwiegend | Karten angenehm zurückhaltend, Schatten teilweise zu diffus, schwarze Auswahlrahmen dagegen sehr dominant. [S/E] |
| SF Pro | Optisch plausibel | Wirkt nach iOS-Systemschrift; die tatsächlich verwendete Schrift ist anhand der JPEGs nicht sicher feststellbar. |
| Eine Akzentfarbe | Weitgehend | Koralle funktioniert. Das bräunlich verlaufende Begrüßungslogo fällt allerdings aus dem System. |
| Kein KI-Look | Noch nicht | Insbesondere die Kombination aus Häkchenlisten, Symbolkästchen, grauen Erklärungstexten, standardisierten Karten und schwarzen Pillenbuttons wirkt schematisch. |
| Zykluslineal als Markenzeichen | Teilweise | Auf Heute erkennbar, im Kalender weitgehend unterhalb des sichtbaren Nutzbereichs, im Verlauf eher ein gewöhnliches Balkendiagramm. |

**Das wichtigste Problem:** Die App hat ein potenziell gutes Markenzeichen, behandelt es aber wie ein ergänzendes Diagramm. Das müsste genau umgekehrt sein.

---

## 2. Je Bildschirm: Note und drei wichtigste Verbesserungen

**Notenskala:** 1 = Spitzenqualität, 2 = gut, 3 = ordentlich mit deutlichen Schwächen, 4 = überarbeitungsbedürftig, 5 = unbrauchbar.

Alle Noten und Zielwerte sind **[E]**. Ich verwende für SwiftUI **pt statt physischer Pixel**; die gelieferten Bilder sind rund 414 Bildpunkte breit. Die exakte Simulator-Skalierung ist unbekannt. Schriftgrößen als Dynamic-Type-fähige Ausgangswerte verstehen.

### 2.1 Begrüßung — Note 3

**Eindruck:** Der Titel ist gut. Der Rest wirkt wie eine Datenschutz- und Funktionscheckliste mit nachträglich eingesetztem Logo.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | Das braunrote Kalender-im-Kreis-Logo wirkt klein, generisch und farblich fremd. | Durch eine eigens gezeichnete Miniatur des Zykluslineals ersetzen: ca. **240 × 64 pt**, korallene Periodenfläche, feine Achse, Raute, Heute-Markierung und Schraffur. Keine zusätzliche Symbolumrandung. |
| 2 | Vier schwarze Häkchen machen aus der Begrüßung eine Vertragsübersicht. Selbst der medizinische Warnhinweis bekommt ein positives Häkchen. | Drei Nutzenzeilen mit zurückhaltenden, individuell passenden `SF Symbols`, **20 pt**, Koralle. Texte: **„Deine Daten bleiben auf diesem iPhone.“**, **„Sieh, wann deine Periode voraussichtlich beginnt.“**, **„Teile deinen Verlauf bei Bedarf als PDF.“** Warnhinweis separat darunter, ohne Häkchen. |
| 3 | Die vertikale Komposition ist unausgewogen: Inhalt oben, großes Loch unten, Fortschritt isoliert. | „1 von 5“ durch fünf **4 pt** hohe Fortschrittssegmente mit **4 pt** Abstand ersetzen. Horizontal **24 pt** Rand. Inhalt vertikal bewusster verteilen; Hauptbutton **56 pt** hoch, **16 pt** über der unteren Safe Area. |

**Behalten:** „Dein Zyklus. Nur bei dir.“ Das ist einer der wenigen Texte mit echter Markenqualität.

### 2.2 Plan — Note 4

**Eindruck:** Der schwächste reguläre Bildschirm. Er sieht nicht wie ein Plan aus, sondern wie ein Menü mit drei gesperrten Funktionen.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | Drei Karten sind so stark ausgegraut, dass sie deaktiviert oder kostenpflichtig wirken. | Alle vier Schritte lesbar darstellen. Keine Container-`opacity` für zukünftige Schritte. Stattdessen nummerierte Schritte **1–4** an einer vertikalen **1-pt-Linie**, Titel **17 pt Semibold**, Erklärung **15 pt Regular**. |
| 2 | Die wichtigste Erklärung ist sprachlich sperrig und konkurriert mit der eigentlichen Aufgabe. | Titel **„So startest du“**. Darunter: **„Für die erste Schätzung nehmen wir einen 28-Tage-Zyklus und 5 Tage Periode an. Später zählen deine eigenen Einträge.“** Noch besser: Standardwerte direkt dort erklären, wo sie erstmals verwendet werden. |
| 3 | „Los geht's“ sagt nicht, was passiert, und der Button sitzt deutlich höher als auf der Begrüßung. | Primäraktion **„Letzte Periode eintragen“**, direkt zum passenden Datumsauswahlschritt. Sekundär **„Später eintragen“**. Mit `safeAreaInset(edge: .bottom)` dieselbe Position und Höhe wie auf Bildschirm 1. |

Die vier Schritte sollten nur dann als interaktive Karten gestaltet sein, wenn sie tatsächlich einzeln aufrufbar sind. Andernfalls sind es Informationselemente, keine Buttons.

### 2.3 Heute — Note 2

**Eindruck:** Der beste Kandidat für den charakteristischen Calendula-Bildschirm. Gute Zahlenhierarchie, ruhige Fläche, brauchbare Vorhersage. Aber die zentrale Karte erklärt zu viel und visualisiert zu wenig.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | „Beginn voraussichtlich“ ist ohne Kontext unpräzise. Die Karte enthält sechs verschiedene Informationsebenen vor beziehungsweise neben dem Diagramm. | Oben **„Nächste Periode“**, **17 pt Medium**. Darunter **„20.–22. Dez.“**, **40 pt Medium**, dann **„Voraussichtlich in 5–7 Tagen“**, **17 pt**. Dauer und Datengrundlage unter das Lineal: **„Etwa 5 Tage · Basis: 5 Zyklen“**. Details über Informationstaste. |
| 2 | Das Markenzeichen ist zu klein. Vier Legendenzeilen bekommen mehr Raum als die eigentliche Visualisierung. | Lineal auf **88–104 pt Gesamthöhe** ausbauen. Periodenband **12 pt**, Fruchtbarkeitslinie **3 pt**, Heute-Strich **32 pt**, Raute **10 × 10 pt**. Legende auf zunächst zwei kompakte Zeilen reduzieren; weitere Erläuterung über **„Zeichen erklären“**. |
| 3 | „+ Heute eintragen“ und das schwebende Plus konkurrieren unmittelbar miteinander. Darunter verschwindet „Letzte Einträge“ im Navigationsverlauf. | Auf Heute nur **eine** dominante Eintragsaktion. Entweder das globale Plus auf diesem Tab ausblenden oder die große Aktion durch eine kompakte Tagesstatuszeile ersetzen. Unteren Inhaltsabstand an die tatsächlich gemessene Tabbarhöhe koppeln. |

**Nicht einfach noch eine Karte ergänzen.** Der Bildschirm braucht bessere Gewichtung, nicht mehr Inhalt.

### 2.4 Eintragen — Note 3

**Eindruck:** Funktional plausibel, aber optisch ein Formular aus sehr vielen gleichartigen Umriss-Pillen. Hier fehlt am deutlichsten die Liebe zum eigentlichen Nutzungsvorgang.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | Blutungsstärke steht als unstrukturierte Folge von Chips über zwei Zeilen. Die wichtigste Eingabe der App ist optisch nicht besonders ausgezeichnet. | Eigene Blutungsauswahl mit fünf klar erkennbaren Optionen und abgestuften Tropfensymbolen: **Keine / Schmierblutung / Leicht / Mittel / Stark**. Bei Standardtextgröße fünf gleich breite Auswahlflächen, mindestens **56 pt** hoch. Bei großen Schriftgrößen adaptives Raster. |
| 2 | Zahlreiche sehr dünne Umrandungen, wechselnde Zeilenlängen und die allein stehende Stimmung „Stimmungsschwankungen“ erzeugen Unruhe. | Chips mit **44 pt Mindesthöhe**, **12–14 pt** horizontalem Innenabstand, **8 pt** Zeilenabstand, schwach gefülltem neutralem Hintergrund statt kaum sichtbarer Kontur. Ausgewählt: helle Korallfläche, dunkle Korallschrift und Häkchen. |
| 3 | Der deaktivierte Button „Eintrag speichern · noch nichts angekreuzt“ ist grau, zweizeilig und erklärt einen Zustand im Aktionslabel. | Button immer **„Speichern“**, **56 pt** hoch. Leerzustand separat als **„Wähle mindestens einen Eintrag aus.“** oberhalb des Buttons. `safeAreaInset` mit deckendem Hintergrund und **12 pt** Abstand zum letzten sichtbaren Inhalt. |

Zusätzlich wichtig für die Logik: „Nichts davon“ muss alle anderen Auswahlen der betreffenden Gruppe aufheben und umgekehrt. Ob das bereits passiert, ist nicht sichtbar.

### 2.5 Kalender — Note 3

**Eindruck:** Übersichtlich auf den ersten Blick. Bei genauerem Hinsehen ist die Zuordnung der schmalen Linien zu den Kalendertagen unnötig anstrengend.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | Die Perioden- und Fruchtbarkeitsbänder liegen optisch zwischen zwei Wochen. Das erfordert Interpretation. | Jede Tageszelle als festes Layout mit **56–60 pt Höhe**: Zahl zentriert oben, Markierungsband **6–8 pt** darunter, Eintragspunkt in eigener Position. Zusammenhängende Bänder innerhalb der jeweiligen Wochenzeile zeichnen. |
| 2 | Die umfangreiche Legende verdrängt das eigentliche Markenzeichen und die Informationen zum ausgewählten Tag. | Legende auf eine kompakte Zeile **„Periode · Prognose · Fruchtbare Tage“** plus `info.circle` reduzieren. Vollständige Zeichenerklärung im Sheet. Ziel: **mindestens 55–70 pt** Platz gewinnen. |
| 3 | Das Zykluslineal der Tageskarte wird bereits im Ausgangszustand vom unteren Navigationsbereich optisch verschluckt. | Tageskarte direkt unter das Monatsraster setzen, **16 pt** Innenabstand, Lineal **64–76 pt** hoch. Legende gegebenenfalls erst darunter. Karte und Tabbar müssen visuell getrennt sein. |

Außerdem sollte der ausgewählte Tag nicht ausschließlich durch denselben schwarzen Kreis dargestellt werden wie der heutige Tag. **Heute und Auswahl müssen zwei unterscheidbare Zustände sein.**

### 2.6 Verlauf — Note 2

**Eindruck:** Neben Heute der stärkste Bildschirm. Die große Kennzahl und der Vergleich mehrerer Zyklen passen zur sachlichen Positionierung. Die Diagrammsemantik ist allerdings noch nicht ausgereift.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | „Ø 29 Tage“ ist groß und prägnant, aber die nachfolgende Datenbeschreibung ist ein zusammenhängender Textblock mit unschönem Zeilenumbruch. | Über der Zahl **„Durchschnittliche Zykluslänge“**, **15 pt Secondary**. Darunter drei sauber getrennte Angaben: **„28–30 Tage“**, **„5 Zyklen“**, **„Ø 5 Tage Periode“**. Erklärung zum laufenden Zyklus in eine Informationstaste verschieben. |
| 2 | Das Diagramm zeigt unerklärte graue senkrechte Striche. Die laufende Zeile scheint zudem eine andere horizontale Skalierung zu verwenden. | Alle Zeilen über dieselbe `GeometryReader`-/`Canvas`-Skala zeichnen. Feste Datumsspalte **76 pt**, feste Wertespalte **76 pt**, gemeinsamer Diagrammbereich. Falls die Linie den Durchschnitt zeigt: **eine** durchgehende gestrichelte Referenzlinie mit **„Ø 29“** beschriften. |
| 3 | „Periode · Länge in Tagen“ über zwei Zeilen und „läuft · 24“ wirken wie interne Datenfeldbezeichnungen. | Spaltenüberschriften **„Beginn“**, **„Zyklus“**, **„Tage“**. Laufende Zeile: **„Tag 24“**, ergänzt durch einen eigenständigen Heute-Strich im Balken. Abgeschlossene Zeilen nur mit Zahl. |

Das ist der Bildschirm, auf dem Calendula gegenüber emotionaler gestalteten Konkurrenten durch **gute Datenvisualisierung** gewinnen könnte. Dafür muss die Grafik allerdings ohne Erklärung lesbar sein.

### 2.7 Ich — Note 2

**Eindruck:** Solide und iOS-nah. Ein Einstellungsbildschirm muss kein Kunstwerk sein. Die Hauptschwächen liegen hier in der Sprache und in unklaren Zuständen.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | „Zyklus: 29 Tage“ und „Periode: 5 Tage“ wiederholen Überschrift und Wert innerhalb derselben Textzeile. Es bleibt unklar, ob die Daten editierbar sind. | Standardisierte Zeilen mit links **„Zykluslänge“**, rechts **„29 Tage“**, darunter **„Aus 5 Zyklen berechnet“**. Analog „Periodendauer“. Chevron nur bei tatsächlicher Editierbarkeit. |
| 2 | „Deine eigene Angabe gilt nur, solange dafür noch nichts eingetragen ist“ ist abstrakt und bürokratisch. | Ersetzen durch **„Bis genügend Einträge vorliegen, verwenden wir deine Angaben.“** Falls tatsächlich schon ein einzelner Eintrag genügt, den Text entsprechend präzisieren. |
| 3 | „Periode in 2 Tagen“ klingt wie eine aktuelle Vorhersage und widerspricht damit dem Heute-Bildschirm. | Umbenennen in **„2 Tage vor der Periode“** oder **„2 Tage vor dem geschätzten Beginn“**. Zweite Einstellung entsprechend **„Zu Beginn der fruchtbaren Tage“**. |

Die Zielauswahl würde ich bewusst nüchtern lassen. Keine zusätzlichen Illustrationen, keine dekorativen Karten.

### 2.8 Bezahlseite — Note 4

**Eindruck:** Technisch nach einer Paywall aussehend, aber gestalterisch und inhaltlich noch kein überzeugendes Angebot. Der größte Mangel ist nicht der Preis, sondern die fehlende Antwort auf die Frage: **Was kaufe ich hier eigentlich?**

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | „Mehr Auswertung über Monate“ ist abstrakt, sprachlich schwach und nicht kaufentscheidend. Der Bildschirm zeigt keinen konkreten Premium-Nutzen. | Titel beispielsweise **„Erkenne Muster in deinem Zyklus“**. Darunter eine **100–120 pt** hohe Vorschau einer tatsächlichen Premium-Auswertung mit echten Diagrammkomponenten. Zwei bis drei konkret benannte Premium-Funktionen darunter – ausschließlich Funktionen, die wirklich kostenpflichtig verfügbar sind. |
| 2 | Der schwarze Auswahlrahmen und die schwarze Plakette erzeugen eine grobe Preisvergleichsoptik. „Günstiger pro Monat“ ist unnötig unkonkret. | Ausgewählte Karte mit **1,5 pt** Korallrahmen und sehr leichter Korallfüllung. Jahrespreis **35,99 € pro Jahr** dominant, sekundär **„entspricht 3,00 € pro Monat“**. Das ist für die gezeigten Beispielpreise rechnerisch korrekt. |
| 3 | Die untere Hälfte ist überladen: abgeschnittener Erinnerungstext, mehrfach wiederholte Testinformationen, langer Rechtstext und drei vertikal weit auseinanderliegende Links. | Ein responsiver Inhaltsbereich mit `ScrollView`, darunter kompakte feste Kaufzone. CTA **„7 Tage kostenlos testen“**, darunter **„Danach 35,99 € pro Jahr. Automatische Verlängerung.“** Wiederherstellen separat; Nutzungsbedingungen und Datenschutz nebeneinander, sofern die Schriftgröße das zulässt. Kein Text hinter dem Footer. |

**Besonders kritisch [S]:** Der Satz „Wenn du Mitteilungen erlaubst, erinnern wir dich an …“ ist im gelieferten Ausgangszustand nicht vollständig erkennbar. Ausgerechnet eine vertrauensbildende Zusage wird von der Kaufzone überdeckt.

**[G] App-Store-Aspekt:** Bei Abos sind nachvollziehbare Leistungsbeschreibung, Laufzeit, tatsächlicher Verlängerungspreis und zugängliche rechtliche Informationen wesentlich. Die Paywall zeigt vieles davon bereits. Ich kann aus diesem Screenshot aber weder eine vollständige Regelkonformität noch eine Ablehnung ableiten.

### 2.9 Heute dunkel — Note 2

**Eindruck:** Der dunkle Modus ist überraschend gelungen. Die Koralle funktioniert auf der dunklen Fläche gut. Allerdings wirkt er stellenweise wie eine automatische Farbsubstitution ohne eigene Kontrastoptimierung.

| Nr. | Problem | Konkrete Änderung |
|---|---|---|
| 1 | Sekundärtexte und insbesondere Legendenbeschriftungen wirken zu dunkel gegenüber dem Kartenhintergrund. | Eigene semantische Dunkelmodusfarbe für Sekundärtext, beispielsweise **`#B8B8C0`** als Ausgangswert. Kontrast auf den tatsächlich verwendeten Flächen prüfen. Keine pauschale Reduktion der gesamten Legende per `opacity`. |
| 2 | Die dunkle Karte trennt sich nur schwach vom Hintergrund, während der weiße Hauptbutton sehr stark dominiert. | Hintergrund beispielsweise **`#0C0C10`**, Karte **`#191A20`**, subtile Kontur mit Weiß bei **7–9 %** Deckkraft. Button leicht gebrochenes Weiß. Schatten im Dunkelmodus entfernen. |
| 3 | Der schwarze Verlauf über „Letzte Einträge“ ist besonders auffällig. Der Inhalt wirkt abgeschnitten oder deaktiviert. | Statt großflächigem Schwarzverlauf nur einen lokal begrenzten Materialhintergrund der Navigation verwenden. Fade oberhalb der Navigation auf höchstens **12–16 pt** begrenzen. |

Die in 2.3 vorgeschlagene neue Informationshierarchie sollte selbstverständlich für beide Modi gelten.

### Notenübersicht

| Bildschirm | Note |
|---|---:|
| Begrüßung | 3 |
| Plan | 4 |
| Heute | 2 |
| Eintragen | 3 |
| Kalender | 3 |
| Verlauf | 2 |
| Ich | 2 |
| Bezahlseite | 4 |
| Heute dunkel | 2 |
| **Durchschnitt, ungewichtet** | **2,78** |

Das ist eine Bewertung des **sichtbaren Designs**, nicht der technischen Qualität oder des Produkts insgesamt.

---

## 3. Widersprüche in Zahlen/Daten, unklare Texte, Bedienprobleme

### 3.1 Rechnerische Prüfung der Zyklusdaten

Hier ist die App erfreulich konsistent. Die dargestellten Beispieldaten sind wesentlich besser aufeinander abgestimmt, als es manche Formulierungen vermuten lassen.

| Prüfung | Rechnung | Ergebnis |
|---|---|---|
| Wochentag | 15. Dezember 2026 | Dienstag – korrekt |
| Aktueller Zyklustag | 22. November bis 15. Dezember, Starttag mitgezählt | 24 – korrekt |
| Zyklus ab 1. Juli | Bis 29. Juli | 28 Tage – korrekt |
| Zyklus ab 29. Juli | Bis 27. August | 29 Tage – korrekt |
| Zyklus ab 27. August | Bis 26. September | 30 Tage – korrekt |
| Zyklus ab 26. September | Bis 24. Oktober | 28 Tage – korrekt |
| Zyklus ab 24. Oktober | Bis 22. November | 29 Tage – korrekt |
| Durchschnitt | (28 + 29 + 30 + 28 + 29) / 5 | 28,8 → 29 Tage – korrekt |
| Spannweite | Minimum 28, Maximum 30 | Korrekt |
| Frühester Periodenbeginn | 22. November + 28 Tage | 20. Dezember – korrekt |
| Mittlerer Periodenbeginn | 22. November + 29 Tage | 21. Dezember – korrekt |
| Spätester Periodenbeginn | 22. November + 30 Tage | 22. Dezember – korrekt |
| „in etwa 6 Tagen“ | 15. bis 21. Dezember | Korrekt |
| Zeitraum im Kalender | Schraffur 21.–25. Dezember | 5 Tage – passend zur mittleren Prognose |
| Probeabo | 15. Dezember + 7 Tage | 22. Dezember – korrekt, sofern Abschluss am 15. Dezember erfolgt |
| Jahrespreis pro Monat | 35,99 € / 12 | 2,999… € → 3,00 € |
| Preisvorteil jährlich | 1 − 35,99 / (12 × 6,99) | Rund 57,1 % gegenüber zwölf Monatszahlungen |

Alle Rechnungen **[S]**.

**Kein Widerspruch:** Fünf abgeschlossene Zyklen und sechs eingetragene Perioden sind gleichzeitig möglich und bei diesen Startdaten plausibel. Die jüngste Periode gehört bereits zum noch laufenden sechsten Zyklus.

Die tatsächliche durchschnittliche Blutungsdauer lässt sich aus den sichtbaren Daten dagegen nicht unabhängig verifizieren.

### 3.2 Inhaltliche Widersprüche und missverständliche Darstellungen

| Priorität | Fundstelle | Problem | Korrektur |
|---|---|---|---|
| **Hoch** | Heute ↔ Ich | „In etwa 6 Tagen“ gegenüber „Periode in 2 Tagen“. [S] Vermutlich Einstellung statt Prognose. | „2 Tage vor der Periode“. |
| **Hoch** | Heute ↔ Kalender | Heute zeigt einen Beginn zwischen 20. und 22. Dezember, der Kalender markiert ausschließlich den 21.–25. Dezember als konkreten Zeitraum. Rechnerisch vereinbar, visuell aber zu bestimmt. | Geschätzten Hauptzeitraum und Beginnspanne unterscheidbar machen. Mindestens bei Auswahl erläutern: „Voraussichtlicher Beginn: 20.–22. Dez.“ |
| **Hoch** | Begrüßung ↔ Plan | PDF-Bericht wird ohne Einschränkung als Produktnutzen angekündigt. Die Paywall erklärt nicht, welche Auswertungen oder Exporte Premium benötigen. | Falls PDF kostenpflichtig ist, frühzeitig kennzeichnen. Falls kostenlos, auf der Paywall die tatsächlich zusätzlichen Funktionen nennen. |
| **Hoch** | Verlauf | Der laufende Balken endet bei 24 Tagen scheinbar früher, als die Skala der abgeschlossenen Zyklen erwarten lässt. Die vertikale Bezugslinie steht ebenfalls weiter links. [S/E] | Gemeinsamen Maßstab technisch erzwingen. Unterschiedliche Breiten der rechten Beschriftungen dürfen nicht die Zeichnungsbreite verändern. |
| **Mittel** | Plan ↔ Ich | Plan nennt 28 Tage als Standard, Ich beschreibt eigene Angaben als Übergangslösung. Unklar, wann welcher Wert Vorrang hat. | Eindeutige Reihenfolge kommunizieren: berechnete Werte → eigene Angaben → Standardwerte. Nur wenn dies der tatsächlichen Logik entspricht. |
| **Mittel** | Heute | „Gerechnet aus deinen letzten 5 Zyklen (28–30 Tage)“ kann eine statistisch belastbarere Vorhersage suggerieren, als die bloße historische Spannweite hergibt. | „Deine letzten 5 Zyklen dauerten 28–30 Tage.“ Schätzung separat benennen. |
| **Mittel** | Kalender | Eine einzelne Raute markiert einen konkreten geschätzten Eisprungtag. Das kann trotz Legende als festgestellter Eisprung verstanden werden. | Bei Auswahl: „Geschätzter Eisprung – nicht bestätigt.“ Keine stärkere Aussage als die Berechnung erlaubt. |
| **Mittel** | Bezahlseite | „Beispielpreise, nur für Bildschirmfotos“ entwertet den Eindruck einer fertigen Paywall. | Im Produktionsbuild und in finalen Marketingaufnahmen entfernen. Preise und verfügbare Probephase aus StoreKit beziehen. |
| **Mittel** | Bezahlseite | „Jederzeit kündbar, spätestens 24 Stunden vor Ablauf“ ist sprachlich widersprüchlich. | „Du kannst jederzeit kündigen. Um eine Verlängerung zu vermeiden, kündige mindestens 24 Stunden vor Ablauf.“ Konkrete Bedingungen vor Veröffentlichung aktuell prüfen. [G] |

### 3.3 Unklare oder unnötig technische Texte

Diese Änderungen würde ich direkt in die String-Ressourcen übernehmen:

| Derzeit | Besser |
|---|---|
| Periode, Symptome und Stimmung in wenigen Tipps eintragen. | Periode, Symptome und Stimmung mit wenigen Fingertipps festhalten. |
| Vorschau der nächsten Periode und fruchtbarer Tage, immer als Schätzung. | Sieh, wann deine nächste Periode und deine fruchtbaren Tage voraussichtlich beginnen. |
| Nicht zur Verhütung geeignet, keine Diagnose. | Nicht zur Verhütung geeignet. Ersetzt keine medizinische Diagnose. |
| Bis du eigene Zyklen eingetragen hast, rechnet die App mit 28 Tagen Zyklus und 5 Tagen Periode. | Für den Anfang nehmen wir einen Zyklus von 28 Tagen und eine Periode von 5 Tagen an. |
| Ein Tipp auf „Heute“ oder im Kalender nachtragen. | Trag den ersten Tag deiner letzten Periode ein. |
| Mit dem Plus: ein Tipp je Merkmal, dann Speichern. | Tippe auf +, wähle deine Symptome und speichere den Eintrag. |
| Beginn voraussichtlich | Nächste Periode |
| Gerechnet aus deinen letzten 5 Zyklen | Auf Basis deiner letzten 5 Zyklen |
| Periode (vorausberechnet) | Periode (geschätzt) |
| läuft · 24 | Tag 24 |
| Als Tabelle anzeigen | Tabelle anzeigen |
| Mehr Auswertung über Monate. | Vergleiche deine Zyklen über mehrere Monate. |
| Günstiger pro Monat | 57 % günstiger als monatlich* |

\* Nur für die abgebildeten Preise und bei tatsächlich vergleichbarem Leistungsumfang; dynamisch berechnen. Alternativ genügt der konkrete monatliche Vergleichspreis.

**Sprachlicher Grundfehler:** Die App verwendet „Vorschau“, „Vorausschau“, „voraussichtlich“, „vorausberechnet“ und „geschätzt“ nebeneinander. Das sind zu viele Begriffe für dieselbe Produktfunktion.

Ich würde drei Begriffe verbindlich festlegen:

- **Eingetragen:** von der Nutzerin dokumentiert.
- **Geschätzt:** von der App berechnet.
- **Bestätigt:** nur verwenden, wenn die entsprechende Information tatsächlich bestätigt wurde.

### 3.4 Bedienprobleme

| Priorität | Problem | Bewertung und Abhilfe |
|---|---|---|
| **P0** | Kaufzone überdeckt Erklärungstext | Auf Bildschirm 8 sichtbar. Footer und Scrollbereich sauber trennen. Wesentliche Kaufbedingungen dürfen nicht erst durch zufälliges Scrollen verständlich werden. |
| **P0** | Zyklusdiagramm möglicherweise mit unterschiedlichen Maßstäben | Auf Bildschirm 6 visueller Verdacht. Bei Gesundheitsdaten vor Freigabe zwingend anhand der tatsächlichen Zeichenkoordinaten prüfen. |
| **P1** | Zwei dominante Eintragsaktionen | Heute-Button und globales Plus fast direkt untereinander. Eine Aktion entfernen oder unterschiedliche Funktionen klar benennen. |
| **P1** | Tabbar verschluckt Inhalt | Besonders auf Heute, Kalender und Verlauf sichtbar. Sicher ist die Überlagerung im gezeigten Zustand; ob alle Inhalte vollständig hochscrollbar sind, lässt sich nicht beurteilen. |
| **P1** | Ausgegraute Plan-Schritte | Wirken gesperrt. Es bleibt offen, ob Tippen möglich ist und warum drei Aktionen nicht verfügbar erscheinen. |
| **P1** | „Nichts davon“ versus kein Eintrag | Ein symptomfreier Tag ist fachlich etwas anderes als ein nicht dokumentierter Tag. Datenmodell und Auswertung müssen das unterscheiden. |
| **P1** | „Keine Blutung“ versus keine Angabe | Gleiches Problem. „Keine Blutung“ muss eine ausdrücklich gespeicherte Beobachtung sein können. |
| **P1** | Kalender: Heute versus ausgewähltes Datum | Zwei Zustände brauchen zwei unterschiedliche visuelle Kennzeichnungen. |
| **P1** | Geringe Kontraste | Besonders Plan, deaktivierter Speichern-Button, Kalenderlegende und Dunkelmodus. Tatsächliche Farben und Dynamic Type auf Gerät prüfen. |
| **P2** | Kleine Pfeile und Informationsaktionen | Sichtbare Symbole dürfen klein sein, ihre tappbaren Flächen nicht. Als iOS-Zielwert mindestens **44 × 44 pt** vorsehen. [G] |
| **P2** | Große Schriftgrößen | Schon bei der gezeigten Schriftgröße gibt es unglückliche Umbrüche. Besonders Paywall, Verlauf und Eintragen mit Accessibility-Schriftgrößen testen. |

**Ein wichtiger zusätzlicher Prüfpunkt zum Datenschutz:** „Keine Cloud“ und „Dein Verlauf bleibt auf diesem iPhone“ sind starke, absolute Versprechen. Ob sie technisch stimmen, lässt sich aus den Screenshots nicht erkennen. Insbesondere Gerätebackups, Ausschluss von Backup-Dateien, Synchronisierung, Diagnoseprotokolle und Exporte müssen zu dieser Aussage passen. Lokale Speicherung allein beweist das nicht.

---

## 4. Was fehlt noch, damit „menschliches Studio“ besteht?

Höchstens fünf Maßnahmen, nach erwarteter Wirkung sortiert **[E]**.

### 1. Das Zykluslineal zur eigentlichen visuellen Identität machen

**Wirkung: sehr hoch.**

Der aktuelle Entwurf hat zu viele gewöhnliche Komponenten und genau eine ungewöhnliche: das Lineal. Dieses eine Element muss die App tragen.

Eine gemeinsame SwiftUI-Komponente entwickeln:

```swift
CycleRuler(
    cycle: cycle,
    selectedDate: selectedDate,
    style: .hero
)
```

Mit bewusst gestalteten Varianten:

| Variante | Verwendung |
|---|---|
| `.brand` | Begrüßung, reduzierte Markenillustration |
| `.hero` | Heute, vollständige Darstellung |
| `.compact` | Kalender, ausgewählter Tag |
| `.comparison` | Verlauf, mehrere Zyklen im einheitlichen Maßstab |
| `.preview` | Premium-Vorschau, sofern inhaltlich passend |

Verbindliche grafische Grammatik:

- Vollfläche = dokumentierte Periode.
- Schraffur = geschätzte Periode.
- Feine Linie = fruchtbare Tage.
- Offene Raute = geschätzter Eisprung.
- Senkrechter Strich = heute.
- Gemeinsame geometrische Regeln für Tagesbreite, Bandhöhe und Zeitbezug.

**Abnahmekriterium:** Man erkennt Calendula auch dann, wenn Logo, App-Name und Navigation abgeschnitten sind.

### 2. Begrüßung, Plan und Paywall als zusammenhängende Produktgeschichte neu komponieren

**Wirkung: sehr hoch.**

Ausgerechnet diese drei Bildschirme sehen am stärksten nach generischer Vorlagengestaltung aus. Gleichzeitig entscheiden sie maßgeblich über den ersten Eindruck und die Zahlungsbereitschaft.

| Bildschirm | Eine zentrale Botschaft |
|---|---|
| Begrüßung | Deine Zyklusdaten gehören dir. |
| Plan | Mit dem ersten Periodeneintrag beginnt dein persönlicher Verlauf. |
| Paywall | Diese konkreten zusätzlichen Erkenntnisse bekommst du mit Premium. |

Nicht wieder drei Kartenlisten mit unterschiedlich beschrifteten schwarzen Buttons bauen. Auf jedem dieser Bildschirme eine **eigene, bewusst komponierte Visualisierung aus echten Produktbestandteilen** verwenden.

Keine Stock-Illustrationen, keine dekorativen Blumen, keine künstlichen Farbverläufe als Ersatz für Gestaltung.

### 3. Die unteren Bildschirmbereiche technisch und gestalterisch fertigstellen

**Wirkung: hoch.**

Die frei schwebende Navigation ist grundsätzlich brauchbar. Derzeit verrät ihre Einbindung jedoch, dass die einzelnen Screens und die gemeinsame Navigation nicht vollständig zusammen gestaltet wurden.

Verbindlich machen:

- Ein gemeinsamer `ScreenContainer`.
- Einheitliche horizontale Inhaltsränder von **20 pt** als Ausgangswert.
- Hauptbuttons **56 pt** hoch.
- Unterer Abstand über die reale Safe Area.
- Exakt reservierte Höhe für Navigation und feste Aktionsbereiche.
- Kein großflächiger Verlauf über lesbarem Inhalt.
- Nur eine dominante Eintragsaktion pro Bildschirm.

**Abnahmekriterium:** Auf kleinem und großem iPhone, in beiden Farbmodi und mit größeren Schriftgrößen verschwindet keine relevante Beschriftung hinter einer festen Bedienfläche.

### 4. Die Informationsdichte reduzieren und eine verbindliche Typografie festlegen

**Wirkung: hoch.**

Das Problem ist nicht zu wenig Weißraum insgesamt. Das Problem ist, dass schlecht priorisierte Informationen den vorhandenen Weißraum verbrauchen.

Ein kleiner verbindlicher Typografiesatz würde reichen:

| Rolle | Zielgröße |
|---|---:|
| Bildschirmtitel | 34 pt Bold |
| Große prognostische Angabe | 40 pt Medium |
| Statistische Hauptkennzahl | 54–56 pt Regular |
| Kartenüberschrift | 20 pt Semibold |
| Fließtext und Eingaben | 17 pt Regular |
| Sekundärinformation | 15 pt Regular |
| Diagrammlegende | 13 pt Medium |
| Hauptaktion | 17 pt Semibold |

Außerdem:

- Vertikale Abstände nach einem Raster aus **4, 8, 12, 16, 24, 32 pt**.
- Weniger erklärende Sätze direkt im Hauptbildschirm.
- Wiederkehrende medizinische Hinweise kontextgerecht platzieren, nicht schematisch unter jede Datenansicht setzen.
- Dunkle Koralle für Text, helle Koralle primär für Flächen und Diagramme.

Als rechnerische Orientierung: Das vorgegebene `#F2655A` hat auf Weiß nur ungefähr **3,1:1** Kontrast, `#B8392F` dagegen ungefähr **5,7:1**. [S] Die Trennung zwischen Akzent- und Textfarbe ist deshalb sinnvoll. Die tatsächliche Umsetzung muss anhand der realen Farbwerte geprüft werden.

### 5. Den Eintragungsdialog zu einer besonders guten Produktinteraktion machen

**Wirkung: mittel bis hoch.**

Das ist die wiederkehrende Kernhandlung der App. Genau hier sieht Calendula momentan besonders austauschbar aus.

Eine hochwertige Umsetzung braucht:

- Eigenständige Blutungsauswahl statt fünf gewöhnlicher Chips.
- Eindeutige, sofort erkennbare Auswahlzustände.
- Kurze, zurückhaltende Animationen beim Auswählen.
- Dezentes haptisches Feedback bei sinnvollen Zustandswechseln.
- Klare Trennung zwischen „nicht dokumentiert“ und „ausdrücklich symptomfrei“.
- Einfache Korrektur bereits gespeicherter Einträge.
- Einen verständlichen Speichern-Zustand ohne technische Erklärung im Button.

Animationen und Haptik kann ich aus den Screenshots nicht beurteilen. Sie sind hier eine Gestaltungsempfehlung, kein festgestellter Mangel.

---

**Strenges Schlussurteil:** Ich würde keinen weiteren vollständigen Designumbau beauftragen. Die Richtung stimmt, insbesondere auf Heute und im Verlauf. Ich würde aber auch noch nicht behaupten, der eigene Designstandard sei erfüllt.

Die nächste Iteration sollte sich auf **das unverwechselbare Zykluslineal, den ersten Eindruck, die Qualität der Datendarstellung und die unteren Bedienflächen** konzentrieren. Nicht auf weitere Farben, weitere Karten oder weitere Funktionen.

Calendula muss nicht verspielter werden, um menschlicher zu wirken. Sie muss **präziser, eigenständiger und bewusster gestaltet** werden.
