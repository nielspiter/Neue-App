# Funktionsvergleich: Spurenfrei (Allergie: Foto der Zutatenliste, Abgleich mit dem eigenen Profil)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.
Die App ist noch nicht gebaut. Statt „Wir heute“ steht deshalb „Im Soll“ (`docs/soll/Spurenfrei.md`).
Fig und Spoonful (USA) stehen in `Menuewahl.md`; Soosee stammt aus dem Marktbericht (Beleg R1).

## Das Wichtigste

1. **In Deutschland führen Barcode-Scanner:** Gluten Free Scanner (1.813 Bewertungen, 4,7 Sterne, aber geschriebene
   deutsche Bewertungen 1,1), ALLiCANEAT (433, geschrieben 4,4; deutscher Entwickler, Nachschlage-Liste für
   Unverträglichkeiten), Ampelo (42, geschrieben 4,9; deutsche GmbH, seit Mai 2026, Barcode mit Ampel).
2. **Der Barcode ist die Schwäche des ganzen Feldes:** „Produkt nicht gefunden“, „funktioniert in 25 % der Fälle“,
   und die Daten stammen meist aus einer offenen Sammlung (Open Food Facts), die niemand prüft. Unser Weg, die
   echte Zutatenliste zu fotografieren (Soll V1), umgeht das. Er ist aber nicht mehr neu: SafeBite (deutsch, seit
   Juni 2026), AllergySnap, Alergio und Intol lesen ebenfalls die Zutatenliste.
3. **SafeBite ist der Konkurrent, den man kennen muss:** „Milch versteckt sich hinter 131 Namen. SafeBite kennt
   jeden.“ Barcode, Zutatenliste oder Speisekarte; erkennt, wenn man aus Versehen die Vorderseite fotografiert.
   Bisher 2 Bewertungen in Deutschland, Wochenabo 5,99 €. Das ist fast unser Soll, nur mit dem Wort „passt“.
4. **Das gefährlichste Wort im Feld ist „sicher“.** „Allergie Lebensmittel Scanner“ urteilt wörtlich „Sicher,
   Riskant oder Gefährlich“. Fig wird genau dafür angegriffen (siehe `Menuewahl.md`). Unser Soll verbietet das Wort
   (F1) und sagt stattdessen, wie vollständig gelesen wurde. Das ist der wichtigste Unterschied und muss so bleiben.
5. **Gute fremde Ideen:** AllergySnap: Ein Foto-Versuch, der scheitert (unscharf, kein Netz), zählt nicht mehr.
   Is It GF: eigenes Ergebnis „als glutenfrei gekennzeichnet“ für Produkte mit Hafer oder Weizenstärke, „so
   entscheidest du selbst“. Gluten Free Scanner: sagt bei „nein“ den Grund. Eine Familie mit fünf Betroffenen
   beklagt dort, dass sie das Abo nicht teilen kann.
6. Das Soll deckt alle neun Muss-Funktionen ab.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GF | **Gluten Free Scanner** (Barcode) | 4,9 / 11.854 | 4,7 / 1.813 | 3,9 / 1,1 (15) | ja | Monat 2,99 €, Jahr 24,99 €; Werbung | 13.11.2026 |
| AC | **ALLiCANEAT** (deutsch, Nachschlagen) | 4,2 / 93 | 4,3 / 433 | 3,6 / 4,4 | ja | Monat 1,99 €, Jahr 14,99 €, einmalig 39,99 € | 19.10.2026 |
| AM | **Ampelo** (deutsch, Barcode) | nicht im US-Store | 4,7 / 42 | – / 4,9 (11) | ja | nicht auslesbar | 04.11.2026 |
| SB | **SafeBite** (Zutatenliste, Speisekarte) | 3,0 / 2 | 5,0 / 2 | keine | ja | Woche 5,99 €, Jahr 44,99 € | 21.11.2026 |
| IN | Intol (Zutatenliste per Kamera) | 4,5 / 2 | 3,8 / 68 | – / 1,8 (12) | ja | nicht auslesbar | 12.08.2023 |
| IG | Is It GF? | 4,6 / 57 | 4,7 / 17 | zu wenige | Store-Text deutsch | 3,99 €, Jahr 22,99 und 29,99 € | 17.11.2026 |
| AS | AllergySnap | 4,6 / 23 | nicht im DE-Store | 5,0 (nur 3) | nein | nicht auslesbar | 04.11.2026 |
| AL | Allergie Lebensmittel Scanner | 5,0 / 2 | 5,0 / 6 | keine | ja | nicht auslesbar | 11.10.2026 |
| BO | Bokha | 4,7 / 49 | 2,3 / 3 | zu wenige | Store-Text deutsch | nicht auslesbar | 18.10.2026 |
| AG | Alergio | 4,3 / 7 | keine | keine | Store-Text deutsch | nicht auslesbar | 25.01.2026 |
| AI | ALLERGEN INSIDE | 3,1 / 38 | keine | 2,7 (16) | ja | Kauf-App | 04.08.2021 |
| IA | Ingredient AI („scannt alles“) | 4,6 / 176 | keine | 3,3 (12) | nein | Monat 9,99 und 14,99 €, Jahr 34,99 und 59,99 € | 06.11.2026 |

## Funktionen

