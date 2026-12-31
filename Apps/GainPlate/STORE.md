> **App-Name: Kalorama** (seit 28.12.2026 überall eingesetzt; vorher stand hier ein Platzhalter). GainPlate ist nur der Ordnername.

# Kalorama (Arbeitsname GainPlate): Store-Angaben (Entwurf, Stand 3.12.2026, Ziele, Preise und Name angeglichen 28.12.2026, Satz für Satz mit dem Code verglichen 31.12.2026)

Alles, was App Store Connect beim Einreichen abfragt, fertig zum Einfügen. Die App ist seit 3.12.2026 ein Kalorienzähler
mit Foto-KI für drei Ziele: **aufbauen**, **halten** und **Körperumbau**. Abnehmen ist aus und nicht wählbar.

**Entscheidung des Inhabers 4.12.2026:** Start ohne Rechtsprüfung und ohne „Abnehmen“ als Werbewort. Abnehmen ist in der
App ausgeschaltet (`LoseRules.released = false`, nicht wählbar); Store-Texte, Bildschirmfotos, Bezahlseite und Werbung
versprechen kein Abnehmen und machen keine Gesundheitsaussagen. Darum:

- **Standard-Eintrag** (Abschnitte „Deutsch“ und „English“): beschreibt Aufbauen und Halten. Gilt für den Start.
- **Variante Abnehmen** (eigener Abschnitt unten): zum Start NICHT verwenden. Nur, falls der Inhaber später anders entscheidet.

Regeln für diesen Text:
- keine Erfolgs-Versprechen: kein „X kg weniger“, kein „garantiert“, kein „am schnellsten“, keine Vorher-nachher-Bilder, keine Bestwerte
- keine erfundenen Nutzerzahlen, Bewertungen oder Auszeichnungen
- keine Gesundheits- oder Heilversprechen; Zielgruppe ausdrücklich Erwachsene, mit Hinweis auf ärztlichen Rat
- Schätzungen aus Foto oder Text stehen als eine Zahl mit „ca.“ (Entscheidung des Inhabers 2.12.2026, siehe `APP.md`), die der Nutzer berichtigen kann; nie als genau, präzise oder exakt (Test `testAppStoreTextsMakeNoAccuracyPromise` in `Tests/EstimateHonestyTests.swift` prüft alles von „Deutsch“ bis „Datenschutz-Angaben“, also auch die Variante Abnehmen)
- Bezahlmodell nur so, wie es in `APP.md` (Abschnitt Abos) und `Sources/PremiumRules.swift` steht
- Datenschutz nur mit dem Satz aus A 9 (Tagebuch auf dem iPhone geführt; Fotos und Beschreibungen nur zur Auswertung gesendet, wenn gewählt und zugestimmt)
- keine fremden Marken in den Stichwörtern (Richtlinie 2.3.7)
- nur Funktionen, die es im Code gibt (am 3.12.2026 in `Sources` nachgesehen). Nicht erwähnt, obwohl gebaut: die Apple-Watch-App (wird noch nicht mit der iPhone-App ausgeliefert, siehe `project.yml`), „Kurz definieren“ (begrenzte Zeit unter dem Erhalt, siehe offene Punkte), Tiefensensor (Test-Schalter).

Apples Grenzen: Name 30, Untertitel 30, Werbetext 170, Stichwörter 100 Bytes (ä, ö, ü, ß zählen doppelt),
Beschreibung 4000 Zeichen. Die Zahlen in Klammern sind nachgezählt (Zeichen; bei Stichwörtern Bytes).

## Deutsch

**Name (höchstens 30):** Kalorama

**Untertitel (26):** Kalorienzähler mit Foto-KI

**Werbetext (147):** Essen fotografieren, eine Circa-Zahl sehen und mit einem Tipp berichtigen. Für alle, die Muskeln aufbauen, zunehmen oder ihr Gewicht halten wollen.

**Beschreibung (3475):**

Fotografiere dein Essen, und Kalorama schätzt Kalorien und Nährwerte. Du siehst sofort, was heute noch fehlt. Kalorama ist ein Kalorienzähler für Erwachsene, die Muskeln aufbauen, zunehmen oder ihr Gewicht halten wollen. Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt.

