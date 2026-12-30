import XCTest
@testable import Wortlaut

/// Der Gesprächsstreifen: Stücke nach echter Zeit, Schnitte, lange Gespräche und die Spur der Aufnahme.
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

    /// Ein Streifen für alle Seiten: Start, Ordner, Suche, Abschrift und „Wer spricht?“ rechnen ihn aus denselben Absätzen.
    func testOneConversationLooksTheSameEverywhere() {
        let conversation = Conversation(title: "a", duration: DemoData.appointmentLength, segments: DemoData.appointment())
        conversation.gaps = [Gap(kind: .interruption, start: 298, missing: 120)]
        let band = BandCache.band(for: conversation)
        let whole = BandLayout(band)
        XCTAssertEqual(whole, BandLayout(Band.make(segments: conversation.segments, duration: DemoData.appointmentLength, gaps: conversation.gaps)))
        var picker = band
        picker.spans = Band.spans(of: conversation.segments)
        XCTAssertEqual(whole.pieces(of: band), BandLayout(picker).pieces(of: picker))
        XCTAssertEqual(whole.pieces(of: band).first?.voice, .first)
        XCTAssertEqual(whole.cuts.count, 1)
    }

    /// Je Absatz ein Stück, genau so lang, wie gesprochen wurde.
    func testPiecesFollowTheRealTimes() {
        let segments = DemoData.appointment()
        let band = Band.make(segments: segments, duration: DemoData.appointmentLength)
        let pieces = BandLayout(band).pieces(of: band)
        XCTAssertEqual(pieces.count, segments.count)
        for (piece, segment) in zip(pieces, segments) {
            XCTAssertEqual(piece.from * DemoData.appointmentLength, segment.start, accuracy: 0.01)
            XCTAssertEqual(piece.to * DemoData.appointmentLength, segment.end, accuracy: 0.01)
        }
    }

    /// Der Punkt in der Mitte eines Absatzes sitzt in einem Stück seiner Stimme, auch neben einem Schnitt.
    func testRingSitsInThePieceOfItsVoice() {
        let segments = DemoData.appointment()
        for gaps in [[], [Gap(kind: .interruption, start: 298, missing: 120)]] {
            let band = Band.make(segments: segments, duration: DemoData.appointmentLength, gaps: gaps)
            let layout = BandLayout(band)
            let pieces = layout.pieces(of: band)
            for span in band.spans {
                let place = layout.position(of: band.middle(at: span.start))
                XCTAssertTrue(pieces.contains { $0.voice == span.voice && $0.from < place && place < $0.to }, "\(span.start)")
            }
        }
    }

    /// Lange Gespräche: Nachbarn derselben Stimme verschmelzen, danach gelten die ruhigen Felder.
    func testLongConversationsStayReadable() {
        var same: [(Double, Double, Band.Voice)] = []
        for index in 0..<200 { same.append((Double(index) * 5, Double(index) * 5 + 5, index < 100 ? .first : .me)) }
        let calm = band(same, duration: 1_000)
        XCTAssertEqual(BandLayout(calm).pieces(of: calm).map(\.voice), [.first, .me])
        let quick = band(turns(400, first: 9, second: 9), duration: 4_000)
        let pieces = BandLayout(quick).pieces(of: quick)
        XCTAssertLessThanOrEqual(pieces.count, BandLayout.mostPieces)
        XCTAssertTrue(pieces.allSatisfy { $0.from >= 0 && $0.to <= 1 && $0.to > $0.from })
    }

    /// Hervorgehoben wird das Stück dessen, der an der Fundstelle spricht, nicht das des Nachbarn.
    func testHitLightsTheRightPiece() throws {
        let talk = band([(0, 300, .first), (300, 303, .me), (303, 600, .first)], duration: 600)
        let layout = BandLayout(talk)
        let pieces = layout.pieces(of: talk)
        XCTAssertEqual(layout.piece(at: 300, voice: .me, in: pieces), 1)
        XCTAssertEqual(layout.piece(at: 303, voice: .first, in: pieces), 2, "Der Absatz beginnt hinter dem Einwurf")
        XCTAssertEqual(layout.piece(at: 600, voice: .first, in: pieces), 2)
        XCTAssertNil(layout.piece(at: 3, voice: nil, in: []))
    }

    /// Jede Fundstelle des Beispiels trifft ein Stück ihrer Stimme.
    func testEveryDemoMarkLightsItsSpeaker() {
        let talk = Band.make(segments: DemoData.appointment(), duration: DemoData.appointmentLength, gaps: [Gap(kind: .interruption, start: 298, missing: 120)])
        let layout = BandLayout(talk)
        let pieces = layout.pieces(of: talk)
        for time in talk.marks {
            XCTAssertEqual(layout.piece(at: time, voice: talk.voice(at: time), in: pieces).map { pieces[$0].voice }, talk.voice(at: time), "\(time)")
        }
    }

    /// Die Legende nennt jede Farbe einmal, in der Folge der Reihen; weitere Personen stehen zusammen.
    func testLegendFollowsTheRows() {
        let doctor = Band.Person(name: "Dr. Brandt", voice: .first), me = Band.Person(name: Speaker.me, voice: .me)
        let third = Band.Person(name: "Frau Köhler", voice: .third), fourth = Band.Person(name: "Herr Lind", voice: .third)
        XCTAssertEqual(BandLegend.groups([me, doctor, third, fourth]).map(\.voice), [.first, .third, .me])
        XCTAssertEqual(BandLegend.groups([me, doctor, third, fourth])[1].names, "Frau Köhler, Herr Lind")
        XCTAssertEqual(BandLegend.spoken([doctor, me]), "Dr. Brandt, " + T("speaker.me"))
        XCTAssertTrue(BandLegend.groups([]).isEmpty)
    }

    /// Jede Stimme hat ihre eigene Reihe, „Ich“ immer die unterste.
    func testEveryVoiceHasItsOwnRow() {
        let two = BandRows(band([(0, 5, .first), (5, 9, .me)], duration: 9), lane: 14)
        XCTAssertEqual(two.voices, [.first, .me])
        XCTAssertEqual(two.height, 30)
        XCTAssertEqual(two.top(of: .me), 16)
        XCTAssertEqual(two.top(of: .unknown), 8, "Ohne Namen auf der Mittellinie")
        let three = BandRows(band([(0, 5, .first), (5, 9, .me), (9, 12, .third)], duration: 12), lane: 14)
        XCTAssertEqual(three.voices, [.first, .third, .me])
        XCTAssertEqual(three.height, 31, "Drei Reihen sind kaum höher als zwei")
        XCTAssertLessThan(three.top(of: .first), three.top(of: .third))
        XCTAssertLessThan(three.top(of: .third), three.top(of: .me))
        let lecture = BandRows(band([(0, 5, .first), (5, 9, .third)], duration: 9), lane: 14)
        XCTAssertEqual(lecture.voices, [.first, .third], "Ohne „Ich“ bleibt keine leere Reihe")
        XCTAssertEqual(BandRows(band([(0, 5, .unknown)], duration: 5), lane: 14).height, 30, "Beim Benennen springt nichts")
        XCTAssertEqual(BandRows(band([(0, 5, .first), (5, 9, .me), (9, 12, .third)], duration: 12), lane: 5).height, 19)
        let large = BandRows(band([(0, 5, .first), (5, 9, .me), (9, 12, .third)], duration: 12), lane: 20)
        XCTAssertEqual(large.lane, 14, "Über der Abschrift ist Platz für die Zeit im Stück")
        XCTAssertFalse(large.growsMarker)
        XCTAssertTrue(two.growsMarker && three.growsMarker)
    }

    /// Drei große Reihen sind gleich hoch: Auch das gehörte Stück bleibt in seiner.
    func testMarkerStaysInItsRowWithThreeVoices() throws {
        let talk = band([(0, 30, .first), (30, 60, .third), (60, 90, .me)], duration: 90)
        for time in [10.0, 45, 80] {
            let marker = try XCTUnwrap(ConversationBand.marker(at: time, in: talk, lane: 20, showsFlags: true, width: 281))
            XCTAssertEqual(marker.rect.height, 14)
            XCTAssertLessThanOrEqual(marker.radius * 2, 14)
        }
    }

    /// In der Miniatur verschmelzen kleine Nachbarn derselben Stimme, nie zwei verschiedene.
    func testMiniatureStaysCalm() {
        let small = [BandLayout.Piece(from: 0, to: 0.02, voice: .first), BandLayout.Piece(from: 0.04, to: 0.06, voice: .first),
                     BandLayout.Piece(from: 0.06, to: 0.08, voice: .third), BandLayout.Piece(from: 0.1, to: 0.3, voice: .third)]
        XCTAssertEqual(ConversationBand.calm(small, width: 282, isSmall: true).map(\.voice), [.first, .third])
        XCTAssertEqual(ConversationBand.calm(small, width: 282).count, 4)
    }

    /// Der Faden endet an der letzten Zeile oder in der Mitte des Kästchens.
    func testThreadEndsInTheBox() throws {
        let dot = CGPoint(x: 260, y: 7)
        let plain = try XCTUnwrap(ThreadPath.path(from: dot, turn: 46, to: 150).currentPoint)
        XCTAssertEqual(plain.x, 1.5, accuracy: 0.01)
        XCTAssertEqual(plain.y, 150, accuracy: 0.01)
        let boxed = ThreadPath.path(from: dot, turn: 46, to: 150, box: CGPoint(x: 22, y: 90))
        let end = try XCTUnwrap(boxed.currentPoint)
        XCTAssertEqual(end.x, 22, accuracy: 0.01)
        XCTAssertEqual(end.y, 90, accuracy: 0.01)
        XCTAssertEqual(boxed.boundingRect.maxY, 90, accuracy: 0.01, "Nichts läuft am Kästchen vorbei")
    }

    /// Unter dem ersten kurzen Absatz läuft der Faden gerade hinab, sonst beginnt er in der Mitte seines Absatzes.
    func testThreadHasNoKinkAtTheEdge() {
        let near = ThreadPath.start(5)
        let straight = ThreadPath.path(from: CGPoint(x: near, y: 13), turn: 30, to: 150)
        XCTAssertEqual(straight.boundingRect.width, 0, accuracy: 0.01)
        XCTAssertEqual(ThreadPath.start(120), 120, accuracy: 0.01)
    }

    /// In der Zusammenfassung zeichnet der Kopf den Anfang des Fadens, das Ende läuft genauso ins Kästchen.
    func testThreadTailEndsInTheBox() throws {
        let end = try XCTUnwrap(ThreadPath.tail(from: -2, to: 150, box: CGPoint(x: 22, y: 60)).currentPoint)
        XCTAssertEqual(end.x, 22, accuracy: 0.01)
        XCTAssertEqual(end.y, 60, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(ThreadPath.tail(from: 18, to: 150).currentPoint).y, 150, accuracy: 0.01)
    }

    /// Ohne Legende gibt es nur zwei Farben: alle anderen und „Ich“.
    func testListsShowOnlyMeAndOthers() {
        let talk = band([(0, 5, .first), (5, 9, .me), (9, 12, .third), (12, 14, .unknown)], duration: 14)
        XCTAssertEqual(talk.meAndOthers.spans.map(\.voice), [.first, .me, .first, .unknown])
        XCTAssertEqual(BandRows(talk.meAndOthers, lane: 5).voices, [.first, .me])
    }

    /// Die Griffe bleiben auch an kurzen Absätzen und an den Rändern greifbar und ganz im Bild.
    func testGripsStayInsideAndApart() {
        let layout = BandLayout(band([(0, 300, .unknown)], duration: 300))
        for range in [0.0...2.0, 150.0...150.0, 298.0...300.0, 40.0...220.0, 0.0...300.0] {
            let frame = BandGrips.frame(of: range, in: layout, width: 353)
            XCTAssertGreaterThanOrEqual(frame.lowerBound, 4)
            XCTAssertLessThanOrEqual(frame.upperBound, 349)
            XCTAssertGreaterThanOrEqual(frame.upperBound - frame.lowerBound, 23.9)
        }
    }

    /// Die Linien der Griffe stehen in den Lücken: Kein Nachbar ist angeschnitten, auch nicht bei kurzen Absätzen.
    func testGripLinesNeverCutANeighbour() {
        let talk = band([(0, 40, .unknown), (40, 48, .unknown), (48, 90, .unknown), (90, 300, .unknown)], duration: 300)
        let layout = BandLayout(talk)
        let pieces = layout.pieces(of: talk)
        let edges = BandGrips.edges(of: 40...48, in: layout, width: 353)
        XCTAssertGreaterThanOrEqual(edges.lowerBound, 353 * CGFloat(pieces[0].to) - 1.8, "Das Stück davor endet 1,8 vor seinem Ende")
        XCTAssertLessThan(edges.upperBound, 353 * CGFloat(pieces[2].from))
        XCTAssertGreaterThan(edges.upperBound, edges.lowerBound)
    }

    /// Die Lupe: Sie steht während eines Absatzes still, bleibt im Gespräch, und jede Stimme behält ihre Reihe.
    func testLensShowsTheHeardParagraph() throws {
        let spans = (0..<30).map { index -> (Double, Double, Band.Voice) in
            let voice: Band.Voice = index == 29 ? .third : index % 2 == 0 ? .first : .me
            return (Double(index) * 20, Double(index + 1) * 20, voice)
        }
        let talk = band(spans, duration: 600)
        let lens = try XCTUnwrap(talk.lens(at: 301))
        XCTAssertEqual(lens, try XCTUnwrap(talk.lens(at: 319)))
        XCTAssertEqual(lens.upperBound - lens.lowerBound, 140, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(talk.lens(at: 0)).lowerBound, 0)
        XCTAssertEqual(try XCTUnwrap(talk.lens(at: 600)).upperBound, 600, accuracy: 0.001)
        let part = talk.excerpt(lens)
        XCTAssertEqual(part.voice(at: 301 - lens.lowerBound), talk.voice(at: 301))
        XCTAssertEqual(BandRows(part, lane: 18), BandRows(talk, lane: 18))
        XCTAssertNil(band(Array(spans.prefix(5)), duration: 100).lens(at: 10), "Kurze Gespräche brauchen keine Lupe")
    }

    /// Schieber am Abspieler: Ort und Zeit sind Umkehrungen, der Knopf bleibt an beiden Enden im Bild.
    func testSeekLineReachesTheWholeConversation() {
        for time in [0.0, 12, 252, 504] {
            let x = SeekPlace.x(of: time, duration: 504, width: 260)
            XCTAssertTrue(x >= 0 && x + SeekPlace.knob <= 260)
            XCTAssertEqual(SeekPlace.time(at: x + SeekPlace.knob / 2, duration: 504, width: 260), time, accuracy: 0.001)
        }
        XCTAssertEqual(SeekPlace.time(at: -40, duration: 504, width: 260), 0)
        XCTAssertEqual(SeekPlace.time(at: 900, duration: 504, width: 260), 504)
        XCTAssertEqual(SeekPlace.x(of: 700, duration: 504, width: 260), 248)
        XCTAssertEqual(SeekPlace.x(of: 5, duration: 0, width: 260), 0)
    }

    /// Ein Stück, das zu schmal für den Punkt ist, trägt ihn über dem Streifen; ein Fähnchen dort ersetzt ihn.
    func testNarrowPieceCarriesItsDotAbove() throws {
        let marker = ConversationBand.Marker(index: 0, voice: .me, rect: CGRect(x: 100, y: 36, width: 3, height: 14), dot: CGPoint(x: 101.5, y: 43), radius: 0)
        let tip = try XCTUnwrap(ConversationBand.tip(of: marker, top: 20, width: 353, flags: [40, 200]))
        XCTAssertEqual(tip.midX, 101.5, accuracy: 0.01)
        XCTAssertTrue(tip.minY >= 0 && tip.maxY < 20, "Über dem Streifen: Kein Nachbar ist verdeckt")
        XCTAssertNil(ConversationBand.tip(of: marker, top: 20, width: 353, flags: [100]))
        XCTAssertNil(ConversationBand.tip(of: marker, top: 4, width: 353, flags: []), "Ohne Platz darüber")
        var wide = marker
        wide.radius = 4.7
        XCTAssertNil(ConversationBand.tip(of: wide, top: 20, width: 353, flags: []))
        var first = marker
        first.dot.x = 1
        XCTAssertEqual(try XCTUnwrap(ConversationBand.tip(of: first, top: 20, width: 353, flags: [])).minX, 0, accuracy: 0.01)
    }

    /// Ein sehr kurzer Absatz zwischen langen: Die Lupe rückt näher, bis sein Stück den Punkt fasst.
    func testLensMovesCloserForShortParagraphs() throws {
        var spans = (0..<20).map { index -> (Double, Double, Band.Voice) in (Double(index) * 100, Double(index + 1) * 100, .first) }
        spans[10] = (1000, 1005, .me)
        let lens = try XCTUnwrap(band(spans, duration: 2000).lens(at: 1002))
        XCTAssertGreaterThan(5 / (lens.upperBound - lens.lowerBound) * 353, 22)
    }

    /// Eine Unterbrechung bleibt im Ausschnitt an ihrer Stelle.
    func testExcerptKeepsCuts() {
        let talk = Band(spans: [Band.Span(start: 0, end: 100, voice: .first)], marks: [20], duration: 100, holes: [Band.Hole(start: 50, end: 50)])
        XCTAssertEqual(talk.excerpt(40...80).holes, [Band.Hole(start: 10, end: 10)])
        XCTAssertTrue(talk.excerpt(60...80).holes.isEmpty)
    }

    /// Der Ausschnitt behält die Fähnchen, die in ihm stehen, an ihrer Stelle.
    func testExcerptKeepsItsFlags() {
        let talk = Band(spans: [Band.Span(start: 0, end: 40, voice: .first), Band.Span(start: 40, end: 60, voice: .me),
                                Band.Span(start: 60, end: 100, voice: .first)], marks: [0, 40], duration: 100)
        XCTAssertEqual(talk.excerpt(30...80).marks, [20])
    }

    /// Das hervorgehobene Stück ist so breit wie sein Absatz: Es verdeckt und schneidet keinen anderen, und Punkt und Faden bleiben darin.
    func testMarkerCoversNoOtherPiece() throws {
        for gaps in [[], [Gap(kind: .interruption, start: 298, missing: 120)]] {
            let talk = Band.make(segments: DemoData.appointment(), duration: DemoData.appointmentLength, gaps: gaps)
            let layout = BandLayout(talk), rows = BandRows(talk, lane: 14)
            let pieces = ConversationBand.calm(layout.pieces(of: talk), width: 353)
            let rects = ConversationBand.rects(of: pieces, rows: rows, top: 20, width: 353, least: 2)
            for span in talk.spans {
                for time in [span.start, (span.start + span.end) / 2, span.end - 0.01] {
                    let marker = try XCTUnwrap(ConversationBand.marker(at: time, in: talk, layout: layout, pieces: pieces, rects: rects, width: 353))
                    XCTAssertEqual(marker.voice, span.voice, "\(time)")
                    XCTAssertEqual(marker.rect.minX, rects[marker.index].minX, accuracy: 0.001)
                    XCTAssertEqual(marker.rect.width, rects[marker.index].width, accuracy: 0.001)
                    for (index, rect) in rects.enumerated() where index != marker.index {
                        XCTAssertFalse(marker.rect.insetBy(dx: 0.1, dy: 0).intersects(rect), "\(time)")
                    }
                    XCTAssertGreaterThanOrEqual(marker.dot.x - marker.radius, marker.rect.minX)
                    XCTAssertLessThanOrEqual(marker.dot.x + marker.radius, marker.rect.maxX)
                }
            }
        }
    }

    /// Zwei Gespräche an einem Tag bekommen im Profil eine Uhrzeit dazu.
    func testBarsOfOneDayAreToldApart() {
        let day = Date(timeIntervalSince1970: 1_797_940_800)
        XCTAssertEqual(TalkBars.sharesDay([day.addingTimeInterval(-86_400 * 2), day, day.addingTimeInterval(60)]), [false, true, true])
    }

    /// „Unterbrochen 8:14“ steht über der Lücke und weicht Fähnchen aus; ohne Platz steht nichts da.
    func testCutLabelFindsRoomOrStaysAway() throws {
        XCTAssertEqual(try XCTUnwrap(CutLabels.place(at: 200, width: 100, total: 353, taken: [])), 150)
        XCTAssertEqual(try XCTUnwrap(CutLabels.place(at: 10, width: 100, total: 353, taken: [])), 0, "Nie über den Rand hinaus")
        let beside = try XCTUnwrap(CutLabels.place(at: 200, width: 100, total: 353, taken: [240...259]))
        XCTAssertLessThan(beside + 100, 240)
        XCTAssertNil(CutLabels.place(at: 200, width: 100, total: 353, taken: [150...250]))
        let between = try XCTUnwrap(CutLabels.place(at: 205, width: 145, total: 353, taken: [90...109, 262...281]), "Zwischen zwei Fähnchen ist Platz")
        XCTAssertTrue(between > 109 && between + 145 < 262)
        let cut = Band(spans: [Band.Span(start: 0, end: 100, voice: .first)], marks: [], duration: 100, holes: [Band.Hole(start: 50, end: 50)])
        XCTAssertEqual(try XCTUnwrap(CutLabels.middle(of: 50, in: BandLayout(cut))), 0.5, accuracy: 0.03)
        XCTAssertNil(CutLabels.middle(of: 50, in: BandLayout(band([(0, 100, .first)], duration: 100))))
    }

    func testCutLabelTellsKindAndTime() throws {
        let start = Date(timeIntervalSince1970: 1_797_940_800)
        let pause = Gap(kind: .pause, start: 60, missing: 120), call = Gap(kind: .interruption, start: 120, missing: 30)
        let gaps = [pause, call]
        XCTAssertEqual(GapText.label(pause, among: gaps, startedAt: start), T("gap.label.pause", DayText.time(start.addingTimeInterval(60))))
        XCTAssertEqual(GapText.label(call, among: gaps, startedAt: start), T("gap.label", DayText.time(start.addingTimeInterval(240))),
                       "Die Pause davor zählt mit")
        XCTAssertNil(GapText.label(Gap(kind: .text, start: 5, end: 9), among: gaps, startedAt: start))
    }

    /// „Markiert“: jede Stelle mit dem Satz davor und danach; nebeneinander liegende bilden eine Stelle.
    func testMarkedPassagesKeepTheirNeighbours() {
        let segments = (0..<12).map { Segment(start: Double($0), end: Double($0 + 1), text: "\($0)", marked: [0, 5, 6, 11].contains($0)) }
        XCTAssertEqual(MarkedPassage.list(segments).map { $0.segments.map(\.text) }, [["0", "1"], ["4", "5", "6", "7"], ["10", "11"]])
        XCTAssertTrue(MarkedPassage.list([]).isEmpty)
        XCTAssertTrue(MarkedPassage.list(segments.map { var plain = $0; plain.marked = false; return plain }).isEmpty)
    }

    /// Der Faden im Profil beginnt unter der Mitte des gewählten Balkens.
    func testThreadStartsUnderItsBar() {
        XCTAssertEqual(TalkBars.middle(of: 5, count: 6, in: 353), 353 - (353 - 40) / 12, accuracy: 0.01)
        XCTAssertLessThan(TalkBars.middle(of: 7, count: 8, in: 353), 353)
        XCTAssertLessThanOrEqual(TalkBars.most, 6, "Mehr Balken lassen den Tagen darunter keine 11 Punkt")
        XCTAssertEqual(TalkBars.middle(of: 0, count: 1, in: 353), TalkBars.middle(of: 0, count: 6, in: 353), "Wenige Balken werden nicht breiter")
    }

    /// Das Bild im Profil: Redezeit der anderen, die eigene und die ohne Namen.
    func testTalkShareAddsUpTheTimes() {
        let share = TalkShare(band([(0, 5, .first), (5, 9, .me), (9, 12, .third), (12, 14, .unknown)], duration: 14))
        XCTAssertEqual(share.others, 8, accuracy: 0.001)
        XCTAssertEqual(share.me, 4, accuracy: 0.001)
        XCTAssertEqual(share.unknown, 2, accuracy: 0.001)
    }

    /// Bei größter Schrift wird ein Text nur so weit kleiner, dass sein längstes Wort in eine Zeile passt.
    func testLongWordsShrinkInsteadOfBreaking() {
        XCTAssertEqual(WordFit.size(wanted: 53, measured: 300, width: 331), 53, "Kurze Wörter bleiben groß")
        let fitted = WordFit.size(wanted: 53, measured: 800, width: 331)
        XCTAssertLessThan(fitted, 53)
        XCTAssertLessThanOrEqual(fitted * 8, 331)
        XCTAssertEqual(WordFit.words("Dr.\u{00A0}Brandt kommt am Eltern-Abend\num acht"), ["Dr.\u{00A0}Brandt", "kommt", "am", "Eltern", "Abend", "um", "acht"])
        let word = "Eisentabletten"
        let size = WordFit.size(of: word, size: 27, weight: .regular, style: .title, isStyleSize: false, typeSize: .accessibility5, width: 331)
        let font = UIFont.systemFont(ofSize: size)
        XCTAssertLessThanOrEqual((word as NSString).size(withAttributes: [.font: font]).width, 331)
        XCTAssertGreaterThan(size, 40, "Die größte Stufe bleibt groß")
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

    /// Der Schreibpunkt steht fest; das Gesagte wandert nach links. Die Länge der Aufnahme verschiebt ihn nie.
    func testRecordingDotStaysWhereItIs() {
        for elapsed in [0.0, 30, 374, 7_200] {
            XCTAssertEqual(RecordingTrack.place(of: elapsed, elapsed: elapsed, window: 300, dot: 331), 331, accuracy: 0.001)
        }
        XCTAssertEqual(RecordingTrack.place(of: 0, elapsed: 300, window: 300, dot: 331), 0, accuracy: 0.001)
        XCTAssertLessThan(RecordingTrack.place(of: 0, elapsed: 374, window: 300, dot: 331), 0, "Älteres ist aus dem Bild gewandert")
        XCTAssertGreaterThan(RecordingTrack.place(of: 0, elapsed: 30, window: 300, dot: 331), 290, "Am Anfang ist die Spur kurz")
    }

    /// Wird der Satz zu lang, fällt vorn ein ganzes Stück weg; bis dahin steht er still.
    func testLiveSentenceMovesInSteps() {
        XCTAssertEqual(RecordView.tail("kurz", max: 34), "kurz")
        let words = (1...60).map { "wort\($0)" }.joined(separator: " ")
        for length in stride(from: 40, to: words.count, by: 1) {
            let shown = RecordView.tail(String(words.prefix(length)), max: 34)
            XCTAssertLessThanOrEqual(shown.count, 36, shown)
            XCTAssertTrue(shown.hasPrefix("… "), shown)
        }
        let first = RecordView.tail(String(words.prefix(60)), max: 34), second = RecordView.tail(String(words.prefix(63)), max: 34)
        XCTAssertTrue(second.hasPrefix(first), "\(first) / \(second)")
    }
}

