import XCTest
@testable import Stilfaden

/// Mängel der Nachprüfung vom 28.12.2026, der Teil ohne Oberfläche und Speicher (M1 bis M5 und kleine Mängel).
final class NachpruefungTests: XCTestCase {
    private let day: TimeInterval = 86_400

    private func piece(_ category: GarmentCategory, _ hex: String = "#F4F2EE", formality: Int = 3, warmth: Warmth = .medium,
                       occasions: Set<Occasion> = [], worn: Double? = 10, added: Double = 200, name: String? = nil) -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: warmth, occasions: occasions, wearCount: 3,
                     lastWorn: worn.map { Date().addingTimeInterval(-$0 * day) }, addedAt: Date().addingTimeInterval(-added * day),
                     kind: name.flatMap { PieceKind.of(category: category, name: $0, warmth: warmth, formality: formality) })
    }

    private func item(_ name: String, _ category: String, _ hex: String, formality: Int = 3) throws -> DetectedItem {
        let json: [String: Any] = ["name": name, "category": category, "color_name": "Farbe", "color_hex": hex, "formality": formality,
                                   "warmth": "medium", "confidence": "sure"]
        return try JSONDecoder().decode(DetectedItem.self, from: JSONSerialization.data(withJSONObject: json))
    }

    private func analysis(_ items: [String], sentence: String? = nil, rated: Bool? = nil) throws -> OutfitAnalysis {
        var json: [String: Any] = [
            "is_clothing": true, "detected_occasion": "casual", "strengths": ["Ruhige Farben."], "improvements": [], "pairings": [],
            "care_tip": "", "note": "",
            "items": items.map { ["name": $0, "category": "top", "color_name": "Blau", "color_hex": "#2F4670", "confidence": "sure"] },
            "rating": ["verdict": "Hemd und Jeans", "summary": "Passt.", "colors": "good", "coherence": "good", "occasion_match": "good"]
        ]
        if let sentence { json["user_sentence"] = sentence }
        if let rated { json["rated"] = rated }
        return try JSONDecoder().decode(OutfitAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
    }

    // MARK: M1 Anlass und Wetter gehen vor

    /// 20 Teile, alle seit 60 Tagen im Schrank und nie getragen, zwei volle Arbeits-Kombis.
    private func oldCloset() -> [PlannerPiece] {
        func add(_ category: GarmentCategory, _ hex: String, _ formality: Int, _ occasions: Set<Occasion>) -> PlannerPiece {
            piece(category, hex, formality: formality, occasions: occasions, worn: nil, added: 60)
        }
        var out = [add(.top, "#FFFFFF", 4, [.work]), add(.top, "#A4B9DA", 4, [.work]), add(.bottom, "#1F2A44", 4, [.work]),
                   add(.bottom, "#3A3B3F", 4, [.work]), add(.shoes, "#5A3A25", 4, [.work]), add(.shoes, "#1B1B1D", 4, [.work])]
        for hex in ["#C0392B", "#808080", "#E0B24A", "#3C7A4B", "#F4F2EE"] { out.append(add(.top, hex, 1, [.sport, .casual])) }
        for hex in ["#2F4670", "#333333", "#8EAACB", "#D8C3A5"] { out.append(add(.bottom, hex, 1, [.sport, .casual])) }
        for hex in ["#FFFFFF", "#C0392B", "#2F6FD1"] { out.append(add(.shoes, hex, 1, [.sport])) }
        out += [add(.dress, "#1B1B1D", 5, [.festive]), add(.dress, "#E0B24A", 3, [.casual])]
        return out
    }

    func testOldUnwornClosetStillMatchesTheOccasion() {
        let closet = oldCloset()
        XCTAssertEqual(closet.count, 20)
        let list = OutfitPlanner.suggest(from: closet, occasion: .work, weather: .mild)
        XCTAssertFalse(list.isEmpty)
        for outfit in list { XCTAssertTrue(outfit.pieces.allSatisfy { $0.occasions.contains(.work) }, "nur Arbeits-Teile, solange es sie gibt") }
        let trip = TripPlanner.plan(from: closet, days: 5, occasions: [.work], weather: .mild)
        XCTAssertEqual(trip.days.count, 5)
        XCTAssertTrue(trip.days.flatMap(\.pieces).allSatisfy { $0.occasions.contains(.work) }, "auch auf der Reise")
        let week = WeekPlanner.fill(from: closet, occasions: Array(repeating: .work, count: 7), taken: [:], weather: .mild)
        let suits = Set(closet.filter { $0.occasions.contains(.work) }.map(\.id))
        XCTAssertEqual(week.count, 7)
        XCTAssertTrue(week.values.allSatisfy { Set($0).isSubset(of: suits) }, "auch in der Woche")
    }

    /// Zufallsschränke von einem Tag bis zu einem Jahr: Unpassendes nur, wenn von dieser Art nichts Passendes da ist.
    func testRandomClosetsNeverShowAMisfitWhileSomethingFits() {
        var seed: UInt64 = 20_261_228
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        var checked = 0
        let hexes = ["#FFFFFF", "#1B1B1D", "#1F2A44", "#C0392B", "#3C7A4B", "#E0B24A", "#8E8E93", "#A4B9DA", "#D8C3A5"]
        for _ in 0..<40 {
            var closet: [PlannerPiece] = []
            for _ in 0..<(16 + random(14)) {
                let kind = [GarmentCategory.top, .top, .bottom, .bottom, .shoes, .dress, .outerwear][random(7)]
                let formality = 1 + random(5), added = Double(1 + random(365))
                let occasions = Set(Occasion.allCases.filter { abs($0.targetFormality - Double(formality)) <= 1 })
                closet.append(piece(kind, hexes[random(hexes.count)], formality: formality, warmth: Warmth.allCases[random(Warmth.allCases.count)],
                                    occasions: occasions, worn: random(3) == 0 ? nil : Double(random(Int(added) + 1)), added: added))
            }
            for occasion in Occasion.allCases {
                for weather in Weather.allCases {
                    let pool = closet.filter { OutfitPlanner.allowed($0, weather: weather) && OutfitPlanner.suits($0, occasion: occasion) }
                    // Gibt es überhaupt eine Kombi, die zu Anlass und Wetter ganz passt?
                    func good(_ pieces: [PlannerPiece]) -> Bool { OutfitPlanner.strains(pieces, weather: weather) == 0 }
                    let tops = pool.filter { $0.category == .top }, bottoms = pool.filter { $0.category == .bottom }
                    let mains = pool.contains { $0.category == .dress } || tops.contains { top in bottoms.contains { good([top, $0]) } }
                    guard mains, pool.contains(where: { $0.category == .shoes && good([$0]) }),
                          weather != .cold || pool.contains(where: { $0.category == .outerwear && good([$0]) }) else { continue }
                    checked += 1
                    let list = TodayList.make(from: closet, worn: [], planned: [], own: [], occasion: occasion, weather: weather)
                    XCTAssertFalse(list.isEmpty)
                    XCTAssertTrue(list.allSatisfy { $0.pieces.allSatisfy { OutfitPlanner.suits($0, occasion: occasion) } },
                                  "\(occasion) bei \(weather): ein unpassendes Teil, obwohl Passendes da ist")
                }
            }
        }
        XCTAssertGreaterThan(checked, 100, "genug Schränke mit Passendem")
    }

    // MARK: M2 Jacke und Schuhe

    func testMissingCoatLooksIntoTheCloset() throws {
        let shirt = piece(.top), jeans = piece(.bottom, "#1F2A44"), shoes = piece(.shoes, "#5A3A25"), coat = piece(.outerwear, "#3A3B3F", warmth: .warm)
        let own = try XCTUnwrap(OutfitPlanner.own([shirt.id, jeans.id, shoes.id], from: [shirt, jeans, shoes], occasion: .casual, weather: .cold))
        XCTAssertEqual(OutfitGap.find(own, closet: [shirt, jeans, shoes], occasion: .casual, weather: .cold, chosen: false), .noCoat)
        XCTAssertEqual(OutfitGap.find(own, closet: [shirt, jeans, shoes, coat], occasion: .casual, weather: .cold, chosen: false), .addCoat)
        XCTAssertNil(OutfitGap.find(own, closet: [shirt, jeans, shoes, coat], occasion: .casual, weather: .mild, chosen: false))
        let fuller = OutfitPlanner.adding(.outerwear, to: own, from: [shirt, jeans, shoes, coat], occasion: .casual, weather: .cold)
        XCTAssertEqual(fuller.map { Set($0.pieces.map(\.id)) }, [shirt.id, jeans.id, shoes.id, coat.id])
    }

    func testMissingShoesLookIntoTheCloset() throws {
        let shirt = piece(.top), jeans = piece(.bottom, "#1F2A44"), shoes = piece(.shoes, "#5A3A25")
        let own = try XCTUnwrap(OutfitPlanner.own([shirt.id, jeans.id], from: [shirt, jeans], occasion: .casual, weather: .mild))
        XCTAssertEqual(OutfitGap.find(own, closet: [shirt, jeans], occasion: .casual, weather: .mild, chosen: false), .noShoes)
        XCTAssertEqual(OutfitGap.find(own, closet: [shirt, jeans, shoes], occasion: .casual, weather: .mild, chosen: false), .addShoes)
        XCTAssertNil(OutfitGap.find(own, closet: [shirt, jeans, shoes], occasion: .casual, weather: .mild, chosen: true), "selbst geplant ist Absicht")
    }

    func testMissingPiecesForAnOccasionAreNamed() throws {
        let hoodie = piece(.top, "#808080", formality: 1, occasions: [.sport]), trousers = piece(.bottom, "#1F2A44", formality: 4, occasions: [.work])
        let shoes = piece(.shoes, "#5A3A25", formality: 4, occasions: [.work])
        let closet = [hoodie, trousers, shoes]
        let shown = try XCTUnwrap(OutfitPlanner.suggest(from: closet, occasion: .work, weather: .mild).first)
        XCTAssertEqual(OutfitGap.find(shown, closet: closet, occasion: .work, weather: .mild, chosen: false), .occasion([.top]))
    }

    // MARK: M3 Eigene Teile wiederfinden

    func testAllNamesGoOutInSeveralFields() {
        let names = (1...60).map { "Hellblaues Hemd \($0)" }
        let fields = WardrobeContext.fields(names)
        XCTAssertTrue(Set(fields.keys).isSubset(of: Set(WardrobeContext.keys)))
        XCTAssertTrue(fields.values.allSatisfy { $0.count <= 290 }, "der Vermittler schneidet bei 300 ab")
        XCTAssertEqual(WardrobeContext.keys.compactMap { fields[$0] }.joined(separator: ", "), names.joined(separator: ", "), "keines fehlt, keines doppelt")
        XCTAssertEqual(WardrobeContext.fields(["Weiße Bluse", "Helle Jeans"]), ["wardrobe": "Weiße Bluse, Helle Jeans"])
        XCTAssertTrue(WardrobeContext.fields([]).isEmpty)
    }

    func testForgottenPiecesAreAmongTheFirstNames() {
        let old = Date().addingTimeInterval(-300 * day), new = Date()
        var entries = (0..<30).map { WardrobeContext.Entry(name: "Oberteil \($0)", category: .top, wears: 100 - $0, since: new) }
        entries.append(.init(name: "Vergessene Bluse", category: .top, wears: 0, since: old))
        entries.append(.init(name: "Gürtel", category: .accessory, wears: 200, since: new))
        entries.append(.init(name: "Lederschuhe", category: .shoes, wears: 1, since: new))
        let order = WardrobeContext.order(entries)
        XCTAssertEqual(order.count, entries.count)
        XCTAssertEqual(order.first, "Oberteil 0")
        XCTAssertLessThan(order.firstIndex(of: "Vergessene Bluse") ?? 99, 4)
        XCTAssertLessThan(order.firstIndex(of: "Lederschuhe") ?? 99, 4, "jede Art kommt früh vor")
        XCTAssertEqual(order.last, "Gürtel")
    }

    func testSimilarOwnPieceIsAskedForNotPreselected() throws {
        // 30 Teile; das 25. ist das „Hellblaue Hemd“, die KI nennt es „Blaues Hemd“.
        var closet = (0..<30).map { piece($0.isMultiple(of: 2) ? .bottom : .shoes, "#5A3A25", name: "Teil \($0)") }
        closet[24] = piece(.top, "#A4B9DA", formality: 4, warmth: .light, name: "Hellblaues Hemd")
        let found = try item("Blaues Hemd", "top", "#9DB4D8")
        XCTAssertEqual(OwnedGuess.candidates(for: found.piece, in: closet).first, closet[24].id)
        XCTAssertTrue(OwnedGuess.candidates(for: try item("Rotes Hemd", "top", "#C0392B").piece, in: closet).isEmpty)
    }

    // MARK: M4 „So etwas hast du schon“

    func testOnlyTheSameKindCountsAsSimilar() {
        typealias Thing = (name: String, hex: String, formality: Int)
        func check(_ category: GarmentCategory, _ new: Thing, _ old: Thing) -> ClosetMatch {
            let base = [piece(.top, "#F4F2EE", name: "Weißes T-Shirt"), piece(.top, "#8E8E93", name: "Grauer Pullover"),
                        piece(.dress, "#E0B24A", name: "Gelbes Kleid"), piece(.top, "#1F2A44", name: "Blaues Hemd"),
                        piece(.bag, "#8B5A2B", name: "Braune Tasche")]
            return ClosetMatch.check(piece(category, new.hex, formality: new.formality, name: new.name),
                                     closet: base + [piece(category, old.hex, formality: old.formality, name: old.name)])
        }
        let trousers: Thing = ("Schwarze Stoffhose", "#1B1B1D", 4)
        let pairs: [(GarmentCategory, Thing, Thing)] = [
            (.bottom, ("Schwarzer Rock", "#1B1B1D", 4), trousers), (.bottom, ("Jeansrock", "#2F4670", 2), ("Jeans", "#2F4670", 2)),
            (.accessory, ("Schwarzer Gürtel", "#1B1B1D", 3), ("Schwarze Mütze", "#1B1B1D", 3)),
            (.shoes, ("Schwarze Stiefel", "#1B1B1D", 3), ("Schwarze Sneaker", "#1B1B1D", 3)),
            (.outerwear, ("Schwarzer Blazer", "#1B1B1D", 4), ("Schwarze Lederjacke", "#1B1B1D", 4)),
            (.bottom, ("Dunkelblaue Stoffhose", "#1F2A44", 4), trousers)
        ]
        for (category, new, old) in pairs {
            XCTAssertNotEqual(check(category, new, old).verdict, .similarOwned, "\(new.name) gegen \(old.name)")
        }
        XCTAssertEqual(check(.bottom, trousers, trousers).verdict, .similarOwned)
        let unnamed = check(.shoes, ("Schwarze Schuhe", "#1B1B1D", 3), ("Schwarze Sneaker", "#1B1B1D", 3))
        XCTAssertNotEqual(unnamed.verdict, .similarOwned)
        XCTAssertEqual(unnamed.alike.count, 1, "höchstens „Farblich ähnlich“")
    }

    // MARK: M5 Eigener Text

    func testOwnSentenceStaysInEveryRequest() throws {
        let first = try analysis(["Hemd", "Jeans", "Schuhe"], sentence: "Hochzeit im Garten")
        let base = ["mode": "outfit", "occasion": "casual"]
        let question = Corrections.questionRequest(base, analysis: first, question: "Welche Schuhe?")
        XCTAssertEqual(question["description"], "Hochzeit im Garten")
        XCTAssertEqual(question["question"], "Welche Schuhe?")
        XCTAssertEqual(question["previous"], "Hemd und Jeans. Passt.")
        let edits = first.items.enumerated().map { index, item -> PieceEdit in
            var edit = PieceEdit(index: index, item: item)
            edit.name = "Ein ziemlich lang benanntes Kleidungsstück Nummer \(index) mit vielen Worten"
            return edit
        }
        let note = "Die Feier ist draußen auf der Wiese, es wird abends kühl, und ich möchte darin tanzen können."
        let again = Corrections.rerunRequest(base, analysis: first, edits: edits, note: note)
        XCTAssertEqual(again["description"], "Hochzeit im Garten")
        XCTAssertEqual(again["note"], note, "auch bei drei geänderten Teilen")
        XCTAssertNotNil(again["corrections"])
        XCTAssertTrue(again.values.allSatisfy { $0.count <= 300 })
        let plain = Corrections.rerunRequest(base, analysis: try analysis(["Hemd"]), edits: [], note: " ")
        XCTAssertEqual(plain, base, "nichts eingetippt, nichts zusätzlich gesendet")
    }

    func testOwnedChoiceInCorrections() throws {
        let first = try analysis(["Blaues Hemd"])
        var edit = PieceEdit(index: 0, item: first.items[0])
        edit.owned = "Hellblaues Hemd"
        edit.name = "Hemd"
        XCTAssertEqual(Corrections.apply([edit], to: first).items.first?.ownedMatch, "Hellblaues Hemd")
        XCTAssertTrue(Corrections.summary([edit], original: first.items, note: "").contains("Hellblaues Hemd"))
    }

    func testChildrenGetNoRating() throws {
        XCTAssertFalse(try analysis(["Regenjacke"], rated: false).isRated)
        XCTAssertTrue(try analysis(["Regenjacke"]).isRated, "ältere Ergebnisse behalten ihre Auswertung")
    }

    // MARK: Kleine Mängel

    func testLightJacketsAlsoOnMildDays() {
        let shirt = piece(.top, "#FFFFFF", formality: 4), trousers = piece(.bottom, "#1F2A44", formality: 4), shoes = piece(.shoes, "#5A3A25", formality: 4)
        let blazer = piece(.outerwear, "#1F2A44", formality: 4, warmth: .medium), parka = piece(.outerwear, "#3A3B3F", warmth: .warm)
        let list = OutfitPlanner.suggest(from: [shirt, trousers, shoes, blazer, parka], occasion: .work, weather: .mild)
        XCTAssertTrue(list.contains { $0.pieces.contains(blazer) }, "K2: Blazer bei Mild")
        XCTAssertFalse(list.contains { $0.pieces.contains(parka) })
    }

    func testNoSandalsInTheColdAndNoWoolWithShorts() {
        let shirt = piece(.top), jeans = piece(.bottom, "#1F2A44"), coat = piece(.outerwear, "#3A3B3F", warmth: .warm)
        let sandals = piece(.shoes, "#D8C3A5", warmth: .light, worn: nil), boots = piece(.shoes, "#5A3A25", warmth: .warm)
        let cold = OutfitPlanner.suggest(from: [shirt, jeans, coat, sandals, boots], occasion: .casual, weather: .cold, strict: true)
        XCTAssertFalse(cold.isEmpty)
        XCTAssertFalse(cold.contains { $0.pieces.contains(sandals) }, "K3: Sandalen bei Kalt")
        let wool = piece(.top, "#E6DCC8", warmth: .warm), shorts = piece(.bottom, "#D8C3A5", warmth: .light)
        let mild = OutfitPlanner.suggest(from: [shirt, jeans, wool, shorts, boots], occasion: .casual, weather: .mild, strict: true)
        XCTAssertFalse(mild.contains { $0.pieces.contains(wool) && $0.pieces.contains(shorts) }, "K3: Strick mit kurzer Hose")
    }

    func testRecentlyWornCountsCalendarDays() throws {
        let calendar = Calendar.current
        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 7, minute: 15)))
        for (hour, minute) in [(0, 5), (7, 30), (23, 50)] {
            var item = piece(.top)
            item.lastWorn = calendar.date(from: DateComponents(year: 2026, month: 12, day: 26, hour: hour, minute: minute))
            XCTAssertTrue(OutfitPlanner.recentlyWorn(item, now: morning), "K5: vorgestern um \(hour):\(minute)")
            item.lastWorn = calendar.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: hour, minute: minute))
            XCTAssertFalse(OutfitPlanner.recentlyWorn(item, now: morning))
        }
    }

    func testNewDayStartsWithTheFirstOutfit() throws {
        let shirts = [piece(.top), piece(.top, "#1F2A44")], jeans = piece(.bottom, "#1F2A44")
        let list = shirts.compactMap { OutfitPlanner.own([$0.id, jeans.id], from: shirts + [jeans], occasion: .casual, weather: .mild) }
        let second = Set(try XCTUnwrap(list.last).pieces.map(\.id))
        XCTAssertEqual(TodayList.page(showing: second, in: list, sameDay: true), 1)
        XCTAssertEqual(TodayList.page(showing: second, in: list, sameDay: false), 0, "K6")
        XCTAssertEqual(TodayList.page(showing: [], in: list, sameDay: true), 0)
    }

    func testRestedIsOnlySaidWhenTrueForEveryPiece() {
        let shirt = piece(.top, worn: 30), fresh = piece(.bottom, "#1F2A44", worn: 1), rested = piece(.bottom, "#1F2A44", worn: 30)
        func reasons(_ bottom: PlannerPiece) -> [OutfitSuggestion.Reason] {
            OutfitPlanner.suggest(from: [shirt, bottom], occasion: .casual, weather: .mild).first?.reasons ?? []
        }
        XCTAssertFalse(reasons(fresh).contains(.rested), "K13")
        XCTAssertTrue(reasons(rested).contains(.rested))
    }

    func testExportUsesTheTimeZoneOfThePhone() throws {
        let vienna = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna")), utc = try XCTUnwrap(TimeZone(identifier: "UTC"))
        // 28.12.2026, 0:30 Uhr in Wien ist in Weltzeit noch der 27.
        let date = try XCTUnwrap(ISO8601DateFormatter().date(from: "2026-12-27T23:30:00Z"))
        let row = ClosetExport.Row(name: "Hemd", category: "Oberteil", color: "Weiß", price: nil, wears: 1, lastWorn: date)
        XCTAssertTrue(ClosetExport.csv([row], timeZone: vienna).contains("2026-12-28"), "K12")
        XCTAssertTrue(ClosetExport.csv([row], timeZone: utc).contains("2026-12-27"))
    }
}
