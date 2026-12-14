# Gegenlesen: frage-design-rezepte-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-8.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-stile.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-2.jpg · geschätzte Kosten: 0.71 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Design-Prüfung „Rezeptheft – Rezepte & Wochenplan“

**Gesamteindruck vorab:** Die Entwürfe sind deutlich eigenständiger als der Durchschnitt generischer Abo-App-Entwürfe. Insbesondere die Kombination aus Wochenplanung, Kassenbon-Ästhetik und nachvollziehbarer Zutatenaggregation hat Potenzial für eine eigene Designsprache. Allerdings ist der Abstand zum Marktführer an einigen Stellen geringer, als die auffällige Gestaltung zunächst vermuten lässt.

Mein größter Einwand: **Die bisherigen Entwürfe optimieren stellenweise stärker auf gestalterische Eigenständigkeit als auf die tatsächliche Benutzung in einer Küche.** Besonders die kleine Typografie, die zahlreichen Versalien und einige überambitionierte Darstellungsformen sind problematisch.

### Bewertungsgrundlage

- **Sicher:** Auf den gelieferten Bildern sichtbare Elemente, Texte, Anordnungen, Unterschiede und die rechnerischen Ergebnisse der Gewichtung.
- **Aus dem Gedächtnis:** Allgemeine iOS-Designkonventionen, Erfahrungen mit Bedienbarkeit, Barrierefreiheit, Lokalisierung und typischen App-Abläufen. Keine aktuelle externe Überprüfung vorgenommen.
- **Geschätzt:** Sämtliche qualitativen Punktbewertungen, Sperrentscheidungen, erwartete Nutzerreaktionen und Einschätzungen der gestalterischen Eigenständigkeit.
- **Nicht überprüfbar:** Tatsächliche Schriftgrößen in Punkten, Berührungsflächen, Dynamic-Type-Verhalten, Animationen, technische Importqualität und die Wirkung mit echten Rezeptfotos.

Ich bewerte ausdrücklich die gelieferte Nachzeichnung M, nicht eine extern überprüfte aktuelle Version von ReciMe. Die einheitliche Gestaltung von M und A–D erschwert insbesondere die Beurteilung des visuellen Abstands.

---

# 1. Bewertung aller acht Bildschirme und Varianten

## Bewertungsmaßstab

| Kriterium | Gewicht | Bedeutung |
|---|---:|---|
| A | 25 % | Hauptaufgabe schnell erledigt |
| B | 20 % | Lesbarkeit im tatsächlichen Einsatz |
| C | 15 % | Ehrlichkeit und Vertrauenswürdigkeit |
| D | 10 % | Vertrautheit des Ablaufs |
| E | 20 % | Gestalterische Eigenständigkeit |
| F | 10 % | Baubarkeit und Robustheit |

**Berechnung:** `0,25 A + 0,20 B + 0,15 C + 0,10 D + 0,20 E + 0,10 F`

5 = ausgezeichnet, 4 = gut, 3 = brauchbar mit Schwächen, 2 = problematisch, 1 = grundlegender Mangel.

Die Sperrregeln aus Aufgabe 2 sind bereits in die Tabellen integriert. Ihre genaue Auslegung und die Grenzfälle erläutere ich anschließend.

**Legende KI-Muster:**

- **U:** wiederkehrendes Schema aus Titel und grauem Untertitel
- **G:** schematisch gleichförmige Abstände und Wiederholungen
- **–:** kein eindeutig erkennbares verbotenes Muster

Eine normale Zutatenliste mit gleich hohen Zeilen ist für sich genommen noch kein KI-Muster.

## 1.1 Startseite – rezepte-1.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 3 | 2 | 4 | 4 | 4 | 2 | 3,15 | 2/6 | 3/6 | 1 – U | Nein |
| B | 4 | 5 | 4 | 3 | 3 | 4 | 3,90 | 4/6 | 4/6 | 0 – | Ja |
| **C** | **4** | **3** | **5** | **4** | **5** | **3** | **4,05** | **4/6** | **5/6** | **0 –** | **Ja** |
| D | 2 | 4 | 3 | 2 | 4 | 4 | 3,15 | 4/6 | 5/6 | 0 – | Ja |

- **A:** Die seitlichen Register sind originell, aber unbequem zu lesen und schlecht lokalisierbar. Die Rezepte wirken wie Einträge in einer Verwaltungssoftware. Die Suche des Marktführers entfällt ersatzlos.
- **B:** Die unmittelbar verständlichste Startseite. Große Schrift, klares Foto, klarer Einstieg. Allerdings dominiert „Heute Abend“ selbst dann, wenn der Nutzer morgens lediglich ein Rezept speichern oder suchen möchte.
- **C:** Die beste Darstellung des gesamten Produktversprechens. Woche, heutiges Gericht, zusammengezählte Zutaten und gespeicherte Rezepte ergeben eine nachvollziehbare Einheit. Zu viele Informationen werden allerdings sehr klein dargestellt.
- **D:** Verkauft die App als Einkaufsliste statt als Rezept-App. Die riesige 14 ist visuell eindrucksvoll, aber nicht automatisch die wichtigste Information des Tages.

**Kritischer gemeinsamer Fehler:** Keine der vier eigenen Varianten bietet eine unmittelbar erkennbare allgemeine Rezeptsuche auf der Startseite. Für eine App, deren erste Kernfunktion das Sammeln von Rezepten ist, ist das eine erhebliche Schwäche.

---

## 1.2 Rezept speichern – rezepte-2.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 3 | 4 | 3 | 4 | 3 | 4 | 3,40 | 4/6 | 3/6 | 0 – | Ja |
| **B** | **5** | **4** | **4** | **5** | **4** | **3** | **4,25** | **4/6** | **5/6** | **1 – U** | **Ja** |
| C | 3 | 3 | 3 | 3 | 4 | 2 | 3,10 | 4/6 | 4/6 | 0 – | Ja |
| D | 4 | 3 | 3 | 3 | 4 | 2 | 3,35 | 4/6 | 4/6 | 1 – U | Ja |

