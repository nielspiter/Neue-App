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

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let d = defaults.data(forKey: Self.key), let list = try? JSONDecoder().decode([TVDevice].self, from: d) { devices = list }
        currentID = defaults.string(forKey: Self.currentKey).flatMap(UUID.init) ?? devices.first?.id
    }

    var current: TVDevice? { devices.first { $0.id == currentID } ?? devices.first }

    func add(_ d: TVDevice) {
        devices.removeAll { $0.host == d.host && $0.brand == d.brand }
        devices.append(d)
        select(d.id)
        save()
    }

    func rename(_ id: UUID, to name: String) {
        guard let i = devices.firstIndex(where: { $0.id == id }) else { return }
        devices[i].name = name
        save()
    }

    func remove(_ id: UUID) {
        if let d = devices.first(where: { $0.id == id }) { PairingStore.remove(for: d) }
        clients[id]?.disconnect(); clients[id] = nil
        devices.removeAll { $0.id == id }
        if currentID == id { currentID = devices.first?.id }
        save()
    }

    func select(_ id: UUID) {
        currentID = id
        defaults.set(id.uuidString, forKey: Self.currentKey)
    }

    private func save() {
        if let d = try? JSONEncoder().encode(devices) { defaults.set(d, forKey: Self.key) }
    }

    func client(for d: TVDevice) -> TVClient {
        if let c = clients[d.id] { return c }
        let c = TVClients.make(for: d)
        clients[d.id] = c
        return c
    }

    /// Taste senden mit Tippgefühl; Fehler bleiben sichtbar (kein stilles Versagen, SOLL 4).
    func press(_ key: TVKey) {
        guard let d = current else { lastError = .needsPairing; return }
        UIImpactFeedbackGenerator(style: key == .ok ? .medium : .light).impactOccurred()
        let c = client(for: d)
        Task {
            do { try await c.send(key); lastError = nil } catch let e as TVError { lastError = e; UINotificationFeedbackGenerator().notificationOccurred(.error) }
            catch { lastError = .notReachable }
        }
    }

    func type(_ text: String) {
        guard let d = current, !text.isEmpty else { return }
        let c = client(for: d)
        Task {
            do { try await c.type(text); lastError = nil } catch let e as TVError { lastError = e } catch { lastError = .notReachable }
        }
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
        let c = TVClients.make(for: d, pin: pin)
        do {
            try await c.connect()
            clients[d.id] = c
            return nil
        } catch let e as TVError { return e } catch { return .notReachable }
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
            switch d.brand.pairing {
            case .none: allowed = true
            case .allowOnTV, .pin: allowed = PairingStore.secret(for: d) != nil ? true : nil
            }
        }
        return ConnectionCheck.evaluate(onWifi: own != nil, sameSubnet: same, reachable: open, allowed: allowed, ms: open ? ms : nil)
    }
}

extension TVError {
    /// Klartext-Schlüssel für die Oberfläche.
    var messageKey: String {
        switch self {
        case .notReachable: "err.reach"
        case .denied: "err.denied"
        case .needsPairing: "err.pair"
        case .unsupportedKey: "err.key"
        case .unsupportedBrand: "err.brand"
        case .timeout: "err.timeout"
        case .protocolError: "err.protocol"
        }
    }
}
