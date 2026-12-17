import SwiftUI
import PhotoCore

/// Scheibenrechner: welche Scheiben je Seite auf die Stange gehören. Gratis (beim Marktführer Strong nur im Bezahl-Abo,
/// Video-Katalog docs/leitbild/videos/Haltungscheck/ZUSAMMENFASSUNG.md, „Gratis-Grenzen“). Rechnet nur, speichert nichts.
struct PlateCalculatorSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Einheit des Rechners: alle Werte hier (Ziel, Stange, Scheiben) stehen in dieser Einheit, nicht in kg.
    private let unit: WeightUnit
    @State private var target: Double
    @State private var bar: Double

    /// `start` in kg (wie gespeichert); in lb auf 5 lb gerundet, Stange 45 lb und Scheiben 45/35/25/10/5/2,5 lb.
    init(start: Double, unit: WeightUnit = WeightUnit.current) {
        self.unit = unit
        let firstBar = unit.bars.first ?? 20
        let value = unit == .kg ? start : (unit.value(start) / unit.plateStep).rounded() * unit.plateStep
        _target = State(initialValue: max(firstBar, value))
        _bar = State(initialValue: firstBar)
    }

    private var result: (plates: [Double], rest: Double) {
        LogMath.platesPerSide(target: target, bar: bar, plates: unit.plates)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(Self.format(target))
                            .font(Brand.number(.largeTitle))
                            .monospacedDigit()
                        Text(unit.symbol).font(Brand.font(.headline)).foregroundStyle(.secondary)
                        Spacer()
                        Stepper("", value: $target, in: 0...unit.plateMax, step: unit.plateStep)
                            .labelsHidden()
                            .accessibilityLabel(T("plates.target"))
                    }
                    Picker(T("plates.bar"), selection: $bar) {
                        ForEach(unit.bars, id: \.self) { Text(T("plates.bar.kg", unit.label(Self.format($0)))).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    PlateBarView(plates: result.plates.map(unit.kgLookalike))
                        .frame(height: 110)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("plates.a11y", result.plates.map { unit.label(Self.format($0)) }.joined(separator: ", ")))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("plates.perside").uppercased())
                            .font(Brand.label())
                            .foregroundStyle(.secondary)
                        if result.plates.isEmpty {
                            Text(T("plates.none")).font(Brand.font(.body))
                        } else {
                            ForEach(Self.grouped(result.plates), id: \.plate) { row in
                                HStack {
                                    Text("\(row.count) ×").font(Brand.number(.title3)).monospacedDigit()
                                    Text(T("plates.plate.kg", unit.label(Self.format(row.plate)))).font(Brand.font(.body, weight: .semibold))
                                    Spacer()
                                }
                            }
                        }
                        if result.rest > 0 {
                            Text(T("plates.rest", unit.label(Self.format(result.rest))))
                                .font(Brand.font(.footnote))
                                .foregroundStyle(Brand.plateRed)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(T("plates.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    static func grouped(_ plates: [Double]) -> [(plate: Double, count: Int)] {
        var rows: [(plate: Double, count: Int)] = []
        for plate in plates {
            if let last = rows.last, last.plate == plate {
                rows[rows.count - 1].count += 1
            } else {
                rows.append((plate, 1))
            }
        }
        return rows
    }

    static func format(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%g", value)
            .replacingOccurrences(of: ".", with: AppLanguage.locale.decimalSeparator ?? ",")
    }
}

/// Eine Seite der Stange mit Scheiben in Wettkampffarben (25 rot, 20 blau, 15 gelb, 10 grün, 5 weiß, klein grau).
struct PlateBarView: View {
    let plates: [Double]

    var body: some View {
        Canvas { context, size in
            let mid = size.height / 2
            context.fill(Path(CGRect(x: 0, y: mid - 4, width: size.width, height: 8)), with: .color(Color.secondary.opacity(0.5)))
            context.fill(Path(CGRect(x: 8, y: mid - 14, width: 8, height: 28)), with: .color(Color.secondary))
            var x: CGFloat = 20
            for plate in plates {
                let h = Self.height(plate) * size.height
                let w = Self.width(plate)
                let rect = CGRect(x: x, y: mid - h / 2, width: w, height: h)
                context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(Self.color(plate)))
                context.stroke(Path(roundedRect: rect, cornerRadius: 3), with: .color(Brand.ink.opacity(0.6)), lineWidth: 1)
                x += w + 2
            }
        }
    }

    static func color(_ plate: Double) -> Color {
        switch plate {
        case 25: return Brand.plateRed
        case 20: return Color(hex: 0x1F5FBF)
        case 15: return Brand.plateYellow
        case 10: return Color(hex: 0x2E9B4A)
        case 5: return Brand.chalk
        default: return Color(hex: 0x9A9CA3)
        }
    }

    static func height(_ plate: Double) -> CGFloat {
        plate >= 10 ? 1.0 : (plate >= 5 ? 0.62 : (plate >= 2.5 ? 0.5 : 0.4))
    }

    static func width(_ plate: Double) -> CGFloat {
        plate >= 20 ? 16 : (plate >= 10 ? 12 : 8)
    }
}
