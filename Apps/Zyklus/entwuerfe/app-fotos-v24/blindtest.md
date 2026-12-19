# Blindtest Calendula – app-fotos-v24 (unabhängige Design-Prüfung, 19.12.2026)

Grundlage: nur die 12 Bildschirmfotos in diesem Ordner, Heute-Fotos der Firmen-Apps unter `docs/screenshots/`
(Bauchgefuehl, Haarbild, Ketoblick, Leichtraum, Rotstift, Laechelcheck, Stilfaden, Verkaufsklar), Wissen über Flo, Clue,
Cal AI, Apple Health, `koordination/DESIGN_STANDARD.md` (Zweig `cznay1`). Kein Quellcode, keine BEGRUENDUNG, kein älterer Blindtest gelesen.
Farbwerte aus Pixeln der JPGs gemessen (JPG-Toleranz ± 2), Kontraste nicht geschätzt.

Gemessen:

| Stelle | Wert | Standard |
|---|---|---|
| Grund Heute, Kalender, Verlauf, Ich | #F4F8FB | kühles Hellgrau, im Rahmen (Bereich #F6F7F9…#FAFAFB, 1–2 Stufen dunkler, unkritisch) |
| Grund Begrüßung, Bezahlseite [B] | #F3F2F7 | iOS-Gruppengrau, leicht violett; anderes Grau als die App-Seiten |
| Karten | #FFFFFF | weiß auf Hellgrau, ok |
| Grund dunkel / Karte dunkel | #0B0A0F / #13161D | echtes Dunkel, ok |
| Knopf hell / dunkel | #CF493E / #F1675D | Koralle laut Rahmen |
| Periodenbogen | #ED685F | Koralle |

## Urteil

**(a) Leicht, modern, hochwertig: ja.**
Kühles Hellgrau, weiße Karten mit feinem Schatten, viel Luft, SF Pro mit großer leichter Zahl („24“, „Ø 29“), ein Hauptknopf je
Bildschirm als Koralle-Pille, feine Linien-Symbole, keine Großbuchstaben-Etiketten, keine Emojis. Dunkelmodus sauber. Liegt auf
dem Niveau von Clue und Cal AI und klar über den Firmen-Apps auf `docs/screenshots/` (dort noch Serifen, Rosa-Verläufe, Beige-Knöpfe).
Kleine Abzüge: Begrüßung [B] mit fett gesetzten Fließtexten wirkt schwerer als der Rest. Die drei untereinander gestapelten Links auf
der Bezahlseite [B] wirken grob.

**(b) Menschlich: menschlich, mit Resten von Schablone.**
Eigene Handschrift: Halbbogen mit Periodenstück, blauem Fruchtbar-Stück, Eisprung-Raute und hohlem Kreis für „nächste Periode“.
Die Raute kehrt in Kalender, Legende und Erinnerungs-Symbol wieder. Dazu die Ringelblume als Marke und die Kalender-Markierungen als
Striche unter den Zahlen statt gefüllter Kreise sowie Strichelung für „erwartet“. Die Verlauf-Balken mit Ø-Linie sind durchdacht.
Schablonen-Muster: „Ich“ ist eine reine iOS-Einstellungsliste. „Letzte Einträge“ ist eine Standard-Listen-Karte. Eintragen ist ein
gleichförmiges Chip-Raster wie in jeder Tracker-App. Die Bezahlseite [B] folgt dem bekannten Aufbau „Abzeichen-Symbol, Titel, zwei
Tarifkarten, Knopf, Linkstapel“.

**(c) Zu ähnlich: nein.**
Flo zeigt einen vollen Kreis mit Text in der Mitte und Pink/Rosa-Flächen. Clue zeigt einen Ring mit Tagespunkten. Apple Health
zeigt eine Zeitleiste mit Punkten. Der offene Halbbogen mit Raute ist hier unterscheidbar. Der Verlauf ähnelt Clues
„Zyklusverlauf“ (Balken je Zyklus) im Prinzip, aber nicht im Bild. Firmen-Apps: Die Menüleiste mit rotem Strich über dem aktiven Reiter
teilen sich Calendula, Rotstift und Laechelcheck (Kern). Die Knopf-Koralle #CF493E liegt nah am Rotstift-Rot #C62E3A, wegen
Rahmen und anderem Thema aber keine echte Verwechslung. Nur beobachten.

