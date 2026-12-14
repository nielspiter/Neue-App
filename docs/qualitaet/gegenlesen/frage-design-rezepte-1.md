# Gegenlesen: frage-design-rezepte-1

Stand: 2026-12-14 18:09 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-8.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-stile.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-2.jpg · geschätzte Kosten: 0.76 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Design-Prüfung „Rezeptheft – Rezepte & Wochenplan“

**Blindprüfung, Runde 1**

**Kennzeichnung der Aussagequalität:**

- **[Sicher]** Direkt in den vorgelegten Bildern erkennbar oder rechnerisch überprüfbar.
- **[Gedächtnis]** Erfahrungswissen über iOS, Bedienbarkeit und Produktgestaltung; hier nicht anhand aktueller externer Quellen überprüft.
- **[Einschätzung]** Mein Designurteil, einschließlich aller Bewertungen, Rangfolgen und vermuteten Nutzerreaktionen. Keine Ergebnisse eines Nutzertests.

**Wichtige Einschränkung:** Bewertet wird gegenüber der vorgelegten Nachzeichnung M, nicht gegenüber der aktuell veröffentlichten Original-App von ReciMe. Ob ein Entwurf tatsächlich keiner anderen Konkurrenz ähnelt, lässt sich mit diesen Bildern allein nicht abschließend feststellen.

# 1. Bewertung der Bildschirme und Varianten

## Bewertungsmaßstab

| Kriterium | Gewicht | Was ich besonders streng bewerte |
|---|---:|---|
| A – Hauptaufgabe | 25 % | Erkennbarkeit der nächsten Aktion, notwendige Interaktionen, Umwege |
| B – Lesbarkeit | 20 % | Entfernung, Schriftgröße, Kontrast, visuelle Unruhe, Bedienung in Küche und Supermarkt |
| C – Vertrauen | 15 % | Verständlichkeit, ehrlicher Umgang mit Unsicherheit, Mengen, Limits und Kosten |
| D – Vertrauter Ablauf | 10 % | Bekannte Bedienlogik ohne unnötiges Umlernen |
| E – Eigenständigkeit | 20 % | Eigenes Gestaltungskonzept statt Konkurrenzkopie oder austauschbarer Vorlage |
| F – Robustheit | 10 % | Lange Übersetzungen, größere Schrift, kleine Displays, variable Datenmengen |

**Berechnung [Sicher]:**

`Summe = A × 0,25 + B × 0,20 + C × 0,15 + D × 0,10 + E × 0,20 + F × 0,10`

Die Sperrregeln aus Aufgabe 2 sind direkt in die acht Bewertungstabellen integriert. Eine hohe Punktzahl hebt eine Sperre nicht auf.

### Leseschlüssel für die Tabellen

- **Abstand sichtbar:** F = Farbwelt, T = Schrift, K = Formen, S = Symbole, O = Startanordnung, W = Wortwahl.
- **Aufbau:** a–f entsprechend dem Auftrag.
- **KI-Muster:** U = wiederkehrender Titel mit grauem Untertitel; G = weitgehend gleichförmige Abstände; 0 = keines der verbotenen Muster hinreichend deutlich erkennbar.
- **Fettdruck:** höchstbewertete Variante, die sämtliche Sperrregeln besteht.

Ich werte bewusst streng: Die gemeinsame Schrift und Farbwelt liefern **keinen automatischen Abstandspunkt**. Ein eckiger statt runder Rahmen um dasselbe Symbol ist eine andere Form, aber nicht zugleich ein anderes Symbol.

---

## Bildschirm 1 – Start

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 3 | 2 | 4 | 4 | 4 | 2 | 3,15 | 3/6 KOW | 3/6 abe | 1 U | Nein |
| B | 3 | 5 | 4 | 3 | 4 | 4 | 3,85 | 4/6 KSOW | 4/6 abde | 0 | Ja |
| **C** | **4** | **3** | **4** | **4** | **5** | **3** | **3,90** | **4/6 KSOW** | **5/6 abcde** | **0** | **Ja** |
| D | 2 | 4 | 2 | 2 | 4 | 4 | 3,00 | 4/6 KSOW | 5/6 abcde | 0 | Ja |

**Beurteilung [Einschätzung]:**

- **A:** Die seitlichen Register sind eine interessante Idee, aber gedrehte Beschriftungen sind keine gute Hauptnavigation für eine Zielgruppe bis 65 Jahre. Die Sammlung wirkt wie eine Verwaltungsoberfläche.
- **B:** Beste Lesbarkeit. Das Abendessen ist hervorragend priorisiert. Allerdings wird aus einer Rezeptverwaltung beinahe eine App für das nächste Abendessen. Gespeicherte Rezepte verschwinden vollständig aus dem sichtbaren Einstieg.
- **C:** Bester Ausdruck des gesamten Produktversprechens: Woche planen, heute kochen, gemeinsam einkaufen, zuletzt gespeicherte Rezepte wiederfinden. Die Verbindung aus Kalenderstreifen und Rezeptbon ist eigenständig.
- **D:** Die Zahl 14 ist überdimensioniert und priorisiert eine abgeleitete Aufgabe. „Fehlen noch“ behauptet zudem, dass die Zutaten nicht vorhanden sind. Das weiß die App ohne verlässliche Vorratsdaten nicht.

**Kritischer gemeinsamer Fehler:** Alle vier eigenen Varianten verzichten auf die sichtbare Rezeptsuche von M. Wer 150 Rezepte gespeichert hat und sein Risotto wiederfinden will, hat auf keiner der vier Startseiten einen offensichtlichen direkten Einstieg dafür.

Das ist keine gelungene Differenzierung, sondern ein Funktionsrückschritt.

---

## Bildschirm 2 – Rezept speichern / Plus-Blatt

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 3 | 4 | 3 | 4 | 3 | 4 | 3,40 | 4/6 KSOW | 3/6 abe | 0 | Ja |
| **B** | **5** | **4** | **4** | **5** | **4** | **3** | **4,25** | **4/6 KSOW** | **5/6 abcde** | **1 U** | **Ja** |
| C | 3 | 3 | 3 | 3 | 4 | 2 | 3,10 | 4/6 KSOW | 4/6 abde | 0 | Ja |
| D | 4 | 3 | 3 | 4 | 4 | 2 | 3,45 | 3/6 KOW | 4/6 abde | 0 | Nein |

**Beurteilung [Einschätzung]:**

