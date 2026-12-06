# Gegenlesen: vorlage-macrofactor-1

Stand: 2026-11-30 15:14 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/vorlage-macrofactor-auftrag.md docs/qualitaet/gegenlesen/eingabe/macrofactor-bilder.enc docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3-start.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3d-mahlzeiten.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3k-rezepte.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-4-ergebnis.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-5-fortschritt.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-6-profil.jpg · geschätzte Kosten: 0.27 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

**Urteil:** MacroFactor wirkt aufgeräumter, aber nicht, weil es weniger zeigt. Auf dem Dashboard ist Schwarz für Auswahl und Bedienung zuständig; die bunten Linien und Balken gehören den Daten. Bei GainPlate sind auf „Heute“ gleichzeitig der Rückpfeil, die Tagesmerkmale, der Shake, die Eintragsaktion und die Kamera orange. **Das größte Problem ist die Rangfolge: Die auffälligste Taste bestätigt einen vorgeschlagenen Shake, obwohl das Tellerfoto euer Kernversprechen ist.**

GainPlates stärkster eigener Bildschirm ist das **Foto-Ergebnis**: Man sieht das Gericht, die Schätzspanne und den konkreten Grund für die Unsicherheit. Das ist eine bessere gestalterische Leitidee für GainPlate als das Dashboard der Vorlage.

## A. Was MacroFactor sichtbar kann

| Bereich | Erkennbare Funktionen und Abläufe |
|---|---|
| Übersicht (01–05) | Tagesernährung, Wochenraster und Energiebilanz; zwischen „Verzehrt“ und „Verbleibend“ wechseln; einzelne Wochentage hervorheben. **Vermutung:** Die drei Punkte stehen für horizontal wischbare Ansichten. |
| Analysen (03, 06–11) | Von Übersichtskacheln zu Energieverbrauch, Gewichtstrend, Energiebilanz und Zielfortschritt; Zeitraum wählen, Waagen- und Trendgewicht unterscheiden. Weitere Ansichten für Gewohnheiten, Körpermaße und Nährstoffe bis hin zu Aminosäuren und Vitaminen. |
| Anpassung (12–13, 30) | Dashboard-Kacheln ein-/ausblenden, Bereiche und Kennzahlen umordnen, Anzeigeart wählen. Im Tagebuch unter anderem Stundenbereich, Zeitstempel und Darstellung von Zielüberschreitungen einstellen. |
| Strategie (14–20) | Programmstil wählen: geführt, kooperativ oder manuell. Gleiche oder unterschiedliche Tagesziele festlegen; Energie und Makros per Feld bzw. Regler anpassen; Wochenverteilung ansehen. |
| Tagebuch und Erfassung (21–29) | Tag und Uhrzeit wählen, Eintrag hinzufügen oder bearbeiten. Barcode-/Etikettenscan, Suche, KI, Schnelleingabe und Bibliothek stehen zur Wahl. Suchtreffer zeigen Portionen und Nährwerte. Eigene Lebensmittel manuell oder per Foto/Text anlegen; Tageswerte nachtragen und Tage als unvollständig kennzeichnen. |
| Verwaltung und Service (31–35) | Schnell-/Detailexport und Zeitraum wählen; Einträge für Datensichtbarkeit und Löschung. Support, Fehlerberichte, Roadmap und Aboauswahl mit Gesamt- und Monatspreisen. **Abgrenzung:** Mahlzeitenplanung und Essensvorschläge erscheinen in 33 als Wünsche, nicht als gezeigte fertige Funktionen. |

## B. Stärken und Schwächen der Vorlage

| Stärke | Grenze – besonders bei wenig Appetit |
|---|---|
| Gleiche Kacheln und wiederkehrende Detailansichten machen viele Messgrößen auffindbar. | Auffindbar heißt nicht verständlich: `P`, `F`, `K` und sieben Tagesspalten verlangen Vorwissen. Sie beantworten nicht „Was wäre jetzt machbar?“. |
| Der Gewichtstrend trennt einzelne Wiegungen von der längerfristigen Entwicklung und erklärt den Unterschied (07). Das ist auch beim Zunehmen hilfreich. | Mit nur einem Punkt beansprucht das Diagramm fast einen halben Bildschirm. „100 %“ für „Letzte 0 Tage“ (06) wirkt präziser, als die Datenlage erlaubt. |
| Suche, Scan und stundengenaues Eintragen bieten erfahrenen Nutzern kurze Wege. | Eine fast leere Stundenleiste voller Pluszeichen (21) kann wie eine Liste versäumter Einträge wirken. |
| Umschaltbare Ansichten und ausblendbare Kacheln geben Kontrolle. | „2365 verbleibend“ als größte Zahl (04) stellt die offene Aufgabe in den Mittelpunkt. Für wenig Appetit ist eine freiwillige kleine Ergänzung hilfreicher als eine große Restzahl. |

