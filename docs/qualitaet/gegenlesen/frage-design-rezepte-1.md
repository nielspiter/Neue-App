# Gegenlesen: frage-design-rezepte-1

Stand: 2026-12-14 17:37 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-8.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-stile.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/rezepte-grau-2.jpg · geschätzte Kosten: 0.71 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Design-Prüfung „Rezeptheft – Rezepte & Wochenplan“
**Blindprüfung, Runde 1**

**Kennzeichnung der Aussagequalität:**

- **[Sicher]** Direkt in den vorgelegten Bildern erkennbar oder mathematisch aus den Bewertungen berechnet.
- **[Gedächtnis]** Allgemeines Wissen über iOS, Bedienbarkeit und Produktgestaltung, nicht aktuell anhand externer Quellen überprüft.
- **[Schätzung]** Mein fachliches Urteil über Gestaltung, Nutzerverhalten, Wiedererkennbarkeit und zu erwartende Probleme. Kein Ergebnis eines Nutzertests.

**Wichtige Einschränkung:** M ist die vorgelegte Nachzeichnung, nicht die von mir untersuchte Original-App von ReciMe. Ich bewerte den Abstand zu dieser Nachzeichnung. Auch die Robustheit bei großen Schriftgrößen und Übersetzungen kann ich anhand der Bilder nur prognostizieren.

---

# 1. Bewertung der Bildschirme und Varianten

## Bewertungsmaßstab

| Kriterium | Gewicht | Was für 5 Punkte erforderlich ist |
|---|---:|---|
| A – Hauptaufgabe | 25 % | Ohne Umwege verständlich und ausführbar |
| B – Lesbarkeit | 20 % | Auch unter den tatsächlichen Einsatzbedingungen sehr gut |
| C – Vertrauen | 15 % | Verständliche Konsequenzen, keine falsche Sicherheit, transparente Einschränkungen |
| D – Vertrautheit | 10 % | Bekannter mentaler Ablauf, ohne Umlernen |
| E – Eigenständigkeit | 20 % | Erkennbares eigenes Gestaltungskonzept, nicht nur andere Dekoration |
| F – Robustheit | 10 % | Auch mit langen Texten, großer Schrift und wenig Platz überzeugend |

**Berechnung:** `0,25A + 0,20B + 0,15C + 0,10D + 0,20E + 0,10F`

Die Einzelbewertungen und Abstandseinschätzungen sind **[Schätzung]**, die daraus errechneten Summen **[Sicher]**. Die Sperrregeln aus Aufgabe 2 sind bereits in die Tabellen eingearbeitet.

**Legende KI-Muster:** `U` = wiederholtes Schema aus Titel und grauem Untertitel. Weitere Muster sind erläutert, sofern vorhanden. Eine Null bedeutet nicht, dass die Gestaltung automatisch hochwertig ist.

## Bildschirm 1 – Startseite

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 3 | 3 | 4 | 4 | 4 | 2 | 3,35 | 3/6 | 4/6 | 1 U | Nein |
| B | 3 | 5 | 4 | 3 | 3 | 4 | 3,65 | 3/6 | 4/6 | 0 | Nein |
| **C** | **4** | **3** | **4** | **4** | **5** | **3** | **3,90** | **4/6** | **5/6** | **0** | **Ja** |
| D | 2 | 5 | 2 | 2 | 4 | 4 | 3,20 | 5/6 | 5/6 | 0 | Ja |

- **A:** Die seitlichen Register sind originell, aber gedrehte Beschriftungen sind ein schlechter Tausch gegen Eigenständigkeit. Lange Sammlungsnamen und große Schrift werden zum Problem. Die eigentliche Rezeptsuche fehlt.
- **B:** Die ruhigste und am schnellsten erfassbare Variante. Sie behandelt die App allerdings primär als Kochmodus-Einstieg. Was wird angezeigt, wenn heute nichts geplant ist? Für eine App zum Sammeln von Rezepten ist das zu einseitig.
- **C:** Das überzeugendste Produktkonzept. Wochenüberblick, heutiges Essen, zusammengezählter Einkauf und neue Rezepte bilden einen sinnvollen Zusammenhang. Allerdings sind zu viele Informationen klein und typografisch ähnlich laut.
- **D:** Die große 14 ist auffällig, aber nicht automatisch nützlich. „Fehlen noch“ behauptet, den Vorrat des Nutzers zu kennen. Tatsächlich sind es wahrscheinlich lediglich offene Einkaufspositionen. Das ist ein semantischer Vertrauensfehler.

**Strenges Urteil:** Keine Variante löst das schnelle Wiederfinden eines gespeicherten Rezepts so selbstverständlich wie M. Das ist eine funktionale Verschlechterung, die nicht mit Eigenständigkeit entschuldigt werden darf.

---

## Bildschirm 2 – Rezept speichern / Plus-Blatt

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 3 | 4 | 4 | 4 | 3 | 4 | 3,55 | 4/6 | 3/6 | 0 | Ja |
| **B** | **5** | **4** | **3** | **5** | **4** | **3** | **4,10** | **5/6** | **5/6** | **1 U** | **Ja** |
| C | 3 | 3 | 4 | 3 | 4 | 2 | 3,25 | 3/6 | 4/6 | 0 | Nein |
| D | 4 | 3 | 3 | 4 | 4 | 2 | 3,45 | 3/6 | 4/6 | 0 | Nein |

- **A:** Als Anleitung beim ersten Import sinnvoll. Als regelmäßig aufgerufenes Plus-Blatt zu belehrend. Die Anleitung beansprucht mehr Aufmerksamkeit als die eigentliche Handlung.
- **B:** Erkennt den wahrscheinlichsten Anwendungsfall und gibt ihm Vorrang. Das ist gutes Produktdesign. Tarifgrenzen und kostenlose Möglichkeiten sind sichtbar. Die Bedeutung von „PLUS“, „FREI“ und „3 von 5 frei“ ist aber noch nicht ausreichend eindeutig.
- **C:** Sortiert nach Herkunft statt nach Handlung. Ein Instagram-Link und ein Webseiten-Link benötigen grundsätzlich dieselbe Benutzerhandlung. Die Auswahl kann dadurch einen unnötigen Zwischenschritt erzeugen.
- **D:** Gute Vereinfachung auf wenige Tätigkeiten. „Fotografieren“ ist jedoch nicht die richtige Bezeichnung für das Auswählen eines vorhandenen Bildschirmfotos. Die beiden schmalen Spalten sind mit Übersetzungen riskant.

