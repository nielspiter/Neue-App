import XCTest
import SwiftUI
import UIKit
@testable import Notenpult

/// Runde 10: Spielen ohne Metronom, Noten neben der Kamera-Insel, nicht erkannte Zeilen, Bezahlseite.
@MainActor
final class RundeZehnTests: XCTestCase {
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AppSprache.key) }

    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language), bundle = try XCTUnwrap(Bundle(path: path))
        let text = bundle.localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(text, key, language)
        return text
    }

    /// Die Zeit läuft nur, solange gespielt wird: Im Hintergrund ohne Ton steht sie.
    func testPlayTimeCountsOnlyPlaying() throws {
        let start = Date(timeIntervalSince1970: 1_000_000)
        var clock = PracticeClock(start: start)
        XCTAssertEqual(clock.began, start)
        XCTAssertEqual(PlayTime.text(clock.seconds(at: start)), "0:00")
        XCTAssertEqual(PlayTime.text(clock.seconds(at: start.addingTimeInterval(14))), "0:14")
        XCTAssertEqual(PlayTime.text(13.999), "0:14", "Anzeige kommt eine Spur zu früh")
        XCTAssertEqual(PlayTime.text(14.9), "0:14", "nur volle Sekunden")
        clock.pause(at: start.addingTimeInterval(20))
        XCTAssertNil(clock.began)
        XCTAssertEqual(PlayTime.text(clock.seconds(at: start.addingTimeInterval(500))), "0:20")
        clock.comeBack(at: start.addingTimeInterval(500), silentSince: nil)
        XCTAssertEqual(PlayTime.text(clock.seconds(at: start.addingTimeInterval(505))), "0:25")
        XCTAssertEqual(try XCTUnwrap(clock.began).timeIntervalSince(start), 480, accuracy: 0.001)
    }

    /// Jede Ziffer passt in ihre feste Breite, und die Zeit in jede Zeile, auch nach Stunden.
    func testPlayTimeFits() throws {
        for digit in 0...9 {
            let font = try XCTUnwrap(UIFont(name: NotenpultStyle.face(.light), size: 100))
            XCTAssertLessThanOrEqual(("\(digit)" as NSString).size(withAttributes: [.font: font]).width, PlayTime.digit * 100 + 0.01)
        }
        func width(_ text: String, _ size: CGFloat) -> CGFloat {
            let size = PlayTime.fitted(size, text)
            return CGFloat(text.filter { $0 != ":" }.count) * PlayTime.digit * size + TextFit.width(":", size, weight: .light)
        }
        for text in ["0:14", "59:59"] {
            XCTAssertLessThanOrEqual(width(text, 112), 375 - 2 * Stil.margin)
            XCTAssertLessThanOrEqual(width(text, 46), 128, "quer")
            XCTAssertLessThanOrEqual(width(text, 38), 104, "quer, kleines iPhone")
        }
        XCTAssertLessThanOrEqual(width("120:00", 112), 375 - 2 * Stil.margin)
    }

    /// Beim Spielen füllen die Reihen die Höhe: nie mehr als 56 dazwischen, nichts ragt hinaus, und wenige stehen in der Mitte.
    func testRowsFillTheHeight() {
        for rows in 1...7 {
            for free in stride(from: CGFloat(0), through: 480, by: 5) {
                let air = NoteRowsView.spread(free, rows: rows, isPlaying: true, isWhole: true), count = CGFloat(rows)
                XCTAssertLessThanOrEqual(air.gap, 56)
                XCTAssertGreaterThanOrEqual(air.gap, NoteRows.gap)
                let below: CGFloat = free - air.above - air.gap * (count - 1)
                if free >= NoteRows.gap * count { XCTAssertGreaterThanOrEqual(below, air.above - 0.01) }
                if air.gap < 56, free >= NoteRows.gap * count {
                    XCTAssertEqual(air.above, 0, accuracy: 0.01)
                    XCTAssertEqual(below, air.gap, accuracy: 0.01, "unten so viel frei wie zwischen den Reihen")
                }
            }
        }
        XCTAssertEqual(NoteRowsView.spread(300, rows: 2, isPlaying: true, isWhole: false).above, 0, "Seiten beginnen alle oben")
        XCTAssertEqual(NoteRowsView.spread(300, rows: 2, isPlaying: false, isWhole: true).gap, 24, "vor dem Spielen wie bisher")
    }

    /// Quer stehen Taktzahlen mindestens 16 neben der Kamera-Insel (sie endet 11 vor der sicheren Fläche), auch dreistellige; rechts und auf
    /// Geräten ohne Insel ändert sich nichts.
    func testNumbersKeepClearOfTheCamera() {
        func staves(_ digits: Int) -> SheetStaves {
            let number = BarNumber(left: 0.06 - 0.009 * Double(digits), right: 0.06, top: 0.1, bottom: 0.2, lift: 0)
            let line = StaffLine(pitch: 0.01, left: 0.06, right: 0.96, bars: [], free: [], ink: [], number: number)
            return SheetStaves(systems: [0.1...0.9], left: 0.06, right: 0.96, lines: [line])
        }
        let image = CGSize(width: 2000, height: 400), island = EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59)
        for digits in 1...3 {
            let page = staves(digits)
            let m = LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: island, isSmall: false, overhang: LandscapeMeasures.overhang([page]))
            let layout = StripLayout(image: image, staves: page, range: 0...1, width: 734, margin: m.margin, lead: m.lead)
            let left: CGFloat = layout.origin.x + CGFloat(0.06 - 0.009 * Double(digits)) * layout.image.width
            XCTAssertGreaterThanOrEqual(left + 11, 16 - 0.01, "\(digits) Ziffern")
            XCTAssertEqual(layout.origin.x + 0.96 * layout.image.width, 734, accuracy: 0.01, "rechte Kante bleibt")
            XCTAssertGreaterThan((734 - m.lead) / 734, 0.95, "Noten höchstens wenig kleiner")
        }
        let notch = LandscapeMeasures(size: CGSize(width: 750, height: 369), insets: EdgeInsets(top: 0, leading: 47, bottom: 21, trailing: 47), isSmall: false, overhang: 0.03)
        XCTAssertEqual(notch.lead, notch.margin)
        let small = LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true, overhang: 0.03)
        XCTAssertEqual(small.lead, 16)
    }

    /// „Mehr Zeilen“ rollt eine Fläche weiter, ohne etwas zu überspringen, und bleibt am Ende stehen.
    func testMoreLinesReachTheEnd() throws {
        let place = RollPlace(), view = PhotoRollView(zoom: 5)
        view.frame = CGRect(x: 0, y: 0, width: 345, height: 200)
        view.show([try XCTUnwrap(DemoContent.photo)], start: 0, place: place)
        view.layoutIfNeeded()
        XCTAssertTrue(place.view === view)
        let end: CGFloat = view.contentSize.height - 200
        XCTAssertGreaterThan(end, 0)
        XCTAssertTrue(PhotoRollView.hasMore(0, height: 200, total: view.contentSize.height))
        var top: CGFloat = 0
        for _ in 0..<20 where top < end - 0.5 {
            view.page()
            let next: CGFloat = try XCTUnwrap(place.top) * view.contentSize.height
            XCTAssertGreaterThan(next, top)
            XCTAssertLessThan(next, top + 200, "Keine Zeile fällt dazwischen")
            top = next
        }
        XCTAssertEqual(top, end, accuracy: 1)
        XCTAssertTrue(place.isMoved)
        XCTAssertFalse(PhotoRollView.hasMore(top, height: 200, total: view.contentSize.height))
    }

    /// Bis wohin gespielt wird und „Mehr Zeilen“ passen in jeder Sprache nebeneinander, auch auf dem kleinen iPhone.
    func testWhereToStopFitsInOneLine() throws {
        for language in languages {
            let until = String(format: try text("practice.until", language), 128), more = try text("sheet.more", language)
            XCTAssertTrue(until.contains("128"), language)
            // Pfeil 16, Abstände 4 und 12; bis auf vier Fünftel darf die Schrift kleiner werden.
            XCTAssertLessThanOrEqual(0.8 * (TextFit.width(until, 15) + TextFit.width(more, 15, weight: .regular)) + 32, 375 - 2 * Stil.margin, language)
        }
    }

    /// Weniger Kleingedrucktes: Die Erinnerung ist eine Zeile. Preis, Zeitraum, Verlängerung und Kündigung stehen weiter ganz am Knopf.
    func testPaywallTextsAreShortAndComplete() throws {
        for language in languages {
            for key in ["pay.reminder", "pay.reminder.ask"] {
                let line = String(format: try text(key, language), 5)
                XCTAssertTrue(line.contains("5"), language)
                XCTAssertLessThanOrEqual(TextFit.width(line, 13, weight: .regular), 375 - 2 * Stil.margin, line)
            }
            XCTAssertTrue(try text("pay.renews", language).contains("24"), "Kündigungsfrist, \(language)")
        }
        for tarif in Tarif.samples(AppRecipe.config.subscriptions) {
            let terms = tarif.terms()
            XCTAssertTrue(terms.contains(tarif.price))
            XCTAssertTrue(terms.contains(tarif.period))
            XCTAssertTrue(terms.contains(T("pay.renews")))
        }
    }
}