DEIN ZIEL
• Aufbauen: ein Tagesziel mit kleinem Überschuss aus wenigen Fragen, mit der Formel dahinter. Trainingstage bekommen auf Wunsch einen Zuschlag obendrauf. Nach einer Foto-Schätzung zeigt dir „Teller aufwerten“ zwei passende Zugaben mit festen Werten, etwa einen Löffel Olivenöl zur Pasta.
• Halten: ein Tagesziel bei deinem geschätzten Verbrauch, ohne Überschuss. Das Ziel lässt sich jederzeit wechseln oder sperren.
• Körperumbau: ein Tagesziel wie beim Halten, Eiweiß und Maße stehen vorne. Keine Zusage, dass sich dein Körper verändert.

ESSEN EINTRAGEN
• Foto: Kalorama schätzt Kalorien, Eiweiß, Kohlenhydrate und Fett und zeigt eine klare Zahl, zum Beispiel „ca. 650 kcal“, ohne Rückfrage. Das ist geschätzt, nicht gewogen, und kann um etwa ein Viertel bis ein Drittel abweichen. Lebensmittel und Gramm passt du mit einem Tipp an.
• Nicht aufgegessen? Fotografiere den Rest, Kalorama rechnet den Anteil aus.
• Ohne Foto: Strichcode scannen, Lebensmittel suchen, Nährwert-Etikett lesen, eine eigene Zahl eintragen oder eigene Gerichte aus Zutaten anlegen.
• Beschreiben statt fotografieren, auch per Sprache. Speisekarte oder Rezept fotografieren und nur übernehmen, was du bestätigst.
• „Zuletzt“ und „Gemerkt“: Wiederholtes mit einem Tipp eintragen.

PLANEN UND DRANBLEIBEN
• Wochen-Abgleich: Passt dein Tagesziel noch zu deiner Waage? Ein Vorschlag, du entscheidest.
• Wochenplan mit einfachen Gerichten, auch pflanzlich oder ohne Gluten (keine Allergie-Garantie), und Einkaufsliste.
• Gewicht mit Trend, Körpermaße, Körperfett und Fortschrittsfotos.
• Widgets, Erinnerungen ans Essen und Wiegen, Serie ohne Strafe.
• Zahlenarme Ansicht: Heute und Fortschritt ohne Kalorien und Gramm.
• Apple Health, jede Art einzeln und nur, wenn du sie einschaltest: liest Gewicht, Körperfett, Schritte, Trainings und Ernährung aus anderen Apps; schreibt Tagessummen der Nährwerte und deine Wiegungen.
• Export als Tabelle oder PDF-Bericht, verschlüsselte Sicherung.

GRATIS UND PREMIUM
• Für immer gratis: Tagebuch, Eintragen von Hand, Suche, Strichcode, Etikett, eigene Gerichte, Gewicht, Verlauf, Ziele, Erinnerungen, Widgets, Export und Sicherung.
• Premium: Schätzen per Foto oder Text (auch Speisekarte und Rezept), Wochenplan, neues Tagesziel im Wochen-Abgleich und tiefe Auswertungen. 7 Tage gratis testen, danach Monats- oder Jahresabo, jederzeit kündbar. Faire Tagesgrenze: im Test 5, im Abo 8 Schätzungen am Tag.
• Nach Test- oder Abo-Ende bleibt alles Eingetragene lesbar.

GUT ZU WISSEN
• Kein Konto. Dein Tagebuch wird auf deinem iPhone geführt. Fotos und Beschreibungen deines Essens werden nur zur Auswertung gesendet, wenn du das wählst und zugestimmt hast, von uns nicht gespeichert und nicht zum Training verwendet. Der KI-Dienst kann Anfragen kurz vorhalten. Gewicht, Körpermaße, Fortschrittsfotos und Werte aus Apple Health werden nie zur Auswertung gesendet.
• Werte aus Foto oder Beschreibung sind immer eine Schätzung mit „ca.“. Packung, Etikett und eigene Zahlen rechnet Kalorama aus den angegebenen Nährwerten.
• Nur für Erwachsene. Kalorama ersetzt keine ärztliche Beratung. Bei Untergewicht, einer Essstörung oder einer Erkrankung bitte mit Ärztin oder Arzt planen.

**Stichwörter (96 Bytes):** kalorien,eiweiß,makros,zunehmen,muskelaufbau,gewicht halten,ernährung,tagebuch,strichcode,bulk

## English

**Name (max. 30):** Kalorama

**Subtitle (29):** Calorie counter with photo AI

