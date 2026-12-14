# Gegenlesen: frage-prio-design-monatsrest-v2-1

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-monatsrest-soll.md docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/bon-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/bon-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/bon-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/bon-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/buchungen-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/buchungen-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/buchungen-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/buchungen-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/fix-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/fix-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/fix-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/fix-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/monat-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/monat-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/monat-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/monat-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/profil-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/profil-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/profil-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/profil-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/stil-A.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/stil-B.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/stil-C.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/stil-D.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/tippen-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/tippen-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/tippen-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/tippen-4.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/toepfe-1.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/toepfe-2.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/toepfe-3.jpg docs/qualitaet/gegenlesen/eingabe/design-monatsrest-v2/toepfe-4.jpg · geschätzte Kosten: 0.63 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Einzelbewertung aller Bildschirmvarianten

**Bewertungsgrundlage:**

- **Sicher:** Sichtbare Inhalte der 32 vorgelegten Bilder, rechnerische Zusammenhänge und Widersprüche zwischen Entwurf und Soll-Konzept.
- **Fachurteil:** Gestaltung, Verständlichkeit, Eigenständigkeit und erwartete Bediengeschwindigkeit. Das sind meine Bewertungen, keine Ergebnisse eines Nutzertests.
- **Schätzung:** SwiftUI-Aufwand, Verhalten bei großer Schrift und in acht Sprachen. Dafür liegen keine ausführbaren Prototypen vor.
- **Aus dem Gedächtnis:** Allgemeine Gestaltung und Bedienmuster von Finanzguru sowie iOS-Konventionen. Aktuelle Vergleichsbilder von Finanzguru liegen nicht vor. Die geforderten 3/6 beziehungsweise 4/6 Unterschiede kann ich deshalb nicht abschließend zertifizieren.

Bewertet wird der **tatsächlich sichtbare Entwurf**, nicht sein Potenzial nach einer Überarbeitung. Ein schöner Entwurf mit irreführenden Zahlen bekommt entsprechend schlechte C-Werte.

Berechnung: **Summe = 5A + 4B + 3C + 2D + 4E + 2F.**

### 1.1 Monat – Startbildschirm

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| monat-1.jpg | 3 | 3 | 3 | 4 | 5 | 2 | **68** | Sehr eigenständig, aber die Tageszahl verdrängt den namensgebenden Monatsrest und die vier Flaschen sind zu klein für längere Kategorienamen. |
| monat-2.jpg | 4 | 4 | 5 | 4 | 4 | 4 | **83** | Die beste nachvollziehbare Rechnung, allerdings muss der Blick erst durch drei Buchhaltungszeilen, bevor er die wichtigste Zahl erreicht. |
| **monat-3.jpg** | **5** | **4** | **4** | **5** | **5** | **3** | **89** | Überzeugende Hierarchie aus Monatsrest, Tagesbetrag, Rechnung und tatsächlichen Buchungen; die dreispaltigen Fixkosten und blassen Hilfstexte sind Schwachstellen. |
| monat-4.jpg | 4 | 4 | 4 | 4 | 4 | 4 | **80** | Ruhig und verständlich, aber Aufteilungsbalken und Monats-/Wochenumschalter beanspruchen Platz, ohne die heutige Entscheidung wesentlich zu erleichtern. |

**Urteil:** Monat 3 gewinnt klar. Monat 2 hat allerdings die bessere Erklärung der Rechnung. Diese würde ich zugänglich machen, ohne sie dauerhaft zur Hauptgestaltung zu erklären.

Monat 1 ist der mutigste Entwurf, aber strategisch falsch priorisiert: Die App heißt Monatsrest, nicht Tagesbudget.

### 1.2 Ausgabe tippen

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| tippen-1.jpg | 3 | 4 | 3 | 3 | 3 | 3 | **64** | Für Sammelausgaben brauchbar, für den häufigsten Fall einer einzelnen Ausgabe unnötig kompliziert; außerdem landen unterschiedlichartige Positionen gemeinsam in einem Topf. |
| **tippen-2.jpg** | **5** | **4** | **5** | **4** | **4** | **4** | **88** | Der Betrag dominiert, die Auswirkung auf den Tagesrest ist unmittelbar sichtbar und die Speicherwirkung des Kategorie-Tipps wird ausdrücklich erklärt. |
| tippen-3.jpg | 3 | 4 | 4 | 3 | 5 | 2 | **73** | Eigenständige Freitexteingabe mit interessanten Vorschlägen, aber unnötige Tastaturwechsel und sprachabhängige Erkennung gefährden die Geschwindigkeit. |
| tippen-4.jpg | 4 | 4 | 3 | 4 | 4 | 5 | **79** | Hervorragend skalierbare und ruhige Listenlösung, deren Pfeile allerdings weitere Unterseiten erwarten lassen statt einer unmittelbaren Buchung. |

**Urteil:** Tippen 2 ist der richtige Kernablauf. Tippen 4 ist die bessere Vorlage für die Darstellung bei großer Schrift.

Tippen 3 würde ich nicht für die erste Version bauen. Die App braucht keine zweite intelligente Eingabemethode, bevor die erste zuverlässig und schnell funktioniert.

### 1.3 Bon – Ergebnis nach dem Fotografieren

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| bon-1.jpg | 3 | 4 | 2 | 3 | 4 | 4 | **67** | Die Summe ist ausgezeichnet sichtbar, aber Topf und weitere Buchungsdaten fehlen, während „1 von 2“ einen zusätzlichen Schritt ankündigt. |
| bon-2.jpg | 3 | 3 | 3 | 2 | 3 | 2 | **56** | Die Einkaufspositionen sind nachvollziehbar, doch die Zweckentfremdung von Häkchen als Kategoriezuordnung ist fehleranfällig und die Buchungsaufteilung zu unauffällig. |
| **bon-3.jpg** | **5** | **4** | **3** | **5** | **5** | **4** | **88** | Die Zuordnung markierter Bonstellen zu den erkannten Werten ist eine hervorragende eigene Idee, allerdings fehlen ein sichtbares Buchungsdatum und ein allgemeiner KI-Hinweis. |
| bon-4.jpg | 4 | 3 | 2 | 3 | 5 | 2 | **68** | Inhaltlich ambitioniert und ausdrücklich als KI-Schätzung gekennzeichnet, aber der tatsächliche Buchungszustand vor beziehungsweise nach „Aufteilen“ und die Datenschutzbehauptung bleiben widersprüchlich. |

