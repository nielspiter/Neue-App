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

/// WebSocket-Leitung mit Dauer-Empfang (Samsung, LG): Jede Antwort wird ihrer Frage zugeordnet, nichts verstopft den Kanal,
/// und eine Trennung durch den Fernseher fällt sofort auf (`isOpen`).
actor TVSocket {
    private struct Waiter {
        let match: @Sendable (TVMessage) -> Bool
        let cont: CheckedContinuation<TVMessage, Error>
    }

    /// Eigene Sitzung mit langer Frist: „Zulassen?“ am Fernseher und Ruhepausen dürfen die Leitung nicht beenden.
    private static let session = URLSession(configuration: {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 3600
        return c
    }(), delegate: LocalTrust.shared, delegateQueue: nil)

    private let task: URLSessionWebSocketTask
    private var waiters: [UUID: Waiter] = [:]
    private var backlog: [TVMessage] = []
    private var closed = false

    init(url: URL) {
        task = Self.session.webSocketTask(with: url)
    }

    var isOpen: Bool { !closed }

    /// Verbindung beginnen und ab jetzt dauerhaft zuhören.
    func start() {
        task.resume()
        Task { await self.listen() }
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
        if let hit = waiters.first(where: { $0.value.match(m) }) {
            waiters[hit.key] = nil
            hit.value.cont.resume(returning: m)
        } else {
            backlog.append(m)
            if backlog.count > 30 { backlog.removeFirst() }
        }
    }

    private func expire(_ id: UUID) {
        waiters.removeValue(forKey: id)?.cont.resume(throwing: TVError.timeout)
    }

    private func fail() {
        closed = true
        let open = waiters.values
        waiters = [:]
        for w in open { w.cont.resume(throwing: TVError.notReachable) }
    }
}
