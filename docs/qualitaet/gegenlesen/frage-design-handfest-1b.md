# Gegenlesen: frage-design-handfest-1b

Stand: 2026-12-14 15:22 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-handfest-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s5-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s5-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s5-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s5-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s5-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v5.jpg · geschätzte Kosten: 0.43 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung V2–V5 je Kriterium

**Bewertungsgrundlage:** 15 Bildschirmfotos, ausschließlich Bildschirm 4, 5 und 6. Bewertet wird der jeweilige Entwurf **im vorliegenden Zustand**, nicht sein Potenzial nach Überarbeitung.

Kennzeichnung:
- **[Sicher]** Direkt im Bild erkennbar, aus dem Auftrag bekannt oder rechnerisch überprüfbar.
- **[Gedächtnis]** Fachwissen zu iOS, SwiftUI, E-Rechnungen und rechtlichen Anforderungen; nicht aktuell anhand von Primärquellen überprüft.
- **[Schätzung]** Gestalterisches Urteil, erwartbares Nutzerverhalten, Bedienbarkeit und Entwicklungsaufwand. Sämtliche Punktbewertungen sind Schätzungen.

**Wichtige Einschränkung:** Die tatsächlichen Touchflächen, Schriftgrößen in Punkten, Bedienung mit Handschuhen, Lesbarkeit bei Sonnenlicht und das Verhalten bei größerer Systemschrift lassen sich aus den Bildern nicht zuverlässig messen. Außerdem ist V1 bereits im Zollstock-Stil nachgezeichnet. Ich vergleiche daher mit der **vorgelegten V1**, nicht mit einer unabhängig überprüften Originalversion von Invoice Simple.

Gewichtung: **A 25 % · B 20 % · C 15 % · D 10 % · E 20 % · F 10 %**. Summe maximal 5,00 Punkte.

### Bildschirm 4 – Angebote und „In Rechnung umwandeln“

| Variante | A | B | C | D | E | F | Summe / 5 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| V2 – Filter und Aktionsblock | 4 | 4 | 4 | 4 | 4 | 3 | **3,90** | 2 |
| V3 – Kennzahlen und Nachfassen | 2 | 3 | 2 | 3 | 3 | 3 | **2,60** | 4 |
| **V4 – Aufklappbare Angebotsliste** | **5** | **4** | **3** | **5** | **5** | **4** | **4,40** | **1** |
| V5 – Statusspalten | 3 | 3 | 3 | 2 | 4 | 2 | **3,00** | 3 |

| Variante | Begründung |
|---|---|
| **V2** | Gute Hierarchie und sehr deutliche Hauptaktion. Allerdings steht Familie Brandt außerhalb der übrigen Liste. Unklar, ob es sich um eine Auswahl, ein hervorgehobenes Angebot oder eine Sondergruppe handelt. Vier Filter nebeneinander sind mit langen Übersetzungen riskant. |
| **V3** | Verfehlt die Hauptaufgabe: Die Umwandlung ist im gezeigten Zustand nicht sichtbar. Stattdessen bekommen Statistik und Akquise den besten Platz. Die Aussage „seit 9 Tagen nicht beantwortet“ ist bei lokaler Datenhaltung ohne bekannte Antworterfassung nicht zuverlässig ableitbar. |
| **V4** | Stärkster Zusammenhang zwischen Kunde, Angebot, Leistungen, Betrag und Aktion. Der Nutzer muss gedanklich nicht zwischen Liste und separatem Aktionsbereich wechseln. Gute Flächennutzung. Abzüge für die nicht erklärte Differenz zwischen Positionssumme und Gesamtbetrag sowie den unbegründeten festen Abschlag von 30 %. |
| **V5** | Eigenständig, aber ein Kanban-Brett ist auf diesem schmalen Bildschirm die falsche Metapher. Statusgruppen verschwinden seitlich, Kunden und Beträge konkurrieren um Breite. „Zur Rechnung“ ist außerdem weniger eindeutig als „In Rechnung umwandeln“. |

**Konkreter Vertrauensfehler in V4 [Sicher]:**

Die sichtbaren Positionen ergeben:

- 2.150,00 € + 2.520,00 € + 4.095,00 € = **8.765,00 €**
- Angezeigter Gesamtbetrag: **10.430,35 €**
- Differenz: **1.665,35 €**, exakt 19 %.

Die Rechnung stimmt rechnerisch. Die Darstellung erklärt sie aber nicht. Gerade unmittelbar vor einer Rechnungsumwandlung sollte der Nutzer nicht selbst herausfinden müssen, dass die Positionen netto und die Gesamtsumme brutto angegeben sind.

