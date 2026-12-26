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
    @ScaledMetric(relativeTo: .body) private var stepSize: CGFloat = 18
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

    /// Nur für Bildschirmfotos (`-shotSpot YES`, `-shotCourse YES`, `-shotStep overseed`).
    private func openForShots() {
        let defaults = UserDefaults.standard
        guard path.isEmpty else { return }
        if defaults.bool(forKey: "shotSpot") { path = [.spot(T("demo.spot"))] }
        if defaults.bool(forKey: "shotCourse") { path = [.spot(T("demo.spot.back"))] }
        if let step = defaults.string(forKey: "shotStep") { path = [.step(step, month: Heute.month, year: Heute.year)] }
    }

    // MARK: Übliche Schrift

    private var page: some View {
        let book = book
        return GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    TitleText(MonthName.long(book.month)).lineLimit(1)
                    ForEach(doneSteps(book)) { step in doneBlock(step, book) }
                    if let task = book.agenda.now {
                        nowBlock(task, book)
                    } else {
                        restBlock(book)
                    }
                    ForEach(book.agenda.later) { task in laterBlock(task, book).wholeLine() }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, LaneGeometry.grass + 22)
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
            .overlay(alignment: .top) { clockGround(proxy.safeAreaInsets.top) }
        }
        // Die Bahn endet mit ihren Halmspitzen, sie soll nicht verblassen.
        .bottomBar(fade: 12) { scanButton }
    }

    /// Seitengrund hinter der Uhr, damit sie auf dem Gras lesbar bleibt, vor allem im Dunkeln.
    private func clockGround(_ top: CGFloat) -> some View {
        let strong = Rasen.bg.opacity(0.82)
        let stops: [Gradient.Stop] = [
            Gradient.Stop(color: strong, location: 0),
            Gradient.Stop(color: strong, location: 0.65),
            Gradient.Stop(color: Rasen.bg.opacity(0), location: 1)
        ]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            .frame(height: top + 16)
            .offset(y: -top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func mowerStop(_ book: LawnBook) -> CGFloat? {
        guard book.agenda.now != nil else { return nil }
        return (nowTop ?? 110) + 44 + Self.overhang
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
                ForEach(doneSteps(book)) { step in
                    Hairline()
                    doneBlock(step, book)
                }
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 28)
        }
    }

    // MARK: Bausteine

    /// Abgehakte Schritte dieses Monats, mit den Vorarbeiten, die abgehakt wurden.
    private func doneSteps(_ book: LawnBook) -> [WorkStep] {
        book.agenda.done.flatMap { steps($0, book) }.filter(\.isDone)
    }

    private func steps(_ task: CareTask, _ book: LawnBook) -> [WorkStep] {
        book.steps(task, month: book.month, year: book.year, wholeLawn: seedsWholeLawn)
    }

    private func doneBlock(_ step: WorkStep, _ book: LawnBook) -> some View {
        NavigationLink(value: Route.step(step.task.id, month: book.month, year: book.year)) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Rasen.halm).accessibilityHidden(true)
                Text(T(step.titleKey)).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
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

    /// Ein Schritt: Überschrift, Menge, „Erledigt“. Nennt der Befund vorher eine Vorarbeit, stehen beide einzeln zum Abhaken da.
    @ViewBuilder private func nowBlock(_ task: CareTask, _ book: LawnBook) -> some View {
        let steps = self.steps(task, book)
        VStack(alignment: .leading, spacing: steps.count > 1 ? 22 : 16) {
            if steps.count > 1 {
                stepList(steps, book)
            } else {
                singleStep(task, book).background { nowMark }
            }
            if typeSize.isAccessibilitySize { scanButton }
            photoRow(book).wholeLine()
        }
    }

    /// Meldet, wo der jetzige Schritt steht; dort hält der Mäher.
    private var nowMark: some View {
        GeometryReader { block in
            Color.clear.preference(key: NowTopKey.self, value: block.frame(in: .named("column")).minY)
        }
    }

    // MARK: Ein Schritt

    private func singleStep(_ task: CareTask, _ book: LawnBook) -> some View {
        let words = StepWords.make(task, advice: book.advice(for: task, wholeLawn: seedsWholeLawn))
        return VStack(alignment: .leading, spacing: 16) {
            NavigationLink(value: Route.step(task.id, month: book.month, year: book.year)) {
                nowText(task, words, book.plan(task, wholeLawn: seedsWholeLawn))
            }
            .buttonStyle(.plain)
            Button { complete(task, book) } label: { Text(T("home.markDone")) }
                .buttonStyle(PillStyle(kind: .soft, height: 48))
                .accessibilityLabel(T("step.markDone", T(words.title)))
        }
    }

    private func nowText(_ task: CareTask, _ words: StepWords, _ plan: StepPlan?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 6) {
                Text(T(words.title)).font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            if let plan {
                amount(plan)
            } else {
                Text(Sentences.split(T(task.detailKey)).first ?? "").font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .multilineTextAlignment(.leading)
        .contentShape(Rectangle())
    }

    private func amount(_ plan: StepPlan) -> some View {
        let parts = plan.parts
        let line = planLine(plan)
        // Menge und Fläche sind eine Angabe; nur wenn sie nicht nebeneinander passen, steht die Fläche darunter.
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                BigNumber(parts.value, parts.unit, size: 56)
                Text(line).font(.title3).foregroundStyle(Rasen.ink).lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                BigNumber(parts.value, parts.unit, size: 56)
                Text(line).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Zwei Schritte zum Abhaken: „Moos ausrechen“, dann „Schattenrasen nachsäen, 200 g auf 10 m²“

    private func stepList(_ steps: [WorkStep], _ book: LawnBook) -> some View {
        let current = steps.first { !$0.isDone }?.id
        return ForEach(steps) { step in
            stepRow(step, book).background { if step.id == current { nowMark } }
        }
    }

    /// Wie im Kalender: Der Ring hakt ab, Name und Pfeil öffnen die Anleitung. Vorarbeit und Kalender-Schritt sehen gleich aus.
    private func stepRow(_ step: WorkStep, _ book: LawnBook) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Button { toggle(step, book) } label: {
                StepRing(isDone: step.isDone).padding(9).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(-9)
            .accessibilityLabel(step.isDone ? T("step.undo") : T("step.markDone", T(step.titleKey)))
            NavigationLink(value: Route.step(step.task.id, month: book.month, year: book.year)) {
                stepText(step, book)
                    .padding(.vertical, 9)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, -9)
        }
    }

    private func stepText(_ step: WorkStep, _ book: LawnBook) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 4) {
                stepTitle(step)
                Spacer(minLength: 0)
                Chevron()
            }
            // Dieselbe Bedingung wie im Befund, sonst sät man umsonst nach.
            if step.titleKey == "advice.overseed.shade", !step.isDone { sunHint }
            if step.prep == nil, let plan = book.plan(step.task, wholeLawn: seedsWholeLawn) { stepAmount(plan) }
        }
    }

    private var sunHint: some View {
        Text(T("advice.sun.if"))
            .font(typeSize.isAccessibilitySize ? .subheadline : .footnote)
            .foregroundStyle(Rasen.mute)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var stepFont: Font {
        typeSize.isAccessibilitySize ? Font.body.weight(.semibold) : Font.system(size: stepSize, weight: .semibold)
    }

    /// Gleichrangige Arbeiten stehen gleich groß da. So passt „Schattenrasen nachsäen“ in eine Zeile; bei größter Schrift
    /// begrenzt, damit „Fotografieren“ im ersten Bild bleibt.
    private func stepTitle(_ step: WorkStep) -> some View {
        Text(T(step.titleKey))
            .font(stepFont)
            .tracking(-0.3)
            .foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 26, alignment: .leading)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Größte Schrift: Die Menge steht in einer Zeile Text statt als große Zahl.
    @ViewBuilder private func stepAmount(_ plan: StepPlan) -> some View {
        if typeSize.isAccessibilitySize {
            // Zahl und Einheit bleiben zusammen.
            Text("\(plan.text) \(planLine(plan))".replacingOccurrences(of: " g ", with: "\u{00A0}g ").replacingOccurrences(of: " m²", with: "\u{00A0}m²"))
                .font(.subheadline).foregroundStyle(Rasen.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        } else {
            amount(plan)
        }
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
                HStack(alignment: .center, spacing: 12) {
                    HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
                        LawnThumb(data: check.photo, size: typeSize.isAccessibilitySize ? 72 : 48)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(check.spot.isEmpty ? T("spot.whole") : check.spot).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink)
                            Text(analysis.shortFinding).font(.subheadline).foregroundStyle(Rasen.mute).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                        }
                        .multilineTextAlignment(.leading)
                    }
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

    private func toggle(_ step: WorkStep, _ book: LawnBook) {
        CareMarks.set(step, done: !step.isDone, month: book.month, year: book.year, marks: marks, context: context, badges: badges)
    }
}

