import SwiftUI
import SwiftData
import PhotoCore

/// Laufendes Training: oben groß die aktuelle Übung mit dem Bewegungsbogen (zugleich Pausen-Uhr), zwei großen Zahlen und
/// einem Knopf „Satz erledigt“; darunter die übrigen Übungen als einfache Zeilen. Trainingszeit und Volumen stehen klein
/// unter dem Namen. Die Satz-Tabelle (jeden Satz einzeln bearbeiten) bleibt aufklappbar.
struct ActiveWorkoutView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(WorkoutSession.self) private var session
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]

    let onSaved: (Workout) -> Void

    @State private var picking = false
    @State private var finishing = false
    @State private var confirmDiscard = false
    @State private var confirmOpenSets = false
    /// Frage „Sehr kurzes Training – trotzdem speichern?“ (unter 2 Minuten oder kein erledigter Satz).
    @State private var confirmShort = false
    @State private var noteFor: LoggedExercise?
    @State private var replacing: LoggedExercise?
    @State private var platesFor: LoggedExercise?
    @State private var editingTitle = false
    /// Übung mit erledigten Sätzen: vor dem Entfernen fragen.
    @State private var removing: LoggedExercise?
    /// Von Hand geöffnete Übung; ohne Wahl ist die erste Übung mit offenem Satz offen.
    @State private var focusID: UUID?
    /// Übungen mit aufgeklappter Satz-Tabelle.
    @State private var tables: Set<UUID> = []
    @FocusState private var focused: Bool
    /// Anstrengung (RPE) je Satz erfassen (Einstellungen, Standard aus).
    @AppStorage(RPE.storageKey) private var rpeOn = false
    /// Gerade erledigter Satz, für den die RPE-Auswahl angeboten wird (freiwillig, wegtippbar).
    @State private var rpePending: RPEPending?
    /// Stand der Erlaubnis für Mitteilungen; ohne sie meldet sich das Pausen-Ende bei gesperrtem iPhone nicht.
    @State private var permission: RestAlert.Permission = .unknown
    @AppStorage("setfolio.restHintHidden") private var restHintHidden = false
    @State private var saveFailed = false
    @Environment(\.scenePhase) private var scenePhase

    struct RPEPending: Equatable {
        let entry: UUID
        let set: UUID
    }

    var body: some View {
        NavigationStack {
            guardedContent
            .screenBackground()
            .navigationTitle(session.current?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                session.customNames = Dictionary(custom.map { ($0.liftID, $0.name) }, uniquingKeysWith: { first, _ in first })
                session.refreshRest()
                permission = await RestAlert.permission()
            }
            .alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.msg"))
            }
            .sheet(isPresented: $picking) {
                LiftPickerSheet { ids in session.add(liftIDs: ids) }
            }
            .sheet(isPresented: $finishing) {
                FinishWorkoutSheet(onSave: save)
                    .presentationDetents([.large])
            }
            .sheet(item: $replacing) { entry in
                LiftPickerSheet(single: true) { ids in
                    if let id = ids.first { focusID = session.replace(entry: entry.id, with: id) }
                }
            }
            .sheet(item: $platesFor) { entry in
                PlateCalculatorSheet(start: entry.sets.first(where: { !$0.done })?.kg ?? entry.sets.last?.kg ?? 60)
                    .presentationDetents([.medium, .large])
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
                Button(T("common.done")) { session.syncLive() }
            }
            .confirmationDialog(T("workout.open.q", session.current?.openFilledCount ?? 0), isPresented: $confirmOpenSets, titleVisibility: .visible) {
                Button(T("workout.open.complete")) {
                    session.completeFilledSets()
                    finishing = true
                }
                if (session.current?.doneSetCount ?? 0) > 0 {
                    Button(T("workout.open.drop")) { finishing = true }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("workout.open.msg"))
            }
            .confirmationDialog(T("workout.short.q"), isPresented: $confirmShort, titleVisibility: .visible) {
                Button(T("workout.short.save")) {
                    session.completeFilledSets()
                    finishing = true
                }
                Button(T("workout.short.discard"), role: .destructive) { session.discard() }
                Button(T("workout.short.continue"), role: .cancel) {}
            } message: {
                Text((session.current?.openFilledCount ?? 0) > 0 ? T("workout.short.msg.open") : T("workout.short.msg"))
            }
            .confirmationDialog(T("workout.discard.q"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("workout.discard"), role: .destructive) { session.discard() }
            } message: {
                Text(T("workout.discard.msg"))
            }
        }
    }

    /// Eigene Eigenschaft, damit die Kette in `body` für den Übersetzer kurz bleibt.
    private var guardedContent: some View {
        content
            .confirmationDialog(removeTitle, isPresented: isRemoving, titleVisibility: .visible) {
                if let entry = removing {
                    Button(T("workout.remove"), role: .destructive) { session.remove(entry: entry.id) }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("workout.remove.msg", removing?.doneSets.count ?? 0))
            }
    }

    private var removeTitle: String {
        guard let removing else { return "" }
        return T("workout.remove.q", LiftLibrary.lift(removing.liftID, custom: custom).name)
    }

    private var isRemoving: Binding<Bool> {
        Binding(get: { removing != nil }, set: { if !$0 { removing = nil } })
    }

    // MARK: Kopf

    private var content: some View {
        Group {
            if let current = session.current {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        entryList(current)
                        addExerciseRow
                        Button(T("workout.discard"), role: .destructive) { confirmDiscard = true }
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 48)
                            .padding(.top, 16)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
            } else {
                Color.clear
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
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
                titleBlock
            }
            .accessibilityHint(T("workout.rename"))
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(T("workout.finish")) {
                hideKeyboard()
                // Nur eine Frage: bei sehr kurzem Training die Kurz-Frage (sie zählt eingetragene Sätze mit),
                // sonst wie bisher die Frage nach Sätzen ohne Haken.
                if session.current?.isVeryShort() == true {
                    confirmShort = true
                } else if (session.current?.openFilledCount ?? 0) > 0 {
                    confirmOpenSets = true
                } else {
                    finishing = true
                }
            }
            .fontWeight(.semibold)
            .tint(Brand.ink)
            .disabled((session.current?.doneSetCount ?? 0) == 0 && (session.current?.openFilledCount ?? 0) == 0)
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button(T("common.done")) { hideKeyboard() }
        }
    }

    /// Name des Trainings, darunter klein Trainingszeit und Volumen.
    private var titleBlock: some View {
        VStack(spacing: 0) {
            Text(session.current?.title ?? "")
                .font(Brand.font(.headline, weight: .medium))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
            if let current = session.current {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(LogMath.clock(context.date.timeIntervalSince(current.start)) + " · " + LogMath.volume(current.volume))
                        .font(Brand.font(.footnote))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }

    // MARK: Übungen

    /// Offene Übung: von Hand gewählt, sonst die erste mit einem offenen Satz.
    private func focusEntryID(_ current: ActiveWorkout) -> UUID? {
        if let focusID, current.entries.contains(where: { $0.id == focusID }) { return focusID }
        return current.entries.first(where: { entry in entry.sets.contains { !$0.done } })?.id
    }

    private func entryList(_ current: ActiveWorkout) -> some View {
        let focus = focusEntryID(current)
        let numbered = Array(current.entries.enumerated())
        return VStack(alignment: .leading, spacing: 0) {
            if let entry = current.entries.first(where: { $0.id == focus }) {
                focusBlock(entry, start: current.start)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
            } else if session.restEnd != nil {
                // Letzter Satz des Trainings: Die Pause läuft noch, eine offene Übung gibt es nicht mehr.
                MotionArcBoard(done: current.entries.last?.doneSets ?? [], current: nil, target: nil, title: "", detail: "")
                RestActions()
                restHint
            }
            // Alle Übungen fertig (keine offene Übung): RPE-Auswahl für den letzten Satz trotzdem anbieten.
            if focus == nil, rpeOn, let pending = rpePending {
                rpePrompt(pending).padding(.vertical, 12)
            }
            ForEach(numbered.filter { $0.element.id != focus }, id: \.element.id) { index, entry in
                Divider().overlay(Brand.line)
                collapsedRow(entry, number: index + 1)
            }
            if !current.entries.isEmpty { Divider().overlay(Brand.line) }
        }
    }

    /// Ehrlicher Hinweis, wenn Mitteilungen aus sind; wegtippbar, führt in die iPhone-Einstellungen.
    @ViewBuilder
    private var restHint: some View {
        if session.restEnd != nil, permission == .denied, !restHintHidden {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("rest.denied"))
                        .font(Brand.font(.footnote))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        Link(T("rest.denied.open"), destination: url)
                            .font(Brand.font(.footnote, weight: .medium))
                            .tint(Brand.accentText)
                            .frame(minHeight: 32)
                    }
                }
                Spacer(minLength: 4)
                Button {
                    restHintHidden = true
                } label: {
                    Image(systemName: "xmark").font(.footnote).foregroundStyle(.secondary)
                        .frame(width: 44, height: 32)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
            }
        }
    }

    /// Freiwillige RPE-Auswahl für den gerade erledigten Satz; blockiert nichts und verschwindet mit dem nächsten Satz.
    @ViewBuilder
    private func rpePrompt(_ pending: RPEPending) -> some View {
        if let entry = session.current?.entries.first(where: { $0.id == pending.entry }),
           let index = entry.sets.firstIndex(where: { $0.id == pending.set }) {
            let set = entry.sets[index]
            let lift = LiftLibrary.lift(entry.liftID, custom: custom)
            RPEChips(header: T("rpe.header", lift.name, workingNumber(entry.sets, index)),
                     selected: set.rpe,
                     onPick: { value in
                         var changed = set
                         changed.rpe = value
                         session.update(changed, in: entry.id)
                         withAnimation(.easeInOut(duration: 0.2)) { rpePending = nil }
                     },
                     onDismiss: {
                         withAnimation(.easeInOut(duration: 0.2)) { rpePending = nil }
                     })
        }
    }

    /// Eingeklappte Zeile: erledigt mit Haken und „5 von 5 Sätzen“, kommend mit Nummer und „3 Sätze · 40 kg“.
    private func collapsedRow(_ entry: LoggedExercise, number: Int) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let finished = !entry.sets.isEmpty && entry.sets.allSatisfy(\.done)
        return Button {
            focused = false
            withAnimation(.easeInOut(duration: 0.2)) { focusID = entry.id }
        } label: {
            HStack(spacing: 12) {
                Group {
                    if finished {
                        Image(systemName: "checkmark").font(.subheadline.weight(.medium)).foregroundStyle(Brand.accentText)
                    } else {
                        Text("\(number)").font(Brand.font(.body)).monospacedDigit().foregroundStyle(.secondary)
                    }
                }
                .frame(width: 24, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lift.name)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(finished ? Color.secondary : Brand.ink)
                        .lineLimit(2)
                    Text(collapsedDetail(entry))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("focus.open.hint"))
    }

    private func collapsedDetail(_ entry: LoggedExercise) -> String {
        let done = entry.doneSets.count
        if entry.sets.isEmpty { return T("workout.nosets") }
        if done > 0 { return T("focus.progress", done, entry.sets.count) }
        var text = T("routine.sets", entry.sets.count)
        if let kg = entry.sets.first(where: { ($0.kg ?? 0) > 0 })?.kg {
            text += " · " + WeightUnit.current.format(kg)
        }
        return text
    }

    /// Aktuelle Übung: Name, Bogen, zwei große Zahlen, Knopf. Kein Rahmen, keine Zwischenüberschriften.
    private func focusBlock(_ entry: LoggedExercise, start: Date) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = LogMath.previousSets(liftID: entry.liftID, before: start, in: workouts)
        let advice = LogMath.advice(lift: lift, previous: previous, target: entry.targetReps)
        let currentIndex = entry.sets.firstIndex { !$0.done }
        let before = currentIndex.flatMap { LogMath.previousSet(at: $0, in: entry.sets, previous: previous, fallbackToLast: true) }
        let showsTable = tables.contains(entry.id)
        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                focusTitle(entry, lift: lift)
                if isInSuperset(entry) {
                    Label(T("superset.chip"), systemImage: "link")
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                }
                if !entry.note.isEmpty {
                    Text(entry.note).font(Brand.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            VStack(spacing: 0) {
                MotionArcBoard(done: entry.doneSets,
                               current: currentIndex.map { FocusSetValues.filled(entry.sets[$0], previous: before, lift: lift, target: entry.targetReps) },
                               target: entry.targetReps ?? entry.sets.compactMap(\.reps).max(),
                               title: chipText(entry, currentIndex: currentIndex),
                               detail: before.map { T("focus.last") + " " + SetText.short($0, measure: lift.measure) } ?? "")
                if session.restEnd != nil {
                    RestActions()
                    restHint
                }
            }
            if let index = currentIndex {
                FocusSetPanel(set: entry.sets[index], previous: before, lift: lift, target: entry.targetReps,
                              onChange: { session.update($0, in: entry.id) },
                              onDone: { complete($0, in: entry.id) }) {
                    if let advice, entry.sets[index].kind.isWorking {
                        AdviceLine(advice: advice, measure: lift.measure, previous: previous, current: entry.sets[index],
                                   easy: rpeOn && LogMath.allSetsEasy(previous)) { kg, reps in
                            session.applyAdvice(kg: kg, reps: reps, to: entry.id)
                        }
                    }
                }
                .id(entry.sets[index].id)
            } else if entry.sets.isEmpty {
                addSetButton(entry)
            } else {
                Text(T("focus.alldone.d")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                addSetButton(entry)
            }
            if rpeOn, let pending = rpePending {
                rpePrompt(pending)
            }
            Button {
                hideKeyboard()
                withAnimation(.easeInOut(duration: 0.2)) {
                    toggleTable(entry.id)
                }
            } label: {
                Text(showsTable ? T("focus.table.hide") : T("focus.table.show"))
                    .font(Brand.font(.subheadline, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showsTable {
                setTable(entry, lift: lift, previous: previous)
            }
        }
    }

    private func toggleTable(_ id: UUID) {
        var open = tables
        if open.contains(id) {
            open.remove(id)
        } else {
            open.insert(id)
        }
        tables = open
    }

    private func chipText(_ entry: LoggedExercise, currentIndex: Int?) -> String {
        guard let currentIndex else { return T("focus.progress", entry.doneSets.count, entry.sets.count) }
        return T("focus.set", currentIndex + 1, entry.sets.count)
    }

    private func focusTitle(_ entry: LoggedExercise, lift: Lift) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(lift.name)
                .font(Brand.heading(.title))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Spacer()
            Menu {
                Button { noteFor = entry } label: { Label(T("workout.note"), systemImage: "note.text") }
                if let technique = lift.technique {
                    Button {
                        session.isPresented = false
                        launcher.check(technique)
                    } label: { Label(T("workout.technique"), systemImage: "figure.strengthtraining.functional") }
                }
                Button { replacing = entry } label: { Label(T("workout.replace"), systemImage: "arrow.triangle.2.circlepath") }
                if lift.equipment == .barbell || lift.equipment == .ezBar {
                    Button { platesFor = entry } label: { Label(T("plates.title"), systemImage: "circle.circle") }
                    if let work = entry.sets.filter({ $0.kind.isWorking }).compactMap(\.kg).max(),
                       !entry.sets.contains(where: { $0.kind == .warmup }) {
                        Button {
                            let sets = WeightUnit.current.warmupSets(workKg: work, ezBar: lift.equipment == .ezBar, kgIncrement: lift.increment)
                            session.addWarmups(to: entry.id, sets: sets)
                        } label: { Label(T("warmup.add"), systemImage: "flame") }
                    }
                }
                restMenu(entry)
                if let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry.id }), index < entries.count - 1 {
                    Button { session.toggleSuperset(entry: entry.id) } label: {
                        Label(entry.linkedNext == true ? T("superset.unlink") : T("superset.link"), systemImage: "link")
                    }
                }
                Button { session.move(entry: entry.id, by: -1) } label: { Label(T("workout.up"), systemImage: "arrow.up") }
                Button { session.move(entry: entry.id, by: 1) } label: { Label(T("workout.down"), systemImage: "arrow.down") }
                Button(role: .destructive) {
                    if entry.doneSets.isEmpty { session.remove(entry: entry.id) } else { removing = entry }
                } label: { Label(T("workout.remove"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis.circle").font(.title3).foregroundStyle(.secondary)
                    .frame(minWidth: 44, minHeight: 32)
            }
            .accessibilityLabel(T("routine.more"))
        }
    }

    /// „Pause für diese Übung“: Standard (Wert aus den Einstellungen) oder eine feste Pause nur für diese Übung.
    private func restMenu(_ entry: LoggedExercise) -> some View {
        Menu {
            Picker(T("rest.exercise"), selection: Binding<Int>(
                get: { entry.restSeconds ?? -1 },
                set: { session.setRest($0 < 0 ? nil : $0, for: entry.id) }
            )) {
                Text(T("rest.exercise.standard", session.restDefault > 0 ? LogMath.clock(TimeInterval(session.restDefault)) : T("rest.off")))
                    .tag(-1)
                ForEach(LogMath.restChoices, id: \.self) { value in
                    Text(LogMath.clock(TimeInterval(value))).tag(value)
                }
            }
        } label: {
            Label(T("rest.exercise"), systemImage: "timer")
        }
    }

    /// Alle Sätze einzeln (Satz · Vorher · kg · Wdh. · Haken), wie bisher: Art ändern, löschen, Haken entfernen.
    private func setTable(_ entry: LoggedExercise, lift: Lift, previous: [LoggedSet]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(T("set.col.set")).frame(width: 34, alignment: .leading)
                Text(T("set.col.prev")).frame(maxWidth: .infinity, alignment: .leading)
                if lift.measure != .time {
                    Text(WeightUnit.current.symbol).frame(width: 64)
                }
                Text(lift.amountTitle).frame(width: 56)
                if rpeOn {
                    Text(T("rpe.short")).frame(width: 44)
                }
                Image(systemName: "checkmark").frame(width: 40)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                let before = LogMath.previousSet(at: index, in: entry.sets, previous: previous)
                let ready = WorkoutSession.readyToCheck(set, previous: before, lift: lift, target: entry.targetReps)
                SetRow(number: workingNumber(entry.sets, index), set: set,
                       previous: before,
                       measure: lift.measure, inMinutes: lift.countsMinutes, target: entry.targetReps, focused: $focused,
                       onChange: { session.update($0, in: entry.id) },
                       onToggle: {
                           focused = false
                           Haptics.tick()
                           session.toggleDone(ready, in: entry.id)
                           askForAlertsOnce()
                       },
                       onDelete: { session.removeSet(set.id, from: entry.id) },
                       showsRPE: rpeOn,
                       canToggle: set.done || (ready.reps ?? 0) > 0)
            }
            addSetButton(entry)
        }
    }

    private func addSetButton(_ entry: LoggedExercise) -> some View {
        Button {
            session.addSet(to: entry.id)
        } label: {
            Label(T("workout.addset"), systemImage: "plus")
                .font(Brand.font(.subheadline, weight: .medium))
                .foregroundStyle(Brand.accentText)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Zeile „Übung hinzufügen“.
    private var addExerciseRow: some View {
        Button {
            picking = true
        } label: {
            Label(T("workout.add"), systemImage: "plus")
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.accentText)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Tastatur schließen, egal welches Zahlenfeld gerade offen ist.
    private func hideKeyboard() {
        focused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    /// Beim ersten erledigten Satz mit Pause einmal nach Mitteilungen fragen: Genau dann ist klar, wofür. Nie bei Bildschirmfotos.
    private func askForAlertsOnce() {
        guard session.restEnd != nil, !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        Task { @MainActor in
            guard await RestAlert.permission() == .notAsked else { return }
            permission = await RestAlert.ask()
            session.rescheduleRestAlert()
        }
    }

    /// Satz abhaken (mit den eingetragenen oder übernommenen Werten). Ist die Übung fertig, öffnet sich die nächste offene.
    private func complete(_ set: LoggedSet, in entry: UUID) {
        hideKeyboard()
        Haptics.tick()
        // Supersatz: ohne Pause zur Partner-Übung; die Pause läuft erst nach der Runde.
        var partner: (index: Int, wraps: Bool)?
        if let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry }) {
            var after = entries
            if let s = after[index].sets.firstIndex(where: { $0.id == set.id }) { after[index].sets[s].done = true }
            partner = LogMath.nextInSuperset(after, after: index)
        }
        session.toggleDone(set, in: entry, rest: partner.map { $0.wraps } ?? true)
        askForAlertsOnce()
        // Freiwillige Anstrengung (RPE) für genau diesen Satz anbieten, nur wenn eingeschaltet.
        rpePending = rpeOn ? RPEPending(entry: entry, set: set.id) : nil
        if let partner, let id = session.current?.entries[partner.index].id {
            withAnimation(.easeInOut(duration: 0.2)) { focusID = id }
            return
        }
        let open = session.current?.entries.first(where: { $0.id == entry })?.sets.contains { !$0.done } ?? false
        if !open {
            withAnimation(.easeInOut(duration: 0.2)) { focusID = nil }
        }
    }

    private func isInSuperset(_ entry: LoggedExercise) -> Bool {
        guard let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry.id }) else { return false }
        return LogMath.supersetGroup(entries, at: index).count > 1
    }

    /// Nummer eines normalen Satzes (Aufwärmsätze zählen nicht mit).
    private func workingNumber(_ sets: [LoggedSet], _ index: Int) -> Int {
        sets.prefix(index + 1).filter { $0.kind != .warmup }.count
    }

    private func save(title: String, note: String, feeling: Int) {
        guard let current = session.current else { return }
        do {
            let saved = try session.finish(title: title, note: note, feeling: feeling) { workout in
                context.insert(workout)
                // Im Training geänderte Pausen gehen in die Routine, aus der das Training gestartet wurde (nur geänderte Übungen).
                if let routineID = current.routineID, let routine = routines.first(where: { $0.id == routineID }),
                   current.entries.contains(where: { $0.restChanged == true }) {
                    routine.items = LogMath.applyChangedRest(from: current.entries, to: routine.items)
                }
                do {
                    try context.save()
                } catch {
                    context.rollback()
                    throw error
                }
            }
            finishing = false
            if let saved { onSaved(saved) }
        } catch {
            finishing = false
            // Erst wenn das Blatt zu ist, sonst verschluckt iOS die Meldung.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { saveFailed = true }
        }
    }
}