**Urteil:** V4 ist die beste Produktentscheidung. V3 ist ein typischer Fall von zusätzlicher vermeintlicher Intelligenz, die den eigentlichen Arbeitsablauf verschlechtert.

---

### Bildschirm 5 – Senden und E-Rechnung

| Variante | A | B | C | D | E | F | Summe / 5 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **V2 – Dateivorschau und Prüfliste** | **4** | **4** | **2** | **4** | **5** | **3** | **3,80** | **1** |
| V3 – Dateikacheln und Versandwege | 3 | 4 | 2 | 3 | 3 | 3 | **3,05** | 4 |
| V4 – Formatwahl und Erklärung | 4 | 4 | 2 | 4 | 4 | 4 | **3,70** | 2 |
| V5 – Fortschrittsring und Eingabe | 4 | 4 | 4 | 3 | 2 | 4 | **3,50** | 3 |

| Variante | Begründung |
|---|---|
| **V2** | Beste fachliche Grundlage: Welches Dokument? Welcher Betrag? Was fehlt? Wo lässt es sich ergänzen? Die Prüfliste passt hervorragend zu einem Handwerkerprodukt. Aber die sichtbare Hauptaktion widerspricht der eigenen Fehlermeldung. Außerdem vermischt die Liste rechtliche, technische und kaufmännische Anforderungen. |
| **V3** | Verständlicher Versuch, PDF und XRechnung zu erklären. Dafür fehlen Rechnungsnummer, Empfänger und Betrag. Zwei Dateikacheln sehen wie auswählbare Optionen aus, ohne dass ihr Zustand eindeutig ist. „Dateien“ ist ein Speicherziel, kein Versandweg. „Als gesendet markieren“ bekommt unverhältnismäßig viel Gewicht. |
| **V4** | Sehr brauchbare Formatwahl mit klarer Zweiteilung. Der Erklärungstext kostet aber viel Platz, ist rechtlich zu pauschal und altert zwangsläufig. Die wirklich relevante Information – welche Angabe fehlt – wird hinter „Zeigen“ versteckt. |
| **V5** | Beste unmittelbare Fehlerbehebung: fehlende Angabe direkt eingeben, Versand erkennbar noch nicht möglich. Aber der Ring beansprucht den prominentesten Platz, ohne zusätzliche Information zu liefern. Dokument, Empfänger und Betrag fehlen. Die Seite wirkt wie ein Einrichtungsassistent statt wie der letzte Schritt einer Rechnung. |

#### Fachliche Einwände mit Einfluss auf C

| Befund | Bewertung |
|---|---|
| V2 zeigt „Käuferreferenz fehlt“ und gleichzeitig einen leuchtend gelben Knopf „PDF und XRechnung teilen“. | **[Sicher]** Visueller Widerspruch. Ob technisch tatsächlich ein fehlerhafter Export möglich wäre, ist nicht erkennbar. |
| „Pflichtangaben: 7 von 8“ suggeriert eine vollständige, allgemeingültige Rechnungsprüfung. | **[Gedächtnis]** Die erforderlichen Angaben hängen unter anderem vom konkreten Rechnungssachverhalt, Steuerfall und Ausgabeformat ab. Acht sichtbare Prüfpunkte sind kein belastbarer Nachweis der Vollständigkeit. |
| Zahlungsziel wird in V2 als allgemeine Pflichtangabe geführt. | **[Gedächtnis]** Kein allgemeines Pflichtmerkmal jeder umsatzsteuerlichen Rechnung. Technische Anforderungen des gewählten Rechnungsformats sind davon zu unterscheiden. |
| Käuferreferenz, Leitweg-ID und Bestellnummer werden in V5 sprachlich vermischt. | **[Gedächtnis]** Die Käuferreferenz BT-10 und die Bestellreferenz BT-13 sind unterschiedliche Datenfelder. Eine Bestellnummer darf nicht pauschal als Ersatz für die Käuferreferenz empfohlen werden. |
| V4 behandelt Firmen und Ämter gemeinsam und erklärt die Einführung der E-Rechnung über wenige Jahreszahlen. | **[Gedächtnis]** B2B und öffentliche Auftraggeber unterliegen unterschiedlichen Regelungen. Dazu kommen Ausnahmen und Übergangsregelungen. Diese Kurzfassung ist als Entscheidungshilfe zu ungenau. |
| „Steuerliche Fragen klärt Ihr Steuerberater“ neben einem Schloss. | **[Schätzung]** Unpassende Symbolik. Das Schloss vermittelt Sicherheit beziehungsweise Datenschutz, nicht die fachlichen Grenzen einer Prüfung. Ein Hinweis ersetzt keine korrekte Produktlogik. |

