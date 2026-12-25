import SwiftUI
import UIKit

/// Farben von Haarbild: helle Seite, fast schwarze Schrift, ein Signalton nur für „heute“ und „verändert“.
enum Ink {
    static let page = shade(0xF6F7F9, 0x101114)
    static let sheet = shade(0xFFFFFF, 0x17181C)
    static let text = shade(0x17181C, 0xF2F3F5)
    static let muted = shade(0x5C626B, 0xA9AEB7)
    static let line = shade(0xD5D9E0, 0x33363D)
    static let soft = shade(0xE9EBEF, 0x24262B)
    static let button = shade(0x1C1F26, 0xF2F3F5)
    static let onButton = shade(0xFFFFFF, 0x17181C)
    static let signal = shade(0xFF5A36, 0xFF7352)
    /// Schrift auf dem Signalton: in beiden Darstellungen dunkel (mindestens 5,5:1).
    static let onSignal = shade(0x17181C, 0x17181C)

    private static func shade(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? uiColor(dark) : uiColor(light) })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Hauptaussage einer Seite: groß, normal schwer. Wächst mit der Schriftgröße, aber nur so weit, dass Wörter ganz bleiben.
private struct Headline: ViewModifier {
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 32

    func body(content: Content) -> some View {
        content
            .font(.system(size: min(size, 44)))
            .tracking(-0.4)
            .foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct SectionTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title3.weight(.semibold))
            .foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    func headline() -> some View { modifier(Headline()) }
    func sectionTitle() -> some View { modifier(SectionTitle()) }

    /// Seitenfarbe auch hinter Uhr und Statusleiste, damit gescrollter Inhalt nicht hineinläuft.
    func inkPage(_ color: Color = Ink.page) -> some View {
        background(color.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top)
            }
    }
}

/// Großer Knopf. `signal`: heute ist der Check dran.
struct InkButton: ButtonStyle {
    var signal = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(isEnabled ? (signal ? Ink.onSignal : Ink.onButton) : Ink.muted)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? (signal ? Ink.signal : Ink.button) : Ink.soft,
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Ruhiger Text-Knopf mit voller Tippfläche.
struct InkTextButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.center)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Ink.line).frame(height: 1).accessibilityHidden(true) }
}

/// Zeile mit Bezeichnung links und Wert rechts; passt beides nicht nebeneinander, steht der Wert darunter.
struct PairRow: View {
    let title: String
    let value: String
    var line = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if line { Hairline() }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 16) {
                    Text(title).foregroundStyle(Ink.text).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(value).foregroundStyle(Ink.muted).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).foregroundStyle(Ink.text)
                    Text(value).foregroundStyle(Ink.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.body)
            .padding(.vertical, line ? 14 : 2)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile, die etwas öffnet.
struct LinkRow: View {
    let title: String
    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 12) {
                Text(title).font(.body).foregroundStyle(Ink.text).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Ink.muted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
    }
}

/// Schließen-Kreuz mit voller Tippfläche.
struct CloseButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Ink.text)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}
