# Listinta (Ordner Zutatenklar): Store-Text-Entwurf (DA-0014)

Stand 17.12.2026: sichtbarer Name auf „Listinta“ umgestellt (Einigung Claude + Astra 15.12., UEBERGABE.md). Übersetzungen FR, ES, IT, PT, NL, PL: `store-texte-sprachen.md`.

Stand: 6.12.2026. Entwurf, noch nicht eingereicht. Jede Aussage im Text ist in der Tabelle unten mit einer Stelle im Code belegt.
Quellen: `APP.md`, `SOLL.md`, Code in `Apps/Zutatenklar/Sources`, Rezepte `proxy/src/recipes/halal.ts` und `halal-frage.ts` (nur gelesen).

Leitplanken (aus `SOLL.md` Abschnitt 12 und `Rules.swift`): kein Gesundheits- oder Heilversprechen; nie „ist halal“ oder „ist koscher“;
kein Wort „Haram“; keine Siegel- oder Zertifikatsversprechen; die Angaben des Herstellers und Siegel auf der Packung zählen. Keine fremden Markennamen, kein Preis im Text (Preise stehen in App Store Connect).

## Felder und Längen

| Feld | Grenze | DE | Zeichen | EN | Zeichen |
| --- | --- | --- | --- | --- | --- |
| Name | 30 | Listinta | 8 | Listinta | 8 |
| Untertitel | 30 | Zutaten auf Packungen prüfen | 28 | Read labels, check ingredients | 30 |
| Werbetext | 170 | Zutatenliste fotografieren, jede Zutat mit Grund ansehen und bei Unklarem eine fertige Frage an den Hersteller stellen. Ohne Strichcode, ohne Urteil. | 149 | Photograph the ingredient list, see every ingredient with a reason, and get a ready-made question for the manufacturer when something is unclear. No barcode needed. | 164 |
| Stichwörter | 100 | Zutaten,E-Nummern,halal,koscher,vegan,vegetarisch,Zutatenliste,Lexikon,Etikett,Gelatine | 87 | ingredients,E-numbers,halal,kosher,vegan,vegetarian,label,additives,lexicon,gelatin,scanner | 91 |

Beschreibung: Grenze 4000 Zeichen; DE ca. 3.100, EN ca. 3.000 Zeichen (inklusive Überschriften; unter der Grenze).
Hinweis: Name „Listinta“ ist markenrechtlich noch nicht anwaltlich geprüft (nur Recherche Claude + Astra) (`SOLL.md` Abschnitt 12, `APP.md` Offene Punkte).

## Beschreibung DE

Listinta liest die Zutatenliste auf der Packung und zeigt dir jede Zutat einzeln: mit Grund, mit der Quelle der Einstufung und, wenn die Herkunft unklar ist, mit einer fertigen Frage an den Hersteller.

Kein Strichcode nötig: Du fotografierst die echte Zutatenliste, auch bei Importware, auf Reisen und bei neuen Rezepturen, die in keiner Datenbank stehen.

SO FUNKTIONIERT ES
- Du wählst, wie du isst: halal, koscher, vegetarisch oder vegan, auch kombiniert, und ob du die übliche Auslegung oder eine strenge möchtest.
- Du fotografierst die Zutatenliste (bei Bedarf mit einem zweiten Foto für den Rest der Liste und einem für ein Siegel).
- Du siehst je Zutat eine von drei Stufen: „Keine fragliche Zutat gefunden“, „Fraglich“ oder „Passt nicht“, dazu den Grund. Auffälliges ist in der Liste angestrichen wie mit dem Leuchtstift.
- Gleicher gelesener Text und gleiches Profil ergeben immer dasselbe Ergebnis, weil die Einstufung auf deinem iPhone mit der eingebauten Zutaten-Tabelle berechnet wird.

WAS DU DAMIT MACHEN KANNST
- Du siehst, woher eine Einstufung kommt: aus der Tabelle, von der Packung, aus deiner eigenen Angabe oder als Vermutung der KI.
- Strittige Punkte (zum Beispiel Alkohol als Trägerstoff im Aroma, Karmin, Meeresfrüchte) entscheidest du selbst.
- Du schickst dem Hersteller eine fertige Frage (kopieren oder teilen) und bekommst nach einer Woche eine Erinnerung, wenn du Mitteilungen erlaubst.
- Trägst du die Antwort des Herstellers ein, wird sofort neu abgeglichen.
- Du vergleichst den gelesenen Text mit der Packung, berichtigst ihn und prüfst neu.
- Du fragst zu einer Zutat nach und bekommst eine kurze, allgemeine Erklärung. Sie ändert die Einstufung nicht.
- Du schlägst E-Nummern und Zutaten im Lexikon nach, ohne Netz und ohne Abo, mit Stand und Quelle.
- Dein Verlauf sammelt alle Prüfungen und gemerkten Produkte, mit Suche, Einkaufsliste und Teilen als Text oder Bildkarte.

