import SwiftUI
import SwiftData
import PhotoCore

/// Werkzeuge: „Jetzt“ als vier große Tasten mit dem Stand von heute, der Rest als Liste.
struct ToolsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @Environment(DayClock.self) private var day
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var owned: Set<Tool> = []
    @State private var path = ScreenshotSupport.startPath(in: Tool.allCases.filter { !FoodView.tools.contains($0) })
    let onScan: () -> Void
    let onOpenCheck: (FoodCheck) -> Void

    struct ToolGroup: Identifiable {
        let id: String
        let tools: [Tool]
    }

    static let nowID = "tools.group.now"
    static let groups: [ToolGroup] = [
        ToolGroup(id: nowID, tools: [.kicks, .contractions, .caffeine, .supplement]),
        ToolGroup(id: "tools.group.health", tools: [.appointments, .care, .measure, .symptoms, .report]),
        ToolGroup(id: "tools.group.prepare", tools: [.bag, .plan, .names, .bump])
    ]

    /// Kurz vor der Geburt steht der Wehen-Timer ganz oben.
    static func ordered(_ tools: [Tool], week: Int?) -> [Tool] {
        guard Tool.putsContractionsFirst(week: week), tools.contains(.contractions) else { return tools }
        return [.contractions] + tools.filter { $0 != .contractions }
    }

    private var progress: (week: Int, day: Int)? {
        CalendarDay.date(dueDay).map { date in
            let found = Pregnancy.progress(due: date, now: day.now)
            return (week: found.week, day: found.day)
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                list
                    .padding(.horizontal, Pass.side)
                    .padding(.top, 1).padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            // Unter der Uhr läuft nichts durch.
            .clipped()
            .background(Pass.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.tools"))
            .navigationDestination(for: Tool.self) { ToolDestination(tool: $0, onScan: onScan, onOpenCheck: onOpenCheck) }
            .onAppear { owned = Set(Tool.allCases.filter { ToolStatus.hasOwnEntries($0, context: context) }) }
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("tab.tools")).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            ForEach(Self.groups) { group in
                Text(T(group.id)).font(Pass.body(14, bold: true, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 20).padding(.bottom, 2)
                if group.id == Self.nowID { tiles(group.tools) } else { ForEach(group.tools) { row($0) } }
            }
            Text(T("tools.footer")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tiles(_ tools: [Tool]) -> some View {
        let count: Int = typeSize.isAccessibilitySize ? 1 : 2
        let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: count)
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(Self.ordered(tools, week: progress?.week)) { ToolTile(tool: $0) }
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private func row(_ tool: Tool) -> some View {
        if Tool.isLocked(tool, hasAccess: core.purchases.hasAccess, hasOwnEntries: owned.contains(tool)) {
            Button { core.isPaywallPresented = true } label: { ToolRow(tool: tool, locked: true) }.buttonStyle(.plain)
        } else {
            NavigationLink(value: tool) { ToolRow(tool: tool) }.buttonStyle(.plain)
        }
    }
}

/// Bericht ansehen und teilen.
struct ReportView: View {
    @Query private var values: [HealthValue]
    @Query private var kicks: [KickSession]
    @Query private var contractions: [Contraction]
    @Query private var symptoms: [SymptomLog]
    @Query private var appointments: [Appointment]
    @State private var url: URL?
    @State private var failed = false

    private var input: ReportBuilder.Input {
        ReportBuilder.Input(due: Pregnancy.storedDue, values: values, kicks: kicks, contractions: contractions, symptoms: symptoms, appointments: appointments)
    }

    var body: some View {
        List {
            // Ohne PDF fehlt oben der Knopf zum Teilen: Das steht dann da.
            if failed {
                Section {
                    Text(T("report.failed")).font(Pass.body(15)).foregroundStyle(Pass.ink)
                    Button(CoreText.current("common.retry"), action: make).foregroundStyle(Pass.ink)
                }
            }
            Section {
                ForEach(Array(ReportBuilder.lines(input).enumerated()), id: \.offset) { _, line in
                    Text(line.text)
                        .font(line.title ? Pass.head(17, relativeTo: .headline) : Pass.body(15, relativeTo: .subheadline))
                        .foregroundStyle(Pass.ink)
                }
            } footer: {
                Text(T("report.footer"))
            }
        }
        .passBackground()
        .navigationTitle(T("tool.report"))
        .toolbar {
            if let url {
                ShareLink(item: url) { Label(T("common.share"), systemImage: "square.and.arrow.up") }
            }
        }
        .task { make() }
    }

    private func make() {
        url = ReportBuilder.pdf(input)
        failed = url == nil
    }
}

/// Folsäure und Jod: heute abhaken, dazu die tägliche Erinnerung.
struct SupplementView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(DayClock.self) private var day
    @State private var tick = 0

    var body: some View {
        let _ = tick
        let taken = SupplementLog.isTaken(on: day.now)
        let streak = SupplementLog.streak(now: day.now)
        List {
            Section {
                Button {
                    // Derselbe Tag wie in der Anzeige, auch kurz nach Mitternacht.
                    SupplementLog.toggle(on: day.now)
                    tick += 1
                    Haptics.tick()
                    Achievements.evaluate(context: context, badges: badges)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: taken ? "checkmark.circle.fill" : "circle").font(.system(size: 30)).foregroundStyle(Pass.ink)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(taken ? T("home.supplement.done") : T("home.supplement.mark")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                            if streak.current > 1 { Text(T("home.supplement.streak", streak.current)).font(Pass.caption).foregroundStyle(Pass.mute) }
                        }
                    }
                    .frame(minHeight: 52)
                }
                .accessibilityAddTraits(taken ? .isSelected : [])
                .accessibilityHint(taken ? T("home.supplement.undo") : "")
            } footer: {
                Text(T("profile.reminder.footer"))
            }
            Section { SupplementReminderRows() }
        }
        .passBackground()
        .navigationTitle(T("tool.supplement"))
    }
}

