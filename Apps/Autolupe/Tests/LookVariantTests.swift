import CoreGraphics
import PhotoCore
import XCTest
@testable import Autolupe

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, der Stand je Kachel und die Maße der Tafel.
@MainActor
final class LookVariantTests: XCTestCase {
    private let fixedNow = Date(timeIntervalSince1970: 1_797_000_000)

    private func store() -> GarageStore {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        addTeardownBlock { _ = try? FileManager.default.removeItem(at: folder) }
        return GarageStore(directory: folder)
    }

    /// Das erste Beispiel-Auto: Riss am rechten Kotflügel, sonst alles beurteilt.
    private func complete() -> Inspection {
        DemoData.examples(now: fixedNow)[0].inspection(started: fixedNow)
    }

    private func mark(_ station: StationID, _ inspection: Inspection) -> StationTile.Mark {
        StationTile(station, in: inspection).mark
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeletingEverythingRestoresTheCurrentLook() {
        let defaults = UserDefaults.standard
        defaults.set(LookVariant.bold.rawValue, forKey: LookVariant.storageKey)
        defer { defaults.removeObject(forKey: LookVariant.storageKey) }
        store().deleteAll()
        XCTAssertNotEqual(defaults.string(forKey: LookVariant.storageKey), LookVariant.bold.rawValue)
    }

    func testCompleteWalkShowsFindingsAndChecks() {
        let inspection = complete()
        let tile = StationTile(.fenderFR, in: inspection)
        XCTAssertEqual(tile.mark, .found([T("kind.crack"), T("kind.scratch")]), "der wichtigste Fund zuerst")
        XCTAssertEqual(tile.tag, T("kind.crack") + ", " + T("kind.scratch"))
        XCTAssertTrue(tile.spoken.contains(T("kind.crack")))
        XCTAssertTrue(tile.spoken.contains(StationID.fenderFR.title))
        for station in StationID.allCases where station != .fenderFR {
            XCTAssertEqual(mark(station, inspection), .clear, station.rawValue)
        }
    }

    /// Vor dem ersten Foto: Die Tafel beginnt vorn, alle anderen Stellen sind offen; sie hat keine große Kachel.
    func testBoardBeforeTheFirstPhoto() {
        let inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertEqual(mark(.front, inspection), .next)
        for station in StationID.allCases where station != .front {
            XCTAssertEqual(mark(station, inspection), .open, station.rawValue)
        }
        XCTAssertNil(StationTile.focus(in: inspection))
        XCTAssertFalse(inspection.isComplete)
        XCTAssertTrue(inspection.driveStops.isEmpty)
    }

    /// „Diese Station gilt noch nicht als geprüft“ stimmt: Ein unklares Foto hakt nichts ab und verbraucht die Gratis-Besichtigung nicht.
    func testUnclearPhotoLeavesTheStationOpen() throws {
        let store = store()
        let car = store.save(Car(name: "Golf"))
        let id = store.newInspection(for: car.id, now: fixedNow).id
        let unclear = StationAnalysis(retakeTip: "Näher heran.")
        XCTAssertTrue(unclear.isInconclusive)
        store.apply(unclear, station: .fenderFR, images: [], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        let inspection = try XCTUnwrap(store.inspection(id))
        XCTAssertFalse(inspection.record(.fenderFR).done)
        XCTAssertNotEqual(mark(.fenderFR, inspection), .clear)
        XCTAssertFalse(store.freeInspectionUsed)
    }

    func testDismissedFindingIsNotNamed() {
        var inspection = complete()
        for index in inspection.findings.indices { inspection.findings[index].dismissed = true }
        XCTAssertEqual(mark(.fenderFR, inspection), .clear)
        XCTAssertNil(StationTile(.fenderFR, in: inspection).tag)
    }

    func testHalfWalkHasExactlyOneNextStation() {
        var inspection = complete()
        let open: [StationID] = Array(StationID.allCases.dropFirst(6))
        for station in open { inspection.update(station) { $0 = StationRecord(station: station) } }
        XCTAssertEqual(mark(.sideL, inspection), .next)
        for station in open where station != .sideL { XCTAssertEqual(mark(station, inspection), .open, station.rawValue) }
        inspection.update(.sideL) { $0.skipped = true }
        XCTAssertEqual(mark(.sideL, inspection), .open, "Übersprungenes bleibt offen")
        XCTAssertEqual(mark(.fenderFL, inspection), .next)
    }

    func testUncheckedNeverLooksDone() {
        var inspection = complete()
        inspection.update(.tires) {
            $0.treadFrontMm = nil
            $0.treadRearMm = nil
        }
        let tile = StationTile(.tires, in: inspection)
        XCTAssertEqual(tile.mark, .unchecked)
        XCTAssertNil(tile.tag)
        XCTAssertTrue(tile.spoken.contains(T("state.unchecked")))
        XCTAssertFalse(tile.spoken.contains(T("state.clear")))
    }

    func testReadingsAreNamedWithoutAFinding() {
        var inspection = complete()
        inspection.update(.interior) { $0.warningLights = ["Öldruck"] }
        inspection.update(.tires) { $0.treadFrontMm = 1 }
        XCTAssertEqual(mark(.interior, inspection), .found([T("kind.warning_light")]))
        XCTAssertEqual(mark(.tires, inspection), .found([T("kind.tire")]))
    }

    /// Alle Kacheln groß genug zum Tippen, und die Tafel geht genau auf: SE, gängige Größe, Air.
    func testBoardFitsAndStaysTappable() {
        let screens: [(CGFloat, CGFloat)] = [(355, 580), (373, 700), (400, 765)]
        for (width, screen) in screens {
            let height = BoardSizes.height(screen: screen)
            let sizes = BoardSizes(area: CGSize(width: width, height: height), gap: 6)
            for size in [sizes.outer, sizes.middle, sizes.inner] {
                XCTAssertGreaterThanOrEqual(size.height, 44)
                XCTAssertGreaterThanOrEqual(size.width, 44)
            }
            let rows: CGFloat = 2 * sizes.outer.height + sizes.middle.height + sizes.inner.height + 18
            XCTAssertEqual(rows, height, accuracy: 0.5)
            XCTAssertEqual(3 * sizes.outer.width + 12, width, accuracy: 0.5)
            XCTAssertEqual(4 * sizes.inner.width + 18, width, accuracy: 0.5)
        }
        XCTAssertLessThan(BoardSizes.height(screen: 580), BoardSizes.height(screen: 765))
    }

    /// SE: rund 40 Punkte flacher als zuerst gebaut, damit „Rundgang fortsetzen“ über der Leiste steht. Air: Platz für „Neuen Rundgang starten“.
    func testBoardLeavesRoomForTheButton() {
        XCTAssertEqual(BoardSizes.height(screen: 590), 248)
        XCTAssertLessThanOrEqual(BoardSizes.height(screen: 590, isComplete: true), 283)
        XCTAssertLessThanOrEqual(BoardSizes.height(screen: 753, isComplete: true) + 355, 753)
    }

    /// Große Kachel an jeder Station: jede Reihe geht genau auf, alles bleibt tippbar, der Schaden ist gut doppelt so groß.
    func testFocusTileFitsAtEveryStation() {
        let rows: [[StationID]] = [[.fenderFL, .front, .fenderFR], [.rearL, .rear, .rearR], [.engine, .interior, .tires, .trunk]]
        for (width, height) in [(CGFloat(335), CGFloat(248)), (335, 276), (353, 340), (380, 373)] {
            let area = CGSize(width: width, height: height)
            let plain = BoardSizes(area: area, gap: 6)
            for focus in StationID.allCases {
                let sizes = BoardSizes(area: area, gap: 6, focus: focus)
                for row in rows {
                    let total: CGFloat = row.map { sizes.size($0).width }.reduce(0, +) + 6 * CGFloat(row.count - 1)
                    XCTAssertEqual(total, width, accuracy: 0.5, focus.rawValue)
                }
                let middle: CGFloat = sizes.size(.sideL).width + sizes.car.width + sizes.size(.sideR).width + 12
                XCTAssertEqual(middle, width, accuracy: 0.5, focus.rawValue)
                let left: [StationID] = [.fenderFL, .sideL, .rearL, .engine]
                let tall: CGFloat = left.map { sizes.size($0).height }.reduce(0, +) + 18
                XCTAssertEqual(tall, height, accuracy: 0.5, focus.rawValue)
                for station in StationID.allCases {
                    XCTAssertGreaterThanOrEqual(sizes.size(station).width, 44, station.rawValue)
                    XCTAssertGreaterThanOrEqual(sizes.size(station).height, 44, station.rawValue)
                }
                let big = sizes.size(focus), before = plain.size(focus)
                XCTAssertGreaterThan(big.width * big.height, 2 * before.width * before.height, focus.rawValue)
            }
        }
    }

    /// Lange Warnung: Die Tafel gibt Höhe ab, bleibt aber tippbar, und der Ring steht über dem Schild.
    func testBoardGivesRoomToALongWarning() {
        XCTAssertEqual(BoardSizes.height(screen: 590, notice: 165), 232, "SE")
        XCTAssertEqual(BoardSizes.height(screen: 753, notice: 120), BoardSizes.height(screen: 753))
        XCTAssertEqual(BoardSizes.height(screen: 753, notice: 220), BoardSizes.height(screen: 753) - 60)
        for height in [CGFloat(232), 248, 276, 373] {
            let area = CGSize(width: 335, height: height)
            for focus in StationID.allCases {
                let sizes = BoardSizes(area: area, gap: 6, focus: focus)
                for station in StationID.allCases {
                    XCTAssertGreaterThanOrEqual(sizes.size(station).height, 44, "\(focus.rawValue) \(station.rawValue)")
                }
                let left: [StationID] = [.fenderFL, .sideL, .rearL, .engine]
                let tall: CGFloat = left.map { sizes.size($0).height }.reduce(0, +) + 18
                XCTAssertEqual(tall, height, accuracy: 0.5, focus.rawValue)
                let box: CGSize = sizes.size(focus)
                let tag: CGFloat = TilePhoto.tag(box.height)
                let free = CGSize(width: box.width, height: box.height - tag)
                for y in [CGFloat(0.02), 0.5, 0.98] {
                    let spot = CGPoint(x: 0.4, y: y)
                    let rect = SpotCrop.imageRect(image: CGSize(width: 1040, height: 780), box: box, spot: spot, zoom: 1.5, lift: tag / 2)
                    let center = SpotCrop.ringCenter(imageRect: rect, box: free, spot: spot, ring: TilePhoto.ring)
                    XCTAssertLessThanOrEqual(center.y + TilePhoto.ring / 2, free.height, "\(height) \(focus.rawValue)")
                }
            }
        }
    }

    func testFocusOnlyInACompleteWalkWithDamage() {
        var inspection = complete()
        XCTAssertEqual(StationTile.focus(in: inspection), .fenderFR)
        inspection.update(.trunk) { $0 = StationRecord(station: .trunk) }
        XCTAssertNil(StationTile.focus(in: inspection), "unterwegs ist der nächste Schritt der Blickfang")
        inspection = complete()
        inspection.findings = []
        XCTAssertNil(StationTile.focus(in: inspection))
    }

    /// Die Stelle steht über dem Schild und im Bild.
    func testFocusPhotoKeepsTheSpotAboveTheLabel() {
        let box = CGSize(width: 208, height: 129)
        for spot in [CGPoint(x: 0.354, y: 0.554), CGPoint(x: 0.02, y: 0.02), CGPoint(x: 0.98, y: 0.6)] {
            let rect = SpotCrop.imageRect(image: CGSize(width: 1040, height: 780), box: box, spot: spot, zoom: 1.5, lift: 22)
            XCTAssertTrue(rect.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: box)), "kein leerer Rand")
            let y: CGFloat = rect.minY + spot.y * rect.height
            XCTAssertLessThan(y, box.height - 44)
        }
    }