**Urteil:** Bon 3 ist der stärkste eigenständige Einzelentwurf der gesamten Runde. Er benutzt den fotografierten Bon nicht als Dekoration, sondern als überprüfbare Quelle.

Bon 4 enthält mehrere ausgezeichnete Produktideen, ist aber kein guter Standardbildschirm. Er verlangt zu viele Entscheidungen gleichzeitig.

### 1.4 Buchungen

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| buchungen-1.jpg | 3 | 4 | 4 | 4 | 4 | 4 | **75** | Gute Tageskontrolle mit Wochenbezug, aber für das schnelle Wiederfinden einer älteren Buchung ist die Beschränkung auf einen ausgewählten Tag hinderlich. |
| buchungen-2.jpg | 4 | 3 | 2 | 4 | 3 | 4 | **66** | Nützliche Gruppierung nach Töpfen, jedoch stimmen die sichtbaren Lebensmittelbuchungen nicht mit der ausgewiesenen Gruppensumme überein. |
| **buchungen-3.jpg** | **5** | **3** | **3** | **5** | **5** | **3** | **82** | Suche, Filter und Tagesgruppen erfüllen die Kernaufgabe am besten, während wiederholte Vergleichsbalken und eng gesetzte Zusatzangaben die Liste überladen. |
| buchungen-4.jpg | 4 | 4 | 3 | 4 | 4 | 3 | **75** | Elegante Zeitachse, aber die winzigen Herkunftspunkte brauchen eine Legende, die Suche ist doppelt vorhanden und Tageszusammenfassungen fehlen. |

**Urteil:** Buchungen 3 gewinnt wegen seiner Funktion, nicht wegen seiner Informationsdichte. Das ist der Bildschirm, auf dem ich am meisten streichen würde.

Der Nutzer sucht hier in erster Linie eine Buchung. Er braucht nicht unter jedem einzelnen Datum erneut eine Haushaltsanalyse.

### 1.5 Töpfe

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| toepfe-1.jpg | 4 | 4 | 3 | 4 | 5 | 3 | **79** | Das große Gefäß schafft Wiedererkennung und erklärt einen einzelnen Topf gut, die übrigen Miniaturgefäße vermitteln ihren Zustand dagegen kaum. |
| toepfe-2.jpg | 2 | 3 | 2 | 3 | 4 | 3 | **56** | Als Monatsvergleich interessant, als Budgetübersicht ohne konkrete Restbeträge und mit erklärungsbedürftiger Skala ungeeignet. |
| **toepfe-3.jpg** | **5** | **4** | **2** | **4** | **4** | **5** | **81** | Die übersichtlichste und anpassungsfähigste Gesamtliste, allerdings zeigen die Zahlen den Rest und die Balken den Verbrauch, ohne diesen Richtungswechsel zu erklären. |
| toepfe-4.jpg | 4 | 2 | 4 | 3 | 5 | 1 | **68** | Die eigenständigste Budgetdarstellung mit nachvollziehbaren Summen, aber fünf nebeneinanderstehende Gefäße mit verkürzten Beschriftungen sind nicht belastbar lokalisierbar. |

**Urteil:** Knappster Wettbewerb der Runde. Töpfe 3 gewinnt als **Arbeitsoberfläche**, Töpfe 1 als **Markengestaltung**.

Töpfe 3 darf jedoch nicht unverändert gebaut werden. Der semantische Widerspruch zwischen Zahl und Balken ist für eine Finanz-App ein ernsthafter Mangel.

### 1.6 Fixkosten und Verträge

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| fix-1.jpg | 2 | 3 | 2 | 3 | 4 | 3 | **56** | Gute Spezialansicht für Kündigungen, aber keine vollständige Fixkostenübersicht und mit einer uneingeschränkten Erinnerungsaussage trotz Premium-Vorbehalt. |
| **fix-2.jpg** | **5** | **4** | **2** | **5** | **5** | **3** | **83** | Monatsbetrag, zeitlicher Verlauf und Trennung nach Fälligkeit sind ausgezeichnet, jedoch fehlen rechnerisch 6,20 € in den sichtbaren bezahlten Positionen. |
| fix-3.jpg | 2 | 4 | 4 | 4 | 4 | 3 | **68** | Sinnvolle Jahresperspektive mit nachvollziehbarer Hochrechnung, aber keine Antwort auf die unmittelbar wichtigere Frage nach den nächsten Zahlungen. |
| fix-4.jpg | 3 | 3 | 2 | 4 | 4 | 2 | **61** | Der Kalender vermittelt Termine gut, unterschlägt jedoch Centbeträge und bietet zu wenig Platz für mehrere Verträge am selben Tag. |

**Urteil:** Fix 2 ist strukturell deutlich überlegen. Fix 1 und Fix 3 sind mögliche spätere Unteransichten, keine konkurrierenden Hauptbildschirme.

Der zusätzliche Wert von Fix entsteht dadurch, dass man versteht, **welche Zahlungen bereits berücksichtigt sind**. Genau das macht Fix 2 am besten.

### 1.7 Profil und Einstellungen

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| profil-1.jpg | 4 | 4 | 2 | 5 | 3 | 5 | **74** | Vertraute iOS-Einstellungen und technisch unkompliziert, aber austauschbare Gruppenflächen sowie unvollständige Angaben zu Datenschutz und Abo. |
| profil-2.jpg | 3 | 4 | 3 | 2 | 5 | 2 | **68** | Eigenständiger, verständlicher Monatsüberblick und die beste Tariftransparenz, aber unterstrichene Werte im Fließtext sind schlechte Einstellungsbedienelemente. |
| **profil-3.jpg** | **5** | **4** | **3** | **4** | **4** | **5** | **84** | Die aufgeräumte Abschnittsliste deckt die wichtigsten Einstellungen ab und spricht den Bonversand an, widerspricht sich aber bei der lokalen Datenhaltung. |
| profil-4.jpg | 3 | 4 | 2 | 4 | 3 | 4 | **65** | Der große Abo-Block verdrängt die eigentliche Einstellungsaufgabe und formuliert den Übergang vom Testzeitraum zum kostenpflichtigen Abo missverständlich. |

**Urteil:** Profil 3 gewinnt. Die Tarifinformationen von Profil 2 sollten übernommen werden.

Ein Profil ist kein zweiter Bezahlbildschirm. Profil 4 optimiert sichtbar auf den Verkauf, bevor der Nutzer überhaupt seine Einstellungen gefunden hat.

### 1.8 Grundstile – zusätzliche vollständige Punktebewertung

