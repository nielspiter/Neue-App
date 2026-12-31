import ImageIO
import PhotoCore
import SwiftData
import UIKit
import XCTest
@testable import Wandklar

/// Mängel N1 bis N10 und K1 bis K11 aus der Nachprüfung vom 27.12.: Jeder Test scheitert am Stand davor.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func demo(_ change: (inout MoldAnalysis) -> Void = { _ in }) throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        var analysis = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
        change(&analysis)
        return analysis
    }

    private func memory() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }

    private func circle(_ radius: Double) -> Outline {
        Outline(points: (0..<48).map { step in
            let angle = Double(step) / 48 * 2 * .pi
            return CGPoint(x: 0.5 + radius * cos(angle), y: 0.5 + radius * sin(angle))
        }, aspect: 0.75)
    }

    private func spot(_ context: ModelContext, kind: FindingKind = .mold, _ areas: [Double], radii: [Double] = []) throws -> Spot {
        let spot = Spot(room: .bathroom, label: "", kind: kind)
        context.insert(spot)
        for (index, area) in areas.enumerated() {
            let analysis = try demo { $0.areaCm2 = area; $0.finding.kind = kind.rawValue; $0.moldLikely = kind == .mold }
            SpotStore.add(analysis, photo: Data([1]), outline: radii.indices.contains(index) ? circle(radii[index]) : nil,
                          date: PhotoDate(date: day((index - areas.count) * 7), source: .camera), to: spot, nextCheck: day(7), context: context)
        }
        return spot
    }

    // MARK: N1 Ohne Dienst-Adresse

    func testNoSampleResultForOwnPhotosWithoutAService() async throws {
        let name = "tests.nachpruefung.n1"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertNil(ScreenshotSupport.demoResult(defaults: defaults))
        defaults.set(true, forKey: "seedDemo")
        XCTAssertNil(ScreenshotSupport.demoResult(defaults: defaults))

        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil)
        let before = services.gate.freeScansUsed
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: ScreenshotSupport.demoResult(defaults: defaults))
        do {
            _ = try await client.analyze(MoldAnalysis.self, imagesJPEG: [Data([1, 2, 3])], context: [:])
            XCTFail("Ohne Adresse darf es kein Ergebnis geben")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
        XCTAssertEqual(services.gate.freeScansUsed, before)
        XCTAssertTrue(AppRecipe.coreTextKeys.contains("error.notConfigured"))
        XCTAssertNotEqual(T("core.error.notConfigured"), "core.error.notConfigured")
    }

    // MARK: N2 Eine Entscheidung für alles

    private func decide(_ analysis: MoldAnalysis, _ yes: [String], sensitive: Bool = false) -> RemovalDecision {
        RemovalDecision(.init(analysis: analysis, answers: Dictionary(uniqueKeysWithValues: yes.map { ($0, CauseCheck.Answer.yes) }), sensitive: sensitive))
    }

    func testAnswersPointingToWaterCallForProfessionals() throws {
        let analysis = try demo()
        XCTAssertEqual(decide(analysis, []).step, .selfRemoval)
        for yes in [["after_rain", "water_above", "summer_too"], ["floor_level"], ["after_rain"]] {
            let decision = decide(analysis, yes)
            XCTAssertEqual(decision.step, .professional(sensitive: false), "\(yes)")
            XCTAssertTrue(decision.needsProfessional)
            XCTAssertFalse(decision.allowsSelfRemoval)
            XCTAssertGreaterThanOrEqual(decision.urgency, .actSoon)
            XCTAssertTrue(decision.text.body.contains(T("result.pro.water")))
        }
    }

    /// Alle 19.683 Kombinationen, mit und ohne Ursachen aus dem Foto: Kein Widerspruch zwischen Ursache, Regel und Fahrplan,
    /// und Antworten machen die Empfehlung nie milder.
    func testEveryCombinationOfAnswersGivesOneDecision() throws {
        let ids = CauseCheck.questions.map(\.id)
        XCTAssertEqual(ids.count, 9)
        let options: [CauseCheck.Answer] = [.yes, .no, .unknown]
        let household = RemovalDecision(.init(analysis: try demo(), sensitive: true))
        XCTAssertFalse(household.allowsSelfRemoval)
        var blocked = 0, count = 0, failures: [String] = []
        for causes in [try demo().causes, []] {
            let analysis = try demo { $0.causes = causes }
            for number in 0..<19_683 {
                var rest = number, answers: [String: CauseCheck.Answer] = [:]
                for id in ids { answers[id] = options[rest % 3]; rest /= 3 }
                let ranked = CauseCheck.rank(ai: causes, answers: answers)
                let water = ranked.filter { $0.cause == .leak || $0.cause == .risingDamp }.reduce(0) { $0 + $1.percent }
                let first = ranked.first.map { $0.cause == .leak || $0.cause == .risingDamp } ?? false
                let must = first || water >= 40 || answers["after_rain"] == .yes || answers["floor_level"] == .yes
                let decision = RemovalDecision(.init(analysis: analysis, answers: answers, sensitive: false))
                count += 1
                if must { blocked += 1 }
                let consistent = decision.needsProfessional == must && decision.allowsSelfRemoval == !must
                    && (decision.step == .selfRemoval) == !must && (decision.noteForAI == nil) == !must
                    && (!must || decision.urgency >= .actSoon)
                if !consistent { failures.append("\(answers)") }
            }
        }
        XCTAssertEqual(count, 39_366)
        XCTAssertGreaterThan(blocked, 0)
        XCTAssertTrue(failures.isEmpty, failures.prefix(3).joined(separator: "\n"))
        // Ein „Nein“ überall hebt nie auf, was das Foto verlangt.
        let large = try demo { $0.areaCm2 = 6000 }
        let no = Dictionary(uniqueKeysWithValues: ids.map { ($0, CauseCheck.Answer.no) })
        XCTAssertTrue(RemovalDecision(.init(analysis: large, answers: no, sensitive: false)).needsProfessional)
    }

    func testSpotAndRoadmapFollowTheAnswers() throws {
        let context = try memory()
        let spot = try spot(context, [400])
        XCTAssertEqual(spot.decision(sensitive: false)?.step, .selfRemoval)
        spot.causeAnswers = ["after_rain": .yes, "water_above": .yes, "summer_too": .yes]
        XCTAssertEqual(spot.decision(sensitive: false)?.step, .professional(sensitive: false))
        let facts = spot.facts(isTenant: true, sensitive: false, airingActive: false)
        XCTAssertTrue(facts.needsPro)
        let steps = SpotPlanner.steps(facts)
        XCTAssertTrue(steps.contains("pro"))
        XCTAssertFalse(steps.contains("remove"))
    }

    /// Eine Rückfrage macht den Befund zu denselben Fotos nie milder; das Folgefoto hebt den ersten Befund nicht auf.
    func testSecondOpinionNeverLoosens() throws {
        let strict = try demo { $0.areaCm2 = 6000; $0.depth = "into_material" }, mild = try demo()
        XCTAssertTrue(Rules.needsProfessional(mild.stricter(than: strict), sensitive: false))
        XCTAssertEqual(mild.stricter(than: mild), mild)
        let linked = FollowUpSheet.linked(mild, to: strict)
        XCTAssertEqual(linked.earlierInScan.count, 1)
        XCTAssertTrue(RemovalDecision(.init(analysis: linked, sensitive: false)).needsProfessional)
        let stored = try JSONDecoder().decode(MoldAnalysis.self, from: JSONEncoder().encode(linked))
        XCTAssertEqual(stored, linked)
    }

    // MARK: N3 Langsames Wachstum

    func testSlowGrowthIsNoticed() throws {
        let context = try memory()
        let spot = try spot(context, [300, 320, 340, 360], radii: [0.100, 0.115, 0.130, 0.150])
        XCTAssertEqual(spot.trend, .growing)
        XCTAssertFalse(spot.mayResolve)
        XCTAssertEqual(spot.strictest?.base.id, spot.first?.id)
        let first = try XCTUnwrap(spot.first)
        XCTAssertEqual(spot.trendLine, T("spots.trend.growing.unsure", first.date.shortDay))
        XCTAssertEqual(HomeHero.reason(spot, sensitive: false), .growing)
        // Einzelne Schritte dazwischen sind weder „gleich groß“ noch „gewachsen“.
        XCTAssertEqual(Growth.compare(.init(areaCm2: 0, outline: circle(0.100)), .init(areaCm2: 0, outline: circle(0.115))).trend, .unclear)
    }

    // MARK: N4 Wiederkehr

    func testReturningSpotNeedsProfessionals() throws {
        let context = try memory()
        // Seit P3: „Wieder da“ setzt voraus, dass die Stelle vorher schon einmal zu sehen war.
        let back = try spot(context, [400, 0, 500])
        XCTAssertEqual(back.trend, .returned)
        XCTAssertTrue(back.isReturned)
        XCTAssertEqual(back.trendLine, T("spots.trend.returned"))
        XCTAssertEqual(back.decision(sensitive: false)?.step, .professional(sensitive: false))
        XCTAssertEqual(HomeHero.reason(back, sensitive: false), .returned)

        // Spätere Fotos melden die Wiederkehr nicht jedes Mal neu und löschen keine erledigten Schritte.
        back.doneSteps = ["pro"]
        SpotStore.add(try demo { $0.areaCm2 = 500 }, photo: nil, date: PhotoDate(date: .now, source: .camera), to: back, nextCheck: day(7), context: context)
        XCTAssertEqual(back.doneSteps, ["pro"])
        XCTAssertEqual(back.decision(sensitive: false)?.step, .professionalDone)

        let done = try spot(context, [400])
        done.resolvedAt = .now
        done.landlordNotifiedAt = .now
        done.doneSteps = ["pro"]
        SpotStore.add(try demo(), photo: nil, date: PhotoDate(date: .now, source: .camera), to: done, nextCheck: day(7), context: context)
        XCTAssertFalse(done.isResolved)
        XCTAssertTrue(done.isReturned)
        XCTAssertNil(done.landlordNotifiedAt)
        XCTAssertTrue(done.doneSteps.isEmpty)
        XCTAssertFalse(try XCTUnwrap(done.decision(sensitive: false)).allowsSelfRemoval)
    }

    // MARK: N5 Aufnahmedatum

    private func jpeg(taken: String?) throws -> Data {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { UIColor.gray.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 40, height: 40)) }
        let data = NSMutableData()
        let target = try XCTUnwrap(CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil))
        let exif = taken.map { [kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: $0]] as CFDictionary }
        CGImageDestinationAddImage(target, try XCTUnwrap(image.cgImage), exif)
        XCTAssertTrue(CGImageDestinationFinalize(target))
        return data as Data
    }

    func testDateIsReadFromThePhotoAndUsedInOrderAndLetter() throws {
        let taken = try XCTUnwrap(PhotoDate.read(from: jpeg(taken: "2026:10:12 18:03:20"), now: Date(timeIntervalSince1970: 1_798_000_000)))
        XCTAssertEqual(taken.source, .exif)
        XCTAssertEqual(Calendar.current.dateComponents([.year, .month, .day], from: taken.date), DateComponents(year: 2026, month: 10, day: 12))
        XCTAssertNil(PhotoDate.read(from: try jpeg(taken: nil)))

        let context = try memory()
        let spot = Spot(room: .bathroom, label: "", kind: .mold)
        context.insert(spot)
        let analysis = try demo(), due = day(7)
        let now = SpotStore.add(analysis, photo: nil, date: PhotoDate(date: .now, source: .camera), to: spot, nextCheck: due, context: context)
        let past = PhotoDate(date: day(-60), source: .exif)
        let old = SpotStore.add(analysis, photo: nil, date: past, to: spot, nextCheck: day(1), context: context)
        XCTAssertEqual(spot.first?.id, old.id)
        XCTAssertEqual(spot.latest?.id, now.id)
        XCTAssertEqual(spot.nextCheckAt, due)
        XCTAssertTrue(DefectLetter.seenLine(firstSeen: old.date, confirmed: old.isDateConfirmed, count: 2).contains(past.date.longDay))
    }

    func testUnknownDateIsNeverStatedAsFact() throws {
        XCTAssertNil(PhotoDate(original: nil))
        XCTAssertNil(PhotoDate(original: "0000:00:00 00:00:00"))
        XCTAssertNil(PhotoDate(original: "2031:01:01 10:00:00", now: Date(timeIntervalSince1970: 1_798_000_000)))
        XCTAssertEqual(PhotoDate(original: "2026:10:12 18:00:00", offset: "+02:00", now: Date(timeIntervalSince1970: 1_798_000_000))?.date,
                       ISO8601DateFormatter().date(from: "2026-10-12T16:00:00Z"))
        // Ältere Fotos ohne Herkunft gelten als nicht bestätigt.
        let old = SpotCheck(analysis: try demo(), photo: nil)
        XCTAssertFalse(old.isDateConfirmed)
        let line = DefectLetter.seenLine(firstSeen: old.date, confirmed: old.isDateConfirmed, count: 1)
        XCTAssertEqual(line, T("letter.seen.one.saved", old.date.longDay))
        XCTAssertNotEqual(line, T("letter.seen.one", old.date.longDay))
        let photo = DefectPDF.Photo(image: UIImage(), date: old.date, areaCm2: 0, measured: false, dateConfirmed: false)
        XCTAssertEqual(DefectPDF.caption(photo), T("pdf.date.saved", old.date.mediumDay))
    }

    // MARK: N6 Foto ohne Netz

    func testFailedAnalysisKeepsThePhotoWithItsDate() throws {
        let context = try memory()
        let spot = try spot(context, [400])
        let used = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil).gate.freeScansUsed
        let date = PhotoDate(date: .now, source: .camera)
        let kept = SpotStore.add(nil, photo: Data([7]), date: date, to: spot, nextCheck: day(7), context: context)
        XCTAssertEqual(spot.checks.count, 2)
        XCTAssertEqual(kept.photo, Data([7]))
        XCTAssertEqual(kept.photoDate, date)
        XCTAssertFalse(kept.isRated)
        XCTAssertEqual(spot.unrated.map(\.id), [kept.id])
        XCTAssertEqual(CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil).gate.freeScansUsed, used)
        // Ohne Auswertung: kein „weg“, keine Anleitung, der alte Befund gilt weiter.
        XCTAssertEqual(spot.trend, .unknown)
        XCTAssertNotNil(spot.latestAnalysis)
        XCTAssertEqual(spot.decision(sensitive: false)?.step, .unratedPhoto)
        XCTAssertFalse(try XCTUnwrap(spot.decision(sensitive: false)).allowsSelfRemoval)
        // Nachholen trägt den Befund in dasselbe Foto ein.
        SpotStore.add(try demo(), photo: Data([8]), date: date, to: spot, replacing: kept, nextCheck: day(7), context: context)
        XCTAssertEqual(spot.checks.count, 2)
        XCTAssertTrue(kept.isRated)
        XCTAssertEqual(spot.decision(sensitive: false)?.step, .selfRemoval)

        // Eine neue Stelle mit unausgewertetem Foto ist noch keine freie Nachkontrolle.
        let fresh = Spot(room: .bedroom, label: "", kind: .other)
        context.insert(fresh)
        SpotStore.add(nil, photo: Data([9]), date: date, to: fresh, nextCheck: day(7), context: context)
        XCTAssertNil(fresh.decision(sensitive: false))
        XCTAssertFalse(AppRecipe.scanConfig(spot: fresh).isFreeOfCharge)
    }

    // MARK: N7 Folgefoto

    func testRequestedPhotoIsFree() {
        XCTAssertFalse(AppRecipe.scanConfig(spot: nil).isFreeOfCharge)
        // `isFreeOfCharge` schaltet im Kern Zähler und Bezahlseite ab, auch bei 3 von 3.
        XCTAssertTrue(AppRecipe.scanConfig(spot: nil, isFollowUp: true).isFreeOfCharge)
    }

    // MARK: Funktion FM1: ein Foto führt direkt zum Befund, Nah- und Raumfoto sind vorher wählbar

    func testFirstPhotoIsRatedRightAway() {
        for config in [AppRecipe.scanConfig(spot: nil, onMorePhotos: {}), AppRecipe.scanConfig(spot: nil, isFollowUp: true, onMorePhotos: {})] {
            XCTAssertTrue(config.autoAnalyzeAfterFirstShot, "Kein zusätzlicher Tipp „Auswerten“")
            XCTAssertTrue(config.checksPhotoQuality, "Ein unscharfes Foto wird abgefangen, bevor es etwas kostet")
            XCTAssertEqual(config.alternateEntries.map(\.title), [T("scan.more")])
        }
    }

    func testCloseUpAndRoomPhotoStayPossible() {
        var tapped = 0
        AppRecipe.scanConfig(spot: nil, onMorePhotos: { tapped += 1 }).alternateEntries.first?.action()
        XCTAssertEqual(tapped, 1)
        let more = AppRecipe.scanConfig(spot: nil, morePhotos: true, onMorePhotos: {})
        XCTAssertFalse(more.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(more.extraShots.count, 2)
        XCTAssertEqual(more.alternateEntries.map(\.title), [T("scan.single")])
    }

    // MARK: N8 Rückfrage

    func testBlockedSpotDoesNotSuggestRemoval() throws {
        let blocked = RemovalDecision(.init(analysis: try demo { $0.areaCm2 = 3800 }, sensitive: false))
        let free = RemovalDecision(.init(analysis: try demo(), sensitive: false))
        XCTAssertFalse(AskCard.suggestions(blocked).contains(T("ask.suggest.1")))
        XCTAssertTrue(AskCard.suggestions(free).contains(T("ask.suggest.1")))
        XCTAssertNotNil(blocked.noteForAI)
        XCTAssertTrue(blocked.warnsBeforeAnswer)
        XCTAssertNil(free.noteForAI)
        XCTAssertFalse(free.warnsBeforeAnswer)
    }

    // MARK: N9 PDF

    func testPDFKeepsProportionsAndRowsDoNotOverlap() {
        let sizes = [CGSize(width: 1024, height: 1536), CGSize(width: 1600, height: 1200), CGSize(width: 900, height: 1200)]
        let rows = DefectPDF.rows(sizes, width: 233.6, maxHeight: 260)
        XCTAssertEqual(rows.count, 2)
        for (size, drawn) in zip(sizes, rows.flatMap(\.photos)) {
            XCTAssertEqual(drawn.width / drawn.height, size.width / size.height, accuracy: 0.001)
            XCTAssertLessThanOrEqual(drawn.width, 233.7)
            XCTAssertLessThanOrEqual(drawn.height, 260.1)
        }
        XCTAssertEqual(rows[0].height, 260, accuracy: 0.1)
        for row in rows { XCTAssertEqual(row.height, row.photos.map(\.height).max()) }
    }

    // MARK: N10 Datenschutz-Datei

    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let root = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(root["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ category: String) -> [String] {
            types.first { $0["NSPrivacyAccessedAPIType"] as? String == category }?["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []
        }
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
    }

    // MARK: Kleine Mängel

    func testGearIsAlwaysNamed() {
        XCTAssertEqual(Rules.removalSafetyNotes.first, T("guide.safety.gear"))
        XCTAssertTrue(T("guide.safety.gear").contains("FFP2"))
    }

    func testUrgencyNeverContradictsProfessionals() throws {
        for change: (inout MoldAnalysis) -> Void in [{ $0.depth = "into_material" }, { $0.areaCm2 = 3800 }] {
            let decision = RemovalDecision(.init(analysis: try demo { $0.urgency = "observe"; change(&$0) }, sensitive: false))
            XCTAssertTrue(decision.needsProfessional)
            XCTAssertEqual(decision.urgency, .actSoon)
            XCTAssertEqual(decision.urgencyReason, T("urg.reason.pro"))
        }
        let damp = try demo { $0.finding.kind = FindingKind.dampStain.rawValue; $0.moldLikely = false; $0.urgency = "act_now" }
        XCTAssertEqual(RemovalDecision(.init(analysis: damp, sensitive: false)).step, .professional(sensitive: false))
    }

    func testWaterDamageMeansCallFirst() throws {
        let water = try demo { $0.finding.kind = FindingKind.waterDamage.rawValue }
        let steps = Rules.todaySteps(water, needsProfessional: true, isTenant: true)
        XCTAssertEqual(Array(steps.prefix(2)), [T("result.today.water"), T("result.today.water.tenant")])
        XCTAssertEqual(DefectLetter.suggestedDays(water: true), 3)
        XCTAssertTrue(DefectLetter.deadlineChoices(water: true).contains(3))
        XCTAssertEqual(DefectLetter.suggestedDays(water: false), 14)
    }

    func testLetterLanguageCanDiffer() {
        let german = Wandklar.AppLanguage.with("de") { T("letter.greeting") }, polish = Wandklar.AppLanguage.with("pl") { T("letter.greeting") }
        XCTAssertNotEqual(german, polish)
        XCTAssertEqual(Wandklar.AppLanguage.with("fr") { Wandklar.AppLanguage.currentCode }, "fr")
        XCTAssertNil(Wandklar.AppLanguage.scoped)
    }

    func testMissingLetterDetailsAreNamed() {
        XCTAssertEqual(DefectLetter.missingFields(name: " ", address: "", recipient: "", text: ""),
                       ["letter.sender.name", "letter.sender.address", "letter.recipient"])
        XCTAssertTrue(DefectLetter.missingFields(name: "A", address: "B", recipient: "C", text: "x").isEmpty)
        XCTAssertEqual(DefectLetter.missingFields(name: "A", address: "B", recipient: "C", text: T("letter.name")), ["letter.sender.name"])
    }

    func testDraftGetsTheCurrentPhotoCount() {
        let first = day(-30)
        let draft = ["Oben", DefectLetter.seenLine(firstSeen: first, confirmed: true, count: 1), "Eigener Satz"].joined(separator: "\n")
        let text = DefectLetter.refreshingPhotos(in: draft, firstSeen: first, confirmed: true, count: 3)
        XCTAssertEqual(text, ["Oben", DefectLetter.seenLine(firstSeen: first, confirmed: true, count: 3), "Eigener Satz"].joined(separator: "\n"))
        XCTAssertEqual(DefectLetter.refreshingPhotos(in: "Nur eigener Text", firstSeen: first, confirmed: true, count: 3), "Nur eigener Text")
    }

    /// Fachleute waren da: keine rote Warnung mehr, aber auch keine Anleitung und keine Entwarnung. Wächst es weiter, steht sie wieder da.
    func testProfessionalVisitEndsTheWarningOnly() throws {
        let analysis = try demo { $0.areaCm2 = 6000 }
        let done = RemovalDecision(.init(analysis: analysis, sensitive: false, professionalDone: true))
        XCTAssertEqual(done.step, .professionalDone)
        XCTAssertFalse(done.step.isWarning)
        XCTAssertFalse(done.awaitsProfessional)
        XCTAssertFalse(done.allowsSelfRemoval)
        // Auch an einer gewachsenen Stelle endet die Warnung mit dem Besuch; das nächste größere Foto bringt sie zurück.
        let context = try memory()
        let spot = try spot(context, [300, 900])
        XCTAssertEqual(spot.trend, .growing)
        spot.doneSteps = ["pro"]
        XCTAssertEqual(spot.decision(sensitive: false)?.step, .selfRemoval)
        let today = PhotoDate(date: .now, source: .camera)
        SpotStore.add(try demo { $0.areaCm2 = 2000 }, photo: nil, date: today, to: spot, nextCheck: day(7), context: context)
        XCTAssertFalse(spot.doneSteps.contains("pro"))
    }

    func testOneAnswerAloneIsOnlyPossible() {
        XCTAssertTrue(CauseCheck.rank(ai: [], answers: [:]).isEmpty)
        for question in CauseCheck.questions {
            for item in CauseCheck.rank(ai: [], answers: [question.id: .yes]) { XCTAssertNotEqual(item.level, .likely, question.id) }
        }
    }
}
