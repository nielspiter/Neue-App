# Gegenlesen: frage-design-handfest-1a

Stand: 2026-12-14 15:22 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-handfest-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s1-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s2-v5.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s3-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s3-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s3-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s3-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s3-v5.jpg · geschätzte Kosten: 0.44 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Bewertung V2–V5 nach den sechs Kriterien

**Bewertungsgrundlage:** 15 vorgelegte Entwürfe, Bildschirme 1–3. V1 dient ausschließlich als Vergleich, nicht als Kandidat.

| Kennzeichnung | Bedeutung |
|---|---|
| **[S] Sicher** | Im Entwurf sichtbar, aus den Angaben bekannt oder rechnerisch überprüfbar. |
| **[G] Gedächtnis** | Bekanntes Gestaltungs-, iOS- und SwiftUI-Wissen, ohne aktuelle externe Überprüfung. |
| **[E] Einschätzung** | Mein fachliches Urteil zu Bedienbarkeit, Wirkung, Umsetzbarkeit und Risiken. Sämtliche Punktbewertungen fallen darunter. |

**Gewichtung:** A × 0,25 + B × 0,20 + C × 0,15 + D × 0,10 + E × 0,20 + F × 0,10. Maximum 5,00.

**Wichtige Einschränkung:** [S] Auch die Nachzeichnungen V1 tragen bereits den Zollstock-Stil. Schwarz/Gelb, Saira und Meterstab-Striche sind deshalb gegenüber diesen konkreten V1-Bildern **keine Differenzierungsmerkmale**. Wer sie trotzdem beim Abstand anrechnet, schönt das Ergebnis.

[G] Die tatsächliche Handschuhtauglichkeit, Dynamic Type und Bediengeschwindigkeit lassen sich anhand statischer Bilder nicht nachweisen. Ich bewerte die sichtbaren Voraussetzungen dafür. Als Orientierung für iOS gelten mir 44 × 44 pt für reguläre Berührungsziele; für die hier angestrebte Nutzung würde ich bei wichtigen Aktionen großzügiger planen. Die Bildpixel sind nicht automatisch iOS-Punkte.

### Bildschirm 1 – Startseite „Rechnungen“

Hauptaufgabe A: Forderungen überblicken, eine Rechnung finden, erkennen, wo Handlungsbedarf besteht, und eine neue Rechnung beginnen.

| Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Summe | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| V2 – Summenkarten und Filter | 4 | 4 | 3 | 5 | 3 | 3 | **3,65** | 3 |
| V3 – Forderungsbalken | 3 | 4 | 5 | 4 | 4 | 4 | **3,90** | 2 |
| **V4 – Statusgruppen mit Aktionen** | **5** | **4** | **4** | **5** | **5** | **4** | **4,55** | **1** |
| V5 – Heute zu tun | 3 | 3 | 3 | 3 | 4 | 3 | **3,20** | 4 |

| Variante | Begründung [E], mit sichtbaren Befunden [S] |
|---|---|
| **V2** | Vertrauter und grundsätzlich brauchbarer Rechnungsmanager. Aber zwei Kennzahlenkarten, vier Filter und zusätzliche Statusrahmen wiederholen dieselbe Information. „Noch offen“ umfasst die überfälligen Rechnungen, während die Liste „Offen“ und „Überfällig“ trennt. Das begünstigt Doppelzählungen im Kopf. Vier nebeneinanderliegende Filter sind für lange Übersetzungen und große Schrift riskant. |
| **V3** | Beste Darstellung der gesamten ausstehenden Forderungen. Der Balken ist sachlich sinnvoll und kein dekoratives Diagramm. Aber er beansprucht viel Platz, während direkte Filter fehlen. „Zuletzt“ ist nicht automatisch das, was heute wichtig ist. Die farbigen Striche allein tragen den Status nicht zuverlässig genug. |
| **V4** | **Die einzige Variante, die konsequent nach der nächsten sinnvollen Arbeit sortiert.** Überfällige Rechnungen zuerst, Betrag und Anzahl je Gruppe, unmittelbare Erinnerungsaktion. Keine vorgeschaltete Kennzahlenwand. Die Schwäche liegt in der Skalierung auf viele Rechnungen und der unklaren Bedeutung von „Erinnern“. |
| **V5** | Eigenständiger Aufgabenmanager, aber schlechtere Rechnungsstartseite. Die eigentliche Rechnungsliste wird nach unten verdrängt. Drei gleich auffällige gelbe Aktionen konkurrieren. „Angebot angenommen“ und „Noch nicht gesendet“ setzen voraus, dass die App diese Zustände tatsächlich kennt. Ohne saubere Statuspflege entsteht eine irreführende Aufgabenliste. |