- **A:** Gute Anleitung für Erstnutzer, schlechte Dauerlösung. Stammnutzer müssen jedes Mal an drei erklärenden Schritten vorbei.
- **B:** Klarer Sieger. Ein vorhandener Link wird zum primären Arbeitsgegenstand, nicht zu einer von fünf gleichwertigen Möglichkeiten. Kostenpflichtige Funktionen und verbleibende Importe werden sichtbar gemacht.
- **C:** Unnötige Quellenwahl. Wer einen Link kopiert hat, sollte nicht zusätzlich angeben müssen, ob er von Instagram, TikTok oder einer Webseite stammt. Die acht Auswahlflächen erzeugen außerdem Übersetzungsprobleme.
- **D:** Inhaltlich grundsätzlich sinnvoll gruppiert, aber „Fotografieren“ ist keine ehrliche Bezeichnung für das Auswählen eines vorhandenen Bildschirmfotos. Die beiden großen Felder verbrauchen viel Breite.

**Wichtiger Produktvorbehalt bei B:**

[Gedächtnis] iOS kann beim Zugriff auf die Zwischenablage anderer Apps eine Systemabfrage auslösen. Eine ungefragte Linkerkennung darf deshalb nicht als reibungslos garantiert eingeplant werden. Ein ausdrücklich ausgelöstes Einfügen beziehungsweise eine passende Systemintegration ist vorzuziehen.

Außerdem ist „PLUS“ nur dann ausreichend verständlich, wenn vorher klar ist, dass damit ein kostenpflichtiges Abo gemeint ist.

---

## Bildschirm 3 – Rezept nach dem Import prüfen

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| **A** | **4** | **4** | **4** | **5** | **5** | **3** | **4,20** | **4/6 KSOW** | **4/6 abde** | **0** | **Ja** |
| B | 3 | 4 | 3 | 4 | 4 | 4 | 3,60 | 3/6 KOW | 4/6 abde | 0 | Nein |
| C | 4 | 3 | 5 | 4 | 5 | 2 | 3,95 | 3/6 KOW | 4/6 abde | 0 | Nein |
| D | 4 | 5 | 2 | 3 | 5 | 4 | 4,00 | 3/6 KOW | 4/6 abde | 0 | Nein |

**Beurteilung [Einschätzung]:**

- **A:** Beste Kombination aus Kontrolle, Übersicht, Speichern und anschließendem Wiederfinden im Kochbuch. Die hervorgehobene Ausnahme steht vor den unauffälligen Zutaten. Das ist die richtige Hierarchie.
- **B:** Die linierte Karteikarte ist gestalterisch sympathisch. Der Prüfbedarf geht aber am Ende der Liste unter. „Einsortieren“ sagt nicht zuverlässig, ob das Rezept bereits dauerhaft gespeichert wird.
- **C:** Inhaltlich die vertrauenswürdigste Variante. Der Vergleich zwischen Original und erkanntem Ergebnis ist besonders bei Übersetzungen wertvoll. Zwei dauerhafte Textspalten sind auf einem kleinen iPhone jedoch zu eng.
- **D:** Gute Ausnahmebehandlung, aber problematische Produktlogik. Woher kommen die vorgeschlagenen **100 g Feta**? Im sichtbaren Original steht keine Menge.

**Hier widerspreche ich dem Vorschlag grundsätzlich:**

„Etwas Feta nach Geschmack“ ist nicht zwangsläufig ein Erkennungsfehler. Es kann eine vollständig und korrekt gelesene Rezeptangabe sein.

Die App muss unterscheiden zwischen:

1. Text nicht zuverlässig erkannt.
2. Menge im Original nicht angegeben.
3. Menge nicht sinnvoll zusammenzählbar.

Das sind drei unterschiedliche Zustände mit unterschiedlichen Konsequenzen. Die jetzigen Entwürfe vermischen sie teilweise.

---

## Bildschirm 4 – Rezept-Ansicht

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 3 | 2 | 4 | 3 | 4 | 1 | 2,95 | 3/6 KOW | 5/6 abdef | 0 | Nein |
| B | 4 | 4 | 3 | 3 | 4 | 4 | 3,75 | 4/6 KSOW | 4/6 abef | 0 | Ja |
| **C** | **5** | **4** | **4** | **5** | **5** | **3** | **4,45** | **4/6 KSOW** | **5/6 abdef** | **0** | **Ja** |
| D | 3 | 3 | 3 | 4 | 3 | 3 | 3,10 | 2/6 KW | 2/6 de | 0 | Nein |

**Beurteilung [Einschätzung]:**

- **A:** Auf einem Tablet könnte diese Gegenüberstellung hervorragend funktionieren. Auf dem iPhone ist sie das falsche Layout. Schon der kurze deutsche Beispieltext ist eng gesetzt.
- **B:** Ein interessantes, tatsächlich nützliches Konzept: Mengen unmittelbar beim jeweiligen Arbeitsschritt. Allerdings fehlt die vollständige Zutatenübersicht für die Vorbereitung und den Einkauf.
- **C:** Die beste Arbeitsoberfläche. Portionen sind prominent veränderbar, Zutaten gut erfassbar, Zubereitung auffindbar, Planen und Kochen direkt erreichbar. Das Foto beansprucht nicht den halben Bildschirm.
- **D:** Das schräge Titelband sieht nach einer eigenständigen Gestaltungsidee aus, verändert aber wenig an der eigentlichen Struktur von M. Zu viel Fläche für das Bild, zu wenig für die Arbeit mit dem Rezept.

**Positiv bei C:** Die Entwürfe verzichten auf die prominent dargestellten Nährwerte von M. Solange Nährwerte aus importierten Rezepten nicht zuverlässig bestimmt werden können, ist das aus Vertrauenssicht die richtige Entscheidung.

**Negativ bei C:** „g/ml“ als Gegenstück zu „US“ ist keine wirklich saubere Benennung zweier Einheitensysteme. Gramm sind außerdem nicht ohne weitere Informationen in Milliliter umrechenbar.

---

## Bildschirm 5 – Kochmodus

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 5 | 5 | 5 | 5 | 4 | 3 | 4,60 | 3/6 KSW | 3/6 cde | 0 | Nein |
| **B** | **5** | **5** | **4** | **4** | **4** | **4** | **4,45** | **4/6 FKOW** | **3/6 cde** | **0** | **Ja** |
| C | 4 | 4 | 4 | 4 | 4 | 3 | 3,90 | 4/6 KSOW | 4/6 bcde | 0 | Ja |
| D | 3 | 3 | 4 | 3 | 4 | 3 | 3,35 | 3/6 KSO | 5/6 abcde | 0 | Nein |

**Beurteilung [Einschätzung]:**

