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
