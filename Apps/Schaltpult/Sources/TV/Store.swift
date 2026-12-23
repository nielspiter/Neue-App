import Foundation
import SwiftUI
import UIKit

/// Geräteliste und aktiver Fernseher. Nur lokal (UserDefaults als JSON; Schlüssel im Schlüsselbund).
@MainActor
@Observable
final class TVStore {
    static let key = "schaltpult.devices"
    static let currentKey = "schaltpult.current"
    /// Gratis: 1 Fernseher (SOLL 11). Mehr mit „Schaltpult Voll“.
    static let freeDevices = 1

    private(set) var devices: [TVDevice] = []
    var currentID: UUID?
    var lastError: TVError?
    var busy = false
    private var clients: [UUID: TVClient] = [:]
    private let defaults: UserDefaults
    private let make: (TVDevice) -> TVClient

    /// `make` nur für Tests (nachgebauter Fernseher).
    init(defaults: UserDefaults = .standard, make: @escaping (TVDevice) -> TVClient = { TVClients.make(for: $0) }) {
        self.defaults = defaults
        self.make = make
        if let d = defaults.data(forKey: Self.key), let list = try? JSONDecoder().decode([TVDevice].self, from: d) { devices = list }
        currentID = defaults.string(forKey: Self.currentKey).flatMap(UUID.init) ?? devices.first?.id
    }

    var current: TVDevice? { devices.first { $0.id == currentID } ?? devices.first }

    /// Bekannter Fernseher unter neuer Adresse: Name, Kopplung und Platz bleiben, nur die Adresse ändert sich.
    func move(_ d: TVDevice, to tv: FoundTV) {
        guard let i = devices.firstIndex(where: { $0.id == d.id }) else { return }
        clients[d.id]?.disconnect(); clients[d.id] = nil
        devices[i].host = tv.host
        if devices[i].model.isEmpty { devices[i].model = tv.model }
        devices[i].serial = tv.serial ?? devices[i].serial
        devices[i].ownName = tv.name
        devices[i].lastSeen = Date()
        if currentID == d.id { lastError = nil }
        save()
    }

