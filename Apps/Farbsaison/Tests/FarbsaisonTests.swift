import XCTest
import SwiftData
import SwiftUI
import UIKit
import PhotoCore
@testable import Farbsaison

final class FarbsaisonTests: XCTestCase {
    /// Wie die App selbst: Das Beispiel geht einmal durch dasselbe JSON-Format wie eine echte Antwort.
    private func example() throws -> ColorAnalysis {
        try JSONDecoder().decode(ColorAnalysis.self, from: JSONEncoder().encode(ColorAnalysis.example))
    }

    /// Dasselbe als Sanfter Sommer mit Nachbar Sanfter Herbst: Damit rechnen die übrigen Tests.
    private func demo() throws -> ColorAnalysis {
        var analysis = try example()
        analysis.subtype = SeasonType.softSummer.rawValue
        analysis.runnerUp = SeasonType.softAutumn.rawValue
        return analysis
    }

    private func picture(width: Int = 100, height: Int = 100, _ draw: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image(actions: draw)
    }

    private func uiColor(_ hex: UInt32) -> UIColor {
        let (r, g, b) = ColorMath.rgb(hex)
        return UIColor(red: r, green: g, blue: b, alpha: 1)
    }

    func testDemoDecodes() throws {
        let analysis = try example()
        XCTAssertTrue(analysis.isUsable)
        // Passt zur Beispiel-Nutzerin: warmes braunes Haar, grünbraune Augen, goldener Hautton.
        XCTAssertEqual(analysis.type, .softAutumn)
        XCTAssertEqual(analysis.runnerUpType, .softSummer)
        XCTAssertFalse(analysis.runnerUpDifference.isEmpty)
        XCTAssertEqual(analysis.metal, "gold")
        XCTAssertEqual(analysis.undertone, "warm")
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
            XCTAssertEqual(Set(type.palette.map(\.hex)).count, 12, "doppelte Farbe in \(type.rawValue)")
            XCTAssertEqual(Set(type.palette.map(\.name)).count, 12, "doppelter Name in \(type.rawValue)")
            XCTAssertEqual(type.avoid.count, 4, type.rawValue)
            XCTAssertTrue(Set(type.palette.map(\.hex)).isDisjoint(with: type.avoid.map(\.hex)), type.rawValue)
            XCTAssertNotEqual(T("type.\(type.rawValue)"), "type.\(type.rawValue)")
        }
    }

    /// Fachlich: Jede Palette muss zur Achse ihres Typs passen (warm/kühl, hell/dunkel, gedeckt/klar).
    func testPalettesFollowTheirAxis() {
        func mean(_ type: SeasonType, _ value: (LabColor) -> Double) -> Double {
            var sum = 0.0
            for color in type.palette { sum += value(ColorMath.lab(color.hex)) }
            return sum / 12
        }
        let warmth: (SeasonType) -> Double = { mean($0) { $0.b } }
        let light: (SeasonType) -> Double = { mean($0) { $0.l } }
        let clear: (SeasonType) -> Double = { mean($0) { $0.chroma } }
        XCTAssertGreaterThan(warmth(.warmSpring), warmth(.coolSummer) + 15)
        XCTAssertGreaterThan(warmth(.warmAutumn), warmth(.coolWinter) + 15)
        XCTAssertGreaterThan(warmth(.softAutumn), warmth(.softSummer) + 10)
        XCTAssertGreaterThan(light(.lightSpring), light(.deepAutumn) + 30)
        XCTAssertGreaterThan(light(.lightSummer), light(.deepWinter) + 30)
        XCTAssertGreaterThan(clear(.brightSpring), clear(.softAutumn) + 20)
        XCTAssertGreaterThan(clear(.brightWinter), clear(.softSummer) + 20)
        for type in SeasonType.allCases {
            let isWarm = type.season == .spring || type.season == .autumn
            guard isWarm else { continue }
            for other in SeasonType.allCases where other.season == .summer || other.season == .winter {
                XCTAssertGreaterThan(warmth(type), warmth(other), "\(type.rawValue) muss wärmer sein als \(other.rawValue)")
            }
        }
    }

    /// Farben eines Fächers und zwei verschiedene Typen müssen sich sichtbar unterscheiden.
    func testPalettesAreDistinct() {
        for type in SeasonType.allCases {
            for (index, first) in type.palette.enumerated() {
                for second in type.palette.dropFirst(index + 1) {
                    XCTAssertGreaterThan(ColorMath.distance(first.hex, second.hex), 5, "\(type.rawValue): \(first.key)/\(second.key)")
                }
                for bad in type.avoid {
                    XCTAssertGreaterThan(ColorMath.distance(first.hex, bad.hex), 10, "\(type.rawValue): \(first.key)/\(bad.key)")
                }
            }
        }
        for (index, a) in SeasonType.allCases.enumerated() {
            for b in SeasonType.allCases.dropFirst(index + 1) {
                let own = a.palette.filter { (ColorMath.nearest(to: $0.hex, in: b.palette)?.distance ?? 0) > 8 }.count
                let other = b.palette.filter { (ColorMath.nearest(to: $0.hex, in: a.palette)?.distance ?? 0) > 8 }.count
                XCTAssertGreaterThanOrEqual(own + other, 8, "\(a.rawValue) und \(b.rawValue) sind zu ähnlich")
            }
        }
    }

    /// Veröffentlichte Prüfwerte zu CIEDE2000 (Sharma, Wu, Dalal 2005).
    func testColourDistanceMatchesReference() {
        XCTAssertEqual(ColorMath.distance(LabColor(l: 50, a: 2.6772, b: -79.7751), LabColor(l: 50, a: 0, b: -82.7485)), 2.0425, accuracy: 0.0005)
        XCTAssertEqual(ColorMath.distance(LabColor(l: 50, a: 2.5, b: 0), LabColor(l: 73, a: 25, b: -18)), 27.1492, accuracy: 0.0005)
        XCTAssertEqual(ColorMath.distance(LabColor(l: 2.0776, a: 0.0795, b: -1.1350), LabColor(l: 0.9033, a: -0.0636, b: -0.5514)), 0.9082, accuracy: 0.0005)
        XCTAssertEqual(ColorMath.distance(0x336699, 0x336699), 0, accuracy: 0.0001)
        XCTAssertEqual(ColorMath.lab(0xFFFFFF).l, 100, accuracy: 0.5)
        XCTAssertEqual(ColorMath.lab(0x000000).l, 0, accuracy: 0.5)
        XCTAssertEqual(ColorMath.distance(0x000000, 0xFFFFFF), 100, accuracy: 1)
        XCTAssertLessThan(ColorMath.distance(0x4682B4, 0x4A86B8), 3)
        XCTAssertGreaterThan(ColorMath.distance(0xFF7F50, 0x4682B4), 40)
        XCTAssertEqual(ColorMath.hexString(0x0A0B0C), "#0A0B0C")
    }

    func testVerdict() {
        XCTAssertEqual(DistanceStage.of(3), .near)
        XCTAssertEqual(DistanceStage.of(14), .medium)
        XCTAssertEqual(DistanceStage.of(45), .far)
        let close = ColorVerdict(0x8A9BAE, for: .softSummer)
        XCTAssertEqual(close.nearest.hex, 0x8C9DAD)
        XCTAssertEqual(close.stage, .near)
        XCTAssertNil(close.differenceText)
        // Leuchtendes Orange liegt weit weg vom Sanften Sommer und nah an einer Meide-Farbe.
        let orange = ColorVerdict(0xFF4A05, for: .softSummer)
        XCTAssertEqual(orange.stage, .far)
        XCTAssertEqual(orange.avoid?.key, "orangered")
        XCTAssertNotNil(orange.differenceText)
        for type in SeasonType.allCases {
            for color in type.palette {
                let verdict = ColorVerdict(color.hex, for: type)
                XCTAssertEqual(verdict.stage, .near)
                XCTAssertNil(verdict.avoid)
            }
            for color in type.avoid {
                let verdict = ColorVerdict(color.hex, for: type)
                XCTAssertNotEqual(verdict.stage, .near, "\(type.rawValue): \(color.key)")
                XCTAssertEqual(verdict.avoid?.hex, color.hex)
            }
        }
    }

    /// Alltagsfarben, vor der Rechnung nach der Farbtyp-Lehre festgelegt: Was passt, darf keinen Fehlalarm geben;
    /// was nicht passt, muss auffallen.
    func testEverydayClothes() {
        struct Case { let type: SeasonType; let good: [UInt32]; let bad: [UInt32] }
        let cases = [
            Case(type: .softSummer, good: [0x5B7A99, 0xBFC3C7, 0xB88A93, 0x8A8D91, 0xA3B1A0],
                 bad: [0xFF6A13, 0xD9A022, 0xFF2D9B, 0x111111, 0xE3131B]),
            Case(type: .warmAutumn, good: [0xBF9560, 0x6B6B2B, 0xAE4A1F, 0x9A5524, 0xF2E6C9, 0xD19B2A, 0x15706F],
                 bad: [0xA5CDEF, 0xFF5FA8, 0xC4C9D0]),
            Case(type: .deepWinter, good: [0x15151A, 0xFAFAFA, 0x1E2747, 0x64142E, 0x134B3A, 0x3A3F47],
                 bad: [0xD4B88F, 0xFFC49A, 0xD19B2A]),
            Case(type: .lightSpring, good: [0xFBF1DC, 0xFBC6A0, 0xA5CDEF, 0xB0E2C8, 0xD2A876, 0xF59A86],
                 bad: [0x111111, 0x64142E, 0x4A4F57]),
            Case(type: .coolWinter, good: [0x111111, 0xFFFFFF, 0x1249B0, 0x1E2747, 0xC21E80, 0xC4204C, 0xA0A8B2],
                 bad: [0xD19B2A, 0xC19A6B, 0xFF8A1F]),
            Case(type: .softAutumn, good: [0xD6C2A2, 0xF2E9D8, 0xBF9870, 0x77784F, 0x929C7C], bad: [0x111111, 0xFF2D9B, 0x1249D0]),
            Case(type: .brightSpring, good: [0xFF7466, 0x27C9BE, 0xFFD21A, 0x1E2747, 0xEB2F3C], bad: [0x8E8070, 0xB98C8C]),
            Case(type: .lightSummer, good: [0xAFC9E3, 0xF0C0CC, 0xB0A9D4, 0xC6CAD1, 0x86A3C3], bad: [0xFF8A1F, 0x111111, 0x7A4A22])
        ]
        for item in cases {
            for color in item.good {
                let verdict = ColorVerdict(color, for: item.type)
                XCTAssertEqual(verdict.stage, .near, "Fehlalarm: \(ColorMath.hexString(color)) bei \(item.type.rawValue)")
                XCTAssertNil(verdict.avoid)
            }
            for color in item.bad {
                let verdict = ColorVerdict(color, for: item.type)
                XCTAssertTrue(verdict.stage == .far || verdict.avoid != nil,
                              "nicht erkannt: \(ColorMath.hexString(color)) bei \(item.type.rawValue)")
            }
        }
    }

    func testColourWords() {
        XCTAssertEqual(ColorMath.roughWord(0x000000), T("cw.black"))
        XCTAssertEqual(ColorMath.roughWord(0xFFFFFF), T("cw.white"))
        XCTAssertEqual(ColorMath.roughWord(0x808080), T("cw.grey"))
        XCTAssertEqual(ColorMath.roughWord(0x2060D0), T("cw.blue"))
        XCTAssertEqual(ColorMath.roughWord(0xD02020), T("cw.red"))
        // Dunkelgrüne Wolle ist nicht grau; echtes Grau und Schwarz bleiben es.
        XCTAssertEqual(ColorMath.roughWord(0x343D32), T("cw.dark", T("cw.green")))
        XCTAssertEqual(ColorMath.roughWord(0x5E5959), T("cw.grey"))
        XCTAssertEqual(ColorMath.roughWord(0x333333), T("cw.grey"))
        XCTAssertEqual(ColorMath.roughWord(0x15151A), T("cw.black"))
        // Liegt die Farbe sehr nahe an einer Palettenfarbe, gilt deren Name; sonst das grobe Farbwort.
        XCTAssertEqual(ColorMath.word(0xFFFFFF), T("c.white"))
        XCTAssertEqual(ColorMath.word(0x2060D0), T("c.cobalt"))
        XCTAssertEqual(ColorMath.word(0x808080), T("cw.grey"))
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

        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
        again.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -3, to: first.date))
        XCTAssertEqual(ColorInsights.confirmations([first, again], for: .softSummer), 1)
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
        let image = picture { context in
            uiColor(0xFF0000).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 50, height: 100))
            uiColor(0x0000FF).setFill()
            context.fill(CGRect(x: 50, y: 0, width: 50, height: 100))
        }
        let cg = try XCTUnwrap(image.cgImage)
        let left = try XCTUnwrap(ColorMath.sample(cg, at: CGPoint(x: 20, y: 50)))
        let right = try XCTUnwrap(ColorMath.sample(cg, at: CGPoint(x: 80, y: 50)))
        XCTAssertLessThan(ColorMath.distance(left.color, 0xFF0000), 3)
        XCTAssertLessThan(ColorMath.distance(right.color, 0x0000FF), 3)
        XCTAssertFalse(left.isMixed)
        XCTAssertNil(ColorMath.sample(cg, at: CGPoint(x: 500, y: 500)))
        // Auf der Kante liegen zwei Farben: Das wird gemeldet statt still gemittelt.
        XCTAssertTrue(try XCTUnwrap(ColorMath.sample(cg, at: CGPoint(x: 50, y: 50))).isMixed)
    }

    /// Der ganze Weg mit bekannten Farben: Bild → Messung → Urteil, auch mit Falten und Glanz im Stoff.
    func testMeasuresKnownClothInPicture() throws {
        let cloth: [(UInt32, SeasonType, DistanceStage)] = [
            (0x6F86A6, .softSummer, .near), (0xB7410E, .warmAutumn, .near), (0x191E4F, .deepWinter, .near), (0xFF8C00, .softSummer, .far)
        ]
        for (hex, type, stage) in cloth {
            let image = picture(width: 600, height: 800) { context in
                uiColor(0xEDEDED).setFill()
                context.fill(CGRect(x: 0, y: 0, width: 600, height: 800))
                uiColor(hex).setFill()
                context.fill(CGRect(x: 100, y: 100, width: 400, height: 600))
                // Schmale dunkle Falte und heller Glanz mitten im Messfeld
                UIColor(white: 0, alpha: 0.5).setFill()
                context.fill(CGRect(x: 296, y: 100, width: 2, height: 600))
                UIColor(white: 1, alpha: 0.5).setFill()
                context.fill(CGRect(x: 305, y: 100, width: 2, height: 600))
            }
            let sample = try XCTUnwrap(ColorMath.sample(try XCTUnwrap(image.cgImage), at: CGPoint(x: 300, y: 400)))
            XCTAssertLessThan(ColorMath.distance(sample.color, hex), 4, ColorMath.hexString(sample.color))
            XCTAssertFalse(sample.isMixed)
            XCTAssertEqual(ColorVerdict(sample.color, for: type).stage, stage)
        }
    }

    func testStripesAreReported() throws {
        let image = picture(width: 400, height: 400) { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 400))
            uiColor(0x1D2B53).setFill()
            stride(from: 0, to: 400, by: 10).forEach { context.fill(CGRect(x: 0, y: $0, width: 400, height: 5)) }
        }
        XCTAssertTrue(try XCTUnwrap(ColorMath.sample(try XCTUnwrap(image.cgImage), at: CGPoint(x: 200, y: 200))).isMixed)
    }

    /// Gelbes Ladenlicht: Mit einer weißen Stelle als Bezug kommt die echte Farbe wieder heraus.
    func testLightCorrection() {
        func underLamp(_ hex: UInt32) -> UInt32 {
            let (r, g, b) = ColorMath.rgb(hex)
            return ColorMath.hex(red: ColorMath.encoded(ColorMath.linear(r) * 0.95), green: ColorMath.encoded(ColorMath.linear(g) * 0.82),
                                 blue: ColorMath.encoded(ColorMath.linear(b) * 0.55))
        }
        for hex in [UInt32(0x6F86A6), 0xB5838D, 0x9CAF9F] {
            let seen = underLamp(hex)
            let fixed = ColorMath.balanced(seen, white: underLamp(0xFFFFFF))
            XCTAssertLessThan(ColorMath.distance(fixed, hex), ColorMath.distance(seen, hex))
            XCTAssertEqual(ColorVerdict(fixed, for: .softSummer).stage, .near, ColorMath.hexString(fixed))
        }
        XCTAssertEqual(ColorMath.balanced(0x6F86A6, white: 0xC8C8C8), 0x6F86A6)
        XCTAssertTrue(ColorMath.isUsableWhite(underLamp(0xFFFFFF)))
        XCTAssertFalse(ColorMath.isUsableWhite(0x202020))
        XCTAssertFalse(ColorMath.isUsableWhite(0xE2492F))
    }

    @MainActor
    func testExportHasHeaderAndRows() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
        // Zwei Selfies am selben Tag haben dasselbe Licht und bestätigen nichts.
        XCTAssertEqual(ColorInsights.status([second, only]), T("status.open", Certainty.medium.title))
        only.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -1, to: second.date))
        XCTAssertEqual(ColorInsights.status([second, only]), T("status.confirmed", 2, Certainty.high.title))
        let manual = TypeReading(manual: .coolWinter)
        XCTAssertEqual(ColorInsights.status([manual]), T("status.manual"))
    }

    func testScale() {
        XCTAssertLessThan(ColorInsights.scale("cool"), 0.5)
        XCTAssertGreaterThan(ColorInsights.scale("warm"), 0.5)
        XCTAssertEqual(ColorInsights.scale("neutral"), 0.5)
    }

    // MARK: Berichtigen, Leiste, Tücher, Löschen, Sprachen

    @MainActor
    func testCorrectedPictureReplacesOldEntry() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let reading = TypeReading(analysis: try demo(), photoHash: "bild+alt", imageHash: "bild")
        container.mainContext.insert(reading)
        XCTAssertTrue(ColorInsights.samePicture("bild", in: [reading]) === reading)
        XCTAssertNil(ColorInsights.samePicture("", in: [reading]))
        XCTAssertNil(ColorInsights.sameImage("bild+neu", in: [reading]))
        var other = try demo()
        other.subtype = SeasonType.softAutumn.rawValue
        reading.replace(with: other, photoHash: "bild+neu", previous: nil)
        XCTAssertEqual(reading.type, .softAutumn)
        reading.replace(with: other, photoHash: "bild+neu", previous: .softSummer)
        XCTAssertEqual(reading.type, .softSummer)
        XCTAssertTrue(reading.differs)
    }

    func testRailFillsWidth() {
        let plain = RailLayout(count: 12, width: 393).frames
        XCTAssertEqual(plain.count, 12)
        XCTAssertEqual(plain[0].lowerBound, 0)
        XCTAssertEqual(plain[11].upperBound, 393, accuracy: 0.01)
        XCTAssertEqual(plain[3].upperBound - plain[3].lowerBound, 32.75, accuracy: 0.01)
        let wide = RailLayout(count: 12, width: 393, wide: 7, wideWidth: 72).frames
        XCTAssertEqual(wide[7].upperBound - wide[7].lowerBound, 72, accuracy: 0.01)
        XCTAssertEqual(wide[11].upperBound, 393, accuracy: 0.01)
        XCTAssertTrue(RailLayout(count: 0, width: 393).frames.isEmpty)
        XCTAssertEqual(SeasonType.overview.count, 12)
        XCTAssertEqual(Set(SeasonType.overview.map(\.hex)).count, 12)
    }

    /// Drei Lagen je Bahn: Jeder Streifen hat unten ein freies Stück für seinen Namen, die hinterste reicht bis zur vollen Höhe.
    func testLayersLeaveRoomForNames() {
        let pieces = LayerLayout(count: 12, width: 393, height: 298, drops: [0: 360, 7: 360]).pieces
        XCTAssertEqual(pieces.count, 12)
        for column in 0..<4 {
            let own = pieces[(column * 3)..<(column * 3 + 3)].sorted { $0.depth < $1.depth }
            XCTAssertEqual(own.map(\.depth), [0, 1, 2])
            XCTAssertGreaterThanOrEqual(own[0].length, 60)
            XCTAssertGreaterThanOrEqual(own[1].length - own[0].length, 60)
            XCTAssertGreaterThanOrEqual(own[2].length - own[1].length, 60)
            // Rechts bündig, links schaut die hintere Lage hervor.
            XCTAssertEqual(own[0].x + own[0].width, own[2].x + own[2].width, accuracy: 0.01)
            XCTAssertGreaterThan(own[0].x, own[1].x)
            XCTAssertGreaterThan(own[1].x, own[2].x)
        }
        // Verlängerte Streifen hängen ganz hinten, sonst verdeckten sie die Namen ihrer Bahn.
        XCTAssertEqual(pieces[0].length, 360)
        XCTAssertEqual(pieces[0].depth, 2)
        XCTAssertEqual(pieces[7].depth, 2)
        XCTAssertEqual(pieces[11].length, 298, accuracy: 0.01)
        XCTAssertEqual(LayerLayout(count: 3, width: 90, height: 200, stagger: 3).pieces.count, 3)
        XCTAssertTrue(LayerLayout(count: 0, width: 393, height: 298).pieces.isEmpty)
    }

    /// Sehr große Schrift: zwei Bahnen zu sechs Lagen, jede mit gleich viel Platz für ihren Namen.
    func testRoomyLayersLeaveRoomForLargeNames() {
        let pieces = LayerLayout(count: 12, width: 393, height: 282, perColumn: 6).pieces
        XCTAssertEqual(pieces.count, 12)
        for column in 0..<2 {
            let own = pieces[(column * 6)..<(column * 6 + 6)].sorted { $0.depth < $1.depth }
            for index in 1..<6 { XCTAssertEqual(own[index].length - own[index - 1].length, 47, accuracy: 0.01) }
            XCTAssertEqual(own[5].length, 282, accuracy: 0.01)
            XCTAssertGreaterThan(own[0].width, 160)
        }
    }

    /// Ergebnis: eine eigene und eine Meide-Farbe am selben Gesicht, deutlich verschieden, und ein Satz sagt worin.
    func testFacePairShowsAVisibleDifference() {
        for type in SeasonType.allCases {
            let pair = type.facePair
            XCTAssertTrue(type.palette.contains(pair.own), type.rawValue)
            XCTAssertTrue(type.avoid.contains(pair.avoid), type.rawValue)
            // Kein Ersatzwert aus der Liste: Beide Namen stehen wirklich in Palette und Meide-Liste.
            XCTAssertNotEqual(pair.own, type.palette[0], type.rawValue)
            XCTAssertGreaterThan(ColorMath.distance(pair.own.hex, pair.avoid.hex), 15, type.rawValue)
            XCTAssertFalse(pair.text.isEmpty, type.rawValue)
            XCTAssertFalse(pair.text.contains("%"), type.rawValue)
        }
        XCTAssertEqual(SeasonType.softAutumn.facePair.avoid.key, "neonpink")
        XCTAssertEqual(ColorMath.differences(0xFF1493, 0xC07D62), ["stronger", "cooler"])
    }

    /// „Typ“: drei gleich hohe Reihen mit allen zwölf Namen; lang ist nur ein Streifen, der zu einem Teil führt.
    func testOnlyStripsWithItemsAreLong() {
        let choices: [[Int]] = [[], [0, 7], [5, 6], [11]]
        for pinned in choices {
            let drops = Dictionary(uniqueKeysWithValues: pinned.map { ($0, CGFloat(340)) })
            let pieces = LayerLayout(count: 12, width: 393, height: 282, drops: drops, isEven: true).pieces
            XCTAssertEqual(pieces.count, 12)
            for (index, piece) in pieces.enumerated() {
                XCTAssertEqual(piece.width, 98.25, accuracy: 0.01)
                if pinned.contains(index) {
                    XCTAssertEqual(piece.length, 340)
                    // Das Foto liegt in derselben Hälfte wie sein Streifen.
                    XCTAssertEqual(piece.x < 196, index < 6)
                } else {
                    XCTAssertLessThanOrEqual(piece.length, 282.01)
                }
            }
            for column in 0..<4 {
                let own = pieces[(column * 3)..<(column * 3 + 3)].sorted { $0.depth < $1.depth }
                XCTAssertEqual(own[0].length, 94, accuracy: 0.01)
                XCTAssertGreaterThanOrEqual(own[1].length - own[0].length, 93)
                XCTAssertGreaterThanOrEqual(own[2].length - own[1].length, 93)
            }
        }
    }

    /// Prüfen: Auch bei „passt“ steht da, wie nah die Farbe wirklich ist.
    func testCloseColoursSayHowClose() {
        XCTAssertEqual(ColorVerdict(0xD8C3A0, for: .softAutumn).closeText, T("near.very", T("c.sand")))
        let lighter = ColorVerdict(0xE4D0AE, for: .softAutumn)
        XCTAssertEqual(lighter.stage, .near)
        XCTAssertEqual(lighter.nearest.key, "sand")
        XCTAssertEqual(lighter.closeText, T("near.bit", T("diff.lighter"), T("c.sand")))
    }

    /// Jede Haarfarbe hat ihr eigenes Bild.
    func testEveryHairColourHasAPicture() {
        for hair in HairHint.allCases { XCTAssertNotNil(UIImage(named: hair.picture), hair.rawValue) }
    }

    /// Das letzte Selfie liegt nur im Arbeitsspeicher und verschwindet mit „Löschen“.
    @MainActor
    func testLatestSelfieIsForgotten() {
        SelfieMemory.shared.remember(picture(width: 60, height: 80) { _ in })
        XCTAssertNotNil(SelfieMemory.shared.data)
        SelfieMemory.shared.forget()
        XCTAssertNil(SelfieMemory.shared.data)
    }

    /// Ohne Geburtsjahr beginnt der Fragebogen immer bei der Altersfrage.
    func testQuestionsNeverSkipBirthYear() {
        XCTAssertEqual(SeasonQuestions.start(answers: OnboardingAnswers(), saved: 3, shot: 0, count: 5), 0)
        let known = OnboardingAnswers(values: ["birth": "1990"])
        XCTAssertEqual(SeasonQuestions.start(answers: known, saved: 3, shot: 0, count: 5), 3)
        XCTAssertEqual(SeasonQuestions.start(answers: known, saved: 9, shot: 0, count: 5), 4)
        XCTAssertEqual(AppRecipe.questions.first?.id, "birth")
        XCTAssertEqual(AppRecipe.questions[1].id, "hair")
    }

    /// Die Beispielbilder füllen jede Fläche; Gesicht und Tuch sind immer zu sehen.
    func testSampleFacesFitEveryStage() {
        let sizes = [CGSize(width: 393, height: 394), CGSize(width: 393, height: 440), CGSize(width: 195, height: 490),
                     CGSize(width: 168, height: 240), CGSize(width: 94, height: 170), CGSize(width: 94, height: 110)]
        for person in SamplePerson.allCases {
            for size in sizes {
                let frame = DrapeLayout.sample(person, view: size).imageFrame
                XCTAssertEqual(frame.width / frame.height, 2.0 / 3.0, accuracy: 0.001)
                XCTAssertLessThanOrEqual(frame.minX, 0.01)
                XCTAssertLessThanOrEqual(frame.minY, 0.01)
                XCTAssertGreaterThanOrEqual(frame.maxX, size.width - 0.01)
                XCTAssertGreaterThanOrEqual(frame.maxY, size.height - 0.01)
                let brows = frame.minY + (person.face.chin.y - person.face.height) * frame.height
                XCTAssertGreaterThan(brows, 0, "\(person) \(size)")
                XCTAssertLessThan(frame.minY + person.collar * frame.height, size.height * 0.86, "\(person) \(size)")
            }
        }
        // Auf Ergebnis und Anprobe ist der ganze Kopf mit Haar zu sehen (Scheitel bei 0,20 der Bildhöhe), auch niedrig und breit bei großer
        // Schrift. Dort darf das Bild schmaler sein als die Fläche; der angesetzte Rand zeigt nur Hintergrund (Pullover ab 3 Prozent).
        for height in [300.0, 319, 340, 350, 365, 394, 400, 440] {
            let frame = DrapeLayout.sample(.one, view: CGSize(width: 393, height: height)).imageFrame
            XCTAssertEqual(frame.width / frame.height, 2.0 / 3.0, accuracy: 0.001)
            XCTAssertGreaterThan(frame.minY + 0.20 * frame.height, 8, "\(height)")
            XCTAssertLessThanOrEqual(frame.minY, 0.01)
            XCTAssertGreaterThanOrEqual(frame.maxY, height - 0.01)
            XCTAssertLessThan(frame.minY + SamplePerson.one.collar * frame.height, height * 0.86, "\(height)")
            XCTAssertLessThan(max(frame.minX, 393 - frame.maxX), frame.width * 8 * 0.03, "\(height)")
        }
        // Tücher-Test: Das Gesicht ist deutlich größer als sonst in dieser Fläche, der Scheitel bleibt ganz.
        for view in [CGSize(width: 194, height: 432), CGSize(width: 200, height: 462)] {
            let usual = DrapeLayout.sample(.one, view: view).imageFrame, large = DrapeLayout.sample(.one, view: view, headroom: 12).imageFrame
            XCTAssertGreaterThan(large.height, usual.height * 1.15)
            XCTAssertGreaterThan(large.minY + 0.195 * large.height, 8)
            XCTAssertLessThan(large.minY + 0.195 * large.height, 20)
            XCTAssertLessThanOrEqual(large.minX, 0.01)
            XCTAssertGreaterThanOrEqual(large.maxX, view.width - 0.01)
            XCTAssertGreaterThanOrEqual(large.maxY, view.height - 0.01)
        }
        XCTAssertEqual(Set(SampleFaces.row).count, 4)
        XCTAssertEqual(SampleFaces.types.map(\.season), Season.allCases)
    }

    /// Schieber im Ergebnis: Er bleibt greifbar, Antippen und VoiceOver erreichen jede Farbe allein und wieder beide.
    func testSliderReachesBothColours() {
        XCTAssertEqual(ClothSplit.clamped(-1), ClothSplit.least)
        XCTAssertEqual(ClothSplit.clamped(2), ClothSplit.most)
        XCTAssertEqual(ClothSplit.step(from: 0.5, more: true), ClothSplit.most)
        XCTAssertEqual(ClothSplit.step(from: ClothSplit.most, more: true), ClothSplit.most)
        XCTAssertEqual(ClothSplit.step(from: ClothSplit.most, more: false), 0.5)
        XCTAssertEqual(ClothSplit.step(from: 0.5, more: false), ClothSplit.least)
        XCTAssertEqual(ClothSplit.tapped(at: 0.2, split: 0.5), ClothSplit.most)
        XCTAssertEqual(ClothSplit.tapped(at: 0.8, split: 0.5), ClothSplit.least)
        XCTAssertEqual(ClothSplit.tapped(at: 0.2, split: ClothSplit.most), 0.5)
        // Anfassen allein bewegt nichts, Ziehen verschiebt um genau den Weg des Fingers.
        XCTAssertEqual(ClothSplit.dragged(from: 0.5, by: 0, width: 400), 0.5)
        XCTAssertEqual(ClothSplit.dragged(from: 0.5, by: 100, width: 400), 0.75)
        XCTAssertEqual(ClothSplit.dragged(from: 0.5, by: 900, width: 400), ClothSplit.most)
        XCTAssertTrue(ClothSplit.isAcross(CGSize(width: -6, height: 3)))
        XCTAssertFalse(ClothSplit.isAcross(CGSize(width: 2, height: -6)))
        XCTAssertEqual(ClothSplit.start(1, of: 2, split: nil, width: 200), 100)
        XCTAssertEqual(ClothSplit.start(1, of: 2, split: 0.25, width: 200), 50)
        XCTAssertEqual(ClothSplit.start(0, of: 2, split: 0.25, width: 200), 0)
    }

    /// Das Tuch deckt weder Kinn noch Gesicht, aber alles unter dem Halsausschnitt.
    func testClothMaskLeavesTheFaceFree() throws {
        for person in SamplePerson.allCases {
            let photo = try XCTUnwrap(UIImage(named: person.photo))
            XCTAssertEqual(photo.size.width / photo.size.height, 2.0 / 3.0, accuracy: 0.005)
            XCTAssertNotNil(UIImage(named: person.folds))
            let mask = try XCTUnwrap(UIImage(named: person.cloth))
            // Auf Schwarz gezeichnet: weiß = Tuch.
            let flat = picture(width: 200, height: 300) { context in
                UIColor.black.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 200, height: 300))
                // Nur die Deckkraft zählt, nicht die Farbe der Datei.
                mask.withTintColor(.white, renderingMode: .alwaysOriginal).draw(in: CGRect(x: 0, y: 0, width: 200, height: 300))
            }
            let image = try XCTUnwrap(flat.cgImage)
            func cover(_ y: CGFloat) throws -> Double {
                let sample = try XCTUnwrap(ColorMath.sample(image, at: CGPoint(x: person.face.chin.x * 200, y: y * 300), radius: 2))
                return ColorMath.luminance(sample.color)
            }
            XCTAssertLessThan(try cover(person.face.chin.y), 0.02, person.photo)
            XCTAssertLessThan(try cover(person.face.chin.y - person.face.height / 2), 0.02, person.photo)
            XCTAssertGreaterThan(try cover(person.collar + 0.03), 0.98, person.photo)
            XCTAssertGreaterThan(try cover(0.97), 0.98, person.photo)
        }
    }

    func testFirstSentenceIsNeverCut() {
        XCTAssertEqual(ColorInsights.firstSentence("Haut und Haar sind kühl und weich. Rauchige Farben passen."), "Haut und Haar sind kühl und weich.")
        XCTAssertEqual(ColorInsights.firstSentence("Kühl. Rauchige Farben passen gut dazu."), "Kühl. Rauchige Farben passen gut dazu.")
        XCTAssertEqual(ColorInsights.firstSentence(""), "")
    }

    /// Die Leiste zeigt genau die Farben der Palette, nur anders geordnet, und jede Jahreszeit drei Kurznamen.
    func testRailOrderKeepsPalette() {
        for type in SeasonType.allCases {
            XCTAssertEqual(type.railOrder.count, 12, type.rawValue)
            XCTAssertEqual(Set(type.railOrder), Set(type.palette), type.rawValue)
        }
        XCTAssertEqual(SeasonType.softSummer.railOrder.map(\.key).prefix(3), ["mist", "pearlrose", "oldrose"])
        for season in Season.allCases {
            XCTAssertEqual(season.words.count, 3)
            for word in season.words { XCTAssertNotEqual(word.name, "c.\(word.key)") }
        }
    }

    func testPinnedPhotosNeverOverlap() {
        // Beispiel aus dem Entwurf: Nebelweiß, Schiefer und Taubenblau (Nachbarn).
        let tops = PinLayout.tops(rows: [0, 6, 7], rowHeight: 40, photo: 62, gap: 8, total: 480)
        XCTAssertEqual(tops, [0, 214, 284])
        XCTAssertEqual(PinLayout.tops(rows: [11], rowHeight: 40, photo: 62, gap: 8, total: 480), [418])
        XCTAssertTrue(PinLayout.tops(rows: [], rowHeight: 40, photo: 62, gap: 8, total: 480).isEmpty)
        let rows = PinLayout.fitting(Array(0..<12), rowHeight: 40, photo: 62, gap: 8, total: 480)
        XCTAssertGreaterThanOrEqual(rows.count, 4)
        let places = PinLayout.tops(rows: rows, rowHeight: 40, photo: 62, gap: 8, total: 480)
        for (first, second) in zip(places, places.dropFirst()) { XCTAssertGreaterThanOrEqual(second - first, 69.9) }
        XCTAssertGreaterThanOrEqual(places.first ?? -1, 0)
        XCTAssertLessThanOrEqual((places.last ?? 999) + 62, 480.1)
        // Das wichtigste Teil (zuerst genannt) ist immer dabei.
        XCTAssertEqual(PinLayout.fitting([5, 6, 7, 8], rowHeight: 40, photo: 62, gap: 8, total: 480).contains(5), true)
    }

    /// Die gemessene Stelle bleibt neben dem Streifen sichtbar, und das Foto füllt die Fläche weiter ganz.
    func testMeasuredSpotStaysBesideStrip() {
        let view = CGSize(width: 393, height: 425)
        let strip: ClosedRange<CGFloat> = 204...276
        for x in stride(from: CGFloat(0.05), through: 0.95, by: 0.1) {
            for y in [CGFloat(0.05), 0.5, 0.95] {
                let place = CGPoint(x: x, y: y)
                let layout = CheckLayout(image: CGSize(width: 1050, height: 1400), view: view, spot: place, strip: strip)
                XCTAssertLessThanOrEqual(layout.imageFrame.minX, 0.01)
                XCTAssertLessThanOrEqual(layout.imageFrame.minY, 0.01)
                XCTAssertGreaterThanOrEqual(layout.imageFrame.maxX, view.width - 0.01)
                XCTAssertGreaterThanOrEqual(layout.imageFrame.maxY, view.height - 0.01)
                XCTAssertFalse(strip.contains(layout.spot.x), "\(x)/\(y)")
                let back = layout.place(at: layout.spot)
                XCTAssertEqual(back.x, x, accuracy: 0.001)
                XCTAssertEqual(back.y, y, accuracy: 0.001)
            }
        }
        // Der breite Streifen der Prüfseite in der Mitte, dort wo zuerst gemessen wird.
        let wide = RailLayout(count: 12, width: 393, wide: 6, wideWidth: 96).frames[6]
        let middle = CheckLayout(image: CGSize(width: 1050, height: 1400), view: view, spot: CGPoint(x: 0.5, y: 0.5), strip: wide)
        XCTAssertFalse(wide.contains(middle.spot.x))
        XCTAssertGreaterThanOrEqual(middle.imageFrame.maxX, view.width - 0.01)
        // Ohne Streifen und außerhalb davon bleibt das Foto, wie es ist.
        let free = CheckLayout(image: CGSize(width: 500, height: 579), view: view, spot: CGPoint(x: 0.42, y: 0.45), strip: strip)
        XCTAssertEqual(free.imageFrame.width, 393, accuracy: 0.01)
        XCTAssertEqual(CheckLayout(image: .zero, view: view, spot: .zero, strip: nil).imageFrame.size, view)
    }

    @MainActor
    func testItemsHangAtTheirColour() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        // Jeans, Bluse, Stoffhose, schwarzes Kleid und ein zweites, älteres taubenblaues Teil.
        let items = [UInt32(0x60829E), 0xE8EAF6, 0x5E5959, 0x000000, 0x6F86A6].map { CheckedItem(color: $0, thumbnail: nil) }
        items.forEach { container.mainContext.insert($0) }
        let type = SeasonType.softSummer
        XCTAssertEqual(PinnedItems.fitting(items, type: type).count, 3)
        let pair = PinnedItems.pair(items, type: type)
        XCTAssertEqual(pair.map(\.verdict.nearest.key), ["mist", "dove"])
        XCTAssertTrue(pair[1].item === items[0], "Das neueste Teil je Farbe")
        let newest = PinnedItems.newestPerColor(items, type: type)
        XCTAssertEqual(newest.map(\.verdict.nearest.key), ["dove", "mist", "slate"])
        XCTAssertEqual(newest.last?.verdict.stage, .medium)
        XCTAssertEqual(PinnedItems.nearAvoided(items, type: type)?.color.key, "black")
        XCTAssertEqual(PinnedItems.nearAvoided(items, type: type)?.index, 3)
        XCTAssertNil(PinnedItems.nearAvoided([items[0]], type: type))
        XCTAssertTrue(PinnedItems.pair([], type: type).isEmpty)
        // Liegen beide Teile in derselben Hälfte, hängt nur das neueste.
        XCTAssertEqual(PinnedItems.pair([items[0], CheckedItem(color: 0x9CAF9F, thumbnail: nil)], type: type).count, 1)
    }

    /// Zwei bestätigte Tage: Ein Satz sagt, was für „hoch“ fehlt; „mittel“ steht nicht neben „bestätigt“.
    @MainActor
    func testTwoDaysSayWhatIsMissing() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var other = try demo()
        other.subtype = SeasonType.softAutumn.rawValue
        var readings: [TypeReading] = []
        for (index, back) in [0, 2, 6].enumerated() {
            let reading = TypeReading(analysis: index == 1 ? other : try demo(), photoHash: "\(index)")
            reading.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -back, to: .now))
            if index == 1 { reading.chosenRaw = SeasonType.softSummer.rawValue }
            container.mainContext.insert(reading)
            readings.append(reading)
        }
        XCTAssertTrue(ColorInsights.needsOneMoreDay(readings))
        XCTAssertEqual(ColorInsights.shortStatus(readings), T("line.confirmed", 2))
        XCTAssertEqual(ColorInsights.status(readings), T("line.confirmed", 2) + ". " + T("reading.next.sure"))
        let days = DayStrips.days(from: readings)
        XCTAssertEqual(days.map(\.differs), [false, true, false])
        XCTAssertEqual(days.map(\.type), [.softSummer, .softAutumn, .softSummer])
        XCTAssertEqual(days.map(\.date), days.map(\.date).sorted())
        // Ein dritter passender Tag macht die Sicherheit hoch.
        let third = TypeReading(analysis: try demo(), photoHash: "neu")
        third.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 1, to: .now))
        container.mainContext.insert(third)
        XCTAssertFalse(ColorInsights.needsOneMoreDay([third] + readings))
        XCTAssertEqual(ColorInsights.status([third] + readings), T("status.confirmed", 3, Certainty.high.title))
        XCTAssertEqual(DayStrips.days(from: [third] + readings).count, 3)
        XCTAssertTrue(DayStrips.days(from: [TypeReading(manual: .softSummer)]).isEmpty)
        XCTAssertFalse(ColorInsights.needsOneMoreDay([]))
    }

    /// Lange Wörter werden kleiner statt mitten geteilt.
    func testLongWordsShrink() throws {
        let long = "Mitternachtsblau"
        let size = Face.size(15, fitting: long, in: 78, weight: .regular)
        XCTAssertLessThan(size, 15)
        let font = try XCTUnwrap(UIFont(name: Face.regular, size: size))
        XCTAssertLessThanOrEqual((long as NSString).size(withAttributes: [.font: font]).width, 78)
        XCTAssertEqual(Face.size(15, fitting: "zu dir", in: 78), 15)
    }

    /// Das Vorschaubild zeigt nur die nahe Umgebung der gemessenen Stelle.
    func testThumbnailIsTight() throws {
        let image = picture(width: 400, height: 400) { context in
            uiColor(0xFF0000).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 400))
            uiColor(0x0000FF).setFill()
            context.fill(CGRect(x: 120, y: 120, width: 160, height: 160))
        }
        let data = try XCTUnwrap(ImageTools.thumbnail(try XCTUnwrap(image.cgImage), around: CGPoint(x: 200, y: 200)))
        let small = try XCTUnwrap(UIImage(data: data)?.cgImage)
        XCTAssertEqual(small.width, 140)
        // Neue Gestaltung: fast das ganze Foto, damit man das Teil erkennt.
        let wide = try XCTUnwrap(ImageTools.thumbnail(try XCTUnwrap(image.cgImage), around: CGPoint(x: 200, y: 200), share: ImageTools.wideShare))
        XCTAssertGreaterThan(try XCTUnwrap(UIImage(data: wide)?.cgImage).width, small.width)
        let corner = try XCTUnwrap(ColorMath.sample(small, at: CGPoint(x: 8, y: 8)))
        XCTAssertLessThan(ColorMath.distance(corner.color, 0x0000FF), 6)
    }

    /// Die mitgelieferten Beispielfotos ergeben mit der echten Messung das gezeigte Urteil.
    func testSamplePhotosMatchTheirColours() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "beispiel-pruefen", withExtension: "jpg"))
        let image = ImageTools.upright(try XCTUnwrap(UIImage(contentsOfFile: url.path)), maxSide: 1400)
        let cg = try XCTUnwrap(image.cgImage)
        let spot = CGPoint(x: 0.5 * CGFloat(cg.width), y: 0.72 * CGFloat(cg.height))
        let verdict = ColorVerdict(try XCTUnwrap(ColorMath.sample(cg, at: spot)).color, for: .softAutumn)
        XCTAssertEqual(verdict.nearest.key, "sand")
        XCTAssertEqual(verdict.stage, .near)
        for name in ["strick", "pullover", "mantel", "jeans", "tuch"] {
            XCTAssertNotNil(Bundle.main.url(forResource: "beispiel-\(name)", withExtension: "jpg"), name)
        }
        // Das pinke Halstuch liegt an der Meide-Farbe Neonpink, nicht an einer Palettenfarbe.
        let scarfFile = try XCTUnwrap(Bundle.main.url(forResource: "beispiel-tuch", withExtension: "jpg"))
        let scarf = try XCTUnwrap(UIImage(contentsOfFile: scarfFile.path)?.cgImage)
        let measured = try XCTUnwrap(ColorMath.sample(scarf, at: CGPoint(x: 0.55 * CGFloat(scarf.width), y: 0.62 * CGFloat(scarf.height))))
        XCTAssertEqual(ColorVerdict(measured.color, for: .softAutumn).avoid?.key, "neonpink")
        XCTAssertNotNil(UIImage(named: "stoff"))
        // Mantel passt zu Moosgrün, die Jeans liegt knapp neben Petrol.
        let samples: [(name: String, spot: CGPoint, key: String, stage: DistanceStage)] = [
            (name: "pullover", spot: CGPoint(x: 0.7, y: 0.7), key: "sand", stage: .near),
            (name: "mantel", spot: CGPoint(x: 0.7, y: 0.7), key: "moss", stage: .near),
            (name: "jeans", spot: CGPoint(x: 0.7, y: 0.85), key: "petrol", stage: .medium)
        ]
        for sample in samples {
            let file = try XCTUnwrap(Bundle.main.url(forResource: "beispiel-\(sample.name)", withExtension: "jpg"))
            let picture = try XCTUnwrap(UIImage(contentsOfFile: file.path)?.cgImage)
            let point = CGPoint(x: sample.spot.x * CGFloat(picture.width), y: sample.spot.y * CGFloat(picture.height))
            let result = ColorVerdict(try XCTUnwrap(ColorMath.sample(picture, at: point)).color, for: .softAutumn)
            XCTAssertEqual(result.nearest.key, sample.key)
            XCTAssertEqual(result.stage, sample.stage, sample.name)
        }
    }

    func testDrapeSitsUnderChin() {
        let view = CGSize(width: 390, height: 480)
        let face = FaceSpot(chin: CGPoint(x: 0.5, y: 0.55), height: 0.25)
        let layout = DrapeLayout(image: CGSize(width: 1050, height: 1400), view: view, face: face)
        let chin = layout.imageFrame.minY + 0.55 * layout.imageFrame.height
        XCTAssertGreaterThan(layout.clothTop, chin)
        XCTAssertLessThan(layout.clothTop, chin + 20)
        XCTAssertLessThan(layout.clothTop, view.height * 0.8)
        // Das Foto füllt die Breite, links und rechts bleibt nichts frei.
        XCTAssertLessThanOrEqual(layout.imageFrame.minX, 0.5)
        XCTAssertGreaterThanOrEqual(layout.imageFrame.maxX, view.width - 0.5)
        // Ohne Gesicht liegt das Tuch fest im unteren Teil.
        XCTAssertEqual(DrapeLayout(image: CGSize(width: 1050, height: 1400), view: view, face: nil).clothTop, 480 * DrapeLayout.fallbackTop, accuracy: 0.5)
        XCTAssertEqual(DrapeLayout(image: .zero, view: view, face: nil).imageFrame.size, view)
    }

    /// Tücherprobe: Ein Farbwechsel im Tuch lässt jeden Bildpunkt im Gesicht gleich.
    @MainActor
    func testClothColorNeverChangesFacePixels() throws {
        let view = CGSize(width: 390, height: 480)
        let spot = FaceSpot(chin: CGPoint(x: 0.5, y: 0.55), height: 0.25)
        let photo = picture(width: 600, height: 800) { context in
            for row in 0..<80 {
                UIColor(white: CGFloat(row) / 80, alpha: 1).setFill()
                context.fill(CGRect(x: 0, y: row * 10, width: 600, height: 10))
            }
        }
        let frame = DrapeLayout(image: photo.size, view: view, face: spot).imageFrame
        let chin = CGPoint(x: frame.minX + spot.chin.x * frame.width, y: frame.minY + spot.chin.y * frame.height)
        let height = spot.height * frame.height
        let face = CGRect(x: chin.x - height * 0.3, y: chin.y - height, width: height * 0.6, height: height - 6).integral
        let cloth = CGRect(x: 20, y: view.height - 30, width: 10, height: 10)

        func pixels(_ color: UInt32, other: UInt32?, split: CGFloat?, in area: CGRect) throws -> [UInt8] {
            let stage = DrapeStage(photo: photo, face: spot, size: view, color: color, other: other, split: split, label: "")
            let renderer = ImageRenderer(content: stage)
            renderer.scale = 1
            let image = try XCTUnwrap(renderer.cgImage?.cropping(to: area))
            var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
            let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
                guard let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                                              bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
                context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                return true
            }
            XCTAssertTrue(drawn)
            return bytes
        }

        let red = try pixels(0x8B2E2E, other: nil, split: nil, in: face)
        XCTAssertEqual(try pixels(0x2E5D8B, other: nil, split: nil, in: face), red)
        XCTAssertEqual(try pixels(0x2E5D8B, other: 0xD9B44A, split: 0.3, in: face), red)
        XCTAssertNotEqual(try pixels(0x8B2E2E, other: nil, split: nil, in: cloth), try pixels(0x2E5D8B, other: nil, split: nil, in: cloth))
    }

    func testSwipePutsNextColorBeside() {
        let colors = SeasonType.softSummer.palette
        XCTAssertEqual(ClothSplit.partner(of: colors[0], in: colors), colors[1])
        XCTAssertEqual(ClothSplit.partner(of: colors[colors.count - 1], in: colors), colors[0])
        XCTAssertEqual(ClothSplit.partner(of: NamedColor("fremd", 0x123456), in: colors), colors[0])
        XCTAssertEqual(ClothSplit.partner(of: colors[0], in: [colors[0]]), colors[0])
    }

    func testNoFaceInPlainPicture() async {
        let plain = picture(width: 300, height: 300) { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 300))
        }
        let found = await FaceFinder.find(in: plain)
        XCTAssertNil(found)
    }

    func testFavorites() {
        let color = SeasonType.softSummer.palette[5]
        let one = FavoriteColors.toggled(color, in: "")
        XCTAssertTrue(FavoriteColors.contains(color, in: one))
        let two = FavoriteColors.toggled(SeasonType.softSummer.palette[6], in: one)
        XCTAssertTrue(FavoriteColors.contains(color, in: two))
        XCTAssertFalse(FavoriteColors.contains(color, in: FavoriteColors.toggled(color, in: two)))
    }

    @MainActor
    func testDeleteAllRemovesEverything() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let reading = TypeReading(analysis: try demo(), photoHash: "a")
        reading.photo = Data([1, 2, 3])
        context.insert(reading)
        context.insert(CheckedItem(color: 0x6F86A6, thumbnail: Data([1])))
        try context.save()
        LocalData.keys.forEach { UserDefaults.standard.set("x", forKey: $0) }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("Farbsaison.csv")
        try Data([1]).write(to: file)
        LocalData.deleteAll(context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<TypeReading>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CheckedItem>()), 0)
        LocalData.keys.forEach { XCTAssertNil(UserDefaults.standard.object(forKey: $0), $0) }
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    func testCheckedItemKeepsColour() {
        XCTAssertEqual(CheckedItem(color: 0xFFFFFF, thumbnail: nil).color, 0xFFFFFF)
        XCTAssertEqual(CheckedItem(color: 0x6F86A6, thumbnail: nil).color, 0x6F86A6)
    }

    /// Alle zusammengesetzten Schlüssel gibt es in allen acht Sprachen, und die Sprachwahl wirkt sofort.
    func testAllLanguagesAreComplete() {
        let old = UserDefaults.standard.string(forKey: SeasonLanguage.key)
        defer {
            if let old { UserDefaults.standard.set(old, forKey: SeasonLanguage.key) } else { UserDefaults.standard.removeObject(forKey: SeasonLanguage.key) }
        }
        var keys: [String] = []
        for type in SeasonType.allCases {
            keys.append(contentsOf: ["type.\(type.rawValue)", "type.\(type.rawValue).short", "c.\(type.rawValue)", "c.\(type.rawValue).word"])
            for color in type.palette + type.avoid { keys.append("c.\(color.key)") }
        }
        for season in Season.allCases {
            for part in ["", ".rules", ".hair", ".makeup", ".metal"] { keys.append("season.\(season.rawValue)\(part)") }
        }
        for tab in SeasonTab.allCases { keys.append("tab.\(tab.rawValue)") }
        for stage in DistanceStage.allCases { keys.append("distance.\(stage.rawValue)") }
        for badge in AppRecipe.badges { keys.append("badge.\(badge.id).d") }
        for word in ["lighter", "darker", "stronger", "softer", "warmer", "cooler", "one", "two"] { keys.append("diff.\(word)") }
        for step in ["confirm", "drape", "colors"] { keys.append(contentsOf: ["next.\(step)", "next.\(step).d"]) }
        for value in ["good", "ok", "poor"] { keys.append("lighting.\(value)") }
        for value in ["gold", "silver", "both"] { keys.append("metal.\(value)") }
        for index in 1...4 { keys.append(contentsOf: ["light.\(index)", "light.\(index).d"]) }
        for problem in ["camera.denied", "photo.failed"] { keys.append(contentsOf: ["\(problem).title", "\(problem).text"]) }
        for index in 1...3 { keys.append(contentsOf: ["plan.step.\(index)", "plan.step.\(index).d"]) }
        var titles = Set<String>()
        for option in SeasonLanguage.options {
            UserDefaults.standard.set(option.id, forKey: SeasonLanguage.key)
            XCTAssertEqual(SeasonLanguage.effective, option.id)
            for key in keys {
                XCTAssertNotEqual(SeasonLanguage.bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(option.id): \(key)")
            }
            XCTAssertNotNil(SeasonLanguage.coreBundle, option.id)
            titles.insert(T("intro.title"))
            // Reihenfolge der Platzhalter: Name der Farbe steht immer im Satz.
            XCTAssertTrue(ColorVerdict(0xFF4A05, for: .softSummer).differenceText?.contains(ColorVerdict(0xFF4A05, for: .softSummer).nearest.name) ?? false)
            XCTAssertFalse(T("status.confirmed", 2, "x").contains("%"))
        }
        XCTAssertEqual(titles.count, 8)
    }

    func testEnglishTypeNamesAreReplaced() {
        XCTAssertEqual(SeasonType.localized("Das spricht für Soft Summer."), "Das spricht für \(SeasonType.softSummer.title).")
    }

    // MARK: Musterbuch, Tücher-Test, Löschen, Sprache

    func testSwatchStaysInItsFrame() {
        let rect = CGRect(x: 0, y: 0, width: 50, height: 100)
        let box = SwatchShape().path(in: rect).boundingRect
        XCTAssertEqual(box.minX, 0, accuracy: 0.5)
        XCTAssertEqual(box.maxX, 50, accuracy: 0.5)
        XCTAssertEqual(box.minY, 0, accuracy: 0.5)
        XCTAssertEqual(box.maxY, 100, accuracy: 0.5)
        let band = SwatchShape(cut: .trailing).path(in: CGRect(x: 0, y: 0, width: 188, height: 40)).boundingRect
        XCTAssertEqual(band.maxX, 188, accuracy: 0.5)
        XCTAssertEqual(band.height, 40, accuracy: 0.5)
    }

    /// Ein Paar darf sich nur in der gefragten Eigenschaft deutlich unterscheiden, sonst misst der Test etwas anderes.
    func testClothPairsDifferInOneProperty() {
        XCTAssertEqual(DrapeTest.pairs.count, 9)
        for axis in ColorAxis.allCases { XCTAssertEqual(DrapeTest.pairs.filter { $0.axis == axis }.count, 3) }
        for pair in DrapeTest.pairs {
            let plus = ColorMath.lab(pair.plus), minus = ColorMath.lab(pair.minus)
            let name = ColorMath.hexString(pair.plus)
            switch pair.axis {
            case .warmth:
                XCTAssertGreaterThan(plus.b - minus.b, 20, name)
                XCTAssertLessThan(abs(plus.l - minus.l), 7, name)
                XCTAssertLessThan(abs(plus.chroma - minus.chroma), 12, name)
            case .depth:
                XCTAssertGreaterThan(plus.l - minus.l, 40, name)
                XCTAssertLessThan(abs(plus.b - minus.b), 9, name)
            case .chroma:
                XCTAssertGreaterThan(plus.chroma - minus.chroma, 20, name)
                XCTAssertLessThan(abs(plus.l - minus.l), 5, name)
            }
        }
    }

    /// Wer immer nach demselben Muster wählt, bekommt genau den Typ, dessen Eigenschaften er bevorzugt.
    func testDrapeTestFindsType() {
        func run(_ wish: [ColorAxis: Bool?]) -> DrapeTestResult {
            var test = DrapeTest()
            while let pair = test.current {
                if let wanted = wish[pair.axis] ?? nil {
                    test.answer(wanted == pair.plusFirst ? 0 : 1)
                } else {
                    test.answer(nil)
                }
            }
            XCTAssertTrue(test.isDone)
            return test.result()
        }
        let soft = run([.warmth: false, .chroma: false])
        XCTAssertEqual(soft.warmth, -3)
        XCTAssertEqual(soft.chroma, -3)
        XCTAssertEqual(soft.depth, 0)
        XCTAssertTrue(soft.types.allSatisfy { $0.season == .summer })
        XCTAssertFalse(soft.types.isEmpty)
        // Nur „hell“ entschieden: warm und kühl liegen gleichauf, beide werden genannt.
        XCTAssertEqual(Set(run([.depth: true]).types), [.lightSpring, .lightSummer])
        XCTAssertTrue(run([:]).types.isEmpty)
        XCTAssertEqual(DrapeTestResult(date: .now, warmth: -1, depth: 0, chroma: -3).types, [.softSummer])
        XCTAssertEqual(DrapeTestResult(date: .now, warmth: 1, depth: -3, chroma: 0).types, [.deepAutumn])
        XCTAssertEqual(DrapeTestResult(date: .now, warmth: 1, depth: 0, chroma: 3).types, [.brightSpring])
    }

    /// Jeder der zwölf Typen ist erreichbar.
    func testDrapeTestReachesEveryType() {
        var found = Set<SeasonType>()
        for warmth in -3...3 {
            for depth in -3...3 {
                for chroma in -3...3 {
                    let types = DrapeTestResult(date: .now, warmth: warmth, depth: depth, chroma: chroma).types
                    XCTAssertLessThanOrEqual(types.count, 2)
                    if types.count == 1 { found.insert(types[0]) }
                }
            }
        }
        XCTAssertEqual(found.count, 12)
    }

    func testDrapeTestGoesBackAndSaves() throws {
        var test = DrapeTest()
        test.back()
        XCTAssertEqual(test.index, 0)
        test.answer(0)
        test.answer(nil)
        test.back()
        XCTAssertEqual(test.index, 1)
        XCTAssertEqual(test.score(.warmth), 1)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "farbsaison.tests"))
        defer { defaults.removePersistentDomain(forName: "farbsaison.tests") }
        XCTAssertNil(DrapeTestResult.load(defaults))
        let result = DrapeTestResult(date: Date(timeIntervalSince1970: 1_000), warmth: 1, depth: -2, chroma: 0)
        result.save(defaults)
        XCTAssertEqual(DrapeTestResult.load(defaults), result)
    }

    @MainActor
    func testDeletingEntryKeepsTypeAndPhoto() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let old = TypeReading(analysis: try demo(), photoHash: "a")
        old.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -3, to: .now))
        let new = TypeReading(manual: .deepWinter)
        new.photo = Data([1])
        [old, new].forEach { container.mainContext.insert($0) }
        ColorInsights.prepareDeletion(of: new, in: [new, old])
        XCTAssertEqual(old.type, .deepWinter)
        XCTAssertEqual(old.detected, .softSummer)
        XCTAssertEqual(old.photo, Data([1]))
        XCTAssertNil(new.photo)
        // Ein älterer Eintrag ändert am gültigen Typ nichts.
        ColorInsights.prepareDeletion(of: old, in: [new, old])
        XCTAssertEqual(new.type, .deepWinter)
    }

    /// Selbst gewählt, aber zwei Selfies zeigen denselben Typ: Dann ist er bestätigt und nicht „nur gewählt“.
    @MainActor
    func testChosenTypeBackedBySelfiesIsConfirmed() throws {
        let container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let first = TypeReading(analysis: try demo(), photoHash: "a")
        let second = TypeReading(analysis: try demo(), photoHash: "b")
        first.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -4, to: .now))
        second.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -2, to: .now))
        let manual = TypeReading(manual: .softSummer)
        [first, second, manual].forEach { container.mainContext.insert($0) }
        XCTAssertFalse(ColorInsights.isOnlyChosen([manual, second, first]))
        XCTAssertNotEqual(ColorInsights.status([manual, second, first]), T("status.manual"))
        XCTAssertTrue(ColorInsights.isOnlyChosen([TypeReading(manual: .coolWinter), second, first]))
    }

    func testRestoreNoticeSaysOnlyWhatIsKnown() {
        XCTAssertNil(RestoreNotice(.restored))
        XCTAssertNil(RestoreNotice(.cancelled))
        XCTAssertEqual(RestoreNotice(.notFound)?.message, coreText("paywall.restore.none.message"))
        XCTAssertEqual(RestoreNotice(.unreachable)?.message, coreText("paywall.restore.unreachable"))
    }

    /// Apple verlangt die Kündigung spätestens 24 Stunden vor dem Ende: Die Erinnerung kommt zwei Tage vorher.
    func testTrialReminderLeavesTimeToCancel() {
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: 7), 5)
    }

    func testFavoritesComeFirst() {
        let palette = SeasonType.softSummer.palette
        let stored = FavoriteColors.toggled(palette[4], in: "")
        let sorted = FavoriteColors.sorted(palette, stored: stored)
        XCTAssertEqual(sorted.first, palette[4])
        XCTAssertEqual(Set(sorted), Set(palette))
        XCTAssertEqual(FavoriteColors.sorted(palette, stored: ""), palette)
    }

    /// Schrift auf Stoff ist überall lesbar.
    func testTextOnClothIsReadable() {
        XCTAssertTrue(ColorMath.carriesWhiteText(0x7E4F63))
        XCTAssertFalse(ColorMath.carriesWhiteText(0xD9C1C4))
        XCTAssertFalse(ColorMath.carriesWhiteText(0xFFF044))
        // Wo Weiß nicht reicht, hat Schwarz genug Kontrast.
        for color in SeasonType.allCases.flatMap({ $0.palette + $0.avoid }) where !ColorMath.carriesWhiteText(color.hex) {
            let (red, green, blue) = ColorMath.rgb(color.hex)
            let light = 0.2126 * ColorMath.linear(red) + 0.7152 * ColorMath.linear(green) + 0.0722 * ColorMath.linear(blue)
            XCTAssertGreaterThanOrEqual((light + 0.05) / 0.05, 4.5, color.key)
        }
    }

    func testHouseFontIsBundled() {
        for name in [Face.regular, Face.medium, Face.semibold] { XCTAssertNotNil(UIFont(name: name, size: 17), name) }
    }

    @MainActor
    func testLanguageReachesCoreAtOnce() {
        let old = SeasonLanguage.selected
        defer { SeasonLanguage.choose(old) }
        SeasonLanguage.choose("fr")
        XCTAssertEqual(AppLanguage.current, "fr")
        XCTAssertEqual(CoreText.current("consent.what.title"), T("consent.what.title"))
        SeasonLanguage.choose("pl")
        XCTAssertEqual(AppLanguage.current, "pl")
        XCTAssertEqual(CoreText.current("paywall.restore"), coreText("paywall.restore"))
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
