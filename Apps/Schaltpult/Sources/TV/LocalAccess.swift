import CFNetwork
import Foundation
import Network
import Observation
import UIKit
import dnssd

/// Lässt iOS Zapuno ins lokale Netzwerk? Eine Abfrage dafür gibt es nicht (Apple, TN3179). Es verrät sich nur an einer Leitung: Fehlt die
/// Erlaubnis, bleibt sie stehen (`waiting`) und nennt `localNetworkDenied`. Genauso sieht es aber aus, solange die Frage von iOS noch offen ist.
/// Darum gilt sie erst als abgelehnt, wenn das zwei Sekunden am Stück so bleibt, während die App vorn ist: Steht eine Frage da, ist sie es nicht.
/// Ausgenommen sind laut TN3179 der DNS-Server und ein Proxy im eigenen Netz, zu Hause also meist der Router: Eine Leitung zu ihm kommt auch
/// ohne Erlaubnis durch und beweist nichts (`HomeNet.proves`).
/// Der Simulator kennt diese Erlaubnis nicht.
@MainActor
@Observable
final class LocalAccess {
    /// Was eine Leitung gerade sagt.
    enum Sight: Equatable, Sendable { case pending, blocked, through }
    /// `freed`: eben erst erlaubt, ein neuer Versuch lohnt sich. `maybe`: iOS hat gesperrt, aber nicht durchgehend: nur vorsichtig nennen.
    enum Verdict: Equatable, Sendable { case open, freed, maybe, denied }

    /// Woran nachgesehen wird.
    enum Target: Hashable, Sendable {
        /// Der gemeinte Fernseher selbst.
        case tv(host: String, port: UInt16)
        /// Kein bestimmter: ein paar Nachbarn im WLAN.
        case neighbours
        /// Die Leitungen, die die laufende Suche ohnehin zu allen Nachbarn aufbaut.
        case search

        static func device(_ d: TVDevice) -> Target { .tv(host: d.host, port: d.brand.probePort) }
        static func found(_ tv: FoundTV) -> Target { .tv(host: tv.host, port: tv.brand.probePort) }
        /// Adresse von Hand: Die Marke ist nicht bekannt, für die Erlaubnis ist der Anschluss gleich.
        static func address(_ host: String) -> Target { .tv(host: host, port: 80) }
    }

    /// Letzter Stand; nie `freed`.
    private(set) var verdict: Verdict = .open
    /// Liegt es sicher oder vielleicht an der Erlaubnis?
    var isClosed: Bool { verdict != .open }
    /// Hat ein Gerät geantwortet, das ohne Erlaubnis nicht erreichbar wäre? Sonst ist `open` nur „nichts Gegenteiliges gehört“.
    var isProven: Bool { lines.isProven }

    /// Der Satz dazu; sonst der übliche.
    func key(or usual: String) -> String {
        switch verdict {
        case .denied: "err.access"
        case .maybe: "err.access.maybe"
        case .open, .freed: usual
        }
    }

    /// Was die Leitungen der Suche zeigen (`TVFinder.isOpen` schreibt mit).
    @ObservationIgnored let lines: SearchLines

    // Nur Tests setzen andere Werte ein.
    /// nil: kein WLAN, dann sagt eine Leitung nichts über die Erlaubnis.
    @ObservationIgnored var home: () -> HomeNet? = { HomeNet.current() }
    @ObservationIgnored var dial: (String, UInt16) -> (any AccessLine)? = { host, port in
        #if targetEnvironment(simulator)
        return nil
        #else
        return ProbeLine(host: host, port: port)
        #endif
    }
    @ObservationIgnored var watch: () -> (any AccessLine)?
    @ObservationIgnored var isInFront: @MainActor () -> Bool = { UIApplication.shared.applicationState == .active }
    @ObservationIgnored var rest: () async -> Void = { try? await Task.sleep(for: .milliseconds(100)) }

