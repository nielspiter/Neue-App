import SwiftUI

/// GP-0336 (Vorschau „Fortschritt Platz 3: Fünf Messstreifen“): eine Karte mit bis zu fünf gleich gebauten Streifen.
/// Gezeigt nur in der Vorschau und nur, wo die Seite ohnehin Gewichtszahlen zeigt (nie im Schutzfall).
struct Z2MeasureStripsCard: View {
    let journey: Z2ProgressBoard.Journey?
    let averageEaten: Double?
    let range: Z2TargetRange.Range?
    let target: Double?
    let balance: Z2ProgressBoard.Balance?
    let bmi: Double?
    /// Weg zur Seite „Was der BMI sagt“ wie auf der BMI-Karte (nur wo dort erlaubt).
    var onExplainBmi: (() -> Void)? = nil
    @ScaledMetric(relativeTo: .body) private var scaledTrack: CGFloat = 8
    /// Bei größter Schrift begrenzt, damit die Marke Band und Strich nicht verdeckt.
    private var track: CGFloat { min(scaledTrack, 14) }
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Mindestens ein Streifen hat Werte.
    static func hasContent(journey: Z2ProgressBoard.Journey?, averageEaten: Double?, balance: Z2ProgressBoard.Balance?,
                           bmi: Double?) -> Bool {
        journey != nil || (averageEaten ?? 0) > 0 || balance != nil || bmi.flatMap(Z2MeasureStrips.bmi) != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp336.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if let journey {
                strip(title: T("gp336.weight.title"), value: Units.massText(journey.currentKg),
                      scale: Z2MeasureStrips.weight(journey),
                      caption: T("gp336.weight.caption", Units.massText(journey.startKg), Units.massText(journey.goalKg)))
                strip(title: T("gp336.change.title"), value: Units.massText(journey.changeKg, signed: true),
                      scale: Z2MeasureStrips.change(journey),
                      caption: Z2MeasureStrips.goalReached(journey) ? T("gp336.change.reached")
                          : T("gp324.strip.left", Units.massText(abs(journey.leftKg))))
            }
            if let averageEaten, let scale = Z2MeasureStrips.kcal(average: averageEaten, low: range?.low, high: range?.high,
                                                                  target: target) {
                strip(title: T("gp336.kcal.title"), value: kcalText(averageEaten), scale: scale, caption: kcalCaption)
            }
            if let balance {
                strip(title: T("gp336.spent.title"), value: kcalText(balance.expenditure),
                      scale: Z2MeasureStrips.spent(balance),
                      caption: Z2ProgressBoard.balanceText(balance) + "\n" + T("gp295.balance.note"))
            }
            if let bmi, let scale = Z2MeasureStrips.bmi(bmi) {
                let names: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
                strip(title: T("ns.bmi.title"), value: bmi.formatted(.number.precision(.fractionLength(1))), scale: scale,
                      caption: T(names[NewProgressSummary.bmiBand(bmi)]) + "\n" + T("ns.bmi.note"))
                if let onExplainBmi {
                    Button(action: onExplainBmi) {
                        Text(T("z2.bmi.link"))
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(style.primaryText.color)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// GP-0354 (Regel GP-0348): Zahl einmal umgerechnet (`Z2Balance.energy`), Satz über `Z2Units.sentence`, nie über `T()`.
    private func kcalText(_ value: Double) -> String {
        Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(value))
    }

    private var kcalCaption: String {
        if let range {
            return Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))
        }
        if let target { return Z2Units.sentence("gp336.kcal.tick", Z2Balance.energy(target)) }
        return ""
    }

    private func strip(title: String, value: String, scale: Z2MeasureStrips.Scale, caption: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } trailing: {
                Text(value)
                    .font(.system(.title3, design: style.numberDesign).weight(.bold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                    .modifier(Z2NumberLine(minScale: 0.6))
            }
            GeometryReader { geo in
                let width: CGFloat = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color).frame(height: track)
                    if let band = scale.band {
                        Rectangle()
                            .fill(style.kcalAccent.color.opacity(0.3))
                            .frame(width: max(width * (band.upperBound - band.lowerBound), 2), height: track)
                            .offset(x: width * band.lowerBound)
                    }
                    if scale.fills {
                        Capsule().fill(style.balanceGood.color).frame(width: max(track, width * scale.point), height: track)
                    }
                    if let tick = scale.tick {
                        Rectangle()
                            .fill(style.secondaryText.color)
                            .frame(width: 2, height: track * 2)
                            .offset(x: min(max(width * tick - 1, 0), max(width - 2, 0)))
                    }
                    if !scale.fills {
                        Circle()
                            .fill(style.primaryText.color)
                            .frame(width: track * 2, height: track * 2)
                            .offset(x: min(max(width * scale.point - track, 0), max(width - track * 2, 0)))
                    }
                }
                .frame(height: track * 2)
            }
            .frame(height: track * 2)
            .accessibilityHidden(true)
            if !caption.isEmpty {
                Text(caption)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
