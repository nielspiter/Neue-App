# Prüfung der englischen Texte der neuen Oberfläche (Paket DA-0015)

- App: GainPlate
- Datum: 6.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/project-thread-rszyxa
- Geprüft: alle Schlüssel mit den Vorsilben ns.* (67), np45.* (14), help3.* (56) sowie die Ränder (np11.*, pd1.*). Zusätzlich die ganze Datei auf deutsche Reste durchsucht (Umlaute, deutsche Funktionswörter): keine deutschen Reste in Texten gefunden (nur deutsche Kommentarzeilen, die niemand sieht).
- Maßstab: knappes, natürliches App-Englisch. Formatzeichen (%@, %d, %%) unverändert. Keine stärkeren Gesundheitsaussagen als im Deutschen.

## Direkt behoben (eindeutiger Fehler)

| Schlüssel | alt | neu | Grund |
| --- | --- | --- | --- |
| help3.subscription.body | … Premium and codes. before you buy, the line below … | … Premium and codes. Before you buy, the line below … | Satzanfang klein geschrieben (Fehler stammt aus dem Deutschen: dort steht ebenfalls „vor dem Kauf“ klein; DE nicht angefasst, Auftrag nur EN) |

## Stil-Vorschläge (nicht geändert)

| Schlüssel | EN heute | Vorschlag | Grund |
| --- | --- | --- | --- |
| ns.water.add.a11y | Log %d millilitres of water | Log %d milliliters of water | Schreibung gemischt: „Fiber“ (ns.micro.fiber) ist amerikanisch, „millilitres“ britisch |
| help3.logging.body, ideas.profile.footer, lib7.*, bk9.footer, own4.eig.favorites.d | favourites | favorites | wie oben; in der ganzen Datei gemischt (auch recognised/analysed, labelled, mince, holiday, tick, Help centre in plan3.*). Einheitlich US-Englisch wäre ein eigener Auftrag |
| help3.expenditure.body | clearly labelled | clearly labeled | US-Schreibung |
| help3.question.body | cannot be seen on the photo at all | cannot be seen in the photo at all | „in the photo“ ist üblicher |
| help3.map.body | “Photo” in the middle snaps your plate. | “Photo” in the middle captures your plate. | „snaps“ wirkt flapsig neben dem übrigen Text |
| ns.micro.note | Photo estimates don't include these. | Photo estimates don’t include these. | gerade statt typografischer Apostroph; andere Texte nutzen ’ (auch „Something's off?“ in result.wide) |
| ns.pending.failed | Estimate didn’t work | Couldn’t estimate this | natürlicher als Satzbau mit „didn’t work“ |
| ns.search.describe | Describe with words | Describe it in words | holprig |
| ns.goals.balance | The numbers always add up: change calories or protein and carbs adjust. … | The numbers always add up: change calories and protein and carbs adjust. … | „or … and“ liest sich zuerst wie eine Wahl; Bedeutung bleibt gleich |

Ohne Beanstandung: np45.* (Week, Log, Photo, Barcode, Search, Workout, Weight und die Zeilen „Snap a meal“, „Scan a package“ usw.), ns.range.*, ns.search.* (übrige), ns.pending.* (übrige), ns.today.add, ns.plan.editLater, ns.goal.*, ns.kcal.*, ns.week.average, help3.* (übrige).