**Rechnerische Prüfung [S]:**

- 1.469,42 € + 3.115,50 € = **4.584,92 €** noch nicht überfällig.
- 2.380,00 € + 1.190,00 € = **3.570,00 €** überfällig.
- Zusammen **8.154,92 €** ausstehend.
- 890,00 € + 4.760,00 € = **5.650,00 €** bezahlt.

Die Summen stimmen. Das Problem von V2 ist die sprachliche Abgrenzung, nicht die Mathematik.

**Urteil:** V4 deutlich vor V3. Ich würde keinen zusätzlichen Forderungsbalken aus V3 in V4 hineinbauen. Damit würde man den größten Vorteil von V4 wieder schwächen.

---

### Bildschirm 2 – Rechnung schreiben

Hauptaufgabe A: Kunde, Leistungsdaten und Positionen schnell erfassen, Beträge kontrollieren und sicher zum Versand gelangen.

| Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Summe | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **V2 – Kompakter Rechnungseditor** | **4** | **3** | **4** | **5** | **4** | **3** | **3,80** | **1** |
| V3 – Schrittweiser Editor | 3 | 4 | 2 | 4 | 4 | 4 | **3,45** | 2 |
| V4 – KI-Vorschläge aus Foto | 2 | 3 | 1 | 2 | 4 | 3 | **2,55** | 4 |
| V5 – Direkt im Rechnungsblatt | 2 | 2 | 3 | 2 | 5 | 2 | **2,75** | 3 |

| Variante | Begründung [E], mit sichtbaren Befunden [S] |
|---|---|
| **V2** | Am vollständigsten und am nächsten an einem effizienten Arbeitswerkzeug. Kunde, Leistungszeitraum, Positionen, Steuer, Anlagen und Versandweg sind gemeinsam sichtbar. „Weiter zum Senden“ ist ehrlich. Allerdings zu viele kleine Kästen, sehr kleine Fotoaktion, kein eindeutig sichtbares Rechnungsdatum und kein klarer Einstieg für eine frei formulierte Position. |
| **V3** | Gute Konzentration auf Positionen und gut sichtbare Gesamtsumme. Aber ein Mengen-Stepper ist für 86 m², Dezimalmengen und unterschiedliche Einheiten kein hinreichendes Eingabekonzept. Der Schrittwechsel kostet Zeit. Der Rabatt, der die dargestellte Gesamtsumme erklärt, fehlt im sichtbaren Editor. |
| **V4** | Als optionaler Foto-Assistent interessant, als Rechnungseditor ein Kategorienfehler. Die Kennzeichnung „Vorschläge der KI“ ist gut. Der Rest widerspricht ihr teilweise: unbestätigte Vorschläge, präzise Endsumme und exakte Mengen aus unklarer Grundlage. Besonders kritisch bei Geldbeträgen. |
| **V5** | Am eigenständigsten, aber Bedienbarkeit gegen Originalität eingetauscht. Das eingeblendete Bearbeitungsfeld verdeckt Rechnungsinhalt. Kleine Dokumentenschrift, schwierige Trefferflächen, aufwendige Anpassung an Tastatur und Dynamic Type. „Fertig“ oben und „Fertig – Senden“ unten sind semantisch nicht sauber getrennt. |

#### Der schwerwiegende Ehrlichkeitsfehler in V3 und V4

[S] Die sichtbaren Positionen ergeben:

| Rechnungsschritt | Betrag |
|---|---:|
| 86 × 9,50 € | 817,00 € |
| 24 × 14,00 € | 336,00 € |
| Pauschale | 120,00 € |
| Zwischensumme | 1.273,00 € |
| 3 % Rabatt | −38,19 € |
| Netto nach Rabatt | 1.234,81 € |
| 19 % Umsatzsteuer, gerundet | 234,61 € |
| **Gesamt** | **1.469,42 €** |

**V2:** Betrag ist anhand der sichtbaren Angaben nachvollziehbar.

**V3:** Ohne den nicht sichtbaren Rabatt würden die dargestellten Positionen bei 19 % Umsatzsteuer **1.514,87 €** ergeben. Ein zuvor eingestellter Rabatt könnte die Differenz erklären. Der Entwurf zeigt das aber nicht.

