# Gegenlesen: design-handfest-2

Stand: 2026-12-14 20:41 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/frage-design-handfest-1a.md docs/qualitaet/gegenlesen/frage-design-handfest-1b.md docs/qualitaet/gegenlesen/frage-design-handfest-1c.md docs/qualitaet/gegenlesen/stellungnahme-design-handfest-1.md docs/qualitaet/gegenlesen/eingabe/design-handfest/neutral-s2-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/neutral-s6-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s6-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/neutral-s1-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/neutral-s4-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s4-v4.jpg · geschätzte Kosten: 0.50 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## Nur scheinbar übernommen

Die Stellungnahme setzt an mehreren Stellen die **Wahl einer Variante mit der Übernahme der dazugehörigen Verbesserungen gleich**. Das ist nicht dasselbe.

Mir liegen die Stellungnahme und vier Bildpaare vor. Der geänderte Quellcode, eine lauffähige App und eine eigenständige überarbeitete Bauvorgabe liegen mir nicht vor. Ich unterscheide deshalb zwischen einer verbindlichen Zusage, einer sichtbaren Änderung und einer nachgewiesenen Umsetzung.

| Bildschirm | Behauptete Übernahme | Tatsächlicher Stand | Gewicht |
|---|---|---|---|
| **1 – Start** | V4 mit eindeutigen Zahlungsgruppen | Die Stellungnahme nennt weiterhin „Überfällig / Offen / Bezahlt“. Die beanstandete Mehrdeutigkeit bleibt. Auch das Bild zeigt „Offen“ und „6 Tage über Ziel“. | Mittel |
| **1 – Start** | Arbeitsliste für den täglichen Einsatz | Suche bleibt, Filter entfallen. Ein- und ausklappbare Gruppen oder eine andere Lösung für große Rechnungsbestände sind nicht beschrieben. | Mittel |
| **2 – Rechnung** | V2 mit freier Positionseingabe und Belegkopf | Als nächster Bauauftrag ausdrücklich übernommen. Im vorgelegten Bild stehen aber weiterhin „+ Position aus Artikelliste“, drei Metadatenkästen und kein erkennbares Rechnungsdatum. | Mittel, bis zur Umsetzung |
| **3 – Neu** | Vereinfachung auf zwei Dokumenttypen | Inhaltlich übernommen. Die Erklärungssätze wurden laut Stellungnahme jedoch nur gekürzt, nicht entfernt. Das Verhalten des aktiven Reiters bleibt unbeschrieben. | Niedrig |
| **4 – Angebote** | V4 einschließlich sicherer Umwandlung | Der feste Abschlag von 30 % wurde ausdrücklich beibehalten. Die Erklärung der Netto- und Bruttobeträge fehlt weiterhin. | Mittel bis hoch |
| **5 – Senden** | Einwand „hoch“ behoben | Der widersprüchliche XML-Export wird offenbar verhindert. Stattdessen wechselt die App auf PDF. Damit ist das ursprüngliche Problem nur teilweise gelöst. | **Hoch** |
| **6 – Mehr** | V3 mit Firmenvorschau | Die Stellungnahme übernimmt ausdrücklich den alten Knopf „Briefkopf bearbeiten“ und die ausführliche Anzeige von Steuer- und Bankdaten. Die geforderte zustandsabhängige Abo-Anzeige wird nicht erwähnt. | Mittel |
| **7 – Gesamtbild** | V2 als gemeinsamer Ablauf | Der bisherige Ablauf V2 beginnt mit Start V2. Gewählt wurde jetzt Start V4. Damit existiert der beschlossene Gesamtablauf in der bisher bewerteten Form nicht mehr. | Mittel |

### Besonders problematisch: Bildschirm 5

Die Stellungnahme schreibt:

> Einwand „hoch“ behoben: Fehlt eine Pflichtangabe der E-Rechnung, wird nur das PDF geteilt (Knopf „PDF teilen“), XML erst wenn vollständig.

Der ursprüngliche Einwand hatte mehrere Bestandteile:

| Anforderung | Stand laut Stellungnahme |
|---|---|
| Keine fehlerhafte XRechnung anbieten | Übernommen |
| Fehlende Käuferreferenz unmittelbar ergänzen | Übernommen |
| Käuferreferenz und Bestellnummer unterscheiden | Übernommen |
| Allgemeine Rechnungsangaben von formatspezifischen Angaben unterscheiden | Nicht ausreichend beschrieben |
| Technische Prüfung der erzeugten XRechnung | Nicht beschrieben |
| Gewählte Ausgabeart nicht eigenmächtig ändern | Nicht erfüllt, sofern automatisch auf PDF gewechselt wird |
| Fehlende zwingende Angaben durch eine passende Hauptaktion beheben | Nicht erfüllt |

