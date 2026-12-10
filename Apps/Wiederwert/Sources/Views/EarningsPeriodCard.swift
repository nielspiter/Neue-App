import SwiftUI
import PhotoCore

/// DA-Z2-0011, nur mit `NewSurface.isOn`: Einnahmen nach Zeitraum (Woche, Monat, Jahr, alles) mit Gewinn.
/// Gewinn steht nur da, wo ein Einkaufspreis eingetragen ist; die Rechnung steht in `Selling.periodEarnings`.
struct EarningsPeriodCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var period: EarningsPeriod
    let result: PeriodEarnings
    /// WW-0261 (Q5, nur mit `PreviewFlag.earnings` anders als Euro): Währung aus `EarningsOne.currency`, wie die Rechnung.
    var currency = "EUR"

    var body: some View {
        let style = SurfaceStyle.current
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("earn.period.title")).font(theme.font(.body, weight: .semibold))
                    // WW-0136: Überschrift für den VoiceOver-Rotor.
                    .sectionHeader()
                segments(style: style)
                VStack(alignment: .leading, spacing: 8) {
                    line(T("earn.period.revenue"), Money.format(result.revenue, currency: currency, cents: true))
                    line(T("earn.period.sold"), "\(result.soldCount)")
                    if result.hasProfit {
                        line(T("earn.period.profit"), Money.format(result.profit, currency: currency, cents: true), strong: true)
                    }
                }
                .accessibilityElement(children: .combine)
                Text(footnote)
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Ehrliche Beschriftung: wofür der Gewinn gilt, was er nicht enthält, und was fehlt.
    private var footnote: String {
        if result.soldCount == 0 { return T("earn.period.empty") }
        if !result.hasProfit { return T("earn.period.noCost") }
        var text = T("earn.period.profit.note", result.profitCount, result.soldCount)
        if result.withoutCost > 0 { text += " " + T("earn.period.profit.partial") }
        return text
    }

    private func line(_ label: String, _ value: String, strong: Bool = false) -> some View {
        // WW-0136: bei größter Schrift Name und Betrag untereinander (sonst wird der Betrag gestaucht oder abgeschnitten).
        let large = LargeType.stacks(typeSize)
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return layout {
            Text(label).font(theme.font(.body, weight: strong ? .semibold : .regular)).foregroundStyle(strong ? Color.primary : Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            if !large { Spacer(minLength: 8) }
            Text(value).font(theme.font(.body, weight: .semibold)).monospacedDigit()
        }
    }

    @ViewBuilder
    private func segments(style: SurfaceStyle) -> some View {
        let all = ForEach(EarningsPeriod.allCases) { option in
            segment(option, style: style)
        }
        if typeSize.isAccessibilitySize {
            VStack(spacing: 8) { all }
        } else {
            HStack(spacing: 8) { all }
        }
    }

    private func segment(_ option: EarningsPeriod, style: SurfaceStyle) -> some View {
        let selected = option == period
        return Button {
            guard !selected else { return }
            Haptics.tick()
            WWMotion.change { period = option }
        } label: {
            Text(option.label)
                .font(theme.font(.footnote, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? style.accentTextOnTint.color : style.primaryText.color)
                .lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget)
                .background(Capsule().fill(selected ? style.accentTint.color : style.cardBorder.color))
                .overlay(Capsule().strokeBorder(selected ? style.accent.color : Color.clear, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.label)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
