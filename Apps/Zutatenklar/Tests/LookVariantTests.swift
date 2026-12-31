import CoreGraphics
import SwiftUI
import UIKit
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

    /// Über und unter der Liste steht weiterer Text: Der Ausschnitt endet zwischen zwei Zeilen, die Liste bleibt ganz.
    func testCropEndsBetweenTwoLines() throws {
        let label = words(["Fruchtgummi", "Netto 200 g", "Zucker, Gelatine,", "Salz, Pfeffer, Wasser,", "Essig, Dextrose", "Trocken lagern", "Haltbar bis"])
        let list = items(["Zucker", "Gelatine", "Salz", "Pfeffer", "Wasser", "Essig", "Dextrose"], needed: [1])
        let found = try XCTUnwrap(LabelFinder.find(list, in: label))
        for screen in phones {
            let crop = try XCTUnwrap(LabelCrop.fit(found, image: size, screen: screen, words: label))
            for word in label {
                let top: CGFloat = crop.point(word.corner(0), image: size).y
                let bottom: CGFloat = crop.point(word.corner(2), image: size).y
                XCTAssertFalse(top < -0.01 && bottom > 0.01, "oben angeschnitten: \(word.text) \(screen)")
                XCTAssertFalse(top < crop.size.height - 0.01 && bottom > crop.size.height + 0.01, "unten angeschnitten: \(word.text) \(screen)")
                if (2...4).contains(word.line) {
                    XCTAssertGreaterThanOrEqual(top, -0.01)
                    XCTAssertLessThanOrEqual(bottom, crop.size.height + 0.01)
                }
            }
            XCTAssertLessThanOrEqual(crop.size.height, LabelCrop.height(screen: screen) + 0.5)
        }
    }

    /// Der Rahmen um eine Zutat endet vor dem Nachbarwort.
    func testMarkStopsBeforeTheNextWord() throws {
        let label = words(["Zucker, Aroma, Salz"])
        let found = try XCTUnwrap(LabelFinder.find(items(["Zucker", "Aroma", "Salz"], needed: [1, 2]), in: label))
        XCTAssertEqual(try XCTUnwrap(found.marks[0].before), 0.02, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(found.marks[0].after), 0.02, accuracy: 0.0001)
        XCTAssertNil(found.marks[1].after, "am Zeilenende ist Platz")
        XCTAssertEqual(LabelMarkShape.side(gap: nil), LabelMarkShape.most)
        XCTAssertEqual(LabelMarkShape.side(gap: 100), LabelMarkShape.most)
        XCTAssertEqual(LabelMarkShape.side(gap: 1), 0)
        for gap in [3, 5, 8] as [CGFloat] { XCTAssertLessThan(LabelMarkShape.side(gap: gap), gap / 2) }
    }

    /// Der gestrichelte Rahmen um Strittiges (Aroma) hat mehr Luft als ein Strich, reicht aber nie ins Nachbarwort.
    func testFrameHasMoreAirThanAStroke() {
        XCTAssertGreaterThan(LabelMarkShape.frameSide(gap: nil), LabelMarkShape.side(gap: nil))
        for gap in [1, 3, 5, 8] as [CGFloat] {
            XCTAssertGreaterThan(LabelMarkShape.frameSide(gap: gap), LabelMarkShape.side(gap: gap))
            XCTAssertLessThanOrEqual(LabelMarkShape.frameSide(gap: gap), gap / 2)
        }
        func corners(_ height: CGFloat) -> [CGPoint] {
            [CGPoint(x: 0, y: 0), CGPoint(x: 40, y: 0), CGPoint(x: 40, y: height), CGPoint(x: 0, y: height)]
        }
        XCTAssertEqual(LabelMarkShape.frameRise(corners(12)), 2.4, accuracy: 0.001)
        XCTAssertEqual(LabelMarkShape.frameRise(corners(5)), 1.5, accuracy: 0.001)
        XCTAssertEqual(LabelMarkShape.frameRise(corners(40)), 3, accuracy: 0.001)
    }

    /// Sehr große Schrift: „Nicht für Allergien“ steht direkt unter dem Urteil, bei beiden Gestaltungen (dort gilt immer dieselbe Seite).
    /// Er steht einmal da, nie doppelt und nie gar nicht.
    func testAllergyNoteComesFirstWithLargestType() throws {
        for size in DynamicTypeSize.allCases {
            XCTAssertEqual(ResultVerdict.putsAllergyFirst(size), size >= .accessibility1, "\(size)")
        }
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ResultViews.swift")
        let code: String = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(code.contains("verdictRow\n                allergyFirst\n                causes"), "vor den Gründen")
        XCTAssertTrue(code.contains("allergyFirst\n        product.padding(.top, 10)"), "auch bei unvollständiger Liste")
        XCTAssertTrue(code.contains("if !isAllergyFirst { Text(T(\"result.allergy\")) }"), "sonst an der bisherigen Stelle")
    }

    /// Kleines iPhone: Der Allergie-Hinweis steht ganz im ersten Bild oder beginnt ganz darunter.
    @MainActor
    func testAllergyBoxIsNeverCut() {
        let box: CGFloat = 62
        for verdict in stride(from: 380, through: 520, by: 5) {
            let top: CGFloat = WholeBlocks.tops([CGFloat(verdict), box, 57], viewport: 505).tops[1]
            XCTAssertTrue(top + box <= 505.5 || top >= 505, "\(verdict)")
        }
    }

    /// Das Foto gibt nach, bis der Allergie-Hinweis ganz ins erste Bild passt. Wäre die Liste dann nicht mehr lesbar, steht er über dem Foto.
    func testPhotoMakesRoomForTheAllergyBox() throws {
        let label = words(["Zutaten: Zucker, Gelatine,", "Salz, Pfeffer, Wasser,", "Essig, Dextrose"])
        let list = items(["Zucker", "Gelatine", "Salz", "Pfeffer", "Wasser", "Essig", "Dextrose"], needed: [1])
        let found = try XCTUnwrap(LabelFinder.find(list, in: label))
        let screen = phones[0]
        let usual = LabelPhotoPlan(found: found, crop: try XCTUnwrap(LabelCrop.fit(found, image: size, screen: screen, words: label)))
        let viewport: CGFloat = 505
        func first(_ rest: CGFloat) -> LabelPhotoPlan.FirstScreen {
            usual.fitting(viewport: viewport, rest: rest, image: size, screen: screen, words: label)
        }
        XCTAssertEqual(first(0).plan, usual, "noch nicht gemessen")
        XCTAssertEqual(first(300).plan, usual, "Platz genug")
        XCTAssertFalse(first(300).isBoxOnTop)
        for rest in stride(from: CGFloat(300), through: 500, by: 5) {
            let shown = first(rest)
            if shown.isBoxOnTop { continue }
            XCTAssertLessThanOrEqual(rest + shown.plan.crop.size.height, viewport - LabelPhotoPlan.fade + 0.5, "\(rest)")
            let window = CGRect(origin: .zero, size: shown.plan.crop.size).insetBy(dx: -0.01, dy: -0.01)
            for word in label {
                for corner in 0..<4 { XCTAssertTrue(window.contains(shown.plan.crop.point(word.corner(corner), image: size)), "\(word.text) \(rest)") }
            }
            XCTAssertGreaterThanOrEqual(found.wordHeight * size.height * shown.plan.crop.scale, LabelCrop.leastWord)
        }
        let lower = first(395)
        XCTAssertFalse(lower.isBoxOnTop)
        XCTAssertLessThan(lower.plan.crop.size.height, usual.crop.size.height)
        XCTAssertTrue(first(480).isBoxOnTop, "zu wenig Platz für ein lesbares Foto")
    }

    /// Strittiges ohne Folge bleibt genannt, als eigene Zeile und nicht unter den Gründen.
    func testHintGetsItsOwnRow() {
        let results = Rules.results(for: reading(["Gelatine", "Aroma", "Aroma", "Salz"]), overrides: [:], profile: halal)
        let hints = ResultWording.hintItems(results)
        XCTAssertEqual(hints.map(\.item.index), [1])
        XCTAssertEqual(hints.first?.cause.verdict, .fits)
        XCTAssertEqual(hints.first?.item.field, T("mark.disputed"))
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

    // MARK: Erstes Bild

    /// Nimmt die gemessene Höhe aus der Ansicht entgegen.
    private final class Measured: @unchecked Sendable { var height: CGFloat = 0 }

    /// Gemessene Höhe der Zeilen ohne Aufgeklapptes, und wie hoch sie wirklich sind.
    private func heights(_ results: [IngredientResult], selected: Int?) -> (counted: CGFloat, real: CGFloat) {
        let measured = Measured()
        let rows = CauseRows(results: results, namesDiets: false, selected: .constant(selected), showsAll: .constant(false)) { item in
            IngredientDetail(result: item, diets: [.halal], onKnowMore: {}, onLexicon: nil)
        }
        let page = rows.frame(width: 330).fixedSize(horizontal: false, vertical: true)
            .onPreferenceChange(FirstScreenRest.self) { measured.height = $0 }
        let host = UIHostingController(rootView: page)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        window.rootViewController = host
        window.isHidden = false
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        let real: CGFloat = host.sizeThatFits(in: CGSize(width: 375, height: 5_000)).height
        window.isHidden = true
        return (measured.height, real)
    }

    /// Eine geöffnete Zeile ändert nichts daran, wie hoch das Foto wird und wo der Allergie-Hinweis steht.
    func testOpenRowDoesNotChangeTheFirstScreen() throws {
        let product = ProductInfo(name: "Test", brand: "", labelLanguage: "de")
        let items: [ReadIngredient] = [.typed("Zucker"), .typed("Gelatine")]
        let reading = LabelReading(isIngredientList: true, readable: .full, product: product, rawText: "Zucker, Gelatine",
                                   ingredients: items, seals: [], mayContain: [], photoTip: "")
        let results = Rules.results(for: reading, overrides: [:], profile: halal)
        let open: Int = try XCTUnwrap(results.first { $0.worst != .fits }?.index)
        let closed = heights(results, selected: nil)
        let opened = heights(results, selected: open)
        XCTAssertGreaterThan(closed.counted, 40)
        XCTAssertGreaterThan(opened.real, closed.real + 40, "die Erklärung ist wirklich offen")
        XCTAssertEqual(opened.counted, closed.counted, accuracy: 0.5)
    }
}
