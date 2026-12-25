# Restitu: Meisterentwurf „Das Band“
Die Kehre bleibt Leitidee, wird aber ein echtes Band in leichter Aufsicht: Hinten läuft es weg (was war), rechts biegt es um, vorn kommt es als Pfeil auf Sie zu. Bilder `bilder/01…08` (08 Erfolg ist Zugabe), früher Stand der Frist `zustaende/z1`, Rechnung in `quelle/band.js`. Neu rechnen: `node quelle/shot.js`, Übersicht `bash quelle/tafel.sh`. Inter steht für SF Pro.

## Regeln für die ganze App
- Dunkelblau = geschehen oder vergangen. Hellblau = steht noch aus. Grün = ausgezahlt. Grau = geht an andere (Provision, Abopreis). Knöpfe und Tippbares sind blau, wie bisher. Ausnahme sind Beispiele (01, 06): dort ist das Band ganz blau, weil nichts wirklich ausgezahlt wurde.
- Der Pfeil zeigt immer nach links, zu Ihnen. Die Spitze ist der letzte Tag der Frist und hell, solange die Frist läuft.
- Beträge heißen „möglicher Anspruch“ oder „Sie fordern“, bis gezahlt wurde. Nirgends ein Versprechen.
- Kopfknöpfe rund, 44, Grund #F6F7F9. Kein Schatten außer unter der Bordkarte.

## Satz und große Stelle
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Flug zu spät? Geld selbst zurückfordern. | Band mit Beispiel 400,00 € |
| 02 | Lufthansa hat noch 4 Tage. | „4 Tage“, darunter das Band mit 4 hellen Teilen |
| 03 | Bordkarte scannen, dann sehen Sie, was möglich ist. | Bordkarte mit PDF417-Code (erfundene Daten) |
| 04 | 400,00 € sind möglich, noch nicht gefordert. | der Betrag |
| 05 | Grün ist da, hell fehlt noch. | 422,48 €, darunter je Akte ein Pfeil |
| 06 | 780,01 € statt 560,00 € behalten. | der blaue Pfeil |
| 07 | wie 02 | „4 Tage“ |
| 08 | Das Geld ist da. | grünes Band |

## Maße (pt, Rand 20)
**Band** (`BandShape`): hinterer Schenkel beginnt links außerhalb, Höhe hf bei yf; vorderer Höhe hn bei yn; Biegung um cx, halbe Breite R. Punkt bei Winkel φ (−90° hinten bis +90° vorn), t = (sin φ + 1)/2: x = cx + R·cos φ, oben = yf + (yn − yf)·t, Höhe = hf + (hn − hf)·t. Zwei Flächen: innen φ ≤ 0, außen φ ≥ 0; außen liegt darüber. Pfeilkopf und Schaft sind ein Umriss, also keine Naht.
| Seite | cx | R | yf/hf | yn/hn | Spitze Länge/Überstand |
|---|---|---|---|---|---|
| 01, 08 | 270 | 104 | 20/64 | 122/112 | 84/34 |
| 02 | 292 | 81 | 8/44 | 76/76 | 52/23 |
| 04 | 300 | 74 | 8/44 | 78/76 | 56/24 |
| 07 | 322 | 51 | 6/30 | 54/60 | 46/17 |
cx gilt für 393 Breite; sonst cx = Breite − 20 − R.

**Tage:** Länge ohne Spitze = Schenkel + 0,8·π·R + Schenkel, geteilt durch (Tage − 1). Offene Tage hell, dazwischen weiße Fugen 3 (am äußersten Rand der Biegung weglassen). Es bleiben genau so viele helle Teile wie Tage; die Spitze zählt als einer. Marke „Heute“: Strich 3, Überstand 10/16. Liegt sie vorn, steht das Wort weiß rechts daneben (Abstand 12); liegt sie hinten, mittig darüber (z1); in der Biegung entfällt es. Endet „Brief gesendet, …“ nicht vor der Marke, steht es über dem Band und „Heute“ entfällt.

