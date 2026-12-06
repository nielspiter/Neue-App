# Prüfung der englischen Texte, neue Oberfläche (Auftrag A-2026-12-05-7)

- Datum: 5.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/project-thread-rszyxa, Commit 03aa0dfb (Arbeitskopie lag lokal auf claude/zugang2-gainplate-en, gleicher Commit)
- Geprüfte Schlüssel: 89 (alle „np…“ in de.lproj und en.lproj, je 89 Zeilen)
- Maßstab: Cal AI, also knapp, freundlich, amerikanisches Englisch, Satzanfang groß sonst klein. Platzhalter unverändert.
- Länge: Kein Knopftext ist zu lang. Der längste Knopf, „Manage or cancel subscription“, ist eine Listenzeile und darf umbrechen. Die Längen wurden aus den Texten beurteilt, nicht im Code nachgesehen.

| Schlüssel | DE | EN heute | Vorschlag EN | Grund |
| --- | --- | --- | --- | --- |
| np11.unknown.body | Lies die Werte vom Etikett ab oder leg das Lebensmittel von Hand an. Danach erkennt GainPlate den Code sofort. | Read the values from the label or enter the food by hand. After that GainPlate recognizes the code right away. | Copy the values from the label or add the food yourself. GainPlate will know this code next time. | holprig |
| np11.offline.body | Ohne Netz kann das Produkt nicht nachgeschlagen werden. Versuch es gleich noch einmal oder leg es von Hand an. | Without a connection the product cannot be looked up. Try again in a moment or enter it by hand. | Can't look this up without a connection. Try again in a moment or enter it manually. | Tonlage (Passiv, steif) |
| np11.source.package | Nährwerte laut Packung, Quelle Open Food Facts. Auf die gewählte Menge umgerechnet. | Nutrition values from the package, source Open Food Facts. Converted to the amount you chose. | Nutrition facts from the package, via Open Food Facts. Scaled to the amount you chose. | holprig |
| np12.weight.chart.empty | Mit zwei Wiegungen siehst du hier deine Kurve. | With two weigh-ins your curve shows up here. | Log two weigh-ins to see your trend here. | holprig |
| np12.week.sub | Gegessen pro Tag, gestrichelt dein Tagesziel. | Eaten per day, dashed line is your daily target. | What you ate each day. The dashed line is your daily goal. | holprig |
| np12.week.calm | Die Tage, an denen du etwas eingetragen hast. | The days on which you logged something. | Days you logged something. | Tonlage (zu förmlich) |
| np13.row.data.d | Deine Daten als Tabelle sichern oder auf ein anderes Gerät mitnehmen. | Save your data as a table or take it to another device. | Export your data as a spreadsheet or move it to a new device. | holprig |
| np13.sub.footer | Kündigen geht jederzeit mit einem Fingertipp in den Einstellungen von Apple. | You can cancel any time with one tap in your Apple settings. | You can cancel anytime in your Apple settings. | Fehler (US: „anytime“), zu lang |
| np11.unknown.title | Diesen Code kennen wir noch nicht | We do not know this code yet | We don't know this code yet | Tonlage (Kurzform) |
| np11.invalid | Das ist keine gültige Strichcode-Nummer. | That is not a valid barcode number. | That's not a valid barcode. | Tonlage (Kurzform) |
| np11.hand | Von Hand anlegen | Enter by hand | Enter manually | holprig (US: „manually“) |
| np11.add | Eintragen | Add | Log | Tonlage (sonst überall „Log“, siehe np45.sheet.title) |
| np11.scan.hint | Halte die Kamera auf den Strichcode der Packung. Gesendet wird nur die Nummer an Open Food Facts. | Point the camera at the barcode on the package. Only the number is sent to Open Food Facts. | Point your camera at the barcode. Only the number is sent to Open Food Facts. | zu lang für den Hinweis im Kamerabild |
| np11.source.own | Deine eigenen Werte, auf die gewählte Menge umgerechnet. | Your own values, converted to the amount you chose. | Your own values, scaled to the amount you chose. | holprig |
| np12.streak.none | Trag heute etwas ein, dann beginnt deine Serie. | Log something today and your streak begins. | Log something today to start your streak. | Tonlage (knapper) |
| np12.weight.none | Noch kein Gewicht eingetragen. | No weight entered yet. | No weight logged yet. | holprig (einheitlich mit „log“) |
| np13.row.reminders.d | Wann die App dich ans Essen und Wiegen erinnert. | When the app reminds you to eat and to weigh in. | When to remind you to log meals and weigh in. | holprig |
| np14.training.kcal | Richtwert: etwa %d kcal | Rough estimate: about %d kcal | Estimate: about %d kcal | holprig (doppelt gemoppelt) |
| np13.delete.message | Alle Einträge, dein Plan und deine Einstellungen werden von diesem Gerät entfernt. Das lässt sich nicht rückgängig machen. | All entries, your plan and your settings are removed from this device. This cannot be undone. | All entries, your plan and your settings will be removed from this device. This can't be undone. | Tonlage (Zukunft, Kurzform) |
| np13.row.angaben.d | Dein Name und die Angaben zu dir. | Your name and the details about you. | Your name and info about you. | Tonlage (knapper) |

Ohne Befund: 70 Schlüssel
