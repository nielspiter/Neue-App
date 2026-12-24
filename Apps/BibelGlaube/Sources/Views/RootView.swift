import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Hauptbereich: fünf Reiter wie beim Leitbild (Heute · Bibel · Pläne · Entdecken · Ich).
/// Eigene Leiste „Lesebändchen“ (Entwurf Menüleiste, Empfehlung): über dem aktiven Platz hängt ein Band wie das
/// Lesebändchen einer Bibel; darüber auf „Entdecken“ die Zeile „Weiterlesen“. Beim Lesen blendet sich beides aus (Entwurf „Leiste im Text“).
/// Eigene Leiste, weil `TabShell` des Kerns immer einen Kamera-Knopf hat (Wunsch an den Kern in APP.md).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var nav = AppNav()
    @AppStorage("bibel.appearance") private var appearance = 0
    @State private var showPlus = false
    @MainActor private static var didSeed = false

    private struct TabItem: Identifiable {
        let id: String
        let titleKey: String
        let symbol: String
    }

    private let items = [
        TabItem(id: "today", titleKey: "tab.today", symbol: "sun.max"),
        TabItem(id: "bible", titleKey: "tab.bible", symbol: "book"),
        TabItem(id: "plans", titleKey: "tab.plans", symbol: "checklist"),
        TabItem(id: "discover", titleKey: "tab.discover", symbol: "safari"),
        TabItem(id: "me", titleKey: "tab.me", symbol: "person")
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
            if nav.tab != "bible" {
                // Nur wo kein eigener Hauptknopf zum Lesen steht (Design-Aufgaben D2 und D4).
                if nav.tab == "discover" { continueRow }
                bar
            }
        }
        .environment(nav)
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .plusPage($showPlus)
        .badgeCelebration(store: badges)
        .reviewPrompt(core: core, isBusy: nav.isCelebrating)
        .onAppear {
            Upgrade.run(in: context)
            seedForScreenshots()
            Achievements.evaluate(context: context, badges: badges)
            Task { await ReminderPlanner.refresh() }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            nav.refreshToday()
            // Mitteilungen könnten in den iPhone-Einstellungen inzwischen erlaubt oder verboten worden sein.
            Task { await ReminderPlanner.refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            nav.refreshToday()
        }
    }

    /// „Weiterlesen“: mit einem Tipp an die letzte Stelle.
    private var continueRow: some View {
        Button { nav.open(nav.reader) } label: {
            HStack(spacing: 10) {
                Image(systemName: "book").foregroundStyle(Palette.accent).accessibilityHidden(true)
                Text(T("today.continue")).font(.subheadline.weight(.bold)).foregroundStyle(Palette.ink)
                Text(nav.reader.label).font(.subheadline).foregroundStyle(Palette.muted).lineLimit(1)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.ink)
                    .accessibilityHidden(true)
            }
            .barSize()
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Palette.tint)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Fünf Plätze; über dem aktiven hängt das Lesebändchen in Indigo, die Beschriftung wird kräftig.
    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = nav.tab == item.id
                Button {
                    if !on { Haptics.tick() }
                    nav.go(item.id)
                } label: {
                    VStack(spacing: 3) {
                        if on {
                            Ribbon()
                                .fill(Palette.accent)
                                .frame(width: 16, height: 22)
                                .padding(.bottom, 4)
                        } else {
                            Image(systemName: item.symbol)
                                .font(.system(size: 21, weight: .regular))
                                .frame(height: 24)
                                .padding(.top, 12)
                                .foregroundStyle(Palette.muted)
                        }
                        Text(T(item.titleKey))
                            .font(.footnote.weight(on ? .heavy : .medium))
                            .foregroundStyle(on ? Palette.ink : Palette.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 3)
                    }
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(item.titleKey))
                // Wie die Leiste von iOS: wächst nicht mit, sondern zeigt den Namen beim langen Drücken groß.
                .accessibilityShowsLargeContentViewer { Label(T(item.titleKey), systemImage: item.symbol) }
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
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
        // `-startTab discover -showPrayers YES`: die Gebetsliste, wie über „Heute“ geöffnet.
        if ShotArgs.once("showPrayers") { nav.openPrayers() }
        // `-shotReminderBlocked YES`: Zustand nach einem Nein zu Mitteilungen; sonst sauberer Anfang für jedes Bild.
        defaults.set(false, forKey: Prefs.reminderOnKey)
        defaults.set(defaults.bool(forKey: "shotReminderBlocked"), forKey: Prefs.reminderBlockedKey)
        // `-shotDeleted YES`: dieselben Beispieldaten, danach „Alle Daten löschen“ (Bild vom leeren Zustand).
        if defaults.bool(forKey: "shotDeleted") {
            AppReset.deleteEverything(in: context)
            badges.reset()
            nav.forgetPlace()
        }
        if ShotArgs.once("showPlus") { showPlus = true }
    }
}

/// Nur für automatische Bildschirmfotos: zusätzliche Startargumente wie `-showPicker YES`, `-showDayDone YES`,
/// `-showSettings YES` wirken nur zusammen mit `-seedDemo YES` und jeweils nur einmal pro App-Start.
@MainActor
enum ShotArgs {
    private static var used: Set<String> = []

    static func once(_ key: String) -> Bool {
        let d = UserDefaults.standard
        guard d.bool(forKey: "seedDemo"), d.bool(forKey: key), !used.contains(key) else { return false }
        used.insert(key)
        return true
    }
}

/// Lesebändchen: Band mit Kerbe unten (wie `clip-path: polygon(0 0,100% 0,100% 100%,50% 72%,0 100%)`).
struct Ribbon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.72))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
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
        // Heutiger Tag halb gelesen: das erste Kapitel ist schon abgehakt (Kalenderblatt auf „Heute“).
        if let first = psalms.plan?.days[safe: 4]?.chapters.first {
            psalms.doneParts = [PlanParts.key(day: 4, first)]
        }
        let john = PlanEnrollment(planID: "johannes21", startDate: daysAgo(12))
        john.completedDays = Array(0..<12)
        let year = PlanEnrollment(planID: "bibel365", startDate: daysAgo(42))
        year.completedDays = Array(0..<40)
        // Ein fertiger Plan, damit „Abgeschlossen“ auf den Bildern zu sehen ist.
        let short = PlanEnrollment(planID: "anfang5", startDate: daysAgo(60))
        short.completedDays = Array(0..<5)
        short.finishedAt = daysAgo(55)
        [psalms, john, year, short].forEach { context.insert($0) }

        for c in 1...3 { context.insert(ReadChapter(ChapterRef(book: "PSA", chapter: c))) }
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