- **A:** Erklärt den Vorgang, bevor der Nutzer überhaupt etwas tun kann. Für die erste Benutzung brauchbar, für die fünfzigste unnötig. „So geht es am schnellsten“ ist fragwürdig, wenn direktes Teilen an die App möglich ist.
- **B:** Ein bereits erkannter Link wird zur unmittelbar ausführbaren Hauptaktion. Das ist die einzige Variante, die den aktuellen Nutzungskontext wirklich ausnutzt. Auch die Kennzeichnung kostenloser und kostenpflichtiger Funktionen ist grundsätzlich positiv.
- **C:** Instagram, TikTok, Webseite und YouTube sind Quellen, keine grundsätzlich unterschiedlichen Eingabemethoden. Der Nutzer soll eine Klassifikation vornehmen, die die App vielfach selbst übernehmen könnte.
- **D:** Die zwei großen Flächen sind gut erreichbar. Aber ein Bildschirmfoto zu importieren und eine Kochbuchseite zu fotografieren sind unterschiedliche Vorgänge. „Fotografieren“ ist dafür keine saubere Sammelbezeichnung.

**Zum Abo:** B ist am ehrlichsten angelegt, aber „PLUS“, „FREI“ und „3 von 5 frei“ erklären noch nicht ausreichend, welche Aktion tatsächlich ein Importkontingent verbraucht. Das muss vor der jeweiligen Aktion eindeutig sein.

---

## 1.3 Rezept nach Import prüfen – rezepte-3.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| **A** | **5** | **3** | **3** | **5** | **5** | **3** | **4,10** | **4/6** | **4/6** | **0 –** | **Ja** |
| B | 3 | 4 | 3 | 4 | 4 | 4 | 3,60 | 3/6 | 4/6 | 0 – | Nein |
| C | 4 | 2 | 5 | 3 | 5 | 2 | 3,65 | 3/6 | 4/6 | 0 – | Nein |
| D | 4 | 5 | 2 | 3 | 5 | 4 | 4,00 | 3/6 | 4/6 | 0 – | Nein |

- **A:** Das stärkste Gesamtkonzept. Problematische Stellen werden hervorgehoben, die übrigen Zutaten bleiben sichtbar, und das Einsortieren ist integriert.
- **B:** Die linierte Karteikarte passt ausgezeichnet zum Namen Rezeptheft. Funktional ist sie aber zu passiv. „Einsortieren“ lässt insbesondere die Frage offen, ob das Rezept bereits gespeichert wurde.
- **C:** Der beste Ansatz für Nachvollziehbarkeit. Original und Ergebnis nebeneinander zu zeigen, ist insbesondere bei Übersetzungen wertvoll. Auf kleinen Geräten wird diese Darstellung jedoch schnell unleserlich.
- **D:** Konzentriert sich vorbildlich auf eine einzelne Entscheidung. Aber die angebotenen **100 g Feta stehen nicht im Originaltext**. Eine solche scheinpräzise Zahl ist ausgesprochen riskant für das Vertrauen in die App.

**Grundsätzlicher fachlicher Fehler:** „Etwas Feta nach Geschmack“ ist nicht notwendigerweise ein Erkennungsfehler. Das kann eine vollständig und korrekt erkannte Rezeptangabe sein. Die App muss zwischen *unsicher erkannt* und *nicht numerisch zusammenzählbar* unterscheiden.

Auch „10/11 sicher“ ist nur dann vertretbar, wenn die zugrunde liegende Erkennung diese Aussage tatsächlich zuverlässig tragen kann.

---

## 1.4 Rezept-Ansicht – rezepte-4.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 3 | 2 | 4 | 3 | 4 | 1 | 2,95 | 3/6 | 5/6 | 0 – | Nein |
| B | 4 | 4 | 4 | 3 | 4 | 4 | 3,90 | 3/6 | 4/6 | 0 – | Nein |
| **C** | **5** | **4** | **4** | **5** | **5** | **3** | **4,45** | **4/6** | **5/6** | **0 –** | **Ja** |
| D | 3 | 4 | 3 | 4 | 4 | 3 | 3,50 | 2/6 | 2/6 | 0 – | Nein |

- **A:** Zutaten und Arbeitsschritte nebeneinander sind auf Papier oder einem iPad attraktiv. Auf dem iPhone ist diese Lösung zu eng. Lange Zutatenbezeichnungen und größere Schrift werden die Darstellung schnell zerstören.
- **B:** Zutaten direkt beim zugehörigen Schritt sind ein echter funktionaler Vorteil. Vor dem Kochen möchte ich allerdings häufig alle Zutaten auf einmal überprüfen. Dafür fehlt ein sichtbarer Einstieg.
- **C:** Die mit Abstand rundeste Rezept-Ansicht. Portionen verändern, Zutaten prüfen, Zubereitung ansehen und anschließend planen oder kochen – die Aufgaben sind sinnvoll angeordnet.
- **D:** Der rote, leicht schräge Titelstreifen ist ein gutes Gestaltungselement. Die grundlegende Architektur bleibt trotzdem sehr nah an M. Zudem fehlt eine sichtbare Zubereitungsübersicht.

**Besonders positiv bei C:** Die Grafik wird der eigentlichen Aufgabe untergeordnet. Das ist für ein bereits gespeichertes Rezept sinnvoll.

**Aber:** Die App darf bei Einheitenumrechnungen keine universelle Genauigkeit vortäuschen. Gramm und Volumen sind nicht bei jeder Zutat ohne weitere Informationen ineinander umrechenbar.

---

## 1.5 Kochmodus – rezepte-5.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 5 | 5 | 5 | 5 | 4 | 3 | **4,60** | 3/6 | 4/6 | 0 – | Nein |
| **B** | **5** | **5** | **4** | **4** | **4** | **4** | **4,45** | **4/6** | **3/6** | **0 –** | **Ja** |
| C | 3 | 3 | 4 | 3 | 4 | 3 | 3,35 | 4/6 | 5/6 | 0 – | Ja |
| D | 3 | 3 | 4 | 2 | 4 | 3 | 3,25 | 3/6 | 5/6 | 0 – | Nein |

- **A:** Funktional die beste Variante. Große Schrift, direkt erkennbare Zutatenmenge, nächster Schritt und zwei große Navigationstasten. Besteht bei mir trotzdem die visuelle Abstandssperre nicht.
- **B:** Hervorragende Konzentration auf den aktuellen Arbeitsschritt. Die sehr großen unteren Bedienflächen sind in der Küche wertvoll. Die Beschriftungen selbst könnten allerdings erheblich größer sein. Eine sichtbare Möglichkeit zum Verlassen fehlt.
- **C:** Verwechselt Zutatenvorbereitung mit dem eigentlichen Kochen. Die Zutatencheckliste nimmt gerade dort Platz weg, wo die Anweisung möglichst gut lesbar sein sollte.
- **D:** Checklisten sind für Überblick und Vorbereitung gut. Während des Kochens entstehen zu viele kleine Ziele, und die abgeschlossenen beziehungsweise zukünftigen Schritte konkurrieren mit dem aktuellen.

