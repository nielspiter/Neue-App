import SwiftUI
import SwiftData
import PhotoCore

/// Laufendes Training (Entwurf Training-B1): Kopf mit Dauer, Volumen und Sätzen, je Übung Satz-Zeilen
/// (Satz · Vorher · kg · Wdh. · Haken), Steigern-Hinweis unter der Übung, Pausen-Leiste unten.
struct ActiveWorkoutView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(WorkoutSession.self) private var session
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    let onSaved: (Workout) -> Void

    @State private var picking = false
    @State private var finishing = false
    @State private var confirmDiscard = false
    @State private var noteFor: LoggedExercise?
    @State private var editingTitle = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Group {
                if let current = session.current {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            header(current)
                            ForEach(current.entries) { entry in
                                exerciseCard(entry, start: current.start)
                            }
                            Button {
                                picking = true
                            } label: {
                                Label(T("workout.add"), systemImage: "plus")
                            }
                            .buttonStyle(.secondary)
                            Button(T("workout.discard"), role: .destructive) { confirmDiscard = true }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 4)
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    .scrollDismissesKeyboard(.interactively)
                } else {
                    Color.clear
                }
            }
            .screenBackground()
            .navigationTitle(session.current?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        session.isPresented = false
                    } label: {
                        Image(systemName: "chevron.down")
                    }
                    .accessibilityLabel(T("workout.minimize"))
                }
                ToolbarItem(placement: .principal) {
                    Button {
                        editingTitle = true
                    } label: {
                        HStack(spacing: 4) {
                            Text(session.current?.title ?? "").font(.headline).lineLimit(1)
                            Image(systemName: "pencil").font(.caption)
                        }
                        .foregroundStyle(.primary)
                    }
                    .accessibilityLabel(T("workout.rename"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("workout.finish")) {
                        focused = false
                        finishing = true
                    }
                    .fontWeight(.semibold)
                    .disabled((session.current?.doneSetCount ?? 0) == 0)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) { focused = false }
                }
            }
            .safeAreaInset(edge: .bottom) {
                RestBar()
            }
            .sheet(isPresented: $picking) {
                LiftPickerSheet { ids in session.add(liftIDs: ids) }
            }
            .sheet(isPresented: $finishing) {
                FinishWorkoutSheet(onSave: save)
                    .presentationDetents([.large])
            }
            .sheet(item: $noteFor) { entry in
                NoteSheet(note: entry.note) { session.setNote($0, for: entry.id) }
                    .presentationDetents([.medium])
            }
            .alert(T("workout.rename"), isPresented: $editingTitle) {
                TextField(T("workout.rename"), text: Binding(
                    get: { session.current?.title ?? "" },
                    set: { session.current?.title = $0 }
                ))
                Button(T("common.done")) {}
            }
            .confirmationDialog(T("workout.discard.q"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("workout.discard"), role: .destructive) { session.discard() }
            } message: {
                Text(T("workout.discard.msg"))
            }
        }
    }

    // MARK: Kopf

    private func header(_ current: ActiveWorkout) -> some View {
        HStack(spacing: 10) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                stat(LogMath.clock(context.date.timeIntervalSince(current.start)), T("workout.duration"))
            }
            stat(LogMath.volume(current.volume), T("workout.volume"))
            stat("\(current.doneSetCount)", T("workout.sets"))
        }
        .padding(.top, 8)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(theme.font(.title3, weight: .bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }

    // MARK: Übung

    private func exerciseCard(_ entry: LoggedExercise, start: Date) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = LogMath.previousSets(liftID: entry.liftID, before: start, in: workouts)
        let advice = LogMath.advice(lift: lift, previous: previous, target: entry.targetReps)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(lift.name).font(theme.font(.headline)).foregroundStyle(theme.accent)
                Spacer()
                Menu {
                    Button { noteFor = entry } label: { Label(T("workout.note"), systemImage: "note.text") }
                    if let technique = lift.technique {
                        Button {
                            session.isPresented = false
                            launcher.check(technique)
                        } label: { Label(T("workout.technique"), systemImage: "figure.strengthtraining.functional") }
                    }
                    Button { session.move(entry: entry.id, by: -1) } label: { Label(T("workout.up"), systemImage: "arrow.up") }
                    Button { session.move(entry: entry.id, by: 1) } label: { Label(T("workout.down"), systemImage: "arrow.down") }
                    Button(role: .destructive) { session.remove(entry: entry.id) } label: { Label(T("workout.remove"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle").font(.title3).foregroundStyle(.secondary)
                        .frame(minWidth: 44, minHeight: 32)
                }
                .accessibilityLabel(T("routine.more"))
            }
            if !entry.note.isEmpty {
                Text(entry.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            if let advice {
                AdviceLine(advice: advice)
            }
            HStack(spacing: 6) {
                Text(T("set.col.set")).frame(width: 34, alignment: .leading)
                Text(T("set.col.prev")).frame(maxWidth: .infinity, alignment: .leading)
                if lift.measure != .time {
                    Text(T("set.col.kg")).frame(width: 64)
                }
                Text(lift.measure == .time ? T("set.col.sec") : T("set.col.reps")).frame(width: 56)
                Image(systemName: "checkmark").frame(width: 40)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                SetRow(number: workingNumber(entry.sets, index), set: set,
                       previous: index < previous.count ? previous[index] : nil,
                       measure: lift.measure, focused: $focused,
                       onChange: { session.update($0, in: entry.id) },
                       onToggle: {
                           focused = false
                           Haptics.tick()
                           session.toggleDone(set, in: entry.id)
                       },
                       onDelete: { session.removeSet(set.id, from: entry.id) })
            }
            Button {
                session.addSet(to: entry.id)
            } label: {
                Label(T("workout.addset"), systemImage: "plus")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.secondary.opacity(0.1), in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .cardSurface()
    }

    /// Nummer eines normalen Satzes (Aufwärmsätze zählen nicht mit).
    private func workingNumber(_ sets: [LoggedSet], _ index: Int) -> Int {
        sets.prefix(index + 1).filter { $0.kind != .warmup }.count
    }

    private func save(title: String, note: String, feeling: Int) {
        guard var current = session.current else { return }
        // Nur Übungen mit mindestens einem erledigten Satz; leere Sätze fallen weg.
        current.entries = current.entries.compactMap { entry in
            var e = entry
            e.sets = entry.sets.filter(\.done)
            return e.sets.isEmpty ? nil : e
        }
        let workout = Workout(start: current.start, end: .now, title: title, note: note, feeling: feeling,
                              routineID: current.routineID, entries: current.entries)
        context.insert(workout)
        try? context.save()
        finishing = false
        session.discard()
        onSaved(workout)
    }
}

/// Eine Satz-Zeile: Nummer (Tipp = Art wählen), Vorwert (Tipp = übernehmen), kg, Wdh., Haken.
struct SetRow: View {
    @Environment(\.theme) private var theme
    let number: Int
    let set: LoggedSet
    let previous: LoggedSet?
    let measure: Measure
    var focused: FocusState<Bool>.Binding
    let onChange: (LoggedSet) -> Void
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Menu {
                ForEach(SetKind.allCases, id: \.self) { kind in
                    Button {
                        var changed = set
                        changed.kind = kind
                        onChange(changed)
                    } label: {
                        if kind == set.kind { Label(kind.title, systemImage: "checkmark") } else { Text(kind.title) }
                    }
                }
                Divider()
                Button(role: .destructive, action: onDelete) { Label(T("set.delete"), systemImage: "trash") }
            } label: {
                Text(set.kind.short ?? "\(number)")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(set.kind == .normal ? Color.primary : theme.accent)
                    .frame(width: 34, height: 36, alignment: .leading)
            }
            .accessibilityLabel(T("set.kind.label", number, set.kind.title))

            Button {
                guard let previous else { return }
                var changed = set
                changed.kg = previous.kg
                changed.reps = previous.reps
                onChange(changed)
                Haptics.tick()
            } label: {
                Text(previous.map { SetText.short($0, measure: measure) } ?? "–")
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            }
            .buttonStyle(.plain)
            .disabled(previous == nil)
            .accessibilityLabel(previous.map { T("set.prev.use", SetText.short($0, measure: measure)) } ?? T("set.prev.none"))

            if measure != .time {
                NumberCell(value: set.kg, decimals: true, placeholder: previous?.kg.map(LogMath.kg) ?? T("set.col.kg"), focused: focused) { value in
                    var changed = set
                    changed.kg = value
                    onChange(changed)
                }
                .frame(width: 64)
                .accessibilityLabel(T("set.col.kg"))
            }
            NumberCell(value: set.reps.map { Double($0) }, decimals: false,
                       placeholder: previous?.reps.map { "\($0)" } ?? (measure == .time ? T("set.col.sec") : T("set.col.reps")),
                       focused: focused) { value in
                var changed = set
                changed.reps = value.map { Int($0) }
                onChange(changed)
            }
            .frame(width: 56)
            .accessibilityLabel(measure == .time ? T("set.col.sec") : T("set.col.reps"))

            Button(action: onToggle) {
                Image(systemName: "checkmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(set.done ? theme.onAccent : Color.secondary)
                    .frame(width: 40, height: 36)
                    .background(set.done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.14)),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(set.done ? T("set.undo") : T("set.done"))
        }
        .padding(.vertical, 2)
        .background(set.done ? theme.accent.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// Zahlenfeld mit eigenem Text, damit „62,“ beim Tippen nicht verschwindet. Übernimmt Änderungen von außen (Vorwert).
struct NumberCell: View {
    let value: Double?
    let decimals: Bool
    let placeholder: String
    var focused: FocusState<Bool>.Binding
    let onCommit: (Double?) -> Void

    @State private var text = ""

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(decimals ? .decimalPad : .numberPad)
            .multilineTextAlignment(.center)
            .font(.body.weight(.semibold))
            .monospacedDigit()
            .frame(height: 36)
            .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .focused(focused)
            .onAppear { text = Self.format(value, decimals: decimals) }
            .onChange(of: value) { _, newValue in
                if Self.parse(text) != newValue { text = Self.format(newValue, decimals: decimals) }
            }
            .onChange(of: text) { _, newText in
                let parsed = Self.parse(newText)
                if parsed != value { onCommit(parsed) }
            }
    }

    static func parse(_ text: String) -> Double? {
        let clean = text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard !clean.isEmpty, let number = Double(clean), number >= 0, number < 10_000 else { return nil }
        return number
    }

    static func format(_ value: Double?, decimals: Bool) -> String {
        guard let value else { return "" }
        return decimals ? LogMath.kg(value) : "\(Int(value))"
    }
}

/// Steigern-Hinweis mit Begründung (Vorsprung V2).
struct AdviceLine: View {
    @Environment(\.theme) private var theme
    let advice: LogMath.Advice

    var body: some View {
        let c = content
        let highlight = c.2
        Label(c.0, systemImage: c.1)
            .font(theme.font(.footnote, weight: .medium))
            .foregroundStyle(highlight ? theme.accent : Color.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background((highlight ? theme.accent : Color.secondary).opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var content: (String, String, Bool) {
        switch advice {
        case let .increase(from, step, sets, reps):
            return (T("advice.increase", sets, reps, LogMath.kg(from), LogMath.kg(from + step)), "arrow.up.circle.fill", true)
        case let .moreReps(reps):
            return (T("advice.reps", reps), "arrow.up.circle.fill", true)
        case let .moreTime(seconds):
            return (T("advice.time", seconds), "arrow.up.circle.fill", true)
        case let .hold(setNumber, got, target):
            return (T("advice.hold", setNumber, got, target), "equal.circle.fill", false)
        }
    }
}

/// Pausen-Uhr unten: Restzeit, −15 s, +15 s, Überspringen. Ende mit Vibration.
struct RestBar: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if session.restEnd != nil {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = session.restRemaining(at: context.date) ?? 0
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("rest.title")).font(.caption).foregroundStyle(.secondary)
                        Text(LogMath.clock(TimeInterval(left)))
                            .font(theme.font(.title2, weight: .bold))
                            .monospacedDigit()
                    }
                    Spacer()
                    Button("−15") { session.adjustRest(by: -15) }
                        .accessibilityLabel(T("rest.minus"))
                    Button("+15") { session.adjustRest(by: 15) }
                        .accessibilityLabel(T("rest.plus"))
                    Button(T("rest.skip")) { session.stopRest() }
                        .fontWeight(.semibold)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.bar)
                .overlay(alignment: .top) {
                    GeometryReader { geo in
                        Rectangle()
                            .fill(theme.accent)
                            .frame(width: geo.size.width * CGFloat(left) / CGFloat(max(session.restTotal, 1)), height: 3)
                    }
                    .frame(height: 3)
                }
                .onChange(of: left == 0, initial: true) { _, ended in
                    if ended {
                        Haptics.success()
                        session.stopRest()
                    }
                }
            }
        }
    }
}

/// Notiz zu einer Übung.
struct NoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var note: String
    let onSave: (String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("workout.note"), text: $note, axis: .vertical)
                    .lineLimit(3...8)
            }
            .navigationTitle(T("workout.note"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(note)
                        dismiss()
                    }
                }
            }
        }
    }
}
