import CoreGraphics
import XCTest
import PhotoCore
@testable import Wegbuch

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, der Ausschnitt der Straße und die Anordnung von Zahlen, Schildern und Auto.
@MainActor
final class LookVariantTests: XCTestCase {
    /// iPhone Air und iPhone SE.
    private let sizes: [CGSize] = [CGSize(width: 420, height: 320), CGSize(width: 375, height: 214)]
    private let start = StrassenOrt(name: "Büro")
    private let end = StrassenOrt(name: "Meier GmbH")

    private func part(_ kind: RoadKind?, _ km: Double = 0, _ label: String = "", anchor: Bool = false, selected: Bool = false) -> StrassenTeil {
        StrassenTeil(kind: kind, km: km, label: label, isAnchor: anchor, isSelected: selected)
    }

    /// Wie im Entwurf: Lücke, drei offene Fahrten, die erste oder eine andere gewählt.
    private func openRoad(selected: Int = 2) -> [StrassenTeil] {
        [part(.booked(.privat), 6, "6 km"), part(.hole, 13, "13 km fehlen"), part(.open, 24, "24 km ?", anchor: true, selected: selected == 2),
         part(.open, 24, "24 km ?", selected: selected == 3), part(.booked(.commute), 13, "13 km"),
         part(.open, 13, "13 km ?", selected: selected == 5), part(.ahead)]
    }

    private func plan(_ parts: [StrassenTeil], _ size: CGSize, start: StrassenOrt? = nil, end: StrassenOrt? = nil) -> StrassenPlan {
        StrassenPlan(parts, from: start, to: end, size: size, hasCar: true, measure: StrassenBild.width)
    }

    /// Schilder liegen neben der Straße, Zahlen ganz im Bild und nicht unter dem Auto, nichts überdeckt sich.
    private func check(_ plan: StrassenPlan, _ size: CGSize, _ name: String) {
        let field = CGRect(origin: .zero, size: size)
        var boxes: [CGRect] = plan.texts.values.map(\.box) + plan.signs.map(\.box)
        if let at = plan.carAt { boxes.append(plan.road.carBody(at: at)) }
        for (index, box) in boxes.enumerated() {
            for other in boxes.dropFirst(index + 1) { XCTAssertFalse(box.intersects(other), "\(name): \(box) und \(other)") }
        }
        for text in plan.texts.values {
            XCTAssertTrue(field.contains(text.box), name)
            XCTAssertGreaterThanOrEqual(text.size, 12)
        }
        for sign in plan.signs {
            XCTAssertTrue(field.contains(sign.box), name)
            for x in stride(from: sign.box.minX, through: sign.box.maxX, by: 5) {
                for y in [sign.box.minY + 2, sign.box.midY, sign.box.maxY - 2] {
                    XCTAssertFalse(plan.road.covers(CGPoint(x: x, y: y)), "\(name): Schild \(sign.place.name) auf der Straße")
                }
            }
            XCTAssertFalse(StrassenPlan.crosses(sign.point, sign.foot, plan.texts.values.map(\.box)), "\(name): Strich über einer Zahl")
            let others: [CGRect] = plan.signs.filter { $0 != sign }.map(\.box)
            XCTAssertFalse(StrassenPlan.crosses(sign.point, sign.foot, others), "\(name): Strich über einem anderen Schild")
        }
    }

    /// Das Auto steht ganz im Bild, nicht links angeschnitten.
    private func showsWholeCar(_ plan: StrassenPlan, _ size: CGSize) -> Bool {
        guard let at = plan.carAt else { return false }
        return CGRect(origin: .zero, size: size).contains(plan.road.carBody(at: at))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite = "look-test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = LogbookStore(bookName: "look", directory: folder, defaults: defaults)
        defaults.set("bold", forKey: LookVariant.storageKey)
        store.deleteAll()
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
        try? FileManager.default.removeItem(at: folder)
    }

    func testWindowHasAtMostSevenSections() {
        for count in 1...40 {
            for anchor in 0..<count {
                let window = Rules.roadWindow(count: count, anchor: anchor)
                XCTAssertTrue(window.contains(anchor), "\(count), \(anchor)")
                XCTAssertTrue(window.upperBound <= count)
                let sections: Int = window.count + (window.upperBound == count ? 1 : 0)
                XCTAssertLessThanOrEqual(sections, 7, "\(count), \(anchor)")
            }
            XCTAssertLessThanOrEqual(Rules.roadEnd(count: count).count, 6)
        }
        XCTAssertTrue(Rules.roadWindow(count: 0, anchor: 0).isEmpty)
        XCTAssertTrue(Rules.roadEnd(count: 0).isEmpty)
    }

