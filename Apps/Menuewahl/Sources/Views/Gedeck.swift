import SwiftUI
import PhotoCore

/// Drei Teller ineinander („Gedeck“): innen wenig, dann normal, außen großer Hunger. Reine Rechnung (getestet).
/// Gewählt wird darüber in `Hungerwahl`; die Teller zeigen die Wahl und lassen sich ebenfalls antippen.
struct Gedeckmasse: Equatable {
    /// Von außen nach innen: So liegen die Teller aufeinander.
    static let stapel: [Hunger] = [.big, .normal, .light]
    /// Niedrigstes und höchstes Tuch auf der Seite.
    static let tuch: ClosedRange<CGFloat> = 204...288

    /// Durchmesser des äußeren Tellers.
    let gross: CGFloat
    /// Breite des freien Rands zwischen zwei Tellern.
    let rand: CGFloat

    init(_ flaeche: CGSize) {
        // Seitlich bleibt Platz für Gabel und Messer.
        let platz: CGFloat = min(flaeche.height - 36, flaeche.width - 85)
        gross = min(max(platz, 160), 252)
        rand = gross * 0.14375
    }

    func durchmesser(_ stufe: Hunger) -> CGFloat {
        switch stufe {
        case .big: return gross
        case .normal: return gross - 2 * rand
        case .light: return gross - 4 * rand
        }
    }

    /// Außenmaß des Auswahlrings. Beim äußeren Teller liegt er auf dem Porzellan, sonst wäre er auf dem dunklen Tuch nicht zu sehen.
    func ring(_ stufe: Hunger) -> CGFloat {
        durchmesser(stufe) + (stufe == .big ? -8 : 3)
    }

    /// Höhen der Blöcke einer Seite: Das Tuch (Nummer 1) nimmt den Platz, den die anderen lassen.
    static func hoehen(_ bloecke: [CGFloat], ausschnitt: CGFloat) -> [CGFloat] {
        guard bloecke.count > 1 else { return bloecke }
        var ergebnis = bloecke
        ergebnis[1] = 0
        let rest: CGFloat = ausschnitt - ergebnis.reduce(0, +)
        ergebnis[1] = min(max(rest, tuch.lowerBound), tuch.upperBound)
        return ergebnis
    }
}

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

/// Seite aus Blöcken untereinander: Kopf, Tuch, Knopf, Zeilen. Das Tuch passt sich an, damit alles ohne Rollen zu sehen ist;
/// reicht das nicht, beginnt eine sonst halb verdeckte Zeile erst unter dem Ausschnitt (wie `WholeBlocks`).
struct Gedeckseite: Layout {
    let ausschnitt: CGFloat

    private func blockhoehen(_ subviews: Subviews, breite: CGFloat?) -> [CGFloat] {
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        let bloecke: [CGFloat] = subviews.map { $0.sizeThatFits(vorschlag).height }
        return Gedeckmasse.hoehen(bloecke, ausschnitt: ausschnitt)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let breite: CGFloat = proposal.width ?? ideal
        let hoehen: [CGFloat] = blockhoehen(subviews, breite: breite)
        return CGSize(width: breite, height: WholeBlocks.tops(hoehen, viewport: ausschnitt).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let hoehen: [CGFloat] = blockhoehen(subviews, breite: bounds.width)
        let oben: [CGFloat] = WholeBlocks.tops(hoehen, viewport: ausschnitt).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + oben[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: hoehen[index]))
        }
    }
}

/// Die Antwort auf „Wie viel Hunger?“: drei gleich breite Felder in einer Leiste. Gewählt ist schwarz gefüllt (dunkel: weiß) mit Haken.
struct Hungerwahl: View {
    /// Rand im Feld links und rechts, Haken und Abstand, im Verhältnis zur Schrift.
    static let zugabe: CGFloat = 1.05
    private static let innen: CGFloat = 3
    private static let seite: CGFloat = 6

    @ScaledMetric(relativeTo: .body) private var wortgroesse: CGFloat = 17
    let hunger: Hunger
    /// Breite der ganzen Leiste.
    let breite: CGFloat
    let onChoose: (Hunger) -> Void

