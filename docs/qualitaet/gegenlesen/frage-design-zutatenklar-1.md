# Gegenlesen: frage-design-zutatenklar-1

Stand: 2026-12-14 15:22 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-zutatenklar-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-1.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-2.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-3.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-4.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-grau-1.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-grau-2.jpg docs/qualitaet/gegenlesen/eingabe/design-zutatenklar/zutatenklar-stile.jpg · geschätzte Kosten: 0.54 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Einzelbewertung der vier Bildschirme und Varianten A–D

**Bewertungsgrundlage:** ausschließlich die mitgelieferten Entwürfe, einschließlich der Nachzeichnung M. Ich bewerte nicht die tatsächliche aktuelle Version von Yuka.

- **[Sicher]** Direkt auf den Bildern erkennbare Eigenschaften, Texte und rechnerische Ergebnisse.
- **[Erfahrungswissen]** Gestaltungs- und Bedienprinzipien aus meinem vorhandenen Wissen, hier nicht extern überprüft.
- **[Einschätzung]** Punkte, Sperrentscheidungen, erwartete Nutzerreaktionen und Empfehlungen. Es liegen weder Nutzertests noch funktionierende Prototypen vor.

Die Bewertung ist bewusst streng. Eine **3** bedeutet brauchbar, eine **4** gut und eine **5** außergewöhnlich gut für den konkreten Einsatzzweck. Eigenständigkeit bewerte ich gegenüber M und verbreiteten Gestaltungsmustern; eine Ähnlichkeit mit sämtlichen anderen Apps kann ich nicht ausschließen.

| Kürzel | Kriterium | Gewicht |
|---|---|---:|
| A | Hauptaufgabe schnell erledigt | 25 % |
| B | Lesbarkeit im tatsächlichen Einsatz | 20 % |
| C | Ehrlichkeit und Vertrauen | 15 % |
| D | Vertrauter Ablauf, unabhängig vom Aussehen | 10 % |
| E | Eigenständigkeit | 20 % |
| F | Technische Robustheit und Lokalisierbarkeit | 10 % |

**Summe = 0,25 A + 0,20 B + 0,15 C + 0,10 D + 0,20 E + 0,10 F.**

Die Sperrprüfung aus Aufgabe 2 ist bereits in die Tabellen integriert. Die Einzelbegründung folgt anschließend.

### Bildschirm 1 – Startseite

Hauptaufgabe: Im Laden unmittelbar verstehen, was zu fotografieren ist, für wen geprüft wird und wie die Aufnahme beginnt.

| Variante | A | B | C | D | E | F | Summe / 5 | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 2 | 2 | 3 | 2 | 5 | 2 | 2,75 | 5/6 | 5/6 | 0 | Ja |
| B | 4 | 5 | 2 | 4 | 3 | 4 | 3,70 | 5/6 | 4/6 | 0 | Ja |
| **C** | **4** | **4** | **4** | **4** | **5** | **3** | **4,10** | **5/6** | **5/6** | **1** | **Ja** |
| D | 4 | 3 | 3 | 5 | 2 | 3 | 3,25 | 3/6 | 3/6 | 1 | **Nein** |

**A – Interessante Gestaltung, falsche Priorität.**  
Die letzte Prüfung dominiert den Bildschirm. „Neue Liste“ klingt nach Einkaufszettel, nicht nach Kamera. Die schmale rechte Aktionsspalte ist für lange Übersetzungen und große Schrift ungeeignet. Als Detailansicht interessante Ideen, als Einstieg ungeeignet.

**B – Schnell verständlich, aber strategisch falsch formuliert.**  
Die lesbarste Startseite mit der eindeutigsten Schaltfläche. Allerdings suggeriert „Darf ich das essen?“ eine Autorität, die das Produkt ausdrücklich nicht beanspruchen soll. Das gilt besonders bei religiösen Ernährungsweisen. Zudem wirken große Frage, zwei gestapelte Schaltflächen und eine kleine Statistik wie eine relativ gewöhnliche App-Landingpage.

**C – Der stärkste Produktentwurf.**  
Das Aufnahmefeld ist als Zutatenverzeichnis gestaltet. Man versteht die Methode, erkennt den Unterschied zum Barcode-Scanner und sieht die ausgewählten Ernährungsweisen. Die letzten Prüfungen sind nützlich, ohne die Hauptaufgabe zu verdrängen. Schwächen: zu viele Rahmen ineinander, kleine Hilfstexte, unnötig lange Beschriftung im Aufnahmefeld.

**D – Der vertrauteste, aber am wenigsten eigene Einstieg.**  
Die unmittelbar sichtbare Kamera ist funktional attraktiv. Die Ähnlichkeit zu M bleibt trotz gelbem Rahmen und eigener Verlaufsliste deutlich. Ein sichtbarer Auslöser fehlt. Ob automatisch aufgenommen wird, erschließt sich nicht.

**Entscheidender Punkt:** C gewinnt nicht, weil eine zusätzliche Seite vor der Kamera grundsätzlich besser wäre. Sie gewinnt, weil sie das neuartige Prüfverfahren erklärt und dabei eine eigene visuelle Identität erzeugt. Bei häufigen Nutzern sollte der direkte Kamerazugang erhalten bleiben.

---

### Bildschirm 2 – Ergebnis

Hauptaufgabe: Innerhalb kurzer Zeit erkennen, welche Ernährungsweise betroffen ist, welche Zutat dafür verantwortlich ist, wie sicher das Ergebnis ist und was man bei Unsicherheit tun kann.

