import XCTest
@testable import GainPlate

/// GP-0270 bis GP-0273 (Bewertung 9.12., B-1 bis B-3): Karte bucht nur heute direkt, zeigt den Circa-Hinweis, nimmt die
/// Aufnahmezeit als Stand, und der Foto-Weg bleibt bei 3 Tipps.
@MainActor
final class Z2Gp0270CardTargetTests: XCTestCase {
    private let calendar = Calendar(identifier: .gregorian)
    private var now: Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 12))! }

    func testDirectOnlyForTodaysPhotoOnTodayWithoutOtherTarget() {
        let earlier = now.addingTimeInterval(-3600)
        let yesterday = now.addingTimeInterval(-86_400)
        XCTAssertTrue(Z2CardBook.offersDirect(started: earlier, viewingToday: true, targetPending: false, now: now, calendar: calendar))
        XCTAssertFalse(Z2CardBook.offersDirect(started: yesterday, viewingToday: true, targetPending: false, now: now, calendar: calendar),
                       "Foto von gestern: nur über „Ansehen“, dort steht der Tag")
        XCTAssertFalse(Z2CardBook.offersDirect(started: earlier, viewingToday: false, targetPending: false, now: now, calendar: calendar),
                       "Auf einen anderen Tag geblättert: nicht still auf heute buchen")
        XCTAssertFalse(Z2CardBook.offersDirect(started: earlier, viewingToday: true, targetPending: true, now: now, calendar: calendar),
                       "Ein anderes Ziel wartet: nur über „Ansehen“")
    }

    func testTargetPendingFollowsPhotoTarget() {
        PhotoTarget.set(day: nil, slotID: nil)
        XCTAssertFalse(Z2CardBook.targetPending)
        PhotoTarget.set(day: now, slotID: nil)
        XCTAssertTrue(Z2CardBook.targetPending)
        _ = PhotoTarget.take()
        XCTAssertFalse(Z2CardBook.targetPending)
    }

    func testHintLikeResultPageOnlyWithNumbers() {
        let total = Nutrients(kcal: 650, protein: 20, carbs: 75, fat: 20)
        XCTAssertEqual(Z2CardBook.hint(total: total, showsNumbers: true), ApproxDisplay.photoHint(kcal: 650))
        XCTAssertNil(Z2CardBook.hint(total: total, showsNumbers: false))
    }

    func testResumedStartIsOneShot() {
        _ = Z2CardBook.takeResumedStart()
        XCTAssertNil(Z2CardBook.takeResumedStart())
        Z2CardBook.noteResumed(started: now)
        XCTAssertEqual(Z2CardBook.takeResumedStart(), now)
        XCTAssertNil(Z2CardBook.takeResumedStart())
    }

    /// GP-0273: Rückfall auf 4 Tipps fällt in der normalen CI auf (Mitte öffnet die Kamera, Karte bucht direkt).
    func testPhotoPathStaysAtThreeTaps() {
        let middleCamera = Z2MiddleCamera.middleAction(stage2: true, start: .allowed) == .camera
        let direct = Z2CardBook.offersDirect(started: now, viewingToday: true, targetPending: false, now: now, calendar: calendar)
        XCTAssertEqual(Z2CardBook.photoTaps(middleOpensCamera: middleCamera, directOnCard: direct), 3)
        XCTAssertEqual(Z2CardBook.photoTaps(middleOpensCamera: true, directOnCard: false), 4)
    }

    func testViewsAreWired() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func read(_ path: String) throws -> String {
            try String(contentsOf: app.appendingPathComponent(path), encoding: .utf8)
        }
        let today = try read("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("Z2CardBook.offersDirect(started: pending.started, viewingToday: isToday, targetPending: Z2CardBook.targetPending)"))
        XCTAssertTrue(today.contains("onBook: direct ? { onBookPending?(pending) } : nil"))
        // GP-0276: Karten in Stufe 2 oben, Hinweis unter den Knöpfen.
        // GP-0292: Unter den Karten folgt die Wochenleiste bzw. der aufgeklappte Kalender (gemeinsame `Group`).
        // GP-0298: neuer Kopf in Stufe 2, Karten gleich danach; sonst wie bisher.
        // GP-0346 (Paket 1): Kopfzeile, Wochenleiste, Karten (die eigene Datumszeile entfällt).
        // GP-0353: die Wochenleiste steht direkt unter der Kopfzeile, außer in der Vorschau „Woche ganz oben“.
        XCTAssertTrue(today.contains("topBar\n                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)\n                    if !weekOnTop {\n                        calendarRow\n                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)\n                    }\n                    if Z2CardBook.isOn() { pendingCards }"))
        XCTAssertTrue(today.contains("if Z2CardBook.isOn() { pendingCards }\n                    calendarRow"))
        let hintAt = try XCTUnwrap(today.range(of: "if summary != nil, let hint {"))
        let openAt = try XCTUnwrap(today.range(of: "Button(T(\"ns.pending.open\"), action: onOpen)"))
        XCTAssertLessThan(openAt.lowerBound, hintAt.lowerBound, "Hinweis unter den Knöpfen")
        let result = try read("Sources/Views/MealResultView.swift")
        XCTAssertTrue(result.contains("if let started = Z2CardBook.takeResumedStart() { analyzedAt = started }"))
        let root = try read("Sources/Views/RootView.swift")
        XCTAssertEqual(root.components(separatedBy: "Z2CardBook.noteResumed(started: pending.started)").count - 1, 2,
                       "Beide Wege (Ansehen und Eintragen) merken die Aufnahmezeit")
    }
}
