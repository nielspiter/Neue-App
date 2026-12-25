# Dritte Runde (gilt vor allem, was darunter steht)
- **Buchseiten:** echter Bibeltext je Sprache als eigene Ebene (`textseite3.py`, `szenen3.py`, `packen3.py`), offene Blaetter weiss.
- **Farbe:** Gelb nur noch „gelesen“; Markierfarbe Tuerkis statt Gelb, ohne Farbe grau.
- **03, 03c:** „Neuer Plan“ als Plus, „Alle Tage“ neben dem Stand. **12:** leerer Plan zeigt das Buch des ersten Plans.
- **06:** „Zuletzt gelesen“ mit Pfeilen, gleiche Leisten; **06b:** Reiter an der Bibel, wo die Verse stehen. **10:** Buch, je Vers ein Blatt.
- **13:** volle Buchnamen. **14, 15:** groesste Schrift: Hauptsache und Knopf im ersten Bild.

# Nachtrag: Ursachen behoben (gilt vor allem, was darunter steht)
- **07, 07b, 06:** Geschlossene Bibel neu gerechnet: Buch und Schatten getrennt, Schatten laeuft mit dem Abstand zum Buch aus; Dunkel eigens gerechnet (`bibel.py`, `legen.py`).
- **03c Rueckstand:** so viele blaue Blaetter wie offene Tage, „2 Tage offen“, eine Hauptaktion „Nachholen“, dann Heute, dann „Plan ab heute fortsetzen“ mit seiner Folge.
- **06, 06b:** Verse in ihrer Farbe statt „1 Eintrag“; „Zuletzt gelesen“ als goldene Blaetterreihen statt zweier Listenzeilen.
- **09:** Vers, Plan, Knopf und Buch auf einem Schirm (Schrift begrenzt), 09b entfaellt.
- **10:** Strichskala gestrichen, dafuer der Anfang des ersten Verses. **11:** eine Empfehlung fuer den Anfang.
- Bibelverse ueberall in Literata.

# Lucevia: Entwurf „Bis 9“, Runde 2
Quelle `quelle/`: `mappe.py` rechnet das Planbuch, `bibel.py` die geschlossene Bibel, `szenen.py satz` die Blätter von „Heute“, `packen.py` macht App-Dateien, `bau.sh` baut Seiten und Tafel. Fertige App-Bilder: `quelle/buch/`.
Kern: Eine Farbe für Gelesenes. Heute und Pläne zeigen das aufgeschlagene Buch (Kapitel des Tages, Tage des Plans), „Ich“ die ganze geschlossene Bibel: Ihr Schnitt wird golden, wo du gelesen hast.
| Bild | Satz |
|---|---|
| 01 | Jeden Tag ein Stück, Gelesenes wird golden. |
| 02, 08, 09, 09b | Zwei Kapitel sind gelesen, Psalm 23 ist dran. |
| 03 | Vier von dreißig Tagen sind gelesen, das kommt heute und morgen. |
| 04, 04b | Du liest Psalm 23 und hakst ihn am Ende ab. |
| 05 | Tag 5 ist geschafft. |
| 06 | 67 Kapitel sind golden, der Rest ist noch weiß. |
| 07 | Drei Pläne, drei Bändchen an drei Stellen, zwei Preise. |
## Entscheidungen
- **06:** Prüfer 1 wollte „Gold = darin gelesen“, Prüfer 2 Teilgold je Blatt. Beides braucht Erklärung. Jetzt steht jeder goldene Streifen für genau die gelesenen Kapitel an ihrer Stelle in der Bibel; „Gold ist gelesen“ stimmt immer, der Erklärsatz entfällt. Zugleich hat „Ich“ ein anderes Bild als „Pläne“.
- **03:** Der Knopf „Psalm 23 lesen“ stand auf 02 und 03 gleich. Auf „Pläne“ sitzt „Lesen“ jetzt in der Zeile „Heute“. Das Buch hält die Seitenränder fast ein (18 statt 4). Keine weiteren Pläne darunter: Gratis läuft einer, die Liste wäre Werbung.
- **02:** Plan führt (24), Vers kleiner (20) und als Tagesvers benannt. Keine gedruckten Kapitelzahlen mehr auf den liegenden Seiten; das gilt auch für 03.
- **07:** Geschlossene Bibel statt offener Seite, damit das Bild keine falschen Kapitel zeigt. Stellen unter den Namen gestrichen. Preis und Zeitraum rechtsbündig untereinander.
- **04:** Gold wie im Buch, Haken auf Gelesenem. 04b: 40 Abstand vor dem Knopf.
- **09:** Fließtext 53. Aufgabe und Knopf stehen vor dem Tagesvers, sonst läge der Knopf unter dem Bildrand. 09b zeigt das gerollte Ende.
- **Bleibt:** Die Menüleiste wächst nur bis 14; sie gehört zum gemeinsamen Kern und zeigt bei langem Drücken das große Wort. 01 und 05 sind unverändert, dort steht echter Bibeltext je Sprache.
