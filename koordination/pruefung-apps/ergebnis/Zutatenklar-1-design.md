# Zutatenklar (Bilder cc8be85d3): blinde Design-Bewertung, 28.12.2026

Mittlere Noten: leicht/modern 8 · menschlich 8 · eigenständig 9 · Klarheit 7 · Handwerk 7. Ziel 9 noch nicht erreicht, Aufgaben beim Bauer.

## Prüfer A

### Zutatenklar: Bericht A (alle 8 Blätter gesehen, 9 Bilder in voller Größe)

## Noten
- **Leicht/modern 8**: Weißer Grund, feine Linien, viel Luft, ein oranger Knopf (02-start, 05-lexikon). Abzug: Das Ergebnis stapelt sieben Textzeilen in drei kleinen Größen vor der Liste (04-ergebnis).
- **Menschlich statt KI 8**: Der Textmarker, der aus dem Rand läuft, und die Frage „woher?“ wirken wie von Hand gesetzt (01-einstieg, 04-ergebnis). Abzug: 04-zustimmung fällt in den Standard zurück (Schild im Kästchen, drei Symbole im Kreis).
- **Eigenständig 9**: Riesige markierte Zutat statt Zahl oder Diagramm; im Vergleichsblatt hat das keine Schwester-App (02-start).
- **Klarheit 7**: „Fraglich“ mit Gründen sitzt sofort (04-ergebnis). Abzug: Das gute Ergebnis hat keine Farbe und liest sich wie eine Überschrift (04-nichts-fragliches); in 04-passt-nicht steht „Gelatine“ ohne Markierung und Frage.
- **Handwerk 6**: In 11 Bildern steht die Startseite unfertig: Knopf rund 48 pt zu hoch, darunter Listenreste, Loch unter „Gelatine“ (04-passt-nicht, 03-hersteller-fragen); dunkel ist das Wort fast unsichtbar (d-bezahlseite). Dazu abgeschnittene Zeile in 05-verlauf, blasser Knopf in 01b-ernaehrung.

Vorbehalt: Die 11 Bilder sind vermutlich mitten in der Einblendung entstanden; ob der Zustand bleibt, zeigt ein Standbild nicht. Dateiname und Inhalt passen dort nicht zusammen. Den Ergebnis-Bildschirm „passt nicht“ zeigt deshalb kein Bild, er ist nicht bewertet.

## Aufgaben nach Wirkung
**D1 Startseite immer fertig zeigen** (04-passt-nicht, 03-hersteller-fragen, 04-unvollstaendig, 04-vanille-fraglich, d-bezahlseite, d-passt-nicht, f-pl-fragen, g-aufgeklappt, g-unvollstaendig, s-nl-ergebnis, s-pt-ergebnis)
- Stört: Knopf schwebt zu hoch, darunter halbe Zeilen; Markierung und „woher?“ fehlen; dunkel steht Dunkel auf Dunkel.
- Lösung: Knopf ab dem ersten Bild fest 36 pt über der Leiste wie in 02-start, ohne Positionsanimation. Fläche vom Knopf bis zur Leiste deckend #FFFFFF, dunkel #0B0B0F. Markierung und „woher?“ sofort sichtbar; animiert wird höchstens die Markerbreite, 250 ms, nur beim ersten Öffnen. Solange Gelb fehlt, Wort dunkel in #FFFFFF.
- Abnahme: Bilder 0, 100 und 500 ms nach Öffnen, hell, dunkel und größte Schrift: Knopf an gleicher Stelle, nichts darunter, Wort lesbar. Danach „passt nicht“ neu aufnehmen.

**D2 Gutes Ergebnis auf einen Blick** (04-nichts-fragliches, 04-geklaert)
- Stört: Das erfreulichste Ergebnis ist das farbloseste, zweizeilig mit großem Zeilenabstand; der Haken am Produktbild ist winzig.
- Lösung: Gleiche Marker-Form wie „Fraglich“, Fläche #BFEBCB (dunkel #7FD69A), Schrift #101318, 34 pt halbfett, einzeilig, bis 28 pt verkleinerbar; Produktbild 56 pt bleibt rechts. Haken 20 pt auf #BFEBCB, auch in Verlauf und Startliste.
- Abnahme: „Fraglich“ und „Nichts Fragliches“ sind verkleinert auf 25 % an Farbe und Form unterscheidbar; kein Umbruch bei Standardschrift.

