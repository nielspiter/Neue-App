# GainPlate: alle gespeicherten Werte (Stand `origin/claude/gp-0343-buendel2` @ 7031664, 10.12.2026)

Grundlage: `git archive` des Stands, Suche nach `forKey:`, `@AppStorage(`, `…Key = "…"`, App-Gruppe, `@Model`, Dateipfade,
Keychain; Kern `Packages/PhotoCore` desselben Stands. Zusätzlich `origin/claude/gp-0341-zunehmen` (nur `gp.preview.*`).
Pfade relativ zu `Apps/GainPlate/`. „Def.“ = Zeile der Schlüssel-Konstante; Schreibstelle nur genannt, wenn sie woanders liegt.

**Löschweg** = `AppDataScreen.deleteAllData` (`Sources/Views/AppDataScreen.swift:174-240`), aufgerufen aus
`AppDataScreen.deleteAll` (:165) und `NewProfileView.deleteEverything` (`Sources/Views/NewProfileView.swift:596`); danach
immer `core.resetOnboarding()` (Kern `Shell/CoreServices.swift:202`: `OnboardingStore.reset`, `ResultCache.clear`, `AIConsent.withdraw`).
Er löscht: alle 13 SwiftData-Arten (`GainPlateStore.deleteAll`, `Backup.swift:23`), eine feste Schlüsselliste `storedKeys` (:191-233),
`gain.reminders.meals/.weight` (:235), `gain.plan` (über `planStore.plan = nil`, :236 → `Plan.swift:306`), `core.badges` (`badges.reset`),
Helfer: `TimeSuggestions.resetHidden`, `WatchLink.clear` (+ `WatchVoiceInbox`, `WatchWaterLog`), `RestoreNotice.clear`,
`GainWidgetValues.clear`/`GainWidget.clearExtras`/`WidgetActionStore.clear` (App-Gruppe), `ProgressPhotoFiles.removeAll`,
`PendingStore.removeAll`, `DepthTestLog.clear`. **Kein Präfix-Löschen** – nur, was namentlich in der Liste steht.

**Sicherung** = `BackupSettings` (`Sources/Backup.swift:665-689`): alle Schlüssel mit Präfix `gain.` außer `gain.watch.` und
`gain.widget.`, dazu genau `core.stage`, `core.onboarding.answers`, `core.onboarding.index`, `core.badges`. Alles andere
(`gp.*`, `gp131.*`, `gp175.*`, `z2.*`, `ns.*`, `gainplate.*`, `newSurface`, `surfaceStage2`) kommt **nicht** mit.
`restore` (:681) löscht vorher nur Schlüssel, die `includes` erfüllt → fremde `gp.*`-Reste des Zielgeräts bleiben stehen.
Modelle: alle 13 Arten (`BackupArchive.collect`, :705-726), Fortschrittsfotos als Bytes.

Zeichen: ✅ ja · ❌ nein · ⚠️ = falsch, siehe „Fehlt“.

## Nachtrag 10.12.2026 (Stand `claude/gp-0350-verlauf`, GP-0350 und GP-0350c)

Die Tabellen unten zeigen den Stand **vor** GP-0344. Seitdem kommen die Sollbereich-Werte mit der Sicherung
(`Z2TargetRange.userKeys` → `BackupSettings.extraKeys`, `Sources/Backup.swift` ab Zeile 675). Darum gilt jetzt:

| Schlüssel | Inhalt | Löschen | Sicherung | Warum |
|---|---|---|---|---|
| gp.rangeBrakeTarget | kcal-Ziel der Schutz-Bremse | ✅ | **✅ ja, ist in der Sicherung** | Gehört zum gesicherten Plan. Die Zeile in Abschnitt 6 mit „❌“ war der alte Stand und ist berichtigt. |
| gp.z2.dayTargets | Tagesziel je vergangenem Tag (bei Sollbereich an und aus), dazu je Tag: ob die Schutz-Bremse das Ziel angehoben hatte, und seit GP-0350c auch Eiweiß, Kohlenhydrate und Fett des Tages | ✅ | **✅ ja** | Ein vergangener Tag wird an SEINEM Ziel gemessen. Die Bremse je Tag muss mit: sie folgt aus Ziel und Untergrenze. Ohne sie würde ein eingelesener Tag, an dem die Bremse das Ziel angehoben hatte, fälschlich als „über“ gewertet. Ältere Einträge ohne Nährwerte werden weiter gelesen; dann gilt für die Nährwerte der heutige Plan. |
| gp.z2.protectionDays | Liste der Tage (mit Datum), an denen der Schutzfall galt | ✅ | **❌ nein** | Empfindlich: ein Verlauf „an diesen Tagen galt der Schutz“. Bleibt nur auf diesem iPhone. Folge: nach dem Einlesen auf einem anderen iPhone zählen frühere Schutztage dort wieder wie andere Tage. |
| gain.z2.protectionDays | alter Name derselben Liste (bis GP-0349) | ✅ | **❌ nein** (ausdrücklich ausgenommen, `BackupSettings.excludedKeys`) | Wird beim ersten Lesen in den neuen Namen übernommen und gelöscht; auch beim Einlesen einer alten Sicherung nie übernommen. |

