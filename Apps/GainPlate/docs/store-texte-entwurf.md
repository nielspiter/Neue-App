# GainPlate: Store-Texte, Entwurf (Auftrag A-2026-12-05-9)

- Datum: 5.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5
- Quelle: Arbeitskopie Zweig von `claude/project-thread-rszyxa`, Commit `b87f0d26` (git rev-parse --short HEAD);
  gelesen: `CLAUDE.md`, `Apps/GainPlate/APP.md`, `AUFGABEN.md`, `SOLL.md`, `STORE.md`, `FASSUNGEN.md`,
  `docs/stufe2-vorschlaege.md`; nachgesehen im Code: `Sources/NewEntryChoice.swift`, `Sources/Views/NewProfileView.swift`,
  `Sources/Views/NewProgressView.swift`, `Sources/PremiumRules.swift`, `Sources/Views/AppDataScreen.swift`, Tests
  `NoLoseAdvertisingTests`, `EstimateHonestyTests`.
- Nur Entwurf. Nichts davon ist in App Store Connect eingetragen. `STORE.md` bleibt unverändert, bis Zugang 1 / der Inhaber
  diesen Entwurf übernimmt.

## Worum es geht

Store-Texte für die Stufe-2-Fassung (neue Oberfläche: Heute, Fortschritt, Profil, Plus-Knopf), je Deutsch und Englisch.
Der Name steht als Platzhalter `<NAME>` (Kandidaten: Kalblick, Nomtalo, Kalnom, Kalkompass, Nomplot).

Grundlage für jede genannte Funktion: erledigt in `AUFGABEN.md` und auf der neuen Oberfläche erreichbar (im Code
nachgesehen). Abnehmen und Definieren kommen nicht vor (`LoseRules.released = false`, `APP.md`). Keine Prozentzahlen, keine
Wörter wie „genau“, „präzise“, „exakt“; alle Schätzungen mit „ca.“ bzw. „approx.“.

Die Texte stehen in Kästen, damit `<NAME>` sichtbar bleibt und sie sich unverändert kopieren lassen.

Zählweise: „Zeichen“ mit Platzhalter `<NAME>` (6 Zeichen); in Klammern mit dem längsten Kandidaten „Kalkompass“ (10).
Bei Stichwörtern zusätzlich Bytes, weil Apple dort Bytes zählt (ä, ö, ü, ß zählen doppelt). Nachgezählt mit Python.
Alle Texte wurden zusätzlich mit den Wortlisten aus `NoLoseAdvertisingTests` und `EstimateHonestyTests` geprüft: keine Treffer.

### Was bewusst NICHT im Text steht (im Zweifel weggelassen)

