import SwiftUI
import SwiftData
import PhotoCore

/// Alle bewerteten Teile, getrennt nach "im Verkauf" und "verkauft".
struct ItemsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    @State private var showSold = false
    let onScan: () -> Void

    private var shown: [ClosetItem] { items.filter { ($0.stage == .done) == showSold } }

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    EmptyStateView(systemImage: "hanger", title: T("items.empty.title"), message: T("items.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        Picker("", selection: $showSold) {
                            Text(T("items.open")).tag(false)
                            Text(T("items.sold")).tag(true)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        if shown.isEmpty {
                            EmptyStateView(systemImage: showSold ? "banknote" : "checkmark.seal",
                                           title: showSold ? T("items.sold.empty") : T("items.open.empty"),
                                           message: showSold ? T("items.sold.empty.body") : T("items.open.empty.body"))
                                .frame(maxHeight: .infinity)
                        } else {
                            List {
                                ForEach(shown) { item in
                                    NavigationLink { SellPlanView(item: item) } label: { ItemRow(item: item) }
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 12))
                                }
                                .onDelete { offsets in
                                    offsets.map { shown[$0] }.forEach { context.delete($0) }
                                    try? context.save()
                                }
                            }
                            .listStyle(.plain)
                            .scrollContentBackground(.hidden)
                        }
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.items"))
        }
    }
}

