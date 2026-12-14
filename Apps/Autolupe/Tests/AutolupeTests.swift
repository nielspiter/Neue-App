import XCTest
import UIKit
import PhotoCore
@testable import Autolupe

/// Regeln ohne KI: Fahrgestellnummer (Prüfziffer, Modelljahr, Hersteller), Verhandlungsspanne, Urteil, Speicher.
/// Feste Daten und feste Zeitpunkte, nie die echte Uhrzeit.
final class AutolupeTests: XCTestCase {
    private let fixedNow = Date(timeIntervalSince1970: 1_797_000_000) // 11.12.2026

    // MARK: Fahrgestellnummer – Prüfziffer (Stelle 9)

    func testCheckDigitValidNorthAmerican() {
        // Lehrbuch-Beispiel mit Prüfziffer X.
        let vin = VIN("1M8GDM9AXKP042788")
        XCTAssertTrue(vin.isWellFormed)
        XCTAssertEqual(vin.expectedCheckDigit, "X")
        XCTAssertEqual(vin.checkResult, .valid)
        XCTAssertEqual(VIN("1HGCM82633A004352").checkResult, .valid)
        XCTAssertEqual(VIN("11111111111111111").checkResult, .valid)
    }

    func testCheckDigitWrongInNorthAmericaIsError() {
        // Letzte Stelle verändert: Prüfziffer passt nicht mehr.
        let vin = VIN("1HGCM82633A004353")
        if case .invalid(let expected) = vin.checkResult {
            XCTAssertNotEqual(expected, "3")
        } else {
            XCTFail("Nordamerika: falsche Prüfziffer muss als Fehler gelten")
        }
    }

    func testCheckDigitOutsideNorthAmericaIsOnlyHint() {
        // VW Europa: „Z“ an Stelle 9 – keine Aussage, kein Fehler.
        XCTAssertEqual(VIN("WVWZZZAUZGW123456").checkResult, .notUsed)
    }

    func testCleaningAndForbiddenLetters() {
        XCTAssertEqual(VIN(" wvw-zzz au zgw 123456 ").text, "WVWZZZAUZGW123456")
        let bad = VIN("WVWZZZAUZGO123456")
        XCTAssertFalse(bad.isWellFormed)
        XCTAssertEqual(bad.invalidPositions, [11])
        XCTAssertEqual(VIN("WVWZZZ").checkResult, .incomplete)
    }

    // MARK: Modelljahr (Stelle 10)

    // MARK: Fahrgestellnummer – Kamera-Scan

    func testScanFindsVinInBarcodeAndText() {
        // Code 39 aus Nordamerika mit führendem „I“.
        XCTAssertEqual(VIN.bestCandidate(in: ["I1HGCM82633A004352"])?.text, "1HGCM82633A004352")
        // Fahrzeugschein mit Beschriftung davor.
        XCTAssertEqual(VIN.bestCandidate(in: ["E  FIN: WVWZZZAUZGW123456"])?.text, "WVWZZZAUZGW123456")
        // Auf Gruppen verteilt.
        XCTAssertEqual(VIN.bestCandidate(in: ["WVW ZZZ AUZ GW 123456"])?.text, "WVWZZZAUZGW123456")
    }

    func testScanRepairsReadingErrors() {
        // O statt 0 gelesen: kommt in Fahrgestellnummern nie vor.
        XCTAssertEqual(VIN.bestCandidate(in: ["1HGCM82633AOO4352"])?.text, "1HGCM82633A004352")
    }

    func testScanPrefersMatchingCheckDigitAndIgnoresOtherNumbers() {
        XCTAssertEqual(VIN.bestCandidate(in: ["1HGCM82633A004353", "1HGCM82633A004352"])?.text, "1HGCM82633A004352")
        XCTAssertNil(VIN.bestCandidate(in: ["Kilometerstand 123456", "Erstzulassung 03/2016"]))
        XCTAssertNil(VIN.bestCandidate(in: []))
    }

    func testModelYearEurope() {
        XCTAssertEqual(VIN("WVWZZZAUZGW123456").modelYear(referenceYear: 2026), 2016)
        // „T“ = 1996 oder 2026; im Jahr 2026 gilt 2026.
        XCTAssertEqual(VIN("WVWZZZAUZTW123456").modelYear(referenceYear: 2026), 2026)
        // „W“ = 1998 oder 2028; 2028 liegt mehr als ein Jahr in der Zukunft.
        XCTAssertEqual(VIN("WVWZZZAUZWW123456").modelYear(referenceYear: 2026), 1998)
    }