Da ausdrücklich eine Bewertung je Bild verlangt ist, bewerte ich auch die vier Stilbilder nach dem gleichen Schlüssel. Der ausführliche Stilvergleich folgt unter Punkt 3.

| Bild | A | B | C | D | E | F | Summe | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| stil-A.jpg | 5 | 3 | 4 | 5 | 4 | 3 | **81** | Markantes, modernes Pink, das jedoch gleichzeitig Bedienung, Orientierung und problematische Ausgabetage kennzeichnet. |
| stil-B.jpg | 5 | 4 | 4 | 5 | 5 | 3 | **89** | Die beste typografische Präsenz und eine überzeugende, weitgehend monochrome Hierarchie mit gezielten Korallakzenten. |
| **stil-C.jpg** | **5** | **4** | **4** | **5** | **5** | **3** | **89** | Kühles Hellgrau, blaue Aktionen und getrennte Warnfarbe treffen die gewünschte Leichtigkeit besonders gut. |
| stil-D.jpg | 5 | 3 | 4 | 5 | 4 | 3 | **81** | Sehr leicht, aber die feinen Schriftzüge auf Grau und das vertraute Finanz-App-Grün schwächen Lesbarkeit und Eigenständigkeit. |

Der Gleichstand zwischen B und C ist beabsichtigt. Die Entscheidung fällt bei der engeren Auslegung der bindenden Stilvorgaben.

---

## 2. Platz 1 je Bildschirm und notwendige Verbesserungen vor dem Bau

### Übersicht der Bauempfehlung

| Bildschirm | Platz 1 | Punkte | Wichtigste Änderung vor dem Bau |
|---|---|---:|---|
| Monat | **monat-3.jpg** | 89 | Rechnung lesbarer und Erfassung eindeutiger machen |
| Tippen | **tippen-2.jpg** | 88 | Sofortbuchung rückgängig machen können |
| Bon | **bon-3.jpg** | 88 | KI-Schätzung, Datum und Buchungswirkung ergänzen |
| Buchungen | **buchungen-3.jpg** | 82 | Tagesbalken reduzieren und Summen erklären |
| Töpfe | **toepfe-3.jpg** | 81 | Restbetrag und Balkenrichtung vereinheitlichen |
| Fix | **fix-2.jpg** | 83 | Rechenfehler und Zahlungsstatus korrigieren |
| Profil | **profil-3.jpg** | 84 | Datenschutz und Aboangaben wahrheitsgemäß machen |

**Wichtig:** Das ist eine Auswahl der besten Ausgangsentwürfe, keine Freigabe für einen pixelgleichen Nachbau.

### 2.1 Monat – `monat-3.jpg`

**Beibehalten:** Große leichte Monatsrest-Zahl, direkt folgende Tageszahl, Tagesstreifen, nächste Fixkosten und letzte Buchungen.

**Vor dem Bau ändern:**

1. **Rechnung lesbarer machen.** Die Zeile mit Einkommen, Fixkosten und Ausgaben ist zu blass und klein. Antippen der Monatsrest-Zahl sollte eine vollständige Rechnung wie in Monat 2 öffnen.
2. **Tagesbetrag richtig benennen.** „46,50 € pro Tag noch“ ist verständlich, sollte aber als durchschnittlich verfügbarer Betrag und nicht als garantierte tägliche Obergrenze erkennbar sein.
3. **Zwei Tageswerte unterscheiden.** Im Entwurf stehen 46,50 € aktueller Tagesrest und 44,16 € ursprünglicher Tagesplan. Beides ist rechnerisch richtig, aber der Unterschied ist nicht unmittelbar erklärt.
4. **Fixkosten nicht dauerhaft dreispaltig erzwingen.** Bei großer Schrift oder langen Vertragsnamen untereinander darstellen.
5. **Erfassung vereinfachen.** Bon-Knopf, unbeschrifteter Stift und mittleres Plus sind drei konkurrierende Einstiege. Den Stift mit „Tippen“ beschriften und beide Schnellaktionen leichter gestalten.
6. **Negativen Monatsrest gestalten.** Nicht erst nach dem Bau entscheiden, was bei −183,42 € und negativen Tageswerten passiert.

**Eigene Markenzeichen:** Das Zahlenpaar Monatsrest/Tagesrest und der konkrete Tagesstreifen sind ausreichend stark. Die Flaschen aus Monat 1 müssen nicht zusätzlich auf den Start.

**Sicher nachgerechnet:**

- 2.340,00 € − 971,18 € − 531,90 € = **836,92 €**
- 836,92 € ÷ 18 Tage = **46,50 €** gerundet
- (2.340,00 € − 971,18 €) ÷ 31 Tage = **44,16 €** gerundet

Die Grundrechnung stimmt.

### 2.2 Tippen – `tippen-2.jpg`

**Beibehalten:** Sofort aktives Betragsfeld, numerische Tastatur, Topf als Abschlussaktion und Vorschau des neuen Tagesrests.

**Vor dem Bau ändern:**

1. Nach der Buchung unmittelbar **„6,40 € gebucht · Rückgängig“** anbieten. Kein zusätzlicher Bestätigungsdialog im Normalfall.
2. Den Hinweis präzisieren: **„Topf antippen und buchen“** statt „fertig gespeichert“.
3. Kategorien nach tatsächlicher Nutzung und letzter Auswahl ordnen, ohne beim Tippen unvorhersehbar umzusortieren.
4. Bei großer Schrift von den kleinen Auswahlflächen auf die Zeilen aus Tippen 4 wechseln.
5. „Wofür?“ klar als optionales Eingabefeld erkennbar machen. Gegenwärtig wirkt es eher wie ein beschreibender Text.
6. Die Einnahmenansicht separat gestalten: Eine Einnahme gehört nicht ohne Weiteres in einen Ausgabentopf.

**Widerspruch zum Soll-Konzept:** Der behauptete Drei-Tipp-Ablauf ist als Beschreibung von drei Arbeitsschritten vertretbar, nicht als tatsächliche Anzahl von Berührungen. Das Öffnen eines Plus-Menüs, die Auswahl von „Ausgabe tippen“ und das Eingeben mehrerer Ziffern sind zusätzliche Interaktionen. Die Geschwindigkeit sollte am realen Ablauf gemessen werden.

### 2.3 Bon – `bon-3.jpg`

**Beibehalten:** Foto, markierte Fundstellen, zugeordnete Feldnummern und die bewusste menschliche Bestätigung.

**Vor dem Bau ändern:**