| Variante | A | B | C | D | E | F | Summe / 5 | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 4 | 4 | 2 | 4 | 4 | 2 | 3,50 | 5/6 | 4/6 | 0 | Ja |
| **B** | **5** | **4** | **2** | **4** | **5** | **3** | **4,05** | **6/6** | **4/6** | **0** | **Ja** |
| C | 3 | 5 | 1 | 4 | 3 | 4 | 3,30 | 5/6 | 4/6 | 0 | Ja |
| D | 2 | 2 | 1 | 2 | 5 | 2 | 2,45 | 5/6 | 4/6 | 0 | Ja |

**A – Gute Trennung der Ernährungsweisen, schlechte Skalierung.**  
Die beiden Ergebnisspalten sind für genau diesen Beispieldatensatz verständlich. Bei drei oder vier ausgewählten Ernährungsweisen, langen Übersetzungen oder größerer Schrift wird das System schwierig. Die vollständige gelesene Zutatenliste fehlt als sichtbarer Nachweis.

**B – Klar bester Aufbau, aber mit einem gravierenden Vertrauensproblem.**  
Ergebnis → erkannte Zutaten → markierte Fundstellen → nummerierte Begründungen → nächste Handlung. Das ist eine sinnvolle Informationsreihenfolge. Die Verknüpfung zwischen Originalwortlaut und Erläuterung ist das stärkste funktionale Gestaltungselement aller gezeigten Bildschirme.

Die beiden Aktionen unten sind außerdem für die Einhandbedienung besser platziert als bei A, C und D.

**C – Sehr auffällig, zu autoritär.**  
Der rote Balken liefert die schnellste visuelle Warnung, wirkt aber wie eine abschließende Verurteilung. Die eigentliche Begründung und die Unterschiede zwischen den Ernährungsweisen werden visuell nachgeordnet. Ausgerechnet „Hersteller fragen“ fehlt als sichtbare Aktion.

**D – Grafisch originell, praktisch schwach.**  
Der Stempel besitzt Wiedererkennungswert, aber die große leere Fläche darunter ist verschenkter Platz. Der Bezug zu den einzelnen Ernährungsweisen fehlt. Ein Stempel vermittelt zudem eine amtliche Endgültigkeit, die hier sachlich nicht angemessen ist.

#### Der schwerwiegendste Fehler im gesamten Entwurf

**[Sicher]** Die Bilder behaupten einerseits „Halal NEIN“, nennen andererseits bei Gelatine eine unbekannte Herkunft und bei E471 eine mögliche tierische Herkunft.

**[Einschätzung]** Aus der dargestellten Begründung lässt sich dieses definitive Halal-Ergebnis nicht ausreichend ableiten. Eine unbekannte Herkunft ist zunächst eine unbekannte Herkunft. Die App muss zwischen einer festgestellten Eigenschaft und einer vom Nutzer gewählten Vorsichtsregel unterscheiden.

Für das gezeigte Beispiel wäre die Darstellung in dieser Richtung ehrlicher:

| Ernährungsweise | Ergebnis | Sichtbare Begründung |
|---|---|---|
| Halal | **Ungeklärt** | Herkunft der Gelatine und von E471 nicht angegeben. |
| Vegetarisch | **Passt nicht** | Gelatine und Karmin gefunden. |

Weitere einschlägige Zutaten und die konkret gewählten Prüfregeln müssten selbstverständlich ebenfalls berücksichtigt werden.

Auch die Fußzeile „Nur ein Siegel belegt halal oder koscher“ ist zu pauschal. Besser:

> Die Zutatenliste allein ermöglicht keine vollständige Halal- oder Koscher-Prüfung.

**Keine der vier Ergebnisvarianten sollte mit den gezeigten Aussagen unverändert veröffentlicht werden.** B ist der Gewinner des Layoutvergleichs, nicht bereits ein freigabefähiges Ergebnis.

---

### Bildschirm 3 – Verlauf

Hauptaufgabe: Ein bereits geprüftes Produkt wiederfinden, dessen Status verstehen und offene Herstelleranfragen weiterbearbeiten.

| Variante | A | B | C | D | E | F | Summe / 5 | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 4 | 3 | 2 | 4 | 4 | 2 | 3,30 | 5/6 | 3/6 | 1 | Ja |
| B | 3 | 3 | 3 | 4 | 4 | 2 | 3,20 | 5/6 | 2/6 | 1 | **Nein** |
| **C** | **4** | **3** | **4** | **4** | **4** | **3** | **3,70** | **5/6** | **3/6** | **1** | **Ja** |
| D | 2 | 3 | 2 | 2 | 4 | 4 | 2,80 | 5/6 | 4/6 | 1 | Ja |

**A – Hübsche Statistik, fraglicher Nutzen.**  
Die Strichzählung ist eigenständig und passt zum redaktionellen Stil. Sie beantwortet aber nicht die wichtigste Frage im Verlauf: „Wie hieß nochmal das Produkt von gestern?“

Hinzu kommt ein sachliches Problem: Die Zusammenfassung zeigt drei Ergebniskategorien, die Liste darunter enthält mit „Unvollständig“ eine vierte. Wie diese gezählt wird, bleibt unklar. Die dreispaltige Statistik ist bei großer Schrift anfällig.

**B – „Mein Regal“ ist eine mögliche spätere Funktion, kein guter Verlauf.**  
Die drei weitgehend leeren Rechtecke verbrauchen viel Platz. Es bleibt offen, ob dies Favoriten, zuletzt gekaufte Produkte oder Empfehlungen sind. Die Statusfarbe am unteren Rand der Rechtecke ist zu wenig selbsterklärend.

