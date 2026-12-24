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

/// Übungs-Seite mit Reitern Übersicht · Verlauf · Technik · Rekorde (Entwurf Uebung-B1 für „Technik“).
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

    @ViewBuilder
    private var overview: some View {
        let points = LogMath.bestPerWorkout(liftID: liftID, in: workouts)
        let unit = WeightUnit.current
        HStack(spacing: 8) {
            Chip(lift.muscle.title, systemImage: "figure.arms.open")
            Chip(lift.equipment.title, systemImage: "dumbbell")
        }
        if points.isEmpty {
            Card {
                EmptyStateView(systemImage: "chart.xyaxis.line", title: T("liftpage.empty.title"), message: T("liftpage.empty.msg"))
            }
        } else {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Text(chartTitle)
                        .font(Brand.font(.headline))
                    Chart(Array(points.enumerated()), id: \.offset) { _, point in
                        let y = lift.measure == .weightReps ? unit.value(point.kg) : SetAmount.shown(point.reps, inMinutes: lift.countsMinutes)
                        LineMark(x: .value(T("detail.date"), point.date), y: .value(chartTitle, y))
                            .foregroundStyle(Brand.accentText)
                        PointMark(x: .value(T("detail.date"), point.date), y: .value(chartTitle, y))
                            .foregroundStyle(Brand.accentText)
                    }
                    .frame(height: 180)
                    .accessibilityLabel(T("liftpage.chart.a11y", points.count))
                    if let last = mine.first, let best = LogMath.bestSet(LogMath.doneSets(of: liftID, in: last)) {
                        Text(T("liftpage.last", last.start.text(date: .abbreviated, time: .omitted), SetText.short(best, measure: lift.measure)))
                            .font(Brand.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        if !lift.isCustom, let howTo = ExerciseHowTo.forLift(liftID) {
            howToCard(howTo)
        }
        if lift.technique != nil {
            Button { page = .technique } label: {
                Label(T("liftpage.technique.hint"), systemImage: "figure.strengthtraining.functional")
            }
            .buttonStyle(.secondary)
        }
    }

    private var chartTitle: String {
        switch lift.measure {
        case .weightReps: return T("liftpage.chart.kg")
        case .reps: return T("liftpage.chart.reps")
        case .time: return T("liftpage.chart.time") + " (" + lift.amountTitle + ")"
        }
    }

    /// Karte „So geht's“: nummerierte Schritte, häufiger Fehler, Sicherheitshinweis nur wo vorhanden (SOLL.md 6b).
    private func howToCard(_ howTo: ExerciseHowTo) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("liftpage.howto.title"), systemImage: "list.number")
                    .font(Brand.font(.headline))
                ForEach(Array(howTo.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(verbatim: "\(index + 1).")
                            .font(Brand.font(.subheadline, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(Brand.accentText)
                        Text(step)
                            .font(Brand.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
                if let mistake = howTo.mistake {
                    howToNote(title: T("liftpage.howto.mistake"), text: mistake, systemImage: "xmark.circle", tint: .orange)
                }
                if let safety = howTo.safety {
                    howToNote(title: T("liftpage.howto.safety"), text: safety, systemImage: "exclamationmark.triangle", tint: .red)
                }
            }
        }
    }

    private func howToNote(title: String, text: String, systemImage: String, tint: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Brand.font(.subheadline, weight: .bold))
                Text(text)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Verlauf

    @ViewBuilder
    private var history: some View {
        if mine.isEmpty {
            Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
        }
        ForEach(mine) { workout in
            // Steht die Übung zweimal im Training, gehören beide Einträge hierher.
            let sets = LogMath.doneSets(of: liftID, in: workout)
            if !sets.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(workout.title).font(Brand.font(.headline))
                            Spacer()
                            Text(workout.start.text(date: .abbreviated, time: .omitted))
                                .font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        }
                        ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                            HStack {
                                Text(set.kind.short ?? "\(index + 1)").foregroundStyle(.secondary).frame(width: 24, alignment: .leading)
                                Text(SetText.short(set, measure: lift.measure)).monospacedDigit()
                                Spacer()
                                if set.kind.isWorking, (set.kg ?? 0) > 0, (set.reps ?? 0) > 1 {
                                    Text(T("liftpage.orm", WeightUnit.current.formatWhole(LogMath.oneRepMax(kg: set.kg ?? 0, reps: set.reps ?? 0))))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .font(Brand.font(.subheadline))
                        }
                    }
                }
            }
        }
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
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("liftpage.tech.title"), systemImage: "figure.strengthtraining.functional")
                            .font(Brand.font(.headline))
                        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): nur der Video-Weg wird beschrieben.
                        Text(Features.aiPhotoCheck ? T("liftpage.tech.d", exercise.checkpoint) : T("liftpage.tech.d.video"))
                            .font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        Label(T("liftpage.tech.video"), systemImage: "video.fill").font(Brand.font(.footnote)).foregroundStyle(.secondary)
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
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("liftpage.tech.unavailable"), systemImage: "info.circle").font(Brand.font(.headline))
                    Text(T("liftpage.tech.available", Exercise.allCases.map(\.title).joined(separator: ", ")))
                        .font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private func lastCheck(_ last: TechniqueCheck, exercise: Exercise) -> some View {
        let analysis = last.analysis
        let results = angleResults(last, exercise: exercise)
        SectionHeader(T("liftpage.tech.last"), trailing: last.date.relativeNamed)
        if let data = last.photo, let image = UIImage(data: data) {
            ZStack(alignment: .topLeading) {
                PoseOverlayImage(image: image, pose: last.pose, results: results)
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                SmallChip(text: last.source == "video" ? T("liftpage.tech.source.video") : T("liftpage.tech.source.photo"),
                          systemImage: last.source == "video" ? "video.fill" : "camera.fill")
                    .padding(10)
            }
            .frame(maxWidth: .infinity)
            .background(Color(white: 0.08))
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        }
        if last.source == VideoHonesty.videoSource {
            // Grenze der Video-Prüfung direkt unter dem Bild, vor den Winkeln (Freigabe vierte Runde, Foto `7d`).
            Label(T("video.limits"), systemImage: "info.circle")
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
                    FaultCountBadge(count: 0, size: 40)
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
            SmallChip(text: T("liftpage.tech.conf.video"), systemImage: "ruler", highlighted: false)
        } else if let analysis {
            SmallChip(text: confidenceText(analysis.confidence), systemImage: "eye", highlighted: false)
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
            Card {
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
                Text(title).font(Brand.font(.subheadline))
                if let date {
                    Text(date.text(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(value).font(Brand.font(.headline)).monospacedDigit()
        }
        .padding(.vertical, 10)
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