| Funktion | Warum weggelassen |
|---|---|
| Abnehmen, Definieren | in der App aus (`LoseRules.released = false`), Werbung verboten (`APP.md`) |
| Wochenplan, Einkaufsliste | auf der neuen Oberfläche nicht erreichbar (nur über `AppDataScreen`/alte Oberfläche) |
| Speisekarte, Rezept, Gericht aus Link, Spracheingabe | auf der neuen Oberfläche kein eigener Weg gefunden; nicht sicher erreichbar |
| PDF-Bericht fürs Arztgespräch | liegt auf der Export-Seite (`AppDataScreen` › Export), wohl erreichbar; weggelassen, weil „Arzt“ im Werbetext nach Gesundheitsversprechen klingen kann |
| Deutsche Lebensmittel-Datenbank (BLS) | noch nicht eingespielt (D20 offen, wartet auf Niels' Ja) |
| Schritte auf Heute, Verbrauch neben Bilanz | D7 offen |
| Apple Watch | wird nicht mit ausgeliefert (`STORE.md`) |
| Serie, Abzeichen | auf der neuen Oberfläche aus (D29, Entscheidung offen) |
| Neue Farben und Formen (Stufe 2) | nur Vorschläge, noch keine Freigabe von Niels (`stufe2-vorschlaege.md`) |
| Preise | zeigt Apple selbst; außerdem Widerspruch in den Unterlagen (siehe Offene Punkte) |

## Deutsch

**Name (höchstens 30):** `<NAME>`

**Untertitel, höchstens 30 (26 Zeichen, mit „Kalkompass“ 26):**

```text
Kalorienzähler mit Foto-KI
```

**Werbetext, höchstens 170 (140 Zeichen, mit „Kalkompass“ 140):**

```text
Teller fotografieren, eine Zahl mit „ca.“ sehen und mit einem Tipp berichtigen. Zum Aufbauen, Halten oder für einen Körperumbau. Ohne Konto.
```

**Beschreibung, höchstens 4000 (3559 Zeichen, mit „Kalkompass“ 3587):**

```text
<NAME> ist ein Kalorienzähler für Erwachsene, die Muskeln aufbauen, zunehmen, ihr Gewicht halten oder ihren Körper umbauen wollen. Du fotografierst dein Essen, <NAME> schätzt die Nährwerte, und du siehst, wo du heute stehst. Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt.

DEIN PLAN
• Ein paar Fragen, dann steht dein Tagesziel für Kalorien, Eiweiß, Kohlenhydrate und Fett, mit der Rechnung dahinter. Die Werte kannst du jederzeit selbst ändern.
• Aufbauen: Tagesziel mit kleinem Überschuss. Nach einer Foto-Schätzung schlägt „Teller aufwerten“ passende Zugaben mit festen Werten vor.
• Halten: Tagesziel bei deinem geschätzten Verbrauch.
• Körperumbau: Tagesziel wie beim Halten, Eiweiß und Maße stehen vorne. Keine Zusage, dass sich dein Körper verändert.

ESSEN EINTRAGEN
• Foto: <NAME> schätzt Kalorien, Eiweiß, Kohlenhydrate und Fett und zeigt eine Zahl mit „ca.“, zum Beispiel „ca. 650 kcal“. Das ist geschätzt, nicht gewogen, und kann um etwa ein Viertel bis ein Drittel abweichen. Menge und Portion passt du mit einem Tipp an.
• Ist etwas schwer zu sehen, etwa Öl oder Soße, fragt <NAME> eine Sache nach, statt eine Zahl vorzutäuschen.
• Während die Schätzung läuft, kannst du weiter durch die App gehen; das Ergebnis wartet als Karte auf „Heute“.
• Ohne Foto: Strichcode scannen, Lebensmittel suchen, Nährwert-Etikett lesen, eigene Lebensmittel und Gerichte anlegen. Oder kurz beschreiben, was du gegessen hast.
• Merken: Was du oft isst, trägst du über „Gespeichert“ mit wenigen Tipps wieder ein.
• Versehentlich gelöscht? Ein paar Sekunden lang lässt es sich rückgängig machen.

HEUTE UND FORTSCHRITT
• Heute: Kalorien übrig oder gegessen, drei Nährwerte, Wochenleiste, dazu Ballaststoffe, Zucker, Natrium und Wasser.
• Training und Gewicht über den Plus-Knopf. Training zeigt einen Richtwert in kcal; dein Tagesziel bleibt dabei gleich.
• Fortschritt: Gewicht mit Verlauf und Veränderung über mehrere Zeiträume, Kalorien je Woche, Fortschrittsfotos.
• Wenn dein Gewichtsverlauf nicht zum Plan passt, schlägt <NAME> ein neues Tagesziel vor. Du entscheidest.
• Erinnerungen ans Essen und Wiegen, Widgets für Home- und Sperrbildschirm.
• Apple Health, jede Art einzeln und nur, wenn du sie einschaltest: liest Gewicht, Körperfett, Trainings und Ernährung aus anderen Apps; schreibt Tagessummen der Nährwerte und deine Wiegungen.
• Export als Tabelle, verschlüsselte Sicherung; „Alle Daten löschen“ im Profil.

GRATIS UND PREMIUM
• Gratis: Eintragen von Hand, Suche, Strichcode, Etikett, eigene Lebensmittel und Gerichte, Gewicht und Verlauf, Ziele, Erinnerungen, Widgets, Export und Sicherung.
• Premium: Schätzen per Foto oder Beschreibung. 14 Tage gratis testen, danach Monats- oder Jahresabo, jederzeit kündbar. Faire Tagesgrenze: im Test 5, im Abo 8 Schätzungen am Tag.
• Nach Test- oder Abo-Ende bleibt alles Eingetragene lesbar.

GUT ZU WISSEN
• Kein Konto. Dein Tagebuch wird auf deinem iPhone geführt. Fotos und Beschreibungen deines Essens werden nur zur Auswertung gesendet, wenn du das wählst und zugestimmt hast, von uns nicht gespeichert und nicht zum Training verwendet. Der KI-Dienst kann Anfragen kurz vorhalten. Gewicht, Körpermaße, Fortschrittsfotos und Werte aus Apple Health werden nie zur Auswertung gesendet.
• Werte aus Foto oder Beschreibung sind immer eine Schätzung mit „ca.“. Packung, Etikett und eigene Zahlen rechnet <NAME> aus den angegebenen Nährwerten.
• Nur für Erwachsene. <NAME> ersetzt keine ärztliche Beratung. Bei Untergewicht, einer Essstörung oder einer Erkrankung bitte mit Ärztin oder Arzt planen.
```

**Stichwörter (97 Zeichen, 100 Bytes; Grenze 100):**

```text
eiweiß,makros,zunehmen,muskelaufbau,gewicht,halten,körperumbau,ernährung,tagebuch,strichcode,bulk
```

Stichwörter ohne Wörter aus Untertitel („Kalorienzähler“, „Foto“, „KI“) und Name; keine fremden Marken. „bulk“ ist ein Fachwort fürs Aufbauen, keine Marke.

**Neu in dieser Version, falls es ein Update ist (432 Zeichen, mit „Kalkompass“ 432):**

```text
Neu gestaltet:
• „Heute“ zeigt Kalorien übrig oder gegessen, drei Nährwerte und eine Wochenleiste.
• Ein Plus-Knopf für Foto, Strichcode, Suchen, Gespeichert, Training und Gewicht.
• Suche mit Reitern für eigene Mahlzeiten, eigene Lebensmittel und Gespeichertes.
• Fortschritt mit Gewichtsverlauf, Kalorien je Woche und Fortschrittsfotos.
• Löschen lässt sich kurz rückgängig machen.
• Foto-Schätzungen laufen im Hintergrund weiter.
```

**Neu in dieser Version, falls es die erste Fassung ist (27 Zeichen, mit „Kalkompass“ 27):**

```text
Erste Fassung im App Store.
```

Hinweis: Bei der allerersten Fassung fragt App Store Connect „Neu in dieser Version“ nicht ab; dann entfällt das Feld.

## English

**Name (max. 30):** `<NAME>`

**Subtitle, max. 30 (29 Zeichen, mit „Kalkompass“ 29):**

```text
Calorie counter with photo AI
```

**Promotional text, max. 170 (130 Zeichen, mit „Kalkompass“ 130):**

```text
Snap your plate, see a number marked "approx." and correct it with one tap. To build up, maintain or recompose. No account needed.
```

**Description, max. 4000 (3308 Zeichen, mit „Kalkompass“ 3332):**

```text
<NAME> is a calorie counter for adults who want to build muscle, gain weight, keep their weight steady or recompose their body. Snap your food, <NAME> estimates the nutrition values, and you see where you stand today. No account: your diary is kept on your iPhone.

YOUR PLAN
• Answer a few questions and get daily goals for calories, protein, carbs and fat, with the maths behind them. You can change the values yourself at any time.
• Build up: a daily goal with a small surplus. After a photo estimate, "Upgrade this plate" suggests fitting add-ons with fixed values.
• Maintain: a daily goal at your estimated energy use.
• Recomposition: a daily goal like maintaining, with protein and measurements up front. No promise that your body changes.

LOG YOUR FOOD
• Photo: <NAME> estimates calories, protein, carbs and fat and shows a number marked "approx.", for example "approx. 650 kcal". It is estimated, not weighed, and can be off by about a quarter to a third. Adjust amount and portion with one tap.
• If something is hard to see, such as oil or sauce, <NAME> asks one thing instead of pretending to know.
• While the estimate runs, keep using the app; the result waits as a card on Today.
• No photo needed: scan a barcode, search foods, read a nutrition label, create your own foods and dishes. Or briefly describe what you ate.
• Save: log what you eat often again from "Saved" in a few taps.
• Deleted something by mistake? You can undo it for a few seconds.

TODAY AND PROGRESS
• Today: calories left or eaten, three macros, a week bar, plus fibre, sugar, sodium and water.
• Log workouts and weight from the plus button. Workouts show a kcal guide value; your daily goal stays the same.
• Progress: weight with trend and change over several periods, calories per week, progress photos.
• If your weight trend does not match your plan, <NAME> suggests a new daily goal. You decide.
• Reminders for meals and weighing, widgets for home and lock screen.
• Apple Health, each type on its own and only if you switch it on: reads weight, body fat, workouts and nutrition from other apps; writes daily nutrition totals and your weigh-ins.
• Export as a table, encrypted backup; "Delete all data" in your profile.

FREE AND PREMIUM
• Free: logging by hand, search, barcode, label, own foods and dishes, weight and history, goals, reminders, widgets, export and backup.
• Premium: estimates by photo or description. Try it free for 14 days, then a monthly or yearly subscription, cancel any time. Fair daily limit: 5 estimates a day in the trial, 8 with the subscription.
• After the trial or subscription ends, everything you logged stays readable.

GOOD TO KNOW
• No account. Your diary is kept on your iPhone. Photos and descriptions of your food are only sent for analysis if you choose that and have agreed. We do not store them or use them for training. The AI service may keep requests for a short time. Weight, measurements, progress photos and Apple Health values are never sent for analysis.
• Values from a photo or a description are always an estimate marked "approx.". Packages, labels and your own numbers are calculated from the stated nutrition values.
• Adults only. <NAME> is not medical advice. If you are underweight, have an eating disorder or an illness, please plan with a doctor.
```

**Keywords (91 Zeichen, 91 Bytes; Grenze 100):**

```text
protein,macros,gain weight,muscle,bulk,maintain,recomp,nutrition,food diary,barcode,tracker
```

No words from the subtitle ("calorie", "counter", "photo", "AI") or the name; no third-party brands.

**What's New, if it is an update (377 Zeichen, mit „Kalkompass“ 377):**

```text
Redesigned:
• Today shows calories left or eaten, three macros and a week bar.
• One plus button for photo, barcode, search, saved, workout and weight.
• Search with tabs for your meals, your foods and saved items.
• Progress with weight trend, calories per week and progress photos.
• Deleting can be undone for a few seconds.
• Photo estimates keep running in the background.
```

**What's New, if it is the first release (31 Zeichen, mit „Kalkompass“ 31):**

```text
First release on the App Store.
```

## Vergleich mit den öffentlichen Store-Texten von Cal AI

Die App-Store-Seite (apps.apple.com) ist aus dieser Arbeitsumgebung gesperrt; die Angaben unten stammen aus Suchtreffern
(Kurzfassungen der Suchmaschine) und den Projektunterlagen. Die Suche zeigt mehrere Apps mit „Cal AI“ im Namen von
verschiedenen Anbietern; welche davon die bekannte App ist, ist hier **nicht belegt**. Als Bezug dient der Eintrag
„Cal AI - Calorie Tracker“ (id6480417616), den schon `stufe2-vorschlaege.md` nennt. Nichts wurde wörtlich übernommen.

| Thema | Cal AI (öffentlich) | Beleg | Was wir anders betonen |
|---|---|---|---|
| Untertitel | „Food & Macro Counter“ laut Suchtreffer | nur Suchtreffer, Seite nicht geöffnet: nicht sicher belegt | „Kalorienzähler mit Foto-KI“ / „Calorie counter with photo AI“: sagt, was die App tut |
| Kernversprechen | Foto in Sekunden, Kalorien und Makros | Suchtreffer (`stufe2-vorschlaege.md`) | Foto mit einer Zahl „ca.“, Hinweis auf ein Viertel bis ein Drittel Abweichung, Rückfrage statt geratener Zahl |
| Genauigkeit | Anbieter nennt etwa 90 Prozent | Suchtreffer (`stufe2-vorschlaege.md`), Seite nicht geöffnet | keine Prozentzahl, nur „geschätzt, nicht gewogen“ |
| Zielgruppe | Ziele Halten, Gewicht verlieren, Muskelaufbau; laut `SOLL.md` vor allem aufs Verlieren ausgerichtet | Suchtreffer und `SOLL.md` Abschnitt 2 | Aufbauen, Halten, Körperumbau; nur Erwachsene; kein Ziel nach unten beworben |
| Bezahlung | Abo; Analyse-Ergebnisse nur mit Abo; Preise je Land verschieden; ein Nutzer beklagt fehlende Testzeit | Suchtreffer, **nicht belegt** (Zahlen nicht prüfbar, nicht übernommen) | 14 Tage gratis testen, Tagesgrenze offen genannt, Eintragen ohne KI für immer gratis, Eingetragenes bleibt nach Abo-Ende lesbar |
| Bezahlschranke | direkt nach dem Fragebogen | Projektunterlagen (`SOLL.md`), hier nicht neu geprüft | Premium nur an der KI-Schätzung, alles andere frei |
| Serie | „Streak Restore“ als Kauf | Suchtreffer (`stufe2-vorschlaege.md`) | keine Serie im Text, nichts zum Zurückkaufen |
| Daten und Konto | Tracking und Werbepartner laut Projektunterlagen; Datenschutz-Etikett hier nicht geprüft | **nicht belegt** (nur `SOLL.md`) | kein Konto, Tagebuch auf dem iPhone, Fotos nur nach Zustimmung zur Auswertung, nicht gespeichert, nicht zum Training |
| Sprache, Datenbank | englische Reste, US-lastige Datenbank laut Projektunterlagen | **nicht belegt** (nur `SOLL.md`) | durchgehend Deutsch und Englisch; deutsche Datenbank erst erwähnen, wenn BLS eingespielt ist |
| Gesundheit | kein Hinweis bekannt | **nicht belegt** | Hinweis „nur für Erwachsene, ersetzt keine ärztliche Beratung“ |
| Apple Health | nicht geprüft | **nicht belegt** | ausdrücklich genannt, mit Lesen und Schreiben (Apple-Richtlinie 2.5.1) |

Quellen (nur Suchtreffer, Seiten nicht abrufbar):
- App Store, Cal AI - Calorie Tracker: https://apps.apple.com/us/app/-/id6480417616
- weitere gleichnamige Einträge anderer Anbieter, z. B. https://apps.apple.com/us/app/id6744515213, https://apps.apple.com/us/app/id6753199967
- Projektunterlagen: `Apps/GainPlate/SOLL.md` (Abschnitt 2, „Abgleich mit der Cal-AI-Aufnahme“), `Apps/GainPlate/docs/stufe2-vorschlaege.md`

## Offene Punkte

1. **Namenswahl:** `<NAME>` durch einen der Kandidaten ersetzen (Kalblick, Nomtalo, Kalnom, Kalkompass, Nomplot). Alle
   Felder passen auch mit dem längsten Namen („Kalkompass“). Der Name im iPhone heißt heute noch „GainPlate“.
2. **Rechtsprüfung der Formulierungen** durch Zugang 1 / den Inhaber: besonders „Körperumbau“ (mit „keine Zusage“),
   der Gesundheitshinweis, „von uns nicht gespeichert und nicht zum Training verwendet“, „jederzeit kündbar“.
3. **Bezahlseite und Store-Text abgleichen:** `PremiumRules.swift` nennt als Premium auch Wochenplan, Wochen-Abgleich,
   tiefe Auswertungen, Speisekarte und Rezept. Auf der neuen Oberfläche sind Wochenplan/Rezept nicht erreichbar. Damit die
   Bezahlseite ehrlich bleibt, muss sie in der Stufe-2-Fassung nur nennen, was man erreichen kann. Der Store-Text nennt
   deshalb als Premium nur „Schätzen per Foto oder Beschreibung“.
4. **Vorschlag fürs Tagesziel:** im Text ohne Gratis/Premium-Zuordnung. Unklar, ob er auf der neuen Oberfläche hinter
   Premium liegt (`weeklyAdjust`); vor dem Einreichen klären.
5. **Preis-Widerspruch:** `APP.md` nennt 30,99 € im Jahr, `SOLL.md` („Abgleich mit der Cal-AI-Aufnahme“) 31,99 €. Der Text
   nennt keine Preise; trotzdem vor dem Einreichen klären.
6. **„Teller aufwerten“, Rückfrage beim Foto, Etikett lesen:** im Code der neuen Oberfläche bzw. im Kern-Ablauf vorhanden,
   aber nur beim Durchklick sicher bestätigt; beim nächsten Fotolauf mit ansehen.
7. **Stichwörter DE** liegen genau an der Grenze (100 Bytes). Bei Änderungen „bulk“ oder „halten“ als Erstes streichen.
8. **„Neu in dieser Version“:** nur bei einem Update nötig. Ist die Stufe-2-Fassung die erste im App Store, entfällt es.
9. **Neue Farben und Formen** (Stufe 2) erst nach Niels' Freigabe in „Neu in dieser Version“ erwähnen.
10. **Cal-AI-Angaben** sind nur aus Suchtreffern; wer die App-Store-Seite öffnen kann, sollte die Tabelle gegenprüfen.
11. **Bildschirmfotos** müssen zur Stufe-2-Fassung passen (neue Oberfläche, ohne Abnehmen); die Liste in `STORE.md` gilt
    noch für die alte Oberfläche.