- **A:** Funktional mein Favorit. Große Anweisung, konkrete Zutatenmenge, Vorschau auf den nächsten Schritt und sichtbare Information zum eingeschalteten Bildschirm. Die obere Grundanordnung bleibt allerdings sehr nahe an M.
- **B:** Beste Fernwirkung und beste Bedienflächen. Der Bildschirm macht eine einzige Sache. Die großen unteren Flächen sind für nasse Hände erheblich geeigneter als kleine runde Pfeiltasten.
- **C:** Die Zutaten-Checkliste konkurriert in einem Modus, der eigentlich den aktuellen Schritt hervorheben soll, mit der Hauptinformation. „Zutaten bereit“ gehört eher vor den Kochbeginn.
- **D:** Die Gesamtliste hilft bei der Orientierung, schwächt aber die Lesbarkeit des aktuellen Schritts. Außerdem ist keine eindeutige große Weiter-Aktion vorhanden.

**Wichtig:** Dass A trotz der höchsten Punktzahl durchfällt, ist kein Rechenfehler. Es ist eine Konsequenz der vorgegebenen Sperrregeln.

Bei B fehlt allerdings eine sichtbare Möglichkeit, den Kochmodus zu verlassen. Das ist ein echter Entwurfsmangel, nicht bloß eine gestalterische Kleinigkeit.

---

## Bildschirm 6 – Wochenplan

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 2 | 1 | 3 | 2 | 4 | 1 | 2,25 | 3/6 KOW | 5/6 abcde | 0 | Nein |
| B | 5 | 4 | 4 | 5 | 4 | 3 | 4,25 | 3/6 KOW | 3/6 bde | 0 | Nein |
| **C** | **4** | **4** | **4** | **4** | **4** | **4** | **4,00** | **4/6 KSOW** | **4/6 bcde** | **1 U** | **Ja** |
| D | 3 | 5 | 3 | 3 | 3 | 4 | 3,50 | 3/6 KOW | 3/6 bde | 0 | Nein |

**Beurteilung [Einschätzung]:**

- **A:** Schlechtester Entwurf dieser Prüfung. Das Raster funktioniert nur mit winzigen Darstellungen, deren Bedeutung erraten werden muss. Drei Mahlzeiten mal sieben Tage sind auf dieser Breite schlicht zu viel.
- **B:** Inhaltlich der beste Wochenplan. Sieben Tage sichtbar, freie Tage erkennbar, mehrere Mahlzeiten möglich, Einkaufsliste direkt gekoppelt. Die Symbolsprache bleibt für die strenge Abstandssperre jedoch zu unverändert.
- **C:** Die vertikale Zeitachse erzeugt eine eigenständige und gut verständliche Darstellung. Dafür fehlen eine klare Wochennavigation und die Verbindung zum Einkauf.
- **D:** Sehr lesbar, aber zu stark reduziert. Ohne Datum ist „MI + frei“ beim Planen mehrerer Wochen mehrdeutig. „Abendessen“ wirkt enger als das eigentliche Produkt.

**Mein Einwand:** Bei einer Wochenplan-App sollte die aktuelle Woche als verlässlicher Zeitraum erkennbar bleiben. „Die nächsten Tage“ ist eine brauchbare zusätzliche Ansicht, aber kein vollständiger Ersatz für einen Wochenplan.

---

## Bildschirm 7 – Einkaufsliste

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 5 | 4 | 5 | 5 | 4 | 4 | 4,50 | 4/6 KSOW | 2/6 de | 1 U | Nein |
| B | 3 | 4 | 4 | 5 | 2 | 4 | 3,45 | 3/6 KSW | 3/6 bde | 0 | Nein |
| C | 4 | 3 | 3 | 3 | 4 | 3 | 3,45 | 4/6 KSOW | 4/6 abde | 0 | Ja |
| **D** | **3** | **5** | **4** | **3** | **5** | **4** | **4,05** | **4/6 KSOW** | **4/6 abde** | **0** | **Ja** |

**Beurteilung [Einschätzung]:**

- **A:** Funktional mit Abstand am besten. Die Zusammenzählung gleicher Zutaten ist sichtbar und nachvollziehbar. Auch der Hinweis auf unbestimmte Fetamengen ist wertvoll. Die Grundstruktur aus Umschalter, Warengruppen und abhakbaren Zeilen bleibt M aber zu ähnlich.
- **B:** Nach Rezept gruppiert ist eine sinnvolle Zusatzansicht. Als Standardansicht verschenkt sie den wichtigsten Produktvorteil: die zusammengezählten Zutaten.
- **C:** Auf den ersten Blick schnell. Bei 35 Einträgen entsteht jedoch ein unruhiges Wortfeld mit wechselnden Positionen, Zeilenumbrüchen und unterschiedlich großen Trefferflächen.
- **D:** Sehr gute Lesbarkeit, klare Bedienung und ein ungewöhnliches Konzept. Die erzwungene Reihenfolge ist allerdings für einen realen Supermarkt problematisch.

**Größter Widerspruch zwischen Bewertungsregel und Produktnutzen:** A ist die bessere Einkaufsliste. D besteht die formalen Sperren.

Ich würde D in dieser Form **nicht als alleinige Einkaufsliste veröffentlichen**. Kunden gehen nicht in der Reihenfolge durch den Supermarkt, die eine App für sie voraussetzt. Sie überspringen Artikel, wechseln Gänge, suchen Alternativen und stellen Produkte zurück.

Die Einzelansicht von D ist ein sinnvoller Einkaufsmodus, aber keine vollständige Listenverwaltung.

---

## Bildschirm 8 – Kochbücher / Sammlungen

| Variante | A | B | C | D | E | F | Summe | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|---|
| A | 3 | 4 | 4 | 3 | 3 | 4 | 3,45 | 2/6 KO | 4/6 abde | 1 G | Nein |
| B | 3 | 4 | 4 | 3 | 3 | 2 | 3,25 | 3/6 KOW | 5/6 abdef | 1 U | Nein |
| **C** | **5** | **4** | **5** | **5** | **4** | **4** | **4,50** | **4/6 KSOW** | **4/6 abde** | **1 U** | **Ja** |
| D | 2 | 2 | 4 | 2 | 5 | 1 | 2,80 | 4/6 KSOW | 4/6 abde | 0 | Ja |

**Beurteilung [Einschätzung]:**

- **A:** Sehr einfach und ordentlich, aber kaum mehr als eine Tabelle. Suche, Gesamtbestand und Anlegen einer Sammlung fehlen als deutlich sichtbare Funktionen.
- **B:** Die kompakte Rezeptliste ist gut. Horizontale Register sind für eine unbegrenzte Anzahl an Sammlungen mit langen eigenen Namen keine robuste Lösung.
- **C:** Suche, Gesamtbestand, Sammlungsgrößen, zuletzt enthaltene Rezepte und Anlegen einer Sammlung sind klar erreichbar. Der Hinweis auf Mehrfachzuordnung erklärt ein wichtiges Produktverhalten.
- **D:** Die beste rein grafische Idee, aber die schlechteste Skalierung. Sechs Buchrücken sehen originell aus. Bei 30 Kochbüchern, langen Titeln und größerer Schrift wird daraus ein Bedienproblem.

