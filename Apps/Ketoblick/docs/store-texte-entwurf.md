# Ketoblick: Store-Texte, Entwurf (DE, EN)

Stand 28.12.2026. **Entwurf, nicht eingereicht.** Übersetzungen FR, ES, IT, PT, NL, PL: `store-texte-sprachen.md`.
„Ketoblick“ ist ein Arbeitsname (Marke nicht geprüft). Zeichen mit python3 gezählt (`len()`).

Leitplanken: kein Heil- oder Abnehmversprechen, nichts zu Ketose oder Blutwerten, kein „genau“, keine Preise (stehen in App Store Connect),
keine fremden Markennamen. Gesundheitssätze vor dem Einreichen fachlich gegenlesen lassen.

Belege im Code: Budgetstufen `KetoPlan.Style`; Antworten `KetoResultView.title`; offene Frage `KetoCheck.openPoint`; Etikett-Regel `LabelValues`;
unlesbar `KetoAnalysis.isUnreadable`; Tausch-Filter `AvoidFilter`; Schwangerschaft `KetoPlan.limit`; ab 18 `Recipe.config.minimumAge`;
Gratis-Auswertungen `Recipe.config.freeScans` (3); was verschickt wird `Tests/DataSheetTests.swift`.

## Deutsch (DE)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Ketoblick | 9 |
| Untertitel | 30 | Passt es in dein Tagesbudget? | 29 |
| Werbetext | 170 | Foto vor dem Essen: Ketoblick schätzt die Netto-Kohlenhydrate und zeigt, ob sie noch in dein Tagesbudget passen. Mit einer Tausch-Idee, wenn es zu viel ist. | 156 |
| Stichwörter | 100 | Kohlenhydrate,Netto,Low Carb,Ketogen,Foto,Tagebuch,Etikett,Maltit,Tracker,KI,Ernährung,Mahlzeit | 95 |

### Beschreibung (DE, 2230 Zeichen, Grenze 4000)

```text
Passt das noch in deinen Tag? Fotografiere dein Essen, bevor du isst. Ketoblick schätzt die Netto-Kohlenhydrate und legt die Mahlzeit in deine Dose. Die Dose fasst so viel, wie du dir für einen Tag vorgenommen hast.

SO FUNKTIONIERT ES
- Du wählst dein Tagesbudget: 20, 30, 50 oder 100 g Netto-Kohlenhydrate. Du kannst es jederzeit ändern.
- Du machst ein Foto, oder du beschreibst das Essen in einem Satz.
- Du siehst eine Spanne statt einer erfundenen genauen Zahl und liest „Das passt rein“, „Passt wahrscheinlich“, „Knapp zu viel“ oder „Das passt nicht rein“.
- Ist etwas offen, zum Beispiel die Soße oder die Menge, steht dort „Noch unklar“ mit der einen Frage, die es klärt.
- Ist es zu viel, zeigt Ketoblick einen Schritt, mit dem es passt, zum Beispiel einen Tausch.

ETIKETTEN
- In Europa sind Ballaststoffe schon abgezogen, in den USA und Kanada nicht. Ketoblick rechnet je nach Etikett.
- Erythrit wird ganz abgezogen. Andere mehrwertige Alkohole wie Maltit zählen zur Hälfte. Den Rechenweg siehst du.
- Ist ein Etikett nicht lesbar, sagt die App das und rät keine Zahl.

DEIN VERLAUF
- Sieben kleine Dosen für deine Woche, fünf Wochen im Kalender, ein Tagebuch und der Export als Tabelle.
- Selbst eintragen geht immer, auch mit Werten je 100 g.

EHRLICH GESAGT
- Alle Werte vom Foto sind Schätzungen. Versteckte Soßen und Zucker kann ein Foto nicht sicher zeigen.
- Tausch-Ideen prüft die App gegen das, was du nicht isst. Bei Allergien verlass dich nie darauf, lies die Packung.
- Ketoblick ist keine medizinische Beratung und verspricht keine Wirkung. Mit Medikamenten gegen Diabetes oder Bluthochdruck, mit SGLT2-Hemmern oder bei einer Nierenkrankheit sprich vor Keto mit deiner Praxis.
- In Schwangerschaft und Stillzeit, mit SGLT2-Hemmern und mit Insulin setzt die App keine Grenze, sie ist dann nur ein Tagebuch.
- Für Erwachsene ab 18 Jahren.

DATENSCHUTZ
Kein Konto, keine Werbung, kein Tracking. Tagebuch und Gesundheitsangaben bleiben auf deinem iPhone. Zur Auswertung gehen Foto oder Satz mit wenigen Angaben über unseren Vermittler an einen KI-Dienst; wir speichern nichts davon.

Kostenlos: 3 Auswertungen. Selbst eintragen, Dose und Verlauf bleiben frei. Danach Abo für unbegrenzte Auswertungen; Preis und Laufzeit siehst du vor dem Kauf.
```

