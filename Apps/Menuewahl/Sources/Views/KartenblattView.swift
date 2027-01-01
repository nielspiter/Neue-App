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

/// Maße der Beispielkarte je Bildschirmhöhe, damit Karte, Allergiesatz, Knopf und Zeilen ohne Rollen zu sehen sind.
struct Kartenmasse: Equatable {
    /// Rand zwischen Tuch und Karte.
    let seite: CGFloat
    let oben: CGFloat
    /// Rand in der Karte.
    let innen: CGFloat
    let teller: CGFloat
    let name: CGFloat
    /// Luft über und unter dem Gericht.
    var luft: CGFloat = 8

    static func beispiel(hoehe: CGFloat) -> Kartenmasse {
        if hoehe < 750 { return Kartenmasse(seite: 22, oben: 18, innen: 16, teller: 122, name: 22, luft: 12) }
        if hoehe < 880 { return Kartenmasse(seite: 22, oben: 22, innen: 20, teller: 130, name: 23, luft: 16) }
        return Kartenmasse(seite: 26, oben: 30, innen: 20, teller: 160, name: 24, luft: 22)
    }
}

/// Seite aus Blöcken untereinander, einer davon ist das Tuch. Es nimmt ein Stück des freien Platzes;
/// reicht der Platz nicht, beginnt eine sonst halb verdeckte Zeile erst unter dem Ausschnitt (wie `WholeBlocks`).
struct Tischseite: Layout {
    let ausschnitt: CGFloat
    /// Welcher Block das Tuch ist.
    var tuch: Int = 1
    /// So viel höher als nötig darf das Tuch werden.
    static let dehnung: CGFloat = 60
    /// Mit Besuchen wächst es kaum: Kamera-Knopf und Liste sollen möglichst weit oben stehen.
    static let dehnungMitBesuch: CGFloat = 40
    var hoechstens: CGFloat = Self.dehnung
    /// Der Kern hält unten 72 Punkt frei, die Menüleiste ist aber nur gut 50 hoch: So viel ist unter dem Ausschnitt noch zu sehen.
    /// Was nicht mehr passt, beginnt erst darunter.
    static let sichtbarDarunter: CGFloat = 24

    static func hoehen(_ bloecke: [CGFloat], ausschnitt: CGFloat, tuch: Int = 1, hoechstens: CGFloat = Self.dehnung) -> [CGFloat] {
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

/// Die weiße Karte auf dem Tuch, solange es noch keinen Besuch gibt: ein Beispiel mit einem einzigen Gericht, nur zum Ansehen.
struct KartenblattView: View {
    @ScaledMetric(relativeTo: .body) private var schriftmass: CGFloat = 1
    let blatt: Kartenblatt
    let masse: Kartenmasse
    /// Breite der ganzen Seite.
    let seitenbreite: CGFloat

    private var kartenbreite: CGFloat { seitenbreite - 2 * masse.seite }
    private var mass: CGFloat { min(schriftmass, 1.3) }
    private static let bildrand: CGFloat = 10

    /// Platz für Name und Urteil neben dem Teller; ohne Bild die ganze Breite.
    private var textbreite: CGFloat {
        let innen: CGFloat = kartenbreite - 2 * masse.innen
        guard blatt.bild != nil else { return innen }
        return kartenbreite - masse.innen - masse.teller - 2 * Self.bildrand
    }

    var body: some View {
        karte
            .frame(width: kartenbreite)
            .background {
                Rectangle()
                    .fill(.white)
                    .shadow(color: Farbe.schatten.opacity(0.18), radius: 1.5, y: 1)
                    .shadow(color: Farbe.schatten.opacity(0.16), radius: 11, y: 8)
            }
            // Die Karte ist auch im Dunkeln weiß, ihre Schrift also immer dunkel.
            .environment(\.colorScheme, .light)
            .padding(.vertical, masse.oben)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Tischtuch() }
            .clipped()
            .contentShape(Rectangle())
    }

    private var karte: some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf
                .padding(.horizontal, masse.innen)
                .padding(.top, masse.innen * 0.7)
                .padding(.bottom, 8)
            Haarlinie().padding(.horizontal, masse.innen)
            gericht
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(T("table.card.example"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Farbe.schwarz)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(blatt.ort)
                    .font(.subheadline)
                    .foregroundStyle(Farbe.kartengrau)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Beispielmarke()
            }
        }
    }

    private var gericht: some View {
        HStack(alignment: .center, spacing: Self.bildrand) {
            angaben.frame(width: textbreite, alignment: .leading)
            if let bild = blatt.bild {
                // Oben an der Karte steht schon „Beispiel“.
                Speiseteller(bild: bild, durchmesser: masse.teller)
            }
        }
        .padding(.leading, masse.innen)
        .padding(.vertical, blatt.bild == nil ? max(14, masse.luft) : masse.luft)
    }

    private var angaben: some View {
        let wunsch: CGFloat = masse.name * mass * (blatt.name.count > 40 ? 0.85 : 1)
        let groesse: CGFloat = Tellertext.passend(blatt.name, groesse: wunsch, breite: textbreite * 0.94)
        return VStack(alignment: .leading, spacing: 2) {
            Text(blatt.rolle).font(.footnote).foregroundStyle(Farbe.kartengrau)
            Text(blatt.name)
                .font(.system(size: groesse, weight: .semibold))
                .tracking(-0.012 * groesse)
                .foregroundStyle(Farbe.schwarz)
            if let original = blatt.original {
                Text(original).font(originalschrift(original)).foregroundStyle(Farbe.kartengrau)
            }
            if let nachfrage = blatt.nachfrage {
                satz(nachfrage, zeichen: "exclamationmark.triangle", gewicht: .semibold).padding(.top, 5)
            }
            if let urteil = blatt.urteil {
                satz(urteil, zeichen: blatt.zeigtHaken ? "checkmark.circle.fill" : nil, gewicht: blatt.zeigtHaken ? .semibold : .regular)
                    .padding(.top, blatt.nachfrage == nil ? 5 : 1)
            }
            if let angabe = blatt.angabe { satz(angabe, zeichen: nil, gewicht: .regular) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Der Name im Original bleibt in einer Zeile, notfalls etwas kleiner. Gemessen wird halbfett, also mit etwas Luft.
    private func originalschrift(_ original: String) -> Font {
        .system(size: Zeilenmass.groesse([original], wunsch: 15 * mass, breite: textbreite * 0.98, kleinste: 12))
    }

    /// Nachfrage oder Urteil: nie gekürzt, und so groß, dass kein Wort bricht.
    private func satz(_ text: String, zeichen: String?, gewicht: Font.Weight) -> some View {
        let platz: CGFloat = (textbreite - (zeichen == nil ? 0 : 24 * mass)) * 0.94
        let groesse: CGFloat = Tellertext.passend(text, groesse: 15 * mass, breite: platz)
        return HStack(alignment: .firstTextBaseline, spacing: 5) {
            if let zeichen { Image(systemName: zeichen) }
            Text(text)
        }
        .font(.system(size: groesse, weight: gewicht))
        .foregroundStyle(Farbe.schwarz)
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

/// Dieselbe Karte in den Bedienungshilfen-Schriftgrößen: nur Worte, Gericht und Nachfrage zuerst.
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