## C. Warum MacroFactor ruhiger wirkt – und was GainPlate ändern sollte

| Aspekt | MacroFactor | GainPlate: Unterschied → Änderung |
|---|---|---|
| **Schrift** | Im Alltag etwa vier erkennbare Rollen: Seitentitel, Abschnitt/Kennzahl, normaler Inhalt, kleine Zusatzangabe. Kräftige Gewichte setzen wenige Anker. | Im Foto-Ergebnis sind Gericht, beide Spannen und Tagebuchwert fast gleich nachdrücklich. **Eine Hauptkennzahl**, Eiweiß eine Stufe darunter; Buchungswert normal setzen. Kleine graue Erklärungen besser lesbar machen, nicht weiter verkleinern. |
| **Abstände und Raster** | Analysekacheln teilen Titelkante, Diagrammfläche, Trennlinie und Wertzeile. Dadurch lassen sie sich quer lesen. | Bei „Heute gegessen“ verbrauchen separate Mahlzeitenüberschriften, Zwischenräume und stark gerundete Einzelkarten viel Höhe für drei Einträge. Eine gruppierte Liste mit festen Bild-, Text- und Wertkanten verwenden. Das Profil zeigt bereits ein brauchbares Muster. |
| **Farben** | Weiß, Hellgrau, Schwarz tragen die Oberfläche. Vier Datenfarben für Energie und Makros; zusätzlich etwa Violett für Gewicht. Also **nicht wenige Farben, sondern begrenzte Aufgaben je Farbe**. | Orange bedeutet Aktion, Auswahl, Protein, Trend, Trainingstag und Dekoration. Ein einziges, kontrastreiches GainPlate-Orange für die Hauptaktion; Auswahl über Form und Schriftgewicht, Daten über Beschriftung unterscheiden. |
| **Grafiken und Diagramme** | Dünne Linien, zurückhaltende Achsen und getrennte Legenden; allerdings auch viel leere Diagrammfläche. | GainPlates Vier-Wochen-Chart mit Punkten und Trendlinie ist bereits gut. Unklarer ist, worauf sich „+1,5 kg“ gegenüber „+1,3 kg in 3 Wochen“ bezieht. Messgröße und Zeitraum direkt an den Wert schreiben. Das echte Tellerfoto behalten. |
| **Symbole** | Meist kleine einfarbige Zeichen mit wiederkehrender Funktion; Suchlupe, Barcode und Plus sind unterscheidbar. | Besteckkachel, Shake-Symbol, Quellenzeichen und mehrere Kameras konkurrieren auf „Heute“. Dekorative Zeichen streichen; Kamera, Hinzufügen und Bearbeiten einheitlich zeichnen und dort beschriften, wo die Aktion sonst unklar bleibt. |
| **Menüleiste** | Vier Ziele plus mittiges schwarzes Plus. Der aktive Bereich ist dunkel, inaktive Ziele grau; die zusätzliche Suchleiste kostet allerdings Platz. | Erhöhter Foto-Kreis mit Leuchten **und** orangefarbener aktiver Tab wirken wie zwei Auswahlen. Navigation und Aufnahme trennen: vier flache Ziel-Tabs; die Kamera als benannte Aktion auf „Heute“ und im Tagebuch. |
| **Informationsdichte** | Erst Überblick, dann „Alle anzeigen“, dann Details. Nicht überall gelungen: abgeschnittene Kacheltitel (10–11) und umbrochene Tastenbeschriftung (26). | Die erste Tageskarte enthält Restwert, Spanne, Idee, Nährwerte, mehrere Aktionen und Herkunft. Tagesstand, Aufnahme und freiwillige Idee trennen. In der Rezeptliste „Leicht zu essen“ sichtbar lassen, weitere Filter und Detailmerkmale einklappen. |

## D. Was GainPlate übernehmen sollte – nach Wirkung

*Aufwand: grobe Schätzung für die UI-Umsetzung.*

