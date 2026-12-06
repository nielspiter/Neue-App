# Habgut: englische Texte, Prüfung 2026-12-05 (Paket HG-0001)

Geprüft: 372 englische Texte (370 in `en.lproj/Localizable.strings`, 2 in `en.lproj/InfoPlist.strings`). Alle Schlüssel sind in DE und EN vorhanden, es fehlt keine Übersetzung. Die Texte sind insgesamt verständlich und im Ton ruhig; 37 Zeilen haben Verbesserungsbedarf.
Wichtigster Fund: `profile.lock.unavailable` enthält in DE und EN einen Satz zur Jahres-Erinnerung, der nicht zur Sperre gehört. Sonst: Prozentangabe „%@ %%“ mit deutschem Leerzeichen, fehlende Mehrzahl („1 results“), „Ding/Stück“-Wörter uneinheitlich (piece/item/entry).
Nur Vorschläge, am Code ist nichts geändert. Rechtschreibung im Bestand ist britisch (jewellery, recognisable); Vorschläge bleiben dabei.

| Schlüssel | DE | EN heute | Vorschlag | Grund |
|---|---|---|---|---|
| profile.lock.unavailable | Für die Sperre muss … Code eingerichtet sein. Die jährliche Erinnerung fragt … | To use the lock, set a passcode on your iPhone. The yearly reminder asks once a year: anything new? | To use the lock, set a passcode on your iPhone. | Zweiter Satz gehört nicht hierher (auch DE ändern) |
| check.coverage | … bis zu %@ %% der Summe | … amounts to up to %@ %% of the sum. | Your list so far comes to up to %@%% of the sum insured. | Englisch ohne Leerzeichen vor %; „amounts to up to“ holprig |
| check.valuables.share | bis zu %@ %% deiner Versicherungssumme | That is up to %@ %% of your sum insured. | That is up to %@%% of your sum insured. | wie oben |
| search.count | %@ Treffer | %@ results | %@ result(s) oder Mehrzahlregel nutzen | „1 results“ ist falsch |
| scan.tip.1 | Aus der Ecke fotografieren … | Shoot from a corner so most of the room is in the picture. | Stand in a corner so as much of the room as possible is in the frame. | Germanismus, „shoot“ unklar |
| scan.tip.3 | Bitte ohne Personen … | Please no people and no letters or documents in the picture. | Please keep people, letters and documents out of the frame. | kein ganzer Satz |
| scan.describe | Optional: z. B. … | Optional: e.g. “Sofa from 2021, TV is 65 inches” | Optional, e.g. “Sofa from 2021, 65-inch TV” | Doppelung „: e.g.“ |
| scan.step.2 | Gleiche Dinge zusammenfassen | Grouping identical things | Grouping identical items | „things“ zu locker, Begriff „items“ |
| result.nobrand | Marke nicht erkennbar | Brand not recognisable | Brand not identified | Das Foto ist nicht „nicht erkennbar“, die App erkennt sie nicht |
| result.valuable.hint | … zählt nur ein Beleg oder Gutachten | … only a receipt or appraisal counts; … | … only a receipt or appraisal counts as proof; … | „counts“ ohne Objekt |
| result.honest | Neuwerte sind Schätzungen … | … count as evidence. The list is never complete: … | … serve as evidence. Your list will never be complete: … | „count as evidence“ wörtlich; Futur klarer |
| home.honest | Als Beleg zählen … | Estimates are not proof. Photos, invoices and purchase dates count as evidence. | Estimates are not proof. Photos, invoices and purchase dates serve as evidence. | wie oben, gleiche Formel überall (5 Stellen) |
| result.save | %1$@ Einträge in %2$@ übernehmen | Add %1$@ items to %2$@ | Add %1$@ entries to %2$@ | „Einträge“ = entries sonst überall |
| home.rooms.count | %1$@ von %2$@ erfasst | %1$@ of %2$@ done | %1$@ of %2$@ captured | „erfasst“ = captured, sonst uneinheitlich |
| next.backup.d | … wenn das iPhone mit verbrennt … | The list is useless if your iPhone burns too. Put the backup … | Your list is lost if your iPhone is destroyed too. Put the backup file in iCloud Drive, for example, or send it to yourself. | „burns“ zu bildhaft, Ton |
| next.check.d | … direkt neben der Summe aus deinem Vertrag | Then your list sits right next to the sum from your policy. | Then your list appears right next to the sum insured in your policy. | „sits“, „sum from“ wörtlich |
| room.checked | geprüft am %@ | checked %@ | checked on %@ | Präposition fehlt |
| roomdetail.scan.first | Raum fotografieren | Photograph room | Photograph this room | Artikel fehlt |
| roomdetail.manual.free | Von Hand eintragen und Fotos ablegen ist … | Adding by hand and adding photos is always free and unlimited. Fill in details later. | Adding items by hand or just filing photos is always free and unlimited. You can fill in details later. | Grammatik (Mehrzahl „are“), Satzbau |
| missing.price | Kaufpreis | price | purchase price | in DE Kaufpreis, überall sonst „purchase“ |
| edit.price | Kaufpreis je Stück | Price per piece | Price per item | „piece“ klingt nach Germanismus |
| edit.own | Neuwert heute je Stück | Today's value per piece | Today's replacement value per item | „Neuwert“ fehlt, Begriff uneinheitlich |
| edit.counts | Zählt mit | Counts as | Value based on | unklar, was „Counts as“ meint (zeigt Herkunft des Werts) |
| edit.value.footer | Versichert ist meist … | Insurance usually covers today's replacement value, not the old price. … so does a receipt with price. | Policies usually cover today's replacement value, not the original price. … and so does a receipt with a price. | „Insurance covers“ ungenau, Artikel |
| edit.warranty.reminder | … vor dem Ende | … %@ days before it ends if you allow notifications. | … %@ days before it expires if you allow notifications. | „expires“ ist Standard |
| claim.open | Schadensfall: Liste erstellen | Claim: create list | Create claim list | Doppelpunkt-Stil, Knopf kürzer |
| claim.date | Tag des Schadens | Date of damage | Date of loss | Versicherungsbegriff im Englischen |
| claim.steps | Bei Einbruch zuerst … | After a burglary call the police first, then your insurer. | After a burglary, call the police first, then your insurer. | Komma fehlt |
| export.restored | … auf den Stand der Sicherung gebracht | … %2$@ updated to the backup. | … %2$@ updated from the backup. | „to“ falsch, Richtung |
| export.footer | … vollständig einlesen | … opens completely on any other iPhone with Habgut. | … can be fully restored on any other iPhone with Habgut. | „opens completely“ wörtlich |
| export.auto | Schützt nicht bei Verlust … | Does not help if the iPhone is lost. | Does not protect you if the iPhone is lost. | Ton |
| col.newvalue.low | Neuwert von (EUR) | Replacement value from (EUR) | Replacement value, low (EUR) | „from/to“ aus „von/bis“, Spaltenkopf |
| col.newvalue.high | Neuwert bis (EUR) | Replacement value to (EUR) | Replacement value, high (EUR) | wie oben |
| series.nocamera | Nutze „Nur Fotos ablegen“. | Use “Just add photos”. | Use “Just add photos, sort later”. | Verweis stimmt nicht mit Knopf `roomdetail.quick` (auch DE prüfen) |
| totals.purchaseonly | nur Kaufpreis bekannt | only price paid known | only purchase price known | „price paid“ uneinheitlich zu „purchase“ |
| open.unsure | %@ unsicher geschätzt | %@ estimated with low certainty | %@ with an uncertain estimate | holprig |
| qty.about.short | etwa %@ Stück, antippen zum Prüfen | about %@ pieces, tap to check | about %@ items, tap to check | „pieces“ → „items“ (auch totals.count, pdf.total, claim.summary prüfen) |
