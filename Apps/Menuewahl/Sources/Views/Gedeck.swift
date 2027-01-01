import SwiftUI
import PhotoCore

/// Drei Teller ineinander („Gedeck“): innen wenig, dann normal, außen großer Hunger. Reine Rechnung (getestet).
/// Von jedem äußeren Teller bleibt rundum ein Rand von mindestens 44 Punkt zum Antippen frei.
struct Gedeckmasse: Equatable {
    /// Von außen nach innen: So liegen die Teller aufeinander.
    static let stapel: [Hunger] = [.big, .normal, .light]
    /// Niedrigstes und höchstes Tuch auf der Seite.
    static let tuch: ClosedRange<CGFloat> = 286...372

    /// Durchmesser des äußeren Tellers.
    let gross: CGFloat
    /// Breite des freien Rands zwischen zwei Tellern.
    let rand: CGFloat

    init(_ flaeche: CGSize) {
        // Seitlich bleibt Platz für Gabel und Messer.
        let platz: CGFloat = min(flaeche.height - 26, flaeche.width - 85)
        gross = min(max(platz, 220), 320)
        rand = max(44, gross * 0.14375)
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

    /// Abstand der Wahlmarke von der Mitte nach unten: gleich unter dem nächstkleineren Teller, innen genau in der Mitte.
    func markenlage(_ stufe: Hunger, hoehe: CGFloat) -> CGFloat {
        switch stufe {
        case .big: return durchmesser(.normal) / 2 + 3 + hoehe / 2
        case .normal: return durchmesser(.light) / 2 + 3 + hoehe / 2
        case .light: return 0
        }
    }

    /// Größte Breite, bei der die Marke mit ihren runden Enden ganz auf ihrem Teller und innerhalb des Rings liegt.
    func markenbreite(_ stufe: Hunger, hoehe: CGFloat) -> CGFloat {
        let ende: CGFloat = hoehe / 2
        let luft: CGFloat = stufe == .big ? 7 : 4
        let radius: CGFloat = durchmesser(stufe) / 2 - luft - ende
        let tiefe: CGFloat = markenlage(stufe, hoehe: hoehe)
        guard radius > tiefe else { return 0 }
        return 2 * ((radius * radius - tiefe * tiefe).squareRoot() + ende)
    }

    /// Schriftgröße, bei der die Marke samt Haken auf ihren Teller passt.
    func markenschrift(_ wort: String, _ stufe: Hunger, wunsch: CGFloat) -> CGFloat {
        var groesse: CGFloat = min(wunsch, 23)
        while groesse > 9 {
            let schrift = UIFont.systemFont(ofSize: groesse, weight: .semibold)
            let text: CGFloat = (wort as NSString).size(withAttributes: [.font: schrift]).width
            let breite: CGFloat = text * 1.02 + groesse * Wahlmarke.zugabe
            if breite <= markenbreite(stufe, hoehe: groesse * Wahlmarke.hoehe) { break }
            groesse -= 0.5
        }
        return groesse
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

/// Beschriftung eines Tellers als Wahlknopf: gewählt schwarz gefüllt mit Haken vor dem Wort, sonst weiß mit Umriss.
/// Die Farben sind fest, denn sie liegt auch im Dunkeln auf weißem Porzellan. Alle Maße im Verhältnis zur Schrift.
struct Wahlmarke: View {
    static let hoehe: CGFloat = 1.65
    /// Breite neben dem Wort: Rand links und rechts, Haken und Abstand.
    static let zugabe: CGFloat = 2 * rand + haken + abstand
    private static let rand: CGFloat = 0.5
    private static let haken: CGFloat = 0.8
    private static let abstand: CGFloat = 0.25

    let wort: String
    let groesse: CGFloat
    let gewaehlt: Bool

    var body: some View {
        HStack(spacing: groesse * Self.abstand) {
            if gewaehlt {
                Image(systemName: "checkmark")
                    .font(.system(size: groesse * 0.72, weight: .bold))
                    .frame(width: groesse * Self.haken)
            }
            Text(wort)
                .font(.system(size: groesse, weight: .semibold))
                .lineLimit(1)
                .fixedSize()
        }
        .foregroundStyle(gewaehlt ? Color.white : Farbe.schwarz)
        .padding(.horizontal, groesse * Self.rand)
        .frame(height: groesse * Self.hoehe)
        .background(gewaehlt ? Farbe.schwarz : Color.white, in: Capsule())
        .overlay { Capsule().strokeBorder(Farbe.schwarz.opacity(gewaehlt ? 1 : 0.6), lineWidth: 1.5) }
    }
}

/// Das Gedeck auf dem Tuch: Antippen wählt den Hunger.
struct Gedeck: View {
    /// Die Schrift wächst mit, aber nur so weit, wie die Marke auf ihren Teller passt.
    @ScaledMetric(relativeTo: .body) private var wortgroesse: CGFloat = 17
    let hunger: Hunger
    let onChoose: (Hunger) -> Void

    var body: some View {
        GeometryReader { geo in
            let masse = Gedeckmasse(geo.size)
            ZStack {
                Tischtuch()
                Besteck(durchmesser: masse.gross, anteil: 0.7, luft: 7)
                ForEach(Gedeckmasse.stapel) { stufe in
                    teller(stufe, masse)
                }
                // Über allen Tellern, damit kein Schatten darauf fällt. Der Tipp geht an den Teller darunter.
                ForEach(Gedeckmasse.stapel) { stufe in
                    marke(stufe, masse)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .clipped()
        .accessibilityElement(children: .contain)
    }

    private func schrift(_ stufe: Hunger, _ masse: Gedeckmasse) -> CGFloat {
        masse.markenschrift(stufe.tellerwort, stufe, wunsch: wortgroesse)
    }

    private func lage(_ stufe: Hunger, _ masse: Gedeckmasse) -> CGFloat {
        masse.markenlage(stufe, hoehe: schrift(stufe, masse) * Wahlmarke.hoehe)
    }

    private func teller(_ stufe: Hunger, _ masse: Gedeckmasse) -> some View {
        let durchmesser: CGFloat = masse.durchmesser(stufe)
        let tippstelle: CGFloat = 0.5 + lage(stufe, masse) / durchmesser
        return Button { onChoose(stufe) } label: {
            Gedeckteller(durchmesser: durchmesser, ring: stufe == hunger ? masse.ring(stufe) : nil)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("table.hunger.a11y", stufe.title))
        .accessibilityAddTraits(stufe == hunger ? .isSelected : [])
        // Die Mitte aller Teller ist der kleinste: Ausgelöst wird darum dort, wo das Wort steht.
        .accessibilityActivationPoint(UnitPoint(x: 0.5, y: tippstelle))
        // Vorgelesen wird von wenig nach viel.
        .accessibilitySortPriority(Double(Gedeckmasse.stapel.firstIndex(of: stufe) ?? 0))
        .accessibilityIdentifier("table.plate.\(stufe.rawValue)")
    }

    private func marke(_ stufe: Hunger, _ masse: Gedeckmasse) -> some View {
        Wahlmarke(wort: stufe.tellerwort, groesse: schrift(stufe, masse), gewaehlt: stufe == hunger)
            .offset(y: lage(stufe, masse))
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
