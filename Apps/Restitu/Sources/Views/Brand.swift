import SwiftUI

/// Der heutige Tag (0 Uhr). RootView setzt ihn neu um Mitternacht und bei der Rückkehr in die App; alle Bildschirme, die ihn
/// lesen, zeichnen sich dann neu („noch 4 Tage“ bleibt nicht über Nacht stehen).
private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}

extension View {
    /// Deckt den Streifen unter der Uhr ab, damit gescrollter Text dort nicht durchläuft.
    func statusBarShield(_ color: Color) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }
}

/// Wer gerade handeln muss, als kurzer Satz. Läuft eine Frist, steht das über der Tagesleiste (`Fristband`).
struct TurnLine: View {
    let party: String
    /// true = Sie sind am Zug.
    let yours: Bool

    /// Läuft die Frist noch, ist die Gegenseite am Zug; danach (und im Entwurf) Sie.
    static func isYours(_ c: CaseFile, now: Date = .now) -> Bool {
        switch c.stage {
        case .waitingFirst, .waitingSecond: return CaseFlow.isOverdue(c, now: now)
        case .conciliation, .registered: return false
        case .draft, .rejected, .paid: return true
        }
    }

    var body: some View {
        Text(yours ? T("turn.a11y.you") : T("turn.a11y.party", party))
            .font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("turnLine")
    }
}

/// Bezeichnung und Wert: nebeneinander, bei langen Wörtern oder großer Schrift untereinander.
struct PairRow: View {
    let label: String
    let value: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                labelText.lineLimit(1)
                Spacer(minLength: 0)
                valueText.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                labelText.fixedSize(horizontal: false, vertical: true)
                valueText.fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var labelText: Text { Text(label).font(Typo.text(15, .regular, .subheadline)).foregroundColor(Palette.muted) }
    private var valueText: Text { Text(value).font(Typo.text(16, .medium, .body)).foregroundColor(Palette.ink) }
}

/// Die Tagesleiste der App: ein Stück je Fristtag (30 bei Frist 1, 14 bei Frist 2), verstrichene Tage dunkel, offene hell,
/// ein senkrechter Strich genau bei „heute“. Darüber steht, wer am Zug ist, darunter links der Tag des Briefs, rechts die Frist.
/// Verhältnisgleich: 26 von 30 Tagen = 26 von 30 Stücken.
struct Fristband: View {
    let total: Int
    let elapsed: Int
    let start: Date
    let end: Date
    /// Frist 2: Start ist die Erinnerung, nicht der Brief.
    var isReminder = false
    /// Frist schon abgelaufen (nicht nur letzter Tag).
    var overdue = false
    /// Gegenseite; leer = ohne Zeile „am Zug“.
    var party = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Tage der laufenden Frist und davon verstrichene (heute mitgezählt bis gestern). Ohne laufende Frist: nil.
    static func days(_ c: CaseFile, now: Date = .now) -> (total: Int, elapsed: Int)? {
        guard let end = c.activeDeadline else { return nil }
        let total = c.stage == .waitingSecond ? Deadlines.secondDays : Deadlines.firstDays
        let left = Deadlines.daysLeft(until: end, now: now)
        return (total, min(max(total - left, 0), total))
    }

    /// Lage von „heute“ (0 = Brief, 1 = Fristende): genau der verstrichene Anteil.
    static func fraction(total: Int, elapsed: Int) -> Double { total > 0 ? Double(min(max(elapsed, 0), total)) / Double(total) : 0 }

    init(total: Int, elapsed: Int, start: Date, end: Date, isReminder: Bool = false, overdue: Bool = false, party: String = "") {
        self.total = max(total, 1)
        self.elapsed = min(max(elapsed, 0), max(total, 1))
        self.start = start
        self.end = end
        self.isReminder = isReminder
        self.overdue = overdue
        self.party = party
    }

    /// Für eine Akte mit laufender Frist.
    init?(file: CaseFile, now: Date = .now) {
        guard let d = Self.days(file, now: now), let end = file.activeDeadline,
              let start = (file.stage == .waitingSecond ? file.remindedAt : file.sentAt) else { return nil }
        self.init(total: d.total, elapsed: d.elapsed, start: start, end: end, isReminder: file.stage == .waitingSecond,
                  overdue: Deadlines.daysLeft(until: end, now: now) < 0, party: file.counterparty)
    }

    /// Vorlesetext: am ersten Tag „Brief heute gesendet …“, nach Fristende „Frist seit … abgelaufen“, sonst „Tag x von y“.
    static func a11y(total: Int, elapsed: Int, end: Date, isReminder: Bool, overdue: Bool) -> String {
        if overdue { return T("band.a11y.overdue", end.shortDay) }
        if elapsed == 0 { return T(isReminder ? "band.a11y.today.reminder" : "band.a11y.today", end.shortDay) }
        return T("band.a11y", elapsed, total, end.shortDay)
    }

