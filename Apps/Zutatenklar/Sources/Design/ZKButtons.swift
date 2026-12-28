import SwiftUI
import PhotoCore

/// Breite Knöpfe. Schwarz = Hauptknopf, Mandarine = nur Fotografieren, sonst graue Pille. 56 pt, wächst mit der Schrift. Gesperrt: helle
/// Fläche mit lesbarer Schrift (mindestens 4,5:1), nie blass auf grau.
struct ZKBlockButtonStyle: ButtonStyle {
    enum Kind { case main, camera, soft }
    var kind = Kind.main
    /// `false` = nur so breit wie der Text.
    var wide = true
    var height: CGFloat = 56
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(17, weight: .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(text)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: height)
            .background(fill, in: RoundedRectangle(cornerRadius: 38, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Rectangle())
    }

    private var fill: Color {
        guard isEnabled else { return ZKStyle.locked }
        switch kind {
        case .main: return ZKStyle.ink
        case .camera: return ZKStyle.accent
        case .soft: return ZKStyle.soft
        }
    }

    private var text: Color {
        guard isEnabled else { return ZKStyle.mute }
        switch kind {
        case .main: return ZKStyle.onInk
        case .camera: return ZKStyle.onMark
        case .soft: return ZKStyle.ink
        }
    }
}

/// Textknopf für Nebenwege („Ich weiß mehr“), mindestens 44 pt hoch.
struct ZKLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(15, weight: .semibold))
            .foregroundStyle(ZKStyle.ink)
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44, alignment: .leading)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

/// Zeichen im Kreis für Kopfzeile und Fußleiste.
struct ZKRoundLabel: View {
    let symbol: String
    var size: CGFloat = 44
    var fill = ZKStyle.soft
    var tint = ZKStyle.ink

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.39, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(fill, in: Circle())
            .contentShape(Circle())
    }
}

/// Runder Knopf in der Kopfleiste. Ab iOS 26 legt das System eine eigene Kapsel um jeden Eintrag; hier bleibt nur der eigene Kreis.
struct ZKBarItem<Content: View>: ToolbarContent {
    let placement: ToolbarItemPlacement
    @ViewBuilder let content: Content

    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: placement) { content }.sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: placement) { content }
        }
    }
}

/// Zeile mit Pfeil (Text berichtigen, Fehler melden).
struct ZKArrowRow: View {
    let title: String
    var symbol = "chevron.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title).font(ZKStyle.text(17, weight: .semibold)).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: symbol).font(.system(size: 15, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Auswahlzeile: Wörter nebeneinander, das gewählte fett und unterstrichen. Nie angeschnitten: Lange Sprachen rücken enger
/// zusammen oder brechen in eine zweite Zeile um, in größter Schrift wird daraus ein Menü mit der gewählten Auswahl.
struct ZKFilterRow<Value: Hashable>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let options: [(value: Value, title: String)]
    let selection: Value
    let onSelect: (Value) -> Void

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                menu
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 20) { words(size: 17) }
                    HStack(spacing: 13) { words(size: 15) }
                    HStack(spacing: 10) { words(size: 14) }
                    FlowLayout(spacing: 0) { words(size: 17, trailing: 20) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, ZKStyle.margin)
    }

    private func words(size: CGFloat, trailing: CGFloat = 0) -> some View {
        ForEach(options, id: \.value) { option in
            let on = option.value == selection
            Button { onSelect(option.value) } label: {
                Text(option.title)
                    .font(ZKStyle.text(size, weight: on ? .semibold : .regular))
                    .foregroundStyle(on ? ZKStyle.ink : ZKStyle.mute)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.bottom, 4)
                    .overlay(alignment: .bottom) {
                        if on { Rectangle().fill(ZKStyle.ink).frame(height: 2.5) }
                    }
                    .frame(minHeight: 44)
                    .padding(.trailing, trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(on ? .isSelected : [])
        }
    }

    private var menu: some View {
        Menu {
            ForEach(options, id: \.value) { option in
                Button { onSelect(option.value) } label: {
                    if option.value == selection {
                        Label(option.title, systemImage: "checkmark")
                    } else {
                        Text(option.title)
                    }
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(options.first { $0.value == selection }?.title ?? "").font(ZKStyle.text(17, weight: .semibold))
                Image(systemName: "chevron.down").font(ZKStyle.text(13, weight: .bold)).accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }
}
