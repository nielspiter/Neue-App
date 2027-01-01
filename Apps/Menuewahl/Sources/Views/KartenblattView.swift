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

/// Maße der Karte je Bildschirmhöhe, damit Karte, Allergiesatz, Knopf und Zeilen ohne Rollen zu sehen sind.
struct Kartenmasse: Equatable {
    /// Rand zwischen Tuch und Karte.
    let seite: CGFloat
    let oben: CGFloat
    /// Rand in der Karte.
    let innen: CGFloat
    let teller: CGFloat
    let name: CGFloat
    /// Höhe einer grauen Zeile.
    let zeile: CGFloat
    /// Andere Gerichte der Karte; „und 10 weitere“ kommt dazu.
    let gerichte: Int

    static func fuer(hoehe: CGFloat) -> Kartenmasse {
        if hoehe < 750 { return Kartenmasse(seite: 30, oben: 18, innen: 16, teller: 108, name: 21, zeile: 22, gerichte: 1) }
        if hoehe < 880 { return Kartenmasse(seite: 34, oben: 20, innen: 20, teller: 120, name: 23, zeile: 24, gerichte: 2) }
        return Kartenmasse(seite: 34, oben: 25, innen: 20, teller: 148, name: 23, zeile: 25, gerichte: 2)
    }
}

/// Seite aus Blöcken untereinander: Titel, Tuch mit Karte, Allergiesatz, Knopf, zwei leise Zeilen. Das Tuch nimmt ein Stück des freien Platzes;
/// reicht der Platz nicht, beginnt eine sonst halb verdeckte Zeile erst unter dem Ausschnitt (wie `WholeBlocks`).
struct Tischseite: Layout {
    let ausschnitt: CGFloat
    /// So viel höher als nötig darf das Tuch (Block Nummer 1) werden.
    static let dehnung: CGFloat = 60
    /// Der Kern hält unten 72 Punkt frei, die Menüleiste ist aber nur gut 50 hoch: So viel ist unter dem Ausschnitt noch zu sehen.
    /// Was nicht mehr passt, beginnt erst darunter.
    static let sichtbarDarunter: CGFloat = 24

    static func hoehen(_ bloecke: [CGFloat], ausschnitt: CGFloat) -> [CGFloat] {
        guard bloecke.count > 1 else { return bloecke }
        var ergebnis = bloecke
        let rest: CGFloat = ausschnitt - bloecke.reduce(0, +)
        ergebnis[1] += min(max(rest, 0), dehnung)
        return ergebnis
    }

