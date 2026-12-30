import Foundation
import Network

/// Eigenes WLAN: Adresse, Nachbarn, private Bereiche. Ohne Multicast-Berechtigung (Hürde H2) suchen wir per Unicast.
enum LocalNet {
    /// IPv4-Adresse des iPhones im WLAN (en0), z. B. „192.168.178.23“.
    static func wifiAddress() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }
        for p in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let i = p.pointee
            guard i.ifa_addr.pointee.sa_family == UInt8(AF_INET), String(cString: i.ifa_name) == "en0" else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(i.ifa_addr, socklen_t(i.ifa_addr.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST)
            return String(cString: host)
        }
        return nil
    }

    /// Alle anderen Adressen im /24-Netz (1…254 ohne die eigene).
    static func neighbours(of address: String) -> [String] {
        let parts = address.split(separator: ".")
        guard parts.count == 4, let own = Int(parts[3]) else { return [] }
        let prefix = parts.prefix(3).joined(separator: ".")
        return (1...254).filter { $0 != own }.map { "\(prefix).\($0)" }
    }

    /// 10/8, 172.16/12, 192.168/16 – nur dort akzeptieren wir selbst ausgestellte Zertifikate.
    static func isPrivate(_ host: String) -> Bool {
        let p = host.split(separator: ".").compactMap { Int($0) }
        guard p.count == 4 else { return false }
        return p[0] == 10 || (p[0] == 172 && (16...31).contains(p[1])) || (p[0] == 192 && p[1] == 168)
    }

    /// Eingabe von Hand: Die deutsche Zahlentastatur hat ein Komma statt des Punkts. Alles andere fällt weg.
    static func typed(_ s: String) -> String {
        String(s.replacingOccurrences(of: ",", with: ".").filter { $0 == "." || ("0"..."9").contains($0) }.prefix(15))
    }

    static func isValidIPv4(_ s: String) -> Bool {
        let p = s.split(separator: ".", omittingEmptySubsequences: false)
        return p.count == 4 && p.allSatisfy { Int($0).map { (0...255).contains($0) } ?? false }
    }
}

/// Ein gefundener Fernseher (noch nicht gekoppelt).
struct FoundTV: Identifiable, Hashable {
    var id: String { host + brand.rawValue }
    let host: String
    let brand: TVBrand
    var name: String
    var model: String
    /// Feste Kennung des Geräts, falls die Marke sie verrät; bleibt gleich, auch wenn die Adresse wechselt.
    var serial: String? = nil

    /// Name und Marke für eine Zeile; steckt das eine schon im anderen („LG webOS“), steht es nur einmal da.
    var title: [String] {
        guard !name.isEmpty else { return [brand.name] }
        let a = name.lowercased(), b = brand.name.lowercased()
        return a.contains(b) || b.contains(a) ? [name] : [name, brand.name]
    }

    /// Namen, die jedes Gerät der Marke meldet, sagen nichts über dieses eine Gerät.
    static let commonNames: Set<String> = ["LG webOS", "Google TV", "Sony Bravia", "Roku", "Samsung", "Philips", ""]

    /// Wie verhält sich ein Fund zu den gespeicherten Fernsehern?
    enum Match: Equatable {
        case same(TVDevice)     // sicher derselbe, nur mit neuer Adresse
        case ask(TVDevice)      // könnte er sein: nachfragen
        case new
    }

    /// `silent`: gespeicherte Fernseher, die unter ihrer alten Adresse nicht mehr antworten.
    /// Antwortet der alte noch, ist der Fund ein anderes Gerät – außer die Kennung ist gleich.
    func match(_ known: [TVDevice], silent: Set<UUID>) -> Match {
        let own = known.filter { $0.brand == brand && brand != .demo }
        if let d = own.first(where: { $0.host == host }) { return .same(d) }
        if let serial, let d = own.first(where: { $0.serial == serial }) { return .same(d) }
        // Zwei verschiedene Kennungen: sicher zwei Geräte.
        let open = own.filter { silent.contains($0.id) && (serial == nil || $0.serial == nil) }
        let named = open.filter {
            (!Self.commonNames.contains(name) && ($0.ownName ?? $0.name) == name && $0.model == model) ||
            (Self.commonNames.contains(name) && !model.isEmpty && $0.model == model)
        }
        if named.count == 1 { return .same(named[0]) }
        return open.first.map(Match.ask) ?? .new
    }
}

/// Sucht Fernseher im eigenen WLAN: offene Steuer-Ports abfragen, dann Marke und Namen bestätigen.
enum TVFinder {
    /// Reihenfolge der Proben je Adresse.
    static let probes: [TVBrand] = [.roku, .samsung, .lg, .philips, .sony, .androidTV]