**Promotional text (142):** Snap your food, see an approximate number and correct it with one tap. For anyone who wants to build muscle, gain weight or keep their weight.

**Description (3278):**

Snap your food and Kalorama estimates calories and nutrition. You see at once what is left for today. Kalorama is a calorie counter for adults who want to build muscle, gain weight or keep their weight steady. No account: your diary is kept on your iPhone.

YOUR GOAL
• Build up: a daily goal with a small surplus from a few questions, with the formula behind it. Training days can get an extra on top. After a photo estimate, "Upgrade this plate" shows two fitting add-ons with fixed values, such as a spoon of olive oil on your pasta.
• Maintain: a daily goal at your estimated energy use, without a surplus. Switch or lock your goal at any time.
• Body recomposition: a daily goal like maintaining, with protein and measurements up front. No promise that your body changes.

LOG YOUR FOOD
• Photo: Kalorama estimates calories, protein, carbs and fat and shows one clear number, for example "approx. 650 kcal", without asking back. It is estimated, not weighed, and can be off by about a quarter to a third. Adjust foods and grams with one tap.
• Didn't finish? Photograph the leftovers and Kalorama works out how much you ate.
• No photo needed: scan a barcode, search foods, read a nutrition label, enter your own number or build your own dishes from ingredients.
• Describe instead of snapping, also by voice. Snap a menu or a recipe and keep only what you confirm.
• Log repeats with one tap from "Recent" and "Saved".

PLAN AND STAY ON TRACK
• Weekly check: does your daily goal still fit your scale? One suggestion, you decide.
• A week of simple dishes, also plant-based or without gluten (no allergy guarantee), with a shopping list.
• Weight with trend, body measurements, body fat and progress photos.
• Widgets, reminders for meals and weighing, a streak without penalties.
• Fewer numbers: Today and Progress without calories and grams.
• Apple Health, each type on its own and only if you switch it on: reads weight, body fat, steps, workouts and nutrition from other apps; writes daily nutrition totals and your weigh-ins.
• Export as a table or PDF report, encrypted backup.

FREE AND PREMIUM
• Free forever: diary, logging by hand, search, barcode, label, own dishes, weight, history, goals, reminders, widgets, export and backup.
• Premium: estimates by photo or text (also menus and recipes), the week plan, a new daily goal from the weekly check and in-depth analyses. Try it free for 7 days, then a monthly or yearly subscription, cancel any time. Fair daily limit: 5 estimates a day in the trial, 8 with the subscription.
• After the trial or subscription ends, everything you logged stays readable.

GOOD TO KNOW
• No account. Your diary is kept on your iPhone. Photos and descriptions of your food are only sent for analysis if you choose that and have agreed. We do not store them or use them for training. The AI service may keep requests for a short time. Weight, measurements, progress photos and Apple Health values are never sent for analysis.
• Values from a photo or a description are always an estimate marked "approx.". Packages, labels and your own numbers are calculated from the stated nutrition values.
• Adults only. Kalorama is not medical advice. If you are underweight, have an eating disorder or an illness, please plan with a doctor.

**Keywords (92 bytes):** calories,protein,macros,gain weight,muscle,maintain weight,nutrition,food diary,barcode,bulk

## Variante Abnehmen: zum Start nicht verwenden (Entscheidung 4.12.2026)

**GESPERRT – NICHT EINREICHEN: Abnehmen wird zum Start nicht beworben. Nur nach ausdrücklichem Ja des Inhabers zur Werbung (nicht nur zur Funktion) verwenden.**

**Zum Start nicht verwenden:** Abnehmen ist in der App aus (`LoseRules.released = false`). Nur falls der Inhaber es später
freigibt und bewerben will, ersetzen diese Bausteine die passenden Stellen im Standard-Eintrag.
Name und Untertitel bleiben gleich. Die Bildschirmfotos wechseln auf den Satz „Abnehmen“ (siehe unten).
Die Zahlen in den Texten stammen aus `LoseRules` und den Texten `all1.lose.limits` und `all1.q.goal.lose.sub`; ändert
sich dort etwas, muss es hier mit.

### Variante DE

**Werbetext (145, ersetzt den Standard):** Essen fotografieren, eine Circa-Zahl sehen und mit einem Tipp berichtigen. Zum Aufbauen, Halten oder langsamen Abnehmen, mit festen Untergrenzen.

