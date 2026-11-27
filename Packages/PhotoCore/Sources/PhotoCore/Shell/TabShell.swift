import SwiftUI

public struct ShellTab: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let content: AnyView

    public init<Content: View>(id: String, title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.content = AnyView(content())
    }
}

/// Menüleiste unten mit vier Bereichen und großem Kamera-Knopf in der Mitte.
public struct TabShell: View {
    @Environment(\.theme) private var theme
    let tabs: [ShellTab]
    let scanLabel: String
    let onScan: () -> Void
    @Binding var selection: String

    /// `tabs` sollte genau vier Einträge haben: zwei links und zwei rechts vom Kamera-Knopf.
    public init(tabs: [ShellTab], selection: Binding<String>, scanLabel: String, onScan: @escaping () -> Void) {
        self.tabs = tabs
        self._selection = selection
        self.scanLabel = scanLabel
        self.onScan = onScan
    }

    public var body: some View {
        TabView(selection: $selection) {
            ForEach(tabs) { tab in
                tab.content
                    .tag(tab.id)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bar }
    }

    private var bar: some View {
        let half = tabs.count / 2
        return HStack(alignment: .center, spacing: 0) {
            ForEach(tabs.prefix(half)) { tabButton($0) }
            scanButton
            ForEach(tabs.suffix(from: half)) { tabButton($0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .background {
            Rectangle()
                .fill(.bar)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Divider() }
        }
    }

    private func tabButton(_ tab: ShellTab) -> some View {
        let isSelected = selection == tab.id
        return Button {
            if selection != tab.id { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .symbolVariant(isSelected ? .fill : .none)
                Text(tab.title)
                    .font(.system(size: 10.5, weight: .medium, design: theme.fontDesign))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? theme.accent : .secondary)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var scanButton: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            Image(systemName: theme.scanSymbol)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 64, height: 64)
                .background(theme.gradient, in: Circle())
                .shadow(color: theme.accent.opacity(0.4), radius: 12, y: 5)
                .offset(y: -14)
        }
        .buttonStyle(ScaleButtonStyle())
        .frame(maxWidth: .infinity)
        .accessibilityLabel(scanLabel)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
