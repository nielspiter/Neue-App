import SwiftUI
import SwiftData
import PhotoCore

/// Alle Inserate, getrennt nach "im Verkauf" und "verkauft".
struct ItemsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \SaleItem.createdAt, order: .reverse) private var items: [SaleItem]
    @State private var showSold = false
    let onScan: () -> Void

    private var shown: [SaleItem] { items.filter { $0.stage.isSold == showSold } }

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    EmptyStateView(systemImage: "text.below.photo", title: T("items.empty.title"), message: T("items.empty.body"),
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
                            EmptyStateView(systemImage: showSold ? "checkmark.seal" : "text.below.photo",
                                           title: showSold ? T("items.sold.empty") : T("items.open.empty"),
                                           message: showSold ? T("items.sold.empty.body") : T("items.open.empty.body"))
                                .frame(maxHeight: .infinity)
                        } else {
                            List {
                                ForEach(shown) { item in
                                    NavigationLink { ItemDetailView(item: item) } label: { ItemRow(item: item) }
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 12))
                                }
                                .onDelete { offsets in
                                    offsets.map { shown[$0] }.forEach { item in
                                        SaleReminders.cancel(for: item)
                                        PhotoStore.delete(item.id)
                                        context.delete(item)
                                    }
                                    try? context.save()
                                }
                                Color.clear.frame(height: 72).listRowBackground(Color.clear).listRowSeparator(.hidden)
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

/// Zeile eines Inserats: Foto, Titel, Stand, Plattformen, Preis.
struct ItemRow: View {
    @Environment(\.theme) private var theme
    let item: SaleItem

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                ItemThumb(data: item.thumbnail, symbol: item.analysis?.item.symbol ?? "shippingbox.fill", size: 54)
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.title).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    StagePill(stage: item.stage)
                    if !item.posted.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(item.posted, id: \.self) { PlatformMark(platform: $0, active: !item.removed.contains($0) || item.soldOn == $0) }
                        }
                    }
                }
                Spacer(minLength: 4)
                Text(Money.format(item.stage.isSold ? item.soldPrice : item.askingPrice, currency: item.analysis?.currency ?? "EUR"))
                    .font(theme.font(.headline, weight: .bold)).monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Fertige Antworten auf typische Käufer-Nachrichten, auf Wunsch mit den Angaben eines Inserats.
struct RepliesView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \SaleItem.createdAt, order: .reverse) private var items: [SaleItem]
    @State private var selectedID: UUID?
    @State private var toast: String?

    private var open: [SaleItem] { items.filter { !$0.stage.isSold } }
    private var selected: SaleItem? { open.first { $0.id == selectedID } }

    struct ReplyGroup: Identifiable {
        let key: String
        let count: Int
        var id: String { key }
    }

    static let groups = [
        ReplyGroup(key: "available", count: 2),
        ReplyGroup(key: "haggle", count: 3),
        ReplyGroup(key: "shipping", count: 2),
        ReplyGroup(key: "pickup", count: 2),
        ReplyGroup(key: "payment", count: 2),
        ReplyGroup(key: "after", count: 2)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("replies.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if !open.isEmpty {
                        Card(padding: 14) {
                            HStack {
                                Label(T("replies.for"), systemImage: "text.below.photo").font(theme.font(.subheadline, weight: .semibold))
                                Spacer()
                                Picker(T("replies.for"), selection: $selectedID) {
                                    Text(T("replies.for.none")).tag(UUID?.none)
                                    ForEach(open) { Text($0.title).lineLimit(1).tag(UUID?.some($0.id)) }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                            }
                        }
                    }
                    safetyCard
                    ForEach(Self.groups) { group in
                        SectionHeader(T("replies.\(group.key)"))
                        ForEach(1...group.count, id: \.self) { index in
                            let key = "replies.\(group.key).\(index)"
                            CopyCard(label: T("\(key).label"), text: Planner.fill(T(key), item: selected), onCopy: { toast = T("replies.copied") })
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 96)
            }
            .screenBackground()
            .navigationTitle(T("tab.replies"))
            .toast($toast)
        }
    }

    private var safetyCard: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("safety.title"), systemImage: "lock.shield.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                ForEach(1...4, id: \.self) { index in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.shield").foregroundStyle(.orange)
                        Text(T("safety.\(index)")).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen und denen der App.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Preferences.handoverKey) private var handover = OnboardingStore.load()["handover"] ?? "both"
    @AppStorage(Preferences.toneKey) private var tone = "normal"
    @AppStorage(Preferences.remindersKey) private var reminders = true

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.handover"), selection: $handover) {
                        Text(T("q.handover.both")).tag("both")
                        Text(T("q.handover.shipping")).tag("shipping")
                        Text(T("q.handover.pickup")).tag("pickup")
                    }
                    Picker(T("profile.tone"), selection: $tone) {
                        Text(T("profile.tone.short")).tag("short")
                        Text(T("profile.tone.normal")).tag("normal")
                        Text(T("profile.tone.detailed")).tag("detailed")
                    }
                    Toggle(T("profile.reminders"), isOn: $reminders)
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
        let all = (try? context.fetch(FetchDescriptor<SaleItem>())) ?? []
        Reminders.cancel(all.map(SaleReminders.id))
        try? context.delete(model: SaleItem.self)
        try? context.save()
        PhotoStore.deleteAll()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: Preferences.handoverKey)
        UserDefaults.standard.removeObject(forKey: Preferences.toneKey)
    }
}
