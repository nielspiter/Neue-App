import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/allergy.ts)

enum FindingStatus: String, Codable, CaseIterable, Comparable {
    case possible, traces, contains

    /// Reihenfolge der Schwere: enthält > Spuren > möglich.
    var weight: Int {
        switch self {
        case .contains: return 3
        case .traces: return 2
        case .possible: return 1
        }
    }
    static func < (lhs: FindingStatus, rhs: FindingStatus) -> Bool { lhs.weight < rhs.weight }

    var title: String { T("status.\(rawValue)") }
}

enum CheckKind: String, Codable {
    case label, dish, menu, other
}

enum Readability: String, Codable {
    case full, partial, none
}

struct AllergenAnalysis: Codable, Equatable {
    var isFood: Bool
    var kind: CheckKind
    var product: ProductInfo
    var listReadable: Readability
    var labelLanguage: String
    var ingredients: [Ingredient]
    var findings: [Finding]
    var customFindings: [CustomFinding]
    var tracesStatement: String
    var dishes: [MenuDish]
    var note: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", kind, product, listReadable = "list_readable", labelLanguage = "label_language"
        case ingredients, findings, customFindings = "custom_findings", tracesStatement = "traces_statement"
        case dishes, note, tip
    }

    /// Brauchbar = Lebensmittel erkannt. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isFood && kind != .other }

    /// Aufgeräumt: je Allergen nur der stärkste Befund, leere Einträge entfernt, Listen begrenzt.
    var cleaned: AllergenAnalysis {
        var copy = self
        var best: [Allergen: Finding] = [:]
        for finding in findings {
            if let existing = best[finding.allergen], existing.status >= finding.status { continue }
            best[finding.allergen] = finding
        }
        copy.findings = Allergen.allCases.compactMap { best[$0] }
        var customBest: [String: CustomFinding] = [:]
        var order: [String] = []
        for finding in customFindings {
            let key = Matching.key(finding.name)
            guard !key.isEmpty else { continue }
            if let existing = customBest[key] {
                if existing.status >= finding.status { continue }
            } else {
                order.append(key)
            }
            customBest[key] = finding
        }
        copy.customFindings = order.compactMap { customBest[$0] }
        copy.ingredients = Array(ingredients.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }.prefix(60))
        copy.dishes = Array(dishes.filter { !$0.name.isEmpty }.prefix(12))
        copy.labelLanguage = labelLanguage.lowercased()
        return copy
    }

    func status(of allergen: Allergen) -> FindingStatus? {
        findings.first { $0.allergen == allergen }?.status
    }
}

struct ProductInfo: Codable, Equatable {
    var name: String
    var brand: String
}

struct Ingredient: Codable, Equatable, Hashable {
    var text: String
    var translation: String
    var allergens: [Allergen]

    /// Übersetzung nur zeigen, wenn sie sich vom Original unterscheidet.
    var shownTranslation: String? {
        let t = translation.trimmingCharacters(in: .whitespaces)
        return t.isEmpty || Matching.key(t) == Matching.key(text) ? nil : t
    }
}

struct Finding: Codable, Equatable, Hashable {
    var allergen: Allergen
    var status: FindingStatus
    var evidence: String
}

struct CustomFinding: Codable, Equatable, Hashable {
    var name: String
    var status: FindingStatus
    var evidence: String
}

struct MenuDish: Codable, Equatable, Hashable {
    var name: String
    var allergens: [Allergen]
    var custom: [String]
    var note: String
}

// MARK: - Bewertung für das eigene Profil (läuft auf dem Gerät, getestet)

/// Ein Treffer für das eigene Profil: Hauptallergen oder eigener Eintrag.
struct Hit: Identifiable, Equatable, Hashable {
    var id: String { key }
    let key: String
    let title: String
    let status: FindingStatus
    let evidence: String
    let allergen: Allergen?
}

/// Gesamturteil. Es gibt bewusst kein "sicher": Das beste Ergebnis ist "nichts gefunden".
enum VerdictLevel: Int, Comparable {
    case nothingFound = 0, unclear, traces, contains

    static func < (lhs: VerdictLevel, rhs: VerdictLevel) -> Bool { lhs.rawValue < rhs.rawValue }
}

