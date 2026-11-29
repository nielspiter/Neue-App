import SwiftUI
import SwiftData
import PhotoCore

/// Alle Schäden: offen (dringende zuerst) und erledigt.
struct CasesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \RepairCase.createdAt, order: .reverse) private var cases: [RepairCase]
    let onScan: () -> Void
    @Binding var openCase: RepairCase?

    private var open: [RepairCase] { Ledger.sortedOpen(cases) }
    private var done: [RepairCase] { cases.filter(\.isDone) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if cases.isEmpty {
                        EmptyStateView(systemImage: "list.clipboard", title: T("cases.empty.title"), message: T("cases.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    }
                    if !open.isEmpty {
                        SectionHeader(T("cases.open"), trailing: "\(open.count)")
                        ForEach(open) { item in link(item) }
                    }
                    if !done.isEmpty {
                        SectionHeader(T("cases.done"), trailing: "\(done.count)")
                        ForEach(done) { item in link(item) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .contentMargins(.bottom, 72, for: .scrollContent)
            .screenBackground()
            .navigationTitle(T("tab.cases"))
            .navigationDestination(item: $openCase) { item in CaseDetailView(item: item) }
        }
    }

    private func link(_ item: RepairCase) -> some View {
        Button { openCase = item } label: { CaseRow(item: item) }
            .buttonStyle(.plain)
            .contextMenu {
                Button(T("cases.delete"), role: .destructive) {
                    context.delete(item)
                    try? context.save()
                }
            }
    }
}

/// Bilanz: gespart durch Selbermachen, ausgegeben, Abzeichen.
struct LedgerView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \RepairCase.createdAt, order: .reverse) private var cases: [RepairCase]
    let onScan: () -> Void

    private var summary: Ledger.Summary { Ledger.summary(of: cases) }
    private var done: [RepairCase] { cases.filter(\.isDone) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card(padding: 20) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("ledger.saved")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(T("approx.short")).font(.system(size: 30, weight: .bold, design: theme.fontDesign))
                                CountUp((summary.saved / 10).rounded() * 10, font: .system(size: 56, weight: .heavy, design: theme.fontDesign))
                                Text("€").font(.system(size: 30, weight: .bold, design: theme.fontDesign))
                            }
                            .foregroundStyle(theme.gradient)
                            Text(T("ledger.saved.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            if summary.uncertainCount > 0 {
                                Label(T("ledger.saved.uncertain", summary.uncertainCount), systemImage: "questionmark.circle")
                                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    HStack(spacing: 10) {
                        StatTile(value: "\(summary.doneCount)", label: T("ledger.fixed"), systemImage: "checkmark.seal.fill")
                        StatTile(value: "\(summary.diyDoneCount)", label: T("ledger.diy"), systemImage: "hammer.fill")
                        StatTile(value: Euro.amount(summary.spent), label: T("ledger.spent"), systemImage: "creditcard.fill")
                    }
                    if done.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(T("ledger.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                                    .buttonStyle(.primary)
                            }
                        }
                    } else {
                        SectionHeader(T("ledger.history"))
                        Card {
                            VStack(spacing: 10) {
                                ForEach(done) { item in
                                    let saved = Ledger.savings(path: item.path, isDone: true, finalCost: item.finalCost, analysis: item.analysis)
                                    HStack(alignment: .firstTextBaseline) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                                            Text((item.doneAt ?? item.createdAt).formatted(date: .abbreviated, time: .omitted))
                                                .font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing, spacing: 2) {
                                            Text(Euro.amount(item.finalCost)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                                            if item.path == .diy && item.confidence == .low {
                                                Text(T("saved.unclear")).font(.caption).foregroundStyle(.secondary)
                                            } else if saved > 0 {
                                                Text(T("ledger.row.saved", Euro.approx(saved))).font(.caption).foregroundStyle(theme.accent)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    SectionHeader(T("ledger.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .contentMargins(.bottom, 72, for: .scrollContent)
            .screenBackground()
            .navigationTitle(T("tab.ledger"))
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("handfest.reminder") private var reminder = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    let answers = OnboardingStore.load()
                    KeyValueRow(T("plan.row.housing"), value: HomeProfileView.housingText(answers), systemImage: "house.fill")
                    KeyValueRow(T("plan.row.skill"), value: HomeProfileView.skillText(answers), systemImage: "hammer.fill")
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            Task {
                                Reminders.cancel(["handfest.weekly"])
                                guard on else { return }
                                if await Reminders.requestPermission() {
                                    await Reminders.scheduleWeekly(id: "handfest.weekly", weekday: 7, hour: 10, title: "Handfest", body: T("rem.weekly"))
                                } else {
                                    reminder = false
                                }
                            }
                        }
                } header: {
                    Text(T("profile.home"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: RepairCase.self)
        try? context.save()
        badges.reset()
        reminder = false
        Reminders.cancel(["handfest.weekly"])
    }
}

/// Nach dem Fragebogen: dein Zuhause-Profil und das Sicherheits-Versprechen.
struct HomeProfileView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "house.lodge.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(theme.gradient)
                    .scaleEffect(appeared ? 1 : 0.4)
                    .padding(.top, 32)
                    .accessibilityHidden(true)
                Text(T("plan.title")).font(theme.heading(.largeTitle))
                Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        KeyValueRow(T("plan.row.housing"), value: Self.housingText(answers), systemImage: "house.fill")
                        KeyValueRow(T("plan.row.area"), value: Self.areaText(answers), systemImage: "mappin.and.ellipse")
                        KeyValueRow(T("plan.row.skill"), value: Self.skillText(answers), systemImage: "hammer.fill")
                        KeyValueRow(T("plan.row.tools"), value: Self.toolsText(answers), systemImage: "wrench.adjustable.fill")
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                TitledCard(title: T("plan.how"), systemImage: "camera.viewfinder") {
                    NumberedList(items: [T("plan.how.1"), T("plan.how.2"), T("plan.how.3")])
                }
                .opacity(appeared ? 1 : 0)
                if answers["housing"] == "rent" {
                    Label(T("plan.tenant"), systemImage: "key.fill")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Label(T("plan.safety"), systemImage: "lock.shield.fill")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 22)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
            Haptics.success()
        }
    }

    static func housingText(_ answers: OnboardingAnswers) -> String {
        let value = answers["housing"] ?? ""
        return ["rent", "own_flat", "own_house"].contains(value) ? T("q.housing.\(value)") : T("plan.unknown")
    }

    static func areaText(_ answers: OnboardingAnswers) -> String {
        let value = answers["area"] ?? ""
        return ["city", "town", "rural"].contains(value) ? T("q.area.\(value)") : T("plan.unknown")
    }

    static func skillText(_ answers: OnboardingAnswers) -> String {
        let value = answers["skill"] ?? ""
        return ["none", "some", "handy"].contains(value) ? T("q.skill.\(value)") : T("plan.unknown")
    }

    static func toolsText(_ answers: OnboardingAnswers) -> String {
        let value = answers["tools"] ?? ""
        return ["few", "basic", "workshop"].contains(value) ? T("q.tools.\(value)") : T("plan.unknown")
    }
}