**Urteil:** V2 gewinnt knapp, aber ausdrücklich **nicht mit Freigabe zur unveränderten Umsetzung**. Die beste Kombination wäre die Struktur von V2 mit der direkten Fehlerbehebung aus V5 und einer klaren Formatwahl nach dem Vorbild von V4.

Hier liegt der wichtigste fachliche Risikobereich des gesamten Laufs. Bei einer Rechnungs-App ist eine falsche Sicherheit schlimmer als ein zusätzlicher Tipp.

---

### Bildschirm 6 – Mehr: Firma, Sprache, Abo

| Variante | A | B | C | D | E | F | Summe / 5 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| V2 – Gruppierte Einstellungen | 5 | 3 | 4 | 5 | 4 | 3 | **4,05** | 2 |
| **V3 – Firmenbriefkopf und Abo-Status** | **4** | **4** | **4** | **4** | **5** | **4** | **4,20** | **1** |
| V4 – Balkendiagramm und Kacheln | 3 | 4 | 4 | 3 | 2 | 3 | **3,15** | 4 |
| V5 – Suche und Einrichtungsfortschritt | 4 | 4 | 2 | 4 | 3 | 4 | **3,50** | 3 |

| Variante | Begründung |
|---|---|
| **V2** | Funktional die schnellste und konventionellste Variante. Werte sind direkt überprüfbar. Allerdings viele enge Zeilen und konkurrierende linke und rechte Texte. „§ 19 Kleinunternehmer“ und „Verwalten oder kündigen“ werden bei größerer Schrift beziehungsweise Übersetzungen problematisch. |
| **V3** | Stärkster eigener Produktgedanke: Einstellungen werden anhand dessen erklärt, was beim Kunden auf der Rechnung ankommt. Der Abo-Bereich ist ungewöhnlich transparent. Schwächen: zu viele sensible Angaben offen sichtbar, unklarer Umfang von „Briefkopf bearbeiten“, einige Funktionen aus V2 fehlen. |
| **V4** | Große Ziele sind für Handschuhe hilfreich. Das Umsatzdiagramm gehört aber sachlich nicht vor die Einstellungen. Sechs gleichwertige Kacheln mit Symbol, Titel und Untertitel erinnern stark an generische Dashboard-Vorlagen. |
| **V5** | Suche gut umgesetzt, aber bei sechs sichtbaren Einstellungspunkten kaum notwendig. Der Fortschrittsbereich verdrängt die reguläre Bedienung. „Bereit für E-Rechnung“ ist eine zu weitgehende Aussage, wenn lediglich fünf Stammdatenprüfungen gemeint sind. |

**Abo-Bewertung von V3:**

| Element | Urteil |
|---|---|
| Produktname und Status „Aktiv“ | Gut, verständlich. |
| Verlängerungsdatum und monatlicher Preis | Sehr gut für Transparenz und Vertrauen. |
| „Abo verwalten oder kündigen“ | Sehr gut. Nicht hinter weiteren Menüs verstecken. |
| Preis von 12,99 € | Laut Auftrag ausgedacht. Daraus lässt sich keine belastbare Preisempfehlung ableiten. |
| Tatsächlicher Verlängerungszustand | Muss dynamisch aus dem realen Abonnementzustand kommen. „Aktiv“ bedeutet nicht zwingend, dass sich das Abo verlängern wird. |
| Bezeichnung „Handfest Plus“ | Laut Auftrag ist Handfest der interne Name. Vor Veröffentlichung öffentliche Produktbezeichnung und Store-Produktnamen konsistent festlegen. |

**[Gedächtnis]** StoreKit stellt Informationen zum Abonnementstatus und zur Verlängerung bereit. Eine bereits ausgeschaltete automatische Verlängerung muss von einer bevorstehenden Verlängerung unterschieden werden. Ein wahrheitsgemäßer Abo-Bereich ist auch für die Vermeidung von Supportfällen wertvoll.

**[Schätzung]** Ich würde V3 trotz der minimal langsameren Einstellungsnavigation vorziehen. Das sichtbare Ergebnis der eigenen Konfiguration ist für diese Zielgruppe wertvoller als eine besonders vollständige Liste von Einstellungsbegriffen.

## 2. Abstand zum Marktführer V1

**Bewertungsregel:** „Anders“ vergebe ich nur für einen erkennbaren gestalterischen oder strukturellen Unterschied. Ein neuer Text innerhalb eines ansonsten identischen Elements reicht beispielsweise nicht für eine andere Anordnung.

