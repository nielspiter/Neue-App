import SwiftUI
import SwiftData
import PhotoCore

/// Speichern-Seite: wie schwer es war als fünf wachsende Scheiben, Titel, Notiz und die Zahlen des Trainings.
/// Keine Sichtbarkeit: Das Tagebuch ist privat.
struct FinishWorkoutSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(WorkoutSession.self) private var session
    let onSave: (String, String, Int) -> Void
    /// Schon gewähltes Gefühl (nur Bildschirmfotos); sonst ohne Vorauswahl.
    var startFeeling = 0

    @State private var title = ""
    @State private var note = ""
    @State private var feeling = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("finish.feeling"))
                        .padding(.horizontal, 20)
                    FeelingPicker(feeling: $feeling)
                        .padding(.top, 20)
                    fields
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    if let current = session.current {
                        numbers(current)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                        hints(current)
                            .padding(.horizontal, 20)
                            .padding(.top, 14)
                    }
                    if typeSize.isAccessibilitySize {
                        saveButton
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .screenBackground()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "chevron.left") }
                        .tint(Brand.ink)
                        .accessibilityLabel(T("common.back"))
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !typeSize.isAccessibilitySize { saveButton.thumbPanel() }
            }
            .onAppear {
                if title.isEmpty { title = session.current?.title ?? "" }
                if feeling == 0 { feeling = startFeeling }
            }
        }
    }

    private var saveButton: some View {
        Button(T("finish.save")) {
            let clean = title.trimmingCharacters(in: .whitespaces)
            onSave(clean.isEmpty ? (session.current?.title ?? WorkoutSession.defaultTitle()) : clean, note, feeling)
        }
        .buttonStyle(MainButtonStyle())
    }

    private var fields: some View {
        VStack(spacing: 0) {
            field(T("finish.title"), placeholder: T("finish.title"), text: $title)
            Hairline()
            field(T("workout.note"), placeholder: T("finish.optional"), text: $note)
        }
    }

    private func field(_ name: String, placeholder: String, text: Binding<String>) -> some View {
        // Oben bündig: Ein mehrzeiliges Feld meldet keine Grundlinie, sonst steht „freiwillig“ tiefer als „Notiz“.
        AdaptiveStack(spacing: 12, vertical: .top) {
            Text(name)
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            ZStack(alignment: typeSize.isAccessibilitySize ? .topLeading : .topTrailing) {
                if text.wrappedValue.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(Brand.muted)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                TextField(name, text: text, prompt: Text(verbatim: ""), axis: .vertical)
                    .lineLimit(1...5)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                    .foregroundStyle(Brand.ink)
                    .tint(Brand.ink)
            }
        }
        .font(Brand.font(.body))
        .padding(.vertical, 12)
        .frame(minHeight: 56)
    }

    private func numbers(_ current: ActiveWorkout) -> some View {
        let minutes = max(Int(current.endForSaving().timeIntervalSince(current.start) / 60), 1)
        let unit = WeightUnit.current
        let sets = current.doneSetCount
        return AdaptiveStack(spacing: 16, vertical: .top) {
            fact("\(minutes)", minutes == 1 ? T("finish.minutes.one") : T("finish.minutes"))
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            fact("\(sets)", sets == 1 ? T("finish.sets.one") : T("workout.sets"))
            if current.volume > 0 {
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                fact(unit.moved(current.volume).whole, T("finish.moved", unit.symbol))
            }
        }
    }

    private func fact(_ value: String, _ name: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NumberUnit(value: value, size: 36, cap: 72)
            Text(name)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func hints(_ current: ActiveWorkout) -> some View {
        let open = current.entries.reduce(0) { $0 + $1.sets.filter { !$0.done }.count }
        VStack(alignment: .leading, spacing: 8) {
            if let last = current.forgottenEnd() {
                Text(T("finish.forgotten", last.text(date: .omitted, time: .shortened)))
            }
            if open > 0 {
                Text(open == 1 ? T("finish.open.one") : T("finish.open", open))
            }
        }
        .font(Brand.font(.subheadline))
        .foregroundStyle(Brand.muted)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Wie schwer war es?“ als fünf wachsende Scheiben auf einer Stange, links sehr leicht, rechts sehr schwer. Alle sitzen mittig
/// auf der Stange; die gewählte ist voll, die übrigen sind Umriss. Nicht orange, denn das heißt überall „mehr als letztes Mal“.
/// Das Wort der Wahl steht genau unter ihrer Scheibe und wandert mit, darunter leise die beiden Enden der Skala.
struct FeelingPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var feeling: Int

    private static let heights: [CGFloat] = [62, 80, 98, 118, 138]
    private static let tallest: CGFloat = 138

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                ForEach(Feeling.scale, id: \.self) { value in
                    button(value) {
                        Text(Feeling.label(value))
                            .font(Brand.font(.body, weight: feeling == value ? .medium : .regular))
                            .foregroundStyle(Brand.ink)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
                            .choiceSurface(feeling == value)
                    }
                }
            }
            .padding(.horizontal, 20)
        } else {
            VStack(spacing: 10) {
                HStack(spacing: 0) {
                    ForEach(Array(Feeling.scale.enumerated()), id: \.element) { index, value in
                        button(value) { disc(value, height: Self.heights[index]) }
                    }
                }
                .frame(maxWidth: Self.widest)
                .padding(.horizontal, Self.inset)
                .frame(maxWidth: .infinity)
                .background { Rectangle().fill(Brand.oldArc).frame(height: 9) }
                chosenWord
                ends
            }
        }
    }

    private static let widest: CGFloat = 400
    /// Rand neben den Scheiben; das Wort darf in ihn hineinragen, damit es auch ganz außen unter seiner Scheibe steht.
    private static let inset: CGFloat = 16

    /// Mitte der gewählten Scheibe als Anteil der Skala (0 links, 1 rechts); ohne Wahl `nil`.
    static func share(_ feeling: Int) -> Double? {
        guard let index = Feeling.scale.firstIndex(of: feeling) else { return nil }
        return (Double(index) + 0.5) / Double(Feeling.scale.count)
    }

    /// Ein Ende der Skala schweigt, solange dasselbe Wort schon unter seiner Scheibe steht.
    static func showsEnd(_ value: Int, feeling: Int) -> Bool { value != feeling }

    /// Der Platz bleibt auch ohne Wahl frei, damit beim Antippen nichts springt.
    private var chosenWord: some View {
        CenteredAt(share: Self.share(feeling) ?? 0.5, overhang: Self.inset - 4) {
            Text(Self.share(feeling) == nil ? " " : Feeling.label(feeling))
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .fixedSize()
        }
        .frame(maxWidth: Self.widest)
        .padding(.horizontal, Self.inset)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: feeling)
        .accessibilityHidden(true)
    }

    private var ends: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            end(5)
            Spacer(minLength: 8)
            end(1)
        }
        .frame(maxWidth: Self.widest)
        .padding(.horizontal, 20)
        .accessibilityHidden(true)
    }

    private func end(_ value: Int) -> some View {
        Text(Feeling.label(value))
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .lineLimit(1)
            .opacity(Self.showsEnd(value, feeling: feeling) ? 1 : 0)
    }

    private func disc(_ value: Int, height: CGFloat) -> some View {
        let isOn = feeling == value
        return RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(isOn ? Brand.ink : Brand.page)
            .strokeBorder(isOn ? Brand.ink : Brand.steel, lineWidth: 2)
            .frame(width: 44, height: height)
            .frame(height: Self.tallest)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
    }

    private func button<Content: View>(_ value: Int, @ViewBuilder label: () -> Content) -> some View {
        Button {
            feeling = feeling == value ? 0 : value
            Haptics.tick()
        } label: {
            label()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Feeling.label(value))
        .accessibilityAddTraits(feeling == value ? .isSelected : [])
    }
}

