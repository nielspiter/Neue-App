import SwiftUI
import SwiftData
import PhotoCore

/// Speichern-Seite: Titel, Notiz, Gefühl 1–5. Keine Sichtbarkeit: das Tagebuch ist privat.
struct FinishWorkoutSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(WorkoutSession.self) private var session
    let onSave: (String, String, Int) -> Void

    @State private var title = ""
    @State private var note = ""
    @State private var feeling = 0

    var body: some View {
        NavigationStack {
            Form {
                if let current = session.current {
                    Section {
                        LabeledContent(T("detail.duration"), value: LogMath.duration(current.endForSaving().timeIntervalSince(current.start)))
                        LabeledContent(T("detail.volume"), value: LogMath.volume(current.volume))
                        LabeledContent(T("detail.sets"), value: "\(current.doneSetCount)")
                    }
                    if let last = current.forgottenEnd() {
                        Section {
                            Text(T("finish.forgotten", last.text(date: .omitted, time: .shortened))).foregroundStyle(.secondary)
                        }
                    }
                    let open = current.entries.reduce(0) { $0 + $1.sets.filter { !$0.done }.count }
                    if open > 0 {
                        Section {
                            Text(T("finish.open", open)).foregroundStyle(.secondary)
                        }
                    }
                }
                // Ohne Abschnitts-Überschrift: „Titel“ steht nur einmal, als Platzhalter im Feld (Freigabe vierte Runde, Foto `8`).
                Section {
                    TextField(T("finish.title"), text: $title)
                    TextField(T("finish.note"), text: $note, axis: .vertical).lineLimit(2...6)
                }
                Section(T("finish.feeling")) {
                    AdaptiveStack(spacing: 6) {
                        ForEach(1...5, id: \.self) { value in
                            Button {
                                feeling = feeling == value ? 0 : value
                                Haptics.tick()
                            } label: {
                                Text(Feeling.label(value))
                                    .font(Brand.font(.subheadline, weight: feeling == value ? .medium : .regular))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .padding(.horizontal, 4)
                                    .foregroundStyle(feeling == value ? Brand.page : Brand.ink)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .background(feeling == value ? Brand.ink : Brand.surface2,
                                                in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(feeling == value ? .isSelected : [])
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Brand.page)
            .navigationTitle(T("finish.nav"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("finish.save")) {
                    let clean = title.trimmingCharacters(in: .whitespaces)
                    onSave(clean.isEmpty ? (session.current?.title ?? WorkoutSession.defaultTitle()) : clean, note, feeling)
                }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Brand.page, ignoresSafeAreaEdges: .bottom)
            }
            .onAppear { if title.isEmpty { title = session.current?.title ?? "" } }
        }
    }
}

/// Nach dem Speichern: was heute bewegt wurde, groß und ruhig. Darunter die Stange der besten Steigerung, dann alle Übungen.
struct WorkoutSummaryView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var savedAsRoutine = false
    @State private var limitAlert = false
    /// Die Stange biegt sich beim Erscheinen einmal unter dem Gewicht.
    @State private var loaded = false
    let workoutID: UUID
    let onClose: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                if let workout = workouts.first(where: { $0.id == workoutID }) {
                    content(workout)
                }
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button(T("common.done"), action: onClose)
                    .buttonStyle(AccentButtonStyle(fullWidth: true))
                    .thumbPanel()
            }
        }
    }

    /// Übung für das große Bild: die mit der größten Steigerung, sonst die schwerste.
    static func highlight(_ lifted: [LiftLoad.Lifted]) -> LiftLoad.Lifted? {
        func gain(_ item: LiftLoad.Lifted) -> Double {
            guard let kg = item.kg, let before = item.before, before > 0 else { return 0 }
            return (kg - before) / before
        }
        if let best = lifted.filter(\.isMore).max(by: { gain($0) < gain($1) }) { return best }
        return lifted.filter { $0.kg != nil }.max { ($0.kg ?? 0) < ($1.kg ?? 0) }
    }

    private func content(_ workout: Workout) -> some View {
        let number = workouts.filter { $0.start <= workout.start }.count
        let records = LogMath.newRecords(in: workout, all: workouts, custom: custom)
        let lifted = LiftLoad.byWorkout(workouts)[workout.id] ?? []
        let top = Self.highlight(lifted)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("summary.number", number))
                    .font(Brand.font(.body))
                    .foregroundStyle(.secondary)
                Text(workout.volume > 0 ? LogMath.volume(workout.volume) : LogMath.duration(workout.duration))
                    .font(Brand.big(76))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                Text(workout.volume > 0 ? T("summary.moved") : T("summary.trained"))
                    .font(Brand.font(.title3))
                    .foregroundStyle(Brand.ink)
            }
            .padding(.top, 28)
            .accessibilityElement(children: .combine)

            if let top { hero(top) }
            otherRecords(records)

            Text(T("summary.line", LogMath.duration(workout.duration), workout.doneSetCount))
                .font(Brand.font(.subheadline))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .padding(.top, 24)
                .padding(.bottom, 6)
            WorkoutLifts(workout: workout, lifted: lifted, custom: custom)

            // Freies Training als Vorlage behalten (wie im Video-Katalog bei Strong: „Save as Template?“).
            if workout.routineID == nil, !LogMath.routineItems(from: workout.entries).isEmpty {
                Button {
                    saveAsRoutine(workout)
                } label: {
                    Text(savedAsRoutine ? T("summary.routine.saved") : T("summary.routine.save"))
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(savedAsRoutine ? Color.secondary : Brand.accentText)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(savedAsRoutine)
                .alert(T("limit.routines.title"), isPresented: $limitAlert) {
                    Button(T("limit.show")) { core.isPaywallPresented = true }
                    Button(T("common.close"), role: .cancel) {}
                } message: {
                    Text(T("limit.routines.msg", FreeLimits.routines))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }
}

extension WorkoutSummaryView {
    fileprivate func hero(_ item: LiftLoad.Lifted) -> some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let kg = item.kg ?? 0
        return VStack(alignment: .leading, spacing: 4) {
            LoadBar(plates: LiftLoad.plates(kg: item.kg, previous: item.before, equipment: lift.equipment),
                    bend: loaded || reduceMotion ? LiftLoad.bend(kg: item.kg) : 0, style: .large, colors: .app)
                .frame(height: 170)
                .onAppear {
                    withAnimation(.spring(response: 0.7, dampingFraction: 0.55).delay(0.25)) { loaded = true }
                }
            Text(lift.name + ": " + WeightUnit.current.format(kg))
                .font(Brand.heading(.title2))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
            if item.isMore, let before = item.before {
                Text(T("summary.more", LoadText.difference(from: before, to: kg)))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accentText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    /// Weitere Rekorde ohne mehr Gewicht (Wiederholungen, Zeit, geschätztes Maximum) als ruhige Zeilen.
    @ViewBuilder
    fileprivate func otherRecords(_ records: [(liftID: String, kind: String)]) -> some View {
        let rest = records.filter { $0.kind != "heaviest" }
        ForEach(Array(rest.enumerated()), id: \.offset) { _, record in
            Text(LiftLibrary.lift(record.liftID, custom: custom).name + ": " + T("record.kind.\(record.kind)"))
                .font(Brand.font(.subheadline, weight: .medium))
                .foregroundStyle(Brand.accentText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }

    fileprivate func saveAsRoutine(_ workout: Workout) {
        guard core.purchases.hasAccess || routines.count < FreeLimits.routines else {
            limitAlert = true
            return
        }
        context.insert(Routine(name: workout.title, items: LogMath.routineItems(from: workout.entries)))
        try? context.save()
        Haptics.tap()
        savedAsRoutine = true
    }
}

/// Einstellungen der Pausen-Uhr (Standard-Pause, Mitteilung am Ende).
struct RestSettingsSection: View {
    @Environment(WorkoutSession.self) private var session
    @State private var seconds = 90
    @State private var permission: RestAlert.Permission = .unknown
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Section {
            Picker(T("rest.default"), selection: $seconds) {
                Text(T("rest.off")).tag(0)
                ForEach([60, 90, 120, 150, 180, 240], id: \.self) { value in
                    Text(LogMath.clock(TimeInterval(value))).tag(value)
                }
            }
            .onChange(of: seconds) { _, value in session.restDefault = value }
            // Immer der echte Stand: nie „an“, wenn iOS die Mitteilungen gesperrt hat.
            switch permission {
            case .allowed:
                Text(T("rest.notify.on")).foregroundStyle(.secondary)
            case .denied:
                Text(T("rest.denied")).foregroundStyle(.secondary)
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    Link(T("rest.denied.open"), destination: url)
                }
            case .notAsked, .unknown:
                Button(T("rest.notify")) {
                    Task {
                        permission = await RestAlert.ask()
                        session.rescheduleRestAlert()
                    }
                }
            }
        } header: {
            Text(T("rest.title"))
        } footer: {
            Text(T("rest.footer"))
        }
        .onAppear { seconds = session.restDefault }
        .task(id: scenePhase) { permission = await RestAlert.permission() }
    }
}
