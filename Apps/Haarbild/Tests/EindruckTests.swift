import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// „Urteil widerspricht nie stumm“: Weicht der eigene Eindruck vom Foto-Urteil ab, steht beides da.
@MainActor
final class EindruckTests: XCTestCase {
    private func rated(_ hairline: Double) -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, [hairline, 7, 7]).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: "yes", comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: "good", captureIssues: [])
    }

    private func checks(_ values: [Double]) -> [HairCheck] {
        values.enumerated().map { index, value in
            let date = Calendar.current.date(byAdding: .day, value: (index - values.count + 1) * 28, to: .now) ?? .now
            return HairCheck(date: date, photo: Data([1]), extraPhotos: [Data([1]), Data([1])], analysis: rated(value))
        }
    }

    private func story(_ values: [Double]) throws -> HairMath.Story {
        let all = checks(values)
        let last = try XCTUnwrap(all.last)
        return try XCTUnwrap(HairMath.story(of: last, in: all))
    }

    func testEveryOppositeStatementDiffers() {
        for verdict in [HairMath.Verdict.unchanged, .pending, .denser] {
            XCTAssertTrue(HairFeeling.thinner.differs(from: verdict))
        }
        for verdict in [HairMath.Verdict.unchanged, .pending, .thinner] {
            XCTAssertTrue(HairFeeling.denser.differs(from: verdict))
        }
        XCTAssertTrue(HairFeeling.same.differs(from: .thinner))
        XCTAssertTrue(HairFeeling.same.differs(from: .denser))
    }

    func testMatchingStatementsStayQuiet() {
        XCTAssertFalse(HairFeeling.thinner.differs(from: .thinner))
        XCTAssertFalse(HairFeeling.denser.differs(from: .denser))
        XCTAssertFalse(HairFeeling.same.differs(from: .unchanged))
        XCTAssertFalse(HairFeeling.same.differs(from: .pending))
        XCTAssertFalse(HairFeeling.thinner.differs(from: .pending, isThinner: true))
        for feeling in HairFeeling.allCases {
            XCTAssertFalse(feeling.differs(from: .first))
            XCTAssertFalse(feeling.differs(from: .notComparable))
        }
    }

    func testLossSwitchCountsAsThinner() {
        XCTAssertEqual(HairFeeling.stated("", hasLoss: true), .thinner)
        XCTAssertEqual(HairFeeling.stated("denser", hasLoss: true), .thinner)
        XCTAssertEqual(HairFeeling.stated("same", hasLoss: false), .same)
        XCTAssertNil(HairFeeling.stated("", hasLoss: false))
    }

    func testNoteAppearsOnlyWithAComparison() throws {
        let same = try story([7, 7, 7])
        XCTAssertEqual(FeelingSection.conflict(same, feeling: "thinner", hasLoss: false), .thinner)
        XCTAssertEqual(FeelingSection.conflict(same, feeling: "", hasLoss: true), .thinner)
        XCTAssertNil(FeelingSection.conflict(same, feeling: "same", hasLoss: false))
        XCTAssertNil(FeelingSection.conflict(same, feeling: "", hasLoss: false))
        let first = try story([7])
        XCTAssertFalse(FeelingSection.applies(first))
        XCTAssertNil(FeelingSection.conflict(first, feeling: "thinner", hasLoss: true))
    }

    func testFeelingIsStoredAndEmptyByDefault() throws {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let check = HairCheck(photo: Data([1]), analysis: rated(7))
        XCTAssertEqual(check.feeling, "")
        container.mainContext.insert(check)
        check.feeling = HairFeeling.denser.rawValue
        try container.mainContext.save()
        let stored = try container.mainContext.fetch(FetchDescriptor<HairCheck>())
        XCTAssertEqual(stored.first?.feeling, "denser")
    }

    /// Neben „deutlich lichter“ steht die Stufe nur als „jetzt: …“, nicht als eigene Aussage.
    func testChangeComesBeforeTheLevel() {
        XCTAssertTrue(HairWords.isMove(.down))
        XCTAssertTrue(HairWords.isMove(.up))
        for trend in [HairMath.Trend?.none, .stable, .unsure] { XCTAssertFalse(HairWords.isMove(trend)) }
        XCTAssertTrue(HairWords.now(.medium).contains(DensityLevel.medium.title))
        XCTAssertNotEqual(HairWords.now(.medium), DensityLevel.medium.label)
    }

    /// Der ärztliche Rat zerfällt in „was los ist“ und „was zu tun ist“, und kein Wort geht verloren.
    func testAdviceIsSplitWithoutLosingAWord() {
        for key in ["doctor.loss", "doctor.irritated", "doctor.sudden", "doctor.sudden.past", "thinner.care"] {
            let text = T(key)
            let parts = HairWords.split(text)
            XCTAssertFalse(parts.rest.isEmpty, key)
            XCTAssertEqual(parts.lead + " " + parts.rest, text, key)
        }
        XCTAssertEqual(HairWords.split("Rötung, z. B. Am Ansatz. Bitte ansehen lassen.").lead, "Rötung, z. B. Am Ansatz.")
        XCTAssertEqual(HairWords.split("Seit dem 1. Dezember lichter.").rest, "")
        XCTAssertEqual(HairWords.split("Nur ein Satz.").lead, "Nur ein Satz.")
        XCTAssertEqual(HairWords.split("").lead, "")
    }
}