1. Überschrift: **„Bon prüfen“** statt „Bon gelesen“.
2. Direkt darunter: **„Von der KI erkannt. Bitte vor dem Buchen prüfen.“**
3. Datum als eigenes veränderbares Feld hinzufügen.
4. Die Summe in der Ergebnisliste deutlich größer setzen.
5. Jedes Feld direkt bearbeitbar machen; „Ändern“ darf nicht der einzige Weg zu einer Korrektur sein.
6. Hauptaktion: **„13,80 € buchen“** statt „Stimmt“.
7. Aus Bon 4 die verständliche Vorschau **„Danach 45,73 € pro Tag“** übernehmen.
8. Die Aufteilung einzelner Positionen als optionale Vertiefung anbieten, nicht als obligatorischen Standardablauf.

„Gut lesbar“ beschreibt zunächst die Bildqualität. Es ist kein verlässlicher Beleg dafür, dass eine erkannte Summe tatsächlich stimmt.

Auch die Kategorie muss als **Vorschlag** behandelt werden. Ein Bon kann gut lesbar und dennoch falsch kategorisiert sein.

### 2.4 Buchungen – `buchungen-3.jpg`

**Beibehalten:** Sichtbare Suche, Filter nach Ursprung und Topf, chronologische Tagesgruppen, Tagessummen.

**Vor dem Bau ändern:**

1. **„531,90 €“ beschriften.** Beispielsweise „Dezember · Ausgaben 531,90 €“. Der Zeitraum und die Bedeutung dürfen nicht geraten werden müssen.
2. Wiederholte Tagesbalken entfernen oder nur für auf Wunsch eingeblendete Tagesvergleiche verwenden.
3. Stattdessen bei deutlicher Überschreitung eine konkrete Angabe wie „98,29 € über Tagesplan“ zeigen.
4. Geschäft, Kategorie und Betrag bei großer Schrift auf zwei Zeilen verteilen.
5. „Bon“ und „Getippt“ als verständliche Herkunftsinformation belassen; keine Punktlegende wie in Buchungen 4.
6. Gruppierung nach Topf aus Buchungen 2 als zweite Darstellungsoption übernehmen, nicht als Standard.

Die schwarzen und roten Tagesbalken müssen nicht auf jedem Bildschirm ein Markenzeichen sein. Wiedererkennung wird nicht besser, wenn dieselbe Information überall wiederholt wird.

### 2.5 Töpfe – `toepfe-3.jpg`

**Beibehalten:** Vergleichbare horizontale Zeilen, klare Kategorietitel und ein gemeinsamer zeitlicher Bezug.

**Vor dem Bau ändern:**

1. **Eine einzige visuelle Bedeutung festlegen.** Meine Empfehlung: Der gefüllte Balken zeigt den verfügbaren Rest.
2. Beträge ausdrücklich mit „noch“ kennzeichnen: **„noch 23,50 € von 120 €“**.
3. Die Orientierungslinie entsprechend anpassen. Bei 18 verbleibenden von 31 Tagen liegt der zeitanteilig erwartete Rest bei rund 58 %, nicht bei rund 45 % Verbrauch.
4. Warnfarben nur mit einer erklärbaren Regel einsetzen.
5. Die Gefäßdarstellung aus Töpfe 1 für die Detailansicht eines einzelnen Topfes übernehmen.
6. Für ausgeschöpfte und negative Budgets eigene Zustände vorsehen; ein leerer Balken allein unterscheidet 0 € nicht von −80 €.

**Warum die jetzige Darstellung gefährlich ist:**

| Topf | Rest laut Zahl | Restanteil | Balken zeigt ungefähr |
|---|---:|---:|---:|
| Lebensmittel | 151,65 € von 420 € | 36 % | 64 % Verbrauch |
| Ausgehen | 23,50 € von 120 € | 20 % | 80 % Verbrauch |
| Haushalt | 37,20 € von 150 € | 25 % | 75 % Verbrauch |
| Kleidung | 80,00 € von 80 € | 100 % | 0 % Verbrauch |

**Sicher:** Die Zahlen und die Balken lassen sich rechnerisch erklären. Das Problem ist die entgegengesetzte Aussage unmittelbar nebeneinander.

Die Nutzer sollen nicht erst lernen müssen, dass ein voller Balken bei Monatsrest etwas Schlechtes bedeutet.

### 2.6 Fix – `fix-2.jpg`

**Beibehalten:** Monatsbetrag, Hinweis auf bereits berücksichtigte Fixkosten, Zeitachse sowie kommende und vergangene Zahlungen.

**Vor dem Bau ändern:**

1. Fehlende Position über 6,20 € ergänzen.
2. Zwischen **„bereits berücksichtigt“**, **„fällig“** und **„bezahlt“** unterscheiden.
3. Ohne Bankzugang keine tatsächliche Zahlung behaupten, sofern der Nutzer sie nicht bestätigt hat oder eine entsprechende automatische Buchungslogik eingerichtet wurde.
4. Mehrere Fälligkeiten am gleichen Tag auf der Zeitachse zusammenfassen.
5. Kündigungsfrist, Rhythmus und Jahresbetrag in die Vertragsdetails aufnehmen.
6. Den Unterschied zwischen dem Plus oben für Fixkosten und dem globalen Plus unten durch eindeutige Beschriftung beziehungsweise Bedienführung verdeutlichen.

**Sicherer Rechenfehler:**

| Position | Betrag |
|---|---:|
| Miete | 780,00 € |
| Deutschlandticket | 58,00 € |
| Internet | 34,99 € |
| Sichtbare Summe bezahlt | **872,99 €** |
| Angezeigte Summe bezahlt | **879,19 €** |
| Differenz | **6,20 €** |

Die fehlende Haftpflichtversicherung über 6,20 € taucht in Fix 3 auf. Damit lässt sich der Fehler sehr wahrscheinlich erklären.

Noch wichtiger: Beim späteren Erfassen einer bereits im Monatsrest berücksichtigten Fixkostenzahlung darf die Ausgabe **nicht doppelt abgezogen** werden.

### 2.7 Profil – `profil-3.jpg`

**Beibehalten:** Unaufdringliche Abschnittsstruktur, offene Monatsparameter, sichtbarer Abozustand und eigenständiger Datenschutzbereich.

**Vor dem Bau ändern:**