**V4:** Nur eine Position ist sichtbar übernommen, zwei sind noch Vorschläge mit Preisspannen. Trotzdem steht unten „3 Positionen · 1.469,42 €“. Das erweckt den Eindruck eines bereits feststehenden Rechnungsbetrags.

[E] **Bei einer Rechnungs-App ist das kein kosmetischer Fehler.** Der Nutzer muss verstehen können, aus welchen bestätigten Angaben sich ein Geldbetrag zusammensetzt. Ein Hinweis „bitte prüfen“ heilt keine widersprüchliche Berechnungsdarstellung.

[E] Zusätzlich würde ich auf Grundlage des vorliegenden Konzepts nicht versprechen, dass beliebige Baustellenfotos belastbare Mengen und betriebsindividuelle Preise liefern. Dass die Verarbeitung vollständig auf dem Gerät funktionieren soll, verschärft die technische Produktfrage. Der Entwurf belegt diese Fähigkeit nicht.

**Urteil:** V2 gewinnt, aber mit nur 3,80 Punkten. Das ist der am wenigsten ausgereifte der drei Sieger. Keine unveränderte Baufreigabe.

---

### Bildschirm 3 – Menüleiste und Plus „Neu“

Hauptaufgabe A: Möglichst schnell und eindeutig das gewünschte neue Dokument beginnen, ohne versehentlich den falschen Dokumenttyp anzulegen.

| Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Summe | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **V2 – Auswahl von unten** | **4** | **5** | **5** | **5** | **3** | **4** | **4,25** | **1** |
| V3 – Aufklappende Schnellaktionen | 4 | 3 | 3 | 3 | 4 | 3 | **3,45** | 4 |
| V4 – Gemeinsamer Belegbereich | 4 | 5 | 4 | 4 | 3 | 5 | **4,10** | 2 |
| V5 – Foto statt Neu | 3 | 3 | 5 | 3 | 4 | 4 | **3,60** | 3 |

| Variante | Begründung [E], mit sichtbaren Befunden [S] |
|---|---|
| **V2** | Die klarste Auswahl mit großzügigen Trefferflächen, verständlicher KI-Kennzeichnung und vertrauter Präsentation. Ein zusätzlicher Tipp gegenüber dem kontextabhängigen Plus von V1, dafür weniger Interpretationsarbeit. Schwachpunkt: „Aus Foto“ ist eine Eingabemethode und kein Dokumenttyp. Die Gestaltung wirkt stellenweise generisch. |
| **V3** | Kurze Daumenwege, kompakt und optisch eigenständig. Aber getrennte Text- und Symbolflächen lassen offen, was genau antippbar ist. „Aus Foto“ erklärt weder das Ergebnis noch die KI-Rolle. Das schwebende Menü ist bei großer Schrift und langen polnischen Beschriftungen anfälliger. |
| **V4** | Sehr gute Trefferfläche für „Neu schreiben“, nur drei untere Navigationsziele, technisch unkompliziert. Allerdings ist „Meine Belege“ weniger eindeutig als „Rechnungen“. Zudem ist nicht sichtbar, ob „Neu schreiben“ kontextabhängig sofort ein Dokument erstellt. Der Wechsel zwischen Angeboten und Rechnungen wandert an den oberen Bildschirmrand. |
| **V5** | Die KI-Rolle wird ehrlich beschrieben. Trotzdem ist die Priorisierung verkehrt: Die permanente zentrale Aktion bewirbt eine optionale Eingabemethode, während das universelle Plus klein und oben rechts sitzt. Das Produkt wirkt dadurch wie eine Foto-KI mit Rechnungsfunktion statt wie ein Rechnungswerkzeug. |

**Wichtiger Zielkonflikt [E]:** V2 ist nicht schneller als V1, wenn V1 aus dem richtigen Reiter direkt eine Rechnung öffnet. Diesen Nachteil sollte man nicht wegreden. V2 gewinnt unter den eigenen Entwürfen wegen der Eindeutigkeit, Bedienfläche und Vereinbarkeit mit Bildschirm 1.

V4 wäre eine ernsthafte Alternative, wenn die gesamte Navigation neu strukturiert werden soll. Ich würde aber nicht Bildschirm 1 V4 und Bildschirm 3 V4 unverändert kombinieren: Beide setzen unterschiedliche Navigationsmodelle voraus.

---

## 2. Abstand der Favoriten zum Marktführer V1

