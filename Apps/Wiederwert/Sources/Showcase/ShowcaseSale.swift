import SwiftUI
import PhotoCore

// Design „Schaufenster“, Verkauf: der kurze Augenblick beim Eintragen und die Schritte bis verkauft.

/// Die Monatssumme im Augenblick des Verkaufs: vorher und nachher (reine Rechnung, testbar). Dieselbe Regel wie „im Dezember
/// verkauft“ über der Liste (`Selling.periodEarnings`), für den Monat, in dem das Teil verkauft wurde.
struct SaleTotal: Equatable {
    let before: Double
    let after: Double
    let currency: String
    /// Ein Tag des Monats, um den es geht.
    let month: Date

    /// `items`: alle Teile, `item` schon als verkauft eingetragen. Ein Verkauf ohne Betrag (verschenkt) ändert die Summe nicht.
    static func of(_ items: [ClosetItem], sold item: ClosetItem, now: Date = .now, calendar: Calendar = .current) -> SaleTotal {
        let month = item.soldAt ?? now
        let all = items.contains { $0.id == item.id } ? items : items + [item]
        let after = Selling.periodEarnings(all, period: .month, now: month, calendar: calendar).revenue
        let before = Selling.periodEarnings(all.filter { $0.id != item.id }, period: .month, now: month, calendar: calendar).revenue
        return SaleTotal(before: before, after: after, currency: EarningsOne.currency(of: all).code, month: month)
    }

    var caption: String { SoldHeader.caption(.month, now: month) }
}

/// Der Augenblick des Verkaufs, Regel „Ecke“: Offen heißt, im Teil steckt noch Geld; verkauft schließt sie sich. Der Preis löst sich
/// aus der Ecke und gleitet hinunter, das Foto wächst zur vollen Form zusammen, darunter zählt die Summe des Monats hoch. Mit
/// „Bewegung reduzieren“ sofort das Endbild.
struct SoldMoment: View {
    let photo: Data?
    let title: String
    /// Börse des Verkaufs; leer = nicht angegeben.
    let market: String
    let sold: Double
    let currency: String
    let total: SaleTotal
    var shape: ItemShape = .wearable
    let onEnd: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var shown: Double?
    @State private var closed = false
    @State private var leaving = false

    /// Schließen und Zählen je 0,6 Sekunden, danach steht das Endbild lange genug zum Lesen.
    static let count: Double = 0.6
    static let hold: Double = 1.6
    static let steps = 12

    /// Zwischenstände von einem Betrag zum anderen, der letzte ist genau das Ziel (reine Rechnung, testbar).
    static func values(from start: Double, to end: Double, steps: Int = SoldMoment.steps) -> [Double] {
        guard steps > 1, start != end else { return [end] }
        return (1...steps).map { step in
            step == steps ? end : (start + (end - start) * Double(step) / Double(steps)).rounded()
        }
    }

    /// „Aran-Pullover, bei Vinted“.
    static func caption(title: String, market: String) -> String {
        market.isEmpty ? title : T("show.sold.at", title, market)
    }

    private func text(_ value: Double, _ currency: String) -> String { Money.format(value, currency: currency, cents: value != value.rounded()) }

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoCorner(data: photo, label: text(sold, currency), kind: .draft,
                                height: large ? LargePhoto.height(in: proxy.size.height) : min(395, proxy.size.height * 0.52), shape: shape, closes: closed)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("stack.filter.sold")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        Text(Self.caption(title: title, market: market)).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .lineLimit(2)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                    .padding(.horizontal, 10)
                    VStack(alignment: .leading, spacing: 0) {
                        BigNumber(text: text(shown ?? total.before, total.currency), size: 56)
                        Text(total.caption).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, large ? 16 : 40)
                    .padding(.horizontal, 10)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)
            }
            .scrollDisabled(true)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .background(style.background.color.ignoresSafeArea())
        .opacity(leaving ? 0 : 1)
        .accessibilityHidden(true)
        .task { await play() }
    }

    private func play() async {
        let still = UserDefaults.standard.bool(forKey: "shotSoldMoment")
        guard !reduceMotion, !still else {
            shown = total.after
            closed = true
            if !still { await finish() }
            return
        }
        try? await Task.sleep(for: .milliseconds(450))
        withAnimation(.easeInOut(duration: Self.count)) { closed = true }
        // Die Summe beginnt zu zählen, wenn der Preis unten ankommt.
        try? await Task.sleep(for: .seconds(Self.count * 0.7))
        for value in Self.values(from: total.before, to: total.after) {
            shown = value
            try? await Task.sleep(for: .seconds(Self.count / Double(Self.steps)))
        }
        await finish()
    }

    private func finish() async {
        try? await Task.sleep(for: .seconds(Self.hold))
        withAnimation(.easeInOut(duration: reduceMotion ? 0.2 : 0.4)) { leaving = true }
        try? await Task.sleep(for: .milliseconds(420))
        onEnd()
    }
}

/// Schritte bis verkauft: runde Punkte, die mit der Schrift wachsen und mittig zur ersten Textzeile stehen, der aktuelle betont.
struct PlanSteps: View {
    let steps: [RoadmapStep]
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 22
    /// Halbe Höhe der Großbuchstaben: So weit liegt die Mitte einer Zeile über ihrer Grundlinie.
    @ScaledMetric(relativeTo: .body) private var middle: CGFloat = 6

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 14) {
            ForEach(steps) { step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    ZStack {
                        Circle().fill(step.state == .done ? style.accentTint.color : Color.clear)
                        Circle().strokeBorder(step.state == .current ? style.accentText.color : style.cardBorder.color,
                                              lineWidth: step.state == .done ? 0 : 2)
                        if step.state == .done {
                            Image(systemName: "checkmark").font(.system(size: side * 0.55, weight: .bold)).foregroundStyle(style.accentTextOnTint.color)
                        }
                    }
                    .frame(width: side, height: side)
                    .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + middle }
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title).font(.body.weight(step.state == .current ? .semibold : .regular))
                            .foregroundStyle(step.state == .upcoming ? style.secondaryText.color : style.primaryText.color)
                        if step.state == .current {
                            Text(step.detail).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(step.state == .done ? T("steps.done") : "")
                .accessibilityAddTraits(step.state == .current ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
    }
}
