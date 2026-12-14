# Kilovia (Wegbuch) – Abstimmung Claude / Astra, Runde 1 (14.12.2026)

**Kurz gesagt:** Astra gewinnt zwei Bildschirme, nämlich **Fahrten** und die **Ersteinrichtung**. Claude gewinnt fünf: Eingang, Einordnen,
Plus, Bericht und Mehr. Bei Eingang und Einordnen gilt das aber **nur mit neuem Grundstil**, Begründung unten.
Beim Grundstil gewinnt keiner der beiden bisherigen Favoriten. Platz 1 ist **„Straßenatlas“** von Claude, ein Gelb-Schwarz-Stil mit Logo-Blau
als Zweitfarbe. Claudes bisheriger „Wegweiser“ landet auf Platz 3, Astras „Kilometersatz“ auf dem letzten Platz. Von Astra kommen dazu
mehrere Einzelideen, die klar besser sind (Liste unten).

## Verfahren
- **Varianten:** Claude hat je Bildschirm 5 Varianten (C1 = Nachzeichnung des Marktführers Driversnote, kann nie Platz 1 werden). Astra hat je Bildschirm
  2 Varianten (Aa/Ab), die Dateien liegen in `astra/s<Nr>-astra<1|2>.html`, die Bilder in `astra/bilder/`. Astras Bildschirm 7 (Ersteinrichtung) hat kein
  Gegenstück bei Claude. Claudes „Gesamtbild“ ist für die Grundstil-Wertung durch den Vergleich der Grundstile ersetzt.
- **Bewerter 1:** der App-Chat (Claude). Er hat seine Punkte festgelegt, bevor er die Prüferwerte kannte.
- **Bewerter 2:** ein unabhängiger `claude -p`-Lauf je Bildschirm, ohne Vorwissen. Er sah nur Bilder mit gemischten Nummern V1–V6. Die Statusleiste
  der Claude-Bilder war entfernt, alle Bilder lagen als PNG vor, und die Urheber blieben ungenannt. Die Nachzeichnung des Marktführers war als MF beschriftet.
  Das Logo lag bei. Es zählt der **Mittelwert** beider Bewerter.
- **Kriterien:** nach `koordination/SOLL.md` 17:00/17:15:
  - A Hauptaufgabe schnell erledigt (25)
  - B Gut lesbar im Einsatz (20)
  - C Ehrlich/vertrauenswürdig (15)
  - D Vertrauter Ablauf (10)
  - E Eigenständig, kein KI-Standard-Look (20)
  - F Baubar/robust bei 8 Sprachen, großer Schrift und kleinen iPhones (10)

  Alle Kriterien mit 5 Punkten ergeben 100. Dazu kommt das Zusatzkriterium **M „passt zu Kilovia“** (Kilometerstein, gelbe Kappe; 1–5). M zählt nicht
  zur Summe, entscheidet aber bei Gleichstand nach A.
- **Sperren:**
  - A unter 4 im Mittel
  - Aufbau-Abstand zum Marktführer unter 3 von 6 im Mittel
  - sichtbarer Abstand unter 4 von 6 im Mittel. Hier gilt nach SOLL 17:15 Nr. 4: „Aussehen eigenständiger machen, Ablauf bleibt“. Eine solche Variante
    darf nur zusammen mit einem neuen Grundstil Platz 1 sein.
- **Rohdaten:** `abstimmung_runde1_roh.json` (Prüfer-Antworten, Zuordnung V→Variante, Claude-Punkte). Werkzeuge: `astra/extract.js` und `astra/render.js`.
- **Grenzen:**
  - Je Bildschirm gab es nur einen Prüferlauf.
  - Die Stile lassen sich am Aussehen erkennen: Claudes Varianten haben schmale Versalien, Astras haben Plex und Violett. Völlig blind ist die Bewertung also nicht.
  - Astra hat die Kriterien A–F selbst anders definiert, weil sie ihr nicht mitgeliefert wurden. Astras eigene Punkte (94–96) lassen sich deshalb nicht
    vergleichen und sind nicht eingerechnet.

## Was ich in Astras Bildern selbst gesehen habe (Darstellungsfehler)
- **1-b Abreißzettel:** Der Knopf „Alle bestätigen · 3“ liegt über der letzten Listenzeile, der Text überlappt.
- **2-b Buchungsprobe:** „Reiseziel oder Zweck ändern“ ist vom gelben Knopf halb verdeckt.
- **7-a Erster Eintrag:** Der Hinweis „Kein Konto nötig …“ ist vom Knopf abgeschnitten.
- **1-a Fristlineal:** Die Wisch-Legende sitzt direkt auf der letzten Trennlinie, das ist knapp.
- **4-a Tachokette:** Der Link „Gesamtes Änderungsprotokoll“ ist von der Menüleiste angeschnitten.
- **Allgemein:**
  - Die Menüleiste hat keine Symbole, nur Wörter.
  - Violett dient als Auswahlfarbe. Beide Bewerter halten Violett für eine typische KI-Farbe, und sie passt nicht zum blauen Kilovia-Logo.
  - Die Schrift ist durchgehend groß (Strecke 21–23 pt). Das ist besser lesbar als Claudes 13–17 pt.

## Tabellen je Bildschirm (Mittel = (Claude-Summe + Prüfer-Summe) / 2; Abstand: Claude-Zählung / Prüfer-Zählung)

### 1 Eingang – neuer Platz 1: **C2 „Fristen-Tafel“ (Claude), nur mit neuem Grundstil**
| # | Variante | von | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| C2 | Fristen-Tafel mit Leitpfosten | Claude | 5 4 3 4 5 3 = 84 | 5 3 5 4 4 3 = 82 | **83.0** | 4 / 5 | 4/3 · 5/5 | sichtbar 3,5 → nur mit neuem Grundstil |
| C4 | Eine Fahrt nach der anderen | Claude | 3 5 4 4 4 4 = 79 | 3 5 5 4 4 5 = 84 | **81.5** | 3 / 3 | 4/4 · 5/6 | gesperrt: A 3,0 |
| Aa | Fristlineal | Astra | 5 5 3 4 4 4 = 86 | 4 4 3 4 4 3 = 75 | **80.5** | 4 / 4 | 5/5 · 5/5 | frei |
| Ab | Abreißzettel | Astra | 4 5 4 4 5 2 = 84 | 3 4 4 4 4 2 = 71 | **77.5** | 4 / 4 | 5/5 · 5/5 | gesperrt: A 3,5 |
| C3 | Wochenleiste | Claude | 3 4 4 4 4 3 = 73 | 3 4 2 4 4 4 = 69 | **71.0** | 3 / 4 | 4/4 · 5/5 | gesperrt: A 3,0 |
| C5 | Offene Zeilen | Claude | 3 3 4 3 4 4 = 69 | 3 3 4 3 5 4 = 73 | **71.0** | 2 / 4 | 4/5 · 6/6 | gesperrt: A 3,0 |
| C1 | Marktführer-Nachzeichnung | – | 3 4 3 5 1 4 = 62 | – | 62 | – | – | nie Platz 1 |

