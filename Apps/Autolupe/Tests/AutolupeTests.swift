import XCTest
import SwiftUI
import UIKit
import AVFoundation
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
        XCTAssertEqual(ListingMatch.model(VIN("WVWZZZAUZGW123456").model, listing: "Golf 1.4 TSI"), .match)
        XCTAssertEqual(ListingMatch.model(VIN("WVWZZZAUZGW123456").model, listing: "Polo"), .mismatch)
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

    func testOnlyUnsureFindingsAreMarkedInTheList() {
        XCTAssertEqual(finding(.front, .major, "low", 100, 200).listDoubt, Confidence.low.title)
        XCTAssertEqual(finding(.front, .major, "etwas anderes", 100, 200).listDoubt, Confidence.low.title)
        XCTAssertNil(finding(.front, .major, "medium", 100, 200).listDoubt)
        XCTAssertNil(finding(.front, .major, "high", 100, 200).listDoubt)
        var rejected = finding(.front, .major, "low", 100, 200)
        rejected.dismissed = true
        XCTAssertNil(rejected.listDoubt)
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
        inspection = complete()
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
        // Unsicherer deutlicher Fund ist nur „nachsehen“.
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
        // Etwa 10,8 Jahre: 5.000–17.000 km je Jahr.
        XCTAssertEqual(usual!.lowerBound, 53_900, accuracy: 1_000)
        XCTAssertEqual(usual!.upperBound, 183_300, accuracy: 2_500)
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
        XCTAssertEqual(NumberInput.parse("12900.50"), 12_900.5, "Punkt als Dezimalzeichen")
        XCTAssertEqual(NumberInput.parse("12,900.50"), 12_900.5)
        XCTAssertEqual(NumberInput.parse("12.900,5"), 12_900.5)
        XCTAssertEqual(NumberInput.parse("1.250.000"), 1_250_000)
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

    /// Echte Antwort mit einem Fund samt Fundstelle auf dem zweiten Foto.
    private func realAnalysis() -> StationAnalysis {
        StationAnalysis(findings: [
            .init(location: "Delle", kind: "dent", severity: "major", confidence: "high", reason: "Reflex knickt", sellerQuestion: "Woher?",
                  discountLow: 200, discountHigh: 400, photo: 2, spotX: 0.6, spotY: 0.3),
        ])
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
        let analysis = realAnalysis()
        store.apply(analysis, station: .fenderFR, images: [image(), image()], to: inspection.id, isDemo: false,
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
        let analysis = realAnalysis()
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

    // MARK: Fundstelle, unklares Foto, Beispiel (P1, P3, D4)

    func testSpotIsReadOnlyWhenPlausible() throws {
        let json = Data("""
        {"findings": [
          {"location": "a", "photo": 2, "spot_x": 0.6, "spot_y": 0.3},
          {"location": "b", "photo": 3, "spot_x": 0.6, "spot_y": 0.3},
          {"location": "c", "photo": 1, "spot_x": 1.4, "spot_y": 0.3},
          {"location": "d"}]}
        """.utf8)
        let list = try JSONDecoder().decode(StationAnalysis.self, from: json).findings(for: .front, photoCount: 2)
        XCTAssertEqual(list[0].photoIndex, 1)
        XCTAssertEqual(list[0].spot, CGPoint(x: 0.6, y: 0.3))
        XCTAssertNil(list[1].spot, "drittes Foto gibt es nicht")
        XCTAssertNil(list[2].spot, "außerhalb des Bildes")
        XCTAssertNil(list[3].spot, "alte Antwort ohne Fundstelle")
    }

    func testOldReportsWithoutNewFieldsStayReadable() throws {
        var inspection = Inspection(carID: UUID(), started: fixedNow)
        inspection.findings = [finding(200, 300)]
        let raw = try JSONSerialization.jsonObject(with: JSONEncoder().encode(inspection)) as? [String: Any]
        let old = try XCTUnwrap(raw)
        // Leere Felder schreibt der Kodierer gar nicht: So sahen die Dateien vor der Änderung aus.
        let item = try XCTUnwrap((old["findings"] as? [[String: Any]])?.first)
        XCTAssertNil(item["photoIndex"])
        let data = try JSONSerialization.data(withJSONObject: old)
        XCTAssertEqual(try JSONDecoder().decode(Inspection.self, from: data).findings.count, 1)
    }

    /// Das Schild deckt keinen Ring, auch nicht den eigenen, und bleibt im Bild.
    func testPriceTagNeverCoversARing() {
        let ring: CGFloat = 112
        let tag = CGSize(width: 106, height: 30)
        for width: CGFloat in [375, 390, 393, 440] {
            let box = CGSize(width: width, height: 420)
            for pair in [[DemoData.Sample.golfCrack, .golfScuffs], [.octaviaDent, .octaviaScratch], [.astraGlass]] {
                let spots = pair.map(\.spot)
                let focus = CGPoint(x: spots.map(\.x).reduce(0, +) / CGFloat(spots.count), y: spots.map(\.y).reduce(0, +) / CGFloat(spots.count))
                let rect = SpotCrop.imageRect(image: CGSize(width: 1040, height: 780), box: box, spot: focus)
                let centers = spots.map { SpotCrop.ringCenter(imageRect: rect, box: box, spot: $0, ring: ring) }
                for index in centers.indices {
                    let others = centers.indices.filter { $0 != index }.map { centers[$0] }
                    let place = CGRect(origin: SpotCrop.tagOrigin(ring: centers[index], others: others, diameter: ring, tag: tag, box: box), size: tag)
                    XCTAssertTrue(CGRect(origin: .zero, size: box).contains(place))
                    for center in centers {
                        let circle = CGRect(x: center.x - ring / 2, y: center.y - ring / 2, width: ring, height: ring)
                        XCTAssertFalse(circle.intersects(place), "\(pair[index]) bei \(width)")
                    }
                }
            }
        }
    }

    func testRingStaysOnTheSpotInsideTheCrop() {
        let box = CGSize(width: 360, height: 220)
        // Hochkant-Foto: Der Ausschnitt folgt der Stelle, der Ring bleibt ganz sichtbar.
        for spot in [CGPoint(x: 0.5, y: 0.1), CGPoint(x: 0.02, y: 0.98), CGPoint(x: 0.6, y: 0.5)] {
            let rect = SpotCrop.imageRect(image: CGSize(width: 900, height: 1200), box: box, spot: spot)
            XCTAssertLessThanOrEqual(rect.minY, 0)
            XCTAssertGreaterThanOrEqual(rect.maxY, box.height - 0.01, "kein leerer Rand")
            XCTAssertGreaterThanOrEqual(rect.maxX, box.width - 0.01)
            let ring = SpotCrop.ringCenter(imageRect: rect, box: box, spot: spot, ring: 44)
            XCTAssertTrue((26...334).contains(ring.x))
            XCTAssertTrue((26...194).contains(ring.y))
        }
        let rect = SpotCrop.imageRect(image: CGSize(width: 900, height: 1200), box: box, spot: CGPoint(x: 0.6, y: 0.5))
        let ring = SpotCrop.ringCenter(imageRect: rect, box: box, spot: CGPoint(x: 0.6, y: 0.5), ring: 44)
        XCTAssertEqual(ring.x, 216, accuracy: 0.01)
        XCTAssertEqual(ring.y, 110, accuracy: 0.01)
    }

    @MainActor
    func testUnclearPhotoLeavesStationOpen() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow).id
        store.apply(StationAnalysis(summary: "", retakeTip: "Zu dunkel."), station: .front, images: [image()], to: id, isDemo: false,
                    countsAnalysis: true, now: fixedNow)
        XCTAssertEqual(store.inspection(id)?.state(.front), .open, "zu dunkel ist kein „ohne Fund“")
        XCTAssertEqual(store.inspection(id)?.record(.front).retakeTip, "Zu dunkel.")
        XCTAssertEqual(store.inspection(id)?.doneCount, 0)
        store.apply(realAnalysis(), station: .front, images: [image(), image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        XCTAssertEqual(store.inspection(id)?.state(.front), .flag)
        XCTAssertNil(store.inspection(id)?.record(.front).retakeTip)
    }

    func testTipWithFindingsIsNotInconclusive() {
        var analysis = realAnalysis()
        analysis.retakeTip = "Noch näher ran."
        XCTAssertFalse(analysis.isInconclusive)
        XCTAssertFalse(StationAnalysis(treadVisible: true, treadFrontMm: 3, retakeTip: "Tipp").isInconclusive)
        XCTAssertTrue(StationAnalysis(retakeTip: "Zu dunkel.").isInconclusive)
    }

    @MainActor
    func testSampleNeverCountsAndIsMarked() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow).id
        store.apply(.sample(for: .fenderFR), station: .fenderFR, images: [image()], to: id, isDemo: true, countsAnalysis: true, now: fixedNow)
        XCTAssertFalse(store.freeInspectionUsed, "ein Beispiel verbraucht die Gratis-Besichtigung nicht")
        XCTAssertEqual(store.analysesToday(now: fixedNow), 0)
        XCTAssertEqual(store.inspection(id)?.hasSample, true)
        XCTAssertEqual(store.inspection(id)?.findings.count, 2)
        XCTAssertTrue(StationAnalysis.sample(for: .engine).findings.isEmpty, "nur der Kotflügel hat ein Beispiel")
        XCTAssertNotNil(SamplePhoto.image, "Beispielbild liegt in der App")
    }

    // MARK: Urteil (P2)

    private func complete(_ stations: [StationID] = StationID.allCases) -> Inspection {
        var inspection = Inspection(carID: UUID(), started: fixedNow)
        for station in stations {
            inspection.update(station) {
                $0.done = true
                // Wirklich beurteilt: Profil vorn und hinten gesehen, Anzeigen gelesen.
                if station == .tires { ($0.treadFrontMm, $0.treadRearMm) = (5, 5) }
                if station == .interior { $0.odometerKm = 118_400 }
            }
        }
        return inspection
    }

    func testVerdictNeedsTheImportantStations() {
        // Neun Stationen, aber ohne Motorraum: noch kein Urteil.
        func without(_ skip: Set<StationID>) -> Inspection { complete(StationID.allCases.filter { !skip.contains($0) }) }
        XCTAssertEqual(Rules.verdict(without([.engine, .front, .rear])), .tooEarly)
        XCTAssertEqual(Rules.verdict(without([.trunk, .front, .rear])), .unremarkable)
    }

    func testVerdictClarifiesLightsOdometerAndUncertainDanger() {
        var lights = complete()
        lights.update(.interior) { $0.warningLights = ["Airbag"] }
        XCTAssertEqual(Rules.verdict(lights), .clarifyFirst)
        var odometer = complete()
        odometer.update(.interior) { $0.odometerKm = 152_000 }
        XCTAssertEqual(Rules.verdict(odometer, listedKm: 118_400), .clarifyFirst)
        XCTAssertEqual(Rules.verdict(odometer, listedKm: 150_000), .unremarkable)
        var unsure = complete()
        unsure.findings = [finding(.engine, .critical, "low", 0, 0)]
        XCTAssertEqual(Rules.verdict(unsure), .clarifyFirst)
        // Ernstes gilt auch, wenn erst eine Station fertig ist.
        var early = complete([.engine])
        early.findings = [finding(.engine, .critical, "high", 1000, 2000)]
        XCTAssertEqual(Rules.verdict(early), .workshopFirst)
    }

    func testIllegalTreadIsNeverUnremarkable() {
        var inspection = complete()
        inspection.update(.tires) { $0.treadFrontMm = 1.4 }
        XCTAssertEqual(Rules.verdict(inspection), .withDiscount)
        inspection.update(.tires) { $0.treadFrontMm = 1.6 }
        XCTAssertEqual(Rules.verdict(inspection), .unremarkable)
    }

    func testOdometerConflictIgnoresRounding() {
        XCTAssertFalse(Rules.odometerConflict(read: 118_400, listed: 118_000))
        XCTAssertFalse(Rules.odometerConflict(read: 121_000, listed: 118_400), "Fahrten während des Verkaufs")
        XCTAssertTrue(Rules.odometerConflict(read: 130_000, listed: 118_400))
        XCTAssertFalse(Rules.odometerConflict(read: nil, listed: 118_400))
    }

    private func lightest(_ list: Inspection...) -> UUID? { Rules.lightestFindings(list) }

    /// „Leichteste Funde“ ist ein Hinweis, keine Kaufempfehlung: Der Preis zählt nicht mit.
    func testLightestFindingsNeedsTwoFairReports() {
        let clean = complete()
        var flawed = complete()
        flawed.findings = [finding(200, 300)]
        XCTAssertEqual(lightest(clean, flawed), clean.id)
        XCTAssertEqual(lightest(flawed, clean), clean.id)
        XCTAssertNil(lightest(clean), "allein ist nichts das Leichteste")
        XCTAssertNil(Rules.lightestFindings([]))
        let short = complete([.front])
        XCTAssertNil(lightest(short, flawed), "kaum angesehen zählt nicht")
        var sample = complete()
        sample.update(.front) { $0.isDemo = true }
        XCTAssertNil(lightest(sample, flawed), "Beispiele zählen nicht neben echten Berichten")
        var flawedSample = flawed
        flawedSample.id = UUID()
        flawedSample.update(.front) { $0.isDemo = true }
        XCTAssertEqual(lightest(sample, flawedSample), sample.id, "nur Beispiele: untereinander vergleichbar")
        XCTAssertNil(lightest(clean, complete()), "Gleichstand: keines")
    }

    private func lowest(_ list: [(Inspection, Double?)]) -> UUID? {
        Rules.lowestPrice(list.map { (inspection: $0.0, sums: CarSums(findings: $0.0.findings, asking: $0.1)) })
    }

    func testLowestPriceOnlyWhenClear() {
        var a = complete()
        a.findings = [finding(200, 400)]
        var b = complete()
        b.findings = [finding(100, 200)]
        XCTAssertEqual(lowest([(a, 10_000), (b, 12_000)]), a.id)
        XCTAssertNil(lowest([(a, 10_000)]), "allein ist nichts das Günstigste")
        XCTAssertNil(lowest([(a, 10_000), (b, nil)]), "ein Preis fehlt")
        XCTAssertNil(lowest([(a, 10_000), (b, 9_800)]), "9.600–9.800 gegen 9.600–9.700: nicht klar tiefer")
        var danger = complete()
        danger.findings = [finding(.engine, .critical, "high", 1000, 2000)]
        XCTAssertNil(lowest([(danger, 5_000), (b, 12_000)]), "wer erst in die Werkstatt soll, wird nicht hervorgehoben")
    }

    /// Kein Text des Vergleichs rät zum Kauf.
    func testComparisonHintsNeverAdviseToBuy() throws {
        let words = ["de": ["kauf", "best", "empf"], "en": ["buy", "best", "recommend"], "fr": ["achet", "meilleur"], "es": ["compr", "mejor"],
                     "it": ["compra", "miglior"], "pt": ["compr", "melhor"], "nl": ["koop", "beste"], "pl": ["kup", "najlep"]]
        for (language, list) in words {
            for key in ["reports.lightest", "reports.lowest"] {
                let text = try XCTUnwrap(table(language)[key]).lowercased()
                for word in list { XCTAssertFalse(text.contains(word), "\(language) \(key)") }
            }
        }
    }

    // MARK: Rundgang weiterführen, löschen (P4, P5)

    @MainActor
    func testWalkContinuesUntilAllStationsAreDone() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let car = store.save(Car(name: "A"))
        let first = store.startInspection(for: car.id, now: fixedNow)
        store.skip(.front, in: first.id)
        store.apply(realAnalysis(), station: .fenderFR, images: [], to: first.id, isDemo: false, countsAnalysis: true, now: fixedNow)
        store.finish(first.id, now: fixedNow)
        let again = store.startInspection(for: car.id, now: fixedNow.addingTimeInterval(60))
        XCTAssertEqual(again.id, first.id, "Bericht ansehen beendet den Rundgang nicht endgültig")
        XCTAssertNil(again.finished)
        for station in StationID.allCases where station != .front {
            store.apply(StationAnalysis(), station: station, images: [], to: first.id, isDemo: false, countsAnalysis: false, now: fixedNow)
        }
        XCTAssertEqual(store.inspection(first.id)?.resumeStation, .front, "übersprungene Station ist wieder erreichbar")
        store.apply(StationAnalysis(), station: .front, images: [], to: first.id, isDemo: false, countsAnalysis: false, now: fixedNow)
        XCTAssertNotEqual(store.startInspection(for: car.id, now: fixedNow.addingTimeInterval(120)).id, first.id)
        XCTAssertEqual(store.reports.count, 1, "leerer Rundgang ist kein Bericht")
        XCTAssertEqual(store.latestInspection(for: car.id)?.id, first.id)
    }

    @MainActor
    func testDeleteCarRemovesReportsPhotosAndTicks() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let keep = store.save(Car(name: "Bleibt"))
        let car = store.save(Car(name: "Weg"))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        store.apply(realAnalysis(), station: .front, images: [image(), image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        store.toggle("cl.drive.1", car: car.id)
        let photo = store.photoURL(try XCTUnwrap(store.inspection(id)?.record(.front).photos.first), inspectionID: id)
        XCTAssertTrue(FileManager.default.fileExists(atPath: photo.path))
        store.deleteCar(car.id)
        XCTAssertFalse(FileManager.default.fileExists(atPath: photo.path))
        XCTAssertNil(store.inspection(id))
        XCTAssertFalse(store.isChecked("cl.drive.1", car: car.id))
        XCTAssertEqual(store.currentCar?.id, keep.id)
    }

    @MainActor
    func testDeleteAllLeavesNothingBehind() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data("kaputt".utf8).write(to: dir.appendingPathComponent("garage.json"))
        let store = GarageStore(directory: dir)
        let car = store.save(Car(name: "A"))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        store.apply(realAnalysis(), station: .front, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        CarDraft(car: Car(name: "Entwurf"), price: "1", km: "2").save()
        let pdf = try ReportExport.write(inspection: try XCTUnwrap(store.inspection(id)), car: car)
        XCTAssertTrue(FileManager.default.fileExists(atPath: pdf.path))
        store.deleteAll()
        XCTAssertNil(CarDraft.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: pdf.path))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: dir.path), ["garage.json"], "keine Fotos, keine Sicherungen")
    }

    // MARK: Teilen (P6)

    func testReportFileCarriesReasonsAndOpenStations() throws {
        var inspection = complete([.front, .tires])
        inspection.findings = [finding(200, 300)]
        inspection.findings[0].reason = "Heller als die Tür"
        inspection.update(.tires) { $0.treadFrontMm = 2.4 }
        let blocks = ReportExport.blocks(inspection: inspection, car: Car(name: "Golf", mileageKm: 118_400))
        var text = ""
        for block in blocks {
            switch block {
            case .heading(let t), .paragraph(let t), .note(let t): text += t + "\n"
            case .keyValues(let rows): text += rows.map { $0.0 + ": " + $0.1 }.joined(separator: "\n") + "\n"
            case .table(let table): text += table.rows.map { $0.joined(separator: " | ") }.joined(separator: "\n") + "\n"
            default: break
            }
        }
        XCTAssertTrue(text.contains("Heller als die Tür"))
        XCTAssertTrue(text.contains(T("tread.low")), "Profil nur als Eindruck")
        XCTAssertFalse(text.contains("2,4") || text.contains("2.4") || TreadWording.namesMillimetres(text), "kein Millimeterwert aus einem Foto")
        XCTAssertTrue(text.contains(StationID.engine.title), "offene Stationen stehen dabei")
        XCTAssertTrue(text.contains(T("report.noExpertise")))
        XCTAssertFalse(text.contains(T("demo.note")))
        inspection.update(.front) { $0.isDemo = true }
        let marked = ReportExport.blocks(inspection: inspection, car: Car(name: "Golf"))
        XCTAssertTrue(marked.contains { if case .note(let t) = $0 { return t == T("demo.note") } else { return false } })
        ReportExport.cleanUp()
        XCTAssertFalse(FileManager.default.fileExists(atPath: ReportExport.folder.path))
    }

    // MARK: Fahrgestellnummer (P7)

    func testModelYearOnlyWhereTheMakeUsesIt() {
        // BMW und Mercedes setzen Stelle 10 in Europa anders: keine Aussage.
        XCTAssertNil(VIN("WBA8E9105GK123456").modelYear(referenceYear: 2026))
        XCTAssertNil(VIN("WDD2050041R123456").modelYear(referenceYear: 2026))
        // T = 1996 oder 2026: Die Erstzulassung entscheidet.
        XCTAssertEqual(VIN("WVWZZZAUZTW123456").modelYear(referenceYear: 2026, registrationYear: 1997), 1996)
        XCTAssertEqual(VIN("WVWZZZAUZTW123456").modelYear(referenceYear: 2026, registrationYear: 2026), 2026)
        // Lagerwagen, zwei Jahre später zugelassen: normal.
        XCTAssertEqual(ListingMatch.year(2016, registrationYear: 2018), .match)
    }

    func testCameraAccessIsAskedNotHidden() {
        XCTAssertEqual(VinScannerView.CameraAccess.from(.notDetermined), .ask)
        XCTAssertEqual(VinScannerView.CameraAccess.from(.authorized), .allowed)
        XCTAssertEqual(VinScannerView.CameraAccess.from(.denied), .denied)
        XCTAssertEqual(VinScannerView.CameraAccess.from(.restricted), .denied)
    }

    // MARK: Texte (P8, D3, D6)

    private func table(_ language: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    /// Der Kern zeigt seine Texte in der im Profil gewählten Sprache; diese App ersetzt nur einzelne Wortlaute.
    func testCoreTextsFollowTheChosenLanguage() throws {
        defer {
            let current = LupeLanguage.current
            CoreText.apply(language: current.isEmpty ? nil : current, overrides: AppRecipe.coreTexts)
        }
        var cancel: Set<String> = []
        for language in LupeLanguage.codes where !language.isEmpty {
            CoreText.apply(language: language, overrides: [:])
            cancel.insert(CoreText.current("paywall.calm.cancel"))
            let own = try table(language)
            for key in AppRecipe.ownCoreKeys {
                XCTAssertNotEqual(CoreText.current(key), key, "\(language) \(key) gibt es im Kern")
                XCTAssertFalse((own["core." + key] ?? "").isEmpty, "\(language) \(key)")
            }
        }
        XCTAssertGreaterThan(cancel.count, 7, "je Sprache ein eigener Kern-Text")
    }

    func testAnswerLanguageIsTheShownOne() {
        XCTAssertEqual(LupeLanguage.shownCode("de"), "de")
        XCTAssertEqual(LupeLanguage.shownCode("pt-PT"), "pt")
        XCTAssertEqual(LupeLanguage.shownCode("Base"), "en")
        XCTAssertEqual(LupeLanguage.shownCode(nil), "en")
        XCTAssertEqual(LupeLanguage.shownCode(""), "en")
    }

    func testChecklistLinesAreShortAndKeepTheDetail() throws {
        for language in LupeLanguage.codes where !language.isEmpty {
            let texts = try table(language)
            for key in Checklist.allCases.flatMap(\.itemKeys) {
                let short = try XCTUnwrap(texts[key]), detail = try XCTUnwrap(texts[key + ".d"])
                XCTAssertLessThanOrEqual(short.split(separator: " ").count, 6, "\(language) \(key)")
                XCTAssertGreaterThan(detail.count, short.count - 1, "\(language) \(key)")
            }
        }
    }

    func testNoFixedPricesOrBuyAdviceInTexts() throws {
        for language in LupeLanguage.codes where !language.isEmpty {
            for (key, text) in try table(language) {
                XCTAssertNil(text.range(of: #"(6|24)[.,]99"#, options: .regularExpression), "\(language) \(key): Preise nennt nur Apple")
            }
        }
        XCTAssertNil(try table("de")["verdict.discount"]?.range(of: "Kaufbar"))
    }

    // MARK: Vorprüfung Teil B (N1–N8)

    /// Gibt einen leeren Speicher in einem eigenen Ordner; der Ordner verschwindet nach dem Test.
    @MainActor
    private func freshStore() -> GarageStore {
        let dir = tempDir()
        addTeardownBlock { _ = try? FileManager.default.removeItem(at: dir) }
        return GarageStore(directory: dir)
    }

    private func yearMonth(_ text: String) -> String? {
        guard let date = Car.parseRegistration(text) else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let c = cal.dateComponents([.year, .month], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)"
    }

    func testRegistrationReadsAllCommonFormats() {
        for (text, wanted) in ["05.03.2016": "2016-3", "01.12.2019": "2019-12", "15.03.2016": "2016-3", "2016-03": "2016-3",
                               "2016-03-15": "2016-3", "03/16": "2016-3", "03/2016": "2016-3", "3.2016": "2016-3", "2016": "2016-1",
                               "05032016": "2016-3", "032016": "2016-3", "0316": "2016-3", "03/15/2016": "2016-3",
                               "5. März 2016": "2016-1", "EZ 03/2016": "2016-3", "11/98": "1998-11"] {
            XCTAssertEqual(yearMonth(text), wanted, text)
        }
        for text in ["13/2016", "32.01.2016", "neu", "", "03/3016"] { XCTAssertNil(yearMonth(text), text) }
        XCTAssertTrue(Car(firstRegistration: "13/2016").isRegistrationUnreadable)
        XCTAssertFalse(Car(firstRegistration: "").isRegistrationUnreadable)
        XCTAssertFalse(Car(firstRegistration: "05.03.2016").isRegistrationUnreadable)
    }

    func testRegistrationYearDoesNotDependOnTheTimeZone() {
        let saved = NSTimeZone.default
        defer { NSTimeZone.default = saved }
        NSTimeZone.default = TimeZone(identifier: "America/Los_Angeles")!
        XCTAssertEqual(Car(firstRegistration: "2016").registrationYear, 2016)
    }

    func testRealCarsRaiseNoModelSuspicion() {
        func match(_ code: String, _ listing: String, wmi: String = "WVW") -> ListingMatch {
            ListingMatch.model(VIN("\(wmi)ZZZ\(code)ZGW123456").model, listing: listing)
        }
        for listing in ["Golf7", "e-Golf", "eGolf", "VW Golf", "Golf Variant 1.6 TDI", "Der Golf"] {
            XCTAssertEqual(match("AU", listing), .match, listing)
        }
        XCTAssertEqual(match("1K", "Jetta"), .match)
        XCTAssertEqual(match("1K", "Golf VI"), .match)
        XCTAssertEqual(match("3C", "Passat CC"), .match)
        XCTAssertEqual(match("3C", "CC 2.0 TDI"), .match)
        for listing in ["Audi A3", "S3", "RS 3", "A3Sportback"] { XCTAssertEqual(match("8V", listing, wmi: "WAU"), .match, listing) }
        XCTAssertEqual(match("5F", "Ateca", wmi: "VSS"), .match)
        XCTAssertEqual(match("5F", "Cupra Leon ST", wmi: "VSS"), .match)
        XCTAssertEqual(match("A1", "T-Roc", wmi: "WVG"), .match)
        // Eindeutiger Widerspruch bleibt einer.
        XCTAssertEqual(match("AU", "Polo"), .mismatch)
        XCTAssertEqual(match("5N", "Touran", wmi: "WVG"), .mismatch)
        XCTAssertEqual(match("8V", "A3x Q3", wmi: "WAU"), .match)
        // Keine Aussage: unbekannter Name, unbelegter Code, Hubraum statt Modell.
        XCTAssertEqual(match("AU", "Scirocco"), .unknown)
        XCTAssertEqual(match("1T", "1400 cc"), .unknown)
        XCTAssertEqual(match("5E", "Octavia", wmi: "TMB"), .unknown)
        XCTAssertEqual(match("AU", ""), .unknown)
        // Ein Code gilt nur bei seiner Marke.
        XCTAssertNil(VIN("WAUZZZ5FZGW123456").model)
    }

    func testBrandsUnderTheSameCodeRaiseNoSuspicion() {
        func match(_ wmi: String, _ listing: String) -> ListingMatch {
            ListingMatch.make(Manufacturer.lookup(wmi)?.brand, listing: listing)
        }
        XCTAssertEqual(match("VSS", "Cupra"), .match)
        XCTAssertEqual(match("VF7", "DS"), .match)
        XCTAssertEqual(match("VF7", "DS3"), .match)
        XCTAssertEqual(match("ZFA", "Abarth"), .match)
        XCTAssertEqual(match("W0L", "Vauxhall"), .match)
        XCTAssertEqual(match("WVW", "VW Golf"), .match)
        XCTAssertEqual(match("SAL", "Range Rover"), .match)
        // Tippfehler und Marken aus gemeinsamen Werken: keine Aussage. Fremde Marke: Widerspruch.
        XCTAssertEqual(match("WVW", "Volxwagen"), .unknown)
        XCTAssertEqual(match("VF1", "Dacia"), .unknown)
        XCTAssertEqual(match("WVW", "Opel"), .mismatch)
        XCTAssertEqual(match("WBA", "Audi"), .mismatch)
    }

    func testVolkswagenSuvCodeIsKnown() {
        let tiguan = VIN("WVGZZZ5NZGW123456")
        XCTAssertEqual(tiguan.manufacturer?.brand, "Volkswagen")
        XCTAssertEqual(tiguan.modelName, "Tiguan")
        XCTAssertEqual(tiguan.modelYear(referenceYear: 2026), 2016)
        XCTAssertEqual(VIN("WVGZZZ1TZGW123456").modelName, "Touran")
    }

    func testTwoPossibleYearsAreBothNamed() {
        // Golf III von 1995: Der Modellcode 1H steht nicht in der Tabelle, S = 1995 oder 2025.
        let golf3 = VIN("WVWZZZ1HZSW123456")
        XCTAssertEqual(golf3.modelYears(referenceYear: 2026), [1995, 2025])
        XCTAssertNil(golf3.modelYear(referenceYear: 2026), "kein einzelnes Jahr behaupten")
        let text = golf3.modelYearText(referenceYear: 2026) ?? ""
        XCTAssertTrue(text.contains("1995") && text.contains("2025"))
        XCTAssertEqual(golf3.modelYears(referenceYear: 2026, registrationYear: 1995), [1995])
        XCTAssertEqual(ListingMatch.year(golf3.modelYear(referenceYear: 2026, registrationYear: 1995), registrationYear: 1995), .match)
        // Erkanntes neueres Modell: nur ein Jahr ist möglich.
        XCTAssertEqual(VIN("WVWZZZAUZGW123456").modelYears(referenceYear: 2026), [2016])
    }

    func testRenaultGivesNoYearAndNoSuspicion() {
        let clio = VIN("VF1RFB00661234567")
        XCTAssertTrue(clio.isWellFormed)
        XCTAssertEqual(clio.manufacturer?.brand, "Renault")
        XCTAssertEqual(clio.modelYears(referenceYear: 2026), [], "Stelle 10 ist bei Renault nicht als Modelljahr belegt")
        XCTAssertNil(clio.model)
        XCTAssertEqual(ListingMatch.make(clio.manufacturer?.brand, listing: "Renault"), .match)
        XCTAssertEqual(ListingMatch.model(clio.model, listing: "Clio"), .unknown)
        XCTAssertEqual(ListingMatch.year(clio.modelYear(referenceYear: 2026, registrationYear: 2021), registrationYear: 2021), .unknown)
        XCTAssertEqual(VIN("KNAZZZ1HZSW123456").modelYears(referenceYear: 2026), [], "auch Kia: nicht belegt")
    }

    @MainActor
    func testCompleteWalkReopensAndNeverStartsAnother() throws {
        let store = freshStore()
        let car = store.save(Car(name: "A"))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        for station in StationID.allCases {
            store.apply(StationAnalysis(), station: station, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        }
        store.finish(id, now: fixedNow)
        XCTAssertEqual(store.resumeInspection(id)?.id, id)
        XCTAssertEqual(store.inspections.count, 1, "kein stiller neuer Rundgang")
        XCTAssertNotNil(store.inspection(id)?.finished, "fertig bleibt fertig")
        XCTAssertNil(store.resumeInspection(UUID()))
    }

    @MainActor
    func testResumeOpensTheChosenReportNotTheNewest() throws {
        let store = freshStore()
        let car = Car(name: "A")
        var older = Inspection(carID: car.id, started: fixedNow, finished: fixedNow)
        for station in StationID.allCases.prefix(5) { older.update(station) { $0.done = true } }
        var newer = Inspection(carID: car.id, started: fixedNow.addingTimeInterval(3600))
        for station in StationID.allCases.prefix(2) { newer.update(station) { $0.done = true } }
        store.importDemo(cars: [car], inspections: [older, newer])
        XCTAssertEqual(store.resumeInspection(older.id)?.id, older.id)
        XCTAssertNil(store.inspection(older.id)?.finished)
        XCTAssertEqual(store.inspections.count, 2)
        XCTAssertEqual(store.startInspection(for: car.id, now: fixedNow).id, newer.id, "über das Auto käme der falsche Rundgang")
    }

    @MainActor
    func testWarningLightCanBeClearedAndEveryPlaceAgrees() throws {
        let store = freshStore()
        let car = store.save(Car(name: "A"))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        for station in StationID.allCases {
            let seen = station == .tires ? StationAnalysis(treadVisible: true, treadFrontMm: 5, treadRearMm: 5) : StationAnalysis()
            store.apply(seen, station: station, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        }
        store.apply(StationAnalysis(warningLights: ["Airbag"]), station: .interior, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        var seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(Rules.verdict(seen), .clarifyFirst)
        XCTAssertEqual(seen.state(.interior), .check, "die Karte sagt nicht „ohne Fund“")
        XCTAssertEqual(StationText.lastResult(seen, .interior), T("issue.lights", "Airbag"))
        XCTAssertEqual(StationText.verdict(seen, .interior), T("result.verdict.check"))
        XCTAssertEqual(seen.remarkCount, 1)
        store.setWarningLightsCleared(true, in: id)
        seen = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(Rules.verdict(seen), .unremarkable)
        XCTAssertEqual(seen.state(.interior), .clear)
        XCTAssertEqual(StationText.lastResult(seen, .interior), T("result.verdict.clear"))
        store.setWarningLightsCleared(false, in: id)
        XCTAssertEqual(store.inspection(id).map { Rules.verdict($0) }, .clarifyFirst)
    }

    func testIllegalTreadShowsAtStationMapAndReport() {
        var inspection = complete()
        inspection.update(.tires) { $0.treadFrontMm = 1.2 }
        XCTAssertEqual(inspection.state(.tires), .flag)
        XCTAssertEqual(StationText.lastResult(inspection, .tires), T("issue.tread"))
        XCTAssertEqual(StationText.verdict(inspection, .tires), T("result.verdict.flag"))
        XCTAssertEqual(StationText.title(inspection, .tires, nil), T("issue.tread"))
        // Nennt die KI es selbst als Fund, steht es nur einmal da.
        inspection.findings = [Finding(station: .tires, title: "Profil", kind: "tire", severity: .critical, confidenceRaw: "high", reason: "",
                                       question: "", discountLow: 0, discountHigh: 0)]
        XCTAssertEqual(inspection.remarkCount, 1)
    }

    func testInteriorPhotoWithEngineOffIsNotAllClear() {
        var inspection = complete()
        inspection.update(.interior) {
            $0.odometerKm = 90_000
            $0.retakeTip = "Motor laufen lassen."
        }
        XCTAssertEqual(inspection.state(.interior), .unchecked)
        XCTAssertEqual(StationText.lastResult(inspection, .interior), T("gap.lights") + " Motor laufen lassen.")
    }

    @MainActor
    func testTipBesideAResultCountsOnlyInTheInterior() {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow).id
        store.apply(StationAnalysis(odometerVisible: true, odometerKm: 90_000, retakeTip: "Näher heran."), station: .interior, images: [],
                    to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        store.apply(StationAnalysis(treadVisible: true, treadFrontMm: 6, treadRearMm: 6, retakeTip: "Näher heran."), station: .tires, images: [],
                    to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        XCTAssertEqual(store.inspection(id)?.state(.interior), .unchecked)
        XCTAssertEqual(store.inspection(id)?.state(.tires), .clear)
    }

    @MainActor
    func testOdometerConflictShowsAtTheStationToo() throws {
        let store = freshStore()
        var car = store.save(Car(name: "A", mileageKm: 118_400))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        store.apply(StationAnalysis(odometerVisible: true, odometerKm: 152_000), station: .interior, images: [], to: id, isDemo: false,
                    countsAnalysis: false, now: fixedNow)
        XCTAssertEqual(store.inspection(id)?.state(.interior), .check)
        XCTAssertEqual(store.inspection(id)?.issues, [.odometer(read: 152_000, listed: 118_400)])
        car.mileageKm = 152_000
        store.save(car)
        XCTAssertEqual(store.inspection(id)?.state(.interior), .clear, "Inserat berichtigt: Hinweis weg")
    }

    func testDangerousCarIsNeverHighlighted() {
        var danger = complete()
        danger.findings = [finding(.engine, .critical, "high", 1000, 2000)]
        var scratches = complete()
        scratches.findings = [StationID.front, .rear, .sideL, .sideR].map { finding($0, .minor, "high", 50, 100) }
        var lights = complete()
        lights.update(.interior) { $0.warningLights = ["ABS"] }
        var odometer = complete()
        odometer.listedKm = 90_000
        odometer.update(.interior) { $0.odometerKm = 150_000 }
        for bad in [danger, lights, odometer] { XCTAssertEqual(lightest(bad, scratches), scratches.id) }
        XCTAssertNil(lightest(danger, lights), "kein Auto kommt in Frage")
        var bald = complete()
        bald.update(.tires) { $0.treadRearMm = 1.1 }
        XCTAssertEqual(lightest(bald, scratches), scratches.id, "gefährlich niedriges Profil wiegt schwerer als Kratzer")
    }

    func testNormalMileageIsNotSuspicious() throws {
        // Zehn Jahre alter Benziner mit 85.000 km: ganz normal (KBA-Mittel der Benziner 8.400–9.600 km im Jahr).
        let usual = try XCTUnwrap(Rules.usualMileage(firstRegistration: Car.parseRegistration("12/2016"), now: fixedNow))
        XCTAssertEqual(Rules.mileageCheck(85_000, usual: usual), .usual)
        XCTAssertEqual(Rules.mileageCheck(165_000, usual: usual), .usual, "Diesel im Mittel")
        XCTAssertEqual(Rules.mileageCheck(20_000, usual: usual), .low)
        XCTAssertNil(try table("de")["report.km.low"]?.range(of: "auffällig"))
    }

    @MainActor
    func testUnclearPhotoKeepsTheEarlierResult() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow).id
        let serious = StationAnalysis(findings: [
            .init(location: "Öl im Kühlwasser", kind: "leak", severity: "critical", confidence: "high", reason: "", sellerQuestion: "",
                  discountLow: 0, discountHigh: 0),
        ])
        XCTAssertTrue(store.apply(serious, station: .engine, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow))
        let photos = try XCTUnwrap(store.inspection(id)?.record(.engine).photos)
        let dark = StationAnalysis(retakeTip: "Zu dunkel.")
        XCTAssertFalse(store.apply(dark, station: .engine, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow))
        let after = try XCTUnwrap(store.inspection(id))
        XCTAssertEqual(Rules.verdict(after), .workshopFirst)
        XCTAssertEqual(after.record(.engine).photos, photos)
        XCTAssertNotNil(store.image(photos[0], inspectionID: id), "das alte Foto liegt noch da")
        XCTAssertEqual(store.reports.count, 1)
        XCTAssertEqual(after.record(.engine).analyses, 1)
    }

    @MainActor
    func testUnclearPhotosDoNotUseUpTheFreeTries() throws {
        let store = freshStore()
        let id = store.startInspection(for: store.save(Car(name: "A")).id, now: fixedNow).id
        for _ in 0..<3 {
            store.apply(StationAnalysis(retakeTip: "Zu dunkel."), station: .engine, images: [image()], to: id, isDemo: false,
                        countsAnalysis: true, now: fixedNow)
        }
        XCTAssertTrue(store.isFree(id, station: .engine))
        XCTAssertFalse(store.freeInspectionUsed)
        XCTAssertEqual(store.analysesToday(now: fixedNow), 3, "für die Tagesgrenze zählen sie, denn sie kosten")
        store.apply(realAnalysis(), station: .engine, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        XCTAssertTrue(store.freeInspectionUsed)
        XCTAssertTrue(store.isFree(id, station: .engine), "ein Versuch ist noch übrig")
    }

    @MainActor
    func testOnlyDiscardedCarStaysReachable() {
        let store = freshStore()
        let car = store.save(Car(name: "A"))
        XCTAssertFalse(store.showsCarChooser)
        let id = store.startInspection(for: car.id, now: fixedNow).id
        store.apply(realAnalysis(), station: .front, images: [], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        XCTAssertEqual(store.runningInspection?.id, id)
        store.setDiscarded(car.id, true)
        XCTAssertNil(store.currentCar)
        XCTAssertTrue(store.showsCarChooser)
        XCTAssertNil(store.runningInspection, "kein „Rundgang fortsetzen“ für ein verworfenes Auto")
        store.setDiscarded(car.id, false)
        XCTAssertEqual(store.runningInspection?.id, id)
    }

    @MainActor
    func testCorrectingTheVinKeepsTheCar() {
        let store = freshStore()
        let car = store.save(Car(name: "Golf", vin: "WVWZZZAUZGW123465", listingMake: "VW", listingModel: "Golf"))
        let fixed = VIN("WVWZZZAUZGW123456")
        XCTAssertTrue(fixed.isLikelyCorrection(of: VIN(car.vin)))
        XCTAssertFalse(VIN("WBA8E9105GK123456").isLikelyCorrection(of: VIN(car.vin)))
        XCTAssertTrue(fixed.isLikelyCorrection(of: VIN("WVWZZZAUZGW12345")), "unvollständig eingetippt")
        let saved = store.saveVin(fixed, for: car)
        XCTAssertEqual(store.cars.count, 1)
        XCTAssertEqual(saved.id, car.id)
        XCTAssertEqual(store.cars.first?.vin, fixed.text)
        XCTAssertEqual(store.cars.first?.listingMake, "VW")
        XCTAssertEqual(store.saveVin(VIN("WVWZZZ1KZGW123456"), for: nil).name, "Volkswagen", "1K kann Golf oder Jetta sein")
        XCTAssertEqual(store.cars.count, 2)
    }

    func testSampleIsNamedEverywhere() {
        var inspection = complete([.front, .fenderFR])
        inspection.findings = [finding(.fenderFR, .major, "high", 200, 400)]
        let found = inspection.findings.first
        XCTAssertFalse(StationText.detail(inspection, .fenderFR, found).contains(T("demo.tag")))
        XCTAssertFalse(StationText.report(inspection, discarded: false).contains(T("demo.tag")))
        inspection.update(.fenderFR) { $0.isDemo = true }
        XCTAssertTrue(StationText.detail(inspection, .fenderFR, found).contains(T("demo.tag")))
        XCTAssertFalse(StationText.detail(inspection, .front, nil).contains(T("demo.tag")), "nur die Beispiel-Station")
        XCTAssertTrue(StationText.lastResult(inspection, .fenderFR)?.contains(T("demo.tag")) ?? false)
        XCTAssertTrue(StationText.report(inspection, discarded: false).contains(T("demo.tag")))
    }

    func testSkippingTheLastStationLeadsOn() {
        var inspection = complete(StationID.allCases.filter { $0 != .trunk && $0 != .rear })
        inspection.update(.rear) { $0.skipped = true }
        XCTAssertEqual(inspection.stepAfterSkipping(.rear), .station(.trunk))
        inspection.update(.trunk) { $0.skipped = true }
        XCTAssertEqual(inspection.stepAfterSkipping(.trunk), .report)
        var nothing = Inspection(carID: UUID(), started: fixedNow)
        for station in StationID.allCases { nothing.update(station) { $0.skipped = true } }
        XCTAssertEqual(nothing.stepAfterSkipping(.trunk), .close)
    }

    func testDeleteTextNamesTheDeviceID() throws {
        let words = ["de": "Gerätekennung", "en": "device ID", "fr": "identifiant", "es": "identificador", "it": "identificativo",
                     "pt": "identificador", "nl": "apparaatcode", "pl": "identyfikator"]
        for (language, word) in words {
            XCTAssertTrue(try table(language)["core.settings.delete.message"]?.contains(word) ?? false, language)
        }
    }

    /// Sicherheit am Auto: Die App hebt keine KI-Antwort auf, und der Löschtext behauptet das auch nicht.
    func testAnswersAreNeverReused() throws {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
        let words = ["de": "zwischengespeichert", "en": "cached", "fr": "en cache", "es": "en caché", "it": "in cache", "pt": "em cache",
                     "nl": "bewaarde analyses", "pl": "podręcznej"]
        for (language, word) in words {
            XCTAssertFalse(try table(language)["core.settings.delete.message"]?.contains(word) ?? true, language)
        }
    }

    /// „Kaufbar“ in jeder Sprache: Das Urteil mit Funden darf nicht zum Kauf raten.
    func testVerdictNeverSaysBuy() throws {
        let words = ["de": "kauf", "en": "buy", "fr": "achet", "es": "compr", "it": "compra", "pt": "compr", "nl": "koop", "pl": "kup"]
        for (language, word) in words {
            for key in ["verdict.discount", "verdict.ok", "verdict.clarify", "verdict.workshop", "verdict.stop", "verdict.tooEarly"] {
                let text = try XCTUnwrap(table(language)[key])
                XCTAssertFalse(text.lowercased().contains(word), "\(language) \(key)")
            }
        }
    }

    // MARK: Draufsicht (D1)

    func testStationsSitOnTheCarWithoutOverlapping() {
        let points = StationID.allCases.map(\.mapPoint)
        for point in points {
            XCTAssertTrue((0...100).contains(point.x))
            XCTAssertTrue((0...220).contains(point.y))
        }
        // Bei 300 pt Höhe: Abstand mindestens ein großer Punkt (30 pt) plus Rand.
        let places = points.map { CarPlace.point($0, center: CGPoint(x: 100, y: 150), height: 300) }
        for i in points.indices {
            for j in points.indices where j > i {
                let d = hypot(places[i].x - places[j].x, places[i].y - places[j].y)
                XCTAssertGreaterThan(d, 34, "\(StationID.allCases[i]) und \(StationID.allCases[j])")
            }
        }
    }

    // MARK: Datenverlust, Formular, Bezahlseite, Lesbarkeit (24.12.2026)

    /// Ist die Datei da, aber gerade nicht lesbar (iPhone gesperrt), darf nichts darüber geschrieben werden.
    @MainActor
    func testLockedFileIsNeverOverwritten() throws {
        let dir = tempDir()
        let file = dir.appendingPathComponent("garage.json")
        let first = GarageStore(directory: dir)
        first.save(Car(name: "Alt"))
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: file.path)
        defer { try? FileManager.default.removeItem(at: dir) }
        try XCTSkipIf((try? Data(contentsOf: file)) != nil, "Rechte greifen hier nicht")

        let second = GarageStore(directory: dir)
        XCTAssertTrue(second.isLocked)
        second.save(Car(name: "Neu"))
        XCTAssertTrue(second.isLocked)
        XCTAssertNotNil(second.lastError)

        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
        second.reloadIfLocked()
        XCTAssertFalse(second.isLocked)
        XCTAssertNil(second.lastError)
        XCTAssertEqual(Set(second.cars.map(\.name)), ["Alt", "Neu"])
        XCTAssertEqual(Set(GarageStore(directory: dir).cars.map(\.name)), ["Alt", "Neu"], "auch gespeichert")
    }

    /// Lässt sich der neue Stand nicht sichern, bleiben die alten Fotos: Die Datei verweist noch auf sie.
    @MainActor
    func testOldPhotosStayUntilTheNewStateIsSaved() throws {
        let dir = tempDir()
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = GarageStore(directory: dir)
        let car = store.save(Car(name: "Golf"))
        let id = store.startInspection(for: car.id).id
        store.apply(realAnalysis(), station: .front, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        let old = store.photoURL(try XCTUnwrap(store.inspection(id)?.record(.front).photos.first), inspectionID: id)
        XCTAssertTrue(FileManager.default.fileExists(atPath: old.path))
        // Ein voller Ordner an der Stelle der Datei: Schreiben scheitert.
        let file = dir.appendingPathComponent("garage.json")
        try FileManager.default.removeItem(at: file)
        try FileManager.default.createDirectory(at: file.appendingPathComponent("x"), withIntermediateDirectories: true)
        store.apply(realAnalysis(), station: .front, images: [image()], to: id, isDemo: false, countsAnalysis: true, now: fixedNow)
        XCTAssertNotNil(store.lastError)
        XCTAssertTrue(FileManager.default.fileExists(atPath: old.path))
    }

    func testMergeKeepsBothSidesOnce() {
        let old = Car(name: "Alt"), new = Car(name: "Neu")
        let free = UUID()
        let stored = GarageData(cars: [old], currentCarID: old.id, freeInspectionID: free, checked: ["a"], dailyAnalyses: ["2026-12-24": 2])
        let unsaved = GarageData(cars: [old, new], currentCarID: new.id, checked: ["b"], dailyAnalyses: ["2026-12-24": 1])
        let all = GarageStore.merged(stored: stored, unsaved: unsaved)
        XCTAssertEqual(all.cars.map(\.name), ["Alt", "Neu"])
        XCTAssertEqual(all.currentCarID, new.id)
        XCTAssertEqual(all.freeInspectionID, free, "die Gratis-Besichtigung bleibt vergeben")
        XCTAssertEqual(all.checked, ["a", "b"])
        XCTAssertEqual(all.dailyAnalyses["2026-12-24"], 3)
    }

    func testUntouchedFieldsKeepTheExactValue() {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: Units.key)
        defer { defaults.set(before, forKey: Units.key) }
        defaults.set(Units.miles.rawValue, forKey: Units.key)
        let car = Car(name: " Golf ", mileageKm: 118_400, askingPrice: 12_900.5)
        let opened = CarDraft(car: car, price: "12.901", km: Fmt.int(Units.fromKm(118_400)))
        let untouched = opened.finished(since: opened)
        XCTAssertEqual(untouched.mileageKm, 118_400)
        XCTAssertEqual(untouched.askingPrice, 12_900.5)
        XCTAssertEqual(untouched.name, "Golf")
        var edited = opened
        edited.km = "1000"
        edited.price = ""
        XCTAssertEqual(edited.finished(since: opened).mileageKm ?? 0, 1_609.344, accuracy: 0.001)
        XCTAssertNil(edited.finished(since: opened).askingPrice)
    }

    /// Die Tagesgrenze steht vor dem Kauf auf der Bezahlseite, und nichts verspricht „unbegrenzt“.
    func testPaywallNamesTheDailyLimit() throws {
        let walks = try XCTUnwrap(AppRecipe.paywall.benefits.first)
        XCTAssertTrue(walks.text.contains(String(Rules.dailyAnalysisCap)))
        XCTAssertTrue(walks.text.contains(String(Rules.carsPerDay)))
        XCTAssertEqual(Rules.carsPerDay, 5)
        XCTAssertNotEqual(walks.premiumValue, "∞")
        for language in LupeLanguage.codes where !language.isEmpty {
            XCTAssertTrue(try table(language)["paywall.b.walks"]?.contains("%ld") ?? false, language)
        }
    }

    /// Weiße Schrift auf Knopf und Fund-Punkt mindestens 4,5:1.
    func testButtonAndPinTextIsReadable() {
        func luminance(_ hex: UInt32) -> Double {
            let parts = [16, 8, 0].map { shift -> Double in
                let v = Double((hex >> UInt32(shift)) & 0xFF) / 255
                return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
        }
        func contrast(_ a: UInt32, _ b: UInt32) -> Double {
            let la = luminance(a), lb = luminance(b)
            return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
        }
        for (text, ground) in [(Lupe.onAcHex, Lupe.btnHex), (Lupe.onAcHex, Lupe.warnHex), (Lupe.muteHex, Lupe.softHex), (Lupe.muteHex, Lupe.bgHex),
                               (Lupe.acHex, Lupe.bgHex), (Lupe.warnHex, Lupe.bgHex), (Lupe.fgHex, Lupe.tagHex)] {
            XCTAssertGreaterThanOrEqual(contrast(text.light, ground.light), 4.5, String(text.light, radix: 16))
            XCTAssertGreaterThanOrEqual(contrast(text.dark, ground.dark), 4.5, String(text.dark, radix: 16))
        }
    }

    // MARK: Beträge aus einer Rechnung

    /// Garage, Bericht, Vergleich, Bezahlseite und PDF nehmen alle `CarSums`. Hier stehen die Zahlen des Beispiels fest.
    func testExampleSumsAreFixed() {
        let sums = DemoData.examples(now: fixedNow).map { CarSums($0.inspection(started: fixedNow), $0.car) }
        XCTAssertEqual(sums.map(\.low), [500, 100, 300])
        XCTAssertEqual(sums.map(\.high), [900, 250, 650])
        XCTAssertEqual(sums.map(\.afterLow), [12_000, 11_550, 10_750])
        XCTAssertEqual(sums.map(\.afterHigh), [12_400, 11_700, 11_100])
    }

    func testSumsTextsAgreeEverywhere() throws {
        let example = try XCTUnwrap(DemoData.examples(now: fixedNow).first)
        let inspection = example.inspection(started: fixedNow)
        let sums = CarSums(inspection, example.car)
        XCTAssertEqual(sums.rangeText, Fmt.euroRange(500, 900))
        XCTAssertEqual(sums.askingText, Fmt.euro(12_900))
        XCTAssertEqual(sums.afterText, Fmt.euroRange(12_000, 12_400))
        XCTAssertEqual(sums.afterLines, [Fmt.int(12_000) + " –", Fmt.euro(12_400)], "schmale Spalte: dieselben beiden Enden")
        var facts: [String] = []
        for block in ReportExport.blocks(inspection: inspection, car: example.car) {
            if case .keyValues(let rows) = block { facts += rows.map { $0.1 } }
        }
        XCTAssertTrue(facts.contains(sums.rangeText))
        XCTAssertTrue(facts.contains(sums.askingText ?? "?"))
        XCTAssertTrue(facts.contains(sums.afterText ?? "?"), "PDF nennt dieselbe Spanne wie Bericht und Vergleich")
    }

    func testSumsWithoutPriceOrFindings() {
        let none = CarSums(findings: [], asking: 9_000)
        XCTAssertFalse(none.hasRange)
        XCTAssertEqual(none.afterLines, [Fmt.euro(9_000)], "ohne Spanne nur der Preis")
        let unknown = CarSums(findings: [finding(200, 300)], asking: nil)
        XCTAssertNil(unknown.askingText)
        XCTAssertNil(unknown.afterText)
        XCTAssertEqual(unknown.afterLines, ["–"])
        var dismissed = finding(200, 300)
        dismissed.dismissed = true
        XCTAssertFalse(CarSums(findings: [dismissed], asking: 9_000).hasRange, "„stimmt nicht“ zählt nirgends")
    }

    // MARK: Reifenprofil nie als Zahl

    func testTreadIsOnlyAnImpression() {
        var inspection = Inspection(carID: UUID(), started: fixedNow)
        XCTAssertNil(inspection.tread)
        for (mm, wanted) in [(1.2, TreadImpression.veryLow), (1.6, .low), (2.9, .low), (3.0, .fine), (7.0, .fine)] {
            inspection.update(.tires) { $0.treadFrontMm = mm }
            XCTAssertEqual(inspection.tread, wanted, "\(mm)")
        }
        inspection.update(.tires) { $0.treadRearMm = 1.0 }
        XCTAssertEqual(inspection.tread, .veryLow, "der schlechtere Reifen zählt")
    }

    func testMillimetresNeverReachTheTexts() {
        let item = StationAnalysis.Item(location: "Profil 2,4 mm", kind: "tire", severity: "major", confidence: "high",
                                        reason: "Das Profil hat nur 2.4 mm. Die Außenkante ist glatt.", sellerQuestion: "Warum nur noch 2 Millimeter?",
                                        discountLow: 200, discountHigh: 300)
        let found = StationAnalysis(findings: [item]).findings(for: .tires)[0]
        XCTAssertEqual(found.title, T("tread.title"))
        XCTAssertEqual(found.reason, "Die Außenkante ist glatt.")
        XCTAssertEqual(found.question, "")
        XCTAssertEqual(TreadWording.withoutMillimetres("Nur 3 mm.", fallback: "x"), "x")
        XCTAssertFalse(TreadWording.namesMillimetres("Reifen 205/55 R16, Profil niedrig"))
    }

    func testTreadTextsInEveryLanguage() throws {
        for language in LupeLanguage.codes where !language.isEmpty {
            let texts = try table(language)
            for key in ["tread.veryLow", "tread.low", "tread.fine", "tread.check", "issue.tread"] {
                let text = try XCTUnwrap(texts[key], "\(language) \(key)")
                XCTAssertFalse(TreadWording.namesMillimetres(text), "\(language) \(key)")
            }
        }
    }

    // MARK: Lackfarbe

    func testPaintIsReadAndUnknownStaysNeutral() throws {
        XCTAssertEqual(CarPaint.detected(" Blue "), .blue)
        XCTAssertNil(CarPaint.detected("unknown"))
        XCTAssertNil(CarPaint.detected(""))
        for paint in CarPaint.allCases { XCTAssertNotEqual(paint.title, "paint.\(paint.rawValue)") }
        let analysis = try JSONDecoder().decode(StationAnalysis.self, from: Data(#"{"paint_color": "red"}"#.utf8))
        XCTAssertEqual(analysis.paintColor, "red")
    }

    @MainActor
    func testPaintComesFromThePhotoButYourChoiceStays() {
        let store = freshStore()
        let car = store.save(Car(name: "A"))
        let id = store.startInspection(for: car.id, now: fixedNow).id
        store.apply(StationAnalysis(paintColor: "red"), station: .engine, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        XCTAssertNil(store.car(car.id)?.paint, "im Motorraum ist der Lack nicht sicher zu sehen")
        store.apply(StationAnalysis(paintColor: "red"), station: .front, images: [], to: id, isDemo: true, countsAnalysis: false, now: fixedNow)
        XCTAssertNil(store.car(car.id)?.paint, "ein Beispiel färbt kein echtes Auto")
        store.apply(StationAnalysis(paintColor: "red"), station: .front, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        XCTAssertEqual(store.car(car.id)?.paint, .red)
        var mine = store.car(car.id) ?? car
        mine.paint = .green
        store.save(mine)
        store.apply(StationAnalysis(paintColor: "blue"), station: .rear, images: [], to: id, isDemo: false, countsAnalysis: false, now: fixedNow)
        XCTAssertEqual(store.car(car.id)?.paint, .green)
    }

    func testOldCarWithoutPaintStaysReadable() throws {
        let raw = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Car(name: "Alt"))) as? [String: Any]
        let old = try XCTUnwrap(raw)
        XCTAssertNil(old["paint"])
        let car = try JSONDecoder().decode(Car.self, from: JSONSerialization.data(withJSONObject: old))
        XCTAssertEqual(car.name, "Alt")
        XCTAssertNil(car.paint)
    }

    // MARK: Fotos am Auto

    func testLensesNeverOverlapOrLeaveTheArea() {
        let area = CGSize(width: 393, height: 330)
        for stations in [[StationID.fenderFR, .sideR, .rearR, .front], [.fenderFL, .tires, .sideL, .rearL], [.engine, .interior, .trunk, .rear],
                         [.rearR, .rear, .trunk, .rearR], StationID.allCases] {
            let items = stations.map { (id: UUID(), map: $0.mapPoint) }
            let slots = LensLayout.slots(items, area: area, lens: 84, below: 48, edge: 26)
            XCTAssertLessThanOrEqual(slots.count, 4)
            XCTAssertEqual(slots.count, min(4, items.count))
            for side in [slots.filter { $0.center.x < area.width / 2 }, slots.filter { $0.center.x > area.width / 2 }] {
                XCTAssertLessThanOrEqual(side.count, LensLayout.perSide)
                for slot in side {
                    XCTAssertGreaterThanOrEqual(slot.center.y - 42, 0)
                    XCTAssertLessThanOrEqual(slot.center.y + 42 + 48, area.height + 0.01, "Preis und Name bleiben im Bild")
                    XCTAssertGreaterThanOrEqual(min(slot.center.x, area.width - slot.center.x) - 42, 0)
                }
                if side.count == 2 { XCTAssertGreaterThanOrEqual(abs(side[0].center.y - side[1].center.y), 84) }
            }
        }
    }

    func testMostImportantFindingsComeFirst() {
        var inspection = complete()
        inspection.findings = [finding(.rear, .minor, "high", 50, 100), finding(.fenderFR, .major, "high", 200, 400),
                               finding(.fenderFR, .minor, "high", 50, 150), finding(.front, .note, "high", 0, 0)]
        let items = LensItem.items(inspection) { _ in nil }
        XCTAssertEqual(items.map(\.id), inspection.counted.map(\.id))
        XCTAssertEqual(items.count, 3, "Hinweise ohne Betrag stehen nicht am Auto")
        XCTAssertNotEqual(items[0].map, items[1].map, "zwei Funde an einer Station liegen nicht aufeinander")
        XCTAssertEqual(items[0].price, Fmt.euroRange(200, 400))
    }

    // MARK: Punkt am Bauteil

    private func placed(_ station: StationID, part: String?, side: String? = nil, kind: String = "dent", x: Double? = nil) -> Finding {
        var result = finding(station, .major, "high", 100, 200)
        result.kind = kind
        result.part = part
        result.side = side
        result.photoIndex = x == nil ? nil : 0
        result.spotX = x
        result.spotY = x == nil ? nil : 0.5
        return result
    }

    private func place(_ finding: Finding, _ form: CarForm = .compact) -> CGPoint {
        FindingPlaces.map([finding], form: form)[finding.id] ?? .zero
    }

    func testPointSitsOnThePartNotOnTheStation() {
        let bumper = place(placed(.fenderFR, part: "front_bumper"))
        XCTAssertLessThan(bumper.y, 14, "vom Kotflügel aus: vordere Ecke, nicht hinter dem Scheinwerfer auf dem Kotflügel")
        XCTAssertGreaterThan(bumper.x, 82, "Ecke, nicht Mitte der Front")
        XCTAssertLessThan(place(placed(.front, part: "front_bumper", side: "right")).y, 14, "von vorn: Stoßfänger ganz vorn")
        XCTAssertGreaterThan(bumper.x, 70, "die Station kennt die Seite")
        XCTAssertLessThan(place(placed(.fenderFL, part: "front_bumper", side: "right")).x, 30, "die Seite der Station geht vor")
        let screen = place(placed(.front, part: "windscreen", side: "left", kind: "glass"))
        XCTAssertLessThan(screen.x, 50)
        for form in CarForm.allCases {
            let scaled = CGAffineTransform(translationX: -50, y: 0).concatenating(CGAffineTransform(scaleX: 1200 / 231.6, y: 1200 / 220))
                .concatenating(CGAffineTransform(translationX: 308, y: 0))
            for side in ["left", "right", nil] {
                let onScreen = place(placed(.front, part: "windscreen", side: side), form).applying(scaled)
                XCTAssertTrue(form.drawing.glass.contains(onScreen), "\(form) Frontscheibe")
                let onRear = place(placed(.rear, part: "rear_window", side: side), form).applying(scaled)
                XCTAssertTrue(form.drawing.glass.contains(onRear), "\(form) Heckscheibe")
            }
            // Die Ecke liegt frei vor dem Scheinwerfer.
            let corner = place(placed(.fenderFR, part: "front_bumper"), form).applying(scaled)
            XCTAssertTrue(form.drawing.body.contains(corner), "\(form) Ecke")
            XCTAssertFalse(form.drawing.headlights.contains(corner), "\(form) Ecke")
            XCTAssertFalse(form.drawing.wheels.contains(corner), "\(form) Ecke")
            for part in CarPart.allCases where part != .mirror {
                for side in ["left", "right"] {
                    let point = place(placed(.tires, part: part.rawValue, side: side), form).applying(scaled)
                    XCTAssertTrue(form.drawing.body.contains(point), "\(form) \(part) \(side)")
                }
            }
        }
    }

    /// Regel je Bauteil: Der Punkt liegt in jeder Form auf genau dem Teil, das der Fund nennt.
    func testEveryPartHasItsOwnPlaceOnTheDrawing() {
        for form in CarForm.allCases {
            let car = form.drawing
            let scaled = CGAffineTransform(translationX: -50, y: 0).concatenating(CGAffineTransform(scaleX: 1200 / 231.6, y: 1200 / 220))
                .concatenating(CGAffineTransform(translationX: 308, y: 0))
            func at(_ part: CarPart, _ station: StationID = .tires) -> CGPoint {
                place(placed(station, part: part.rawValue, side: "right"), form).applying(scaled)
            }
            let lamp = at(.headlight)
            XCTAssertTrue(car.headlights.contains(lamp), "\(form) Scheinwerfer")
            XCTAssertTrue(car.taillights.contains(at(.taillight)), "\(form) Rückleuchte")
            XCTAssertTrue(car.wheels.contains(at(.frontWheel)), "\(form) Vorderrad")
            XCTAssertTrue(car.wheels.contains(at(.rearWheel)), "\(form) Hinterrad")
            XCTAssertTrue(car.mirrors.contains(at(.mirror)), "\(form) Spiegel")
            XCTAssertTrue(car.glass.contains(at(.sideWindow)), "\(form) Seitenscheibe")
            XCTAssertTrue(car.roof.contains(at(.roof)), "\(form) Dach")
            for station in [StationID.fenderFR, .front] {
                XCTAssertLessThan(at(.frontBumper, station).y, lamp.y, "\(form) Stoßfänger vor dem Scheinwerfer")
            }
            let sides: [CarPart] = [.headlight, .frontWheel, .fender, .frontDoor, .rearDoor, .rearWheel, .rearQuarter]
            let rows: [CGFloat] = sides.map { at($0).y }
            XCTAssertEqual(rows, rows.sorted(), "\(form) von vorn nach hinten")
            XCTAssertGreaterThan(at(.rearBumper).y, at(.tailgate).y, "\(form) Heck")
        }
    }

    /// Kein Beispiel nennt Marke oder Modell; die Bauform kommt in jeder Sprache aus dem Namen.
    func testExamplesNameNoModelTheirPhotosDoNotShow() {
        let before = LupeLanguage.current
        defer { UserDefaults.standard.set(before, forKey: LupeLanguage.key) }
        for code in LupeLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: LupeLanguage.key)
            let cars = DemoData.examples(now: fixedNow).map(\.car)
            XCTAssertEqual(cars.map(\.form), [.compact, .compact, .wagon], code)
            XCTAssertTrue(cars.allSatisfy { $0.vin.isEmpty && $0.listingMake.isEmpty && $0.listingModel.isEmpty }, code)
            XCTAssertFalse(cars.contains { $0.name.hasPrefix("demo.") }, code)
        }
    }

    /// Ältere Berichte und Antworten ohne Bauteil: Art und Station, sonst die Station selbst.
    func testPointWithoutPartFallsBackToTheStation() {
        XCTAssertEqual(place(placed(.fenderFR, part: nil)), StationID.fenderFR.mapPoint)
        XCTAssertEqual(place(placed(.engine, part: "other")), StationID.engine.mapPoint)
        XCTAssertEqual(place(placed(.front, part: "headlight")), StationID.front.mapPoint, "ohne Seite wird nicht geraten")
        XCTAssertEqual(place(placed(.front, part: nil, kind: "glass")), place(placed(.front, part: "windscreen")))
        let twice = [placed(.fenderFR, part: nil), placed(.fenderFR, part: nil)]
        let places = FindingPlaces.map(twice, form: .compact)
        XCTAssertNotEqual(places[twice[0].id], places[twice[1].id])
    }

    func testTwoFindingsOnOnePartKeepTheOrderOfThePhoto() throws {
        let front = placed(.sideR, part: "rear_door", x: 0.7)
        let back = placed(.sideR, part: "rear_door", x: 0.2)
        let right = FindingPlaces.map([back, front], form: .wagon)
        XCTAssertLessThan(try XCTUnwrap(right[front.id]).y, try XCTUnwrap(right[back.id]).y, "rechte Seite: rechts im Bild ist vorn")
        let first = placed(.sideL, part: "rear_door", x: 0.2)
        let second = placed(.sideL, part: "rear_door", x: 0.7)
        let left = FindingPlaces.map([second, first], form: .wagon)
        XCTAssertLessThan(try XCTUnwrap(left[first.id]).y, try XCTUnwrap(left[second.id]).y, "linke Seite: links im Bild ist vorn")
    }

    func testPartAndSideAreOptionalInTheAnswer() throws {
        let old = #"{"findings":[{"location":"Delle","kind":"dent","severity":"major","confidence":"high","discount_low":1,"discount_high":2}]}"#
        let plain = try JSONDecoder().decode(StationAnalysis.self, from: Data(old.utf8)).findings(for: .sideR)[0]
        XCTAssertNil(plain.part)
        XCTAssertNil(plain.side)
        let new = #"{"findings":[{"location":"Riss","kind":"crack","severity":"major","confidence":"high","part":"front_bumper","side":"right"},{"part":"other","side":"center"}]}"#
        let found = try JSONDecoder().decode(StationAnalysis.self, from: Data(new.utf8)).findings(for: .front)
        XCTAssertEqual(CarPart.of(found[0]), .frontBumper)
        XCTAssertEqual(found[0].side, "right")
        XCTAssertNil(found[1].part)
        XCTAssertNil(found[1].side)
    }

    /// Das Auto ist kleiner als die Fläche: Kein Foto verdeckt eine Fundstelle, kein Foto liegt auf der Linie des anderen.
    func testExampleLensesKeepTheirSpotsVisible() {
        for (width, screen): (CGFloat, CGFloat) in [(375, 560), (390, 714), (393, 730), (440, 811)] {
            let area = CGSize(width: width, height: LensLayout.height(screen: screen))
            for example in DemoData.examples(now: fixedNow) {
                let items = LensItem.items(example.inspection(started: fixedNow), form: example.car.form) { _ in nil }
                let lens: CGFloat = items.count == 1 ? 128 : 104
                let slots = LensLayout.slots(items.map { (id: $0.id, map: $0.map) }, area: area, lens: lens, below: 23, edge: 26, car: area.height - LensLayout.space,
                                             carTop: LensLayout.carTop(items.map(\.map), space: LensLayout.space))
                XCTAssertEqual(slots.count, items.count)
                for slot in slots {
                    XCTAssertEqual(slot.isLeft, slot.center.x < width / 2)
                    XCTAssertGreaterThanOrEqual(min(slot.center.x, width - slot.center.x) - lens / 2, 25.9, "innerhalb des Seitenrands")
                    for other in slots {
                        let gap = hypot(slot.center.x - other.target.x, slot.center.y - other.target.y)
                        XCTAssertGreaterThan(gap, lens / 2 + 7, example.car.name)
                    }
                }
            }
        }
    }

    func testGuidesHavePictures() {
        for guide in PhotoGuide.allCases {
            for form in CarForm.allCases {
                let layers = guide.layers(form)
                XCTAssertGreaterThan(layers.count, 8, "\(guide)")
                XCTAssertFalse(layers.contains { $0.path.isEmpty }, "\(guide)")
                let drawn = layers.filter { $0.role != .floor && $0.role != .shadow }
                let bounds = drawn.reduce(CGRect.null) { $0.union($1.path.boundingRect) }
                XCTAssertGreaterThan(bounds.width, 100, "\(guide)")
                // Ein ganzes Auto von der Seite ist rund dreimal so lang wie hoch, ein Kompaktwagen wirkt höher sonst wie ein Geländewagen.
                XCTAssertGreaterThan(bounds.height, guide == .side ? 55 : 70, "\(guide)")
                if guide == .side, form != .suv { XCTAssertGreaterThan(bounds.width / bounds.height, 2.6, "\(form)") }
                XCTAssertTrue(CGRect(x: -10, y: -10, width: 220, height: 220).contains(bounds), "\(guide)")
            }
        }
        XCTAssertEqual(StationLayer.layers("body fine M 0 0 L 1 1\nfalsch fine M 0 0").count, 1, "unbekannte Zeilen fallen weg")
    }

    /// Satter Lack, aber die Umrisse bleiben auf jeder Farbe zu sehen.
    func testLacquerDiffersFromTheOutline() {
        func light(_ hex: UInt32) -> Double {
            0.3 * Double((hex >> 16) & 0xFF) + 0.6 * Double((hex >> 8) & 0xFF) + 0.1 * Double(hex & 0xFF)
        }
        let paints: [CarPaint?] = CarPaint.allCases.map { $0 } + [nil]
        for paint in paints {
            XCTAssertGreaterThan(abs(light(CarColors.lacquer(paint, isDark: false)) - light(CarColors.edge(paint, isDark: false))), 25, paint?.rawValue ?? "ohne")
            XCTAssertGreaterThan(abs(light(CarColors.edge(paint, isDark: true)) - light(CarColors.lacquer(paint, isDark: true))), 25, paint?.rawValue ?? "ohne")
        }
    }

    // MARK: Beispiele, Fragen, Einzahl, Abo

    @MainActor
    func testExamplesReplaceEverythingAndCarryTheirPhotos() {
        let store = freshStore()
        store.save(Car(name: "Vorher"))
        DemoData.seed(into: store, now: fixedNow)
        DemoData.seed(into: store, now: fixedNow)
        XCTAssertEqual(store.cars.count, 3)
        XCTAssertFalse(store.cars.contains { $0.name == "Vorher" })
        XCTAssertEqual(store.reports.count, 3)
        XCTAssertTrue(store.reports.allSatisfy(\.hasSample), "überall als Beispiel markiert")
        for sample in DemoData.Sample.allCases { XCTAssertNotNil(SamplePhoto.named(sample.photo), sample.photo) }
        for inspection in store.reports {
            for finding in inspection.counted {
                XCTAssertNotNil(store.image(of: finding, in: inspection), finding.title)
                XCTAssertNotNil(finding.spot, finding.title)
            }
        }
        DemoData.seed(into: store, partial: true, now: fixedNow)
        XCTAssertEqual(store.runningInspection?.doneCount, 6)
    }

    @MainActor
    func testQuestionsFromFindingsComeBeforeTheGeneralOnes() {
        var asked = finding(200, 300)
        asked.question = "Woher kommt die Delle?"
        let lines = QuestionsSheet.text([asked, finding(100, 200)]).split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.first, "• Woher kommt die Delle?")
        XCTAssertEqual(lines.count, 1 + Checklist.questions.itemKeys.count)
        XCTAssertEqual(Fmt.questions(0), T("report.negotiation"))
        XCTAssertEqual(Fmt.questions(1), T("report.ask.one"))
        XCTAssertTrue(Fmt.questions(3).contains("3"))
    }

    func testOneIsSingular() {
        XCTAssertEqual(Fmt.cars(1), T("count.car"))
        XCTAssertEqual(Fmt.reports(1), T("count.report"))
        XCTAssertEqual(Fmt.photos(1), T("count.photo"))
        XCTAssertEqual(Fmt.clear(1), T("clear.one"))
        XCTAssertEqual(Fmt.findings(1), T("findings.one"))
        XCTAssertNotEqual(Fmt.photos(1), T("count.photos", 1))
    }

    func testPlanNamesFirstChargeAndPrice() {
        let yearly = PlanLine(id: "y", isYearly: true, price: "24,99 €", perMonth: "2,08 €", trialDays: 3)
        let charge = fixedNow.addingTimeInterval(3 * 86_400).formatted(.dateTime.day().month(.wide).year().locale(LupeLanguage.locale))
        XCTAssertTrue(yearly.terms(now: fixedNow).contains(charge), "Tag der ersten Abbuchung")
        XCTAssertTrue(yearly.terms(now: fixedNow).contains("24,99 €"))
        XCTAssertTrue(yearly.renewalLine.contains("24,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        let monthly = PlanLine(id: "m", isYearly: false, price: "6,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(monthly.terms(now: fixedNow), T("paywall.terms.today", monthly.priceText), "ohne Gratis-Tage kein Tag versprechen")
    }

    func testShortNameKeepsTheModel() {
        XCTAssertEqual(Car(name: "VW Golf VII 1.4 TSI").shortName, "Golf VII")
        XCTAssertEqual(Car(name: "VW Golf").shortName, "VW Golf")
        XCTAssertEqual(Car(name: "Golf").shortName, "Golf")
        XCTAssertEqual(Car().shortName, T("car.unnamed"))
    }

    // MARK: Autozeichnung

    func testCarFormComesFromTheListedName() {
        XCTAssertEqual(CarForm.detect("Škoda Octavia Combi 1.4 TSI"), .wagon)
        XCTAssertEqual(CarForm.detect("Opel Astra Sports Tourer"), .wagon)
        XCTAssertEqual(CarForm.detect("VW Tiguan"), .suv)
        XCTAssertEqual(CarForm.detect("Peugeot 2008"), .suv)
        XCTAssertEqual(CarForm.detect("VW Golf 2008"), .compact, "ein Baujahr ist kein Modell")
        XCTAssertEqual(CarForm.detect(""), .compact)
    }

    func testCarDrawingsStayInsideTheirField() {
        let field = CGRect(origin: .zero, size: CarDrawing.size)
        for form in CarForm.allCases {
            let car = form.drawing
            for part in [car.body, car.wheels, car.mirrors, car.roof, car.glass, car.headlights, car.lampCores, car.taillights, car.seams, car.panels, car.handles, car.shine, car.antenna] {
                XCTAssertFalse(part.isEmpty, form.rawValue)
                XCTAssertTrue(field.contains(part.boundingRect), form.rawValue)
            }
            XCTAssertEqual(car.rails.isEmpty, form == .compact)
        }
    }

    func testPaintMixing() {
        XCTAssertEqual(CarColors.mix(0x102030, 0xFFFFFF, 0), 0x102030)
        XCTAssertEqual(CarColors.mix(0x102030, 0xFFFFFF, 1), 0xFFFFFF)
        XCTAssertEqual(CarColors.mix(0x000000, 0x646464, 0.5), 0x323232)
    }

    // MARK: Spitzenplan 30.12.

    func testDatesStayGregorianOnIslamicPhone() {
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = TimeZone(identifier: "UTC")!
        let text = Fmt.date(fixedNow, device: islamic)
        XCTAssertTrue(text.contains("2026"), text)
    }

    func testArabicDigitsAreRead() {
        XCTAssertEqual(NumberInput.parse("١٢٩٠٠"), 12_900)
        XCTAssertEqual(Car.parseRegistration("٠٣/٢٠١٦"), Car.parseRegistration("03/2016"))
    }

    func testAbsurdMileageIsNotSentAndDoesNotCrash() {
        XCTAssertEqual(AppRecipe.listedMileage(118_400), "118400")
        XCTAssertNil(AppRecipe.listedMileage(1e20))
    }

    @MainActor
    func testFailedSavingIsSaidWhereYouWork() {
        XCTAssertNil(SaveNotice.key(isLocked: false, error: nil))
        XCTAssertEqual(SaveNotice.key(isLocked: false, error: "voll"), "save.failed")
        XCTAssertEqual(SaveNotice.key(isLocked: true, error: "gesperrt"), "profile.data.locked")
    }
}
