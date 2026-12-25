import SwiftUI
import PhotoCore

/// Menüleiste der App: vier Reiter, in der Mitte die Kamera als flache Petrol-Pille ohne Schein und ohne Überstand. Alle Zeichen liegen
/// in gleich hohen Feldern, darum stehen die Wörter auf einer Linie. Die Leiste liegt unter dem Inhalt, nie darüber: Sie verdeckt nichts.
struct FangShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    let scanLabel: String
    let scanTitle: String
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Höhe des Felds für die Zeichen.
    private static let sign: CGFloat = 34

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            bar
        }
        .background(FangStyle.paper.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        let half = tabs.count / 2
        return HStack(alignment: .top, spacing: 0) {
            ForEach(tabs.prefix(half)) { item($0) }
            camera
            ForEach(tabs.suffix(from: half)) { item($0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 2)
        .background(FangStyle.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
    }

    private var camera: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "camera")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(FangStyle.onChartreuse)
                    .frame(width: 60, height: Self.sign)
                    .background(FangStyle.chartreuse, in: Capsule())
                word(scanTitle)
            }
            // Das Wort bleibt neutral: Petrol beschriftet ist nur der gewählte Reiter.
            .foregroundStyle(FangStyle.sub)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(scanLabel)
        .accessibilityShowsLargeContentViewer { Label(scanLabel, systemImage: "camera") }
    }

    private func item(_ tab: ShellTab) -> some View {
        let isOn = selection == tab.id
        return Button {
            if !isOn { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: isOn ? .semibold : .regular))
                    .symbolVariant(isOn ? .fill : .none)
                    .frame(height: Self.sign)
                word(tab.title)
            }
            .foregroundStyle(isOn ? FangStyle.chartreuse : FangStyle.sub)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Bei den Bedienungshilfe-Größen steht nur das Zeichen da; langes Drücken zeigt den Reiter groß.
    @ViewBuilder private func word(_ text: String) -> some View {
        if !typeSize.isAccessibilitySize {
            Text(text).font(.system(size: 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7)
        }
    }
}