**C – Beste Verbindung zwischen Prüfung und tatsächlicher Problemlösung.**  
Die offene Herstelleranfrage hat einen konkreten Nutzen und einen nächsten Schritt. Das ist ein echter Unterschied zum Marktführer, nicht bloß eine andere Darstellung desselben Verlaufs. Das Prinzip ist auch geschäftlich interessanter als eine Statistik, weil die App nach dem Einkauf weiterhin einen Zweck hat.

**D – Falsche Abstraktionsebene.**  
Der Nutzer erinnert sich wahrscheinlich eher an Fruchtgummi oder Haferkekse als an den genauen Prüfungstag. Die Variante zwingt ihn zunächst zur Auswahl eines Datums. „Einkäufe“ ist zudem nicht korrekt: Eine Produktprüfung bedeutet nicht, dass das Produkt gekauft wurde. Die farbigen Striche sind ohne Erklärung schwer verständlich.

**Schwäche aller vier Varianten:** M bietet eine sichtbare Suche, Zutatenklar nicht. Das ist kein sinnvoller Preis für Eigenständigkeit. Eine Verlaufssuche sollte übernommen werden – funktional, nicht gestalterisch.

---

### Bildschirm 4 – Profil

Hauptaufgabe: Ernährungsweisen und Prüfregeln verständlich einstellen, kontrollieren und ändern.

| Variante | A | B | C | D | E | F | Summe / 5 | Abstand sichtbar | Aufbau | KI-Muster | Besteht |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| A | 2 | 4 | 2 | 2 | 4 | 2 | 2,80 | 5/6 | 3/6 | 0 | Ja |
| B | 3 | 2 | 2 | 2 | 5 | 3 | 2,95 | 5/6 | 4/6 | 1 | Ja |
| **C** | **5** | **4** | **3** | **4** | **4** | **4** | **4,10** | **5/6** | **4/6** | **1** | **Ja** |
| D | 4 | 4 | 3 | 5 | 2 | 4 | 3,55 | 5/6 | 2/6 | 1 | **Nein** |

**A – Ein Werbesatz statt einer Einstellungsseite.**  
Die große Ich-Aussage ist einprägsam, aber die Bearbeitbarkeit der gelb unterstrichenen Wörter ist nicht eindeutig. Grammatikalisch zusammengesetzte Sätze aus variablen Ernährungsweisen und Prüfregeln sind zudem für acht Sprachen unnötig aufwendig. „Ich esse halal und vegetarisch, übliche Auslegung“ klingt bereits auf Deutsch konstruiert.

**B – Originell, aber semantisch riskant.**  
Durchgestrichene Zutaten demonstrieren die Ausschlussidee. Sie sind trotzdem schlecht lesbar und können unterschiedliche Bedeutungen haben: verboten, deaktiviert, gelöscht oder nicht berücksichtigt. Eine komplexe Ernährungsweise als kurze Liste durchgestrichener Stoffe darzustellen, erzeugt zusätzlich falsche Vollständigkeit.

**C – Die einzige Variante, die die eigentliche Prüfkonfiguration direkt zeigt.**  
Mehrfachauswahl, sichtbare Regeln und eine verständliche Verbindung zur späteren Prüfung. „Prüfauftrag“ besitzt eine eigene, zum Produkt passende Sprache. Die Kästchen vermitteln eine aktive Konfiguration statt eines gewöhnlichen Nutzerkontos.

Abzüge gibt es für „Üblich/Streng“, die teilweise vereinfachten Erläuterungen und die nicht überprüfbare Datenschutzaussage.

**D – Solide Standard-Einstellungen, aber austauschbar.**  
Leicht zu entwickeln, leicht zu übersetzen, vertraut. Das ist durchaus wertvoll. Allerdings sind die wichtigsten Einstellungen hinter weiteren Ebenen verborgen, und die Seite könnte mit geringfügig anderen Begriffen zu fast jeder Abo-App gehören.

---

## 2. Sperrregeln je Variante

### Auslegung der Sperrregeln

**[Einschätzung]** Ich zähle erkennbare Unterschiede, nicht bloß kosmetische Änderungen. Eine neue Farbe für denselben Kamerarahmen ist kein neuer Aufbau. Drei unterschiedliche Texte in einer unveränderten Liste sind nicht drei Strukturunterschiede.

Bei nicht sichtbaren Interaktionen vergebe ich keine zusätzlichen Unterschiedspunkte auf Verdacht.

**Sichtbarer Abstand:**

- **Fa** = Farbwelt
- **Sch** = Schrift
- **Fo** = Formen
- **Sy** = Symbole
- **St** = Startanordnung beziehungsweise erster sichtbarer Inhaltsbereich
- **Wo** = Wortwahl

**Aufbau:** a–f entsprechend dem Auftrag. Eine eigenständige Aufteilung der Bildschirme (f) rechne ich nur dort an, wo die gezeigte Zusammenführung oder Trennung von Funktionen erkennbar ist.

### Einzelprüfung

