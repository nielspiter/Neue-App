import Foundation
import Security

/// Steuert einen Fernseher über das eigene WLAN. Befehle gehen nie ins Internet (SOLL 10).
protocol TVClient: AnyObject {
    var device: TVDevice { get }
    /// Verbinden bzw. koppeln. Bei Samsung/LG erscheint dabei „Zulassen?“ am Fernseher.
    /// `anew`: neu koppeln, den gespeicherten Schlüssel übergehen. Er bleibt liegen, bis ein neuer da ist.
    func connect(anew: Bool) async throws
    func send(_ key: TVKey) async throws
    /// Text an den Fernseher (Suche in Apps). Nicht jede App nimmt Text an (Hinweis in der Oberfläche).
    func type(_ text: String) async throws
    /// Nimmt der Fernseher Befehle wirklich an? (Verbindungs-Prüfung)
    func verify() async throws
    /// Installierte Apps und Start per Kennung (nur Marken mit `TVBrand.hasApps`).
    func apps() async throws -> [TVApp]
    func launch(_ id: String) async throws
    /// Aktuelle Lautstärke; nil, wenn die Marke sie nicht verrät.
    func volume() async throws -> TVVolume?
    /// Ist er an? nil, wenn die Marke es nicht verrät oder keine brauchbare Antwort kommt.
    func isOn() async throws -> Bool?
    /// Name des laufenden Senders, sonst seine Nummer; nil, wenn er es nicht verrät oder gerade kein Sender läuft (nur `TVBrand.tellsStation`).
    func station() async throws -> String?
    /// Kann er sofort gefragt werden, ohne erst eine Leitung aufzubauen?
    func isReady() async -> Bool
    func disconnect()
}

extension TVClient {
    func connect() async throws { try await connect(anew: false) }
    func verify() async throws { try await connect() }
    func apps() async throws -> [TVApp] { throw TVError.unsupportedKey }
    func launch(_ id: String) async throws { throw TVError.unsupportedKey }
    func volume() async throws -> TVVolume? { nil }
    func isOn() async throws -> Bool? { nil }
    func station() async throws -> String? { nil }
    func isReady() async -> Bool { true }
}

/// Ein Sender, wie der Fernseher ihn nennt.
enum StationName {
    static func of(_ name: Any?, number: Any?) -> String? {
        guard let text = word(name) ?? word(number) else { return nil }
        return String(text.prefix(20))
    }

    private static func word(_ value: Any?) -> String? {
        if let n = value as? Int { return "\(n)" }
        let text = (value as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }
}

/// Eine App auf dem Fernseher.
struct TVApp: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
}

/// Lautstärke, wie der Fernseher sie meldet.
struct TVVolume: Equatable, Sendable {
    var level: Int
    var max: Int
    var muted = false
    /// Füllstand 0…1.
    var share: Double { max > 0 ? Swift.min(1, Swift.max(0, Double(level) / Double(max))) : 0 }
}

enum TVClients {
    static func make(for device: TVDevice, pin: String? = nil) -> TVClient {
        switch device.brand {
        case .roku: RokuClient(device: device)
        case .samsung: SamsungClient(device: device)
        case .lg: LGClient(device: device)
        case .sony: SonyClient(device: device, psk: pin ?? PairingStore.secret(for: device) ?? "")
        case .philips: PhilipsClient(device: device)
        case .androidTV: AndroidTVClient(device: device)
        case .demo: DemoClient(device: device)
        }
    }
}

/// Kopplungs-Schlüssel (Samsung-Token, LG client-key, Sony-PSK) im Schlüsselbund, nur auf diesem Gerät.
enum PairingStore {
    private static let service = "schaltpult.pairing"

    static func secret(for d: TVDevice) -> String? {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                kSecAttrAccount as String: d.id.uuidString, kSecReturnData as String: true,
                                kSecMatchLimit as String: kSecMatchLimitOne]
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func save(_ value: String, for d: TVDevice) {
        let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                                   kSecAttrAccount as String: d.id.uuidString]
        SecItemDelete(base as CFDictionary)
        var add = base
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(add as CFDictionary, nil)
    }

    static func remove(for d: TVDevice) {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service,
                       kSecAttrAccount as String: d.id.uuidString] as CFDictionary)
    }

    /// „Alle Daten löschen“: auch Schlüssel aus einer früheren Installation, deren Fernseher in keiner Liste mehr stehen.
    static func removeAll() {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service] as CFDictionary)
    }
}

/// Fernseher im eigenen Netz haben selbst ausgestellte Zertifikate. Nur für private Adressen akzeptiert.
final class LocalTrust: NSObject, URLSessionDelegate {
    static let shared = LocalTrust()
    static let session = URLSession(configuration: {
        let c = URLSessionConfiguration.ephemeral
        c.timeoutIntervalForRequest = 4
        return c
    }(), delegate: LocalTrust.shared, delegateQueue: nil)

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
           LocalNet.isPrivate(challenge.protectionSpace.host), let trust = challenge.protectionSpace.serverTrust {
            completionHandler(.useCredential, URLCredential(trust: trust))
        } else {
            completionHandler(.performDefaultHandling, nil)
        }
    }
}

