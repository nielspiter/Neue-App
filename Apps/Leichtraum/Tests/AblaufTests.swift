import XCTest
import PhotoCore
@testable import Leichtraum

/// N3 und K3 bis K5: wann ein Raum fertig ist, wieder aufgeht und was die Uhr behält. Reine Logik, ohne Netz.
final class AblaufTests: XCTestCase {
    private func after(_ same: String, tasks: String = "", changes: String = #""Der Boden ist frei.""#) throws -> DeclutterPlan {
        try Fixture.plan(#"{"is_space":true,"space":{"name":"R"},"zones":[],"tasks":[\#(tasks)],"items":[],"changes":[\#(changes)],"same_space":"\#(same)"}"#)
    }

    private func room(_ tasks: [PlanTask]) throws -> Space {
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        space.zones = [Zone(name: "A"), Zone(name: "B")]
        space.tasks = tasks
        return space
    }

    // MARK: N3 Geschafft

    /// Eine offene eigene Aufgabe hält den Raum offen, auch wenn die KI nichts mehr findet.
    func testOpenTaskKeepsTheRoomOpen() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true), PlanTask(title: "Eigene", zone: "A", isOwn: true)])
        space.applyAfter(try after("yes"), photo: Data([1]), compared: true)
        XCTAssertFalse(space.isFinished)
        XCTAssertEqual(space.openTasks, 1)
        XCTAssertEqual(space.afterPhoto, Data([1]))
        // Erst der letzte Haken macht fertig.
        space.setDone(taskID: "Eigene|A", true)
        XCTAssertTrue(space.isFinished)
    }

    func testAllDoneFinishesTheRoom() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true)])
        space.applyAfter(try after("yes"), photo: Data([1]), compared: true)
        XCTAssertTrue(space.isFinished)
        XCTAssertEqual(space.changes, ["Der Boden ist frei."])
    }

    func testAnEmptyPlanIsNotFinished() throws {
        let space = try room([])
        space.applyAfter(try after("yes"), photo: Data([1]), compared: true)
        XCTAssertFalse(space.isFinished)
    }

    /// Findet das Nachher-Foto noch etwas, bleibt der Raum offen.
    func testNewTasksReopenTheRoom() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true)])
        space.applyAfter(try after("yes", tasks: #"{"title":"2","zone":"B"}"#), photo: Data([1]), compared: true)
        XCTAssertFalse(space.isFinished)
        XCTAssertEqual(space.openTasks, 1)
    }

    // MARK: N2 Vergleich

    /// Ein Urteil über Veränderungen zählt nur mit beiden Fotos, und nur bei sicher demselben Raum.
    func testVerdictNeedsBothPhotos() throws {
        XCTAssertEqual(AfterShots.verdict(try after("yes"), photos: 2, isDemo: false), .yes)
        XCTAssertEqual(AfterShots.verdict(try after("yes"), photos: 1, isDemo: false), .unclear)
        XCTAssertEqual(AfterShots.verdict(try after("no"), photos: 2, isDemo: false), .no)
        XCTAssertEqual(AfterShots.verdict(try after("vielleicht"), photos: 2, isDemo: false), .unclear)
        // Ältere Antworten ohne das Feld behaupten nichts.
        XCTAssertEqual(try Fixture.plan(#"{"is_space":true,"space":{"name":"R"}}"#).sameSpace, .unclear)
    }

    /// „Ja, übernehmen“ ohne sicheren Vergleich: Das Foto wird behalten, eine Veränderung aber nicht behauptet.
    func testWithoutComparisonNothingIsClaimed() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true)])
        space.changes = ["alt"]
        space.applyAfter(try after("unclear"), photo: Data([1]), compared: false)
        XCTAssertEqual(space.changes, [])
        XCTAssertEqual(space.afterPhoto, Data([1]))
    }

    /// Nichts mehr zu tun und nichts Neues zu sehen ist beim Nachher-Foto eine gültige Antwort.
    func testEmptyAfterAnswerIsUsable() throws {
        let plan = try after("yes", changes: "")
        XCTAssertFalse(plan.isUsable)
        XCTAssertTrue(plan.isUsable(after: true))
    }

    // MARK: K3, K4 Wieder öffnen, streichen

    func testUntickingOrAddingReopensAFinishedRoom() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true)])
        space.applyAfter(try after("yes"), photo: Data([1]), compared: true)
        space.toggleDone(taskID: "1|A")
        XCTAssertFalse(space.isFinished)
        space.toggleDone(taskID: "1|A")
        XCTAssertTrue(space.isFinished)
        space.add(PlanTask(title: "Neu", zone: "A", isOwn: true))
        XCTAssertFalse(space.isFinished)
        space.strike(taskID: "Neu|A")
        XCTAssertTrue(space.isFinished)
    }

    /// Gestrichen ist nicht geschafft: Die Zone bleibt im Foto stehen.
    func testStrikingDoesNotMakeZonesDisappear() throws {
        let space = try room([PlanTask(title: "1", zone: "A", isDone: true), PlanTask(title: "2", zone: "B")])
        XCTAssertEqual(space.goneZones, ["A"])
        space.strike(taskID: "2|B")
        XCTAssertEqual(space.goneZones, ["A"], "B wurde nur gestrichen")
        space.strike(taskID: "1|A")
        XCTAssertEqual(space.goneZones, [])
        XCTAssertFalse(space.isAllDone, "ein leerer Plan ist nicht erledigt")
        XCTAssertNil(space.nextTask)
    }

    // MARK: K5 Uhr

    func testTimerSurvivesTheEndOfTheApp() throws {
        let store = try XCTUnwrap(UserDefaults(suiteName: "leichtraum.test.timer"))
        store.removePersistentDomain(forName: "leichtraum.test.timer")
        let space = try room([PlanTask(title: "1", zone: "A"), PlanTask(title: "2", zone: "B")])
        let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
        var run = TimerRun(space: space, task: space.tasks[1], total: 900, end: now.addingTimeInterval(600))
        run.checked = [0, 2]
        run.save(store)
        let back = try XCTUnwrap(TimerRun.load(store))
        XCTAssertEqual(back, run)
        XCTAssertEqual(back.left(at: now), 600)
        XCTAssertEqual(back.left(at: now.addingTimeInterval(5000)), 0)
        // Uhr des iPhones zurückgestellt: nie mehr als der ganze Block.
        XCTAssertEqual(back.left(at: now.addingTimeInterval(-5000)), 900)
        XCTAssertEqual(back.find(in: [space])?.task.title, "2")
        XCTAssertNil(back.find(in: []))
        space.setDone(taskID: "2|B", true)
        XCTAssertNil(back.find(in: [space]), "eine erledigte Aufgabe läuft nicht weiter")
        run.pausedLeft = 42
        XCTAssertEqual(run.left(at: now.addingTimeInterval(5000)), 42)
        TimerRun.clear(store)
        XCTAssertNil(TimerRun.load(store))
    }

    /// Limit am Knopf gewählt: Knopf und Uhr nehmen dieselbe Zeit; ohne Wahl gilt der Fragebogen.
    func testChosenLimitSetsButtonAndClock() {
        let store = UserDefaults.standard, before = store.integer(forKey: AppRecipe.limitKey)
        defer { store.set(before, forKey: AppRecipe.limitKey) }
        let long = PlanTask(title: "1", zone: "A", minutesMin: 40, minutesMax: 90)
        store.set(5, forKey: AppRecipe.limitKey)
        XCTAssertEqual(AppRecipe.blockMinutes(long), 5)
        XCTAssertEqual(AppRecipe.blockMinutes(long, limit: 15), 15)
        store.set(0, forKey: AppRecipe.limitKey)
        XCTAssertEqual(AppRecipe.sessionMinutes, OnboardingStore.load().int("minutes") ?? 15)
    }

    // MARK: Tägliche Erinnerung

    func testReminderIsOfferedOnce() {
        XCTAssertTrue(DailyReminder.offers(isOn: false, offeredBefore: false, ranClock: true, promise: .ifAllowed))
        XCTAssertTrue(DailyReminder.offers(isOn: false, offeredBefore: false, ranClock: true, promise: .sure))
        XCTAssertFalse(DailyReminder.offers(isOn: false, offeredBefore: true, ranClock: true, promise: .sure), "nur einmal")
        XCTAssertFalse(DailyReminder.offers(isOn: true, offeredBefore: false, ranClock: true, promise: .sure), "schon an")
        XCTAssertFalse(DailyReminder.offers(isOn: false, offeredBefore: false, ranClock: false, promise: .sure), "„Schon erledigt“ ist kein Block")
        XCTAssertFalse(DailyReminder.offers(isOn: false, offeredBefore: false, ranClock: true, promise: .none), "abgelehnt: nichts zusagen")
    }

    // MARK: Erster Start

    @MainActor
    func testIntroLeadsStraightToTheCamera() {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        var steps = 0
        PlanIntroView.finish(core, hasSpaces: false) { steps += 1 }
        XCTAssertTrue(core.wantsImmediateScan)
        PlanIntroView.finish(core, hasSpaces: true) { steps += 1 }
        XCTAssertFalse(core.wantsImmediateScan, "Fragen nur neu beantwortet: zurück zu „Heute“")
        XCTAssertEqual(steps, 2)
    }

    /// Zeit um und geschlossen: Der ganze Block zählt.
    func testElapsedTimeCounts() {
        XCTAssertEqual(TimerRun.minutes(total: 900, left: 0), 15)
        XCTAssertEqual(TimerRun.minutes(total: 900, left: 300), 10)
        XCTAssertEqual(TimerRun.minutes(total: 900, left: 899), 1)
    }

    // MARK: K9 Was immer bleibt

    func testKeepListCanBeSeenAndCleared() throws {
        let before = AppRecipe.alwaysKeep
        defer { AppRecipe.alwaysKeep = before }
        AppRecipe.alwaysKeep = []
        // In der Sprache der App: Fremde Wörter kennt ihre Harmlos-Liste nicht.
        let space = Space(plan: try Fixture.demo("DemoPlan", AppText.language), photo: nil)
        let box = try XCTUnwrap(space.items.first { $0.suggestion == .trash })
        space.decide(box.id, .keep)
        XCTAssertEqual(AppRecipe.alwaysKeep, [box.name])
        AppRecipe.noteKeep(box.name, false)
        XCTAssertEqual(AppRecipe.alwaysKeep, [])
    }

    /// Verschickt werden höchstens 300 Zeichen, die neuesten Namen zuerst, keiner halb.
    func testOnlyWholeNamesAreSent() {
        let names = (1...60).map { "Ding Nummer \($0)" }
        let hint = AppRecipe.keepHint(names)
        XCTAssertLessThanOrEqual(hint.count, 300)
        XCTAssertTrue(hint.hasPrefix("Ding Nummer 60, Ding Nummer 59"))
        XCTAssertTrue(hint.components(separatedBy: ", ").allSatisfy(names.contains))
        XCTAssertEqual(AppRecipe.keepHint([]), "")
    }

    // MARK: K11 Vorlesen

    func testVoiceSpeaksTheLanguageOfTheApp() {
        XCTAssertEqual(AppText.voice(language: "de", preferred: ["tr-TR", "de-AT"]), "de-AT")
        XCTAssertEqual(AppText.voice(language: "de", preferred: ["tr-TR"]), "de-DE")
        XCTAssertEqual(AppText.voice(language: "pl", preferred: ["de-DE"]), "pl-PL")
        for language in Fixture.languages { XCTAssertTrue(AppText.voice(language: language, preferred: []).hasPrefix(language)) }
    }

    // MARK: Zufall

    /// Viele zufällige Schritte an einem Raum: Es gilt immer, was der Bildschirm behauptet.
    func testRandomStepsKeepTheRoomHonest() throws {
        for seed in 1...Dice.rounds(120) {
            var dice = Dice(seed)
            let space = try room([PlanTask(title: "1", zone: "A"), PlanTask(title: "2", zone: "B")])
            for step in 0..<40 {
                let label = "Start \(seed), Schritt \(step)"
                let any = space.tasks.randomElement(using: &dice)
                let wasFinished = space.isFinished
                switch Int.random(in: 0...5, using: &dice) {
                case 0: space.add(PlanTask(title: "\(Int.random(in: 1...6, using: &dice))", zone: ["A", "B"].randomElement(using: &dice)!, isOwn: true))
                    XCTAssertFalse(space.isFinished, label)
                case 1: if let any { space.strike(taskID: any.id) }
                case 2, 3: if let any { space.toggleDone(taskID: any.id) }
                case 4:
                    let same = ["yes", "no", "unclear"].randomElement(using: &dice)!
                    let more = Bool.random(using: &dice) ? #"{"title":"\#(Int.random(in: 1...6, using: &dice))","zone":"A"}"# : ""
                    space.applyAfter(try after(same, tasks: more), photo: Data([1]), compared: same == "yes")
                    XCTAssertEqual(space.changes.isEmpty, same != "yes", label)
                default: space.afterPhoto = nil; space.changes = []; space.finishedAt = nil
                }
                if space.isFinished {
                    XCTAssertEqual(space.openTasks, 0, label)
                    XCTAssertNotNil(space.afterPhoto, label)
                    if !wasFinished { XCTAssertFalse(space.tasks.isEmpty, label) }
                }
                XCTAssertEqual(space.isAllDone, !space.tasks.isEmpty && space.openTasks == 0, label)
                for zone in space.goneZones {
                    XCTAssertFalse(space.tasks.contains { $0.zone == zone && !$0.isDone }, label)
                }
                if space.tasks.isEmpty { XCTAssertTrue(space.goneZones.isEmpty, label) }
                XCTAssertEqual(Set(space.tasks.map(\.id)).count, space.tasks.count, "\(label): zwei gleiche Aufgaben")
            }
        }
    }
}

