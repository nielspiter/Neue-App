# Ketoblick: Meisterentwurf „Die Dose“
Bilder `bilder/01…08`, `tafel.png`; weitere Zustände `quelle/z1` Ich, `z2` leerer Tag, `z3` Tag darüber. Daten: `daten.md`. Neu rechnen: `node quelle/shot.js`. Inter steht für SF Pro.

## Leitidee
Nur diese App sagt vor dem Essen, ob eine Mahlzeit ins Kohlenhydrat-Budget passt, und tauscht genau die eine Zutat, damit sie passt. **Das Budget ist eine Brotdose, das Essen liegt als echtes Foto darin, seine Fläche ist sein Netto-Wert.** Zu viel ragt über den Rand, der Tausch lässt die Mahlzeit schrumpfen und hineinfallen. Leere ist die Antwort: Dort steht, was noch passt.
Verworfen (`skizzen/skizze.png`): großer Teller, von dem die Falafel genommen wird. Das Ergebnis war stark, die Hauptseite blieb austauschbar, und die App weiß nicht, wo auf dem Foto die Zutat liegt.

## Satz und laute Stelle
| Seite | In drei Sekunden | Laut |
|---|---|---|
| 01 Einstieg | Wenig Kohlenhydrate brauchen wenig Platz. | volle Dose |
| 02 Heute | Heute passen noch 23 g. | 23 in der Leere |
| 03 Passt nicht | Die Bowl ist größer als der Platz. | Foto der Bowl |
| 04 Passt | Mit Halloumi passt sie. | gefüllte Dose |
| 05 Verlauf | An einem von sieben Tagen war es zu viel. | Samstag ragt heraus |
| 06 Bezahlseite | Vorher wissen, ob es passt. | dieselbe Bowl, vorher und nachher |
| 07 größte Schrift | wie 02, rollt weiter | 23 |
| 08 dunkel | wie 02 | 23 |

## Zeichen
- Dose = ein Tag, Innenbreite = Budget. Foto = Mahlzeit, Fläche = Netto-Kohlenhydrate. Über dem Rand = über dem Budget.
- Fläche ohne Foto (flieder) = ohne Foto eingetragen. „≈“ oder Spanne = geschätzt, ohne Zeichen = genau.
- Ampel, Kästchen, Ring, Balken, Prozent und Energie-Balken **entfallen bewusst**. Die Stufen bleiben als Worte: „passt“, „knapp“, „passt nicht rein“ (`CarbLight` rechnet weiter).

## Farben (hell / dunkel)
**Akzent-Vorschlag Aubergine #5B2350**: im STILREGISTER nicht vergeben, kein Grün, Braun oder Rot. Weiß darauf 12:1. Dunkel #8C4A80. Schrift-Akzent #5B2350 / #D9A0CF.
Rand oben → unten #73346A→#5B2350 / #A35F97→#8C4A80. Innenwand #3E1537→#7E4075 / #43203C→#B477A8. Boden #F9F7FA / #1B191F. Ohne Foto #CFC4D0 / #3A333D. Grund #FFFFFF / #0E0D11, Fläche #F4F3F7 / #1D1B22, Schrift #17131A / #F5F3F7, leise #66616C / #A9A4B0, Linie #EBEAEF / #2A2730.

## Maße (pt)
Rand 20, Titel 34/39 Semibold, Hauptknopf 54, Kopfknopf 44. Dose 353 × 304, Rand 13, Ecke 46; Innenwand = halber Rand. Verschluss unten Mitte 24 % breit, zwei Scharniere oben je 13 %. Fach: 3 Abstand, Ecke 14, an der Dosenecke gleichlaufend (30). Zahl 128 Light. Verlauf: 222 × 52, Rand 6, ohne Verschluss, Zeile 60.
**Fachregel:** Reihenfolge nach Uhrzeit, von links. Die nächste Mahlzeit kommt unter die vorige, wenn das schmalste Fach dadurch weniger schmal wird, sonst daneben (`cols` in `quelle/lib.js`). Mindestbreite 10, damit 1 g sichtbar bleibt; die Leere wird entsprechend kleiner gezeichnet, die Zahl bleibt richtig. Ist die Leere schmaler als 110, steht klein „≈ 7 g frei“; unter 60 steht es unter der Dose.
**Über dem Budget:** Dose so weit verkleinern, dass alles in 353 passt, kleinste Dose 150; darüber läuft das Fach am Bildschirmrand hinaus.
**03:** Foto 353 × 252 und Dose im selben Maßstab (61 zu 30 g). Bei anderen Werten Höhe des Fotos anpassen, 120 bis 300; jenseits davon Dose verkleinern.