**Kritischer Befund zu B:** „Link bereit“ setzt voraus, dass die App den Link bereits kennt. **[Gedächtnis]** iOS kann bei programmatischem Lesen der Zwischenablage eine Berechtigungsabfrage auslösen. Ein automatisch angezeigter Link ist deshalb nicht ohne Weiteres ein vertrauenswürdiger, reibungsloser Standardzustand. Das muss technisch und im Interaktionsdesign geklärt werden.

---

## Bildschirm 3 – Rezept nach dem Import prüfen

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| **A** | **5** | **4** | **3** | **5** | **5** | **3** | **4,30** | **5/6** | **4/6** | **0** | **Ja** |
| B | 3 | 4 | 3 | 4 | 4 | 4 | 3,60 | 3/6 | 3/6 | 0 | Nein |
| C | 4 | 2 | 5 | 3 | 5 | 2 | 3,65 | 3/6 | 4/6 | 0 | Nein |
| D | 4 | 5 | 2 | 3 | 5 | 4 | 4,00 | 3/6 | 4/6 | 0 | Nein |

- **A:** Der stärkste funktionale Entwurf. Ein auffälliger Prüfhinweis, eine strukturierte Zutatenliste und direktes Einsortieren ergeben einen guten Arbeitsablauf. Die Angabe „10/11 sicher“ suggeriert allerdings eine möglicherweise nicht belegbare Zuverlässigkeit.
- **B:** Die linierte Rezeptkarte passt zum Namen Rezeptheft. Sie behandelt die unsichere Zutat aber wie einen gewöhnlichen letzten Listeneintrag. „Einsortieren“ lässt zudem offen, ob das Rezept bereits gespeichert ist.
- **C:** Der ehrlichste Entwurf. Original und Übernahme nebeneinander zu zeigen ist fachlich ausgezeichnet. Die dauerhafte Zweispaltigkeit ist auf dem iPhone dennoch die falsche Darstellung.
- **D:** Gute Priorisierung einer einzigen offenen Frage. Aber „Menge eintragen: 100 g“ bietet eine aus der Quelle nicht hervorgehende Menge an. Gerade diese Gestaltung kann Nutzer dazu verleiten, eine erfundene Angabe zu übernehmen.

**Der wichtigste konzeptionelle Fehler aller betroffenen Varianten:** „Etwas Feta nach Geschmack“ ist nicht notwendigerweise ein Lesefehler. Es kann eine vollkommen korrekt übernommene, absichtlich ungenaue Mengenangabe sein. Die App muss zwischen **unsicher erkannt**, **keine genaue Menge angegeben** und **nicht automatisch zusammenzählbar** unterscheiden.

---

## Bildschirm 4 – Rezeptansicht

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 3 | 2 | 3 | 3 | 4 | 1 | 2,80 | 3/6 | 4/6 | 0 | Nein |
| B | 3 | 4 | 4 | 3 | 4 | 3 | 3,55 | 5/6 | 3/6 | 0 | Ja |
| **C** | **5** | **4** | **4** | **5** | **4** | **3** | **4,25** | **5/6** | **4/6** | **0** | **Ja** |
| D | 3 | 4 | 3 | 4 | 3 | 3 | 3,30 | 2/6 | 2/6 | 0 | Nein |

- **A:** Sieht aus wie eine verkleinerte Kochbuchseite. Auf dem iPhone ist die Kombination aus zwei Textspalten, Mengenangaben und Zubereitungsschritten praktisch nicht robust.
- **B:** Die Zutaten unmittelbar unter dem jeweiligen Schritt sind sehr sinnvoll. Als alleinige Rezeptansicht fehlt jedoch die schnelle Gesamtübersicht über die benötigten Zutaten.
- **C:** Beste Informationsarchitektur. Portionen ändern, Zutaten prüfen, Zubereitung ansehen, planen oder kochen. Alles ist an einer erwartbaren Stelle. Die Zutaten sind wichtiger als ein dekoratives großes Foto.
- **D:** Das schräge Titelband besitzt etwas Persönlichkeit. Darunter bleibt der Bildschirm aber weitgehend eine vereinfachte Version der bekannten Rezeptansicht. Zu wenig eigener funktionaler Gedanke.

**[Sicher]** M stellt Nährwerte prominent heraus, die eigenen Varianten nicht. Das ist kein automatischer Nachteil. Für unvollständig importierte Rezepte wäre eine scheinbar exakte Nährwertangabe sogar ein Vertrauensrisiko.

---

## Bildschirm 5 – Kochmodus

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| **A** | **5** | **5** | **4** | **5** | **4** | **3** | **4,45** | **4/6** | **3/6** | **0** | **Ja** |
| B | 4 | 5 | 3 | 4 | 4 | 5 | 4,15 | 4/6 | 3/6 | 0 | Ja |
| C | 3 | 4 | 4 | 4 | 4 | 3 | 3,65 | 4/6 | 4/6 | 0 | Ja |
| D | 3 | 3 | 4 | 3 | 4 | 3 | 3,35 | 4/6 | 5/6 | 0 | Ja |

- **A:** Die beste Kombination aus Schritt, konkreter Zutatenmenge, Vorschau und Zugang zu anderen Schritten. Die beschrifteten Vorwärts- und Rückwärtsknöpfe sind in der Küche wesentlich verständlicher als die kleinen Pfeile von M.
- **B:** Unter echten Küchenbedingungen möglicherweise sogar die stärkste reine Lesedarstellung. Die sehr großen unteren Bedienflächen sind gut. Es fehlen aber ein sichtbarer Ausstieg, der Rezeptname und eine Orientierung zum nächsten Schritt.
- **C:** Verwechselt zwei Aufgaben: Vorbereitung der Zutaten und Abarbeitung der Kochschritte. Während des Kochens möchte ich nicht permanent einen beträchtlichen Teil des Bildschirms für die Vorbereitungsliste opfern.
- **D:** Eine Checkliste ist für manche erfahrene Köche sinnvoll, aber das Ziel eines Kochmodus ist gerade die Konzentration auf den aktuellen Schritt. Zu viele konkurrierende Informationen und zu kleine Bedienelemente.

**[Schätzung]** A und B verdienen einen echten Vergleich mit aufgestelltem iPhone, größerem Betrachtungsabstand und nassen Händen. Hier ist die reine Betrachtung am Schreibtisch besonders wenig aussagekräftig.

---

## Bildschirm 6 – Wochenplan

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 2 | 2 | 3 | 2 | 4 | 1 | 2,45 | 3/6 | 5/6 | 0 | Nein |
| **B** | **5** | **4** | **4** | **5** | **4** | **3** | **4,25** | **4/6** | **3/6** | **0** | **Ja** |
| C | 4 | 4 | 4 | 4 | 3 | 4 | 3,80 | 4/6 | 3/6 | 0 | Ja |
| D | 3 | 5 | 3 | 3 | 3 | 4 | 3,50 | 4/6 | 3/6 | 0 | Ja |

