import SwiftUI
import UIKit
import XCTest
@testable import Hausakte

/// Neue Startseite (`LookVariant.bold`): der Schalter, die Rechnung unter dem Datum, die Zeile für Fehlendes und die Bilder der Mappen.
@MainActor
final class LookVariantTests: XCTestCase {
    private let today = Date(timeIntervalSince1970: 1_799_625_600)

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

    // MARK: Zwei Daten, eine Frist

    /// Das große Datum und das Datum im Papier: Die Zeile dazwischen sagt, wie beide zusammengehören.
    func testOriginExplainsBothDates() throws {
        let found = try XCTUnwrap(DeadlineFinder.find(pages: ["Kündigungsfrist 3 Monate zum 15.05.2027"], now: today)?.deadline)
        XCTAssertEqual(found.reckoning?.result, found.date)
        XCTAssertEqual(found.origin, found.reckoning?.text)
        XCTAssertEqual(found.explanation, found.reckoning?.text)
        XCTAssertTrue(found.origin?.contains("2027") == true)
        // Unklar gelesen oder ein anderes Datum: nichts behaupten, nur die Zeile als Wortlaut kennzeichnen.
        var unclear = found
        unclear.certainty = .likely
        XCTAssertEqual(unclear.origin, T("found.label"))
        XCTAssertNil(unclear.explanation, "Ohne die Zeile aus dem Papier stünde „Im Papier:“ allein da")
        var moved = found
        moved.date = found.date.addingTimeInterval(20 * 86_400)
        XCTAssertEqual(moved.origin, T("found.label"))
        XCTAssertNil(moved.explanation)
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

    /// Die Zeile für Fehlendes bleibt in jeder Sprache in der Seite und gut zu treffen.
    func testOpenPointFitsThePage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let doc = Doc(title: DocKind.carInsurance.title, kind: .carInsurance, folder: .car, pageCount: 1, pageTexts: ["x"])
            for missing in [[doc], [doc, doc]] {
                let host = UIHostingController(rootView: OpenPoint(missing: missing, onTap: {}))
                let fit = host.sizeThatFits(in: CGSize(width: Typo.contentWidth, height: 2_000))
                XCTAssertLessThanOrEqual(fit.width, Typo.contentWidth + 1, code)
                XCTAssertGreaterThanOrEqual(fit.height, 44, code)
            }
        }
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

    // MARK: Bilder der Mappen

    func testEveryDemoPaperHasATile() {
        for kind in DemoPaper.Kind.allCases {
            XCTAssertEqual(TileFace.cut(DemoPaper.scan(kind))?.size, TileFace.size, "\(kind)")
        }
        XCTAssertEqual(TileFace.size.height / TileFace.size.width, TileFace.ratio, accuracy: 0.001)
        XCTAssertLessThan(TileFace.ratio, PaperHead.ratio, "flacher als bisher, damit mehr Mappen auf die Seite passen")
    }