    /// Größte Schrift der nicht gewählten Abschnitte.
    private func otherSize(_ made: StrassenPlan, _ selected: Int) -> CGFloat {
        let others: [CGFloat] = made.texts.filter { $0.key != selected }.map { $0.value.size }
        return others.max() ?? 0
    }

    func testOpenRoadShowsEveryTripAndBothPlaces() {
        for size in sizes {
            for selected in [2, 3, 5] {
                let made = plan(openRoad(selected: selected), size, start: start, end: end)
                check(made, size, "\(size), \(selected)")
                XCTAssertTrue(showsWholeCar(made, size), "\(size), \(selected)")
                for index in [1, 2, 3, 4, 5] { XCTAssertNotNil(made.texts[index], "\(size): Zahl \(index) fehlt") }
                XCTAssertGreaterThanOrEqual(made.texts[selected]?.size ?? 0, size.width > 375 ? 19 : 17, "gewählte Fahrt gut lesbar, \(size), \(selected)")
                XCTAssertGreaterThan(made.texts[selected]?.size ?? 0, otherSize(made, selected), "gewählte Fahrt größer als jede andere, \(size), \(selected)")
                XCTAssertEqual(made.signs.map(\.place), [start, end], "\(size), \(selected)")
                XCTAssertTrue(staysInside(made, size), "\(size), \(selected)")
            }
        }
    }

    /// Nach dem Eintragen auf dem iPhone SE: Der Strich von „Meier GmbH“ lief quer durch das Schild „Büro“.
    func testLinesNeverCrossTheOtherSign() {
        let after: [StrassenTeil] = [part(.hole, 13, "13 km fehlen"), part(.booked(.business), 24, "24 km"),
                                     part(.open, 24, "24 km ?", anchor: true, selected: true), part(.booked(.commute), 13, "13 km"),
                                     part(.open, 13, "13 km ?"), part(.ahead)]
        let next = StrassenOrt(name: "Büro")
        for size in sizes + [CGSize(width: 402, height: 302), CGSize(width: 375, height: 278)] {
            let made = plan(after, size, start: end, end: next)
            check(made, size, "eingetragen \(size)")
            XCTAssertEqual(made.signs.map(\.place), [end, next], "\(size)")
            if made.signs.count == 2 {
                let one = made.signs[0], two = made.signs[1]
                XCTAssertFalse(StrassenPlan.linesMeet(one.point, one.foot, two.point, two.foot), "Striche kreuzen sich \(size)")
            }
        }
    }

    /// Unterwegs: Das Auto steht ganz im Bild auf dem Stück, das am Schild beginnt.
    func testRunningTripShowsCarAndStart() {
        let before: [StrassenTeil] = [part(.booked(.business), 24, "24 km"), part(.booked(.commute), 13, "13 km"), part(.open, 24, "24 km ?")]
        for size in sizes {
            for count in 1...3 {
                let head: [StrassenTeil] = count < 3 ? [part(nil)] : []
                let parts: [StrassenTeil] = head + Array(before.prefix(count)) + [part(.running, selected: true)]
                let made = plan(parts, size, start: StrassenOrt(name: "Büro"), end: StrassenOrt(name: ""))
                check(made, size, "unterwegs \(size), \(count)")
                XCTAssertEqual(made.signs.map(\.place.name), ["Büro"], "\(size), \(count)")
                XCTAssertEqual(made.texts.count, count, "\(size), \(count)")
                let car: CGRect = made.carAt.map { made.road.carBody(at: $0) } ?? .null
                XCTAssertTrue(CGRect(origin: .zero, size: size).contains(car), "\(size), \(count)")
            }
        }
        XCTAssertEqual(Rules.roadBeforeRunning(count: 8), 5..<8)
        XCTAssertEqual(Rules.roadBeforeRunning(count: 1), 0..<1)
        XCTAssertTrue(Rules.roadBeforeRunning(count: 0).isEmpty)
    }

