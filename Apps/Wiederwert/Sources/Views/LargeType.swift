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
    var menuOnSurface = false
    @Environment(\.dynamicTypeSize) private var size

    func body(content: Content) -> some View {
        if LargeType.stacks(size) || (menuOnSurface && NewSurface.isOn) {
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
    func adaptiveSegments(menuOnSurface: Bool = false) -> some View { modifier(AdaptiveSegments(menuOnSurface: menuOnSurface)) }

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

/// WW-0154 (A19): Feld und Knopf nebeneinander, bei größter Schrift (neue Oberfläche) untereinander,
/// damit Eingabefelder und Werte nicht auf wenige Zeichen gequetscht werden. Liest die Schriftgröße selbst.
struct LargeTypeRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 8
    /// WW-0160: für Tests setzbar (sonst der Schalter der neuen Oberfläche).
    var surfaceOn: Bool = NewSurface.isOn
    @ViewBuilder let content: () -> Content

    var body: some View {
        let layout = LargeType.stacks(size, surfaceOn: surfaceOn)
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content() }
    }
}

/// WW-0154 (A19): Zeilengrenze für Knopf-Texte; bei größter Schrift (neue Oberfläche) ohne Grenze und ohne Verkleinern.
private struct LargeTypeLineLimit: ViewModifier {
    @Environment(\.dynamicTypeSize) private var size
    let lines: Int
    let minimumScale: CGFloat
    let surfaceOn: Bool

    func body(content: Content) -> some View {
        if LargeType.stacks(size, surfaceOn: surfaceOn) {
            content.lineLimit(nil).fixedSize(horizontal: false, vertical: true)
        } else {
            content.lineLimit(lines).minimumScaleFactor(minimumScale)
        }
    }
}

extension View {
    /// WW-0154: statt `.lineLimit(n)` an Knopf-Texten.
    func largeTypeLineLimit(_ lines: Int, minimumScale: CGFloat = 1, surfaceOn: Bool = NewSurface.isOn) -> some View {
        modifier(LargeTypeLineLimit(lines: lines, minimumScale: minimumScale, surfaceOn: surfaceOn))
    }
}

/// WW-0271 (Bedienhilfen-Prüfung, „Teil fotografieren“ im leeren Stapel bei größter Schrift): Knopf-Etikett mit Symbol.
/// Passt es in eine Zeile, bleibt es ein gewöhnliches `Label` (Aussehen wie bisher). Sonst steht jedes Wort in einer
/// eigenen Zeile ohne Symbol; ein einzelnes Wort, das breiter ist als der Knopf, wird nur so weit verkleinert, dass es ganz
/// passt, statt mitten im Wort umzubrechen. VoiceOver liest den ganzen Titel.
struct WholeWordLabel: View {
    let title: String
    let systemImage: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Label(title, systemImage: systemImage)
            VStack(spacing: 0) {
                ForEach(Array(LargeType.words(title).enumerated()), id: \.offset) { _, word in
                    Text(word)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
        }
    }
}

extension LargeType {
    /// WW-0271: Wörter eines Knopf-Titels für `WholeWordLabel` (Leerzeichen trennen, leere Teile entfallen).
    static func words(_ title: String) -> [String] {
        title.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    }
}