**Zählweise:** [E] Ich werte nur substantielle Unterschiede. Ein anderer Text auf derselben Schaltfläche verändert nicht automatisch deren Form. Eine zweite Farbe innerhalb eines unveränderten Farbsystems begründet nicht automatisch einen anderen Farbstil. Fehlt ein Diagramm auf beiden Entwürfen, ist das **gleich**, nicht anders.

Die Abstandsbewertung bezieht sich auf die gelieferten Bilder, nicht auf eine extern geprüfte aktuelle Version von Invoice Simple.

### Bildschirm 1 – V4 gegenüber V1

#### Sichtbare Unterschiede

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| 1 | Farbe | Gleich | Schwarz, Gelb, Weiß sowie Rot und Grün für Zahlungszustände. |
| 2 | Schrift | Gleich | Gleiche Schriftfamilien und weitgehend gleiche typografische Sprache. |
| 3 | Formen | **Anders** | Eckige zentrale Neu-Aktion statt rundem schwebendem Plus; mehrere getrennte Gruppenrahmen statt einer durchgehenden Liste. |
| 4 | Symbole | **Anders** | Glocken für Erinnerungen, zentraler Plus-Bereich und Mehr-Raster statt Berichte und Einstellungen in der Hauptleiste. |
| 5 | Startanordnung | **Anders** | Überfällige Forderungen mit Gruppensumme direkt unter dem Titel statt Filterleiste und allgemeiner Liste. |
| 6 | Wortwahl | **Anders** | „Überfällig · 2“, „Bezahlt im Dezember“, „Erinnern“, „6 Tage über Ziel“ statt primär Filter- und Statusbezeichnungen. |

**Sichtbar: 4/6 anders – Pflicht erfüllt.**

#### Aufbau

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| a | Hauptelement | Gleich | Die Rechnungsliste bleibt das zentrale Arbeitsobjekt. |
| b | Anordnung | **Anders** | Dringlichkeitsgruppen statt allgemeiner Liste unter einem Filter. |
| c | Diagrammart | Gleich | Beide ohne Diagramm. |
| d | Lage/Form Hauptknöpfe | **Anders** | Zentral in der Navigation statt schwebend rechts; zusätzliche direkte Erinnerungsaktionen. |
| e | Gruppierung/Menge | **Anders** | Drei sichtbare Statusgruppen mit Anzahl und Betrag statt einer flachen Liste. |
| f | Aufteilung der Bildschirme | Gleich | Rechnungen bleiben ein eigener Hauptbereich. Keine ausreichend belegte andere Aufteilung des Kernablaufs. |

**Aufbau: 3/6 anders – Pflicht erfüllt.**

**Gesamturteil:** Bestanden, aber genau an beiden Mindestgrenzen. Die entscheidende Eigenleistung ist die handlungsorientierte Forderungsliste, nicht der gelbe Meterstab.

---

### Bildschirm 2 – V2 gegenüber V1

#### Sichtbare Unterschiede

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| 1 | Farbe | Gleich | Gleiches Schwarz-Gelb-System mit weißer Arbeitsfläche. |
| 2 | Schrift | Gleich | Gleiche Schriften und ähnliche Hierarchie der Positionszeilen. |
| 3 | Formen | Gleich | Weiterhin überwiegend schwarz umrandete Rechtecke und rechteckige Aktionsflächen. Mehr Kästen sind noch keine neue Formensprache. |
| 4 | Symbole | **Anders** | Kamera, Fotoflächen und Unterschrift statt vor allem Navigationspfeilen. |
| 5 | Startanordnung | **Anders** | Kunde mit Adresse und kompakte Leistungsdaten statt Bearbeiten/Vorschau-Umschalter und Von/An-Block. |
| 6 | Wortwahl | **Anders** | „Neue Rechnung“, „Kunde“, „Leistung“, „Ziel“, „Aus Foto“, „Weiter zum Senden“. |

**Sichtbar: 3/6 anders – Pflicht nicht erfüllt.**

#### Aufbau

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| a | Hauptelement | Gleich | Formular mit Positionsliste und Betragsberechnung. |
| b | Anordnung | **Anders** | Empfänger zuerst; Leistungsdaten nebeneinander, Anlagen unter der Summe. |
| c | Diagrammart | Gleich | Kein Diagramm. |
| d | Lage/Form Hauptknöpfe | **Anders** | Geteilte untere Aktionsleiste mit Vorschau und Versandweg statt einzelner Sendetaste und oberem Moduswechsel. |
| e | Gruppierung/Menge | **Anders** | Eigene Kundengruppe, Metadatenfelder, kompakter Summenblock, Foto- und Unterschriftsbereich. |
| f | Aufteilung der Bildschirme | Gleich | Weiterhin ein längerer zentraler Editor mit erreichbarer Vorschau; keine eindeutig andere Aufteilung belegt. |

