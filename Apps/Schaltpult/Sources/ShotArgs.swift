import CoreGraphics
import Foundation

/// Nur für automatische Bildschirmfotos in der CI (Apps/Schaltpult/screenshots.txt):
/// `-seedDemo YES` legt Beispiel-Fernseher an, `-startPage devices,me` öffnet Seiten der Reihe nach,
/// `-shotState digits|off|pair|muted|two|long|ard|arrow|unlocked|empty|found|none|foundlist|roku|noprice|allow|code|fail|psk|address|ask|bad|open`
/// zeigt Zustände, die sonst einen echten Fernseher brauchen (auch `louder`, `half`, `full` (Lautstärke 18, 50, 100), `noallow`, `nokey`, `notv`, `typed`, `more`; ausgeschaltet: `line`, `dot`, `dark`; `asked`: Schloss angetippt; `holding`: Schloss halb gefüllt; `closed`: Tastatur-Seite mit geschlossener iPhone-Tastatur; `philips`: nimmt keinen Text an; `google`: Google TV; `unsaid`: verrät die Lautstärke nicht, „Stumm“ gesendet; Kamera: `far`, `sent` die Blätter, `reading`, `weak`, `offline`, `unread`, `fits`, `unsure`, `search` (Marke gelesen, System unbekannt), `nofit` die Seiten danach, `pick` die Wahl der Marke, `loading` ein Bild aus der Mediathek lädt; `stopped`: Suche abgebrochen; `flow` der echte Ablauf mit dem Beispielfoto; `arrive30`, `arrive70`: das Zeichen wird zum Pult; `zap`: mitten im Umschalten von ARD zu ZDF; `noaccess`, `maybeaccess`: iOS verbietet das lokale Netzwerk, sicher oder vermutlich; `noproof`: nichts gefunden, und die Erlaubnis ist nicht bewiesen; `demo`: der Beispiel-Fernseher; `launched`: eben eine App geöffnet; `removed`: der letzte Fernseher eben entfernt; `long`: „ARD Mediathek“ läuft; `app`, `paused`: eine App läuft oder steht). Mehrere mit Komma.
/// `-shotSmall YES` zeigt die Maße des kleinen iPhones, `-shotFrame 320x568` jede andere Größe. Es wird nie etwas gesucht oder gesendet.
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

    /// Kleinerer Bildschirm als Ausschnitt; nil: der ganze.
    static var frame: CGSize? {
        guard isActive else { return nil }
        let sides = (UserDefaults.standard.string(forKey: "shotFrame") ?? "").split(separator: "x").compactMap { Double($0) }
        if sides.count == 2 { return CGSize(width: sides[0], height: sides[1]) }
        return UserDefaults.standard.bool(forKey: "shotSmall") ? CGSize(width: 375, height: 667) : nil
    }

    static func has(_ state: String) -> Bool { states.contains(state) }

    /// Standbild beim Ausschalten: Linie, Punkt oder das Wort „Aus“.
    static var tube: TVFace.Tube { has("line") ? .line : (has("dot") ? .dot : .word) }

    /// Standbild auf dem Weg vom Zeichen zum Pult.
    static var arrival: Double? { has("arrive30") ? 0.3 : (has("arrive70") ? 0.7 : nil) }

    /// Standbild beim Umschalten: halber Weg.
    static var way: Double { has("zap") ? 0.5 : 1 }

    /// Fehlt die Erlaubnis von iOS?
    private static var blocked: Bool { has("noaccess") || has("maybeaccess") }

    static let found = FoundTV(host: "192.168.178.49", brand: .lg, name: "LG webOS", model: "")

    private static var brand: TVBrand {
        for (state, brand) in [("roku", .roku), ("demo", .demo), ("philips", .philips), ("google", .androidTV)] as [(String, TVBrand)] where has(state) { return brand }
        return .lg
    }

    /// Lautstärke: üblich, `half` oder `full`.
    private static var level: Int { has("full") ? 100 : (has("half") ? 50 : 18) }

    static func client(for d: TVDevice) -> TVClient { isActive ? DemoClient(device: d, muted: has("muted"), tells: !has("unsaid"), level: level) : TVClients.make(for: d) }

    /// Seiten nach dem Foto vom Typenschild.
    static var labelPage: String? { ["reading", "weak", "offline", "unread", "fits", "unsure", "search", "nofit"].first { has($0) } }

    static var link: (Bool?, Bool) { (!has("off"), has("pair")) }

    static var search: (Connector.Phase, [FoundTV]) {
        if has("found") { return (.found, [found]) }
        return (has("none") || has("stopped") || blocked ? .nothing : .searching, [])
    }

    static var check: ConnectionCheck? {
        guard isActive else { return nil }
        if has("notv") { return .withoutTV(onWifi: true) }
        let result = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: !has("bad") && !blocked, access: has("noallow") ? .denied : (has("nokey") ? .untested : .ok), ms: 12,
                                              closed: has("noaccess") ? "err.access" : (has("maybeaccess") ? "err.access.maybe" : nil))
        return has("dark") ? result.whileOff() : result
    }

    @MainActor
    static func apply(store: TVStore, nav: AppNav, connector: Connector) {
        guard isActive else { return }
        let d = UserDefaults.standard
        if blocked { store.access.shot(has("noaccess") ? .denied : .maybe) }
        // Jedes Bild beginnt gleich, egal, was das vorige hinterlassen hat.
        for old in store.devices { store.remove(old.id) }
        d.removeObject(forKey: Prefs.favouritesKey)
        if d.bool(forKey: "seedDemo") {
            let tv = TVDevice(name: T("devices.shot.name"), brand: brand, host: "192.0.2.1", model: "OLED65C36LC", year: 2023)
            store.add(tv)
            if has("two") {
                store.add(TVDevice(name: T("devices.shot.bedroom"), brand: .samsung, host: "192.0.2.2", model: "GQ43Q60", year: 2022))
                store.select(tv.id)
            }
            if has("removed"), let last = store.devices.last { store.takeOut(last.id) }
            if arrival != nil { nav.arrival = tv.id }
            if !has("empty") { d.set("1|ARD,2|ZDF,3|NDR", forKey: Prefs.favouritesKey) }
            d.set(ATVMessage.commonApps.first { $0.name == "Netflix" }?.link, forKey: TVStore.lastAppKey(tv))
        }
        if has("ard") { store.show(.text("ARD"), .channel) }
        if has("zap") { store.show(.station(from: "ARD", to: "ZDF", up: true), .channel) }
        if has("long") { store.show(.text("ARD Mediathek"), .steer) }
        if has("long") || has("launched") || has("app") { store.shotApp(.playing) }
        if has("paused") { store.shotApp(.paused) }
        if has("arrow") { store.show(.arrow(.left), .steer) }
        if has("louder") || has("half") || has("full") { store.show(.volume(TVVolume(level: level, max: 100)), .tone) }
        if has("launched") { store.show(.text("Netflix"), .steer) }
        if has("unsaid") { store.shotMute() }
        if has("line") || has("dot") || has("dark") { store.shotOff() }
        if has("line") || has("dot") { store.show(.off) }
        nav.path = (d.string(forKey: "startPage") ?? "").split(separator: ",").compactMap { AppNav.Page(rawValue: String($0)) }
        let google = FoundTV(host: "192.168.178.52", brand: .androidTV, name: "Google TV", model: "")
        if has("allow") { connector.step = .waiting(FoundTV(host: "192.0.2.1", brand: .lg, name: T("devices.shot.name"), model: "")) }
        if has("fail") { connector.step = .failed(found, blocked ? .notReachable : .denied) }
        if has("code") { connector.step = .code(google) }
        if has("psk") { connector.step = .code(FoundTV(host: "192.168.178.53", brand: .sony, name: "Sony Bravia", model: "")) }
        if has("address") {
            connector.step = .address
            if blocked { connector.shotBlocked() }
        }
        if has("ask"), let old = store.devices.first { connector.move = .init(old: old, tv: found) }
        if has("foundlist") { connector.phase = .found; connector.found = [google] }
    }
}