Bei den Farben bewerte ich das funktionale Farbsystem, nicht lediglich die weiterhin gemeinsame Grundpalette. Ein einzelnes zusätzliches Statusabzeichen genügt dafür nicht.

### Bildschirm 4 – V4 gegenüber V1

#### Sechs sichtbare Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| Farbe | **Anders** | Gelbe Hauptaktion statt schwarzer Hauptaktion; zusätzlich systematische rote und grüne Statuskennzeichnung. |
| Schrift | Gleich | Dieselbe erkennbare Zollstock-Typografie und ähnliche Schriftrollen. |
| Formen | Gleich | Harte Rechtecke, Rahmen und horizontale Trennlinien bleiben bestimmend. |
| Symbole | **Anders** | Aufklappdreieck, Suche, hervorgehobenes mittleres Plus und neue Menüstruktur. |
| Startanordnung | **Anders** | Angebotsübersicht mit eingerückter Detailansicht statt einzelnes Angebot mit Bearbeitungsumschalter. |
| Wortwahl | **Anders** | Statusorientierte Begriffe und Abschlagsaktion statt „Bearbeiten“, „Vorschau“, „Unterschrift“, „Fotos“, „Notizen“. |

**Sichtbar: 4/6 anders – erfüllt.**

#### Sechs Aufbau-Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| a Hauptelement | **Anders** | Aufklappbare Angebotsliste statt Angebotsformular. |
| b Anordnung | **Anders** | Mehrere Kundenangebote vertikal; Detailinformationen innerhalb eines Angebots. |
| c Diagrammart | Gleich | Beide ohne Diagramm. |
| d Lage/Form Hauptknöpfe | **Anders** | Aktion innerhalb des ausgewählten Listeneintrags statt unter dem vollständigen Formular. |
| e Gruppierung/Menge | **Anders** | Mehrere Angebote mit Status, eine geöffnete Gruppe und zwei Aktionen statt mehrerer Formulargruppen. |
| f Aufteilung der Bildschirme | **Anders** | Übersicht und Umwandlung sichtbar auf derselben Seite statt Umwandlung in einer eigenen Angebotsdetailansicht. |

**Aufbau: 5/6 anders – erfüllt.**

**Gesamturteil:** Deutlicher struktureller Abstand. Allerdings entsteht ein Teil des Abstands dadurch, dass V1 und V4 unterschiedliche Stationen des Ablaufs zeigen. Die spätere eigentliche Angebotsbearbeitung von V4 müsste separat verglichen werden.

---

### Bildschirm 5 – V2 gegenüber V1

#### Sechs sichtbare Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| Farbe | **Anders** | Gelber Hauptknopf, grüne Prüfhaken, ockerfarbene Warnung und rote Nebenaktion statt schwarz-weißem Versandmenü. |
| Schrift | Gleich | Gleiche typografische Grundfamilie und ähnliche Verwendung der schmalen Versalschrift. |
| Formen | Gleich | Rechteckige gerahmte Flächen bleiben das Grundprinzip. |
| Symbole | **Anders** | Datei, Prüfhaken, Warnzeichen, Schalter und Teilen-Symbol statt Briefumschlag, Nachricht und Link. |
| Startanordnung | **Anders** | Eigene Versandseite mit Datei und Prüfung statt abgedunkelter Vorschau mit eingeblendetem Aktionsmenü. |
| Wortwahl | **Anders** | Format- und Prüfbegriffe statt einer Aufzählung der Versandkanäle. |

**Sichtbar: 4/6 anders – erfüllt.**

#### Sechs Aufbau-Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| a Hauptelement | **Anders** | Dokumentprüfung statt Versandwegauswahl. |
| b Anordnung | **Anders** | Datei → Prüfung → Ausgabeformat → Aktion statt überlagerter Liste von Versandwegen. |
| c Diagrammart | Gleich | Beide ohne Diagramm. |
| d Lage/Form Hauptknöpfe | **Anders** | Ein dominanter Knopf am unteren Rand statt drei gleichwertiger großer Auswahlzeilen. |
| e Gruppierung/Menge | **Anders** | Mehrere fachliche Bereiche mit unterschiedlichen Interaktionen statt drei gleichartigen Versandoptionen. |
| f Aufteilung der Bildschirme | **Anders** | Eigenständige Seite mit Rücknavigation statt Versandmenü über der Dokumentvorschau. |

**Aufbau: 5/6 anders – erfüllt.**

**Gesamturteil:** Stärkster funktionaler Abstand zu V1. Die E-Rechnungsprüfung ist ein nachvollziehbarer eigener Produktansatz und keine bloße optische Abwandlung.

---

### Bildschirm 6 – V3 gegenüber V1

