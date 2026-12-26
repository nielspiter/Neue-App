import SwiftUI
import SwiftData
import PhotoCore

/// Das Rasenjahr: zwölf Bahnen zum Antippen, die Arbeiten des gewählten Monats, das Tagebuch, Mengenrechner und Erinnerungen.
struct CareCalendarView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query(sort: \DiaryEntry.date, order: .reverse) private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false
    let onScan: (CheckMode, String) -> Void

    @State private var path: [Route] = []
    /// Angetippte Bahn; `nil` = der laufende Monat.
    @State private var lane: Int?
    @State private var calculatorMaterial: Material?
    @State private var addingEntry = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let book = LawnBook(checks: checks, marks: marks, stand: stand)
        NavigationStack(path: $path) {
            Group {
                if isLarge { page(book) } else { page(book).bottomBar(fade: 12) { addButton } }
            }
            .rasenPage()
            .toolbar(.hidden, for: .navigationBar)
            .rasenRoutes(onScan: onScan)
        }
        .sheet(item: $calculatorMaterial) { material in
            CalculatorView(material: material).presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $addingEntry) { DiaryEntrySheet() }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotCalc YES`, `-shotDiary YES`, `-shotMonth 4`, `-shotLane 4`).
            let defaults = UserDefaults.standard
            if path.isEmpty, defaults.bool(forKey: "shotDiary") { path = [.diary] }
            if lane == nil, (1...12).contains(defaults.integer(forKey: "shotLane")) { lane = defaults.integer(forKey: "shotLane") }
            if path.isEmpty, (1...12).contains(defaults.integer(forKey: "shotMonth")) {
                path = [.month(defaults.integer(forKey: "shotMonth"), year: Heute.year)]
            }
            if defaults.bool(forKey: "shotCalc"), calculatorMaterial == nil { calculatorMaterial = .fertilizer }
        }
    }

    private func page(_ book: LawnBook) -> some View {
        let shares = book.shares
        let picked = lane ?? book.month
        let state = laneText(book.monthSteps(picked, year: book.year, wholeLawn: seedsWholeLawn), month: picked, book)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(book)
                YearField(current: book.month, progress: CGFloat(book.agenda.progress), shares: shares, first: book.firstMonth, height: isLarge ? 150 : 194,
                          wide: 72, deck: isLarge ? 42 : 50,
                          selected: picked,
                          // Bei größter Schrift steht der Stand groß beim Monat.
                          note: isLarge ? nil : state,
                          onMonth: { month in
                              Haptics.tick()
                              lane = month
                          },
                          label: { laneLabel($0, book) })
                    .padding(.top, 18)
                Text(legend(book, shares)).font(.footnote).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                if isLarge { addButton.padding(.top, 16) }
                monthBlock(picked, state, book).padding(.top, 22)
                links.padding(.top, 14)
                calculator.padding(.top, 30)
                ReminderToggle(tasks: book.tasks).wholeLine().padding(.top, 22)
                notes.wholeLine().padding(.top, 14)
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    /// Was die Bahnen zeigen; Grau und Hell nur, wenn sie im Bild auch zu sehen sind.
    private func legend(_ book: LawnBook, _ shares: [CGFloat]) -> String {
        var parts = [T("calendar.legend.lanes")]
        if YearShares.hasMissed(shares, before: book.month, first: book.firstMonth) { parts.append(T("calendar.legend")) }
        if book.firstMonth > 1 { parts.append(T("calendar.legend.start")) }
        return parts.joined(separator: " ")
    }

    /// Der gewählte Monat mit seinen Arbeiten zum Abhaken. Andere Monate: Bahn antippen oder „Alle zwölf Monate“.
    private func monthBlock(_ month: Int, _ state: String, _ book: LawnBook) -> some View {
        let steps = book.monthSteps(month, year: book.year, wholeLawn: seedsWholeLawn)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(MonthName.long(month))
                if isLarge { Text(state).font(.subheadline).foregroundStyle(Rasen.mute) }
            }
            .wholeLine()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(MonthName.long(month)), \(state)")
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("calendar.lane")
            MonthSteps(steps: steps, month: month, year: book.year, book: book, showsFocus: false).padding(.top, 4)
        }
    }

    /// „3 von 4 gemacht“.
    private func laneText(_ steps: [WorkStep], month: Int, _ book: LawnBook) -> String {
        guard !steps.isEmpty else { return T("calendar.pause") }
        let done = steps.filter(\.isDone).count
        if done == 0, month < book.firstMonth { return T("calendar.lane.before") }
        return T("calendar.lane", done, steps.count)
    }

    private func header(_ book: LawnBook) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                TitleText(T("calendar.year", String(book.year)))
                Text(T("calendar.year.d", book.doneCount, book.tasks.count)).font(.body).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            ShareLink(item: PlanText.make(tasks: book.tasks, profile: book.profile, year: book.year)) {
                RoundIcon(symbol: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("calendar.share"))
        }
    }

    /// „Oktober: Herbstdünger, Laub entfernen. 0 von 2 gemacht“.
    private func laneLabel(_ month: Int, _ book: LawnBook) -> String {
        let steps = book.monthSteps(month, year: book.year, wholeLawn: seedsWholeLawn)
        let state = laneText(steps, month: month, book)
        guard !steps.isEmpty else { return "\(MonthName.long(month)): \(state)" }
        return "\(MonthName.long(month)): \(steps.map { T($0.titleKey) }.joined(separator: ", ")). \(state)"
    }

    private var addButton: some View {
        Button { addingEntry = true } label: { Label(T("diary.log"), systemImage: "plus") }
            .buttonStyle(PillStyle())
            .accessibilityIdentifier("calendar.log")
    }

    /// Der letzte Eintrag im Tagebuch, leer ohne Einträge.
    private var lastWork: String { DiaryItem.merge(marks: marks, entries: entries).first?.title ?? "" }

    private var links: some View {
        VStack(spacing: 0) {
            linkLine(.diary, T("home.diary"), value: lastWork)
            linkLine(.year, T("calendar.all"))
            if !checks.isEmpty { linkLine(.findings, T("findings.title"), value: "\(checks.count)") }
            Hairline()
        }
    }

    private func linkLine(_ route: Route, _ title: String, value: String = "") -> some View {
        VStack(spacing: 0) {
            Hairline()
            NavigationLink(value: route) { LinkRow(title: title, value: value) }.buttonStyle(.plain)
        }
        .wholeLine()
    }

    private var calculator: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("calc.title"))
                Text(T("calc.sub")).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 4)
            }
            .wholeLine()
            ForEach(Material.allCases) { material in
                VStack(spacing: 0) {
                    if material != Material.allCases.first { Hairline() }
                    Button { calculatorMaterial = material } label: { LinkRow(title: T("material.\(material.rawValue)")) }.buttonStyle(.plain)
                }
                .wholeLine()
            }
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 8) {
            if Hemisphere.isSouthern() { Text(T("calendar.southern")) }
            Text(T("calendar.source", CareCalendar.tableVersion))
        }
        .font(.footnote)
        .foregroundStyle(Rasen.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Alle zwölf Monate untereinander, auch für alle, die schmale Bahnen schlecht treffen.
struct YearListView: View {
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false

    var body: some View {
        let book = LawnBook(checks: checks, marks: marks, stand: stand)
        ScrollView {
            VStack(spacing: 0) {
                ForEach(1...12, id: \.self) { month in
                    if month > 1 { Hairline() }
                    NavigationLink(value: Route.month(month, year: book.year)) {
                        row(month, book)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 12)
        }
        .rasenSubpage(T("calendar.year", String(book.year)))
    }

    private func row(_ month: Int, _ book: LawnBook) -> some View {
        let tasks = CareCalendar.tasks(in: month, of: book.tasks)
        return MonthRow(line: MonthLine(month: month, year: book.year, tasks: tasks),
                        titles: book.titles(tasks, month: month, year: book.year, wholeLawn: seedsWholeLawn, openOnly: false))
    }
}

/// Ein Monat: seine Schritte mit Menge, zum Abhaken und zum Öffnen.
struct MonthView: View {
    let month: Int
    let year: Int
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false

    var body: some View {
        let book = LawnBook(checks: checks, marks: marks, stand: stand)
        let steps = book.monthSteps(month, year: year, wholeLawn: seedsWholeLawn)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                StripView(height: 96, progress: progress(steps, book), rest: rest(book), showsMower: isNow).padding(.horizontal, -Rasen.margin)
                TitleText(MonthName.long(month)).padding(.top, 14)
                if steps.isEmpty {
                    Text(T("calendar.rest")).font(.body).foregroundStyle(Rasen.mute).padding(.top, 6)
                }
                MonthSteps(steps: steps, month: month, year: year, book: book).padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 24)
        }
        .rasenSubpage(String(year))
    }

    /// `nil` = nichts mehr offen, die Bahn ist ganz gemäht.
    private func progress(_ steps: [WorkStep], _ book: LawnBook) -> CGFloat? {
        if steps.isEmpty, isBeforeStart(book) { return 0 }
        let done = steps.filter(\.isDone).count
        guard done < steps.count else { return nil }
        let share = CGFloat(done) / CGFloat(steps.count)
        return isNow ? 0.25 + 0.5 * share : share
    }

    private var isNow: Bool { year == Heute.year && month == Heute.month }
    private var isPast: Bool { (year, month) < (Heute.year, Heute.month) }

    private func isBeforeStart(_ book: LawnBook) -> Bool { year == book.year && month < book.firstMonth }

    /// Vor dem ersten Start leer, vorbei grau, sonst hoch.
    private func rest(_ book: LawnBook) -> GrassKind? {
        if isBeforeStart(book) { return nil }
        return isPast ? .faded : .tall
    }
}

/// Die Arbeiten eines Monats: Kreis zum Abhaken, Name, Menge oder Zeitfenster, Tipp öffnet den Schritt.
struct MonthSteps: View {
    let steps: [WorkStep]
    let month: Int
    let year: Int
    let book: LawnBook
    /// „Wichtig für dich“ unter besonders passenden Schritten.
    var showsFocus = true
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false

    var body: some View {
        VStack(spacing: 0) {
            ForEach(steps) { step in
                VStack(spacing: 0) {
                    if step.id != steps.first?.id { Hairline() }
                    row(step)
                }
                .wholeLine()
            }
        }
    }

    private func row(_ step: WorkStep) -> some View {
        let task = step.task
        let done = step.isDone
        return HStack(spacing: 8) {
            Button {
                CareMarks.set(step, done: !done, month: month, year: year, marks: book.marks, context: context, badges: badges)
            } label: {
                Image(systemName: done ? "checkmark" : "circle")
                    .font(.title3.weight(done ? .semibold : .regular))
                    .foregroundStyle(done ? Rasen.halm : Rasen.quiet)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.leading, -10)
            .accessibilityLabel(done ? T("step.undo") : T("step.markDone", T(step.titleKey)))
            NavigationLink(value: Route.step(task.id, month: month, year: year)) {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T(step.titleKey)).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                        if step.prep == nil { Text(detail(task)).font(.subheadline).foregroundStyle(Rasen.mute) }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.vertical, 10)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Menge, wenn es eine gibt; dazu ob der Schritt zu diesem Rasen besonders passt.
    private func detail(_ task: CareTask) -> String {
        var parts: [String] = []
        if let plan = book.plan(task, wholeLawn: seedsWholeLawn) {
            parts.append(T(plan.material.isWater ? "amount.week" : "home.amountFor", plan.text, Int(plan.area)))
        } else {
            parts.append(MonthSpan.text(task.months))
        }
        if showsFocus, task.isFocus { parts.append(T("calendar.focus")) }
        return parts.joined(separator: "\n")
    }
}

/// Mengenrechner: Fläche bestätigen, Wert von der Packung einstellen, Gesamtmenge mit Warnung bei zu viel.
struct CalculatorView: View {
    @Environment(\.dismiss) private var dismiss
    let material: Material

    @State private var area: Double = LawnProfile(answers: OnboardingStore.load()).area
    @State private var perSquareMeter: Double

    init(material: Material) {
        self.material = material
        _perSquareMeter = State(initialValue: PackValue.value(material))
    }

    private var result: Calculator.Result { Calculator.compute(material, perSquareMeter: perSquareMeter, area: area) }
    private var unit: String { material.isWater ? T("calc.unit.water") : T("calc.unit.grams") }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    amounts
                    Hairline().padding(.top, 14)
                    Text(T("calc.hint.\(material.rawValue)")).font(.body).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                }
                .padding(.horizontal, Rasen.margin)
                .padding(.bottom, 24)
            }
            .rasenSubpage(T("material.\(material.rawValue)"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .onChange(of: perSquareMeter) { _, new in
                PackValue.save(new, for: material)
                Stand.bump()
            }
        }
    }

    /// Gleiche Bauform wie auf der Schritt-Seite: große Menge, darunter Fläche und Menge je m² mit Minus und Plus.
    private var amounts: some View {
        let parts = Calculator.parts(material, total: result.total)
        let perText = material.isWater ? T("plan.per.water", Int(perSquareMeter)) : "\(Int(perSquareMeter)) g"
        return VStack(alignment: .leading, spacing: 10) {
            BigNumber(parts.value, parts.unit, size: 84)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(T("calc.total")) \(parts.value) \(parts.unit)")
            AmountStepper(value: "\(Calculator.number(area)) m²", hint: T("calc.area"), label: T("calc.area")) { up in changeArea(up: up) }
            AmountStepper(value: perText, hint: T("calc.per"), label: T("calc.per")) { up in changePer(up: up) }
            if result.warns { note(T("calc.warn.\(material.rawValue)"), color: Rasen.warn) }
            note(T("calc.per.footer", Int(material.perSquareMeter), unit), color: Rasen.mute)
        }
    }

    private func changeArea(up: Bool) { area = max(StepPlan.changedArea(area, up: up), 5) }

    private func changePer(up: Bool) {
        let next = perSquareMeter + (up ? material.step : -material.step)
        perSquareMeter = min(max(next, material.range.lowerBound), material.range.upperBound)
    }

    private func note(_ text: String, color: Color) -> some View {
        Text(text).font(.footnote).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
    }
}

/// Der Jahresplan als Text zum Teilen oder Drucken (frei, auch ohne Abo).
enum PlanText {
    static func make(tasks: [CareTask], profile: LawnProfile, year: Int) -> String {
        var lines = [T("share.title", String(year)), T("share.sub", Int(profile.area), T("use.\(profile.use.rawValue)")), ""]
        for month in 1...12 {
            let monthTasks = CareCalendar.tasks(in: month, of: tasks)
            guard !monthTasks.isEmpty else { continue }
            lines.append(MonthName.long(month).uppercased())
            for task in monthTasks {
                var line = "• " + T(task.titleKey)
                if let material = task.material, task.id != "soil_test" {
                    let total = Calculator.compute(material, perSquareMeter: PackValue.value(material), area: profile.area).total
                    line += " (" + Calculator.format(material, total: total) + ")"
                }
                lines.append(line)
            }
            lines.append("")
        }
        lines.append(T("calendar.source", CareCalendar.tableVersion))
        return lines.joined(separator: "\n")
    }
}
