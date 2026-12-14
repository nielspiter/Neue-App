import Foundation
import Security

/// Steuert einen Fernseher über das eigene WLAN. Befehle gehen nie ins Internet (SOLL 10).
protocol TVClient: AnyObject {
    var device: TVDevice { get }
    /// Verbinden bzw. koppeln. Bei Samsung/LG erscheint dabei „Zulassen?“ am Fernseher.
    func connect() async throws
    func send(_ key: TVKey) async throws
    /// Text an den Fernseher (Suche in Apps). Nicht jede App nimmt Text an (Hinweis in der Oberfläche).
    func type(_ text: String) async throws
    func disconnect()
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

// MARK: Roku (External Control Protocol, ohne Kopplung)

final class RokuClient: TVClient {
    let device: TVDevice
    init(device: TVDevice) { self.device = device }

    static func url(host: String, path: String) -> URL? { URL(string: "http://\(host):8060/\(path)") }

    func connect() async throws {
        guard let u = Self.url(host: device.host, path: "query/device-info") else { throw TVError.notReachable }
        do { _ = try await LocalTrust.session.data(from: u) } catch { throw TVError.notReachable }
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
    func apps() async throws -> [(id: String, name: String)] {
        guard let u = Self.url(host: device.host, path: "query/apps") else { return [] }
        let (data, _) = try await LocalTrust.session.data(from: u)
        return RokuApps.parse(data)
    }

    func launch(_ id: String) async throws { try await post("launch/\(id)") }

    private func post(_ path: String) async throws {
        guard let u = Self.url(host: device.host, path: path) else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        do {
            let (_, resp) = try await LocalTrust.session.data(for: r)
            if (resp as? HTTPURLResponse)?.statusCode == 403 { throw TVError.denied }
        } catch let e as TVError { throw e } catch { throw TVError.notReachable }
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
            let name = String(rest[rest.index(after: gt)..<end.lowerBound])
                .replacingOccurrences(of: "&amp;", with: "&")
            out.append((id, name))
            rest = rest[end.upperBound...]
        }
        return out
    }
}

// MARK: Samsung (Tizen, WebSocket mit Token)

final class SamsungClient: TVClient {
    let device: TVDevice
    private var socket: URLSessionWebSocketTask?
    init(device: TVDevice) { self.device = device }

    static let appName = "Schaltpult"

    static func url(host: String, token: String?) -> URL? {
        let name = Data(appName.utf8).base64EncodedString()
        var s = "wss://\(host):8002/api/v2/channels/samsung.remote.control?name=\(name)"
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

    /// Antwort „ms.channel.connect“ enthält beim ersten Mal den Token (nach „Zulassen“ am Fernseher).
    static func token(from message: String) -> String? {
        guard let d = message.data(using: .utf8),
              let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
              (o["event"] as? String) == "ms.channel.connect",
              let data = o["data"] as? [String: Any] else { return nil }
        return data["token"] as? String
    }

    func connect() async throws {
        guard let u = Self.url(host: device.host, token: PairingStore.secret(for: device)) else { throw TVError.notReachable }
        let ws = LocalTrust.session.webSocketTask(with: u)
        socket = ws
        ws.resume()
        // Warten auf „ms.channel.connect“ (bis zu 30 s, solange am Fernseher „Zulassen“ angezeigt wird).
        let msg = try await withTimeout(seconds: 30) { try await ws.receive() }
        guard case .string(let text) = msg else { throw TVError.protocolError("binary") }
        if text.contains("ms.channel.unauthorized") { throw TVError.denied }
        if let t = Self.token(from: text) { PairingStore.save(t, for: device) }
        else if !text.contains("ms.channel.connect") { throw TVError.protocolError(String(text.prefix(80))) }
    }

    func send(_ key: TVKey) async throws {
        guard let code = Keymap.samsung(key) else { throw TVError.unsupportedKey }
        try await write(Self.keyMessage(code))
    }

    func type(_ text: String) async throws { try await write(Self.textMessage(text)) }

    private func write(_ s: String) async throws {
        if socket == nil { try await connect() }
        do { try await socket?.send(.string(s)) } catch { socket = nil; throw TVError.notReachable }
    }

    func disconnect() { socket?.cancel(with: .goingAway, reason: nil); socket = nil }
}

// MARK: LG webOS (SSAP über WebSocket, client-key nach „Zulassen“)

final class LGClient: TVClient {
    let device: TVDevice
    private var socket: URLSessionWebSocketTask?
    private var pointer: URLSessionWebSocketTask?
    private var counter = 0
    init(device: TVDevice) { self.device = device }