/// Leerer Kreis zum Abhaken wie im Monat; abgehakt ein grüner Haken.
private struct StepRing: View {
    let isDone: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei größter Schrift größer und auf Höhe der ersten Zeile.
        let isLarge = typeSize.isAccessibilitySize
        let size: CGFloat = isLarge ? 36 : 26
        ZStack {
            if isDone {
                Image(systemName: "checkmark").font(.system(size: size * 0.7, weight: .semibold)).foregroundStyle(Rasen.halm)
            } else {
                Circle().strokeBorder(Rasen.mute, lineWidth: 2)
            }
        }
        .frame(width: size, height: size)
        .padding(.top, isLarge ? 6 : 0)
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
    var shares: [CGFloat] { YearShares.make(tasks: tasks, marks: markKeys, year: year, first: firstMonth) }

    /// Erster Monat dieses Jahres mit der App; Fotos und Haken von früher zählen mit.
    var firstMonth: Int {
        let dates = checks.map(\.date) + marks.map(\.date) + [FirstUse.date]
        return YearShares.firstMonth(start: dates.min() ?? FirstUse.date, year: year, current: month)
    }

    /// Arbeiten eines Schritts. Nur im laufenden Monat und nur, wenn der letzte Befund dazu gehört, sind es mehrere.
    func steps(_ task: CareTask, month wanted: Int, year wantedYear: Int, wholeLawn: Bool) -> [WorkStep] {
        let isDone = CareCalendar.isDone(task, marks: markKeys, year: wantedYear, month: wanted)
        let isNow = wanted == month && wantedYear == year
        return WorkStep.make(task, advice: isNow ? advice(for: task, wholeLawn: wholeLawn) : nil, isDone: isDone, donePreps: donePreps(task))
    }

