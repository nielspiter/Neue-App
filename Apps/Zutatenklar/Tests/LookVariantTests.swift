import CoreGraphics
import XCTest
import PhotoCore
@testable import Zutatenklar

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Schutzregel für Striche auf dem eigenen Foto.
@MainActor
final class LookVariantTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let size = CGSize(width: 1066, height: 1600)
    private let phones = [CGSize(width: 375, height: 667), CGSize(width: 393, height: 852), CGSize(width: 420, height: 912)]

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() throws {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        let name = "look-test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        ProfileScreen.resetSettings(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Zutaten im Foto

    /// Zeilen untereinander, jedes Zeichen 0,02 breit, jede Zeile 0,025 hoch.
    private func words(_ lines: [String]) -> [LabelWord] {
        var result: [LabelWord] = []
        for (number, line) in lines.enumerated() {
            var x = 0.2
            let top = 0.3 + Double(number) * 0.03
            for part in line.split(separator: " ") {
                let right = x + Double(part.count) * 0.02
                let corners: [Double] = [x, top, right, top, right, top + 0.025, x, top + 0.025]
                result.append(LabelWord(text: String(part), line: number, corners: corners))
                x = right + 0.02
            }
        }
        return result
    }

    private func items(_ texts: [String], needed: Set<Int>) -> [LabelFinder.Item] {
        texts.enumerated().map { LabelFinder.Item(index: $0.offset, text: $0.element, isNeeded: needed.contains($0.offset)) }
    }

    func testMarksRunOverTwoLines() throws {
        let label = words(["Zutaten: Zucker, Gelatine,", "Emulgator: Mono- und", "Diglyceride von Speisefett-", "säuren, Salz."])
        let list = items(["Zucker", "Gelatine", "Mono- und Diglyceride von Speisefettsäuren", "Salz"], needed: [1, 2])
        let found = try XCTUnwrap(LabelFinder.find(list, in: label))
        XCTAssertEqual(found.marks.map(\.owner), [1, 2, 2, 2])
        XCTAssertEqual(found.marks.map(\.id), [0, 1, 2, 3])
        let gelatine = label[2]
        XCTAssertEqual(found.marks[0].corners, (0..<4).map { gelatine.corner($0) })
    }

    /// Fehlt auch nur ein Strich, gibt es keine Fotoansicht.
    func testOneMissingMarkMeansNoPhoto() {
        let list = items(["Zucker", "Gelatine", "Salz"], needed: [1])
        XCTAssertNil(LabelFinder.find(list, in: words(["Zutaten: Zucker, Gelqtlne, Salz"])))
        XCTAssertNil(LabelFinder.find(list, in: []))
        XCTAssertNil(LabelFinder.find([], in: words(["Zucker"])))
        // Nur weit hinter der Liste gefunden, zum Beispiel in einer anderen Sprache oder einem Hinweis.
        let far = String(repeating: "Lagerung ", count: 12)
        XCTAssertNil(LabelFinder.find(list, in: words(["Zucker, Gelat, Salz", far, "Gelatine"])))
    }

    func testWholeWordsAndExactNumbersOnly() {
        XCTAssertNil(LabelFinder.find(items(["Salz", "Ei"], needed: [1]), in: words(["Salz, Eiweiß"])))
        XCTAssertNil(LabelFinder.find(items(["Salz", "E471"], needed: [1]), in: words(["Salz, E472"])))
        XCTAssertNotNil(LabelFinder.find(items(["Salz", "Rindergelatine"], needed: [1]), in: words(["Salz, Rindergelatlne"])))
    }

    /// Steht das Wort schon im Produktnamen, zählt trotzdem die Liste. Doppelt Gedrucktes ist doppelt angestrichen.
    func testListCountsNotTheTitle() throws {
        let label = words(["Gelatine Mix", String(repeating: "Lecker ", count: 12), "Zucker, Gelatine, Salz,", "Gelatine, Pfeffer"])
        let list = items(["Gelatine", "Zucker", "Gelatine", "Salz", "Pfeffer"], needed: [2])
        let found = try XCTUnwrap(LabelFinder.find(Array(list.dropFirst()), in: label))
        XCTAssertEqual(found.marks.count, 2)
        XCTAssertGreaterThan(try XCTUnwrap(found.marks.map { $0.corners[0].y }.min()), 0.35)
    }

    // MARK: Ausschnitt

    func testWholeListStaysVisibleOnEveryPhone() throws {
        let label = words(["Zutaten: Zucker, Gelatine,", "Salz, Pfeffer, Wasser,", "Essig, Dextrose"])
        let list = items(["Zucker", "Gelatine", "Salz", "Pfeffer", "Wasser", "Essig", "Dextrose"], needed: [1])
        let found = try XCTUnwrap(LabelFinder.find(list, in: label))
        for screen in phones {
            let crop = try XCTUnwrap(LabelCrop.fit(found, image: size, screen: screen))
            let window = CGRect(origin: .zero, size: crop.size)
            for word in label {
                for corner in 0..<4 { XCTAssertTrue(window.contains(crop.point(word.corner(corner), image: size)), "\(word.text) \(screen)") }
            }
            XCTAssertLessThanOrEqual(crop.size.height, LabelCrop.height(screen: screen))
        }
        XCTAssertNil(LabelCrop.fit(found, image: CGSize(width: 240, height: 240), screen: phones[1]), "Foto zu klein")
    }

    func testRotatedTextKeepsTheOldPage() {
        let upright = words(["Zucker"])
        XCTAssertEqual(LabelCrop.tilt(upright, image: size), 0, accuracy: 0.001)
        let turned = LabelWord(text: "Zucker", line: 0, corners: [0.5, 0.2, 0.5, 0.4, 0.45, 0.4, 0.45, 0.2])
        XCTAssertGreaterThan(LabelCrop.tilt([turned], image: size), 80)
    }

    // MARK: Regeln

    private func plan(_ reading: LabelReading, _ label: [LabelWord]) -> LabelPhotoPlan? {
        let results = Rules.results(for: reading, overrides: [:], profile: halal)
        let status = Rules.status(reading, overrides: [:], profile: halal)
        return LabelPhotoPlan.make(reading: reading, results: results, status: status, words: label, image: size, screen: phones[1])
    }

    private func reading(_ names: [String], readable: Readability = .full) -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                     rawText: names.joined(separator: ", "), ingredients: names.map { ReadIngredient.typed($0) }, seals: [], mayContain: [], photoTip: "")
    }

    func testPhotoOnlyWithCompleteListAndSomethingFlagged() throws {
        let label = words(["Zucker, Gelatine,", "Aroma, Salz"])
        let list = reading(["Zucker", "Gelatine", "Aroma", "Salz"])
        let shown = try XCTUnwrap(plan(list, label))
        XCTAssertEqual(Set(shown.found.marks.map(\.owner)), [1, 2], "auch das Strittige ist gekennzeichnet")
        XCTAssertNil(plan(reading(["Zucker", "Gelatine", "Aroma", "Salz"], readable: .partial), label), "unvollständig")
        XCTAssertNil(plan(reading(["Zucker", "Salz"]), label), "nichts Auffälliges: kein Foto, das wie eine Entwarnung wirkt")
        var second = list
        second.restPhotos = 1
        XCTAssertNil(plan(second, label), "zweites Foto derselben Liste")
        XCTAssertNil(plan(list, words(["Zucker, Gelatine, Salz"])), "Aroma nicht gefunden")
    }

    func testLabelPhotoIsOptionalAndWordsSurviveSaving() {
        let check = Check(reading: reading(["Zucker"]), photo: nil)
        XCTAssertNil(check.labelPhoto)
        XCTAssertNil(check.labelWords)
        let label = words(["Zucker, Salz"])
        check.labelWords = label
        XCTAssertEqual(check.labelWords, label)
    }

    // MARK: Bisherige Ansicht

    /// „strittig“ in der Liste steht nie ohne Erklärung: gepunktete Linie, kein Strich, Komma dahinter.
    func testHintIsVisibleInTheList() throws {
        let results = Rules.results(for: reading(["Gelatine", "Aroma", "Salz"]), overrides: [:], profile: halal)
        let word = try XCTUnwrap(MarkedWord.split(results).first { $0.text == "Aroma" })
        XCTAssertTrue(word.hint)
        XCTAssertFalse(word.marked)
        XCTAssertEqual(word.after, ",")
        XCTAssertEqual(Rules.hints(results).count, 1)
        XCTAssertEqual(ResultWording.causeItems(results).map(\.item.index), [0])
    }
}