    /// Rechte, die beim Koppeln erbeten werden (nur Steuerung, keine Kamera/Mikrofon).
    static let permissions = ["LAUNCH", "CONTROL_AUDIO", "CONTROL_POWER", "CONTROL_INPUT_TEXT", "CONTROL_INPUT_MEDIA_PLAYBACK",
                              "CONTROL_INPUT_TV", "CONTROL_MOUSE_AND_KEYBOARD", "READ_INSTALLED_APPS", "READ_INPUT_DEVICE_LIST",
                              "READ_TV_CHANNEL_LIST", "CONTROL_DISPLAY"]

    static func registerMessage(clientKey: String?) -> String {
        var payload: [String: Any] = ["forcePairing": false, "pairingType": "PROMPT",
                                      "manifest": ["manifestVersion": 1, "appVersion": "1.0", "permissions": permissions,
                                                   "signed": ["appId": "com.nielspiter.schaltpult", "vendorId": "com.nielspiter",
                                                              "created": "20261214", "localizedAppNames": ["": "Schaltpult"],
                                                              "localizedVendorNames": ["": "Schaltpult"], "permissions": permissions,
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

    func connect() async throws {
        guard let u = URL(string: "wss://\(device.host):3001") else { throw TVError.notReachable }
        let ws = LocalTrust.session.webSocketTask(with: u)
        socket = ws
        ws.resume()
        try await ws.send(.string(Self.registerMessage(clientKey: PairingStore.secret(for: device))))
        // Erst „PROMPT“ (Zulassen am Fernseher), dann „registered“ mit client-key.
        for _ in 0..<3 {
            let msg = try await withTimeout(seconds: 30) { try await ws.receive() }
            guard case .string(let text) = msg, let d = text.data(using: .utf8),
                  let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { continue }
            if (o["type"] as? String) == "error" { throw TVError.denied }
            if (o["type"] as? String) == "registered" {
                if let key = (o["payload"] as? [String: Any])?["client-key"] as? String { PairingStore.save(key, for: device) }
                return
            }
        }
        throw TVError.needsPairing
    }

    func send(_ key: TVKey) async throws {
        if socket == nil { try await connect() }
        if let uri = Self.ssapURI(key) { return try await request(uri) }
        guard let name = Keymap.lgButton(key) else { throw TVError.unsupportedKey }
        if pointer == nil { try await openPointer() }
        do { try await pointer?.send(.string("type:button\nname:\(name)\n\n")) } catch { pointer = nil; throw TVError.notReachable }
    }

    func type(_ text: String) async throws {
        let payload = String(data: (try? JSONSerialization.data(withJSONObject: ["text": text, "replace": false])) ?? Data(), encoding: .utf8) ?? "{}"
        try await request("ssap://com.webos.service.ime/insertText", payload: payload)
    }

    private func request(_ uri: String, payload: String = "{}") async throws {
        counter += 1
        let msg = #"{"type":"request","id":"c\#(counter)","uri":"\#(uri)","payload":\#(payload)}"#
        do { try await socket?.send(.string(msg)) } catch { socket = nil; throw TVError.notReachable }
    }

    private func openPointer() async throws {
        try await request("ssap://com.webos.service.networkinput/getPointerInputSocket")
        guard let ws = socket else { throw TVError.notReachable }
        for _ in 0..<5 {
            let msg = try await withTimeout(seconds: 5) { try await ws.receive() }
            guard case .string(let text) = msg, let d = text.data(using: .utf8),
                  let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                  let path = (o["payload"] as? [String: Any])?["socketPath"] as? String,
                  let u = URL(string: path.replacingOccurrences(of: "ws://", with: "wss://").replacingOccurrences(of: ":3000", with: ":3001"))
            else { continue }
            let p = LocalTrust.session.webSocketTask(with: u)
            p.resume()
            pointer = p
            return
        }
        throw TVError.protocolError("pointer")
    }

    func disconnect() {
        pointer?.cancel(with: .goingAway, reason: nil); pointer = nil
        socket?.cancel(with: .goingAway, reason: nil); socket = nil
    }
}

// MARK: Sony Bravia (IRCC über HTTP mit Vorab-Schlüssel/PIN)

final class SonyClient: TVClient {
    let device: TVDevice
    let psk: String
    init(device: TVDevice, psk: String) { self.device = device; self.psk = psk }

    static func soap(_ code: String) -> String {
        """
        <?xml version="1.0"?><s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/"><s:Body><u:X_SendIRCC xmlns:u="urn:schemas-sony-com:service:IRCC:1"><IRCCCode>\(code)</IRCCCode></u:X_SendIRCC></s:Body></s:Envelope>
        """
    }

    func connect() async throws {
        if psk.isEmpty { throw TVError.needsPairing }
        PairingStore.save(psk, for: device)
        try await send(.info)
    }

    func send(_ key: TVKey) async throws {
        guard let code = Keymap.sony(key) else { throw TVError.unsupportedKey }
        guard let u = URL(string: "http://\(device.host)/sony/IRCC") else { throw TVError.notReachable }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.setValue("text/xml; charset=UTF-8", forHTTPHeaderField: "Content-Type")
        r.setValue("\"urn:schemas-sony-com:service:IRCC:1#X_SendIRCC\"", forHTTPHeaderField: "SOAPACTION")
        r.setValue(psk, forHTTPHeaderField: "X-Auth-PSK")
        r.httpBody = Data(Self.soap(code).utf8)
        do {
            let (_, resp) = try await LocalTrust.session.data(for: r)
            let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if status == 403 || status == 401 { throw TVError.denied }
        } catch let e as TVError { throw e } catch { throw TVError.notReachable }
    }

    func type(_ text: String) async throws { throw TVError.unsupportedKey }
    func disconnect() {}
}

// MARK: Philips (JointSpace, ältere Geräte ohne Kopplung über Port 1925)

final class PhilipsClient: TVClient {
    let device: TVDevice
    init(device: TVDevice) { self.device = device }

    func connect() async throws {
        guard let u = URL(string: "http://\(device.host):1925/6/system") else { throw TVError.notReachable }
        do {
            let (_, resp) = try await LocalTrust.session.data(from: u)
            if (resp as? HTTPURLResponse)?.statusCode == 401 { throw TVError.needsPairing }
        } catch let e as TVError { throw e } catch { throw TVError.notReachable }
    }

    func send(_ key: TVKey) async throws {
        guard let name = Keymap.philips(key), let u = URL(string: "http://\(device.host):1925/6/input/key") else { throw TVError.unsupportedKey }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.httpBody = Data(#"{"key":"\#(name)"}"#.utf8)
        do { _ = try await LocalTrust.session.data(for: r) } catch { throw TVError.notReachable }
    }

    func type(_ text: String) async throws { throw TVError.unsupportedKey }
    func disconnect() {}
}

// MARK: Demo (Beispiel-Fernseher auf dem Gerät, Annahme A2)

final class DemoClient: TVClient {
    let device: TVDevice
    private(set) var log: [TVKey] = []
    private(set) var typed = ""
    init(device: TVDevice) { self.device = device }
    func connect() async throws {}
    func send(_ key: TVKey) async throws { log.append(key) }
    func type(_ text: String) async throws { typed += text }
    func disconnect() {}

    static let device = TVDevice(name: "Demo", brand: .demo, host: "127.0.0.1", model: "Beispiel-Fernseher", year: 2026)
}

// MARK: Hilfen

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