**D ist ein gutes Beispiel dafür, warum Eigenständigkeit allein kein gutes Produkt ergibt.**

---

# 2. Sperrregeln je Variante

## 2.1 Gesamtergebnis

Die Einzelwerte stehen in den acht Tabellen. Hier die zusammengefasste Entscheidung.

| Bildschirm | A | B | C | D | Zugelassene Varianten |
|---|---|---|---|---|---|
| 1 Start | ❌ Sichtbar | ✅ | ✅ | ✅ | B, C, D |
| 2 Speichern | ✅ | ✅ | ✅ | ❌ Sichtbar | A, B, C |
| 3 Prüfen | ✅ | ❌ Sichtbar | ❌ Sichtbar | ❌ Sichtbar | A |
| 4 Rezept | ❌ Sichtbar | ✅ | ✅ | ❌ Beide | B, C |
| 5 Kochmodus | ❌ Sichtbar | ✅ | ✅ | ❌ Sichtbar | B, C |
| 6 Wochenplan | ❌ Sichtbar | ❌ Sichtbar | ✅ | ❌ Sichtbar | C |
| 7 Einkauf | ❌ Aufbau | ❌ Sichtbar | ✅ | ✅ | C, D |
| 8 Kochbücher | ❌ Sichtbar | ❌ Sichtbar | ✅ | ✅ | C, D |

**Ergebnis [Sicher, auf Grundlage meiner Bewertungen]: 16 von 32 Varianten bestehen sämtliche Sperren.**

## 2.2 Abstand sichtbar – Begründung der strengen Auslegung

Alle acht Vergleichsbilder haben ein grundsätzliches Problem: M und die eigenen Varianten wurden bewusst in derselben gestalterischen Grundsprache gezeichnet.

Damit entfallen praktisch zwei der sechs möglichen Abstandspunkte von vornherein.

| Merkmal | Befund |
|---|---|
| Farbwelt | Fast überall identisch: Hellgrau, Schwarz, Weiß und Rot. Deutliche Ausnahme: Kochmodus B. |
| Schrift | Gleiche oder visuell sehr ähnliche Schriftkombination in fast allen Entwürfen. |
| Formen | Häufig ausreichender Abstand durch Bons, Register, Tabellen, Zeitachsen und andere Bedienelemente. |
| Symbole | Schwachpunkt. Viele identische Navigationssymbole; teilweise nur andere Umrandung. |
| Startanordnung | Häufig deutlich verändert, besonders bei Start und Rezeptprüfung. |
| Wortwahl | Teilweise eigenständig und aufgabenbezogener, teilweise nur austauschbare Synonyme. |

**Meine Konsequenz:** Eine Variante muss fast immer bei allen vier verbleibenden Merkmalen Unterschiede aufweisen.

Für den Symbolpunkt genügt bei mir auch eine konsequent andere Bedienrepräsentation, etwa eine textbasierte Auswahl statt einer Reihe von Piktogrammen. Das bloße Entfernen einer einzelnen Lupe oder das Ändern eines runden Plus-Knopfes in einen eckigen genügt nicht.

Die vier Punkte sind bei mehreren Varianten deshalb Grenzfälle. Ein belastbarer Abstand wäre **5/6 statt knapp 4/6**.

## 2.3 Abstand Aufbau – die kritischen Fälle

| Variante | Warum bestanden oder durchgefallen? |
|---|---|
| 3A | Prüfhinweis als Hauptelement, neue Reihenfolge, sichtbare Kochbuchzuordnung und neue Hauptaktion. |
| 4D | Großes Foto, Titel, Zutatenliste, Kochen unten: weitgehend dieselbe Grundarchitektur wie M. Ein schräges Band reicht nicht. |
| 5A | Andere Fortschrittsdarstellung, andere Navigation und zusätzliche Vorschau; die visuelle Einstiegslogik bleibt trotzdem sehr ähnlich. |
| 6B | Genügend strukturelle Änderungen durch Datumsspalte, Planungselemente und Einkaufskopplung; der sichtbare Gesamtstil bleibt zu ähnlich. |
| 7A | Gleiche Grundarchitektur wie M: Umschalter, Warengruppen, abhakbare Liste. Die fachlich bessere Zusammenzählung allein ist keine neue Bildschirmarchitektur. |
| 8C | Wechsel vom Sammlungsraster zu einer Bestandsübersicht mit hervorgehobener Gesamtsammlung, strukturierten Zeilen und neuen Bedienelementen. |

## 2.4 KI-Look

**Keine der 32 Varianten überschreitet nach den sichtbaren Einzelbildern eindeutig die Grenze von einem verbotenen Muster.**

Das ist grundsätzlich positiv. Es bedeutet allerdings nicht, dass die App bereits gestalterisch hochwertig ist.

### Kontrolle der verbotenen Muster

| Muster | Befund |
|---|---|
| Gleich runde Karten mit weichem Schatten | In den Varianten A–D praktisch nicht vorhanden. |
| 2×2-Kacheln mit Zahl und grauem Untertitel | Nicht vorhanden. |
| Symbol im farbigen Kreis vor jeder Zeile | Bei M im Plus-Blatt deutlich, bei den eigenen Entwürfen vermieden. |
| „Guten Morgen, …“-Kopf | Nicht vorhanden. |
| Fortschrittsring als Hauptelement | Nicht vorhanden. |
| Verläufe / Glas | Nicht vorhanden. |
| Emoji | Nicht vorhanden. |
| Funkel- und KI-Symbole | Nicht vorhanden. |
| Nur Systemschrift | Visuell nicht naheliegend; konkrete verwendete Schriftdateien anhand des Bildes nicht sicher bestimmbar. |
| Überall Titel und grauer Untertitel | Insbesondere 1A, 2B, 6C, 7A, 8B und 8C teilweise deutlich. |
| Gleiche Abstände überall | Am ehesten 8A; bei normalen Listen nicht automatisch ein Fehler. |
| Zentrierte Leerzustände | Nicht prüfbar, da keine entsprechenden Zustände vorliegen. |
| Creme mit Grün/Rost | Nicht vorhanden. |
| Jede Seite nach derselben Schablone | Noch nicht eindeutig, aber bei einer bestimmten Kombination von Varianten besteht dieses Risiko. |

### Mein Widerspruch zur Sperrregel

Die Liste erkennt den üblichen freundlichen, pastellfarbenen KI-Standard relativ gut. Sie erkennt aber **eine andere Form von generischem Design nicht ausreichend**:

- überall Monospace-Überschriften,
- überall gestrichelte Linien,
- überall kleine Versalien,
- überall schwarze Rahmen,
- überall rote Rechtecke,
- überall abgerissene Papierkanten.

Auch daraus kann ein ausgesprochen generisches Designsystem entstehen.

Ein vermeintlich besonders eigenständiger Brutalismus- oder Kassenbon-Stil ist nicht automatisch hochwertiger als eine gewöhnliche Kartenoberfläche.

---

# 3. Platz 1 je Bildschirm und konkrete Verbesserungen

## 3.1 Verbindliche Sieger nach den vorgegebenen Regeln

| Bildschirm | Platz 1 | Punkte | Wichtigster Grund |
|---|---|---:|---|
| 1 Start | **C** | 3,90 | Verbindet alle Kernfunktionen zu einem eigenen Produktbild. |
| 2 Speichern | **B** | 4,25 | Vorhandener Link wird zur direkten Hauptaktion. |
| 3 Prüfen | **A** | 4,20 | Unsicherheit, vollständige Kontrolle und Speichern sinnvoll kombiniert. |
| 4 Rezept | **C** | 4,45 | Beste Arbeitsoberfläche für Mengen, Zutaten und Kochbeginn. |
| 5 Kochmodus | **B** | 4,45 | Beste Fernwirkung und große Bedienflächen. |
| 6 Wochenplan | **C** | 4,00 | Unverwechselbare und verständliche Zeitachse. |
| 7 Einkauf | **D** | 4,05 | Eigenständiger, ausgesprochen gut lesbarer Einkaufsmodus. |
| 8 Kochbücher | **C** | 4,50 | Funktional vollständig und gut skalierbar. |

**Siegerfolge: C – B – A – C – B – C – D – C**

Ungewichteter Durchschnitt der acht Bildschirme: **4,23 von 5 Punkten.**

## 3.2 Verbesserungen je Sieger

### 1. Start – C

1. **Rezeptsuche ergänzen.** Das Kontosymbol oben rechts durch eine sichtbare Suche ersetzen. Bei einer App ohne Konto ist eine Personen-Silhouette ohnehin missverständlich.
2. **Informationsdichte reduzieren.** In der Einkaufsvorschau zwei statt drei Beispielzutaten zeigen und den gewonnenen Platz für größere Schrift und großzügigere Zeilen verwenden.
3. **Importlimit aus dem normalen Startbildschirm entfernen.** „3 von 5 Importen frei“ gehört primär in den Speichervorgang. Die Startseite soll zum Kochen motivieren, nicht dauerhaft an ein Limit erinnern.

### 2. Speichern – B

1. **Zwei explizite Zustände gestalten:** „Link einfügen“ ohne vorhandenen Link und „Rezept importieren“ bei einem bewusst übergebenen Link.
2. **Kosten verständlich machen:** „Mit Plus-Abo“ statt eines isolierten „PLUS“-Abzeichens; „3 kostenlose Importe übrig“ statt des mehrdeutigen „3 von 5 frei“.
3. **Den direkten Teilen-Ablauf priorisieren.** [Gedächtnis] Wenn technisch umgesetzt, sollte die Übergabe über das iOS-Teilen-Menü ohne vorheriges Öffnen der App funktionieren. Das gezeigte Plus-Blatt ist dann der zweite, nicht der einzige Importweg.

### 3. Prüfen – A

1. **„10/11 sicher“ ersetzen.** Besser: „1 Angabe prüfen“. Eine Erkennungssicherheit ist keine Garantie für inhaltliche Richtigkeit.
2. **Originalvergleich aus C übernehmen**, aber aufklappbar direkt an der betroffenen Zutat statt dauerhaft zweispaltig.
3. **Zubereitung überprüfbar machen.** Eine aufklappbare Zeile „5 Zubereitungsschritte ansehen“ vor dem Speichern. Hauptknopf anschließend schlicht „Rezept speichern“.

### 4. Rezept – C

1. **Mengensteuerung vereinfachen.** „4 Portionen“ als zusammenhängende Einheit, große Minus-/Plus-Flächen, Einheitenauswahl in ein eigenes Menü.
2. **Zutaten je Zubereitungsschritt aus B übernehmen.** Wer einen Schritt aufklappt, sieht unmittelbar die dort benötigten Mengen.
3. **Bild bei Bedarf vergrößerbar machen.** Das kleine Vorschaubild ist für die Arbeitsansicht richtig; eine zweite bilddominierte Standardansicht ist nicht nötig.

### 5. Kochmodus – B

1. **Verlassen und Orientierung ergänzen:** sichtbares Schließen, kurzer Rezeptname und Hinweis „Bildschirm bleibt an“.
2. **Zutatenmenge deutlich vergrößern.** Die benötigte Brühe ist keine nebensächliche graue Zusatzinformation. „1 l heiße Gemüsebrühe“ sollte unmittelbar aus einiger Entfernung erkennbar sein.
3. **Nächsten Schritt und Timer kontextbezogen anbieten.** Beispielsweise „Danach: Zitrone unterrühren“ sowie eine große Aktion „18-Minuten-Timer starten“, sofern die Zeit zuverlässig erkannt wurde.

[Gedächtnis] Apples häufig verwendete Empfehlung für iOS-Bedienziele liegt bei ungefähr 44 × 44 Punkten. Für einen Kochmodus würde ich deutlich großzügiger gestalten. Das ist eine Gestaltungsempfehlung und keine Behauptung über eine konkrete App-Store-Zulassungsvoraussetzung.

### 6. Wochenplan – C

1. **Eine echte Wochensteuerung einbauen:** „14.–20. Dezember“ mit Wechselmöglichkeit sowie Rückkehr zu „Heute“.
2. **Einkaufskopplung aus B übernehmen:** eine deutlich erkennbare Aktion „Einkauf aus 6 Rezepten“.
3. **Mehrere Mahlzeiten pro Tag unterstützen.** Dafür die Zeitleiste beibehalten und je Tag beliebig viele Einträge untereinander zulassen.

Damit entstünde eine deutlich bessere Kombination als die vorliegende Variante C allein.

### 7. Einkauf – D

1. **Reihenfolge frei wählbar machen.** Die Einträge unter „Danach“ müssen unmittelbar auswählbar sein. Ein Nutzer darf nicht zum vorherigen Artikel gezwungen werden.
2. **Eine vollständige Übersicht ergänzen.** Zusammengezählte Mengen, Warengruppen und unklare Zutaten aus A übernehmen. D wird zum vergrößerten Einkaufsmodus dieser Übersicht.
3. **Rückgängig und manuelle Ergänzung sichtbar machen.** Ein versehentlich abgehakter Artikel muss sofort wiederherstellbar sein; spontane zusätzliche Einkäufe dürfen nicht fehlen.