**Aufbau: 3/6 anders – Pflicht erfüllt.**

**Gesamturteil: Nicht bestanden.** Der beste eigene Rechnungseditor verfehlt die sichtbare Mindestdistanz. Ich würde weder die Bewertungsmaßstäbe lockern noch deshalb automatisch den schlechter bedienbaren V5 auswählen. V2 braucht eine weitere Gestaltungsrunde.

---

### Bildschirm 3 – V2 gegenüber V1

#### Sichtbare Unterschiede

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| 1 | Farbe | Gleich | Gleiche Grundpalette; die modale Abdunklung ist kein neues Farbsystem. |
| 2 | Schrift | Gleich | Gleiche Schriftfamilien. |
| 3 | Formen | **Anders** | Eckiger zentraler Auslöser und breite Auswahlzeilen statt rundem schwebendem Plus. |
| 4 | Symbole | **Anders** | Dokument-, Angebots- und Kamerasymbole als Aktionsauswahl; zusätzliche Schließen-Darstellung. |
| 5 | Startanordnung | **Anders** | Zentrale Neu-Aktion und sichtbare Auswahl von unten statt kontextabhängiger Aktion rechts. |
| 6 | Wortwahl | **Anders** | „Neu“, „Was möchten Sie schreiben?“, „Aus Foto“, „KI schlägt Positionen vor“. |

**Sichtbar: 4/6 anders – Pflicht erfüllt.**

#### Aufbau

| Nr. | Merkmal | Bewertung | Begründung |
|---|---|---|---|
| a | Hauptelement | **Anders** | Dokumentauswahl als eigener Interaktionszustand statt unmittelbarem kontextabhängigem Erstellen. |
| b | Anordnung | **Anders** | Vertikale Auswahl von unten statt einzelnem Auslöser über der Liste. |
| c | Diagrammart | Gleich | Beide ohne Diagramm. |
| d | Lage/Form Hauptknöpfe | **Anders** | Mittige eckige Neu-Aktion statt kreisförmiger Schaltfläche rechts. |
| e | Gruppierung/Menge | **Anders** | Drei angebotene Wege statt einer kontextabhängigen Aktion. |
| f | Aufteilung der Bildschirme | **Anders** | Zusätzliche modale Auswahl zwischen Hauptnavigation und Editor. |

**Aufbau: 5/6 anders – Pflicht erfüllt.**

**Gesamturteil:** Strukturell der größte Abstand der drei Sieger. Die Wahl eines verbreiteten iOS-Bedienmusters ist trotzdem kein gestalterischer Fehler.

**Hinweis [E]:** Die geforderten Mindestabstände sind hier ein internes Designkriterium. Sie sind kein rechtlicher Nachweis für Eigenständigkeit und keine Garantie einer App-Store-Zulassung.

---

## 3. Mein Platz 1 und die drei wichtigsten Verbesserungen je Bildschirm

### Bildschirm 1 – Platz 1: V4

**Beibehalten:** Statusgruppen, Gruppensummen, überfällige Rechnungen zuerst, zentrale Neu-Aktion.

| Priorität | Konkrete Verbesserung | Warum |
|---|---|---|
| **1** | **Zahlungszustände eindeutig benennen.** „Überfällig · 2“, „Noch nicht fällig · 2“, „Im Dezember bezahlt · 2“. „6 Tage über Ziel“ durch „6 Tage überfällig“ ersetzen. | „Offen“ kann fachlich auch überfällige Rechnungen einschließen. Die drei Gruppen müssen ohne Nachdenken eindeutig sein. |
| **2** | **Die Liste für viele Rechnungen auslegen.** Ein- und ausklappbare Gruppen mit sichtbarer Anzahl und Summe, überfällige und noch nicht fällige zuerst, bezahlte bei großer Datenmenge eingeklappt. Suche immer erreichbar, Filter über eine einzige gut erreichbare Aktion. | Der Entwurf funktioniert mit sechs Rechnungen. Er darf bei vielen Rechnungen nicht zu einer endlosen Liste werden, in der die zweite Gruppe erst nach langem Scrollen erscheint. |
| **3** | **„Erinnern“ als sichere, große Aktion ausbauen.** Ganze Schaltfläche mit großzügiger Trefferfläche; Tippen öffnet eine vorbereitete Zahlungserinnerung mit Empfänger, Betrag und Rechnung. Erst danach tatsächlicher Versand. Bei großer Schrift Aktion unter den Rechnungsdaten. | Verhindert Fehlversand, verbessert Handschuhbedienung und vermeidet Kollisionen mit langen Kundennamen. |

