import SwiftUI

/// GP-0355 (Video 10.12., C8): Kalorien-Karte auf „Heute“ mit genau zwei Zahlen, „Zugeführt“ und „Verbleibend“
/// (bzw. „Über dem Tagesziel“, ruhig, ohne Warnfarbe). Regeln in `Z2Intake`; Farben und Maße nur aus `SurfaceStyle`.
/// Antippen öffnet die Tagesübersicht wie bisher. Nur dort, wo `NewTodayView` Zahlen zeigt (nie im Schutzfall).
struct Z2IntakeCard: View {
    let values: Z2Intake.Values
    var onOpenDay: (() -> Void)? = nil
    @ScaledMetric(relativeTo: .title) private var bigNumber: CGFloat = 30
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let titles: [String] = Z2Intake.titleKeys(values)
        let second: String = Z2Intake.secondNumber(values).map { Z2Units.energyNumber($0) } ?? "–"
        let eaten: String = Z2Units.energyNumber(values.eaten)
        return Z2XxlStack(alignment: .top, spacing: style.spacing.m) {
            column(T(titles[0]), values.hasEstimates ? Z2Units.sentence("gp291.approx", eaten) : eaten,
                   symbol: "fork.knife")
            column(T(titles[1]), second, symbol: values.isOver ? "arrow.up.right" : "hourglass")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Intake.accessibilityText(values))
        .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
        .onTapGesture { onOpenDay?() }
    }

    private func column(_ title: String, _ value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(value)
                    .font(.system(size: bigNumber, weight: .bold, design: style.numberDesign))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(Z2Units.sentence("gp291.unit"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