#### Sechs sichtbare Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| Farbe | Gleich | Weiterhin überwiegend Schwarz/Weiß/Gelb. Das einzelne grüne „Aktiv“-Abzeichen reicht mir nicht für einen eigenständigen Farbaufbau. |
| Schrift | Gleich | Gleiche Typografie, trotz stärkerer Gewichtung einzelner Angaben. |
| Formen | Gleich | Weiterhin rechtwinklige, schwarz umrandete Inhaltsflächen mit Trennlinien. |
| Symbole | **Anders** | Firmenmonogramm und Bearbeitungsstift statt durchgehender Symbolspalte vor allen Einstellungen. |
| Startanordnung | **Anders** | Sichtbarer Firmenbriefkopf als Einstieg statt einer einheitlichen Einstellungsliste. |
| Wortwahl | **Anders** | Ergebnisorientiertes „So steht es auf Ihren Rechnungen“ und konkrete Abo-Verwaltung statt abstrakter Einstellungsbegriffe. |

**Sichtbar: 3/6 anders – nicht erfüllt.**

#### Sechs Aufbau-Punkte

| Punkt | Gleich/anders | Begründung |
|---|---|---|
| a Hauptelement | **Anders** | Firmenvorschau statt Einstellungsliste. |
| b Anordnung | **Anders** | Vorschau, Bearbeitungsaktion, Abonnement und Restnavigation als unterschiedliche Bereiche. |
| c Diagrammart | Gleich | Beide ohne Diagramm. |
| d Lage/Form Hauptknöpfe | **Anders** | Eigener breiter Bearbeitungsknopf und direkt sichtbare Abo-Aktion statt ausschließlich navigierbarer Listenzeilen. |
| e Gruppierung/Menge | **Anders** | Wenige inhaltlich unterschiedliche Gruppen statt zehn gleichartigen Menüpunkten. |
| f Aufteilung der Bildschirme | Gleich | Beide bleiben eine übergeordnete Einstellungsseite mit weiterführender Bearbeitung. Eine andere vollständige Bildschirmaufteilung ist nicht nachgewiesen. |

**Aufbau: 4/6 anders – erfüllt.**

**Gesamturteil:** Strukturell eigenständig, visuell nach der verlangten strengen Zählweise noch nicht ausreichend.

Ich würde V3 deshalb nicht verwerfen, aber auch nicht mit einem wohlwollend vergebenen vierten sichtbaren Unterschied durchwinken.

**Grundsätzlicher Einwand:** Die vorgegebene 4/6- und 3/6-Regel ist als internes Design-Geländer brauchbar. Sie ist kein Nachweis rechtlicher Unbedenklichkeit und keine bekannte App-Store-Freigaberegel. **[Gedächtnis]** Apple beurteilt unter anderem Nachahmungen im Gesamteindruck; eine solche numerische Sicherheitsgrenze ist mir nicht bekannt.

## 3. Mein Platz 1 und die jeweils drei wichtigsten Verbesserungen

### Bildschirm 4 – Platz 1: V4

**Behalten:** Angebotsliste, aufklappbare Details, gelbe Umwandlungsaktion direkt am Angebot.

| Prio | Verbesserung | Konkrete Umsetzung | Wirkung auf A |
|---|---|---|---|
| 1 | Beträge vor Umwandlung eindeutig machen | Unter den Positionen kompakt „Netto 8.765,00 € · MwSt. 1.665,35 €“. Gesamtsumme oben ausdrücklich als „Brutto“ kennzeichnen. Bei anderen Steuerfällen entsprechend anpassen. | Keine zusätzliche Interaktion. |
| 2 | Aufklappen eindeutig und robust gestalten | Gesamte Angebotszeile als ausreichend große Trefferfläche. Bei allen aufklappbaren Angeboten ein sichtbares, konsistentes Aufklappsymbol. Beim Öffnen Hauptaktion möglichst im sichtbaren Bereich halten. Lange Firmennamen und Leistungsbeschreibungen mehrzeilig zulassen. | Schnellere Auffindbarkeit, kein zusätzlicher notwendiger Tipp. |
| 3 | Abschlag fachlich flexibel und sicher machen | „Nur Abschlag 30 % abrechnen“ durch „Abschlagsrechnung erstellen“ als klar abgegrenzte Nebenaktion ersetzen. Prozentsatz oder Betrag erst dort wählen. Bei bereits erfolgter Abrechnung Rechnungsnummer statt erneuter Vollumwandlung anzeigen. | Hauptaktion bleibt direkt verfügbar. |

**Erwartetes A nach Verbesserung: 5/5 [Schätzung].**