**D3 Ergebnis-Kopf entrümpeln** (04-ergebnis, 04-nach-dem-foto, s-es-ergebnis, s-fr-ergebnis)
- Stört: Zwischen Gründen und Zutatenliste stehen Produkt, Spuren und Allergie als dichter Kleintext; der Produktname steht erst an fünfter Stelle.
- Lösung: Produktname 15 pt #5B6472 direkt unter dem Marker, dann Gründe 17 pt mit 8 pt Abstand, 24 pt Luft, Zutatenliste. „Spuren: Milch. Bei Allergien immer die Packung lesen.“ als eine Zeile 15 pt #101318 direkt unter der Liste; der Satz „Spuren sind keine Zutat …“ wandert ins Antippen.
- Abnahme: Über der Liste nur Marker, Produktname, Gründe; Allergiehinweis ohne Scrollen über den Knöpfen sichtbar.

**D4 Einstieg lesbar und bedienbar** (01b-ernaehrung, 01c-strenge, g-einstieg)
- Stört: Gesperrtes „Weiter“ ist hellgrau auf mittelgrau; Erklärungen um 12 pt; bei größter Schrift ist auf 01 kein Knopf zu sehen.
- Lösung: Gesperrt Fläche #E6E9EF, Schrift #5B6472; aktiv #101318 mit #FFFFFF. Erklärungen 15 pt #5B6472. Knopf bei jeder Schriftgröße unten fest, Inhalt scrollt dahinter.
- Abnahme: Knopfschrift mindestens 4,5:1; „Weiter“ in g-einstieg ohne Scrollen sichtbar.

**D5 Verlauf sauber auslaufen lassen** (05-verlauf, d-verlauf, f-fr-verlauf)
- Stört: Letzte Zutatenzeile der Salami-Pizza verblasst halb, darunter leeres Band und lose Linie; die erste Zeile ist mit fünf Marken doppelt so voll wie die anderen.
- Lösung: Ausblendung entfernen, Liste läuft bis an die deckende Leiste. Je Produkt höchstens eine Zeile Marken, Rest als „+ 11 weitere“ 15 pt #5B6472; Spurenhinweis nur im Ergebnis.
- Abnahme: Kein verblasster Text, kein leeres Band über der Leiste; Zeilen höchstens 96 pt hoch.

**D6 Bezahlseite: Nutzen statt Wiederholung** (06-bezahlseite, f-fr-bezahlseite, f-pl-bezahlseite)
- Stört: Das Etikett aus dem Einstieg kommt nochmals und belegt ein Drittel; was das Abo bringt, sagt nur der Titel; Abbuchungstext um 12 pt.
- Lösung: Foto auf 120 pt Höhe, Zeile „Beispiel …“ weg. Darunter eine Zeile 17 pt: „Unbegrenzt Zutatenlisten prüfen“. Abbuchung und Kündigung 15 pt #101318, Erinnerungssatz 13 pt #5B6472. Knopf bleibt.
- Abnahme: Nutzen, Preis, Abbuchungstag und Knopf ohne Scrollen sichtbar, auch auf Polnisch; Abbuchungstext mindestens 15 pt.

## Prüfer B

### Zutatenklar, Bericht B (nur nach Bildern; Dateinamen ohne „Zutatenklar-“ und „.jpg“)

## Noten
- **Leicht/modern: 8.** Weißer Grund, viel Luft, ein starker Akzent (02-start, 01-einstieg). Abzug: 04-ergebnis hat zwischen Urteil und Zutatenliste sieben Zeilen Kleintext, 05-verlauf wird durch dreizeilige Markierungen schwer.
- **Menschlich statt KI: 9.** Textmarker und die Rückfrage „woher?“ sind eine echte Idee aus dem Alltag, dazu das Packungsfoto (01-einstieg). Nur 04-zustimmung fällt mit drei Symbolen in runden Kästchen ins Übliche zurück.
- **Eigenständig: 9.** Der angeschnittene gelbe Markerstrich mit Riesenwort kommt in keiner Schwester-App vor (02-start gegen vergleich.jpg) und trägt bis ins Lexikon und in den Brief (05-lexikon, d-fragen).
- **Klarheit: 7.** Foto-Knopf sofort klar (02-start), „Fraglich“ mit drei Gründen auch (04-ergebnis). Abzug: Das gute Ergebnis hat kein sichtbares Signal (04-nichts-fragliches), und das Riesenwort „Gelatine woher?“ drängt auf Start das Produkt in den Hintergrund (02-start).
- **Handwerk: 7.** Sauber gesetzt, acht Sprachen halten, Dunkel stimmt. Abzug: Foto-Knopf sitzt beim Aufbau rund 50 pt zu hoch, darunter liegen Listenreste (04-passt-nicht, s-nl-ergebnis, d-passt-nicht); Zeile halb abgeschnitten (05-verlauf); Kleintext um 12 pt (01b-ernaehrung, 05-profil).

