# Gegenlesen: frage-design-rezepte-3

Stand: 2026-12-14 22:40 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-3-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-2-speichern.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-3-pruefen.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-4-rezept.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-5-kochmodus.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-6-plan.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-7-einkauf.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/r3/r3-8-kochbuecher.jpg · geschätzte Kosten: 0.42 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Design-Abstimmung „Rezeptheft“ – Blindwahl Runde 3

## 1. Einzelbewertung aller 24 Entwürfe

**Bewertungsmaßstab:** 0–10 Punkte je Kriterium, 10 ist der Bestwert. Gewichtete Summe auf 100 Punkte.

| Kriterium | Gewicht | Bewertungsmaßstab |
|---|---:|---|
| A – Hauptaufgabe schnell | 25 % | Erkennbarkeit, notwendige Interaktionen, Priorisierung |
| B – Lesbarkeit im Einsatz | 20 % | Schrift, Kontrast, Blickführung, Bedienung in Küche und Supermarkt |
| C – Ehrlichkeit | 15 % | Verständliche Zustände, Kosten, Unsicherheiten, Folgen einer Aktion |
| D – Vertrauter Ablauf | 10 % | Erwartungskonformität, Orientierung, verständliche Bedienelemente |
| E – Eigenständigkeit | 20 % | Wiedererkennbarkeit, gestalterische Qualität, kein KI-Baukasten |
| F – Robustheit | 10 % | Acht Sprachen, lange Inhalte, variable Datenmengen, technische Umsetzbarkeit |

**Berechnung:** `A × 2,5 + B × 2 + C × 1,5 + D + E × 2 + F`

**Einordnung der Aussagen:**

- **Sicher:** Sichtbare Eigenschaften der vorgelegten Entwürfe und rechnerische Ergebnisse.
- **Aus dem Gedächtnis:** Etablierte Gestaltungs- und Bedienkonventionen, insbesondere für mobile Anwendungen. Keine Berufung auf ungeprüfte App-Store-Vorschriften.
- **Schätzung:** Sämtliche Einzelnoten, die erwartete Bediengeschwindigkeit, Lesbarkeit unter realen Bedingungen und Auswirkungen auf das Nutzerverhalten. Keine Nutzertests.
- **Nicht feststellbar:** Tatsächliche Touchflächen, dynamische Schriftgrößen, Bildschirmleser-Unterstützung, Funktion der Interaktionen sowie die Richtigkeit der dargestellten Preis- und Verarbeitungsaussagen.

**KI-Muster:** Ich zähle die genannten Muster nach ihrer erkennbaren gestalterischen Verwendung, nicht mechanisch nach einzelnen Elementen. Eine funktionale Tabelle ist beispielsweise keine Kachelübersicht. Wiederverwendete Navigation ist keine Schablonenseite. Ab zwei erkennbaren Mustern wäre ein Entwurf trotz guter Punktzahl nicht freigabefähig. Die genaue Schriftfamilie lässt sich aus den Bildern nicht zuverlässig bestimmen.

### Bildschirm 1 – Start

Hauptaufgabe: Das gegenwärtig relevante Rezept finden, mit dem Kochen beginnen oder ein weiteres Rezept aufrufen beziehungsweise hinzufügen.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **X** | 9 | 9 | 9 | 9 | 9 | 8 | **89,0** | 1 | Sehr klare Hierarchie: heute kochen, suchen, zuletzt gespeichert. Hervorragender Kontrast der Hauptaktion. Die Liste darunter ist etwas konventionell, aber effizient. |
| Y | 8 | 7 | 8 | 8 | 9 | 6 | 78,0 | 0 | Eigenständiger, informativer Wochenüberblick. Aber Kalender, Rezept, Einkauf und zuletzt gespeicherte Rezepte konkurrieren. Kleine Beschriftungen, unerklärte Farbquadrate, wenig Platz für Übersetzungen. |
| Z | 7 | 8 | 9 | 8 | 8 | 8 | 79,0 | 0 | Ruhig und lesbar. Allerdings erhält das zuletzt gespeicherte Rezept mehr Gewicht als das tatsächlich für heute geplante Essen. Die Suche wirkt wichtiger als das Kochen. |

**KI-Muster:** X verwendet in der unteren Liste durchgehend Titel mit grauem Untertitel.

