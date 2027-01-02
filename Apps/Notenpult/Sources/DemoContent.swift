import PhotoCore
import UIKit

/// Beispielinhalt für den leeren Zustand und für Bildschirmfotos:
/// „Etüde in C“, eine eigene kleine Übung für NotaVolta (C-Dur, 4/4, Allegro ♩ = 120, 32 Takte, einstimmig, für jedes Instrument).
/// Abschnitte und Hinweise sind von Hand geschrieben (keine KI-Auswertung) und als „Beispiel“ gekennzeichnet.
enum DemoContent {
    static let insertedKey = "demo.exampleInserted"

    /// Notenblatt zum Beispiel (selbst gesetzt, siehe Resources/DemoPhotos/LIZENZEN.md).
    /// Der Titel steht darauf, darum hat Deutsch ein eigenes Foto.
    static var photo: UIImage? {
        Bundle.main.url(forResource: AppSprache.code == "de" ? "demo-scan-de" : "demo-scan", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos und Tests: dasselbe Blatt mit dem Schatten einer Hand (`shadow`), so verwackelt, dass die Notenzeilen
    /// nicht mehr zu erkennen sind (`blurred`), oder schief auf einem hellen Tisch (`tilted`): gut zu lesen, aber keine Zeile ist sicher.
    static func hardPhoto(_ kind: String) -> UIImage? {
        guard let photo else { return nil }
        let size = photo.size, format = UIGraphicsImageRendererFormat()
        format.scale = 1
        if kind == "tilted" {
            guard let page = SheetStraightener.straighten(photo)?.image else { return nil }
            return UIGraphicsImageRenderer(size: size, format: format).image { context in
                UIColor(red: 0.84, green: 0.82, blue: 0.80, alpha: 1).setFill()
                context.fill(CGRect(origin: .zero, size: size))
                let width: CGFloat = size.width * 0.8, height: CGFloat = width * page.size.height / page.size.width
                context.cgContext.translateBy(x: size.width / 2, y: size.height / 2)
                context.cgContext.rotate(by: 8 * .pi / 180)
                page.draw(in: CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
            }
        }
        if kind == "blurred" {
            let small = UIGraphicsImageRenderer(size: CGSize(width: size.width / 16, height: size.height / 16), format: format).image { _ in
                photo.draw(in: CGRect(x: 0, y: 0, width: size.width / 16, height: size.height / 16))
            }
            return UIGraphicsImageRenderer(size: size, format: format).image { _ in small.draw(in: CGRect(origin: .zero, size: size)) }
        }
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            photo.draw(in: CGRect(origin: .zero, size: size))
            let cg = context.cgContext
            cg.setFillColor(UIColor(white: 0, alpha: 0.38).cgColor)
            cg.move(to: CGPoint(x: size.width * 0.75, y: 0))
            cg.addLine(to: CGPoint(x: size.width, y: 0))
            cg.addLine(to: CGPoint(x: size.width, y: size.height))
            cg.addLine(to: CGPoint(x: size.width * 0.4, y: size.height))
            cg.closePath()
            cg.fillPath()
        }
    }
    #endif

    /// Wo die vier Abschnitte auf dem Foto stehen.
    private static let areas = [PhotoArea(pageIndex: 0, top: 0.105, bottom: 0.305), PhotoArea(pageIndex: 0, top: 0.320, bottom: 0.505),
                                PhotoArea(pageIndex: 0, top: 0.520, bottom: 0.705), PhotoArea(pageIndex: 0, top: 0.719, bottom: 0.905)]

    private struct Part {
        let from: Int, to: Int, label: String, difficulty: Int, start: Int, tip: String
    }

    static func etude(now: Date, practiced: Bool, calendar: Calendar = TextLanguage.calendar) -> Piece {
        let parts = [
            Part(from: 1, to: 8, label: T("demo.s1"), difficulty: 2, start: 72, tip: T("demo.s1.tip")),
            Part(from: 9, to: 16, label: T("demo.s2"), difficulty: 4, start: 64, tip: T("demo.s2.tip")),
            Part(from: 17, to: 24, label: T("demo.s3"), difficulty: 3, start: 68, tip: T("demo.s3.tip")),
            Part(from: 25, to: 32, label: T("demo.s5"), difficulty: 3, start: 68, tip: T("demo.s5.tip"))
        ]
        // Übe-Stand für Bildschirmfotos: Thema sauber, Läufe wackelig bei 76, Mittelteil wackelig, Schluss offen.
        let states: [SectionState] = practiced
            ? [
                SectionState(status: .clean, currentBpm: 120, againInRow: 0, cleanPasses: 12, lastPracticed: day(-2, now, calendar)),
                SectionState(status: .shaky, currentBpm: 76, againInRow: 0, cleanPasses: 3, lastPracticed: day(-1, now, calendar)),
                SectionState(status: .shaky, currentBpm: 88, againInRow: 0, cleanPasses: 5, lastPracticed: day(-1, now, calendar)),
                SectionState(currentBpm: 68)
            ]
            : parts.map { SectionState(currentBpm: $0.start) }
        let sections = zip(parts, states).enumerated().map { index, pair in
            PieceSection(fromBar: pair.0.from, toBar: pair.0.to, label: pair.0.label, difficulty: pair.0.difficulty,
                         startBpm: pair.0.start, tip: pair.0.tip, state: pair.1, area: areas.indices.contains(index) ? areas[index] : nil)
        }
        return Piece(
            title: T("demo.title"), composer: "", instrument: T("demo.instrument"), key: T("demo.key"),
            timeSignature: "4/4", tempoMarking: "Allegro ♩ = 120", printedBpm: 120, totalBars: 32, level: "elementary",
            sections: sections,
            hardSpots: [
                HardSpot(bar: 11, kind: "fast_run", what: T("demo.h1.what"), howToPractice: T("demo.h1.how")),
                HardSpot(bar: 17, kind: "rhythm", what: T("demo.h2.what"), howToPractice: T("demo.h2.how")),
                HardSpot(bar: 30, kind: "leap", what: T("demo.h3.what"), howToPractice: T("demo.h3.how"))
            ],
            targetBpm: 120,
            performanceDate: practiced ? day(41, now, calendar) : nil,
            firstStep: T("demo.first"),
            createdAt: day(practiced ? -9 : 0, now, calendar),
            isExample: true,
            isStraight: true
        )
    }

    /// Nur für Bildschirmfotos: ein zweites Stück ohne Foto, damit die Liste zeigt, wie sie im Alltag aussieht.
    static func second(now: Date) -> Piece {
        var piece = Piece.manual(title: T("demo.title2"), composer: "Christian Petzold", bars: 32, timeSignature: "3/4", target: 112, now: now)
        piece.sections[0].state = SectionState(status: .clean, currentBpm: 112, cleanPasses: 9)
        piece.sections[1].state = SectionState(status: .shaky, currentBpm: 92, cleanPasses: 4)
        return piece
    }

    /// Nur für Bildschirmfotos: das Beispiel in einem anderen Zustand (siehe `PieceStore.seedDemo`).
    static func change(_ piece: inout Piece, _ variant: String) {
        switch variant {
        case "many": piece.performanceDate = nil
        case "clean":
            for i in piece.sections.indices { piece.sections[i].state = SectionState(status: .clean, currentBpm: piece.targetBpm, cleanPasses: 9) }
        case "near":
            // Kurz vor dem Ziel: Über der Säule ist kein Platz mehr für die Note.
            piece.sections[1].state.currentBpm = piece.targetBpm - TempoLadder.step
        case "six", "sixClean":
            // Viele Abschnitte: Alle Säulen sind ganz zu sehen.
            piece.sections.append(PieceSection(fromBar: 33, toBar: 40, label: T("demo.s1"), difficulty: 3, startBpm: 60, tip: "", state: SectionState(status: .shaky, currentBpm: 96)))
            piece.sections.append(PieceSection(fromBar: 41, toBar: 48, label: T("demo.s2"), difficulty: 3, startBpm: 60, tip: "", state: SectionState(currentBpm: 60)))
            piece.totalBars = 48
            if variant == "sixClean" { change(&piece, "clean") }
        case "nine":
            // Mehr als sieben Abschnitte: Die Säulen rollen seitlich.
            change(&piece, "six")
            for part in 0..<3 {
                let from: Int = 49 + part * 8
                piece.sections.append(PieceSection(fromBar: from, toBar: from + 7, label: T("demo.s3"), difficulty: 3, startBpm: 60, tip: "", state: SectionState(currentBpm: 60)))
            }
            piece.totalBars = 72
        case "long":
            piece.title = "Präludium und Fuge Nr. 2 c-Moll BWV 847 aus dem Wohltemperierten Klavier"
        case "longSection":
            piece.sections[1].label = "Durchführung mit Überleitung"
            piece.sections[1].fromBar = 112
            piece.sections[1].toBar = 128
        case "hand":
            // Ein längerer Abschnitt aus einem Stück ohne Angabe zu Wiederholungen: Der Spieler blättert selbst.
            piece.mergeWithNext(piece.sections[1].id)
            piece.isStraight = nil
        case "bare":
            for i in piece.sections.indices {
                piece.sections[i].label = ""
                piece.sections[i].tip = ""
                piece.sections[i].area = nil
            }
            piece.hardSpots = []
        default: break
        }
    }

    /// Nur für Bildschirmfotos: zwei erzeugte Aufnahmen, damit der Vergleich etwas zu zeigen hat.
    static func takes(for piece: Piece, in folder: URL, now: Date, calendar: Calendar = TextLanguage.calendar) -> [Take] {
        guard piece.sections.count > 1 else { return [] }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let plan: [(day: Int, bpm: Int, seconds: Double)] = [(-1, 76, 14), (-4, 68, 16)]
        return plan.compactMap { entry in
            let name = "demo\(entry.bpm).wav"
            guard (try? DemoSound.wav(seconds: entry.seconds, bpm: entry.bpm).write(to: folder.appendingPathComponent(name))) != nil else { return nil }
            return Take(date: moment(entry.day, hour: 18, now, calendar), pieceID: piece.id, sectionID: piece.sections[1].id, bpm: entry.bpm,
                        fileName: name, seconds: entry.seconds, bars: [piece.sections[1].fromBar, piece.sections[1].toBar])
        }
    }

    /// Eine Woche Tagebuch zum Beispielstück, dazu eine Notiz vom Lehrer.
    static func sessions(for piece: Piece, now: Date, today: Bool = false, calendar: Calendar = TextLanguage.calendar) -> [PracticeSession] {
        let s = piece.sections
        guard s.count >= 3 else { return [] }
        let entries: [(Int, Int, Int, Int, String)] = [
            (-6, 20, 0, 100, ""),
            (-5, 15, 0, 112, ""),
            (-4, 25, 1, 68, T("demo.note1")),
            (-2, 30, 0, 120, ""),
            (-1, 20, 1, 76, ""),
            (-1, 10, 2, 88, T("demo.note2"))
        ]
        var result = entries.map { offset, minutes, index, bpm, note in
            PracticeSession(date: moment(offset, hour: 18, now, calendar), minutes: minutes, pieceID: piece.id,
                            pieceTitle: piece.displayTitle, sectionID: s[index].id, sectionLabel: s[index].title,
                            bpm: bpm, note: note)
        }
        if today {
            result.append(PracticeSession(date: now, minutes: 20, pieceID: piece.id, pieceTitle: piece.displayTitle, sectionID: s[1].id,
                                          sectionLabel: s[1].title, bpm: 76, note: ""))
        }
        result.append(PracticeSession(date: moment(-3, hour: 16, now, calendar), minutes: 0, pieceID: piece.id,
                                      pieceTitle: piece.displayTitle, sectionID: s[1].id, sectionLabel: s[1].title,
                                      bpm: 0, note: T("demo.teacher"), isTeacherNote: true))
        return result.sorted { $0.date > $1.date }
    }

    private static func day(_ offset: Int, _ now: Date, _ calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) ?? now
    }

    private static func moment(_ offset: Int, hour: Int, _ now: Date, _ calendar: Calendar) -> Date {
        calendar.date(byAdding: .hour, value: hour, to: day(offset, now, calendar)) ?? now
    }
}

/// Klänge als WAV-Datei: für das Beispiel Ton für Ton im Takt (8 kHz).
enum DemoSound {
    static func wav(seconds: Double, bpm: Int, rate: Int = 8000) -> Data {
        let frames = Int(seconds * Double(rate))
        let beat = 60.0 / Double(max(bpm, 1))
        let scale = [261.6, 293.7, 329.6, 349.2, 392.0, 440.0, 493.9, 523.3]
        let samples = (0..<frames).map { frame -> Int16 in
            let time = Double(frame) / Double(rate)
            let step = Int(time / beat)
            let within = time - Double(step) * beat
            let loud = 0.35 + 0.5 * Double((step * 5) % 7) / 7
            let value = sin(2 * Double.pi * scale[step % scale.count] * time) * exp(-within * 3) * loud
            return Int16(value * 30_000)
        }
        return file(samples, rate: rate)
    }

    /// WAV-Datei aus Abtastwerten (16 Bit, ein Kanal).
    static func file(_ samples: [Int16], rate: Int) -> Data {
        var pcm = Data(capacity: samples.count * 2)
        for sample in samples { append(sample, to: &pcm) }
        var out = Data("RIFF".utf8)
        append(UInt32(36 + pcm.count), to: &out)
        out.append(Data("WAVEfmt ".utf8))
        append(UInt32(16), to: &out)
        append(UInt16(1), to: &out)
        append(UInt16(1), to: &out)
        append(UInt32(rate), to: &out)
        append(UInt32(rate * 2), to: &out)
        append(UInt16(2), to: &out)
        append(UInt16(16), to: &out)
        out.append(Data("data".utf8))
        append(UInt32(pcm.count), to: &out)
        out.append(pcm)
        return out
    }

    private static func append<Number: FixedWidthInteger>(_ value: Number, to data: inout Data) {
        withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
}
