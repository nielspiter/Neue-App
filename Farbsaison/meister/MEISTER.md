# Farbsaison: Meisterentwurf (25.12.2026)
**Nur diese App kann:** eine Kleiderfarbe am Foto messen und den passenden Streifen aus dem eigenen festen Musterbuch direkt auf den Stoff legen.
**Leitidee „Der Streifen liegt auf dem Stoff“.** Zwölf Stoffstreifen hängen nebeneinander. Passt ein Teil, wird sein Streifen länger und liegt auf dem Foto.

Eine Bedeutung je Zeichen: Streifen = Farbe (in Einstieg, „Ich“ und Bezahlseite: ein Typ). Verlängerter Streifen auf dem Foto = passt. Lücke dazwischen = knapp daneben. Kreis im Foto = gemessene Stelle. Leerer Umriss = noch offenes Selfie. Tab-Strich = Streifenende. Farbe kommt nur aus Paletten, Bedienung bleibt schwarz auf weiß.

| Seite | Satz in drei Sekunden | laute Stelle |
|---|---|---|
| 01 Einstieg | Einer von zwölf Farbtypen ist deiner. | zwölf Streifen in vier Jahreszeiten |
| 02 Typ (täglich) | Das sind deine Farben, und diese Teile passen dazu. | Streifen, an denen Teile hängen |
| 03 Kleidung prüfen | Die Jeans passt, sieh selbst. | Taubenblau liegt auf dem Stoff |
| 04 Selfie-Ergebnis | Du bist Sanfter Sommer. | lange Streifen, großer Name |
| 05 Farben | Zu diesen Farben hast du schon etwas. | Streifen mit anliegenden Teilen |
| 06 Bezahlseite | Noch ein übereinstimmender Tag macht deinen Typ sicher. | drei Tage und ein offener |
| 07 Typ, größte Schrift | Typ, Stand, Farben, Knopf. | Farbnamen auf Bändern |
| 08 Typ dunkel | wie 02 | wie 02 |
| 09 Ich | Mein Typ bleibt, auch wenn ein Tag abweicht. | drei Tage |

Skizzen: `skizzen/tafel.png`. A (Fächer) ist hübscher als Zeichen, schneidet aber Namen an und kann keine Teile tragen. B (hängende Streifen) gewählt: alle Namen lesbar, die Länge sagt etwas, dieselbe Form trägt alle Seiten. Preis: Das App-Symbol zeigt noch den Fächer und sollte nachziehen.

**Maße:** Rand 22, zwölf Streifen über 393 pt (je 32,75), Zacken 6,5 pt breit und 4 tief. Hängend 298, verlängert 360. Prüfseite: Leiste 40 hoch, passender Streifen 72 breit und 300 lang. Knopf 56 hoch, Tab-Leiste 84. Schrift Bricolage Grotesque: 40 Titel, 54 Ergebnis, 17 Text, 15 Streifennamen und Nebentext, 13 Kleingedrucktes.
**Stoff:** Köpermuster `quelle/stoff.png` (160 pt Kachel, 960 px, neutral hell/dunkel) über der reinen Farbe.
**Reihenfolge:** nach Farbton, je Palette fest hinterlegt.
**Bewegung:** Beim Prüfen fällt der passende Streifen aus der Leiste auf den Stoff (0,45 s Feder, ein Tick beim Aufliegen). „Teil merken“: Foto verkleinert sich und hängt danach auf „Typ“ an diesem Streifen. Selfie-Ergebnis: Streifen rollen von links nach rechts herab, je 30 ms Abstand. Bei „Bewegung reduzieren“ nur Überblenden.

## Fehler aus note.md
- Durchgestrichene Farben ohne Beschriftung: Strich entfällt, jede Farbe trägt ihren Namen, darüber „Lieber nicht nah am Gesicht“ (05; `ColorFan.swift`, `AvoidStrips`). Auf 04 entfallen sie.
- „Bestätigt · Sicherheit mittel“: nur noch „An 2 Tagen bestätigt“; auf 04 steht, wodurch die Sicherheit hoch wird (`Models.swift`, `shortStatus`; `status` für Teilbild und Export im selben Zug prüfen).

