import XCTest
import SwiftData
import PhotoCore
@testable import Wiederwert

/// Regeln rund um das Ablegen eines Ergebnisses (Leitfaden Fragen 5, 8, 10, 19 und 23; `ResultFlow.swift`).
final class ResultFlowTests: XCTestCase {
    // MARK: Frage 5: Rückgängig

    func testUndoOnlyWhileNotOnline() {
        XCTAssertTrue(ResultUndo.allowed(stage: .valued))
        XCTAssertTrue(ResultUndo.allowed(stage: .priced))
        XCTAssertFalse(ResultUndo.allowed(stage: .listed))
        XCTAssertFalse(ResultUndo.allowed(stage: .sold))
        XCTAssertFalse(ResultUndo.allowed(stage: .done))
    }

    func testSnapshotKeepsTheOpenPrice() {
        // Vor dem Ablegen war der Preis offen: Genau das stellt „Rückgängig“ wieder her, nicht „bewusst ohne Preis“.
        let before = HandoverSnapshot(decision: nil, confirmed: ["kind"])
        XCTAssertNil(before.decision)
        XCTAssertEqual(before.confirmed, ["kind"])
        XCTAssertNotEqual(before, HandoverSnapshot(decision: PriceStep.withoutPrice(), confirmed: ["kind"]))
    }

    // MARK: Frage 8: Sicherung beim Verlassen der App

    func testKeepsUnsavedRealResultOnBackground() {
        XCTAssertTrue(ResultClose.shouldKeepOnBackground(usable: true, isDemo: false, saved: false, storable: true, undone: false))
    }

    func testNothingKeptWhenSavedDemoUnusableOrJustUndone() {
        XCTAssertFalse(ResultClose.shouldKeepOnBackground(usable: true, isDemo: false, saved: true, storable: true, undone: false))
        XCTAssertFalse(ResultClose.shouldKeepOnBackground(usable: true, isDemo: true, saved: false, storable: true, undone: false))
        XCTAssertFalse(ResultClose.shouldKeepOnBackground(usable: false, isDemo: false, saved: false, storable: true, undone: false))
        XCTAssertFalse(ResultClose.shouldKeepOnBackground(usable: true, isDemo: false, saved: false, storable: false, undone: false))
        // Bewusst wieder aus dem Stapel genommen: Die App legt es nicht von selbst wieder ab.
        XCTAssertFalse(ResultClose.shouldKeepOnBackground(usable: true, isDemo: false, saved: false, storable: true, undone: true))
    }

    func testAutoSaveBelongsToItsCapture() {
        let capture = UUID(), other = UUID(), item = UUID()
        ResultDrafts.noteAutoSaved(capture: capture, item: item)
        XCTAssertEqual(ResultDrafts.autoSavedItem(for: capture), item)
        XCTAssertNil(ResultDrafts.autoSavedItem(for: other))
        XCTAssertNil(ResultDrafts.autoSavedItem(for: nil))
        ResultDrafts.forget(item: item)
        XCTAssertNil(ResultDrafts.autoSavedItem(for: capture))
    }

    func testAutoSaveWithoutCaptureIsNotRemembered() {
        let item = UUID()
        ResultDrafts.noteAutoSaved(capture: nil, item: item)
        XCTAssertNil(ResultDrafts.autoSavedItem(for: nil))
    }

    func testOnlyUntouchedAutoSaveIsReplaced() {
        XCTAssertTrue(ResultDrafts.replaceable(stage: .valued, listingReadyAt: nil))
        XCTAssertFalse(ResultDrafts.replaceable(stage: .valued, listingReadyAt: Date()))
        XCTAssertFalse(ResultDrafts.replaceable(stage: .priced, listingReadyAt: nil))
        XCTAssertFalse(ResultDrafts.replaceable(stage: .listed, listingReadyAt: nil))
    }

    // MARK: Frage 10: Noch einmal so ein Teil

    func testTemplateTakesPlatformShippingAndPace() {
        let shipping = ShippingSelection(size: .medium, included: true)
        let template = RepeatTemplate.make(title: "Pullover", marketplace: "kleinanzeigen", shipping: shipping, strategy: .quick)
        XCTAssertEqual(template.platform, .kleinanzeigen)
        XCTAssertEqual(template.shipping, shipping)
        XCTAssertEqual(template.strategy, .quick)
        XCTAssertEqual(template.title, "Pullover")
    }

