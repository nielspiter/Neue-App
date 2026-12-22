import AVFoundation

/// Schreibt eine fertige Tondatei (noch einmal) ab, nur auf dem Gerät. Die Datei geht stückweise durch die Erkennung;
/// geschnitten wird in Sprechpausen, damit kein Wort zerteilt wird.
@MainActor
enum FileTranscriber {
    enum Failure: Error, Equatable { case notAllowed, unsupported, unreadable, failed }

    static func run(url: URL, languageCode: String, speech: (any SpeechEngine)? = nil, pieceSeconds: Double = 50,
                    finalTimeout: Double = 90, progress: (Double) -> Void = { _ in }) async throws -> [Segment] {
        let speech = speech ?? SystemSpeech()
        guard await speech.authorize() else { throw Failure.notAllowed }
        guard await speech.prepare(languageCode: languageCode) else { throw Failure.unsupported }
        guard let reader = PieceReader(url: url, pieceSeconds: pieceSeconds) else { throw Failure.unreadable }

        var assembler = TranscriptAssembler()
        var failuresInRow = 0
        while let piece = await Task.detached(operation: { reader.next() }).value {
            try Task.checkCancellation()
            var ok = false
            for _ in 0..<2 where !ok {
                assembler.beginTask()
                ok = await recognize(piece, speech: speech, into: &assembler, timeout: finalTimeout)
                try Task.checkCancellation()
            }
            assembler.commitPending()
            failuresInRow = ok ? 0 : failuresInRow + 1
            if failuresInRow >= 3 { throw Failure.failed }
            progress(min(1, piece.end / max(reader.duration, 0.1)))
        }
        return assembler.segments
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
                    assembler.update(update.words, now: piece.end, detectsReset: session.needsRotation)
                }
            }
            switch update.kind {
            case .partial, .chunk: continue
            case .final, .noSpeech: return true
            case .failed: return !assembler.pending.isEmpty
            }
        }
        // Zeit abgelaufen: Was da ist, zählt.
        return !assembler.pending.isEmpty
    }
}

/// Liest eine Tondatei in Stücken von etwa einer Minute und schneidet möglichst in einer Pause.
final class PieceReader: @unchecked Sendable {
    struct Piece: @unchecked Sendable {
        var start: Double
        var end: Double
        var buffers: [AVAudioPCMBuffer]
    }

    let duration: Double
    private let file: AVAudioFile
    private let pieceSeconds: Double
    private let slice: AVAudioFrameCount

    init?(url: URL, pieceSeconds: Double) {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0 else { return nil }
        self.file = file
        self.pieceSeconds = pieceSeconds
        duration = Double(file.length) / file.processingFormat.sampleRate
        slice = AVAudioFrameCount(file.processingFormat.sampleRate * 0.25)
    }

    func next() -> Piece? {
        let rate = file.processingFormat.sampleRate
        let start = Double(file.framePosition) / rate
        var buffers: [AVAudioPCMBuffer] = []
        while file.framePosition < file.length {
            guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: slice),
                  (try? file.read(into: buffer)) != nil, buffer.frameLength > 0 else { break }
            buffers.append(buffer)
            let length = Double(file.framePosition) / rate - start
            if length >= pieceSeconds + 10 || (length >= pieceSeconds && AudioTap.level(of: buffer) < 0.2) { break }
        }
        return buffers.isEmpty ? nil : Piece(start: start, end: Double(file.framePosition) / rate, buffers: buffers)
    }
}