struct Verdict: Equatable {
    let level: VerdictLevel
    /// Eigene Treffer, stärkster zuerst.
    let hits: [Hit]
    /// Spuren zählen bei schwerer Allergie als "meiden".
    let tracesMatter: Bool
    let readable: Readability
    let kind: CheckKind

    var contains: [Hit] { hits.filter { $0.status == .contains } }
    var traces: [Hit] { hits.filter { $0.status == .traces } }
    var possible: [Hit] { hits.filter { $0.status == .possible } }

    /// Soll man es meiden? (enthält, oder Spuren bei schwerer Allergie)
    var avoid: Bool { level == .contains || (level == .traces && tracesMatter) }
}

enum AllergenCheck {
    /// Eigene Treffer aus der Auswertung heraussuchen und das Urteil bilden.
    static func verdict(for analysis: AllergenAnalysis, profile: AllergyProfile) -> Verdict {
        var hits: [Hit] = analysis.findings
            .filter { profile.contains($0.allergen) }
            .map { Hit(key: $0.allergen.rawValue, title: $0.allergen.title, status: $0.status, evidence: $0.evidence, allergen: $0.allergen) }
        for finding in analysis.customFindings where profile.containsCustom(finding.name) {
            let name = profile.custom.first { Matching.key($0) == Matching.key(finding.name) } ?? finding.name
            hits.append(Hit(key: "custom:" + Matching.key(name), title: name, status: finding.status, evidence: finding.evidence, allergen: nil))
        }
        hits.sort { $0.status == $1.status ? $0.title < $1.title : $0.status > $1.status }

        let level: VerdictLevel
        switch hits.first?.status {
        case .contains: level = .contains
        case .traces: level = .traces
        case .possible: level = .unclear
        case nil:
            // Nichts gefunden ist nur dann "nichts gefunden", wenn die Zutatenliste vollständig lesbar war.
            level = (analysis.kind == .label && analysis.listReadable == .full) ? .nothingFound : .unclear
        }
        return Verdict(level: level, hits: hits, tracesMatter: profile.severity.tracesMatter,
                       readable: analysis.listReadable, kind: analysis.kind)
    }

    /// Weitere Allergene im Produkt, die nicht im eigenen Profil stehen (z. B. wenn man für andere einkauft).
    static func others(in analysis: AllergenAnalysis, profile: AllergyProfile) -> [Finding] {
        analysis.findings.filter { !profile.contains($0.allergen) }
    }

    /// Zutat enthält eines der eigenen Allergene (für die Markierung in der Zutatenliste).
    static func isPersonal(_ ingredient: Ingredient, profile: AllergyProfile) -> Bool {
        if ingredient.allergens.contains(where: profile.contains) { return true }
        let words = Matching.key(ingredient.text + " " + ingredient.translation)
        return profile.custom.contains { entry in
            let key = Matching.key(entry)
            return !key.isEmpty && (" " + words + " ").contains(" " + key + " ")
        }
    }

    /// Gericht auf der Speisekarte mit eigenen Allergenen?
    static func personalHits(_ dish: MenuDish, profile: AllergyProfile) -> [String] {
        dish.allergens.filter(profile.contains).map(\.title) + dish.custom.filter(profile.containsCustom)
    }
}

// MARK: - Gespeicherte Prüfung (nur auf dem iPhone)

@Model
final class Check {
    var date: Date = Date()
    var kindRaw: String = CheckKind.label.rawValue
    var productName: String = ""
    var brand: String = ""
    var labelLanguage: String = ""
    /// Auf der Merkliste "passt für mich".
    var isFavorite: Bool = false
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: AllergenAnalysis, photo: Data?) {
        self.kindRaw = analysis.kind.rawValue
        self.productName = analysis.product.name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.brand = analysis.product.brand.trimmingCharacters(in: .whitespacesAndNewlines)
        self.labelLanguage = analysis.labelLanguage
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: AllergenAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(AllergenAnalysis.self, from: $0) }
    }

    var kind: CheckKind { CheckKind(rawValue: kindRaw) ?? .label }

    var displayName: String {
        if !productName.isEmpty { return productName }
        switch kind {
        case .dish: return T("check.unnamed.dish")
        case .menu: return T("check.unnamed.menu")
        default: return T("check.unnamed.label")
        }
    }

    var productKey: String { ShelfInsights.productKey(name: productName, brand: brand) }
}