**Entscheidender Robustheitsfehler bei A:** Die nummerierte Leiste funktioniert im Beispiel mit fünf Schritten. Bei einem Rezept mit 17 Schritten kann sie nicht unverändert bestehen bleiben.

**Mein Urteil:** B ist der regelkonforme Sieger. A ist der bessere funktionale Ausgangspunkt für die Weiterentwicklung von B.

---

## 1.6 Wochenplan – rezepte-6.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 2 | 1 | 3 | 2 | 4 | 1 | 2,25 | 4/6 | 5/6 | 0 – | Ja |
| **B** | **5** | **4** | **4** | **5** | **4** | **3** | **4,25** | **4/6** | **3/6** | **0 –** | **Ja** |
| C | 3 | 4 | 4 | 4 | 3 | 4 | 3,55 | 4/6 | 3/6 | 0 – | Ja |
| D | 4 | 5 | 3 | 3 | 3 | 5 | 3,85 | 3/6 | 3/6 | 0 – | Nein |

- **A:** Sieht aus der Entfernung nach einer vollständigen Wochenplanung aus. Tatsächlich muss man die Rezepte einzeln öffnen, um sie zu identifizieren. Die Farbfelder beziehungsweise kleinen Bildausschnitte reichen nicht. Die Erklärung der Zeilen unterhalb der Matrix ist ein Warnsignal.
- **B:** Beste Verbindung aus Wochenübersicht, konkreten Gerichten, freien Zeitfenstern und resultierender Einkaufsliste. Zeigt unmittelbar, wozu das Planen gut ist.
- **C:** Angenehm ruhig, aber die Zeitleiste kostet Platz. Es sind weder sieben Tage noch eine eindeutige Navigation zwischen Wochen sichtbar.
- **D:** Extrem effizient für Menschen, die hauptsächlich Abendessen planen. Die Beschränkung könnte als einstellbare Ansicht sinnvoll sein. Als vollständiger Wochenplan ist sie zu eingeschränkt.

**B ist ein wichtiger Produktbildschirm:** Die Verbindung „sechs Rezepte → gleiche Zutaten zusammengezählt → Einkaufsliste“ vermittelt den Mehrwert besser als eine abstrakte Beschreibung der Funktion.

---

## 1.7 Einkaufsliste – rezepte-7.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 5 | 4 | 5 | 5 | 4 | 3 | **4,40** | 3/6 | 2/6 | 1 – U | Nein |
| B | 2 | 4 | 4 | 5 | 2 | 4 | 3,20 | 2/6 | 1/6 | 0 – | Nein |
| C | 4 | 3 | 3 | 2 | 4 | 3 | 3,35 | 4/6 | 4/6 | 0 – | Ja |
| **D** | **3** | **5** | **4** | **2** | **5** | **4** | **3,95** | **4/6** | **4/6** | **0 –** | **Ja** |

- **A:** Die beste Einkaufsliste der gesamten Vorlage. Zusammengezählte Mengen, Herkunft, offene Unsicherheiten, eigene Einträge und ausgeblendete Vorräte. Das ist funktional deutlich besser als M. Die grundlegende Bildschirmarchitektur ist jedoch zu ähnlich.
- **B:** Das Produkt verliert seinen entscheidenden Vorteil. Statt drei Zitronen zu sehen, muss der Nutzer wieder einzelne Rezeptmengen im Kopf addieren. Als zusätzliche Rezeptansicht sinnvoll, als Standardansicht falsch.
- **C:** Eigenständig und kompakt, aber die unterschiedlich breiten Schaltflächen führen zu unruhigen Blickbewegungen. Es ist außerdem nicht unmittelbar klar, wie abgeschlossene Einträge aussehen oder wie sie zurückgeholt werden.
- **D:** Der große aktuelle Artikel ist im Supermarkt hervorragend lesbar. Problematisch ist die implizite Annahme, dass der Nutzer die Artikel in einer festen Reihenfolge einsammelt.

**Hier widerspreche ich ausdrücklich der Konsequenz der Sperrregeln:** D gewinnt formal. Ich würde D trotzdem nicht als alleinige Einkaufsliste veröffentlichen.

Im Supermarkt muss man häufig mehrere Artikel gleichzeitig überblicken, einen Eintrag überspringen oder am Ende des Gangs zurückgehen. Eine einzelne dominierende Position darf die Gesamtübersicht nicht verdrängen.

---

## 1.8 Kochbücher und Sammlungen – rezepte-8.jpg

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|---|
| A | 3 | 4 | 4 | 3 | 4 | 4 | 3,65 | 2/6 | 3/6 | 0 – | Nein |
| B | 3 | 4 | 4 | 3 | 3 | 2 | 3,25 | 3/6 | 5/6 | 1 – U | Nein |
| **C** | **5** | **4** | **5** | **5** | **4** | **4** | **4,50** | **4/6** | **4/6** | **1 – U** | **Ja** |
| D | 2 | 1 | 4 | 2 | 5 | 1 | 2,60 | 3/6 | 4/6 | 0 – | Nein |

- **A:** Der Karteikasten ist konzeptionell passend. Allerdings fehlen eine unmittelbar sichtbare Suche und eine gut erkennbare Möglichkeit, ein neues Kochbuch anzulegen.
- **B:** Geeignet für drei Sammlungen. Bei zwölf oder zwanzig Sammlungen wird die horizontale Navigation mühsam. Das Problem verschärft sich bei langen Namen und Übersetzungen.
- **C:** Suche nach Titel oder Zutat, „Alle Rezepte“, Anzahl der enthaltenen Rezepte, letzter Eintrag und verständliches Anlegen einer Sammlung. Funktional die ausgereifteste Variante.
- **D:** Die Buchrücken sind eine ausgesprochen gute Illustration und eine ausgesprochen schlechte Hauptnavigation. Gedrehte Schrift, unterschiedliche Höhen und lange Sammlungsnamen machen die Benutzung unnötig schwer.