**Begründung:** Die Fristen-Tafel zeigt alle offenen Fahrten mit Frist, Zweck und dem Grund des Vorschlags auf einen Blick. Der gelbe Frist-Kasten
entspricht am klarsten der „gelben Kappe“.

**Neu gefunden:** Der Prüfer zählt nur 3 von 6 sichtbaren Unterschieden zum Marktführer. Die Gründe sind dieselbe Farbe Blau und fast gleiche
Menüsymbole. Damit fällt die Fristen-Tafel im **jetzigen** Blau-Stil knapp durch. Mit dem neuen Grundstil (Gelb/Schwarz) ist die Farbe klar anders,
und die Sperre entfällt. Ohne Stilwechsel wäre Astras **Fristlineal** Platz 1.

Astra hat recht beim Knopf „Alle bestätigen“. Er darf geschäftliche Fahrten mit fehlenden Angaben nicht blind bestätigen, beide Bewerter geben dafür bei C Abzug.

### 2 Einordnen – neuer Platz 1: **C2 „Wisch-Feld mit Pflichtangaben“ (Claude), nur mit neuem Grundstil**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| C2 | Wisch-Feld mit Pflichtangaben | Claude | 5 4 5 4 5 4 = 92 | 5 4 5 4 4 3 = 86 | **89.0** | 3 / 5 | 4/3 · 4/5 | sichtbar 3,5 → nur mit neuem Grundstil |
| C5 | Vorschlag mit Begründung (bisher Platz 1) | Claude | 5 4 5 4 5 4 = 92 | 4 4 4 4 4 4 = 80 | **86.0** | 4 / 4 | 4/3 · 4/5 | wie C2 |
| Ab | Buchungsprobe | Astra | 4 4 5 4 5 2 = 83 | 4 4 5 4 5 2 = 83 | **83.0** | 3 / 3 | 5/5 · 4/5 | frei |
| Aa | Streckensatz | Astra | 4 5 4 5 3 4 = 82 | 4 4 4 5 4 4 = 82 | **82.0** | 3 / 3 | 5/5 · 2/3 | gesperrt: Aufbau 2,5 |
| C3 | Drei Spuren | Claude | 4 5 3 4 4 5 = 83 | 3 5 2 4 4 4 = 73 | **78.0** | 3 / 2 | 4/3 · 4/5 | gesperrt: A 3,5 |
| C4 | Fahrtbeleg-Formular | Claude | 2 4 4 3 4 3 = 66 | 2 2 3 4 4 3 = 57 | **61.5** | 2 / 3 | 4/4 · 4/4 | gesperrt: A 2,0 |
| C1 | Marktführer-Nachzeichnung | – | 3 4 3 5 1 4 = 62 | – | 62 | – | – | nie Platz 1 |

**Begründung:** C2 zeigt Kilometer, Tachostände, Frist, den Vorschlag mit Grund und alle Pflichtangaben auf einem Bildschirm. Gegenüber dem bisherigen
Platz 1 (C5) beträgt der Vorsprung 3 Punkte, das liegt innerhalb der Messunschärfe. Die Regel „höchstes Mittel“ entscheidet für C2.

Astras Streckensatz ist im Aufbau zu nah am Marktführer (Umschalter, Formularliste, Knopf unten).

**Aus Astras Buchungsprobe übernehmen:** die gelb markierte fehlende Angabe mit Vorschlag („Zuletzt an diesem Ort: Kern Druck GmbH“) und die Regel
„bestätigen erst, wenn nichts fehlt“. Aus Astras Streckensatz kommt „Arbeitsweg“ als gleichwertiger dritter Knopf.

### 3 Plus – Platz 1 bleibt: **C2 „Drei Tafeln mit Vorwissen“ (Claude)**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| C2 | Drei Tafeln mit Vorwissen | Claude | 5 4 4 4 5 3 = 87 | 5 4 5 4 5 3 = 90 | **88.5** | 5 / 5 | 5/6 · 6/6 | frei |
| Aa | Schreibpult | Astra | 4 5 4 4 4 5 = 86 | 4 4 4 4 4 4 = 80 | **83.0** | 4 / 4 | 5/5 · 5/5 | frei |
| Ab | Fahrtenschalter | Astra | 4 5 4 4 4 4 = 84 | 4 4 5 3 4 3 = 79 | **81.5** | 4 / 3 | 5/5 · 5/5 | frei |
| C5 | Häufige Ziele zuerst | Claude | 4 4 3 4 4 4 = 77 | 4 4 3 3 4 4 = 75 | **76.0** | 2 / 2 | 4/5 · 4/5 | frei |
| C4 | Großer Startknopf | Claude | 4 5 3 4 3 4 = 77 | 3 4 3 4 3 4 = 68 | **72.5** | 2 / 2 | 4/4 · 4/4 | gesperrt: A 3,5 |
| C3 | Fächer | Claude | 3 3 3 3 3 2 = 58 | 3 2 3 4 3 3 = 58 | **58.0** | 2 / 2 | 4/3 · 3/2 | gesperrt |
| C1 | Marktführer-Nachzeichnung | – | 4 4 3 5 1 5 = 69 | – | 69 | – | – | nie Platz 1 |

**Begründung:** Die Kilometer-Rolle mit gelber letzter Stelle ist genau der Kilometerstein mit gelber Kappe, beide Bewerter geben bei M 5 Punkte.

**Von Astra übernehmen:**
- aus dem Fahrtenschalter (3-b) den Zustand bei laufender Fahrt: Kilometer, Zeit, „Fahrt beenden“, „Danach im Eingang einordnen“
- den Hinweis „Eingaben nur bei stehendem Fahrzeug“

