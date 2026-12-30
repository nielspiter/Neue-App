import CryptoKit
import Foundation
import Network
import Security

// Google TV / Android TV über das „Android TV Remote Protocol v2“ (wie die Google-TV-App):
// Kopplung auf Port 6467 (TLS mit eigenem Gerätezertifikat, 6-stelliger Code vom Fernseher),
// danach Steuerung auf Port 6466. Alles bleibt im eigenen WLAN (SOLL 10).

// MARK: Protobuf (nur die wenigen Felder, die wir brauchen; reine Funktionen, getestet)

enum Proto {
    static func varint(_ v: UInt64) -> Data {
        var v = v
        var out = Data()
        repeat {
            var b = UInt8(v & 0x7F)
            v >>= 7
            if v != 0 { b |= 0x80 }
            out.append(b)
        } while v != 0
        return out
    }

    static func int(_ field: Int, _ v: Int) -> Data { raw(field, UInt64(max(0, v))) }
    static func raw(_ field: Int, _ v: UInt64) -> Data { varint(UInt64(field << 3)) + varint(v) }
    static func bytes(_ field: Int, _ d: Data) -> Data { varint(UInt64(field << 3 | 2)) + varint(UInt64(d.count)) + d }
    static func string(_ field: Int, _ s: String) -> Data { bytes(field, Data(s.utf8)) }

    enum Value: Equatable { case int(UInt64), bytes(Data) }

    /// Liest eine Nachricht in Felder. Unbekannte Wire-Typen beenden das Lesen.
    static func fields(_ d: Data) -> [(Int, Value)] {
        let b = [UInt8](d)
        var i = 0
        var out: [(Int, Value)] = []
        func readVarint() -> UInt64? {
            var r: UInt64 = 0
            var shift: UInt64 = 0
            while i < b.count, shift < 64 {
                let x = b[i]; i += 1
                r |= UInt64(x & 0x7F) << shift
                if x & 0x80 == 0 { return r }
                shift += 7
            }
            return nil
        }
        while i < b.count {
            guard let key = readVarint() else { break }
            let field = Int(key >> 3)
            switch key & 7 {
            case 0:
                guard let v = readVarint() else { return out }
                out.append((field, .int(v)))
            case 2:
                // Verglichen vor dem Umrechnen: Eine unsinnige Länge vom Fernseher darf Zapuno nicht beenden.
                guard let n = readVarint(), n <= UInt64(b.count - i) else { return out }
                out.append((field, .bytes(Data(b[i..<i + Int(n)]))))
                i += Int(n)
            case 1: i += 8
            case 5: i += 4
            default: return out
            }
        }
        return out
    }

    static func int(in d: Data, _ field: Int) -> UInt64? {
        for (f, v) in fields(d) where f == field { if case let .int(x) = v { return x } }
        return nil
    }

    /// Als Zahl mit Vorzeichen. −1 kommt als 2⁶⁴ − 1 an; ohne Umrechnung nach Bits beendete das die App.
    static func number(in d: Data, _ field: Int) -> Int? { int(in: d, field).map { Int(truncatingIfNeeded: $0) } }

    static func message(in d: Data, _ field: Int) -> Data? {
        for (f, v) in fields(d) where f == field { if case let .bytes(x) = v { return x } }
        return nil
    }

    /// Länge als Varint vor jede Nachricht (so rahmt das Protokoll seine Nachrichten).
    static func framed(_ d: Data) -> Data { varint(UInt64(d.count)) + d }

    /// Nimmt eine vollständige Nachricht vorne aus dem Puffer (nil = noch nicht vollständig).
    static func unframe(_ buffer: inout Data) -> Data? {
        let b = [UInt8](buffer)
        var len = 0, shift = 0, i = 0
        while i < b.count {
            let x = b[i]; i += 1
            len |= Int(x & 0x7F) << shift
            if x & 0x80 == 0 {
                guard b.count - i >= len else { return nil }
                let msg = Data(b[i..<i + len])
                buffer = Data(b[(i + len)...])
                return msg
            }
            shift += 7
            if shift > 28 { buffer = Data(); return nil }
        }
        return nil
    }
}

// MARK: Nachrichten (Kopplung = „OuterMessage“, Steuerung = „RemoteMessage“)

enum ATVMessage {
    static let statusOK = 200
    static let statusBadSecret = 402
    /// Ping, Tasten, Texteingabe, Ein/Aus, Lautstärke, App-Start.
    static let features = 1 | 2 | 4 | 32 | 64 | 512

