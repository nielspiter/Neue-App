import SwiftUI
import PhotoCore

/// Text zum Teilen: die vier Kisten eines Raums.
enum ExportText {
    @MainActor
    static func boxes(for space: Space) -> String {
        var lines = ["Leichtraum · \(space.name)", ""]
        for decision in Decision.allCases {
            let items = space.items.filter { $0.decision == decision }
            guard !items.isEmpty else { continue }
            lines.append("\(decision.title) (\(items.count))")
            for item in items { lines.append("\(item.isDone ? "☑" : "☐") \(item.name)") }
            lines.append("")
        }
        let open = space.items.filter { $0.decision == nil }
        if !open.isEmpty {
            lines.append(T("export.open", open.count))
            for item in open { lines.append("☐ \(item.name)") }
        }
        return lines.joined(separator: "\n")
    }
}
