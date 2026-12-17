import Foundation
import SwiftData

/// Beispiel-Gespräche nur für automatische Bildschirmfotos (`-seedDemo YES`). Ohne Ton; Texte aus Localizable.strings.
enum DemoData {
    /// Legt Ordner und Gespräche an und gibt das neueste Gespräch zurück.
    @MainActor
    @discardableResult
    static func seed(into context: ModelContext, now: Date = .now) -> Conversation? {
        let health = Folder(name: T("folder.health"), colorIndex: 1)
        let school = Folder(name: T("folder.school"), colorIndex: 2)
        let work = Folder(name: T("folder.work"), colorIndex: 0)
        let study = Folder(name: T("folder.study"), colorIndex: 4)
        for folder in [health, school, work, study] { context.insert(folder) }

        // Feste Uhrzeiten (heute 10:30/08:30, gestern 14:15/11:00), damit Fotos zu jeder Tageszeit „Heute“ und „Gestern“ zeigen.
        let today = Calendar.current.startOfDay(for: now)
        func ago(hours: Double) -> Date { today.addingTimeInterval(hours * 3600) }
        let items: [(String, Double, Double, Folder, String)] = [
            (T("demo.1.title"), 10.5, 1122, health, "demo.1"),
            (T("demo.2.title"), 8.5, 2467, work, "demo.2"),
            (T("demo.3.title"), -9.75, 4865, study, "demo.3"),
            (T("demo.4.title"), -13, 1450, school, "demo.4")
        ]
        var newest: Conversation?
        for (title, hours, duration, folder, key) in items {
            let lines = T(key + ".lines").split(separator: "|").map(String.init)
            var segments: [Segment] = []
            let step = duration / Double(max(lines.count, 1))
            for (index, line) in lines.enumerated() {
                let parts = line.split(separator: "#", maxSplits: 1).map(String.init)
                let speaker = parts.count == 2 ? parts[0] : nil
                let text = parts.count == 2 ? parts[1] : parts[0]
                segments.append(Segment(start: Double(index) * step, end: Double(index) * step + step * 0.9,
                                        text: text, speaker: speaker, marked: index == 2))
            }
            let conversation = Conversation(title: title, createdAt: ago(hours: hours), duration: duration,
                                            segments: segments, languageCode: Recorder.preferredLanguage, folder: folder)
            if key == "demo.1" { conversation.summary = T("demo.1.summary") }
            context.insert(conversation)
            if newest == nil { newest = conversation }
        }
        try? context.save()
        return newest
    }
}
