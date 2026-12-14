import SwiftUI
import SwiftData
import PhotoCore

/// Gratis-Grenzen des Tagebuchs (Soll Abschnitt 11). Verlauf und Trainings sind nie begrenzt.
enum FreeLimits {
    static let routines = 3
    static let customLifts = 7
}

/// Reiter „Training“ (Entwurf Leiste-A1): großer Knopf „Leeres Training“, eigene Routinen in Ordnern, Einsteiger-Pläne.
struct TrainingScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WorkoutSession.self) private var session
    @Query(sort: \Routine.created) private var routines: [Routine]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    let onTechnique: () -> Void

    @State private var editing: RoutineDraft?
    @State private var starter: StarterPlan?
    @State private var limitAlert = false

    private var folders: [String] {
        Array(Set(routines.map(\.folder))).sorted { a, b in
            // Routinen ohne Ordner zuerst.
            if a.isEmpty != b.isEmpty { return a.isEmpty }
            return a.localizedCaseInsensitiveCompare(b) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.current != nil {
                        ResumeCard()
                    } else {
                        Button {
                            Haptics.tap()
                            session.startEmpty()
                        } label: {
                            Label(T("train.empty"), systemImage: "plus")
                        }
                        .buttonStyle(.primary)
                    }

                    HStack {
                        SectionHeader(T("train.routines"))
                        Button {
                            newRoutine()
                        } label: {
                            Label(T("train.routine.new"), systemImage: "plus.circle.fill")
                                .font(theme.font(.subheadline, weight: .semibold))
                        }
                        .padding(.top, 8)
                    }
                    if routines.isEmpty {
                        Text(T("train.routines.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    ForEach(folders, id: \.self) { folder in
                        VStack(alignment: .leading, spacing: 8) {
                            if !folder.isEmpty {
                                Label(folder, systemImage: "folder.fill")
                                    .font(theme.font(.subheadline, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }
                            ForEach(routines.filter { $0.folder == folder }) { routine in
                                routineCard(routine)
                            }
                        }
                    }

                    SectionHeader(T("train.starters"), trailing: T("train.starters.free"))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(StarterPlan.all) { plan in
                                Button { starter = plan } label: { starterTile(plan) }
                                    .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 2)
                    }

                    Button(action: onTechnique) {
                        HStack(spacing: 12) {
                            Image(systemName: "figure.strengthtraining.functional")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(theme.accent)
                                .frame(width: 44, height: 44)
                                .background(theme.accent.opacity(0.12), in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("train.technique")).font(theme.font(.headline)).foregroundStyle(.primary)
                                Text(T("train.technique.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.training"))
            .sheet(item: $editing) { draft in
                RoutineEditor(draft: draft)
            }
            .sheet(item: $starter) { plan in
                StarterPlanSheet(plan: plan, onStart: {
                    starter = nil
                    start(title: plan.title, routineID: nil, items: plan.items)
                }, onCopy: {
                    starter = nil
                    if canAddRoutine {
                        context.insert(Routine(name: plan.title, items: plan.items))
                        try? context.save()
                    } else {
                        limitAlert = true
                    }
                })
                .presentationDetents([.medium, .large])
            }
            .alert(T("limit.routines.title"), isPresented: $limitAlert) {
                Button(T("limit.show")) { core.isPaywallPresented = true }
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("limit.routines.msg", FreeLimits.routines))
            }
        }
    }

    private var canAddRoutine: Bool { core.purchases.hasAccess || routines.count < FreeLimits.routines }

    private func newRoutine() {
        if canAddRoutine {
            editing = RoutineDraft(routine: nil)
        } else {
            limitAlert = true
        }
    }

    private func start(title: String, routineID: UUID?, items: [RoutineItem]) {
        Haptics.tap()
        session.start(title: title, routineID: routineID, items: items) { liftID in
            LogMath.previousSets(liftID: liftID, before: .now, in: workouts)
        }
    }

    private func routineCard(_ routine: Routine) -> some View {
        let items = routine.items
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(routine.name).font(theme.font(.headline))
                Spacer()
                Menu {
                    Button { editing = RoutineDraft(routine: routine) } label: { Label(T("routine.edit"), systemImage: "pencil") }
                    Button(role: .destructive) {
                        context.delete(routine)
                        try? context.save()
                    } label: { Label(T("routine.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle").font(.title3).foregroundStyle(.secondary)
                }
                .accessibilityLabel(T("routine.more"))
            }
            Text(items.map { LiftLibrary.lift($0.liftID, custom: custom).name }.joined(separator: ", "))
                .font(theme.font(.subheadline))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Button {
                start(title: routine.name, routineID: routine.id, items: items)
            } label: {
                Label(T("routine.start"), systemImage: "play.fill")
            }
            .buttonStyle(.secondary)
            .disabled(session.current != nil)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func starterTile(_ plan: StarterPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "list.bullet.rectangle")
                .font(.title3.weight(.semibold))
                .foregroundStyle(theme.accent)
            Text(plan.title).font(theme.font(.headline)).foregroundStyle(.primary).lineLimit(2)
            Text(T("starter.count", plan.items.count)).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(width: 150, height: 120, alignment: .topLeading)
        .cardSurface()
    }
}

/// Einsteiger-Plan ansehen, starten oder als eigene Routine übernehmen.
struct StarterPlanSheet: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session
    let plan: StarterPlan
    let onStart: () -> Void
    let onCopy: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(plan.detail).foregroundStyle(.secondary)
                }
                Section(T("starter.exercises")) {
                    ForEach(plan.items) { item in
                        let lift = LiftLibrary.lift(item.liftID)
                        HStack {
                            Label(lift.name, systemImage: lift.symbol)
                            Spacer()
                            Text(lift.measure == .time ? T("routine.sets.time", item.sets, item.reps) : T("routine.sets.reps", item.sets, item.reps))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                }
            }
            .navigationTitle(plan.title)
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button(T("routine.start"), action: onStart)
                        .buttonStyle(.primary)
                        .disabled(session.current != nil)
                    Button(T("starter.copy"), action: onCopy).buttonStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
            }
        }
    }
}