    /// In Zehntelsekunden: so lange gesperrt heißt abgelehnt, so lange nichts gehört heißt nicht gesperrt, so lange wird höchstens gefragt.
    static let hold = 20, calm = 8, limit = 40
    /// So lange darf die Frage von iOS offen bleiben (60 s).
    static let patience = 600

    @ObservationIgnored private var asking: [Target: Task<Verdict, Never>] = [:]

    init() {
        let made = SearchLines()
        lines = made
        watch = {
            #if targetEnvironment(simulator)
            return nil
            #else
            return made
            #endif
        }
    }

    /// Fragt nach, wenn etwas im WLAN nicht antwortet. Zwei gleiche Fragen zugleich bekommen dieselbe Antwort.
    @discardableResult
    func ask(_ target: Target) async -> Verdict {
        if let running = asking[target] { return await running.value }
        let task = Task { await look(target) }
        asking[target] = task
        let answer = await task.value
        asking[target] = nil
        verdict = answer == .freed ? .open : answer
        return answer
    }

    /// Dieses Gerät hat geantwortet. Der Router täte das auch ohne Erlaubnis.
    func opened(_ host: String) {
        if verdict != .open { verdict = .open }
        if !isProven, home()?.proves(host) == true { lines.settle(true) }
    }

    /// Eine Suche beginnt: Was ihre Leitungen zeigen, zählt ab jetzt.
    func beginSearch() { lines.begin(home()) }

    /// Nur für Bildschirmfotos.
    func shot(_ v: Verdict) { if ShotArgs.isActive { verdict = v } }

    private struct Watched { let line: any AccessLine, proves: Bool }

    private func open(_ target: Target, in home: HomeNet) -> [Watched] {
        func near() -> [Watched] { home.sample.compactMap { dial($0, 80) }.map { Watched(line: $0, proves: true) } }
        switch target {
        case .search: return watch().map { [Watched(line: $0, proves: true)] } ?? []
        case .neighbours: return near()
        case .tv(let host, let port):
            guard let line = dial(host, port) else { return [] }
            // Unter der Adresse des Routers käme die Leitung auch ohne Erlaubnis durch: Dann zählen dazu die Nachbarn.
            let proves = home.proves(host)
            return [Watched(line: line, proves: proves)] + (proves ? [] : near())
        }
    }

    /// Nennt eine einzige Leitung die fehlende Erlaubnis, gilt das für alle: Eine andere kann ausgenommen sein.
    private static func sight(of all: [Watched]) -> Sight {
        if all.contains(where: { $0.line.sight == .blocked }) { return .blocked }
        return all.contains { $0.proves && $0.line.sight == .through } ? .through : .pending
    }

