import SwiftUI
import SwiftData
import PhotoCore

/// Laufendes Training: je Satz eine Seite mit dem Gewicht groß, der beladenen Stange und den Wiederholungen im Daumenbereich.
/// Meist reicht ein Tipp auf „Satz 1 geschafft“; danach gehört die ganze Seite der Pause (`RestPage`). Die übrigen Übungen
/// stehen unter der Stange, die Satz-Tabelle öffnet das Menü.
struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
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
    /// Frage „Sehr kurzes Training, trotzdem speichern?“ (unter 2 Minuten oder kein erledigter Satz).
    @State private var confirmShort = false
    @State private var noteFor: LoggedExercise?
    @State private var replacing: LoggedExercise?
    @State private var platesFor: LoggedExercise?
    /// Übung, deren Satz-Tabelle offen ist.
    @State private var tableFor: LoggedExercise?
    @State private var editingTitle = false
    /// Übung mit erledigten Sätzen: vor dem Entfernen fragen.
    @State private var removing: LoggedExercise?
    /// Von Hand geöffnete Übung; ohne Wahl ist die erste Übung mit offenem Satz offen.
    @State private var focusID: UUID?
    /// Übungen mit dem eigenen Körper, für die ein Zusatzgewicht eingetragen wird.
    @State private var weighted: Set<UUID> = []
    /// Während der Pause den nächsten Satz ansehen und ändern; die Uhr steht dann klein darüber.
    @State private var looksAhead = false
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

    /// Die Pause hat die ganze Seite, außer jemand schaut schon auf den nächsten Satz.
    private var resting: Bool { session.restEnd != nil && !looksAhead }

    var body: some View {
        NavigationStack {
            sheeted
            .alert(T("workout.rename"), isPresented: $editingTitle) {
                TextField(T("workout.rename"), text: Binding(
                    get: { session.current?.title ?? "" },
                    set: { session.current?.title = $0 }
                ))
                Button(T("common.done")) { session.syncLive() }
            }
            .confirmationDialog(openTitle, isPresented: $confirmOpenSets, titleVisibility: .visible) {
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
            .confirmationDialog(T("workout.discard.q", session.current?.title ?? ""), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("workout.discard"), role: .destructive) { session.discard() }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("workout.discard.msg"))
            }
        }
        .onChange(of: session.restEnd == nil) { _, _ in looksAhead = false }
    }

    private var openTitle: String {
        let count = session.current?.openFilledCount ?? 0
        return count == 1 ? T("workout.open.q.one") : T("workout.open.q", count)
    }

    /// Eigene Eigenschaften, damit die Kette in `body` für den Übersetzer kurz bleibt.
    private var sheeted: some View {
        guarded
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
            .sheet(item: $tableFor) { entry in
                SetTableSheet(entryID: entry.id, previous: previousSets(entry.liftID), showsRPE: rpeOn, onChecked: askForAlertsOnce)
            }
    }

    private var guarded: some View {
        content
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(resting ? Brand.calm : Brand.page, for: .navigationBar)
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

    private func previousSets(_ liftID: String) -> [LoggedSet] {
        LogMath.previousSets(liftID: liftID, before: session.current?.start ?? .now, in: workouts)
    }

    // MARK: Kopf

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                session.isPresented = false
            } label: {
                Image(systemName: "chevron.down")
            }
            .tint(Brand.ink)
            .accessibilityLabel(T("workout.minimize"))
        }
        ToolbarItem(placement: .principal) {
            Button {
                if !resting { editingTitle = true }
            } label: {
                Text(resting ? T("rest.title") : session.current?.title ?? "")
                    .font(Brand.font(.headline, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    // Die Leiste wächst nicht mit; so bleibt der Name auch bei größter Schrift in der Mitte.
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            .accessibilityHint(resting ? "" : T("workout.rename"))
        }
        if !resting {
            // Immer tippbar: Ein grauer Knopf sagte nicht, warum. Ohne einen einzigen Satz fragt er, ob das Training weg kann.
            ToolbarItem(placement: .topBarTrailing) {
                Button { finishTapped() } label: {
                    Text(T("workout.finish"))
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
                .tint(Brand.ink)
            }
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button(T("common.done")) { hideKeyboard() }
        }
    }

    // MARK: Inhalt

    @ViewBuilder
    private var content: some View {
        if let current = session.current {
            ZStack {
                if resting {
                    RestPage(done: lastDone(current), next: nextUp(current), onLook: { looksAhead = true }) {
                        restHint
                        if rpeOn, let pending = rpePending { rpePrompt(pending) }
                    }
                    .transition(.opacity)
                } else {
                    workPage(current)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: resting)
        } else {
            Color.clear
        }
    }

    private func workPage(_ current: ActiveWorkout) -> some View {
        let focus = current.entries.first { $0.id == focusEntryID(current) }
        let step = focus.flatMap { currentStep($0) }
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        currentPart(current, focus: focus, step: step)
                    }
                    // Der Satz füllt genau eine Seite; die übrigen Übungen beginnen darunter und werden nie vom Fuß angeschnitten.
                    .frame(minHeight: step != nil && !typeSize.isAccessibilitySize ? geo.size.height : nil, alignment: .top)
                    others(current, focus: focus?.id)
                        .padding(.horizontal, 20)
                        .padding(.top, 28)
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Bei sehr großer Schrift rollt der Knopf mit, damit er nichts verdeckt.
            if !typeSize.isAccessibilitySize {
                actions(current, focus: focus, step: step).thumbPanel()
            }
        }
    }

    @ViewBuilder
    private func currentPart(_ current: ActiveWorkout, focus: LoggedExercise?, step: CurrentStep?) -> some View {
        if session.restEnd != nil {
            RestStrip { looksAhead = false }
                .padding(.horizontal, 20)
        }
        if current.entries.isEmpty {
            emptyWorkout
        } else if let focus {
            focusBlock(focus, step: step, in: current)
        } else {
            allDone
        }
        if rpeOn, session.restEnd == nil, let pending = rpePending {
            rpePrompt(pending)
                .padding(.horizontal, 20)
                .padding(.top, 16)
        }
    }

    /// Offene Übung: von Hand gewählt, sonst die erste mit einem offenen Satz.
    private func focusEntryID(_ current: ActiveWorkout) -> UUID? {
        if let focusID, current.entries.contains(where: { $0.id == focusID }) { return focusID }
        return current.entries.first(where: { entry in entry.sets.contains { !$0.done } })?.id
    }

    /// Leeres Training: die leere Stange und ein Satz, was als Nächstes kommt.
    private var emptyWorkout: some View {
        VStack(spacing: 6) {
            LoadBar(plates: [], bend: 0.10, style: .large, colors: .app)
                .frame(height: typeSize.isAccessibilitySize ? 60 : 160)
            Text(T("empty.title"))
                .font(Brand.heading(.title2))
                .foregroundStyle(Brand.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("workout.empty.msg"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.top, 48)
        .modifier(LargeTypeAction(isOn: typeSize.isAccessibilitySize) {
            Button(T("workout.add")) { picking = true }.buttonStyle(MainButtonStyle())
        })
    }

    private var allDone: some View {
        VStack(alignment: .leading, spacing: 4) {
            PageTitle(T("workout.alldone"))
            Text(T("workout.alldone.d"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .modifier(LargeTypeAction(isOn: typeSize.isAccessibilitySize) {
            Button(T("workout.finish")) { finishTapped() }.buttonStyle(MainButtonStyle())
        })
    }

    // MARK: Der aktuelle Satz

    /// Alles, was die Anzeige des aktuellen Satzes braucht, einmal gerechnet.
    private struct CurrentStep {
        let lift: Lift
        let index: Int
        let set: LoggedSet
        let ready: LoggedSet
        let before: LoggedSet?
        let offer: AdviceOffer?
        /// Liegt der Vorschlag schon auf der Stange?
        let applied: Bool
        let caption: String
    }

    private func currentStep(_ entry: LoggedExercise) -> CurrentStep? {
        guard let index = entry.sets.firstIndex(where: { !$0.done }) else { return nil }
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = previousSets(entry.liftID)
        let before = LogMath.previousSet(at: index, in: entry.sets, previous: previous, fallbackToLast: true)
        let set = entry.sets[index]
        let ready = FocusSetValues.filled(set, previous: before, lift: lift, target: entry.targetReps)
        var advice: LogMath.Advice?
        if set.kind.isWorking { advice = LogMath.advice(lift: lift, previous: previous, target: entry.targetReps) }
        var offer: AdviceOffer?
        if let advice { offer = AdviceOffer(advice, measure: lift.measure, previous: previous) }
        let applied = offer?.isApplied(to: set) ?? false
        let caption = AdviceText.caption(advice: advice, offer: offer, applied: applied, measure: lift.measure, last: before,
                                         easy: rpeOn && LogMath.allSetsEasy(previous))
        return CurrentStep(lift: lift, index: index, set: set, ready: ready, before: before, offer: offer, applied: applied, caption: caption)
    }

    private func showsWeight(_ entry: LoggedExercise, step: CurrentStep) -> Bool {
        switch step.lift.measure {
        case .weightReps: return true
        case .time: return false
        case .reps: return weighted.contains(entry.id) || (step.ready.kg ?? 0) > 0
        }
    }

    private func focusBlock(_ entry: LoggedExercise, step: CurrentStep?, in current: ActiveWorkout) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        return VStack(alignment: .leading, spacing: 0) {
            focusTitle(entry, lift: lift)
                .padding(.horizontal, 20)
            setLine(entry, step: step, in: current)
                .padding(.horizontal, 20)
            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
            }
            if let step {
                SetHero(set: step.set, ready: step.ready, lift: step.lift, showsWeight: showsWeight(entry, step: step),
                        onChange: { session.update($0, in: entry.id) })
                    .id(step.set.id)
                    .padding(.top, typeSize.isAccessibilitySize ? 8 : 4)
                // Größte Schrift: erst Gewicht, Wiederholungen und Knopf, dann das Bild dazu.
                if typeSize.isAccessibilitySize {
                    actions(current, focus: entry, step: step)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }
                SetLoad(ready: step.ready, lift: step.lift, target: entry.targetReps, previousKg: step.before?.kg, caption: step.caption,
                        onPlates: { platesFor = entry })
                    .id(step.set.id)
                    .padding(.top, typeSize.isAccessibilitySize ? 20 : 0)
            } else {
                Text(T("focus.alldone.d"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                if typeSize.isAccessibilitySize {
                    actions(current, focus: entry, step: nil)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                }
            }
        }
    }

    /// „Satz 1 von 3“ links, rechts der Weg zur nächsten Übung.
    private func setLine(_ entry: LoggedExercise, step: CurrentStep?, in current: ActiveWorkout) -> some View {
        AdaptiveStack(spacing: 12, vertical: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(step.map { T("focus.set", $0.index + 1, entry.sets.count) } ?? T("focus.progress", entry.doneSets.count, entry.sets.count))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                if isInSuperset(entry) {
                    Text(T("superset.chip"))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                }
            }
            Spacer(minLength: 0)
            // Bei größter Schrift stehen die übrigen Übungen ohnehin als Zeilen darunter.
            if !typeSize.isAccessibilitySize, let after = following(entry, in: current) {
                Button {
                    hideKeyboard()
                    withAnimation(.easeInOut(duration: 0.2)) { focusID = after.id }
                } label: {
                    Text(T("focus.after", LiftLibrary.lift(after.liftID, custom: custom).name))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("focus.open.hint"))
            }
        }
        .frame(minHeight: 44)
    }

    /// Die nächste Übung mit offenen Sätzen nach dieser.
    private func following(_ entry: LoggedExercise, in current: ActiveWorkout) -> LoggedExercise? {
        guard let index = current.entries.firstIndex(where: { $0.id == entry.id }) else { return nil }
        return current.entries.dropFirst(index + 1).first { other in other.sets.contains { !$0.done } }
    }

    /// Daumenbereich: Wiederholungen, der eine dunkle Knopf und darunter leise der Weg zurück auf das letzte Gewicht.
    @ViewBuilder
    private func actions(_ current: ActiveWorkout, focus: LoggedExercise?, step: CurrentStep?) -> some View {
        if let entry = focus, let step {
            VStack(spacing: 0) {
                if showsWeight(entry, step: step) {
                    RepsPicker(set: step.set, ready: step.ready, lift: step.lift, target: entry.targetReps,
                               onChange: { session.update($0, in: entry.id) })
                        .id(step.set.id)
                        .padding(.bottom, 18)
                }
                Button(doneTitle(step)) { complete(step.ready, in: entry.id) }
                    .buttonStyle(MainButtonStyle())
                    .disabled((step.ready.reps ?? 0) <= 0)
                if let offer = step.offer {
                    Button(step.applied ? offer.stayTitle : offer.title) {
                        Haptics.tick()
                        if step.applied {
                            session.applyAdvice(kg: offer.stayKg, reps: offer.stayReps, to: entry.id)
                        } else {
                            session.applyAdvice(kg: offer.kg, reps: offer.reps, to: entry.id)
                        }
                    }
                    .buttonStyle(SoftButtonStyle())
                    .padding(.top, 10)
                } else if step.lift.measure == .reps, !showsWeight(entry, step: step) {
                    Button(T("focus.addweight")) { weighted.insert(entry.id) }
                        .buttonStyle(SoftButtonStyle())
                        .padding(.top, 10)
                }
            }
        } else if let entry = focus {
            VStack(spacing: 0) {
                if let after = following(entry, in: current) ?? current.entries.first(where: { other in other.sets.contains { !$0.done } }) {
                    Button(T("focus.next", LiftLibrary.lift(after.liftID, custom: custom).name)) { focusID = after.id }
                        .buttonStyle(MainButtonStyle())
                } else {
                    Button(T("workout.finish")) { finishTapped() }
                        .buttonStyle(MainButtonStyle())
                        .disabled(current.doneSetCount == 0)
                }
                Button(T("workout.addset")) { session.addSet(to: entry.id) }
                    .buttonStyle(QuietButtonStyle())
            }
        } else if current.entries.isEmpty {
            Button(T("workout.add")) { picking = true }
                .buttonStyle(MainButtonStyle())
        } else {
            Button(T("workout.finish")) { finishTapped() }
                .buttonStyle(MainButtonStyle())
        }
    }

    private func doneTitle(_ step: CurrentStep) -> String {
        if typeSize.isAccessibilitySize { return T("set.done.short") }
        return step.set.kind == .warmup ? T("set.done.warmup") : T("set.done.n", step.index + 1)
    }

    // MARK: Übrige Übungen

    @ViewBuilder
    private func others(_ current: ActiveWorkout, focus: UUID?) -> some View {
        let numbered = Array(current.entries.enumerated())
        VStack(alignment: .leading, spacing: 0) {
            ForEach(numbered.filter { $0.element.id != focus }, id: \.element.id) { index, entry in
                collapsedRow(entry, number: index + 1)
                Hairline()
            }
            if !current.entries.isEmpty {
                Button {
                    picking = true
                } label: {
                    Text(T("workout.add"))
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Button(role: .destructive) {
                confirmDiscard = true
            } label: {
                Text(T("workout.discard"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Zeile einer anderen Übung: erledigt mit Haken, sonst Nummer, Name und „3 Sätze, 40 kg“.
    private func collapsedRow(_ entry: LoggedExercise, number: Int) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let finished = !entry.sets.isEmpty && entry.sets.allSatisfy(\.done)
        return Button {
            hideKeyboard()
            withAnimation(.easeInOut(duration: 0.2)) { focusID = entry.id }
        } label: {
            HStack(spacing: 12) {
                Group {
                    if finished {
                        Image(systemName: "checkmark").font(Brand.font(.subheadline, weight: .medium)).foregroundStyle(Brand.ink)
                    } else {
                        Text("\(number)").font(Brand.number(.title3)).foregroundStyle(Brand.muted)
                    }
                }
                .frame(minWidth: 24, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(lift.name.softHyphens)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(finished ? Brand.muted : Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(collapsedDetail(entry))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                }
                Spacer(minLength: 0)
                RowArrow()
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("focus.open.hint"))
    }

    private func collapsedDetail(_ entry: LoggedExercise) -> String {
        let done = entry.doneSets.count
        if entry.sets.isEmpty { return T("workout.nosets") }
        if done > 0 { return T("focus.progress", done, entry.sets.count) }
        var text = entry.sets.count == 1 ? T("routine.sets.one") : T("routine.sets", entry.sets.count)
        if let kg = entry.sets.first(where: { ($0.kg ?? 0) > 0 })?.kg {
            text += ", " + WeightUnit.current.format(kg)
        }
        return text
    }

    // MARK: Pause

    /// „70 kg × 8“ des gerade erledigten Satzes mit seiner Nummer.
    private func lastDone(_ current: ActiveWorkout) -> String {
        let entry = current.entries.first { $0.id == session.lastEntryID } ?? current.entries.last { !$0.doneSets.isEmpty }
        guard let entry, let index = entry.sets.lastIndex(where: \.done) else { return "" }
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        return T("rest.done", index + 1, SetText.short(entry.sets[index], measure: lift.measure))
    }

    private func nextUp(_ current: ActiveWorkout) -> RestNext? {
        guard let spot = LogMath.nextOpen(current.entries, after: session.lastEntryID) else { return nil }
        let entry = current.entries[spot.entry]
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = previousSets(entry.liftID)
        let before = LogMath.previousSet(at: spot.set, in: entry.sets, previous: previous, fallbackToLast: true)
        let ready = FocusSetValues.filled(entry.sets[spot.set], previous: before, lift: lift, target: entry.targetReps)
        let same = entry.id == session.lastEntryID
        let title = same ? T("rest.next.set", spot.set + 1) : T("rest.next.lift", lift.name)
        return RestNext(title: title, detail: SetText.short(ready, measure: lift.measure), kg: ready.kg, previousKg: before?.kg,
                             equipment: lift.equipment, reps: ready.reps, target: entry.targetReps)
    }

    /// Ehrlicher Hinweis, wenn Mitteilungen aus sind; wegtippbar, führt in die iPhone-Einstellungen.
    @ViewBuilder
    private var restHint: some View {
        if session.restEnd != nil, permission == .denied, !restHintHidden {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("rest.denied"))
                        .font(Brand.font(.footnote))
                        .foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        Link(T("rest.denied.open"), destination: url)
                            .font(Brand.font(.footnote, weight: .medium))
                            .tint(Brand.ink)
                            .frame(minHeight: 44)
                    }
                }
                Spacer(minLength: 4)
                Button {
                    restHintHidden = true
                } label: {
                    Image(systemName: "xmark").font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                        .frame(width: 44, height: 44)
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
            RPEChips(header: T("rpe.header", lift.name, LogMath.workingNumber(entry.sets, index)),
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

    // MARK: Menü der Übung

    private func focusTitle(_ entry: LoggedExercise, lift: Lift) -> some View {
        HStack(alignment: .center, spacing: 8) {
            PageTitle(lift.name.softHyphens)
            Spacer(minLength: 0)
            Menu {
                Button { tableFor = entry } label: { Label(T("focus.table.show"), systemImage: "list.bullet") }
                warmupButton(entry, lift: lift)
                Button { replacing = entry } label: { Label(T("workout.replace"), systemImage: "arrow.triangle.2.circlepath") }
                if let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry.id }), index < entries.count - 1 {
                    Button { session.toggleSuperset(entry: entry.id) } label: {
                        Label(entry.linkedNext == true ? T("superset.unlink") : T("superset.link"), systemImage: "link")
                    }
                }
                Button { noteFor = entry } label: { Label(T("workout.note"), systemImage: "note.text") }
                if let technique = lift.technique {
                    Button {
                        session.isPresented = false
                        launcher.check(technique)
                    } label: { Label(T("workout.technique"), systemImage: "figure.strengthtraining.functional") }
                }
                if lift.equipment == .barbell || lift.equipment == .ezBar {
                    Button { platesFor = entry } label: { Label(T("plates.title"), systemImage: "circle.circle") }
                }
                restMenu(entry)
                Button { session.move(entry: entry.id, by: -1) } label: { Label(T("workout.up"), systemImage: "arrow.up") }
                Button { session.move(entry: entry.id, by: 1) } label: { Label(T("workout.down"), systemImage: "arrow.down") }
                Button { picking = true } label: { Label(T("workout.add"), systemImage: "plus") }
                Divider()
                Button(role: .destructive) {
                    if entry.doneSets.isEmpty { session.remove(entry: entry.id) } else { removing = entry }
                } label: { Label(T("workout.remove"), systemImage: "trash") }
                Button(role: .destructive) { confirmDiscard = true } label: { Label(T("workout.discard"), systemImage: "xmark") }
            } label: {
                HeadIcon("ellipsis")
            }
            .accessibilityLabel(T("routine.more"))
        }
    }

    @ViewBuilder
    private func warmupButton(_ entry: LoggedExercise, lift: Lift) -> some View {
        if lift.equipment == .barbell || lift.equipment == .ezBar,
           let work = entry.sets.filter({ $0.kind.isWorking }).compactMap(\.kg).max(),
           !entry.sets.contains(where: { $0.kind == .warmup }) {
            Button {
                let sets = WeightUnit.current.warmupSets(workKg: work, ezBar: lift.equipment == .ezBar, kgIncrement: lift.increment)
                session.addWarmups(to: entry.id, sets: sets)
            } label: { Label(T("warmup.add"), systemImage: "flame") }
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

    // MARK: Aktionen

    /// Nur eine Frage: ohne jeden Satz, ob das Training verworfen wird, bei sehr kurzem Training die Kurz-Frage (sie zählt eingetragene Sätze mit),
    /// sonst die Frage nach Sätzen ohne Haken.
    private func finishTapped() {
        hideKeyboard()
        if session.current?.hasNothingToSave == true {
            confirmDiscard = true
        } else if session.current?.isVeryShort() == true {
            confirmShort = true
        } else if (session.current?.openFilledCount ?? 0) > 0 {
            confirmOpenSets = true
        } else {
            finishing = true
        }
    }

    /// Tastatur schließen, egal welches Zahlenfeld gerade offen ist.
    private func hideKeyboard() {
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
        Haptics.success()
        looksAhead = false
        // Supersatz: ohne Pause zur Partner-Übung; die Pause läuft erst nach der Runde. Nach dem allerletzten Satz keine Pause.
        var partner: (index: Int, wraps: Bool)?
        var isLast = false
        if let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry }) {
            var after = entries
            if let s = after[index].sets.firstIndex(where: { $0.id == set.id }) { after[index].sets[s].done = true }
            partner = LogMath.nextInSuperset(after, after: index)
            isLast = LogMath.nextOpen(after, after: entry) == nil
        }
        session.toggleDone(set, in: entry, rest: isLast ? false : partner.map { $0.wraps } ?? true)
        if isLast { session.stopRest() }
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

extension View {
    /// Fester Bereich am unteren Rand: deckender Seitengrund mit Haarlinie als klarer Oberkante. Kein Verlauf über Text.
    func thumbPanel() -> some View {
        self
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .background(Brand.page, ignoresSafeAreaEdges: .bottom)
            .overlay(alignment: .top) { Hairline() }
    }
}

/// Bei sehr großer Schrift steht der Hauptknopf im Inhalt statt fest am unteren Rand.
struct LargeTypeAction<Action: View>: ViewModifier {
    let isOn: Bool
    @ViewBuilder let action: () -> Action

    func body(content: Content) -> some View {
        if isOn {
            VStack(alignment: .leading, spacing: 20) {
                content
                action().padding(.horizontal, 20)
            }
        } else {
            content
        }
    }
}

/// „Alle Sätze bearbeiten“: alle Sätze einer Übung als Tabelle (Art ändern, löschen, Haken entfernen, Satz anhängen).
struct SetTableSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(WorkoutSession.self) private var session
    @Query private var custom: [CustomLift]
    let entryID: UUID
    let previous: [LoggedSet]
    let showsRPE: Bool
    let onChecked: () -> Void
    @FocusState private var focused: Bool

    private var entry: LoggedExercise? { session.current?.entries.first { $0.id == entryID } }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let entry {
                    table(entry, lift: LiftLibrary.lift(entry.liftID, custom: custom))
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .screenBackground()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }.tint(Brand.ink)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) { focused = false }
                }
            }
        }
    }

    private func table(_ entry: LoggedExercise, lift: Lift) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(lift.name.softHyphens)
                .padding(.bottom, 12)
            header(lift)
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                row(set, index: index, entry: entry, lift: lift)
            }
            Button(T("workout.addset")) { session.addSet(to: entry.id) }
                .buttonStyle(QuietButtonStyle())
                .padding(.top, 8)
        }
    }

    private func header(_ lift: Lift) -> some View {
        HStack(spacing: 6) {
            Text(T("set.col.set")).frame(width: 34, alignment: .leading)
            Text(T("set.col.prev")).frame(maxWidth: .infinity, alignment: .leading)
            if lift.measure != .time {
                Text(WeightUnit.current.symbol).frame(width: 64)
            }
            Text(lift.amountTitle).frame(width: 56)
            if showsRPE { Text(T("rpe.short")).frame(width: 44) }
            Color.clear.frame(width: 40, height: 1)
        }
        .font(Brand.font(.footnote))
        .foregroundStyle(Brand.muted)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityHidden(true)
    }

    private func row(_ set: LoggedSet, index: Int, entry: LoggedExercise, lift: Lift) -> some View {
        let before = LogMath.previousSet(at: index, in: entry.sets, previous: previous)
        let ready = WorkoutSession.readyToCheck(set, previous: before, lift: lift, target: entry.targetReps)
        return SetRow(number: LogMath.workingNumber(entry.sets, index), set: set,
                      previous: before,
                      measure: lift.measure, inMinutes: lift.countsMinutes, target: entry.targetReps, focused: $focused,
                      onChange: { session.update($0, in: entry.id) },
                      onToggle: {
                          focused = false
                          Haptics.tick()
                          session.toggleDone(ready, in: entry.id)
                          onChecked()
                      },
                      onDelete: { session.removeSet(set.id, from: entry.id) },
                      showsRPE: showsRPE,
                      canToggle: set.done || (ready.reps ?? 0) > 0)
    }
}

/// Eine Satz-Zeile: Nummer (Tipp = Art wählen), Vorwert (Tipp = übernehmen), kg, Wdh., Haken.
struct SetRow: View {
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
                Hairline()
                Button(role: .destructive, action: onDelete) { Label(T("set.delete"), systemImage: "trash") }
            } label: {
                Text(set.kind.short ?? "\(number)")
                    .font(Brand.font(.subheadline, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .frame(width: 34, height: 44, alignment: .leading)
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
                    .foregroundStyle(Brand.muted)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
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
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(set.done ? Brand.onInk : Brand.muted)
                    .frame(width: 40, height: 44)
                    .background(set.done ? AnyShapeStyle(Brand.ink) : AnyShapeStyle(Brand.surface2),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!canToggle)
            .accessibilityLabel(set.done ? T("set.undo") : T("set.done"))
        }
        // Eine Tabelle mit festen Spalten: ab hier würden Zahlen abgeschnitten, die großen Zahlen oben wachsen weiter.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.vertical, 2)
        .background(set.done ? Brand.surface2.opacity(0.6) : Color.clear, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
                .font(Brand.font(.body, weight: .semibold))
                .foregroundStyle(set.rpe == nil ? Brand.muted : Brand.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 44, height: 44)
                .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .accessibilityLabel(set.rpe.map(RPE.label) ?? T("rpe.short"))
    }
}

/// Freiwillige Auswahl der Anstrengung (RPE) nach „Satz erledigt“: Kopf mit Übung und Satz, kurze Erklärung,
/// Zahlen 6–10 als Chips, Schließen-Kreuz. Blockiert nichts.
struct RPEChips: View {
    let header: String
    let selected: Double?
    let onPick: (Double) -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(header)
                    .font(Brand.font(.subheadline, weight: .medium))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(Brand.font(.footnote, weight: .medium))
                        .foregroundStyle(Brand.muted)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("rpe.dismiss"))
            }
            Text(T("rpe.explain"))
                .font(Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(RPE.choices, id: \.self) { value in
                        Button {
                            Haptics.tick()
                            onPick(value)
                        } label: {
                            Text(RPE.number(value))
                                .font(Brand.number(.headline))
                                .foregroundStyle(Brand.ink)
                                .frame(minWidth: 52, minHeight: 54)
                                .choiceSurface(value == selected)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(RPE.label(value))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zahlenfeld mit eigenem Text, damit „62,“ beim Tippen nicht verschwindet. Übernimmt Änderungen von außen (Vorwert).
struct NumberCell: View {
    let value: Double?
    let decimals: Bool
    let placeholder: String
    var focused: FocusState<Bool>.Binding
    var font: Font = Brand.font(.body, weight: .medium)
    var height: CGFloat = 44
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
            .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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