**Kritik:** X gewinnt deutlich, allerdings nur für den dargestellten Zustand mit vorhandenem Wochenplan. Eine Startseite, deren bester Bestandteil bei neuen oder ungeplant kochenden Nutzern wegfällt, ist noch kein fertiges Startseitenkonzept. Dafür ist eine gleichwertige Alternative erforderlich.

Y versucht, die gesamte App auf einer Seite zu erklären. Das ist produktstrategisch nachvollziehbar, aber im täglichen Gebrauch unnötig anstrengend.

### Bildschirm 2 – Rezept speichern

Hauptaufgabe: Ein Rezept aus der gewünschten Quelle möglichst unmittelbar übernehmen und vorher verstehen, was der Import kostet.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **X** | 9 | 8 | 8 | 9 | 8 | 8 | **83,5** | 0 | Beste Gliederung nach Quellen. Link, Kamera, Bildschirmfoto und manuelle Eingabe sind direkt erkennbar. Das Kontingent ist sichtbar, aber zu weit von der Importaktion entfernt. „Neue Seite“ ist unnötig indirekt. |
| Y | 9 | 8 | 7 | 8 | 9 | 7 | 82,0 | 0 | Beste Inszenierung eines erkannten Links. Kontingent direkt darunter. Allerdings fehlt der Bezugszeitraum; andere Quellen erscheinen nachrangig. Lange URLs und die große Farbfläche beanspruchen viel Platz. |
| Z | 8 | 6 | 8 | 8 | 8 | 5 | 73,0 | 0 | Erklärt als einziger Entwurf konkret die Abbuchung eines erfolgreichen Imports und die Bezahlschranke. Dafür überladen mit Tarifbezeichnungen, Sternchen, Preis, Kästchen und Erläuterungen. |

**KI-Muster:** Die beiden nebeneinanderstehenden Quellenschaltflächen bei Z sind noch kein 2×2-Kachelraster. Auch die Kontingentanzeige ist kein Fortschrittsring.

**Kritik:** Z hat die beste Absicht bei der Monetarisierung, aber die schlechteste redaktionelle Umsetzung.

„FREI*“ und unmittelbar darunter „zählt als Import“ ist vermeidbar missverständlich. Entweder ist eine Funktion unbegrenzt kostenlos oder sie verbraucht ein begrenztes Kontingent. Das muss direkt an der Aktion stehen.

Außerdem sind die dargestellten Geschäftsmodelle nicht eindeutig identisch. Falls beispielsweise Fotoimporte tatsächlich kostenpflichtig sind, verschweigen X und Y diese Einschränkung im gezeigten Zustand. Dann müssten beide bei C deutlich schlechter abschneiden.

Die Aussagen „Verarbeitung auf dem iPhone“, „Kein Konto nötig“ und „nur wenn das Einlesen klappt“ sind Produktversprechen, keine Dekoration. Nur verwenden, wenn sie technisch tatsächlich eingehalten werden.

### Bildschirm 3 – Rezept prüfen

Hauptaufgabe: Fehler oder Unsicherheiten beim Import erkennen, gezielt korrigieren und das Rezept anschließend speichern.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| X | 8 | 8 | 9 | 8 | 9 | 7 | 82,5 | 0 | Sehr verständliche Rückfrage und explizite Möglichkeit, ohne Größenangabe fortzufahren. Die große Problemfläche verdrängt allerdings andere Prüfaufgaben. Zubereitung nicht sichtbar erreichbar. |
| Y | 8 | 7 | 7 | 8 | 9 | 5 | 75,5 | 0 | Originalquelle erreichbar, mehrere Lösungswege, kompakte Gesamtübersicht. Drei gleichgewichtete kleine Schaltflächen sind aber übersetzungsanfällig. „Etwas Feta nach Geschmack“ wird zu Unrecht wie ein Erkennungsfehler behandelt. |
| **Z** | 9 | 9 | 8 | 9 | 8 | 8 | **85,5** | 0 | Rückfrage genau an der betroffenen Zutat. Alle wesentlichen Bereiche bleiben sichtbar. Zutaten, Zubereitung, Kochbuch und Speichern bilden einen nachvollziehbaren Ablauf. Möglichkeit zum bewussten Überspringen nicht eindeutig. |

**KI-Muster:** Keine eindeutig erkennbaren.