    func testUnknownMarketplaceFallsBackToVinted() {
        let template = RepeatTemplate.make(title: "Pullover", marketplace: "depop", shipping: ShippingSelection(), strategy: .fair)
        XCTAssertEqual(template.platform, .vinted)
    }

    func testTemplateNeverOverridesAChoiceAlreadyMade() {
        let template = RepeatTemplate.make(title: "Pullover", marketplace: "vinted",
                                           shipping: ShippingSelection(size: .medium, included: false), strategy: .fair)
        XCTAssertEqual(template.shipping(current: ShippingSelection()).size, .medium)
        let chosen = ShippingSelection(size: .small, included: false)
        XCTAssertEqual(template.shipping(current: chosen), chosen)
    }

    func testTemplateNoteNamesWhatWasTakenOver() {
        let with = RepeatTemplate.make(title: "Pullover", marketplace: "vinted",
                                       shipping: ShippingSelection(size: .medium, included: false), strategy: .fair)
        XCTAssertTrue(with.note.contains("Pullover"))
        XCTAssertTrue(with.note.contains("Vinted"))
        XCTAssertTrue(with.note.contains(ParcelSize.medium.title))
        let without = RepeatTemplate.make(title: "Pullover", marketplace: "ebay", shipping: ShippingSelection(), strategy: .fair)
        XCTAssertTrue(without.note.contains("eBay"))
        XCTAssertFalse(without.note.contains(ParcelSize.unset.title))
    }

    // MARK: Fragen 19, 23 und 24: ein Bildausschnitt, ein Signatur-Moment, Bewegung reduzieren

    func testOneCropEverywhere() {
        XCTAssertEqual(ItemPhoto.aspect, 1.25)
    }

    func testStackDropEndsAtRest() {
        XCTAssertEqual(StackDrop.rest, StackDrop.Pose(scale: 1, offsetX: 0, offsetY: 0, opacity: 1))
    }

    func testStackDropStartsAtThePhotoSize() {
        let start = StackDrop.start(reduceMotion: false)
        XCTAssertEqual(start.scale, StackDrop.photoWidth / StackDrop.markWidth)
        XCTAssertLessThan(start.offsetY, 0)
        XCTAssertEqual(start.opacity, 1)
    }

    func testReduceMotionOnlyFades() {
        let start = StackDrop.start(reduceMotion: true)
        XCTAssertEqual(start.scale, 1)
        XCTAssertEqual(start.offsetX, 0)
        XCTAssertEqual(start.offsetY, 0)
        XCTAssertEqual(start.opacity, 0)
    }

    // MARK: Frage 6: Doppeltipp erzeugt genau ein Teil

    private func demoAnalysis() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// Zwei Aufrufe nacheinander wie bei einem Doppeltipp (die Ansicht reicht das schon gespeicherte Teil als `existing` weiter):
    /// Es gibt genau ein Teil, und nach einem Neustart (neuer Zugriff auf denselben Speicher) ist es genau einmal da.
    @MainActor
    func testDoubleTapStoresExactlyOneItem() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let analysis = try demoAnalysis()
        let first = ResultSave.store(existing: nil, analysis: analysis, photo: Data([1]), strategy: .fair,
                                     studioPhoto: nil, useStudio: false, confirmed: ["kind"], in: context)
        let second = ResultSave.store(existing: first, analysis: analysis, photo: Data([1]), strategy: .fair,
                                      studioPhoto: nil, useStudio: false, confirmed: ["kind"], in: context)
        XCTAssertNotNil(first)
        XCTAssertTrue(first === second)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ClosetItem>()), 1)
        // „Neustart“: ein frischer Zugriff auf den gespeicherten Bestand.
        let reopened = ModelContext(container)
        let stored: [ClosetItem] = try reopened.fetch(FetchDescriptor<ClosetItem>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertEqual(stored.first?.confirmedFacts, ["kind"])
    }

    @MainActor
    func testStudioPhotoIsOnlyChosenWhenThereIsOne() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let item = ResultSave.store(existing: nil, analysis: try demoAnalysis(), photo: Data([1]), strategy: .fair,
                                    studioPhoto: nil, useStudio: true, confirmed: [], in: context)
        XCTAssertEqual(item?.useStudioPhoto, false)
        XCTAssertEqual(item?.photo, Data([1]))
    }
}