Wichtig: Der große Knopf sollte mit einem Tipp einen **Rechnungsentwurf** erzeugen und öffnen. Keine unnötige Bestätigungsabfrage vor diesem reversiblen Schritt. Bereits abgerechnete Angebote dürfen hingegen nicht versehentlich dieselbe Hauptaktion anbieten.

---

### Bildschirm 5 – Platz 1: V2

**Behalten:** Dateibezug, klar sichtbare Prüfung, konkrete Fehlerbeschreibung und eindeutige Hauptaktion am unteren Rand.

| Prio | Verbesserung | Konkrete Umsetzung | Wirkung auf A |
|---|---|---|---|
| 1 | Widerspruch zwischen Fehler und Versand beseitigen | Fehlt bei gewählter XRechnung eine zwingende Angabe, lautet der gelbe Hauptknopf **„Käuferreferenz ergänzen“**. Eingabe direkt auf dieser Seite oder fokussiert in einem kleinen Eingabebereich. Nach erfolgreicher Prüfung wechselt er zu „PDF und XRechnung teilen“. | Fehlersuche entfällt. Keine zusätzliche Bestätigung bei vollständigen Rechnungen. |
| 2 | Prüfungen fachlich trennen und vereinfachen | Statt „Pflichtangaben 7 von 8“ zwei Bereiche: „Rechnungsangaben“ und „XRechnung prüfen“. Erfolgreiche Einzelprüfungen standardmäßig zusammenfassen, Fehler einzeln und konkret zeigen. „Zahlungsziel“ nicht pauschal als gesetzliches Pflichtfeld darstellen. Technische Validierung für das tatsächlich verwendete Profil vorsehen. | Weniger Lesen und Scrollen. |
| 3 | Versand in den Mittelpunkt stellen | Oben Empfänger, Rechnungsnummer, Betrag und „Ansehen“. Formatwahl „Nur PDF / PDF + XRechnung“ übernehmen. Bei elektronischer Rechnung auch die XML-Datei sichtbar benennen. „Zahlungserinnerung“ von der Erstversandseite entfernen. „Als gesendet markieren“ klar als getrennte manuelle Statusaktion behandeln. | Kürzerer Entscheidungsweg, weniger konkurrierende Aktionen. |

**Erwartetes A nach Verbesserung: 4–5/5 [Schätzung].**

Empfohlene Hierarchie im Fehlerfall:

```text
SENDEN
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

RE-2026-118                    Ansehen
Hausverwaltung Ahornweg
1.469,42 €

[ Nur PDF ] [ PDF + XRechnung ]

✓ Rechnungsangaben geprüft

△ XRechnung: Käuferreferenz fehlt
  Vom Rechnungsempfänger vorgegeben.

  [ Käuferreferenz eingeben         ]

──────────────────────────────────

[     KÄUFERREFERENZ ERGÄNZEN     ]
```

Nach erfolgreicher Prüfung:

```text
✓ Rechnungsangaben geprüft
✓ XRechnung technisch geprüft

RE-2026-118.pdf
RE-2026-118.xml

[    PDF UND XRECHNUNG TEILEN    ]
```

Die Aussage „technisch geprüft“ darf nur erscheinen, wenn diese Prüfung tatsächlich erfolgreich durchgeführt wurde.

**[Gedächtnis]** Das Öffnen beziehungsweise Abschließen eines iOS-Teilen-Vorgangs ist nicht generell ein Nachweis, dass die Rechnung beim Empfänger zugestellt wurde. Die App sollte Teilen, Versandstatus und tatsächlichen Zahlungseingang sauber auseinanderhalten.

---

### Bildschirm 6 – Platz 1: V3

**Behalten:** Firmendaten anhand ihres Ergebnisses erklären, Abo-Status sichtbar machen, Kündigung nicht verstecken.