    /// Ausweise: Die Aufschrift über dem Foto wird gefunden, das Foto nimmt höchstens ein Viertel der Breite ein.
    func testCardShowsItsHeadingBesideASmallPhoto() throws {
        for kind in [DemoPaper.Kind.idCard, .passport] {
            let cg = try XCTUnwrap(DemoPaper.scan(kind).cgImage)
            let gray = try XCTUnwrap(PaperHead.measured(cg))
            let card = try XCTUnwrap(PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows))
            let photo = try XCTUnwrap(PaperFeature.photo(gray.values, cols: gray.cols, card: card))
            let heading = try XCTUnwrap(PaperFeature.heading(gray.values, cols: gray.cols, card: card, photo: photo))
            XCTAssertLessThan(heading.maxY, photo.minY, "\(kind)")
            XCTAssertEqual(heading.minX, photo.minX, accuracy: 12, "\(kind)")
            XCTAssertLessThan(heading.maxX, card.midX + card.width * 0.2, "ohne den Zusatz rechts")
            XCTAssertLessThan(photo.width * TileFace.photoHeight / photo.height, TileFace.size.width * 0.25, "\(kind)")
        }
    }

    /// Ein Titel steht allein: Luft nur dort, wo keine Nachbarzeile steht.
    func testTitleStandsAlone() {
        let cols = 595, rows = 842
        var gray = [UInt8](repeating: 255, count: cols * rows)
        func fill(_ r: CGRect) {
            for y in Int(r.minY)..<Int(r.maxY) { for x in Int(r.minX)..<Int(r.maxX) { gray[y * cols + x] = 30 } }
        }
        let title = CGRect(x: 60, y: 60, width: 200, height: 25)
        fill(title)
        fill(CGRect(x: 60, y: 87, width: 120, height: 9))
        XCTAssertEqual(TileFace.clear(gray, cols: cols, rows: rows, around: title), CGRect(x: 56, y: 56, width: 208, height: 31))
        XCTAssertEqual(TileFace.clear([], cols: 0, rows: 0, around: title), .zero)
    }

    /// Fahrzeugschein: nur die Aufschrift, in jeder Sprache ohne Rahmen, zweite Spalte und Kleintext.
    func testCardWithoutPhotoShowsOnlyItsHeading() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let cg = try XCTUnwrap(DemoPaper.scan(.registration).cgImage)
            let gray = try XCTUnwrap(PaperHead.measured(cg))
            let card = try XCTUnwrap(PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows), code)
            let corner = TileFace.cardArea(gray.values, cols: gray.cols, rows: gray.rows, card: card)
            let found = try XCTUnwrap(TileFace.cardHeading(gray.values, cols: gray.cols, area: corner), code)
            XCTAssertEqual(found.minX, 36, accuracy: 5, code)
            XCTAssertGreaterThan(found.minY, 226, code)
            XCTAssertLessThan(found.maxX, 200, code)
            XCTAssertLessThan(found.maxY, 275, code)
            if DemoWords.text("registration").contains("\n") { XCTAssertGreaterThan(found.height, 18, "beide Zeilen, " + code) }
        }
        XCTAssertNil(TileFace.cardHeading([], cols: 0, area: .zero))
    }

    // MARK: Beispiel-Akte am Tag des Geräts

    /// An jedem Tag bleibt die Hausratversicherung die nächste Frist, rund fünf Wochen entfernt; abgelaufen ist, was vor vier Tagen endete.
    func testDemoDeadlinesFollowTheDay() throws {
        let calendar = Calendar.current
        let base = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 11)))
        XCTAssertEqual(AppClock.shift(to: base), 0)
        XCTAssertEqual(AppClock.demoShift, 0, "ohne Beispiel-Akte bleiben die Papiere, wie sie sind")
        for days in [-10, 0, 21, 48, 170, 400] {
            let now = try XCTUnwrap(calendar.date(byAdding: .day, value: days, to: base))
            XCTAssertEqual(AppClock.shift(to: now), days)
            let quote = try XCTUnwrap(DemoPaper.quote(.contents, shift: days))
            let next = try XCTUnwrap(DeadlineFinder.find(pages: [quote], now: now)?.deadline, quote)
            XCTAssertEqual(next.kind, .cancelBy, quote)
            XCTAssertTrue((30...37).contains(daysUntil(next.date, from: now)), quote)
            for paper in [DemoPaper.Kind.idCard, .passport, .registration, .receipt] {
                let line = try XCTUnwrap(DemoPaper.quote(paper, shift: days))
                let date = try XCTUnwrap(DeadlineFinder.find(pages: [line], now: now)?.date, line)
                XCTAssertGreaterThan(daysUntil(date, from: now), 37, line)
            }
        }
    }

    /// Neben dem großen Abgelaufenen ist die nächste Frist nur eine Zeile.
    func testNextDeadlineIsOneLineBelowTheOverdueOne() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let deadline = Deadline(kind: .cancelBy, date: today.addingTimeInterval(35 * 86_400), certainty: .manual)
        let doc = Doc(title: "Hausrat", kind: .contents, folder: .insurance, pageCount: 1, pageTexts: ["x"], deadline: deadline)
        let view = NextLine(doc: doc, today: today, onEdit: {})
            .environment(DocStore(root: root)).environment(AppNav()).environment(\.dynamicTypeSize, .large)
        let fit = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: Typo.contentWidth, height: 2_000))
        XCTAssertLessThanOrEqual(fit.width, Typo.contentWidth + 1)
        XCTAssertEqual(fit.height, 44, accuracy: 1)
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