**Kritik:** Hier ist Z strukturell besser als der visuell auffälligere X. Ein Prüfproblem gehört an die betroffene Stelle und sollte nicht den gesamten Bildschirm übernehmen.

Der größte inhaltliche Fehler liegt bei Y: **Eine absichtlich ungenaue Rezeptangabe ist kein Importfehler.** „Nach Geschmack“ ist eine gültige Mengenangabe, nur eben keine numerisch addierbare.

Die App muss mindestens unterscheiden zwischen:

- tatsächlich unleserlicher beziehungsweise unsicher erkannter Angabe,
- bekannter, aber nicht umrechenbarer Einheit,
- absichtlich offener Menge.

Sonst produziert die App unnötige Rückfragen und erzieht Nutzer dazu, Warnungen grundsätzlich wegzudrücken.

### Bildschirm 4 – Rezept

Hauptaufgabe: Schnell beurteilen, ob man das Rezept kochen möchte und kann, Portionen anpassen, Zutaten prüfen und den nächsten Schritt auslösen.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| X | 8 | 8 | 9 | 8 | 9 | 6 | 81,5 | 0 | Sehr gute Gegenüberstellung von Menge und Zutat, sichtbare Herkunft, praktische Einheitenwahl. Der Kopf ist eng und technisch, das Farbquadrat ohne erkennbaren Nutzen. Einkauf nicht direkt sichtbar erreichbar. |
| **Y** | 9 | 9 | 9 | 10 | 8 | 9 | **89,0** | 0 | Klarster Rezeptaufbau. Zutaten sofort überschaubar, Mengen hervorgehoben, Portionen einfach anpassbar. Planen, Einkaufen und Kochen logisch platziert. Visuell etwas zurückhaltend. |
| Z | 8 | 8 | 9 | 8 | 9 | 7 | 82,5 | 0 | Gute, eigenständige Darstellung der Zubereitung mit Mengen direkt im Text. Als Rezeptübersicht allerdings verkehrt priorisiert: Die vollständige Zutatenliste liegt hinter einer weiteren Aktion. |

**KI-Muster:** Keine eindeutig erkennbaren.

**Kritik:** Y gewinnt, obwohl der Bildschirm am wenigsten spektakulär aussieht. Das ist kein Zufall. Eine gute Rezeptansicht muss zuerst als Arbeitsunterlage funktionieren.

Z verwechselt teilweise Rezeptansicht und Kochmodus. Wer vor dem Kühlschrank steht, möchte nicht drei Absätze durchsuchen, um festzustellen, ob Butter und Parmesan vorhanden sind.

Bei X ist die Einheitenumschaltung nur sinnvoll, wenn die Umrechnung zuverlässig funktioniert. Acht Sprachen bedeuten nicht automatisch acht sauber unterstützte Maßsysteme. Insbesondere Volumen- und Gewichtsangaben sind nicht beliebig gegeneinander austauschbar.

### Bildschirm 5 – Kochmodus

Hauptaufgabe: Aus ungefähr 60 cm Entfernung den nächsten Arbeitsschritt verstehen, benötigte Mengen erkennen und mit nassen Händen sicher navigieren.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **X** | 10 | 9 | 9 | 9 | 9 | 7 | **90,5** | 0 | Beste funktionale Umsetzung. Große Arbeitsanweisung, Menge vollständig sichtbar, echter Timer, riesige Navigation und Vorschau auf den nächsten Schritt. Die sehr große untere Fläche kann bei längeren Schritten problematisch werden. |
| Y | 9 | 9 | 8 | 9 | 9 | 8 | 87,5 | 0 | Sehr gute Fernwirkung, ruhige Schrittfolge, hervorragende Trennung von Anweisung und Zutaten. Zeitangabe ohne erkennbare Timerfunktion. Vollflächiges Blau ist ausdrucksstark, aber nicht automatisch besser lesbar. |
| Z | 8 | 8 | 10 | 8 | 8 | 7 | 82,0 | 0 | Ehrliche Kennzeichnung als ungefähre Garzeit, gut lesbare Erklärung und verständliche Vorschau. Die große 18 dominiert unnötig, die seitliche Schrittnavigation kostet wertvolle Textbreite. |

**KI-Muster:** Keine eindeutig erkennbaren. Die nummerierte Schrittfolge ist funktional und kein dekoratives Fortschrittselement.

**Kritik:** X ist der funktionale Referenzentwurf der gesamten Runde.