/// HTTP im eigenen Netz: Antwort und Status, Netzfehler als `.notReachable`.
enum LocalHTTP {
    static func data(for r: URLRequest) async throws -> (Data, Int) {
        do {
            let (d, resp) = try await LocalTrust.session.data(for: r)
            return (d, (resp as? HTTPURLResponse)?.statusCode ?? 0)
        } catch {
            // Abgerissen oder ohne Antwort: Die Anfrage kann trotzdem angekommen sein.
            let lost: Set<URLError.Code> = [.networkConnectionLost, .timedOut, .badServerResponse, .cannotParseResponse]
            if let e = error as? URLError, lost.contains(e.code) { KeyAge.trace?.maybeSent = true }
            throw TVError.notReachable
        }
    }
}

// MARK: Roku (External Control Protocol, ohne Kopplung)

final class RokuClient: TVClient {
    let device: TVDevice
    private let base: String

    /// `base` nur für Tests (nachgebauter Fernseher).
    init(device: TVDevice, base: String? = nil) {
        self.device = device
        self.base = base ?? "http://\(device.host):8060"
    }

    private func url(_ path: String) -> URL? { URL(string: "\(base)/\(path)") }

    func connect(anew: Bool) async throws {
        guard let u = url("query/device-info") else { throw TVError.notReachable }
        let (_, status) = try await LocalHTTP.data(for: URLRequest(url: u))
        if status == 401 || status == 403 { throw TVError.denied }
        if status >= 400 { throw TVError.protocolError("\(status)") }
    }

    func send(_ key: TVKey) async throws {
        guard let name = Keymap.roku(key) else { throw TVError.unsupportedKey }
        try await post("keypress/\(name)")
    }

    func type(_ text: String) async throws {
        for ch in text {
            let enc = String(ch).addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
            try await post("keypress/Lit_\(enc)")
        }
    }

    /// Installierte Kanäle/Apps (für den App-Starter) und Start per Kennung.
    func apps() async throws -> [TVApp] {
        guard let u = url("query/apps") else { return [] }
        let (data, status) = try await LocalHTTP.data(for: URLRequest(url: u))
        if status == 401 || status == 403 { throw TVError.denied }
        return RokuApps.parse(data).map { TVApp(id: $0.id, name: $0.name) }
    }

    func launch(_ id: String) async throws { try await post("launch/\(id)") }

    private func post(_ path: String) async throws {
        guard let u = url(path) else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        try KeyAge.check()
        let (_, status) = try await LocalHTTP.data(for: r)
        if status == 401 || status == 403 { throw TVError.denied }
        if status == 404 { throw TVError.unsupportedKey }
        if status >= 400 { throw TVError.protocolError("\(status)") }
    }

    func disconnect() {}
}

/// Liest <app id="12">Netflix</app> aus der Roku-Antwort.
enum RokuApps {
    static func parse(_ data: Data) -> [(id: String, name: String)] {
        guard let s = String(data: data, encoding: .utf8) else { return [] }
        var out: [(String, String)] = []
        var rest = s[...]
        while let r = rest.range(of: "<app id=\"") {
            rest = rest[r.upperBound...]
            guard let q = rest.firstIndex(of: "\""), let gt = rest.firstIndex(of: ">"),
                  let end = rest.range(of: "</app>") else { break }
            let id = String(rest[..<q])
            let name = XMLTag.plain(String(rest[rest.index(after: gt)..<end.lowerBound]))
            out.append((id, name))
            rest = rest[end.upperBound...]
        }
        return out
    }
}

// MARK: Samsung (Tizen, WebSocket mit Token)

final class SamsungClient: TVClient {
    let device: TVDevice
    private let base: String
    private let secret: (TVDevice) -> String?
    private let line: (URL) -> any TVLine
    private var socket: (any TVLine)?
    /// Wie oft er hintereinander trotz stehender Leitung geschwiegen hat.
    private var silences = 0

    /// `base`, `secret` und `line` nur für Tests (nachgebauter Fernseher, Schlüssel ohne Schlüsselbund, Leitung ohne Netz).
    init(device: TVDevice, base: String? = nil, secret: @escaping (TVDevice) -> String? = { PairingStore.secret(for: $0) },
         line: @escaping (URL) -> any TVLine = { TVSocket(url: $0) }) {
        self.device = device
        self.line = line
        self.secret = secret
        self.base = base ?? "wss://\(device.host):8002"
    }

    static let appName = "Zapuno"

    static func url(host: String, token: String?) -> URL? { url(base: "wss://\(host):8002", token: token) }

