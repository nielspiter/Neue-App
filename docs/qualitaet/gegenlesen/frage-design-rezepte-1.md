# Gegenlesen: frage-design-rezepte-1

Stand: 2026-12-14 19:23 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-8.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-stile.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-2.jpg · geschätzte Kosten: 0.70 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Design-Prüfung „Rezeptheft – Rezepte & Wochenplan“

## 1. Einzelbewertungen der Bildschirme 1–8

**Bewertungsgrundlage und Sicherheit:**

- **Sicher:** die auf den Bildern erkennbaren Elemente, deren Anordnung, Beschriftung und Unterschiede sowie die rechnerischen Punktesummen.
- **Erfahrungswissen:** allgemeine Grundsätze zu Bedienbarkeit, visueller Hierarchie, Barrierefreiheit, Lokalisierung und Vertrauen in Abo-Apps.
- **Einschätzung:** sämtliche vergebenen Punkte, Ähnlichkeitsurteile, die erwartete Wirkung auf Nutzer und die Bewertung der Baubarkeit. Das sind Expertenurteile, keine Ergebnisse eines Nutzertests.
- **Nicht überprüfbar:** tatsächliche Schriftgrößen, Trefferflächen, Kontrastwerte, Verhalten bei großer Systemschrift, Animationen, technische Importqualität und die tatsächliche Verarbeitung auf dem Gerät.

Ich bewerte ausschließlich die abgebildete Nachzeichnung M als Vergleichsmaßstab, nicht eine aus dem Gedächtnis rekonstruierte aktuelle Version von ReciMe.

### Bewertungsverfahren

| Kriterium | Gewicht | Bewertungsmaßstab |
|---|---:|---|
| A – Hauptaufgabe | 25 % | Verständlichkeit, Geschwindigkeit, unnötige Schritte |
| B – Lesbarkeit | 20 % | Küche, Abstand, Supermarkt, ältere Nutzer |
| C – Vertrauen | 15 % | Transparenz, Fehlerbehandlung, verständliche Konsequenzen |
| D – Vertrautheit | 10 % | Anschlussfähigkeit an bekannte Bedienabläufe |
| E – Eigenständigkeit | 20 % | Wiedererkennbarkeit, Abstand zur Konkurrenz und zu Standardvorlagen |
| F – Robustheit | 10 % | Übersetzungen, große Schrift, kleine Displays, Entwicklungsaufwand |

**Summe = 0,25A + 0,20B + 0,15C + 0,10D + 0,20E + 0,10F**

5 = ausgezeichnet, 4 = gut, 3 = brauchbar, 2 = erhebliche Schwäche, 1 = ungeeignet.

Die Sperrregeln sind bereits in den folgenden Tabellen berücksichtigt. Ihre ausführliche Auswertung folgt unter Punkt 2.

---

### Bildschirm 1 – Startseite

Hauptaufgabe: schnell zum heutigen Essen, zu gespeicherten Rezepten oder zur nächsten sinnvollen Aktion gelangen.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 3 | 3 | 4 | 4 | 3 | 2 | 3,15 | 3/6 | 3/6 | 1 | Nein |
| B | 4 | 5 | 4 | 3 | 3 | 4 | **3,90** | 4/6 | 4/6 | 0 | Ja |
| C | 4 | 3 | 4 | 4 | 5 | 3 | **3,90** | 4/6 | 5/6 | 0 | Ja |
| D | 2 | 4 | 2 | 2 | 4 | 4 | 3,00 | 5/6 | 5/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Die seitlichen Register sind eine interessante Heftmetapher, aber gedrehte Beschriftungen sind schlecht lesbar. In acht Sprachen wird das schwierig. Zu viel ungenutzte Fläche.
- **B:** Am besten aus der Entfernung verständlich. Die große Rezeptfläche kann mit echten Fotos hochwertig wirken. Allerdings fehlt eine überzeugende Antwort darauf, was man sieht, wenn noch nichts geplant wurde. Als Markenauftritt eher gewöhnlich.
- **C:** Die einzige Variante, die das gesamte Produktversprechen auf einen Blick vermittelt: planen, kochen, einkaufen und sammeln. Allerdings auch die dichteste. Zu viele kleine sekundäre Texte.
- **D:** Macht aus einer Rezept-App eine Einkaufslisten-App. „14 Zutaten fehlen“ behauptet mehr, als die App ohne verlässliche Vorratskenntnis wissen kann. Zudem beginnt die Nutzung mit einem Defizit statt mit einem positiven Nutzen.

**Wichtiger gemeinsamer Fehler:** Keine der vier Varianten bietet auf der Startseite eine unmittelbar erkennbare Rezeptsuche. Gerade bei einer wachsenden Sammlung ist das ein echter Funktionsnachteil gegenüber M.

---

### Bildschirm 2 – Rezept speichern / Plus-Blatt

Hauptaufgabe: ein Rezept aus einer externen Quelle möglichst direkt und mit verständlichen Kosten übernehmen.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 3 | 4 | 3 | 4 | 3 | 4 | 3,40 | 4/6 | 3/6 | 0 | Ja |
| B | 5 | 4 | 4 | 5 | 4 | 3 | **4,25** | 5/6 | 5/6 | 1 | Ja |
| C | 3 | 4 | 3 | 3 | 4 | 2 | 3,30 | 4/6 | 4/6 | 0 | Ja |
| D | 4 | 4 | 3 | 4 | 4 | 2 | 3,65 | 5/6 | 4/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Zeigt eine Anleitung, obwohl der Nutzer eine Aktion ausführen möchte. Beim ersten Import hilfreich, beim fünfzigsten störend. Außerdem sollte die App nicht unnötig den Umweg über „Link kopieren“ lehren, wenn direktes Teilen möglich ist.
- **B:** Erkennt die wahrscheinliche Nutzerabsicht und priorisiert sie. Das ist gutes Produktdesign. Importkontingent und kostenpflichtige Funktionen werden wenigstens sichtbar gemacht. Allerdings ist „PLUS“ noch keine hinreichende Erklärung, was genau kostenpflichtig ist.
- **C:** Die Auswahl der Plattform ist meistens eine unnötige Vorentscheidung. Bei einem Link kennt die App die Quelle häufig bereits. Die acht Auswahlfelder erzeugen zusätzliche Arbeit und Übersetzungsprobleme.
- **D:** Gute grobe Reduktion, aber die Kategorien sind semantisch unsauber. Ein vorhandenes Bildschirmfoto wird nicht „fotografiert“. Außerdem sind die zwei nebeneinanderstehenden Hauptflächen für lange Übersetzungen ungünstig.