    private var turnText: String { overdue ? T("band.turn.you") : T("band.turn.party", party) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !party.isEmpty {
                let turn = Text(turnText).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if typeSize.isAccessibilitySize {
                    turn
                } else {
                    AtMark(share: CGFloat(Self.fraction(total: total, elapsed: elapsed))) { turn }
                }
            }
            DayBar(total: total, elapsed: elapsed)
            ViewThatFits(in: .horizontal) {
                HStack {
                    startLabel.lineLimit(1)
                    Spacer(minLength: 8)
                    endLabel.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) { startLabel; endLabel }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((party.isEmpty ? "" : (overdue ? T("turn.a11y.you") : T("turn.a11y.party", party)) + " ")
                            + Self.a11y(total: total, elapsed: elapsed, end: end, isReminder: isReminder, overdue: overdue))
        .accessibilityIdentifier("fristband")
    }

    private var startLabel: Text {
        Text(T(isReminder ? "band.reminder" : "band.sent", day(start))).font(Typo.text(13, .regular, .footnote)).foregroundColor(Palette.subtle)
    }
    private var endLabel: Text {
        Text(T("band.deadline", day(end))).font(Typo.text(13, .regular, .footnote)).foregroundColor(Palette.subtle)
    }

    private func day(_ d: Date) -> String {
        d.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale))
    }
}

/// Die Stücke der Tagesleiste mit dem Strich bei „heute“. Klein (5 pt) steht sie auch in der Aktenliste.
struct DayBar: View {
    let total: Int
    let elapsed: Int
    var height: CGFloat = 10

    private var isSmall: Bool { height < 8 }

    var body: some View {
        HStack(spacing: isSmall ? 1 : 2) {
            ForEach(0..<max(total, 1), id: \.self) { i in
                RoundedRectangle(cornerRadius: isSmall ? 1 : 2, style: .continuous)
                    .fill(i < elapsed ? Palette.bandDone : Palette.bandOpen)
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .overlay {
            GeometryReader { geo in
                let line: CGFloat = isSmall ? 2 : 3
                let x = CGFloat(Fristband.fraction(total: total, elapsed: elapsed)) * geo.size.width
                RoundedRectangle(cornerRadius: 1, style: .continuous).fill(Palette.ink)
                    .frame(width: line, height: height + (isSmall ? 5 : 12))
                    .position(x: min(max(x, line / 2), geo.size.width - line / 2), y: geo.size.height / 2)
            }
        }
        .padding(.vertical, isSmall ? 3 : 4)
        .accessibilityHidden(true)
    }
}

/// Setzt eine Beschriftung an eine Stelle der Leiste (0 = links, 1 = rechts), immer ganz innerhalb der Breite.
private struct AtMark: Layout {
    let share: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 0)).width
        let height = subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        let fit = ProposedViewSize(width: bounds.width, height: nil)
        let width = view.sizeThatFits(fit).width
        // Rechts der Mitte endet der Text am Strich, links davon beginnt er dort.
        let wanted = bounds.width * share - (share > 0.5 ? width : 0)
        view.place(at: CGPoint(x: bounds.minX + min(max(wanted, 0), max(bounds.width - width, 0)), y: bounds.minY), anchor: .topLeading, proposal: fit)
    }
}

/// Bis zu drei Auszahlungen im Jahr: je eine beschriftete Marke auf der Jahresachse, die jüngste unten. Die Höhe hat keine
/// Bedeutung, sie hält nur die Beschriftungen auseinander. Ab vier Auszahlungen zeichnet `Staircase`.
struct YearAxis: View {
    struct Mark: Equatable {
        let share: Double
        let amount: Double
        let party: String
    }

    static let maxMarks = 3
    let marks: [Mark]

    /// Auszahlungen eines Jahres, die früheste zuerst.
    static func marks(_ cases: [CaseFile], year: Int, calendar: Calendar = .current) -> [Mark] {
        cases.compactMap { c -> Mark? in
            guard c.stage == .paid, let d = c.paidAt else { return nil }
            let parts = calendar.dateComponents([.year, .month, .day], from: d)
            guard parts.year == year, let month = parts.month, let day = parts.day else { return nil }
            return Mark(share: (Double(month - 1) + Double(day - 1) / 31) / 12, amount: c.paidAmount, party: c.counterparty)
        }
        .sorted { $0.share < $1.share }
    }

    private static let row: CGFloat = 46

