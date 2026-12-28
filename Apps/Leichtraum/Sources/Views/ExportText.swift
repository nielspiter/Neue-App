import Foundation

/// Text zum Teilen: die vier Stapel eines Raums oder alles, was schon weg ist.
enum ExportText {
    static func boxes(for space: Space) -> String {
        var lines = ["Leichtraum · \(space.name)", ""]
        for decision in Decision.allCases {
            let items = space.items.filter { $0.decision == decision }
            guard !items.isEmpty else { continue }
            lines.append("\(decision.title) (\(items.count))")
            for item in items {
                lines.append("\(item.isDone ? "☑" : "☐") \(item.name)")
                // Wer die Liste mitnimmt, liest gleich, wohin mit Batterien oder Medikamenten.
                if decision == .trash, !item.isDone, let care = item.care { lines.append("   \(care.note)") }
            }
            lines.append("")
        }
        let open = space.items.filter { $0.decision == nil }
        if !open.isEmpty {
            lines.append(T("export.open", open.count))
            for item in open { lines.append("☐ \(item.name)") }
        }
        return lines.joined(separator: "\n")
    }

    static func gone(in spaces: [Space]) -> String {
        var lines = ["Leichtraum · \(T("gone.title"))"]
        for space in spaces {
            let items = space.items.filter(\.isGone)
            guard !items.isEmpty else { continue }
            lines += ["", space.name]
            for item in items { lines.append("\(item.name): \(item.decision?.gone ?? "")") }
        }
        return lines.joined(separator: "\n")
    }
}