## Bewegung
03 → 04: Foto schrumpft in 0,45 s auf seine neue Fläche und fällt in die Lücke, einmal `Haptics.success`. Hinzufügen: der Verschluss drückt sich 2 pt ein. Soße und Portion verändern das Fach live. „Bewegung reduzieren“: überblenden.

## Lücken, die der Bau schließen muss
1. **EU- und US-Etikett:** `proxy/src/recipes/keto.ts` zieht Ballaststoffe immer ab. In der EU sind sie bei „Kohlenhydrate“ schon abgezogen, der Wert wird also zu niedrig und die Antwort zu günstig. Je Etikett-Art getrennt rechnen; dieselbe Erklärung in `ManualAddSheet`.
2. **Foto nach dem Tausch** zeigt weiter Falafel. Deshalb steht „mit Halloumi gerechnet“ darauf. Nie ein erfundenes Bild zeigen.
3. „Passt, auch am oberen Ende“ nur, wenn `lightHigh == .green`. Sonst „Passt wahrscheinlich“ und die Spanne darunter.
4. Bei Hinweis auf Essstörung, Schwangerschaft, Medikamente bleibt `PlanCautions` direkt unter der Dose. Keine Kalorien wie bisher.
5. Haftungssatz, Herkunft der Werte, Bestandteile, Name ändern und versteckte Kohlenhydrate stehen in 03 und 04 beim Weiterrollen. „Ich“ behält Wiederherstellen, Export, Datenschutz und Daten löschen darunter.
6. Preise 39,99 € und 7,99 € sind Vorschläge aus APP.md; im Bau kommen sie aus StoreKit.

## Fotos
Echte CC0-Fotos aus `qa/beispielfotos` (Bowl, Tofu, Hähnchen, Salat, Ei, Curry). **Gebraucht werden:** (a) Spiegeleier auf einem Teller von oben, ohne Toast, mindestens 1200 px; das jetzige ist ein Ausschnitt von einem Toast. (b) Kichererbsen-Curry von oben, 1200 px; das jetzige ist weich. (c) Hähnchen ohne Glasur von oben, neutrales Licht: Die glänzende Glasur im jetzigen Foto passt schlecht zu 4 g.

## Blindnote
`note.md`: nicht benotet, „älteste Gestaltung“. Behoben: Braun-Gold-Verlauf, Ampel-Kasten, Kartenstapel, drei Zahlenkacheln, angeschnittene Inhalte an der Leiste. Abgrenzung zu Kalorama: keine Kalorien, nur Netto-Kohlenhydrate und Tausch.

## Nach der Prüfung geändert (gilt, wo es oben anders steht)
- 03 zeigt die Bowl in der Dose, rechts darüber hinaus. Innenbreite = (353 − Rand) ÷ Tagessumme × Budget, mindestens 130.
- Nach dem Tausch ist das Foto entfärbt und abgedunkelt, darauf „Halloumi statt Falafel“. „Etwa 45 g weniger“ statt einer Spanne.
- Eiweiß und Fett in zwei Zeilen. Zahlen auf Fotos in normaler Strichstärke, Verlauf 55 bis 78 %.
- Verlauf: Rand 3, kein Schatten. Der laufende Tag zählt noch nicht („5 von 6 Tagen“). Etappen zählen Tage zusammen, nicht am Stück. Ohne Foto: erster Buchstabe im Fach.
- Größte Schrift: Datum, „23 g“ in der Dose, beide Knöpfe rollen mit.
- Huhn und Salat farbkorrigiert (`quelle/foto2.py`), Curry durch Nudeln mit Bolognese ersetzt (CC0). Preise wie im Code.

## Runde „auf 8“ (gilt, wo es oben anders steht)
- Getauschtes Gericht: helles Fach mit dem Namen der neuen Zutat statt abgedunkeltem Foto (Ergebnis, Heute, Verlauf, Bezahlseite).
- Budget-Frage = vier Dosen im selben Maßstab mit derselben Mahlzeit (z4). Stufen im Plan als kleine Dosen (z5). Laufende Etappe = Dose mit einem Fach je Tag (z6).
- Fünf Wochen als Kalender mit Wochentagen und Monaten (z7). Größte Schrift: z8, z9.
- Heute: Herkunft, Bedienhinweis und Ballaststoffe aus dem ersten Bild genommen.