- **A:** Grafisch eigenständig, funktional der schwächste Entwurf der gesamten Prüfung. 21 kleine Felder ohne lesbare Rezeptnamen. Ein Wochenplan sollte Informationen zeigen, nicht erst nach Antippen verraten.
- **B:** Die ganze Woche ist sichtbar. Freie Tage, mehrere Mahlzeiten, Datumswechsel und Einkaufsliste sind sinnvoll verbunden. Das ist der beste Kompromiss zwischen Übersicht und Informationsmenge.
- **C:** Angenehm ruhig und gut lesbar. Die Zeitleiste kostet allerdings Platz, ohne einen großen funktionalen Gewinn zu bringen. Ein Teil der Woche liegt außerhalb des sichtbaren Bereichs.
- **D:** Sehr gut lesbar. Aber eine Liste aus Wochentagen ohne konkretes Datum ist für einen echten Kalender zu wenig. Der Wechsel zwischen Wochen ist nicht ersichtlich.

**Schwachstelle von B:** Die Einkaufsliste erhält einen sehr starken schwarzen Block, obwohl die Nutzer gerade den Wochenplan geöffnet haben. Die Verbindung ist richtig, die Gewichtung etwas übertrieben.

---

## Bildschirm 7 – Einkaufsliste

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| **A** | **5** | **4** | **5** | **5** | **4** | **3** | **4,40** | **5/6** | **3/6** | **1 U** | **Ja** |
| B | 3 | 4 | 4 | 5 | 2 | 4 | 3,45 | 2/6 | 2/6 | 0 | Nein |
| C | 3 | 3 | 3 | 2 | 4 | 2 | 3,00 | 3/6 | 4/6 | 0 | Nein |
| D | 3 | 5 | 4 | 2 | 5 | 4 | 3,95 | 4/6 | 4/6 | 0 | Ja |

- **A:** Der eigentliche Produktvorteil wird sichtbar: drei Zitronen statt zweier separater Zitronenpositionen. Die App verschweigt außerdem nicht, dass eine weitere Feta-Menge unbestimmt ist. Das schafft Vertrauen und rechtfertigt eher ein Abo als ein dekorativer Startbildschirm.
- **B:** Als zusätzliche Ansicht „nach Rezept“ richtig. Als Hauptkonzept zu nah an M und zu schwach bei der Kernleistung des Zusammenzählens.
- **C:** Aufgeräumt, solange alle Zutaten kurze Namen haben. Unterschiedlich breite Felder erschweren das systematische Lesen, sprachabhängige Umbrüche verändern ihre Position, große Schrift macht die Darstellung instabil.
- **D:** Ausgezeichnete Lesbarkeit, aber ein problematisches Einkaufsmodell. Menschen bewegen sich nicht zuverlässig in der Reihenfolge einer vorgegebenen Liste durch den Supermarkt. Eine übersehbare Gesamtliste bleibt notwendig.

**Wichtiger Produktbefund:** A zeigt den Nutzen der App besser als jede andere einzelne Variante der acht Bildschirme. Genau diese nachvollziehbare Zusammenführung sollte auch in der Produktkommunikation sichtbar sein.

---

## Bildschirm 8 – Kochbücher und Sammlungen

| Variante | A | B | C | D | E | F | Summe | Sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 3 | 4 | 4 | 3 | 3 | 4 | 3,45 | 3/6 | 4/6 | 0 | Nein |
| B | 3 | 4 | 3 | 3 | 3 | 2 | 3,10 | 3/6 | 4/6 | 1 U | Nein |
| **C** | **5** | **4** | **5** | **5** | **4** | **4** | **4,50** | **4/6** | **3/6** | **1 U** | **Ja** |
| D | 2 | 2 | 4 | 3 | 5 | 1 | 2,90 | 3/6 | 4/6 | 0 | Nein |

- **A:** Eine brauchbare Registerliste. Aber die Suche, „Alle Rezepte“ und eine klar erkennbare Möglichkeit zum Anlegen eines Kochbuchs fehlen.
- **B:** Verwechselt die Übersicht über Kochbücher mit dem Inhalt eines bereits geöffneten Kochbuchs. Horizontale Register funktionieren für wenige, aber nicht für beliebig viele Sammlungen.
- **C:** Die vollständigste und langfristig tragfähigste Lösung. Suche, Neuanlage, Gesamtbestand, Anzahl und zuletzt enthaltenes Rezept machen die Sammlung verständlich. Der Hinweis, dass Rezepte mehreren Kochbüchern zugeordnet werden können, ist hilfreich.
- **D:** Das optisch originellste Motiv, aber ausgerechnet die Buchrücken erzwingen gedrehten Text. Bei vielen Sammlungen, langen Namen oder eingeschränkter Sehfähigkeit bricht das Konzept zusammen.

**Urteil:** D ist ein gutes Illustrationsmotiv für eine Marketingseite, aber keine gute primäre Navigation.

---

# 2. Sperrregeln je Variante

## 2.1 Abstand sichtbar

Ich verwende folgende Kürzel:

| Kürzel | Kriterium |
|---|---|
| K | Farbwelt |
| T | Schriftbild und prägende typografische Rollen |
| R | Formen |
| I | Symbole und visuelle Bedienzeichen |
| L | Startanordnung des jeweiligen Bildschirms |
| W | Wortwahl |

Ich zähle eine andere Schriftgröße allein nicht als neue Schrift. Eine durchgehend anders eingesetzte Mengen-, Datums- oder Nummerntypografie kann dagegen ein anderes Schriftbild begründen.

## 2.2 Abstand im Aufbau

| Kürzel | Kriterium |
|---|---|
| a | Hauptelement |
| b | Anordnung |
| c | Diagrammart beziehungsweise grafische Darstellung eines Zustands |
| d | Lage oder Form der Hauptknöpfe |
| e | Gruppierung und Menge der Inhalte |
| f | Aufteilung auf unterschiedliche Bildschirme |

**[Sicher]** Tatsächliche Wechsel zwischen Bildschirmen sind anhand der statischen Entwürfe überwiegend nicht nachweisbar. Deshalb vergebe ich für `f` keinen spekulativen Abstandspunkt.

## 2.3 Nachweis der Abstandspunkte

Die Buchstaben benennen jeweils die gegenüber M ausreichend veränderten Kriterien. Damit lässt sich nachvollziehen, wo ein Entwurf die Sperre knapp oder deutlich verfehlt.

