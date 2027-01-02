import SwiftUI

/// Keine Zeile steht halb abgeschnitten über der Menüleiste: Das Bild der Seite wächst so weit, dass der erste Ausschnitt genau unter einer ganzen
/// Zeile endet. Kleiner als seine Grundhöhe wird es nie.
struct WholeRows: Equatable {
    /// Oberkante des Bilds, gemessen ab dem Anfang des Inhalts. `nil`: Die Seite hat keins, dann ändert sich nichts.
    var top: CGFloat?
    var bottom: CGFloat = 0
    var base: CGFloat = 0
    /// Unterkanten der Zeilen unter dem Bild.
    var rows: [CGFloat] = []

    /// Mehr als eine Zeile samt Überschrift wächst das Bild nie.
    static let most: CGFloat = 120

    /// `visible`: sichtbare Höhe der rollenden Seite. Gerechnet wird mit der Grundhöhe, nie mit der gerade gezeichneten: So schaukelt nichts.
    func extra(visible: CGFloat) -> CGFloat {
        guard let top, visible > 0 else { return 0 }
        let edges: [CGFloat] = rows.map { top + base + ($0 - bottom) }
        guard let lowest = edges.max(), lowest > visible else { return 0 }
        guard let whole = edges.filter({ $0 <= visible }).max() else { return 0 }
        let free: CGFloat = (visible - whole).rounded(.down)
        return free <= Self.most ? free : 0
    }
}

private struct WholeRowsKey: PreferenceKey {
    static let defaultValue = WholeRows()

    static func reduce(value: inout WholeRows, nextValue: () -> WholeRows) {
        let new = nextValue()
        value.rows += new.rows
        guard new.top != nil else { return }
        value.top = new.top
        value.bottom = new.bottom
        value.base = new.base
    }
}

private struct ExtraHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// So viel höher als seine Grundhöhe wird das Bild der Seite gezeichnet.
    var extraHeight: CGFloat {
        get { self[ExtraHeightKey.self] }
        set { self[ExtraHeightKey.self] = newValue }
    }
}

private struct WholeRowsFiller: ViewModifier {
    @State private var visible: CGFloat = 0
    @State private var layout = WholeRows()

    func body(content: Content) -> some View {
        content
            .environment(\.extraHeight, layout.extra(visible: visible))
            .onPreferenceChange(WholeRowsKey.self) { layout = $0 }
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, new in visible = new }
                }
            }
    }
}

extension View {
    private static var space: String { "rowSpace" }

    /// Um den Inhalt der rollenden Seite: Ab hier wird gemessen, Rollen ändert daran nichts.
    func rowSpace() -> some View { coordinateSpace(name: Self.space) }

    /// An der rollenden Seite selbst.
    func endsAtWholeRow() -> some View { modifier(WholeRowsFiller()) }

    /// Am Bild, das wachsen darf.
    func growingPicture(base: CGFloat) -> some View {
        background {
            GeometryReader { geo in
                let frame: CGRect = geo.frame(in: .named(Self.space))
                Color.clear.preference(key: WholeRowsKey.self, value: WholeRows(top: frame.minY, bottom: frame.maxY, base: base))
            }
        }
    }

    /// An jeder Zeile, unter der der erste Ausschnitt enden darf.
    func rowEdge() -> some View {
        background {
            GeometryReader { geo in
                Color.clear.preference(key: WholeRowsKey.self, value: WholeRows(rows: [geo.frame(in: .named(Self.space)).maxY]))
            }
        }
    }
}

/// Das Bild in seiner Grundhöhe; mit `grows` höher, wenn sonst darunter eine Zeile halb zu sehen wäre.
struct ChartHeight: ViewModifier {
    let base: CGFloat
    let grows: Bool
    @Environment(\.extraHeight) private var extra

    func body(content: Content) -> some View {
        if grows {
            content.frame(height: base + extra).growingPicture(base: base)
        } else {
            content.frame(height: base)
        }
    }
}