    static func url(base: String, token: String?) -> URL? {
        let name = Data(appName.utf8).base64EncodedString()
        var s = "\(base)/api/v2/channels/samsung.remote.control?name=\(name)"
        if let token, !token.isEmpty { s += "&token=\(token)" }
        return URL(string: s)
    }

    static func keyMessage(_ code: String) -> String {
        #"{"method":"ms.remote.control","params":{"Cmd":"Click","DataOfCmd":"\#(code)","Option":"false","TypeOfRemote":"SendRemoteKey"}}"#
    }

    static func textMessage(_ text: String) -> String {
        let b64 = Data(text.utf8).base64EncodedString()
        return #"{"method":"ms.remote.control","params":{"Cmd":"\#(b64)","DataOfCmd":"base64","TypeOfRemote":"SendInputString"}}"#
    }

    static let appListMessage = #"{"method":"ms.channel.emit","params":{"event":"ed.installedApp.get","to":"host"}}"#

    static func launchMessage(_ id: String) -> String {
        #"{"method":"ms.channel.emit","params":{"event":"ed.apps.launch","to":"host","data":{"appId":"\#(id)","action_type":"DEEP_LINK"}}}"#
    }

    /// Antwort „ms.channel.connect“ enthält beim ersten Mal den Token (nach „Zulassen“ am Fernseher).
    static func token(from message: String) -> String? {
        let o = TVMessage(text: message).object
        guard (o["event"] as? String) == "ms.channel.connect", let data = o["data"] as? [String: Any] else { return nil }
        return data["token"] as? String
    }

    func connect(anew: Bool) async throws {
        disconnect()
        let known = anew ? nil : secret(device)
        guard let u = Self.url(base: base, token: known) else { throw TVError.notReachable }
        let ws = line(u)
        try await ws.start()
        do {
            // Beim ersten Mal bis zu 45 s warten, solange am Fernseher „Zulassen“ steht. Danach antwortet er sofort.
            let msg: TVMessage
            do {
                msg = try await ws.wait(seconds: known == nil ? 45 : 6) { m in
                    let e = m.object["event"] as? String ?? ""
                    return ["ms.channel.connect", "ms.channel.unauthorized", "ms.channel.timeOut"].contains(e)
                }
            } catch TVError.timeout where known != nil && !Task.isCancelled {
                // Leitung steht, aber er meldet sich nicht: Einmal kann er gerade aufwachen. Schweigt er wieder,
                // kennt er den Schlüssel nicht mehr und fragt „Zulassen?“.
                silences += 1
                throw silences > 1 ? TVError.needsPairing : TVError.timeout
            }
            silences = 0
            switch msg.object["event"] as? String {
            case "ms.channel.unauthorized": throw TVError.denied
            case "ms.channel.timeOut": throw TVError.timeout
            default: break
            }
            // Ältere Geräte geben keinen Token aus: „schon gekoppelt“ trotzdem merken.
            if let t = Self.token(from: msg.text) { PairingStore.save(t, for: device) } else if known == nil { PairingStore.save("", for: device) }
        } catch {
            ws.close()
            throw error
        }
        socket = ws
    }

    func verify() async throws { _ = try await ready() }

    func send(_ key: TVKey) async throws {
        guard let code = Keymap.samsung(key) else { throw TVError.unsupportedKey }
        // Ein/Aus schaltet um: Ob die erste ankam, ist nach einem Abriss unklar, und eine zweite schaltete ihn wieder ein.
        try await write(Self.keyMessage(code), repeats: key != .power)
    }

    func type(_ text: String) async throws { try await write(Self.textMessage(text)) }

    /// Installierte Apps. Manche neueren Geräte antworten darauf nicht (dann `.timeout`).
    func apps() async throws -> [TVApp] {
        try await write(Self.appListMessage)
        guard let ws = socket else { throw TVError.notReachable }
        let m = try await ws.wait(seconds: 6) { $0.object["event"] as? String == "ed.installedApp.get" }
        let list = (m.object["data"] as? [String: Any])?["data"] as? [[String: Any]] ?? []
        return list.compactMap { a in
            guard let id = a["appId"] as? String, let name = a["name"] as? String else { return nil }
            return TVApp(id: id, name: name)
        }
    }

    func launch(_ id: String) async throws { try await write(Self.launchMessage(id)) }

    private func ready() async throws -> any TVLine {
        if let s = socket, await s.alive() { return s }
        try await connect()
        guard let s = socket else { throw TVError.notReachable }
        return s
    }

    /// Über die bestehende Leitung senden; ist sie inzwischen tot, genau einmal neu verbinden und die Taste wiederholen.
    private func write(_ s: String, repeats: Bool = true) async throws {
        if let ws = socket, await ws.alive() {
            try KeyAge.check()
            do { try await ws.send(s); return } catch {
                KeyAge.trace?.maybeSent = true
                disconnect()
                if !repeats { throw error }
            }
        }
        let ws = try await ready()
        try KeyAge.check()
        do { try await ws.send(s) } catch {
            KeyAge.trace?.maybeSent = true
            throw error
        }
    }