    /// Vor der ersten Fahrt ist die leere Straße das führende Bild: großes Auto an ihrem Anfang, nichts unten abgeschnitten.
    func testFirstTripShowsTheCarAtTheStartOfTheEmptyRoad() {
        for size in [CGSize(width: 420, height: 317), CGSize(width: 440, height: 340), CGSize(width: 402, height: 294), CGSize(width: 375, height: 170)] {
            let made = plan([part(.ahead)], size)
            check(made, size, "erste Fahrt \(size)")
            XCTAssertTrue(showsWholeCar(made, size), "\(size)")
            XCTAssertTrue(made.texts.isEmpty)
            XCTAssertTrue(made.signs.isEmpty)
            XCTAssertGreaterThan(made.road.carSize, Strasse(size: size).carSize, "Auto größer als auf der vollen Straße \(size)")
            XCTAssertLessThan(made.carAt ?? .greatestFiniteMagnitude, made.road.length / 2, "am Anfang \(size)")
            XCTAssertLessThan(made.road.point(0).x, size.width, "der Anfang ist zu sehen \(size)")
            XCTAssertTrue(endsInside(made, size), "\(size)")
            XCTAssertTrue(staysInside(made, size), "\(size)")
        }
        XCTAssertEqual(Strasse.freshHeight(screen: CGSize(width: 375, height: 667)), 170)
        XCTAssertEqual(Strasse.freshHeight(screen: CGSize(width: 420, height: 912)), 317, accuracy: 0.5)
        XCTAssertLessThanOrEqual(Strasse.freshHeight(screen: CGSize(width: 440, height: 956)), 340)
    }

    /// Die untere Kante der Straße liegt ganz im Bild.
    private func endsInside(_ plan: StrassenPlan, _ size: CGSize) -> Bool {
        let road: Strasse = plan.road
        let seen: [CGPoint] = road.outline(from: 0, to: road.length, half: road.half).filter { $0.x >= 0 && $0.x <= size.width }
        return seen.allSatisfy { $0.y + Strasse.depth <= size.height }
    }

    /// Die ganze Straße liegt im Bild, auch links: Angeschnittenes wirkte wie ein Fehler.
    private func staysInside(_ plan: StrassenPlan, _ size: CGSize) -> Bool {
        let road: Strasse = plan.road
        let edge: [CGPoint] = road.outline(from: 0, to: road.length, half: road.half)
        return edge.allSatisfy { $0.x >= 4 && $0.x <= size.width - 2 && $0.y >= 0 && $0.y + Strasse.depth <= size.height }
    }

    /// Offen trägt ein Fragezeichen, eingetragen einen Haken, sobald beides nebeneinander liegt: Farbe allein erklärt sich nicht.
    func testOpenAndBookedAreMarkedNotOnlyColoured() {
        XCTAssertEqual(StrassenBild.label("24 km", isOpen: true, isMixed: true), "24 km ?")
        XCTAssertEqual(StrassenBild.label("13 km", isOpen: false, isMixed: true), "✓ 13 km")
        XCTAssertEqual(StrassenBild.label("13 km", isOpen: false, isMixed: false), "13 km", "fertiger Monat: nichts zu unterscheiden")
    }

    /// Das Ende der letzten Fahrt liegt nicht unter dem Auto.
    func testCarParksOnTheFreeRoad() {
        for size in sizes {
            let made = plan(openRoad(), size)
            let car: CGRect = made.carAt.map { made.road.carBody(at: $0) } ?? .null
            XCTAssertFalse(car.contains(made.road.point(made.ranges[5].upperBound)), "\(size)")
        }
    }

    func testRoadIsNeverCutOffAtTheBottom() {
        for size in sizes + [CGSize(width: 420, height: 302), CGSize(width: 375, height: 196), CGSize(width: 402, height: 270)] {
            XCTAssertTrue(endsInside(plan(openRoad(), size), size), "\(size)")
        }
    }

