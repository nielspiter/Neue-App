import PhotoCore
import SwiftData
import XCTest
@testable import Wandklar

/// Zurücknehmen statt Nachfrage, nichts geht still verloren, Fehler beim Speichern werden gesagt.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private struct Full: Error {}

    private struct QuietReminders: ReminderScheduling {
        func promise() async -> Reminders.Promise { .none }
        func requestPermission() async -> Bool { false }
        func once(id: String, at date: Date, title: String, body: String) async {}
        func daily(id: String, hour: Int, title: String, body: String) async {}
        func cancel(_ ids: [String]) {}
        func clearDelivered() {}
    }

    override func tearDown() async throws {
        UndoCenter.shared.clear()
        FreshPhoto.shared.id = nil
    }

    private func memory() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func demo(_ change: (inout MoldAnalysis) -> Void = { _ in }) throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        var analysis = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
        change(&analysis)
        return analysis
    }

    private func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }

    private func spots(_ context: ModelContext) throws -> [Spot] { try context.fetch(FetchDescriptor<Spot>()) }

    /// Eine Stelle mit zwei Fotos und allem, was Nutzer dazu eintragen können.
    private func fullSpot(_ context: ModelContext) throws -> Spot {
        let spot = Spot(room: .bathroom, label: "Fuge", kind: .mold)
        context.insert(spot)
        for offset in [-14, -7] {
            SpotStore.add(try demo(), photo: Data([UInt8(-offset)]), outline: DemoOutline.cornerFirst,
                          date: PhotoDate(date: day(offset), source: .exif), to: spot, nextCheck: day(3), context: context)
        }
        spot.causeAnswers = ["after_rain": .yes, "laundry": .no]
        spot.causeAnswers = ["laundry": .yes]
        spot.markCauseFixed()
        spot.markProfessionalVisit(sensitive: true)
        spot.landlordNotifiedAt = day(-6)
        spot.returnedAt = day(-5)
        spot.remindsMe = false
        spot.letterDraft = "Mein Brief"
        spot.letterDays = 21
        spot.letterDeadline = "1. Januar 2027"
        spot.letterLanguage = "pl"
        try context.save()
        return spot
    }

    /// Alle gespeicherten Felder einer Stelle als Text, zum Vergleichen vor und nach dem Zurückholen.
    private func fields(_ spot: Spot) -> [String] {
        let state: [String] = [
            spot.id.uuidString, "\(spot.createdAt)", spot.roomRaw, spot.label, spot.kindRaw, spot.causeAnswersRaw, spot.doneStepsRaw,
            "\(String(describing: spot.landlordNotifiedAt))", "\(String(describing: spot.nextCheckAt))", "\(String(describing: spot.resolvedAt))",
            "\(spot.remindsMe)", spot.letterDraft, "\(spot.letterDays)", spot.letterDeadline, spot.letterLanguage,
            "\(String(describing: spot.returnedAt))", spot.visitReasonsRaw ?? "-", spot.visitCheckID?.uuidString ?? "-", spot.notedAnswersRaw,
            spot.causeFixesData?.base64EncodedString() ?? "-"
        ]
        let photos: [String] = spot.timeline.map { check in
            let parts: [String] = [check.id.uuidString, "\(check.date)", check.photo?.base64EncodedString() ?? "-",
                                   check.analysisData?.base64EncodedString() ?? "-", "\(check.areaCm2)", check.outlineRaw ?? "-", check.dateSourceRaw ?? "-"]
            return parts.joined(separator: "|")
        }
        return state + photos
    }

    /// Kommt später ein Feld dazu, muss es auch in die Kopie: Dieser Test erinnert daran.
    func testCopiesKnowEveryStoredField() throws {
        let schema = Schema([Spot.self, SpotCheck.self])
        let spot = try XCTUnwrap(schema.entities.first { $0.name == "Spot" })
        let check = try XCTUnwrap(schema.entities.first { $0.name == "SpotCheck" })
        XCTAssertEqual(spot.attributes.count, 20, "neues Feld auch in SpotCopy aufnehmen")
        XCTAssertEqual(check.attributes.count, 7, "neues Feld auch in CheckCopy aufnehmen")
    }

    func testDeletedSpotComesBackCompletely() throws {
        let context = try memory(), spot = try fullSpot(context)
        let before = fields(spot)
        SpotStore.delete(spot, context: context, reminders: ReminderCenter(system: QuietReminders()))
        XCTAssertTrue(try spots(context).isEmpty)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SpotCheck>()), 0)
        XCTAssertNotNil(UndoCenter.shared.offer)
        UndoCenter.shared.undo()
        XCTAssertNil(UndoCenter.shared.offer)
        XCTAssertEqual(fields(try XCTUnwrap(try spots(context).first)), before)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SpotCheck>()), 2)
    }

    func testDeletedPhotoComesBackWithTheVisitTick() throws {
        let context = try memory(), spot = try fullSpot(context)
        let before = fields(spot), newest = try XCTUnwrap(spot.latest)
        XCTAssertTrue(SpotStore.delete(newest, of: spot, context: context))
        XCTAssertEqual(spot.checks.count, 1)
        UndoCenter.shared.undo()
        XCTAssertEqual(fields(try XCTUnwrap(try spots(context).first)), before)
    }

    func testLastPhotoStays() throws {
        let context = try memory(), spot = Spot(room: .living, label: "", kind: .mold)
        context.insert(spot)
        let only = SpotStore.add(try demo(), photo: Data([1]), date: PhotoDate(date: .now, source: .camera), to: spot, nextCheck: day(7), context: context)
        XCTAssertFalse(SpotStore.delete(only, of: spot, context: context))
        XCTAssertEqual(spot.checks.count, 1)
        XCTAssertNil(UndoCenter.shared.offer)
    }

    func testDeletedReadingComesBack() throws {
        let context = try memory(), reading = ClimateReading(room: .kitchen, humidity: 71, temperature: 18.5, date: day(-2))
        context.insert(reading)
        let date = reading.date
        SpotStore.delete(reading, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ClimateReading>()), 0)
        UndoCenter.shared.undo()
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<ClimateReading>()).first)
        XCTAssertEqual(back.humidity, 71)
        XCTAssertEqual(back.temperature, 18.5)
        XCTAssertEqual(back.room, .kitchen)
        XCTAssertEqual(back.date, date)
    }

    /// Ein neues Foto ändert den Stand: Ein altes Angebot darf ihn danach nicht überschreiben.
    func testNewPhotoEndsTheOldOffer() throws {
        let context = try memory(), spot = try fullSpot(context)
        XCTAssertTrue(SpotStore.delete(try XCTUnwrap(spot.latest), of: spot, context: context))
        XCTAssertNotNil(UndoCenter.shared.offer)
        SpotStore.add(try demo(), photo: nil, date: PhotoDate(date: .now, source: .camera), to: spot, nextCheck: day(7), context: context)
        XCTAssertNil(UndoCenter.shared.offer)
    }

    func testUndoOfferStaysUntilItWorks() {
        let center = UndoCenter()
        var works = false
        center.propose("Weg") { works }
        center.undo()
        XCTAssertNotNil(center.offer, "nicht geklappt: Das Angebot bleibt")
        works = true
        center.undo()
        XCTAssertNil(center.offer)
    }

    /// Lässt sich nicht speichern, steht alles wie vorher.
    func testFailedSaveLeavesNothingBehind() throws {
        let context = try memory()
        context.insert(Spot(room: .living, label: "", kind: .mold))
        XCTAssertFalse(context.keep(tells: false) { _ in throw Full() })
        XCTAssertFalse(context.hasChanges)
        XCTAssertTrue(try spots(context).isEmpty)
    }

    /// Getipptes geht auch dann nicht verloren und kommt beim nächsten Speichern an.
    func testFailedSaveKeepsTypedText() throws {
        let context = try memory()
        let spot = Spot(room: .living, label: "", kind: .mold)
        context.insert(spot)
        XCTAssertTrue(context.keep(tells: false))
        spot.letterDraft = "Mein Brief"
        XCTAssertFalse(context.keep(tells: false, keepsEdits: true) { _ in throw Full() })
        XCTAssertEqual(spot.letterDraft, "Mein Brief")
        XCTAssertTrue(context.keep(tells: false))
        XCTAssertEqual(try spots(ModelContext(context.container)).first?.letterDraft, "Mein Brief")
        XCTAssertNotEqual(T("save.failed.kept"), "save.failed.kept")
    }

    /// Der Signaturmoment: beginnt beim alten Kringel, endet beim neuen, läuft nie zurück und bleibt unter einer Sekunde.
    func testKringelGrowsOnceAndShort() {
        XCTAssertLessThan(KringelCompare.growing, 1)
        let path = (0...32).map { KringelCompare.moment(at: $0, of: 32) }
        XCTAssertEqual(path.first, 0)
        XCTAssertEqual(path.last, 1)
        XCTAssertEqual(path, path.sorted())
        XCTAssertEqual(KringelCompare.moment(at: 1, of: 0), 1)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