    /// Welche gespeicherten Fernseher der Marke antworten unter ihrer Adresse nicht (mehr)?
    func silent(_ brand: TVBrand) async -> Set<UUID> {
        var out: Set<UUID> = []
        for d in devices where d.brand == brand && d.brand != .demo {
            if await !TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1) { out.insert(d.id) }
        }
        return out
    }

    /// Der Fernseher antwortet nicht mehr: im eigenen WLAN nachsehen, ob er eine neue Adresse bekommen hat.
    /// `true` = wiedergefunden und übernommen.
    func findAgain(_ d: TVDevice) async -> Bool {
        guard d.brand != .demo else { return false }
        for tv in await search(d.brand) where tv.host != d.host {
            if case .same(let known) = tv.match(devices, silent: [d.id]), known.id == d.id {
                move(d, to: tv)
                return true
            }
        }
        return false
    }

    /// Was geschieht beim Tippen auf „Verbinden“?
    enum Step: Equatable { case adopt(TVDevice), ask(TVDevice), paywall, connect }

    func step(for tv: FoundTV, silent: Set<UUID>, hasAccess: Bool) -> Step {
        switch tv.match(devices, silent: silent) {
        case .same(let d): .adopt(d)
        case .ask(let d): .ask(d)
        case .new: needsPurchase(for: tv.brand, hasAccess: hasAccess) ? .paywall : .connect
        }
    }

    func add(_ d: TVDevice) {
        // Neu gekoppelt: derselbe Eintrag am selben Platz.
        if let i = devices.firstIndex(where: { $0.id == d.id }) {
            devices[i] = d
        } else {
            devices.removeAll { $0.host == d.host && $0.brand == d.brand }
            devices.append(d)
        }
        select(d.id)
        save()
    }

    func rename(_ id: UUID, to name: String) {
        guard let i = devices.firstIndex(where: { $0.id == id }) else { return }
        devices[i].name = name
        save()
    }

    func remove(_ id: UUID) {
        if let d = devices.first(where: { $0.id == id }) {
            PairingStore.remove(for: d)
            defaults.removeObject(forKey: Self.lastAppKey(d))
            defaults.removeObject(forKey: Self.appOrderKey(d))
        }
        clients[id]?.disconnect(); clients[id] = nil
        devices.removeAll { $0.id == id }
        if currentID == id { currentID = devices.first?.id }
        save()
    }

    func select(_ id: UUID) {
        if currentID != id { volume = nil; lastError = nil; echo = nil; reachable = nil }
        currentID = id
        defaults.set(id.uuidString, forKey: Self.currentKey)
    }

    private func save() {
        if let d = try? JSONEncoder().encode(devices) { defaults.set(d, forKey: Self.key) }
    }

    func client(for d: TVDevice) -> TVClient {
        if let c = clients[d.id] { return c }
        let c = make(d)
        clients[d.id] = c
        return c
    }

    /// Echte Lautstärke, falls der Fernseher sie verrät (sonst nil: kein Schein-Wert).
    private(set) var volume: TVVolume?

    /// Antwortet der aktive Fernseher? nil = noch nicht geprüft.
    private(set) var reachable: Bool?

    /// Was der Umriss gerade spiegelt: jede angenommene Taste, 2 s lang, dann steht dort wieder der Name des Geräts.
    enum Echo: Equatable {
        case volume(TVVolume), text(String), arrow(TVKey), off
    }
    private(set) var echo: Echo?
    /// Zählt die gespiegelten Tasten, damit dieselbe Taste zweimal auch zweimal zu sehen ist.
    private(set) var echoes = 0
    @ObservationIgnored private var fade: Task<Void, Never>?

    func show(_ e: Echo) {
        echo = e
        echoes += 1
        fade?.cancel()
        // Bildschirmfotos: Die Anzeige bleibt stehen.
        guard !ShotArgs.isActive else { return }
        fade = Task {
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { echo = nil }
        }
    }

    /// Die Anzeige als Wort, z. B. „Netflix“ oder „Lautstärke 18“ (nil: gerade nichts).
    var shown: String? {
        switch echo {
        case .volume(let v): v.muted ? T("key.mute") : T("tv.volume", v.level)
        case .text(let s): s
        case .arrow, .off, nil: nil
        }
    }

    /// Zählt Antworten des Fernsehers; der Umriss auf dem Pult leuchtet dabei kurz auf.
    private(set) var answers = 0
    /// Ein Befehl braucht spürbar lange (Fernseher wacht auf, WLAN schwach).
    private(set) var isWaiting = false
    /// Schlägt eine Taste fehl, sind alle hinter ihr wartenden hinfällig.
    private var round = 0
    /// Tasten laufen nacheinander: Reihenfolge bleibt erhalten, und nie verbinden zwei Tasten gleichzeitig.
    private var queue: Task<Void, Never>?
    private var pending = 0

    /// Taste senden mit Tippgefühl; Fehler bleiben sichtbar (kein stilles Versagen, SOLL 4).
    /// `saying`: steht statt der Taste im Umriss (Lieblingssender: „ARD“ statt der Ziffern).
    func press(_ key: TVKey, saying: String? = nil) {
        guard let d = current else { lastError = .needsPairing; return }
        // Festhalten bei langsamem Fernseher: nicht aufstauen, sonst läuft die Lautstärke nach dem Loslassen weiter.
        if key.repeats && pending >= 3 { return }
        UIImpactFeedbackGenerator(style: key == .ok ? .medium : .light).impactOccurred()
        let c = client(for: d)
        let before = queue
        let mine = round
        pending += 1
        queue = Task {
            await before?.value
            defer { pending -= 1 }
            guard mine == round else { return }
            if let e = await attempt(on: d, { try await c.send(key) }) {
                let gone = e == .notReachable || e == .timeout
                // Auch ohne Kopplung sind die wartenden Tasten hinfällig: Jede bekäme dieselbe Antwort.
                if gone || e == .needsPairing { round += 1 }
                lastError = key == .power && gone ? .powerOff : e
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                // Vielleicht hat ihm der Router nur eine neue Adresse gegeben. Läuft daneben, die nächste Taste wartet nicht darauf.
                if gone { Task { await lookAgain(d) } }
                return
            }
            if d.brand.answers { answers += 1 }
            guard d.id == current?.id else { return }
            if let saying { show(.text(saying)); return }
            if [.volumeUp, .volumeDown, .mute].contains(key) {
                guard pending == 1 else { return }
                await refreshVolume()
                if d.id == current?.id { show(volume.map { Echo.volume($0) } ?? Echo.text(key.word)) }
            } else {
                show(Self.mirror(of: key, brand: d.brand, now: echo))
            }
        }
    }

    /// Wie eine Taste im Umriss aussieht. Ziffern sammeln sich zur Sendernummer.
    static func mirror(of key: TVKey, brand: TVBrand, now: Echo?) -> Echo {
        if [.up, .down, .left, .right].contains(key) { return .arrow(key) }
        // Nur wo die Taste sicher ausschaltet; sonst weiß Zapuno nicht, ob das Bild gerade an- oder ausgeht.
        if key == .power { return !brand.canPowerOn || brand == .demo ? .off : .text(key.word) }
        if let n = TVKey.digits.firstIndex(of: key) {
            if case .text(let s) = now, !s.isEmpty, s.count < 4, s.allSatisfy(\.isNumber) { return .text(s + "\(n)") }
            return .text("\(n)")
        }
        return .text(key.word)
    }

    /// Text senden. `true` erst, wenn der Fernseher ihn angenommen hat.
    func type(_ text: String) async -> Bool {
        guard let d = current, !text.isEmpty else { return false }
        let c = client(for: d)
        return await attempt(on: d) { try await c.type(text) } == nil
    }

    /// App auf dem Fernseher starten; Fehler erscheinen in `lastError`.
    func launch(_ app: TVApp) async {
        guard let d = current else { return }
        let c = client(for: d)
        guard await attempt(on: d, { try await c.launch(app.id) }) == nil else { return }
        defaults.set(app.id, forKey: Self.lastAppKey(d))
        if d.brand.answers { answers += 1 }
        if d.id == current?.id { show(.text(app.name)) }
    }

    /// Zuletzt gestartete App je Fernseher (steht im Bereich „Apps“ groß oben).
    func lastApp(for d: TVDevice) -> String? { defaults.string(forKey: Self.lastAppKey(d)) }
    private static func lastAppKey(_ d: TVDevice) -> String { "schaltpult.lastApp.\(d.id.uuidString)" }

    /// Eigene Reihenfolge der Apps je Fernseher.
    func appOrder(for d: TVDevice) -> [String] { defaults.stringArray(forKey: Self.appOrderKey(d)) ?? [] }
    func setAppOrder(_ ids: [String], for d: TVDevice) { defaults.set(ids, forKey: Self.appOrderKey(d)) }
    private static func appOrderKey(_ d: TVDevice) -> String { "schaltpult.appOrder.\(d.id.uuidString)" }

    func refreshVolume() async {
        guard let d = current else { volume = nil; return }
        let v = try? await client(for: d).volume()
        if d.id == current?.id { volume = v }
    }

    /// Führt einen Befehl aus und merkt sich den Fehler (nil = geklappt).
    private func attempt(on d: TVDevice, _ work: () async throws -> Void) async -> TVError? {
        let slow = Task {
            try await Task.sleep(for: .milliseconds(700))
            isWaiting = true
        }
        defer { slow.cancel(); isWaiting = false }
        do {
            try await work()
            lastError = nil
            if d.id == current?.id { reachable = true }
        } catch let e as TVError { lastError = e } catch { lastError = .notReachable }
        if lastError == .notReachable, d.id == current?.id { reachable = false }
        return lastError
    }

    /// Antwortet er? Beim Öffnen einer Seite mit dem Umriss und bei der Rückkehr in die App.
    func probe() async {
        guard let d = current else { reachable = nil; return }
        if d.brand == .demo || ShotArgs.state == "pair" { reachable = true } else {
            let open = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
            guard d.id == current?.id else { return }
            reachable = open
            if !open { await lookAgain(d) }
        }
        guard let now = current, ShotArgs.state != "pair" else { return }
        // Erst nach der Kopplung fragen, sonst erschiene am Fernseher ungefragt „Zulassen?“.
        let paired = now.brand.pairing == .none || PairingStore.secret(for: now) != nil
        if reachable == true && paired { await refreshVolume() }
    }

    /// Sucht einen stummen Fernseher unter neuer Adresse, höchstens einmal je Minute (die Suche fragt das ganze WLAN ab).
    @discardableResult
    func lookAgain(_ d: TVDevice, now: Date = Date()) async -> Bool {
        guard d.brand != .demo, now.timeIntervalSince(searchedAt[d.id] ?? .distantPast) >= 60 else { return false }
        searchedAt[d.id] = now
        guard await findAgain(d) else { return false }
        if d.id == current?.id { reachable = true }
        return true
    }
    @ObservationIgnored private var searchedAt: [UUID: Date] = [:]
    /// Suche im WLAN; nur Tests setzen eine andere ein.
    @ObservationIgnored var search: (TVBrand) async -> [FoundTV] = { await TVFinder.scan(only: $0) }

    /// Beschriftung der Ein/Aus-Taste: „Ein / Aus“ nur, wo Einschalten übers WLAN überhaupt möglich ist.
    var powerTitle: String { T(current?.brand.canPowerOn == false ? "key.power" : "tafel.power") }

    /// Zählt gegen den Gratis-Platz? Der Beispiel-Fernseher nicht.
    var realDevices: Int { devices.filter { $0.brand != .demo }.count }

    func needsPurchase(for brand: TVBrand, hasAccess: Bool) -> Bool {
        brand != .demo && !hasAccess && realDevices >= Self.freeDevices
    }

    /// Laufende Google-TV-Kopplungen je Adresse (Code wird am Fernseher gezeigt).
    private var atvPairings: [String: AndroidTVPairing] = [:]

    /// Google TV: Kopplung beginnen, danach zeigt der Fernseher einen 6-stelligen Code.
    func startPairing(host: String) async -> TVError? {
        busy = true
        defer { busy = false }
        atvPairings[host]?.cancel()
        let p = AndroidTVPairing(host: host)
        do {
            try await p.start()
            atvPairings[host] = p
            return nil
        } catch let e as TVError { return e } catch { return .notReachable }
    }

    /// Koppeln (Samsung/LG: „Zulassen“ am Fernseher; Sony: PIN/Vorab-Schlüssel; Google TV: Code vom Fernseher).
    func pair(_ d: TVDevice, pin: String? = nil) async -> TVError? {
        busy = true
        defer { busy = false }
        if d.brand == .androidTV {
            guard let p = atvPairings[d.host], let pin else { return .needsPairing }
            do {
                try await p.finish(pin: pin)
                atvPairings[d.host] = nil
                PairingStore.save("paired", for: d)
            } catch let e as TVError { return e } catch { return .notReachable }
        }
        // Samsung, LG: Hier wird immer neu gefragt. Mit dem alten Schlüssel wartete Zapuno nur 6 s, und der Mensch am
        // Fernseher hätte keine Zeit für „Zulassen“. Klappt es nicht, bleibt der alte Schlüssel.
        let old = d.brand.pairing == .allowOnTV ? PairingStore.secret(for: d) : nil
        if old != nil { PairingStore.remove(for: d) }
        clients[d.id]?.disconnect(); clients[d.id] = nil
        let c = pin == nil ? make(d) : TVClients.make(for: d, pin: pin)
        do {
            try await c.connect()
            clients[d.id] = c
            if d.id == current?.id { lastError = nil; reachable = true }
            return nil
        } catch {
            c.disconnect()
            if let old { PairingStore.save(old, for: d) }
            return error as? TVError ?? .notReachable
        }
    }

    /// Verbindungs-Prüfung für den aktuellen Fernseher.
    func check() async -> ConnectionCheck {
        let own = LocalNet.wifiAddress()
        guard let d = current else {
            return ConnectionCheck.evaluate(onWifi: own != nil, sameSubnet: false, reachable: false, allowed: nil, ms: nil)
        }
        if d.brand == .demo { return ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, allowed: true, ms: 12) }
        let same = own.map { $0.split(separator: ".").prefix(3) == d.host.split(separator: ".").prefix(3) } ?? false
        let start = Date()
        let open = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
        let ms = Int(Date().timeIntervalSince(start) * 1000)
        var allowed: Bool? = nil
        if open {
            allowed = await isAllowed(d)
        }
        return ConnectionCheck.evaluate(onWifi: own != nil, sameSubnet: same, reachable: open, allowed: allowed, ms: open ? ms : nil)
    }

    /// Fragt den Fernseher wirklich: true = nimmt Befehle an, false = abgelehnt, nil = noch nicht gekoppelt oder unklar.
    private func isAllowed(_ d: TVDevice) async -> Bool? {
        if d.brand.pairing != .none && PairingStore.secret(for: d) == nil { return nil }
        let c = client(for: d)
        do { try await withTimeout(seconds: 8) { try await c.verify() }; return true } catch let e as TVError { return Self.allowed(after: e) } catch { return nil }
    }

    static func allowed(after e: TVError) -> Bool? { e == .denied || e == .unsupportedModel ? false : nil }
}

