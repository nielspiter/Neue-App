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

/// „Wie schwer war es?“ als fünf wachsende Scheiben auf einer Stange, links sehr leicht, rechts sehr schwer: Umriss heißt wählbar, die gewählte sitzt voll und angehoben.
/// Nicht orange, denn das heißt überall „mehr als letztes Mal“. Darunter stehen die Enden der Skala und in der Mitte die Wahl.
struct FeelingPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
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
            VStack(spacing: 14) {
                HStack(spacing: 0) {
                    ForEach(Array(Feeling.scale.enumerated()), id: \.element) { index, value in
                        button(value) { disc(value, height: Self.heights[index]) }
                    }
                }
                .frame(maxWidth: 400)
                .padding(.horizontal, 11)
                .frame(maxWidth: .infinity)
                .background { Rectangle().fill(Brand.oldArc).frame(height: 9) }
                words
            }
        }
    }

    /// Das Wort in der Mitte: nur eine Wahl zwischen den Enden; die Enden selbst werden an ihrem Platz dunkel.
    static func middleWord(_ feeling: Int) -> String? {
        (2...4).contains(feeling) ? Feeling.label(feeling) : nil
    }

    private var words: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            word(Feeling.label(5), isOn: feeling == 5)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let middle = Self.middleWord(feeling) { word(middle, isOn: true) }
            word(Feeling.label(1), isOn: feeling == 1)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .accessibilityHidden(true)
    }

    private func word(_ text: String, isOn: Bool) -> some View {
        Text(text)
            .font(Brand.font(.body, weight: isOn ? .medium : .regular))
            .foregroundStyle(isOn ? Brand.ink : Brand.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    private func disc(_ value: Int, height: CGFloat) -> some View {
        let isOn = feeling == value
        return RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(isOn ? Brand.ink : Brand.page)
            .strokeBorder(isOn ? Brand.ink : Brand.steel, lineWidth: 2)
            .frame(width: 44, height: height)
            .offset(y: isOn ? -10 : 0)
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

/// Nach dem Speichern: das Gewicht, das heute so hoch war wie nie, die Stange dazu und darunter blass die Male davor.
/// Ohne Steigerung steht groß, was heute bewegt wurde.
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
        ScrollView {
            if let workout = workouts.first(where: { $0.id == workoutID }) {
                content(workout)
            }
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize { doneButton.thumbPanel() }
        }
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

    private func content(_ workout: Workout) -> some View {
        let number = workouts.filter { $0.start <= workout.start }.count
        let records = LogMath.newRecords(in: workout, all: workouts, custom: custom)
        let lifted = LiftLoad.byWorkout(workouts)[workout.id] ?? []
        let top = Self.highlight(lifted)
        let gained = top?.isMore == true
        return VStack(spacing: 0) {
            Text(T("summary.number", number))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.top, 32)
            if let top, gained { gain(top, before: workout.start) } else { moved(workout, top: top) }
            VStack(alignment: .leading, spacing: 0) {
                otherRecords(records)
                WorkoutLifts(workout: workout, lifted: gained ? lifted.filter { $0.liftID != top?.liftID } : lifted, custom: custom)
                if workout.routineID == nil, !LogMath.routineItems(from: workout.entries).isEmpty { keepAsRoutine(workout) }
                if typeSize.isAccessibilitySize { doneButton.padding(.top, 24) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 24)
    }
}

extension WorkoutSummaryView {
    /// Mehr als je zuvor: Gewicht, Satz, Stange, darunter die beiden Trainings davor.
    fileprivate func gain(_ item: LiftLoad.Lifted, before start: Date) -> some View {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let unit = WeightUnit.current
        let kg = item.kg ?? 0
        let points = LogMath.bestPerWorkout(liftID: item.liftID, in: workouts.filter { $0.start < start }).filter { $0.kg > 0 }
        let past = Array(points.suffix(2).reversed())
        return VStack(spacing: 0) {
            VStack(spacing: 4) {
                NumberUnit(value: unit.number(kg), unit: unit.symbol, size: 120)
                Text(T("summary.never", lift.name))
                    .font(Brand.heading(.title2))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
            if typeSize.isAccessibilitySize {
                ArrivingBar(kg: item.kg, previous: item.before, equipment: lift.equipment, style: .tile)
                    .frame(height: 60)
                    .padding(.top, 12)
                moreText(item).padding(.horizontal, 20)
            } else {
                ArrivingBar(kg: item.kg, previous: item.before, equipment: lift.equipment)
                    .frame(height: 163)
                    .overlay(alignment: .bottom) { moreText(item).padding(.bottom, 30) }
                    .padding(.top, 12)
                ForEach(Array(past.enumerated()), id: \.offset) { index, point in
                    LiftBar(kg: point.kg, equipment: lift.equipment, style: .large, colors: .past)
                        .opacity(index == 0 ? 0.85 : 0.5)
                        .frame(height: 104)
                        .padding(.horizontal, 8)
                        .overlay(alignment: .bottom) {
                            pastText(point.date, kg: point.kg).padding(.bottom, 16)
                        }
                }
            }
        }
    }

    private func moreText(_ item: LiftLoad.Lifted) -> some View {
        Text(T("summary.today", LoadText.difference(from: item.before ?? 0, to: item.kg ?? 0)))
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.accent)
    }

    private func pastText(_ date: Date, kg: Double) -> some View {
        HStack(spacing: 8) {
            Text(date.dayMonthShort).foregroundStyle(Brand.muted)
            Text(WeightUnit.current.format(kg)).foregroundStyle(Brand.ink)
        }
        .font(Brand.font(.body))
        .accessibilityElement(children: .combine)
    }

    /// Ohne Steigerung: was heute insgesamt bewegt wurde, dazu die schwerste Stange ohne Orange.
    fileprivate func moved(_ workout: Workout, top: LiftLoad.Lifted?) -> some View {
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
                    .frame(height: typeSize.isAccessibilitySize ? 60 : 163)
                    .padding(.top, 12)
            }
        }
    }

    /// Weitere Rekorde ohne mehr Gewicht (Wiederholungen, Zeit, geschätztes Maximum) als ruhige Zeilen.
    @ViewBuilder
    fileprivate func otherRecords(_ records: [(liftID: String, kind: String)]) -> some View {
        let rest = records.filter { $0.kind != "heaviest" }
        ForEach(Array(rest.enumerated()), id: \.offset) { _, record in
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