★ = Muss-Funktion.

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Im Soll | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Profil mit den eigenen Allergenen | alle (S); AI 1 (B: ganze Liste eingetippt, App fand nichts) | – | ja (P1): 14 EU-Allergene plus eigene Stoffe | übernehmen; **dazu aus ALLiCANEAT:** Unverträglichkeiten (Laktose, Fruktose, Histamin) als wählbare Gruppen |
| 2 ★ | Mehrere Profile, Familie | GF 1 (B: fünf Betroffene, Abo nicht teilbar) | – | ja (P2) | **Vorsprung;** Familienfreigabe einschalten |
| 3 ★ | Zutatenliste fotografieren und lesen | SB 3 (V: erkennt die falsche Seite in einer Sekunde, zeigt den Weg), AS 2, AG 2, IN 1 (B DE: Kamera schlecht) | SafeBite | ja (V1, P3): gelesenen Text zeigen, Treffer farbig, berichtigen | übernehmen; **dazu:** falsche Seite erkennen und sagen „bitte die Zutatenliste“ |
| 4 ★ | Decknamen erkennen | SB 3 (S: „131 Namen für Milch“) | SafeBite | ja (V3): geprüfte Tabelle mit Stand, mit Erklärung | übernehmen; die Zahl der Decknamen im Store-Text nennen, wenn sie belegt ist |
| 5 ★ | „Kann Spuren enthalten“ getrennt von „enthält“ | BO 2 (S: Allergene, Spuren, Zusatzstoffe), IG 3 (V: eigenes Ergebnis „als glutenfrei gekennzeichnet“) | Is It GF | ja (P4), im Profil einstellbar | übernehmen |
| 6 ★ | Grund zum Ergebnis | GF 3 (S: „sagt dir, warum“), SB 2 | Gluten Free Scanner | ja (P3): Treffer im Text | übernehmen |
| 7 ★ | Unvollständig gelesen heißt nie „gut“ | AS 3 (V: gescheiterter Scan zählt nicht); AL 1 (S: Urteil „Sicher“), IA 1 (B) | AllergySnap | ja (P5, F1, F2) | **Vorsprung;** Fehlversuch zählt nicht |
| 8 ★ | Abgleich auf dem Gerät, Profil bleibt privat | AL 2 (V: Allergene bleiben auf dem Gerät), AC 3 (S: ohne Tracking, ohne Konto) | ALLiCANEAT | ja (P6) | übernehmen |
| 9 ★ | Kein Wort „sicher“, Hinweis bei schwerer Allergie | AL 1, AS 1 (S: „Stay Safe“); IG 2 („so entscheidest du selbst“) | Is It GF | ja (V4, P8) | **Vorsprung, wichtigster Punkt** |
| 10 | Barcode scannen | GF 2, AM 3 (B DE: schnell, aktuelle Daten), BO 2, AL 2; GF 1, IG 1 (B: nicht gefunden) | Ampelo | nein, bewusst | weglassen; im Store-Text erklären, warum das Foto verlässlicher ist |
| 11 | Speisekarte, Fremdsprache, Karte zum Vorzeigen | SB 2 (S: Speisekarte), AI 2 (S: übersetzt, liest vor), AG 2 | – | ja (V2), Karte frei (F5) | **Vorsprung** durch die Karte zum Vorzeigen |
| 12 | Nachschlagen: Was vertrage ich? | AC 3 (B DE: von Ernährungsberatung empfohlen) | ALLiCANEAT | nein | später: kleine Liste je Unverträglichkeit, frei |
| 13 | Merkliste „passt für mich“ | AC 2 (V: Favoriten), AM 2 | – | ja (P7), mit Hinweis „Rezeptur kann sich ändern“ | übernehmen |
| 14 | Werbung | GF 1 (B: lange Werbung) | – | nein | nie; ALLiCANEAT hat sie gerade für alle entfernt |
| 15 | „Alles scannen“: Pestizide, Mikroplastik, Samenöle | IA 1 (B) | – | nein | weglassen |

**Bewusst nicht bauen:** Barcode-Datenbank, das Wort „sicher“, Urteil aus dem Foto eines fertigen Gerichts,
Werbung, Angst-Themen ohne Beleg.

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Unser Plan |
| --- | --- | --- |
| Produkt nicht gefunden | GF, IG (B) | Foto der Zutatenliste geht immer |
| Lange Werbung nach jedem Scan | GF (B) | keine Werbung |
| Abo nicht für die Familie | GF (B) | mehrere Profile, Familienfreigabe |
| Kamera liest schlecht | IN (B DE) | gelesenen Text zeigen, berichtigen |
| Konto-Zwang, Bezahlen vor dem Start | AI (B) | kein Konto, Gratis-Prüfungen |
| Für die eigene Unverträglichkeit nutzlos | IN (B DE: Histamin) | eigene Stoffe frei eintragbar |
| Fehlversuch kostet einen Scan | (bei AS behoben) | zählt nie |

## Lücken im Soll gegen den Bestand

**N5 heute: 0 von 9, weil noch nichts gebaut ist; im Soll abgedeckt: 9 von 9.** Ins Soll aufnehmen:

1. Falsche Packungsseite erkennen und zur Zutatenliste führen (3).
2. Unverträglichkeiten als fertige Gruppen im Profil (1).
3. Familienfreigabe (2).
4. Fehlversuch zählt nie (7).
5. Satz im Store-Text, warum Foto statt Barcode.

## Zusatznutzen, den keine der zwölf Apps zeigt

1. **Nie „sicher“:** Die App sagt, was sie gelesen hat und wie vollständig.
2. **Mehrere Profile**, dasselbe Foto je Person geprüft.
3. **Gelesener Text sichtbar und berichtigbar**, Treffer farbig.
4. **Karte zum Vorzeigen im Restaurant, frei.**
5. **Abgleich auf dem Gerät** aus geprüfter Tabelle mit Stand.
