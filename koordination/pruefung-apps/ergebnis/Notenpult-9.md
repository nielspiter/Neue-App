# Notenpult (NotaVolta) – Ergebnis Runde 9
Zweig `claude/instrument-leitbild`, Programmstand **62ba6d1bd** (Start d4ab13880), Fotosatz als eigener Commit darüber: **1d5e7ce4c**. Kern nicht geändert.
**Läufe (1 Runde):** CI 52135190809 grün, **207 Tests, 0 Fehler** (vorher 200). Fotos 52135385724 grün, ein Mac, 170 von 170 Bildern (neu: 23c „Metronom aus“). Prüf-Zweig `claude/pruef-notenpult9` (18f6bf437) weicht nur in vier Bau- und Fotodateien ab. „Kern-Tests“ übersprungen (Kern unverändert). Übersetzungen in 8 Sprachen vollständig.
**AUFLAGE (unverändert):** KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen, vorher etwa 20 echte Blätter.
**Die Nachprüfung der Funktion hat an diesem Stand vier neue Punkte gefunden (N1 mittel, N2–N4 klein). Sie sind hier nicht enthalten und kommen in Runde 10.**

## Gebaut
| Punkt | Umsetzung | Beleg |
|---|---|---|
| E1 Üben | „Start“ breit, „Aufnehmen“ rund daneben, „Ohne Metronom“ als Schalter neben dem Tempo, mehr Luft um die Noten. Treppe steht vor und nach dem Urteil gleich. Bei großer Schrift bleiben die Textknöpfe | Bilder 15, 18, 23c, p35, p22; Schalter ohne eigenen Test |
| E2 Notenzeilen | Alle Reihen gleich groß, linksbündig, Rand 16 statt 12; Taktzahl rückt über den Zeilenanfang | 15, 25b, p02; `testRowsShareTheirLeftEdge`, `testBracketsKeepTheirPlace`. Fehler bei dreistelligen Taktzahlen: N1 |
| E3 Stück | Fester Hauptknopf „Takte 9–16 üben“, bei fertigem Stück „Ganz durchspielen“; die Hinweiszeile ist weg | 50, 51, p26, p43 |
| E4 nicht erkannte Noten | Satz links, „Takte markieren“ rechts in einer Zeile; die Fläche endet in einer weißen Lücke, sonst blendet sie aus | 31d, p22c, p36b; `testRollNeverCutsALineInHalf` |
| E5 Alles löschen | Eigenes Blatt: was geht, was bleibt, roter Knopf und „Abbrechen“ | 64; bei großer Schrift und kleinem iPhone kein Bild |
| E6 Stück ohne Noten | Der Weg zum Foto steht im Stück an der Stelle der Noten | 49, p10, p25 |
| E7 Einstieg | „Weiter“ oder „Überspringen“ auf allen Seiten unten | 02, p20, p32; „Überspringen“ ohne Bild |
| K1 Verbinden kürzt | Das Ende gilt nur, wenn es geändert wurde | `testOverlappingSectionsKeepTheirBars`, jetzt auf dem Weg der App |
| K2 Ausschnitt geht verloren | Der einzige Ausschnitt gilt weiter | `testJoiningKeepsTheOnlyArea` |
| K3 falscher Vergleich | Aufnahmen merken sich ihre Takte | `testOnlyTheSameBarsAreCompared`, `testOlderTakesLearnTheirBars` |
| K4 Foto bleibt liegen | Es geht mit der fehlenden Seite | `testNothingStaysBehindOfAMissingPage` |
| p21 | Trennlinie über dem festen Knopf ergänzt; Bild sonst gleich, der Wert zu „Auftritt“ ist weiter erst nach dem Rollen zu sehen | im Bild nicht sichtbar geändert |
| 23b | Kein Fehler: Die Noten sind durch die Breite begrenzt, darunter bleibt beim stillen Spielen Platz | nicht geändert |

**Bewusst anders als vorgeschlagen:** „Foto der Noten hinzufügen“ statt „fotografieren“, weil dort die Fotos des iPhones aufgehen und nicht die Kamera. „Weiter“ steht unten, aber ein Tipp auf das Instrument führt wie bisher gleich weiter.
**Scheitern die Tests ohne die Änderung?** Nicht am alten Stand gelaufen (kein Swift hier). Für K1, K2 und K4 folgt es aus dem alten Quelltext; die übrigen neuen Tests nutzen Neues und lassen sich dort nicht bauen.

## Fotos
Alle geänderten Bilder groß angesehen (81 weichen mehr als 0,1 % vom Satz aus Runde 8 ab). Ein Satz aus einem Stand.
**Selbst aufgefallen, für Runde 10:**
- F1 Der Schalter ist missverständlich: Das Pendel im Zeichen sieht auch bei „an“ wie ein Durchstreichen aus (15 gegen 23c).
- F2 Größte Schrift, Stückeliste: „Foto der Noten hinzufügen“ klebt am Balken darunter (p25).
- F3 Bild 63 „Profil unten“ zeigt das Profil oben; das Rollen vor dem Foto griff nicht. Bild 64 mit demselben Rollen stimmt. Ursache nicht untersucht, am Profil selbst wurde nur das Löschblatt geändert.

**Nur am iPhone prüfbar:** Ton, Mikrofon, Bluetooth, VoiceOver am Schalter, Rollen mit weichem Rand, Wegwischen des Löschblatts, echte Notenfotos.