**Positiv bei C:** „Ein Rezept kann in mehreren Kochbüchern stehen“ erklärt eine wichtige Produkteigenschaft verständlich. Das ist nützlicher als dekorative Mikrotexte oder eine allgemeine Begrüßung.

---

# 2. Sperrregeln

## 2.1 Auslegung

Ich habe bewusst streng gezählt. Ein anderer Inhalt ist nicht automatisch eine andere Bildschirmarchitektur. Und ein eckiger statt eines runden Plusknopfes ist nicht automatisch ein neues Symbolsystem.

### Sichtbarer Abstand

| Kürzel | Merkmal | Wann ich einen Unterschied anrechne |
|---|---|---|
| P | Farbwelt | Erkennbar andere dominante Farbgestaltung, nicht lediglich mehr oder weniger Rot |
| T | Schrift | Andere prägende Schriftgestaltung, nicht nur größere oder fettere Texte |
| F | Formen | Andere prägende Flächen, Konturen, Register, Bonkanten oder Bedienelementformen |
| S | Symbole | Veränderte Handlungs- oder Statuszeichen beziehungsweise Ersatz eines ganzen Symbolsystems |
| E | Startanordnung | Anderer Aufbau des ersten inhaltlichen Bildschirmbereichs |
| W | Wortwahl | Andere prägende Sprache und Handlungsbezeichnungen, nicht bloß andere Rezeptnamen |

### Abstand des Aufbaus

| Kürzel | Merkmal |
|---|---|
| a | Hauptelement |
| b | Anordnung |
| c | Diagramm- beziehungsweise Darstellungsart |
| d | Lage oder Form der Hauptknöpfe |
| e | Gruppierung oder Menge |
| f | Aufteilung der Inhalte auf Ansichten oder Bildschirme |

Nicht sichtbare Folgebildschirme rechne ich nicht als Unterschied an. Ebenso wenig unterstelle ich, dass ein fehlendes Bedienelement lediglich außerhalb des Bildausschnitts liegt.

## 2.2 Nachweis der gezählten Unterschiede

Je Zelle: **sichtbare Unterschiede / Aufbauunterschiede**. Die Kürzel beziehen sich auf die beiden vorherigen Tabellen.

| Bildschirm | A | B | C | D |
|---|---|---|---|---|
| 1 Start | FE / abe | FSEW / abde | FSEW / abcde | FSEW / abcde |
| 2 Speichern | FSEW / abe | FSEW / abcde | FSEW / abde | FSEW / abde |
| 3 Prüfen | FSEW / abde | FEW / abde | FEW / abde | FEW / abde |
| 4 Rezept | FEW / abdef | SEW / abef | FSEW / abdef | FW / de |
| 5 Kochmodus | FSW / bcde | PFEW / cde | FSEW / abcde | FSE / abcde |
| 6 Wochenplan | FSEW / abcde | FSEW / bde | FSEW / bcd | FEW / bde |
| 7 Einkauf | FSW / de | FS / e | FSEW / abde | FSEW / abde |
| 8 Kochbücher | FE / abe | FEW / abdef | FSEW / abde | FEW / abde |

**Ergebnis: 16 von 32 Varianten bestehen alle drei Sperren nach meiner Auslegung.**

Dabei sind die vier Punkte beim sichtbaren Abstand mehrfach knapp erreicht. Da die Grundschrift und Farbwelt in den Vorlagen absichtlich weitgehend identisch sind, müssen fast alle verbleibenden Merkmale verändert sein.

### Wichtigste Grenzfälle

| Variante | Entscheidung | Begründung |
|---|---|---|
| 1C | Knapp bestanden | Wochenstatus, Bonformen, neuer Einstieg und andere Aufgabenbezeichnungen tragen den Abstand. Farbwelt und Schrift tragen ihn nicht. |
| 3D | Knapp gescheitert | Erstaunlich eigenständiger Ablauf, aber kaum eigenständige Symbolik. Die visuelle Sperre ist hier strenger als der tatsächliche Gesamteindruck. |
| 4D | Gescheitert | Großes Foto, Titel, Metadaten, Zutatenliste, Hauptaktion unten: der Grundaufbau von M bleibt erhalten. |
| 5A | Gescheitert | Schließen, Fortschritt, aktueller Schritt, Zutaten und Navigation erscheinen in praktisch derselben Reihenfolge wie bei M. |
| 5B | Knapp bestanden | Der kontrastreiche Vollbildmodus und die zweigeteilte untere Bedienfläche schaffen den notwendigen Abstand. |
| 6B | Knapp bestanden | Der zusätzliche Einkaufsbezug und die Datumsspalte unterscheiden die Darstellung, die chronologische Liste bleibt vertraut. |
| 7A | Gescheitert | Überschrift, Ansichtsumschalter, Ganggruppen, Abhakfelder und Zutatenzeilen entsprechen strukturell weitgehend M. |
| 8C | Knapp bestanden | Große Sammlungszahlen, Bonliste, Suchformulierung und neuer Einstieg unterscheiden sich deutlich vom Bilderraster. |

## 2.3 KI-Muster

Die Entwürfe vermeiden die meisten ausdrücklich verbotenen Muster überzeugend.

| Verbotenes Muster | Befund |
|---|---|
| Gleich runde Karten mit weichem Schatten | In A–D nicht prägend vorhanden |
| 2×2-Kacheln mit Zahl und grauem Untertitel | Nicht vorhanden |
| Symbol im farbigen Kreis vor jeder Zeile | Bei M auf Bildschirm 2, nicht bei den eigenen Hauptvarianten |
| „Guten Morgen, …“-Kopf | Nicht vorhanden |
| Fortschrittsring als Hauptelement | Nicht vorhanden |
| Verläufe oder Glas | Nicht erkennbar |
| Emoji | Nicht vorhanden |
| Funkel-/KI-Symbole | Nicht vorhanden |
| Nur Systemschrift | Für die gezeigten Entwürfe nicht naheliegend; exakte Schriftfamilien nicht überprüfbar |
| Überall Titel und grauer Untertitel | Insbesondere 1A, 2B, 2D, 7A, 8B und 8C |
| Gleiche Abstände überall | Stellenweise gleichförmig, aber nicht eindeutig als durchgängiges Muster |
| Zentrierte Leerzustände | Nicht beurteilbar: Es wurden keine entsprechenden Zustände gezeigt |
| Creme mit Grün/Rost | Nicht vorhanden |
| Jede Seite nach derselben Schablone | Noch nicht durchgängig vorhanden; Risiko bei zu häufiger Wiederholung des Bonmotivs |

