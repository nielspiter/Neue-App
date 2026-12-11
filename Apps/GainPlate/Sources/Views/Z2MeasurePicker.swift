import SwiftUI
import PhotoCore

/// GP-0355 Stufe 2 (Video 10.12., G22): Haushaltsmaße direkt unter der Gramm-Eingabe, nur die für dieses Lebensmittel
/// belegten (`Z2Measures.forProduct`). Ein Tipp setzt die Menge auf ein Maß; darunter die Anzahl in halben Schritten.
/// Die Grammzahl darüber bleibt frei änderbar. Farben und Maße nur aus `SurfaceStyle`.
/// GP-0355 USDA: Maße aus `BasicFoods.json` mit Namen und Gramm genau aus der Liste („1 EL (13,5 g)“). Die ersten
/// `Z2Measures.visibleCount` stehen sofort da, der Rest unter „Weitere Maße“. Bei großer Schrift untereinander.
struct Z2MeasurePicker: View {
    let measures: [Z2Measures.Measure]
    /// „g“ oder „ml“.
    let unitSymbol: String
    @Binding var grams: Double?
    @State private var chosen: String?
    @State private var showsMore: Bool = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var style: SurfaceStyle { SurfaceStyle.current }

    private var chosenMeasure: Z2Measures.Measure? {
        guard let chosen else { return nil }
        return measures.first { $0.id == chosen }
    }

    private var firstMeasures: [Z2Measures.Measure] { Array(measures.prefix(Z2Measures.visibleCount)) }
    private var moreMeasures: [Z2Measures.Measure] { Array(measures.dropFirst(Z2Measures.visibleCount)) }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            chipRow(firstMeasures)
            if !moreMeasures.isEmpty {
                Button {
                    Haptics.tick()
                    Z2Motion.change { showsMore.toggle() }
                } label: {
                    HStack(spacing: style.spacing.s) {
                        Text(T("gp355d.measure.more"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        Image(systemName: showsMore ? "chevron.up" : "chevron.down")
                            .font(.subheadline)
                            .foregroundColor(style.secondaryText.color)
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T("gp355d.measure.more"))
                .accessibilityValue(T(showsMore ? "gp355d.measure.open" : "gp355d.measure.closed"))
                if showsMore {
                    chipRow(moreMeasures)
                }
            }
            if let measure = chosenMeasure, let count = Z2Measures.count(grams: grams, measure: measure) {
                HStack(spacing: style.spacing.s) {
                    Text(T("gp355b.measure.count", name(measure)))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: style.spacing.s)
                    Button {
                        Haptics.tick()
                        grams = Z2Measures.grams(count: count - 0.5, measure: measure)
                    } label: {
                        Image(systemName: "minus.circle")
                            .font(.title3)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .disabled(count <= 0.5)
                    .accessibilityLabel(T("gp355b.measure.less"))
                    Text(count.formatted(.number.precision(.fractionLength(0...1))))
                        .font(.body.monospacedDigit())
                        .foregroundColor(style.primaryText.color)
                    Button {
                        Haptics.tick()
                        grams = Z2Measures.grams(count: count + 0.5, measure: measure)
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.title3)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel(T("gp355b.measure.more"))
                }
            }
        }
    }

    /// Name eines Maßes: USDA-Name mit Menge aus der Liste, sonst die Einheit („EL“, „Portion“).
    private func name(_ measure: Z2Measures.Measure) -> String {
        measure.title ?? T(measure.unit.titleKey)
    }

    /// Bei großer Schrift untereinander (nichts abgeschnitten), sonst nebeneinander zum Wischen.
    @ViewBuilder
    private func chipRow(_ list: [Z2Measures.Measure]) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                ForEach(list) { measure in chip(measure) }
            }
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: style.spacing.s) {
                    ForEach(list) { measure in chip(measure) }
                }
            }
        }
    }

    private func chip(_ measure: Z2Measures.Measure) -> some View {
        let on: Bool = chosen == measure.id
        let number: String = measure.grams.formatted(.number.precision(.fractionLength(0...1)))
        let amount: String = "\(number) \(unitSymbol)"
        let spoken: String = T(unitSymbol == "ml" ? "gp355d.measure.a11y.ml" : "gp355d.measure.a11y.g", name(measure), number)
        return Button {
            Haptics.tick()
            Z2Motion.change { chosen = measure.id }
            grams = measure.grams
        } label: {
            Text(T("gp355b.measure.chip", name(measure), amount))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(on ? style.background.color : style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, style.spacing.m)
                .frame(minHeight: 44)
                .background(Capsule().fill(on ? style.primaryText.color : style.secondaryText.color.opacity(0.15)))
                .contentShape(Capsule())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
