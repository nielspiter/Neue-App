# Bauplan gegenüber Stand 49f0c946 (`claude/gp-0356-auswahl`), nach Wirkung
Pfade unter `Apps/GainPlate/Sources/`. Alle Maße in pt bei 393 Breite; „ab“ = Abstand vom oberen Bildschirmrand. Feste Werte wo möglich durch Hauswerte ersetzen (Uniformity- und Lesbarkeitstests). Neue Texte in alle Sprachen, de und en stehen hier.

## 1. Zutaten als eigene Seite (`Views/MealResultView.swift` `itemsCard`, `foundLine`; `Views/Z2ItemAmountViews.swift`)
- „Ändern“ öffnet die Seite statt zu rollen. Foto 196 hoch, Blatt ab 168, Radius 28. Links oben Zurück 44, rechts oben weiße Pille „Zutat ergänzen“ 44 hoch (ruft `showCorrection`, nur wenn `scan.canReanalyze`, sonst weg).
- Titel 28. Zutaten nach kcal absteigend, die erste offen: Name, kcal rechts, Gramm 56 dünn, Lineal (Teilung 5 g, 17 pt je 5 g, Zeiger 3,4 breit, 34 hoch, rastet mit Haptik), Knopf „Nicht gegessen“ 44 hoch.
- Übrige Zeilen 48 hoch: Name, Gramm blau, kcal; Tipp öffnet. Tipp auf die große Zahl öffnet die Zifferneingabe. „Weniger / Passt / Mehr“ und Haken links entfallen.
- Fest unten: Fläche 146 hoch, darüber Verlauf 36, damit die nächste Zeile sichtbar ausläuft; „Zusammen“ mit Summe, „Übernehmen“. Rechnung bleibt `gramEdits`, `excluded`.
- `accessibilityAdjustableAction`; größte Schrift: Plus und Minus statt Lineal.

| de | en |
|---|---|
| Stimmen die Mengen? | Are the amounts right? |
| Zutat ergänzen | Add ingredient |
| Nicht gegessen | Didn’t eat this |
| Zusammen / Übernehmen | Total / Apply |

## 2. Ergebnis (`Views/MealResultView.swift`)
- Blatt ab 270, Teller 164 ab 200 rechts. Reihenfolge links ab 292: Name 24, „ca. 600 kcal“ 64, Spanne 15 grau, „ca. 38 g Eiweiß“ 20 halbfett in **eigener Zeile**, 28 Abstand, Ölfrage 17 mit vier Knöpfen 46 hoch, 22 Abstand, zwei Zeilen je 50.
- Zeile 1 „Alles gegessen“ + „Ändern“ öffnet Auswahl Alles, Drei Viertel, Hälfte, Andere (vorhandene Schlüssel `gp374.eaten.*`, Rechnung gleich). Danach steht dort „Drei Viertel gegessen“ usw.
- Zeile 2 nennt die drei kalorienreichsten Zutaten + „Ändern“ (Punkt 1). Der Satz „Deine Antwort macht die Spanne enger“ entfällt.

| Schlüssel | de | en |
|---|---|---|
| `fat.question` | War mehr Öl drin, als man sieht? | Was there more oil than you can see? |
| neu | Alles gegessen | Ate all of it |
| neu | %1$@, %2$@, %3$@ und %4$d mehr | %1$@, %2$@, %3$@ and %4$d more |
| `gp374.result.after` | Danach fehlen noch %@ kcal bis zum Zielbereich. | After this, %@ kcal to your target range. |

## 3. Gewicht als Weg zum Ziel (`Views/Z2ProgressPlate.swift` `Z2WeightHeadline`)
- **So rechnet die App:** `NewProgressSummary.targetMonth` = Monat von `GainPlan.goalDate` = `startDate` + aufgerundete Wochen aus (`targetWeight` − `startWeight`) / `weeklyGainKg`. Das ist der Plan, nicht der Verlauf. Rechnung nicht ändern.
- Grafik 250 hoch. Durchgezogen: Wiegungen bis heute, 3,5 breit. Gepunktet: Plan-Weg von heute bis `goalDate` (`Z2PlanCourse.sollKg`, dieselbe Quelle wie `Z2ProgressTen.planLine`). Weicht das Gewicht um mehr als `Z2PlanCourse.onPlanKg` ab, beginnen die Punkte sichtbar über oder unter dem heutigen Punkt; nicht verbiegen. 16 Abstand zum heutigen Punkt, 11 zum Zielkreis.
- Achse nach echter Zeit: Startmonat, „Heute“, Zielmonat mit Jahr. Liegt „Heute“ näher als 60 am Rand, die Randbeschriftung weglassen. „64,6 kg“ 13 am Anfang, heutiges Gewicht 22, „Ziel 74 kg“ 17.
- `Z2WeightHeadline` bekommt dafür den Plan übergeben. Satz und Punkte nur mit `ProtectionGate.showsNumbers(.forecast, gate)`, `data.targetMonth` und `goalDate` nach heute; sonst heutige Kurve ohne Satz. „noch … bis …“ (`gp375.weight.left`) entfällt nur, wenn der Satz steht.