| Bildschirm | Variante | Sichtbare Unterschiede | Aufbauunterschiede | Sperrgrund |
|---|---|---|---|---|
| 1 Start | A | RLW | abde | Sichtbar |
| | B | RLW | abde | Sichtbar |
| | **C** | **TRLW** | **abcde** | – |
| | D | TRILW | abcde | – |
| 2 Speichern | A | RILW | abe | – |
| | **B** | **TRILW** | **abcde** | – |
| | C | RLW | abde | Sichtbar |
| | D | RLW | abde | Sichtbar |
| 3 Prüfen | **A** | **TRILW** | **abde** | – |
| | B | RLW | bde | Sichtbar |
| | C | RLW | abde | Sichtbar |
| | D | RLW | abde | Sichtbar |
| 4 Rezept | A | RLW | abde | Sichtbar |
| | B | TRILW | abe | – |
| | **C** | **TRILW** | **abde** | – |
| | D | RW | de | Sichtbar und Aufbau |
| 5 Kochen | **A** | **TRLW** | **cde** | – |
| | B | KRLW | cde | – |
| | C | RILW | bcde | – |
| | D | RILW | abcde | – |
| 6 Plan | A | RLW | abcde | Sichtbar |
| | **B** | **TRLW** | **bde** | – |
| | C | RILW | bcd | – |
| | D | TRLW | bde | – |
| 7 Einkauf | **A** | **TRILW** | **bde** | – |
| | B | RI | be | Sichtbar und Aufbau |
| | C | RLW | abde | Sichtbar |
| | D | TRLW | abde | – |
| 8 Kochbücher | A | TRL | abde | Sichtbar |
| | B | RLW | abde | Sichtbar |
| | **C** | **TRIW** | **abe** | – |
| | D | RLW | abde | Sichtbar |

## 2.4 Prüfung auf verbotene KI-Muster

**[Schätzung]** Ich erkenne bei keiner der 32 Varianten zwei eindeutig erfüllte verbotene Muster innerhalb desselben Bildschirms.

| Muster | Befund |
|---|---|
| Gleich runde Karten mit weichem Schatten | Im Grundstil der acht Bildschirme nicht vorhanden |
| 2×2-Zahlenkacheln mit grauen Untertiteln | Nicht vorhanden |
| Symbol im farbigen Kreis vor jeder Zeile | Bei M auf Bildschirm 2 deutlich, nicht bei den eigenen Varianten |
| „Guten Morgen, …“-Kopf | Nicht vorhanden |
| Fortschrittsring als Hauptelement | Nicht vorhanden |
| Verläufe oder Glas | Nicht vorhanden |
| Emoji oder Funkelsymbole | Nicht vorhanden |
| Nur Systemschrift | Keine sichere Font-Identifikation; das sichtbare Schriftbild spricht dagegen |
| Überall Titel und grauer Untertitel | Auffällig bei 1A, 2B, 7A, 8B und 8C |
| Gleiche Abstände überall | Regelmäßige Listen vorhanden, aber keine eindeutige durchgehende Gleichförmigkeit |
| Zentrierter Leerzustand | Nicht beurteilbar, keine Leerzustände vorgelegt |
| Creme mit Grün/Rost | Nicht vorhanden |
| Jede Seite dieselbe Schablone | Noch nicht erfüllt, aber bei den Gewinnern ein reales Risiko |

**Ergebnis der Sperrprüfung:**

| Ergebnis | Anzahl |
|---|---:|
| Varianten insgesamt | 32 |
| Beide Abstandsregeln bestanden | 16 |
| Mindestens eine Abstandsregel verfehlt | 16 |
| Zusätzlich wegen KI-Mustern gesperrt | 0 |

### Meine Kritik an den Sperrregeln

Die Regeln sind als interne Disziplin nützlich, aber als Nachweis von Eigenständigkeit nicht ausreichend.

1. **Die gemeinsame Farbwelt ist das größte Problem.** Fast alle Entwürfe verwenden dieselbe Kombination aus Hellgrau, Weiß, Schwarz und kräftigem Rot wie die vorgelegte M-Nachzeichnung. Deshalb erhält fast niemand einen Farbpunkt.
2. **Die Navigation ist zu ähnlich.** Vier Ziele in derselben Reihenfolge mit zentralem rotem Plus bleiben auch mit einem eckigen statt runden Plus sehr vertraut.
3. **Die Schriftregel ist auslegungsbedürftig.** Wenn ausschließlich eine nachweislich andere Schriftfamilie zählen soll, kann ich anhand dieser Bilder keinen entsprechenden Punkt zuverlässig bestätigen. Unter dieser strengeren Lesart würden insbesondere **1C, 5A, 6B und 8C** ihre Freigabe verlieren.
4. **Vier kleine Unterschiede können weniger bewirken als ein starker eigener Produktgedanke.** Umgekehrt kann eine gestalterisch eigenständige, aber schlechte Bedienung die Regeln bestehen, wie 1D zeigt.

**[Gedächtnis]** Solche numerischen Abstandsschwellen sind keine mir bekannte offizielle Freigaberegel des App Stores. Sie bieten auch keine rechtliche Sicherheit gegenüber einem Kopiervorwurf.

---

# 3. Platz 1 je Bildschirm mit konkreten Verbesserungen

## 3.1 Startseite – Variante C

**3,90 Punkte – klare konzeptionelle Entscheidung, noch kein fertiger Startbildschirm.**

1. **Suche ergänzen.** Oben eine direkt erreichbare Suche nach Rezept oder Zutat vorsehen. Das Personensymbol würde ich bei einer App ohne Konto durch Suche oder Einstellungen ersetzen.
2. **Informationsdichte reduzieren.** Die Einkaufsquellen und Importquellen optisch zurücknehmen. Die verbleibenden kostenlosen Importe gehören in den Importvorgang, nicht dauerhaft neben die persönlichen Rezepte.
3. **Zustandsabhängig gestalten.** Wenn die Woche leer ist, darf kein leerer Wochenplan den wertvollsten Platz besetzen. Dann unmittelbar zuletzt gespeicherte Rezepte und eine sinnvolle Möglichkeit zum Einplanen zeigen.

**Nicht übernehmen:** zusätzliche große Kennzahlen aus D. Die Startseite sollte kein Statistik-Dashboard werden.

## 3.2 Rezept speichern – Variante B

**4,10 Punkte – stärkster Einstieg in die eigentliche Kernleistung.**