[E] **Erwartetes A nach Verbesserung: 5/5.** Die häufigsten Aufgaben bleiben unmittelbar erreichbar.

**Nicht machen:** Noch zwei Summenkarten über die Liste setzen. V4 gewinnt gerade deshalb, weil es weniger Dashboard und mehr Arbeitsliste ist.

---

### Bildschirm 2 – Platz 1: V2

**Beibehalten:** Ein zusammenhängender Editor, Kundendaten zuerst, kompakte Positionsliste, dauerhaft erreichbare Vorschau und klar benannter nächster Versandschritt.

| Priorität | Konkrete Verbesserung | Warum |
|---|---|---|
| **1** | **Den Metadatenbereich als eigenständigen Belegkopf neu gestalten.** Statt drei gleichartigen Kästen eine zusammenhängende, offene Datenzeile mit Trennstrichen und klarer typografischer Hierarchie: Rechnungsnummer, Rechnungsdatum, Leistungszeitraum, Zahlungsziel. Bei wenig Platz untereinander. Die Meterstab-Markierung als echten Gliederungsabschluss des Belegkopfs verwenden. | Schafft eine erkennbare eigene Formensprache, macht das Rechnungsdatum auffindbar und verbessert die Robustheit für DE/PL. Die vierte sichtbare Differenz muss im nächsten Entwurf nachgewiesen werden. |
| **2** | **„+ Position hinzufügen“ zur großen, primären Eingabeaktion machen.** Direkte freie Eingabe ermöglichen; Artikelliste als zweiten Weg anbieten. Foto als klar nachrangige Werkzeugaktion „Positionen aus Foto vorschlagen“. Nur bestätigte Werte übernehmen. | Der aktuelle Text legt nahe, dass eine Artikelliste Voraussetzung ist. Das ist gerade für Erstnutzer und individuelle Handwerksleistungen die falsche Hürde. |
| **3** | **Betragsberechnung und untere Aktionen adaptiv machen.** Rabatt und Steuer jeweils mit Bezeichnung und Betrag in eigener Zeile, Gesamtbetrag deutlich abgesetzt. Anlagen und Unterschrift optional einklappbar. Vorschau und „Weiter zum Senden“ bei großer Schrift untereinander; keine abgeschnittenen Beträge oder Beschriftungen. | Verhindert Lesefehler bei Geldbeträgen. Die aktuell sehr kompakte Summenzeile ist für lange Texte, weitere Steuersituationen und große Schrift zu fragil. |

[E] **Erwartetes A nach Verbesserung: 4–5/5.** Keine zusätzlichen Pflichtseiten, keine erzwungene Fotoverwendung und kein Wechsel in einen mehrstufigen Assistenten.

**Wichtig:** Die erste Verbesserung ist auch eine Antwort auf den nicht bestandenen sichtbaren Abstand. Ob sie dafür tatsächlich genügt, muss die nächste Bildrunde zeigen. Ich rechne den Punkt nicht vorab gut.

[G] Für die SwiftUI-Umsetzung würde ich hier adaptive Layouts, dynamisch skalierte eigene Schriften und einen Wechsel zwischen horizontaler und vertikaler Anordnung vorsehen. Keine festen Feldbreiten und keine pauschale Verkleinerung der Schrift, damit alles in eine Zeile passt.

---

### Bildschirm 3 – Platz 1: V2

**Beibehalten:** Zentrale gelbe Neu-Aktion, Auswahl von unten und große, vollständig antippbare Zeilen.