**Der Einwand „hoch“ ist nicht erledigt.** Die Stellungnahme beschreibt eine andere Fehlerbehandlung, aber noch keine ausreichend sichere.

## Ablehnungen, denen ich widerspreche (mit neuem Argument)

Die Stellungnahme enthält keine vollständige Liste ausdrücklich verworfener Einwände. Ich behandle deshalb nur solche Entscheidungen als Ablehnung, bei denen eine entgegenstehende Lösung ausdrücklich beschrieben wird.

### 1. Automatischer Wechsel von XRechnung auf PDF – hoch

**Entscheidung der Verfasser:** Wenn eine notwendige Angabe fehlt, wird nur das PDF angeboten.

**Neues Argument:** Die App verändert damit unter Umständen den geschäftlichen Auftrag des Nutzers.

Ein konkreter Fall:

1. Der Handwerker erstellt eine Rechnung für einen öffentlichen Auftraggeber.
2. Der Auftraggeber verlangt eine XRechnung.
3. Die Käuferreferenz fehlt.
4. Die App bietet als gelbe Hauptaktion „PDF teilen“ an.
5. Der Handwerker nutzt diese Aktion und hält seine Aufgabe für erledigt.

Die App hat technisch keinen unvollständigen XML-Datensatz ausgegeben. Trotzdem hat sie den Nutzer möglicherweise zum falschen Arbeitsergebnis geführt.

Ein PDF ist in diesem Fall kein Ersatz für die verlangte XRechnung.

Das Problem liegt nicht mehr beim Dateiexport, sondern bei der **Erhaltung der Nutzerentscheidung**. Eine ausdrücklich gewählte XRechnung muss ausgewählt bleiben, bis der Nutzer selbst die Ausgabeart ändert.

### 2. Fester Abschlag von 30 % – hoch, falls bereits produktiv nutzbar

**Entscheidung der Verfasser:** „Abschlag 30 %“ bleibt als Textverweis erhalten.

**Neues Argument:** Der vorgelegte Beispielbetrag erzeugt bereits einen konkreten Rundungsfall.

| Rechnungsschritt | Betrag |
|---|---:|
| Angebot brutto | 10.430,35 € |
| 30 % davon | 3.129,105 € |
| Abschlag, kaufmännisch gerundet | 3.129,11 € |
| 70 % davon | 7.301,245 € |
| Rest, unabhängig kaufmännisch gerundet | 7.301,25 € |
| Summe beider Rechnungen | **10.430,36 €** |

Das wäre ein Cent mehr als das Angebot.

Das ist kein Nachweis, dass der Quellcode falsch rechnet. Es zeigt aber, dass die vermeintlich einfache Nebenaktion eine eigene Abrechnungslogik braucht.

Hinzu kommen bereits geleistete Zahlungen, weitere Abschläge, geänderte Leistungen und unterschiedliche Steuersätze.

Wenn die Funktion tatsächlich Rechnungen erzeugt, reicht es nicht, den Prozentsatz fest einzubauen und die Aktion optisch zurückzustufen.

### 3. „Offen“ als Gegenstück zu „Überfällig“ – mittel

**Entscheidung der Verfasser:** Die drei Gruppen heißen weiterhin „Überfällig“, „Offen“ und „Bezahlt“.

**Neues Argument:** Auch mein eigener früherer Vorschlag „Noch nicht fällig“ reicht nicht für alle Fälle.

Es fehlt der Fall **heute fällig**.

Eine Rechnung, die heute fällig ist, ist weder überfällig noch im üblichen Wortsinn noch nicht fällig. Außerdem können Rechnungen ohne hinterlegtes Fälligkeitsdatum vorkommen.

Damit ist die Frage nicht allein durch eine andere Überschrift lösbar. Es braucht eine vollständige Zuordnungsregel.

Der vorgelegte Bildschirm zeigt außerdem:

- Überfällig: 3.570,00 €
- Offen: 4.584,92 €

Wer wissen möchte, wie viel Geld insgesamt noch aussteht, muss beide Werte addieren. Das Ergebnis lautet 8.154,92 €.

Die Gruppen dürfen bleiben. Ihre Überschriften müssen aber eindeutig erklären, welche Forderungen jeweils enthalten sind.

### 4. „Briefkopf bearbeiten“ trotz weiterer Firmeneinstellungen – mittel

**Entscheidung der Verfasser:** Die Bezeichnung bleibt.