| Bildschirm | Var. | Sichtbare Unterschiede | Aufbau anders | Erkanntes KI-Muster | Urteil |
|---|:---:|---|---|---|---|
| Start | A | Fa, Sch, Fo, St, Wo | a, b, d, e, f | – | Bestanden |
| Start | B | Fa, Sch, Fo, St, Wo | a, b, d, e | – | Bestanden |
| Start | C | Fa, Sch, Fo, St, Wo | a, b, d, e, f | Wiederholte Titel mit grauer Unterzeile im Verlauf | Bestanden |
| Start | D | Sch, Fo, Wo | b, e, f | Wiederholte Titel mit grauer Unterzeile | **Sichtbarer Abstand zu klein** |
| Ergebnis | A | Fa, Sch, Fo, St, Wo | a, b, d, e | – | Bestanden |
| Ergebnis | B | Fa, Sch, Fo, Sy, St, Wo | a, b, d, e | – | Bestanden |
| Ergebnis | C | Fa, Sch, Fo, St, Wo | a, b, d, e | – | Bestanden |
| Ergebnis | D | Fa, Sch, Fo, St, Wo | a, b, d, e | – | Bestanden |
| Verlauf | A | Fa, Sch, Fo, St, Wo | b, c, e | Wiederholte Titel mit grauer Unterzeile | Bestanden |
| Verlauf | B | Fa, Sch, Fo, St, Wo | b, e | Wiederholte Titel mit grauer Unterzeile | **Aufbau zu ähnlich** |
| Verlauf | C | Fa, Sch, Fo, St, Wo | b, d, e | Wiederholte Titel mit grauer Unterzeile | Bestanden |
| Verlauf | D | Fa, Sch, Fo, St, Wo | a, b, c, e | Gleichförmiges Abstands-/Zeilenraster | Bestanden |
| Profil | A | Fa, Sch, Fo, St, Wo | a, b, e | – | Bestanden |
| Profil | B | Fa, Sch, Fo, St, Wo | a, b, d, e | Gleichförmiges Abstands-/Zeilenraster | Bestanden |
| Profil | C | Fa, Sch, Fo, St, Wo | a, b, d, e | Wiederholte Titel mit grauer Unterzeile | Bestanden |
| Profil | D | Fa, Sch, Fo, St, Wo | b, e | Gleichförmiges Abstands-/Zeilenraster | **Aufbau zu ähnlich** |

### Begründung der drei Sperren

**1D – Startseite:**  
Die große dunkle Kameraansicht mit hellem rechteckigem Suchfeld und unmittelbarer Aufnahmeaufforderung übernimmt den stärksten visuellen Eindruck von M. Dass darunter eine eigene Verlaufsliste steht, schafft strukturellen Abstand, aber noch keinen ausreichenden visuellen Abstand.

**3B – Verlauf:**  
Unterhalb des vorgeschalteten Regals bleibt die gewöhnliche chronologische Produktliste das bestimmende Element. Das Regal verändert Anordnung und Gruppierung, aber weder die eigentliche Verlaufsmechanik noch eine erkennbare Hauptaktion. Die farbigen Unterkanten der drei Rechtecke werte ich nicht als eigenständiges Diagramm.

**4D – Profil:**  
Die Darstellung bleibt eine herkömmliche vertikale Einstellungsübersicht. Statt Konto, Premium und Warnungen erscheinen andere Einstellungsbegriffe. Das genügt für die visuelle, aber nicht für die strukturelle Sperre.

### Wo ich den Sperrregeln selbst widerspreche

**[Erfahrungswissen]** Als internes Gegenmittel gegen bequemes Nachbauen sind die Regeln nützlich. Als allgemeiner Qualitätsmaßstab sind sie zu mechanisch.

Drei Beispiele:

- Gleichmäßige Zeilenabstände sind bei einer Liste häufig richtig und kein Beweis für KI-Gestaltung.
- Eine graue zweite Zeile kann notwendige Zusatzinformationen enthalten. Sie nur wegen einer Verbotsliste zu entfernen, würde die Informationsqualität verschlechtern.
- Eine vertraute Einstellungsseite wie 4D ist nicht automatisch schlecht. Sie fällt hier aufgrund der ausdrücklich gestellten Eigenständigkeitsanforderung durch.

Die gemeinsame Navigation mit Lupe, Verlaufssymbol, Etikett und Person ist M auffällig ähnlich. Das zusätzliche Buchsymbol und die schwarze Fläche reichen mir nicht, um bei sämtlichen Varianten einen eigenen Symbolstil anzurechnen.

**Wichtig:** Die bestandenen Sperrregeln sind weder eine Apple-Freigabe noch ein rechtlicher Nachweis ausreichender Eigenständigkeit. Sie sind ein projektspezifischer Designfilter.

---

## 3. Platz 1 je Bildschirm mit konkreten Verbesserungen

| Bildschirm | Platz 1 | Punkte | Entscheidender Vorteil |
|---|:---:|---:|---|
| 1 – Startseite | **C** | 4,10 | Die Methode selbst wird zum erkennbaren Design. |
| 2 – Ergebnis | **B** | 4,05 | Nachvollziehbare Verbindung zwischen Zutaten und Begründungen. |
| 3 – Verlauf | **C** | 3,70 | Offene Herstelleranfragen schaffen einen echten Zusatznutzen. |
| 4 – Profil | **C** | 4,10 | Die Prüfregeln sind direkt sichtbar und bearbeitbar. |

### 1C – Startseite

1. **Das Aufnahmefeld vereinfachen.**  
   Den äußeren schwarzen Etikettrahmen behalten, den inneren gestrichelten Rahmen reduzieren oder entfernen. Statt „Hier tippen und Liste fotografieren“ eine große, eindeutig bedienbare Aktion **„Zutatenliste fotografieren“**. Die gesamte Fläche muss antippbar sein.

2. **Den erklärenden Text auf das Wesentliche konzentrieren.**  
   „Was steht drin?“ behalten. Darunter gut lesbar: **„Ohne Barcode. Auch bei Importware.“** Den Hinweis „1–4 Fotos“ unmittelbar an die Aufnahmeaktion setzen. „Rückseite flach halten“ streichen: Bei Flaschen, Dosen und flexiblen Verpackungen ist das oft keine brauchbare Anweisung.