**Ohne diese Änderungen würde ich D nicht freigeben.**

### 8. Kochbücher – C

1. **Suche präzisieren:** „Rezept oder Zutat suchen“ ist gut. Ergänzend sollte die Suche über alle Sammlungen laufen und nicht versehentlich auf das zuletzt geöffnete Kochbuch beschränkt sein.
2. **Untertitel reduzieren.** „Zuletzt: …“ nicht zwingend unter jeder Sammlung. Bei größerer Schrift oder vielen Sammlungen sollte eine kompakte Ansicht möglich sein.
3. **Die Regalidee aus D sparsam übernehmen.** Beispielsweise ein charakteristischer Buchrücken links an der Samm­lungszeile, aber keine gedrehten Titel und keine Begrenzung auf wenige sichtbare Bücher.

## 3.3 Wo ich die formalen Sieger nicht unverändert bauen würde

| Bildschirm | Bester Rohentwurf | Formaler Sieger | Meine Bauempfehlung |
|---|---|---|---|
| Kochmodus | A | B | B mit Orientierung, Vorschau und Mengenlogik aus A |
| Wochenplan | B | C | Zeitachse von C mit den Funktionen von B |
| Einkauf | A | D | Eigenständige Listenübersicht auf Basis von A plus Einkaufsmodus D |

Das ist keine kosmetische Feinheit. Die drei Fälle zeigen, dass eine mechanische Abstandsregel funktional gute Lösungen aussortieren kann.

**Ich würde die Sperrregel weiterhin anwenden, aber die durchgefallenen guten Varianten weiterentwickeln, statt ihre Produktlogik zu verwerfen.**

---

# 4. Grundstile – Rangfolge

Alle fünf Grundstile zeigen dieselbe Startarchitektur. Bewertet wird deshalb vor allem die visuelle Sprache und nicht nochmals der Aufbau.

## Rangfolge

| Rang | Stil | Gesamtwirkung [Einschätzung] | Eigenständigkeit | Hauptrisiko |
|---:|---|---|---|---|
| **1** | **Stil 1** | Redaktionelles Rezeptheft, Küchenbon, Arbeitswerkzeug | Hoch | Zu technisch, zu kleinteilig |
| **2** | **Stil 4** | Präzises, helles Planungswerkzeug | Mittel bis hoch | Büro- und Tabellencharakter |
| **3** | **Stil 5** | Modernes digitales Notizbuch | Mittel | Generische Produktivitäts-App |
| **4** | **Stil 3** | Verspielt, plakativ, freundlich | Hoch | Zu laut und dekorativ für dauerhafte Nutzung |
| **5** | **Stil 2** | Dunkles Premium-Dashboard | Mittel | Fitness-, Finanz- oder Gaming-Anmutung |

## Platz 1 – Stil 1

**Klare Empfehlung als Ausgangspunkt.**

Die Verbindung aus roter Signalfarbe, schwarzer Typografie, Mengenzeilen und abgerissenen Papierkanten besitzt eine plausible Verbindung zur Aufgabe:

- Rezeptzettel,
- Küchenbon,
- Einkaufszettel,
- Wochenübersicht,
- handlich organisiertes Rezeptheft.

Das ist wesentlich besser als eine lediglich dekorative Markenidee.

**Aber:** Der Stil ist noch zu kalt. Das leicht bläuliche Grau, die vielen Versalien und die kleinen technischen Beschriftungen erinnern stellenweise eher an eine Lagerverwaltung als an eine App für Menschen, die gerne kochen.

Ich würde Stil 1 beibehalten, aber:

- die Hintergrundfarbe neutraler machen,
- die technische Schrift auf Zahlen, Mengen und kurze Kennzeichnungen beschränken,
- Rezeptnamen natürlicher setzen,
- rote Flächen gezielter verwenden.

## Platz 2 – Stil 4

Die fein karierte Fläche ist eine gute Interpretation eines Planungs- oder Rezepthefts. Blau vermittelt eine ruhige, sachliche Ordnung.

Vorteile:

- gute visuelle Trennung,
- relativ ruhige Lesbarkeit,
- klare Bedienelemente,
- weniger aggressive Hauptaktionen.

Nachteile:

- erinnert an Schulheft, Tabellenkalkulation oder Projektplanung,
- wenig kulinarische Eigenwirkung,
- feines Raster kann bei langen Listen unruhig werden.

**Stil 4 ist die vernünftige Alternative, wenn Stil 1 in Nutzertests zu technisch oder aggressiv wirkt.**

## Platz 3 – Stil 5

Der linke Randstrich und die Serifenschrift erzeugen eine gewisse Notizbuch-Assoziation.

Allerdings:

- Lila ist als digitale Premium-Akzentfarbe austauschbar.
- Die hellen Karten und der bläuliche Hintergrund wirken wie eine gewöhnliche Organisations-App.
- Der Charakter entsteht stärker durch Farbe als durch ein eigenständiges Gestaltungsprinzip.

Sauber, aber wenig erinnerbar.

## Platz 4 – Stil 3

Gestalterisch durchaus eigenständig. Die kräftigen Konturen und verspielte Typografie machen die App wiedererkennbar.

Für diese konkrete App sehe ich aber drei Probleme:

1. Zu viele Elemente verlangen gleichzeitig Aufmerksamkeit.
2. Die breite, schwere Schrift verbraucht wertvollen Platz. Im gezeigten Beispiel wird „Tomaten (Dos…)“ bereits abgeschnitten. **[Sicher]**
3. Wiederholte dicke Rahmen können bei langen Rezepten und Einkaufslisten ermüden.

Für eine jüngere, spielerisch positionierte Koch-App wäre Stil 3 interessanter. Für das hier beschriebene Alltagswerkzeug ist er zu dominant.

## Platz 5 – Stil 2

Der dunkle Hintergrund mit orangefarbenen Aktionen ist visuell attraktiv, vermittelt aber nicht die richtige Produktkategorie.

Mein erster Eindruck wäre eher:

- Trainingsplan,
- Sportstatistik,
- Gewohnheitstracker,
- Finanz-Dashboard.

Die sehr breite Display-Schrift bricht den Rezepttitel bereits im Beispiel in mehrere Zeilen um. **[Sicher]**

Als optionaler Kochmodus kann diese Farbwelt funktionieren. Als Grundstil für die gesamte App würde ich sie ablehnen.

## Welche Stile wirken generisch oder einander zu ähnlich?

