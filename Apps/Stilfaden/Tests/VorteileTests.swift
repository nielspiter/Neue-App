import XCTest
import UIKit
import SwiftData
import PhotoCore
@testable import Stilfaden

/// Antworten wirken auf dem iPhone, Ausschnitte ohne Menschen, Serie ohne Verlust.
@MainActor
final class VorteileTests: XCTestCase {
    private func piece(_ category: GarmentCategory, _ hex: String, formality: Int = 3, wears: Int = 3, rested: Double = 5) -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: .medium, occasions: [],
                     wearCount: wears, lastWorn: Date().addingTimeInterval(-rested * 86_400), addedAt: Date().addingTimeInterval(-200 * 86_400))
    }

    // MARK: Stilfragen

    func testEveryAnswerChangesTheBonus() {
        let dressy = [piece(.top, "#FFFFFF", formality: 5, wears: 40, rested: 1)]
        let relaxed = [piece(.top, "#D01F1F", formality: 1, wears: 0, rested: 60)]
        let now = Date()
        func prefers(_ taste: Taste, _ a: [PlannerPiece], over b: [PlannerPiece], _ name: String) {
            XCTAssertGreaterThan(taste.bonus(a, now: now), taste.bonus(b, now: now), name)
        }
        prefers(Taste(style: "classic"), dressy, over: relaxed, "classic")
        prefers(Taste(style: "casual"), relaxed, over: dressy, "casual")
        prefers(Taste(style: "sporty"), relaxed, over: dressy, "sporty")
        prefers(Taste(style: "minimal"), dressy, over: relaxed, "minimal")
        prefers(Taste(style: "creative"), relaxed, over: dressy, "creative")
        prefers(Taste(colors: ["neutral"]), dressy, over: relaxed, "neutral")
        prefers(Taste(colors: ["bright"]), relaxed, over: dressy, "bright")
        prefers(Taste(goal: "wear_more"), relaxed, over: dressy, "wear_more")
        prefers(Taste(goal: "save"), relaxed, over: dressy, "save")
        prefers(Taste(goal: "polished"), dressy, over: relaxed, "polished")
        prefers(Taste(goal: "morning"), dressy, over: relaxed, "morning")
        XCTAssertEqual(Taste().bonus(dressy, now: now), 0)
        XCTAssertEqual(Taste(style: "classic").bonus([], now: now), 0)
    }

    func testColorFamilies() {
        XCTAssertTrue(Taste.families("#1A1A1A").contains("neutral"))
        XCTAssertTrue(Taste.families("#8A5A2B").contains("earth"))
        XCTAssertTrue(Taste.families("#5A1022").contains("dark"))
        XCTAssertTrue(Taste.families("#BFD4F2").contains("pastel"))
        XCTAssertTrue(Taste.families("#D01F1F").contains("bright"))
        XCTAssertTrue(Taste.families("kaputt").isEmpty)
    }

    func testChosenColorsMoveTheSuggestion() {
        let bright = piece(.top, "#D01F1F"), dark = piece(.top, "#5A1022")
        let closet = [bright, dark, piece(.bottom, "#F4F2EE"), piece(.shoes, "#F4F2EE")]
        for (family, wanted) in [("bright", bright), ("dark", dark)] {
            let list = OutfitPlanner.suggest(from: closet, occasion: .casual, weather: .mild, taste: Taste(colors: [family]))
            XCTAssertTrue(list.first?.pieces.contains { $0.id == wanted.id } ?? false, family)
        }
    }

    func testOccasionStaysAheadOfTaste() {
        func top(_ hex: String, _ occasion: Occasion) -> PlannerPiece {
            PlannerPiece(id: UUID(), category: .top, hex: hex, formality: 3, warmth: .medium, occasions: [occasion],
                         wearCount: 3, lastWorn: nil, addedAt: .now)
        }
        let work = top("#F4F2EE", .work), party = top("#D01F1F", .festive)
        let list = OutfitPlanner.suggest(from: [work, party, piece(.bottom, "#1A1A1A")], occasion: .work, weather: .mild,
                                         taste: Taste(colors: ["bright"]))
        XCTAssertTrue(list.first?.pieces.contains { $0.id == work.id } ?? false)
    }

    // MARK: Ausschnitt

    func testNoCutoutWithAPersonOrAWholeGround() {
        XCTAssertTrue(Cutout.keeps(person: false, share: 0.5))
        XCTAssertFalse(Cutout.keeps(person: true, share: 0.5))
        XCTAssertFalse(Cutout.keeps(person: false, share: 0.98))
        let full = picture(CGSize(width: 100, height: 100))
        XCTAssertGreaterThan(Cutout.share(of: full, in: CGSize(width: 100, height: 100)), 0.98)
        XCTAssertEqual(Cutout.share(of: full, in: CGSize(width: 200, height: 200)), 0.25, accuracy: 0.02)
        XCTAssertEqual(Cutout.share(of: full, in: .zero), 0)
    }

    // MARK: Serie

    private func picture(_ size: CGSize = CGSize(width: 80, height: 100)) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.systemBlue.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    private func queue() -> SeriesQueue {
        SeriesQueue(directory: FileManager.default.temporaryDirectory.appending(path: "serie-\(UUID().uuidString)", directoryHint: .isDirectory))
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testQueueKeepsOrderAndCountsTries() throws {
        let queue = queue()
        defer { queue.clear() }
        let data = try XCTUnwrap(SeriesQueue.encode(picture()))
        try queue.add(data, category: .shoes, now: Date(timeIntervalSince1970: 2000))
        try queue.add(data, category: .top, now: Date(timeIntervalSince1970: 1000))
        XCTAssertEqual(queue.pending().map(\.category), [.top, .shoes])
        let first = try XCTUnwrap(queue.pending().first)
        let started = queue.begin(first)
        XCTAssertEqual(started.tries, 1)
        XCTAssertEqual(queue.pending().first?.url.lastPathComponent, started.url.lastPathComponent)
        queue.remove(started)
        XCTAssertEqual(queue.pending().count, 1)
    }

    func testWaitingPhotosAreFinishedOnceAfterARestart() async throws {
        let queue = queue()
        defer { queue.clear() }
        let container = try container()
        let context = container.mainContext
        let badges = BadgeStore(badges: [], storageKey: "stilfaden.tests.badges")
        let data = try XCTUnwrap(SeriesQueue.encode(picture()))
        for n in 0..<3 { try queue.add(data, category: .top, now: Date(timeIntervalSince1970: Double(n))) }
        // Abbruch nach dem Speichern, aber vor dem Löschen der Datei: Das Teil darf nicht doppelt entstehen.
        let done = try XCTUnwrap(queue.pending().first)
        let kept = Garment(name: "Schon da", category: .top, colorName: "", colorHex: "#000000")
        kept.uid = done.id
        context.insert(kept)
        try context.save()

        let worker = SeriesWorker(queue: queue)
        await worker.run(context: context, badges: badges)
        let garments = try context.fetch(FetchDescriptor<Garment>())
        XCTAssertEqual(garments.count, 3)
        XCTAssertEqual(Set(garments.map(\.name)).count, 3)
        XCTAssertEqual(worker.added, 2)
        XCTAssertTrue(queue.pending().isEmpty)
        XCTAssertTrue(garments.filter { $0.uid != done.id }.allSatisfy { $0.needsCheck && $0.photo != nil })
    }

    func testBrokenAndRepeatedlyCrashingPhotos() async throws {
        let queue = queue()
        defer { queue.clear() }
        let container = try container()
        let context = container.mainContext
        try queue.add(Data("kein Bild".utf8), category: .top, now: Date(timeIntervalSince1970: 1))
        let data = try XCTUnwrap(SeriesQueue.encode(picture()))
        try queue.add(data, category: .bag, now: Date(timeIntervalSince1970: 2))
        // Zweimal begonnen und nie fertig: beim dritten Mal ohne Ausschneiden übernehmen.
        var item = try XCTUnwrap(queue.pending().last)
        for _ in 0..<SeriesWorker.maxCuts { item = queue.begin(item) }
        let worker = SeriesWorker(queue: queue)
        await worker.run(context: context, badges: BadgeStore(badges: [], storageKey: "stilfaden.tests.badges"))
        let garments = try context.fetch(FetchDescriptor<Garment>())
        XCTAssertEqual(garments.count, 1)
        XCTAssertEqual(garments.first?.photo, data)
        XCTAssertEqual(worker.failed, 1)
        XCTAssertTrue(queue.pending().isEmpty)
    }

    /// Lässt sich ein Foto gerade nicht lesen, bleibt es liegen, blockiert die Serie aber nicht für immer.
    func testUnreadablePhotoStaysForTheNextRun() async throws {
        let queue = queue()
        defer { queue.clear() }
        let container = try container()
        // Ein Ordner an der Stelle der Datei: Lesen geht nicht.
        let name = SeriesQueue.name(stamp: Date(timeIntervalSince1970: 1), id: UUID(), category: .top, tries: 0)
        try FileManager.default.createDirectory(at: queue.directory.appending(path: name), withIntermediateDirectories: true)
        let worker = SeriesWorker(queue: queue), badges = BadgeStore(badges: [], storageKey: "stilfaden.tests.badges")
        for tries in 1...SeriesWorker.maxCuts {
            await worker.run(context: container.mainContext, badges: badges)
            XCTAssertEqual(queue.pending().map(\.tries), [tries])
            XCTAssertEqual(worker.failed, tries)
        }
        await worker.run(context: container.mainContext, badges: badges)
        XCTAssertTrue(queue.pending().isEmpty)
    }
}
