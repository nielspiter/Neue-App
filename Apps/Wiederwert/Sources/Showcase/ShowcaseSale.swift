import SwiftUI
import PhotoCore

// Design „Schaufenster“, Verkauf: der kurze Augenblick beim Eintragen und die Schritte bis verkauft.

/// Der Verkauf passiert in der Preis-Ecke: Dort zählt der verlangte Preis zum erzielten, die Ecke wächst, darunter steht
/// „Verkauft“. Danach geht das Foto weg und der Fahrplan steht wieder da. Mit „Bewegung reduzieren“ nur das Endbild.
struct SoldMoment: View {
    let photo: Data?
    let title: String
    /// Börse des Verkaufs; leer = nicht angegeben.
    let market: String
    /// Verlangter Preis; `nil` = keiner, dann steht gleich der Erlös da.
    let asked: Double?
    let sold: Double
    let currency: String
    var shape: ItemShape = .wearable
    let onEnd: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var shown: Double?
    @State private var grown = false
    @State private var leaving = false

    /// Zählen in 0,6 Sekunden, danach steht das Endbild lange genug zum Lesen.
    static let count: Double = 0.6
    static let hold: Double = 1.4
    static let steps = 12

    /// Zwischenstände vom verlangten zum erzielten Preis, der letzte ist genau der Erlös (reine Rechnung, testbar).
    static func values(from asked: Double, to sold: Double, steps: Int = SoldMoment.steps) -> [Double] {
        guard steps > 1, asked != sold else { return [sold] }
        return (1...steps).map { step in
            step == steps ? sold : (asked + (sold - asked) * Double(step) / Double(steps)).rounded()
        }
    }

    /// „Aran-Pullover, bei Vinted“.
    static func caption(title: String, market: String) -> String {
        market.isEmpty ? title : T("show.sold.at", title, market)
    }

    private func text(_ value: Double) -> String { Money.format(value, currency: currency, cents: value != value.rounded()) }

    var body: some View {
        let style = SurfaceStyle.current
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoCorner(data: photo, label: text(shown ?? asked ?? sold), kind: grown ? .price : .draft,
                                height: min(395, proxy.size.height * (typeSize.isAccessibilitySize ? 0.44 : 0.6)), shape: shape)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("stack.filter.sold")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        Text(Self.caption(title: title, market: market)).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 10)
                    .padding(.top, 20)
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)
                .scaleEffect(leaving && !reduceMotion ? 0.22 : 1, anchor: .topLeading)
                .opacity(leaving ? 0 : 1)
            }
            .scrollDisabled(true)
        }
        .background(style.background.color.ignoresSafeArea())
        .opacity(leaving ? 0 : 1)
        .accessibilityHidden(true)
        .task { await play() }
    }

    private func play() async {
        let still = UserDefaults.standard.bool(forKey: "shotSoldMoment")
        guard !reduceMotion, !still, let asked else {
            shown = sold
            grown = true
            if !still { await finish() }
            return
        }
        try? await Task.sleep(for: .milliseconds(350))
        withAnimation(.easeInOut(duration: Self.count)) { grown = true }
        for value in Self.values(from: asked, to: sold) {
            shown = value
            try? await Task.sleep(for: .seconds(Self.count / Double(Self.steps)))
        }
        await finish()
    }

    /// Das Foto geht nach oben weg, dorthin, wo im Fahrplan das verkaufte Teil steht.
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