    /// Offene Fahrten im Eingang: Kilometer auf jedem Abschnitt, nur an der gefragten stehen Start und Ziel, alles ganz im Bild.
    func testInboxRoadNamesEveryTripAndThePlacesInQuestion() {
        let stands: [Int: (StrassenOrt, StrassenOrt)] = [
            1: (start, end), 2: (end, StrassenOrt(name: "Büro")),
            4: (StrassenOrt(name: "Büro"), StrassenOrt(name: "Zuhause")),
        ]
        for size in [CGSize(width: 440, height: 302), CGSize(width: 420, height: 302), CGSize(width: 402, height: 302), CGSize(width: 375, height: 214)] {
            for (selected, places) in stands {
                var parts: [StrassenTeil] = [part(.hole, 13, "13 km fehlen ›"), part(.open, 24, "24 km ?", anchor: true), part(.open, 24, "24 km ?"),
                                             part(.booked(.commute), 13, "✓ 13 km"), part(.open, 13, "13 km ?"), part(.ahead)]
                parts[0].least = 24
                parts[1].least = 30
                parts[selected].isSelected = true
                let made = StrassenPlan(parts, from: places.0, to: places.1, size: size, hasCar: true, measure: StrassenBild.width)
                check(made, size, "Eingang \(size), \(selected)")
                XCTAssertTrue(showsWholeCar(made, size), "\(size), \(selected)")
                XCTAssertEqual(Set(made.texts.keys), [0, 1, 2, 3, 4], "\(size), \(selected)")
                XCTAssertGreaterThanOrEqual(made.texts[selected]?.size ?? 0, size.width > 375 ? 19 : 17, "gewählte Fahrt gut lesbar, \(size), \(selected)")
                XCTAssertGreaterThan(made.texts[selected]?.size ?? 0, otherSize(made, selected), "gewählte Fahrt größer als jede andere, \(size), \(selected)")
                XCTAssertEqual(made.signs.map(\.place), [places.0, places.1], "\(size), \(selected)")
                XCTAssertTrue(staysInside(made, size), "\(size), \(selected)")
                for (index, text) in made.texts where index != selected {
                    XCTAssertLessThan(text.size, made.texts[selected]?.size ?? 0, "nur die gewählte ist groß \(size), \(selected)")
                }
            }
        }
        XCTAssertEqual(Strasse.openHeight(screen: 667), 214)
        XCTAssertEqual(Strasse.openHeight(screen: 912), 302)
        for count in 1...40 {
            for anchor in 0..<count {
                let window = Rules.roadWindow(count: count, anchor: anchor, before: 1, sections: 6)
                XCTAssertTrue(window.contains(anchor), "\(count), \(anchor)")
                XCTAssertLessThanOrEqual(window.count + (window.upperBound == count ? 1 : 0), 6, "\(count), \(anchor)")
            }
        }
    }

    /// Fehlende Angabe: „7 km ?“ steht im gelben Stück, daneben die Orte; das Auto ist ganz zu sehen.
    func testIncompleteTripOnTheRoad() {
        let parts: [StrassenTeil] = [part(.booked(.commute), 13, "13 km"), part(.booked(.commute), 13, "13 km"),
                                     part(.open, 7, "7 km ?", anchor: true, selected: true), part(.ahead)]
        for size in sizes {
            let made = plan(parts, size, start: StrassenOrt(name: "Büro"), end: StrassenOrt(name: "Stadtwerke"))
            check(made, size, "fehlt \(size)")
            XCTAssertNotNil(made.texts[2], "\(size)")
            XCTAssertTrue(showsWholeCar(made, size), "\(size)")
            XCTAssertEqual(made.signs.map(\.place.name), ["Büro", "Stadtwerke"], "\(size)")
        }
    }

    /// Was unter „fehlt“ steht, ist wirklich eingetragen, und nichts steht in beiden Listen.
    func testPresentAndMissingDetailsNeverOverlap() {
        var trip = Trip(vehicleID: "a", startTime: 1_797_000_000, endTime: 1_797_001_800, from: "Büro", to: "Stadtwerke", odoStart: 84_333,
                        odoEnd: 84_340, purpose: .business, partner: "Stadtwerke")
        XCTAssertEqual(Rules.missing(trip), [.reason])
        XCTAssertEqual(Rules.present(trip), [.partner, .odoStart, .odoEnd])
        trip.odoEnd = nil
        XCTAssertEqual(Rules.missing(trip), [.odoEnd, .reason])
        XCTAssertEqual(Rules.present(trip), [.partner, .odoStart])
        trip.purpose = .commute
        XCTAssertEqual(Rules.missing(trip), [.odoEnd])
        XCTAssertEqual(Rules.present(trip), [.odoStart], "Reisezweck und Partner fragt nur die geschäftliche Fahrt")
    }