## Bewusst weg
Fächer als Startbild, zweite Farbansicht auf „Typ“, Drehpunkt-Niete, Preisschilder als Stoffmuster, Vergleichsflächen unter dem Prüffoto.
Unterhalb der ersten Bildschirmhöhe bleiben: Selfie wiederholen, Tücher-Test, Erinnerung, Nachbartyp, Merkmale, Berichtigen, Foto behalten, Datenschutz und Hinweis „Stil-Methode, keine Messung“, Schmuck/Make-up/Haar, Abo verwalten, Daten löschen.

## Es fehlt ein Foto (Inhaber)
Für „Tücher“ und den Tücher-Test: ein Porträt mit Veröffentlichungsrecht für App und Store. Frontal, Augen offen, neutraler Blick, Tageslicht vom Fenster, kein Filter, kaum Make-up, weißes oder graues Oberteil, Hals und Schultern frei, ruhige hellgraue Wand, Gesicht etwa 45 % der Höhe, mindestens 2000 × 2600 px, zum Typ Sanfter Sommer passend (Aschbraun, graugrüne Augen). Bis dahin nicht gezeichnet. Plan für die Seite: Porträt groß, darunter das Tuch, darüber dieselbe Leiste; der gewählte Streifen wird länger und geht ins Tuch über.
Besser als jetzt wären außerdem zwei eigene Kleiderfotos in Salbei und Altrosa: Jeans und Bluse stammen aus demselben Bild.

## Noch schwach
- 05: Vier Meide-Farben sind naturgemäß greller als die Palette und ziehen den Blick nach unten.
- Bei Paletten mit fast gleichen Nachbarn (Dunkler Winter) müssen Streifen durch 0,5 pt helle Kante getrennt werden; in Dunkel braucht Schwarz dieselbe Kante. Nicht gezeichnet.
- Hängen mehr als drei Teile oder zwei an Nachbarstreifen, zeigt 02 nur das jeweils neueste mit Abstand von mindestens drei Streifen; der Rest steht auf 05.

## Nach Prüfung 1 geändert (verbindlich)
- 04: eigenes Selfie 120 × 150 neben dem Namen (im Bild gezeichneter Platzhalter „Beispiel“), Streifen 270 lang.
- 02/08: zwei Fotos je 168,5 × 118 in einer Reihe mit 22 Rand; ein einzelnes Teil nimmt die volle Breite.
- 05: Bänder 40 hoch und 188 breit, alle Fotos auf Kante 208, mindestens 8 Abstand, Urteil mit Bezug („knapp neben Schiefer“, „Ein Teil liegt nah an Schwarz.“).
- 03: Jeansbein statt Hüfte; „Licht ausgleichen“ statt „Ladenlicht“.
- Menü 88 hoch mit Symbolen, „Tücher“ heißt als Reiter „Anprobe“. „Noch offen“ ist ein graues Feld ohne Umriss. Alle Seitentitel auf einer Höhe.

## Runde „auf 8“ (verbindlich, ersetzt Widersprechendes oben)
- 01/02/04/08: zwölf Streifen in vier Bahnen zu je drei Lagen, Name waagrecht auf dem freien Ende, hintere Lage schaut links 6 pt bis oben hervor, Enden versetzt. Verlängerter Streifen hängt in seiner Bahn ganz hinten.
- 03: Streifen 96 breit, Name waagrecht am Ende. Ein kurzer Satz statt zwei; Lichthinweis steht vor dem Foto und beim Lichtausgleich.
- 04: ein ganzer Satz Begründung, kurzer Stand. Mit eigenem Selfie wie 04b; kein gezeichneter Kopf mehr.
- 05: „Ein Teil liegt nah an …“ entfällt, der Streifen auf dem Foto zeigt es.
- 10 Anprobe ohne Foto: das Tuch in der gewählten Farbe statt eines leeren Ovals.