**Keine Variante scheitert allein an der KI-Muster-Sperre.**

Das bedeutet ausdrücklich nicht, dass alle Varianten gestalterisch hochwertig sind. Die Wochenmatrix 6A und das Bücherregal 8D zeigen, dass man sämtliche typischen KI-Muster vermeiden und trotzdem eine schlechte Benutzeroberfläche gestalten kann.

## 2.4 Meine Kritik an den Sperrregeln selbst

Die Regeln sind als Kontrollinstrument nützlich, aber als alleinige Freigabekriterien zu mechanisch.

Drei Probleme:

1. **Farbwelt und Schrift sind in diesem Test weitgehend kontrollierte Konstanten.** Dadurch müssen vier der vier übrigen sichtbaren Merkmale verändert werden. Das produziert teilweise künstliche Unterschiede.
2. **Eigenständigkeit kann eine schlechtere Bedienung belohnen.** Besonders offensichtlich bei der Einkaufsliste.
3. **Die Gesamtarchitektur wird zu wenig berücksichtigt.** Die untere Navigation ist bei M und den eigenen Entwürfen fast identisch: Start, Kochbücher, mittiges Plus, Plan, Einkauf. Die leicht veränderte Form des Plusknopfes beseitigt diese Ähnlichkeit nicht.

Die Regeln sind außerdem **kein belastbarer Nachweis rechtlicher oder App-Store-seitiger Unbedenklichkeit**. Sie sind eine interne Designprüfung.

---

# 3. Platz 1 je Bildschirm mit konkreten Verbesserungen

Ich halte mich hier an die Sperrregeln. Der jeweilige Sieger ist nicht notwendigerweise die Variante mit der höchsten unbereinigten Punktzahl.

| Bildschirm | Platz 1 | Punkte | Konkrete Verbesserungen |
|---|---|---:|---|
| 1 Start | **C** | 4,05 | ① Direkt erreichbare Rezeptsuche ergänzen. ② Importkontingent aus dem Bereich „Zuletzt gespeichert“ entfernen. ③ Wochenleiste und Zutatenmengen größer darstellen. |
| 2 Speichern | **B** | 4,25 | ① Linkerkennung nur mit nachvollziehbarer Nutzerhandlung beziehungsweise über direktes Teilen. ② Kontingent eindeutig als „Noch 3 kostenlose Importe diese Woche“ formulieren, sofern das Modell so gilt. ③ Selten genutzte Eingabemethoden kompakter darstellen. |
| 3 Prüfen | **A** | 4,10 | ① „Nicht sicher gelesen“ und „Keine genaue Menge angegeben“ unterscheiden. ② Originaltext jeder erkannten Zeile aufrufbar machen. ③ Statt „10/11 sicher“ bevorzugt „1 Angabe prüfen“. |
| 4 Rezept | **C** | 4,45 | ① Zutaten und Zubereitung in einer durchgehenden, gut lesbaren Ansicht anbieten. ② Portionensteuerung bei großer Schrift umbrechen lassen. ③ Einheitenumrechnung aus der Hauptansicht nehmen, wenn sie nicht häufig gebraucht wird. |
| 5 Kochmodus | **B** | 4,45 | ① Verlassen und Status „Bildschirm bleibt an“ sichtbar machen. ② Zutatenmenge und Beschriftungen der Navigation deutlich vergrößern. ③ Optional den nächsten Schritt aus A als kleine Vorschau ergänzen. |
| 6 Wochenplan | **B** | 4,25 | ① Mehrere Mahlzeiten eines Tages bei Platzmangel untereinander darstellen. ② Belegte Tage ebenfalls um weitere Mahlzeiten ergänzbar machen. ③ Einkaufsblock kompakter halten und aktuelle Datumsangabe stärker betonen. |
| 7 Einkauf | **D** | 3,95 | ① Jeden der nachfolgenden Artikel direkt auswählbar machen. ② Unter dem Fokusartikel eine vollständig abhakbare Gesamtübersicht anbieten. ③ Herkunft und unsichere Mengen aus A übernehmen. |
| 8 Kochbücher | **C** | 4,50 | ① Letztes Rezept als optionale Information behandeln, nicht als Pflichtuntertitel. ② Sammlungstitel vollständig umbrechen lassen. ③ „Alle Rezepte“ und Suche dauerhaft leicht erreichbar halten. |

## Wesentliche Entscheidungen hinter dieser Auswahl

### Startseite: C statt B

B ist für das unmittelbare Kochen besser. C ist für das **gesamte Produkt** besser.

Die Startseite muss auch dann funktionieren, wenn der Nutzer gerade nicht kocht:

- Was habe ich für heute eingeplant?
- Was fehlt mir noch?
- Was habe ich gestern auf Instagram gespeichert?
- Was mache ich am Mittwoch?
- Wo finde ich mein bestimmtes Rezept?

C kann daraus ein zusammenhängendes Produkt machen. B wirkt eher wie eine Startseite für den nächsten Kochvorgang.

### Kochmodus: B mit funktionalen Eigenschaften aus A

Der Kochmodus darf deutlich anders aussehen als der Rest der App. Das ist kein Bruch der Designsprache, sondern ein sinnvoller Wechsel in einen anderen Nutzungszustand.

Hier sollte **Lesbarkeit Vorrang vor der Bon-Ästhetik** haben.

Aus dem Gedächtnis: Apple empfiehlt üblicherweise Berührungsflächen von mindestens 44 × 44 pt. Für die zentralen Vor- und Zurück-Aktionen in einer Küche würde ich bewusst großzügiger planen. Ob die gezeigten Entwürfe bestimmte Maße tatsächlich erreichen, lässt sich aus den Bildern nicht feststellen.

### Einkaufsliste: D nicht unverändert bauen

Meine bevorzugte Weiterentwicklung wäre kein reiner Fokusmodus, sondern eine eigene **Einkaufsbon-Ansicht**:

```text
OBST & GEMÜSE                         4 offen
────────────────────────────────────────────
□    3    Zitronen
          Ofengemüse + Zitronen-Risotto

□    2    rote Paprika
□    2    Zwiebeln
□    1    Zucchini
────────────────────────────────────────────

KÜHLREGAL                             2 offen
────────────────────────────────────────────
□    6    Eier
□  200 g  Feta
          zusätzlich: etwas nach Geschmack
────────────────────────────────────────────

          8 erledigt · Rückgängig
```

