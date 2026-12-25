import SwiftUI
import PhotoCore

/// Menüleiste von FotoSaldo: fünf gleich große Einträge auf dem Grund unter der Abrisskante. Tinte trägt nur der offene Bereich; der
/// einzige gefüllte Knopf der Seite steht darüber. Der erste Eintrag ist das Zeichen der App.
struct MenuRow: View {
    @Binding var selection: String
    let onPass: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            entry("start", T("tab.start"), symbol: nil)
            entry("expired", T("tab.expired"), symbol: "ticket")
            entry("pass", T("tab.pass"), symbol: "hand.draw", label: T("tab.pass.label"))
            entry("series", T("tab.series"), symbol: "square.stack")
            entry("me", T("tab.me"), symbol: "person")
        }
        .padding(.horizontal, 6)
        .background(LStyle.bg, ignoresSafeAreaEdges: .bottom)
        .overlay(alignment: .top) { Rectangle().fill(LStyle.edge).frame(height: 0.5).accessibilityHidden(true) }
    }

    private func entry(_ id: String, _ title: String, symbol: String?, label: String? = nil) -> some View {
        let on = selection == id
        return Button {
            if id == "pass" { onPass() } else { selection = id }
        } label: {
            MenuEntry(title: title, symbol: symbol, on: on)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label ?? title)
        .accessibilityShowsLargeContentViewer {
            if let symbol { Label(title, systemImage: symbol) } else { Text(title) }
        }
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

private struct MenuEntry: View {
    let title: String
    let symbol: String?
    let on: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 3) {
            // Gleich hohe Fläche für jedes Zeichen: So stehen alle Beschriftungen auf einer Grundlinie.
            Group {
                if let symbol {
                    Image(systemName: symbol).font(.system(size: 19, weight: .regular)).symbolVariant(on ? .fill : .none)
                } else {
                    SlipMark(size: 25, filled: on)
                }
            }
            .frame(height: 26)
            // Bei Bedienhilfen-Schrift nur das Zeichen, wie in Apples Leiste; langes Drücken zeigt den Namen groß.
            if !typeSize.isAccessibilitySize {
                Text(title).font(.custom(on ? LType.strong : LType.regular, size: 11, relativeTo: .caption2))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .foregroundStyle(on ? LStyle.ac : LStyle.mute)
        .frame(maxWidth: .infinity, minHeight: 50)
        .contentShape(Rectangle())
    }
}