    func testGapAndFinishedMonth() {
        for size in sizes {
            let gap: [StrassenTeil] = [part(.booked(.privat), 6, "6 km"), part(.hole, 13, "13 km fehlen", anchor: true, selected: true),
                                       part(.booked(.business), 24, "24 km"), part(.booked(.business), 24, "24 km"),
                                       part(.booked(.commute), 13, "13 km"), part(.booked(.commute), 13, "13 km"), part(.ahead)]
            let open = plan(gap, size, start: StrassenOrt(name: "Zuhause"), end: start)
            check(open, size, "Lücke \(size)")
            XCTAssertNotNil(open.texts[1])
            XCTAssertEqual(open.signs.map(\.place.name), ["Zuhause", "Büro"])
            XCTAssertTrue(showsWholeCar(open, size), "Lücke \(size)")
            let done: [StrassenTeil] = gap.map { part($0.kind == .hole ? .booked(.commute) : $0.kind, $0.km, $0.label, anchor: $0.isAnchor) }
            let month = plan(done, size)
            check(month, size, "Monat \(size)")
            XCTAssertTrue(showsWholeCar(month, size), "Monat \(size)")
            XCTAssertTrue(month.signs.isEmpty)
            for index in 1...5 { XCTAssertNotNil(month.texts[index], "\(size): Zahl \(index) fehlt") }
        }
    }

    /// Die Kilometer je Fahrtart ergeben genau die Summe darüber, auch wenn gerundet wird.
    func testPurposeKmAddUpToTheMonth() {
        let parts: [RoadPart] = [RoadPart(kind: .booked(.business), km: 100.04), RoadPart(kind: .booked(.business), km: 63.0),
                                 RoadPart(kind: .booked(.commute), km: 26.04), RoadPart(kind: .booked(.privat), km: 26.04)]
        let km = Rules.purposeKm(parts, total: 215.12)
        XCTAssertEqual(km[.commute], 26)
        XCTAssertEqual(km[.privat], 26)
        XCTAssertEqual(km.values.reduce(0, +), 215.1, accuracy: 0.001)
        let single = Rules.purposeKm([RoadPart(kind: .booked(.privat), km: 6)], total: 6)
        XCTAssertEqual(single, [.privat: 6])
        XCTAssertTrue(Rules.purposeKm([], total: 0).isEmpty)
    }

    func testLastTripsAreNamedWhenTheyAreNotTheWholeMonth() {
        let trip = Trip(vehicleID: "a", startTime: 1_797_000_000, endTime: 1_797_001_800, odoStart: 84_259, odoEnd: 84_283)
        XCTAssertEqual(Rules.lastTrips([.trip(trip), .trip(trip)], monthKm: 215), 2)
        XCTAssertNil(Rules.lastTrips([.trip(trip), .trip(trip)], monthKm: 48), "alles zu sehen")
        XCTAssertNil(Rules.lastTrips([], monthKm: 215))
    }

    /// Lange Namen, lange Strecken und ein Buch mit nur einer Fahrt.
    func testLongAndShortBooks() {
        let long = StrassenOrt(place: "Hauptniederlassung Bielefeld-Sennestadt", stand: 1_234_567)
        XCTAssertLessThanOrEqual(long.name.count, 13)
        XCTAssertEqual(StrassenOrt(place: " ", stand: nil).name, "")
        XCTAssertEqual(StrassenOrt(place: "", stand: 84_259).name, 84_259.0.odo, "ohne Ort steht der Stand da")
        for size in sizes {
            let far: [StrassenTeil] = openRoad().map { part($0.kind, $0.km * 50, $0.label.isEmpty ? "" : "1.234,5 km ?", anchor: $0.isAnchor, selected: $0.isSelected) }
            check(plan(far, size, start: long, end: long), size, "lang \(size)")
            let single: [StrassenTeil] = [part(nil), part(.open, 3, "3 km ?", anchor: true, selected: true), part(.ahead)]
            let first = plan(single, size, start: start, end: end)
            check(first, size, "eine Fahrt \(size)")
            XCTAssertNotNil(first.texts[1])
            XCTAssertNil(first.texts[0])
        }
    }