1. Die bearbeitbaren Monatswerte als erkennbare Bedienelemente gestalten.
2. Abozustand konkret anzeigen: beispielsweise „Gratis“, „Test bis …“ oder „Jahresabo · Verlängerung am …“.
3. Den Abschnitt Abo mit der transparenten Leistungsübersicht aus Profil 2 ergänzen.
4. Export als Premium-Funktion kennzeichnen, bevor der Nutzer den entsprechenden Ablauf startet.
5. Hilfe und Datenschutz als eigenständige, gut lesbare Ziele erhalten.
6. Die tatsächliche Datenverarbeitung verständlich und widerspruchsfrei erklären.

**Der wichtigste Einwand gegen das gesamte Soll-Konzept betrifft hier den Datenschutz.**

Im Konzept steht gleichzeitig:

- alles auf dem iPhone;
- Bon-Foto mit Proxy-Rezept `receipt`;
- im Profil wird ein Versand des Bon-Fotos erklärt;
- im Bon-Ergebnis und anderen Profilvarianten wird ausschließlich lokale Verarbeitung nahegelegt.

Diese Aussagen passen in der vorliegenden Form nicht zusammen.

Falls die Erkennung über einen externen Dienst läuft, wäre eine mögliche ehrliche Formulierung:

> Deine Buchungen werden auf diesem iPhone gespeichert. Zur automatischen Bon-Erkennung wird das Foto an unseren Erkennungsdienst übertragen.

Angaben zur Löschung oder Nicht-Speicherung dürfen erst ergänzt werden, wenn die tatsächliche technische und vertragliche Verarbeitung dies rechtfertigt.

---

## 3. Platz 1 Grundstil

# **Sieger: stil-C.jpg**

**Fachurteil:** Stil C erfüllt den bindenden Wunsch „leicht und modern“ insgesamt am besten. Stil B ist knapp dahinter und hat die überzeugendere Zahlentypografie.

| Rang | Stil | Punkte | Leicht und modern? | Begründung |
|---:|---|---:|---|---|
| **1** | **stil-C.jpg** | **89** | **Ja** | Kühles Hellgrau, sehr leichte Ziffern und ein klar begrenztes Blau schaffen eine moderne Oberfläche ohne den schweren schwarzen Aktionsblock. |
| 2 | stil-B.jpg | 89 | Ja | Die stärkste typografische Hierarchie und sehr gute Zurückhaltung, aber der schwarze Hauptknopf besitzt mehr optisches Gewicht als gewünscht. |
| 3 | stil-A.jpg | 81 | Ja | Frisch und wiedererkennbar, allerdings nimmt das intensive Pink gleichzeitig zu viele unterschiedliche Bedeutungen an. |
| 4 | stil-D.jpg | 81 | Ja, knapp | Die Oberfläche ist ausgesprochen leicht, wirkt aber durch dünne Schrift, Grauflächen und Finanzgrün weniger prägnant und stellenweise zu kontrastarm. |

### Warum C vor B?

| Merkmal | Stil B | Stil C |
|---|---|---|
| Monatsrest-Zahl | **Besser** | Sehr gut, etwas zu fein |
| Leichtigkeit der Aktionsflächen | Gut | **Besser** |
| Trennung Aktion/Warnung | Gut | **Besser** |
| Kontrast der Hauptinformationen | **Besser** | Gut |
| Nähe zum gewünschten hellen Grundstil | Sehr gut | **Am besten** |
| Eigenständigkeit allein durch Farbe | Gut | Gut |

Die Entscheidung fällt zugunsten von C, weil der Inhaber ausdrücklich einen leichten und nicht durch dunkle Flächen dominierten Eindruck verlangt.

### Konkrete Stilentscheidung für den Bau

- **Grundstil:** C.
- **Ziffernstärke:** Etwas kräftiger als C, eher in Richtung B.
- **Hintergrund:** Weiß oder das kühle, sehr helle Grau aus C.
- **Hauptaktionen:** Blau aus C, aber nicht jede Aktion als gefüllte Fläche.
- **Warnfarbe:** Koralle für tatsächliche Abweichungen und prüfbedürftige Angaben.
- **Nebentexte:** Deutlich dunkler als in allen vier Vorlagen.
- **Linien:** Fein, ohne daraus sichtbare Formularrahmen zu machen.
- **Zahlen:** Für Betragslisten möglichst Ziffern mit gleichmäßiger Breite.
- **Flächen:** Karten nur bei inhaltlicher Notwendigkeit, nicht als universelles Gestaltungsmittel.

**Einschränkung:** Das Blau allein ist kein Markenzeichen. Die Eigenständigkeit muss aus dem Monatsrest-Zahlenpaar, dem Tagesstreifen und dem nachvollziehbaren Bon-Abgleich kommen.

Von einer frei umschaltbaren Auswahl aller vier Stile in der ersten veröffentlichten Version würde ich abraten. Als internes Vergleichswerkzeug ist sie vernünftig; als Nutzerfunktion verursacht sie zusätzlichen Prüf- und Pflegeaufwand ohne erkennbaren Kernnutzen.

---

## 4. Prüffragen für jeden Platz 1

Die beiden Fragen bewerte ich unabhängig voneinander. Ein Entwurf kann frei von KI-Standardgestaltung sein und trotzdem noch nicht die Qualität einer Spitzen-App erreichen.

