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

    private func items(_ texts: [String]) -> [LabelFinder.Item] {
        texts.enumerated().map { LabelFinder.Item(index: $0.offset, text: $0.element) }
    }

    private func make(_ index: Int, _ texts: [String], _ label: [LabelWord], width: CGFloat = 335) -> LabelStrip? {
        guard let rows = LabelFinder.find(items(texts), in: label)[index] else { return nil }
        return LabelStrip.make(rows, words: label, image: size, width: width, word: 32)
    }

    func testIngredientRunsOverTwoLines() {
        let label = words(["Zutaten: Zucker, Gelatine,", "Emulgator: Mono- und", "Diglyceride von Speisefett-", "säuren, Salz."])
        let found = LabelFinder.find(items(["Zucker", "Gelatine", "Mono- und Diglyceride von Speisefettsäuren", "Salz"]), in: label)
        XCTAssertEqual(found[1], [2...2])
        XCTAssertEqual(found[2], [4...5, 6...8, 9...9])
    }

    /// Nicht sicher gefunden: kein Ausschnitt für diese Zutat, die anderen behalten ihren.
    func testUnsureIngredientHasNoStrip() {
        let list = items(["Zucker", "Gelatine", "Salz"])
        let found = LabelFinder.find(list, in: words(["Zutaten: Zucker, Gelqtlne, Salz"]))
        XCTAssertNil(found[1])
        XCTAssertNotNil(found[2])
        XCTAssertTrue(LabelFinder.find(list, in: []).isEmpty)
        XCTAssertTrue(LabelFinder.find([], in: words(["Zucker"])).isEmpty)
        // Nur weit hinter der Liste gefunden, zum Beispiel in einer anderen Sprache oder einem Hinweis.
        let far = String(repeating: "Lagerung ", count: 12)
        XCTAssertNil(LabelFinder.find(list, in: words(["Zucker, Gelat, Salz", far, "Gelatine"]))[1])
        XCTAssertTrue(LabelFinder.find(list, in: words(["Ganz anderes Foto mit Salz"])).isEmpty, "Foto passt nicht zur Liste")
    }

    func testWholeWordsAndExactNumbersOnly() {
        XCTAssertNil(LabelFinder.find(items(["Salz", "Zucker", "Ei"]), in: words(["Salz, Zucker, Eiweiß"]))[2])
        XCTAssertNil(LabelFinder.find(items(["Salz", "Zucker", "E471"]), in: words(["Salz, Zucker, E472"]))[2])
        XCTAssertNotNil(LabelFinder.find(items(["Salz", "Rindergelatine"]), in: words(["Salz, Rindergelatlne"]))[1])
    }

    /// Steht das Wort schon im Produktnamen, zählt trotzdem die Liste.
    func testListCountsNotTheTitle() throws {
        let label = words(["Gelatine Mix", String(repeating: "Lecker ", count: 12), "Zucker, Gelatine, Salz,", "Pfeffer"])
        let row = try XCTUnwrap(LabelFinder.find(items(["Zucker", "Gelatine", "Salz", "Pfeffer"]), in: label)[1]?.first)
        XCTAssertEqual(label[row.lowerBound].line, 2)
    }

    // MARK: Ausschnitt

    /// Die Zutat steht ganz im Ausschnitt, kein Wort ist angeschnitten, die Nachbarzeile bleibt draußen, die Breite ist gefüllt.
    func testStripShowsWholeWordsOnEveryPhone() throws {
        let lines = ["Zutaten: Zucker, Gelatine,", "Salz, Farbstoff: Echtes Karmin, Wasser,", "Emulgator: Mono- und Diglyceride", "von Speisefettsäuren. Kann Spuren"]
        let label = words(lines)
        let texts = ["Zucker", "Gelatine", "Salz", "Echtes Karmin", "Wasser", "Mono- und Diglyceride von Speisefettsäuren"]
        let boxes: [CGRect] = label.map { LabelStrip.box($0, image: size, angle: 0) }
        for screen in phones {
            let width: CGFloat = screen.width - 40
            for index in [1, 3, 5] {
                let strip = try XCTUnwrap(make(index, texts, label, width: width), "\(index) \(screen)")
                XCTAssertLessThanOrEqual(strip.size.width, width + 0.5)
                XCTAssertEqual(strip.marks.count, index == 5 ? 2 : 1)
                let window = CGRect(origin: .zero, size: strip.size)
                for mark in strip.marks { XCTAssertTrue(window.insetBy(dx: -4, dy: -4).contains(mark), "\(index) \(screen)") }
                for (number, box) in boxes.enumerated() {
                    let left: CGFloat = (box.minX - strip.origin.x) * strip.scale
                    let right: CGFloat = (box.maxX - strip.origin.x) * strip.scale
                    let middle: CGFloat = (box.midY - strip.origin.y) * strip.scale
                    guard middle > 0, middle < strip.size.height, right > 0.5, left < strip.size.width - 0.5 else { continue }
                    XCTAssertGreaterThanOrEqual(left, -0.5, "\(label[number].text) \(screen)")
                    XCTAssertLessThanOrEqual(right, strip.size.width + 0.5, "\(label[number].text) \(screen)")
                }
                XCTAssertLessThan(strip.size.height, index == 5 ? 110 : 60)
            }
        }
    }

    /// Schräg gehaltene Packung: Der Ausschnitt ist gerade gedreht. Stark gedreht oder zu klein: gesetzter Text.
    func testStripIsStraightened() throws {
        let angle: Double = 5 * .pi / 180
        func tilted(_ label: [LabelWord], by angle: Double) -> [LabelWord] {
            label.map { word in
                var word = word
                for corner in 0..<4 {
                    let x = word.corners[corner * 2] * Double(size.width)
                    let y = word.corners[corner * 2 + 1] * Double(size.height)
                    word.corners[corner * 2] = (x * cos(angle) - y * sin(angle)) / Double(size.width)
                    word.corners[corner * 2 + 1] = (x * sin(angle) + y * cos(angle)) / Double(size.height)
                }
                return word
            }
        }
        let texts = ["Zucker", "Gelatine", "Salz"]
        let label = words(["Zucker, Gelatine, Salz"])
        let straight = try XCTUnwrap(make(1, texts, label))
        let turned = try XCTUnwrap(make(1, texts, tilted(label, by: angle)))
        XCTAssertEqual(turned.angle, CGFloat(angle), accuracy: 0.001)
        XCTAssertEqual(turned.size.width, straight.size.width, accuracy: 0.5)
        XCTAssertEqual(turned.size.height, straight.size.height, accuracy: 0.5)
        XCTAssertNil(make(1, texts, tilted(label, by: 0.4)))
        let rows = try XCTUnwrap(LabelFinder.find(items(texts), in: label)[1])
        XCTAssertNil(LabelStrip.make(rows, words: label, image: CGSize(width: 240, height: 240), width: 335, word: 32), "Foto zu klein")
    }

    func testMarkGetsAnEdgeOnDarkOrYellowPacks() {
        XCTAssertFalse(LabelTone.needsEdge([0.9, 0.88, 0.92]))
        XCTAssertTrue(LabelTone.needsEdge([0.3, 0.1, 0.4]))
        XCTAssertTrue(LabelTone.needsEdge([0.95, 0.85, 0.2]))
    }

    // MARK: Neue Seite

    /// Der Allergie-Hinweis steht unter den Zutaten, wenn er dort ganz ins erste Bild passt, sonst gleich nach dem Kopf. Aufgeklapptes ändert
    /// das nicht.
    func testAllergyBoxIsAlwaysInTheFirstScreen() {
        for count in 1...8 {
            for open in [false, true] {
                var heights: [CGFloat] = [80]
                var roles: [ResultStack.Role] = [.block]
                for row in 0..<count {
                    heights.append(100)
                    roles.append(.block)
                    if open, row == 0 {
                        heights.append(300)
                        roles.append(.detail)
                    }
                }
                heights += [70, 60, 900]
                roles += [.box, .block, .free]
                let tops = ResultStack.place(heights, roles: roles, viewport: 505, isBoxFirst: false).tops
                let box: Int = heights.count - 3
                XCTAssertEqual(tops[0], 0)
                XCTAssertEqual(tops[box] == 80, count > 3, "\(count) \(open)")
                if !open { XCTAssertLessThanOrEqual(tops[box] + 70, 505, "\(count)") }
            }
        }
        let first = ResultStack.order([80, 100, 70], roles: [.block, .block, .box], viewport: .infinity, isBoxFirst: true)
        XCTAssertEqual(first, [0, 2, 1], "größte Schrift")
    }

    /// Keine Zeile steht halb über den Knöpfen, auch nicht in dem Streifen, der schon ausblendet.
    func testNoRowIsHalfSwallowedAtTheButtons() {
        let viewport: CGFloat = 505
        for first in stride(from: CGFloat(60), through: 460, by: 10) {
            let heights: [CGFloat] = [first, 52, 62, 54, 54, 40]
            let roles = [ResultStack.Role](repeating: .block, count: heights.count)
            let tops = ResultStack.place(heights, roles: roles, viewport: viewport, isBoxFirst: false).tops
            for (top, height) in zip(tops, heights) {
                XCTAssertTrue(top >= viewport || top + height <= viewport - ResultStack.fade + 0.5, "\(first) \(top)")
            }
        }
    }

    func testKindRowSaysWhatItIsFor() {
        XCTAssertEqual(KindMenuRow.purpose(kind: nil, findsSwap: true), T("kind.choose.swap"))
        XCTAssertEqual(KindMenuRow.purpose(kind: nil, findsSwap: false), T("kind.choose.shelf"))
        XCTAssertNil(KindMenuRow.purpose(kind: ProductKind.allCases.first, findsSwap: true), "gewählt: nur noch die Art")
    }

    func testHeadlineCountsWhatTheRowsShow() {
        XCTAssertEqual(BoldWording.plural(1, language: "pl"), "one")
        XCTAssertEqual(BoldWording.plural(3, language: "pl"), "few")
        XCTAssertEqual(BoldWording.plural(12, language: "pl"), "many")
        XCTAssertEqual(BoldWording.plural(22, language: "pl"), "few")
        XCTAssertEqual(BoldWording.plural(3, language: "de"), "many")
        let list = reading(["Gelatine", "Echtes Karmin", "Aroma", "Salz"])
        let results = Rules.results(for: list, overrides: [:], profile: halal)
        XCTAssertEqual(BoldWording.headline(results, reading: list, status: .unclear), T("bold.count.unclear.\(BoldWording.plural(2, language: AppLanguageChoice.current))", 2))
        XCTAssertEqual(BoldWording.headline(results, reading: list, status: .fits), CheckStatus.fits.headline)
        XCTAssertEqual(BoldWording.headline(results, reading: reading(["Gelatine"], readable: .partial), status: .incomplete), T("result.missing.title"))
    }

    /// Die kurzen Gründe gelten nur für genau den Satz der Tabelle. Mit eigener Angabe steht der volle Grund da.
    func testShortReasonOnlyWithoutOtherInformation() {
        let list = reading(["Gelatine", "Salz"])
        let plain = Rules.results(for: list, overrides: [:], profile: halal)[0]
        XCTAssertEqual(BoldWording.why(plain, diets: [.halal]), T("bold.why.gelatine"))
        let own = [Rules.key(list.ingredients[0]): Override(source: .beef, alcoholFree: false)]
        let beef = Rules.results(for: list, overrides: own, profile: halal)[0]
        XCTAssertEqual(BoldWording.why(beef, diets: [.halal]), T("why.beef"))
    }

    /// Fraglich und „passt nicht“ zusammen oder unvollständig: Jede Zeile sagt es in Worten, nicht nur als Farbe.
    func testRowsNameTheirVerdictWhenTheHeadlineDoesNot() {
        let results = Rules.results(for: reading(["Käse", "Schweinefleisch", "Salz"]), overrides: [:], profile: halal)
        XCTAssertTrue(BoldWording.namesVerdict(results, status: .conflicts))
        XCTAssertFalse(BoldWording.namesVerdict(Array(results.prefix(1)), status: .unclear))
        XCTAssertTrue(BoldWording.namesVerdict(Array(results.prefix(1)), status: .incomplete))
        let title = BoldWording.title(results[0], namesVerdict: true, namesDiets: false)
        XCTAssertTrue(title.lowercased().contains(Verdict.unclear.word))
    }

    /// Ohne Foto steht nur die Zutat im Strich da: kein Nachbar, kein Komma, kein graues Feld.
    func testSetLineMarksOnlyItsIngredient() {
        let results = Rules.results(for: reading(["Gelatine", "Salz", "Käse", "Gelatine"]), overrides: [:], profile: halal)
        for (number, name) in ["Gelatine", "Käse", "Gelatine"].enumerated() {
            let line = BoldWording.words(results[[0, 2, 3][number]])
            XCTAssertEqual(line.map(\.text), [name])
            XCTAssertTrue(line.allSatisfy { $0.marked && $0.field == nil && $0.tail.isEmpty && $0.after.isEmpty })
        }
    }

    /// Der Rat steht nur bei einer einzelnen fraglichen Zutat, solange noch niemand gefragt wurde.
    func testAdviceOnlyBeforeAsking() {
        XCTAssertEqual(BoldWording.advice(status: .unclear, causes: 1, canAsk: true, isWaiting: false), T("bold.advice"))
        XCTAssertNil(BoldWording.advice(status: .unclear, causes: 1, canAsk: true, isWaiting: true))
        XCTAssertNil(BoldWording.advice(status: .unclear, causes: 1, canAsk: false, isWaiting: false))
        XCTAssertNil(BoldWording.advice(status: .unclear, causes: 3, canAsk: true, isWaiting: false))
        XCTAssertNil(BoldWording.advice(status: .fits, causes: 0, canAsk: false, isWaiting: false))
    }

    /// Der Hinweis der neuen Seite kürzt nur: Es sind Sätze des vollen Hinweises. Dass „Nichts Fragliches“ kein Siegel ersetzt, steht dort
    /// gleich unter dem Urteil.
    func testShortNoticeKeepsTheProtection() {
        for lang in AppLanguageChoice.supported {
            let bundle = AppLanguageChoice.bundle(for: lang)
            let full: String = bundle.localizedString(forKey: "result.disclaimer", value: nil, table: nil)
            let short: String = bundle.localizedString(forKey: "bold.noverdict", value: nil, table: nil)
            let sentences: [String] = short.components(separatedBy: ". ")
            XCTAssertEqual(sentences.count, 2, lang)
            for sentence in sentences { XCTAssertTrue(full.contains(sentence), "\(lang): \(sentence)") }
        }
    }

    /// Strittiges ohne Folge bleibt genannt, bei der Liste und nicht unter den Gründen.
    func testHintIsNamedNextToTheList() throws {
        let results = Rules.results(for: reading(["Gelatine", "Aroma", "Aroma", "Salz"]), overrides: [:], profile: halal)
        let hint = try XCTUnwrap(BoldWording.hint(results))
        XCTAssertTrue(hint.contains("Aroma"))
        XCTAssertTrue(hint.contains(T("mark.disputed")))
        XCTAssertNil(BoldWording.hint(Array(results.prefix(1))))
    }

    /// Sehr große Schrift: „Nicht für Allergien“ steht direkt unter dem Urteil, in der bisherigen Gestaltung.
    /// Er steht einmal da, nie doppelt und nie gar nicht.
    func testAllergyNoteComesFirstWithLargestType() throws {
        for size in DynamicTypeSize.allCases {
            XCTAssertEqual(ResultVerdict.putsAllergyFirst(size), size >= .accessibility1, "\(size)")
        }
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ResultViews.swift")
        let code: String = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(code.contains("verdictRow\n                allergyFirst\n                causes"), "vor den Gründen")
        XCTAssertTrue(code.contains("allergyFirst\n        ProductLine(check: check, profile: profile).padding(.top, 10)"), "auch bei unvollständiger Liste")
        XCTAssertTrue(code.contains("if !isAllergyFirst { Text(T(\"result.allergy\")) }"), "sonst an der bisherigen Stelle")
    }

    // MARK: Regeln

    private func reading(_ names: [String], readable: Readability = .full) -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                     rawText: names.joined(separator: ", "), ingredients: names.map { ReadIngredient.typed($0) }, seals: [], mayContain: [], photoTip: "")
    }

    /// Ausschnitte gibt es nur für Auffälliges; Strittiges ohne Folge (Aroma) steht nur in der Liste.
    func testStripsOnlyForFlaggedIngredients() {
        let label = words(["Zucker, Gelatine,", "Aroma, Salz"])
        func strips(_ names: [String], _ label: [LabelWord]) -> [Int: LabelStrip] {
            let results = Rules.results(for: reading(names), overrides: [:], profile: halal)
            return LabelStrip.all(results, words: label, image: size, width: 353, word: 40)
        }
        XCTAssertEqual(Set(strips(["Zucker", "Gelatine", "Aroma", "Salz"], label).keys), [1])
        XCTAssertTrue(strips(["Zucker", "Salz"], label).isEmpty)
        XCTAssertTrue(strips(["Zucker", "Gelatine"], []).isEmpty)
    }

    // MARK: Großes Foto

    /// Fehlt die Stelle einer auffälligen Zutat, gibt es das große Foto nicht: Ohne Strich sähe sie unbedenklich aus.
    func testBigPhotoNeedsEveryFlaggedIngredient() throws {
        func scene(_ names: [String], _ label: [LabelWord]) -> LabelScene? {
            LabelScene.make(Rules.results(for: reading(names), overrides: [:], profile: halal), words: label, image: size)
        }
        let names = ["Zucker", "Gelatine", "Aroma", "Salz", "Echtes Karmin"]
        let good = try XCTUnwrap(scene(names, words(["Zucker, Gelatine,", "Aroma, Salz, Echtes", "Karmin"])))
        XCTAssertEqual(good.marks.map(\.index), [1, 4, 4], "ein Strich je Zeile, keiner für Aroma")
        XCTAssertNil(scene(names, words(["Zucker, Gelatine,", "Aroma, Salz, Echtes", "Krm"])))
        XCTAssertNil(scene(["Zucker", "Salz"], words(["Zucker, Salz"])), "nichts Auffälliges: kein Foto ohne Striche")
        XCTAssertNil(scene(names, []))
    }

    /// Alle Striche stehen unter den runden Knöpfen und über der Karte, auch wenn die Karte das Foto niedrig macht.
    func testAllMarksStayBetweenButtonsAndCard() throws {
        let names = ["Zucker", "Gelatine", "Aroma", "Salz", "Echtes Karmin"]
        let results = Rules.results(for: reading(names), overrides: [:], profile: halal)
        let label = words(["Zucker, Gelatine,", "Aroma, Salz, Echtes", "Karmin"])
        let scene = try XCTUnwrap(LabelScene.make(results, words: label, image: size))
        for phone in phones {
            for height in [CGFloat(210), 290, 415] {
                let view = CGSize(width: phone.width, height: height)
                let area = LabelHero.area(view, bar: 64)
                let rest = scene.spot(selected: nil, view: view, area: area)
                for mark in scene.marks {
                    let top: CGFloat = mark.box.minY * rest.scale + rest.origin.y
                    let bottom: CGFloat = mark.box.maxY * rest.scale + rest.origin.y
                    XCTAssertGreaterThanOrEqual(top, 64)
                    XCTAssertLessThanOrEqual(bottom, height - CardTopShape.corner)
                }
                let near = scene.spot(selected: 1, view: view, area: area)
                XCTAssertGreaterThanOrEqual(near.scale, rest.scale, "die gewählte Zutat rückt nie weiter weg")
            }
        }
        XCTAssertFalse(scene.isReadable(in: .zero))
        XCTAssertGreaterThanOrEqual(scene.spot(selected: nil, view: .zero, area: .zero).scale, 0)
    }

    /// Der Produktname über der Liste liegt unter den runden Knöpfen, nicht dahinter. Steht er weit weg, zählt er nicht.
    func testProductNameStaysBelowTheButtons() throws {
        let names = ["Zucker", "Gelatine", "Aroma", "Salz", "Echtes Karmin"]
        let results = Rules.results(for: reading(names), overrides: [:], profile: halal)
        let label = words(["Beeren-Gummi", "Zucker, Gelatine,", "Aroma, Salz, Echtes", "Karmin"])
        let scene = try XCTUnwrap(LabelScene.make(results, words: label, image: size, name: "Beeren Gummi"))
        let title = try XCTUnwrap(scene.title)
        XCTAssertLessThan(title.midY, scene.list.minY)
        for phone in phones {
            for height in [CGFloat(210), 290, 415] {
                let view = CGSize(width: phone.width, height: height)
                let spot = scene.spot(selected: nil, view: view, area: LabelHero.area(view, bar: 64))
                XCTAssertGreaterThanOrEqual(title.minY * spot.scale + spot.origin.y, 64, "\(phone) \(height)")
                for mark in scene.marks {
                    XCTAssertLessThanOrEqual(mark.box.maxY * spot.scale + spot.origin.y, height - CardTopShape.corner)
                }
            }
        }
        XCTAssertNil(try XCTUnwrap(LabelScene.make(results, words: label, image: size)).title, "ohne Namen")
        let blank = [String](repeating: "xx", count: 8)
        let far = words(["Beeren-Gummi"] + blank + ["Zucker, Gelatine,", "Aroma, Salz, Echtes", "Karmin"])
        XCTAssertNil(try XCTUnwrap(LabelScene.make(results, words: far, image: size, name: "Beeren-Gummi")).title, "weit weg")
    }

    /// Das Foto gibt nach, bis die Karte ganz ins erste Bild passt, verschwindet aber nie.
    func testPhotoGivesWayToTheCard() {
        XCTAssertEqual(PhotoRoom.cardTop(height: 660, bar: 94, need: 290, note: nil), 660 * PhotoRoom.share, accuracy: 0.5)
        XCTAssertEqual(PhotoRoom.cardTop(height: 549, bar: 64, need: 330, note: nil), 219, accuracy: 0.5)
        XCTAssertEqual(PhotoRoom.cardTop(height: 549, bar: 64, need: 700, note: nil), 64 + PhotoRoom.least, accuracy: 0.5)
        XCTAssertEqual(PhotoRoom.cardTop(height: 549, bar: 64, need: 220, note: 100), 229, accuracy: 0.5, "mit Hinweis")
        XCTAssertEqual(PhotoRoom.cardTop(height: 549, bar: 64, need: 330, note: 100), 219, accuracy: 0.5, "Hinweis erst darunter")
        XCTAssertTrue(PhotoRoom.showsNoteFirst(causes: 1, hasTraces: true, isWaiting: true))
        XCTAssertFalse(PhotoRoom.showsNoteFirst(causes: 3, hasTraces: true, isWaiting: false))
    }

    /// Ob die Schrift lesbar bleibt, entscheidet das kleinste Foto, das die Karte übrig lassen kann.
    func testReadabilityUsesTheSmallestPhoto() {
        let least = LabelHero.leastArea(width: 375)
        let top: CGFloat = PhotoRoom.cardTop(height: 549, bar: 64, need: 900, note: nil)
        let real = LabelHero.area(CGSize(width: 375, height: top + CardTopShape.corner), bar: 64)
        XCTAssertEqual(least.height, real.height, accuracy: 0.5)
        func scene(_ listHeight: CGFloat) -> LabelScene {
            let box = CGRect(x: 200, y: 300, width: 400, height: listHeight)
            let marks: [LabelScene.Mark] = [box.minY + 20, box.maxY - 20].map { y in
                LabelScene.Mark(index: 0, center: CGPoint(x: 400, y: y), size: CGSize(width: 200, height: 40), angle: 0)
            }
            return LabelScene(image: size, marks: marks, list: box, word: 40)
        }
        XCTAssertTrue(scene(400).isReadable(in: least))
        XCTAssertFalse(scene(600).isReadable(in: least))
        XCTAssertTrue(scene(600).isReadable(in: CGSize(width: 343, height: 220)), "nur auf großem Foto lesbar: reicht nicht")
    }

    /// Die kurze Zeile behält das Entscheidende; die Stufe fehlt nie, wenn die Überschrift sie nicht nennt.
    func testShortReasonKeepsWhatMatters() {
        let results = Rules.results(for: reading(["Gelatine", "Echtes Karmin"]), overrides: [:], profile: halal)
        let gelatine = BoldWording.reason(results[0], diets: [.halal], namesVerdict: false, namesDiets: false)
        XCTAssertEqual(gelatine.short, T("bold.why.gelatine"))
        XCTAssertTrue(gelatine.full.hasSuffix(T("bold.why.gelatine")))
        let named = BoldWording.reason(results[0], diets: [.halal], namesVerdict: true, namesDiets: false)
        XCTAssertTrue(named.short.lowercased().contains(Verdict.unclear.word.lowercased()))
        XCTAssertEqual(BoldWording.fullText(1), T("result.fulltext.one"))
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