3. **Die Navigation eindeutig machen.**  
   Aktuell konkurrieren „Prüfen“, das zentrale unbeschriftete Etikettensymbol und das Aufnahmefeld. Das sind drei vermeintliche Einstiege in dieselbe Aufgabe. Auf vier verständliche Bereiche reduzieren: **Prüfen · Verlauf · Lexikon · Profil**. Falls ein zentraler Kamera-Knopf bleibt, muss er einen klar anderen Zweck haben, etwa den direkten Kamerastart ohne Startseite.

### 2B – Ergebnis

1. **Das pauschale Gesamturteil durch Ergebnisse je Ernährungsweise ersetzen.**  
   Die Zustände „Passt nicht“, „Ungeklärt“ und „Kein entsprechender Hinweis gefunden“ müssen unterscheidbar sein. „Unvollständig gelesen“ ist dagegen ein Zustand der Erkennung, kein Ernährungsergebnis. Bei vier ausgewählten Ernährungsweisen untereinander statt in einer engen Zeile darstellen.

2. **Erkannte Zutaten als überprüfbaren Nachweis gestalten.**  
   Gelbe Markierungen und Nummern unbedingt behalten. Die Verbindung zur jeweiligen Erklärung antippbar machen. „Zutaten, ganz gelesen“ nur anzeigen, wenn diese Aussage tatsächlich abgesichert ist. Bei fehlenden oder unscharfen Abschnitten deutlich **„Weiteres Foto nötig“** anbieten.

3. **Die untere Aktionsleiste behalten, aber präziser machen.**  
   **„Hersteller fragen“** und **„Weiteres Produkt prüfen“**. Bei einwandfreier eindeutiger Prüfung darf die zweite Aktion dominieren, bei ungeklärten Zutaten die erste. Auf kleinen Geräten und bei großer Schrift müssen die Aktionen auch untereinander funktionieren.

### 3C – Verlauf

1. **Eine Suche ergänzen.**  
   Direkt unter „Verlauf“ eine schlichte Suchzeile für Produkt, Marke oder Zutat. Keine dekorative Suchkarte nötig.

2. **Die offene Anfrage als tatsächlichen Arbeitsvorgang behandeln.**  
   Beispielsweise:  
   **„1 Anfrage offen“**  
   Waldbeer-Fruchtgummi · Gelatine, E471  
   **„Antwort eintragen“**  
   Bei keiner offenen Anfrage den gesamten Bereich ausblenden, nicht durch einen dekorativen Leerzustand ersetzen.

3. **Die dreispaltige Produktzeile auflösen.**  
   Produktname und Status größer darstellen; Datum und Erläuterung darunter. Momentan konkurrieren Datum links, Produktname mittig und teilweise lange Statuswörter rechts um dieselbe Breite. Außerdem sollte „Unvollständig“ sichtbar zur Aktion „Foto ergänzen“ führen.

### 4C – Profil

1. **„Üblich/Streng“ durch konkrete Regeln ersetzen.**  
   Wer legt „üblich“ fest? Für welche religiöse Tradition, welche persönliche Praxis und welches Land? Besser ist eine konkrete Einstellung wie **„Bei unbekannter Herkunft“** mit nachvollziehbaren Optionen, etwa „Als ungeklärt anzeigen“ oder „Vorsorglich ausschließen“. Die zugrunde liegende Unsicherheit muss auch bei vorsorglichem Ausschluss sichtbar bleiben.

2. **Die Auswahl verständlicher und leichter bedienbar machen.**  
   Ganze Zeilen antippbar, ausgewählte Kästchen mit eindeutigem Haken statt kleinem Kreuz. Kurze Erläuterungen beibehalten, zusätzliche Prüfdetails bei Bedarf aufklappen. Keine vier gleichzeitig sichtbaren Regelkataloge.

3. **Profilverwaltung und Vertrauen sauber ergänzen.**  
   Sprache, Abo-Verwaltung und Datenschutz unterhalb des Prüfauftrags als sekundäre Einstellungen. Die Aussage „Zur Auswertung geht nur das Foto“ darf erst verwendet werden, wenn die tatsächliche technische Umsetzung einschließlich übertragener Metadaten und weiterer Dienste dazu passt.

### Übergreifende Voraussetzung für alle vier Gewinner

**[Erfahrungswissen]** Die gezeigten Entwürfe nutzen die verfügbare Höhe sehr schlecht. Mehrere Bildschirme lassen die untere Hälfte weitgehend leer, während wichtige Texte im oberen Bereich extrem klein gesetzt sind.

Das ist kein besonders großzügiges Editorial Design. Es ist derzeit teilweise **zu stark verdichteter Inhalt mit anschließendem ungenutztem Platz**.

Meine Entwicklungsziele, ausdrücklich als Empfehlungen und nicht als behauptete Store-Vorschriften:

| Element | Empfohlenes Ausgangsziel |
|---|---|
| Zutaten und Begründungen | ca. 16–17 pt |
| Wichtige Statusinformationen | ca. 15–17 pt, nicht ausschließlich farbcodiert |
| Sekundäre Informationen | möglichst 14 pt oder größer |
| Touchflächen | mindestens etwa 44 × 44 pt |
| Überschriften | Großbuchstaben gezielt, nicht für längere Sätze |
| Zeilen und Schaltflächen | dynamische Höhe, kein Abschneiden wichtiger Texte |
| Kleine Displays | vertikale Umordnung statt immer weiterer Verkleinerung |
| Lokalisierung | echte Übersetzungen und vergrößerte Systemschrift früh testen |

