import Foundation
import PhotoCore

/// Teilen als Text, Untertitel (SRT), PDF oder Ton. Alles wird auf dem iPhone erzeugt; geteilt wird nur,
/// was der Nutzer selbst im Teilen-Fenster wählt.
enum ExportFormat: String, CaseIterable, Identifiable {
    case pdf, txt, srt, audio
    var id: String { rawValue }
    var title: String { T("export.\(rawValue)") }
    var symbol: String {
        switch self {
        case .pdf: return "doc.richtext"
        case .txt: return "doc.plaintext"
        case .srt: return "captions.bubble"
        case .audio: return "waveform"
        }
    }
}

struct ExportOptions: Equatable {
    var speakers = true
    var timestamps = false

    static var saved: ExportOptions {
        let defaults = UserDefaults.standard
        return ExportOptions(speakers: defaults.object(forKey: "wortlaut.export.speakers") as? Bool ?? true,
                             timestamps: defaults.bool(forKey: "wortlaut.export.timestamps"))
    }

    func save() {
        UserDefaults.standard.set(speakers, forKey: "wortlaut.export.speakers")
        UserDefaults.standard.set(timestamps, forKey: "wortlaut.export.timestamps")
    }
}

enum Exporter {
    /// Kopfzeile eines Absatzes, z. B. „Frau Berger · 12:02“; leer, wenn nichts gezeigt werden soll.
    static func label(_ segment: Segment, options: ExportOptions) -> String {
        var parts: [String] = []
        if options.speakers, let speaker = segment.speaker, !speaker.isEmpty { parts.append(speaker) }
        if options.timestamps { parts.append(TimeText.clock(segment.start)) }
        return parts.joined(separator: " · ")
    }

    static func plainText(title: String, date: String, segments: [Segment], options: ExportOptions) -> String {
        var lines = [title, date, ""]
        for segment in segments {
            let label = label(segment, options: options)
            lines.append(label.isEmpty ? segment.text : "\(label): \(segment.text)")
            lines.append("")
        }
        return lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
    }

    /// Untertitel: Nummer, Zeitspanne, Text (Sprecher vorangestellt, wenn gewünscht).
    static func srt(segments: [Segment], options: ExportOptions) -> String {
        segments.enumerated().map { index, segment in
            let end = max(segment.end, segment.start + 0.5)
            let speaker = options.speakers ? (segment.speaker.map { "\($0): " } ?? "") : ""
            return "\(index + 1)\n\(TimeText.srt(segment.start)) --> \(TimeText.srt(end))\n\(speaker)\(segment.text)\n"
        }.joined(separator: "\n")
    }

    static func pdf(title: String, date: String, summary: String?, segments: [Segment], options: ExportOptions) -> Data {
        var blocks: [ReportBlock] = []
        if let summary, !summary.isEmpty {
            blocks.append(.heading(T("transcript.tab.summary")))
            blocks.append(.paragraph(summary))
            blocks.append(.spacer(8))
            blocks.append(.heading(T("transcript.tab.text")))
        }
        for segment in segments {
            let label = label(segment, options: options)
            if !label.isEmpty { blocks.append(.note(label)) }
            blocks.append(.paragraph(segment.text))
        }
        return ReportPDF(title: title, subtitle: date, blocks: blocks, footerNote: T("export.footer")).data()
    }

    /// Schreibt die Datei in den temporären Ordner und gibt die Adresse für das Teilen-Fenster zurück.
    static func file(_ format: ExportFormat, conversation: Conversation, options: ExportOptions) -> URL? {
        let date = conversation.createdAt.formatted(Date.FormatStyle(date: .long, time: .shortened, locale: AppLanguageChoice.locale))
        let safe = fileName(conversation.title)
        let folder = FileManager.default.temporaryDirectory
        switch format {
        case .audio:
            guard let source = conversation.audioURL, FileManager.default.fileExists(atPath: source.path) else { return nil }
            let target = folder.appendingPathComponent(safe + ".m4a")
            try? FileManager.default.removeItem(at: target)
            return (try? FileManager.default.copyItem(at: source, to: target)) != nil ? target : nil
        case .txt:
            return write(Data(plainText(title: conversation.title, date: date, segments: conversation.segments, options: options).utf8),
                         to: folder.appendingPathComponent(safe + ".txt"))
        case .srt:
            return write(Data(srt(segments: conversation.segments, options: options).utf8), to: folder.appendingPathComponent(safe + ".srt"))
        case .pdf:
            return write(pdf(title: conversation.title, date: date, summary: conversation.summary,
                             segments: conversation.segments, options: options),
                         to: folder.appendingPathComponent(safe + ".pdf"))
        }
    }

    static func fileName(_ title: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: " -_"))
        let cleaned = String(title.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" })
            .trimmingCharacters(in: .whitespaces)
        return cleaned.isEmpty ? "Fonotinta" : String(cleaned.prefix(60))
    }

    private static func write(_ data: Data, to url: URL) -> URL? {
        (try? data.write(to: url, options: .completeFileProtection)) != nil ? url : nil
    }
}
