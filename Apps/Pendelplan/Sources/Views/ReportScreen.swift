import SwiftUI
import PhotoCore

/// Bericht und Export (Entwurf bericht-2 „Seite zuerst“): oben die erste Berichtsseite so, wie die andere Seite sie sieht,
/// mit Prüfsummen-Stempel (Idee aus bericht-4); Zeitraum mit Schnellwahl und Band (Idee aus bericht-3); Bereiche als
/// Liste mit Häkchen und Zähler; „Nur du entscheidest, wer ihn bekommt“; PDF und Kalenderdatei unten.
/// Runde 2b (Astra): Vorschau lässt sich vergrößern, abgewählte Bereiche verschwinden aus Vorschau und Datei, die
/// Kalenderdatei ist erklärt („nur die Übergaben aus dem Plan“), Text steht unter „Weitere Ausgabe“, die Prüfsumme heißt
/// „zum Vergleich“ und behauptet keinen Beweis.
struct ReportSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var range: DayRange = DayRange(CivilDay.today.firstOfMonth, CivilDay.today.lastOfMonth)
    @State private var sections: Set<CareReport.Section> = Set(CareReport.Section.allCases)
    @State private var shareItems: ShareItems?
    @State private var customRange = false
    @State private var showPlus = false
    @State private var created = Date()
    @State private var showPreview = false

    private var today: CivilDay { store.today }
    private var handovers: [Changeover] { store.calculator?.changeovers(in: range) ?? [] }

    var body: some View {
        let report = CareReport(range: range, sections: sections, data: store.data, calculator: store.calculator,
                                names: store.names, created: created)
        let pages = CareReport.paginate(report.lines())
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        header
                        quickChoices
                            .padding(.top, 10)
                        if customRange {
                            VStack(spacing: 0) {
                                DayPicker(title: T("report.from"), day: Binding(
                                    get: { range.start },
                                    set: { range = DayRange($0, max($0, range.end)) }))
                                DayPicker(title: T("report.to"), day: Binding(
                                    get: { range.end },
                                    set: { range = DayRange(min(range.start, $0), $0) }))
                            }
                            .font(Style.text(.body))
                            .padding(.top, 8)
                        }
                        Button { showPreview = true } label: {
                            preview(pages: pages)
                                .overlay(alignment: .bottomTrailing) {
                                    Label(T("report.preview.enlarge"), systemImage: "arrow.up.left.and.arrow.down.right")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(Style.ink)
                                        .frame(width: Style.tap, height: Style.tap)
                                        .accessibilityHidden(true)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("report.preview.enlarge"))
                        .padding(.top, 16)
                        FieldLabel(T("report.sections.title"))
                            .padding(.top, 22)
                            .padding(.bottom, 4)
                        ForEach(CareReport.Section.allCases) { section in
                            sectionRow(section)
                        }
                        notes
                            .padding(.top, 18)
                        Text(T("report.ics.note"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 10)
                        if core.purchases.hasAccess {
                            FieldLabel(T("report.more"))
                                .padding(.top, 14)
                            Button(T("report.text")) { shareText(report) }
                                .font(Style.text(.subheadline, weight: .semibold))
                                .foregroundStyle(Style.action)
                                .frame(minHeight: Style.tap)
                                .disabled(sections.isEmpty)
                        }
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 12)
                }
                BottomBar {
                    Button {
                        if core.purchases.hasAccess { sharePDF(report) } else { showPlus = true }
                    } label: {
                        Text(core.purchases.hasAccess ? TN("report.pdf.pages", pages.count) : T("report.plus", Brand.plusName))
                    }
                    .buttonStyle(BlockButtonStyle.ink)
                    .disabled(sections.isEmpty)
                    Button(T("report.ics")) { shareICS() }
                        .buttonStyle(LineButtonStyle())
                        .disabled(handovers.isEmpty)
                }
            }
            .timecardBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
            .sheet(isPresented: $showPreview) {
                NavigationStack {
                    ScrollView {
                        preview(pages: pages)
                            .dynamicTypeSize(.xxxLarge)
                            .padding(Style.gutter)
                    }
                    .timecardBackground()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showPreview = false } }
                    }
                }
            }
            .plusPage(isPresented: $showPlus)
        }
    }

    // MARK: Kopf und Zeitraum

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center) {
                title
                Spacer(minLength: 10)
                rangeMenu
            }
            VStack(alignment: .leading, spacing: 8) {
                title
                rangeMenu
            }
        }
    }

    private var title: some View {
        Text(T("report.screen.title"))
            .font(Style.hero)
            .foregroundStyle(Style.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var rangeMenu: some View {
        Menu {
            ForEach(quickRanges, id: \.label) { option in
                Button(option.label) { select(option.range) }
            }
            Button(T("report.range.custom")) { customRange = true }
        } label: {
            HStack(spacing: 6) {
                Text(Fmt.range(range))
                Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold))
            }
            .font(Style.number(.subheadline))
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 12)
            .frame(minHeight: Style.tap)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
        }
        .accessibilityLabel(T("report.range.a11y", Fmt.range(range)))
    }

    private struct QuickRange {
        let label: String
        let range: DayRange
    }

    /// Schnellwahl: Vormonat, dieser Monat, die letzten drei Monate, dieses Jahr.
    private var quickRanges: [QuickRange] {
        let month = today.firstOfMonth
        let previous = month.previousMonth
        let threeBack = previous.previousMonth
        return [
            QuickRange(label: Fmt.monthShort(previous), range: DayRange(previous, previous.lastOfMonth)),
            QuickRange(label: Fmt.monthShort(month), range: DayRange(month, month.lastOfMonth)),
            QuickRange(label: "\(Fmt.monthShort(threeBack))–\(Fmt.monthShort(month))", range: DayRange(threeBack, month.lastOfMonth)),
            QuickRange(label: "\(today.year)", range: .year(today.year))
        ]
    }

    private func select(_ newRange: DayRange) {
        customRange = false
        range = newRange
        created = Date()
    }

    private var quickChoices: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { quickButtons }
                VStack(alignment: .leading, spacing: 8) { quickButtons }
            }
            if let calculator = store.calculator {
                RangeBand(calculator: calculator, range: range)
            }
        }
    }

    @ViewBuilder private var quickButtons: some View {
        ForEach(quickRanges, id: \.label) { option in
            let on = option.range == range && !customRange
            Button { select(option.range) } label: {
                Text(option.label)
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(on ? Style.onInk : Style.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(minHeight: Style.tap)
                    .background(on ? Style.inkFill : Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
                    .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                    .fixedSize()
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? .isSelected : [])
        }
    }

    // MARK: Vorschau der ersten Seite

    private func preview(pages: [[CareReport.Line]]) -> some View {
        let checksum = pages.first.map(CareReport.checksum) ?? ""
        let children = store.data.children.map { child in
            child.age(on: today).map { "\(child.name) (\($0))" } ?? child.name
        }
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(Brand.name) · \(T("report.screen.title"))")
                Spacer(minLength: 8)
                Text(T("report.page", "1", "\(max(pages.count, 1))"))
            }
            .font(Style.number(.footnote, weight: .regular))
            .foregroundStyle(Style.mute)
            Rectangle().fill(Style.line).frame(height: 1)
            Text(([Fmt.range(range)] + (children.isEmpty ? [] : [children.joined(separator: ", ")])).joined(separator: " · "))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("report.preview.created", Fmt.dayFull(today))
                 + (store.data.plan.map { " · " + T("model.\($0.model.rawValue)") } ?? ""))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            if sections.contains(.plan), let calculator = store.calculator {
                planPreview(calculator)
            }
            if sections.contains(.handovers), let calculator = store.calculator {
                handoverPreview(calculator)
            }
            DashedRule()
                .padding(.top, 4)
            HStack {
                Text(T("report.checksum.label"))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                Spacer(minLength: 8)
                Stamp(text: T("report.stamp", "1"), color: Style.action, detail: Fmt.checksumShort(checksum))
                    .accessibilityLabel(T("report.stamp.a11y", Fmt.checksumShort(checksum)))
            }
        }
        .padding(16)
        .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
    }

    private func planPreview(_ calculator: PlanCalculator) -> some View {
        let share = calculator.coveredShare(in: range)
        return VStack(alignment: .leading, spacing: 6) {
            FieldLabel(T("report.section.plan"), color: Style.ink)
                .padding(.top, 6)
            RangeBand(calculator: calculator, range: range, height: 16)
            ForEach(ParentRole.allCases, id: \.self) { role in
                HStack {
                    HomeSwatch(role: role)
                    Text((role == .me ? T("at.me") : T("at.other", store.name(role))) + " · " + TN("count.days", share.days(role)))
                        .font(Style.text(.footnote))
                    Spacer(minLength: 8)
                    Text(Fmt.percent(share.percent(role)))
                        .font(Style.number(.footnote))
                }
                .foregroundStyle(Style.ink)
            }
        }
    }

    @ViewBuilder
    private func handoverPreview(_ calculator: PlanCalculator) -> some View {
        let list = calculator.changeovers(in: range)
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                FieldLabel(T("report.section.handovers"), color: Style.ink)
                    .padding(.top, 6)
                ForEach(list.prefix(2)) { change in
                    HStack {
                        Text(Fmt.dayShort(change.day)
                             + (calculator.plan.handoverPlace.isEmpty ? "" : " · " + calculator.plan.handoverPlace))
                            .font(Style.text(.footnote))
                        Spacer(minLength: 8)
                        Text(Fmt.time(change.minutes)).font(Style.number(.footnote))
                    }
                    .foregroundStyle(Style.ink)
                }
            }
        }
    }

    // MARK: Bereiche

    private func count(_ section: CareReport.Section) -> String {
        switch section {
        case .plan:
            return TN("count.days", store.calculator?.covered(range)?.count ?? 0)
        case .handovers:
            return "\(handovers.count)"
        case .expenses:
            return "\(store.data.expenses.filter { range.contains($0.day) }.count)"
        case .agreements:
            return "\(store.data.swaps.filter { range.intersection($0.range) != nil }.count)"
        }
    }

    private func sectionRow(_ section: CareReport.Section) -> some View {
        let on = sections.contains(section)
        return Button {
            if on { sections.remove(section) } else { sections.insert(section) }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: on ? "checkmark.square.fill" : "square")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(Style.ink)
                    .accessibilityHidden(true)
                Text(T("report.section.\(section.rawValue)"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(count(section))
                    .font(Style.number(.footnote, weight: .regular))
                    .foregroundStyle(Style.mute)
            }
            .frame(minHeight: Style.tap)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "key")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Style.ink)
                    .accessibilityHidden(true)
                (Text(T("report.decide")).font(Style.text(.body, weight: .bold))
                 + Text(" " + T("report.decide.rest")).font(Style.text(.body)))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("report.checksum.note"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Teilen

    private func sharePDF(_ report: CareReport) {
        if let url = report.writeFile() { shareItems = ShareItems(items: [url]) }
    }

    private func shareText(_ report: CareReport) {
        let text = report.lines().map(\.text).joined(separator: "\n")
        shareItems = ShareItems(items: [text])
    }

    private func shareICS() {
        guard let calculator = store.calculator else { return }
        let text = CalendarExport.ics(changeovers: handovers,
                                      names: store.names, place: calculator.plan.handoverPlace)
        if let url = CalendarExport.writeFile(text) { shareItems = ShareItems(items: [url]) }
    }
}

