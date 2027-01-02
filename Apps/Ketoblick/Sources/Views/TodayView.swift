import SwiftUI
import SwiftData
import PhotoCore

/// Start: die Dose des Tages. Was gegessen wurde, liegt als Foto darin; in der Leere steht, was noch passt.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let onScan: () -> Void
    let onNoPhoto: () -> Void
    @State private var editMeal: KetoMeal?
    @State private var saveFailed = false
    @State private var repeatGuard = DoubleTapGuard()
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Läuft mit, damit nach Mitternacht nichts von gestern als „Heute“ stehen bleibt.
    private var now: Date { DayClock.shared.now }
    private var today: [KetoMeal] { meals.on(max(now, .now)) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neue Gestaltung auf kleinen iPhones: Die Dose ist niedriger, damit zwei Einträge samt Eiweiß und Fett ganz über den Knöpfen stehen.
    private var isCompact: Bool { isBold && !isLarge && SmallPhone.isCurrent }
    @State private var headerHeight: CGFloat = 63
    /// Sichtbare Höhe ohne die Leiste „Rückgängig“ (neue Gestaltung): Kommt sie dazu, springt nichts.
    @State private var viewport: CGFloat = 0
    /// Neue Gestaltung, solange noch nie etwas eingetragen wurde.
    private var showsFirstDay: Bool { FirstDay.shows(LookVariant.shown(lookRaw), hasMeals: !meals.isEmpty, plan: planStore.plan) }

    /// Neue Gestaltung: Jede Zeile steht ganz über den Knöpfen oder beginnt erst darunter.
    private var showsWholeRows: Bool { LookVariant.shown(lookRaw) == .bold && !isLarge && !showsFirstDay }

    var body: some View {
        Group {
            if showsWholeRows { wholeRows } else { plainPage }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
        .bottomActions(isFixed: !isLarge) { AddButtons(onScan: onScan, onNoPhoto: onNoPhoto) }
        .pageGround()
        .sheet(item: $editMeal) { ManualAddSheet(editing: $0) }
        .saveFailedAlert($saveFailed)
    }

    private var wholeRows: some View {
        GeometryReader { geo in
            ScrollView {
                // 8 Punkte Rand oben; die letzten Punkte über den Knöpfen laufen weich aus, dort soll keine Zeile enden.
                WholeBlocks(viewport: max((viewport > 0 ? viewport : geo.size.height) - 8 - 14, 1)) {
                    VStack(alignment: .leading, spacing: 0) { top }
                    eatenRows
                    againRows
                    notes
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metric.margin)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .onChange(of: geo.size.height, initial: true) { _, height in viewport = max(viewport, height) }
        }
    }

    @ViewBuilder
    private var eatenRows: some View {
        let list: [KetoMeal] = today.reversed()
        ForEach(list) { meal in
            let isFirst: Bool = meal.id == list.first?.id
            VStack(spacing: 0) {
                if !isFirst { Hairline() }
                MealRow(meal: meal, showsSource: false, isClear: true) { editMeal = meal }
            }
            .padding(.top, isFirst ? (isCompact ? 12 : 28) : 0)
        }
        // Eiweiß und Fett gehören zusammen: beide oder keins.
        if !list.isEmpty { nutrients.padding(.top, isCompact ? 10 : 16) }
    }

    @ViewBuilder
    private var againRows: some View {
        let list: [KetoMeal] = recent
        ForEach(list) { meal in
            let isFirst: Bool = meal.id == list.first?.id
            VStack(alignment: .leading, spacing: 0) {
                if isFirst { againTitle } else { Hairline() }
                againRow(meal)
            }
            .padding(.top, isFirst ? 28 : 0)
        }
    }

    private var plainPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if showsFirstDay, let limit = planStore.limit {
                    FirstDayView(limit: limit, onScan: onScan, onNoPhoto: onNoPhoto)
                    notes
                } else {
                    page
                }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    /// Kopf, Dose und Schutzhinweise.
    @ViewBuilder
    private var top: some View {
        header
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, height in headerHeight = height }
                }
            }
        TodayBox(meals: today, limit: planStore.limit, height: isCompact ? CompactBox.height(header: headerHeight) : nil, isBold: isBold)
            .padding(.top, isLarge ? 12 : 16)
        if let plan = planStore.plan, plan.hasCaution {
            PlanCautions(plan: plan).padding(.top, 24)
        }
    }

    @ViewBuilder
    private var page: some View {
        top
        if isLarge { AddButtons(onScan: onScan, onNoPhoto: onNoPhoto).padding(.top, 24) }
        eaten
        if !recent.isEmpty { again }
        notes
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(max(now, .now).formatted(Date.FormatStyle.dateTime.weekday(weekday).day().month(.wide).gregorian))
                .font(.subheadline)
                .foregroundStyle(Tone.mute)
            PageTitle(title)
        }
    }

    private var weekday: Date.FormatStyle.Symbol.Weekday { isLarge ? .abbreviated : .wide }

    private var title: String {
        T(DayHeadline.key(net: today.totals.netCarbs, limit: planStore.limit, isEmpty: today.isEmpty, isLarge: isLarge))
    }

    // MARK: Gegessen

    @ViewBuilder
    private var eaten: some View {
        if !today.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge { SectionTitle(T("today.meals")).padding(.bottom, 6) }
                MealList(meals: Array(today.reversed()), showsSource: false) { editMeal = $0 }
                nutrients.padding(.top, 16)
            }
            .padding(.top, 28)
        }
    }

    private var nutrients: some View {
        let totals = today.totals
        let plan = planStore.plan
        return VStack(spacing: 6) {
            nutrient(T("macro.protein"), amount(totals.protein, target: plan?.shownProtein))
            nutrient(T("macro.fat"), amount(totals.fat, target: plan?.shownFat))
        }
    }

    private func amount(_ value: Double, target: Double?) -> String {
        let isEstimate = today.containsEstimate
        if let target { return isEstimate ? T("unit.of.approx", value.whole, target.whole) : T("unit.of", value.whole, target.whole) }
        return isEstimate ? T("unit.g.approx", value.whole) : T("unit.g", value.whole)
    }

    private func nutrient(_ title: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title)
                Spacer(minLength: 12)
                Text(value).monospacedDigit()
            }
            VStack(alignment: .leading) {
                Text(title)
                Text(value).monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.body)
        .foregroundStyle(isBold ? Tone.quiet : Tone.mute)
        .accessibilityElement(children: .combine)
    }

    // MARK: Noch einmal

    /// Häufige Mahlzeiten der letzten Wochen, mit einem Tipp wieder eingetragen.
    private var recent: [KetoMeal] {
        let earlier = meals.filter { $0.dayKey() != DayKey.key(max(now, .now)) && !$0.name.isEmpty }.sorted { $0.date > $1.date }
        let counts = Dictionary(earlier.map { ($0.name.lowercased(), 1) }, uniquingKeysWith: +)
        var seen = Set<String>()
        let unique = earlier.filter { seen.insert($0.name.lowercased()).inserted }
        let ranked = unique.enumerated().sorted { a, b in
            let left = counts[a.element.name.lowercased()] ?? 0
            let right = counts[b.element.name.lowercased()] ?? 0
            return left == right ? a.offset < b.offset : left > right
        }
        return ranked.prefix(6).map { $0.element }
    }

    private var again: some View {
        VStack(alignment: .leading, spacing: 0) {
            againTitle
            ForEach(recent) { meal in
                if meal.id != recent.first?.id { Hairline() }
                againRow(meal)
            }
        }
        .padding(.top, 28)
    }

    private var againTitle: some View {
        Text(T("today.again")).font(.subheadline).foregroundStyle(Tone.mute).accessibilityAddTraits(.isHeader)
    }

    private func againRow(_ meal: KetoMeal) -> some View {
        Button { repeatMeal(meal) } label: {
            ValueRow(meal.name) {
                HStack(spacing: 10) {
                    Text(meal.netText)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(Tone.text)
                    Image(systemName: "plus").font(.title3.weight(.medium)).foregroundStyle(Tone.ink)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("today.again.a11y", meal.name))
    }

    private func repeatMeal(_ meal: KetoMeal) {
        guard repeatGuard.allows(meal.id) else { return }
        context.insert(meal.repeated())
        guard context.commit() else {
            saveFailed = true
            return
        }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !today.isEmpty {
                nutrient(T("macro.fiber"), amount(today.totals.fiber, target: nil))
                Text(T("today.longpress")).font(.footnote).foregroundStyle(Tone.mute)
            }
            if planStore.limit != nil { Text(T("today.measureHint")).font(.footnote).foregroundStyle(Tone.mute) }
            if let plan = planStore.plan, plan.showsLowWeightNote { Text(T("body.hint.bmi")).font(.footnote).foregroundStyle(Tone.mute) }
            MedicalDisclaimer(text: T("disclaimer"))
        }
        .padding(.top, 28)
    }
}