**Satz „Kalorama ist ein Kalorienzähler …“ im ersten Absatz (ersetzt den Standard):** Kalorama ist ein Kalorienzähler für Erwachsene, die Muskeln aufbauen, zunehmen, ihr Gewicht halten oder langsam abnehmen wollen.

**Zusätzlicher Punkt unter DEIN ZIEL (nach „Halten“ einfügen):**
• Abnehmen: langsam und mit Untergrenze. Das Tempo im Plan ist begrenzt (höchstens etwa 0,5 kg pro Woche, unter BMI 22 höchstens 0,25 kg); das ist eine Grenze, keine Zusage. Das Kalorienziel bleibt über deiner Untergrenze (mindestens 1.200 kcal, Männer 1.500 kcal), das Zielgewicht über BMI 18,5. Nicht unter BMI 20, ab 65, in Schwangerschaft, Stillzeit oder bei einigen Erkrankungen; dann bietet Kalorama Halten an. Am Ziel endet es von selbst. Kein Lob fürs Wenig-Essen.

**Zusätzlicher Satz unter GUT ZU WISSEN (an den letzten Punkt anhängen):** Das gilt auch fürs Abnehmen.

**Stichwörter (94 Bytes, ersetzen den Standard):** kalorien,eiweiß,makros,abnehmen,zunehmen,muskelaufbau,gewicht halten,ernährung,tagebuch,bulk

Länge der ganzen Beschreibung mit diesen Bausteinen: 3995 Zeichen (Grenze 4000).

### Variante EN

**Promotional text (140, replaces the default):** Snap your food, see an approximate number and correct it with one tap. To build up, maintain or lose weight slowly, with fixed lower limits.

**Sentence "Kalorama is a calorie counter …" in the first paragraph (replaces the default):** Kalorama is a calorie counter for adults who want to build muscle, gain weight, keep their weight steady or lose weight slowly.

**Extra point under YOUR GOAL (insert after "Maintain"):**
• Lose weight: slowly and with a lower limit. The pace in your plan is capped (at most about 0.5 kg a week, below BMI 22 at most 0.25 kg); this is a limit, not a promise. Your calorie goal stays above your lower limit (at least 1,200 kcal, men 1,500 kcal), your target weight above BMI 18.5. Not below BMI 20, from age 65, in pregnancy, while breastfeeding or with some illnesses; Kalorama then offers to maintain. It ends on its own at your target. No praise for eating little.

**Extra sentence under GOOD TO KNOW (add to the last point):** This also applies to losing weight.

**Keywords (99 bytes, replace the default):** calories,protein,macros,lose weight,gain weight,muscle,maintain weight,nutrition,food diary,barcode

Length of the whole description with these parts: 3813 characters (limit 4000).

## Datenschutz-Angaben in App Store Connect („App-Datenschutz“)

Abgeglichen mit `APP.md` (Datenblatt), `Resources/PrivacyInfo.xcprivacy` und dem Abfang-Test `Tests/DataSheetTests.swift`.
Apple zählt Daten als „erfasst“, wenn sie das Gerät verlassen und länger als für die Anfrage nötig vorgehalten werden
können. Weil der KI-Dienst Anfragen kurz vorhalten kann, geben wir Foto und Text vorsichtshalber an. Gilt für alle drei Ziele gleich.

| Datentyp in App Store Connect | Angeben? | Zweck | Mit der Person verknüpft | Tracking |
| --- | --- | --- | --- | --- |
| Benutzerinhalte → Fotos oder Videos | ja (Essensfoto, Speisekarte, Packung, Rezept zur Auswertung) | App-Funktionalität | nein | nein |
| Benutzerinhalte → Andere Benutzerinhalte | ja (Beschreibung statt Foto, Anmerkung zum Foto, Link zu einem Gericht) | App-Funktionalität | nein | nein |
| Suchverlauf | ja (Suchbegriff oder Strichcode-Nummer, geht direkt an Open Food Facts) | App-Funktionalität | nein | nein |
| Gesundheit und Fitness | **nein**: Apple Health liest und schreibt nur auf dem iPhone; Gewicht, Körpermaße, Körperfett, Zyklus-Tage und Fortschrittsfotos verlassen das iPhone nie | – | – | – |
| Kennungen → Geräte-ID | ja (zufällige Kennung nur für die Begrenzung auf 30 Anfragen pro Minute, wird nicht gespeichert; wie in `PrivacyInfo.xcprivacy`) | App-Funktionalität | nein | nein |
| Käufe | nein: Abos laufen ganz über Apple, wir sehen keine Kaufdaten | – | – | – |
| Alles andere (Kontakt, Standort, Nutzungsdaten, Diagnose) | nein | – | – | – |

