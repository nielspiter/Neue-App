import XCTest
import PhotoCore
@testable import Stilfaden

final class StilfadenTests: XCTestCase {
    private func piece(_ category: GarmentCategory, _ hex: String, formality: Int = 3, warmth: Warmth = .medium,
                       occasions: Set<Occasion> = [], wears: Int = 5, lastWornDaysAgo: Double? = 10) -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: warmth, occasions: occasions,
                     wearCount: wears, lastWorn: lastWornDaysAgo.map { Date().addingTimeInterval(-$0 * 86_400) },
                     addedAt: Date().addingTimeInterval(-200 * 86_400))
    }

    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoOutfit", withExtension: "json"))
        let analysis = try JSONDecoder().decode(OutfitAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.items.count, 3)
        XCTAssertEqual(analysis.items[0].garmentCategory, .top)
        XCTAssertEqual(analysis.rating.colors, .strong)
        XCTAssertFalse(analysis.rating.colorsWhy.isEmpty)
        XCTAssertEqual(analysis.items[1].name, "Helle Skinny-Jeans")
        XCTAssertEqual(analysis.improvements.first?.swapTo, "Dunkle Jeans", "der Tausch nennt ein Teil aus dem Beispiel-Schrank")
        XCTAssertEqual(analysis.items[2].confidence, "unsure", "Beispiel zeigt ein unsicher erkanntes Teil (Nr. 37)")
    }

    /// Der Fragebogen fragt nur, was die Rückmeldung ändert; die Bilanz hat ohne Angabe ein erreichbares Ziel.
    func testQuestionnaireAndClosetTarget() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["style", "occasions", "colors", "goal"])
        XCTAssertEqual(AppRecipe.closetTarget(OnboardingAnswers(values: [:])), 12)
        XCTAssertEqual(AppRecipe.closetTarget(OnboardingAnswers(values: ["closet": "small"])), 8, "Antworten einer früheren Fassung gelten weiter")
        XCTAssertEqual(AppRecipe.closetTarget(OnboardingAnswers(values: ["closet": "large"])), 20)
    }

    /// Leerer Schrank: „Outfit prüfen“ steht direkt auf Heute, ohne Umweg über das Plus.
    func testEmptyTodayOffersTheCheck() {
        XCTAssertEqual(EmptyToday.actions(garments: 0), [.checkOutfit, .addPiece])
        XCTAssertEqual(EmptyToday.actions(garments: 3), [.addPiece])
        XCTAssertEqual(EmptyToday.title(.checkOutfit), T("add.check"))
        XCTAssertEqual(EmptyToday.title(.addPiece), T("add.photo"))
    }

    func testColorHarmony() {
        XCTAssertTrue(ColorHarmony.isNeutral(ColorHarmony.hsb(hex: "#1F2A44")!), "Marine gilt als neutral")
        XCTAssertTrue(ColorHarmony.isNeutral(ColorHarmony.hsb(hex: "#FFFFFF")!))
        XCTAssertFalse(ColorHarmony.isNeutral(ColorHarmony.hsb(hex: "#E02020")!))
        XCTAssertEqual(ColorHarmony.score(["#FFFFFF", "#1F2A44", "#E02020"]), 1.0)
        XCTAssertLessThan(ColorHarmony.score(["#E02020", "#20E020"]), 0.6, "Rot und Grün beißen sich")
        XCTAssertGreaterThan(ColorHarmony.score(["#E02020", "#E06020"]), 0.85, "Ton in Ton")
        XCTAssertNil(ColorHarmony.hsb(hex: "kaputt"))
    }

    func testCostPerWear() {
        XCTAssertEqual(WearMath.costPerWear(price: 60, wears: 12), 5)
        XCTAssertEqual(WearMath.costPerWear(price: 60, wears: 0), 60)
        XCTAssertNil(WearMath.costPerWear(price: nil, wears: 3))
        XCTAssertEqual(WearMath.wearsUntil(price: 60, wears: 10, target: 2), 20)
        XCTAssertEqual(WearMath.wearsUntil(price: 10, wears: 30, target: 2), 0)
    }

    func testSleeper() {
        let now = Date()
        XCTAssertTrue(WearMath.isSleeper(lastWorn: now.addingTimeInterval(-100 * 86_400), addedAt: now, now: now))
        XCTAssertFalse(WearMath.isSleeper(lastWorn: now.addingTimeInterval(-40 * 86_400), addedAt: now, now: now))
        XCTAssertFalse(WearMath.isSleeper(lastWorn: now.addingTimeInterval(-3 * 86_400), addedAt: now, now: now))
        XCTAssertFalse(WearMath.isSleeper(lastWorn: nil, addedAt: now.addingTimeInterval(-2 * 86_400), now: now), "neu im Schrank")
    }

    func testPlannerNeedsBase() {
        XCTAssertTrue(OutfitPlanner.suggest(from: [piece(.shoes, "#FFFFFF")], occasion: .casual, weather: .mild).isEmpty)
        XCTAssertEqual(OutfitPlanner.suggest(from: [piece(.dress, "#000000")], occasion: .festive, weather: .mild).count, 1)
    }

    func testPlannerPrefersOccasionAndVariety() {
        let shirt = piece(.top, "#FFFFFF", formality: 4, occasions: [.work])
        let hoodie = piece(.top, "#808080", formality: 1, occasions: [.sport])
        let trousers = piece(.bottom, "#1F2A44", formality: 4, occasions: [.work])
        let joggers = piece(.bottom, "#333333", formality: 1, occasions: [.sport])
        let loafers = piece(.shoes, "#5A3A25", formality: 4, occasions: [.work])
        let result = OutfitPlanner.suggest(from: [shirt, hoodie, trousers, joggers, loafers], occasion: .work, weather: .mild)
        XCTAssertEqual(result.first?.pieces.map(\.id), [shirt.id, trousers.id, loafers.id])
        XCTAssertEqual(result.count, 3)
        // Zweiter Vorschlag teilt kein Hauptteil mit dem ersten.
        let firstMains = Set(result[0].pieces.map(\.id)).subtracting([loafers.id])
        XCTAssertTrue(Set(result[1].pieces.map(\.id)).isDisjoint(with: firstMains))
    }

    func testPlannerWeather() {
        let top = piece(.top, "#FFFFFF")
        let shorts = piece(.bottom, "#1F2A44", warmth: .light)
        let jeans = piece(.bottom, "#1F2A44")
        let coat = piece(.outerwear, "#3A3B3F", warmth: .warm)
        let cold = OutfitPlanner.suggest(from: [top, shorts, jeans, coat], occasion: .casual, weather: .cold)
        XCTAssertTrue(cold.allSatisfy { $0.pieces.contains(coat) && !$0.pieces.contains(shorts) })
        let warm = OutfitPlanner.suggest(from: [top, shorts, jeans, coat], occasion: .casual, weather: .warm)
        XCTAssertFalse(warm.contains { $0.pieces.contains(coat) })
    }

    func testPlannerAvoidsYesterday() {
        let fresh = piece(.top, "#FFFFFF", lastWornDaysAgo: 20)
        let worn = piece(.top, "#FFFFFF", lastWornDaysAgo: 0.2)
        let jeans = piece(.bottom, "#1F2A44", lastWornDaysAgo: 20)
        let best = OutfitPlanner.suggest(from: [worn, fresh, jeans], occasion: .casual, weather: .mild).first
        XCTAssertEqual(best?.pieces.first?.id, fresh.id)
    }

    func testWardrobeContextFitsProxyLimit() {
        let names = (1...80).map { "Teil Nummer \($0), lang" } + ["teil nummer 1  lang"]
        let summary = WardrobeContext.summary(names)
        XCTAssertLessThanOrEqual(summary.count, 290)
        XCTAssertTrue(summary.hasPrefix("Teil Nummer 1  lang, Teil Nummer 2"))
        XCTAssertEqual(WardrobeContext.summary([]), "")
    }

    func testPriceParsing() {
        XCTAssertEqual(WearMath.parsePrice("49,90"), 49.9)
        XCTAssertEqual(WearMath.parsePrice("120 €"), 120)
        XCTAssertNil(WearMath.parsePrice(""))
        XCTAssertNil(WearMath.parsePrice("0"))
    }

    func testCSVExport() {
        let rows = [ClosetExport.Row(name: "Hemd; weiß", category: "Oberteil", color: "Weiß", price: 40, wears: 8, lastWorn: nil)]
        let lines = ClosetExport.csv(rows).components(separatedBy: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertEqual(lines[1], "\"Hemd; weiß\";Oberteil;Weiß;40.00;8;5.00;;" + T("export.check.ok"))
    }

    @MainActor
    func testPaletteIsTranslated() {
        for shade in ManualGarmentView.palette {
            XCTAssertNotEqual(T(shade.key), shade.key, "Farbname fehlt: \(shade.key)")
            XCTAssertNotNil(ColorHarmony.hsb(hex: shade.hex))
        }
    }

    func testBackupRoundTripAndNoDuplicates() throws {
        let id = UUID()
        let piece = ClosetBackup.Piece(uid: id, name: "Jeans", category: "bottom", colorName: "Blau", colorHex: "#1F2A44",
                                       pattern: "plain", material: "", formality: 2, warmth: "medium", occasions: "casual",
                                       price: 80, wearCount: 12, lastWorn: nil, addedAt: Date(timeIntervalSince1970: 1_700_000_000))
        let backup = ClosetBackup(createdAt: Date(timeIntervalSince1970: 1_700_000_000), pieces: [piece], worn: [])
        let data = try ClosetBackup.encoder().encode(backup)
        let back = try ClosetBackup.decode(data)
        XCTAssertEqual(back, backup)
        XCTAssertEqual(ClosetBackup.newPieces(back, existing: [id]).count, 0)
        XCTAssertEqual(ClosetBackup.newPieces(back, existing: []).count, 1)
        XCTAssertThrowsError(try ClosetBackup.decode(Data("{\"app\":\"andere\"}".utf8)))
    }

    func testBackupKeepsPhotos() throws {
        var piece = ClosetBackup.Piece(uid: UUID(), name: "Bluse", category: "top", colorName: "Weiß", colorHex: "#F4F2EE",
                                       pattern: "plain", material: "", formality: 3, warmth: "light", occasions: "work",
                                       price: nil, wearCount: 0, lastWorn: nil, addedAt: Date(timeIntervalSince1970: 1_700_000_000))
        piece.photo = Data([0xFF, 0xD8, 0xFF, 0x00, 0x42])
        let backup = ClosetBackup(createdAt: Date(timeIntervalSince1970: 1_700_000_000), pieces: [piece], worn: [])
        let back = try ClosetBackup.decode(ClosetBackup.encoder().encode(backup))
        XCTAssertEqual(back.pieces.first?.photo, piece.photo)
    }

    private func demo() throws -> OutfitAnalysis {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "DemoOutfit", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoOutfit", withExtension: "json"))
        return try JSONDecoder().decode(OutfitAnalysis.self, from: Data(contentsOf: url))
    }

    func testCorrectionsApplyLocally() throws {
        let analysis = try demo()
        var edits = analysis.items.enumerated().map { PieceEdit(index: $0.offset, item: $0.element) }
        XCTAssertEqual(Corrections.apply(edits, to: analysis), analysis)
        edits[0].removed = true
        edits[2].name = "Schwarze Jeans"
        edits[2].colorHex = "#1B1B1D"
        edits[2].colorName = "Schwarz"
        let fixed = Corrections.apply(edits, to: analysis)
        XCTAssertEqual(fixed.items.count, analysis.items.count - 1)
        let jeans = try XCTUnwrap(fixed.items.first { $0.name == "Schwarze Jeans" })
        XCTAssertEqual(jeans.colorHex, "#1B1B1D")
        XCTAssertEqual(jeans.confidence, "sure")
        XCTAssertEqual(jeans.ownedMatch, "")
        XCTAssertFalse(fixed.items.contains { $0.name == analysis.items[0].name })
    }

    func testCorrectionSummaryFitsProxyLimit() throws {
        let analysis = try demo()
        var edits = analysis.items.enumerated().map { PieceEdit(index: $0.offset, item: $0.element) }
        XCTAssertEqual(Corrections.summary(edits, original: analysis.items, note: ""), "")
        edits[1].removed = true
        edits[2].material = "Leder"
        let text = Corrections.summary(edits, original: analysis.items, note: String(repeating: "lang ", count: 100))
        XCTAssertTrue(text.contains("Piece 2"))
        XCTAssertTrue(text.contains("not in the photo"))
        XCTAssertTrue(text.contains("Leder"))
        XCTAssertLessThanOrEqual(text.count, 290)
    }

    func testEverySuggestionHasAReason() {
        let pieces = [piece(.top, "#C62828", formality: 1), piece(.top, "#2E7D4F", formality: 5),
                      piece(.bottom, "#E8B931", formality: 5), piece(.bottom, "#2F6FD1", formality: 1)]
        for occasion in Occasion.allCases {
            for weather in Weather.allCases {
                for suggestion in OutfitPlanner.suggest(from: pieces, occasion: occasion, weather: weather) {
                    XCTAssertFalse(suggestion.reasons.isEmpty, "\(occasion) \(weather)")
                }
            }
        }
    }

    func testWearCalendar() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        calendar.firstWeekday = 2
        let day = { (d: Int, m: Int) in calendar.date(from: DateComponents(year: 2026, month: m, day: d, hour: 9))! }
        let layout = WearCalendar.layout(for: day(15, 11), calendar: calendar)
        XCTAssertEqual(layout.count, 30)
        XCTAssertEqual(layout.leading, 6) // 1. November 2026 ist ein Sonntag
    }

    func testStarterPiecesAreUniqueAndCoverBasics() {
        XCTAssertEqual(Set(StarterPiece.all.map(\.key)).count, StarterPiece.all.count)
        let categories = Set(StarterPiece.all.map(\.category))
        XCTAssertTrue(categories.isSuperset(of: [.top, .bottom, .shoes]))
    }

    func testBuyCheckDecodesAndKeepsOnlyOwnedNames() throws {
        let json = """
        {"verdict":"worth_it","combines_with":["Schwarze Jeans","Erfundene Hose"],"similar_owned":[],"why":"Passt zu drei Teilen."}
        """
        let check = try JSONDecoder().decode(BuyCheck.self, from: Data(json.utf8))
        XCTAssertEqual(check.verdict, .worthIt)
        XCTAssertTrue(check.isAsked)
        XCTAssertEqual(check.onlyOwned(["schwarze jeans"]).combinesWith, ["Schwarze Jeans"])
        let old = try demo()
        XCTAssertEqual(old.buyCheck?.isAsked, false)
        let unknown = try JSONDecoder().decode(BuyCheck.self, from: Data("{\"verdict\":\"maybe\"}".utf8))
        XCTAssertEqual(unknown.verdict, .unsure)
    }

    func testTripPlanReusesPiecesAndVariesTops() {
        let tops = [piece(.top, "#F4F2EE"), piece(.top, "#1F2A44"), piece(.top, "#8E8E93")]
        let bottoms = [piece(.bottom, "#1B1B1D"), piece(.bottom, "#D8C3A5")]
        let shoes = [piece(.shoes, "#F4F2EE")]
        let plan = TripPlanner.plan(from: tops + bottoms + shoes, days: 4, occasions: [.casual], weather: .mild)
        XCTAssertEqual(plan.days.count, 4)
        for (a, b) in zip(plan.days, plan.days.dropFirst()) {
            let topA = a.pieces.first { $0.category == .top }?.id
            let topB = b.pieces.first { $0.category == .top }?.id
            XCTAssertNotEqual(topA, topB)
        }
        XCTAssertLessThan(plan.pieces.count, 4 * 3)
        XCTAssertEqual(Set(plan.pieces.map(\.id)).count, plan.pieces.count)
        XCTAssertTrue(TripPlanner.plan(from: shoes, days: 3, occasions: [], weather: .warm).days.isEmpty)
    }

    func testPlanStoreRoundTrip() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "stilfaden.tests.plan"))
        defaults.removePersistentDomain(forName: "stilfaden.tests.plan")
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let ids = [UUID(), UUID()]
        XCTAssertTrue(PlanStore.ids(for: day, defaults: defaults).isEmpty)
        PlanStore.set(ids, for: day, defaults: defaults)
        XCTAssertEqual(PlanStore.ids(for: day, defaults: defaults), ids)
        PlanStore.set([], for: day, defaults: defaults)
        XCTAssertTrue(PlanStore.ids(for: day, defaults: defaults).isEmpty)
    }

    func testWeekOccasionsRoundTrip() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "stilfaden.tests.week"))
        defaults.removePersistentDomain(forName: "stilfaden.tests.week")
        XCTAssertNil(WeekOccasions.load(defaults: defaults))
        let week: [Occasion] = [.work, .work, .casual, .date, .work, .outdoor, .festive]
        WeekOccasions.save(week, defaults: defaults)
        XCTAssertEqual(WeekOccasions.load(defaults: defaults), week)
        WeekOccasions.save([.casual], defaults: defaults)
        XCTAssertNil(WeekOccasions.load(defaults: defaults), "nur eine volle Woche gilt")
    }

    /// Messlatte Nr. 37: unsicher erkannt bleibt überall offen, bis der Nutzer bestätigt oder korrigiert.
    func testUnsureStaysOpenEverywhere() throws {
        var analysis = try demo()
        for index in analysis.items.indices { analysis.items[index].confidence = "sure" }
        analysis.rating.confidence = "high"
        XCTAssertNil(Unconfirmed.shareNote(analysis))
        XCTAssertFalse(analysis.items.contains(where: Unconfirmed.needsCheck))

        analysis.items[1].confidence = "unsure"
        XCTAssertTrue(Unconfirmed.needsCheck(analysis.items[1]))
        XCTAssertEqual(Unconfirmed.shareNote(analysis), T("unsure.share.items"))
        XCTAssertEqual(Unconfirmed.count(analysis.items.map(Unconfirmed.needsCheck)), 1)

        // Tabelle und Sicherung tragen denselben offenen Zustand weiter.
        let row = ClosetExport.Row(name: "Pullover", category: "Oberteil", color: "Creme", price: nil, wears: 0, lastWorn: nil,
                                   needsCheck: true)
        XCTAssertTrue(ClosetExport.csv([row]).hasSuffix(T("export.check.open")))
        var piece = ClosetBackup.Piece(uid: UUID(), name: "Pullover", category: "top", colorName: "Creme", colorHex: "#E6DCC8",
                                       pattern: "plain", material: "", formality: 2, warmth: "warm", occasions: "casual",
                                       price: nil, wearCount: 0, lastWorn: nil, addedAt: Date(timeIntervalSince1970: 1_700_000_000))
        piece.needsCheck = true
        let backup = ClosetBackup(createdAt: Date(timeIntervalSince1970: 1_700_000_000), pieces: [piece], worn: [])
        XCTAssertEqual(try ClosetBackup.decode(ClosetBackup.encoder().encode(backup)).pieces.first?.needsCheck, true)

        // Bestätigen in die andere Richtung: eine Korrektur macht das Teil sicher, die Hinweise verschwinden.
        let edits = analysis.items.enumerated().map { offset, item -> PieceEdit in
            var edit = PieceEdit(index: offset, item: item)
            if offset == 1 { edit.colorName = "Cremeweiß" }
            return edit
        }
        let fixed = Corrections.apply(edits, to: analysis)
        XCTAssertFalse(fixed.items.contains(where: Unconfirmed.needsCheck))
        XCTAssertNil(Unconfirmed.shareNote(fixed))

        // Unsichere Gesamtbewertung ohne unsichere Teile bleibt im Teilen-Text sichtbar.
        var lowRating = fixed
        lowRating.rating.confidence = "low"
        XCTAssertEqual(Unconfirmed.shareNote(lowRating), T("unsure.share.rating"))
    }

    // MARK: Runde 5 (Urteil Runde 1, Abschnitt E)

    func testRecentlyWornMovesBackAndRestedComesForward() {
        let now = Date()
        let wornYesterday = piece(.top, "#F4F2EE", lastWornDaysAgo: 1)
        let resting = piece(.top, "#F4F2EE", lastWornDaysAgo: 40)
        let jeans = piece(.bottom, "#1F2A44", lastWornDaysAgo: 10)
        let result = OutfitPlanner.suggest(from: [wornYesterday, resting, jeans], occasion: .casual, weather: .mild, now: now)
        XCTAssertEqual(result.first?.pieces.first { $0.category == .top }?.id, resting.id, "nicht schon wieder")
        XCTAssertTrue(result.first?.reasons.contains(.rested) ?? false)
        XCTAssertEqual(OutfitPlanner.restedDays(resting, now: now), 40)
        XCTAssertNil(OutfitPlanner.restedDays(jeans, now: now))
    }

    func testSwapOnlyReplacesOnePiece() {
        let shirt = piece(.top, "#F4F2EE")
        let jeans = piece(.bottom, "#1F2A44")
        let sneakers = piece(.shoes, "#F2F2F0")
        let loafers = piece(.shoes, "#5A3A25")
        let boots = piece(.shoes, "#1B1B1D")
        let all = [shirt, jeans, sneakers, loafers, boots]
        let base = OutfitPlanner.rate([shirt, jeans, sneakers], occasion: .casual, weather: .mild, now: Date())
        let options = OutfitPlanner.swapOptions(in: base, replacing: sneakers.id, from: all, occasion: .casual, weather: .mild)
        XCTAssertEqual(options.count, 2)
        for option in options {
            XCTAssertTrue(option.pieces.contains(shirt) && option.pieces.contains(jeans))
            XCTAssertFalse(option.pieces.contains(sneakers))
            XCTAssertEqual(option.pieces.filter { $0.category == .shoes }.count, 1)
        }
        XCTAssertTrue(OutfitPlanner.swapOptions(in: base, replacing: shirt.id, from: all, occasion: .casual, weather: .mild).isEmpty)
    }

    func testOwnOutfitsStoreAndRate() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "stilfaden.tests.own"))
        defaults.removePersistentDomain(forName: "stilfaden.tests.own")
        let shirt = piece(.top, "#F4F2EE"), jeans = piece(.bottom, "#1F2A44")
        XCTAssertFalse(OwnOutfits.add([shirt.id], defaults: defaults), "eine Kombi braucht mindestens zwei Teile")
        XCTAssertTrue(OwnOutfits.add([shirt.id, jeans.id], defaults: defaults))
        XCTAssertTrue(OwnOutfits.add([jeans.id, shirt.id], defaults: defaults))
        XCTAssertEqual(OwnOutfits.all(defaults: defaults).count, 1, "dieselbe Auswahl nur einmal")
        let own = try XCTUnwrap(OutfitPlanner.own([shirt.id, jeans.id], from: [shirt, jeans], occasion: .casual, weather: .mild))
        XCTAssertTrue(own.isOwn)
        XCTAssertEqual(own.reasons.first, .own)
        XCTAssertNil(OutfitPlanner.own([shirt.id, UUID()], from: [shirt, jeans], occasion: .casual, weather: .mild), "Teil fehlt")
        let backup = ClosetBackup(createdAt: Date(timeIntervalSince1970: 1_700_000_000), pieces: [], worn: [], outfits: [[shirt.id, jeans.id]])
        XCTAssertEqual(try ClosetBackup.decode(ClosetBackup.encoder().encode(backup)).outfits, [[shirt.id, jeans.id]], "Sicherung behält eigene Kombis")
        OwnOutfits.remove(try XCTUnwrap(OwnOutfits.all(defaults: defaults).first).id, defaults: defaults)
        XCTAssertTrue(OwnOutfits.all(defaults: defaults).isEmpty)
    }

    @MainActor
    func testBuildKeepsOnePiecePerKind() {
        let top1 = UUID(), top2 = UUID(), jeans = UUID(), dress = UUID(), ring = UUID(), scarf = UUID()
        let kinds: [UUID: GarmentCategory] = [top1: .top, top2: .top, jeans: .bottom, dress: .dress, ring: .accessory, scarf: .accessory]
        XCTAssertEqual(BuildOutfitView.adding(.top, to: [top1, jeans], categoryOf: { kinds[$0] }), [jeans])
        XCTAssertEqual(BuildOutfitView.adding(.dress, to: [top1, jeans, ring], categoryOf: { kinds[$0] }), [ring])
        XCTAssertEqual(BuildOutfitView.adding(.bottom, to: [dress], categoryOf: { kinds[$0] }), [])
        XCTAssertEqual(BuildOutfitView.adding(.accessory, to: [ring], categoryOf: { kinds[$0] }), [ring], "mehrere Accessoires erlaubt")
        XCTAssertEqual(BuildOutfitView.adding(.top, to: [top1, jeans], layer: true, categoryOf: { kinds[$0] }), [top1, jeans],
                       "als Lage bleibt das erste Oberteil")
        _ = (top2, scarf)
    }

    @MainActor
    func testSeriesColorPicksNearestShade() {
        let palette = ManualGarmentView.palette.map(\.hex)
        let navy = SeriesColor.nearest(hex: "#22304A", in: palette)
        XCTAssertEqual(navy.map { ManualGarmentView.palette[$0].key }, "shade.navy")
        let white = SeriesColor.nearest(hex: "#FAFAF7", in: palette)
        XCTAssertEqual(white.map { ManualGarmentView.palette[$0].key }, "shade.white")
        XCTAssertNil(SeriesColor.nearest(hex: "kaputt", in: palette))
        XCTAssertEqual(SeriesColor.hex(1, 0, 0), "#FF0000")
        XCTAssertEqual(SeriesColor.name(category: "Oberteil", color: "Weiß"), "Oberteil Weiß")
    }

    /// Messlatte Nr. 38: Der Teilen-Text fügt keine geschätzten Zahlen hinzu, und Unsicheres steht mit Vorbehalt darin.
    func testShareTextHasNoEstimatedNumbers() throws {
        var analysis = try demo()
        let text = ShareSummary.text(analysis)
        XCTAssertFalse(text.contains { $0.isNumber }, "keine Zahl, die die App aus dem Foto schätzt")
        XCTAssertTrue(text.contains(T("unsure.share.items")), "Beispiel hat ein unsicheres Teil")
        for index in analysis.items.indices { analysis.items[index].confidence = "sure" }
        XCTAssertFalse(ShareSummary.text(analysis).contains(T("unsure.share.items")))
    }
}
