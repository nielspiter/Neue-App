import Foundation

/// Rand der Karte rund um das Bild, als Anteil an Breite (links, rechts) und Höhe (oben, unten). Der Nutzer legt die Linien
/// selbst an; die App rechnet daraus nur das Verhältnis. Keine Schätzung der KI.
struct CenteringGuides: Codable, Equatable {
    var left: Double
    var right: Double
    var top: Double
    var bottom: Double

    enum Side: String, CaseIterable, Identifiable {
        case left, right, top, bottom
        var id: String { rawValue }
        var isVertical: Bool { self == .left || self == .right }
    }

    static let start = CenteringGuides(left: 0.07, right: 0.07, top: 0.05, bottom: 0.05)
    /// So weit lassen sich die Linien schieben.
    static let limits: ClosedRange<Double> = 0.005...0.3

    subscript(side: Side) -> Double {
        get {
            switch side {
            case .left: return left
            case .right: return right
            case .top: return top
            case .bottom: return bottom
            }
        }
        set {
            let value = min(max(newValue, Self.limits.lowerBound), Self.limits.upperBound)
            switch side {
            case .left: left = value
            case .right: right = value
            case .top: top = value
            case .bottom: bottom = value
            }
        }
    }

    /// Anteil der ersten Seite in Prozent: 50 heißt genau mittig.
    static func share(_ first: Double, _ second: Double) -> Int {
        let sum = first + second
        guard first >= 0, second >= 0, sum > 0 else { return 50 }
        return Int((first / sum * 100).rounded())
    }

    var horizontal: Int { Self.share(left, right) }
    var vertical: Int { Self.share(top, bottom) }

    static func text(_ share: Int) -> String { "\(share)\u{00A0}:\u{00A0}\(100 - share)" }

    /// Das ungünstigere der beiden Verhältnisse; bei Gleichstand links zu rechts.
    var worst: Int { abs(vertical - 50) > abs(horizontal - 50) ? vertical : horizontal }

    /// Lage der Marke auf dem Lineal: −1 bis 1, die Enden stehen für 80 : 20.
    static func offset(_ share: Int) -> Double { min(max(Double(share - 50) / 30, -1), 1) }
}

/// Die vier Dinge, nach denen man den Zustand einer Karte beurteilt.
enum InspectionPart: String, CaseIterable, Identifiable {
    case centering, corners, edges, surface
    var id: String { rawValue }
    var title: String { T("cond.\(rawValue)") }

    func score(_ condition: CardCondition) -> Int {
        condition.parts.first { $0.key == rawValue }?.value ?? 0
    }
}
