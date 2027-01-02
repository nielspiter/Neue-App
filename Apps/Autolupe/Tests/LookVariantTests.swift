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

    /// Vor dem ersten Foto: Die Tafel beginnt vorn, alle anderen Stellen sind offen.
    func testBoardBeforeTheFirstPhoto() {
        let inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertEqual(mark(.front, inspection), .next)
        for station in StationID.allCases where station != .front {
            XCTAssertEqual(mark(station, inspection), .open, station.rawValue)
        }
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

    /// Unterwegs gibt die Garage die Höhe vor; auch die niedrigste lässt jede Reihe tippbar.
    func testLowestBoardStaysTappable() {
        XCTAssertEqual(BoardSizes.height(screen: 590), 248)
        let sizes = BoardSizes(area: CGSize(width: 335, height: GarageFit.lowest), gap: 6)
        for station in StationID.allCases { XCTAssertGreaterThanOrEqual(sizes.size(station).height, 44, station.rawValue) }
        XCTAssertEqual(sizes.car, sizes.size(.sideL))
    }

    // MARK: Der wichtigste Schaden groß

    /// SE, gängige Größe, Air: Tafel oder Karte passen mit dem Text in den ersten Blick; sehr lange Hinweise schieben sie darunter.
    func testPictureLeavesRoomForWords() {
        for (viewport, texts) in [(CGFloat(516), CGFloat(170)), (620, 190), (671, 190)] {
            let fit = GarageFit(viewport: viewport, texts: texts)
            XCTAssertTrue(fit.isWhole)
            XCTAssertGreaterThanOrEqual(fit.height, GarageFit.lowest)
            XCTAssertLessThanOrEqual(fit.height + texts + GarageFit.rest, viewport)
        }
        XCTAssertGreaterThan(GarageFit(viewport: 671, texts: 190).height, 330)
        let long = GarageFit(viewport: 516, texts: 420)
        XCTAssertFalse(long.isWhole)
        XCTAssertGreaterThanOrEqual(long.height, GarageFit.lowest)
    }

    /// Das randlose Foto füllt genau den Rest über dem Text, auch auf dem SE mit drei Schäden; zusammen nie mehr als der erste Blick.
    func testDamagePhotoTakesTheRest() {
        // Sichtbare Höhe über dem Knopf samt Streifen hinter der Uhr, Text, Breite, Höhe hinter der Uhr.
        let cases: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(536, 250, 375, 20), (536, 300, 375, 20), (679, 245, 393, 59), (679, 340, 393, 59), (740, 245, 440, 62)]
        for (viewport, texts, width, clock) in cases {
            let fit = DamageFit(viewport: viewport, texts: texts, width: width, clock: clock)
            XCTAssertTrue(fit.isWhole, "\(viewport), \(texts)")
            XCTAssertGreaterThanOrEqual(fit.height, DamageFit.lowest + clock)
            XCTAssertLessThanOrEqual(fit.height, width * DamageFit.tallest)
            XCTAssertLessThanOrEqual(fit.height + texts, viewport)
            // Kapseln, Ring und Schild liegen übereinander, nicht aufeinander.
            XCTAssertGreaterThanOrEqual(fit.height - clock - DamageHero.head - 40, SpotFrame.ring)
        }
        XCTAssertEqual(DamageFit(viewport: 536, texts: 300, width: 375, clock: 20).height, 236)
        let long = DamageFit(viewport: 536, texts: 480, width: 375, clock: 20)
        XCTAssertFalse(long.isWhole)
        XCTAssertEqual(long.height, DamageFit.lowest + 20)
    }

    /// „Keine Funde“ ist kein Urteil über das Auto: Die Einschränkung steht in jeder Sprache als eigener, kräftiger Satz da.
    func testNoFindingsKeepsItsLimit() {
        let text: String = T("report.noFindings", 12)
        let words = NoFindingsText.parts(text)
        XCTAssertEqual(words.first + words.rest, text)
        XCTAssertTrue(words.first.contains("12"))
        XCTAssertFalse(words.rest.isEmpty)
        XCTAssertEqual(NoFindingsText.parts("Ohne Punkt").rest, "Ohne Punkt")
    }

    /// „Nicht weiterfahren“: Tafel oder Karte stehen unter Taste und Warnungen und nehmen nur, was übrig ist; sonst beginnen sie tiefer.
    func testStopPictureNeverPushesWarningsOut() {
        for screen in [CGFloat(590), 700, 753] {
            for texts in stride(from: CGFloat(200), through: 760, by: 10) {
                let fit = StopFit(screen: screen, texts: texts)
                XCTAssertGreaterThanOrEqual(fit.height, GarageFit.lowest, "die Reihen bleiben tippbar")
                if fit.isWhole {
                    XCTAssertLessThanOrEqual(StopFit.head + texts + StopFit.gap + fit.height, screen)
                } else {
                    XCTAssertLessThan(screen - StopFit.head - texts - StopFit.gap - StopFit.air, GarageFit.lowest)
                    XCTAssertLessThanOrEqual(fit.height, 320)
                }
            }
        }
        XCTAssertTrue(StopFit(screen: 753, texts: 420).isWhole)
        XCTAssertFalse(StopFit(screen: 590, texts: 420).isWhole)
    }

    /// Jede fahrverbietende Warnung steht offen da und nennt ihre Leuchte und „nicht fahren“, in jeder Sprache.
    func testOpenWarningsSayDoNotDrive() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        let words: [String: [String]] = ["de": ["nicht fahren", "nicht weiterfahren"], "en": ["do not drive"], "es": ["no conduzcas", "no sigas"],
                                         "fr": ["ne roulez pas", "ne repartez pas"], "it": ["non guidare", "non proseguire"],
                                         "nl": ["niet rijden", "rijd dan niet", "niet verder"], "pl": ["nie jedź"],
                                         "pt": ["não conduza", "não continue"]]
        let limits: [StationIssue] = [.stopLights(["X"]), .blinkingLights(["X"]), .handbrakeLights(["X"]), .manualLights(["X"]), .unknownLights(["X"])]
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            let accepted: [String] = words[language] ?? []
            for issue in limits {
                XCTAssertTrue(issue.limitsDriving, language)
                let text: String = issue.text
                XCTAssertTrue(text.contains("X"), language)
                XCTAssertTrue(accepted.contains { text.contains($0) }, "\(language): \(text)")
            }
        }
        for issue in [StationIssue.warningLights(["X"]), .lowTread] { XCTAssertFalse(issue.limitsDriving) }
    }

    /// Unter „Nicht weiterfahren“ stehen alle Schäden in einer Zeile; keiner fällt still weg.
    func testFoundLineCountsEveryDamage() {
        XCTAssertNil(StationText.found([]))
        XCTAssertEqual(StationText.found(["A"]), "A")
        XCTAssertEqual(StationText.found(["A", "B"]), "A, B")
        XCTAssertEqual(StationText.found(["A", "B", "C", "D"]), "A, B " + T("garage.more", 2))
    }

    /// „Was jetzt zu tun ist“: in jeder Sprache vollständig, zuerst stehen lassen; die Frage zur Handbremse nur bei der Bremsleuchte.
    func testStopStepsAreComplete() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            let plain: [String] = DriveStop.steps([.light("X")])
            XCTAssertEqual(plain.count, 4, language)
            XCTAssertEqual(plain.first, T("stop.step.stand"), language)
            XCTAssertFalse(plain.contains { $0.hasPrefix("stop.") }, "\(language): Text fehlt")
            let brake: [String] = DriveStop.steps([.brakeLight("X")])
            XCTAssertEqual(brake.count, 5, language)
            XCTAssertTrue(brake.contains(T("stop.handbrake")), language)
        }
    }

    /// Was „nicht fahren“ sagt, steht ganz da, alles andere hat seine Zeile. Zusammen fehlt nichts.
    func testStopKeepsEveryWarning() throws {
        let garage = store()
        DemoData.seed(into: garage, doubt: true, now: fixedNow)
        let car = try XCTUnwrap(garage.currentCar)
        let inspection = try XCTUnwrap(garage.latestInspection(for: car.id))
        XCTAssertFalse(inspection.driveStops.isEmpty)
        let beside: [StationIssue] = inspection.issuesBesideStop
        XCTAssertEqual(beside.count + inspection.issues.filter(\.isStop).count, inspection.issues.count)
        XCTAssertEqual(beside.filter(\.limitsDriving).count, 2, "Handbremse und Reifendruck")
        XCTAssertEqual(beside.filter { !$0.limitsDriving }.count, 1, "Airbag")
        XCTAssertEqual(inspection.uncheckedStations, [.tires])
        XCTAssertFalse(DriveStop.blink("X").namesWorkshop)
        for stop in [DriveStop.light("X"), .brakeLight("X"), .brake("X"), .tire("X")] { XCTAssertTrue(stop.namesWorkshop) }
    }

    /// „Biete … weniger“ nennt den Betrag, die Zeile darunter den verlangten Preis, in jeder Sprache.
    func testRoomNamesTheAskingPrice() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            XCTAssertTrue(T("garage.room.of", "12.900 €").contains("12.900 €"), language)
            XCTAssertTrue(T("garage.room.together", 3).contains("3"), language)
            XCTAssertTrue(T("garage.room", "500–900 €").contains("500–900 €"), language)
        }
    }

    /// Dreht jemand die Breite oder fehlt ein Maß noch, bleibt jede Höhe brauchbar.
    func testHeightsStayUsableWithoutMeasurements() {
        XCTAssertEqual(DamageFit(viewport: 200, texts: 0, width: 0, clock: 0).height, DamageFit.lowest)
        XCTAssertGreaterThanOrEqual(GarageFit(viewport: 0, texts: 0).height, GarageFit.lowest)
        let empty = SpotFrame(image: .zero, box: .zero, spot: CGPoint(x: 0.5, y: 0.5), top: 79, bottom: 40)
        XCTAssertNil(empty.ring)
    }

    /// Warnungen in zwei Stufen verlieren kein Wort, in keiner Sprache.
    func testNoticesKeepEveryWord() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            let stops: [DriveStop] = [.light("X"), .brakeLight("X"), .blink("X"), .brake("X"), .tire("X")]
            let issues: [StationIssue] = [.handbrakeLights(["X"]), .manualLights(["X"]), .unknownLights(["X"]), .warningLights(["X"]), .lowTread]
            for text in stops.map(\.text) + issues.map(\.text) {
                let words = NoticeWords(text)
                XCTAssertEqual([words.head, words.rest].compactMap { $0 }.joined(separator: " "), text, language)
            }
            for stop in stops {
                let words = NoticeWords(stop.text)
                XCTAssertTrue(words.head.contains("X"), "\(language): Ursache im ersten Satz")
                XCTAssertNotNil(words.rest, language)
            }
        }
    }

    /// Das Foto füllt die ganze Fläche, und die Stelle liegt immer im Ring, auch am Rand eines Hoch- oder Querformats.
    func testRingAlwaysHoldsTheSpot() throws {
        let images: [CGSize] = [CGSize(width: 1040, height: 780), CGSize(width: 780, height: 1040)]
        let boxes: [(CGSize, CGFloat)] = [(CGSize(width: 375, height: 194), 76), (CGSize(width: 375, height: 280), 76), (CGSize(width: 393, height: 393), 115)]
        let places: [CGFloat] = [0.02, 0.2, 0.354, 0.554, 0.8, 0.98]
        for image in images {
            for (box, top) in boxes {
                for x in places {
                    for y in places {
                        let frame = SpotFrame(image: image, box: box, spot: CGPoint(x: x, y: y), top: top, bottom: 40)
                        XCTAssertLessThanOrEqual(frame.photo.minX, 0.5, "kein leerer Rand")
                        XCTAssertLessThanOrEqual(frame.photo.minY, 0.5, "kein leerer Rand")
                        XCTAssertGreaterThanOrEqual(frame.photo.maxX, box.width - 0.5, "kein leerer Rand")
                        XCTAssertGreaterThanOrEqual(frame.photo.maxY, box.height - 0.5, "kein leerer Rand")
                        let ring: CGPoint = try XCTUnwrap(frame.ring)
                        let spotX: CGFloat = frame.photo.minX + x * frame.photo.width
                        let spotY: CGFloat = frame.photo.minY + y * frame.photo.height
                        XCTAssertLessThanOrEqual(hypot(ring.x - spotX, ring.y - spotY), SpotFrame.ring / 2, "\(x), \(y)")
                    }
                }
            }
        }
    }

    /// Stelle in der Bildmitte: Der Ring steht frei zwischen den Kapseln und dem Schild, auf kleinem und gängigem iPhone.
    func testRingStaysClearOfPillsAndLabel() throws {
        let image = CGSize(width: 1040, height: 780)
        for (box, top) in [(CGSize(width: 375, height: 236), CGFloat(76)), (CGSize(width: 393, height: 393), 115)] {
            for y in [CGFloat(0.4), 0.554, 0.7] {
                let frame = SpotFrame(image: image, box: box, spot: CGPoint(x: 0.354, y: y), top: top, bottom: 40)
                let ring: CGPoint = try XCTUnwrap(frame.ring)
                XCTAssertGreaterThanOrEqual(ring.y - SpotFrame.ring / 2, top, "\(box.height), \(y)")
                XCTAssertLessThanOrEqual(ring.y + SpotFrame.ring / 2, box.height - 40, "\(box.height), \(y)")
            }
        }
    }

    /// Ohne bekannte Stelle: kein Ring, das Foto liegt mittig.
    func testWithoutSpotThereIsNoRing() {
        let frame = SpotFrame(image: CGSize(width: 1040, height: 780), box: CGSize(width: 393, height: 393), spot: nil, top: 115, bottom: 40)
        XCTAssertNil(frame.ring)
        XCTAssertEqual(frame.photo.midX, 196.5, accuracy: 0.5)
    }

    func testLabelNamesDoubtAndFurtherDamage() throws {
        var finding = try XCTUnwrap(complete().counted.first)
        XCTAssertNil(DamageHero.detail(finding, others: 0))
        XCTAssertEqual(DamageHero.detail(finding, others: 2), T("garage.more", 2))
        finding.confidenceRaw = "low"
        let text: String = try XCTUnwrap(DamageHero.detail(finding, others: 1))
        XCTAssertTrue(text.contains(finding.confidence.title))
        XCTAssertTrue(text.contains(T("garage.more", 1)))
    }

    /// Zwei weitere Funde stehen mit Nummer in der Liste, der Rest als Zahl im Schild; zusammen fehlt keiner.
    func testNumberedDamageIsNeverLost() {
        XCTAssertEqual([0, 1, 2, 5].map { DamageHero.named(others: $0) }, [0, 1, 2, 2])
        XCTAssertEqual(DamageHero.named(others: -1), 0)
    }

    /// Lange Wörter werden kleiner statt im Wort zu brechen.
    func testLongWordsInTheLabelShrink() {
        XCTAssertEqual(DamageHero.wordSize("Riss", width: 140, largest: 15), 15)
        let long: CGFloat = DamageHero.wordSize("Scheinwerferverglasung gerissen", width: 140, largest: 15)
        XCTAssertLessThan(long, 15)
        XCTAssertGreaterThanOrEqual(long, 9)
    }

    /// Beispiele der Bildschirmfotos zeigen wirklich, was sie sollen.
    func testSpecialSamplesShowTheirState() throws {
        func first(_ special: DemoData.Special) throws -> (GarageStore, Inspection) {
            let garage = store()
            DemoData.seed(into: garage, special: special, now: fixedNow)
            let car = try XCTUnwrap(garage.currentCar)
            let inspection = try XCTUnwrap(garage.latestInspection(for: car.id))
            XCTAssertTrue(inspection.isComplete)
            return (garage, inspection)
        }
        XCTAssertEqual(try first(.clean).1.remarkCount, 0)
        let many = try first(.many).1
        XCTAssertEqual(many.counted.count, 3)
        XCTAssertEqual(many.counted.first?.station, .fenderFR)
        // Der Betrag ist die Summe: Das steht dabei, sobald er mehr als einen Schaden umfasst.
        let all = CarSums(findings: many.findings, asking: 12_900)
        XCTAssertEqual(all.damages, 3)
        XCTAssertEqual(all.togetherText, T("garage.room.together", 3))
        let single = CarSums(findings: Array(many.counted.prefix(1)), asking: 12_900)
        XCTAssertNil(single.togetherText)
        XCTAssertGreaterThan(all.high, single.high)
        let left = try first(.left)
        let damage = try XCTUnwrap(left.1.counted.first)
        XCTAssertEqual(damage.station, .sideL)
        XCTAssertNotNil(left.0.image(of: damage, in: left.1))
        XCTAssertLessThan(LensItem.items(left.1, image: { _ in nil }).first?.map.x ?? 100, 50)
        let bare = try first(.nophoto)
        XCTAssertNil(bare.0.image(of: try XCTUnwrap(bare.1.counted.first), in: bare.1))
    }

    // MARK: Schrift in den Kacheln

    /// Der Fall vom Gerät: „Waarschuw…“. Jeder Name, jeder Stand und jede Station steht in jeder Sprache ganz da, nie unter 10 Punkt,
    /// auch auf dem SE.
    func testWordsAreNeverCutInAnyLanguage() {
        let defaults = UserDefaults.standard
        let before = LupeLanguage.current
        defer { defaults.set(before, forKey: LupeLanguage.key) }
        let area = CGSize(width: 335, height: 248)
        let plain = BoardSizes(area: area, gap: 6)
        for language in languages {
            defaults.set(language, forKey: LupeLanguage.key)
            var words: [String] = Finding.kinds.map { T("kind.\($0)") }
            words += [T("kind.warning_light"), T("state.check"), T("state.flag"), T("state.unchecked")]
            for word in words {
                for size in [plain.size(.fenderFL), plain.size(.interior)] {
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
