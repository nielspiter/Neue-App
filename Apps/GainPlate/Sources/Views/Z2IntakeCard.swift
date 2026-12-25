import SwiftUI

/// GP-0355 (Video 10.12., C8): Kalorien-Karte auf „Heute“ mit genau zwei Zahlen, „Zugeführt“ und „Verbleibend“
/// (bzw. „Über dem Tagesziel“, ruhig, ohne Warnfarbe). Regeln in `Z2Intake`; Farben und Maße nur aus `SurfaceStyle`.
/// GP-0370 (D1/D2): ab Werk als Teller (`Z2PlateDayView`): „Verbleibend“ groß in der Mitte, „Zugeführt“ darunter, jede Mahlzeit
/// ein Stück des Rands. Ohne Tagesziel und bei Bedienungshilfen-Schriftgrößen die beiden Zahlen als Text wie bisher.
/// Antippen öffnet die Tagesübersicht wie bisher, ein Stück des Tellers seine Mahlzeit. Nur dort, wo `NewTodayView` Zahlen zeigt (nie im Schutzfall).
struct Z2IntakeCard: View {
    let values: Z2Intake.Values
    /// GP-0371 (P18): mit dem Sollbereich; bis zu dessen Ende heißt es „im Sollbereich“, nicht „über dem Tagesziel“.
    private var shown: Z2Intake.Values { Z2Intake.values(values, range: range) }
    var plate: Z2PlateDay? = nil
    var range: Z2TargetRange.Range? = nil
    var photos: [UUID: Data] = [:]
    var onOpenMeal: ((UUID) -> Void)? = nil
    var onOpenDay: (() -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var bigNumber: CGFloat = 30
    private var style: SurfaceStyle { SurfaceStyle.current }

    @ViewBuilder var body: some View {
        if let plate, !typeSize.isAccessibilitySize {
            plateCard(plate)
        } else {
            twoNumbers
        }
    }

    private func plateCard(_ plate: Z2PlateDay) -> some View {
        let eatenNumber: String = Z2Units.energyNumber(values.eaten)
        let eaten: String = values.hasEstimates ? Z2Units.sentence("gp291.approx", eatenNumber) : eatenNumber
        let second: String = Z2Intake.secondNumber(shown).map { Z2Units.energyNumber($0) } ?? "–"
        return VStack(spacing: style.spacing.m) {
            Z2PlateDayView(plate: plate, number: second,
                           label: Z2Units.sentence(Z2Intake.plateLabelKey(shown)),
                           photos: photos, isFulfilled: shown.isInRange, onOpenMeal: { onOpenMeal?($0) }, onOpenDay: { onOpenDay?() })
            VStack(spacing: style.spacing.xs) {
                Text(Z2Units.sentence("gp370.plate.eaten", eaten))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
                legend(plate)
            }
            .multilineTextAlignment(.center)
        }
        // GP-0373: der Teller steht frei auf der Seite, ohne Karte darum.
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
        .accessibilityAction { onOpenDay?() }
        .accessibilityActions {
            ForEach(plate.segments) { segment in
                Button(T("gp370.plate.open", segment.name)) { onOpenMeal?(segment.id) }
            }
        }
    }

    /// GP-0371 (D8): nur noch der Sollbereich braucht eine Erklärung.
    @ViewBuilder private func legend(_ plate: Z2PlateDay) -> some View {
        if plate.bandStart != nil, let range {
            legendItem(style.balanceGood.color,
                       Z2Units.sentence("gp300.range.band", Z2Units.energyNumber(range.low), Z2Units.energyNumber(range.high)))
        }
    }

    private func legendItem(_ color: Color, _ text: String) -> some View {
        HStack(spacing: style.spacing.xs) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text)
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .monospacedDigit()
        }
    }

    /// Vorlesetext: beide Zahlen und, wenn gezeigt, der Sollbereich.
    private var spoken: String {
        let base: String = Z2Intake.accessibilityText(shown)
        guard plate?.bandStart != nil, let range else { return base }
        return base + " " + Z2Units.sentence("gp300.range.band", Z2Units.energyNumber(range.low), Z2Units.energyNumber(range.high))
    }

    private var twoNumbers: some View {
        let titles: [String] = Z2Intake.titleKeys(shown)
        let second: String = Z2Intake.secondNumber(shown).map { Z2Units.energyNumber($0) } ?? "–"
        let eaten: String = Z2Units.energyNumber(values.eaten)
        return Z2XxlStack(alignment: .top, spacing: style.spacing.m) {
            column(T(titles[0]), values.hasEstimates ? Z2Units.sentence("gp291.approx", eaten) : eaten,
                   symbol: "fork.knife")
            if shown.isInRange {
                Label(T(titles[1]), systemImage: "checkmark.circle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.balanceGood.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                column(T(titles[1]), second, symbol: shown.isOver ? "arrow.up.right" : "hourglass")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Intake.accessibilityText(shown))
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