### 4 Fahrten – neuer Platz 1: **Aa „Tachokette“ (Astra)**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| Aa | Tachokette | Astra | 5 5 5 4 5 4 = 96 | 5 5 5 4 4 3 = 90 | **93.0** | 5 / 4 | 5/5 · 5/5 | frei |
| C2 | Tacho-Kette mit Lücke (bisher Platz 1) | Claude | 5 3 5 4 5 3 = 86 | 4 3 5 3 5 3 = 79 | **82.5** | 4 / 5 | 5/6 · 5/6 | frei |
| Ab | Monatsprüfung | Astra | 4 4 5 4 4 4 = 83 | 4 4 5 4 3 3 = 77 | **80.0** | 3 / 4 | 5/4 · 4/5 | frei |
| C5 | Buchtabelle | Claude | 4 3 4 3 4 3 = 72 | 2 2 2 3 4 3 = 52 | **62.0** | 2 / 2 | 4/5 · 4/4 | gesperrt: A 3,0 |
| C3 | Zeitstrahl | Claude | 3 4 3 4 3 4 = 68 | 2 3 2 4 2 4 = 52 | **60.0** | 2 / 2 | 4/3 · 3/2 | gesperrt |
| C4 | Monatskalender | Claude | 2 3 3 3 4 2 = 57 | 2 3 2 2 4 3 = 54 | **55.5** | 2 / 2 | 4/4 · 4/5 | gesperrt: A 2,0 |
| C1 | Marktführer-Nachzeichnung | – | 3 4 2 5 1 4 = 59 | – | 59 | – | – | nie Platz 1 |

**Begründung:** Beide hatten dieselbe Grundidee, nämlich das Buch als Kette der Tachostände mit sichtbarer Lücke. Astra setzt sie besser um.
Die Tachostände stehen als durchgehende Achse links. Die Lücke ist eine eigene gelbe Zeile mit „Lücke prüfen“, und die Korrektur hängt direkt unter
der Fahrt. Dazu kommt große, gut lesbare Schrift. Claudes Fassung ist zu klein und zu dicht (B 3).

**Von Claude behalten:**
- Monatsreiter
- „Kette geprüft“ mit Schloss
- Kilometer-Rollen im Kopf
- Zweck-Streifen, zusätzlich zum Zweck als Wort

**Nicht übernehmen:** Violett beim Korrekturkasten. Er wird grau mit Stiftsymbol.

### 5 Bericht – Platz 1 bleibt: **C2 „Monatsbogen mit Siegel“ (Claude)**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| C2 | Monatsbogen mit Siegel | Claude | 5 4 5 4 5 4 = 92 | 5 4 5 4 5 3 = 90 | **91.0** | 5 / 5 | 5/6 · 6/6 | frei |
| Aa | Druckfahne | Astra | 5 5 3 4 4 5 = 88 | 4 4 4 4 3 3 = 74 | **81.0** | 3 / 3 | 5/5 · 4/4 | frei |
| Ab | Jahresmaßstab | Astra | 4 4 4 4 4 4 = 80 | 4 4 5 4 2 3 = 73 | **76.5** | 3 / 2 | 5/4 · 4/4 | frei |
| C5 | Abgabe-Checkliste | Claude | 3 4 5 3 4 4 = 76 | 3 4 5 3 4 4 = 76 | **76.0** | 2 / 3 | 4/5 · 5/5 | gesperrt: A 3,0 |
| C3 | Große PDF-Vorschau | Claude | 4 2 4 4 4 4 = 72 | 3 2 4 3 4 2 = 61 | **66.5** | 3 / 2 | 4/5 · 5/5 | gesperrt: A 3,5 |
| C4 | Jahr und 1-%-Regel | Claude | 2 4 2 3 4 3 = 60 | 2 3 3 3 4 3 = 59 | **59.5** | 2 / 2 | 4/5 · 4/5 | gesperrt: A 2,0 |
| C1 | Marktführer-Nachzeichnung | – | 3 4 3 5 1 4 = 62 | – | 62 | – | – | nie Platz 1 |

**Begründung:** C2 zeigt die ganze Abgabe auf einem Bildschirm: Aufteilung mit Arbeitsweg, Prüfsumme, offene Fahrten vor dem Teilen und zwei
klar benannte Knöpfe. Astras Druckfahne fehlen der Hinweis auf offene Fahrten und Lücken sowie der Arbeitsweg.

**Von Astra übernehmen:**
- die kleine Vorschau des PDF-Blatts (Druckfahne) im heute leeren Bereich
- beim 1-%-Vergleich die offen aufgelisteten Annahmen mit „Annahmen bearbeiten“ (Jahresmaßstab)

### 6 Mehr – Platz 1 bleibt: **C2 „Fahrzeugschein oben“ (Claude), knapp**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | sichtbar · Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| Aa | Sachregister | Astra | 4 5 4 5 2 5 = 80 | 4 5 5 5 4 4 = 89 | **84.5** | 3 / 4 | 5/5 · 2/3 | gesperrt: Aufbau 2,5 (Liste mit Pfeilen wie Marktführer) |
| C2 | Fahrzeugschein oben | Claude | 4 3 5 3 5 3 = 79 | 5 4 5 4 5 2 = 88 | **83.5** | 4 / 5 | 5/6 · 4/5 | frei |
| Ab | Betriebsblatt | Astra | 5 5 5 4 3 4 = 88 | 4 4 4 4 4 3 = 78 | **83.0** | 3 / 3 | 5/5 · 3/4 | frei |
| C5 | Mit Suche | Claude | 4 4 4 4 2 5 = 74 | 3 4 3 5 2 4 = 66 | **70.0** | 2 / 2 | 4/3 · 2/2 | gesperrt |
| C3 | Schalterbrett | Claude | 3 4 3 4 3 4 = 68 | 2 4 2 3 3 3 = 56 | **62.0** | 2 / 2 | 4/4 · 3/3 | gesperrt: A 2,5 |
| C4 | Zwei Spalten | Claude | 4 3 3 3 2 3 = 61 | 2 3 2 2 2 2 = 44 | **52.5** | 2 / 2 | 4/4 · 3/4 | gesperrt: A 3,0 (2×2-Kacheln) |
| C1 | Marktführer-Nachzeichnung | – | 4 4 3 5 1 4 = 67 | – | 67 | – | – | nie Platz 1 |

**Begründung:** Fahrzeug mit Kennzeichen und Kilometer-Rolle steht oben, die Regeln sind als Sätze geschrieben, das wirkt eigenständig. Der Abstand
zu Astras Betriebsblatt beträgt nur 0,5 Punkte.