1. **Mehrere echte Einstiegszustände gestalten:** ohne Link, mit bewusst eingefügtem Link und mit über das iOS-Teilen-Menü übergebenem Link. Kein ungefragtes Erscheinungsbild eines bereits ausgelesenen Links.
2. **Tariflogik verständlich machen:** „Noch 3 kostenlose Importe diese Woche“ statt „3 von 5 frei“. Wenn Fotoimporte ausschließlich im Abo möglich sind, ausdrücklich „Nur mit Plus“ schreiben.
3. **Anleitung aus A übernehmen, aber einklappbar.** „So importierst du aus Instagram“ als Hilfe für neue Nutzer, nicht als permanente Pflichtlektüre.

## 3.3 Import prüfen – Variante A

**4,30 Punkte – wichtigster Vertrauensbildschirm der App.**

1. **„10/11 sicher“ ersetzen** durch eine sachliche Meldung wie „1 Mengenangabe offen“. Keine vermeintliche Messgenauigkeit, die das System nicht nachweisen kann.
2. **Originalvergleich aus C integrieren.** Beim Antippen einer auffälligen Zutat Quelle und Übernahme direkt untereinander zeigen. Keine dauerhaft geteilte Ansicht.
3. **Die Entscheidung aus D verbessern:** „Ohne genaue Menge übernehmen“, „Menge ergänzen“ und „Zutat entfernen“. Keine voreingetragene, nicht belegte Grammzahl. Auch die erkannten Zubereitungsschritte müssen vor dem Speichern einsehbar sein.

## 3.4 Rezeptansicht – Variante C

**4,25 Punkte – die funktional überzeugendste Rezeptansicht.**

1. **Zutaten pro Schritt aus B ergänzen.** Im Zubereitungsabschnitt die jeweils benötigten Mengen unmittelbar beim Schritt zeigen.
2. **Portionenänderung robust machen.** Die gesamte Zeile skalierbar gestalten. Die Einheitenumstellung bei wenig Platz in ein eigenes Menü verschieben. Nur sinnvoll konvertierbare Mengen automatisch umrechnen.
3. **Rezeptfoto optional vergrößerbar machen.** Ein Foto ist für die Wiedererkennung und für die Lust aufs Kochen wichtig. Es muss aber nicht dauerhaft den halben Bildschirm belegen.

## 3.5 Kochmodus – Variante A

**4,45 Punkte – mit Bedienflächen aus Variante B.**

1. **Untere Bedienflächen deutlich vergrößern.** „Weiter“ muss auch ohne präzises Zielen erreichbar sein. Dabei die sichtbare Ausstiegsmöglichkeit von A behalten.
2. **Schrittleiste für lange Rezepte neu lösen.** Fünf nummerierte Felder funktionieren im Beispiel. Bei 13 Schritten nicht. Aktuelle Position und Gesamtzahl anzeigen, weitere Schritte bei Bedarf über eine übersichtliche Navigation öffnen.
3. **Zeitangaben nutzbar machen.** Bei „18 Minuten“ einen direkt erreichbaren Timer anbieten. Bei großen Schriftgrößen zuerst die Vorschau reduzieren, niemals den aktuellen Schritt verkleinern.

**[Gedächtnis]** Apples bekannte Empfehlung für gewöhnliche berührbare Ziele liegt bei etwa 44 × 44 Punkten. Im Kochmodus würde ich bewusst deutlich darüber hinausgehen. Die tatsächlichen Größen sind aus den vorgelegten Bildern nicht messbar.

## 3.6 Wochenplan – Variante B

**4,25 Punkte – gute Wochenübersicht, noch zu dicht.**

1. **Klaren Bezug zum Datum priorisieren.** „14.–20. Dezember“ stärker gewichten als „Woche 51“. Kalenderwochen sind für die Haushaltsplanung nicht für jeden die wichtigste Orientierung.
2. **Mehrere Mahlzeiten untereinander darstellen**, sobald Platz oder Schriftgröße es erfordern. Insbesondere die geteilte Samstagzeile darf nicht zur dauerhaften Zweispaltenpflicht werden.
3. **Planänderungen einfach machen.** Verschieben, Ersetzen und Entfernen direkt an einer Mahlzeit ermöglichen und verständlich zeigen, wie sich bereits zusammengestellte Einkäufe dadurch ändern.

## 3.7 Einkaufsliste – Variante A

**4,40 Punkte – der entscheidende Differenzierungsbildschirm.**

1. **Die komplette Zutatenzeile antippbar machen**, nicht nur das Kästchen. Abhaken unmittelbar rückgängig machen können, ohne dass die Position unauffindbar verschwindet.
2. **Zusammengezählte Mengen nachvollziehbar machen.** Antippen von „3 Zitronen“ öffnet beispielsweise „1 Ofengemüse + 2 Risotto“. Für Feta: „200 g + weitere Menge nach Geschmack“ statt einer scheinbar vollständigen Summe.
3. **Einfachen Großschriftmodus nach der Idee von D anbieten.** Dabei Zugriff auf die Gesamtliste behalten. Die App darf keine feste Reihenfolge der Supermarktgänge erzwingen.

**Wichtig:** „Habe ich immer“ darf keine automatisch getroffene Vorratsannahme sein. Der Nutzer muss die betreffenden Zutaten selbst bestimmen und jederzeit wieder einblenden können.

## 3.8 Kochbücher – Variante C

**4,50 Punkte – stärkster Einzelentwurf nach der Bewertungsmatrix.**

1. **Suche tatsächlich universell auslegen:** Rezepttitel, Zutaten und Kochbuchnamen. Der sichtbare Suchhinweis muss dem tatsächlichen Suchumfang entsprechen.
2. **Die grauen Untertitel reduzieren.** Das zuletzt enthaltene Rezept nur dort zeigen, wo es der Orientierung hilft. Nicht aus jeder Zeile dieselbe Zweizeilenkomponente machen.
3. **Lange Namen und viele Sammlungen zulassen.** Mehrzeilige Titel, eine eigene Reihenfolge und verständliche Mehrfachzuordnung unterstützen.

## Empfohlene Kombination

| Bildschirm | Gewinner | Punkte | Sinnvolle Übernahme |
|---|---|---:|---|
| 1 Start | C | 3,90 | Ruhe und Lesbarkeit aus B |
| 2 Speichern | B | 4,10 | Anleitung aus A |
| 3 Prüfen | A | 4,30 | Quellenvergleich aus C |
| 4 Rezept | C | 4,25 | Schrittbezogene Mengen aus B |
| 5 Kochmodus | A | 4,45 | Bedienflächen aus B |
| 6 Wochenplan | B | 4,25 | Luftigkeit aus C |
| 7 Einkauf | A | 4,40 | Großdarstellung aus D |
| 8 Kochbücher | C | 4,50 | Reduktion aus A |
| **Durchschnitt** | | **4,27** | |

