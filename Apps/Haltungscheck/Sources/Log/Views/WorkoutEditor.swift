import SwiftUI
import SwiftData
import PhotoCore

/// Gespeichertes Training bearbeiten oder ein vergessenes nachtragen. Rekorde, Verlauf und Vorschläge rechnen danach neu,
/// weil sie immer aus den gespeicherten Sätzen entstehen.
struct WorkoutEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query private var custom: [CustomLift]
    /// `nil` = nachtragen.
    let workout: Workout?

    @State private var draft: WorkoutDraft
    @State private var picking = false
    @State private var failed = false
    @State private var confirmClose = false
    @State private var undo: UndoStep<[LoggedExercise]>?
    @FocusState private var focused: Bool
    @AppStorage(RPE.storageKey) private var rpeOn = false
    private let initial: WorkoutDraft

    init(workout: Workout?) {
        self.workout = workout
        let start = workout.map { WorkoutDraft($0) } ?? WorkoutDraft()
        initial = start
        _draft = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            Form {
                headSection
                ForEach(draft.entries) { entry in
                    exerciseSection(entry)
                }
                Section {
                    Button(T("workout.add")) { picking = true }
                } footer: {
                    Text(T("edit.footer"))
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .modifier(UndoOffer(step: $undo, current: draft.entries) { draft.entries = $0 })
            .navigationTitle(workout == nil ? T("edit.add.title") : T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(draft != initial)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if draft == initial { dismiss() } else { confirmClose = true }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }.disabled(!draft.canSave)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) { focused = false }
                }
            }
            .sheet(isPresented: $picking) {
                LiftPickerSheet { ids in draft.add(liftIDs: ids) }
            }
            .closeQuestion($confirmClose) { dismiss() }
            .saveFailedAlert($failed)
        }
    }

    private var headSection: some View {
        Section {
            TextField(T("finish.title"), text: $draft.title).focused($focused)
            DatePicker(T("detail.date"), selection: $draft.start, in: ...Date.now)
            Stepper(value: $draft.minutes, in: 1...600, step: 5) {
                LabeledContent(T("detail.duration"), value: T("time.minutes", draft.minutes))
            }
            Picker(T("detail.feeling"), selection: $draft.feeling) {
                Text(T("rpe.none")).tag(0)
                ForEach(Feeling.scale, id: \.self) { value in Text(Feeling.label(value)).tag(value) }
            }
            TextField(T("finish.note"), text: $draft.note, axis: .vertical).lineLimit(1...5).focused($focused)
        }
    }

    private func exerciseSection(_ entry: LoggedExercise) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        return Section {
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                SetRow(number: number(entry.sets, index), set: set, previous: nil, measure: lift.measure,
                       inMinutes: lift.countsMinutes, focused: $focused,
                       onChange: { draft.update($0, in: entry.id) },
                       onToggle: {
                           var changed = set
                           changed.done.toggle()
                           draft.update(changed, in: entry.id)
                       },
                       onDelete: { remove(T("undo.set")) { draft.removeSet(set.id, from: entry.id) } },
                       showsRPE: rpeOn)
            }
            Button(T("workout.addset")) { ListMotion.run { draft.addSet(to: entry.id) } }
        } header: {
            HStack {
                Text(lift.name)
                Spacer()
                Button(role: .destructive) { remove(T("undo.lift")) { draft.remove(entry.id) } } label: {
                    Image(systemName: "trash").foregroundStyle(Brand.muted).frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(T("workout.remove") + ", " + lift.name)
            }
            .textCase(nil)
        }
    }

    /// Löschen und einige Sekunden lang „Rückgängig“ anbieten.
    private func remove(_ text: String, change: () -> Void) {
        let before = draft.entries
        ListMotion.run(change)
        undo = UndoStep(text: text, before: before, after: draft.entries)
    }

    /// Nummer des Arbeitssatzes (Aufwärmsätze zählen nicht mit).
    private func number(_ sets: [LoggedSet], _ index: Int) -> Int {
        sets.prefix(index + 1).filter { $0.kind != .warmup }.count
    }

    private func save() {
        focused = false
        if let workout {
            draft.apply(to: workout)
        } else {
            context.insert(draft.make())
        }
        if context.saveOrRestore() {
            Haptics.success()
            dismiss()
        } else {
            failed = true
        }
    }
}