/// Zeitraum als Band in den zwei Zuhause-Farben.
struct RangeBand: View {
    let calculator: PlanCalculator
    let range: DayRange
    var height: CGFloat = 22

    struct Run: Hashable {
        /// nil = Tage vor dem ersten Plan.
        let role: ParentRole?
        let count: Int
    }

    /// Zusammenhängende Tage beim selben Elternteil.
    static func runs(_ calculator: PlanCalculator, _ range: DayRange) -> [Run] {
        var result: [Run] = []
        for day in range.days {
            let role: ParentRole? = day < calculator.firstDay ? nil : calculator.caretaker(on: day)
            if let last = result.last, last.role == role {
                result[result.count - 1] = Run(role: role, count: last.count + 1)
            } else {
                result.append(Run(role: role, count: 1))
            }
        }
        return result
    }

    var body: some View {
        let runs = Self.runs(calculator, range)
        let total = CGFloat(max(range.count, 1))
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(Array(runs.enumerated()), id: \.offset) { _, run in
                    Group {
                        if let role = run.role { HomeFill(role: role) } else { Rectangle().fill(Style.line) }
                    }
                    .frame(width: proxy.size.width * CGFloat(run.count) / total)
                }
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("report.band.a11y", Fmt.range(range)))
    }
}

struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}
