import XCTest
@testable import Formwerk

/// Gesendet wird nur, wenn der ganze Kopf sicher und mit Rand verdeckt ist (N1). Gerechnet mit einer gezeichneten Person,
/// deren Kopf bekannt ist: Scheitel bis Kinn 13 % der Körperhöhe.
final class HeadRuleTests: XCTestCase {
    private typealias Joint = BodyMarks.Joint
    private let aspect = 0.75

    /// Eine Person im Bild. Alle Maße in Bildhöhen.
    private struct Person {
        var top = 0.08
        var height = 0.84
        var x = 0.375
        /// Schulterbreite und Lage der Kopfpunkte: von vorn, von der Seite, von hinten.
        var isSide = false
        var isBack = false
        var confidence = 0.8

        /// Der wahre Kopf samt Haaren in Bildhöhen.
        var head: CGRect { CGRect(x: x - height * 0.055, y: top, width: height * 0.11, height: height * 0.13) }

        func marks(aspect: Double) -> [Joint: BodyMarks.Mark] {
            func mark(_ dx: Double, _ y: Double, _ sure: Double? = nil) -> BodyMarks.Mark {
                BodyMarks.Mark(x: (x + dx * height) / aspect, y: top + y * height, confidence: sure ?? confidence)
            }
            // Von vorn steht die linke Schulter rechts im Bild, von hinten links.
            let side = isBack ? -1.0 : 1.0
            let shoulder = isSide ? 0.015 : 0.1
            var result: [Joint: BodyMarks.Mark] = [
                .neck: mark(0, 0.18), .leftShoulder: mark(side * shoulder, 0.18), .rightShoulder: mark(-side * shoulder, 0.18, isSide ? 0.35 : nil),
                .leftWrist: mark(side * 0.15, 0.48), .rightWrist: mark(-side * 0.15, 0.48),
                .leftAnkle: mark(side * 0.04, 0.95), .rightAnkle: mark(-side * 0.04, 0.95)
            ]
            if isBack {
                result[.leftEar] = mark(-0.04, 0.07)
                result[.rightEar] = mark(0.04, 0.07)
            } else if isSide {
                result[.nose] = mark(0.05, 0.075)
                result[.leftEar] = mark(-0.005, 0.07)
            } else {
                result[.nose] = mark(0, 0.075)
                result[.leftEye] = mark(0.015, 0.06)
                result[.rightEye] = mark(-0.015, 0.06)
                result[.leftEar] = mark(0.04, 0.07)
                result[.rightEar] = mark(-0.04, 0.07)
            }
            return result
        }

        func face(aspect: Double) -> CGRect {
            CGRect(x: (x - height * 0.035) / aspect, y: top + height * 0.04, width: height * 0.07 / aspect, height: height * 0.085)
        }
    }