    private static func outer(_ body: Data) -> Data { Proto.int(1, 2) + Proto.int(2, statusOK) + body }

    static func pairingRequest(client: String) -> Data {
        outer(Proto.bytes(10, Proto.string(1, "atvremote") + Proto.string(2, client)))
    }

    /// Hexadezimal, 6 Zeichen, wir geben ein (Rolle INPUT).
    private static let encoding = Proto.int(1, 3) + Proto.int(2, 6)
    static func options() -> Data { outer(Proto.bytes(20, Proto.bytes(1, encoding) + Proto.int(3, 1))) }
    static func configuration() -> Data { outer(Proto.bytes(30, Proto.bytes(1, encoding) + Proto.int(2, 1))) }
    static func secret(_ s: Data) -> Data { outer(Proto.bytes(40, Proto.bytes(1, s))) }

    /// Antwort-Art einer Kopplungs-Nachricht: 11 Anfrage bestätigt, 20 Optionen, 31 Einstellung bestätigt, 41 Code bestätigt.
    static func pairingKind(_ d: Data) -> (status: Int, kind: Int?) {
        let status = Proto.number(in: d, 2) ?? 0
        let kind = [11, 20, 31, 41].first { Proto.message(in: d, $0) != nil }
        return (status, kind)
    }

    static func remoteConfigure() -> Data {
        let info = Proto.string(1, "iPhone") + Proto.string(2, "Zapuno") + Proto.int(3, 1) + Proto.string(4, "1")
            + Proto.string(5, "schaltpult") + Proto.string(6, "1.0.0")
        return Proto.bytes(1, Proto.int(1, features) + Proto.bytes(2, info))
    }

    static func remoteSetActive() -> Data { Proto.bytes(2, Proto.int(1, features)) }
    static func pong(_ val: UInt64) -> Data { Proto.bytes(9, Proto.raw(1, val)) }
    /// Kurzer Tastendruck (Richtung SHORT = 3).
    static func key(_ code: Int) -> Data { Proto.bytes(10, Proto.int(1, code) + Proto.int(2, 3)) }

    /// App per Link starten (RemoteAppLinkLaunchRequest).
    static func appLink(_ link: String) -> Data { Proto.bytes(90, Proto.string(1, link)) }

    /// Bekannte Apps mit Start-Link. Google TV gibt keine App-Liste heraus; nicht installierte Apps öffnen den Play Store.
    static let commonApps: [(name: String, link: String)] = [
        ("YouTube", "https://www.youtube.com"),
        ("Netflix", "https://www.netflix.com/title"),
        ("Prime Video", "https://app.primevideo.com"),
        ("Disney+", "https://www.disneyplus.com"),
        ("Spotify", "spotify://"),
        ("Play Store", "market://details?id=com.google.android.tvlauncher"),
    ]

    /// Text in das gerade offene Eingabefeld des Fernsehers schreiben (RemoteImeBatchEdit, Feld 21).
    /// Die Zähler meldet der Fernseher, sobald seine Bildschirmtastatur offen ist; der Text ersetzt den Feldinhalt.
    static func imeText(_ text: String, ime: Int, field: Int) -> Data {
        let end = max(0, text.utf16.count - 1)
        let object = Proto.int(1, end) + Proto.int(2, end) + Proto.string(3, text)
        let edit = Proto.int(1, 1) + Proto.bytes(2, object)
        return Proto.bytes(21, Proto.int(1, ime) + Proto.int(2, field) + Proto.bytes(3, edit))
    }

    enum Remote: Equatable { case configure, setActive, ping(UInt64), ime(ime: Int, field: Int), error, other }
    static func remoteKind(_ d: Data) -> Remote {
        if Proto.message(in: d, 1) != nil { return .configure }
        if Proto.message(in: d, 2) != nil { return .setActive }
        if Proto.message(in: d, 3) != nil { return .error }
        if let p = Proto.message(in: d, 8) { return .ping(Proto.int(in: p, 1) ?? 0) }
        if let e = Proto.message(in: d, 21) {
            return .ime(ime: Proto.number(in: e, 1) ?? 0, field: Proto.number(in: e, 2) ?? 0)
        }
        // Tastatur am Fernseher geöffnet (RemoteImeKeyInject): Feldzähler steht im Textfeld-Status.
        if let k = Proto.message(in: d, 20), let status = Proto.message(in: k, 2) {
            return .ime(ime: -1, field: Proto.number(in: status, 1) ?? 0)
        }
        return .other
    }
}

