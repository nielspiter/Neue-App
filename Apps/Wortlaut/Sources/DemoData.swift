import Foundation
import SwiftData

/// Beispiel-Gespräche nur für automatische Bildschirmfotos (`-seedDemo YES`). Ohne Ton; Texte aus Localizable.strings.
enum DemoData {
    /// Welche Beispieldaten gewünscht sind; ändert sich das, werden sie neu angelegt. `-demoFresh YES`: das neueste Gespräch
    /// ist frisch aufgenommen (ohne Namen, ohne Ordner), `-demoGap YES`: mit Lücken, `-demoCount 2`: nur die ersten zwei.
    static func signature(_ language: String) -> String {
        let defaults = UserDefaults.standard
        return "\(language)-\(defaults.bool(forKey: "demoFresh"))-\(defaults.bool(forKey: "demoGap"))-\(defaults.integer(forKey: "demoCount"))"
    }

    /// Legt Ordner und Gespräche an und gibt das neueste Gespräch zurück.
    @MainActor
    @discardableResult
    static func seed(into context: ModelContext, now: Date = .now) -> Conversation? {
        let health = Folder(name: T("folder.health"), colorIndex: 1)
        let school = Folder(name: T("folder.school"), colorIndex: 2)
        let work = Folder(name: T("folder.work"), colorIndex: 0)
        let study = Folder(name: T("folder.study"), colorIndex: 4)
        for folder in [health, school, work, study] { context.insert(folder) }

        // Feste Uhrzeiten (heute 10:30/08:30, gestern 14:15/11:00, zwei ältere), damit Fotos zu jeder Tageszeit „Heute“ und „Gestern“ zeigen.
        let today = Calendar.current.startOfDay(for: now)
        func ago(hours: Double) -> Date { today.addingTimeInterval(hours * 3600) }
        let items: [(String, Double, Double, Folder, String)] = [
            (T("demo.1.title"), 10.5, 1122, health, "demo.1"),
            (T("demo.2.title"), 8.5, 2467, work, "demo.2"),
            (T("demo.3.title"), -9.75, 4865, study, "demo.3"),
            (T("demo.4.title"), -13, 1450, school, "demo.4"),
            (T("demo.3.title"), -57.75, 4210, study, "demo.3"),
            (T("demo.2.title"), -159.5, 1985, work, "demo.2")
        ]
        var newest: Conversation?
        let defaults = UserDefaults.standard
        let count = defaults.integer(forKey: "demoCount")
        for (number, item) in items.prefix(count > 0 ? count : items.count).enumerated() {
            let (title, hours, duration, folder, key) = item
            let conversation = Conversation(title: title, createdAt: ago(hours: hours), duration: duration,
                                            segments: segments(key: key, duration: duration, seed: UInt64(number + 1)),
                                            languageCode: Recorder.preferredLanguage, folder: folder)
            if key == "demo.1" { conversation.summary = T("demo.1.summary") }
            if number == 0, defaults.bool(forKey: "demoFresh") {
                conversation.segments = conversation.segments.map { var plain = $0; plain.speaker = nil; return plain }
                conversation.title = TitleSuggestion.make(from: conversation.segments, languageCode: conversation.languageCode, fallback: title)
                conversation.folder = nil
                conversation.summary = nil
            }
            if number == 0, defaults.bool(forKey: "demoGap") { addGaps(to: conversation) }
            context.insert(conversation)
            if newest == nil { newest = conversation }
        }
        try? context.save()
        return newest
    }

    /// Die geschriebenen Sätze eines Beispiels: Name und Text.
    static func lines(_ key: String) -> [(speaker: String?, text: String)] {
        T(key + ".lines").split(separator: "|").map { line in
            let parts = line.split(separator: "#", maxSplits: 1).map(String.init)
            return (speaker: parts.count == 2 ? parts[0] : nil, text: parts.last ?? "")
        }
    }

    /// Ein Anruf nach dem zweiten Satz und eine Stelle, an der die Erkennung ausgesetzt hat.
    private static func addGaps(to conversation: Conversation) {
        let segments = conversation.segments
        guard segments.count > 8 else { return }
        let from = segments[4].start, to = segments[7].start - 1
        conversation.segments = segments.filter { $0.start < from || $0.start > to }
        conversation.gaps = [Gap(kind: .interruption, start: segments[1].end, missing: 134), Gap(kind: .text, start: from, end: to)]
    }

    /// Zuerst die geschriebenen Sätze in Sprechtempo, danach kurze Füllwörter bis zum Ende, damit Länge und
    /// Redeanteile wie bei einem echten Gespräch wirken. Immer gleich (eigener Zufall mit fester Zahl).
    private static func segments(key: String, duration: Double, seed: UInt64) -> [Segment] {
        var random = seed &* 0x9E37_79B9_7F4A_7C15
        func next(_ range: ClosedRange<Double>) -> Double {
            random ^= random << 13
            random ^= random >> 7
            random ^= random << 17
            return range.lowerBound + Double(random % 1_000) / 999 * (range.upperBound - range.lowerBound)
        }
        var result: [Segment] = []
        var speakers: [String] = []
        var time = 0.0
        for (speaker, text) in lines(key) {
            if let speaker, !speakers.contains(speaker) { speakers.append(speaker) }
            let length = Double(text.count) / 13
            result.append(Segment(start: time, end: time + length, text: text, speaker: speaker,
                                  marked: key == "demo.1" && result.count == 2))
            time += length + next(0.8...2.5)
        }
        // Die Vorlesung: eine Stimme trägt vor, ab und zu eine Frage aus dem Saal.
        let isLecture = key == "demo.3"
        let fillers = T("demo.fill").split(separator: "|").map(String.init)
        var turn = 0
        while time < duration - 20 {
            // Der eine spricht länger, der andere antwortet kurz.
            let asks = isLecture ? turn % 3 == 2 : turn % 2 == 1
            let length = min(asks ? next(15...70) : next(isLecture ? 120...480 : 30...150), duration - time - 4)
            let speaker = speakers.isEmpty ? nil : speakers[asks ? 1 % speakers.count : 0]
            result.append(Segment(start: time, end: time + length, text: fillers[turn % fillers.count], speaker: speaker,
                                  marked: turn % 23 == 9))
            time += length + (next(0...10) > 8 ? next(12...40) : 1)
            turn += 1
        }
        return result
    }
}
