import SwiftUI
import PhotoCore

/// Untere Leiste: vier Bereiche und „Neue Stelle“ als gleich ruhiger Eintrag in der Mitte. Der eine schwarze Knopf steht auf der Seite selbst.
/// Bei sehr großer Schrift nur Zeichen; gedrückt halten zeigt das Wort groß.
struct WandTabBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: String
    let onNew: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(alignment: .top, spacing: 0) {
                area("home", T("tab.home"), "dot.viewfinder")
                area("spots", T("tab.spots"), "clock.arrow.circlepath")
                Button { Haptics.tap(); onNew() } label: { face(T("tab.new"), "plus.circle", isOn: false) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("scan.button"))
                    .modifier(LargeName(title: T("tab.new"), symbol: "plus.circle"))
                area("air", T("tab.air"), "wind")
                area("profile", T("tab.profile"), "person.crop.circle")
            }
            .padding(.horizontal, 4)
            .padding(.top, 6)
        }
        .background(Style.paper)
    }

    private func area(_ id: String, _ title: String, _ symbol: String) -> some View {
        let isOn = selection == id
        return Button {
            if !isOn { Haptics.tick() }
            selection = id
        } label: { face(title, symbol, isOn: isOn) }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .modifier(LargeName(title: title, symbol: symbol))
    }

    private func face(_ title: String, _ symbol: String, isOn: Bool) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: isOn ? .semibold : .regular))
                .frame(height: 28)
            if !typeSize.isAccessibilitySize {
                Text(title)
                    .font(.system(size: 11, weight: isOn ? .semibold : .medium))
                    // Zwei Zeilen statt kleinerer Schrift: „Nouvelle zone“, „Nowe miejsce“.
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .foregroundStyle(isOn ? Style.ink : Style.mute)
        .padding(.horizontal, 2)
        .frame(maxWidth: .infinity, minHeight: 50)
        .contentShape(Rectangle())
    }

    private struct LargeName: ViewModifier {
        let title: String
        let symbol: String

        func body(content: Content) -> some View {
            content.accessibilityShowsLargeContentViewer {
                Image(systemName: symbol)
                Text(title)
            }
        }
    }
}