Der Timer ist hier keine nebensächliche Zusatzfunktion. Wenn ein Rezept eine Arbeitsdauer vorgibt, ist die Möglichkeit, diese direkt zu starten, ein konkreter Vorteil gegenüber einer gewöhnlichen Rezeptansicht.

Y ist gestalterisch überzeugender als X, aber nicht funktional vollständiger. Z setzt die Zeit zu stark in Szene: Beim Risotto ist die Konsistenz wichtiger als eine vermeintlich exakt einzuhaltende Minutenzahl.

Alle drei Entwürfe zeigen relativ kurze Schritte. Keiner beweist, dass der Kochmodus auch mit langen importierten Anweisungen, mehreren Zutaten pro Schritt und deutlich vergrößerter Schrift funktioniert.

### Bildschirm 6 – Wochenplan

Hauptaufgabe: Die gesamte Woche überblicken, Lücken erkennen, Rezepte einplanen und daraus den Einkauf ableiten.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| X | 7 | 9 | 9 | 8 | 8 | 8 | 81,0 | 1 | Sehr gute Tagesansicht mit Zeiten, Portionen und Änderungsmöglichkeiten. Als Wochenplan unzureichend: Man sieht nicht, was an den anderen sechs Tagen geplant ist. |
| **Y** | 9 | 8 | 9 | 9 | 9 | 8 | **87,0** | 0 | Beste Übersicht über die Woche bei vernünftiger Textbreite. Mehrere Mahlzeiten pro Tag möglich. Einkauf unmittelbar angebunden. Freie Mahlzeiten innerhalb bereits belegter Tage sind allerdings nicht offensichtlich ergänzbar. |
| Z | 8 | 6 | 9 | 9 | 7 | 4 | 72,5 | 0 | Verständliches Kalendermodell und sofort erkennbare freie Plätze. Aber eine 7×3-Matrix auf einem Telefon ist für reale Rezeptnamen und acht Sprachen zu eng. Viele Pluszeichen erzeugen Unruhe. |

**KI-Muster:** X wiederholt die Kombination aus Titel und grauen Zusatzinformationen in nahezu jedem Mahlzeitenblock. Das Raster bei Z ist eine funktionale Planungstabelle, kein dekoratives Kachelmuster.

**Kritik:** X ist ein guter Tagesplan, aber kein ausreichend guter Wochenplan. Die sieben Datumsfelder im Kopf täuschen mehr Wochenübersicht vor, als tatsächlich verfügbar ist.

Z sieht mit sorgfältig ausgewählten kurzen Rezeptnamen plausibel aus. Bereits „Pfannkuchen“ füllt das Feld weitgehend. Bei „Überbackene Zucchini mit Tomaten und Mozzarella“ bricht das Konzept praktisch zusammen.

Y hat die richtige Informationsarchitektur. Allerdings muss „nur Neues kommt dazu“ technisch präzise definiert sein. Änderungen von Portionen, entfernte Rezepte und bereits abgehakte Einkäufe dürfen nicht zu widersprüchlichen Listen führen.

### Bildschirm 7 – Einkaufsliste

Hauptaufgabe: Im Supermarkt einhändig Artikel finden, Mengen prüfen, abhaken und versehentliche Änderungen korrigieren.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **X** | 9 | 9 | 9 | 10 | 8 | 9 | **89,0** | 1 | Beste Balance aus Übersicht, Schriftgröße und vertrauter Bedienung. Keine zusätzliche Betriebsart erforderlich. Offene und erledigte Artikel klar getrennt. Herkunft der Summen könnte besser aufgeschlüsselt werden. |
| Y | 8 | 7 | 10 | 8 | 9 | 6 | 81,0 | 1 | Beste fachliche Transparenz: Herkunft der Mengen, gesonderte unbestimmte Angaben und Rückgängig-Funktion. Für den Supermarkt zu kleinteilig. „Im Laden“ wirft die Frage auf, warum die aktuelle Liste nicht bereits dafür geeignet ist. |
| Z | 8 | 9 | 5 | 6 | 9 | 8 | 77,5 | 1 | Große Bedienflächen, gute Aufschlüsselung und klare Gangorientierung. Die bereits gefüllten Häkchen an offenbar offenen Artikeln sind jedoch ein gravierendes Zustandsproblem. |