**Wichtigster Befund von Astra:** In Kilovia gibt es noch **gar keine Datensicherung**. Bei einer App, die nur auf dem iPhone speichert, gehört sie zum
Kern. Übernehmen: den Block „Noch keine Sicherung / Letzte Sicherung 10.12. · 3 neue Fahrten seitdem“ mit dem Knopf „Sicherung exportieren“.

### 7 Ersteinrichtung – Platz 1: **Aa „Erster Eintrag“ (Astra)**
| # | Variante | von | Claude = Summe | Prüfer = Summe | Mittel | M (C/P) | Aufbau | Sperre |
|---|---|---|---|---|---|---|---|---|
| Aa | Erster Eintrag | Astra | 5 5 5 5 3 3 = 88 | 4 4 5 5 3 2 = 77 | **82.5** | 3 / 1 | 4/4 | frei |
| Ab | Kilometer null | Astra | 4 4 5 4 5 3 = 85 | 4 4 3 3 4 3 = 73 | **79.0** | 5 / 2 | 5/5 | frei |

Claude hatte hier keinen Entwurf, und der heutige Code ist ein schlichtes Formular. Astras Fassung zeigt ein Blatt mit großem Kennzeichen und großem
Tachostand, dazu Ablesedatum, „Kein Konto nötig“ und den Start direkt ins Buch.

**Aus Kilometer null (Ab) übernehmen:** den Knopf „Mit 35.186 km beginnen“ und die gelbe letzte Ziffer.

Den Überlappungsfehler beheben, „Wegbuch“ wird zu „Kilovia“.

### Grundstil – neuer Platz 1: **„Straßenatlas“ (Claude)**
| Grundstil | von | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel | M (C/P) | Hinweis |
|---|---|---|---|---|---|---|
| Straßenatlas | Claude | 4 4 4 4 4 3 = 78 | 5 4 4 4 5 3 = 87 | **82.5** | 4 / 5 | gewinnt Gleichstand über M |
| Kassenbuch | Claude | 4 4 4 4 4 3 = 78 | 5 4 4 4 5 3 = 87 | **82.5** | 2 / 3 | Rot passt nicht zur Marke |
| Wegweiser (bisher Platz 1) | Claude | 4 4 4 4 3 4 = 76 | 5 4 4 4 3 4 = 81 | **78.5** | 5 / 5 | Blau zu nah am Marktführer |
| Fahrzeugschein | Claude | 4 4 4 4 4 3 = 78 | 5 4 4 4 3 3 = 79 | **78.5** | 2 / 2 | Prüfer: generisch |
| Leitplanke | Claude | 4 3 4 4 4 3 = 74 | 5 3 4 4 4 3 = 79 | **76.5** | 2 / 3 | |
| Kilometersatz | Astra | 4 5 4 4 3 5 = 82 | 4 3 4 4 3 3 = 70 | **76.0** | 3 / 3 | Violett = KI-Farbe, passt nicht zum Logo |

**Begründung in einfachen Worten:** Kilovia steht für einen Kilometerstein mit gelber Kappe. Im Straßenatlas-Stil sind Gelb und Schwarz die
Hauptfarben, wie bei Straßenschildern. Er ist am weitesten vom blauen Marktführer entfernt und passt zur Marke. Das Blau des Logos bleibt als
Zweitfarbe für „dienstlich“ erhalten.

**Pflicht-Änderungen am Straßenatlas (beide Bewerter):**
- Gelb bedeutet nur „offen/Frist“. Rot ist nur für echte Fehler da.
- Fahrtnamen, Fristen und Knöpfe stehen in normaler Groß-/Kleinschreibung. Versalien bleiben kurzen Etiketten vorbehalten, wegen 8 Sprachen und großer Schrift.

**Von Astras Kilometersatz übernehmen:** die größere Schrift. Ortsnamen 19 statt 17 pt, Nebentext 14 statt 13 pt.

**Offene Folge:** Das App-Symbol (Kilometerstein auf Blau) ist mit dem neuen Stil noch abzugleichen. Ein Vorschlag wäre eine Fassung auf Schwarz oder
Weiß mit gelber Kappe. Das ist Sache von `marke/` und nicht Teil dieser Runde.

## Was im Code (WegStyle.swift / Views) übernommen werden sollte
Die Reihenfolge entspricht dem Nutzen. Nr. 1–3 sind vom Stil unabhängig und können sofort gebaut werden. Nr. 4–5 sind das Ergebnis von Runde 1.
Weil der Abstand nur aus einem Prüferlauf stammt, sollten Nr. 4–5 erst nach Astras Stellungnahme in Runde 2 eingebaut werden.

1. **„Alle bestätigen“ ohne blinde Bestätigung**
   - `Sources/LogbookStore.swift` `confirmAll` (Z. 137): Nur Fahrten bestätigen, bei denen `Rules.missing` (`Logbook.swift` Z. 187) nach dem Vorschlag
     leer ist. Rückgabe: bestätigte und übersprungene Fahrten.
   - `InboxView.swift` `bottomBar` (Z. 217–243): Knopftext „N vollständige bestätigen“, darunter „M brauchen noch Angaben“. Ist nichts vollständig,
     ist der Knopf aus.
   - Neue Texte in allen 8 `Localizable.strings` (`scripts/check_strings.py`).
2. **Datensicherung**
   - `MoreView.swift`: Neuer Block oberhalb von `buttons` (Z. 232): „Noch keine Sicherung“ bzw. „Letzte Sicherung 10.12. · 3 neue Fahrten seitdem“
     mit dem Knopf „Sicherung exportieren“. Inhalt: JSON aller Fahrten, Fahrzeuge, Orte und Kette über `ShareLink`.
   - Datum in `@AppStorage("wb.lastBackup")`. Die App behauptet nie, dass die Datei noch irgendwo liegt.
   - Außerdem „Wegbuch“ → „Kilovia“ in den Regelsätzen („So ordnet Kilovia vor“).
3. **Fahrten nach Astras Tachokette**, `TripsView.swift`:
   - `chainRow` (Z. 152–203): Tachostand als durchgehende linke Achse mit senkrechter 2-pt-Linie. Ortsnamen größer (`.rowTitle` statt `.bodyStrong`)
     und zweizeilig. Unter der Strecke steht der Zweck als Wort plus Grund („Geschäftlich · Kundentermin“), der 6-pt-Zweckstreifen bleibt.
   - Die Korrektur steht als eingerückter grauer Kasten mit Stift direkt unter der Fahrt („29.11. · Korrektur +3 Tage / Zweck: Aufmaß → Abnahme“).
     Ein Tipp öffnet den Verlauf.
   - Bei großer Schrift (`ViewThatFits`) rückt der Tachostand über die Fahrt.
   - `GapRow` (`Components.swift` Z. 139): „4 km fehlen“ groß, darunter „42.196 → 42.200“ und der Knopf „Lücke prüfen“. Der Tachostand der Lücke steht
     links in der Achse.
   - Kopf (Monatsreiter, Rollen, „Kette geprüft“) bleibt.
