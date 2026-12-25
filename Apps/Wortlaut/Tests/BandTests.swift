import XCTest
@testable import Wortlaut

/// Der Gesprächsstreifen: Verteilung auf Felder, Schnitte, Kurzfassung und die Spur der Aufnahme.
@MainActor
final class BandTests: XCTestCase {
    private func band(_ spans: [(Double, Double, Band.Voice)], duration: Double, holes: [Band.Hole] = []) -> Band {
        Band(spans: spans.map { Band.Span(start: $0.0, end: $0.1, voice: $0.2) }, marks: [], duration: duration, holes: holes)
    }

    /// Alle 10 Sekunden spricht abwechselnd jemand anderes.
    private func turns(_ count: Int, first: Double, second: Double) -> [(Double, Double, Band.Voice)] {
        var result: [(Double, Double, Band.Voice)] = []
        for index in 0..<count {
            let start = Double(index) * 10
            let isFirst = index.isMultiple(of: 2)
            result.append((start, start + (isFirst ? first : second), isFirst ? .first : .me))
        }
        return result
    }

    func testFurtherPeopleGetTheSecondTone() {
        let names = ["Dr. Brandt", "Ich", "Frau Köhler", "Herr Lind"]
        let segments = names.enumerated().map { Segment(start: Double($0.offset), end: Double($0.offset + 1), text: "a", speaker: $0.element) }
        XCTAssertEqual(Band.make(segments: segments, duration: 4).spans.map(\.voice), [.first, .me, .third, .third])
    }

    /// Zeichnen und Ziehen benutzen dieselbe Umrechnung, auch über einen Schnitt hinweg.
    func testPositionAndTimeAreInverse() {
        let layout = BandLayout(band([(0, 100, .first)], duration: 100, holes: [Band.Hole(start: 40, end: 40)]))
        XCTAssertEqual(layout.cuts.count, 1)
        XCTAssertEqual(layout.position(of: 0), 0, accuracy: 0.001)
        XCTAssertEqual(layout.position(of: 100), 1, accuracy: 0.001)
        for time in [0.0, 10, 39, 41, 70, 99] {
            XCTAssertEqual(layout.time(at: layout.position(of: time)), time, accuracy: 0.01)
        }
        let cut = layout.cuts[0]
        XCTAssertEqual(layout.time(at: (Double(cut.lowerBound) + 0.5) / Double(layout.fields)), 40, accuracy: 0.01, "Im Schnitt gilt sein Beginn")
        XCTAssertFalse(layout.runs.contains { $0.from < cut.upperBound && $0.to > cut.lowerBound }, "Im Schnitt liegt nichts")
    }

    /// Ton ohne Text ist kein Schnitt.
    func testMissingTextIsNoCut() {
        XCTAssertTrue(BandLayout(band([(0, 100, .me)], duration: 100, holes: [Band.Hole(start: 20, end: 30)])).cuts.isEmpty)
    }

    func testVeryShortPiecesDisappearButNotAtThePointer() {
        let talk = band([(0, 300, .first), (300, 303, .me), (303, 600, .first)], duration: 600)
        XCTAssertEqual(Set(BandLayout(talk).runs.map(\.voice)), [.first])
        XCTAssertTrue(BandLayout(talk, focus: [301]).runs.contains { $0.voice == .me }, "Unter dem Zeiger steht, wer wirklich spricht")
    }

    func testManyParagraphsStayCalmAndInside() {
        let spans = turns(400, first: 9, second: 9)
        let runs = BandLayout(band(spans, duration: 4_000)).runs
        XCTAssertFalse(runs.isEmpty)
        XCTAssertTrue(runs.allSatisfy { $0.from >= 0 && $0.to <= 60 && $0.to - $0.from >= 2 })
        XCTAssertTrue(zip(runs, runs.dropFirst()).allSatisfy { $0.to <= $1.from })
    }