EHRLICH GESAGT
- Listinta gibt kein religiöses Urteil und nennt nichts „halal“ oder „koscher“. „Keine fragliche Zutat gefunden“ heißt nur, dass auf der Liste nichts dagegen spricht.
- Koscher: Die App findet nur Zutaten, die nicht passen (und Fleisch zusammen mit Milch). Ob ein Produkt koscher ist, belegt nur ein Siegel.
- Siegel auf der Packung zeigt die App an, prüft sie aber nicht und ändert deswegen die Stufe nicht.
- Ist die Liste nicht ganz lesbar, bleibt das Ergebnis offen und du fotografierst den Rest.
- Kennt die Tabelle eine Zutat nicht, schätzt die KI sie ein. Eine solche Vermutung gilt höchstens als fraglich, nie als unbedenklich.
- Entscheidend sind immer die Angaben des Herstellers, das Siegel oder deine religiöse Stelle.
- Nicht für Allergien: Lies dafür immer die Packung.
- Die Zutaten-Tabelle ist von Listinta nach allgemeinem Fachwissen zusammengestellt, ohne Gewähr. Namen und E-Nummern folgen der EU-Zusatzstoffliste.

DATENSCHUTZ
Zum Lesen wird das Foto der Zutatenliste (Sprache und Region der App gehen mit) über einen eigenen Vermittler an einen KI-Dienst gesendet. Listinta speichert es nicht. Dein Profil, deine Einstufungen, dein Verlauf und deine Herstellerfragen bleiben auf deinem iPhone und werden nie übertragen.

Kostenlos: 10 Prüfungen. Lexikon, Herstellerfragen und Verlauf bleiben frei. Danach Abo für unbegrenzte Prüfungen; Preise und Laufzeit siehst du vor dem Kauf.

## Beschreibung EN

Listinta reads the ingredient list on a package and shows you every ingredient on its own: with a reason, with where the rating comes from and, when the origin is unclear, with a ready-made question for the manufacturer.

No barcode needed: you photograph the real ingredient list, also on imported goods, when traveling, and for new recipes that are in no database.

HOW IT WORKS
- You choose how you eat: halal, kosher, vegetarian or vegan, also combined, and whether you want the common interpretation or a strict one.
- You photograph the ingredient list (with a second photo for the rest of the list and one for a seal, if needed).
- For each ingredient you see one of three levels: "No questionable ingredient found", "Unclear" or "Does not fit", with the reason. Anything that needs attention is marked in the list as if with a highlighter.
- The same text and the same profile always give the same result, because the rating is calculated on your iPhone with the built-in ingredient table.

WHAT YOU CAN DO WITH IT
- See where a rating comes from: the table, the package, your own input, or an AI estimate.
- Decide disputed points yourself (for example alcohol as a carrier in flavoring, carmine, shellfish).
- Send the manufacturer a ready-made question by copying or sharing, and get a reminder after a week (if you allow notifications).
- Enter the manufacturer's answer, and the check is redone right away.
- Compare the text that was read with the package, correct it and check again.
- Ask about one ingredient and get a short, general explanation. It does not change the rating.
- Look up E-numbers and ingredients in the lexicon, offline and without a subscription, with its date and source.
- Keep a history with all your checks, saved products, search, a shopping list, and sharing as text or picture card.

HONESTLY SPEAKING
- Listinta does not give religious rulings and never calls anything "halal" or "kosher". "No questionable ingredient found" only means nothing on the list argues against it.
- Kosher: the app only finds ingredients that do not fit (and meat together with dairy). Only a seal confirms that a product is kosher.
- The app shows seals printed on the package but does not check them, so they do not change the rating.
- If the list is not fully readable, the result stays open and you photograph the rest.
- If the table does not know an ingredient, the AI estimates it. Such a guess counts as unclear at best, never as an all-clear.
- What counts is always the manufacturer's information, the seal, or your religious authority.
- Not for allergies: always read the pack for those.
- The ingredient table was compiled by Listinta from general knowledge; accuracy is not guaranteed. Names and E-numbers follow the EU list of food additives.

