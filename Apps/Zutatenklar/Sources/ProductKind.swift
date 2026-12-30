import Foundation
import UIKit

/// Art eines geprüften Produkts, von der Person mit einem Tipp gewählt. Bleibt auf dem iPhone.
enum ProductKind: String, CaseIterable, Identifiable {
    case sweets, snacks, bakery, dairy, meat, drinks, meals, sauces, other, cosmetic

    var id: String { rawValue }
    var title: String { T("kind.\(rawValue)") }
    var group: KindFilter { self == .cosmetic ? .cosmetic : .food }
}

/// Auswahl im Verlauf nach Art: alles, Lebensmittel oder Kosmetik.
enum KindFilter: String, CaseIterable, Hashable {
    case all, food, cosmetic

    var title: String { T("kind.group.\(rawValue)") }

    /// Ohne gewählte Art steht ein Produkt nur unter „Alle“.
    func includes(_ kind: ProductKind?) -> Bool { self == .all || kind?.group == self }

    /// Die Zeile gibt es erst, wenn beide Gruppen vorkommen.
    static func options(_ kinds: [ProductKind?]) -> [KindFilter] {
        let groups = Set(kinds.compactMap { $0?.group })
        return groups.count > 1 ? allCases : []
    }
}

extension Check {
    var kind: ProductKind? {
        get { kindRaw.flatMap(ProductKind.init(rawValue:)) }
        set { kindRaw = newValue?.rawValue }
    }
}

/// Ersatz aus dem eigenen Verlauf: früher geprüfte Produkte derselben Art, an denen nichts Fragliches gefunden wurde.
/// Nur bei „passt nicht“. Nichts wird von außen vorgeschlagen.
enum Substitutes {
    static let limit = 3

    static func find(for check: Check, in all: [Check], profile: DietProfile) -> [Check] {
        guard let kind = check.kind, Rules.status(check, profile: profile) == .conflicts else { return [] }
        let own: String = key(check)
        var seen: Set<String> = own.isEmpty ? [] : [own]
        var result: [Check] = []
        for old in all.sorted(by: { $0.date > $1.date }) where old !== check && old.kind == kind {
            // Je Produkt zählt nur die neueste Prüfung: Ein geändertes Rezept wird nicht aus einer alten empfohlen.
            let name = key(old)
            if !name.isEmpty, !seen.insert(name).inserted { continue }
            guard Rules.status(old, profile: profile) == .fits else { continue }
            result.append(old)
            if result.count == limit { break }
        }
        return result
    }

    /// Leer, wenn kein Name gelesen wurde.
    private static func key(_ check: Check) -> String {
        let name = Lexicon.fold(check.productName)
        return name.isEmpty ? "" : name + "|" + Lexicon.fold(check.brand)
    }
}

/// Kennzeichen und Quelle einer Einstufung, wie sie in der Erklärung zur Zutat stehen. Nennt nur, was die App wirklich hat.
enum Citation {
    static func mark(_ verdict: DietVerdict, originKnown: Bool) -> String {
        if verdict.basis == .ai { return T("cite.guess") }
        if verdict.disputed { return T("cite.disputed") }
        if verdict.verdict != .fits && !originKnown { return T("cite.open") }
        return T("cite.undisputed")
    }

    static func source(_ basis: Basis, hasNumber: Bool, checked: Date, version: String = Lexicon.shared.version) -> String {
        let year = String(Calendar(identifier: .gregorian).component(.year, from: checked))
        switch basis {
        case .table:
            let table = T("cite.table", version)
            return hasNumber ? table + ". " + T("cite.number") : table
        case .label: return T("cite.label", year)
        case .user: return T("cite.user")
        case .ai: return T("cite.ai", year)
        }
    }
}

/// Ansagen für die Vorlesefunktion.
enum ScanSpeech {
    /// Beim Öffnen der Kamera: wie man hält und wo der Auslöser ist, dann der Tipp, der dort steht.
    static func camera(tip: String?) -> String {
        [T("scan.voice"), tip ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Nach der Auswertung: Urteil und woran es liegt.
    static func result(_ check: Check, profile: DietProfile) -> String {
        guard let reading = check.reading else { return check.displayName }
        let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
        let status = Rules.status(reading, overrides: check.overrides, profile: profile)
        var parts = [T("result.hero.for", profile.summary) + ": " + status.word]
        parts += ResultWording.causes(results).prefix(ResultWording.causeLimit).map(\.text)
        return parts.joined(separator: ". ") + "."
    }

    /// Nur bei eingeschalteter Vorlesefunktion, kurz verzögert, damit die neue Seite schon steht.
    @MainActor static func say(_ text: String, after seconds: Double = 0.8) {
        guard UIAccessibility.isVoiceOverRunning else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            UIAccessibility.post(notification: .announcement, argument: text)
        }
    }
}
