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
        let stop = ["Öldruck", "Oeldruck", "Motoröl", "Bremse", "Bremsflüssigkeit", "Handbremse", "Kühlmitteltemperatur", "Batterie", "Ladekontrolle",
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
            let rest = list.filter { ![StationID.front, .fenderFL].contains($0.station) && $0.part != "front_bumper" && $0.part != nil }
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
        XCTAssertEqual(Set(collected), ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID"])
    }

    // MARK: Kleine Punkte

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
        store.apply(answer("Kratzer"), station: .front, images: [UIImage()], to: id, isDemo: false, countsAnalysis: true, now: now)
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
}