/// Schrittweises Ändern einer Zahl (Knöpfe und Wischen), mit Rasten in lb.
enum StepMath {
    /// `steps` Schritte weiter, nie unter 0. `snap`: auf das Raster springen (132,3 lb → 135 bzw. 130).
    static func advance(_ base: Double, steps: Int, step: Double, snap: Bool) -> Double {
        guard steps != 0, step > 0 else { return base }
        guard snap else { return max(0, base + Double(steps) * step) }
        let start = steps > 0 ? (base / step).rounded(.down) : (base / step).rounded(.up)
        return max(0, (start + Double(steps)) * step)
    }

    /// Wie viele Schritte ein Wisch bedeutet: nach oben mehr, je 26 pt ein Schritt.
    static func steps(forDrag height: CGFloat) -> Int {
        Int((-height / 26).rounded(.towardZero))
    }
}

/// Aktueller Satz: zwei große Zahlen nebeneinander (Gewicht und Wiederholungen), der Steigerungs-Vorschlag und „Satz erledigt“.
/// Die Werte vom letzten Mal stehen schon drin; es gibt nichts zu „übernehmen“.
struct FocusSetPanel<Hint: View>: View {
    @Environment(\.theme) private var theme
    let set: LoggedSet
    let previous: LoggedSet?
    let lift: Lift
    let target: Int?
    let onChange: (LoggedSet) -> Void
    let onDone: (LoggedSet) -> Void
    @ViewBuilder let hint: () -> Hint

