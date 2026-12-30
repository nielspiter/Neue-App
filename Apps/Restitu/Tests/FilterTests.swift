import XCTest
@testable import Restitu

/// „Was betrifft Sie?“: nur geprüfte, passende Klagen.
@MainActor
final class FilterTests: XCTestCase {
    private func claim(_ id: String, kind: String = "energy", company: String = "Firma", verified: Bool = true, registration: String = "open",
                       register: Bool = true, asOf: String? = "2026-12-24") throws -> Proceeding {
        var raw: [String: Any] = ["id": id, "kind": kind, "title": id, "plaintiff": "Verband", "defendant": company, "affected": "Test",
                                  "source": "https://example.com", "verified": verified, "remedy": false, "registration": registration]
        if register { raw["register"] = "https://example.com/register" }
        if let asOf { raw["asOf"] = asOf }
        return try JSONDecoder().decode(Proceeding.self, from: JSONSerialization.data(withJSONObject: raw))
    }

    private func sample() throws -> [Proceeding] {
        [try claim("waerme", company: "A"),
         try claim("handy", kind: "telecom", company: "B"),
         try claim("bald", kind: "telecom", company: "C", registration: "soon"),
         try claim("ungeprueft", kind: "telecom", company: "D", verified: false),
         try claim("ohne-register", company: "E", register: false),
         try claim("ohne-datum", company: "F", asOf: nil)]
    }

    func testWithoutAnswersNothingIsHidden() throws {
        let list = try sample()
        XCTAssertFalse(ProceedingMatch().isActive)
        XCTAssertEqual(ProceedingMatch().apply(list), list)
    }

    func testOnlyCheckedAndMatchingClaimsRemain() throws {
        let list = try sample()
        var match = ProceedingMatch()
        match.toggle(area: .telecom, in: list)
        XCTAssertEqual(match.apply(list).map(\.id), ["handy", "bald"], "ungeprüft entfällt")
        match.onlyOpen = true
        XCTAssertEqual(match.apply(list).map(\.id), ["handy"])
        match.onlyOpen = false
        match.toggle(company: "C")
        XCTAssertEqual(match.apply(list).map(\.id), ["bald"])
    }

    func testChoicesComeFromCheckedClaimsAndAreaDropsForeignCompanies() throws {
        let list = try sample()
        var match = ProceedingMatch()
        XCTAssertEqual(ProceedingMatch.areaChoices(list), [.energy, .telecom])
        XCTAssertEqual(match.companyChoices(list).map(\.defendant), ["A", "B", "C"])
        match.toggle(company: "A")
        match.toggle(area: .telecom, in: list)
        XCTAssertTrue(match.companies.isEmpty, "A gehört nicht zu Telefon und Internet")
        XCTAssertEqual(match.companyChoices(list).map(\.defendant), ["B", "C"])
        match.toggle(area: .telecom, in: list)
        XCTAssertFalse(match.isActive)
    }

    func testEveryBundledClaimHasRegisterLinkAndDate() {
        let list = ProceedingCatalog.load()
        XCTAssertFalse(list.isEmpty)
        for p in list {
            XCTAssertEqual(p.registerLink.scheme, "https", p.id)
            XCTAssertNotNil(p.asOf.flatMap(ProceedingCatalog.day), p.id)
        }
        XCTAssertTrue(list.filter(\.verified).allSatisfy(ProceedingMatch.isChecked), "geprüfte Klagen haben einen eigenen Registerlink")
    }
}
