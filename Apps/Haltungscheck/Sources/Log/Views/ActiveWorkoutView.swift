import SwiftUI
import SwiftData
import PhotoCore

/// Laufendes Training: je Satz eine Seite mit den Scheiben von heute, dem Gewicht groß und den Wiederholungen im Daumenbereich.
/// Meist reicht ein Tipp auf „Satz eintragen“; danach gehört die ganze Seite der Pause (`RestPage`). Die übrigen Übungen
/// stehen darunter, die Satz-Tabelle öffnet das Menü.
struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(WorkoutSession.self) private var session
    @Environment(TechniqueLauncher.self) private var launcher
    @Environment(PlanStore.self) private var planStore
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
    /// Satz ohne Gewicht, für den gerade nachgefragt wird.
    @State private var withoutWeight: PendingSet?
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
    /// Der Satz ist nach oben gerollt, unter dem Fuß läuft also Inhalt durch.
    @State private var isScrolled = false
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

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
            .confirmationDialog(discardQuestion, isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(discardTitle, role: .destructive) { session.discard() }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(isReopened ? T("reopen.discard.msg") : T("workout.discard.msg"))
            }
        }
        .onChange(of: session.restEnd == nil) { _, _ in looksAhead = false }
    }

    /// Ein wieder geöffnetes Training: Verwerfen betrifft nur die Änderungen, das gespeicherte bleibt.
    private var isReopened: Bool { session.current?.reopenedID != nil }
    private var discardTitle: String { isReopened ? T("reopen.discard") : T("workout.discard") }
    private var discardQuestion: String { isReopened ? T("reopen.discard.q") : T("workout.discard.q", session.current?.title ?? "") }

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
                    if let id = ids.first { focusID = session.replace(entry: entry.id, with: id, custom: custom) }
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
            .safeAreaInset(edge: .top, spacing: 0) { bar }
            .toolbar(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) { hideKeyboard() }
                }
            }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                session.know(custom)
                session.refreshRest()
                permission = await RestAlert.permission()
            }
            .alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.msg"))
            }
            .modifier(WeightQuestion(pending: $withoutWeight) { complete($0.set, in: $0.entry) })
            .confirmationDialog(removeTitle, isPresented: isRemoving, titleVisibility: .visible) {
                if let entry = removing {
                    Button(T("workout.remove"), role: .destructive) { ListMotion.run { session.remove(entry: entry.id) } }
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
        LogMath.previousSets(liftID: liftID, before: workoutBegan, in: history)
    }

    /// Alle gespeicherten Trainings außer dem, das gerade weitergeführt wird: Es ist nicht sein eigenes „letztes Mal“.
    private var history: [Workout] {
        guard let id = session.current?.reopenedID else { return workouts }
        return workouts.filter { $0.id != id }
    }

    private var workoutBegan: Date { session.current?.startedAt ?? session.current?.start ?? .now }

    // MARK: Kopf

    /// Links verkleinern, in der Mitte „Satz 1 von 3“, rechts das Menü mit allem, was seltener gebraucht wird.
    private var bar: some View {
        PageBar(title: barTitle) {
            Button { session.isPresented = false } label: { HeadIcon("chevron.down") }
                .accessibilityLabel(T("workout.minimize"))
        } trailing: {
            menu
        }
        .background(Brand.page)
    }

    private var barTitle: String {
        if resting { return T("rest.title") }
        guard let current = session.current, let entry = focused(current) else { return "" }
        return position(entry)
    }

    /// „Satz 1 von 3“, nach dem letzten „3 von 3 Sätzen“.
    private func position(_ entry: LoggedExercise) -> String {
        guard let index = entry.sets.firstIndex(where: { !$0.done }) else {
            return T("focus.progress", entry.doneSets.count, entry.sets.count)
        }
        return T("focus.set", index + 1, entry.sets.count)
    }

    private func focused(_ current: ActiveWorkout) -> LoggedExercise? {
        current.entries.first { $0.id == focusEntryID(current) }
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
        let focus = focused(current)
        let step = focus.flatMap { currentStep($0) }
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        currentPart(current, focus: focus, step: step, room: geo.size.height)
                    }
                    .background { ScrollMark(isMoved: $isScrolled) }
                    // Der Satz füllt genau eine Seite; die übrigen Übungen beginnen darunter und werden nie vom Fuß angeschnitten.
                    .frame(minHeight: step != nil && !typeSize.isAccessibilitySize ? geo.size.height : nil, alignment: .top)
                    others(current, focus: focus?.id)
                        .padding(.horizontal, 20)
                        .padding(.top, 28)
                }
                .padding(.bottom, 24)
            }
            .coordinateSpace(name: ScrollMark.space)
            .scrollDismissesKeyboard(.interactively)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize {
                actions(current, focus: focus, step: step).thumbPanel(hasLine: isScrolled)
            } else if let focus, let step {
                // Bei sehr großer Schrift rollt alles mit bis auf den einen Knopf, den man nach jedem Satz braucht.
                doneButton(focus, step: step).thumbPanel()
            }
        }
    }

    @ViewBuilder
    private func currentPart(_ current: ActiveWorkout, focus: LoggedExercise?, step: CurrentStep?, room: CGFloat) -> some View {
        if session.restEnd != nil {
            RestStrip { looksAhead = false }
                .padding(.horizontal, 20)
        }
        if current.isPaused {
            pausedNote
        }
        if current.entries.isEmpty {
            emptyWorkout
        } else if let focus {
            if let step, let bar = step.bar {
                firstBlock(focus, step: step, bar: bar, room: room)
            } else {
                focusBlock(focus, step: step, in: current, room: room)
            }
        } else {
            allDone
        }
        if rpeOn, session.restEnd == nil, let pending = rpePending {
            rpePrompt(pending)
                .padding(.horizontal, 20)
                .padding(.top, 16)
        }
    }

    /// Unterbrochen: Die Uhr steht, ein Tipp führt weiter.
    private var pausedNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("pause.title"))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                Text(T("pause.msg"))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            Button(T("pause.end")) { session.resume() }
                .buttonStyle(SoftButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    /// Offene Übung: von Hand gewählt, sonst die erste mit einem offenen Satz.
    private func focusEntryID(_ current: ActiveWorkout) -> UUID? {
        if let focusID, current.entries.contains(where: { $0.id == focusID }) { return focusID }
        return current.entries.first(where: { entry in entry.sets.contains { !$0.done } })?.id
    }

    /// Leeres Training: die leere Stange und ein Satz, was als Nächstes kommt.
    private var emptyWorkout: some View {
        VStack(spacing: 6) {
            EmptyBar()
                .frame(height: typeSize.isAccessibilitySize ? 90 : 160)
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
        /// Hat die Person den Vorschlag angenommen?
        let applied: Bool
        let caption: String
        /// Neue Gestaltung, noch kein altes Gewicht: Gewicht der Stange in der gewählten Einheit, mit dem die Seite beginnt. Sonst `nil`.
        var bar: Double?
    }

    private func currentStep(_ entry: LoggedExercise) -> CurrentStep? {
        guard let index = entry.sets.firstIndex(where: { !$0.done }) else { return nil }
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        // Dieselbe Rechnung wie auf der Startseite.
        let today = TodayAdvice(lift: lift, target: entry.targetReps, workouts: history, pain: planStore.plan?.painCaution ?? false,
                                now: workoutBegan)
        let previous = today.previous
        let before = LogMath.previousSet(at: index, in: entry.sets, previous: previous, fallbackToLast: true)
        let set = entry.sets[index]
        var ready = FocusSetValues.filled(set, previous: before, lift: lift, target: entry.targetReps)
        let bar: Double? = firstBar(entry, lift: lift, kind: set.kind, hasOldWeight: before != nil || !previous.isEmpty)
        if let bar, ready.kg == nil { ready.kg = WeightUnit.current.kilograms(from: bar) }
        let isWork = set.kind.isWorking
        let offer = isWork ? today.offer : nil
        let applied = offer?.isApplied(to: set) ?? false
        let caption = AdviceText.line(advice: isWork ? today.advice : nil, offer: offer, measure: lift.measure, last: before,
                                      easy: rpeOn && LogMath.allSetsEasy(previous), brake: isWork ? today.brake : nil)
        return CurrentStep(lift: lift, index: index, set: set, ready: ready, before: before, offer: offer, applied: applied, caption: caption,
                           bar: bar)
    }

    private func firstBar(_ entry: LoggedExercise, lift: Lift, kind: SetKind, hasOldWeight: Bool) -> Double? {
        guard LookVariant.shown(lookRaw) == .bold,
              FirstSetMath.applies(lift, kind: kind, hasOldWeight: hasOldWeight, hasDone: !entry.doneSets.isEmpty, barKg: entry.barKg) else { return nil }
        return FirstSetMath.bar(entry.barKg, lift: lift, unit: .current)
    }

    private func showsWeight(_ entry: LoggedExercise, step: CurrentStep) -> Bool {
        switch step.lift.measure {
        case .weightReps: return true
        case .time: return false
        case .reps: return weighted.contains(entry.id) || (step.ready.kg ?? 0) > 0
        }
    }

    /// Erster Satz ohne altes Gewicht: die leere Stange, dazu die Scheiben zum Auflegen.
    private func firstBlock(_ entry: LoggedExercise, step: CurrentStep, bar: Double, room: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let plates = FirstSetView(set: step.set, kg: step.ready.kg ?? 0, bar: bar, room: room,
                                  onChange: { session.update($0, in: entry.id) },
                                  onBar: { kg in
                                      let usual: Double = LiftLoad.bar(step.lift.equipment, unit: .current)
                                      let isUsual: Bool = abs(WeightUnit.current.value(kg) - usual) < 0.02
                                      session.setBar(isUsual ? nil : kg, for: entry.id)
                                  })
        return VStack(alignment: .leading, spacing: 0) {
            heading(entry, lift: step.lift, caption: step.caption)
                .padding(.horizontal, 20)
                .padding(.top, 8)
            if isLarge {
                SetHero(set: step.set, ready: step.ready, lift: step.lift, showsWeight: true, onChange: { session.update($0, in: entry.id) })
                    .id(step.set.id)
                    .padding(.top, 8)
                repsNumber(entry, step: step)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
            }
            plates.id(entry.id)
            if !isLarge {
                repsNumber(entry, step: step, size: 52)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
            }
        }
    }

    private func focusBlock(_ entry: LoggedExercise, step: CurrentStep?, in current: ActiveWorkout, room: CGFloat) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let isLarge = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            // Größte Schrift: Name, Gewicht und Wiederholungen füllen die erste Seite; das letzte Mal beginnt ganz darunter, nie halb am Fuß.
            VStack(alignment: .leading, spacing: 0) {
                input(entry, lift: lift, step: step, room: room)
            }
            .frame(minHeight: isLarge && step != nil ? room : nil, alignment: .top)
            if isLarge, let step {
                VStack(alignment: .leading, spacing: 10) {
                    Hairline()
                    Text(step.caption)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                SetLoad(ready: step.ready, lift: step.lift, previousKg: step.before?.kg, onPlates: { platesFor = entry })
                    .id(step.set.id)
                    .frame(height: 210)
                    .padding(.top, 20)
            } else if step == nil {
                Text(T("focus.alldone.d"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                if isLarge {
                    actions(current, focus: entry, step: nil)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                }
            }
        }
    }

    /// Name, Bild und die Zahlen, die man ändert.
    @ViewBuilder
    private func input(_ entry: LoggedExercise, lift: Lift, step: CurrentStep?, room: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        heading(entry, lift: lift, caption: isLarge ? nil : step?.caption)
            .padding(.horizontal, 20)
            .padding(.top, 8)
        if let step {
            if !isLarge {
                // Was auf großen iPhones übrig bleibt, verteilt sich auf drei Stellen, statt über dem Knopf eine Lücke zu lassen.
                Spacer(minLength: 0)
                SetLoad(ready: step.ready, lift: step.lift, previousKg: step.before?.kg, onPlates: { platesFor = entry })
                    .id(step.set.id)
                    .frame(height: imageHeight(room: room, title: lift.name, caption: step.caption, hasReps: showsWeight(entry, step: step)))
                    .padding(.top, 4)
            }
            SetHero(set: step.set, ready: step.ready, lift: step.lift, showsWeight: showsWeight(entry, step: step),
                    onChange: { session.update($0, in: entry.id) })
                .id(step.set.id)
                .padding(.top, isLarge ? 8 : 0)
            adviceButton(entry, step: step)
                .padding(.top, 6)
            if !isLarge { Spacer(minLength: 0) }
            repsNumber(entry, step: step)
                .padding(.horizontal, 20)
                .padding(.top, 16)
            if !isLarge { Spacer(minLength: 0) }
        }
    }

    /// So hoch, wie auf dem iPhone Platz ist, damit „Bei 65 kg bleiben“ nie unter den Fuß rutscht.
    private func imageHeight(room: CGFloat, title: String, caption: String, hasReps: Bool) -> CGFloat {
        var texts: CGFloat = 244
        if title.count > 19 { texts += 40 }
        if caption.count > 42 { texts += 22 }
        if session.restEnd != nil { texts += 48 }
        if hasReps { texts += 107 }
        return min(max(room - texts, 150), LoadPlace.set.size.height)
    }

    /// Name der Übung, darunter das letzte Mal; bei Bedarf Supersatz und Notiz.
    private func heading(_ entry: LoggedExercise, lift: Lift, caption: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            PageTitle(lift.name.softHyphens)
            Group {
                if let caption { Text(caption) }
                if isInSuperset(entry) { Text(T("superset.chip")) }
                if !entry.note.isEmpty { Text(entry.note) }
            }
            .font(Brand.font(.body))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Direkt unter der Zahl, die er ändert: zurück auf das letzte Gewicht, der Vorschlag oder ein Zusatzgewicht.
    @ViewBuilder
    private func adviceButton(_ entry: LoggedExercise, step: CurrentStep) -> some View {
        // Bei größter Schrift volle Breite in einer Zeile.
        let style = SoftButtonStyle(isWide: typeSize.isAccessibilitySize)
        Group {
            if let offer = step.offer {
                Button(step.applied ? offer.stayTitle : offer.title) {
                    Haptics.tick()
                    if step.applied {
                        session.applyAdvice(kg: offer.stayKg, reps: offer.stayReps, to: entry.id)
                    } else {
                        session.applyAdvice(kg: offer.kg, reps: offer.reps, to: entry.id)
                    }
                }
                .buttonStyle(style)
            } else if step.lift.measure == .reps, !showsWeight(entry, step: step) {
                Button(T("focus.addweight")) { weighted.insert(entry.id) }
                    .buttonStyle(style)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }

    /// Die nächste Übung mit offenen Sätzen nach dieser.
    private func following(_ entry: LoggedExercise, in current: ActiveWorkout) -> LoggedExercise? {
        guard let index = current.entries.firstIndex(where: { $0.id == entry.id }) else { return nil }
        return current.entries.dropFirst(index + 1).first { other in other.sets.contains { !$0.done } }
    }

    /// Daumenbereich: der eine dunkle Knopf.
    @ViewBuilder
    private func actions(_ current: ActiveWorkout, focus: LoggedExercise?, step: CurrentStep?) -> some View {
        if let entry = focus, let step {
            doneButton(entry, step: step)
        } else if let entry = focus {
            VStack(spacing: 10) {
                if let after = following(entry, in: current) ?? current.entries.first(where: { other in other.sets.contains { !$0.done } }) {
                    Button(T("focus.next", LiftLibrary.lift(after.liftID, custom: custom).name)) { focusID = after.id }
                        .buttonStyle(MainButtonStyle())
                } else {
                    Button(T("workout.finish")) { finishTapped() }
                        .buttonStyle(MainButtonStyle())
                        .disabled(current.doneSetCount == 0)
                }
                Button(T("workout.addset")) { ListMotion.run { session.addSet(to: entry.id) } }
                    .buttonStyle(SoftButtonStyle())
            }
        } else if current.entries.isEmpty {
            Button(T("workout.add")) { picking = true }
                .buttonStyle(MainButtonStyle())
        } else {
            Button(T("workout.finish")) { finishTapped() }
                .buttonStyle(MainButtonStyle())
        }
    }

    @ViewBuilder
    private func repsNumber(_ entry: LoggedExercise, step: CurrentStep, size: CGFloat = 64) -> some View {
        if showsWeight(entry, step: step) {
            // Dieselbe Bedienung wie beim Gewicht darüber, nur kleiner; Tippen auf die Zahl öffnet die Tastatur.
            AmountNumber(set: step.set, ready: step.ready, lift: step.lift, size: size, cap: 96,
                         onChange: { session.update($0, in: entry.id) })
                .id(step.set.id)
                .padding(.bottom, 10)
        }
    }

    private func doneButton(_ entry: LoggedExercise, step: CurrentStep) -> some View {
        Button(doneTitle(step)) {
            if step.bar != nil, step.set.kg == nil {
                // Die Stange steht als Gewicht da: Sie gilt auch für die nächsten Sätze, wie ein selbst eingestelltes.
                var weighed = step.set
                weighed.kg = step.ready.kg
                session.update(weighed, in: entry.id)
            }
            if session.asksForWeight(step.ready, in: entry.id, lift: step.lift, previous: previousSets(entry.liftID)) {
                withoutWeight = PendingSet(set: step.ready, entry: entry.id)
            } else {
                complete(step.ready, in: entry.id)
            }
        }
            .buttonStyle(MainButtonStyle())
            .disabled((step.ready.reps ?? 0) <= 0)
    }

    private func doneTitle(_ step: CurrentStep) -> String {
        if typeSize.isAccessibilitySize { return T("set.log.short") }
        if step.bar != nil, let kg = step.ready.kg, kg > 0 { return T("first.log", WeightUnit.current.format(kg)) }
        return step.set.kind == .warmup ? T("set.log.warmup") : T("set.log")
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
                Button(T("workout.add")) { picking = true }
                    .buttonStyle(SoftButtonStyle())
                    .padding(.top, 18)
            }
            Button(discardTitle, role: .destructive) { confirmDiscard = true }
                .buttonStyle(SoftButtonStyle())
                .padding(.top, 10)
        }
    }

    /// Zeile einer anderen Übung: erledigt mit Haken, sonst Nummer, Name und „3 Sätze, 40 kg“.
    private func collapsedRow(_ entry: LoggedExercise, number: Int) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let finished = !entry.sets.isEmpty && entry.sets.allSatisfy(\.done)
        return Button {
            hideKeyboard()
            ListMotion.run { focusID = entry.id }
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

    /// „Satz 1 ist eingetragen, 8 × 70 kg“.
    private func lastDone(_ current: ActiveWorkout) -> String {
        let entry = current.entries.first { $0.id == session.lastEntryID } ?? current.entries.last { !$0.doneSets.isEmpty }
        guard let entry, let index = entry.sets.lastIndex(where: \.done) else { return "" }
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        return T("rest.done", index + 1, SetText.load(entry.sets[index], measure: lift.measure))
    }

    private func nextUp(_ current: ActiveWorkout) -> RestNext? {
        guard let spot = LogMath.nextOpen(current.entries, after: session.lastEntryID) else { return nil }
        let entry = current.entries[spot.entry]
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        let previous = previousSets(entry.liftID)
        let before = LogMath.previousSet(at: spot.set, in: entry.sets, previous: previous, fallbackToLast: true)
        let ready = FocusSetValues.filled(entry.sets[spot.set], previous: before, lift: lift, target: entry.targetReps)
        let same = entry.id == session.lastEntryID
        let load = SetText.load(ready, measure: lift.measure)
        // Der Name der Übung steht genau einmal: bei einer neuen oben, sonst unten beim Gewicht.
        guard same else { return RestNext(title: T("rest.next.lift", lift.name), detail: load) }
        return RestNext(title: T("rest.next.set", spot.set + 1, entry.sets.count), detail: lift.name + ", " + load)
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
                         ListMotion.run { rpePending = nil }
                     },
                     onDismiss: {
                         ListMotion.run { rpePending = nil }
                     })
        }
    }

    // MARK: Menü

    /// Erst das Training, dann die Übung, die gerade offen ist.
    private var menu: some View {
        Menu {
            Button { finishTapped() } label: { Label(T("workout.finish"), systemImage: "checkmark") }
            Button { editingTitle = true } label: { Label(T("workout.rename"), systemImage: "pencil") }
            Button { picking = true } label: { Label(T("workout.add"), systemImage: "plus") }
            if session.current?.isPaused == true {
                Button { session.resume() } label: { Label(T("pause.end"), systemImage: "play") }
            } else {
                Button { session.pause() } label: { Label(T("pause.start"), systemImage: "pause") }
            }
            if let current = session.current, let entry = focused(current) {
                Divider()
                liftMenu(entry, in: current)
            }
            Divider()
            Button(role: .destructive) { confirmDiscard = true } label: { Label(discardTitle, systemImage: "xmark") }
        } label: {
            HeadIcon("ellipsis")
        }
        .accessibilityLabel(T("routine.more"))
    }

    @ViewBuilder
    private func liftMenu(_ entry: LoggedExercise, in current: ActiveWorkout) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        if let after = following(entry, in: current) {
            Button { open(after) } label: {
                Label(T("focus.after", LiftLibrary.lift(after.liftID, custom: custom).name), systemImage: "arrow.right")
            }
        }
        Button { tableFor = entry } label: { Label(T("focus.table.show"), systemImage: "list.bullet") }
        warmupButton(entry, lift: lift)
        if lift.equipment == .barbell || lift.equipment == .ezBar {
            Button { platesFor = entry } label: { Label(T("plates.title"), systemImage: "circle.circle") }
        }
        Button { noteFor = entry } label: { Label(T("workout.note"), systemImage: "note.text") }
        if let technique = lift.technique {
            Button {
                session.isPresented = false
                launcher.check(technique)
            } label: { Label(T("workout.technique"), systemImage: "figure.strengthtraining.functional") }
        }
        restMenu(entry)
        orderMenu(entry, in: current)
    }

    /// Reihenfolge, Tauschen und Entfernen der Übung.
    @ViewBuilder
    private func orderMenu(_ entry: LoggedExercise, in current: ActiveWorkout) -> some View {
        Button { replacing = entry } label: { Label(T("workout.replace"), systemImage: "arrow.triangle.2.circlepath") }
        if let index = current.entries.firstIndex(where: { $0.id == entry.id }), index < current.entries.count - 1 {
            Button { session.toggleSuperset(entry: entry.id) } label: {
                Label(entry.linkedNext == true ? T("superset.unlink") : T("superset.link"), systemImage: "link")
            }
        }
        Button { session.move(entry: entry.id, by: -1) } label: { Label(T("workout.up"), systemImage: "arrow.up") }
        Button { session.move(entry: entry.id, by: 1) } label: { Label(T("workout.down"), systemImage: "arrow.down") }
        Button(role: .destructive) {
            if entry.doneSets.isEmpty { ListMotion.run { session.remove(entry: entry.id) } } else { removing = entry }
        } label: { Label(T("workout.remove"), systemImage: "trash") }
    }

    private func open(_ entry: LoggedExercise) {
        hideKeyboard()
        ListMotion.run { focusID = entry.id }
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
            ListMotion.run { focusID = id }
            return
        }
        let open = session.current?.entries.first(where: { $0.id == entry })?.sets.contains { !$0.done } ?? false
        if !open {
            ListMotion.run { focusID = nil }
        }
    }

    private func isInSuperset(_ entry: LoggedExercise) -> Bool {
        guard let entries = session.current?.entries, let index = entries.firstIndex(where: { $0.id == entry.id }) else { return false }
        return LogMath.supersetGroup(entries, at: index).count > 1
    }

    private func save(title: String, note: String, feeling: Int) {
        guard let current = session.current else { return }
        // Wieder geöffnet: Das gespeicherte Training wird ergänzt. Wurde es inzwischen gelöscht, entsteht es neu.
        let existing = current.reopenedID.flatMap { id in workouts.first { $0.id == id } }
        do {
            let saved = try session.finish(title: title, note: note, feeling: feeling, existing: existing) { workout in
                if workout.modelContext == nil { context.insert(workout) }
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
    /// Fester Bereich am unteren Rand: deckender Seitengrund. Die Haarlinie steht nur, wo Inhalt darunter durchrollt.
    func thumbPanel(hasLine: Bool = true) -> some View {
        self
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .background(Brand.page, ignoresSafeAreaEdges: .bottom)
            .overlay(alignment: .top) { Hairline().opacity(hasLine ? 1 : 0) }
    }
}

/// Merkt sich, ob eine Seite schon gerollt ist (iOS 17 hat dafür noch keine eigene Meldung).
struct ScrollMark: View {
    static let space = "setfolio.scroll"
    @Binding var isMoved: Bool

    var body: some View {
        GeometryReader { geo in
            let moved = geo.frame(in: .named(Self.space)).minY < -4
            Color.clear.onChange(of: moved, initial: true) { _, now in isMoved = now }
        }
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

/// Satz einer Übung mit Gewicht, der ohne Gewicht abgehakt werden soll.
struct PendingSet {
    let set: LoggedSet
    let entry: UUID
}

/// Fragt einmal je Übung nach, bevor ein Satz ohne Gewicht zählt (`WorkoutSession.asksForWeight`).
struct WeightQuestion: ViewModifier {
    @Binding var pending: PendingSet?
    let onLog: (PendingSet) -> Void

    func body(content: Content) -> some View {
        content.alert(T("weight.missing.title"), isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }), presenting: pending) { item in
            Button(T("weight.missing.set"), role: .cancel) {}
            Button(T("weight.missing.log")) { onLog(item) }
        } message: { _ in
            Text(T("weight.missing.msg"))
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
    @State private var withoutWeight: PendingSet?
    /// Gerade gelöschter Satz.
    @State private var undo: UndoStep<[LoggedSet]>?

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
            .modifier(WeightQuestion(pending: $withoutWeight) { item in
                session.toggleDone(item.set, in: item.entry)
                onChecked()
            })
            .modifier(UndoOffer(step: $undo, current: entry?.sets ?? []) { session.restore(sets: $0, in: entryID) })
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
            Button(T("workout.addset")) { ListMotion.run { session.addSet(to: entry.id) } }
                .buttonStyle(SoftButtonStyle())
                .padding(.top, 8)
        }
    }

    private func remove(_ set: LoggedSet) {
        let before = entry?.sets ?? []
        ListMotion.run { session.removeSet(set.id, from: entryID) }
        undo = UndoStep(text: T("undo.set"), before: before, after: entry?.sets ?? [])
    }

    private func header(_ lift: Lift) -> some View {
        HStack(spacing: 6) {
            Text(T("set.col.set")).frame(width: SetRow.numberWidth(showsRPE: showsRPE), alignment: .leading)
            Text(T("set.col.prev")).frame(maxWidth: .infinity, alignment: .leading)
            if lift.measure != .time {
                Text(WeightUnit.current.symbol).frame(width: 64)
            }
            Text(lift.amountTitle).frame(width: 56)
            if showsRPE { Text(T("rpe.short")).frame(width: 44) }
            Color.clear.frame(width: 44, height: 1)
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
                          if session.asksForWeight(ready, in: entry.id, lift: lift, previous: previous) {
                              withoutWeight = PendingSet(set: ready, entry: entry.id)
                              return
                          }
                          Haptics.tick()
                          session.toggleDone(ready, in: entry.id)
                          onChecked()
                      },
                      onDelete: { remove(set) },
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

    /// Volle Tippfläche; nur mit der RPE-Spalte ist auf dem kleinsten iPhone dafür kein Platz.
    static func numberWidth(showsRPE: Bool) -> CGFloat { showsRPE ? 34 : 44 }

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
                    .frame(width: Self.numberWidth(showsRPE: showsRPE), height: 44, alignment: .leading)
                    .contentShape(Rectangle())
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
                    .frame(width: 44, height: 44)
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
        var typed = text.trimmingCharacters(in: .whitespaces)
        // „1.050“ auf Deutsch und „1,050“ auf Englisch sind tausendfünfzig: das Zeichen, das hier kein Komma ist, vor genau drei Ziffern.
        let thousands: Character = AppLanguage.locale.decimalSeparator == "." ? "," : "."
        let parts = typed.split(separator: thousands, omittingEmptySubsequences: false)
        if parts.count == 2, parts[0].count == 1, parts[0] != "0", parts[1].prefix(while: \.isNumber).count == 3 {
            typed = parts.joined()
        }
        let clean = typed.replacingOccurrences(of: ",", with: ".")
        guard !clean.isEmpty, let number = Double(clean), number >= 0, number < 10_000 else { return nil }
        return number
    }

    static func format(_ value: Double?, decimals: Bool) -> String {
        guard let value else { return "" }
        // Ohne Tausenderzeichen: „1.050“ läse `parse` als 1,05.
        return decimals ? value.formatted(.number.grouping(.never).precision(.fractionLength(0...2)).locale(AppLanguage.locale)) : "\(Int(value))"
    }
}

/// Notiz zu einer Übung.
struct NoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var note: String
    let onSave: (String) -> Void
    /// Getipptes geht nicht durch Wischen nach unten verloren, nur über „Abbrechen“.
    @State private var isEdited = false
    @State private var confirmClose = false

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("workout.note"), text: $note, axis: .vertical)
                    .lineLimit(3...8)
            }
            .navigationTitle(T("workout.note"))
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: note) { _, _ in isEdited = true }
            .interactiveDismissDisabled(isEdited)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if isEdited { confirmClose = true } else { dismiss() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(note)
                        dismiss()
                    }
                }
            }
            .closeQuestion($confirmClose) { dismiss() }
        }
    }
}

extension View {
    /// „Änderungen verwerfen?“ vor dem Schließen einer Seite mit angefangenen Eingaben.
    func closeQuestion(_ isShown: Binding<Bool>, onDrop: @escaping () -> Void) -> some View {
        confirmationDialog(T("edit.close.q"), isPresented: isShown, titleVisibility: .visible) {
            Button(T("edit.close.drop"), role: .destructive, action: onDrop)
            Button(T("edit.close.stay"), role: .cancel) {}
        }
    }
}
