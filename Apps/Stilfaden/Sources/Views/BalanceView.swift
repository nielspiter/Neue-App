import SwiftUI
import SwiftData
import PhotoCore

/// Rechnungen der Bilanz, ohne Ansicht, damit sie sich prüfen lassen.
enum BalanceMath {
    /// Genutzt = in den letzten 90 Tagen getragen; neue Teile zählen die ersten zwei Wochen mit.
    static func used(_ pieces: [PlannerPiece], now: Date = .now) -> Int {
        pieces.filter { !WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt, now: now) }.count
    }

    /// Kosten pro Tragen über alle Teile mit Preis, die schon getragen wurden.
    static func averageCost(_ items: [(price: Double?, wears: Int)]) -> Double? {
        let counted = items.filter { ($0.price ?? 0) > 0 && $0.wears > 0 }
        let wears = counted.reduce(0) { $0 + $1.wears }
        guard wears > 0 else { return nil }
        return counted.reduce(0) { $0 + ($1.price ?? 0) } / Double(wears)
    }

    /// Was an einem Tag getragen wurde: Bei mehreren Einträgen gilt der letzte.
    static func lastOfDay(_ entries: [(date: Date, ids: [UUID])], in month: Date, calendar: Calendar = .current) -> [Int: [UUID]] {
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
    private var used: Int { BalanceMath.used(garments.map(\.piece)) }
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
                    MonthCalendar(events: events, garments: garments).padding(.top, 14)
                    Hairline().padding(.top, 10)
                    if !resting.isEmpty { restingRow }
                    if let step = nextStep {
                        SectionTitle(T("road.title")).padding(.top, 28)
                        Button(action: step.action) { TapRow(title: step.title, detail: step.detail) }
                    }
                    NavigationLink { BadgesView() } label: {
                        TapRow(title: T("balance.badges"), detail: T("balance.badges.sub", badges.unlocked.count, badges.all.count))
                    }
                    if !garments.isEmpty {
                        ShareLink(item: T("balance.share.text", used, garments.count)) {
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
            Text(garments.isEmpty ? T("balance.empty") : T("balance.used", used, garments.count))
                .font(.system(typeSize.isAccessibilitySize ? .title2 : .title, weight: .semibold)).tracking(-0.6).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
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
                HStack(spacing: 14) {
                    ForEach(Array(resting.prefix(2).reversed())) { garment in GarmentPiece(garment: garment).frame(width: 42, height: 68) }
                }
            }
            .padding(.vertical, 14)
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

/// Der Monat am Faden: an jedem eingetragenen Tag hängt die getragene Kombi. Zwischen zwei getragenen Tagen ist der
/// Faden kräftig, sonst nur ein Hauch. Antippen zeigt, was es war.
struct MonthCalendar: View {
    let events: [WearEvent]
    let garments: [Garment]
    @State private var month = Date.now
    @State private var selectedDay: Int?

    static let rowHeight: CGFloat = 82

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
        let plan = MonthPlan(layout: WearCalendar.layout(for: month), worn: Set(days.keys), today: today)
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
                SectionTitle(month.formatted(.dateTime.month(.wide).year().locale(AppLang.locale)).capitalizedFirst)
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
                .frame(height: CGFloat(plan.rows) * Self.rowHeight)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            if days.isEmpty {
                Text(T("month.empty")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            }
            if let selectedDay { chosen(days[selectedDay] ?? []) }
        }
    }

    private var today: Int? { isCurrent ? Calendar.current.component(.day, from: .now) : nil }

    private func pieces(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in garments.first { $0.uid == id } } }

    @ViewBuilder
    private func chosen(_ ids: [UUID]) -> some View {
        let worn = pieces(ids)
        VStack(alignment: .leading, spacing: 8) {
            if worn.isEmpty {
                Text(T("month.day.gone")).font(Face.body).foregroundStyle(Tone.muted)
            } else {
                OutfitStrip(pieces: worn)
                Text(worn.map(\.name).joined(separator: ", ")).font(Face.small).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .transition(.opacity)
    }

    private func grid(_ plan: MonthPlan, days: [Int: [UUID]], column: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ThreadPath(line: plan.pale(column: column, row: Self.rowHeight))
                .stroke(Tone.thread.opacity(0.35), lineWidth: 1).accessibilityHidden(true)
            Twine(line: ThreadPath(line: plan.strong(column: column, row: Self.rowHeight)), width: 2.6)
            ForEach(1...plan.count, id: \.self) { day in
                cell(day, ids: days[day], isToday: day == today)
                    .frame(width: column, height: Self.rowHeight, alignment: .top)
                    .offset(x: CGFloat(plan.column(day)) * column, y: CGFloat(plan.row(day)) * Self.rowHeight)
            }
            if let today, !plan.worn.isEmpty {
                // Die Nadel steckt am heutigen Tag; am rechten Rand zeigt sie nach links. Der Faden läuft bis ins Öhr.
                let right = plan.column(today) >= 6
                let middle = (CGFloat(plan.column(today)) + 0.5) * column, top = CGFloat(plan.row(today)) * Self.rowHeight
                Twine(line: ThreadPath(line: Path { path in
                    path.move(to: CGPoint(x: middle, y: top + (plan.worn.contains(today) ? 53 : 61)))
                    path.addLine(to: CGPoint(x: middle + (right ? -24 : 24), y: top + 55))
                }), width: 2.6)
                Needle(x: (CGFloat(plan.column(today)) + 0.5) * column + (right ? -20 : 20),
                       y: CGFloat(plan.row(today)) * Self.rowHeight + 55, angle: right ? 186 : -6, length: 58, width: 3.8)
            }
        }
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.body.weight(.medium)).foregroundStyle(Tone.ink).frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityLabel(label)
    }

    private func cell(_ day: Int, ids: [UUID]?, isToday: Bool) -> some View {
        let on = selectedDay == day
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selectedDay = on ? nil : day }
        } label: {
            VStack(spacing: 1) {
                Text(verbatim: "\(day)").font(ids == nil ? Face.small : Face.smallStrong).monospacedDigit()
                    .foregroundStyle(isToday ? Tone.onInk : (ids == nil ? Tone.muted : Tone.ink))
                    .underline(on && !isToday)
                    .frame(width: 28, height: 26)
                    .background(isToday ? Tone.ink : Color.clear, in: Circle())
                if let ids {
                    OutfitFigure(pieces: pieces(ids).map { FigurePiece($0, side: 200) }, height: 56, showsShoes: false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Nicht `disabled`: Das würde die Zahl im dunklen Kreis von heute grau auf grau zeigen.
        .allowsHitTesting(ids != nil)
        .accessibilityRemoveTraits(ids == nil ? .isButton : [])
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
    let leading: Int
    let count: Int
    let worn: Set<Int>
    /// Bis hierher läuft der Faden: heute, in vergangenen Monaten der letzte getragene Tag.
    let end: Int

    init(layout: (leading: Int, count: Int), worn: Set<Int>, today: Int?) {
        leading = layout.leading
        count = max(layout.count, 1)
        self.worn = worn
        end = worn.isEmpty ? 0 : (today ?? worn.max() ?? 0)
    }

    var rows: Int { (leading + count - 1) / 7 + 1 }
    func column(_ day: Int) -> Int { (leading + day - 1) % 7 }
    func row(_ day: Int) -> Int { (leading + day - 1) / 7 }

    /// Kräftig ist der Faden nur zwischen zwei getragenen Tagen derselben Woche.
    func isStrong(after day: Int) -> Bool { column(day) < 6 && worn.contains(day) && worn.contains(day + 1) && day < end }

    func strong(column width: CGFloat, row height: CGFloat) -> Path { path(width, height, strong: true) }
    func pale(column width: CGFloat, row height: CGFloat) -> Path { path(width, height, strong: false) }

    private func path(_ width: CGFloat, _ height: CGFloat, strong: Bool) -> Path {
        var path = Path()
        guard end > 1 else { return path }
        func spot(_ day: Int) -> CGPoint {
            // An freien Tagen hängt der Faden etwas tiefer.
            CGPoint(x: (CGFloat(column(day)) + 0.5) * width, y: CGFloat(row(day)) * height + 53 + (worn.contains(day) ? 0 : 8))
        }
        for day in 1..<end where isStrong(after: day) == strong {
            let from = spot(day)
            if column(day) == 6 {
                // Am Wochenende läuft er rechts hinaus und links in der nächsten Reihe wieder herein.
                let next = spot(day + 1)
                path.move(to: from)
                path.addLine(to: CGPoint(x: from.x + width / 2 + 24, y: from.y))
                path.move(to: CGPoint(x: -24, y: next.y + 4))
                path.addCurve(to: next, control1: CGPoint(x: -10, y: next.y + 4), control2: CGPoint(x: next.x - 16, y: next.y))
            } else {
                let to = spot(day + 1)
                path.move(to: from)
                path.addCurve(to: to, control1: CGPoint(x: from.x + 16, y: from.y), control2: CGPoint(x: to.x - 16, y: to.y))
            }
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
