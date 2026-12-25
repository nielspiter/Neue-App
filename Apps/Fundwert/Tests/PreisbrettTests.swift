import XCTest
import SwiftData
import PhotoCore
@testable import Fundwert

/// Das Preisbrett (25.12.2026): Füße, Skala, Werte auf dem Brett, Auswahl der Stücke, Bedingungen der Bezahlseite.
@MainActor
final class PreisbrettTests: XCTestCase {
    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        _ = AppRecipe.makeCore()
    }

    private func demo(low: Double = 150, high: Double = 400) throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var analysis = try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
        analysis.value = PriceEstimate(low: low, typical: (low + high) / 2, high: high, currency: "EUR")
        return analysis
    }

    // MARK: Füße

    func testOneBaseIsOneFoot() {
        let feet = Freisteller.fuesse(profil: [0, 0.4, 1, 1, 1, 0.4, 0])
        XCTAssertEqual(feet.count, 1)
        XCTAssertEqual(feet[0].x, 0.5, accuracy: 0.01)
        XCTAssertEqual(feet[0].y, 1)
    }

    func testFourLegsAreFourFeetFromLeftToRight() {
        let feet = Freisteller.fuesse(profil: [0.95, 0.5, 0.8, 0.5, 1, 0.5, 0.85, 0])
        XCTAssertEqual(feet.count, 4)
        XCTAssertEqual(feet.map(\.x), feet.map(\.x).sorted())
        XCTAssertEqual(feet.map(\.y).max(), 1)
    }

    func testEmptyPictureStillGetsAShadow() {
        XCTAssertEqual(Freisteller.fuesse(profil: []).count, 1)
        XCTAssertEqual(Freisteller.fuesse(profil: [0, 0, 0]).count, 1)
    }

    func testSamplePicturesStandOnTheirFeet() throws {
        XCTAssertEqual(try XCTUnwrap(Beispielstueck.vase.frei).fuesse.count, 1)
        let chair = try XCTUnwrap(Beispielstueck.stuhl.frei)
        XCTAssertGreaterThanOrEqual(chair.fuesse.count, 3)
        XCTAssertGreaterThan(chair.spreizung, 0.01)
        XCTAssertNotNil(Beispielstueck.uhr.frei)
    }

    // MARK: Skala

    func testShelfStaysInsideTheScale() {
        let scale = Preisskala(ende: 400)
        XCTAssertEqual(scale.ort(200), 0.5, accuracy: 0.001)
        XCTAssertEqual(scale.ort(900), 1)
        XCTAssertEqual(scale.ort(.nan), 0)
        XCTAssertEqual(Preisskala(ende: 0).ort(10), 0)
        let wide = scale.brett(PriceEstimate(low: 100, typical: 200, high: 300, currency: "EUR"), breite: 360)
        XCTAssertEqual(wide.x, 90, accuracy: 0.01)
        XCTAssertEqual(wide.w, 180, accuracy: 0.01)
        // Gleiche Enden ganz rechts: schmales Brett, das nicht aus der Fläche ragt.
        let point = scale.brett(PriceEstimate(low: 400, typical: 400, high: 400, currency: "EUR"), breite: 360)
        XCTAssertEqual(point.w, Preisskala.kleinste)
        XCTAssertEqual(point.x + point.w, 360, accuracy: 0.01)
    }

    /// An jedem Strich steht eine glatte Zahl.
    func testEveryScaleHasRoundSteps() {
        for value in [7.0, 12, 21, 38, 45, 52, 77, 95, 130, 260, 590, 1300, 8800] {
            let end = Valuation.niceMax(value)
            let step = end / Double(Preisskala(ende: end).teile)
            XCTAssertEqual((step * 2).rounded(), step * 2, accuracy: 0.0001, "\(value)")
        }
        XCTAssertEqual(Preisskala(ende: 0).teile, 1)
    }

    // MARK: Wert auf dem Brett

    func testShelfShowsWhatIsKnown() throws {
        let estimated = Stueckwert.von(Find(analysis: try demo(), photo: nil))
        XCTAssertEqual(estimated.art, .glas)
        XCTAssertEqual(estimated.enden?.low, Money.format(150, currency: "EUR"))
        XCTAssertEqual(estimated.enden?.high, Money.format(400, currency: "EUR"))

        let own = Find(analysis: try demo(), photo: nil)
        own.appraisedValue = 320
        XCTAssertEqual(Stueckwert.von(own).art, .sockel)
        XCTAssertNil(Stueckwert.von(own).enden)
        XCTAssertEqual(Stueckwert.von(own).text, Money.format(320, currency: "EUR"))

        var unclear = try demo()
        unclear.valueConfidence = "low"
        if Valuation.isUndetermined(unclear) == false {
            XCTAssertEqual(Stueckwert.von(Find(analysis: unclear, photo: nil)).art, .blass)
        }

        let open = Stueckwert.von(Find(analysis: try demo(low: 0, high: 0), photo: nil))
        XCTAssertNil(open.art)
        XCTAssertFalse(open.betrag)
        XCTAssertFalse(open.text.isEmpty)
    }

    func testSoldPieceWithoutPriceNeverShowsZero() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPiece", withExtension: "json"))
        let piece = Piece(analysis: try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url)), photo: nil, photoCount: 1)
        piece.decision = .sold
        XCTAssertNil(Stueckwert.von(piece).art)
        XCTAssertFalse(Stueckwert.von(piece).text.contains("0"))
        piece.soldPrice = 90
        XCTAssertEqual(Stueckwert.von(piece).art, .sockel)
        XCTAssertEqual(Stueckwert.von(piece).text, Money.format(90, currency: piece.effectiveAnalysis?.currency ?? "EUR"))
    }

    // MARK: Zustände

    func testComparisonHasOneShelfPerCondition() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.stufen(analysis).map(\.id), Valuation.stages)
        analysis.condition.grade = "fair"
        XCTAssertEqual(Valuation.stufen(analysis).first { $0.id == "used" }?.titel, T("condition.fair"))
        analysis.valueByCondition = nil
        XCTAssertEqual(Valuation.stufen(analysis).count, 1)
    }

    // MARK: Auswahl

    func testLatestPiecesComeFirstAndSkippedFindsOnlyAlone() throws {
        let old = Find(analysis: try demo(), photo: nil), new = Find(analysis: try demo(), photo: nil)
        old.createdAt = Date(timeIntervalSince1970: 1000)
        new.createdAt = Date(timeIntervalSince1970: 2000)
        XCTAssertEqual(Schaustueck.juengste([old, new], [], 3).map(\.id), [new.id, old.id])
        XCTAssertEqual(Schaustueck.juengste([old, new], [], 1).count, 1)
        new.inCollection = false
        XCTAssertEqual(Schaustueck.juengste([old, new], [], 3).map(\.id), [old.id])
        old.inCollection = false
        XCTAssertEqual(Schaustueck.juengste([old, new], [], 3).count, 2)
    }

    /// Eigene Funde und Beispiele stehen auf der Bezahlseite nie gemischt.
    func testPaywallShowsOwnPiecesOnlyWhenThereAreThree() throws {
        let photo = Data([1])
        let finds = [(300.0, 500.0), (10.0, 20.0), (50.0, 90.0)].map { pair -> Find? in
            (try? demo(low: pair.0, high: pair.1)).map { Find(analysis: $0, photo: photo) }
        }.compactMap { $0 }
        XCTAssertEqual(finds.count, 3)
        XCTAssertEqual(Schaufenster.auswahl(finds).map(\.id), [finds[1].id, finds[2].id, finds[0].id])
        XCTAssertTrue(Schaufenster.auswahl(Array(finds.prefix(2))).allSatisfy { $0.find == nil })
    }

    // MARK: Bezahlseite

    func testTermsNameDayAndAmountInAllLanguages() throws {
        let start = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12)))
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let trial = PlanZeile(id: "y", jaehrlich: true, preis: "34,99 €", jeMonat: "2,92 €", gratisTage: 7).bedingungen(ab: start)
            XCTAssertTrue(trial.contains("34,99 €") && trial.contains("2027") && trial.contains("24"), "\(option.id): \(trial)")
            let today = PlanZeile(id: "m", jaehrlich: false, preis: "7,99 €", jeMonat: nil, gratisTage: 0).bedingungen(ab: start)
            XCTAssertTrue(today.contains("7,99 €") && !today.contains("2027") && !today.contains("%"), "\(option.id): \(today)")
        }
    }

    // MARK: Texte

    func testNewTextsExistInAllLanguages() {
        let keys = ["vitrine.if", "vitrine.photo", "flea.sign", "flea.deal", "flea.offer.note", "vitrine.spot", "flea.retake", "sample.word", "sample.1.k", "sample.2.k", "sample.4.k",
                    "cam.free", "cam.left", "cam.piece", "cam.mark", "welcome.title", "welcome.text", "start.title", "start.sub",
                    "start.capture", "start.flea", "collection.finds", "collection.sum", "group.none", "group.century", "paywall.used",
                    "paywall.day", "paywall.month.limit", "paywall.terms.trial", "paywall.terms.today", "paywall.cta.trial", "paywall.cta.start",
                    "profile.shelf.title", "profile.shelf.body", "profile.free.used", "profile.data", "profile.help"]
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            for key in keys {
                XCTAssertNotEqual(FundLanguage.bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(option.id): \(key)")
            }
        }
    }
}
