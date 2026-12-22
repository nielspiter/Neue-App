import XCTest
@testable import Bauchgefuehl

/// Fassung 2 (Leitbild Pregnancy+): Wochen, Wehen, Sprachen.
final class SchwangerschaftTests: XCTestCase {
    func testWeekTableIsComplete() throws {
        XCTAssertEqual(WeekInfo.all.map(\.week), Array(WeekInfo.first...WeekInfo.last))
        // Länge und Gewicht wachsen nie rückwärts, auch nicht beim Wechsel der Messart in Woche 14.
        XCTAssertNil(WeekInfo.info(for: 5).lengthCm, "vor Woche 6 gibt es keine gültige Formel")
        for (a, b) in zip(WeekInfo.all, WeekInfo.all.dropFirst()) where a.week >= 6 {
            XCTAssertLessThanOrEqual(try XCTUnwrap(a.lengthCm), try XCTUnwrap(b.lengthCm), "Woche \(b.week)")
            XCTAssertLessThanOrEqual(a.weightG ?? 0, try XCTUnwrap(b.isByWeight ? b.weightG : 0), "Woche \(b.week)")
        }
        XCTAssertEqual(WeekInfo.info(for: 1).week, 4)
        XCTAssertEqual(WeekInfo.info(for: 50).week, 42)
    }

    func testEveryWeekHasTextsInEveryLanguage() throws {
        for code in AppLanguage.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path))
            for info in WeekInfo.all {
                for part in ["baby", "you", "tip"] {
                    let key = "wk.\(info.week).\(part)"
                    XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(code) \(key)")
                }
                let size = "size.\(info.sizeKey)"
                XCTAssertNotEqual(bundle.localizedString(forKey: size, value: nil, table: nil), size, "\(code) \(size)")
            }
        }
    }

    private func contraction(minutesAgo: Double, seconds: Double, now: Date) -> Contraction {
        let start = now.addingTimeInterval(-minutesAgo * 60)
        return Contraction(start: start, end: start.addingTimeInterval(seconds))
    }

    func testFiveOneOneRule() {
        let now = Date()
        // 13 Wehen alle 5 Minuten über 60 Minuten, je 70 Sekunden: Hinweis zum Anrufen.
        let regular = stride(from: 60.0, through: 0.0, by: -5.0).map { contraction(minutesAgo: $0 + 1.5, seconds: 70, now: now) }
        XCTAssertTrue(ContractionMath.suggestsCalling(regular, now: now))
        // Zu kurz (40 Sekunden): kein Hinweis.
        let short = stride(from: 60.0, through: 0.0, by: -5.0).map { contraction(minutesAgo: $0 + 1.5, seconds: 40, now: now) }
        XCTAssertFalse(ContractionMath.suggestsCalling(short, now: now))
        // Erst seit 20 Minuten: kein Hinweis.
        let recent = stride(from: 20.0, through: 0.0, by: -4.0).map { contraction(minutesAgo: $0 + 1, seconds: 70, now: now) }
        XCTAssertFalse(ContractionMath.suggestsCalling(recent, now: now))
    }

    func testIntervalAndAverages() {
        let now = Date()
        let items = [contraction(minutesAgo: 10, seconds: 60, now: now), contraction(minutesAgo: 4, seconds: 50, now: now)]
        let sorted = items.sorted { $0.start > $1.start }
        XCTAssertEqual(ContractionMath.interval(sorted, at: 0) ?? 0, 360, accuracy: 0.5)
        XCTAssertNil(ContractionMath.interval(sorted, at: 1))
        XCTAssertEqual(ContractionMath.averageDuration(items) ?? 0, 55, accuracy: 0.5)
    }

    func testDurationText() {
        XCTAssertEqual(DurationText.clock(65), "1:05")
        XCTAssertEqual(DurationText.clock(3725), "1:02:05")
    }

    func testLanguageChoice() {
        let defaults = UserDefaults.standard
        let old = defaults.string(forKey: AppLanguage.storageKey)
        defer { defaults.set(old, forKey: AppLanguage.storageKey) }
        defaults.set("pl", forKey: AppLanguage.storageKey)
        XCTAssertEqual(AppLanguage.code, "pl")
        XCTAssertEqual(T("tab.week"), Bundle(path: Bundle.main.path(forResource: "pl", ofType: "lproj")!)!.localizedString(forKey: "tab.week", value: nil, table: nil))
        defaults.set("system", forKey: AppLanguage.storageKey)
        XCTAssertTrue(AppLanguage.supported.contains(AppLanguage.code))
    }
}
