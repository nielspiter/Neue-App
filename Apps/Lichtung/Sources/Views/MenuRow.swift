import SwiftUI
import PhotoCore

/// Menüleiste von FotoSaldo: vier gleich große Einträge, das erste Zeichen ist das Feld im Kleinen. Farbe trägt hier nichts; der offene
/// Bereich ist schwarz und gefüllt.
struct MenuRow: View {
    @Binding var selection: String
    let onPass: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            entry("start", T("tab.start")) { FieldGlyph(filled: $0) }
            entry("series", T("tab.series")) { SymbolGlyph(name: "square.stack", filled: $0) }
            entry("pass", T("tab.pass"), label: T("tab.pass.label")) { _ in SwipeGlyph() }
            entry("me", T("tab.me")) { SymbolGlyph(name: "person", filled: $0) }
        }
        .padding(.horizontal, 14)
        .padding(.top, 7)
        .background(LStyle.bg, ignoresSafeAreaEdges: .bottom)
        .overlay(alignment: .top) { ThinRule() }
    }

    private func entry<Glyph: View>(_ id: String, _ title: String, label: String? = nil, @ViewBuilder glyph: (Bool) -> Glyph) -> some View {
        let on = selection == id
        return Button {
            if id == "pass" { onPass() } else { selection = id }
        } label: {
            VStack(spacing: 3) {
                glyph(on).frame(height: 24)
                // Der Name steht immer da, auch bei größter Schrift; dort wächst er nur wenig, langes Drücken zeigt ihn groß.
                Text(title).font(.custom(on ? LType.strong : LType.regular, size: 12, relativeTo: .caption2))
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .foregroundStyle(on ? LStyle.fg : LStyle.mute)
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label ?? title)
        .accessibilityShowsLargeContentViewer { Text(title) }
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("menu.\(id)")
    }
}

private struct SymbolGlyph: View {
    let name: String
    let filled: Bool

    var body: some View {
        Image(systemName: name).font(.system(size: 19, weight: .regular)).symbolVariant(filled ? .fill : .none)
    }
}

/// Das Zeichen von FotoSaldo: zwei Kacheln über einer breiten.
struct FieldGlyph: View {
    let filled: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            tile(9, 11, 0, 0)
            tile(8.5, 11, 11.5, 0)
            tile(20, 5, 0, 13.5)
        }
        .frame(width: 20, height: 18.5, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func tile(_ width: CGFloat, _ height: CGFloat, _ x: CGFloat, _ y: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        return ZStack {
            if filled { shape.fill() }
            shape.strokeBorder(lineWidth: 1.6)
        }
        .frame(width: width, height: height)
        .offset(x: x, y: y)
    }
}

/// Durchgang: ein Bild im Hochformat mit Pfeilen nach links und rechts.
private struct SwipeGlyph: View {
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "chevron.left").font(.system(size: 8, weight: .bold))
            RoundedRectangle(cornerRadius: 2.5, style: .continuous).strokeBorder(lineWidth: 1.6).frame(width: 11, height: 18)
            Image(systemName: "chevron.right").font(.system(size: 8, weight: .bold))
        }
        .accessibilityHidden(true)
    }
}
