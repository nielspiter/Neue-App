import SwiftUI
import SwiftData
import PhotoCore

/// Heute (wie Leitbild): Fortschrittskarte, Größe der Woche, „Diese Woche“, Schnell-Kacheln, Folsäure/Jod, Koffein, letzte Prüfungen.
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
                    if let due {
                        let info = WeekInfo.info(for: Pregnancy.progress(due: due).week)
                        SizeCard(info: info)
                        thisWeek(info)
                    }
                    quickTiles
                    supplementCard
                    caffeineCard
                    if !checks.isEmpty { recentCard }
                    scanCard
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

    /// Fortschrittskarte (Entwurf Start-A1): SSW groß, Drittel, „noch x Tage“, Balken mit Woche 4 · % geschafft · Termin.
    private var weekHeader: some View {
        Card {
            if let due {
                let progress = Pregnancy.progress(due: due)
                let left = max(Pregnancy.daysUntilDue(due), 0)
                let fraction = Double(min(progress.week * 7 + progress.day, 280)) / 280
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Pregnancy.label(week: progress.week, day: progress.day))
                                .font(.system(size: 32, weight: .heavy, design: theme.fontDesign))
                                .monospacedDigit()
                            Text(T("home.trimester.long", Pregnancy.trimester(week: progress.week)))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        Text(T("home.daysleft", left))
                            .font(theme.font(.footnote, weight: .bold))
                            .foregroundStyle(theme.accent)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(theme.accent.opacity(0.12), in: Capsule())
                    }
                    ProgressView(value: fraction)
                        .tint(theme.accent)
                        .accessibilityLabel(T("home.progress.a11y"))
                    HStack {
                        Text(T("week.title", 4))
                        Spacer()
                        Text(T("home.percent", Int((fraction * 100).rounded())))
                        Spacer()
                        Button(T("home.duedate", due.formatted(.dateTime.day().month(.wide))), action: onShowProfile)
                            .accessibilityHint(T("home.editdue"))
                    }
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                }
            } else {
                VStack(spacing: 8) {
                    Text(T("home.nodue.title")).font(theme.heading(.title2))
                    Button(T("home.nodue.button"), action: onShowProfile)
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func thisWeek(_ info: WeekInfo) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.thisweek")).font(theme.heading(.headline))
                Label { Text(info.baby) } icon: { Image(systemName: "heart.fill").foregroundStyle(theme.accent) }
                    .font(theme.font(.subheadline))
                Label { Text(info.you) } icon: { Image(systemName: "person.fill").foregroundStyle(theme.accent) }
                    .font(theme.font(.subheadline))
                Label { Text(info.tip) } icon: { Image(systemName: "lightbulb.fill").foregroundStyle(theme.accentSecondary) }
                    .font(theme.font(.subheadline))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Schnell-Kacheln (wie Leitbild: Werkzeuge direkt auf der Startseite)

    private var quickTiles: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            quick(T("tool.kicks"), "shoeprints.fill") { KickCounterView() }
            quick(T("tool.contractions"), "stopwatch") { ContractionTimerView() }
            quick(T("tool.measure"), "scalemass") { MeasureView(kind: .weight) }
            quick(T("tool.appointments"), "calendar") { AppointmentsView() }
        }
    }

    private func quick<Destination: View>(_ title: String, _ symbol: String, @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 10) {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold)).foregroundStyle(theme.accent)
                    .frame(width: 36, height: 36)
                    .background(theme.accent.opacity(0.12), in: Circle())
                Text(title).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                    .lineLimit(2).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(minHeight: 60)
            .background(theme.accent.opacity(0.06), in: RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius * 0.7, style: .continuous).stroke(theme.accent.opacity(0.18)))
        }
        .buttonStyle(.plain)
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
                // Das Foto startet nur der runde Knopf in der Menüleiste (kein doppelter Hauptknopf).
                Button(action: onShowLexicon) {
                    Label(T("home.lexicon.button"), systemImage: "magnifyingglass")
                }
                .buttonStyle(.secondary)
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
