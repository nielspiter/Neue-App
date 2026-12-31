import SwiftUI
import SwiftData
import PhotoCore
import PDFKit

/// Neue Gestaltung (`LookVariant.bold`): Unter dem Zeitraum die Mittel als Umschalter, darunter groß „20 von 28 Morgen
/// im Ziel“ und das Diagramm, deutlich höher.
/// Bericht: oben die Mittel morgens und abends, zugleich der Umschalter. Darunter groß, an wie vielen Tagen das Mittel im Ziel lag, und das Diagramm dazu:
/// oberer und unterer Wert in zwei Spuren, je Tag ein Punkt. Dann eine Zeile zum Vergleich mit dem Zeitraum davor (Premium). Der eine Knopf öffnet das PDF mit beiden Diagrammen; Name, Tabelle und Teilen stehen dort. Das PDF ist für jeden Zeitraum gratis.
struct ReportView: View {
    let readings: [Reading]
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var highNotes
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Namespace private var marker
    @ScaledMetric(relativeTo: .footnote) private var mark: CGFloat = 16
    /// Frei wählbar, auch ohne Premium: Er gilt für Mittel und PDF. Nur das Diagramm ab 90 Tagen fehlt dann, und genau dort steht es.
    @State private var period: Period = .week
    /// Die Tageszeit im Diagramm. `nil`: noch nichts gewählt, dann die erste mit Messungen.
    @State private var wanted: Daypart?
    @State private var showsPreview = false
    @State private var showsComparison = false
    @State private var showsOffer = false

    /// Höhen einer Spur, die größte zuerst. Die neue Gestaltung gibt dem Diagramm den Platz, der sonst über dem Knopf leer bliebe.
    static let heights: [CGFloat] = [110, 80, 30]
    static let boldHeights: [CGFloat] = [216, 190, 164, 136, 104, 58]

    private var target: TargetRange? { people.active.homeTarget }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private var isLocked: Bool { period.needsPremiumForChart && !core.purchases.hasAccess }