// MARK: - Auswertungen über alle Prüfungen (reine Rechenlogik, getestet)

/// Was sich zwischen zwei Prüfungen desselben Produkts geändert hat.
struct RecipeChange: Equatable, Identifiable {
    var id: String { key }
    let key: String
    let title: String
    let before: FindingStatus?
    let after: FindingStatus?

    var isWorse: Bool { (after?.weight ?? 0) > (before?.weight ?? 0) }
}

enum ShelfInsights {
    /// Nach so vielen Tagen sollte man ein Produkt erneut prüfen: Hersteller ändern Rezepturen.
    static let recheckDays = 90

    static func productKey(name: String, brand: String) -> String {
        Matching.key(brand + " " + name)
    }

    /// Die letzte frühere Prüfung desselben Produkts (nur Etiketten mit Namen).
    static func previous(of check: Check, in checks: [Check]) -> Check? {
        guard check.kind == .label, !Matching.key(check.productName).isEmpty else { return nil }
        let key = check.productKey
        return checks
            .filter { $0 !== check && $0.kind == .label && $0.productKey == key && $0.date < check.date }
            .max { $0.date < $1.date }
    }

    /// Unterschiede der Allergene zwischen zwei Prüfungen (alle 14 und die eigenen Einträge).
    static func changes(from old: AllergenAnalysis, to new: AllergenAnalysis) -> [RecipeChange] {
        var out: [RecipeChange] = []
        for allergen in Allergen.allCases {
            let before = old.status(of: allergen), after = new.status(of: allergen)
            if before != after {
                out.append(RecipeChange(key: allergen.rawValue, title: allergen.title, before: before, after: after))
            }
        }
        let oldCustom = Dictionary(old.customFindings.map { (Matching.key($0.name), $0) }, uniquingKeysWith: { a, _ in a })
        let newCustom = Dictionary(new.customFindings.map { (Matching.key($0.name), $0) }, uniquingKeysWith: { a, _ in a })
        for key in Set(oldCustom.keys).union(newCustom.keys).sorted() {
            let before = oldCustom[key]?.status, after = newCustom[key]?.status
            if before != after {
                let title = newCustom[key]?.name ?? oldCustom[key]?.name ?? key
                out.append(RecipeChange(key: "custom:" + key, title: title, before: before, after: after))
            }
        }
        return out.sorted { $0.isWorse && !$1.isWorse }
    }

    /// Je Produkt nur die neueste Prüfung (Etiketten mit Namen), älteste zuerst, die erneut geprüft werden sollten.
    static func dueForRecheck(_ checks: [Check], now: Date = .now) -> [Check] {
        latestPerProduct(checks)
            .filter { daysSince($0.date, now: now) >= recheckDays }
            .sorted { $0.date < $1.date }
    }

    static func latestPerProduct(_ checks: [Check]) -> [Check] {
        let labels = checks.filter { $0.kind == .label && !Matching.key($0.productName).isEmpty }
        return Dictionary(grouping: labels, by: \.productKey).values.compactMap { $0.max { $0.date < $1.date } }
    }

    static func daysSince(_ date: Date, now: Date = .now) -> Int {
        Calendar.current.dateComponents([.day], from: date, to: now).day ?? 0
    }

    /// Wie oft wurde ein Produkt erneut geprüft? (Produkte mit mindestens zwei Prüfungen)
    static func recheckedProducts(_ checks: [Check]) -> Int {
        let labels = checks.filter { $0.kind == .label && !Matching.key($0.productName).isEmpty }
        return Dictionary(grouping: labels, by: \.productKey).values.filter { $0.count >= 2 }.count
    }

    /// Zutatenliste in einer anderen Sprache als der des iPhones.
    static func isForeign(_ check: Check, deviceLanguage: String = Locale.current.language.languageCode?.identifier ?? "de") -> Bool {
        let code = check.labelLanguage.prefix(2)
        return !code.isEmpty && code != deviceLanguage.prefix(2)
    }
}
