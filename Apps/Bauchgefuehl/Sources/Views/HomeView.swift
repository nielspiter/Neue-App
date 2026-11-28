import SwiftUI
import SwiftData
import PhotoCore

/// Start: Woche, Essen prüfen, Koffein heute, Folsäure/Jod abhaken, Tipp der Woche, letzte Prüfungen, Weg durch die Drittel.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \FoodCheck.date, order: .reverse) private var checks: [FoodCheck]
    @Query(sort: \CaffeineEntry.date, order: .reverse) private var caffeine: [CaffeineEntry]
    @AppStorage(Pregnancy.dueKey) private var dueRaw: Double = 0
    @State private var supplementTick = 0

    let onScan: () -> Void
    let onShowHistory: () -> Void
    let onShowLexicon: () -> Void
    let onShowProfile: () -> Void
    let onOpen: (FoodCheck) -> Void

    private var due: Date? { dueRaw > 0 ? Date(timeIntervalSince1970: dueRaw) : nil }
    private var caffeineToday: Int { Caffeine.total(caffeine) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    weekHeader
                    scanCard
                    caffeineCard
                    supplementCard
                    tipCard
                    if !checks.isEmpty { recentCard }
                    roadmap
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.home"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Woche

    private var weekHeader: some View {
        VStack(spacing: 6) {
            if let due {
                let progress = Pregnancy.progress(due: due)
                let left = max(Pregnancy.daysUntilDue(due), 0)
                Text(Pregnancy.label(week: progress.week, day: progress.day))
                    .font(.system(size: 44, weight: .bold, design: theme.fontDesign))
                    .foregroundStyle(theme.gradient)
                Text(T("home.trimester", Pregnancy.trimester(week: progress.week), left))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                ProgressView(value: Double(min(progress.week * 7 + progress.day, 280)), total: 280)
                    .tint(theme.accent)
                    .padding(.horizontal, 30)
                    .padding(.top, 4)
                    .accessibilityLabel(T("home.progress.a11y"))
            } else {
                Text(T("home.nodue.title")).font(theme.heading(.title2))
                Button(T("home.nodue.button"), action: onShowProfile)
                    .font(theme.font(.subheadline, weight: .semibold))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }

    // MARK: Prüfen

    private var scanCard: some View {
        Card {
            VStack(alignment: .center, spacing: 12) {
                HStack(spacing: 10) {
                    TrafficLight(verdict: .ok, size: 14)
                    Text(T("home.scan.title")).font(theme.heading(.title3))
                }
                Text(T("home.scan.body"))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button(action: onScan) {
                    Label(T("home.scan.button"), systemImage: "camera.fill")
                }
                .buttonStyle(.primary)
                Button(T("home.lexicon.button"), action: onShowLexicon)
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: Koffein

    private var caffeineCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Label(T("home.caffeine.title"), systemImage: "cup.and.saucer.fill")
                        .font(theme.heading(.headline))
                    Spacer()
                    Text(T("home.caffeine.value", caffeineToday, Caffeine.dailyLimit))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(caffeineToday > Caffeine.dailyLimit ? Verdict.avoid.color : .primary)
                }
                CaffeineBar(today: caffeineToday)
                Text(caffeineHint)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                Text(T("home.caffeine.source"))
                    .font(theme.font(.caption2))
                    .foregroundStyle(.tertiary)
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(Caffeine.Drink.allCases) { drink in
                            Button { add(drink) } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: drink.symbol).font(.title3)
                                    Text(T("drink.\(drink.rawValue)")).font(theme.font(.caption, weight: .semibold)).lineLimit(1)
                                    Text(T("mg.value", drink.mg)).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                }
                                .frame(width: 86, height: 78)
                                .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("drink.add.a11y", T("drink.\(drink.rawValue)"), drink.mg))
                        }
                    }
                }
                .scrollIndicators(.hidden)
                if let last = caffeine.first, Calendar.current.isDateInToday(last.date) {
                    Button(T("home.caffeine.undo"), systemImage: "arrow.uturn.backward") {
                        context.delete(last)
                        try? context.save()
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                }
            }
        }
    }

    private var caffeineHint: String {
        if caffeineToday > Caffeine.dailyLimit { return T("home.caffeine.over") }
        if caffeineToday == 0 { return T("home.caffeine.none") }
        return T("home.caffeine.left", Caffeine.dailyLimit - caffeineToday)
    }

    private func add(_ drink: Caffeine.Drink) {
        Haptics.tick()
        context.insert(CaffeineEntry(mg: drink.mg, kind: drink.rawValue))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    // MARK: Folsäure und Jod

    private var supplementCard: some View {
        let _ = supplementTick
        let taken = SupplementLog.isTaken()
        let streak = SupplementLog.streak()
        return Card {
            HStack(spacing: 14) {
                Button {
                    SupplementLog.toggle()
                    supplementTick += 1
                    Haptics.tick()
                    Achievements.evaluate(context: context, badges: badges)
                } label: {
                    Image(systemName: taken ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 40))
                        .foregroundStyle(taken ? Verdict.ok.color : theme.accent)
                }
                .accessibilityLabel(taken ? T("home.supplement.undo") : T("home.supplement.mark"))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("home.supplement.title")).font(theme.heading(.headline))
                    Text(taken ? T("home.supplement.done") : T("home.supplement.open"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                    if streak.current > 1 {
                        Text(T("home.supplement.streak", streak.current))
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(theme.accent)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }

    // MARK: Tipp

    private var tipCard: some View {
        let week = due.map { Pregnancy.progress(due: $0).week } ?? 12
        let trimester = Pregnancy.trimester(week: week)
        let index = week % 3 + 1
        return Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("home.tip.title"), systemImage: "lightbulb.fill")
                    .font(theme.heading(.headline))
                    .foregroundStyle(theme.accent)
                Text(T("tip.t\(trimester).\(index)"))
                    .font(theme.font(.subheadline))
            }
        }
    }

    // MARK: Zuletzt geprüft

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.recent"), trailing: nil)
            Card(padding: 6) {
                VStack(spacing: 0) {
                    ForEach(Array(checks.prefix(3).enumerated()), id: \.element.id) { index, check in
                        Button { onOpen(check) } label: {
                            HStack(spacing: 12) {
                                VerdictDot(verdict: check.verdict, size: 30)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(check.dishName.isEmpty ? T("history.unnamed") : check.dishName)
                                        .font(theme.font(.body, weight: .semibold))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Text(check.date.formatted(.relative(presentation: .named)))
                                        .font(theme.font(.caption))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                VerdictTag(verdict: check.verdict)
                            }
                            .padding(10)
                        }
                        .buttonStyle(.plain)
                        if index < min(checks.count, 3) - 1 { Divider().padding(.leading, 52) }
                    }
                }
            }
            Button(T("home.recent.all"), action: onShowHistory)
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    // MARK: Weg durch die Drittel

    private var roadmap: some View {
        let week = due.map { Pregnancy.progress(due: $0).week }
        let current = week.map { Pregnancy.trimester(week: $0) } ?? 1
        func state(_ trimester: Int) -> RoadmapStep.Status {
            trimester < current ? .done : (trimester == current ? .current : .upcoming)
        }
        let steps: [RoadmapStep] = [1, 2, 3].map { trimester in
            RoadmapStep(
                id: "t\(trimester)", title: T("road.t\(trimester)"), detail: T("road.t\(trimester).d"), state: state(trimester),
                actionTitle: trimester == current ? T("road.action") : nil,
                action: trimester == current ? onShowLexicon : nil
            )
        } + [RoadmapStep(id: "after", title: T("road.after"), detail: T("road.after.d"), state: .upcoming)]
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("road.title"), trailing: nil)
            RoadmapView(steps: steps)
        }
    }
}
