import Foundation
import Observation
import SwiftData

/// Nach dem Löschen steht „Rückgängig“ da. Das Angebot läuft nicht von selbst ab: Es bleibt, bis jemand es nutzt,
/// schließt oder an anderer Stelle weitermacht. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was passiert ist: „Gelöscht: Hafer-Kekse“.
        let text: String
        /// Gilt nur auf der Seite, auf der es entstand (eigener Eintrag im Profil), und endet mit ihr.
        let onlyHere: Bool
        /// `false`: Das Zurückholen ließ sich nicht sichern, das Angebot bleibt stehen.
        let restore: @MainActor () -> Bool
    }

    private(set) var offer: Offer?
    @ObservationIgnored private var isAnnounced = false

    init() {}

    func propose(_ text: String, onlyHere: Bool = false, restore: @escaping @MainActor () -> Bool) {
        offer = Offer(text: text, onlyHere: onlyHere, restore: restore)
        isAnnounced = false
    }

    /// Die Zeile steht auf mehreren Reitern bereit; VoiceOver sagt sie nur einmal.
    func shouldAnnounce() -> Bool {
        defer { isAnnounced = true }
        return !isAnnounced
    }

    func undo() {
        guard let current = offer else { return }
        if current.restore() { clear() }
    }

    func clear() { offer = nil }

    /// Die Seite wird verlassen: Nur ihre eigenen Angebote enden.
    func leavePage() {
        if offer?.onlyHere == true { clear() }
    }
}

/// Vollständige Abschrift einer Prüfung mit Foto, Merkliste und Vermerk: Nach „Rückgängig“ fehlt nichts, und sie steht
/// an ihrem alten Platz (gleiche Prüfzeit). Getestet.
struct CheckCopy: Equatable {
    let date: Date
    let kindRaw: String
    let productName: String
    let brand: String
    let labelLanguage: String
    let isFavorite: Bool
    let favoritePeople: String
    let analysisData: Data?
    let photo: Data?
    let formatVersion: Int?
    let readForID: String?
    let readForName: String?
    let packColorRGB: Int?

    init(_ check: Check) {
        date = check.date
        kindRaw = check.kindRaw
        productName = check.productName
        brand = check.brand
        labelLanguage = check.labelLanguage
        isFavorite = check.isFavorite
        favoritePeople = check.favoritePeople
        analysisData = check.analysisData
        photo = check.photo
        formatVersion = check.formatVersion
        readForID = check.readForID
        readForName = check.readForName
        packColorRGB = check.packColorRGB
    }

    func model() -> Check {
        let empty = AllergenAnalysis(isFood: true, kind: .label, product: ProductInfo(name: productName, brand: brand),
                                     listReadable: .none, labelLanguage: labelLanguage, ingredients: [], findings: [],
                                     tracesOriginal: "", tracesStatement: "", dishes: [], note: "", tip: "")
        let check = Check(analysis: empty, photo: photo)
        check.date = date
        check.kindRaw = kindRaw
        check.productName = productName
        check.brand = brand
        check.isFavorite = isFavorite
        check.favoritePeople = favoritePeople
        // Die gespeicherte Auswertung unverändert, auch der Stand älterer Fassungen (sonst fiele die vorsichtige
        // Umstellung `migratedLegacy` weg und aus „unklar“ könnte „nichts gefunden“ werden).
        check.analysisData = analysisData
        check.formatVersion = formatVersion
        check.readForID = readForID
        check.readForName = readForName
        check.packColorRGB = packColorRGB
        return check
    }
}

/// Prüfungen löschen, mit „Rückgängig“.
@MainActor
enum CheckRemoval {
    @discardableResult
    static func remove(_ list: [Check], in context: ModelContext, undo: UndoCenter = .shared) -> Bool {
        guard let first = list.first else { return false }
        let name: String = first.displayName
        let copies: [CheckCopy] = list.map { CheckCopy($0) }
        for check in list { context.delete(check) }
        guard context.keep() else { return false }
        let shown: String = copies.count == 1 ? name : name + " (" + String(copies.count) + ")"
        undo.propose(T("undo.deleted", shown)) {
            for copy in copies { context.insert(copy.model()) }
            return context.keep()
        }
        return true
    }
}

/// Eine Person entfernen, mit „Rückgängig“ an ihren alten Platz. Ihr Allergenprofil ist mühsam neu einzugeben.
@MainActor
enum PersonRemoval {
    @discardableResult
    static func remove(id: String, defaults: UserDefaults = .standard, undo: UndoCenter = .shared) -> Bool {
        var list: [ExtraPerson] = load(defaults)
        guard let index = list.firstIndex(where: { $0.id == id }) else { return false }
        let gone: ExtraPerson = list.remove(at: index)
        let wasActive: Bool = defaults.string(forKey: Household.activeKey) == id
        store(list, defaults)
        if wasActive { defaults.set(Person.meID, forKey: Household.activeKey) }
        undo.propose(T("undo.deleted", gone.name)) {
            var now: [ExtraPerson] = load(defaults)
            guard now.count < Household.maxExtras, !now.contains(where: { $0.id == id }) else { return false }
            now.insert(gone, at: min(index, now.count))
            store(now, defaults)
            if wasActive { defaults.set(id, forKey: Household.activeKey) }
            return true
        }
        return true
    }

    private static func load(_ defaults: UserDefaults) -> [ExtraPerson] {
        Household.extras(from: defaults.data(forKey: Household.extrasKey) ?? Data())
    }

    private static func store(_ list: [ExtraPerson], _ defaults: UserDefaults) {
        let old: Data = defaults.data(forKey: Household.extrasKey) ?? Data()
        defaults.set(Household.encode(list, keeping: old), forKey: Household.extrasKey)
    }
}
