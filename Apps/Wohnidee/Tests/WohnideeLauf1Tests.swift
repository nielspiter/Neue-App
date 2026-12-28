import PhotoCore
import SwiftData
import SwiftUI
import UIKit
import XCTest
@testable import Wohnidee

/// Auch der Kern hat ein `AppLanguage`; gemeint ist hier das der App.
private typealias AppLanguage = Wohnidee.AppLanguage

/// Nachprüfung, Lauf 1: ein Stand je Posten, nichts Erfundenes, nichts Verlorenes.
@MainActor
final class WohnideeLauf1Tests: XCTestCase {
    private func step(_ title: String, _ low: Int, _ high: Int, kind: String = "decor", spot: PhotoSpot? = nil) -> InteriorProposal.Change {
        InteriorProposal.Change(title: title, kind: kind, detail: "", diy: true, priceMin: low, priceMax: high, minutes: 10, spot: spot)
    }

    private func makeRoom(_ name: String = "Flur", budget: Int = 300, steps: [InteriorProposal.Change]) -> SavedRoom {
        let room = SavedRoom.manual(name: name, kind: "hallway", budget: budget, photo: nil)
        for item in steps { room.addStep(item) }
        return room
    }

    private func proposal(kind: String = "living") throws -> InteriorProposal {
        var value = try XCTUnwrap(DemoProposal.proposal)
        value.room.kind = kind
        return value
    }