    var body: some View {
        let axisY = CGFloat(marks.count) * Self.row
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                ForEach(marks.indices, id: \.self) { i in
                    let x = CGFloat(marks[i].share) * w
                    Rectangle().fill(Palette.paid)
                        .frame(width: 2, height: axisY - CGFloat(i) * Self.row)
                        .offset(x: min(max(x - 1, 0), w - 2), y: CGFloat(i) * Self.row)
                }
                ForEach(marks.indices, id: \.self) { i in label(marks[i], width: w).offset(y: CGFloat(i) * Self.row) }
                Rectangle().fill(Palette.muted).frame(height: 1).offset(y: axisY)
                ForEach([0, 3, 6, 9], id: \.self) { m in
                    Text(Staircase.monthName(m)).font(Typo.fixed(12, max: 15))
                        .foregroundStyle(Palette.muted).offset(x: CGFloat(m) * w / 12, y: axisY + 4)
                }
            }
        }
        .frame(height: axisY + 24)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(marks.map { "\($0.party): \($0.amount.money())" }.joined(separator: ", "))
    }

    private func label(_ mark: Mark, width: CGFloat) -> some View {
        let x = CGFloat(mark.share) * width
        let left = mark.share > 0.6
        let room = max(left ? x - 8 : width - x - 8, 1)
        return VStack(alignment: left ? .trailing : .leading, spacing: 0) {
            Text(mark.amount.money()).font(Typo.fixed(15, .semibold, max: 18)).foregroundStyle(Palette.ink)
            Text(mark.party).font(Typo.fixed(13, max: 15)).foregroundStyle(Palette.muted)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .background(Palette.paper)
        .frame(width: room, alignment: left ? .trailing : .leading)
        .offset(x: left ? 0 : x + 8)
    }
}

/// „Treppe übers Jahr“ (Akten V3): zurückgeholtes Geld als Stufenlinie, Monate als feine Teilstriche.
struct Staircase: View {
    let values: [Double]
    var month: Int = Calendar.current.component(.month, from: .now)

    /// Monatsname in der Sprache der App (nicht der des iPhones).
    static func monthName(_ index: Int) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = AppLang.locale
        return cal.shortStandaloneMonthSymbols[index]
    }

    var body: some View {
        let top = max(values.max() ?? 0, 1)
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height - 16, step = w / 12
            ZStack(alignment: .topLeading) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h))
                    for (i, v) in values.prefix(month).enumerated() {
                        let y = h - CGFloat(v / top) * (h - 4)
                        p.addLine(to: CGPoint(x: CGFloat(i) * step, y: y))
                        p.addLine(to: CGPoint(x: CGFloat(i + 1) * step, y: y))
                    }
                }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                Rectangle().fill(Palette.line).frame(height: 1).offset(y: h)
                ForEach([0, 3, 6, 9], id: \.self) { m in
                    Text(Self.monthName(m)).font(Typo.fixed(12, max: 15))
                        .foregroundStyle(Palette.muted).offset(x: CGFloat(m) * step, y: h + 3)
                }
            }
        }
        .frame(height: 120)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("files.chart.a11y", (values.last ?? 0).money()))
    }
}

/// Ein Grund als Zeile: Haken (16 pt, Akzent) für Erfülltes, neutrales Zeichen (16 pt, grau) für Einschränkungen.
struct ReasonRow: View {
    let key: String
    var divider = false

    var body: some View {
        let met = ReasonKind.of(key) == .met
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: met ? "checkmark" : "minus.circle")
                .font(.system(size: 16, weight: met ? .semibold : .regular))
                .foregroundStyle(met ? Palette.accent : Palette.subtle)
                .accessibilityHidden(true)
            Text(T(key)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .top) { if divider { Rectangle().fill(Palette.line).frame(height: 1) } }
        .accessibilityElement(children: .combine)
    }
}

/// Breiter Hauptknopf in Pillenform (Auflage 3: ein Hauptknopf + Textlink statt Knopfpaar).
struct MainButton: View {
    let title: String
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20).padding(.vertical, 10)
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(Palette.onAccent)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Palette.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Textlink in Akzentfarbe.
struct TextLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zwei gleich gewichtete Antworten nebeneinander („Geld ist da“ / „Abgelehnt“), bei großer Schrift untereinander.
struct AnswerPair: View {
    struct Choice {
        let title: String
        let id: String
        let action: () -> Void
    }

    let choices: [Choice]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            ForEach(choices.indices, id: \.self) { i in
                Button(action: choices[i].action) {
                    Text(choices[i].title).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.8)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: 52, maxHeight: .infinity)
                        .background(Palette.tint, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(choices[i].id)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Überschrift eines Abschnitts, überall gleich.
struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile mit kleinem Blatt in fester Spalte, Titel, Stand und bei laufender Frist der kleinen Tagesleiste.
struct SheetRow: View {
    let look: MiniSheet.Look
    let title: String
    let subtitle: String
    var band: (total: Int, elapsed: Int)?

    var body: some View {
        HStack(spacing: 14) {
            MiniSheet(look: look)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                if let band { DayBar(total: band.total, elapsed: band.elapsed, height: 5).padding(.top, 3) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted).accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Kopf eines Reiters: Titel links, Datum klein rechts.
struct ScreenHeader: View {
    let title: String
    @Environment(\.today) private var today

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.head(32)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                .lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 8)
            Text(today.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)))
                .font(Typo.fixed(14, max: 18)).foregroundStyle(Palette.muted)
                .lineLimit(1)
        }
        .padding(.top, 8)
    }
}