    func testModelYearNorthAmericaUsesPositionSeven() {
        // Stelle 7 Ziffer → Zyklus bis 2009.
        XCTAssertEqual(VIN("1HGCM82633A004352").modelYear(referenceYear: 2026), 2003)
        XCTAssertEqual(VIN("1M8GDM9AXKP042788").modelYear(referenceYear: 2026), 1989)
        // Stelle 7 Buchstabe → ab 2010 (Tesla Model 3, „K“ = 2019).
        XCTAssertEqual(VIN("5YJ3E1EA7KF317000").modelYear(referenceYear: 2026), 2019)
    }

    // MARK: Hersteller, Modell, Werk

    func testManufacturerModelAndPlant() {
        let vin = VIN("WVWZZZAUZGW123456")
        XCTAssertEqual(vin.manufacturer?.brand, "Volkswagen")
        XCTAssertEqual(vin.modelCode, "AU")
        XCTAssertEqual(vin.modelName, "Golf VII")
        XCTAssertEqual(vin.plantName, "Wolfsburg")
        XCTAssertEqual(vin.serial, "123456")
        XCTAssertEqual(VIN("WBA8E9105GK123456").manufacturer?.brand, "BMW")
        XCTAssertEqual(VIN("TMBJJ7NE5G0123456").manufacturer?.brand, "Škoda")
        XCTAssertNil(VIN("ZZZ8E9105GK123456").manufacturer)
        // Werk nur, wo bekannt: BMW ohne Werk-Tabelle.
        XCTAssertNil(VIN("WBA8E9105GK123456").plantName)
    }

    func testListingMatch() {
        XCTAssertEqual(ListingMatch.make("Volkswagen", listing: "VW"), .match)
        XCTAssertEqual(ListingMatch.make("Volkswagen", listing: "Opel"), .mismatch)
        XCTAssertEqual(ListingMatch.make("Mercedes-Benz", listing: "Mercedes"), .match)
        XCTAssertEqual(ListingMatch.make("Škoda", listing: "Skoda"), .match)
        XCTAssertEqual(ListingMatch.make("BMW", listing: ""), .unknown)
        XCTAssertEqual(ListingMatch.model("Golf VII", listing: "Golf 1.4 TSI"), .match)
        XCTAssertEqual(ListingMatch.model("Golf VII", listing: "Polo"), .mismatch)
        XCTAssertEqual(ListingMatch.year(2016, registrationYear: 2016), .match)
        XCTAssertEqual(ListingMatch.year(2016, registrationYear: 2015), .match)
        XCTAssertEqual(ListingMatch.year(2016, registrationYear: 2019), .mismatch)
        XCTAssertEqual(ListingMatch.year(nil, registrationYear: 2019), .unknown)
    }

    // MARK: Verhandlungsspanne und Urteil

    private func finding(_ low: Double, _ high: Double) -> Finding {
        finding(.front, .major, "high", low, high)
    }

    private func finding(_ station: StationID, _ severity: Severity, _ confidence: String,
                         _ low: Double, _ high: Double) -> Finding {
        Finding(station: station, title: "x", kind: "paint", severity: severity, confidenceRaw: confidence,
                reason: "", question: "", discountLow: low, discountHigh: high)
    }

    func testNegotiationSumsAndRounds() {
        let r = Rules.negotiation([finding(210, 290), finding(.tires, .major, "medium", 180, 330)], askingPrice: nil)
        XCTAssertEqual(r.low, 350)   // 390 → abgerundet auf 50
        XCTAssertEqual(r.high, 650)  // 620 → aufgerundet auf 50
    }

    func testUncertainFindingsOnlyRaiseUpperBound() {
        let r = Rules.negotiation([finding(200, 300), finding(.front, .minor, "low", 100, 200)], askingPrice: nil)
        XCTAssertEqual(r.low, 200)
        XCTAssertEqual(r.high, 500)
    }

    func testNotesAndDismissedDoNotCount() {
        var dismissed = finding(500, 800)
        dismissed.dismissed = true
        let r = Rules.negotiation([dismissed, finding(.engine, .note, "high", 100, 100)], askingPrice: nil)
        XCTAssertEqual(r.low, 0)
        XCTAssertEqual(r.high, 0)
    }