**Neues Argument:** Der gezeigte Bereich enthält mit „Zahlungsziel 14 Tage“ und „§ 19: nein“ Einstellungen, die nicht bloß das Erscheinungsbild des Briefkopfs betreffen.

Eine Änderung des Steuerstatus kann die Berechnung zukünftiger Rechnungen beeinflussen. Eine Änderung des Zahlungsziels kann deren Fälligkeit verändern.

Wer solche Angaben sucht, hat keinen zwingenden Grund, sie hinter „Briefkopf bearbeiten“ zu vermuten.

Die Bezeichnung verschleiert damit nicht nur den Umfang der Bearbeitung, sondern auch die möglichen Folgen einer Änderung.

## Ablehnungen, die ich akzeptiere

### 1. Neue Bewertung des sichtbaren Abstands zu V1

**Ich nehme meinen früheren Einwand „hoch“ für Bildschirm 2 und Bildschirm 6 zurück.**

Die neue Vergleichsgrundlage verändert das Ergebnis tatsächlich. Die frühere Nachzeichnung hatte wesentliche Unterschiede bereits beseitigt.

Die folgende Bewertung bezieht sich ausschließlich auf die jetzt vorgelegten Bildpaare. Ob die neutralen Nachzeichnungen den aktuellen Marktführer vollständig und genau wiedergeben, ist damit nicht unabhängig überprüft.

#### Bildschirm 2 – Rechnung V2 gegenüber neutraler V1

| Merkmal | Neues Urteil | Begründung |
|---|---|---|
| Farbe | **Anders** | Blauer Hauptknopf und hellgraue Flächen gegenüber Schwarz-Gelb und weißen Arbeitsflächen. |
| Schrift | **Anders** | Breite, systemnahe Schrift gegenüber schmalen, kräftigen Überschriften und eigener Schrifthierarchie. |
| Formen | **Anders** | Weiche, abgerundete Gruppen gegenüber eckigen schwarzen Konturen. |
| Symbole | **Anders** | Kamera, Fotoflächen und Unterschriftsdarstellung statt überwiegend Navigationspfeilen. |
| Startanordnung | **Anders** | Kunde zuerst statt Bearbeiten/Vorschau und Von/An. |
| Wortwahl | **Anders** | Eigene Bezeichnungen für Kunde, Leistungsdaten, Fotoeingabe und Versandweg. |

**Sichtbarer Abstand: 6/6 statt bisher 3/6.**  
**Aufbau: 3/6, unverändert ausreichend.**

Die geforderte Mindestdistanz ist erfüllt.

Der Belegkopf muss deshalb nicht mehr aus Gründen der Eigenständigkeit umgestaltet werden. Seine Überarbeitung bleibt aus Gründen der Bedienbarkeit notwendig.

#### Bildschirm 6 – Mehr V3 gegenüber neutraler V1

| Merkmal | Neues Urteil | Begründung |
|---|---|---|
| Farbe | **Anders** | Blau-graue Systemgestaltung gegenüber Schwarz-Gelb mit eigener dunkler Navigation. |
| Schrift | **Anders** | Deutlich unterschiedliche Überschriften und Schriftrollen. |
| Formen | **Anders** | Eine abgerundete Einstellungsgruppe gegenüber getrennten, kantigen Inhaltsbereichen. |
| Symbole | **Anders** | Firmenkürzel, Bearbeitungsstift und abweichende Navigation statt durchgehender Symbolspalte. |
| Startanordnung | **Anders** | Firmenvorschau und Abo-Status statt reiner Einstellungsliste. |
| Wortwahl | **Anders** | Ergebnisbezogene Firmenvorschau und direkte Abo-Verwaltung statt allgemeiner Einstellungsbegriffe. |

**Sichtbarer Abstand: 6/6 statt bisher 3/6.**  
**Aufbau: 4/6, unverändert ausreichend.**

Auch hier ist die Mindestdistanz erfüllt.

Meine frühere Forderung nach einer zusätzlichen schwarz-gelben Firmenkopfzone ziehe ich ausdrücklich zurück. Sie ist für den Abstand nicht mehr erforderlich und könnte die Seite unnötig verdichten.

#### Ergebnis aller vorgelegten Bildpaare

| Bildschirm | Sichtbar vorher | Sichtbar jetzt | Aufbau | Abstand erfüllt |
|---|---:|---:|---:|---|
| 1 – Start V4 | 4/6 | 6/6 | 3/6 | Ja |
| 2 – Rechnung V2 | 3/6 | 6/6 | 3/6 | Ja |
| 4 – Angebote V4 | 4/6 | 6/6 | 5/6 | Ja |
| 6 – Mehr V3 | 3/6 | 6/6 | 4/6 | Ja |

