import Foundation

/// Vorschläge für die leere Suche.
enum SearchSuggestions {
    struct Person: Equatable {
        var name: String
        /// In so vielen Gesprächen kommt der Name vor.
        var count: Int
    }

    static func people(in conversations: [[Segment]], me: String) -> [Person] {
        var counts: [String: Int] = [:]
        for segments in conversations {
            for name in Set(segments.compactMap(\.speaker)) where !name.isEmpty && name != me { counts[name, default: 0] += 1 }
        }
        return counts.map { Person(name: $0.key, count: $0.value) }.sorted { ($1.count, $0.name) < ($0.count, $1.name) }
    }
}