| Platz 1 | Wirkt das leicht und modern wie eine aktuelle Spitzen-App? | Sieht das nach KI-Standarddesign aus? |
|---|---|---|
| **monat-3.jpg** | **Ja.** Die große Zahl und der an die tatsächlichen Monatstage gebundene Streifen ergeben eine souveräne, produktbezogene Hierarchie. | **Nein.** Die Oberfläche ist aus der Monatsrechnung entwickelt und nicht aus einer Sammlung austauschbarer Kennzahlenkarten. |
| **tippen-2.jpg** | **Ja.** Die Zahleneingabe steht im Mittelpunkt und vermeidet weitgehend unnötige Formularschritte. | **Nein.** Die Verbindung aus Betrag, neuem Tagesrest und unmittelbar buchendem Topf ist hinreichend spezifisch, auch wenn die Auswahlflächen noch standardisiert wirken. |
| **bon-3.jpg** | **Ja.** Das direkte Gegenüberstellen von Quelle und Erkennung ist präzise, ruhig und visuell überzeugend. | **Nein.** Die nummerierten Fundstellen sind eine eigenständige funktionale Gestaltung statt einer dekorativen KI-Inszenierung. |
| **buchungen-3.jpg** | **Nein, noch nicht.** Die Liste ist modern aufgebaut, aber die vielen kleinen Zusatzinformationen und wiederkehrenden Balken verhindern die letzte visuelle Ruhe. | **Nein.** Die Seite folgt dem tatsächlichen Such- und Kontrollbedarf statt einem generischen Finanz-Dashboard. |
| **toepfe-3.jpg** | **Nein, noch nicht.** Der Aufbau ist leicht, aber die widersprüchliche Lesart von Zahl und Balken unterschreitet die Qualitätsanforderung an eine Spitzen-App. | **Nein.** Die gemeinsame zeitliche Orientierung ist eine echte Budgetfunktion und keine bloße Sammlung dekorativer Fortschrittsanzeigen. |
| **fix-2.jpg** | **Ja.** Zeitachse, Monatsbetrag und nach Fälligkeit gegliederte Verträge ergeben eine überzeugende Fachoberfläche. | **Nein.** Die Gestaltung ist durch den konkreten zeitlichen Verlauf der Fixkosten bestimmt. |
| **profil-3.jpg** | **Ja.** Die zurückhaltende Gliederung wirkt angemessen hochwertig, ohne Einstellungen künstlich zum Dashboard zu machen. | **Nein.** Es handelt sich um eine zweckmäßige vertraute Einstellungsstruktur ohne typische generierte Kartenlandschaft. |
| **stil-C.jpg** | **Ja.** Die Kombination aus kühler Helligkeit, leichter Typografie und begrenztem Farbsystem trifft den gewünschten Charakter. | **Nein.** Im gezeigten Startaufbau entsteht trotz konventionellem Blau eine hinreichend eigene visuelle Sprache. |

---

## 5. Verstöße gegen die Regeln und sonstige Freigabehindernisse

Ich unterscheide zwischen **sichtbaren Verstößen**, **inhaltlichen Fehlern** und **Risiken, die erst am Prototyp abschließend geprüft werden können**. Nicht jede persönliche Gestaltungspräferenz ist ein Regelverstoß.

### 5.1 Verstöße und Konflikte mit den verbindlichen Gestaltungsregeln

| Bild | Betroffene Regel | Befund | Schwere |
|---|---|---|---|
| monat-1.jpg | Hauptaufgabe und klare Hierarchie | Der Tagesbetrag ist das dominante Hauptelement, der namensgebende Monatsrest wird zur Nebeninformation. | Hoch |
| monat-1.jpg | Acht Sprachen und große Schrift | „Lebensmi.“ ist bereits im deutschen Normalzustand abgeschnitten. | Hoch |
| monat-2.jpg | Leichte Gestaltung, keine dunklen dominierenden Flächen | Der breite schwarze Bon-Knopf ist optisch stärker als mehrere wichtige Finanzinformationen. | Mittel |
| monat-3.jpg | Acht Sprachen und große Schrift | Drei nebeneinanderstehende Vertragsbezeichnungen lassen im gezeigten Aufbau wenig Spielraum. | Hoch, Risiko |
| monat-4.jpg | Leichtigkeit | Zwei Diagramme, ein Umschalter und ein vollbreiter schwarzer Knopf konkurrieren mit der Hauptzahl. | Mittel |
| tippen-1.jpg | Kein Formular-/Kästchen-Look | Summenfläche, Betragszeilen, gerahmte Topfflächen und breite Abschlussaktion erzeugen zusammen einen recht schweren Formularcharakter. | Mittel |
| tippen-2.jpg | Keine standardisierten Kennzahlenkacheln | Die mehrzeiligen Topf-Schaltflächen nähern sich dem verbotenen Kachelmotiv, sind aber funktionale Eingabeelemente und deshalb kein eindeutiger Verstoß. | Gering, Grenzfall |
| bon-2.jpg | Keine Formular-Kästchen als Grundmotiv | Die gesamte Positionserfassung ist auf eine wiederholte Checkbox-Liste mit mehreren kleinen Spalten aufgebaut. | Mittel |
| bon-4.jpg | Acht Sprachen und große Schrift | Bon neben vier Datenblöcken, danach Aufteilung und Erklärung; bereits die deutsche Fassung ist eng. | Hoch, Risiko |
| buchungen-2.jpg | Klare Lesbarkeit | Datum und Geschäft laufen optisch sehr dicht zusammen. | Mittel |
| buchungen-3.jpg | Leichtigkeit und Lesbarkeit | Vier vergleichbare Tagesbalken und zusätzliche Herkunftsinformationen verdichten die Liste unnötig. | Mittel |
| buchungen-4.jpg | Klare Hierarchie | Zwei Sucheinstiege und eine kaum sichtbare Punktlegende machen die Oberfläche unnötig erklärungsbedürftig. | Mittel |
| toepfe-1.jpg | Keine Symbole als wiederholte Zeilendekoration | Die kleinen Gefäße vor jeder Zeile sind zwar keine verbotenen Farbkreise, wirken aber in dieser Größe weitgehend dekorativ. | Gering |
| toepfe-4.jpg | Acht Sprachen und große Schrift | Fünf gleichzeitige Gefäßspalten führen schon jetzt zu einer abgeschnittenen Kategorie und sehr kleinen Beschriftungen. | Hoch |
| fix-1.jpg | Acht Sprachen und große Schrift | Drei dichte Informationsspalten mit Laufzeit, Vertragsname und Kündigungstext sind schwer skalierbar. | Hoch, Risiko |
| fix-4.jpg | Keine Formular-Kästchen als Grundmotiv | Die mehrfach umrahmten Kalendertage bewegen sich sichtbar in Richtung einer Kästchenoberfläche, sind als Kalender aber teilweise sachlich begründet. | Mittel, Grenzfall |
| profil-1.jpg | Keine gleichartig gerundeten Karten überall | Drei nahezu gleichartige graue Gruppenflächen erinnern an eine Standardvorlage, allerdings ohne den ausdrücklich verbotenen Schattenkarten-Aufbau. | Mittel, Grenzfall |
| profil-2.jpg | Acht Sprachen und große Schrift | Interaktive Werte innerhalb eines langen grammatikabhängigen Satzes sind für Übersetzung und barrierefreie Bedienung problematisch. | Hoch |
| profil-4.jpg | Keine schweren Rahmen, keine klobigen Knöpfe | Umrahmter Verkaufsblock mit großem schwarzem Knopf beherrscht den oberen Profilbereich. | Mittel |
| stil-B.jpg | Keine dominierenden dunklen Elemente | Der schwarze Bon-Knopf und das schwarze Plus erzeugen gemeinsam unnötiges optisches Gewicht. | Mittel |
| stil-A.jpg | Wenige gezielte Farben | Die gleiche intensive Akzentfarbe dient mehreren unterschiedlichen Bedeutungen. | Mittel |
| stil-D.jpg | Gut lesbare Größen und Kontraste | Feine, teilweise blasse Schrift auf grauem Hintergrund schwächt die Lesbarkeit. | Mittel |

