import SwiftUI

/// Lackfarbe des geprüften Wagens. Kommt aus der Auswertung oder aus dem Formular; ohne Angabe bleibt das Auto neutral silbern.
enum CarPaint: String, Codable, CaseIterable, Identifiable, Sendable {
    case white, silver, grey, black, blue, red, green, brown, beige, yellow, orange

    var id: String { rawValue }

    /// Farbton, mit dem die neutrale Autozeichnung eingefärbt wird.
    var hex: UInt32 {
        switch self {
        case .white: return 0xF7F8F8
        case .silver: return 0xC3C9CE
        case .grey: return 0x7B848B
        case .black: return 0x33393E
        case .blue: return 0x4A7293
        case .red: return 0xB4322B
        case .green: return 0x44705A
        case .brown: return 0x7C5C4A
        case .beige: return 0xD9CDB9
        case .yellow: return 0xE8BD3E
        case .orange: return 0xDC7434
        }
    }

    var color: Color { LupeHex(hex).color }

    var title: String { T("paint.\(rawValue)") }

    /// Antwort der Auswertung („blue“, „unknown“ …); alles Unbekannte ergibt `nil`.
    static func detected(_ raw: String) -> CarPaint? {
        CarPaint(rawValue: raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
    }
}
