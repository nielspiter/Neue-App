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
                        Text(unit.symbol).font(Brand.font(.headline)).foregroundStyle(Brand.muted)
                        Spacer()
                        Stepper("", value: $target, in: 0...unit.plateMax, step: unit.plateStep)
                            .labelsHidden()
                            .accessibilityLabel(T("plates.target"))
                    }
                    Picker(T("plates.bar"), selection: $bar) {
                        ForEach(unit.bars, id: \.self) { Text(T("plates.bar.kg", unit.label(Self.format($0)))).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    PlateBarView(plates: result.plates.map { LoadPlate($0, size: unit.kgLookalike($0)) }, unit: unit)
                        .frame(height: 170)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("plates.a11y", result.plates.map { unit.label(Self.format($0)) }.joined(separator: ", ")))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("plates.perside"))
                            .font(Brand.label())
                            .foregroundStyle(Brand.muted)
                        if result.plates.isEmpty {
                            Text(T("plates.none")).font(Brand.font(.body))
                        } else {
                            ForEach(Self.grouped(result.plates), id: \.plate) { row in
                                HStack {
                                    Text("\(row.count) ×").font(Brand.number(.title3))
                                    Text(T("plates.plate.kg", unit.label(Self.format(row.plate)))).font(Brand.font(.body, weight: .semibold))
                                    Spacer()
                                }
                            }
                        }
                        if result.rest > 0 {
                            Text(T("plates.rest", unit.label(Self.format(result.rest))))
                                .font(Brand.font(.footnote))
                                .foregroundStyle(Brand.muted)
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

/// Eine Seite der Stange, gezeichnet wie überall in der App. Hier gibt es kein letztes Mal, also kein Orange.
struct PlateBarView: View {
    @Environment(\.colorScheme) private var scheme
    let plates: [LoadPlate]
    let unit: WeightUnit

    var body: some View {
        let colors = LoadColors.of(scheme)
        let end = LoadEnd(plates: plates, place: .spread, unitText: unit.symbol.uppercased())
        Canvas { context, size in
            end.draw(in: context, size: size, colors: colors)
        }
    }
}