**Übergreifend:** Fast alle Entwürfe benutzen Nebeninformationen in sehr hellem Grau. Das ist kein Qualitätsmerkmal an sich.

Eine leichte App darf nicht davon abhängen, dass der Nutzer ideale Beleuchtung, gutes Sehvermögen und ein großes iPhone hat.

Exakte Kontrastverhältnisse kann ich aus den vorliegenden komprimierten Bildern nicht belastbar bestimmen. Eine formale Barrierefreiheitsfreigabe wäre deshalb nicht seriös.

### 5.2 Inhaltliche Verstöße gegen Ehrlichkeit und Nachvollziehbarkeit

Diese Punkte wiegen schwerer als einzelne optische Schwächen.

| Bild | Festgestelltes Problem | Erforderliche Korrektur |
|---|---|---|
| bon-1.jpg | „Laut Bon gut lesbar“ macht die KI-Schätzung nicht ausreichend deutlich; der Topf fehlt. | Erkannte Buchungsdaten und Prüfhinweis vor Bestätigung zeigen. |
| bon-2.jpg | Häkchen bedeuten „Lebensmittel“ statt „wird gebucht“; die dennoch gebuchte nicht angehakte Position ist missverständlich. | Jeder Position eine sichtbare Kategorie zuordnen und die Aufteilung ausdrücklich bestätigen lassen. |
| bon-3.jpg | Nur der Topf trägt „bitte prüfen“, obwohl auch Summe und Geschäft fehlerhaft erkannt sein können. | Übergeordneten KI-Prüfhinweis hinzufügen. |
| bon-4.jpg | Zwei Töpfe werden bereits dargestellt, gleichzeitig wird „Aufteilen“ angeboten. | Eindeutig zwischen vorgeschlagener und tatsächlich gewählter Aufteilung unterscheiden. |
| bon-4.jpg | „Das Foto bleibt auf diesem iPhone“ widerspricht der Versandbeschreibung in Profil 3. | Tatsächlichen Verarbeitungsweg erklären. |
| buchungen-2.jpg | Lebensmittel ergeben sichtbar 34,90 €, die Überschrift nennt 112,50 €. | Fehlende Positionen beziehungsweise verkürzte Liste erkennbar machen oder Summe korrigieren. |
| buchungen-3.jpg | Der Betrag 531,90 € ist nicht eindeutig als Monatsausgabe oder Filtersumme gekennzeichnet. | Zeitraum und Bezugsgröße beschriften. |
| buchungen-3.jpg | Der Tagesbalken bei 142,45 € endet am Skalenmaximum, ohne die Begrenzung zu erklären. | Überschreitung quantitativ anzeigen oder Vergleichsbalken entfernen. |
| toepfe-2.jpg | Keine konkreten Restbeträge und kein eindeutiger Vergleich zwischen bisherigem Dezember und vollständigem November. | Vergleichszeitraum und Eurobeträge offenlegen. |
| toepfe-3.jpg | Restbeträge stehen neben Verbrauchsbalken. | Einheitliche Darstellung festlegen. |
| fix-1.jpg | „Wir erinnern 14 Tage vorher“ wirkt wie eine allgemeine Zusicherung, obwohl Erinnerungen Premium-Leistung sind. | Abozustand und aktivierte Erinnerung berücksichtigen. |
| fix-2.jpg | 6,20 € fehlen in den sichtbaren bezahlten Beträgen. | Fehlende Haftpflicht ergänzen. |
| fix-2.jpg | „Bezahlt“ kann ohne Bankverbindung einen tatsächlich nicht festgestellten Zustand behaupten. | Zahlungsstatus an bestätigte Buchung oder klar definierte Automatik binden. |
| fix-3.jpg | „2027 gehen fest weg“ suggeriert Gewissheit, obwohl Vertragsänderungen und Kündigungen möglich sind. | „Hochrechnung für 2027“ verwenden. |
| fix-4.jpg | Im Kalender erscheinen 12 € statt 12,99 € und 34 € statt 34,99 €. | Centbeträge anzeigen oder ausdrücklich und korrekt runden. |
| profil-1.jpg | „Daten nur auf diesem iPhone“ ist bei externer Bon-Erkennung zu pauschal. | Lokale Speicherung und externe Verarbeitung unterscheiden. |
| profil-2.jpg | „Alles bleibt auf diesem iPhone“ steht im Widerspruch zum beschriebenen Bonversand. | Aussage korrigieren. |
| profil-3.jpg | „Nur dieses iPhone“ und „Bon-Foto wird … geschickt“ stehen unaufgelöst auf derselben Seite. | Betroffene Datenarten und Verarbeitung getrennt benennen. |
| profil-4.jpg | „Danach 29,99 €/Jahr – oder gratis weiter“ kann den Eindruck erwecken, das Probeabo laufe automatisch kostenlos aus. | Tatsächliche Verlängerungs- und Kündigungsbedingungen eindeutig darstellen. |

### 5.3 Zwei besonders wichtige Widersprüche im Soll-Konzept

#### A. Das lokale Datenschutzversprechen ist derzeit nicht freigabefähig

**Sicher:** Die vorgelegten Texte widersprechen sich.

**Nicht sicher:** Ob das Foto tatsächlich einen externen Dienst erreicht, welche Daten dieser verarbeitet und welche er speichert. Dafür liegt keine technische Dokumentation vor.

Es gibt zwei saubere Produktentscheidungen:

| Entscheidung | Zulässige Produktbotschaft, sofern technisch zutreffend |
|---|---|
| Vollständig lokale Bon-Erkennung | „Deine Buchungen und Bon-Fotos bleiben auf deinem iPhone.“ |
| Externe Bon-Erkennung, lokale Buchungsdaten | „Deine Buchungen bleiben auf deinem iPhone. Bon-Fotos werden zur Erkennung übertragen.“ |

Für eine App, die sich gerade über Vertrauen und fehlenden Bankzugang positioniert, ist das kein nebensächlicher juristischer Text. Es betrifft das zentrale Leistungsversprechen.

#### B. Die Abo-Darstellung muss zwischen Gratisversion und Probeabo unterscheiden