**Produktkritik:** Ein Nutzer sollte nicht erst die technische Importmethode verstehen müssen. Er möchte ein Rezept retten, das er gerade entdeckt hat.

---

### Bildschirm 3 – Rezept nach dem Import prüfen

Hauptaufgabe: Importfehler erkennen und korrigieren, ohne das gesamte Rezept erneut abschreiben zu müssen.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 5 | 4 | 4 | 4 | 5 | 3 | **4,35** | 4/6 | 4/6 | 0 | Ja |
| B | 3 | 4 | 3 | 3 | 4 | 4 | 3,50 | 3/6 | 4/6 | 0 | Nein |
| C | 4 | 3 | 5 | 3 | 5 | 2 | 3,85 | 4/6 | 4/6 | 0 | Ja |
| D | 4 | 5 | 2 | 3 | 5 | 4 | 4,00 | 4/6 | 4/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Sehr gute Priorisierung. Die problematische Stelle steht oben, der Rest bleibt kontrollierbar. Mengen und Zutaten sind sauber getrennt. Die Kochbuchzuordnung direkt vor dem Speichern ist sinnvoll.
- **B:** Die linierte Karte hat Charakter. Funktional ist sie schwächer: Der Fehler steht am Ende, die Korrekturmöglichkeit ist nicht offensichtlich und „Einsortieren“ erklärt die Speicheraktion nicht eindeutig.
- **C:** Die transparenteste Variante. Der direkte Vergleich von Original und Ergebnis schafft Vertrauen. Allerdings sind zwei nebeneinanderliegende Textspalten auf kleinen iPhones und bei langen Zutatenbezeichnungen kaum dauerhaft tragfähig.
- **D:** Sehr guter Ansatz, nur die Ausnahme statt des gesamten Ergebnisses zu prüfen. Aber der vorgeschlagene Wert „100 g“ ist ein schwerwiegendes Vertrauensproblem, wenn er nicht aus der Quelle stammt.

**Besonders wichtig:** „Etwas Feta nach Geschmack“ ist nicht zwingend ein Lesefehler. Das kann eine vollkommen korrekte Rezeptangabe sein. Die App muss zwischen **unsicherer Erkennung**, **fehlender Mengenangabe** und **bewusst unbestimmter Menge** unterscheiden.

Auch „10/11 sicher“ ist nur vertretbar, wenn diese Aussage technisch belastbar ist. Eine hübsch dargestellte Scheingenauigkeit ist schlechter als eine ehrliche Unsicherheitskennzeichnung.

---

### Bildschirm 4 – Rezeptansicht

Hauptaufgabe: Rezept überblicken, Zutaten und Mengen prüfen, Portionen anpassen und mit dem Kochen beginnen.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 3 | 2 | 4 | 3 | 4 | 1 | 2,95 | 3/6 | 4/6 | 0 | Nein |
| B | 3 | 4 | 4 | 3 | 4 | 4 | 3,65 | 3/6 | 3/6 | 0 | Nein |
| C | 5 | 4 | 4 | 5 | 4 | 3 | **4,25** | 4/6 | 4/6 | 0 | Ja |
| D | 3 | 4 | 3 | 4 | 3 | 3 | 3,30 | 2/6 | 2/6 | 0 | Nein |

**Strenge Beurteilung:**

- **A:** Auf dem Papier originell, auf dem Telefon zu klein. Zwei parallele Textspalten sind hier ein deutlicher Fehler. Besonders schwierig bei langen Zubereitungsschritten und vergrößerter Schrift.
- **B:** Zutaten unmittelbar unter den entsprechenden Schritten sind ausgezeichnet für die Zubereitung. Als normale Rezeptansicht fehlt aber die schnell erfassbare vollständige Zutatenliste.
- **C:** Die beste funktionale Hierarchie. Kleine Bildfläche, große Portionssteuerung, klar ausgerichtete Mengen, vollständige Zutatenliste und sichtbarer Einstieg in die Zubereitung.
- **D:** Der schräge rote Titelstreifen ist ein grafisches Motiv, aber kein eigenständiges Bedienkonzept. Das Grundgerüst ist M weiterhin sehr ähnlich. Zudem verdrängt die große Bildfläche nützliche Informationen.

**Produktkritik an C:** Der Umschalter „g/ml – US“ sieht einfacher aus, als die dahinterliegende fachliche Aufgabe ist. Volumen und Gewicht sind nicht für jede Zutat ohne zusätzliche Informationen umrechenbar. Die Oberfläche darf keine universell zuverlässige Umrechnung suggerieren.

---

### Bildschirm 5 – Kochmodus

Hauptaufgabe: aus etwas Entfernung den aktuellen Arbeitsschritt und die benötigte Menge erkennen und mit möglichst wenig präzisen Berührungen weiterkommen.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 5 | 5 | 4 | 5 | 4 | 3 | **4,45** | 3/6 | 3/6 | 0 | Nein |
| B | 4 | 5 | 4 | 4 | 4 | 5 | 4,30 | 4/6 | 3/6 | 0 | Ja |
| C | 4 | 4 | 4 | 4 | 4 | 3 | 3,90 | 5/6 | 3/6 | 0 | Ja |
| D | 3 | 3 | 4 | 3 | 4 | 3 | 3,35 | 4/6 | 4/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Funktional der stärkste Entwurf. Großer Arbeitsschritt, klare Mengen, Vorschau des nächsten Schritts, beschriftete Navigation. Allerdings bleibt die Gesamtanordnung von M erhalten: oben Fortschritt, dann Anweisung, dann Zutaten, unten Navigation. Die gestalterischen Änderungen reichen nach der vorgegebenen Sperrregel nicht ganz.
- **B:** Hervorragende Konzentration auf eine Aufgabe. Die untere Fläche eignet sich für große Berührungsziele. Allerdings fehlen ein erkennbarer Ausgang und der Rezeptkontext. Die Zutatenmenge ist gegenüber der Hauptanweisung unnötig schwach dargestellt.
- **C:** Die Zutatenkontrolle ist nützlich für die Vorbereitung, konkurriert aber während des eigentlichen Kochens mit der Hauptanweisung.
- **D:** Funktioniert eher als abhakbare Arbeitsliste. Die vielen gleichzeitig sichtbaren Schritte sind bei Abstand störend. Darüber hinaus ist unklar, wie der Nutzer zwischen Schritten navigiert oder versehentlich gesetzte Haken korrigiert.