// MARK: Code-Prüfung beim Koppeln

enum ATVSecret {
    /// Code vom Fernseher: genau 6 Hex-Zeichen.
    static func normalized(_ pin: String) -> String? {
        let p = pin.trimmingCharacters(in: .whitespaces).uppercased()
        return p.count == 6 && p.allSatisfy(\.isHexDigit) ? p : nil
    }

    /// SHA-256 über Schlüssel beider Seiten und die letzten 4 Code-Zeichen. Das erste Byte muss den ersten 2 Code-Zeichen
    /// entsprechen – so erkennen wir einen Tippfehler, bevor wir etwas schicken.
    static func secret(pin: String, client: RSAPublic, server: RSAPublic) -> Data? {
        guard let p = normalized(pin), let check = UInt8(p.prefix(2), radix: 16),
              let tail = Data(hex: String(p.suffix(4))) else { return nil }
        var h = SHA256()
        for part in [client.modulus, client.exponent, server.modulus, server.exponent, tail] { h.update(data: part) }
        let digest = Data(h.finalize())
        return digest.first == check ? digest : nil
    }
}

/// Öffentlicher RSA-Schlüssel als vorzeichenlose Bytes ohne führende Nullen.
struct RSAPublic: Equatable {
    var modulus: Data
    var exponent: Data
}

// MARK: DER (Zertifikat bauen, Schlüssel lesen)

enum DER {
    static func length(_ n: Int) -> Data {
        if n < 0x80 { return Data([UInt8(n)]) }
        var bytes: [UInt8] = []
        var v = n
        while v > 0 { bytes.insert(UInt8(v & 0xFF), at: 0); v >>= 8 }
        return Data([0x80 | UInt8(bytes.count)] + bytes)
    }

    static func tlv(_ tag: UInt8, _ content: Data) -> Data { Data([tag]) + length(content.count) + content }
    static func seq(_ parts: Data...) -> Data { tlv(0x30, parts.reduce(Data(), +)) }
    static func integer(_ unsigned: Data) -> Data {
        var d = Data(unsigned.drop { $0 == 0 })
        if d.isEmpty { d = Data([0]) }
        if d.first! & 0x80 != 0 { d.insert(0, at: 0) }
        return tlv(0x02, d)
    }

    static let rsaEncryption = Data([0x06, 0x09, 0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x01])
    static let sha256WithRSA = Data([0x06, 0x09, 0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x0B])
    static let null = Data([0x05, 0x00])

    static func name(_ cn: String) -> Data {
        seq(tlv(0x31, seq(Data([0x06, 0x03, 0x55, 0x04, 0x03]), tlv(0x0C, Data(cn.utf8)))))
    }

    static func utcTime(_ date: Date) -> Data {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyMMddHHmmss'Z'"
        return tlv(0x17, Data(f.string(from: date).utf8))
    }

    /// Ungezeichneter Teil eines einfachen, selbst ausgestellten X.509-v3-Zertifikats.
    static func tbsCertificate(publicKeyPKCS1: Data, cn: String, serial: Data, from: Date, to: Date) -> Data {
        let spki = seq(seq(rsaEncryption, null), tlv(0x03, Data([0]) + publicKeyPKCS1))
        return seq(tlv(0xA0, integer(Data([2]))), integer(serial), seq(sha256WithRSA, null), name(cn),
                   seq(utcTime(from), utcTime(to)), name(cn), spki)
    }

    static func certificate(tbs: Data, signature: Data) -> Data {
        seq(tbs, seq(sha256WithRSA, null), tlv(0x03, Data([0]) + signature))
    }

    /// Liest SEQUENCE { INTEGER n, INTEGER e } (PKCS#1, so liefert iOS RSA-Schlüssel aus).
    static func rsaPublic(pkcs1: Data) -> RSAPublic? {
        let b = [UInt8](pkcs1)
        var i = 0
        func readTL(_ tag: UInt8) -> Int? {
            guard i < b.count, b[i] == tag else { return nil }
            i += 1
            guard i < b.count else { return nil }
            var len = Int(b[i]); i += 1
            if len & 0x80 != 0 {
                let n = len & 0x7F
                guard n <= 4, i + n <= b.count else { return nil }
                len = 0
                for _ in 0..<n { len = len << 8 | Int(b[i]); i += 1 }
            }
            return i + len <= b.count ? len : nil
        }
        guard readTL(0x30) != nil, let nl = readTL(0x02) else { return nil }
        let n = Data(b[i..<i + nl].drop { $0 == 0 }); i += nl
        guard let el = readTL(0x02) else { return nil }
        let e = Data(b[i..<i + el].drop { $0 == 0 })
        return RSAPublic(modulus: n, exponent: e)
    }
}

