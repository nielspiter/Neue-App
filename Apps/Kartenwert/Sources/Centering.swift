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

    /// Zahl an einer Seite der Karte: links 56, rechts 44.
    func value(_ side: Side) -> Int {
        switch side {
        case .left: return horizontal
        case .right: return 100 - horizontal
        case .top: return vertical
        case .bottom: return 100 - vertical
        }
    }

    /// Welcher Rand breiter ist, einmal quer und einmal hoch, als Textschlüssel.
    var widerKeys: [String] {
        [horizontal == 50 ? "center.wide.sides" : horizontal > 50 ? "center.wide.left" : "center.wide.right",
         vertical == 50 ? "center.wide.ends" : vertical > 50 ? "center.wide.top" : "center.wide.bottom"]
    }

    static func text(_ share: Int) -> String { "\(share):\(100 - share)" }

    /// Das ungünstigere der beiden Verhältnisse; bei Gleichstand links zu rechts.
    var worst: Int { abs(vertical - 50) > abs(horizontal - 50) ? vertical : horizontal }
}

/// Die vier Dinge, nach denen man den Zustand einer Karte beurteilt.
enum InspectionPart: String, CaseIterable, Identifiable {
    case centering, corners, edges, surface
    var id: String { rawValue }
    var title: String { T("cond.\(rawValue)") }

    func score(_ condition: CardCondition) -> Int {
        condition.parts.first { $0.key == rawValue }?.value ?? 0
    }

    /// Alle vier Noten in einem Satz, die besten zuerst: „Kanten und Oberfläche 9 von 10, Zentrierung und Ecken 8“.
    static func sentence(_ condition: CardCondition) -> String {
        let format = ListFormatter()
        format.locale = AppLang.locale
        // Nur im Deutschen bleiben die Namen mitten im Satz groß.
        let isGerman = AppLang.current() == "de"
        let marks = Set(allCases.map { $0.score(condition) }).sorted(by: >)
        let groups = marks.enumerated().map { index, mark -> String in
            let names = allCases.filter { $0.score(condition) == mark }.map { isGerman ? $0.title : $0.title.lowercased() }
            let list = format.string(from: names) ?? names.joined(separator: ", ")
            // Zahlen brechen nicht von dem ab, wozu sie gehören.
            return index == 0 ? list + " " + T("cond.score", mark).replacingOccurrences(of: " ", with: "\u{00A0}") : list + "\u{00A0}\(mark)"
        }
        let text = groups.joined(separator: ", ")
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// Zu welchem Prüfpunkt die gefundenen Spuren stehen: dem mit der niedrigsten Note, die Zentrierung zählt nicht mit.
    static func weakest(_ condition: CardCondition) -> InspectionPart {
        let visible: [InspectionPart] = [.corners, .edges, .surface]
        return visible.min { $0.score(condition) < $1.score(condition) } ?? .corners
    }
}
