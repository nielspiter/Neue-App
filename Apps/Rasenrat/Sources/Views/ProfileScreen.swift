import SwiftUI
import SwiftData
import PhotoCore
import UniformTypeIdentifiers

/// „Ich“: der eigene Rasen mit Fläche und Angaben, Erinnerungen, Abo, Sicherung, Abzeichen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0
    @State private var profile = LawnProfile(answers: OnboardingStore.load())
    @State private var backupURL: URL?
    @State private var importing = false
    @State private var restoreMessage: String?
    @State private var askArea = false
    @State private var areaText = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
                Section {
                    lawn.listRowSeparator(.hidden)
                    pickers
                    ReminderToggle(book: book)
                    if LookVariant.isTestBuild { lookPicker }
                }
                backupSection
                badgeSection
            }
            .listStyle(.plain)
            .contentMargins(.horizontal, 4, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .rasenPage()
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                restore(result)
            }
            .alert(T("backup.restore"), isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.done")) { restoreMessage = nil }
            } message: {
                Text(restoreMessage ?? "")
            }
        }
        // Eigene Ansicht für die zweite Meldung: zwei `alert` an derselben Ansicht stören sich.
        .alert(T("profile.area.ask"), isPresented: $askArea) {
            TextField("150", text: $areaText).keyboardType(.numberPad)
            Button(T("common.save")) {
                if let value = Double(areaText.filter(\.isNumber)), value > 0 { profile.area = min(max(value, 5), 20_000) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onChange(of: profile) { _, new in
            var answers = OnboardingStore.load()
            // Nichts zurückschreiben, was gerade von dort kam (auch nicht nach „Alles löschen“).
            guard LawnProfile(answers: answers) != new else { return }
            new.apply(to: &answers)
            OnboardingStore.save(answers)
            Stand.bump()
        }
        .onChange(of: stand) { _, _ in
            reload()
            backupURL = nil
        }
        // Eine alte Sicherung nie weitergeben: Nach jeder Änderung und bei jedem Besuch wird neu geschrieben.
        .onChange(of: contentStamp) { _, _ in backupURL = nil }
        .onDisappear { backupURL = nil }
        .onAppear(perform: reload)
    }

    private var book: LawnBook { LawnBook(checks: checks, marks: marks, entries: entries, stand: stand) }

    /// Ändert sich mit jedem Befund, Haken, Eintrag, Stellennamen und jeder Antwort.
    private var contentStamp: [String] {
        checks.map { "\($0.id)\($0.spot)\($0.answerRaw)\($0.fedAgain)" } + marks.map(\.key) + entries.map { "\($0.id)" }
    }

    /// Die Fläche lässt sich auch auf der Schritt-Seite ändern.
    private func reload() {
        let fresh = LawnProfile(answers: OnboardingStore.load())
        if fresh != profile { profile = fresh }
    }

    // MARK: Mein Rasen

    private var lawn: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleText(T("profile.section.lawn"))
            YearField(current: 13, height: typeSize.isAccessibilitySize ? 100 : 142, showsMonths: false)
                .accessibilityHidden(true)
                .padding(.top, 8)
            areaRow.padding(.top, 12)
            Text(T("profile.area.sum", amount(.seedRepair), book.feedPlan(book.nextFeed)?.text ?? "0 g"))
                .font(.subheadline).foregroundStyle(Rasen.mute)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if let task = book.tasks.first(where: { $0.feedSlot == book.nextFeed }), book.feedPlan(book.nextFeed) != nil {
                StepNoteList(notes: book.notes(task)).padding(.top, 8)
            }
        }
        .padding(.top, 4)
    }

    private var areaRow: some View {
        HStack(spacing: 8) {
            areaButton("minus", up: false)
            Button {
                areaText = String(Int(profile.area))
                askArea = true
            } label: {
                BigNumber(Calculator.number(profile.area), "m²", size: 60).frame(maxWidth: .infinity).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(T("profile.area")): \(Int(profile.area)) m²")
            .accessibilityHint(T("profile.area.ask"))
            areaButton("plus", up: true)
        }
    }

    private func areaButton(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            profile.area = max(StepPlan.changedArea(profile.area, up: up), 5)
        } label: { RoundIcon(symbol: symbol) }
            .buttonStyle(.plain)
            .buttonRepeatBehavior(.enabled)
            .accessibilityLabel(T(up ? "profile.area.more" : "profile.area.less"))
    }

    private func amount(_ material: Material) -> String {
        Calculator.format(material, total: Calculator.compute(material, perSquareMeter: PackValue.value(material), area: profile.area).total)
    }

    @ViewBuilder private var pickers: some View {
        Picker(T("profile.sun"), selection: $profile.sun) {
            ForEach(Sun.allCases) { sun in Text(T("sun.\(sun.rawValue)")).tag(sun) }
        }
        Picker(T("profile.use"), selection: $profile.use) {
            ForEach(LawnUse.allCases) { use in Text(T("use.\(use.rawValue)")).tag(use) }
        }
        Picker(T("profile.climate"), selection: $profile.climate) {
            ForEach(Climate.allCases) { climate in Text(T("climate.\(climate.rawValue)")).tag(climate) }
        }
        Picker(T("profile.soil"), selection: $profile.soil) {
            ForEach(Soil.allCases) { soil in Text(T("soil.\(soil.rawValue)")).tag(soil) }
        }
        Picker(T("profile.mower"), selection: $profile.mower) {
            ForEach(Mower.allCases) { mower in Text(T("mower.\(mower.rawValue)")).tag(mower) }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung der Startseite.
    private var lookPicker: some View {
        Picker(T("look.title"), selection: $lookRaw) {
            ForEach(LookVariant.allCases) { look in Text(look.title).tag(look.rawValue) }
        }
        .accessibilityIdentifier("profile.look")
    }

    // MARK: Sicherung und Abzeichen

    private var backupSection: some View {
        Section {
            if let backupURL {
                ShareLink(item: backupURL) { Text(T("backup.share")) }
            } else {
                Button(T("backup.make"), action: makeBackup)
            }
            Button(T("backup.restore")) { importing = true }
        } header: {
            Text(T("backup.section"))
        } footer: {
            Text(T("backup.footer"))
        }
    }

    private var badgeSection: some View {
        Section {
            BadgeGrid(store: badges).padding(.vertical, 12)
        } header: {
            Text(T("profile.badges"))
        } footer: {
            Text(T("home.neutral"))
        }
    }

    private func makeBackup() {
        do {
            backupURL = try Backup.writeFile(context: context)
        } catch {
            SaveNotice.shared.isShown = true
        }
    }

    private func restore(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            restoreMessage = T("backup.failed")
            return
        }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let backup = try? Backup.decode(data) else {
            restoreMessage = T("backup.failed")
            return
        }
        guard let counts = try? backup.restore(into: context) else {
            SaveNotice.shared.isShown = true
            return
        }
        profile = LawnProfile(answers: OnboardingStore.load())
        Achievements.evaluate(context: context, badges: badges)
        restoreMessage = counts.message
    }

    private func deleteAll() {
        // Ganz oder gar nicht: Ließ sich etwas nicht löschen, bleiben Befunde, Haken und Tagebuch stehen, und die App sagt es.
        let isGone = context.keep(by: { context in
            try context.deleteEach(LawnCheck.self)
            try context.deleteEach(CareMark.self)
            try context.deleteEach(DiaryEntry.self)
            try context.save()
        })
        guard isGone else { return }
        LookVariant.reset()
        UndoCenter.shared.clear()
        PackValue.reset()
        SpotArea.reset()
        UserDefaults.standard.removeObject(forKey: StepPlan.wholeKey)
        FirstUse.set(Heute.now)
        backupURL = nil
        Backup.removeFiles()
        badges.reset()
        CareReminders.cancelAll()
        UserDefaults.standard.removeObject(forKey: CareReminders.storageKey)
        // Erst nach dem Zurücksetzen der Angaben durch den Kern neu rechnen.
        DispatchQueue.main.async { Stand.bump() }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab calendar`, leer: `-seedEmpty YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func demo() -> LawnAnalysis? { sample()?.cleaned }

    /// Das Beispiel, wie die KI es liefert.
    private static func sample() -> LawnAnalysis? {
        DemoPhoto.seedJSON.flatMap { try? JSONDecoder().decode(LawnAnalysis.self, from: $0) }
    }

    /// Ersetzt alles Vorhandene durch die Beispieldaten; nur in Testfassungen.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "seedEmpty") else { return }
        clear(context)
        if defaults.bool(forKey: "seedDemo"), let demo = sample() { DemoYear.insert(demo, into: context) }
        // Drei Düngungen ohne Menge, für die Nachfrage im Herbst (`-shotFed YES`).
        if defaults.bool(forKey: "shotFed") {
            for days in [160.0, 105, 55] { context.insert(DiaryEntry(kind: .feed, date: Heute.now - days * 86_400, note: "")) }
        }
        try? context.save()
        Stand.bump()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
        #endif
    }

    private static func clear(_ context: ModelContext) {
        for item in (try? context.fetch(FetchDescriptor<LawnCheck>())) ?? [] { context.delete(item) }
        for item in (try? context.fetch(FetchDescriptor<CareMark>())) ?? [] { context.delete(item) }
        for item in (try? context.fetch(FetchDescriptor<DiaryEntry>())) ?? [] { context.delete(item) }
        PackValue.reset()
        SpotArea.reset()
        UserDefaults.standard.removeObject(forKey: StepPlan.wholeKey)
        FirstUse.set(Heute.now)
        OnboardingStore.save(OnboardingAnswers(values: DemoYear.answers))
    }
}

