import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Die vier Reiter Heute · Kalender · Verlauf · Ich mit eigener Leiste über die ganze Breite. Eigene Leiste statt der des
/// Kerns, weil ihre Zeichen dieselben sind wie auf den Seiten: Blüte, Kalenderblatt, drei Stiele, Person. Eingetragen wird
/// über den Knopf auf „Heute“ und im Kalender.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var entryDay: EntryDay?

    struct EntryDay: Identifiable, Equatable {
        let day: Date
        var id: Date { day }
    }

    /// Ändert sich etwas davon, werden die Mitteilungen neu geplant.
    private var reminders: ReminderPlan.Request {
        ReminderPlan.Request(plan: store.plan, settings: store.settings, forecast: store.forecast(Diary.periodSpans(logs)),
                             showsFertile: store.showsFertile(logs), language: AppLanguageChoice.resolvedCode,
                             allowed: store.notificationsAllowed, today: store.today)
    }

    var body: some View {
        @Bindable var store = store
        let showsBar = !store.deepTabs.contains(store.tab)
        ZStack(alignment: .bottom) {
            TabView(selection: $store.tab) {
                page("today", bar: showsBar) { TodayView { entryDay = EntryDay(day: $0) } }
                page("calendar", bar: showsBar) { CalendarView { entryDay = EntryDay(day: $0) } }
                page("history", bar: showsBar) { HistoryView() }
                page("me", bar: showsBar) { MeView() }
            }
            if showsBar { TabBar(selection: $store.tab) }
        }
        .appBackground()
        // Akzent-Schrift der Systemteile in der dunkleren Text-Koralle (mindestens 4,5:1 auf dem Grund).
        .tint(Palette.coralText)
        .badgeCelebration(store: badges)
        .sheet(item: $entryDay) { entry in
            EntryView(day: entry.day) { entryDay = nil }
        }
        .fullScreenCover(isPresented: $store.showsPaywall) {
            CyclePaywall { store.showsPaywall = false }
        }
        .onAppear {
            if let start = UserDefaults.standard.string(forKey: "startTab") { store.tab = start }
            DemoData.seedIfRequested(context: context, store: store)
            store.refreshDay(in: context)
            if UserDefaults.standard.string(forKey: "shotOpen") == "entry" { entryDay = EntryDay(day: store.today) }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            store.refreshDay(in: context)
            Task { await store.refreshPermission() }
        }
        .onReceive(Self.dayChanges) { _ in store.refreshDay(in: context) }
        .task { await store.refreshPermission() }
        .task(id: reminders) { await ReminderPlan.schedule(reminders) }
        .reviewPrompt(core: core, isBusy: entryDay != nil || store.showsPaywall)
        .limitsLargestType()
    }

    /// Eine Seite mit Platz für die Leiste, damit das Ende jeder Liste erreichbar bleibt.
    private func page<Content: View>(_ id: String, bar: Bool, @ViewBuilder content: () -> Content) -> some View {
        content()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: bar ? TabBar.height : 0).allowsHitTesting(false)
            }
            .tag(id)
            .toolbar(.hidden, for: .tabBar)
    }

    /// Mitternacht, gestellte Uhr oder neue Zeitzone, während die App offen ist.
    private static let dayChanges = NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
        .merge(with: NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification),
               NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange))
        .receive(on: DispatchQueue.main)
}

/// Menüleiste: Zeichen und Wort, aktiv in Tinte und halbfett.
struct TabBar: View {
    @Binding var selection: String
    static let height: CGFloat = 58

    private var tabs: [(id: String, title: String)] {
        [("today", T("tab.today")), ("calendar", T("tab.calendar")), ("history", T("tab.history")), ("me", T("tab.me"))]
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.id) { tab in item(tab.id, tab.title) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 7)
        .frame(height: Self.height, alignment: .top)
        .background { Palette.bg.ignoresSafeArea(edges: .bottom) }
        .ruled()
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func item(_ id: String, _ title: String) -> some View {
        let isOn = selection == id
        let color = isOn ? Palette.ink : Palette.mute
        return Button {
            guard !isOn else { return }
            selection = id
            Haptics.tick()
        } label: {
            VStack(spacing: 3) {
                TabGlyph(tab: id, color: color)
                Text(title)
                    .font(.system(size: 13, weight: isOn ? .semibold : .medium))
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
        // Die Schrift der Leiste bleibt klein wie bei Apple; langes Drücken zeigt sie groß.
        .accessibilityShowsLargeContentViewer {
            TabGlyph(tab: id, color: color)
            Text(title)
        }
    }
}
