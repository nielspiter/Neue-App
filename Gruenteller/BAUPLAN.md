# Bauplan Grünteller, nach Wirkung sortiert
Grundlage: entwurf.html, bilder/, daten.md. Pfade unter Apps/Gruenteller/. Maße in pt bei 393 × 852, Seitenrand 20.

## 1. Neuer Baustein `WeekPlate` (Sources/Views/Components.swift, ersetzt NutrientFlower, PetalShape, NutrientLight)
- Eingabe je Nährstoff: Stufe (0, 1, 2), Quelle (Foto, selbst angegeben), dazu Plus-Felder, Umriss-Feld, Geisterfoto.
- Außenradius R, Essfläche 0,84 R, Innenrand 0,885 R. Feld 60°, erstes Feld mittig oben, Fuge 5 (klein 3,5), Ecken 9. Stufe 1: Radius 0,64 der Essfläche. Pfad: `wedge()` in quelle/lib.js.
- Plus: Kreis Radius 17 bei 0,6 der Essfläche. Tippfläche ist das ganze Feld, mindestens 44.
- Foto je Feld: quadratischer Mittelausschnitt. Beim Ergebnis liegt ein Foto über allen Feldern, schwache Bereiche mit 24 % Deckkraft.
- VoiceOver je Feld: „Jod, wenig erfasst. Doppeltippen für Vorschläge.“ Der Teller ist ein Container mit sechs Elementen.
## 2. Logik `PlateFill` (Sources/Nutrition.swift, mit Tests)
- Stufe aus `Coverage.light`. Quelle: der Eintrag mit dem größten Beitrag; ist er aus der Tabelle oder eine Ergänzung, dann grün. Liegt ein noch nicht gezeigtes Foto höchstens 20 % darunter, wird dieses genommen. Muster: `felder()` in quelle/daten.js.
- Unsicher geschätzte Teller weiter mit `week.uncertain` unter der Legende ausweisen.
## 3. Woche (Sources/Views/WeekView.swift), Bilder 02, 08, 07, 12
- Titel 34 halbfett bei y 84, Teller R 144 Mitte y 352, Namen 16 halbfett, Stufe 13 nur bei etwas oder wenig. Legende y 552, Vorschlag 582, B12 645, Knöpfe 702 (Höhe 54, Verhältnis 1,7 zu 1).
- Vorschlag: erstes nicht vorhandenes Lebensmittel aus GapFoods zur größten Lücke; steht es auf der Liste, heißt der Knopf „Liste öffnen“. Mehrere Ergänzungen: je eine Zeile.
- Darunter rollend: heutige Teller, Pflanzen-Vielfalt, Hinweistext. Ab Bedienungshilfen-Schrift: Teller R 94 ohne Namen, danach Liste der sechs mit Mini-Teller 54; „Ohne Foto“ folgt nach der Liste.
- Leer: Teller ohne Felder-Füllung, „Dein Teller ist noch leer.“ Alles gut: „Alle sechs Plätze sind voll.“
## 4. Ergebnis (Sources/Views/PlateResultView.swift), Bilder 04, 11
- Teller R 136 Mitte y 362, Titel y 112, Angaben ab y 556 (Zeilen 50), Knopf y 750 fest.
- B12 im Feld nur grün, wenn heute abgehakt oder über Pflanzendrink angegeben; sonst leer.
- Rollend darunter in dieser Reihenfolge: Tausch-Ideen, Besser aufnehmen, Menge, Zutaten entfernen, Zahlen als Spanne, Hinweis. Nichts davon entfällt.
- Ist etwas nicht sicher vegan, ersetzt der bestehende Warntext die Zeile „Sieht vegan aus“ und steht über dem Titel.
## 5. Bezahlseite, Bild 06 (Recipe.swift; Kern `PaywallView`)
- Neu im Kern: freier Kopfbereich je App statt Tabelle. Beispiel aus dem letzten eigenen Teller mit Tausch-Idee, sonst DemoPlate mit dem Wort „Beispiel“.
- Teller R 116 Mitte (134, 314), Linie 2 zum Text rechts. Preise und Datum aus StoreKit; Gratis-Tage nur zeigen, wenn StoreKit sie für dieses Abo liefert.
## 6. Verlauf (Sources/Views/JourneyView.swift), Bild 05
- Vier Teller R 76, Mitten x 103 und 290, y 236 und 436, Umriss 1,8 um das schwächste Feld. Überschrift nur, wenn derselbe Nährstoff in allen vier Wochen mit Daten „wenig“ ist; sonst „Diese Woche sind vier Plätze voll.“ Wochen ohne Daten: leerer Teller, „nichts erfasst“.
- Darunter Teller nach Tagen, Fahrplan mit Blutwerten, Abzeichen, Teilen.
## 7. Einkauf (Sources/Views/ShoppingView.swift), Bild 09
- Teller R 112 Mitte y 280, Zeilen 62 ab y 412, Mini-Teller 36 mit schwarzem Feld (`MiniPlate`). Quellenangabe der Tabelle bleibt am Ende.
## 8. Kamera, Bild 03 (Kern `Theme.CaptureFrame`, `CaptureView`)
- Neuer Fall `.plate`: Kreis Durchmesser 356 im Bild 393 × 524, sechs Kerben 18, außen 45 % Schwarz. Quadrat um den Kreis wird zum Tellerbild; ausgewertet wird weiter das ganze Foto.
## 9. Ich (Sources/Views/ProfileScreen.swift), Bild 10
- Teller R 134 Mitte y 338 mit Richtwerten, Zahl 24, Einheit 13. Tippen auf Protein oder Eisen öffnet den vorhandenen Regler. Quellen- und Vitamin-D-Text bleiben unter „Premium, Daten und Hinweise“.
## 10. Einstieg, Bild 01 (Recipe.swift; Kern `OnboardingFlow` braucht ein eigenes Kopfbild)
- Teller R 262 Mitte (196, 238), Titel y 536. Ziele-Seite (TargetsRevealView) nutzt den Teller aus Bild 10.
## 11. Farben (Recipe.swift)
- accent #74B72B, onAccent #14161B, Hauptknopf #14161B einfarbig, SF Pro statt runder Schrift, Leiste mit vier beschrifteten Reitern.

