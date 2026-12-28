import PhotoCore
import SwiftUI
import XCTest
@testable import Lichtung

/// Gestaltung 28.12.2026: je Punkt eine Prüfung, die ohne die Änderung scheitert.
final class AchterDurchgangTests: XCTestCase {
    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
    }

    // MARK: E1 Leere Bereiche

    @MainActor func testEmptyAreaLeadsToAnAreaWithSomethingInIt() throws {
        for area in AreaKind.allCases {
            var report = DemoLibrary.report()
            switch area {
            case .series: report.series = []
            case .duplicates: report.duplicates = []
            case .oldScreenshots: report.oldScreenshots = []
            case .expired: report.expired = []
            case .videos: report.videos = []
            }
            let next = try XCTUnwrap(StartView.next(report, after: area), "\(area)")
            XCTAssertNotEqual(next.area, area)
            XCTAssertEqual(next.area, StartView.rows(report).first, "\(area): zuerst der größte")
            XCTAssertGreaterThan(report.bytes(next.area), 0, "\(area) führt zu einem Bereich ohne Betrag")
            XCTAssertEqual(next.title, T("start.review.\(next.area.rawValue)"))
            XCTAssertNotNil(StartView.size(next.area, report))
        }
        XCTAssertNil(StartView.next(LibraryReport(), after: .series), "Nirgends etwas: weiter zum Durchgang des Monats")
    }

    @MainActor func testEmptyAreaShowsTwoRowsOfPhotos() {
        let report = DemoLibrary.report()
        XCTAssertEqual(StartView.newest(report, without: [], most: 8).count, 8)
        XCTAssertFalse(StartView.newest(report, without: [], most: 8).contains(where: \.isVideo))
    }

    // MARK: E2 Start

    @MainActor func testSelectedPartIsTallerAndNoneIsWhenNothingIsSelected() {
        XCTAssertEqual(SpaceBand.partHeight(1, selected: 1, of: 26), 26)
        XCTAssertEqual(SpaceBand.partHeight(0, selected: 1, of: 26), 18)
        XCTAssertEqual(SpaceBand.partHeight(0, selected: nil, of: 26), 26)
    }

    @MainActor func testEveryAreaKeepsItsOwnColor() {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let tones = [AreaKind.series, .duplicates, .oldScreenshots, .expired].map { UIColor(LStyle.tone($0)).resolvedColor(with: light) }
        XCTAssertEqual(Set(tones).count, 4, "Jeder Bereich hat seinen eigenen Ton, unabhängig vom Rang")
    }

    @MainActor func testSmallPhoneGetsTheLowPicture() {
        XCTAssertEqual(StartView.pictureHeight(large: false, screen: 667), 72)
        XCTAssertEqual(StartView.pictureHeight(large: false, screen: 852), 132)
        XCTAssertEqual(StartView.pictureHeight(large: true, screen: 667), 150)
    }

    // MARK: E3 Begrüßung und große Videos

    @MainActor func testSmallPhoneGetsTheShortBoardingPass() {
        XCTAssertTrue(BoardingStub.fits(84))
        XCTAssertFalse(BoardingStub.fits(120))
    }

    /// Kacheln für 353 Punkte dürfen eine Seite mit 335 nicht breiter machen.
    @MainActor func testWideTilesDoNotWidenThePage() {
        let field = FixedField(height: 100) { Color.red.frame(width: 353, height: 100) }
        let host = UIHostingController(rootView: field)
        XCTAssertEqual(host.sizeThatFits(in: CGSize(width: 335, height: 600)).width, 335, accuracy: 0.5)
    }

    // MARK: E4 Alte Screenshots

    func testOldScreenshotLinesInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let picked = String(format: try text("old.picked", language), 2, 212)
            XCTAssertTrue(picked.contains("2") && picked.contains("212"), language)
            XCTAssertLessThanOrEqual(picked.count, 26, "\(language): passt nicht neben den Befehl")
            XCTAssertLessThanOrEqual(String(format: try text("old.unreadShort", language), 71).count, 30, language)
            XCTAssertNotEqual(try text("old.readNow", language), "old.readNow")
            XCTAssertNotEqual(try text("old.empty", language), "old.empty")
        }
    }

    // MARK: E5 Bezahlseite

    @MainActor func testSmallPhoneLeavesOutOnlyThePictures() {
        XCTAssertFalse(SaldoPaywall.showsPictures(screen: 667))
        XCTAssertTrue(SaldoPaywall.showsPictures(screen: 844))
        XCTAssertEqual(SaldoPaywall.planHeight(screen: 667), 60)
        XCTAssertEqual(SaldoPaywall.planHeight(screen: 844), 66)
    }

    // MARK: E6 Serien und „i“

    @MainActor func testKeptStrokeComesFirstInTheList() {
        for series in DemoLibrary.report().series {
            let marks = series.keptFirst
            XCTAssertEqual(marks.count, series.strokes.count)
            XCTAssertEqual(marks.first, .stays, series.id)
            let stays = marks.filter { $0 == .stays }.count
            XCTAssertTrue(marks.prefix(stays).allSatisfy { $0 == .stays }, series.id)
        }
    }

    func testInfoIsShortInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let note = try text("start.saldo.note", language)
            XCTAssertLessThanOrEqual(note.filter { ".!?".contains($0) }.count, 3, language)
            for gone in ["band.note", "start.pull", "series.strokes", "old.readMore"] {
                XCTAssertEqual(try text(gone, language), gone, language)
            }
        }
    }

    // MARK: Fotos

    @MainActor func testPhotoWaitsForTheViewItIsAbout() {
        func goal(_ arguments: [String: String]) -> ShotCurtain.Goal? { ShotCurtain.goal { arguments.merging(["shotStage": "2"]) { a, _ in a }[$0] } }
        XCTAssertEqual(goal(["shotBalance": "YES"]), .balance)
        XCTAssertEqual(goal(["shotBalance": "YES", "shotDialog": "help"]), .dialog)
        XCTAssertEqual(goal(["startTab": "duplicates", "shotBottom": "YES"]), .bottom)
        XCTAssertEqual(goal(["startTab": "pass"]), .page("pass"))
        XCTAssertEqual(goal(["startTab": "pass", "shotWipe": "YES"]), .dialog)
        XCTAssertEqual(goal(["startTab": "old"]), .page("old"))
        XCTAssertEqual(goal(["shotPart": "YES"]), .limit)
        XCTAssertNil(goal([:]))
        XCTAssertNil(goal(["showPaywall": "YES", "shotBottom": "YES"]))
        XCTAssertNil(ShotCurtain.goal { ["startTab": "pass"][$0] }, "Ohne Foto-Lauf gibt es keinen Vorhang")
    }
}