Datenschutz-URL: die veröffentlichte Fassung von `docs/gainplate/privacy.html` (Name und Anschrift trägt der Inhaber ein).
Apple-Health-Absatz am 17.12.2026 nachgezogen (liest/schreibt nur Eingeschaltetes, wie InfoPlist.strings und `APP.md`).

## Altersfreigabe: Prüfliste für den Inhaber

Nichts davon ist hier ausgefüllt. Der Inhaber beantwortet den Fragebogen in App Store Connect selbst (App-Informationen ›
Altersfreigabe), Empfehlung 18+ (keine Rechtsprüfung, Entscheidung 4.12.). Die Bezeichnungen der Fragen können in App Store Connect
leicht anders lauten. Neben jeder Frage steht, was in der App dazu gebaut ist.

- [ ] **Medizinische oder Behandlungsinformationen:** Die App rechnet Kalorienziele aus, nennt BMI-Grenzen, verweist bei
  Untergewicht, Essstörung oder Vorerkrankungen auf Ärztin oder Arzt, zeigt Hilfe-Adressen und erstellt einen PDF-Bericht
  fürs Arztgespräch. Sie stellt keine Diagnose und behandelt nichts. Antwort: ______
- [ ] **Gesundheits- oder Wellness-Themen** (Frage im neuen Fragebogen, falls angezeigt): Kalorien zählen, Körpergewicht,
  Körpermaße, Körperfett, Zyklus-Tage (ab Werk aus), Essverhalten (Abnehmen ist aus). Antwort: ______
- [ ] **Von Nutzern erstellte Inhalte, Nachrichten, Chat:** keine. Kein Konto, kein Austausch zwischen Nutzern; Teilen nur
  über das Teilen-Menü des iPhones. Antwort: ______
- [ ] **Werbung:** keine. Antwort: ______
- [ ] **Uneingeschränkter Internetzugang:** kein Browser in der App; „Bei Open Food Facts ergänzen“ öffnet nur Safari. Antwort: ______
- [ ] **Alterskontrolle in der App:** Der Fragebogen fragt das Geburtsjahr, die App ist nur für Erwachsene gebaut (Bild
  `1b-alter`). Antwort: ______
- [ ] **Alles andere** (Gewalt, Glücksspiel, Alkohol/Tabak/Drogen, Sexualität, Horror, Wettbewerbe): nicht in der App.
  Hinweis: Alkohol kommt nur als Nährwert vor, der beim Eintragen mitgezählt werden kann (Bild `15e-eintragen-alkohol`);
  keine Werbung, keine Aufforderung. Der Inhaber sollte es bei der Frage nach Alkohol im Blick haben. Antwort: ______
- [ ] **Altersgrenze gesamt:** bisheriger Entwurf 18+, weil die App Essverhalten und Körpergewicht berührt und nur für
  Erwachsene gebaut ist. Ohne Rechtsprüfung (Entscheidung 4.12.): Empfehlung 18+ beibehalten. Entscheidung: ______

## Gesundheit: Prüfliste für den Inhaber

- [ ] **Hinweis-Satz in der Beschreibung** (steht schon unter GUT ZU WISSEN, bitte so lassen oder von der Rechtsprüfung
  ersetzen lassen):
  - DE: „Nur für Erwachsene. Kalorama ersetzt keine ärztliche Beratung. Bei Untergewicht, einer Essstörung oder einer Erkrankung bitte mit Ärztin oder Arzt planen.“
  - EN: "Adults only. Kalorama is not medical advice. If you are underweight, have an eating disorder or an illness, please plan with a doctor."
  - Mit Abnehmen zusätzlich der Satz aus der Variante (DE und EN).
- [ ] **Apple Health ist im Text genannt** (Apple verlangt, dass eine App mit HealthKit das in der Beschreibung klar sagt,
  Richtlinie 2.5.1): steht unter PLANEN UND DRANBLEIBEN, mit Lesen und Schreiben.
