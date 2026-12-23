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
        volume = nil; lastError = nil; note = nil; echo = nil; reachable = nil; unpaired = false; owed = 0; powerAt = nil
        wake()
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
        case powerOn, error(TVError)
        var id: String { if case .error(let e) = self { e.messageKey } else { "powerOn" } }
    }
    var sheet: Sheet?

    /// „Aus“ ist unterwegs oder kam eben an, bei einer Marke, die sich so nicht wieder einschalten lässt. Gilt höchstens
    /// `offHold` Sekunden: Danach kann ihn längst jemand mit der Original-Fernbedienung eingeschaltet haben.
    private(set) var sentOff = false
    /// „Aus“ ist angekommen: Das Pult ist grau, bis er wieder antwortet.
    private(set) var isOff = false
    /// So lange heißt ein zweiter Druck „Einschalten geht nur am Fernseher“ statt noch einmal „Aus“.
    @ObservationIgnored var offHold: Double = 10
    @ObservationIgnored private var offEnd: Task<Void, Never>?
    /// Solange der Satz „Einschalten“ zu sehen ist, bleibt auch das Pult dahinter grau.
    var looksOff: Bool { isOff || sheet == .powerOn }
    /// Farbig nur, wenn Tasten gerade etwas bewirken.
    var isLit: Bool { link == .ready && !looksOff }

    /// „Aus“ gilt nicht mehr: Der nächste Druck sendet wieder.
    private func wake() {
        offEnd?.cancel(); offEnd = nil
        sentOff = false; isOff = false
    }

    /// Nach einer Weile nachsehen, ob er noch antwortet, statt „aus“ nur zu behaupten.
    private func restAfterOff() {
        isOff = true
        offEnd?.cancel()
        offEnd = Task {
            try? await Task.sleep(for: .seconds(offHold))
            guard !Task.isCancelled else { return }
            await probe(searching: false)
            guard !Task.isCancelled else { return }
            offEnd = nil
            wake()
            if link == .ready && reachable == true { await refreshVolume() }
        }
    }

    /// Ein/Aus schaltet bei Samsung, Sony, Roku und Google TV um. Ein zweiter Druck gleich danach schaltete ihn wieder ein,
    /// während er noch dunkel wird: So lange zählt er nicht.
    static let powerPause: TimeInterval = 3
    @ObservationIgnored private var powerAt: Date?

    /// Was der gezeichnete Fernseher gerade zurückgibt: jede gesendete Taste, kurz. Danach wieder Ruhe; gemerkt wird nichts.
    enum Echo: Equatable {
        case volume(TVVolume), text(String), arrow(TVKey), off
    }
    private(set) var echo: Echo?
    /// Er antwortet in der Farbe der Taste: Sender, Ton oder Steuern. nil: ohne Farbe (Ein/Aus).
    enum Tint { case channel, tone, steer }
    private(set) var tint: Tint?
    /// Zählt die gezeigten Tasten, damit dieselbe Taste zweimal auch zweimal zu sehen ist.
    private(set) var echoes = 0
    @ObservationIgnored private var fade: Task<Void, Never>?
    @ObservationIgnored private var spoken: Task<Void, Never>?

    func show(_ e: Echo, _ color: Tint? = nil) {
        echo = e
        tint = color
        echoes += 1
        fade?.cancel()
        // Bildschirmfotos: Die Anzeige bleibt stehen.
        guard !ShotArgs.isActive else { return }
        announce(e)
        // Ziffern bleiben länger stehen: Die nächste gehört vielleicht noch zur selben Sendernummer.
        var seconds = 1.2
        if case .text(let s) = e, s.allSatisfy(\.isNumber) { seconds = 2 }
        fade = Task {
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { echo = nil }
        }
    }

    /// VoiceOver: „ARD gesendet“. Beim Festhalten erst, wenn Ruhe ist.
    private func announce(_ e: Echo) {
        guard UIAccessibility.isVoiceOverRunning else { return }
        spoken?.cancel()
        spoken = Task {
            try? await Task.sleep(for: .milliseconds(400))
            if !Task.isCancelled { AccessibilityNotification.Announcement(T("a11y.sent", e.words)).post() }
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
        // Das Loslassen kam nicht an, weil die App in den Hintergrund ging.
        if again && isPaused { return }
        // Festhalten bei langsamem Fernseher: nicht aufstauen, sonst läuft die Lautstärke nach dem Loslassen weiter.
        if key.repeats && pending >= Self.crowd { return }
        let turnsOff = key == .power && !d.brand.canPowerOn
        if key == .power && !turnsOff {
            if let powerAt, now.timeIntervalSince(powerAt) < Self.powerPause { return }
            powerAt = now
        }
        key.feel(again: again)
        // Eben ausgeschaltet, und wieder an geht es so nicht: einmal sagen statt senden. Der nächste Druck sendet wieder.
        if turnsOff && sentOff { wake(); sheet = .powerOn; return }
        if turnsOff { sentOff = true }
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
            guard mine == round, !(isPaused && key.repeats) else { return }
            if let e = await KeyAge.$until.withValue(until, operation: { await attempt(on: d) { try await c.send(key) } }) {
                if key == .power { powerAt = nil }
                if turnsOff { wake() }
                owed = 0
                // Beendet, weil die App im Hintergrund lag: kein Fehler, den jemand sehen müsste.
                guard !Task.isCancelled else { return }
                let gone = e == .notReachable || e == .timeout
                // Auch ohne Kopplung sind die wartenden Tasten hinfällig: Jede bekäme dieselbe Antwort.
                // Von einer Sendernummer darf nie nur ein Teil ankommen.
                if gone || saying != nil || d.brand.asksPairing(after: e) { round += 1 }
                if key == .power && gone { lastError = .powerOff }
                if d.id == current?.id { report(lastError ?? e, on: d) }
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                // Vielleicht hat ihm der Router nur eine neue Adresse gegeben. Läuft daneben, die nächste Taste wartet nicht darauf.
                if gone { Task { await lookAgain(d) } }
                return
            }
            guard d.id == current?.id else { return }
            if turnsOff { volume = nil; restAfterOff() } else if isOff { wake() }
            if let saying {
                if !saying.isEmpty { show(.text(saying), .channel) }
                return
            }
            if [.volumeUp, .volumeDown, .mute].contains(key) {
                guard pending == 1 else { return }
                await refreshVolume()
                if d.id == current?.id { show(volume.map { Echo.volume($0) } ?? Echo.text(d.brand.word(key)), .tone) }
            } else {
                show(Self.mirror(of: key, brand: d.brand, now: echo), key.tint)
            }
        }
        running[me] = task
        queue = task
    }

    /// So viele Wiederholungen warten höchstens.
    private static let crowd = 3

    /// Lieblingssender: Ziffern nacheinander, dann OK. Der Name steht erst da, wenn alles angekommen ist.
    func tune(_ number: String, name: String) {
        let mine = round
        Task {
            for n in number.compactMap(\.wholeNumberValue) {
                guard mine == round, !isPaused else { return }
                press(.digit(n), saying: "")
                try? await Task.sleep(for: .milliseconds(250))
            }
            guard mine == round, !isPaused else { return }
            press(.ok, saying: name)
        }
    }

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
    }

    /// Wieder vorn: Nichts von vorhin wird nachgeholt, und „Aus“ von vorhin gilt nicht mehr.
    func resume() async {
        if isPaused {
            isPaused = false
            round += 1
            running.values.forEach { $0.cancel() }
            wake()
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
        return await attempt(on: d) { try await c.type(text) } == nil
    }

    /// Apps des gewählten Fernsehers in der eigenen Reihenfolge.
    func apps() async -> Result<[TVApp], TVError> {
        guard let d = current else { return .failure(.noTV) }
        let c = client(for: d)
        var list: [TVApp] = []
        if let e = await attempt(on: d, { list = try await c.apps() }) { return .failure(e) }
        return .success(TVApp.sorted(list, by: appOrder(for: d)))
    }

    /// App auf dem Fernseher starten; Fehler stehen beim Fernseher.
    func launch(_ app: TVApp) async {
        guard let d = current else { return }
        wake()
        let c = client(for: d)
        if let e = await attempt(on: d, { try await c.launch(app.id) }) {
            if d.id == current?.id { report(e, on: d) }
            return
        }
        defaults.set(app.id, forKey: Self.lastAppKey(d))
        if d.id == current?.id { show(.text(app.name), .steer) }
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
        if d.id == current?.id && !sentOff { volume = v }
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
            if d.id == current?.id { reachable = true; unpaired = false; note = nil }
            return nil
        } catch {
            let e = error as? TVError ?? .notReachable
            if Task.isCancelled { return e }
            lastError = e
            guard d.id == current?.id else { return e }
            if e == .notReachable { reachable = false } else if d.brand.asksPairing(after: e) { reachable = true; unpaired = true }
            return e
        }
    }

    /// Antwortet er? Beim Öffnen der App, beim Wechsel des Fernsehers und bei der Rückkehr.
    /// `searching`: einen stummen auch unter neuer Adresse suchen (nicht, wenn er gerade ausgeschaltet wurde).
    func probe(searching: Bool = true) async {
        guard let d = current else { reachable = nil; return }
        if ShotArgs.isActive { (reachable, unpaired) = ShotArgs.link } else if d.brand == .demo { reachable = true } else {
            let open = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
            guard d.id == current?.id else { return }
            reachable = open
            if !open && searching { await lookAgain(d) }
        }
        guard let now = current, link == .ready else { return }
        // Erst nach der Kopplung fragen, sonst erschiene am Fernseher ungefragt „Zulassen?“.
        let paired = now.brand.pairing == .none || ShotArgs.isActive || PairingStore.secret(for: now) != nil
        unpaired = !paired
        if paired { await refreshVolume() }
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
    var powerTitle: String { looksOff ? T("key.powerOn") : (current?.brand.word(.power) ?? T("tafel.power")) }
    /// Dasselbe in einem Wort, für den Kopf des Pults.
    var powerWord: String { T(looksOff ? "key.powerOn" : "key.power") }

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
        clients[d.id]?.disconnect(); clients[d.id] = nil
        let c = pin == nil ? make(d) : TVClients.make(for: d, pin: pin)
        do {
            // Samsung, LG: Hier wird immer neu gefragt. Mit dem alten Schlüssel wartete Zapuno nur 6 s, und der Mensch am
            // Fernseher hätte keine Zeit für „Zulassen“. Der alte Schlüssel bleibt liegen, bis ein neuer da ist: Klappt es
            // nicht oder beendet iOS die App dazwischen, gilt er weiter.
            try await c.connect(anew: d.brand.pairing == .allowOnTV)
            clients[d.id] = c
            if d.id == current?.id { lastError = nil; note = nil; reachable = true; unpaired = false; wake() }
            return nil
        } catch {
            c.disconnect()
            return error as? TVError ?? .notReachable
        }
    }

    /// Verbindungs-Prüfung für den aktuellen Fernseher.
    func check() async -> ConnectionCheck {
        if let shot = ShotArgs.check { return shot }
        let own = LocalNet.wifiAddress()
        guard let d = current else { return .withoutTV(onWifi: own != nil) }
        if d.brand == .demo { return ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, access: .ok, ms: 12) }
        let same = own.map { $0.split(separator: ".").prefix(3) == d.host.split(separator: ".").prefix(3) } ?? false
        let start = Date()
        let open = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
        let ms = Int(Date().timeIntervalSince(start) * 1000)
        let answer: ConnectionCheck.Access = open ? await access(to: d) : .unclear
        // Das Pult dahinter soll denselben Stand zeigen.
        if d.id == current?.id {
            reachable = open
            if answer == .ok { unpaired = false } else if answer == .unpaired { unpaired = true }
        }
        return ConnectionCheck.evaluate(onWifi: own != nil, sameSubnet: same, reachable: open, access: answer, ms: open ? ms : nil)
    }

    /// Fragt den Fernseher wirklich, ob er Befehle annimmt. Schweigt er nur, ist das kein Grund zum Koppeln.
    private func access(to d: TVDevice) async -> ConnectionCheck.Access {
        if d.brand.pairing != .none && PairingStore.secret(for: d) == nil { return .unpaired }
        let c = client(for: d)
        do { try await withTimeout(seconds: 8) { try await c.verify() }; return .ok } catch {
            return ConnectionCheck.Access(after: error as? TVError ?? .timeout)
        }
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