## Aufgaben nach Wirkung
**D1 · 04-nichts-fragliches, 04-geklaert: Das gute Ergebnis wirkt leer.**
Stört: „Fraglich“ hat den großen Marker, „Nichts Fragliches“ nur schwarzen Text mit weitem Zeilenabstand; der Haken am Produktbild ist winzig.
Lösung: Gleicher angeschnittener Markerstrich in Grün #A8E6B8 (dunkel #5FCB82, Schrift #111318) hinter beiden Zeilen, 40 pt halbfett, Zeilenhöhe 46 pt; Haken 22 pt auf derselben Farbe am Produktbild, ebenso in 02-start und 05-verlauf. Der Satz „Das ersetzt kein Siegel“ bleibt direkt darunter.
Abnahme: Aus 1 m Abstand sind gut, fraglich und passt nicht auseinanderzuhalten; Wortlaut und Haken tragen die Aussage auch ohne Farbe.

**D2 · 04-passt-nicht, 04-unvollstaendig, s-nl-ergebnis, s-pt-ergebnis, g-aufgeklappt: Startseite springt beim Aufbau.**
Stört: Knopf rund 50 pt zu hoch, darunter ein leerer Streifen und Reste der Liste; „woher?“ fehlt noch und hinterlässt ein Loch.
Lösung: Knopf ab dem ersten Bild an der Endlage (12 pt über der Leiste), deckender Grund #FFFFFF bzw. #0B0B0F vom Knopf bis zur Leiste. Marker und „woher?“ sofort da; bewegt wird höchstens der Markerstrich, 250 ms.
Abnahme: Im Einzelbild-Durchlauf des Starts bewegt sich der Knopf nicht, unter ihm ist nie Listeninhalt zu sehen.

**D3 · 04-ergebnis, 04-aufgeklappt, d-ergebnis: Zu viel Kleintext vor der Liste.**
Stört: Drei Gründe, Produktzeile, Spuren und Allergiehinweis stehen fast ohne Abstand; die Gründe wiederholen, was die Liste markiert.
Lösung: Reihenfolge Urteil, Produktzeile 15 pt, drei Gründe 17 pt mit 8 pt Abstand, 24 pt Luft, Zutatenliste. Danach „Kann Spuren enthalten: Milch“ 15 pt. „Nicht für Allergien: Lies dafür immer die Packung.“ bleibt oben, einzeilig 13 pt #5B6270 unter der Produktzeile. Der Satz „Spuren sind keine Zutat …“ wandert hinter Antippen der Spurenzeile.
Abnahme: Zwischen Urteil und Liste höchstens fünf Zeilen; Allergiehinweis ohne Scrollen sichtbar.

**D4 · 05-verlauf, d-verlauf, f-pl-verlauf: Verlauf ist zu dicht.**
Stört: Der erste Eintrag trägt fünf Marker über drei Zeilen, der letzte bricht mitten in der Zeile weg.
Lösung: Je Eintrag Name 17 pt, Urteil 15 pt, eine Zeile mit der wichtigsten Zutat als Marker plus „+ 2 fragliche“ in #5B6270; Spurenzeile und unmarkierte Zutaten entfallen (stehen im Ergebnis). Feste Zeilenhöhe 92 pt, Bild 60 pt.
Abnahme: Sechs Einträge sichtbar, je höchstens ein Marker, keine halb ausgeblendete Zeile im Eintrag.

**D5 · 02-start, 08-start-dunkel: Riesenwort ohne Zusammenhang.**
Stört: „Gelatine woher?“ ist das Größte, das Produkt nur 17 pt ohne Bild; neu Dazugekommene verstehen nicht, dass hier eine Antwort aussteht.
Lösung: Produktbild 56 pt links neben Name (20 pt halbfett) und Urteil; Spurenzeile entfällt hier. Marker 44 pt, „woher?“ 28 pt in derselben Zeile, bei Platzmangel darunter. Status: „Antwort vom Hersteller steht aus, gefragt gestern“.
Abnahme: Produkt, offene Frage und nächster Schritt in 2 Sekunden benennbar; zwei Einträge unter „Zuletzt geprüft“ ganz über dem Knopf sichtbar.

