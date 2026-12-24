import AVFoundation

/// Schreibt eine fertige Tondatei (noch einmal) ab, nur auf dem Gerät. Die Datei geht stückweise durch die Erkennung;
/// geschnitten wird in Sprechpausen, damit kein Wort zerteilt wird.
@MainActor
enum FileTranscriber {
    enum Failure: Error, Equatable { case notAllowed, unsupported, unreadable, failed }

    /// `range`: nur diesen Teil der Datei (zum Nachholen einer Lücke).
    static func run(url: URL, languageCode: String, range: ClosedRange<Double>? = nil, speech: (any SpeechEngine)? = nil,
                    pieceSeconds: Double = 50, finalTimeout: Double = 90, progress: (Double) -> Void = { _ in }) async throws -> Rewrite {
        let speech = speech ?? SystemSpeech()
        guard await speech.authorize() else { throw Failure.notAllowed }
        guard await speech.prepare(languageCode: languageCode) else { throw Failure.unsupported }
        guard let reader = PieceReader(url: url, pieceSeconds: pieceSeconds, range: range) else { throw Failure.unreadable }

        var assembler = TranscriptAssembler()
        var result = Rewrite()
        var failuresInRow = 0
        while let piece = await Task.detached(operation: { reader.next() }).value {
            try Task.checkCancellation()
            var done = Rewrite.Piece(start: piece.start, end: piece.end, state: .failed)
            for _ in 0..<2 where done.state == .failed {
                // Jeder Versuch beginnt vom letzten guten Stand: Ein gescheiterter hinterlässt keine halben oder doppelten Sätze.
                var attempt = assembler
                attempt.beginTask()
                let before = attempt.wordCount
                let ok = await recognize(piece, speech: speech, into: &attempt, timeout: finalTimeout)
                attempt.commitPending()
                try Task.checkCancellation()
                if ok {
                    done.state = attempt.wordCount > before ? .text : .silent
                    assembler = attempt
                } else if attempt.wordCount > before {
                    done.partial = attempt.words(after: before)
                }
            }
            if done.state != .failed { done.partial = [] }
            result.pieces.append(done)
            failuresInRow = done.state == .failed ? failuresInRow + 1 : 0
            if failuresInRow >= 3 { throw Failure.failed }
            progress(min(1, (piece.end - reader.start) / max(reader.end - reader.start, 0.1)))
        }
        // Ließ sich die Datei nicht bis zum Ende lesen, fehlt der Rest und wird nicht verschwiegen.
        if reader.end - reader.position > 1 {
            result.pieces.append(Rewrite.Piece(start: reader.position, end: reader.end, state: .failed))
        }
        if !result.pieces.contains(where: { $0.state != .failed }) { throw Failure.failed }
        result.segments = assembler.segments
        return result
    }

    /// `true`, wenn die Erkennung ordentlich zu Ende kam (auch ohne Wörter).
    private static func recognize(_ piece: PieceReader.Piece, speech: any SpeechEngine, into assembler: inout TranscriptAssembler,
                                  timeout: Double) async -> Bool {
        let (updates, continuation) = AsyncStream<RecognitionUpdate>.makeStream()
        guard let session = speech.makeSession(offset: piece.start, onUpdate: { continuation.yield($0) }) else { return false }
        let watchdog = Task {
            try? await Task.sleep(for: .seconds(timeout))
            continuation.finish()
        }
        defer {
            watchdog.cancel()
            continuation.finish()
            session.cancel()
        }
        piece.buffers.forEach { session.append($0) }
        session.endAudio()
        for await update in updates {
            if !update.words.isEmpty {
                if update.kind == .chunk {
                    assembler.commitChunk(update.words, now: piece.end)
                } else {
                    assembler.update(update.words, now: piece.end, detectsReset: session.needsRotation, isLive: false)
                }
            }
            switch update.kind {
            case .partial, .chunk: continue
            case .final, .noSpeech: return true
            case .failed: return false
            }
        }
        // Zeit abgelaufen: Ob danach noch etwas gekommen wäre, ist unbekannt.
        return false
    }
}

/// Liest eine Tondatei in Stücken von etwa einer Minute und schneidet möglichst in einer Pause.
final class PieceReader: @unchecked Sendable {
    struct Piece: @unchecked Sendable {
        var start: Double
        var end: Double
        var buffers: [AVAudioPCMBuffer]
    }

    /// Gelesener Abschnitt der Datei in Sekunden.
    let start: Double
    let end: Double
    private let file: AVAudioFile
    private let pieceSeconds: Double
    private let slice: AVAudioFrameCount
    private let lastFrame: AVAudioFramePosition

    init?(url: URL, pieceSeconds: Double, range: ClosedRange<Double>? = nil) {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0 else { return nil }
        let rate = file.processingFormat.sampleRate
        let first = min(file.length, max(0, AVAudioFramePosition((range?.lowerBound ?? 0) * rate)))
        let last = min(file.length, max(first, range.map { AVAudioFramePosition($0.upperBound * rate) } ?? file.length))
        guard last > first else { return nil }
        self.file = file
        self.pieceSeconds = pieceSeconds
        lastFrame = last
        start = Double(first) / rate
        end = Double(last) / rate
        slice = AVAudioFrameCount(rate * 0.25)
        file.framePosition = first
    }

    /// Bis hierher ist die Datei gelesen.
    var position: Double { Double(file.framePosition) / file.processingFormat.sampleRate }

    func next() -> Piece? {
        let rate = file.processingFormat.sampleRate
        let start = position
        var buffers: [AVAudioPCMBuffer] = []
        while file.framePosition < lastFrame {
            let wanted = AVAudioFrameCount(min(AVAudioFramePosition(slice), lastFrame - file.framePosition))
            guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: slice),
                  (try? file.read(into: buffer, frameCount: wanted)) != nil, buffer.frameLength > 0 else { break }
            buffers.append(buffer)
            let length = Double(file.framePosition) / rate - start
            if length >= pieceSeconds + 10 || (length >= pieceSeconds && AudioTap.level(of: buffer) < 0.2) { break }
        }
        return buffers.isEmpty ? nil : Piece(start: start, end: position, buffers: buffers)
    }
}