**[Sicher]** Der Durchschnitt ist das ungewichtete arithmetische Mittel der acht Gewinnerbewertungen. Er ist weder ein Nutzertestergebnis noch eine Prognose für den kommerziellen Erfolg.

---

# 4. Grundstile – Rangfolge

## Gesamtrangfolge

| Rang | Stil | Charakter | Eigenständigkeit | Eignung für die App |
|---:|---|---|---|---|
| **1** | **Stil 1** | Küchenzettel, Drucksache, Rezeptregister | Sehr hoch | Sehr gut |
| **2** | **Stil 4** | Sachliches kariertes Arbeitsheft | Mittel | Gut |
| **3** | **Stil 5** | Modernes Notizbuch, redaktionell | Mittel | Gut |
| **4** | **Stil 3** | Verspieltes grafisches Kochbuch | Hoch | Eingeschränkt |
| **5** | **Stil 2** | Dunkles, sportliches Dashboard | Mittel | Schwach als Hauptstil |

## Platz 1 – Stil 1

**Meine Empfehlung, allerdings nicht unverändert.**

Der Stil besitzt die überzeugendste Verbindung zwischen grafischer Gestaltung und Produktinhalt:

- Abreißkanten erinnern an Einkaufszettel und Rezeptblätter.
- Gepunktete Trennlinien passen zu Listen und Mengen.
- Die tabellarische Zahlendarstellung unterstützt das Zusammenzählen.
- Die Kombination aus kompakter Überschrift und normalem Lesetext erzeugt einen eigenen Rhythmus.
- Eckige Bedienelemente verhindern den üblichen weichen App-Baukastenlook.

Das ist mehr als eine Farbwahl. Der Stil kann eine gemeinsame visuelle Grammatik für Rezept, Einkauf und Wochenplanung bilden.

**Schwächen:** Zu viele Versalien, teilweise sehr kleine Beschriftungen, eine etwas technische, fast industrielle Anmutung. Außerdem zu große farbliche Nähe zur M-Nachzeichnung.

Ich würde Stil 1 behalten, aber etwas menschlicher, großzügiger und essensbezogener gestalten. Kein Austausch gegen die übliche warme Beige-Grün-Kombination.

## Platz 2 – Stil 4

Der stärkste Gegenentwurf für eine breitere, weniger designaffine Zielgruppe.

- Gut erfassbare Überschriften.
- Sachliche, verständliche Anordnung.
- Das Karoraster passt zur Idee eines Haushalts- oder Planungshefts.
- Die blaue Akzentfarbe schafft mehr Abstand zu M.

Das Problem ist seine Austauschbarkeit. Teilweise könnte es sich genauso gut um eine Aufgabenverwaltung, einen Unterrichtsplan oder eine Projekt-App handeln.

**Generikrisiko:** hoch.

## Platz 3 – Stil 5

Die Serifenschrift erzeugt mehr redaktionellen und kulinarischen Charakter. Die rote Heftlinie ist ein cleveres Detail, das zum Produktnamen passt.

Allerdings wirkt die Kombination aus kühlem Hellblau, Violett und dunkler Navigationsleiste etwas konstruiert. Die einzelnen Zutaten passen nicht so selbstverständlich zusammen wie bei Stil 1.

**Ähnlichkeit:** Stil 5 ist Stil 4 in der Grundwirkung zu nah. Beide verwenden helle rechteckige Flächen, feine Linien, ähnliche Informationshierarchien und eine kühle Akzentfarbe. Stil 5 gewinnt Persönlichkeit durch Schrift und Heftlinie, aber nicht durch eine besonders eigenständige Bedienlogik.

## Platz 4 – Stil 3

Stil 3 besitzt durchaus eine erkennbare Persönlichkeit. Die kräftigen Konturen und verspielten Schriftformen sind keine schlechte Gestaltung an sich.

Für diese App sehe ich aber mehrere Probleme:

- Die Rahmen konkurrieren mit den eigentlichen Informationen.
- Die kräftigen Buchstaben verbrauchen viel Platz.
- Die stark gerundeten Bedienelemente und farbigen Punkte wirken stellenweise spielerischer als nötig.
- **[Sicher]** Die Tomatenposition auf der Einkaufskarte ist im Beispiel bereits abgeschnitten.

Für eine kleinere, ausdrücklich verspielte Kochmarke wäre dieser Stil denkbar. Für die breite Zielgruppe von 25 bis 65 Jahren würde ich ihn nicht als Standard wählen.

## Platz 5 – Stil 2

Optisch modern, aber für dieses Produkt am wenigsten überzeugend.

Die Kombination aus Schwarz, Orange, breiter Displayschrift und abgerundeten dunklen Karten erinnert mich eher an Fitness, Sporttracking oder eine moderne Finanz-App.

Dazu kommt die teilweise schlechte Platzausnutzung durch die breite Schrift. Bereits das relativ kurze „Ofengemüse mit Feta“ benötigt zwei große Zeilen.

**Generikrisiko:** sehr hoch im Segment moderner dunkler Dashboard-Apps.

Eine dunkle Darstellung kann im Kochmodus hervorragend funktionieren. Dafür ist Bildschirm 5B der bessere Ausgangspunkt als die Übernahme des kompletten Stils 2.

## Welche Stile sind wirklich eigenständig?

| Stil | Generikrisiko | Hauptproblem |
|---|---|---|
| 1 | Niedrig bis mittel | Farbwelt zu nah an M |
| 2 | Hoch | Dunkles Fitness-/Dashboard-Schema |
| 3 | Mittel | Dekoration verdrängt Funktion |
| 4 | Hoch | Allgemeiner Produktivitäts-App-Look |
| 5 | Mittel | Zu nah an Stil 4, wenig eigener funktionaler Ausdruck |

**Entscheidung:** Stil 1 weiterentwickeln. Die bessere Lesbarkeit von Stil 4 übernehmen, nicht dessen gesamte Gestaltung.

---

# 5. Graustufenprüfung

Die Zuordnung zu M ist **[Sicher]**, da die Graustufenbilder den vorher gezeigten Varianten unmittelbar entsprechen. Wie normale Nutzer die Ähnlichkeit wahrnehmen würden, ist **[Schätzung]**.

Die Graustufenprüfung ist besonders wertvoll, weil sie die leicht austauschbare Akzentfarbe als Unterscheidungsmerkmal weitgehend entfernt.

