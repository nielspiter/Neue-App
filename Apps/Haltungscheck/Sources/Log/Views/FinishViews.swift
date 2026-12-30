import SwiftUI
import SwiftData
import PhotoCore

/// Speichern-Seite: wie schwer es war als fünf Felder, Titel, Notiz und die Zahlen des Trainings.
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
        VStack(spacing: 0) {
            PageBar {
                Button { dismiss() } label: { HeadIcon("chevron.left") }
                    .accessibilityLabel(T("common.back"))
            } trailing: {
                EmptyView()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let current = session.current {
                        numbers(current)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                            .padding(.bottom, current.idle == nil ? 32 : 14)
                        // Gleich unter den Minuten, um die es geht; weiter unten läge der Knopf unter der Kante.
                        if let idle = current.idle {
                            idleHint(current, idle: idle)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 28)
                        }
                    }
                    PageTitle(T("finish.feeling"))
                        .padding(.horizontal, 20)
                    FeelingPicker(feeling: $feeling)
                        .padding(.top, 20)
                    fields
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                    if let current = session.current {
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
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !typeSize.isAccessibilitySize { saveButton.thumbPanel() }
            }
        }
        .screenBackground()
        .onChange(of: session.current?.title, initial: true) { _, name in
            if title.isEmpty { title = name ?? "" }
        }
        .onAppear {
            // Bei einem wieder geöffneten Training stehen Notiz und Gefühl von vorher schon da.
            if note.isEmpty { note = session.current?.note ?? "" }
            if feeling == 0 { feeling = session.current?.feeling ?? 0 }
            if feeling == 0 { feeling = startFeeling }
        }
        // Zurück zum Training, ein Neustart oder ein gescheitertes Speichern darf die Eingaben nicht löschen.
        .onChange(of: note) { _, new in session.keepFinishing(note: new, feeling: feeling) }
        .onChange(of: feeling) { _, new in session.keepFinishing(note: note, feeling: new) }
        .onDisappear { session.keepTitle(title) }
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
            if let current = session.current {
                duration(current)
                Hairline()
            }
            field(T("workout.note"), placeholder: T("finish.optional"), text: $note)
        }
    }

    /// Dauer mit − und +. Darunter steht nur dann etwas, wenn das Beenden vermutlich vergessen wurde.
    private func duration(_ current: ActiveWorkout) -> some View {
        let minutes = current.minutesForSaving()
        let choice = Binding<Int>(get: { minutes }, set: { new in
            // Auf volle fünf Minuten springen: 52 → 55 oder 50.
            let next = StepMath.advance(Double(minutes), steps: new > minutes ? 1 : -1, step: 5, snap: true)
            session.setMinutes(Int(next))
            Haptics.tick()
        })
        return VStack(alignment: .leading, spacing: 10) {
            Stepper(value: choice, in: 1...WorkoutSession.longest, step: 1) {
                AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                    Text(T("detail.duration")).foregroundStyle(Brand.muted)
                    Spacer(minLength: 8)
                    Text(LogMath.duration(TimeInterval(minutes * 60)))
                        .foregroundStyle(Brand.ink)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
            durationHint(current)
        }
        .font(Brand.font(.body))
        .padding(.vertical, 12)
        .frame(minHeight: 56)
    }

    @ViewBuilder
    private func durationHint(_ current: ActiveWorkout) -> some View {
        if current.chosenMinutes == nil, current.startedAt == nil, let last = current.forgottenEnd() {
            hintText(T("finish.forgotten", last.text(date: .omitted, time: .shortened)))
        }
    }

    /// Mittendrin lag eine lange Lücke. Abgezogen wird sie nie von selbst.
    private func idleHint(_ current: ActiveWorkout, idle: TimeInterval) -> some View {
        let skipped = current.skipsIdle == true
        let long = LogMath.duration(idle)
        return VStack(alignment: .leading, spacing: 8) {
            hintText(skipped ? T("finish.idle.skipped", long) : T("finish.idle", long))
            Button(skipped ? T("finish.idle.keep") : T("finish.idle.skip")) {
                session.countIdle(skipped)
                Haptics.tick()
            }
            .buttonStyle(SoftButtonStyle())
        }
    }

    private func hintText(_ text: String) -> some View {
        Text(text)
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
        let minutes = current.minutesForSaving()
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
            if open > 0 {
                Text(open == 1 ? T("finish.open.one") : T("finish.open", open))
            }
        }
        .font(Brand.font(.subheadline))
        .foregroundStyle(Brand.muted)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Wie schwer war es?“ als fünf gleich große Felder: Je schwerer, desto mehr liegt auf der Stange, darunter das Wort. Bei großer
/// Schrift stehen sie untereinander, damit kein Wort zerbricht.
struct FeelingPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var feeling: Int

    var body: some View {
        Group {
            if typeSize >= .xxLarge {
                VStack(spacing: 10) {
                    ForEach(Feeling.scale, id: \.self) { value in
                        button(value) {
                            HStack(spacing: 12) {
                                word(value, style: .body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                load(value)
                            }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
                                .choiceSurface(feeling == value, radius: 29)
                        }
                    }
                }
            } else {
                HStack(spacing: 6) {
                    ForEach(Feeling.scale, id: \.self) { value in
                        button(value) {
                            VStack(spacing: 8) {
                                load(value)
                                word(value, style: .subheadline)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.7)
                                    .frame(height: 38)
                            }
                                .padding(.horizontal, 4)
                                .frame(maxWidth: .infinity)
                                .frame(height: 142)
                                .choiceSurface(feeling == value, radius: 18)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    /// Nur ein Sinnbild ohne Zahlen, kein Gewicht aus dem Training.
    private func load(_ value: Int) -> some View {
        let kg: [Int: Double] = [5: 30, 4: 60, 3: 70, 2: 110, 1: 150]
        return LiftImage(lift: LiftLibrary.lift("squat"), kg: kg[value], place: .feeling)
            .frame(width: LoadPlace.feeling.size.width, height: LoadPlace.feeling.size.height)
            .accessibilityHidden(true)
    }

    private func word(_ value: Int, style: Font.TextStyle) -> some View {
        Text(Feeling.label(value))
            .font(Brand.font(style, weight: feeling == value ? .medium : .regular))
            .foregroundStyle(Brand.ink)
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

/// Nach dem Speichern. Bei einem Bestgewicht die gehobene Hantel, groß und orange, was heute dazugekommen ist, und die Stufen
/// dorthin. Ohne Steigerung steht groß, was heute bewegt wurde.
struct WorkoutSummaryView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WorkoutSession.self) private var session
    @State private var savedAsRoutine = false
    @State private var limitAlert = false
    @State private var saveFailed = false
    let workoutID: UUID
    let onClose: () -> Void
    /// Das Training wurde wieder geöffnet: Seite schließen, dann das Training zeigen.
    var onResume: () -> Void = {}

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
        .saveFailedAlert($saveFailed)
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

    /// Eine Stufe auf dem Weg zum heutigen Gewicht.
    struct Step: Equatable {
        /// Tag, an dem dieses Gewicht zum ersten Mal geschafft war.
        let date: Date
        let kg: Double
        /// Bestwert davor.
        let before: Double?
    }

    /// Die letzten drei Bestwerte bis heute, immer steigend, jeder mit dem Tag, an dem er zuerst fiel.
    static func climb(_ points: [(date: Date, kg: Double)]) -> [Step] {
        var steps: [Step] = []
        for point in points where point.kg > (steps.last?.kg ?? 0) + 0.01 {
            steps.append(Step(date: point.date, kg: point.kg, before: steps.last?.kg))
        }
        return Array(steps.suffix(3))
    }

    /// Bewegtes Gewicht und das vom letzten Mal mit derselben Routine, in Zahlen. `showsMoved`: die heutige Zahl steht nicht
    /// schon groß auf der Seite. Ohne Gewicht oder ohne früheres Training dieser Routine fällt der jeweilige Teil weg.
    static func volumeLine(_ workout: Workout, all workouts: [Workout], showsMoved: Bool, unit: WeightUnit = .current) -> String? {
        guard workout.volume > 0 else { return nil }
        var parts: [String] = []
        if showsMoved {
            parts.append(T("finish.moved", unit.movedText(unit.moved(workout.volume))))
        }
        if let routine = workout.routineID {
            let earlier = workouts.filter { $0.routineID == routine && $0.start < workout.start }
            if let last = earlier.max(by: { $0.start < $1.start }), last.volume > 0 {
                parts.append(T("focus.last") + ": " + unit.movedText(unit.moved(last.volume)))
            }
        }
        return parts.isEmpty ? nil : parts.joined(separator: ". ")
    }

    /// Neuer und alter Wert eines Rekords ohne mehr Gewicht (Wiederholungen, Zeit, geschätztes Maximum).
    static func recordValues(liftID: String, kind: String, in workout: Workout, all workouts: [Workout],
                             unit: WeightUnit = .current) -> (now: String, before: String)? {
        let earlier = workouts.filter { $0.start < workout.start && $0.id != workout.id }.flatMap(\.entries)
        let before = LogMath.Best(LogMath.doneSets(of: liftID, in: earlier))
        let now = LogMath.Best(LogMath.doneSets(of: liftID, in: workout.entries))
        guard !before.isEmpty else { return nil }
        let values: (now: String, before: String)
        switch kind {
        case "reps": values = (now: T("set.text.reps", now.reps), before: T("set.text.reps", before.reps))
        case "time": values = (now: SetText.time(now.reps), before: SetText.time(before.reps))
        case "orm": values = (now: unit.formatWhole(now.orm), before: unit.formatWhole(before.orm))
        default: return nil
        }
        // Gerundet gleich sähe wie ein Fehler aus; dann steht nur die Art des Rekords da.
        return values.now == values.before ? nil : values
    }

    /// Als Routine behalten geht nur bei einem freien Training, zu dem es noch keine Routine mit denselben Übungen gibt.
    static func canKeep(_ workout: Workout, routines: [Routine]) -> Bool {
        let lifts = LogMath.routineItems(from: workout.entries).map(\.liftID)
        guard workout.routineID == nil, !lifts.isEmpty else { return false }
        return !routines.contains { $0.items.map(\.liftID) == lifts }
    }

    /// „So schwer war deine Kniebeuge noch nie“. Ob „dein“ oder „deine“, steht nur für die gängigen deutschen Namen fest,
    /// alle anderen bekommen den Satz ohne Fürwort.
    static func neverTitle(_ lift: Lift, language: String = AppLanguage.effective) -> String {
        if language == "en", !lift.isCustom { return T("summary.never.his", lift.name) }
        guard language == "de" else { return T("summary.never", lift.name) }
        if feminine.contains(lift.id) { return T("summary.never.her", lift.name) }
        if masculine.contains(lift.id) { return T("summary.never.his", lift.name) }
        return T("summary.never", lift.name)
    }

    private static let feminine: Set<String> = [
        "squat", "front_squat", "goblet_squat", "hack_squat", "bulgarian_split_squat", "leg_press", "machine_chest_press",
        "machine_shoulder_press"
    ]
    private static let masculine: Set<String> = [
        "bench_press", "incline_bench_press", "decline_bench_press", "db_bench_press", "incline_db_press", "close_grip_bench", "deadlift",
        "romanian_deadlift", "db_romanian_deadlift", "trap_bar_deadlift", "kb_deadlift", "barbell_row", "db_row", "t_bar_row",
        "seated_cable_row", "chest_supported_row", "lat_pulldown", "pull_up", "chin_up", "overhead_press", "db_shoulder_press",
        "lateral_raise", "front_raise", "shrug", "barbell_curl", "db_curl", "hammer_curl", "preacher_curl", "ez_bar_curl", "cable_curl",
        "triceps_pushdown", "leg_extension", "leg_curl", "lunge", "reverse_lunge", "hip_thrust", "standing_calf_raise", "seated_calf_raise"
    ]

    /// Alles, was die Seite zeigt, einmal gerechnet.
    fileprivate struct Facts {
        let workout: Workout
        let number: Int
        let top: LiftLoad.Lifted?
        /// Heute lag bei `top` mehr auf der Stange als je zuvor.
        let gained: Bool
        let climb: [Step]
        let rows: [LiftLoad.Lifted]
        let records: [(liftID: String, kind: String)]
    }

    private func facts(_ workout: Workout) -> Facts {
        let number = workouts.filter { $0.start <= workout.start }.count
        let lifted = LiftLoad.byWorkout(workouts)
        let today = lifted[workout.id] ?? []
        let records = LogMath.newRecords(in: workout, all: workouts, custom: custom).filter { $0.kind != "heaviest" }
        let main = Self.highlight(today)
        guard let top = main, top.isMore else {
            return Facts(workout: workout, number: number, top: main, gained: false, climb: [], rows: today, records: records)
        }
        let points = workouts.sorted { $0.start < $1.start }.filter { $0.start <= workout.start }.compactMap { item -> (date: Date, kg: Double)? in
            guard let kg = lifted[item.id]?.first(where: { $0.liftID == top.liftID })?.kg else { return nil }
            return (date: item.start, kg: kg)
        }
        // Der Rekord steht für sich: darunter höchstens zwei weitere Steigerungen, der Rest steht im Verlauf.
        let more = Array(today.filter { $0.isMore && $0.liftID != top.liftID }.prefix(2))
        return Facts(workout: workout, number: number, top: top, gained: true, climb: Self.climb(points),
                     rows: more, records: Array(records.prefix(2 - more.count)))
    }

    /// Alles auf einer Seite: Passt es nicht, wird erst das Bild kleiner; reicht auch das nicht, rollt der Inhalt über dem Knopf.
    /// Größte Schrift: Nur der Hauptknopf bleibt stehen, alles andere rollt.
    @ViewBuilder
    private func pages(_ facts: Facts) -> some View {
        if typeSize.isAccessibilitySize {
            ScrollView {
                VStack(spacing: 24) {
                    content(facts, image: 130)
                    footNotes(facts)
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 20)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { doneButton.thumbPanel() }
        } else {
            ViewThatFits(in: .vertical) {
                page(facts, image: 250)
                page(facts, image: 220)
                page(facts, image: 176)
                page(facts, image: 130)
                ScrollView { content(facts, image: 176).padding(.bottom, 20) }
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        foot(facts)
                            .padding(.top, 14)
                            .background(Brand.page, ignoresSafeAreaEdges: .bottom)
                            .overlay(alignment: .top) { Hairline() }
                    }
            }
        }
    }

    private func page(_ facts: Facts, image: CGFloat) -> some View {
        VStack(spacing: 0) {
            content(facts, image: image)
            Spacer(minLength: 16)
            foot(facts)
        }
    }

    private func foot(_ facts: Facts) -> some View {
        VStack(spacing: 12) {
            doneButton
            footNotes(facts)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    /// Unter dem Hauptknopf: wieder öffnen und die Zahlen zum Training.
    private func footNotes(_ facts: Facts) -> some View {
        VStack(spacing: 12) {
            if session.current == nil, WorkoutSession.canReopen(facts.workout) {
                Button(T("reopen.cta")) {
                    if session.reopen(facts.workout, present: false) { onResume() }
                }
                .buttonStyle(SoftButtonStyle())
            }
            VStack(spacing: 2) {
                if let line = Self.volumeLine(facts.workout, all: workouts, showsMoved: facts.gained) {
                    Text(line)
                }
                Text(T("summary.number", facts.number))
            }
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func content(_ facts: Facts, image: CGFloat) -> some View {
        VStack(spacing: 0) {
            if let top = facts.top, facts.gained {
                gain(top, climb: facts.climb, image: image)
            } else {
                moved(facts.workout, top: facts.top, image: image)
            }
            VStack(alignment: .leading, spacing: 0) {
                otherRecords(facts.records, in: facts.workout)
                WorkoutLifts(workout: facts.workout, lifted: facts.rows, custom: custom)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            // Der Knopf bleibt nach dem Tippen stehen und sagt, dass es geklappt hat.
            if savedAsRoutine || Self.canKeep(facts.workout, routines: routines) {
                keepAsRoutine(facts.workout)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
    }
}

extension WorkoutSummaryView {
    /// Mehr als je zuvor: das gehobene Hantelende mit der orangen Scheibe, das Plus groß in Orange, ein Satz und die Stufen bis heute.
    /// Was das je Seite heißt, zeigt die Scheibe; vorgelesen wird es weiter.
    fileprivate func gain(_ item: LiftLoad.Lifted, climb: [Step], image: CGFloat) -> some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let unit = WeightUnit.current
        let side = SideLoad.moreText(kg: item.kg, previous: item.before, equipment: lift.equipment)
        return VStack(spacing: 0) {
            RisingImage(lift: lift, kg: item.kg, previous: item.before)
                .frame(height: image)
            VStack(spacing: 8) {
                NumberUnit(value: LoadText.plus(from: item.before ?? 0, to: item.kg ?? 0), unit: unit.symbol, size: 104,
                           color: Brand.accent)
                    // Die Schrift lässt über und unter den Ziffern viel Luft.
                    .padding(.vertical, typeSize.isAccessibilitySize ? 0 : -11)
                PageTitle(Self.neverTitle(lift).softHyphens)
            }
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)
            .accessibilityValue(side ?? "")
            if climb.count > 1 {
                ClimbRow(steps: climb, lift: lift)
                    .padding(.horizontal, 20)
                    .padding(.top, 22)
            }
        }
    }

    /// Ohne Steigerung: was heute insgesamt bewegt wurde, dazu die schwerste Übung ohne Orange.
    fileprivate func moved(_ workout: Workout, top: LiftLoad.Lifted?, image: CGFloat) -> some View {
        let unit = WeightUnit.current
        return VStack(spacing: 0) {
            if let top {
                RisingImage(lift: LiftLibrary.lift(top.liftID, custom: custom), kg: top.kg, previous: top.kg)
                    .frame(height: image)
            }
            VStack(spacing: 4) {
                if workout.volume > 0 {
                    NumberUnit(value: unit.moved(workout.volume).whole, unit: unit.symbol, size: 96)
                    PageTitle(T("summary.moved"))
                } else {
                    NumberUnit(value: "\(max(Int(workout.duration / 60), 1))", unit: T("set.col.min"), size: 96)
                    PageTitle(T("summary.trained"))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    /// Weitere Rekorde ohne mehr Gewicht (Wiederholungen, Zeit, geschätztes Maximum) als ruhige Zeilen, darunter neu und alt.
    @ViewBuilder
    fileprivate func otherRecords(_ records: [(liftID: String, kind: String)], in workout: Workout) -> some View {
        ForEach(Array(records.enumerated()), id: \.offset) { _, record in
            let values = Self.recordValues(liftID: record.liftID, kind: record.kind, in: workout, all: workouts)
            VStack(alignment: .leading, spacing: 2) {
                Text(LiftLibrary.lift(record.liftID, custom: custom).name + ": " + T("record.kind.\(record.kind)"))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                if let values {
                    Text(T("summary.record.values", values.now, values.before))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .padding(.bottom, 12)
        }
    }

    /// Freies Training als Vorlage behalten.
    fileprivate func keepAsRoutine(_ workout: Workout) -> some View {
        Button(savedAsRoutine ? T("summary.routine.saved") : T("summary.routine.save")) { saveAsRoutine(workout) }
            .buttonStyle(SoftButtonStyle())
            .disabled(savedAsRoutine)
            .padding(.top, 14)
    }

    fileprivate func saveAsRoutine(_ workout: Workout) {
        guard core.purchases.hasAccess || routines.count < FreeLimits.routines else {
            limitAlert = true
            return
        }
        context.insert(Routine(name: workout.title, items: LogMath.routineItems(from: workout.entries)))
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        Haptics.tap()
        savedAsRoutine = true
    }
}

/// Bis zu drei Stufen nebeneinander: die Hantel, wie sie damals beladen war, das Gewicht und der Tag, an dem es zuerst geschafft war.
/// Von Stufe zu Stufe wächst eine Scheibe dazu, orange ist nur die von heute. Ohne Langhantel stehen die Zahlen allein, bündig mit beiden Rändern.
struct ClimbRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let steps: [WorkoutSummaryView.Step]
    let lift: Lift

    @State private var arrived = false

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    tile(step, index: index, alignment: .center)
                }
            }
        } else {
            HStack(alignment: .top, spacing: 8) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    let side = showsPlates ? HorizontalAlignment.center : Self.side(index, of: steps.count)
                    let isShown = arrived || reduceMotion
                    tile(step, index: index, alignment: side)
                        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: side, vertical: .top))
                        .opacity(isShown ? 1 : 0)
                        .offset(y: isShown ? 0 : 10)
                        .animation(reduceMotion ? nil : Animation.easeOut(duration: 0.35).delay(0.45 + 0.08 * Double(index)), value: arrived)
                }
            }
            .onAppear { arrived = true }
        }
    }

    private var showsPlates: Bool { lift.equipment == .barbell || lift.equipment == .ezBar }

    /// Die erste Stufe steht links, die letzte rechts, eine dazwischen mittig.
    static func side(_ index: Int, of count: Int) -> HorizontalAlignment {
        if index == 0 { return .leading }
        return index == count - 1 ? .trailing : .center
    }

    private func tile(_ step: WorkoutSummaryView.Step, index: Int, alignment: HorizontalAlignment) -> some View {
        let isLast = index == steps.count - 1
        return VStack(alignment: alignment, spacing: 2) {
            if showsPlates {
                LiftImage(lift: lift, kg: step.kg, previous: isLast ? step.before : nil, place: .step)
                    .frame(width: 96, height: 62)
                    // Die Zeichnung lässt links Platz für den Stangenstumpf; so stehen die Scheiben mittig über ihrer Zahl.
                    .offset(x: -9)
                    .padding(.bottom, 4)
            }
            NumberUnit(value: WeightUnit.current.number(step.kg), unit: WeightUnit.current.symbol, size: 28, cap: 56,
                       color: isLast ? Brand.ink : Brand.muted)
            day(step, isLast: isLast)
        }
        .accessibilityElement(children: .combine)
    }

    private func day(_ step: WorkoutSummaryView.Step, isLast: Bool) -> some View {
        let isToday = isLast && Calendar.current.isDateInToday(step.date)
        return Text(isToday ? T("common.today") : step.date.dayMonthShort)
            .font(Brand.font(.subheadline, weight: isLast ? .medium : .regular))
            .foregroundStyle(isLast ? Brand.ink : Brand.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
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