PRIVACY
To read it, the photo of the ingredient list (the app's language and region go along) is sent through our own relay to an AI service. Listinta does not store it. Your profile, ratings, history and manufacturer questions stay on your iPhone and are never sent.

Free: 10 checks. Lexicon, manufacturer questions and history stay free. After that, a subscription gives unlimited checks; you see prices and terms before you buy.

## Ehrlicher Datenschutz-Absatz (für Store-Beschreibung und Datenschutz-Fragebogen)

Was das Gerät verlässt (Belege: `APP.md` Datenblatt, `Recipe.swift`, `AnalysisClient.swift`, `ImagePrep.swift`, `halal.ts`, `halal-frage.ts`):
- Bei „Prüfen“: bis zu 3 Fotos (Liste, Rest der Liste, Siegel), als JPEG neu berechnet, lange Seite höchstens 2048 px. Dazu App-Sprache, Region und eine zufällige Geräte-Kennung (nur Missbrauchsschutz). Weg: eigener Cloudflare-Vermittler, dann KI-Dienst (Voreinstellung OpenAI, `proxy/wrangler.toml` `PROVIDER = "openai"`).
- Bei „Nachfragen“ zu einer Zutat: nur deine Frage und eine Zusammenfassung der Zutat (höchstens 2.000 Zeichen), kein Foto (Rezept `halal-frage`, `allowsTextOnly: true`).
- Nie übertragen: Prüfprofil (Ernährungsweise, Strenge, eigene Wahl), Einstufungen, Verlauf, Herstellerfragen, eigene Korrekturen. Das Urteil entsteht auf dem iPhone.
- Aufbewahrung: Der Vermittler speichert nichts (im Quelltext kein Speicher, keine Protokollierung in `proxy/src/index.ts`). Der KI-Dienst kann Anfragen kurz vorhalten; das steht so auch in der App (`scan.tip.3`) und in der Datenschutzerklärung. Keine Zusage im Store-Text, was der KI-Dienst intern tut, über diesen Satz hinaus.
- Datenschutz-Manifest (`Resources/PrivacyInfo.xcprivacy`): gesammelt wird „Fotos“, nicht mit der Person verknüpft, kein Tracking, Zweck App-Funktion.

Offene Punkte, die im Store-Text nicht schöngeredet werden dürfen:
- Die Zustimmung vor dem ersten Foto nennt den KI-Dienst noch nicht namentlich (Wunsch an den Kern, A21 in `APP.md`). Bis dahin stehen Datenschutz-Satz und Tipp vor der Kamera (`scan.tip.3`, `scan.consent.note`).
- „Keine Ortsangaben im Foto“ ist am gebauten Stand noch nicht bestätigt (`APP.md`, Messlatte 3.0 Punkt 4). Deshalb steht dieser Satz nicht im Store-Text.
- „Nicht zum Training verwendet“ steht in der App (`scan.tip.3`) und auf der Datenschutz-Seite, ist aber eine Zusage des KI-Dienstes. Der Entwurf lässt die Zusage im Store-Text weg; vor Einreichung mit der Datenschutz-Seite abgleichen (Name und Anschrift darin trägt Niels ein).

## Beleg-Tabelle: Aussage → Code

Pfade relativ zu `Apps/Zutatenklar/`, außer wo `Packages/` oder `proxy/` steht. Zeilen Stand Zweig `claude/zugang2-zutatenklar-nah` (d62b2ec8).

| Nr. | Aussage im Text | Fundstelle |
| --- | --- | --- |
| 1 | Liest die Zutatenliste auf der Packung, jede Zutat einzeln | `proxy/src/recipes/halal.ts` (Schema `ingredients`, `raw_text`, Regeln „READ and CLASSIFY“); `Sources/Models.swift:8` `LabelReading`, `:81` `ReadIngredient` |
| 2 | Kein Strichcode nötig | `Sources/Recipe.swift` `scanConfig()` (Foto-Ablauf ohne Barcode); keine Strichcode-Kamera im Code |
| 3 | Vier Ernährungsweisen, auch kombiniert | `Sources/Models.swift:118` `Diet` (halal, kosher, vegetarian, vegan); `:165` `DietProfile` (mehrere wählbar), `:196` `from(dietsRaw:strictRaw:)` |
| 4 | Übliche Auslegung oder streng | `Sources/Models.swift:134` `Strictness`; `Sources/Lexicon.swift:11` `RuleValue.verdict(_:)` |
| 5 | Bis zu zwei Zusatzfotos (Rest der Liste, Siegel) | `Sources/Recipe.swift` `scanConfig()` `extraShots` |
| 6 | Drei Stufen („Keine fragliche Zutat gefunden“, „Fraglich“, „Passt nicht“) | `Sources/Rules.swift:5` `Verdict`; Texte `verdict.fits/unclear/conflicts` |
| 7 | Grund je Zutat („Weil …“) | `Sources/Rules.swift:134` `evaluate` (`reason`); `why.*`-Texte in `Localizable.strings` |
| 8 | Quelle der Einstufung (Tabelle, Packung, eigene Angabe, KI-Vermutung) | `Sources/Rules.swift:28` `Basis`; `evaluate` setzt `.table/.label/.user/.ai` |
| 9 | Urteil rechnet das iPhone, gleicher Text + Profil = gleiches Ergebnis | `Sources/Rules.swift:133` (Kommentar A9), `:225` `results`; KI liest nur: `proxy/src/recipes/halal.ts` Systemtext („READ and CLASSIFY, never to judge“) |
| 10 | Eingebaute Zutaten-Tabelle, ohne Netz | `Resources/Lexicon.json` (221 Einträge, Version 2026-12, gültig bis 2027-11); `Sources/Lexicon.swift:113` `load(bundle:)` |
| 11 | Strittige Punkte selbst entscheiden (Alkohol im Aroma, Karmin, Meeresfrüchte) | `Sources/Models.swift:144` `Topic` (alcohol, insect, shellfish), `:158` `TopicChoice`; `Sources/Rules.swift:134` `evaluate` (Abschnitt „Strittiger Punkt“) |
| 12 | Fertige Herstellerfrage zum Kopieren oder Teilen | `Sources/Rules.swift:300` `MakerQuestion`; `Sources/Views/Sheets.swift:122` `AskMakerSheet` (`ShareLink` `:157`) |
| 13 | Erinnerung nach einer Woche (bei erlaubten Mitteilungen) | `Sources/ZutatenklarApp.swift:56` `AnswerReminder` (`afterDays: 7`, `requestPermission`); Aufruf `Sources/Views/Sheets.swift:180` |
| 14 | Herstellerantwort eintragen, sofort neu abgleichen | `Sources/Views/Sheets.swift:6` `OverrideSheet`; `Sources/Views/ResultViews.swift:189` (Speichern setzt `check.overrides`); `Sources/Models.swift:272` `Override` |
| 15 | Gelesenen Text vergleichen, berichtigen, neu prüfen | `Sources/Views/Sheets.swift:71` `EditTextSheet`; `Sources/Views/ResultViews.swift:199`; Meldung `Sheets.swift:185` `ReportSheet` |
| 16 | Nachfragen zu einer Zutat, ändert Einstufung nicht | `Sources/Views/Sheets.swift:233` `AskIngredientSheet`; `Sources/Models.swift:297` `IngredientQuestion`; `proxy/src/recipes/halal-frage.ts` (Antwortfeld `answer`, „Do not change or contradict the app's rating“) |
| 17 | Lexikon mit Stand und Quelle, Suche, E-Nummern | `Sources/Views/LexiconViews.swift:5` `LexiconView`; `Sources/Lexicon.swift:189` `search`; Texte `lex.footer`, `lex.source` |
| 18 | Verlauf: Liste, Merken, Suche | `Sources/Views/ShelfView.swift:6` `ShelfView`; `Sources/Models.swift:233` `Check` (`onShelf`, `askedMakerAt`, `makerAnswered`) |
| 19 | Einkaufsliste | `Sources/Views/ShelfView.swift:214` `ShoppingListView`; `Check.onList` (`Models.swift`) |
| 20 | Teilen als Text oder Bildkarte | `Sources/Views/ResultViews.swift:107` `ShareLink` (Karte), `:431` `ShareCard`, `:111` Text; `Sources/Views/ShelfView.swift:156` `ShelfExport` |
| 21 | Kein religiöses Urteil; „Keine fragliche Zutat gefunden“ heißt nur, dass nichts dagegen spricht | Text `result.disclaimer` (Localizable.strings, DE und EN); `Sources/Rules.swift:3-4` Kommentar zu `Verdict`; `proxy/src/recipes/halal.ts` („Never write that a product is halal or kosher“) |
| 22 | Koscher: nur unpassende Zutaten und Fleisch mit Milch; Siegel belegt koscher | `Sources/Rules.swift:253-263` (`diet == .kosher`, `note.meat_dairy`); Texte `diet.kosher.sub`, `plan.kosher`, `note.kosher` |
| 23 | Siegel werden angezeigt, nicht geprüft, ändern die Stufe nicht | Texte `seal.seen`, `seal.hint`; `Sources/Views/Components.swift:80` `SealRow`; `Rules.swift` `product(...)` und `evaluate` lesen `reading.seals` nicht (Suche „seal“ in `Rules.swift` findet nur `ask.seal`, Zeile 308) |
| 24 | Nicht ganz lesbare Liste: höchstens „Fraglich“, Bitte um neues Foto | `Sources/Rules.swift:245-248` (`readable != .full` → `max(verdict, .unclear)`, `note.partial`); `Sources/Models.swift:45` `Readability` |
| 25 | Abgelaufene Tabelle gibt keine Entwarnung | `Sources/Lexicon.swift:104` `isExpired`; `Sources/Rules.swift:250-253` (Beleg für die Haltung „kein Freibrief“; im Store-Text nicht eigens genannt) |
| 26 | Tabelle: nach allgemeinem Fachwissen, ohne Gewähr; Namen/Nummern nach EU-Zusatzstoffliste | Texte `lex.footer`, `lex.source`; `APP.md` Abschnitt „Besonderheiten“; `tools/make_lexicon.py` |
| 27 | Datenschutz: Foto geht an KI-Dienst über eigenen Vermittler, wird nicht gespeichert | `Packages/PhotoCore/Sources/PhotoCore/AI/AnalysisClient.swift:121-138`; `proxy/wrangler.toml` `PROVIDER = "openai"`; `proxy/src/index.ts` (kein Speicher, kein Logging gefunden); Text `plan.data.line`, `scan.tip.3` |
| 28 | Sprache und Region gehen mit, Profil nie | `Sources/Recipe.swift` `scanConfig()` `context: { [:] }`; `AnalysisClient.swift:121`; Text `scan.consent.note`, `followup.privacy`; Test `Tests/DataSheetTests.swift` |
| 29 | Profil, Einstufungen, Verlauf, Herstellerfragen bleiben auf dem iPhone | `Sources/Models.swift:233` `Check` (SwiftData lokal), `:191-218` `DietProfile.load/save`; Text `plan.data.line` |
| 30 | Foto als JPEG, höchstens 2048 px | `Packages/PhotoCore/Sources/PhotoCore/AI/ImagePrep.swift:13-16` (`sendsFineDetail: true` in `Recipe.swift`, weil Zutatenlisten sehr klein gedruckt sind) |
| 31 | 10 Gratis-Prüfungen; Lexikon, Herstellerfragen, Regal frei | `Sources/Recipe.swift` `freeScans = 10`, `paywall.b.free`, `paywall.sub`; Sperrlogik selbst liegt im Kern (`AccessGate`) und wurde hier nicht einzeln geprüft |
| 32 | Abo, Preise vor dem Kauf sichtbar | `Sources/Recipe.swift` `SubscriptionConfig` (Jahr mit 7 Tagen gratis, Monat, kein Wochenabo); Bezahlseite im Kern (`PaywallView`) |
| 33 | Deutsch und Englisch | `project.yml` `CFBundleLocalizations: [de, en]`; `Resources/de.lproj`, `en.lproj` |

## Bewusst nicht im Store-Text

- Keine Preise (stehen in App Store Connect), keine Bewertungen, kein „Nr. 1“, keine Vergleiche mit Wettbewerbern.
- Keine Wörter „geprüft halal“, „garantiert“, „sicher“, „zertifiziert“; nichts zu Gesundheit, Verträglichkeit oder Heilung. Zu Allergien nur die eine Absage „Nicht für Allergien“ (wie im Ergebnis der App). Zutatenklar ist keine Allergen-App (Allergene sind nicht Teil des Funktionsumfangs).
- Kein „ohne Ortsangaben“ (nicht bestätigt) und kein „nicht zum Training verwendet“ im Store-Text (Zusage des KI-Dienstes).
- Keine Aussage zur Familienfreigabe, bevor Niels sie in App Store Connect einschaltet (`APP.md`).

## Hinweise für die Prüfung

- Zeilennummern in der Beleg-Tabelle sind vom 6.12.2026 und haben sich seitdem verschoben; es gelten die Namen.
- Vor dem Einreichen: Texte von je einer fachkundigen Person aus der Gemeinschaft gegenlesen lassen und kurze rechtliche Prüfung (`SOLL.md` Abschnitt 13 Nr. 9 und 10).
- Die englischen App-Texte haben offene Verbesserungsvorschläge (`docs/en-pruefung-2026-12-05.md`, z. B. „flagged“ statt „questionable“). Wenn die App-Wörter dort geändert werden, die Stufen-Namen in diesem Entwurf nachziehen.