**Wichtig:** Im Kochmodus ist eine eigenständige Optik weniger wert als sichere Bedienbarkeit. Hier kollidiert die Sperrregel besonders deutlich mit der tatsächlichen Produktqualität.

---

### Bildschirm 6 – Wochenplan

Hauptaufgabe: erkennen, was wann gekocht wird, Lücken schließen und daraus den Einkauf ableiten.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 2 | 2 | 3 | 2 | 4 | 1 | 2,45 | 3/6 | 5/6 | 0 | Nein |
| B | 5 | 4 | 4 | 5 | 4 | 3 | **4,25** | 4/6 | 3/6 | 0 | Ja |
| C | 3 | 4 | 4 | 4 | 3 | 4 | 3,55 | 3/6 | 3/6 | 0 | Nein |
| D | 4 | 5 | 3 | 3 | 3 | 4 | 3,75 | 4/6 | 3/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Sieben schmale Spalten mit Farbflächen ohne lesbare Rezeptnamen. Der Nutzer sieht die Belegung, aber nicht den eigentlichen Plan. Er muss zusätzliche Berührungen ausführen, um die wichtigste Information zu erhalten.
- **B:** Überzeugendste Verbindung aus Kalender, Rezepten und Einkaufsliste. Alle sieben Tage sind sichtbar, freie Plätze verständlich und mehrere Mahlzeiten pro Tag grundsätzlich berücksichtigt.
- **C:** Angenehm lesbare Zeitleiste, aber visuell und strukturell noch relativ nah an M. Die Wochenorientierung und die Navigation zwischen Wochen fehlen im gezeigten Zustand.
- **D:** Sehr gute Lesbarkeit, aber ohne Datum und Kalenderwoche besteht ein erhebliches Orientierungsproblem. Die Trennung nach Mahlzeiten ist für manche Haushalte sinnvoll, erschwert aber den Gesamtüberblick.

**Größtes Risiko bei B:** Das Samstag-Beispiel mit zwei nebeneinanderstehenden Mahlzeiten wird bei langen Rezeptnamen und großer Schrift schnell unbrauchbar. Das ist kein Randfall, sondern ein zu erwartender Normalfall.

---

### Bildschirm 7 – Einkaufsliste

Hauptaufgabe: zusammengefasste Zutaten im Supermarkt schnell finden, Mengen erfassen und Einkäufe zuverlässig abhaken.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 5 | 4 | 5 | 5 | 4 | 3 | **4,40** | 3/6 | 3/6 | 1 | Nein |
| B | 3 | 4 | 4 | 5 | 2 | 4 | 3,45 | 1/6 | 2/6 | 0 | Nein |
| C | 4 | 4 | 3 | 3 | 4 | 3 | 3,65 | 4/6 | 4/6 | 0 | Ja |
| D | 3 | 5 | 4 | 2 | 5 | 4 | 3,95 | 4/6 | 4/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Die mit Abstand beste fachliche Lösung. Zusammengezählte Mengen, Herkunft aus mehreren Rezepten, erkennbare Restunsicherheit, manuelle Einträge und ausgeblendete Vorräte. Leider sind die grundlegende Listenanordnung und der Umschalter weiterhin zu nah an M.
- **B:** Im Wesentlichen die bekannte nach Rezept gruppierte Liste. Der entscheidende Produktvorteil der zusammengezählten Zutaten wird in diesem Zustand kaum sichtbar. Zwei Zitroneneinträge bleiben getrennt.
- **C:** Die umfließenden Zutatenfelder sind originell und grundsätzlich schnell antippbar. Die wechselnden Zeilenpositionen erschweren beim Einkaufen jedoch das Wiederfinden. Lange Bezeichnungen und Mengen verschärfen das Problem.
- **D:** Sehr deutliche Einzelaktion, hervorragend lesbar und eigenständig. Aber der Supermarkt ist kein linearer Arbeitsablauf. Niemand kauft zuverlässig in der Reihenfolge ein, die eine App vorgibt. Die restliche Liste ist zu stark untergeordnet.

**Mein deutlichster Widerspruch zum Bewertungssystem:** A wäre ohne die Abstandssperre klar mein Produktfavorit. D gewinnt formal, aber nicht aufgrund des besseren Einkaufsablaufs. Ich würde A eigenständiger gestalten, statt den Nutzer für die gewünschte Originalität bezahlen zu lassen.

---

### Bildschirm 8 – Kochbücher und Sammlungen

Hauptaufgabe: Rezepte wiederfinden und Sammlungen aufbauen, auch bei zahlreichen gespeicherten Rezepten.

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A | 3 | 4 | 4 | 3 | 3 | 4 | 3,45 | 3/6 | 4/6 | 0 | Nein |
| B | 3 | 4 | 4 | 3 | 3 | 2 | 3,25 | 3/6 | 4/6 | 1 | Nein |
| C | 5 | 4 | 5 | 5 | 4 | 4 | **4,50** | 4/6 | 4/6 | 1 | Ja |
| D | 2 | 2 | 3 | 3 | 5 | 1 | 2,75 | 4/6 | 4/6 | 0 | Ja |

**Strenge Beurteilung:**