Falls Arabisch oder Hebräisch zu den acht Sprachen gehören, müssen zusätzlich Schreibrichtung, gemischte Texte mit E-Nummern, die Darstellung der Fußnotenziffern und geeignete Schriftalternativen geprüft werden. Der vorgeschlagene Schriftmix allein löst diese Aufgabe nicht.

---

## 4. Graustufen-Bilder

**[Sicher]** Die Zuordnung ist durch direkten Vergleich mit den farbigen Vorlagen möglich.  
**[Einschätzung]** Die Wahrnehmung durch einen normalen Nutzer ist eine Prognose, kein Ergebnis einer tatsächlichen Befragung.

| Paar | Marktführer | Eigener Entwurf | Variante | Erwartete Wahrnehmung | Sicherheit der Einschätzung |
|---|:---:|:---:|:---:|---|---|
| 1 | **X** | Y | 1C | **Eine klar andere App** | Hoch |
| 2 | **X** | Y | 2B | **Eine klar andere App** | Sehr hoch |
| 3 | **X** | Y | 3A | **Eine klar andere App** | Mittel |
| 4 | **Y** | X | 4C | **Eine klar andere App** | Hoch |

### Paar 1 – Startseite

X besteht aus einer nahezu bildschirmfüllenden dunklen Kamera mit abgerundetem Suchfeld. Y sieht aus wie ein schwarz-weißes Zutatenetikett mit Aufnahmefunktion und Prüfverlauf.

Die Unterschiede sind bereits an der Flächenverteilung erkennbar. Farbe wird zur Unterscheidung nicht benötigt.

**Urteil:** klar andere App.

### Paar 2 – Ergebnis

Der stärkste Abstand im gesamten Vergleich.

X zeigt Produktbild, Zahl, Bewertungskategorien und Alternativen. Y zeigt ein sprachliches Ergebnis, die tatsächlichen Zutaten, Erläuterungen und eine zweigeteilte Aktionsleiste.

Selbst bei vollständiger Entfernung der Farbe bleiben zwei unterschiedliche Produktkonzepte erkennbar.

**Urteil:** klar andere App.

### Paar 3 – Verlauf

Das kritischste Paar. Beide Seiten heißen „Verlauf“, enthalten eine vertikale Produktliste und verwenden eine ähnliche untere Navigation. Allein anhand des unteren Bildschirmbereichs wäre die Verwandtschaft auffällig.

Die Strichstatistik, Datumsangaben, starke Linientrennung und ausgeschriebenen Ergebnisse schaffen aber ausreichend Abstand. Auch die fehlenden Produktabbildungen verändern den Eindruck.

**Urteil:** eher klar andere App als Kopie. Hier ist der Abstand am geringsten.

### Paar 4 – Profil

X ist eine Konfiguration für einen konkreten Prüfauftrag; Y eine Konto- und Premiumübersicht mit Einstellungszeilen. Die Seiten erfüllen bereits auf den ersten Blick unterschiedliche unmittelbare Aufgaben.

**Urteil:** klar andere App.

### Aussagekraft dieses Tests

Die Graustufenprobe spricht für den Entwurf. Trotzdem ist sie kein vollständig blinder Wahrnehmungstest: Die farbigen Vorlagen mit beschriftetem M waren zuvor sichtbar.

**Wichtiger zusätzlicher Befund:** Die gelben Markierungen auf 2Y sind in Graustufen relativ schwach. Die roten hochgestellten Ziffern verlieren ebenfalls ihre Farbhervorhebung. Die Zuordnung bleibt durch die Nummerierung zwar grundsätzlich erhalten, sollte aber durch typografische Betonung oder eine feine Unterstreichung zusätzlich abgesichert werden.

Das ist ein funktionaler Grund, die Farbe niemals als alleinigen Informationsträger zu verwenden.

---

## 5. Grundstile 1–5

Die Varianten zeigen weitgehend denselben Aufbau. Dadurch lässt sich der Einfluss von Typografie, Farbe, Linien und Formensprache vergleichsweise gut isolieren.

**[Einschätzung]** Bewertung auf einer Skala von 1–5. Die drei Kriterien werden hier gleich gewichtet, da für diese Teilaufgabe keine gesonderten Gewichte vorgegeben sind.

| Rang | Stil | Lesbarkeit im Laden | Vertrauen | Eigenständigkeit | Ø / 5 | Charakter |
|---:|:---:|---:|---:|---:|---:|---|
| **1** | **1** | **5** | **5** | **5** | **5,00** | Zutatenetikett, sachlich, redaktionell |
| **2** | **4** | **4** | **4** | **2** | **3,33** | Kompetente, aber generische Software |
| **3** | **2** | **3** | **2** | **4** | **3,00** | Kassenbon, Schreibmaschine, experimentell |
| **4** | **5** | **2** | **3** | **3** | **2,67** | Dunkle Premium-/Finanz-App |
| **5** | **3** | **2** | **2** | **3** | **2,33** | Handgemacht, verspielt, uneinheitlich |

Die Höchstwertung für Stil 1 bezieht sich auf das **grundsätzliche Gestaltungssystem**, nicht auf die aktuell zu kleinen konkreten Schriftgrößen oder die inhaltlich problematischen Ergebnistexte.

### Stil 1 – Der klare Gewinner

**Beibehalten.**

Der Stil passt nicht nur ästhetisch, sondern inhaltlich zum Produkt. Die App untersucht gedruckte Zutatenverzeichnisse und sieht aus wie ein präzise bearbeitetes Zutatenverzeichnis.

