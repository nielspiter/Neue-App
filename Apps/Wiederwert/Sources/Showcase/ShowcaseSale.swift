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

/// Der Augenblick des Verkaufs: Der Betrag löst sich als Schild aus der Ecke, kippt und rastet wieder ein; dabei wird er vom Preis zum
/// Erlös (Orchidee), und die Summe des Monats zählt hoch. Einmal 0,5 Sekunden, dann erscheint „Weiter“; nichts schließt von selbst.
/// Mit „Bewegung reduzieren“ und VoiceOver sofort das Endbild.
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
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var shown: Double?
    @State private var lift: CGFloat = 0
    @State private var earned = false
    @State private var showsNext = false

    /// Lösen und Einrasten in Sekunden, dann eine kurze Ruhe bis zum Knopf.
    static let rise: Double = 0.2
    static let snap: Double = 0.3
    static let rest: Double = 0.6
    static let steps = 10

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

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        FoldPage(range: 200...600, ownHeight: large) {
            PhotoCorner(data: photo, label: Money.exact(sold, currency: currency), kind: .moment, height: large ? LargePhoto.limit : nil,
                        shape: shape, sold: earned, lift: lift)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("stack.filter.sold")).font(.largeTitle.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Self.caption(title: title, market: market)).lineLimit(3)
                    Text(Money.exact(shown ?? total.before, currency: total.currency) + " " + total.caption).monospacedDigit()
                }
                .font(.body).foregroundStyle(style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 20)
        } rest: {
            EmptyView()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            // Der Platz des Knopfs ist von Anfang an frei, nichts springt.
            BottomArea {
                Button { Haptics.tick(); onEnd() } label: { ButtonText(T("missing.next")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("soldNext")
            }
            .opacity(showsNext ? 1 : 0)
            .allowsHitTesting(showsNext)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .background(style.background.color.ignoresSafeArea())
        .task { await play() }
    }

    private func play() async {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotSoldLift") {
            // Nur für Belegbilder: mitten in der Bewegung, der Knopf ist noch nicht da.
            shown = total.after
            earned = true
            lift = 1
            return
        }
        guard !reduceMotion, !voiceOver, !defaults.bool(forKey: "shotSoldMoment") else {
            shown = total.after
            earned = true
            showsNext = true
            return
        }
        // Das Blatt „Für wie viel …“ gleitet noch hinaus.
        try? await Task.sleep(for: .milliseconds(450))
        Task { await countUp() }
        withAnimation(.easeOut(duration: Self.rise)) {
            lift = 1
            earned = true
        }
        try? await Task.sleep(for: .seconds(Self.rise))
        withAnimation(.spring(response: Self.snap, dampingFraction: 0.6)) { lift = 0 }
        try? await Task.sleep(for: .seconds(Self.snap))
        Haptics.success()
        try? await Task.sleep(for: .seconds(Self.rest))
        withAnimation(.easeInOut(duration: 0.2)) { showsNext = true }
    }

    private func countUp() async {
        for value in Self.values(from: total.before, to: total.after) {
            shown = value
            try? await Task.sleep(for: .seconds((Self.rise + Self.snap) / Double(Self.steps)))
        }
    }
}

/// Schritte bis verkauft: runde Punkte, die mit der Schrift wachsen und mittig zur ersten Textzeile stehen, der aktuelle betont.
struct PlanSteps: View {
    let steps: [RoadmapStep]
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 24
    /// Halbe Höhe der Großbuchstaben: So weit liegt die Mitte einer Zeile über ihrer Grundlinie.
    @ScaledMetric(relativeTo: .body) private var middle: CGFloat = 6

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 16) {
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
                    VStack(alignment: .leading, spacing: 0) {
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
    }
}
