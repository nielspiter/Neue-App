import SwiftUI
import PhotoCore

/// WW-0103 (Messlatte A19, Nr. 39.3): Bei den Bedienhilfen-Schriftgrößen wird nichts abgeschnitten. Nur in der neuen
/// Oberfläche; ohne Schalter bleibt alles wie bisher. Reine Regeln, damit Tests sie ohne Bildschirm prüfen.
enum LargeType {
    /// Untereinander statt nebeneinander, Menü statt Segment-Schalter.
    static func stacks(_ size: DynamicTypeSize, surfaceOn: Bool = NewSurface.isOn) -> Bool {
        surfaceOn && size.isAccessibilitySize
    }

    /// Zeilen der Beschreibung im Börsen-Assistenten, bevor „Mehr zeigen“ erscheint.
    static let descriptionLines = 6

    /// „Mehr zeigen“ nur, wenn die Beschreibung länger sein kann als die Grenze (grob über Zeilen und Zeichen).
    static func offersMore(_ text: String) -> Bool {
        text.split(separator: "\n", omittingEmptySubsequences: false).count > descriptionLines || text.count > 240
    }

    /// Zeilengrenze der Beschreibung: aufgeklappt ohne Grenze.
    static func lineLimit(isDescription: Bool, expanded: Bool) -> Int? {
        isDescription && !expanded ? descriptionLines : nil
    }
}

/// Segment-Schalter, der bei größter Schrift (neue Oberfläche) zum Menü wird: Dort schneidet der Schalter sonst ab.
private struct AdaptiveSegments: ViewModifier {
    @Environment(\.dynamicTypeSize) private var size

    func body(content: Content) -> some View {
        if LargeType.stacks(size) {
            content.pickerStyle(.menu)
        } else {
            content.pickerStyle(.segmented)
        }
    }
}

/// Inhalt, der in der neuen Oberfläche scrollt (Rand-Seiten, die bei großer Schrift sonst den Knopf verlieren).
private struct ScrollsOnSurface: ViewModifier {
    let on: Bool

    func body(content: Content) -> some View {
        if on {
            ScrollView { content }
        } else {
            content
        }
    }
}

extension View {
    /// WW-0103: statt `.pickerStyle(.segmented)`.
    func adaptiveSegments() -> some View { modifier(AdaptiveSegments()) }

    /// WW-0103: scrollt in der neuen Oberfläche.
    func scrollsOnSurface(_ on: Bool = NewSurface.isOn) -> some View { modifier(ScrollsOnSurface(on: on)) }
}

extension LargeType {
    /// WW-0131: Zwei Knöpfe nebeneinander, bei größter Schrift (neue Oberfläche) untereinander.
    static func buttonRow<Content: View>(_ size: DynamicTypeSize, spacing: CGFloat = 12,
                                         @ViewBuilder content: () -> Content) -> some View {
        let layout = stacks(size) ? AnyLayout(VStackLayout(spacing: spacing)) : AnyLayout(HStackLayout(spacing: spacing))
        return layout { content() }
    }
}
