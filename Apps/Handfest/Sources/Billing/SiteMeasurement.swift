import Foundation

/// Aufmaß: Wände oder Strecken mit Abzügen. Liefert nur die Menge einer Position (in Tausendsteln, auf zwei Stellen
/// gerundet wie auf der Rechnung); Preise und Summen rechnet weiter `LineItem`.
struct SiteMeasurement: Equatable, Sendable {
    enum Mode: String, CaseIterable, Sendable {
        case area, length
        var unit: BillingUnit { self == .area ? .squareMetre : .metre }
    }

    struct Part: Identifiable, Equatable, Sendable {
        var id = UUID()
        /// Eingaben wie getippt, z. B. „4,80“.
        var length = ""
        var height = ""
        var isDeduction = false
    }

    var mode: Mode = .area
    var parts: [Part] = [Part()]

    var walls: [Part] { parts.filter { !$0.isDeduction } }
    var deductions: [Part] { parts.filter(\.isDeduction) }

    /// Maße in Millimetern (Tausendstel Meter); `nil`, solange etwas fehlt oder keine Zahl ist.
    func size(of part: Part) -> (length: Int, height: Int)? {
        guard let length = Input.milli(part.length), length > 0 else { return nil }
        if mode == .length { return (length, 1000) }
        guard let height = Input.milli(part.height), height > 0 else { return nil }
        return (length, height)
    }

    private func isBlank(_ part: Part) -> Bool {
        let length = part.length.trimmingCharacters(in: .whitespaces)
        let height = part.height.trimmingCharacters(in: .whitespaces)
        return length.isEmpty && (mode == .length || height.isEmpty)
    }

    private var filled: [Part] { parts.filter { !isBlank($0) } }

    /// Menge in Tausendsteln; `nil` bei halben Eingaben, bei nichts oder wenn der Abzug größer ist als die Wand.
    var quantityMilli: Int? {
        var sum = 0
        for part in filled {
            guard let size = size(of: part) else { return nil }
            let area = size.length * size.height
            sum += part.isDeduction ? -area : area
        }
        // Tausendstel mal Tausendstel sind Millionstel; auf Hundertstel runden.
        let milli = Money.roundDiv(sum, 10_000) * 10
        return milli > 0 && milli <= Input.maxMilli ? milli : nil
    }

    /// Rechenweg für den Kunden: „4,80 × 2,50 m − 0,90 × 2,10 m“.
    var text: String {
        var result = ""
        for part in walls.filter({ !isBlank($0) }) + deductions.filter({ !isBlank($0) }) {
            guard let size = size(of: part) else { continue }
            var piece = Self.metres(size.length)
            if mode == .area { piece += "\u{00A0}×\u{00A0}" + Self.metres(size.height) }
            piece += "\u{00A0}m"
            if result.isEmpty { result = piece } else { result += (part.isDeduction ? " − " : " + ") + piece }
        }
        return result
    }

    /// 4800 → „4,80“, 4805 → „4,805“.
    static func metres(_ milli: Int) -> String {
        milli % 10 == 0 ? String(format: "%d,%02d", milli / 1000, milli % 1000 / 10) : Input.text(milli: milli)
    }
}