    var body: some View {
        let everything = readings.map(\.value)
        let values = Insights.within(everything, days: period.days)
        let shown = Self.parts(values)
        // Große Schrift: Der Knopf bleibt fest, die zwei Sätze darunter rollen mit der Seite.
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let sizes: [CGFloat] = isBold ? Self.boldHeights : Self.heights
        return VStack(spacing: 0) {
            PageHead(title: T("tab.report"), size: isBold ? 22 : 32) { EmptyView() }
            FittingPage(sizes: isLarge ? [76] : sizes) { height in
                VStack(alignment: .leading, spacing: 20) {
                    // Unterstrichen, auch in der neuen Gestaltung: Zwei graue Umschalter übereinander sahen gleich aus.
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if values.isEmpty {
                        empty(isFirst: everything.isEmpty)
                    } else {
                        if let chosen = Self.chosen(wanted, in: shown) {
                            if isLarge {
                                // Größte Schrift: Das gewählte Mittel und gleich sein Diagramm, beides ohne Rollen. Die anderen
                                // Tageszeiten stehen darunter zum Antippen.
                                if let mean = Insights.average(values, chosen) {
                                    field(chosen, mean, isOn: true, isAlone: true, values: values)
                                }
                                band(chosen, all: shown, values: values, height: height)
                                if shown.count > 1 { switcher(chosen, all: shown.filter { $0 != chosen }, values: values) }
                            } else {
                                // Die Aussage gehört zur gewählten Tageszeit: erst der Umschalter, direkt darunter groß das Ergebnis.
                                switcher(chosen, all: shown, values: values)
                                if isBold { lead(chosen, values: values) }
                                band(chosen, all: shown, values: values, height: height)
                            }
                        }
                        if Insights.hidesVeryHigh(values, target: target) { SingleHighNote() }
                        if people.active.practiceTarget != nil { PracticeReason(person: people.active) }
                        if isLocked { locked }
                        if period != .all, !isLocked { comparison(everything) }
                    }
                    if isLarge { notes }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 4)
                .padding(.bottom, 14)
            } foot: {
                VStack(spacing: 8) {
                    Button { showsPreview = true } label: { Text(T("report.preview")) }
                        .buttonStyle(ActionButtonStyle())
                        .disabled(values.isEmpty)
                        .accessibilityIdentifier("report.preview")
                    if !isLarge { notes }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, isLarge ? 10 : 0)
                .padding(.bottom, isLarge ? 12 : 10)
            }
        }
        .background(Praxis.paper)
        .offerCover($showsOffer, period: period)
        .fullScreenCover(isPresented: $showsPreview, onDismiss: offerAfterFirstReport) {
            ReportPreview(readings: everything, period: period)
        }
        .sheet(isPresented: $showsComparison) { ComparisonSheet(readings: everything, period: period, target: target) }
        .onAppear {
            #if DEBUG
            if let wanted = UserDefaults.standard.string(forKey: "shotPeriod").flatMap(Period.init(rawValue:)) { period = wanted }
            // Nur für automatische Bildschirmfotos: das PDF oder der Vergleich über 90 Tage, ohne Kauf.
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "pdf": showsPreview = !readings.isEmpty
            case "compare":
                period = .quarter
                showsComparison = true
            default: break
            }
            #endif
        }
    }

    static let reportOfferKey = "pulsbuch.offer.firstReport"

    /// Das Angebot einmal, nachdem der erste Bericht zugemacht wurde: nie davor, nie beim Eintragen, nie mit Abo und nie an
    /// einem Tag mit sehr hohem Wert.
    static func offersAfterReport(hasAccess: Bool, wasOffered: Bool, isQuiet: Bool) -> Bool {
        !hasAccess && !wasOffered && !isQuiet
    }

    private func offerAfterFirstReport() {
        let isQuiet = highNotes.hasOpen || VeryHighNotes.isQuietDay(readings.map(\.value), now: AppClock.now)
        let defaults = UserDefaults.standard
        guard Self.offersAfterReport(hasAccess: core.purchases.hasAccess, wasOffered: defaults.bool(forKey: Self.reportOfferKey),
                                     isQuiet: isQuiet) else { return }
        defaults.set(true, forKey: Self.reportOfferKey)
        showsOffer = true
    }

    private func empty(isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            if isFirst { WeekTracks(days: Insights.firstWeek(), height: 56).accessibilityHidden(true) }
            Text(isFirst ? T("report.none") : T("history.empty.message"))
                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }

    /// Was gratis ist, steht auf der Premium-Seite; hier trägt der Knopf kein Schloss.
    private var notes: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        return NotADoctorLine(alignment: isLarge ? .leading : .center).multilineTextAlignment(isLarge ? .leading : .center)
    }

    // MARK: Umschalter und Diagramm

    /// Morgens und abends, dazu tagsüber und nachts, wenn dann gemessen wurde.
    static func parts(_ values: [ReadingValue]) -> [Daypart] {
        [Daypart.morning, .evening, .daytime, .night].filter { part in values.contains { $0.daypart == part } }
    }

    /// Die gewählte Tageszeit. Hat der Zeitraum dort keine Messung, die erste mit einer.
    static func chosen(_ wanted: Daypart?, in parts: [Daypart]) -> Daypart? {
        wanted.flatMap { parts.contains($0) ? $0 : nil } ?? parts.first
    }

    private func name(_ part: Daypart) -> String {
        switch part {
        case .morning: return T("report.avg.morning")
        case .evening: return T("report.avg.evening")
        case .daytime, .night: return part.title
        }
    }

    /// Je Tageszeit ein Feld mit ihrem Mittel, höchstens zwei nebeneinander; größte Schrift: untereinander. Alle Mittel bleiben sichtbar.
    private func switcher(_ chosen: Daypart, all: [Daypart], values: [ReadingValue]) -> some View {
        let perRow = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        let isAlone = all == [chosen]
        return VStack(spacing: 4) {
            ForEach(Array(stride(from: 0, to: all.count, by: perRow)), id: \.self) { start in
                HStack(spacing: 4) {
                    ForEach(Array(all[start..<min(start + perRow, all.count)]), id: \.self) { part in
                        if let mean = Insights.average(values, part) {
                            field(part, mean, isOn: part == chosen, isAlone: part == chosen && all.count == 1, values: values)
                        }
                    }
                }
            }
        }
        .padding(isAlone ? 0 : 4)
        .background(isAlone ? Color.clear : Praxis.soft, in: RoundedRectangle(cornerRadius: 18))
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: chosen)
    }

    /// Gibt es nur eine Tageszeit, ist nichts umzuschalten: Das Mittel steht ohne Feld da.
    @ViewBuilder
    private func field(_ part: Daypart, _ mean: Average, isOn: Bool, isAlone: Bool, values: [ReadingValue]) -> some View {
        let label = "\(name(part)). \(Spoken.mean(mean, target: target))"
        let value = details(part, mean, values: values, isSpoken: true)
        if isAlone {
            fieldLabel(part, mean, isOn: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityValue(value)
        } else {
            Button { wanted = part } label: {
                fieldLabel(part, mean, isOn: isOn)
                    .padding(12)
                    // Der Schrägstrich reicht unter die Ziffern und stieß bei größter Schrift an den Feldrand.
                    .padding(.bottom, dynamicTypeSize.isAccessibilitySize ? 10 : 0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        // Ein Feld für alle: Es gleitet zur neuen Tageszeit.
                        if isOn { RoundedRectangle(cornerRadius: 14).fill(Praxis.chosen).matchedGeometryEffect(id: "marker", in: marker) }
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(value)
            .accessibilityAddTraits(isOn ? .isSelected : [])
            .accessibilityIdentifier("report.part.\(part.rawValue)")
        }
    }

    private func fieldLabel(_ part: Daypart, _ mean: Average, isOn: Bool) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let shown = mean.shown(target)
        return VStack(alignment: .leading, spacing: 11) {
            // Größte Schrift: Der Name bricht um, das Zeichen steht dann an der ersten Zeile.
            HStack(alignment: isLarge ? .top : .center, spacing: 7) {
                PartMark(part: part).padding(.top, isLarge ? mark * 0.3 : 0)
                Text(name(part)).font(Praxis.text(15, isOn ? .semibold : .regular, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // 128 Punkte hat ein halbes Feld auch auf dem schmalsten iPhone, 146 ab 390 Punkten Breite.
            let isWide = isBold && UIScreen.main.bounds.width >= 390
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: isLarge ? 72 : (isWide ? 46 : 40), width: isLarge ? 260 : (isWide ? 146 : 128)),
                      check: target?.check(mean) ?? TargetCheck())
        }
    }

    /// Neue Gestaltung: „20 von 28 Morgen im Ziel“ führt die Seite, in einer Zeile oder, wo sie nicht passt, in zweien.
    @ViewBuilder
    private func lead(_ part: Daypart, values: [ReadingValue]) -> some View {
        if target != nil, let mean = Insights.average(values, part), let parts = Self.split(result(part, mean, values: values)) {
            let count = Text(parts.count).font(Praxis.text(44, .semibold, relativeTo: .largeTitle, max: 60)).kerning(-1)
            let rest = Text(parts.rest).font(Praxis.text(22, .semibold, relativeTo: .title3, max: 34))
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    count.fixedSize()
                    rest.fixedSize()
                }
                VStack(alignment: .leading, spacing: 0) {
                    count.lineLimit(1).minimumScaleFactor(0.6)
                    rest.fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(Praxis.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Dasselbe sagt VoiceOver schon am Umschalter.
            .accessibilityHidden(true)
        }
    }

    /// Groß das Ergebnis in einem Satz, „20 von 28 Morgen im Ziel“, darunter das Diagramm, das ihn zeigt; größte Schrift: das Diagramm zuerst.
    /// Neue Gestaltung: Der Satz steht schon oben (`lead`), die Einheit steht rechts unter dem Diagramm.
    @ViewBuilder
    private func band(_ part: Daypart, all: [Daypart], values: [ReadingValue], height: CGFloat) -> some View {
        if let mean = Insights.average(values, part) {
            let isLarge = dynamicTypeSize.isAccessibilitySize
            // Der Satz steht schon oben.
            let hasLead = isBold && !isLarge && target != nil && Self.split(result(part, mean, values: values)) != nil
            VStack(alignment: .leading, spacing: 10) {
                if isLarge, !isLocked { tracks(part, all: all, values: values, height: height) }
                if hasLead {
                    if !isLocked { tracks(part, all: all, values: values, height: height) }
                } else {
                    headline(result(part, mean, values: values), isBig: height >= 80).padding(.top, isLarge || isBold ? 0 : 12)
                    if !isLarge, !isLocked { tracks(part, all: all, values: values, height: height) }
                }
                if !isLocked, let target {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        if Self.hasOver(values, part, target: target) { OverKey(target: target) }
                        // Neben dem höchsten Wert sah die Einheit aus, als gehöre sie nur zu ihm.
                        if hasLead {
                            Spacer(minLength: 0)
                            unit.fixedSize()
                        }
                    }
                }
            }
            // Dasselbe sagt VoiceOver schon am Umschalter.
            .accessibilityHidden(true)
        }
    }

    private var unit: some View {
        Text(verbatim: "mmHg").font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
    }

    /// „20 von 28“ groß, „Morgen im Ziel“ darunter. Ohne Ziel eine leise Zeile.
    @ViewBuilder
    private func headline(_ text: String, isBig: Bool) -> some View {
        if target != nil, let parts = Self.split(text) {
            VStack(alignment: .leading, spacing: 0) {
                Text(parts.count).font(Praxis.text(isBig ? 60 : 44, .semibold, relativeTo: .largeTitle, max: 72)).kerning(-1).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(parts.rest).font(Praxis.text(20, relativeTo: .title3, max: 34)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    unit.fixedSize()
                }
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                unit.fixedSize()
            }
        }
    }

    /// Steht im Diagramm dieser Tageszeit ein Punkt in Himbeere? Nur dann erklärt eine Zeile darunter die Farbe.
    static func hasOver(_ values: [ReadingValue], _ part: Daypart, target: TargetRange, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let days = Dictionary(grouping: values.filter { $0.daypart == part }) { calendar.startOfDay(for: $0.date) }
        return days.values.contains { day in Insights.average(day).map { !target.check($0).isUnder } ?? false }
    }

    /// Teilt „20 von 28 Morgen im Ziel“ nach der zweiten Zahl; in allen Sprachen der App stehen beide Zahlen vorn.
    static func split(_ text: String) -> (count: String, rest: String)? {
        guard let first = text.range(of: "[0-9]+", options: .regularExpression),
              let second = text.range(of: "[0-9]+", options: .regularExpression, range: first.upperBound..<text.endIndex) else { return nil }
        let rest = text[second.upperBound...].trimmingCharacters(in: .whitespaces)
        guard !rest.isEmpty else { return nil }
        return (String(text[..<second.upperBound]), rest)
    }

    /// Der Satz über dem Diagramm. Morgens und abends mit ihrem Namen, sonst „von 28 Tagen“; ohne Ziel Zahl der Messungen und Puls.
    private func result(_ part: Daypart, _ mean: Average, values: [ReadingValue]) -> String {
        let isNamed = part == .morning || part == .evening
        if target != nil, isNamed, let text = WeekSentences.text(values, part, target: target) { return text }
        return details(part, mean, values: values, isSpoken: false)
    }

    /// „20 von 28 Tagen im Ziel“; ohne Ziel die Zahl der Messungen und der Puls. VoiceOver sagt immer alles.
    private func details(_ part: Daypart, _ mean: Average, values: [ReadingValue], isSpoken: Bool) -> String {
        var found: [String] = []
        if let target { found.append(Insights.daysText(Insights.daysInTarget(values, part, target: target))) }
        if target == nil || isSpoken {
            found.append(TN("count.readings", mean.count))
            if mean.pulse > 0 { found.append(T("today.pulse", mean.pulse)) }
        }
        return found.joined(separator: ", ").replacingOccurrences(of: "\n", with: " ")
    }

    private func tracks(_ part: Daypart, all: [Daypart], values: [ReadingValue], height: CGFloat) -> some View {
        let days = Insights.chartDays(values, period: period)
        let bands = all.map { Insights.dailyMeans(values, $0, first: days.first, count: days.count) }
        let everything = bands.flatMap { $0 }.compactMap { $0 }
        let own = all.firstIndex(of: part).map { bands[$0] } ?? []
        let goal = target
        return PartTracks(means: own, first: days.first, part: part,
                          // Größere Punkte als im PDF: Hier ist Platz.
                          layout: { BandLayout(everything, target: goal, count: days.count, width: $0, height: height, share: 0.45) },
                          height: height, target: target)
    }

    // MARK: Vergleich und Premium

    private func comparison(_ everything: [ReadingValue]) -> some View {
        let change = Insights.comparison(everything, days: period.days, target: target)
        let hasAccess = core.purchases.hasAccess
        let value = hasAccess ? (change.map { ComparisonSheet.text($0) } ?? "–") : T("premium.name")
        return Button { if hasAccess { showsComparison = true } else { showsOffer = true } } label: {
            HStack(spacing: 12) {
                Text(period.comparisonTitle).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    if !hasAccess { Image(systemName: "lock.fill").font(Praxis.text(12, max: 20)).accessibilityHidden(true) }
                    Text(value).font(Praxis.text(17)).lineLimit(1).fixedSize()
                }
                .foregroundStyle(hasAccess ? Praxis.ink : Praxis.mute)
                Chevron()
            }
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("report.compare")
    }

    private var locked: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("report.locked")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("report.unlock")) { showsOffer = true }.buttonStyle(QuietButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension Period {
    /// „Vergleich zur Vorwoche“, „30 Tage davor vergleichen“
    var comparisonTitle: String { self == .week ? T("compare.week") : T("compare.row", days ?? 0) }
    /// Über den zwei Strichen: „90 Tage davor“ und „Letzte 90 Tage“.
    var beforeTitle: String { T("compare.before", days ?? 0) }
    var nowTitle: String { T("compare.now", days ?? 0) }
}

/// Mittel dieses Zeitraums neben dem gleich langen davor, morgens und abends (Premium): genau das Bild, mit dem die Bezahlseite wirbt.
struct ComparisonSheet: View {
    let readings: [ReadingValue]
    let period: Period
    let target: TargetRange?
    @Environment(\.dismiss) private var dismiss

    private struct Row: Identifiable {
        let part: Daypart
        let result: PeriodComparison
        var id: String { part.rawValue }
    }

    private var rows: [Row] {
        [Daypart.morning, .evening].compactMap { part in
            Insights.comparison(readings, days: period.days, daypart: part, target: target).map { Row(part: part, result: $0) }
        }
    }

    /// „−3 / −1“
    static func text(_ change: PeriodComparison) -> String {
        "\(Insights.signed(change.systolicChange))\u{00A0}/\u{00A0}\(Insights.signed(change.diastolicChange))"
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: T("compare.title")) { CloseButton { dismiss() } } trailing: { EmptyView() }
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    if rows.isEmpty {
                        Text(T("compare.empty")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        ForEach(rows) { row($0) }
                        Text(T("compare.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 12)
            }
        }
        .background(Praxis.paper.ignoresSafeArea())
        .presentationDetents([.large])
    }

    private func row(_ row: Row) -> some View {
        // Die Änderung ist die Aussage und steht groß, das Bild darunter zeigt, woraus sie kommt.
        VStack(alignment: .leading, spacing: 0) {
            Text(T(row.part == .morning ? "report.avg.morning" : "report.avg.evening")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Text(Self.text(row.result)).font(.system(size: Praxis.size(60, relativeTo: .largeTitle, max: 72), weight: .light)).kerning(-1.5)
                    .foregroundStyle(Praxis.ink)
                Text(verbatim: "mmHg").font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            }
            .lineLimit(1).minimumScaleFactor(0.5)
            .accessibilityElement(children: .combine)
            CompareFigure(comparison: row.result, part: row.part, beforeTitle: period.beforeTitle, nowTitle: period.nowTitle)
                .padding(.top, 24)
        }
    }
}

/// Das PDF so, wie die Praxis es bekommt. Darunter: Name auf dem Bericht, die Tabelle und das Teilen.
struct ReportPreview: View {
    let readings: [ReadingValue]
    let period: Period
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(People.self) private var people
    @State private var data = Data()
    @State private var sharing: SharedFile?
    @State private var fileFailed = false
    @State private var asksPerson = false

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(title: T("report.pdf")) { CloseButton { dismiss() } } trailing: { EmptyView() }
            PDFPreview(data: data).accessibilityIdentifier("report.pdf")
            footer
        }
        .background(Praxis.paper.ignoresSafeArea())
        .tint(Praxis.ink)
        .onAppear(perform: draw)
        .sheet(item: $sharing, onDismiss: ShareFiles.clear) { file in
            ShareSheet(url: file.url) { completed in
                if completed { Achievements.evaluate(readings: readings, badges: badges, sharedReport: true) }
                sharing = nil
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $asksPerson) {
            ReportPersonSheet(person: people.active) { name, born in
                people.rename(people.activeID, to: name)
                people.setBorn(born, for: people.activeID)
                draw()
            }
        }
        .alert(T("report.failed"), isPresented: $fileFailed) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { nameButton; Spacer(minLength: 0); tableButton }
                VStack(alignment: .leading, spacing: 0) { nameButton; tableButton }.frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: sharePDF) { Text(T("report.share")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("report.share")
            if !dynamicTypeSize.isAccessibilitySize {
                Text(T("report.share.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .readableWidth()
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }

    private var nameButton: some View {
        Button(T("report.person")) { asksPerson = true }
        .buttonStyle(QuietButtonStyle())
        .accessibilityIdentifier("report.name")
    }

    private var tableButton: some View {
        Button(T("report.csv"), action: shareTable).buttonStyle(QuietButtonStyle()).accessibilityIdentifier("report.csv")
    }

    private func draw() {
        data = DoctorReport.pdf(readings: readings, period: period, target: people.active.target, name: people.active.name,
                                born: people.active.birthDate, medications: people.active.medications ?? [])
    }

    /// Die Datei entsteht erst beim Teilen und wird danach gelöscht.
    private func sharePDF() { share(data, name: T("report.file.pdf")) }

    private func shareTable() {
        let values = Insights.within(readings, days: period.days)
        let text = Insights.csv([Insights.ExportGroup(name: people.active.name, readings: values)])
        share(Data(text.utf8), name: T("report.file.csv"))
    }

    private func share(_ data: Data, name: String) {
        do {
            sharing = SharedFile(url: try ShareFiles.write(data, name: name))
        } catch {
            fileFailed = true
        }
    }
}

/// Name und Geburtsdatum für den Kopf des PDF. Beides ist freiwillig und bleibt auf dem iPhone, bis jemand den Bericht teilt; ohne Angabe druckt das PDF
/// eine Schreiblinie.
struct ReportPersonSheet: View {
    let onDone: (String, Date?) -> Void
    private let person: Person
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var hasBorn: Bool
    @State private var born: Date

    init(person: Person, onDone: @escaping (String, Date?) -> Void) {
        self.onDone = onDone
        self.person = person
        _name = State(initialValue: person.name)
        _hasBorn = State(initialValue: person.birthDate != nil)
        _born = State(initialValue: person.birthDate ?? Self.start)
    }

    /// Eine Wischgeste nimmt nichts Eingetipptes mit.
    private var hasChanges: Bool { name != person.name || (hasBorn ? Person.born(born) : nil) != person.born }

    /// Nur der Anfang des Rads, keine Vorgabe: Gespeichert wird erst, was der Nutzer eingeschaltet hat.
    private static var start: Date { AppClock.parse("1960-01-01T12:00:00") ?? AppClock.now }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("report.name"), text: $name).textContentType(.name)
                        .accessibilityIdentifier("report.person.name")
                    Toggle(T("report.born"), isOn: $hasBorn).tint(Praxis.action)
                        .accessibilityIdentifier("report.person.born")
                    if hasBorn {
                        DatePicker(T("report.born"), selection: $born, in: ...AppClock.now, displayedComponents: .date)
                            .datePickerStyle(.wheel).labelsHidden()
                    }
                } footer: { Text(T("report.person.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
            }
            .font(Praxis.text(17))
            .scrollContentBackground(.hidden)
            .background(Praxis.paper)
            .interactiveDismissDisabled(hasChanges)
            .navigationTitle(T("report.person"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        onDone(name.trimmingCharacters(in: .whitespacesAndNewlines), hasBorn ? born : nil)
                        dismiss()
                    }
                }
            }
        }
        .tint(Praxis.ink)
    }
}

struct PDFPreview: UIViewRepresentable {
    let data: Data

    final class Coordinator { var shown: Data? }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.pageBreakMargins = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)
        view.backgroundColor = UIColor(Praxis.paper)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        guard !data.isEmpty, context.coordinator.shown != data else { return }
        context.coordinator.shown = data
        view.document = PDFDocument(data: data)
    }
}
