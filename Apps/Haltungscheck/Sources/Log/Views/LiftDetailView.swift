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

/// Übungs-Seite mit Reitern Übersicht · Verlauf · Technik · Rekorde. Die Übersicht zeigt das beste Gewicht und die letzten
/// Trainings als Treppe aus Stangen.
struct LiftDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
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

    @State private var page: Page = .overview
    @State private var reminderSet = false
    @State private var reminderBlocked = false

    private var lift: Lift { LiftLibrary.lift(liftID, custom: custom) }
    private var mine: [Workout] { workouts.filter { $0.entries.contains { $0.liftID == liftID } } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker(T("liftpage.title"), selection: $page) {
                    ForEach(Page.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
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
        .screenBackground()
        .navigationTitle(lift.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if let startPage { page = startPage } }
    }

    // MARK: Übersicht

    /// Bestes Gewicht groß, darunter die letzten Trainings als Treppe aus Stangen, dann „So geht's“.
    @ViewBuilder
    private var overview: some View {
        let points = LogMath.bestPerWorkout(liftID: liftID, in: workouts)
        let steps = LiftLoad.steps(points.map { (date: $0.date, kg: $0.kg) })
        if points.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                LoadBar(plates: [], bend: 0, style: .large, colors: .app)
                    .frame(height: 130)
                Text(T("workout.empty.title"))
                    .font(Brand.heading(.title2))
                    .foregroundStyle(Brand.ink)
                Text(T("liftpage.empty.msg"))
                    .font(Brand.font(.body))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                Text(bestText(points))
                    .font(Brand.big(64))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(gainText(steps) ?? chartTitle)
                    .font(Brand.font(.body, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(gainText(steps) == nil ? Color.secondary : Brand.accentText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
            if lift.measure == .weightReps, steps.count > 1 {
                VStack(spacing: 8) {
                    LoadLadder(steps: steps, equipment: lift.equipment)
                    HStack {
                        Text(steps[0].date.dayMonthShort)
                        Spacer()
                        Text(steps[steps.count - 1].date.dayMonthShort)
                    }
                    .font(Brand.font(.footnote))
                    .foregroundStyle(.secondary)
                }
                .padding(.top, 12)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("liftpage.chart.a11y", steps.count))
            } else if lift.measure == .weightReps, let only = steps.last {
                LiftBar(kg: only.kg, equipment: lift.equipment, style: .large)
                    .frame(height: 150)
            } else if points.count > 1 {
                chart(points)
            }
            if let last = mine.first, let best = LogMath.bestSet(LogMath.doneSets(of: liftID, in: last)) {
                Text(T("liftpage.last", last.start.text(date: .abbreviated, time: .omitted), SetText.short(best, measure: lift.measure)))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
        }
        if !lift.isCustom, let howTo = ExerciseHowTo.forLift(liftID) {
            howToCard(howTo)
        }
        Text(lift.muscle.title + " · " + lift.equipment.title)
            .font(Brand.font(.subheadline))
            .foregroundStyle(.secondary)
            .padding(.top, 4)
        if lift.technique != nil {
            Button { page = .technique } label: {
                Text(T("liftpage.technique.hint"))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accentText)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func bestText(_ points: [(date: Date, kg: Double, oneRepMax: Double, reps: Int)]) -> String {
        let kg = points.map(\.kg).max() ?? 0
        let reps = points.map(\.reps).max() ?? 0
        if kg > 0 { return WeightUnit.current.format(kg) }
        return lift.measure == .time ? SetText.time(reps) : T("set.text.reps", reps)
    }

    /// „5 kg mehr als am 5. Dezember“, nur wenn es seit der ersten gezeigten Stufe mehr geworden ist.
    private func gainText(_ steps: [LiftLoad.Step]) -> String? {
        guard let first = steps.first, let top = steps.map(\.kg).max(), top > first.kg + 0.01 else { return nil }
        return T("lift.gain", LoadText.difference(from: first.kg, to: top), first.date.dayMonth)
    }

    /// Linie über alle Trainings; für lange Zeiträume und für Übungen ohne Gewicht.
    private func chart(_ points: [(date: Date, kg: Double, oneRepMax: Double, reps: Int)]) -> some View {
        let unit = WeightUnit.current
        return VStack(alignment: .leading, spacing: 10) {
            Text(chartTitle)
                .font(Brand.font(.subheadline))
                .foregroundStyle(.secondary)
            Chart(Array(points.enumerated()), id: \.offset) { _, point in
                let y = lift.measure == .weightReps ? unit.value(point.kg) : SetAmount.shown(point.reps, inMinutes: lift.countsMinutes)
                LineMark(x: .value(T("detail.date"), point.date), y: .value(chartTitle, y))
                    .foregroundStyle(Brand.ink)
                PointMark(x: .value(T("detail.date"), point.date), y: .value(chartTitle, y))
                    .foregroundStyle(Brand.ink)
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: 180)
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
    private func howToCard(_ howTo: ExerciseHowTo) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider().overlay(Brand.line)
            Text(T("liftpage.howto.title"))
                .font(Brand.heading(.title3))
                .foregroundStyle(Brand.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 8)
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
                .foregroundStyle(.secondary)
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
            Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
        } else if points.count > 1 {
            chart(points)
        }
        ForEach(mine) { workout in
            // Steht die Übung zweimal im Training, gehören beide Einträge hierher.
            let sets = LogMath.doneSets(of: liftID, in: workout)
            if !sets.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Divider().overlay(Brand.line)
                    AdaptiveStack(spacing: 2, vertical: .firstTextBaseline) {
                        Text(workout.title).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
                        Spacer(minLength: 4)
                        Text(workout.start.text(date: .abbreviated, time: .omitted))
                            .font(Brand.font(.subheadline)).foregroundStyle(.secondary)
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
            Text(set.kind.short ?? "\(number)").foregroundStyle(.secondary).frame(minWidth: 24, alignment: .leading)
            Text(SetText.short(set, measure: lift.measure)).monospacedDigit().foregroundStyle(Brand.ink)
            Spacer(minLength: 4)
            if set.kind.isWorking, (set.kg ?? 0) > 0, (set.reps ?? 0) > 1 {
                Text(T("liftpage.orm", WeightUnit.current.formatWhole(LogMath.oneRepMax(kg: set.kg ?? 0, reps: set.reps ?? 0))))
                    .font(Brand.font(.footnote)).foregroundStyle(.secondary)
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
                    Text(T("liftpage.tech.count", mineChecks.count)).font(Brand.font(.footnote)).foregroundStyle(.secondary)
                }
            } else {
                Group {
                    VStack(alignment: .leading, spacing: 10) {
                        PoseSketch(pose: DemoArt.pose(for: exercise))
                            .frame(width: 120, height: 160)
                            .frame(maxWidth: .infinity)
                        Text(T("liftpage.tech.title"))
                            .font(Brand.heading(.title2))
                            .foregroundStyle(Brand.ink)
                        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): nur der Video-Weg wird beschrieben.
                        Text(Features.aiPhotoCheck ? T("liftpage.tech.d", exercise.checkpoint) : T("liftpage.tech.d.video"))
                            .font(Brand.font(.body)).foregroundStyle(.secondary)
                        Text(T("liftpage.tech.video")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        Button {
                            checkAgain(exercise)
                        } label: {
                            Label(T("liftpage.tech.cta"), systemImage: Features.aiPhotoCheck ? "camera.fill" : "video.fill")
                        }
                        .buttonStyle(.primary)
                    }
                }
            }
            MedicalDisclaimer(text: T("disclaimer"))
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("liftpage.tech.unavailable")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                Text(T("liftpage.tech.available", Exercise.allCases.map(\.title).joined(separator: ", ")))
                    .font(Brand.font(.body)).foregroundStyle(.secondary)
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
                .background(Brand.surface2)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(last.source == "video" ? T("liftpage.tech.source.video") : T("liftpage.tech.source.photo"))
                .font(Brand.font(.footnote))
                .foregroundStyle(.secondary)
        }
        if last.source == VideoHonesty.videoSource {
            // Grenze der Video-Prüfung direkt unter dem Bild, vor den Winkeln (Freigabe vierte Runde, Foto `7d`).
            Text(T("video.limits"))
                .font(Brand.font(.footnote))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        ForEach(results) { result in
            Card {
                AngleSpanScale(result: result)
            }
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
                    Text(T("liftpage.tech.faults", last.faultCount)).font(Brand.font(.headline))
                    ForEach(faults) { fault in
                        HStack(alignment: .top, spacing: 10) {
                            Circle()
                                .fill(signal(fault.severity))
                                .frame(width: 12, height: 12)
                                .padding(.top, 4)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(fault.title).font(Brand.font(.subheadline, weight: .bold))
                                if !fault.cue.isEmpty {
                                    Text(fault.cue).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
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
                Label(T("liftpage.tech.again"), systemImage: Features.aiPhotoCheck ? "camera.fill" : "video.fill")
            }
            .buttonStyle(.primary)
            Button {
                Task { await remind(exercise) }
            } label: {
                Label(reminderSet ? T("liftpage.tech.reminded") : T("liftpage.tech.remind"),
                      systemImage: reminderSet ? "bell.fill" : "bell")
            }
            .buttonStyle(.secondary)
            .disabled(reminderSet)
        }
        if reminderBlocked {
            Text(T("profile.rem.blocked")).font(Brand.font(.footnote)).foregroundStyle(.secondary)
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
        Text(text).font(Brand.font(.footnote)).foregroundStyle(.secondary)
    }

    private func signal(_ severity: String) -> Color {
        switch severity {
        case "high": return .red
        case "medium": return .orange
        default: return theme.accent
        }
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
            Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
        } else {
            Group {
                VStack(spacing: 0) {
                    if lift.measure == .weightReps || r.heaviest > 0 {
                        recordRow(T("record.kind.heaviest"), WeightUnit.current.format(r.heaviest), r.heaviestDate)
                        Divider()
                        recordRow(T("record.kind.orm"), WeightUnit.current.formatWhole(r.bestOneRepMax), r.bestOneRepMaxDate)
                        Divider()
                    }
                    recordRow(lift.measure == .time ? T("record.kind.time") : T("record.kind.reps"),
                              lift.measure == .time ? SetText.time(r.mostReps) : "\(r.mostReps)", r.mostRepsDate)
                    if r.bestSetVolume > 0 {
                        Divider()
                        recordRow(T("record.kind.setvolume"), LogMath.volume(r.bestSetVolume), nil)
                    }
                }
            }
            Text(T("record.orm.note")).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func recordRow(_ title: String, _ value: String, _ date: Date?) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Brand.font(.body)).foregroundStyle(Brand.ink)
                if let date {
                    Text(date.text(date: .abbreviated, time: .omitted)).font(Brand.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(value).font(Brand.number(.title2)).monospacedDigit().foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

/// Winkel als Spanne auf einer Skala von 0 bis 180°: grauer Balken, helle Zielzone, Messbereich in Akzentfarbe (Entwurf Uebung-2).
struct AngleSpanScale: View {
    @Environment(\.theme) private var theme
    let result: AngleResult

    private var maxValue: Double { max(180, (result.check?.target.upperBound ?? 0)) }

    var body: some View {
        let range = TechniqueMath.displayRange(result.degrees)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(result.joint.title).font(Brand.font(.subheadline, weight: .bold))
                Spacer()
                Text(T("angle.about", result.rangeText))
                    .font(theme.number(.title2))
                    .monospacedDigit()
                if let status = result.status {
                    Image(systemName: status.symbol).foregroundStyle(status.color).font(.title3)
                }
            }
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(Color.secondary.opacity(0.18))
                    if let check = result.check {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(Color.secondary.opacity(0.4))
                            .frame(width: max(span(check.target.lowerBound, check.target.upperBound) * width, 6))
                            .offset(x: position(check.target.lowerBound) * width)
                    }
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(theme.accent)
                        .frame(width: max(span(Double(range.low), Double(range.high)) * width, 6), height: 10)
                        .offset(x: position(Double(range.low)) * width)
                }
            }
            .frame(height: 18)
            HStack {
                Text(verbatim: "0°")
                Spacer()
                Text(verbatim: "\(Int(maxValue / 2))°")
                Spacer()
                Text(verbatim: "\(Int(maxValue))°")
            }
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            if let check = result.check {
                Text(T("angle.target", Int(check.target.lowerBound), Int(min(check.target.upperBound, 180))))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !result.comment.isEmpty {
                Text(result.comment).font(Brand.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func position(_ value: Double) -> Double {
        min(max(value / maxValue, 0), 1)
    }

    private func span(_ low: Double, _ high: Double) -> Double {
        max(position(high) - position(low), 0)
    }
}