/// Der Satz am Faden: der markierte, sonst der erste, der etwas sagt.
@MainActor
final class HighlightTests: XCTestCase {
    func testMarkedSentenceComesFirst() throws {
        var segments = [Segment(start: 0, end: 2, text: "Hallo."), Segment(start: 2, end: 10, text: "Die Blutwerte sind unauffällig.", speaker: "Dr. Brandt"),
                        Segment(start: 10, end: 20, text: "Nehmen Sie die Tabletten morgens.", speaker: "Dr. Brandt")]
        let plain = try XCTUnwrap(Highlight.make(from: segments))
        XCTAssertEqual(plain.text, "Die Blutwerte sind unauffällig.")
        XCTAssertFalse(plain.isMarked)
        segments[2].marked = true
        let marked = try XCTUnwrap(Highlight.make(from: segments))
        XCTAssertEqual(marked, Highlight(time: 15, speaker: "Dr. Brandt", text: "Nehmen Sie die Tabletten morgens.", isMarked: true))
        XCTAssertNil(Highlight.make(from: []))
    }

    func testLongParagraphsEndWithAWholeSentence() {
        let text = "Das ist der erste ganze Satz. Und hier kommt ein zweiter, der viel zu lang für den Platz auf der Startseite wäre."
        XCTAssertEqual(TranscriptSearch.sentences(text, limit: 60), "Das ist der erste ganze Satz.")
        XCTAssertEqual(TranscriptSearch.sentences("Kurz.", limit: 60), "Kurz.")
    }