Für Bildschirm 3, 5 und 7 fehlen neue Vergleichspaare. Dort nehme ich keine neue Abstandswertung vor.

### 2. Einheitliches Plus mit Auswahl statt kontextabhängigem Erstellen

**Ich akzeptiere die Entscheidung für zwei Dokumenttypen im Plus-Blatt.**

In meiner früheren Einzelbewertung von Bildschirm 3 hatte ich diese Lösung bevorzugt. In der Ablaufbewertung von Bildschirm 7 hatte ich dagegen einen kontextabhängigen Einstieg empfohlen.

Beide Forderungen lassen sich nicht vollständig gleichzeitig erfüllen.

Nach der Reduktion auf zwei Dokumenttypen überwiegt für mich die eindeutige Bedienung. Insbesondere im Kundenbereich und unter „Mehr“ muss der Nutzer keine wechselnde Bedeutung derselben Schaltfläche lernen.

Den zusätzlichen Tipp akzeptiere ich. Ich halte nicht mehr an der Forderung nach einem kontextabhängigen Plus fest.

### 3. Manuelle Versandmarkierung

**Ich akzeptiere die Entscheidung, dass Teilen allein keinen Versandstatus setzt.**

Die bewusste Aktion „Als gesendet markieren“ löst das ursprüngliche Problem der unberechtigten Versandbehauptung.

Eine automatische Erkennung der tatsächlichen Zustellung verlange ich nicht.

Die Folgen dieser Entscheidung für die Rechnungsliste sind allerdings noch nicht geregelt. Das ist ein neuer Einwand, kein Festhalten an der alten Forderung.

### 4. Verzicht auf Geschwindigkeitsversprechen

**Ich ziehe den früheren Einwand „hoch“ gegen die unbelegten Tippzahlen zurück.**

Wenn keine feste Anzahl von Tipps mehr versprochen wird, ist auch kein entsprechender Nachweis für eine solche Werbeaussage erforderlich.

Die Bediengeschwindigkeit bleibt ein Gegenstand späterer Nutzertests, aber kein Grund mehr, die Designentscheidung zu blockieren.

## Neue gewichtige Einwände

### 1. Der neue Ablauf hat keinen klaren Platz für unversendete Rechnungen

**Gewicht: hoch**

Dieser Einwand entsteht aus der Kombination von drei Entscheidungen:

- Bildschirm 1 enthält nur die Gruppen „Überfällig“, „Offen“ und „Bezahlt“.
- Bildschirm 4 erzeugt aus Angeboten Rechnungen.
- Bildschirm 5 setzt beim Teilen keinen Versandstatus.

Folgender Fall muss deshalb beantwortet werden:

1. Der Nutzer wandelt ein angenommenes Angebot in eine Rechnung um.
2. Er beginnt die Bearbeitung.
3. Er verlässt die App, ohne die Rechnung zu versenden.
4. Zwei Wochen später öffnet er die Rechnungsliste.

Wo befindet sich diese Rechnung?

| Mögliche Zuordnung | Problem |
|---|---|
| Offen | Eine noch nicht ausgegebene Rechnung erscheint unter den ausstehenden Forderungen. |
| Überfällig | Der Nutzer könnte eine Zahlungserinnerung für eine nicht versendete Rechnung vorbereiten. |
| Nicht in der Liste | Der Entwurf ist möglicherweise schwer wiederzufinden. |
| Eigene Entwurfsgruppe | In der bisherigen Vorgabe nicht beschrieben. |

Dasselbe Problem entsteht, wenn der Nutzer eine Rechnung tatsächlich außerhalb der App versendet, aber die manuelle Versandmarkierung vergisst.

Die App braucht voneinander getrennte Angaben für:

- Bearbeitungsstand,
- Versandstand,
- Zahlungsstand,
- Fälligkeit.

Diese Angaben müssen nicht alle gleichzeitig auf dem Bildschirm stehen. Die App muss sie aber unterscheiden können.

**Eine Rechnung darf nicht allein aufgrund ihres gespeicherten Fälligkeitsdatums zur Zahlungserinnerung vorgeschlagen werden, wenn ihr Versand nicht bestätigt ist.**

### 2. „Vollständig“ ist weiterhin nicht gleich „technisch gültig“

**Gewicht: hoch**

Die Stellungnahme sagt:

> XML erst wenn vollständig.

Eine Datei kann alle vorgesehenen Angaben enthalten und trotzdem technisch ungültig sein.

Beispiele:

- Ein Betrag stimmt nicht mit der Summe seiner Bestandteile überein.
- Eine Maßeinheit wurde nicht in der erforderlichen Form ausgegeben.
- Eine Steuerangabe passt nicht zum ausgewählten Steuerfall.
- Ein Datum ist vorhanden, aber technisch falsch formatiert.
- Zwei ausgefüllte Felder widersprechen sich.

Die Prüfung der Eingabefelder und die Prüfung der erzeugten XML-Datei sind zwei verschiedene Arbeitsschritte.

Die Vorgabe muss festlegen, was tatsächlich geprüft wird und was die App anschließend behaupten darf.

Dazu kommt ein bisher nicht behandelter Fall: Der Nutzer ändert eine Position, nachdem die XRechnung bereits erfolgreich geprüft wurde. Dann darf das alte Prüfergebnis nicht weiter gelten.

### 3. Die Firmenvorschau vermischt Dokumentinhalt und interne Einstellungen

**Gewicht: mittel**

Bildschirm 6 trägt die Überschrift:

> SO STEHT ES AUF IHREN RECHNUNGEN

Darunter steht unter anderem:

> Zahlungsziel 14 Tage · § 19: nein

Wenn dieser Text nicht in genau dieser Form auf der tatsächlichen Rechnung erscheint, ist die Überschrift falsch.

Das betrifft auch das Firmenkürzel „ML“. Ist es Bestandteil des späteren Dokuments oder nur ein Platzhalter in der App?

Die neue Firmenvorschau muss sich entscheiden:

- Entweder sie zeigt einen tatsächlichen Ausschnitt der Rechnung.
- Oder sie zeigt eine Zusammenfassung der Firmeneinstellungen.

Eine Mischung aus beiden sollte nicht als tatsächliche Dokumentvorschau bezeichnet werden.

### 4. Änderungen der Firmendaten können alte Dokumente unbemerkt verändern

**Gewicht: hoch, sofern nicht bereits technisch ausgeschlossen**

Die neue Firmenvorschau macht einen bisher nicht behandelten Fall sichtbar.

Ein Handwerker ändert beispielsweise seine Bankverbindung.

Was passiert, wenn er danach eine bereits ausgestellte Rechnung aus dem Vormonat erneut öffnet und als PDF teilt?

Die App darf die damals ausgestellte Rechnung nicht stillschweigend mit der neuen IBAN erzeugen. Dasselbe gilt für Firmenanschrift, Steuerangaben, Logo und Zahlungsbedingungen.

Die Überarbeitung von Bildschirm 6 braucht deshalb eine klare Regel für bestehende Dokumente.

Dieser Einwand betrifft nicht die sichtbare Gestaltung allein. Er betrifft das Vertrauen in die gesamte Dokumentverwaltung.

Aus dem vorgelegten Material lässt sich nicht feststellen, ob der Quellcode dieses Problem bereits löst.

### 5. Die Angebotsliste kann zur doppelten Abrechnung führen

**Gewicht: hoch, sofern keine Zuordnung zu bestehenden Rechnungen vorhanden ist**

Bildschirm 4 kennt den Zustand „Abgerechnet“. Das reicht für den neuen Ablauf nicht aus.

Es muss mindestens zwischen folgenden Fällen unterschieden werden:

| Angebotszustand | Sinnvolle Hauptaktion |
|---|---|
| Angenommen, noch keine Rechnung | In Rechnung umwandeln |
| Rechnungsentwurf vorhanden | Rechnungsentwurf öffnen |
| Abschlagsrechnung vorhanden | Abrechnung fortsetzen |
| Vollständig abgerechnet | Rechnung ansehen |

Der kritische Fall ist nicht nur die bereits vollständig abgerechnete Leistung.

Es genügt, wenn der Nutzer zweimal auf „In Rechnung umwandeln“ tippt, nachdem er den ersten Rechnungsentwurf verlassen hat. Ohne Verknüpfung zwischen Angebot und Entwurf können zwei Rechnungen für denselben Auftrag entstehen.

Die Stellungnahme beschreibt diese Verknüpfung nicht.

### 6. Das Gesamtbild V2 ist nicht mehr der beschlossene Ablauf

**Gewicht: mittel**

Die bisherige Bewertung von Bildschirm 7 bezog sich auf:

> Start V2 → Rechnung V2 → Senden V2

Nun gilt tatsächlich:

> Start V4 → Neu V2, vereinfacht → Rechnung V2, überarbeitet → Senden V2, verändert

Das ist eine andere Kombination.

Insbesondere folgende Wechselwirkungen wurden bisher nicht gemeinsam gezeigt:

