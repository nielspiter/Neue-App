import Foundation

/// Nur für automatische Bildschirmfotos in der CI (Apps/Schaltpult/screenshots.txt):
/// `-seedDemo YES` legt Beispiel-Fernseher an, `-startPage devices,me` öffnet Seiten der Reihe nach,
/// `-shotState digits|off|pair|muted|sheet|two|long|ard|arrow|unlocked|empty|found|none|foundlist|roku|noprice|allow|code|fail|psk|address|ask|bad|open`
/// zeigt Zustände, die sonst einen echten Fernseher brauchen. Mehrere mit Komma. `-shotSmall YES` zeigt die Maße des kleinen iPhones. Es wird nie etwas gesucht oder gesendet.
enum ShotArgs {
    #if DEBUG
    static var isActive: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    private static var states: [String] {
        isActive ? (UserDefaults.standard.string(forKey: "shotState") ?? "").split(separator: ",").map(String.init) : []
    }
    #else
    static let isActive = false
    private static let states: [String] = []
    #endif

    static var isSmall: Bool { isActive && UserDefaults.standard.bool(forKey: "shotSmall") }

    static func has(_ state: String) -> Bool { states.contains(state) }

    static let found = FoundTV(host: "192.168.178.49", brand: .lg, name: "LG webOS", model: "")

    static func client(for d: TVDevice) -> TVClient { isActive ? DemoClient(device: d, muted: has("muted")) : TVClients.make(for: d) }

    static var link: (Bool?, Bool) { (!has("off"), has("pair")) }

    static var search: (Connector.Phase, [FoundTV]) {
        if has("found") { return (.found, [found]) }
        return (has("none") ? .nothing : .searching, [])
    }

    static var check: ConnectionCheck? {
        guard isActive else { return nil }
        return .evaluate(onWifi: true, sameSubnet: true, reachable: !has("bad"), allowed: true, ms: 12)
    }

    @MainActor
    static func apply(store: TVStore, nav: AppNav, connector: Connector) {
        guard isActive else { return }
        let d = UserDefaults.standard
        // Jedes Bild beginnt gleich, egal, was das vorige hinterlassen hat.
        for old in store.devices { store.remove(old.id) }
        d.removeObject(forKey: Prefs.favouritesKey)
        if d.bool(forKey: "seedDemo") {
            let tv = TVDevice(name: T("devices.shot.name"), brand: has("roku") ? .roku : .lg, host: "192.0.2.1", model: "OLED65C36LC", year: 2023)
            store.add(tv)
            if has("two") {
                store.add(TVDevice(name: T("devices.shot.bedroom"), brand: .samsung, host: "192.0.2.2", model: "GQ43Q60", year: 2022))
                store.select(tv.id)
            }
            if !has("empty") { d.set("1|ARD,2|ZDF,3|NDR", forKey: Prefs.favouritesKey) }
            d.set(ATVMessage.commonApps.first { $0.name == "Netflix" }?.link, forKey: TVStore.lastAppKey(tv))
        }
        if has("ard") { store.show(.text("ARD")) }
        if has("long") { store.show(.text("ARD Mediathek")) }
        if has("arrow") { store.show(.arrow(.left)) }
        if has("sheet") { store.show(.off); store.sheet = .powerOn }
        nav.path = (d.string(forKey: "startPage") ?? "").split(separator: ",").compactMap { AppNav.Page(rawValue: String($0)) }
        let google = FoundTV(host: "192.168.178.52", brand: .androidTV, name: "Google TV", model: "")
        if has("allow") { connector.step = .waiting(FoundTV(host: "192.0.2.1", brand: .lg, name: T("devices.shot.name"), model: "")) }
        if has("fail") { connector.step = .failed(found, .denied) }
        if has("code") { connector.step = .code(google) }
        if has("psk") { connector.step = .code(FoundTV(host: "192.168.178.53", brand: .sony, name: "Sony Bravia", model: "")) }
        if has("address") { connector.step = .address }
        if has("ask"), let old = store.devices.first { connector.move = .init(old: old, tv: found) }
        if has("foundlist") { connector.phase = .found; connector.found = [google] }
    }
}