    // MARK: Schrift in den Kacheln

    /// Der Fall vom Gerät: „Waarschuw…“. Jeder Name, jeder Stand und jede Station steht in jeder Sprache ganz da, nie unter 10 Punkt,
    /// auch auf dem SE und in den schmalen Kacheln neben der großen.
    func testWordsAreNeverCutInAnyLanguage() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        let area = CGSize(width: 335, height: 248)
        let plain = BoardSizes(area: area, gap: 6)
        // Schmale Kacheln neben der großen, oben und unten.
        let upper: CGSize = BoardSizes(area: area, gap: 6, focus: .front).size(.fenderFL)
        let lower: CGSize = BoardSizes(area: area, gap: 6, focus: .tires).size(.engine)
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            var words: [String] = Finding.kinds.map { T("kind.\($0)") }
            words += [T("kind.warning_light"), T("state.check"), T("state.flag"), T("state.unchecked")]
            for word in words {
                for size in [plain.size(.fenderFL), plain.size(.interior), upper, lower] {
                    let most: Int = TileWords.mostLines(height: size.height)
                    let fit = TileWords.fit(word, width: size.width - 6, largest: 14, most: most, height: TileWords.room(height: size.height))
                    XCTAssertNotNil(fit, "\(language): \(word) in \(size)")
                    XCTAssertGreaterThanOrEqual(fit?.size ?? 0, 10, "\(language): \(word)")
                    XCTAssertLessThanOrEqual((fit?.height ?? 0) + 4, size.height * 0.66, "\(language): \(word) lässt das Foto frei")
                }
            }
            for station in StationID.allCases {
                let size: CGSize = plain.size(station)
                let next = TileWords.fit(station.title, width: size.width - 8, largest: 14, most: 3, height: size.height - 6)
                XCTAssertNotNil(next, "\(language): \(station.title)")
                XCTAssertLessThanOrEqual(next?.height ?? 99, size.height - 6, "\(language): \(station.title)")
                let big: CGSize = BoardSizes(area: area, gap: 6, focus: station).size(station)
                XCTAssertNotNil(TileWords.fit(station.title, width: big.width - 20, largest: 13, most: 2), "\(language): \(station.title) groß")
            }
        }
    }

    func testLongWordsBreakOnlyWhereAllowed() {
        let hints = "Waar|schu|wings|lamp"
        let fit = TileWords.fit("Waarschuwingslamp", width: 73, largest: 14, most: 2, breaks: hints)
        XCTAssertEqual(fit?.lines, ["Waarschu-", "wingslamp"])
        XCTAssertNil(TileWords.fit("Waarschuwingslamp", width: 73, largest: 14, most: 2, breaks: ""), "nie an einer beliebigen Stelle")
        XCTAssertEqual(TileWords.fit("Riss", width: 73, largest: 14, most: 2, breaks: hints), TileWords.Fit(lines: ["Riss"], size: 14))
        XCTAssertEqual(TileWords.fit("Conta-quilómetros", width: 73, largest: 14, most: 2, breaks: "quiló|metros")?.lines, ["Conta-", "quilómetros"])
        XCTAssertEqual(TileWords.names(["Riss", "Kratzer"], width: 100, largest: 14, most: 2, breaks: "")?.lines, ["Riss, Kratzer"])
        XCTAssertEqual(TileWords.names(["Riss", "Kratzer"], width: 50, largest: 14, most: 2, breaks: "")?.lines, ["Riss"], "der wichtigste allein")
    }

    // MARK: Namen der Warnleuchten

    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Jede Kennung mit einem festen Namen hat ihn in jeder Sprache, und er ist wirklich übersetzt.
    func testLampNamesExistInEveryLanguage() {
        let unnamed: [LampKind] = [.refill, .indicator, .other]
        for kind in LampKind.allCases {
            for language in languages {
                let title = LampName.title(kind, language)
                XCTAssertEqual(title == nil, unnamed.contains(kind), "\(kind.rawValue) \(language)")
                XCTAssertFalse(title?.isEmpty ?? false, "\(kind.rawValue) \(language)")
            }
        }
        for kind in [LampKind.oilPressure, .parkingBrake, .tirePressure, .seatBelt, .coolant, .steering] {
            XCTAssertEqual(Set(languages.compactMap { LampName.title(kind, $0) }).count, languages.count, kind.rawValue)
        }
    }

    /// Der Fall vom Gerät: polnische App, deutsche Namen in den Warnungen.
    func testWarningsUseTheLanguageOfTheApp() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        var inspection = complete()
        inspection.update(.interior) {
            $0.warningLights = DemoData.lamps.map(\.name)
            $0.lightColors = ["Reifendruck": "red"]
            $0.lightKinds = Dictionary(uniqueKeysWithValues: DemoData.lamps.map { ($0.name, $0.kind.rawValue) })
        }
        let german: [String] = ["Öldruck", "Handbremse", "Reifendruck", "Gurt"]
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            let oil = LampName.title(.oilPressure, language) ?? ""
            XCTAssertEqual(inspection.driveStops, [.light(oil)], language)
            let titles: [String] = inspection.warningLights.map(inspection.lampTitle)
            XCTAssertEqual(titles, DemoData.lamps.map { LampName.title($0.kind, language) ?? "" }, language)
            let shown: String = (inspection.driveStops.map(\.text) + inspection.issues.map(\.text)).joined(separator: " ")
            for word in german where language != "de" { XCTAssertFalse(shown.contains(word), "\(language): \(word)") }
            XCTAssertEqual(inspection.handbrakeQuestions, ["Handbremse"], "Antworten laufen weiter über den gespeicherten Namen")
        }
    }

    func testStoredNamesFollowTheKind() {
        func shown(_ name: String, _ kind: LampKind?, _ written: String?, _ language: String) -> String {
            LampName.shown(name, kind: kind, written: written, language: language)
        }
        XCTAssertEqual(shown("Öldruck", .oilPressure, nil, "pl"), "Ciśnienie oleju", "älterer Eintrag")
        XCTAssertEqual(shown("Ciśnienie oleju", .oilPressure, "pl", "de"), "Öldruck")
        XCTAssertEqual(shown("Öldruck", nil, nil, "pl"), "Öldruck", "ohne Kennung nichts raten")
        XCTAssertEqual(shown("Radnabe", .other, "de", "pl"), "Radnabe")
        XCTAssertEqual(shown("Ölkanne", .oilPressure, "de", "de"), "Ölkanne", "gleiche Sprache: wie gelesen")
        XCTAssertEqual(shown("Öldruck zu niedrig! Motor aus", .oilPressure, "de", "en"), "Oil pressure (Öldruck zu niedrig! Motor aus)")
        XCTAssertEqual(shown("Bremse gestört", .brake, nil, "nl"), "Rem (Bremse gestört)")
        XCTAssertEqual(shown("Motor überhitzt", .engine, "de", "es"), "Motor (Motor überhitzt)")
        XCTAssertEqual(shown("Öldruck", .engine, nil, "en"), "Oil pressure", "der Name zählt mehr als die Kennung")
    }

    func testNewLampsRememberTheirLanguageAndOldReportsStayReadable() throws {
        let garage = store()
        let id = garage.startInspection(for: garage.save(Car(name: "A")).id, now: fixedNow).id
        garage.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: ["Kanne"], warningLightColors: ["red"], warningLightKinds: ["oil_pressure"]),
                     station: .interior, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        let seen = try XCTUnwrap(garage.inspection(id))
        XCTAssertEqual(seen.record(.interior).lightLanguages, ["Kanne": LupeLanguage.answerCode])
        XCTAssertEqual(seen.driveStops, [.light("Kanne")])
        var old = seen
        old.update(.interior) { $0.lightLanguages = nil }
        let data = try JSONEncoder().encode(old)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("lightLanguages"))
        XCTAssertEqual(try JSONDecoder().decode(Inspection.self, from: data), old)
    }
}
