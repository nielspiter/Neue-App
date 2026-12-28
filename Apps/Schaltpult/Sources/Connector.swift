import SwiftUI

/// Suchen und Koppeln, von jeder Seite aus gleich: Suchseite, Geräte und die Mitte des Pults („Koppeln“).
@MainActor
@Observable
final class Connector {
    enum Phase: Equatable { case idle, searching, found, nothing }
    /// Seite, die über allem liegt, solange eine Eingabe oder das „Zulassen“ am Fernseher aussteht.
    enum Step: Equatable {
        case address
        case waiting(FoundTV)
        case code(FoundTV)
        case failed(FoundTV, TVError)
    }
    /// Gleiche Marke, alter Fernseher antwortet nicht: Ist er es, nur mit neuer Adresse vom Router?
    struct Move: Identifiable {
        let old: TVDevice; let tv: FoundTV
        var id: String { "\(old.id) \(tv.id)" }
    }

    var phase: Phase = .idle
    var found: [FoundTV] = []
    /// Es wird noch gesucht, auch wenn schon ein Treffer dasteht.
    private(set) var isSearching = false
    /// Ein Treffer steht da, und es können noch weitere kommen: Das steht dann dabei.
    var keepsLooking: Bool { phase == .found && (isSearching || ShotArgs.has("more")) }
    /// Name eines bekannten Fernsehers, der unter neuer Adresse wiedergefunden wurde.
    private(set) var refound: String?
    var step: Step?
    var move: Move?
    /// Diese Adresse ließ sich nicht prüfen, weil iOS Zapuno nicht ins lokale Netzwerk lässt.
    private(set) var blockedAddress: String?
    /// Satz unter dem Feld (Code, Schlüssel oder Adresse falsch).
    private(set) var fault: String?
    private(set) var isChecking = false

    private let store: TVStore
    private let nav: AppNav
    /// Zeigt auf die Dienste des Kerns; nach einem Sprachwechsel sind es neue.
    @ObservationIgnored var hasAccess: () -> Bool
    @ObservationIgnored private var searching: Task<Void, Never>?
    /// Beendet die Suche ohne Treffer nach `patience`.
    @ObservationIgnored private var ending: Task<Void, Never>?
    /// Laufendes Koppeln, damit „Abbrechen“ es wirklich beendet.
    @ObservationIgnored private var work: Task<Void, Never>?
    /// Beginn der laufenden Suche: Daran zeigt die Seite, wann sie endet.
    private(set) var since: Date?
    /// Der Mensch hat sie beendet, nicht die Zeit.
    private(set) var wasStopped = false
    /// Ein Durchgang durch das WLAN: meldet jeden Treffer, sobald er da ist, und am Ende alle. Nur Tests setzen andere Werte ein.
    @ObservationIgnored var scan: (TVBrand?, (FoundTV) async -> Void) async -> [FoundTV]
    /// So lange wird ohne Treffer von selbst weitergesucht: Wer den Fernseher erst jetzt einschaltet, wird noch gefunden.
    @ObservationIgnored var patience: Double = 30
    /// Uhr für `patience`; nur Tests stellen eine eigene.
    @ObservationIgnored var sleep: @Sendable (Double) async throws -> Void = { try await Task.sleep(for: .seconds($0)) }
    /// Durchgänge beginnen nie dichter hintereinander.
    @ObservationIgnored var breath: Double = 2
    @ObservationIgnored var onWifi: () -> Bool = { LocalNet.wifiAddress() != nil }
    /// Fragt eine Adresse von Hand ab.
    @ObservationIgnored var identify: (String) async -> FoundTV? = { await TVFinder.identify(host: $0) }
    /// Fragt nach der Erlaubnis von iOS, während gesucht wird.
    @ObservationIgnored private var gate: Task<Void, Never>?
    /// Die App ging mitten in der Suche nach hinten: Zurück beginnt sie von vorn.
    @ObservationIgnored private var isHeld = false
    /// Nichts gefunden, und kein Gerät im WLAN hat bewiesen, dass iOS Zapuno hineinlässt.
    private(set) var lacksProof = false
    /// Der Hinweis auf die Erlaubnis hat in die Einstellungen geführt: Zurück beginnt die Suche von selbst.
    @ObservationIgnored private var isAway = false
    /// Wann „Abbrechen“ und „Nochmal suchen“ zuletzt die Plätze getauscht haben.
    @ObservationIgnored private var turned = Date.distantPast

