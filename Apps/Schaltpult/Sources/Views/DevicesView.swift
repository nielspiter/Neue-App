import SwiftUI
import PhotoCore

/// Eigene Fernseher als Stationen an einer Linie; darunter eine Handlung: „Fernseher hinzufügen“.
/// Hinzufügen heißt: Die Suche im WLAN startet von selbst, Typenschild-Foto und Adresse sind Nebenwege.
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageTitle(text: T("tab.devices"))
                if !store.devices.isEmpty { track }
                if let pairError { ErrorBar(error: pairError) { nav.showCheck = true } }
                if store.devices.isEmpty || nav.addDevice {
                    search
                    otherWays
                } else {
                    SignalButton(title: T("devices.add"), symbol: "plus") { nav.addDevice = true }
                }
            }
            .padding(16)
        }
        .disabled(store.busy)
        .overlay { if store.busy { pairingOverlay } }
        .task(id: autoSearch) { if autoSearch != nil && !scanning { await scan() } }
        .alert(T("devices.pin.title"), isPresented: Binding(get: { pairing?.brand.pairing == .pin }, set: { if !$0 { pairing = nil } })) {
            TextField(pairing?.brand == .androidTV ? "A1B2C3" : "0000", text: $pin)
                .keyboardType(pairing?.brand == .androidTV ? .asciiCapable : .numberPad)
                .textInputAutocapitalization(.characters).autocorrectionDisabled()
            Button(T("devices.connect")) { if let p = pairing { pairing = nil; Task { await connect(p, pin: pin) } } }
            Button(T("common.cancel"), role: .cancel) { pairing = nil }
        } message: { Text(T("devices.pin.body")) }
        .alert(T("devices.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField(T("devices.rename.placeholder"), text: $newName)
            Button(T("common.save")) { if let r = renaming { store.rename(r.id, to: newName) }; renaming = nil }
            Button(T("common.cancel"), role: .cancel) { renaming = nil }
        }
    }

    /// Wann die Suche von selbst startet: leere Liste oder „Fernseher hinzufügen“, erneut bei neuer Marke vom Typenschild.
    private var autoSearch: String? {
        store.devices.isEmpty || nav.addDevice ? "suche-" + (nav.expectedBrand?.rawValue ?? "") : nil
    }

    /// Geräteliste als feine Zeitleiste: jede Station ein Punkt (grün = in Gebrauch) mit Raum und Modell.
    private var track: some View {
        VStack(alignment: .leading, spacing: 0) {
            FieldTitle(text: T("devices.mine"))
            ForEach(store.devices) { d in
                let on = d.id == store.current?.id
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Rectangle().fill(Palette.hair).frame(width: Palette.rule, height: 12)
                        Circle().fill(on ? Palette.accent : Palette.card).frame(width: 16, height: 16)
                            .overlay(Circle().stroke(on ? Palette.accent : Palette.sub.opacity(0.5), lineWidth: 1.5))
                        Rectangle().fill(Palette.hair).frame(width: Palette.rule).frame(maxHeight: .infinity)
                    }
                    .frame(width: 18)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(d.name).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                        Text(d.subtitle).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        if on {
                            Text(T("devices.active")).font(StyleFont.label(13)).foregroundStyle(Palette.accent).padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 10)
                    Spacer()
                    // Aktionen ruhig in einem „…“-Menü statt drei farbiger Textlinks (Blindtest g).
                    Menu {
                        if !on { Button(T("devices.use"), systemImage: "checkmark.circle") { store.select(d.id); nav.tab = .pult } }
                        Button(T("devices.rename"), systemImage: "pencil") { newName = d.name; renaming = d }
                        Button(T("devices.remove"), systemImage: "trash", role: .destructive) { store.remove(d.id) }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 44, height: 44)
                            .background(Palette.tint, in: Circle())
                    }
                    .accessibilityLabel(T("devices.actions"))
                    .padding(.top, 12)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var search: some View {
        Panel {
            if scanning {
                ProgressView(value: progress).tint(Palette.accent)
                Text(T("devices.searching")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                if let b = nav.expectedBrand {
                    Text(T("devices.search.for", b.name)).font(StyleFont.text(15, bold: true)).foregroundStyle(Palette.accent)
                }
            }
            ForEach(found) { tv in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tv.name.isEmpty ? tv.brand.name : tv.name).font(StyleFont.text(16, bold: true)).foregroundStyle(Palette.ink)
                        Text([tv.brand.name, tv.model, tv.host].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                    }
                    Spacer()
                    Button(T("devices.connect")) { add(tv) }.font(StyleFont.label(14)).foregroundStyle(Palette.accent)
                }
                .padding(.vertical, 4)
            }
            if searched && found.isEmpty && !scanning {
                Text(T("devices.none")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
            }
            if !scanning {
                SignalButton(title: T(searched ? "devices.search.again" : "devices.search.start"), symbol: "wifi",
                             filled: found.isEmpty) { Task { await scan() } }
            }
        }
    }

    /// Nebenwege als ruhige Textlinks.
    private var otherWays: some View {
        VStack(alignment: .leading, spacing: 4) {
            link(T("devices.label"), "camera.viewfinder") { nav.showLabelScan = true }
            link(T("devices.manual"), "number") { showManual.toggle() }
            if showManual { manual }
            if !store.devices.contains(where: { $0.brand == .demo }) {
                link(T("devices.demo"), "play.tv") { add(FoundTV(host: "demo", brand: .demo, name: T("devices.demo.name"), model: "")) }
            }
        }
    }

    private func link(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol).frame(width: 24)
                Text(title).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .font(StyleFont.label(16))
            .foregroundStyle(Palette.accent)
            .frame(minHeight: 48)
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

    private var pairingOverlay: some View {
        VStack(spacing: 12) {
            ProgressView().tint(Palette.accent)
            Text(T(connecting?.pairing == .allowOnTV ? "devices.allowOnTV" : "devices.connecting")).font(StyleFont.text(16, bold: true)).foregroundStyle(Palette.ink).multilineTextAlignment(.center)
        }
        .padding(24)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.accent, lineWidth: 2))
        .padding(32)
    }

    private func scan() async {
        scanning = true; progress = 0; found = []
        let result = await TVFinder.scan(prefer: nav.expectedBrand) { p in Task { @MainActor in progress = p } }
        found = result.filter { tv in !store.devices.contains { $0.host == tv.host && $0.brand == tv.brand } }
        scanning = false; searched = true
    }

    private func checkManual() async {
        manualFailed = false
        if let tv = await TVFinder.identify(host: manualIP) { add(tv) } else { manualFailed = true }
    }

    /// Hinzufügen: Gratis 1 Fernseher, danach Bezahlseite. Koppeln je nach Marke.
    private func add(_ tv: FoundTV) {
        let isNew = !store.devices.contains { $0.host == tv.host && $0.brand == tv.brand }
        if isNew && store.needsPurchase(for: tv.brand, hasAccess: core.purchases.hasAccess) {
            core.isPaywallPresented = true
            return
        }
        pairError = nil
        connecting = tv.brand
        if tv.brand == .androidTV {
            // Erst verbinden, dann zeigt der Fernseher den Code; danach fragen wir ihn ab.
            Task {
                if let e = await store.startPairing(host: tv.host) { pairError = e } else { pin = ""; pairing = tv }
            }
            return
        }
        if tv.brand.pairing == .pin { pin = ""; pairing = tv; return }
        Task { await connect(tv, pin: nil) }
    }

    private func connect(_ tv: FoundTV, pin: String?) async {
        let name = tv.name.isEmpty ? tv.brand.name : tv.name
        let device = TVDevice(name: name, brand: tv.brand, host: tv.host, model: tv.model, lastSeen: Date())
        connecting = tv.brand
        // Immer wirklich verbinden, auch ohne Kopplung: Sonst stünde ein Gerät in der Liste, das keine Taste annimmt.
        if tv.brand != .demo, let e = await store.pair(device, pin: pin) {
            pairError = e
            return
        }
        store.add(device)
        found.removeAll { $0.id == tv.id }
        nav.addDevice = false
        showManual = false
        nav.tab = .pult
    }
}