Das erzeugt eine glaubwürdige Verbindung zwischen:

- Lebensmittelverpackung,
- erkannter Zutatenliste,
- markierten Fundstellen,
- nachvollziehbarer Erklärung.

Die schwarzen Balken strukturieren Inhalte, ohne zusätzliche Kartenflächen zu benötigen. Die eckige Formensprache grenzt sich sowohl vom Marktführer als auch von verbreiteten generischen App-Oberflächen ab.

**Gefahr:** Zu viele Linien, Kleinschrift und Großbuchstaben können aus der präzisen Etikettenästhetik einen anstrengenden Formularstil machen. Der Entwurf braucht mehr typografische Ruhe, keine neue Farbwelt.

### Stil 2 – Eigenständig, aber die falsche Art von Eigenständigkeit

Die Schreibmaschinenoptik erinnert an Kassenbons, technische Protokolle oder ältere Terminaloberflächen. Das ist konsequent und eigenständig.

Für lange Zutatenlisten ist eine durchgehend gleichbreite Schrift jedoch ungünstig: Sie benötigt mehr Platz, erzeugt zusätzliche Umbrüche und erschwert die visuelle Hierarchie. Der pinkfarbene Warnstatus wirkt zudem eher experimentell als verbindlich.

**Verwendung:** allenfalls punktuell für technische Referenzen oder E-Nummern. Nicht als Grundstil.

### Stil 3 – Zu verspielt für eine vertrauensabhängige Prüfung

Die handschriftlich wirkenden Überschriften und der dunkle Hintergrund vermitteln Persönlichkeit, aber wenig Präzision. Sie passen eher zu einer Rezept- oder persönlichen Ernährungstagebuch-App.

Besonders problematisch sind die kleinen hellen Texte auf dunklem Hintergrund beim vorgesehenen Einsatz unter hellem Ladenlicht. Ohne reale Gerätetests würde ich hier keine ausreichende Lesbarkeit unterstellen.

**Verwendung:** verwerfen. Ein späterer Dunkelmodus sollte die Typografie von Stil 1 übernehmen.

### Stil 4 – Der generischste Entwurf

Die hellblaue Oberfläche, freundliche Standardschrift und blauen Schaltflächen wirken professionell, sauber und erwartbar.

Genau darin liegt das Problem: Mit ausgetauschten Texten könnte dies ebenso gut eine Übersetzungs-App, ein Dokumentenscanner, ein Ausgabenmanager oder ein beliebiger KI-Assistent sein.

**Stil 4 wirkt am ehesten wie eine gut ausgeführte Standardvorlage.** Er ist die sichere Alternative, falls Stil 1 technisch scheitert, aber nicht die bessere Markenentscheidung.

### Stil 5 – Premium-Signal ohne passenden Produktbezug

Dunkelblau, Goldgelb, Serifentitel und stärker abgerundete Elemente vermitteln einen bewusst hochwertigen Eindruck. Die Kombination erinnert jedoch stärker an Finanzprodukte, Mitgliedschaften oder ein digitales Magazin als an die Überprüfung einer Lebensmittelverpackung.

Die dunkle Oberfläche und die vielen kleinen farbigen Texte sind für den vorgesehenen Einsatz keine überzeugende Ausgangsbasis.

Ein Abo-Produkt muss nicht wie ein Luxusprodukt aussehen. Gerade bei Zutatenklar entsteht Zahlungsbereitschaft voraussichtlich eher durch nachweisbare Zuverlässigkeit als durch eine Premium-Farbwelt.

### Entscheidung zum vorgeschlagenen Grundstil

| Gestaltungselement | Entscheidung | Bedingung |
|---|---|---|
| Schwarz auf Weiß | **Behalten** | Abstufungen nicht zu hell setzen. |
| Drei Linienstärken | **Behalten** | Jede Stärke erhält eine feste semantische Funktion. |
| Archivo Narrow | **Behalten** | Für kurze Titel und Rubriken, nicht für längere Handlungsanweisungen. |
| Libre Franklin | **Behalten** | Ausreichend groß, Schriftsysteme aller Zielsprachen prüfen. |
| Textmarker-Gelb | **Behalten** | Ausschließlich für tatsächlich erkannte relevante Zutaten. |
| 0 px Ecken | **Behalten** | Nicht durch unnötig viele rechteckige Rahmen überkompensieren. |
| Rot, Grün, Orange | **Bedingt behalten** | Funktionale Statusfarben, immer mit eindeutiger Textaussage. |
| Großbuchstaben | **Reduzieren** | Keine längeren Sätze und möglichst keine langen Statusformulierungen. |

**Konkreter Widerspruch zum vorgelegten Entwurf:** Die Regel „Textmarker-Gelb nur für angestrichene Zutaten“ wird bereits in 1B, 1D und 4A verletzt. Dort wird Gelb für Ernährungsweisen oder den Kamerarahmen eingesetzt. Diese Ausnahmen würde ich nicht zulassen. Die Exklusivität der Farbe macht sie überhaupt erst zu einem starken Kennzeichen.

---

## 6. Gesamturteil

### Wirkt die App vibe-coded oder wie von einer Design-Agentur gestaltet?

**Mein Urteil: Die Kombination 1C + 2B + 3C + 4C im Grundstil 1 wirkt eher wie ein bewusst entwickeltes Designkonzept einer Agentur als wie eine mit KI-Standardkomponenten zusammengebaute App. Allerdings noch wie ein guter Konzeptentwurf, nicht wie ein fertig ausgearbeitetes Spitzenprodukt.**