**KI-Muster:** Alle drei verwenden wiederkehrende Titel mit grauer Herkunfts- beziehungsweise Zusatzzeile. Das ist hier funktional vertretbar und jeweils das einzige gezählte Muster.

**Kritik:** Z hat den schwerwiegendsten Bedienfehler aller 24 Entwürfe.

Ein bereits gesetztes Häkchen bedeutet üblicherweise „erledigt“. Wenn damit stattdessen „diesen Artikel jetzt abhaken“ gemeint ist, müssen Nutzer einen Zustand als Aktion interpretieren. Im Supermarkt ist das unnötig fehleranfällig.

Y zeigt dafür etwas, das die anderen Entwürfe unterschätzen: **Die zusammengezählte Zutatenmenge ist ein zentrales Produktversprechen.** Nutzer müssen bei Bedarf nachvollziehen können, wie diese zustande kommt. Genau an dieser Stelle entsteht Vertrauen in die Automatisierung.

X sollte nicht lediglich größere sichtbare Checkboxen erhalten. Entscheidend ist eine ausreichend große tatsächliche Bedienfläche bei gleichzeitig eindeutiger Trennung zwischen Abhaken und Anzeigen der Herkunft.

### Bildschirm 8 – Kochbücher

Hauptaufgabe: Ein bestimmtes Rezept oder Kochbuch schnell wiederfinden, die Sammlung durchsuchen und organisieren.

| Entwurf | A | B | C | D | E | F | Summe | KI | Begründung |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **X** | 10 | 8 | 9 | 9 | 9 | 8 | **89,5** | 0 | Beste Suchfunktion im sichtbaren Aufbau, klare Gesamtbibliothek, kompakte Kochbuchliste und eigene Anlegeaktion. Zahlen sind allerdings etwas dominanter als die eigentlichen Namen. |
| Y | 8 | 8 | 9 | 9 | 8 | 7 | 81,5 | 1 | Ordentliche alphabetische Organisation, hilfreiche Rezeptbeispiele und gut sichtbare Anlegeaktion. Die Buchstaben links sind bei fünf Kochbüchern überflüssig. Suche unnötig hinter einem Textlink verborgen. |
| Z | 8 | 8 | 9 | 8 | 10 | 7 | 84,5 | 0 | Stärkste eigenständige Gestaltung. Aufklappbares Regal mit direktem Rezeptzugriff passt hervorragend zur Marke. Bei vielen Kochbüchern und geöffneten Abschnitten drohen lange, unübersichtliche Listen. |

**KI-Muster:** Y verwendet durchgehend Titel mit grauer Beispielzeile. Das Regal bei Z ist eine eigenständige visuelle Metapher, kein gewöhnliches Schattensystem.

**Kritik:** X gewinnt als Werkzeug. Z gewinnt als Markenentwurf.

Die prominent sichtbare Suche nach **Titel oder Zutat** ist wichtiger als eine besonders hübsche Regalmetapher. Wer irgendwann mehrere hundert Rezepte gespeichert hat, wird nicht jedes Mal durch Kochbücher navigieren wollen.

Y investiert zu viel Platz in die alphabetische Struktur einer kleinen Sammlung. Die Sortierung ist sinnvoll, die zusätzliche Buchstabenspalte nicht.

---

## 2. Platz 1 je Bildschirm und Übernahmen aus den anderen Entwürfen

Die folgenden Übernahmen sind bewusst auf maximal zwei Punkte je Bildschirm begrenzt. Es geht nicht darum, sämtliche guten Ideen gleichzeitig unterzubringen.