| Prio | Verbesserung | Konkrete Umsetzung | Wirkung auf A |
|---|---|---|---|
| 1 | Firmenvorschau zu einem eigenständigen Gestaltungselement machen | Statt einer weiteren umrandeten Karte einen unverwechselbaren Briefkopf-Ausschnitt gestalten: durchgehende schwarze Kopfzone mit gelbem Firmenkürzel, darunter weißer Dokumentbereich mit typischer Briefkopfgliederung und kurzer Maßstabskante. Die eigentliche Dokumentgestaltung des Nutzers dabei nicht falsch wiedergeben: redaktionelle Kopfzone und Dokumentvorschau klar trennen. | Visuelle Orientierung verbessert; kein zusätzlicher Tipp. |
| 2 | Firmenbearbeitung verständlicher und diskreter machen | „Briefkopf bearbeiten“ durch **„Firmendaten bearbeiten“** ersetzen. Steuer- und Banknummern in der Übersicht teilweise maskieren. Firma, Logo, Steuer, Bank und Zahlungsziel innerhalb derselben klar gegliederten Bearbeitung erreichbar machen. Sprache als dauerhaft sichtbare, vollbreite Zeile behalten. | Gleiche Anzahl notwendiger Schritte für die Hauptaufgaben. |
| 3 | Abo-Bereich vollständig zustandsabhängig bauen | Tatsächlichen Produktnamen, lokalisierten Preis, Abrechnungsintervall und Verlängerungszustand anzeigen. Bei deaktivierter Verlängerung „Läuft bis …“ statt „Verlängert am …“. Direkter Zugang zur Abo-Verwaltung sowie eine erreichbare Kaufwiederherstellung. | Verwaltung bleibt unmittelbar erreichbar. |

**Erwartetes A nach Verbesserung: 4/5 [Schätzung].**

Die erste Verbesserung soll zugleich den fehlenden sichtbaren Abstand herstellen: Das funktionale Farbsystem des Hauptinhalts wird durch die eigenständige schwarz-gelbe Firmenkopfzone verändert. Damit wären voraussichtlich **4/6 sichtbare Unterschiede** erreichbar. Vor einer Freigabe muss das neue Bild erneut bewertet werden.

**[Gedächtnis]** Für wiederherstellbare In-App-Käufe sollte ein geeigneter Wiederherstellungsmechanismus vorhanden sein. Welche konkrete Platzierung für die tatsächlich gewählte StoreKit-Implementierung erforderlich oder sinnvoll ist, würde ich vor Veröffentlichung anhand der dann geltenden Apple-Dokumentation prüfen.

## 4. Blindurteil: KI-Standard oder Design-Agentur?

Bewertet wird die sichtbare Gestaltung, nicht die tatsächliche Urheberschaft.

**Legende:** – = nicht erkennbar · △ = teilweise vorhanden · ● = deutlich vorhanden.

| Typisches KI-Muster | S4 V4 | S5 V2 | S6 V3 |
|---|:---:|:---:|:---:|
| Gleich runde Karten mit weichem Schatten | – | – | – |
| 2×2-Kacheln mit Zahl und grauem Untertitel | – | – | – |
| Symbol im farbigen Kreis vor jeder Zeile | – | – | – |
| Begrüßungskopf | – | – | – |
| Fortschrittsring als Hauptelement | – | – | – |
| Verläufe oder Glasoptik | – | – | – |
| Emoji | – | – | – |
| Funkel-Symbole | – | – | – |
| Systemschrift ohne erkennbare Rangordnung | – | – | – |
| Überall Titel und grauer Untertitel | △ | △ | △ |
| Gleiche Abstände überall | △ | △ | – |
| Zentrierte Leer-Zustände | – | – | – |
| Jede Seite nach derselben Schablone | – | – | – |

Die letzte Zeile ist anhand der drei vorliegenden Favoriten beurteilt, nicht anhand der gesamten App. Leer-Zustände sind in diesen Bildern nicht gezeigt; ihr tatsächliches Design bleibt offen.

### Bildschirm 4 – V4

**Blindurteil: Agentur.**

Der stärkste Entwurf der Runde.

Die aufklappbare Angebotsliste ist keine beliebige Liste mit Unternehmensfarben, sondern um eine konkrete Arbeitssituation herum gestaltet. Kunde, Betrag, Leistungsumfang und Handlung gehören sichtbar zusammen. Der gelbe Knopf ist nicht dekorativ, sondern funktional begründet.

Was noch nach unfertigem Prototyp aussieht:

- Das kleine Dreieck unmittelbar hinter dem Kundennamen.
- Der unterstrichene Abschlagslink unter dem großen Knopf.
- Die sehr regelmäßige Wiederholung nahezu identischer Angebotszeilen.

Die Wiederholung ist bei einer Geschäftsliste allerdings eher Vorteil als KI-Indiz. Hier würde ich nicht aus Angst vor einem KI-Look künstlich unterschiedliche Zeilen gestalten.

### Bildschirm 5 – V2

**Blindurteil: Agentur, aber fachlich noch nicht ausgereift.**

Die Prüfliste hat eine glaubwürdige Verbindung zur Zielgruppe. Sie wirkt wie eine Arbeitskontrolle und nicht wie ein dekoratives Dashboard. Die Seite besitzt eine eigene, fachlich motivierte Informationsarchitektur.

