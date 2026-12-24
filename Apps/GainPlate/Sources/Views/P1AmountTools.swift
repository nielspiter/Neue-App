import SwiftUI
import PhotoCore

/// Paket P1, Nr. 3 und 4: weitere Wege zur Menge in der Mengen-Auswahl (Packung, Etikett, Suche, eigene Lebensmittel
/// und Gerichte). Haushaltsmaße (EL, TL, Tasse, Glas, Stück, Portion) mit zwei angehefteten Einheiten vorn, und
/// „nach Makros“ („30 g Eiweiß davon“). Beides setzt nur die Grammzahl darüber; gebucht wird wie bisher in Gramm.
struct P1AmountTools: View {
    @Environment(\.theme) private var theme
    /// Kennung für das gemerkte Stückgewicht (Strichcode, Etikett oder Name).
    let itemID: String
    /// Portion laut Packung oder Etikett; ohne Angabe gibt es keine Einheit „Portion“.
    let servingGrams: Double?
    /// „g“ oder „ml“.
    let unitSymbol: String
    /// Werte je 100 g bzw. ml.
    let per100: Nutrients
    @Binding var grams: Double?

    @AppStorage(EntryPrefs.pinnedUnitsKey) private var pinnedRaw = ""
    @State private var unit: HouseholdUnit?
    @State private var quantity: Double? = 1
    @State private var pieceGrams: Double?
    @State private var showsAllUnits = false
    @State private var macro: MacroTarget = .protein
    @State private var macroValue: Double?
    @State private var loaded = false

    private var pinned: [HouseholdUnit] { HouseholdUnit.pinned(from: pinnedRaw) }
    private var units: [HouseholdUnit] {
        HouseholdUnit.ordered(available: HouseholdUnit.available(servingGrams: servingGrams), pinned: pinned)
    }
    private var shownUnits: [HouseholdUnit] {
        let pinnedShown: [HouseholdUnit] = units.filter { pinned.contains($0) }
        if showsAllUnits { return units }
        // Gewählte, nicht angeheftete Einheit bleibt sichtbar.
        if let unit, !pinnedShown.contains(unit) { return pinnedShown + [unit] }
        return pinnedShown
    }

    private var householdGrams: Double? {
        guard let unit else { return nil }
        return HouseholdUnit.grams(quantity: quantity ?? 0, unit: unit, servingGrams: servingGrams, pieceGrams: pieceGrams)
    }

    private var macroGrams: Double? {
        MacroAmount.grams(target: macroValue ?? 0, kind: macro, per100: per100)
    }

    var body: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(shownUnits) { option in unitChip(option) }
                    Button(showsAllUnits ? T("p1.unit.less") : T("p1.unit.more")) {
                        withAnimation(.snappy) { showsAllUnits.toggle() }
                    }
                    .buttonStyle(.borderless)
                    .font(GPText.body.font)
                }
            }
            if let unit {
                HStack {
                    Text(T("p1.unit.count"))
                    Spacer()
                    TextField("1", value: $quantity, format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                    Text(T(unit.titleKey)).foregroundStyle(Color.surfaceSecondary)
                }
                // D53 (Leitbild Nr. 62): schnelle Anzahl in halben Schritten.
                HStack(spacing: 8) {
                    ForEach([0.5, 1, 1.5, 2], id: \.self) { value in
                        Button(value.formatted(.number.precision(.fractionLength(0...1)))) {
                            quantity = value
                            Haptics.tick()
                        }
                        .buttonStyle(.bordered)
                        .tint(abs((quantity ?? 0) - value) < 0.001 ? theme.accent : .secondary)
                        .font(.subheadline)
                    }
                }
                if unit == .piece {
                    HStack {
                        Text(T("p1.unit.pieceWeight"))
                        Spacer()
                        TextField("0", value: $pieceGrams, format: .number.precision(.fractionLength(0...1)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 70)
                        Text(unitSymbol).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                if let householdGrams {
                    Text(T("p1.unit.result", householdGrams.whole, unitSymbol))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                } else if unit == .piece {
                    Text(T("p1.unit.pieceMissing")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
            }
        } header: {
            Text(T("p1.unit.title"))
        } footer: {
            Text(T("p1.unit.footer"))
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            pieceGrams = PieceWeights.grams(for: itemID) ?? servingGrams
        }
        .onChange(of: quantity) { _, _ in applyHousehold() }
        .onChange(of: pieceGrams) { _, new in
            if let new, unit == .piece { PieceWeights.save(new, for: itemID) }
            applyHousehold()
        }

        Section {
            Picker(T("p1.macro.pick"), selection: $macro) {
                ForEach(MacroTarget.allCases) { kind in Text(T(kind.titleKey)).tag(kind) }
            }
            .pickerStyle(.segmented)
            HStack {
                Text(T("p1.macro.want"))
                Spacer()
                TextField("0", value: $macroValue, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
                Text(macro.unitSymbol).foregroundStyle(Color.surfaceSecondary)
            }
            if (macroValue ?? 0) > 0 {
                if let macroGrams {
                    Text(T("p1.macro.result", macroGrams.whole, unitSymbol))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                } else {
                    Text(T("p1.macro.none")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
            }
        } header: {
            Text(T("p1.macro.title"))
        } footer: {
            Text(T("p1.macro.footer"))
        }
        .onChange(of: macroValue) { _, _ in applyMacro() }
        .onChange(of: macro) { _, _ in applyMacro() }
    }

    private func unitChip(_ option: HouseholdUnit) -> some View {
        let on: Bool = unit == option
        let isPinned: Bool = pinned.contains(option)
        return Button {
            Haptics.tick()
            unit = on ? nil : option
            applyHousehold()
        } label: {
            HStack(spacing: 4) {
                if isPinned { Image(systemName: "pin.fill").font(.caption2) }
                Text(T(option.titleKey))
            }
        }
        .buttonStyle(.bordered)
        .tint(on ? theme.accent : .secondary)
        .font(GPText.body.font)
        .accessibilityAddTraits(on ? .isSelected : [])
        .contextMenu {
            if !isPinned {
                Button {
                    pinnedRaw = HouseholdUnit.storage([option] + pinned)
                } label: {
                    Label(T("p1.unit.pin"), systemImage: "pin")
                }
            }
        }
    }

    private func applyHousehold() {
        guard let value = householdGrams else { return }
        grams = value
    }

    private func applyMacro() {
        guard let value = macroGrams else { return }
        grams = value
    }
}