    /// Zusatzgewicht bei Übungen mit dem eigenen Körper erst auf Wunsch zeigen.
    @State private var showsWeight = false

    private var ready: LoggedSet { FocusSetValues.filled(set, previous: previous, lift: lift, target: target) }

    private var canFinish: Bool { (ready.reps ?? 0) > 0 }

    private var hasWeight: Bool {
        switch lift.measure {
        case .weightReps: return true
        case .time: return false
        case .reps: return showsWeight || (ready.kg ?? 0) > 0
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            AdaptiveStack(spacing: 16, vertical: .top) {
                if hasWeight {
                    // Anzeige und Eingabe in der gewählten Einheit, gespeichert in kg.
                    let unit = WeightUnit.current
                    BigNumber(title: unit.symbol, value: ready.kg.map(unit.value), step: unit.step(kgIncrement: lift.increment),
                              decimals: true, snap: unit == .lb) { value in
                        var changed = set
                        changed.kg = unit.kilograms(from: value)
                        onChange(changed)
                    }
                }
                BigNumber(title: lift.amountTitle, value: ready.reps.map { SetAmount.shown($0, inMinutes: lift.countsMinutes) },
                          step: lift.measure == .time && !lift.countsMinutes ? 5 : 1, decimals: lift.countsMinutes) { value in
                    var changed = set
                    changed.reps = SetAmount.stored(value, inMinutes: lift.countsMinutes)
                    onChange(changed)
                }
            }
            if lift.measure == .reps, !hasWeight {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showsWeight = true }
                } label: {
                    Text(T("focus.addweight"))
                        .font(Brand.font(.subheadline, weight: .medium))
                        .foregroundStyle(Brand.accentText)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            hint()
            Button {
                onDone(ready)
            } label: {
                // Gesperrt: graue Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
                Text(T("set.done"))
                    .font(Brand.heading(.title3))
                    .foregroundStyle(canFinish ? theme.onAccent : Brand.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 64)
                    .background(canFinish ? theme.accent : Brand.surface2,
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!canFinish)
        }
    }
}

/// Dauer bei Ausdauer-Übungen: Anzeige und Eingabe in Minuten, gespeichert in Sekunden. Sonst unverändert.
enum SetAmount {
    static func shown(_ stored: Int, inMinutes: Bool) -> Double {
        inMinutes ? (Double(stored) / 60 * 100).rounded() / 100 : Double(stored)
    }

