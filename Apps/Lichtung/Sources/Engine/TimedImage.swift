import CoreGraphics
import Foundation

/// Lädt ein Bild und kommt immer zurück (Lichtung-P7): spätestens nach `timeout`, dann mit der verkleinerten Fassung,
/// falls es eine gab. Ohne diese Grenze konnte die Durchsicht bei „iPhone-Speicher optimieren“ hängen bleiben.
enum TimedImage {
    struct Result {
        var image: CGImage?
        /// Nur eine verkleinerte Fassung lag vor.
        var degraded = false
        var timedOut = false
    }

    private final class Box: @unchecked Sendable {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<Result, Never>?
        private var fallback: CGImage?
        private var cancel: (() -> Void)?

        init(_ continuation: CheckedContinuation<Result, Never>) { self.continuation = continuation }

        /// `final` = es kommt nichts Besseres mehr.
        func deliver(_ image: CGImage?, degraded: Bool, final: Bool) {
            lock.lock()
            if degraded, let image { fallback = image }
            guard final || (!degraded && image != nil), let c = continuation else { lock.unlock(); return }
            continuation = nil
            cancel = nil
            let result = !degraded && image != nil ? Result(image: image) : Result(image: fallback, degraded: fallback != nil)
            lock.unlock()
            c.resume(returning: result)
        }

        func expire() {
            lock.lock()
            guard let c = continuation else { lock.unlock(); return }
            continuation = nil
            let stop = cancel
            cancel = nil
            let result = Result(image: fallback, degraded: fallback != nil, timedOut: true)
            lock.unlock()
            stop?()
            c.resume(returning: result)
        }

        func onCancel(_ action: @escaping () -> Void) {
            lock.lock()
            if continuation != nil { cancel = action }
            lock.unlock()
        }
    }

    /// `start` beginnt das Laden, ruft `deliver(bild, verkleinert, endgültig)` beliebig oft auf und gibt zurück, wie man abbricht.
    static func load(timeout: TimeInterval,
                     start: (@escaping (CGImage?, Bool, Bool) -> Void) -> (() -> Void)) async -> Result {
        await withCheckedContinuation { continuation in
            let box = Box(continuation)
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + timeout) { box.expire() }
            let cancel = start { image, degraded, final in box.deliver(image, degraded: degraded, final: final) }
            box.onCancel(cancel)
        }
    }
}
