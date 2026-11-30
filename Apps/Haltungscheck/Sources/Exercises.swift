import Foundation

/// Gelenkwinkel, die die App misst oder von der KI schätzen lässt (Bezeichnungen wie im Proxy-Schema).
enum Joint: String, CaseIterable, Codable {
    case knee
    case hip
    case elbow
    case shoulder
    case trunkLean = "trunk_lean"
    case bodyLine = "body_line"

    var title: String {
        switch self {
        case .knee: return T("joint.knee")
        case .hip: return T("joint.hip")
        case .elbow: return T("joint.elbow")
        case .shoulder: return T("joint.shoulder")
        case .trunkLean: return T("joint.trunk")
        case .bodyLine: return T("joint.line")
        }
    }

    /// Kurze Erklärung, was der Winkel bedeutet.
    var explanation: String {
        switch self {
        case .knee: return T("joint.knee.d")
        case .hip: return T("joint.hip.d")
        case .elbow: return T("joint.elbow.d")
        case .shoulder: return T("joint.shoulder.d")
        case .trunkLean: return T("joint.trunk.d")
        case .bodyLine: return T("joint.line.d")
        }
    }
}

/// Bewertung eines Winkels gegenüber dem Zielbereich.
enum AngleStatus: Int, Comparable {
    case ok = 0, watch = 1, fix = 2

    static func < (lhs: AngleStatus, rhs: AngleStatus) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .ok: return T("status.ok")
        case .watch: return T("status.watch")
        case .fix: return T("status.fix")
        }
    }

    var symbol: String {
        switch self {
        // Neutrale Marke statt grünem Haken: im Ziel heißt nur „in diesem Foto im Bereich“, nicht „richtig gemacht“.
        case .ok: return "smallcircle.filled.circle"
        case .watch: return "exclamationmark.circle.fill"
        case .fix: return "xmark.octagon.fill"
        }
    }
}

/// Ein Zielbereich für einen Gelenkwinkel in der fotografierten Position (Blick von der Seite).
struct AngleCheck: Equatable {
    let joint: Joint
    let target: ClosedRange<Double>
    /// Bis so viele Grad außerhalb gilt "Achtung", darüber "Korrigieren".
    var tolerance: Double = 12

    func status(for degrees: Double) -> AngleStatus {
        if target.contains(degrees) { return .ok }
        let distance = degrees < target.lowerBound ? target.lowerBound - degrees : degrees - target.upperBound
        return distance <= tolerance ? .watch : .fix
    }
}

/// Die Übungen, die Haltungscheck kennt. Jede hat eine feste Foto-Position und Zielwinkel.
enum Exercise: String, CaseIterable, Codable, Identifiable {
    case squat
    case deadlift
    case pushup
    case plank
    case lunge
    case overheadPress = "overhead_press"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .squat: return T("ex.squat")
        case .deadlift: return T("ex.deadlift")
        case .pushup: return T("ex.pushup")
        case .plank: return T("ex.plank")
        case .lunge: return T("ex.lunge")
        case .overheadPress: return T("ex.press")
        }
    }

    var symbol: String {
        switch self {
        case .squat: return "figure.strengthtraining.functional"
        case .deadlift: return "figure.strengthtraining.traditional"
        case .pushup: return "figure.cross.training"
        case .plank: return "figure.core.training"
        case .lunge: return "figure.step.training"
        case .overheadPress: return "figure.arms.open"
        }
    }

    /// Welche Position fotografiert werden soll (für den Nutzer).
    var checkpoint: String {
        switch self {
        case .squat: return T("ex.squat.cp")
        case .deadlift: return T("ex.deadlift.cp")
        case .pushup: return T("ex.pushup.cp")
        case .plank: return T("ex.plank.cp")
        case .lunge: return T("ex.lunge.cp")
        case .overheadPress: return T("ex.press.cp")
        }
    }

    /// Dieselbe Position in einfachem Englisch für die KI.
    var checkpointPrompt: String {
        switch self {
        case .squat: return "lowest point of the squat"
        case .deadlift: return "start position with the bar or weight just before lifting off the floor"
        case .pushup: return "lowest point of the push-up"
        case .plank: return "forearm plank hold"
        case .lunge: return "lowest point of the lunge"
        case .overheadPress: return "top position with arms locked out overhead"
        }
    }

    /// Typische Zielwinkel in dieser Position. Grobe Orientierung, je nach Körperbau verschieden.
    var checks: [AngleCheck] {
        switch self {
        case .squat:
            return [AngleCheck(joint: .knee, target: 50...100), AngleCheck(joint: .hip, target: 45...100),
                    AngleCheck(joint: .trunkLean, target: 15...50)]
        case .deadlift:
            return [AngleCheck(joint: .knee, target: 100...145), AngleCheck(joint: .hip, target: 60...110),
                    AngleCheck(joint: .trunkLean, target: 35...70)]
        case .pushup:
            return [AngleCheck(joint: .elbow, target: 70...105), AngleCheck(joint: .bodyLine, target: 165...190, tolerance: 10)]
        case .plank:
            return [AngleCheck(joint: .bodyLine, target: 165...190, tolerance: 10), AngleCheck(joint: .shoulder, target: 75...105)]
        case .lunge:
            return [AngleCheck(joint: .knee, target: 75...105), AngleCheck(joint: .trunkLean, target: 0...20)]
        case .overheadPress:
            return [AngleCheck(joint: .elbow, target: 160...190), AngleCheck(joint: .shoulder, target: 155...190),
                    AngleCheck(joint: .trunkLean, target: 0...15)]
        }
    }

    func check(for joint: Joint) -> AngleCheck? {
        checks.first { $0.joint == joint }
    }

    static func title(for raw: String) -> String {
        Exercise(rawValue: raw)?.title ?? T("ex.other")
    }

    static func symbol(for raw: String) -> String {
        Exercise(rawValue: raw)?.symbol ?? "figure.mixed.cardio"
    }
}
