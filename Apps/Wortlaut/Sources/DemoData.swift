import Foundation
import PhotoCore
import SwiftData

/// Beispiel-Gespräche nur für automatische Bildschirmfotos (`-seedDemo YES`). Ohne Ton; Texte aus Localizable.strings.
enum DemoData {
    /// Die vollen Beispiele setzen das Abo voraus (mehr als drei Gespräche je Woche, Zusammenfassung).
    static var showsPlus: Bool {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") && defaults.integer(forKey: "demoCount") == 0
    }

    /// Legt Ordner und Gespräche an und gibt sie zurück, das neueste zuerst. `-demoFresh YES`: das neueste ist frisch
    /// aufgenommen (ohne Namen, ohne Ordner), `-demoNaming YES`: die ersten 5 Absätze haben schon Namen, `-demoGap YES`: mit
    /// einer Stelle ohne Text, `-demoBreak YES`: mit einer Unterbrechung ohne Ton, `-demoCount 2`: nur die ersten zwei, `-demoShort YES`: das neueste dauert nur gut eine Minute,
    /// `-demoSummary open|none|done|missing|long|one|noPlace`: Zustände der Zusammenfassung (`setSummary`).
    @MainActor
    @discardableResult
    static func seed(into context: ModelContext, now: Date = AppClock.now) -> [Conversation] {
        let health = Folder(name: T("folder.health"), colorIndex: 1)
        let school = Folder(name: T("folder.school"), colorIndex: 2)
        let work = Folder(name: T("folder.work"), colorIndex: 0)
        let study = Folder(name: T("folder.study"), colorIndex: 4)
        for folder in [health, school, work, study] { context.insert(folder) }

        let calendar = TextLanguage.calendar
        func day(_ ago: Int, _ hour: Int, _ minute: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -ago, to: now) ?? now
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }
        let team = lines("demo.2"), parents = lines("demo.4"), lecture = lines("demo.3")
        let guest = lecture.last?.speaker, meeting = spoken(team, marked: 0, length: 164)
        let items: [(title: String, date: Date, duration: Double, folder: Folder, segments: [Segment])] = [
            (T("demo.1.title"), day(0, 8, 10), appointmentLength, health, appointment()),
            (T("demo.3.title"), day(1, 14, 15), 4865, study, talk(lecture, at: [0, 7, 17, 29], marked: 1, length: 4865, isLecture: true, seed: 2)),
            (T("demo.4.title"), day(1, 11, 0), 1450, school, talk(parents, at: [0, 712, 723], marked: 0, length: 1450, seed: 3)),
            // Drei Personen: Eine dritte Stimme bekommt den zweiten Ton.
            (T("demo.2.title"), day(3, 8, 30), (meeting.last?.end ?? 0) + 2, work, meeting),
            (T("demo.2.title"), day(7, 8, 30), 1985, work, talk(Array(team.dropFirst().prefix(2)), at: [0, 6], length: 1985, guest: guest, seed: 5)),
            (T("demo.3.title"), day(8, 14, 15), 4210, study, talk(lecture, at: [0, 7, 17, 29], length: 4210, isLecture: true, seed: 6))
        ]
        let defaults = UserDefaults.standard
        let count = defaults.integer(forKey: "demoCount")
        var result: [Conversation] = []
        for item in items.prefix(count > 0 ? count : items.count) {
            let conversation = Conversation(title: item.title, createdAt: item.date, duration: item.duration, segments: item.segments,
                                            languageCode: Recorder.preferredLanguage, folder: item.folder)
            context.insert(conversation)
            result.append(conversation)
        }
        if let first = result.first { prepare(first) }
        try? context.save()
        return result
    }

    /// Das Arztgespräch: Zusammenfassung und die Zustände für einzelne Fotos.
    @MainActor
    private static func prepare(_ first: Conversation) {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "demoBreak") { first.gaps = [Gap(kind: .interruption, start: 298, missing: 120)] }
        first.summary = T("demo.1.summary")
        first.doneTasks = SummaryLine.parse(first.summary ?? "").last(where: \.isTask).map { [$0.text] } ?? []
        if defaults.bool(forKey: "demoFresh") {
            first.segments = first.segments.map { var plain = $0; plain.speaker = nil; return plain }
            first.folder = nil
            first.summary = nil
        }
        if defaults.bool(forKey: "demoNaming") {
            first.segments = first.segments.enumerated().map { index, segment in
                var plain = segment
                if index >= 5 { plain.speaker = nil }
                return plain
            }
        }
        // Eine ganz kurze Aufnahme: nur die ersten sechs Absätze.
        if defaults.bool(forKey: "demoShort") {
            first.segments = Array(first.segments.prefix(6))
            first.duration = first.segments.last?.end ?? first.duration
        }
        if let state = defaults.string(forKey: "demoSummary") { setSummary(state, of: first) }
        if defaults.bool(forKey: "demoGap") {
            let segments = first.segments
            guard segments.count > 8 else { return }
            let from = segments[4].start, to = segments[6].start - 1
            first.segments = segments.filter { $0.start < from || $0.start > to }
            first.gaps = [Gap(kind: .text, start: from, end: to)] + first.gaps
        }
    }

    /// `open`: nichts erledigt, `none`: keine Aufgabe, `done`: alles erledigt, `missing`: keine Zusammenfassung, `long`: Der Absatz zur Aufgabe ist
    /// sehr lang, `one`: nur eine Person, `noPlace`: Zur Aufgabe passen zwei Absätze gleich gut.
    private static func setSummary(_ state: String, of first: Conversation) {
        let lines: [SummaryLine] = SummaryLine.parse(first.summary ?? "")
        var segments: [Segment] = first.segments
        switch state {
        case "open": first.doneTasks = []
        case "none":
            first.summary = lines.filter { !$0.isTask }.map { "• " + $0.text }.joined(separator: "\n")
            first.doneTasks = []
        case "done": first.doneTasks = lines.filter(\.isTask).map(\.text)
        case "missing":
            first.summary = nil
            first.doneTasks = []
        case "long" where segments.count > 30:
            // Nur, was Dr. Brandt von sich aus sagt: Antworten auf Fragen, die fehlen, klangen wie zwei Personen.
            segments[26].text = [20, 22, 26, 32].map { segments[$0].text }.joined(separator: " ")
        case "one":
            let name: String? = segments.first?.speaker
            for index in segments.indices { segments[index].speaker = name }
        case "noPlace" where segments.count > 27: segments[27].text = segments[26].text
        default: break
        }
        if segments != first.segments { first.segments = segments }
        // Das Beispiel gehört genau zu diesem Text.
        first.isSummaryOutdated = nil
    }

    /// Belegter Speicher der Beispiele: so viel, wie ihre Dauer als Tondatei bräuchte.
    static func bytes(of conversations: [Conversation]) -> Int64 {
        Int64(conversations.reduce(0) { $0 + $1.duration } * 8_000)
    }

    /// Die geschriebenen Sätze eines Beispiels: Name und Text.
    static func lines(_ key: String) -> [(speaker: String?, text: String)] {
        T(key + ".lines").split(separator: "|").map { line in
            let parts = line.split(separator: "#", maxSplits: 1).map(String.init)
            return (speaker: parts.count == 2 ? parts[0] : nil, text: parts.last ?? "")
        }
    }

    /// Anfangszeiten der 33 Absätze des Arztgesprächs; jeder endet, wo der nächste beginnt.
    private static let appointmentTimes: [Double] = [0, 15, 21, 34, 45, 57, 67, 89, 96, 118, 126, 143, 152, 176, 184, 205, 214, 232, 246,
                                                     262, 271, 298, 306, 330, 338, 359, 366, 392, 401, 424, 434, 466, 476]
    static let appointmentLength: Double = 504

    /// Das Arztgespräch, vollständig geschrieben; markiert sind die Einnahme (02:06) und der nächste Termin (06:06).
    static func appointment() -> [Segment] {
        let written = lines("demo.1")
        guard written.count == appointmentTimes.count else { return [] }
        return written.enumerated().map { index, line in
            let next = index + 1 < appointmentTimes.count ? appointmentTimes[index + 1] : appointmentLength
            return Segment(start: appointmentTimes[index], end: next, text: line.text, speaker: line.speaker, marked: index == 10 || index == 26)
        }
    }

    /// Vier Gespräche einer Woche für die Bezahlseite ohne Zusammenfassung. Zwei Reihen in jedem Streifen: alle anderen und „Ich“.
    /// `day`: kurzer Wochentag, wo für den Titel kein Platz ist.
    static func week() -> [(day: String, title: String, band: Band)] {
        let team = lines("demo.2"), parents = lines("demo.4"), written = lines("demo.3")
        // In der Vorlesung fragt hier „Ich“ nach: Auch dieser Streifen hat zwei Stimmen, die sich abwechseln.
        let lecturer = written.first?.speaker
        let lecture: [(speaker: String?, text: String)] = written.map { (speaker: $0.speaker == lecturer ? $0.speaker : Speaker.me, text: $0.text) }
        let meeting = spoken(team, marked: 0, length: 164)
        let talks: [(title: String, segments: [Segment], length: Double)] = [
            (T("demo.1.title"), appointment(), appointmentLength),
            (T("demo.4.title"), talk(parents, at: [0, 712, 723], length: 1450, seed: 3), 1450),
            (T("demo.3.title"), talk(lecture, at: [0, 7, 17, 29], length: 1800, seed: 2), 1800),
            (T("demo.2.title"), meeting, (meeting.last?.end ?? 0) + 2)
        ]
        // Montag, Dienstag, Donnerstag, Freitag; die Liste beginnt mit Sonntag.
        var calendar: Calendar = TextLanguage.calendar
        calendar.locale = AppLanguageChoice.locale
        let names: [String] = calendar.shortStandaloneWeekdaySymbols
        let days: [Int] = [1, 2, 4, 5]
        return zip(days, talks).map { day, talk in
            let band = Band.make(segments: talk.segments, duration: talk.length).meAndOthers
            return (day: names.indices.contains(day) ? names[day] : "", title: talk.title, band: band)
        }
    }

    /// Erster Satz des Einstiegs: der erste Absatz ohne seine Begrüßung („Guten Morgen.“).
    static var openingLine: (speaker: String, text: String)? {
        guard let first = lines("demo.1").first, let speaker = first.speaker else { return nil }
        guard let greeting = first.text.range(of: ". ") else { return (speaker, first.text) }
        return (speaker, String(first.text[greeting.upperBound...]))
    }

    /// Eine kurze ganze Frage aus demselben Gespräch (dritter Absatz, letzter Satz): für große Schrift und kleine Karten, wo der erste
    /// Satz abgeschnitten würde.
    static var openingQuestion: (speaker: String, text: String)? {
        let written = lines("demo.1")
        guard written.count > 2, let speaker = written[2].speaker else { return nil }
        let text = written[2].text
        guard let before = text.range(of: ". ", options: .backwards) else { return (speaker, text) }
        return (speaker, String(text[before.upperBound...]))
    }
    /// Mitte dieses Absatzes im Beispielstreifen (`ConversationBand.sample`).
    static let openingQuestionTime: Double = 27

    /// Ein vollständig geschriebenes Gespräch: Jeder Absatz dauert so lange, wie sein Anteil am Text ist. In jeder Sprache gleich
    /// lang (`length`), sonst stünden für dasselbe Gespräch einmal 3 und einmal 2 Minuten da.
    private static func spoken(_ written: [(speaker: String?, text: String)], marked: Int, length: Double) -> [Segment] {
        let pause = 2.0
        let letters = written.reduce(0) { $0 + $1.text.count }
        let pauses = Double(max(0, written.count - 1)) * pause
        let perLetter = (length - pauses) / Double(max(1, letters))
        var time = 0.0
        return written.enumerated().map { index, line in
            let start = time, end = start + Double(line.text.count) * perLetter
            time = end + pause
            return Segment(start: start, end: end, text: line.text, speaker: line.speaker, marked: index == marked)
        }
    }

    /// Ein Gespräch mit einzelnen geschriebenen Sätzen zu festen Zeiten und kurzen Absätzen dazwischen, damit Länge und
    /// Redeanteile wie bei einem echten Gespräch wirken. Immer gleich (eigener Zufall mit fester Zahl).
    private static func talk(_ written: [(speaker: String?, text: String)], at times: [Double], marked: Int? = nil, length: Double,
                             isLecture: Bool = false, guest: String? = nil, seed: UInt64) -> [Segment] {
        var speakers: [String] = []
        let named: [String?] = written.map { $0.speaker } + [guest]
        for name in named.compactMap({ $0 }) where !speakers.contains(name) { speakers.append(name) }
        guard let host = speakers.first else { return [] }
        var random = Dice(seed: seed)
        var result: [Segment] = []
        var time = 0.0, turn = 0
        func fill(until end: Double) {
            while end - time > 6 {
                // Der eine spricht länger, die anderen antworten kurz.
                let answers = isLecture ? turn % 3 == 2 : turn % 2 == 1
                let others = speakers.dropFirst()
                let name = answers && !others.isEmpty ? others[others.startIndex + (turn / 2) % others.count] : host
                let wanted = answers ? random.next(18...70) : random.next(isLecture ? 120...480 : 40...150)
                let piece = min(wanted, end - time - 1)
                result.append(Segment(start: time, end: time + piece, text: filler(turn), speaker: name))
                time += piece + (random.next(0...10) > 8 ? random.next(12...40) : 1)
                turn += 1
            }
        }
        for (index, line) in written.enumerated() where index < times.count {
            fill(until: times[index])
            let next = index + 1 < times.count ? times[index + 1] : length
            let end = min(times[index] + Double(line.text.count) / 13, next - 0.4)
            result.append(Segment(start: times[index], end: end, text: line.text, speaker: line.speaker, marked: index == marked))
            time = end + 1
            // Auf „Ich“ antwortet der andere, nicht noch einmal „Ich“.
            if line.speaker != host, turn % 2 == 1 { turn += 1 }
        }
        fill(until: length - 8)
        return result
    }

    private static func filler(_ index: Int) -> String {
        let fillers = T("demo.fill").split(separator: "|").map(String.init)
        return fillers.isEmpty ? "" : fillers[index % fillers.count]
    }

    /// Kleiner fester Zufall: jedes Mal dieselben Beispiele.
    private struct Dice {
        private var state: UInt64
        init(seed: UInt64) { state = seed &* 0x9E37_79B9_7F4A_7C15 }

        mutating func next(_ range: ClosedRange<Double>) -> Double {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return range.lowerBound + Double(state % 1_000) / 999 * (range.upperBound - range.lowerBound)
        }
    }
}