Kurz: Die Bremse (heute und je Tag) und das Tagesziel je Tag sind in der Sicherung. Nicht in der Sicherung ist nur die
Liste der Schutztage mit Datum. Ein Test prüft das (`Tests/BackupTests.swift`, `testBrakeAndDayTargetsComeAlongProtectionDaysStay`).

## 1. SwiftData (ein Speicher, `GainPlateApp.swift:68`, `.modelContainer(for: GainPlateStore.modelTypes)`)

| Art | Def. | Inhalt | Löschen | Sicherung |
|---|---|---|---|---|
| Meal | Sources/Models.swift:7 | Mahlzeiten/Einträge (inkl. Fotos-Vorschau, Posten, Mikros) | ✅ | ✅ |
| WeightEntry | Models.swift:246 | Wiegungen | ✅ | ✅ |
| BodyMeasure | Models.swift:454 | Körpermaße | ✅ | ✅ |
| ProgressPhoto | ProgressPhotos.swift:7 | Verweis auf Fortschrittsfoto-Datei | ✅ | ✅ (mit Bild-Bytes) |
| OwnDish | OwnDish.swift:7 | eigene Gerichte | ✅ | ✅ |
| FavoriteMeal | Favorites.swift:8 | Favoriten | ✅ | ✅ |
| BodyFatEntry | BodyData.swift:11 | Körperfett | ✅ | ✅ |
| CycleDay | BodyData.swift:45 | Zyklustage | ✅ | ✅ |
| OwnFood | Library.swift:10 | eigene Lebensmittel | ✅ | ✅ |
| PlannedMeal | DiaryPlanning.swift:117 | geplante Mahlzeiten | ✅ | ✅ |
| ReplacedMeal | Booking.swift:384 | durch Tagessumme ersetzte Einträge | ✅ | ✅ |
| ProductCorrection | ProductCorrection.swift:12 | Strichcode-Korrekturen | ✅ | ✅ (nur mit Strichcode) |
| ExerciseEntry | Exercise.swift:16 | Bewegung | ✅ | ✅ |

Vollständig; `BackupTests.testAllModelKindsAndFieldsAreCovered` wacht darüber.

## 2. Dateien

