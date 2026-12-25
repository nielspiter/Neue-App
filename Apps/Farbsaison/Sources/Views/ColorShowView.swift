import SwiftUI
import PhotoCore

/// Gemerkte Palettenfarben (nur auf dem iPhone).
enum FavoriteColors {
    static let key = "farbsaison.favorites"

    static func contains(_ color: NamedColor, in stored: String) -> Bool {
        stored.split(separator: ",").contains(Substring(color.id))
    }

    /// Gemerkte Farben zuerst, sonst bleibt die Reihenfolge der Palette.
    static func sorted(_ colors: [NamedColor], stored: String) -> [NamedColor] {
        colors.filter { contains($0, in: stored) } + colors.filter { !contains($0, in: stored) }
    }

    static func toggled(_ color: NamedColor, in stored: String) -> String {
        var ids = stored.split(separator: ",").map(String.init)
        if let index = ids.firstIndex(of: color.id) { ids.remove(at: index) } else { ids.append(color.id) }
        return ids.joined(separator: ",")
    }
}

/// Farbe bildschirmfüllend zum Danebenhalten im Laden. Der Bildschirm wird dafür hell gestellt und danach zurück;
/// wischen zeigt die nächste Farbe.
struct ColorShowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(FavoriteColors.key) private var favorites = ""
    let colors: [NamedColor]
    @State private var current: NamedColor
    @State private var oldBrightness: CGFloat?

    init(colors: [NamedColor], start: NamedColor) {
        self.colors = colors
        _current = State(initialValue: start)
    }

    private var tint: Color { Ink.on(current.hex) }
    private var isFavorite: Bool { FavoriteColors.contains(current, in: favorites) }

    var body: some View {
        TabView(selection: $current) {
            ForEach(colors) { color in
                Color(hex: color.hex).ignoresSafeArea().tag(color)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .background(Color(hex: current.hex).ignoresSafeArea())
        .overlay(alignment: .topTrailing) { CloseButton(tint: tint) { dismiss() }.padding(.trailing, 14) }
        .overlay(alignment: .bottomLeading) { caption }
        .statusBarHidden()
        .onAppear(perform: brighten)
        .onDisappear(perform: restore)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { brighten() } else { restore() }
        }
    }

    private var caption: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(current.name).font(Face.font(34, .semibold, relativeTo: .largeTitle)).tracking(-0.6)
                Text(T("show.hint")).font(Face.font(15, relativeTo: .subheadline))
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 16)
            Button {
                Haptics.tick()
                favorites = FavoriteColors.toggled(current, in: favorites)
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
                    .frame(width: 48, height: 48)
            }
            .accessibilityLabel(isFavorite ? T("favorite.remove") : T("favorite.add"))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var screen: UIScreen? {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen }.first
    }

    private func brighten() {
        guard oldBrightness == nil, let screen else { return }
        oldBrightness = screen.brightness
        screen.brightness = 1
    }

    private func restore() {
        guard let old = oldBrightness else { return }
        screen?.brightness = old
        oldBrightness = nil
    }
}

/// Schließen-Kreuz: auf Farbflächen frei, sonst auf einem ruhigen Kreis. Immer 44 Punkte zum Antippen.
struct CloseButton: View {
    var tint: Color = Ink.text
    /// Fläche hinter dem Kreuz; `nil` = frei auf der Farbe.
    var disc: Color? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background { if let disc { Circle().fill(disc) } }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}
