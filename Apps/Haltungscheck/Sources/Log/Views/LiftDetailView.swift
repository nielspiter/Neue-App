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

    enum Page: String, CaseIterable, Identifiable {
        case overview, history, technique, records
        var id: String { rawValue }
        var title: String { T("liftpage.\(rawValue)") }
    }

    @State private var page: Page = .overview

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
    }

    // MARK: Übersicht

    @ViewBuilder
    private var overview: some View {
        let points = LogMath.bestPerWorkout(liftID: liftID, in: workouts)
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
                    Text(lift.measure == .weightReps ? T("liftpage.chart.kg") : T("liftpage.chart.reps"))
                        .font(theme.font(.headline))
                    Chart(Array(points.enumerated()), id: \.offset) { _, point in
                        let y = lift.measure == .weightReps ? point.kg : Double(point.reps)
                        LineMark(x: .value(T("detail.date"), point.date), y: .value(T("set.col.kg"), y))
                            .foregroundStyle(theme.accent)
                        PointMark(x: .value(T("detail.date"), point.date), y: .value(T("set.col.kg"), y))
                            .foregroundStyle(theme.accent)
                    }
                    .frame(height: 180)
                    .accessibilityLabel(T("liftpage.chart.a11y", points.count))
                    if let last = points.last {
                        Text(T("liftpage.last", last.date.formatted(date: .abbreviated, time: .omitted), LogMath.kg(last.kg), last.reps))
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        if lift.technique != nil {
            Button { page = .technique } label: {
                Label(T("liftpage.technique.hint"), systemImage: "figure.strengthtraining.functional")
            }
            .buttonStyle(.secondary)
        }
    }

    // MARK: Verlauf

    @ViewBuilder
    private var history: some View {
        if mine.isEmpty {
            Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
        }
        ForEach(mine) { workout in
            if let entry = workout.entries.first(where: { $0.liftID == liftID }) {
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(workout.title).font(theme.font(.headline))
                            Spacer()
                            Text(workout.start.formatted(date: .abbreviated, time: .omitted))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                        ForEach(Array(entry.doneSets.enumerated()), id: \.element.id) { index, set in
                            HStack {
                                Text(set.kind.short ?? "\(index + 1)").foregroundStyle(.secondary).frame(width: 24, alignment: .leading)
                                Text(SetText.short(set, measure: lift.measure)).monospacedDigit()
                                Spacer()
                                if set.kind.isWorking, (set.kg ?? 0) > 0, (set.reps ?? 0) > 1 {
                                    Text(T("liftpage.orm", LogMath.kg(LogMath.oneRepMax(kg: set.kg ?? 0, reps: set.reps ?? 0).rounded())))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .font(theme.font(.subheadline))
                        }
                    }
                }
            }
        }
    }

    // MARK: Technik

    @ViewBuilder
    private var technique: some View {
        if let exercise = lift.technique {
            let mineChecks = checks.filter { $0.exercise == exercise.rawValue }
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("liftpage.tech.title"), systemImage: "figure.strengthtraining.functional")
                        .font(theme.font(.headline))
                    Text(T("liftpage.tech.d", exercise.checkpoint)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Label(T("liftpage.tech.video"), systemImage: "video.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    Button {
                        onBeforeTechnique?()
                        launcher.check(exercise)
                    } label: {
                        Label(T("liftpage.tech.cta"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                }
            }
            if let last = mineChecks.first {
                SectionHeader(T("liftpage.tech.last"), trailing: last.date.formatted(.relative(presentation: .named)))
                Card {
                    HStack(spacing: 12) {
                        FaultCountBadge(count: last.faultCount, size: 44)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(last.faultCount == 0 ? T("liftpage.tech.none") : T("liftpage.tech.faults", last.faultCount))
                                .font(theme.font(.headline))
                            if let first = last.analysis?.sortedFaults.first {
                                Text(T("liftpage.tech.first", first.title)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            }
                            Text(T("liftpage.tech.recheck")).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                if mineChecks.count > 1 {
                    Text(T("liftpage.tech.count", mineChecks.count)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            MedicalDisclaimer(text: T("disclaimer"))
        } else {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("liftpage.tech.unavailable"), systemImage: "info.circle").font(theme.font(.headline))
                    Text(T("liftpage.tech.available", Exercise.allCases.map(\.title).joined(separator: ", ")))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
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
                        recordRow(T("record.kind.heaviest"), T("volume.kg", LogMath.kg(r.heaviest)), r.heaviestDate)
                        Divider()
                        recordRow(T("record.kind.orm"), T("volume.kg", LogMath.kg(r.bestOneRepMax.rounded())), r.bestOneRepMaxDate)
                        Divider()
                    }
                    recordRow(lift.measure == .time ? T("record.kind.time") : T("record.kind.reps"),
                              lift.measure == .time ? T("set.text.time", r.mostReps) : "\(r.mostReps)", r.mostRepsDate)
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
                Text(title).font(theme.font(.subheadline))
                if let date {
                    Text(date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text(value).font(theme.font(.headline)).monospacedDigit()
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}