    private func memoryContext() throws -> ModelContext {
        ModelContext(try ModelContainer(for: SavedRoom.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func inEveryLanguage(_ check: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            try check(language)
        }
    }

    // MARK: N1 – ohne Dienst kein Beispiel als eigener Vorschlag

    private func withoutShotScan(_ body: () async throws -> Void) async rethrows {
        let before = UserDefaults.standard.object(forKey: "shotScan")
        UserDefaults.standard.removeObject(forKey: "shotScan")
        defer { UserDefaults.standard.set(before, forKey: "shotScan") }
        try await body()
    }

    func testWithoutServiceNoExampleIsReturned() async throws {
        try await withoutShotScan {
            XCTAssertNil(DemoProposal.scanResult)
            let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: DemoProposal.scanResult)
            XCTAssertFalse(client.isDemo)
            do {
                _ = try await client.analyze(InteriorProposal.self, imageJPEG: Data([1]))
                XCTFail("Ohne Dienst darf kein Vorschlag kommen.")
            } catch let error as AnalysisError {
                XCTAssertEqual(error, .notConfigured)
            }
            // Nur für automatische Bildschirmfotos gibt es das Beispiel weiter.
            UserDefaults.standard.set(true, forKey: "shotScan")
            XCTAssertNotNil(DemoProposal.scanResult)
        }
    }

    func testMissingServiceIsSaidPlainlyInEveryLanguage() {
        inEveryLanguage { language in
            let text = CoreWording.texts(for: language)["error.notConfigured"] ?? ""
            XCTAssertEqual(text, T("core.notConfigured"), language)
            XCTAssertNotEqual(text, "core.notConfigured", language)
            XCTAssertEqual(AnalysisError.notConfigured.errorDescription, text, language)
        }
    }

    /// Der ganze Ablauf mit eigenem Foto: Fehler statt Vorschlag, und kein Gratisvorschlag ist verbraucht.
    func testScanFlowWithoutServiceFailsAndCountsNothing() async throws {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("Kein Fenster in diesem Testlauf")
        }
        let photo = try XCTUnwrap(UIImage(named: "DemoBefore"))
        try await withoutShotScan {
            let base = AppRecipe.config
            let config = AppConfig(id: base.id, displayName: base.displayName, theme: base.theme, freeScans: 50, subscriptions: base.subscriptions,
                                   legal: base.legal, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), texts: base.texts)
            let core = CoreServices(config: config, paywall: AppRecipe.paywall, demoResult: DemoProposal.scanResult)
            let hadConsent = core.hasAIConsent
            core.giveAIConsent()
            defer { if !hadConsent { core.withdrawAIConsent() } }
            let used = core.gate.freeScansUsed
            let failed = expectation(description: "Fehler gemeldet")
            failed.assertForOverFulfill = false
            var reason: ScanFailure.Reason?
            var asked = false
            var flowConfig = AppRecipe.scanConfig(ScanRequest())
            // Hier geht es um den Dienst, nicht um die Güte des Fotos.
            flowConfig.checksPhotoQuality = false
            let flow = ScanFlowView<InteriorProposal, Text>(
                config: flowConfig, presetImages: [photo],
                countsAsScan: { _ in asked = true; return true },
                onFailure: { failure in
                    reason = failure.reason
                    failed.fulfill()
                },
                onClose: {}
            ) { _ in Text("Vorschlag") }
            let window = UIWindow(windowScene: scene)
            window.rootViewController = UIHostingController(rootView: flow.environment(core).environment(\.theme, base.theme))
            window.isHidden = false
            defer { window.isHidden = true }
            await fulfillment(of: [failed], timeout: 20)
            XCTAssertEqual(reason, .analysis(.notConfigured))
            XCTAssertFalse(asked)
            XCTAssertEqual(core.gate.freeScansUsed, used)
        }
    }

    // MARK: N2 – Farbbedarf

    func testAssumedPaintIsNeverSavedAsTheUsersOwn() {
        var plan = RoomPlan()
        plan.width = 520
        for layout in [nil, plan] as [RoomPlan?] {
            let amount = Bedarf(draft: nil, layout: layout)
            XCTAssertTrue(amount.isAssumed)
            XCTAssertNil(amount.litresToSave)
            XCTAssertNil(amount.needToSave)
        }
        var own = Bedarf(draft: nil, layout: nil)
        own.need.wallLength = 1400
        XCTAssertFalse(own.isAssumed)
        XCTAssertEqual(own.litresToSave, own.need.litres)
    }

    /// 14 m Wand eingeben, sichern, wieder öffnen, nur die Farbe wechseln: Maße und Liter bleiben.
    func testOwnWallsSurviveReopening() throws {
        let room = makeRoom(steps: [step("Wand streichen", 40, 60, kind: "paint")])
        var amount = Bedarf(draft: nil, layout: nil)
        amount.need.wallLength = 1400
        amount.need.halfOpenings = 4
        let first = PaintDraft(hex: "#9DAA8F", name: "Salbei", points: [PaintPoint(x: 0.5, y: 0.2)])
        room.applyPaint(PaintDraft.toSave(first, start: first, before: nil, bedarf: amount), preview: Data([1]))

        let saved = try XCTUnwrap(room.paint)
        let again = Bedarf(draft: saved, layout: nil)
        XCTAssertEqual(again.need, amount.need)
        XCTAssertFalse(again.isAssumed)
        var recoloured = saved
        recoloured.hex = "#112233"
        let second = try XCTUnwrap(PaintDraft.toSave(recoloured, start: saved, before: saved, bedarf: again))
        XCTAssertEqual(second.litres, amount.need.litres)
        XCTAssertEqual(second.need, amount.need)
    }

    /// Ältere Farbproben haben Liter ohne Maße: Die Menge bleibt, bis der Nutzer neu rechnet, und ein kleinerer Wert wird benannt.
    func testOldLitresAreKeptAndNeverSilentlySmaller() throws {
        let old = ##"{"hex":"#112233","name":"A","points":[{"x":0.1,"y":0.2,"keeps":false}],"tolerance":30,"litres":9}"##
        let draft = try JSONDecoder().decode(PaintDraft.self, from: Data(old.utf8))
        XCTAssertNil(draft.need)
        var amount = Bedarf(draft: draft, layout: RoomPlan())
        XCTAssertTrue(amount.keepsOldAmount)
        XCTAssertEqual(amount.shownLitres, 9)
        XCTAssertEqual(PaintDraft.toSave(draft, start: draft, before: draft, bedarf: amount)?.litres, 9)
        amount.need.coats = 1
        XCTAssertTrue(amount.isSmaller)
        XCTAssertEqual(amount.litresToSave, amount.need.litres)
    }

    /// Neues Foto vom Stand, dann „Farbe testen“ öffnen und ohne Tipp sichern: Farbton und Menge bleiben auf der Einkaufsliste.
    func testSavingAfterAProgressPhotoKeepsToneAndLitres() throws {
        let room = makeRoom(steps: [step("Wand streichen", 40, 60, kind: "paint")])
        var draft = PaintDraft(hex: "#9DAA8F", name: "Salbei", points: [PaintPoint(x: 0.5, y: 0.2)])
        draft.need = PaintNeed(wallLength: 1400, height: 250)
        draft.litres = draft.need?.litres
        room.applyPaint(draft, preview: Data([1]))
        let note = room.proposal?.changes[0].note
        room.updateProgress(photo: Data([2]))
        let opened = try XCTUnwrap(room.paint)
        let saved = PaintDraft.toSave(opened, start: opened, before: opened, bedarf: Bedarf(draft: opened, layout: room.layout))
        room.applyPaint(saved, preview: nil)
        XCTAssertEqual(room.proposal?.changes[0].note, note)
        XCTAssertEqual(room.paint?.litres, draft.litres)
        // Eine gemalte Probe ganz wegnehmen entfernt sie weiterhin, und wer nichts tut, legt nichts an.
        var emptied = draft
        emptied.points = []
        XCTAssertNil(PaintDraft.toSave(emptied, start: draft, before: draft, bedarf: Bedarf(draft: draft, layout: nil)))
        XCTAssertNil(PaintDraft.toSave(emptied, start: emptied, before: nil, bedarf: Bedarf(draft: nil, layout: nil)))
    }

    // MARK: N3 – ein Stand je Posten

    func testEveryStateMeansTheSameForBudgetAndShopping() {
        let steps = [step("Lampe", 80, 100), step("Regal", 40, 60), step("Kissen", 10, 20), step("Farbe", 30, 50)]
        let room = makeRoom(budget: 500, steps: steps)
        room.recordPrice(120, at: 0)
        room.recordPrice(nil, at: 1)
        room.toggleStep(2)
        XCTAssertEqual((0..<4).map { room.stand(at: $0) }, [.bezahlt, .gekauft, .gekauft, .offen])
        XCTAssertNil(room.stand(at: 9))
        let stand = room.budgetStand
        XCTAssertEqual(stand.paid, 120)
        XCTAssertEqual(stand.unknownHigh, 80)
        XCTAssertEqual(stand.openHigh, ShoppingList.open([room]).reduce(0) { $0 + $1.change.high })
        XCTAssertEqual(ShoppingList.open([room]).map(\.change.title), ["Farbe"])
    }

    /// Zurückgenommen: nicht zugleich „noch zu kaufen“ und bezahlt.
    func testTakingBackNeverLeavesAPaidOpenItem() {
        let room = makeRoom(steps: [step("Lampe", 80, 100)])
        room.recordPrice(120, at: 0)
        room.toggleStep(0)
        XCTAssertTrue(room.asksBeforeUnbuying(0))
        XCTAssertTrue(room.asksBeforeReopening(0))
        room.takeBack(at: 0)
        XCTAssertEqual(room.stand(at: 0), .offen)
        XCTAssertTrue(room.done.isEmpty)
        XCTAssertEqual(room.paidTotal, 0)
        XCTAssertEqual(ShoppingList.open([room]).count, 1)
        XCTAssertTrue(ShoppingList.bought([room]).isEmpty)
        XCTAssertFalse(room.asksBeforeUnbuying(0))
        XCTAssertFalse(room.asksBeforeReopening(0))
    }

    func testReopeningOnlyTheStepKeepsThePurchase() {
        let room = makeRoom(steps: [step("Lampe", 80, 100), step("Aufräumen", 0, 0)])
        room.recordPrice(nil, at: 0)
        room.toggleStep(0)
        room.toggleStep(1)
        room.reopenKeepingPurchase(at: 0)
        XCTAssertFalse(room.done.contains(0))
        XCTAssertEqual(room.stand(at: 0), .gekauft)
        XCTAssertTrue(ShoppingList.open([room]).isEmpty)
        // Kostenloses wird ohne Frage wieder geöffnet.
        XCTAssertFalse(room.asksBeforeReopening(1))
    }

    func testAnAmountInTheEditorMeansBought() {
        var form = StepForm(step("Lampe", 80, 100), isDone: false)
        form.paid = "120"
        let change = form.change(from: nil)
        XCTAssertEqual(change.paid, 120)
        XCTAssertTrue(change.isBought)
    }

    func testEditingADoneStepKeepsTickAndPurchaseTogether() throws {
        let room = makeRoom(steps: [step("Lampe", 80, 100), step("Aufräumen", 0, 0)])
        room.recordPrice(120, at: 0)
        room.done = [0, 1]
        var form = StepForm(try XCTUnwrap(room.step(at: 0)), isDone: true)
        XCTAssertTrue(form.bought)
        form.paid = ""
        form.bought = false
        room.saveStep(form.change(from: room.step(at: 0)), at: 0)
        XCTAssertEqual(room.stand(at: 0), .offen)
        XCTAssertFalse(room.done.contains(0))
        // Ein erledigter Schritt bekommt erst jetzt einen Preis: Er gilt als gekauft und steht in der Liste.
        var priced = StepForm(room.step(at: 1), isDone: true)
        priced.high = "30"
        room.saveStep(priced.change(from: room.step(at: 1)), at: 1)
        XCTAssertTrue(room.done.contains(1))
        XCTAssertEqual(ShoppingList.bought([room]).map(\.change.title), ["Aufräumen"])
    }

    /// Ältere Räume: bezahlt ohne Haken, weil der Haken früher ohne den Betrag wegging.
    func testOldPaidStepsWithoutTickAreReadAsPaid() throws {
        let old = #"{"title":"Lampe","kind":"light","detail":"","diy":true,"price_min":80,"price_max":100,"minutes":3,"paid":120,"bought":false}"#
        let room = makeRoom(steps: [try JSONDecoder().decode(InteriorProposal.Change.self, from: Data(old.utf8))])
        XCTAssertEqual(room.stand(at: 0), .bezahlt)
        XCTAssertEqual(room.paidTotal, 120)
        XCTAssertTrue(ShoppingList.open([room]).isEmpty)
        XCTAssertEqual(ShoppingList.bought([room]).count, 1)
    }

    func testShoppingSumOverSeveralRooms() {
        let first = makeRoom("Flur", steps: [step("Lampe", 80, 100), step("Regal", 40, 60)])
        let second = makeRoom("Bad", steps: [step("Spiegel", 30, 50), step("Aufräumen", 0, 0)])
        first.recordPrice(55, at: 1)
        let open = ShoppingList.open([first, second])
        XCTAssertEqual(open.map(\.change.title), ["Lampe", "Spiegel"])
        XCTAssertEqual(ShoppingList.estimate(open), InteriorProposal.rangeText(110, 150))
        let text = ShoppingList.text(open)
        XCTAssertTrue(text.contains(T("step.estimated", InteriorProposal.rangeText(80, 100))))
        XCTAssertTrue(text.hasSuffix(T("shop.text.sum", InteriorProposal.rangeText(110, 150))))
        XCTAssertTrue(ShoppingList.text(ShoppingList.bought([first])).contains(T("step.paid.v", 55.euro)))
    }

    // MARK: N4 – Sicherheit

    func testSafetyStandsWhereTheWorkIs() {
        func hints(_ title: String, _ kind: String = "decor", isFacade: Bool = false) -> [Sicherheit] {
            Sicherheit.hints(for: step(title, 10, 20, kind: kind), isFacade: isFacade)
        }
        XCTAssertEqual(hints("Papierlampe", "light"), [.power])
        XCTAssertEqual(hints("Deckenleuchte", "light"), [.power, .ladder])
        XCTAssertEqual(hints("Kommode", "furniture"), [.tip, .drill])
        XCTAssertEqual(hints("Sofa", "furniture"), [])
        XCTAssertEqual(hints("Wand streichen", "paint"), [.ladder])
        XCTAssertEqual(hints("Fassade streichen", "paint", isFacade: true), [.facade])
        XCTAssertEqual(hints("Kissen", "textile"), [])
        // Eigene Schritte haben keine Art, nur einen Namen, in jeder Sprache.
        for title in ["Regal aufbauen", "Put up a shelf", "Monter une étagère", "Montar una estantería", "Montare una libreria", "Montar uma estante",
                      "Boekenkast plaatsen", "Złożyć szafę"] {
            XCTAssertEqual(hints(title), [.tip, .drill], title)
        }
        for title in ["Vorhänge", "Curtains", "Rideaux", "Cortinas", "Tende nuove", "Gordijnen", "Zasłony"] {
            XCTAssertEqual(hints(title), [.drill, .ladder], title)
        }
    }

    func testSafetyTextsAreShortInEveryLanguage() {
        inEveryLanguage { language in
            for hint in Sicherheit.allCases {
                XCTAssertNotEqual(hint.text, "safety.\(hint.rawValue)", language)
                XCTAssertLessThan(hint.text.count, 150, "\(language) \(hint)")
            }
        }
    }

    func testLampsAreNotPromisedAsDoItYourself() {
        XCTAssertTrue(step("Lampe", 10, 20, kind: "light").facts.hasPrefix(T("result.diy.plug")))
        XCTAssertTrue(step("Kissen", 10, 20).facts.hasPrefix(T("result.diy")))
    }

    // MARK: N5 – Datenschutz-Datei

    func testPrivacyFileNamesWhatIsSentAndRead() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let collected = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(collected.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"])
        for item in collected {
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        }
        let apis = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = apis.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["CA92.1", "C617.1"])
    }

    // MARK: N6 – nichts geht verloren, nichts wird unnötig gefragt

    func testOnlyRealChangesAsk() {
        var original = step("Lampe", 80, 100, spot: PhotoSpot(x: 20, y: 30))
        original.note = "Baumarkt"
        let start = StepForm(original, isDone: false)
        XCTAssertFalse(start.differs(from: start, original: original))
        var same = start
        same.title = "Lampe "
        same.low = "80,00"
        XCTAssertFalse(same.differs(from: start, original: original))
        let edits: [(inout StepForm) -> Void] = [
            { $0.title = "Lampen" }, { $0.detail = "groß" }, { $0.high = "110" }, { $0.paid = "90" }, { $0.bought = true },
            { $0.diy = false }, { $0.note = "" }, { $0.spot = nil }
        ]
        for (index, edit) in edits.enumerated() {
            var form = start
            edit(&form)
            XCTAssertTrue(form.differs(from: start, original: original), "Änderung \(index)")
        }
        XCTAssertFalse(StepForm().differs(from: StepForm(), original: nil))
    }

    /// Ein fertiger Vorschlag liegt schon auf der Platte, bevor er zählt: Nach einem Neustart der App ist er da.
    func testFinishedProposalSurvivesARestart() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("wohnidee-\(UUID().uuidString).store")
        defer { for end in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + end)) } }
        func open() throws -> ModelContext { ModelContext(try ModelContainer(for: SavedRoom.self, configurations: ModelConfiguration(url: url))) }

        let value = try proposal()
        try autoreleasepool {
            let context = try open()
            let entwurf = VorschlagEntwurf()
            XCTAssertTrue(entwurf.keep(value, request: ScanRequest(style: .japandi, budget: 800), in: context))
            entwurf.add(photo: ImagePrep.placeholder(color: .brown), in: context)
        }
        let context = try open()
        let room = try XCTUnwrap(try context.fetch(FetchDescriptor<SavedRoom>()).first)
        XCTAssertEqual(room.proposal, value)
        XCTAssertEqual(room.budget, 800)
        XCTAssertNotNil(room.photo)
        XCTAssertFalse(room.isExample)

        // Auch alles, was danach am Raum passiert, übersteht das Schließen.
        room.recordPrice(120, at: 0)
        room.toggleStep(0)
        var draft = PaintDraft(hex: "#9DAA8F", name: "Salbei")
        draft.need = PaintNeed(wallLength: 1400, height: 250)
        room.applyPaint(draft, preview: nil)
        room.layout = Seed.plan()
        XCTAssertTrue(Speicher.sichern(context))
        let later = try XCTUnwrap(try open().fetch(FetchDescriptor<SavedRoom>()).first)
        XCTAssertEqual(later.stand(at: 0), .bezahlt)
        XCTAssertEqual(later.done, [0])
        XCTAssertEqual(later.paint?.need?.wallLength, 1400)
        XCTAssertEqual(later.layout, Seed.plan().withIDs(of: later.layout))
    }

    func testDraftIsUpdatedFinishedOrDiscarded() throws {
        let context = try memoryContext()
        let entwurf = VorschlagEntwurf()
        func count() throws -> Int { try context.fetchCount(FetchDescriptor<SavedRoom>()) }

        // Eine Korrektur ersetzt denselben Vorschlag.
        XCTAssertTrue(entwurf.keep(try proposal(), request: ScanRequest(), in: context))
        XCTAssertTrue(entwurf.keep(try proposal(kind: "bedroom"), request: ScanRequest(), in: context))
        XCTAssertEqual(try count(), 1)
        XCTAssertEqual(entwurf.room?.name, RoomKind.title("bedroom"))
        let room = try XCTUnwrap(entwurf.finish(paint: PaintDraft(hex: "#9DAA8F", name: "Salbei"), preview: nil, in: context))
        XCTAssertNil(entwurf.room)
        XCTAssertEqual(room.paint?.hex, "#9DAA8F")

        // Verwerfen löscht nur den offenen Vorschlag.
        XCTAssertTrue(entwurf.keep(try proposal(), request: ScanRequest(), in: context))
        XCTAssertEqual(try count(), 2)
        entwurf.discard(in: context)
        XCTAssertEqual(try count(), 1)

        // Einfach geschlossen: bleibt.
        XCTAssertTrue(entwurf.keep(try proposal(), request: ScanRequest(), in: context))
        entwurf.release()
        entwurf.discard(in: context)
        XCTAssertEqual(try count(), 2)
    }

    // MARK: Beträge und Maße

    func testAmountsWithCentsInEveryWriting() {
        let same: [(String, Int)] = [
            ("1.234,50", 1235), ("1,234.50", 1235), ("1’234.50", 1235), ("1'234,50", 1235), ("1 234,50", 1235), ("1\u{202F}234,50 €", 1235),
            ("1\u{A0}234,50 €", 1235), ("12.846,90", 12_847), ("12,846.90", 12_847), ("12 846,90", 12_847), ("12846.9", 12_847),
            ("49,99", 50), ("49.99", 50), ("12,30", 12), ("0,50", 1), ("0,500", 1), ("1.250", 1250), ("1,250", 1250), ("1.250.000", 1_000_000), ("12,", 12)
        ]
        for (text, value) in same { XCTAssertEqual(StepEditor.amount(text), value, text) }
        XCTAssertNil(StepEditor.amount(",."))
    }

    /// Was iOS in acht Sprachen und den Ländern mit eigener Schreibweise ausgibt, wird richtig zurückgelesen.
    func testAmountsRoundTripInEveryLanguageAndRegion() {
        for id in ["de_DE", "de_AT", "de_CH", "en_US", "en_GB", "fr_FR", "fr_CH", "es_ES", "it_IT", "it_CH", "pt_PT", "nl_NL", "pl_PL"] {
            let locale = Locale(identifier: id)
            for (value, whole) in [(1234.5, 1235), (12_846.9, 12_847), (49.99, 50), (7.0, 7)] {
                let plain = value.formatted(.number.precision(.fractionLength(2)).locale(locale))
                XCTAssertEqual(StepEditor.amount(plain), whole, "\(id) \(plain)")
                let money = value.formatted(.currency(code: "EUR").locale(locale))
                XCTAssertEqual(StepEditor.amount(money), whole, "\(id) \(money)")
            }
        }
        inEveryLanguage { language in
            for value in [5, 950, 1250, 12_846, 1_000_000] { XCTAssertEqual(StepEditor.amount(value.euro), value, "\(language) \(value.euro)") }
        }
    }

    /// Das Feld ist nie mit Tausenderzeichen vorgefüllt.
    func testFieldsAreFilledWithoutSeparators() {
        var change = step("Sofa", 1200, 12_846)
        change.paid = 1999
        let form = StepForm(change, isDone: false)
        XCTAssertEqual([form.low, form.high, form.paid], ["1200", "12846", "1999"])
        XCTAssertEqual(form.change(from: change).priceMax, 12_846)
    }

    func testExactSizesCanBeEntered() {
        for (text, value) in [("392", 392), ("392 cm", 392), ("3,92", 392), ("3.92 m", 392), ("4", 400), ("5000", 1200)] {
            XCTAssertEqual(Eingabe.centimetres(text, in: RoomPlan.sideRange), value, text)
        }
        XCTAssertNil(Eingabe.centimetres("", in: RoomPlan.sideRange))
        // Eine Schrankwand oder ein Teppich darf länger als vier Meter sein.
        XCTAssertEqual(Eingabe.centimetres("520", in: RoomPlan.itemRange), 520)
    }

    // MARK: Stellprobe

    func testDoorsInTheSideWallsNeedTheirSwing() throws {
        for isLeft in [true, false] {
            var plan = RoomPlan()
            let door = plan.add(.door)
            plan.move(door, x: isLeft ? 0 : plan.width, y: 200)
            let item = try XCTUnwrap(plan.items.first)
            XCTAssertTrue(item.turned)
            let swing = plan.swing(of: item)
            XCTAssertEqual(swing, CGRect(x: isLeft ? 0 : 310, y: 155, width: 90, height: 90))
            let chair = plan.add(.chair)
            plan.move(chair, x: isLeft ? 60 : 340, y: 200)
            XCTAssertEqual(plan.conflicts, [door, chair])
            plan.move(chair, x: isLeft ? 120 : 280, y: 200)
            XCTAssertTrue(plan.conflicts.isEmpty)
        }
    }

    func testDistancesOfTurnedFurniture() throws {
        var plan = RoomPlan()
        let sofa = plan.add(.sofa)
        let index = try XCTUnwrap(plan.items.firstIndex { $0.id == sofa })
        plan.items[index].turned = true
        plan.move(sofa, x: 45, y: 110)
        let table = plan.add(.coffee)
        plan.move(table, x: 205, y: 110)
        XCTAssertEqual(plan.gaps(of: sofa), RoomPlan.Gaps(left: 0, right: 60, top: 0, bottom: 230))
    }

    // MARK: Kleine Punkte

    func testBudgetSentence() throws {
        var value = try proposal()
        value.changes = [step("A", 300, 500), step("B", 100, 200)]
        XCTAssertEqual(value.budgetLine(700), T("strip.fits"))
        XCTAssertEqual(value.budgetLine(500), T("strip.over", 200.euro))
        XCTAssertEqual(value.budgetLine(300), T("strip.above", 100.euro))
        XCTAssertNil(value.budgetLine(0))
    }

    func testRoomsGetDifferentNames() {
        XCTAssertEqual(RaumName.free("Wohnzimmer", taken: []), "Wohnzimmer")
        XCTAssertEqual(RaumName.free("Wohnzimmer", taken: ["Wohnzimmer", "Wohnzimmer 2"]), "Wohnzimmer 3")
    }

    func testAnotherViewRemovesOnlyTheNumbers() {
        let steps = [step("Lampe", 80, 100, spot: PhotoSpot(x: 20, y: 30))]
        let same = makeRoom(steps: steps), other = makeRoom(steps: steps)
        same.updateProgress(photo: Data([1]))
        other.updateProgress(photo: Data([1]), keepsSpots: false)
        XCTAssertEqual(same.proposal?.changes[0].spot, PhotoSpot(x: 20, y: 30))
        XCTAssertNil(other.proposal?.changes[0].spot)
        XCTAssertEqual(other.proposal?.changes[0].title, "Lampe")
    }

    func testFailedSavingIsReported() {
        struct Full: Error {}
        var reports = 0
        XCTAssertFalse(Speicher.sichern({ throw Full() }, melden: { reports += 1 }))
        XCTAssertEqual(reports, 1)
        XCTAssertTrue(Speicher.sichern({}, melden: { reports += 1 }))
        XCTAssertEqual(reports, 1)
    }

    func testConsentNamesEverythingThatIsSent() {
        let words = ["de": ["Sprache", "Land", "Gerätekennung"], "en": ["language", "country", "device ID"], "fr": ["langue", "pays", "identifiant"],
                     "es": ["idioma", "país", "identificador"], "it": ["lingua", "paese", "identificativo"], "pt": ["idioma", "país", "identificador"],
                     "nl": ["taal", "land", "toestelnummer"], "pl": ["język", "kraj", "identyfikator"]]
        inEveryLanguage { language in
            let text = CoreWording.texts(for: language)["consent.details.text"] ?? ""
            for word in words[language] ?? ["?"] { XCTAssertTrue(text.contains(word), "\(language) \(word)") }
        }
    }

    /// „Alle Daten löschen“: Danach steht kein Schlüssel der App oder des Kerns mehr da, außer dem Testzugang.
    func testDeleteAllLeavesNoKeyBehind() throws {
        let context = try memoryContext()
        context.insert(makeRoom(steps: [step("Lampe", 80, 100)]))
        try context.save()
        let defaults = UserDefaults.standard
        let badges = BadgeStore(badges: AppRecipe.badges)
        badges.evaluate("first_step", when: true)
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        core.giveAIConsent()
        core.notePositiveMoment()
        OnboardingStore.save(OnboardingAnswers())
        defaults.set(2, forKey: "core.stage")
        defaults.set(1, forKey: "core.onboarding.index")
        defaults.set("1.0.0", forKey: "core.reviewAskedVersion")
        for key in ["core.firstOfferShown", EinstiegView.storageKey, ProposalView.stripKey] { defaults.set(true, forKey: key) }
        AppLanguage.select("pl")
        let used = core.gate.freeScansUsed

        XCTAssertTrue(AllesLoeschen.run(context: context, badges: badges, core: core))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedRoom>()), 0)
        let left = defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix("core.") || $0.hasPrefix("wohnidee.") }
        XCTAssertNil(AppLanguage.chosen)
        XCTAssertEqual(left.filter { $0 != "core.devUnlock" }, [])
        XCTAssertTrue(badges.unlocked.isEmpty)
        XCTAssertFalse(core.hasAIConsent)
        // Bleibt bewusst und steht in der Rückfrage.
        XCTAssertEqual(core.gate.freeScansUsed, used)
    }

    func testDeleteQuestionSaysWhatStays() {
        inEveryLanguage { language in
            XCTAssertEqual(CoreWording.texts(for: language)["settings.delete.message"], T("core.delete"), language)
            XCTAssertNotEqual(T("core.delete"), "core.delete", language)
        }
    }

    func testPaletteTextForTheClipboardHasNamesAndCodes() throws {
        let value = try proposal()
        for swatch in value.palette {
            XCTAssertTrue(value.paletteText.contains(swatch.name))
            XCTAssertTrue(value.paletteText.contains(swatch.code))
        }
    }

    // MARK: Ohne Netz

    func testWithoutNetworkTheReasonIsNamed() async {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [KeinNetz.self]
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: URL(string: "https://beispiel.invalid"), sharedSecret: ""),
                                    demoResult: DemoProposal.data, session: URLSession(configuration: configuration))
        do {
            _ = try await client.analyze(InteriorProposal.self, imageJPEG: Data(UUID().uuidString.utf8))
            XCTFail("Ohne Netz darf kein Vorschlag kommen.")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .offline)
        }
    }
}

private final class KeinNetz: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() { client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet)) }
    override func stopLoading() {}
}

private extension RoomPlan {
    /// Möbel bekommen bei jedem Anlegen neue Kennungen; verglichen wird alles andere.
    func withIDs(of other: RoomPlan?) -> RoomPlan {
        var copy = self
        for (index, item) in (other?.items ?? []).enumerated() where copy.items.indices.contains(index) { copy.items[index].id = item.id }
        return copy
    }
}