extension Data {
    init?(hex: String) {
        guard hex.count % 2 == 0 else { return nil }
        var out = Data()
        var idx = hex.startIndex
        while idx < hex.endIndex {
            let next = hex.index(idx, offsetBy: 2)
            guard let byte = UInt8(hex[idx..<next], radix: 16) else { return nil }
            out.append(byte)
            idx = next
        }
        self = out
    }
}

// MARK: Eigenes Gerätezertifikat (einmal erzeugt, nur im Schlüsselbund dieses iPhones)

enum ATVIdentity {
    private static let tag = Data("schaltpult.atv.key".utf8)
    private static let label = "schaltpult.atv.cert"

    static func get() throws -> SecIdentity {
        if let id = find() { return id }
        try create()
        guard let id = find() else { throw TVError.protocolError("identity") }
        return id
    }

    /// „Alle Daten löschen“: Schlüssel und Zertifikat. Beim nächsten Google TV entsteht ein neuer Ausweis.
    static func remove() {
        var cert: SecCertificate?
        if let id = find(), SecIdentityCopyCertificate(id, &cert) == errSecSuccess, let cert {
            SecItemDelete([kSecValueRef as String: cert] as CFDictionary)
        }
        SecItemDelete([kSecClass as String: kSecClassKey, kSecAttrApplicationTag as String: tag] as CFDictionary)
        SecItemDelete([kSecClass as String: kSecClassCertificate, kSecAttrLabel as String: label] as CFDictionary)
    }

    /// Gibt es schon einen Ausweis? (Prüft nur, legt keinen an.)
    static var exists: Bool { find() != nil }

    static func publicKey(of identity: SecIdentity) -> RSAPublic? {
        var key: SecKey?
        guard SecIdentityCopyPrivateKey(identity, &key) == errSecSuccess, let priv = key,
              let pub = SecKeyCopyPublicKey(priv), let ext = SecKeyCopyExternalRepresentation(pub, nil) as Data? else { return nil }
        return DER.rsaPublic(pkcs1: ext)
    }

    private static func find() -> SecIdentity? {
        let q: [String: Any] = [kSecClass as String: kSecClassIdentity, kSecAttrLabel as String: label,
                                kSecReturnRef as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var out: CFTypeRef?
        if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let ref = out, CFGetTypeID(ref) == SecIdentityGetTypeID() {
            return (ref as! SecIdentity)
        }
        // Rückfall: alle eigenen Identitäten durchsehen (Zertifikat „atvremote“).
        let all: [String: Any] = [kSecClass as String: kSecClassIdentity, kSecReturnRef as String: true,
                                  kSecMatchLimit as String: kSecMatchLimitAll]
        var list: CFTypeRef?
        guard SecItemCopyMatching(all as CFDictionary, &list) == errSecSuccess, let items = list as? [AnyObject] else { return nil }
        for item in items where CFGetTypeID(item) == SecIdentityGetTypeID() {
            let id = item as! SecIdentity
            var cert: SecCertificate?
            if SecIdentityCopyCertificate(id, &cert) == errSecSuccess, let cert,
               (SecCertificateCopySubjectSummary(cert) as String?) == "atvremote" { return id }
        }
        return nil
    }

    private static func create() throws {
        // Reste eines abgebrochenen Versuchs entfernen.
        SecItemDelete([kSecClass as String: kSecClassKey, kSecAttrApplicationTag as String: tag] as CFDictionary)
        SecItemDelete([kSecClass as String: kSecClassCertificate, kSecAttrLabel as String: label] as CFDictionary)
        let attrs: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA, kSecAttrKeySizeInBits as String: 2048,
            kSecPrivateKeyAttrs as String: [kSecAttrIsPermanent as String: true, kSecAttrApplicationTag as String: tag,
                                            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly],
        ]
        var err: Unmanaged<CFError>?
        guard let priv = SecKeyCreateRandomKey(attrs as CFDictionary, &err), let pub = SecKeyCopyPublicKey(priv),
              let pkcs1 = SecKeyCopyExternalRepresentation(pub, nil) as Data? else { throw TVError.protocolError("key") }
        var serial = Data(count: 8)
        _ = serial.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 8, $0.baseAddress!) }
        serial[0] &= 0x7F
        let now = Date()
        let tbs = DER.tbsCertificate(publicKeyPKCS1: pkcs1, cn: "atvremote", serial: serial,
                                     from: now.addingTimeInterval(-86_400), to: now.addingTimeInterval(10 * 365 * 86_400))
        guard let sig = SecKeyCreateSignature(priv, .rsaSignatureMessagePKCS1v15SHA256, tbs as CFData, &err) as Data?,
              let cert = SecCertificateCreateWithData(nil, DER.certificate(tbs: tbs, signature: sig) as CFData) else {
            throw TVError.protocolError("cert")
        }
        let add: [String: Any] = [kSecClass as String: kSecClassCertificate, kSecValueRef as String: cert,
                                  kSecAttrLabel as String: label,
                                  kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly]
        let s = SecItemAdd(add as CFDictionary, nil)
        guard s == errSecSuccess || s == errSecDuplicateItem else { throw TVError.protocolError("cert-store") }
    }
}