**Aus dem Gedächtnis:** Bei automatisch erneuernden Abonnements verlangt Apple eine transparente Darstellung der wesentlichen Aboinformationen und eine angemessene Datenschutzinformation. Die gegenwärtige genaue Richtlinienfassung habe ich nicht live geprüft.

Die Aussage aus Profil 4 ist deshalb nicht als freigegebener Verkaufstext zu übernehmen.

Wenn das Jahresabo tatsächlich mit einer siebentägigen Testphase automatisch verlängert wird, wäre ein ehrlicherer Text beispielsweise:

> **7 Tage kostenlos testen**  
> Danach 29,99 € pro Jahr. Das Abo verlängert sich automatisch, sofern du es nicht kündigst. Du kannst Monatsrest auch ohne Abo kostenlos nutzen.

Die Monatsoption sollte mit ihrem tatsächlichen Preis ebenfalls erreichbar sein. Preisangaben und Testberechtigung müssen dem konkret verfügbaren Angebot entsprechen.

**Wichtig:** Es liegt kein vollständiger Bezahlbildschirm vor. Daraus kann ich weder eine abschließende App-Store-Konformität noch einen konkreten Ablehnungsgrund ableiten.

### 5.4 Abstand zu Finanzguru

**Eine vollständige Prüfung der geforderten Unterschiede ist mit diesen Dateien nicht möglich.**

Das Soll-Konzept verlangt fünf Varianten einschließlich Marktführer-Nachzeichnung und fünf Grundstile. Vorgelegt sind vier Varianten je Bildschirm und vier Grundstile. Eine eindeutig gekennzeichnete aktuelle Finanzguru-Referenz fehlt.

Die folgende Einschätzung ist deshalb eine **fachliche Risikobewertung**, keine nachgewiesene Punktzählung.

| Sieger | Erkennbare eigene Gestaltungsmerkmale | Risiko zu großer Ähnlichkeit |
|---|---|---|
| monat-3.jpg | Monatsrest-Zahlenpaar, Tagesstreifen, Fixvorschau, Bon-Erfassung | Niedrig |
| tippen-2.jpg | Direkte Betragseingabe, Tagesrest-Vorschau, buchender Topf | Niedrig |
| bon-3.jpg | Markierter Originalbon, nummerierte Feldzuordnung, manuelle Prüfung | Sehr niedrig |
| buchungen-3.jpg | Herkunftsfilter, Tagesplanvergleich, lokale Bon-Buchungen | Mittel |
| toepfe-3.jpg | Zeitmarkierung auf linearen Budgetständen statt dominanter Budgetringe | Mittel |
| fix-2.jpg | Monatszeitachse, explizite Vorabberücksichtigung, manuelle Verträge | Niedrig bis mittel |
| profil-3.jpg | Textorientierte aufklappbare Einstellungen ohne Kartenlandschaft | Mittel |

**Sicher sichtbar:** Keiner der vorgestellten Sieger verwendet ein dominantes Petrol-/Türkis-Farbsystem, Budgetringe als Hauptelement oder durchgängig farbige Logo-Kreise vor jeder Buchung.

Auf dem Start sind die zwei verlangten eigenen Markenzeichen vorhanden.

**Aus dem Gedächtnis:** Die im Soll genannte Apple-Richtlinie 4.3 betrifft Spam beziehungsweise unter anderem stark ähnliche Apps. Die interne 3/6- und 4/6-Regel ist kein mir bekanntes Apple-Prüfverfahren und garantiert keine Zulassung. Sie ist als eigenes Qualitätssicherungsverfahren sinnvoll, aber nicht als rechtlicher oder storeseitiger Freibrief.

### 5.5 Nicht abschließend prüfbare Pflichtanforderungen

| Anforderung | Befund |
|---|---|
| Acht Sprachen | Keine der acht vollständigen Sprachfassungen liegt vor; bereits Deutsch zeigt mehrere Platzprobleme. |
| Große Schrift | Statische Bilder belegen keine funktionierende dynamische Textskalierung. |
| Kleine iPhones | Nur 390 × 844 liegt vor; die dichteren Varianten sind besonders gefährdet. |
| Eigene Symbole | Die Navigation ist sichtbar, Entstehung und tatsächliche Eigenständigkeit der Symbole sind nicht nachprüfbar. |
| Leerzustände | Keine entsprechenden Bilder vorgelegt. |
| Negative Monatsreste und überzogene Töpfe | Nicht dargestellt, obwohl für die Zielgruppe wesentlich. |
| Nicht erkennbare Bons | Kein Fehlerfall, keine fehlende Summe, kein unlesbares Foto dargestellt. |
| Preise und Abo | Einzelne Profiltexte liegen vor, aber kein vollständiger Kauf- und Wiederherstellungsablauf. |
| Finanzguru-Abstand | Vergleichsmaterial für die vorgeschriebene vollständige Einzelprüfung fehlt. |

### Abschließendes Freigabeurteil

**Die zweite Entwurfsrunde ist gestalterisch überzeugend genug, um die Auswahl festzulegen. Sie ist noch nicht überzeugend genug, um die Gewinner unverändert zu bauen.**

| Entscheidung | Empfehlung |
|---|---|
| Grundstil | **C mit etwas kräftigerer Zahlentypografie aus B** |
| Start | **Monat 3** |
| Hand-Eingabe | **Tippen 2** |
| Bon-Prüfung | **Bon 3** |
| Buchungen | **Buchungen 3, sichtbar reduziert** |
| Budgets | **Töpfe 3 mit korrigierter Balkenlogik** |
| Fixkosten | **Fix 2 mit korrigierten Beträgen und Zahlungszuständen** |
| Einstellungen | **Profil 3 mit Tariftransparenz aus Profil 2** |

Meine strengste Empfehlung: **Keine weitere breite Runde mit vier neuen Varianten je Bildschirm.** Die gestalterische Richtung steht. Jetzt eine gezielte Korrekturrunde mit den sieben Gewinnern, einschließlich großer Schrift, langen Übersetzungen, negativen Beträgen, echten Fehlerfällen und konsistenter Datenverarbeitung.

Die größten Qualitätsrisiken dieser App sind mittlerweile nicht mehr die Formen der Knöpfe oder die Wahl der Akzentfarbe. Es sind widersprüchliche Finanzinformationen, zu kleine Nebeninformationen und ein möglicherweise unzutreffendes Datenschutzversprechen. Genau dort entscheidet sich, ob Monatsrest wie eine vertrauenswürdige Spitzen-App wirkt.
