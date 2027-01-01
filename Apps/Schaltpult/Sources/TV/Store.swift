import Foundation
import SwiftUI
import UIKit
import Accessibility

/// Geräteliste und aktiver Fernseher. Nur lokal (UserDefaults als JSON; Schlüssel im Schlüsselbund).
@MainActor
@Observable
final class TVStore {
    static let key = "schaltpult.devices"
    static let currentKey = "schaltpult.current"
    /// Gratis: 1 Fernseher (SOLL 11). Mehr mit „Zapuno Voll“.
    static let freeDevices = 1

    private(set) var devices: [TVDevice] = []
    var currentID: UUID?
    var lastError: TVError?
    var busy = false
    private var clients: [UUID: TVClient] = [:]
    private let defaults: UserDefaults
    private let make: (TVDevice) -> TVClient

    /// Darf Zapuno überhaupt ins lokale Netzwerk? Gefragt wird nur, wenn etwas nicht antwortet.
    let access = LocalAccess()

    /// Was zu einem Fehler dasteht: Fehlt die Erlaubnis von iOS, ist das der Grund und nicht der Fernseher.
    func sentence(_ e: TVError) -> String { T(e == .notReachable ? access.key(or: e.messageKey) : e.messageKey) }

    /// Kurz unter „Keine Verbindung“. Nur vermutet: dann steht der Grund erst unter „Prüfen“.
    var silentSub: String { T(access.verdict == .denied ? "tv.access.sub" : "tv.silent.sub") }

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
        clients[d.id]?.disconnect(); clients[d.id] = nil; powers[d.id] = nil
        devices[i].host = tv.host
        if devices[i].model.isEmpty { devices[i].model = tv.model }
        devices[i].serial = tv.serial ?? devices[i].serial
        devices[i].ownName = tv.name
        devices[i].lastSeen = Date()
        if currentID == d.id { lastError = nil; note = nil }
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
        // Ein neuer Fernseher nimmt den Platz ein: Der entfernte käme sonst als zweiter ohne Kauf zurück.
        removed = nil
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
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // Ohne Namen stünde über dem Pult nichts mehr.
        guard !name.isEmpty, let i = devices.firstIndex(where: { $0.id == id }) else { return }
        devices[i].name = name
        save()
    }

    /// Ein eben entfernter Fernseher mit allem, was zu ihm gehört. Es bleibt nur im Speicher, bis die Seite verlassen wird.
    struct Removed: Equatable {
        let device: TVDevice
        let place: Int
        let wasCurrent: Bool
        let secret: String?
        let lastApp: String?
        let order: [String]
        let station: StationRight?
    }
    private(set) var removed: Removed?

    /// Entfernen mit Rückweg.
    func takeOut(_ id: UUID) {
        guard let i = devices.firstIndex(where: { $0.id == id }) else { return }
        let d = devices[i]
        let kept = Removed(device: d, place: i, wasCurrent: current?.id == id, secret: PairingStore.secret(for: d), lastApp: lastApp(for: d),
                           order: appOrder(for: d), station: StationRight.of(d, defaults))
        remove(id)
        removed = kept
    }

    /// „Rückgängig“: derselbe Fernseher am selben Platz, weiter gekoppelt.
    func putBack() {
        guard let r = removed else { return }
        removed = nil
        guard !devices.contains(where: { $0.id == r.device.id }) else { return }
        if let secret = r.secret { PairingStore.save(secret, for: r.device) }
        if let app = r.lastApp { defaults.set(app, forKey: Self.lastAppKey(r.device)) }
        if !r.order.isEmpty { setAppOrder(r.order, for: r.device) }
        r.station?.save(r.device, defaults)
        devices.insert(r.device, at: min(r.place, devices.count))
        if r.wasCurrent { select(r.device.id) }
        save()
    }

    func forgetRemoved() { removed = nil }

    func remove(_ id: UUID) {
        if let d = devices.first(where: { $0.id == id }) {
            PairingStore.remove(for: d)
            defaults.removeObject(forKey: Self.lastAppKey(d))
            defaults.removeObject(forKey: Self.appOrderKey(d))
            StationRight.forget(d, defaults)
        }
        clients[id]?.disconnect(); clients[id] = nil; powers[id] = nil; tookKey[id] = nil; wentOff.remove(id); unsure.remove(id)
        devices.removeAll { $0.id == id }
        if currentID == id {
            forget()
            currentID = devices.first?.id
        }
        save()
    }

    func select(_ id: UUID) {
        if currentID != id { forget() }
        currentID = id
        defaults.set(id.uuidString, forKey: Self.currentKey)
    }

    /// Was nur für den bisher gewählten Fernseher galt.
    private func forget() {
        volume = nil; lastError = nil; note = nil; echo = nil; reachable = nil; unpaired = false; owed = 0; sentMute = false; zap?.cancel(); trail = StationTrail(); runs(nil)
        offWatch?.cancel(); offWatch = nil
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

    /// Kennt der Fernseher Zapuno nicht mehr? Dann heißt die Mitte des Pults „Koppeln“.
    private(set) var unpaired = false

    /// Wie es um die Leitung steht. Bestimmt die Farben und die Mitte des Pults.
    enum Link { case ready, silent, unpaired }
    var link: Link { reachable == false ? .silent : (unpaired ? .unpaired : .ready) }

    /// Kurzer Fehlersatz zu einer einzelnen Taste, 4 s lang.
    private(set) var note: TVError?
    @ObservationIgnored private var noteFade: Task<Void, Never>?

    /// Was mehr als zwei Zeilen braucht, kommt als Blatt.
    enum Sheet: Identifiable, Equatable {
        case error(TVError)
        var id: String { switch self { case .error(let e): e.messageKey } }
    }
    var sheet: Sheet?

    /// Ein/Aus je Fernseher (`PowerSwitch`): bestimmt Befehl, Beschriftung und ob das Pult grau ist.
    private var powers: [UUID: PowerSwitch] = [:]
    private func power(of d: TVDevice) -> PowerSwitch { powers[d.id] ?? PowerSwitch(kind: d.brand.powerKind) }
    private var power: PowerSwitch { current.map { power(of: $0) } ?? PowerSwitch(kind: .toggles) }

    @discardableResult
    private func change<R>(_ d: TVDevice, _ work: (inout PowerSwitch) -> R) -> R {
        var p = power(of: d)
        let r = work(&p)
        if powers[d.id] != p { powers[d.id] = p }
        if p.isOff {
            wentOff.insert(d.id)
            if d.id == currentID { runs(nil) }
        }
        return r
    }
    /// War zuletzt aus und hat sich seitdem nicht gemeldet. Verschwindet er danach ganz aus dem WLAN, fragt Zapuno trotzdem weiter.
    @ObservationIgnored private var wentOff: Set<UUID> = []
    private var awaitsReturn: Bool { link == .silent && current.map { wentOff.contains($0.id) } == true }

    /// „Aus“ ist unterwegs oder kam an, bei einer Marke, die danach wirklich aus ist.
    var sentOff: Bool { power.isLeaving }
    /// Ausgeschaltet: Das Pult ist grau, bis er wieder antwortet.
    var isOff: Bool { power.isOff }
    /// So oft fragt Zapuno einen ausgeschalteten Fernseher, ob ihn inzwischen jemand eingeschaltet hat.
    @ObservationIgnored var offHold: Double = 10
    @ObservationIgnored private var offWatch: Task<Void, Never>?
    var looksOff: Bool { power.looksOff }
    /// Aus, und Zapuno kann ihn einschalten: Die Mitte des Pults heißt „Ein“.
    var turnsOn: Bool { link == .ready && power.face == .on }
    /// Aus, und nur er selbst oder seine Fernbedienung schaltet ihn ein: ein Satz statt einer Taste.
    var needsTurnOn: Bool { link == .ready && power.face == .atTV }
    /// Farbig nur, wenn Tasten gerade etwas bewirken.
    var isLit: Bool { link == .ready && !looksOff }
    /// Kann „Ein / Aus“ gerade etwas bewirken? Ohne Antwort nur bei Marken, deren Befehl auch einschalten kann.
    var powerMayHelp: Bool { link == .ready || (link == .silent && current?.brand.canPowerOn == true) }
    /// So oft fragt das Pult einen stummen Fernseher, solange „Keine Verbindung“ dasteht.
    @ObservationIgnored var silentHold: Double = 5

    /// Läuft, solange die Meldung zu sehen ist: Antwortet er wieder, verschwindet sie von selbst.
    func awaitReply() async {
        guard !ShotArgs.isActive else { return }
        while !Task.isCancelled, link == .silent {
            try? await Task.sleep(for: .seconds(silentHold))
            // Im Hintergrund nicht; bei der Rückkehr fragt `resume`.
            guard !Task.isCancelled, link == .silent else { return }
            // Eigene Aufgabe: Geht die Meldung mitten in der Frage weg, darf deren Abbruch nicht als „antwortet nicht“ gelten.
            if !isPaused { await Task { await probe(searching: false) }.value }
        }
    }

    /// Stumm, weil der Fernseher es gemeldet hat. Marken ohne Rückmeldung zeigen nur kurz, dass die Taste gesendet wurde.
    var isMuted: Bool { isLit && volume?.muted == true }
    /// Marken ohne Rückmeldung: Zapuno hat „Stumm“ gesendet, und seither kam keine Taste, die den Ton zurückbringt.
    private(set) var sentMute = false
    /// Steht statt „Stumm“ die Taste „Ton einschalten“ da? Was der Fernseher meldet, geht vor.
    var offersUnmute: Bool { isLit && (volume?.muted ?? sentMute) }
    /// Was dann darauf steht. Wo der Fernseher nichts meldet, schaltet derselbe Druck vielleicht stumm (jemand hat den Ton inzwischen mit
    /// der alten Fernbedienung zurückgeholt): „Ton ein / aus“ stimmt immer.
    var unmuteKey: String { volume == nil ? "key.sound" : "key.unmute" }

    /// Fragt ihn, ob er an ist. Sagt er nichts dazu, gilt „Aus“ nicht länger als behauptet; ob er an ist, bleibt dann offen (`unsure`).
    private func askPower(_ d: TVDevice) async {
        let p = power(of: d), wasOff = p.isOff
        guard p.kind != .toggles else { return }
        let on = try? await client(for: d).isOn()
        if on != nil { unsure.remove(d.id) } else if wasOff { unsure.insert(d.id) }
        hear(d, isOn: on, version: p.version)
    }

    /// „Aus“ blieb ohne Antwort: später einmal nachsehen, damit der Fehler nicht stehen bleibt, wenn er doch noch ausging.
    private func settlePower(_ d: TVDevice) async {
        try? await Task.sleep(for: .seconds(offHold))
        guard d.id == current?.id, !isPaused else { return }
        await probe(searching: false)
        guard d.id == current?.id, reachable == false else { return }
        if sheet == .error(.powerOff) { sheet = nil }
    }

    /// Galt als aus und hat die Nachfrage nicht beantwortet: Die Prüfung darf dann nicht „bereit“ sagen.
    @ObservationIgnored private var unsure: Set<UUID> = []

    private func hear(_ d: TVDevice, isOn: Bool?, version: Int) {
        let cameOn = change(d) { $0.heard(isOn: isOn, version: version) }
        guard d.id == current?.id else { return }
        if link == .ready && !isOff { wentOff.remove(d.id) }
        // Inzwischen ist er aus: „antwortet nicht“ stimmt nicht mehr.
        if isOff && sheet == .error(.powerOff) { sheet = nil }
        if isOff || awaitsReturn { volume = nil; watchOff() } else if cameOn { show(.on) }
    }

    /// Ist er aus, von Zeit zu Zeit nachsehen, statt „aus“ dauerhaft zu behaupten.
    private func watchOff() {
        guard offWatch == nil, power.kind == .offOnly, !ShotArgs.isActive else { return }
        offWatch = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(offHold))
                guard !Task.isCancelled else { return }
                guard isOff || awaitsReturn, !isPaused else { break }
                await probe(searching: false)
            }
            if !Task.isCancelled { offWatch = nil }
        }
    }

    /// Nur für Bildschirmfotos.
    func shotOff() {
        guard ShotArgs.isActive, let d = current else { return }
        change(d) { $0.heard(isOn: false, version: $0.version) }
    }

    /// Nur für Bildschirmfotos: „Stumm“ gesendet an einen, der nichts meldet.
    func shotMute() { if ShotArgs.isActive { sentMute = true } }

    /// Was der gezeichnete Fernseher gerade zurückgibt: jede gesendete Taste, kurz. Danach wieder Ruhe; gemerkt wird nichts.
    enum Echo: Equatable {
        case volume(TVVolume), text(String), arrow(TVKey), off, on
        /// Umgeschaltet: beide Namen hat der Fernseher gemeldet.
        case station(from: String, to: String, up: Bool)
    }
    private(set) var echo: Echo?
    /// Er antwortet in der Farbe der Taste: Sender, Ton oder Steuern. nil: ohne Farbe (Ein/Aus).
    enum Tint { case channel, tone, steer }
    private(set) var tint: Tint?
    /// Zählt die gezeigten Tasten, damit dieselbe Taste zweimal auch zweimal zu sehen ist.
    private(set) var echoes = 0
    @ObservationIgnored private var fade: Task<Void, Never>?
    @ObservationIgnored private var spoken: Task<Void, Never>?

    /// Uhren für die Dauer einer Anzeige und für die Nachfragen nach dem Umschalten; nur Tests stellen eigene.
    @ObservationIgnored var fadeSleep: @Sendable (Double) async throws -> Void = { try await Task.sleep(for: .seconds($0)) }
    @ObservationIgnored var zapSleep: @Sendable (Double) async throws -> Void = { try await Task.sleep(for: .seconds($0)) }

    /// `saying`: was VoiceOver ansagt, wenn es nicht „… gesendet“ ist.
    /// `lasting`: wie lange, wenn nicht wie üblich.
    func show(_ e: Echo, _ color: Tint? = nil, saying: String? = nil, lasting: Double? = nil) {
        echo = e
        tint = color
        echoes += 1
        fade?.cancel()
        // Bildschirmfotos: Die Anzeige bleibt stehen.
        guard !ShotArgs.isActive else { return }
        announce(saying ?? (e == .on ? e.words : T("a11y.sent", e.words)))
        // Ziffern bleiben länger stehen: Die nächste gehört vielleicht noch zur selben Sendernummer.
        var seconds = 1.2
        if case .text(let s) = e, s.allSatisfy(\.isNumber) { seconds = 2 }
        if case .station = e { seconds = 1.8 }
        if let lasting { seconds = lasting }
        fade = Task {
            try? await fadeSleep(seconds)
            if !Task.isCancelled { echo = nil }
        }
    }

    /// Zuletzt für VoiceOver gesagt (für Tests).
    @ObservationIgnored private(set) var said: String?

    /// VoiceOver: „ARD gesendet“. Beim Festhalten erst, wenn Ruhe ist.
    private func announce(_ words: String) {
        said = words
        guard UIAccessibility.isVoiceOverRunning else { return }
        spoken?.cancel()
        spoken = Task {
            try? await Task.sleep(for: .milliseconds(400))
            if !Task.isCancelled { AccessibilityNotification.Announcement(words).post() }
        }
    }

    /// Die Anzeige als Wort, z. B. „Netflix“ oder „Lautstärke 18“ (nil: gerade nichts).
    var shown: String? { echo?.words }

    /// Ein Befehl braucht spürbar lange (Fernseher wacht auf, WLAN schwach).
    private(set) var isWaiting = false
    /// Schlägt eine Taste fehl, sind alle hinter ihr wartenden hinfällig.
    private var round = 0
    /// Tasten laufen nacheinander: Reihenfolge bleibt erhalten, und nie verbinden zwei Tasten gleichzeitig.
    private var queue: Task<Void, Never>?
    private var pending = 0
    /// Was noch läuft oder wartet, damit eine Rückkehr in die App es beenden kann.
    @ObservationIgnored private var running: [Int: Task<Void, Never>] = [:]
    @ObservationIgnored private var ticket = 0
    /// Die App ist nicht vorn: Festhalten endet, Wartendes wird nicht nachgeholt.
    private(set) var isPaused = false
    /// Nach dieser Zeit wird eine Taste nicht mehr gesendet, auch nicht beim zweiten Versuch.
    @ObservationIgnored var keyLife: Double = 10

    /// Taste senden mit Tastgefühl; Fehler bleiben sichtbar (kein stilles Versagen, SOLL 4).
    /// `saying`: steht statt der Taste im Fernseher (Lieblingssender: „ARD“ statt der Ziffern; leer = gar nichts).
    /// `again`: Wiederholung beim Festhalten.
    func press(_ key: TVKey, saying: String? = nil, again: Bool = false, now: Date = Date()) {
        guard let d = current else { lastError = .noTV; return }
        // Zählt ab dem Druck, nicht ab dem Senden.
        let zaps = key == .channelUp || key == .channelDown, isQuick = zaps && now.timeIntervalSince(zapped) < zapRush
        if zaps { zapped = now }
        // Das Loslassen kam nicht an, weil die App in den Hintergrund ging.
        if again && isPaused { return }
        // Festhalten bei langsamem Fernseher: nicht aufstauen, sonst läuft die Lautstärke nach dem Loslassen weiter.
        if key.repeats && pending >= Self.crowd { return }
        if key == .power {
            switch change(d, { $0.press(at: now) }) {
            case .send: break
            case .explain:
                // Die Taste ist eben erst verschwunden (Doppeltipp): Der Satz steht schon da.
                key.feel(again: true)
                announce(T("tv.turnOn"))
                return
            case .busy, .settling:
                // Nicht noch einmal senden, aber auch nicht schweigen – und nichts als gesendet ausgeben.
                key.feel(again: true)
                show(.text(T("tv.moment")), saying: T("tv.moment"))
                return
            }
        }
        key.feel(again: again)
        let c = client(for: d)
        let before = queue
        let mine = round
        let until = ContinuousClock.now + .seconds(keyLife)
        pending += 1
        ticket += 1
        let me = ticket
        let task = Task {
            await before?.value
            defer { pending -= 1; running[me] = nil; payOwed() }
            // Im Hintergrund nur noch, was der Mensch einmal gedrückt hat („Aus“ und gleich das iPhone sperren).
            guard mine == round, !(isPaused && key.repeats) else {
                if key == .power { change(d) { $0.ended(.dropped, at: Date()) } }
                return
            }
            var wasOff = false
            // Der laufende Sender, unmittelbar bevor er wechselt: Gemerkt ist vielleicht keiner, oder jemand nahm die alte Fernbedienung.
            let leaving = zaps && !isQuick ? await askLeaving(d) : nil
            let trace = KeyTrace(), sent = Date()
            let failure = await KeyAge.$trace.withValue(trace, operation: {
                await KeyAge.$until.withValue(until, operation: {
                    await attempt(on: d) {
                        // „Aus“ kann ein LG im Bereitschafts-WLAN einschalten: vorher fragen. Ohne Auskunft wird gesendet.
                        if key == .power, d.brand.powerKind == .offOnly, try await c.isOn() == false { wasOff = true; return }
                        try await c.send(key)
                    }
                })
            })
            if key == .power {
                // Brach die Leitung erst nach dem Senden ab, kam es vielleicht an.
                let unclear = Task.isCancelled || trace.maybeSent
                let how: PowerSwitch.Ending = failure == nil ? (wasOff ? .alreadyOff : .accepted) : (unclear ? .unclear : .failed)
                change(d) { $0.ended(how, at: Date()) }
            } else { remember(d, took: failure) }
            if let e = failure {
                owed = 0
                // Beendet, weil die App im Hintergrund lag: kein Fehler, den jemand sehen müsste.
                guard !Task.isCancelled else { return }
                let gone = e == .notReachable || e == .timeout
                // Auch ohne Kopplung sind die wartenden Tasten hinfällig: Jede bekäme dieselbe Antwort.
                // Von einer Sendernummer darf nie nur ein Teil ankommen.
                if gone || saying != nil || d.brand.asksPairing(after: e) { round += 1 }
                if key == .power && gone { lastError = .powerOff }
                if d.id == current?.id && !(key == .power && gone) { report(lastError ?? e, on: d) }
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                // Vielleicht hat ihm der Router nur eine neue Adresse gegeben. Läuft daneben, die nächste Taste wartet nicht darauf.
                if gone { Task {
                    let answer = await access.ask(.device(d))
                    // „Ist er ganz aus …“ nur, wenn es nicht an iOS liegt; das sagt sonst das Pult.
                    if key == .power && answer != .denied && d.id == current?.id { report(.powerOff, on: d) }
                    await lookAgain(d)
                    if key == .power && e == .timeout && d.brand.powerKind == .offOnly { await settlePower(d) }
                } }
                return
            }
            guard d.id == current?.id else { return }
            switch key {
            case .volumeUp, .volumeDown, .mute, .channelUp, .channelDown: break
            case .up, .down, .left, .right: zap?.cancel(); trail.moved()
            default: loseStation(at: sent)
            }
            switch key {
            case .mute: sentMute.toggle()
            // Fast jeder Fernseher schaltet damit auch den Ton wieder ein: „Ton einschalten“ wäre dann falsch.
            case .volumeUp, .volumeDown, .power: sentMute = false
            default: break
            }
            settle(after: key, tuning: saying != nil)
            if key == .power {
                if isOff { volume = nil; watchOff() }
                if wasOff { announce(T("tv.turnOn")); return }
                if isOff { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
                if power.kind == .both && !isOff { show(.on); await refreshVolume(); return }
            } else if isOff {
                // Er nimmt eine Taste an: Ist er vielleicht wieder an?
                await askPower(d)
                guard d.id == current?.id else { return }
                // Er ist weiter aus: Dann steht im Fernseher auch kein „ARD“, das niemand sieht.
                if isOff {
                    // Das Beispiel schaltet Zapuno selbst ein: Dort genügt, dass er aus ist.
                    announce(T(needsTurnOn ? "tv.turnOn" : "key.power"))
                    return
                }
            }
            if let saying {
                if !saying.isEmpty { show(.text(saying), .channel) }
                return
            }
            if [.volumeUp, .volumeDown, .mute].contains(key) {
                guard pending == 1 else { return }
                await refreshVolume()
                if d.id == current?.id { show(volume.map { Echo.volume($0) } ?? Echo.text(d.brand.word(key)), .tone) }
            } else {
                // „Sender vor“ steht, bis der Fernseher den neuen Namen sicher genannt hat.
                show(Self.mirror(of: key, brand: d.brand, now: echo), key.tint, lasting: zaps && d.brand.tellsStation ? 2.8 : nil)
                if zaps { follow(d, up: key == .channelUp, isQuick: isQuick, leaving: leaving, sent: sent) }
            }
        }
        running[me] = task
        queue = task
    }

    /// Laufender Sender, wie der Fernseher ihn zuletzt nannte. nil: unbekannt, oder seitdem kann er gewechselt haben. Nach einer halben Minute
    /// gilt er nicht mehr: Vielleicht hat jemand mit der alten Fernbedienung umgeschaltet.
    var station: String? { trail.named.flatMap { Date().timeIntervalSince($0.at) < stationLife ? $0.name : nil } }
    @ObservationIgnored private var trail = StationTrail()
    @ObservationIgnored private var zap: Task<Void, Never>?
    @ObservationIgnored private var zapped = Date.distantPast
    /// Nach dem Umschalten braucht der Fernseher einen Moment, bis er den neuen Sender nennt; nur Tests setzen andere Werte ein.
    @ObservationIgnored var zapPause: Double = 0.45
    /// Dichter als das wird durchgeschaltet: Welchen der Sender er gerade nennt, ist dann nicht sicher.
    @ObservationIgnored var zapRush: Double = 2.5
    /// So lange nach der letzten Nachfrage kommt noch eine einzige: Auch ein sehr langsamer Fernseher ist dann beim neuen Sender.
    @ObservationIgnored var zapLate: Double = 6
    @ObservationIgnored var stationLife: Double = 30
    /// So lange wartet „Sender vor“ höchstens auf den Namen des laufenden Senders.
    @ObservationIgnored var zapAsk: Double = 0.3

    /// Eine Taste oder App, nach der ein anderer Sender laufen kann.
    private func loseStation(at sent: Date = Date()) { zap?.cancel(); trail.disturbed(at: sent, rest: zapLate, life: stationLife) }

    /// Fragt vor dem Umschalten nach dem laufenden Sender. Antwortet er nicht gleich, geht die Taste ohne Namen hinaus.
    private func askLeaving(_ d: TVDevice) async -> StationTrail.Answer? {
        guard d.brand.tellsStation, !ShotArgs.isActive, isLit, d.id == current?.id else { return nil }
        let c = client(for: d)
        // Steht die Leitung nicht, kostete der Aufbau mehr als die ganze Frage: Den macht die Taste selbst.
        guard await c.isReady() else { return nil }
        // Die Frage ist zu Ende, bevor die Taste folgt: Beide zugleich bauten sich gegenseitig die Leitung ab.
        let asked = Date(), name = try? await withTimeout(seconds: zapAsk) { try await c.station() }
        return name.map { StationTrail.Answer(name: $0, asked: asked, came: Date()) }
    }

    /// Umgeschaltet: viermal nachfragen. Beide Namen erscheinen erst, wenn der neue bestätigt ist (`StationTrail`); kommt danach noch ein
    /// anderer, wird es berichtigt. Schweigt er, bleibt es bei „Sender vor“, ebenso beim schnellen Durchschalten.
    /// Zuletzt wird in Ruhe einmal nachgesehen, ohne etwas zu zeigen.
    private func follow(_ d: TVDevice, up: Bool, isQuick: Bool, leaving: StationTrail.Answer?, sent: Date) {
        zap?.cancel()
        guard d.brand.tellsStation, !ShotArgs.isActive else { return }
        trail.pressed(at: sent, isQuick: isQuick, answer: leaving, rest: zapLate, life: stationLife)
        let first = echoes
        zap = Task {
            var shown = first
            for i in 0..<4 {
                try? await zapSleep(zapPause)
                guard !Task.isCancelled, !isPaused, isLit else { return }
                // Es wird noch gedrückt: Tasten gehen vor.
                guard pending == 0 else { continue }
                guard let now = await askStation(d), !Task.isCancelled, d.id == current?.id else { return }
                guard let pair = trail.heard(now, isLast: i == 3), echoes == shown else { continue }
                show(.station(from: pair.from, to: pair.to, up: up), .channel, saying: pair.to)
                shown = echoes
            }
            try? await zapSleep(zapLate)
            guard !Task.isCancelled, !isPaused, isLit, pending == 0, let now = await askStation(d), !Task.isCancelled, d.id == current?.id else { return }
            trail.rested(now)
        }
    }

    /// Hinter den Tasten anstellen, wie `probe`.
    private func askStation(_ d: TVDevice) async -> StationTrail.Answer? {
        let before = queue, c = client(for: d)
        let ask = Task { () -> StationTrail.Answer? in
            await before?.value
            let asked = Date()
            guard let name = try? await c.station() else { return nil }
            return StationTrail.Answer(name: name, asked: asked, came: Date())
        }
        queue = Task { _ = await ask.value }
        return await ask.value
    }

    /// Eine App, die Zapuno gestartet hat, und was zuletzt gesendet wurde: „Pause“ oder „Abspielen“.
    enum Playback: Equatable { case playing, paused }
    /// nil: Fernsehbild, oder Zapuno weiß es nicht. Was mit der alten Fernbedienung gestartet wurde, erfährt es nicht. Nach vier Stunden
    /// läuft wahrscheinlich längst etwas anderes.
    var playback: Playback? { app.flatMap { Date().timeIntervalSince($0.at) < 4 * 3600 ? $0.state : nil } }
    private var app: (state: Playback, at: Date)?

    private func runs(_ state: Playback?) {
        if state != nil || app != nil { app = state.map { ($0, Date()) } }
    }

    /// Was eine angekommene Taste an der laufenden App ändert. Alles, was zum Fernsehbild führt, beendet sie.
    /// Einzelne Ziffern nicht: Damit gibt man in Apps auch die PIN eines Profils ein. `tuning`: Sie gehören zu einem Lieblingssender.
    private func settle(after key: TVKey, tuning: Bool) {
        guard playback != nil else { return }
        if tuning { runs(nil); return }
        switch key {
        case .channelUp, .channelDown, .source, .home, .power: runs(nil)
        case .pause: runs(.paused)
        // Wo eine Taste beides tut, weiß Zapuno nicht, ob der Film gerade steht.
        case .play: runs(.playing)
        default: break
        }
    }

    /// Die Taste oben rechts beim Steuern, solange eine App läuft. Wo die Marke nur einen Befehl für beides hat, ist es immer derselbe.
    var pauseKey: TVKey? {
        guard isLit, let playback, let brand = current?.brand else { return nil }
        return brand.playToggles || playback == .paused ? .play : .pause
    }

    /// Nur für Bildschirmfotos.
    func shotApp(_ state: Playback) { if ShotArgs.isActive { runs(state) } }

    /// So viele Wiederholungen warten höchstens.
    private static let crowd = 3

    /// Lieblingssender: Ziffern nacheinander, dann OK. Der Name steht erst da, wenn alles angekommen ist.
    /// Wer schnell zwei Sender antippt (oder einen doppelt), bekommt keine gemischte Nummer: Der erste geht ganz hinaus, dann der letzte.
    func tune(_ number: String, name: String) {
        let mine = round, before = tuning
        wish += 1
        let my = wish
        tuning = Task {
            await before?.value
            guard my == wish else { return }
            for n in number.compactMap(\.wholeNumberValue) {
                guard mine == round, !isPaused else { return }
                press(.digit(n), saying: "")
                try? await Task.sleep(for: .milliseconds(250))
            }
            guard mine == round, !isPaused else { return }
            press(.ok, saying: name)
        }
    }

    @ObservationIgnored private var tuning: Task<Void, Never>?
    @ObservationIgnored private var wish = 0

    /// Schieben auf der Ton-Säule: Schritte, für die gerade kein Platz ist (oben positiv, unten negativ).
    private(set) var owed = 0

    /// Schnell geschoben: Jeder Schritt zählt. Was nicht gleich gesendet werden kann, folgt, sobald Platz ist.
    func slide(_ steps: Int) {
        owed += steps
        payOwed()
    }

    /// Losgelassen: Was noch offen ist, verfällt. Sonst liefe die Lautstärke von selbst weiter.
    func endSlide() { owed = 0 }

    private func payOwed() {
        while owed != 0 && pending < Self.crowd {
            let up = owed > 0
            owed -= up ? 1 : -1
            press(up ? .volumeUp : .volumeDown, again: true)
        }
    }

    /// Die App ist nicht mehr vorn.
    func pause() {
        isPaused = true
        owed = 0
        // Bis zur Rückkehr kann ihn jemand mit der alten Fernbedienung wieder laut gestellt oder umgeschaltet haben.
        sentMute = false
        zap?.cancel(); trail.paused()
    }

    /// Wieder vorn: Nichts von vorhin wird nachgeholt; ob er noch aus ist, sagt er selbst (`probe`).
    func resume() async {
        if isPaused {
            isPaused = false
            round += 1
            running.values.forEach { $0.cancel() }
        }
        await probe()
    }

    /// Wie eine Taste im Fernseher aussieht. Ziffern sammeln sich zur Sendernummer.
    static func mirror(of key: TVKey, brand: TVBrand, now: Echo?) -> Echo {
        if [.up, .down, .left, .right].contains(key) { return .arrow(key) }
        // Nur wo die Taste sicher ausschaltet; sonst weiß Zapuno nicht, ob das Bild gerade an- oder ausgeht.
        if key == .power { return !brand.canPowerOn || brand == .demo ? .off : .text(brand.word(key)) }
        if let n = TVKey.digits.firstIndex(of: key) {
            if case .text(let s) = now, !s.isEmpty, s.count < 4, s.allSatisfy(\.isNumber) { return .text(s + "\(n)") }
            return .text("\(n)")
        }
        return .text(brand.word(key))
    }

    /// Fehler dorthin, wo er hingehört: Keine Verbindung und fehlende Kopplung zeigt das ganze Pult,
    /// lange Sätze kommen als Blatt, kurze stehen 4 s beim Fernseher.
    private func report(_ e: TVError, on d: TVDevice) {
        if e == .notReachable || d.brand.asksPairing(after: e) { return }
        if e.isLong { sheet = .error(e); return }
        note = e
        noteFade?.cancel()
        guard !ShotArgs.isActive else { return }
        noteFade = Task {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled { note = nil }
        }
        if UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(T(e.messageKey)).post() }
    }

    /// Text senden. `true` erst, wenn der Fernseher ihn angenommen hat.
    func type(_ text: String) async -> Bool {
        guard let d = current, !text.isEmpty else { return false }
        let c = client(for: d)
        guard await attempt(on: d, { try await c.type(text) }) == nil else { return false }
        // Im Bereitschafts-WLAN nimmt ein LG Text auch ausgeschaltet an: nachfragen, bevor „Gesendet“ dasteht.
        guard d.id == current?.id, needsTurnOn else { return true }
        await askPower(d)
        guard d.id == current?.id, needsTurnOn else { return true }
        announce(T("tv.turnOn"))
        return false
    }

    /// Apps des gewählten Fernsehers in der eigenen Reihenfolge.
    func apps() async -> Result<[TVApp], TVError> {
        guard let d = current else { return .failure(.noTV) }
        let c = client(for: d)
        var list: [TVApp] = []
        if let e = await attempt(on: d, { list = try await c.apps() }) { return .failure(e) }
        return .success(TVApp.sorted(list, by: appOrder(for: d)))
    }

    /// App auf dem Fernseher starten; Fehler stehen beim Fernseher. `true`: angenommen, und ihr Name steht im Fernseher.
    @discardableResult
    func launch(_ app: TVApp) async -> Bool {
        guard let d = current else { return false }
        let c = client(for: d)
        if let e = await attempt(on: d, { try await c.launch(app.id) }) {
            if d.id == current?.id { report(e, on: d) }
            return false
        }
        defaults.set(app.id, forKey: Self.lastAppKey(d))
        guard d.id == current?.id else { return false }
        loseStation()
        runs(.playing)
        if isOff {
            await askPower(d)
            guard d.id == current?.id else { return false }
            // Er sagt selbst, dass er aus ist: Dann läuft dort auch keine App.
            if isOff { announce(T("tv.turnOn")); return false }
        }
        show(.text(app.name), .steer)
        return true
    }

    /// Zuletzt gestartete App je Fernseher (in „Apps“ an ihrem Platz markiert).
    func lastApp(for d: TVDevice) -> String? { defaults.string(forKey: Self.lastAppKey(d)) }
    static func lastAppKey(_ d: TVDevice) -> String { "schaltpult.lastApp.\(d.id.uuidString)" }

    /// Eigene Reihenfolge der Apps je Fernseher.
    func appOrder(for d: TVDevice) -> [String] { defaults.stringArray(forKey: Self.appOrderKey(d)) ?? [] }
    func setAppOrder(_ ids: [String], for d: TVDevice) { defaults.set(ids, forKey: Self.appOrderKey(d)) }
    private static func appOrderKey(_ d: TVDevice) -> String { "schaltpult.appOrder.\(d.id.uuidString)" }

    func refreshVolume() async {
        // Eben ausgeschaltet: Was er jetzt noch meldet, gilt gleich nicht mehr.
        guard let d = current, !sentOff else { volume = nil; return }
        let v = try? await client(for: d).volume()
        if d.id == current?.id && !sentOff {
            volume = v
            if let v { sentMute = v.muted }
        }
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
            if d.brand != .demo { access.opened(d.host) }
            if d.id == current?.id { reachable = true; unpaired = false; note = nil }
            return nil
        } catch {
            let e = error as? TVError ?? .notReachable
            if Task.isCancelled { return e }
            lastError = e
            guard d.id == current?.id else { return e }
            if e == .notReachable { reachable = false } else if d.brand.asksPairing(after: e) { reachable = true; unpaired = true }
            // Ohne Verbindung oder Kopplung gilt „aus“ nicht länger: Das Pult zeigt den nächsten Schritt, und „Aus“ kommt zurück.
            if link != .ready { hear(d, isOn: nil, version: power(of: d).version) }
            return e
        }
    }

    /// Antwortet er? Beim Öffnen der App, beim Wechsel des Fernsehers und bei der Rückkehr.
    /// `searching`: einen stummen auch unter neuer Adresse suchen (nicht, wenn er gerade ausgeschaltet wurde).
    func probe(searching: Bool = true) async {
        guard let d = current else { reachable = nil; return }
        let asked = power(of: d).version
        if ShotArgs.isActive { (reachable, unpaired) = ShotArgs.link } else if d.brand == .demo { reachable = true } else {
            let open = await isOpen(d)
            guard d.id == current?.id else { return }
            reachable = open
            if open { access.opened(d.host) } else {
                // Liegt es an iOS? Eben erst erlaubt: gleich noch einmal fragen.
                if await access.ask(.device(d)) == .freed {
                    let again = await isOpen(d)
                    guard d.id == current?.id else { return }
                    reachable = again
                }
                if reachable == false && searching { await lookAgain(d) }
            }
        }
        guard let now = current, link == .ready else {
            // Keine Antwort: Das sagt das Pult als „Keine Verbindung“, nicht als „Aus“.
            if !ShotArgs.isActive { hear(d, isOn: nil, version: asked) }
            return
        }
        // Erst nach der Kopplung fragen, sonst erschiene am Fernseher ungefragt „Zulassen?“.
        let paired = now.brand.pairing == .none || ShotArgs.isActive || PairingStore.secret(for: now) != nil
        unpaired = !paired
        guard paired else { hear(d, isOn: nil, version: asked); return }
        // Hinter den Tasten anstellen: Zwei Fragen zugleich bauten sich gegenseitig die Leitung ab.
        let before = queue
        let task = Task {
            await before?.value
            guard now.id == current?.id else { return }
            if !ShotArgs.isActive { await askPower(now) }
            guard now.id == current?.id else { return }
            await refreshVolume()
            guard now.brand.tellsStation, now.id == current?.id, isLit, !ShotArgs.isActive else { return }
            let name = try? await client(for: now).station()
            if now.id == current?.id && !isPaused { trail.opened(name, at: Date(), rest: zapLate) }
        }
        queue = task
        await task.value
    }

    /// Steht sein Anschluss offen? Nur Tests setzen eine andere Antwort ein.
    @ObservationIgnored var isOpen: (TVDevice) async -> Bool = { await TVFinder.isOpen(host: $0.host, port: $0.brand.probePort, timeout: 1.5) }

    /// Adresse des iPhones im WLAN; nur Tests setzen eine andere Antwort ein.
    @ObservationIgnored var ownAddress: () -> String? = { LocalNet.wifiAddress() }

    /// Sucht einen stummen Fernseher unter neuer Adresse, höchstens einmal je Minute (die Suche fragt das ganze WLAN ab).
    /// `asked`: Jemand hat auf „Prüfen“ gedrückt. Dann sucht es immer, oder wartet auf die Suche, die schon läuft.
    /// Ohne WLAN gibt es nichts zu suchen, und die Minute ist nicht verbraucht.
    @discardableResult
    func lookAgain(_ d: TVDevice, now: Date = Date(), asked: Bool = false) async -> Bool {
        guard d.brand != .demo, ownAddress() != nil, access.verdict != .denied else { return false }
        if let running = searches[d.id] {
            guard asked else { return false }
            return await running.value
        }
        guard asked || now.timeIntervalSince(searchedAt[d.id] ?? .distantPast) >= 60 else { return false }
        searchedAt[d.id] = now
        let search = Task { await findAgain(d) }
        searches[d.id] = search
        let found = await search.value
        searches[d.id] = nil
        guard found else { return false }
        if d.id == current?.id { reachable = true }
        return true
    }
    @ObservationIgnored private var searchedAt: [UUID: Date] = [:]
    @ObservationIgnored private var searches: [UUID: Task<Bool, Never>] = [:]
    /// Suche im WLAN; nur Tests setzen eine andere ein.
    @ObservationIgnored var search: (TVBrand) async -> [FoundTV] = { await TVFinder.scan(only: $0) }

    /// Beschriftung der Ein/Aus-Taste: immer das, was der nächste Druck tut. „Ein / Aus“, wo der Befehl umschaltet;
    /// „Ein“ nur, wo Zapuno ihn wirklich einschalten kann.
    var powerTitle: String {
        switch power.face {
        case .toggle: T("tafel.power")
        case .on: T("key.powerOn")
        case .off, .atTV: T("key.power")
        }
    }
    /// Zählt gegen den Gratis-Platz? Der Beispiel-Fernseher nicht.
    var realDevices: Int { devices.filter { $0.brand != .demo }.count }

    func needsPurchase(for brand: TVBrand, hasAccess: Bool) -> Bool {
        brand != .demo && !hasAccess && realDevices >= Self.freeDevices
    }

    /// Laufende Google-TV-Kopplungen je Adresse (Code wird am Fernseher gezeigt).
    private var atvPairings: [String: AndroidTVPairing] = [:]

    /// Steht der Code noch am Fernseher (Tippfehler: einfach noch einmal eingeben)?
    func showsCode(host: String) -> Bool { atvPairings[host]?.isOpen == true }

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
        clients[d.id]?.disconnect(); clients[d.id] = nil; powers[d.id] = nil
        let c = pin == nil ? make(d) : TVClients.make(for: d, pin: pin)
        do {
            // Samsung, LG: Hier wird immer neu gefragt. Mit dem alten Schlüssel wartete Zapuno nur 6 s, und der Mensch am
            // Fernseher hätte keine Zeit für „Zulassen“. Der alte Schlüssel bleibt liegen, bis ein neuer da ist: Klappt es
            // nicht oder beendet iOS die App dazwischen, gilt er weiter.
            try await c.connect(anew: d.brand.pairing == .allowOnTV)
            clients[d.id] = c
            if d.id == current?.id { lastError = nil; note = nil; reachable = true; unpaired = false }
            return nil
        } catch {
            c.disconnect()
            return error as? TVError ?? .notReachable
        }
    }

    /// Verbindungs-Prüfung für den aktuellen Fernseher.
    func check() async -> ConnectionCheck {
        if let shot = ShotArgs.check { return shot }
        let own = ownAddress()
        guard var d = current else { return .withoutTV(onWifi: own != nil) }
        if d.brand == .demo {
            let good = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .ok, ms: 12)
            return power(of: d).isOff ? good.whileOff() : good
        }
        // Vor der Nachfrage merken: Ohne Verbindung wird „aus“ gleich vergessen.
        if power(of: d).isOff { unsure.insert(d.id) }
        var start = Date(), open = await isOpen(d)
        if open { access.opened(d.host) } else if await access.ask(.device(d)) == .freed {
            start = Date()
            open = await isOpen(d)
        }
        // Vielleicht hat ihm der Router nur eine neue Adresse gegeben: einmal nachsehen, dann dort noch einmal fragen.
        if !open, await lookAgain(d, asked: true), let moved = devices.first(where: { $0.id == d.id }) {
            d = moved
            start = Date()
            open = await isOpen(d)
        }
        let same = own.map { $0.split(separator: ".").prefix(3) == d.host.split(separator: ".").prefix(3) } ?? false
        let ms = Int(Date().timeIntervalSince(start) * 1000)
        let answer: ConnectionCheck.Access = open ? await access(to: d) : .unclear
        // Das Pult dahinter soll denselben Stand zeigen.
        if d.id == current?.id {
            reachable = open
            if answer == .ok { unpaired = false } else if answer == .unpaired { unpaired = true }
            if link != .ready { hear(d, isOn: nil, version: power(of: d).version) }
        }
        let result = ConnectionCheck.evaluate(onWifi: own != nil, sameSubnet: same, reachable: open, access: answer, ms: open ? ms : nil,
                                              closed: access.isClosed ? access.key(or: "check.reach.fail") : nil)
        // LG und Philips antworten auch ausgeschaltet. Nur sie werden gefragt (`askPower`), die anderen Marken kostet das keine Zeit.
        guard answer == .ok || answer == .untested else { return result }
        await askPower(d)
        if power(of: d).isOff { return result.whileOff() }
        return unsure.contains(d.id) ? result.whileUnsure() : result
    }

    /// Fragt den Fernseher wirklich, ob er Befehle annimmt. Schweigt er nur, ist das kein Grund zum Koppeln.
    func access(to d: TVDevice) async -> ConnectionCheck.Access {
        if d.brand.pairing != .none && PairingStore.secret(for: d) == nil { return .unpaired }
        let c = client(for: d)
        do { try await withTimeout(seconds: 8) { try await c.verify() } } catch {
            return ConnectionCheck.Access(after: error as? TVError ?? .timeout)
        }
        // Ohne Kopplung verrät erst eine Taste, ob er sich steuern lässt: Auskünfte gibt ein Roku auch, wenn er Tasten ablehnt.
        guard d.brand.pairing == .none else { return .ok }
        return tookKey[d.id] ?? .untested
    }

    /// Hat er die letzte Taste angenommen, abgelehnt oder nicht unterstützt? Fehlt: noch keine gesendet. Gilt, solange die App läuft.
    @ObservationIgnored private var tookKey: [UUID: ConnectionCheck.Access] = [:]

    private func remember(_ d: TVDevice, took failure: TVError?) {
        switch failure {
        case nil: tookKey[d.id] = .ok
        case .denied?: tookKey[d.id] = .denied
        case .unsupportedModel?: tookKey[d.id] = .unsupported
        default: break
        }
    }

    /// Eine Taste kam als „nicht unterstützt“ zurück: Nur eine neue Taste kann das widerlegen, nicht die Prüfung allein.
    var refusedKey: Bool { current.map { tookKey[$0.id] == .unsupported } ?? false }

    /// Eine echte Taste zum Prüfen: „Start“ sieht man am Fernseher und verstellt nichts.
    func tryKey() async {
        press(.home)
        await queue?.value
    }
}