- Rückkehr aus dem Editor zur gruppierten Rechnungsliste.
- Wiederfinden eines Rechnungsentwurfs.
- Rückkehr nach abgebrochenem Teilen.
- Rückkehr nach erfolgreichem Teilen ohne Versandmarkierung.
- Übergang vom angenommenen Angebot zum Rechnungsentwurf.

Die frühere Gesamtbewertung von 3,95/5 und der damalige Abstand von 4/6 dürfen nicht ungeprüft auf diese neue Kombination übertragen werden.

Eine neue Darstellung des tatsächlichen Ablaufs ist erforderlich. Eine weitere Runde mit fünf grundsätzlich verschiedenen Designvarianten dagegen nicht.

## Vorschläge im Wortlaut

### 1. Bildschirm 1 – Rechnungsgruppen und Zahlungsstatus

> Die Rechnungsliste unterscheidet Entwürfe, ausgestellte Rechnungen, Versandstand und Zahlungsstand.
>
> Nicht abgeschlossene Rechnungen bleiben als „Entwürfe“ unmittelbar erreichbar. Sie fließen nicht in die Summen der ausstehenden Forderungen ein.
>
> Rechnungen mit ungeklärtem Versandstand erhalten einen sichtbaren Hinweis „Versand nicht bestätigt“. Die App bietet für diese Rechnungen keine unmittelbare Zahlungserinnerung an.
>
> Die Zahlungsgruppen heißen:
>
> - Überfällig
> - Heute fällig
> - Später fällig
> - Ohne Fälligkeitsdatum
> - Im Dezember bezahlt
>
> Leere Gruppen werden ausgeblendet. Die Monatsbezeichnung richtet sich nach dem angezeigten Zeitraum.
>
> Jede Gruppe zeigt Anzahl und Summe. Gruppen lassen sich ein- und ausklappen. Die Suche erfasst auch Entwürfe und Rechnungen aus eingeklappten Gruppen.
>
> Bei teilweise bezahlten Rechnungen zählt nur der noch ausstehende Betrag zur offenen Forderung.
>
> Eine Zahlungserinnerung öffnet zunächst eine Vorschau mit Empfänger, Rechnungsnummer, Fälligkeit und noch ausstehendem Betrag. Sie wird nicht unmittelbar verschickt.

### 2. Bildschirm 2 – Verbindlicher Bauauftrag

> Hauptaktion für die Eingabe ist „+ Position hinzufügen“. Sie führt unmittelbar zur freien Eingabe einer Leistung. Die Auswahl aus der Artikelliste ist eine zweite Möglichkeit.
>
> Der Belegkopf zeigt Rechnungsnummer, Rechnungsdatum, Leistungsdatum oder Leistungszeitraum und Zahlungsziel. Diese Angaben stehen in einem zusammenhängenden Bereich und wechseln bei wenig Platz untereinander.
>
> Die Fotoeingabe heißt „Positionen aus Foto vorschlagen“. Unbestätigte Vorschläge werden weder in die Anzahl der Rechnungspositionen noch in die Rechnungssumme eingerechnet.
>
> Zwischensumme, Rabatt, Umsatzsteuer und Gesamtbetrag werden jeweils eindeutig bezeichnet. Bei großer Schrift stehen Bezeichnung und Betrag nötigenfalls untereinander.
>
> Die untere Hauptaktion heißt „Rechnung prüfen“ und führt zur Prüfung und Ausgabe der Rechnung.

### 3. Bildschirm 4 – Angebot umwandeln und Abschläge

> „In Rechnung umwandeln“ erzeugt einen bearbeitbaren Rechnungsentwurf und öffnet ihn. Der Entwurf bleibt mit dem ursprünglichen Angebot verknüpft.
>
> Besteht bereits ein zugehöriger Rechnungsentwurf, lautet die Hauptaktion „Rechnungsentwurf öffnen“. Wiederholtes Tippen erzeugt keine weiteren Rechnungen.
>
> Abgerechnete Angebote zeigen die zugehörige Rechnungsnummer und ermöglichen das Öffnen der Rechnung.
>
> Die Nebenaktion heißt „Abschlagsrechnung erstellen“. Der Nutzer wählt anschließend Betrag oder Prozentsatz. Bereits abgerechnete Beträge werden berücksichtigt. Die Schlussabrechnung berücksichtigt auch Rundungsdifferenzen.
>
> Solange die vollständige Abschlags- und Schlussabrechnung nicht unterstützt wird, entfällt diese Nebenaktion.
>
> Vor der Umwandlung werden Nettobetrag, Umsatzsteuer und Bruttobetrag nachvollziehbar dargestellt.

