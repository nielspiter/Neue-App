import Foundation
import Network
@testable import Schaltpult

/// Nachgebauter Fernseher auf diesem Gerät: spricht echtes HTTP bzw. WebSocket, damit die Tests die Wirkung prüfen
/// (kommt die Taste an?), nicht nur Texte.
final class FakeTV: @unchecked Sendable {
    enum Mode {
        /// (Methode + Pfad, Inhalt) → (Status, Antwort); Status `hangUp`: angenommen, dann Leitung getrennt
        case http(@Sendable (String, String) -> (Int, String))
        /// Nachricht → Antworten. Leerer Text = direkt nach dem Verbinden.
        case socket(@Sendable (String) -> [String])
        /// Nimmt die Verbindung an und sagt nie etwas: ein Fernseher, der gerade einschläft.
        case silent
    }

    static let hangUp = 0

    private let listener: NWListener
    private let mode: Mode
    private let queue = DispatchQueue(label: "fake.tv")
    private let lock = NSLock()
    private var log: [String] = []
    private var connections: [NWConnection] = []
    private var opened = 0
    private var carried: [Int] = []
    /// So lange lässt sich der Mensch am Fernseher Zeit mit „Zulassen“.
    var greetingDelay: Double = 0
    /// HTTP: Die Leitung bleibt nach der Antwort offen, die nächste Anfrage kommt über dieselbe.
    var keepsAlive = false
    /// HTTP: So lange braucht er für jede Antwort. Angekommen ist die Anfrage da längst.
    var answerDelay: Double = 0

    init(_ mode: Mode) throws {
        self.mode = mode
        let params = NWParameters.tcp
        if case .socket = mode {
            let ws = NWProtocolWebSocket.Options()
            ws.autoReplyPing = true
            params.defaultProtocolStack.applicationProtocols.insert(ws, at: 0)
        }
        listener = try NWListener(using: params, on: .any)
    }

    /// Startet und liefert den Port.
    func start() async throws -> UInt16 {
        listener.newConnectionHandler = { [weak self] c in self?.accept(c) }
        return try await withCheckedThrowingContinuation { (cont: CheckedContinuation<UInt16, Error>) in
            let once = Once()
            listener.stateUpdateHandler = { [weak self] state in
                switch state {
                case .ready: if once.fire() { cont.resume(returning: self?.listener.port?.rawValue ?? 0) }
                case .failed(let e): if once.fire() { cont.resume(throwing: e) }
                default: break
                }
            }
            listener.start(queue: queue)
        }
    }

    func stop() { listener.cancel(); dropAll() }

    /// Trennt alle Verbindungen, wie es ein Fernseher nach längerer Ruhe tut.
    func dropAll() {
        lock.lock(); let all = connections; connections = []; lock.unlock()
        all.forEach { $0.cancel() }
    }

    var received: [String] { lock.lock(); defer { lock.unlock() }; return log }
    var port: UInt16? { listener.port?.rawValue }
    var connectionCount: Int { lock.lock(); defer { lock.unlock() }; return opened }

    /// HTTP: über die wievielte Leitung jede Anfrage kam, in derselben Reihenfolge wie `received`.
    var lines: [Int] { lock.lock(); defer { lock.unlock() }; return carried }

    private func note(_ s: String, line: Int? = nil) { lock.lock(); log.append(s); if let line { carried.append(line) }; lock.unlock() }

    private func accept(_ c: NWConnection) {
        lock.lock(); connections.append(c); opened += 1; let number = opened; lock.unlock()
        c.start(queue: queue)
        switch mode {
        case .silent: break
        case .http(let answer): readHTTP(c, number, Data(), answer)
        case .socket(let answer):
            readSocket(c, answer)
            // Samsung meldet sich von selbst, sobald die Leitung steht: Antwort auf „nichts“.
            queue.asyncAfter(deadline: .now() + 0.2 + greetingDelay) { [weak self] in
                for a in answer("") { self?.push(a, to: c) }
            }
        }
    }

    private func readSocket(_ c: NWConnection, _ answer: @escaping @Sendable (String) -> [String]) {
        c.receiveMessage { [weak self] data, _, _, error in
            guard let self, error == nil else { return }
            if let data, let text = String(data: data, encoding: .utf8), !text.isEmpty {
                self.note(text)
                for a in answer(text) { self.push(a, to: c) }
            } else if data == nil { return }
            self.readSocket(c, answer)
        }
    }

    private func push(_ text: String, to c: NWConnection) {
        let meta = NWProtocolWebSocket.Metadata(opcode: .text)
        let context = NWConnection.ContentContext(identifier: "text", metadata: [meta])
        c.send(content: Data(text.utf8), contentContext: context, isComplete: true, completion: .contentProcessed { _ in })
    }

    private func readHTTP(_ c: NWConnection, _ number: Int, _ soFar: Data, _ answer: @escaping @Sendable (String, String) -> (Int, String)) {
        c.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { [weak self] data, _, done, _ in
            guard let self else { return }
            let all = soFar + (data ?? Data())
            let raw = String(decoding: all, as: UTF8.self)
            guard let head = raw.range(of: "\r\n\r\n") else {
                if !done { self.readHTTP(c, number, all, answer) }
                return
            }
            let header = raw[..<head.lowerBound]
            let body = String(raw[head.upperBound...])
            let length = header.split(separator: "\r\n").first { $0.lowercased().hasPrefix("content-length:") }
                .flatMap { Int($0.split(separator: ":")[1].trimmingCharacters(in: .whitespaces)) } ?? 0
            if body.utf8.count < length && !done { self.readHTTP(c, number, all, answer); return }
            let line = header.split(separator: "\r\n").first.map(String.init) ?? ""
            let request = line.split(separator: " ").prefix(2).joined(separator: " ")
            self.note(request + " " + body, line: number)
            let (status, text) = answer(request, body)
            if status == Self.hangUp { c.cancel(); return }
            let out = "HTTP/1.1 \(status) X\r\nContent-Type: application/json\r\nContent-Length: \(text.utf8.count)\r\nConnection: \(self.keepsAlive ? "keep-alive" : "close")\r\n\r\n\(text)"
            let reply: @Sendable () -> Void = {
                c.send(content: Data(out.utf8), completion: .contentProcessed { _ in if !self.keepsAlive { c.cancel() } })
                if self.keepsAlive { self.readHTTP(c, number, Data(), answer) }
            }
            if self.answerDelay > 0 { self.queue.asyncAfter(deadline: .now() + self.answerDelay, execute: reply) } else { reply() }
        }
    }
}

/// Eine Uhr, die nur weitergeht, wenn der Test sie stellt: So lassen sich Fristen nach oben und unten prüfen, egal wie der Mac stockt.
actor GestellteUhr {
    /// Alle verlangten Wartezeiten, in Reihenfolge.
    private(set) var verlangt: [Double] = []
    private var jetzt = 0.0

    func vor(_ sekunden: Double) { jetzt += sekunden }

    func schlafe(_ sekunden: Double) async throws {
        verlangt.append(sekunden)
        let ende = jetzt + sekunden
        while jetzt < ende - 0.0001 { try await Task.sleep(nanoseconds: 2_000_000) }
    }
}