Problematisch sind nicht die typischen KI-Dekorationen, sondern die **KI-typische Anhäufung scheinbar hilfreicher Funktionen**:

- Vollständige Prüfliste.
- Fortschrittszählung.
- Warnung.
- Formatumschalter.
- Steuerberaterhinweis.
- Teilen.
- Manuelle Versandmarkierung.
- Zahlungserinnerung.

Jedes Element für sich lässt sich begründen. Zusammen fehlt die letzte redaktionelle Entscheidung darüber, was der Nutzer **jetzt** wirklich braucht.

Eine gute Agentur würde hier vor allem streichen.

### Bildschirm 6 – V3

**Blindurteil: Agentur.**

„So steht es auf Ihren Rechnungen“ ist der stärkste konzeptionelle Gedanke dieses Bildschirms. Die App zeigt das Ergebnis der Einstellungen, statt lediglich ihre interne Datenstruktur abzubilden.

Auch die explizite Abo-Verwaltung wirkt durchdacht. Preis, Laufzeit und Status sind keine künstlichen Verkaufselemente, sondern Informationen, die ein zahlender Kunde tatsächlich benötigt.

Das verbleibende Risiko ist die Häufung schwarzer Rahmen. Wenn jede inhaltliche Gruppe mit derselben Strichstärke eingefasst wird, entsteht auf Dauer eine mechanische Drahtgitteroptik. Der Zollstock-Stil braucht nicht um jedes Element einen Kasten.

### Übergreifendes Blindurteil

**[Schätzung]** Die drei Gewinner zusammen wirken eher wie ein zusammenhängender Entwurf einer spezialisierten Produktdesign-Agentur als wie ein mit Standardvorgaben generiertes Abo-App-Frontend.

Dafür sprechen:

- Eine tatsächlich wiedererkennbare typografische Identität.
- Wiederkehrende, funktional eingesetzte Gestaltungsmerkmale.
- Unterschiedliche Seitenarchitekturen für unterschiedliche Aufgaben.
- Keine Abhängigkeit von modischen Effekten.
- Ein grundsätzlich nachvollziehbarer Bezug zur Arbeitswelt der Zielgruppe.

Die größte gestalterische Gefahr ist inzwischen nicht der klassische KI-Look, sondern **übertriebene Konsequenz beim Zollstock-Stil**: zu viele Rahmen, zu viele Versalien, zu viel schmale Schrift und zu wenig Unterschied zwischen wichtigen und nebensächlichen Informationen.

Die deutlichsten KI-Standard-Kandidaten unter den Verlierern sind für mich **S5 V5** mit seinem überdimensionierten Fortschrittsring und **S6 V4** mit seinem Diagramm und den sechs gleichwertigen Einstellungskacheln.

## 5. Schluss

| Bildschirm | Mein Platz 1 | Summe | Abstand sichtbar | Aufbau | KI-Standard / Agentur | Einwand mit Gewicht „hoch“ |
|---|---|---:|---:|---:|---|---|
| **4 – Angebote und Umwandlung** | **V4** | **4,40/5** | **4/6** ✓ | **5/6** ✓ | Agentur | **Nein.** Netto-/Brutto-Kennzeichnung und Abschlagslogik vor Umsetzung korrigieren. |
| **5 – Senden und E-Rechnung** | **V2** | **3,80/5** | **4/6** ✓ | **5/6** ✓ | Agentur | **Ja.** Fehlende Käuferreferenz trotz optisch verfügbarer XRechnungsaktion; unzureichend differenzierte Pflichtangabenprüfung. |
| **6 – Mehr** | **V3** | **4,20/5** | **3/6** ✗ | **4/6** ✓ | Agentur | **Ja.** Verbindliche sichtbare Abstandsschwelle verfehlt; Firmenkopf gestalterisch weiterentwickeln und erneut prüfen. |

**Meine Entscheidung für die nächste Designrunde: S4 V4, S5 V2, S6 V3.**

- **S4 V4:** Gestaltung grundsätzlich freigeben, Detailkorrekturen einarbeiten.
- **S5 V2:** Konzept weiterverfolgen, aber fachliche Prüfung und Fehlerablauf vor der gestalterischen Freigabe überarbeiten.
- **S6 V3:** Produktgedanken beibehalten, visuelle Eigenständigkeit gezielt erhöhen und Abstand erneut bewerten.

Der wichtigste Produktgrundsatz für Handfest sollte sein: **Die App darf dem Handwerker Arbeit abnehmen, aber nicht mehr Sicherheit behaupten, als sie tatsächlich herstellen kann.** Gerade bei E-Rechnungen und Abonnements ist das wichtiger als eine besonders beeindruckende Oberfläche.