    static func stored(_ typed: Double, inMinutes: Bool) -> Int {
        inMinutes ? Int((typed * 60).rounded()) : Int(typed)
    }
}

/// Werte des aktuellen Satzes: eingetragen, sonst vom letzten Mal, sonst das Ziel der Routine.
enum FocusSetValues {
    static func filled(_ set: LoggedSet, previous: LoggedSet?, lift: Lift, target: Int?) -> LoggedSet {
        var result = set
        if result.kg == nil, lift.measure != .time { result.kg = previous?.kg }
        if result.reps == nil { result.reps = previous?.reps ?? target }
        return result
    }
}

/// Große Zahl mit − und + darunter. Wischen nach oben oder unten ändert sie, Tippen öffnet die Tastatur.
struct BigNumber: View {
    let title: String
    let value: Double?
    let step: Double
    let decimals: Bool
    var snap = false
    let onCommit: (Double) -> Void

    @State private var isEditing = false
    @State private var text = ""
    /// Wert und Schrittzahl zu Beginn des Wischens.
    @State private var dragBase: Double?
    @State private var dragSteps = 0
    @FocusState private var fieldFocused: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var numberHeight: CGFloat = 80

    private var display: String { value.map { NumberCell.format($0, decimals: decimals) } ?? "0" }