### Datenschutz-Absatz (DE)

Was das Gerät bei einer Auswertung verlässt: das verkleinerte Foto ohne Ort und Kameradaten oder dein Satz, deine Beschreibung oder Korrektur, Keto-Stil, Rest des Tagesbudgets, was du nicht isst, Sprache, Land und eine zufällige Geräte-Kennung. Nie übertragen: Gewicht, Größe, Alter, Geschlecht, Angaben zu Medikamenten, Nieren, Schwangerschaft und Essstörung, Tagebuch. Der Vermittler speichert nichts; der KI-Dienst kann Anfragen kurz vorhalten.

## English (EN)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Ketoblick | 9 |
| Untertitel | 30 | Does this meal fit your day? | 28 |
| Werbetext | 170 | Take a photo before you eat: Ketoblick estimates the net carbs and shows whether they still fit your daily budget. With a swap idea when it is too much. | 152 |
| Stichwörter | 100 | net carbs,low carb,ketogenic,photo,diary,label,maltitol,tracker,AI,nutrition,meal,macros,counter | 96 |

### Beschreibung (EN, 2136 Zeichen, Grenze 4000)

```text
Does this still fit your day? Take a photo of your food before you eat. Ketoblick estimates the net carbs and puts the meal into your box. The box holds as much as you have planned for one day.

HOW IT WORKS
- You choose your daily budget: 20, 30, 50 or 100 g of net carbs. You can change it at any time.
- You take a photo, or you describe the food in one sentence.
- You see a range instead of a made-up exact number, and read “This fits”, “Probably fits”, “Slightly too much” or “This doesn’t fit”.
- If something is open, such as the sauce or the amount, you read “Not clear yet” with the one question that settles it.
- If it is too much, Ketoblick shows one step that makes it fit, for example a swap.

LABELS
- In Europe, fiber is already left out of the carbs on the label; in the US and Canada it is not. Ketoblick calculates according to the label.
- Erythritol is subtracted in full. Other sugar alcohols such as maltitol count half. You can see the calculation.
- If a label cannot be read, the app says so and does not guess a number.

YOUR HISTORY
- Seven small boxes for your week, five weeks in a calendar, a diary and an export as a table.
- You can always enter food yourself, also with values per 100 g.

TO BE HONEST
- All values from a photo are estimates. A photo cannot reliably show hidden sauces and sugar.
- The app checks swap ideas against what you don't eat. With allergies, never rely on this; read the package.
- Ketoblick is not medical advice and promises no effect. If you take medication for diabetes or high blood pressure, take SGLT2 inhibitors or have kidney disease, talk to your doctor before keto.
- During pregnancy and breastfeeding, with SGLT2 inhibitors and with insulin the app sets no limit; it is then only a diary.
- For adults aged 18 and over.

PRIVACY
No account, no ads, no tracking. Your diary and health answers stay on your iPhone. For an analysis, the photo or sentence and a few details go through our relay to an AI service; we store none of it.

Free: 3 analyses. Entering food yourself, the box and the history stay free. After that, a subscription for unlimited analyses; you see price and duration before you buy.
```

### Datenschutz-Absatz (EN)

What leaves the device for an analysis: the reduced photo without location or camera data or your sentence, your description or correction, keto style, the rest of your daily budget, what you don’t eat, language, country and a random device ID. Never sent: weight, height, age, sex, answers about medication, kidneys, pregnancy and eating disorders, diary. The relay stores nothing; the AI service may keep requests briefly.
