import Foundation

/// Was die Ordnerseiten von einer Karte wissen müssen.
struct BinderEntry: Equatable {
    var id: UUID
    var game: String
    var set: String
    /// Wie gedruckt, z. B. „112/180“.
    var number: String
    /// Kürzel des Sets („SV03“) und Sprache der Karte („DE“), soweit bekannt. Damit stecken „Karmesin & Purpur“ und
    /// „Scarlet & Violet“ im selben Ordner.
    var code = ""
    var language = ""
}

/// Ein Set mit allen eigenen Karten.
struct BinderSet: Equatable {
    var key: String
    var game: String
    var title: String
    var entries: [BinderEntry]
}

/// Eine Tasche auf der Ordnerseite.
enum BinderPocket: Equatable {
    case card(UUID)
    /// Diese Nummer des Sets fehlt noch.
    case missing(String)
    case free
}

/// Eine Ordnerseite mit neun Taschen.
struct BinderSheet: Identifiable, Equatable {
    var id: String
    /// Kennung des Sets, auf allen seinen Seiten gleich.
    var key: String
    var game: String
    var set: String
    var pockets: [BinderPocket]
    /// Verschiedene Nummern des Sets, die da sind, und die gedruckte Set-Größe (`nil` = nicht bekannt).
    var owned: Int
    var total: Int?
    /// Verschiedene Sonderkarten mit einer Nummer über der Set-Größe („201/197“). Sie zählen nicht zu den fehlenden oder vorhandenen Nummern.
    var extra = 0
    /// Alle Karten des Sets, auch doppelte.
    var cards = 0
    /// Seite im Set, ab 1 gezählt; `nil`, wenn die Karten keine Nummer haben. Sonderkarten folgen auf eigenen Seiten hinter dem Set.
    var page: Int?

    /// „Seite 13 von 20“: 180 Nummern brauchen 20 Seiten zu neun Taschen. Ohne gedruckte Set-Größe unbekannt.
    var pageInSet: (page: Int, count: Int)? {
        guard let page, let total, total > 0 else { return nil }
        let count = BinderPages.pages(total) + BinderPages.pages(extra)
        return page <= count ? (page, count) : nil
    }
}

/// Sammelseiten wie im echten Ordner: Jedes Set steckt nach Nummern, fehlende Nummern bleiben als leere Tasche mit Nummer
/// sichtbar. Gezeigt werden nur Seiten, auf denen mindestens eine Karte steckt.
enum BinderPages {
    static let perPage = 9

    struct Printed: Equatable {
        var value: Int
        var total: Int?
        /// Stellen wie gedruckt, damit „025“ auch „026“ neben sich hat.
        var width: Int
    }