4. **Grundstil Straßenatlas**, `WegStyle.swift`:
   - Z. 23: Standard `.wegweiser` → `.strassenatlas`.
   - Neues Feld `bizHex` (dienstlich) in `WegStyle` (nach Z. 145). Werte: Wegweiser `0x1450A0/0x2A6BC4`, Straßenatlas `0x1450A0/0x5B8FD9` (Logo-Blau),
     übrige Stile = ihr `acHex`.
   - `PurposeFill` `.business` (Z. 354) und Wisch-Farbe `InboxView.swift` Z. 55 auf `W.biz` umstellen.
   - Straßenatlas (Z. 257–267): `ac2Hex` von Rot `0xC8102E` auf Gelb `0xFFC72C`, `onAc2Hex` `0x1B1B1B`. Gelb heißt dann „offen/Frist/Lücke“, Rot bleibt
     nur `dangerHex`.
   - `bgHex` `0xF4F5F6` statt reinem Weiß, damit sich die weißen Zeilen abheben.
   - Schriften wie im Entwurf einbetten: Commissioner 400/600/700 (Grundschrift) und Fjalla One (Titel, nur ein Schnitt). Beide unter OFL, in
     `Resources/Fonts`, `project.yml` `UIAppFonts`.
   - In `weightName` (Z. 199) für Fjalla nur „Regular“ liefern. `bodyFont: "Commissioner"`, `headFont: "FjallaOne"`. Die Systemschrift als Hauptschrift
     wäre nach den Regeln nicht erlaubt.
5. **Schrift lesbarer (aus Kilometersatz)**, `WegStyle.swift`:
   - `WegType.size` (Z. 91–104): `.rowTitle` 17 → 19, `.body` 15 → 16, `.note` 13 → 14, `.tab` 12 → 13.
   - `isCaps` (Z. 84–89): `.button` und `.cellFigure` herausnehmen. Fristzelle und Knöpfe stehen dann in Groß-/Kleinschreibung.
6. **Einordnen = C2 plus Astras Fehlstelle**, `ClassifyView.swift`:
   - `proposal` (Z. 72): große km-Zahl mit „Tacho 48.134 → 48.215“ und Frist-Etikett.
   - `field` (Z. 109): Häkchen je erfüllter Pflichtangabe. Eine fehlende Angabe bekommt einen gelben Rand, „erforderlich“ und den Vorschlag
     „Zuletzt an diesem Ort: …“ zum Antippen.
   - `actions` (Z. 135): Privat / Dienstlich als zwei Wisch-Knöpfe, „Arbeitsweg“ als gleich hoher dritter Knopf. „Dienstlich“ ist aus, solange etwas fehlt.
7. **Eingang**, `InboxView.swift` `monthBlock` (Z. 143):
   - Den Leitpfosten-Streifen durch Astras Frist-Lineal ersetzen: 7 Tagesfelder mit der Zahl fälliger Fahrten je Tag, dazu ein eigenes Feld
     „überfällig“. Das ist bei großer Schrift robuster.
   - Die Leitpfosten wandern in den Bericht. Markenzeichen auf dem Start sind danach die Fristen-Tafel und das Frist-Lineal.
8. **Plus mit laufender Fahrt**, `RootView.swift` `startPanel` (Z. 276): Läuft eine Fahrt, zeigt die Tafel groß km und Dauer, dazu „Fahrt beenden“ und
   „Danach im Eingang einordnen“ (Astra 3-b).
9. **Ersteinrichtung**, `MoreView.swift` `FirstSetupView` (Z. 450–496):
   - Das `Form` durch Astras Blatt ersetzen. Titel „Das erste Fahrzeug“. Kennzeichen- und Tachofeld groß mit Ziffern in gleicher Breite und Einheit „km“.
   - Neue Zeile „Abgelesen am“ (Standard heute). Sie geht in `OdometerReading.time`, heute ist das immer `Date()`.
   - „Fahrzeugname ergänzen“ ist optional. Der Hinweis „Kein Konto nötig …“ steht über dem Knopf, der Knopf heißt „Mit 35.186 km beginnen“.
10. **Bericht**, `ReportView.swift`:
    - Unter dem Siegel eine kleine PDF-Vorschau (Kopf, Summen, „Seite 1/3“, Tipp = groß). Die Prüfzeilen (`checkLine`, Z. 172) zum Antippen mit Sprung
      in den Eingang bzw. zur Lücke.
    - 1-%-Satz mit offenen Annahmen.
11. **Menüleiste**, `RootView.swift` `WegDock` (Z. 138) und `WegGlyphs.swift`: Die Symbole Eingang, Fahrten und Bericht ähneln dem Marktführer weiterhin
    (zwei Prüfer unabhängig). Ersatz: Eingang als Kilometerstein mit Kappe, Fahrten als Leitpfosten.

**Nicht übernehmen:**
- Violett als Auswahlfarbe
- Menüleiste nur mit Wörtern
- den sechsstelligen Ziffernzähler als Eingabe (Astra rät selbst ab)
- die 1-%-Rechnung prominent auf der Hauptseite

---

# Runde 1b: Astras Blindbewertung (14.12.2026, abends)

**Kurz gesagt:** Astra (gpt-6.3) hat Claudes 36 Bilder blind bewertet: je Bildschirm V2–V5 und dazu die 5 Grundstile. Die Bildnummern
`s<N>-v<M>` entsprechen genau Claudes Varianten C<M> (geprüft an `entwuerfe.json` und am Auftrag
`docs/qualitaet/gegenlesen/eingabe/design-wegbuch-auftrag.md` auf `cznay1`). Astras eigene Entwürfe (Aa/Ab) hat Astra nicht bewertet.
Mit den Punkten von drei Bewertern ändert sich zweimal Platz 1:
- **Einordnen** geht zurück an **C5 „Vorschlag mit Begründung“**.
- **Mehr** geht an Astras **Ab „Betriebsblatt“**.

Beim **Eingang** ist es ein Gleichstand. C2 bleibt vorläufig, Runde 2 entscheidet. Grundstil „Straßenatlas“ bleibt klar Platz 1, Astra hat ihn
unabhängig ebenfalls auf Platz 1 gesetzt.