**Schrift:** 01/08 Titel 36/42 semibold, Betrag im Band 66 light. 02: 22/28, „4 Tage“ 104/116 light, −0,045 em. 04: 84/92 light. 05: 68/78 light. 06: Titel 28/34, 42 im Pfeil. Seitentitel 30/36 semibold. Text 17/24, klein 15/21, Pflichtangaben 13/18.
**Knöpfe:** Hauptknopf 54, stille Knöpfe 50 (#EEF3FA), Abstand 10. 07: alle 66, Schrift 32, untereinander.
**05:** Zeilenabstand 120, Pfeil 44 hoch, Spitze 32, läuft rechts aus dem Bild. Helle Strecke = offene Zeit, mindestens die Spitze. Die ganze Zeile öffnet die Akte. Abgelehnt: Pfeil grau.
**06:** ein Maßstab, 353 pt = 800,00 €; abgetrennte Stücke maßstäblich (19,99 € und 240,00 €).

## Farben
| | Hell: Grund, Licht, Schatten | Dunkel: Grund |
|---|---|---|
| vorn, vergangen | 1D3C8F, 3D62BE, 142B69 | 8FA8F0 (Schrift 0B1430) |
| hinten, vergangen | 132C70, –, 0C1D4C | 34509F (Schrift weiß) |
| vorn, offen | 8799D3, A9B7E2, 6E82C2 (Schrift Ink) | 4A5A8C (Schrift F2F3F5) |
| hinten, offen | 5F73B5, –, 465A9C | 343B55 |
| ausgezahlt | 15803D, 2FA05A, 0E5F2C | 4ADE80 (Schrift 0B0B0F) |
| geht ab / Portal | D5DAE3 / 5A6272 | 30343D / 7C8494 |
Verlauf waagerecht über die Biegung, Stopps in `quelle/band.js` (`curve`). Die dunklen Werte sind ein Vorschlag und nicht gezeichnet: vor dem Bau ein Bild prüfen. Fugen in Grundfarbe, Marke „Heute“ hell.

## Bewegung
Das Band läuft einmal je Start in 0,6 s von hinten links um die Biegung bis zur Spitze, danach erscheint „Heute“. 08: 0,8 s, ab der Biegung grün, an der Spitze `Haptics.success`. 06: erst der blaue Pfeil, dann rückt beim grauen das Provisionsstück 3 pt ab. „Bewegung reduzieren“: nur einblenden.

## Änderungen im Code
| Datei | Änderung |
|---|---|
| `Lane.swift` | neu `BandShape` und `BandView`; ersetzen `ReturnLane` und `DeadlineLane` auf 01, 02, 04, 07, 08 und „Fristen leer“ (30 helle Teile). `YearArrow` und `MiniLane` entfallen unter Akten. `ReturnSymbol` bleibt Logo und Leistensymbol |
| `WelcomeView` | Band oben, Titel darunter; `q.welcome.title/sub` neu, dazu „Beispiel: möglicher Anspruch nach VO (EG) 261/2004“ und „Keine Rechtsberatung.“ |
| `DeadlinesView` | `LeadSentence` in drei Zeilen: wer, Tage groß, „für die Antwort. Sie fordern …“. „Geld ist da“ wird Hauptknopf, „Abgelehnt“ und „Etwas anderes“ ein Paar. „Sie sind dran“ davor (eine Zeile, weitere nach den Knöpfen). „Danach“ folgt beim Rollen. „Zurückgeholt“ entfällt, steht unter Akten. Tippen auf das Band öffnet die Akte |
| `CheckView`, Start | Bordkarte statt `ClaimRates`; diese Staffel zieht mit allen Ausnahmen in das Blatt „So wird gerechnet“ (`ExceptionsSheet`) |
| `CheckView`, Ergebnis | Betrag groß, Quelle direkt darunter, Band „Noch nicht gefordert“, Gründe kurz. „Neu prüfen“ wird der runde Knopf (Vorlesetext bleibt). Unsicher: „bis zu 400,00 €“ in 60 pt. Ein Vorbehalt muss ohne Rollen sichtbar sein. Sicherheitsstufe und Provisionshinweis beim Rollen. Zielort immer kurz („Mallorca“), sonst zweite Zeile unter dem Band |
| `FilesView` | je Akte Name, Betrag, Pfeil mit Stand; Offen vor Erledigt, ohne Zwischentitel. Jahreswahl bleibt an „2026 zurückgeholt“ |
| `PlusView` | Reihenfolge Titel, Beispiel, Nutzen, gratis, Preise, Knopf, Abbuchung, Links, Quelle. Darunter beim Rollen: Erinnerung vor Testende (`reminderText`), Verwaltung im Apple-Konto. Ohne Euro-Preis: 800,00 € ohne Abzug und `plus.bill.selfOpen` |
| `PaidDoneView` | grünes Band, Name im hinteren Schenkel (über 24 Zeichen: „Geld ist da“). Der Eingangstag steht in der Akte |

**Nicht gezeichnete Zustände:** Letzter Tag: „Lufthansa hat noch / heute / Zeit für die Antwort.“ 1 Tag: nur die Spitze hell. Frist um: „Lufthansa hat / nicht geantwortet“ (44 pt), Band ganz dunkelblau, Hauptknopf „Erinnerung schreiben“, „Geld ist da“ und „Abgelehnt“ als Paar, „Etwas anderes“ als Textlink. Früheste Frist ist eine Anmeldung: „Fernwärme HanseWerk / 13 Tage / bleiben für die Anmeldung.“, Knopf „Akte öffnen“. Bahn und Fernbus auf Prüfen: gleiche Karte als Fahrschein ohne Strichcode und Rahmen; Bahn „Ab 60 Minuten Verspätung sind 25 bis 50 % des Preises möglich.“, Fernbus behält seinen Satz; Hauptknopf „Angaben eintippen“. Lange Namen: Kopfzeile bis 80 % verkleinern, dann zwei Zeilen.

## Größte Schrift
07 zeigt alle drei Antworten ganz über der Leiste. „Sie sind dran“ folgt beim Rollen; Rollleiste beim Öffnen kurz einblenden. Kein Text im Band, die Frist steht darunter.

## Offene Punkte aus geraet4.md
1. **Brief: Hinweis bricht am Fuß ab.** Aus dem Rollbereich in den festen Fuß über den Knopf (`safeAreaInset`), ganz sichtbar; Linie darüber nur bei rollendem Inhalt. **Kontaktweg:** Die App hat keine geprüften Adressen, es bleibt „Per E-Mail oder Kontaktformular.“
2. **Prüfen: drei Beträge konkurrieren.** Nur noch „250 bis 600 € je Person“; Staffel, 400-€- und 300-€-Grenze im Blatt „So wird gerechnet“ (Bild 03).
3. **Eingabe: Rahmen weg.** Felder wie die Zeile „Ihre Angaben“ in 04 mit feiner Linie. Schritt 1 nutzt den Kartenkopf aus 03: Start und Ziel groß an den Enden des Pfeils, leer als „Von“ und „Endziel“, beide Hälften tippbar.
4. **„Weiter“ gesperrt fast unsichtbar.** Gesperrt: #EEF3FA mit Schrift #4B5260 statt Deckkraft 40 %; darüber steht, was fehlt. Ebenso in `PaidSheet` und `PlusView`.
5. **Akte: Satz und Maßstab.** Dasselbe Band wie 02 statt der Zeitleiste, damit gleicher Maßstab. Darunter die Zeile „Falls keine Antwort kommt: Erinnerung schreiben“.
6. **„Von“/„Endziel“ ohne Auswahlpfeil.** Jede Auswahl bekommt den kleinen Pfeil nach rechts.
7. **Bezahlseite Groß/Klein.** Die Zeilen unter den Pfeilen setzen den Betrag fort und beginnen klein, alle anderen groß.
