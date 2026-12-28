# Boerse (Belego), Design nach Lauf 15 (28.12.2026)

Bilder: Commit aa8903aba (158 Bilder), drei unabhängige Prüfer, blind.

| Prüfer | leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|---|
| A | 9 | 9 | 9 | 8 | 8 |
| B | 9 | 9 | 9 | 8 | 8 |
| C | 9 | 9 | 9 | 8 | 8 |
| **Mitte** | **9** | **9** | **9** | **8** | **8** |

## Bauen (mindestens zwei Prüfer oder sachlich falsch)
- E1 Dollar-Warnung (A, B, C)
- E2 Offene Angabe benennen: „Steuern eintragen“ (A, C)
- E3 Kopfbereich bei größter Schrift deckend, zum fehlerhaften Feld rollen (B, C, Bauer)
- E4 Teilverkauf als Geldeingang, Summe mit Betrag (B, C)
- E5 Zeile „Auswertung“ mit Aussage (B, C)
- E6 Farben der Auswertung gleich wie im Depot (A, C)
- E7 Sachfehler: Hauptknopf durch die Menüleiste geschnitten, größte Schrift (A)
- E8 Zu klären: fehlender Marker im französischen Beispielbeleg (A); zwei beim ersten Start leere Seiten (Bauer); Motiv 3d-auswertung-rechnung

Nur ein Prüfer, nicht bauen: B D3, B D6, A D4.


---

## Bericht A

# Boerse (Belego), Runde 15, Bericht A
Alle 16 Blätter und der Vergleich angesehen, 15 Bilder vergrößert. Dateinamen ohne Vorsatz „Boerse-“ und „.jpg“.

## Noten
- **Leicht/modern: 9.** `3-depot`, `5-ausschuettungen`: weißer Grund, eine große Zahl, feine Linien, ein Akzent. Nichts wirkt schwer.
- **Menschlich statt KI: 9.** `1-begruessung`, `3e-position`: Textmarker und Belegzettel tragen einen Gedanken, keine Kastenreihen, keine Schmuck-Symbole.
- **Eigenständig: 9.** `4b-pruefen`, `3-depot-nach-speichern`: Das Markerband von der Belegzeile zur Zahl hat keine Schwester-App in `vergleich`.
- **Klarheit: 8.** Normalfall `4b-pruefen` sofort klar. Abzug: `4c-pruefen-dollar-warnung` (Fehler weit weg vom Feld, Knopf sagt trotzdem „Speichern“) und `4c-pruefen-steuer-offen` (Knopf „Eintragen“ ohne zu sagen, was).
- **Handwerk: 8.** Abzug: `10-ein-beleg-groesste-schrift` (Knopf durchgeschnitten), `11-position` und `12-320-position` (hängender Punkt), `3d-auswertung-anbieter` (Farben wechseln gegenüber dem Depot), `9-fr-erfassen-ohne-rest` (Marker fehlt).

## Aufgaben nach Wirkung
**D1 · `4c-pruefen-dollar-warnung`, `12-320-…`, `10-pruefen-dollar-warnung-groesste-schrift`**
- Stört: 30,00 € steht schwarz und hellblau markiert da, als wäre es richtig. Der Fehlertext steht rund 450 pt tiefer am Knopf; bei größter Schrift ist das Feld gar nicht mehr zu sehen. „Speichern“ sieht frei aus.
- Lösung: Wert „30,00 €“ im vorhandenen Beerenton der Fehlerwerte (wie „fehlt“), Stift bleibt. Direkt darunter, linksbündig, 15 pt im selben Ton: „30,00 ist der Betrag in USD. Bitte in EUR eintragen.“ Roter Text über dem Knopf entfällt, dort 13 pt grau „Bitte noch prüfen: Bruttobetrag.“ Knopf heißt „Betrag ändern“ und öffnet das Feld. Bei größter Schrift zum Feld rollen.
- Abnahme: Feld, Fehlertext und Knopf in einem Bild, auch bei 320 pt und größter Schrift; kein „Speichern“, solange der Fehler besteht.