| Priorität | Konkrete Verbesserung | Warum |
|---|---|---|
| **1** | **Dokumenttyp und Eingabemethode trennen.** Im Menü genau zwei Hauptaktionen: „Rechnung schreiben“ und „Angebot schreiben“. „Positionen aus Foto vorschlagen“ im jeweiligen Editor anbieten. | Ein Foto beantwortet nicht die Frage, ob eine Rechnung oder ein Angebot entstehen soll. Die aktuelle Auswahl vermischt zwei unterschiedliche Entscheidungen. |
| **2** | **Die drei gleichartigen Erklärungskarten auflösen.** Kurze Überschrift „Neu erstellen“, darunter zwei große, sachliche Auswahlzeilen mit Dokument- bzw. Angebotssymbol, getrennt durch eine Linie. „Für erledigte Arbeit“ und „Bevor Sie anfangen“ streichen. | Weniger KI-Schablone, weniger Lesearbeit, mehr Eigenständigkeit. Die Erklärungen sind für erfahrene Handwerker banal und in ihrem Absolutheitsanspruch unnötig. |
| **3** | **Die Neu-Aktion technisch und optisch sauber von den Reitern trennen.** „Neu“ öffnet eine Auswahl, ist kein ausgewählter Hauptbereich. Der bisherige Reiter bleibt aktiv. Auswahl mit klarer Abbruchmöglichkeit, adaptiver Höhe und vollständig antippbaren Zeilen umsetzen. | Verhindert einen unklaren Navigationszustand. Die gezeigte Kombination aus abgedunkeltem X, sichtbarer Leiste und zusätzlichem „Abbrechen“ ist unnötig doppelt. |

[E] **Erwartetes A nach Verbesserung: mindestens 4/5.** Der normale Weg bleibt bei zwei bewussten Aktionen: „Neu“ → „Rechnung schreiben“. Die Auswahl wird sogar kürzer.

**Meine klare Produktentscheidung:** Foto gehört nicht in die erste Ebene der Hauptnavigation. Solange seine tatsächliche Nutzung und Zuverlässigkeit nicht belegt sind, sollte die häufigste Kernaufgabe nicht zugunsten einer demonstrativen KI-Funktion zurücktreten.

---

## 4. Blindurteil: KI-Standard oder Design-Agentur?

[E] Beurteilt wird ausschließlich der visuelle Eindruck. Aus einem Bildschirmfoto lässt sich weder die tatsächliche Urheberschaft noch die Art der Programmierung feststellen.

**Legende:** ✓ = Muster vorhanden, △ = teilweise bzw. verwandtes Muster, – = nicht erkennbar, ? = mit dem Material nicht prüfbar.

| Typisches KI-Muster | S1 V4 | S2 V2 | S3 V2 |
|---|:---:|:---:|:---:|
| Gleich runde Karten mit weichem Schatten | – | – | – |
| 2×2-Kacheln mit Zahl und grauem Untertitel | – | – | – |
| Symbol im farbigen Kreis vor jeder Zeile | – | – | △ |
| Begrüßungskopf | – | – | – |
| Fortschrittsring als Hauptelement | – | – | – |
| Verläufe oder Glas | – | – | – |
| Emoji | – | – | – |
| Funkel-Symbole | – | – | – |
| Systemschrift ohne Rangordnung | – | – | – |
| Überall Titel und grauer Untertitel | △ | △ | ✓ |
| Gleichförmige Abstände und wiederholte Bausteine | △ | △ | ✓ |
| Zentrierte Leer-Zustände | ? | ? | ? |
| Jede Seite nach derselben Schablone | △ | △ | △ |

Die letzte Zeile ist nur eingeschränkt zu bewerten: Drei Bildschirme lassen Gemeinsamkeiten erkennen, aber noch nicht die Gestaltung der gesamten App.

### Bildschirm 1 – V4

**Blindurteil: Agentur.**

| Dafür spricht | Dagegen spricht |
|---|---|
| Eigenständige, fachlich motivierte Statusgruppen statt beliebiger Dashboard-Elemente. | Sehr regelmäßige Rahmen und Zeilen könnten wie ein generiertes Komponentenraster wirken. |
| Zahlungszustände bestimmen die Informationshierarchie. | Die vielen Versalien und Rahmen können bei längerer Nutzung optisch anstrengend werden. |
| Die Gestaltung passt zu einem Werkzeug, nicht zu einer Lifestyle-App. | Die Erinnerungsfunktion wirkt noch nicht vollständig zu Ende gestaltet. |

[E] Von allen vorgelegten eigenen Entwürfen ist das einer der überzeugendsten. Er sieht nach einer bewussten Produktentscheidung aus, nicht nach einer Aufforderung an einen Generator, irgendein Rechnungs-Dashboard zu erstellen.

### Bildschirm 2 – V2

**Blindurteil: Agentur, aber noch im Entwurfsstadium.**

| Dafür spricht | Dagegen spricht |
|---|---|
| Gute typografische Hierarchie und brauchbare Trennung zwischen Arbeitsinhalt und Versandaktion. | Fast jede Information bekommt einen eigenen schwarzen Rahmen. |
| Die Positionen sind fachlich und platzsparend aufgebaut. | Drei gleichartige Metadatenkästen sowie zwei gleich große Anlagenkästen erzeugen einen Baukasten-Eindruck. |
| Eigener gestalterischer Zusammenhang mit Bildschirm 1. | Foto, Unterschrift, Artikelliste und Versand konkurrieren um knappen Platz. |

