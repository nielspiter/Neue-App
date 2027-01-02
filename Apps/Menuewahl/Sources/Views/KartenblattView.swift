import SwiftUI
import PhotoCore

/// Schriftgröße, bei der jede Zeile ganz in die Breite passt.
enum Zeilenmass {
    static func groesse(_ zeilen: [String], wunsch: CGFloat, breite: CGFloat, kleinste: CGFloat = 1) -> CGFloat {
        guard wunsch > 0, breite > 0 else { return max(wunsch, 1) }
        var ergebnis = wunsch
        // Kleine Systemschrift läuft weiter als große: nach dem Verkleinern noch einmal messen.
        for _ in 0..<4 {
            let schrift = UIFont.systemFont(ofSize: ergebnis, weight: .semibold)
            let breiten: [CGFloat] = zeilen.map { ($0 as NSString).size(withAttributes: [.font: schrift]).width }
            let laengste: CGFloat = breiten.max() ?? 0
            guard laengste > breite else { break }
            ergebnis *= breite / laengste * 0.99
        }
        return max(ergebnis, min(kleinste, wunsch))
    }
}

/// Seite aus Blöcken untereinander, einer davon ist das Tuch. Es nimmt den freien Platz, damit der Kamera-Knopf unten beim Daumen steht;
/// reicht der Platz nicht, beginnt eine sonst halb verdeckte Zeile erst unter dem Ausschnitt (wie `WholeBlocks`).
struct Tischseite: Layout {
    let ausschnitt: CGFloat
    /// Welcher Block das Tuch ist: nach Frage und Angaben.
    var tuch: Int = 2
    /// So viel höher als nötig darf das Tuch werden.
    static let dehnung: CGFloat = 280
    var hoechstens: CGFloat = Self.dehnung
    /// Der Kern hält unten 72 Punkt frei, die Menüleiste ist aber nur gut 50 hoch: So viel ist unter dem Ausschnitt noch zu sehen.
    /// Was nicht mehr passt, beginnt erst darunter.
    static let sichtbarDarunter: CGFloat = 24

    static func hoehen(_ bloecke: [CGFloat], ausschnitt: CGFloat, tuch: Int = 2, hoechstens: CGFloat = Self.dehnung) -> [CGFloat] {
        guard bloecke.indices.contains(tuch) else { return bloecke }
        var ergebnis = bloecke
        let rest: CGFloat = ausschnitt - bloecke.reduce(0, +)
        ergebnis[tuch] += min(max(rest, 0), hoechstens)
        return ergebnis
    }

    private func blockhoehen(_ subviews: Subviews, breite: CGFloat?) -> [CGFloat] {
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        let bloecke: [CGFloat] = subviews.map { $0.sizeThatFits(vorschlag).height }
        return Self.hoehen(bloecke, ausschnitt: ausschnitt, tuch: tuch, hoechstens: hoechstens)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let breite: CGFloat = proposal.width ?? ideal
        let hoehen: [CGFloat] = blockhoehen(subviews, breite: breite)
        return CGSize(width: breite, height: WholeBlocks.tops(hoehen, viewport: ausschnitt, below: Self.sichtbarDarunter).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let hoehen: [CGFloat] = blockhoehen(subviews, breite: bounds.width)
        let oben: [CGFloat] = WholeBlocks.tops(hoehen, viewport: ausschnitt, below: Self.sichtbarDarunter).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + oben[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: hoehen[index]))
        }
    }
}

/// Das eine Wort „Beispiel“ an der Karte, weiß auf schwarz.
private struct Beispielmarke: View {
    var body: some View {
        Text(T("example.label"))
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 11)
            .padding(.vertical, 3)
            .background(Farbe.schwarz, in: Capsule())
            .fixedSize()
    }
}

/// Vor dem ersten Besuch in den Bedienungshilfen-Schriftgrößen: ein Beispiel nur in Worten, Gericht und Nachfrage zuerst.
struct KartenblattGross: View {
    @ScaledMetric(relativeTo: .title3) private var namensgroesse: CGFloat = 20
    let blatt: Kartenblatt

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Beispielmarke().dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(T("table.card.example")).font(.body).foregroundStyle(Farbe.kartengrau).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            // Seitenrand 20 und Kartenrand 16 auf beiden Seiten; kein Wort bricht.
            Text(blatt.name)
                .font(.system(size: Tellertext.passend(blatt.name, groesse: min(namensgroesse, 38), breite: (UIScreen.main.bounds.width - 72) * 0.94), weight: .semibold))
            if let nachfrage = blatt.nachfrage {
                (Text(Image(systemName: "exclamationmark.triangle")) + Text(verbatim: " " + nachfrage)).font(.body.weight(.semibold))
            }
            if let urteil = blatt.urteil { Text(urteil).font(.body) }
            if let angabe = blatt.angabe { Text(angabe).font(.body) }
            Text(blatt.rolle + ", " + blatt.ort).font(.body).foregroundStyle(Farbe.kartengrau)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .foregroundStyle(Farbe.schwarz)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tischkarte()
        .environment(\.colorScheme, .light)
    }
}

extension Kartenblatt {
    /// Warum gerade dieses Gericht dasteht: selbst gewählt oder Vorschlag der App.
    var rolle: String { gewaehlt ? T("table.card.chosen") : T("table.card.suggested") }

    /// Die Beispielkarte zum Vorlesen: erst was sie ist, dann Gericht, Nachfrage und Urteil.
    var vorgelesen: String {
        let teile: [String?] = [T("example.label"), T("table.card.example"), ort, rolle + ": " + name, original, nachfrage, urteil, angabe]
        return teile.compactMap { $0 }.joined(separator: ". ")
    }
}
