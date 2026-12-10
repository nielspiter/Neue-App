import SwiftUI
import PhotoCore

/// GP-0131 (Nr. 62, Stufe 2): Anzahl Portionen im Lebensmittel-Detail, als Bruch (ganze Zahl und ¼ … ¾) oder als
/// Dezimalzahl. Setzt dieselbe Menge (`grams`) wie das Grammfeld darüber; gerechnet wird mit der Portion laut Packung.
struct Z2PortionCountRow: View {
    @Binding var grams: Double?
    let serving: Double
    let unitSymbol: String

    @AppStorage(Z2SearchExtras.modeStorageKey) private var modeRaw = Z2SearchExtras.CountMode.fraction.rawValue
    @State private var decimalField: Double?
    @FocusState private var decimalFocused: Bool
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var mode: Z2SearchExtras.CountMode { Z2SearchExtras.CountMode(rawValue: modeRaw) ?? .fraction }
    private var servings: Double { Z2SearchExtras.servings(grams: grams, serving: serving) ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2TwoPart(minGap: style.spacing.s) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gp131.portion.title"))
                    Text(T("gp131.portion.serving", serving.formatted(.number.precision(.fractionLength(0...1))), unitSymbol))
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } trailing: {
                Text(Z2SearchExtras.text(servings, mode: mode))
                    .font(.title3.weight(.bold).monospacedDigit())
                    .accessibilityLabel(T("gp131.portion.title") + ": " + Z2SearchExtras.text(servings, mode: .decimal))
            }
            Picker(T("gp131.portion.title"), selection: $modeRaw) {
                ForEach(Z2SearchExtras.CountMode.allCases) { m in Text(T(m.titleKey)).tag(m.rawValue) }
            }
            .pickerStyle(.segmented)
            .frame(minHeight: Z2SearchExtras.minTap)
            switch mode {
            case .fraction: fractionInput
            case .decimal: decimalInput
            }
        }
        .padding(.vertical, style.spacing.xs)
    }

    private var fractionInput: some View {
        let parts = Z2SearchExtras.split(servings)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Stepper(value: Binding(get: { parts.whole },
                                   set: { setServings(Z2SearchExtras.servings(whole: $0, fraction: parts.fraction)) }),
                    in: 0...Int(Z2SearchExtras.maxServings)) {
                Text(T("gp131.portion.whole", parts.whole))
            }
            .frame(minHeight: Z2SearchExtras.minTap)
            Z2XxlStack(spacing: style.spacing.xs) {
                ForEach(Z2SearchExtras.fractions, id: \.self) { f in
                    let on = abs(parts.fraction - f) < 0.001
                    Button {
                        Haptics.tick()
                        setServings(Z2SearchExtras.servings(whole: parts.whole, fraction: f))
                    } label: {
                        Text(f == 0 ? "0" : Z2SearchExtras.fractionSymbol(f))
                            .font(.headline)
                            .foregroundColor(on ? style.primaryButtonText.color : style.primaryText.color)
                            .frame(maxWidth: .infinity, minHeight: Z2SearchExtras.minTap)
                            .background(on ? style.primaryButtonFill.color : style.secondaryButtonFill.color,
                                        in: RoundedRectangle(cornerRadius: style.cardRadius / 2))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("gp131.portion.fraction.a11y",
                                          Z2SearchExtras.text(Double(parts.whole) + f, mode: .decimal)))
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    private var decimalInput: some View {
        Z2TwoPart(minGap: style.spacing.s) {
            Text(T("gp131.portion.field"))
        } trailing: {
            TextField(Z2SearchExtras.text(servings, mode: .decimal), value: $decimalField,
                      format: .number.precision(.fractionLength(0...2)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 80, minHeight: Z2SearchExtras.minTap)
                .fixedSize()
                .focused($decimalFocused)
                .accessibilityLabel(T("gp131.portion.field"))
        }
        .onChange(of: decimalFocused) { _, focused in
            if !focused { applyDecimal() }
        }
        .onChange(of: decimalField) { _, _ in applyDecimal() }
    }

    private func applyDecimal() {
        guard let value = decimalField, value > 0 else { return }
        setServings(value)
    }

    private func setServings(_ value: Double) {
        let next = Z2SearchExtras.grams(servings: value, serving: serving)
        grams = next > 0 ? next : nil
    }
}

/// GP-0131 (Nr. 61, Stufe 2): Zeile „Weitere Nährwerte“, öffnet die vorhandenen Abschnitte als eigene Seite.
struct Z2MoreNutrientsLink<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        Section {
            NavigationLink {
                Form { content() }
                    .navigationTitle(T("gp131.more.title"))
                    .navigationBarTitleDisplayMode(.inline)
            } label: {
                Label(T("gp131.more.title"), systemImage: "list.bullet.rectangle")
                    .frame(minHeight: Z2SearchExtras.minTap, alignment: .leading)
            }
            .accessibilityHint(T("gp131.more.a11y"))
        }
    }
}
