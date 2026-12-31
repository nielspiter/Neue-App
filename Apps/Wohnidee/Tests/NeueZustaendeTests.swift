import Foundation
import PhotoCore
import XCTest
@testable import Wohnidee

/// Neue Gestaltung: kein Vorschlag aus dem Foto und leerer Fahrplan.
@MainActor
final class NeueZustaendeTests: XCTestCase {
    private func unusable(_ problem: String) throws -> InteriorProposal {
        var proposal = try XCTUnwrap(DemoProposal.proposal)
        proposal.photoProblem = problem
        proposal.changes = []
        return proposal
    }

    /// Genau die Gründe, die der Proxy nennt; alles Unbekannte bleibt ohne erfundenen Grund.
    func testReasonComesFromTheResult() throws {
        XCTAssertEqual(FotoProblem.of(try unusable("too_dark")), .tooDark)
        XCTAssertEqual(FotoProblem.of(try unusable("too_close")), .tooClose)
        XCTAssertEqual(FotoProblem.of(try unusable("blurry")), .blurry)
        XCTAssertEqual(FotoProblem.of(try unusable("no_room")), .noRoom)
        XCTAssertEqual(FotoProblem.of(try unusable("none")), .other)
        XCTAssertEqual(FotoProblem.of(try unusable("")), .other)
    }

    func testEverythingKeptIsItsOwnReason() throws {
        var proposal = try XCTUnwrap(DemoProposal.proposal)
        proposal.changes = proposal.changes.filter { $0.kind == "paint" }
        XCTAssertFalse(proposal.changes.isEmpty)
        let kept = proposal.keeping([.wall])
        XCTAssertFalse(kept.isUsable)
        XCTAssertEqual(FotoProblem.of(kept), .keeps)
        XCTAssertFalse(FotoProblem.keeps.showsExample(.room), "das Foto war gut")
    }

    /// Jeder Grund hat für jedes Vorhaben echte Texte; Haus und Garten heißen nie „Raum“ und zeigen kein Zimmer als Vorbild.
    func testTextsForEveryReasonAndTool() {
        for problem in FotoProblem.allCases {
            for tool in Tool.allCases {
                for text in [problem.title(tool), problem.help(tool)] {
                    XCTAssertFalse(text.isEmpty)
                    XCTAssertFalse(text.hasPrefix("problem.") || text.hasPrefix("result.") || text.hasPrefix("keep."), text)
                }
            }
            XCTAssertFalse(problem.showsExample(.exterior))
            XCTAssertFalse(problem.showsExample(.garden))
        }
        XCTAssertEqual(FotoProblem.noRoom.title(.room), T("result.unusable"))
        XCTAssertNotEqual(FotoProblem.noRoom.title(.exterior), T("result.unusable"))
        XCTAssertNotEqual(FotoProblem.noRoom.title(.garden), T("result.unusable"))
    }

    /// Der Beispiel-Einkauf nennt jeden kostenpflichtigen Schritt genau einmal, nach Art geordnet.
    func testExampleShoppingListsEveryPurchaseOnce() throws {
        let changes = try XCTUnwrap(DemoProposal.proposal).changes
        let order = FahrplanBeispiel.shoppingOrder(changes)
        XCTAssertEqual(order.sorted(), changes.indices.filter { changes[$0].isPurchase })
        let groups: [Int] = order.compactMap { ShoppingGroup.allCases.firstIndex(of: ShoppingGroup(kind: changes[$0].kind)) }
        XCTAssertEqual(groups, groups.sorted())
    }
}