    func disconnect() { socket?.close(); socket = nil }
}

/// Hat sich Zapuno bei diesem LG mit dem Recht gekoppelt, den laufenden Sender zu lesen? Ältere Kopplungen kennen es nicht: Sie melden sich
/// mit der Liste an, mit der sie zugelassen wurden, sonst fragte er für eine bloße Anzeige noch einmal „Zulassen?“.
enum StationRight: String {
    case given
    /// Er lehnt nur diese Frage ab: nicht mehr stellen. Gekoppelt bleibt er.
    case refused

    private static func key(_ d: TVDevice) -> String { "schaltpult.lgStation.\(d.id.uuidString)" }
    static func of(_ d: TVDevice, _ defaults: UserDefaults) -> StationRight? { defaults.string(forKey: key(d)).flatMap { StationRight(rawValue: $0) } }
    func save(_ d: TVDevice, _ defaults: UserDefaults) { defaults.set(rawValue, forKey: Self.key(d)) }
    static func forget(_ d: TVDevice, _ defaults: UserDefaults) { defaults.removeObject(forKey: key(d)) }
}

// MARK: LG webOS (SSAP über WebSocket, client-key nach „Zulassen“)

final class LGClient: TVClient {
    let device: TVDevice
    private let base: String
    private let secret: (TVDevice) -> String?
    private let line: (URL) -> any TVLine
    private let defaults: UserDefaults
    private var socket: (any TVLine)?
    private var pointer: (any TVLine)?
    private var counter = 0

    /// `base`, `secret`, `line` und `defaults` nur für Tests (nachgebauter Fernseher, Schlüssel ohne Schlüsselbund, Leitung ohne Netz).
    init(device: TVDevice, base: String? = nil, secret: @escaping (TVDevice) -> String? = { PairingStore.secret(for: $0) },
         line: @escaping (URL) -> any TVLine = { TVSocket(url: $0) }, defaults: UserDefaults = .standard) {
        self.device = device
        self.defaults = defaults
        self.line = line
        self.secret = secret
        self.base = base ?? "wss://\(device.host):3001"
    }

    /// Rechte, die beim Koppeln erbeten werden (nur Steuerung, keine Kamera/Mikrofon).
    static let permissions = ["LAUNCH", "CONTROL_AUDIO", "CONTROL_POWER", "CONTROL_INPUT_TEXT", "CONTROL_INPUT_MEDIA_PLAYBACK",
                              "CONTROL_INPUT_TV", "CONTROL_MOUSE_AND_KEYBOARD", "READ_INSTALLED_APPS", "READ_INPUT_DEVICE_LIST",
                              "READ_TV_CHANNEL_LIST", "CONTROL_DISPLAY"]

    /// `station`: dazu das Recht, den laufenden Sender zu lesen (`StationRight`).
    static func registerMessage(clientKey: String?, station: Bool) -> String {
        let all = permissions + ["READ_POWER_STATE"] + (station ? ["READ_CURRENT_CHANNEL"] : [])
        var payload: [String: Any] = ["forcePairing": false, "pairingType": "PROMPT",
                                      "manifest": ["manifestVersion": 1, "appVersion": "1.0", "permissions": all,
                                                   "signed": ["appId": "com.nielspiter.schaltpult", "vendorId": "com.nielspiter",
                                                              "created": "20261214", "localizedAppNames": ["": "Zapuno"],
                                                              "localizedVendorNames": ["": "Zapuno"], "permissions": permissions,
                                                              "serial": "1"],
                                                   "signatures": [["signatureVersion": 1, "signature": ""]]]]
        if let clientKey { payload["client-key"] = clientKey }
        let o: [String: Any] = ["type": "register", "id": "register_0", "payload": payload]
        return String(data: (try? JSONSerialization.data(withJSONObject: o, options: [.sortedKeys])) ?? Data(), encoding: .utf8) ?? ""
    }

    /// Befehle, die nicht über den Zeiger-Kanal laufen.
    static func ssapURI(_ k: TVKey) -> String? {
        switch k {
        case .power: "ssap://system/turnOff"
        case .volumeUp: "ssap://audio/volumeUp"
        case .volumeDown: "ssap://audio/volumeDown"
        case .channelUp: "ssap://tv/channelUp"
        case .channelDown: "ssap://tv/channelDown"
        case .source: "ssap://com.webos.surfacemanager/launchInputPicker"
        default: nil
        }
    }

    /// Fehlerantwort des Fernsehers → Klartext-Fehler (nil = Befehl angenommen).
    static func failure(in m: TVMessage) -> TVError? {
        let o = m.object
        if o["type"] as? String == "error" {
            let text = o["error"] as? String ?? ""
            if text.hasPrefix("401") || text.hasPrefix("403") { return .denied }
            if text.hasPrefix("404") { return .unsupportedKey }
            return .protocolError(String(text.prefix(80)))
        }
        if m.payload["returnValue"] as? Bool == false {
            return .protocolError(String((m.payload["errorText"] as? String ?? "").prefix(80)))
        }
        return nil
    }