    init(store: TVStore, nav: AppNav, hasAccess: @escaping () -> Bool) {
        self.store = store
        self.nav = nav
        self.hasAccess = hasAccess
        let lines = store.access.lines
        scan = { await TVFinder.scan(prefer: $0, lines: lines, onFound: $1) }
    }

    // MARK: Suchen

    /// Startet die Suche sofort neu, auch wenn gerade eine läuft („Nochmal suchen“).
    func search() {
        halt()
        turned = Date()
        phase = .searching; found = []; refound = nil; wasStopped = false; lacksProof = false
        if ShotArgs.isActive { (phase, found) = ShotArgs.search; wasStopped = ShotArgs.has("stopped"); lacksProof = ShotArgs.has("noproof"); return }
        store.access.beginSearch()
        isSearching = true
        since = Date()
        searching = Task {
            while !Task.isCancelled {
                let began = ContinuousClock.now
                // Ein Treffer erscheint sofort; der Durchgang läuft dann noch zu Ende.
                let list = await scan(nav.expectedBrand) { await self.take([$0]) }
                await take(list)
                if phase == .found { break }
                let online = onWifi()
                try? await Task.sleep(until: began + .seconds(breath), clock: .continuous)
                // Ohne WLAN hilft kein weiterer Durchgang. Beim Wechsel des WLANs fehlt es nur einen Augenblick.
                if !online && !onWifi() { break }
            }
            if !Task.isCancelled { close() }
        }
        gate = Task {
            // Abgelehnt: Dann findet kein Durchgang etwas, und die Seite sagt gleich, warum.
            if await store.access.ask(.search) == .denied, !Task.isCancelled, phase == .searching { close() }
        }
        ending = Task {
            try? await sleep(patience)
            if !Task.isCancelled && phase == .searching { close() }
        }
    }

    /// Wie weit die Suche ist, 0…1. Bei 1 endet sie von selbst.
    func progress(at now: Date) -> Double {
        if ShotArgs.isActive { return 0.4 }
        guard let since else { return 0 }
        return min(1, max(0, now.timeIntervalSince(since) / patience))
    }

    /// Findet die Suche nichts, weil iOS es (vielleicht) nicht erlaubt?
    var isBlocked: Bool { phase == .nothing && !wasStopped && store.access.isClosed }

    /// Könnte es an der Erlaubnis liegen, obwohl iOS nichts davon gemeldet hat? Dann steht das unter „Nichts gefunden“ dabei.
    var hintsAccess: Bool { phase == .nothing && !wasStopped && !store.access.isClosed && lacksProof }

    /// „Einstellungen öffnen“ unter diesem Hinweis. `false`: Der Tipp zählt nicht.
    func leavesForSettings() -> Bool {
        guard mayTap() else { return false }
        isAway = true
        return true
    }

    /// „Abbrechen“ und „Nochmal suchen“ liegen übereinander: Der zweite Tipp eines Doppeltipps höbe den ersten wieder auf.
    func mayTap(now: Date = Date()) -> Bool { now.timeIntervalSince(turned) >= 0.6 }

    /// Die App ist nicht mehr vorn, oder iOS fragt gerade nach dem lokalen Netzwerk: Die Zeit der Suche läuft nicht weiter.
    func pause() {
        guard phase == .searching, !ShotArgs.isActive else { return }
        halt()
        isHeld = true
    }