/// Entwurf einer Routine zum Bearbeiten (neu oder bestehend).
struct RoutineDraft: Identifiable {
    let id = UUID()
    let routine: Routine?
}

/// Routine anlegen oder ändern: Name, Ordner, Übungen mit Sätzen und Ziel-Wiederholungen.
struct RoutineEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]
    let draft: RoutineDraft

    @State private var name = ""
    @State private var folder = ""
    @State private var items: [RoutineItem] = []
    @State private var picking = false
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("routine.name"), text: $name)
                    TextField(T("routine.folder"), text: $folder)
                } footer: {
                    let existing = Array(Set(routines.map(\.folder).filter { !$0.isEmpty })).sorted()
                    if !existing.isEmpty {
                        Text(T("routine.folder.existing", existing.joined(separator: ", ")))
                    }
                }
                Section(T("starter.exercises")) {
                    ForEach($items) { $item in
                        let lift = LiftLibrary.lift(item.liftID, custom: custom)
                        VStack(alignment: .leading, spacing: 6) {
                            Label(lift.name, systemImage: lift.symbol)
                            Stepper(T("routine.sets", item.sets), value: $item.sets, in: 1...10)
                            Stepper(lift.measure == .time ? T("routine.seconds", item.reps) : T("routine.reps", item.reps),
                                    value: $item.reps, in: 1...(lift.measure == .time ? 600 : 100),
                                    step: lift.measure == .time ? 5 : 1)
                        }
                    }
                    .onDelete { items.remove(atOffsets: $0) }
                    .onMove { items.move(fromOffsets: $0, toOffset: $1) }
                    Button {
                        picking = true
                    } label: {
                        Label(T("workout.add"), systemImage: "plus")
                    }
                }
            }
            .navigationTitle(draft.routine == nil ? T("routine.new") : T("routine.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || items.isEmpty)
                }
            }
            .sheet(isPresented: $picking) {
                LiftPickerSheet { ids in
                    items.append(contentsOf: ids.map { id in
                        let lift = LiftLibrary.lift(id, custom: custom)
                        return RoutineItem(liftID: id, sets: 3, reps: lift.measure == .time ? 30 : 10)
                    })
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                if let routine = draft.routine {
                    name = routine.name
                    folder = routine.folder
                    items = routine.items
                }
            }
        }
    }

    private func save() {
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanFolder = folder.trimmingCharacters(in: .whitespaces)
        if let routine = draft.routine {
            routine.name = cleanName
            routine.folder = cleanFolder
            routine.items = items
        } else {
            context.insert(Routine(name: cleanName, folder: cleanFolder, items: items))
        }
        try? context.save()
        dismiss()
    }
}