/// Stand je Zone und das eine Angebot nach dem ersten Plan.
final class ZonenStandUndAngebotTests: XCTestCase {
    func testZoneStateFollowsTheCheckMarks() {
        var tasks = [PlanTask(title: "1", zone: "A"), PlanTask(title: "2", zone: "A"), PlanTask(title: "3", zone: "B")]
        XCTAssertEqual(Tally.zoneState("A", tasks: tasks), .open)
        tasks[0].isDone = true
        XCTAssertEqual(Tally.zoneState("A", tasks: tasks), .started)
        tasks[1].isDone = true
        XCTAssertEqual(Tally.zoneState("A", tasks: tasks), .done)
        XCTAssertEqual(Tally.zoneState("B", tasks: tasks), .open)
    }

    func testFirstOfferComesOnceAndOnlyWithPrices() throws {
        let name = "leichtraum.tests.firstOffer"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(FirstOffer.claim(hasAccess: false, hasProducts: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.claim(hasAccess: true, hasProducts: true, defaults: defaults))
        XCTAssertTrue(FirstOffer.claim(hasAccess: false, hasProducts: true, defaults: defaults))
        XCTAssertFalse(FirstOffer.claim(hasAccess: false, hasProducts: true, defaults: defaults))
        defaults.removePersistentDomain(forName: name)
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

    /// Erste Seite: Auf dem kleinen iPhone wird das Foto flacher und bleibt ganz im Bild.
    @MainActor
    func testWelcomePhotoLeavesRoomForTheText() {
        let photo = CGSize(width: 1024, height: 1250), page = CGSize(width: 375, height: 569)
        let normal = WelcomePage.photoPart(photo, page: page, isLarge: false)
        let large = WelcomePage.photoPart(photo, page: page, isLarge: true)
        XCTAssertLessThan(normal, 1)
        XCTAssertLessThan(large, normal)
        for part in [normal, large, 1] {
            let top = WelcomePage.photoTop(part)
            XCTAssertGreaterThanOrEqual(top, 0)
            XCTAssertLessThanOrEqual(top + part, 1.0001)
        }
    }
}
