import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: fünf Reiter wie beim Leitbild (Heute · Bibel · Pläne · Entdecken · Ich).
/// Eigene Leiste, weil `TabShell` des Kerns immer einen Kamera-Knopf hat (Wunsch an den Kern in APP.md).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var nav = AppNav()
    @AppStorage("bibel.appearance") private var appearance = 0
    @MainActor private static var didSeed = false

    private struct TabItem: Identifiable {
        let id: String
        let titleKey: String
        let symbol: String
        let selectedSymbol: String
    }

    private let items = [
        TabItem(id: "today", titleKey: "tab.today", symbol: "sun.max", selectedSymbol: "sun.max.fill"),
        TabItem(id: "bible", titleKey: "tab.bible", symbol: "book", selectedSymbol: "book.fill"),
        TabItem(id: "plans", titleKey: "tab.plans", symbol: "calendar", selectedSymbol: "calendar"),
        TabItem(id: "discover", titleKey: "tab.discover", symbol: "safari", selectedSymbol: "safari.fill"),
        TabItem(id: "me", titleKey: "tab.me", symbol: "person", selectedSymbol: "person.fill")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch nav.tab {
                case "bible": ReaderView()
                case "plans": PlansView()
                case "discover": DiscoverView()
                case "me": ProfileView()
                default: TodayView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bar
        }
        .environment(nav)
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .badgeCelebration(store: badges)
        .reviewPrompt(core: core, isBusy: false)
        .onAppear {
            seedForScreenshots()
            Achievements.evaluate(context: context, badges: badges)
            Task { await ReminderPlanner.refresh() }
        }
    }

    /// Flache Leiste mit Strich über dem aktiven Platz (Entwurf Leiste-B1).
    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = nav.tab == item.id
                Button {
                    if !on { Haptics.tick() }
                    nav.tab = item.id
                } label: {
                    VStack(spacing: 4) {
                        Rectangle().fill(on ? Palette.accent : Color.clear).frame(width: 36, height: 2)
                        Image(systemName: on ? item.selectedSymbol : item.symbol)
                            .font(.system(size: 20, weight: .regular))
                            .frame(height: 24)
                        Text(T(item.titleKey)).font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(on ? Palette.accent : Palette.muted)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(item.titleKey))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.bottom, 2)
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plans`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { nav.tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: context)
        nav.reader = ChapterRef(book: "JHN", chapter: 3)
    }
}

/// Beispieldaten für Bildschirmfotos und den ersten Eindruck im Simulator.
enum DemoData {
    @MainActor
    static func seed(into context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []
        guard existing.isEmpty else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        func daysAgo(_ n: Int) -> Date { cal.date(byAdding: .day, value: -n, to: today) ?? today }

        let psalms = PlanEnrollment(planID: "psalmen30", startDate: daysAgo(4))
        psalms.completedDays = [0, 1, 2, 3]
        let john = PlanEnrollment(planID: "johannes21", startDate: daysAgo(12))
        john.completedDays = Array(0..<12)
        let year = PlanEnrollment(planID: "bibel365", startDate: daysAgo(42))
        year.completedDays = Array(0..<40)
        [psalms, john, year].forEach { context.insert($0) }

        for n in 0..<6 { context.insert(ReadingDay(day: daysAgo(n))) }

        let m14 = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 14)); m14.colorIndex = 0
        let m16 = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16)); m16.colorIndex = 1; m16.bookmarked = true
        let m17 = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 17)); m17.note = T("demo.note")
        let m23 = VerseMark(ref: VerseRef(book: "PSA", chapter: 23, verse: 1)); m23.colorIndex = 2
        [m14, m16, m17, m23].forEach { context.insert($0) }

        context.insert(Prayer(text: T("demo.prayer")))
        Prefs.setLastChapter(ChapterRef(book: "JHN", chapter: 3))
    }
}

/// Tägliche Erinnerung zum Lesen (nur lokal auf dem iPhone).
enum ReminderPlanner {
    static let id = "bibel.daily"

    static func refresh() async {
        let d = UserDefaults.standard
        guard d.bool(forKey: Prefs.reminderOnKey) else {
            Reminders.cancel([id])
            return
        }
        var allowed = await Reminders.isAuthorized()
        if !allowed { allowed = await Reminders.requestPermission() }
        guard allowed else { return }
        let hour = d.object(forKey: Prefs.reminderHourKey) as? Int ?? 7
        let minute = d.object(forKey: Prefs.reminderMinuteKey) as? Int ?? 0
        await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: T("reminder.title"), body: T("reminder.body"))
    }
}