## Verfahren
- **Punkte:** Astras A–F (1–5) mit denselben Gewichten (A25 B20 C15 D10 E20 F10), umgerechnet auf 100 (Astras 5er-Summe × 20).
- **Neues Mittel:**
  - Claudes Varianten C2–C5: Mittel aus App-Chat, Prüfer und Astra.
  - Astras Varianten Aa/Ab: weiter nur App-Chat und Prüfer. Astra darf eigene Entwürfe nicht bewerten.
- **Sperren wie in Runde 1**, jetzt über alle vorhandenen Bewerter gemittelt: A < 4, Aufbau-Abstand < 3/6, sichtbarer Abstand < 4/6 (dann nur mit
  neuem Grundstil). Astra hat Abstandszahlen nur für ihre Favoriten genannt. Diese sind eingerechnet: S1-C4 4/4, S2-C5 5/4, S3-C4 5/4, S4-C2
  5/3, S5-C2 4/6, S6-C2 5/3.
- **Gegenprobe gegen die ungleiche Bewerterzahl:** Astra urteilt je Bildschirm strenger oder milder als die beiden anderen. Im Mittel über
  C2–C5 liegt Astra so weit von den beiden anderen entfernt:

  | Eingang | Einordnen | Plus | Fahrten | Bericht | Mehr |
  |---:|---:|---:|---:|---:|---:|
  | −5,9 | −4,1 | −2,5 | 0,0 | −8,2 | +4,5 |

  In der Gegenprobe bekommen Astras Entwürfe diese übliche Abweichung als geschätzte dritte Stimme. Ein Wechsel von Platz 1 zwischen Claude und
  Astra gilt nur, wenn er auch in der Gegenprobe hält.
- **Rechnung:** `runde1b.py` (Astras Punkte stehen im Skript, die übrigen kommen aus `abstimmung_runde1_roh.json`).

## Tabelle je Bildschirm (Punkte auf 100; „alt“ = Mittel Runde 1, „neu“ = Mittel aller Bewerter)

### 1 Eingang: **Gleichstand. C2 bleibt vorläufig Platz 1, Runde 2 entscheidet**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| C4 | Eine Fahrt nach der anderen | 79 | 84 | **92** | 81,5 | **85,0** | 85,0 | 3,67 | 4,0 · 5,0 | **gesperrt: A 3,67** |
| Aa | Fristlineal (Astra) | 86 | 75 | – | 80,5 | **80,5** | 78,5 | 4,50 | 5,0 · 5,0 | frei |
| C2 | Fristen-Tafel | 84 | 82 | 72 | 83,0 | **79,3** | 79,3 | 4,67 | 3,5 · 5,0 | nur mit neuem Grundstil (der jetzt gilt) |
| Ab | Abreißzettel (Astra) | 84 | 71 | – | 77,5 | 77,5 | 75,5 | 3,50 | 5,0 · 5,0 | gesperrt: A 3,5 |
| C5 | Offene Zeilen | 69 | 73 | 63 | 71,0 | 68,3 | 68,3 | 3,00 | 4,5 · 6,0 | gesperrt: A 3,0 |
| C3 | Wochenleiste | 73 | 69 | 56 | 71,0 | 66,0 | 66,0 | 2,67 | 4,0 · 5,0 | gesperrt: A 2,67 |

Nach der einfachen Regel liegt Astras Fristlineal 1,2 Punkte vor C2. In der Gegenprobe liegt C2 0,8 Punkte vorn. Der Wechsel hält also nicht.
Beides ist kleiner als die Messunschärfe. Der Bauplan aus Runde 1 (Nr. 7: Fristen-Tafel **mit** Astras Frist-Lineal als Kopf) verbindet
ohnehin beide Entwürfe. Diese Mischform wird in Runde 2 blind gegen C4 gestellt.

**Größter Streitpunkt:** Astras Favorit ist C4 „Eine Fahrt nach der anderen“ mit A 5. App-Chat und Prüfer gaben dort A 3, weil man nur eine
Fahrt sieht und nicht vergleichen kann. C4 hat jetzt das höchste Mittel (85,0), bleibt aber gesperrt (A 3,67).

### 2 Einordnen: **neuer Platz 1 C5 „Vorschlag mit Begründung“ (Claude)**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| **C5** | **Vorschlag mit Begründung** | 92 | 80 | **85** | 86,0 | **85,7** | 85,7 | 4,67 | **4,0** · 4,3 | **frei** (auch ohne neuen Grundstil) |
| C2 | Wisch-Feld mit Pflichtangaben | 92 | 86 | 75 | 89,0 | 84,3 | 84,3 | 4,67 | 3,5 · 4,5 | nur mit neuem Grundstil |
| Ab | Buchungsprobe (Astra) | 83 | 83 | – | 83,0 | 83,0 | 81,6 | 4,00 | 5,0 · 4,5 | frei |
| Aa | Streckensatz (Astra) | 82 | 82 | – | 82,0 | 82,0 | 80,6 | 4,00 | 5,0 · 2,5 | gesperrt: Aufbau 2,5 |
| C3 | Drei Spuren | 83 | 73 | 73 | 78,0 | 76,3 | 76,3 | 3,67 | 3,5 · 4,5 | gesperrt |
| C4 | Fahrtbeleg-Formular | 66 | 57 | 65 | 61,5 | 62,7 | 62,7 | 2,00 | 4,0 · 4,0 | gesperrt |

Astra hält das Wisch-Feld (C2) für „zu viele kleine Informationen“ (B 3). C5 zeigt den Vorschlag zuerst und darunter die Begründung, und das
ist der häufigste Fall. Der Wechsel betrifft zwei Claude-Entwürfe. Er hängt also nicht an der ungleichen Bewerterzahl.

**Bauen als:**
- C5 mit den Pflichtangaben-Häkchen und der gelb markierten Fehlstelle aus Runde 1 Nr. 6
- Knopf „Als dienstlich übernehmen“ statt „Stimmt so“ (Astra)
- Tachostände unter der Fahrtzeile (Astra)

