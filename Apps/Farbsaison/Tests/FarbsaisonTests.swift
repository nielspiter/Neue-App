import XCTest
import SwiftData
import PhotoCore
@testable import Farbsaison

final class FarbsaisonTests: XCTestCase {
    private func demo() throws -> ColorAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoColor", withExtension: "json"))
        return try JSONDecoder().decode(ColorAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesBothParts() throws {
        let analysis = try demo().cleaned
        XCTAssertTrue(analysis.isUsableFace)
        XCTAssertTrue(analysis.isUsableGarment)
        XCTAssertEqual(analysis.face.type, .softSummer)
        XCTAssertEqual(analysis.face.runnerUpType, .softAutumn)
        XCTAssertEqual(analysis.garment.verdictValue, .great)
        XCTAssertFalse(analysis.face.lips.isEmpty)
    }

    func testCleanedClampsAndDropsBadColours() throws {
        var analysis = try demo()
        analysis.face.confidence = 140
        analysis.garment.score = -5
        analysis.garment.colors.append(Swatch(name: "kaputt", hex: "nicht-hex"))
        analysis.face.lips.append(Swatch(name: "kaputt", hex: "#12"))
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.face.confidence, 100)
        XCTAssertEqual(cleaned.garment.score, 0)
        XCTAssertTrue(cleaned.garment.colors.allSatisfy(\.isValid))
        XCTAssertTrue(cleaned.face.lips.allSatisfy(\.isValid))
    }

    func testUnusableResults() throws {
        var analysis = try demo()
        analysis.face.found = false
        XCTAssertFalse(analysis.isUsableFace)
        analysis.face.found = true
        analysis.photo.lighting = "poor"
        XCTAssertFalse(analysis.isUsableFace)
        analysis.photo.lighting = "ok"
        XCTAssertTrue(analysis.isUsableFace)
        analysis.face.subtype = "rainbow"
        XCTAssertFalse(analysis.isUsableFace)
        analysis.garment.colors = []
        XCTAssertFalse(analysis.isUsableGarment)
    }

    func testRunnerUpIgnoresSameTypeAndNone() throws {
        var face = try demo().face
        face.runnerUp = face.subtype
        XCTAssertNil(face.runnerUpType)
        face.runnerUp = "none"
        XCTAssertNil(face.runnerUpType)
    }