- [ ] **Gesundheitsdaten** (Richtlinie 5.1.3): nicht für Werbung, nicht an Dritte, nicht in iCloud. So gebaut; die
  Datenschutzseite muss Lesen und Schreiben nennen (heute veraltet, siehe oben).
- [ ] **Keine Mess-Versprechen** (Richtlinie 1.4.1): Der Text nennt Foto-Werte nur als Schätzung mit „ca.“. Prüfen, ob die
  Rechtsprüfung zusätzlich „kein Medizinprodukt“ im Text haben möchte (heute nicht drin).
- [ ] **Kategorie:** Vorschlag „Gesundheit und Fitness“ als Hauptkategorie, „Essen und Trinken“ als zweite. Entscheidung: ______
- [ ] **Variante Abnehmen:** zum Start nicht verwenden (4.12.). Abnehmen ist in der App nicht wählbar. Die Altersfreigabe und die
  Gesundheits-Fragen in App Store Connect nach dem beantworten, was die App zeigt: Kalorienziele, Gewicht, Essverhalten.

## Hinweise für Apples Prüfer (App Review Information → Notes)

Englisch, weil die Prüfer meist Englisch lesen. Standard (ohne Abnehmen):

> Kalorama is a calorie counter for adults who want to build up or keep their weight. No account or login is needed.
> To try the main feature: answer the short questionnaire, then tap the camera button in the tab bar. Photo and text
> estimates are part of Premium with a 7-day free trial (free in the sandbox). You can also log food without a photo
> (barcode, food search, nutrition label, own numbers, own dishes); this is free forever.
> AI: photos and typed descriptions are sent to our relay (Cloudflare Worker, stores nothing) and analysed by OpenAI,
> only after the user agrees on the consent screen that names the provider. Results are shown as one approximate number
> ("approx. 650 kcal") that the user can correct.
> HealthKit: each type is off by default and only switched on by the user in the Profile tab (search "Apple Health"). Read: body weight,
> body fat, steps, workouts and nutrition from other apps. Write: daily totals of calories, protein, carbs and fat, and
> the user's own weigh-ins. Health values never leave the device.
> Widgets: "kcal to go" for home and lock screen, read only local app-group data.
> Age: the app asks for the birth year and is intended for adults (18+). It shows medical help resources if the user
> reports an eating disorder history and never suggests eating less in that case.

Mit Abnehmen (erst nach Freischaltung) zusätzlich:

> Weight loss is offered only from BMI 20, never with an eating disorder history, never from age 65 or with the listed
> health conditions. The pace is capped at 0.5 kg a week (0.25 kg below BMI 22), the calorie goal never goes below
> 1,200 kcal (men 1,500 kcal), and the target weight never below BMI 18.5. Losing ends automatically at the target.

## Store-Bildschirmfotos: erlaubt und ausgeschlossen

Der Prüfer vergleicht diese Liste vor dem Einreichen mit den hochgeladenen Bildern. Namen wie in `screenshots.txt`.

**Erlaubt** (Standard-Pläne „Aufbauen“ und „Halten“, siehe unten):
- Aufbauen: `4-ergebnis`, `11a-heute`, `2-plan`, `15d-training-oben-drauf`, `3n-blatt-scannen`, `3e-wochenplan`,
  `5f-abgleich-zaehler`, `11f-gewicht-detail`, `16d-bezahlseite-14-tage`.
- Halten (zusätzlich): `3o-blatt-suchen`, `5d-woche-monat`.
- Der Einstieg mit Zielwahl (`1-fragebogen`) ist ausgeschlossen. Ersatz: ein neues Bild der ersten Seite ohne die
  Zielwahl aufnehmen, bis dahin Platz leer lassen. Keine anderen Bilder ohne Rücksprache.

**Ausgeschlossen:**
- `1-fragebogen`: ältere Aufnahmen vor dem 4.12. zeigen Abnehmen als Auswahl; nur neue verwenden.
- Jede Datei mit `24` am Anfang des Namens (`24a-abnehmen-…` bis `24n-abnehmen-…` und die Dateien `24a-methodenleiste-…`
  bis `24k-plan-schutz-kopf`: Abnehmen- und Schutz-Fälle, nur für Prüfer und Tests).
- Jedes mit `-seedLose lose` oder `-shotLoseOffer YES` aufgenommene Bild. In `screenshots.txt` tragen `-shotLoseOffer YES`
  nur `24j-abnehmen-abfrage-vor-start`; `-seedLose lose` kommt heute nicht vor. Die Abnehm-Bilder nutzen `-seedLose on`,
  `over`, `under`, `underdays`, `goal` und `fast` und sind alle Dateien `24a` bis `24n-abnehmen-…`.

