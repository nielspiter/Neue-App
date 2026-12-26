import Foundation
import Network
import Observation
import UIKit
import dnssd

/// Lässt iOS Zapuno ins lokale Netzwerk? Eine Abfrage dafür gibt es nicht (Apple, TN3179). Es verrät sich nur an einer Leitung: Fehlt die
/// Erlaubnis, bleibt sie stehen (`waiting`) und nennt `localNetworkDenied`. Genauso sieht es aber aus, solange die Frage von iOS noch offen ist.
/// Darum gilt sie erst als abgelehnt, wenn das zwei Sekunden am Stück so bleibt, während die App vorn ist: Steht eine Frage da, ist sie es nicht.
/// Der Simulator kennt diese Erlaubnis nicht.
@MainActor
@Observable
final class LocalAccess {
    /// Was die Leitung gerade sagt.
    enum Sight: Equatable, Sendable { case pending, blocked, through }
    /// `freed`: eben erst erlaubt, ein neuer Versuch lohnt sich. `maybe`: iOS hat gesperrt, aber nicht durchgehend: nur vorsichtig nennen.
    enum Verdict: Equatable, Sendable { case open, freed, maybe, denied }

    /// Letzter Stand; nie `freed`.
    private(set) var verdict: Verdict = .open
    /// Liegt es sicher oder vielleicht an der Erlaubnis?
    var isClosed: Bool { verdict != .open }

    /// Der Satz dazu; sonst der übliche.
    func key(or usual: String) -> String {
        switch verdict {
        case .denied: "err.access"
        case .maybe: "err.access.maybe"
        case .open, .freed: usual
        }
    }

    // Nur Tests setzen andere Werte ein.
    /// Eine Adresse im eigenen WLAN; nil: kein WLAN, dann sagt eine Leitung nichts über die Erlaubnis.
    @ObservationIgnored var neighbour: () -> String? = { LocalNet.wifiAddress().flatMap { LocalNet.neighbours(of: $0).first } }
    @ObservationIgnored var dial: (String) -> (any AccessLine)? = { host in
        #if targetEnvironment(simulator)
        return nil
        #else
        return ProbeLine(host: host)
        #endif
    }
    @ObservationIgnored var isInFront: @MainActor () -> Bool = { UIApplication.shared.applicationState == .active }
    @ObservationIgnored var rest: () async -> Void = { try? await Task.sleep(for: .milliseconds(100)) }

    /// In Zehntelsekunden: so lange gesperrt heißt abgelehnt, so lange nichts gehört heißt nicht gesperrt, so lange wird höchstens gefragt.
    static let hold = 20, calm = 8, limit = 40
    /// So lange darf die Frage von iOS offen bleiben (60 s).
    static let patience = 600

    @ObservationIgnored private var asking: Task<Verdict, Never>?

    /// Fragt nach, wenn etwas im WLAN nicht antwortet. Zwei Fragen zugleich bekommen dieselbe Antwort.
    @discardableResult
    func ask() async -> Verdict {
        if let asking { return await asking.value }
        let task = Task { await look() }
        asking = task
        let answer = await task.value
        asking = nil
        verdict = answer == .freed ? .open : answer
        return answer
    }

    /// Etwas im WLAN hat geantwortet: Dann ist es erlaubt.
    func opened() { if verdict != .open { verdict = .open } }

    /// Nur für Bildschirmfotos.
    func shot(_ v: Verdict) { if ShotArgs.isActive { verdict = v } }

    private func look() async -> Verdict {
        guard let host = neighbour(), let line = dial(host) else { return .open }
        defer { line.close() }
        var beats = 0, blocked = 0, quiet = 0, away = 0, seen = false
        while beats < Self.limit && away < Self.patience {
            await rest()
            // Die Frage von iOS steht über der App, oder sie liegt im Hintergrund: Das zählt nicht.
            guard isInFront() else {
                away += 1
                if line.sight == .blocked { seen = true }
                blocked = 0; quiet = 0
                continue
            }
            beats += 1
            switch line.sight {
            case .through: return seen ? .freed : .open
            case .blocked:
                seen = true; blocked += 1; quiet = 0
                if blocked >= Self.hold { return .denied }
            case .pending:
                quiet += 1; blocked = 0
                if quiet >= Self.calm { return seen ? .freed : .open }
            }
        }
        return seen ? .maybe : .open
    }

    /// Was ein Zustand der Leitung über die Erlaubnis sagt. Eine Absage vom anderen Ende heißt: Sie kam bis dorthin.
    nonisolated static func sight(_ state: NWConnection.State, _ reason: NWPath.UnsatisfiedReason?) -> Sight {
        switch state {
        case .ready: return .through
        case .waiting(let e), .failed(let e):
            if reason == .localNetworkDenied { return .blocked }
            switch e {
            case .dns(let code) where Int(code) == kDNSServiceErr_PolicyDenied: return .blocked
            case .posix(.ECONNREFUSED), .posix(.ECONNRESET): return .through
            default: return .pending
            }
        default: return .pending
        }
    }
}

/// Eine Leitung, an der sich die Erlaubnis zeigt (in Tests nachgebaut).
protocol AccessLine: AnyObject {
    var sight: LocalAccess.Sight { get }
    func close()
}

/// Verbindungsaufbau zu einem Nachbarn im WLAN, meist dem Router. Es wird nichts gesendet.
private final class ProbeLine: AccessLine, @unchecked Sendable {
    private let conn: NWConnection

    init(host: String) {
        conn = NWConnection(host: NWEndpoint.Host(host), port: 80, using: .tcp)
        conn.start(queue: .global())
    }

    var sight: LocalAccess.Sight { LocalAccess.sight(conn.state, conn.currentPath?.unsatisfiedReason) }
    func close() { conn.cancel() }
}