    /// Wieder vorn: Die Suche beginnt von vorn, vielleicht in einem anderen WLAN. Hing es an der Erlaubnis und ist sie jetzt da,
    /// geht es von selbst weiter.
    func resume() async {
        if isHeld { search(); return }
        if isAway {
            isAway = false
            if hintsAccess && step == nil { search(); return }
        }
        guard store.access.isClosed, !ShotArgs.isActive else { return }
        let target: LocalAccess.Target = switch step {
        case .failed(let tv, _): .found(tv)
        case .address: blockedAddress.map { LocalAccess.Target.address($0) } ?? .neighbours
        default: .neighbours
        }
        await store.access.ask(target)
        guard !store.access.isClosed else { return }
        switch step {
        case .failed(let tv, .notReachable): start(tv)
        case .address: if let blockedAddress { check(address: blockedAddress) }
        case nil: if phase == .nothing && !wasStopped { search() }
        default: break
        }
    }

    /// „Abbrechen“: Die Seite bleibt und bietet „Nochmal suchen“ an.
    func cancelSearch() {
        guard phase == .searching else { return }
        wasStopped = true
        close()
    }

    func stopSearch() {
        halt()
        phase = .idle; found = []; refound = nil; wasStopped = false
    }

    private func close() {
        halt()
        turned = Date()
        // Ohne WLAN liegt es daran.
        lacksProof = onWifi() && !store.access.isProven
        if phase != .found { phase = .nothing }
    }

    private func halt() {
        searching?.cancel(); ending?.cancel(); gate?.cancel()
        isHeld = false
        isSearching = false
        since = nil
    }

    /// Neue Treffer kommen unten dazu: Was schon dasteht, rückt nie unter dem Finger weg.
    private func take(_ list: [FoundTV]) async {
        // Bekannte Fernseher, die ihre Adresse gewechselt haben, ohne Rückfrage übernehmen, wenn es sicher derselbe ist.
        var silent: Set<UUID> = []
        for b in Set(list.map(\.brand)) { silent.formUnion(await store.silent(b)) }
        guard !Task.isCancelled else { return }
        for tv in list where !found.contains(where: { $0.id == tv.id }) {
            guard case .same(let d) = tv.match(store.devices, silent: silent) else { found.append(tv); continue }
            if d.host != tv.host { store.move(d, to: tv); refound = d.name }
        }
        if !found.isEmpty || refound != nil { phase = .found }
    }

    // MARK: Verbinden

    /// „Verbinden“: Ein bekannter Fernseher mit neuer Adresse kostet nichts; ein wirklich zweiter führt zur Bezahlseite.
    func add(_ tv: FoundTV) {
        Task {
            let silent = await store.silent(tv.brand)
            switch store.step(for: tv, silent: silent, hasAccess: hasAccess()) {
            case .adopt(let d): adopt(d, tv)
            case .ask(let d): step = nil; move = Move(old: d, tv: tv)
            case .paywall: step = nil; nav.open(.full)
            case .connect: start(tv)
            }
        }
    }

    func addDemo() { add(FoundTV(host: "demo", brand: .demo, name: T("devices.demo.name"), model: "")) }

    /// „Nein, anderer Fernseher“: wie jeder neue.
    func addNew(_ tv: FoundTV) {
        if store.needsPurchase(for: tv.brand, hasAccess: hasAccess()) { nav.open(.full) } else { start(tv) }
    }

    /// Derselbe Fernseher, nur unter neuer Adresse: Name und Kopplung bleiben.
    func adopt(_ d: TVDevice, _ tv: FoundTV) {
        store.move(d, to: tv)
        store.select(d.id)
        // Noch nie gekoppelt (oder der Schlüssel fehlt): jetzt nachholen, mit demselben Eintrag.
        if d.brand.pairing != .none && PairingStore.secret(for: d) == nil { start(tv) } else { finish() }
    }

    /// „Neu koppeln“: derselbe Eintrag, derselbe Name; nur gefragt wird am Fernseher neu.
    func repair(_ d: TVDevice?) {
        guard let d else { return }
        store.select(d.id)
        start(FoundTV(host: d.host, brand: d.brand, name: d.name, model: d.model, serial: d.serial))
    }

    func start(_ tv: FoundTV) {
        fault = nil
        switch tv.brand {
        case .sony: step = .code(tv)
        case .androidTV: run { await self.askCode(tv) }
        default: run { await self.connect(tv, pin: nil) }
        }
        if tv.brand != .sony && tv.brand != .demo { step = .waiting(tv) }
    }