| de | en |
|---|---|
| Nach deinem Plan bist du im %@ am Ziel. | Your plan gets you to your goal in %@. |

(%@ = Monat mit Jahr, `.dateTime.month(.wide).year()`.)

## 4. Heute (`Views/NewTodayView.swift` `weekStrip`, `Views/Z2IntakeCard.swift`, `Views/Z2PlateRing.swift`, `Z2Intake.swift`)
- Kopf ab 56. Wochenleiste ab 107, 64 hoch: Wochentag 13, Tag 17, Zeichen 15; heute Fläche `accentSoft`, Radius 16, blauer Punkt. Keine Miniteller.
- Zahl 64 ab 183, Satz 15. Teller 232 ab 295, links 93. „Zielbereich“ 15 grün links ab 297, Spanne 13 darunter, Linie 1,2 grün von x 104 bis 155 zum Bogen. Fremdsprache breiter als 70: Linie kürzen, bei weniger als 12 weglassen.
- Bogen: Umriss, solange offen; ab Untergrenze voller grüner Ring, 0,4 s von dort herum wachsend; bei „Bewegung reduzieren“ sofort.
- Nährwerte ab 548, „Gegessen“ ab 622, Zeilen 50, Bild 40, Einheit „kcal“ grau hinter jeder Zahl. Die dritte Zeile muss angeschnitten über der Leiste erscheinen.
- `Z2Intake.sentence`: Zusatz „auch beim Eiweiß“ nur, wenn gegessenes plus geplantes Eiweiß das Ziel erreicht, das Gegessene allein noch nicht, und Eiweißzahlen gezeigt werden dürfen. Dafür `planned` um Eiweiß ergänzen. Keine Meldung bei Fett oder Kohlenhydraten.

| Schlüssel (dinner; breakfast, lunch, snack gleich) | de | en |
|---|---|---|
| `gp374.planned.reaches.dinner` | Dein geplantes Abendessen reicht dafür. | Your planned dinner covers it. |
| neu `….dinner.protein` | Dein geplantes Abendessen reicht, auch beim Eiweiß. | Your planned dinner covers it, protein too. |

## 5. Fortschritt unten auf einen Maßstab (`Views/NewProgressView.swift` `auswahlContent`)
- Aus der ab Werk gezeigten Seite nehmen: `Z2EarlierWeeks`, `Z2GoalRangeSummaryCard`, `Z2KcalBandWeekCard`, `Z2MonthLevelsCard`, `Z2MeasureStripsCard`.
- Neu `Z2DaysInBand` (Daten aus `plateDays`): 190 hoch plus Beschriftung, Band `Z2PlateTone.goal` Radius 10 mit den Grenzwerten rechts, Punkte 11 grün an der **echten** Höhe, Zeichen 14 mit 2 breitem Stiel darüber und darunter, mindestens 13 vom Band. Achse aus den Daten, mindestens Zielbereich ± 220 kcal. Wochen: „vorletzte Woche“, „letzte Woche“, „diese Woche“ / „two weeks ago“, „last week“, „this week“.
- Darunter Zeilen 54: Gegessen, Verbraucht geschätzt, Bleibt für den Aufbau (bei Minus „Fehlt für den Aufbau“, bei anderem Ziel „Unterschied“) / Eaten, Burned (estimate), Left for building, Short for building, Difference. Abgesetzt BMI mit Weg zu „Was der BMI sagt“.
- Fotos, Wochen-Abgleich, alle Wiegungen, „Alle Zahlen“ und weitere Bereiche bleiben darunter. Zielbereich ändern bleibt über den Plan erreichbar: vor dem Entfernen prüfen.
- Miniteller 46: höchstens drei Stücke (größte Mahlzeiten, auf die Tagessumme gestreckt), Fuge 1,1. Laufender Tag unverändert.

## 6. Bezahlseite (Kern `Paywall/PaywallView.swift` `briefPage`, Texte)
- Foto 164 × 182 ab 112, Teller 224 ab 74, Stück 27 herausgezogen. Titel 26 ab 326, Karten 92 hoch ab 418, 11 Abstand, Zeitleiste ab 546.
- Über dem Knopf kein Text. Darunter ein Block, 13: „Danach 29,99 € im Jahr, bis du kündigst: jederzeit im App Store, spätestens 24 Stunden vor Ablauf. Suche, Strichcode und Tagebuch bleiben gratis.“ / „Then €29.99 a year until you cancel: any time in the App Store, at least 24 hours before it renews. Search, barcode and diary stay free.“
- Unterzeile „5 Schätzungen am Tag im Test, 8 im Abo“ / „5 estimates a day in the trial, 8 with the subscription“ (`PremiumRules`). Bei „Monatlich“ wechseln Preis und Zeitraum überall mit. Rechtlich gegenlesen.

