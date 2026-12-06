# Gegenlesen: frage-bezahlmodell-1

Stand: 2026-11-30 17:49 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/strategie-bezahlmodell-auftrag.md docs/qualitaet/gegenlesen/eingabe/strategie-bezahlmodell-vorschlag.md · geschätzte Kosten: 0.31 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Zahlen und Annahmen prüfen

**Kennzeichnung:** **[R]** rechnerisch sicher, sofern die Eingaben stimmen; **[G]** aus dem Gedächtnis, nicht zum 30.11.2026 live geprüft; **[S]** Schätzung, Produkthypothese oder empfohlener Startwert. Die externen Studienzahlen im Entwurf sind **nicht verifiziert**.

| Aussage | Gegenrechnung und Urteil |
|---|---|
| „Die harte Schranke verdient fünf- bis achtmal so viel.“ | **[R]** 10,7/2,1 = **5,1-mal so viele Zahler** an Tag 35; 3,09/0,38 = **8,1-mal so viel Umsatz je Download** an Tag 60. Das sind zwei verschiedene Aussagen, keine Verdienstspanne. Zudem ist GainPlates heutiger Einstieg mit drei echten Schätzungen keine sofortige harte Schranke. |
| Benchmarks sagen GainPlates Ergebnis voraus. | Nein. Im Original prüfen: Median oder Mittelwert, Nenner, Kohorte, Länder, Akquisekanal und Definition von „zahlend“. Das obere Quartil ist kein zweiter Planwert. 28 % gegenüber 27 % belegt weder Gleichwertigkeit noch denselben Gewinn. Testlängen sind nicht zufällig zugeteilt; bessere Verlängerung beweist keinen Vorteil durch längeren Test. „Nicht in diesem Datensatz“ heißt nicht „nicht untersucht“. Cal AIs bezahlte Creator und Duolingos Anteil an aktiven Nutzern sind keine Prognose für unbezahlte GainPlate-Downloads. |
| Kosten der Gratis-Fotos | **[R]** Bei **0,0057 € je Foto** und voller Nutzung kosten 1/Tag, 5/Woche und 3/Woche im Monatsmittel je 1.000 aktive Nutzer rund **173 €, 124 € und 74 €**. Drei am Tag kosten rund **520 €**. Die Rundungen im Entwurf sind brauchbar. **Falsch ist „Höchstkosten“ bei unbegrenzt:** Drei am Tag sind ein Szenario, kein Limit. Den Stückpreis an der echten Modellrechnung prüfen, einschließlich Wiederholungen, Fehlern und gegebenenfalls Textanfragen. |
| Nettoerlös je Zahler | **[R]** Bei deutschem Bruttopreis, 19 % USt und tatsächlich 15 % Apple-Provision: `Brutto / 1,19 × 0,85` = **22,14 €** jährlich bzw. **4,28 €** monatlich. Mit dem angenommenen Mix ergibt das **18,42 €** je Zahler, vor Erstattungen und KI. Die Rechnung stimmt; Jahresanteil, drei bezahlte Monate und Provisionssatz sind keine Gewissheiten. Der Jahrespreis liegt rund **57 %** unter zwölf Monatsraten. |
| 30 € bzw. 100 € KI-Kosten im ersten Jahr | **[R]** Drei Startfotos × 1.000 Downloads kosten bei voller Ausschöpfung schon **17,10 €**. Nehmen nur die 30–60 Zahler im angenommenen Tarifmix während ihrer bezahlten Zeit drei Fotos täglich auf, kommen grob **130–260 €** hinzu, noch ohne Tests. Umgekehrt ergeben 70 im Jahresmittel aktive Gratis-Nutzer × 5 Fotos × 52 Wochen rund **104 €**. Diese Rechnung stimmt **nur für die Gratis-Fotos**. In beiden Modellen fehlen eigene Nutzungsannahmen für Testende und Zahler. |
| „1,5- bis 2-mal mehr Downloads reichen.“ | **[R]** Das entsteht ungefähr, wenn man jeweils die unteren und jeweils die oberen Szenarien paart. Für diese Paarung gibt es keinen Beleg. Außerdem darf eine Zahlerquote an Tag 35 nicht kommentarlos als Quote des ganzen ersten Jahres dienen. |