## Bildschirmfotos: ein Satz je Ziel

Namen aus `screenshots.txt`, Bilder unter `docs/screenshots/GainPlate-<Name>.jpg`. Apple nimmt bis zu 10 je Satz.
Reihenfolge ist ein Vorschlag; der Inhaber bestätigt sie. Für alle Sätze gilt: Mit dem Namen
„Kalorama“ und dem heutigen Aussehen neu aufnehmen; ältere Bilder können noch „GainPlate“ zeigen.

### Satz „Aufbauen“ (Standard, 10)

1. `1-fragebogen`: Einstieg mit Beispiel-Ergebnis und „ca.“
2. `4-ergebnis`: Foto-Ergebnis „ca. 750 kcal“ mit Hinweis (keine Rückfrage, Inhaber 28.12.2026)
3. `11a-heute`: Heute mit Tagesziel
4. `2-plan`: Plan aus dem Fragebogen
5. `15d-training-oben-drauf`: Trainingstage mit Zuschlag
6. `3n-blatt-scannen`: ohne Foto eintragen (Strichcode)
7. `3e-wochenplan`: Wochenplan
8. `5f-abgleich-zaehler`: Wochen-Abgleich
9. `11f-gewicht-detail`: Gewicht mit Trend
10. `16d-bezahlseite-14-tage`: ehrliche Bezahlseite mit 7 Tagen gratis (der Dateiname ist alt)

Fehlt: ein Bild mit der Karte „Teller aufwerten“ (in `4-ergebnis` nicht zu sehen).

### Satz „Halten“ (Standard, heute nur 6 passende)

Passen schon (zeigen nichts, was nur zum Aufbauen gehört):
1. `1-fragebogen`
2. `4-ergebnis`
3. `3n-blatt-scannen`
4. `3o-blatt-suchen`: Lebensmittel suchen
5. `5d-woche-monat`: Woche und Monat
6. `16d-bezahlseite-14-tage`

Fehlen (mit Halten-Plan neu aufnehmen; die Beispieldaten `-seedDemo` sind ein Aufbau-Plan):
- Fragebogen, Frage nach dem Ziel mit „Gewicht halten“ ausgewählt
- Heute im Halten („Halten · Woche n“, Tagesziel beim Verbrauch)
- Plan-Seite mit „Dein Ziel: etwa … kg halten“
- Wochen-Abgleich im Halten (misst gegen ±0 kg je Woche)
- Ziel-Seite „Halten und Sperre“: `9j-halten-sperre` neu aufnehmen; seit 4.12. ohne Definieren-Karte (Definieren aus hinter dem Abnehm-Schalter)
  „Zunehmen, halten, definieren“ und den Knopf „Definieren beginnen“; neu aufnehmen, bevor es in den Store geht

### Satz „Abnehmen“ (erst nach Freischaltung, 10)

**GESPERRT – NICHT EINREICHEN: Abnehmen wird zum Start nicht beworben. Nur nach ausdrücklichem Ja des Inhabers zur Werbung (nicht nur zur Funktion) verwenden.**

1. `1-fragebogen`
2. `24i-abnehmen-foto-ergebnis`: Foto-Ergebnis beim Abnehmen
3. `24a-abnehmen-heute-im-ziel`: Heute im Ziel
4. `24h-abnehmen-plan`: Plan mit Tempo und Untergrenze
5. `24g-abnehmen-ziel-seite`: Ziel-Seite mit Grenzen
6. `24d-abnehmen-tagebuch`: Tagebuch
7. `24f-abnehmen-abgleich`: Wochen-Abgleich
8. `24e-abnehmen-fortschritt`: Fortschritt
9. `24n-abnehmen-wochenplan`: Wochenplan
10. `16d-bezahlseite-14-tage`

Nicht für den Store (Schutz- und Sonderfälle, nur für Prüfer und Tests): `24b`, `24c`, `24j`, `24k`, `24l`, `24m`
(alle `-abnehmen-…`).
Fehlt: Fragebogen mit „Abnehmen“ ausgewählt und die Gesundheitsfrage davor (`all1.q.health`).

## Prüfliste Abo am iPhone (TestFlight, ohne echtes Geld)

