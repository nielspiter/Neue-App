import SwiftUI
import SwiftData
import PhotoCore

/// Laufendes Training (Entwurf Training-3, „Fokus-Übung“): Kopf mit Routinen-Name, Trainingsuhr und Volumen;
/// erledigte und kommende Übungen eingeklappt, die aktuelle Übung offen mit großen Zählern, Vorwert zum Übernehmen,
/// großem Erledigt-Knopf und Steigern-Hinweis. Die Satz-Tabelle (jeden Satz einzeln bearbeiten) bleibt je Übung aufklappbar.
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
    /// Von Hand geöffnete Übung; ohne Wahl ist die erste Übung mit offenem Satz offen.
    @State private var focusID: UUID?
    /// Übungen mit aufgeklappter Satz-Tabelle.
    @State private var tables: Set<UUID> = []
    @FocusState private var focused: Bool
    /// Anstrengung (RPE) je Satz erfassen (Einstellungen, Standard aus).
    @AppStorage(RPE.storageKey) private var rpeOn = false
    /// Gerade erledigter Satz, für den die RPE-Auswahl angeboten wird (freiwillig, wegtippbar).
    @State private var rpePending: RPEPending?

    struct RPEPending: Equatable {
        let entry: UUID
        let set: UUID
    }

    var body: some View {
        NavigationStack {
            Group {
                if let current = session.current {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            header(current)
                            entryList(current)
                            addExerciseRow
                            Button(T("workout.discard"), role: .destructive) { confirmDiscard = true }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 8)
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
            .sheet(item: $replacing) { entry in
                LiftPickerSheet(single: true) { ids in
                    if let id = ids.first { session.replace(entry: entry.id, with: id) }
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
                Button(T("common.done")) {}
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

    // MARK: Kopf

    private func header(_ current: ActiveWorkout) -> some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(current.title.uppercased())
                    .font(Brand.font(.caption, weight: .bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(LogMath.clock(context.date.timeIntervalSince(current.start)))
                        .font(theme.number(.largeTitle))
                        .monospacedDigit()
                        .lineLimit(1)
                }
                Text(T("workout.duration")).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 0) {
                Text(LogMath.volume(current.volume))
                    .font(theme.number(.title2))
                    .monospacedDigit()
                    .lineLimit(1)
                Text(T("routine.sets", current.doneSetCount)).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
        .accessibilityElement(children: .combine)
    }

    // MARK: Übungen

    /// Offene Übung: von Hand gewählt, sonst die erste mit einem offenen Satz.
    private func focusEntryID(_ current: ActiveWorkout) -> UUID? {
        if let focusID, current.entries.contains(where: { $0.id == focusID }) { return focusID }
        return current.entries.first(where: { entry in entry.sets.contains { !$0.done } })?.id
    }

    private func entryList(_ current: ActiveWorkout) -> some View {
        let focus = focusEntryID(current)
        return Group {
            ForEach(Array(current.entries.enumerated()), id: \.element.id) { index, entry in
                if entry.id == focus {
                    focusCard(entry, start: current.start)
                } else {
                    collapsedRow(entry, number: index + 1)
                }
            }
            // Alle Übungen fertig (keine offene Karte): RPE-Auswahl für den letzten Satz trotzdem anbieten.
            if focus == nil, rpeOn, let pending = rpePending {
                rpePrompt(pending)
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
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(finished ? theme.accent : Color.secondary.opacity(0.16))
                    if finished {
                        Image(systemName: "checkmark")
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(theme.onAccent)
                    } else {
                        Text("\(number)")
                            .font(theme.number(.headline))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 32, height: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lift.name)
                        .font(Brand.font(.headline))
                        .foregroundStyle(finished ? Color.secondary : Color.primary)
                        .lineLimit(2)
                    Text(collapsedDetail(entry))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("focus.open.hint"))
    }

    private func collapsedDetail(_ entry: LoggedExercise) -> String {
        let done = entry.doneSets.count
        if done > 0 { return T("focus.progress", done, entry.sets.count) }
        var text = T("routine.sets", entry.sets.count)
        if let kg = entry.sets.first(where: { ($0.kg ?? 0) > 0 })?.kg {
            text += " · " + WeightUnit.current.format(kg)
        }
        return text
    }

    /// Offene Karte der aktuellen Übung.
    private func focusCard(_ entry: LoggedExercise, start: Date) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = LogMath.previousSets(liftID: entry.liftID, before: start, in: workouts)
        let advice = LogMath.advice(lift: lift, previous: previous, target: entry.targetReps)
        let currentIndex = entry.sets.firstIndex { !$0.done }
        let showsTable = tables.contains(entry.id)
        return VStack(alignment: .leading, spacing: 14) {
            focusTitle(entry, lift: lift)
            HStack(spacing: 10) {
                SmallChip(text: chipText(entry, currentIndex: currentIndex))
                SetDots(sets: entry.sets, current: currentIndex)
                Spacer(minLength: 0)
                if isInSuperset(entry) {
                    SmallChip(text: T("superset.chip"), systemImage: "link")
                }
            }
            if !entry.note.isEmpty {
                Text(entry.note).font(Brand.font(.footnote)).foregroundStyle(.secondary)
            }
            if let index = currentIndex {
                FocusSetPanel(set: entry.sets[index],
                              previous: LogMath.previousSet(at: index, in: entry.sets, previous: previous, fallbackToLast: true),
                              lift: lift, target: entry.targetReps, focused: $focused,
                              onChange: { session.update($0, in: entry.id) },
                              onDone: { complete($0, in: entry.id) })
                .id(entry.sets[index].id)
            } else {
                Text(T("focus.alldone.d")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                addSetButton(entry)
            }
            if rpeOn, let pending = rpePending {
                rpePrompt(pending)
            }
            if let advice {
                AdviceLine(advice: advice, easy: rpeOn && LogMath.allSetsEasy(previous))
            }
            Button {
                focused = false
                withAnimation(.easeInOut(duration: 0.2)) {
                    toggleTable(entry.id)
                }
            } label: {
                Label(showsTable ? T("focus.table.hide") : T("focus.table.show"),
                      systemImage: showsTable ? "chevron.up" : "list.number")
                    .font(Brand.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Brand.accentText)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.plain)
            if showsTable {
                setTable(entry, lift: lift, previous: previous)
            }
        }
        .padding(16)
        .cardSurface(selected: true)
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
                .font(Brand.heading(.title2))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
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
                Button(role: .destructive) { session.remove(entry: entry.id) } label: { Label(T("workout.remove"), systemImage: "trash") }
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
                Text(lift.measure == .time ? T("set.col.sec") : T("set.col.reps")).frame(width: 56)
                if rpeOn {
                    Text(T("rpe.short")).frame(width: 44)
                }
                Image(systemName: "checkmark").frame(width: 40)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                SetRow(number: workingNumber(entry.sets, index), set: set,
                       previous: LogMath.previousSet(at: index, in: entry.sets, previous: previous),
                       measure: lift.measure, focused: $focused,
                       onChange: { session.update($0, in: entry.id) },
                       onToggle: {
                           focused = false
                           Haptics.tick()
                           session.toggleDone(set, in: entry.id)
                       },
                       onDelete: { session.removeSet(set.id, from: entry.id) },
                       showsRPE: rpeOn)
            }
            addSetButton(entry)
        }
    }

    private func addSetButton(_ entry: LoggedExercise) -> some View {
        Button {
            session.addSet(to: entry.id)
        } label: {
            Label(T("workout.addset"), systemImage: "plus")
                .font(Brand.font(.subheadline, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    /// Gestrichelte Zeile „Übung hinzufügen“.
    private var addExerciseRow: some View {
        Button {
            picking = true
        } label: {
            Label(T("workout.add"), systemImage: "plus")
                .font(Brand.font(.headline, weight: .bold))
                .foregroundStyle(Brand.accentText)
                .frame(maxWidth: .infinity, minHeight: 52)
                .overlay {
                    RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                        .strokeBorder(theme.accent.opacity(0.6), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Satz abhaken (mit den eingetragenen oder übernommenen Werten). Ist die Übung fertig, öffnet sich die nächste offene.
    private func complete(_ set: LoggedSet, in entry: UUID) {
        focused = false
        Haptics.tick()
        // Supersatz: ohne Pause zur Partner-Übung; die Pause läuft erst nach der Runde.
        var partner: (index: Int, wraps: Bool)?
        if let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry }) {
            var after = entries
            if let s = after[index].sets.firstIndex(where: { $0.id == set.id }) { after[index].sets[s].done = true }
            partner = LogMath.nextInSuperset(after, after: index)
        }
        session.toggleDone(set, in: entry, rest: partner.map { $0.wraps } ?? true)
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
        guard var current = session.current else { return }
        // Nur Übungen mit mindestens einem erledigten Satz; leere Sätze fallen weg.
        current.entries = current.entries.compactMap { entry in
            var e = entry
            e.sets = entry.sets.filter(\.done)
            return e.sets.isEmpty ? nil : e
        }
        // Im Training geänderte Pausen gehen in die Routine, aus der das Training gestartet wurde (nur geänderte Übungen).
        if let routineID = current.routineID, let routine = routines.first(where: { $0.id == routineID }),
           let all = session.current?.entries, all.contains(where: { $0.restChanged == true }) {
            routine.items = LogMath.applyChangedRest(from: all, to: routine.items)
        }
        for index in current.entries.indices { current.entries[index].restChanged = nil }
        let workout = Workout(start: current.start, end: .now, title: title, note: note, feeling: feeling,
                              routineID: current.routineID, entries: current.entries)
        context.insert(workout)
        try? context.save()
        finishing = false
        session.discard()
        onSaved(workout)
    }
}

/// Markenzeichen „Bogen“ je Satz: erledigt = Bogen in Tinte mit Wiederholungen darunter,
/// aktueller Satz = gestrichelter Bogen im Akzent, offene Sätze = feine graue Grundlinie mit Nummer.
struct SetDots: View {
    let sets: [LoggedSet]
    let current: Int?

    var body: some View {
        HStack(alignment: .bottom, spacing: sets.count > 5 ? 4 : 6) {
            ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                VStack(spacing: 3) {
                    SetArc(state: set.done ? .done : (index == current ? .current : .open))
                        .frame(width: sets.count > 5 ? 18 : 26, height: 16)
                    Text(label(index, set))
                        .font(Brand.font(.caption2, weight: index == current ? .semibold : .regular))
                        .foregroundStyle(index == current ? Brand.accentText : (set.done ? Brand.ink : Color.secondary))
                        .monospacedDigit()
                        .lineLimit(1)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func label(_ index: Int, _ set: LoggedSet) -> String {
        if set.done, let reps = set.reps { return "\(reps)" }
        return "\(index + 1)"
    }
}

/// Ein einzelner Satz-Bogen (siehe `SetDots`).
struct SetArc: View {
    enum Phase { case done, current, open }
    let state: Phase

    var body: some View {
        Canvas { context, size in
            let base = size.height - 1.5
            var path = Path()
            path.move(to: CGPoint(x: 1.5, y: base))
            if state == .open {
                path.addLine(to: CGPoint(x: size.width - 1.5, y: base))
            } else {
                let h = (size.height - 3) * 1.33
                path.addCurve(to: CGPoint(x: size.width - 1.5, y: base),
                              control1: CGPoint(x: 1.5, y: base - h),
                              control2: CGPoint(x: size.width - 1.5, y: base - h))
            }
            switch state {
            case .done:
                context.stroke(path, with: .color(Brand.ink), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            case .current:
                context.stroke(path, with: .color(Brand.accent), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [3, 3]))
            case .open:
                context.stroke(path, with: .color(.secondary.opacity(0.4)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }
        }
    }
}

/// Aktueller Satz groß: „Letztes Mal … · übernehmen“, Zähler für kg und Wdh. mit großen − und +, Knopf „Satz erledigt“.
struct FocusSetPanel: View {
    @Environment(\.theme) private var theme
    let set: LoggedSet
    let previous: LoggedSet?
    let lift: Lift
    let target: Int?
    var focused: FocusState<Bool>.Binding
    let onChange: (LoggedSet) -> Void
    let onDone: (LoggedSet) -> Void

    /// Satz mit Vorwerten, wo nichts eingetragen ist (wie die grauen Platzhalter).
    private var filled: LoggedSet {
        var result = set
        if result.kg == nil, lift.measure != .time { result.kg = previous?.kg }
        if result.reps == nil { result.reps = previous?.reps ?? target }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let previous {
                lastTimeRow(previous)
            }
            if lift.measure != .time {
                // Anzeige und Eingabe in der gewählten Einheit, gespeichert in kg.
                let unit = WeightUnit.current
                StepCounter(title: unit.symbol, value: set.kg.map(unit.value), placeholder: previous?.kg.map(unit.value),
                            step: unit.step(kgIncrement: lift.increment), decimals: true, focused: focused,
                            snap: unit == .lb) { value in
                    var changed = set
                    changed.kg = value.map { unit.kilograms(from: $0) }
                    onChange(changed)
                }
            }
            StepCounter(title: lift.measure == .time ? T("set.col.sec") : T("set.col.reps"),
                        value: set.reps.map { Double($0) },
                        placeholder: (previous?.reps ?? target).map { Double($0) },
                        step: lift.measure == .time ? 5 : 1, decimals: false, focused: focused) { value in
                var changed = set
                changed.reps = value.map { Int($0) }
                onChange(changed)
            }
            Button {
                onDone(filled)
            } label: {
                Label(T("set.done"), systemImage: "checkmark")
                    .font(Brand.font(.title3, weight: .heavy))
                    .foregroundStyle(Color(uiColor: .systemBackground))
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .background(Brand.ink.opacity(filled.reps == nil ? 0.4 : 1),
                                in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(filled.reps == nil)
        }
    }

    private func lastTimeRow(_ previous: LoggedSet) -> some View {
        HStack(spacing: 8) {
            Text(T("focus.last")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
            Text(SetText.short(previous, measure: lift.measure))
                .font(Brand.font(.subheadline, weight: .bold))
                .monospacedDigit()
            Spacer(minLength: 4)
            Button {
                var changed = set
                changed.kg = previous.kg
                changed.reps = previous.reps
                onChange(changed)
                Haptics.tick()
            } label: {
                Text(T("focus.use"))
                    .font(Brand.font(.subheadline, weight: .bold))
                    .foregroundStyle(Brand.accentText)
                    .frame(minHeight: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("set.prev.use", SetText.short(previous, measure: lift.measure)))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

/// Zähler mit großen − und + (52 pt) und großer Zahl; die Zahl lässt sich auch eintippen.
struct StepCounter: View {
    @Environment(\.theme) private var theme
    let title: String
    let value: Double?
    let placeholder: Double?
    let step: Double
    let decimals: Bool
    var focused: FocusState<Bool>.Binding
    /// Auf das Raster von `step` springen (lb: 132,3 → 135 bzw. 130), damit krumme umgerechnete Werte glatt werden.
    var snap = false
    let onCommit: (Double?) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(Brand.font(.subheadline, weight: .bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(minWidth: 38, alignment: .leading)
            stepButton("minus", label: T("focus.minus", title)) { change(by: -step) }
            NumberCell(value: value, decimals: decimals,
                       placeholder: placeholder.map { NumberCell.format($0, decimals: decimals) } ?? "0",
                       focused: focused, font: theme.number(.largeTitle), height: 56, onCommit: onCommit)
                .accessibilityLabel(title)
            stepButton("plus", label: T("focus.plus", title)) { change(by: step) }
        }
    }

    private func change(by delta: Double) {
        let base = value ?? placeholder ?? 0
        var next = max(0, base + delta)
        if snap, step > 0 {
            let grid = delta > 0 ? (base / step).rounded(.down) * step + step : (base / step).rounded(.up) * step - step
            next = max(0, grid)
        }
        onCommit(decimals ? next : next.rounded())
        Haptics.tick()
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2.weight(.heavy))
                .foregroundStyle(.primary)
                .frame(width: 52, height: 52)
                .background(Color.secondary.opacity(0.16), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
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
    var focused: FocusState<Bool>.Binding
    let onChange: (LoggedSet) -> Void
    let onToggle: () -> Void
    let onDelete: () -> Void
    /// Spalte „RPE“ (nur wenn in den Einstellungen eingeschaltet).
    var showsRPE = false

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
            NumberCell(value: set.reps.map { Double($0) }, decimals: false,
                       placeholder: previous?.reps.map { "\($0)" } ?? (measure == .time ? T("set.col.sec") : T("set.col.reps")),
                       focused: focused) { value in
                var changed = set
                changed.reps = value.map { Int($0) }
                onChange(changed)
            }
            .frame(width: 56)
            .accessibilityLabel(measure == .time ? T("set.col.sec") : T("set.col.reps"))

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
            .accessibilityLabel(set.done ? T("set.undo") : T("set.done"))
        }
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

/// Steigern-Hinweis mit Begründung (Vorsprung V2).
struct AdviceLine: View {
    @Environment(\.theme) private var theme
    let advice: LogMath.Advice
    /// Letztes Mal alle Arbeitssätze mit RPE bis 8 (nur bei eingeschalteter RPE-Erfassung).
    var easy = false

    var body: some View {
        let c = content
        let highlight = c.2
        Label(easy && highlight ? c.0 + " " + T("advice.rpe.easy") : c.0, systemImage: c.1)
            .font(Brand.font(.footnote, weight: .medium))
            .foregroundStyle(highlight ? Brand.accentText : Color.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background((highlight ? theme.accent : Color.secondary).opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var content: (String, String, Bool) {
        switch advice {
        case let .increase(from, step, sets, reps):
            let unit = WeightUnit.current
            return (T("advice.increase", sets, reps, unit.format(from), unit.format(unit.increased(from, kgIncrement: step))),
                    "arrow.up.circle.fill", true)
        case let .moreReps(reps):
            return (T("advice.reps", reps), "arrow.up.circle.fill", true)
        case let .moreTime(seconds):
            return (T("advice.time", seconds), "arrow.up.circle.fill", true)
        case let .hold(setNumber, got, target):
            return (T("advice.hold", setNumber, got, target), "equal.circle.fill", false)
        }
    }
}

/// Pausen-Leiste unten (Entwurf Training-3, Zweitbewertung: dünner Ring statt Balken): dünner Ring im Akzent mit der
/// verbleibenden Zeit daneben, −15, +15, Weiter. Ende mit Vibration.
struct RestBar: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if session.restEnd != nil {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = session.restRemaining(at: context.date) ?? 0
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        RestRing(share: share(left))
                            .frame(width: 40, height: 40)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(T("rest.title"))
                                .font(Brand.font(.caption, weight: .bold))
                                .foregroundStyle(.secondary)
                            Text(LogMath.clock(TimeInterval(left)))
                                .font(theme.number(.title))
                                .monospacedDigit()
                                .lineLimit(1)
                        }
                        .accessibilityElement(children: .combine)
                        Spacer(minLength: 4)
                        adjustButton("−15") { session.adjustRest(by: -15) }
                            .accessibilityLabel(T("rest.minus"))
                        adjustButton("+15") { session.adjustRest(by: 15) }
                            .accessibilityLabel(T("rest.plus"))
                        Button {
                            session.stopRest()
                        } label: {
                            Text(T("rest.skip"))
                                .font(Brand.font(.headline, weight: .heavy))
                                .foregroundStyle(theme.onAccent)
                                .lineLimit(1)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 48)
                                .background(theme.accent, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(.bar)
                .onChange(of: left == 0, initial: true) { _, ended in
                    if ended {
                        Haptics.success()
                        session.stopRest()
                    }
                }
            }
        }
    }

    private func share(_ left: Int) -> CGFloat {
        min(max(CGFloat(left) / CGFloat(max(session.restTotal, 1)), 0), 1)
    }

    private func adjustButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(theme.number(.headline))
                .foregroundStyle(.primary)
                .monospacedDigit()
                .frame(minWidth: 52, minHeight: 48)
                .background(Color.secondary.opacity(0.16), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// Dünner Ring der Pausen-Uhr: graue Spur, darüber der Rest der Pause im Akzent (2,5 pt, runde Enden), oben beginnend.
struct RestRing: View {
    @Environment(\.theme) private var theme
    let share: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: share)
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: share)
        }
        .padding(1.25)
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