    private func line(_ person: Person) throws -> BodyOutline {
        try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(scale: person.height, center: person.x / aspect)))
    }

    /// Schneidet das Bild unterhalb von `cut` (Anteil der Körperhöhe) ab: Alles rechnet sich auf das kleinere Bild um.
    private func cropped(_ person: Person, at cut: Double, hasFace: Bool) throws -> HeadRule.Result {
        let share = person.top + person.height * cut
        var marks = person.marks(aspect: aspect)
        for (joint, mark) in marks {
            if mark.y > share { marks[joint] = nil } else { marks[joint] = BodyMarks.Mark(x: mark.x, y: mark.y / share, confidence: mark.confidence) }
        }
        var outline = try line(person)
        outline.points = outline.points.filter { Double($0.y) <= share }.map { CGPoint(x: $0.x / CGFloat(share), y: $0.y / CGFloat(share)) }
        outline.top /= share
        outline.bottom = min(outline.bottom / share, 1)
        let face = person.face(aspect: aspect)
        let smaller = CGRect(x: face.minX, y: face.minY / CGFloat(share), width: face.width, height: face.height / CGFloat(share))
        return HeadRule.check(faces: hasFace ? [smaller] : [], bodies: [BodyMarks(marks: marks)], people: 1, outline: outline, aspect: aspect / share)
    }

    private func check(_ person: Person, faces: [CGRect]? = nil, people: Int = 1, side: PhotoSide = .front, change: (inout [Joint: BodyMarks.Mark]) -> Void = { _ in }) throws -> HeadRule.Result {
        var marks = person.marks(aspect: aspect)
        change(&marks)
        let seen = faces ?? (person.isBack || person.isSide ? [] : [person.face(aspect: aspect)])
        return HeadRule.check(faces: seen, bodies: [BodyMarks(marks: marks)], people: people, outline: try line(person), aspect: aspect, side: side)
    }

    /// Der ganze Kopf liegt mit Rand unter der Fläche, der Rumpf ab der Brust bleibt frei.
    private func assertHeadIsCovered(_ result: HeadRule.Result, _ person: Person, line: UInt = #line) {
        guard case .covered(let area) = result else {
            XCTFail("nicht verdeckt: \(result)", line: line)
            return
        }
        let head = person.head
        let margin = person.height * 0.01
        XCTAssertLessThan(Double(area.minX) * aspect, Double(head.minX) - margin, line: line)
        XCTAssertGreaterThan(Double(area.maxX) * aspect, Double(head.maxX) + margin, line: line)
        XCTAssertLessThan(Double(area.minY), Double(head.minY) - margin, line: line)
        XCTAssertGreaterThan(Double(area.maxY), Double(head.maxY) + margin, line: line)
        XCTAssertLessThan(Double(area.maxY), person.top + person.height * 0.24, line: line)
    }

    func testWholeBodyFromTheFront() throws {
        for person in [Person(), Person(top: 0.2, height: 0.6), Person(top: 0.03, height: 0.94), Person(x: 0.3)] {
            assertHeadIsCovered(try check(person), person)
        }
    }

    func testSideAndBackWithoutAFace() throws {
        let side = Person(isSide: true), back = Person(isBack: true)
        assertHeadIsCovered(try check(side), side)
        assertHeadIsCovered(try check(back), back)
    }

    /// Lange offene Haare von hinten: keine Ohren, dafür Hals und beide Schultern sicher (R2). Verdeckt wird alles über dem Hals.
    func testBackWithLongHairIsCoveredDownToTheNeck() throws {
        for person in [Person(isBack: true), Person(top: 0.2, height: 0.6, isBack: true)] {
            for ears in [[Joint.leftEar], [.leftEar, .rightEar]] {
                let result = try check(person, side: .back) { marks in for ear in ears { marks[ear] = nil } }
                assertHeadIsCovered(result, person)
                guard case .covered(let area) = result else { return }
                XCTAssertEqual(area.minX, 0)
                XCTAssertEqual(area.minY, 0)
                XCTAssertEqual(area.width, 1)
            }
        }
        // Hals zu hoch geschätzt: Die Körperhöhe hält dagegen.
        let person = Person(isBack: true)
        assertHeadIsCovered(try check(person, side: .back) { marks in
            marks[.leftEar] = nil
            marks[.rightEar] = nil
            for joint in [Joint.neck, .leftShoulder, .rightShoulder] { marks[joint]?.y -= 0.04 * person.height }
        }, person)
    }

    /// Dieser Weg gilt nur von hinten und nur, wenn alles andere sicher ist.
    func testBackWithoutEarsStaysStrict() throws {
        let person = Person(isBack: true)
        func refused(_ side: PhotoSide = .back, faces: [CGRect] = [], people: Int = 1, _ change: (inout [Joint: BodyMarks.Mark]) -> Void) throws -> HeadProblem? {
            let result = try check(person, faces: faces, people: people, side: side) { marks in
                marks[.leftEar] = nil
                marks[.rightEar] = nil
                change(&marks)
            }
            guard case .refused(let problem) = result else { return nil }
            return problem
        }
        XCTAssertEqual(try refused { $0[.neck] = nil }, .unsure)
        XCTAssertEqual(try refused { $0[.neck]?.confidence = 0.4 }, .unsure)
        XCTAssertEqual(try refused { $0[.leftShoulder] = nil }, .unsure)
        // Auch ein unsicherer Punkt im Gesicht zählt: Dann ist es kein Foto von hinten.
        XCTAssertEqual(try refused { $0[.nose] = BodyMarks.Mark(x: 0.5, y: 0.15, confidence: 0.35) }, .unsure)
        // Linke Schulter rechts im Bild: von vorn, das Gesicht ist nur nicht erkannt.
        XCTAssertEqual(try refused { marks in (marks[.leftShoulder], marks[.rightShoulder]) = (marks[.rightShoulder], marks[.leftShoulder]) }, .unsure)
        XCTAssertEqual(try refused(.front) { _ in }, .unsure)
        XCTAssertEqual(try refused(.side) { _ in }, .unsure)
        XCTAssertEqual(try refused { $0[.leftAnkle] = nil; $0[.rightAnkle] = nil }, .cropped)
        XCTAssertEqual(try refused(people: 2) { _ in }, .several)
        // Gebeugt: Der Hals liegt ganz oben oder weit unten.
        XCTAssertEqual(try refused { $0[.neck]?.y = person.top + 0.04 }, .turned)
        XCTAssertEqual(try refused { $0[.neck]?.y = person.top + 0.4 * person.height }, .turned)
        for depth in [0.04, 0.4] {
            XCTAssertEqual(try refused { marks in
                for joint in [Joint.neck, .leftShoulder, .rightShoulder] { marks[joint]?.y = person.top + depth * person.height }
            }, .turned)
        }
    }

    /// Von der Seite hält keine Schulterbreite dagegen, wenn der Hals zu hoch geschätzt ist (R5).
    func testNeckTooHighFromTheSideStillCoversTheHead() throws {
        for person in [Person(isSide: true), Person(top: 0.2, height: 0.6, isSide: true)] { for error in [0.04, 0.055] {
            // Beim größeren Fehler sitzen auch Nase und Ohr etwas zu hoch: Das Kinn bleibt trotzdem verdeckt.
            let result = try check(person, side: .side) { marks in
                for joint in [Joint.neck, .leftShoulder, .rightShoulder] { marks[joint]?.y -= error * person.height }
                if error > 0.05 { for joint in [Joint.nose, .leftEar] { marks[joint]?.y -= 0.02 * person.height } }
            }
            guard case .covered(let area) = result else { return XCTFail("nicht verdeckt: \(result)") }
            XCTAssertLessThan(Double(area.minX) * aspect, Double(person.head.minX))
            XCTAssertGreaterThan(Double(area.maxX) * aspect, Double(person.head.maxX))
            XCTAssertLessThan(Double(area.minY), Double(person.head.minY))
            XCTAssertGreaterThan(Double(area.maxY), Double(person.head.maxY))
        } }
    }

    /// Der Rat passt zum Foto: Von hinten hilft nicht mehr Licht.
    func testAdviceFitsThePhoto() throws {
        XCTAssertEqual(Set(PhotoSide.allCases.map { HeadProblem.unsure.advice(for: $0) }).count, 3)
        XCTAssertEqual(HeadProblem.unsure.advice(for: .back), T("face.unsure.back"))
        for side in PhotoSide.allCases { XCTAssertEqual(HeadProblem.cropped.advice(for: side), HeadProblem.cropped.text) }
        // Hochkant und im Stehen, nur der Kopf ist vorgeschoben: Dann liegt das Bild nicht quer.
        XCTAssertEqual(try check(Person(isSide: true), side: .side) { marks in
            for joint in [Joint.nose, .leftEar] { marks[joint]?.x += 0.075 }
        }, .refused(.leaning))
    }

    /// Knie, Oberschenkel, Hüfte, Brust: Bisher war der Kopf hier nur zu 80, 66 und 53 % verdeckt.
    func testCroppedPhotosAreNeverSent() throws {
        for cut in [0.75, 0.62, 0.5, 0.32] {
            for hasFace in [true, false] {
                XCTAssertEqual(try cropped(Person(), at: cut, hasFace: hasFace), .refused(.cropped), "\(cut)")
            }
        }
        // Füße hinter einem Sofa: Das Bild ist nicht angeschnitten, der Mensch schon.
        XCTAssertEqual(try check(Person()) { $0[.leftAnkle] = nil; $0[.rightAnkle] = nil }, .refused(.cropped))
        // Kopf am oberen Rand.
        var line = try line(Person())
        line.top = 0
        let person = Person()
        XCTAssertEqual(HeadRule.check(faces: [person.face(aspect: aspect)], bodies: [BodyMarks(marks: person.marks(aspect: aspect))], people: 1,
                                      outline: line, aspect: aspect), .refused(.cropped))
    }

    func testUnsureMarksAreNotEnough() throws {
        let person = Person()
        let line = try line(person)
        // Nur eine Linie, nur ein Gesicht, nur Punkte ohne Linie: alles zu wenig.
        XCTAssertEqual(HeadRule.check(faces: [], bodies: [], people: 0, outline: line, aspect: aspect), .refused(.unsure))
        XCTAssertEqual(HeadRule.check(faces: [person.face(aspect: aspect)], bodies: [], people: 1, outline: line, aspect: aspect), .refused(.unsure))
        XCTAssertEqual(HeadRule.check(faces: [], bodies: [BodyMarks(marks: person.marks(aspect: aspect))], people: 1, outline: nil, aspect: aspect), .refused(.unsure))
        XCTAssertEqual(try check(Person(confidence: 0.4)), .refused(.unsure))
        XCTAssertEqual(try check(person) { $0[.neck] = nil }, .refused(.unsure))
        XCTAssertEqual(try check(Person(isBack: true)) { $0[.leftEar] = nil }, .refused(.unsure))
    }

    func testMirrorAndHandsHideTheFace() throws {
        // iPhone vor dem Gesicht: Die Hand ist am Kopf.
        XCTAssertEqual(try check(Person(), faces: []) { $0[.rightWrist] = BodyMarks.Mark(x: 0.5, y: 0.17, confidence: 0.6) }, .refused(.hidden))
        XCTAssertEqual(try check(Person()) { $0[.leftWrist] = BodyMarks.Mark(x: 0.55, y: 0.13, confidence: 0.4) }, .refused(.hidden))
        // Hand nicht erkannt, aber von vorn und ohne Gesicht.
        XCTAssertEqual(try check(Person(), faces: []) { $0[.rightWrist] = nil }, .refused(.hidden))
    }

    func testOnlyOnePersonIsAllowed() throws {
        let person = Person(), other = Person(x: 0.6)
        let line = try line(person)
        let two = [BodyMarks(marks: person.marks(aspect: aspect)), BodyMarks(marks: other.marks(aspect: aspect))]
        XCTAssertEqual(HeadRule.check(faces: [person.face(aspect: aspect)], bodies: two, people: 2, outline: line, aspect: aspect), .refused(.several))
        XCTAssertEqual(try check(person, people: 2), .refused(.several))
        // Zweites Gesicht auf einem Poster, und ein fremdes Gesicht statt des eigenen.
        let poster = CGRect(x: 0.8, y: 0.3, width: 0.08, height: 0.06)
        XCTAssertEqual(try check(person, faces: [person.face(aspect: aspect), poster]), .refused(.several))
        XCTAssertEqual(try check(person, faces: [poster]), .refused(.several))
        XCTAssertEqual(try check(Person(isBack: true), faces: [poster]), .refused(.several))
    }

    /// Das Bild liegt quer: Der Kopf ist neben dem Hals statt darüber.
    func testSidewaysPictureIsRefused() throws {
        let person = Person()
        func turned(_ clockwise: Bool) throws -> HeadRule.Result {
            var marks = person.marks(aspect: aspect)
            for (joint, mark) in marks {
                marks[joint] = BodyMarks.Mark(x: clockwise ? 1 - mark.y : mark.y, y: clockwise ? mark.x : 1 - mark.x, confidence: mark.confidence)
            }
            return HeadRule.check(faces: [], bodies: [BodyMarks(marks: marks)], people: 1, outline: try line(person), aspect: 1 / aspect)
        }
        XCTAssertEqual(try turned(true), .refused(.turned))
        XCTAssertEqual(try turned(false), .refused(.turned))
        // Schräg im Bild: Der Kopf ist weiter neben dem Hals als darüber.
        XCTAssertEqual(try check(person) { marks in
            for joint in [Joint.nose, .leftEye, .rightEye, .leftEar, .rightEar] { marks[joint]?.x += 0.13 }
        }, .refused(.turned))
        // Auf dem Kopf stehend ebenso.
        let upsideDown = person.marks(aspect: aspect).mapValues { BodyMarks.Mark(x: 1 - $0.x, y: 1 - $0.y, confidence: $0.confidence) }
        XCTAssertEqual(HeadRule.check(faces: [], bodies: [BodyMarks(marks: upsideDown)], people: 1, outline: try line(person), aspect: aspect), .refused(.turned))
    }

    /// Hohe Frisur oder Mütze: Die Fläche wächst mit der Linie, nicht mit einem festen Maß.
    func testHairAboveTheHeadIsCoveredToo() throws {
        let person = Person(top: 0.2, height: 0.6)
        var line = try line(person)
        line.top = 0.1
        line.points += [CGPoint(x: 0.33, y: 0.1), CGPoint(x: 0.42, y: 0.1), CGPoint(x: 0.24, y: 0.24)]
        let result = HeadRule.check(faces: [person.face(aspect: aspect)], bodies: [BodyMarks(marks: person.marks(aspect: aspect))], people: 1, outline: line, aspect: aspect)
        guard case .covered(let area) = result else { return XCTFail("nicht verdeckt") }
        XCTAssertLessThan(Double(area.minY), 0.1)
        XCTAssertLessThan(Double(area.minX) * aspect, 0.24)
    }

    func testEveryReasonHasItsOwnText() {
        XCTAssertEqual(Set(HeadProblem.allCases.map(\.text)).count, HeadProblem.allCases.count)
    }
}