extension TVStore.Echo {
    /// Als Wort, für VoiceOver.
    var words: String {
        switch self {
        case .volume(let v): v.muted ? T("key.mute") : T("tv.volume", v.level)
        case .text(let s): s
        case .arrow(let key): key.word
        case .off: T("key.power")
        case .on: T("key.powerOn")
        case .station(_, let to, _): to
        }
    }
}

extension TVBrand {
    /// Wort auf der Taste. Es sagt, was der Befehl bei dieser Marke wirklich tut.
    func word(_ key: TVKey) -> String {
        switch key {
        case .power: T(canPowerOn ? "tafel.power" : "key.power")
        case .play: T(playToggles ? "key.play" : "kb.play")
        // Roku kennt keine Quellen-Auswahl, nur einzelne Eingänge.
        case .source: self == .roku ? "HDMI 1" : key.word
        default: key.word
        }
    }
}

extension TVKey {
    /// Tastgefühl: jede Aufgabe fühlt sich anders an, Wiederholungen beim Festhalten leise.
    var touch: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .power: .heavy
        case .volumeUp, .volumeDown, .mute: .soft
        case .channelUp, .channelDown: .rigid
        case .ok: .medium
        default: .light
        }
    }

    /// Farbe, in der der gezeichnete Fernseher antwortet.
    var tint: TVStore.Tint? {
        switch self {
        case .power: nil
        case .volumeUp, .volumeDown, .mute: .tone
        case .channelUp, .channelDown: .channel
        default: .steer
        }
    }

    @MainActor
    func feel(again: Bool) {
        if again { UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.5) } else {
            UIImpactFeedbackGenerator(style: touch).impactOccurred()
        }
    }

    /// Kurzes Wort für Fernseher und Tasten.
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
        case .play: T("kb.play")
        case .pause: T("key.pause")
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
    /// Braucht mehr als zwei Zeilen beim Fernseher: kommt als Blatt.
    var isLong: Bool { self == .noField || self == .unsupportedModel || self == .powerOff }

    /// Klartext-Schlüssel für die Oberfläche.
    var messageKey: String {
        switch self {
        case .noTV: "err.none"
        case .notReachable: "err.reach"
        case .denied: "err.denied"
        case .needsPairing: "err.pair"
        case .unsupportedKey: "err.key"
        case .unsupportedModel: "err.model"
        case .noField: "err.field"
        case .powerOff: "err.power"
        case .timeout: "err.timeout"
        case .protocolError: "err.protocol"
        }
    }
}