    func testNegotiationCappedByAskingPrice() {
        let r = Rules.negotiation([finding(3000, 5000)], askingPrice: 10_000)
        XCTAssertEqual(r.low, 3000)
        XCTAssertEqual(r.high, 3500)  // höchstens 35 % des Preises
        let realistic = Rules.realisticPrice(askingPrice: 10_000, range: r)
        XCTAssertEqual(realistic?.low, 6500)
        XCTAssertEqual(realistic?.high, 7000)
    }

    func testSwappedBoundsAreNormalized() {
        let r = Rules.negotiation([finding(300, 200)], askingPrice: nil)
        XCTAssertEqual(r.low, 200)
        XCTAssertEqual(r.high, 300)
    }

    func testVerdict() {
        var inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertEqual(Rules.verdict(inspection), .tooEarly)
        for station in StationID.allCases { inspection.update(station) { $0.done = true } }
        XCTAssertEqual(Rules.verdict(inspection), .unremarkable)
        inspection.findings = [finding(200, 300)]
        XCTAssertEqual(Rules.verdict(inspection), .withDiscount)
        inspection.findings.append(finding(.engine, .critical, "medium", 1000, 3000))
        XCTAssertEqual(Rules.verdict(inspection), .workshopFirst)
    }

    func testStationStates() {
        var inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertEqual(inspection.state(.front), .open)
        inspection.update(.front) { $0.done = true }
        XCTAssertEqual(inspection.state(.front), .clear)
        inspection.findings = [finding(.front, .minor, "high", 0, 100)]
        XCTAssertEqual(inspection.state(.front), .check)
        inspection.findings.append(finding(.front, .major, "medium", 200, 300))
        XCTAssertEqual(inspection.state(.front), .flag)
        // Unsicherer deutlicher Befund ist nur „nachsehen“.
        inspection.findings = [finding(.front, .major, "low", 200, 300)]
        XCTAssertEqual(inspection.state(.front), .check)
        XCTAssertEqual(inspection.nextOpen(after: .front), .fenderFR)
        XCTAssertEqual(StationID.allCases.count, 12)
    }

    func testUsualMileage() {
        let first = Car.parseRegistration("03/2016")
        XCTAssertNotNil(first)
        let usual = Rules.usualMileage(firstRegistration: first, now: fixedNow)
        XCTAssertNotNil(usual)
        // Etwa 10,8 Jahre: 9.000–13.500 km je Jahr.
        XCTAssertEqual(usual!.lowerBound, 97_000, accuracy: 1_500)
        XCTAssertEqual(usual!.upperBound, 146_000, accuracy: 2_000)
        XCTAssertEqual(Rules.mileageCheck(118_400, usual: usual!), .usual)
        XCTAssertEqual(Rules.mileageCheck(40_000, usual: usual!), .low)
        XCTAssertEqual(Car.parseRegistration("2016").map { Calendar(identifier: .gregorian).component(.year, from: $0) }, 2016)
        XCTAssertNil(Car.parseRegistration("13/2016"))
    }

    func testNumberInput() {
        XCTAssertEqual(NumberInput.parse("12.900"), 12_900)
        XCTAssertEqual(NumberInput.parse("12 900 €"), 12_900)
        XCTAssertEqual(NumberInput.parse("118,400"), 118_400)
        XCTAssertEqual(NumberInput.parse("12900,50"), 12_900.5)
        XCTAssertNil(NumberInput.parse("abc"))
    }

    // MARK: Auswertung lesen

    func testAnalysisDecodingIsTolerant() throws {
        let json = Data("""
        {"is_vehicle": true, "summary": "ok", "findings": [{"location": "Lack", "severity": "major", "confidence": "medium",
         "discount_low": 300, "discount_high": 200}], "tread_visible": true, "tread_front_mm": 3.0, "tread_rear_mm": 40}
        """.utf8)
        let analysis = try JSONDecoder().decode(StationAnalysis.self, from: json)
        XCTAssertEqual(analysis.findings.count, 1)
        XCTAssertEqual(analysis.treadFront, 3.0)
        XCTAssertNil(analysis.treadRear)      // 40 mm ist unplausibel
        XCTAssertNil(analysis.odometer)
        let findings = analysis.findings(for: .fenderFR)
        XCTAssertEqual(findings.first?.discountLow, 200)
        XCTAssertEqual(findings.first?.discountHigh, 300)
        XCTAssertEqual(findings.first?.severity, .major)
        XCTAssertNoThrow(try JSONDecoder().decode(StationAnalysis.self, from: StationAnalysis.demoJSON))
    }

