import SwiftUI

/// Keine Zeile steht halb abgeschnitten über der Menüleiste: Das Bild der Seite wächst so weit, dass der erste Ausschnitt genau unter einer ganzen
/// Zeile endet. Kleiner als seine Grundhöhe wird es nie.
struct Kantenlage: Equatable {
    /// Oberkante des Bilds, gemessen ab dem Anfang des Inhalts. `nil`: Die Seite hat keins, dann ändert sich nichts.
    var oben: CGFloat?
    var unten: CGFloat = 0
    var grundhoehe: CGFloat = 0
    /// Unterkanten der Zeilen unter dem Bild.
    var zeilen: [CGFloat] = []

    /// Mehr als eine Zeile samt Überschrift wächst das Bild nie.
    static let hoechstens: CGFloat = 120

    /// `ausschnitt`: sichtbare Höhe der rollenden Seite. Gerechnet wird mit der Grundhöhe, nie mit der gerade gezeichneten: So schaukelt nichts.
    func zugabe(ausschnitt: CGFloat) -> CGFloat {
        guard let oben, ausschnitt > 0 else { return 0 }
        let kanten: [CGFloat] = zeilen.map { oben + grundhoehe + ($0 - unten) }
        guard let letzte = kanten.max(), letzte > ausschnitt else { return 0 }
        guard let ganze = kanten.filter({ $0 <= ausschnitt }).max() else { return 0 }
        let frei: CGFloat = (ausschnitt - ganze).rounded(.down)
        return frei <= Self.hoechstens ? frei : 0
    }
}

private struct KantenKey: PreferenceKey {
    static let defaultValue = Kantenlage()

    static func reduce(value: inout Kantenlage, nextValue: () -> Kantenlage) {
        let neu = nextValue()
        value.zeilen += neu.zeilen
        guard neu.oben != nil else { return }
        value.oben = neu.oben
        value.unten = neu.unten
        value.grundhoehe = neu.grundhoehe
    }
}

private struct KantenZugabeKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// So viel höher als seine Grundhöhe wird das Bild der Seite gezeichnet.
    var kantenZugabe: CGFloat {
        get { self[KantenZugabeKey.self] }
        set { self[KantenZugabeKey.self] = newValue }
    }
}

private struct KantenFueller: ViewModifier {
    @State private var ausschnitt: CGFloat = 0
    @State private var lage = Kantenlage()

    func body(content: Content) -> some View {
        content
            .environment(\.kantenZugabe, lage.zugabe(ausschnitt: ausschnitt))
            .onPreferenceChange(KantenKey.self) { lage = $0 }
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, neu in ausschnitt = neu }
                }
            }
    }
}

extension View {
    private static var raum: String { "kantenraum" }

    /// Um den Inhalt der rollenden Seite: Ab hier wird gemessen, Rollen ändert daran nichts.
    func kantenraum() -> some View { coordinateSpace(name: Self.raum) }

    /// An der rollenden Seite selbst.
    func fuelltBisKante() -> some View { modifier(KantenFueller()) }

    /// Am Bild, das wachsen darf.
    func bildkante(grundhoehe: CGFloat) -> some View {
        background {
            GeometryReader { geo in
                let feld: CGRect = geo.frame(in: .named(Self.raum))
                Color.clear.preference(key: KantenKey.self, value: Kantenlage(oben: feld.minY, unten: feld.maxY, grundhoehe: grundhoehe))
            }
        }
    }

    /// An jeder Zeile, unter der der erste Ausschnitt enden darf.
    func zeilenkante() -> some View {
        background {
            GeometryReader { geo in
                Color.clear.preference(key: KantenKey.self, value: Kantenlage(zeilen: [geo.frame(in: .named(Self.raum)).maxY]))
            }
        }
    }
}
