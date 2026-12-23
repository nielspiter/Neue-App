import SwiftUI
import PhotoCore

/// Fünf Bereiche mit eigener Leiste unten (Symbol + Wort, aktiver Bereich grün und fett, kein Kamera-Mittelknopf).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.scenePhase) private var phase

    var body: some View {
        @Bindable var nav = nav
        VStack(spacing: 0) {
            Group {
                switch nav.tab {
                case .pult: PultView()
                case .tafel: TafelView()
                case .apps: AppsView()
                case .devices: DevicesView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bar
        }
        .stellwerkBackground()
        .sheet(isPresented: $nav.showKeyboard) { KeyboardView() }
        .sheet(isPresented: $nav.showCheck) { CheckView() }
        .fullScreenCover(isPresented: $nav.showLabelScan) { LabelScanView() }
        .fullScreenCover(isPresented: $nav.showFull) { FullView() }
        .onAppear {
            ShotArgs.apply(store: store, nav: nav)
            if store.devices.isEmpty && nav.tab != .me { nav.tab = .devices }
        }
        // Während die App offen im Hintergrund lag, kann der Router dem Fernseher eine neue Adresse gegeben haben.
        .onChange(of: phase) { _, now in if now == .active { Task { await store.probe() } } }
        .onChange(of: store.current?.brand) { _, brand in
            if !AppNav.tabs(for: brand).contains(nav.tab) { nav.tab = .pult }
        }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(AppNav.tabs(for: store.current?.brand)) { tab in
                let on = nav.tab == tab
                Button {
                    nav.tab = tab
                } label: {
                    // Symbol + Wort; aktiver Reiter in Signalgrün und fett (Blindtest d).
                    VStack(spacing: 4) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 20, weight: on ? .semibold : .regular))
                            .frame(height: 24)
                        Text(T(tab.titleKey))
                            .font(StyleFont.tab(on))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(on ? Palette.accent : Palette.sub)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.top, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.bottom, 4)
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (Apps/Schaltpult/screenshots.txt):
/// `-seedDemo YES` legt den Beispiel-Fernseher an, `-startTab pult|tafel|apps|devices|me` wählt den Bereich,
/// `-shotSheet keyboard|check|label|full` öffnet Tastatur, Verbindungs-Prüfung, Typenschild-Foto oder Bezahlseite,
/// `-shotState digits|off|allow|code|ask|found|pair|volume|ard|app` zeigt Zustände, die sonst einen echten Fernseher brauchen.
enum ShotArgs {
    #if DEBUG
    static var isActive: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    static var state: String? { isActive ? UserDefaults.standard.string(forKey: "shotState") : nil }
    #else
    static let isActive = false
    static let state: String? = nil
    #endif
    static var showsDigits: Bool { state == "digits" }
    /// Fund für die Bilder der Suche.
    static let found = FoundTV(host: "192.168.178.49", brand: .lg, name: "LG webOS", model: "")

    @MainActor
    static func apply(store: TVStore, nav: AppNav) {
        let d = UserDefaults.standard
        guard d.object(forKey: "shotStage") != nil else { return }
        // Jedes Bild beginnt gleich, egal, was das vorige hinterlassen hat.
        for old in store.devices { store.remove(old.id) }
        if d.bool(forKey: "seedDemo") {
            store.add(TVDevice(name: T("devices.demo.name"), brand: .demo, host: "demo", model: "OLED55", year: 2023))
            d.set("1|ARD,2|ZDF,", forKey: Prefs.favouritesKey)
        }
        if ["off", "ask", "pair"].contains(state) {
            // Ein echter Fernseher, der ausgeschaltet ist (Adresse antwortet nie).
            for old in store.devices { store.remove(old.id) }
            store.add(TVDevice(name: T("devices.shot.name"), brand: .lg, host: "192.0.2.1", model: "OLED65C36LC", year: 2023))
        }
        switch state {
        case "volume": store.show(.volume(TVVolume(level: 18, max: 100)))
        case "ard": store.show(.text("ARD"))
        case "app": store.show(.text("Netflix"))
        case "pair": store.lastError = .needsPairing
        default: break
        }
        if let raw = d.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        switch d.string(forKey: "shotSheet") {
        case "keyboard": nav.showKeyboard = true
        case "check": nav.showCheck = true
        case "label": nav.showLabelScan = true
        case "full": nav.showFull = true
        default: break
        }
    }
}