    /// Ist der Port offen? (TCP-Verbindungsaufbau, kurze Wartezeit.)
    /// `lines`: schreibt mit, was die Leitung über die Erlaubnis von iOS verrät.
    static func isOpen(host: String, port: UInt16, timeout: Double = 0.6, lines: SearchLines? = nil) async -> Bool {
        await withCheckedContinuation { cont in
            let conn = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: port)!, using: .tcp)
            let once = Once()
            conn.stateUpdateHandler = { state in
                if let lines { lines.note(host, LocalAccess.sight(state, conn.currentPath?.unsatisfiedReason)) }
                switch state {
                case .ready: if once.fire() { conn.cancel(); cont.resume(returning: true) }
                case .failed, .cancelled: if once.fire() { conn.cancel(); cont.resume(returning: false) }
                default: break
                }
            }
            conn.start(queue: .global())
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
                guard once.fire() else { return }
                if let lines { lines.note(host, LocalAccess.sight(conn.state, conn.currentPath?.unsatisfiedReason), ended: true) }
                conn.cancel(); cont.resume(returning: false)
            }
        }
    }

    /// Prüft eine Adresse (auch für „IP von Hand“).
    static func identify(host: String, prefer: TVBrand? = nil, only: TVBrand? = nil, lines: SearchLines? = nil) async -> FoundTV? {
        let order = only.map { [$0] } ?? prefer.map { p in [p] + probes.filter { $0 != p } } ?? probes
        // Alle Anschlüsse gleichzeitig: Eine leere Adresse kostet so einmal 0,6 s statt sechsmal.
        let open = await withTaskGroup(of: TVBrand?.self) { g -> Set<TVBrand> in
            for b in order { g.addTask { await isOpen(host: host, port: b.probePort, lines: lines) ? b : nil } }
            var out: Set<TVBrand> = []
            for await b in g { if let b { out.insert(b) } }
            return out
        }
        for brand in order where open.contains(brand) {
            guard let tv = await confirm(host: host, brand: brand) else { continue }
            // Philips mit Google TV: über Google steuern (die eigene Philips-Schnittstelle verlangt dort eine andere Kopplung).
            if tv.brand == .philips, await isOpen(host: host, port: TVBrand.androidTV.probePort) {
                return FoundTV(host: host, brand: .androidTV, name: tv.name, model: tv.model, serial: tv.serial)
            }
            return tv
        }
        return nil
    }

    /// Ganzes /24-Netz, in Paketen zu 24 Adressen gleichzeitig (mal sechs Anschlüsse; iOS erlaubt nicht beliebig viele).
    /// `only`: nur nach dieser Marke sehen (schnell, für die Suche nach einem umgezogenen Fernseher).
    /// `onFound`: jeder Treffer, sobald er da ist.
    static func scan(prefer: TVBrand? = nil, only: TVBrand? = nil, lines: SearchLines? = nil, onFound: (FoundTV) async -> Void = { _ in }) async -> [FoundTV] {
        guard let own = LocalNet.wifiAddress() else { return [] }
        let hosts = LocalNet.neighbours(of: own)
        var found: [FoundTV] = []
        for chunk in stride(from: 0, to: hosts.count, by: 24).map({ Array(hosts[$0..<min($0 + 24, hosts.count)]) }) {
            // Neu gestartet oder verlassen: nicht weiter das WLAN abfragen.
            if Task.isCancelled { break }
            await withTaskGroup(of: FoundTV?.self) { g in
                for h in chunk { g.addTask { await identify(host: h, prefer: prefer, only: only, lines: lines) } }
                for await r in g { if let r { found.append(r); await onFound(r) } }
            }
        }
        return sortFound(found, prefer: prefer)
    }

    /// Erwartete Marke zuerst, sonst nach Adresse.
    static func sortFound(_ list: [FoundTV], prefer: TVBrand?) -> [FoundTV] {
        list.sorted { a, b in
            let pa = a.brand == prefer, pb = b.brand == prefer
            if pa != pb { return pa }
            return a.host.compare(b.host, options: .numeric) == .orderedAscending
        }
    }

    /// Bestätigt Marke und liest Namen/Modell, wo die Marke das ohne Kopplung verrät. Ein offener Port allein genügt nicht:
    /// Router, Drucker und Netzspeicher dürfen nie als Fernseher erscheinen. `base` nur für Tests.
    static func confirm(host: String, brand: TVBrand, base: String? = nil) async -> FoundTV? {
        switch brand {
        case .roku:
            guard let u = URL(string: "\(base ?? "http://\(host):8060")/query/device-info"),
                  case let (d, _)? = try? await LocalTrust.session.data(from: u), let s = String(data: d, encoding: .utf8),
                  s.contains("<device-info") else { return nil }
            return FoundTV(host: host, brand: .roku, name: XMLTag.value("user-device-name", in: s) ?? XMLTag.value("friendly-device-name", in: s) ?? "Roku",
                           model: XMLTag.value("model-name", in: s) ?? "", serial: XMLTag.value("serial-number", in: s))
        case .samsung:
            guard let u = URL(string: "\(base ?? "http://\(host):8001")/api/v2/"),
                  case let (d, _)? = try? await LocalTrust.session.data(from: u),
                  let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                  let dev = o["device"] as? [String: Any] else { return nil }
            return FoundTV(host: host, brand: .samsung, name: (dev["name"] as? String) ?? "Samsung", model: (dev["modelName"] as? String) ?? "",
                           serial: (dev["duid"] as? String) ?? (dev["id"] as? String))
        case .lg:
            // „hello“ beantwortet webOS auch ohne Kopplung.
            guard let u = URL(string: base ?? "wss://\(host):3001") else { return nil }
            let ws = TVSocket(url: u)
            defer { ws.close() }
            do {
                try await ws.start()
                try await ws.send(#"{"type":"hello","id":"hello_0"}"#)
            } catch { return nil }
            guard let m = try? await ws.wait(seconds: 3, { $0.object["id"] as? String == "hello_0" }),
                  m.object["type"] as? String == "hello" else { return nil }
            return FoundTV(host: host, brand: .lg, name: "LG webOS", model: "", serial: m.payload["deviceUUID"] as? String)
        case .philips:
            guard let o = try? await PhilipsClient.system(base: base ?? "http://\(host):1925").info else { return nil }
            return FoundTV(host: host, brand: .philips, name: (o["name"] as? String) ?? "Philips", model: (o["model"] as? String) ?? "")
        case .sony:
            guard let result = try? await SonyClient.call(base: base ?? "http://\(host)", service: "system", method: "getInterfaceInformation", psk: nil),
                  let info = result.first as? [String: Any],
                  (info["productName"] as? String ?? "").uppercased().contains("BRAVIA") else { return nil }
            return FoundTV(host: host, brand: .sony, name: "Sony Bravia", model: info["modelName"] as? String ?? "")
        case .androidTV:
            // Port 6466 offen = Google TV / Android TV (Sony wird vorher über /sony/system erkannt).
            return FoundTV(host: host, brand: .androidTV, name: "Google TV", model: "")
        case .demo:
            return nil
        }
    }
}

enum XMLTag {
    static func value(_ tag: String, in s: String) -> String? {
        guard let a = s.range(of: "<\(tag)>"), let b = s.range(of: "</\(tag)>", range: a.upperBound..<s.endIndex) else { return nil }
        let v = s[a.upperBound..<b.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        return v.isEmpty ? nil : plain(v)
    }

    /// „Mom &amp; Dad&apos;s TV“ heißt „Mom & Dad's TV“. „&amp;“ zuletzt, sonst würde Umschriebenes zweimal gelesen.
    static func plain(_ s: String) -> String {
        [("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&apos;", "'"), ("&#39;", "'"), ("&amp;", "&")]
            .reduce(s) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }
}

/// Einmal-Schalter für Rückrufe aus mehreren Warteschlangen.
final class Once: @unchecked Sendable {
    private var done = false
    private let lock = NSLock()
    func fire() -> Bool { lock.lock(); defer { lock.unlock() }; if done { return false }; done = true; return true }
}

/// Verbindungs-Prüfung in 4 Klartext-Zeilen (SOLL V2). Reine Auswertung ist testbar (`evaluate`).
struct ConnectionCheck: Equatable {
    enum Status: Equatable { case ok, warn, fail, pending }
    /// `detailKey` nur, wo etwas zu tun ist.
    struct Line: Equatable { let key: String; let status: Status; var detailKey: String? = nil; var ms: Int? = nil }

    /// Was der Fernseher zum Zugriff sagt. `unclear`: keine brauchbare Antwort, er wacht vielleicht gerade auf.
    enum Access: Equatable {
        case ok, denied, unpaired, unsupported, unclear
        /// Er antwortet, hat aber noch keine Taste angenommen: nichts behaupten.
        case untested

        init(after e: TVError) {
            self = switch e {
            case .denied: .denied
            case .needsPairing: .unpaired
            case .unsupportedModel: .unsupported
            default: .unclear
            }
        }

        /// Der Satz dazu (nil: alles gut).
        var detailKey: String? {
            switch self {
            case .ok: nil
            case .denied: "check.allow.fail"
            case .unpaired: "check.allow.pending"
            case .unsupported: "err.model"
            case .unclear: "err.timeout"
            case .untested: "check.allow.try"
            }
        }
    }

    var lines: [Line]
    /// Hilft nur neu koppeln? Bei einer unklaren Antwort nie.
    var needsPairing = false
    /// Fehlt nur noch eine angenommene Taste?
    var needsKey = false
    /// iOS lässt Zapuno (vielleicht) nicht ins lokale Netzwerk: Der nächste Schritt sind die Einstellungen.
    var needsSettings = false
    /// Die Verbindung steht, aber der Fernseher sagt selbst, dass er aus ist.
    private(set) var isOff = false
    /// Die Verbindung steht. Er galt als aus und sagt nicht, ob er inzwischen an ist.
    private(set) var isUnsure = false

    /// Nur, wo sonst „bereit“ stünde: Ein anderer nächster Schritt geht vor.
    func whileUnsure() -> ConnectionCheck {
        var c = self
        c.isUnsure = allGood
        return c
    }

    /// Aus: nie „bereit“ und keine Testtaste, der nächste Schritt ist das Einschalten.
    func whileOff() -> ConnectionCheck {
        var c = self
        c.isOff = true
        c.needsKey = false
        c.lines = lines.map { $0.key == "check.allow" ? Line(key: $0.key, status: $0.status, ms: $0.ms) : $0 }
        return c
    }

    /// 1 gleiches WLAN · 2 Fernseher erreichbar · 3 Zugriff erlaubt · 4 Antwortzeit. Der erste Fehler bestimmt den nächsten Schritt.
    /// `closed`: der Satz, falls es an der Erlaubnis „Lokales Netzwerk“ liegt.
    static func evaluate(onWifi: Bool, sameSubnet: Bool, reachable: Bool, access: Access, ms: Int?, closed: String? = nil) -> ConnectionCheck {
        var l: [Line] = []
        l.append(Line(key: "check.wifi", status: onWifi && sameSubnet ? .ok : .fail,
                      detailKey: !onWifi ? "check.wifi.off" : (sameSubnet ? nil : "check.wifi.other")))
        guard onWifi && sameSubnet else { return ConnectionCheck(lines: l + pending(from: 2)) }
        l.append(Line(key: "check.reach", status: reachable ? .ok : .fail, detailKey: reachable ? nil : closed ?? "check.reach.fail"))
        guard reachable else { return ConnectionCheck(lines: l + pending(from: 3), needsSettings: closed != nil) }
        if access == .untested {
            return ConnectionCheck(lines: l + [Line(key: "check.allow", status: .pending, detailKey: access.detailKey)] + pending(from: 4), needsKey: true)
        }
        guard access == .ok else {
            return ConnectionCheck(lines: l + [Line(key: "check.allow", status: .fail, detailKey: access.detailKey)] + pending(from: 4),
                                   needsPairing: access == .denied || access == .unpaired)
        }
        l.append(Line(key: "check.allow", status: .ok))
        let fast = (ms ?? 9999) < 250
        l.append(Line(key: "check.speed", status: fast ? .ok : .warn, detailKey: fast ? nil : "check.speed.slow", ms: ms))
        return ConnectionCheck(lines: l)
    }

    /// Noch kein Fernseher gespeichert: Es gibt nichts zu prüfen außer dem WLAN.
    static func withoutTV(onWifi: Bool) -> ConnectionCheck {
        guard onWifi else { return evaluate(onWifi: false, sameSubnet: false, reachable: false, access: .unclear, ms: nil) }
        return ConnectionCheck(lines: [Line(key: "check.wifi", status: .pending), Line(key: "check.reach", status: .fail, detailKey: "err.none")] + pending(from: 3))
    }

    private static func pending(from n: Int) -> [Line] {
        ["check.wifi", "check.reach", "check.allow", "check.speed"].dropFirst(n - 1).map { Line(key: $0, status: .pending) }
    }

    /// Der nächste Schritt für den Nutzer: Detail-Text der ersten nicht-grünen Zeile.
    var nextStepKey: String? { isOff ? "tafel.turnOn" : isUnsure ? "check.unsure" : lines.first { $0.status != .ok && $0.detailKey != nil }?.detailKey }
    var allGood: Bool { !isOff && !isUnsure && lines.allSatisfy { $0.status == .ok } }
}
