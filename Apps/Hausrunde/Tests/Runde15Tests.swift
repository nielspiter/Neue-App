import HealthKit
import PhotoCore
import SwiftData
import XCTest
@testable import Hausrunde

/// Attrappe statt Apple Health: merkt sich, wonach gefragt wurde.
private actor Attrappe: PulseSource {
    private let offen: Bool
    private let werte: (average: Double, highest: Double)?
    private(set) var gefragt: [PulseLink.Place] = []
    init(offen: Bool = false, werte: (average: Double, highest: Double)?) { self.offen = offen; self.werte = werte }
    func mustAsk() async -> Bool { offen }
    func ask() async {}
    func values(of place: PulseLink.Place) async -> (average: Double, highest: Double)? {
        gefragt.append(place)
        return werte
    }
}

/// 28.12.2026: Puls aus Apple Health und der kürzere Einstieg.
@MainActor
final class Runde15Tests: XCTestCase {
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    private func own(ended: TimeInterval?, moving: TimeInterval = 1800) -> Activity {
        let run = Activity(start: day, sport: .run, distance: 5000, moving: moving)
        run.ended = ended.map { day + $0 }
        return run
    }

    func testPulsSteht() async throws {
        let place = try XCTUnwrap(PulseLink.place(of: own(ended: 1830)))
        XCTAssertEqual(place, .span(DateInterval(start: day, duration: 1830)))
        let health = Attrappe(werte: (average: 147.6, highest: 171))
        let state = await PulseLink.read(place, isOn: true, source: health)
        guard case .pulse(let pulse) = state else { return XCTFail("kein Puls") }
        XCTAssertEqual([pulse.average, pulse.highest], [148, 171])
        XCTAssertTrue(pulse.text.contains("148") && pulse.text.contains("171"), pulse.text)
        let asked = await health.gefragt
        XCTAssertEqual(asked, [place])
    }

    func testOhneWerteOderOhneErlaubnisSchweigt() async throws {
        let place = try XCTUnwrap(PulseLink.place(of: own(ended: 1830)))
        let empty = await PulseLink.read(place, isOn: true, source: Attrappe(werte: nil))
        XCTAssertEqual(empty, .nothing)
        let zero = await PulseLink.read(place, isOn: true, source: Attrappe(werte: (average: 0, highest: 0)))
        XCTAssertEqual(zero, .nothing)
        // „Apple Health“ ist aus: Es wird nicht einmal nachgesehen.
        let off = Attrappe(werte: (average: 150, highest: 170))
        let silent = await PulseLink.read(place, isOn: false, source: off)
        XCTAssertEqual(silent, .nothing)
        // iOS hat noch nie gefragt: nichts lesen. Der Knopf, der die Frage auslöst, steht bei der eigenen Aufnahme und beim Training der Uhr da.
        let open = Attrappe(offen: true, werte: (average: 150, highest: 170))
        let own = await PulseLink.read(place, isOn: true, source: open)
        XCTAssertEqual(own, .ask, "Health war schon vor dem Update eingeschaltet")
        let offOpen = await PulseLink.read(place, isOn: false, source: open)
        XCTAssertEqual(offOpen, .nothing, "Health aus: keine Frage")
        let watch = Activity(start: day, sport: .run, distance: 5000, moving: 1800, source: .health)
        XCTAssertNil(PulseLink.place(of: watch))
        watch.healthID = UUID()
        let button = await PulseLink.read(PulseLink.place(of: watch), isOn: true, source: open)
        XCTAssertEqual(button, .ask)
        for source in [off, open] {
            let asked = await source.gefragt
            XCTAssertTrue(asked.isEmpty)
        }
    }

    /// Der Schnitt über eine lange Pause wäre nicht der des Laufs.
    func testLangePauseKeinPuls() {
        XCTAssertNil(PulseLink.place(of: own(ended: nil)), "aus einer älteren Fassung")
        XCTAssertNotNil(PulseLink.place(of: own(ended: 1800 + 200)))
        XCTAssertNil(PulseLink.place(of: own(ended: 1800 + 1200)))
    }

    /// Lesen ja, schreiben nie; und beides steht im Text, den iOS bei der Frage zeigt.
    func testPulsNurLesen() throws {
        let pulse = HKQuantityType(.heartRate)
        XCTAssertTrue(HealthLink.readTypes.contains(pulse))
        XCTAssertFalse(HealthLink.shareTypes.contains(pulse))
        let words = ["de": "Puls", "en": "Heart rate", "fr": "pouls", "es": "pulso", "it": "battito", "pt": "pulso", "nl": "hartslag", "pl": "Tętno"]
        for (code, word) in words {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            let text = bundle.localizedString(forKey: "NSHealthShareUsageDescription", value: "FEHLT", table: "InfoPlist")
            XCTAssertTrue(text.contains(word), "\(code): \(text)")
        }
    }

    /// Das Ende bleibt beim Speichern erhalten; Sicherungen aus älteren Fassungen laden weiter.
    func testEndeDerAufzeichnung() throws {
        let container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let points = [GeoPoint(lat: 48, lon: 16, time: 0), GeoPoint(lat: 48.01, lon: 16, time: 400)]
        var recording = Recording(sport: .run, start: day, points: points, moving: 400, distance: 1112, target: nil)
        let old = try JSONEncoder().encode(recording)
        XCTAssertFalse(String(decoding: old, as: UTF8.self).contains("ended"))
        XCTAssertEqual(try JSONDecoder().decode(Recording.self, from: old), recording)
        recording.ended = day + 410
        let saved = try Library.save(recording, context: context)
        XCTAssertEqual(saved.ended, day + 410)
    }

    /// Eine Frage weniger: Begrüßung und Sportart. Ohne Antwort zum Wochenziel gelten 20 km.
    func testEinstiegFragtNurDieSportart() {
        XCTAssertEqual(StartFragen.pages, 2)
        let defaults = UserDefaults.standard, goal = defaults.object(forKey: Prefs.goalKey), sports = defaults.object(forKey: Prefs.sportsKey)
        defer {
            defaults.set(goal, forKey: Prefs.goalKey)
            defaults.set(sports, forKey: Prefs.sportsKey)
        }
        defaults.removeObject(forKey: Prefs.goalKey)
        var answers = OnboardingAnswers()
        answers["sport"] = "ride"
        AppRecipe.apply(answers)
        XCTAssertEqual(AppRecipe.mainSport, .ride)
        XCTAssertEqual(Prefs.weekGoalKm, 20)
    }
}
