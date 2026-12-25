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

    /// Ein kurzer Einwurf geht nicht im längeren Nachbarn unter.
    func testEvenOneShortTurnIsVisible() {
        let talk = band([(0, 300, .first), (300, 303, .me), (303, 600, .first)], duration: 600)
        let mine = BandLayout(talk).runs.filter { $0.voice == .me }
        XCTAssertEqual(mine.count, 1)
        XCTAssertEqual(mine.first?.from, 45, "Genau dort, wo er gesprochen wurde")
    }

    /// Schnelle Wechsel: Beide Stimmen bleiben zu sehen, die Redeanteile stimmen, und nie steht dort jemand, der nicht spricht.
    func testQuickTurnsKeepTheirShares() {
        var spans: [(Double, Double, Band.Voice)] = []
        for start in stride(from: 0.0, to: 800, by: 20) { spans += [(start, start + 14, .first), (start + 14, start + 20, .me)] }
        let runs = BandLayout(band(spans, duration: 800)).runs
        func fields(_ voice: Band.Voice) -> Double { Double(runs.filter { $0.voice == voice }.reduce(0) { $0 + $1.to - $1.from }) }
        XCTAssertEqual(fields(.first) / (fields(.first) + fields(.me)), 0.7, accuracy: 0.05)
        XCTAssertGreaterThan(runs.count, 40)
        let width = 800.0 / Double(BandLayout.fullFields)
        for run in runs {
            for field in run.from..<run.to {
                let from = Double(field) * width, to = from + width
                XCTAssertTrue(spans.contains { $0.2 == run.voice && $0.0 < to && $0.1 > from }, "Feld \(field)")
            }
        }
    }

    /// Ein Streifen für alle Seiten: Start, Suche, Abschrift und „Wer spricht?“ rechnen ihn aus denselben Absätzen, und er beginnt
    /// überall mit der Stimme, die zuerst spricht, auch in der Kurzfassung (Ordner, Ich).
    func testOneConversationLooksTheSameEverywhere() {
        let segments = DemoData.appointment()
        let conversation = Conversation(title: "a", duration: 1_122, segments: segments)
        conversation.gaps = [Gap(kind: .interruption, start: 768, missing: 120)]
        let whole = BandLayout(BandCache.band(for: conversation))
        XCTAssertEqual(whole, BandLayout(Band.make(segments: conversation.segments, duration: 1_122, gaps: conversation.gaps)))
        var picker = BandCache.band(for: conversation)
        picker.spans = Band.spans(of: conversation.segments)
        XCTAssertEqual(whole, BandLayout(picker))
        XCTAssertEqual(whole.runs.first?.voice, .first)
        // Die ersten neun Minuten sind ein Gespräch, kein durchgehender Balken.
        let early = whole.runs.filter { Double($0.to) / Double(whole.fields) <= whole.position(of: 540) }
        XCTAssertGreaterThanOrEqual(early.filter { $0.voice == .me }.count, 5)
        XCTAssertTrue(whole.runs.allSatisfy { $0.to - $0.from <= 8 })
        for width in [40.0, 70, 120, 353] {
            let short = BandLayout.short(BandCache.band(for: conversation), width: width)
            XCTAssertEqual(short.runs.first?.voice, .first, "\(width)")
            XCTAssertTrue(short.runs.contains { $0.voice == .me }, "\(width)")
            XCTAssertTrue(short.cuts.isEmpty)
        }
    }

    /// Hervorgehoben wird das Stück dessen, der an der Fundstelle spricht, nicht das des Nachbarn.
    func testHitLightsTheRightPiece() throws {
        let talk = band([(0, 300, .first), (300, 303, .me), (303, 600, .first)], duration: 600)
        let layout = BandLayout(talk)
        let mine = try XCTUnwrap(layout.run(at: 300, voice: .me))
        XCTAssertEqual(layout.runs[mine].voice, .me)
        let after = try XCTUnwrap(layout.run(at: 303, voice: .first))
        XCTAssertEqual(layout.runs[after].from, layout.runs[mine].to, "Der Absatz beginnt hinter dem Einwurf")
        XCTAssertEqual(layout.run(at: 600, voice: .first), layout.runs.count - 1)
        XCTAssertNil(BandLayout(band([], duration: 10)).run(at: 3, voice: nil))
    }

    /// Jede Fundstelle des Beispiels trifft ein Stück ihrer Stimme.
    func testEveryDemoMarkLightsItsSpeaker() {
        let talk = Band.make(segments: DemoData.appointment(), duration: 1_122, gaps: [Gap(kind: .interruption, start: 768, missing: 120)])
        let layout = BandLayout(talk)
        for time in talk.marks {
            XCTAssertEqual(layout.run(at: time, voice: talk.voice(at: time)).map { layout.runs[$0].voice }, talk.voice(at: time), "\(time)")
        }
    }

    func testLegendNamesEveryoneOnce() {
        let segments = ["Dr. Brandt", Speaker.me, "Dr. Brandt", nil, "Frau Köhler"].enumerated().map {
            Segment(start: Double($0.offset), end: Double($0.offset + 1), text: "a", speaker: $0.element)
        }
        XCTAssertEqual(Band.people(in: segments), [Band.Person(name: "Dr. Brandt", voice: .first), Band.Person(name: Speaker.me, voice: .me),
                                                   Band.Person(name: "Frau Köhler", voice: .third)])
    }

    func testManyParagraphsStayCalmAndInside() {
        let spans = turns(400, first: 9, second: 9)
        let runs = BandLayout(band(spans, duration: 4_000)).runs
        XCTAssertFalse(runs.isEmpty)
        XCTAssertTrue(runs.allSatisfy { $0.from >= 0 && $0.to <= BandLayout.fullFields && $0.to - $0.from >= 2 })
        XCTAssertTrue(zip(runs, runs.dropFirst()).allSatisfy { $0.to <= $1.from })
        XCTAssertEqual(Set(runs.map(\.voice)), [.first, .me])
    }

    func testEmptyBandIsHarmless() {
        let layout = BandLayout(band([], duration: 0))
        XCTAssertTrue(layout.runs.isEmpty)
        XCTAssertEqual(layout.position(of: 5), 0)
        XCTAssertEqual(layout.time(at: 0.5), 0)
    }

    func testShortBandStaysInsideAtEveryWidth() {
        let talk = band(turns(40, first: 9, second: 9), duration: 400, holes: [Band.Hole(start: 200, end: 200)])
        for width in [1.0, 8, 30, 90, 300] {
            let layout = BandLayout.short(talk, width: width)
            XCTAssertEqual(layout.fields, max(1, Int((width / 4).rounded())))
            XCTAssertEqual(layout.runs.first?.from, 0, "\(width)")
            XCTAssertEqual(layout.runs.last?.to, layout.fields, "\(width)")
            XCTAssertTrue(zip(layout.runs, layout.runs.dropFirst()).allSatisfy { $0.to <= $1.from })
        }
        XCTAssertTrue(BandLayout.short(band([], duration: 10), width: 20).runs.isEmpty)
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
        XCTAssertEqual(SummaryLine.times(of: "• Morgens ein Glas Wasser trinken\n• Eisenwert im Januar\nEisenwert im Januar kontrollieren", in: segments),
                       [9, 30], "Marken im Abspieler: der Zeit nach, jede einmal")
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
