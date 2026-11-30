import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Farbsaison

final class FarbsaisonTests: XCTestCase {
    private func demo() throws -> ColorAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoColor", withExtension: "json"))
        return try JSONDecoder().decode(ColorAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.type, .softSummer)
        XCTAssertEqual(analysis.runnerUpType, .softAutumn)
        XCTAssertFalse(analysis.runnerUpDifference.isEmpty)
        XCTAssertEqual(analysis.metal, "silver")
    }

    func testPoorLightAndNoFaceAreRejected() throws {
        var analysis = try demo()
        analysis.lighting = "poor"
        XCTAssertTrue(analysis.isPoorLight)
        XCTAssertFalse(analysis.isUsable)
        analysis.lighting = "ok"
        XCTAssertTrue(analysis.isUsable)
        analysis.faceFound = false
        XCTAssertFalse(analysis.isUsable)
        analysis.faceFound = true
        analysis.subtype = "irgendwas"
        XCTAssertFalse(analysis.isUsable)
    }

    func testRunnerUpIgnoresSameTypeAndNone() throws {
        var analysis = try demo()
        analysis.runnerUp = "none"
        XCTAssertNil(analysis.runnerUpType)
        analysis.runnerUp = analysis.subtype
        XCTAssertNil(analysis.runnerUpType)
    }

    func testAllTypesHaveCompletePalettes() {
        XCTAssertEqual(SeasonType.allCases.count, 12)
        for season in Season.allCases {
            XCTAssertEqual(SeasonType.allCases.filter { $0.season == season }.count, 3)
            XCTAssertNotEqual(T("season.\(season.rawValue).makeup"), "season.\(season.rawValue).makeup")
            XCTAssertNotEqual(T("season.\(season.rawValue).hair"), "season.\(season.rawValue).hair")
        }
        for type in SeasonType.allCases {
            XCTAssertEqual(type.palette.count, 12, type.rawValue)
            XCTAssertEqual(Set(type.palette).count, 12, "doppelte Farbe in \(type.rawValue)")
            XCTAssertEqual(type.avoid.count, 4, type.rawValue)
            XCTAssertTrue(Set(type.palette).isDisjoint(with: type.avoid), type.rawValue)
            XCTAssertLessThanOrEqual(type.paletteContext.count, 300)
            XCTAssertNotEqual(T("type.\(type.rawValue)"), "type.\(type.rawValue)")
        }
    }

    func testHexParsing() {
        XCTAssertEqual(ColorMath.parseHex("#C0506A"), 0xC0506A)
        XCTAssertEqual(ColorMath.parseHex("c0506a"), 0xC0506A)
        XCTAssertEqual(ColorMath.parseHex(" #fff "), 0xFFFFFF)
        XCTAssertNil(ColorMath.parseHex("#12"))
        XCTAssertNil(ColorMath.parseHex("#GGGGGG"))
        XCTAssertEqual(ColorMath.hexString(0x0A0B0C), "#0A0B0C")
    }

    func testLabDistance() {
        XCTAssertEqual(ColorMath.distance(0x336699, 0x336699), 0, accuracy: 0.0001)
        XCTAssertEqual(ColorMath.lab(0xFFFFFF).l, 100, accuracy: 0.5)
        XCTAssertEqual(ColorMath.lab(0x000000).l, 0, accuracy: 0.5)
        XCTAssertEqual(ColorMath.distance(0x000000, 0xFFFFFF), 100, accuracy: 1)
        XCTAssertLessThan(ColorMath.distance(0x4682B4, 0x4A86B8), 3)
        XCTAssertGreaterThan(ColorMath.distance(0xFF7F50, 0x4682B4), 50)
    }

    func testDistanceStage() {
        XCTAssertEqual(DistanceStage.of(3), .near)
        XCTAssertEqual(DistanceStage.of(20), .medium)
        XCTAssertEqual(DistanceStage.of(45), .far)
        let close = DistanceStage.evaluate(0x8A9BAE, against: .softSummer)
        XCTAssertEqual(close.nearest, 0x8C9DAD)
        XCTAssertEqual(close.stage, .near)
        // Leuchtendes Orange liegt weit weg vom Sanften Sommer
        XCTAssertEqual(DistanceStage.evaluate(0xFF4A05, against: .softSummer).stage, .far)
        // Eigene Palettenfarben liegen immer nah
        for type in SeasonType.allCases {
            XCTAssertTrue(type.palette.allSatisfy { DistanceStage.evaluate($0, against: type).stage == .near })
        }
    }

    func testColourWords() {
        XCTAssertEqual(ColorMath.word(0x000000), T("cw.black"))
        XCTAssertEqual(ColorMath.word(0xFFFFFF), T("cw.white"))
        XCTAssertEqual(ColorMath.word(0x808080), T("cw.grey"))
        XCTAssertEqual(ColorMath.word(0x2060D0), T("cw.blue"))
        XCTAssertEqual(ColorMath.word(0xD02020), T("cw.red"))
    }

    func testSelfHintsGuessAndPrompt() {
        let warm = SelfHints(answers: OnboardingAnswers(values: ["hair": "red", "dyed": "dyed", "veins": "green", "sun": "tans"]))
        XCTAssertEqual(warm.warmthScore, 5)
        XCTAssertEqual(warm.firstGuess, .warm)
        XCTAssertLessThanOrEqual(warm.promptValue.count, 300)
        XCTAssertTrue(warm.promptValue.contains("natural hair red"))
        XCTAssertTrue(warm.promptValue.contains("dyed"))

        XCTAssertEqual(SelfHints(veins: .blue).firstGuess, .cool)
        XCTAssertEqual(SelfHints(hair: .golden).firstGuess, .neutral)
        XCTAssertFalse(SelfHints(answers: OnboardingAnswers()).hasAny)
        XCTAssertFalse(SelfHints(dyed: .natural).promptValue.contains("dyed"))
        XCTAssertTrue(SelfHints(eyes: .lightBrown).promptValue.contains("eyes are light brown"))
    }

    func testSelfHintsRoundTrip() {
        var answers = OnboardingAnswers(values: ["birth": "1990"])
        let hints = SelfHints(hair: .ash, dyed: .dyed, sun: .burnsThenTans, veins: .mixed, eyes: .hazel)
        hints.apply(to: &answers)
        XCTAssertEqual(SelfHints(answers: answers), hints)
        XCTAssertEqual(answers["birth"], "1990")
        SelfHints().apply(to: &answers)
        XCTAssertNil(answers["hair"])
    }

    func testCertaintyNeedsConfirmation() {
        // Ein Selfie allein ist nie "hoch" (Messlatte A12)
        XCTAssertEqual(ColorInsights.certainty(ai: "high", confirmations: 1), .medium)
        XCTAssertEqual(ColorInsights.certainty(ai: "low", confirmations: 1), .low)
        XCTAssertEqual(ColorInsights.certainty(ai: "low", confirmations: 2), .medium)
        XCTAssertEqual(ColorInsights.certainty(ai: "high", confirmations: 2), .high)
        XCTAssertEqual(ColorInsights.certainty(ai: "low", confirmations: 3), .high)
        XCTAssertEqual(ColorInsights.certainty(ai: "quatsch", confirmations: 0), .low)
    }

    func testNextStep() {
        XCTAssertEqual(ColorInsights.nextStep(confirmations: 1, hasPhoto: true), .confirm)
        XCTAssertEqual(ColorInsights.nextStep(confirmations: 2, hasPhoto: false), .drape)
        XCTAssertEqual(ColorInsights.nextStep(confirmations: 3, hasPhoto: true), .colors)
    }

    @MainActor
    func testTypeIsLockedConfirmedAndSamePhotoCountsOnce() throws {
        XCTAssertNil(ColorInsights.lockedChoice(previous: nil, detected: .coolSummer))
        XCTAssertNil(ColorInsights.lockedChoice(previous: .coolSummer, detected: .coolSummer))
        XCTAssertEqual(ColorInsights.lockedChoice(previous: .softSummer, detected: .softAutumn), .softSummer)

        let container = try ModelContainer(for: TypeReading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let first = TypeReading(analysis: try demo(), photoHash: "a")
        let again = TypeReading(analysis: try demo(), photoHash: "a")
        var other = try demo()
        other.subtype = SeasonType.softAutumn.rawValue
        let second = TypeReading(analysis: other, photoHash: "b")
        second.chosenRaw = SeasonType.softSummer.rawValue
        let manual = TypeReading(manual: .softSummer)
        [first, again, second, manual].forEach { container.mainContext.insert($0) }

        XCTAssertEqual(second.type, .softSummer)
        XCTAssertTrue(second.differs)
        XCTAssertFalse(first.differs)
        XCTAssertTrue(manual.isManual)
        XCTAssertFalse(manual.differs)
        // Dasselbe Foto zählt nur einmal, ein festgeschriebenes abweichendes Selfie und die eigene Wahl gar nicht.
        XCTAssertEqual(ColorInsights.confirmations([first, again, second, manual], for: .softSummer), 1)
        XCTAssertTrue(ColorInsights.sameImage("a", in: [second, first]) === first)
        XCTAssertNil(ColorInsights.sameImage("", in: [first]))
        XCTAssertNil(ColorInsights.sameImage("c", in: [first, second]))
        XCTAssertEqual(ColorInsights.currentCertainty([first, second]), .medium)
        XCTAssertEqual(ColorInsights.latestAnalysis([manual, second])?.subtype, "soft_autumn")
    }

    func testFingerprintIsStable() {
        func image(_ color: UIColor) -> UIImage {
            UIGraphicsImageRenderer(size: CGSize(width: 200, height: 200)).image { context in
                color.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 200, height: 200))
            }
        }
        let red = image(.red)
        XCTAssertFalse(ColorInsights.fingerprint(red).isEmpty)
        XCTAssertEqual(ColorInsights.fingerprint(red), ColorInsights.fingerprint(red))
        XCTAssertNotEqual(ColorInsights.fingerprint(red), ColorInsights.fingerprint(image(.blue)))
        // Nach einer Berichtigung der Angaben wird dasselbe Foto neu ausgewertet
        XCTAssertNotEqual(ColorInsights.fingerprint(red), ColorInsights.fingerprint(red, hints: "eyes are hazel"))
        XCTAssertEqual(ColorInsights.fingerprint(red, hints: "x"), ColorInsights.fingerprint(red, hints: "x"))
    }

    func testColourPickOnDevice() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100), format: {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            return format
        }()).image { context in
            UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 50, height: 100))
            UIColor(red: 0, green: 0, blue: 1, alpha: 1).setFill()
            context.fill(CGRect(x: 50, y: 0, width: 50, height: 100))
        }
        let cg = try XCTUnwrap(image.cgImage)
        let left = try XCTUnwrap(ColorMath.averageColor(of: cg, around: CGPoint(x: 20, y: 50)))
        let right = try XCTUnwrap(ColorMath.averageColor(of: cg, around: CGPoint(x: 80, y: 50)))
        XCTAssertLessThan(ColorMath.distance(left, 0xFF0000), 5)
        XCTAssertLessThan(ColorMath.distance(right, 0x0000FF), 5)
        XCTAssertNil(ColorMath.averageColor(of: cg, around: CGPoint(x: 500, y: 500)))
        // Leuchtendes Orange liegt beim Sanften Sommer näher an einer Meide-Farbe
        XCTAssertTrue(DistanceStage.closerToAvoid(0xFF4A05, type: .softSummer))
        XCTAssertFalse(DistanceStage.closerToAvoid(0x8C9DAD, type: .softSummer))
    }

    @MainActor
    func testExportHasHeaderAndRows() throws {
        let container = try ModelContainer(for: TypeReading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let first = TypeReading(analysis: try demo(), photoHash: "a")
        let manual = TypeReading(manual: .deepWinter)
        [first, manual].forEach { container.mainContext.insert($0) }
        let lines = ColorInsights.exportCSV([first, manual]).split(separator: "\n")
        XCTAssertEqual(lines.count, 4)
        XCTAssertTrue(lines[0].contains(ColorInsights.status([first, manual])))
        XCTAssertTrue(lines[2].contains(SeasonType.softSummer.title))
        XCTAssertTrue(lines[3].contains(SeasonType.deepWinter.title))
    }

    /// Fester Testfall Messlatte Nr. 37: Ein Selfie mit KI-Sicherheit „hoch“ ist nirgends „bestätigt“ oder „hoch“.
    @MainActor
    func testUnconfirmedNeverLooksCertain() throws {
        let container = try ModelContainer(for: TypeReading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var sure = try demo()
        sure.confidence = "high"
        let only = TypeReading(analysis: sure, photoHash: "x")
        container.mainContext.insert(only)
        let status = ColorInsights.status([only])
        XCTAssertEqual(status, T("status.open", Certainty.medium.title))
        XCTAssertNotEqual(ColorInsights.currentCertainty([only]), .high)
        XCTAssertTrue(ColorInsights.exportCSV([only]).contains(status))
        XCTAssertEqual(ColorInsights.nextStep(confirmations: ColorInsights.confirmations([only], for: only.type), hasPhoto: true), .confirm)
        let second = TypeReading(analysis: sure, photoHash: "y")
        container.mainContext.insert(second)
        XCTAssertEqual(ColorInsights.status([second, only]), T("status.confirmed", 2, Certainty.high.title))
        let manual = TypeReading(manual: .coolWinter)
        XCTAssertEqual(ColorInsights.status([manual]), T("status.manual"))
    }

    func testScale() {
        XCTAssertLessThan(ColorInsights.scale("cool"), 0.5)
        XCTAssertGreaterThan(ColorInsights.scale("warm"), 0.5)
        XCTAssertEqual(ColorInsights.scale("neutral"), 0.5)
    }
}