    private func blockhoehen(_ subviews: Subviews, breite: CGFloat?) -> [CGFloat] {
        let vorschlag = ProposedViewSize(width: breite, height: nil)
        let bloecke: [CGFloat] = subviews.map { $0.sizeThatFits(vorschlag).height }
        return Self.hoehen(bloecke, ausschnitt: ausschnitt)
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

/// Vier Ecken eines Kamerasuchers um die Karte.
private struct Sucherecken: Shape {
    func path(in rect: CGRect) -> Path {
        let arm: CGFloat = 25
        let radius: CGFloat = 8
        var path = Path()
        for rechts in [false, true] {
            for unten in [false, true] {
                let x: CGFloat = rechts ? rect.maxX : rect.minX
                let y: CGFloat = unten ? rect.maxY : rect.minY
                let dx: CGFloat = rechts ? -1 : 1
                let dy: CGFloat = unten ? -1 : 1
                path.move(to: CGPoint(x: x, y: y + dy * arm))
                path.addLine(to: CGPoint(x: x, y: y + dy * radius))
                path.addQuadCurve(to: CGPoint(x: x + dx * radius, y: y), control: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + dx * arm, y: y))
            }
        }
        return path
    }
}

/// Die zuletzt gelesene Speisekarte auf dem Tuch: Lokal, das beste Gericht groß, seine Nachbarn klein.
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
            .overlay {
                Sucherecken()
                    .stroke(Farbe.tinte, style: StrokeStyle(lineWidth: 3, lineCap: .butt, lineJoin: .round))
                    .padding(-10)
            }
            .padding(.vertical, masse.oben)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { Tischtuch() }
            .clipped()
            .contentShape(Rectangle())
    }

    private var karte: some View {
        let nachbarn: Kartenblatt.Nachbarn = blatt.nachbarn(masse.gerichte)
        let hatUnten: Bool = !nachbarn.nachher.isEmpty || nachbarn.weitere > 0
        return VStack(alignment: .leading, spacing: 0) {
            kopf
                .padding(.horizontal, masse.innen)
                .padding(.top, masse.innen * 0.7)
                .padding(.bottom, 8)
            Haarlinie().padding(.horizontal, masse.innen)
            if !nachbarn.vorher.isEmpty {
                zeilen(nachbarn.vorher, weitere: 0)
                balken
            }
            gericht
            if hatUnten {
                balken
                zeilen(nachbarn.nachher, weitere: nachbarn.weitere).padding(.bottom, 4)
            }
        }
    }

    private var balken: some View { Rectangle().fill(Farbe.schwarz).frame(height: 2) }

    private var kopf: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(blatt.herkunft)
                .font(.body.weight(.semibold))
                .foregroundStyle(Farbe.schwarz)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if blatt.istBeispiel {
                Beispielmarke()
            } else {
                Pfeil()
            }
        }
    }

    private func zeilen(_ namen: [String], weitere: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(namen.indices, id: \.self) { index in zeile(namen[index]) }
            if weitere > 0 { zeile(T("table.more", weitere)) }
        }
        .padding(.horizontal, masse.innen)
        .padding(.vertical, 5)
    }

    private func zeile(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Farbe.kartengrau)
            .lineLimit(1)
            .frame(maxWidth: .infinity, minHeight: masse.zeile, alignment: .leading)
    }

    private var gericht: some View {
        HStack(alignment: .center, spacing: Self.bildrand) {
            angaben.frame(width: textbreite, alignment: .leading)
            if let bild = blatt.bild {
                VStack(spacing: 4) {
                    Speiseteller(bild: bild, durchmesser: masse.teller)
                    // Beim Beispiel steht schon oben an der Karte „Beispiel“.
                    if !blatt.istBeispiel {
                        Text(T("bild.symbol"))
                            .font(.footnote)
                            .foregroundStyle(Farbe.kartengrau)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .dynamicTypeSize(...DynamicTypeSize.large)
                    }
                }
                .frame(width: masse.teller)
            }
        }
        .padding(.leading, masse.innen)
        .padding(.vertical, blatt.bild == nil ? 14 : 8)
    }

    private var angaben: some View {
        let wunsch: CGFloat = masse.name * mass * (blatt.name.count > 40 ? 0.85 : 1)
        let groesse: CGFloat = Tellertext.passend(blatt.name, groesse: wunsch, breite: textbreite * 0.94)
        return VStack(alignment: .leading, spacing: 2) {
            Text(blatt.name)
                .font(.system(size: groesse, weight: .semibold))
                .tracking(-0.012 * groesse)
                .foregroundStyle(Farbe.schwarz)
            if let original = blatt.original {
                Text(original).font(.subheadline).foregroundStyle(Farbe.kartengrau)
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
            if blatt.istBeispiel {
                Beispielmarke().dynamicTypeSize(...DynamicTypeSize.accessibility1)
            } else {
                Text(blatt.herkunft).font(.body).foregroundStyle(Farbe.kartengrau).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            // Seitenrand 20 und Kartenrand 16 auf beiden Seiten; kein Wort bricht.
            Text(blatt.name)
                .font(.system(size: Tellertext.passend(blatt.name, groesse: min(namensgroesse, 38), breite: (UIScreen.main.bounds.width - 72) * 0.94), weight: .semibold))
            if let nachfrage = blatt.nachfrage {
                (Text(Image(systemName: "exclamationmark.triangle")) + Text(verbatim: " " + nachfrage)).font(.body.weight(.semibold))
            }
            if let urteil = blatt.urteil { Text(urteil).font(.body) }
            if let angabe = blatt.angabe { Text(angabe).font(.body) }
            if blatt.istBeispiel { Text(blatt.ort).font(.body).foregroundStyle(Farbe.kartengrau) }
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
    /// „Zuletzt bei Trattoria da Lucia“: Unter der Frage nach heute muss klar sein, dass die Karte vom letzten Besuch ist.
    var herkunft: String { istBeispiel ? ort : T("table.last", ort) }

    /// Zum Vorlesen: erst was es ist, dann Gericht, Nachfrage und Urteil.
    func vorgelesen(tag: String) -> String {
        let anfang: String = istBeispiel ? T("example.label") + ": " + ort : herkunft + ", " + tag
        let teile: [String?] = [anfang, name, original, nachfrage, urteil, angabe]
        return teile.compactMap { $0 }.joined(separator: ". ")
    }
}