## Texte
| Schlüssel (neu) | de | en |
|---|---|---|
| week.title.gap | Für %@ ist noch Platz auf dem Teller. | There's still room for %@ on your plate. |
| week.title.gap.short | Für %@ ist noch Platz. | There's room for %@. |
| week.title.full | Alle sechs Plätze sind voll. | All six spots are full. |
| week.title.empty | Dein Teller ist noch leer. | Your plate is still empty. |
| week.span | Deine Woche, %@ bis %@ | Your week, %@ to %@ |
| legend.photo | vom Foto geschätzt | estimated from photo |
| legend.own | von dir angegeben | added by you |
| week.addToList | Auf die Liste | Add to list |
| supp.takenToday | %@ heute genommen | %@ taken today |
| action.photo | Fotografieren | Take photo |
| action.noPhoto | Ohne Foto | No photo |
| result.title.two | Viel %@ und %@. | Plenty of %@ and %@. |
| result.title.added | %@ ist jetzt dabei. | %@ is on board now. |
| scan.circle | Den ganzen Teller in den Kreis | Fit the whole plate in the circle |
| journey.title.same | %@ blieb vier Wochen fast leer. | %@ stayed almost empty for four weeks. |
| journey.title.count | Diese Woche sind %d Plätze voll. | %d spots are full this week. |
| journey.blood | Ob dir etwas fehlt, zeigen nur Blutwerte. | Only a blood test shows if you lack something. |
| shop.title | %d Dinge für die leeren Plätze. | %d things for the empty spots. |
| shop.alsoFor | Passt auch für %@ | Also good for %@ |
| shop.addThis | Dazu | Add |
| profile.title | Dein Teller für einen Tag. | Your plate for one day. |
| profile.sub | Richtwerte für dich, keine Messung | Reference values for you, not a measurement |
| q.welcome.sub | Sechs Nährstoffe, ein Teller aus deinen Fotos. Was leer bleibt, siehst du sofort. | Six nutrients, one plate made of your photos. You see right away what stays empty. |
| q.welcome.fine | Kein Konto. Schätzung aus Fotos, keine Diagnose. | No account. Estimates from photos, not a diagnosis. |
| paywall.headline | Was passt noch auf den Teller? | What else fits on your plate? |
| paywall.example | Dein Mittagessen, das letzte Gratis-Foto | Your lunch, your last free photo |
| paywall.sub | Teller-Fotos und Ideen ohne Limit. Deine Woche, die Liste und Eintragen ohne Foto bleiben gratis. | Unlimited plate photos and ideas. Your week, the list and adding without a photo stay free. |

Einzahl „Ein Ding für den leeren Platz.“ / „One thing for the empty spot.“ gesondert anlegen; `paywall.example` je Mahlzeit.
