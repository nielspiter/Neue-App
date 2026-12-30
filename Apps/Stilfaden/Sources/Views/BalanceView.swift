import SwiftUI
import SwiftData
import PhotoCore

/// Rechnungen der Bilanz, ohne Ansicht, damit sie sich prüfen lassen.
enum BalanceMath {
    /// Genutzt = in den letzten 90 Tagen getragen; neue Teile zählen die ersten zwei Wochen mit.
    static func used(_ pieces: [PlannerPiece], now: Date = .now) -> Int {
        pieces.filter { !WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt, now: now) }.count
    }

    /// Was man anzieht: Taschen und Zubehör zählen für sich, denn die App schlägt sie nicht vor.
    static func clothes(_ pieces: [PlannerPiece]) -> [PlannerPiece] { pieces.filter { !isExtra($0.category) } }
    static func extras(_ pieces: [PlannerPiece]) -> [PlannerPiece] { pieces.filter { isExtra($0.category) } }
    private static func isExtra(_ category: GarmentCategory) -> Bool { category == .bag || category == .accessory }

    /// Kosten pro Tragen über alle Teile mit Preis, die schon getragen wurden.
    static func averageCost(_ items: [(price: Double?, wears: Int)]) -> Double? {
        let counted = items.filter { ($0.price ?? 0) > 0 && $0.wears > 0 }
        let wears = counted.reduce(0) { $0 + $1.wears }
        guard wears > 0 else { return nil }
        return counted.reduce(0) { $0 + ($1.price ?? 0) } / Double(wears)
    }

    /// Was an einem Tag getragen wurde: Bei mehreren Einträgen gilt der letzte.
    static func lastOfDay(_ entries: [(date: Date, ids: [UUID])], in month: Date, calendar: Calendar = TextLanguage.calendar) -> [Int: [UUID]] {
        var out: [Int: (date: Date, ids: [UUID])] = [:]
        for entry in entries where calendar.isDate(entry.date, equalTo: month, toGranularity: .month) {
            let day = calendar.component(.day, from: entry.date)
            if let known = out[day], known.date > entry.date { continue }
            out[day] = entry
        }
        return out.mapValues { $0.ids }
    }
}