**(d) Verstöße gegen DESIGN_STANDARD (im Rahmen):**
1. Begrüßung [B]: Die drei Nutzen-Texte sind fett gesetzt. Der Standard verlangt „Text regular“. Nur der Anfang darf fett sein (z. B. „Kein Konto, keine Cloud, keine Werbung:“).
2. Begrüßung und Bezahlseite [B]: Der Grund #F3F2F7 ist leicht violett und weicht vom App-Grund #F4F8FB ab. Er liegt knapp unter dem erlaubten Bereich. Kein harter Verstoß, aber zwei verschiedene Grautöne in einer App.
3. Sonst keine: keine Serifen, keine Großbuchstaben-Etiketten, keine verbotenen Grundtöne, keine dicken Rahmen, keine Emojis. Hauptknopf: Pille, einmal je Bildschirm.

**(e) App Store (Gestaltung): mit kleinen Korrekturen.**
Nichts davon blockiert die Freigabe. Die Korrekturen unten heben den Eindruck von „sehr gut“ auf „Spitze“.

## Fehler (objektiv)

1. **Kalender, Legende „erwartet“:** Ein Eintrag steht für zwei verschiedene Zeichen (gepunktete Linie unter dem 24., gestrichelte Fläche 25.–29.). Man sieht nicht, was der Punkt-Strich am 24. bedeutet (früher möglicher Beginn?). Entweder zwei Einträge („möglicher Beginn“ und „erwartet“) oder nur ein Zeichen.
2. **Heute, schwarzer Punkt auf dem Bogen:** Er markiert „heute“, ist aber nirgends beschriftet. Die anderen drei Zeichen (Periode, fruchtbar, nächste Periode) sind beschriftet. Der Punkt ist das wichtigste Zeichen und das einzige ohne Text, deshalb verwechselbar mit einem Ereignis. In allen Sprachen gleich (fr/nl ebenso).
3. **Begrüßung [B]:** Hierarchie wie (d)1. Fließtext fett, deshalb wirkt der Block schwer und es gibt keinen Unterschied zwischen Aussage und Erklärung.
4. **Eintragen:** Der Hinweis „Erst etwas auswählen.“ steht klein unter dem rechten Kopf-Knopf und ragt aus der Kopfzeile heraus. Das wirkt wie ein Ausrichtungsfehler. Besser weglassen (ein ausgegrauter „Speichern“-Knopf reicht) oder in eine eigene Zeile unter dem Datum setzen.
5. **Ich:** Ausgewählt ist „Zyklus verfolgen“ mit Koralle-Text auf blassem Koralle-Grund. Kontrast am echten Gerät messen (nicht aus dem verkleinerten Foto geschätzt). Ausgewählt und nicht ausgewählt unterscheiden sich nur durch die Farbe, ein Häkchen oder eine Kontur fehlt (Farbenblindheit).

Rechnerisch geprüft, ohne Fehler: Zykluslängen im Verlauf (28/29/30/28/29, Ø 28,8 → 29, Spanne 28–30), Zyklustag 24 am 19.12. bei
Beginn 26.11., nächste Periode 25.12., Eisprung 11.12. (25.12. − 14), fruchtbar 6.–12.12., Periode Ø 5 Tage passend zu
„5 Zyklen / 6 Perioden“, erste Abbuchung 26.12. = 19.12. + 7 Tage, „über 50 % günstiger“ (35,99 € gegenüber 83,88 € = 57 %).
Sprachfotos fr/it/nl/pt: keine Abschneidungen, Datum und Kleinschreibung je Sprache richtig, pt durchgehend europäisch (Registar/Registo/contraceção).

