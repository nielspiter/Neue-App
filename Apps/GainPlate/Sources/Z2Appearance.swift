import SwiftUI

/// GP-0063 (D233, Inventar Nr. 94): eigene Wahl des Erscheinungsbilds nur für diese App (System, Hell, Dunkel).
/// Nur in der neuen Oberfläche mit Stufe 2 sichtbar und wirksam; sonst und ohne gespeicherte Wahl gilt immer das System.
/// Lokal gespeichert (eigener Schlüssel). Bildschirmfoto-Läufe stellen hell/dunkel über das Simulator-Aussehen
/// (`simctl ui appearance`); ohne gespeicherte Wahl bleibt das unberührt.
enum Z2Appearance: String, CaseIterable, Identifiable, Equatable {
    case system, light, dark

    var id: String { rawValue }

    /// Eigener Schlüssel; als Startargument `-z2Appearance dark` auch für Bildschirmfotos setzbar.
    static let defaultsKey = "z2.appearance"

    /// Wirksam und sichtbar nur in der neuen Oberfläche mit Stufe 2 (nie den Stufe-2-Schlüssel roh lesen).
    static func isActive(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Gespeicherte Wahl; ohne oder bei unbekanntem Wert System.
    static func stored(defaults: UserDefaults = .standard) -> Z2Appearance {
        defaults.string(forKey: defaultsKey).flatMap(Z2Appearance.init(rawValue:)) ?? .system
    }

    static func save(_ choice: Z2Appearance, defaults: UserDefaults = .standard) {
        defaults.set(choice.rawValue, forKey: defaultsKey)
    }

    /// Wert für `.preferredColorScheme`: nil = System folgen.
    var scheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// Das Aussehen, das an der Wurzel gilt: ohne Stufe 2 immer nil (System).
    static func colorScheme(defaults: UserDefaults = .standard) -> ColorScheme? {
        isActive(defaults: defaults) ? stored(defaults: defaults).scheme : nil
    }

    var titleKey: String {
        switch self {
        case .system: return "ns.appearance.system"
        case .light: return "ns.appearance.light"
        case .dark: return "ns.appearance.dark"
        }
    }
}

/// Wendet die Wahl an der Wurzel der App an. Liest bei jeder Änderung der Einstellungen neu.
private struct Z2AppearanceRoot: ViewModifier {
    @AppStorage(Z2Appearance.defaultsKey) private var stored = ""
    @State private var tick = 0

    func body(content: Content) -> some View {
        _ = (stored, tick)
        return content
            .preferredColorScheme(Z2Appearance.colorScheme())
            .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in tick += 1 }
    }
}

extension View {
    /// GP-0063: eigene Hell/Dunkel-Wahl (Stufe 2); sonst unverändert System.
    func z2AppearanceRoot() -> some View { modifier(Z2AppearanceRoot()) }
}

/// Auswahl in Profil › Ich › Einstellungen: drei Zeilen (je mindestens 44 pt), wächst mit großer Schrift.
struct Z2AppearancePicker: View {
    @AppStorage(Z2Appearance.defaultsKey) private var stored = ""

    var body: some View {
        let current = Z2Appearance(rawValue: stored) ?? .system
        Section {
            ForEach(Z2Appearance.allCases) { choice in
                Button {
                    stored = choice.rawValue
                } label: {
                    HStack {
                        Text(T(choice.titleKey)).font(GPText.body.font)
                        Spacer(minLength: 8)
                        if choice == current {
                            Image(systemName: "checkmark").foregroundStyle(.tint)
                        }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(choice == current ? .isSelected : [])
            }
        } header: {
            Text(T("ns.appearance"))
        } footer: {
            Text(T("ns.appearance.d"))
        }
    }
}
