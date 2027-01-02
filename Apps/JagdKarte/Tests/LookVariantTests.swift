import XCTest
import PhotoCore
@testable import JagdKarte

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Lage der Geländestücke auf der Bezahlseite.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Wipe.settingKeys.contains(LookVariant.storageKey))
    }

    /// Bei jeder Stufe der Bezahlseite ist das Gelände ganz zu sehen und nie unter dem Schließen-Knopf.
    func testLandStaysOnScreenAndClearOfClose() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            for height in [150, 180, 206, 246, 310, 340] as [CGFloat] {
                let size = CGSize(width: width, height: height), land = BoldTerrain.land
                let low = BoldTerrain.place(CGPoint(x: land.minX, y: land.minY), in: size)
                let high = BoldTerrain.place(CGPoint(x: land.maxX, y: land.maxY), in: size)
                XCTAssertGreaterThanOrEqual(low.x, -0.01, "\(width) x \(height)")
                XCTAssertLessThanOrEqual(high.x, width + 0.01, "\(width) x \(height)")
                XCTAssertGreaterThanOrEqual(low.y, -0.01, "\(width) x \(height)")
                XCTAssertLessThanOrEqual(high.y, height + 0.01, "\(width) x \(height)")
                XCTAssertTrue(low.y >= 43.9 || high.x <= width - 71.9, "Schließen-Knopf, \(width) x \(height)")
            }
        }
    }

    /// Das Gelände hat links und rechts gleich viel Rand, der Schatten endet im Bild.
    func testShadowEndsInsideTheScreen() {
        for width in [320, 375, 393, 420, 440] as [CGFloat] {
            let size = CGSize(width: width, height: 310)
            XCTAssertGreaterThanOrEqual(BoldTerrain.place(CGPoint(x: 13, y: 500), in: size).x, -0.01, "\(width)")
            XCTAssertGreaterThanOrEqual(BoldTerrain.place(CGPoint(x: BoldTerrain.land.minX, y: 500), in: size).x, 23.9, "\(width)")
            XCTAssertLessThanOrEqual(BoldTerrain.place(CGPoint(x: BoldTerrain.land.maxX, y: 300), in: size).x, width - 23.9, "\(width)")
        }
        XCTAssertGreaterThan(BoldTerrain.above, 68, "höchste Statusleiste")
    }

    /// „2 Sitze passen“ heißt: zwei Kanzeln stehen da. Eine ist schon im Bild.
    func testAsManySeatsAsTheTextSays() {
        for count in 1...6 { XCTAssertEqual(1 + BoldTerrain.extras(count, isOther: false).count, count) }
        for count in 1...2 { XCTAssertEqual(1 + BoldTerrain.extras(count, isOther: true).count, count) }
        XCTAssertTrue(BoldTerrain.extras(0, isOther: false).isEmpty)
        XCTAssertEqual(BoldTerrain.extras(40, isOther: false).count, 5)
        XCTAssertFalse(BoldTerrain.extras(40, isOther: false).contains(BoldTerrain.feet.count - 1), "gehört zum zweiten Revier")
        XCTAssertEqual(BoldTerrain.seats(isDark: false).count, BoldTerrain.feet.count)
        XCTAssertEqual(BoldTerrain.seats(isDark: true).count, BoldTerrain.feet.count)
    }

    /// Der Name steht immer am Seitenrand, im Bild, links vom Schließen-Knopf und nie auf der Kanzel.
    func testNameStandsBesideTheLand() {
        for width in [375, 393, 440] as [CGFloat] {
            for height in [150, 180, 206, 246, 310, 340] as [CGFloat] {
                let size = CGSize(width: width, height: height)
                let roof = BoldTerrain.place(BoldTerrain.roof, in: size)
                for wind in WindDir.allCases {
                    let label = BoldTerrain.ownLabel(in: size, wind: wind, length: 300, lines: 3, line: 21)
                    XCTAssertEqual(label.frame.minX, 20)
                    XCTAssertGreaterThanOrEqual(label.frame.minY, -0.01)
                    XCTAssertLessThanOrEqual(label.frame.maxX, width - 72)
                    XCTAssertTrue(label.frame.maxY <= roof.y || label.frame.maxX < roof.x, "\(width) x \(height), \(wind)")
                }
            }
        }
    }

    /// „Erlengrund“ und „2 Sitze passen“ berühren keines der Geländestücke.
    func testOtherNameKeepsClearOfTheLand() {
        for (width, height) in [(CGFloat(393), CGFloat(310)), (420, 310), (440, 310)] {
            let size = CGSize(width: width, height: height)
            let name = BoldTerrain.place(BoldTerrain.corner, in: size), land = BoldTerrain.place(BoldTerrain.besideCorner, in: size)
            XCTAssertGreaterThanOrEqual(name.x - land.x, 10, "\(width)")
            XCTAssertGreaterThanOrEqual(name.y - land.y, 10, "\(width)")
        }
    }

    /// „Erinnerung auf Wunsch“ und der Preis stehen auseinander, wenn der Platz reicht, und nie enger als das Mindestmaß.
    func testTrialLabelsKeepTheirDistance() {
        XCTAssertEqual(TrialLabels.gap([84, 135, 46], in: 353), 20, accuracy: 0.01)
        XCTAssertEqual(TrialLabels.gap([84, 165, 60], in: 335), 13, accuracy: 0.01)
        XCTAssertEqual(TrialLabels.gap([84, 200, 60], in: 335), TrialLabels.least, accuracy: 0.01)
    }

    /// Die Fahne beginnt am Sitz und zieht dorthin, wohin der Wind den Geruch trägt.
    func testStreakFollowsTheWind() {
        let east = BoldTerrain.streak(side: 0, phase: 0, bearing: 90), south = BoldTerrain.streak(side: 0, phase: 0, bearing: 180)
        XCTAssertEqual(east.first?.x ?? 1, 0, accuracy: 0.001)
        XCTAssertEqual(east.last?.x ?? 0, 1, accuracy: 0.05)
        XCTAssertGreaterThan(south.last?.y ?? 0, 0.5)
    }

    // MARK: Sitzmodell auf „Ich“

    /// Die App rechnet mit derselben Kamera wie das gerenderte Bild: Punkte aus dem Bildprogramm.
    func testSeatModelMatchesThePicture() {
        let known: [(Double, CGPoint)] = [(0, CGPoint(x: 210, y: 127.5)), (90, CGPoint(x: 293.5, y: 184.6)), (225, CGPoint(x: 147.5, y: 230.5))]
        for (bearing, point) in known {
            let own = SeatModel.ground(bearing, 5)
            XCTAssertEqual(own.x, point.x, accuracy: 0.2, "\(bearing)")
            XCTAssertEqual(own.y, point.y, accuracy: 0.2, "\(bearing)")
        }
        XCTAssertNotNil(SeatModel.image(isDark: false))
        XCTAssertNotNil(SeatModel.image(isDark: true))
        XCTAssertNotNil(SeatModel.seat(isDark: false))
        XCTAssertNotNil(SeatModel.seat(isDark: true))
    }

    /// „W 2 Tage“ verdeckt in keiner Richtung den Bogen, bleibt im Bild und berührt keine andere Zahl, auch auf dem kleinen iPhone.
    func testDaysNeverCoverTheRing() {
        for size in [CGSize(width: 70, height: 26), CGSize(width: 84, height: 27), CGSize(width: 96, height: 28)] {
            var boxes: [CGRect] = []
            for wind in WindDir.allCases {
                let middle = SeatModel.badge(wind, size: size)
                let box = CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height)
                XCTAssertFalse(SeatModel.edge.contains { box.contains($0) }, "\(wind) \(size)")
                XCTAssertGreaterThanOrEqual(box.minX, SeatModel.sides.lowerBound - 0.01, "\(wind)")
                XCTAssertLessThanOrEqual(box.maxX, SeatModel.sides.upperBound + 0.01, "\(wind)")
                XCTAssertGreaterThan(box.minY, SeatModel.land.minY, "\(wind)")
                XCTAssertLessThan(box.maxY, SeatModel.land.maxY, "\(wind)")
                for other in boxes { XCTAssertFalse(other.intersects(box), "\(wind) \(size)") }
                boxes.append(box)
            }
        }
    }

    /// Alle acht Himmelsrichtungen stehen getrennt voneinander, außerhalb des Kranzes und in der richtigen Lage.
    func testAllEightDirectionsAreReadable() {
        let spots = WindDir.allCases.map { SeatModel.letter($0) }
        for (index, spot) in spots.enumerated() {
            for other in spots.dropFirst(index + 1) { XCTAssertGreaterThan(hypot(spot.x - other.x, spot.y - other.y), 34) }
        }
        XCTAssertLessThan(SeatModel.letter(.n).y, SeatModel.letter(.s).y)
        XCTAssertLessThan(SeatModel.letter(.w).x, SeatModel.letter(.e).x)
    }

    /// Der Wind aus Westen kommt von links und weht zum Sitz.
    func testWindFlowsToTheSeat() {
        let seat = SeatModel.project(0, 0), west = SeatModel.stream(270, side: 0)
        XCTAssertLessThan(west.last?.x ?? 999, west.first?.x ?? 0)
        XCTAssertLessThan(west.first?.x ?? 999, seat.x)
        let arrow = SeatModel.arrow(270)
        XCTAssertGreaterThan(arrow[1].x, arrow[0].x, "Die Spitze zeigt zum Sitz")
    }

    /// Der Sitz steht mit in der Überschrift; ohne jeden Erfolg nur sein Name.
    func testHeadingNamesTheSeat() {
        let west = [WindWin(wind: .w, days: 2), WindWin(wind: .s, days: 1)]
        let text = SeatWins.heading("Eichenkanzel", west, hasAny: true)
        XCTAssertTrue(text.hasPrefix("Eichenkanzel"))
        XCTAssertTrue(text.hasSuffix(SeatWins.sentence(west)))
        XCTAssertEqual(SeatWins.heading("Eichenkanzel", [], hasAny: false), "Eichenkanzel")
        XCTAssertEqual(SeatModelView.days(1), T("me.wins.day.one"))
        XCTAssertEqual(SeatModelView.days(2), T("me.wins.day.other", 2))
    }

    // MARK: Karte: Frage nach dem Wind, Sitz am nächsten dran

    /// Der Ring steht zwischen Kopf und Blatt ganz im Bild, jedes Feld ist breit genug für den Daumen, und das Revier liegt innen.
    func testWindRingFitsBetweenHeadAndSheet() throws {
        for (screen, top, bottom) in [(CGSize(width: 375, height: 667), 78, 266), (CGSize(width: 420, height: 912), 118, 316)] as [(CGSize, CGFloat, CGFloat)] {
            let ask = WindAskLayout(screen: screen, top: top, bottom: bottom)
            XCTAssertGreaterThanOrEqual(ask.center.y - ask.outer, top)
            XCTAssertLessThanOrEqual(ask.center.y + ask.outer, screen.height - bottom - CreditRoom.least + 0.01, "Apples Angaben bleiben frei")
            XCTAssertGreaterThan(ask.outer, WindAskLayout.smallest)
            XCTAssertLessThan(ask.outer, screen.width / 2)
            XCTAssertGreaterThanOrEqual(ask.outer - ask.inner, 44)
            let region = try XCTUnwrap(ask.region(around: DemoData.boundary))
            let perPoint = region.span.latitudeDelta / Double(ask.free.height)
            let narrow = cos(region.center.latitude * .pi / 180)
            // Die Kartenmitte ist die Mitte der freien Fläche, der Ring steht etwas darüber.
            let middle = region.center.latitude + perPoint * Double(top + ask.free.height / 2 - ask.center.y)
            for c in DemoData.boundary {
                let far = hypot(c.lat - middle, (c.lon - region.center.longitude) * narrow) / perPoint
                XCTAssertLessThan(far, Double(ask.inner))
            }
        }
        XCTAssertNil(WindAskLayout(screen: CGSize(width: 375, height: 667), top: 78, bottom: 266).region(around: []))
    }

    /// Wo der Ring keinen Platz hat, fragt das Blatt mit einem Knopf.
    func testRingOnlyWithRoom() {
        let small = CGSize(width: 375, height: 667), tall = CGSize(width: 393, height: 852)
        XCTAssertTrue(WindAskLayout.hasRoom(screen: small, typeSize: .large))
        XCTAssertFalse(WindAskLayout.hasRoom(screen: small, typeSize: .xxxLarge))
        XCTAssertTrue(WindAskLayout.hasRoom(screen: tall, typeSize: .xxxLarge))
        XCTAssertFalse(WindAskLayout.hasRoom(screen: tall, typeSize: .accessibility5))
        XCTAssertFalse(WindAskLayout.hasRoom(screen: .zero, typeSize: .large), "noch nicht gemessen")
    }

    private func only(_ wind: WindDir) -> WindTimeline {
        WindTimeline(slots: [WindSlot(date: Date(timeIntervalSince1970: 0), isNow: true, direction: wind, strength: 3)])
    }

    /// Am nächsten dran: die wenigsten Richtungen bis zu einem guten Wind, dann der nähere Sitz, dann der Name.
    func testNearestSeat() {
        let here = Coord(lat: 50, lon: 9), there = Coord(lat: 50.01, lon: 9)
        let west = Facility(name: "A West", kind: .highSeat, at: here, goodWinds: [.w])
        let north = Facility(name: "Z Nord", kind: .highSeat, at: there, goodWinds: [.n, .ne])
        let south = Facility(name: "B Süd", kind: .highSeat, at: here, goodWinds: [.se])
        let open = Facility(name: "Offen", kind: .highSeat, at: here)
        XCTAssertEqual(SeatRanking.nearest([west, north, open], timeline: only(.e))?.name, "Z Nord")
        XCTAssertEqual(SeatRanking.nearest([north, south], timeline: only(.e))?.name, "B Süd", "gleich weit: nach Name")
        XCTAssertEqual(SeatRanking.nearest([north, south], timeline: only(.e), near: there)?.name, "Z Nord", "gleich weit: der nähere")
        XCTAssertNil(SeatRanking.nearest([west, north], timeline: only(.w)), "einer passt")
        XCTAssertNil(SeatRanking.nearest([open], timeline: only(.e)), "ohne gute Winde kein Urteil")
        XCTAssertNil(SeatRanking.nearest([west], timeline: WindTimeline()), "kein Wind bekannt")
    }

    /// Bringt der Tag noch einen passenden Wind, ist der Sitz dran, der als Erster passt, auch wenn jetzt ein anderer knapp ist.
    func testNearestSeatUsesTheForecast() {
        let start = Date(timeIntervalSince1970: 0), later = start.addingTimeInterval(3600)
        let slots = [WindSlot(date: start, isNow: true, direction: .e, strength: 3), WindSlot(date: later, isNow: false, direction: .w, strength: 3)]
        let day = WindTimeline(slots: slots, lightEnd: later.addingTimeInterval(1800))
        let west = Facility(name: "West", kind: .highSeat, at: Coord(lat: 50, lon: 9), goodWinds: [.w])
        let north = Facility(name: "Nord", kind: .highSeat, at: Coord(lat: 50, lon: 9), goodWinds: [.ne])
        XCTAssertEqual(SeatRanking.nearest([north, west], timeline: day)?.name, "West")
        let words = SeatText.nearest(day.outlook(good: [.w]), good: [.w])
        XCTAssertEqual(words.verdict, SeatText.capital(T("fit.bad")) + ".")
        XCTAssertEqual(words.note, T("seat.fitsFrom", SeatText.hour(later)))
        XCTAssertEqual(SeatText.nearest(only(.e).outlook(good: [.n, .ne]), good: [.n, .ne]).note, T("seat.goodWith", andList([WindDir.n.title, WindDir.ne.title])))
    }

    // MARK: Karte mit bekanntem Wind

    /// „passt bis …“ nur mit Vorhersage; sonst sagt die Überschrift nur, was der Wind von jetzt hergibt.
    @MainActor
    func testHeadlineOnlyPromisesWhatTheForecastKnows() {
        let start = Date(timeIntervalSince1970: 0), later = start.addingTimeInterval(3600), dusk = later.addingTimeInterval(1800)
        var now = WindSlot(date: start, isNow: true, direction: .sw, strength: 3)
        let next = WindSlot(date: later, isNow: false, direction: .w, strength: 4)
        let day = WindTimeline(slots: [now, next], lightEnd: dusk)
        XCTAssertEqual(MapHeadline.words(day.outlook(good: [.sw, .w]), slot: now), T("fit.goodUntil", dusk.clock))
        XCTAssertEqual(MapHeadline.words(day.outlook(good: [.sw]), slot: now), T("fit.goodUntil", SeatText.hour(later)))
        let picked = day.starting(at: later)
        XCTAssertEqual(MapHeadline.words(picked.outlook(good: [.w]), slot: picked.now), SeatText.hour(later) + ", " + T("fit.goodUntil", dusk.clock))
        let byHand = WindTimeline(slots: [now])
        XCTAssertEqual(MapHeadline.words(byHand.outlook(good: [.sw]), slot: now), T("fit.windNow"))
        now.old = start
        XCTAssertEqual(MapHeadline.words(byHand.outlook(good: [.sw]), slot: now), SeatText.atPresent(.good, slot: now), "ein älterer Wind heißt nie jetzt")
    }

    /// Zwischen Reviergrenze und Blatt bleiben die Quellen frei, auch auf dem kleinen iPhone und mit zwei Zeilen.
    func testRoomForTheSources() {
        for map in [150, 229, 300, 430] as [CGFloat] {
            for credit in [0, 14, 38] as [CGFloat] {
                let room = CreditRoom.height(credit: credit)
                let below = CreditRoom.below(map: map, room: room, above: 0.025, least: 0.145)
                XCTAssertGreaterThanOrEqual(room, 34)
                let free = Double(map) * below / (1.025 + below)
                if map >= 3 * room { XCTAssertGreaterThanOrEqual(free, Double(room) - 0.01, "\(map) \(credit)") }
                XCTAssertGreaterThanOrEqual(below, 0.145)
            }
        }
        XCTAssertEqual(CreditRoom.height(credit: 14, isSmall: true), CreditRoom.small)
        XCTAssertEqual(CreditRoom.height(credit: 38, isSmall: true), 51, "zwei Zeilen")
        XCTAssertEqual(CreditRoom.below(map: 0, room: 34, above: 0.025, least: 0.145), 0.145, "noch nicht gemessen")
    }

    /// Auch über dem Revier bleibt Luft zum Titel, und unten stimmt der Platz trotzdem.
    func testRoomBelowTheHeadline() {
        for map in [150, 239, 430] as [CGFloat] {
            let room = CreditRoom.height(credit: 14)
            let above = MapField.above(map: map, room: room, least: 0.025)
            let below = CreditRoom.below(map: map, room: room, above: above, least: 0.0)
            let whole: Double = 1 + above + below
            XCTAssertGreaterThanOrEqual(above, 0.025)
            guard map >= 3 * room + MapField.topRoom else { continue }
            XCTAssertEqual(Double(map) * above / whole, Double(MapField.topRoom), accuracy: 0.01)
            XCTAssertEqual(Double(map) * below / whole, Double(room), accuracy: 0.01)
        }
        XCTAssertEqual(MapField.above(map: 0, room: 34, least: 0.025), 0.025, "noch nicht gemessen")
        let slim = MapField.above(map: 270, room: 34, least: 0.025, top: MapField.smallTopRoom)
        XCTAssertLessThan(slim, MapField.above(map: 270, room: 34, least: 0.025), "kleines iPhone: mehr Höhe für das Revier")
    }

    /// Für die Zeile mit den Zeichen rückt das Revier nur, es wird nie kleiner, und unten bleiben die Quellen frei.
    @MainActor func testRoomForTheSigns() {
        for map in [150, 229, 270, 300] as [CGFloat] {
            for credit in [14, 38] as [CGFloat] {
                let room: CGFloat = CreditRoom.height(credit: credit, isSmall: true)
                let above: Double = MapField.above(map: map, room: room, least: 0.025, top: MapField.smallTopRoom)
                let below: Double = CreditRoom.below(map: map, room: room, above: above, least: 0.145)
                let raise: Double = MapField.raise(map: map, room: room, above: above, below: below)
                let tall: Double = Double(map) / (1 + above + below)
                XCTAssertGreaterThanOrEqual(raise, 0)
                XCTAssertLessThanOrEqual(raise * tall, 6.01)
                if raise > 0 { XCTAssertGreaterThanOrEqual((below - raise) * tall, Double(room) - 0.01, "\(map) \(credit)") }
            }
        }
        XCTAssertEqual(MapField.raise(map: 0, room: 29, above: 0.025, below: 0.145), 0, "noch nicht gemessen")
        // Großes iPhone: Die Zeile passt in die Luft, die über dem Revier ohnehin frei ist.
        XCTAssertLessThanOrEqual(MapSigns.height(isSmall: false), 14 + MapField.topRoom - 8)
    }

    /// Die Zeile steht in jeder Sprache ganz da, auch auf 320 Punkten.
    @MainActor func testSignsFitOnOneLine() throws {
        let font = UIFont.systemFont(ofSize: MapSigns.size(isSmall: true))
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path: String = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle: Bundle = try XCTUnwrap(Bundle(path: path))
            var width: CGFloat = 2 * MapSigns.gap
            for key in ["fit.good", "fit.borderline", "fit.bad"] {
                let word: String = bundle.localizedString(forKey: key, value: "FEHLT", table: nil)
                XCTAssertNotEqual(word, "FEHLT", language)
                width += MapSigns.size(isSmall: true) + MapSigns.inner + (word as NSString).size(withAttributes: [.font: font]).width
            }
            XCTAssertLessThanOrEqual(width, 280, language)
        }
        for fit in MapSigns.fits { XCTAssertNotNil(fit.symbol) }
    }

    /// Rechnet die Karte um die Ränder versetzt, wandert das Feld für die Namen mit.
    func testFieldFollowsTheMapOffset() {
        let size = CGSize(width: 375, height: 667)
        let none = MapField.shift(middle: CGPoint(x: 187.5, y: 275.5), size: size, top: 156, bottom: 272)
        XCTAssertEqual(none, .zero)
        XCTAssertEqual(MapField.shift(middle: nil, size: size, top: 156, bottom: 272), .zero)
        let moved = MapField.shift(middle: CGPoint(x: 171.5, y: 119.5), size: size, top: 156, bottom: 272)
        XCTAssertEqual(moved, CGVector(dx: -16, dy: -156))
        let plain = MapField.open(size: size, top: 162, bottom: 300)
        XCTAssertEqual(plain, CGRect(x: 8, y: 162, width: 359, height: 205))
        XCTAssertEqual(MapField.open(size: size, top: 162, bottom: 300, shift: moved), plain.offsetBy(dx: -16, dy: -156))
    }

    /// Die Beispielszene mit zwölf Sitzen, in Punkten wie auf dem Foto. Reihenfolge wie in der App: empfohlen, passend, knapp, unpassend (`radius` 7:
    /// kleines Kreuz im Kreis ohne Fahne, Name klein und nur bei freiem Platz).
    @MainActor
    private struct NameScene {
        var items: [NameLayout.Item] = []
        var short: [UUID: CGSize] = [:]
        var border: [CGPoint] = []
        var plumes: [[CGPoint]] = []
        var names: [UUID: String] = [:]
        let field: CGRect

        /// `left`, `top`: Ecke des Reviers; `across`, `along`: Punkte je Grad Länge und Breite. Ohne `only` stehen viele Sitze da: nur Namen, kurze
        /// Fahnen, auf dem kleinen iPhone (`isSmall`) alles eine Stufe kleiner.
        init(field: CGRect, left: CGFloat, top: CGFloat, across: CGFloat, along: CGFloat, isSmall: Bool = false, only: Set<String>? = nil) {
            let isBare: Bool = only == nil, isTight: Bool = isBare && isSmall
            self.field = field
            let middle = DemoData.center
            func point(_ lat: Double, _ lon: Double) -> CGPoint {
                CGPoint(x: left + (CGFloat(lon) + 0.0141) * across, y: top + (0.0095 - CGFloat(lat)) * along)
            }
            border = DemoData.boundary.map { point($0.lat - middle.lat, $0.lon - middle.lon) }
            let seats: [(name: String, lat: Double, lon: Double, radius: CGFloat, size: CGSize, short: CGSize)] = [
                ("Eichenkanzel", 0.0045, -0.0060, 28, CGSize(width: 115, height: 23), CGSize(width: 97, height: 19)),
                ("Dickungsrand", -0.0055, -0.0070, 15, CGSize(width: 106, height: 36), CGSize(width: 106, height: 19)),
                ("Hochsitz 1", 0.0062, -0.0020, 15, CGSize(width: 106, height: 36), CGSize(width: 80, height: 19)),
                ("Hochsitz 3", 0.0022, 0.0010, 15, CGSize(width: 101, height: 36), CGSize(width: 81, height: 19)),
                ("Hochsitz 6", -0.0035, -0.0030, 15, CGSize(width: 106, height: 36), CGSize(width: 81, height: 19)),
                ("Bachsitz", -0.0020, 0.0040, 12, CGSize(width: 104, height: 36), CGSize(width: 59, height: 18)),
                ("Hochsitz 8", -0.0028, -0.0105, 12, CGSize(width: 104, height: 36), CGSize(width: 74, height: 18)),
                ("Hochsitz 2", 0.0018, -0.0085, 7, CGSize(width: 66, height: 16), CGSize(width: 66, height: 16)),
                ("Hochsitz 4", 0.0030, 0.0095, 7, CGSize(width: 66, height: 16), CGSize(width: 66, height: 16)),
                ("Hochsitz 5", -0.0012, 0.0105, 7, CGSize(width: 66, height: 16), CGSize(width: 66, height: 16)),
                ("Hochsitz 7", -0.0078, -0.0040, 7, CGSize(width: 66, height: 16), CGSize(width: 66, height: 16)),
                ("Wiesenleiter", 0.0060, 0.0070, 7, CGSize(width: 78, height: 16), CGSize(width: 78, height: 16))
            ]
            for seat in seats where only?.contains(seat.name) ?? true {
                let isChosen: Bool = seat.radius == 28, isFaint: Bool = seat.radius == 7, isMild: Bool = seat.radius == 12
                let radius: CGFloat = FacilityPin.radius(isSeat: true, isChosen: isChosen, isQuiet: false, hasFit: true, isTight: isTight,
                                                         isFaint: isFaint, isMild: isMild, isRaised: !isChosen && !isFaint && !isMild, large: false)
                var name: CGSize = seat.short
                if isTight, !isFaint { name.width *= isChosen ? 15.0 / 16 : 14.0 / 16 }
                let item = NameLayout.Item(id: UUID(), isSeat: true, point: point(seat.lat, seat.lon), home: point(seat.lat, seat.lon), radius: radius,
                                           size: isTight || (isBare && !isChosen) ? name : seat.size, isMinor: isFaint, isSpare: isFaint)
                items.append(item)
                short[item.id] = name
                names[item.id] = seat.name
            }
            let places: [CGPoint] = SpotLayout.nudged(items.map(\.point), radii: items.map(\.radius), fixed: 0)
            for i in items.indices { items[i].point = places[i] }
            items[0].mark = SeatPin.markBox(at: items[0].point, radius: items[0].radius - 6, markLeads: true)
            // Wind aus Südwest, Stärke 3: 450 Meter nach Nordosten.
            let far: CGFloat = 450 * along / 111_320 * CGFloat(0.5).squareRoot()
            for item in items where !item.isSpare {
                let others = items.filter { $0.id != item.id }.map { (point: $0.point, radius: $0.radius) }
                var reach = CGVector(dx: far, dy: -far)
                if item.id == items[0].id {
                    reach = PlumeRoom.leading(reach, from: item.point, start: item.radius, others: others)
                } else if isBare {
                    reach = PlumeRoom.stub(reach, start: item.radius)
                } else {
                    reach = PlumeRoom.trimmed(PlumeRoom.quiet(reach, start: item.radius), from: item.point, start: item.radius, others: others)
                }
                reach = PlumeRoom.clear(reach, from: item.point, others: others)
                plumes.append(ScentPlumeView.outline(at: item.point, reach: reach))
            }
        }

        static func air(only: Set<String>? = nil) -> NameScene {
            NameScene(field: CGRect(x: 8, y: 225, width: 404, height: 385), left: 39.3, top: 231.3, across: 12_021, along: 18_978, only: only)
        }
        static func small(only: Set<String>? = nil) -> NameScene {
            NameScene(field: CGRect(x: 8, y: 136, width: 359, height: 259), left: 64.7, top: 142, across: 8_646, along: 13_554, isSmall: true, only: only)
        }

        var spots: [UUID: NameLayout.Spot] { SeatNames.spots(items, short: short, in: field, avoiding: [border], plumes: plumes) }

        func box(_ item: NameLayout.Item, _ spot: NameLayout.Spot) -> CGRect {
            let size: CGSize = spot.isShort ? short[item.id] ?? item.size : item.size
            return CGRect(x: item.point.x + spot.offset.x - size.width / 2, y: item.point.y + spot.offset.y - size.height / 2,
                          width: size.width, height: size.height)
        }

        func list(_ spots: [UUID: NameLayout.Spot], where test: (NameLayout.Spot) -> Bool = { _ in true }) -> Set<String> {
            Set(spots.filter { test($0.value) }.compactMap { names[$0.key] })
        }
    }

    /// Abstand der Schrift vom Rand eines Zeichens. Über und unter den Buchstaben ist die Zeile leer.
    private func gap(_ box: CGRect, _ item: NameLayout.Item) -> CGFloat {
        let text = box.insetBy(dx: 0, dy: 3.5)
        let dx: CGFloat = max(text.minX - item.point.x, item.point.x - text.maxX, 0), dy: CGFloat = max(text.minY - item.point.y, item.point.y - text.maxY, 0)
        return hypot(dx, dy) - item.radius
    }

    /// Jeder Name steht direkt am eigenen Zeichen, näher als an jedem anderen, im Feld, auf keinem Zeichen oder Namen, nie auf der
    /// Grenze und nie auf einer Fahne. `loose`: sonst ohne Platz, dürfen auf eine Fahne.
    @MainActor
    private func check(_ scene: NameScene, _ spots: [UUID: NameLayout.Spot], loose: Set<String> = [], file: StaticString = #filePath, line: UInt = #line) {
        var boxes: [CGRect] = []
        for item in scene.items {
            guard let spot = spots[item.id] else { continue }
            let box = scene.box(item, spot), name: String = scene.names[item.id] ?? ""
            let own: CGFloat = gap(box, item)
            XCTAssertLessThanOrEqual(own, 4.1, name, file: file, line: line)
            XCTAssertGreaterThan(own, 0, name, file: file, line: line)
            for other in scene.items where other.id != item.id { XCTAssertGreaterThan(gap(box, other), own + (item.isMinor ? 7.9 : 2.9), name, file: file, line: line) }
            XCTAssertTrue(scene.field.insetBy(dx: -0.1, dy: -0.1).contains(box), name, file: file, line: line)
            XCTAssertFalse(boxes.contains { $0.intersects(box.insetBy(dx: -5.9, dy: -5.9)) }, name, file: file, line: line)
            let text: CGRect = box.insetBy(dx: 0, dy: 3.5)
            XCTAssertFalse(NameLayout.crosses(scene.border, text.insetBy(dx: -2, dy: -1.5)), name, file: file, line: line)
            XCTAssertTrue(NameLayout.covers(scene.border, text), "\(name) steht außerhalb des Reviers", file: file, line: line)
            if !loose.contains(name) { XCTAssertFalse(scene.plumes.contains { NameLayout.covers($0, text) }, name, file: file, line: line) }
            boxes.append(box)
        }
    }

    /// Großes iPhone, zwölf Sitze: Alle passenden und knappen tragen ihren Namen, auch Hochsitz 8 direkt an der Grenze. In der Reihenfolge der Liste
    /// ginge er leer aus; darum wird neu verteilt. Danach ist auch für die unpassenden noch Platz.
    @MainActor
    func testManySeatsOnTheLargePhone() {
        let scene = NameScene.air(), spots = scene.spots
        XCTAssertTrue(scene.list(spots).isSuperset(of: Self.named), "\(Self.named.subtracting(scene.list(spots)))")
        XCTAssertEqual(scene.list(spots), Self.named.union(Self.unfit))
        check(scene, spots, loose: ["Hochsitz 8"])
    }

    /// Keine Fahne liegt über einem fremden Zeichen, auch nicht die des empfohlenen über Hochsitz 1 gleich daneben.
    @MainActor
    func testPlumesNeverCoverAnotherSign() {
        for scene in [NameScene.air(), NameScene.small()] {
            let flying: [NameLayout.Item] = scene.items.filter { !$0.isSpare }
            XCTAssertEqual(flying.count, scene.plumes.count)
            for (item, plume) in zip(flying, scene.plumes) {
                for other in scene.items where other.id != item.id {
                    let half: CGFloat = other.radius * 0.7
                    let sign = CGRect(x: other.point.x - half, y: other.point.y - half, width: 2 * half, height: 2 * half)
                    XCTAssertFalse(NameLayout.covers(plume, sign), "\(scene.names[item.id] ?? "") auf \(scene.names[other.id] ?? "")")
                }
            }
        }
        let seat = CGPoint(x: 100, y: 100), east = CGVector(dx: 80, dy: 0)
        func length(_ x: CGFloat) -> CGFloat { PlumeRoom.clear(east, from: seat, others: [(point: CGPoint(x: x, y: 100), radius: 10)]).dx }
        XCTAssertEqual(length(150), 36, accuracy: 0.001)
        XCTAssertEqual(length(300), 80, accuracy: 0.001)
        XCTAssertEqual(length(110), 0, accuracy: 0.001, "direkt davor: keine")
    }

    /// Übersicht: Keine Fahne läuft über die Grenze oder aus dem freien Kartenfeld, in keiner Windrichtung. Die des empfohlenen Sitzes behält einen Rest.
    @MainActor
    func testPlumesStayInsideTheGround() {
        for scene in [NameScene.air(), NameScene.small()] {
            for step in 0..<8 {
                let angle: CGFloat = CGFloat(step) * .pi / 4
                let full = CGVector(dx: 130 * cos(angle), dy: 130 * sin(angle))
                for item in scene.items {
                    let reach = PlumeRoom.inside(full, from: item.point, borders: [scene.border], field: scene.field)
                    let size: CGFloat = hypot(reach.dx, reach.dy)
                    XCTAssertLessThanOrEqual(size, 130.01)
                    guard size >= ScentPlumeView.shortest else { continue }
                    XCTAssertEqual(reach.dx * full.dy, reach.dy * full.dx, accuracy: 0.5, "Richtung bleibt")
                    for spot in ScentPlume.outline {
                        let edge = CGPoint(x: item.point.x + spot.x * reach.dx - spot.y * reach.dy, y: item.point.y + spot.x * reach.dy + spot.y * reach.dx)
                        let dot = CGRect(x: edge.x - 0.5, y: edge.y - 0.5, width: 1, height: 1)
                        XCTAssertTrue(NameLayout.covers(scene.border, dot) && !NameLayout.crosses(scene.border, dot), "\(scene.names[item.id] ?? "") \(step)")
                        XCTAssertTrue(scene.field.contains(edge), "\(scene.names[item.id] ?? "") \(step)")
                    }
                }
            }
        }
        let field = CGRect(x: 0, y: 0, width: 200, height: 200), east = CGVector(dx: 100, dy: 0)
        let middle = CGPoint(x: 100, y: 100), edge = CGPoint(x: 195, y: 100)
        XCTAssertEqual(PlumeRoom.inside(east, from: middle, borders: [], field: field).dx, 92, accuracy: 0.5)
        XCTAssertEqual(PlumeRoom.inside(CGVector(dx: 40, dy: 0), from: middle, borders: [], field: field).dx, 40, accuracy: 0.001, "passt schon")
        XCTAssertEqual(PlumeRoom.inside(east, from: edge, borders: [], field: field).dx, 0, accuracy: 0.001)
        XCTAssertEqual(PlumeRoom.inside(east, from: edge, borders: [], field: field, least: 38).dx, 38, accuracy: 0.001)
        XCTAssertEqual(PlumeRoom.inside(east, from: CGPoint(x: 300, y: 100), borders: [], field: field).dx, 0, accuracy: 0.001, "außerhalb des Bildes")
    }

    /// Passt keiner, steht in Worten da, welchen Wind der Sitz braucht.
    func testNearestSeatSaysWhatItNeeds() {
        XCTAssertNil(SeatText.needsWind([]))
        XCTAssertEqual(SeatText.needsWind([.n, .ne]), T("seat.needsWind", orList([WindDir.n.title, WindDir.ne.title])))
    }

    /// Nachts in der neuen Gestaltung bleibt das Gelände zu sehen, und die Farben der Sitze lassen sich weiter zurückrechnen.
    func testDarkGroundKeepsItsRelief() {
        let bold = MapTone.look(.standard, dark: true, isBold: true)
        XCTAssertLessThan(bold.saturation, MapTone.night.saturation)
        XCTAssertGreaterThan(bold.saturation * bold.contrast, 1)
        XCTAssertEqual(bold.undone(0.045), MapTone.night.undone(0.045), accuracy: 0.0001)
        XCTAssertEqual(MapTone.look(.standard, dark: true), MapTone.night, "bisherige Gestaltung")
        XCTAssertEqual(MapTone.look(.hybrid, dark: true, isBold: true), MapTone.Look())
    }

    /// Ein paar Punkte weiter oben, unten oder zur Seite ändert daran nichts.
    @MainActor
    func testFittingSeatsKeepTheirNamesWhenTheMapMoves() {
        for dx in [-6, 0, 6] as [CGFloat] {
            for dy in [-3, 0, 5] as [CGFloat] {
                let scene = NameScene(field: CGRect(x: 8, y: 225, width: 404, height: 385), left: 39.3 + dx, top: 231.3 + dy, across: 12_021, along: 18_978)
                let missing: Set<String> = Self.named.subtracting(scene.list(scene.spots))
                XCTAssertTrue(missing.isEmpty, "\(dx) \(dy): \(missing)")
            }
        }
    }

    /// Wer zuerst kommt, nimmt dem anderen nicht den einzigen Platz; ein unpassender bekommt nur, was übrig bleibt, und verdrängt niemanden.
    func testSpareNamesNeverTakeRoom() {
        let size = CGSize(width: 60, height: 20), field = CGRect(x: 0, y: 0, width: 160, height: 50)
        func seat(_ x: CGFloat, isSpare: Bool) -> NameLayout.Item {
            NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: x, y: 25), radius: 9, size: size, isMinor: isSpare, isSpare: isSpare)
        }
        // Zwischen beiden ist genau ein Platz frei.
        let spare = seat(110, isSpare: true), good = seat(12, isSpare: false)
        XCTAssertNotNil(SeatNames.spots([spare], short: [:], in: field)[spare.id])
        XCTAssertEqual(Set(SeatNames.spots([spare, good], short: [:], in: field).keys), [good.id], "der passende geht vor, auch weiter hinten in der Liste")
    }

    private static let unfit: Set<String> = ["Hochsitz 2", "Hochsitz 4", "Hochsitz 5", "Hochsitz 7", "Wiesenleiter"]
    private static let named: Set<String> = ["Eichenkanzel", "Dickungsrand", "Hochsitz 1", "Hochsitz 3", "Hochsitz 6", "Bachsitz", "Hochsitz 8"]

    /// Kleines iPhone: alle passenden, auch direkt neben dem empfohlenen. Ein nur knapp passender am Rand (Hochsitz 8) darf fehlen, denn sein Name fände
    /// nur außerhalb der Grenze Platz und stünde dort irreführend. Für die unpassenden ist kein freier Platz, sie bleiben ohne Namen.
    @MainActor
    func testFittingSeatsAreNamedOnTheSmallPhone() {
        let scene = NameScene.small(), spots = scene.spots
        XCTAssertTrue(scene.list(spots).isSubset(of: Self.named))
        XCTAssertTrue(scene.list(spots).isSuperset(of: Self.named.subtracting(["Hochsitz 8"])), "\(Self.named.subtracting(scene.list(spots)))")
        check(scene, spots, loose: ["Hochsitz 1", "Hochsitz 8"])
    }

    /// Neben einer Empfehlung: unpassende nur als kleines Kreuz im Kreis, knappe kleiner als passende. Nah herangezoomt, geöffnet oder wenn keiner passt, nicht.
    @MainActor
    func testUnfitSeatsAreSmallCrosses() {
        func role(_ fit: WindFit, isChosen: Bool = false, isOpen: Bool = false, hasChoice: Bool = true, isBold: Bool = true, near: Bool = false) -> FacilityPin.Role {
            FacilityPin.role(fit, isChosen: isChosen, isOpen: isOpen, hasChoice: hasChoice, isBold: isBold, near: near)
        }
        XCTAssertEqual(role(.bad), FacilityPin.Role(isFaint: true))
        XCTAssertEqual(role(.good), FacilityPin.Role(isRaised: true))
        XCTAssertEqual(role(.borderline), FacilityPin.Role(isMild: true))
        XCTAssertEqual(role(.unknown), FacilityPin.Role())
        XCTAssertEqual(role(.good, isChosen: true), FacilityPin.Role())
        XCTAssertEqual(role(.bad, isOpen: true), FacilityPin.Role(), "der geöffnete behält seinen Namen")
        XCTAssertEqual(role(.bad, near: true), FacilityPin.Role(isQuiet: true))
        for fit in [WindFit.good, .borderline, .bad] { XCTAssertEqual(role(fit, hasChoice: false), FacilityPin.Role(), "passt keiner, bleiben alle gleich") }
        XCTAssertEqual(role(.bad, isBold: false), FacilityPin.Role(isQuiet: true), "bisherige Gestaltung")
        XCTAssertEqual(role(.borderline, isBold: false), FacilityPin.Role(isQuiet: true))
        XCTAssertEqual(role(.good, isBold: false), FacilityPin.Role())
        func disc(_ role: FacilityPin.Role, isTight: Bool) -> CGFloat {
            FacilityPin.disc(isChosen: false, isQuiet: role.isQuiet, hasFit: true, isTight: isTight, isFaint: role.isFaint, isMild: role.isMild,
                             isRaised: role.isRaised, large: false)
        }
        for isTight in [false, true] {
            XCTAssertLessThan(1.4 * disc(role(.bad), isTight: isTight), disc(role(.borderline), isTight: isTight))
            XCTAssertLessThan(1.2 * disc(role(.borderline), isTight: isTight), disc(role(.good), isTight: isTight))
            XCTAssertGreaterThan(disc(role(.good), isTight: isTight), disc(FacilityPin.Role(), isTight: isTight))
        }
    }

    /// Der Name eines knappen Sitzes ist nicht fett und kleiner als der eines passenden, aber nie weg.
    func testMildSeatsHaveALighterName() throws {
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50.5, lon: 9.2), goodWinds: [.w])
        func name(isMild: Bool, isTight: Bool) throws -> FacilityPin.Line {
            try XCTUnwrap(FacilityPin.lines(seat, outlook: SeatOutlook(fit: isMild ? .borderline : .good), wind: .e, isChosen: false, isBare: true,
                                            isTight: isTight, isMild: isMild, isRaised: !isMild, large: false).first)
        }
        for isTight in [false, true] {
            let mild = try name(isMild: true, isTight: isTight), good = try name(isMild: false, isTight: isTight)
            XCTAssertEqual(mild.text, "Bachsitz")
            XCTAssertEqual(mild.weight, .regular)
            XCTAssertEqual(good.weight, .medium, "halbfett ist zwischen vielen Sitzen nur der empfohlene")
            XCTAssertLessThan(mild.box.width, good.box.width)
            XCTAssertGreaterThanOrEqual(mild.size, 14)
        }
    }

    /// Der gewählte Sitz hat immer einen Namen, auch wo es für andere zu eng ist.
    func testChosenSeatIsAlwaysNamed() throws {
        let field = CGRect(x: 0, y: 0, width: 200, height: 200)
        let crowd: [NameLayout.Item] = [100, 102].map { (x: CGFloat) -> NameLayout.Item in
            NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: x, y: 100), radius: 40, size: CGSize(width: 100, height: 20))
        }
        XCTAssertTrue(SeatNames.spots(crowd, short: [:], in: field).isEmpty)
        for strict in [false, true] {
            let spots = SeatNames.spots(crowd, short: [:], in: field, strict: strict, always: [crowd[0].id])
            XCTAssertEqual(Set(spots.keys), [crowd[0].id])
            let offset: CGPoint = try XCTUnwrap(spots[crowd[0].id]).offset
            XCTAssertTrue(field.contains(CGRect(x: 50 + offset.x, y: 90 + offset.y, width: 100, height: 20)))
        }
        let away = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 400, y: 100), radius: 10, size: CGSize(width: 60, height: 20))
        XCTAssertTrue(SeatNames.spots([away], short: [:], in: field, always: [away.id]).isEmpty, "außerhalb des Bildes")
    }

    /// Wenige Sitze: Auf dem großen iPhone trägt jeder passende und knappe auch seine Zeile, auf dem kleinen seinen Namen.
    @MainActor
    func testFewSeatsKeepTheirLines() {
        let few: Set<String> = ["Eichenkanzel", "Dickungsrand", "Bachsitz", "Wiesenleiter"]
        let shown: Set<String> = few
        let large = NameScene.air(only: few), small = NameScene.small(only: few)
        XCTAssertEqual(large.list(large.spots) { !$0.isShort }, shown)
        XCTAssertEqual(small.list(small.spots), shown)
        check(large, large.spots)
        check(small, small.spots)
    }

    /// Ab fünf Sitzen im Bild steht höchstens der Name, auch wo der Wind nicht passt. Was außerhalb liegt, zählt nicht.
    @MainActor
    func testManySeatsShowOnlyNames() {
        let field = CGRect(x: 0, y: 100, width: 375, height: 250)
        let inside: [CGPoint] = (0..<4).map { CGPoint(x: 50 * CGFloat($0) + 20, y: 200) }
        XCTAssertFalse(SeatNames.isMany(inside + [CGPoint(x: 20, y: 50)], in: field))
        XCTAssertTrue(SeatNames.isMany(inside + [CGPoint(x: 20, y: 150)], in: field))
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50.5, lon: 9.2), goodWinds: [.w])
        for fit in [WindFit.good, .borderline, .bad] {
            for isTight in [false, true] {
                let lines = FacilityPin.lines(seat, outlook: SeatOutlook(fit: fit), wind: .e, isChosen: false, isBare: true, isTight: isTight, large: false)
                XCTAssertEqual(lines.map(\.text), ["Bachsitz"])
            }
        }
        XCTAssertEqual(PlumeRoom.stub(CGVector(dx: 60, dy: -80), start: 14).dx, 14.4, accuracy: 0.001)
        XCTAssertEqual(PlumeRoom.stub(CGVector(dx: 20, dy: 0), start: 14).dx, 20, accuracy: 0.001, "nie länger als die volle")
    }

    /// Viele Sitze: Nur der empfohlene und drei weitere heißen beim Namen, die am längsten passenden zuerst.
    @MainActor
    func testManySeatsNameOnlyTheLeadingOnes() {
        let start = Date(timeIntervalSince1970: 0)
        let all: [SeatNames.Candidate] = (0..<5).map { (i: Int) -> SeatNames.Candidate in
            SeatNames.Candidate(id: UUID(), until: i == 4 ? start.addingTimeInterval(3600) : i == 3 ? start : nil)
        }
        XCTAssertEqual(SeatNames.leading(all), Set([all[4].id, all[3].id, all[0].id]))
        XCTAssertEqual(SeatNames.leading([]), [])
        let leading: Set<String> = ["Eichenkanzel", "Dickungsrand", "Hochsitz 1", "Hochsitz 3"]
        for var scene in [NameScene.air(), NameScene.small()] {
            for i in scene.items.indices where !leading.contains(scene.names[scene.items[i].id] ?? "") {
                scene.items[i].size = .zero
                scene.short[scene.items[i].id] = .zero
            }
            let spots = scene.spots
            XCTAssertEqual(scene.list(spots), leading)
            check(scene, spots, loose: ["Hochsitz 1"])
        }
    }

    /// Der Name des empfohlenen ist dann als einziger groß und halbfett, und ohne Namen wird das Zeichen deutlich kleiner, aber nie ein anderes.
    @MainActor
    func testManySeatsLetTheBestOneLead() throws {
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50.5, lon: 9.2), goodWinds: [.w])
        for isTight in [false, true] {
            func line(isChosen: Bool) throws -> FacilityPin.Line {
                try XCTUnwrap(FacilityPin.lines(seat, outlook: SeatOutlook(fit: .good), wind: .w, isChosen: isChosen, isBare: true, isTight: isTight,
                                                isRaised: !isChosen, large: false).first)
            }
            let lead = try line(isChosen: true), other = try line(isChosen: false)
            XCTAssertGreaterThan(lead.size, other.size)
            XCTAssertEqual(lead.weight, .semibold)
            XCTAssertEqual(other.weight, .medium)
            XCTAssertTrue(other.isNote, "grau")
            XCTAssertGreaterThanOrEqual(other.size, 14)
            let dot: CGFloat = FacilityPin.disc(isChosen: false, isQuiet: false, hasFit: true, isTight: isTight, isFaint: true, isDot: true, large: false)
            let cross: CGFloat = FacilityPin.disc(isChosen: false, isQuiet: false, hasFit: true, isTight: isTight, isFaint: true, large: false)
            XCTAssertLessThan(dot, cross)
            func mild(isDot: Bool) -> CGFloat {
                FacilityPin.disc(isChosen: false, isQuiet: false, hasFit: true, isTight: isTight, isMild: true, isDot: isDot, large: false)
            }
            XCTAssertLessThan(mild(isDot: true), 0.8 * mild(isDot: false))
            XCTAssertGreaterThan(mild(isDot: true), dot, "passend bleibt größer als unpassend")
        }
        XCTAssertEqual(FacilityPin.Role(isFaint: true).silent(hasFit: true), FacilityPin.Role(isFaint: true, isDot: true))
        XCTAssertEqual(FacilityPin.Role(isRaised: true).silent(hasFit: true), FacilityPin.Role(isMild: true, isDot: true))
        XCTAssertEqual(FacilityPin.Role(isMild: true).silent(hasFit: true), FacilityPin.Role(isMild: true, isDot: true))
        XCTAssertEqual(FacilityPin.Role().silent(hasFit: false), FacilityPin.Role())
    }

    /// Der Griff des Lichtbands bleibt an beiden Enden ganz im Bild.
    @MainActor
    func testGripStaysInsideTheBand() {
        let half: CGFloat = LightBand.gripSize.width / 2
        XCTAssertEqual(LightBand.gripMiddle(LightScale.knob, in: 335), half)
        XCTAssertEqual(LightBand.gripMiddle(150, in: 335), 150)
        XCTAssertEqual(LightBand.gripMiddle(335, in: 335), 335 - half)
    }

    /// „Büchsenlicht noch 7 Std. 18 Min. (Richtwert)“ bleibt in jeder Sprache auf dem kleinen iPhone eine Zeile.
    @MainActor
    func testLightLineFitsTheSmallPhone() throws {
        let rest: [String: String] = ["de": "7 Std. 18 Min.", "en": "7 hr 18 min", "es": "7 h 18 min", "fr": "7 h 18 min", "it": "7 h 18 min",
                                      "nl": "7 u. 18 min.", "pl": "7 godz. 18 min", "pt": "7 h 18 min"]
        let bold = UIFont.systemFont(ofSize: 14, weight: .semibold), plain = UIFont.systemFont(ofSize: 14)
        for (language, time) in rest {
            let path: String = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle: Bundle = try XCTUnwrap(Bundle(path: path))
            func word(_ key: String) -> String { bundle.localizedString(forKey: key, value: "FEHLT", table: nil) }
            XCTAssertNotEqual(word("sit.guide.short"), "FEHLT", language)
            let left: String = word("sit.remaining").replacingOccurrences(of: "%@", with: time)
            let tail: String = " " + left + " (" + word("sit.guide.short") + ")"
            let width: CGFloat = (word("sit.light") as NSString).size(withAttributes: [.font: bold]).width
                + (tail as NSString).size(withAttributes: [.font: plain]).width
            XCTAssertLessThanOrEqual(width, 335, language)
        }
    }

    /// Ist ringsum alles voll, fehlt der Name, statt ein Zeichen oder die Grenze zu schneiden.
    func testNamesNeverTouchTheBorder() throws {
        let full = CGRect(x: 0, y: 0, width: 120, height: 100)
        let wide: [NameLayout.Item] = [50, 52].map { (x: CGFloat) -> NameLayout.Item in
            NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: x, y: 50), radius: 40, size: CGSize(width: 100, height: 20))
        }
        XCTAssertTrue(SeatNames.spots(wide, short: [:], in: full).isEmpty)

        let field = CGRect(x: 0, y: 0, width: 375, height: 300), size = CGSize(width: 99, height: 18)
        let border = [CGPoint(x: 100, y: 40), CGPoint(x: 280, y: 40), CGPoint(x: 280, y: 200), CGPoint(x: 100, y: 200)]
        for x in stride(from: CGFloat(114), through: 266, by: 8) {
            for y in stride(from: CGFloat(54), through: 186, by: 8) {
                let item = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: x, y: y), radius: 14, size: size)
                let spot = try XCTUnwrap(SeatNames.spots([item], short: [:], in: field, avoiding: [border])[item.id], "\(x) \(y)")
                let text = CGRect(x: x + spot.offset.x - size.width / 2, y: y + spot.offset.y - size.height / 2, width: size.width, height: size.height)
                    .insetBy(dx: 0, dy: 3.5)
                XCTAssertFalse(NameLayout.crosses(border, text), "\(x) \(y)")
                XCTAssertFalse(spot.isShort)
            }
        }
        // Eine Lücke, so schmal wie das Zeichen: kein Platz ohne Berührung.
        let slim = [CGPoint(x: 180, y: 0), CGPoint(x: 220, y: 0), CGPoint(x: 220, y: 300), CGPoint(x: 180, y: 300)]
        let item = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 200, y: 150), radius: 14, size: CGSize(width: 190, height: 18))
        XCTAssertNil(SeatNames.spots([item], short: [:], in: field, avoiding: [slim])[item.id])
        XCTAssertNil(SeatNames.spots([item], short: [:], in: field, avoiding: [slim], strict: true)[item.id])
    }

    /// Erst wer passt, dann wer heute noch passt, dann die übrigen. Bei wenigen Sitzen nennt jeder seinen Grund.
    @MainActor
    func testNamesAreRankedAndKeepTheirReason() {
        var later = SeatOutlook(fit: .bad)
        later.nextGood = WindSlot(date: Date(timeIntervalSince1970: 0), isNow: false, direction: .w, strength: 4)
        let ranks: [Int] = [SeatOutlook(fit: .good), later, SeatOutlook(fit: .borderline), SeatOutlook(fit: .unknown)].map { MapScreen.nameRank($0) }
        XCTAssertEqual(ranks, [0, 1, 2, 3])
        XCTAssertEqual(MapScreen.nameRank(SeatOutlook(fit: .bad)), 2)
        let seat = Facility(name: "Bachsitz", kind: .highSeat, at: Coord(lat: 50.5, lon: 9.2), goodWinds: [.w])
        func lines(_ fit: WindFit, _ wind: WindDir, isDark: Bool = false) -> [String] {
            FacilityPin.lines(seat, outlook: SeatOutlook(fit: fit), wind: wind, isChosen: false, isDark: isDark, large: false).map(\.text)
        }
        XCTAssertEqual(lines(.good, .w).count, 2)
        XCTAssertEqual(lines(.bad, .e).count, 2)
        XCTAssertEqual(lines(.good, .w, isDark: true), ["Bachsitz", T("fit.windOnly")])
        let lead = [FacilityPin.Line(text: "Eichenkanzel", size: 19)]
        XCTAssertEqual(FacilityPin.shortened(lead, isFramed: true, large: false).map(\.size), [16])
        XCTAssertEqual(FacilityPin.shortened(lead, large: false), lead, "bisherige Gestaltung")
    }

    /// Ohne Büchsenlicht sagt die Überschrift zuerst, dass es dunkel ist, und spricht nur vom Wind.
    @MainActor
    func testHeadlineSaysItIsDark() {
        let start = Date(timeIntervalSince1970: 0), dusk = start.addingTimeInterval(1800)
        var now = WindSlot(date: start, isNow: true, direction: .sw, strength: 3)
        let only = WindTimeline(slots: [now]).outlook(good: [.sw]), day = WindTimeline(slots: [now], lightEnd: dusk).outlook(good: [.sw])
        XCTAssertEqual(MapHeadline.words(only, slot: now, isDark: true), T("fit.windDark"))
        XCTAssertEqual(MapHeadline.words(day, slot: now, isDark: true), T("fit.windDarkUntil", dusk.clock))
        now.old = start
        XCTAssertTrue(MapHeadline.words(only, slot: now, isDark: true).hasPrefix(T("map.dark")))
        XCTAssertTrue(MapHeadline.isDark(.before(start)))
        XCTAssertTrue(MapHeadline.isDark(.over(next: nil)))
        XCTAssertFalse(MapHeadline.isDark(.until(dusk)))
        XCTAssertFalse(MapHeadline.isDark(nil), "ohne Ort wird nichts behauptet")
    }

    /// „Dein Geruch“ steht neben der Spitze, weicht Zeichen und Grenze aus und fehlt, wo nichts frei ist.
    func testScentLabelNeverCoversAnything() throws {
        let bounds = CGRect(x: 0, y: 0, width: 360, height: 300), size = CGSize(width: 86, height: 18), tip = CGPoint(x: 180, y: 120)
        func spot(_ boxes: [CGRect], _ borders: [[CGPoint]] = []) -> CGPoint? {
            ScentTag.spot(tip: tip, size: size, around: boxes, in: bounds, avoiding: borders, plumes: [])
        }
        XCTAssertGreaterThan(try XCTUnwrap(spot([])).x, tip.x)
        let pin = CGRect(x: 200, y: 90, width: 60, height: 60)
        XCTAssertLessThan(try XCTUnwrap(spot([pin])).x, tip.x)
        XCTAssertNil(spot([bounds]))
        let wall = [CGPoint(x: 190, y: 0), CGPoint(x: 190, y: 300), CGPoint(x: 191, y: 300), CGPoint(x: 191, y: 0)]
        XCTAssertLessThan(try XCTUnwrap(spot([], [wall])).x, tip.x)
    }

    /// Das dunkle Ende mit seinem Wort nimmt dem Licht nur Breite, der Maßstab bleibt gleichmäßig.
    func testLabeledBandKeepsItsScale() {
        let start = Date(timeIntervalSince1970: 0), end = start.addingTimeInterval(7200)
        let scale = LightScale(start: start, end: end, width: 335, tail: 71)
        XCTAssertEqual(scale.dusk, 264)
        XCTAssertEqual(scale.x(end), 264)
        XCTAssertEqual(scale.x(start.addingTimeInterval(3600)), (LightScale.knob + 264) / 2, accuracy: 0.01)
        // „ab 16:59“ steht unter dem Wort „dunkel“ und läuft nie aus dem Bild.
        XCTAssertEqual(scale.endLabel(64), (scale.dusk + 335) / 2, accuracy: 0.01)
        XCTAssertEqual(scale.endLabel(90), 335 - 45, accuracy: 0.01)
    }

    /// Ein Sitz im Revier trägt seinen Namen nie draußen neben der Grenze; ein Sitz außerhalb darf es.
    func testNamesStayOnTheirSideOfTheBorder() throws {
        let field = CGRect(x: 0, y: 0, width: 375, height: 300), size = CGSize(width: 74, height: 18)
        let border = [CGPoint(x: 120, y: 40), CGPoint(x: 280, y: 40), CGPoint(x: 280, y: 260), CGPoint(x: 120, y: 260)]
        let inside = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 126, y: 150), radius: 12, size: size)
        let spot = try XCTUnwrap(SeatNames.spots([inside], short: [:], in: field, avoiding: [border])[inside.id])
        XCTAssertGreaterThan(inside.point.x + spot.offset.x - size.width / 2, 120)
        // Rechts daneben steht ein anderes Zeichen, drinnen ist nirgends Platz: lieber kein Name.
        let strip = [CGPoint(x: 120, y: 40), CGPoint(x: 160, y: 40), CGPoint(x: 160, y: 260), CGPoint(x: 120, y: 260)]
        XCTAssertNil(SeatNames.spots([inside], short: [:], in: field, avoiding: [strip])[inside.id])
        // Ausgewichen ist nur das Zeichen; es zählt, wo der Sitz wirklich steht.
        let pushed = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 116, y: 150), home: CGPoint(x: 126, y: 150), radius: 12, size: size)
        XCTAssertNil(SeatNames.spots([pushed], short: [:], in: field, avoiding: [strip])[pushed.id])
        let outside = NameLayout.Item(id: UUID(), isSeat: true, point: CGPoint(x: 60, y: 150), radius: 12, size: size)
        XCTAssertNotNil(SeatNames.spots([outside], short: [:], in: field, avoiding: [border])[outside.id])
    }

    func testPicturesAreBundled() {
        XCTAssertNotNil(BoldTerrain.image(isDark: false))
        XCTAssertNotNil(BoldTerrain.image(isDark: true))
    }
}
