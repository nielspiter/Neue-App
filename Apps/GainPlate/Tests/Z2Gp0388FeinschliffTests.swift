import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0388 (30.12.2026): Zustimmungsseite gegliedert, nie die Bezahlseite des Kerns, Listen frei vom Fotoknopf, fremder Kalender.
@MainActor
final class Z2Gp0388FeinschliffTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func table(_ language: String) throws -> [String: String] {
        let url = root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
    }

    // MARK: Zustimmung

    /// Nur gegliedert: jeder Satz genau einmal, in derselben Reihenfolge, nichts dazu und nichts weg.
    func testConsentPageKeepsEverySentence() {
        let full: [ConsentGuide.Section] = Z2ConsentGuide.sections(service: "OpenAI")
        let page: [ConsentGuide.Section] = Z2ConsentGuide.pageSections(service: "OpenAI")
        XCTAssertEqual(page.flatMap(\.items), full.flatMap(\.items))
        XCTAssertEqual(page.count, 10)
        XCTAssertLessThanOrEqual(page.map(\.items.count).max() ?? 0, 3, "höchstens drei Absätze unter einem Titel")
        for section in page { XCTAssertFalse(section.title.contains("gp3") || section.title.contains("%@"), section.title) }
    }

    func testConsentTitlesExistInEveryLanguage() throws {
        for language in AppLanguage.supported {
            let words: [String: String] = try table(language)
            for key in ["photo", "text", "tech", "service", "diary"] {
                XCTAssertFalse((words["gp388.consent.\(key).h"] ?? "").isEmpty, "\(language) \(key)")
            }
            XCTAssertTrue(words["gp388.consent.service.h"]?.contains("%@") ?? false, language)
        }
    }

    // MARK: Bezahlseite

    /// Den Zugang prüft die App vor der Kamera. Der Kern darf im Foto-Ablauf nie seine eigene Bezahlseite zeigen.
    func testPhotoFlowNeverShowsTheCorePaywall() {
        XCTAssertTrue(Recipe.scanConfig().isFreeOfCharge)
        XCTAssertTrue(OwnFoodPhoto.scanConfig().isFreeOfCharge)
        for mode in PhotoMode.allCases { XCTAssertTrue(Recipe.scanConfig(mode: mode).isFreeOfCharge, mode.rawValue) }
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: false, usedToday: 0), .premiumNeeded, "ohne Abo weiter keine Kamera")
    }

    // MARK: Listen

    func testRowNearTheCameraButtonIsWhollyThereOrGone() {
        func shown(_ bottom: CGFloat, height: CGFloat = 50) -> Double {
            Z2RowClear.opacity(bottom: bottom, height: height, inset: 14, barTop: 700, fade: 32)
        }
        XCTAssertEqual(shown(682), 1, "Text endet genau über dem Auslauf")
        XCTAssertEqual(shown(683), 0.5, accuracy: 0.001, "nur auf kurzem Weg halb zu sehen")
        XCTAssertEqual(shown(686), 0)
        XCTAssertEqual(shown(690), 0)
        XCTAssertEqual(shown(740), 0)
        XCTAssertEqual(shown(740, height: 200), 1, "hohe Karten laufen wie bisher aus")
        XCTAssertEqual(Z2RowClear.opacity(bottom: 740, height: 50, inset: 14, barTop: 0, fade: 32), 1, "ohne Maß nichts verstecken")
        XCTAssertGreaterThan(Z2BottomRoom.height, 48, "die letzte Zeile steht über dem ganzen Auslauf")
    }

    /// Was als geplant dasteht, wird darunter nicht noch einmal zum Eintragen angeboten.
    func testPlannedMealIsNotSuggestedAgain() throws {
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("plannedNames: isStage2 ? plannedToday.map(\\.item.name) : []"))
        let quick = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2TodayQuick.swift"), encoding: .utf8)
        XCTAssertTrue(quick.contains("todayNames: dayMeals.map(\\.name) + plannedNames"))
    }

    // MARK: Fremder Kalender

    /// 17. Dezember 2026, 12 Uhr UTC.
    private let noon = Date(timeIntervalSince1970: 1_797_508_800)

    private func saudi(_ firstWeekday: Int = 1) throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.locale = Locale(identifier: "de_SA")
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    func testDaysCountInTheGregorianCalendar() throws {
        let own: Calendar = Calendar.app(device: try saudi(7))
        XCTAssertEqual(own.identifier, .gregorian)
        XCTAssertEqual(own.timeZone.identifier, "Asia/Riyadh")
        XCTAssertEqual(own.firstWeekday, 7, "der erste Wochentag bleibt")
        let parts: DateComponents = own.dateComponents([.year, .month, .day], from: noon)
        XCTAssertEqual(parts.year, 2026)
        XCTAssertEqual(parts.month, 12)
        XCTAssertEqual(parts.day, 17)
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.firstWeekday = 2
        XCTAssertEqual(Calendar.app(device: gregorian), gregorian, "sonst ändert sich nichts")
        XCTAssertEqual(WatchDays.calendar.identifier, .gregorian)
    }

    func testDatesReadGregorianInSaudiArabia() throws {
        let device: Calendar = try saudi()
        let months: [String: String] = ["de_SA": "Dezember", "en_SA": "December", "fr_SA": "décembre"]
        for (region, month) in months {
            let style: Date.FormatStyle = Date.FormatStyle(locale: Locale(identifier: region)).day().month(.wide).year()
            let text: String = noon.shown(style, device: device)
            for part in [month, "17", "2026"] { XCTAssertTrue(text.contains(part), "\(region): \(text)") }
        }
    }

    func testExportsWriteGregorianDays() throws {
        let own: Calendar = Calendar.app(device: try saudi())
        XCTAssertEqual(FullExport.dayString(noon, calendar: own), "2026-12-17")
        let csv: String = DiaryExport.daily(meals: [], weights: [WeightEntry(date: noon, kg: 70)], calendar: own).csv
        XCTAssertTrue(csv.contains("2026-12-17"), csv)
        XCTAssertFalse(csv.contains("1448"), csv)
    }

    /// Neue Stellen nehmen `Calendar.app` und `shown(…)`, nie wieder den Kalender des Geräts.
    func testNoSourceUsesTheDeviceCalendar() throws {
        let allowed: Set<String> = ["AppCalendar.swift", "DateText.swift"]
        for folder in ["Sources", "Shared", "Widget"] {
            let files = FileManager.default.enumerator(at: root.appendingPathComponent(folder), includingPropertiesForKeys: nil)
            while let url = files?.nextObject() as? URL {
                guard url.pathExtension == "swift", !allowed.contains(url.lastPathComponent) else { continue }
                let text: String = try String(contentsOf: url, encoding: .utf8)
                for forbidden in ["Calendar.current", "Calendar = .current", ".formatted(.dateTime", ".formatted(date:"] {
                    XCTAssertFalse(text.contains(forbidden), "\(url.lastPathComponent): \(forbidden)")
                }
            }
        }
    }
}
