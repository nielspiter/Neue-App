import Foundation

// Was die Seiten zeigen, ohne Ansicht: reine Rechenlogik über dem Urteil, getestet.

extension Allergen {
    /// Kurzer Name für die großen Wörter („Nüsse“ statt „Schalenfrüchte (Nüsse)“).
    var short: String { self == .nuts ? T("allergen.nuts.short") : title }
}

extension Hit {
    /// Kurzer Name des Allergens oder der eigene Eintrag.
    var short: String { allergen?.short ?? title }
}

extension AllergyProfile {
    /// Alles, was gemieden wird, in kurzen Namen.
    var words: [String] { allergens.map(\.short) + custom }
}

/// Welche Seite zum Urteil gehört. Eine leere weiße Seite „Nichts davon gefunden“ gibt es nur bei vollständig gelesener Packung
/// und nur, wenn überhaupt etwas gesucht wurde.
enum ReportPage: Equatable {
    case notForYou, tracesOnly, unclear, nothingFound, noProfile

    init(_ verdict: Verdict, profile: AllergyProfile) {
        if profile.isEmpty {
            self = .noProfile
            return
        }
        switch verdict.level {
        case .contains:
            self = .notForYou
        case .traces where verdict.tracesMatter:
            self = .notForYou
        case .traces:
            // Bei halb gelesener Liste kann mehr drin sein als die Spuren.
            self = verdict.readable == .full ? .tracesOnly : .unclear
        case .unclear:
            self = .unclear
        case .nothingFound:
            self = .nothingFound
        }
    }
}

/// Ein Treffer, wie er groß auf der Seite steht.
struct FoundWord: Identifiable, Equatable {
    let id: String
    /// Das Wort von der Packung („Haselnüsse“), bei Sammelzutaten und Spuren der Name des Allergens.
    let word: String
    /// Allergen, wenn das Wort auf der Packung ein anderes ist („Haselnüsse“ gehört zu „Nüsse“).
    let belongsTo: String?
    /// Neu oder stärker als bei der letzten Prüfung.
    let change: String?

    static func list(_ hits: [Hit], in analysis: AllergenAnalysis, changes: [RecipeChange] = [], since: String = "") -> [FoundWord] {
        hits.map { hit in
            let note = changes.first { $0.key == hit.key && $0.isWorse }.map { change in
                change.before.map { T("report.before", $0.title) } ?? T("report.new", since)
            }
            guard hit.status == .contains, let allergen = hit.allergen, let word = printedWord(for: allergen, in: analysis) else {
                return FoundWord(id: hit.key, word: hit.short, belongsTo: nil, change: note)
            }
            let same = Matching.key(word) == Matching.key(hit.short)
            return FoundWord(id: hit.key, word: word, belongsTo: same ? nil : hit.short, change: note)
        }
    }

    /// Das Wort, wie es auf der Packung steht, ohne Mengenangabe. `nil` bei Sammelzutaten und langen Angaben.
    static func printedWord(for allergen: Allergen, in analysis: AllergenAnalysis) -> String? {
        guard let match = Detector.match(allergen, in: analysis), match.status == .contains,
              let ingredient = analysis.ingredients.first(where: { $0.text == match.source }) else { return nil }
        let word = withoutAmount(ingredient.shownTranslation ?? ingredient.text)
        guard !word.isEmpty, word.count <= 24, !word.contains(where: { "(,:;[".contains($0) }) else { return nil }
        return word
    }