    /// Google TV: Erst verbinden, dann zeigt der Fernseher den Code; danach fragen wir ihn ab.
    private func askCode(_ tv: FoundTV) async {
        let e = await store.startPairing(host: tv.host)
        guard !Task.isCancelled else { return }
        if let e { await giveUp(tv, e) } else { step = .code(tv) }
    }

    /// Er antwortet nicht: Vielleicht lässt iOS Zapuno gar nicht ins lokale Netzwerk. Eben erst erlaubt: gleich noch einmal.
    private func giveUp(_ tv: FoundTV, _ e: TVError) async {
        if e == .notReachable {
            let answer = await store.access.ask(.found(tv))
            guard !Task.isCancelled else { return }
            if answer == .freed { start(tv); return }
        }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        step = .failed(tv, e)
    }

    /// Eingegebener Code (Google TV) oder Vorab-Schlüssel (Sony).
    func enter(_ pin: String) {
        guard case .code(let tv) = step, !isChecking else { return }
        fault = nil
        isChecking = true
        run {
            defer { self.isChecking = false }
            await self.connect(tv, pin: pin)
        }
    }

    private func connect(_ tv: FoundTV, pin: String?) async {
        let device = store.devices.first { $0.host == tv.host && $0.brand == tv.brand }
            ?? TVDevice(name: tv.name.isEmpty ? tv.brand.name : tv.name, brand: tv.brand, host: tv.host, model: tv.model,
                        lastSeen: Date(), serial: tv.serial, ownName: tv.name)
        // Immer wirklich verbinden, auch ohne Kopplung: Sonst stünde ein Gerät in der Liste, das keine Taste annimmt.
        if tv.brand != .demo, let e = await store.pair(device, pin: pin) {
            guard !Task.isCancelled else { return }
            await failed(tv, e, typed: pin != nil)
            return
        }
        guard !Task.isCancelled else { return }
        if !store.devices.contains(where: { $0.id == device.id }) { nav.arrival = device.id }
        store.add(device)
        finish()
    }

    private func failed(_ tv: FoundTV, _ e: TVError, typed: Bool) async {
        guard typed, e == .denied || e == .needsPairing else { await giveUp(tv, e); return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        fault = T(tv.brand == .sony ? "devices.psk.wrong" : "devices.pin.wrong")
        // Google TV hat die Kopplung beendet: neu beginnen, dann zeigt er einen neuen Code.
        if tv.brand == .androidTV, !store.showsCode(host: tv.host) { await askCode(tv) }
    }

    private func finish() {
        step = nil; fault = nil; blockedAddress = nil
        stopSearch()
        nav.home()
    }

    func cancel() {
        work?.cancel()
        isChecking = false
        step = nil; fault = nil; blockedAddress = nil
    }

    /// Koppeln als eine Aufgabe, die sich abbrechen lässt. Eine abgebrochene schließt erst ihre Leitung.
    private func run(_ action: @escaping @MainActor () async -> Void) {
        let before = work
        before?.cancel()
        work = Task {
            await before?.value
            if !Task.isCancelled { await action() }
        }
    }

    // MARK: Adresse von Hand

    func openAddress() { fault = nil; blockedAddress = nil; step = .address }

    /// Nur für Bildschirmfotos.
    func shotBlocked() {
        guard ShotArgs.isActive else { return }
        blockedAddress = "192.168.178.40"
        fault = T(store.access.key(or: "devices.manual.fail"))
    }

    func check(address: String) {
        guard LocalNet.isValidIPv4(address), !isChecking else { return }
        fault = nil; blockedAddress = nil
        isChecking = true
        run {
            var tv = await self.identify(address)
            if tv == nil, await self.store.access.ask(.address(address)) == .freed { tv = await self.identify(address) }
            self.isChecking = false
            guard !Task.isCancelled else { return }
            if let tv { self.add(tv); return }
            self.blockedAddress = self.store.access.isClosed ? address : nil
            self.fault = T(self.store.access.key(or: "devices.manual.fail"))
        }
    }
}
