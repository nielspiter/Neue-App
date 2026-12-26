import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Fundwert

/// Das Preisbrett (26.12.2026): Füße, gemeinsame Skala, Preisteil, Fragen an Stellen, Werte auf dem Brett, Auswahl der Stücke, Bedingungen der Bezahlseite.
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

    func testShelfStaysInsideTheScale() throws {
        let scale = Preisskala(ende: 400)
        XCTAssertEqual(scale.ort(200), 0.5, accuracy: 0.001)
        XCTAssertEqual(scale.ort(900), 1)
        XCTAssertEqual(scale.ort(.nan), 0)
        XCTAssertEqual(Preisskala(ende: 0).ort(10), 0)
        let wide = try XCTUnwrap(scale.teil(PriceEstimate(low: 100, typical: 200, high: 300, currency: "EUR")))
        XCTAssertEqual(wide.mitte, 0.5, accuracy: 0.001)
        let kanten = Preisteil.kanten(von: wide.von, bis: wide.bis, breite: 360)
        XCTAssertEqual(kanten.links, 90, accuracy: 0.01)
        XCTAssertEqual(kanten.rechts, 270, accuracy: 0.01)
        // Gleiche Enden ganz rechts: schmaler Teil, der nicht aus dem Brett ragt.
        let point = try XCTUnwrap(scale.teil(PriceEstimate(low: 400, typical: 400, high: 400, currency: "EUR")))
        let schmal = Preisteil.kanten(von: point.von, bis: point.bis, breite: 360)
        XCTAssertEqual(schmal.rechts - schmal.links, Preisskala.kleinste, accuracy: 0.01)
        XCTAssertEqual(schmal.rechts, 360, accuracy: 0.01)
    }

    /// Die Preise stehen unter den Enden des blauen Teils; ist er schmal, rücken sie auseinander und bleiben auf dem Brett.
    func testPricesStandAtTheEndsOfTheBluePart() {
        let weit = Kantenpreise.orte(von: 0.25, bis: 0.75, breite: 360, klein: 40, gross: 50)
        XCTAssertEqual(weit.klein, 70, accuracy: 0.01)
        XCTAssertEqual(weit.gross, 245, accuracy: 0.01)
        for mitte in stride(from: CGFloat(0), through: 1, by: 0.05) {
            let eng = Kantenpreise.orte(von: max(mitte - 0.03, 0), bis: min(mitte + 0.03, 1), breite: 360, klein: 60, gross: 70)
            XCTAssertGreaterThanOrEqual(eng.klein, 0, "\(mitte)")
            XCTAssertLessThanOrEqual(eng.gross + 70, 360.01, "\(mitte)")
            XCTAssertGreaterThanOrEqual(eng.gross - eng.klein - 60, Kantenpreise.luft - 0.01, "\(mitte)")
        }
    }

    /// Schmale Spanne nahe 0: Die Preise passen nicht mittig unter ihre Enden, dann steht nur die runde Skala da.
    func testNarrowRangeShowsTheRoundScale() {
        XCTAssertFalse(Kantenpreise.mittig(von: 40.0 / 600, bis: 100.0 / 600, breite: 353, klein: 36, gross: 45), "40 bis 100 auf 600")
        XCTAssertTrue(Kantenpreise.mittig(von: 150.0 / 600, bis: 400.0 / 600, breite: 353, klein: 45, gross: 45), "150 bis 400 auf 600")
        XCTAssertTrue(Kantenpreise.mittig(von: 0.5, bis: 1, breite: 353, klein: 45, gross: 45, endeSteht: true), "Ende steht bündig")
        XCTAssertFalse(Kantenpreise.mittig(von: 0.5, bis: 0.98, breite: 353, klein: 45, gross: 45), "zu nah am Rand")
        XCTAssertTrue(Kantenpreise.mittig(von: 0, bis: 0.5, breite: 353, klein: 25, gross: 45, nullSteht: true), "0 steht bündig")
    }

    /// 40 bis 100 auf 600: Jeder Betrag behält sein Währungszeichen, 0 und das Ende rücken darunter. Reihenfolge der Breiten wie im Layout.
    func testNarrowRangeKeepsCurrencyInTwoRows() {
        let preise = Kantenpreise(von: 40.0 / 600, bis: 100.0 / 600)
        let schmal = preise.waehle([22, 45, 353, 36, 45], 353)
        XCTAssertEqual(schmal.fassung, .zweizeilig)
        XCTAssertGreaterThanOrEqual(schmal.zeile.orte[0], 0)
        XCTAssertGreaterThanOrEqual(schmal.zeile.orte[1], schmal.zeile.orte[0] + 36 + Kantenpreise.eng - 0.01)
        XCTAssertEqual(schmal.zeile.orte[0] + 18, 40.0 / 600 * 353, accuracy: Kantenpreise.engesSpiel)
        XCTAssertEqual(schmal.zeile.orte[1] + 22.5, 100.0 / 600 * 353, accuracy: Kantenpreise.engesSpiel)
        let weit = Kantenpreise(von: 150.0 / 600, bis: 400.0 / 600)
        XCTAssertEqual(weit.waehle([22, 45, 353, 45, 45], 353).fassung, .einzeilig)
        // Ein einzelner Betrag am linken Rand, größte Schrift: 0 und das Ende rücken darunter.
        let einer = Kantenpreise(von: 0.05, bis: 0.05)
        XCTAssertEqual(einer.waehle([50, 100, 353, 80], 353).fassung, .zweizeilig)
    }

    /// Das Stück ist schmaler als sein blauer Teil, wird aber nie kleiner als die Hälfte.
    func testPieceIsNarrowerThanItsPriceRange() {
        let breit = Preisteil(von: 0.25, bis: 0.65), schmal = Preisteil(von: 40.0 / 600, bis: 100.0 / 600)
        XCTAssertEqual(StueckAufBrett.faktor(breit, stueck: 80, platz: 350), 1)
        let eng = StueckAufBrett.faktor(breit, stueck: 160, platz: 350)
        XCTAssertLessThan(160 * eng, 140)
        XCTAssertEqual(StueckAufBrett.faktor(schmal, stueck: 130, platz: 350), StueckAufBrett.kleinstes)
        XCTAssertEqual(StueckAufBrett.faktor(nil, stueck: 130, platz: 350), 1)
        XCTAssertEqual(StueckAufBrett.faktor(Preisteil(von: 0.3, bis: 0.3, art: .sockel), stueck: 130, platz: 350), 1)
    }

    /// Beim Umschalten bleibt das Stück gleich groß: auf breiten Preisteilen steht es darauf, neben zu schmalen direkt daneben.
    func testPieceStandsBesideATooNarrowRange() {
        let breit = Preisteil(von: 0.25, bis: 0.65), schmal = Preisteil(von: 40.0 / 600, bis: 100.0 / 600)
        let darauf = StueckAufBrett.stand(breit, stueck: 122, fussLinks: 0.2, fussRechts: 0.8, platz: 353)
        XCTAssertEqual(darauf, 0.45 * 353, accuracy: 0.01)
        let neben = StueckAufBrett.stand(schmal, stueck: 122, fussLinks: 0.2, fussRechts: 0.8, platz: 353)
        XCTAssertEqual(neben - 0.3 * 122, 100.0 / 600 * 353 + StueckAufBrett.daneben, accuracy: 0.01)
        let rechts = Preisteil(von: 0.9, bis: 0.95)
        let links = StueckAufBrett.stand(rechts, stueck: 122, fussLinks: 0.2, fussRechts: 0.8, platz: 353)
        XCTAssertEqual(links + 0.3 * 122, 0.9 * 353 - StueckAufBrett.daneben, accuracy: 0.01)
    }

    /// Eine Zeile am unteren Rand ist ganz da oder gar nicht; aufgeklappter Inhalt verschwindet nicht.
    func testRowsAtTheEdgeAreNeverCut() {
        XCTAssertEqual(FindDetailView.zeileDa(CGRect(x: 0, y: 700, width: 353, height: 49), bis: 760), 1)
        XCTAssertEqual(FindDetailView.zeileDa(CGRect(x: 0, y: 730, width: 353, height: 49), bis: 760), 0)
        XCTAssertEqual(FindDetailView.zeileDa(CGRect(x: 0, y: 200, width: 353, height: 2000), bis: 760), 1)
        XCTAssertEqual(FindDetailView.zeileDa(CGRect(x: 0, y: 730, width: 353, height: 49), bis: 0), 1)
    }

    /// Geldbeträge folgen der Sprache der App, nicht der Region des iPhones; eingetippte Beträge gelten in jeder Schreibweise.
    func testMoneyFollowsTheChosenLanguage() {
        let estimate = PriceEstimate(low: 1090, typical: 2000, high: 12500, currency: "EUR")
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let locale = Locale(identifier: option.id)
            XCTAssertEqual(Geld.format(12500), Money.format(12500, currency: "EUR", locale: locale), option.id)
            XCTAssertEqual(Geld.range(estimate), Money.range(estimate, locale: locale), option.id)
            XCTAssertEqual(Money.span(estimate), Geld.range(estimate), option.id)
            XCTAssertEqual(SoldItems.parse(Geld.format(12500)), 12500, option.id)
        }
        UserDefaults.standard.set("fr", forKey: FundLanguage.key)
        XCTAssertFalse(Geld.format(1090).contains("."))
        UserDefaults.standard.set("de", forKey: FundLanguage.key)
        XCTAssertTrue(Geld.format(1090).contains("1.090"))
        XCTAssertEqual(SoldItems.parse("1 250,50"), 1250.5)
    }

    /// 0 und das Ende der Skala stehen nur dann neben den Preisen, wenn beide Platz haben, sonst in der zweiten Zeile.
    func testScaleEndsMoveBelowWhenTheyDoNotFit() {
        XCTAssertTrue(Kantenpreise.passt(start: 60, ende: 280, breite: 360, null: 20, letzte: 50))
        XCTAssertFalse(Kantenpreise.passt(start: 30, ende: 280, breite: 360, null: 20, letzte: 50), "0 zu nah")
        XCTAssertFalse(Kantenpreise.passt(start: 60, ende: 300, breite: 360, null: 20, letzte: 50), "Ende zu nah")
        XCTAssertTrue(Kantenpreise.passt(start: 0, ende: 280, breite: 360, null: 0, letzte: 50), "0 steht schon als Preis da")
        XCTAssertTrue(Kantenpreise.passt(start: 60, ende: 360, breite: 360, null: 20, letzte: 0), "Ende steht schon als Preis da")
    }

    /// Zusammen gezeigte Stücke liegen auf einer Skala: gleicher Betrag, gleicher Ort.
    func testPiecesShownTogetherShareOneScale() throws {
        let cheap = Stueckwert.von(Find(analysis: try demo(low: 40, high: 110), photo: nil))
        let dear = Stueckwert.von(Find(analysis: try demo(low: 110, high: 400), photo: nil))
        let scale = try XCTUnwrap(Preisskala.gemeinsam([cheap, dear]))
        XCTAssertEqual(scale.ende, 400)
        let left = try XCTUnwrap(cheap.teil(scale)), right = try XCTUnwrap(dear.teil(scale))
        XCTAssertEqual(left.bis, right.von, accuracy: 0.001)
        XCTAssertLessThan(left.mitte, right.mitte)
        // Andere Währung: kein Preisteil auf dieser Skala.
        XCTAssertNil(scale.teil(PriceEstimate(low: 40, typical: 50, high: 60, currency: "PLN")))
        XCTAssertNil(Preisskala.gemeinsam([]))
        // Dasselbe Stück steht allein gezeigt auf der Skala der ganzen Sammlung.
        XCTAssertEqual(Preisskala.gemeinsam([cheap], sammlung: [cheap, dear]), scale)
    }

    /// Der Text steht auf der freieren Seite und überdeckt das Stück nie; das Stück bleibt auf dem Brett.
    func testTextStandsBesideThePiece() {
        for mitte in stride(from: CGFloat(0), through: 353, by: 10) {
            let platz = Fundreihe.aufteilung(mitte: mitte, stueck: 136, breite: 353)
            XCTAssertGreaterThanOrEqual(platz.mitte, 68)
            XCTAssertLessThanOrEqual(platz.mitte, 285)
            XCTAssertGreaterThanOrEqual(platz.text, 90)
            if platz.textLinks {
                XCTAssertLessThanOrEqual(platz.text, platz.mitte - 68)
            } else {
                XCTAssertGreaterThanOrEqual(353 - platz.text, platz.mitte + 68)
            }
        }
    }

    /// Am Stand steht das Schild nie vor dem Stück, solange das Brett breit genug für beide ist.
    func testSignDoesNotCoverThePiece() {
        for schild in [CGFloat(10), 40, 100, 250, 345] {
            let ort = Standvergleich.stelle(mitte: 200, schild: schild, schildbreite: 96, breite: 353)
            let mitte = min(max(schild, 48), 305)
            XCTAssertGreaterThanOrEqual(abs(ort - mitte), 65 + 48 - 0.01, "\(schild)")
            XCTAssertTrue((65...288).contains(ort), "\(schild)")
        }
    }

    /// Die Ziffer steht neben der Schadstelle, nie darauf, und zwei Ziffern überdecken sich nicht.
    func testNumbersStandBesideTheSpots() {
        let spots = [CGPoint(x: 86, y: 10), CGPoint(x: 90, y: 18), CGPoint(x: 11, y: 150)]
        let numbers = StueckAufBrett.ziffernorte(spots, breite: 129)
        XCTAssertEqual(numbers.count, 3)
        for (spot, number) in zip(spots, numbers) { XCTAssertGreaterThanOrEqual(hypot(spot.x - number.x, spot.y - number.y), 26) }
        XCTAssertGreaterThanOrEqual(hypot(numbers[0].x - numbers[1].x, numbers[0].y - numbers[1].y), 26)
        XCTAssertLessThan(numbers[2].x, spots[2].x)
    }

    // MARK: Beispiele

    func testEverySampleHasPictureTextAndPrice() throws {
        XCTAssertEqual(Set(Beispielstueck.allCases.map(\.id)).count, Beispielstueck.allCases.count)
        for sample in Beispielstueck.allCases {
            XCTAssertNotNil(sample.frei, sample.rawValue)
            let data = try XCTUnwrap(ScreenshotSupport.demoPhoto("demo-\(sample.rawValue)"), sample.rawValue)
            let photo = try XCTUnwrap(UIImage(data: data))
            XCTAssertEqual(Beispielstueck.zu(verhaeltnis: photo.size.width / photo.size.height), sample)
            XCTAssertTrue(ObjectFacts.categories.contains(sample.art))
            XCTAssertLessThan(sample.spanne.low, sample.spanne.high)
            for option in FundLanguage.options {
                UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
                for text in [sample.name, sample.titel, sample.zeit] {
                    XCTAssertFalse(text.isEmpty || text.hasPrefix("sample."), "\(option.id): \(sample.rawValue)")
                }
            }
        }
    }

    // MARK: Fragen an Stellen

    func testQuestionsStartWithVisibleSpots() throws {
        let analysis = try demo()
        let questions = Stellenfrage.zu(analysis)
        XCTAssertEqual(questions.count, 3)
        XCTAssertEqual(questions.compactMap(\.punkt), analysis.visibleSpots)
        XCTAssertEqual(questions[0].ort, analysis.visibleSpots[0].label)
        XCTAssertNil(questions[2].punkt)
        XCTAssertFalse(questions[2].ort.contains(","))
        // Die bezifferten Stellen liegen auf dem freigestellten Beispiel.
        let box = try XCTUnwrap(Beispielstueck.vase.frei).box
        XCTAssertTrue(analysis.visibleSpots.allSatisfy { Freisteller.place($0, in: box) != nil })
        var plain = analysis
        plain.damageSpots = nil
        plain.checklist = []
        XCTAssertTrue(Stellenfrage.zu(plain).isEmpty)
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
        XCTAssertEqual(estimated.enden?.low, Geld.format(150, currency: "EUR"))
        XCTAssertEqual(estimated.enden?.high, Geld.format(400, currency: "EUR"))

        let own = Find(analysis: try demo(), photo: nil)
        own.appraisedValue = 320
        XCTAssertEqual(Stueckwert.von(own).art, .sockel)
        XCTAssertNil(Stueckwert.von(own).enden)
        XCTAssertEqual(Stueckwert.von(own).text, Geld.format(320, currency: "EUR"))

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
        XCTAssertEqual(Stueckwert.von(piece).text, Geld.format(90, currency: piece.effectiveAnalysis?.currency ?? "EUR"))
    }

    // MARK: Zustände

    func testComparisonHasOneShelfPerCondition() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.stufen(analysis).map(\.id), Valuation.stages)
        analysis.condition.grade = "fair"
        XCTAssertEqual(Valuation.stufen(analysis).first { $0.id == "used" }?.titel, T("vitrine.fair"))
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
        let keys = ["split.fair", "vitrine.if", "vitrine.fair", "inv.shelf.read", "flea.paid", "vitrine.photo", "flea.sign", "flea.deal", "flea.offer.note", "vitrine.spot", "flea.retake", "sample.word", "sample.1.k", "sample.2.k", "sample.3.k", "sample.4.k", "sample.5.k",
                    "sample.6.k", "sample.7.k",
                    "cam.free", "cam.left", "cam.piece", "cam.mark", "welcome.title", "welcome.text", "start.title", "ask.at.repair", "ask.at.value", "ask.at.age", "ask.at.hidden",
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