- **A:** Solides Register, aber Suche, „Alle Rezepte“ und eindeutig erkennbare Neuanlage fehlen. Die letzte Zeile hat ohne ersichtlichen Grund eine andere Informationsdichte.
- **B:** Zeigt bereits den Inhalt einer Sammlung statt einer überzeugenden Sammlungsübersicht. Das horizontale Register skaliert schlecht mit vielen Kochbüchern und langen Namen.
- **C:** Sehr stark. Suche nach Titel oder Zutat, Gesamtbestand, Sammlungen mit Beispielrezept, erkennbare Neuanlage und verständlicher Hinweis auf Mehrfachzuordnung. Der Nutzer versteht das Organisationsmodell.
- **D:** Der originellste Einfall, aber eine schlechte primäre Oberfläche. Gedrehte Schrift, begrenzte Anzahl sichtbarer Bücher und problematische Skalierung. Unterschiedliche Buchhöhen könnten zudem eine mengenbezogene Bedeutung suggerieren, die zu den angezeigten Zahlen nicht passt.

**D ist ein gutes Beispiel dafür, dass Eigenständigkeit allein kein gutes Design ergibt.** Die Regalmetapher wäre als Illustration für einen ersten leeren Zustand wesentlich besser eingesetzt.

---

## 2. Sperrregeln je Variante

### 2.1 Auslegung der Regeln

Ich wende die Regeln bewusst streng an. Ein bloßer Wechsel von einem runden zu einem rechteckigen Plusknopf macht aus einem ähnlichen Produkt noch keinen eigenständigen Entwurf.

**Abstand sichtbar:**

| Kürzel | Merkmal | Wann ich einen Unterschied anerkenne |
|---|---|---|
| F | Farbwelt | Tatsächlich andere dominante Farbwirkung, nicht nur anders eingesetztes Rot |
| S | Schrift | Erheblich andere typografische Hierarchie oder prägende Schriftverwendung |
| K | Formen | Eigenständige Formensprache, beispielsweise Abrisskante oder Register |
| Z | Symbole | Erkennbar anderes Symbolsystem oder andere funktionale Zeichen |
| P | Startanordnung | Anderer visueller Einstieg und andere erste Blickführung |
| W | Wortwahl | Deutlich anderes sprachliches Bedienkonzept, nicht bloß verkürzte Wörter |

**Abstand Aufbau:**

| Kürzel | Merkmal |
|---|---|
| a | Anderes Hauptelement |
| b | Andere Anordnung der Inhalte |
| c | Andere Diagramm- oder Fortschrittsdarstellung |
| d | Andere Lage oder Form wesentlicher Bedienelemente |
| e | Andere Gruppierung oder Informationsmenge |
| f | Andere Aufteilung auf mehrere Bildschirme |

Nicht vorhandene Diagramme werte ich nicht als Unterschied. Eine andere Aufteilung auf mehrere Bildschirme ist anhand einzelner Standbilder kaum nachweisbar. Deshalb vergebe ich dafür hier keine spekulativen Punkte.

Die folgenden Merkmalszuordnungen sind **meine visuelle Einschätzung**. Bei der Schrift bewerte ich die sichtbare typografische Gestaltung; die tatsächlich verwendeten Schriftdateien lassen sich nicht sicher bestimmen.

### 2.2 Nachweis der Abstände für alle Varianten

Je Zelle: **sichtbare Unterschiede / strukturelle Unterschiede**. Durchgefallene Varianten sind mit ❌ gekennzeichnet.

| Bildschirm | A | B | C | D |
|---|---|---|---|---|
| 1 Start | SKP / abe ❌ | SKPW / abde | SKPW / abcde | SKZPW / abcde |
| 2 Speichern | KZPW / abe | SKZPW / abcde | KZPW / abde | SKZPW / abde |
| 3 Prüfen | SKPW / abde | KPW / abde ❌ | SKPW / abde | SKPW / abde |
| 4 Rezept | SKP / abde ❌ | SKP / abe ❌ | SKZP / abde | SK / de ❌ |
| 5 Kochmodus | SKW / cde ❌ | FSKP / bde | SKZPW / bde | SKZP / abde |
| 6 Wochenplan | KPW / abcde ❌ | SKPW / bde | KPW / bcd ❌ | SKPW / bde |
| 7 Einkauf | SKW / bde ❌ | K / de ❌ | SKPW / abde | SKPW / abde |
| 8 Kochbücher | SKP / abde ❌ | SKP / abde ❌ | SKPW / abde | SKPW / abde |

**Ergebnis: 20 von 32 Varianten bestehen alle drei Sperrregeln.**

### 2.3 KI-Look

Die Entwürfe vermeiden einen Großteil der ausdrücklich verbotenen Muster. Das ist positiv.

| Erkanntes Muster | Betroffene Varianten | Begründung |
|---|---|---|
| Wiederkehrend Titel und grauer Untertitel | 1A | Fast vollständige Liste aus Rezeptname und Metadaten |
| Wiederkehrend Titel und grauer Untertitel | 2B | Importoptionen mit weitgehend gleicher zweizeiliger Hierarchie |
| Wiederkehrend Titel und grauer Untertitel | 7A | Wiederholte Herkunftsangaben unter den Zutaten |
| Wiederkehrend Titel und grauer Untertitel | 8B, 8C | Wiederkehrende Rezept- beziehungsweise Sammlungsinformationen |
| Weitere eindeutig verbotene Muster | Keine sicher festgestellt | Insbesondere keine ausgeprägten Schattenkarten, Verläufe, Fortschrittsringe oder KI-Symbole |

Gleichmäßige Abstände innerhalb einer funktionalen Zutatenliste zähle ich nicht automatisch als das verbotene Muster „gleiche Abstände überall“. Sonst würde die Regel auch gute tabellarische Gestaltung bestrafen.

Ebenso ist nicht sicher feststellbar, ob ausschließlich Systemschriften verwendet werden.

**Keine Variante fällt allein wegen der KI-Muster durch.**

### 2.4 Schwächen der Sperrregeln selbst

Hier würde ich dem Auftraggeber ausdrücklich widersprechen.