    /// „Haselnüsse (8 %)“ wird „Haselnüsse“.
    static func withoutAmount(_ text: String) -> String {
        text.replacingOccurrences(of: "\\s*[(\\[]?\\s*\\d+([.,]\\d+)?\\s*%\\s*[)\\]]?", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s{2,}", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Eine Zutat der gelesenen Liste mit dem, was der Abgleich dazu sagt.
struct IngredientNote: Identifiable {
    let id: Int
    let ingredient: Ingredient
    /// Sichere eigene Treffer, je mit Grund.
    let own: [String]
    /// Kann eines der eigenen Allergene enthalten, die Herkunft steht nicht da.
    let possible: [String]
    /// Allergene, die nicht im eigenen Profil stehen.
    let others: [String]

    static func list(_ analysis: AllergenAnalysis, profile: AllergyProfile) -> [IngredientNote] {
        analysis.ingredients.enumerated().map { index, ingredient in
            let text = Detector.texts(of: ingredient)
            var own: [String] = []
            var possible: [String] = []
            var others: [String] = []
            for allergen in Allergen.allCases {
                guard let found = Detector.find(allergen, in: text) else { continue }
                if !profile.contains(allergen) {
                    if found.sure { others.append(allergen.short) }
                } else if found.sure {
                    own.append(T("list.belongs", allergen.short))
                } else {
                    possible.append(T("list.maybe", allergen.short))
                }
            }
            for entry in profile.custom where Detector.findCustom(entry, in: text) {
                own.append(T("list.entry", entry))
            }
            return IngredientNote(id: index, ingredient: ingredient, own: own, possible: possible, others: others)
        }
    }
}

// MARK: - Produkte in Gruppen

/// Ein Produkt mit seinem heutigen Urteil.
struct ShelfItem: Identifiable {
    let check: Check
    let analysis: AllergenAnalysis
    let verdict: Verdict
    let page: ReportPage
    /// Älter als drei Monate: nachprüfen.
    let isDue: Bool

    var id: ObjectIdentifier { ObjectIdentifier(check) }

    init?(_ check: Check, profile: AllergyProfile, now: Date = .now) {
        guard let analysis = check.analysis else { return nil }
        self.check = check
        self.analysis = analysis
        verdict = AllergenCheck.verdict(for: analysis, profile: profile)
        page = ReportPage(verdict, profile: profile)
        isDue = check.kind == .label && !Matching.key(check.productName).isEmpty
            && ShelfInsights.daysSince(check.date, now: now) >= ShelfInsights.recheckDays
    }

    /// Namen der enthaltenen Treffer, wie auf der Packung.
    var containedWords: [String] { FoundWord.list(verdict.contains, in: analysis).map(\.word) }

    /// Kurzfassung unter dem Namen.
    var summary: String {
        switch page {
        case .noProfile:
            return T("profile.person.none")
        case .nothingFound:
            return T("shelf.none.short")
        case .notForYou, .tracesOnly:
            if verdict.contains.isEmpty { return T("shelf.traces", verdict.traces.map(\.short).joined(separator: ", ")) }
            let words = containedWords.joined(separator: ", ")
            return verdict.traces.isEmpty ? words : T("shelf.plusTraces", words)
        case .unclear:
            let names = (verdict.traces + verdict.possible).map(\.short).joined(separator: ", ")
            let isLabel = verdict.kind == .label
            if names.isEmpty { return isLabel ? T("shelf.partial") : T("shelf.ask") }
            return isLabel ? T("shelf.maybe", names) : T("shelf.maybeAsk", names)
        }
    }

    /// „Heute“, „Vor 4 Monaten“ oder „13. Dezember“.
    func age(now: Date = .now, calendar: Calendar = .current) -> String {
        if calendar.isDate(check.date, inSameDayAs: now) { return T("date.today") }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(check.date, inSameDayAs: yesterday) {
            return T("date.yesterday")
        }
        let months = calendar.dateComponents([.month], from: check.date, to: now).month ?? 0
        if isDue && months > 1 { return T("date.months", months) }
        return check.date.dayMonth
    }
}

extension Date {
    /// „27. August“, in anderen Jahren mit Jahr.
    var dayMonth: String {
        let sameYear = Calendar.current.isDate(self, equalTo: .now, toGranularity: .year)
        let style = Date.FormatStyle.dateTime.day().month(.wide)
        return formatted(sameYear ? style : style.year())
    }
}

enum ShelfGroup: String, CaseIterable, Identifiable {
    case contains, traces, unclear, nothing, unrated
    var id: String { rawValue }

    var title: String {
        switch self {
        case .contains: return T("report.contains")
        case .traces: return T("verdict.traces")
        case .unclear: return T("shelf.unclear")
        case .nothing: return T("result.none")
        case .unrated: return T("shelf.unrated")
        }
    }

    static func of(_ item: ShelfItem) -> ShelfGroup {
        switch item.page {
        case .noProfile: return .unrated
        case .nothingFound: return .nothing
        case .unclear: return .unclear
        case .tracesOnly: return .traces
        case .notForYou: return item.verdict.contains.isEmpty ? .traces : .contains
        }
    }
}

struct ShelfSection: Identifiable {
    let group: ShelfGroup
    let items: [ShelfItem]
    var id: String { group.id }

    /// Vier Gruppen, neueste zuerst. Dasselbe Produkt erscheint einmal, mit seiner neuesten Prüfung.
    static func build(_ checks: [Check], profile: AllergyProfile, personID: String, search: String = "", savedOnly: Bool = false,
                      now: Date = .now) -> [ShelfSection] {
        let key = Matching.key(search)
        var seen = Set<String>()
        var groups: [ShelfGroup: [ShelfItem]] = [:]
        for check in checks.sorted(by: { $0.date > $1.date }) {
            if check.kind == .label, !Matching.key(check.productName).isEmpty, !seen.insert(check.productKey).inserted { continue }
            if savedOnly && !check.isFavorite(for: personID) { continue }
            if !key.isEmpty && !Matching.key(check.brand + " " + check.displayName).contains(key) { continue }
            guard let item = ShelfItem(check, profile: profile, now: now) else { continue }
            groups[ShelfGroup.of(item), default: []].append(item)
        }
        return ShelfGroup.allCases.compactMap { group in groups[group].map { ShelfSection(group: group, items: $0) } }
    }
}

extension ShelfInsights {
    /// „Sesam-Cracker erneut prüfen“: fällige Produkte beim Namen, ab drei der älteste und die Zahl der übrigen.
    static func recheckTitle(_ names: [String]) -> String {
        guard let first = names.first else { return "" }
        if names.count == 1 { return T("home.recheck.one", first) }
        if names.count == 2 { return T("home.recheck.two", first, names[1]) }
        return T("home.recheck.more", first, names.count - 1)
    }

    /// Frühere Prüfungen desselben Produkts, neueste zuerst.
    static func earlier(than check: Check, in checks: [Check]) -> [Check] {
        guard check.kind == .label, !Matching.key(check.productName).isEmpty else { return [] }
        let key = check.productKey
        return checks.filter { $0 !== check && $0.kind == .label && $0.productKey == key && $0.date < check.date }
            .sorted { $0.date > $1.date }
    }
}
