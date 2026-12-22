import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(WorkoutSession.self) private var session
    @Environment(TechniqueLauncher.self) private var launcher
    @Environment(\.modelContext) private var context
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @Query private var workouts: [Workout]
    /// Bezahlseite einmal nach dem ersten gespeicherten Training (Soll V4, Messlatte A1).
    @AppStorage("satzbuch.paywallAfterFirst") private var paywallShown = false
    /// Gewichts-Einheit (Ich → Einheit): ein Wechsel zeichnet Verlauf und Ich neu, damit jedes Gewicht in der neuen Einheit steht.
    @AppStorage(WeightUnit.storageKey) private var unitRaw = WeightUnit.defaultUnit.rawValue

    @Query private var customLifts: [CustomLift]
    @Environment(\.scenePhase) private var scenePhase

    @State private var tab = "training"
    @State private var summaryID: SummaryRoute?
    @State private var exercise: Exercise = .squat
    @State private var showPicker = false
    @State private var scanAfterPicker = false
    @State private var showScan = false
    @State private var pickedVideo: PickedMovie?
    @State private var videoAfterPicker: PickedMovie?
    @State private var reopenPicker = false
    /// Standbild aus dem Video für die KI-Fehlerliste (statt Kamera).
    @State private var stillImages: [UIImage] = []

    var body: some View {
        @Bindable var session = session
        TabShell(
            tabs: [
                ShellTab(id: "history", title: T("tab.history"), systemImage: "clock.arrow.circlepath") {
                    HistoryScreen(onStart: { tab = "training" })
                        .id(unitRaw)
                },
                ShellTab(id: "training", title: T("tab.training"), systemImage: "dumbbell.fill") {
                    TrainingScreen(onTechnique: { startCheck(nil) })
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeScreen()
                        .id(unitRaw)
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Kein schwebender Knopf: Training startet über den großen Knopf auf „Training“,
            // die Technik-Prüfung über die Übungs-Seite (Soll P1, V1).
            hidesScanButtonOn: ["history", "training", "me"],
            onScan: { startCheck(nil) }
        )
        .fullScreenCover(isPresented: $session.isPresented) {
            ActiveWorkoutView(onSaved: { workout in
                let id = workout.id
                // Zusammenfassung erst, wenn das Training-Fenster zu ist.
                Task {
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    summaryID = SummaryRoute(id: id)
                }
            })
        }
        .sheet(item: $summaryID, onDismiss: offerPaywallAfterFirstWorkout) { route in
            WorkoutSummaryView(workoutID: route.id, onClose: { summaryID = nil })
        }
        .onChange(of: launcher.request) { _, request in
            guard let request else { return }
            launcher.request = nil
            // Erst schließen, was offen ist (laufendes Training, Blätter), dann die Technik-Prüfung öffnen.
            session.isPresented = false
            Task {
                try? await Task.sleep(nanoseconds: 650_000_000)
                startCheck(request.exercise)
            }
        }
        .badgeCelebration(store: badges)
        // Vor der Kamera: Übung wählen und Handy richtig aufstellen.
        .sheet(isPresented: $showPicker, onDismiss: {
            if scanAfterPicker {
                scanAfterPicker = false
                showScan = true
            } else if let video = videoAfterPicker {
                videoAfterPicker = nil
                pickedVideo = video
            }
        }) {
            ExercisePickerSheet(initial: exercise, onStart: { picked in
                exercise = picked
                scanAfterPicker = true
                showPicker = false
            }, onVideo: { picked, movie in
                exercise = picked
                videoAfterPicker = movie
                showPicker = false
            }, onTimerPhoto: { picked, image in
                // Foto vom Selbstauslöser: geht wie ein Standbild in den Analyse-Ablauf (Zustimmung, Senden).
                exercise = picked
                stillImages = [image]
                scanAfterPicker = true
                showPicker = false
            })
            .presentationDetents([.large])
        }
        // Video: wird nur auf dem iPhone ausgewertet.
        .fullScreenCover(item: $pickedVideo, onDismiss: {
            if scanAfterPicker {
                scanAfterPicker = false
                showScan = true
            }
        }) { movie in
            VideoReportView(movie: movie.url, exercise: exercise, onClose: { pickedVideo = nil }, onPhoto: { picked in
                exercise = picked
                stillImages = []
                scanAfterPicker = true
                pickedVideo = nil
            }, onAnalyzeStill: { picked, still in
                exercise = picked
                stillImages = [still]
                scanAfterPicker = true
                pickedVideo = nil
            })
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            stillImages = []
            if reopenPicker {
                reopenPicker = false
                showPicker = true
            }
        }) {
            ScanFlowView<TechniqueAnalysis, TechniqueResultView>(
                config: AppRecipe.scanConfig(exercise: exercise, plan: planStore.plan,
                                             previous: checks.first { $0.exercise == exercise.rawValue && $0.source == "photo" }),
                presetImages: stillImages,
                countsAsScan: { $0.countsAsCheck },
                onClose: { showScan = false }
            ) { scan in
                TechniqueResultView(images: scan.images, analysis: scan.output, chosen: exercise, isDemo: scan.isDemo,
                                    onDone: scan.close, onRetake: scan.retake,
                                    question: scan.question, onAsk: scan.ask,
                                    onOtherExercise: {
                                        scan.close()
                                        reopenPicker = true
                                    })
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .overlay {
            if let kind = ScreenshotSupport.shotView {
                ScreenshotPreview(kind: kind)
            } else if let kind = ScreenshotSupport.shotVideo {
                // Video-Bericht mit Beispielwerten (`-shotVideo`), ohne echtes Video.
                ZStack {
                    Color(uiColor: .systemBackground).ignoresSafeArea()
                    VideoReportView(movie: FileManager.default.temporaryDirectory.appendingPathComponent("setfolio-shot.mov"),
                                    exercise: .squat, onClose: {}, onPhoto: { _ in }, preset: DemoVideo.phase(kind))
                }
            } else if let kind = ScreenshotSupport.shotScreen {
                ScreenshotScreen(kind: kind)
            }
        }
        // Öffnet den Analyse-Ablauf für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // 1.0 ohne KI-Foto-Prüfung: nur mit `-featureAIPhoto YES` (Bildschirmfotos des Foto-Ablaufs).
            guard Features.aiPhotoCheck else { return }
            exercise = planStore.plan?.exercises.first ?? .squat
            showScan = true
        }
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            // Nach dem Fragebogen geht es zum Tagebuch, nicht mehr direkt zur Kamera (Tagebuch zuerst).
            FirstCheck.pending = false
        }
        .task {
            await prepareScreenshotRun()
        }
        // Zurück aus dem Hintergrund: abgelaufene Pause aufräumen, auch wenn das Training verkleinert ist.
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            session.customNames = Dictionary(customLifts.map { ($0.liftID, $0.name) }, uniquingKeysWith: { first, _ in first })
            session.refreshRest()
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo`, `-shotWorkout`, `-shotScreen` …), im normalen Betrieb ohne Wirkung.
    /// Läuft erst nach dem ersten Bild: Beim ersten Start mit leerem Speicher dauert das Anlegen der Beispiel-Daten
    /// (Trainings, gezeichnete Beispielbilder) spürbar. Vorher lief es in `onAppear` vor dem ersten Bild, und das Foto
    /// `3-training` (Lauf 50051309321) blieb weiß.
    @MainActor
    private func prepareScreenshotRun() async {
        let defaults = UserDefaults.standard
        let screen = ScreenshotSupport.shotScreen
        let wantsWorkout = defaults.bool(forKey: "shotWorkout") || screen == "finish"
        guard defaults.bool(forKey: "seedDemo") || wantsWorkout || defaults.bool(forKey: "showPicker") else { return }
        try? await Task.sleep(nanoseconds: 50_000_000)
        ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
        if screen == "faults" { ScreenshotSupport.addDemoVideoCheck(context: context) }
        if wantsWorkout {
            // Laufendes Training (`-shotWorkout YES`): Einsteiger-Plan A mit Vorwerten starten. Vorwerte direkt aus dem
            // Speicher lesen, weil die Liste `workouts` frisch angelegte Beispiel-Trainings noch nicht enthält.
            let plan = StarterPlan.all[0]
            let stored = (try? context.fetch(FetchDescriptor<Workout>())) ?? workouts
            // Laufendes Training aus einem früheren Foto (andere Sprache) verwerfen und neu beginnen.
            if session.current != nil { session.discard() }
            session.start(title: plan.title, routineID: nil, items: plan.items) { liftID in
                LogMath.previousSets(liftID: liftID, before: .now, in: stored)
            }
            if screen == "finish" {
                // Speichern-Seite: einige Sätze erledigt, das Training läuft seit 48 Minuten, Fenster zu.
                session.current?.start = Date.now.addingTimeInterval(-48 * 60)
                completeShotSets(6, restAfterLast: false)
                session.isPresented = false
            } else if ScreenshotSupport.shotRest {
                // Pausen-Uhr: erster Satz abgehakt, die Pause läuft.
                completeShotSets(1, restAfterLast: true)
            }
        } else if defaults.bool(forKey: "seedDemo"), session.current != nil {
            // Andere Bildschirmfotos ohne übrig gebliebenes Training aus einem früheren Foto.
            session.discard()
        }
        if defaults.bool(forKey: "showPicker") { showPicker = true }
    }

    /// Hakt für Bildschirmfotos die ersten `count` Sätze ab (Gewicht vom letzten Mal, Ziel-Wiederholungen).
    @MainActor
    private func completeShotSets(_ count: Int, restAfterLast: Bool) {
        guard let entries = session.current?.entries else { return }
        var left = count
        for entry in entries where left > 0 {
            for set in entry.sets where left > 0 {
                var filled = set
                filled.reps = filled.reps ?? (entry.targetReps ?? 8)
                left -= 1
                session.toggleDone(filled, in: entry.id, rest: restAfterLast && left == 0)
            }
        }
    }

    private func offerPaywallAfterFirstWorkout() {
        guard !paywallShown, !core.purchases.hasAccess, workouts.count >= 1 else { return }
        paywallShown = true
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            core.isPaywallPresented = true
        }
    }

    /// Mit bekannter Übung direkt zur Kamera, sonst erst die Auswahl. Ohne KI-Foto-Prüfung (Version 1.0, `Features`)
    /// führt jeder Weg zur Auswahl im Video-Modus, mit der gewünschten Übung vorgewählt.
    private func startCheck(_ chosen: Exercise?) {
        if let chosen {
            exercise = chosen
        }
        if chosen != nil, Features.aiPhotoCheck {
            showScan = true
        } else {
            showPicker = true
        }
    }
}

/// Kennung der Zusammenfassung nach dem Speichern.
struct SummaryRoute: Identifiable {
    let id: UUID
}

/// Auswahl der Übung und Aufbau-Hilfe, bevor die Kamera aufgeht.
struct ExercisePickerSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]

    let initial: Exercise
    let onStart: (Exercise) -> Void
    let onVideo: (Exercise, PickedMovie) -> Void
    let onTimerPhoto: (Exercise, UIImage) -> Void
    @State private var selected: Exercise?
    @State private var videoItem: PhotosPickerItem?
    @State private var loadingVideo = false
    @State private var videoFailed = false
    @State private var showVideoLibrary = false
    @State private var timerMode: TimerCamera.Mode?

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
    /// Version 1.0 ohne KI-Foto-Prüfung: nur Video (Aufnahme mit Selbstauslöser oder aus Fotos), ausgewertet auf dem iPhone.
    private var videoOnly: Bool { !Features.aiPhotoCheck }

    private var ordered: [Exercise] {
        let mine = planStore.plan?.exercises ?? []
        return mine + Exercise.allCases.filter { !mine.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(videoOnly ? T("picker.sub.video") : T("picker.sub")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(ordered) { exercise in
                            tile(exercise)
                        }
                    }
                    SectionHeader(T("picker.setup"))
                    Card { SetupGuide(exercise: selected, videoMode: videoOnly) }
                    if !videoOnly {
                        Label(T("privacy.photo"), systemImage: "lock.shield")
                            .font(Brand.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    if videoOnly {
                        // Ohne KI-Foto-Prüfung ist das Video der Hauptweg (Aufnahme oder Auswahl aus Fotos).
                        videoMenu(T("picker.primary.video"))
                            .buttonStyle(.primary)
                    } else {
                        Button {
                            if let selected { onStart(selected) }
                        } label: {
                            Label(T("picker.start"), systemImage: "camera.fill")
                        }
                        .buttonStyle(.primary)
                        HStack(spacing: 10) {
                            if TimerCamera.isAvailable {
                                Button {
                                    timerMode = .photo
                                } label: {
                                    Label(T("picker.timer"), systemImage: "timer")
                                }
                                .buttonStyle(.secondary)
                            }
                            videoMenu(T("picker.video"))
                                .buttonStyle(.secondary)
                        }
                    }
                    Text(T("picker.video.d")).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .disabled(selected == nil)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .photosPicker(isPresented: $showVideoLibrary, selection: $videoItem, matching: .videos)
            .fullScreenCover(item: $timerMode) { mode in
                let exercise = selected ?? initial
                TimerCamera(mode: mode, exercise: exercise) { output in
                    timerMode = nil
                    switch output {
                    case .photo(let image)?: onTimerPhoto(exercise, image)
                    case .video(let movie)?: onVideo(exercise, movie)
                    case nil: break
                    }
                }
                .ignoresSafeArea()
            }
            .alert(T("video.fail.read"), isPresented: $videoFailed) {
                Button(T("common.close"), role: .cancel) {}
            }
            .onChange(of: videoItem) { _, item in
                guard let item, let exercise = selected else { return }
                loadingVideo = true
                Task {
                    let movie = try? await item.loadTransferable(type: PickedMovie.self)
                    loadingVideo = false
                    videoItem = nil
                    if let movie { onVideo(exercise, movie) } else { videoFailed = true }
                }
            }
        }
        .onAppear { if selected == nil { selected = initial } }
    }

    /// Video aufnehmen (Selbstauslöser, falls eine Kamera da ist) oder aus Fotos wählen.
    private func videoMenu(_ title: String) -> some View {
        Menu {
            if TimerCamera.isAvailable {
                Button {
                    timerMode = .video
                } label: {
                    Label(T("picker.record"), systemImage: "record.circle")
                }
            }
            Button {
                showVideoLibrary = true
            } label: {
                Label(T("picker.video.library"), systemImage: "photo.on.rectangle")
            }
        } label: {
            Label(loadingVideo ? T("picker.video.loading") : title, systemImage: "video.fill")
        }
        .menuStyle(.button)
        .disabled(loadingVideo)
    }

    private func tile(_ exercise: Exercise) -> some View {
        let last = checks.first { $0.exercise == exercise.rawValue }
        let isSelected = selected == exercise
        return Button {
            Haptics.tick()
            selected = exercise
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: exercise.symbol)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(isSelected ? theme.onAccent : Brand.accentText)
                        .frame(width: 44, height: 44)
                        .background(isSelected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Circle())
                    Spacer()
                    if let last {
                        FaultCountBadge(count: last.faultCount, size: 30)
                    }
                }
                Text(exercise.title).font(Brand.font(.headline)).foregroundStyle(.primary)
                Text(last.map { T("picker.last", $0.date.relativeNamed) } ?? T("picker.new"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(selected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