### 3 Plus: **Platz 1 bleibt C2 „Drei Tafeln mit Vorwissen“ (knapp)**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| **C2** | **Drei Tafeln mit Vorwissen** | 87 | 90 | 74 | 88,5 | **83,7** | 83,7 | 4,67 | 5,5 · 6,0 | frei |
| Aa | Schreibpult (Astra) | 86 | 80 | – | 83,0 | 83,0 | 82,2 | 4,00 | 5,0 · 5,0 | frei |
| Ab | Fahrtenschalter (Astra) | 84 | 79 | – | 81,5 | 81,5 | 80,7 | 4,00 | 5,0 · 5,0 | frei |
| C4 | Großer Startknopf | 77 | 68 | **89** | 72,5 | 78,0 | 78,0 | 4,00 | 4,3 · 4,0 | frei (jetzt) |
| C5 | Häufige Ziele zuerst | 77 | 75 | 67 | 76,0 | 73,0 | 73,0 | 3,67 | 4,5 · 4,5 | gesperrt: A |
| C3 | Fächer | 58 | 58 | 55 | 58,0 | 57,0 | 57,0 | 3,00 | 3,5 · 2,5 | gesperrt |

Astra bevorzugt C4: Der große Startknopf ist für den Fahrtstart am schnellsten. C2 behält Platz 1, aber nur mit 0,7 Punkten Vorsprung.

**Übernehmen von Astra:**
- „Letzter Buchstand 48.215 km“ statt eines scheinbar aktuellen Tachostands
- „Fahrt nachtragen“ und „Kilometerstand erfassen“ als volle Wörter
- bei laufender Fahrt ersetzt „Fahrt beenden“ den Start (deckt sich mit Runde 1 Nr. 8)

### 4 Fahrten: **Platz 1 bleibt Aa „Tachokette“ (Astra)**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| **Aa** | **Tachokette (Astra)** | 96 | 90 | – | 93,0 | **93,0** | 93,0 | 5,00 | 5,0 · 5,0 | frei |
| C2 | Tacho-Kette mit Lücke | 86 | 79 | 77 | 82,5 | 80,7 | 80,7 | 4,67 | 5,3 · 4,7 | frei |
| Ab | Monatsprüfung (Astra) | 83 | 77 | – | 80,0 | 80,0 | 80,0 | 4,00 | 4,5 · 4,5 | frei |
| C3 | Zeitstrahl | 68 | 52 | 73 | 60,0 | 64,3 | 64,3 | 2,67 | 3,5 · 2,5 | gesperrt |
| C5 | Buchtabelle | 72 | 52 | 57 | 62,0 | 60,3 | 60,3 | 3,00 | 4,5 · 4,0 | gesperrt |
| C4 | Monatskalender | 57 | 54 | 53 | 55,5 | 54,7 | 54,7 | 2,00 | 4,0 · 4,5 | gesperrt |

Astra gibt Claudes C2 hier C 2 („irreführende Zustands- und Lückenkommunikation“). Das betrifft Teile, die in Runde 1 von C2 übernommen
werden sollten. Siehe Streitpunkt 2.

### 5 Bericht: **Platz 1 bleibt C2 „Monatsbogen mit Siegel“, mit Pflichtkorrekturen**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| **C2** | **Monatsbogen mit Siegel** | 92 | 90 | 78 | 91,0 | **86,7** | 86,7 | 5,00 | 5,0 · 6,0 | frei |
| Aa | Druckfahne (Astra) | 88 | 74 | – | 81,0 | 81,0 | 78,3 | 4,50 | 5,0 · 4,0 | frei |
| Ab | Jahresmaßstab (Astra) | 80 | 73 | – | 76,5 | 76,5 | 73,8 | 4,00 | 4,5 · 4,0 | frei |
| C5 | Abgabe-Checkliste | 76 | 76 | 73 | 76,0 | 75,0 | 75,0 | 3,00 | 4,5 · 5,0 | gesperrt: A |
| C3 | Große PDF-Vorschau | 72 | 61 | 58 | 66,5 | 63,7 | 63,7 | 3,67 | 4,5 · 5,0 | gesperrt: A |
| C4 | Jahr und 1-%-Regel | 60 | 59 | 51 | 59,5 | 56,7 | 56,7 | 2,00 | 4,5 · 4,5 | gesperrt |

Astra gibt C2 bei C (Ehrlichkeit) nur 1 Punkt. Gründe sind die Steuer-Ersparnis „2.140 €“ ohne Beleg, „Buch unverändert“ neben offenen Fahrten
und ein Export-Knopf, der nach fertiger Abgabe klingt. Platz 1 bleibt, aber diese drei Punkte sind Pflicht vor dem Bau (Streitpunkt 3).

### 6 Mehr: **neuer Platz 1 Ab „Betriebsblatt“ (Astra), mit Fahrzeugschein-Kopf aus C2**
| # | Variante | Claude | Prüfer | Astra | alt | **neu** | Gegenprobe | A-Mittel | sichtbar · Aufbau | Sperre |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| Aa | Sachregister (Astra) | 80 | 89 | – | 84,5 | 84,5 | 86,0 | 4,00 | 5,0 · 2,5 | gesperrt: Aufbau 2,5 |
| **Ab** | **Betriebsblatt (Astra)** | 88 | 78 | – | 83,0 | **83,0** | **84,5** | 4,50 | 5,0 · 3,5 | **frei** |
| C2 | Fahrzeugschein oben | 79 | 88 | 80 | 83,5 | 82,3 | 82,3 | 4,67 | 5,3 · 4,0 | frei |
| C5 | Mit Suche | 74 | 66 | 76 | 70,0 | 72,0 | 72,0 | 3,67 | 3,5 · 2,0 | gesperrt |
| C3 | Schalterbrett | 68 | 56 | 67 | 62,0 | 63,7 | 63,7 | 2,67 | 4,0 · 3,0 | gesperrt |
| C4 | Zwei Spalten | 61 | 44 | 63 | 52,5 | 56,0 | 56,0 | 3,00 | 4,0 · 3,5 | gesperrt |

Hier urteilt Astra milder als die anderen (+4,5). Deshalb hebt die Gegenprobe das Betriebsblatt sogar an. Der Wechsel hält in beiden Rechnungen.
Der Abstand bleibt klein (0,7 bzw. 2,2 Punkte).

**Bauen als:**
- Betriebsblatt-Aufbau mit Datensicherung als eigener Zeile (Runde 1 Nr. 2)
- darüber die Fahrzeugtafel aus C2 (Kennzeichen, Kilometer-Rolle)
- darunter die Vorschlagsregeln als Sätze aus C2
- echte iOS-Schalter (Astra)
- Gruppen Vorschläge · Aufzeichnung · Erinnerungen · Verwaltung (Astra)