    // MARK: Speicher

    private func tempDir() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("autolupe-test-\(UUID().uuidString)", isDirectory: true)
    }

    private func image() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30)).image { ctx in
            UIColor.red.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        }
    }

    @MainActor
    func testStorePersistsCarsInspectionsAndPhotos() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let car = store.save(Car(name: "VW Golf VII", vin: "WVWZZZAUZGW123456", mileageKm: 118_400, askingPrice: 12_900))
        let inspection = store.startInspection(for: car.id, now: fixedNow)
        let analysis = try JSONDecoder().decode(StationAnalysis.self, from: StationAnalysis.demoJSON)
        store.apply(analysis, station: .fenderFR, images: [image(), image()], to: inspection.id, isDemo: true,
                    countsAnalysis: true, now: fixedNow)
        store.toggle("cl.drive.1", car: car.id)

        let reopened = GarageStore(directory: dir)
        XCTAssertEqual(reopened.cars.map(\.name), ["VW Golf VII"])
        let saved = try XCTUnwrap(reopened.inspection(inspection.id))
        XCTAssertTrue(saved.record(.fenderFR).done)
        XCTAssertEqual(saved.record(.fenderFR).photos.count, 2)
        XCTAssertEqual(saved.findings(at: .fenderFR).count, 1)
        XCTAssertNotNil(reopened.image(saved.record(.fenderFR).photos[0], inspectionID: inspection.id))
        XCTAssertTrue(reopened.isChecked("cl.drive.1", car: car.id))
        XCTAssertFalse(reopened.isChecked("cl.drive.1", car: nil))
        XCTAssertEqual(reopened.analysesToday(now: fixedNow), 1)
    }

    @MainActor
    func testReanalysisReplacesFindingsAndKeepsPhotos() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let car = store.save(Car(name: "Test"))
        let inspection = store.startInspection(for: car.id, now: fixedNow)
        let analysis = try JSONDecoder().decode(StationAnalysis.self, from: StationAnalysis.demoJSON)
        store.apply(analysis, station: .front, images: [image()], to: inspection.id, isDemo: false, countsAnalysis: true, now: fixedNow)
        store.apply(StationAnalysis(summary: "nichts"), station: .front, images: [], to: inspection.id, isDemo: false,
                    countsAnalysis: false, now: fixedNow)
        let saved = try XCTUnwrap(store.inspection(inspection.id))
        XCTAssertEqual(saved.findings.count, 0)
        XCTAssertEqual(saved.record(.front).photos.count, 1)
        XCTAssertEqual(saved.record(.front).analyses, 1)
        XCTAssertEqual(saved.state(.front), .clear)
    }

    @MainActor
    func testFreeInspectionIsExactlyOne() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let first = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow)
        XCTAssertTrue(store.isFree(first.id, station: .front))
        let analysis = StationAnalysis(summary: "ok")
        store.apply(analysis, station: .front, images: [], to: first.id, isDemo: false, countsAnalysis: true, now: fixedNow)
        store.apply(analysis, station: .front, images: [], to: first.id, isDemo: false, countsAnalysis: true, now: fixedNow)
        XCTAssertFalse(store.isFree(first.id, station: .front), "je Station höchstens zwei Gratis-Auswertungen")
        XCTAssertTrue(store.isFree(first.id, station: .rear))
        let second = store.startInspection(for: store.save(Car(name: "B")).id, now: fixedNow)
        XCTAssertFalse(store.isFree(second.id, station: .front), "nur eine Gratis-Besichtigung")
        // „Alles löschen“ setzt die Gratis-Besichtigung nicht zurück.
        store.deleteAll()
        XCTAssertTrue(store.freeInspectionUsed)
        XCTAssertTrue(store.cars.isEmpty)
    }

    @MainActor
    func testUnreadableFileIsKeptAside() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data("kaputt".utf8).write(to: dir.appendingPathComponent("garage.json"))
        let store = GarageStore(directory: dir)
        XCTAssertTrue(store.cars.isEmpty)
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path)
        XCTAssertTrue(files.contains { $0.hasPrefix("garage-unlesbar-") })
    }
}