/// Nach dem Speichern. Bei einem Bestgewicht steht groß und orange, was heute dazugekommen ist, darunter die große Stange und der
/// Weg dorthin („60 → 65 → 70 kg“). Ohne Steigerung steht groß, was heute bewegt wurde.
struct WorkoutSummaryView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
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
        Group {
            if let workout = workouts.first(where: { $0.id == workoutID }) {
                pages(facts(workout))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .screenBackground()
        .alert(T("limit.routines.title"), isPresented: $limitAlert) {
            Button(T("limit.show")) {
                onClose()
                // Erst wenn dieses Blatt zu ist, sonst lässt iOS die Bezahlseite nicht zu.
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    core.isPaywallPresented = true
                }
            }
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("limit.routines.msg", FreeLimits.routines))
        }
        .onAppear { Haptics.success() }
    }

    private var doneButton: some View {
        Button(T("common.done"), action: onClose).buttonStyle(MainButtonStyle())
    }

    /// Übung für das große Bild: die mit der größten Steigerung, sonst die schwerste.
    static func highlight(_ lifted: [LiftLoad.Lifted]) -> LiftLoad.Lifted? {
        func gain(_ item: LiftLoad.Lifted) -> Double {
            guard let kg = item.kg, let before = item.before, before > 0 else { return 0 }
            return (kg - before) / before
        }
        if let best = lifted.filter(\.isMore).max(by: { gain($0) < gain($1) }) { return best }
        return lifted.filter { $0.kg != nil }.max { ($0.kg ?? 0) < ($1.kg ?? 0) }
    }

    /// Weg zum heutigen Gewicht: die letzten beiden Bestwerte davor und heute, immer steigend.
    static func climb(_ earlier: [Double], today: Double) -> [Double] {
        var bests: [Double] = []
        for kg in earlier where kg > (bests.last ?? 0) + 0.01 && kg < today - 0.01 { bests.append(kg) }
        return Array(bests.suffix(2)) + [today]
    }

    /// Alles, was die Seite zeigt, einmal gerechnet.
    fileprivate struct Facts {
        let workout: Workout
        let number: Int
        let top: LiftLoad.Lifted?
        /// Heute lag bei `top` mehr auf der Stange als je zuvor.
        let gained: Bool
        let climb: [Double]
        let rows: [LiftLoad.Lifted]
        let records: [(liftID: String, kind: String)]
    }

    private func facts(_ workout: Workout) -> Facts {
        let number = workouts.filter { $0.start <= workout.start }.count
        let lifted = LiftLoad.byWorkout(workouts)[workout.id] ?? []
        let records = LogMath.newRecords(in: workout, all: workouts, custom: custom).filter { $0.kind != "heaviest" }
        let main = Self.highlight(lifted)
        guard let top = main, top.isMore, let kg = top.kg else {
            return Facts(workout: workout, number: number, top: main, gained: false, climb: [], rows: lifted, records: records)
        }
        let earlier = LogMath.bestPerWorkout(liftID: top.liftID, in: workouts.filter { $0.start < workout.start }).map(\.kg)
        // Der Rekord steht für sich: darunter höchstens zwei weitere Steigerungen, der Rest steht im Verlauf.
        let more = Array(lifted.filter { $0.isMore && $0.liftID != top.liftID }.prefix(2))
        return Facts(workout: workout, number: number, top: top, gained: true, climb: Self.climb(earlier, today: kg),
                     rows: more, records: Array(records.prefix(2 - more.count)))
    }

    /// Alles auf einer Seite: Passt es nicht, wird erst die Stange kleiner; reicht auch das nicht, rollt die Seite samt Knopf.
    @ViewBuilder
    private func pages(_ facts: Facts) -> some View {
        if typeSize.isAccessibilitySize {
            ScrollView { page(facts, bar: 60) }
        } else {
            ViewThatFits(in: .vertical) {
                page(facts, bar: 210)
                page(facts, bar: 170)
                page(facts, bar: 130)
                ScrollView { page(facts, bar: 170) }
            }
        }
    }

    private func page(_ facts: Facts, bar: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text(T("summary.number", facts.number))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.top, 32)
            if let top = facts.top, facts.gained {
                gain(top, climb: facts.climb, bar: bar)
            } else {
                moved(facts.workout, top: facts.top, bar: bar)
            }
            VStack(alignment: .leading, spacing: 0) {
                otherRecords(facts.records)
                WorkoutLifts(workout: facts.workout, lifted: facts.rows, custom: custom)
                if facts.workout.routineID == nil, !LogMath.routineItems(from: facts.workout.entries).isEmpty {
                    keepAsRoutine(facts.workout)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            Spacer(minLength: 20)
            doneButton
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

extension WorkoutSummaryView {
    /// Mehr als je zuvor: das Plus groß in Orange, ein Satz, die Stange und der Weg bis heute.
    fileprivate func gain(_ item: LiftLoad.Lifted, climb: [Double], bar: CGFloat) -> some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let unit = WeightUnit.current
        return VStack(spacing: 0) {
            VStack(spacing: 4) {
                NumberUnit(value: LoadText.plus(from: item.before ?? 0, to: item.kg ?? 0), unit: unit.symbol, size: 120,
                           color: Brand.accent)
                Text(T("summary.never", lift.name))
                    .font(Brand.heading(.title2))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .accessibilityElement(children: .combine)
            ArrivingBar(kg: item.kg, previous: item.before, equipment: lift.equipment,
                        style: typeSize.isAccessibilitySize ? .tile : .large)
                .frame(height: bar)
                .padding(.top, 8)
            climbLine(climb)
                .padding(.horizontal, 20)
                .padding(.top, 10)
        }
    }

    /// „60 → 65 → 70 kg“, heute in Tinte, die Male davor leiser.
    private func climbLine(_ steps: [Double]) -> some View {
        let unit = WeightUnit.current
        return HStack(spacing: 10) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, kg in
                let isToday = index == steps.count - 1
                if index > 0 {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Brand.steel)
                        .accessibilityHidden(true)
                }
                Text(isToday ? unit.format(kg) : unit.number(kg))
                    .font(Brand.big(28))
                    .foregroundStyle(isToday ? Brand.ink : Brand.muted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
    }

    /// Ohne Steigerung: was heute insgesamt bewegt wurde, dazu die schwerste Stange ohne Orange.
    fileprivate func moved(_ workout: Workout, top: LiftLoad.Lifted?, bar: CGFloat) -> some View {
        let unit = WeightUnit.current
        return VStack(spacing: 0) {
            VStack(spacing: 4) {
                if workout.volume > 0 {
                    NumberUnit(value: unit.moved(workout.volume).whole, unit: unit.symbol, size: 96)
                    Text(T("summary.moved"))
                        .font(Brand.heading(.title2))
                        .foregroundStyle(Brand.ink)
                } else {
                    NumberUnit(value: "\(max(Int(workout.duration / 60), 1))", unit: T("set.col.min"), size: 96)
                    Text(T("summary.trained"))
                        .font(Brand.heading(.title2))
                        .foregroundStyle(Brand.ink)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
            if let top {
                ArrivingBar(kg: top.kg, equipment: LiftLibrary.lift(top.liftID, custom: custom).equipment,
                            style: typeSize.isAccessibilitySize ? .tile : .large)
                    .frame(height: bar)
                    .padding(.top, 12)
            }
        }
    }

    /// Weitere Rekorde ohne mehr Gewicht (Wiederholungen, Zeit, geschätztes Maximum) als ruhige Zeilen.
    @ViewBuilder
    fileprivate func otherRecords(_ records: [(liftID: String, kind: String)]) -> some View {
        ForEach(Array(records.enumerated()), id: \.offset) { _, record in
            Text(LiftLibrary.lift(record.liftID, custom: custom).name + ": " + T("record.kind.\(record.kind)"))
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 12)
        }
    }

    /// Freies Training als Vorlage behalten.
    fileprivate func keepAsRoutine(_ workout: Workout) -> some View {
        Button(savedAsRoutine ? T("summary.routine.saved") : T("summary.routine.save")) { saveAsRoutine(workout) }
            .buttonStyle(QuietButtonStyle())
            .disabled(savedAsRoutine)
            .padding(.top, 8)
    }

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
                Text(T("rest.notify.on")).foregroundStyle(Brand.muted)
            case .denied:
                Text(T("rest.denied")).foregroundStyle(Brand.muted)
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
