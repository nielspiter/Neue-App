import Foundation
import AVFoundation
import PhotoCore

/// Export und Teilen: Daten sind nie eingesperrt (Messlatte A17), auch ohne Abo.
enum ExportFile {
    /// Verlauf als Tabelle (CSV, Semikolon getrennt, öffnet in Numbers und Excel).
    static func csv(_ checks: [TechniqueCheck]) -> String {
        var lines = [[T("export.date"), T("export.exercise"), T("export.source"), T("export.faults"), T("export.anglesInside"),
                      T("export.load"), T("export.note")].joined(separator: ";")]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        for check in checks.sorted(by: { $0.date < $1.date }) {
            // Unsichere Fehlerbilder bleiben auch im Export als unsicher gekennzeichnet (Messlatte Nr. 37).
            let faults = (check.analysis?.sortedFaults ?? []).map(label).joined(separator: " | ")
            let angles = check.anglesTotal > 0 ? "\(check.anglesInside)/\(check.anglesTotal)" : ""
            lines.append([formatter.string(from: check.date), Exercise.title(for: check.exercise),
                          check.source == "video" ? T("export.video") : T("export.photo"), faults, angles, check.load, check.note]
                .map(escape).joined(separator: ";"))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// Schreibt die Tabelle in eine Datei zum Teilen. Gibt `nil` zurück, wenn es nichts zu exportieren gibt.
    static func writeCSV(_ checks: [TechniqueCheck]) -> URL? {
        guard !checks.isEmpty else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Haltungscheck-Verlauf.csv")
        do {
            try csv(checks).data(using: .utf8)?.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    /// Kurzer Text eines Ergebnisses zum Teilen (z. B. mit der Trainerin). Ohne Foto.
    static func summary(exercise: Exercise, analysis: TechniqueAnalysis, date: Date = .now) -> String {
        var parts = ["\(exercise.title), \(date.formatted(date: .abbreviated, time: .omitted))"]
        if !analysis.mainCue.isEmpty { parts.append(T("share.cue", analysis.mainCue)) }
        for (index, fault) in analysis.sortedFaults.enumerated() {
            parts.append("\(index + 1). \(label(fault)): \(fault.cue)")
        }
        if analysis.sortedFaults.isEmpty { parts.append(T("result.noFaults")) }
        if analysis.confidence == "low" { parts.append(T("share.lowView")) }
        parts.append(T("share.footer"))
        return parts.joined(separator: "\n")
    }

    /// Titel eines Fehlerbilds, bei unsicherer KI mit Zusatz „unsicher“.
    static func label(_ fault: TechniqueFault) -> String {
        fault.confidence == "low" ? T("fault.uncertain", fault.title) : fault.title
    }

    private static func escape(_ value: String) -> String {
        let cleaned = value.replacingOccurrences(of: "\n", with: " ")
        guard cleaned.contains(";") || cleaned.contains("\"") else { return cleaned }
        return "\"" + cleaned.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

/// Liest den Merksatz vor (Sprachausgabe des iPhones, ohne Netz).
@MainActor
final class CueSpeaker {
    static let shared = CueSpeaker()
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: Locale.current.language.languageCode?.identifier ?? "de")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        synthesizer.speak(utterance)
    }
}