**D2 · `4c-pruefen-steuer-offen` (ebenso `4c-pruefen-keine`, `4c-pruefen-vor-steuern`)**
- Stört: Der Knopf heißt nur „Eintragen“, während bis zu drei Felder offen sind. Der Beleg zeigt eine leere „Kapitalertragsteuer“, gefragt wird aber zuerst nach Gebühren.
- Lösung: Knopf nennt das Feld: „Steuern eintragen“, „Gebühren eintragen“. Offene Felder, die auf dem Beleg stehen, kommen zuerst: hier Steuern, mit Markerband (#D0E7F1) von der Zeile „Kapitalertragsteuer“ zum Feld. Danach Gebühren, dann Quellensteuer.
- Abnahme: Knopftext und markiertes Feld nennen dasselbe Wort; steht die Zeile auf dem Beleg, ist sie verbunden.

**D3 · `10-ein-beleg-groesste-schrift`**
- Stört: „Nächsten Beleg erfassen“ wird von der Menüleiste mitten in der zweiten Zeile durchgeschnitten. Dazu steht „5 Stück“ doppelt, einmal grau und einmal in „5 × 126,10 €“.
- Lösung: Bei den Bedienungshilfe-Schriftgrößen heißt der Knopf „Nächster Beleg“ (einzeilig, 60 pt hoch). Graue Zeile „5 Stück“ entfällt, wenn darunter „5 × …“ steht, in allen Schriftgrößen (auch `3a-ein-beleg-nach-speichern`). Inhalt unten 24 pt Abstand zur Leiste.
- Abnahme: Knopf im Startbild ganz sichtbar oder ganz unterhalb, nie eine halbe Textzeile; Stückzahl je Zeile einmal.

**D4 · `11-position`, `12-320-position`**
- Stört: „Kurs 128,40 € ·“ endet mit einem hängenden Trennpunkt, daneben drängt „85 Stück“; drei graue Zeilen neben dem Marker wirken gequetscht.
- Lösung: Passt die Zeile nicht, feste Aufteilung ohne Punkt: Zeile 1 „Kurs 128,40 €“, Zeile 2 „Stand 18.12.2026“. „39,9 % Ihres Depots“ rückt auf schmalen Geräten in den Abschnitt „Was ist daraus geworden?“ als normale Zeile (17 pt, Wert rechts).
- Abnahme: Bei 320 und 375 pt endet keine Zeile mit „·“; höchstens zwei graue Zeilen neben „85 Stück“.

**D5 · `3d-auswertung-anbieter` gegen `3-depot`**
- Stört: Dieselben Werte haben andere Farben: Allianz ist im Depot blaugrün (#599D9C), hier blau (#3B6EAF); Siemens wird grau-lila. Das Wiedererkennen geht verloren, der Bildschirm wirkt bunter als der Rest.
- Lösung: Unter „Anbieter“ die Depotfarben in derselben Reihenfolge: #075269, #317F83, #599D9C, #7DB7B8, #A4C0CB. Im Punktefeld zwischen zwei Gruppen 6 pt zusätzliche Lücke, damit Nachbartöne trennbar bleiben.
- Abnahme: Allianz, Siemens und Münchener Rück haben in Depot und Auswertung denselben Ton; Gruppengrenzen ohne Legende erkennbar, auch dunkel.

**D6 · `9-fr-erfassen-ohne-rest` gegen `4-erfassen-ohne-rest`**
- Stört: Im französischen Beispielbeleg fehlt der Marker hinter „Montant brut“; deutsch und polnisch ist er da. Ohne ihn ist der Zettel nur ein Zettel. (Kann ein Aufnahmezeitpunkt vor dem Ende der Bewegung sein.)
- Lösung: Marker #DDF0F4 hinter der letzten Zeile in jeder Sprache; Endzustand steht auch bei „Bewegung reduzieren“ sofort.
- Abnahme: Neue Aufnahme FR, NL, PL, EN zeigt den Marker.

---

## Bericht B

# Boerse (Belego), Runde 15, Bericht B
Gesehen: alle 16 Blätter, Vergleichsblatt, 18 Bildschirme einzeln vergrößert. Hexwerte sind aus den Bildern geschätzt; vorhandene Farbtöne der App verwenden.

## Noten
- **Leicht/modern: 9.** Weißer Grund, dünne Linien, eine große Zahl, ein Akzent (Boerse-3-depot, Boerse-5-ausschuettungen). Nichts wirkt schwer.
- **Menschlich statt KI: 9.** Der Textmarker, der vom Beleg zur Erklärung läuft, ist eine echte Idee und trägt durch (Boerse-1-begruessung, Boerse-4b-pruefen, Boerse-3e-position). Keine Symbolkästchen, keine Verläufe.
- **Eigenständig: 9.** Papierstapel und Markerband hat keine Schwester-App (vergleich.jpg, Boerse-11-depot). Nur Preiswacht liegt mit Petrol und großer dünner Zahl in der Nähe.
- **Klarheit: 8.** Einstieg, Erfassen und Prüfen versteht man sofort. Abzug: Warnung und voller Knopf „Speichern“ widersprechen sich (Boerse-4c-pruefen-dollar-warnung); „480 € von 1.000 €“ sagt nicht, ob verbraucht oder frei (Boerse-3-depot); die versprochenen Kosten fehlen auf dem Depot.
- **Handwerk: 8.** Kleine Geräte und Sprachen sitzen sauber. Abzug: Bei größter Schrift läuft Text unter Uhr und Akku, und das fehlerhafte Feld ist nicht im Bild (Boerse-10-pruefen-dollar-warnung-groesste-schrift); „Speichern und weiter“ steht verloren (Boerse-4d-von-hand-voll).

## Aufgaben nach Wirkung
**D1 · Boerse-4c-pruefen-dollar-warnung, Boerse-12-320-pruefen-dollar-warnung**
Stört: Die Warnung steht rund 430 pt unter dem falschen Betrag, das Feld selbst sieht richtig aus, und der Hauptknopf lädt zum Speichern ein.
Lösung: Betrag „30,00 €“ in Warnfarbe #A3195B. Direkt darunter, linksbündig, 14 pt, #A3195B: „Das ist der Betrag in USD. Bitte in EUR eintragen.“ Hauptknopf heißt „Betrag ändern“ und öffnet das Feld. Darüber 13 pt grau „Bitte noch prüfen: Bruttobetrag.“ Der rote Absatz über dem Knopf entfällt.
Abnahme: Warnung höchstens 8 pt unter dem Feld; „Speichern“ erscheint erst, wenn der Betrag geändert ist.

**D2 · Boerse-10-pruefen-dollar-warnung-groesste-schrift**
Stört: „Zahltag 25.11.2026“ liegt lesbar unter Uhr, Kamera-Aussparung und Akku; der gemeinte Bruttobetrag ist weggerollt.
Lösung: Deckende Fläche in Grundfarbe (#FFFFFF, dunkel #0D1013) vom oberen Rand bis Unterkante Schließen-Knopf, sobald gerollt wird, mit Haarlinie #DCE5E8. Bei einer Warnung zum betroffenen Feld rollen, Feld 16 pt unter dieser Kante.
Abnahme: Bei größter Schrift, hell und dunkel, kein Text hinter der Statuszeile; Feld und Warnung zugleich sichtbar.

**D3 · Boerse-3-depot (auch dunkel, verborgen, en, fr, nl, pl)**
Stört: „480 € von 1.000 €“ lässt offen, ob 480 € verbraucht oder übrig sind.
Lösung: Rechts nur „noch 520 € frei“, 16 pt, #46565C. Betrag passend zum Blatt „Noch frei 520,05 €“, auf volle Euro abgerundet. Verborgen: „noch ••• frei“. „von 1.000 €“ entfällt, es steht im Blatt.
Abnahme: Zeile einzeilig bei 320 pt in allen Sprachen; Betrag passt zu Boerse-3-depot-freistellung.

**D4 · Boerse-3-depot, Zeile „Auswertung“**
Stört: Die App verspricht Kosten, auf dem Depot steht dazu nichts; „Auswertung“ gibt keinen Grund zum Antippen.
Lösung: Zeile heißt „Kosten und Verteilung“, rechts „37 € im Jahr“, 16 pt, #46565C, Pfeil bleibt. Ohne Plus rechts „mit Plus“. Keine neue Zeile, kein neuer Kasten.
Abnahme: Jahreskosten ohne Antippen lesbar, gleicher Wert wie in Boerse-3d-auswertung (37,08 €); bei 320 pt darf der Wert unter den Namen rücken.

**D5 · Boerse-3e-position-teilverkauf**
Stört: Der Verkauf „1.267,10 €“ sieht aus wie ein Kauf; die Schlusszeile „= 75 Stück“ hat keinen Betrag, obwohl sie ohne Verkauf einen hat.
Lösung: Zweite Zeile des Verkaufs „3.12.2026 · Verkauf, erhalten“, Betrag „+ 1.267,10 €“ in #00576A. In der Schlusszeile rechts „8.100,00 €“, 16 pt halbfett, darunter 13 pt „Anschaffungswert, mit 9,97 € Gebühren“. Die doppelte Zeile „Anschaffungswert“ entfällt, Überschrift darunter wie sonst „Was ist daraus geworden?“.
Abnahme: Zu- und Abfluss auf einen Blick unterscheidbar; Aufbau mit und ohne Verkauf gleich.

**D6 · Boerse-4d-von-hand-voll**
Stört: „Speichern und weiter“ steht als loser Textlink unter „Weitere Angaben“, weit weg von „Speichern“.
Lösung: Als Textknopf „Speichern und nächsten eingeben“ mittig, 16 pt halbfett #00576A, 44 pt hoch, 8 pt unter „Speichern“, wie „Zum Depot“ in Boerse-2-startplan. Der Link oben entfällt.
Abnahme: Beide Speicher-Wege stehen unten zusammen; nur einer ist gefüllt; bei 320 pt nichts verdeckt.

---

## Bericht C

# Bericht C: Boerse (Belego)

## Noten
- **Leicht/modern: 9.** `Boerse-3-depot.jpg`: weißer Grund, eine dünne große Zahl, feine Linien, viel Luft. Eine Akzentfarbe, keine Kästchen-Symbole.
- **Menschlich statt KI: 9.** `Boerse-1-begruessung.jpg`: Der Textmarker läuft von der Gebühr auf dem Beleg zur Antwort „Wofür sind die 1,50 €?“. Das ist eine echte Idee, kein Baukasten.
- **Eigenständig: 9.** `vergleich.jpg` und `Boerse-3e-position.jpg`: Markerband, Belegstapel und Rechenzeilen hat keine Schwester-App. Abzug: In `Boerse-3d-auswertung-anbieter.jpg` verlässt die App ihre eigene Farbwelt.
- **Klarheit: 8.** `Boerse-4b-pruefen.jpg` ist sofort verständlich. Abzug: `Boerse-4c-pruefen-dollar-warnung.jpg` meldet einen Fehler und bietet trotzdem „Speichern“ an. `Boerse-4c-pruefen-steuer-offen.jpg` sagt nur „Eintragen“, ohne zu sagen, was.
- **Handwerk: 8.** Normale Größe, kleines iPhone, Dunkel und vier Fremdsprachen sind sauber. Abzug: `Boerse-10-pruefen-dollar-warnung-groesste-schrift.jpg` (Text läuft in Uhrzeit und Akku), `Boerse-3e-position-teilverkauf.jpg` (Summenzeile ohne Betrag).

## Aufgaben nach Wirkung
**D1 · Dollar-Fehler lösen statt nur melden** · `Boerse-4c-pruefen-dollar-warnung.jpg`
- Stört: Oben steht falsch „30,00 €“, der Hinweis dazu rund 430 pt tiefer, der Knopf heißt „Speichern“. Zugleich behauptet der Text, es sei umgerechnet worden.
- Lösung: Wert „30,00 € ?“ in #A3195B. Direkt darunter 14 pt: „Auf dem Beleg stehen 30,00 USD. Umgerechnet: 26,44 €.“, dann Textknopf „Anders eintragen“. Hauptknopf „26,44 € übernehmen“, darüber 12 pt „Bitte noch prüfen: Bruttobetrag.“. Markerband wie in `Boerse-4c-pruefen-dollar-offen.jpg`. Roter Text über dem Knopf entfällt.
- Abnahme: Kein Bild zeigt Fehlertext und „Speichern“ zusammen; Hinweis höchstens 12 pt unter dem Wert.

**D2 · Hauptknopf nennt die Angabe, Reihenfolge folgt dem Beleg** · `Boerse-4c-pruefen-steuer-offen.jpg`, auch `4c-pruefen-keine`, `4c-pruefen-vor-steuern`, `9-fr-pruefen-vor-steuern`
- Stört: Der Ausschnitt endet mit „Kapitalertragsteuer“ ohne Betrag, gefragt wird aber zuerst nach Gebühren. „Eintragen“ lässt offen, was.
- Lösung: Zuerst „Steuern · fehlt“, mit Markerband von der Zeile „Kapitalertragsteuer“ dorthin. Danach Gebühren und Quellensteuer. Knopf „Steuern eintragen“ bzw. „Gebühren eintragen“, 16 pt, einzeilig.
- Abnahme: Kein Hauptknopf heißt nur „Eintragen“/„Saisir“; erste offene Angabe ist die im Ausschnitt markierte.

**D3 · Größte Schrift: Kopf und Knöpfe** · `Boerse-10-pruefen-dollar-warnung-groesste-schrift.jpg`, `Boerse-10-startplan-groesste-schrift.jpg`
- Stört: „Zahltag 25.11.2026“ scheint beim Rollen durch Uhrzeit und Akku. Im Startplan bleibt die Knopfschrift klein, in „Prüfen“ wächst sie.
- Lösung: Deckende Kopffläche #FFFFFF (dunkel: Grundfarbe) von der Oberkante bis 8 pt unter den Schließen-Knopf, darunter Linie 0,5 pt #DCE5E8. Knopfschrift überall mitwachsend bis 24 pt, Knopfhöhe mindestens 64 pt, Zweitknopf 20 pt.
- Abnahme: Gerollt ist kein Text hinter der Statuszeile sichtbar; Hauptknöpfe in Begrüßung, Startplan und Prüfen gleich groß.

**D4 · Teilverkauf verständlich abschließen** · `Boerse-3e-position-teilverkauf.jpg`
- Stört: Der Verkaufserlös steht wie ein Kaufpreis in derselben Spalte, und „= 75 Stück“ endet ohne Betrag. Beim Vollbestand steht dort einer.
- Lösung: Verkaufszeile „Verkauf · Erlös“, Betrag in Regular #52646B statt halbfett. Summenzeile rechts „8.100,00 €“, darunter 12 pt „Kaufpreis der 75 Stück, mit 9,97 € Gebühren“. Zeile „Anschaffungswert“ entfällt; Überschrift „Was ist daraus geworden?“ wie in `Boerse-3e-position.jpg`.
- Abnahme: Beide Positionsbilder haben denselben Aufbau; 8.100,00 € steht genau einmal da.

**D5 · Kosten schon im Depot zeigen** · `Boerse-3-depot.jpg`
- Stört: „Auswertung“ ist die einzige Zeile ohne Aussage. Dass hier die Kosten stehen, errät niemand; darunter sind 110 pt leer.
- Lösung: Zeile „Kosten und Verteilung“, rechts „0,14 € je 100 €“ in 16 pt #52646B wie beim Freistellungsauftrag. Ohne Plus rechts „mit Plus“. Auf 320 pt Breite Wert unter den Namen. Nichts kommt zusätzlich hinzu.
- Abnahme: Die Kosten sind ohne Antippen lesbar; Zeile bei 402 pt einzeilig; bei verborgenem Depot „•••“.

**D6 · Punktebild in der eigenen Farbwelt** · `Boerse-3d-auswertung-anbieter.jpg`
- Stört: Blau und Flieder kommen sonst nirgends vor. Vanguard und Münchener Rück sind zwei ähnliche Petroltöne und leicht zu verwechseln.
- Lösung: In Reihenfolge #00596B, #8DBAC4, #3D8594, #C3DAE0, #64757C, dieselben Töne in der Legende. Dunkel: hellere Entsprechungen mit gleichem Abstand.
- Abnahme: Kein Blau oder Flieder; benachbarte Gruppen auch in Graustufen unterscheidbar.
