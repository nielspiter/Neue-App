import SwiftUI
import SwiftData
import Charts
import PhotoCore

// Nährstoff-Übersicht: ein Ort für alles jenseits der vier Hauptwerte. Erreichbar aus dem Tagebuch (Tageszeile unter den
// vier Tageswerten) und aus Fortschritt › Einblicke (Karte unter den Kacheln). Von dort führt jede Zeile zur Detailseite
// mit Verlauf, Richtwert, Tageszeit und größten Quellen. Die vier Hauptwerte führen zu ihren bekannten Einblick-Seiten.

/// Zeitraum der Übersicht.
enum NutrientScope: String, CaseIterable, Identifiable {
    case day, week, month

    var id: String { rawValue }
    var title: String { T("nutrx.scope.\(rawValue)") }
    var days: Int {
        switch self {
        case .day: return 1
        case .week: return 7
        case .month: return 30
        }
    }
}

/// Schlüssel eines Nährstoffs für Navigation und Blätter.
struct NutrientKeyItem: Identifiable, Hashable {
    let id: String
}

extension ScreenshotSupport {
    /// `-openNutrients YES`: auf „Fortschritt“ ist die Nährstoff-Übersicht gleich offen.
    static var opensNutrients: Bool { UserDefaults.standard.bool(forKey: "openNutrients") }
    /// `-openNutrient calcium`: in der Übersicht ist dieser Nährstoff gleich offen.
    static var openNutrient: String? { UserDefaults.standard.string(forKey: "openNutrient") }
}

/// Texte zur Datenlage, gleich in Übersicht, Detailseite, Tagebuch und Einblicke.
enum NutrientText {
    static func coverage(known: Int, total: Int) -> String {
        if known == 0 || total == 0 { return T("nutrx.cov.none") }
        if known == total { return total == 1 ? T("nutrx.cov.one") : T("nutrx.cov.all", total) }
        return T("nutrx.cov.some", known, total)
    }

    static func kcalShare(_ share: Double) -> String {
        T("nutrx.cov.kcal", (share * 100).insightStep(5).whole)
    }
}

// MARK: - Übersicht

