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

# Nachtrag: Prüfung der englischen Texte der Stufe-2-Pakete GP-0020 bis GP-0032 (Paket DA-0025)

- App: GainPlate
- Datum: 6.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/project-thread-rszyxa (Stand nach den Zusammenführungen von GP-0020 bis GP-0032)
- Geprüft: 54 Schlüssel, gefunden über die Änderungen der Pakete an `en.lproj/Localizable.strings`: s2.days.* (2, GP-0021), z2.range.* und z2.origin.range (3, GP-0022), z2.origin.* (4, GP-0023), ns.help.undoBar.extra, ns.undo.* (3, GP-0024), s2.np45.*, s2.ns.* (31, GP-0025), gp26.* (6, GP-0026), gp7.preview und gp7.preview.empty (2, GP-0027), gp26.dataCard.body (GP-0028), paywall.free und help3.subscription.body (2, GP-0029) sowie pay5.b.weekly, pay5.weekly.own, pay5.weekly.more (Wochen-Abgleich, vom Test in GP-0029 abgesichert).
- Ohne neue Texte: GP-0020 (Wochenleiste) bringt keine neuen Schlüssel, die Tageskürzel kommen vom System (`shortWeekdaySymbols`); GP-0030 bis GP-0032 ändern keine Sprachdateien.
- Formatzeichen: bei allen 54 Schlüsseln mit DE verglichen (%@, %d, %1$@, %2$@, %%): kein Unterschied.
- Maßstab: knappes, natürliches App-Englisch; keine stärkeren Gesundheitsaussagen als im Deutschen.

## Direkt behoben (eindeutiger Fehler)

| Schlüssel | alt | neu | Grund |
| --- | --- | --- | --- |
| s2.ns.help.ownFoods.extra | … a weigh-in or an own food: “Undo” appears briefly. | … a weigh-in or one of your own foods: “Undo” appears briefly. | „an own food“ ist kein richtiges Englisch; jetzt gleich formuliert wie in ns.help.undoBar.extra |

## Stil-Vorschläge (nicht geändert)

| Schlüssel | EN heute | Vorschlag | Grund |
| --- | --- | --- | --- |
| s2.np45.choice.saved, s2.ns.search.tab.saved, s2.ns.search.saved, s2.ns.search.save, s2.ns.detail.save, s2.ns.search.unsave, s2.ns.detail.unsave, s2.ns.saved.removed, s2.np45.choice.saved.d | Pick from kept / Kept / Keep / Remove from kept / Removed from “Kept” | Pick from saved / Saved / Save / Remove from saved / Removed from “Saved” | „Kept“ als Hauptwort klingt ungewohnt; „Saved“ ist das übliche App-Wort. Wortwahl (Merken/Gemerkt) ist Entscheidung D200, daher nur Vorschlag; wichtig ist, dass alle Stellen gleich bleiben |
| ns.help.undoBar.extra, s2.ns.help.ownFoods.extra, s2.ns.help3.diary.body | You keep an entry … (keep/kept) | You save an entry … | gleiche Begründung wie oben |
| ns.help.undoBar.extra | When you remove it in search, delete a meal, …, or change the amount of a meal, a bar with “Undo” appears … | A bar with “Undo” appears at the bottom for 8 seconds when you remove an entry in search, delete a meal, …, or change a meal’s amount. | langer Nebensatz, liest sich zuerst wie eine Aufzählung; Bedeutung gleich |
| s2.ns.help3.map.body | “Photo” snaps your plate | “Photo” captures your plate | wie schon in DA-0015 vermerkt: „snaps“ wirkt flapsig |
| s2.np45.choice.photo.d | Snap your plate or meal | Photograph your plate or meal | gleiche Begründung; auch s2.ns.help3.map.body und dieser Text sollten dasselbe Wort nutzen |
| s2.np45.choice.training.d | Log activity | Log exercise | „activity“ ist breiter als im Deutschen („Bewegung“); beides verständlich |
| s2.ns.help3.map.body | the plus button logs food (take a photo, scan a barcode, search, pick from kept) | the plus button logs food (take a photo, scan a barcode, search, pick something saved) | die Klammer mit „pick from kept“ liest sich holprig |
| s2.ns.search.emptyIdle | Your kept and recently eaten foods appear here. Search above to get started. | Foods you saved or ate recently appear here. Search above to get started. | „kept and recently eaten foods“ ist schwer zu lesen |
| z2.origin.estimated | Estimated | Estimate | als Etikett neben „Package“ und „Own values“ eher als Hauptwort; „Estimated“ ist aber ebenfalls verständlich (DE: „geschätzt“, klein) |
| z2.range.line | Usually between %1$@ and %2$@ kcal | Usually %1$@ to %2$@ kcal | kürzer; Bedeutung gleich. „Usually between“ bleibt aber richtig |
| weekly.* gegenüber weekly.count.*, g29.*, all1.* | „weekly check“ und „check-in“ gemischt | ein Wort wählen (z. B. „weekly check“) | gleicher Begriff (DE: „Wochen-Abgleich“) heißt im Englischen an mehreren Stellen anders; betrifft auch paywall.free und pay5.* |
| pay5.b.weekly | Weekly check that adjusts your goal to the scale | Weekly check that suggests a new goal based on your scale | seit GP-0029 ist der Vorschlag Premium und der Nutzer entscheidet; „adjusts“ klingt nach automatischer Änderung (DE sagt ebenfalls „anpasst“, daher nur Hinweis) |
| paywall.free | The weekly check still shows you how the scale and your plan fit together | … shows how your scale and plan fit together | etwas kürzer |

## Befunde zu den durch die X-Prüfung festgelegten Texten (nicht geändert)

| Schlüssel | Befund |
| --- | --- |
| gp7.preview | Korrekt, Formatzeichen (%@) wie DE, Bedeutung wie DE. Nur Stil: „Diary table contains: %@.“ ist sachlich, aber steif; „The full table can also include …“ statt „complete“ wäre kürzer. Kein Fehler. |
| gp7.preview.empty | Korrekt. Nur Stil: „No meals or weight logged yet.“ klingt natürlicher als „No meals and no weight logged yet.“ |
| gp26.dataCard.body | Bedeutung gleich wie DE, Formatzeichen: keine. Zwei Stellen sind schwer zu lesen: „rounded open day values (kcal and protein)“ (verständlicher: „rounded remaining values for the day (kcal and protein)“) und „if you choose that and have agreed“ (es fehlt, wozu: „and have given your consent“). Außerdem „the barcode scan“ → „the barcode scanner“. Kein Fehler im Sinn von falscher Bedeutung, daher unverändert. |

## Ergebnis

- Geprüft: 54 Schlüssel.
- Direkt behoben: 1.
- Nur Stil-Vorschläge: 13 Zeilen in der Tabelle (die Zeile zu „kept/saved“ umfasst mehrere Schlüssel).
- Befunde zu X-Texten: 3 (nur gemeldet).
- Nur englische Datei geändert, `de.lproj` unberührt.