**Die entscheidende fehlende Zahl:** Wie viele **zusätzliche Erstdownloads** bringt der Gratis-Kern bei vergleichbarem Akquiseaufwand? Der nötige Faktor ist `Deckungsbeitrag je Download bisher / Deckungsbeitrag je Download neu`, jeweils über denselben Zeitraum, nach Erstattungen und **allen** variablen Kosten. Ist der neue Beitrag negativ, hilft mehr Verbreitung finanziell nicht. Dafür zuerst echte Modellkosten und Nutzung nach Gratis, Test und bezahlt trennen; lokale Funktionen haben kaum Grenzkosten, aber durchaus Pflegeaufwand.

## 2. Grenze gratis und Premium

**[S] Gratis muss einen vollständigen kleinen Erfolg liefern:** „Ich kann unkompliziert eintragen und nach einer Woche verstehen, wie es lief.“ Deshalb gratis: manuelle Eingabe und Tagebuch, wenige vollwertige Fotos mit Korrektur, freiwillige Gewichtskurve **und ein einfacher beschreibender Wochenrückblick**. Export, Sicherung, Schutz und Hilfe bleiben frei.

**[S] Wahrscheinlichster Kaufanlass:** Wer regelmäßig fotografiert, bezahlt für **weniger Eingabearbeit**. Der stärkere Grund, das Abo zu *behalten*, dürfte der **anpassbare Wochenplan mit Einkaufsliste** sein: Er beantwortet „Was esse und kaufe ich nächste Woche?“ statt nur „Was habe ich gegessen?“. Das sind Hypothesen, keine belegten Kaufmotive.

Die drei wahrscheinlichsten Grenzfehler:

1. **Den ersten Aha-Moment sperren.** Ist jeder Wochen-Abgleich Premium, bleibt gratis nur ein Protokoll. Verlauf gratis erklären; konkrete Planung und optionale Anpassung verkaufen.
2. **Fotos nach einer bequemen runden Zahl verteilen.** Fünf pro Woche könnten Gelegenheitsnutzern dauerhaft reichen; eins pro Tag verhindert dagegen den Test mehrerer Mahlzeiten an einem Tag. Mit drei flexibel nutzbaren Fotos pro Woche beginnen, nicht mit schlechterer Schätzqualität.
3. **Zu viele Schlösser statt eines klaren Angebots.** Körpermaße, Fortschrittsfotos und Nährstoff-Entdecker sind weder belegte Kauftreiber noch gute Druckmittel. Zwei Premium-Vorteile zeigen: bequemer erfassen, besser planen. Keine sensiblen Körperdaten als Verkaufsvorschau.

## 3. Die drei Ideen des Inhabers

| Idee | Nutzen | Risiko: Bewertungen, Apple, Kosten, Gratis-Gewöhnung | Urteil |
|---|---|---|---|
| **(a) 1–2 Monate gratis für alle** | Genug Zeit für mehrere Wochenzyklen. | Enttäuschung am Stichtag; transparente Befristung ist nicht per se ein Prüfproblem, unklare Verlängerung schon. Bei 1.000 durchgehend Aktiven und drei Fotos täglich kosten allein 60 Tage **1.026 € [R]**. Man lernt spät, wer zahlt, und verankert den Preis null. | **Nein für den öffentlichen Start.** Für einen kleinen Produkttest allenfalls vorab begrenzt und ausdrücklich befristet. |
| **(b) Erst gratis, dann „geht nicht mehr“** | Geringste Einstiegshürde. | Erwartbarer Vertrauens- und Bewertungsschaden; irreführende Darstellung und Entzug bereits bezahlter Leistung sind besondere Prüfrisiken. Bis zur Umstellung offene Kosten, stärkste Gratis-Gewöhnung. Die zwei Testwochen reparieren das nicht. | **Nein.** Insbesondere nie Tagebuch oder Export als Pfand verwenden. |
| **(c) Dauerhafter Kern, sichtbares Premium** | Empfehlbar auch an Menschen, die kein Abo wollen; Zahlungsbereitschaft ab Start beobachtbar. | Schlechte Bewertungen, wenn „gratis“ nur eine Wand aus Schlössern ist. Bei klarer Abgrenzung und regulärem In-App-Kauf geringeres Prüfproblem. Dauerhafte KI-Kosten; ein Teil wird nie zahlen. | **Ja, als messbarer Versuch**, nicht als Glaubenssatz über Mundpropaganda. |