struct NutrientOverviewView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @AppStorage(NutrientTargets.storageKey) private var targetsRaw = ""
    @AppStorage(NutrientPins.storageKey) private var pinsRaw = ""
    @AppStorage("gain.nutrients.knownOnly") private var knownOnly = false
    /// Alkohol-Anzeige (33, entschieden 30.11.2026): abschaltbar unter App und Daten › Eintragen; ab Werk an.
    @AppStorage(NutrientPrefs.alcoholShownKey) private var showsAlcohol = true

    @State private var scope: NutrientScope
    @State private var day: Date
    @State private var detail: NutrientKeyItem?
    @State private var didAutoOpen = false

    init(day: Date? = nil) {
        _scope = State(initialValue: day == nil ? .week : .day)
        _day = State(initialValue: Calendar.current.startOfDay(for: day ?? .now))
    }

    private var calendar: Calendar { .current }
    private var today: Date { calendar.startOfDay(for: .now) }
    private var showsTargets: Bool { Protection.showsNutrientTargets(plan: planStore.plan) }
    private var overrides: [String: NutrientTarget] { NutrientTargets.overrides(targetsRaw) }
    private var pins: [String] { NutrientPins.decode(pinsRaw) }

    /// Erster Tag und Tag nach dem Ende des Zeitraums. Zeiträume enden gestern: heute läuft noch (wie die Einblicke).
    private var bounds: (start: Date, end: Date) {
        switch scope {
        case .day:
            return (day, calendar.date(byAdding: .day, value: 1, to: day) ?? day)
        case .week, .month:
            return (calendar.date(byAdding: .day, value: -scope.days, to: today) ?? today, today)
        }
    }

    var body: some View {
        let b = bounds
        let scoped = meals.filter { $0.date >= b.start && $0.date < b.end }
        let entries = scoped.map { NutrientEntry($0) }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("nutrx.purpose"))
                    .font(.subheadline)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                scopeBar
                coverageCard(entries)
                if !pins.isEmpty {
                    group(T("nutrx.group.pinned"), specs: pins.compactMap { NutrientCatalog.spec($0) }, entries: entries, nested: false)
                }
                macroCard(scoped, entries: entries)
                group(T("nutrx.group.carbsFat"), specs: NutrientCatalog.all.filter { $0.group == .carbs || $0.group == .fat },
                      entries: entries, nested: false)
                group(T("nutrx.group.other"), specs: NutrientCatalog.all.filter { $0.group == .other && $0.key != NutrientCatalog.alcohol.key },
                      entries: entries, nested: false)
                group(T("nutrx.group.micro"), specs: NutrientCatalog.all.filter { $0.group == .micro }, entries: entries, nested: false)
                dayPartCard(entries)
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(T("nutrx.knownOnly"), isOn: $knownOnly)
                        .font(.subheadline)
                        .padding(.horizontal, 4)
                    Text(showsTargets ? T("nutrx.footer") : T("nutrx.footer.protected"))
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("nutrx.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $detail) { item in
            NutrientDetailView(key: item.id)
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-openNutrient calcium`).
            if !didAutoOpen, let key = ScreenshotSupport.openNutrient, NutrientCatalog.spec(key) != nil {
                didAutoOpen = true
                detail = NutrientKeyItem(id: key)
            }
        }
    }

    // MARK: Zeitraum

    private var scopeBar: some View {
        VStack(spacing: 10) {
            Picker(T("nutrx.scope"), selection: $scope) {
                ForEach(NutrientScope.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            HStack {
                if scope == .day {
                    Button { shiftDay(-1) } label: { Image(systemName: "chevron.left").frame(width: 36, height: 32) }
                        .accessibilityLabel(T("nutrx.day.prev"))
                }
                Spacer(minLength: 0)
                Text(scopeLabel)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                Spacer(minLength: 0)
                if scope == .day {
                    Button { shiftDay(1) } label: { Image(systemName: "chevron.right").frame(width: 36, height: 32) }
                        .disabled(day >= today)
                        .accessibilityLabel(T("nutrx.day.next"))
                }
            }
        }
    }

    private var scopeLabel: String {
        let b = bounds
        switch scope {
        case .day:
            return day.formatted(.dateTime.weekday(.wide).day().month())
        case .week, .month:
            let last = calendar.date(byAdding: .day, value: -1, to: b.end) ?? b.end
            return InsightFormat.dates(b.start, last)
        }
    }

    private func shiftDay(_ by: Int) {
        guard let next = calendar.date(byAdding: .day, value: by, to: day), next <= today else { return }
        withAnimation(.snappy) { day = next }
    }

    // MARK: Datenlage

    private func coverageCard(_ entries: [NutrientEntry]) -> some View {
        let c = NutrientMath.coverage(entries)
        let reached = targetSummary(entries)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("nutrx.coverage.title"), systemImage: "checklist")
                    .font(theme.font(.headline, weight: .semibold))
                if c.totalEntries == 0 {
                    Text(T("nutrx.coverage.empty")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(c.knownEntries)")
                            .font(theme.font(.title, weight: .bold))
                            .monospacedDigit()
                        Text(T("nutrx.coverage.of", c.totalEntries))
                            .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    }
                    ShareBar(share: c.kcalShare, tint: GPData.neutral)
                    Text(NutrientText.kcalShare(c.kcalShare))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    if let reached {
                        Text(T("nutrx.coverage.targets", reached.reached, reached.with))
                            .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                Text(T("nutrx.coverage.why"))
                    .font(.caption)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// „Richtwerte erreicht: a von b“ (b = Richtwerte mit bekanntem Wert). Im Schutzfall nie.
    private func targetSummary(_ entries: [NutrientEntry]) -> (reached: Int, with: Int)? {
        guard showsTargets, !entries.isEmpty else { return nil }
        var reached = 0, with = 0
        for spec in NutrientCatalog.all {
            guard let target = NutrientTargets.effective(spec.key, overrides: overrides, plan: planStore.plan) else { continue }
            let status = NutrientTargetStatus.make(total: scopedTotal(spec.key, entries), target: target)
            guard status != .none else { continue }
            with += 1
            if status == .within { reached += 1 }
        }
        return with > 0 ? (reached, with) : nil
    }

    /// Tag: Summe. Zeitraum: Schnitt je Tag über Tage mit bekanntem Wert, Zählung der Einträge über den ganzen Zeitraum.
    private func scopedTotal(_ key: String, _ entries: [NutrientEntry]) -> NutrientTotal {
        let t = NutrientMath.total(key, entries: entries)
        guard scope != .day else { return t }
        let avg = NutrientMath.dailyAverage(key, entries: entries)
        return NutrientTotal(key: key, value: avg.value, knownEntries: t.knownEntries, totalEntries: t.totalEntries,
                             knownKcal: t.knownKcal, totalKcal: t.totalKcal)
    }

    // MARK: Hauptwerte

    private func macroCard(_ scoped: [Meal], entries: [NutrientEntry]) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 0) {
                cardTitle(T("nutrx.group.macros"))
                macroLink(.kcal, scoped)
                Divider()
                macroLink(.protein, scoped)
                Divider()
                macroLink(.carbs, scoped)
                if let net = netCarbsText(scoped, entries: entries) {
                    plainRow(T("nutrx.netCarbs"), net, sub: T("nutrx.netCarbs.sub"), nested: true)
                }
                Divider()
                macroLink(.fat, scoped)
                if showsAlcohol {
                    Divider()
                    nutrientRow(NutrientCatalog.alcohol, entries: entries, nested: false)
                }
            }
        }
    }

    private func macroValue(_ nutrient: InsightNutrient, _ scoped: [Meal]) -> String {
        guard !scoped.isEmpty else { return InsightFormat.dash() }
        if scope == .day {
            let totals = scoped.totals
            let approx = nutrient == .protein ? scoped.hasProteinEstimates : scoped.hasEstimates
            let number: String = nutrient.value(of: totals).whole
            return (approx ? T("one.ca", number) : number) + " " + nutrient.unit
        }
        let intake = IntakeDay.make(meals: scoped, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        let avg = InsightMath.average(intake, nutrient: nutrient, from: bounds.start, now: bounds.end)
        return InsightFormat.average(avg, nutrient) + " " + nutrient.unit
    }

    private func macroLink(_ nutrient: InsightNutrient, _ scoped: [Meal]) -> some View {
        NavigationLink {
            PremiumLocked(feature: .deepInsights) { InsightDetailView(metric: nutrient.metric) }
        } label: {
            plainRowContent(nutrient.metric.title, macroValue(nutrient, scoped), sub: nil, nested: false, chevron: true)
        }
        .buttonStyle(.plain)
    }

    private func netCarbsText(_ scoped: [Meal], entries: [NutrientEntry]) -> String? {
        guard scope == .day, let net = NutrientMath.netCarbs(entries) else { return nil }
        let number: String = net.whole
        return (scoped.hasEstimates ? T("one.ca", number) : number) + " g"
    }

    // MARK: Gruppen

    @ViewBuilder
    private func group(_ title: String, specs: [NutrientSpec], entries: [NutrientEntry], nested: Bool) -> some View {
        let shown = knownOnly ? specs.filter { NutrientMath.total($0.key, entries: entries).isKnown } : specs
        if !shown.isEmpty {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 0) {
                    cardTitle(title)
                    ForEach(Array(shown.enumerated()), id: \.element.key) { index, spec in
                        if index > 0 { Divider() }
                        nutrientRow(spec, entries: entries, nested: nested && (spec.group == .carbs || spec.group == .fat))
                    }
                }
            }
        }
    }

    private func cardTitle(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.headline, weight: .semibold))
            .padding(.bottom, 6)
    }

    private func nutrientRow(_ spec: NutrientSpec, entries: [NutrientEntry], nested: Bool) -> some View {
        let total = scopedTotal(spec.key, entries)
        let target = showsTargets ? NutrientTargets.effective(spec.key, overrides: overrides, plan: planStore.plan) : nil
        let status = NutrientTargetStatus.make(total: total, target: target)
        let pinned = pins.contains(spec.key)
        return Button {
            detail = NutrientKeyItem(id: spec.key)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(nested ? NutrientCatalog.rowLabel(spec) : NutrientCatalog.title(spec))
                                .font(nested ? .subheadline : .body)
                                .foregroundStyle(nested ? .secondary : .primary)
                            if pinned {
                                Image(systemName: "pin.fill").font(.caption2).foregroundStyle(.tertiary)
                                    .accessibilityLabel(T("nutrx.pinned"))
                            }
                        }
                        if total.isKnown {
                            Text(NutrientText.coverage(known: total.knownEntries, total: total.totalEntries))
                                .font(.caption2).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 2) {
                        // „nicht bekannt“, „0 g“ und „kein Richtwert“ sind drei verschiedene Aussagen (G-30).
                        Text(NutrientDisplay.valueText(total, unit: spec.unit))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(total.isKnown ? .primary : .secondary)
                            .monospacedDigit()
                        if let line = NutrientDisplay.targetText(target, unit: spec.unit, showsTargets: showsTargets) {
                            Text(line)
                                .font(.caption2).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                if let target, total.isKnown {
                    ShareBar(share: NutrientTargetStatus.fill(value: total.value, target: target), tint: status.tint(theme))
                }
            }
            .padding(.vertical, 9)
            .padding(.leading, nested ? 14 : 0)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                pinsRaw = NutrientPins.toggle(spec.key, in: pinsRaw)
            } label: {
                Label(pinned ? T("nutrx.unpin") : T("nutrx.pin"), systemImage: pinned ? "pin.slash" : "pin")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("nutrx.row.hint"))
    }

    private func plainRow(_ title: String, _ value: String, sub: String?, nested: Bool) -> some View {
        plainRowContent(title, value, sub: sub, nested: nested, chevron: false)
    }

    private func plainRowContent(_ title: String, _ value: String, sub: String?, nested: Bool, chevron: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(nested ? .subheadline : .body)
                    .foregroundStyle(nested ? .secondary : .primary)
                if let sub {
                    Text(sub).font(.caption2).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 9)
        .padding(.leading, nested ? 14 : 0)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Tageszeit

    @ViewBuilder
    private func dayPartCard(_ entries: [NutrientEntry]) -> some View {
        let parts = NutrientMath.dayParts(entries) { $0.kcal }
        if !parts.isEmpty {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    cardTitle(T("nutrx.parts.kcal"))
                    DayPartBars(parts: parts, tint: GPData.neutral)
                    Text(T("nutrx.parts.note"))
                        .font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

extension InsightNutrient {
    var metric: InsightMetric {
        switch self {
        case .kcal: return .kcal
        case .protein: return .protein
        case .carbs: return .carbs
        case .fat: return .fat
        }
    }

    func value(of totals: Nutrients) -> Double {
        switch self {
        case .kcal: return totals.kcal
        case .protein: return totals.protein
        case .carbs: return totals.carbs
        case .fat: return totals.fat
        }
    }
}

extension NutrientTargetStatus {
    /// Farbe nur als Hinweis, nie allein (Zeichen und Text sagen es auch): erreicht dunkel, über der Obergrenze
    /// gedämpftes Rot, sonst ruhig grau. Kein Orange: das gehört der Hauptaktion (Etappe 2).
    func tint(_ theme: Theme) -> Color {
        switch self {
        case .within: return Color.primary
        case .above: return Color(uiColor: .systemRed).opacity(0.8)
        case .below, .open, .none: return Color.secondary.opacity(0.6)
        }
    }

}

// MARK: - Bausteine

/// Dünner Füllstand (0…1).
struct ShareBar: View {
    let share: Double
    let tint: Color

    var body: some View {
        Capsule()
            .fill(Color.secondary.opacity(0.15))
            .frame(height: 4)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(tint)
                        .frame(width: geo.size.width * min(max(share, 0), 1), height: 4)
                }
            }
            .accessibilityHidden(true)
    }
}

/// Vier Zeilen Morgen / Mittag / Nachmittag / Abend mit Anteil in Prozent.
struct DayPartBars: View {
    let parts: [DayPart: Double]
    let tint: Color

    var body: some View {
        VStack(spacing: 8) {
            ForEach(DayPart.allCases) { part in
                let share = parts[part] ?? 0
                HStack(spacing: 10) {
                    Text(part.title)
                        .font(.subheadline)
                        .frame(width: 96, alignment: .leading)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    ShareBar(share: share, tint: tint.opacity(0.8))
                    Text("\((share * 100).rounded().whole) %")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Color.surfaceSecondary)
                        .frame(width: 44, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: - Detailseite

/// Ein Nährstoff über die Zeit (Vorbild der Einblick-Seiten): Schnitt je Tag mit Datenlage, Diagramm mit Richtwert,
/// gemeinsame Zeitraum-Leiste, Richtwert ändern, Tageszeit und größte Quellen.
struct NutrientDetailView: View {
    let key: String

    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @AppStorage("gain.insights.range") private var rangeRaw: String = InsightRange.month.rawValue
    @AppStorage(NutrientTargets.storageKey) private var targetsRaw = ""
    @AppStorage(NutrientPins.storageKey) private var pinsRaw = ""
    @State private var editing: NutrientKeyItem?

    private var range: InsightRange { InsightRange(rawValue: rangeRaw) ?? .month }
    private var showsTargets: Bool { Protection.showsNutrientTargets(plan: planStore.plan) }

    var body: some View {
        let spec = NutrientCatalog.spec(key) ?? NutrientCatalog.alcohol
        let entries = meals.map { NutrientEntry($0) }
        let calendar = Calendar.current
        let now = Date.now
        let today = calendar.startOfDay(for: now)
        let axisEnd = calendar.date(byAdding: .day, value: 1, to: today) ?? now
        let start = range.start(now: now, earliest: entries.first?.date)
        let past = NutrientMath.entries(entries, from: start, to: today)
        let shown = NutrientMath.entries(entries, from: start, to: axisEnd)
        let avg = NutrientMath.dailyAverage(key, entries: past)
        let total = NutrientMath.total(key, entries: past)
        let points = NutrientMath.series(key, entries: entries, from: start, now: now, bucketDays: range.bucketDays)
        let target = showsTargets ? NutrientTargets.effective(key, overrides: NutrientTargets.overrides(targetsRaw), plan: planStore.plan) : nil

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("nutrx.detail.purpose"))
                    .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                header(spec, avg: avg, total: total, start: start, today: today)
                Card(padding: GPSpace.outer) {
                    Group {
                        if points.isEmpty {
                            Text(T("nutrx.detail.empty"))
                                .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            chart(points, target: target, start: start, end: axisEnd, unit: spec.unit)
                        }
                    }
                    .frame(height: 230)
                }
                InsightRangeBar(selection: $rangeRaw)
                legend(target: target)
                if showsTargets {
                    targetCard(spec, target: target)
                }
                pinRow
                Group {
                    partsCard(shown)
                    sourcesCard(shown, spec: spec)
                    explainer
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(NutrientCatalog.title(spec))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { item in
            NutrientTargetEditor(key: item.id)
        }
    }

    private func header(_ spec: NutrientSpec, avg: (value: Double, days: Int), total: NutrientTotal, start: Date, today: Date) -> some View {
        let last = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("nutrx.detail.average")).font(.caption).foregroundStyle(Color.surfaceSecondary)
            Text(avg.days > 0 ? NutrientCatalog.format(avg.value, spec.unit) : InsightFormat.dash())
                .font(theme.font(.title, weight: .bold))
                .monospacedDigit()
            Text(InsightFormat.dates(start, last)).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            Text(avg.days == 0 ? T("nutrx.detail.noDays") : (avg.days == 1 ? T("nutrx.detail.days.one") : T("nutrx.detail.days", avg.days)))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
            if total.totalEntries > 0 {
                Text(NutrientText.coverage(known: total.knownEntries, total: total.totalEntries) + " · " + NutrientText.kcalShare(total.kcalShare))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chart(_ points: [InsightPoint], target: NutrientTarget?, start: Date, end: Date, unit: NutrientUnit) -> some View {
        let barUnit: Calendar.Component = range.bucketDays == 1 ? .day : .weekOfYear
        let long = (range.days ?? 365) > 91
        return Chart {
            if let low = target?.low, let high = target?.high {
                RectangleMark(xStart: .value("von", start), xEnd: .value("bis", end),
                              yStart: .value("min", low), yEnd: .value("max", high))
                    .foregroundStyle(GPData.neutral.opacity(0.08))
            }
            ForEach(points, id: \.date) { p in
                BarMark(x: .value("Tag", p.date, unit: barUnit), y: .value(unit.symbol, p.value))
                    .foregroundStyle(GPData.neutral.opacity(0.8))
                    .cornerRadius(3)
            }
            if let low = target?.low {
                RuleMark(y: .value(T("nutrx.legend.min"), low))
                    .foregroundStyle(Color.secondary)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
            if let high = target?.high {
                RuleMark(y: .value(T("nutrx.legend.max"), high))
                    .foregroundStyle(Color(uiColor: .systemRed).opacity(0.8))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [2, 3]))
            }
        }
        .chartXScale(domain: start...end)
        .modifier(LongChartScroll(enabled: long, end: end))
    }

    private func legend(target: NutrientTarget?) -> some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                LegendSwatch(kind: .bar, color: GPData.neutral)
                Text(T("nutrx.legend.known")).font(.caption).foregroundStyle(Color.surfaceSecondary)
            }
            if target?.low != nil {
                HStack(spacing: 6) {
                    LegendSwatch(kind: .dashed, color: .secondary)
                    Text(T("nutrx.legend.min")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
            }
            if target?.high != nil {
                HStack(spacing: 6) {
                    LegendSwatch(kind: .dashed, color: Color(uiColor: .systemRed).opacity(0.8))
                    Text(T("nutrx.legend.max")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }

    private func targetCard(_ spec: NutrientSpec, target: NutrientTarget?) -> some View {
        let history = NutrientTargets.history(for: key)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label(T("nutrx.target.title"), systemImage: "scope")
                        .font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    Button(T("nutrx.target.edit")) { editing = NutrientKeyItem(id: key) }
                        .font(.subheadline.weight(.semibold))
                }
                Text(target.map { NutrientTargets.text($0, unit: spec.unit) } ?? T("nutrx.target.none"))
                    .font(.subheadline)
                Text(T("nutrx.target.note"))
                    .font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let last = history.first {
                    Text(T("nutrx.target.since", last.date.formatted(date: .abbreviated, time: .omitted)))
                        .font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
                // „Frühere Ziele“ → Zielverlauf, vorgefiltert auf diesen Nährstoff (93; D-41).
                NavigationLink {
                    GoalHistoryView(filter: .nutrients, nutrientKey: key)
                } label: {
                    Label(T("own4.nae.history"), systemImage: "clock.arrow.circlepath")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderless)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var pinRow: some View {
        let pinned = NutrientPins.decode(pinsRaw).contains(key)
        return Toggle(isOn: Binding(
            get: { pinned },
            set: { _ in pinsRaw = NutrientPins.toggle(key, in: pinsRaw) }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("nutrx.pin.title")).font(.subheadline)
                Text(T("nutrx.pin.sub")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func partsCard(_ entries: [NutrientEntry]) -> some View {
        let parts = NutrientMath.dayParts(entries) { $0.value(key) }
        if !parts.isEmpty {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("nutrx.parts.title")).font(theme.font(.headline, weight: .semibold))
                    DayPartBars(parts: parts, tint: GPData.neutral)
                }
            }
        }
    }

    @ViewBuilder
    private func sourcesCard(_ entries: [NutrientEntry], spec: NutrientSpec) -> some View {
        let sources = NutrientMath.topSources(entries) { $0.value(key) }
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("nutrx.sources.title")).font(theme.font(.headline, weight: .semibold))
                if sources.isEmpty {
                    Text(T("nutrx.sources.empty")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    let top = sources.first?.value ?? 1
                    ForEach(Array(sources.enumerated()), id: \.offset) { _, source in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(source.name).font(.subheadline).lineLimit(2)
                                Spacer(minLength: 8)
                                Text(NutrientCatalog.format(source.value, spec.unit))
                                    .font(.subheadline.weight(.semibold)).monospacedDigit()
                            }
                            HStack(spacing: 8) {
                                ShareBar(share: top > 0 ? source.value / top : 0, tint: GPData.neutral.opacity(0.6))
                                Text(T("nutrx.sources.count", source.count))
                                    .font(.caption2).foregroundStyle(Color.surfaceSecondary)
                                    .fixedSize()
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    Text(T("nutrx.sources.note"))
                        .font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var explainer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("nutrx.about.title"), systemImage: "lightbulb")
                .font(theme.font(.headline, weight: .semibold))
            Text(T("nutrx.about.body"))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
    }
}

/// Lange Zeiträume (über drei Monate): Diagramm seitlich verschiebbar, sichtbar sind drei Monate, zu Beginn die jüngsten.
private struct LongChartScroll: ViewModifier {
    let enabled: Bool
    let end: Date

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content
                .chartScrollableAxes(.horizontal)
                .chartXVisibleDomain(length: 91.0 * 86_400)
                .chartScrollPosition(initialX: end.addingTimeInterval(-91.0 * 86_400))
        } else {
            content
        }
    }
}

// MARK: - Richtwert ändern

struct NutrientTargetEditor: View {
    let key: String

    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(NutrientTargets.storageKey) private var targetsRaw = ""
    @State private var enabled = true
    @State private var low: Double?
    @State private var high: Double?
    @State private var loaded = false

    var body: some View {
        let spec = NutrientCatalog.spec(key) ?? NutrientCatalog.alcohol
        let standard = NutrientTargets.defaults(sex: planStore.plan?.sex, age: planStore.plan?.age)[key]
        NavigationStack {
            Form {
                Section {
                    Toggle(T("nutrx.edit.use"), isOn: $enabled)
                    if enabled {
                        field(T("nutrx.edit.min"), value: $low, unit: spec.unit)
                        field(T("nutrx.edit.max"), value: $high, unit: spec.unit)
                    }
                } header: {
                    Text(NutrientCatalog.title(spec))
                } footer: {
                    Text(standard.map { T("nutrx.edit.standard", NutrientTargets.text($0, unit: spec.unit)) } ?? T("nutrx.edit.noStandard"))
                }
                Section {
                    Button(T("nutrx.edit.reset")) {
                        NutrientTargets.set(nil, for: key)
                        dismiss()
                    }
                } footer: {
                    // Ziele ab Datum (92); frühere Fassungen stehen im Zielverlauf (`PL-ZV`, Filter „Nährstoff“).
                    Text(T("nutrx.edit.reset.footer") + " " + ValidFrom.today() + " " + T("own4.nae.historyWhere"))
                }
            }
            .navigationTitle(T("nutrx.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("nutrx.edit.save")) {
                        let cleanLow = low.flatMap { $0 > 0 ? $0 : nil }
                        let cleanHigh = high.flatMap { $0 > 0 ? $0 : nil }
                        NutrientTargets.set(enabled ? NutrientTarget(low: cleanLow, high: cleanHigh) : NutrientTarget(low: nil, high: nil),
                                            for: key)
                        dismiss()
                    }
                    .disabled(enabled && !isValid)
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                let current = NutrientTargets.effective(key, overrides: NutrientTargets.overrides(targetsRaw), plan: planStore.plan)
                enabled = current != nil
                low = current?.low
                high = current?.high
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Mindestens ein Wert, und der Mindestwert liegt nicht über der Obergrenze.
    private var isValid: Bool {
        let l = low ?? 0, h = high ?? 0
        guard l > 0 || h > 0 else { return false }
        if l > 0, h > 0 { return l <= h }
        return true
    }

    private func field(_ title: String, value: Binding<Double?>, unit: NutrientUnit) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField(T("nutrx.edit.empty"), value: value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 100)
            Text(unit.symbol).foregroundStyle(Color.surfaceSecondary)
        }
    }
}

// MARK: - Einstiege

/// Tagebuch, unter den vier Tageswerten: angeheftete Nährstoffe des gewählten Tags und der Weg zur Übersicht.
struct DiaryNutrientLink: View {
    let day: Date
    let meals: [Meal]
    @AppStorage(NutrientPins.storageKey) private var pinsRaw = ""

    var body: some View {
        let entries = meals.map { NutrientEntry($0) }
        let pins = NutrientPins.decode(pinsRaw).compactMap { NutrientCatalog.spec($0) }
        let known = pins.compactMap { spec -> String? in
            let t = NutrientMath.total(spec.key, entries: entries)
            return t.isKnown ? "\(NutrientCatalog.title(spec)) \(NutrientCatalog.format(t.value, spec.unit))" : nil
        }
        let coverage = NutrientMath.coverage(entries)
        NavigationLink {
            NutrientOverviewView(day: day)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "leaf")
                    .font(.caption)
                    .foregroundStyle(Color.surfaceSecondary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("nutrx.diary.title"))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(known.isEmpty ? NutrientText.coverage(known: coverage.knownEntries, total: coverage.totalEntries)
                                       : known.joined(separator: " · "))
                        .font(.caption2)
                        .foregroundStyle(Color.surfaceSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("nutrx.diary.hint"))
    }
}

/// Fortschritt › Einblicke: Karte unter den Kacheln, öffnet die Übersicht (Zeitraum 7 Tage).
struct NutrientInsightCard: View {
    @Environment(\.theme) private var theme
    let meals: [Meal]
    @AppStorage(NutrientPins.storageKey) private var pinsRaw = ""

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let start = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        let entries = meals.filter { $0.date >= start && $0.date < today }.map { NutrientEntry($0) }
        let coverage = NutrientMath.coverage(entries)
        let pins = NutrientPins.decode(pinsRaw).compactMap { NutrientCatalog.spec($0) }.prefix(3)
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label(T("nutrx.title"), systemImage: "leaf")
                        .font(theme.font(.subheadline, weight: .semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                Text(T("nutrx.card.purpose"))
                    .font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Divider()
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Array(pins), id: \.key) { spec in
                        let avg = NutrientMath.dailyAverage(spec.key, entries: entries)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(NutrientCatalog.title(spec)).font(.caption2).foregroundStyle(Color.surfaceSecondary).lineLimit(1)
                            Text(avg.days > 0 ? NutrientCatalog.format(avg.value, spec.unit) : InsightFormat.dash())
                                .font(.subheadline.weight(.semibold)).monospacedDigit()
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Text(T("insight.period.week") + " · " + NutrientText.coverage(known: coverage.knownEntries, total: coverage.totalEntries))
                    .font(.caption2).foregroundStyle(Color.surfaceSecondary)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("insight.tile.hint"))
    }
}

/// Einzelansicht eines Eintrags: weitere Nährwerte oder ehrlich „nicht bekannt“.
struct MealNutrientsSection: View {
    let meal: Meal

    var body: some View {
        let micros = meal.micros
        Section {
            if micros.isEmpty {
                Text(T("nutrx.meal.none"))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(NutrientCatalog.all.filter { micros[$0.key] != nil }, id: \.key) { spec in
                    HStack {
                        Text(NutrientCatalog.title(spec))
                        Spacer()
                        Text(NutrientCatalog.format(micros[spec.key] ?? 0, spec.unit))
                            .foregroundStyle(Color.surfaceSecondary)
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                }
            }
        } header: {
            Text(T("nutrx.meal.title"))
        } footer: {
            if !micros.isEmpty {
                // Was hier fehlt, ist für diesen Eintrag nicht bekannt, nicht 0 (G-30).
                Text(T("nutrx.meal.footer") + " " + T("g30.meal.missing", NutrientDisplay.unknownCount(micros)))
            }
        }
    }
}
