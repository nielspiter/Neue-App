import SwiftUI
import PhotoCore

/// Fünf Bereiche mit eigener Leiste unten (Symbol + Wort, aktiver Bereich grün und fett, kein Kamera-Mittelknopf).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav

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
        .onAppear {
            ShotArgs.apply(store: store, nav: nav)
            if store.devices.isEmpty { nav.tab = .devices }
        }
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
                            .font(on ? StyleFont.label(13) : StyleFont.text(13))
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
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (Apps/Schaltpult/screenshots.txt):
/// `-seedDemo YES` legt den Beispiel-Fernseher an, `-startTab pult|tafel|apps|devices|me` wählt den Bereich,
/// `-shotSheet keyboard|check|label` öffnet Tastatur, Verbindungs-Prüfung oder Typenschild-Foto.
enum ShotArgs {
    @MainActor
    static func apply(store: TVStore, nav: AppNav) {
        let d = UserDefaults.standard
        guard d.object(forKey: "shotStage") != nil else { return }
        if d.bool(forKey: "seedDemo"), !store.devices.contains(where: { $0.brand == .demo }) {
            store.add(TVDevice(name: T("devices.demo.name"), brand: .demo, host: "demo", model: "OLED55", year: 2023))
            d.set("1|ARD,2|ZDF,", forKey: Prefs.favouritesKey)
        }
        if let raw = d.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        switch d.string(forKey: "shotSheet") {
        case "keyboard": nav.showKeyboard = true
        case "check": nav.showCheck = true
        case "label": nav.showLabelScan = true
        default: break
        }
    }
}