    /// Eine Schriftgröße für alle drei Wörter, bei der jedes samt Haken in sein Feld passt.
    static func schrift(_ woerter: [String], breite: CGFloat, wunsch: CGFloat) -> CGFloat {
        let feld: CGFloat = (breite - 2 * innen) / CGFloat(max(1, woerter.count)) - 2 * seite
        var groesse: CGFloat = min(wunsch, 24)
        while groesse > 9 {
            let schrift = UIFont.systemFont(ofSize: groesse, weight: .semibold)
            let breiten: [CGFloat] = woerter.map { ($0 as NSString).size(withAttributes: [.font: schrift]).width }
            let laengste: CGFloat = breiten.max() ?? 0
            if laengste * 1.04 + groesse * zugabe <= feld { break }
            groesse -= 0.5
        }
        return groesse
    }

    var body: some View {
        let woerter: [String] = Hunger.allCases.map(\.tellerwort)
        let groesse: CGFloat = Self.schrift(woerter, breite: breite, wunsch: wortgroesse)
        HStack(spacing: 0) {
            ForEach(Hunger.allCases) { stufe in feld(stufe, groesse) }
        }
        .padding(Self.innen)
        .background(Farbe.flaeche, in: Capsule())
        .overlay { Capsule().strokeBorder(Farbe.ring, lineWidth: 1) }
        .accessibilityElement(children: .contain)
    }

    private func feld(_ stufe: Hunger, _ groesse: CGFloat) -> some View {
        let gewaehlt: Bool = stufe == hunger
        return Button { onChoose(stufe) } label: {
            HStack(spacing: groesse * 0.25) {
                if gewaehlt {
                    Image(systemName: "checkmark")
                        .font(.system(size: groesse * 0.72, weight: .bold))
                        .frame(width: groesse * 0.8)
                }
                Text(stufe.tellerwort)
                    .font(.system(size: groesse, weight: gewaehlt ? .semibold : .medium))
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(gewaehlt ? Farbe.aufTinte : Farbe.tinte)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background { if gewaehlt { Capsule().fill(Farbe.tinte) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("table.hunger.a11y", stufe.title))
        .accessibilityAddTraits(gewaehlt ? .isSelected : [])
        .accessibilityIdentifier("table.hunger.\(stufe.rawValue)")
    }
}

/// Das Gedeck auf dem Tuch zeigt die Wahl; Antippen eines Tellers wählt ihn ebenfalls.
struct Gedeck: View {
    let hunger: Hunger
    let onChoose: (Hunger) -> Void

    var body: some View {
        GeometryReader { geo in
            let masse = Gedeckmasse(geo.size)
            ZStack {
                Tischtuch()
                Besteck(durchmesser: masse.gross, anteil: 0.7, luft: 7)
                ForEach(Gedeckmasse.stapel) { stufe in
                    Button { onChoose(stufe) } label: {
                        Gedeckteller(durchmesser: masse.durchmesser(stufe), ring: stufe == hunger ? masse.ring(stufe) : nil)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .clipped()
        // Vorgelesen und bedient wird dieselbe Wahl in `Hungerwahl`.
        .accessibilityHidden(true)
    }
}

/// Ein Teller des Gedecks. Gewählt ist seine sichtbare Fläche getönt und schwarz umrandet; die kleineren Teller darauf bleiben weiß.
private struct Gedeckteller: View {
    let durchmesser: CGFloat
    let ring: CGFloat?

    var body: some View {
        ZStack {
            Tellerfoto(foto: Tischbild.teller, durchmesser: durchmesser)
            if let ring {
                Circle().fill(Farbe.schwarz.opacity(0.12)).frame(width: min(ring, durchmesser), height: min(ring, durchmesser))
                Circle().strokeBorder(Farbe.schwarz, lineWidth: 3).frame(width: ring, height: ring)
            }
        }
        .frame(width: durchmesser, height: durchmesser)
    }
}

/// Kleines Gedeck ohne Wörter für die größte Schrift: zeigt die Wahl, gewählt wird in der Liste darunter.
struct GedeckKlein: View {
    let hunger: Hunger

    var body: some View {
        Tischtuch()
            .frame(height: 136)
            .overlay {
                ZStack {
                    ForEach(Gedeckmasse.stapel) { stufe in
                        let durchmesser: CGFloat = Self.durchmesser(stufe)
                        Gedeckteller(durchmesser: durchmesser, ring: stufe == hunger ? durchmesser - 2 : nil)
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }

    private static func durchmesser(_ stufe: Hunger) -> CGFloat {
        switch stufe {
        case .big: return 116
        case .normal: return 82
        case .light: return 48
        }
    }
}