| Bildschirm | Platz 1 | Punkte | Übernahme 1 | Übernahme 2 |
|---|---|---:|---|---|
| **1 – Start** | **X** | 89,0 | **Y:** Neben „Jetzt kochen“ einen sekundären Zugang zum normalen Rezept anbieten. | **Z:** Das zuletzt gespeicherte Rezept als Hauptinhalt verwenden, wenn heute nichts geplant ist. |
| **2 – Speichern** | **X** | 83,5 | **Y:** Erkannten Link und verbleibendes Kontingent räumlich unmittelbar zusammenführen. | **Z:** Direkt erklären, wann ein Import verbraucht wird und welche Quelle gegebenenfalls kostenpflichtig ist. |
| **3 – Prüfen** | **Z** | 85,5 | **X:** Explizite Möglichkeit „Ohne Größenangabe übernehmen“. | **Y:** Originalquelle unmittelbar an der Rückfrage erreichbar machen. |
| **4 – Rezept** | **Y** | 89,0 | **X:** Herkunft des Rezepts sichtbar und erreichbar machen. | **Z:** Zubereitung mit konkreten Zutatenmengen direkt in den jeweiligen Schritten darstellen. |
| **5 – Kochmodus** | **X** | 90,5 | **Y:** Handlungsorientierte Erklärung mit erkennbarem Kochziel, etwa „bis der Reis die Flüssigkeit aufgenommen hat“. | **Z:** Geschätzte Garzeit ausdrücklich von einem tatsächlich laufenden Timer unterscheiden. |
| **6 – Wochenplan** | **Y** | 87,0 | **X:** Beim Öffnen eines Tages Portionen, Dauer und direkte Änderungsmöglichkeiten anbieten. | **Z:** Auch an bereits belegten Tagen freie Mahlzeiten gezielt ergänzbar machen, ohne die gesamte Matrix zu übernehmen. |
| **7 – Einkauf** | **X** | 89,0 | **Y:** Abhaken unmittelbar rückgängig machen können. | **Z:** Zusammengezählte Mengen bei Bedarf direkt unter dem Artikel nach Rezepten aufschlüsseln. |
| **8 – Kochbücher** | **X** | 89,5 | **Y:** „Kochbuch anlegen“ eindeutig benennen statt nur „+ Neu“. | **Z:** Auf Wunsch einzelne Kochbücher direkt mit einer kurzen Rezeptvorschau aufklappen. |

**Ergebnis der Blindwahl:** X gewinnt fünf Bildschirme, Y zwei, Z einen. Da die Positionen randomisiert sind, sagt diese Verteilung nichts über die Qualität eines bestimmten Gestalters aus.

Auffällig ist vielmehr, dass der auffälligste Entwurf nicht automatisch der beste ist. Beim Rezept gewinnt die ruhigste Variante, beim Kochmodus die funktional kompromissloseste und bei den Kochbüchern die mit der besten Suche.

---

## 3. Grundstil

### 3.1 Welcher sichtbare Grundstil passt am besten?

**Meine Empfehlung: der redaktionelle Rezeptheft-Stil mit Serifentypografie, dunklem Blau, Papierflächen und gezieltem neongelbem Akzent.**

Allerdings in einer disziplinierteren Kombination aus der ruhigen und der farbkräftigen Variante. Nicht als durchgehend großflächig blauer Entwurf.

Ich erkenne drei visuelle Grundrichtungen, unabhängig von der jeweiligen Position X/Y/Z:

| Grundstil | Sichtbare Beispiele | Stärke | Schwäche | Urteil |
|---|---|---|---|---|
| **Helles Rezeptheft** | 1Z, 3Z, 4Y, 7X, 8Y | Ruhig, lesbar, glaubwürdig, gute Grundlage für lange Inhalte | Kann bei zu wenig Akzent etwas statisch und unauffällig wirken | **Beste Grundlage für den Alltag** |
| **Farbkräftiges Rezeptheft** | 1X, 2Y, 3X, 4Z, 5Y, 6X | Hoher Wiedererkennungswert, klare Blickführung, starke Markenidentität | Große Farbflächen verdrängen Inhalte und können die Hierarchie übertreiben | **Beste Markenidentität und Akzentgestaltung** |
| **Kassenbon/Werkzeug** | 1Y, 2Z, 3Y, 4X, 5X, 6Y, 7Y, 8X | Sehr eigenständig, funktional, prägnant, gute Zahlendarstellung | Teilweise hektisch, eng, technisch und zu stark auf eine einzige Metapher festgelegt | **Bester Ideenlieferant für konkrete Arbeitsabläufe** |

### 3.2 Warum der Kassenbon-Stil trotz mehrerer hervorragender Entwürfe nicht gewinnen sollte

Der Kassenbon-Stil ist mit Sicherheit kein austauschbarer KI-Entwurf. Er besitzt eine erkennbare eigene Haltung. Seine besten Lösungen sind ausgesprochen gut.

Trotzdem würde ich ihn nicht als übergeordneten App-Stil wählen.

**Erstens: Die Metapher passt nur zu einem Teil des Produkts.**

