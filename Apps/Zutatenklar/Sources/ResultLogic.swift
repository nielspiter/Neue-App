import Foundation
import SwiftUI

/// Rechenlogik rund ums Ergebnis, ohne Oberfläche und getestet: Restfotos, Spuren-Zeile, Antworten des Herstellers, eigene Angaben.

/// Restfotos gehören zu einer angefangenen Prüfung.
enum RestPhoto {
    /// Was nach „Neu fotografieren“ oder „Nächstes Produkt“ gilt: War das Restfoto unbrauchbar, wird weiter der Rest derselben Packung
    /// gesucht. Sonst entstünde aus dem Ende allein eine eigene Prüfung, die „nichts Fragliches“ sagen kann.
    static func pending<Item>(_ rest: Item?, after reading: LabelReading) -> Item? { reading.isUsable ? nil : rest }

    /// „Siegel fotografieren“ steht dort, wo „Rest fotografieren“ steht, solange noch kein Siegel gesehen wurde.
    static func offersSeal(_ reading: LabelReading) -> Bool { reading.readable != .full && reading.seals.isEmpty }

    /// So viele Fotos vom Rest sind je Prüfung frei. Danach zählt jedes weitere wie eine neue Prüfung (Nachprüfung K1).
    static let freePerCheck = 5
    static func isFree(_ reading: LabelReading?) -> Bool { (reading?.restPhotos ?? 0) < freePerCheck }
    /// Der Satz dazu, auf der Kamera und am Ergebnis.
    static func hint(_ reading: LabelReading?) -> String { isFree(reading) ? T("scan.rest.free", freePerCheck) : T("scan.rest.counted", freePerCheck) }
}

/// Das Beispiel-Etikett gibt es nur für automatische Bildschirmfotos (`-shotScan YES`). Ein eigenes Foto bekommt nie ein Beispiel als Ergebnis;
/// fehlt die Adresse des Dienstes, sagt die App „Zurzeit nicht möglich“, bevor ein Foto entsteht (Nachprüfung K5).
enum ScanService {
    static func usesSample(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: "shotScan") }
    static func canScan(configured: Bool, _ defaults: UserDefaults = .standard) -> Bool { configured || usesSample(defaults) }
}

/// „Kann Spuren enthalten“ steht überall, wo das Urteil steht.
enum TraceLine {
    private static func names(_ reading: LabelReading?) -> String? {
        guard let list = reading?.mayContain, !list.isEmpty else { return nil }
        return list.joined(separator: ", ")
    }

    /// Kurz: Verlauf, Start, Einkaufsliste, geteilter Text und Bildkarte.
    static func short(_ reading: LabelReading?) -> String? { names(reading).map { T("traces.short", $0) } }

    /// Was die Person zurückgenommen hat, steht überall dabei, wo das Urteil steht: Es beruht auf ihrer Angabe.
    static func takenBack(_ reading: LabelReading?) -> String? {
        guard let list = reading?.takenBack, !list.isEmpty else { return nil }
        return T("result.takenback", list.joined(separator: ", "))
    }

    /// Spuren und Zurückgenommenes, je eine Zeile.
    static func notes(_ reading: LabelReading?) -> [String] { [short(reading), takenBack(reading)].compactMap { $0 } }

    /// Mit Erklärung: im Ergebnis.
    static func full(_ reading: LabelReading?) -> String? { names(reading).map { T("result.traces", $0) } }
}

extension MakerQuestion {
    /// Erst wenn zu jeder Zutat mit einer Frage eine Angabe da ist, gilt der Hersteller als beantwortet.
    static func allAnswered(_ results: [IngredientResult], overrides: [String: Override]) -> Bool {
        !results.contains { $0.question != nil && overrides[Rules.key($0.ingredient)] == nil }
    }
}

/// Eigene Angaben hängen am gedruckten Namen einer Zutat. Wird er berichtigt, zieht die Angabe mit, wenn klar dieselbe Zutat gemeint ist
/// (Lesefehler); sonst sagt die App, welche Angabe nicht mehr gilt.
enum OverrideCarry {
    struct Outcome: Equatable {
        var overrides: [String: Override]
        /// Zutaten, deren Angabe nicht mehr gilt, so wie sie vorher hießen.
        var lost: [String]
    }

    static func apply(_ overrides: [String: Override], from old: LabelReading, to new: LabelReading, lexicon: Lexicon = .shared) -> Outcome {
        let newKeys = Set(new.ingredients.map(Rules.key))
        let oldKeys = Set(old.ingredients.map(Rules.key))
        var added = new.ingredients.filter { !oldKeys.contains(Rules.key($0)) }
        var outcome = Outcome(overrides: overrides, lost: [])
        var seen = Set<String>()
        for item in old.ingredients {
            let key = Rules.key(item)
            guard let own = overrides[key], !newKeys.contains(key), seen.insert(key).inserted else { continue }
            outcome.overrides[key] = nil
            if let index = added.firstIndex(where: { isSame(item, $0, lexicon: lexicon) }) {
                outcome.overrides[Rules.key(added[index])] = own
                added.remove(at: index)
            } else {
                outcome.lost.append(item.printed)
            }
        }
        return outcome
    }

    /// Nur ein Tippfehler auseinander und in der Tabelle nicht zwei verschiedene Zutaten.
    static func isSame(_ old: ReadIngredient, _ new: ReadIngredient, lexicon: Lexicon = .shared) -> Bool {
        let (a, b) = (Array(Rules.key(old)), Array(Rules.key(new)))
        guard distance(a, b) * 4 <= max(a.count, b.count) else { return false }
        let (before, after) = (lexicon.entries(inText: old.printed).map(\.id), lexicon.entries(inText: new.printed).map(\.id))
        return before.isEmpty || Set(before) == Set(after)
    }

    /// Wie viele Zeichen sich unterscheiden (Levenshtein).
    static func distance(_ a: [Character], _ b: [Character]) -> Int {
        guard !a.isEmpty else { return b.count }
        var row = Array(0...b.count)
        for i in a.indices {
            var diagonal = row[0]
            row[0] = i + 1
            for j in b.indices {
                let next = min(row[j + 1] + 1, row[j] + 1, diagonal + (a[i] == b[j] ? 0 : 1))
                diagonal = row[j + 1]
                row[j + 1] = next
            }
        }
        return row[b.count]
    }
}

/// Weg zum Siegelfoto einer angefangenen Prüfung; `nil`, wo es keine Kamera gibt.
private struct PhotographSealKey: EnvironmentKey {
    static let defaultValue: ((Check) -> Void)? = nil
}

extension EnvironmentValues {
    var photographSeal: ((Check) -> Void)? {
        get { self[PhotographSealKey.self] }
        set { self[PhotographSealKey.self] = newValue }
    }
}