## Geschmack (kein Fehler)

- Heute: Die Karte „Letzte Einträge“ mit „Heute – Noch nichts für heute eingetragen“ wiederholt, was der Knopf schon sagt. Ein Satz unter dem Knopf oder nur die letzten echten Einträge wären ruhiger.
- Heute: Das Datum mit Blumen-Symbol über dem Titel ist gut. Die Blume könnte stattdessen klein im Bogen (Mitte unten) sitzen wie auf der Begrüßung, damit das Markenzeichen auch auf Heute wirkt.
- Kalender: Der fette Monatsname „Dezember“ ist kräftiger als alle anderen Titel (Heute, Verlauf, Ich). Eine Stufe leichter oder gleiche Größe wie die anderen Titel.
- Verlauf: Der Punkt am Balkenende verdoppelt die Länge. Die Balken allein oder nur die Punkte (Punktdiagramm um die Ø-Linie) wären leichter. Die Periodentage könnten als dunkleres Stück am Balkenanfang erscheinen, das wäre ein echter Mehrwert gegenüber Clue.
- Eintragen: Chips alle gleich grau. Gewählte Chips sind auf den Fotos nicht zu sehen. Prüfen, ob gewählt deutlich (gefüllt Koralle, weiße Schrift) und nicht nur getönt ist.
- Bezahlseite [B]: Das Rosetten-Symbol wirkt allgemein. Die Ringelblume wäre eigener. Die drei Links stehen mit großem Abstand übereinander. Eine Zeile „Wiederherstellen · Bedingungen · Datenschutz“ spart etwa 100 pt.
- Ich: Reine Einstellungsliste. Akzeptabel, aber die „Deine Werte“-Karte könnte die große leichte Zahl aus Verlauf aufnehmen (29 | 5) statt Fließtext.

## Je Bildschirm: Korrekturen

| Bildschirm | Korrektur |
|---|---|
| 1 Begrüßung [B] | Fließtexte regular, nur Anfang fett; Grund auf App-Grau #F4F8FB angleichen |
| 3 Heute | „heute“ am schwarzen Punkt beschriften (oder Legende unter dem Bogen); „Letzte Einträge“ ohne Leer-Zeile für heute |
| 4 Eintragen | „Erst etwas auswählen.“ entfernen oder unter das Datum setzen; gewählter Chip deutlich gefüllt |
| 5 Kalender | Legende „erwartet“ in zwei Zeichen trennen oder vereinheitlichen; Monatsname eine Stufe leichter |
| 6 Verlauf | Punkt oder Balken, nicht beides; optional Periodenstück im Balken |
| 7 Ich | Auswahl zusätzlich mit Häkchen oder Kontur; Kontrast Koralle auf Tönung messen |
| 8 Bezahlseite [B] | Links in eine Zeile; Rosette durch Ringelblume ersetzen |
| 9 Heute dunkel | keine; wie Heute (Punkt beschriften) |
| L-fr/it/nl/pt | keine; nl „volgende menstruatie“ ist das längste Bogen-Etikett, bei größerer Schrift prüfen |

## Die 3 wirkungsvollsten Maßnahmen (im Rahmen)

1. **Heute-Bogen vollständig lesbar machen:** „heute“ am Punkt beschriften und die Ringelblume klein in den Bogen setzen. Das ist das Markenzeichen und das erste Bild jedes Starts.
2. **Kalender-Zeichen eindeutig machen:** „möglicher Beginn“ (Punkte) und „erwartet“ (Strichelung) getrennt in der Legende. Das räumt den einzigen echten Lesefehler aus.
3. **[B]-Seiten leichter machen:** Auf der Begrüßung regular statt fett, auf der Bezahlseite die Links in eine Zeile und auf beiden Seiten derselbe Grauton wie in der App. Damit wirken die ersten Bildschirme so leicht wie der Rest.
