import Foundation

/// Eine Textnachricht vom Fernseher.
struct TVMessage: Sendable {
    let text: String

    var object: [String: Any] {
        guard let d = text.data(using: .utf8) else { return [:] }
        return (try? JSONSerialization.jsonObject(with: d) as? [String: Any]) ?? [:]
    }
    var payload: [String: Any] { object["payload"] as? [String: Any] ?? [:] }
}

/// Eine Leitung zum Fernseher, über die Textnachrichten gehen. In der App ist sie immer ein `TVSocket`; Tests setzen eine nachgebaute ein.
protocol TVLine: Sendable {
    var isOpen: Bool { get async }
    func start() async throws
    func alive() async -> Bool
    func send(_ text: String) async throws
    func wait(seconds: Double, _ match: @escaping @Sendable (TVMessage) -> Bool) async throws -> TVMessage
    func close()
}

/// WebSocket-Leitung mit Dauer-Empfang (Samsung, LG): Jede Antwort wird ihrer Frage zugeordnet, nichts verstopft den Kanal,
/// und eine Trennung durch den Fernseher fällt sofort auf (`isOpen`).
actor TVSocket: TVLine {
    private struct Waiter {
        let match: @Sendable (TVMessage) -> Bool
        let cont: CheckedContinuation<TVMessage, Error>
    }

    /// Eigene Sitzung mit langer Frist: „Zulassen?“ am Fernseher und Ruhepausen dürfen die Leitung nicht beenden.
    private static let gate = SocketGate()
    private static let session = URLSession(configuration: {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 3600
        return c
    }(), delegate: gate, delegateQueue: nil)

    private let task: URLSessionWebSocketTask
    private var waiters: [UUID: Waiter] = [:]
    private var backlog: [TVMessage] = []
    private var closed = false
    private var handshaken = false
    private var opening: CheckedContinuation<Void, Error>?
    /// Wann zuletzt etwas vom Fernseher kam. Danach entscheidet sich, ob vor der nächsten Taste kurz nachgefragt wird.
    private var lastHeard = Date.distantPast

    init(url: URL) {
        task = Self.session.webSocketTask(with: url)
    }

    var isOpen: Bool { !closed }

    /// Verbindung aufbauen und ab jetzt dauerhaft zuhören. Ein ausgeschalteter Fernseher antwortet gar nicht:
    /// Steht die Leitung nach `within` Sekunden nicht, ist Schluss – der Nutzer soll nicht im Dunkeln tippen.
    func start() async throws { try await start(within: 2.5) }

    /// `within` nur für Tests: Auf einem stockenden Mac dauert der Aufbau länger.
    func start(within: Double) async throws {
        let id = task.taskIdentifier
        Self.gate.watch(id) { [weak self] in
            guard let self else { return }
            Task { await self.didOpen() }
        }
        defer { Self.gate.forget(id) }
        task.resume()
        Task { await self.listen() }
        let timer = Task {
            try await Task.sleep(nanoseconds: UInt64(within * 1_000_000_000))
            await self.giveUpOpening()
        }
        defer { timer.cancel() }
        if handshaken { return }
        if closed { throw TVError.notReachable }
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in opening = cont }
    }

    private func didOpen() {
        handshaken = true
        lastHeard = Date()
        opening?.resume()
        opening = nil
    }

    private func giveUpOpening() {
        guard !handshaken else { return }
        fail()
        task.cancel()
    }

    func alive() async -> Bool { await alive(quiet: 10) }

    /// Ist der Fernseher noch da? Nach `quiet` Sekunden Ruhe einmal anklopfen (Ping), höchstens `limit` Sekunden lang.
    /// Fällt das WLAN ohne Abmeldung weg, gälte eine Taste sonst als gesendet, obwohl nichts ankam.
    func alive(quiet: Double, limit: Double = 1.5) async -> Bool {
        if closed { return false }
        if Date().timeIntervalSince(lastHeard) < quiet { return true }
        let once = Once()
        let task = self.task
        let ok = await withCheckedContinuation { (cont: CheckedContinuation<Bool, Never>) in
            task.sendPing { e in if once.fire() { cont.resume(returning: e == nil) } }
            DispatchQueue.global().asyncAfter(deadline: .now() + limit) { if once.fire() { cont.resume(returning: false) } }
        }
        if ok { lastHeard = Date() } else {
            fail()
            task.cancel()
        }
        return ok && !closed
    }

    func send(_ text: String) async throws {
        if closed { throw TVError.notReachable }
        do { try await task.send(.string(text)) } catch {
            fail()
            throw TVError.notReachable
        }
    }

    /// Wartet auf die erste passende Nachricht (auch eine, die schon eingetroffen ist).
    func wait(seconds: Double, _ match: @escaping @Sendable (TVMessage) -> Bool) async throws -> TVMessage {
        if let i = backlog.firstIndex(where: match) { return backlog.remove(at: i) }
        if closed { throw TVError.notReachable }
        let id = UUID()
        let timer = Task {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            await self.expire(id)
        }
        defer { timer.cancel() }
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (cont: CheckedContinuation<TVMessage, Error>) in
                waiters[id] = Waiter(match: match, cont: cont)
            }
        } onCancel: {
            Task { await self.expire(id) }
        }
    }

    nonisolated func close() { task.cancel(with: .goingAway, reason: nil) }

    private func listen() async {
        while !closed {
            do {
                guard case .string(let text) = try await task.receive() else { continue }
                deliver(TVMessage(text: text))
            } catch {
                fail()
            }
        }
    }

    private func deliver(_ m: TVMessage) {
        lastHeard = Date()
        if let hit = waiters.first(where: { $0.value.match(m) }) {
            waiters[hit.key] = nil
            hit.value.cont.resume(returning: m)
        } else {
            backlog.append(m)
            if backlog.count > 30 { backlog.removeFirst() }
        }
    }

    private func expire(_ id: UUID) {
        guard let w = waiters.removeValue(forKey: id) else { return }
        // Keine Antwort: vor der nächsten Taste nachsehen, ob der Fernseher noch da ist.
        lastHeard = .distantPast
        w.cont.resume(throwing: TVError.timeout)
    }

    private func fail() {
        closed = true
        let open = waiters.values
        waiters = [:]
        for w in open { w.cont.resume(throwing: TVError.notReachable) }
        opening?.resume(throwing: TVError.notReachable)
        opening = nil
    }
}

/// Meldet, sobald eine Leitung wirklich steht. Zertifikate prüft `LocalTrust` (nur private Adressen).
final class SocketGate: NSObject, URLSessionWebSocketDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var watchers: [Int: @Sendable () -> Void] = [:]

    func watch(_ id: Int, _ action: @escaping @Sendable () -> Void) { lock.lock(); watchers[id] = action; lock.unlock() }
    func forget(_ id: Int) { lock.lock(); watchers[id] = nil; lock.unlock() }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        lock.lock(); let action = watchers[webSocketTask.taskIdentifier]; lock.unlock()
        action?()
    }

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        LocalTrust.shared.urlSession(session, didReceive: challenge, completionHandler: completionHandler)
    }
}
