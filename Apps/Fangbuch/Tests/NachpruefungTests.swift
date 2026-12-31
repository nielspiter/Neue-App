import XCTest
import CoreLocation
import ImageIO
import SwiftData
import PhotoCore
@testable import Fangbuch

/// Nachprüfung vom 28.12.2026, „Funktion nach Umbau“: N1 bis N6 und K1 bis K6. Jeder Test scheitert am Stand davor.
final class NachpruefungTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func day(_ d: Int, _ m: Int, _ y: Int = 2026, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    private func analysis(_ id: String, _ name: String, latin: String = "", confidence: String = "high") throws -> CatchAnalysis {
        var result = try JSONDecoder().decode(CatchAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult()))
        result.species.speciesID = id
        result.species.commonName = name
        result.species.latinName = latin
        result.species.confidence = confidence
        result.alternatives = []
        return result.cleaned
    }

    private func entry(_ species: FishSpecies, _ length: Double = 30, bait: Bait = .worm, water: String = "", photo: Data? = nil,
                       date: Date = Date(timeIntervalSince1970: 1_780_000_000)) -> Catch {
        ManualEntryView.makeCatch(species: species, region: .by, lengthCm: length, bait: bait, rig: "", water: water, note: "",
                                  released: true, photo: photo, date: date)
    }

    private func confirmed(_ analysis: CatchAnalysis, _ length: Double) -> Catch {
        CatchResultView.makeCatch(analysis: analysis, chosen: analysis.fishSpecies, name: analysis.species.commonName, region: .by,
                                  measure: MeasureDraft(isOn: true, typed: length), bait: .worm, rig: "", water: "", note: "", released: true,
                                  photo: nil, date: day(1, 7))
    }

    private func texts(_ language: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    // MARK: N1 Ohne Adresse der Auswertung

    @MainActor
    func testWithoutAddressThereIsNoExample() throws {
        XCTAssertNil(AppRecipe.demoResult(isShot: false))
        XCTAssertNotNil(AppRecipe.demoResult(isShot: true))
        XCTAssertNil(AppRecipe.demoForThisRun, "Im gewöhnlichen Start gibt es kein Beispiel")
        XCTAssertEqual(AppRecipe.coreTexts["error.notConfigured"], T("core.unavailable"))
        for language in languages {
            XCTAssertFalse(try XCTUnwrap(texts(language)["core.unavailable"], language).isEmpty)
        }
    }

    @MainActor
    func testAnExampleIsNeverSaved() throws {
        let good = try analysis("pike", "Hecht")
        XCTAssertFalse(CatchResultView.canSave(good, isDemo: true, isShot: false))
        XCTAssertTrue(CatchResultView.canSave(good, isDemo: false, isShot: false))
        XCTAssertTrue(CatchResultView.canSave(good, isDemo: true, isShot: true))
    }

    // MARK: N2 Eine Artzuordnung

    /// Jeder Name, den die App in einer ihrer acht Sprachen selbst benutzt, führt zurück zu genau dieser Art.
    func testEveryTitleInEveryLanguageFindsItsSpecies() throws {
        for language in languages {
            let all = try texts(language)
            for species in FishSpecies.allCases where species != .other {
                let title = try XCTUnwrap(all["fish.\(species.rawValue)"], "\(language) \(species)")
                XCTAssertEqual(FishNames.species(named: title), species, "\(language): \(title)")
                XCTAssertEqual(FishNames.species(id: "other", name: title), species, "\(language): \(title)")
            }
        }
    }

    func testSecondNamesAndUnclearNames() {
        let known: [(String, FishSpecies)] = [
            ("Aitel", .chub), ("Döbel/Aitel", .chub), ("Schied", .asp), ("Waller", .catfish), ("Rutte", .burbot), ("Brachse", .bream),
            ("Brachse (Blei)", .bream), ("Plötze", .roach), ("Rotauge", .roach), ("Spiegelkarpfen", .carp), ("Northern pike", .pike),
            ("Pesce persico", .perch), ("Renke", .whitefish), ("Hecht (Esox lucius)", .pike), ("Salmo trutta fario", .brown_trout),
            ("HECHT", .pike)
        ]
        for (name, species) in known { XCTAssertEqual(FishNames.species(named: name), species, name) }
        for name in ["Forelle", "Saibling", "Weißfisch", "trout", "Dorsch", "Hecht, Zander", ""] {
            XCTAssertNil(FishNames.species(named: name), name)
        }
        // Kein Name steht bei zwei Arten.
        var owner: [String: FishSpecies] = [:]
        for (species, lines) in FishNames.table {
            for name in lines.flatMap({ $0.split(separator: "|") }) {
                let key = CatchInsights.speciesKey(String(name))
                XCTAssertTrue(owner[key] == nil || owner[key] == species, "\(name): \(species) und \(String(describing: owner[key]))")
                owner[key] = species
            }
        }
    }

    /// Derselbe Fisch unter vier Namen: eine Art, ein Rekord, dieselbe Schonzeit, dasselbe Schonmaß.
    @MainActor
    func testRecordsAndRulesUseOneSpecies() throws {
        let catches = [confirmed(try analysis("pike", "Hecht"), 70), confirmed(try analysis("other", "Northern pike"), 80),
                       confirmed(try analysis("", "Esox lucius"), 75), confirmed(try analysis("pike", "Flusshecht"), 60)]
        for item in catches {
            XCTAssertEqual(item.fishSpecies, .pike)
            XCTAssertEqual(item.speciesName, FishSpecies.pike.title)
        }
        XCTAssertEqual(CatchInsights.records(catches).count, 1)
        XCTAssertEqual(CatchInsights.records(catches).first?.longestCm, 80)
        XCTAssertEqual(CatchInsights.speciesCount(catches), 1)
        XCTAssertFalse(CatchInsights.isNewRecord(species: try analysis("other", "Flusshecht").speciesName, lengthCm: 78, among: catches))
        let pike = RuleCheck.evaluate(species: .pike, region: .by, date: day(1, 3), length: .measured(70), calendar: calendar)
        let named = RuleCheck.evaluate(species: try analysis("other", "Northern pike").fishSpecies, region: .by, date: day(1, 3),
                                       length: .measured(70), calendar: calendar)
        XCTAssertEqual(named, pike)
        XCTAssertNotNil(named.rule)
    }

    func testContradictionAndInventedConfirmationAreUnsure() throws {
        let mixed = try analysis("perch", "Hecht")
        XCTAssertEqual(mixed.species.confidence, "low")
        XCTAssertEqual(mixed.alternativeSpecies, [.pike])
        XCTAssertEqual(try analysis("pike", "Hecht", confidence: "confirmed").species.confidence, "low")
        XCTAssertEqual(try analysis("pike", "Hecht", confidence: "high").species.confidence, "high")
    }

    /// Aus einem Fisch, den die App nicht kennt, wird nie ein bekannter, auch wenn der lateinische Name danebenliegt. Nennt die Antwort zur
    /// bekannten Kennung einen anderen Namen, gilt deren Regel nur als Vorschlag, und der andere Name bleibt sichtbar.
    @MainActor
    func testAnUnknownFishNeverBecomesAKnownOne() throws {
        for id in ["other", "shark", ""] {
            let cod = try analysis(id, "Dorsch", latin: "Esox lucius")
            XCTAssertEqual(cod.fishSpecies, .other, id)
            XCTAssertEqual(cod.speciesName, "Dorsch", id)
        }
        for latin in ["Gadus morhua", "", "Perca fluviatilis"] {
            let mixed = try analysis("pike", "Dorsch", latin: latin)
            XCTAssertEqual(mixed.species.confidence, "low", latin)
            XCTAssertTrue(mixed.alternatives.contains { $0.name == "Dorsch" }, latin)
            let result = RuleCheck.evaluate(species: mixed.fishSpecies, confidence: mixed.species.confidence,
                                            alternatives: mixed.alternativeSpecies, region: .by, date: day(1, 7), length: .measured(70),
                                            calendar: calendar)
            XCTAssertEqual(result.verdict, .confirmSpecies, latin)
            XCTAssertFalse(VerdictText.isClear(result, length: .measured(70)), latin)
        }
        // Name der App unbekannt, der lateinische stützt die Kennung: kein Widerspruch.
        XCTAssertEqual(try analysis("pike", "Schnöck", latin: "Esox lucius").species.confidence, "high")
    }

    // MARK: N3 Unsichere Art

    /// Ohne bestätigte Art gibt es in keinem Land, an keinem Tag und bei keiner Länge einen Haken, „Entnommen“ als Vorauswahl oder Grün.
    @MainActor
    func testUnconfirmedSpeciesIsNeverClear() {
        for region in FishingRegion.allCases {
            for species in FishSpecies.allCases {
                for confidence in ["high", "medium", "low", ""] {
                    for date in [day(15, 1), day(15, 4), day(1, 7), day(15, 11)] {
                        for length in [LengthInfo.unknown, .measured(30), .measured(120)] {
                            let result = RuleCheck.evaluate(species: species, confidence: confidence, alternatives: [], region: region,
                                                            date: date, length: length, calendar: calendar)
                            let label = "\(region) \(species) \(confidence)"
                            XCTAssertFalse(result.verdict.isGreen, label)
                            XCTAssertFalse(VerdictText.isClear(result, length: length), label)
                            XCTAssertNotEqual(VerdictText.mark(result, length: length, isFree: true, guessed: false), .passes, label)
                            if result.rule != nil {
                                XCTAssertTrue([.confirmSpecies, .protected, .closedSeason, .undersized, .oversized, .checkArea, .borderline]
                                    .contains(result.verdict), "\(label) \(result.verdict)")
                            }
                        }
                    }
                }
            }
        }
    }

    /// Die feste Liste wirkt, obwohl die Auswertung keine Verwechslungsart nennt.
    @MainActor
    func testFixedLookalikesCountWithoutTheAnswer() throws {
        // Bayern: Giebel frei, die Karausche ist ganzjährig geschont.
        func prussian(_ confidence: String) -> RuleOutcome {
            RuleCheck.evaluate(species: .prussian_carp, confidence: confidence, alternatives: [], region: .by, date: day(1, 7),
                               length: .measured(30), calendar: calendar)
        }
        // Die feste Liste gibt einen Hinweis und nie Entwarnung; ein Verbot daraus stünde sonst über fast jeder Forelle.
        for confidence in ["low", "medium"] {
            XCTAssertEqual(prussian(confidence).verdict, .confirmSpecies, confidence)
            XCTAssertEqual(prussian(confidence).mayBeClosed, .crucian_carp, confidence)
            XCTAssertTrue(CatchResultView.asksForSpecies(prussian(confidence)))
            XCTAssertFalse(VerdictText.isClear(prussian(confidence), length: .measured(30)), confidence)
        }
        let high = prussian("high")
        XCTAssertEqual(high.verdict, .confirmSpecies)
        XCTAssertEqual(high.mayBeClosed, .crucian_carp)
        XCTAssertTrue(CatchResultView.asksForSpecies(high))
        let shown = VerdictText(outcome: high, species: .prussian_carp, region: .by, length: .measured(30), date: day(1, 7))
        XCTAssertTrue(shown.notes.contains(T("verdict.lookalike.closed", FishSpecies.crucian_carp.title)))
        let sure = RuleCheck.evaluate(species: .prussian_carp, region: .by, date: day(1, 7), length: .measured(30), calendar: calendar)
        XCTAssertFalse(sure.needsSpecies)
        XCTAssertFalse(CatchResultView.asksForSpecies(sure))
        XCTAssertNil(sure.mayBeClosed)
        // Jede Verwechslungsart steht nur für eine andere Art.
        for species in FishSpecies.allCases {
            XCTAssertFalse(species.lookalikes.contains(species) || species.lookalikes.contains(.other), "\(species)")
        }
    }

    // MARK: N4 Foto aus der Mediathek

    private func picture(_ size: CGFloat = 40) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: size, height: size * 0.75), format: format).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size, height: size))
        }
    }

    private func jpeg(taken: String?, offset: String? = nil, latitude: Double? = nil) throws -> Data {
        let raw = NSMutableData()
        let target = try XCTUnwrap(CGImageDestinationCreateWithData(raw, "public.jpeg" as CFString, 1, nil))
        var info: [CFString: Any] = [:]
        if let taken {
            var exif: [CFString: Any] = [kCGImagePropertyExifDateTimeOriginal: taken]
            if let offset { exif[kCGImagePropertyExifOffsetTimeOriginal] = offset }
            info[kCGImagePropertyExifDictionary] = exif
        }
        if let latitude {
            info[kCGImagePropertyGPSDictionary] = [kCGImagePropertyGPSLatitude: latitude, kCGImagePropertyGPSLatitudeRef: "N",
                                                   kCGImagePropertyGPSLongitude: 11.58732, kCGImagePropertyGPSLongitudeRef: "W"] as [CFString: Any]
        }
        CGImageDestinationAddImage(target, try XCTUnwrap(picture().cgImage), info as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(target))
        return raw as Data
    }

    func testTimeAndRoughPlaceComeFromThePhoto() throws {
        let stamp = PhotoStamp.read(from: try jpeg(taken: "2026:06:01 07:30:00", offset: "+02:00", latitude: 48.13579), now: day(28, 12))
        XCTAssertEqual(stamp.date, ISO8601DateFormatter().date(from: "2026-06-01T07:30:00+02:00"))
        XCTAssertEqual(try XCTUnwrap(stamp.place).latitude, 48.14, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(stamp.place).longitude, -11.59, accuracy: 0.0001)
        XCTAssertEqual(PhotoStamp.read(from: try jpeg(taken: nil), now: day(28, 12)), PhotoStamp.none)
        XCTAssertEqual(PhotoStamp.read(from: Data([1, 2, 3])), PhotoStamp.none)
        let berlin = calendar.timeZone
        XCTAssertEqual(PhotoStamp.date(original: "2026:06:01 12:00:00", offset: nil, now: day(28, 12), timeZone: berlin), day(1, 6))
        // Zukunft, Unsinn und nie gestellte Kamera-Uhr: lieber fragen.
        XCTAssertNil(PhotoStamp.date(original: "2027:06:01 12:00:00", offset: nil, now: day(28, 12), timeZone: berlin))
        XCTAssertNil(PhotoStamp.date(original: "0000:00:00 00:00:00", offset: nil, now: day(28, 12), timeZone: berlin))
        XCTAssertNil(PhotoStamp.date(original: "1980:01:01 00:00:00", offset: nil, now: day(28, 12), timeZone: berlin))
    }

    func testMomentOfAPhoto() {
        let now = day(28, 12)
        let camera = CatchMoment.known(.camera, now: now)
        XCTAssertEqual(camera, CatchMoment(date: now, source: .camera))
        XCTAssertEqual(camera?.isHere, true)
        XCTAssertNil(CatchMoment.known(.library(.none), now: now), "Ohne Aufnahmezeit fragt die App")
        let old = CatchMoment.known(.library(PhotoStamp(date: day(1, 6), place: nil)), now: now)
        XCTAssertEqual(old, CatchMoment(date: day(1, 6), source: .photo))
        XCTAssertEqual(old?.isHere, false, "Kein Wetter und kein Standort von jetzt")
        // Schonzeit nach dem Tag des Fotos, nicht nach heute.
        let spring = CatchMoment.known(.library(PhotoStamp(date: day(1, 3), place: nil)), now: now)!
        XCTAssertEqual(RuleCheck.evaluate(species: .pike, region: .by, date: spring.date, length: .measured(70), calendar: calendar).verdict,
                       .closedSeason)
    }

    func testOriginOfAPhoto() {
        let small = picture()
        let stamp = PhotoStamp(date: day(1, 6), place: nil)
        XCTAssertEqual(PhotoOrigin.of(small, picked: LibraryPhoto(image: small, stamp: stamp), isShot: false), .library(stamp))
        // Mediathek-Knopf der Kamera: verkleinert, Zeit verloren.
        XCTAssertEqual(PhotoOrigin.of(small, picked: nil, isShot: false), .library(.none))
        XCTAssertEqual(PhotoOrigin.of(small, picked: nil, isShot: true), .camera)
        // Aufnahme der Kamera: volle Größe oder gedreht.
        XCTAssertEqual(PhotoOrigin.of(picture(2100), picked: nil, isShot: false), .camera)
        let turned = UIImage(cgImage: small.cgImage!, scale: 1, orientation: .right)
        XCTAssertEqual(PhotoOrigin.of(turned, picked: LibraryPhoto(image: small, stamp: stamp), isShot: false), .camera)
    }

    func testPlaceOfThePhotoStaysPrivateAndBelongsToItsTime() {
        let place = PhotoStamp.Place(latitude: 48.14, longitude: 11.59)
        let stamp = PhotoStamp(date: day(1, 6), place: place)
        XCTAssertEqual(CatchMoment.place(from: stamp, for: day(1, 6)), place)
        XCTAssertNil(CatchMoment.place(from: stamp, for: day(5, 6)))
        let item = entry(.pike, 70, water: "See", date: day(1, 6))
        item.store(photoPlace: place)
        XCTAssertTrue(item.placeFromPhoto)
        XCTAssertFalse(item.sharingText(withWater: true).contains("48"))
        XCTAssertFalse(CatchBackup.table([item]).contains("48.14") || CatchBackup.table([item]).contains("48,14"))
        item.correct(date: day(5, 6))
        XCTAssertEqual(item.latitude, 48.14)
    }

    /// Wird der Tag berichtigt, passen Wetter und Standort von damals nicht mehr.
    func testChangedDayDropsAutomaticWeatherAndPlace() {
        let snapshot = CatchWeather.Snapshot(temperatureC: 12, pressureHPa: 1010, sky: .rain, trend: .falling)
        let place = CLLocationCoordinate2D(latitude: 48.14, longitude: 11.58)
        let near = entry(.pike, 70, date: day(1, 7))
        near.apply(snapshot, coordinate: place)
        near.correct(date: day(1, 7).addingTimeInterval(1800))
        XCTAssertTrue(near.hasWeather)
        XCTAssertNotNil(near.latitude)
        near.correct(date: day(20, 6))
        XCTAssertFalse(near.hasWeather)
        XCTAssertNil(near.latitude)
        XCTAssertNil(near.pressureHPa)
        // Selbst eingetragen bleibt.
        let own = entry(.pike, 70, date: day(1, 7))
        own.weatherTempC = 9
        own.correct(date: day(20, 6))
        XCTAssertEqual(own.weatherTempC, 9)
        XCTAssertTrue(CatchWeather.isFresh(day(1, 7), now: day(1, 7).addingTimeInterval(3600)))
        XCTAssertFalse(CatchWeather.isFresh(day(1, 6), now: day(1, 7)))
    }

    // MARK: N6 Datenschutz-Datei

    func testPrivacyFileNamesFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(NSDictionary(contentsOf: url))
        let data = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        for kind in ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID",
                     "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeCoarseLocation"] {
            let entry = try XCTUnwrap(data.first { $0["NSPrivacyCollectedDataType"] as? String == kind }, kind)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeLinked"] as? Bool, false, kind)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeTracking"] as? Bool, false, kind)
        }
        let types = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: types.map {
            ($0["NSPrivacyAccessedAPIType"] as? String ?? "", $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [])
        })
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
    }

    // MARK: K1 bis K6

    /// Knapp unter dem Schonmaß steht nie das Schonmaß selbst da.
    @MainActor
    func testMeasuredLengthIsNeverRoundedUp() {
        XCTAssertEqual(CatchInsights.exact(49.8), 49.8.oneDecimal)
        XCTAssertEqual(CatchInsights.exact(50), 50.0.whole)
        XCTAssertEqual(CatchInsights.exact(0.29), CatchInsights.exact(0.290_000_1))
        for value in [49.76, 49.8, 49.96, 49.99, 49.999] {
            XCTAssertNotEqual(CatchInsights.exact(value), 50.0.whole, "\(value)")
            XCTAssertNotEqual(CatchTable.cmText(lengthCm: value, measured: true), 50.0.whole, "\(value)")
            XCTAssertNotEqual(LengthEntry.format(value), 50.0.whole, "\(value)")
            XCTAssertEqual(RuleCheck.evaluate(species: .pike, region: .by, date: day(1, 7), length: .measured(value), calendar: calendar).verdict,
                           .undersized, "\(value)")
        }
        XCTAssertEqual(CatchTable.spanText(48.9...55.1).low, 48.5.oneDecimal)
        XCTAssertEqual(CatchTable.spanText(48.9...55.1).high, 55.5.oneDecimal)
        XCTAssertEqual(LengthEntry.stepped(49.8, up: true), 50)
        XCTAssertEqual(LengthEntry.stepped(49.8, up: false), 49.5)
    }

    func testSeasonListJoinsSpellingsOfOneWater() {
        let items = [entry(.pike, 70, water: "ammersee", date: day(1, 6)), entry(.perch, 30, water: "Ammersee ", date: day(2, 6))]
        let lines = CatchInsights.seasonList(items, year: 2026, calendar: calendar).components(separatedBy: "\n")
        XCTAssertEqual(lines.filter { CatchInsights.speciesKey($0) == "ammersee" }, ["Ammersee"])
    }

    func testTiesNameBothOrNobody() {
        XCTAssertEqual(CatchInsights.leaders([("a", 2), ("b", 2), ("c", 1)]), ["a", "b"])
        XCTAssertEqual(CatchInsights.leaders([("a", 3), ("b", 2)]), ["a"])
        XCTAssertEqual(CatchInsights.leaders([("a", 1), ("b", 1), ("c", 1)]), [])
        XCTAssertEqual(CatchInsights.leaders([("a", 0), ("b", 0)]), [])
        let tie = [entry(.perch, bait: .worm, water: "See"), entry(.perch, bait: .spinner, water: "See")]
        XCTAssertEqual(Set(CatchInsights.bestBaits(tie)), [.worm, .spinner])
        XCTAssertNil(CatchInsights.bestBait(for: FishSpecies.perch.title, in: tie))
        XCTAssertTrue(WaterGuide.baits(tie).isEmpty)
        XCTAssertNil(CatchInsights.waterStats(tie).first?.bestBait)
        let others = [entry(.perch, bait: .other), entry(.perch, bait: .other), entry(.perch, bait: .worm)]
        XCTAssertTrue(CatchInsights.bestBaits(others).isEmpty)
        XCTAssertNil(CatchInsights.bestBait(for: FishSpecies.perch.title, in: others))
    }

    /// Der Knopf steht oben neben dem Titel, der Satz darf nicht nach unten schicken.
    func testEmptyProfilePointsToTheTop() throws {
        let top = ["de": "oben", "en": "top", "fr": "haut", "es": "arriba", "it": "alto", "pt": "cima", "nl": "bovenaan", "pl": "u góry"]
        for language in languages {
            let text = try XCTUnwrap(texts(language)["me.summary.empty"], language)
            XCTAssertTrue(text.contains(try XCTUnwrap(top[language])), text)
        }
    }

    @MainActor
    func testMeasuringStartsEmpty() {
        XCTAssertEqual(CatchResultView.measureStart(MeasureDraft()), 0)
        XCTAssertEqual(CatchResultView.measureStart(MeasureDraft(isOn: true, typed: 63.5)), 63.5)
    }

    /// Tausend Fänge mit Foto sichern und zurückholen.
    @MainActor
    func testThousandCatchesWithPhotosSurviveTheBackup() throws {
        let photo = Data((0..<60_000).map { UInt8(truncatingIfNeeded: $0 &* 31) })
        let start = day(1, 1, 2024)
        let items = (0..<1000).map { entry(.perch, 30, photo: photo, date: start.addingTimeInterval(Double($0) * 3600)) }
        items[0].store(photoPlace: PhotoStamp.Place(latitude: 48.14, longitude: 11.59))
        let data = try CatchBackup.encode(CatchBackup.make(items, profile: AnglerProfile(region: .by), clubRules: [:]))
        let target = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        XCTAssertEqual(try CatchBackup.restore(CatchBackup.decode(data), into: target.mainContext), .init(added: 1000, skipped: 0))
        let read = try target.mainContext.fetch(FetchDescriptor<Catch>())
        XCTAssertEqual(read.count, 1000)
        XCTAssertTrue(read.allSatisfy { $0.photo == photo })
        XCTAssertEqual(read.filter(\.placeFromPhoto).count, 1)
    }

    /// Sicherungen aus älteren Fassungen kennen die neuen Felder nicht und bleiben lesbar.
    func testOldBackupStaysReadable() throws {
        let data = try CatchBackup.encode(CatchBackup.make([entry(.pike, 70)], profile: AnglerProfile(region: .by), clubRules: [:]))
        var file = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        for (key, value) in file {
            guard var records = value as? [[String: Any]] else { continue }
            for index in records.indices { records[index]["placeFromPhoto"] = nil; records[index]["autoDate"] = nil }
            file[key] = records
        }
        let old = try CatchBackup.decode(JSONSerialization.data(withJSONObject: file))
        XCTAssertEqual(old.region, "by")
    }
}