/// Höhe der Dose auf kleinen iPhones. Eine zweizeilige Überschrift (Englisch, Polnisch) nimmt sie der Dose ab, nicht den Einträgen.
/// So stehen auf dem iPhone SE zwei Einträge mit Eiweiß und Fett über den Knöpfen.
enum CompactBox {
    static func height(header: CGFloat) -> CGFloat { min(max(271 - header, 168), 208) }

    /// Größe der freien Zahl in der niedrigen Dose: Über und unter den vier Zeilen bleiben mindestens 10 Punkte bis zum Rand.
    static func number(inner: CGFloat) -> CGFloat { min(104, max(inner * 0.62 - 39, 40)) }
}

/// Die Dose eines Tages mit der freien Menge in der Leere. Was in der Dose keinen Platz hat, steht darunter.
struct TodayBox: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let meals: [KetoMeal]
    /// Tagesgrenze; `nil` = nur die Summe, nichts „frei“ und nichts „drüber“.
    let limit: Double?
    /// Eigene Höhe der Dose; `nil` = die übliche.
    var height: CGFloat?
    /// Neue Gestaltung: Gerichte bleiben im Fach erkennbar, kleine Angaben sind dunkler.
    var isBold = false

    private var style: BoxStyle {
        var style: BoxStyle = isLarge ? BoxStyle(rim: 10, radius: 42) : BoxStyle()
        style.showsDish = isBold
        return style
    }

    private var budget: Double { limit ?? BoxScale.open(net) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var net: Double { meals.totals.netCarbs }
    private var free: Double { budget - net }
    private var isOver: Bool { limit.map { CarbLight.forDay(netCarbs: net, budget: $0) != .green } ?? false }
    private var isEstimate: Bool { meals.containsEstimate }
    /// Frei am oberen und unteren Ende der Schätzung.
    private var freeRange: (low: Double, high: Double) {
        let range = meals.netRange
        return (max(budget - range.high, 0), max(budget - range.low, 0))
    }
    private var overRange: (low: Double, high: Double) {
        let range = meals.netRange
        return (max(range.low - budget, 0), max(range.high - budget, 0))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LunchBox(tiles: tiles, budget: budget, style: style) { tile, size in
                caption(tile, size)
            } free: { size in
                freeLabel(size)
            }
            .frame(height: height ?? (isLarge ? 172 : 304))
            // Die Zahl in der Dose hat eine feste Größe; bei großer Schrift steht der Text darunter und wächst voll mit.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            if isLarge || needsLine { below.padding(.top, isLarge ? 12 : 20) }
            if isOver {
                Text(T("box.tomorrow")).font(.body).foregroundStyle(Tone.mute).padding(.top, isLarge ? 8 : 20)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var tiles: [BoxTile] {
        var list = meals.tiles
        // Auf dem Fach, das hinausragt, steht unten der Überstand.
        if isOver, let index = list.lastIndex(where: { $0.net >= BoxLayout.smallestMeal }) { list[index].hasCaption = true }
        return list
    }
    private var last: BoxTile? { tiles.last { $0.net >= BoxLayout.smallestMeal } }

    /// Das letzte Fach ist zu schmal für die Beschriftung oder die Leere zu eng: Dann steht der Wert unter der Dose.
    private var needsLine: Bool {
        if limit == nil { return !meals.isEmpty }
        if isOver { return (last?.net ?? 0) / max(net, 1) < 0.45 }
        return free >= 0.5 && free / max(budget, 1) < 0.21
    }

    private var overText: String { isEstimate ? T("box.overBy.approx", (-free).whole) : T("box.overBy", (-free).whole) }

    // MARK: In der Dose

    @ViewBuilder
    private func freeLabel(_ size: CGSize) -> some View {
        let value = max(free, 0)
        if limit == nil || isOver || value < 0.5 {
            EmptyView()
        } else if isLarge, size.width >= 110 {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                digits(value.whole, size: 112)
                Text("g").font(.system(size: 40, weight: .medium))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .foregroundStyle(Tone.ink)
            .padding(.horizontal, 6)
        } else if size.width >= 200 {
            VStack(spacing: 2) {
                // In einer niedrigeren Dose wird die Zahl kleiner, damit alle Zeilen hineinpassen.
                freeUnit(value, size: height == nil ? min(104, size.height * 0.47) : CompactBox.number(inner: size.height))
                Text(T("box.net")).font(.body).foregroundStyle(Tone.text)
                if isEstimate { estimated }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 6)
        } else if size.width >= 110 {
            freeUnit(value, size: 60)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 4)
        } else if size.width >= 60 {
            VStack(spacing: 1) {
                Text(isEstimate ? T("unit.g.approx", value.whole) : T("unit.g", value.whole)).font(.title3.weight(.semibold))
                Text(T("box.free.word")).font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(Tone.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        }
    }

    /// „23 g frei“ als eine Einheit in Aubergine: So steht nur, was noch frei ist, nie etwas Gegessenes.
    private func freeUnit(_ value: Double, size: CGFloat) -> some View {
        VStack(spacing: -size * 0.05) {
            HStack(alignment: .firstTextBaseline, spacing: size * 0.06) {
                digits(value.whole, size: size)
                Text("g").font(.system(size: size * 0.42, weight: .medium))
            }
            Text(T("box.free.word")).font(.system(size: max(size * 0.27, 17), weight: .semibold))
        }
        .foregroundStyle(Tone.ink)
    }

    private func digits(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size, weight: .light))
            .tracking(-size * 0.03)
            .monospacedDigit()
            .contentTransition(.numericText())
    }

    private var estimated: some View {
        Text(T("box.estimated", freeRange.low.whole, freeRange.high.whole)).font(.subheadline).foregroundStyle(isBold ? Tone.quiet : Tone.mute)
    }

    /// Über dem Budget: „11 g drüber“ auf dem Fach, das hinausragt.
    @ViewBuilder
    private func caption(_ tile: BoxTile, _ size: CGSize) -> some View {
        if isOver, tile.id == last?.id, size.width >= 140, size.height >= 130 {
            TileCaption(onPhoto: tile.image != nil, onParts: tile.showsParts(in: size)) {
                Text(overText)
                    .font(.system(size: 40, weight: .regular))
                    .monospacedDigit()
                if isEstimate { Text(T("box.estimated", overRange.low.whole, overRange.high.whole)).font(.subheadline) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    // MARK: Unter der Dose

    @ViewBuilder
    private var below: some View {
        VStack(alignment: .leading, spacing: 2) {
            if limit == nil {
                if !meals.isEmpty {
                    Text(T("unit.net", (isEstimate ? "≈ " : "") + net.whole)).font(.title3)
                    if isEstimate { Text(T("box.estimated", meals.netRange.low.whole, meals.netRange.high.whole)).foregroundStyle(Tone.mute) }
                }
            } else if isOver {
                Text(overText).font(.title3)
                if isEstimate { Text(T("box.estimated", overRange.low.whole, overRange.high.whole)).foregroundStyle(Tone.mute) }
            } else if free >= 0.5 {
                Text(isLarge ? T("box.free.net") : T("box.freeLine", (isEstimate ? "≈ " : "") + free.whole)).font(isLarge ? .title3 : .body)
                if isEstimate { Text(T("box.estimated", freeRange.low.whole, freeRange.high.whole)).foregroundStyle(Tone.mute) }
            }
        }
        .font(.body)
        .foregroundStyle(Tone.text)
    }

    private var spoken: String {
        guard limit != nil else {
            let range = meals.netRange
            return meals.isEmpty ? T("box.empty") : isEstimate ? T("row.range.a11y", range.low.whole, range.high.whole) : T("unit.net", net.whole)
        }
        var parts = [T("box.a11y", net.whole, budget.whole)]
        parts.append(isOver ? overText : T("box.freeLine", max(free, 0).whole))
        if isEstimate {
            let range = isOver ? overRange : freeRange
            parts.append(T("box.estimated", range.low.whole, range.high.whole))
        }
        if isOver { parts.append(T("box.tomorrow")) }
        return parts.joined(separator: ", ")
    }
}