### 7 Gesamtbild (nur zur Information) und Ersteinrichtung
Astra wertet unter den Gesamtbildern C2 „Schilderwald“ mit 72 am besten. Es folgen C3 69, C4 58 und C5 46. Ihre wichtigste Forderung: Der Knopf
heißt „4 Fahrten prüfen“ statt „Alle 4 bestätigen“, und die laufende Fahrt wird als Statuszeile auf allen Hauptseiten gezeigt. Die
Ersteinrichtung (Astra Aa) bleibt Platz 1, denn Astra hat sie nicht bewertet.

## Grundstil: **Platz 1 bleibt „Straßenatlas“, jetzt mit klarem Abstand**
| Grundstil | Claude | Prüfer | Astra | alt | **neu** |
|---|---:|---:|---:|---:|---:|
| **Straßenatlas** | 78 | 87 | **76** | 82,5 | **80,3** |
| Wegweiser | 76 | 81 | 72 | 78,5 | 76,3 |
| Kilometersatz (Astra) | 82 | 70 | – | 76,0 | 76,0 |
| Kassenbuch | 78 | 87 | 61 | 82,5 | 75,3 |
| Fahrzeugschein | 78 | 79 | 65 | 78,5 | 74,0 |
| Leitplanke | 74 | 79 | 57 | 76,5 | 70,0 |

Der Gleichstand mit dem Kassenbuch aus Runde 1 ist aufgelöst, Straßenatlas liegt jetzt 4 Punkte vorn. Astra urteilt zum „Corporate-Blau“: Der
Wegweiser sei nur „mittel bis hoch“ vom Marktführer entfernt, der Straßenatlas „sehr hoch“.

Astras Warnung gilt für alle Stile: Gelb und schmale Versalien dürfen nur Ausnahmen markieren. Sonst „verkauft die Oberfläche Stress statt
Entlastung“. Das deckt sich mit den Pflicht-Änderungen aus Runde 1: Gelb nur für „offen/Frist“, Versalien nur für kurze Etiketten.

## Neuer Stand Platz 1 (nach Runde 1b)
| Bildschirm | Runde 1 | **Runde 1b** | Änderung |
|---|---|---|---|
| 1 Eingang | C2 Fristen-Tafel (mit neuem Stil) | **C2 Fristen-Tafel + Frist-Lineal (vorläufig)** | Gleichstand mit Astras Fristlineal, Entscheidung in Runde 2 |
| 2 Einordnen | C2 Wisch-Feld | **C5 Vorschlag mit Begründung** | **geändert** |
| 3 Plus | C2 Drei Tafeln | **C2 Drei Tafeln** | bleibt, knapp |
| 4 Fahrten | Aa Tachokette (Astra) | **Aa Tachokette (Astra)** | bleibt |
| 5 Bericht | C2 Monatsbogen | **C2 Monatsbogen** | bleibt, mit Pflichtkorrekturen |
| 6 Mehr | C2 Fahrzeugschein oben | **Ab Betriebsblatt (Astra) mit Fahrzeugtafel aus C2** | **geändert** |
| 7 Ersteinrichtung | Aa Erster Eintrag (Astra) | **Aa Erster Eintrag (Astra)** | bleibt |
| Grundstil | Straßenatlas | **Straßenatlas** | bleibt, klarer |
| App-Symbol | Kilometerstein (Claude) | **Straßenbuch (Astra-Idee, Gelb/Schwarz/Blau)** | **geändert**, siehe `marke/abstimmung-name.md` |

**Folgen für den Bauplan oben („Was im Code … übernommen werden sollte“):**
- Nr. 6 (Einordnen) baut auf C5 auf statt auf C2. Die Häkchen je Pflichtangabe, die gelbe Fehlstelle und „Arbeitsweg“ als dritter Knopf bleiben.
- Nr. 2 (Datensicherung) wird Teil des Betriebsblatts.
- Nr. 11 (Menü-Symbol Eingang als Kilometerstein) entfällt. Ersatz: offenes Buch mit Mittelstreifen, passend zum neuen App-Symbol.
- Zusatzkriterium M heißt ab Runde 2 „passt zu Kilovia (Straße im Buch, Gelb/Schwarz)“.

## Offene Streitpunkte für Runde 2
1. **Eingang: eine Fahrt nach der anderen (C4) oder die Liste (C2 + Frist-Lineal)?** Astra gibt C4 A 5, die anderen beiden A 3. Runde 2 stellt beide Fassungen blind
   gegeneinander, und zwar mit Astras Verbesserung „zuerst die dringendste Fahrt, 1 von 4 · bis morgen“. Zu klären ist dabei, ob C4 mit
   „Alle anzeigen“ die Sperre bei A überwindet.
2. **„Kette geprüft“ und Lücken (Fahrten, Bericht).** Astra: Das Schloss und „Kette geprüft“ dürfen nur bedeuten, dass das Änderungsprotokoll
   unverändert ist. Ungeklärte Tachodifferenzen stehen getrennt daneben („1 ungeklärte Tachodifferenz“). Eine Lücke darf nicht mit einem Tipp
   „privat“ werden: Sie wird geprüft, als Fahrt nachgetragen oder als Eingabefehler korrigiert. Runde 1 wollte „Kette geprüft“ mit Schloss von
   C2 übernehmen. Vorschlag: zustimmen, das ist eine Frage der Ehrlichkeit (Kriterium C).
3. **Steuervergleich im Bericht.** Astra will die 1-%-Rechnung bzw. „2.140 € gespart“ ganz aus dem Bericht entfernen und höchstens als eigene,
   länderspezifische Funktion anbieten. Runde 1 Nr. 10 wollte den „1-%-Satz mit offenen Annahmen“ im Bericht. Vorschlag: aus dem Bericht nehmen
   und den Vergleich nur unter Mehr anbieten, mit offenen Annahmen.
4. **Sammelbestätigung.** Astra: „4 Fahrten prüfen“ statt „Alle 4 bestätigen“. Runde 1 Nr. 1: „N vollständige bestätigen“. Zu klären ist, ob
   der Knopf bei vollständigen Fahrten bestätigen darf oder nur zur Prüfung führt.
5. **Aussagen zur Speicherung (Mehr).** „Nur auf diesem iPhone“ und „keine Cloud“ erst nach technischer Prüfung endgültig formulieren. Dazu
   gehört die iCloud-Gerätesicherung von iOS.
6. **Plus: großer Startknopf (C4, Astra 89) gegen Drei Tafeln (C2).** Nur 0,7 Punkte Abstand zu Astras Schreibpult. In Runde 2 soll die
   Straßenatlas-Fassung von C2 noch einmal blind gegen Aa und C4 bewertet werden.
