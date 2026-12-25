import Foundation
import SwiftData

/// Beispiel-Gespräche nur für automatische Bildschirmfotos (`-seedDemo YES`). Ohne Ton; Texte aus Localizable.strings.
enum DemoData {
    /// Die vollen Beispiele setzen das Abo voraus (mehr als drei Gespräche je Woche, Zusammenfassung).
    static var showsPlus: Bool {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") && defaults.integer(forKey: "demoCount") == 0
    }

    /// Legt Ordner und Gespräche an und gibt sie zurück, das neueste zuerst. `-demoFresh YES`: das neueste ist frisch
    /// aufgenommen (ohne Namen, ohne Ordner), `-demoNaming YES`: die ersten 18 Absätze haben schon Namen, `-demoGap YES`: mit
    /// einer Stelle ohne Text, `-demoCount 2`: nur die ersten zwei.
    @MainActor
    @discardableResult
    static func seed(into context: ModelContext, now: Date = AppClock.now) -> [Conversation] {
        let health = Folder(name: T("folder.health"), colorIndex: 1)
        let school = Folder(name: T("folder.school"), colorIndex: 2)
        let work = Folder(name: T("folder.work"), colorIndex: 0)
        let study = Folder(name: T("folder.study"), colorIndex: 4)
        for folder in [health, school, work, study] { context.insert(folder) }

        let calendar = Calendar.current
        func day(_ ago: Int, _ hour: Int, _ minute: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -ago, to: now) ?? now
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }
        let team = lines("demo.2"), parents = lines("demo.4"), lecture = lines("demo.3")
        let guest = lecture.last?.speaker
        let items: [(title: String, date: Date, duration: Double, folder: Folder, segments: [Segment])] = [
            (T("demo.1.title"), day(0, 8, 10), 1122, health, appointment()),
            (T("demo.3.title"), day(1, 14, 15), 4865, study, talk(lecture, at: [0, 7, 17, 29], marked: 1, length: 4865, isLecture: true, seed: 2)),
            (T("demo.4.title"), day(1, 11, 0), 1450, school, talk(parents, at: [0, 712, 723], marked: 2, length: 1450, seed: 3)),
            // Drei Personen: Eine dritte Stimme bekommt den zweiten Ton.
            (T("demo.2.title"), day(3, 8, 30), 2467, work, talk(team, at: [266, 275, 284, 1870], marked: 0, length: 2467, guest: guest, seed: 4)),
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

    /// Das Arztgespräch: Unterbrechung, Zusammenfassung und die Zustände für einzelne Fotos.
    @MainActor
    private static func prepare(_ first: Conversation) {
        let defaults = UserDefaults.standard
        first.gaps = [Gap(kind: .interruption, start: 768, missing: 120)]
        first.summary = T("demo.1.summary")
        first.doneTasks = SummaryLine.parse(first.summary ?? "").last.map { [$0.text] } ?? []
        if defaults.bool(forKey: "demoFresh") {
            first.segments = first.segments.map { var plain = $0; plain.speaker = nil; return plain }
            first.folder = nil
            first.summary = nil
        }
        if defaults.bool(forKey: "demoNaming") {
            first.segments = first.segments.enumerated().map { index, segment in
                var plain = segment
                if index >= 18 { plain.speaker = nil }
                return plain
            }
        }
        if defaults.bool(forKey: "demoGap") {
            let segments = first.segments
            guard segments.count > 8 else { return }
            let from = segments[4].start, to = segments[6].start - 1
            first.segments = segments.filter { $0.start < from || $0.start > to }
            first.gaps = [Gap(kind: .text, start: from, end: to)] + first.gaps
        }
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

    /// Anfangszeiten der 20 geschriebenen Sätze des Arztgesprächs.
    private static let appointmentTimes: [Double] = [0, 9, 15, 22, 30, 34, 372, 422, 428, 439, 451, 463, 469, 475, 753, 758, 761, 768, 773, 776]

    /// Das Arztgespräch mit 48 Absätzen; markiert sind 00:15 und 07:08.
    static func appointment() -> [Segment] {
        let written = lines("demo.1")
        // So viele kurze Absätze liegen hinter dem jeweiligen Satz.
        let between = [5: 12, 6: 2, 13: 8, 19: 6]
        guard written.count == appointmentTimes.count, let doctor = written[0].speaker, let me = written[1].speaker else { return [] }
        var random = Dice(seed: 1)
        var result: [Segment] = []
        for (index, line) in written.enumerated() {
            let start = appointmentTimes[index]
            let next = index + 1 < appointmentTimes.count ? appointmentTimes[index + 1] : 1122
            let end = min(start + Double(line.text.count) / 13, next - 0.4)
            result.append(Segment(start: start, end: end, text: line.text, speaker: line.speaker, marked: index == 2 || index == 8))
            guard let count = between[index] else { continue }
            // Ärztin länger, Antwort kürzer, zusammen genau bis zum nächsten Satz.
            var speaker = line.speaker == me ? doctor : me
            var weights: [(String, Double)] = []
            for _ in 0..<count {
                weights.append((speaker, speaker == doctor ? random.next(1.6...3.4) : random.next(0.7...1.7)))
                speaker = speaker == me ? doctor : me
            }
            let room = next - end - 1, total = weights.reduce(0) { $0 + $1.1 }
            var time = end + 0.6
            for (name, weight) in weights {
                let length = room * weight / total
                result.append(Segment(start: time, end: time + length - 0.6, text: filler(result.count), speaker: name))
                time += length
            }
        }
        return result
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