**D6 · 01b-ernaehrung, 01c-strenge, 05-profil: Kleinschrift und matter Knopf.**
Stört: Erklärungen um 12 pt in Grau, der gesperrte Knopf ist grau auf grau und kaum lesbar.
Lösung: Erklärungen 15 pt, #5B6270 (dunkel #A9AFBC), 6 pt Abstand; gesperrter Knopf Fläche #E7EAF0, Schrift #5B6270, Text „Wähle mindestens eine“ (01b) bzw. „Wähle eine Möglichkeit“ (01c), nach der Wahl #111318 mit Weiß.
Abnahme: Kein Text unter 13 pt, Kontrast mindestens 4,5:1, alle vier Ernährungen ohne Scrollen sichtbar.

Nicht beurteilbar: Das Ergebnis „passt nicht“ fehlt, 04-passt-nicht, d-passt-nicht und weitere zeigen die Startseite (auch 03-hersteller-fragen, d-bezahlseite, s-nl-ergebnis).

## Prüfer C

### Zutatenklar – Bericht C (nur nach Bildern; Dateinamen ohne „Zutatenklar-“ und „.jpg“)

## Noten
- **Leicht/modern: 8** – Weißer Grund, feine Linien, ein großes Wort (02-start). Abzug: 04-ergebnis hat zwischen Urteil und Zutatenliste sieben Textzeilen fast ohne Luft; 06-bezahlseite hat vier kleine Zeilen direkt über dem Knopf.
- **Menschlich statt KI: 8** – Textmarker, „woher?“ und die Packungsfotos wirken wie von Hand (01-einstieg, 05-verlauf). Abzug: 04-zustimmung ist die Standardvorlage mit Symbolen in runden Kästchen, ohne Marker.
- **Eigenständig: 9** – Markerbalken vom Bildrand plus Frage-Etikett hat keine Schwester-App in vergleich.jpg; er trägt von 01-einstieg über 04-ergebnis bis 05-lexikon.
- **Klarheit: 8** – „Fraglich“ und der orange Fotoknopf sind sofort klar (04-ergebnis, 02-start). Abzug: Das gute Ergebnis hat kein Signal (04-nichts-fragliches); in 04-ergebnis stehen zwei gleich laute Knöpfe nebeneinander.
- **Handwerk: 7** – Größte Schrift, Dunkel und Sprachen halten weitgehend. Abzug: Start mit Loch unter „Gelatine“, Knopf zu hoch, Listenreste darunter (04-passt-nicht, g-unvollstaendig); angeschnittene Zeilen (02-start, 05-verlauf).

