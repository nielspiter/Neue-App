import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Hauptbereich: fünf Reiter wie beim Leitbild (Heute · Bibel · Pläne · Entdecken · Ich).
/// Der aktive Platz ist blau. Beim Lesen blendet sich die Leiste aus.
/// Eigene Leiste, weil `TabShell` des Kerns immer einen Kamera-Knopf hat (Wunsch an den Kern in APP.md).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var nav = AppNav()
    @AppStorage("bibel.appearance") private var appearance = 0
    /// Das Widget zeigt dieselbe Übersetzung wie die App.
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @State private var showPlus = false
    /// Nur für Bildschirmfotos.
    @State private var showShareImage = false
    /// Notiz, die beim letzten Mal angefangen, aber nicht gesichert wurde.
    @State private var pendingNote: VerseRef?
    @State private var resumedNote: VerseRef?
    @MainActor private static var didSeed = false

    private struct TabItem: Identifiable {
        let id: String
        let titleKey: String
        let symbol: String
    }

    private let items = [
        TabItem(id: "today", titleKey: "tab.today", symbol: "calendar"),
        TabItem(id: "bible", titleKey: "tab.bible", symbol: "book"),
        TabItem(id: "plans", titleKey: "tab.plans", symbol: "checklist"),
        TabItem(id: "discover", titleKey: "tab.discover", symbol: "magnifyingglass"),
        TabItem(id: "me", titleKey: "tab.me", symbol: "person")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch nav.tab {
                // „Heute“, „Tag geschafft“ und die Bezahlseite wachsen bis zur größten Stufe.
                case "bible": ReaderView().listTypeSize()
                case "plans": PlansView().listTypeSize()
                case "discover": DiscoverView().listTypeSize()
                case "me": ProfileView().listTypeSize()
                default: TodayView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if nav.tab != "bible" {
                bar
            }
        }
        .tellsWhenNotSaved()
        .environment(nav)
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .plusPage($showPlus)
        .fullScreenCover(isPresented: $showShareImage) {
            if let picture = VerseImage.make([DailyVerse.ref(for: nav.today)], in: Prefs.translation)?.render() {
                Image(uiImage: picture).resizable().scaledToFit().accessibilityLabel(T("share.image"))
            }
        }
        .badgeCelebration(store: badges)
        .reviewPrompt(core: core, isBusy: nav.isCelebrating)
        .alert(T("note.resume", pendingNote?.label ?? ""), isPresented: asksForNote, presenting: pendingNote) { ref in
            Button(T("note.resumeYes")) { resumedNote = ref }
            Button(T("note.discard"), role: .destructive) { NoteDraft.forget(ref) }
        }
        .sheet(item: $resumedNote) { ref in NoteEditor(ref: ref, translation: Prefs.translation).listTypeSize() }
        .onAppear {
            Upgrade.run(in: context)
            seedForScreenshots()
            pendingNote = NoteDraft.pending()
            Achievements.evaluate(context: context, badges: badges)
            WidgetSync.refresh()
            Task { await ReminderPlanner.refresh() }
        }
        .onChange(of: translationRaw) { _, _ in WidgetSync.refresh() }
        // Tipp aufs Widget „Vers des Tages“ (`lucevia://today`).
        .onOpenURL { url in
            if url.host() == "today" { nav.go("today") }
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

    private var asksForNote: Binding<Bool> {
        Binding(get: { pendingNote != nil }, set: { if !$0 { pendingNote = nil } })
    }

    /// Fünf Plätze; der aktive ist blau, Zeichen und Beschriftung werden kräftig.
    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = nav.tab == item.id
                Button {
                    if !on { Haptics.tick() }
                    nav.go(item.id)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 21, weight: on ? .semibold : .regular))
                            .frame(height: 24)
                            .padding(.top, 9)
                            .foregroundStyle(on ? Palette.accent : Palette.muted)
                        Text(T(item.titleKey))
                            .font(.caption.weight(on ? .semibold : .medium))
                            .foregroundStyle(on ? Palette.accent : Palette.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.92)
                            .padding(.horizontal, 3)
                    }
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .top)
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
        .background(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plans`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { nav.tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        badges.reset()
        DemoData.seed(into: context, dayDone: defaults.bool(forKey: "showDayDone"))
        nav.reader = Prefs.lastChapter
        nav.planContext = AppNav.PlanContext(planID: "psalmen30", day: 4)
        // `-startTab me -showPrayers YES`: die Gebete.
        if ShotArgs.once("showPrayers") { nav.openPrayers() }
        // `-shotBacklog YES`: zwei Tage im Rückstand.
        if ShotArgs.once("shotBacklog") { DemoData.addBacklog(in: context) }
        // `-shotMorePlans YES`: zwei weitere laufende Pläne (geht nur mit Plus).
        if ShotArgs.once("shotMorePlans") { DemoData.addPlans(into: context) }
        // `-shotFirstDay YES`: der erste Tag des ersten Plans. `-shotPlanDone YES`: Kein Plan läuft mehr, einer ist fertig.
        if ShotArgs.once("shotFirstDay") { DemoData.keepFirstDay(in: context) }
        if ShotArgs.once("shotPlanDone") { DemoData.keepFinished(in: context) }
        // `-shotReminderBlocked YES`: Zustand nach einem Nein zu Mitteilungen; sonst sauberer Anfang für jedes Bild.
        defaults.set(false, forKey: Prefs.reminderOnKey)
        defaults.set(defaults.bool(forKey: "shotReminderBlocked"), forKey: Prefs.reminderBlockedKey)
        // `-shotDeleted YES`: dieselben Beispieldaten, danach „Alle Daten löschen“ (Bild vom leeren Zustand).
        if defaults.bool(forKey: "shotDeleted") {
            AppReset.deleteEverything(in: context)
            badges.reset()
            nav.forgetPlace()
        }
        // `-showShareImage YES`: das Bild, das „Als Bild teilen“ erzeugt.
        showShareImage = ShotArgs.once("showShareImage")
        // `-shotSaveFailed YES`: der Hinweis bei vollem Speicher.
        if ShotArgs.once("shotSaveFailed") { SaveNotice.shared.isShown = true }
        // `-showPaywall` kommt von den gemeinsamen Foto-Listen: auch dort die eigene Bezahlseite.
        if ShotArgs.once("showPlus") || ShotArgs.once("showPaywall") { showPlus = true }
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

    /// Ein Wort aus dem Startargument, nur im Entwicklungsbau mit Beispieldaten (`-shotSearch Angstzustände`).
    static func text(_ key: String) -> String? {
        #if DEBUG
        let d = UserDefaults.standard
        guard d.bool(forKey: "seedDemo"), !used.contains(key), let value = d.string(forKey: key), !value.isEmpty else { return nil }
        used.insert(key)
        return value.replacingOccurrences(of: "+", with: " ")
        #else
        return nil
        #endif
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

/// Beispieldaten für Bildschirmfotos, passend zum Gratis-Umfang (ein Plan, ein Gebet). Ersetzen vorhandene Daten; nur mit dem
/// Startargument `-seedDemo YES`, das es außerhalb von Tests nicht gibt.
enum DemoData {
    /// Sonntag, 27. Dezember 2026: Auf jedem Foto stehen dieselben Tage und Verse, gleich wann es entsteht. Verschiebt nur die
    /// Uhr des Kerns für diesen Start (in der App aus dem App Store wirkungslos).
    static func freezeClock(defaults: UserDefaults = .standard, now: Date = .now) {
        guard defaults.bool(forKey: "seedDemo"), let days = offset(from: now) else { return }
        defaults.register(defaults: ["qaDateOffset": days])
    }

    /// Zwei weitere laufende Pläne, für das Foto „Weitere Pläne“.
    @MainActor
    static func addPlans(into context: ModelContext) {
        let today = Calendar.current.startOfDay(for: CoreClock.now)
        for (id, day) in [("johannes21", 4), ("trost7", 2)] {
            let start = Calendar.current.date(byAdding: .day, value: -day, to: today) ?? today
            let plan = PlanEnrollment(planID: id, startDate: start)
            plan.completedDays = Array(0..<day)
            context.insert(plan)
        }
        try? context.save()
    }

    /// Der Plan hat zwei Tage früher begonnen: Tag 5 und 6 sind offen, heute ist Tag 7.
    @MainActor
    static func addBacklog(in context: ModelContext) {
        let plans = (try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []
        guard let plan = plans.first(where: { $0.planID == "psalmen30" }) else { return }
        plan.startDate = Calendar.current.date(byAdding: .day, value: -2, to: plan.startDate) ?? plan.startDate
        plan.startKey = DayKey.string(plan.startDate)
        try? context.save()
    }

    /// Nur der laufende Plan, heute begonnen und noch nichts gelesen.
    @MainActor
    static func keepFirstDay(in context: ModelContext) {
        for plan in (try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? [] {
            guard plan.planID == "psalmen30" else {
                context.delete(plan)
                continue
            }
            plan.startDate = Calendar.current.startOfDay(for: CoreClock.now)
            plan.startKey = DayKey.string(plan.startDate)
            plan.completedDays = []
            plan.doneParts = []
        }
        try? context.save()
    }

    /// Nur der fertige Plan.
    @MainActor
    static func keepFinished(in context: ModelContext) {
        for plan in (try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? [] where plan.finishedAt == nil { context.delete(plan) }
        try? context.save()
    }

    static func offset(from now: Date, calendar: Calendar = TextLanguage.calendar) -> Int? {
        guard let day = calendar.inGregorian.date(from: DateComponents(year: 2026, month: 12, day: 27)) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: day).day
    }

    /// `dayDone`: Der heutige Plan-Tag ist schon fertig (Bild „Tag geschafft“).
    @MainActor
    static func seed(into context: ModelContext, dayDone: Bool = false, defaults: UserDefaults = .standard) {
        AppReset.deleteEverything(in: context, defaults: defaults)
        let cal = Calendar.current
        let today = cal.startOfDay(for: CoreClock.now)
        func daysAgo(_ n: Int) -> Date { cal.date(byAdding: .day, value: -n, to: today) ?? today }

        // Heute ist Tag 5 von 30, zwei von fünf Kapiteln sind gelesen.
        let psalms = PlanEnrollment(planID: "psalmen30", startDate: daysAgo(4))
        psalms.completedDays = dayDone ? [0, 1, 2, 3, 4] : [0, 1, 2, 3]
        if !dayDone { psalms.doneParts = [21, 22].map { PlanParts.key(day: 4, ChapterRef(book: "PSA", chapter: $0)) } }
        // Ein fertiger Plan, damit „Abgeschlossen“ auf den Bildern zu sehen ist.
        let mark = PlanEnrollment(planID: "markus16", startDate: daysAgo(40))
        mark.completedDays = Array(0..<16)
        mark.finishedAt = daysAgo(25)
        context.insert(psalms)
        context.insert(mark)

        // Lesetage passen zum Gelesenen: 16 Tage Markus, danach jeden Tag ein Kapitel je Buch, zuletzt der laufende Plan (fünf Tage).
        var readOn: Set<Int> = Set(25...40).union(0...4)
        // Buch, Kapitel und vor wie vielen Tagen das erste davon. Johannes zuletzt, damit unter „Zuletzt gelesen“ immer dieselben Bücher
        // stehen.
        let free: [(String, ClosedRange<Int>, Int)] = [("RUT", 1...4, 24), ("GEN", 1...9, 22), ("ROM", 7...8, 22), ("JON", 1...4, 20),
                                                       ("LUK", 1...3, 17), ("JHN", 1...4, 9)]
        for (book, chapters, first) in free {
            for (step, chapter) in chapters.enumerated() {
                context.insert(ReadChapter(ChapterRef(book: book, chapter: chapter), readAt: daysAgo(first - step)))
                readOn.insert(first - step)
            }
        }
        for n in readOn { context.insert(ReadingDay(day: daysAgo(n))) }

        let shepherd = VerseMark(ref: VerseRef(book: "PSA", chapter: 23, verse: 1))
        shepherd.colorIndex = 1
        let called = VerseMark(ref: VerseRef(book: "ISA", chapter: 43, verse: 1))
        called.colorIndex = 3
        called.bookmarked = true
        let loved = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 16))
        loved.colorIndex = 0
        let sent = VerseMark(ref: VerseRef(book: "JHN", chapter: 3, verse: 17))
        sent.note = T("demo.note")
        // Die jüngste Markierung steht auf „Ich“.
        called.changedAt = daysAgo(9)
        loved.changedAt = daysAgo(6)
        sent.changedAt = daysAgo(6)
        shepherd.changedAt = daysAgo(1)
        [shepherd, called, loved, sent].forEach { context.insert($0) }

        let prayer = Prayer(text: T("demo.prayer"))
        prayer.created = daysAgo(13)
        context.insert(prayer)
        try? context.save()
        Prefs.setLastChapter(ChapterRef(book: "PSA", chapter: 23), defaults: defaults)
    }
}
