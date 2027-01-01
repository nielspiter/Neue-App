import XCTest
import SwiftData
import UserNotifications
import Vision
import PhotoCore
@testable import Pfotencheck

final class PfotencheckTests: XCTestCase {
    /// SwiftData-Objekte brauchen einen geladenen Speicher, hier nur im Arbeitsspeicher.
    private var store: ModelContainer?

    override func setUpWithError() throws {
        store = try ModelContainer(for: Pet.self, HealthCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() {
        store = nil
        super.tearDown()
    }

    private func demo() throws -> PetCheckAnalysis {
        try demo("DemoCheck", in: "de")
    }

    private func demo<Value: Decodable>(_ name: String, in language: String) throws -> Value {
        let url = try XCTUnwrap(bundle(language).url(forResource: name, withExtension: "json"), "\(name) fehlt in \(language)")
        return try JSONDecoder().decode(Value.self, from: Data(contentsOf: url))
    }

    private func bundle(_ language: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), "\(language).lproj fehlt")
        return try XCTUnwrap(Bundle(path: path))
    }

    /// Stellt die Sprache der App für einen Test um und danach zurück.
    private func inLanguage(_ code: String, _ work: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set(code, forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        try work()
    }

    private func check(_ area: BodyArea, _ urgency: Urgency, daysAgo: Int = 0, visited: Bool = false) throws -> HealthCheck {
        let date = Date().addingTimeInterval(-Double(daysAgo) * 86_400)
        let check = HealthCheck(date: date, pet: nil, area: area, urgency: urgency, analysis: try demo(), photo: nil)
        check.vetVisited = visited
        return check
    }

    private func spot(_ area: BodyArea, _ side: BodySide? = nil, _ point: CGPoint? = nil, photo: PhotoSpot? = nil, after: UUID? = nil) -> SpotKey {
        SpotKey(id: UUID(), followUpOf: after, area: area, side: side, point: point, photo: photo)
    }

    private func tapped(_ x: Double, _ y: Double, on portrait: String = "A") -> PhotoSpot {
        PhotoSpot(PhotoPoint(x: x, y: y), portrait: portrait, anchors: DemoPet.dogAnchors)
    }

    private func bello() throws -> Pet {
        let pet = Pet(name: "Bello", species: .dog, ageGroup: .adult)
        pet.apply(try XCTUnwrap(DemoPet.portrait(.dog)))
        return pet
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(Urgency(raw: analysis.urgency), .soon)
        XCTAssertEqual(analysis.possibleCauses.count, 3)
        XCTAssertFalse(analysis.warningSigns.isEmpty)
        XCTAssertEqual(analysis.bodyCondition.score, 0)
    }

    func testPoorPhotosAndFollowUpsDoNotCount() throws {
        var analysis = try demo()
        analysis.photoQuality = "good"
        XCTAssertTrue(Triage.countsAsCheck(analysis, isFollowUp: false))
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: true))
        analysis.photoQuality = "poor"
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: false))
        // Schlechtes Foto heißt trotzdem nie "nur beobachten".
        analysis.urgency = "watch"
        XCTAssertGreaterThanOrEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testAnswersTextForTheVet() {
        XCTAssertEqual(Triage.answersText(since: "", general: "", flags: ""), "")
        let text = Triage.answersText(since: "week", general: "quiet", flags: "bleeding")
        XCTAssertTrue(text.contains(T("report.since.week")))
        XCTAssertTrue(text.contains(T("report.general.quiet")))
        XCTAssertTrue(text.contains(T("flag.bleeding")))
    }

    func testRedFlagAlwaysMeansEmergency() {
        var session = CheckSession()
        session.flags = ["poison"]
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .emergency)
    }

    func testAnswersCanOnlyRaiseUrgency() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .watch)
        session.general = "ill"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .today)
        analysis.urgency = "emergency"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .emergency)
    }

    func testFragileAnimalsAreRatedStricter() {
        var session = CheckSession()
        session.general = "quiet"
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .soon)
        XCTAssertEqual(Triage.floor(session: session, species: .rabbit, ageGroup: .adult), .today)
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .senior), .today)
    }

    func testLongLastingProblemAndPoorPhotoAreNeverJustWatch() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        session.since = "week"
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .adult), .soon)
        analysis.photoQuality = "poor"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testUnknownUrgencyIsTreatedCarefully() {
        XCTAssertEqual(Urgency(raw: "irgendwas"), .soon)
        XCTAssertTrue(Urgency.emergency > .today && Urgency.today > .soon && Urgency.soon > .watch)
    }

    func testFollowUpDate() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertNil(Triage.followUpDate(from: start, days: 3, urgency: .emergency))
        XCTAssertNil(Triage.followUpDate(from: start, days: 0, urgency: .watch))
        let date = try? XCTUnwrap(Triage.followUpDate(from: start, days: 3, urgency: .soon))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: start, to: date ?? start).day, 3)
    }

    func testCheckupInterval() {
        let now = Date()
        XCTAssertNil(Triage.estimatedLastCheckup(answer: "unknown", now: now))
        let last = Triage.estimatedLastCheckup(answer: "lt12", now: now)
        let next = Triage.nextCheckup(last: last, ageGroup: .adult)
        XCTAssertNotNil(next)
        XCTAssertGreaterThan(next ?? now, now)
        XCTAssertEqual(Triage.checkupIntervalMonths(.senior), 6)
    }

    func testSpeciesSpecificRedFlags() {
        XCTAssertTrue(Triage.redFlags(for: .dog).contains { $0.id == "belly" })
        XCTAssertTrue(Triage.redFlags(for: .rabbit).contains { $0.id == "rabbit_food" })
        XCTAssertFalse(Triage.redFlags(for: .bird).contains { $0.id == "belly" })
        XCTAssertTrue(Triage.redFlags(for: .cat).contains { $0.id == "cat_food" })
    }

    func testToxinListFindsWholeAndCompoundWords() {
        XCTAssertEqual(FoodSafety.matches(in: ["Weintrauben, kernlos"], species: .dog).first?.id, "grapes")
        XCTAssertTrue(FoodSafety.matches(in: ["Zutaten: Traubenzucker, Schweinefleisch, Reis"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Kaugummi mit Xylitol"], species: .dog).first?.urgency, .emergency)
        XCTAssertEqual(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .cat).map(\.id), ["lily"])
        XCTAssertTrue(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Rotwein"], species: .dog).first?.id, "alcohol")
        XCTAssertTrue(FoodSafety.matches(in: ["Weinstein, Rumpsteak"], species: .dog).isEmpty, "kurze Wörter nur als ganzes Wort")
        XCTAssertEqual(FoodSafety.matches(in: ["ein Glas Wein"], species: .dog).first?.id, "alcohol")
    }

    func testListOnlyTightensTheAIVerdict() throws {
        let json = #"{"is_readable": true, "product": "Keks", "item_type": "human_food", "ingredients_read": ["Mehl", "Rosinen"], "dangers": [], "verdict": "fine", "summary": "", "note": ""}"#
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
        let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
        XCTAssertEqual(verdict.level, .dangerous)
        XCTAssertEqual(verdict.urgency, .emergency)
        let typedOnly = FoodVerdict.make(result: nil, typed: "Gurke", species: .dog)
        XCTAssertEqual(typedOnly.level, .unclear, "Die Liste allein sagt nie „unbedenklich“")
    }

    func testDemoFilesDecodeInAllLanguages() throws {
        for code in AppLang.codes {
            let check: PetCheckAnalysis = try demo("DemoCheck", in: code)
            XCTAssertTrue(check.isUsable, code)
            XCTAssertEqual(check.possibleCauses.count, 3, code)
            let food: FoodCheckResult = try demo("DemoFood", in: code)
            XCTAssertEqual(FoodVerdict.make(result: food, typed: "", species: .dog).level, .dangerous, code)
        }
    }

    func testMonthlyCheckFindsChangesAgainstOwnHistory() {
        let day: TimeInterval = 24 * 3600
        let created = Date(timeIntervalSince1970: 0)
        XCTAssertFalse(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(3 * day)))
        XCTAssertTrue(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(8 * day)))

        let first = CheckIn(date: created, appetite: "less", drinking: "normal", energy: "normal", weightKg: 10)
        XCTAssertEqual(MonthlyCheck.findings([first]), ["checkin.find.less"], "einmal weniger Appetit wird benannt, ist aber noch kein Muster")
        XCTAssertFalse(MonthlyCheck.isDue([first], petCreated: created, now: created.addingTimeInterval(20 * day)))

        let second = CheckIn(date: created.addingTimeInterval(31 * day), appetite: "less", drinking: "more", energy: "normal", weightKg: 8.8)
        let findings = MonthlyCheck.findings([first, second])
        XCTAssertEqual(findings.first, "checkin.find.drinking")
        XCTAssertTrue(findings.contains("checkin.find.appetite"))
        XCTAssertTrue(findings.contains("checkin.find.weightDown"))
    }

    // MARK: - Stand der Regeln, Alter im Ergebnis

    func testEmergencyRulesNameTheirDateInEveryLanguage() throws {
        for code in AppLang.codes {
            let text = try bundle(code).localizedString(forKey: "emergency.status", value: nil, table: nil)
            XCTAssertTrue(text.contains("2026"), code)
        }
    }

    @MainActor
    func testResultCaptionNamesTheGivenAge() {
        inLanguage("de") {
            XCTAssertEqual(CheckResultView.caption(name: "Bello", age: .senior, place: "Pfote"), "Bello (Älter), Pfote")
            XCTAssertEqual(CheckResultView.caption(name: nil, age: nil, place: "Pfote"), "Pfote")
        }
    }

    // MARK: - Sprachen

    func testEveryLanguageHasTheSameTexts() throws {
        func table(_ code: String) throws -> [String: String] {
            let url = try XCTUnwrap(bundle(code).url(forResource: "Localizable", withExtension: "strings"))
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            return try XCTUnwrap(plist as? [String: String])
        }
        let german = try table("de")
        XCTAssertGreaterThan(german.count, 300)
        for code in AppLang.codes {
            let other = try table(code)
            XCTAssertEqual(Set(other.keys), Set(german.keys), code)
            for (key, value) in other { XCTAssertFalse(value.trimmingCharacters(in: .whitespaces).isEmpty, "\(code): \(key)") }
        }
    }

    func testComposedTextKeysExist() {
        var keys: [String] = []
        for species in Species.allCases {
            keys.append("species.\(species.rawValue)")
            keys += Triage.redFlags(for: species).map { "flag.\($0.id)" }
            for flag in Triage.questions(for: species) + Triage.redFlags(for: species) { XCTAssertFalse(flag.title.hasPrefix("flag."), "\(species) \(flag.id)") }
        }
        keys += AgeGroup.allCases.map { "age.\($0.rawValue)" }
        for area in BodyArea.allCases { keys += ["area.\(area.rawValue)", "area.\(area.rawValue).hint"] }
        keys += ["area.coat.bird", "area.mouth.bird", "area.paw.bird", "area.coat.bird.hint", "area.paw.short", "area.paw.bird.short"]
        for urgency in Urgency.allCases {
            keys += ["urgency.\(urgency.rawValue)", "urgency.\(urgency.rawValue).short"]
            XCTAssertFalse(urgency.advice.hasPrefix("urgency."), urgency.rawValue)
        }
        for toxin in FoodSafety.toxins { keys += ["toxin.\(toxin.id)", "toxin.\(toxin.id).why"] }
        func add(_ prefix: String, _ names: [String]) {
            for name in names { keys.append(prefix + "." + name) }
        }
        add("region", ["head", "tail", "leg", "neck", "chest", "back", "hind", "belly", "flank", "wing"])
        add("sign", ["breathing", "belly", "fracture"])
        for score in 1...9 { XCTAssertFalse(BodyScore.short(score).hasPrefix("body."), "\(score)") }
        add("side", BodySide.allCases.map(\.rawValue))
        add("report.since", ["today", "days", "week"])
        add("report.general", ["normal", "quiet", "ill"])
        add("checkin.amount", ["less", "normal", "more"])
        add("checkin.energy", ["calmer", "normal", "restless"])
        add("likelihood", ["likely", "possible", "less_likely"])
        add("emergency.way", ["1", "2", "3", "4"])
        add("food.ate", ["emergency", "today", "unclear", "watch"])
        add("food.verdict", ["fine", "unclear", "caution", "dangerous"])
        for id in Triage.noteFlags + Triage.firstQuestions { keys.append("flag.\(id)") }
        keys += PoisonHelp.all.map(\.infoKey) + MonthlyCheck.mild
        add("checkin.noticed", ["now", "next", "watch"])
        add("care.kind", CareDate.Kind.allCases.map(\.rawValue))
        for key in keys { XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)") }
    }

    func testLanguageSwitchAndSingular() {
        inLanguage("de") {
            XCTAssertEqual(T("date.ago", 4), "vor 4 Tagen")
            XCTAssertEqual(T("date.ago", 1), "gestern")
        }
        inLanguage("fr") {
            XCTAssertEqual(AppLang.current, "fr")
            XCTAssertEqual(T("date.today"), "aujourd’hui")
        }
        XCTAssertEqual(AppLang.nativeName("fr"), "Français")
    }

    func testDaysAreCalendarDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 22)))
        let morning = evening.addingTimeInterval(10 * 3600)
        XCTAssertEqual(Dates.days(from: evening, to: morning, calendar: calendar), 1)
        XCTAssertEqual(Dates.days(from: morning, to: evening, calendar: calendar), -1)
    }

    // MARK: - Stellen am Tier

    func testTapFindsAreaAndSide() throws {
        let anchors = DemoPet.dogAnchors
        for (key, point) in anchors.points where ["eye", "ear", "paw", "mouth"].contains(String(key.prefix { $0 != "." })) {
            let hit = Spots.hit(point, anchors: anchors, current: .skin, side: nil, reach: 0.03)
            let parts = key.split(separator: ".").map(String.init)
            XCTAssertEqual(hit.area.rawValue, parts[0], key)
            XCTAssertEqual(hit.side?.rawValue, parts.count > 1 ? parts[1] : nil, key)
            XCTAssertNil(hit.point, "der erkannte Punkt genügt: \(key)")
        }
        // Mitten auf der Flanke liegt kein Punkt: eine freie Hautstelle genau dort.
        let flank = PhotoPoint(x: 0.6, y: 0.5)
        XCTAssertEqual(Spots.hit(flank, anchors: anchors, current: .eye, side: nil), Spots.Hit(area: .skin, side: nil, point: flank))
        XCTAssertEqual(Spots.hit(flank, anchors: anchors, current: .coat, side: nil).area, .coat)
        XCTAssertEqual(Spots.hit(PhotoPoint(x: -1, y: 4), anchors: anchors, current: .skin, side: nil).point, PhotoPoint(x: 0, y: 1))
    }

    func testSecondTapMovesThePoint() throws {
        let anchors = DemoPet.dogAnchors
        let mouth = try XCTUnwrap(anchors.points["mouth"])
        let beside = PhotoPoint(x: mouth.x + 0.01, y: mouth.y + 0.005)
        XCTAssertEqual(Spots.hit(beside, anchors: anchors, current: .mouth, side: nil).point, beside)
    }

    func testUnknownPointIsShownByTheUser() {
        // Vogel und Katze ohne erkannte Punkte: Es wird nichts geraten, der Nutzer zeigt selbst.
        let plain = PetAnchors(aspect: 1, subject: .full, head: nil, points: [:])
        XCTAssertNil(plain.point(.eye, side: .left))
        let tap = PhotoPoint(x: 0.4, y: 0.2)
        XCTAssertEqual(Spots.hit(tap, anchors: plain, current: .eye, side: .left), Spots.Hit(area: .eye, side: .left, point: tap))
        XCTAssertEqual(Spots.hit(tap, anchors: plain, current: .figure, side: nil).area, .skin)
    }

    func testLeftIsTheAnimalsLeft() throws {
        // Der Hund schaut in die Kamera: Sein linkes Ohr ist im Bild rechts.
        let anchors = DemoPet.dogAnchors
        let left = try XCTUnwrap(anchors.point(.ear, side: .left)), right = try XCTUnwrap(anchors.point(.ear, side: .right))
        XCTAssertGreaterThan(left.x, right.x)
    }

    func testRegionWordsMatchTheirPoints() {
        for species in Species.allCases {
            for region in Spots.regions(species) {
                let point = Spots.regionPoint(region, species: species)
                XCTAssertEqual(point.flatMap { Spots.region($0, species: species) }, region, "\(species) \(region)")
            }
        }
        XCTAssertEqual(Spots.region(CGPoint(x: 190, y: 90), species: .dog), "back")
        XCTAssertEqual(Spots.region(CGPoint(x: 180, y: 120), species: .bird), "wing")
        XCTAssertNil(Spots.region(CGPoint(x: 160, y: 120), species: .other))
    }

    func testSpotNames() {
        inLanguage("de") {
            XCTAssertEqual(Spots.name(area: .ear, side: .right, point: nil, photo: nil, species: .dog), "Ohr rechts")
            XCTAssertEqual(Spots.name(area: .skin, side: nil, point: CGPoint(x: 190, y: 118), photo: nil, species: .cat), "Haut, Flanke")
        }
        inLanguage("en") {
            XCTAssertEqual(Spots.name(area: .ear, side: .right, point: nil, photo: nil, species: .dog), "Ear, right")
        }
        XCTAssertEqual(Spots.areaName(.paw, .bird), T("area.paw.bird"))
    }

    func testPhotoSpotsAreComparedOnTheSamePhotoOnly() {
        XCTAssertTrue(Spots.same(spot(.skin, photo: tapped(0.6, 0.5)), spot(.skin, photo: tapped(0.62, 0.53))))
        XCTAssertFalse(Spots.same(spot(.skin, photo: tapped(0.6, 0.5)), spot(.skin, photo: tapped(0.6, 0.8))))
        XCTAssertFalse(Spots.same(spot(.skin, photo: tapped(0.6, 0.5)), spot(.skin, photo: tapped(0.6, 0.5, on: "B"))))
        XCTAssertFalse(Spots.same(spot(.skin, photo: tapped(0.6, 0.5)), spot(.skin)))
        let belly = Spots.regionPoint("belly", species: .dog)
        XCTAssertFalse(Spots.same(spot(.skin, nil, belly), spot(.skin, nil, belly)), "gleiches Wort heißt nicht gleiche Stelle")
    }

    // MARK: - Foto des Tiers

    func testOldChecksWithoutPhotoPoint() throws {
        let pet = try bello()
        let ear = try check(.ear, .soon)
        ear.sideRaw = "right"
        XCTAssertEqual(pet.photoPoint(ear), DemoPet.dogAnchors.points["ear.right"], "fester Punkt des Bereichs")
        let skin = try check(.skin, .soon)
        skin.spotX = 190
        skin.spotY = 118
        XCTAssertNil(pet.photoPoint(skin), "freie Stelle von der alten Körperlinie: kein Ring geraten")
        XCTAssertNil(Pet(name: "Mia", species: .cat, ageGroup: .adult).photoPoint(ear), "ohne Foto kein Punkt")
    }

    func testNewPortraitNeverMovesAnOldSpot() throws {
        let pet = try bello()
        let entry = try check(.skin, .soon)
        entry.photoSpot = pet.spot(at: PhotoPoint(x: 0.6, y: 0.5))
        XCTAssertEqual(pet.photoPoint(entry), PhotoPoint(x: 0.6, y: 0.5))
        pet.apply(try XCTUnwrap(DemoPet.portrait(.dog)))
        XCTAssertNil(pet.photoPoint(entry))
        XCTAssertNotNil(entry.photoSpot, "der alte Punkt bleibt gespeichert")
    }

    func testExamplePicturesLoad() throws {
        for name in ["demo-hund", "demo-katze", "demo-lefze", "demo-ohr", "demo-pfote", "demo-pfote-befund", "demo-pfote-ganz", "demo-pfote-ganz-kontrolle", "demo-pfote-kontrolle-nah", "demo-pfote-kontrolle", "demo-auge", "demo-auge-katze",
                     "demo-hund-kopf", "demo-sofa", "demo-garten", "demo-katze-fenster"] {
            XCTAssertNotNil(DemoPet.image(name), name)
        }
        for (name, anchors) in [("demo-hund-frei", DemoPet.dogAnchors), ("demo-katze-frei", DemoPet.catAnchors)] {
            let cut = try XCTUnwrap(DemoPet.image(name, "webp"))
            XCTAssertEqual(Double(cut.size.width / cut.size.height), anchors.aspect, accuracy: 0.01)
        }
        XCTAssertEqual(DemoPet.dogLook()?.isCutout, true)
        XCTAssertEqual(DemoPet.catLook()?.isCutout, true)
        for look in [try XCTUnwrap(DemoPet.sofaLook()), try XCTUnwrap(DemoPet.windowLook()), try XCTUnwrap(DemoPet.portraitLook())] {
            XCTAssertFalse(look.isCutout)
            XCTAssertEqual(Double(look.image.size.width / look.image.size.height), look.anchors.aspect, accuracy: 0.01)
        }
    }

    /// Runde Gesichter: Die Ohrspitzen liegen im Kreis, auch wenn der Ring noch etwas wegnimmt.
    func testRoundFacesKeepTheEars() throws {
        let dog = try XCTUnwrap(DemoPet.sofaLook()), cat = try XCTUnwrap(DemoPet.windowLook())
        // Außenpunkte der Ohren, am Foto gemessen.
        let tips: [(PetLook, [PhotoPoint])] = [
            (dog, [PhotoPoint(x: 461.0 / 1536, y: 190.0 / 1024), PhotoPoint(x: 973.0 / 1536, y: 165.0 / 1024)]),
            (cat, [PhotoPoint(x: 209.0 / 1040, y: 165.0 / 780), PhotoPoint(x: 422.0 / 1040, y: 175.0 / 780)])
        ]
        let circle = CGRect(x: 0, y: 0, width: 156, height: 156)
        for (look, points) in tips {
            let stage = PhotoStage.cover(circle, box: look.anchors.roundFace, aspect: look.anchors.aspect)
            for point in points {
                let place = stage.place(point)
                XCTAssertLessThan(hypot(place.x - 78, place.y - 78), 73)
            }
        }
    }

    /// Kleiner Kreis bei der Altersfrage: Ohren und Scheitel liegen ganz innerhalb des Rings (Innenrand 54 von 62).
    func testPortraitHeadIsWholeInTheSmallCircle() throws {
        let look = try XCTUnwrap(DemoPet.portraitLook())
        let stage = PhotoStage.cover(CGRect(x: 0, y: 0, width: 124, height: 124), box: look.anchors.roundFace, aspect: look.anchors.aspect)
        let tips = [PhotoPoint(x: 86.0 / 600, y: 195.0 / 600), PhotoPoint(x: 516.0 / 600, y: 195.0 / 600), PhotoPoint(x: 300.0 / 600, y: 143.0 / 600)]
        for tip in tips {
            let place = stage.place(tip)
            XCTAssertLessThan(hypot(place.x - 62, place.y - 62), 54)
        }
    }

    /// Große Schrift trennt „Tierarzt“ und „abgeheilt“ nicht; lange Wörter bekommen etwas kleinere Schrift.
    func testLargeTypeKeepsWordsWhole() {
        XCTAssertEqual(WholeWords.limit("In den nächsten Tagen zum Tierarzt", isTitle: true), .accessibility3)
        XCTAssertEqual(WholeWords.limit("Fast abgeheilt, aber noch leicht gerötet, vor 2 Tagen.", isTitle: false), .accessibility5)
        XCTAssertEqual(WholeWords.limit("Do weterynarza w najbliższych dniach", isTitle: true), .accessibility2)
        XCTAssertNil(WholeWords.limit("Zahnfleischentzündungen", isTitle: false), "passt nie in eine Zeile: Trennen ist besser als Abschneiden")
    }

    /// Große Schrift: Der Kopf beginnt unter dem Knopf für das andere Tier und bleibt ganz im Feld.
    func testLargeTextKeepsTheHeadBelowThePetButton() {
        let anchors = DemoPet.dogAnchors
        for width in [375.0, 393, 402, 440] {
            let size = CGSize(width: width, height: 216)
            let stage = PhotoStage.head(anchors, isCutout: true, in: size, below: 58)
            XCTAssertGreaterThanOrEqual(stage.frame.minY + stage.frame.height * anchors.face.rect.minY, 57.9, "\(width)")
            XCTAssertLessThanOrEqual(stage.frame.minY + stage.frame.height * anchors.face.rect.maxY, 216, "\(width)")
        }
    }

    func testStageMapsPointsThereAndBack() {
        let anchors = DemoPet.dogAnchors
        let size = CGSize(width: 393, height: 441)
        let box = CGRect(x: 163, y: 0, width: 230, height: 470)
        let stages = [PhotoStage.head(anchors, isCutout: true, in: size), .head(anchors, isCutout: false, in: size),
                      .whole(anchors, isCutout: true, in: box), .whole(anchors, isCutout: false, in: box)]
        for stage in stages {
            let back = stage.point(stage.place(PhotoPoint(x: 0.3, y: 0.7)))
            XCTAssertEqual(back.x, 0.3, accuracy: 0.0001)
            XCTAssertEqual(back.y, 0.7, accuracy: 0.0001)
            XCTAssertEqual(Double(stage.frame.width / stage.frame.height), anchors.aspect, accuracy: 0.001, "nie verzerrt")
        }
        // Der Kopf ist etwa 290 breit, der Körper reicht bis zum unteren Rand.
        XCTAssertEqual(stages[0].frame.width * anchors.face.rect.width, 290, accuracy: 3)
        XCTAssertGreaterThanOrEqual(stages[0].frame.minY + stages[0].frame.height * anchors.subject.rect.maxY, 440)
        let whole = stages[2]
        XCTAssertLessThanOrEqual(whole.frame.minX + whole.frame.width * anchors.subject.rect.maxX, box.maxX + 0.5)
    }

    func testEveryPointHasAName() {
        for anchors in [DemoPet.dogAnchors, DemoPet.catAnchors] {
            XCTAssertEqual(anchors.named.count, 7, "je zwei Ohren, Augen und Pfoten und das Maul")
        }
        var back = DemoPet.dogAnchors
        back.points["paw.left.back"] = PhotoPoint(x: 0.6, y: 0.9)
        XCTAssertEqual(back.named.count, 7, "die Hinterpfote zählt nur ohne Vorderpfote")
        back.points["paw.left"] = nil
        XCTAssertTrue(back.named.contains { $0.area == .paw && $0.side == .left && $0.point.x == 0.6 })
    }

    func testCloseUpAndPart() throws {
        let anchors = DemoPet.dogAnchors, box = CGRect(x: 100, y: 60, width: 190, height: 300)
        let close = try XCTUnwrap(PhotoStage.closeUp(anchors, in: box))
        XCTAssertEqual(close.frame.width * anchors.face.rect.width, 190, accuracy: 0.5)
        XCTAssertTrue(box.contains(close.place(try XCTUnwrap(anchors.points["mouth"]))))
        let leg = try XCTUnwrap(anchors.points["leg"]), paw = try XCTUnwrap(anchors.points["paw.left"])
        let whole = PhotoStage.whole(anchors, isCutout: true, in: box, alignment: .center)
        XCTAssertTrue(box.contains(whole.place(leg)))
        XCTAssertTrue(box.contains(whole.place(paw)), "im Notfall stehen die Beine ganz im Bild")
    }

    /// „Wo ist es?“: Die Linien zu den Augen kommen von oben über die Stirn und berühren kein Ohr.
    func testEyeLinesStayClearOfTheEars() throws {
        let size = CGSize(width: 393, height: 500)
        let box = CGRect(x: AnchorNames.room, y: 40, width: size.width - AnchorNames.room * 2, height: 424)
        for look in [try XCTUnwrap(DemoPet.dogLook()), try XCTUnwrap(DemoPet.catLook())] {
            let stage = PhotoStage.whole(look.anchors, isCutout: true, in: box, alignment: .center)
            let marks: [AnchorNames.Mark] = look.anchors.named.map { (area: $0.area, side: $0.side, at: stage.place($0.point), isOn: false) }
            let height = try XCTUnwrap(AnchorNames.eyeHeight(look, stage: stage))
            let items = AnchorNames.place(marks, in: size, eyesAt: height)
            let eyes = items.filter { $0.area == .eye }
            XCTAssertEqual(eyes.count, 2)
            let headTop: CGFloat = stage.frame.minY + stage.frame.height * look.anchors.face.rect.minY
            for eye in eyes {
                let via = try XCTUnwrap(eye.via)
                XCTAssertLessThan(via.y, headTop, "über dem Kopf")
                XCTAssertEqual(eye.isLeft, via.x > eye.target.x, "der Knick liegt zur Stirn hin")
                let ear = try XCTUnwrap(items.first { $0.area == .ear && $0.isLeft == eye.isLeft })
                XCTAssertGreaterThanOrEqual(ear.y - eye.y, 44)
            }
        }
    }

    /// Begrüßung: Ring und Pfote gehören zum selben Foto, und beide sind samt Kopf zu sehen.
    func testWelcomeShowsHeadAndPaw() throws {
        let look = try XCTUnwrap(DemoPet.pawLook())
        XCTAssertEqual(Double(look.image.size.width / look.image.size.height), look.anchors.aspect, accuracy: 0.01)
        XCTAssertNotNil(look.anchors.points["paw.left"])
    }

    func testNamesBesideTheAnimalNeverOverlap() {
        let size = CGSize(width: 393, height: 480)
        let points: [AnchorNames.Mark] = [
            (area: .eye, side: .left, at: CGPoint(x: 210, y: 5), isOn: false), (area: .mouth, side: nil, at: CGPoint(x: 200, y: 30), isOn: true),
            (area: .ear, side: .right, at: CGPoint(x: 120, y: 470), isOn: false), (area: .paw, side: .right, at: CGPoint(x: 110, y: 478), isOn: false)
        ]
        let items = AnchorNames.place(points, in: size)
        XCTAssertEqual(items.count, 4)
        for left in [true, false] {
            let heights = items.filter { $0.isLeft == left }.map(\.y)
            XCTAssertEqual(heights.count, 2)
            XCTAssertGreaterThanOrEqual(heights[1] - heights[0], 44)
            XCTAssertGreaterThanOrEqual(heights[0], 22)
            XCTAssertLessThanOrEqual(heights[1], 458)
        }
        XCTAssertTrue(AnchorNames.place([], in: size).isEmpty)
    }

    /// Der Name der linken Pfote steht tiefer als sie: Seine Linie läuft unter Hinterpfote und Schwanzspitze des Beispielhunds hindurch.
    func testPawLineRunsBelowTheTail() throws {
        let size = CGSize(width: 393, height: 500)
        let box = CGRect(x: AnchorNames.room, y: 10, width: size.width - AnchorNames.room * 2, height: size.height - 54)
        let stage = PhotoStage.whole(DemoPet.dogAnchors, isCutout: true, in: box, alignment: .center)
        let marks: [AnchorNames.Mark] = DemoPet.dogAnchors.named.map { (area: $0.area, side: $0.side, at: stage.place($0.point), isOn: false) }
        let items = AnchorNames.place(marks, in: size)
        let paw = try XCTUnwrap(items.first { $0.area == .paw && $0.side == .left })
        XCTAssertFalse(paw.isLeft)
        let end: CGFloat = size.width - 97
        // Unterste Punkte von Hinterpfote und Schwanz, am Foto gemessen.
        for low in [PhotoPoint(x: 640.0 / 1024, y: 1428.0 / 1536), PhotoPoint(x: 740.0 / 1024, y: 1436.0 / 1536)] {
            let place = stage.place(low)
            let share: CGFloat = (place.x - paw.target.x) / (end - paw.target.x)
            let line: CGFloat = paw.target.y + (paw.y - paw.target.y) * share
            XCTAssertGreaterThan(line, place.y + 5)
        }
    }

    /// Der Satz verbindet „besser“ mit dem Rat: nur beim Kontrollfoto und nur, solange der Besuch aussteht.
    func testVisitStaysAdvisedAfterAFollowUp() throws {
        let first = try check(.paw, .soon, daysAgo: 9), second = try check(.paw, .soon, daysAgo: 2)
        XCTAssertFalse(second.visitStaysAdvised)
        second.followUpOfID = first.id
        XCTAssertTrue(second.visitStaysAdvised)
        second.vetVisited = true
        XCTAssertFalse(second.visitStaysAdvised)
    }

    func testSmallPhotosAreNeverBlownUp() throws {
        let small = try XCTUnwrap(DemoPet.image("demo-pfote"))
        XCTAssertEqual(SpotPhoto.sharp(324, image: small, scale: 3), 512.0 / 3, accuracy: 0.5)
        XCTAssertEqual(SpotPhoto.sharp(150, image: small, scale: 3), 150)
    }

    func testRecordCountsSpots() throws {
        let pet = try bello()
        let entries = [try check(.eye, .watch), try check(.ear, .watch, daysAgo: 1), try check(.paw, .watch, daysAgo: 2), try check(.mouth, .soon, daysAgo: 3)]
        entries.prefix(3).forEach { $0.followUpDone = true }
        let groups = SpotGroup.make(entries)
        let shown = SpotGroup.onPicture(groups, pet: pet)
        XCTAssertEqual(shown.count, 3)
        XCTAssertTrue(shown.contains { $0.latest.area == .mouth }, "die offene Stelle ist immer dabei")
        let heights = shown.compactMap { pet.photoPoint($0.relevant)?.y }
        XCTAssertEqual(heights, heights.sorted(), "von oben nach unten, damit sich keine Linien kreuzen")
        inLanguage("de") {
            XCTAssertEqual(SpotGroup.summary(groups), "1 Stelle offen, 3 erledigt")
            XCTAssertEqual(SpotGroup.summary(groups.filter { !$0.isOpen }), "3 Stellen, alle erledigt")
        }
    }

    func testMostUrgentOpenSpotLeadsTheRecord() throws {
        let entries = [try check(.eye, .watch), try check(.ear, .watch, daysAgo: 1), try check(.mouth, .soon, daysAgo: 3)]
        XCTAssertEqual(SpotGroup.lead(SpotGroup.make(entries))?.latest.area, .mouth, "dringender schlägt neuer")
        entries.prefix(2).forEach { $0.followUpDone = true }
        XCTAssertEqual(SpotGroup.lead(SpotGroup.make(entries))?.latest.area, .mouth)
        entries[2].vetVisited = true
        entries[2].followUpDone = true
        XCTAssertEqual(SpotGroup.lead(SpotGroup.make(entries))?.latest.area, .eye, "nichts offen: die neueste")
        XCTAssertNil(SpotGroup.lead([]))
    }

    func testOnlyOpenSpotsSpeakInTheRecord() throws {
        let pet = try bello()
        let entries = [try check(.eye, .watch), try check(.ear, .watch, daysAgo: 1), try check(.mouth, .soon, daysAgo: 3)]
        entries.prefix(2).forEach { $0.followUpDone = true }
        XCTAssertEqual(SpotGroup.speaking(SpotGroup.make(entries), pet: pet).map { $0.latest.area }, [.mouth])
        entries[2].vetVisited = true
        entries[2].followUpDone = true
        XCTAssertEqual(SpotGroup.speaking(SpotGroup.make(entries), pet: pet).map { $0.latest.area }, [.eye], "nichts offen: die neueste")
    }

    func testFirstAndFollowUpPhotoStandSideBySide() throws {
        let first = try check(.paw, .soon, daysAgo: 9), second = try check(.paw, .soon, daysAgo: 2)
        XCTAssertEqual(SpotGroup(checks: [first]).firstAndLatest.map(\.id), [first.id])
        second.followUpOfID = first.id
        let group = try XCTUnwrap(SpotGroup.make([second, first]).first)
        XCTAssertEqual(group.firstAndLatest.map(\.id), [first.id, second.id], "das ältere Foto steht links")
    }

    /// Vor dem ersten Check steht nur, was Warnzeichen und Dringlichkeit ändert: Tierart und Alter.
    func testQuestionsBeforeTheFirstCheck() throws {
        XCTAssertEqual(PetQuestions.Step.allCases, [.species, .age])
        for look in [try XCTUnwrap(DemoPet.dogLook()), try XCTUnwrap(DemoPet.catLook())] {
            for area in [BodyArea.eye, .ear, .mouth, .paw] { XCTAssertNotNil(look.anchors.point(area, side: nil), area.rawValue) }
        }
    }

    /// Ohne Angabe behauptet die App keinen Termin; mit dem Datum aus der Akte rechnet sie wie bisher.
    func testCheckupIsEnteredLater() throws {
        XCTAssertNil(Triage.estimatedLastCheckup(answer: nil))
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .senior)
        XCTAssertNil(Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup))
        let last = Date(timeIntervalSince1970: 1_790_000_000)
        pet.lastCheckup = last
        let next = try XCTUnwrap(Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup))
        XCTAssertEqual(Calendar.current.dateComponents([.month], from: last, to: next).month, 6)
    }

    func testRecognisedPointsBecomeAnchors() throws {
        let joints: [VNAnimalBodyPoseObservation.JointName: PhotoPoint] = [
            .leftEye: PhotoPoint(x: 0.55, y: 0.2), .rightEye: PhotoPoint(x: 0.45, y: 0.2), .nose: PhotoPoint(x: 0.5, y: 0.28),
            .leftFrontPaw: PhotoPoint(x: 0.6, y: 0.9)
        ]
        let anchors = PortraitMaker.anchors(joints, aspect: 0.75, subject: PhotoBox(x: 0.2, y: 0.05, width: 0.6, height: 0.9))
        let mouth = try XCTUnwrap(anchors.point(.mouth, side: nil))
        XCTAssertGreaterThan(mouth.y, 0.28, "das Maul liegt unter der Nase")
        XCTAssertNil(anchors.point(.paw, side: .right), "nicht erkannt heißt fehlt")
        XCTAssertNotNil(anchors.head)
        XCTAssertNil(PortraitMaker.anchors([:], aspect: 1, subject: .full).head)
        XCTAssertTrue(SignMap.signs(anchors, .dog).contains { $0.id == "breathing" })
        XCTAssertTrue(SignMap.signs(anchors, .bird).isEmpty)
        XCTAssertFalse(SignMap.signs(DemoPet.dogAnchors, .cat).contains { $0.id == "belly" }, "am Bild steht er nur beim Hund")
        XCTAssertEqual(SignMap.signs(DemoPet.dogAnchors, .dog).count, 3)
    }

    func testMaskPicksTheAnimal() throws {
        func mask(_ filled: Range<Int>) throws -> PortraitMaker.Mask {
            var pixels = [UInt8](repeating: 0, count: 100)
            for x in filled { for y in 2..<8 { pixels[y * 10 + x] = 255 } }
            return try XCTUnwrap(PortraitMaker.Mask(pixels: pixels, width: 10, height: 10))
        }
        let person = try mask(0..<5), dog = try mask(6..<9)
        XCTAssertEqual(dog.bounds.x, 0.6, accuracy: 0.001)
        XCTAssertEqual(PortraitMaker.pick([person, dog], joints: [PhotoPoint(x: 0.75, y: 0.5)])?.bounds, dog.bounds, "Gelenkpunkte schlagen Größe")
        XCTAssertEqual(PortraitMaker.pick([person, dog], joints: [])?.bounds, person.bounds)
        XCTAssertNil(PortraitMaker.Mask(pixels: [UInt8](repeating: 0, count: 4), width: 2, height: 2))
        let everything = try XCTUnwrap(PortraitMaker.Mask(pixels: [UInt8](repeating: 255, count: 4), width: 2, height: 2))
        XCTAssertNil(PortraitMaker.pick([everything], joints: []), "das ganze Foto ist kein Ausschnitt")
    }

    @MainActor
    func testDeletingAPetDeletesItsPhoto() throws {
        let context = try XCTUnwrap(store).mainContext
        let pet = try bello()
        context.insert(pet)
        try context.save()
        PetStore.delete(pet, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Pet>()), 0)
    }

    /// K5: Mit dem Tier verschwinden auch geteilte Berichte und gemerkte Antworten des Dienstes.
    @MainActor
    func testDeletingAPetRemovesReportsAndSavedAnswers() throws {
        let context = try XCTUnwrap(store).mainContext
        let folder = try XCTUnwrap(FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first)
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("x".utf8).write(to: folder.appendingPathComponent("test.json"))
        let pet = try bello()
        context.insert(pet)
        try context.save()
        PetStore.delete(pet, context: context)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }

    /// N7: Verstorben löscht nichts.
    @MainActor
    func testPassedPetStaysStored() throws {
        let context = try XCTUnwrap(store).mainContext
        let pet = try bello(), entry = try check(.paw, .today)
        entry.petID = pet.id
        context.insert(pet)
        context.insert(entry)
        try context.save()
        PetStore.setPassed(.now, pet: pet, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Pet>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<HealthCheck>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Pet>(predicate: #Predicate { $0.passedAt == nil })), 0, "Start und Futter zeigen nur lebende Tiere")
        XCTAssertFalse(entry.isOpen)
        PetStore.setPassed(nil, pet: pet, context: context)
        XCTAssertTrue(entry.isOpen)
    }

    /// Gesundheit: Eine alte Antwort darf nie wieder als Ergebnis erscheinen.
    @MainActor
    func testAnswersAreNeverReused() {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
        XCTAssertFalse(AppRecipe.services().analysis.reusesAnswers)
    }

    /// N1: Ohne Adresse des Dienstes gibt es kein Beispiel als Ergebnis, sondern eine ehrliche Meldung, und nichts zählt.
    @MainActor
    func testWithoutServiceNothingIsShownAsAResult() async throws {
        let core = AppRecipe.services()
        XCTAssertFalse(core.analysis.isDemo)
        // Eigene Verbindung ohne Adresse: Der Test läuft auch, wenn die App eine Adresse hat.
        let client = AnalysisClient(appID: "pfotencheck", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""))
        let before = core.gate.freeScansLeft
        do {
            _ = try await client.analyzeDetailed(PetCheckAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("ohne Dienst darf nichts herauskommen")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .notConfigured)
        }
        XCTAssertEqual(core.gate.freeScansLeft, before)
        for code in AppLang.codes {
            inLanguage(code) { XCTAssertNotNil(KernTexts.own()["error.notConfigured"], code) }
        }
    }

    /// K6: Das Datenblatt für Apple nennt die Geräte-Kennung und den Grund für Datei-Zeitpunkte.
    func testPrivacyManifest() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = (plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]] ?? []).compactMap { $0["NSPrivacyCollectedDataType"] as? String }
        XCTAssertTrue(types.contains("NSPrivacyCollectedDataTypeDeviceID"))
        let reasons = (plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]] ?? []).flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertTrue(reasons.contains("C617.1"))
    }

    /// K8: Sichern ohne Änderung am Gewicht rundet es nicht.
    func testUnchangedWeightIsKept() {
        XCTAssertEqual(Weight.edited("12,3", loaded: "12,3", stored: 12.34), 12.34)
        XCTAssertEqual(Weight.edited("12,5", loaded: "12,3", stored: 12.34), 12.5)
        XCTAssertEqual(Weight.edited("", loaded: "12,3", stored: 12.34), 0)
    }

    // MARK: - Bezahlseite

    func testPaywallSaysWhatHappens() {
        let year = PlanLine(id: "y", isYearly: true, price: "35,99 €", perMonth: "3,00 €", trialDays: 7)
        let month = PlanLine(id: "m", isYearly: false, price: "4,49 €", perMonth: nil, trialDays: 0)
        inLanguage("de") {
            XCTAssertEqual(year.action, "7 Tage gratis testen")
            XCTAssertEqual(month.action, "Monatlich abonnieren")
            let now = Date(timeIntervalSince1970: 1_807_790_400) // 15. April 2027
            XCTAssertTrue(year.terms(now: now).hasPrefix("Ab 22. April 35,99 € pro Jahr"), year.terms(now: now))
            XCTAssertTrue(month.terms(now: now).hasPrefix("4,49 € pro Monat ab heute"))
        }
        // Ohne Gratis-Tage verspricht auch das Jahresabo keine.
        let plain = PlanLine(id: "y", isYearly: true, price: "35,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(plain.action, T("paywall.cta.year"))
        for code in AppLang.codes {
            inLanguage(code) {
                XCTAssertTrue(year.terms(now: .now).contains("35,99"), code)
                XCTAssertTrue(year.renewalLine.contains("35,99"), "Betrag und Verlängerung stehen fest am Knopf")
                XCTAssertNotEqual(year.renewalLine, T("paywall.renewsLine"))
                XCTAssertTrue(month.terms(now: .now).contains("4,49"), code)
            }
        }
    }

    func testOnlyTheSameSpotIsCompared() {
        XCTAssertFalse(Spots.same(spot(.ear, .left), spot(.ear, .right)))
        XCTAssertTrue(Spots.same(spot(.ear, .left), spot(.ear, .left)))
        XCTAssertFalse(Spots.same(spot(.skin), spot(.skin)), "Haut ohne Punkt kann überall sein")
        XCTAssertTrue(Spots.same(spot(.skin, nil, CGPoint(x: 200, y: 110)), spot(.skin, nil, CGPoint(x: 215, y: 120))))
        XCTAssertFalse(Spots.same(spot(.skin, nil, CGPoint(x: 200, y: 110)), spot(.skin, nil, CGPoint(x: 120, y: 150))))
    }

    func testChecksAreGroupedBySpot() {
        let first = spot(.skin, nil, CGPoint(x: 200, y: 110))
        let ear = spot(.ear, .left)
        let control = spot(.skin, after: first.id)
        XCTAssertEqual(Spots.group([control, ear, first]), [[control.id, first.id], [ear.id]])
        XCTAssertTrue(Spots.group([]).isEmpty)
    }

    // MARK: - Nächster Schritt und Sicherheitsregeln

    func testNextStepPutsUrgentThingsFirst() throws {
        let soon = try check(.skin, .soon, daysAgo: 1)
        let today = try check(.eye, .today, daysAgo: 2)
        XCTAssertEqual(NextStep.of([soon, today], concerns: [], species: .dog), .vet(today.id))
        today.vetVisited = true
        today.followUpDone = true
        XCTAssertEqual(NextStep.of([soon, today], concerns: [], species: .dog), .appointment(soon.id))
        let due = try check(.paw, .watch, daysAgo: 5)
        XCTAssertEqual(NextStep.of([soon, due], concerns: [], species: .dog), .appointment(soon.id), "der empfohlene Termin geht vor")
        soon.vetVisited = true
        XCTAssertEqual(NextStep.of([soon, due], concerns: [], species: .dog), .followUp(due.id))
        XCTAssertEqual(NextStep.of([], concerns: [.mouth], species: .dog), .look(.mouth))
    }

    /// „In den nächsten Tagen zum Tierarzt“: Auch wenn das Kontrollfoto fällig ist, bleibt der Anruf der nächste Schritt, bis man dort war.
    func testDueFollowUpNeverReplacesTheVetCall() throws {
        let entry = try check(.paw, .soon, daysAgo: 9)
        XCTAssertTrue(entry.isFollowUpDue())
        XCTAssertEqual(NextStep.of([entry], concerns: [], species: .dog), .appointment(entry.id))
        // Das Kontrollfoto löst den ersten Check ab; bleibt die Empfehlung, bleibt auch der Anruf.
        let second = try check(.paw, .soon, daysAgo: 2)
        second.followUpOfID = entry.id
        entry.followUpDone = true
        entry.superseded = true
        XCTAssertEqual(NextStep.of([second, entry], concerns: [], species: .dog), .appointment(second.id))
        second.vetVisited = true
        XCTAssertNotEqual(NextStep.of([second, entry], concerns: [], species: .dog), .appointment(second.id))
    }

    func testSuggestedAreaIsTheLongestUnseen() throws {
        let checks = [try check(.eye, .watch), try check(.ear, .watch, daysAgo: 3)]
        XCTAssertEqual(NextStep.suggestedArea(checks, concerns: [], species: .dog), .mouth)
        XCTAssertEqual(NextStep.suggestedArea([], concerns: [.ear, .eye], species: .bird), .eye, "Vogelohren schaut man nicht wöchentlich an")
    }

    func testEmergencyPhotosAreAlwaysFree() {
        var session = CheckSession()
        XCTAssertFalse(Triage.isFree(session))
        session.flags = ["bleeding"]
        XCTAssertTrue(Triage.isFree(session))
        session.flags = []
        session.followUpOf = UUID()
        XCTAssertTrue(Triage.isFree(session))
    }

    func testHarmlessPhotoDoesNotCancelAVetVisit() {
        XCTAssertFalse(Triage.supersedes(earlier: .today, vetVisited: false))
        XCTAssertFalse(Triage.supersedes(earlier: .emergency, vetVisited: false))
        XCTAssertTrue(Triage.supersedes(earlier: .today, vetVisited: true))
        XCTAssertTrue(Triage.supersedes(earlier: .soon, vetVisited: false))
    }

    func testReasonNamesTheOwnAnswersOnlyWhenTheyCount() throws {
        var analysis = try demo()
        analysis.urgency = "soon"
        XCTAssertTrue(Triage.raisedByAnswers(analysis: analysis, floor: .today))
        XCTAssertFalse(Triage.raisedByAnswers(analysis: analysis, floor: .watch))
        analysis.urgency = "watch"
        analysis.photoQuality = "poor"
        XCTAssertFalse(Triage.raisedByAnswers(analysis: analysis, floor: .watch))
    }

    func testBodyScoreOnlyForDogsAndCats() {
        XCTAssertEqual(BodyCondition(score: 5, summary: "").valid(for: .cat), 5)
        XCTAssertEqual(BodyCondition(score: 5, summary: "").valid(for: .rabbit), 0)
        XCTAssertEqual(BodyCondition(score: 12, summary: "").valid(for: .dog), 0)
    }

    func testTrendComparesWithTheEarlierPhoto() {
        XCTAssertEqual(CompareView.trend(from: .today, to: .watch), T("result.trend.better"))
        XCTAssertEqual(CompareView.trend(from: .watch, to: .today), T("result.trend.worse"))
        XCTAssertEqual(CompareView.trend(from: .soon, to: .soon), T("result.trend.same"))
        XCTAssertEqual(CausesView.likelihood("unbekannt"), T("likelihood.possible"))
    }

    // MARK: - Futter

    /// Ist die App gerade offen, zeigt iOS eine fällige Erinnerung nur mit diesem Empfänger.
    @MainActor
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    func testToxinsAreFoundInEveryLanguage() {
        let samples: [(String, String, String)] = [
            ("de", "Schokokekse", "chocolate"), ("de", "Schmerzmittel", "painkiller"), ("de", "Schneckengift", "bait"),
            ("en", "oat cookies with raisins", "grapes"), ("en", "birch sugar", "xylitol"), ("en", "painkiller tablet", "painkiller"),
            ("fr", "Biscuits, raisins secs", "grapes"), ("fr", "soupe à l’oignon", "onion"), ("fr", "antigel", "antifreeze"),
            ("es", "galletas con pasas", "grapes"), ("es", "cebolla frita", "onion"), ("es", "té verde", "caffeine"),
            ("it", "biscotti con uvetta", "grapes"), ("it", "cioccolato fondente", "chocolate"), ("it", "aglio", "onion"),
            ("pt", "bolo com passas", "grapes"), ("pt", "alho", "onion"), ("pt", "álcool", "alcohol"),
            ("nl", "soep met prei", "onion"), ("nl", "drop met xylitol", "xylitol"), ("nl", "ui", "onion"),
            ("pl", "ciastka z rodzynkami", "grapes"), ("pl", "por", "onion"), ("pl", "gorzka czekolada", "chocolate")
        ]
        for (language, text, id) in samples {
            let found = FoodSafety.matches(in: [text], species: .dog, language: language).map(\.id)
            XCTAssertTrue(found.contains(id), "\(language): \(text) -> \(found)")
        }
        // Mehrzahl und regionale Namen derselben Stoffe.
        let others: [(String, String, String)] = [
            ("en", "chocolate brownie", "chocolate"), ("en", "chocolate brownies", "chocolate"), ("it", "uve", "grapes"), ("de", "Weinbeeren", "grapes"),
            ("en", "scallions", "onion"), ("it", "scalogno", "onion"), ("nl", "sjalotten", "onion"), ("pl", "szalotka", "onion"),
            ("en", "two beers", "alcohol"), ("de", "Weine", "alcohol"), ("es", "vinos", "alcohol"), ("pl", "kieliszek wina", "alcohol"), ("fr", "cafés", "caffeine")
        ]
        for (language, text, id) in others {
            let found = FoodSafety.matches(in: [text], species: .dog, language: language).map(\.id)
            XCTAssertTrue(found.contains(id), "\(language): \(text) -> \(found)")
        }
        XCTAssertEqual(FoodSafety.matches(in: ["bouquet de lis"], species: .cat, language: "fr").map(\.id), ["lily"])
        for (language, text) in [("de", "Schweinefleisch"), ("nl", "zwijnenvlees, zwijnen"), ("es", "huesos bovinos"), ("en", "my chocolate lab"), ("en", "chocolate brown fur")] {
            XCTAssertEqual(FoodSafety.matches(in: [text], species: .dog, language: language).map(\.id), [], text)
        }
        XCTAssertTrue(FoodSafety.matches(in: ["por favor, arroz con pollo"], species: .dog, language: "es").isEmpty)
        XCTAssertTrue(FoodSafety.matches(in: ["looks good, chicken and rice"], species: .dog, language: "en").isEmpty)
    }

    func testNamedDangerIsNeverFine() throws {
        let json = #"{"is_readable": true, "product": "Snack", "item_type": "human_food", "ingredients_read": ["Salz"], "dangers": [{"ingredient": "Salz", "why": "", "urgency": "quatsch"}], "verdict": "fine", "summary": "", "note": ""}"#
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
        let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
        XCTAssertEqual(verdict.level, .caution)
        XCTAssertEqual(verdict.adviceKey, "today", "unbekannte Stufe gilt als heute")
    }

    func testAdviceAfterEating() {
        XCTAssertEqual(FoodVerdict(level: .fine, urgency: nil, listHits: []).adviceKey, "watch")
        XCTAssertEqual(FoodVerdict(level: .unclear, urgency: nil, listHits: []).adviceKey, "unclear")
        XCTAssertEqual(FoodVerdict(level: .dangerous, urgency: .emergency, listHits: []).adviceKey, "emergency")
        XCTAssertEqual(FoodVerdict(level: .fine, urgency: .today, listHits: []).adviceKey, "today")
    }

    // MARK: - Monatsblick, Erinnerungen, Eingaben

    func testMonthlyCheckForFragileAnimals() {
        let now = Date()
        let entry = CheckIn(date: now, appetite: "less", drinking: "normal", energy: "calmer", weightKg: 0)
        XCTAssertEqual(MonthlyCheck.findings([entry], fragile: true), ["checkin.find.fragile"])
        XCTAssertEqual(MonthlyCheck.findings([entry]), ["checkin.find.both"])
        XCTAssertEqual(MonthlyCheck.nextDue([entry], petCreated: now), now.addingTimeInterval(MonthlyCheck.interval))
    }

    func testAnsweringTwiceIsNotTwoMonths() {
        // Mitten am Tag: Es zählt der Kalendertag, auch wenn der Test kurz vor Mitternacht läuft.
        let now = TextLanguage.calendar.startOfDay(for: Date()).addingTimeInterval(10 * 3600)
        let first = CheckIn(date: now, appetite: "less", drinking: "normal", energy: "normal", weightKg: 10)
        let again = CheckIn(date: now.addingTimeInterval(3600), appetite: "less", drinking: "normal", energy: "normal", weightKg: 0)
        let sameDay = MonthlyCheck.adding(again, to: [first])
        XCTAssertEqual(sameDay.count, 1)
        XCTAssertEqual(sameDay.first?.weightKg, 10)
        XCTAssertEqual(MonthlyCheck.findings(sameDay), ["checkin.find.less"], "kein „zwei Monate in Folge“")
        let nextMonth = CheckIn(date: now.addingTimeInterval(30 * 86_400), appetite: "less", drinking: "normal", energy: "normal", weightKg: 0)
        XCTAssertEqual(MonthlyCheck.findings(MonthlyCheck.adding(nextMonth, to: sameDay)), ["checkin.find.appetite"])
    }

    func testReminderPlan() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12)))
        let day: TimeInterval = 86_400
        let pet = CareReminders.PetFacts(id: UUID(), name: "Bello", nextCheckup: now.addingTimeInterval(10 * day), nextMonthly: now.addingTimeInterval(5 * day))
        let open = CareReminders.FollowUp(id: UUID(), petName: "Bello", place: "Ohr", date: now.addingTimeInterval(3 * day))
        let past = CareReminders.FollowUp(id: UUID(), petName: "Bello", place: "Auge", date: now.addingTimeInterval(-3 * day))
        let all = CareReminders.plan(pets: [pet], followUps: [open, past], checkup: true, monthly: true, now: now, calendar: calendar)
        XCTAssertEqual(all.map(\.id), ["pfote.followup.\(open.id.uuidString)", "pfote.monthly.\(pet.id.uuidString)", "pfote.checkup.\(pet.id.uuidString)"])
        let first = try XCTUnwrap(all.first)
        XCTAssertEqual(calendar.component(.hour, from: first.date), 18)
        XCTAssertTrue(all.allSatisfy { $0.body.contains("Bello") })
        XCTAssertTrue(CareReminders.plan(pets: [pet], followUps: [], checkup: false, monthly: false, now: now, calendar: calendar).isEmpty)
    }

    func testPhoneNumbers() {
        XCTAssertEqual(Contact.clean("+49 (0) 221 / 123-45"), "+4922112345")
        XCTAssertEqual(Contact.clean(" 0221 123 45 "), "022112345")
        XCTAssertEqual(Contact.phoneURL("0221 12345")?.absoluteString, "tel:022112345")
        XCTAssertNil(Contact.phoneURL("Praxis"))
        XCTAssertNil(Contact.phoneURL("12"))
    }

    func testWeightInput() {
        XCTAssertEqual(Weight.parse("12,5"), 12.5)
        XCTAssertEqual(Weight.parse(" 4.2 kg "), 4.2)
        XCTAssertEqual(Weight.parse("0,04"), 0.04, "Hamster und Wellensittich wiegen nur ein paar Gramm")
        XCTAssertEqual(Weight.plain(0.04), "0.040")
        XCTAssertEqual(Weight.plain(12.5), "12.5")
        inLanguage("de") {
            XCTAssertEqual(Weight.text(0.04), "0,04")
            XCTAssertEqual(Weight.text(12), "12")
        }
        for text in ["", "0", "-3", "999", "viel", "nan"] { XCTAssertNil(Weight.parse(text), text) }
    }

    func testSetupNeverAddsAPetTwice() {
        XCTAssertTrue(PetSetup.addsPet(name: "", species: .dog, existing: []))
        XCTAssertFalse(PetSetup.addsPet(name: "Bello", species: .dog, existing: [("Bello", .dog)]))
        XCTAssertFalse(PetSetup.addsPet(name: "", species: .cat, existing: [("Bello", .dog)]))
        XCTAssertTrue(PetSetup.addsPet(name: "Mia", species: .cat, existing: [("Bello", .dog)]))
    }

    // MARK: - Bericht für die Praxis

    func testReportPagesNeverCutABlock() {
        XCTAssertEqual(PetReportPDF.paginate(heights: [40, 40, 40], room: 100, gap: 10), [[0, 1], [2]])
        XCTAssertEqual(PetReportPDF.paginate(heights: [300, 20], room: 100, gap: 10), [[0], [1]], "zu hohe Blöcke stehen allein")
        XCTAssertTrue(PetReportPDF.paginate(heights: [], room: 100, gap: 10).isEmpty)
    }

    func testReportNamesWhatThePracticeNeeds() throws {
        let pet = Pet(name: "Bello", species: .dog, ageGroup: .adult)
        pet.weightKg = 12.5
        pet.conditions = "Allergie"
        let entry = try check(.ear, .soon)
        entry.sideRaw = "right"
        entry.flagsRaw = "bleeding"
        entry.note = "Tropfen bekommen"
        let text = Triage.vetReport(pet: pet, checks: [entry])
        for part in ["Bello", "Allergie", T("side.right"), T("flag.bleeding"), "Tropfen bekommen", T("report.footer")] {
            XCTAssertTrue(text.contains(part), part)
        }
    }
}