Das ist eine Einschätzung der visuellen Wirkung, keine Aussage darüber, mit welchen Werkzeugen die Entwürfe tatsächlich erstellt wurden.

### Was bereits professionell wirkt

| Merkmal | Bewertung |
|---|---|
| Gestalterische Leitidee | Stark: Sie entsteht direkt aus dem Untersuchungsgegenstand der App. |
| Typografische Identität | Stark: erkennbarer Gegensatz zwischen Überschriften und Lesetext. |
| Farbdisziplin | Stark, sofern die gelben Ausnahmen entfernt werden. |
| Abstand zu M | Insgesamt überzeugend, besonders auf Start- und Ergebnisbildschirm. |
| Eigenständigkeit ohne Dekoration | Stark: keine Illustrationen, Verläufe oder dekorativen Symbole notwendig. |
| Verbindung zwischen Funktion und Gestaltung | Sehr stark bei der markierten Zutatenliste. |

### Was noch nach einem unfertigen beziehungsweise automatisch erzeugten Entwurf aussieht

| Problem | Warum es auffällt |
|---|---|
| Große ungenutzte Flächen bei gleichzeitig winziger Schrift | Wirkt wie ein fest positioniertes Mock-up statt einer auf reale Nutzung optimierten Oberfläche. |
| Fast identische Navigation auf verschiedenen Funktionsseiten | Die fünf Einträge sind nicht ausreichend funktional begründet. |
| Zu viele sehr kleine, graue und großgeschriebene Zusatztexte | Das Gestaltungssystem wurde konsequenter angewendet als die Lesbarkeitsanforderung. |
| Pauschale Formulierungen wie „übliche Auslegung“ | Klingen nach Platzhaltertexten für noch nicht gelöste Produktentscheidungen. |
| Definitive Urteile bei ungeklärten Zutaten | Besonders schwerwiegend: Die visuelle Sicherheit übersteigt die sachliche Sicherheit. |
| Fehlende schwierige Zustände | Schmale Verpackungen, Spiegelung, unlesbare Fotos, lange Zutatenlisten und vier gleichzeitig gewählte Ernährungsweisen sind noch nicht nachgewiesen. |

Die letzten beiden Punkte sind für mich wichtiger als die Wahl zwischen zwei guten Schriften.

### Die zwei stärksten eigenen Markenzeichen auf der Startseite

#### 1. Das fotografierbare Zutatenetikett

Der große schwarze Rahmen mit der Überschrift **„ZUTATEN:“** als Aufnahmefläche in 1C ist das stärkste eigene visuelle Element.

Andere Scanner zeigen typischerweise eine Kamera, einen Barcode oder eine abstrakte Scanfläche. Zutatenklar kann stattdessen den Gegenstand zeigen, den der Nutzer auf der Verpackung suchen soll.

Das Element erklärt gleichzeitig:

- was fotografiert werden muss,
- wie die App funktioniert,
- warum kein Barcode nötig ist,
- wodurch sich das Produkt unterscheidet.

**Das ist ein echtes Markenzeichen, weil es eine Funktion erfüllt.**

#### 2. Die typografische Etikettenstruktur

Die Kombination aus komprimierter Überschrift **„WAS STEHT DRIN?“**, kräftigen schwarzen Trennbalken, scharfkantigen Flächen und dem schwarz-weißen Streifen **„GEPRÜFT FÜR“** ergibt eine erkennbare eigene Formensprache.

Besonders der Prüfstreifen verbindet die allgemeine Etikettenästhetik mit der persönlichen Funktion von Zutatenklar. Diesen würde ich konsequent weiterentwickeln und gegebenenfalls auch auf der Ergebnisseite verwenden.

Das gelbe Markieren der Zutaten ist ein noch stärkeres übergreifendes Markenzeichen der App, aber derzeit **kein tatsächlich sichtbares Markenzeichen der Gewinner-Startseite 1C**. Ich würde nicht künstlich Gelb auf der Startseite verteilen, nur um dort eine Akzentfarbe zu haben.

### Abschließende Entscheidung

| Bereich | Empfehlung |
|---|---|
| Startseite | **1C** |
| Ergebnis | **2B**, zwingend mit korrigierter Aussage zur Sicherheit |
| Verlauf | **3C**, ergänzt um Suche |
| Profil | **4C**, mit konkreten statt normativen Prüfregeln |
| Grundstil | **Stil 1 – Zutatenverzeichnis** |
| Gestaltungsrichtung | Freigeben |
| Unveränderte Umsetzung der Screens | Nicht freigeben |
| Weitere grundlegende Stilvarianten | Nicht erforderlich |
| Priorität der nächsten Iteration | Vertrauenslogik, Lesbarkeit, Einhandbedienung, schwierige Zustände |

**Mein strenges Schlussurteil:** Das Projekt hat bereits eine hinreichend eigenständige visuelle Idee. Ich würde jetzt kein weiteres Geld in die Suche nach einem noch originelleren Grundstil investieren. Der Abstand zum Marktführer ist nicht mehr das größte Problem.

Das größte Problem ist, dass die App gegenwärtig präziser und sicherer aussieht, als ihre eigenen Begründungen es rechtfertigen. Bei einer App für religiöse und persönliche Ernährungsentscheidungen ist das ein wesentlich größeres Geschäfts- und Vertrauensrisiko als eine zu gewöhnliche Schaltfläche.

**Zutatenklar sollte nicht wie eine Instanz aussehen, die Essen erlaubt oder verbietet. Sie sollte wie das zuverlässigste Werkzeug aussehen, um eine Zutatenliste zu verstehen.** Dafür ist Stil 1 die richtige Grundlage.
