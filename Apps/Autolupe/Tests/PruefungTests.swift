import XCTest
import UIKit
import PhotoCore
@testable import Autolupe

/// Prüfung vom 28.12.2026: nicht geprüft, nicht weiterfahren, nachmessen, derselbe Schaden, kein Beispiel als Ergebnis, ehrliches Datenblatt.
final class PruefungTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_797_000_000) // 11.12.2026
    private var languages: [String] { LupeLanguage.codes.filter { !$0.isEmpty } }

    /// Rundgang, bei dem alles wirklich zu beurteilen war.
    private func judged(_ stations: [StationID] = StationID.allCases) -> Inspection {
        var inspection = Inspection(carID: UUID(), started: now)
        for station in stations {
            inspection.update(station) {
                $0.done = true
                if station == .tires { ($0.treadFrontMm, $0.treadRearMm) = (6, 6) }
                if station == .interior { $0.odometerKm = 90_000 }
            }
        }
        return inspection
    }

    private func found(_ station: StationID, _ title: String = "Fund", kind: String = "scratch", _ severity: Severity = .major, _ confidence: String = "high",
                       _ low: Double = 100, _ high: Double = 200, part: String? = nil, side: String? = nil) -> Finding {
        var finding = Finding(station: station, title: title, kind: kind, severity: severity, confidenceRaw: confidence, reason: "", question: "",
                              discountLow: low, discountHigh: high)
        finding.part = part
        finding.side = side
        return finding
    }

    private func with(_ findings: [Finding]) -> Inspection {
        var inspection = judged()
        inspection.findings = findings
        return inspection
    }

    private func pdf(_ inspection: Inspection, _ car: Car = Car(name: "Golf")) -> [String] {
        ReportExport.blocks(inspection: inspection, car: car).flatMap { block -> [String] in
            switch block {
            case .heading(let t), .paragraph(let t), .note(let t): return [t]
            case .keyValues(let rows): return rows.map { $0.0 + ": " + $0.1 }
            case .table(let table): return table.rows.map { $0.joined(separator: " | ") }
            default: return []
            }
        }
    }

    private func table(_ language: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    @MainActor
    private func freshStore() -> GarageStore {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("autolupe-test-\(UUID().uuidString)", isDirectory: true)
        addTeardownBlock { _ = try? FileManager.default.removeItem(at: dir) }
        return GarageStore(directory: dir)
    }

    // MARK: R1 „Nichts aufgefallen“ nur für Beurteiltes

    @MainActor
    func testUnseenTreadAndDisplayAreNotChecked() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        for station in StationID.allCases {
            store.apply(StationAnalysis(summary: "Alles gut."), station: station, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
        }
        var seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.state(.tires), .unchecked)
        XCTAssertEqual(seen.state(.interior), .unchecked)
        XCTAssertEqual(seen.state(.front), .clear)
        XCTAssertEqual(seen.clearCount, 10)
        XCTAssertEqual(Rules.verdict(seen), .tooEarly, "Schlüsselstationen nicht beurteilt")
        XCTAssertEqual(StationText.verdict(seen, .tires), T("result.verdict.unchecked"))
        XCTAssertEqual(StationText.lastResult(seen, .tires), T("gap.tread"))
        XCTAssertFalse(StationText.lastResult(seen, .interior)?.contains(T("result.verdict.clear")) ?? true)
        let text = pdf(seen)
        XCTAssertTrue(text.contains(T("report.unchecked")))
        XCTAssertTrue(text.contains(StationID.tires.title + ": " + T("gap.tread")))
        XCTAssertTrue(text.contains(StationID.interior.title + ": " + T("gap.lights")))
        XCTAssertFalse(text.contains(T("verdict.ok")))

        store.apply(StationAnalysis(treadVisible: true, treadFrontMm: 6), station: .tires, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.gaps(at: .tires), [.treadRear], "nur eine Achse gesehen")
        store.apply(StationAnalysis(treadVisible: true, treadFrontMm: 6, treadRearMm: 6), station: .tires, images: [], to: id, isDemo: false,
                    countsAnalysis: false, now: now)
        store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000), station: .interior, images: [], to: id, isDemo: false,
                    countsAnalysis: false, now: now)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertTrue(seen.uncheckedLines.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .unremarkable)
    }

    func testTipWithoutFindingMeansNotChecked() {
        var inspection = judged()
        inspection.update(.front) { $0.retakeTip = "Spiegelung, bitte schräg." }
        XCTAssertEqual(inspection.state(.front), .unchecked)
        inspection.findings = [found(.front)]
        XCTAssertEqual(inspection.state(.front), .flag, "neben einem Fund ist der Tipp nur ein Wunsch")
        XCTAssertTrue(inspection.gaps(at: .front).isEmpty)
        XCTAssertNil(inspection.openTip(at: .front))
    }

    func testUncheckedIsNeverAnAdvantageInTheComparison() {
        var blind = judged()
        blind.update(.tires) { ($0.treadFrontMm, $0.treadRearMm) = (nil, nil) }
        let honest = with([found(.front)])
        XCTAssertNil(Rules.lightestFindings([blind, honest]))
        // Auch an einer Nebenstation: Dort ist beim anderen Auto ein Kratzer gefunden, hier war nichts zu erkennen.
        var blurred = judged()
        blurred.update(.front) { $0.retakeTip = "Unscharf." }
        XCTAssertNil(Rules.lightestFindings([blurred, honest]))
        let cheap = [blurred, honest].map { (inspection: $0, sums: CarSums(findings: $0.findings, asking: $0.id == blurred.id ? 8_000 : 12_000)) }
        XCTAssertNil(Rules.lowestPrice(cheap))
        let clean = judged()
        XCTAssertEqual(Rules.lightestFindings([clean, honest]), clean.id, "gleich viel beurteilt: Der Hinweis steht")
        XCTAssertEqual(StationText.count(blurred), T("report.partly"), "nicht „ohne Fund“")
        XCTAssertEqual(StationText.compareNotes(blurred), [T("compare.unchecked", 1)])
        XCTAssertEqual(StationText.count(judged()), Fmt.findings(0))
        XCTAssertTrue(StationText.compareNotes(judged()).isEmpty)
    }

    func testStateTitlesDifferInEveryLanguage() throws {
        for language in languages {
            let texts = try table(language)
            let titles = try ["state.clear", "state.unchecked", "state.open", "state.check"].map { try XCTUnwrap(texts[$0]) }
            XCTAssertEqual(Set(titles).count, 4, language)
        }
    }

    // MARK: R2 Rote Leuchten und Bremse

    func testRedLampsAreFixedInTheApp() {
        let stop = ["Öldruck", "Oeldruck", "Motoröl", "Bremse", "Bremsflüssigkeit", "Kühlmitteltemperatur", "Batterie", "Ladekontrolle",
                    "Motor überhitzt", "STOP", "Rote Warnleuchte", "ABS und Bremse", "ABS, Bremse", "Oil pressure", "Brake", "Coolant temperature", "Battery charging",
                    "Pression d'huile", "Frein", "Température du liquide de refroidissement", "Batterie", "Presión de aceite", "Freno", "Batería",
                    "Pressione olio", "Freni", "Temperatura refrigerante", "Pressão do óleo", "Travão", "Bateria", "Oliedruk", "Rem", "Remsysteem", "Accu",
                    "Koelvloeistof", "Ciśnienie oleju", "Hamulec", "Akumulator", "Temperatura płynu chłodzącego"]
        for name in stop { XCTAssertEqual(WarningLamp.level(name), .stop, name) }
        let check = ["Airbag", "ABS", "ESP", "Motorkontrollleuchte", "Check engine", "Reifendruck", "Gurt", "Bremsbelag", "Bremsassistent", "Brake assist",
                     "Start-Stopp", "Schlüsselbatterie", "Tür offen", "Voyant moteur", "Partikelfilter", "Service", "Motor gelb", "Opony"]
        for name in check { XCTAssertEqual(WarningLamp.level(name), .check, name) }
        for name in ["", "Symbol links oben", "Kontrolle", "Unbekannt"] { XCTAssertEqual(WarningLamp.level(name), .unknown, name) }
        XCTAssertTrue(WarningLamp.isBrake("Bremse"))
        XCTAssertFalse(WarningLamp.isBrake("ABS"))
        XCTAssertFalse(WarningLamp.isBrake("Öldruck"))
    }

    func testRedLampStopsEverywhereAndYellowDoesNot() {
        var red = judged()
        red.update(.interior) { $0.warningLights = ["Öldruck", "Airbag"] }
        XCTAssertEqual(red.driveStops, [.light("Öldruck")])
        XCTAssertEqual(Rules.verdict(red), .doNotDrive)
        XCTAssertEqual(red.state(.interior), .flag)
        XCTAssertEqual(StationText.verdict(red, .interior), T("stop.title"))
        XCTAssertTrue(StationText.lastResult(red, .interior)?.hasPrefix(T("stop.light", "Öldruck")) ?? false)
        XCTAssertEqual(red.issues(at: .interior), [.stopLights(["Öldruck"]), .warningLights(["Airbag"])])
        XCTAssertNotEqual(Rules.lightestFindings([red, with([found(.front)])]), red.id, "nie hervorgehoben")
        XCTAssertTrue(StationText.compareNotes(red).contains(T("stop.title")))
        let text = pdf(red)
        XCTAssertEqual(text.first, T("verdict.stop"))
        XCTAssertEqual(text.dropFirst().first, T("stop.mark") + ": " + T("stop.title"), "steht vor allem anderen")
        XCTAssertTrue(text.contains(T("stop.light", "Öldruck")))

        var yellow = judged()
        yellow.update(.interior) { $0.warningLights = ["Airbag"] }
        XCTAssertTrue(yellow.driveStops.isEmpty)
        XCTAssertEqual(Rules.verdict(yellow), .clarifyFirst)
        XCTAssertFalse(pdf(yellow).joined().contains(T("stop.title")))

        var unknown = judged()
        unknown.update(.interior) { $0.warningLights = ["Symbol links"] }
        XCTAssertEqual(unknown.issues(at: .interior), [.unknownLights(["Symbol links"])])
        XCTAssertTrue(pdf(unknown).joined().contains(T("result.warnings.unknown")), "beide Fälle erklärt")
    }

    func testSeriousBrakeStopsEvenWhenUnsure() {
        for confidence in ["high", "medium", "low"] {
            let inspection = with([found(.tires, "Bremsscheibe gerissen", kind: "brake", .critical, confidence)])
            XCTAssertEqual(Rules.verdict(inspection), .doNotDrive, confidence)
            XCTAssertEqual(inspection.driveStops, [.brake("Bremsscheibe gerissen")])
        }
        XCTAssertEqual(with([found(.engine, "Bremsflüssigkeit läuft aus", kind: "leak", .critical)]).driveStops.count, 1)
        XCTAssertTrue(with([found(.tires, "Bremsscheibe mit Rand", kind: "brake", .major)]).driveStops.isEmpty)
        XCTAssertTrue(with([found(.rear, "Bremslicht gebrochen", kind: "light", .critical)]).driveStops.isEmpty, "Lampe, nicht Bremse")
        // Ein Reifen verbietet die Probefahrt, das Urteil bleibt „Werkstatt“.
        let tire = with([found(.tires, "Beule in der Flanke", kind: "tire", .critical)])
        XCTAssertEqual(tire.driveStops, [.tire("Beule in der Flanke")])
        XCTAssertEqual(Rules.verdict(tire), .workshopFirst)
        XCTAssertEqual(DriveStop.title(tire.driveStops), T("stop.title.tire"))
        var dismissed = with([found(.tires, "Bremse", kind: "brake", .critical)])
        dismissed.findings[0].dismissed = true
        XCTAssertTrue(dismissed.driveStops.isEmpty)
    }

    func testLampNamedTwiceStandsOnce() {
        var inspection = with([found(.interior, "Öldruck leuchtet", kind: "warning_light", .critical)])
        inspection.update(.interior) { $0.warningLights = ["Öldruck"] }
        XCTAssertEqual(inspection.driveStops, [.light("Öldruck")])
    }

    /// Ein Fund zu einer Leuchte lässt die Hinweise zu den anderen stehen.
    func testAFindingHidesOnlyTheLampItNames() {
        var inspection = with([found(.interior, "Airbag leuchtet", kind: "warning_light", .major)])
        inspection.update(.interior) { $0.warningLights = ["Airbag", "ABS", "Handbremse", "Symbol links"] }
        XCTAssertEqual(inspection.issues(at: .interior), [.handbrakeLights(["Handbremse"]), .unknownLights(["Symbol links"]), .warningLights(["ABS"])])
        // Was nicht zu fahren rät, bleibt auch neben dem eigenen Fund.
        inspection.findings = [found(.interior, "Handbremse leuchtet", kind: "warning_light", .major), found(.interior, "Symbol links", kind: "warning_light", .major)]
        inspection.update(.interior) { $0.warningLights = ["Handbremse", "Symbol links"] }
        XCTAssertEqual(inspection.issues(at: .interior), [.handbrakeLights(["Handbremse"]), .unknownLights(["Symbol links"])])
        inspection.findings = [found(.interior, "Abstandswarnung", kind: "warning_light", .major)]
        inspection.update(.interior) { $0.warningLights = ["ABS", "Öldruck"] }
        XCTAssertEqual(inspection.issues(at: .interior), [.stopLights(["Öldruck"]), .warningLights(["ABS"])], "ABS steckt nicht in Abstand")
    }

    @MainActor
    func testEachLampGoesOutOnItsOwn() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        store.apply(StationAnalysis(warningLights: ["Öldruck", "Airbag"]), station: .interior, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
        store.setWarningLight("Airbag", cleared: true, in: id)
        XCTAssertEqual(store.inspection(id)?.warningLights, ["Öldruck"])
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Öldruck")], "Airbag aus löscht den Öldruck nicht")
        store.setWarningLight("Öldruck", cleared: true, in: id)
        XCTAssertEqual(store.inspection(id)?.state(.interior), .clear)
        store.setWarningLight("Öldruck", cleared: false, in: id)
        XCTAssertEqual(store.inspection(id)?.warningLights, ["Öldruck"])
    }

    func testStopTextsSayWhatToDoInEveryLanguage() throws {
        let engine = ["de": "Motor aus", "en": "engine", "fr": "moteur", "es": "motor", "it": "motore", "pt": "motor", "nl": "motor uit", "pl": "silnik"]
        for language in languages {
            let texts = try table(language)
            let word = try XCTUnwrap(engine[language])
            for key in ["stop.light", "stop.brake"] { XCTAssertTrue(texts[key]?.contains(word) ?? false, "\(language) \(key)") }
            XCTAssertNotEqual(texts["stop.title"], texts["result.verdict.check"])
        }
    }

    // MARK: R3 Reifen: nie „ausreichend“, immer nachmessen

    func testTreadIsAlwaysAnEstimateToMeasure() throws {
        let guess = ["de": "geschätzt", "en": "estimate", "fr": "estimation", "es": "estimación", "it": "stima", "pt": "estimativa", "nl": "geschat", "pl": "szacunek"]
        let measure = ["de": "nachmessen", "en": "measure", "fr": "mesurez", "es": "mídelo", "it": "misuralo", "pt": "meça", "nl": "meet", "pl": "zmierz"]
        let enough = ["de": "ausreich", "en": "sufficient", "fr": "suffisant", "es": "suficiente", "it": "sufficiente", "pt": "suficiente", "nl": "voldoende", "pl": "wystarcz"]
        for language in languages {
            let texts = try table(language)
            for key in ["tread.veryLow", "tread.low", "tread.fine"] {
                let text = try XCTUnwrap(texts[key]).lowercased()
                XCTAssertTrue(text.contains(try XCTUnwrap(guess[language])), "\(language) \(key)")
                XCTAssertTrue(text.contains(try XCTUnwrap(measure[language])), "\(language) \(key)")
                XCTAssertFalse(text.contains(try XCTUnwrap(enough[language])), "\(language) \(key)")
            }
            // Gesetzliche Werte unterscheiden sich je Land und Jahreszeit: keine Zahl ohne geprüfte Quelle.
            XCTAssertNil(texts["tread.how"]?.range(of: #"1[.,]6"#, options: .regularExpression), language)
        }
        let inspection = judged()
        XCTAssertEqual(StationText.verdict(inspection, .tires), T("result.verdict.tires"))
        XCTAssertEqual(StationText.lastResult(inspection, .tires), T("tread.fine"))
        XCTAssertTrue(pdf(inspection).contains(T("report.tread") + ": " + T("tread.fine")))
    }

    // MARK: R4 Derselbe Schaden zählt einmal

    func testSameDamageFromTwoStationsCountsOnce() {
        let a = found(.front, "Kratzer Stoßfänger", part: "front_bumper", side: "left"), b = found(.fenderFL, "Kratzer vorn", .minor, "high", 150, 300, part: "front_bumper", side: "left")
        XCTAssertEqual(Damage.relation(a, b), .same)
        let sums = CarSums(with([a, b]), Car(name: "A", askingPrice: 10_000))
        XCTAssertEqual([sums.low, sums.high], [150, 300], "der höhere Betrag, nicht die Summe")
        XCTAssertEqual(with([a, b]).remarkCount, 1)
        XCTAssertFalse(with([a, b]).damageLinks.contains(where: \.asks))
    }

    func testDoubtIsAskedAndTheAnswerDecides() {
        let a = found(.front, "Kratzer", part: "front_bumper", side: "left"), b = found(.fenderFL, "Riss", kind: "crack", part: nil)
        XCTAssertEqual(Damage.relation(a, b), .unsure)
        var inspection = with([a, b])
        XCTAssertEqual(inspection.damageLinks.map(\.asks), [true])
        XCTAssertEqual(CarSums(inspection, Car()).high, 200, "bis zur Antwort einmal")
        XCTAssertTrue(pdf(inspection).joined().contains(T("same.until")))
        inspection.sameDamage = [Damage.key(b.id, a.id): false]
        XCTAssertEqual(CarSums(inspection, Car()).high, 400)
        XCTAssertEqual(inspection.damageLinks.map(\.asks), [false])
        inspection.sameDamage = [Damage.key(a.id, b.id): true]
        XCTAssertEqual(CarSums(inspection, Car()).high, 200)
    }

    func testDifferentDamageStaysSeparate() {
        let left = found(.sideL, part: "front_door", side: "left")
        for other in [found(.sideR, part: "front_door", side: "right"), found(.fenderFL, part: "fender", side: "left"),
                      found(.sideL, part: "front_door", side: "left"), found(.tires, kind: "brake", part: nil), found(.interior, kind: "wear", part: nil)] {
            XCTAssertEqual(Damage.relation(left, other), .different, other.station.rawValue)
        }
    }

    @MainActor
    func testAnswerIsStored() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        for station in [StationID.front, .fenderFR] {
            store.apply(StationAnalysis(findings: [.init(location: "Kratzer", kind: "scratch", severity: "major", confidence: "high", reason: "",
                                                         sellerQuestion: "", discountLow: 100, discountHigh: 200)]),
                        station: station, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
        }
        let link = try XCTUnwrap(store.inspection(id)?.damageLinks.first)
        XCTAssertTrue(link.asks)
        XCTAssertEqual(store.inspection(id)?.remarkCount, 1)
        store.setSameDamage(link, false, in: id)
        XCTAssertEqual(store.inspection(id)?.remarkCount, 2)
    }

    /// 2.000 zufällige Rundgänge mit festem Startwert.
    func testRandomDamagesNeverCountTwice() {
        struct Seeded: RandomNumberGenerator {
            var state: UInt64
            mutating func next() -> UInt64 {
                state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                return state ^ (state >> 29)
            }
        }
        var random = Seeded(state: 28_122_026)
        let kinds = ["scratch", "dent", "crack", "rust", "paint", "tire", "brake", "glass", "other"]
        let parts: [String?] = ["front_bumper", "rear_bumper", "front_door", "rear_door", "fender", "hood", nil]
        let sides: [String?] = ["left", "right", "center", nil]
        for round in 0..<2_000 {
            var list: [Finding] = []
            for _ in 0..<Int.random(in: 0...8, using: &random) {
                let low = Double(Int.random(in: 0...30, using: &random) * 10)
                list.append(found(StationID.allCases.randomElement(using: &random)!, kind: kinds.randomElement(using: &random)!,
                                  [Severity.minor, .major, .critical].randomElement(using: &random)!, ["high", "medium", "low"].randomElement(using: &random)!,
                                  low, low + Double(Int.random(in: 0...40, using: &random) * 10), part: parts.randomElement(using: &random)!,
                                  side: sides.randomElement(using: &random)!))
            }
            let range = Rules.negotiation(list, askingPrice: nil)
            let shuffled = Rules.negotiation(list.shuffled(using: &random), askingPrice: nil)
            XCTAssertEqual([range.low, range.high], [shuffled.low, shuffled.high], "Runde \(round): Reihenfolge")
            let sum = list.map(\.discountHigh).reduce(0, +), top = list.map(\.discountHigh).max() ?? 0
            XCTAssertLessThanOrEqual(range.high, (sum / 50).rounded(.up) * 50, "Runde \(round)")
            XCTAssertGreaterThanOrEqual(range.high, top, "Runde \(round): der größte Schaden bleibt ganz drin")
            XCTAssertEqual(Damage.groups(list).flatMap { $0 }.count, list.count, "Runde \(round): keiner geht verloren")
            for group in Damage.groups(list) {
                XCTAssertEqual(Set(group.map(\.station)).count, group.count, "Runde \(round): zwei Funde einer Station sind zwei Schäden")
            }
            // Einen genau verorteten Schaden noch einmal von der Nachbarstation: Die Summe ändert sich nicht.
            let first = found(.front, "Delle", kind: "dent", .major, "high", 300, 500, part: "front_bumper", side: "left")
            var again = first
            again.id = UUID()
            again.station = .fenderFL
            // Ohne Zweifelsfälle: Nach denen fragt die App (testOneCrackOnTwoPartsIsAsked).
            let rest = list.filter {
                ![StationID.front, .fenderFL].contains($0.station) && $0.part != "front_bumper" && $0.part != nil
                    && Damage.relation($0, first) != .unsure && Damage.relation($0, again) != .unsure
            }
            let once = Rules.negotiation(rest + [first], askingPrice: nil), twice = Rules.negotiation(rest + [first, again], askingPrice: nil)
            XCTAssertEqual([once.low, once.high], [twice.low, twice.high], "Runde \(round): doppelt gezählt")
        }
    }

    // MARK: R5 Ohne KI-Adresse kein Beispiel als eigenes Ergebnis

    func testNoSampleWithoutServiceAddress() async {
        XCTAssertNil(AppRecipe.demoResult(isShot: false))
        XCTAssertNotNil(AppRecipe.demoResult(isShot: true), "nur für automatische Bildschirmfotos")
        XCTAssertTrue(AppRecipe.ownCoreKeys.contains("error.notConfigured"))
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: AppRecipe.demoResult(isShot: false))
        XCTAssertFalse(client.isDemo)
        do {
            _ = try await client.analyze(StationAnalysis.self, imageJPEG: Data([1, 2, 3]))
            XCTFail("ohne Adresse darf es kein Ergebnis geben")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
        for language in languages { XCTAssertFalse((try? table(language)["walk.off.text"] ?? "")?.isEmpty ?? true, language) }
    }

    // MARK: R6, R7 Datenblatt

    func testRedactionIsOfferedWhereAPlateCanShow() {
        let before = UserDefaults.standard.object(forKey: AppRecipe.redactKey)
        defer { UserDefaults.standard.set(before, forKey: AppRecipe.redactKey) }
        UserDefaults.standard.removeObject(forKey: AppRecipe.redactKey)
        for station in StationID.allCases {
            let offers = AppRecipe.scanConfig(station: station, car: nil, isFree: true).redaction != nil
            XCTAssertEqual(offers, ![StationID.engine, .interior, .tires].contains(station), station.rawValue)
        }
        UserDefaults.standard.set(false, forKey: AppRecipe.redactKey)
        XCTAssertNil(AppRecipe.redaction(for: .front))
    }

    func testTextsAdmitThatPlatesAreSent() throws {
        let words = ["de": "Kennzeichen", "en": "plate", "fr": "plaque", "es": "matrícula", "it": "targ", "pt": "matrícula", "nl": "kenteken", "pl": "tablic"]
        for language in languages {
            let texts = try table(language), word = try XCTUnwrap(words[language])
            for key in ["scan.consent", "scan.privacy", "scan.redact.hint"] { XCTAssertTrue(texts[key]?.contains(word) ?? false, "\(language) \(key)") }
        }
        XCTAssertEqual(try table("de")["scan.privacy"]?.contains("auch ein sichtbares Kennzeichen"), true)
    }

    func testPrivacyManifestNamesWhatTheAppUses() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        var reasons: [String: [String]] = [:]
        for entry in plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]] ?? [] {
            reasons[entry["NSPrivacyAccessedAPIType"] as? String ?? ""] = entry["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(reasons, ["NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1"], "NSPrivacyAccessedAPICategoryFileTimestamp": ["C617.1"]])
        let collected = (plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]] ?? []).compactMap { $0["NSPrivacyCollectedDataType"] as? String }
        XCTAssertEqual(Set(collected), ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"])
    }

    // MARK: L1 Handbremse, Service und Ölstand sind kein „Nicht fahren“

    /// Liste des Prüfers vom 28.12.2026, in acht Sprachen, geschrieben ohne Kenntnis der Umsetzung.
    private let dangerous = [
            "Öldruck", "Öldruckwarnleuchte", "Motoröldruck", "Ölkanne rot", "Bremssystem", "Bremswarnleuchte", "Bremsflüssigkeit",
            "Bremsanlage (rot)", "Kühlmitteltemperatur", "Kühlwassertemperatur", "Motortemperatur zu hoch", "Kühlmittelstand", "Batterie",
            "Ladekontrolle", "Ladekontrollleuchte", "Lichtmaschine", "STOP", "Rote Warnleuchte", "Lenkung (rot)", "Oil pressure",
            "Engine oil pressure warning", "Brake system", "Brake warning light", "Brake fluid low", "Coolant temperature", "Engine overheating",
            "Battery", "Charging system", "Alternator", "Red warning triangle", "Pression d'huile", "Système de freinage", "Liquide de frein",
            "Température du liquide de refroidissement", "Batterie (charge)", "Témoin rouge STOP", "Surchauffe moteur", "Presión de aceite",
            "Sistema de frenos", "Líquido de frenos", "Temperatura del refrigerante", "Batería", "Pressione dell'olio", "Impianto frenante",
            "Liquido freni", "Temperatura liquido di raffreddamento", "Batteria", "Alternatore", "Pressão do óleo", "Sistema de travagem", "Travões",
            "Temperatura do líquido de arrefecimento", "Bateria", "Oliedruk", "Remsysteem", "Remvloeistof", "Koelvloeistoftemperatuur", "Accu",
            "Ciśnienie oleju", "Układ hamulcowy", "Płyn hamulcowy", "Temperatura płynu chłodzącego", "Akumulator", "Ładowanie akumulatora"
    ]
    private let harmless = [
            "Motorkontrollleuchte", "Motorkontrollleuchte (gelb)", "ABS", "ESP", "Airbag", "Reifendruck", "Reifendruckkontrolle",
            "Bremsbelagverschleiß", "Bremsbeläge abgenutzt", "Service fällig", "Ölwechsel fällig", "Ölstand niedrig", "Scheibenwaschwasser",
            "Gurtwarnung", "Glühlampe defekt", "Abblendlicht defekt", "Partikelfilter", "AdBlue", "Tankreserve", "Vorglühanlage",
            "Schlüsselbatterie schwach", "Batterie im Schlüssel leer", "Handbremse", "Feststellbremse angezogen", "Tür offen",
            "Start-Stopp-Automatik", "Start-Stop deaktiviert", "Außentemperatur", "Check engine", "Tire pressure", "Brake pad wear",
            "Oil change due", "Key battery low", "Parking brake", "Start-stop off", "Stop-start system unavailable", "Seat belt", "Voyant moteur",
            "Pression des pneus", "Usure des plaquettes de frein", "Frein de stationnement", "Vidange d'huile", "Testigo del motor",
            "Presión de los neumáticos", "Freno de mano", "Desgaste de pastillas de freno", "Spia motore", "Pressione pneumatici", "Freno a mano",
            "Usura pastiglie freni", "Pressão dos pneus", "Travão de mão", "Bandenspanning", "Handrem", "Motorstoring", "Kontrolka silnika",
            "Ciśnienie w oponach", "Hamulec postojowy", "Automatische Notbremsung nicht verfügbar", "Notbremsassistent", "Auto Hold",
            "Bremslicht defekt", "Brake light bulb", "Kein roter Alarm", "Reduzierte Leistung", "Collision warning brake assist", "Abgastemperatur"
    ]

    func testExaminersListOfLamps() {
        XCTAssertEqual(dangerous.count, 64)
        XCTAssertEqual(harmless.count, 67)
        for name in dangerous { XCTAssertEqual(WarningLamp.level(name), .stop, name) }
        for name in harmless { XCTAssertNotEqual(WarningLamp.level(name), .stop, name) }
        for name in ["Handbremse", "Handbremse (rot)", "Parkbremse", "Feststellbremse angezogen", "Parking brake", "Hand brake on", "Frein de stationnement",
                     "Frein à main", "Freno de mano", "Freno de estacionamiento", "Freno a mano", "Freno di stazionamento", "Travão de mão", "Handrem",
                     "Parkeerrem", "Hamulec postojowy", "Hamulec ręczny"] {
            XCTAssertEqual(WarningLamp.level(name), .ask, name)
        }
        for name in ["Handbremse, Öldruck", "Bremssystem / Handbremse", "Ölstand und Öldruck", "Kein Öldruck", "No brake fluid", "Öl", "Niedriger Öldruck, Ölwechsel"] {
            XCTAssertEqual(WarningLamp.level(name), .stop, name)
        }
        XCTAssertTrue(WarningLamp.isService("Ölwechsel fällig") && WarningLamp.isService("Vidange d'huile") && WarningLamp.isService("Service"))
        XCTAssertTrue(WarningLamp.isOilLevel("Ölstand niedrig"))
        XCTAssertFalse(WarningLamp.isOilLevel("Öldruck"))
    }

    @MainActor
    private func interior(_ lights: [String]) -> (GarageStore, UUID) {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: lights), station: .interior, images: [], to: id, isDemo: false,
                    countsAnalysis: false, now: now)
        return (store, id)
    }

    @MainActor
    func testHandbrakeIsAskedBeforeTheVerdict() throws {
        let (store, id) = interior(["Handbremse"])
        var seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.handbrakeQuestions, ["Handbremse"])
        XCTAssertTrue(seen.driveStops.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst)
        XCTAssertFalse(pdf(seen).joined().contains(T("stop.title")), "auch im PDF kein Stopp vor der Antwort")
        XCTAssertTrue(pdf(seen).contains(T("lamp.handbrake", "Handbremse")))
        store.setWarningLight("Handbremse", cleared: true, in: id)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertTrue(seen.handbrakeQuestions.isEmpty)
        XCTAssertEqual(seen.state(.interior), .clear)
        store.confirmLight("Handbremse", in: id)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.driveStops, [.light("Handbremse")], "bei gelöster Handbremse gilt der Stopp")
        XCTAssertEqual(Rules.verdict(seen), .doNotDrive)
        XCTAssertTrue(seen.handbrakeQuestions.isEmpty)
    }

    @MainActor
    func testPlainBrakeLightStopsUntilAnswered() throws {
        let (store, id) = interior(["Bremse"])
        XCTAssertEqual(store.inspection(id)?.driveStops, [.brakeLight("Bremse")])
        XCTAssertEqual(store.inspection(id)?.handbrakeQuestions, ["Bremse"])
        store.setWarningLight("Bremse", cleared: true, in: id)
        XCTAssertEqual(store.inspection(id)?.driveStops, [])
        for name in ["Öldruck", "Bremsflüssigkeit"] {
            let (other, otherID) = interior([name])
            XCTAssertEqual(other.inspection(otherID)?.driveStops, [.light(name)])
            XCTAssertEqual(other.inspection(otherID)?.handbrakeQuestions, [], name)
        }
    }

    @MainActor
    func testServiceReminderIsNoStop() throws {
        let (store, id) = interior(["Service fällig", "Ölstand niedrig", "Ölwechsel fällig"])
        let seen = try XCTUnwrap(store.inspection(id))
        XCTAssertTrue(seen.driveStops.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst)
    }

    // MARK: M1 bis M5 Stufe, Frage und Ergebnis nach jeder Antwort

    /// Zweite Liste des Prüfers vom 28.12.2026.
    private let dangerousMore = [
            "Bremsdruck zu niedrig", "Bremskraftverstärker defekt", "Bremskreis ausgefallen", "Handbremse und Bremsflüssigkeit",
            "Bremse (Handbremse gelöst)", "Motoröl: Druck zu gering, Motor abstellen", "Kühlmittelverlust", "Generator lädt nicht", "Brake failure",
            "Low brake fluid / parking brake", "Low oil pressure - stop engine", "Engine temperature too high", "Not charging", "Défaut de freinage",
            "Niveau de liquide de frein bas", "Pression d'huile moteur insuffisante", "Fallo de frenos", "Nivel de líquido de frenos bajo",
            "Avaria impianto freni", "Pressione olio motore bassa", "Falha nos travões", "Nível do óleo dos travões", "Storing remsysteem",
            "Remvloeistofniveau te laag", "Awaria hamulców", "Niski poziom płynu hamulcowego"
    ]
    private let harmlessMore = [
            "Elektrische Parkbremse aktiv", "Parkbremse (P)", "Handbrake", "Electric park brake on", "EPB", "Frein à main serré",
            "Freno de estacionamiento", "Freno di stazionamento inserito", "Travão de estacionamento", "Parkeerrem", "Hamulec ręczny",
            "Ölservice in 1.200 km", "Service: Öl wechseln", "Entretien huile", "Cambio de aceite", "Cambio olio", "Mudança de óleo",
            "Olie verversen", "Wymiana oleju", "Fernlicht", "Nebelschlussleuchte", "Kurvenlicht", "Müdigkeitswarnung", "Low washer fluid"
    ]
    /// Belag und Bremslicht in acht Sprachen: gelb und nie eine Frage zur Handbremse.
    private let wornOrBulb = [
            "Bremsbelag", "Bremsbelagverschleiß vorn", "Brake pads worn", "Plaquettes de frein usées", "Pastillas de freno gastadas",
            "Pastiglie freni usurate", "Pastilhas de travão gastas", "Remblokken versleten", "Zużyte klocki hamulcowe", "Bremslicht vorn defekt",
            "Brake light out", "Feu stop défectueux", "Ampoule de feu stop", "Luz de freno fundida", "Bombilla de freno", "Luce freno guasta",
            "Lampadina stop", "Luz de travão fundida", "Remlicht defect", "Żarówka światła hamowania", "Światło stop"
    ]
    /// Bremsflüssigkeit, auch als „Bremsöl“, und Namen mit einer zweiten roten Leuchte: Stopp ohne Frage.
    private let fluidOrSecondLamp = [
            "Bremsölstand", "Brake oil level", "Niveau d'huile de frein", "Nivel de aceite de frenos", "Livello olio freni",
            "Nível do óleo dos travões", "Nível do óleo de freio", "Remoliepeil", "Poziom oleju hamulcowego", "Bremsflüssigkeitsstand",
            "Brake fluid level", "Niveau de liquide de frein", "Nivel del líquido de frenos", "Livello liquido freni",
            "Nível do líquido dos travões", "Remvloeistofpeil", "Poziom płynu hamulcowego", "Handbremse, Öldruck", "Bremse, Batterie",
            "Handbremse oder Öldruck"
    ]
    private let engineOil = [
            "Motorölstand", "Engine oil level", "Niveau d'huile moteur", "Nivel de aceite", "Livello olio motore", "Nível do óleo do motor",
            "Oliepeil", "Poziom oleju", "Mantenimiento aceite", "Manutenzione olio", "Manutenção do óleo", "Olie onderhoud", "Przegląd oleju"
    ]
    /// Allgemeine Bremsleuchte in acht Sprachen, allein und mit beiden Gründen: Stopp mit Frage.
    private let plainBrake = [
            "Bremse", "Brake", "Frein", "Freno", "Freni", "Travão", "Rem", "Hamulec", "Bremse (Handbremse oder Bremsflüssigkeit)",
            "Brake (parking brake or brake fluid)", "Frein (frein à main ou liquide de frein)", "Freno (freno de mano o líquido de frenos)",
            "Freno (freno a mano o liquido freni)", "Travão (travão de mão ou líquido dos travões)", "Rem (handrem of remvloeistof)",
            "Hamulec (hamulec ręczny lub płyn hamulcowy)"
    ]
    /// Namen aus den Listen des Prüfers, zu denen die App fragt: erst Stopp bis zur Antwort, dann nur Handbremse.
    private let askedStops = [
            "Bremssystem", "Bremswarnleuchte", "Bremsanlage (rot)", "Brake system", "Brake warning light", "Système de freinage",
            "Sistema de frenos", "Impianto frenante", "Sistema de travagem", "Travões", "Remsysteem", "Układ hamulcowy", "Bremsdruck zu niedrig",
            "Bremskraftverstärker defekt", "Bremskreis ausgefallen", "Handbremse und Bremsflüssigkeit", "Bremse (Handbremse gelöst)",
            "Brake failure", "Low brake fluid / parking brake", "Défaut de freinage", "Fallo de frenos", "Avaria impianto freni",
            "Falha nos travões", "Storing remsysteem", "Awaria hamulców"
    ]
    private let askedHandbrake = [
            "Handbremse", "Feststellbremse angezogen", "Parking brake", "Frein de stationnement", "Freno de mano", "Freno a mano", "Travão de mão",
            "Handrem", "Hamulec postojowy", "Elektrische Parkbremse aktiv", "Parkbremse (P)", "Handbrake", "Electric park brake on", "EPB",
            "Frein à main serré", "Freno de estacionamiento", "Freno di stazionamento inserito", "Travão de estacionamento", "Parkeerrem",
            "Hamulec ręczny"
    ]

    /// Dritte Liste des Prüfers vom 28.12.2026.
    private let dangerousThird = [
            "Bremsflüssigkeitsstand prüfen", "Bremsanlage: Werkstatt aufsuchen", "Öldruck zu niedrig! Motor aus", "Kühlsystem gestört",
            "12-V-Batterie wird nicht geladen", "Oil can symbol", "Brake circuit fault", "Coolant level low", "Niveau du liquide de refroidissement",
            "Voyant de batterie", "Nivel de refrigerante bajo", "Batería: fallo de carga", "Livello liquido raffreddamento", "Óleo dos travões",
            "Koelvloeistofpeil laag", "Ciśnienie oleju silnikowego"
    ]
    private let harmlessThird = [
            "Bremsscheiben und Beläge verschlissen", "Bremsleuchte links ausgefallen", "Third brake light out", "Feu stop gauche défectueux",
            "Luz de freno fundida", "Luce stop posteriore guasta", "Luz de travão fundida", "Remlicht defect", "Światło hamowania uszkodzone",
            "Brake lining worn", "Garnitures de frein usées", "Forros de freno gastados", "Lane assist", "Tempomat"
    ]
    /// Offene Haube, Klappe (Liste des Prüfers) und Tür, acht Sprachen.
    private let openings = [
            "Motorhaube offen", "Kofferraum offen", "Heckklappe offen", "Bonnet open", "Boot open", "Trunk open", "Hood open", "Coffre ouvert",
            "Capot ouvert", "Maletero abierto", "Bagagliaio aperto", "Cofano aperto", "Mala aberta", "Kofferbak open", "Otwarta maska",
            "Bagażnik otwarty", "Tür offen", "Door open", "Porte ouverte", "Puerta abierta", "Porta aperta", "Porta aberta", "Deur open",
            "Drzwi otwarte"
    ]

    @MainActor
    func testEveryLampNameFromLevelToLastAnswer() throws {
        let stops = dangerous + dangerousMore + dangerousThird + fluidOrSecondLamp + plainBrake
        let calm = harmless + harmlessMore + harmlessThird + wornOrBulb + engineOil + openings
        // Gurt und feste harmlose Anzeigen ändern das Urteil nicht (Tabelle des Prüfers).
        let notes = ["Gurtwarnung", "Seat belt", "Außentemperatur", "Batterie im Schlüssel leer", "Fernlicht", "Key battery low", "Low washer fluid", "Nebelschlussleuchte",
                     "Scheibenwaschwasser", "Schlüsselbatterie schwach", "Tankreserve", "Tempomat"]
        let asked = Set(askedStops + askedHandbrake + plainBrake + ["Bremsanlage: Werkstatt aufsuchen", "Brake circuit fault"])
        XCTAssertTrue(asked.isSubset(of: stops + calm))
        XCTAssertTrue(asked.isDisjoint(with: wornOrBulb + fluidOrSecondLamp + engineOil))
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        func current() throws -> Inspection { try XCTUnwrap(store.inspection(id)) }
        for name in Set(stops + calm).sorted() {
            let isStop = stops.contains(name), asks = asked.contains(name)
            store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000), station: .interior, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
            store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: [name]), station: .interior, images: [], to: id, isDemo: false,
                        countsAnalysis: false, now: now)
            var seen = try current()
            XCTAssertEqual(seen.record(.interior).warningLights, [name])
            // Stufe
            XCTAssertEqual(seen.isStopLight(name), isStop, "Stufe: \(name)")
            XCTAssertEqual(WarningLamp.level(name) == .ask, askedHandbrake.contains(name), "Handbremse: \(name)")
            XCTAssertEqual(Rules.verdict(seen), isStop ? .doNotDrive : openings.contains(name) || notes.contains(name) ? .tooEarly : .clarifyFirst, "Urteil: \(name)")
            XCTAssertEqual(seen.note(name) == .opening, openings.contains(name), "Tür oder Klappe: \(name)")
            XCTAssertEqual(seen.manualQuestions, [], "ohne Farbe und Kennung keine Handbuch-Frage: \(name)")
            // Frage
            XCTAssertEqual(seen.handbrakeQuestions, asks ? [name] : [], "Frage: \(name)")
            XCTAssertEqual(seen.driveStops, isStop ? [asks ? .brakeLight(name) : .light(name)] : [], "Hinweis: \(name)")
            XCTAssertEqual(seen.lampAction(name, isOn: true) == "lamp.ask.no", asks, "Antwort: \(name)")
            if isStop, !asks { XCTAssertEqual(seen.lampAction(name, isOn: true), "result.warnings.off", name) }
            // Antwort „geht aus“ (beim Lösen, bei laufendem Motor) oder „ist geklärt“
            store.setWarningLight(name, cleared: true, in: id)
            seen = try current()
            XCTAssertTrue(seen.driveStops.isEmpty && seen.handbrakeQuestions.isEmpty && seen.warningLights.isEmpty, "geht aus: \(name)")
            XCTAssertEqual(Rules.verdict(seen), .tooEarly, "geht aus: \(name)")
            XCTAssertEqual(seen.lampDone(name) == "lamp.released", asks, name)
            // „Leuchtet doch weiter“ stellt den Anfang wieder her.
            store.setWarningLight(name, cleared: false, in: id)
            XCTAssertEqual(try current().isStopLight(name), isStop, name)
            XCTAssertEqual(try current().handbrakeQuestions, asks ? [name] : [], name)
            // „Ja, leuchtet weiter“ gibt es nur mit Frage und macht immer den Stopp.
            if asks {
                store.confirmLight(name, in: id)
                seen = try current()
                XCTAssertEqual(seen.driveStops, [.light(name)], "leuchtet weiter: \(name)")
                XCTAssertEqual(Rules.verdict(seen), .doNotDrive, name)
                XCTAssertTrue(seen.handbrakeQuestions.isEmpty, name)
            }
            store.setWarningLight(name, cleared: true, in: id)
        }
    }

    /// Ein Stopp verschwindet nur durch eine Antwort, nie durch eine ähnlich benannte Leuchte.
    @MainActor
    func testStopIsNeverReplacedByASimilarLamp() {
        for (first, second) in [("Öldruck", "Ölwechsel fällig"), ("Bremsflüssigkeit", "Bremsbelagverschleiß"), ("Bremsflüssigkeit", "Handbremse"),
                                ("Batterie", "Schlüsselbatterie"), ("Bremsflüssigkeit", "Bremse"), ("Bremse", "Handbremse"), ("Bremse, Öldruck", "Bremse"),
                                ("Öldruck", "Ölstand niedrig")] {
            let (store, id) = interior([first])
            store.apply(StationAnalysis(warningLights: [second]), station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
            XCTAssertEqual(store.inspection(id)?.isStopLight(first), true, first)
            XCTAssertEqual(store.inspection(id)?.warningLights.contains(first), true, "\(first), dann \(second)")
            store.setWarningLight(second, cleared: true, in: id)
            XCTAssertEqual(store.inspection(id).map { Rules.verdict($0) }, .doNotDrive, "\(first): Antwort zu \(second)")
            store.setWarningLight(first, cleared: true, in: id)
            XCTAssertEqual(store.inspection(id)?.driveStops, [], first)
        }
        // „Ja, leuchtet weiter“ gilt auch, wenn die KI dieselbe Leuchte danach anders nennt.
        let (store, id) = interior(["Handbremse"])
        store.confirmLight("Handbremse", in: id)
        store.apply(StationAnalysis(warningLights: ["Parkbremse"]), station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Parkbremse")])
        XCTAssertEqual(store.inspection(id)?.handbrakeQuestions, [])
    }

    /// Dasselbe, wenn die KI den Stopp als Fund meldet statt als Leuchte.
    @MainActor
    func testStopFromAFindingIsNeverReplaced() throws {
        func answer(_ title: String, _ kind: String, _ severity: String) -> StationAnalysis {
            StationAnalysis(findings: [.init(location: title, kind: kind, severity: severity, confidence: "high", reason: "", sellerQuestion: "",
                                             discountLow: 0, discountHigh: 0)])
        }
        for (first, second) in [(answer("Öldruck", "warning_light", "major"), answer("Airbag", "warning_light", "critical")),
                                (answer("Bremsleitung undicht", "leak", "critical"), answer("Ölverlust", "leak", "critical"))] {
            let store = freshStore()
            let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
            for step in [first, second] {
                store.apply(step, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
            }
            let seen = try XCTUnwrap(store.inspection(id))
            XCTAssertEqual(Rules.verdict(seen), .doNotDrive, first.findings[0].location)
            let stop = try XCTUnwrap(seen.findings.first { $0.title == first.findings[0].location })
            store.setDismissed(stop.id, in: id, true)
            XCTAssertEqual(store.inspection(id)?.driveStops, [], "„Stimmt nicht“ gilt")
        }
        // „ABS“ in der Liste steht nicht für den Fund „ABS und Bremse“.
        var both = with([found(.interior, "ABS und Bremse", kind: "warning_light", .major)])
        both.update(.interior) { $0.warningLights = ["ABS"] }
        XCTAssertEqual(both.driveStops, [.light("ABS und Bremse")])
    }

    // MARK: Farbe der Leuchte (KI-Anweisung ab Fassung 6)

    func testColorRaisesButNeverLowersADanger() {
        for name in ["Radnabe", "Unbekannt", ""] {
            XCTAssertEqual(LampSign(name: name, color: "red").level, .look, "Rot allein: im Handbuch nachsehen, \(name)")
            XCTAssertEqual(LampSign(name: name, color: "yellow").level, .unknown, "auch bei Gelb beide Fälle erklären, \(name)")
        }
        // Sollwerte der Prüfer-Tabelle: Ölstand rot Stopp, Motor und Reifendruck rot Handbuch.
        for (name, red) in [("Motorkontrollleuchte", WarningLamp.Level.look), ("Ölstand niedrig", .stop), ("Reifendruck", .look)] {
            XCTAssertEqual(LampSign(name: name, color: "red").level, red, name)
            XCTAssertNotEqual(LampSign(name: name, color: "yellow").level, .stop, name)
        }
        for name in openings + ["Wegfahrsperre", "Immobilizer", "Abstandswarnung", "Distance warning", "Airbag", "Gurt", "Tür offen", "Schlüsselbatterie", "Service fällig", "Bremslicht defekt"] {
            XCTAssertEqual(LampSign(name: name, color: "red").level, .check, name)
        }
        for name in dangerous + dangerousMore + dangerousThird + plainBrake { XCTAssertEqual(LampSign(name: name, color: "yellow").level, .stop, name) }
        for name in askedHandbrake { for color in ["red", "yellow", "unknown"] { XCTAssertEqual(LampSign(name: name, color: color).level, .ask, name) } }
        for name in dangerous + harmless + dangerousMore + harmlessMore {
            for color in [nil, "unknown", "pink"] { XCTAssertEqual(LampSign(name: name, color: color).level, WarningLamp.level(name), "ohne Farbe wie bisher: \(name)") }
        }
    }

    @MainActor
    func testColorComesFromTheAnswerAndSurvives() throws {
        func answer(_ json: String) throws -> StationAnalysis { try JSONDecoder().decode(StationAnalysis.self, from: Data(json.utf8)) }
        XCTAssertEqual(try answer(#"{"warning_lights": ["Radnabe"]}"#).lightColors, [:], "ältere Fassung")
        XCTAssertEqual(try answer(#"{"warning_lights": ["Radnabe", "ABS"], "warning_light_colors": ["red"]}"#).lightColors, [:], "Zahl passt nicht")
        let red = try answer(#"{"warning_lights": ["Radnabe", "ABS"], "warning_light_colors": ["red", "unknown"]}"#)
        XCTAssertEqual(red.lightColors, ["Radnabe": "red"])
        for next in [StationAnalysis(), StationAnalysis(warningLights: ["Radnabe"]), StationAnalysis(warningLights: ["Radnabe"], warningLightColors: ["yellow"])] {
            let store = freshStore()
            let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
            for step in [red, next] {
                store.apply(step, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
            }
            XCTAssertEqual(store.inspection(id)?.manualQuestions, ["Radnabe"])
            XCTAssertEqual(store.inspection(id).map { Rules.verdict($0) }, .clarifyFirst)
            store.confirmLight("Radnabe", in: id)
            XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Radnabe")])
            store.setWarningLight("Radnabe", cleared: true, in: id)
            XCTAssertEqual(store.inspection(id)?.driveStops, [])
        }
        // Rot nur durch die Farbe: Auch das ersetzt keine harmlosere Leuchte.
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        for step in [StationAnalysis(warningLights: ["Ölstand"], warningLightColors: ["red"]), StationAnalysis(warningLights: ["Ölwechsel fällig"])] {
            store.apply(step, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        }
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Ölstand")])
    }

    // MARK: Kennung der Leuchte (KI-Anweisung ab Fassung 6)

    private func level(_ name: String, _ kind: LampKind?, _ color: String? = nil) -> WarningLamp.Level { LampSign(name: name, color: color, kind: kind).level }

    func testKindsMatchTheRecipe() {
        XCTAssertEqual(LampKind.allCases.map(\.rawValue), ["oil_pressure", "brake", "parking_brake", "brake_pads", "coolant", "battery", "engine", "airbag", "door",
                                                           "brake_light_bulb", "service", "tire_pressure", "immobilizer", "distance_warning", "seat_belt", "steering",
                                                           "refill", "indicator", "other"])
    }

    private func weight(_ sign: LampSign) -> Int {
        if sign.note != nil { return 0 }
        switch sign.level {
        case .check, .unknown: return 1
        case .look, .ask: return 2
        case .stop: return 3
        }
    }

    private let faultWords = ["gestört", "Störung", "Fehler", "defekt", "Leck", "sofort anhalten", "Werkstatt", "fault", "failure", "leak", "défaut", "fuite", "avería", "fallo", "guasto",
                              "perdita", "avaria", "falha", "storing", "lekkage", "usterka", "awaria"]

    /// Regel ab Lauf 6: Name und Farbe entscheiden, die Kennung der KI darf nur verschärfen. Kein Störungstext wird zum bloßen Hinweis.
    private func checkKindNeverSoftens(_ names: [String], withFault: Set<String>, colors: [String?]) {
        for (index, name) in Set(names).sorted().enumerated() {
            // Ohne und mit Störungswort; reihum kommen alle Wörter dran.
            for word in withFault.contains(name) ? ["", " " + faultWords[index % faultWords.count]] : [""] {
                for color in colors {
                    let plain = weight(LampSign(name: name + word, color: color))
                    if !word.isEmpty { XCTAssertGreaterThan(plain, 0, "\(name)\(word), \(color ?? "-")") }
                    for kind in LampKind.allCases {
                        let sign = LampSign(name: name + word, color: color, kind: kind)
                        XCTAssertGreaterThanOrEqual(weight(sign), plain, "\(name)\(word), \(color ?? "-"), \(kind)")
                        if [.oilPressure, .brake, .coolant, .battery].contains(kind) { XCTAssertGreaterThanOrEqual(weight(sign), 2, "\(name)\(word), \(kind)") }
                    }
                }
            }
        }
    }

    private var allDangerous: [String] { dangerous + dangerousMore + dangerousThird + examinersDangers.flatMap(\.1) }

    #if os(Linux)
    func testKindNeverSoftensAllNamesAllColorsAllKinds() {
        var names: [String] = examinerRows.map { $0[0] }
        let withFault = Set(names + usualNames + belts)
        for list in [usualNames, belts, allDangerous, harmless, harmlessMore, harmlessThird, askedHandbrake, openings, doorNames, beltNames, fuelNames, foreignNames] { names += list }
        names += ["Płyn chłodniczy", "Servoöl nachfüllen", "Wasser nachfüllen", "Radnabe", "Symbol", ""]
        checkKindNeverSoftens(names, withFault: withFault, colors: [nil, "red", "yellow", "green", "white"])
    }
    #else
    /// Auf dem Mac kürzer: Tabelle des Prüfers, alle Gefahren-Namen, übliche und fremde Namen, nur in Rot und ohne Farbe, jede Kennung. Alles zusammen läuft unter Linux.
    func testKindNeverSoftensExaminerDangerUsualAndForeignNamesRedOrNoColorOnly() {
        checkKindNeverSoftens(examinerRows.map { $0[0] } + allDangerous + usualNames + foreignNames, withFault: [], colors: [nil, "red"])
    }
    #endif

    /// H1: unbekannter Name in Rot, gleich welche Kennung: mindestens die Frage nach dem Handbuch, nie „kein Mangel“.
    @MainActor
    func testUnknownRedNeverCalms() throws {
        let names = ["Radnabe", "Kraftstoffleck", "Płyn chłodniczy", "Getriebe gestört. Werkstatt aufsuchen", "Elektroantrieb Störung", "Fahrzeug sicher anhalten", "Sofort anhalten",
                     "Hochvoltsystem Störung", "Fahrwerk Störung", "Luftfederung defekt", "Stoßdämpfer", "Zentralwarnleuchte", "Gasanlage", "Flüssigkeit nachfüllen", "Servoöl nachfüllen",
                     "Lenkhilfeöl", "Wasser nachfüllen", "Störung Antrieb", "Fuel leak", "Tank undicht", "Symbol", "Tryb awaryjny"]
        for name in names {
            for kind in [nil] + LampKind.allCases.map(Optional.some) {
                XCTAssertGreaterThanOrEqual(weight(LampSign(name: name, color: "red", kind: kind)), 2, "\(name), \(String(describing: kind))")
                for color in [nil, "yellow", "green", "white"] { XCTAssertNil(LampSign(name: name, color: color, kind: kind).note, "\(name), \(color ?? "-")") }
            }
        }
        let (store, id) = interior([("Radnabe", "red", "refill")])
        let seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.manualQuestions, ["Radnabe"])
        XCTAssertTrue(pdf(seen).joined().contains("Radnabe"))
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst)
    }

    /// H2: Weiß ist eine eigene Farbe. Ein Störungstext in Weiß oder Grün ist keine Anzeige; nur Namen der festen Liste sind es.
    @MainActor
    func testWhiteFaultTextIsNoIndicator() throws {
        for color in ["white", "green"] {
            for (name, isStop) in [("Elektroantrieb Störung", false), ("Sofort anhalten", true)] {
                let (store, id) = interior([(name, color, "other")])
                let seen = try XCTUnwrap(store.inspection(id))
                XCTAssertEqual(seen.record(.interior).lightColors, [name: color])
                XCTAssertNil(seen.note(name))
                XCTAssertTrue(pdf(seen).joined().contains(name), name)
                XCTAssertEqual(Rules.verdict(seen), isStop ? .doNotDrive : .clarifyFirst, name)
            }
            for name in ["Tempomat", "Auto Hold", "Fernlicht", "Spurhalteassistent"] { XCTAssertEqual(LampSign(name: name, color: color).note, .info, name) }
        }
    }

    /// Ein Störungswort hebt auch bei Gurt, Tür und Service jede Entwarnung auf.
    func testFaultWordEndsTheAllClear() {
        for name in ["Gurt gestört", "Tür Störung", "Motorhaube defekt", "Seat belt fault", "Porte défaut", "Cinturón avería", "Usterka pas bezpieczeństwa"] {
            for color in [nil, "red", "yellow", "white"] {
                for kind in [nil, LampKind.seatBelt, .door, .indicator] { XCTAssertNil(LampSign(name: name, color: color, kind: kind).note, name) }
            }
            XCTAssertEqual(LampSign(name: name, color: "red").level, .look, name)
        }
        XCTAssertEqual(LampSign(name: "Service Störung", color: "red", kind: .service).level, .look)
    }

    /// H3: Texte zum Bremspedal sind eine Bremswarnung, nur die kurze Aufforderung nicht.
    func testBrakeTextsStayAStop() {
        for name in ["Bremspedal fest treten! Bremse gestört", "Störung Bremse: Bremspedal kräftig betätigen", "Brake fault: press pedal firmly", "Bremsbetätigung gestört",
                     "Hill hold: brake failure", "Ladekabel: Batterie lädt nicht", "Oil filter plugged", "Auto Hold: Bremse gestört", "Hamulec awaryjny"] {
            for color in [nil, "red", "yellow", "white"] {
                for kind in [nil, LampKind.other, .indicator] { XCTAssertEqual(LampSign(name: name, color: color, kind: kind).level, .stop, name) }
            }
        }
        for name in ["Bremse treten", "Bremspedal betätigen", "Press brake pedal", "Appuyez sur le frein", "Pise el freno", "Premere il freno", "Carregue no travão", "Rempedaal intrappen",
                     "Wciśnij hamulec"] {
            XCTAssertEqual(LampSign(name: name, color: "white").note, .info, name)
            XCTAssertEqual(LampSign(name: name, color: "red").level, .look, name)
        }
    }

    // MARK: Lauf 7: ganze Wörter, blinkende Motorleuchte, Sätze je Gruppe

    /// Zuerst die Namen des Prüfers (Nachprüfung nach Lauf 6), dann eigene, die vor den Wortlisten aufgeschrieben wurden.
    private let doorNames = [
        "Fahrertür offen", "Beifahrertür offen", "Fahrertür", "Schiebetür offen", "Hecktür offen", "Türen offen", "Eine Tür ist offen", "Ladeklappe offen",
        "Kofferraumdeckel offen", "Heckdeckel offen", "Driver door open", "Rear hatch open", "Liftgate open", "Door ajar", "Portière conducteur ouverte",
        "Puerta del conductor abierta", "Portón trasero abierto", "Portellone aperto", "Sportello aperto", "Portiera aperta", "Porta do condutor aberta",
        "Portão traseiro aberto", "Bestuurdersdeur open", "Kofferklep open", "Achterdeur open", "Otwarte drzwi", "Drzwi kierowcy otwarte",
        "Pokrywa silnika otwarta", "Car door symbol",
        "Tür hinten links offen", "Beifahrertür nicht geschlossen", "Fondtür offen", "Motorhaube nicht verriegelt", "Gepäckraumklappe geöffnet", "Tankklappe offen",
        "Doors open", "Rear left door open", "Passenger door ajar", "Hood ajar", "Trunk lid open", "Tailgate not closed", "Fuel filler door open",
        "Porte arrière gauche ouverte", "Portes mal fermées", "Coffre ouvert", "Capot moteur ouvert", "Puerta trasera derecha abierta", "Puertas abiertas",
        "Maletero abierto", "Capó abierto", "Porta posteriore sinistra aperta", "Porte aperte", "Cofano motore aperto", "Bagagliaio aperto",
        "Porta traseira esquerda aberta", "Bagageira aberta", "Capô aberto", "Portier linksachter open", "Motorkap open", "Achterklep niet gesloten",
        "Lewe tylne drzwi otwarte", "Bagażnik otwarty", "Maska otwarta"
    ]
    private let beltNames = [
        "Gurtwarnleuchte", "Fahrergurt", "Beifahrer nicht angeschnallt", "Belt", "Belt warning", "Safety belt", "Ceinture non attachée", "Bouclez la ceinture",
        "Abroche su cinturón", "Cinture non allacciate", "Colocar cinto", "Autogordel", "Doe gordel om", "Niezapięty pas", "Pas kierowcy",
        "Sicherheitsgurt anlegen", "Beifahrergurt nicht angelegt", "Gurt hinten nicht geschlossen", "Driver seat belt not fastened", "Please fasten seat belts",
        "Rear seat belt unbuckled", "Ceinture passager non bouclée", "Attachez vos ceintures", "Cinturón del pasajero desabrochado", "Póngase el cinturón",
        "Cintura passeggero slacciata", "Cintura posteriore non allacciata", "Cinto do passageiro desapertado", "Aperte o cinto", "Gordel passagier niet vast",
        "Gordels vastmaken", "Zapnij pasy bezpieczeństwa", "Niezapięte pasy z tyłu"
    ]
    private let fuelNames = [
        "Tankreserve", "Tank leer", "Kraftstoff niedrig", "Wenig Kraftstoff", "Reserve", "Reichweite niedrig", "Low fuel", "Fuel low", "Low fuel warning",
        "Réserve de carburant", "Carburant bas", "Niveau carburant faible", "Reserva de combustible", "Combustible bajo", "Riserva carburante", "Carburante basso",
        "Reserva de combustível", "Combustível baixo", "Brandstof laag", "Brandstofniveau laag", "Rezerwa paliwa", "Mało paliwa", "Wischwasser nachfüllen",
        "Washer fluid low", "Lave-glace bas",
        "Kraftstoffvorrat gering", "Bitte tanken", "Tank fast leer", "Fuel tank almost empty", "Fuel reserve", "Refuel soon", "Niveau de carburant très bas",
        "Réservoir presque vide", "Nivel de combustible bajo", "Depósito casi vacío", "Livello carburante basso", "Serbatoio quasi vuoto",
        "Nível de combustível baixo", "Depósito quase vazio", "Brandstoftank bijna leeg", "Tanken a.u.b.", "Niski poziom paliwa", "Zatankuj"
    ]
    /// Ein fremdes Wort neben Tür, Gurt oder Tank: keine Entwarnung.
    private let foreignNames = [
        "Seitenairbag Tür", "Airbag porte conducteur", "Gurt Airbag", "Safety belt tensioner", "Rauch aus Motorhaube", "Steering: door open", "Hochvolt Tür",
        "Türsteuergerät Airbag", "Tür Kindersicherung Fehler", "Tank Leck", "Kraftstofffilter Tür", "Gurt gerissen", "Belt slipping", "Timing belt",
        "Drive belt broken", "Courroie moteur", "Pas rozrządu", "Porte-injecteur", "Coffre à batterie chaud", "Capot fumée", "Fuel pump", "Fuel pressure low",
        "Water in fuel", "Réservoir de liquide de frein bas", "Depósito de aceite bajo", "Serbatoio olio basso", "Klapa EGR", "Porta calda motore",
        "Bremsflüssigkeit Tank leer"
    ]
    /// 100 Gefahren-Namen des Prüfers.
    private let examinersDangers: [(String, [String])] = [
        ("Bremse", [
            "Bremskraft vermindert", "Pedalweg zu lang", "Bremsenverschleiß kritisch", "Reduced braking performance", "Brake pedal travel too long",
            "Puissance de freinage réduite", "Niveau de liquide de frein bas", "Potencia de frenado reducida", "Fallo en el sistema de frenos",
            "Impianto frenante guasto", "Livello liquido freni basso", "Remvermogen verminderd", "Remvloeistof laag", "Awaria hamulców",
            "Niski poziom płynu hamulcowego", "Avaria dos travões", "Nível do óleo dos travões baixo", "Bremskraftverstärker prüfen, Bremse treten",
            "Press brake: brake system failure"
        ]),
        ("Öldruck", [
            "Motor aus! Öldruck zu gering", "Low oil pressure", "Pression d'huile insuffisante", "Presión de aceite baja", "Pressione olio insufficiente",
            "Oliedruk te laag", "Za niskie ciśnienie oleju", "Pressão do óleo baixa", "Kännchen", "Schmierung Motor"
        ]),
        ("Lenkung", [
            "Lenkung schwergängig", "Lenkunterstützung ausgefallen", "Steering assistance reduced", "Lenkrad rot", "Volant avec point d'exclamation",
            "Défaillance direction assistée", "Fallo de la dirección", "Avaria servosterzo", "Stuurbekrachtiging defect", "Usterka układu kierowniczego",
            "Falha da direção assistida", "Bloqueo del volante averiado", "Bloccasterzo guasto", "Stuurslot defect", "Blokada kierownicy"
        ]),
        ("Kühlmittel", [
            "Motor überhitzt", "Kühlwasser fehlt", "Add coolant", "Engine hot, stop safely", "Niveau de liquide de refroidissement bas",
            "Appoint liquide de refroidissement", "Rellenar refrigerante", "Rabboccare liquido refrigerante", "Koelvloeistof bijvullen", "Uzupełnij płyn chłodzący",
            "Brak płynu w chłodnicy", "Adicionar líquido de arrefecimento", "Thermometer in Wellen"
        ]),
        ("Airbag", [
            "Airbag Störung", "Airbag fault, service required", "Défaut airbag", "Fallo del airbag", "Avaria airbag", "Airbag storing",
            "Usterka poduszki powietrznej", "Poduszka powietrzna", "Coussin gonflable", "Falha do airbag", "Rückhaltesystem gestört", "Passagier-Airbag Fehler"
        ]),
        ("Batterie", [
            "Batterie wird nicht geladen", "Ladesystem gestört", "Not charging", "Défaut charge batterie", "Fallo del alternador", "Ricarica batteria difettosa",
            "Laadsysteem defect", "Brak ładowania", "Falha no carregamento da bateria"
        ]),
        ("Hochvolt", [
            "Hochvoltanlage Fehler", "Traktionsbatterie überhitzt", "High voltage system fault", "Hybrid system malfunction", "EV system warning",
            "Défaut système électrique, arrêtez le véhicule", "Fallo del sistema híbrido", "Guasto sistema ibrido", "Storing elektrische aandrijving",
            "Usterka układu hybrydowego", "Avaria no sistema elétrico", "Isolationsfehler", "Rotes Auto mit Blitz"
        ]),
        ("Motor blinkt", [
            "Motorkontrollleuchte blinkt", "Check engine flashing", "Voyant moteur clignotant", "Testigo motor parpadeando", "Spia motore lampeggiante",
            "Motorlampje knippert", "Migająca kontrolka silnika", "Luz do motor a piscar", "Zündaussetzer"
        ])
    ]

    /// J1: Tür, Gurt und Tank in Rot fragen und sperren nichts.
    @MainActor
    func testDoorBeltAndFuelNamesNeitherAskNorLock() throws {
        XCTAssertGreaterThanOrEqual(Set(doorNames + beltNames + fuelNames).count, 129)
        for (names, kind, note) in [(doorNames, "door", LampNote.opening), (beltNames, "seat_belt", .belt), (fuelNames, "refill", .refill)] {
            for name in names {
                for color in [nil, "yellow"] { XCTAssertEqual(LampSign(name: name, color: color).note, note, name) }
                let (store, id) = interior([(name, "red", kind)])
                let seen = try XCTUnwrap(store.inspection(id))
                XCTAssertFalse(seen.asksAboutLights, name)
                XCTAssertNil(seen.driveWait, name)
                XCTAssertTrue(seen.driveStops.isEmpty, name)
                XCTAssertEqual(seen.note(name), note == .refill ? nil : note, name)
                XCTAssertEqual(Rules.verdict(seen), note == .refill ? .clarifyFirst : .tooEarly, name)
                if note == .refill { XCTAssertEqual(seen.lampHint(name), "lamp.refill.low", name) }
            }
        }
    }

    /// J4: Es zählen ganze Wörter, und jedes muss bekannt sein.
    func testForeignWordEndsTheAllClear() {
        for name in foreignNames {
            for color in [nil, "red", "yellow", "white"] {
                for kind in [nil, LampKind.door, .seatBelt, .refill, .indicator] { XCTAssertNil(LampSign(name: name, color: color, kind: kind).note, "\(name), \(color ?? "-")") }
            }
        }
        for name in ["Rauch aus Motorhaube", "Belt slipping", "Fluid reservoir low", "Bouchon moteur", "Drosselklappe", "Klapa EGR"] {
            XCTAssertGreaterThanOrEqual(LampSign(name: name, color: "red").level.rawValue, WarningLamp.Level.look.rawValue, name)
        }
    }

    func testExaminersDangersAreNeverHarmless() {
        XCTAssertEqual(examinersDangers.flatMap(\.1).count, 100)
        for (group, names) in examinersDangers {
            for name in names {
                for color in [nil, "red", "yellow", "green", "white"] { XCTAssertNil(LampSign(name: name, color: color).note, name) }
                if group != "Airbag" { XCTAssertGreaterThanOrEqual(LampSign(name: name, color: "red").level.rawValue, WarningLamp.Level.look.rawValue, name) }
            }
        }
    }

    /// J2: Der Name sagt, dass die Motorleuchte blinkt: Stopp, mit einem Text, der nicht „rot“ behauptet.
    @MainActor
    func testBlinkingEngineLampStops() throws {
        let names = ["Motorkontrollleuchte blinkt", "Check engine flashing", "Voyant moteur clignotant", "Testigo motor parpadeando", "Spia motore lampeggiante", "Motorlampje knippert",
                     "Migająca kontrolka silnika", "Luz do motor a piscar", "Zündaussetzer", "Engine misfire", "Ratés d'allumage", "Fallos de encendido", "Mancata accensione",
                     "Falha de ignição", "Ontstekingsfout", "Wypadanie zapłonów"]
        for name in names {
            for color in [nil, "red", "yellow", "white"] {
                for kind in [nil, LampKind.engine, .indicator] { XCTAssertEqual(LampSign(name: name, color: color, kind: kind).level, .stop, name) }
            }
            let (store, id) = interior([(name, "yellow", "engine")])
            let seen = try XCTUnwrap(store.inspection(id))
            XCTAssertEqual(seen.driveStops, [.blink(name)])
            XCTAssertEqual(Rules.verdict(seen), .doNotDrive, name)
            XCTAssertTrue(pdf(seen).joined().contains(T("stop.blink", name)))
            XCTAssertFalse(seen.asksBlinking(name))
        }
        XCTAssertFalse(T("stop.blink", "x").contains("Rot"))
        for name in ["Blinker", "Blinker links", "Clignotant", "Warnblinker", "ESP blinkt"] { XCTAssertNotEqual(LampSign(name: name, color: "yellow").level, .stop, name) }
        XCTAssertFalse(LampSign(name: "Handbremse, Motorleuchte blinkt", color: "red").isLitByHandbrake, "die Handbremse erklärt das Blinken nicht")
    }

    /// J2: Jede gelbe Motorleuchte trägt den Satz, dazu eine Frage mit einem Tipp. Ja ist ein Stopp und übersteht ein zweites Foto.
    @MainActor
    func testEngineLampAsksWhetherItBlinks() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let hint = try XCTUnwrap(table(language)["lamp.engine.hint"]).lowercased()
            XCTAssertTrue(["blink", "flash", "clignote", "parpadea", "lampeggia", "piscar", "knippert", "miga"].contains { hint.contains($0) }, language)
        }
        for name in ["Motorkontrollleuchte", "Motorstörung", "Motorleistung reduziert", "Check engine", "Voyant moteur", "Testigo motor", "Spia motore", "Luz do motor", "Motorlampje",
                     "Kontrolka silnika", "MIL", "Abgaskontrollleuchte", "Symbol"] {
            for color in ["yellow", "unknown"] where name != "Symbol" || color == "yellow" {
                let (store, id) = interior([(name, color, "engine")])
                let seen = try XCTUnwrap(store.inspection(id))
                XCTAssertEqual(seen.lampHint(name), "lamp.engine.hint", name)
                XCTAssertTrue(seen.asksBlinking(name), name)
                XCTAssertTrue(pdf(seen).contains(T("lamp.engine.hint")), name)
                XCTAssertNil(seen.driveWait, "die Frage sperrt nichts")
            }
        }
        let name = "Motorkontrollleuchte", photo = StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: [name], warningLightColors: ["yellow"], warningLightKinds: ["engine"])
        let (store, id) = interior([(name, "yellow", "engine")])
        func seen() throws -> Inspection { try XCTUnwrap(store.inspection(id)) }
        store.setBlinking(name, true, in: id)
        XCTAssertEqual(try seen().driveStops, [.blink(name)])
        XCTAssertEqual(try seen().issues(at: .interior), [.blinkingLights([name])])
        XCTAssertEqual(try seen().lampAction(name, isOn: true), "lamp.blink.undo")
        XCTAssertFalse(try seen().asksBlinking(name))
        // Angaben überstehen Speichern und Laden.
        XCTAssertEqual(try JSONDecoder().decode(Inspection.self, from: JSONEncoder().encode(seen())).driveStops, [.blink(name)])
        for next in [photo, StationAnalysis(odometerVisible: true, odometerKm: 90_000)] {
            store.apply(next, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
            XCTAssertEqual(try seen().driveStops, [.blink(name)], "bleibt nach dem nächsten Foto")
        }
        store.setBlinking(name, false, in: id)
        XCTAssertTrue(try seen().driveStops.isEmpty)
        XCTAssertFalse(try seen().asksBlinking(name))
        XCTAssertEqual(Rules.verdict(try seen()), .clarifyFirst, "Nein entwarnt nicht")
        XCTAssertEqual(try seen().lampHint(name), "lamp.engine.hint")
        store.apply(photo, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertTrue(try seen().asksBlinking(name), "neues Foto, neue Frage")
    }

    /// J3: Gelb bekommt einen Satz, der zur Leuchte passt; der allgemeine bleibt die Ausnahme.
    @MainActor
    func testYellowLampsGetTheSentenceOfTheirGroup() throws {
        var general: [String] = [], count = 0
        for row in examinerRows where row[3] == "K" {
            let (store, id) = interior([(row[0], "yellow", row[1])])
            let seen = try XCTUnwrap(store.inspection(id))
            guard !seen.isStopLight(row[0]), !seen.asksAboutLights else { continue }
            count += 1
            XCTAssertNotEqual(seen.lampHint(row[0]), "result.warnings.unknown", "die Farbe ist bekannt: \(row[0])")
            if seen.lampHint(row[0]) == "result.warnings.hint" { general.append(row[0]) }
        }
        XCTAssertGreaterThan(count, 35)
        XCTAssertLessThanOrEqual(general.count, 8, "\(general)")
        for (name, key, action) in [("Motorkontrollleuchte", "engine", "result.warnings.off"), ("Airbag", "airbag", "result.warnings.off"), ("Gurtstraffer", "airbag", "result.warnings.off"),
                                    ("Airbag fault, service required", "airbag", "result.warnings.off"), ("ABS", "stability", "result.warnings.off"), ("ESP", "stability", "result.warnings.off"),
                                    ("ESP aus", "stabilityOff", "lamp.settle"), ("ESP off", "stabilityOff", "lamp.settle"), ("Reifendruck", "tire", "lamp.settle"),
                                    ("Bremsbelag", "pads", "lamp.settle"), ("Partikelfilter", "exhaust", "lamp.settle"), ("Vorglühanlage", "glow", "result.warnings.off"),
                                    ("Lenkung", "drivetrain", "lamp.settle"), ("Getriebe", "drivetrain", "lamp.settle"), ("Hochvoltsystem", "drivetrain", "lamp.settle"),
                                    ("Zahnriemen", "drivetrain", "lamp.settle"), ("Abblendlicht defekt", "bulb", "lamp.settle"), ("Bremslicht defekt", "bulb", "lamp.settle"),
                                    ("Schildkröte", "charge", "lamp.settle")] {
            let (store, id) = interior([(name, "yellow", "other")])
            let seen = try XCTUnwrap(store.inspection(id))
            XCTAssertEqual(seen.lampHint(name), "lamp.\(key).hint", name)
            XCTAssertEqual(seen.lampAction(name, isOn: true), action, name)
        }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let texts = try table(language)
            XCTAssertEqual(Set(LampAdvice.allCases.compactMap { texts[$0.hintKey] }).count, LampAdvice.allCases.count, language)
        }
    }

    /// J5: Ein leeres Elektroauto lädt man; die Starterbatterie und jede Störung bleiben ernst.
    @MainActor
    func testLowDriveBatteryMeansCharging() throws {
        for name in ["Batterie laden", "Ladestand niedrig", "Hochvoltbatterie Ladestand niedrig", "Akku fast leer", "Low battery charge EV", "Traction battery low", "Batterie de traction faible", "Batería baja recarga", "Accu EV leeg", "Bateria EV niska"] {
            let (store, id) = interior([(name, "yellow", "refill")])
            let seen = try XCTUnwrap(store.inspection(id))
            XCTAssertTrue(seen.driveStops.isEmpty && !seen.asksAboutLights, name)
            XCTAssertEqual(seen.lampHint(name), "lamp.charge.hint", name)
            XCTAssertGreaterThanOrEqual(LampSign(name: name, color: "red").level.rawValue, WarningLamp.Level.look.rawValue, name)
        }
        for name in ["Batterie", "Low battery", "Batterie schwach", "Batterie wird nicht geladen", "Hochvoltbatterie überhitzt", "Laden: Batterie Fehler", "Not charging"] {
            XCTAssertEqual(LampSign(name: name, color: "yellow").level, .stop, name)
        }
        XCTAssertEqual(LampSign(name: "Remote battery low", color: "yellow").note, .info)
    }

    /// K1: Eine Verneinung macht aus „laden“ das Gegenteil. Sie darf nie zum Rat werden.
    func testNegationNeverBecomesAdvice() {
        for name in ["Hochvoltbatterie nicht laden", "Akku nicht laden", "Do not recharge battery", "Do not charge battery", "EV battery low, do not charge", "Ne pas recharger la batterie",
                     "No recargar la batería de tracción", "Non ricaricare la batteria di trazione", "Não recarregar a bateria", "Batterij niet opladen", "Nie ładować baterii trakcyjnej"] {
            for color in [nil, "red", "yellow", "white"] {
                for kind in [nil, LampKind.refill, .indicator] {
                    XCTAssertNotEqual(LampSign(name: name, color: color, kind: kind).advice, .charge, name)
                    XCTAssertNil(LampSign(name: name, color: color, kind: kind).note, name)
                }
            }
        }
        for name in ["Nicht tanken", "Do not refuel", "Ne pas faire le plein", "Do not open hood", "Motorhaube nicht offen", "Não abrir o capô"] {
            for color in [nil, "red", "yellow"] { XCTAssertNil(LampSign(name: name, color: color).note, name) }
        }
        XCTAssertEqual(LampSign(name: "No fuel", color: "yellow").note, .refill)
        XCTAssertEqual(LampSign(name: "Tür nicht geschlossen", color: "red").note, .opening)
    }

    /// Sitzheizung und heiße Bremse bekommen nicht den Satz zum Vorglühen.
    func testSeatHeaterAndGlowingBrakeAreNotPreheating() {
        for name in ["Calentador de asiento", "Brake disc glowing", "Glowing brakes", "Seat glow indicator", "Bremse glow"] {
            XCTAssertNotEqual(LampAdvice.named(name), .glow, name)
        }
        for name in ["Vorglühlampe", "Glow plug", "Calentadores", "Luz de precalentamiento"] {
            XCTAssertEqual(LampAdvice.named(name), .glow, name)
        }
    }

    /// K2, K4: Kamera, Steller und Vorglühen sind keine Glühbirne.
    @MainActor
    func testLightControlsAndGlowPlugAreNoBulb() throws {
        for (name, key) in [("Fernlichtassistent Störung", "exhaust"), ("Scheinwerfer Leuchtweite", "exhaust"), ("Leuchtweitenregulierung", "exhaust"), ("Kurvenlicht defekt", "exhaust"),
                            ("High beam assist fault", "exhaust"), ("Headlight levelling fault", "exhaust"), ("Asystent świateł awaria", "exhaust"), ("Bochtverlichting defect", "exhaust"),
                            ("Vorglühlampe", "glow"), ("Vorglühen blinkt", "glow"), ("Glow plug", "glow"), ("Préchauffage", "glow"), ("Spia candelette", "glow"),
                            ("Abblendlicht defekt", "bulb"), ("Glühlampe defekt", "bulb"), ("Nebelscheinwerfer defekt", "bulb")] {
            let (store, id) = interior([(name, "yellow", "other")])
            XCTAssertEqual(store.inspection(id)?.lampHint(name), "lamp.\(key).hint", name)
        }
        XCTAssertEqual(LampSign(name: "Vorglühlampe", color: "red").level, .look, "wie die Vorglühanlage")
    }

    /// K3, K4: der wichtige Teil steht in jeder Sprache da.
    func testTyreAndGlowSentencesNameTheDanger() throws {
        for (language, flat, flashes) in [("de", "platt: nicht fahren", "blinkt"), ("en", "flat: do not drive", "flashes"), ("fr", "à plat : ne roulez pas", "clignote"),
                                          ("es", "desinflado: no conduzcas", "parpadea"), ("it", "a terra: non guidare", "lampeggia"), ("pt", "em baixo: não conduza", "piscar"),
                                          ("nl", "lek: niet rijden", "knippert"), ("pl", "bez powietrza: nie jedź", "miga")] {
            let texts = try table(language)
            XCTAssertTrue(try XCTUnwrap(texts["lamp.tire.hint"]).contains(flat), language)
            XCTAssertTrue(try XCTUnwrap(texts["lamp.glow.hint"]).contains(flashes), language)
        }
        for name in ["Reifenpanne", "Flat tyre"] { XCTAssertEqual(LampSign(name: name, color: "yellow").advice, .tire, name) }
    }

    /// K5: leeres Elektroauto, weitere Namen. Ohne Fahrakku im Namen bleibt es die Starterbatterie.
    func testMoreNamesForALowDriveBattery() {
        for name in ["HV battery low", "Charge battery soon", "Batteria di trazione scarica", "Niski poziom baterii trakcyjnej", "High voltage battery low", "Ladezustand niedrig",
                     "Batterie haute tension faible", "Batería de tracción descargada"] {
            let sign = LampSign(name: name, color: "yellow")
            XCTAssertEqual(sign.level, .check, name)
            XCTAssertEqual(sign.advice, .charge, name)
            XCTAssertNil(sign.note, name)
            XCTAssertGreaterThanOrEqual(LampSign(name: name, color: "red").level.rawValue, WarningLamp.Level.look.rawValue, name)
        }
        for name in ["Battery voltage low", "Batteria scarica", "Low battery charge", "Batterie déchargée", "HV battery fault", "HV battery coolant low"] {
            XCTAssertEqual(LampSign(name: name, color: name == "HV battery fault" ? "red" : "yellow").level, .stop, name)
        }
    }

    /// K6: fehlende Wörter aus der Messung des Prüfers und eigene.
    func testMissingDoorBeltAndTankWords() {
        for name in ["Auto mit offenen Türen", "Türwarnleuchte", "Frunk", "Frunk open", "Porta-malas", "Porta-malas aberto"] { XCTAssertEqual(LampSign(name: name, color: "red").note, .opening, name) }
        for name in ["Gurtwarner", "Gurtwarner Beifahrer", "Rücksitzgurt", "Rücksitzgurte"] { XCTAssertEqual(LampSign(name: name, color: "red").note, .belt, name) }
        for name in ["Restreichweite", "Diesel", "Gas low", "Faire le plein", "Fare rifornimento", "Gazole bas"] {
            XCTAssertEqual(LampSign(name: name, color: "yellow").note, .refill, name)
            XCTAssertEqual(LampSign(name: name, color: "red").level, .check, name)
        }
        for name in ["Gas", "Gasgeruch", "Rauch aus Frunk", "Diesel leak", "Water in diesel", "Diesel exhaust fluid low", "Rücksitzgurt Airbag"] {
            for color in [nil, "red", "yellow"] { XCTAssertNil(LampSign(name: name, color: color).note, name) }
        }
        for name in ["Sedile riscaldato", "Podgrzewanie fotela"] { XCTAssertEqual(LampSign(name: name, color: "yellow").note, .info, name) }
    }

    /// J7: Komfort und Erinnerungen in acht Sprachen.
    func testComfortLampsAreNoDefect() {
        for name in ["Sitzheizung", "Lenkradheizung", "Winterreifen", "Geschwindigkeitswarnung", "Heated seats", "Heated steering wheel", "Winter tyres", "Speed warning",
                     "Siège chauffant", "Volant chauffant", "Pneus hiver", "Alerte de vitesse", "Asiento calefactable", "Volante calefactable", "Neumáticos de invierno", "Aviso de velocidad",
                     "Sedili riscaldati", "Volante riscaldato", "Pneumatici invernali", "Avviso di velocità", "Banco aquecido", "Volante aquecido", "Pneus de inverno", "Aviso de velocidade",
                     "Stoelverwarming", "Stuurverwarming", "Winterbanden", "Snelheidswaarschuwing", "Podgrzewanie foteli", "Podgrzewanie kierownicy", "Opony zimowe", "Ostrzeżenie o prędkości"] {
            for color in [nil, "yellow", "green", "white"] { XCTAssertEqual(LampSign(name: name, color: color).note, .info, name) }
            XCTAssertEqual(LampSign(name: name, color: "red").level, .check, name)
            XCTAssertNil(LampSign(name: name + " defekt", color: "yellow").note, name)
        }
    }

    // MARK: Lauf 5: Gurt, Lenkung und alle üblichen Leuchten

    private let belts = ["Gurt", "Gurtwarnung", "Nicht angeschnallt", "Anschnallen", "Seat belt", "Fasten belt", "Fasten seat belt", "Seatbelt", "Ceinture de sécurité",
                         "Attachez votre ceinture", "Cinturón de seguridad", "Cintura di sicurezza", "Allacciare le cinture", "Cinto de segurança", "Veiligheidsgordel",
                         "Gordel om", "Pasy bezpieczeństwa", "Zapnij pas", "Pas bezpieczeństwa", "Buckle up"]

    @MainActor
    func testSeatBeltIsNoDefect() throws {
        for name in belts {
            for kind in ["seat_belt", "other", "unknown", ""] {
                for color in ["red", "yellow", "unknown"] {
                    let (store, id) = interior([(name, color, kind)])
                    let seen = try XCTUnwrap(store.inspection(id)), label = "\(name), \(kind), \(color)"
                    XCTAssertEqual(seen.note(name), .belt, label)
                    XCTAssertTrue(seen.driveStops.isEmpty && seen.issues(at: .interior).isEmpty && !seen.asksAboutLights, label)
                    XCTAssertEqual(Rules.verdict(seen), .tooEarly, label)
                    XCTAssertFalse(pdf(seen).joined().contains(name), label)
                    XCTAssertEqual(seen.lampHint(name), "lamp.belt.hint", label)
                }
            }
        }
        XCTAssertNil(LampSign(name: "Person mit Strich", color: "red", kind: .seatBelt).note, "nur der Name entwarnt")
        // Airbag und Rückhaltesystem bleiben eine Leuchte, die zu klären ist.
        for name in ["Airbag", "Gurtstraffer", "Airbag, Gurtstraffer", "Rückhaltesystem", "Seat belt pretensioner", "Restraint system", "SRS", "Airbag / Gurt",
                     "Prétensionneur de ceinture", "Pretensor del cinturón", "Pretensionatore cintura", "Pré-tensor do cinto", "Gordelspanner", "Napinacz pasa"] {
            for color in [nil, "red", "yellow"] {
                for kind in [nil, LampKind.airbag, .other] {
                    let sign = LampSign(name: name, color: color, kind: kind)
                    XCTAssertNil(sign.note, name)
                    XCTAssertEqual(sign.level, .check, name)
                }
            }
        }
        // Etwas Ernstes daneben geht vor.
        for name in ["Gurt, Öldruck", "Pas de pression d'huile", "Pas de charge batterie"] { XCTAssertEqual(LampSign(name: name, color: "red", kind: nil).level, .stop, name) }
        XCTAssertNil(LampSign(name: "Öldruck", color: "red", kind: .seatBelt).note)
        XCTAssertEqual(LampSign(name: "Öldruck", color: "red", kind: .seatBelt).level, .stop)
    }

    @MainActor
    func testSteeringGoesByColor() throws {
        let names = ["Lenkung", "Servolenkung", "Power steering", "Steering", "EPS", "Direction assistée", "Dirección asistida", "Servosterzo", "Direção assistida",
                     "Stuurbekrachtiging", "Wspomaganie kierownicy", "Servolenkung: Service nötig", "Lenkungssperre", "Lenkradschloss", "Lenkradverriegelung defekt",
                     "Steering column lock fault", "Antivol de direction", "Lenkhilfe", "Lenksystem"]
        for name in names {
            for kind in [nil, LampKind.steering, .other, .service, .immobilizer, .indicator] {
                XCTAssertEqual(LampSign(name: name, color: "red", kind: kind).level, .stop, "\(name), \(String(describing: kind))")
                XCTAssertEqual(LampSign(name: name, color: "yellow", kind: kind).level, .check, name)
                XCTAssertNil(LampSign(name: name, color: "green", kind: kind).note, name)
            }
            XCTAssertEqual(LampSign(name: name).level, .look, "ohne Farbe nachsehen lassen: \(name)")
        }
        XCTAssertEqual(LampSign(name: "Lenkrad mit Ausrufezeichen", color: "red", kind: .steering).level, .stop)
        let (store, id) = interior([("Lenkung", "red", "steering")])
        let seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.driveStops, [.light("Lenkung")])
        XCTAssertEqual(Rules.verdict(seen), .doNotDrive)
        let (calm, calmID) = interior([("Lenkung", "yellow", "steering")])
        XCTAssertEqual(calm.inspection(calmID).map { Rules.verdict($0) }, .clarifyFirst)
        XCTAssertEqual(calm.inspection(calmID)?.asksAboutLights, false)
    }

    /// G2: gleicher Name, zwei Leuchten. Es gilt die ernstere, egal in welcher Reihenfolge.
    @MainActor
    func testSameNameKeepsTheMoreSeriousLamp() throws {
        let cases: [((String, String), (String, String), WarningLamp.Level)] = [
            (("yellow", "engine"), ("unknown", "oil_pressure"), .stop), (("yellow", "engine"), ("red", "other"), .look),
            (("red", "seat_belt"), ("yellow", "engine"), .look), (("green", "indicator"), ("yellow", "service"), .check),
            (("yellow", "steering"), ("red", "steering"), .stop), (("yellow", "service"), ("red", "brake"), .stop),
        ]
        for (first, second, level) in cases {
            for pair in [[first, second], [second, first]] {
                let store = freshStore()
                let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
                store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: ["Warnleuchte", "Warnleuchte"], warningLightColors: pair.map(\.0),
                                            warningLightKinds: pair.map(\.1)), station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
                let seen = try XCTUnwrap(store.inspection(id))
                XCTAssertGreaterThanOrEqual(seen.lampLevel("Warnleuchte").rawValue, level.rawValue, "\(pair)")
                XCTAssertNil(seen.note("Warnleuchte"), "\(pair)")
            }
        }
    }

    /// G3: Die Checkliste zur Probefahrt nennt jede offene Frage, bis sie beantwortet ist.
    @MainActor
    func testOpenLampQuestionStandsOnTheDriveList() throws {
        for (name, color, kind) in [("Radnabe", "red", "other"), ("Handbremse", "red", "parking_brake")] {
            let (store, id) = interior([(name, color, kind)])
            XCTAssertEqual(store.inspection(id)?.driveWait, T("lamp.wait"), name)
            if kind == "other" { store.calmLight(name, in: id) } else { store.setWarningLight(name, cleared: true, in: id) }
            XCTAssertNil(try XCTUnwrap(store.inspection(id)).driveWait, name)
        }
        for (name, color, kind) in [("Gurt", "red", "seat_belt"), ("Airbag", "yellow", "airbag"), ("Lenkung", "red", "steering")] {
            let (store, id) = interior([(name, color, kind)])
            XCTAssertNil(try XCTUnwrap(store.inspection(id)).driveWait, name)
        }
    }

    /// Neue App mit alter Antwort und umgekehrt: Ohne oder mit unbekannter Kennung entscheiden Name und Farbe.
    func testOldAndNewAnswersStaySafe() throws {
        func sign(_ json: String, _ name: String) throws -> LampSign {
            let answer = try JSONDecoder().decode(StationAnalysis.self, from: Data(json.utf8))
            return LampSign(name: name, color: answer.lightColors[name], kind: answer.lightKinds[name].flatMap { LampKind(rawValue: $0) })
        }
        XCTAssertEqual(try sign(#"{"warning_lights": ["Öldruck"]}"#, "Öldruck").level, .stop, "Fassung 1")
        XCTAssertEqual(try sign(#"{"warning_lights": ["Gurt"]}"#, "Gurt").note, .belt, "Fassung 1")
        XCTAssertEqual(try sign(#"{"warning_lights": ["Lenkung"], "warning_light_colors": ["red"], "warning_light_kinds": ["other"]}"#, "Lenkung").level, .stop, "Fassung 6")
        XCTAssertEqual(try sign(#"{"warning_lights": ["Neu"], "warning_light_colors": ["red"], "warning_light_kinds": ["spaeter"]}"#, "Neu").level, .look, "spätere Fassung")
        XCTAssertEqual(try sign(#"{"warning_lights": ["Öldruck"], "warning_light_colors": ["blue"], "warning_light_kinds": ["spaeter"]}"#, "Öldruck").level, .stop)
    }

    /// Tabelle des Prüfers vom 28.12. (Nachprüfung nach Lauf 5), wörtlich übernommen: Name | Kennung | Rot | Gelb | Grün | ohne Farbe.
    /// S = Stopp, M = im Handbuch nachsehen, F = Frage zur Handbremse, K = klären, H = Hinweis, kein Mangel, x = kommt nicht vor.
    private let examinerTable = """
        Öldruck|oil_pressure|S|S|x|S
        Motorkühlmittel|coolant|S|S|x|S
        Kühlmitteltemperatur|coolant|S|S|x|S
        Kühlmittelstand zu niedrig|coolant|S|S|x|S
        Kühlmittel nachfüllen|coolant|S|K|x|S
        Bremsflüssigkeit nachfüllen|brake|S|S|x|S
        Motoröl nachfüllen|service|S|K|x|K
        Bremsanlage|brake|S|S|x|S
        Bremskraftverstärker|brake|S|S|x|S
        Bremskraftverteilung EBD|brake|S|K|x|K
        Handbremse|parking_brake|F|F|H|F
        Elektrische Parkbremse gestört|parking_brake|S|K|x|F
        Auto Hold|indicator|M|K|H|K
        Lenkung|steering|S|K|x|M
        Servolenkung|steering|S|K|x|M
        Lenkungssperre|immobilizer|S|K|x|M
        Generator|battery|S|S|x|S
        Batterie|battery|S|S|x|S
        Getriebe|other|S|K|x|M
        Getriebetemperatur|other|S|K|x|M
        Getriebe überhitzt|other|S|K|x|S
        Kupplung überhitzt|other|S|K|x|M
        Hochvoltbatterie|other|S|K|x|M
        Hochvoltsystem|other|S|K|x|M
        Elektroantrieb Störung|other|S|K|x|M
        Zentralwarnleuchte|other|S|K|x|M
        STOP|other|S|S|x|S
        Motorkontrollleuchte|engine|M|K|x|K
        Motorstörung|engine|M|K|x|K
        Motorleistung reduziert|engine|M|K|x|K
        Schildkröte|indicator|M|K|x|K
        Vorglühanlage|indicator|M|K|x|K
        Partikelfilter|other|M|K|x|K
        Abgassystem|other|M|K|x|K
        AdBlue|refill|M|K|x|K
        Airbag|airbag|K|K|x|K
        Gurtstraffer|airbag|K|K|x|K
        Beifahrerairbag aus|indicator|K|H|x|H
        Gurt|seat_belt|H|H|x|H
        Tür offen|door|H|H|x|H
        Motorhaube offen|door|H|H|x|H
        Heckklappe offen|door|H|H|x|H
        Tankdeckel offen|door|H|H|x|H
        ABS|other|M|K|x|K
        ESP|other|M|K|x|K
        ESP aus|indicator|K|K|x|K
        Reifendruck|tire_pressure|M|K|x|K
        Reifenpanne|tire_pressure|S|K|x|K
        Luftfederung|other|S|K|x|M
        Fahrwerk Störung|other|S|K|x|M
        Stoßdämpfer|other|S|K|x|M
        Anhängerkupplung nicht verriegelt|other|M|K|H|K
        Bremsbelag|brake_pads|M|K|x|K
        Bremslicht defekt|brake_light_bulb|K|K|x|K
        Abblendlicht defekt|other|K|K|x|K
        Scheinwerfer Leuchtweite|other|K|K|x|K
        Wegfahrsperre|immobilizer|K|K|x|K
        Schlüsselbatterie|indicator|H|H|x|H
        Schlüssel nicht erkannt|indicator|K|K|x|K
        Service|service|H|H|x|H
        Ölwechsel|service|H|H|x|H
        Ölstand niedrig|service|S|K|x|K
        Tankreserve|refill|H|H|x|H
        Scheibenwaschwasser|refill|H|H|x|H
        Abstandswarnung|distance_warning|K|K|x|K
        Notbremsassistent|distance_warning|K|K|x|K
        Spurhalteassistent|indicator|K|K|H|K
        Tempomat|indicator|K|K|H|H
        Fernlicht|indicator|x|x|H|H
        Nebelschlussleuchte|indicator|H|H|H|H
        Nebelscheinwerfer|indicator|x|H|H|H
        Blinker|indicator|x|H|H|H
        Standlicht|indicator|x|H|H|H
        Start-Stopp|indicator|K|K|H|K
        Eco|indicator|x|H|H|H
        READY|indicator|x|x|H|H
        Außentemperatur Glätte|indicator|H|H|x|H
        Wasser im Kraftstofffilter|other|S|K|x|K
        Kraftstoffdruck|other|S|K|x|M
        Katalysator überhitzt|other|S|K|x|M
        Bremssystem Rekuperation|brake|S|S|x|S
        Brandgefahr|other|S|S|x|S
        Differenzial Temperatur|other|S|K|x|M
        Allrad Störung|other|M|K|x|K
        Gasanlage|other|S|K|x|M
        Batterietemperatur|other|S|K|x|S
        Zahnriemen|service|S|K|x|M
        Kraftstoffleck|other|S|S|x|S
        """

    private var examinerRows: [[String]] { examinerTable.split(separator: "\n").map { $0.split(separator: "|").map(String.init) } }

    /// Abweichungen von der Tabelle, jede mit Grund: Name | Farbe | Ergebnis | Grund. Keine ist milder als das Soll.
    private let deviations = """
        Kühlmittel nachfüllen|yellow|S|Kühlmittel fehlt: Motorschaden möglich, wie der Kühlmittelstand
        Bremskraftverteilung EBD|yellow|S|Bremse im Namen stoppt immer
        Bremskraftverteilung EBD|unknown|S|Bremse im Namen stoppt immer
        Handbremse|green|F|die Frage klärt es, Grün kann falsch gelesen sein
        Elektrische Parkbremse gestört|yellow|F|die Frage zur Bremse gilt in jeder Farbe
        Getriebetemperatur|yellow|S|Überhitzung, wie „Getriebe überhitzt“ ohne Farbe
        Getriebetemperatur|unknown|S|Überhitzung, wie „Getriebe überhitzt“ ohne Farbe
        Getriebe überhitzt|yellow|S|der Name sagt überhitzt, die Farbe kann falsch gelesen sein
        Kupplung überhitzt|yellow|S|der Name sagt überhitzt, die Farbe kann falsch gelesen sein
        Kupplung überhitzt|unknown|S|wie „Getriebe überhitzt“ ohne Farbe
        Hochvoltbatterie|yellow|S|Batterie im Namen stoppt immer
        Hochvoltbatterie|unknown|S|Batterie im Namen stoppt immer
        ESP aus|red|M|ESP leuchtet sonst nie rot: nachsehen
        Anhängerkupplung nicht verriegelt|green|K|steht nicht auf der Liste harmloser Anzeigen
        Schlüsselbatterie|red|K|Regel: in Rot nie „kein Mangel“
        Service|red|K|Regel: in Rot nie „kein Mangel“
        Service|yellow|K|fälliger Service kostet beim Kauf Geld
        Service|unknown|K|fälliger Service kostet beim Kauf Geld
        Ölwechsel|red|K|Regel: in Rot nie „kein Mangel“
        Ölwechsel|yellow|K|fälliger Service kostet beim Kauf Geld
        Ölwechsel|unknown|K|fälliger Service kostet beim Kauf Geld
        Tankreserve|red|K|Regel: in Rot nie „kein Mangel“
        Scheibenwaschwasser|red|K|Regel: in Rot nie „kein Mangel“
        Notbremsassistent|red|M|Rot kann die Bremse meinen: nachsehen
        Nebelschlussleuchte|red|K|Regel: in Rot nie „kein Mangel“
        Außentemperatur Glätte|red|K|Regel: in Rot nie „kein Mangel“
        Katalysator überhitzt|yellow|S|der Name sagt überhitzt, die Farbe kann falsch gelesen sein
        Katalysator überhitzt|unknown|S|der Name sagt überhitzt, Brandgefahr
        Differenzial Temperatur|yellow|S|Überhitzung, wie „Getriebe überhitzt“ ohne Farbe
        Differenzial Temperatur|unknown|S|Überhitzung, wie „Getriebe überhitzt“ ohne Farbe
        Batterietemperatur|yellow|S|Batterie im Namen stoppt immer
        """

    /// Weitere übliche Bezeichnungen (Liste aus Lauf 5) für den Vergleich mit und ohne Kennung.
    private let usualNames = ["Öldruck", "Motorölstand niedrig", "Kühlmitteltemperatur", "Kühlmittelstand niedrig", "Motor kalt", "Batterie", "Bremse", "Bremsflüssigkeit", "Handbremse", "Elektrische Parkbremse gestört", "Bremsbelag", "Bremslicht defekt", "Bremse treten", "Auto Hold", "Berganfahrhilfe", "ABS", "ESP", "ESP aus", "Lenkung", "Lenkradschloss", "Airbag", "Gurtstraffer", "Beifahrer-Airbag aus", "Gurt", "Motorkontrollleuchte", "Reduzierte Leistung", "Vorglühanlage", "Partikelfilter", "Abgastemperatur", "AdBlue nachfüllen", "Wasser im Kraftstofffilter", "Kraftstoffreserve", "Tankdeckel offen", "Getriebe", "Getriebetemperatur", "Allradantrieb", "Differenzialsperre", "Luftfederung", "Reifendruck", "Tür offen", "Motorhaube offen", "Kofferraum offen", "Schiebedach offen", "Wegfahrsperre", "Diebstahlwarnanlage", "Schlüssel nicht erkannt", "Schlüsselbatterie schwach", "Service fällig", "Ölwechsel fällig", "Inspektion fällig", "Scheibenwaschwasser", "Glühlampe defekt", "Abblendlicht", "Fernlicht", "Standlicht", "Fernlichtassistent", "Nebelscheinwerfer", "Nebelschlussleuchte", "Leuchtweitenregulierung", "Blinker", "Warnblinker", "Anhängerblinker", "Kurvenlicht", "Tempomat", "Abstandsregeltempomat", "Abstandswarnung", "Notbremsassistent", "Notbremsassistent aus", "Spurhalteassistent", "Totwinkelwarner", "Müdigkeitswarnung", "Einparkhilfe", "Start-Stopp-Automatik", "Eco-Modus", "Außentemperatur", "Regensensor", "Heckscheibenheizung", "Ladekabel angeschlossen", "Hochvoltsystem", "Fahrbereit", "Allgemeine Warnung", "Warndreieck"]

    @MainActor
    func testEveryCommonLamp() throws {
        let code: (LampSign) -> String = { sign in
            if sign.note != nil { return "H" }
            switch sign.level {
            case .stop: return "S"
            case .look: return "M"
            case .ask: return "F"
            case .check, .unknown: return "K"
            }
        }
        let strictness = ["H": 0, "K": 1, "M": 2, "F": 2, "S": 3]
        var allowed: [String: String] = [:]
        for row in deviations.split(separator: "\n") {
            let parts = row.split(separator: "|").map(String.init)
            XCTAssertEqual(parts.count, 4)
            allowed[parts[0] + "|" + parts[1]] = parts[2]
        }
        XCTAssertEqual(examinerRows.count, 88)
        var counts: [String: Int] = [:]
        for row in examinerRows {
            let name = row[0], kind = try XCTUnwrap(LampKind(rawValue: row[1]), row[1])
            for (color, target) in zip(["red", "yellow", "green", "unknown"], row[2...]) where target != "x" {
                let label = "\(name), \(color)"
                let result = code(LampSign(name: name, color: color == "unknown" ? nil : color, kind: kind))
                counts[result, default: 0] += 1
                let deviation = allowed.removeValue(forKey: name + "|" + color)
                XCTAssertEqual(result, deviation ?? target, label)
                if deviation != nil {
                    XCTAssertNotEqual(result, target, "keine Abweichung mehr: \(label)")
                    XCTAssertGreaterThanOrEqual(strictness[result] ?? 0, strictness[target] ?? 9, label)
                }
                // Vom Foto bis zu Urteil und PDF.
                let store = freshStore()
                let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
                store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: [name], warningLightColors: [color], warningLightKinds: [kind.rawValue]),
                            station: .interior, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
                let seen = try XCTUnwrap(store.inspection(id))
                XCTAssertEqual(Rules.verdict(seen), result == "S" ? .doNotDrive : result == "H" ? .tooEarly : .clarifyFirst, label)
                XCTAssertEqual(!seen.driveStops.isEmpty, result == "S", label)
                XCTAssertEqual(seen.manualQuestions, result == "M" ? [name] : [], label)
                XCTAssertEqual(pdf(seen).joined().contains(name), result != "H", label)
                XCTAssertNotEqual(T(seen.lampHint(name)), seen.lampHint(name), label)
            }
        }
        XCTAssertTrue(allowed.isEmpty, "\(allowed)")
        print("Tabelle", counts)
    }

    /// Alltägliches bekommt einen Text, der dazu passt; „kein Mangel“ steht nie bei Rot.
    @MainActor
    func testEverydayLampsGetAFittingText() throws {
        for (name, color, kind, key) in [("Tankreserve", "yellow", "refill", "lamp.refill.hint"), ("Tankreserve", "red", "refill", "lamp.refill.low"),
                                         ("Tempomat", "green", "indicator", "lamp.info.hint"), ("Tempomat", "yellow", "indicator", "lamp.function.hint"),
                                         ("Fernlicht", "green", "indicator", "lamp.info.hint"), ("Fernlicht", "red", "indicator", "lamp.function.hint"),
                                         ("Auto Hold", "yellow", "indicator", "lamp.function.hint"), ("AdBlue", "yellow", "refill", "lamp.adblue.hint"),
                                         ("AdBlue", "red", "refill", "lamp.adblue.hint"), ("Schlüssel nicht erkannt", "yellow", "indicator", "lamp.key.hint"),
                                         ("Service", "yellow", "service", "lamp.service.hint"), ("Schildkröte", "yellow", "indicator", "lamp.charge.hint")] {
            let (store, id) = interior([(name, color, kind)])
            XCTAssertEqual(store.inspection(id)?.lampHint(name), key, "\(name), \(color)")
        }
    }

    func testKindSettlesNamesTheListDoesNotKnow() {
        XCTAssertEqual(level("Symbol mit Kanne", .oilPressure), .stop)
        XCTAssertEqual(level("Symbol", .parkingBrake), .ask)
        // Harmlose Kennung: Der unbekannte Name bleibt unbekannt.
        for kind in [LampKind.service, .door, .seatBelt, .refill, .indicator] {
            XCTAssertEqual(level("Symbol", kind), .unknown)
            XCTAssertNil(LampSign(name: "Symbol", kind: kind).note)
        }
        XCTAssertTrue(LampSign(name: "Kreis mit Ausrufezeichen", kind: .brake).isLitByHandbrake)
        XCTAssertFalse(LampSign(name: "Bremsflüssigkeit", kind: .brake).isLitByHandbrake)
        for name in openings { for color in [nil, "red", "yellow"] { XCTAssertEqual(LampSign(name: name, color: color, kind: .door).note, .opening, name) } }
        // Nur die Kennung sagt Gefahr: nachfragen. Sagt der Name Gefahr, bleibt es beim Stopp.
        XCTAssertEqual(level("Motorhaube offen", .brake, "red"), .look)
        XCTAssertEqual(level("Bremse", .brakePads, "yellow"), .stop)
        XCTAssertEqual(level("Ölstand niedrig", .oilPressure), .look)
        XCTAssertEqual(level("Ölstand niedrig", .oilPressure, "red"), .stop)
        XCTAssertEqual(level("Öldruck", .engine, "red"), .stop)
        XCTAssertEqual(level("Schlüsselbatterie", .battery, "red"), .look)
        XCTAssertEqual(level("Bremse", .parkingBrake, "red"), .stop)
        XCTAssertTrue(LampSign(name: "Bremse", color: "red", kind: .parkingBrake).isLitByHandbrake, "gefragt wird trotzdem")
        XCTAssertEqual(level("Bremsflüssigkeit", .parkingBrake), .stop)
        XCTAssertEqual(level("Handbremse", .oilPressure), .look)
        XCTAssertEqual(level("Drosselklappe", nil), .unknown, "keine Klappe zum Schließen")
        for name in ["Mala presión de aceite", "Hood: coolant leak", "Tür offen, Öldruck"] { XCTAssertEqual(level(name, nil), .stop, name) }
    }

    /// Die Prüfer-Listen mit der Kennung, die eine richtige Antwort nennt.
    func testExaminersNamesWithTheRightKind() {
        for name in ["Bremsscheiben und Beläge verschlissen", "Brake lining worn", "Garnitures de frein usées", "Forros de freno gastados"] {
            XCTAssertEqual(level(name, .brakePads, "yellow"), .check, name)
        }
        for name in ["Bremsleuchte links ausgefallen", "Third brake light out", "Feu stop gauche défectueux", "Luce stop posteriore guasta", "Światło hamowania uszkodzone"] {
            XCTAssertEqual(level(name, .brakeLightBulb, "red"), .check, name)
        }
        for (name, kind) in [("Oil can symbol", LampKind.oilPressure), ("Óleo dos travões", .brake), ("Koelvloeistofpeil laag", .coolant), ("Voyant de batterie", .battery),
                             ("Bremsflüssigkeitsstand prüfen", .brake), ("Ciśnienie oleju silnikowego", .oilPressure)] {
            for color in [nil, "red", "yellow"] { XCTAssertEqual(level(name, kind, color), .stop, name) }
        }
    }

    @MainActor
    private func interior(_ steps: [(String, String, String)]) -> (GarageStore, UUID) {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        for (name, color, kind) in steps {
            store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, warningLights: [name], warningLightColors: [color], warningLightKinds: [kind]),
                        station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        }
        return (store, id)
    }

    /// Rot ohne bekannten Namen: erst klären, nicht „in die Werkstatt“. Das Handbuch entscheidet.
    @MainActor
    func testUnknownRedLampAsksForTheManual() throws {
        let (store, id) = interior([("Radnabe", "red", "other")])
        var seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.manualQuestions, ["Radnabe"])
        XCTAssertTrue(seen.driveStops.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst)
        XCTAssertTrue(pdf(seen).contains(T("lamp.look", "Radnabe")))
        XCTAssertFalse(pdf(seen).joined().contains(T("stop.title")))
        store.calmLight("Radnabe", in: id)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertTrue(seen.manualQuestions.isEmpty && seen.driveStops.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst, "die Leuchte brennt weiter")
        store.confirmLight("Radnabe", in: id)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(seen.driveStops, [.light("Radnabe")])
        XCTAssertTrue(seen.manualQuestions.isEmpty)
        XCTAssertEqual(Rules.verdict(seen), .doNotDrive)
        // Ein weiteres Foto ohne die Leuchte nimmt weder die Frage noch die Antwort weg.
        let blank = StationAnalysis(odometerVisible: true, odometerKm: 90_000)
        store.apply(blank, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Radnabe")])
        let (other, otherID) = interior([("Radnabe", "red", "other")])
        other.apply(blank, station: .interior, images: [picture()], to: otherID, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(other.inspection(otherID)?.manualQuestions, ["Radnabe"])
    }

    /// Offene Haube, rot: schließen, kein Mangel, auch nicht im Bericht.
    @MainActor
    func testOpenBonnetIsNoDefect() throws {
        for name in openings {
            let (store, id) = interior([(name, "red", "door")])
            let seen = try XCTUnwrap(store.inspection(id))
            XCTAssertTrue(seen.driveStops.isEmpty && seen.issues(at: .interior).isEmpty && !seen.asksAboutLights, name)
            XCTAssertEqual(seen.state(.interior), .clear, name)
            XCTAssertEqual(Rules.verdict(seen), .tooEarly, name)
            XCTAssertFalse(pdf(seen).joined().contains(name), name)
            XCTAssertEqual(seen.lampHint(name), "lamp.open.hint")
        }
        let (store, id) = interior([("Motorhaube offen, Öldruck", "red", "door")])
        XCTAssertNil(store.inspection(id)?.note("Motorhaube offen, Öldruck"))
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Motorhaube offen, Öldruck")])
    }

    /// Eine harmlosere Kennung beim zweiten Foto macht die erste Meldung nicht kleiner.
    @MainActor
    func testLaterKindNeverLowersAStop() {
        for second in [("Bremsanlage", "yellow", "brake_pads"), ("Bremssystem", "unknown", "parking_brake"), ("Service", "yellow", "service")] {
            let (store, id) = interior([("Bremsanlage", "red", "brake"), second])
            XCTAssertEqual(store.inspection(id)?.isStopLight("Bremsanlage"), true, second.0)
        }
        // Der Stopp kommt hier nur aus der Kennung: Er bleibt mit und ohne die Leuchte auf dem zweiten Foto.
        for second in [("Symbol", "yellow", "service"), ("Airbag", "yellow", "airbag")] {
            let (store, id) = interior([("Symbol", "unknown", "oil_pressure"), second])
            XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Symbol")], second.0)
        }
        let (store, id) = interior([("Kanne", "red", "oil_pressure"), ("Öldruck", "red", "oil_pressure")])
        XCTAssertEqual(store.inspection(id)?.warningLights, ["Öldruck"], "dieselbe Kennung: nicht zweimal")
    }

    @MainActor
    func testKindsComeFromTheAnswer() throws {
        func kinds(_ json: String) throws -> [String: String] { try JSONDecoder().decode(StationAnalysis.self, from: Data(json.utf8)).lightKinds }
        XCTAssertEqual(try kinds(#"{"warning_lights": ["A", "B", "C"], "warning_light_kinds": ["brake", "unknown", "abs"]}"#), ["A": "brake"])
        XCTAssertEqual(try kinds(#"{"warning_lights": ["A", "B"], "warning_light_kinds": ["brake"]}"#), [:], "Zahl passt nicht")
        XCTAssertEqual(try kinds(#"{"warning_lights": ["A", "A"], "warning_light_kinds": ["brake", "door"]}"#), ["A": "brake"], "die ernstere gilt")
        XCTAssertEqual(try kinds(#"{"warning_lights": ["A"]}"#), [:], "ältere Fassung")
    }

    // MARK: M4 Verhandeln erst nach genug Stationen

    func testNegotiatingNeedsEnoughStations() {
        for count in 1...12 {
            var inspection = with([found(.front, "Riss", kind: "crack", .major, "high", 500, 900)])
            for station in StationID.allCases.dropFirst(count) { inspection.update(station) { $0 = StationRecord(station: station) } }
            XCTAssertEqual(inspection.doneCount, count)
            XCTAssertEqual(Rules.verdict(inspection), count >= Rules.conclusiveStations ? .withDiscount : .tooEarly, "\(count) Stationen")
        }
    }

    // MARK: L2 Reifen in mehreren Fotos

    private func picture() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30)).image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        }
    }

    @MainActor
    private func tires(_ steps: [StationAnalysis]) throws -> (GarageStore, UUID, Inspection) {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        for step in steps {
            store.apply(step, station: .tires, images: [picture()], to: id, isDemo: false, countsAnalysis: true, now: now)
        }
        return (store, id, try XCTUnwrap(store.inspection(id)))
    }

    @MainActor
    func testDangerOnOneAxleSurvivesThePhotoOfTheOther() throws {
        let front = StationAnalysis(treadVisible: true, treadFrontMm: 1.2), rear = StationAnalysis(treadVisible: true, treadRearMm: 6)
        for order in [[front, rear], [rear, front], [front, rear, StationAnalysis(treadVisible: true, treadFrontMm: 6, treadRearMm: 6)]] {
            let (store, id, seen) = try tires(order)
            XCTAssertEqual(seen.issues(at: .tires), [.lowTread])
            XCTAssertTrue(seen.gaps(at: .tires).isEmpty)
            XCTAssertEqual(seen.record(.tires).photos.count, order.count, "beide Achsen behalten ihr Foto")
            XCTAssertEqual(Rules.verdict(seen), .tooEarly, "erst eine Station fertig")
            store.setTreadChecked(front: true, true, in: id)
            let measured = try XCTUnwrap(store.inspection(id))
            XCTAssertTrue(measured.issues(at: .tires).isEmpty)
            XCTAssertTrue(pdf(measured).contains(T("tread.front.checked")))
        }
    }

    @MainActor
    func testDangerousTyreFindingSurvivesAndCanBeDismissed() throws {
        func bulge(_ part: String, _ severity: String) -> StationAnalysis {
            StationAnalysis(findings: [.init(location: "Beule " + part, kind: "tire", severity: severity, confidence: "high", reason: "", sellerQuestion: "",
                                             discountLow: 100, discountHigh: 200, photo: 1, spotX: 0.5, spotY: 0.5, part: part)])
        }
        let (store, id, seen) = try tires([bulge("front_wheel", "critical"), bulge("rear_wheel", "minor")])
        XCTAssertEqual(seen.findings.count, 2)
        XCTAssertEqual(seen.driveStops, [.tire("Beule front_wheel")])
        let old = try XCTUnwrap(seen.findings.first { $0.isCarried == true })
        XCTAssertEqual(old.photoIndex, 1, "zeigt weiter auf sein eigenes Foto")
        XCTAssertNotNil(store.image(seen.record(.tires).photos[1], inspectionID: id))
        // Dieselbe Stelle noch einmal, harmloser eingeschätzt: Es bleibt bei der ernsteren Aussage, gezählt einmal.
        let (_, _, again) = try tires([bulge("front_wheel", "critical"), bulge("front_wheel", "minor")])
        XCTAssertEqual(again.findings.map(\.severity), [.critical])
        // Neu auswerten derselben Fotos lässt den übernommenen Fund stehen.
        store.apply(bulge("rear_wheel", "minor"), station: .tires, images: [], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [.tire("Beule front_wheel")])
        store.setDismissed(old.id, in: id, true)
        XCTAssertEqual(store.inspection(id)?.driveStops, [])
        store.apply(bulge("rear_wheel", "minor"), station: .tires, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [], "„Stimmt nicht“ gilt")
    }

    @MainActor
    func testRedLampSurvivesAnotherPhotoUntilCleared() {
        let (store, id) = interior(["Öldruck"])
        let blank = StationAnalysis(odometerVisible: true, odometerKm: 90_000)
        store.apply(blank, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Öldruck")])
        store.apply(StationAnalysis(warningLights: ["Öldruckwarnleuchte"]), station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [.light("Öldruckwarnleuchte")], "nicht zweimal")
        XCTAssertEqual(store.inspection(id)?.odometer, 90_000)
        store.setWarningLight("Öldruckwarnleuchte", cleared: true, in: id)
        store.apply(blank, station: .interior, images: [picture()], to: id, isDemo: false, countsAnalysis: false, now: now)
        XCTAssertEqual(store.inspection(id)?.driveStops, [])
    }

    func testClearFindingGivesAVerdictDespiteGaps() {
        var inspection = with([found(.front, "Riss", kind: "crack", .major, "high", 500, 900)])
        inspection.update(.tires) { ($0.treadFrontMm, $0.treadRearMm) = (6, nil) }
        XCTAssertEqual(Rules.verdict(inspection), .withDiscount)
        XCTAssertFalse(inspection.isConclusive, "im Vergleich weiter kein Vorteil")
        inspection.findings = [found(.front, "Kratzer", .minor)]
        XCTAssertEqual(Rules.verdict(inspection), .tooEarly)
        inspection.findings = [found(.tires, "Bremsbeläge fast weg", kind: "brake", .major)]
        XCTAssertEqual(Rules.verdict(inspection), .workshopFirst)
    }

    // MARK: Kleine Punkte

    /// Ein Riss an der Ecke, einmal „Stoßfänger“, einmal „Kotflügel“ genannt: nachfragen, bis dahin einmal zählen.
    func testOneCrackOnTwoPartsIsAsked() {
        let a = found(.front, "Riss", kind: "crack", part: "front_bumper", side: "left"), b = found(.fenderFL, "Riss", kind: "crack", part: "fender", side: "left")
        XCTAssertEqual(Damage.relation(a, b), .unsure)
        var inspection = with([a, b])
        XCTAssertEqual(CarSums(inspection, Car()).high, 200)
        inspection.sameDamage = [Damage.key(a.id, b.id): false]
        XCTAssertEqual(CarSums(inspection, Car()).high, 400)
        XCTAssertEqual(Damage.relation(a, found(.fenderFL, kind: "dent", part: "fender", side: "left")), .different, "andere Art")
        XCTAssertEqual(Damage.relation(a, found(.fenderFR, kind: "crack", part: "fender", side: "right")), .different, "andere Seite")
        XCTAssertEqual(Damage.relation(a, found(.rearL, kind: "crack", part: "rear_bumper", side: "left")), .different, "weit weg")
        // Ein Zweifelsfall trennt nie zwei sichere Zwillinge.
        var twin = a
        twin.id = UUID()
        twin.station = .fenderFL
        let other = found(.fenderFR, kind: "crack", .major, "high", 900, 1_000, part: "fender")
        XCTAssertEqual(CarSums(findings: [a, twin, other], asking: nil).high, 1_200)
        // Ein möglicher Zwilling der sicheren beiden zählt bis zur Antwort nicht extra.
        let vague = found(.fenderFL, "Riss", kind: "crack", part: "headlight", side: "left")
        XCTAssertEqual(CarSums(findings: [a, vague], asking: nil).high, 200)
        XCTAssertTrue(Damage.links([a, vague], answers: [:]).contains(where: \.asks))
    }

    func testConsentPromisesBlackingOutOnlyWhereItExists() throws {
        let words = ["de": ["Kofferraum", "Motorraum", "Reifen", "Profil"], "en": ["boot", "engine bay", "tyres", "Profile"], "fr": ["coffre", "moteur", "pneus", "profil"],
                     "es": ["maletero", "motor", "neumáticos", "perfil"], "it": ["bagagliaio", "motore", "pneumatici", "profilo"],
                     "pt": ["bagageira", "motor", "pneus", "perfil"], "nl": ["kofferbak", "motor", "banden", "profiel"], "pl": ["bagażniku", "silniku", "oponach", "profilu"]]
        for language in languages {
            let text = try XCTUnwrap(table(language)["scan.consent"])
            for word in words[language] ?? ["fehlt"] { XCTAssertTrue(text.contains(word), "\(language) \(word)") }
        }
    }

    func testSumJustBelowTheCapIsNotRoundedAboveIt() {
        XCTAssertEqual(Rules.negotiation([found(.front, "Fund", .major, "high", 2_000, 2_380)], askingPrice: 6_848).high, 2_350)
        for price in stride(from: 500.0, through: 12_000, by: 37) {
            for high in stride(from: 100.0, through: 4_000, by: 130) {
                let range = Rules.negotiation([found(.front, "Fund", .major, "high", 50, high)], askingPrice: price)
                XCTAssertLessThanOrEqual(range.high, price * Rules.maxDiscountShare, "\(price) \(high)")
            }
        }
    }

    func testCapNeverExceedsItsShare() {
        for price in stride(from: 500.0, through: 30_000, by: 137) {
            let range = Rules.negotiation([found(.front, "Fund", .major, "high", 20_000, 40_000)], askingPrice: price)
            XCTAssertLessThanOrEqual(range.high, price * Rules.maxDiscountShare, "\(price)")
            XCTAssertLessThanOrEqual(range.low, range.high)
        }
        XCTAssertEqual(Rules.negotiation([found(.front, "Fund", .major, "high", 20_000, 40_000)], askingPrice: 6_673).high, 2_300)
    }

    @MainActor
    func testDismissedStaysDismissedAfterCorrection() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: now).id
        func answer(_ title: String, _ severity: String = "major") -> StationAnalysis {
            StationAnalysis(findings: [.init(location: title, kind: "scratch", severity: severity, confidence: "high", reason: "", sellerQuestion: "",
                                             discountLow: 100, discountHigh: 200)])
        }
        store.apply(answer("Kratzer"), station: .front, images: [picture()], to: id, isDemo: false, countsAnalysis: true, now: now)
        let first = try XCTUnwrap(store.inspection(id)?.findings.first)
        store.setDismissed(first.id, in: id, true)
        store.apply(answer("Kratzer am Rand"), station: .front, images: [], to: id, isDemo: false, countsAnalysis: true, now: now)
        XCTAssertEqual(store.inspection(id)?.findings.map(\.id), [first.id])
        XCTAssertEqual(store.inspection(id)?.findings.first?.dismissed, true)
        store.apply(answer("Kratzer am Rand", "critical"), station: .front, images: [], to: id, isDemo: false, countsAnalysis: true, now: now)
        XCTAssertEqual(store.inspection(id)?.findings.first?.dismissed, false, "ernster als vorher: zählt wieder")
    }

    func testNearlyNewCarGetsNoMileageStatement() {
        XCTAssertNil(Rules.usualMileage(firstRegistration: now.addingTimeInterval(-60 * 24 * 3600), now: now))
        XCTAssertNotNil(Rules.usualMileage(firstRegistration: now.addingTimeInterval(-400 * 24 * 3600), now: now))
    }

    func testReportsWithoutTheNewFieldsStayReadable() throws {
        let raw = try JSONEncoder().encode(judged())
        let text = String(decoding: raw, as: UTF8.self)
        XCTAssertFalse(text.contains("sameDamage") || text.contains("clearedLights"))
        XCTAssertEqual(try JSONDecoder().decode(Inspection.self, from: raw).judgedStations.count, 12)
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

    /// Größte Schrift: Kurze Wörter bekommen Zeichen gegen den Umbruch, lange und die Leerzeichen bleiben.
    func testShortWordsStayWhole() {
        XCTAssertEqual(ShortWords.whole("ab Fahrzeugschein"), "a\u{2060}b Fahrzeugschein")
        XCTAssertEqual(ShortWords.whole("gratis  da").replacingOccurrences(of: "\u{2060}", with: ""), "gratis  da")
    }
}

/// Die Bezahlseite zeigt den eigenen Befund, nie ein Beispiel als eigenes Ergebnis.
final class EigenerBefundTests: XCTestCase {
    @MainActor
    func testPaywallShowsOnlyARealOwnResult() {
        let car = Car(name: "Golf")
        var away = Car(name: "Polo")
        away.discarded = true
        let cars = [car.id: car, away.id: away]
        var sample = Inspection(carID: car.id, started: .now)
        sample.update(.front) { $0.done = true; $0.isDemo = true }
        var discarded = Inspection(carID: away.id, started: .now)
        discarded.update(.front) { $0.done = true }
        var real = Inspection(carID: car.id, started: .now)
        real.update(.front) { $0.done = true }

        XCTAssertNil(LupePaywall.ownResult([sample, discarded], car: { cars[$0] }))
        XCTAssertEqual(LupePaywall.ownResult([sample, discarded, real], car: { cars[$0] })?.inspection.id, real.id)
    }
}