[E] Der Entwurf wirkt eher wie ein bewusst gestalteter Brancheneditor als wie generischer KI-Standard. Er ist aber noch nicht ausreichend redigiert. Eine gute Agentur würde jetzt Elemente entfernen, nicht weitere ergänzen.

### Bildschirm 3 – V2

**Blindurteil: Eher KI-Standard als Agentur.**

| Dafür spricht | Dagegen spricht |
|---|---|
| Eigene Schrift und Schwarz-Gelb-System. | Drei nahezu identische Aktionskarten mit Symbolkasten, Titel und erklärendem grauem Untertitel. |
| Gut erkennbare, große Bedienflächen. | Die Frage „Was möchten Sie schreiben?“ und die Erklärungen wirken unnötig pädagogisch. |
| Keine weichen Schatten, Verläufe oder Emojis. | „Aus Foto“ ist als gleichwertige dritte Option ergänzt, obwohl es logisch nicht in dieselbe Kategorie gehört. |

[E] Hier ist der KI-Eindruck trotz Zollstock-Stil am stärksten. **Eckige Karten sind nicht automatisch eigenständiger als runde Karten.** Wenn die dahinterliegende Informationsarchitektur dieselbe generische Schablone bleibt, hat man lediglich die Oberfläche ausgetauscht.

Die in Aufgabe 3 vorgeschlagene Reduktion auf zwei Dokumentaktionen würde genau dieses Problem adressieren.

### Übergreifendes Blindurteil

[E] Die gemeinsame visuelle Identität ist stark genug, um nicht wie eine beliebige iOS-Abo-App auszusehen. Die Gefahr liegt inzwischen eher im **Übergebrauch des eigenen Stils**:

- Nicht jede Information braucht einen schwarzen Kasten.
- Nicht jede Überschrift braucht Versalien.
- Nicht jede Aktion verdient Gelb.
- Nicht jeder Bildschirm braucht den Meterstab in identischer Dominanz.
- Nicht jede Funktion braucht einen erklärenden Untertitel.

Der Zollstock sollte als wiedererkennbare Marke dienen, nicht als Zwang, jede Oberfläche maximal nach Baustelle aussehen zu lassen.

---

## 5. Schluss

| Bildschirm | Mein Platz 1 | Summe | Abstand sichtbar | Aufbau | KI-Standard/Agentur | Einwand mit Gewicht „hoch“ |
|---|---|---:|---:|---:|---|---|
| 1 – Startseite Rechnungen | **V4** | **4,55/5** | **4/6** | **3/6** | Agentur | **Nein.** Skalierung und eindeutige Zahlungszustände vor Umsetzung klären. |
| 2 – Rechnung schreiben | **V2** | **3,80/5** | **3/6 ❌** | **3/6** | Agentur, Entwurfsstadium | **Ja.** Sichtbare Mindestdistanz verfehlt; freie Positionseingabe und Rechnungsdatum nicht eindeutig sichtbar, Metadatenlayout fragil. |
| 3 – Menüleiste und Neu | **V2** | **4,25/5** | **4/6** | **5/6** | Eher KI-Standard | **Ja.** Dokumenttyp und Foto-Eingabemethode werden in der zentralen Erstellungsnavigation vermischt. |

**Meine Entscheidung für die nächste Designrunde:**

- **S1-V4 weiterführen.** Stärkster Entwurf und geeignete Grundlage für die Produktidentität.
- **S2-V2 gezielt überarbeiten und erneut gegen V1 prüfen.** Kein Wechsel zu V3–V5, um die Abstandsvorgabe künstlich zu erfüllen.
- **S3-V2 strukturell beibehalten, Auswahl radikal vereinfachen.** Zwei Dokumenttypen statt drei konkurrierender Wege.

**Gesamtfazit [E]:** Handfest sollte wie ein verlässliches kaufmännisches Werkzeug für Handwerker wirken. Nicht wie ein Dashboard, nicht wie ein Papierformular auf kleinem Bildschirm und vor allem nicht wie eine KI-Demo. Die stärkste Eigenständigkeit entsteht hier durch die fachlich bessere Reihenfolge der Arbeitsschritte. Genau das zeigt S1-V4 bereits überzeugend.
