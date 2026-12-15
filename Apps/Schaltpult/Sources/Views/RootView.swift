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
            if store.devices.isEmpty { nav.tab = .devices }
        }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(AppNav.Tab.allCases) { tab in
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