    /// „Diese App zulassen?“ steht am Fernseher.
    static func asks(_ m: TVMessage) -> Bool { m.object["type"] as? String == "response" && m.payload["pairingType"] as? String == "PROMPT" }

    func connect(anew: Bool) async throws {
        disconnect()
        guard let u = URL(string: base) else { throw TVError.notReachable }
        let ws = line(u)
        try await ws.start()
        do {
            let known = anew ? nil : secret(device)
            try await ws.send(Self.registerMessage(clientKey: known, station: known == nil || StationRight.of(device, defaults) != nil))
            // Erst „PROMPT“ (Zulassen am Fernseher), dann „registered“ mit client-key oder eine Ablehnung.
            // Fragt er trotz Schlüssel, hat er die Kopplung vergessen: neu koppeln, statt eine Taste 45 s warten zu lassen.
            let m = try await ws.wait(seconds: known == nil ? 45 : 6) {
                ["registered", "error"].contains($0.object["type"] as? String ?? "") || (known != nil && Self.asks($0))
            }
            if m.object["type"] as? String == "response" { throw TVError.needsPairing }
            if m.object["type"] as? String == "error" { throw TVError.denied }
            if let key = m.payload["client-key"] as? String { PairingStore.save(key, for: device) }
            if known == nil { StationRight.given.save(device, defaults) }
        } catch {
            ws.close()
            throw error
        }
        socket = ws
    }

    func verify() async throws { _ = try await ready() }

    func isReady() async -> Bool {
        guard let s = socket else { return false }
        return await s.isOpen
    }

    func send(_ key: TVKey) async throws {
        if key == .power { return try await powerOff() }
        if let uri = Self.ssapURI(key) { _ = try await request(uri); return }
        guard let name = Keymap.lgButton(key) else { throw TVError.unsupportedKey }
        let line = "type:button\nname:\(name)\n\n"
        // Der Zeiger-Kanal antwortet nie: Ob der Fernseher noch da ist, zeigt die Hauptleitung.
        if let s = socket, await s.alive(), let p = pointer, await p.isOpen {
            try KeyAge.check()
            do { try await p.send(line); return } catch {}
        }
        // War geschlossen: genau einmal neu öffnen und die Taste wiederholen.
        pointer?.close(); pointer = nil
        let p = try await openPointer()
        try KeyAge.check()
        try await p.send(line)
    }

    func type(_ text: String) async throws {
        let payload = String(data: (try? JSONSerialization.data(withJSONObject: ["text": text, "replace": false])) ?? Data(), encoding: .utf8) ?? "{}"
        _ = try await request("ssap://com.webos.service.ime/insertText", payload: payload)
    }

    func apps() async throws -> [TVApp] {
        let m = try await request("ssap://com.webos.applicationManager/listLaunchPoints")
        let list = m.payload["launchPoints"] as? [[String: Any]] ?? []
        return list.compactMap { a in
            guard let id = a["id"] as? String, let title = a["title"] as? String else { return nil }
            return TVApp(id: id, name: title)
        }
    }