/// Einnahmen: verdient, Sparziel, Kennzahlen, Abzeichen.
struct EarningsView: View {
    private func weekStat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(.title3, weight: .semibold)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \ClosetItem.createdAt) private var items: [ClosetItem]
    @AppStorage(Achievements.goalKey) private var goalStored: Double = 0
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    let onScan: () -> Void

    private var summary: Selling.Summary { Selling.summary(of: items) }
    private var goal: Double { goalStored > 0 ? goalStored : 100 }

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card(padding: 20) {
                        HStack(spacing: 20) {
                            ZStack {
                                ProgressRing(progress: summary.earned / goal, lineWidth: 12)
                                Text((min(summary.earned / goal, 1)).formatted(.percent.precision(.fractionLength(0))))
                                    .font(theme.font(.headline, weight: .bold)).monospacedDigit()
                            }
                            .frame(width: 92, height: 92)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("earn.earned")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                                HStack(alignment: .firstTextBaseline, spacing: 4) {
                                    // Bewegungsregel B-4: Die Zahl steht sofort, nur der Ring läuft zu seinem Wert.
                                    Text(summary.earned.formatted(.number.precision(.fractionLength(0))))
                                        .font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                                        .monospacedDigit()
                                    Text("€").font(theme.font(.title3, weight: .bold))
                                }
                                // Der Ring trägt das Violett; die Zahl selbst bleibt ruhig (Leitfaden Stufe B).
                                .foregroundStyle(.primary)
                                Text(summary.earned >= goal
                                     ? T("earn.goal.done", Money.format(goal))
                                     : T("earn.goal.left", Money.format(goal - summary.earned), Money.format(goal)))
                                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    let week = Selling.week(items)
                    Card(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("week.title")).font(theme.heading(.headline))
                            HStack(spacing: 0) {
                                weekStat("\(week.added)", T("week.added"))
                                weekStat("\(week.listed)", T("week.listed"))
                                weekStat("\(week.sold)", T("week.sold"))
                                weekStat(Money.format(week.earned), T("week.earned"))
                            }
                        }
                    }
                    // Statt Abzeichen: letzte Verkäufe mit Schätzung und erzieltem Preis (hilft beim nächsten Preis).
                    let recent = items.filter { $0.soldPrice > 0 }.sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }.prefix(5)
                    if !recent.isEmpty {
                        SectionHeader(T("recent.title"))
                        Card(padding: 12) {
                            VStack(spacing: 10) {
                                ForEach(Array(recent)) { item in
                                    HStack(spacing: 12) {
                                        ItemThumb(data: item.photo, size: 40)
                                        VStack(alignment: .leading, spacing: 2) {
                                            // Titel darf zweizeilig sein, nichts endet auf „…“ (Design-Prüfung Punkt 8, Astra 4).
                                            Text(Selling.safeTitle(of: item)).font(theme.font(.subheadline)).lineLimit(2)
                                                .fixedSize(horizontal: false, vertical: true)
                                            // Der echte Erlös zuerst und stärker, die alte Orientierung klein darunter (Astra 4).
                                            Text(T("recent.sold", Money.format(item.soldPrice)))
                                                .font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                                                .fixedSize(horizontal: false, vertical: true)
                                            if showPrice, let analysis = item.analysis {
                                                Text(T("recent.orientation", Money.range(analysis.price)))
                                                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                        }
                                        Spacer(minLength: 0)
                                        if let date = item.soldAt {
                                            Text(date.formatted(.dateTime.day().month(.abbreviated)))
                                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    // Ehrlicher Abgleich: grobe Orientierung gegen die eigenen, eingetragenen Erlöse (nur mit Preis-Orientierung an).
                    if showPrice, let accuracy = Selling.orientationAccuracy(items) {
                        AccuracyCard(accuracy: accuracy).id("accuracy")
                    }
                    // Erlös über die Zeit, erst ab zwei echten Verkäufen.
                    let curve = Selling.cumulativeEarnings(items)
                    if curve.count >= 2 {
                        EarningsCurveCard(points: curve)
                    }
                    let months = Selling.monthly(items)
                    // Eine einzelne Säule sagt nichts: erst ab zwei Monaten mit Verkäufen zeigen (Design-Prüfung Punkt 18).
                    if months.filter({ $0.sold > 0 }).count >= 2 {
                        let top = max(months.map(\.earned).max() ?? 1, 1)
                        Card(padding: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(T("months.title")).font(theme.heading(.headline))
                                HStack(alignment: .bottom, spacing: 10) {
                                    ForEach(months) { month in
                                        VStack(spacing: 6) {
                                            Text(month.earned > 0 ? Money.format(month.earned) : " ")
                                                .font(theme.font(.caption2)).monospacedDigit().foregroundStyle(.secondary)
                                                .lineLimit(1).minimumScaleFactor(0.7)
                                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                                .fill(month.earned > 0 ? theme.accent : Color.secondary.opacity(0.15))
                                                .frame(height: max(6, 90 * month.earned / top))
                                            Text(month.month.formatted(.dateTime.month(.abbreviated)))
                                                .font(theme.font(.caption2)).foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                                .frame(height: 130, alignment: .bottom)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    HStack(spacing: 10) {
                        StatTile(value: "\(summary.soldCount)", label: T("earn.sold"), systemImage: "checkmark.circle.fill")
                        StatTile(value: Money.format(summary.averageSale), label: T("earn.average"), systemImage: "divide.circle.fill")
                        StatTile(value: Selling.sumText(items.filter { !$0.stage.isSold }.compactMap { Selling.stackPrice(of: $0) }) ?? Money.format(0), label: T("earn.open"), systemImage: "hanger")
                    }
                    if summary.openCount == 0 {
                        Card {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(T("earn.more.title")).font(theme.font(.headline, weight: .bold))
                                Text(T("earn.more.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                Button(action: onScan) { Label(T("scan.button"), systemImage: "tag.fill") }
                                    .buttonStyle(.secondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.earnings"))
            .onAppear {
                // Nur für Belegbilder (`-shotScrollTo accuracy`): direkt zur Karte „Orientierung und Erlös“ mit der Kurve darunter.
                if UserDefaults.standard.string(forKey: "shotScrollTo") == "accuracy" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("accuracy", anchor: .top) }
                }
            }
            }
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Achievements.goalKey) private var goalStored: Double = 0
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @AppStorage(Selling.shippingKey) private var shippingRaw = ""
    @AppStorage("wiederwert.eveningRound") private var eveningRound = false
    /// Erinnerung an Ladenhüter: nur auf Wunsch, Standard aus.
    @AppStorage(Selling.staleReminderKey) private var staleReminder = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    // Der Schalter betrifft nur die grobe Orientierung, nie eigene Preise oder Verkäufe (Astra 4, Nr. 9).
                    Toggle(isOn: $showPrice) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("profile.showPrice"))
                            Text(T("profile.showPrice.note")).font(.footnote).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Picker(T("profile.shipping"), selection: $shippingRaw) {
                        ForEach(ShippingChoice.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    Toggle(T("profile.evening"), isOn: $eveningRound)
                        .onChange(of: eveningRound) { _, on in
                            Task {
                                if on, await Reminders.requestPermission() {
                                    await Reminders.scheduleDaily(id: "wiederwert.evening", hour: 19, minute: 0,
                                                                  title: T("evening.push.title"), body: T("evening.push.body"))
                                } else {
                                    Reminders.cancel(["wiederwert.evening"])
                                    if on { eveningRound = false }
                                }
                            }
                        }
                    Toggle(isOn: $staleReminder) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("profile.stale"))
                            Text(T("profile.stale.note")).font(.footnote).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .onChange(of: staleReminder) { _, on in
                        Task {
                            if on {
                                // Gilt für Inserate, die ab jetzt als online bestätigt werden.
                                if !(await Reminders.requestPermission()) { staleReminder = false }
                            } else {
                                // Ausschalten nimmt auch schon geplante Erinnerungen zurück.
                                let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
                                Reminders.cancel(all.map { Selling.staleReminderID(for: $0.id) })
                            }
                        }
                    }
                    Stepper(value: Binding(get: { goalStored > 0 ? goalStored : 100 }, set: { goalStored = $0 }), in: 25...5000, step: 25) {
                        HStack {
                            Text(T("profile.goal"))
                            Spacer()
                            Text(Money.format(goalStored > 0 ? goalStored : 100)).foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.selling"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: ClosetItem.self)
        try? context.save()
        badges.reset()
        goalStored = 0
    }
}
