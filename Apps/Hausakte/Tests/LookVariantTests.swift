import SwiftUI
import UIKit
import XCTest
@testable import Hausakte

/// Neue Startseite (`LookVariant.bold`): der Schalter, die Reihenfolge des Stapels, der Streifen auf seinem Papier und die Papierkanten.
@MainActor
final class LookVariantTests: XCTestCase {
    private let today = Date(timeIntervalSince1970: 1_799_625_600)

    private func paper(_ title: String, _ folder: Folder, in days: Int? = nil, quote: String? = nil, kind: DocKind = .other) -> Doc {
        let deadline = days.map { count -> Deadline in
            var d = Deadline(kind: .expires, date: today.addingTimeInterval(Double(count) * 86_400), certainty: .manual)
            d.quote = quote
            return d
        }
        return Doc(title: title, kind: kind, folder: folder, pageCount: 1, pageTexts: ["x"], deadline: deadline)
    }

    private func plan(overdue: [Doc] = [], upcoming: [Doc] = [], others: [Doc] = []) -> FolderStackPlan {
        let all = others + overdue + upcoming
        return FolderStackPlan(overdue: overdue, upcoming: upcoming) { folder in all.filter { $0.folder == folder } }
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testResetForgetsTheLook() throws {
        let suite = "akte-test-look"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        Prefs.reset(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Reihenfolge

    func testFoldersFollowTheirDeadlines() {
        let result = plan(upcoming: [paper("Hausrat", .insurance, in: 35, quote: "zum 15.05."), paper("Garantie", .warranty, in: 67),
                                     paper("TÜV", .car, in: 109), paper("Pass", .ids, in: 316)],
                          others: [paper("Mietvertrag", .home), paper("Lohn", .work)])
        XCTAssertEqual(result.rows.map(\.folder), [.insurance, .warranty, .car, .ids, .home, .work, .health], "leere Mappe zuletzt")
        XCTAssertEqual(result.head?.title, "Hausrat")
        XCTAssertEqual(result.strip?.title, "Hausrat")
        XCTAssertEqual(result.more, 0)
        XCTAssertNil(result.rows.last?.paper)
    }

    /// Gleicher Tag: feste Reihenfolge der Mappen, bei jedem Aufruf dieselbe.
    func testSameDayKeepsTheFixedOrder() {
        let docs = [paper("A", .work, in: 10), paper("B", .car, in: 20), paper("C", .home, in: 20), paper("D", .ids, in: 20)]
        for _ in 0..<5 {
            XCTAssertEqual(plan(upcoming: docs).rows.map(\.folder), [.work, .ids, .home, .car, .insurance, .health, .warranty])
        }
    }

    func testOverdueLeadsAndStripStaysOnItsPaper() {
        let power = paper("Stromvertrag", .home, in: -4), old = paper("Haftpflicht", .insurance, in: -9)
        let contents = paper("Hausrat", .insurance, in: 35, quote: "zum 15.05.")
        let result = plan(overdue: [power, old, paper("Pass", .ids, in: -12)], upcoming: [contents], others: [paper("Mietvertrag", .home)])
        XCTAssertEqual(result.head?.id, power.id)
        XCTAssertEqual(result.more, 2)
        XCTAssertEqual(result.rows.prefix(3).map(\.folder), [.home, .ids, .insurance])
        XCTAssertEqual(result.rows.first?.paper?.id, power.id, "nicht das neueste, sondern das Papier der Frist")
        XCTAssertEqual(result.rows.first { $0.folder == .insurance }?.paper?.id, contents.id, "unter dem Streifen liegt sein Papier")
    }

    func testNoStripWithoutAFoundLine() {
        let result = plan(upcoming: [paper("Pass", .ids, in: 20), paper("Hausrat", .insurance, in: 35, quote: "zum 15.05.")])
        XCTAssertNil(result.strip, "Der Streifen gehört nur zur nächsten Frist")
    }

    func testStatusNamesPaperOrDeadline() throws {
        let power = paper("Stromvertrag, Lumera", .home, in: -4), contents = paper("Hausrat, Halvern", .insurance, in: 35, quote: "zum 15.05.")
        let pass = paper("Pass", .ids, in: 60)
        let result = plan(overdue: [power], upcoming: [contents, pass], others: [paper("Lohn", .work)])
        func status(_ folder: Folder) throws -> String {
            let row = try XCTUnwrap(result.rows.first { $0.folder == folder })
            return FolderStack.status(row, plan: result, today: today)
        }
        XCTAssertEqual(try status(.home), "Stromvertrag")
        XCTAssertTrue(try status(.insurance).hasPrefix("Hausrat "))
        XCTAssertFalse(try status(.insurance).contains("Halvern"))
        XCTAssertFalse(try status(.ids).contains("Pass "), "Das Papier liegt sichtbar daneben")
        XCTAssertEqual(try status(.work), T("me.papers", count: 1))
        XCTAssertEqual(try status(.health), T("folder.empty"))
    }

    // MARK: Zwei Daten, eine Frist

    /// Das große Datum und das Datum im Papier: Die Zeile dazwischen sagt, wie beide zusammengehören.
    func testOriginExplainsBothDates() throws {
        let found = try XCTUnwrap(DeadlineFinder.find(pages: ["Kündigungsfrist 3 Monate zum 15.05.2027"], now: today)?.deadline)
        XCTAssertEqual(found.reckoning?.result, found.date)
        XCTAssertEqual(found.origin, found.reckoning?.text)
        XCTAssertTrue(found.origin?.contains("2027") == true)
        // Unklar gelesen oder ein anderes Datum: nichts behaupten, nur die Zeile als Wortlaut kennzeichnen.
        var unclear = found
        unclear.certainty = .likely
        XCTAssertEqual(unclear.origin, T("found.label"))
        var moved = found
        moved.date = found.date.addingTimeInterval(20 * 86_400)
        XCTAssertEqual(moved.origin, T("found.label"))
        // Wörtlich im Papier, selbst eingetragen oder ohne Fundstelle: keine Zeile.
        XCTAssertNil(DeadlineFinder.find(pages: ["Gültig bis 14.04.2029"], now: today)?.deadline.origin)
        XCTAssertNil(Deadline(kind: .expires, date: today, certainty: .manual).origin)
        var lost = found
        lost.loseQuote()
        XCTAssertNil(lost.origin)
    }

    func testReckoningCountsEveryUnit() throws {
        func result(_ value: Int, _ unit: Reckoning.Unit, _ base: String, after: Bool) throws -> String {
            DayCode.string(try XCTUnwrap(Reckoning(value: value, unit: unit, base: base, isAfter: after).result))
        }
        XCTAssertEqual(try result(3, .month, "2027-05-15", after: false), "2027-02-15")
        XCTAssertEqual(try result(1, .month, "2027-03-31", after: false), "2027-02-28")
        XCTAssertEqual(try result(6, .week, "2027-03-31", after: false), "2027-02-17")
        XCTAssertEqual(try result(14, .day, "2027-01-10", after: false), "2026-12-27")
        XCTAssertEqual(try result(2, .year, "2025-03-19", after: true), "2027-03-19")
        XCTAssertNil(Reckoning(value: 1, unit: .day, base: "quatsch", isAfter: true).result)
    }

    /// Beide Gestaltungen: Abgelaufenes steht mit Tag und Knopf oben, in jeder Sprache und Schriftgröße innerhalb der Seite.
    func testOverdueHeadFitsThePage() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DocStore(root: root), nav = AppNav()
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for kind in [Deadline.Kind.contractEnd, .cancelBy] {
                let deadline = Deadline(kind: kind, date: today.addingTimeInterval(-4 * 86_400), certainty: .manual)
                let doc = Doc(title: "Stromvertrag", kind: .utility, folder: .home, pageCount: 1, pageTexts: ["x"], deadline: deadline)
                for size in [DynamicTypeSize.large, .accessibility2] {
                    let width = Typo.contentWidth
                    let view = OverdueHead(doc: doc, deadline: deadline, today: today, more: 1, onEdit: {})
                        .environment(store).environment(nav).environment(\.dynamicTypeSize, size)
                    let host = UIHostingController(rootView: view)
                    let fit = host.sizeThatFits(in: CGSize(width: width, height: 2_000))
                    XCTAssertLessThanOrEqual(fit.width, width + 1, "\(code) \(kind) \(size)")
                    XCTAssertGreaterThan(fit.height, 100, "\(code) \(kind) \(size)")
                }
            }
        }
    }

    func testColumnsFillThePage() {
        for page in [CGFloat(375), 390, 402, 440] {
            let left = FolderStackLayout.paperLeft(page: page), width = FolderStackLayout.paperWidth(page: page)
            XCTAssertEqual(left + width, page - 20, accuracy: 0.01)
            XCTAssertLessThan(20 + FolderStackLayout.wordsWidth(page: page), left)
        }
    }

    // MARK: Papierkante

    func testEveryDemoPaperHasABand() {
        for kind in DemoPaper.Kind.allCases {
            XCTAssertEqual(PaperBand.cut(DemoPaper.scan(kind))?.size, PaperBand.size, "\(kind)")
        }
        XCTAssertEqual(PaperBand.size.height / PaperBand.size.width, PaperBand.ratio, accuracy: 0.001)
        // Papier, Streifen und Überstand passen auf das Bild: Unter der Klammer geht dasselbe Papier weiter.
        XCTAssertGreaterThanOrEqual(220 * PaperBand.ratio, FolderStackLayout.step + 48 + FolderStackLayout.tail)
    }

    /// Titel ganz zu sehen, darunter keine halbe Zeile.
    func testWindowEndsBetweenLines() {
        let cols = 595, rows = 842
        var gray = [UInt8](repeating: 255, count: cols * rows)
        func fill(_ r: CGRect) {
            for y in Int(r.minY)..<Int(r.maxY) { for x in Int(r.minX)..<Int(r.maxX) { gray[y * cols + x] = 30 } }
        }
        let title = CGRect(x: 60, y: 60, width: 200, height: 25)
        fill(title)
        let lines = [CGRect(x: 60, y: 30, width: 90, height: 14), CGRect(x: 60, y: 110, width: 120, height: 9), CGRect(x: 60, y: 126, width: 300, height: 40)]
        lines.forEach(fill)
        let area = PaperBand.window(gray, cols: cols, rows: rows, title: title)
        XCTAssertTrue(area.contains(title), "\(area)")
        XCTAssertTrue(CGRect(x: 0, y: 0, width: cols, height: rows).contains(area), "\(area)")
        for line in lines {
            for edge in [area.minY, area.maxY] { XCTAssertFalse(edge > line.minY && edge < line.maxY, "\(edge) in \(line)") }
        }
        XCTAssertEqual(PaperBand.window([], cols: 0, rows: 0, title: title), .zero)
    }

    // MARK: Texte

    func testShortWordsNameTheNumber() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for count in [1, 2, 5] {
                XCTAssertTrue(T("days.ago", count: count).contains("\(count)"), code)
                XCTAssertTrue(T("archive.moreOverdue", count: count).hasPrefix("+\(count) "), code)
            }
        }
    }
}
