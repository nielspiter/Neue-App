import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: die Bahn dieses Monats, daneben was gemacht ist, was jetzt dran ist und was danach kommt.
struct LawnHomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false
    let onScan: (CheckMode, String) -> Void

    @State private var path: [Route] = []
    /// Lage des jetzigen Schritts in der Textspalte.
    @State private var nowTop: CGFloat?

    /// So weit reicht die Bahn über den Seitenanfang hinaus, unter die Statusleiste.
    private static let overhang: CGFloat = 160

    private var book: LawnBook { LawnBook(checks: checks, marks: marks, stand: stand) }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if typeSize.isAccessibilitySize { largePage } else { page }
            }
            .rasenPage()
            .toolbar(.hidden, for: .navigationBar)
            .rasenRoutes(onScan: onScan)
        }
        .onAppear(perform: openForShots)
    }

    /// Nur für Bildschirmfotos (`-shotSpot YES`, `-shotStep overseed`).
    private func openForShots() {
        let defaults = UserDefaults.standard
        guard path.isEmpty else { return }
        if defaults.bool(forKey: "shotSpot") { path = [.spot(T("demo.spot"))] }
        if let step = defaults.string(forKey: "shotStep") { path = [.step(step, month: Heute.month, year: Heute.year)] }
    }

    // MARK: Übliche Schrift

    private var page: some View {
        let book = book
        return GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    TitleText(MonthName.long(book.month)).lineLimit(1)
                    ForEach(book.agenda.done) { task in doneBlock(task, book) }
                    if let task = book.agenda.now {
                        nowBlock(task, book)
                            .background {
                                GeometryReader { block in
                                    Color.clear.preference(key: NowTopKey.self, value: block.frame(in: .named("column")).minY)
                                }
                            }
                    } else {
                        restBlock(book)
                    }
                    ForEach(book.agenda.later) { task in laterBlock(task, book) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 156)
                .padding(.trailing, Rasen.margin)
                .padding(.top, 12)
                .padding(.bottom, 28)
                .frame(minHeight: proxy.size.height, alignment: .top)
                .background(alignment: .topLeading) {
                    GeometryReader { column in
                        LaneView(height: column.size.height + Self.overhang, mower: mowerStop(book), isDarkLane: book.month % 2 == 0)
                            .offset(y: -Self.overhang)
                    }
                }
                .coordinateSpace(name: "column")
                .onPreferenceChange(NowTopKey.self) { nowTop = $0 }
            }
        }
        // Die Bahn endet mit ihren Halmspitzen, sie soll nicht verblassen.
        .bottomBar(fade: 12) { scanButton }
    }

    private func mowerStop(_ book: LawnBook) -> CGFloat? {
        guard book.agenda.now != nil else { return nil }
        return (nowTop ?? 170) + 66 + Self.overhang
    }

    private var scanButton: some View {
        Button { onScan(.lawn, "") } label: { Label(T(typeSize.isAccessibilitySize ? "scan.short" : "scan.lawn"), systemImage: "camera").lineLimit(typeSize.isAccessibilitySize ? 1 : 2) }
            .buttonStyle(PillStyle())
            .accessibilityIdentifier("home.scan")
    }

    // MARK: Größte Schrift: Bahn liegend oben, alles untereinander, der Knopf rollt mit

    private var largePage: some View {
        let book = book
        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    StripView(height: 88, progress: book.agenda.now == nil ? nil : 0.44)
                        .padding(.horizontal, -Rasen.margin)
                    if let task = book.agenda.now { nowBlock(task, book) } else { restBlock(book) }
                }
                Text(MonthName.long(book.month)).font(.title2).foregroundStyle(Rasen.mute)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                ForEach(book.agenda.later) { task in
                    Hairline()
                    laterBlock(task, book)
                }
                ForEach(book.agenda.done) { task in
                    Hairline()
                    doneBlock(task, book)
                }
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 28)
        }
    }

    // MARK: Bausteine

    private func doneBlock(_ task: CareTask, _ book: LawnBook) -> some View {
        NavigationLink(value: Route.step(task.id, month: book.month, year: book.year)) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Rasen.halm).accessibilityHidden(true)
                Text(T(task.titleKey)).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(T("home.markDone"))
        .padding(.vertical, -11)
    }

    private func nowBlock(_ task: CareTask, _ book: LawnBook) -> some View {
        // Gilt die Menge für den ganzen Rasen, passt der Rat zur geprüften Stelle nicht.
        let followsFinding = !seedsWholeLawn || book.seedSpot.isEmpty || !StepPlan.allowsSpot(task)
        let words = StepWords.make(task, advice: followsFinding ? book.advice(for: task) : nil)
        return VStack(alignment: .leading, spacing: 16) {
            NavigationLink(value: Route.step(task.id, month: book.month, year: book.year)) {
                nowText(task, words, book.plan(task, wholeLawn: seedsWholeLawn))
            }
            .buttonStyle(.plain)
            Button { complete(task, book) } label: { Text(T(words.after.isEmpty ? "home.markDone" : "home.markAll")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
                .accessibilityLabel(T("step.markDone", T(task.titleKey)))
            if typeSize.isAccessibilitySize { scanButton }
            photoRow(book)
        }
    }

    private func nowText(_ task: CareTask, _ words: StepWords, _ plan: StepPlan?) -> some View {
        // Größte Schrift: Die Menge steht im Satz, damit beide Knöpfe ins erste Bild passen.
        let inline = typeSize.isAccessibilitySize && !words.after.isEmpty
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 6) {
                Text(T(words.title)).font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            if !words.after.isEmpty {
                Text(thenLine(words, amount: inline ? plan?.text : nil)).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let plan, !inline {
                let parts = plan.parts
                BigNumber(parts.value, parts.unit)
                Text(planLine(plan)).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            } else if plan == nil, words.after.isEmpty {
                Text(Sentences.split(T(task.detailKey)).first ?? "").font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .multilineTextAlignment(.leading)
        .contentShape(Rectangle())
    }

    /// „Dann Schattenrasen nachsäen“, bei größter Schrift mit Menge.
    private func thenLine(_ words: StepWords, amount: String?) -> String {
        let line = T("home.then", words.after.map { T($0) }.joined(separator: ", "))
        guard let amount else { return line }
        return line + ": " + amount.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „auf 10 m²“. Beim Wässern gehört die Woche dazu.
    private func planLine(_ plan: StepPlan) -> String {
        guard plan.material.isWater else { return T("home.onArea", Int(plan.area)) }
        return T("plan.line.lawn", Int(plan.area), T("plan.per.water", Int(plan.perSquareMeter)))
    }

    /// Nichts (mehr) zu tun.
    private func restBlock(_ book: LawnBook) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T(book.agenda.done.isEmpty ? "home.month.none" : "home.month.allDone"))
                .font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            if let next = book.upcoming(limit: 3).first(where: { $0.month != book.month }), let task = next.tasks.first {
                Text(T("home.nextMonth", MonthName.long(next.month), T(task.titleKey))).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if typeSize.isAccessibilitySize { scanButton }
            photoRow(book)
        }
    }

    /// Das letzte Rasenfoto mit Befund, führt zur Stelle.
    @ViewBuilder private func photoRow(_ book: LawnBook) -> some View {
        if let check = book.latest, let analysis = check.analysis {
            NavigationLink(value: check.spot.isEmpty ? Route.check(check.id) : Route.spot(check.spot)) {
                HStack(spacing: 12) {
                    LawnThumb(data: check.photo, size: typeSize.isAccessibilitySize ? 72 : 48)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(check.spot.isEmpty ? T("spot.whole") : check.spot).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink)
                        Text(analysis.shortFinding).font(.subheadline).foregroundStyle(Rasen.mute).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func laterBlock(_ task: CareTask, _ book: LawnBook) -> some View {
        NavigationLink(value: Route.step(task.id, month: book.month, year: book.year)) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("home.later", T(task.titleKey))).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                    if let line = laterLine(task, book) { Text(line).font(.subheadline).foregroundStyle(Rasen.mute) }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Wie lange noch Zeit ist; sonst die Menge.
    private func laterLine(_ task: CareTask, _ book: LawnBook) -> String? {
        if let end = CareCalendar.windowEnd(task, month: book.month), end != book.month { return T("home.until", MonthName.long(end)) }
        guard let plan = book.plan(task, wholeLawn: seedsWholeLawn) else { return nil }
        return T(plan.material.isWater ? "amount.week" : "home.amountFor", plan.text, Int(plan.area))
    }

    private func complete(_ task: CareTask, _ book: LawnBook) {
        CareMarks.set(task, done: true, month: book.month, year: book.year, marks: marks, context: context, badges: badges)
    }
}

private struct NowTopKey: PreferenceKey {
    static let defaultValue: CGFloat? = nil
    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) { value = nextValue() ?? value }
}

/// Alles, was mehrere Seiten aus Befunden, Haken und Angaben ableiten.
struct LawnBook {
    let checks: [LawnCheck]
    let marks: [CareMark]
    let month: Int
    let year: Int
    let profile: LawnProfile
    let tasks: [CareTask]
    let markKeys: Set<String>
    /// Schritt aus dem letzten Befund.
    let step: MainStep?
    /// Letztes Rasenfoto (kein Unkraut).
    let latest: LawnCheck?

    /// - Parameter stand: nur damit die Ansicht nach Änderungen an Mengen und Angaben neu rechnet.
    init(checks: [LawnCheck], marks: [CareMark], stand: Int = 0) {
        self.checks = checks
        self.marks = marks
        month = Heute.month
        year = Heute.year
        profile = LawnProfile(answers: OnboardingStore.load())
        latest = checks.filter(\.countsForTraits).max { $0.date < $1.date }
        let problems = Set(latest?.analysis?.problems.map(\.kind) ?? [])
        tasks = CareCalendar.tasks(profile: profile, problems: problems, southern: Hemisphere.isSouthern())
        markKeys = Set(marks.map(\.key))
        if let analysis = latest?.analysis {
            step = MainStep.make(analysis: analysis, profile: profile, month: month, southern: Hemisphere.isSouthern())
        } else {
            step = nil
        }
    }

    var agenda: MonthAgenda { agenda(month) }

    func agenda(_ wanted: Int) -> MonthAgenda {
        MonthAgenda.make(month: wanted, year: year, tasks: tasks, marks: markKeys, preferred: wanted == month ? step?.task.id : nil)
    }

    /// Gemähter Anteil je Monatsbahn dieses Jahres.
    var shares: [CGFloat] { YearShares.make(tasks: tasks, marks: markKeys, year: year) }

    /// Rat aus dem letzten Befund, wenn er jetzt gilt und zu diesem Schritt gehört.
    func advice(for task: CareTask) -> Advice? {
        guard let step, step.monthsAway == 0, step.task.id == task.id, let analysis = latest?.analysis else { return nil }
        return Advice.make(analysis, step: step, profile: profile)
    }

    /// Die Stelle, für die nachgesät wird; leer = ganzer Rasen.
    var seedSpot: String { StepPlan.spot(of: latest) }

    func plan(_ task: CareTask, wholeLawn: Bool) -> StepPlan? {
        StepPlan.make(task, lawnArea: profile.area, spot: seedSpot, wholeLawn: wholeLawn)
    }

    func upcoming(limit: Int) -> [MonthLine] {
        MonthLine.upcoming(from: month, year: year, tasks: tasks, marks: markKeys, limit: limit)
    }

    var doneCount: Int { tasks.filter { CareCalendar.isDone($0, marks: markKeys, year: year, month: month) }.count }
}

/// Haken setzen und wieder wegnehmen.
@MainActor
enum CareMarks {
    static func set(_ task: CareTask, done: Bool, month: Int, year: Int, marks: [CareMark], context: ModelContext, badges: BadgeStore) {
        let key = CareCalendar.markKey(task, year: year, month: month)
        let known = marks.filter { $0.key == key }
        if done, known.isEmpty {
            context.insert(CareMark(key: key, date: Heute.now))
            Haptics.success()
        } else if !done {
            for mark in known { context.delete(mark) }
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