    func launch(_ id: String) async throws { _ = try await request("ssap://system.launcher/launch", payload: #"{"id":"\#(id)"}"#) }

    func volume() async throws -> TVVolume? {
        let p = try await request("ssap://audio/getVolume").payload
        let v = p["volumeStatus"] as? [String: Any] ?? p
        guard let level = v["volume"] as? Int, level >= 0 else { return nil }
        return TVVolume(level: level, max: v["maxVolume"] as? Int ?? 100,
                        muted: v["muteStatus"] as? Bool ?? p["muted"] as? Bool ?? false)
    }

    /// Mit „Quick Start+“ bleibt er ausgeschaltet im WLAN: Der offene Anschluss allein sagt nichts.
    func isOn() async throws -> Bool? {
        do { return Self.isOn(try await request("ssap://com.webos.service.tvpower/power/getPowerState", seconds: 1.5).payload) } catch {
            // Er antwortet, kennt die Frage aber nicht: nicht zu wissen ist kein Fehler.
            if let e = error as? TVError, e == .notReachable || e == .needsPairing { throw e }
            return nil
        }
    }

    func station() async throws -> String? {
        guard StationRight.of(device, defaults) == .given else { return nil }
        do {
            let p = try await request("ssap://tv/getCurrentChannel", seconds: 1).payload
            return StationName.of(p["channelName"], number: p["channelNumber"])
        } catch TVError.denied {
            StationRight.refused.save(device, defaults)
            return nil
        }
    }

    /// „Active Standby“, „Suspend“ und „Power Off“ heißen aus, ebenso der Weg dorthin („Prepare Active Standby“).
    static func isOn(_ p: [String: Any]) -> Bool? {
        guard let state = p["state"] as? String, !state.isEmpty else { return nil }
        let off = ["power off", "active standby", "suspend"]
        if off.contains(state.lowercased()) { return false }
        let doing = (p["processing"] as? String ?? "").lowercased()
        return !off.contains { doing.contains($0) }
    }

    private func ready() async throws -> any TVLine {
        if let s = socket, await s.alive() { return s }
        // Inzwischen abgebrochen: nicht noch eine Leitung aufbauen, auf die niemand mehr wartet.
        if Task.isCancelled { throw TVError.timeout }
        try await connect()
        guard let s = socket else { throw TVError.notReachable }
        return s
    }

    /// Befehl senden und die Antwort mit derselben Kennung abwarten. Bei getrennter Leitung einmal neu verbinden.
    private func request(_ uri: String, payload: String = "{}", seconds: Double = 4) async throws -> TVMessage {
        if let ws = socket, await ws.alive() {
            do { return try await ask(uri, payload, on: ws, seconds) } catch TVError.notReachable { disconnect() }
        }
        return try await ask(uri, payload, on: ready(), seconds)
    }

    private func ask(_ uri: String, _ payload: String, on ws: any TVLine, _ seconds: Double) async throws -> TVMessage {
        try KeyAge.check()
        counter += 1
        let id = "c\(counter)"
        try await ws.send(#"{"type":"request","id":"\#(id)","uri":"\#(uri)","payload":\#(payload)}"#)
        let m = try await ws.wait(seconds: seconds) { $0.object["id"] as? String == id }
        if let e = Self.failure(in: m) { throw e }
        return m
    }

    /// Beim Ausschalten trennt der Fernseher oft, bevor er antwortet: Das ist kein Fehler.
    private func powerOff() async throws {
        let ws = try await ready()
        try KeyAge.check()
        counter += 1
        let id = "c\(counter)"
        try await ws.send(#"{"type":"request","id":"\#(id)","uri":"ssap://system/turnOff","payload":{}}"#)
        do {
            let m = try await ws.wait(seconds: 3) { $0.object["id"] as? String == id }
            if let e = Self.failure(in: m) { throw e }
        } catch TVError.notReachable {} catch TVError.timeout {
            guard await wentDark() else { throw TVError.timeout }
        }
        disconnect()
    }

    /// Manche LG gehen aus, ohne zu antworten. Darum nachfragen, und weil das Ausgehen dauert, nach einer Sekunde noch einmal:
    /// „aus“ oder keine Leitung mehr heißt, „Aus“ hat gewirkt. Die Frist der Taste gilt für diese Fragen nicht.
    private func wentDark() async -> Bool {
        for round in 0..<2 {
            if round > 0 { try? await Task.sleep(for: .seconds(1)) }
            if Task.isCancelled { return false }
            do {
                let on = try await KeyAge.$until.withValue(nil, operation: { try await isOn() })
                if on == false { return true }
            } catch {
                return error as? TVError == .notReachable
            }
        }
        return false
    }

    private func openPointer() async throws -> any TVLine {
        if let p = pointer, await p.isOpen { return p }
        let m = try await request("ssap://com.webos.service.networkinput/getPointerInputSocket")
        guard var path = m.payload["socketPath"] as? String else { throw TVError.protocolError("pointer") }
        if base.hasPrefix("wss://") {
            path = path.replacingOccurrences(of: "ws://", with: "wss://").replacingOccurrences(of: ":3000", with: ":3001")
        }
        guard let u = URL(string: path) else { throw TVError.protocolError("pointer") }
        let p = line(u)
        try await p.start()
        pointer = p
        return p
    }

    func disconnect() {
        pointer?.close(); pointer = nil
        socket?.close(); socket = nil
    }
}

// MARK: Sony Bravia (IRCC über HTTP mit Vorab-Schlüssel/PIN)

final class SonyClient: TVClient {
    let device: TVDevice
    let psk: String
    private let base: String

    init(device: TVDevice, psk: String, base: String? = nil) {
        self.device = device
        self.psk = psk
        self.base = base ?? "http://\(device.host)"
    }

    static func soap(_ code: String) -> String {
        """
        <?xml version="1.0"?><s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/"><s:Body><u:X_SendIRCC xmlns:u="urn:schemas-sony-com:service:IRCC:1"><IRCCCode>\(code)</IRCCCode></u:X_SendIRCC></s:Body></s:Envelope>
        """
    }

    /// Prüft den Vorab-Schlüssel mit einer geschützten Abfrage; gemerkt wird er erst, wenn er stimmt.
    func connect(anew: Bool) async throws {
        if psk.isEmpty { throw TVError.needsPairing }
        _ = try await Self.call(base: base, service: "system", method: "getSystemInformation", psk: psk)
        PairingStore.save(psk, for: device)
    }

    func send(_ key: TVKey) async throws {
        guard let code = Keymap.sony(key) else { throw TVError.unsupportedKey }
        guard let u = URL(string: "\(base)/sony/IRCC") else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.setValue("text/xml; charset=UTF-8", forHTTPHeaderField: "Content-Type")
        r.setValue("\"urn:schemas-sony-com:service:IRCC:1#X_SendIRCC\"", forHTTPHeaderField: "SOAPACTION")
        r.setValue(psk, forHTTPHeaderField: "X-Auth-PSK")
        r.httpBody = Data(Self.soap(code).utf8)
        try KeyAge.check()
        let (_, status) = try await LocalHTTP.data(for: r)
        if status == 401 || status == 403 { throw TVError.denied }
        if status >= 400 { throw TVError.protocolError("\(status)") }
    }

    func type(_ text: String) async throws { throw TVError.unsupportedKey }

    func volume() async throws -> TVVolume? {
        let result = try await Self.call(base: base, service: "audio", method: "getVolumeInformation", psk: psk)
        guard let v = (result.first as? [[String: Any]])?.first, let level = v["volume"] as? Int else { return nil }
        return TVVolume(level: level, max: v["maxVolume"] as? Int ?? 100, muted: v["mute"] as? Bool ?? false)
    }

    /// Läuft gerade kein Sender, sondern eine App oder ein Eingang, sagt es die Quelle.
    func station() async throws -> String? {
        let result = try await Self.call(base: base, service: "avContent", method: "getPlayingContentInfo", psk: psk)
        guard let o = result.first as? [String: Any], (o["source"] as? String ?? o["uri"] as? String ?? "").hasPrefix("tv:") else { return nil }
        return StationName.of(o["title"], number: o["dispNum"])
    }

    func disconnect() {}

    /// Abfrage der Bravia-Schnittstelle (JSON). Liefert das Feld „result“.
    static func call(base: String, service: String, method: String, psk: String?) async throws -> [Any] {
        guard let u = URL(string: "\(base)/sony/\(service)") else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let psk { r.setValue(psk, forHTTPHeaderField: "X-Auth-PSK") }
        r.httpBody = Data(#"{"method":"\#(method)","params":[],"id":1,"version":"1.0"}"#.utf8)
        let (data, status) = try await LocalHTTP.data(for: r)
        let o = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
        let code = (o["error"] as? [Any])?.first as? Int
        if [401, 403].contains(status) || code == 401 || code == 403 { throw TVError.denied }
        guard status == 200, let result = o["result"] as? [Any] else { throw TVError.protocolError("\(status)") }
        return result
    }
}

// MARK: Philips (JointSpace, Geräte ohne Kopplung über Port 1925)

final class PhilipsClient: TVClient {
    let device: TVDevice
    private let base: String
    private var version: Int?

    init(device: TVDevice, base: String? = nil) {
        self.device = device
        self.base = base ?? "http://\(device.host):1925"
    }

    /// Geräte-Auskunft: Schnittstelle 6, 5 oder 1, je nach Baujahr.
    static func system(base: String) async throws -> (version: Int, info: [String: Any]) {
        var last: TVError = .protocolError("philips")
        for v in [6, 5, 1] {
            guard let u = URL(string: "\(base)/\(v)/system") else { throw TVError.notReachable }
            let (data, status) = try await LocalHTTP.data(for: URLRequest(url: u))
            if status == 401 || status == 403 { last = .unsupportedModel; continue }
            if status == 200, let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               o["name"] != nil || o["model"] != nil || o["menulanguage"] != nil || o["api_version"] != nil {
                return (v, o)
            }
        }
        throw last
    }

    /// Verlangt das Gerät die verschlüsselte Kopplung (Port 1926)? Die kann Zapuno nicht.
    static func isSecured(_ info: [String: Any]) -> Bool {
        let f = (info["featuring"] as? [String: Any])?["systemfeatures"] as? [String: Any]
        return f?["pairing_type"] as? String == "digest_auth_pairing"
    }

    func connect(anew: Bool) async throws {
        let s = try await Self.system(base: base)
        if Self.isSecured(s.info) { throw TVError.unsupportedModel }
        version = s.version
    }

    func send(_ key: TVKey) async throws {
        guard let name = Keymap.philips(key) else { throw TVError.unsupportedKey }
        if version == nil { try await connect() }
        guard let v = version, let u = URL(string: "\(base)/\(v)/input/key") else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        r.httpBody = Data(#"{"key":"\#(name)"}"#.utf8)
        try KeyAge.check()
        let (_, status) = try await LocalHTTP.data(for: r)
        if status == 401 || status == 403 { throw TVError.unsupportedModel }
        if status == 404 { throw TVError.unsupportedKey }
        if status >= 400 { throw TVError.protocolError("\(status)") }
    }

    func type(_ text: String) async throws { throw TVError.unsupportedKey }

    func volume() async throws -> TVVolume? {
        if version == nil { try await connect() }
        guard let v = version, let u = URL(string: "\(base)/\(v)/audio/volume") else { return nil }
        let (data, status) = try await LocalHTTP.data(for: URLRequest(url: u))
        guard status == 200, let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let level = o["current"] as? Int else { return nil }
        return TVVolume(level: level, max: o["max"] as? Int ?? 60, muted: o["muted"] as? Bool ?? false)
    }

    /// Nicht jedes Gerät verrät es; dann nil.
    func isOn() async throws -> Bool? {
        if version == nil { try await connect() }
        guard let v = version, let u = URL(string: "\(base)/\(v)/powerstate") else { return nil }
        try KeyAge.check()
        let (data, status) = try await LocalHTTP.data(for: URLRequest(url: u))
        guard status == 200, let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let state = (o["powerstate"] as? String)?.lowercased(), !state.isEmpty else { return nil }
        return state.hasPrefix("standby") ? false : (state == "on" ? true : nil)
    }

    /// Ab Schnittstelle 6.
    func station() async throws -> String? {
        if version == nil { try await connect() }
        guard let v = version, v >= 6, let u = URL(string: "\(base)/\(v)/activities/tv") else { return nil }
        let (data, status) = try await LocalHTTP.data(for: URLRequest(url: u))
        guard status == 200, let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let c = o["channel"] as? [String: Any] else { return nil }
        return StationName.of(c["name"], number: c["preset"])
    }

    func disconnect() {}
}

// MARK: Demo (Beispiel-Fernseher auf dem Gerät, Annahme A2)

final class DemoClient: TVClient {
    let device: TVDevice
    private(set) var log: [TVKey] = []
    private(set) var typed = ""
    private var level: Int
    private var muted: Bool
    private var on = true
    /// Laufender Sender und die Ziffern, die noch auf „OK“ warten.
    private var number = 1
    private var digits = ""
    /// `false`: verrät die Lautstärke nicht, wie viele echte Fernseher.
    private let tells: Bool
    init(device: TVDevice, muted: Bool = false, tells: Bool = true, level: Int = 18) {
        self.device = device; self.muted = muted; self.tells = tells; self.level = level
    }
    func connect(anew: Bool) async throws {}
    func send(_ key: TVKey) async throws {
        log.append(key)
        if key == .power { on.toggle() }
        if key == .mute { muted.toggle() }
        if key == .volumeUp { level = min(100, level + 1) }
        if key == .volumeDown { level = max(0, level - 1) }
        if key == .channelUp { number = number % 99 + 1 }
        if key == .channelDown { number = number > 1 ? number - 1 : 99 }
        if let n = TVKey.digits.firstIndex(of: key) { digits = String((digits + "\(n)").suffix(2)) } else {
            if key == .ok, let n = Int(digits), n > 0 { number = n }
            digits = ""
        }
    }
    func type(_ text: String) async throws { typed += text }
    func apps() async throws -> [TVApp] { ATVMessage.commonApps.map { TVApp(id: $0.link, name: $0.name) } }
    func launch(_ id: String) async throws {}
    func volume() async throws -> TVVolume? { tells ? TVVolume(level: level, max: 100, muted: muted) : nil }
    func isOn() async throws -> Bool? { on }
    func station() async throws -> String? { tells ? T("pult.channel") + " \(number)" : nil }
    func disconnect() {}

    static let device = TVDevice(name: "Demo", brand: .demo, host: "127.0.0.1", model: "Beispiel-Fernseher", year: 2026)
}

// MARK: Hilfen

/// Ging die Taste hinaus, bevor die Leitung abbrach? Dann kam sie vielleicht an.
final class KeyTrace: @unchecked Sendable {
    private let lock = NSLock()
    private var out = false
    var maybeSent: Bool {
        get { lock.lock(); defer { lock.unlock() }; return out }
        set { lock.lock(); out = newValue; lock.unlock() }
    }
}

/// Bis wann eine Taste noch gesendet werden darf. Lag die App dazwischen im Hintergrund, käme sie sonst erst beim
/// Zurückkommen an, wenn niemand mehr damit rechnet. Geprüft wird unmittelbar vor jedem Senden, auch beim zweiten Versuch.
enum KeyAge {
    @TaskLocal static var until: ContinuousClock.Instant?
    /// Was mit der Taste geschah, auch wenn sie am Ende scheitert.
    @TaskLocal static var trace: KeyTrace?

    static func check() throws {
        if Task.isCancelled { throw TVError.timeout }
        if let until, ContinuousClock.now > until { throw TVError.timeout }
    }
}

/// Wirft `TVError.timeout`, wenn die Arbeit länger dauert.
func withTimeout<T: Sendable>(seconds: Double, _ work: @escaping @Sendable () async throws -> T) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { g in
        g.addTask { try await work() }
        g.addTask {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            throw TVError.timeout
        }
        guard let first = try await g.next() else { throw TVError.timeout }
        g.cancelAll()
        return first
    }
}
