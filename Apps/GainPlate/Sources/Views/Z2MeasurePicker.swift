import SwiftUI
import PhotoCore

/// GP-0355 Stufe 2 (Video 10.12., G22): Haushaltsmaße direkt unter der Gramm-Eingabe, nur die für dieses Lebensmittel
/// belegten (`Z2Measures.forProduct`). Ein Tipp setzt die Menge auf ein Maß; darunter die Anzahl in halben Schritten.
/// Die Grammzahl darüber bleibt frei änderbar. Farben und Maße nur aus `SurfaceStyle`.
struct Z2MeasurePicker: View {
    let measures: [Z2Measures.Measure]
    /// „g“ oder „ml“.
    let unitSymbol: String
    @Binding var grams: Double?
    @State private var chosen: HouseholdUnit?

    private var style: SurfaceStyle { SurfaceStyle.current }

    private var chosenMeasure: Z2Measures.Measure? {
        guard let chosen else { return nil }
        return measures.first { $0.unit == chosen }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: style.spacing.s) {
                    ForEach(measures) { measure in chip(measure) }
                }
            }
            if let measure = chosenMeasure, let count = Z2Measures.count(grams: grams, measure: measure) {
                HStack(spacing: style.spacing.s) {
                    Text(T("gp355b.measure.count", T(measure.unit.titleKey)))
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

    private func chip(_ measure: Z2Measures.Measure) -> some View {
        let on: Bool = chosen == measure.unit
        let amount: String = "\(measure.grams.formatted(.number.precision(.fractionLength(0...1)))) \(unitSymbol)"
        return Button {
            Haptics.tick()
            Z2Motion.change { chosen = measure.unit }
            grams = measure.grams
        } label: {
            Text(T("gp355b.measure.chip", T(measure.unit.titleKey), amount))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(on ? style.background.color : style.primaryText.color)
                .padding(.horizontal, style.spacing.m)
                .frame(minHeight: 44)
                .background(Capsule().fill(on ? style.primaryText.color : style.secondaryText.color.opacity(0.15)))
                .contentShape(Capsule())
        }
        .buttonStyle(.borderless)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