| Rang | Eigene Umsetzung des Prinzips | Aufwand | Zeitpunkt |
|---:|---|---|---|
| 1 | **Ein klarer nächster Schritt:** auf „Heute“ fotografieren, nach der Schätzung ins Tagebuch übernehmen. Eine Idee ist ein Angebot, kein vorweggenommener Eintrag. | mittel | Vor Erstveröffentlichung |
| 2 | **Ruhiger Tagesstand:** Erfasstes statt Fehlendes zuerst; Schätzspanne statt scheinbar exakter Restzahl. Im vorgesehenen Schutzmodus weder Restwerte noch Essensideen zeigen. | mittel | Vor Erstveröffentlichung |
| 3 | **Verbindliche Gestaltungsregeln:** vier Textrollen, ein Flächenakzent, feste Seitenkanten, flache Navigation. Zuerst auf „Heute“ und Foto-Ergebnis anwenden. | mittel | Vor Erstveröffentlichung |
| 4 | **Details auf Wunsch:** Spanne sofort sichtbar; Herkunft, Portionsannahmen und zusätzliche Rezeptmerkmale vertiefbar. Den konkreten Unsicherheitsgrund im Foto-Ergebnis nicht verstecken. | mittel | Vor Erstveröffentlichung |
| 5 | **Wiederholbare Mahlzeitenzeile:** Foto, Name, Uhrzeit, Schätzung; Einzelheiten durch Antippen. | mittel | Vor Erstveröffentlichung |
| 6 | **Verständliche Gewichtsauswertung:** Messung und Trend benennen; bei nur einer Wiegung einen Messwert statt eines leeren Trenddiagramms zeigen. | klein | Vor Erstveröffentlichung |
| 7 | **Gezielte Vertiefung:** weitere Zeiträume im Gewichtsverlauf anbieten, ohne den einfachen Wochen-Abgleich mit zusätzlichen Filtern zu belasten. | mittel | Später |

## E. Was GainPlate bewusst nicht übernehmen sollte

| Nicht übernehmen | Grund |
|---|---|
| Restkalorien-Ring, Stundenraster und Erfüllungsquoten als Startansicht | Sie machen aus einem freiwilligen nächsten Schritt eine sichtbare Lücke. |
| Sieben Tagesbudgets mit separater Makrosteuerung und Mikronährstoff-Dashboard | GainPlates vorhandener Trainingsaufschlag löst die einfachere Aufgabe mit weniger Entscheidungen. |
| Dashboard-Baukasten | Nutzer sollten nicht erst Kacheln abwählen müssen, um eine ruhige App zu erhalten. |
| Futuristische Versaltitel und Rover-Illustration (20) | Das ist MacroFactors Markenstil, nicht die Ursache seiner Übersichtlichkeit. GainPlate hat mit echten Mahlzeiten ein passenderes Bildmotiv. |
| Beitrag zur öffentlichen Lebensmitteldatenbank (28) | Passt nicht zum beschriebenen Versprechen „nur auf dem iPhone, kein Konto“. |

## F. Die zehn konkretesten Design-Änderungen im Wortlaut

1. **„Ersetze auf ‚Heute‘ die dominante Taste ‚Als gegessen eintragen‘ durch ‚Teller fotografieren‘. Biete ‚Eintragen‘ erst an der ausgewählten Idee an.“**
2. **„Zeige zuerst ‚Heute erfasst‘ mit der geschätzten Spanne. Streiche ‚Noch etwa 1.590 kcal‘ als Schlagzeile; im Schutzmodus entfallen Restangabe und Ideenbereich vollständig.“**
3. **„Verwende Orange nur für die Hauptaktion der Ansicht. Entferne Orange-Gelb-Verläufe, Kameraleuchten und orangefarbene Eiweißwerte.“**
4. **„Entferne den erhöhten Foto-Kreis aus der Tab-Leiste. Zeige Heute, Tagebuch, Fortschritt und Profil gleich groß; markiere das aktive Ziel durch gefülltes Symbol und dunkle Beschriftung.“**
5. **„Setze im Foto-Ergebnis die Kalorienspanne groß, die Eiweißspanne mittel und den Tagebuchwert normal. Behalte den Satz zur Unsicherheit durch Haut und Marinade direkt bei der Schätzung.“**
6. **„Richte Überschrift, Karteninhalt und Listenzeilen an einer gemeinsamen Außenkante aus. Verwende als Ausgangsraster 16 pt Seitenrand, 8 pt innerhalb einer Gruppe und 24 pt zwischen Abschnitten.“**
7. **„Ersetze die drei großen Mahlzeitenkarten durch eine gruppierte Liste: Miniatur links, Name und Uhrzeit mittig, Schätzspanne rechts. Bei großer Systemschrift rutscht der Wert unter den Namen.“**
8. **„Entferne ‚Serie: 6 Tage‘ aus dem Tagesstand. Zeige das verbleibende Fotokontingent beim Fotografieren, nicht als zweite Leistungsanzeige neben dem Essen.“**
9. **„Lass ‚Leicht zu essen‘ direkt erreichbar. Bündele die übrigen Rezeptfilter unter ‚Filter‘ und zeige aktive Einschränkungen sichtbar an, statt zwei abgeschnittene Chip-Reihen zu verwenden.“**
10. **„Beschrifte im Fortschritt jede Änderung mit Bezugsgröße und Zeitraum, etwa ‚Gewichtstrend · letzte 4 Wochen‘. Zeige bei nur einer Messung Datum und Gewicht ohne Trendlinie.“**