Beim Einkauf ist der Kassenbon naheliegend. Bei der Zutatenliste ist er noch nachvollziehbar. Bei einem persönlichen Kochbuch, einem Familienrezept oder einem ruhigen Kochmodus wird die Assoziation schwächer.

Die App heißt Rezeptheft, nicht Einkaufsbon.

**Zweitens: Er ist typografisch häufig zu unruhig.**

Fette Groteskschrift, Monospace, Versalien, rote Flächen, schwarze Flächen, Rahmen, gestrichelte Linien, Papierabriss und farbige Quadrate treten teilweise gleichzeitig auf.

Das ist individuell, aber nicht automatisch hochwertig. Eigenständigkeit und visuelle Disziplin sind unterschiedliche Kriterien.

**Drittens: Die Gestaltung ist stellenweise zu eng mit der Menge des vorhandenen Platzes kalkuliert.**

Besonders 2Z, 3Y und 7Y enthalten viele kleine Informationseinheiten, die bereits auf Deutsch knapp sitzen. Bei längeren Übersetzungen und größeren Systemschriftgrößen entsteht unnötiger Anpassungsbedarf.

**Viertens: Die roten Hauptaktionen konkurrieren mit Fehler- und Warnzuständen.**

Das ist keine verbotene Gestaltung. Aber wenn Kochen, Speichern, Hinzufügen, Rückfragen und Fehler alle kräftig rot hervorgehoben werden, verliert Rot einen Teil seiner semantischen Eindeutigkeit.

### 3.3 Warum das Rezeptheft besser zur Produktidee passt

Der redaktionelle Stil besitzt etwas, das bei Rezept-Apps wertvoll ist: **Er vermittelt den Eindruck einer persönlichen Sammlung und nicht nur den eines Importwerkzeugs.**

Die Kombination aus klassischer Überschriftenschrift und moderner funktionaler Bedienung ermöglicht eine eigene Identität, ohne zwingend auf Rezeptfotos angewiesen zu sein.

Das ist für dieses Produkt besonders interessant:

- Instagram- und TikTok-Importe liefern nicht zwangsläufig einheitlich hochwertige Bilder.
- Fotografierte Kochbuchseiten passen optisch kaum zu professionellen Rezeptfotos.
- Selbst geschriebene Rezepte besitzen häufig überhaupt kein Bild.
- Eine typografisch funktionierende Sammlung bleibt auch bei fehlenden Bildern vollständig benutzbar.

**Meine Einschätzung:** Die App kann sich damit glaubwürdig von einer fotokachelbasierten Konkurrenz absetzen, ohne absichtlich ungewöhnliche Bedienabläufe erfinden zu müssen.

Das ist eine gestalterische und produktstrategische Einschätzung, kein nachgewiesener Wettbewerbsvorteil.

### 3.4 Darf beziehungsweise soll man mischen?

**Ja, unbedingt funktional mischen. Nein, nicht die drei vollständigen visuellen Systeme vermischen.**

Die beste Lösung ist nicht, acht unveränderte Siegerbilder hintereinanderzuschalten. Das ergäbe eine App, die zwischen mehreren Markenidentitäten springt.

Insbesondere wären wechselnde Navigationsleisten, wechselnde Positionen der Hinzufügen-Aktion und wechselnde Farbbedeutungen inakzeptabel.

Ich würde folgendes gemeinsames System festlegen:

| Gestaltungselement | Verbindliche Empfehlung |
|---|---|
| **Grundfläche** | Weiß beziehungsweise sehr helles, leicht kühles Papier. Keine großflächigen dekorativen Hintergrundeffekte. |
| **Überschriften** | Charaktervolle, gut lesbare Serifenschrift für Seitentitel, Rezeptnamen und ausgewählte Abschnittstitel. |
| **Bedientexte** | Robuste, gut lesbare serifenlose Schrift für Zutaten, Mengen, Aktionen, Navigation und längere Anweisungen. |
| **Zahlen** | Gut unterscheidbare Ziffern, möglichst mit geeigneten Tabellenziffern bei Mengenlisten. Keine flächendeckende Monospace-Inszenierung. |
| **Primärfarbe** | Das sichtbare kräftige Blau als wiederkehrende Markenfarbe. |
| **Dunkelblau** | Haupttext, Linien und ausgewählte besonders wichtige Aktionen. |
| **Neongelb** | Gezielte Hervorhebung der aktuellen beziehungsweise wichtigsten Handlung. Nicht als beliebige Dekoration. |
| **Rot** | Vorwiegend für tatsächliche Probleme, kritische Rückfragen und destruktive Aktionen. |
| **Listen** | Breite, weitgehend flache Zeilen mit zurückhaltenden Trennlinien statt einzelner Schattenkarten. |
| **Navigation** | Einheitliche Reihenfolge und Position auf allen Hauptbildschirmen. „+ Rezept“ klar als Aktion, nicht als gewöhnlicher ausgewählter Tab. |
| **Markendetail** | Das gelbe Lesezeichen beziehungsweise Fähnchen als wiederkehrendes, sparsam verwendetes Erkennungsmerkmal. |
| **Kassenbon-Elemente** | Funktionale Mengenspalten, Aufschlüsselungen und klare Listenlogik übernehmen. Papierabriss, Stempel und gestrichelte Dekoration nicht als allgemeine Designsprache übernehmen. |

### 3.5 Wie die acht Sieger in diesem System aussehen sollten

| Bildschirm | Aufbau übernehmen von | Visuelle Umsetzung |
|---|---|---|
| Start | 1X | Kräftiges Rezeptheft mit blauem Tagesbereich und gelber Hauptaktion. |
| Speichern | 2X | Helles Rezeptheft, deutlich hervorgehobener erkannter Link und direkt zugehörige Kontingentinformation. |
| Prüfen | 3Z | Helles Rezeptheft mit lokaler, zurückhaltender Problemkennzeichnung. |
| Rezept | 4Y | Ruhige, typografische Rezeptseite mit klaren Mengen und festen Hauptaktionen. |
| Kochmodus | 5X | Funktionaler Aufbau von X, aber in der gemeinsamen Rezeptheft-Typografie und Farbwelt. Große Navigation und Timer beibehalten. |
| Wochenplan | 6Y | Vertikale Wochenliste mit redaktionellen Tagesüberschriften statt Kassenbon-Optik. |
| Einkaufsliste | 7X | Helle, großzügige Arbeitsliste mit aufklappbarer Herkunft und Rückgängig-Funktion. |
| Kochbücher | 8X | Such- und Listenaufbau von X, kombiniert mit der Bücherregal-Anmutung von 8Z. |

### 3.6 Strenge Bewertung des KI-Muster-Limits

Die vorgelegten Entwürfe bestehen die formale Vorgabe nach meiner bildbasierten Zählung. Ich erkenne bei keinem Entwurf zweifelsfrei mehr als eines der genannten Muster.

**Das bedeutet nicht, dass alle Entwürfe gestalterisch gleich gut sind.**

Ein Design kann ohne Verläufe, Emoji und Schattenkarten trotzdem nach einem vorgefertigten Baukasten aussehen. Gerade die permanente Wiederholung derselben Bonkante oder desselben großen blauen Kopfbereichs könnte im weiteren Ausbau zu einer neuen Schablone werden.

Die richtige Konsequenz ist daher:

- wiedererkennbare Typografie statt wiederkehrender Dekoration,
- gemeinsame Bedienlogik statt identischer Seitenaufteilung,
- ein prägnantes Markendetail statt mehrerer konkurrierender Stilmittel,
- unterschiedliche Informationsarchitektur entsprechend der jeweiligen Aufgabe.

### 3.7 Abschließendes Urteil

**Ich würde die Designrichtung freigeben, aber keinen der drei Grundstile unverändert als vollständige App übernehmen.**

Die stärkste Kombination ist:

- **Markenidentität:** 1X
- **Typografische Grundlage:** 4Y
- **Informationsarchitektur:** 6Y
- **Funktionales Qualitätsniveau:** 5X
- **Eigenständiges Sammlungsgefühl:** 8Z
- **Alltagstauglichkeit im Supermarkt:** 7X

Der wesentliche Unterschied zur Konkurrenz sollte nicht einfach darin bestehen, dass Rezeptheft blaugelb statt schwarz ist und Serifenschriften statt Fotokacheln verwendet.

**Rezeptheft sollte sich wie ein persönliches Kochbuch anfühlen, aber wie ein hervorragend durchdachtes Werkzeug bedienen lassen.** Genau das ist mit den besten Bestandteilen dieser Runde erreichbar.