    func testAllTypesHaveCompletePalettes() {
        XCTAssertEqual(SeasonType.allCases.count, 12)
        for season in Season.allCases {
            XCTAssertEqual(SeasonType.allCases.filter { $0.season == season }.count, 3)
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
        // Schwarz zu Weiß ist etwa 100, zwei sehr ähnliche Blautöne liegen nah beieinander.
        XCTAssertEqual(ColorMath.distance(0x000000, 0xFFFFFF), 100, accuracy: 1)
        XCTAssertLessThan(ColorMath.distance(0x4682B4, 0x4A86B8), 3)
        XCTAssertGreaterThan(ColorMath.distance(0xFF7F50, 0x4682B4), 50)
    }

    func testPaletteMatch() {
        // Fast genau eine Palettenfarbe des Sanften Sommers
        XCTAssertEqual(PaletteMatch.evaluate(0x8A9BAE, type: .softSummer), .inPalette(0x8C9DAD))
        // Leuchtendes Orange ist beim Sanften Sommer eine Meide-Farbe
        XCTAssertEqual(PaletteMatch.evaluate(0xFF4A05, type: .softSummer), .nearAvoid(0xFF4500))
        // Schwarz gehört zum Dunklen Winter
        XCTAssertEqual(PaletteMatch.evaluate(0x050505, type: .deepWinter), .inPalette(0x000000))
    }

    func testColourWords() {
        XCTAssertEqual(ColorMath.word(0x000000), T("cw.black"))
        XCTAssertEqual(ColorMath.word(0xFFFFFF), T("cw.white"))
        XCTAssertEqual(ColorMath.word(0x808080), T("cw.grey"))
        XCTAssertEqual(ColorMath.word(0x2060D0), T("cw.blue"))
        XCTAssertEqual(ColorMath.word(0xD02020), T("cw.red"))
    }

    func testSelfHintsGuessAndPrompt() {
        let warm = SelfHints(answers: OnboardingAnswers(values: ["hair": "red", "eyes": "green", "veins": "green", "sun": "tans", "jewelry": "gold"]))
        XCTAssertEqual(warm.warmthScore, 7)
        XCTAssertEqual(warm.firstGuess, .warm)
        XCTAssertLessThanOrEqual(warm.promptValue.count, 300)
        XCTAssertTrue(warm.promptValue.contains("natural hair red"))

        let cool = SelfHints(veins: .blue, jewelry: .silver)
        XCTAssertEqual(cool.firstGuess, .cool)
        XCTAssertEqual(SelfHints(hair: .golden).firstGuess, .neutral)
        XCTAssertFalse(SelfHints(answers: OnboardingAnswers()).hasAny)
    }

    func testSelfHintsRoundTrip() {
        var answers = OnboardingAnswers(values: ["goal": "shopping"])
        let hints = SelfHints(hair: .ash, eyes: .blueGrey, veins: .mixed, sun: .burnsThenTans, jewelry: .both)
        hints.apply(to: &answers)
        XCTAssertEqual(SelfHints(answers: answers), hints)
        XCTAssertEqual(answers["goal"], "shopping")
        SelfHints().apply(to: &answers)
        XCTAssertNil(answers["hair"])
    }

    @MainActor
    func testReadingOverrideAndManual() throws {
        let container = try ModelContainer(for: TypeReading.self, GarmentCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let reading = TypeReading(analysis: try demo())
        container.mainContext.insert(reading)
        XCTAssertEqual(reading.type, .softSummer)
        XCTAssertFalse(reading.isOverridden)
        reading.chosenRaw = SeasonType.softAutumn.rawValue
        XCTAssertEqual(reading.type, .softAutumn)
        XCTAssertTrue(reading.isOverridden)

        let manual = TypeReading(manual: .deepWinter)
        container.mainContext.insert(manual)
        XCTAssertTrue(manual.isManual)
        XCTAssertFalse(manual.isOverridden)
        XCTAssertEqual(manual.type, .deepWinter)
    }

    @MainActor
    func testCheckInsights() throws {
        let container = try ModelContainer(for: TypeReading.self, GarmentCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let base = try demo()
        func check(_ verdict: Verdict, _ decision: Decision) -> GarmentCheck {
            var analysis = base
            analysis.garment.verdict = verdict.rawValue
            let check = GarmentCheck(analysis: analysis, type: .softSummer, photo: nil)
            check.decisionRaw = decision.rawValue
            container.mainContext.insert(check)
            return check
        }
        let checks = [
            check(.great, .buy), check(.good, .owned), check(.great, .open),
            check(.avoid, .skip), check(.careful, .skip), check(.careful, .owned)
        ]
        XCTAssertEqual(ColorInsights.matchShare(checks), 0.5, accuracy: 0.001)
        XCTAssertEqual(ColorInsights.avoidedMistakes(checks), 2)
        XCTAssertEqual(ColorInsights.goodFinds(checks), 2)
        XCTAssertEqual(ColorInsights.ownedCount(checks), 2)
        XCTAssertEqual(ColorInsights.filtered(checks, by: .match).count, 3)
        XCTAssertEqual(ColorInsights.filtered(checks, by: .careful).count, 3)
        XCTAssertEqual(ColorInsights.filtered(checks, by: .wardrobe).count, 2)
        XCTAssertEqual(ColorInsights.matchShare([]), 0)
        XCTAssertEqual(checks[0].colors.count, 2)
    }

    @MainActor
    func testTypeIsLockedAndConfirmed() throws {
        XCTAssertNil(ColorInsights.lockedChoice(previous: nil, detected: .coolSummer))
        XCTAssertNil(ColorInsights.lockedChoice(previous: .coolSummer, detected: .coolSummer))
        XCTAssertEqual(ColorInsights.lockedChoice(previous: .softSummer, detected: .softAutumn), .softSummer)

        let container = try ModelContainer(for: TypeReading.self, GarmentCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let first = TypeReading(analysis: try demo())
        var other = try demo()
        other.face.subtype = SeasonType.softAutumn.rawValue
        let second = TypeReading(analysis: other)
        second.chosenRaw = SeasonType.softSummer.rawValue
        let manual = TypeReading(manual: .softSummer)
        [first, second, manual].forEach { container.mainContext.insert($0) }
        XCTAssertEqual(second.type, .softSummer)
        XCTAssertEqual(ColorInsights.confirmations([first, second, manual], for: .softSummer), 1)
    }

    func testScaleAndConfidenceWords() {
        XCTAssertLessThan(ColorInsights.scale("cool"), 0.5)
        XCTAssertGreaterThan(ColorInsights.scale("warm"), 0.5)
        XCTAssertEqual(ColorInsights.scale("neutral"), 0.5)
        XCTAssertEqual(ColorInsights.confidenceWord(80), T("confidence.high"))
        XCTAssertEqual(ColorInsights.confidenceWord(60), T("confidence.medium"))
        XCTAssertEqual(ColorInsights.confidenceWord(20), T("confidence.low"))
    }
}