    var body: some View {
        VStack(spacing: 6) {
            number
                .frame(maxWidth: .infinity)
                .frame(height: numberHeight)
            Text(title)
                .font(Brand.font(.subheadline))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                stepButton("minus", label: T("focus.minus", title)) { change(-1) }
                stepButton("plus", label: T("focus.plus", title)) { change(1) }
            }
            .padding(.top, 4)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private var number: some View {
        if isEditing {
            TextField(display, text: $text)
                .keyboardType(decimals ? .decimalPad : .numberPad)
                .multilineTextAlignment(.center)
                .font(Brand.big(56))
                .monospacedDigit()
                .focused($fieldFocused)
                .onAppear { DispatchQueue.main.async { fieldFocused = true } }
                .onChange(of: text) { _, new in
                    if let parsed = NumberCell.parse(new) { onCommit(parsed) }
                }
                .onChange(of: fieldFocused) { _, now in
                    if !now { isEditing = false }
                }
                .accessibilityLabel(title)
        } else {
            Text(display)
                .font(Brand.big(72))
                .monospacedDigit()
                .foregroundStyle(value == nil ? Color.secondary : Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { startEditing() }
                .highPriorityGesture(drag)
                .accessibilityElement()
                .accessibilityLabel(title)
                .accessibilityValue(display)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { startEditing() }
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: change(1)
                    case .decrement: change(-1)
                    @unknown default: break
                    }
                }
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { gesture in
                let base = dragBase ?? value ?? 0
                dragBase = base
                let steps = StepMath.steps(forDrag: gesture.translation.height)
                guard steps != dragSteps else { return }
                dragSteps = steps
                onCommit(StepMath.advance(base, steps: steps, step: step, snap: snap))
                Haptics.tick()
            }
            .onEnded { _ in
                dragBase = nil
                dragSteps = 0
            }
    }

    private func startEditing() {
        text = ""
        isEditing = true
    }

    private func change(_ steps: Int) {
        onCommit(StepMath.advance(value ?? 0, steps: steps, step: step, snap: snap))
        Haptics.tick()
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Brand.ink)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Eine Satz-Zeile: Nummer (Tipp = Art wählen), Vorwert (Tipp = übernehmen), kg, Wdh., Haken.
struct SetRow: View {
    @Environment(\.theme) private var theme
    let number: Int
    let set: LoggedSet
    let previous: LoggedSet?
    let measure: Measure
    /// Dauer in Minuten statt Sekunden (Ausdauer).
    var inMinutes = false
    /// Ziel aus der Routine, steht blass im Feld, solange es keinen Vorwert gibt.
    var target: Int?
    var focused: FocusState<Bool>.Binding
    let onChange: (LoggedSet) -> Void
    let onToggle: () -> Void
    let onDelete: () -> Void
    /// Spalte „RPE“ (nur wenn in den Einstellungen eingeschaltet).
    var showsRPE = false
    /// Ohne Wiederholungen gibt es nichts abzuhaken.
    var canToggle = true

    private var amountTitle: String {
        if inMinutes { return T("set.col.min") }
        return measure == .time ? T("set.col.sec") : T("set.col.reps")
    }

    private var amountPlaceholder: String {
        guard let stored = previous?.reps ?? target else { return amountTitle }
        return LogMath.kg(SetAmount.shown(stored, inMinutes: inMinutes))
    }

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
                    .font(Brand.font(.subheadline, weight: .bold))
                    .foregroundStyle(set.kind == .normal ? Color.primary : Brand.accentText)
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
                    .font(Brand.font(.subheadline))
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
                let unit = WeightUnit.current
                NumberCell(value: set.kg.map(unit.value), decimals: true,
                           placeholder: previous?.kg.map(unit.number) ?? unit.symbol, focused: focused) { value in
                    var changed = set
                    changed.kg = value.map { unit.kilograms(from: $0) }
                    onChange(changed)
                }
                .frame(width: 64)
                .accessibilityLabel(unit.symbol)
            }
            NumberCell(value: set.reps.map { SetAmount.shown($0, inMinutes: inMinutes) }, decimals: inMinutes,
                       placeholder: amountPlaceholder, focused: focused) { value in
                var changed = set
                changed.reps = value.map { SetAmount.stored($0, inMinutes: inMinutes) }
                onChange(changed)
            }
            .frame(width: 56)
            .accessibilityLabel(amountTitle)

            if showsRPE {
                rpeMenu
            }

            Button(action: onToggle) {
                Image(systemName: "checkmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(set.done ? theme.onAccent : Color.secondary)
                    .frame(width: 40, height: 36)
                    .background(set.done ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.14)),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!canToggle)
            .accessibilityLabel(set.done ? T("set.undo") : T("set.done"))
        }
        // Eine Tabelle mit festen Spalten: ab hier würden Zahlen abgeschnitten, die großen Zahlen oben wachsen weiter.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.vertical, 2)
        .background(set.done ? theme.accent.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    /// RPE-Feld: Tipp öffnet die Auswahl 6–10, „Keine Angabe“ löscht den Wert.
    private var rpeMenu: some View {
        Menu {
            Button(T("rpe.none")) {
                var changed = set
                changed.rpe = nil
                onChange(changed)
            }
            ForEach(RPE.choices, id: \.self) { value in
                Button {
                    var changed = set
                    changed.rpe = value
                    onChange(changed)
                } label: {
                    if value == set.rpe { Label(RPE.number(value), systemImage: "checkmark") } else { Text(RPE.number(value)) }
                }
            }
        } label: {
            Text(set.rpe.map(RPE.number) ?? "–")
                .font(.body.weight(.semibold))
                .foregroundStyle(set.rpe == nil ? Color.secondary : Color.primary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 44, height: 36)
                .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .accessibilityLabel(set.rpe.map(RPE.label) ?? T("rpe.short"))
    }
}

/// Freiwillige Auswahl der Anstrengung (RPE) nach „Satz erledigt“: Kopf mit Übung und Satz, kurze Erklärung,
/// Zahlen 6–10 als Chips, Schließen-Kreuz. Blockiert nichts.
struct RPEChips: View {
    @Environment(\.theme) private var theme
    let header: String
    let selected: Double?
    let onPick: (Double) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(header)
                    .font(Brand.font(.subheadline, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 44, minHeight: 32)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("rpe.dismiss"))
            }
            Text(T("rpe.explain"))
                .font(Brand.font(.footnote))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(RPE.choices, id: \.self) { value in
                        Button {
                            Haptics.tick()
                            onPick(value)
                        } label: {
                            Text(RPE.number(value))
                                .font(theme.number(.headline))
                                .monospacedDigit()
                                .foregroundStyle(value == selected ? theme.onAccent : Color.primary)
                                .frame(minWidth: 44, minHeight: 40)
                                .background(value == selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.14)),
                                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(RPE.label(value))
                    }
                }
            }
        }
        .padding(12)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// Zahlenfeld mit eigenem Text, damit „62,“ beim Tippen nicht verschwindet. Übernimmt Änderungen von außen (Vorwert).
