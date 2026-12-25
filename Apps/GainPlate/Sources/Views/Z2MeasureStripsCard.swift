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
    /// GP-0356 (Auswahl 13.12., Punkt 5): Gewicht als Abweichung vom Zielgewicht, Kalorien gegen
    /// den Sollbereich mit Schnitt und kcal darüber/darunter. Ab Werk an; die Vorschau „Fünf Messstreifen“ bleibt wie sie war.
    var auswahl: Bool = false
    private let track: CGFloat = 6
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Mindestens ein Streifen hat Werte.
    static func hasContent(journey: Z2ProgressBoard.Journey?, averageEaten: Double?, balance: Z2ProgressBoard.Balance?,
                           bmi: Double?) -> Bool {
        journey != nil || (averageEaten ?? 0) > 0 || balance != nil || bmi.flatMap(Z2MeasureStrips.bmi) != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp336.title"))
                .font(.title3.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if auswahl, let journey {
                let deviation: Double = Z2MeasureStrips.goalDeviation(journey)
                // GP-0374: der ganze Weg als eine Strecke mit beschrifteten Enden, daneben die Abweichung vom Zielgewicht.
                strip(title: T("gp356.strip.goal.title"), value: goalValue(deviation, journey: journey), scale: Z2MeasureStrips.weight(journey),
                      caption: goalCaption(deviation, journey: journey),
                      ends: (T("gp355c.goal.start") + " " + Units.massText(journey.startKg),
                             T("gp355c.goal.target") + " " + Units.massText(journey.goalKg)))
            } else if let journey {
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
                if auswahl, let range {
                    strip(title: T("gp356.strip.kcal.title"), value: kcalText(averageEaten), scale: scale,
                          caption: rangeCaption(averageEaten, range: range),
                          ends: kcalEnds(Z2MeasureStrips.kcalTop(average: averageEaten, high: range.high, target: target)))
                } else {
                    strip(title: T("gp336.kcal.title"), value: kcalText(averageEaten), scale: scale, caption: kcalCaption,
                          ends: kcalEnds(Z2MeasureStrips.kcalTop(average: averageEaten, high: range?.high, target: target)))
                }
            }
            if let balance {
                strip(title: T("gp336.spent.title"), value: kcalText(balance.expenditure),
                      scale: Z2MeasureStrips.spent(balance),
                      // GP-0375: der zweite Strich ist das Gegessene; ohne Worte blieb er rätselhaft.
                      caption: [Z2ProgressBoard.balanceText(balance),
                                Z2Units.sentence("gp375.strip.spent.tick", Z2Balance.energy(balance.intake)),
                                T("gp295.balance.note")].joined(separator: "\n"),
                      ends: kcalEnds(Z2MeasureStrips.spentTop(balance)))
            }
            if let bmi, let scale = Z2MeasureStrips.bmi(bmi) {
                let names: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
                strip(title: T("ns.bmi.title"), value: bmi.formatted(.number.precision(.fractionLength(1))), scale: scale,
                      caption: T(names[NewProgressSummary.bmiBand(bmi)]) + "\n" + T("ns.bmi.note"),
                      ends: (Int(Z2MeasureStrips.bmiLow).formatted(), Int(Z2MeasureStrips.bmiHigh).formatted()))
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
    }

    /// Rechts neben dem Titel: was bis zum Zielgewicht fehlt; ist es erreicht, die Abweichung mit Vorzeichen.
    private func goalValue(_ deviation: Double, journey: Z2ProgressBoard.Journey) -> String {
        Z2MeasureStrips.goalReached(journey) || Z2MeasureStrips.atGoal(deviation)
            ? Units.massText(deviation, signed: true) : T("gp374.strip.goal.left", Units.massText(abs(deviation)))
    }

    private func kcalEnds(_ top: Double) -> (String, String) { (Z2Balance.energy(0), Z2Balance.energy(top)) }

    /// GP-0354 (Regel GP-0348): Zahl einmal umgerechnet (`Z2Balance.energy`), Satz über `Z2Units.sentence`, nie über `T()`.
    private func kcalText(_ value: Double) -> String {
        Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(value))
    }

    /// GP-0356: „2,0 kg über dem Zielgewicht (Ziel 83,3 kg)“ bzw. „Zielgewicht erreicht“; davor das Gewicht von jetzt.
    private func goalCaption(_ deviation: Double, journey: Z2ProgressBoard.Journey) -> String {
        if Z2MeasureStrips.atGoal(deviation) { return T("gp356.strip.goal.at", Units.massText(journey.goalKg)) }
        // Unterwegs steht „noch …“ schon rechts oben und das Ziel am Ende der Strecke; hier fehlt nur das Gewicht von jetzt.
        guard Z2MeasureStrips.goalReached(journey) else {
            return T("gp355c.goal.now") + " " + Units.massText(journey.currentKg)
        }
        let key: String = deviation < 0 ? "gp356.strip.goal.under" : "gp356.strip.goal.over"
        return T(key, Units.massText(abs(deviation)), Units.massText(journey.goalKg))
    }

    /// GP-0356: Sollbereich, dazu wie viele kcal der Schnitt darüber oder darunter liegt (nicht gegen den Tagesbedarf).
    private func rangeCaption(_ average: Double, range: Z2TargetRange.Range) -> String {
        let band: String = Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))
        let deviation: Double = Z2MeasureStrips.rangeDeviation(average: average, low: range.low, high: range.high)
        let line: String
        if deviation < 0 {
            line = Z2Units.sentence("gp356.strip.kcal.under", Z2Balance.energy(-deviation))
        } else if deviation > 0 {
            line = Z2Units.sentence("gp356.strip.kcal.over", Z2Balance.energy(deviation))
        } else {
            line = T("gp356.strip.kcal.inside")
        }
        return band + "\n" + line
    }

    private var kcalCaption: String {
        if let range {
            return Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))
        }
        if let target { return Z2Units.sentence("gp336.kcal.tick", Z2Balance.energy(target)) }
        return ""
    }

    /// Ein Streifen mit beschrifteten Enden. Die Stelle von heute ist ein senkrechter Strich, kein Knopf: nichts zum Ziehen.
    private func strip(title: String, value: String, scale: Z2MeasureStrips.Scale, caption: String,
                       ends: (String, String)? = nil) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(title)
                    .font(.body)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } trailing: {
                Text(value)
                    .font(.system(.title3, design: style.numberDesign).weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .modifier(Z2NumberLine(minScale: 0.6))
            }
            GeometryReader { geo in
                let width: CGFloat = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Z2PlateTone.track.color).frame(height: track)
                    if let band = scale.band {
                        Capsule()
                            .fill(Z2PlateTone.range.color)
                            .frame(width: max(width * (band.upperBound - band.lowerBound), 2), height: track)
                            .offset(x: width * band.lowerBound)
                    }
                    if scale.fills {
                        Capsule().fill(style.kcalAccent.color).frame(width: max(track, width * scale.point), height: track)
                    }
                    if let tick = scale.tick {
                        Rectangle()
                            .fill(style.secondaryText.color)
                            .frame(width: 2, height: 12)
                            .offset(x: min(max(width * tick - 1, 0), max(width - 2, 0)))
                    }
                    if !scale.fills {
                        Capsule()
                            .fill(style.kcalAccent.color)
                            .frame(width: 3, height: 16)
                            .padding(.horizontal, 2)
                            .background(style.background.color)
                            .offset(x: min(max(width * scale.point - 3.5, 0), max(width - 7, 0)))
                    }
                }
                .frame(height: 16)
            }
            .frame(height: 16)
            .accessibilityHidden(true)
            if let ends {
                HStack(alignment: .firstTextBaseline) {
                    Text(ends.0)
                    Spacer(minLength: style.spacing.s)
                    Text(ends.1).multilineTextAlignment(.trailing)
                }
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .accessibilityHidden(true)
            }
            if !caption.isEmpty {
                Text(caption)
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, style.spacing.s)
        .accessibilityElement(children: .combine)
    }
}