    private func look(_ target: Target) async -> Verdict {
        guard let home = self.home() else { return .open }
        let all = open(target, in: home)
        guard !all.isEmpty else { return .open }
        defer { for w in all { w.line.close() } }
        var beats = 0, blocked = 0, quiet = 0, away = 0, seen = false
        while beats < Self.limit && away < Self.patience {
            await rest()
            let sight = Self.sight(of: all)
            // Die Frage von iOS steht über der App, oder sie liegt im Hintergrund: Das zählt nicht.
            guard isInFront() else {
                away += 1
                if sight == .blocked { seen = true }
                blocked = 0; quiet = 0
                continue
            }
            beats += 1
            switch sight {
            case .through:
                lines.settle(true)
                return seen ? .freed : .open
            case .blocked:
                lines.settle(false)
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

/// Das eigene WLAN: Wer darin beweist die Erlaubnis?
struct HomeNet: Equatable, Sendable {
    /// Adresse des iPhones.
    let own: String
    /// Router und Proxy, soweit iOS sie nennt. Den DNS-Server verrät es Apps nicht; zu Hause ist es fast immer der Router.
    var exempt: Set<String> = []

    /// Antwortet dieses Gerät, ist die Erlaubnis da. Router (auch die üblichen Adressen .1 und .254) und Adressen außerhalb des WLANs beweisen nichts.
    func proves(_ host: String) -> Bool {
        let a = own.split(separator: "."), b = host.split(separator: ".")
        guard a.count == 4, b.count == 4, a.prefix(3) == b.prefix(3), host != own else { return false }
        return b[3] != "1" && b[3] != "254" && !exempt.contains(host)
    }

    /// Ein paar Nachbarn, die nächsten zuerst. Ob dort jemand ist, spielt keine Rolle: iOS sperrt schon die Leitung dorthin.
    var sample: [String] {
        let me = own.split(separator: ".").last.flatMap { Int($0) } ?? 0
        let last = { (host: String) in host.split(separator: ".").last.flatMap { Int($0) } ?? 0 }
        return Array(LocalNet.neighbours(of: own).filter(proves).sorted { abs(last($0) - me) < abs(last($1) - me) }.prefix(6))
    }

    static func current() -> HomeNet? {
        // Gleich anstoßen: Den Router kennt er erst einen Augenblick später.
        let path = monitor.currentPath
        guard let own = LocalNet.wifiAddress() else { return nil }
        let routers = path.gateways.compactMap { end -> String? in
            guard case .hostPort(let host, _) = end, case .ipv4(let address) = host else { return nil }
            return address.rawValue.map { "\($0)" }.joined(separator: ".")
        }
        let settings = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any]
        let proxies = ["HTTPProxy", "HTTPSProxy"].compactMap { settings?[$0] as? String }
        return HomeNet(own: own, exempt: Set(routers + proxies))
    }

    private static let monitor: NWPathMonitor = {
        let m = NWPathMonitor(requiredInterfaceType: .wifi)
        m.start(queue: .global(qos: .utility))
        return m
    }()
}

/// Eine Leitung, an der sich die Erlaubnis zeigt (in Tests nachgebaut).
protocol AccessLine: AnyObject {
    var sight: LocalAccess.Sight { get }
    func close()
}

/// Alle Leitungen der Suche als eine. Gesperrt bleibt es, bis eine Leitung zu einem Nachbarn ohne Sperre zu Ende ging.
final class SearchLines: AccessLine, @unchecked Sendable {
    private let lock = NSLock()
    private var home: HomeNet?
    private var blocked = false
    private var heard = false
    private var proven = false

    var sight: LocalAccess.Sight { locked { blocked ? .blocked : (heard ? .through : .pending) } }
    var isProven: Bool { locked { proven } }

    func begin(_ home: HomeNet?) { locked { self.home = home; blocked = false; heard = false } }

    /// Eine Leitung hat etwas gezeigt. `ended`: Ihre Zeit ist um.
    func note(_ host: String, _ sight: LocalAccess.Sight, ended: Bool = false) {
        lock.lock()
        defer { lock.unlock() }
        if sight == .blocked { blocked = true; heard = false; proven = false; return }
        guard home?.proves(host) == true else { return }
        // Kommt nur eine durch, während andere gesperrt sind, ist sie ausgenommen.
        if sight == .through { if !blocked { heard = true; proven = true } } else if ended { blocked = false }
    }

    /// Anderswo bewiesen oder widerlegt.
    func settle(_ yes: Bool) { locked { proven = yes } }

    func close() {}

    private func locked<R>(_ work: () -> R) -> R { lock.lock(); defer { lock.unlock() }; return work() }
}

/// Verbindungsaufbau zu einem Gerät im WLAN. Es wird nichts gesendet.
private final class ProbeLine: AccessLine, @unchecked Sendable {
    private let conn: NWConnection

    init(host: String, port: UInt16) {
        conn = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: port) ?? 80, using: .tcp)
        conn.start(queue: .global())
    }

    var sight: LocalAccess.Sight { LocalAccess.sight(conn.state, conn.currentPath?.unsatisfiedReason) }
    func close() { conn.cancel() }
}
