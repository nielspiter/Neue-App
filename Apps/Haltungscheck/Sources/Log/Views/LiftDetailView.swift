import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Öffnet die Technik-Prüfung (bisheriger Haltungscheck) aus jedem Bereich. Die Hauptansicht zeigt dann Auswahl oder Kamera.
@Observable
final class TechniqueLauncher {
    struct Request: Equatable {
        let id = UUID()
        let exercise: Exercise?
    }
    var request: Request?

    func check(_ exercise: Exercise?) {
        request = Request(exercise: exercise)
    }
}

/// Wörter als Umschalter, das gewählte mit einem Strich darunter; passt es nicht, rollt die Reihe zur Seite.
struct WordTabs<Item: Hashable & Identifiable>: View {
    let items: [Item]
    @Binding var selection: Item
    let title: (Item) -> String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(items) { item in
                    let isOn = item == selection
                    Button {
                        Haptics.tick()
                        selection = item
                    } label: {
                        Text(title(item))
                            .font(Brand.font(.body, weight: isOn ? .medium : .regular))
                            .foregroundStyle(isOn ? Brand.ink : Brand.muted)
                            .padding(.bottom, 6)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(isOn ? Brand.ink : Color.clear).frame(height: 2)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

/// Übungs-Seite mit den Bereichen Übersicht, Verlauf, Technik und Rekorde. Die Übersicht zeigt das Gewicht vom letzten Mal
/// neben einem Menschen in der Übung und darunter die Linie über alle Trainings.
struct LiftDetailView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    let liftID: String
    var onBeforeTechnique: (() -> Void)?
    /// Reiter beim Öffnen (nur Bildschirmfotos, `-shotScreen liftpage:<übung>:<reiter>`); sonst „Übersicht“.
    var startPage: Page? = nil

    enum Page: String, CaseIterable, Identifiable {
        case overview, history, technique, records
        var id: String { rawValue }
        var title: String { T("liftpage.\(rawValue)") }
    }

    /// In der neuen Gestaltung sind die Bereiche eigene Seiten hinter den Zeilen der Übersicht.
    enum Part: Equatable { case sets, records, howTo, technique }
    var part: Part? = nil

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var page: Page = .overview
    @State private var reminderSet = false
    @State private var reminderBlocked = false

    private var lift: Lift { LiftLibrary.lift(liftID, custom: custom) }
    private var mine: [Workout] { workouts.filter { $0.entries.contains { $0.liftID == liftID } } }

    var body: some View {
        if let shown = part ?? startPart {
            partPage(shown)
        } else if LookVariant.shown(lookRaw) == .bold {
            bold
        } else {
            classic
        }
    }

    // MARK: Neue Gestaltung

    /// Startwert der Bildschirmfotos für die neue Gestaltung übersetzt.
    private var startPart: Part? {
        guard LookVariant.shown(lookRaw) == .bold, let startPage else { return nil }
        switch startPage {
        case .overview: return nil
        case .history: return .sets
        case .technique: return .technique
        case .records: return .records
        }
    }

    private var bold: some View {
        var check: (() -> Void)?
        if let exercise = lift.technique { check = { checkAgain(exercise) } }
        return BoldLiftPage(lift: lift, story: BoldLiftStory.of(lift, workouts: workouts), record: recordText,
                            guide: lift.isCustom ? nil : ExerciseHowTo.forLift(liftID),
                            onCheck: check) {
            LiftDetailView(liftID: liftID, onBeforeTechnique: onBeforeTechnique, part: .sets)
        } records: {
            LiftDetailView(liftID: liftID, onBeforeTechnique: onBeforeTechnique, part: .records)
        } howTo: {
            LiftDetailView(liftID: liftID, onBeforeTechnique: onBeforeTechnique, part: .howTo)
        } technique: {
            LiftDetailView(liftID: liftID, onBeforeTechnique: onBeforeTechnique, part: .technique)
        }
    }

    /// Bestwert für die Zeile „Rekorde“.
    private var recordText: String? {
        let best = LogMath.records(liftID: liftID, in: workouts)
        guard !best.isEmpty else { return nil }
        if best.heaviest > 0, lift.measure == .weightReps { return WeightUnit.current.format(best.heaviest) }
        return lift.measure == .time ? SetText.time(best.mostReps) : T("set.text.reps", best.mostReps)
    }

    private func partTitle(_ part: Part) -> String {
        switch part {
        case .sets: return T("lift.sets.all")
        case .records: return T("liftpage.records")
        case .howTo: return T("liftpage.howto.title")
        case .technique: return T("liftpage.technique")
        }
    }

    private func partPage(_ part: Part) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    PageTitle(partTitle(part))
                    Text(lift.name).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                switch part {
                case .sets: history
                case .records: records
                case .technique: technique
                case .howTo:
                    if let howTo = ExerciseHowTo.forLift(liftID) { howToCard(howTo, hasTitle: false) }
                    techniqueRow
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
    }

    /// Weg zur letzten Technik-Prüfung samt Erinnerung, bisher der Reiter „Technik“.
    private var techniqueRow: some View {
        let last = lift.technique.flatMap { exercise in checks.first { $0.exercise == exercise.rawValue } }
        return VStack(spacing: 0) {
            Hairline()
            NavigationLink {
                LiftDetailView(liftID: liftID, onBeforeTechnique: onBeforeTechnique, part: .technique)
            } label: {
                HStack(spacing: 10) {
                    AdaptiveStack(spacing: 4) {
                        Text(last == nil ? T("liftpage.technique") : T("liftpage.tech.last"))
                            .font(Brand.font(.body)).foregroundStyle(Brand.ink)
                        Spacer(minLength: 4)
                        if let last { Text(last.date.relativeNamed).font(Brand.font(.body)).foregroundStyle(Brand.muted) }
                    }
                    RowArrow()
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(BoldRowPress())
        }
        .padding(.top, 8)
    }

    // MARK: Bisherige Gestaltung

    private var classic: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(lift.name.softHyphens)
                WordTabs(items: Page.allCases, selection: $page) { $0.title }
                switch page {
                case .overview: overview
                case .history: history
                case .technique: technique
                case .records: records
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
        .onAppear { if let startPage { page = startPage } }
    }

    private func checkButton(_ exercise: Exercise) -> some View {
        Button(T("liftpage.tech.cta")) { checkAgain(exercise) }.buttonStyle(SoftButtonStyle())
    }

    // MARK: Übersicht

    /// Das Gewicht vom letzten Mal groß neben der Übung, darunter die Linie über alle Trainings, dann „So geht’s“.
    @ViewBuilder
    private var overview: some View {
        let points = LogMath.bestPerWorkout(liftID: liftID, in: workouts)
        if points.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                EmptyBar()
                    .frame(height: typeSize.isAccessibilitySize ? 60 : 110)
                    .padding(.horizontal, -20)
                Text(T("empty.title"))
                    .font(Brand.heading(.title2))
                    .foregroundStyle(Brand.ink)
                Text(T("liftpage.empty.msg"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        } else if lift.measure == .weightReps, points.contains(where: { $0.kg > 0 }) {
            weights(points.filter { $0.kg > 0 })
        } else {
            stage(kg: nil, before: nil) {
                VStack(alignment: .leading, spacing: 2) {
                    NumberUnit(value: bestReps(points), unit: lift.measure == .time ? "" : T("set.col.reps"), size: 84)
                    Text(chartTitle).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
            if points.count > 1 { chart(points) }
        }
        if let last = mine.first, let best = LogMath.bestSet(LogMath.doneSets(of: liftID, in: last)) {
            Text(T("liftpage.last", last.start.dayMonth, SetText.short(best, measure: lift.measure)))
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        // Ein leiser Knopf, der mitrollt: Die Seite ist zum Lesen, die Hauptsache sind Gewicht und Übung oben.
        if let exercise = lift.technique { checkButton(exercise) }
        if !lift.isCustom, let howTo = ExerciseHowTo.forLift(liftID) {
            howToCard(howTo)
        }
        // Mit Figur steht der Muskel schon bei ihr.
        if BodyFigure.key(liftID) == nil {
            Text(lift.muscle.title + ", " + lift.equipment.title)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .padding(.top, 4)
        } else if points.isEmpty {
            muscleName
        }
    }

    /// Der Muskel, der arbeitet, mit dem Punkt in der Farbe, die er in der Figur trägt.
    private var muscleName: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(Brand.muscle).frame(width: 10, height: 10)
            Text(lift.muscle.title)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Gewicht links, rechts der Mensch in der Übung; beide stehen auf einer Bodenlinie. Ohne Figur steht dort das Gerät. Die Figur bleibt
    /// so niedrig, dass Linie, letzter Satz und „Technik prüfen“ noch auf die erste Seite passen.
    @ViewBuilder
    private func stage<Number: View>(kg: Double?, before: Double?, @ViewBuilder number: @escaping () -> Number) -> some View {
        if let figure = BodyFigure.key(liftID) {
            VStack(alignment: .leading, spacing: 12) {
                AdaptiveStack(spacing: 8, vertical: .bottom) {
                    number()
                        .padding(.bottom, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    BodyFigureView(figure: figure, showsFloor: false)
                        // Liegende Haltungen brauchen weniger Höhe, sonst stünde über der Zahl ein Loch.
                        .frame(width: 186, height: min(max(186 / BodyFigure.aspect([figure]) + 5, 100), 214))
                }
                // Hinter der Figur, sonst liefe die Linie über die Schuhe.
                .background(alignment: .bottom) { Rectangle().fill(Brand.oldArc).frame(height: 2) }
                muscleName
            }
        } else {
            AdaptiveStack(spacing: 8, vertical: .center) {
                number().frame(maxWidth: .infinity, alignment: .leading)
                if let kg {
                    ArrivingImage(lift: lift, kg: kg, previous: before, place: .alone)
                        .frame(width: 180, height: 140)
                }
            }
        }
    }

    /// Das letzte Training groß neben der Übung. Orange ist nur der letzte Punkt der Linie, und nur wenn es mehr war als je zuvor.
    @ViewBuilder
    private func weights(_ points: [(date: Date, kg: Double, oneRepMax: Double, reps: Int)]) -> some View {
        if let last = points.last {
            let unit = WeightUnit.current
            let before = points.dropLast().map(\.kg).max()
            let isMore = before.map { last.kg > $0 + 0.01 } ?? false
            stage(kg: last.kg, before: before) {
                VStack(alignment: .leading, spacing: 0) {
                    NumberUnit(value: unit.number(last.kg), unit: unit.symbol, size: 84)
                    if isMore, let before {
                        Text(T("more.by", LoadText.difference(from: before, to: last.kg)))
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.accent)
                    } else {
                        Text(last.date.dayMonth).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            if points.count > 1 { chart(points, marksLast: isMore) }
        }
    }

    private func bestReps(_ points: [(date: Date, kg: Double, oneRepMax: Double, reps: Int)]) -> String {
        let reps = points.map(\.reps).max() ?? 0
        return lift.measure == .time ? SetText.time(reps) : "\(reps)"
    }

    /// Platz für die Datumszeile unter der Linie.
    private var dateRoom: CGFloat { typeSize.isAccessibilitySize ? 52 : 24 }

    /// Linie über alle Trainings; für lange Zeiträume und für Übungen ohne Gewicht.
    private func chart(_ points: [(date: Date, kg: Double, oneRepMax: Double, reps: Int)], marksLast: Bool = false) -> some View {
        let unit = WeightUnit.current
        let marked = ChartDays.marks(points.map(\.date), atMost: typeSize.isAccessibilitySize ? 2 : 4)
        return VStack(alignment: .leading, spacing: 10) {
            Text(chartTitle)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
            Chart(Array(points.enumerated()), id: \.offset) { index, point in
                let y = lift.measure == .weightReps ? unit.value(point.kg) : SetAmount.shown(point.reps, inMinutes: lift.countsMinutes)
                let day = ChartDays.day(point.date)
                LineMark(x: .value(T("detail.date"), day), y: .value(chartTitle, y))
                    .foregroundStyle(Brand.ink)
                PointMark(x: .value(T("detail.date"), day), y: .value(chartTitle, y))
                    .foregroundStyle(marksLast && index == points.count - 1 ? Brand.accent : Brand.ink)
                    .symbolSize(marksLast && index == points.count - 1 ? 110 : 40)
            }
            // Die Zahlen stehen links, rechts bleibt Luft für den letzten, größeren Punkt.
            .chartYScale(domain: .automatic(includesZero: false), range: .plotDimension(padding: 8))
            // An beiden Seiten Platz für die halbe Breite des Datums, das mittig unter dem ersten und letzten Punkt steht.
            .chartXScale(range: .plotDimension(padding: typeSize.isAccessibilitySize ? 52 : 26))
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in
                    AxisGridLine().foregroundStyle(Brand.line)
                    AxisValueLabel().font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                }
            }
            // Eigene Beschriftung: Die Achse des Systems rückt das Datum neben den Punkt und lässt das letzte weg.
            .chartXAxis(.hidden)
            .chartOverlay { chart in
                GeometryReader { space in
                    if let plot = chart.plotFrame.map({ space[$0] }) {
                        ForEach(marked, id: \.self) { day in
                            if let x = chart.position(forX: day) {
                                Text(day.formatted(.appDateTime.day().month(.abbreviated).locale(AppLanguage.locale)))
                                    .font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                                    .fixedSize()
                                    .position(x: plot.minX + x, y: plot.maxY + dateRoom / 2)
                            }
                        }
                    }
                }
                .allowsHitTesting(false)
            }
            .frame(height: 180 - dateRoom)
            .padding(.bottom, dateRoom)
            .accessibilityLabel(T("liftpage.chart.a11y", points.count))
        }
    }

    private var chartTitle: String {
        switch lift.measure {
        case .weightReps: return T("liftpage.chart.kg")
        case .reps: return T("liftpage.chart.reps")
        case .time: return T("liftpage.chart.time") + " (" + lift.amountTitle + ")"
        }
    }

    /// „So geht’s“: nummerierte Schritte, häufiger Fehler, Sicherheitshinweis nur wo vorhanden (SOLL.md 6b).
    private func howToCard(_ howTo: ExerciseHowTo, hasTitle: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if hasTitle { SectionTitle(T("liftpage.howto.title")) }
            let poses = BodyFigure.motion(liftID)
            if poses.count > 1 { MotionPair(poses: poses) }
            ForEach(Array(howTo.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(verbatim: "\(index + 1)")
                        .font(Brand.number(.title3))
                        .foregroundStyle(Brand.ink)
                        .frame(minWidth: 18, alignment: .leading)
                    Text(step)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            if let mistake = howTo.mistake {
                howToNote(title: T("liftpage.howto.mistake"), text: mistake)
            }
            if let safety = howTo.safety {
                howToNote(title: T("liftpage.howto.safety"), text: safety)
            }
        }
        .padding(.top, 8)
    }

    private func howToNote(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
            Text(text)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
    }

    // MARK: Verlauf

    @ViewBuilder
    private var history: some View {
        let points = LogMath.bestPerWorkout(liftID: liftID, in: workouts)
        if mine.isEmpty {
            Text(T("liftpage.empty.msg")).foregroundStyle(Brand.muted)
        } else if points.count > 1 {
            chart(points)
        }
        ForEach(mine) { workout in
            // Steht die Übung zweimal im Training, gehören beide Einträge hierher.
            let sets = LogMath.doneSets(of: liftID, in: workout)
            if !sets.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Hairline()
                    AdaptiveStack(spacing: 2, vertical: .firstTextBaseline) {
                        Text(workout.title).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
                        Spacer(minLength: 4)
                        Text(workout.start.text(date: .abbreviated, time: .omitted))
                            .font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                    }
                    .padding(.top, 10)
                    ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                        setRow(set, number: index + 1)
                    }
                }
            }
        }
    }

    private func setRow(_ set: LoggedSet, number: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(set.kind.short ?? "\(number)").foregroundStyle(Brand.muted).frame(minWidth: 24, alignment: .leading)
            Text(SetText.short(set, measure: lift.measure)).foregroundStyle(Brand.ink)
            Spacer(minLength: 4)
            if set.kind.isWorking, (set.kg ?? 0) > 0, (set.reps ?? 0) > 1 {
                Text(T("liftpage.orm", WeightUnit.current.formatWhole(LogMath.oneRepMax(kg: set.kg ?? 0, reps: set.reps ?? 0))))
                    .font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
            }
        }
        .font(Brand.font(.body))
    }

    // MARK: Technik

    /// Entwurf Uebung-2: Bildfläche mit Strichfigur, Winkel als Spanne auf einer Skala mit Zielzone, Hinweise mit Ampelpunkt,
    /// ehrliche Sicherheit, „Neu prüfen“ und „In 1 Woche erinnern“.
    @ViewBuilder
    private var technique: some View {
        if let exercise = lift.technique {
            let mineChecks = checks.filter { $0.exercise == exercise.rawValue }
            if let last = mineChecks.first {
                lastCheck(last, exercise: exercise)
                if mineChecks.count > 1 {
                    Text(T("liftpage.tech.count", mineChecks.count)).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                }
            } else {
                Group {
                    VStack(alignment: .leading, spacing: 10) {
                        BodyFigureView(figure: .standard(exercise))
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                        Text(T("liftpage.tech.title"))
                            .font(Brand.heading(.title2))
                            .foregroundStyle(Brand.ink)
                        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): nur der Video-Weg wird beschrieben.
                        Text(Features.aiPhotoCheck ? T("liftpage.tech.d", exercise.checkpoint) : T("liftpage.tech.d.video"))
                            .font(Brand.font(.body)).foregroundStyle(Brand.muted)
                        Text(T("liftpage.tech.video")).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                        Button {
                            checkAgain(exercise)
                        } label: {
                            Text(T("liftpage.tech.cta"))
                        }
                        .buttonStyle(MainButtonStyle())
                    }
                }
            }
            MedicalDisclaimer(text: T("disclaimer"))
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("liftpage.tech.unavailable")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                Text(T("liftpage.tech.available", Exercise.allCases.map(\.title).joined(separator: ", ")))
                    .font(Brand.font(.body)).foregroundStyle(Brand.muted)
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func lastCheck(_ last: TechniqueCheck, exercise: Exercise) -> some View {
        let analysis = last.analysis
        let results = angleResults(last, exercise: exercise)
        SectionHeader(T("liftpage.tech.last"), trailing: last.date.relativeNamed)
        if let data = last.photo, let image = UIImage(data: data) {
            PoseOverlayImage(image: image, pose: last.pose, results: results)
                .frame(maxWidth: .infinity)
                .frame(height: 260)
                .background(Brand.calm)
            Text(last.source == "video" ? T("liftpage.tech.source.video") : T("liftpage.tech.source.photo"))
                .font(Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
        }
        if last.source == VideoHonesty.videoSource {
            // Grenze der Video-Prüfung direkt unter dem Bild, vor den Winkeln (Freigabe vierte Runde, Foto `7d`).
            Text(T("video.limits"))
                .font(Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        ForEach(results) { result in
            AngleSpanScale(result: result).padding(.vertical, 6)
        }
        let faults = Array((analysis?.sortedFaults ?? []).prefix(3))
        if faults.isEmpty {
            Card {
                HStack(spacing: 12) {
                    // Aus dem Video keine Entwarnung, nur die Aussage zu den geschätzten Winkeln (Freigabe-Befund A12).
                    Text(last.source == VideoHonesty.videoSource ? T("video.noDeviation") : T("liftpage.tech.none"))
                        .font(Brand.font(last.source == VideoHonesty.videoSource ? .subheadline : .headline))
                }
            }
        } else {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text(last.faultCount == 1 ? T("me.tech.open.one") : T("me.tech.open", last.faultCount)).font(Brand.font(.headline, weight: .medium))
                    ForEach(faults) { fault in
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(fault.title).font(Brand.font(.subheadline, weight: .medium))
                                if !fault.cue.isEmpty {
                                    Text(fault.cue).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                                }
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        if last.source == VideoHonesty.videoSource {
            quiet(T("liftpage.tech.conf.video"))
        } else if let analysis {
            quiet(confidenceText(analysis.confidence))
        }
        AdaptiveStack(spacing: 10) {
            Button {
                checkAgain(exercise)
            } label: {
                Text(T("liftpage.tech.again"))
            }
            .buttonStyle(MainButtonStyle())
            Button {
                Task { await remind(exercise) }
            } label: {
                Text(reminderSet ? T("liftpage.tech.reminded") : T("liftpage.tech.remind"))
            }
            .buttonStyle(SoftButtonStyle())
            .disabled(reminderSet)
        }
        if reminderBlocked {
            Text(T("profile.rem.blocked")).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
            if let url = URL(string: UIApplication.openSettingsURLString) {
                Link(T("rest.denied.open"), destination: url).font(Brand.font(.footnote, weight: .medium))
            }
        }
    }

    /// Winkel der Aufnahme, nur aus den auf dem iPhone erkannten Gelenkpunkten (wie im Ergebnis).
    private func angleResults(_ check: TechniqueCheck, exercise: Exercise) -> [AngleResult] {
        guard let analysis = check.analysis, let pose = check.pose, check.poseAspect > 0 else { return [] }
        return TechniqueMath.combine(analysis: analysis, measured: AngleMath.measure(pose, aspect: check.poseAspect), exercise: exercise)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
    }

    private func confidenceText(_ confidence: String) -> String {
        switch confidence {
        case "high": return T("liftpage.tech.conf.high")
        case "low": return T("liftpage.tech.conf.low")
        default: return T("liftpage.tech.conf.medium")
        }
    }

    private func checkAgain(_ exercise: Exercise) {
        onBeforeTechnique?()
        launcher.check(exercise)
    }

    private func remind(_ exercise: Exercise) async {
        guard await Reminders.requestPermission() else {
            reminderBlocked = true
            return
        }
        await Reminders.scheduleOnce(id: "haltungscheck.recheck.\(exercise.rawValue)", afterDays: 7,
                                     title: AppRecipe.config.displayName, body: T("rem.recheckOne", exercise.title))
        reminderSet = true
        Haptics.success()
    }

    // MARK: Rekorde

    @ViewBuilder
    private var records: some View {
        let r = LogMath.records(liftID: liftID, in: workouts)
        if r.isEmpty {
            Text(T("liftpage.empty.msg")).foregroundStyle(Brand.muted)
        } else {
            Group {
                VStack(spacing: 0) {
                    if lift.measure == .weightReps || r.heaviest > 0 {
                        recordRow(T("record.kind.heaviest"), WeightUnit.current.format(r.heaviest), r.heaviestDate)
                        Hairline()
                        recordRow(T("record.kind.orm"), WeightUnit.current.formatWhole(r.bestOneRepMax), r.bestOneRepMaxDate)
                        Hairline()
                    }
                    recordRow(lift.measure == .time ? T("record.kind.time") : T("record.kind.reps"),
                              lift.measure == .time ? SetText.time(r.mostReps) : "\(r.mostReps)", r.mostRepsDate)
                    if r.bestSetVolume > 0 {
                        Hairline()
                        recordRow(T("record.kind.setvolume"), LogMath.volume(r.bestSetVolume), nil)
                    }
                }
            }
            Text(T("record.orm.note")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
        }
    }

    private func recordRow(_ title: String, _ value: String, _ date: Date?) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Brand.font(.body)).foregroundStyle(Brand.ink)
                if let date {
                    Text(date.text(date: .abbreviated, time: .omitted)).font(Brand.font(.footnote)).foregroundStyle(Brand.muted)
                }
            }
            Spacer()
            Text(value).font(Brand.number(.title2)).foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

/// Winkel auf einer Skala von 0 bis 180°: grau und beschriftet der Zielbereich („Ziel 50–100°“), ein Punkt für den
/// geschätzten Wert. Außerhalb des Zielbereichs ist der Punkt offen und rot, der Wert ebenso; Orange bleibt dem Gewicht vorbehalten.
struct AngleSpanScale: View {
    let result: AngleResult
    /// Der Winkel, um den es geht: Wert etwas größer, Balken kräftiger.
    var isProminent = false
    /// Schrift des Zielbereichs, wenn sie von der üblichen abweichen soll (neue Gestaltung: nur drei Größen auf der Seite).
    var goalStyle: Font.TextStyle?

    private var maxValue: Double { max(180, result.check?.target.upperBound ?? 0) }
    private var isOutside: Bool { result.status.map { $0 != .ok } ?? false }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(result.joint.title)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                Spacer(minLength: 4)
                Text(T("angle.short", AngleText.shown(result)))
                    .font(isProminent ? Brand.sized(26) : Brand.font(.body, weight: isOutside ? .medium : .regular))
                    .foregroundStyle(isOutside ? Brand.miss : Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.surface2).frame(height: barHeight)
                    if let check = result.check {
                        let low = position(check.target.lowerBound)
                        let high = position(check.target.upperBound)
                        Capsule()
                            .fill(Brand.steel)
                            .frame(width: max((high - low) * width, 6), height: barHeight)
                            .offset(x: low * width)
                    }
                    Circle()
                        .fill(isOutside ? Brand.page : Brand.ink)
                        .overlay { if isOutside { Circle().strokeBorder(Brand.miss, lineWidth: 3) } }
                        .frame(width: dotSize, height: dotSize)
                        .offset(x: position(result.degrees) * width - dotSize / 2)
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: dotSize)
            .accessibilityHidden(true)
            if let check = result.check, let goal = AngleText.goal(check.target) {
                CenteredAt(share: (position(check.target.lowerBound) + position(check.target.upperBound)) / 2) {
                    Text(goal)
                        .font(Brand.font(goalStyle ?? (isProminent ? .subheadline : .footnote)))
                        .foregroundStyle(Brand.muted)
                }
            }
            if !result.comment.isEmpty {
                Text(result.comment)
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var barHeight: CGFloat { isProminent ? 8 : 4 }
    private var dotSize: CGFloat { isProminent ? 18 : 12 }

    private func position(_ value: Double) -> Double {
        min(max(value / maxValue, 0), 1)
    }
}

/// Tage auf der Achse einer Linie. Punkt und Datum rechnen beide mit dem Beginn des Tages; mit der Uhrzeit stünde der Punkt eines
/// Trainings am Abend fast einen Tag neben seinem Datum.
enum ChartDays {
    static func day(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date { calendar.startOfDay(for: date) }

    /// Beschriftet werden nur Tage mit einem Punkt: bis `count` alle, wenn ihre Daten nebeneinander Platz haben,
    /// sonst der erste, der letzte und der, der ihrer Mitte am nächsten liegt, wenn dort Platz ist.
    static func marks(_ dates: [Date], atMost count: Int = 3, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let days = Set(dates.map { day($0, calendar: calendar) }).sorted()
        guard let first = days.first, let last = days.last, days.count > 1 else { return days }
        let span = last.timeIntervalSince(first)
        func share(_ date: Date) -> Double { date.timeIntervalSince(first) / span }
        let fits = zip(days, days.dropFirst()).allSatisfy { share($1) - share($0) >= 0.2 }
        if days.count <= count, fits { return days }
        let between = days.dropFirst().dropLast().min { abs(share($0) - 0.5) < abs(share($1) - 0.5) }
        guard count > 2, let between, abs(share(between) - 0.5) <= 0.2 else { return [first, last] }
        return [first, between, last]
    }
}

/// Setzt eine Beschriftung mittig unter eine Stelle der Breite (0 bis 1), ohne über den Rand zu laufen.
struct CenteredAt: Layout {
    let share: Double

    static func start(share: Double, length: CGFloat, room: CGFloat) -> CGFloat {
        max(min(room * CGFloat(share) - length / 2, room - length), 0)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let size = subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) ?? .zero
        return CGSize(width: proposal.width ?? size.width, height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let label = subviews.first else { return }
        let size = label.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
        label.place(at: CGPoint(x: bounds.minX + Self.start(share: share, length: size.width, room: bounds.width),
                                  y: bounds.minY),
                    proposal: ProposedViewSize(size))
    }
}

/// Winkel in Worten. Alle Werte sind geschätzt und auf 5 Grad gerundet.
enum AngleText {
    static func rounded(_ degrees: Double) -> Int { Int((degrees / 5).rounded()) * 5 }

    /// Wert für die Anzeige: auf 5 Grad gerundet, aber nie in den Zielbereich hinein, wenn er in Wahrheit daneben liegt.
    static func shown(_ result: AngleResult) -> Int {
        let value = rounded(result.degrees)
        guard let target = result.check?.target else { return value }
        if result.degrees > target.upperBound { return max(value, Int(target.upperBound) + 5) }
        if result.degrees < target.lowerBound { return min(value, max(Int(target.lowerBound) - 5, 0)) }
        return value
    }

    /// Der Zielbereich unter der Skala: „Ziel 50–100°“, am Ende der Skala „Ziel ab 160°“ oder „Ziel bis 45°“.
    static func goal(_ target: ClosedRange<Double>) -> String? {
        let low = Int(target.lowerBound)
        let high = Int(target.upperBound)
        if low <= 0, high >= 180 { return nil }
        if high >= 180 { return T("angle.from", low).firstUppercased }
        if low <= 0 { return T("angle.upto", high).firstUppercased }
        return T("angle.range", low, high)
    }

    /// Wie viele Grad bis zum Zielbereich fehlen, passend zum angezeigten Wert; 0 im Zielbereich.
    static func missing(_ result: AngleResult) -> Int {
        guard let target = result.check?.target else { return 0 }
        if result.degrees > target.upperBound { return shown(result) - Int(target.upperBound) }
        if result.degrees < target.lowerBound { return Int(target.lowerBound) - shown(result) }
        return 0
    }
}
