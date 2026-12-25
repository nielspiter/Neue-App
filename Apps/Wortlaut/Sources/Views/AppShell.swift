import SwiftUI
import PhotoCore

/// Die vier Bereiche der App.
enum AppTab: String, CaseIterable, Identifiable {
    case home, folders, search, me

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return T("tab.home")
        case .folders: return T("tab.folders")
        case .search: return T("tab.search")
        case .me: return T("tab.me")
        }
    }

    var symbol: String {
        switch self {
        case .home: return "text.bubble"
        case .folders: return "folder"
        case .search: return "magnifyingglass"
        case .me: return "person"
        }
    }
}

/// Seiten, die über der Menüleiste liegen (Einstellungen).
enum Route: Hashable {
    case dataSheet, recognitionLanguage, sharing
}

/// Menüleiste nach dem Entwurf: links eine weiße Kapsel mit vier beschrifteten Bereichen, rechts das Mikrofon als Kreis.
/// Sie sieht auf allen vier Seiten gleich aus. (Eigene Leiste statt `TabShell`, weil Grund, Maße und Farben dort feststehen.)
struct AppShell<Content: View>: View {
    /// Kennung aus `AppTab`.
    @Binding var selection: String
    let onRecord: () -> Void
    @ViewBuilder let content: (AppTab) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private typealias P = AppRecipe.Palette
    private static var height: CGFloat { 60 }
    /// So weit reicht der weiche Übergang über die Leiste.
    private static var fade: CGFloat { 14 }

    var body: some View {
        let gap = ScreenEdge.gap(27)
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(AppTab.allCases) { tab in
                    content(tab)
                        // Platz für die Leiste, damit das Ende jeder Liste erreichbar bleibt.
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            Color.clear.frame(height: max(0, Self.height + gap + Self.fade)).allowsHitTesting(false)
                        }
                        .tag(tab.rawValue)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            bar
                .padding(.horizontal, 16)
                .padding(.top, Self.fade)
                .padding(.bottom, gap)
                .background {
                    VStack(spacing: 0) {
                        LinearGradient(colors: [P.paper.opacity(0), P.paper], startPoint: .top, endPoint: .bottom).frame(height: Self.fade)
                        P.paper
                    }
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false)
                }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in button(tab) }
            }
            .padding(6)
            .frame(maxWidth: .infinity, minHeight: Self.height, maxHeight: Self.height)
            .background(P.card, in: Capsule())
            .overlay(Capsule().stroke(P.line, lineWidth: 1))
            .shadow(color: .black.opacity(0.07), radius: 12, y: 5)

            Button {
                Haptics.tap()
                onRecord()
            } label: {
                Image(systemName: "mic.fill")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(P.onBrick)
                    .frame(width: Self.height, height: Self.height)
                    .background(P.brick, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("tab.record"))
            .accessibilityShowsLargeContentViewer { Label(T("tab.record"), systemImage: "mic.fill") }
        }
    }

    private func button(_ tab: AppTab) -> some View {
        let isSelected = selection == tab.rawValue
        return Button {
            guard !isSelected else { return }
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { selection = tab.rawValue }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.symbol)
                    .font(.system(size: typeSize.isAccessibilitySize ? 25 : 19, weight: isSelected ? .semibold : .regular))
                    .frame(height: typeSize.isAccessibilitySize ? 30 : 23)
                // Bei sehr großer Schrift nur das Zeichen; langes Drücken zeigt das Wort groß.
                if !typeSize.isAccessibilitySize {
                    Text(tab.title)
                        .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .foregroundStyle(isSelected ? P.brick : P.muted)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isSelected ? P.marker : .clear, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Abstand fester Bedienteile zum unteren Bildschirmrand, vom sicheren Bereich aus gerechnet.
enum ScreenEdge {
    /// `distance` über dem Bildschirmrand; auf Geräten mit Home-Taste reichen 12.
    @MainActor
    static func gap(_ distance: CGFloat) -> CGFloat {
        let inset = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow?.safeAreaInsets.bottom }.first ?? 0
        return inset > 0 ? distance - inset : 12
    }
}