| Problem | Auswirkung |
|---|---|
| M und die Entwürfe verwenden weitgehend dieselbe Farbwelt | Ein wichtiges Abstandskriterium ist praktisch von Anfang an verloren. |
| Die typografische Grundsprache ähnelt sich ebenfalls | Unterschiede müssen künstlich über andere Merkmale hergestellt werden. |
| Viele Bildschirme benötigen kein Diagramm | Die strukturelle Hürde ist für einfache Funktionsseiten unverhältnismäßig hoch. |
| Ähnliche Bedienabläufe werden gleichzeitig belohnt und bestraft | Besonders sichtbar bei 5A und 7A. |
| Die KI-Liste misst bestimmte Gestaltungstrends, nicht Gestaltungsqualität | Eine schlechte Oberfläche kann problemlos alle Muster vermeiden. |

**Die Regeln eignen sich als interne Gestaltungsdisziplin, aber nicht als Nachweis rechtlicher Eigenständigkeit oder als Garantie gegen eine App-Store-Beanstandung.** Eine solche verbindliche numerische Abstandsregel ist mir aus den App-Store-Vorgaben nicht bekannt.

---

## 3. Platz 1 je Bildschirm und konkrete Verbesserungen

Ich halte mich bei der Auswahl an die Sperrregeln. Eine durchgefallene Variante erhält auch dann keinen ersten Platz, wenn sie die höchste Punktesumme besitzt.

| Bildschirm | Platz 1 | Punkte | Entscheidung |
|---|---|---:|---|
| 1 Start | **C** | 3,90 | Punktgleich mit B, aber eigenständiger und vollständiger |
| 2 Speichern | **B** | 4,25 | Direkteste Übernahme und transparentestes Kontingent |
| 3 Prüfen | **A** | 4,35 | Beste Verbindung von Fehlerkorrektur und Übersicht |
| 4 Rezept | **C** | 4,25 | Beste funktionale Nutzung der verfügbaren Fläche |
| 5 Kochmodus | **B** | 4,30 | Höchste zulässige Bewertung, sehr gut aus der Entfernung |
| 6 Wochenplan | **B** | 4,25 | Überzeugendste Verbindung von Planung und Einkauf |
| 7 Einkauf | **D** | 3,95 | Eigenständiger und zugelassener Entwurf, aber erheblicher Änderungsbedarf |
| 8 Kochbücher | **C** | 4,50 | Vollständigstes und verständlichstes Organisationsmodell |

### 1 – Start: C

1. **Rezeptsuche sichtbar machen.** Das kontobezogen wirkende Personensymbol oben rechts durch eine Suche ersetzen. Einstellungen separat und verständlich zugänglich machen.
2. Die Einkaufsdarstellung von drei Beispielpositionen auf höchstens zwei reduzieren und den gesamten Block als erkennbares Ziel gestalten. Dadurch entsteht Platz für größere Schrift.
3. „3 von 5 Importen frei“ von der Startseite entfernen und beim Import anzeigen. Die Startseite sollte Nutzen vermitteln, nicht permanent an die Abo-Grenze erinnern.

### 2 – Speichern: B

1. Den vorhandenen Link nur im passenden, nachvollziehbaren Kontext anbieten. Ohne bereitgestellten Link eine klare Hauptaktion „Link einfügen“ zeigen. Direktes Teilen an Rezeptheft als bevorzugten Importweg unterstützen.
2. „Rezept lesen“ durch **„Rezept einlesen“** ersetzen. Darunter knapp erklären, ob und wann ein Import angerechnet wird.
3. Das Kontingent unmissverständlich darstellen: **„Noch 3 kostenlose Importe bis Sonntag“**, sofern das tatsächlich dem Geschäftsmodell entspricht. Die Bedeutung von „PLUS“ vor der kostenpflichtigen Handlung erklären.

### 3 – Prüfen: A

1. „10/11 sicher“ durch **„1 Angabe prüfen“** ersetzen, sofern die App keine belastbare Genauigkeitsaussage liefern kann.
2. Bei unbestimmten Mengen drei klare Möglichkeiten anbieten: „So übernehmen“, „Menge ergänzen“, „Original ansehen“. Keine erfundenen Grammwerte.
3. Die erkannten Zubereitungsschritte vor dem Speichern aufklappbar machen. Die Aussage „5 Schritte gelesen“ allein genügt nicht zur Kontrolle.

### 4 – Rezept: C

1. Die Portionsänderung mit gut erreichbaren Plus-/Minusflächen beibehalten. Bei großer Schrift die Einheitenauswahl darunter statt daneben anordnen.
2. Zubereitung und vollständige Zutatenliste zuverlässig zugänglich machen. Die Zubereitung nicht so weit unter die Liste verdrängen, dass sie auf den ersten Blick verloren wirkt.
3. Einheitenumrechnung nur dort anbieten, wo sie fachlich sinnvoll ist. Nicht umrechenbare oder ungenaue Mengen nachvollziehbar kennzeichnen.

### 5 – Kochmodus: B

1. Einen deutlich sichtbaren Ausgang und einen kompakten Rezeptnamen ergänzen. Verlassen und späteres Fortsetzen dürfen nicht zum Verlust des aktuellen Schritts führen.
2. Mengen stärker hervorheben: **„1 l Gemüsebrühe, heiß“** als gut lesbare zweite Informationsebene, nicht als schwacher grauer Zusatz.
3. Große untere Berührungsflächen behalten, aber „Weiter“ visuell stärker gewichten. Die konkrete Dauer „18 Minuten“ als direkt bedienbaren Timer anbieten, sofern die Funktion umgesetzt wird.

**Alternative für die nächste Runde:** 5A gezielt eigenständiger gestalten, beispielsweise durch einen grundlegend anderen Einstieg mit zentraler Mengenanzeige und integriertem nächsten Arbeitsschritt. Danach erneut gegen die Sperrregeln prüfen.

### 6 – Wochenplan: B

1. Mehrere Mahlzeiten eines Tages untereinander darstellen, wenn der Platz nicht ausreicht. Keine erzwungenen schmalen Doppelspalten.
2. Kalenderwoche und Datum gemeinsam gut lesbar anzeigen. „14.–20. Dezember“ ist für die meisten Haushalte unmittelbar verständlicher als „Woche 51“ allein.
3. Beim Übergang zur Einkaufsliste klar unterscheiden, ob die App eine bestehende Liste öffnet, aktualisiert oder neu erzeugt. Unbeabsichtigte doppelte Zutaten vermeiden.

