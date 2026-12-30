import Foundation

/// Aufmaß: Wände oder Strecken mit Abzügen. Liefert nur die Menge einer Position (in Tausendsteln, auf zwei Stellen
/// gerundet wie auf der Rechnung); Preise und Summen rechnet weiter `LineItem`.
/// Die Position merkt sich ihr Aufmaß (`LineItem.measurement`), damit sie die Skizze zeigen kann.
struct SiteMeasurement: Codable, Hashable, Sendable {
    /// Wand = Länge × Höhe, Boden = Länge × Breite, Strecke = nur Länge.
    enum Mode: String, CaseIterable, Codable, Sendable {
        case wall, floor, length
        var unit: BillingUnit { self == .length ? .metre : .squareMetre }
        var isArea: Bool { self != .length }
    }

    struct Part: Identifiable, Codable, Hashable, Sendable {
        var id = UUID()
        /// Eingaben wie getippt, z. B. „4,80“.
        var length = ""
        var height = ""
        var isDeduction = false
    }

    var mode: Mode = .wall
    var parts: [Part] = [Part()]

    /// Beispiel in den Bildern der App: Wand 4,80 × 2,50 m mit einer Tür, 10,11 m².
    static let example = SiteMeasurement(parts: [
        Part(length: metres(4_800), height: metres(2_500)),
        Part(length: metres(900), height: metres(2_100), isDeduction: true)
    ])

    var walls: [Part] { parts.filter { !$0.isDeduction } }
    var deductions: [Part] { parts.filter(\.isDeduction) }

    /// Maße in Millimetern (Tausendstel Meter); `nil`, solange etwas fehlt oder keine Zahl ist.
    func size(of part: Part) -> (length: Int, height: Int)? {
        guard let length = Self.milli(part.length), length > 0 else { return nil }
        if mode == .length { return (length, 1000) }
        guard let height = Self.milli(part.height), height > 0 else { return nil }
        return (length, height)
    }

    /// Bei Maßen ist der Punkt immer das Komma: Eine Wand von „4.805“ ist knapp fünf Meter lang, nicht fünf Kilometer.
    private static func milli(_ text: String) -> Int? { Input.milli(text, decimalSeparator: ".") }

    /// Noch nichts eingetragen; solche Zeilen zählen nicht.
    func isBlank(_ part: Part) -> Bool {
        let length = part.length.trimmingCharacters(in: .whitespaces)
        let height = part.height.trimmingCharacters(in: .whitespaces)
        return length.isEmpty && (mode == .length || height.isEmpty)
    }

    /// Ergebnis einer Zeile in Tausendsteln, ein Abzug negativ; `nil`, solange ein Maß fehlt.
    func areaMilli(of part: Part) -> Int? {
        size(of: part).map { Money.roundDiv($0.length * $0.height * (part.isDeduction ? -1 : 1), 10_000) * 10 }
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
            if mode.isArea { piece += "\u{00A0}×\u{00A0}" + Self.metres(size.height) }
            piece += "\u{00A0}m"
            if result.isEmpty { result = piece } else { result += (part.isDeduction ? " − " : " + ") + piece }
        }
        return result
    }

    /// Maße in Metern für die Skizze; halbe Eingaben fehlen.
    func sizes(_ parts: [Part]) -> [CGSize] {
        parts.compactMap { part in
            size(of: part).map { CGSize(width: CGFloat($0.length) / 1000, height: CGFloat($0.height) / 1000) }
        }
    }

    /// 4800 → „4,80“, 4805 → „4,805“.
    static func metres(_ milli: Int) -> String {
        milli % 10 == 0 ? String(format: "%d,%02d", milli / 1000, milli % 1000 / 10) : Input.text(milli: milli)
    }
}
