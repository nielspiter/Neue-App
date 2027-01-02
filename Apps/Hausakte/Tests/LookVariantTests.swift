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
            for kind in Deadline.Kind.allCases {
                let deadline = Deadline(kind: kind, date: today.addingTimeInterval(-4 * 86_400), certainty: .manual)
                let doc = Doc(title: "Stromvertrag", kind: .utility, folder: .home, pageCount: 1, pageTexts: ["x"], deadline: deadline)
                for size in [DynamicTypeSize.large, .accessibility2] {
                    let width = Typo.contentWidth
                    for isCalm in [false, true] {
                        let view = OverdueHead(doc: doc, deadline: deadline, today: today, more: 1, isCalm: isCalm, onEdit: {})
                            .environment(store).environment(nav).environment(\.dynamicTypeSize, size)
                        let host = UIHostingController(rootView: view)
                        let fit = host.sizeThatFits(in: CGSize(width: width, height: 2_000))
                        XCTAssertLessThanOrEqual(fit.width, width + 1, "\(code) \(kind) \(size) \(isCalm)")
                        XCTAssertGreaterThan(fit.height, 100, "\(code) \(kind) \(size) \(isCalm)")
                    }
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

    /// Jeder Bogen und jede Karte im selben Maßstab, ganz auf der Seite, im Verhältnis der Kachel.
    func testEveryTileHasTheSameScale() throws {
        for kind in DemoPaper.Kind.allCases {
            let cg = try XCTUnwrap(DemoPaper.scan(kind).cgImage)
            let gray = try XCTUnwrap(PaperHead.measured(cg))
            let area = TileFace.crop(gray.values, cols: gray.cols, rows: gray.rows)
            // Eine Karte ist ganz zu sehen, ein Bogen näher, damit sein Titel zu lesen ist.
            let isCard: Bool = PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows) != nil
            let share: CGFloat = isCard ? PaperHead.share : PaperHead.share * TileFace.zoom
            XCTAssertEqual(area.width, CGFloat(gray.cols) * share, accuracy: CGFloat(gray.cols) * 0.06, "\(kind)")
            XCTAssertEqual(area.height / area.width, TileFace.ratio, accuracy: 0.01, "\(kind)")
            XCTAssertGreaterThanOrEqual(area.minX, 0, "\(kind)")
            XCTAssertGreaterThanOrEqual(area.minY, 0, "\(kind)")
            XCTAssertLessThanOrEqual(area.maxX, CGFloat(gray.cols), "\(kind)")
            XCTAssertLessThanOrEqual(area.maxY, CGFloat(gray.rows), "\(kind)")
            let end = TileFace.bottom(gray.values, cols: gray.cols, area: area)
            XCTAssertGreaterThan(end - area.minY, area.height * 0.8, "gefüllt, nicht halb leer: \(kind)")
            XCTAssertLessThanOrEqual(end, area.maxY, "\(kind)")
        }
        XCTAssertEqual(TileFace.crop([], cols: 0, rows: 0), .zero)
    }

    /// Ausweise: Die ganze Aufschrift und der größte Teil des Passfotos sind im Ausschnitt, der leere Bogen nicht.
    func testCardShowsItsHeadingAndThePhoto() throws {
        for kind in [DemoPaper.Kind.idCard, .passport] {
            let cg = try XCTUnwrap(DemoPaper.scan(kind).cgImage)
            let gray = try XCTUnwrap(PaperHead.measured(cg))
            let card = try XCTUnwrap(PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows))
            let photo = try XCTUnwrap(PaperFeature.photo(gray.values, cols: gray.cols, card: card))
            let heading = try XCTUnwrap(PaperFeature.heading(gray.values, cols: gray.cols, card: card, photo: photo))
            XCTAssertLessThan(heading.maxY, photo.minY, "\(kind)")
            XCTAssertEqual(heading.minX, photo.minX, accuracy: 12, "\(kind)")
            XCTAssertLessThan(heading.maxX, card.midX + card.width * 0.2, "ohne den Zusatz rechts")
            let area = TileFace.crop(gray.values, cols: gray.cols, rows: gray.rows)
            XCTAssertTrue(area.contains(heading), "\(kind)")
            XCTAssertTrue(card.contains(area), "ohne den leeren Bogen: \(kind)")
            XCTAssertGreaterThan(area.intersection(photo).height, photo.height * 0.7, "\(kind)")
        }
    }

    /// Unten endet der Ausschnitt zwischen zwei Zeilen; ohne Lücke am Rand selbst.
    func testTileNeverCutsThroughALine() {
        let cols = 200, rows = 200
        var gray = [UInt8](repeating: 255, count: cols * rows)
        func fill(_ r: CGRect) {
            for y in Int(r.minY)..<Int(r.maxY) { for x in Int(r.minX)..<Int(r.maxX) { gray[y * cols + x] = 30 } }
        }
        let area = CGRect(x: 0, y: 0, width: 200, height: 84)
        fill(CGRect(x: 20, y: 78, width: 100, height: 12))
        XCTAssertEqual(TileFace.bottom(gray, cols: cols, area: area), 77)
        fill(CGRect(x: 20, y: 40, width: 100, height: 60))
        XCTAssertEqual(TileFace.bottom(gray, cols: cols, area: area), 84)
    }

    /// Ausweise: Neben dem Passfoto endet die Schrift mit einer ganzen Angabe, nicht mitten im Datum.
    func testTextBesideThePhotoIsNeverCut() throws {
        for kind in [DemoPaper.Kind.idCard, .passport] {
            let page: UIImage = DemoPaper.scan(kind)
            let gray = try XCTUnwrap(PaperHead.measured(try XCTUnwrap(page.cgImage)))
            let area = TileFace.crop(gray.values, cols: gray.cols, rows: gray.rows)
            let blank = try XCTUnwrap(TileFace.blank(gray.values, cols: gray.cols, rows: gray.rows, area: area), "\(kind)")
            XCTAssertEqual(blank.maxY, area.maxY, accuracy: 0.5, "\(kind)")
            XCTAssertLessThanOrEqual(blank.height, area.height * 0.2 + 1, "\(kind)")
            let tile = try XCTUnwrap(TileFace.cut(page)?.cgImage)
            let drawn = try XCTUnwrap(PaperHead.measured(tile))
            let from = Int(CGFloat(drawn.cols) * 0.36), to = Int(CGFloat(drawn.cols) * 0.97)
            for row in (drawn.rows - 6)..<drawn.rows {
                let line = drawn.values[(row * drawn.cols + from)..<(row * drawn.cols + to)]
                let low = Int(try XCTUnwrap(line.min())), high = Int(try XCTUnwrap(line.max()))
                XCTAssertLessThan(high - low, 48, "\(kind), Zeile \(row)")
            }
        }
        let empty = [UInt8](repeating: 255, count: 200 * 300)
        XCTAssertNil(TileFace.blank(empty, cols: 200, rows: 300, area: CGRect(x: 0, y: 0, width: 200, height: 84)), "kein Passfoto")
    }

    /// Fahrzeugschein: Der Ausschnitt beginnt in jeder Sprache an der Ecke der Karte, nicht auf dem leeren Bogen darüber.
    func testCardWithoutPhotoBeginsAtItsCorner() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let cg = try XCTUnwrap(DemoPaper.scan(.registration).cgImage)
            let gray = try XCTUnwrap(PaperHead.measured(cg))
            let card = try XCTUnwrap(PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows), code)
            let area = TileFace.crop(gray.values, cols: gray.cols, rows: gray.rows)
            XCTAssertTrue(card.contains(area), code)
            XCTAssertEqual(area.minY, card.minY, accuracy: 10, code)
            XCTAssertTrue(area.contains(CGRect(x: 36, y: 232, width: 158, height: 30)), "ganze Aufschrift, " + code)
        }
    }

    // MARK: Abgelaufen und fehlend

    /// Unter dem roten Datum steht je Art, was zu klären ist; fehlende Fristen sagen, was zu tun ist.
    func testOverdueAndMissingSayWhatToDo() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let questions: [String] = Deadline.Kind.allCases.map(\.overdueQuestion)
            XCTAssertEqual(Set(questions).count, Deadline.Kind.allCases.count, code)
            for question in questions { XCTAssertTrue(question.contains("?"), "\(code): \(question)") }
            // Der Knopf beantwortet die Frage: „Ja, erledigt“; nur die Kündigung nennt sich selbst.
            for kind in Deadline.Kind.allCases {
                XCTAssertEqual(kind.overdueAnswer, kind == .cancelBy ? kind.doneButton : T("overdue.yes"), code)
            }
            let doc = Doc(title: DocKind.carInsurance.title, kind: .carInsurance, folder: .car, pageCount: 1, pageTexts: ["x"])
            XCTAssertTrue(MissingLine.action([doc]).hasPrefix(MissingLine.short(doc.shortTitle)), code)
            XCTAssertNotEqual(MissingLine.action([doc]), MissingLine.text([doc]), code)
        }
    }

    /// Die Rechnung unter dem großen Datum schreibt den Monat aus wie das Datum selbst.
    func testReckoningUsesTheSameDateFormat() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let found = try XCTUnwrap(DeadlineFinder.find(pages: ["Kündigungsfrist 3 Monate zum 15.05.2027"], now: today)?.deadline)
        let text = try XCTUnwrap(found.plainExplanation(from: today))
        XCTAssertTrue(text.contains("15.\u{00A0}Mai"), text)
        XCTAssertFalse(text.contains("15.05."), text)
        var unclear = found
        unclear.certainty = .likely
        XCTAssertNil(unclear.plainExplanation(from: today))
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

    /// Unter einer abgelaufenen Frist steht höchstens eine Zeile. Was davon abgelaufen ist, steht für sich und zuerst.
    func testOtherDeadlinesAreOneLine() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let deadline = Deadline(kind: .cancelBy, date: today.addingTimeInterval(35 * 86_400), certainty: .manual)
        let doc = Doc(title: "Hausrat", kind: .contents, folder: .insurance, pageCount: 1, pageTexts: ["x"], deadline: deadline)
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let mixed = OtherDeadlines.words(overdue: 1, others: 5)
            XCTAssertTrue(mixed.late.contains("1"), code)
            XCTAssertTrue(mixed.rest.contains("5"), code)
            XCTAssertEqual(OtherDeadlines.words(overdue: 0, others: 3).late, "", code)
            XCTAssertTrue(OtherDeadlines.words(overdue: 0, others: 3).rest.contains("3"), code)
            XCTAssertTrue(OtherDeadlines.words(overdue: 2, others: 0).late.contains("2"), code)
            XCTAssertEqual(OtherDeadlines.words(overdue: 2, others: 0).rest, "", code)
            for overdue in [0, 1] {
                let view = OtherDeadlines(overdue: overdue, upcoming: [doc, doc], missing: [doc], today: today)
                    .environment(AppNav()).environment(\.dynamicTypeSize, .large)
                let fit = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: Typo.contentWidth, height: 2_000))
                XCTAssertLessThanOrEqual(fit.width, Typo.contentWidth + 1, code)
                XCTAssertLessThanOrEqual(fit.height, 52, code)
            }
        }
    }

    /// Auf 375 x 667 bleiben unter Abgelaufenem zwei Reihen Mappen ganz über der Leiste.
    func testOverdueHeadLeavesRoomForFourFolders() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("akte-test-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let deadline = Deadline(kind: .contractEnd, date: today.addingTimeInterval(-4 * 86_400), certainty: .manual)
        let doc = Doc(title: "Stromvertrag", kind: .utility, folder: .home, pageCount: 1, pageTexts: ["x"], deadline: deadline)
        let view = OverdueHead(doc: doc, deadline: deadline, today: today, more: 0, isCalm: true, onEdit: {})
            .environment(DocStore(root: root)).environment(AppNav()).environment(\.dynamicTypeSize, .large)
        let fit = UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 335, height: 2_000))
        // Kopf und Suche 121, Abstände 10 + 8 + 10, die eine Zeile 45, zwei Reihen Mappen 246, die Leiste beginnt bei 604.
        XCTAssertLessThanOrEqual(fit.height, 604 - 121 - 28 - 45 - 246)
    }

    // MARK: Texte

    func testShortWordsNameTheNumber() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            XCTAssertNotEqual(T("overdue.notYet"), "overdue.notYet", code)
            for count in [1, 2, 5] {
                XCTAssertTrue(T("days.ago", count: count).contains("\(count)"), code)
                XCTAssertTrue(T("archive.moreOverdue", count: count).hasPrefix("+\(count) "), code)
                XCTAssertTrue(T("archive.stillOverdue", count: count).contains("\(count)"), code)
            }
        }
    }
}