| Vergleich | Urteil |
|---|---|
| Stil 1 und 4 | Deutlich verwandt: sachliche Raster, eckige Flächen, redaktionelle Hierarchie. Unterschied dennoch erkennbar. |
| Stil 4 und 5 | Stärkste Gefahr einer austauschbaren Produktivitäts-App. |
| Stil 2 und 3 | Trotz verschiedener Farben ähnliche Abhängigkeit von auffälligen Display-Schriften und abgerundeten Flächen. |
| Stil 1 und 5 | Eigenständiger als Farbe allein, aber weiterhin dieselbe Kartenarchitektur. |
| Alle fünf | Zu viel Identität hängt noch an Farben, Schrift und Rahmen, zu wenig an einem exklusiven Interaktionsprinzip. |

**Generischster Stil im Sinne einer gewöhnlichen Produktivitäts-App: Stil 5.**

**Generischster Stil im Sinne eines modernen Premium-Dashboards: Stil 2.**

**Stärkste Grundlage für eine eigenständige Rezeptmarke: Stil 1.**

---

# 5. Graustufen-Bilder

**Methodische Einschränkung:** Die Graustufenbilder wurden gemeinsam mit den farbigen, beschrifteten Vergleichsbildern vorgelegt. Die Zuordnung von M ist daher ein überprüfbarer Bildabgleich und kein unabhängiger Blindtest. Die vermutete Wahrnehmung durch normale Nutzer bleibt eine Einschätzung.

| Bildschirm | Marktführer | Entwurf | Entwurfsvariante | Vermutete Nutzerwahrnehmung | Begründung |
|---|---|---|---|---|---|
| 1 Start | **X** | Y | C | **Eine klar andere App** | Rezeptgalerie mit Suche gegenüber Wochenstreifen, Kochaktion und Einkaufsvorschau. |
| 2 Speichern | **X** | Y | B | **Eine Kopie** | Gleicher Kontext, ähnliches Blatt und fast dieselben Importoptionen in ähnlicher Reihenfolge; Linkbereich und Kontingent schaffen etwas Abstand. |
| 3 Prüfen | **Y** | X | A | **Eine klar andere App** | Titelebene, Prüfhinweis, Bon, Kochbuchzuordnung und untere Speicheraktion verändern den Einstieg deutlich. |
| 4 Rezept | **X** | Y | C | **Eine klar andere App** | Bilddominierte Ansicht mit Nährwerten gegenüber Arbeitsansicht mit Mengensteuerung. |
| 5 Kochmodus | **X** | Y | A | **Eine Kopie** | Nahezu identische Abfolge aus Kopf, Fortschritt, aktuellem Schritt, Zutat und unterer Navigation. |
| 6 Wochenplan | **X** | Y | B | **Eine Kopie** | Gleiche Kalenderlogik, gleiche vertikale Abfolge und fast identische untere Navigation trotz neuer Datumsspalte. |
| 7 Einkauf | **X** | Y | A | **Dieselbe App** | Sehr ähnliche Kopfstruktur, identischer Umschalter, Warengruppen, abhakbare Zeilen und Navigation. Wirkt wie eine überarbeitete Version. |
| 8 Kochbücher | **Y** | X | C | **Eine klar andere App** | Sammlungsraster gegenüber zahlenbasierter Bestandsliste; unterschiedliche Nutzungsanmutung. |

## Ergebnis

| Wahrnehmung | Anzahl |
|---|---:|
| Eine klar andere App | 4/8 |
| Eine Kopie | 3/8 |
| Dieselbe App | 1/8 |

### Kritische Interpretation

**Die Hälfte der gezeigten Graustufenvergleiche weist nach meiner Einschätzung noch keinen überzeugenden Abstand auf.**

Besonders auffällig sind:

1. Einkaufsliste,
2. Kochmodus,
3. Wochenplan.

Dabei ist die Einkaufsliste ausgerechnet einer der wichtigsten Differenzierungsfaktoren des Produkts. Fachlich unterscheidet sie sich durch die automatische Zusammenzählung erheblich, visuell kommuniziert sie diese Eigenständigkeit noch nicht ausreichend.

### Das größte gemeinsame Ähnlichkeitsproblem: die untere Navigation

[Sicher] M und die eigenen Entwürfe verwenden auf den Hauptbildschirmen nahezu dieselbe grundsätzliche Navigation:

- Start links,
- Kochbücher,
- Plus in der Mitte,
- Plan,
- Einkauf rechts,
- dunkler Hintergrund,
- ähnliche Symbolik und ähnliche Beschriftungen.

Der quadratische Plus-Knopf und der zusätzliche obere Auswahlstrich schaffen weniger Abstand, als der Entwurf vermutlich beabsichtigt.

Das ist ein wiederkehrendes Wiedererkennungsmuster auf vier Hauptbildschirmen. Es beeinflusst den Gesamteindruck stärker als manche Änderung innerhalb einer einzelnen Seite.

**Ich würde den Ablauf beibehalten, die visuelle Darstellung aber eigenständiger entwickeln.** Beispielsweise mit einer hellen, typografisch geprägten Registerleiste, einer eigenen Auswahlmarkierung und einer klar beschrifteten Aktion „Speichern“ statt des fast identischen zentralen Plus-Aufbaus.

Ein Nutzer sollte sich sofort zurechtfinden, ohne die Oberfläche für eine bloß umgestaltete Version von M zu halten.

Die Kategorien „Kopie“ und „dieselbe App“ beschreiben hier ausschließlich einen vermuteten visuellen Eindruck, keine rechtliche Bewertung.

---

# 6. Gesamturteil

## Wirkt die App wie mit KI-Standard gebaut oder wie von einer Design-Agentur gestaltet?

**Mein Urteil: Eher von einem Designer konzipiert als mit KI-Standard gebaut – aber noch nicht auf dem Niveau einer vollständig ausgearbeiteten, sehr guten Design-Agentur.**

Die Entwürfe wirken wie eine ernsthafte gestalterische Konzeptphase mit einem vorhandenen Designsystem. Sie wirken nicht wie die gewöhnliche, in einem Durchgang generierte Abo-App.

Wenn ich den aktuellen Reifegrad einordnen müsste:

| Bereich | Urteil [Einschätzung] |
|---|---|
| Vermeidung typischer KI-Oberflächen | Sehr gut |
| Eigenständige gestalterische Idee | Gut |
| Konsistenz der visuellen Sprache | Gut bis sehr gut |
| Typografische Ausarbeitung | Mittelmäßig |
| Lesbarkeit im realen Einsatz | Gut, aber uneinheitlich |
| Anpassbarkeit an acht Sprachen | Noch nicht überzeugend nachgewiesen |
| Abstand zum Marktführer | Teilweise ausreichend |
| Eigenständige Markenwirkung | Vielversprechend, noch unfertig |
| Produktionsreife | Noch nicht erreicht |

## Was für echte Designarbeit spricht

### 1. Die Gestaltung folgt teilweise der Produktlogik