/// Das Beispieljahr: Heute ist der 11. September, neun von vierzehn Schritten sind gemacht.
@MainActor
enum DemoYear {
    static let answers = ["use": "family", "sun": "sunny", "area": "150", "climate": "normal", "worries": "moss,bare", "soil": "unknown", "mower": "manual"]

    /// Abgehakte Schritte: Aufgabe, Monat, Tag. Zugleich der Monat, dessen Zeitfenster gilt.
    static let done: [(id: String, month: Int, day: Int)] = [
        (id: "mower_service", month: 2, day: 20), (id: "soil_test", month: 3, day: 13), (id: "first_mow", month: 4, day: 3),
        (id: "feed_spring", month: 4, day: 17), (id: "scarify", month: 4, day: 24), (id: "weeds_dig", month: 5, day: 15),
        (id: "feed_summer", month: 6, day: 12), (id: "water", month: 7, day: 10), (id: "aerate", month: 9, day: 4)
    ]

    /// Aufnahmetage der Verlaufsfotos (`demo-verlauf-1` bis `-3`), passend zur Jahreszeit im Bild.
    static let courseDays: [(month: Int, day: Int)] = [(month: 4, day: 10), (month: 5, day: 15), (month: 6, day: 19)]

    static func course() -> [LawnAnalysis] {
        DemoPhoto.courseJSON.flatMap { try? JSONDecoder().decode([LawnAnalysis].self, from: $0) } ?? []
    }