    func testRangesFillTheRoadWithoutGaps() {
        let ranges = StrassenPlan.ranges(openRoad(), length: 1_000)
        XCTAssertEqual(ranges.count, 7)
        XCTAssertEqual(ranges.first?.lowerBound, 0)
        XCTAssertEqual(ranges.last?.upperBound ?? 0, 1_000, accuracy: 0.5)
        for (a, b) in zip(ranges, ranges.dropFirst()) { XCTAssertEqual(a.upperBound, b.lowerBound) }
        XCTAssertEqual(StrassenPlan.ranges([], length: 1_000).count, 0)
    }

    func testHeightFitsSmallAndLargePhones() {
        XCTAssertEqual(Strasse.height(screen: 667), 214)
        XCTAssertEqual(Strasse.height(screen: 568), 214)
        XCTAssertEqual(Strasse.height(screen: 956), 320)
    }

    // MARK: Die offene Fahrt als Frage

    /// iPhone SE: Was nicht mehr ganz zu sehen wäre, beginnt erst unter dem ersten Blick; Frage, Straße und Knöpfe bleiben, wo sie sind.
    func testFirstViewEndsWithAWholeRow() {
        XCTAssertEqual(FrageMass.spaces([75, 274, 174, 46, 57], movable: 3, viewport: 591), [0, 0, 0, 0, 22], "weitere Fahrten halb: darunter")
        XCTAssertEqual(FrageMass.spaces([75, 274, 174, 46, 57], movable: 3, viewport: 650), [0, 0, 0, 0, 0], "alles passt")
        XCTAssertEqual(FrageMass.spaces([75, 300, 200, 46, 57], movable: 3, viewport: 591), [0, 0, 0, 16, 0], "Frist halb: darunter")
        XCTAssertEqual(FrageMass.spaces([75, 400, 200, 46], movable: 3, viewport: 591), [0, 0, 0, 0], "die Knöpfe rücken nie weg")
        XCTAssertEqual(FrageMass.spaces([75, 274, 174, 46], movable: 3, viewport: 0), [0, 0, 0, 0], "noch nicht gemessen")
        XCTAssertTrue(FrageMass.spaces([], movable: 3, viewport: 591).isEmpty)
        XCTAssertEqual(FrageMass.roadHeight(screen: 667, hasHead: false), 214)
        XCTAssertEqual(FrageMass.roadHeight(screen: 667, hasHead: true), 190)
        XCTAssertEqual(FrageMass.roadHeight(screen: 912, hasHead: true), 302)
    }

    /// Auf 375 Punkten steht jede Frage in jeder Sprache in einer Zeile (kleinste Stufe 26), und die Zahl ist darin.
    func testQuestionFitsOneLineInEveryLanguage() throws {
        for code in WegLanguage.codes where !code.isEmpty {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path), code)
            for purpose in Purpose.allCases {
                let key: String = "inbox.ask.\(purpose.rawValue)"
                let text: String = bundle.localizedString(forKey: key, value: "", table: nil)
                XCTAssertTrue(text.contains("%@"), "\(code) \(key)")
                let shown: String = text.replacingOccurrences(of: "%@", with: "124")
                XCTAssertLessThanOrEqual(StrassenBild.width(shown, 26, true), 335, "\(code): \(shown)")
            }
        }
    }

    func testQuestionNamesTripAndPurpose() {
        var trip = Trip(vehicleID: "a", startTime: 1_797_000_000, endTime: 1_797_001_800, from: "Zuhause", to: "Büro", odoStart: 84_320, odoEnd: 84_333)
        XCTAssertEqual(FrageText.ask(trip, purpose: .commute), T("inbox.ask.commute", "13"))
        XCTAssertEqual(FrageText.ask(trip, purpose: nil), T("classify.ask"), "ohne Vorschlag wird keine Fahrtart behauptet")
        XCTAssertEqual(FrageText.which(trip, number: 1, of: 1), TripText.when(trip), "nur eine: keine Nummer")
        let listed: String = FrageText.which(trip, number: 2, of: 3)
        XCTAssertTrue(listed.contains("2") && listed.contains("3"))
        XCTAssertTrue(listed.contains(trip.localEnd.timeShort))
        trip.odoStart = nil
        trip.odoEnd = nil
        XCTAssertEqual(FrageText.ask(trip, purpose: .privat), T("inbox.ask", T("purpose.privat")), "ohne Kilometer")
    }
}