### 7 – Einkauf: D

1. Die große Einzelposition als **optionalen Einkaufsfokus** behandeln. Darunter eine vollständige, frei bedienbare Liste mit allen offenen Positionen anbieten.
2. Jede Position unabhängig von der Reihenfolge abhaken können. Nach „Im Wagen“ eine leicht erreichbare Rückgängig-Funktion anbieten.
3. Den fachlichen Vorteil von A übernehmen: zusammengefasste Mengen, aufklappbare Herkunft und gesonderte Hinweise für unbestimmte Zutatenmengen.

**Meine eigentliche Entwicklungsempfehlung:** Parallel 7A überarbeiten. Die beiden dominanten Umschaltflächen „nach Gang / nach Rezept“ durch eine kompakte Sortierauswahl ersetzen und die zusammengefasste Mengenübersicht zum eigenständigen Einstieg machen. Damit könnte A die Abstandssperre überwinden, ohne die gute Einkaufsfunktion zu verlieren.

### 8 – Kochbücher: C

1. Die Suche nach Titel und Zutat als dauerhaft gut erreichbare Hauptfunktion erhalten.
2. Die wiederholten grauen Untertitel „zuletzt: …“ reduzieren, beispielsweise nur bei zuletzt verwendeten Kochbüchern anzeigen. Das verbessert Lesbarkeit und Eigenständigkeit.
3. Bei größerer Schrift die Zahl und den Kochbuchnamen flexibel anordnen. Lange Namen müssen umbrechen dürfen und dürfen nicht abgeschnitten werden.

---

## 4. Grundstile – Rangfolge der fünf Stile

Hier bewerte ich bewusst die Gestaltung und nicht erneut das identische Funktionskonzept der Startseite.

| Rang | Stil | Stärken | Schwächen | Generik / Ähnlichkeit |
|---:|---|---|---|---|
| **1** | **Stil 1** | Prägnante Typografie, hoher Kontrast, Abrisskante, klare Aktionsfarbe, glaubwürdige Papiermetapher | Teilweise zu technisch, zu viele Versalien und kleine Beschriftungen | Niedrige KI-Generik, aber im Grundstil noch relativ nah an M |
| **2** | **Stil 5** | Freundlicher, redaktioneller Charakter; Serifenschrift und Papierlinien passen zu einem Rezeptheft | Kleine Serifenschrift und feine Linien können im Küchenbetrieb leiden | Eigenständiger als 4, teilweise ähnlich klassischen digitalen Notizbüchern |
| **3** | **Stil 4** | Sehr sachlich, übersichtlich, verständliche Hierarchie | Kühl, funktional, wenig emotional; Hintergrundraster erzeugt Unruhe | Erinnert stark an allgemeine Produktivitäts- und Planungs-Apps |
| **4** | **Stil 3** | Hoher Wiedererkennungswert, freundlich, starke Konturen | Dicke Rahmen und sehr kräftige Schrift verbrauchen Fläche; bereits sichtbare Textkürzung | Trendhafte Retro-/Neo-Brutalismus-Gestaltung |
| **5** | **Stil 2** | Auffällig, kontrastreich, gute Grundlage für einen dunklen Kochmodus | Sehr breite Überschriften, viel dunkle Kartenfläche, Orange als dominanter Akzent, geringe Informationsdichte | Wirkt am stärksten wie ein austauschbares Dashboard-Design |

### Stil 1 – Klare Empfehlung

Der Stil hat als einziger eine wirklich durchgängige Verbindung zwischen **Produktname, Inhalt und visueller Metapher**.

- Rezeptheft → Papier.
- Zutaten → gesetzte Mengen- und Textspalten.
- Einkauf → Kassenbon.
- Wochenplanung → Kalenderstreifen.
- Quelle → Stempel.
- Rezept hinzufügen → rotes Register.

Das ist ein belastbares Gestaltungssystem und nicht bloß eine Farbpalette.

Allerdings wirkt Stil 1 stellenweise stärker wie ein industrielles Warenwirtschaftssystem als wie eine App für Menschen, die gerne kochen. Die technische Wirkung sollte durch normale Schreibweise bei Rezeptnamen und etwas ruhigere Fließtexte abgemildert werden.

### Stil 5 – Ernst zu nehmender Herausforderer

Stil 5 transportiert das Gefühl eines persönlichen Rezeptbuchs besser. Besonders für eine langfristig gepflegte private Sammlung ist das attraktiv.

Der linke Randstrich und die Serifenschrift schaffen einen redaktionellen Charakter, ohne sich auf die üblichen kulinarischen Farben zu verlassen.

Ich würde einzelne Elemente von Stil 5 als Gegenentwurf testen. Ich würde jedoch nicht einfach Stil 1 und Stil 5 vollständig vermischen. Das könnte die Klarheit beider Richtungen zerstören.

### Stil 4 – Gut, aber austauschbar

Der offensichtlichste Kandidat für eine technisch saubere, aber wenig erinnerungswürdige App.

Ein Nutzer könnte diese Oberfläche ebenso gut bei einem Haushaltsplaner, einer Aufgabenverwaltung oder einer Tabellen-App antreffen. Das ist für die Bedienbarkeit nicht unbedingt schlecht, aber für eine zahlungspflichtige Verbrauchermarke schwach.

### Stil 3 – Auffällig, aber gestalterisch überaktiv

Die schweren Konturen, die versetzten Schatten und die markante Schrift wirken absichtlich gestaltet. Gleichzeitig konkurrieren zu viele Elemente um Aufmerksamkeit.

