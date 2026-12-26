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

/// Menüleiste nach dem Entwurf: die vier Bereiche mit Wort. „Aufnehmen“ steht nur bei den Gesprächen über der Leiste, dort ist es
/// die Hauptsache; in Ordnern, Suche und Profil geht es um etwas anderes. (Eigene Leiste statt `TabShell`, weil Grund, Maße und Farben dort feststehen.)
struct AppShell<Content: View>: View {
    /// Kennung aus `AppTab`.
    @Binding var selection: String
    let onRecord: () -> Void
    @ViewBuilder let content: (AppTab) -> Content
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Der Knopf wächst mit der Schrift, deshalb wird die Leiste gemessen.
    @State private var barHeight: CGFloat = 136
    /// Oberkante der Leiste auf dem Bildschirm.
    @State private var barTop: CGFloat = .infinity

    private typealias P = AppRecipe.Palette

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(AppTab.allCases) { tab in
                    content(tab)
                        // Platz für die Leiste, damit das Ende jeder Liste erreichbar bleibt.
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            Color.clear.frame(height: barHeight).allowsHitTesting(false)
                        }
                        .tag(tab.rawValue)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            .environment(\.barTop, barTop)
            bar
                .background(HeightReader { barHeight = $0 })
                .background(TopReader { barTop = $0 })
                // Deckend, mit einer Haarlinie: Darüber steht nie eine blasse halbe Zeile.
                .background {
                    VStack(spacing: 0) {
                        Rectangle().fill(P.line).frame(height: 1)
                        P.paper
                    }
                    .ignoresSafeArea(edges: .bottom)
                }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        VStack(spacing: 8) {
            if selection == AppTab.home.rawValue { recordKey }
            HStack(spacing: 0) {
                ForEach(AppTab.allCases) { tab in button(tab) }
            }
            .padding(.horizontal, 6)
        }
        .padding(.top, selection == AppTab.home.rawValue ? 13 : 8)
        .padding(.bottom, ScreenEdge.gap(34))
    }

    private var recordKey: some View {
        Button {
            Haptics.tap()
            onRecord()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "mic.fill").accessibilityHidden(true)
                Text(T("tab.record")).lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(.vertical, typeSize.isAccessibilitySize ? 6 : 0)
        }
        .buttonStyle(PillButtonStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityLabel(T("tab.record"))
        .accessibilityIdentifier("tab.record")
        .padding(.horizontal, AppRecipe.margin)
    }

    private func button(_ tab: AppTab) -> some View {
        let isSelected = selection == tab.rawValue
        return Button {
            guard !isSelected else { return }
            Haptics.tick()
            selection = tab.rawValue
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .frame(height: 24)
                // Das Wort bleibt immer stehen; langes Drücken zeigt es groß.
                Text(tab.title)
                    .font(.system(size: typeSize.isAccessibilitySize ? 13 : 11, weight: isSelected ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(isSelected ? P.ink : P.muted)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct BarTopKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

extension EnvironmentValues {
    /// Oberkante der Menüleiste auf dem Bildschirm; ohne Leiste unendlich.
    var barTop: CGFloat {
        get { self[BarTopKey.self] }
        set { self[BarTopKey.self] = newValue }
    }
}

/// Text in Listen steht ganz da oder gar nicht: Reicht er unter die Menüleiste, wird er ausgeblendet, statt mitten in der Zeile abgeschnitten.
private struct ClearOfBar: ViewModifier {
    @Environment(\.barTop) private var barTop

    func body(content: Content) -> some View {
        let limit = barTop
        return content.visualEffect { effect, geo in
            effect.opacity(Self.opacity(bottom: geo.frame(in: .global).maxY, limit: limit))
        }
    }

    /// Voll bis 8 Punkt über der Leiste, an ihr unsichtbar.
    nonisolated static func opacity(bottom: CGFloat, limit: CGFloat) -> Double {
        guard limit.isFinite else { return 1 }
        let share = (limit - bottom) / 8
        return Double(min(1, max(0, share)))
    }
}

extension View {
    func clearOfBar() -> some View { modifier(ClearOfBar()) }
}

/// Meldet die Oberkante der Ansicht, hinter der sie liegt, auf dem Bildschirm.
private struct TopReader: View {
    let onChange: (CGFloat) -> Void

    init(_ onChange: @escaping (CGFloat) -> Void) { self.onChange = onChange }

    var body: some View {
        GeometryReader { geo in
            let top = geo.frame(in: .global).minY
            Color.clear
                .onAppear { onChange(top) }
                .onChange(of: top) { _, value in onChange(value) }
        }
    }
}

/// Meldet die Höhe der Ansicht, hinter der sie liegt.
struct HeightReader: View {
    let onChange: (CGFloat) -> Void

    init(_ onChange: @escaping (CGFloat) -> Void) { self.onChange = onChange }

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { onChange(geo.size.height) }
                .onChange(of: geo.size.height) { _, height in onChange(height) }
        }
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