struct NumberCell: View {
    let value: Double?
    let decimals: Bool
    let placeholder: String
    var focused: FocusState<Bool>.Binding
    var font: Font = .body.weight(.semibold)
    var height: CGFloat = 36
    let onCommit: (Double?) -> Void

    @State private var text = ""

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(decimals ? .decimalPad : .numberPad)
            .multilineTextAlignment(.center)
            .font(font)
            .monospacedDigit()
            .minimumScaleFactor(0.6)
            .frame(height: height)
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

/// Steigerungs-Vorschlag: ein Link („70 kg probieren“), der alle offenen Sätze umstellt, darunter klein der Grund.
struct AdviceLine: View {
    let advice: LogMath.Advice
    let measure: Measure
    let previous: [LoggedSet]
    /// Aktueller Satz; steht der Vorschlag dort schon, verschwindet der Link.
    let current: LoggedSet
    /// Letztes Mal alle Arbeitssätze mit RPE bis 8 (nur bei eingeschalteter RPE-Erfassung).
    var easy = false
    let onApply: (Double?, Int?) -> Void

    var body: some View {
        if let offer = AdviceOffer(advice, measure: measure, previous: previous) {
            if !offer.isApplied(to: current) {
                VStack(spacing: 2) {
                    Button {
                        Haptics.tick()
                        onApply(offer.kg, offer.reps)
                    } label: {
                        Text(offer.title)
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.accentText)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    reason(easy ? offer.reason + " " + T("advice.rpe.easy") : offer.reason)
                }
            }
        } else if case let .hold(setNumber, got, target) = advice {
            reason(measure == .time ? T("advice.hold.time", setNumber, got, target) : T("advice.hold.reps", setNumber, got, target))
        }
    }

