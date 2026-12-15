import SwiftUI
import PhotoCore

/// Fünf Bereiche mit eigener Leiste unten (Wörter, grüner Punkt über dem aktiven Bereich, kein Kamera-Mittelknopf).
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
                    VStack(spacing: 8) {
                        Circle().fill(on ? Palette.accent : Color.clear).frame(width: 6, height: 6)
                        Text(T(tab.titleKey))
                            .font(StyleFont.label(14))
                            .foregroundStyle(on ? Palette.ink : Palette.sub)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, minHeight: 56)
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