Abos: `gainplate.premium.yearly` 29,99 € und `gainplate.premium.monthly` 8,99 €, beide mit 7 Tagen gratis (in App Store Connect angelegt,
Lauf 46198174444). In TestFlight verlängert Apple stark beschleunigt, das Ende der Gratiszeit ist nach Minuten zu sehen.

1. Ohne Abo auf den Foto-Knopf tippen: Statt der Kamera erscheint die Erklärung mit Beispiel und „Premium ansehen“. Auf der Bezahlseite prüfen: beide Preise, „7 Tage gratis“, Abbuchungstag, Schließen und Wiederherstellen sichtbar. Unter Plan › App und Daten › „Premium und Gutschein“ öffnet „Gutschein einlösen“ das Apple-Blatt (Codes erst nach dem Start im App Store).
2. Jahresabo wählen und mit der TestFlight-Kaufbestätigung kaufen. Danach: Schätzungen bis zur Tagesgrenze (8 am Tag), keine Bezahlseite mehr.
3. App löschen, aus TestFlight neu laden, Fragebogen kurz durchgehen, im Profil „Käufe wiederherstellen“ tippen. Erwartet: wieder voller Zugang ohne neuen Kauf.
4. Im Profil „Abo verwalten“ öffnen und kündigen. Erwartet: Zugang bleibt bis zum Ende des Zeitraums.
5. Einige Minuten warten (beschleunigter Ablauf), App neu öffnen. Erwartet: Bezahlseite erscheint wieder beim nächsten Foto; Tagebuch, Gewicht, Fotos und Export bleiben vollständig nutzbar.
6. Ergebnis kurz melden: was an welcher Stelle anders war als erwartet.

## Offen vor dem Einreichen (nicht in diesem Text lösbar)

- App-Name: Kalorama, in der App und in diesem Text eingesetzt. Offen ist nur noch die Markenprüfung (siehe `UEBERGABE.md`).
- Store-Bildschirmfotos: Reihenfolge bestätigen, fehlende Bilder für „Halten“ aufnehmen, alle mit dem Namen „Kalorama“ neu.
- Datenschutzseite veröffentlichen mit Name und Anschrift des Inhabers und dem heutigen Stand zu Apple Health.
- „Kurz definieren“ hängt am selben Schalter wie Abnehmen und ist aus; es steht deshalb nicht im Store-Text.
- Variante Abnehmen zum Start nicht verwenden (4.12.); nur bei späterer Entscheidung des Inhabers.
- **Sperre (GP-0371):** Vor jeder Einreichung `python3 Apps/GainPlate/tools/einreichung_pruefen.py` laufen lassen. Das
  Skript bricht ab, solange der Testmodus an ist oder auf der Datenschutzseite Platzhalter stehen. Die folgende Zeile ist
  der Riegel: Wer sie auf „ja“ stellt, während der Testmodus noch an ist, bekommt in der CI einen roten Test
  (`Z2Gp0371NachpruefungTests`).
- Einreichung freigegeben: nein
- Vor Einreichung: Vorschau und Testkarte aus, also `TestFeatures.inThisBuild = false` in
  `Sources/TestFeatures.swift` (GP-0320). Damit verschwinden die Seite „Vorschau“, die Testkarte „Fassung 1/Stufe 2“
  und der Testmodus Tiefe, unabhängig vom Beleg. Der Beleg „sandboxReceipt“ allein reicht nicht.
- Vorschau-Punkte, die der Inhaber wählt (Aussehen, Bilanz-Form, Profil-Reihenfolge, Wochenleiste, Mahlzeiten,
  Messstreifen, weniger Ringe, Ergebnis-Kopf, Eintragen-Blatt, ein einziges Zunehmen, Sollbereich), müssen vor der
  Einreichung als Werkswert im Code stehen. Ohne Vorschau-Seite gelten im App Store sonst die Werkswerte (alles „Bisher“
  bzw. aus), egal was am Testgerät eingeschaltet war. Der Inhaber hat am 13.12.2026 gewählt (`docs/auftraege/gainplate-auswahl-2026-12-13.md`);
  vor der Einreichung prüfen, dass jede Wahl als Werkswert im Code steht.
- Freigabetest mit dem Veröffentlichungs-Modell (braucht OpenAI-Guthaben und das Ja des Inhabers zur Modellwahl).