| Bildschirm | Marktführer | Entwurf | Entspricht | Vermutete Nutzerwahrnehmung |
|---|:---:|:---:|:---:|---|
| 1 Start | X | Y | C | **Eine klar andere App** |
| 2 Speichern | X | Y | B | **Eine Kopie** |
| 3 Prüfen | Y | X | A | **Eine klar andere App** |
| 4 Rezept | X | Y | C | **Eine klar andere App** |
| 5 Kochmodus | X | Y | A | **Eine Kopie** |
| 6 Wochenplan | X | Y | B | **Eine klar andere App** |
| 7 Einkauf | X | Y | A | **Dieselbe App** |
| 8 Kochbücher | Y | X | C | **Eine klar andere App** |

## 5.1 Startseite

**M = X. Entwurf Y wirkt klar anders.**

X ist eine visuelle Rezeptsammlung mit Suche und Bilderraster. Y ist eine Wochenübersicht mit direktem Handlungszugang und Einkaufsinformationen.

Die Wahrnehmung des Produktzwecks ist bereits im ersten Blick unterschiedlich. Das ist echter Abstand.

## 5.2 Rezept speichern

**M = X. Entwurf Y wirkt wie eine Kopie.**

Der hervorgehobene Linkbereich ist eine Verbesserung. Trotzdem erkennt man:

- dieselbe Einblendung über abgedunkeltem Hintergrund,
- sehr ähnliche Importmöglichkeiten,
- weitgehend dieselbe Reihenfolge,
- dieselbe dominierende Listenlogik.

Der Unterschied wirkt eher wie die nächste Version desselben Importdialogs als wie eine vollkommen eigenständige Lösung.

Das ist allerdings auch ein Bereich, in dem vertraute iOS-Interaktionsmuster sinnvoll sind. Ich würde die Bedienbarkeit nicht zugunsten eines künstlichen Abstandspunkts verschlechtern.

## 5.3 Import prüfen

**M = Y. Entwurf X wirkt klar anders.**

Der Stimmungswechsel ist erheblich: rechts eine Vorschau mit Zutaten, links ein strukturierter, ausdrücklich als Prüfung verstandener Arbeitsvorgang.

Fehlerhinweis, Mengenfelder und Einsortierung unterscheiden nicht nur das Aussehen, sondern den Zweck des Bildschirms.

## 5.4 Rezeptansicht

**M = X. Entwurf Y wirkt klar anders.**

Großes Bild und Nährwertkästen gegen kompakte Rezeptkarte, Portionssteuerung und Mengenliste. Der Entwurf vermittelt eine andere Prioritätensetzung und einen anderen Arbeitsablauf.

Hier gelingt Eigenständigkeit ohne Verlust der Vertrautheit besonders gut.

## 5.5 Kochmodus

**M = X. Entwurf Y wirkt wie eine Kopie.**

Die funktionalen Verbesserungen sind deutlich:

- Nummern statt Fortschrittsstrichen,
- größere beschriftete Knöpfe,
- Vorschau auf den nächsten Schritt.

Die grundsätzliche Komposition bleibt jedoch sehr ähnlich: Ausstieg oben, Fortschritt, große aktuelle Anweisung, Zutateninformation, Navigation unten.

Das ist kein Grund, die gute Bedienlogik aufzugeben. Es ist aber ein Grund, das eigene typografische und visuelle System stärker durchzusetzen.

## 5.6 Wochenplan

**M = X. Entwurf Y wirkt klar anders.**

Die separate Datumsspalte, der abgesetzte Einkaufseinstieg, die kompaktere Wochenübersicht und die Darstellung mehrerer Mahlzeiten verändern die Wahrnehmung ausreichend.

Der Abstand ist geringer als bei der Startseite, aber erkennbar.

## 5.7 Einkaufsliste

**M = X. Entwurf Y könnte als dieselbe App wahrgenommen werden.**

Das ist der kritischste Befund der Graustufenprüfung.

Beide Varianten besitzen:

- Überschrift oben links,
- nahezu identische zweigeteilte Umschaltung unmittelbar darunter,
- nach Warengruppen strukturierte Einträge,
- vorgelagerte Abhakfelder,
- kleinere Zusatzinformationen,
- dieselbe Navigationsleiste.

Das Zusammenzählen ist ein echter funktionaler Unterschied. Beim flüchtigen Betrachten sieht man aber zunächst dieselbe App mit einer modernisierten Einkaufsansicht.

**Hier würde ich vor der Freigabe ausdrücklich nacharbeiten.** Beispielsweise die Gruppierung als kompaktes Auswahlmenü in den Kopf verschieben und die Mengen als prägende, durchgehende linke Spalte gestalten. Der eigentliche Produktvorteil muss die visuelle Struktur bestimmen.

## 5.8 Kochbücher

**M = Y. Entwurf X wirkt klar anders.**

Die Umstellung vom visuellen Sammlungsraster auf ein typografisches Register verändert die Bildschirmwirkung grundlegend. Trotz gleicher Such- und Neuanlagefunktion besteht genügend Abstand.

## Zusammenfassung der Graustufenprüfung

| Vermutete Wahrnehmung | Anzahl |
|---|---:|
| Klar andere App | 5 von 8 |
| Eine Kopie | 2 von 8 |
| Dieselbe App | 1 von 8 |

**Mein Urteil:** Ein Bestehen der numerischen Abstandssperre ist nicht gleichbedeutend mit einem überzeugenden Abstand in der Gesamtwahrnehmung. Besonders die Einkaufsliste beweist diesen Unterschied.

Die Graustufenprüfung müsste bei der nächsten Runde tatsächlich unabhängig durchgeführt werden, ohne zuvor die beschrifteten M-Bilder zu zeigen. Nur dann lässt sich die spontane Zuordnung unverfälscht untersuchen.

---

# 6. Gesamturteil

## Wirkt die App vibe-coded oder wie von einer Design-Agentur gestaltet?

**Mein Urteil: eher wie ein bewusst entwickeltes Design-Agentur-Konzept als wie eine typische KI-Standard-App. Aber noch nicht wie ein von einer guten Agentur fertig ausgearbeitetes Produkt.**

Es gibt eine klare gestalterische Idee. Die Schwächen liegen weniger in der Originalität als in ihrer zu konsequenten, teilweise mechanischen Anwendung.

| Merkmal | Urteil |
|---|---|
| Eigene gestalterische Idee | Stark |
| Eigenständigkeit der Produktlogik | Stark bei Importprüfung und Einkauf |
| Eigenständigkeit gegenüber M | Uneinheitlich |
| Typografische Identität | Gut, teilweise übertrieben |
| Lesbarkeit unter realen Bedingungen | Verbesserungsbedürftig |
| Robustheit für acht Sprachen | Noch nicht überzeugend |
| Vertrauen und Fehlerkommunikation | Guter Ansatz, relevante konzeptionelle Fehler |
| Visuelle Wärme und Appetitlichkeit | Noch zu schwach |
| Vermeidung typischer KI-Muster | Gut |
| Produktionsreife | Noch nicht gegeben |