// MARK: TLS-Leitung mit gerahmten Nachrichten

/// Leitung zum Fernseher, wie die Steuerung sie braucht (in Tests nachgebaut).
protocol ATVWire: AnyObject, Sendable {
    func send(_ message: Data) async throws
    func receive() async throws -> Data
    func close()
}

/// Was der Fernseher über sein Eingabefeld gemeldet hat (kommt über die Empfangsschleife), und wann er sich zuletzt meldete.
final class ATVState: @unchecked Sendable {
    private let lock = NSLock()
    private var ime = 0, field = 0, seen = false
    private var heard = Date()

    func update(ime i: Int, field f: Int) {
        lock.lock(); defer { lock.unlock() }
        if i >= 0 { ime = i }
        field = f
        // -1 kommt auch bei jedem App-Wechsel: Mit einem Feldzähler ist wirklich ein Feld offen, ohne ist es wieder zu.
        seen = i >= 0 || f > 0
    }

    func hear() { lock.lock(); heard = Date(); lock.unlock() }

    /// Der Fernseher klopft alle paar Sekunden an. Bleibt das aus, ist die Leitung tot, auch wenn sie noch „offen“ heißt.
    var quietFor: TimeInterval { lock.lock(); defer { lock.unlock() }; return Date().timeIntervalSince(heard) }

    /// Zähler des offenen Eingabefelds; nil, solange der Fernseher keines meldet oder es geschlossen hat.
    var openField: (ime: Int, field: Int)? { lock.lock(); defer { lock.unlock() }; return seen ? (ime, field) : nil }
}

final class ATVLink: ATVWire, @unchecked Sendable {
    let host: String
    private let conn: NWConnection
    private var buffer = Data()
    private let lock = NSLock()
    private var _serverKey: RSAPublic?
    var serverKey: RSAPublic? { lock.lock(); defer { lock.unlock() }; return _serverKey }

