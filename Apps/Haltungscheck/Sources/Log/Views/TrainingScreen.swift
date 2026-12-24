import SwiftUI
import SwiftData
import PhotoCore

/// Gratis-Grenzen des Tagebuchs (Soll Abschnitt 11). Verlauf und Trainings sind nie begrenzt.
enum FreeLimits {
    static let routines = 3
    static let customLifts = 7
}

/// Reiter „Training“: oben groß die nächste fällige Routine mit dem einen gefüllten Knopf „Starten“, darunter zwei Zeilen
/// (Leeres Training, Technik prüfen), die Routinen als schlichte Liste und die Einsteiger-Pläne.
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
    @State private var deleting: Routine?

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
                VStack(alignment: .leading, spacing: 0) {
                    // Läuft ein Training, gibt es nur einen Hauptknopf: Fortsetzen.
                    if session.current != nil {
                        ResumeCard().padding(.top, 8)
                    } else if let next = NextUp.find(routines: routines, workouts: workouts) {
                        nextHero(next)
                    }
                    VStack(spacing: 0) {
                        Button {
                            Haptics.tap()
                            session.startEmpty()
                        } label: {
                            textRow(T("train.tile.empty"))
                        }
                        .disabled(session.current != nil)
                        .opacity(session.current != nil ? 0.4 : 1)
                        Divider().overlay(Brand.line)
                        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): die Zeile öffnet die Auswahl im Video-Modus.
                        Button(action: onTechnique) { textRow(T("train.technique")) }
                        Divider().overlay(Brand.line)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 20)

                    HStack(alignment: .firstTextBaseline) {
                        Text(T("train.routines")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer(minLength: 8)
                        Button {
                            newRoutine()
                        } label: {
                            Text(T("train.routine.new"))
                                .font(Brand.font(.subheadline, weight: .medium))
                                .foregroundStyle(Brand.accentText)
                                .frame(minHeight: 44)
                        }
                    }
                    .padding(.top, 28)
                    if routines.isEmpty {
                        Text(T("train.routines.empty")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(folders, id: \.self) { folder in
                        ForEach(routines.filter { $0.folder == folder }) { routine in
                            routineRow(routine)
                            Divider().overlay(Brand.line)
                        }
                    }

                    HStack(alignment: .firstTextBaseline) {
                        Text(T("train.starters")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer(minLength: 8)
                        Text(T("train.starters.free")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    .padding(.top, 28)
                    .padding(.bottom, 12)
                    FlowLayout(spacing: 8) {
                        ForEach(StarterPlan.all) { plan in
                            Button { starter = plan } label: { starterChip(plan) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.training"))
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog(T("routine.delete.q", deleting?.name ?? ""), isPresented: Binding(
                get: { deleting != nil }, set: { if !$0 { deleting = nil } }
            ), titleVisibility: .visible) {
                Button(T("routine.delete"), role: .destructive) {
                    if let deleting {
                        context.delete(deleting)
                        try? context.save()
                    }
                    deleting = nil
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("routine.delete.msg"))
            }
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

    // MARK: Als Nächstes

    private func nextHero(_ next: NextUp) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("next.title"))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(.secondary)
                Text(next.routine.name)
                    .font(Brand.headingBig(44))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Text(next.shortDetail)
                    .font(Brand.font(.body))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            Button(T("routine.start")) {
                NextUp.start(next.routine, session: session, workouts: workouts)
            }
            .buttonStyle(AccentButtonStyle(fullWidth: true))
            .padding(.top, 16)
            .accessibilityLabel(T("next.start.a11y", next.routine.name))
        }
        .padding(.top, 20)
    }

    private func textRow(_ title: String) -> some View {
        HStack {
            Text(title).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
            Spacer(minLength: 8)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary).accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Routinen

    private func routineDetail(_ routine: Routine) -> String {
        let names = routine.items.map { LiftLibrary.lift($0.liftID, custom: custom).name }.joined(separator: ", ")
        return routine.folder.isEmpty ? names : routine.folder + " · " + names
    }

    private func routineRow(_ routine: Routine) -> some View {
        let items = routine.items
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(routine.name).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink).lineLimit(2)
                Text(routineDetail(routine))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Menu {
                Button { editing = RoutineDraft(routine: routine) } label: { Label(T("routine.edit"), systemImage: "pencil") }
                Button(role: .destructive) { deleting = routine } label: { Label(T("routine.delete"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("routine.more"))
            Button {
                start(title: routine.name, routineID: routine.id, items: items)
            } label: {
                Image(systemName: "play")
                    .font(.title3)
                    .foregroundStyle(Brand.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(session.current != nil)
            .opacity(session.current != nil ? 0.4 : 1)
            .accessibilityLabel(T("next.start.a11y", routine.name))
        }
        .padding(.vertical, 10)
        .frame(minHeight: 64)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func starterChip(_ plan: StarterPlan) -> some View {
        Text(plan.title)
            .font(Brand.font(.subheadline, weight: .medium))
            .foregroundStyle(Brand.ink)
            .lineLimit(1)
            .padding(.horizontal, 16)
            .frame(minHeight: 44)
            .background(Brand.surface2, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(plan.title + ", " + T("starter.count", plan.items.count))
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
                            Text(lift.measure == .time ? "\(item.sets) × " + SetText.time(item.reps) : T("routine.sets.reps", item.sets, item.reps))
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
    @Environment(WorkoutSession.self) private var session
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
                            if lift.countsMinutes {
                                Stepper(T("routine.minutes", item.reps / 60), value: $item.reps, in: 60...10_800, step: 60)
                            } else {
                                Stepper(lift.measure == .time ? T("routine.seconds", item.reps) : T("routine.reps", item.reps),
                                        value: $item.reps, in: (lift.measure == .time ? 5 : 1)...(lift.measure == .time ? 600 : 100),
                                        step: lift.measure == .time ? 5 : 1)
                            }
                            Picker(T("rest.title"), selection: restBinding($item.restSeconds)) {
                                Text(T("rest.exercise.standard", restDefaultText)).tag(-1)
                                ForEach(LogMath.restChoices, id: \.self) { value in
                                    Text(LogMath.clock(TimeInterval(value))).tag(value)
                                }
                            }
                            .pickerStyle(.menu)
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
                        return RoutineItem.fresh(lift)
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

    /// Pause je Übung im Picker: -1 steht für „Standard“ (`nil`).
    private func restBinding(_ value: Binding<Int?>) -> Binding<Int> {
        Binding<Int>(get: { value.wrappedValue ?? -1 }, set: { value.wrappedValue = $0 < 0 ? nil : $0 })
    }

    private var restDefaultText: String {
        session.restDefault > 0 ? LogMath.clock(TimeInterval(session.restDefault)) : T("rest.off")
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