### Was gegen den KI-Standardlook spricht

- Die Gestaltung basiert auf einer durchgängigen Drucksachen- und Papieridee.
- Die Startseite hat einen konkreten Bezug zum tatsächlichen Wochenablauf.
- Zeit, Mengen, Quellen und Gruppierung werden als funktionale Gestaltungsmittel benutzt.
- Die Importprüfung zeigt eine produktspezifische Problemstellung statt allgemeiner Erfolgs- und Warnmeldungen.
- Der Kochmodus berücksichtigt tatsächlich eine andere Nutzungssituation als die Rezeptverwaltung.
- Die App ist nicht mit dekorativen Illustrationen und bedeutungslosen Kennzahlen überladen.

### Was weiterhin unfertig oder generiert wirkt

**1. Zu viele stilistische Signale gleichzeitig.**

Versalien, Monoschrift, gepunktete Linien, Konturen, Abreißkanten, rote Markierungen, Metadaten und schwarze Balken beanspruchen teilweise gleichzeitig Aufmerksamkeit.

Eine gute Art Direction erkennt man auch daran, welche Gestaltungsmittel bewusst weggelassen werden.

**2. Die App sieht stellenweise mehr nach Bestandsverwaltung als nach Kochen aus.**

Die derzeitigen Bilder verwenden abstrakte Farbflächen statt tatsächlicher Rezeptfotos. Damit lässt sich die spätere emotionale Wirkung nicht ausreichend beurteilen. Gerade bei Rezepten ist die Erwartung, etwas Leckeres zu essen, ein wesentlicher Teil des Nutzungserlebnisses.

**3. Zu viele kleine Texte werden zur Voraussetzung für das Verständnis.**

Quellen, Mengenhinweise, Importkontingent, Wochentage und Warnungen sind häufig sehr klein. Die App soll aber auch von Menschen verwendet werden, die das Telefon nicht unmittelbar vor die Augen halten.

**4. Fast alle Entwürfe zeigen den bequemen Idealzustand.**

Die entscheidenden schwierigen Zustände fehlen:

- keine gespeicherten Rezepte,
- keine geplante Woche,
- unvollständiger Import,
- sehr lange Rezeptnamen,
- mehr als zehn Kochschritte,
- nicht zusammenzählbare Maßeinheiten,
- große Systemschrift,
- lange übersetzte Schaltflächen,
- ausgeschöpftes kostenloses Importkontingent.

Gerade an diesen Zuständen wird sich zeigen, ob das Gestaltungssystem wirklich trägt.

**5. Die eigene Marke ist schwächer als die eigene Gestaltung.**

Auf der favorisierten Startseite steht prominent „DIESE WOCHE“, nicht „Rezeptheft“. Die App hat zudem noch kein erkennbares eigenes Zeichen. Ein Personensymbol suggeriert eine Kontofunktion, obwohl das Produkt ausdrücklich ohne Konto arbeitet.

Das ist verschenktes Markenpotenzial.

---

## Die zwei stärksten eigenen Markenzeichen auf der Startseite

### 1. Der Wochenstreifen mit eingebauter Essensplanung

**Stärkstes funktionales Markenzeichen.**

Die Verbindung von Datum, belegten und freien Tagen, heutigem Essen und direkter Kochhandlung ist der eigenständigste Teil der Startseite.

Der Wochenstreifen sollte nicht einfach ein kleiner Kalender sein, sondern die visuelle Kurzfassung der persönlichen Küchenwoche.

Dafür muss er:

- auch ohne Farbe verständlich sein,
- geplante und freie Tage eindeutig unterscheiden,
- zur Auswahl eines Tages dienen,
- bei großer Schrift eine geeignete Alternative besitzen.

**Warum er stark ist:** Er erklärt den Produktgedanken bereits durch seine Anordnung. Nicht nur Rezepte speichern, sondern aus gespeicherten Rezepten tatsächlich eine Woche machen.

### 2. Der abreißbare Rezept- und Einkaufszettel

**Stärkstes visuelles Markenzeichen.**

Die Kombination aus Papierfläche, Abreißkante, Mengenstruktur und typografischen Trennlinien ist ein nachvollziehbares Motiv, das direkt mit dem Namen Rezeptheft zusammenhängt.

Es kann über mehrere Bildschirme hinweg wiedererkennbar bleiben, ohne dass alle Bildschirme gleich aussehen müssen.

Ich würde die Abreißkante allerdings **ausschließlich für echte Rezept- und Einkaufsinhalte** einsetzen. Nicht als universelle Dekoration für Einstellungen, Hinweise, Abo-Angebote und jede beliebige Liste.

**Warum er stark ist:** Das Motiv kann auch ohne Akzentfarbe, ohne Logo und ohne dekorative Illustrationen funktionieren.

---

## Abschließende Entscheidung

| Entscheidung | Empfehlung |
|---|---|
| Grundstil | **Stil 1 weiterentwickeln** |
| Bildschirmkombination | **C – B – A – C – A – B – A – C** |
| Eigenes funktionales Leitmotiv | Persönliche Küchenwoche |
| Eigenes visuelles Leitmotiv | Rezeptblatt und Einkaufszettel |
| Stärkster Produktvorteil | Nachvollziehbar zusammengezählte Einkaufszutaten |
| Größtes Ähnlichkeitsrisiko | Einkaufsliste und gemeinsame Navigation |
| Größtes Bedienrisiko | Kleine Schrift und zu hohe Informationsdichte |
| Größtes Vertrauensrisiko | Scheinbar sichere Importerkennung und erfundene Mengen |
| Freigabe für nächste Designrunde | **Ja** |
| Freigabe für unveränderte Umsetzung | **Nein** |

**Mein abschließender Rat:** Nicht noch mehr unterschiedliche Gestaltungsideen produzieren. Die richtige Richtung ist erkennbar. Jetzt muss bewiesen werden, dass diese Richtung auch mit echten Rezeptfotos, schwierigen Importen, großen Schriftgrößen, langen Übersetzungen und einer unvollständig geplanten Woche funktioniert.

Die App braucht nicht mehr Originalität um jeden Preis. Sie braucht **weniger gestalterischen Lärm, mehr Vertrauen in ihre eigenen funktionalen Stärken und einen deutlicheren Abstand dort, wo die Ähnlichkeit zu M trotz bestandener Punktprüfung noch sichtbar ist.**