    init(host: String, port: UInt16, identity: SecIdentity) {
        self.host = host
        let tls = NWProtocolTLS.Options()
        if let sid = sec_identity_create(identity) { sec_protocol_options_set_local_identity(tls.securityProtocolOptions, sid) }
        let queue = DispatchQueue(label: "schaltpult.atv.verify")
        let box = Box()
        sec_protocol_options_set_verify_block(tls.securityProtocolOptions, { _, trust, complete in
            // Fernseher haben selbst ausgestellte Zertifikate; wir merken uns den Schlüssel für die Code-Prüfung.
            let t = sec_trust_copy_ref(trust).takeRetainedValue()
            if let key = SecTrustCopyKey(t), let ext = SecKeyCopyExternalRepresentation(key, nil) as Data? {
                box.key = DER.rsaPublic(pkcs1: ext)
            }
            complete(LocalNet.isPrivate(host))
        }, queue)
        conn = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: port)!,
                            using: NWParameters(tls: tls, tcp: NWProtocolTCP.Options()))
        verifyBox = box
    }

    private final class Box: @unchecked Sendable { var key: RSAPublic? }
    private let verifyBox: Box

    /// Verbindet; TLS-Ablehnung heißt meist „noch nicht gekoppelt“.
    func open(timeout: Double = 5) async throws {
        guard LocalNet.isPrivate(host) else { throw TVError.notReachable }
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            let once = Once()
            conn.stateUpdateHandler = { [weak self] state in
                switch state {
                case .ready:
                    if once.fire() {
                        if let self { self.lock.lock(); self._serverKey = self.verifyBox.key; self.lock.unlock() }
                        cont.resume()
                    }
                case let .failed(e):
                    if once.fire() { cont.resume(throwing: Self.map(e)) }
                case let .waiting(e):
                    if case .tls = e { if once.fire() { cont.resume(throwing: TVError.needsPairing) } }
                case .cancelled:
                    if once.fire() { cont.resume(throwing: TVError.notReachable) }
                default: break
                }
            }
            conn.start(queue: .global())
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { [conn = self.conn] in
                // Er antwortet gar nicht: Das ist „keine Verbindung“, nicht nur eine langsame Taste.
                if once.fire() { conn.cancel(); cont.resume(throwing: TVError.notReachable) }
            }
        }
    }

    private static func map(_ e: NWError) -> TVError {
        if case .tls = e { return .needsPairing }
        return .notReachable
    }

    func send(_ message: Data) async throws {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            conn.send(content: Proto.framed(message), completion: .contentProcessed { e in
                if let e { cont.resume(throwing: Self.map(e)) } else { cont.resume() }
            })
        }
    }

    /// Nächste vollständige Nachricht. Nur aus einer Aufgabe gleichzeitig aufrufen.
    func receive() async throws -> Data {
        while true {
            if let m = Proto.unframe(&buffer) { return m }
            // Bei Zeitablauf die Leitung schließen: Sonst wartet der Empfang für immer und blockiert alle weiteren Tasten.
            let chunk: Data = try await withTaskCancellationHandler {
                try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Data, Error>) in
                    conn.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { data, _, done, e in
                        if let e { cont.resume(throwing: Self.map(e)) }
                        else if let data, !data.isEmpty { cont.resume(returning: data) }
                        else if done { cont.resume(throwing: TVError.notReachable) }
                        else { cont.resume(returning: Data()) }
                    }
                }
            } onCancel: { [conn] in
                conn.cancel()
            }
            buffer.append(chunk)
        }
    }

    func close() { conn.cancel() }
}

// MARK: Kopplung (Port 6467)

final class AndroidTVPairing {
    let host: String
    private var link: ATVLink?
    private var identity: SecIdentity?

    init(host: String) { self.host = host }

    /// Bis der Fernseher den Code zeigt.
    func start() async throws {
        let id = try ATVIdentity.get()
        identity = id
        let l = ATVLink(host: host, port: 6467, identity: id)
        try await l.open()
        link = l
        try await exchange(ATVMessage.pairingRequest(client: "Zapuno"), expect: 11)
        try await exchange(ATVMessage.options(), expect: 20)
        try await exchange(ATVMessage.configuration(), expect: 31)
    }

    /// Code eingeben. Falscher Code → `.denied` (Fernseher zeigt dann einen neuen Code nach erneutem Start).
    func finish(pin: String) async throws {
        guard let l = link, let id = identity, let client = ATVIdentity.publicKey(of: id), let server = l.serverKey else {
            throw TVError.needsPairing
        }
        guard let s = ATVSecret.secret(pin: pin, client: client, server: server) else { throw TVError.denied }
        defer { l.close(); link = nil }
        try await exchange(ATVMessage.secret(s), expect: 41)
    }

    func cancel() { link?.close(); link = nil }

    /// Zeigt der Fernseher den Code noch? Nach einem Tippfehler lässt er sich dann einfach noch einmal eingeben.
    var isOpen: Bool { link != nil }

    private func exchange(_ msg: Data, expect kind: Int) async throws {
        guard let l = link else { throw TVError.needsPairing }
        try await l.send(msg)
        let answer = try await withTimeout(seconds: 30) { try await l.receive() }
        let r = ATVMessage.pairingKind(answer)
        if r.status == ATVMessage.statusBadSecret { throw TVError.denied }
        guard r.status == ATVMessage.statusOK, r.kind == kind else { throw TVError.protocolError("pairing \(r.status)") }
    }
}

// MARK: Steuerung (Port 6466)