extension TVKey {
    /// Kurzes Wort für den Umriss.
    var word: String {
        switch self {
        case .up: T("key.up")
        case .down: T("key.down")
        case .left: T("key.left")
        case .right: T("key.right")
        case .power: T("tafel.power")
        case .ok: T("key.ok")
        case .back: T("key.back")
        case .home: T("key.home")
        case .menu: T("key.menu")
        case .volumeUp: T("key.volUp")
        case .volumeDown: T("key.volDown")
        case .mute: T("key.mute")
        case .channelUp: T("tafel.next")
        case .channelDown: T("tafel.prev")
        case .source: T("key.source")
        case .info: T("key.info")
        case .play, .pause: T("key.play")
        case .rewind: "‹‹"
        case .forward: "››"
        case .red: T("key.red")
        case .green: T("key.green")
        case .yellow: T("key.yellow")
        case .blue: T("key.blue")
        default: TVKey.digits.firstIndex(of: self).map(String.init) ?? ""
        }
    }
}

extension TVError {
    /// Hilft hier nur ein neues Koppeln?
    var asksPairing: Bool { self == .needsPairing || self == .denied }

    /// Klartext-Schlüssel für die Oberfläche.
    var messageKey: String {
        switch self {
        case .notReachable: "err.reach"
        case .denied: "err.denied"
        case .needsPairing: "err.pair"
        case .unsupportedKey: "err.key"
        case .unsupportedBrand: "err.brand"
        case .unsupportedModel: "err.model"
        case .noField: "err.field"
        case .powerOff: "err.power"
        case .timeout: "err.timeout"
        case .protocolError: "err.protocol"
        }
    }
}