    /// „112/180“ → 112 von 180. Nummern mit Buchstaben („LOB-EN005“, „TG12/TG30“) haben keine feste Lücke daneben.
    static func printed(_ number: String) -> Printed? {
        let text = number.trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: "#")))
        let parts = text.split(separator: "/", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count <= 2, let first = parts.first, !first.isEmpty, first.count <= 4,
              first.allSatisfy(\.isNumber), let value = Int(first), value > 0 else { return nil }
        guard parts.count == 2 else { return Printed(value: value, total: nil, width: first.count) }
        guard let total = Int(parts[1]), total > 0, total <= 2_000 else { return nil }
        return Printed(value: value, total: total, width: first.count)
    }

    /// So viele Seiten brauchen `count` Karten.
    static func pages(_ count: Int) -> Int { (count + perPage - 1) / perPage }

    static func sheets(_ entries: [BinderEntry]) -> [BinderSheet] {
        sets(entries).flatMap { sheets($0) }
    }

    // MARK: Welche Karten zusammengehören

    /// Kürzel vergleichbar machen: „sv03“ und „SV3“ sind dasselbe, „LOB-DE“ und „LOB-EN“ auch.
    static func code(_ raw: String) -> String {
        var text = raw.uppercased().trimmingCharacters(in: .whitespaces)
        text = text.replacingOccurrences(of: "-(EN|DE|FR|IT|ES|SP|PT|NL|PL|JP|KR|G|F|I|S|E)[0-9]*$", with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: "[^A-Z0-9.]", with: "", options: .regularExpression)
        return text.replacingOccurrences(of: "(?<![0-9.])0+(?=[0-9])", with: "", options: .regularExpression)
    }

    /// Set-Name zum Vergleichen: „Karmesin & Purpur“ und „Karmesin und Purpur“ sind dasselbe, in jeder der acht Sprachen.
    static func plainSet(_ name: String) -> String {
        let words = name.lowercased().replacingOccurrences(of: "&", with: " & ").split(whereSeparator: \.isWhitespace).map(String.init)
        let ands: Set<String> = ["und", "and", "et", "y", "e", "en", "i"]
        // Nur zwischen zwei Wörtern, nie als einzelner Buchstabe am Anfang oder Ende.
        return words.enumerated().map { index, word in
            index > 0 && index < words.count - 1 && ands.contains(word) ? "&" : word
        }.joined(separator: " ")
    }

    /// Je Set ein Ordner, das größte zuerst. Karten mit demselben Set-Namen gehören zusammen. Heißt das Set in einer anderen Sprache
    /// anders, entscheidet das Kürzel. Steht auf den Karten eine andere Set-Größe, bleiben sie getrennt.
    static func sets(_ entries: [BinderEntry]) -> [BinderSet] {
        let groups = Dictionary(grouping: entries) { entry in
            entry.game + "|" + plainSet(entry.set)
        }
        var found: [Cluster] = []
        for (key, members) in groups.sorted(by: { $0.key < $1.key }) {
            let group = Cluster(key: key, entries: members)
            if let index = found.firstIndex(where: { $0.isSameSet(as: group) }) {
                found[index].add(group)
            } else {
                found.append(group)
            }
        }
        let ordered = found.sorted { ($1.entries.count, $0.key) < ($0.entries.count, $1.key) }
        return ordered.map { BinderSet(key: $0.key, game: $0.game, title: title($0.entries), entries: $0.entries) }
    }

    private struct Cluster {
        var key: String
        var entries: [BinderEntry]
        var game: String
        var hasName: Bool
        var code: String
        var total: Int?
        var languages: Set<String>

        init(key: String, entries: [BinderEntry]) {
            self.key = key
            self.entries = entries
            game = entries.first?.game ?? ""
            hasName = entries.contains { !$0.set.trimmingCharacters(in: .whitespaces).isEmpty }
            code = BinderPages.most(entries.map { BinderPages.code($0.code) }.filter { !$0.isEmpty }) ?? ""
            total = BinderPages.total(entries)
            languages = Set(entries.map(\.language).filter { !$0.isEmpty })
        }

        func isSameSet(as other: Cluster) -> Bool {
            guard hasName, other.hasName, game == other.game, !code.isEmpty, code == other.code else { return false }
            if let total, let size = other.total, total != size { return false }
            return !languages.isEmpty && !other.languages.isEmpty && languages != other.languages
        }

        mutating func add(_ other: Cluster) {
            entries += other.entries
            languages.formUnion(other.languages)
            total = total ?? other.total
        }
    }

    /// Häufigster Wert, bei Gleichstand der kleinere.
    private static func most<Value: Hashable & Comparable>(_ values: [Value]) -> Value? {
        let counts = Dictionary(grouping: values, by: { $0 }).mapValues(\.count)
        return counts.max { ($0.value, $1.key) < ($1.value, $0.key) }?.key
    }

    /// Bei Gleichstand die größere: Eine falsch gelesene „20/19“ macht aus 197 Karten sonst 19.
    private static func total(_ entries: [BinderEntry]) -> Int? { most(entries.compactMap { printed($0.number)?.total }.map { -$0 }).map { -$0 } }

    private static func title(_ entries: [BinderEntry]) -> String { most(entries.map { $0.set.trimmingCharacters(in: .whitespaces) }) ?? "" }

    // MARK: Seiten

    private static func sheets(_ set: BinderSet) -> [BinderSheet] {
        // Ohne Set sagt eine Nummer nichts über ihre Nachbarn.
        let hasName = !set.title.isEmpty
        let total = hasName ? Self.total(set.entries) : nil
        var byNumber: [Int: UUID] = [:], special: [Int: UUID] = [:]
        var rest: [UUID] = []
        var width = 1
        for entry in set.entries {
            guard hasName, let number = printed(entry.number) else {
                rest.append(entry.id)
                continue
            }
            let isSpecial = number.value > (total ?? Int.max)
            guard (isSpecial ? special : byNumber)[number.value] == nil else {
                rest.append(entry.id)
                continue
            }
            if isSpecial { special[number.value] = entry.id } else { byNumber[number.value] = entry.id }
            width = max(width, number.width)
        }
        func sheet(_ id: String, _ pockets: [BinderPocket], page: Int? = nil) -> BinderSheet {
            BinderSheet(id: "\(set.key)#\(id)", key: set.key, game: set.game, set: set.title, pockets: pockets, owned: byNumber.count, total: total,
                        extra: special.count, cards: set.entries.count, page: page)
        }
        // Bis hierher gibt es die Nummern sicher: Set-Größe oder höchste eigene Nummer.
        let known = total ?? byNumber.keys.max() ?? 0
        let pages = Set(byNumber.keys.map { ($0 - 1) / perPage }).sorted()
        var result = pages.map { page -> BinderSheet in
            let pockets = (1...perPage).map { slot -> BinderPocket in
                let number = page * perPage + slot
                if let id = byNumber[number] { return .card(id) }
                return number <= known ? .missing(pad(number, width)) : .free
            }
            return sheet("\(page)", pockets, page: page + 1)
        }
        // Sonderkarten nach Nummer, ohne Lücken: Welche es gibt, sagt die gedruckte Set-Größe nicht.
        let specials = special.sorted { $0.key < $1.key }.map(\.value)
        for (index, pockets) in filled(specials).enumerated() {
            result.append(sheet("s\(index)", pockets, page: Self.pages(total ?? 0) + index + 1))
        }
        for (index, pockets) in filled(rest).enumerated() { result.append(sheet("r\(index)", pockets)) }
        return result
    }

    /// Karten der Reihe nach auf Seiten zu neun Taschen, der Rest der letzten Seite bleibt frei.
    private static func filled(_ ids: [UUID]) -> [[BinderPocket]] {
        stride(from: 0, to: ids.count, by: perPage).map { start in
            let pockets = ids[start..<min(start + perPage, ids.count)].map { BinderPocket.card($0) }
            return pockets + Array(repeating: .free, count: perPage - pockets.count)
        }
    }

    private static func pad(_ number: Int, _ width: Int) -> String {
        let text = String(number)
        return String(repeating: "0", count: max(width - text.count, 0)) + text
    }
}