## 4. Verbreitung ohne Budget

| Maßnahme | Was tatsächlich funktioniert |
|---|---|
| **Teilbares Teller-Etikett** | Technisch einfach ohne Konto. **[S]** Ein appetitliches Gericht mit Rezeptidee ist eher teilenswert als ein persönlicher Kaloriennachweis. Foto oder Einkaufsidee anbieten, Nährwerte standardmäßig aus, Vorschau vor dem Teilen. Ein kleines Logo ist noch kein Installationsweg: optionalen Store-Link im Begleittext anbieten. |
| **Einladungscode** | Ein normaler Empfehlungslink braucht kein Konto. Ein Apple-Angebotscode gibt dem Empfänger einen Vorteil, belegt aber weder eine persönliche Einladung noch eine zusätzliche Installation. **Keine Prämie für Einladende**: Zuordnung, Mehrfacheinlösung, Support und Datenschutz lohnen sich anfangs nicht. |
| **Creator-Codes** | Ein kostenloses Abo ist für den Creator keine verlässliche Gegenleistung für Produktion und Reichweite. Zwei passende kleine Creator persönlich ansprechen; je einen Kampagnenlink, einen konkreten Videoanlass und nur bei Bedarf ein Apple-Angebot. Einlösung ≠ zahlender Neukunde. Keine Zeit in ein ungenutztes Code-Programm stecken. |
| **Gründer-Phase** | Als befristete Feedbackrunde sinnvoll, als sechs Wochen Gratis-Premium plus Dauerpreis unnötig kompliziert. „Erste 1.000“ setzt eine belastbare Zählung voraus und begrenzt die Kosten nicht ausreichend. **Kalenderdatum statt Nutzerzähler; kein Dauerpreisversprechen.** |

**Was fehlt:** ein wiederholbarer Zugang *vor* dem Share-Button. **[S]** Ein kurzes eigenes Format testen, etwa „Drei unkomplizierte Zwischenmahlzeiten mit einer Einkaufsliste“, mit passender Store-Seite und Kampagnenlink. Aufwand in Stunden mitnotieren. Ein geteilter Teller aus einer noch kaum installierten App ersetzt keine Erstverteilung.

## 5. Apple-Regeln und EU-Recht

**[G] Kein bestätigter Regelstand zum 30.11.2026.** Vor Veröffentlichung Apples aktuelle *App Review Guidelines* und die App-Store-Connect-Hilfe zu *Offer Codes*, *Introductory Offers* und Berichten prüfen.