## 7. Größte Schrift (`Z2IntakeCard`, `NewTodayView.largeTypeRows`)
- Reihenfolge: Heute, 890, „kcal bis zum Zielbereich“, Teller 286 mittig **ohne Wörter**, „Zielbereich“ grün mit Spanne, Satz, Gegessen, Geplant, Nährwerte, Deine Woche. Alles 53, Titel 60, Zahl 104. Bilder in der Liste 92.
- „Deine Woche“ ersetzt hier die Wochenleiste: je Tag „Mo 14“, Zeichen 44 rechts, darunter Zustand als Wort.
- „Zielbereich“ ragt am ersten Bildschirm angeschnitten über die Leiste. Reicht der Platz nicht, Teller verkleinern.

## 8. Einstieg (`Views/FirstStartViews.swift`)
- Teller 327 ab 112, voll und mit grünem Ring (Beispieltag 3.000 kcal). Titel 36 ab 468. Unter „Loslegen“ der Link 16, 44 hoch; oben rechts entfällt er.

| Schlüssel | de | en |
|---|---|---|
| Text | Fotografiere dein Essen, jede Mahlzeit wird ein Stück. Reicht es für den Muskelaufbau, wird der Rand grün. | Take a photo of your food and each meal becomes a slice. Once it’s enough to build muscle, the rim turns green. |
| `own4.start.restore` | Ich habe eine Sicherung | I have a backup |
| `gp374.welcome.price` | Fotos schätzen: 14 Tage gratis, danach ein Abo, bis du kündigst. Suche und Strichcode bleiben immer gratis. | Photo estimates: 14 days free, then a subscription until you cancel. Search and barcode always stay free. |

Bei anderem Ziel als Aufbau ist vor dem Fragebogen nichts bekannt; der Satz bleibt. Preistext rechtlich gegenlesen.

## 9. Kamera (Kern `Capture/CaptureView.swift` per Einstellung, `Recipe.swift` `tips`)
- Kreis 356. Hinweis im Sucher neu: „Ganzer Teller in den Kreis“ / „Fit the whole plate in the circle“. `scan.tip.anchor` bleibt für die Ratgeberseite; Test `GainPlanTests` Zeile 1209 prüfen.
- Auslöser 18 tiefer. `gp375.camera.short`: „Dein Foto und dein Restbedarf für heute gehen über unseren Vermittler an %@.“ / „Your photo and what you still need today go through our relay server to %@.“ Mit Einheitssatz zum Datenschutz und Texttests abgleichen.

## 10. Beispieldaten (nur Bildschirmfotos; Zahlen in `daten.md`)
- `ScreenshotPlateDay.swift` `platePlan`: **`plan.weeklyGainKg = 0.2` setzen.** Heute gilt dort 0,3 aus dem Fragebogen; damit stünde im Bild April 2027, obwohl das Beispielgewicht nur 0,2 kg je Woche steigt. 0,2 passt auch zu den 230 kcal Überschuss.
- Nährwerte von Haferbrei, Toast und Nudeln ändern, Skyr durch Kichererbsen-Curry (`demo-curry`, 200 kcal, 9 / 30 / 5) ersetzen.
- `platePast` auf die Tagessummen skalieren (`scaled(to:)`), Tests `Z2Gp0374EntwurfTests` Zeilen 217 bis 230 anpassen (Gericht hat dann nicht mehr überall gleiche kcal).
- `DemoMeal.json`: acht Zutaten; Eiweiß / Kohlenhydrate / Fett: Tofu 27/4/20, Soße und Öl 2/6/15, Brokkoli 3/5/0, Blumenkohl 2/4/0, Pilze 2/2/0, Paprika 1/3/0, Zucchini 1/2/0, Zwiebeln 0/4/0 = 38/30/35. Texte `gp374.demo.*` für Pilze, Paprika, Zwiebeln ergänzen (mushrooms, bell pepper, onions).
- `demo-oats.jpg` durch `arbeit/fotos/demo-oats.jpg` ersetzen, Bearbeitung in `LIZENZEN.md` nennen.

## Nachtrag nach Runde 2 (geht den Punkten oben vor)
- Einstieg: „Kalorien per Foto: 14 Tage gratis, danach Abo, bis du kündigst.“
- Kamera: Zeile „Lebensmittel suchen“ unter dem Auslöser (vorhandener Haken `alternateEntry`, kein Umbau im Kern).
- Zutaten: Knopf „Diese Zutat nicht gegessen“; unter dem Titel „8 Zutaten erkannt“.
- Bezahlseite: Unterzeile „Jedes Foto wird ein Stück auf deinem Teller.“ (Muskelaufbau nicht als Kaufgrund, Hausregel). Tagesgrenzen klein beim Gratis-Satz. Verlängerungssatz bleibt unter dem Testweg über dem Knopf: so macht es der Kern, nichts wird versteckt.
- Größte Schrift: Heute, Zahl, Teller, Zielbereich, Satz mit Strichzeichen des Geplanten, Nährwerte untereinander, Gegessen mit Summe, Geplant, Deine Woche.
- Heute: 20 bis 28 Luft über der Zahl, Linie bis an den Bogen (x 104 bis 173).
- Bewusst gelassen: „Vermittler“ (dasselbe Wort wie in der Zustimmung), dieselbe Tofu-Pfanne (ein durchgehender Beispieltag).