/// Schalter und Uhrzeit der täglichen Erinnerung. Der Schalter ist nur an, wenn wirklich eine Mitteilung geplant ist.
struct SupplementReminderRows: View {
    @AppStorage(SupplementLog.reminderKey) private var isOn = false
    @AppStorage(SupplementLog.reminderHourKey) private var hour = 8
    @Environment(DayClock.self) private var day
    @State private var denied = false

    var body: some View {
        Toggle(T("profile.reminder"), isOn: Binding(get: { isOn }, set: { set($0) }))
            .font(Pass.body(17)).foregroundStyle(Pass.ink)
            .tint(Pass.toggle)
            .frame(minHeight: 44)
            .task(id: day.now) { await check() }
        if isOn {
            HStack {
                Text(T("profile.reminder.time")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                Spacer(minLength: 8)
                Picker(T("profile.reminder.time"), selection: Binding(get: { hour }, set: { hour = $0; set(true) })) {
                    ForEach([6, 7, 8, 9, 12, 18, 20, 21], id: \.self) { hour in
                        Text(ClockText.hour(hour)).tag(hour)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .tint(Pass.mute)
            }
            .frame(minHeight: 44)
        }
        if denied { NotificationsOffHint() }
    }

    private func set(_ on: Bool) {
        guard on else {
            isOn = false
            denied = false
            Reminders.cancel([SupplementLog.reminderID])
            return
        }
        Task { denied = await !SupplementLog.schedule(hour: hour) }
    }

    /// In den iPhone-Einstellungen später ausgeschaltet: dann steht auch dieser Schalter wieder auf aus.
    private func check() async {
        guard isOn, await !OwnReminders.isScheduled(SupplementLog.reminderID) else { return }
        isOn = false
        denied = await !Reminders.isAuthorized()
    }
}

/// Mitteilungen sind verweigert: sagt es und führt zur richtigen Stelle.
struct NotificationsOffHint: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("rem.denied")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.ink)
            Button(T("rem.settings")) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            .buttonStyle(PassLinkStyle())
        }
    }
}

/// Koffein von heute: antippen zählt, Grenze 200 mg.
struct CaffeineView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CaffeineEntry.date, order: .reverse) private var entries: [CaffeineEntry]

    @Environment(DayClock.self) private var day

    private var today: Int { Caffeine.total(entries, on: day.now) }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("home.caffeine.value", today, Caffeine.dailyLimit)).font(Pass.number(40)).foregroundStyle(Pass.ink)
                        .monospacedDigit().minimumScaleFactor(0.5).lineLimit(1)
                    CaffeineBar(today: today)
                    Text(hint).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                }
                .padding(.vertical, 6)
            }
            Section {
                ForEach(Caffeine.Drink.allCases) { drink in
                    Button { add(drink) } label: {
                        HStack {
                            Text(T("drink.\(drink.rawValue)")).foregroundStyle(Pass.ink)
                            Spacer()
                            Text(T("mg.value", drink.mg)).foregroundStyle(Pass.mute).monospacedDigit()
                            Image(systemName: "plus").font(.system(size: 15, weight: .semibold)).foregroundStyle(Pass.ink)
                        }
                        .font(Pass.body(17))
                        .frame(minHeight: 44)
                    }
                    .accessibilityLabel(T("drink.add.a11y", T("drink.\(drink.rawValue)"), drink.mg))
                }
                if let last = entries.first, Calendar.current.isDate(last.date, inSameDayAs: day.now) {
                    Button(T("home.caffeine.undo")) {
                        context.delete(last)
                        context.keep()
                    }
                    .foregroundStyle(Pass.ink)
                }
            } footer: {
                Text(T("home.caffeine.source"))
            }
        }
        .passBackground()
        .navigationTitle(T("tool.caffeine"))
    }

    private var hint: String {
        if today > Caffeine.dailyLimit { return T("home.caffeine.over") }
        if today == 0 { return T("home.caffeine.none") }
        return T("home.caffeine.left", Caffeine.dailyLimit - today)
    }

    private func add(_ drink: Caffeine.Drink) {
        Haptics.tick()
        context.insert(CaffeineEntry(mg: drink.mg, kind: drink.rawValue))
        guard context.keep() else { return }
        Achievements.evaluate(context: context, badges: badges)
    }
}
