import XCTest
import SwiftUI
import UIKit
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Karte unter der Lupe: Zentrierung, Nahansicht, Spanne der Quelle.
@MainActor
final class InspectionTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        try await super.setUp()
        container = try ModelContainer(for: CollectedCard.self, CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func stored() throws -> CollectedCard {
        let card = CollectedCard(analysis: try XCTUnwrap(ScreenshotSupport.demoAnalysis), photo: nil)
        container.mainContext.insert(card)
        return card
    }

    private func quote(_ trend: Double, low: Double? = nil, high: Double? = nil) -> LiveQuote {
        LiveQuote(trend: trend, currency: "EUR", source: "Quelle A", fetchedAt: .now, low: low, high: high)
    }

    // MARK: Zentrierung

    func testCenteringRatio() {
        XCTAssertEqual(CenteringGuides.share(1, 1), 50)
        XCTAssertEqual(CenteringGuides.share(6, 4), 60)
        XCTAssertEqual(CenteringGuides.share(0, 0), 50, "Ohne Rand keine Behauptung")
        XCTAssertEqual(CenteringGuides.text(56), "56:44")
        let guides = ScreenshotSupport.demoGuides
        XCTAssertEqual(guides.horizontal, 56)
        XCTAssertEqual(guides.vertical, 48)
        XCTAssertEqual(guides.worst, 56)
        XCTAssertEqual(CenteringGuides.Side.allCases.map { guides.value($0) }, [56, 44, 48, 52], "Links, rechts, oben, unten")
        XCTAssertEqual(CenteringGuides(left: 0.1, right: 0.1, top: 0.03, bottom: 0.07).worst, 30)
    }

    func testCenteringLimits() {
        var guides = CenteringGuides.start
        guides[.left] = -3
        guides[.bottom] = 9
        XCTAssertEqual(guides.left, CenteringGuides.limits.lowerBound)
        XCTAssertEqual(guides.bottom, CenteringGuides.limits.upperBound)
    }

    func testMeasuredCenteringIsStored() throws {
        let card = try stored()
        XCTAssertNil(card.centering)
        card.centering = ScreenshotSupport.demoGuides
        XCTAssertEqual(card.centering?.horizontal, 56)
        card.centering = nil
        XCTAssertNil(card.centeringData)
    }

    func testInspectionPartsMatchTheCondition() throws {
        let condition = try XCTUnwrap(ScreenshotSupport.demoAnalysis).condition
        XCTAssertEqual(InspectionPart.allCases.map(\.rawValue), condition.parts.map(\.key))
        for part in InspectionPart.allCases { XCTAssertNotEqual(part.title, "cond.\(part.rawValue)") }
    }

    // MARK: Nahansicht

    func testEdgeStripsShowAllFourSides() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 630, height: 880), format: format).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 630, height: 880))
        }
        let strips = EdgeStrips.strips(image)
        XCTAssertEqual(strips.map(\.id), ["top", "bottom", "left", "right"])
        // Auch die langen Seiten liegen quer.
        for strip in strips { XCTAssertGreaterThan(strip.image.size.width, strip.image.size.height * 5, strip.id) }
        XCTAssertTrue(EdgeStrips.strips(UIImage()).isEmpty)
    }

    /// Gezeigt wird zuerst die Ecke mit hellen Punkten; ohne Auffälligkeit oben links.
    func testFirstCornerToLookAt() {
        XCTAssertEqual(CornerPick.first(contrast: [10, 12, 80, 9]), 2)
        XCTAssertEqual(CornerPick.first(contrast: [78, 80, 75, 79]), 0, "Überall gleich hell heißt: Motiv, keine Spur")
        XCTAssertEqual(CornerPick.first(contrast: [5, 6, 30, 4]), 0)
        XCTAssertEqual(CornerPick.first(contrast: []), 0)
        XCTAssertEqual(CornerPick.first([UIImage()]), 0)
    }

    /// Auf eine Stelle gezeigt wird nur, wenn eine Ecke wirklich heraussticht: im Beispiel unten links.
    func testExampleCornerPointsToTheBrightSpot() throws {
        XCTAssertNil(CornerPick.standout(contrast: [5, 6, 30, 4]))
        let finding = try XCTUnwrap(CornerPick.finding(ScreenshotSupport.demoCorners.compactMap { UIImage(data: $0) }))
        XCTAssertEqual(finding.index, 2)
        XCTAssertLessThan(finding.spot.x, 0.3)
        XCTAssertGreaterThan(finding.spot.y, 0.65)
        XCTAssertLessThan(finding.spot.y, 0.85)
    }

    /// Das Foto füllt den Rahmen und liegt an seiner Kartenecke an.
    func testSpotLandsInsideTheFrame() {
        let image = CGSize(width: 200, height: 100), frame = CGSize(width: 100, height: 100)
        XCTAssertEqual(CornerLoupe.place(UnitPoint(x: 0.25, y: 0.5), corner: 2, image: image, frame: frame), CGPoint(x: 50, y: 50))
        XCTAssertEqual(CornerLoupe.place(UnitPoint(x: 0.75, y: 0.5), corner: 1, image: image, frame: frame), CGPoint(x: 50, y: 50))
    }

    /// Groß steht überall die Note; das Verhältnis nur nach eigener Messung.
    func testCenteringShowsNoteAndRatio() {
        XCTAssertEqual(InspectionScores.ratio(.centering, ScreenshotSupport.demoGuides), "56:44")
        XCTAssertNil(InspectionScores.ratio(.centering, nil))
        XCTAssertNil(InspectionScores.ratio(.corners, ScreenshotSupport.demoGuides))
    }

    func testCornersKeepAStripOfTable() {
        let quad = [CGPoint(x: 0, y: 100), CGPoint(x: 100, y: 100), CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0)]
        let outer = CardCutout.widened(quad)
        XCTAssertEqual(outer[0].x, -4, accuracy: 0.001)
        XCTAssertEqual(outer[0].y, 104, accuracy: 0.001)
        XCTAssertEqual(outer[3].x, 104, accuracy: 0.001)
        XCTAssertTrue(CardCutout.widened([]).isEmpty)
    }

    // MARK: Eigene Bilder statt Balken

    func testPaywallFanUsesOnlyOwnCards() {
        XCTAssertEqual(PieceFan.pictures((0..<5).map { Data(repeating: UInt8($0), count: 1) }).count, 4)
        XCTAssertTrue(PieceFan.pictures([]).isEmpty, "Ohne eigene Karten keine fremden als eigene ausgeben")
        for open in 0...4 {
            let places = PieceFan.places(open: open)
            XCTAssertEqual(places.count, open + PieceFan.hiddenCount)
            XCTAssertEqual(places.first ?? 0, -1, accuracy: 0.001)
            XCTAssertEqual(places.last ?? 0, 1, accuracy: 0.001)
            XCTAssertEqual(places, places.sorted())
        }
        let four = PieceFan.places(open: 4)
        XCTAssertGreaterThan(four[1] - four[0], four[8] - four[7], "Offene Karten zeigen mehr von sich als verdeckte")
    }

    /// Die Bildfläche entspricht dem Betrag, bei Karten und Münzen gleich.
    func testPictureAreaShowsTheValue() {
        func area(_ value: Double, isCoin: Bool) -> CGFloat {
            let width = ValueSize.width(value, isCoin: isCoin, highest: 100, largest: 160)
            return isCoin ? .pi * width * width / 4 : width * width / cardAspect
        }
        XCTAssertEqual(area(100, isCoin: false) / area(25, isCoin: false), 4, accuracy: 0.01)
        XCTAssertEqual(area(50, isCoin: true), area(50, isCoin: false), accuracy: 1)
        XCTAssertEqual(ValueSize.width(0.1, isCoin: false, highest: 100, largest: 160), ValueSize.smallest)
        XCTAssertEqual(ValueSize.width(5, isCoin: false, highest: 0, largest: 160), ValueSize.smallest)
    }

    /// Beide Reihen passen auf den Bildschirm, auch auf einem schmalen iPhone und bei gleich teuren Stücken.
    func testWallFitsTheScreen() {
        let examples: [[[(value: Double, isCoin: Bool)]]] = [
            [[(96, false), (58, false)], [(42, false), (27, false), (6, true)]],
            [[(10, true), (10, true)], [(10, false), (10, false), (10, false)]],
            [[(5, false)], []]
        ]
        for rows in examples {
            for available in [CGFloat(335), 353, 400] {
                let largest = ValueSize.largest(rows: rows, available: available, wanted: 176)
                let highest = rows.joined().map(\.value).max() ?? 0
                for row in rows where !row.isEmpty {
                    let widths = row.map { max(ValueSize.width($0.value, isCoin: $0.isCoin, highest: highest, largest: largest), ValueSize.column) }
                    XCTAssertLessThanOrEqual(widths.reduce(0, +) + ValueSize.gap * CGFloat(row.count - 1), available + 0.01)
                }
            }
        }
        XCTAssertEqual(ValueSize.largest(rows: examples[0], available: 353, wanted: 176), 176, "Das Beispiel nutzt die volle Größe")
        let first = ValueSize.largest(rows: [examples[0][0]], available: 353, wanted: ValueSize.highest, gap: ValueSize.topGap)
        XCTAssertEqual(first, ValueSize.highest, "Die ersten zwei stehen in voller Größe nebeneinander")
        XCTAssertEqual(ValueSize.largest(rows: [examples[0][1]], available: 353, wanted: first, highest: 96), first, "Die zweite Reihe passt im selben Maß")
        XCTAssertEqual(ValueSize.spread([100, 100, 93], available: 353), 30, accuracy: 0.01)
        XCTAssertEqual(ValueSize.spread([180, 180], available: 353), ValueSize.gap)
        XCTAssertEqual(ValueWall.shown(5), 5)
        XCTAssertEqual(ValueWall.shown(6), 4, "Vier Stücke und eine Gruppe für den Rest")
    }

    /// Nie eine halbe Zeile über der Leiste: Jeder Block endet über dem Auslauf oder beginnt erst unter dem sichtbaren Teil.
    func testStartNeverCutsALine() {
        for height in stride(from: CGFloat(480), through: 820, by: 7) {
            for main in [CGFloat(300), 560, 640, 900] {
                let others: [CGFloat] = [68, 0, 112, 16]
                let tops = StartLayout.places(main: main, others: others, height: height).tops
                for (top, size) in zip(tops, others) where size > 0 {
                    XCTAssertTrue((top + size <= height - StartLayout.fade) || (top >= height), "\(height), \(main): \(top)")
                }
            }
        }
        XCTAssertEqual(StartLayout.places(main: 500, others: [0, 50], height: 700).tops, [500, 528], "Leere Blöcke brauchen keinen Abstand")
        XCTAssertEqual(ValueSize.sizes.first, ValueSize.highest)
    }

    /// Unter der Summe steht genau eine Zeile; fehlen Preise, nennt sie das.
    func testSumHasOneHonestLine() {
        var summary = Valuation.Summary()
        summary.pieceCount = 8
        summary.pricedCount = 8
        XCTAssertEqual(SumSheet.line(summary), TN("count.pieces", 8), "Nur eigene Preise: kein Wort vom Marktpreis")
        summary.marketCount = 7
        XCTAssertEqual(SumSheet.line(summary), TN("start.line", 8))
        summary.pricedCount = 6
        XCTAssertEqual(SumSheet.line(summary), TN("start.unpriced", 8, 8, 2))
        summary.oldCount = 1
        summary.doubtCount = 1
        summary.foreignCount = 1
        XCTAssertEqual(SumSheet.unpriced(summary), 1)
        XCTAssertEqual(SumSheet.notes(summary, showsSizes: true).count, 5, "Alles Weitere steht im Blatt")
    }

    /// Die Anzahl steht bei jeder Bildgröße gleich vor dem Namen.
    func testCountIsAlwaysVisible() {
        func piece(_ count: Int) -> ValuePiece { ValuePiece(id: UUID(), name: "Lepus", photo: nil, isCoin: false, count: count, unit: 1, isOwnPrice: false) }
        XCTAssertEqual(ValueWall.title(piece(1)), "Lepus")
        XCTAssertEqual(ValueWall.title(piece(3)), "3\u{00A0}×\u{00A0}Lepus")
    }

    /// Beim Lesen steht das eigene Foto scharf und hell da.
    func testReadingShowsTheCardClearly() {
        XCTAssertEqual(AppRecipe.theme.layout.discovery, .calm)
    }

    /// Noten vom Foto stehen nur dann oben, wenn auch der Zustand vom Foto stammt und an der Echtheit nichts offen ist.
    func testScoresLeaveTheTopForAnOwnCondition() throws {
        var condition = try XCTUnwrap(ScreenshotSupport.demoAnalysis).condition
        XCTAssertTrue(CardDetailView.scoresOnTop(condition, hasDoubt: false))
        XCTAssertFalse(CardDetailView.scoresOnTop(condition, hasDoubt: true))
        XCTAssertFalse(CardDetailView.scoresOnTop(condition, hasDoubt: false, isBold: true), "Neue Gestaltung: unter „Mehr“")
        condition.isOwn = true
        XCTAssertFalse(CardDetailView.scoresOnTop(condition, hasDoubt: false))
    }

    /// Alle Beispielecken im selben Ausschnitt; nur die letzte zeigt mehr, damit ihr Knick zu sehen ist.
    func testExampleCornersShareOneCrop() {
        XCTAssertEqual(CardCondition.grades.count, 7)
        XCTAssertEqual(Set(CardCondition.grades.dropLast().map { GradePage.zoom($0) }).count, 1)
        XCTAssertLessThan(GradePage.zoom("poor"), GradePage.zoom("near_mint"))
    }

    /// Mehrfache liegen als Stapel, damit das große Bild nicht nach einer teuren Karte aussieht.
    func testSeveralCopiesLookLikeAStack() {
        XCTAssertEqual([1, 2, 3, 40].map { ValueSize.behind($0, isCoin: false, width: 120) }, [0, 1, 2, 2])
        XCTAssertEqual(ValueSize.behind(3, isCoin: true, width: 120), 0)
        XCTAssertEqual(ValueSize.behind(3, isCoin: false, width: 50), 0, "Zu klein für einen Stapel; die Anzahl steht immer im Text")
    }

    /// Die Karten unter der Linie sind genau die, deren Preis sich bewegt hat, die größte Veränderung zuerst.
    func testMovesNameTheCardsBehindTheChange() throws {
        let up = try stored(), still = try stored(), down = try stored()
        let old = Calendar.current.date(byAdding: .month, value: -2, to: .now) ?? .now
        for (card, before, now) in [(up, 100.0, 130.0), (still, 50.0, 50.0), (down, 80.0, 40.0)] {
            card.identityConfirmed = true
            card.quantity = 1
            for (trend, date) in [(before, old), (now, Date.now)] {
                card.apply(LiveQuote(trend: trend, currency: "EUR", source: "Test", fetchedAt: date, asOf: date))
            }
        }
        let moves = Valuation.moves([up, still, down])
        XCTAssertEqual(moves.map(\.id), [down.id, up.id], "Unveränderte Karten fehlen")
        XCTAssertEqual(moves.map(\.change), [-40, 30])
        XCTAssertEqual(moves.map(\.now), [40, 130])
        XCTAssertTrue(Valuation.moves([]).isEmpty)
        XCTAssertEqual(ValueHistoryChart.moversTitle([10, 4, 3]), "history.up")
        XCTAssertEqual(ValueHistoryChart.moversTitle([-10]), "history.down")
        XCTAssertEqual(ValueHistoryChart.moversTitle([10, -4]), "history.moved")
    }

    /// Die Beträge an Anfang und Ende stehen über der höchsten Stelle, die die Linie in ihrer Breite erreicht.
    func testAmountsKeepClearOfTheLine() {
        // Kleineres y liegt höher.
        let spots = [CGPoint(x: 16, y: 90), CGPoint(x: 116, y: 40), CGPoint(x: 216, y: 60)]
        XCTAssertEqual(HistoryLine.highest(spots, from: 0, to: 66), 65, accuracy: 0.001, "Steigend: die Linie am rechten Rand der Zahl")
        XCTAssertEqual(HistoryLine.highest(spots, from: 100, to: 130), 40, accuracy: 0.001, "Der Gipfel zählt")
        XCTAssertEqual(HistoryLine.highest(spots, from: 166, to: 232), 50, accuracy: 0.001, "Fallend: die Linie am linken Rand der Zahl")
        XCTAssertEqual(HistoryLine.highest([], from: 0, to: 60), 0)
    }

    /// Auf den Karten der Auswahl steht, was die Ausgaben wirklich unterscheidet.
    func testEditionCardsShowTheDifference() {
        XCTAssertEqual(EditionCards.marks([(imprint: "12", hint: "", detail: "A"), (imprint: "72", hint: "Holo", detail: "A")]), ["12", "72"])
        XCTAssertEqual(EditionCards.marks([(imprint: "12", hint: "", detail: "A"), (imprint: "12", hint: "Holo", detail: "A")]), ["", "Holo"])
        XCTAssertEqual(EditionCards.marks([(imprint: "12", hint: "", detail: "A"), (imprint: "12", hint: "", detail: "B")]), ["A", "B"])
        XCTAssertEqual([2, 3, 4].map { EditionCards.perRow($0) }, [2, 3, 2])
        let option = EditionOption(id: 0, title: "N° 1", detail: "Liga", imprint: "12", hint: "Holo", action: {})
        XCTAssertEqual(EditionCards.caption(option, mark: "12", showsTitle: false), "Liga, Holo")
        XCTAssertEqual(EditionCards.caption(option, mark: "Holo", showsTitle: true), "N° 1, Liga")
    }

    /// Im Profil liegt für jede Auswertung, die noch gratis ist, eine verdeckte Karte hinter den eigenen.
    func testProfileShowsWhatIsStillFree() {
        XCTAssertTrue(PieceArc.places(open: 3, hidden: 2) == (3, 2))
        XCTAssertTrue(PieceArc.places(open: 9, hidden: 4) == (5, 4))
        XCTAssertTrue(PieceArc.places(open: 0, hidden: 5) == (0, 5))
        XCTAssertTrue(PieceArc.places(open: 9, hidden: 0) == (9, 0))
    }

    /// Unter dem Zustand steht, wer ihn bestimmt hat; beim eigenen Zustand mit Noten auch die schwächste vom Foto. Am Preis steht in jeder Sprache, was er heißt.
    func testConditionSaysWhereItComesFrom() throws {
        let condition = try XCTUnwrap(ScreenshotSupport.demoAnalysis).condition
        XCTAssertEqual(ConditionRow.detail(condition, showsScores: false, isLarge: false), T("cond.byPhoto"))
        XCTAssertEqual(ConditionRow.detail(condition, showsScores: true, isLarge: false), T("cond.byPhoto"))
        var own = condition
        own.isOwn = true
        XCTAssertTrue(ConditionRow.detail(own, showsScores: true, isLarge: false).contains("10"))
        let large = ConditionRow.detail(condition, showsScores: true, isLarge: true)
        XCTAssertTrue(large.contains(T("cond.byPhoto")) && large.contains(InspectionPart.sentence(condition)), large)
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            let meaning = bundle.localizedString(forKey: "price.market.single", value: "", table: nil)
            XCTAssertEqual(meaning.first?.isUppercase, true, "\(code): Die Zeile am Preis beginnt groß")
            XCTAssertTrue(meaning.contains(","), "\(code): Marktpreis und dass der Zustand nicht darin steckt")
            let short = bundle.localizedString(forKey: "price.market.short", value: "", table: nil)
            XCTAssertEqual(short.first?.isUppercase, true, "\(code): Die Zeile am Preis beginnt groß")
            XCTAssertLessThanOrEqual(short.count, 40, "\(code): eine Zeile")
            let other = bundle.localizedString(forKey: "price.market.short.language", value: "", table: nil)
            XCTAssertTrue(!other.isEmpty && other.count <= 40, "\(code): auch ohne Sprache eine Zeile")
            XCTAssertEqual(bundle.localizedString(forKey: "keep.yes", value: "", table: nil).components(separatedBy: "%@").count, 2, "\(code): Der Knopf nennt den Betrag")
            let text = bundle.localizedString(forKey: "cond.byYou.scores", value: "", table: nil)
            XCTAssertTrue(text.contains("%1$@") && text.contains("%2$d") && text.contains("10"), code)
        }
    }

    /// Alle vier Noten stehen in einem Satz, gleiche zusammen, die besten zuerst.
    func testScoresReadAsOneSentence() throws {
        var condition = try XCTUnwrap(ScreenshotSupport.demoAnalysis).condition
        condition.centering = 8
        condition.corners = 8
        condition.edges = 9
        condition.surface = 9
        let text = InspectionPart.sentence(condition)
        for part in InspectionPart.allCases { XCTAssertTrue(text.lowercased().contains(part.title.lowercased()), text) }
        XCTAssertEqual(text.components(separatedBy: "8").count, 2, text)
        XCTAssertEqual(text.components(separatedBy: "9").count, 2, text)
        XCTAssertLessThan(try XCTUnwrap(text.range(of: "9")).lowerBound, try XCTUnwrap(text.range(of: "8")).lowerBound)
        XCTAssertEqual(text.first?.isUppercase, true)
    }

    /// Unter den Zeilen der Wertseite stehen bis zu zwei Namen, danach die Anzahl.
    func testRowsNameUpToTwoCards() throws {
        let cards = [try stored(), try stored(), try stored()]
        XCTAssertEqual(ValueView.names([cards[0]]), cards[0].name)
        XCTAssertTrue(ValueView.names(Array(cards.prefix(2))).components(separatedBy: cards[0].name).count == 3)
        XCTAssertEqual(ValueView.names(cards), TN("count.cards", 3))
    }

    /// Der Befund steht als Überschrift: großer Anfang, kein Punkt. „8 von 10“ zerfällt in Zahl und Rest.
    func testFindingReadsLikeAHeadline() {
        XCTAssertEqual(ConditionText.headline("kleine helle Stelle unten links."), "Kleine helle Stelle unten links")
        XCTAssertEqual(ConditionText.headline("Kratzer?"), "Kratzer?")
        XCTAssertEqual(ConditionText.headline("  "), "")
        let words = InspectionScores.scoreWords()
        XCTAssertEqual(words.before + "8" + words.after, T("cond.score", 8))
    }

    func testRankFollowsTheSameAmount() throws {
        func piece(_ unit: Double, _ count: Int = 1) -> ValuePiece {
            ValuePiece(id: UUID(), name: "", photo: nil, isCoin: false, count: count, unit: unit, isOwnPrice: false)
        }
        let own = [piece(96), piece(21, 2), piece(9, 3), piece(6)], new = piece(58)
        let rank = try XCTUnwrap(ValueRank.of(new, among: own))
        XCTAssertEqual(rank.rank, 2)
        XCTAssertEqual(rank.shown.map(\.value), [96, 58, 42, 27, 6])
        XCTAssertNil(ValueRank.of(new, among: []), "Beim ersten Stück gibt es nichts zu vergleichen")
        let many = (1...20).map { piece(Double($0)) }
        for value in [0.5, 10.5, 30] {
            let found = piece(value)
            let part = try XCTUnwrap(ValueRank.of(found, among: many))
            XCTAssertEqual(part.shown.count, 5)
            XCTAssertTrue(part.shown.contains { $0.id == found.id })
        }
        XCTAssertEqual(ValueRank.of(piece(10.5), among: many)?.rank, 11)
    }

    // MARK: Spanne

    func testRangeOnlyFromTheSource() {
        XCTAssertNil(quote(96).range, "Ein einzelner Wert ist keine Spanne")
        XCTAssertNil(quote(96, low: 96, high: 96).range)
        XCTAssertNil(quote(96, low: 0, high: 102).range)
        XCTAssertEqual(quote(96, low: 91, high: 102).range, 91...102)
    }

    func testRangeTextDoesNotBreak() {
        let text = rangeText(91...102)
        XCTAssertFalse(text.contains(" "), "Nur geschützte Leerzeichen: \(text)")
        XCTAssertTrue(text.contains("91") && text.contains("102"))
        XCTAssertFalse(dateText(.now).contains(" "))
    }

    /// Die Erklärung der Spanne steht direkt am Preis, nur wo es eine Spanne gibt, und nur einmal auf der Seite.
    func testRangeIsExplainedOnlyWhenShown() throws {
        func basis(_ quote: LiveQuote) -> Valuation.PriceBasis { .market(unit: quote.trend, quote: quote) }
        let ranged = basis(quote(96, low: 91, high: 102)), single = basis(quote(96))
        let note = try XCTUnwrap(PriceBlock.note(ranged, isWorn: false))
        XCTAssertTrue(note.contains(T("price.range.note")) && note.contains(T("price.range.condition")), note)
        let worn = try XCTUnwrap(PriceBlock.note(ranged, isWorn: true))
        XCTAssertTrue(worn.contains(T("price.range.note")) && worn.contains(T("live.caveat.condition")), worn)
        XCTAssertEqual(PriceBlock.note(single, isWorn: false), T("price.market.single"))
        XCTAssertNil(PriceBlock.note(.own(unit: 5, date: .now), isWorn: false), "Zum eigenen Preis keine fremde Erklärung")
        for basis in [ranged, single] {
            XCTAssertTrue(PriceNotes.lines(basis: basis, currency: "EUR", quantity: 1, languageCaveat: nil, alsoMarket: nil, tip: nil).isEmpty)
        }
    }

    /// Unter dem Preis stehen, was er bedeutet, Quelle und Tag; die Erklärung folgt erst nach Antippen.
    func testPriceLineNamesSourceAndDay() {
        var dated = quote(96, low: 91, high: 102)
        dated.asOf = .now
        XCTAssertTrue(dated.stamp.contains("Quelle A") && dated.stamp.contains(dateText(.now)), dated.stamp)
        XCTAssertFalse(dated.stamp.contains(T("price.range.note")), dated.stamp)
        XCTAssertNotEqual(quote(96).stamp, dated.stamp, "Ohne Stand der Quelle steht dort der Tag des Abrufs")
    }

    /// An den Enden der Skala stehen die Beträge der Spanne, mit Währung und ohne Umbruch.
    func testScaleEndsMatchTheRange() {
        for range in [91.2...102.0, 2.1...2.9, 1_100.0...1_250.0] {
            let ends = rangeEnds(range), text = rangeText(range)
            for end in [ends.low, ends.high] {
                let number = String(end.filter { $0.isNumber })
                XCTAssertTrue(text.filter { $0.isNumber }.contains(number), "\(text): \(ends)")
                XCTAssertTrue(end.contains("€") && !end.contains(" "), end)
            }
        }
    }

    /// Der Satz unter der Messung stimmt mit den vier Zahlen überein.
    func testMeasureSaysWhichBorderIsWider() {
        XCTAssertEqual(ScreenshotSupport.demoGuides.widerKeys, ["center.wide.left", "center.wide.bottom"])
        XCTAssertEqual(CenteringGuides.start.widerKeys, ["center.wide.sides", "center.wide.ends"])
        XCTAssertEqual(CenteringGuides(left: 0.03, right: 0.07, top: 0.07, bottom: 0.03).widerKeys, ["center.wide.right", "center.wide.top"])
        for key in ["left", "right", "sides", "top", "bottom", "ends"] { XCTAssertNotEqual(T("center.wide.\(key)"), "center.wide.\(key)") }
    }

    /// Der Messstrich steht dort, wo der Marktpreis in der Spanne liegt, und nie außerhalb der Linie.
    func testMarketPriceSitsInsideTheScale() {
        XCTAssertEqual(PriceScale.share(96, in: 91...102), 5.0 / 11, accuracy: 0.001)
        XCTAssertEqual(PriceScale.share(80, in: 91...102), 0)
        XCTAssertEqual(PriceScale.share(200, in: 91...102), 1)
        XCTAssertEqual(PriceScale.share(5, in: 5...5), 0.5)
    }

    func testAveragesOfTheDatabaseGiveTheRange() {
        let json = #"{"variants":{"normal":true,"reverse":true},"pricing":{"cardmarket":{"trend":2.5,"avg1":2.1,"avg7":2.4,"avg30":2.9,"trend-holo":9.9,"avg7-holo":8.0}}}"#
        let data = Data(json.utf8)
        let normal = LivePrices.parseTCGdex(data, finish: .normal)
        XCTAssertEqual(normal?.low, 2.1)
        XCTAssertEqual(normal?.high, 2.9)
        let reverse = LivePrices.parseTCGdex(data, finish: .reverse)
        XCTAssertEqual(reverse?.value, 9.9)
        XCTAssertNil(reverse?.low, "Ein Durchschnitt allein ist keine Spanne")
    }

    func testRangeIsStoredAndLeavesWithThePrice() throws {
        let card = try stored()
        card.apply(quote(96, low: 91, high: 102))
        XCTAssertEqual(card.liveQuote?.range, 91...102)
        card.apply(quote(97))
        XCTAssertNil(card.liveQuote?.range, "Alte Spanne gehört nicht zum neuen Preis")
        card.apply(quote(96, low: 91, high: 102))
        card.choose(CardCandidate(name: card.name, setName: "Anderes Set", number: "1/99", variant: ""))
        XCTAssertEqual(card.marketLow, 0)
        XCTAssertEqual(card.marketHigh, 0)
    }

    // MARK: Texte

    /// Die Leiste nach dem Entfernen nennt das Stück beim Namen, in jeder Sprache.
    func testRemovedBarNamesThePiece() throws {
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            for key in ["removed.line"] {
                XCTAssertTrue(bundle.localizedString(forKey: key, value: nil, table: nil).contains("%@"), "\(code) \(key)")
            }
        }
    }

    /// Linie und Rest ergeben zusammen die Summe: 165 € und 64 € sind 229 €.
    func testValuePageAddsUp() throws {
        var summary = Valuation.Summary()
        summary.value = 229
        summary.pieceCount = 8
        summary.pricedCount = 8
        let rest = try XCTUnwrap(ValueHistoryChart.rest(summary: summary, included: 6, last: 165))
        XCTAssertEqual(rest.count, 2)
        XCTAssertEqual(rest.value, 64, accuracy: 0.001)
        XCTAssertNil(ValueHistoryChart.rest(summary: summary, included: 8, last: 229), "Alles hat einen Verlauf")
        XCTAssertTrue(TN("history.without", rest.count).contains("2"))
        XCTAssertTrue(TN("history.with", 6).contains("6"))
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            for form in ["one", "few", "other"] {
                for key in ["history.with", "history.without", "history.outside"] {
                    let text = bundle.localizedString(forKey: "\(key).\(form)", value: "", table: nil)
                    XCTAssertTrue(text.contains("%d"), "\(code) \(key) \(form): \(text)")
                }
            }
        }
    }

    func testNumberIsFoundAsAWhole() {
        XCTAssertNotNil(CardCutout.numberRange("12", in: "N° 12"))
        XCTAssertNotNil(CardCutout.numberRange("110/180", in: "Solara 110/180"))
        XCTAssertNil(CardCutout.numberRange("12", in: "112/180"))
        XCTAssertNil(CardCutout.numberRange("12", in: "Liga"))
    }

    /// Die Nummer liegt im Rahmen, und das Foto füllt ihn überall.
    func testNumberCloseUpFillsTheFrame() {
        let frame = CGSize(width: 353, height: 132), photo = CGSize(width: 945, height: 1_320)
        for spot in [ScreenshotSupport.openNumberSpot, CGRect(x: 0.75, y: 0.9, width: 0.2, height: 0.03), CGRect(x: 0.4, y: 0, width: 0.05, height: 0.03)] {
            let place = NumberCloseUp.place(spot, photo: photo, frame: frame)
            XCTAssertLessThanOrEqual(place.minX, 0)
            XCTAssertLessThanOrEqual(place.minY, 0)
            XCTAssertGreaterThanOrEqual(place.maxX, frame.width - 0.01)
            XCTAssertGreaterThanOrEqual(place.maxY, frame.height - 0.01)
            let x = place.minX + spot.midX * place.width, y = place.minY + spot.midY * place.height
            XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(CGPoint(x: x, y: y)))
        }
    }

    /// Neben der ganzen Karte ist der Rahmen schmal: Auch dort liegt die Nummer ganz im Bild und ist deutlich größer als auf der Karte.
    func testNumberIsLargeBesideTheCard() {
        let photo = CGSize(width: 945, height: 1_320)
        XCTAssertTrue(EditionCards.isCardShaped(photo))
        XCTAssertFalse(EditionCards.isCardShaped(CGSize(width: 1_320, height: 945)))
        for height in [CGFloat(236), 156, 92] {
            let card = height * cardAspect, frame = CGSize(width: 353 - 14 - card, height: height)
            for spot in [ScreenshotSupport.openNumberSpot, CGRect(x: 0.75, y: 0.9, width: 0.2, height: 0.03), CGRect(x: 0.4, y: 0.6, width: 0.05, height: 0.03)] {
                let place = NumberCloseUp.place(spot, photo: photo, frame: frame)
                let shown = CGRect(x: place.minX + spot.minX * place.width, y: place.minY + spot.minY * place.height,
                                   width: spot.width * place.width, height: spot.height * place.height)
                XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(shown), "\(height) \(spot)")
                XCTAssertGreaterThan(shown.width, spot.width * card * 1.9, "\(height) \(spot)")
            }
        }
    }

    /// Nummern stehen groß im Feld, Wörter in Textgröße.
    func testOnlyNumbersAreSetLarge() {
        XCTAssertTrue(["12", "110/180", "LOB-EN005"].allSatisfy { EditionCards.isNumber($0) })
        XCTAssertFalse(["Reverse Holo", "1st Edition", "Holo", ""].contains { EditionCards.isNumber($0) })
    }

    /// Der Fächer reicht bei jeder Kartengröße von Rand zu Rand und nie weit darüber hinaus.
    func testFanFillsTheWidth() {
        for available in [CGFloat(335), 350, 353] {
            for card in [CGFloat(108), 94, 82] {
                XCTAssertEqual(PieceFan.reach(card: card, available: available) + card * 0.664, available / 2 + 2, accuracy: 0.01)
            }
        }
        XCTAssertEqual(PieceFan.reach(card: 108, available: 700), 108 * 1.7, accuracy: 0.01, "Auf breiten Bildschirmen bleibt es ein Fächer")
    }

    /// Je schlechter die Stufe, desto flacher das Relief; die eigene und bessere zeigen das Foto unverändert.
    func testWornCoinsLoseRelief() {
        for current in 1...5 {
            let steps = (0...5).map { CoinGradeLadder.relief($0, current: current) }
            XCTAssertEqual(steps.first ?? 1, 0.1, accuracy: 0.001)
            for index in 1...current { XCTAssertGreaterThan(steps[index], steps[index - 1]) }
            XCTAssertTrue(steps[current...].allSatisfy { $0 == 1 })
        }
        // Bessere Stufen glänzen mehr, jede sichtbar anders als die davor.
        for current in 0...4 {
            let shine = (0...5).map { CoinGradeLadder.shine($0, current: current, count: 6) }
            XCTAssertTrue(shine[...current].allSatisfy { $0 == 0 })
            for index in (current + 1)...5 { XCTAssertGreaterThan(shine[index], shine[index - 1] + 0.1) }
            XCTAssertEqual(shine[5], 1, accuracy: 0.001)
        }
        XCTAssertEqual(CoinGradeLadder.shine(5, current: 5, count: 6), 0)
    }

    /// Jede Stufe hat ihr eigenes Beispielbild, und jedes Bild ist da.
    func testEveryGradeHasAnExampleCorner() {
        let photos = CardCondition.grades.map { GradePage.photo($0) }
        XCTAssertEqual(photos, (1...7).map { "stufe-\($0)" })
        XCTAssertEqual(Set(photos.compactMap { ScreenshotSupport.photo($0) }).count, 7, "Sieben verschiedene Bilder")
        for grade in CardCondition.grades {
            let help = GradePage.help(grade)
            XCTAssertFalse(help.isEmpty || help.contains(":"), help)
            XCTAssertEqual(help.first?.isUppercase, true, help)
        }
    }

    /// Zum Preis steht nirgends, für welchen Zustand er gilt: Keine der Datenbanken sagt das. In keiner Sprache steht noch „gut erhalten“.
    func testPriceNeverClaimsACondition() throws {
        let old = ["gut erhalten", "well-kept", "bien conservad", "bien conservé", "ben conservat", "goed bewaard", "dobrze zachowan", "bem conservad"]
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            for key in ["price.market.single", "live.caveat.condition", "price.range.condition"] {
                let text = bundle.localizedString(forKey: key, value: "", table: nil)
                XCTAssertFalse(text.isEmpty, "\(code) \(key)")
                XCTAssertFalse(old.contains { text.lowercased().contains($0) }, "\(code) \(key): \(text)")
            }
        }
    }

    /// Die gestiegenen Karten der Beispielsammlung passen nebeneinander und reichen bis zum Rand.
    func testMoversFillTheWidth() {
        let values: [Double] = [96, 42, 27], available: CGFloat = 353
        let largest = ValueHistoryChart.largest(values, available: available)
        XCTAssertGreaterThan(largest, 120)
        let widths = values.map { max(ValueSize.width($0, isCoin: false, highest: 96, largest: largest), ValueSize.column) }
        let gap = ValueHistoryChart.gap(values, largest: largest, available: available)
        XCTAssertGreaterThanOrEqual(gap, ValueSize.gap)
        XCTAssertEqual(widths.reduce(0, +) + 2 * gap, available, accuracy: 0.01)
    }

    /// Ein Stapel je Set, das größte zuerst; Münzen und Gratis-Auswertungen behalten ihren Platz, nie mehr als drei Stapel.
    func testPilesShowWhatTheCollectionIsMadeOf() throws {
        let analysis = try XCTUnwrap(ScreenshotSupport.demoAnalysis)
        func card(_ set: String, _ count: Int) -> CollectedCard {
            let card = CollectedCard(analysis: analysis, photo: nil)
            card.setName = set
            card.quantity = count
            return card
        }
        let cards = [card("Liga", 3), card("Solara", 2), card("Solara", 2), card("Nova", 1)]
        let all = CollectionPile.all(cards: cards, coins: [], free: 0)
        XCTAssertEqual(all.map(\.title), ["Solara", "Liga", "Nova"])
        XCTAssertEqual(all.map(\.count), [4, 3, 1])
        let tight = CollectionPile.all(cards: cards, coins: [], free: 2)
        XCTAssertEqual(tight.map(\.count), [4, 4, 2])
        XCTAssertEqual(tight.last?.kind, .free)
    }
}