final class AndroidTVClient: TVClient {
    let device: TVDevice
    private var link: ATVWire?
    private var loop: Task<Void, Never>?
    private var state = ATVState()
    private let dial: (TVDevice) async throws -> ATVWire

    /// `dial` nur für Tests (nachgebaute Leitung).
    init(device: TVDevice, dial: ((TVDevice) async throws -> ATVWire)? = nil) {
        self.device = device
        self.dial = dial ?? { d in
            guard PairingStore.secret(for: d) != nil else { throw TVError.needsPairing }
            let l = ATVLink(host: d.host, port: 6466, identity: try ATVIdentity.get())
            try await l.open(timeout: 3)
            return l
        }
    }

    func connect(anew: Bool) async throws {
        disconnect()
        let l = try await dial(device)
        let state = ATVState()
        // Der Fernseher fragt erst nach unseren Fähigkeiten, dann schaltet er uns aktiv.
        do { try await withTimeout(seconds: 6) { () async throws -> Void in
            while true {
                switch ATVMessage.remoteKind(try await l.receive()) {
                case .configure: try await l.send(ATVMessage.remoteConfigure())
                case .setActive: try await l.send(ATVMessage.remoteSetActive()); return
                case let .ping(v): try await l.send(ATVMessage.pong(v))
                case .error: throw TVError.denied
                case let .ime(i, f): state.update(ime: i, field: f)
                case .other: break
                }
            }
        } } catch {
            l.close()
            if let e = error as? TVError, e == .timeout { throw TVError.notReachable }
            throw error
        }
        state.hear()
        self.state = state
        link = l
        // Pings beantworten, sonst trennt der Fernseher nach einigen Sekunden; Tastatur-Zähler mitschreiben.
        loop = Task.detached {
            while !Task.isCancelled {
                // Getrennt: Leitung schließen, damit die nächste Taste neu verbindet.
                guard let m = try? await l.receive() else { l.close(); return }
                state.hear()
                switch ATVMessage.remoteKind(m) {
                case let .ping(v): try? await l.send(ATVMessage.pong(v))
                case let .ime(i, f): state.update(ime: i, field: f)
                default: break
                }
            }
        }
    }

    func send(_ key: TVKey) async throws {
        guard let code = Keymap.androidTV(key) else { throw TVError.unsupportedKey }
        // Ein/Aus schaltet um: nach einem Abriss nicht wiederholen, sonst ginge er womöglich wieder an.
        try await deliver(repeats: key != .power) { ATVMessage.key(code) }
    }

    /// Google TV verrät seine App-Liste nicht: feste Liste bekannter Apps, Start per Link.
    func apps() async throws -> [TVApp] { ATVMessage.commonApps.map { TVApp(id: $0.link, name: $0.name) } }

    func launch(_ id: String) async throws { try await deliver { ATVMessage.appLink(id) } }

    /// Text in das Suchfeld am Fernseher (die Bildschirmtastatur dort muss offen sein).
    /// Hat er nie ein Feld gemeldet, ist auch keines offen: Dann nichts senden und nichts behaupten.
    func type(_ text: String) async throws {
        if !alive {
            try await connect()
            // Frisch verbunden: Ein schon offenes Feld meldet der Fernseher erst gleich danach.
            for _ in 0..<10 where state.openField == nil { try? await Task.sleep(nanoseconds: 100_000_000) }
        }
        guard let c = state.openField else { throw TVError.noField }
        try await deliver { ATVMessage.imeText(text, ime: c.ime, field: c.field) }
    }

    func verify() async throws { if !alive { try await connect() } }

    private var alive: Bool { link != nil && state.quietFor < 16 }

    /// Senden; hat der Fernseher inzwischen getrennt, einmal neu verbinden und wiederholen.
    private func deliver(repeats: Bool = true, _ message: () -> Data) async throws {
        if let l = link, alive {
            try KeyAge.check()
            do { try await l.send(message()); return } catch {
                KeyAge.trace?.maybeSent = true
                disconnect()
                if !repeats { throw TVError.notReachable }
            }
        }
        try await connect()
        guard let l = link else { throw TVError.notReachable }
        try KeyAge.check()
        do { try await l.send(message()) } catch {
            KeyAge.trace?.maybeSent = true
            disconnect()
            throw TVError.notReachable
        }
    }

    func disconnect() {
        loop?.cancel(); loop = nil
        link?.close(); link = nil
    }
}