    private func reason(_ text: String) -> some View {
        Text(text)
            .font(Brand.font(.footnote))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}

/// Vorschlag als fertige Zahl zum Antippen. `nil` bei „halten“.
struct AdviceOffer: Equatable {
    var kg: Double?
    var reps: Int?
    let title: String
    let reason: String

    init?(_ advice: LogMath.Advice, measure: Measure, previous: [LoggedSet], unit: WeightUnit = .current) {
        // Mehr geht vom schwächsten Arbeitssatz des letzten Mals aus, nicht vom besten.
        let least = previous.filter { $0.kind.isWorking && $0.kind != .drop && $0.done }.compactMap(\.reps).min() ?? 0
        switch advice {
        case let .increase(from, step, sets, reps):
            let next = unit.increased(from, kgIncrement: step)
            kg = next
            title = T("advice.try", unit.format(next))
            reason = T("advice.why.kg", sets, reps, unit.format(from))
        case let .moreReps(more):
            reps = least + more
            title = T("advice.try", T("set.text.reps", least + more))
            reason = T("advice.why.reps", least)
        case let .moreTime(seconds):
            reps = least + seconds
            title = T("advice.try", SetText.time(least + seconds))
            reason = T("advice.why.time", least)
        case .hold:
            return nil
        }
    }

    func isApplied(to set: LoggedSet) -> Bool {
        if let kg { return (set.kg ?? 0) >= kg - 0.01 }
        if let reps { return (set.reps ?? 0) >= reps }
        return true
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