    /// Alle Arbeiten eines Monats, gemacht und offen.
    func monthSteps(_ wanted: Int, year wantedYear: Int, wholeLawn: Bool) -> [WorkStep] {
        CareCalendar.tasks(in: wanted, of: tasks).flatMap { steps($0, month: wanted, year: wantedYear, wholeLawn: wholeLawn) }
    }

    /// Dieselben Namen wie auf der Startseite.
    func titles(_ tasks: [CareTask], month: Int, year: Int, wholeLawn: Bool, openOnly: Bool) -> [String] {
        tasks.flatMap { steps($0, month: month, year: year, wholeLawn: wholeLawn) }
            .filter { !openOnly || !$0.isDone }
            .map { T($0.titleKey) }
    }

    /// Abgehakte Vorarbeiten; ein neueres Foto mit demselben Befund macht sie wieder offen.
    private func donePreps(_ task: CareTask) -> Set<String> {
        let since = latest?.date ?? .distantPast
        return Set(PrepWork.names.keys.filter { prep in
            let key = PrepWork.markKey(prep, for: task, year: year, month: month)
            return marks.contains { $0.key == key && $0.date >= since }
        })
    }

    /// Rat aus dem letzten Befund, wenn er jetzt gilt und zu diesem Schritt gehört.
    /// Gilt die Menge für den ganzen Rasen, passt der Rat zur geprüften Stelle nicht.
    func advice(for task: CareTask, wholeLawn: Bool) -> Advice? {
        guard !wholeLawn || seedSpot.isEmpty || !StepPlan.allowsSpot(task) else { return nil }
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
    /// Vorarbeit oder Kalender-Schritt abhaken.
    static func set(_ step: WorkStep, done: Bool, month: Int, year: Int, marks: [CareMark], context: ModelContext, badges: BadgeStore) {
        guard let prep = step.prep else {
            set(step.task, done: done, month: month, year: year, marks: marks, context: context, badges: badges)
            return
        }
        // Ein Haken von vor dem letzten Foto zählt nicht mehr und wird durch den neuen ersetzt.
        let key = PrepWork.markKey(prep, for: step.task, year: year, month: month)
        for mark in marks where mark.key == key { context.delete(mark) }
        if done {
            context.insert(CareMark(key: key, date: Heute.now))
            Haptics.success()
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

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
