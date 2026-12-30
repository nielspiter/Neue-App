import SwiftUI
import UIKit
import PhotoCore

/// Menüleiste dieser App. Die Leiste des Kerns zeigt bei sehr großer Schrift nur Zeichen und setzt die Wörter je nach Zeichen verschieden hoch; hier stehen alle Zeichen
/// im selben Feld, die Wörter gleich groß auf einer Linie, und ohne Home-Strich bleiben darunter 6 pt frei.
struct PageTabs: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    @State private var barHeight: CGFloat = 50
    @State private var width: CGFloat = 0
    /// Platz für den Home-Strich; 0 auf iPhones mit Home-Taste.
    @State private var strip: CGFloat = 34
    @ScaledMetric(relativeTo: .caption2) private var scaled: CGFloat = 11

    private static let edge: CGFloat = 8

    /// Größe aller vier Wörter: 11 bis 13 pt, kleiner nur, wenn das längste sonst nicht in seine Spalte passt.
    static func wordSize(_ words: [String], width: CGFloat, wanted: CGFloat) -> CGFloat {
        let size = min(13, max(11, wanted)), room = (width - 2 * edge) / CGFloat(max(words.count, 1)) - 4
        let widest = words.map { ($0 as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width }.max() ?? 0
        return width > 0 && widest > room ? size * room / widest : size
    }

    static func air(strip: CGFloat) -> CGFloat { strip > 0 ? 0 : 6 }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        // Platz für die Leiste, damit das Ende jeder Seite erreichbar bleibt.
                        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: barHeight).allowsHitTesting(false) }
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            VStack(spacing: 0) {
                UndoBar()
                bar
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                barHeight = size.height
                width = size.width
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { strip = $0 }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        let size = Self.wordSize(tabs.map(\.title), width: width, wanted: scaled)
        return HStack(spacing: 0) { ForEach(tabs) { item($0, size) } }
            .padding(.horizontal, Self.edge).padding(.bottom, Self.air(strip: strip))
            .background {
                Rectangle().fill(Color(uiColor: .systemBackground)).ignoresSafeArea(edges: .bottom).overlay(alignment: .top) { Divider() }
            }
    }

    private func item(_ tab: ShellTab, _ size: CGFloat) -> some View {
        let isSelected = selection == tab.id
        return Button {
            if !isSelected { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 4) {
                Capsule().fill(isSelected ? S.ink : Color.clear).frame(width: 26, height: 3)
                Image(systemName: tab.systemImage).font(.system(size: 20, weight: isSelected ? .semibold : .regular)).frame(width: 28, height: 24)
                Text(tab.title).font(.system(size: size, weight: isSelected ? .semibold : .medium)).lineLimit(1).fixedSize()
            }
            .foregroundStyle(isSelected ? S.ink : S.sub)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