Die feste Mengenspalte, die nachvollziehbare Aggregation, eigene Gangüberschriften und ein optionaler Fokusmodus könnten den Abstand zu M erhöhen, ohne die praktische Qualität von 7A aufzugeben.

Diese Weiterentwicklung müsste anschließend erneut gegen die Sperrregeln geprüft werden.

---

# 4. Rangfolge der fünf Grundstile

## Gesamtwertung

| Rang | Stil | Eigenständigkeit | Alltagstauglichkeit | Urteil |
|---:|---|---|---|---|
| **1** | **Stil 1** | Sehr hoch | Gut | Beste Grundlage für eine eigene Rezeptheft-Marke |
| **2** | **Stil 4** | Mittel bis hoch | Sehr gut | Beste sachliche Alternative, aber zu technisch |
| **3** | **Stil 5** | Mittel | Gut | Angenehm und glaubwürdig, etwas austauschbar |
| **4** | **Stil 3** | Hoch | Mittel | Auffällig, aber zu verspielt und flächenintensiv |
| **5** | **Stil 2** | Mittel | Mittel | Attraktiver Einzelentwurf, falscher Grundcharakter für diese App |

## Platz 1 – Stil 1: Rezeptheft als gedrucktes Alltagswerkzeug

**Meine klare Empfehlung.**

Stärken:

- Abrisskanten und punktierte Trennlinien haben einen nachvollziehbaren Bezug zum Produkt.
- Die typografische Mischung aus kompakten Überschriften, tabellarischen Mengen und normal lesbarem Fließtext kann eine eigene Identität tragen.
- Rot, Schwarz und Papierweiß erzeugen eine klare Hierarchie.
- Die Gestaltung funktioniert auch ohne dominierende Rezeptfotografie.
- Die Marke kann sich über konkrete Produktfunktionen ausdrücken, nicht nur über Dekoration.

Schwächen:

- Die kleinen Versalien wirken teilweise wie technische Kennzeichnungen.
- Der graue Hintergrund vermittelt wenig Wärme und Genuss.
- Das kräftige Rot konkurriert mit tatsächlichen Warnungen.
- Zu viele gestrichelte Linien können die App wie einen Verwaltungsbeleg wirken lassen.

**Gestalterische Richtung:** gedrucktes Rezeptheft und Einkaufszettel, nicht Kassensoftware oder Industrieterminal.

---

## Platz 2 – Stil 4: Kariertes Planungsheft

Sehr gute Grundlage für ein übersichtliches Organisationswerkzeug.

Stärken:

- Ruhige visuelle Hierarchie.
- Gute Trennung der Inhalte.
- Das Karopapier ist eine verständliche und passende Metapher.
- Weniger aggressive Gestaltung als Stil 1.

Schwächen:

- Wirkt eher wie eine Planungs-, Tabellen- oder Notiz-App.
- Blau und die sachliche Typografie sind wenig emotional.
- Das Hintergrundraster kann bei längerer Benutzung unnötige visuelle Unruhe erzeugen.

**Ähnlichkeit:** Stil 4 ist Stil 1 strukturell am nächsten. Er ersetzt die markante Druckästhetik durch eine technischere Notizbuchästhetik.

---

## Platz 3 – Stil 5: Digitales Kochbuch mit Editorial-Anmutung

Die Serifenschrift passt grundsätzlich gut zu Rezepten und Kochbüchern.

Stärken:

- Ruhiger und etwas erwachsener als Stil 3.
- Das Motiv der Randlinie passt zum Heftgedanken.
- Die Überschriften vermitteln stärker den Eindruck eines redaktionellen Produkts.

Schwächen:

- Violett als primäre Aktionsfarbe und helle neutrale Karten wirken relativ austauschbar.
- Der Kontrast zwischen literarischer Überschrift und technischer Wochenübersicht ist nicht vollständig aufgelöst.
- Die Kombination könnte auch zu einer Lese-, Lern- oder Tagebuch-App gehören.

**Ähnlichkeit:** Besonders nahe an Stil 4. Ohne Serifenschrift und Farbwechsel wären die beiden schwer als grundsätzlich unterschiedliche Designrichtungen zu verteidigen.

---

## Platz 4 – Stil 3: Verspieltes, plakatives Rezeptbuch

Eine erkennbare gestalterische Haltung, aber nicht meine Wahl für die langfristige Nutzung.

Stärken:

- Hoher Wiedererkennungswert.
- Freundlichere und emotionalere Wirkung.
- Deutliche Konturen und klare Aktionen.

Schwächen:

- Die starke Rundung und die dunklen Konturen beanspruchen viel Platz.
- Die dekorative Schrift erschwert längere und fremdsprachige Begriffe.
- Bereits im Beispiel ist „Tomaten (Dos…“ sichtbar abgeschnitten.
- Die Gestaltung konkurriert mit dem eigentlichen Inhalt.

**Generisches Risiko:** Verspielter Neo-Brutalismus und auffällige Pastell-/Pink-Kombinationen sind als Designrichtung nicht automatisch eigenständig. Der Stil hat Charakter, aber noch keinen überzeugenden Bezug zu genau dieser Rezept-App.

---

## Platz 5 – Stil 2: Dunkle Premium-App

Für eine einzelne Marketingabbildung kann dieser Stil attraktiv sein. Als durchgängige Produktgestaltung halte ich ihn für die schwächste Wahl.

Stärken:

- Starke visuelle Präsenz.
- Gute Hervorhebung der orangefarbenen Hauptaktion.
- Interessant für einen optionalen Kochmodus.

Schwächen:

- Die sehr breite Anzeigeschrift verbraucht unverhältnismäßig viel Platz.
- Runde dunkle Karten und orange Schaltflächen erinnern an generische Fitness-, Finanz- oder Tracking-Produkte.
- Die primäre Gestaltung vermittelt wenig vom Sammeln und Aufbewahren persönlicher Familienrezepte.
- Das dunkle Erscheinungsbild allein ist kein Garant für gute Lesbarkeit unter wechselnden Lichtbedingungen.

**Am generischsten als Gesamtstil:** Stil 2.

**Am ähnlichsten untereinander:** Stil 4 und Stil 5.

**Wichtig:** Alle fünf Bilder verwenden fast dieselbe Informationsarchitektur. Deshalb beurteilt dieser Vergleich überwiegend die grafische Gestaltung, nicht fünf wirklich unterschiedliche Produktkonzepte.

---

# 5. Graustufen-Bilder

## 5.1 Identifikation und erwartete Nutzerwahrnehmung

Die Zuordnung des Marktführers ist durch den Abgleich mit den farbigen Vorlagen möglich. Die Einschätzung der Nutzerwahrnehmung ist eine Schätzung, kein Ergebnis eines Nutzertests.

| Bildschirm | Marktführer | Eigener Entwurf | Erwartete Wahrnehmung | Begründung |
|---|---|---|---|---|
| 1 Start | **X** | Y = 1C | **Eine klar andere App** | Bilderraster und Suche gegenüber Wochenstreifen, Tagesgericht und Einkaufsbon. |
| 2 Speichern | **X** | Y = 2B | **Eine klar andere App** | Der erkannte Link und das Importkontingent erzeugen eine andere Hierarchie. |
| 3 Prüfen | **Y** | X = 3A | **Eine klar andere App** | Rezeptvorschau mit großem Bild gegenüber prüfbarer Zutatenübernahme und Warnhinweis. |
| 4 Rezept | **X** | Y = 4C | **Eine klar andere App** | Bild und Nährwertblock gegenüber Portionssteuerung und Zutatenbon. |
| 5 Kochmodus | **X** | Y = 5A | **Eine Kopie** | Fast identische Informationsreihenfolge; andere Knopfformen und zusätzliche Vorschau ändern den Gesamteindruck nur teilweise. |
| 6 Wochenplan | **X** | Y = 6B | **Eine Kopie** | Gleiche chronologische Wochenliste und sehr ähnliche Navigation, trotz anderer Datums- und Einkaufsdarstellung. |
| 7 Einkauf | **X** | Y = 7A | **Dieselbe App** | Ansichtsumschalter, Warengruppen, Abhakfelder, Einträge und untere Navigation wirken wie zwei Versionen desselben Produkts. |
| 8 Kochbücher | **Y** | X = 8C | **Eine klar andere App** | Bildorientierte Sammlungen gegenüber einem mengenorientierten Inhaltsverzeichnis. |

## 5.2 Zusammenfassung

| Wahrnehmung | Anzahl |
|---|---:|
| Eine klar andere App | 5 von 8 |
| Eine Kopie | 2 von 8 |
| Dieselbe App | 1 von 8 |

Das sind meine acht Einzelentscheidungen, keine empirischen Nutzeranteile.

### Was der Graustufentest besonders deutlich macht

**Die größte Ähnlichkeit liegt in den alltäglichen Funktionsbildschirmen, nicht auf der Startseite.**

Das ist problematisch, weil regelmäßige Nutzer einen erheblichen Teil ihrer tatsächlichen Nutzung gerade dort verbringen dürften:

- Woche planen,
- einkaufen,
- kochen.

Eine eigenständige Startseite allein reicht nicht, wenn die restliche App nach einem umgestalteten Wettbewerber aussieht.

### Die untere Navigation ist ein unterschätztes Problem

Bei den verglichenen Hauptbildschirmen stimmen zahlreiche Merkmale überein:

- identische Anzahl der Navigationsbereiche,
- dieselbe Reihenfolge,
- dieselbe mittige Hauptaktion,
- sehr ähnliche Symbole,
- fast identische Beschriftungen,
- schwarzer Hintergrund.

Ein quadratischer Plusknopf mit der Beschriftung „Rezept“ ist keine grundlegende visuelle Abgrenzung.

Ich würde die Navigationsarchitektur nicht nur aus kosmetischen Gründen vollständig verändern. Aber ich würde mindestens eine Alternative mit vier gleichwertigen Zielen und einer kontextbezogenen Speicheraktion prototypisch prüfen.

### Einschränkung des Blindtests

Die Graustufenprüfung ist hier keine vollkommen unabhängige Blindprüfung, weil die farbigen Referenzen einschließlich M ebenfalls vorliegen. Die Zuordnung X/Y kann deshalb durch strukturellen Abgleich erfolgen.

Die Einschätzung, ob normale Nutzer beide Entwürfe verwechseln würden, bleibt unabhängig davon eine qualitative Prognose.

---

# 6. Gesamturteil

## 6.1 Vibe-coded oder von einer Design-Agentur gestaltet?

**Mein Urteil: eher ein bewusst gestaltetes Agenturkonzept als eine typische vibe-coded Abo-App – aber noch kein fertig ausgearbeitetes Agenturprodukt.**

Das ist ein wichtiger Unterschied.

Die Entwürfe haben eine erkennbare Idee, eine visuelle Haltung und mehrere produktbezogene Gestaltungselemente. Sie wirken nicht wie ein beliebiger, aus einem Standardprompt erzeugter Kartenstapel.

Gleichzeitig sehe ich mehrere Eigenschaften, die auf eine noch nicht ausreichend überprüfte Konzeptphase hindeuten.

| Dimension | Mein Urteil |
|---|---|
| Eigenständige Art Direction | Stark |
| Wiedererkennbare visuelle Sprache | Stark |
| Bezug zwischen Gestaltung und Produkt | Stark |
| Informationsarchitektur | Gut, aber uneinheitlich |
| Lesbarkeit in der Küche | Verbesserungsbedürftig |
| Bedienung im Supermarkt | Teilweise sehr gut, teilweise zu konzeptionell |
| Barrierefreiheit und große Schrift | Nicht ausreichend nachgewiesen |
| Robustheit in acht Sprachen | Kritisch bei mehreren Varianten |
| Vertrauenswürdigkeit des Importablaufs | Vielversprechend, aber fachlich noch unsauber |
| Abstand zum Marktführer | Auf einigen Bildschirmen gut, auf anderen unzureichend |
| Produktionsreife | Noch nicht erreicht |

### Was gegen einen typischen KI-Standard spricht

- Das Bonmotiv ist funktional begründet.
- Die Gestaltung verwendet nicht einfach überall dieselbe abgerundete Karte.
- Zutatenmengen werden als eigenständige typografische Information behandelt.
- Unsichere Importergebnisse werden überhaupt thematisiert.
- Die App versucht, Rezeptimport, Wochenplanung und Einkauf zu einem zusammenhängenden Ablauf zu verbinden.
- Die Varianten stellen echte Alternativen dar und sind nicht bloße Farbwechsel.

### Was noch nach einem nicht ausgereiften Entwurf aussieht

**1. Die Beispiele sind zu perfekt.**

Fünf Kochschritte, kurze Rezeptnamen, überschaubare Zutaten, wenige Sammlungen, eine passende Woche.

Interessant wird das Design erst bei:

- 24 Zutaten,
- 17 Arbeitsschritten,
- drei Mahlzeiten pro Tag,
- langen deutschen und fremdsprachigen Rezeptnamen,
- 30 Kochbüchern,
- fehlenden Fotos,
- unvollständigen Importen,
- großen Systemschriftgrößen.

**2. Kleine technische Schrift wird zu oft mit gestalterischer Qualität verwechselt.**

Die vielen kleinen Versalien, Herkunftsstempel und Metadaten sehen in einer Designübersicht sehr präzise aus. Auf einem echten iPhone in der Küche können sie zum Problem werden.

**3. Das Produkt wirkt noch nicht appetitlich genug.**

Die Platzhalter erlauben keine abschließende Bewertung der späteren Fotowirkung. Aber die derzeitige Entwurfsrichtung läuft Gefahr, Rezeptverwaltung besser zu visualisieren als die Freude am Kochen.

Ein Rezeptheft sollte nicht wie ein Warenwirtschaftssystem wirken.

**4. Mehrere Vertrauensaussagen sind noch unbelegt.**

Dazu gehören:

- „10/11 sicher“,
- „Bildschirm bleibt an“,
- „Immer frei, ohne Grenze“,
- die implizite Verlässlichkeit der Zutatenaggregation.

Solche Aussagen müssen durch die tatsächliche Funktion und das tatsächliche Geschäftsmodell gedeckt sein.

Dasselbe gilt für das Produktversprechen „alles bleibt auf dem Gerät“. Ein Webseiten- oder Social-Media-Import kann technisch Netzwerkzugriffe erfordern. Ob dennoch sämtliche persönlichen Rezeptdaten ausschließlich lokal gespeichert und verarbeitet werden, lässt sich aus den Entwürfen nicht ableiten.

**5. Das Personensymbol ist bei einer App ohne Konto erklärungsbedürftig.**

Auf mehreren Startentwürfen befindet sich oben rechts ein Profilsymbol. Bei einer ausdrücklich kontofreien App könnte das die falsche Erwartung wecken.

Wenn sich dahinter Einstellungen befinden, würde ich Einstellungen darstellen. Wenn es um persönliche Rezeptdaten geht, sollte die Bezeichnung dafür eindeutig sein.

---

## 6.2 Die zwei stärksten eigenen Markenzeichen der Startseite

### Markenzeichen 1: Der Wochenstreifen als Speiseplan

**Vorhanden in 1C und besonders wirksam in Stil 1.**

Der Streifen mit sieben Tagen, dem hervorgehobenen heutigen Datum, bereits geplanten Gerichten und sichtbaren freien Tagen kann zu einem sehr starken Wiedererkennungsmerkmal werden.

Warum er funktioniert:

- Er zeigt den Produktnutzen unmittelbar.
- Er braucht keinen erklärenden Werbetext.
- Er ist kompakt.
- Er verbindet Rezepte mit tatsächlicher Alltagsplanung.
- Er kann als wiederkehrendes Element in Startseite und Wochenplan eingesetzt werden.

**Bedingung:** Die farbigen beziehungsweise fotografischen Miniaturen dürfen nicht die einzige Information über den Planungsstatus sein. Auch ohne Farbe muss verständlich sein, welche Tage belegt und welche frei sind.

### Markenzeichen 2: Der Zutatenbon

**Vorhanden in 1C, 3A, 4C und 7A.**

Das ist für mich das stärkste gestalterische Element der gesamten Vorlage.

Nicht allein die gezackte Papierkante macht ihn eigenständig, sondern die Kombination aus:

- fester Mengenspalte,
- präziser Ausrichtung,
- Zutatenbezeichnung,
- nachvollziehbarer Herkunft,
- gestrichelten Trennlinien,
- erkennbar zusammengezählten Mengen.

Der Bon vermittelt eine Produktleistung, die unmittelbar verständlich ist:

> Aus mehreren Rezepten wird ein einziger, nachvollziehbarer Einkaufszettel.

Genau darin steckt ein überzeugender funktionaler und potenziell auch kommerzieller Unterschied.

Die Abrisskante sollte allerdings gezielt eingesetzt werden. Wenn jeder Einstellungsbereich, jede Fehlermeldung und jede beliebige Liste wie ein Bon aussieht, wird das Markenzeichen zur Schablone.

---

## 6.3 Abschließende Empfehlung

| Entscheidung | Empfehlung |
|---|---|
| Grundstil | **Stil 1** |
| Startseite | **1C** |
| Rezept speichern | **2B** |
| Rezept prüfen | **3A** |
| Rezept-Ansicht | **4C** |
| Kochmodus | **5B**, funktional ergänzt aus 5A |
| Wochenplan | **6B** |
| Einkaufsliste | **7D als Ausgangspunkt für eine überarbeitete Kombination mit 7A** |
| Kochbücher | **8C** |
| Primäres Markenzeichen | Zutatenbon |
| Sekundäres Markenzeichen | Wochenstreifen |

**Meine Freigabeentscheidung: Weiterentwickeln – noch nicht unverändert bauen.**

Die gestalterische Richtung ist gut genug, um sich auf einen Grundstil festzulegen. Ich würde keine weitere Runde mit fünf vollkommen neuen Stilwelten finanzieren.

Stattdessen würde ich die nächste Designrunde auf drei Punkte konzentrieren:

1. **Lesbarkeit und Bedienbarkeit unter realen Bedingungen:** kleine iPhones, große Schrift, längere Texte, Benutzung aus der Entfernung.
2. **Eigenständigkeit der Funktionsbildschirme:** insbesondere Einkaufsliste, Wochenplan und Navigation.
3. **Vertrauen in die eigentliche Produktleistung:** korrekte Importprüfung, ehrliche Mengenaggregation und verständliche Abo-Grenzen.

Die stärkste Positionierung ist nicht „noch eine schön gestaltete Rezeptsammlung“. Sie ist **ein persönliches Rezeptheft, das aus gespeicherten Rezepten einen praktikablen Wochenplan und eine verlässliche Einkaufsliste macht.**

Genau das sollte man bereits auf dem ersten Bildschirm erkennen können.
