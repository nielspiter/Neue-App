import XCTest
@testable import Stilfaden

/// Zweite Nachprüfung vom 28.12.2026 (N1, N2, R1 bis R5), der Teil ohne Oberfläche und Speicher.
final class Nachpruefung2Tests: XCTestCase {
    private func piece(_ category: GarmentCategory, _ hex: String = "#F4F2EE", formality: Int = 3, warmth: Warmth = .medium,
                       occasions: Set<Occasion> = [], worn: Double? = 10, name: String = "") -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: warmth, occasions: occasions, wearCount: 3,
                     lastWorn: worn.map { Date().addingTimeInterval(-$0 * 86_400) }, addedAt: Date().addingTimeInterval(-200 * 86_400),
                     kind: PieceKind.of(category: category, name: name, warmth: warmth, formality: formality),
                     families: PieceKind.families(category: category, name: name))
    }

    private func item(_ name: String, _ category: String = "top", _ hex: String = "#1B1B1D") throws -> DetectedItem {
        let json: [String: Any] = ["name": name, "category": category, "color_name": "Farbe", "color_hex": hex, "confidence": "sure"]
        return try JSONDecoder().decode(DetectedItem.self, from: JSONSerialization.data(withJSONObject: json))
    }

    private func analysis(_ items: [String], usable: Bool = true, several: Bool? = nil, note: String = "") throws -> OutfitAnalysis {
        var json: [String: Any] = [
            "is_clothing": usable, "detected_occasion": "casual", "strengths": [], "improvements": [], "pairings": [], "care_tip": "", "note": note,
            "items": items.map { ["name": $0, "category": "top", "color_name": "Blau", "color_hex": "#2F4670", "confidence": "sure"] },
            "rating": ["verdict": "Hemd und Jeans", "summary": "Passt.", "colors": "good", "coherence": "good", "occasion_match": "good"]
        ]
        if let several { json["several_people"] = several }
        return try JSONDecoder().decode(OutfitAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
    }

    // MARK: N1 Selbst gebaute Kombis

    func testOwnOutfitAppearsWhenOneMainPieceSuits() {
        let shirt = piece(.top, occasions: [.casual]), skirt = piece(.bottom, "#1B1B1D", occasions: [.work])
        func shown(_ occasion: Occasion) -> Bool {
            TodayList.make(from: [shirt, skirt], worn: [], planned: [], own: [[shirt.id, skirt.id]], occasion: occasion, weather: .mild)
                .contains(where: \.isOwn)
        }
        XCTAssertTrue(shown(.casual))
        XCTAssertTrue(shown(.work))
        XCTAssertFalse(shown(.sport), "steht dann mit Hinweis unter „Deine Kombis“")
    }

    func testOwnOutfitGetsAHintInsteadOfHiding() {
        let shirt = piece(.top, occasions: [.casual]), skirt = piece(.bottom, "#1B1B1D", occasions: [.work])
        let coat = piece(.outerwear, "#3A3B3F", warmth: .warm)
        XCTAssertEqual(OwnFit.hint([shirt, skirt], occasion: .work, weather: .mild), .occasion)
        XCTAssertEqual(OwnFit.hint([shirt, skirt, coat], occasion: .work, weather: .warm), .weather)
        XCTAssertNil(OwnFit.hint([shirt], occasion: .casual, weather: .mild))
    }

    // MARK: N2 Gespeichert wird nur auf „Speichern“

    func testOnlyTheSaveButtonLeadsToSaving() {
        let id = UUID()
        // Über die Zeile, auch wenn es die letzte offene Frage ist.
        var row = OwnQuestions()
        row.openFromRow(1)
        XCTAssertEqual(row.asking, 1)
        XCTAssertFalse(row.answerInWindow(1, .existing(id)), "Antworten ist nicht Speichern")
        XCTAssertEqual(row.answers[1], .existing(id))
        XCTAssertNil(row.asking)
        // Über die Knöpfe unter der Zeile.
        var inline = OwnQuestions()
        inline.answerInRow(0, .new)
        XCTAssertEqual(inline.answers[0], .new)
        XCTAssertNil(inline.asking)
        // Über „Speichern“: erst alle Fragen, dann speichern. iOS schließt das Fenster vor oder nach der Antwort.
        var save = OwnQuestions()
        XCTAssertFalse(save.pressSave(firstOpen: 0))
        XCTAssertTrue(save.answerInWindow(0, .new))
        XCTAssertFalse(save.pressSave(firstOpen: 2))
        save.windowClosed()
        XCTAssertTrue(save.answerInWindow(2, .new))
        XCTAssertTrue(save.pressSave(firstOpen: nil))
    }

    func testAbandonedSaveDoesNotSaveLater() {
        for close in [{ (own: inout OwnQuestions) in own.cancel() }, { (own: inout OwnQuestions) in own.windowClosed() }] {
            var own = OwnQuestions()
            XCTAssertFalse(own.pressSave(firstOpen: 0))
            close(&own)
            own.openFromRow(0)
            XCTAssertFalse(own.answerInWindow(0, .new), "abgebrochen, danach nur die Zeile beantwortet")
        }
        var mixed = OwnQuestions()
        _ = mixed.pressSave(firstOpen: 0)
        mixed.windowClosed()
        mixed.answerInRow(0, .new)
        mixed.openFromRow(1)
        XCTAssertFalse(mixed.answerInWindow(1, .new))
    }

    // MARK: R1 Nachfrage auch bei anders gelesener Art

    func testAskingIsOnlySilentForClearlyDifferentKinds() throws {
        func asks(_ category: GarmentCategory, _ new: String, _ old: String) throws -> Bool {
            !OwnedGuess.candidates(for: try item(new, category.rawValue).piece, in: [piece(category, "#1B1B1D", name: old)]).isEmpty
        }
        let same: [(GarmentCategory, String, String)] = [
            (.bottom, "Schwarze Hose", "Schwarze Stoffhose"), (.bottom, "Schwarze Hose", "Schwarze Jeans"), (.shoes, "Schwarze Stiefel", "Schwarze Stiefeletten"),
            (.top, "Schwarzes Poloshirt", "Schwarzes T-Shirt"), (.top, "Schwarzes Poloshirt", "Schwarzes Hemd"), (.bag, "Schwarze Handtasche", "Schwarzer Rucksack"),
            (.shoes, "Schwarze Schuhe", "Schwarze Sneaker"), (.bottom, "Lieblingsteil", "Schwarzer Rock"), (.top, "Black shirt", "Black T-shirt")
        ]
        for (category, new, old) in same { XCTAssertTrue(try asks(category, new, old), "\(new) und \(old)") }
        let different: [(GarmentCategory, String, String)] = [
            (.bottom, "Schwarzer Rock", "Schwarze Hose"), (.bottom, "Schwarze Shorts", "Schwarze Stoffhose"), (.accessory, "Schwarzer Gürtel", "Schwarze Mütze"),
            (.shoes, "Schwarze Stiefel", "Schwarze Sneaker"), (.outerwear, "Schwarzer Blazer", "Schwarze Lederjacke"), (.top, "Schwarzer Pullover", "Schwarzes T-Shirt")
        ]
        for (category, new, old) in different { XCTAssertFalse(try asks(category, new, old), "\(new) und \(old)") }
    }

    // MARK: R2 Korrekturen und Notiz bleiben

    func testCorrectionsAndNoteStayForLaterRequests() throws {
        let first = try analysis(["Hemd", "Jeans"])
        var edit = PieceEdit(index: 0, item: first.items[0])
        edit.name = "Weiße Bluse"
        let memory = Corrections.Memory().adding([edit], original: first.items, note: "Es ist eine Hochzeit")
        let question = Corrections.questionRequest(["mode": "outfit"], analysis: first, question: "Welche Schuhe?", memory: memory)
        XCTAssertTrue(question["corrections"]?.contains("Weiße Bluse") ?? false)
        XCTAssertEqual(question["note"], "Es ist eine Hochzeit")
        // Zweite Prüfung: Dasselbe Teil noch einmal berichtigt, dann zählt nur die letzte Angabe.
        let second = try analysis(["Weiße Bluse", "Jeans"])
        var again = PieceEdit(index: 0, item: second.items[0])
        again.name = "Seidentop"
        var other = PieceEdit(index: 1, item: second.items[1])
        other.removed = true
        let request = Corrections.rerunRequest(["mode": "outfit"], analysis: second, edits: [again, other], note: "Am Abend", memory: memory)
        let text = try XCTUnwrap(request["corrections"])
        XCTAssertTrue(text.contains("Hemd is: Seidentop"), text)
        XCTAssertFalse(text.contains("Weiße Bluse"), text)
        XCTAssertTrue(text.contains("Jeans is not in the photo"), text)
        XCTAssertEqual(request["note"], "Am Abend; Es ist eine Hochzeit")
        // Ohne Neues geht das Alte trotzdem mit.
        let plain = Corrections.rerunRequest([:], analysis: second, edits: [], note: "", memory: memory)
        XCTAssertTrue(plain["corrections"]?.contains("Weiße Bluse") ?? false)
        XCTAssertEqual(plain["note"], "Es ist eine Hochzeit")
    }

    func testRememberedTextStaysWithinTheLimit() throws {
        let items = try analysis((0..<8).map { "Ein ziemlich lang benanntes Kleidungsstück \($0)" }).items
        var memory = Corrections.Memory()
        for round in 0..<4 {
            let edits = items.enumerated().map { index, item -> PieceEdit in
                var edit = PieceEdit(index: index, item: item)
                edit.name = "Runde \(round) mit einem ebenfalls langen Namen \(index)"
                return edit
            }
            memory = memory.adding(edits, original: items, note: String(repeating: "Notiz \(round) ", count: 30))
        }
        let request = Corrections.questionRequest([:], analysis: try analysis(["Hemd"]), question: "?", memory: memory)
        XCTAssertTrue(request.values.allSatisfy { $0.count <= 290 })
    }

    // MARK: R3 Ein Teil mehr

    func testOneMorePieceNamesTheOneWithMostNewOutfits() throws {
        let jeans = piece(.bottom, "#2F4670", name: "Jeans"), chinos = piece(.bottom, "#D8C3A5", name: "Chino"), shirt = piece(.top, "#1F2A44", name: "Hemd")
        let shoes = piece(.shoes, "#5A3A25", name: "Lederschuhe")
        let small = try XCTUnwrap(OneMorePiece.idea(for: [jeans, shirt, shoes], occasion: .casual, weather: .mild))
        XCTAssertEqual(small.outfits, 1)
        // Zwei Hosen: Es gibt schon mehr als einen Vorschlag, dann kein Satz.
        XCTAssertNil(OneMorePiece.idea(for: [jeans, chinos, shirt, shoes], occasion: .casual, weather: .mild))
        // Drei Hosen und nur ein Kleid als Vorschlag: Ein Oberteil ergibt drei neue Kombis.
        let dress = piece(.dress, "#1B1B1D", name: "Kleid"), black = piece(.bottom, "#1B1B1D", name: "Stoffhose")
        let idea = try XCTUnwrap(OneMorePiece.idea(for: [jeans, chinos, black, dress, shoes], occasion: .casual, weather: .mild))
        XCTAssertEqual(idea.outfits, 3)
        XCTAssertEqual(StarterPiece.all.first { $0.key == idea.key }?.category, .top)
        XCTAssertNil(OneMorePiece.idea(for: [], occasion: .casual, weather: .mild))
    }

    /// Die genannte Zahl muss stimmen: Mit dem Teil im Schrank gibt es genau so viele Grund-Kombis mehr, die passen.
    func testOneMorePieceOnlyCountsFittingOutfits() throws {
        let sport = piece(.bottom, "#333333", formality: 1, occasions: [.sport]), jeans = piece(.bottom, "#2F4670", occasions: [.casual])
        let shirt = piece(.top, "#1F2A44", occasions: [.casual], name: "Hemd")
        let idea = try XCTUnwrap(OneMorePiece.idea(for: [sport, jeans, shirt], occasion: .casual, weather: .mild))
        XCTAssertEqual(idea.outfits, 1, "die Sporthose zählt im Alltag nicht")
    }

    // MARK: R4 Kopf von „Heute“

    func testNoteGoesFirstAndFirstWeatherIsAskedOpenly() {
        XCTAssertEqual(TodayHead.choose(note: nil, weatherStamp: 0, isOld: true), .firstWeather)
        XCTAssertEqual(TodayHead.choose(note: nil, weatherStamp: 1_700_000_000, isOld: true), .weather)
        XCTAssertEqual(TodayHead.choose(note: nil, weatherStamp: 1_700_000_000, isOld: false), .caption)
        XCTAssertEqual(TodayHead.choose(note: "Für morgen vorgemerkt.", weatherStamp: 0, isOld: true), .note("Für morgen vorgemerkt."))
    }

    // MARK: R5 Mehrere Personen

    func testSeveralPeopleHaveTheirOwnTitle() throws {
        let several = try analysis([], usable: false, several: true)
        XCTAssertEqual(several.noneTitle, T("result.several.title"))
        XCTAssertEqual(several.noneBody, T("result.several.body"))
        XCTAssertNotEqual(T("result.several.title"), "result.several.title")
        let none = try analysis([], usable: false)
        XCTAssertEqual(none.noneTitle, T("result.none.title"))
        XCTAssertEqual(none.noneBody, T("result.none.body"))
        XCTAssertEqual(try analysis([], usable: false, several: true, note: "Bitte nur eine Person.").noneBody, "Bitte nur eine Person.")
    }
}