/// Bilanz: ein Satz, wie viel vom Schrank man trägt, der Monat als Faden mit den getragenen Kombis und was lange hing.
struct BalanceView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query private var looks: [Look]
    @Query private var events: [WearEvent]
    let start: (StartAction) -> Void
    let openToday: () -> Void
    let openResting: () -> Void

    private var average: Double? { BalanceMath.averageCost(garments.map { ($0.price, $0.wearCount) }) }
    private var clothes: [PlannerPiece] { BalanceMath.clothes(garments.map(\.piece)) }
    private var extras: [PlannerPiece] { BalanceMath.extras(garments.map(\.piece)) }
    private var used: Int { BalanceMath.used(clothes) }
    private var open: Int { Unconfirmed.count(garments.map(\.needsCheck)) }
    private var resting: [Garment] {
        garments.filter { WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt) }
            .sorted { ($0.lastWorn ?? $0.addedAt) < ($1.lastWorn ?? $1.addedAt) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    MonthCalendar(events: events, garments: garments).padding(.top, 8)
                    Hairline().padding(.top, 4)
                    if !resting.isEmpty { restingRow }
                    if let step = nextStep {
                        SectionTitle(T("road.title")).padding(.top, 18)
                        Button(action: step.action) { TapRow(title: step.title, detail: step.detail) }
                    }
                    NavigationLink { BadgesView() } label: {
                        TapRow(title: T("balance.badges"), detail: T("balance.badges.sub", badges.unlocked.count, badges.all.count))
                    }
                    if !clothes.isEmpty {
                        ShareLink(item: T("balance.share.text", used, clothes.count)) {
                            TapRow(title: T("balance.share"), symbol: "square.and.arrow.up")
                        }
                    }
                    Text(T("balance.note")).font(Face.small).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24).padding(.top, 3).padding(.bottom, 28)
            }
            // Nur für automatische Bildschirmfotos (`-shotScroll bottom`).
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScroll") == "bottom" ? .bottom : nil)
            .pageGround()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Nur Taschen oder Zubehör eingetragen: „0 von 0“ sagt nichts, dann steht nur ihre Zeile.
            if garments.isEmpty || !clothes.isEmpty {
                Text(garments.isEmpty ? T("balance.empty") : T("balance.used", used, clothes.count))
                    .font(.system(typeSize.isAccessibilitySize ? .title2 : .title, weight: .semibold)).tracking(-0.6).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if !extras.isEmpty {
                Text(T("balance.extras", BalanceMath.used(extras), extras.count)).font(.subheadline).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(costLine).font(.subheadline).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            if open > 0 {
                Text(T("unsure.balance", open)).font(Face.small).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 4)
    }

    private var costLine: String {
        if garments.isEmpty { return T("balance.empty.sub") }
        guard let average else { return T("balance.cost.none") }
        return T("balance.cost", average.money)
    }

    // MARK: Lange nicht getragen

    /// Öffnet den Schrank mit genau diesen Teilen. Zwei davon sind zu sehen.
    private var restingRow: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        return Button(action: openResting) {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("balance.resting")).font(Face.strong).foregroundStyle(Tone.ink)
                    Text(resting.contains { $0.lastWorn == nil } ? T("balance.resting.sub.never") : T("balance.resting.sub"))
                        .font(.subheadline).foregroundStyle(Tone.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                if !big { Spacer(minLength: 0) }
                HStack(spacing: 10) {
                    ForEach(Array(resting.prefix(2).reversed())) { garment in GarmentPiece(garment: garment).frame(width: 36, height: 56) }
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Hairline() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Nächster Schritt

    private struct Step { let title: String; let detail: String; let action: () -> Void }

    /// Nur der erste offene Schritt, keine Aufgabenliste.
    private var nextStep: Step? {
        let target = AppRecipe.closetTarget(OnboardingStore.load())
        if garments.count < target {
            return Step(title: T("road.closet", target), detail: T("road.closet.d", garments.count, target)) { start(.series) }
        }
        if events.isEmpty { return Step(title: T("road.wear"), detail: T("road.wear.d"), action: openToday) }
        if looks.isEmpty { return Step(title: T("road.look"), detail: T("road.look.d")) { start(.checkOutfit) } }
        if !badges.isUnlocked("sleeper"), !resting.isEmpty { return Step(title: T("road.sleeper"), detail: T("road.sleeper.d"), action: openToday) }
        return nil
    }
}

/// Der Monat am Faden: an jedem eingetragenen Tag hängt die getragene Kombi. Der Faden verbindet nur getragene Tage, die
/// aufeinander folgen; freie Tage bleiben leer. Die laufende Woche steht groß, leere Wochen sind nur eine Zeile Zahlen.
/// Antippen zeigt, was es war, und macht dessen Woche groß.
struct MonthCalendar: View {
    let events: [WearEvent]
    let garments: [Garment]
    @Environment(\.modelContext) private var context
    @State private var month = Date.now
    @State private var selectedDay: Int?
    @State private var editing: DayEdit?
    @State private var deleting: WearEvent?

    private var isCurrent: Bool { Calendar.current.isDate(month, equalTo: .now, toGranularity: .month) }

    /// Anfangsbuchstaben der Wochentage, beginnend wie im Kalender des iPhones.
    private var weekdays: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = AppLang.locale
        let names = calendar.shortStandaloneWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        return names.indices.map { String(names[($0 + first) % names.count].prefix(3)).replacingOccurrences(of: ".", with: "") }
    }

    var body: some View {
        let days = BalanceMath.lastOfDay(events.map { ($0.date, $0.garmentIDs) }, in: month)
        let plan = MonthPlan(layout: WearCalendar.layout(for: month), worn: Set(days.keys), today: today, selected: selectedDay)
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
                SectionTitle(month.formatted(.appDateTime.month(.wide).year().locale(AppLang.locale)).capitalizedFirst)
                Spacer(minLength: 8)
                arrow("chevron.left", T("month.prev")) { shift(-1) }
                arrow("chevron.right", T("month.next")) { shift(1) }.opacity(isCurrent ? 0.3 : 1).disabled(isCurrent)
            }
            HStack(spacing: 0) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, name in
                    Text(name).font(Face.small).foregroundStyle(Tone.muted).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            GeometryReader { geo in grid(plan, days: days, column: geo.size.width / 7) }
                .frame(height: plan.height)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            if days.isEmpty {
                Text(T("month.empty")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            }
            if let selectedDay {
                chosen(selectedDay)
            } else if !days.isEmpty {
                Text(T("month.hint")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .sheet(item: $editing) { DayEntryView(edit: $0) }
        .confirmationDialog(T("month.delete.confirm"), isPresented: Binding { deleting != nil } set: { if !$0 { deleting = nil } },
                            titleVisibility: .visible) {
            Button(T("month.delete"), role: .destructive) {
                if let event = deleting { withAnimation(.snappy) { Wardrobe.undo(event, context: context) } }
                deleting = nil
            }
            Button(T("common.cancel"), role: .cancel) { deleting = nil }
        }
        // Nur für automatische Bildschirmfotos (`-shotOpen dayedit|daylist`).
        .onAppear(perform: openForShot)
    }

    private func openForShot() {
        guard let shot = UserDefaults.standard.string(forKey: "shotOpen"), ["dayedit", "daylist"].contains(shot) else { return }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            let last: Date = events.map(\.date).filter { Calendar.current.isDate($0, equalTo: month, toGranularity: .month) }.max() ?? .now
            let day = Calendar.current.component(.day, from: last)
            selectedDay = day
            if shot == "dayedit" { editing = DayEdit(day: last, event: entries(day).first) }
        }
    }

    /// Der Tag im gezeigten Monat.
    private func date(_ day: Int) -> Date {
        let start = Calendar.current.dateInterval(of: .month, for: month)?.start ?? month
        return Calendar.current.date(byAdding: .day, value: day - 1, to: start) ?? month
    }

    /// Alle Einträge eines Tages, der letzte zuerst.
    private func entries(_ day: Int) -> [WearEvent] {
        let wanted = date(day)
        return events.filter { Calendar.current.isDate($0.date, inSameDayAs: wanted) }.sorted { $0.date > $1.date }
    }

    private var today: Int? { isCurrent ? Calendar.current.component(.day, from: .now) : nil }

    private func pieces(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in garments.first { $0.uid == id } } }

    @ViewBuilder
    private func chosen(_ day: Int) -> some View {
        let list = entries(day)
        VStack(alignment: .leading, spacing: 8) {
            Text(date(day).formatted(.appDateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)).capitalizedFirst)
                .font(Face.strong).foregroundStyle(Tone.ink)
            if list.isEmpty { Text(T("month.day.none")).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true) }
            ForEach(list) { event in
                let worn = pieces(event.garmentIDs)
                if worn.isEmpty {
                    Text(T("month.day.gone")).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                } else {
                    OutfitStrip(pieces: worn)
                    Text(worn.map(\.name).joined(separator: ", ")).font(Face.small).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                FlowLayout(spacing: 24) {
                    Button(T("month.edit")) { editing = DayEdit(day: event.date, event: event) }
                    Button(T("month.delete")) { deleting = event }
                }
                .buttonStyle(TextButtonStyle())
            }
            if !garments.isEmpty {
                Button(list.isEmpty ? T("month.add") : T("month.add.more")) { editing = DayEdit(day: date(day), event: nil) }
                    .buttonStyle(TextButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity)
    }

    private func grid(_ plan: MonthPlan, days: [Int: [UUID]], column: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(1...plan.count, id: \.self) { day in
                let week = plan.weeks[plan.row(day)]
                cell(day, ids: days[day], isToday: day == today, week: week)
                    .frame(width: column, height: week.height, alignment: .top)
                    .offset(x: CGFloat(plan.column(day)) * column, y: week.top)
            }
            // Der Faden geht von Hosenseite zu Hosenseite, nie quer über eine Hose.
            Twine(line: ThreadPath(line: plan.thread(column: column)), width: Self.threadWidth, ends: .both)
            if let today, plan.worn.contains(today) { needle(plan, today: today, column: column) }
        }
    }

    private static let threadWidth: CGFloat = 1.6

    /// Heute schon eingetragen: Die Nadel hängt an der heutigen Kombi. Am rechten Rand hängt sie nach unten, damit sie auf der
    /// Seite bleibt und die Kombi von gestern frei lässt.
    private func needle(_ plan: MonthPlan, today: Int, column: CGFloat) -> some View {
        let week = plan.weeks[plan.row(today)], isLast = plan.column(today) >= 6
        let start = CGPoint(x: (CGFloat(plan.column(today)) + 0.5) * column + week.reach, y: week.line)
        let head = CGPoint(x: start.x + 10, y: start.y + (isLast ? 5 : 1))
        let angle: Double = isLast ? 82 : -6
        let long: CGFloat = week.isLarge ? 36 : 22
        let line = Path { path in
            path.move(to: start)
            path.addCurve(to: head, control1: CGPoint(x: start.x + 5, y: start.y), control2: Needle.before(head, angle: angle, by: 5))
        }
        return ZStack(alignment: .topLeading) {
            Twine(line: ThreadPath(line: line), width: Self.threadWidth, ends: .start)
            Needle(x: head.x, y: head.y, angle: angle, length: long, width: 2.8)
        }
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.medium)).foregroundStyle(Tone.ink).frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityLabel(label)
    }

    private func cell(_ day: Int, ids: [UUID]?, isToday: Bool, week: MonthPlan.Week) -> some View {
        let on = selectedDay == day
        // Vergangene Tage lassen sich auch ohne Eintrag antippen, um etwas nachzutragen; kommende nicht.
        let open = ids != nil || date(day) <= .now
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selectedDay = on ? nil : day }
        } label: {
            // Abstand, damit der Kragen den dunklen Kreis von heute nicht berührt.
            VStack(spacing: week.gap) {
                Text(verbatim: "\(day)").font(ids == nil ? Face.small : Face.smallStrong).monospacedDigit()
                    .foregroundStyle(isToday ? Tone.onInk : (ids == nil ? Tone.muted : Tone.ink))
                    .underline(on && !isToday)
                    .frame(width: 28, height: MonthPlan.number)
                    .background(isToday ? Tone.ink : Color.clear, in: Circle())
                if let ids {
                    OutfitFigure(pieces: pieces(ids).map { FigurePiece($0, side: 200) }, height: week.figure, showsShoes: false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Nicht `disabled`: Das würde die Zahl im dunklen Kreis von heute grau auf grau zeigen.
        .allowsHitTesting(open)
        .accessibilityRemoveTraits(open ? [] : .isButton)
        .accessibilityLabel(ids == nil ? "\(day)" : T("month.day.worn", day))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) {
            withAnimation(.snappy) { month = next; selectedDay = nil }
        }
    }
}

/// Lage der Tage im Monat und der Weg des Fadens.
struct MonthPlan {
    /// Eine Zeile des Monats.
    struct Week {
        let top: CGFloat
        let height: CGFloat
        /// Höhe einer Figur, 0 in einer Woche ohne Eintrag.
        let figure: CGFloat
        let gap: CGFloat
        let isLarge: Bool

        private var scale: CGFloat { figure / StagePlan.bare }
        /// Höhe des Fadens im Monat: an der Hüfte der Hose, unter Hemdsaum und Manschetten.
        var line: CGFloat { top + MonthPlan.number + gap + 270 * scale }
        /// Von der Mitte der Figur bis zur Seite der Hose, wo der Faden im Stoff steckt.
        var reach: CGFloat { 52 * scale }
    }

    /// Höhe der Zahl eines Tages.
    static let number: CGFloat = 26

    let weeks: [Week]
    let leading: Int
    let count: Int
    let worn: Set<Int>
    /// Bis hierher läuft der Faden: heute, in vergangenen Monaten der letzte getragene Tag.
    let end: Int

    init(layout: (leading: Int, count: Int), worn: Set<Int>, today: Int?, selected: Int? = nil) {
        let leading = layout.leading, count = max(layout.count, 1)
        self.leading = leading
        self.count = count
        self.worn = worn
        end = worn.isEmpty ? 0 : (today ?? worn.max() ?? 0)
        func row(_ day: Int) -> Int { (leading + day - 1) / 7 }
        let filled = Set(worn.map(row))
        let current = today.map(row).flatMap { filled.contains($0) ? $0 : nil }
        let large = selected.map(row) ?? current ?? filled.max()
        var top: CGFloat = 0
        var list: [Week] = []
        for index in 0...row(count) {
            let isLarge = index == large
            let week: Week
            if !filled.contains(index) {
                week = Week(top: top, height: 30, figure: 0, gap: 0, isLarge: false)
            } else if isLarge {
                week = Week(top: top, height: 110, figure: 84, gap: 4, isLarge: true)
            } else {
                week = Week(top: top, height: 76, figure: 52, gap: 2, isLarge: false)
            }
            list.append(week)
            top += week.height
        }
        weeks = list
    }

    var height: CGFloat { weeks.reduce(0) { $0 + $1.height } }
    var rows: Int { (leading + count - 1) / 7 + 1 }
    func column(_ day: Int) -> Int { (leading + day - 1) % 7 }
    func row(_ day: Int) -> Int { (leading + day - 1) / 7 }

    /// Der Faden läuft nur zwischen zwei getragenen Tagen derselben Woche.
    func isLinked(after day: Int) -> Bool { column(day) < 6 && worn.contains(day) && worn.contains(day + 1) && day < end }

    func thread(column width: CGFloat) -> Path {
        var path = Path()
        guard end > 1 else { return path }
        for day in 1..<end where isLinked(after: day) {
            let week = weeks[row(day)]
            let x = (CGFloat(column(day)) + 0.5) * width
            path.move(to: CGPoint(x: x + week.reach, y: week.line))
            path.addLine(to: CGPoint(x: x + width - week.reach, y: week.line))
        }
        return path
    }
}

/// Abzeichen auf einer eigenen Seite, als schlichte Liste.
struct BadgesView: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(badges.all) { badge in
                    let done = badges.isUnlocked(badge.id)
                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(badge.title).font(Face.strong).foregroundStyle(done ? Tone.ink : Tone.muted)
                            Text(badge.detail).font(Face.small).foregroundStyle(Tone.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Image(systemName: done ? "checkmark" : "lock").font(.body.weight(.medium)).foregroundStyle(done ? Tone.ink : Tone.muted)
                    }
                    .padding(.vertical, 14).overlay(alignment: .bottom) { Hairline() }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(done ? T("badge.done") : T("badge.open"))
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 12)
        }
        .pageGround()
        .navigationTitle(T("balance.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