| Punkt | Korrektur bzw. Prüfauftrag |
|---|---|
| **Angebotscodes** | Nach meinem Kenntnisstand gibt es Einmal- und benutzerdefinierte Codes, konfigurierbare Berechtigung für neue, bestehende oder frühere Abonnenten und grundsätzlich eine Einlösung je Kunde **und Angebot**, nicht je beliebigem Creator-Code. Die Sechsmonatsfrist nicht pauschal auf Custom Codes übertragen. Die genannten **1 Mio. pro App/Quartal** und **25.000** vor Planung im aktuellen Connect-Konto prüfen: Erzeugungskontingent, Losgröße, Einlöselimit und tatsächliche Einlösungen sind verschiedene Dinge. Ebenso prüfen, ob der benötigte Bericht nach *Custom Code* oder nur nach *Angebot* trennt. |
| **Angebotsdauer und Gründerpreis** | Ein Code für einen zeitlich begrenzten Rabatt ist **kein dauerhafter Gründerpreis**. Dafür wäre eine eigene, unterstützte Preisgestaltung mit klarer Verlängerungsregel nötig. Nicht versprechen. Zusammenspiel mit dem Einführungstest konfigurieren und testen: „ein Monat **statt** 14 Tagen“ nicht bloß in den Werbetext schreiben. |
| **3.1.1 / 3.1.2** | Für das hier geplante reguläre Store-Abo digitale Premium-Rechte über In-App-Kauf/StoreKit verwalten, keinen eigenen Lizenzschlüssel als Ersatz bauen. Ein Kampagnenlink ohne Freischaltung ist etwas anderes. Apples Codes sind kein pauschaler Freibrief für jede Empfehlungsmechanik. Bei einer Modellumstellung bereits bezahlte Hauptfunktionen nicht entziehen. |
| **3.2.2** | Eine Bewertung nicht zur Zugangsvoraussetzung machen; für bezahlte Leistung keine Zusatzhandlung wie einen Social-Post verlangen. Freiwilliges Teilen ohne Nachteil ist etwas anderes. „Poste ein Video für Premium“ würde ich **nicht** einführen; daraus folgt aber kein Verbot normaler, getrennter Creator-Werbung. |
| **Creator-Werbung** | Gratis-Premium, Vergütung, Provision oder eine vereinbarte Veröffentlichung können einen kommerziellen Zweck begründen. Vereinbarte Kooperation klar als **„Werbung“/„Anzeige“** kenntlich machen, nicht im Hashtag-Block verstecken. Ein unabhängiger unbezahlter Bericht ist nicht automatisch Werbung. Vereinbarung und Kennzeichnung für die Zielländer prüfen lassen. |
| **Preis, Test, Datenschutz** | Auf der Bezahlseite den lokalisierten **Gesamtpreis einschließlich Steuern**, Abrechnungsperiode, Testende, anschließenden Preis, automatische Verlängerung und Kündigungsweg klar nennen. Beim Jahr **30,99 €/Jahr**, nicht dominant nur den Monatsgegenwert. Testberechtigung prüfen; eine optionale lokale Erinnerung ersetzt keine Preisangabe. **Rechtlich prüfen lassen:** Verbraucherinformationen und Widerruf im konkreten Apple-Vertriebsmodell, Gesundheitsversprechen sowie Rechtsgrundlage, Einwilligung, Empfänger und Löschfristen der Fotoverarbeitung. „Daten nur auf dem iPhone“ ist ohne ausdrückliche Ausnahme für **Vermittler und KI-Anbieter** falsch. |

## 6. Schutz

**Keine Kaufansprache nach Gewichtsverlust, verfehltem Ziel, ausgelassener Mahlzeit oder auffälligem Eintrag.** „Du hast zu wenig gegessen – schalte jetzt deinen Plan frei“ macht Sorge zum Verkaufshebel. Ebenso schädlich: rote Defizitwarnungen, verlorene Serien, Vorher-nachher-Vorschauen oder ein gesperrter Rückblick genau nach dem Wiegen.

Bei ausgeschöpften Fotos neutral: **„Deine Gratis-Fotos sind für diese Woche genutzt. Du kannst die Mahlzeit weiterhin manuell eintragen.“** Keine automatische Bezahlseite; Premium nur auf ausdrücklichen Tipp. Schutzmodus jederzeit selbst wählbar, ohne Diagnose: Zahlen und Gewicht ausblendbar, keine Kaufhinweise, Hilfe und bisherige Einträge immer erreichbar. Keine automatische Zielverschärfung aufgrund einer einzelnen Wägung.

## 7. Empfehlung und Umstellregel

**[S] Startmodell:** dauerhaft nutzbarer Gratis-Kern aus Abschnitt 2, **3 Fotos je rollierenden 7 Tagen**. Premium mit Wochenplanung und **21 KI-Schätzungen je rollierenden 7 Tagen**, auch im Test; kein „unbegrenzt“. **14 Tage** freiwilliger Premium-Test, weil eine Wochenfunktion vor dem Kauf erlebbar sein soll – nicht wegen eines vermeintlichen Studienbeweises. **5,99 €/Monat, 30,99 €/Jahr.** Start-Aktion: vier Wochen öffentliche Rezept- und Einkaufslistenserie mit Feedback-Einladung, **kein zusätzlicher Gratiszeitraum**.

