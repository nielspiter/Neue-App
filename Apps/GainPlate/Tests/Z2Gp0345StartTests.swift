import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0345 (Bündel 4 „Erste fünf Minuten“): Teststart schließt das Premium-Blatt und führt zur Kamera, ruhige
/// Bestätigung, zweites Willkommen in Stufe 2 aus, Beleg der ersten Mahlzeit länger, Abzeichen erst nach der
/// Vollbild-Seite, Karte „Neu: dein Sollbereich“ nicht für Neue, Foto-Kurzanleitung nur per Vorschau-Schalter aus.
/// Altersgrenze, Essstörungs-Frage und Zustimmung zur KI-Auswertung bleiben unverändert.
final class Z2Gp0345StartTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent("Sources").appendingPathComponent(path), encoding: .utf8)
    }

    private func defaults(_ name: String) throws -> UserDefaults {
        let d = try XCTUnwrap(UserDefaults(suiteName: name))
        d.removePersistentDomain(forName: name)
        return d
    }

    // MARK: 1 + 2: Blatt schließt sich nach dem Teststart, danach die Kamera

    func testSheetClosesOnlyWithAccessAndOpenSheet() {
        XCTAssertTrue(Z2TrialStart.closesSheet(hasAccess: true, open: .photoEstimate))
        XCTAssertTrue(Z2TrialStart.closesSheet(hasAccess: true, open: .weekPlan))
        XCTAssertFalse(Z2TrialStart.closesSheet(hasAccess: false, open: .photoEstimate))
        XCTAssertFalse(Z2TrialStart.closesSheet(hasAccess: true, open: nil))
        XCTAssertGreaterThanOrEqual(Z2TrialStart.closeDelay, 1.5, "Bestätigung muss lesbar sein")
        XCTAssertLessThanOrEqual(Z2TrialStart.closeDelay, 3, "kein langes Warten")
    }

    func testCameraOnlyAfterPhotoSheetWhenEstimateMayStart() {
        XCTAssertTrue(Z2TrialStart.opensCamera(after: .photoEstimate, start: .allowed))
        XCTAssertFalse(Z2TrialStart.opensCamera(after: .photoEstimate, start: .premiumNeeded))
        XCTAssertFalse(Z2TrialStart.opensCamera(after: .photoEstimate, start: .dailyCapReached))
        XCTAssertFalse(Z2TrialStart.opensCamera(after: .weekPlan, start: .allowed))
        XCTAssertFalse(Z2TrialStart.opensCamera(after: nil, start: .allowed))
    }

    func testRootViewWiring() throws {
        let rootView = try source("Views/RootView.swift")
        XCTAssertTrue(rootView.contains(".onChange(of: core.purchases.hasAccess) { _, has in"))
        XCTAssertTrue(rootView.contains("guard Z2TrialStart.closesSheet(hasAccess: has, open: premiumInfo) else { return }"))
        XCTAssertTrue(rootView.contains("trialStartFeature = premiumInfo"))
        XCTAssertTrue(rootView.contains(".sheet(item: $premiumInfo, onDismiss: {"))
        // Das Blatt schließt sich selbst (bei allen Aufrufern), sobald Zugang da ist.
        let views = try source("Views/PremiumViews.swift")
        XCTAssertTrue(views.contains(".task(id: core.purchases.hasAccess) {"))
        XCTAssertTrue(views.contains("guard Z2TrialStart.closesSheet(hasAccess: core.purchases.hasAccess, open: feature) else { return }"))
        XCTAssertTrue(views.contains("try await Task.sleep(nanoseconds: Z2TrialStart.closeDelayNanoseconds)"))
        XCTAssertTrue(rootView.contains("if Z2TrialStart.opensCamera(after: feature, start: PremiumGate.estimateStart(core)) { openScan() }"))
        // Die Kamera öffnet über denselben Weg wie die Mitte: Zustimmung zur KI fragt weiter der Kern vor dem Senden.
        XCTAssertTrue(rootView.contains("private func openScan()"))
    }

    // MARK: 3: ruhige Bestätigung

    func testConfirmationIsCalmAndInBothLanguages() throws {
        XCTAssertEqual(Z2TrialStart.confirmation(inTrial: true), T("gp345.access.trial"))
        XCTAssertEqual(Z2TrialStart.confirmation(inTrial: false), T("gp345.access.premium"))
        XCTAssertNotEqual(Z2TrialStart.confirmation(inTrial: true), Z2TrialStart.confirmation(inTrial: false))
        for language in ["de", "en"] {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(language).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in ["gp345.access.trial", "gp345.access.premium", "gp345.first.meal", "gp345.skipPhotoIntro"] {
                let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }, "\(language): \(key)")
                XCTAssertFalse(line.contains("!"), "\(language): \(key) ohne Ausrufezeichen")
                XCTAssertFalse(line.lowercased().contains("garant"), "\(language): \(key) ohne Versprechen")
            }
        }
        let views = try source("Views/PremiumViews.swift")
        XCTAssertTrue(views.contains("if access {"))
        XCTAssertTrue(views.contains("accessConfirmation"))
        XCTAssertTrue(views.contains("Z2TrialStart.confirmation(inTrial: accessInTrial ?? TrialStatus.isInTrial)"))
        XCTAssertTrue(views.contains("UIAccessibility.post(notification: .announcement, argument: Z2TrialStart.confirmation("))
    }

    // MARK: 4: zweites Willkommen in Stufe 2 aus, Schutz unverändert

    func testWelcomeRule() {
        XCTAssertTrue(Z2StartWelcome.hides(stage2: true, decided: nil, savedIndex: 0, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.hides(stage2: true, decided: nil, savedIndex: 4, screenshotQuestion: 0),
                       "begonnener Fragebogen: Seitenzahl darf nicht verrutschen (Altersgrenze)")
        XCTAssertTrue(Z2StartWelcome.hides(stage2: true, decided: true, savedIndex: 7, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.hides(stage2: true, decided: false, savedIndex: 0, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.hides(stage2: false, decided: true, savedIndex: 0, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.hides(stage2: true, decided: true, savedIndex: 0, screenshotQuestion: 3),
                       "Bildschirmfotos behalten ihre Seitenzahlen")
        XCTAssertTrue(Z2StartWelcome.storesDecision(stage2: true, decided: nil, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.storesDecision(stage2: true, decided: true, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.storesDecision(stage2: false, decided: nil, screenshotQuestion: 0))
        XCTAssertFalse(Z2StartWelcome.storesDecision(stage2: true, decided: nil, screenshotQuestion: 2))
    }

    func testWelcomeDecisionIsStoredOnce() throws {
        let d = try defaults("test.gp345.welcome")
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2StartWelcome.hidesNow(defaults: d))
        XCTAssertEqual(d.object(forKey: Z2StartWelcome.decisionKey) as? Bool, true)
        // Nach der ersten Antwort steht der Kern bei Seite 1: die Entscheidung bleibt, die Liste verrutscht nicht.
        d.set(1, forKey: Z2StartWelcome.coreIndexKey)
        XCTAssertTrue(Z2StartWelcome.hidesNow(defaults: d))

        let started = try defaults("test.gp345.welcome.started")
        started.set(true, forKey: NewSurface.defaultsKey)
        started.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        started.set(5, forKey: Z2StartWelcome.coreIndexKey)
        XCTAssertFalse(Z2StartWelcome.hidesNow(defaults: started))
        XCTAssertEqual(started.object(forKey: Z2StartWelcome.decisionKey) as? Bool, false)

        let stage1 = try defaults("test.gp345.welcome.stage1")
        stage1.set(true, forKey: NewSurface.defaultsKey)
        stage1.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2StartWelcome.hidesNow(defaults: stage1))
        XCTAssertNil(stage1.object(forKey: Z2StartWelcome.decisionKey))
        XCTAssertEqual(Z2StartWelcome.coreIndexKey, FirstStart.coreIndexKey)
    }

    func testWelcomePageKeepsContentAndOnlyAddsTheCondition() throws {
        let base: OnboardingQuestion = Recipe.questions[0]
        XCTAssertEqual(base.id, "welcome")
        let shown = Z2StartWelcome.page(base, hidden: { false })
        let hidden = Z2StartWelcome.page(base, hidden: { true })
        let answers = OnboardingAnswers()
        XCTAssertTrue(shown.isVisible(answers))
        XCTAssertFalse(hidden.isVisible(answers))
        XCTAssertEqual(shown.id, base.id)
        XCTAssertEqual(shown.title, base.title)
        XCTAssertEqual(shown.subtitle, base.subtitle)
        XCTAssertEqual(shown.isSkippable, base.isSkippable)
        let file = try source("NewQuestionnaire.swift")
        XCTAssertTrue(file.contains("Z2StartWelcome.page(Recipe.questions[0]),"))
        XCTAssertFalse(file.contains("            Recipe.questions[0],\n"))
    }

    func testSafetyPagesStayUnchangedAndInPlace() {
        let questions: [OnboardingQuestion] = NewQuestionnaire.questions
        let ids: [String] = questions.map(\.id)
        XCTAssertEqual(ids.first, "welcome", "Seite bleibt in der Liste, nur unsichtbar")
        XCTAssertEqual(ids, ["welcome", Z2StartExtras.languageID, "goal", "motivation", "sex", "birthYear", "height", "weight",
                             "target", "activity", "trainingDays", "pace", Z2StartExtras.sourceID, "otherApps", "hurdles",
                             "diet", "wishes", "loseHealth", "edHistory", "healthConnect", Z2Activity.burnedAnswerID])
        let birth = questions.first { $0.id == "birthYear" }
        if case .birthYear? = birth?.kind {} else { XCTFail("Geburtsjahr-Seite (Altersgrenze) fehlt") }
        XCTAssertEqual(Recipe.config.minimumAge, 18)
        let ed = questions.first { $0.id == "edHistory" }
        XCTAssertEqual(ed?.isVisible(OnboardingAnswers()), true, "Essstörungs-Frage immer sichtbar")
        XCTAssertTrue(Recipe.config.showsEatingDisorderHelp)
        XCTAssertNotNil(Recipe.config.texts["consent.agree"])
    }

    // MARK: 5: erste Mahlzeit

    func testFirstMealReceiptStaysLongerAndOthersUnchanged() {
        XCTAssertGreaterThanOrEqual(Z2FirstMeal.closeDelay(firstMeal: true, celebrate: false), 3)
        XCTAssertGreaterThanOrEqual(Z2FirstMeal.closeDelay(firstMeal: true, celebrate: true), 3)
        XCTAssertEqual(Z2FirstMeal.closeDelay(firstMeal: false, celebrate: false), 1.4, accuracy: 0.001)
        XCTAssertEqual(Z2FirstMeal.closeDelay(firstMeal: false, celebrate: true), 2.2, accuracy: 0.001)
        XCTAssertEqual(Z2FirstMeal.closeDelayNanoseconds(firstMeal: false, celebrate: false), 1_400_000_000)
        XCTAssertTrue(Z2FirstMeal.holdsBadge(coverOpen: true))
        XCTAssertFalse(Z2FirstMeal.holdsBadge(coverOpen: false))
    }

    func testFirstMealAndBadgeWiring() throws {
        let result = try source("Views/MealResultView.swift")
        XCTAssertTrue(result.contains("Z2FirstMeal.closeDelayNanoseconds(firstMeal: isFirstMeal, celebrate: celebrate)"))
        XCTAssertTrue(result.contains("firstMealBooked = isFirstMeal"))
        XCTAssertTrue(result.contains("Text(T(\"gp345.first.meal\"))"))
        XCTAssertFalse(result.contains("celebrate ? 2_200_000_000 : 1_400_000_000"))
        let rootView = try source("Views/RootView.swift")
        XCTAssertTrue(rootView.contains("Z2FirstMeal.holdsBadge(coverOpen: showScan || resumeScan != nil)"))
        XCTAssertTrue(rootView.contains(".fullScreenCover(item: $resumeScan, onDismiss: { releaseHeldBadge() })"))
        XCTAssertEqual(rootView.components(separatedBy: "releaseHeldBadge()").count - 1, 3, "Aufruf in beiden Vollbild-Seiten")
    }

    // MARK: 6: Karte „Neu: dein Sollbereich“

    func testRangeIntroOnlyForExistingUsers() throws {
        XCTAssertTrue(Z2StartDone.marksRangeIntroSeen(hadPlan: false))
        XCTAssertFalse(Z2StartDone.marksRangeIntroSeen(hadPlan: true))
        let d = try defaults("test.gp345.rangeIntro")
        Z2StartDone.applyRangeIntro(hadPlan: true, defaults: d)
        XCTAssertFalse(d.bool(forKey: Z2RangeIntro.seenKey), "Bestandsnutzer sehen die Karte weiter")
        Z2StartDone.applyRangeIntro(hadPlan: false, defaults: d)
        XCTAssertTrue(d.bool(forKey: Z2RangeIntro.seenKey))
        let app = try source("GainPlateApp.swift")
        let call = try XCTUnwrap(app.range(of: "Z2StartDone.applyRangeIntro(hadPlan: planStore.plan != nil)"))
        let assign = try XCTUnwrap(app.range(of: "planStore.plan = OwnTargets.afterQuestionnaire("))
        XCTAssertLessThan(call.lowerBound, assign.lowerBound, "vor dem Setzen des Plans prüfen, ob schon einer da war")
    }

    // MARK: 7: Foto-Kurzanleitung nur per Vorschau-Schalter aus

    func testSkipPhotoIntroIsPreviewOnlyAndOffByDefault() throws {
        let d = try defaults("test.gp345.photoIntro")
        XCTAssertEqual(Z2PreviewFlags.skipPhotoIntroKey, "gp.preview.skipPhotoIntro")
        XCTAssertFalse(Z2PreviewFlags.skipPhotoIntro(defaults: d))
        XCTAssertTrue(NewSurfacePrefs.needsPhotoIntro(newSurface: true, defaults: d))
        d.set(true, forKey: Z2PreviewFlags.skipPhotoIntroKey)
        XCTAssertFalse(NewSurfacePrefs.needsPhotoIntro(newSurface: true, defaults: d))
        XCTAssertTrue(AppDataWipe.removes(Z2PreviewFlags.skipPhotoIntroKey))
        let page = try source("Views/Z2PreviewPage.swift")
        XCTAssertTrue(page.contains("@AppStorage(Z2PreviewFlags.skipPhotoIntroKey) private var skipPhotoIntro = false"))
        XCTAssertTrue(page.contains("Toggle(T(\"gp345.skipPhotoIntro\"), isOn: $skipPhotoIntro)"))
    }

    // MARK: 8: keine fremde App als Vorbild in den Kommentaren

    func testNoSourceNamesTheOtherAppAsModel() throws {
        let sources = root.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else { return XCTFail() }
        let brand = ["cal", "ai"].joined(separator: " ")
        let brandDash = ["cal", "ai"].joined(separator: "-")
        var checked = 0
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            let text = try String(contentsOf: url, encoding: .utf8).lowercased()
            XCTAssertFalse(text.contains(brand) || text.contains(brandDash), url.lastPathComponent)
        }
        XCTAssertGreaterThan(checked, 50)
    }

    // MARK: Prüfbefunde

    func testWelcomeDecisionTravelsWithTheSavedPage() {
        XCTAssertTrue(BackupSettings.includes(Z2StartWelcome.decisionKey), "mit core.onboarding.index gesichert")
    }

    func testFirstMealNudgeNotInProtection() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("if firstMealBooked, Protection.offersReminders(plan: planStore.plan) {"))
    }
}