Die Bon-Metapher ist nicht bloß Dekoration. Sie kann Mengen, Zutaten, Zusammenzählung und Einkauf tatsächlich unterstützen.

### 2. Die Varianten untersuchen unterschiedliche Bedienkonzepte

Besonders bei Rezeptprüfung, Kochmodus und Einkauf wird nicht nur die Farbe verändert, sondern die Art, wie Menschen die Aufgabe erledigen sollen.

Das ist ein Qualitätsmerkmal.

### 3. Die Produktidee besitzt eine erkennbare Haltung

Die App soll kein soziales Netzwerk und kein dekorativer Rezeptfeed sein, sondern ein zuverlässiges Küchenwerkzeug.

Das passt zur Positionierung „kein Konto, alles bleibt auf dem Gerät“.

## Was noch gegen Agenturniveau spricht

### 1. Typografie ist teilweise Stilmittel statt Werkzeug

Die technische Schrift und die Versalien werden zu häufig eingesetzt. Rezeptnamen, Zeitangaben, Quellen, Warnungen und Überschriften konkurrieren um denselben Ausdruck.

Die App braucht eine klarere Unterscheidung zwischen:

- emotionalem Rezeptnamen,
- gut lesbarer Arbeitsanweisung,
- präziser Mengenangabe,
- sekundären Metadaten.

### 2. Zu wenig Berücksichtigung echter Inhalte

[Sicher] Die Bilder zeigen farbige Platzhalter statt realer Rezeptfotos.

Das ist für den Architekturvergleich sinnvoll, für ein abschließendes Designurteil aber unzureichend. Die tatsächliche App wird sehr unterschiedliche Inhalte enthalten:

- professionelle Food-Fotografie,
- dunkle Instagram-Screenshots,
- TikTok-Standbilder,
- fotografierte Kochbuchseiten,
- schlecht beschnittene Bilder,
- Rezepte ohne Bild.

Gerade bei Rezept-Apps entscheidet sich die gestalterische Qualität daran, ob die Oberfläche mit diesem unkontrollierbaren Material immer noch gut aussieht.

### 3. Die Papiermetapher droht zur Schablone zu werden

Eine abgerissene Bonkante an jeder Karte würde das Produkt nicht eigenständiger machen, sondern vorhersehbarer.

Ich würde diese Kante nur für sinnvolle abgeschlossene Informationseinheiten einsetzen: beispielsweise die Rezeptkarte des Tages, eine zusammengefasste Einkaufsliste oder die importierte Zutatenübersicht.

### 4. Noch zu viele ideale Beispieldaten

Die Entwürfe beantworten nicht ausreichend, was passiert bei:

- einem Rezept mit 27 Zutaten,
- einem Rezept mit 19 Arbeitsschritten,
- einer nicht geplanten Woche,
- vier Mahlzeiten an einem Tag,
- einer Einkaufsliste mit 60 Artikeln,
- 40 Kochbüchern,
- sehr langen Rezeptnamen,
- maximaler unterstützter Schriftvergrößerung,
- fehlgeschlagenem Import,
- ausgeschöpftem Importkontingent.

Eine gute Agentur würde diese Zustände als Teil des Designs behandeln, nicht erst später als technische Sonderfälle.

---

## Die zwei stärksten eigenen Markenzeichen der Startseite

Bezugsvariante: **Start C in Stil 1.**

### Markenzeichen 1: Der kompakte Wochenstreifen

**Stärkstes funktionales Markenzeichen.**

Der horizontale Streifen mit sieben Tagen, kleinen Rezeptmarkierungen, freien Tagen und hervorgehobenem aktuellem Tag vermittelt unmittelbar:

> Meine Rezepte sind nicht nur gespeichert. Sie sind in meinen Alltag eingeplant.

Das ist eine deutlich bessere Positionierung als eine weitere Galerie hübscher Rezeptbilder.

Damit daraus ein echtes Markenzeichen wird:

- tatsächliche kleine Rezeptbilder statt abstrakter Farbfelder,
- unverwechselbare Markierung von heute,
- klare Bedeutung freier Tage,
- unmittelbarer Wechsel zwischen den Tagen,
- derselbe charakteristische Streifen in anderen passenden Ansichten.

**Risiko:** Wenn die Markierungen nur aus Farben bestehen, ist die Funktion bei vielen Rezepten oder eingeschränkter Farbwahrnehmung nicht ausreichend verständlich.

### Markenzeichen 2: Der Rezept- und Einkaufsbon

**Stärkstes visuelles Markenzeichen.**

Die Kombination aus:

- weißem Papier,
- klar getrennten Mengen und Zutaten,
- horizontalen Trennlinien,
- sparsamen roten Markierungen,
- charakteristischer Abrisskante

kann ein wiedererkennbares Element der Marke werden.

Entscheidend ist die Verbindung zur tatsächlichen Leistung:

**Aus mehreren gespeicherten Rezepten entsteht ein einziger nachvollziehbarer Einkaufszettel.**

Das ist ein wesentlich stärkeres Markenversprechen als „Rezepte schön organisieren“.

Die Bon-Metapher sollte deshalb besonders dort zum Einsatz kommen, wo die App Informationen verarbeitet und zusammenführt.

---

## Abschließende Entscheidung

| Entscheidung | Empfehlung |
|---|---|
| Grundstil | **Stil 1 weiterentwickeln** |
| Startseite | **C** |
| Speichern | **B** |
| Prüfen | **A**, ergänzt um Originalvergleich aus C |
| Rezept | **C**, ergänzt um Schritt-Mengen aus B |
| Kochmodus | **B**, ergänzt um Orientierung und Vorschau aus A |
| Wochenplan | **C**, ergänzt um Funktionen aus B |
| Einkauf | **D als Einkaufsmodus, zusätzlich neu gestaltete Übersicht auf Basis von A** |
| Kochbücher | **C** |
| Markenzeichen | **Wochenstreifen und Rezept-/Einkaufsbon** |
| Produktionsfreigabe | **Noch nicht** |

**Mein abschließender Rat:** Nicht weiter versuchen, durch möglichst viele ungewöhnliche Einzelbildschirme Eigenständigkeit zu beweisen. Die App braucht keine acht verschiedenen gestalterischen Einfälle.

Sie braucht zwei starke, konsequent ausgearbeitete Markenzeichen und einen durchgängigen, ausgesprochen schnellen Ablauf:

**Rezept speichern → Angaben prüfen → Woche planen → Zutaten zusammenzählen → einkaufen → kochen.**

Wenn dieser Ablauf erkennbar besser funktioniert als beim Marktführer und die App dabei ihre eigene visuelle Sprache behält, ist das ein wesentlich überzeugenderes Produkt als eine formal möglichst weit entfernte Konkurrenzalternative.