| Ort | Def. | Inhalt | Löschen | Sicherung | Bemerkung |
|---|---|---|---|---|---|
| AppSupport/ProgressPhotos/*.jpg | ProgressPhotos.swift:85-107 | Fortschrittsfotos | ✅ | ✅ | |
| AppSupport/PendingMeals/<id>/{n.jpg,meta.json} | PendingStore.swift:26-45 | Fotos/Auswertungen, die noch auf „Heute“ warten | ✅ | ❌ | richtig so (vorläufig) |
| AppSupport/gain-depth-test.json | DepthTestLog.swift:129-144 | Testprotokoll Tiefensensor | ✅ | ❌ | Testdaten, richtig |
| AppSupport/PhotoCoreResults/ (Kern) | Kern AI/ResultCache.swift:13 | zwischengespeicherte KI-Antworten | ✅ (resetOnboarding) | ❌ | richtig |
| tmp/GainPlate-JJJJ-MM-TT.gainplate-backup | Views/BackupViews.swift:113 | verschlüsselte Sicherung | ❌ | – | ⚠️ |
| tmp/<export>.csv | Export.swift:117 | **lesbarer** CSV-Export | ❌ | – | ⚠️ Klartext-Gesundheitsdaten |
| tmp/<Arztbericht>.pdf | DoctorReport.swift:155 | Arztbericht PDF | ❌ | – | ⚠️ Klartext |
| tmp/<Zusammenfassung>.pdf | SummaryReport.swift:208 | Zeitraum-Bericht PDF | ❌ | – | ⚠️ Klartext |
| tmp/<eigenes Lebensmittel>-Datei | Views/OwnFoodsScreen.swift:431 | geteiltes eigenes Lebensmittel | ❌ | – | ⚠️ |
| tmp/gainplate-tiefe-test.csv | DepthTestLog.swift:206 | Test-CSV | ❌ | – | ⚠️ |
| SwiftData-Datei (default.store) | – | s. Abschnitt 1 | Inhalt ✅ | ✅ | |

## 3. Keychain (nur Kern, `Packages/PhotoCore/Sources/PhotoCore/Access/`)

| Schlüssel | Def. | Inhalt | Löschen | Sicherung | Bemerkung |
|---|---|---|---|---|---|
| free-scans-used | Purchases.swift:209/223 | verbrauchte Gratis-Auswertungen | ❌ | ❌ | richtig (Schutz gegen Zurücksetzen) |
| device-id | Keychain.swift:45-47 | Gerätekennung für den Proxy | ❌ | ❌ | richtig |
| pack-credits, pack-credited-ids | Purchases.swift:56-75 | Paket-Guthaben (GainPlate nutzt Abo) | ❌ | ❌ | richtig |

## 4. UserDefaults – Kern (`core.*`, Standard-Ablage)

| Schlüssel | Def. (Kern) | Inhalt | Löschen | Sicherung | Bemerkung |
|---|---|---|---|---|---|
| core.stage | Onboarding/OnboardingModel.swift:137 | Startstufe | ✅ | ✅ | |
| core.onboarding.answers | OnboardingModel.swift:107 | Fragebogen-Antworten (Gewicht, Größe …) | ✅ | ✅ | |
| core.onboarding.index | OnboardingModel.swift:126 | Fragebogen-Seite | ✅ | ✅ | |
| core.badges | Gamification/Gamification.swift:55 | Abzeichen | ✅ | ✅ | |
| core.aiConsent.service | Safety/AIConsent.swift:6 | Zustimmung KI | ✅ | ❌ | richtig (je Gerät neu) |
| core.devUnlock | Access/Purchases.swift:29/182 | Entwickler-Freischaltung | ❌ | ❌ | richtig |
| core.positiveMoments | Shell/CoreServices.swift:22/55 | Zähler für Bewertungsfrage | ❌ | ❌ | ok |
| core.firstOfferShown | CoreServices.swift:83 | Erstangebot gezeigt | ❌ | ❌ | ok (Bezahlseite nicht erneut aufdrängen) |
| core.reviewAskedVersion | CoreServices.swift:105 | Bewertungsfrage je Fassung | ❌ | ❌ | ok |
| core.snapshot.updatedAt | PhotoCoreShared/SharedSnapshot.swift:70 | App-Gruppe: Zeitstempel Widget-Werte | (wird beim Leeren neu gesetzt) | ❌ | ok |

## 5. UserDefaults – App, Präfix `gain.` (Standard-Ablage; alle ✅ Sicherung, sofern nicht anders vermerkt)

Gelöscht ✅ (über `storedKeys` bzw. Helfer), gesichert ✅:

| Schlüssel | Def. | Inhalt |
|---|---|---|
| gain.plan | Plan.swift:252 | Plan (Ziel, kcal, Tempo …) |
| gain.goal.history | GoalHistory.swift:49 | Zielverlauf |
| gain.plan.effort/.cheap/.same/.seed | WeekPlan.swift:546-549 | Wochenplan-Optionen |
| gain.week.swaps, gain.shopping.checked | Views/WeekPlanView.swift:14-16 | Wochenplan-Tausch, Einkaufshäkchen |
| gain.weeklyCheck.last, gain.weeklyCheck.settings | WeeklyCheck.swift:227, WeeklyCheckSettings.swift:37 | Wochen-Abgleich (auch von Z2Recalculate.swift:204 geschrieben) |
| gain.expenditure.settings | Expenditure.swift:183 | Verbrauchs-Einstellungen |
| gain.exclusions, gain.food.dislikes | FoodExclusion.swift:13/85 | Ausschlüsse, Abneigungen |
| gain.dayComplete | DayCompleteness.swift:8 | „Tag vollständig?“-Antworten |
| gain.dayNotes | DiaryPlanning.swift:378 | Tagesnotizen |
| gain.ideas.paused/.skipDay | TodayIdeas.swift:10-12 | Ideen-Karte |
| gain.body.trackedMeasures, gain.cycle.enabled | BodyData.swift:77/94 | Körpermaß-Wahl, Zyklus an |
| gain.health.* (readSteps, readActiveEnergy, readWeight, readBodyFat, writeNutrition, writeWeight, writtenDays, writtenWeights, lastSync, readWorkouts, readNutrition, workoutIDs, nutritionDays, offerDismissed) | HealthSync.swift:14-25, HealthImport.swift:20-25, Views/HealthViews.swift:81 | Health-Schalter und Abgleich-Merker |
| gain.units.mass/.length/.energy | Units.swift:15-17 | Einheiten |
| gain.lose.health/.ended/.fastRaise | GoalModes.swift:79, Views/LoseViews.swift:87/160 | Abnehmen-Abfrage/Hinweise |
| gain.p9.notice, gain.p9.notice.belowCurrentShown | P9Protection.swift:353/383 | Schutz-Meldung |
| gain.help.diaryTip/.planTip, gain.reminders.asked | DiaryPlanning.swift:409-416 | Hinweise gesehen |
| gain.p1.extraPhotos/.mic/.plateFirst/.pinnedUnits/.barStyle, gain.p1.pieceWeights | P1Entry.swift:11-19/132 | Eintrags-Einstellungen, Stückgewichte |
| gain.diary.strip/.hand/.showThumbs/.showOrigin/.showProtein | DiaryPlanning.swift:430-440 | Tagebuch-Darstellung (Teil 1) |
| gain.fewNumbers, gain.balance.on, gain.badges.on, gain.lockScreen.numbers | ProtectionGate.swift:198-205 | Schutz-Schalter |
| gain.diary.slots | Booking.swift:22 | Mahlzeitenplätze |
| gain.nutrients.targets/.targetHistory/.pinned/.alcoholField/.alcoholShown | Nutrients.swift:349-458 | Nährstoffziele, Verlauf, Anheften |
| gain.start.chosen | FirstStart.swift:16 | Wahl im Willkommen |
| gain.profile.name | PlanOptions.swift:149 | Profilname |
| gain.steps.average/.averageDate | PlanOptions.swift:88-89 | gemerkter Schritte-Schnitt |
| gain.water.on/.goalOn/.goal/.glassMl/.log, gain.steps.goalOn/.goal/.manual | Everyday.swift:12-19 | Wasser, Schritte |
| gain.depth.enabled, gain.depthTest.mode | DepthSensor.swift:12, DepthTestLog.swift:55 | Tiefensensor (Test) |
| gain.feedback.entries | EstimateFeedback.swift:17 | Rückmeldungen zu Schätzungen |
| gain.reminders.lunchMinutes/.dinnerMinutes/.weighDay/.weighHour/.pausedUntil | ReminderTimes.swift:7-11 | Erinnerungszeiten |
| gain.reminders.meals/.weight | ProtectionGate.swift:207, Views/AppDataScreen.swift:15-16 | Erinnerungen an |
| gain.appetite.entries | AppetiteTimes.swift:15 | Appetit-Zeiten |
| gain.rollover.on/.amounts | Rollover.swift:19-20 | kcal-Übertrag |
| gain.mealGoals.on/.kcal/.protein | MealGoals.swift:71-73 | Ziele je Mahlzeit |
| gain.p5.tiles/.tiles.on, gain.p5.weeklyReport.on/.weekday/.hour | TodayTiles.swift:74-76, WeeklyDigest.swift:13-15 | Kacheln, Wochenbericht |
| gain.suggest.hidden | Library.swift:445 | ausgeblendete Zeitvorschläge (TimeSuggestions.resetHidden) |
| gain.p7.voiceInbox, gain.p7.watchWaterIDs/.watchWaterDay | P7DeviceLink.swift:20/78-79 | Uhr-Diktate, Uhr-Gläser (WatchLink.clear) |

Gelöscht ✅, Sicherung ❌ (bewusst ausgenommen): `gain.watch.queue`, `gain.watch.handled` (WatchLink.swift:16-17) – Uhr-Warteschlange.

**Nicht gelöscht ❌, aber gesichert ✅** (→ „Fehlt“ A):

| Schlüssel | Def. / Schreibstelle | Inhalt |
|---|---|---|
| gain.diary.view/.startHour/.endHour/.timestamps/.hourSums/.noNegative | DiaryRules.swift:15-20 (`@AppStorage` u. a. Views/DiaryView.swift:18) | Tagebuch-Darstellung (Teil 2) |
| gain.todayLayout | TodayDashboard.swift:144 (Views/TodayCustomizeSheet.swift:11) | Aufbau „Heute“ |
| gain.streaks.shown, gain.bodyPhotos.shown | TodayStructure.swift:311-313 (Views/ProgressAreas.swift:1029/1153) | Serie / Körperfotos zeigen |
| gain.insights.range | Views/InsightDetailView.swift:16, Views/NutrientViews.swift:519 | gewählter Zeitraum Auswertung |
| gain.nutrients.knownOnly | Views/NutrientViews.swift:58 | nur bekannte Nährstoffe |
| gain.log.lastTab | Views/QuickAddView.swift:55 (`LogTab.lastKey`) | zuletzt benutzter Eintrage-Reiter |
| gain.today.showRemaining | Views/TodayDayCard.swift:23, Views/MyWeekView.swift:15 | „übrig“ statt „gegessen“ |
| gain.premium.estimateCount/.estimateDay | PremiumRules.swift:202-203 (Schreiben :220-221) | Tageszähler Schätzungen (Gratis-Grenze) |
| gain.premium.inTrial | PremiumRules.swift:177 (Schreiben :189) | StoreKit: im Probe-Abo |

App-Gruppe `group.com.nielspiter.gainplate` (nicht Standard-Ablage → nie in der Sicherung, richtig so):
`gain.kcalTarget/.kcalEaten/.kcalLow/.kcalHigh/.protein/.proteinTarget/.proteinLow/.proteinHigh/.hasEstimates`,
`gain.kcalTarget.wd1…7`, `gain.proteinTarget.wd1…7` (Shared/WidgetValues.swift:13-21) – ✅ gelöscht (`GainWidgetValues.clear`);
`gain.widget.calm/.week/.numberFree/.lockNumbers/.mealCount/.mealCountDay` (Shared/WidgetExtras.swift:13-22) – ✅ (`clearExtras`);
`gain.widget.p7.queue/.lastMeal/.waterOn/.glasses/.glassesDay` (Shared/P7WidgetActions.swift:67-74) – ✅ (`WidgetActionStore.clear`).
Auf der Uhr (eigene Ablage, vom iPhone-Löschen nicht erreicht): `gain.watch.snapshot` (WatchShared/WatchSnapshot.swift:15,
Watch/WatchStore.swift:81), `gain.watch.p7.sentWater` (Watch/WatchStore.swift:17). Nur Tageswerte; Bemerkung, kein Handlungsbedarf
(ob die Uhr nach dem Löschen einen leeren Stand bekommt, nicht geprüft).
Keine Ablage, nur Namen: `gain.lunch`, `gain.dinner`, `gain.weight`, `gain.p5.weeklyReport` (Mitteilungs-IDs), `gain.watch.entry`/`.didReceive` (Nachrichten).

## 6. UserDefaults – App, andere Präfixe (alle **nicht** in der Sicherung)

| Schlüssel | Def. | wo geschrieben | Inhalt | Löschen | Sicherung |
|---|---|---|---|---|---|
| gainplate.p8.basicsSeen / .healthAsked | BasicsLessons.swift:10-12 | P8Start | Grundlagen gesehen, Health gefragt | ✅ | ❌ |
| gainplate.z2.startNameAsked | Z2StartFlow.swift:26 | Start | Name gefragt | ✅ | ❌ |
| gainplate.z2.startPacePlan | Z2StartFlow.swift:64 | Start | Tempo-Schritt erledigt | ✅ | ❌ |
| gainplate.restore.notice / .done | FirstStart.swift:124-130 | nach Wiederherstellen | Meldung „wiederhergestellt“ | ✅ | ❌ (richtig, gerätebezogen) |
| z2.photoPrivacySeen | Z2PhotoPrivacy.swift:9 | :32 | Foto-Hinweisseite gesehen | ✅ | ❌ |
| ns.barcodeIntroSeen / ns.photoIntroSeen | NewSurface.swift:54/57 | Einweisungen | Einweisung gesehen | ✅ | ❌ |
| ns.kcalShowsEaten | NewSurface.swift:55 | Heute | **Nutzer-Wahl** gegessen/übrig | ✅ | ❌ ⚠️ |
| ns.todayMoreOpen | Z2TodayOneCard.swift:10 | :32 | „Mehr“ aufgeklappt | ✅ | ❌ |
| **z2.appearance** | Z2Appearance.swift:13 | :26, :54, :72 | Hell/Dunkel/System (Nutzer-Wahl) | ❌ ⚠️ | ❌ ⚠️ |
| **z2.liveActivity** | Z2LiveActivity.swift:11 | :63, :110 | Live-Aktivität an (Nutzer-Wahl) | ❌ ⚠️ | ❌ ⚠️ |
| **gp175.streak.hidden** | Z2StreakSwitch.swift:10 | Views/TodayCustomizeSheet.swift:13, NewTodayView.swift:44, Z2StreakViews.swift:52 | Serie ausgeblendet | ❌ ⚠️ | ❌ ⚠️ |
| **gp131.entry.unit** | Views/Z2EntryAmountSection.swift:13 | dort (`@AppStorage`) | gemerkte Mengen-Einheit | ❌ ⚠️ | ❌ ⚠️ |
| **gp131.portion.mode** | Views/Z2SearchExtrasViews.swift:11 | dort | Stückzahl-Art (Bruch/Dezimal) | ❌ ⚠️ | ❌ ⚠️ |
| **gp.recalcReferenceKg** | Z2TargetRange.swift:354 | Z2Recalculate.swift:208 | Gewicht der letzten Neu-Berechnung (Gesundheitswert) | ❌ ⚠️ | ❌ ⚠️ |
| **gp.recalcReferenceDate** | Z2TargetRange.swift:377 | Z2Recalculate.swift:209 | Datum dazu | ❌ ⚠️ | ❌ ⚠️ |
| **gp.rangeBrakeTarget** | Z2TargetRange.swift:538 | :541 (über Views/P9ProtectionViews.swift:67, Views/LoseViews.swift:67, `noteWeeklyResult`); gelöscht :545 / Z2Recalculate.swift:212 | kcal-Ziel der Schutz-Bremse | ✅ seit GP-0344 | ✅ seit GP-0344 (siehe Nachtrag oben; die beiden ⚠️ von damals gelten nicht mehr) |
| **gp.rangeTargetSynced** | Z2TargetRange.swift:463 | Views/NewTodayView.swift:48 | einmalige Angleichung erledigt | ❌ ⚠️ | ❌ ⚠️ |
| **gp.rangeTargetSyncNote** | Z2TargetRange.swift:477 | Views/NewTodayView.swift:50 | Meldung „angepasst“ steht an | ❌ ⚠️ | ❌ |
| **gp.rangeHistory** | Z2Recalculate.swift:222 | :257 (`Z2RangeHistory.record`, aufgerufen :214) | Sollbereich mit Datum (bis 200) | ❌ ⚠️ | ❌ ⚠️ |
| **gp.range.{lose,hold,gain}.lower/.upper** | Z2TargetRange.swift:172-190 | Views/Z2GoalRangeView.swift:168/187, Views/Z2RecalculateView.swift:285 | eigene Bereichsgrenzen | ❌ ⚠️ | ❌ ⚠️ |
| gp.rangeIntroSeen | Views/Z2RangeViews.swift:235 | Views/NewTodayView.swift:46 | Hinweis gesehen | ❌ ⚠️ | ❌ |
| gp.targetRangeOn | Z2TargetRange.swift:199 | Views/Z2PreviewPage.swift:24 | Vorschau-Schalter Sollbereich | ❌ | ❌ |
| gp.look | Design/SurfaceStyle.swift:433 | Z2PreviewPage.swift:25 | Vorschau: Aussehen | ❌ | ❌ |
| gp.profilePlanCard / gp.profileFlat | Views/Z2ProfilePlanCard.swift:8/28 | Z2PreviewPage.swift:26-27 | Vorschau-Schalter Profil | ❌ | ❌ |
| gp.balanceVariant | Z2Balance.swift:23 | Z2PreviewPage.swift:28 | Vorschau: Bilanz-Variante | ❌ | ❌ |
| gp.calendarYear | Z2CalendarZoom.swift:92 | Z2PreviewPage.swift:29 | Vorschau: Jahresansicht | ❌ | ❌ |
| gp.preview.home/.mealsVariant/.profileVariant/.weightStrip/.weekBars | Z2PreviewFlags.swift:7-101 | Z2PreviewPage.swift:30-34 | Vorschau-Schalter | ❌ | ❌ |
| gp.preview.meals / .profileGroups (Altschlüssel) | Z2PreviewFlags.swift:9/11 | Views/Z2MealsTabView.swift:17, Views/NewProfileView.swift:217 | Vorschau (alt) | ❌ | ❌ |
| nur gp-0341: gp.preview.fewerRings/.resultHead/.entrySheet/.singleGain/.measureStrips/.weekStyle | Z2PreviewFlags.swift:70-118 (0341) | Z2PreviewPage.swift:35-39 (0341) u. a. | Vorschau-Schalter | ❌ | ❌ |
| newSurface | NewSurface.swift:8 | Views/TestSurfaceSwitch.swift:7, Views/RootView.swift:17 | Test: neue Oberfläche | ❌ | ❌ |
| surfaceStage2 | Design/SurfaceStyle.swift:282 | TestSurfaceSwitch.swift:8, Views/NewProfileView.swift:216 | Test: Stufe 2 | ❌ | ❌ |
| gp.rangePreset, gp.rangeNeutralToday, gp.rangeLowNote, gp.recalcReminder, gp.balanceHidesExtras | Z2TargetRange.swift:61/320/338/351, Z2Balance.swift:25 | **kein Schreiber im Code** (nur gelesen; Startargument/Tests) | Schalter ohne Oberfläche | ❌ | ❌ |
| z2Pace, z2Plate, todayOneCard | Z2Pace.swift:15, Z2Plate.swift:10, Z2TodayOneCard.swift:8 | kein Schreiber (nur Startargument, flüchtig) | Test-Schalter | – | – |

Nur in Bildschirmfoto-Läufen (`-shotStage`) geschrieben: `shotGoalSeeded` (ScreenshotSupport.swift:22), `shot.loseSeeded` (:240),
`p4SeedExercise` (Views/ExerciseViews.swift:20). Alle übrigen `shot*`/`show*`/`qa*`-Schlüssel (App und Kern) sind reine
Startargumente (flüchtig, nichts gespeichert).

## 7. Fehlt – Entscheidungsvorschlag je Schlüssel

Grundsatz-Vorschlag: „Alle Daten löschen“ = Werkszustand für alles Persönliche **und** alle Schalter; Sicherung = alles
Persönliche und alle Nutzer-Einstellungen, **keine** Test-/Vorschau-Schalter und nichts, was StoreKit oder das Gerät liefert.

| Schlüssel | löschen | sichern | Warum |
|---|---|---|---|
| gp.recalcReferenceKg, gp.recalcReferenceDate | **ja** | **ja** | Gesundheitswert. Bleibt er nach dem Löschen, rechnet `referenceKg`/`reference` (Z2TargetRange.swift:360/380) für den neuen Plan mit dem alten Gewicht (3-%-Erinnerung, Bereichs-Gewicht). Fehlt er nach Wiederherstellen, fällt der Bezug auf `startWeight` zurück. |
| gp.rangeHistory | **ja** | **ja** | Nach dem Löschen gelten alte Bereiche für neue Tage (`pastRange`, NewTodayView.swift:275, NewProgressView.swift:122, WeeklyDigest.swift:164); ohne Sicherung verlieren alte Tage ihren damaligen Bereich. |
| gp.range.{lose,hold,gain}.lower/.upper | **ja** | **ja** | Eigene Bereichsgrenzen der Person; nach Löschen sonst für den neuen Plan aktiv. |
| gp.rangeTargetSynced | **ja** | **ja** | Bleibt `true` nach dem Löschen → neuer Plan wird nie angeglichen. Fehlt er nach Wiederherstellen → Angleichung läuft erneut und ändert das wiederhergestellte Tagesziel still. |
| gp.rangeBrakeTarget | **ja** | **ja** | Gehört zum gesicherten `gain.plan` (Vergleich mit `kcalTarget`); nach Löschen könnte ein zufällig gleicher Wert fälschlich „zum Schutz angehoben“ zeigen. |
| gp.rangeTargetSyncNote | **ja** | nein | Einmalige Meldung, gehört nicht auf ein neues Gerät. |
| gp.rangeIntroSeen | **ja** | ja (schadet nicht) | „gesehen“-Merker wie die übrigen; nach Löschen soll der Hinweis wiederkommen. |
| gp175.streak.hidden | **ja** | **ja** | Nutzer-Einstellung „Heute anpassen“. |
| gp131.entry.unit, gp131.portion.mode | **ja** | **ja** | gemerkte Eintrags-Vorlieben (wie `gain.p1.*`, die gelöscht und gesichert werden). |
| z2.appearance, z2.liveActivity | **ja** | **ja** | Nutzer-Einstellungen. |
| ns.kcalShowsEaten | ja (schon) | **ja** | Nutzer-Wahl gegessen/übrig. |
| ns.barcodeIntroSeen, ns.photoIntroSeen, ns.todayMoreOpen, z2.photoPrivacySeen | ja (schon) | nein | Einweisungen dürfen auf neuem Gerät wiederkommen. |
| gainplate.p8.basicsSeen/.healthAsked, gainplate.z2.startNameAsked/.startPacePlan | ja (schon) | ja (schadet nicht) | Nach Wiederherstellen soll der Start nicht erneut fragen (`core.stage` kommt ja mit). Niedrige Priorität. |
| gain.diary.view/.startHour/.endHour/.timestamps/.hourSums/.noNegative | **ja** | ja (schon) | Hälfte der Tagebuch-Darstellung wird gelöscht, diese Hälfte nicht – Lücke. |
| gain.todayLayout, gain.streaks.shown, gain.bodyPhotos.shown, gain.today.showRemaining, gain.insights.range, gain.nutrients.knownOnly, gain.log.lastTab | **ja** | ja (schon) | Nutzer-Einstellungen, bleiben heute nach „Alle Daten löschen“ stehen. |
| gain.premium.estimateCount/.estimateDay | nein (so lassen) | **nein** | Tageszähler der Gratis-Grenze; Löschen würde die Grenze aushebeln. Aus der Sicherung nehmen (gerätebezogen). |
| gain.premium.inTrial | nein/egal | **nein** | Kommt von StoreKit (`TrialStatus.refresh`), gehört nicht in die Datei. |
| Vorschau-/Test-Schalter: gp.targetRangeOn, gp.look, gp.profilePlanCard, gp.profileFlat, gp.balanceVariant, gp.calendarYear, gp.preview.* (inkl. 0341-Zusätze), newSurface, surfaceStage2, gp.rangePreset, gp.rangeNeutralToday, gp.rangeLowNote, gp.recalcReminder, gp.balanceHidesExtras | **ja** (Präfix-Fegen) | **nein** | Gerätebezogene Testwahl; App-Store-Fassung zeigt die Vorschau nie. Löschen = Werkszustand (TestFlight fällt auf `testDefault` zurück, Oberfläche bleibt also an). Gegenoption, falls Niels seine Test-Einstellung behalten will: nicht löschen – dann aber bewusst in eine Ausnahmeliste. |
| tmp-Dateien (CSV, PDFs, Sicherungsdatei, Lebensmittel-Datei, Tiefen-CSV) | **ja** | – | Klartext-Gesundheitsdaten bleiben bis zur iOS-Aufräumung liegen. |

## 8. Änderungsliste (fertig zum Umsetzen)

**A. `Sources/Views/AppDataScreen.swift`**
1. Nach Zeile 230 (`storedKeys += TodayTileConfig.allKeys + WeeklyDigest.allKeys`) ergänzen:
   ```swift
   // Lücken-Schluss (Liste „gespeicherte Werte“ 10.12.): Tagebuch-Regeln, Heute-Aufbau, gemerkte Ansichten.
   storedKeys += DiaryPrefs.allRuleKeys + [TodayLayout.storageKey, ProgressDefaults.streaksKey, ProgressDefaults.bodyPhotosKey,
                  "gain.today.showRemaining", "gain.insights.range", "gain.nutrients.knownOnly", LogTab.lastKey]
   // Sollbereich und Neu-Berechnung (GP-0299 ff.) sowie Stufe-2-Einstellungen.
   storedKeys += Z2TargetRange.userKeys + [Z2TargetRange.syncNoteKey, Z2RangeIntro.seenKey]
   storedKeys += [Z2StreakSwitch.hiddenKey, Z2Appearance.defaultsKey, Z2LiveActivity.defaultsKey,
                  Z2EntryAmount.unitStorageKey, Z2SearchExtras.modeStorageKey]
   ```
2. Nach Zeile 233 (`storedKeys.forEach …`) Präfix-Fegen für Test-/Vorschau-Schalter und künftige `gp.`-Schlüssel:
   ```swift
   AppDataWipe.sweep(UserDefaults.standard)   // entfernt jeden Schlüssel mit Präfix in AppDataWipe.prefixes
   AppDataWipe.clearTemporaryExports()        // tmp: *.csv, *.pdf, *.gainplate-backup, geteilte Lebensmittel-Datei
   ```
   Besser testbar: den ganzen Schlüsselteil (:190-235) in ein neues `enum AppDataWipe { static var keys: [String]; static let
   prefixes = ["gp.", "gp131.", "gp175.", "z2.", "ns."]; static let keepKeys = [...]; static func clearDefaults(_ d: UserDefaults) }`
   (neue Datei `Sources/AppDataWipe.swift`) ziehen; `deleteAllData` ruft nur noch `AppDataWipe.clearDefaults(.standard)`.
   `newSurface`/`surfaceStage2` namentlich in `keys` aufnehmen (kein Präfix).
   Hinweis: `dictionaryRepresentation()` enthält Startargumente; `removeObject` darauf ist wirkungslos, also unschädlich.

**B. Neue Schlüssel-Listen (nur Konstanten, keine Verhaltensänderung)**
- `Sources/DiaryRules.swift` nach :20: `static var allRuleKeys: [String] { [viewKey, startHourKey, endHourKey, timestampsKey, hourSumsKey, noNegativeKey] }`
- `Sources/Z2TargetRange.swift` (z. B. nach :555): `static var userKeys: [String] { [referenceKgKey, referenceDateKey, brakeTargetKey, syncedKey, Z2RangeHistory.storageKey] + Goal.allCases.flatMap { [lowerKey($0), upperKey($0)] } }`
- `Sources/Views/Z2EntryAmountSection.swift:13` und `Sources/Views/Z2SearchExtrasViews.swift:11`: Literale `"gp131.entry.unit"` / `"gp131.portion.mode"` in Konstanten (`Z2EntryAmount.unitStorageKey`, `Z2SearchExtras.modeStorageKey`) ziehen.

**C. `Sources/Backup.swift` – `BackupSettings` (:665-674)**
```swift
static let prefix = "gain."
static let excludedPrefixes = ["gain.watch.", "gain.widget.", "gain.premium."]
static let coreKeys = ["core.stage", "core.onboarding.answers", "core.onboarding.index", "core.badges"]
/// Persönliches außerhalb von „gain.“ (Sollbereich, Neu-Berechnung, Stufe-2-Einstellungen). Keine Vorschau-Schalter.
static var extraKeys: Set<String> {
    Set(Z2TargetRange.userKeys + [Z2RangeIntro.seenKey, Z2StreakSwitch.hiddenKey, Z2Appearance.defaultsKey,
        Z2LiveActivity.defaultsKey, NewSurfacePrefs.kcalShowsEatenKey, Z2EntryAmount.unitStorageKey,
        Z2SearchExtras.modeStorageKey] + P8Start.allKeys + [Z2StartName.askedKey, Z2StartPace.doneKey])
}
static func includes(_ key: String) -> Bool {
    if coreKeys.contains(key) || extraKeys.contains(key) { return true }
    guard key.hasPrefix(prefix) else { return false }
    return !excludedPrefixes.contains { key.hasPrefix($0) }
}
```
Wirkung nebenbei: `restore` (:681) räumt dann auch alte `gp.range*`-Reste des Zielgeräts ab, bevor es einspielt.
Kommentar :660-664 („alles unter gain.“) anpassen. Format-Nummer bleibt 1 (neue Schlüssel sind optional, ältere Dateien
haben sie einfach nicht).

**D. Tests**
1. `Tests/BackupTests.swift` `testSettingsFilterAndFileName` (:248) erweitern:
   `XCTAssertTrue` für `gp.rangeHistory`, `gp.recalcReferenceKg`, `gp.recalcReferenceDate`, `gp.rangeBrakeTarget`,
   `gp.rangeTargetSynced`, `gp.range.gain.lower`, `gp.range.lose.upper`, `gp175.streak.hidden`, `z2.appearance`, `ns.kcalShowsEaten`;
   `XCTAssertFalse` für `gp.preview.home`, `gp.preview.weekStyle`, `gp.look`, `gp.targetRangeOn`, `gp.rangeTargetSyncNote`,
   `newSurface`, `surfaceStage2`, `gain.premium.inTrial`, `gain.premium.estimateCount`.
2. Neu `Tests/AppDataWipeTests.swift` (eigene `UserDefaults(suiteName:)`):
   - setzt jeden Schlüssel aus Abschnitt 5+6 (gain.*, gp.*, gp131/175, z2.*, ns.*, gainplate.*, newSurface, surfaceStage2,
     `gp.range.hold.upper`) → `AppDataWipe.clearDefaults` → alle weg, außer `AppDataWipe.keepKeys`
     (`gain.premium.estimateCount/.estimateDay/.inTrial`, `core.devUnlock`, `core.positiveMoments`, `core.firstOfferShown`,
     `core.reviewAskedVersion`, `core.aiConsent.service` – letzterer geht über `resetOnboarding`).
   - Wächter: jeder Schlüssel, für den `BackupSettings.includes` wahr ist, wird auch gelöscht (fixture-basiert) – so kann
     nichts gesichert, aber beim Löschen vergessen werden.
   - Fall „neuer Plan nach Löschen“: `gp.recalcReferenceKg` gesetzt → nach Wipe liefert `Z2TargetRange.referenceKg(plan:)` das `startWeight` des neuen Plans; `Z2RangeHistory.load` ist leer.
3. `testBackupRestoresEverythingOnASecondDevice` (:114): vor `collect` `gp.rangeHistory`, `gp.recalcReferenceKg/Date`,
   `gp.rangeTargetSynced` setzen; nach `restore` in frische Ablage vorhanden; zusätzlich ein veralteter `gp.range.gain.lower`
   im Zielgerät wird durch `restore` entfernt; `gp.preview.home` im Zielgerät bleibt unberührt.
4. Optional `AppDataWipeTests.testTemporaryExportsRemoved`: Datei `x.csv` in tmp anlegen → `clearTemporaryExports()` → weg.

**Nicht ändern:** Keychain-Zähler, `core.devUnlock`, `gain.premium.*` beim Löschen; PendingMeals/DepthTestLog/ResultCache
nicht in die Sicherung.
