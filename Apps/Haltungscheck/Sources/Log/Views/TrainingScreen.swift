import SwiftUI
import SwiftData
import PhotoCore

/// Gratis-Grenzen des Tagebuchs (Soll Abschnitt 11). Verlauf und Trainings sind nie begrenzt.
enum FreeLimits {
    static let routines = 3
    static let customLifts = 7
}

/// Reiter „Training“ (Entwurf Leiste-3, „Als Nächstes“): Band mit der nächsten fälligen Routine und Starten über die ganze
/// Breite, zwei Kacheln (Leeres Training, Technik prüfen), Routinen als schlanke Liste mit Start-Kreis, Ordner als Zeile,
/// Einsteiger-Pläne als Chips.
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
                    }
                    if let next = NextUp.find(routines: routines, workouts: workouts) {
                        nextBand(next)
                    }
                    AdaptiveStack(spacing: 12) {
                        Button {
                            Haptics.tap()
                            session.startEmpty()
                        } label: {
                            actionTile(T("train.tile.empty"), T("train.tile.empty.d"), "plus")
                        }
                        .buttonStyle(.plain)
                        .disabled(session.current != nil)
                        .opacity(session.current != nil ? 0.5 : 1)
                        Button(action: onTechnique) {
                            // Version 1.0 ohne KI-Foto-Prüfung (`Features`): die Kachel öffnet die Auswahl im Video-Modus.
                            actionTile(T("train.technique"),
                                       Features.aiPhotoCheck ? T("train.tile.technique.d") : T("train.tile.technique.d.video"),
                                       "figure.strengthtraining.functional")
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(alignment: .firstTextBaseline) {
                        SectionHeader(T("train.routines"))
                        Button {
                            newRoutine()
                        } label: {
                            Label(T("train.routine.new"), systemImage: "plus")
                                .font(Brand.font(.subheadline, weight: .bold))
                        }
                    }
                    if routines.isEmpty {
                        Text(T("train.routines.empty")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    ForEach(folders, id: \.self) { folder in
                        routineGroup(folder)
                    }

                    SectionHeader(T("train.starters"), trailing: T("train.starters.free"))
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

    private func nextBand(_ next: NextUp) -> some View {
        AccentBand {
            VStack(alignment: .leading, spacing: 4) {
                Text(next.positionText.uppercased())
                    .font(Brand.font(.caption, weight: .bold))
                    .opacity(0.8)
                Text(next.routine.name)
                    .font(theme.number(.largeTitle))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(next.detailText)
                    .font(Brand.font(.subheadline, weight: .semibold))
                    .opacity(0.85)
            }
            .accessibilityElement(children: .combine)
            Button {
                NextUp.start(next.routine, session: session, workouts: workouts)
            } label: {
                Label(T("routine.start"), systemImage: "play.fill")
            }
            .buttonStyle(OnAccentButtonStyle(fullWidth: true))
            .disabled(session.current != nil)
            .accessibilityLabel(T("next.start.a11y", next.routine.name))
        }
    }

    private func actionTile(_ title: String, _ detail: String, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .foregroundStyle(Brand.accentText)
                // Freies Symbol ohne getöntes Quadrat (Soll K1: kein KI-Standardmuster).
                .frame(height: 32, alignment: .leading)
                .accessibilityHidden(true)
            Text(title)
                .font(Brand.font(.headline, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Text(detail)
                .font(Brand.font(.caption))
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
        .cardSurface()
        .contentShape(Rectangle())
    }

    // MARK: Routinen

    private func routineGroup(_ folder: String) -> some View {
        let list = routines.filter { $0.folder == folder }
        return VStack(alignment: .leading, spacing: 0) {
            if !folder.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "folder.fill").foregroundStyle(Brand.accentText)
                    Text(folder).font(Brand.font(.subheadline, weight: .bold))
                    Spacer()
                    Text("\(list.count)").font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.secondary.opacity(0.08))
                .accessibilityElement(children: .combine)
                Divider()
            }
            ForEach(Array(list.enumerated()), id: \.element.id) { index, routine in
                if index > 0 { Divider().padding(.leading, 14) }
                routineRow(routine)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .cardSurface()
    }

    private func routineRow(_ routine: Routine) -> some View {
        let items = routine.items
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(routine.name).font(Brand.font(.headline)).lineLimit(2)
                Text(items.map { LiftLibrary.lift($0.liftID, custom: custom).name }.joined(separator: ", "))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Menu {
                Button { editing = RoutineDraft(routine: routine) } label: { Label(T("routine.edit"), systemImage: "pencil") }
                Button(role: .destructive) {
                    context.delete(routine)
                    try? context.save()
                } label: { Label(T("routine.delete"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 36, height: 44)
            }
            .accessibilityLabel(T("routine.more"))
            Button {
                start(title: routine.name, routineID: routine.id, items: items)
            } label: {
                Image(systemName: "play.fill")
                    .font(.body.weight(.bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 44, height: 44)
                    .background(theme.accent, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(session.current != nil)
            .opacity(session.current != nil ? 0.4 : 1)
            .accessibilityLabel(T("next.start.a11y", routine.name))
        }
        .padding(.leading, 14)
        .padding(.trailing, 10)
        .padding(.vertical, 10)
    }

    private func starterChip(_ plan: StarterPlan) -> some View {
        HStack(spacing: 6) {
            Text(plan.title)
                .font(Brand.font(.subheadline, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
            Text("\(plan.items.count)")
                .font(Brand.font(.caption, weight: .bold))
                .foregroundStyle(Brand.accentText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
        }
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
                            Stepper(lift.measure == .time ? T("routine.seconds", item.reps) : T("routine.reps", item.reps),
                                    value: $item.reps, in: 1...(lift.measure == .time ? 600 : 100),
                                    step: lift.measure == .time ? 5 : 1)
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