Für den gezeigten Beispielauftrag:

```text
FAMILIE BRANDT                 ANGENOMMEN

Gerüst stellen                 2.150,00 €
Fassade reinigen, grundieren   2.520,00 €
Fassadenfarbe, 2 Anstriche     4.095,00 €

Netto                          8.765,00 €
Umsatzsteuer 19 %              1.665,35 €
Brutto                        10.430,35 €

[       IN RECHNUNG UMWANDELN          ]

Abschlagsrechnung erstellen
Angebot öffnen
```

### 4. Bildschirm 5 – Verbindliche Fehlerbehandlung

> Der Nutzer wählt die gewünschte Ausgabeart. Die App ändert diese Auswahl nicht selbstständig, wenn erforderliche Angaben fehlen.
>
> Allgemeine Fehler der Rechnung und zusätzliche Anforderungen der ausgewählten Ausgabeart werden getrennt dargestellt.
>
> Fehlt eine Angabe für die gewählte XRechnung, führt die Hauptaktion zur Ergänzung dieser Angabe. Eine reine PDF-Ausgabe bleibt nur dann als ausdrückliche Alternative wählbar, wenn sie für den betreffenden Vorgang zulässig ist. Sie wird nicht automatisch als gleichwertiger Ersatz angeboten.
>
> Die Anwendung unterscheidet zwischen vorhandenen Eingaben und einer erfolgreich technisch geprüften Ausgabedatei.
>
> Die Aussage „XRechnung technisch geprüft“ darf nur nach erfolgreicher Prüfung der tatsächlich erzeugten XML-Datei anhand des verwendeten Profils erscheinen.
>
> Änderungen an rechnungsrelevanten Daten machen frühere Prüfergebnisse ungültig. Vor der Ausgabe wird erneut geprüft.
>
> Teilen, Speichern, Versandbestätigung und Zahlungseingang sind getrennte Vorgänge.

**Darstellung bei fehlender Käuferreferenz:**

```text
RECHNUNG PRÜFEN

RE-2026-118
Hausverwaltung Ahornweg GmbH
1.469,42 €

AUSGABE
[ Nur PDF ] [ PDF + XRechnung ✓ ]

XRECHNUNG

Käuferreferenz fehlt

Tragen Sie die vom Empfänger
vorgegebene Käuferreferenz ein.

[ Käuferreferenz                    ]

[      KÄUFERREFERENZ ERGÄNZEN      ]
```

**Darstellung nach erfolgreicher Prüfung:**

```text
RECHNUNG PRÜFEN

RE-2026-118
Hausverwaltung Ahornweg GmbH
1.469,42 €

✓ Rechnungsangaben geprüft
✓ XRechnung technisch geprüft

RE-2026-118.pdf
RE-2026-118.xml

[     PDF UND XRECHNUNG TEILEN      ]
```

Wenn die technische Prüfung noch nicht umgesetzt ist, darf die zweite Erfolgsaussage nicht erscheinen.

### 5. Bildschirm 6 – Firmendaten und bestehende Rechnungen

> Die Übersicht trägt die Überschrift „Ihre Firmendaten“. Sie zeigt Firmenname, Anschrift und Logo. Steuer- und Banknummern werden in der Übersicht teilweise verdeckt.
>
> Interne Einstellungen, insbesondere Steuerstatus und Zahlungsziel, werden von der tatsächlichen Dokumentvorschau getrennt.
>
> Die Hauptaktion heißt „Firmendaten bearbeiten“.
>
> Eine mit „So sieht Ihre Rechnung aus“ bezeichnete Vorschau verwendet die tatsächliche Dokumentvorlage und zeigt keine internen Einstellungswerte, die nicht auf der Rechnung erscheinen.
>
> Änderungen der Firmendaten dürfen bereits ausgestellte Rechnungen nicht nachträglich verändern. Beim erneuten Öffnen oder Ausgeben bleiben die ursprünglich verwendeten Angaben erhalten.
>
> Der Abo-Bereich zeigt den tatsächlichen Produktnamen, Preis, Abrechnungszeitraum und Verlängerungszustand. Bei ausgeschalteter Verlängerung steht „Läuft bis …“ statt „Verlängert am …“.

### 6. Bildschirm 7 – Gemeinsamer Ablauf