    func testEmptyBandIsHarmless() {
        let layout = BandLayout(band([], duration: 0))
        XCTAssertTrue(layout.runs.isEmpty)
        XCTAssertEqual(layout.position(of: 5), 0)
        XCTAssertEqual(layout.time(at: 0.5), 0)
    }

    func testShortBandFillsItsWidth() {
        let spans = turns(40, first: 9, second: 3)
        for width in [8.0, 30, 90, 300] {
            let pieces = band(spans, duration: 400).short(width: width)
            let total = pieces.reduce(0) { $0 + $1.width } + Double(pieces.count - 1) * 2
            XCTAssertEqual(total, width, accuracy: 0.1, "\(width)")
            XCTAssertTrue(pieces.allSatisfy { $0.width >= 4.99 })
        }
        XCTAssertEqual(band([], duration: 10).short(width: 20).map(\.voice), [.unknown])
    }

    func testRecordingScaleGrows() {
        XCTAssertEqual(RecordingTrack.span(for: 0), 120)
        XCTAssertEqual(RecordingTrack.span(for: 120), 300)
        XCTAssertEqual(RecordingTrack.span(for: 300), 600)
        XCTAssertEqual(RecordingTrack.span(for: 768), 1_200)
        XCTAssertEqual(RecordingTrack.span(for: 3_600), 4_800)
    }
}

/// Zusammenfassung und Lücken: Stellen und Uhrzeiten.
final class PlacesTests: XCTestCase {
    func testSummaryPointsToOneClearPlaceOnly() {
        let segments = [Segment(start: 0, end: 5, text: "Guten Morgen, wie geht es Ihnen?"),
                        Segment(start: 9, end: 20, text: "Den Eisenwert kontrollieren wir im Januar noch einmal."),
                        Segment(start: 30, end: 40, text: "Trinken Sie morgens ein Glas Wasser.")]
        XCTAssertEqual(SummaryLine.time(of: "Eisenwert im Januar kontrollieren", in: segments), 9)
        XCTAssertNil(SummaryLine.time(of: "Termin beim Zahnarzt vereinbaren", in: segments), "Lieber keine Stelle als eine falsche")
        XCTAssertNil(SummaryLine.time(of: "Eisenwert im Januar kontrollieren", in: segments + [segments[1]]), "Zwei gleich gute Stellen")
    }

    /// Die Uhrzeit einer Lücke zählt frühere Unterbrechungen mit.
    func testGapClockCountsEarlierGaps() throws {
        let start = Date(timeIntervalSince1970: 1_797_940_800)
        let gaps = [Gap(kind: .pause, start: 60, missing: 120), Gap(kind: .interruption, start: 600, missing: 180)]
        let text = try XCTUnwrap(GapText.clock(gaps[1], among: gaps, startedAt: start))
        XCTAssertTrue(text.contains(DayText.time(start.addingTimeInterval(720))), text)
        XCTAssertTrue(text.contains(DayText.time(start.addingTimeInterval(900))), text)
        XCTAssertNil(GapText.clock(Gap(kind: .text, start: 0, end: 30), among: gaps, startedAt: start), "Der Ton ist da")
    }

    /// Das Beispielgespräch ist in jeder Sprache vollständig und in der richtigen Reihenfolge.
    func testDemoConversationIsCompleteInEveryLanguage() {
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let segments = DemoData.appointment()
            XCTAssertEqual(segments.count, 48, code)
            XCTAssertEqual(segments.filter(\.marked).map(\.start), [15, 428], code)
            XCTAssertTrue(segments.allSatisfy { !$0.text.isEmpty && $0.end > $0.start }, code)
            XCTAssertTrue(zip(segments, segments.dropFirst()).allSatisfy { $0.end <= $1.start + 0.001 }, code)
            XCTAssertLessThanOrEqual(segments.last?.end ?? .infinity, 1_122, code)
            XCTAssertEqual(DemoData.lines("demo.2").count, 4, code)
        }
    }
}
