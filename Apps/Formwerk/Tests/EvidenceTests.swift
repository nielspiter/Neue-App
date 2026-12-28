import XCTest
@testable import Formwerk

/// Ab wann ein Foto eine Veränderung belegt (F1, F2, F5): Kleidung, Neigung, Höhe, Startbild, Bestätigung, Fehlalarme.
final class EvidenceTests: XCTestCase {
    private func line(_ variation: ExampleBody.Variation = .init(), scale: Double = 0.86, pitch: Double? = 0, outfit: String? = "a") throws -> BodyOutline {
        var line = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: variation, scale: scale)))
        line.capture = CaptureInfo(pitch: pitch, outfit: outfit)
        return line
    }

    private func photo(_ day: Double, _ line: BodyOutline?) -> BodyPhoto {
        BodyPhoto(date: Date(timeIntervalSince1970: day * 86_400), outline: line)
    }

    /// Dieselbe Linie mit anderen Breiten, in Prozent.
    private func scaled(_ line: BodyOutline, shoulders: Double = 0, waist: Double = 0) -> BodyOutline {
        func stretched(_ span: BodyOutline.Span?, _ percent: Double) -> BodyOutline.Span? {
            span.map { old in
                let extra = old.width * percent / 200
                return BodyOutline.Span(left: old.left - extra, right: old.right + extra, y: old.y)
            }
        }
        var copy = line
        copy.shoulders = stretched(line.shoulders, shoulders)
        copy.waist = stretched(line.waist, waist)
        return copy
    }

    /// Arme liegen am Rumpf an: Taille nicht messbar.
    private func armsAtTheBody() throws -> BodyOutline {
        var line = try line()
        line.armsAreFree = false
        return line
    }

    // MARK: Kleidung und Neigung

    func testOnlySameClothesAreCompared() throws {
        let start = try line()
        XCTAssertTrue(OutlineComparison(before: start, after: try line()).isComparable)
        for outfit in ["b", nil] {
            let comparison = OutlineComparison(before: start, after: try line(.init(waist: 0.0055), outfit: outfit))
            XCTAssertEqual(comparison.issues, [.clothes])
            XCTAssertNil(comparison.waist)
        }
        // Zwei Fotos ohne Antwort sind nicht „dieselbe Kleidung“.
        XCTAssertEqual(OutlineComparison(before: try line(outfit: nil), after: try line(outfit: nil)).issues, [.clothes])
        XCTAssertEqual(AlignmentIssue.clothes.hint, T("align.clothes"))
    }

    func testDifferentCameraAngleIsNotCompared() throws {
        let start = try line()
        XCTAssertEqual(OutlineComparison(before: start, after: try line(pitch: 5)).issues, [.angle])
        XCTAssertEqual(OutlineComparison(before: start, after: try line(pitch: -5)).issues, [.angle])
        XCTAssertTrue(OutlineComparison(before: start, after: try line(pitch: 3)).isComparable)
        XCTAssertEqual(AlignmentIssue.angle.hint, T("align.angle"))
    }

    func testThresholds() throws {
        let start = try line()
        func change(_ after: BodyOutline) -> [Int?] {
            let found = OutlineComparison(before: start, after: after)
            return [found.shoulders?.percent, found.waist?.percent]
        }
        XCTAssertEqual(change(scaled(start, shoulders: 3.8, waist: -4.8)), [0, 0])
        XCTAssertEqual(change(scaled(start, shoulders: 4.2, waist: -5.2)), [4, -5])
        // Neigung unbekannt (Mediathek, ältere Fotos): Der Unterschied muss größer sein.
        var unknown = scaled(start, shoulders: 5.6, waist: -6.6)
        unknown.capture?.pitch = nil
        XCTAssertEqual(change(unknown), [0, 0])
        unknown = scaled(start, shoulders: 6.4, waist: -7.4)
        unknown.capture?.pitch = nil
        XCTAssertEqual(change(unknown), [6, -7])
    }

    // MARK: Bestätigung durch ein zweites Foto

    func testChangeNeedsASecondPhoto() throws {
        let start = try line(), narrow = scaled(start, waist: -7)
        let first = PhotoSeries(photos: [photo(0, start), photo(14, start), photo(28, narrow)])
        let open = first.comparison(from: 0, to: 2)
        XCTAssertEqual(open.waist?.isOpen, true)
        XCTAssertEqual(open.waist?.isSame, true)
        XCTAssertEqual(open.waist?.text, T("measure.unsure"))
        XCTAssertTrue(open.isOpen)
        XCTAssertFalse(try XCTUnwrap(LineStory(first)).showsGap)

        let second = PhotoSeries(photos: first.photos + [photo(42, scaled(start, waist: -6.8))])
        XCTAssertEqual(second.comparison(from: 0, to: 3).waist?.percent, -7)
        XCTAssertFalse(second.comparison(from: 0, to: 3).isOpen)
        XCTAssertTrue(try XCTUnwrap(LineStory(second)).showsGap)
        // Das nächste Foto bestätigt auch rückwirkend.
        XCTAssertEqual(second.comparison(from: 0, to: 2).waist?.percent, -7)
    }

    func testOppositeOrTooEarlyPhotoConfirmsNothing() throws {
        let start = try line()
        let opposite = PhotoSeries(photos: [photo(0, start), photo(14, scaled(start, waist: 7)), photo(28, scaled(start, waist: -7))])
        XCTAssertEqual(opposite.comparison(from: 0, to: 2).waist?.isOpen, true)
        // Zwei Fotos vom selben Tag sind nur ein Beleg.
        let sameDay = PhotoSeries(photos: [photo(0, start), photo(28, scaled(start, waist: -7)), photo(28.01, scaled(start, waist: -7))])
        XCTAssertEqual(sameDay.comparison(from: 0, to: 2).waist?.isOpen, true)
        let later = PhotoSeries(photos: [photo(0, start), photo(24, scaled(start, waist: -7)), photo(28, scaled(start, waist: -7))])
        XCTAssertEqual(later.comparison(from: 0, to: 2).waist?.percent, -7)
    }

    /// Je 1 % von Foto zu Foto fällt zwischen zwei Terminen nie auf, gegen das Startbild schon.
    func testSlowChangeIsFoundAgainstTheStart() throws {
        let start = try line()
        let series = PhotoSeries(photos: (0...8).map { photo(Double($0) * 14, scaled(start, waist: -Double($0))) })
        XCTAssertEqual(OutlineComparison(before: series.photos[7].outline, after: series.photos[8].outline).waist?.percent, 0)
        XCTAssertEqual(series.reference(for: 8), 0)
        XCTAssertEqual(try XCTUnwrap(LineStory(series)).comparison?.waist?.percent, -8)
    }

    // MARK: Startbild

    func testBadStartPhotoIsReplacedWithoutLosingHistory() throws {
        let arms = try armsAtTheBody(), good = try line()
        XCTAssertFalse(photo(0, arms).isUsable, "Arme am Körper: Das Foto taugt nicht als Startbild")
        // Bisher blockierte dieses erste Foto jeden späteren Vergleich.
        let series = PhotoSeries(photos: [photo(0, arms), photo(14, good), photo(28, good)])
        XCTAssertNil(series.reference(for: 1))
        XCTAssertEqual(series.reference(for: 2), 1)
        XCTAssertEqual(series.photos.count, 3)
        XCTAssertTrue(try XCTUnwrap(LineStory(series)).comparison?.isComparable == true)
        let check = ShotCheck(outline: good, date: Date(timeIntervalSince1970: 14 * 86_400), earlier: [photo(0, arms)])
        XCTAssertTrue(check.isGood)
        XCTAssertTrue(check.becomesStart)
    }

    func testFirstPhotoIsCheckedStrictly() throws {
        XCTAssertTrue(ShotCheck(outline: try line(), earlier: []).isGood)
        XCTAssertEqual(ShotCheck(outline: try armsAtTheBody(), earlier: []).hints, [T("check.arms")])
        XCTAssertEqual(ShotCheck(outline: try line(.init(lean: 8)), earlier: []).hints, [T("check.tilt")])
        XCTAssertFalse(ShotCheck(outline: try line(scale: 1.1), earlier: []).isGood)
        XCTAssertFalse(ShotCheck(outline: nil, earlier: []).isGood)
    }

    func testCheckComparesWithTheSamePhotoAsTheApp() throws {
        let start = try line(), other = try line(outfit: "b")
        let earlier = [photo(0, start), photo(14, other)]
        let check = ShotCheck(outline: start, date: Date(timeIntervalSince1970: 28 * 86_400), earlier: earlier)
        XCTAssertTrue(check.isGood)
        XCTAssertEqual(check.reference, earlier[0].date, "gleiche Kleidung geht vor dem neueren Foto")
        let changed = ShotCheck(outline: try line(outfit: "c"), date: Date(timeIntervalSince1970: 28 * 86_400), earlier: earlier)
        XCTAssertEqual(changed.issues, [.clothes])
        XCTAssertTrue(changed.withoutClothes.isGood)
    }

    // MARK: Drehung oder echte Veränderung (N7)

    private func series(_ shifts: [Double], days: Double = 14) throws -> PhotoSeries {
        let start = try line()
        return PhotoSeries(photos: ([0] + shifts).enumerated().map { photo(Double($0.offset) * days, scaled(start, shoulders: $0.element)) })
    }

    /// Über 7 % zählt nur, was nach und nach gewachsen ist und drei Fotos nacheinander zeigen (N7, R1).
    func testBigChangeCountsOnceItGrewAndThreePhotosShowIt() throws {
        // Ein oder zwei Fotos: Der Körper steht wohl gedreht.
        XCTAssertEqual(try series([12]).comparison(from: 0, to: 1).issues, [.turned])
        XCTAssertEqual(try series([12, 11]).comparison(from: 0, to: 2).issues, [.turned])
        XCTAssertEqual(try series([4, 6, 12, 11]).comparison(from: 0, to: 4).issues, [.turned])
        let real = try series([4, 8, 12, 11, 12])
        XCTAssertEqual(real.reference(for: 5), 0, "Das Startbild wandert nicht mehr")
        XCTAssertEqual(real.comparison(from: 0, to: 5).shoulders?.percent, 12)
        XCTAssertEqual(try series([-3, -7, -10, -9, -10]).comparison(from: 0, to: 5).shoulders?.percent, -10)
        // Mal so, mal so gedreht, oder ein Ausreißer dazwischen: keine Veränderung.
        XCTAssertEqual(try series([12, -10, 12]).comparison(from: 0, to: 3).issues, [.turned])
        XCTAssertEqual(try series([12, 0, 12]).comparison(from: 0, to: 3).issues, [.turned])
        XCTAssertEqual(try series([4, 8, 12, 0, 12]).comparison(from: 0, to: 5).issues, [.turned])
        // Drei Fotos vom selben Tag sind nur ein Beleg.
        let start = try line()
        let sameDay = PhotoSeries(photos: [photo(0, start), photo(14, scaled(start, shoulders: 4)), photo(28, scaled(start, shoulders: 8))]
            + [42, 42.01, 42.02].map { photo($0, scaled(start, shoulders: 12)) })
        XCTAssertEqual(sameDay.comparison(from: 0, to: 5).issues, [.turned])
    }

    /// Schräges Startfoto, danach alle gerade, Körper gleich: Der Unterschied ist mit einem Sprung da (R1).
    func testCrookedFirstPhotoNeverShowsGrowth() throws {
        for shifts in [[11.0, 12, 11, 12, 11, 12], [8, 6, 7.5, 6, 8, 7], [0, 11, 12, 11, 12, 11], [-10, -11, -10, -9, -10, -11]] {
            let photos = try series(shifts)
            for end in 3...6 {
                XCTAssertEqual(photos.pair(0, end).issues, [.turned], "\(shifts) \(end)")
                let found = photos.comparison(from: try XCTUnwrap(photos.reference(for: end)), to: end)
                XCTAssertNotEqual(found.shoulders?.isSame, false, "\(shifts) \(end)")
            }
        }
        XCTAssertFalse(PhotoSeries.isGradual([12, 12, 12]))
        XCTAssertTrue(PhotoSeries.isGradual([4, 8, 12]))
        // Einmal gewachsen und dann lange gleich: bleibt ein Zuwachs.
        XCTAssertTrue(PhotoSeries.isGradual([2, 4, 6, 8, 10, 12] + [Double](repeating: 12, count: 20)))
    }

    /// Dasselbe mit der Streuung sorgfältiger Aufnahmen (1,2 %): 30 Grad (rund +11 %) und 25 Grad (rund +7 %), dazu +12 % Zuwachs in einem Jahr.
    func testCrookedStartAndRealGrowthWithNoise() throws {
        let start = try line()
        var dice = Dice(state: 30)
        func shown(_ shifts: [Double], days: Double) throws -> Int? {
            let photos = PhotoSeries(photos: ([0] + shifts.map { $0 + dice.noise(1.2) }).enumerated().map {
                photo(Double($0.offset) * days, scaled(start, shoulders: $0.element))
            })
            guard let first = photos.reference(for: shifts.count) else { return nil }
            return photos.comparison(from: first, to: shifts.count).shoulders.flatMap { $0.isSame ? nil : $0.percent }
        }
        var crooked = 0, slightly = 0
        var grown: [Int] = []
        for _ in 0..<200 {
            if try shown([Double](repeating: 11, count: 6), days: 14) != nil { crooked += 1 }
            if try shown([Double](repeating: 7, count: 6), days: 14) != nil { slightly += 1 }
            if let percent = try shown((1...12).map(Double.init), days: 28) { grown.append(percent) }
        }
        XCTAssertLessThanOrEqual(crooked, 10)
        XCTAssertLessThanOrEqual(slightly, 30)
        XCTAssertGreaterThanOrEqual(grown.count, 180)
        XCTAssertGreaterThanOrEqual(Double(grown.reduce(0, +)) / Double(max(grown.count, 1)), 9)
    }

    /// Echte +12 % in einem Jahr standen bisher als +7 % da, weil das Startbild mitwanderte.
    func testSlowGrowthKeepsItsStart() throws {
        let start = try line()
        let series = PhotoSeries(photos: (0...12).map { photo(Double($0) * 28, scaled(start, shoulders: Double($0))) })
        XCTAssertEqual(series.reference(for: 12), 0)
        XCTAssertEqual(try XCTUnwrap(LineStory(series)).comparison?.shoulders?.percent, 12)
    }

    // MARK: Kleidung nachträglich (N4)

    func testChangedClothesMakeAnOldPhotoComparable() throws {
        let mine = try line(outfit: "a")
        var old = try line(pitch: nil, outfit: nil)
        XCTAssertEqual(PhotoSeries(photos: [photo(0, old), photo(90, mine)]).comparison(from: 0, to: 1).issues, [.clothes])
        old.capture?.outfit = OutfitOption.options(from: [photo(90, mine)]).first?.outfit
        XCTAssertTrue(PhotoSeries(photos: [photo(0, old), photo(90, mine)]).comparison(from: 0, to: 1).isComparable)
        let many = try (0..<6).map { photo(Double($0), try line(outfit: "\($0)")) }
        XCTAssertEqual(OutfitOption.options(from: many).count, 3)
        XCTAssertEqual(OutfitOption.options(from: many, limit: OutfitOption.longLimit).count, 6)
    }

    // MARK: Körperfett (N8)

    func testBodyFatNeedsASecondPhoto() throws {
        let body = try line()
        func verdict(_ mids: [Double?], days: [Double]? = nil, to end: Int? = nil) -> BodyFatChange.Verdict {
            let photos = mids.indices.map { photo(days?[$0] ?? Double($0) * 14, body) }
            let ranges = mids.map { mid in mid.map { BodyFatRange(low: $0 - 2, high: $0 + 2) } }
            return PhotoSeries(photos: photos).bodyFat(ranges, from: 0, to: end ?? mids.count - 1)
        }
        XCTAssertEqual(verdict([22, 17]), .open)
        XCTAssertEqual(verdict([22, nil, 17]), .open, "Ein Foto ohne Auswertung bestätigt nichts")
        XCTAssertEqual(verdict([22, 22, 17]), .open)
        XCTAssertEqual(verdict([22, 27, 17]), .open)
        XCTAssertEqual(verdict([22, 17, 17]), .changed(-1))
        XCTAssertEqual(verdict([22, 17, 17], to: 1), .changed(-1), "Das nächste Foto bestätigt auch rückwirkend")
        XCTAssertEqual(verdict([22, 17, 17], days: [0, 28, 28.01]), .open)
        XCTAssertEqual(verdict([22, 21, 20]), .same)
        XCTAssertEqual(BodyFatChange.Verdict.open.text, T("measure.unsure"))
        XCTAssertFalse(BodyFatChange.Verdict.open.isChange)
        let a = BodyFatRange(low: 20, high: 24), b = BodyFatRange(low: 15, high: 19)
        XCTAssertFalse(BodyFatChange.spans(before: a, after: b, .open).contains("→"))
        XCTAssertTrue(BodyFatChange.spans(before: a, after: b, .changed(-1)).contains("→"))
    }

    // MARK: Höhe, Führung, Kleidungsfrage

    func testCameraHeightFollowsTiltAndPicture() throws {
        let body = try line()
        let middle = try XCTUnwrap(CaptureInfo.height(pitch: 0, fieldOfView: 60, outline: body))
        XCTAssertEqual(middle, 0.5, accuracy: 0.03)
        // Mensch steht gleich im Bild, die Kamera blickt aber nach oben: Sie steht tiefer.
        XCTAssertLessThan(try XCTUnwrap(CaptureInfo.height(pitch: 10, fieldOfView: 60, outline: body)), middle - 0.1)
        XCTAssertGreaterThan(try XCTUnwrap(CaptureInfo.height(pitch: -10, fieldOfView: 60, outline: body)), middle + 0.1)
        XCTAssertNil(CaptureInfo.height(pitch: 0, fieldOfView: 0, outline: body))
        XCTAssertNil(CaptureInfo.height(pitch: 0, fieldOfView: 60, outline: try line(scale: 1.1)))
        var low = body, high = body
        low.capture?.height = 0.5
        high.capture?.height = 0.8
        XCTAssertEqual(ShotCheck(outline: high, earlier: [photo(0, low)]).heightShift, 0.3, accuracy: 0.001)
        XCTAssertEqual(ShotCheck(outline: low, earlier: [photo(0, low)]).heightShift, 0)
    }

    func testTiltGuideLeadsToTheStartPhoto() {
        XCTAssertEqual(TiltGuide.make(pitch: 1, roll: 0, target: 0), .good)
        XCTAssertEqual(TiltGuide.make(pitch: 6, roll: 0, target: 0), .down)
        XCTAssertEqual(TiltGuide.make(pitch: -6, roll: 0, target: 0), .up)
        XCTAssertEqual(TiltGuide.make(pitch: 6, roll: 0, target: 6), .good)
        XCTAssertEqual(TiltGuide.make(pitch: 0, roll: 9, target: 0), .level)
        // Hochkant gerade: die Schwerkraft zieht zur Unterkante.
        XCTAssertEqual(TiltGuide.roll(gravityX: 0, gravityY: -1), 0, accuracy: 0.001)
        XCTAssertEqual(TiltGuide.pitch(gravityZ: 0, isFront: false), 0, accuracy: 0.001)
        // Bildschirm schräg nach unten: Die Rückkamera blickt nach oben, die vordere nach unten.
        XCTAssertEqual(TiltGuide.pitch(gravityZ: 0.5, isFront: false), 30, accuracy: 0.001)
        XCTAssertEqual(TiltGuide.pitch(gravityZ: 0.5, isFront: true), -30, accuracy: 0.001)
        XCTAssertEqual(Set([TiltGuide.up, .down, .level, .good].map(\.text)).count, 4)
    }

    func testClothesChoicesNameEachOutfitOnce() throws {
        let photos = [photo(0, try line(outfit: nil)), photo(7, try line(outfit: "a")), photo(14, try line(outfit: "b")),
                      photo(21, try line(outfit: "a")), photo(28, nil)]
        XCTAssertEqual(OutfitOption.options(from: photos).map(\.outfit), ["a", "b", nil])
        XCTAssertEqual(OutfitOption.options(from: photos).map(\.date), [photos[3].date, photos[2].date, photos[0].date])
        XCTAssertTrue(OutfitOption.options(from: []).isEmpty)
        XCTAssertNotEqual(OutfitOption.newID(), OutfitOption.newID())
    }

    /// Ältere Einträge ohne Neigung und Kleidung bleiben lesbar.
    func testOldLinesStillOpen() throws {
        let line = try line()
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(line)) as? [String: Any])
        fields["capture"] = nil
        let old = try JSONDecoder().decode(BodyOutline.self, from: JSONSerialization.data(withJSONObject: fields))
        XCTAssertNil(old.capture)
        XCTAssertEqual(old.points, line.points)
    }

    // MARK: Fehlalarme

    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
        mutating func noise(_ size: Double) -> Double {
            let a = Double.random(in: 1e-12..<1, using: &self), b = Double.random(in: 0..<1, using: &self)
            return size * (-2 * log(a)).squareRoot() * cos(2 * Double.pi * b)
        }
    }

    /// Anteil der 12-Wochen-Verläufe (7 Fotos), in denen das letzte Foto eine Veränderung meldet.
    /// Streuung je Foto: Schultern 1,2 %, Taille 1,6 % (sorgfältige Aufnahme, gleiche enge Kleidung).
    private func reported(waistAtEnd: Double, rounds: Int = 300) throws -> Double {
        let body = try line()
        var dice = Dice(state: 42), hits = 0
        for _ in 0..<rounds {
            let photos = (0..<7).map { index in
                photo(Double(index) * 14, scaled(body, shoulders: dice.noise(1.2), waist: waistAtEnd * Double(index) / 6 + dice.noise(1.6)))
            }
            let found = PhotoSeries(photos: photos).comparison(from: 0, to: 6)
            if found.shoulders?.isSame == false || found.waist?.isSame == false { hits += 1 }
        }
        return Double(hits) / Double(rounds)
    }

    func testFewFalseAlarmsWithoutAnyChange() throws {
        XCTAssertLessThanOrEqual(try reported(waistAtEnd: 0), 0.05)
    }

    /// Drei Auswertungen eines unveränderten Körpers, jede Schätzung streut um ±2 Punkte: Wie oft meldet die App am Ende eine Veränderung?
    private func bodyFatReported(change: Double, noise: Double, rounds: Int = 2000) throws -> Double {
        let body = try line()
        var dice = Dice(state: 7), hits = 0
        let photos = (0..<3).map { photo(Double($0) * 14, body) }
        for _ in 0..<rounds {
            let ranges: [BodyFatRange?] = [0, change, change].map { shift in
                let mid = 22 + shift + dice.noise(noise)
                return BodyFatRange(low: mid - 2, high: mid + 2)
            }
            if PhotoSeries(photos: photos).bodyFat(ranges, from: 0, to: 2).isChange { hits += 1 }
        }
        return Double(hits) / Double(rounds)
    }

    func testFewFalseBodyFatAlarms() throws {
        XCTAssertLessThan(try bodyFatReported(change: 0, noise: 2), 0.1)
        XCTAssertLessThan(try bodyFatReported(change: 0, noise: 2.5), 0.1)
    }

    func testRealBodyFatChangeIsFound() throws {
        XCTAssertGreaterThanOrEqual(try bodyFatReported(change: -8, noise: 2), 0.7)
    }

    func testRealChangeIsFound() throws {
        XCTAssertGreaterThanOrEqual(try reported(waistAtEnd: -12), 0.8)
    }
}