Bereits im gezeigten deutschen Beispiel ist „Tomaten (Dos...“ abgeschnitten. Das ist ein konkretes Warnsignal für die geplanten acht Sprachen.

### Stil 2 – Als Hauptstil nicht empfehlenswert

Erinnert mich gestalterisch eher an Fitness-, Finanz- oder Leistungs-Dashboards als an ein persönliches Rezeptheft.

Der dunkle Modus selbst ist nicht das Problem. Problematisch ist die Kombination aus dunklen abgerundeten Karten, breiter Displayschrift, orangefarbenen Bedienelementen und vielen kleinen Statusinformationen.

**Als spezieller Kochmodus kann eine dunkle Darstellung hervorragend funktionieren. Als durchgehende Produktidentität würde ich sie hier nicht wählen.**

### Welche Stile sind einander zu ähnlich?

| Kombination | Einschätzung |
|---|---|
| 1 und 4 | Sehr ähnliche Grundgeometrie und Informationsarchitektur. Blau und Raster allein schaffen keine neue Produktidentität. |
| 4 und 5 | Eng verwandte helle, papierartige Produktivitätsoberflächen. Stil 5 besitzt durch Schrift und Randlinie mehr Charakter. |
| 2 und 3 | Trotz stark unterschiedlicher Farben ähnliche Dominanz großer typografischer Akzente und gerundeter Flächen. |
| 1 und 5 | Verwandte Papiermetapher, aber hinreichend unterschiedliche Markenwirkung. |

**Empfehlung:** Stil 1 weiterentwickeln. Stil 5 als echte alternative Markenrichtung behalten. Stile 2–4 nicht parallel weiterverfolgen.

---

## 5. Graustufen-Bilder – Marktführer und wahrgenommene Ähnlichkeit

Die Zuordnung des Marktführers lässt sich durch den Vergleich mit den farbigen Vorlagen sicher bestimmen. Die erwartete Nutzerwahrnehmung ist hingegen eine Einschätzung, kein empirischer Nachweis.

Ich unterscheide dabei:

- **Dieselbe App:** wirkt wie ein anderer Zustand oder ein Redesign desselben Produkts.
- **Eine Kopie:** erkennbar andere Ausführung, aber auffällig übernommenes Grundgerüst.
- **Eine klar andere App:** eigenständige visuelle und strukturelle Identität.

| Bildschirm | Marktführer | Entwurf | Erwartete Wahrnehmung | Begründung |
|---|---|---|---|---|
| Start | **X** | Y = 1C | **Eine klar andere App** | Bilderraster und Suche gegenüber Wochenstreifen, Rezeptbon und Einkaufsauszug |
| Speichern | **X** | Y = 2B | **Eine klar andere App** | Gleichförmige Quellenliste gegenüber kontextbezogenem Linkimport und Kontingent |
| Prüfen | **Y** | X = 3A | **Eine klar andere App** | Große Bildfläche gegenüber Prüfbeleg mit Fehlerblock und Mengenstruktur |
| Rezept | **X** | Y = 4C | **Eine klar andere App** | Bilddominanz und Nährwertfelder gegenüber Portionssteuerung und Zutatenbeleg |
| Kochmodus | **X** | Y = 5A | **Eine Kopie** | Gleiche grundlegende Leserichtung, Fortschritt oben, Schritt und Zutaten in der Mitte, Navigation unten |
| Wochenplan | **X** | Y = 6B | **Eine klar andere App** | Wiederholte Tagesabschnitte mit Fotos gegenüber kompaktem Wochenregister mit Einkaufsverknüpfung |
| Einkauf | **X** | Y = 7A | **Eine Kopie** | Sehr ähnliche Überschrift, identischer Umschalter, vergleichbare Kategorien und Abhakliste |
| Kochbücher | **Y** | X = 8C | **Eine klar andere App** | Fotokacheln gegenüber typografischem Sammlungsverzeichnis |

### Besonders kritisch: Kochmodus

Die Kochmodi sind keine pixelgenauen Kopien. Die Verbesserung gegenüber M ist sogar deutlich sichtbar.

Trotzdem würde ich die beiden Ansichten ohne die Farben als eng verwandt beurteilen. Die Nummernleiste ersetzt im Wesentlichen die Fortschrittsbalken, die beschrifteten unteren Knöpfe ersetzen die Pfeile.

Das ist noch keine grundlegend anders gedachte Oberfläche.

### Besonders kritisch: Einkaufsliste

Hier ist die Nähe am stärksten.

Wenn ich bei beiden Bildern die Texte leicht unscharf betrachte, bleiben nahezu dieselben großen Formen erhalten:

1. Überschrift.
2. Zweigeteilter Umschalter.
3. Warengruppen.
4. Vertikale Abhakliste.
5. Schwarze untere Navigation.

Die eigenständige Mengenberechnung ist fachlich wertvoll, verändert aber den ersten visuellen Eindruck nicht ausreichend.

### Gesamtergebnis der Graustufenprüfung

| Wahrnehmung | Paare |
|---|---:|
| Dieselbe App | 0 von 8 |
| Eine Kopie | 2 von 8 |
| Eine klar andere App | 6 von 8 |

Das ist meine Einschätzung für die vorliegenden Paare, keine vorhergesagte Nutzerquote.

**Übergreifender Schwachpunkt:** Die schwarze untere Navigation mit fünf Positionen, mittigem Plus, ähnlichen Symbolen und weitgehend gleicher Beschriftung erzeugt auf mehreren Seiten unnötig viel Verwandtschaft mit M.

Ein rechteckiges statt eines runden Pluszeichens reicht als Unterscheidung nicht aus.

Ich würde die vertrauten Navigationsziele beibehalten, aber die gesamte untere Navigation in der eigenen Register- und Papierlogik neu gestalten. Ein solcher Eingriff könnte den wahrgenommenen Abstand auf mehreren Seiten gleichzeitig verbessern.

---

## 6. Gesamturteil

### Wirkt die App wie mit KI-Standard gebaut oder wie von einer Design-Agentur gestaltet?

**Mein Urteil: deutlich näher an einer bewusst gestalteten Agenturarbeit als an einer typischen KI-Standard-App – allerdings noch keine durchgehend ausgereifte Agenturarbeit.**

Als rein subjektive Einordnung:

| Dimension | Einschätzung |
|---|---|
| Eigenständige Art Direction | 8/10 |
| Konsistenz der Gestaltung | 8/10 |
| Markencharakter | 7/10 |
| Funktionale Detailgestaltung | 7/10 |
| Alltagstauglichkeit in der Küche | 7/10 |
| Barrierefreiheit und Lokalisierungsrobustheit | 5/10 |
| Abstand zur gezeigten Konkurrenz | 7/10 |
| Gesamtwirkung | **7/10** |

Diese Bewertung ist eine qualitative Einschätzung, keine weitere gewichtete Berechnung aus den Einzelnoten.

### Was für eine professionelle Gestaltung spricht

1. **Erkennbares Gestaltungskonzept.** Papier, Register, Abrisskanten, Belege, Stempel und typografische Mengenangaben bilden eine zusammenhängende visuelle Sprache.
2. **Funktional begründete Gestaltung.** Besonders die Gegenüberstellung von erkannten und unsicheren Zutaten sowie die Zusammenfassung beim Einkauf zeigen Produktverständnis.
3. **Verzicht auf dekorative Standardmuster.** Keine beliebigen Verläufe, keine omnipräsenten Schattenkarten, keine künstliche Personalisierung.
4. **Unterschiedliche Lösungen für unterschiedliche Aufgaben.** Der Import muss nicht aussehen wie der Wochenplan und der Kochmodus nicht wie die Sammlung. Das ist richtig.
5. **Glaubwürdiges Differenzierungspotenzial.** Fehlertransparenz und nachvollziehbare Zutatenaggregation sind mehr als kosmetische Abweichungen.

### Was noch nach einem generierten Designkonzept wirkt

1. **Zu viel typografische Inszenierung.** Versalien, Monospace-Anmutung und kleine technische Beschriftungen werden stellenweise um ihrer selbst willen eingesetzt.
2. **Zu viele perfekte Beispieldaten.** Kurze Rezeptnamen, überschaubare Zutatenmengen, ein einziger Importfehler und sauber passende Texte. Die Wirklichkeit wird wesentlich unordentlicher sein.
3. **Zu wenig sichtbare Ausnahmezustände.** Leere Sammlung, fehlgeschlagener Import, nicht erreichbare Quelle, unvollständiges Rezept und problematische Mengenumrechnung sind gestalterisch noch nicht gelöst.
4. **Uneinheitliche Produktversprechen.** „Alles bleibt auf dem Gerät“ steht einem optisch kontobezogenen Profilsymbol gegenüber. Verschiedene Importvarianten kommunizieren unterschiedliche Zugangs- und Kostenmodelle.
5. **Teilweise Design vor Gebrauchswert.** Das Regal mit gedrehten Buchrücken, der schmale Wochenkalender und die doppelte Rezeptspalte sind typische Beispiele.

Professionelles Design zeigt sich nicht hauptsächlich darin, dass die acht idealen Bildschirmfotos gut aussehen. Es zeigt sich darin, dass das System auch mit schlechten Importen, langen Texten, großen Schriften und unvollständigen Daten gut funktioniert.

### Die zwei stärksten eigenen Markenzeichen auf der Startseite

Bezogen auf **Startseite C in Stil 1**:

#### 1. Der Rezept- und Einkaufsbon mit Abrisskante

**Das stärkste vorhandene Markenzeichen.**

Die Kombination aus:

- weißem Papier,
- gezackter Unterkante,
- gestrichelten Trennlinien,
- typografisch ausgerichteten Mengen,
- kompakten Herkunfts- und Statusstempeln

hat eine nachvollziehbare Verbindung zu Küche, Rezeptzetteln und Einkauf.

Die Abrisskante allein ist nicht besonders originell. Die konsequente Verbindung mit der fachlichen Darstellung macht sie interessant.

**Empfehlung:** Als wiederkehrendes Markenelement an drei bis vier inhaltlich passenden Stellen einsetzen – nicht wahllos auf jeder Fläche.

#### 2. Der kompakte Wochenstreifen als persönliches Küchenregister

Die sieben Tagesfelder mit Datum, aktueller Markierung, Belegungsinformation und kleinen Rezeptvorschauen sind ein guter zweiter Wiedererkennungspunkt.

Der Streifen beantwortet unmittelbar die Frage: **Was essen wir diese Woche?**

Er ist funktionaler als ein gewöhnlicher dekorativer Startkopf und passt zur Heftmetapher.

**Einschränkung:** Als eigenständiges Markenzeichen ist er noch nicht stark genug. Kalenderstreifen sind ein bekanntes Muster. Seine konkrete grafische Ausführung muss deshalb gemeinsam mit dem Rezeptbon und der Typografie unverwechselbarer werden. Mit echten Rezeptfotos statt der farbigen Platzhalter muss die Wirkung erneut geprüft werden.

### Abschließende Entscheidung

| Bereich | Empfehlung |
|---|---|
| Grundstil | **Stil 1 weiterentwickeln** |
| Startseite | **1C** |
| Rezept speichern | **2B** |
| Import prüfen | **3A** |
| Rezeptansicht | **4C** |
| Kochmodus | **5B, zusätzlich 5A überarbeiten** |
| Wochenplan | **6B** |
| Einkaufsliste | **7D formal, 7A als überarbeitete Produktlösung bevorzugen** |
| Kochbücher | **8C** |
| Untere Navigation | Eigenständiger gestalten |
| Hauptmarkenzeichen | Rezeptbon und Wochenregister |

**Mein Schlussurteil:** Die Entwurfsrichtung ist gut genug, um weiterentwickelt zu werden. Ich würde sie nicht verwerfen und auch keinen komplett neuen Stil suchen. Ich würde sie aber in diesem Zustand noch nicht zur vollständigen Umsetzung freigeben.

Der größte verbleibende Fehler wäre, jetzt weitere dekorative Originalität hinzuzufügen, statt die bestehenden funktionalen Schwächen zu beseitigen.

Die App sollte am Ende nicht deshalb eigenständig wirken, weil sie anders aussieht als ReciMe, sondern weil sie ein erkennbar anderes Produktversprechen überzeugend einlöst: **ein privates, zuverlässiges Rezeptheft, das aus gesammelten Rezepten einen tatsächlich benutzbaren Wochenplan und einen nachvollziehbaren gemeinsamen Einkauf macht.**
