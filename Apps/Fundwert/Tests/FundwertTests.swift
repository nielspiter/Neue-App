import XCTest
import SwiftData
import PhotoCore
@testable import Fundwert

@MainActor
final class FundwertTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    private func makeFind(_ analysis: AntiqueAnalysis? = nil, asking: Double = 0) throws -> Find {
        let find = Find(analysis: try analysis ?? demo(), photo: nil, askingPrice: asking)
        container.mainContext.insert(find)
        return find
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.checklist.count, 4)
        XCTAssertEqual(analysis.checklist.first?.place, "Unterseite des Fußes, unter der Glasur oder aufgemalt")
        XCTAssertEqual(analysis.marks.count, 0, "Vorderansicht: keine Marke sichtbar, also keine erfunden")
        XCTAssertEqual(analysis.period.midYear, 1960)
        XCTAssertEqual(analysis.condition.level, 2, "Abplatzung und Kratzer: gebraucht, nicht gut")
    }

    func testUnusableWithoutObjectOrValue() throws {
        var analysis = try demo()
        analysis.isAntiqueOrArt = false
        XCTAssertFalse(analysis.isUsable)
        analysis = try demo()
        analysis.value = PriceEstimate(low: 0, typical: 0, high: 0)
        XCTAssertFalse(analysis.isUsable)
    }

    func testFleaVerdict() {
        let value = PriceEstimate(low: 40, typical: 70, high: 110)
        XCTAssertEqual(Valuation.verdict(asking: 15, value: value), .bargain)
        XCTAssertEqual(Valuation.verdict(asking: 40, value: value), .bargain)
        XCTAssertEqual(Valuation.verdict(asking: 60, value: value), .fair)
        XCTAssertEqual(Valuation.verdict(asking: 100, value: value), .pricey)
        XCTAssertEqual(Valuation.verdict(asking: 150, value: value), .tooExpensive)
    }

    func testOfferIsBelowAskingAndFriendly() {
        let value = PriceEstimate(low: 40, typical: 70, high: 110)
        let offer = Valuation.offer(asking: 100, value: value)
        XCTAssertLessThan(offer, 100)
        XCTAssertGreaterThanOrEqual(offer, 40)
        XCTAssertEqual(offer.truncatingRemainder(dividingBy: 5), 0)
        // Auch bei einem sehr günstigen Stand-Preis wird weniger als verlangt vorgeschlagen.
        XCTAssertLessThan(Valuation.offer(asking: 30, value: PriceEstimate(low: 200, typical: 300, high: 400)), 30)
    }

    func testAppraisalAdvice() throws {
        var analysis = try demo()
        XCTAssertFalse(Valuation.appraisalAdvised(analysis))
        analysis.value = PriceEstimate(low: 300, typical: 450, high: 700)
        XCTAssertTrue(Valuation.appraisalAdvised(analysis))
        analysis = try demo()
        analysis.appraisal.recommended = true
        XCTAssertTrue(Valuation.appraisalAdvised(analysis))
    }

    func testTotalsUseAppraisalAndSkipSoldAndFleaSkips() throws {
        let a = try makeFind()
        let b = try makeFind()
        b.appraisedValue = 1000
        let sold = try makeFind()
        sold.decision = .sold
        _ = try makeFind(asking: 50) // nicht gekauft: nicht in der Sammlung
        let totals = Valuation.totals(of: [a, b, sold])
        XCTAssertEqual(totals.count, 2)
        XCTAssertEqual(totals.low, 150 + 1000)
        XCTAssertEqual(totals.typical, 250 + 1000)
        XCTAssertEqual(totals.appraisedCount, 1)
        let flea = try makeFind(asking: 50)
        XCTAssertFalse(flea.inCollection)
        XCTAssertEqual(Valuation.totals(of: [flea]).count, 0)
    }

    func testErasSortedOldestFirstUndatedLast() throws {
        var old = try demo()
        old.period = Period(label: "um 1830", yearFrom: 1825, yearTo: 1840, confidence: "medium")
        var undated = try demo()
        undated.period = Period(label: "", yearFrom: 0, yearTo: 0, confidence: "low")
        var late = try demo()
        late.period = Period(label: "um 1870 bis 1900", yearFrom: 1870, yearTo: 1900, confidence: "medium")
        let finds = [try makeFind(late), try makeFind(undated), try makeFind(old)]
        let eras = Valuation.eras(of: finds)
        XCTAssertEqual(eras.map(\.century), [19, 0])
        XCTAssertEqual(eras.first?.finds.first?.analysis?.period.yearFrom, 1825)
        XCTAssertEqual(Valuation.century(of: 1900), 19)
        XCTAssertEqual(Valuation.century(of: 1901), 20)
    }

    func testStageFollowsChecklistEvidenceAndDecision() throws {
        let find = try makeFind()
        XCTAssertEqual(Valuation.stage(of: find), .estimated)
        XCTAssertEqual(Valuation.nextCheck(find)?.id, "maker_mark")
        find.checked = Set(find.analysis!.checklist.map(\.id))
        XCTAssertEqual(Valuation.checkProgress(find), 1)
        XCTAssertEqual(Valuation.stage(of: find), .checked)
        find.evidence = ["maker_mark": Data([1]), "damage": Data([2])]
        XCTAssertEqual(Valuation.stage(of: find), .documented)
        find.appraisedValue = 300
        XCTAssertEqual(Valuation.stage(of: find), .appraised)
        find.decision = .keep
        XCTAssertEqual(Valuation.stage(of: find), .decided)
        XCTAssertNil(Valuation.nextUp([find]))
    }

    func testDossierContainsFactsAndDisclaimer() throws {
        let find = try makeFind()
        find.checked = ["maker_mark"]
        find.notes = "Von Oma geerbt"
        let text = Valuation.dossier(for: find)
        XCTAssertTrue(text.contains("Keramikvase"))
        XCTAssertTrue(text.contains("Von Oma geerbt"))
        XCTAssertTrue(text.contains(find.analysis!.checklist[0].title))
        XCTAssertTrue(text.contains(Geld.range(find.analysis!.value)))
    }

    func testDemoHasCertaintyAndDealerPrice() throws {
        let analysis = try demo()
        XCTAssertEqual(Certainty(analysis.identification?.confidence), .medium)
        XCTAssertEqual(Certainty(analysis.valueConfidence), .medium)
        XCTAssertEqual(Certainty(nil), .low)
        XCTAssertFalse(analysis.valueBasis?.isEmpty ?? true)
        XCTAssertGreaterThan(analysis.dealerPrice?.high ?? 0, analysis.value.high)
    }

    func testOlderSavedResultWithoutNewFieldsStillDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        for key in ["identification", "value_confidence", "value_basis", "dealer_price"] { json.removeValue(forKey: key) }
        let analysis = try JSONDecoder().decode(AntiqueAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(analysis.identification)
        XCTAssertTrue(analysis.isUsable)
    }

    func testApplyNewAnalysisKeepsMatchingChecks() throws {
        let find = try makeFind()
        find.checked = ["maker_mark", "wear"]
        var updated = try demo()
        updated.object.title = "Meissen Kanne, korrigiert"
        updated.checklist.removeAll { $0.id == "wear" }
        find.apply(updated)
        XCTAssertEqual(find.title, "Meissen Kanne, korrigiert")
        XCTAssertEqual(find.checked, ["maker_mark"])
    }

    func testInventoryListsPiecesAndSeparatesAppraised() throws {
        let a = try makeFind()
        let b = try makeFind()
        b.appraisedValue = 900
        let skipped = try makeFind(asking: 40)
        let text = Valuation.inventory(of: [a, b, skipped])
        XCTAssertTrue(text.contains("1. \(a.title)"))
        XCTAssertTrue(text.contains("2. \(b.title)"))
        XCTAssertFalse(text.contains("\n3. "))
        XCTAssertTrue(text.contains(Geld.format(900, currency: "EUR")))
    }

    func testUnclearValueIsLeftOutOfTotalsAndBlocksBuyAdvice() throws {
        let clear = try makeFind()
        var unclearAnalysis = try demo()
        unclearAnalysis.valueConfidence = "low"
        let unclear = try makeFind(unclearAnalysis)
        let totals = Valuation.totals(of: [clear, unclear])
        XCTAssertEqual(totals.count, 1)
        XCTAssertEqual(totals.unclearCount, 1)
        XCTAssertEqual(totals.low, 150)
        unclear.appraisedValue = 400
        XCTAssertEqual(Valuation.totals(of: [clear, unclear]).count, 2)
        XCTAssertEqual(Valuation.recommendation(for: unclearAnalysis, asking: 20), .dontBuyUnclear)
    }

    func testRecommendationIsOneClearStep() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.recommendation(for: analysis, asking: 300), .leave)
        if case .buyUpTo(let range) = Valuation.recommendation(for: analysis, asking: 100) {
            XCTAssertEqual(range.low, 150)
            XCTAssertEqual(range.high, 250)
        } else {
            XCTFail("Flohmarkt unter dem Wert sollte eine Kaufgrenze nennen")
        }
        analysis.value = PriceEstimate(low: 400, typical: 600, high: 900)
        if case .askExpert = Valuation.recommendation(for: analysis, asking: 0) {} else { XCTFail("Gutachter erwartet") }
        analysis = try demo()
        analysis.valueConfidence = "high"
        analysis.selling.bestChannel = "keep"
        XCTAssertEqual(Valuation.recommendation(for: analysis, asking: 0), .keep)
    }

    // MARK: Runde 3 (Funktionsvergleich)

    func testPricesSnapToFixedSteps() {
        XCTAssertEqual(Valuation.step(183, up: false), 150)
        XCTAssertEqual(Valuation.step(371, up: true), 400)
        XCTAssertEqual(Valuation.step(400, up: true), 400)
        XCTAssertEqual(Valuation.step(7300, up: true), 8000)
        XCTAssertEqual(Valuation.step(0, up: true), 0)
        // Zwei leicht streuende Antworten zum selben Stück ergeben dieselbe Spanne.
        let first = Valuation.stepped(PriceEstimate(low: 170, typical: 240, high: 360))
        let second = Valuation.stepped(PriceEstimate(low: 190, typical: 280, high: 390))
        XCTAssertEqual(first.low, second.low)
        XCTAssertEqual(first.high, second.high)
        XCTAssertLessThanOrEqual(first.low, first.typical)
        XCTAssertLessThanOrEqual(first.typical, first.high)
    }

    func testStabilizedKeepsDemoAndStepsLadder() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.stabilized(analysis), analysis, "Demo liegt schon auf den Stufen")
        analysis.valueByCondition?.used = DealerPrice(low: 130, high: 390)
        let stable = Valuation.stabilized(analysis)
        XCTAssertEqual(stable.valueByCondition?.used, DealerPrice(low: 120, high: 400))
    }

    func testDemoHasAlternativesAndConditionLadder() throws {
        let analysis = try demo()
        XCTAssertEqual(analysis.alternatives?.count, 2)
        let ladder = try XCTUnwrap(analysis.valueByCondition)
        XCTAssertGreaterThan(ladder.veryGood.high, ladder.used.high)
        XCTAssertGreaterThan(ladder.used.high, ladder.damaged.high)
        XCTAssertEqual(Valuation.conditionStage(analysis.condition), "used")
        XCTAssertEqual(ladder.used.high, analysis.value.high)
    }

    func testListingTextIsHonest() throws {
        let analysis = try demo()
        let text = Valuation.listingText(for: analysis, ownerFacts: "Höhe 21 cm")
        XCTAssertTrue(text.hasPrefix(analysis.object.title))
        XCTAssertTrue(text.contains("Höhe 21 cm"))
        XCTAssertTrue(text.contains(analysis.period.label))
        for damage in analysis.condition.damages { XCTAssertTrue(text.contains(damage)) }
        XCTAssertFalse(text.lowercased().contains(" echt"))
        XCTAssertFalse(text.lowercased().contains("original"))
    }

    func testSortOrders() throws {
        var cheapAnalysis = try demo()
        cheapAnalysis.value = PriceEstimate(low: 10, typical: 20, high: 30)
        cheapAnalysis.object.title = "Aaa Teller"
        cheapAnalysis.period = Period(label: "um 1800", yearFrom: 1790, yearTo: 1810, confidence: "low")
        let cheap = try makeFind(cheapAnalysis)
        let rich = try makeFind()
        rich.appraisedValue = 2000
        cheap.createdAt = Date(timeIntervalSince1970: 1000)
        rich.createdAt = Date(timeIntervalSince1970: 2000)
        XCTAssertEqual(Valuation.sorted([cheap, rich], by: .newest).first?.id, rich.id)
        XCTAssertEqual(Valuation.sorted([cheap, rich], by: .value).first?.id, rich.id)
        XCTAssertEqual(Valuation.sorted([rich, cheap], by: .name).first?.id, cheap.id)
        XCTAssertEqual(Valuation.sorted([rich, cheap], by: .age).first?.id, cheap.id)
    }

    func testBackupRoundTrip() throws {
        let find = try makeFind()
        find.notes = "Von Oma"
        find.appraisedValue = 700
        find.checked = ["maker_mark"]
        let data = try Backup.encode([find])
        let file = try Backup.decode(data)
        XCTAssertEqual(file.finds.count, 1)
        XCTAssertEqual(file.finds[0].notes, "Von Oma")
        XCTAssertEqual(file.finds[0].appraisedValue, 700)
        XCTAssertEqual(file.finds[0].id, find.id)
        XCTAssertThrowsError(try Backup.decode(Data("{}".utf8)))
    }

    /// Messlatte Nr. 37: Ein unklarer Wert erscheint in keiner Folgeansicht als sicher.
    func testUnclearValueNeverLooksCertainAnywhere() throws {
        var analysis = try demo()
        analysis.valueConfidence = "low"
        let find = try makeFind(analysis, asking: 20)
        find.paidPrice = 20
        find.inCollection = true
        // Urteil und Flohmarkt-Liste
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 20), .unclear)
        XCTAssertEqual(Valuation.recommendation(for: analysis, asking: 20), .dontBuyUnclear)
        // Statistik „unter Schätzung gekauft“
        XCTAssertFalse(Valuation.boughtBelowEstimate(find))
        // Summe und Anzahl
        let totals = Valuation.totals(of: [find])
        XCTAssertEqual(totals.count, 0)
        XCTAssertEqual(totals.unclearCount, 1)
        // Bestandsliste nennt den Wert ausdrücklich unklar
        XCTAssertTrue(Valuation.inventory(of: [find]).contains(T("inventory.unclear")))
        // Mittlere Sicherheit: nie grün, nur „Lohnt sich, wenn echt“
        analysis.valueConfidence = "medium"
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 20), .worthIfGenuine)
    }

    // MARK: Urteil Fundwert 1 (30.11.)

    private func provenDemo() throws -> AntiqueAnalysis {
        var analysis = try demo()
        analysis.reproductionRisk = "low"
        analysis.valueConfidence = "high"
        analysis.identification = Identification(confidence: "high", reason: "Marke gut lesbar")
        return analysis
    }

    /// Kein grünes „Lohnt sich“, solange im selben Kasten „Nachbau möglich“ stehen müsste.
    func testFleaVerdictIsGreenOnlyWithProvenAuthenticity() throws {
        var analysis = try demo()   // Nachbau-Risiko mittel
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 100), .worthIfGenuine)
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 300), .leave)
        analysis.reproductionRisk = "high"
        analysis.valueConfidence = "high"
        analysis.identification = Identification(confidence: "high", reason: "")
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 100), .worthIfGenuine)
        XCTAssertEqual(Valuation.priceCall(for: try provenDemo(), price: 100), .worth)
        // Die eine Prüfung jetzt: erstes Merkmal, das am Foto noch nicht gefunden wurde.
        XCTAssertTrue(Valuation.checkNow(try demo()).hasPrefix("Marke auf dem Boden fotografieren"))
    }

    /// Gespeicherte Käufe zeigen dasselbe Urteil wie das Ergebnis, auch Abzeichen und Statistik.
    func testSavedPurchaseKeepsSameVerdictAndBadge() throws {
        let unsure = try makeFind(asking: 100)
        unsure.paidPrice = 100
        XCTAssertEqual(Valuation.priceCall(for: unsure), .worthIfGenuine)
        let cheapUnsure = try makeFind(asking: 50)
        cheapUnsure.paidPrice = 50
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "fw-test-\(UUID())")
        Achievements.evaluate(finds: [unsure, cheapUnsure], badges: badges)
        XCTAssertFalse(badges.isUnlocked("bargain"), "Ohne belegte Echtheit kein Schnäppchen-Abzeichen")
        let proven = try makeFind(try provenDemo(), asking: 50)
        proven.paidPrice = 50
        XCTAssertEqual(Valuation.priceCall(for: proven), .worth)
        Achievements.evaluate(finds: [proven], badges: badges)
        XCTAssertTrue(badges.isUnlocked("bargain"))
    }

    /// Nr. 37/38: Unsichere Bestimmung bleibt offen: keine Spanne, Foto zuerst, nicht in der Summe.
    func testUndeterminedStaysOpenEverywhere() throws {
        var analysis = try demo()
        analysis.identification = Identification(confidence: "low", reason: "Nur Vorderseite, unscharf")
        XCTAssertTrue(Valuation.isUndetermined(analysis))
        XCTAssertEqual(Valuation.priceCall(for: analysis, price: 20), .unclear)
        if case .takePhoto = Valuation.recommendation(for: analysis, asking: 0) {} else { XCTFail("Erst ein Foto") }
        if case .takePhoto = Valuation.recommendation(for: analysis, asking: 20) {} else { XCTFail("Auch am Stand erst ein Foto") }
        let find = try makeFind(analysis)
        let totals = Valuation.totals(of: [find])
        XCTAssertEqual(totals.count, 0)
        XCTAssertEqual(totals.unclearCount, 1)
        let inventory = Valuation.inventory(of: [find])
        XCTAssertTrue(inventory.contains(T("inventory.undetermined")))
        XCTAssertFalse(inventory.contains(T("inventory.estimated", Geld.range(analysis.value.normalized))))
        XCTAssertFalse(Valuation.boughtBelowEstimate(find))
    }

    /// Selbst nachgesehener Wert ersetzt die Schätzung in Urteil, Summe, Bestandsliste und Sicherung.
    func testCheckedValueReplacesEstimate() throws {
        var unclearAnalysis = try demo()
        unclearAnalysis.valueConfidence = "low"
        let find = try makeFind(unclearAnalysis, asking: 60)
        find.inCollection = true
        find.checkedValue = 90
        XCTAssertEqual(Valuation.priceCall(for: find), .worthIfGenuine)
        find.askingPrice = 120
        XCTAssertEqual(Valuation.priceCall(for: find), .leave)
        let totals = Valuation.totals(of: [find])
        XCTAssertEqual(totals.count, 1)
        XCTAssertEqual(totals.low, 90)
        XCTAssertEqual(totals.high, 90)
        XCTAssertTrue(Valuation.inventory(of: [find]).contains(T("inventory.checked", Geld.format(90, currency: "EUR"))))
        let data = try Backup.encode([find])
        let file = try Backup.decode(data)
        XCTAssertEqual(file.finds.first?.checkedValue, 90)
    }

    func testSoldItemsLinkAndPriceEntry() throws {
        let url = try XCTUnwrap(SoldItems.url(for: try demo(), region: "DE"))
        XCTAssertTrue(url.absoluteString.contains("LH_Sold=1"))
        XCTAssertTrue(url.absoluteString.contains("ebay.de"))
        XCTAssertEqual(SoldItems.parse("80 €"), 80)
        XCTAssertEqual(SoldItems.parse("1.250"), 1250)
        XCTAssertEqual(SoldItems.parse("1250,50"), 1250.5)
        XCTAssertEqual(SoldItems.parse("abc"), 0)
    }

    /// Teilen: Anfrage ans Auktionshaus nennt Stück und offene Punkte, aber weder Wert noch Echtheit.
    func testAuctionInquiryIsNeutral() throws {
        let analysis = try demo()
        let text = Valuation.auctionInquiry(for: analysis, ownerFacts: "Höhe 30 cm")
        XCTAssertTrue(text.contains(analysis.object.title))
        XCTAssertTrue(text.contains("Höhe 30 cm"))
        XCTAssertTrue(text.contains(analysis.checklist[0].title))
        XCTAssertFalse(text.contains(Geld.format(analysis.value.normalized.typical, currency: "EUR")))
        XCTAssertFalse(text.lowercased().contains(" echt"))
    }

    func testOpenChecksCountsOnlyUnfinishedPieces() throws {
        let open = try makeFind()
        let done = try makeFind()
        done.checked = Set(done.analysis!.checklist.map(\.id))
        let sold = try makeFind()
        sold.decision = .sold
        XCTAssertEqual(Valuation.openChecks([open, done, sold]).map(\.id), [open.id])
    }

    // MARK: Konkurrenz-Abgleich 4.12. (Regale, Suche, Tabelle, Bericht)

    func testShelvesAndSearchFilter() throws {
        let vase = try makeFind()
        vase.shelf = "Vitrine"
        vase.notes = "Von Oma"
        let other = try makeFind()
        other.title = "Teller"
        XCTAssertEqual(Valuation.shelves(of: [vase, other]), ["Vitrine"])
        XCTAssertEqual(Valuation.filtered([vase, other], shelf: "Vitrine", search: "").map(\.id), [vase.id])
        XCTAssertEqual(Valuation.filtered([vase, other], shelf: "", search: "oma").map(\.id), [vase.id])
        XCTAssertEqual(Valuation.filtered([vase, other], shelf: "", search: "").count, 2)
        let file = try Backup.decode(try Backup.encode([vase]))
        XCTAssertEqual(file.finds.first?.shelf, "Vitrine")
    }

    /// Tabelle und Bericht übernehmen die Herkunft des Werts; ein offenes Stück bekommt keine Spanne (Nr. 37/38).
    func testCSVAndValueLineKeepUncertainty() throws {
        let estimated = try makeFind()
        var open = try demo()
        open.identification = Identification(confidence: "low", reason: "")
        let undetermined = try makeFind(open)
        let checked = try makeFind()
        checked.checkedValue = 90
        XCTAssertEqual(Valuation.valueLine(for: estimated), T("inventory.estimated", Geld.range(estimated.analysis!.value.normalized)))
        XCTAssertEqual(Valuation.valueLine(for: undetermined), T("inventory.undetermined"))
        XCTAssertEqual(Valuation.valueLine(for: checked), T("detail.checked", Geld.format(90, currency: "EUR")))
        let csv = Valuation.csv(of: [estimated, undetermined, checked]).components(separatedBy: "\n")
        XCTAssertEqual(csv.count, 4)
        XCTAssertTrue(csv[1].contains("\"150\";\"400\""))
        XCTAssertTrue(csv[2].contains("\"\";\"\""), "offenes Stück ohne Spanne")
        XCTAssertTrue(csv[2].contains(T("export.source.undetermined")))
        XCTAssertTrue(csv[3].contains("\"90\""))
    }

    func testPDFReportsAreWritten() throws {
        let find = try makeFind()
        let piece = try XCTUnwrap(PDFReport.piece(find))
        XCTAssertGreaterThan((try? Data(contentsOf: piece))?.count ?? 0, 500)
        let all = try XCTUnwrap(PDFReport.collection([find, try makeFind()]))
        XCTAssertGreaterThan((try? Data(contentsOf: all))?.count ?? 0, 500)
    }

    /// Bei vollem Speicher bleibt ein halbes PDF liegen: Es darf nicht als fertiger Bericht geteilt werden.
    func testCutOffPDFIsNotShared() throws {
        let url = try XCTUnwrap(PDFReport.piece(try makeFind()))
        let seiten = try XCTUnwrap(CGPDFDocument(url as CFURL)?.numberOfPages)
        XCTAssertTrue(PDFReport.istVollstaendig(url, seiten: seiten))
        XCTAssertFalse(PDFReport.istVollstaendig(url, seiten: seiten + 1))
        try Data("%PDF-1.3".utf8).write(to: url)
        XCTAssertFalse(PDFReport.istVollstaendig(url, seiten: seiten))
        try FileManager.default.removeItem(at: url)
        XCTAssertFalse(PDFReport.istVollstaendig(url, seiten: seiten))
    }

    func testEveryGuideHasFourSections() {
        for guide in AntiqueGuide.all {
            XCTAssertNotEqual(guide.title, "guide.\(guide.id).title")
            for section in guide.sections {
                XCTAssertFalse(section.heading.hasPrefix("guide."))
                XCTAssertFalse(section.body.hasPrefix("guide."))
                XCTAssertFalse(section.body.contains("!"))
            }
        }
    }

    /// Faire Grenze im Abo: Tag und Monat zählen getrennt, ein neuer Tag beginnt bei null.
    func testFairUseCountsDayAndMonth() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "fundwert.fair.test"))
        defaults.removePersistentDomain(forName: "fundwert.fair.test")
        let calendar = Calendar.current
        let day1 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 10)))
        let day2 = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: day1))
        XCTAssertEqual(FairUse.limit(now: day1, defaults: defaults), .none)
        for _ in 0..<FairUse.dailyCap { FairUse.record(now: day1, defaults: defaults) }
        XCTAssertEqual(FairUse.limit(now: day1, defaults: defaults), .day)
        XCTAssertEqual(FairUse.used(now: day2, defaults: defaults).day, 0)
        XCTAssertEqual(FairUse.used(now: day2, defaults: defaults).month, FairUse.dailyCap)
        XCTAssertEqual(FairUse.limit(now: day2, defaults: defaults), .none)
        // Auch ein Vielnutzer im Jahresabo macht kein Minus: höchstens 100 im Monat.
        XCTAssertLessThanOrEqual(FairUse.monthlyCap, 100)
        defaults.removePersistentDomain(forName: "fundwert.fair.test")
    }
}