## Aufgaben
**D1 – Start baut sich sichtbar kaputt auf** (03-hersteller-fragen, 04-passt-nicht, 04-vanille-fraglich, d-passt-nicht, s-nl-ergebnis, g-unvollstaendig)
- Stört: Marker und „woher?“ fehlen (rund 90 pt Loch), der Fotoknopf sitzt etwa 50 pt zu hoch, darunter schauen Listenreste hervor. Im Dunkeln ist „Gelatine“ fast unsichtbar.
- Lösung: Knopf ab dem ersten Bild an der Endlage, ohne Bewegung. Unter ihm bis zur Leiste deckender Grund (#FFFFFF, dunkel wie der Seitengrund). „Gelatine“ sofort in Endfarbe, „woher?“ sofort sichtbar; nur der Marker #FFD05C zieht in höchstens 0,35 s von links auf. Bei „Bewegung reduzieren“ alles sofort.
- Abnahme: Aufnahmen bei 0, 0,1, 0,3 und 1 s zeigen Knopf an gleicher Stelle, kein Loch, keine Reste; hell, dunkel, größte Schrift.

**D2 – Ergebnis „Fraglich“ entschlacken** (04-ergebnis, s-es-ergebnis, s-pl-ergebnis, 04-nach-dem-foto)
- Stört: Gründe, Produkt, Spuren und Allergie-Hinweis kleben aneinander; Schwarz und Orange streiten um den Hauptknopf.
- Lösung: Reihenfolge Urteil → Produktzeile 15 pt #5F6675 → 16 pt Luft → drei Gründe 17 pt, Zeilenabstand 8 pt → 24 pt Luft → Zutatenliste. Spuren und Allergie-Hinweis als ein Block 13 pt direkt unter die Liste; über der Liste bleibt nur „Spuren: Milch · nicht für Allergien“ in 13 pt. „Hersteller fragen“ bleibt schwarz und füllt die Breite; „Nächstes“ wird runder Kameraknopf 56 pt, Grund #F1F3F8, Symbol #101218, mit Vorlesetext „Nächstes Produkt“.
- Abnahme: Über der Liste höchstens fünf Textzeilen nach dem Urteil (Deutsch, Standardschrift); genau ein farbkräftiger Knopf; Allergie-Hinweis ohne Scrollen sichtbar.

**D3 – Gutes Ergebnis bekommt ein Signal** (04-nichts-fragliches, 04-geklaert)
- Stört: „Nichts Fragliches“ steht schwarz auf Weiß, mit weitem Zeilenabstand; erst Lesen zeigt, dass es gut ausging. Das Häkchen am Produktbild ist winzig.
- Lösung: Überschrift 40 pt, Zeilenhöhe 46 pt, beide Zeilen auf Markerbalken in #BDEBCB (gleiche Form wie Gelb, vom linken Rand), Schrift #101218. Häkchen im Produktbild und im Verlauf 20 pt auf #BDEBCB. Wortlaut und „Das ersetzt kein Siegel“ bleiben.
- Abnahme: Aus 1 m Abstand sind gut, fraglich und passt nicht an Farbe und Wort unterscheidbar; in Graustufen am Zeichen.

**D4 – Angeschnittene Zeilen am unteren Rand** (02-start, s-en-start, 05-verlauf, d-verlauf)
- Stört: Auf Start verschwindet „Palmfett + 3 weitere“ halb hinter dem Knopf; im Verlauf endet Salami-Pizza halb verblasst, darunter liegt ein leerer Streifen mit Linie über der Leiste.
- Lösung: Start: Zeilen in „Zuletzt geprüft“ nur mit Name und Status, Bild 48 pt, Zeile 64 pt; Zutaten entfallen hier. Es erscheinen nur ganze Zeilen, letzte endet 16 pt über dem Knopf. Verlauf: Verblassen und leeren Streifen entfernen, Liste läuft bis an die Leiste; Zutaten je Eintrag höchstens zwei Zeilen, dann „+ 9 weitere“.
- Abnahme: In allen acht Sprachen auf Start keine halbe Textzeile im Ruhezustand; im Verlauf kein leerer Streifen.

**D5 – Zustimmung in die eigene Sprache holen** (04-zustimmung)
- Stört: Schwarzes Schild-Kästchen, drei graue Symbolkreise und eine am Trennstrich klebende Fußnote sehen nach Vorlage aus.
- Lösung: Schild und Symbolkreise entfallen. Titel 32 pt „So wird dein Foto gelesen“, linksbündig bei 20 pt. Drei Absätze mit 1-pt-Linien #E6E8EE: Schlagwort 17 pt halbfett, Text 15 pt; nur „OpenAI“ mit Marker #FFD05C. Der Profil-Hinweis rückt als Satz in den dritten Absatz. „Nicht jetzt“ als Textknopf 17 pt, 44 pt hoch, ohne Fläche.
- Abnahme: Kein Symbol im Kästchen; Empfänger, Gesendetes und Widerruf ohne Scrollen lesbar; nichts berührt den Trennstrich.

**D6 – Lexikon: Marker verliert seine Wirkung** (05-lexikon, d-lexikon, g-lexikon, f-pl-lexikon; in f-fr-lexikon fehlt er ganz)
- Stört: Unter „Für mich“ ist jede Zeile gelb und trägt fast immer „woher?“; nichts sticht heraus. In der französischen Aufnahme sind alle Zeilen unmarkiert.
- Lösung: Namen 17 pt halbfett #101218 ohne Fläche, davor ein 4 pt breiter, 20 pt hoher Markerstrich (#FFD05C fraglich, #FFA79E passt nicht). „woher?“/„strittig“ einmal als Gruppentitel 20 pt über der jeweiligen Gruppe statt je Zeile. Voller Marker nur in der geöffneten Zutat.
- Abnahme: Höchstens ein Frage-Etikett je Gruppe; alle Sprachen zeigen dieselbe Kennzeichnung ab dem ersten Bild.

Hinweis: Elf Aufnahmen zeigen den Startbildschirm statt des im Namen genannten Bildschirms (u. a. 04-passt-nicht, 04-vanille-fraglich, 04-unvollstaendig, d-bezahlseite, g-aufgeklappt). „Passt nicht“ als Ergebnis und die Fragen auf Deutsch hell sind deshalb nicht beurteilt.

