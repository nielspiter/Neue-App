import Foundation
import AVFoundation
import PhotoCore

/// Export und Teilen: Daten sind nie eingesperrt (Messlatte A17), auch ohne Abo.
enum ExportFile {
    /// Verlauf als Tabelle (CSV, Semikolon getrennt, öffnet in Numbers und Excel).
    static func csv(_ checks: [TechniqueCheck], timeZone: TimeZone = .current) -> String {
        var lines = [[T("export.date"), T("export.exercise"), T("export.source"), T("export.faults"), T("export.anglesInside"),
                      T("export.load"), T("export.note")].joined(separator: ";")]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        // Sonst gilt der Tag von Greenwich.
        formatter.timeZone = timeZone
        for check in checks.sorted(by: { $0.date < $1.date }) {
            // Unsichere Fehlerbilder bleiben auch im Export als unsicher gekennzeichnet (Messlatte Nr. 37).
            // Video-Ergebnisse bleiben auch im Export als geschätzt gekennzeichnet (Freigabe-Befund A12).
            let fromVideo = check.source == VideoHonesty.videoSource
            let faults = (check.analysis?.sortedFaults ?? []).map { label($0, fromVideo: fromVideo) }.joined(separator: " | ")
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
        do {
            let url = try ShareFolder.file("Setfolio-Technik.csv")
            try csv(checks).data(using: .utf8)?.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    /// Kurzer Text eines Ergebnisses zum Teilen (z. B. mit der Trainerin). Ohne Foto.
    /// `hits`: Winkel im Ziel, nur wenn das iPhone sie aus Gelenkpunkten gerechnet hat; die Herkunft steht dabei.
    static func summary(exercise: Exercise, analysis: TechniqueAnalysis, hits: (inside: Int, total: Int) = (0, 0),
                        date: Date = .now) -> String {
        var parts = ["\(exercise.title), \(date.text(date: .abbreviated, time: .omitted))"]
        if let reason = analysis.notJudgeableReason {
            parts.append(T("notjudge.title") + ": " + localized("notjudge.\(reason)"))
            parts.append(T("share.footer"))
            return parts.joined(separator: "\n")
        }
        if !analysis.mainCue.isEmpty { parts.append(T("share.cue", analysis.mainCue)) }
        for (index, fault) in analysis.sortedFaults.enumerated() {
            parts.append("\(index + 1). \(label(fault)): \(fault.cue)")
        }
        if analysis.sortedFaults.isEmpty { parts.append(T("result.noFaults")) }
        if hits.total > 0 { parts.append(T("share.angles", hits.inside, hits.total)) }
        if !analysis.sortedFaults.isEmpty && analysis.confidence != "high" { parts.append(T("share.lowView")) }
        parts.append(T("share.footer"))
        return parts.joined(separator: "\n")
    }

    /// Titel eines Fehlerbilds, wenn nicht sicher gesehen mit Zusatz „bitte neu prüfen“, aus dem Video mit „geschätzt“.
    static func label(_ fault: TechniqueFault, fromVideo: Bool = false) -> String {
        switch VideoHonesty.certainty(confidence: fault.confidence, fromVideo: fromVideo) {
        case .sure: return fault.title
        case .check: return T("fault.uncertain", fault.title)
        case .estimate: return T("fault.estimate.label", fault.title)
        }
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
        utterance.voice = AVSpeechSynthesisVoice(language: AppLanguage.effective)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        synthesizer.speak(utterance)
    }
}
