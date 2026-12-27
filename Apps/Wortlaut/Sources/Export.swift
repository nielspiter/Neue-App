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
        if options.speakers, let speaker = segment.speaker, !speaker.isEmpty { parts.append(Speaker.display(speaker)) }
        if options.timestamps { parts.append(TimeText.clock(segment.start)) }
        return parts.joined(separator: " · ")
    }

    /// Lücken stehen auch im geteilten Text: Wer ihn liest, soll wissen, dass dort etwas fehlt.
    static func plainText(title: String, date: String, segments: [Segment], gaps: [Gap] = [], options: ExportOptions) -> String {
        var lines = [title, date, ""]
        for entry in TranscriptEntry.list(segments, gaps: gaps) {
            switch entry {
            case .paragraph(let segment):
                let label = label(segment, options: options)
                lines.append(label.isEmpty ? segment.text : "\(label): \(segment.text)")
            case .gap(let gap):
                lines.append(GapText.line(gap))
            }
            lines.append("")
        }
        return lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
    }

    /// Übliche Grenzen für Untertitel: zwei Zeilen zu 42 Zeichen, höchstens 7 Sekunden.
    static let captionCharacters = 84
    static let captionSeconds: Double = 7

    struct Caption: Equatable {
        var start: Double
        var end: Double
        var text: String
    }

    /// Untertitel: Nummer, Zeitspanne, Text (Sprecher am Anfang eines Absatzes, wenn gewünscht). Lücken bekommen einen eigenen.
    static func srt(segments: [Segment], gaps: [Gap] = [], options: ExportOptions) -> String {
        captions(segments: segments, gaps: gaps, options: options).enumerated().map { index, caption in
            "\(index + 1)\n\(TimeText.srt(caption.start)) --> \(TimeText.srt(caption.end))\n\(caption.text)\n"
        }.joined(separator: "\n")
    }

    /// Alle Untertitel der Reihe nach. Ein Hinweis auf eine Lücke steht bis zu 4 Sekunden in der Sprechpause; ist dort kein
    /// Platz, steht er als eigene Zeile über dem nächsten Untertitel. So überschneidet sich nichts.
    static func captions(segments: [Segment], gaps: [Gap], options: ExportOptions) -> [Caption] {
        var result: [Caption] = []
        var waiting: [String] = []
        let entries = TranscriptEntry.list(segments, gaps: gaps)
        for (index, entry) in entries.enumerated() {
            switch entry {
            case .paragraph(let segment):
                var pieces = captions(for: segment, options: options)
                if !waiting.isEmpty, !pieces.isEmpty {
                    pieces[0].text = (waiting + [pieces[0].text]).joined(separator: "\n")
                    waiting = []
                }
                result += pieces
            case .gap(let gap):
                let note = "[" + GapText.title(gap) + "]"
                var next: Double?
                for later in entries.dropFirst(index + 1) {
                    if case .paragraph(let segment) = later { next = segment.start; break }
                }
                let start = max(gap.start, result.last?.end ?? 0)
                let end = min(start + 4, next ?? .infinity)
                if waiting.isEmpty, end - start >= 1 {
                    result.append(Caption(start: start, end: end, text: note))
                } else {
                    waiting.append(note)
                }
            }
        }
        // Nach dem letzten Absatz ist immer Platz; hier bleibt nur etwas übrig, wenn danach kein Text mehr kam.
        if !waiting.isEmpty {
            let start = result.last?.end ?? 0
            result.append(Caption(start: start, end: start + 4, text: waiting.joined(separator: "\n")))
        }
        return result
    }

    /// Teilt einen Absatz in lesbare Stücke, bevorzugt am Satzende. Die Zeit verteilt sich nach der Textlänge.
    static func captions(for segment: Segment, options: ExportOptions) -> [Caption] {
        let end = max(segment.end, segment.start + 0.5)
        let speaker = options.speakers ? (segment.speaker.flatMap { $0.isEmpty ? nil : Speaker.display($0) + ": " } ?? "") : ""
        var pieces: [String] = []
        var line = speaker
        for word in segment.text.split(whereSeparator: \.isWhitespace).flatMap({ slices(String($0), limit: captionCharacters) }) {
            let glue = line.isEmpty || line == speaker ? "" : " "
            let endsSentence = line.count > captionCharacters / 2 && (line.last.map { ".!?…".contains($0) } ?? false)
            if !line.isEmpty, line.count + glue.count + word.count > captionCharacters || endsSentence {
                pieces.append(line.trimmingCharacters(in: .whitespaces))
                line = word
            } else {
                line += glue + word
            }
        }
        if !line.isEmpty { pieces.append(line) }
        let total = Double(max(1, pieces.reduce(0) { $0 + $1.count }))
        var start = segment.start
        return pieces.map { piece in
            let length = (end - segment.start) * Double(piece.count) / total
            defer { start += length }
            return Caption(start: start, end: start + min(length, captionSeconds), text: piece)
        }
    }

    /// Ein einzelnes überlanges „Wort“ (z. B. eine Adresse) passt sonst in keinen Untertitel.
    private static func slices(_ word: String, limit: Int) -> [String] {
        guard word.count > limit else { return [word] }
        var rest = Substring(word)
        var result: [String] = []
        while !rest.isEmpty { result.append(String(rest.prefix(limit))); rest = rest.dropFirst(limit) }
        return result
    }

    static func pdf(title: String, date: String, summary: String?, isSummaryOutdated: Bool = false, segments: [Segment], gaps: [Gap] = [], options: ExportOptions) -> Data {
        var blocks: [ReportBlock] = []
        if let summary, !summary.isEmpty {
            blocks.append(.heading(T("transcript.tab.summary")))
            let lines = SummaryLine.parse(summary)
            let points = lines.filter { !$0.isTask }, tasks = lines.filter(\.isTask)
            if !points.isEmpty { blocks.append(.paragraph(points.map { "• " + $0.text }.joined(separator: "\n"))) }
            if !tasks.isEmpty { blocks.append(.paragraph(([T("summary.todo") + ":"] + tasks.map { "• " + $0.text }).joined(separator: "\n"))) }
            if gaps.contains(where: \.isLoss) { blocks.append(.note(T("summary.gaps"))) }
            if isSummaryOutdated { blocks.append(.note(T("summary.outdated"))) }
            blocks.append(.spacer(8))
            blocks.append(.heading(T("transcript.tab.text")))
        }
        for entry in TranscriptEntry.list(segments, gaps: gaps) {
            switch entry {
            case .paragraph(let segment):
                let label = label(segment, options: options)
                if !label.isEmpty { blocks.append(.note(label)) }
                blocks.append(.paragraph(segment.text))
            case .gap(let gap):
                blocks.append(.note(GapText.line(gap)))
            }
        }
        return ReportPDF(title: title, subtitle: date, blocks: blocks, footerNote: T("export.footer"),
                         pageLabel: { T("export.page", $0, $1) }).data()
    }

    /// Zwischenablage für geteilte Dateien. Sie leert sich nach dem Teilen, beim Löschen und beim Start der App.
    static var shareFolder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("share", isDirectory: true) }

    /// Eigener Ordner je Gespräch, damit beim Löschen keine Kopie übrig bleibt.
    static func folder(for id: UUID, in base: URL = Exporter.shareFolder) -> URL { base.appendingPathComponent(id.uuidString, isDirectory: true) }

    static func clearShared(_ id: UUID? = nil) {
        try? FileManager.default.removeItem(at: id.map { folder(for: $0) } ?? shareFolder)
    }

    /// Schreibt die Datei in die Zwischenablage und gibt die Adresse für das Teilen-Fenster zurück.
    static func file(_ format: ExportFormat, conversation: Conversation, options: ExportOptions, base: URL = Exporter.shareFolder) -> URL? {
        let date = conversation.createdAt.formatted(Date.FormatStyle(date: .long, time: .shortened, locale: AppLanguageChoice.locale))
        let safe = fileName(conversation.title)
        let folder = folder(for: conversation.id, in: base)
        guard (try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)) != nil else { return nil }
        switch format {
        case .audio:
            guard let source = conversation.audioURL, FileManager.default.fileExists(atPath: source.path) else { return nil }
            let target = folder.appendingPathComponent(safe + ".m4a")
            try? FileManager.default.removeItem(at: target)
            return (try? FileManager.default.copyItem(at: source, to: target)) != nil ? target : nil
        case .txt:
            return write(Data(plainText(title: conversation.title, date: date, segments: conversation.segments, gaps: conversation.gaps, options: options).utf8),
                         to: folder.appendingPathComponent(safe + ".txt"))
        case .srt:
            return write(Data(srt(segments: conversation.segments, gaps: conversation.gaps, options: options).utf8), to: folder.appendingPathComponent(safe + ".srt"))
        case .pdf:
            return write(pdf(title: conversation.title, date: date, summary: conversation.summary, isSummaryOutdated: conversation.isSummaryOutdated == true,
                             segments: conversation.segments, gaps: conversation.gaps, options: options),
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