    /// Ordner: der zuletzt benutzte zuerst, leere am Ende in ihrer Reihenfolge.
    func testFoldersFollowTheLatestConversation() {
        let dates: [String: Date] = ["Arbeit": Date(timeIntervalSince1970: 100), "Gesundheit": Date(timeIntervalSince1970: 300), "Studium": Date(timeIntervalSince1970: 200)]
        XCTAssertEqual(FoldersView.latestFirst(["Leer", "Arbeit", "Neu", "Gesundheit", "Studium"]) { dates[$0] },
                       ["Gesundheit", "Studium", "Arbeit", "Leer", "Neu"])
    }

    func testReadingPlaceIsTheParagraphBeforeAPause() {
        let segments = [Segment(start: 0, end: 5, text: "a"), Segment(start: 9, end: 12, text: "b")]
        XCTAssertEqual(TranscriptView.paragraph(at: 7, in: segments)?.text, "a")
        XCTAssertEqual(TranscriptView.paragraph(at: 9, in: segments)?.text, "b")
        XCTAssertNil(TranscriptView.paragraph(at: 0, in: []))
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
        XCTAssertEqual(SummaryLine.time(of: "Morgens ein Glas Wasser trinken", in: segments), 30)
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

    /// Nur Stücke mit neuem Namen gleiten in ihre Reihe; bei vielen läuft es von links nach rechts, und am Ende sind alle da.
    func testInkFlowsOnlyIntoNewlyNamedPieces() {
        let grey = [Band.Span(start: 0, end: 10, voice: .unknown), Band.Span(start: 10, end: 20, voice: .me), Band.Span(start: 20, end: 30, voice: .unknown)]
        let named = [Band.Span(start: 0, end: 10, voice: .first), Band.Span(start: 10, end: 20, voice: .me), Band.Span(start: 20, end: 30, voice: .first)]
        let band = Band(spans: named, marks: [], duration: 30)
        let layout = BandLayout(band)
        let pieces = layout.pieces(of: band)
        XCTAssertEqual(InkFlow.moving(pieces, layout: layout, before: grey), [0: .unknown, 2: .unknown])
        XCTAssertEqual(InkFlow.moving(pieces, layout: layout, before: named), [:])
        XCTAssertEqual(InkFlow.moving(pieces, layout: layout, before: []), [:])
        XCTAssertEqual(InkFlow.share(0.4, at: 0.7, first: 0.7, last: 0.7), 0.4, accuracy: 0.001, "Ein Stück allein wartet nicht")
        XCTAssertGreaterThan(InkFlow.share(0.5, at: 0, first: 0, last: 1), InkFlow.share(0.5, at: 1, first: 0, last: 1))
        for place in [0, 0.3, 1.0] {
            XCTAssertEqual(InkFlow.share(0, at: place, first: 0, last: 1), 0, accuracy: 0.001)
            XCTAssertEqual(InkFlow.share(1, at: place, first: 0, last: 1), 1, accuracy: 0.001)
        }
        XCTAssertLessThanOrEqual(InkFlow.many, 1)
    }

    /// Das Beispielgespräch ist in jeder Sprache vollständig und in der richtigen Reihenfolge.
    func testDemoConversationIsCompleteInEveryLanguage() {
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let segments = DemoData.appointment()
            XCTAssertEqual(segments.count, 33, code)
            XCTAssertEqual(segments.filter(\.marked).map(\.start), [126, 366], code)
            XCTAssertTrue(segments.allSatisfy { !$0.text.isEmpty && $0.end > $0.start }, code)
            XCTAssertTrue(zip(segments, segments.dropFirst()).allSatisfy { $0.end <= $1.start + 0.001 }, code)
            XCTAssertLessThanOrEqual(segments.last?.end ?? .infinity, DemoData.appointmentLength, code)
            let meeting = DemoData.lines("demo.2")
            XCTAssertEqual(meeting.count, 21, code)
            XCTAssertEqual(Set(meeting.compactMap(\.speaker)).count, 3, "\(code): drei Personen")
            XCTAssertTrue(zip(meeting, meeting.dropFirst()).allSatisfy { $0.speaker != $1.speaker }, code)
            // Jede Zeile der Zusammenfassung führt an genau eine Stelle; die Aufgaben an die beiden markierten.
            let lines = SummaryLine.parse(T("demo.1.summary"))
            XCTAssertEqual(lines.count, 6, code)
            for line in lines { XCTAssertNotNil(SummaryLine.time(of: line.text, in: segments), "\(code): \(line.text)") }
            XCTAssertEqual(lines.filter(\.isTask).map { SummaryLine.time(of: $0.text, in: segments) }, [366, 126], code)
            XCTAssertFalse(DemoData.openingLine?.text.isEmpty ?? true, code)
            // Große Schrift: eine kurze ganze Frage, an der Stelle im Streifen, an der die anderen sprechen.
            let question = DemoData.openingQuestion?.text ?? ""
            XCTAssertTrue(question.hasSuffix("?") && question.count < 60 && !question.contains(". "), "\(code): \(question)")
            XCTAssertEqual(ConversationBand.sample.voice(at: DemoData.openingQuestionTime), Band.Voice.first, code)
        }
    }
}
