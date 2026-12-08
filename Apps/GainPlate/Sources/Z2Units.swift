import SwiftUI
import PhotoCore

/// GP-0111 (D281, Stufe 2): Profil-Karte „Einheiten“ für die vorhandene Wahl (`Units`: kg/lb, cm/in, kcal/kJ). Dieselben
/// drei Schlüssel wie die Seite „Einheiten“ in den Einstellungen (`UnitsSettingsSection`), es gibt keine zweite Wahrheit;
/// gespeichert und gerechnet wird weiter metrisch. Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus
/// `SurfaceStyle.isStage2(defaults:)`, nie aus dem rohen Schlüssel. Die Umrechnung und die Texte stehen hier als reine
/// Funktionen, damit sie ohne Bildschirm geprüft werden können.
enum Z2Units {
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Eine Auswahl-Möglichkeit: Wert im Speicher, Zeichen auf der Fläche und Schlüssel für die gesprochene Bezeichnung.
    struct Option: Equatable, Identifiable {
        let id: String
        let symbol: String
        let spokenKey: String
    }

    static var massOptions: [Option] {
        Units.Mass.allCases.map { Option(id: $0.rawValue, symbol: Units.symbol($0), spokenKey: "gp111.unit.\($0.rawValue)") }
    }
    static var lengthOptions: [Option] {
        Units.Length.allCases.map { Option(id: $0.rawValue, symbol: Units.symbol($0), spokenKey: "gp111.unit.\($0.rawValue)") }
    }
    static var energyOptions: [Option] {
        Units.Energy.allCases.map { Option(id: $0.rawValue, symbol: Units.symbol($0), spokenKey: "gp111.unit.\($0.rawValue)") }
    }

    /// Speichert die Wahl unter dem Schlüssel von `Units`; unbekannte Werte werden nicht gespeichert.
    @discardableResult
    static func select(_ value: String, key: String, defaults: UserDefaults = .standard) -> Bool {
        let valid: Bool
        switch key {
        case Units.massKey: valid = Units.Mass(rawValue: value) != nil
        case Units.lengthKey: valid = Units.Length(rawValue: value) != nil
        case Units.energyKey: valid = Units.Energy(rawValue: value) != nil
        default: valid = false
        }
        guard valid else { return false }
        defaults.set(value, forKey: key)
        return true
    }

    // MARK: Energie auf Heute und Fortschritt (Zahl und Beschriftung folgen derselben Wahl)

    /// Große Zahl in der gewählten Energie-Einheit (ganze Zahl, Format der Sprache).
    static func energyNumber(_ kcal: Double, unit: Units.Energy = Units.energy, locale: Locale = .current) -> String {
        Units.number(Units.displayEnergy(kcal, unit), decimals: 0, signed: false, locale: locale)
    }

    /// Beschriftung ohne Zahl („kcal übrig“): das Wort „kcal“ wird zur gewählten Einheit („kJ übrig“).
    static func relabel(_ text: String, unit: Units.Energy = Units.energy) -> String {
        unit == .kcal ? text : text.replacingOccurrences(of: "kcal", with: Units.symbol(unit))
    }

    /// GP-0215: Satz „Ø … kcal an Tagen mit Einträgen“ unter der Wochenkarte in derselben Einheit wie die Balken.
    static func weekAverageText(_ kcal: Double, on: Bool, unit: Units.Energy = Units.energy) -> String {
        guard on, unit != .kcal else { return T("ns.week.average", kcal.whole) }
        return relabel(T("ns.week.average", energyNumber(kcal, unit: unit)), unit: unit)
    }

    /// Wert für Diagramme (Balken, Ziel-Linie, Achse) in der gewählten Energie-Einheit.
    static func chartEnergy(_ kcal: Double, unit: Units.Energy = Units.energy) -> Double {
        Units.displayEnergy(kcal, unit)
    }

    // MARK: Export-Karte

    /// Die Export-Datei bleibt immer in kg, cm und kcal; der Hinweis erscheint, sobald eine andere Einheit gewählt ist.
    static func exportNoteShown(mass: Units.Mass = Units.mass, length: Units.Length = Units.length,
                                energy: Units.Energy = Units.energy) -> Bool {
        mass != .kg || length != .cm || energy != .kcal
    }
}

/// Die Karte im Profil (Gruppe „Ich“). Je Größe eine Reihe aus Flächen, jede mindestens 44 pt hoch; die gewählte ist
/// nicht nur farbig (kräftiger Rand und Schrift, VoiceOver sagt „ausgewählt“). Wächst mit der Schrift.
struct Z2UnitsCardView: View {
    @AppStorage(Units.massKey) private var mass = Units.Mass.kg.rawValue
    @AppStorage(Units.lengthKey) private var length = Units.Length.cm.rawValue
    @AppStorage(Units.energyKey) private var energy = Units.Energy.kcal.rawValue
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            HStack(spacing: style.spacing.m) {
                Image(systemName: "ruler")
                    .font(.body.weight(.regular))
                    .foregroundStyle(style.kcalAccent.color)
                    .z2IconSlot(28)
                Text(T("bodyx.units.title"))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(T("gp111.units.hint"))
                .font(.footnote)
                .foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            row(titleKey: "bodyx.units.mass", options: Z2Units.massOptions, key: Units.massKey, selection: $mass)
            row(titleKey: "bodyx.units.length", options: Z2Units.lengthOptions, key: Units.lengthKey, selection: $length)
            row(titleKey: "bodyx.units.energy", options: Z2Units.energyOptions, key: Units.energyKey, selection: $energy)
            Text(Units.previewLine(mass: Units.Mass(rawValue: mass) ?? .kg,
                                   length: Units.Length(rawValue: length) ?? .cm,
                                   energy: Units.Energy(rawValue: energy) ?? .kcal))
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func row(titleKey: String, options: [Z2Units.Option], key: String, selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T(titleKey))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(style.primaryText.color)
            HStack(spacing: style.spacing.s) {
                ForEach(options) { option in
                    let chosen: Bool = selection.wrappedValue == option.id
                    Button {
                        if Z2Units.select(option.id, key: key) { selection.wrappedValue = option.id }
                    } label: {
                        Text(option.symbol)
                            .font(.body.weight(chosen ? .bold : .regular))
                            .foregroundStyle(style.primaryText.color)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(RoundedRectangle(cornerRadius: style.buttonRadius)
                                .fill(chosen ? style.kcalAccent.color.opacity(0.18) : Color.clear))
                            .overlay(RoundedRectangle(cornerRadius: style.buttonRadius)
                                .strokeBorder(chosen ? style.kcalAccent.color : style.cardBorder.color, lineWidth: chosen ? 2 : 1))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(option.spokenKey))
                    .accessibilityAddTraits(chosen ? .isSelected : [])
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T(titleKey))
        }
    }
}
