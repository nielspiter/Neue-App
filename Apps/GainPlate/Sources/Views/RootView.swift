import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    @State private var tab = "today"
    /// Neu zeichnen, wenn der Test-Schalter die Oberfläche wechselt (`TestSurfaceSwitch`).
    @AppStorage(NewSurface.defaultsKey) private var newSurfaceFlag = NewSurface.testDefault
    @State private var showScan = false
    /// D54: Kurzanleitung vor dem ersten Foto; nach „Verstanden“ öffnet sich die Kamera.
    @State private var showPhotoIntro = false
    @State private var photoIntroDone = false
    /// Neue Oberfläche (P4): Auswertungen im Hintergrund und die gerade geöffnete fertige Auswertung.
    @State private var pendingMeals = PendingMeals.shared
    @State private var resumeScan: PendingScan<MealAnalysis>?
    /// Der Ablauf wurde nach dem Foto an „Heute“ übergeben: kein Rettungsweg beim Schließen.
    @State private var handedOff = false
    @State private var showQuickAdd = false
    /// Womit „Eintragen“ startet: ab Werk wie bisher, nach einem Weg ohne KI am passenden Reiter (`NoEstimateWay`).
    @State private var quickAddStart: QuickAddView.Start = .all
    /// Zustimmung zur KI abgelehnt: Nach dem Schließen gleich „Schnell eintragen“ öffnen (Suche, Strichcode,
    /// eigene Zahlen), damit Ablehnen direkt zu den Wegen ohne KI führt (Urteil Astra 2, Punkt 5).
    @State private var quickAddAfterScan = false
    /// Rettungsweg (G-16): Auswertung begonnen, aber kein Ergebnis und nichts gespeichert. Uhrzeit des Versuchs.
    @State private var rescueDate: Date?
    @State private var showRescue = false
    /// Schnellaktion „Gewicht eintragen“ (App-Symbol lange drücken).
    @State private var showWeightFromAction = false
    /// Sonderzustände vor der Kamera (V1): Kamera aus, Foto-Schätzungen für diesen Zeitraum genutzt.
    @State private var showCameraOff = false
    @State private var showPhotoLimit = false
    /// Bezahlmodell 30.11.2026 (`PremiumGate`): ohne Test und Premium die Erklärung statt der Kamera; mit Premium
    /// nach 5 (Test) oder 8 (Abo) Schätzungen am Tag ein neutraler Satz.
    @State private var premiumInfo: PremiumFeature?
    /// GP-0345 (K1): Blatt, das beim Teststart offen war; nach dem Schließen öffnet die Foto-Schätzung die Kamera.
    @State private var trialStartFeature: PremiumFeature?
    /// GP-0345: Abzeichen, das während Kamera oder Ergebnis-Seite frei wurde; erscheint erst nach dem Schließen.
    @State private var heldBadge: Badge?
    @State private var showDailyCap = false
    /// „Zum Teller“ im Foto-Ergebnis: danach das Blatt „Eintragen“ mit dem offenen Teller.
    @State private var showPlateAdd = false
    /// Neue Oberfläche (P5): Blatt „Eintragen“ mit fünf Wegen; die Wahl wird nach dem Schließen des Blatts ausgeführt.
    @State private var showEntryChoice = false
    @State private var pendingEntryChoice: NewEntryChoice?
    /// GP-0370: „Speisekarte, Packung oder Text“ gewählt; öffnet nach dem Schließen des Blatts.
    @State private var pendingMoreWays = false
    /// GP-0245: in der Kamera gewählter Weg ohne Foto; wird nach dem Schließen der Kamera geöffnet.
    @State private var cameraRowChoice: NewEntryChoice?
    /// GP-0371 (P12): auf „Heute“ gewählter Tag (nil = heute) und der Tag des gerade offenen Eintragen-Wegs.
    @State private var todayDay: Date?
    @State private var entryDay: Date?
    @State private var showExerciseAdd = false
    /// P14: schlanke Blätter der neuen Oberfläche (nur über „Eintragen“, nur bei `NewSurface.isOn`).
    @State private var showNewTraining = false
    @State private var showNewWeight = false

    /// Letzte Wiegung als Startwert, sonst Startgewicht aus dem Plan.
    private var latestWeight: Double {
        var latest = FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        latest.fetchLimit = 1
        return (try? context.fetch(latest))?.first?.kg ?? planStore.plan?.startWeight ?? 70
    }

    private var todayTotals: Nutrients { meals.on(.now).totals }

    /// Kleines „Premium“ unter dem Foto-Knopf: ohne Test und Premium, nie im Schutzfall.
    private var showsPremiumMark: Bool {
        PremiumGate.showsMark(hasAccess: PremiumGate.hasAccess(core), gate: GateState.current(plan: planStore.plan))
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "house") {
                    // Neue Oberfläche (P3): schlankes Heute; die alte Seite bleibt für Fassung 1 (abschalten statt löschen).
                    if NewSurface.isOn {
                        NewTodayView(onAdd: { openEntrySheet(day: todayDay) }, onCamera: { middleTapped() }, onDayChange: { todayDay = $0 }, pendingMeals: pendingMeals,
                                     onOpenPending: { pending in
                                         guard !pendingMeals.isBooked(pending.id), resumeScan == nil else { return }
                                         Z2CardBook.noteResumed(started: pending.started)
                                         aimPhoto(at: pendingMeals.target(for: pending.id))
                                         PhotoTarget.captured = pendingMeals.captured(pending.id)
                                         resumeScan = pending
                                     },
                                     // GP-0266: Auftrag nur setzen, wenn die Ergebnis-Seite wirklich aufgeht (sonst bliebe er hängen).
                                     onBookPending: { pending in
                                         guard !pendingMeals.isBooked(pending.id), resumeScan == nil else { return }
                                         aimPhoto(at: pendingMeals.target(for: pending.id))
                                         PhotoTarget.captured = pendingMeals.captured(pending.id)
                                         Z2CardBook.requestBooking()
                                         Z2CardBook.noteResumed(started: pending.started)
                                         resumeScan = pending
                                     })
                            // P4: gesicherte fertige Auswertungen nach einem Neustart wieder als Karte.
                            .onAppear { pendingMeals.restore() }
                    } else {
                        TodayView(onScan: { openScan() }, onQuickAdd: { showQuickAdd = true })
                    }
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryView(onScan: { openScan() })
                },
                // GP-0294: Reiter „Mahlzeiten“ (nur Stufe 2), damit der Foto-Knopf in der Mitte steht.
                ShellTab(id: Z2MealsTab.tabID, title: T("gp294.tab"), systemImage: "fork.knife") {
                    Z2MealsTabView(onAdd: { openEntrySheet(day: nil) })
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "chart.line.uptrend.xyaxis") {
                    if NewSurface.isOn { NewProgressView() } else { ProgressScreen() }
                },
                ShellTab(id: "profile", title: NewSurface.isOn ? T("ns.tab.profile") : T("tab.profile"), systemImage: NewSurface.isOn ? "person.crop.circle" : "scope") {
                    if NewSurface.isOn { NewProfileView() } else { PlanScreen() }
                }
            ].filter { NewSurface.visibleTabs(on: NewSurface.isOn).contains($0.id) },
            // Neue Oberfläche (P0): Tagebuch abgeschaltet, nicht gelöscht (`NewSurface`).
            selection: $tab,
            scanLabel: showsPremiumMark ? T("pay5.scan.a11y") : T("scan.title"),
            scanTitle: NewSurface.isOn ? nil : (showsPremiumMark ? T("pay5.scan.short") : T("scan.short")),
            // GP-0379 (Wahl des Inhabers 13.12., Punkt 3): Der runde Fotoknopf ragt etwas über die Leiste; der schmale Rand in der
            // Farbe der Leiste trennt ihn vom Inhalt dahinter.
            rimsScanButton: NewSurface.isOn,
            // GP-0375: alle Beschriftungen der Leiste stehen auf einer Linie, auch wenn die Zeichen verschieden hoch sind.
            alignsLabels: NewSurface.isOn,
            onScan: { middleTapped() }
        )
        .badgeCelebration(store: badges)
        // Widgets (Woche, Schutz-Merker, Tipp-Adressen) und Apple Watch (Tageswerte hin, Einträge zurück).
        .deviceSync()
        // GP-0132 (Nr. 94): Live-Aktivität (nur Stufe 2, nur nach eigener Wahl, nie im Schutzfall).
        .z2LiveActivitySync()
        // Reiterwechsel aus einer Seite heraus, z. B. „Alle im Tagebuch“ auf „Heute“ (Navigationskarte Fassung 3, B1).
        .onChange(of: TabRouter.shared.requestedTab) { _, requested in
            guard let requested else { return }
            TabRouter.shared.requestedTab = nil
            tab = NewSurface.resolvedTab(requested, on: NewSurface.isOn)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            releaseHeldBadge()
            // GP-0371: Kamera ohne Ergebnis geschlossen: das Ziel gilt für den Ersatzweg, nicht für das nächste Foto.
            if let day = PhotoTarget.take().day { entryDay = Z2EntryDay.target(chosen: day) }
            // Erst wenn die Kamera ganz zu ist, das Blatt öffnen (sonst geht das zweite Blatt verloren).
            if let choice = cameraRowChoice {
                // GP-0245: Weg aus der Reihe unter dem Auslöser (Strichcode, Suchen, Gemerkte).
                cameraRowChoice = nil
                performEntryChoice(choice)
            } else if quickAddAfterScan {
                quickAddAfterScan = false
                showQuickAdd = true
            } else if PlateDraft.shared.openRequested {
                showPlateAdd = true
            } else if rescueDate != nil {
                showRescue = true
            }
        }) {
            ScanFlowView<MealAnalysis, MealResultView>(
                config: rescuingConfig,
                countsAsScan: { analysis in
                    // Faire Tagesgrenze: nur auf diesem iPhone gezählt (`EstimateQuota`), der Vermittler speichert nichts.
                    let counts: Bool = analysis.isFood
                    if counts { EstimateQuota.standard.record() }
                    return counts
                },
                rejection: { $0.isFood ? nil : ScanRejection(title: T("result.notFood.title"), tip: T("result.notFood.body")) },
                // Kein Netz, Zeitüberschreitung oder unbrauchbares Foto: „Von Hand eintragen“ direkt auf dem Fehler-Bildschirm.
                // Nichts ist gebucht und nichts gezählt; der Ersatzweg bucht unter dem Schlüssel desselben Entwurfs (G-24).
                fallback: ScanFallback(title: T("pay5.manual"), action: { _ in manualAfterFailure() }),
                // Neue Oberfläche: nach dem Foto zurück zu „Heute“, die Auswertung läuft dort als Karte weiter.
                handOff: NewSurface.isOn ? { pending in
                    let aim: (day: Date?, slotID: String?) = PhotoTarget.take()
                    pendingMeals.add(pending, target: aim.day.map { PendingStore.Target(day: $0, slotID: aim.slotID) })
                    handedOff = true
                    tab = "today"
                } : nil,
                onClose: {
                    // Ohne Zustimmung geschlossen heißt: abgelehnt (der Kern schließt den Ablauf beim Ablehnen).
                    if !core.hasAIConsent && !UserDefaults.standard.bool(forKey: "shotScan") { quickAddAfterScan = true }
                    // Auswertung begonnen, aber ohne Ergebnis geschlossen (Netzfehler, Zeitüberschreitung, Abbruch,
                    // unbrauchbares Foto): gleich „Ohne Foto eintragen“ mit der Uhrzeit des Versuchs anbieten (G-16).
                    // Der Ersatzweg gehört zum selben Entwurf und bucht unter seinem Schlüssel (G-24).
                    let rescue = ScanRescue.shared.draft.closedRescue()
                    let wasHandedOff = handedOff
                    handedOff = false
                    if !wasHandedOff, !quickAddAfterScan, !UserDefaults.standard.bool(forKey: "shotScan"), let rescue {
                        rescueDate = rescue.date
                        ScanRescue.shared.rescueKey = rescue.key
                    }
                    showScan = false
                }
            ) { scan in
                MealResultView(scan: scan)
            }
            .z2ConsentLook(core)
        }
        // P4: fertige Hintergrund-Auswertung direkt auf der Ergebnis-Seite öffnen (keine zweite Auswertung).
        .fullScreenCover(item: $resumeScan, onDismiss: { releaseHeldBadge() }) { pending in
            ScanFlowView<MealAnalysis, MealResultView>(
                config: rescuingConfig,
                resuming: pending,
                onClose: {
                    // Nur eine eingetragene Mahlzeit nimmt die Karte weg (kein Doppel-Eintrag, kein Verlust beim Abbrechen).
                    let saved: Bool = ScanRescue.shared.draft.saved
                    _ = ScanRescue.shared.draft.closedRescue()
                    pendingMeals.finishResume(pending.id, saved: saved)
                    resumeScan = nil
                }
            ) { scan in
                MealResultView(scan: scan)
            }
        }
        .sheet(isPresented: $showRescue, onDismiss: {
            rescueDate = nil
            ScanRescue.shared.rescueKey = nil
        }) {
            QuickAddView(rescueDate: rescueDate ?? .now, day: Z2EntryDay.target(chosen: entryDay))
        }
        // „Eingetragen · Rückgängig“ und „Gelöscht · Rückgängig“ über allen Reitern (G-18).
        .overlay(alignment: .bottom) { MealUndoOverlay() }
        .reviewPrompt(core: core, isBusy: showScan || showQuickAdd || showRescue || showPlateAdd)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            entryDay = nil
            openScan()
        }
        // Siri oder Kurzbefehl („Mahlzeit fotografieren“, „Heute in GainPlate“): auch nach einem Kaltstart,
        // weil `initial: true` einen Wunsch abholt, der vor dem Erscheinen dieser Ansicht gesetzt wurde.
        .onChange(of: ShortcutRouter.shared.request, initial: true) { _, request in
            guard let request else { return }
            ShortcutRouter.shared.request = nil
            // Von außen (Siri, Widget, App-Symbol) gilt immer heute.
            entryDay = nil
            switch request {
            case .scan:
                tab = "today"
                showQuickAdd = false
                openScan()
            case .today:
                tab = "today"
            case .quickAdd:
                // Schnellaktion „Anders eintragen“: Blatt „Eintragen“ (Suche, Strichcode, eigene Zahlen, Bibliothek).
                tab = "today"
                if !showScan { showQuickAdd = true }
            case .weight:
                // Schnellaktion „Gewicht eintragen“: Fortschritt, darüber das gewohnte Blatt.
                tab = "progress"
                showWeightFromAction = true
            case .screen(let screen):
                openScreen(screen)
            case .neutral:
                // Gesperrtes oder unbekanntes Ziel: Heute mit neutraler Zeile, keine gesperrte Ausgabe (C4).
                tab = "today"
                TabRouter.shared.showsNeutralNotice = true
            }
        }
        .sheet(isPresented: $showEntryChoice, onDismiss: {
            if pendingMoreWays {
                pendingMoreWays = false
                quickAddStart = .estimate
                showQuickAdd = true
                return
            }
            guard let choice = pendingEntryChoice else { return }
            pendingEntryChoice = nil
            performEntryChoice(choice)
        }) {
            NewEntrySheet(
                choices: visibleEntryChoices,
                onPick: { pendingEntryChoice = $0 },
                onMoreWays: { pendingMoreWays = true },
                day: entryDay)
        }
        .sheet(isPresented: $showExerciseAdd) {
            ExerciseAddSheet(day: .now, showsKcal: ExerciseRules.showsKcal(GateState.current(plan: planStore.plan)))
        }
        .sheet(isPresented: $showNewTraining) {
            NewTrainingSheet(showsKcal: ExerciseRules.showsKcal(GateState.current(plan: planStore.plan)))
        }
        .sheet(isPresented: $showNewWeight) {
            NewWeightSheet(initial: latestWeight)
        }
        .sheet(isPresented: $showWeightFromAction) {
            WeightEntrySheet(initial: latestWeight)
        }
        .sheet(isPresented: $showQuickAdd, onDismiss: {
            quickAddStart = .all
            openPhotoFromLogSheet()
        }) {
            QuickAddView(start: quickAddStart, day: Z2EntryDay.target(chosen: entryDay))
        }
        .sheet(isPresented: $showPlateAdd, onDismiss: {
            PlateDraft.shared.openRequested = false
            openPhotoFromLogSheet()
        }) {
            QuickAddView(day: PlateDraft.shared.day, slotID: PlateDraft.shared.slotID)
        }
        // Kamera ist aus (V1): erlauben, ohne Foto eintragen oder ein Foto aus der Mediathek (im Foto-Ablauf).
        .sheet(isPresented: $showPhotoIntro, onDismiss: {
            // Erst wenn das Blatt zu ist, die Kamera öffnen (sonst geht die zweite Ansicht verloren).
            if photoIntroDone { photoIntroDone = false; showScan = true } else { PhotoTarget.set(day: nil, slotID: nil) }
        }) {
            NewPhotoIntroView {
                UserDefaults.standard.set(true, forKey: NewSurfacePrefs.photoIntroKey)
                photoIntroDone = true
                showPhotoIntro = false
            }
        }
        .sheet(isPresented: $showCameraOff) {
            CameraOffSheet(onWithoutPhoto: { showQuickAdd = true }, onLibrary: { aimChosenDay(); showScan = true })
        }
        // Zustand K (V1): neutral, kein Zähler, Kaufhinweis nur ohne Schutzfall.
        .sheet(isPresented: $showPhotoLimit) {
            PhotoLimitSheet(showsPurchase: CameraGate.showsPurchaseHint(plan: planStore.plan),
                            onManual: { showQuickAdd = true },
                            onPurchase: { Z2PaywallDoor.shared.open(core) })
        }
        .sheet(item: $premiumInfo, onDismiss: {
            // GP-0345 (K1): nach dem Teststart aus dem Blatt der Foto-Schätzung gleich zur Kamera (ohne „Schließen“ und Mitte).
            let feature: PremiumFeature? = trialStartFeature
            trialStartFeature = nil
            if Z2TrialStart.opensCamera(after: feature, start: PremiumGate.estimateStart(core)) { openScan() }
        }) { feature in
            PremiumExplainSheet(feature: feature, onManual: { openLog(.manual) }, onWay: { way in openLog(way) })
        }
        // GP-0345: Test gestartet (oder gekauft), während ein Premium-Blatt offen ist: Die Bezahlseite schließt sich selbst
        // (Kern), das Blatt zeigt kurz die Bestätigung und schließt sich dann auch (`PremiumExplainSheet`). Hier nur merken,
        // welches Blatt offen war, damit nach dem Schließen die Kamera aufgeht.
        .onChange(of: core.purchases.hasAccess) { _, has in
            guard Z2TrialStart.closesSheet(hasAccess: has, open: premiumInfo) else { return }
            trialStartFeature = premiumInfo
        }
        // GP-0345: ein neues Abzeichen (z. B. „Erstes Foto“) nicht unter der Vollbild-Seite ablaufen lassen.
        .onChange(of: badges.justUnlocked) { _, badge in
            guard let badge, Z2FirstMeal.holdsBadge(coverOpen: showScan || resumeScan != nil) else { return }
            heldBadge = badge
            badges.justUnlocked = nil
        }
        .sheet(isPresented: $showDailyCap) {
            DailyCapSheet(onWay: { way in openLog(way) })
        }
        // „Foto/KI“ im Blatt „Eintragen“: erst Blatt zu, dann Kamera (auch wenn das Blatt von „Heute“ geöffnet wurde).
        .onChange(of: LogSheetRouter.shared.wantsPhoto) { _, wants in
            guard wants else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { openPhotoFromLogSheet() }
        }
        // F5: Jeder Wechsel von Schutzfall, zahlenarm, Pause oder Sperre lädt Widgets neu, plant Mitteilungen neu oder
        // löscht sie und setzt die Schnellaktionen (ohne „Gewicht eintragen“ bei Essstörung). Ersetzt die zwei
        // früheren Aufgaben für Schnellaktionen und Erinnerungen.
        .protectionRefresh()
        // Abnehmen: Ende am Ziel oder unter BMI 18,5, Tempo unter BMI 22 gedrosselt (Prüfer 3.12.2026).
        .loseAutoAdjust()
        // Paket P9: Schutz für alle Ziele (Zielgewicht prüfen, Ende nach Wirkung, Bremse beim Halten).
        .p9SafetyAdjust()
        // Apple Health (nur was im Profil eingeschaltet ist): beim Öffnen und beim Verlassen der App abgleichen,
        // damit Nachträge im Tagebuch und neue Wiegungen ankommen. Ohne Einschalten passiert nichts.
        .mealZoneAdjust()
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase != .inactive, HealthSettings.anyOn else { return }
            Task { await HealthSync.run(context: context) }
        }
        // Paket P4: Übertrag nicht gegessener kcal für heute (nur wenn eingeschaltet; `Rollover.swift`).
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            MealZones.adoptAll(context: context)
            Rollover.refresh(context: context, plan: planStore.plan)
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            // Faire Tagesgrenze: Test (5) oder Abo (8), aus StoreKit auf diesem iPhone.
            guard phase == .active else { return }
            Task { await TrialStatus.refresh() }
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            ScreenshotSupport.emptyEntriesIfRequested(context: context)
            // Bildschirmfotos der nahen Fassung: Blatt „Eintragen“ gleich offen (`-shotEntryChoice YES`).
            if NewSurface.isOn && UserDefaults.standard.bool(forKey: "shotEntryChoice") { openEntrySheet(day: Z2StoreShots.chosenDay()) }
            // D138: Bildschirmfotos: Training-Blatt gleich offen (`-shotNewTraining YES`).
            if NewSurface.isOn && UserDefaults.standard.bool(forKey: "shotNewTraining") { showNewTraining = true }
            // Paket P4: Beispiel-Bewegung für Bildschirmfotos (`-p4SeedExercise YES`).
            ExerciseDiarySection.seedForScreenshot(context: context)
            // Reste früherer Aufnahmen (Band „Eingelesen“, Restaurant von heute) nur dort, wo sie hingehören.
            TaskShots.clearLeftovers(context: context)
            // Folgen zu den fünf Aufgaben (`-taskShot`, TaskScreenshots.swift): Daten in den Zustand der Szene bringen.
            TaskShots.prepare(context: context, planStore: planStore)
            // `-shotSlot lunch`: der Foto-Ablauf trägt heute in diesen Platz ein (wie aus „+“ an Mittag).
            if let slot = ScreenshotSupport.slotShot { PhotoTarget.set(day: .now, slotID: slot) }
            if let start = ScreenshotSupport.startTab { tab = start }
            // Aufgabe c: „Gewicht eintragen“ gleich offen.
            if let shot = ScreenshotSupport.taskShot, shot.hasPrefix("c-") {
                tab = "progress"
                showWeightFromAction = true
            }
            if ScreenshotSupport.showsQuickAdd { showQuickAdd = true }
            // GP-0371: `-shotMoreWays YES`: Seite hinter „Speisekarte, Packung oder Text“, wie nach dem Antippen.
            if Z2StoreShots.showsMoreWays() {
                quickAddStart = .estimate
                showQuickAdd = true
            }
            // Bilder 13k: Sonderzustände vor der Kamera (V1).
            if ScreenshotSupport.showsCameraOff { showCameraOff = true }
            if ScreenshotSupport.showsPhotoLimit { showPhotoLimit = true }
            // Bilder 16b, 16c, 16h: Erklärung zu Premium und Tagesgrenze.
            if let info = PremiumGate.shotInfo { premiumInfo = info }
            if PremiumGate.shotDailyCap { showDailyCap = true }
        }
        // D159: Neue Oberfläche: Blätter und Knöpfe in der Oberflächen-Farbe statt dem orangen Kern-Akzent.
        // Die Bezahlseite zeigt der Kern oberhalb davon und bleibt unberührt; alte Oberfläche unverändert.
        .tint(NewSurface.isOn ? SurfaceStyle.current.accentTint.color : nil)
    }

    /// Foto-Ablauf mit Entwurf (G-16): Jede Auswertung, die der Kern beginnt, merkt sich die Uhrzeit. Der Kern ruft
    /// `context` direkt vor dem Senden auf, auch bei „Erneut versuchen“ und „neu auswerten“.
    private var rescuingConfig: ScanFlowConfig {
        var config = Recipe.scanConfig(
            remainingKcal: (planStore.plan?.kcalTarget(on: .now) ?? 2500) - todayTotals.kcal,
            remainingProtein: (planStore.plan?.proteinTarget(on: .now) ?? 120) - todayTotals.protein
        )
        // GP-0245: Wege ohne Foto direkt an der Kamera (nur Stufe 2; GP-0375: neben dem Auslöser und hinter „Mehr“).
        if Z2MiddleCamera.isOn() {
            config.alternateEntries = Z2MiddleCamera.entries(visible: visibleEntryChoices) { choice in
                cameraRowChoice = choice
                showScan = false
            }
            // GP-0376: Suchen ausgeschrieben unter dem Auslöser.
            config.alternateEntry = Z2MiddleCamera.searchEntry(visible: visibleEntryChoices) { choice in
                cameraRowChoice = choice
                showScan = false
            }
        }
        // Nur Bildschirmfotos der Kamera: im Fotolauf gibt es kein Abo, der Kern zeigte sonst die Bezahlseite.
        if ScreenshotSupport.showsCameraPreview { config.isFreeOfCharge = true }
        let base = config.context
        config.context = {
            ScanRescue.shared.draft.analysisStarted()
            return base()
        }
        return config
    }

    /// Direktlink auf eine Bildschirm-ID aus C0, schon von der Schutzprüfung freigegeben (`DeepLink.resolve`).
    private func openScreen(_ screen: ScreenID) {
        switch screen {
        case .weighIn:
            tab = "progress"
            showWeightFromAction = true
        case .log, .logPortion, .logProduct, .logLabel, .logPlate:
            tab = "today"
            if !showScan { showQuickAdd = true }
        case .camera, .photoResult, .photoFix, .photoParts:
            tab = "today"
            // Auch ein Direktlink geht durch die Premium-Prüfung.
            openScan()
        default:
            if let page = SettingsPage.page(for: screen), !page.opensAsSheet {
                tab = "profile"
                TabRouter.shared.requestedSettings = SettingsRoute(page: page)
                return
            }
            switch screen.tab {
            case .diary: tab = "diary"
            case .progress: tab = "progress"
            case .plan: tab = "profile"
            default: tab = "today"
            }
        }
    }

    /// Wahl aus dem Blatt „Eintragen“ (neue Oberfläche): öffnet den vorhandenen Ablauf, keine eigene Eintragslogik.
    private func performEntryChoice(_ choice: NewEntryChoice) {
        switch choice.action {
        case .scan:
            openScan()
        case .quickAdd(let start):
            quickAddStart = start
            showQuickAdd = true
        case .exercise:
            if NewSurface.isOn { showNewTraining = true } else { showExerciseAdd = true }
        case .weight:
            if NewSurface.isOn { showNewWeight = true } else { showWeightFromAction = true }
        }
    }

    /// GP-0371 (P12): Blatt „Eintragen“ für den Tag, den „Heute“ gerade zeigt (aus „Mahlzeiten“ immer heute).
    private func openEntrySheet(day: Date?) {
        entryDay = Z2EntryDay.target(chosen: day)
        PhotoTarget.set(day: nil, slotID: nil)
        showEntryChoice = true
    }

    /// Foto für den gewählten Tag; ein Ziel aus „Eintragen für …“ (Tag und Platz) bleibt unverändert.
    private func aimChosenDay() {
        guard PhotoTarget.day == nil, let day = Z2EntryDay.target(chosen: entryDay) else { return }
        PhotoTarget.set(day: day, slotID: nil)
    }

    /// Fertige Karte öffnen: ihr eigener Tag und Platz, nie der eines anderen Fotos.
    private func aimPhoto(at target: PendingStore.Target?) {
        PhotoTarget.set(day: target?.day, slotID: target?.slotID)
    }

    /// GP-0345: zurückgehaltenes Abzeichen zeigen, sobald Kamera oder Ergebnis-Seite zu ist.
    private func releaseHeldBadge() {
        guard let badge = heldBadge else { return }
        heldBadge = nil
        badges.justUnlocked = badge
    }

    /// Weg ohne KI (Tagesgrenze, kein Zugang): „Eintragen“ gleich am passenden Reiter.
    private func openLog(_ way: NoEstimateWay) {
        quickAddStart = way.start
        showQuickAdd = true
    }

    /// „Von Hand eintragen“ auf dem Fehler-Bildschirm des Foto-Ablaufs (G-16): Ablauf schließen, danach „Ohne Foto
    /// eintragen“ mit der Uhrzeit des Versuchs. War schon etwas gespeichert, gibt es keinen Rettungsweg (kein
    /// Doppeleintrag); dann öffnet nur das Blatt „Eintragen“ bei den eigenen Zahlen.
    private func manualAfterFailure() {
        let rescue = ScanRescue.shared.draft.closedRescue()
        if let rescue {
            rescueDate = rescue.date
            ScanRescue.shared.rescueKey = rescue.key
        } else {
            quickAddStart = .manual
            quickAddAfterScan = true
        }
        showScan = false
    }

    private func openPhotoFromLogSheet() {
        guard LogSheetRouter.shared.wantsPhoto else { return }
        LogSheetRouter.shared.wantsPhoto = false
        openScan()
    }

    /// Wege des Plus-Blatts, wie der Schutz sie anbietet (auch Quelle der Reihe in der Kamera, GP-0245).
    private var visibleEntryChoices: [NewEntryChoice] {
        NewEntryChoice.visible(
            exerciseOffered: ExerciseRules.showsSection(GateState.current(plan: planStore.plan)),
            weightOffered: Protection.offersWeightQuickAction(plan: planStore.plan))
    }

    /// GP-0245: Mitte der Menüleiste. Alte Oberfläche: Kamera; neue Oberfläche Stufe 1: Plus-Blatt; Stufe 2: Kamera mit
    /// Reihe der übrigen Wege, wenn eine Schätzung starten darf, sonst das Plus-Blatt (freie Wege nie hinter Kaufhinweis).
    private func middleTapped() {
        entryDay = tab == "today" ? Z2EntryDay.target(chosen: todayDay) : nil
        PhotoTarget.set(day: nil, slotID: nil)
        guard NewSurface.isOn else { openScan(); return }
        switch Z2MiddleCamera.middleAction(stage2: Z2MiddleCamera.isOn(), start: PremiumGate.estimateStart(core)) {
        case .camera: openScan()
        case .sheet: showEntryChoice = true
        }
    }

    /// Mittel-Knopf und jeder Foto-Weg (V1): Kamera aus und Zustand K zuerst als eigene, ruhige Zustände.
    /// Zustimmung zur KI fragt der Foto-Ablauf des Kerns wie bisher vor dem ersten Senden.
    private func openScan() {
        if UserDefaults.standard.bool(forKey: "shotScan") || ScreenshotSupport.showsCameraPreview {
            showScan = true
            return
        }
        // Zuerst Premium (Test oder Abo) und die faire Tagesgrenze, danach Kamera aus und Zustand K wie bisher.
        switch PremiumGate.estimateStart(core) {
        case .premiumNeeded:
            premiumInfo = .photoEstimate
            return
        case .dailyCapReached, .notConfigured:
            showDailyCap = true
            return
        case .allowed:
            break
        }
        switch CameraGate.photoStart(access: CameraGate.access, canEstimate: core.gate.canScan) {
        case .open:
            aimChosenDay()
            if NewSurfacePrefs.needsPhotoIntro() { showPhotoIntro = true } else { showScan = true }
        case .cameraOff: showCameraOff = true
        case .limitReached: showPhotoLimit = true
        }
    }
}
