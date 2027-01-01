import XCTest
import UIKit
import PhotoCore
@testable import Handfest

/// „Sichern und Einlesen“ und der kurze Einstieg.
@MainActor
final class SichernTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    private func date(_ m: Int, _ d: Int) -> Date { Cases.date(2026, m, d) }

    /// Durch die Datei hindurch: schreiben, lesen, einlesen.
    @discardableResult
    private func restore(_ data: BillingData, into store: BillingStore) throws -> BusinessBackup.Report {
        try BusinessBackup.read(BusinessBackup(createdAt: date(12, 20), billing: data).encoded()).restore(into: store)
    }

    private func sentInvoice(in store: BillingStore, day: Int = 1) -> BillingDocument {
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(), day: day)
        store.markSent(doc.id, date: date(12, day))
        return doc
    }

    /// Betrieb mit Angebot, bezahltem Abschlag, Schlussrechnung im Entwurf und einer stornierten Rechnung.
    private func busyStore() throws -> BillingStore {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        store.markPaid(partial.id, date: date(12, 3))
        XCTAssertNotNil(store.convertToInvoice(offer.id, date: date(12, 4)))
        let wrong = sentInvoice(in: store, day: 5)
        XCTAssertNotNil(store.cancel(wrong.id, date: date(12, 6)))
        store.saveArticle(Article(item: LineItem(title: "Anfahrt", unitPriceCents: 3_500)))
        return store
    }

    // MARK: Hin und zurück

    func testEverythingComesBackOnAnEmptyPhone() throws {
        let old = try busyStore()
        let new = BillingStore(fileURL: nil)
        let report = try restore(old.data, into: new)
        XCTAssertEqual(report.added, old.documents.count)
        XCTAssertEqual(new.documents.map(\.number), old.documents.map(\.number))
        XCTAssertEqual(new.documents.map(\.totals.dueCents), old.documents.map(\.totals.dueCents))
        XCTAssertEqual(new.company, old.company)
        XCTAssertTrue(report.tookCompany)
        XCTAssertEqual(new.customers.map(\.party), old.customers.map(\.party))
        XCTAssertEqual(new.articles, old.articles)
        XCTAssertEqual(report.skipped + report.kept, [])
        XCTAssertEqual(new.nextNumber(for: .invoice, date: date(12, 10)), old.nextNumber(for: .invoice, date: date(12, 10)),
                       "der Nummernkreis läuft weiter")
    }

    func testReadingTwiceAddsNothing() throws {
        let store = try busyStore()
        let before = store.data
        let report = try restore(before, into: store)
        XCTAssertEqual(report.added, 0)
        XCTAssertEqual(report.unchanged, before.documents.count)
        XCTAssertEqual(report.customers + report.articles + report.renumbered.count, 0)
        XCTAssertEqual(store.documents, before.documents)
        XCTAssertEqual(store.data.usedNumbers, before.usedNumbers)
        XCTAssertEqual(store.data.customers, before.customers)
    }

    // MARK: Nichts überschreiben, keine Nummer doppelt

    func testExistingInvoiceIsNeverOverwritten() throws {
        let store = Cases.store()
        let doc = sentInvoice(in: store)
        let backup = store.data
        store.markPaid(doc.id, date: date(12, 8))
        let paid = try XCTUnwrap(store.document(doc.id))
        let report = try restore(backup, into: store)
        XCTAssertEqual(store.document(doc.id), paid, "die spätere Zahlung bleibt")
        XCTAssertEqual(store.documents.count, 1)
        XCTAssertEqual(report.kept, ["RE-2026-001"])
    }

    func testInvoiceWithATakenNumberIsLeftOutAndNamed() throws {
        let old = Cases.store(), new = Cases.store()
        _ = sentInvoice(in: old)
        let second = sentInvoice(in: old, day: 2)
        let mine = sentInvoice(in: new)
        let report = try restore(old.data, into: new)
        XCTAssertEqual(report.skipped, ["RE-2026-001"])
        XCTAssertEqual(report.added, 1)
        XCTAssertNotNil(new.document(mine.id))
        XCTAssertNotNil(new.document(second.id))
        XCTAssertEqual(new.invoices.map(\.number).sorted(), ["RE-2026-001", "RE-2026-002"])
        XCTAssertEqual(new.nextNumber(for: .invoice, date: date(12, 9)), "RE-2026-003")
    }

    func testLinkedDocumentsComeTogetherOrNotAtAll() throws {
        let old = Cases.store(), new = Cases.store()
        let wrong = sentInvoice(in: old)
        let storno = try XCTUnwrap(old.cancel(wrong.id, date: date(12, 3)))
        _ = sentInvoice(in: new)
        let report = try restore(old.data, into: new)
        XCTAssertEqual(Set(report.skipped), [wrong.number, storno.number], "ein Storno ohne seine Rechnung hinge in der Luft")
        XCTAssertEqual(new.documents.count, 1)
        XCTAssertEqual(new.nextNumber(for: .invoice, date: date(12, 9)), "RE-2026-003", "auch die Nummer des Stornos bleibt vergeben")
    }

    func testOwnDraftGivesWayToAnIssuedInvoice() throws {
        let old = Cases.store(), new = Cases.store()
        let issued = sentInvoice(in: old)
        let draft = Cases.document(.invoice, in: new, items: Cases.simpleItems(), day: 9)
        XCTAssertEqual(draft.number, issued.number)
        let report = try restore(old.data, into: new)
        XCTAssertEqual(new.document(issued.id)?.number, "RE-2026-001")
        XCTAssertEqual(new.document(draft.id)?.number, "RE-2026-002")
        XCTAssertEqual(report.renumbered, [.init(old: "RE-2026-001", new: "RE-2026-002")])
        XCTAssertFalse(new.otherNumbers(than: draft.id).contains("RE-2026-002"))
    }

    func testRestoredDraftGetsAFreeNumber() throws {
        let old = Cases.store(), new = Cases.store()
        let draft = Cases.document(.invoice, in: old, items: Cases.simpleItems())
        let mine = sentInvoice(in: new)
        try restore(old.data, into: new)
        XCTAssertEqual(new.document(mine.id)?.number, "RE-2026-001")
        XCTAssertEqual(new.document(draft.id)?.number, "RE-2026-002")
        XCTAssertEqual(Set(new.documents.map(\.number)).count, new.documents.count)
    }

    func testOwnBusinessDetailsStay() throws {
        var other = Cases.company()
        other.party.name = "Alter Name"
        let store = Cases.store()
        let report = try restore(Cases.store(other).data, into: store)
        XCTAssertFalse(report.tookCompany)
        XCTAssertEqual(store.company.party.name, "Malerbetrieb Kraus")
    }

    // MARK: Beschädigte Dateien

    func testDamagedFilesAreRefusedWithoutChangingAnything() throws {
        let file = try BusinessBackup(createdAt: date(12, 20), billing: busyStore().data).encoded()
        var flipped = file
        flipped[file.count / 2] ^= 0xFF
        let broken = [Data(), Data("kaputt".utf8), Data(file.prefix(file.count / 2)), Data(file.dropLast(1)), flipped]
        for (index, data) in broken.enumerated() {
            XCTAssertThrowsError(try BusinessBackup.read(data), "Fall \(index)") { XCTAssertEqual($0 as? BusinessBackup.Problem, .damaged) }
        }
    }

    /// Eine Datei, die noch in iCloud liegt, ist nicht „beschädigt“: Der Nutzer soll sie laden, nicht wegwerfen.
    func testFileThatCannotBeOpenedIsNotCalledDamaged() {
        let missing = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".metriva")
        XCTAssertThrowsError(try BusinessBackup.open(missing)) { XCTAssertEqual($0 as? BusinessBackup.Problem, .unopened) }
    }

    func testPathsAndDoubleDocumentsAreRefused() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        var twice = store.data
        twice.documents.append(doc)
        doc.photoFileNames = ["../../handfest-billing.json"]
        var escaping = store.data
        escaping.documents = [doc]
        for data in [twice, escaping] {
            let file = try BusinessBackup(createdAt: date(12, 20), billing: data).encoded()
            XCTAssertThrowsError(try BusinessBackup.read(file)) { XCTAssertEqual($0 as? BusinessBackup.Problem, .damaged) }
        }
    }

    func testFailedWritingLeavesEverythingAsItWas() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("handfest-sichern-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("fest/daten.json")
        let store = BillingStore(fileURL: url)
        store.saveCompany(Cases.company())
        let mine = sentInvoice(in: store)
        // Ein Ordner an der Stelle der Datei: Schreiben ist unmöglich.
        try FileManager.default.removeItem(at: url)
        try FileManager.default.createDirectory(at: url.appendingPathComponent("belegt"), withIntermediateDirectories: true)
        let other = Cases.store()
        _ = sentInvoice(in: other)
        _ = sentInvoice(in: other, day: 2)
        XCTAssertThrowsError(try restore(other.data, into: store)) { XCTAssertEqual($0 as? BusinessBackup.Problem, .notSaved) }
        XCTAssertEqual(store.documents.map(\.id), [mine.id])
    }

    func testBackupComesInAfterADamagedDataFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("handfest-sichern-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("daten.json")
        let before = BillingStore(fileURL: url)
        before.saveCompany(Cases.company())
        let doc = sentInvoice(in: before)
        let backup = before.data
        try (Data(contentsOf: url) + Data("kaputt".utf8)).write(to: url)
        let store = BillingStore(fileURL: url)
        XCTAssertEqual(store.documents, [])
        XCTAssertEqual(try restore(backup, into: store).added, 1)
        XCTAssertEqual(BillingStore(fileURL: url).document(doc.id)?.number, "RE-2026-001", "steht nach dem Neustart noch da")
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 9)), "RE-2026-002")
    }

    // MARK: Bilder und gesendete Dateien

    func testPicturesAndSentFilesComeBack() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        let name = try XCTUnwrap(ImageStore.save(photo, prefix: "foto-test"))
        doc.photoFileNames = [name]
        store.save(doc)
        store.markSent(doc.id, date: date(12, 2))
        SentArchive.keep(Data("PDF wie verschickt".utf8), name: "Rechnung.pdf", for: doc.id)
        let kept = try XCTUnwrap(SentArchive.file("pdf", for: doc.id)).deletingLastPathComponent()
        defer {
            ImageStore.delete(name)
            try? FileManager.default.removeItem(at: kept)
        }
        let picture = try XCTUnwrap(ImageStore.directory?.appendingPathComponent(name))
        let bytes = try Data(contentsOf: picture)
        let file = try BusinessBackup.collect(store.data).encoded()
        ImageStore.delete(name)
        try FileManager.default.removeItem(at: kept)
        try BusinessBackup.read(file).restore(into: BillingStore(fileURL: nil))
        XCTAssertEqual(try Data(contentsOf: picture), bytes)
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(SentArchive.file("pdf", for: doc.id))), Data("PDF wie verschickt".utf8))
    }

    /// Alles, was nicht einfach dazukommt, steht mit Nummer im Ergebnis.
    func testResultNamesWhatWasLeftOut() {
        var report = BusinessBackup.Report()
        report.skipped = ["RE-2026-007"]
        report.kept = ["RE-2026-008"]
        report.renumbered = [.init(old: "RE-2026-009", new: "RE-2026-010")]
        let text = BackupView.lines(report).joined(separator: "\n")
        for number in ["RE-2026-007", "RE-2026-008", "RE-2026-009", "RE-2026-010"] { XCTAssertTrue(text.contains(number), number) }
    }

    // MARK: Kurzer Einstieg

    /// Das Gewerk wirkt nur auf „Aus Foto“: Es steht nicht mehr im Fragebogen, sondern kommt einmal vor dem ersten Foto.
    func testTradeIsAskedOnceBeforeTheFirstPhoto() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["smallBusiness", "clients"])
        let fresh = OnboardingAnswers(values: ["smallBusiness": "yes"])
        XCTAssertTrue(TradeGateRule.needsTrade(fresh, isShot: false))
        let answered = TradeGateRule.answered("tiling", in: fresh)
        XCTAssertFalse(TradeGateRule.needsTrade(answered, isShot: false))
        XCTAssertEqual(answered["smallBusiness"], "yes")
        XCTAssertEqual(AppRecipe.context(answers: answered)["tools"], "tiling and flooring workshop")
        for trade in AppRecipe.trades {
            XCTAssertNotNil(AppRecipe.context(answers: OnboardingAnswers(values: ["trade": trade]))["tools"], trade)
            XCTAssertNotEqual(T("q.trade.\(trade)"), "q.trade.\(trade)")
        }
    }

    /// Update mitten im Fragebogen: Früher Gewerk (0), Kleinunternehmer (1), Kunden (2). Niemand überspringt „Kleinunternehmer“.
    func testUpdateInTheMiddleOfTheQuestionsSkipsNothing() throws {
        let suite = "handfest.tests.fragen"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for (before, question) in [(0, "smallBusiness"), (1, "smallBusiness"), (2, "clients")] {
            defaults.removePersistentDomain(forName: suite)
            defaults.set(before, forKey: AppRecipe.questionIndexKey)
            AppRecipe.keepQuestionAfterUpdate(defaults)
            XCTAssertEqual(AppRecipe.questions[defaults.integer(forKey: AppRecipe.questionIndexKey)].id, question, "früher Frage \(before)")
        }
        // Danach zählt schon die neue Reihenfolge: Beim nächsten Start rückt nichts mehr.
        defaults.set(1, forKey: AppRecipe.questionIndexKey)
        AppRecipe.keepQuestionAfterUpdate(defaults)
        XCTAssertEqual(defaults.integer(forKey: AppRecipe.questionIndexKey), 1)
    }

    /// Die Datenschutz-Seite nennt die Stelle, an der wirklich nach dem Gewerk gefragt wird.
    func testPrivacyPageNamesWhereTheTradeIsAsked() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { root.deleteLastPathComponent() }
        let page = try String(contentsOf: root.appendingPathComponent("docs/handfest/privacy.html"), encoding: .utf8)
        XCTAssertFalse(page.contains("Gewerk aus dem Fragebogen"))
        XCTAssertTrue(page.contains("vor dem ersten Foto"))
    }
}