    static func insert(_ demo: LawnAnalysis, into context: ModelContext) {
        let year = Heute.year
        // Das Beispieljahr läuft seit Januar.
        FirstUse.set(day(year, 1, 1))
        // Der Gehalt der Herbst-Packung ist eingestellt, sonst fragt die App erst danach.
        FeedPacks.answer(20, for: .autumn)
        // Das Beispiel mit der Giftpflanze hat kein eigenes Foto; ein Moosfoto daneben wäre falsch.
        let scanPhoto = UserDefaults.standard.bool(forKey: "shotToxic") ? "demo-ohne-foto" : "demo-scan"
        add(demo, spot: T("demo.spot"), photo: scanPhoto, date: day(year, 9, 9), mode: .lawn, to: context)
        // Derselbe Garten im April, fünf und zehn Wochen später.
        for (index, analysis) in course().enumerated() where index < courseDays.count {
            let item = courseDays[index]
            add(analysis, spot: T("demo.spot.back"), photo: "demo-verlauf-\(index + 1)", date: day(year, item.month, item.day), mode: .lawn, to: context)
        }
        // Mit Giftpflanze ist die erste der Hahnenfuß, sonst der Klee.
        let first = UserDefaults.standard.bool(forKey: "shotToxic") ? "demo-hahnenfuss" : "demo-klee"
        for (index, sample) in [(photo: first, month: 8, day: 21), (photo: "demo-loewenzahn", month: 9, day: 4)].enumerated()
        // Ohne echtes Foto kein Beispiel.
        where demo.weeds.indices.contains(index) && DemoPhoto.data(sample.photo) != nil {
            var analysis = demo
            analysis.view = "weed"
            analysis.headline = demo.weeds[index].name
            analysis.problems = []
            analysis.marks = nil
            analysis.weeds = [demo.weeds[index]]
            add(analysis, spot: "", photo: sample.photo, date: day(year, sample.month, sample.day), mode: .weed, to: context)
        }
        let profile = LawnProfile(answers: OnboardingAnswers(values: answers))
        let tasks = CareCalendar.tasks(profile: profile, problems: Set(demo.problems.map(\.kind)), southern: false)
        for item in done {
            guard let task = tasks.first(where: { $0.id == item.id }) else { continue }
            context.insert(CareMark(key: CareCalendar.markKey(task, year: year, month: item.month), date: day(year, item.month, item.day)))
        }
        context.insert(DiaryEntry(kind: .mow, date: day(year, 9, 9), note: ""))
        finishForShots(tasks, into: context)
    }

    /// Nur für Bildschirmfotos: `-shotDone rake` hakt die Vorarbeit ab, `-shotDone all` den ganzen Monat.
    private static func finishForShots(_ tasks: [CareTask], into context: ModelContext) {
        #if DEBUG
        guard let wanted = UserDefaults.standard.string(forKey: "shotDone") else { return }
        let year = Heute.year, month = Heute.month
        for task in CareCalendar.tasks(in: month, of: tasks) {
            if task.id == "overseed" {
                context.insert(CareMark(key: PrepWork.markKey("advice.rake", for: task, year: year, month: month), date: Heute.now))
            }
            // Das Aerifizieren im September ist im Beispieljahr schon abgehakt.
            let isKnown = done.contains { $0.id == task.id && $0.month == month }
            guard wanted == "all", !isKnown else { continue }
            context.insert(CareMark(key: CareCalendar.markKey(task, year: year, month: month), date: Heute.now))
        }
        #endif
    }

    private static func add(_ analysis: LawnAnalysis, spot: String, photo: String, date: Date, mode: CheckMode, to context: ModelContext) {
        // Das Unkraut kommt aus eigenen Fotos, nicht aus dem Rasenfoto.
        var analysis = analysis
        if mode == .lawn { analysis.weeds = [] }
        let check = LawnCheck(analysis: analysis.cleaned, mode: mode, spot: spot, photo: DemoPhoto.data(photo))
        check.date = date
        context.insert(check)
    }

    private static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        TextLanguage.calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? Heute.now
    }
}
