import SwiftUI
import SwiftData
import PhotoCore

/// Speichern-Seite: Titel, Notiz, Gefühl 1–5. Keine Sichtbarkeit: das Tagebuch ist privat.
struct FinishWorkoutSheet: View {
    @Environment(\.theme) private var theme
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
                            Label(T("finish.open", open), systemImage: "info.circle").foregroundStyle(.secondary)
                        }
                    }
                }
                // Ohne Abschnitts-Überschrift: „Titel“ steht nur einmal, als Platzhalter im Feld (Freigabe vierte Runde, Foto `8`).
                Section {
                    TextField(T("finish.title"), text: $title)
                    TextField(T("finish.note"), text: $note, axis: .vertical).lineLimit(2...6)
                }
                Section(T("finish.feeling")) {
                    AdaptiveStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { value in
                            Button {
                                feeling = feeling == value ? 0 : value
                                Haptics.tick()
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: Feeling.symbols[value]).font(.title3)
                                    Text(Feeling.label(value)).font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
                                }
                                .foregroundStyle(feeling == value ? Brand.accentText : Color.secondary)
                                .frame(maxWidth: .infinity, minHeight: 52)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(feeling == value ? .isSelected : [])
                        }
                    }
                }
            }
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
                .background(.bar)
            }
            .onAppear { if title.isEmpty { title = session.current?.title ?? "" } }
        }
    }
}

/// Zusammenfassung nach dem Speichern: n-tes Training, Wochen-Serie, Dauer, Volumen, neue Rekorde.
struct WorkoutSummaryView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var savedAsRoutine = false
    @State private var limitAlert = false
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
            .safeAreaInset(edge: .bottom) {
                Button(T("common.done"), action: onClose)
                    .buttonStyle(.primary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(.bar)
            }
        }
    }

    private func content(_ workout: Workout) -> some View {
        let number = workouts.filter { $0.start <= workout.start }.count
        let records = LogMath.newRecords(in: workout, all: workouts, custom: custom)
        let streak = LogMath.weekStreak(workouts)
        return VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 8) {
                MotionArcShape(height: 1)
                    .stroke(theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 120, height: 64)
                    .accessibilityHidden(true)
                Text(T("summary.number", number)).font(Brand.heading(.title2)).multilineTextAlignment(.center)
                Text(streak == 1 ? T("streak.one") : T("streak.many", streak))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)

            AdaptiveStack(spacing: 10) {
                StatTile(value: LogMath.duration(workout.duration), label: T("detail.duration"), systemImage: "clock")
                StatTile(value: LogMath.volume(workout.volume), label: T("detail.volume"), systemImage: "scalemass")
                StatTile(value: "\(workout.doneSetCount)", label: T("detail.sets"), systemImage: "checkmark.circle")
            }

            if !records.isEmpty {
                SectionHeader(T("summary.records"))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(records.enumerated()), id: \.offset) { _, record in
                            Label {
                                Text(LiftLibrary.lift(record.liftID, custom: custom).name + " · " + T("record.kind.\(record.kind)"))
                            } icon: {
                                Image(systemName: "trophy").foregroundStyle(Brand.record)
                            }
                        }
                    }
                }
            } else if number > 1 {
                Text(T("summary.norecords")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
            }

            SectionHeader(T("summary.exercises"))
            WorkoutCard(workout: workout, custom: custom, records: records.count)

            // Freies Training als Vorlage behalten (wie im Video-Katalog bei Strong: „Save as Template?“).
            if workout.routineID == nil, !LogMath.routineItems(from: workout.entries).isEmpty {
                Button {
                    saveAsRoutine(workout)
                } label: {
                    Label(savedAsRoutine ? T("summary.routine.saved") : T("summary.routine.save"),
                          systemImage: savedAsRoutine ? "checkmark" : "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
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
