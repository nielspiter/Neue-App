import SwiftUI
import PhotoCore

/// Eigene Fernseher als ruhige Zeilen mit kleinem Umriss; „Fernseher hinzufügen“ ist eine Zeile darunter.
/// Hinzufügen heißt: Die Suche im WLAN startet von selbst, Typenschild-Foto ist der zweite Weg, Adresse und Beispiel sind Nebenwege.
struct DevicesView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var scanning = false
    @State private var progress = 0.0
    @State private var found: [FoundTV] = []
    @State private var searched = false
    @State private var manualIP = ""
    @State private var showManual = false
    @State private var connecting: TVBrand?
    @State private var manualFailed = false
    @State private var pairing: FoundTV?
    @State private var pin = ""
    @State private var pairError: TVError?
    @State private var renaming: TVDevice?
    @State private var newName = ""
    @State private var silent: Set<UUID> = []
    @State private var refound: String?
    @State private var moving: Move?
    /// Mit wem es zuletzt nicht geklappt hat.
    @State private var failed: FoundTV?
    /// Laufendes Koppeln, damit „Abbrechen“ es wirklich beendet.
    @State private var work: Task<Void, Never>?
    @State private var cancelled = false

    private struct Move { let old: TVDevice; let tv: FoundTV }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(text: T("tab.devices"))
                if !store.devices.isEmpty { list }
                if let refound { Text(T("devices.refound", refound)).font(StyleFont.text(15)).foregroundStyle(Palette.accent) }
                if let pairError { ErrorBar(error: pairError, onCheck: { nav.showCheck = true }, onPair: pairOnceMore) }
                if store.devices.isEmpty || nav.addDevice {
                    if found.isEmpty { searching } else { results }
                    otherWays
                } else {
                    Button { nav.addDevice = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "plus").font(.system(size: 17, weight: .semibold)).frame(width: 44)
                            Text(T("devices.add")).font(StyleFont.label(17)).multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressDim())
                }
            }
            .padding(16)
        }
        .disabled(store.busy)
        .overlay { if (store.busy && !cancelled) || ShotArgs.state == "allow" { pairingOverlay } }
        .task(id: autoSearch) { if autoSearch != nil && !scanning && ShotArgs.state != "found" { await scan() } }
        .onAppear {
            showShotState()
            takeRepair()
        }
        .onChange(of: nav.repair) { _, _ in takeRepair() }
        .alert(T(pairing?.brand == .sony ? "devices.psk.title" : "devices.pin.title"),
               isPresented: Binding(get: { pairing?.brand.pairing == .pin }, set: { if !$0 { pairing = nil } })) {
            TextField(pairing?.brand == .androidTV ? "A1B2C3" : "0000", text: $pin)
                .keyboardType(pairing?.brand == .androidTV ? .asciiCapable : .numberPad)
                .textInputAutocapitalization(.characters).autocorrectionDisabled()
            Button(T("devices.connect")) { if let p = pairing { pairing = nil; run { await connect(p, pin: pin) } } }
            Button(T("common.cancel"), role: .cancel) { pairing = nil }
        } message: { Text(T(pairing?.brand == .sony ? "devices.psk.body" : "devices.pin.body")) }
        .alert(T("devices.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField(T("devices.rename.placeholder"), text: $newName)
            Button(T("common.save")) { if let r = renaming { store.rename(r.id, to: newName) }; renaming = nil }
            Button(T("common.cancel"), role: .cancel) { renaming = nil }
        }
        // Gleiche Marke, alter Fernseher antwortet nicht: Ist er es, nur mit neuer Adresse vom Router?
        .alert(T("devices.ask.title", moving?.old.name ?? ""), isPresented: Binding(get: { moving != nil }, set: { if !$0 { moving = nil } }),
               presenting: moving) { m in
            Button(T("devices.ask.yes")) { adopt(m.old, m.tv) }
            Button(T("devices.ask.no")) { addNew(m.tv) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in Text(T("devices.ask.body")) }
    }

    /// Wann die Suche von selbst startet: leere Liste oder „Fernseher hinzufügen“, erneut bei neuer Marke vom Typenschild.
    private var autoSearch: String? {
        store.devices.isEmpty || nav.addDevice ? "suche-" + (nav.expectedBrand?.rawValue ?? "") : nil
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(store.devices) { d in
                let on = d.id == store.current?.id
                HStack(spacing: 12) {
                    Button { store.select(d.id); nav.tab = .pult } label: {
                        HStack(spacing: 14) {
                            TVOutline(corner: 5, foot: 4).stroke(on ? Palette.accent : Palette.ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                                .frame(width: 44, height: 28)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(d.name).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                                Text(d.subtitle).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressDim())
                    .accessibilityAddTraits(on ? .isSelected : [])
                    Menu {
                        Button(T("devices.rename"), systemImage: "pencil") { newName = d.name; renaming = d }
                        if d.brand.pairing != .none {
                            Button(T("devices.repair"), systemImage: "arrow.triangle.2.circlepath") { repair(d) }
                        }
                        Button(T("devices.remove"), systemImage: "trash", role: .destructive) { store.remove(d.id) }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Palette.sub)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("devices.actions"))
                }
                .padding(.vertical, 12)
                .frame(minHeight: 88)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
    }

    /// Suche: ein großer Umriss, ein Satz. Solange gesucht wird, füllt sich die Linie darin.
    private var searching: some View {
        let done = searched && !scanning
        return VStack(spacing: 14) {
            TVOutline(corner: 14, foot: 12).stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 200, height: 120)
                .overlay {
                    if scanning {
                        ProgressView(value: progress).tint(Palette.accent).frame(width: 120).padding(.bottom, 12)
                    }
                }
                .padding(.bottom, 6)
                .accessibilityHidden(true)
            Text(T(done ? "devices.none.title" : "devices.on.title")).font(StyleFont.label(28)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(done ? T("devices.none") : (nav.expectedBrand.map { T("devices.on.brand", $0.name) } ?? T("devices.on.sub")))
                .font(StyleFont.text(17)).foregroundStyle(Palette.sub)
            if done { SignalButton(title: T("devices.search.again"), symbol: "wifi") { Task { await scan() } } }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
        .padding(.bottom, 8)
    }

    private var results: some View {
        VStack(alignment: .leading, spacing: 0) {
            FieldTitle(text: T("devices.found"))
            ForEach(found) { tv in
                Button { add(tv) } label: {
                    HStack(spacing: 14) {
                        TVOutline(corner: 5, foot: 4).stroke(Palette.ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                            .frame(width: 44, height: 28)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(tv.name.isEmpty ? tv.brand.name : tv.name).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                            Text(tv.model.isEmpty ? tv.host : tv.model).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        Text(T("devices.connect")).font(StyleFont.label(16)).foregroundStyle(Palette.accent)
                    }
                    .frame(minHeight: 88)
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
            }
            if !scanning { link(T("devices.search.again")) { Task { await scan() } } }
        }
    }

    /// Ein zweiter Weg als Knopf, der Rest als ruhige Textlinks.
    private var otherWays: some View {
        VStack(spacing: 4) {
            SignalButton(title: T("devices.label"), symbol: "camera", filled: false) { nav.showLabelScan = true }
                .padding(.bottom, 4)
            link(T("devices.manual")) { showManual.toggle() }
            if showManual { manual }
            if !store.devices.contains(where: { $0.brand == .demo }) {
                link(T("devices.demo")) { add(FoundTV(host: "demo", brand: .demo, name: T("devices.demo.name"), model: "")) }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(StyleFont.text(15)).foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var manual: some View {
        Panel {
            HStack {
                TextField("192.168.178.40", text: $manualIP)
                    .keyboardType(.decimalPad)
                    .font(StyleFont.number(17))
                    .foregroundStyle(Palette.ink)
                    .padding(10)
                    .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                Button(T("devices.manual.check")) { Task { await checkManual() } }
                    .font(StyleFont.label(14)).foregroundStyle(Palette.accent)
                    .disabled(!LocalNet.isValidIPv4(manualIP))
            }
            if manualFailed { Text(T("devices.manual.fail")).font(StyleFont.text(15)).foregroundStyle(Palette.warn) }
            Text(T("devices.manual.where")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
        }
    }

    /// Was jetzt am Fernseher zu sehen ist und zu tun bleibt; daneben zählt nichts.
    private var pairingOverlay: some View {
        let asks = connecting?.pairing == .allowOnTV
        // LG schreibt „Akzeptieren“ auf den Knopf, Samsung „Zulassen“.
        let word = T(connecting == .lg ? "tv.accept" : "tv.allow")
        return VStack(spacing: 20) {
            TVOutline(corner: 14, foot: 12).stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 200, height: 128)
                .overlay {
                    if asks {
                        VStack(spacing: 8) {
                            Text(verbatim: "Zapuno").font(.system(size: 15)).foregroundStyle(Palette.sub)
                            Text(word).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                                .lineLimit(1).minimumScaleFactor(0.7)
                                .padding(.horizontal, 16).frame(height: 36)
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.accent, lineWidth: 2.5))
                        }
                        .padding(.horizontal, 12).padding(.bottom, 12)
                    } else {
                        ProgressView().tint(Palette.accent).padding(.bottom, 12)
                    }
                }
                .accessibilityHidden(true)
            Text(asks ? T("devices.allowOnTV", word) : T("devices.connecting")).font(StyleFont.label(22)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            SignalButton(title: T("common.cancel"), filled: false) {
                cancelled = true
                work?.cancel()
            }
            .frame(maxWidth: 260)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg.ignoresSafeArea())
    }

    /// Koppeln als eine Aufgabe, die sich abbrechen lässt.
    private func run(_ action: @escaping () async -> Void) {
        cancelled = false
        work = Task { await action() }
    }

    private var pairOnceMore: (() -> Void)? {
        guard let failed, failed.brand.pairing != .none else { return nil }
        return { start(failed) }
    }

    /// „Neu koppeln“: derselbe Eintrag, derselbe Name; nur gefragt wird am Fernseher neu.
    private func repair(_ d: TVDevice?) {
        guard let d else { return }
        store.select(d.id)
        start(FoundTV(host: d.host, brand: d.brand, name: d.ownName ?? d.name, model: d.model, serial: d.serial))
    }

    /// Vom Pult mit „Neu koppeln“ hierher.
    private func takeRepair() {
        guard let id = nav.repair else { return }
        nav.repair = nil
        repair(store.devices.first { $0.id == id })
    }

    private func scan() async {
        scanning = true; progress = 0; found = []; refound = nil
        let result = await TVFinder.scan(prefer: nav.expectedBrand) { p in Task { @MainActor in progress = p } }
        // Bekannte Fernseher, die ihre Adresse gewechselt haben, ohne Rückfrage übernehmen, wenn es sicher derselbe ist.
        silent = []
        for b in Set(result.map(\.brand)) { silent.formUnion(await store.silent(b)) }
        found = result.filter { tv in
            guard case .same(let d) = tv.match(store.devices, silent: silent) else { return true }
            if d.host != tv.host { store.move(d, to: tv); refound = d.name }
            return false
        }
        scanning = false; searched = true
    }

    private func showShotState() {
        switch ShotArgs.state {
        case "found": found = [ShotArgs.found]; searched = true; nav.addDevice = true
        case "code": pairing = FoundTV(host: "192.168.178.52", brand: .androidTV, name: "Google TV", model: "")
        case "allow": connecting = .lg
        case "ask":
            nav.addDevice = true
            if let d = store.devices.first { moving = Move(old: d, tv: ShotArgs.found) }
        default: break
        }
    }

    private func checkManual() async {
        manualFailed = false
        if let tv = await TVFinder.identify(host: manualIP) { add(tv) } else { manualFailed = true }
    }

    /// Verbinden: Ein bekannter Fernseher mit neuer Adresse kostet nichts; ein wirklich zweiter führt zur Bezahlseite.
    private func add(_ tv: FoundTV) {
        Task {
            let silent = await store.silent(tv.brand)
            switch store.step(for: tv, silent: silent, hasAccess: core.purchases.hasAccess) {
            case .adopt(let d): adopt(d, tv)
            case .ask(let d): moving = Move(old: d, tv: tv)
            case .paywall: nav.showFull = true
            case .connect: start(tv)
            }
        }
    }

    /// „Nein, anderer Fernseher“: wie jeder neue.
    private func addNew(_ tv: FoundTV) {
        if store.needsPurchase(for: tv.brand, hasAccess: core.purchases.hasAccess) { nav.showFull = true } else { start(tv) }
    }

    private func adopt(_ d: TVDevice, _ tv: FoundTV) {
        store.move(d, to: tv)
        store.select(d.id)
        found.removeAll { $0.id == tv.id }
        // Noch nie gekoppelt (oder der Schlüssel fehlt): jetzt nachholen, mit demselben Eintrag.
        if d.brand.pairing != .none && PairingStore.secret(for: d) == nil { start(tv); return }
        nav.addDevice = false
        nav.tab = .pult
    }

    private func start(_ tv: FoundTV) {
        pairError = nil
        connecting = tv.brand
        if tv.brand == .androidTV {
            // Erst verbinden, dann zeigt der Fernseher den Code; danach fragen wir ihn ab.
            run {
                let e = await store.startPairing(host: tv.host)
                guard !Task.isCancelled else { return }
                if let e { pairError = e; failed = tv } else { pin = ""; pairing = tv }
            }
            return
        }
        if tv.brand.pairing == .pin { pin = ""; pairing = tv; return }
        run { await connect(tv, pin: nil) }
    }

    private func connect(_ tv: FoundTV, pin: String?) async {
        let name = tv.name.isEmpty ? tv.brand.name : tv.name
        // Schon gespeichert (neu koppeln): derselbe Eintrag mit seinem Namen.
        let device = store.devices.first { $0.host == tv.host && $0.brand == tv.brand }
            ?? TVDevice(name: name, brand: tv.brand, host: tv.host, model: tv.model, lastSeen: Date(), serial: tv.serial, ownName: tv.name)
        connecting = tv.brand
        // Immer wirklich verbinden, auch ohne Kopplung: Sonst stünde ein Gerät in der Liste, das keine Taste annimmt.
        if tv.brand != .demo, let e = await store.pair(device, pin: pin) {
            if !Task.isCancelled { pairError = e; failed = tv }
            return
        }
        store.add(device)
        found.removeAll { $0.id == tv.id }
        nav.addDevice = false
        showManual = false
        nav.tab = .pult
    }
}