> Der verbindliche Gesamtablauf besteht aus Start V4, der vereinfachten Neu-Auswahl V2, Rechnung V2 mit überarbeitetem Belegkopf und Senden V2 mit getrennter Rechnungs- und Formatprüfung.
>
> Die bisherige Ablaufdarstellung V2 wird durch eine Darstellung dieser tatsächlich gewählten Kombination ersetzt.
>
> Vor der Freigabe werden mindestens folgende vollständige Arbeitswege geprüft:
>
> 1. Neue Rechnung mit frei eingegebener Position erstellen und als PDF ausgeben.
> 2. Rechnung als Entwurf verlassen und später fortsetzen.
> 3. Angenommenes Angebot in einen Rechnungsentwurf umwandeln und erneut öffnen.
> 4. XRechnung mit fehlender Käuferreferenz ergänzen und technisch prüfen.
> 5. Teilen abbrechen und zur Rechnung zurückkehren.
> 6. Rechnung außerhalb der App versenden und den Versand anschließend bestätigen.
> 7. Eine überfällige Rechnung mit bestätigtem Versand zur Erinnerung öffnen.
> 8. Firmendaten ändern und anschließend eine ältere ausgestellte Rechnung erneut öffnen.
>
> Erfolgskriterium ist jeweils das richtige Arbeitsergebnis, nicht eine festgelegte Anzahl von Tipps.

## Urteil: Gibt es noch Einwände mit Gewicht "hoch"? (ja/nein, welche)

**Ja.** Die Einwände mit hohem Gewicht betreffen inzwischen überwiegend die fachliche Arbeitslogik und nicht mehr die visuelle Eigenständigkeit.

### Zustimmung zur gemeinsamen Variantenwahl

| Bildschirm | Gemeinsame Wahl | Stimme ich zu? | Einwand „hoch“ |
|---|---|---|---|
| 1 – Start | V4 | **Ja** | **Ja:** Entwürfe, unbestätigter Versand und Erinnerungsberechtigung sind nicht ausreichend geregelt. |
| 2 – Rechnung | V2 | **Ja** | Nein, sofern der ausdrücklich zugesagte Bauauftrag verbindlich bleibt. Die sichtbare Mindestdistanz ist erfüllt. |
| 3 – Neu | V2, vereinfacht | **Ja** | Nein. |
| 4 – Angebote | V4 | **Ja** | **Ja, bedingt:** Doppelabrechnung und Abschlagslogik müssen ausgeschlossen beziehungsweise geregelt werden. |
| 5 – Senden | V2 | **Ja zur Struktur, nein zur beschriebenen Fehlerbehandlung.** | **Ja:** Automatischer PDF-Ersatz und fehlende verbindliche technische Validierung. |
| 6 – Mehr | V3 | **Ja** | **Ja, bedingt:** Bestehende Rechnungen dürfen durch spätere Firmenänderungen nicht verändert werden. Die sichtbare Mindestdistanz ist erfüllt. |
| 7 – Gesamtbild | V2 mit Start V4 | **Ja zur Kombination.** | **Ja:** Der vollständige Dokumentablauf ist noch nicht widerspruchsfrei festgelegt. |

### Verbleibende Einwände nach Priorität

| Priorität | Einwand | Bedingung für Erledigung |
|---|---|---|
| **Hoch 1** | XRechnung wird bei fehlenden Angaben durch PDF ersetzt. | Gewählte Ausgabeart erhalten und gezielte Fehlerbehebung anbieten. |
| **Hoch 2** | Vollständigkeit der Eingaben ersetzt offenbar die technische Prüfung. | Tatsächlich erzeugte XML-Datei prüfen und Prüfergebnisse nach Änderungen erneuern. |
| **Hoch 3** | Entwurfs-, Versand- und Zahlungszustände sind nicht vollständig aufeinander abgestimmt. | Eindeutige Zustandsregeln und sichere Erinnerungsaktion festlegen. |
| **Hoch 4** | Mögliche Doppelabrechnung und unvollständige Abschlagslogik. | Verknüpfung von Angebot und Rechnung nachweisen; Abschläge vollständig unterstützen oder vorerst entfernen. |
| **Hoch 5** | Mögliche nachträgliche Veränderung ausgestellter Rechnungen. | Unveränderte Wiedergabe bestehender Dokumente nachweisen. |

Die letzten beiden Punkte sind offene Nachweispflichten, keine festgestellten Programmfehler.

**Entscheidung:** Die Auswahl der sieben Designrichtungen kann abgeschlossen werden. Eine weitere breite Variantenrunde halte ich nicht für erforderlich. Die fachliche Freigabe zur Veröffentlichung ist dagegen verfrüht.

Für die nächste Runde benötige ich keine weiteren stilistischen Alternativen, sondern die tatsächlich überarbeiteten Bildschirme und einen durchgängigen Ablauf mit den beschriebenen Fehler- und Ausnahmefällen.
