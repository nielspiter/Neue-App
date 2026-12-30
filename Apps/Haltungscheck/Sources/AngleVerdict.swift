import Foundation

/// Das Urteil direkt unter dem Bild: eine Überschrift („Fast tief genug“) und ein Satz, was zu ändern ist.
/// Nur aus den gemessenen Winkeln, ohne Ursache und ohne Entwarnung; der Vorbehalt steht gleich darunter.
enum AngleVerdict {
    /// Kurzes Urteil ohne Punkt; bei der Kniebeuge die Tiefe, sonst der Winkel, der am weitesten danebenliegt.
    static func title(exercise: Exercise, results: [AngleResult]) -> String? {
        if let depth = depth(exercise, results) { return T("verdict.depth.\(depth.rawValue)") }
        return hint(results)
    }

    /// Trennt den Zusatz in Klammern am Ende („(geschätzt)“) vom Urteil, damit er leiser stehen kann. Der Wortlaut bleibt.
    static func estimateParts(_ title: String) -> (verdict: String, note: String?) {
        guard title.hasSuffix(")"), let open = title.range(of: " (", options: .backwards) else { return (title, nil) }
        return (String(title[..<open.lowerBound]), String(title[title.index(after: open.lowerBound)...]))
    }

    /// Was zu tun ist, mit den geschätzten Graden bis zum Zielbereich. `nil`, wenn kein Winkel danebenliegt.
    static func advice(exercise: Exercise, results: [AngleResult]) -> String? {
        guard let worst = mostImportant(results), (worst.status ?? .ok) != .ok else { return nil }
        let missing = AngleText.missing(worst)
        guard missing > 0 else { return nil }
        if isDepth(worst, exercise) { return T("verdict.deeper", missing) }
        let detail = T("verdict.missing", missing)
        // Ist die Tiefe die Überschrift, muss der Satz sagen, um welchen Körperteil es geht.
        guard depth(exercise, results) != nil, let hint = hint([worst]) else { return detail }
        return hint + ". " + detail
    }

    /// Alles in einer Zeile, für die Foto-Prüfung: „Tiefe passt. Oberkörper aufrechter halten“.
    static func text(exercise: Exercise, results: [AngleResult]) -> String? {
        guard !results.isEmpty else { return nil }
        var parts: [String] = []
        var skipped: Joint?
        if let depth = depth(exercise, results) {
            parts.append(T("verdict.depth.\(depth.rawValue)"))
            // Zu wenig Tiefe ist derselbe Befund wie der Kniewinkel; nicht doppelt sagen.
            if depth != .yes { skipped = .knee }
        }
        if let hint = hint(results.filter { $0.joint != skipped }) { parts.append(hint) }
        return parts.isEmpty ? nil : parts.joined(separator: ". ")
    }

    /// Beschriftung am gepunkteten Ziel im Bild: „Ziel: 10° tiefer“, sonst „Ziel: bis 45°“.
    static func goalLabel(exercise: Exercise, result: AngleResult) -> String? {
        guard let target = result.check?.target, (result.status ?? .ok) != .ok else { return nil }
        if isDepth(result, exercise) { return T("verdict.goal.deeper", AngleText.missing(result)) }
        return result.degrees > target.upperBound ? T("verdict.goal.upto", Int(min(target.upperBound, 180)))
            : T("verdict.goal.from", Int(target.lowerBound))
    }

    private static func isDepth(_ result: AngleResult, _ exercise: Exercise) -> Bool {
        guard exercise == .squat, result.joint == .knee, let target = result.check?.target else { return false }
        return result.degrees > target.upperBound
    }

    private static func depth(_ exercise: Exercise, _ results: [AngleResult]) -> TechniqueMath.Depth? {
        guard exercise == .squat else { return nil }
        return TechniqueMath.squatDepth(knee: results.first { $0.joint == .knee }?.degrees)
    }

    private static func hint(_ results: [AngleResult]) -> String? {
        guard let worst = mostImportant(results), let check = worst.check, let status = worst.status, status != .ok else { return nil }
        let side = worst.degrees > check.target.upperBound ? "high" : "low"
        return T("verdict.\(worst.joint.rawValue).\(side)")
    }

    /// Was offen auf der Skala steht und was nur eine Zeile nennt. Ohne Abweichung steht alles offen, damit keine Zeile Entwarnung gibt.
    static func split(_ results: [AngleResult]) -> (open: [AngleResult], fine: [AngleResult]) {
        let outside = results.filter { ($0.status ?? .ok) != .ok }
        guard !outside.isEmpty else { return (open: results, fine: []) }
        return (open: outside, fine: results.filter { $0.status == .ok })
    }

    /// Der eine Winkel, der im Bild beschriftet wird: der am weitesten außerhalb des Ziels, sonst der erste.
    static func mostImportant(_ results: [AngleResult]) -> AngleResult? {
        let outside = results.filter { ($0.status ?? .ok) != .ok }
        return outside.first { $0.status == .fix } ?? outside.first ?? results.first
    }
}