**Budget ist eine Nebenbedingung, kein Erfolgsmaß:** **[S]** zunächst höchstens **100 €/Monat für Gratis-KI** vorsehen; den Rest der 200 € für Test-/Zahlernutzung, Vermittler, Store und sonstige laufende Ausgaben kalkulieren. Bei 0,0057 € sind 100 € rund **17.500 Modellaufrufe [R]**. Vor Start mit realen Rechnungen und bestehenden Verpflichtungen nachrechnen. Ein lokaler Gerätezähler ist nach Neuinstallation kein harter Kostenschutz. Braucht es eine harte Grenze, muss der Anbieter oder Vermittler Gratisverbrauch **global** begrenzen können, ohne Fotos zu protokollieren; mögliche Kapazitätsgrenze transparent nennen und bezahlte Kontingente separat absichern. **Ohne diese Trennung nicht breit ausrollen.**

**Genau drei Kennzahlen**, verglichen mit dem bisherigen Modell bei ähnlichem Veröffentlichungsaufwand. Fehlt eine Basis, zuerst das bisherige Modell messen; Branchenwerte sind keine Kontrollgruppe.

| Kennzahl | Nach 30 Tagen | Nach 90 Tagen / Entscheidung |
|---|---|---|
| **1. Organische Erstdownloads je 30 Tage** | Store-Erstdownloads, nicht Views oder Code-Einlösungen. Eigene Kampagnen gesondert ansehen. | Prüfen, ob der Zuwachs auch nach der Start-Aktion bleibt. Ohne saubere Zuordnung ist das Reichweite, kein Beweis für Mundpropaganda. |
| **2. Erste bezahlte Abos je 100 Erstdownloads** | Keine Teststarts mitzählen. Nur gleich lange beobachtete Gruppen vergleichen; bei wenigen ausgereiften Tests kein Urteil. | Mit gleicher Beobachtungsdauer wie bisher erneut vergleichen. Falls Store-Berichte keine Kohortenzuordnung erlauben, die Periodenquote ausdrücklich nur als Näherung verwenden. |
| **3. Deckungsbeitrag je 30 Tage** | Netto-Aboerlös nach Erstattungen, Jahreserlös zeitanteilig, minus **sämtliche** variablen KI-/Vermittlerkosten. Nicht den gesamten Jahreskauf als Gewinn des Startmonats buchen. | Die letzten zwei 30-Tage-Fenster gegen die Basis prüfen. Das ist der wirtschaftliche Test, ob zusätzliche Reichweite die geringere Zahlung je Download ausgleicht. |

**Umstellregel [S]:** Bei drohender Budgetüberschreitung sofort weitere Gratis-Aktionen stoppen, nicht laufende Aborechte kürzen. Sonst an Tag 30 nur klare Kosten- oder Angebotsfehler korrigieren. Liegen an Tag 90 trotz vergleichbarem Akquiseaufwand **beide** letzten Beitragsfenster unter der Basis und schließt sich die Lücke nicht, genau einen Hebel ändern: bei zu hohen Fotokosten das Gratis-Kontingent für neue Nutzer senken; bei tragbaren Kosten, aber schwacher Zahlung zuerst den Premium-Plan verbessern. Fehlen Reichweite oder genügend Käufe für einen sinnvollen Vergleich, nicht vorschnell den Gratis-Kern abschaffen.

## 8. Entscheidungen für den Inhaber

| Frage | Möglichkeit A | Möglichkeit B | Empfehlung |
|---|---|---|---|
| Was bleibt gratis? | Nur erfassen | Erfassen plus einfacher Wochenrückblick | **B** |
| Wie viele Gratis-Fotos? | 3 flexibel pro Woche | 5 pro Woche oder 1 täglich | **A**, mit separatem Kostenlimit |
| Was verkauft das Abo? | Viele gesperrte Analysen | Mehr Foto-Komfort und konkreter Wochenplan | **B** |
| Wie lange testen? | 7 Tage | 14 Tage, ausdrücklich gestartet | **B**, Preise zunächst unverändert |
| Welche Start-Aktion? | Gratis-Premium und Gründerpreis | Befristete Inhalts- und Feedbackserie | **B** |
| Wie verbreiten? | Prämiensystem und viele Creator-Codes | Freiwilliges Teilen, Kampagnenlinks, zwei Creator-Tests | **B** |
