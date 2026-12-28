import XCTest
@testable import Bauchgefuehl

/// Jedes Stichwort jedes gelben und roten Eintrags mit jeder Endung („Leberbrötchen“, „Mousseriegel“): nie einfach „Passt“.
/// Rot läuft als eine Gruppe, Gelb als zwei (gerade und ungerade Nummern), weil alles zusammen in der CI zu lange dauert. Die Auswahl der Kombinationen ist für alle dieselbe.
@MainActor
enum WordParts {
    static func greenCompounds(of verdict: Verdict, remainders: Set<Int> = [0, 1]) -> [String] {
        // In der CI jede dreizehnte Kombination und immer die Endungen mit eigener Regel; mit ALLE_ENDUNGEN=1 alle (rund 100.000).
        let checksAll = ProcessInfo.processInfo.environment["ALLE_ENDUNGEN"] != nil
        let always: Set<String> = ["soße", "sauce", "suppe", "salat", "brot", "brötchen"]
        var index = 0
        var green: [String] = []
        for entry in Lexicon.entries where entry.verdict != .ok {
            for keyword in entry.keywords where !keyword.contains(" ") && !keyword.contains("-") {
                for form in KnownFoods.forms {
                    index += 1
                    guard entry.verdict == verdict, remainders.contains(index % 2), checksAll || index % 13 == 0 || always.contains(form) else { continue }
                    let word = keyword + form
                    // Ausdrücklich geprüfte Wörter („Käsekuchen“, „Eiernudeln“) stehen im Wortschatz.
                    guard !KnownFoods.isExact(word), KnownFoods.isListed(word) else { continue }
                    let item = FoodItem(name: word, status: "ok", risk: "none", reason: "Passt gut.", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
                    if SafetyRules.baseVerdict(item) == .ok, !harmlessCompounds.contains(word), !isBakedEgg(entry.id, form) { green.append("\(entry.id): \(word)") }
                }
            }
        }
        return green
    }
    /// Von Hand geprüft: Das zusammengesetzte Wort meint etwas anderes als das Stichwort.
    private static let harmlessCompounds: Set<String> = ["cheesecakes", "austernsauce", "austernsoße", "austernsosse", "austernsaus", "austernsoep", "muschelnudel", "kaffeekuchen", "crabsticks"]
    /// Eierkuchen, Eierwaffeln: durchgebacken.
    private static func isBakedEgg(_ id: String, _ form: String) -> Bool { id == "egg" && ["pfannkuchen", "waffeln", "muffins", "kuchen"].contains(form) }
}

@MainActor
final class WortteileRotTests: XCTestCase {
    func testNoCompoundOfARedWordIsEverGreen() {
        XCTAssertGreaterThan(KnownFoods.forms.count, 100)
        // Andere Stufen gibt es in der Tabelle nicht, zusammen prüfen die drei Gruppen also alles.
        XCTAssertTrue(Lexicon.entries.allSatisfy { [.ok, .caution, .avoid].contains($0.verdict) })
        XCTAssertEqual(WordParts.greenCompounds(of: .avoid), [])
    }
}
