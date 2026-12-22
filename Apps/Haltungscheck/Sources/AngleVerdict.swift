import Foundation

/// Ein Satz direkt unter dem Bild: Tiefe und der wichtigste Punkt, z. B. „Tiefe passt. Oberkörper aufrechter halten.“
/// Nur aus den gemessenen Winkeln, ohne Ursache und ohne Entwarnung; der Vorbehalt steht gleich darunter.
enum AngleVerdict {
    static func text(exercise: Exercise, results: [AngleResult]) -> String? {
        guard !results.isEmpty else { return nil }
        var parts: [String] = []
        var skipped: Joint?
        if exercise == .squat, let depth = TechniqueMath.squatDepth(knee: results.first { $0.joint == .knee }?.degrees) {
            parts.append(T("verdict.depth.\(depth.rawValue)"))
            // Zu wenig Tiefe ist derselbe Befund wie der Kniewinkel; nicht doppelt sagen.
            if depth != .yes { skipped = .knee }
        }
        if let hint = hint(results.filter { $0.joint != skipped }) { parts.append(hint) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    private static func hint(_ results: [AngleResult]) -> String? {
        guard let worst = mostImportant(results), let check = worst.check, let status = worst.status, status != .ok else { return nil }
        let side = worst.degrees > check.target.upperBound ? "high" : "low"
        return T("verdict.\(worst.joint.rawValue).\(side)")
    }

    /// Der eine Winkel, der im Bild beschriftet wird: der am weitesten außerhalb des Ziels, sonst der erste.
    static func mostImportant(_ results: [AngleResult]) -> AngleResult? {
        let outside = results.filter { ($0.status ?? .ok) != .ok }
        return outside.first { $0.status == .fix } ?? outside.first ?? results.first
    }
}
