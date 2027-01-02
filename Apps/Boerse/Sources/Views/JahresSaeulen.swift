import SwiftUI

/// Erträge in der neuen Gestaltung (`LookVariant.bold`): zwölf Säulen, eine je Monat, alle im selben Maßstab und ohne Mindesthöhe. Die
/// Über jeder steht, was im Monat ankam, auf ganze Euro; auf den Cent genau steht es bei den Gutschriften darunter. Nach dem Vorjahr Mögliches ist
/// gestrichelt und steht mit Monat und Betrag darunter, denn eine Gutschrift gibt es dazu noch nicht.
struct JahresSaeulen: View {
    let werte: [Double]
    let moeglich: [Double]
    /// Ganze Monatsnamen, für VoiceOver und die Zeilen des Möglichen.
    let namen: [String]
    /// „J“, „F“, „M“ …
    let kuerzel: [String]

    @Environment(\.kantenZugabe) private var zugabe

    private var grundhoehe: CGFloat { Geraet.klein ? 52 : 84 }
    private var hoehe: CGFloat { grundhoehe + zugabe }
    private static let wortHoehe: CGFloat = 20

    /// Höhe einer Säule, ohne Mindesthöhe.
    static func saeule(_ betrag: Double, groesster: Double, hoehe: CGFloat) -> CGFloat {
        hoehe * CGFloat(MonatsBalken.anteil(betrag, groesster: groesster))
    }

    /// Was über einer Säule steht: „17 €“, ab tausend ohne Währung, weil sie schon an der großen Zahl steht. Nie eine Null, wo etwas ankam.
    static func wort(_ betrag: Double, groesster: Double) -> String {
        if BetraegeAusblenden.aktiv { return "" }
        if betrag < 0.5 { return "< 1" }
        return groesster < 999.5 ? betrag.geldGanz : betrag.formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale))
    }

    /// Größte Schrift, bei der sich zwei Beträge nebeneinander nicht berühren. `mitten`: Mitte jeder Säule.
    static func schrift(_ worte: [String], mitten: [CGFloat], breite: CGFloat) -> CGFloat {
        for punkt in [14, 13, 12, 11, 10] as [CGFloat] {
            let weiten: [CGFloat] = worte.map { weite($0, punkt) }
            let links: [CGFloat] = zip(mitten, weiten).map { betragLinks(mitte: $0, weite: $1, breite: breite) }
            let frei: Bool = links.indices.dropFirst().allSatisfy { links[$0] - links[$0 - 1] - weiten[$0 - 1] >= 3 }
            if frei { return punkt }
        }
        return 9
    }

    static func weite(_ wort: String, _ punkt: CGFloat) -> CGFloat {
        (wort as NSString).size(withAttributes: [.font: Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, punkt))]).width.rounded(.up) + 1
    }

    /// Linke Kante eines Betrags: mittig über seiner Säule, aber nie über den Rand hinaus.
    static func betragLinks(mitte: CGFloat, weite: CGFloat, breite: CGFloat) -> CGFloat {
        max(0, min(mitte - weite / 2, breite - weite))
    }

    var body: some View {
        let zeilen: [MonatsBalken.Zeile] = MonatsBalken.zeilen(werte: werte, moeglich: moeglich)
        if let hoechste = zeilen.max(by: { $0.betrag < $1.betrag }) {
            VStack(alignment: .leading, spacing: 0) {
                diagramm(zeilen, hoechste)
                monate(zeilen)
                let offen: [MonatsBalken.Zeile] = zeilen.filter(\.moeglich)
                if !offen.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(offen) { zeile in moeglicheZeile(zeile) }
                    }
                    .padding(.top, 14)
                }
            }
            .padding(.top, 12)
        }
    }

    private func diagramm(_ zeilen: [MonatsBalken.Zeile], _ hoechste: MonatsBalken.Zeile) -> some View {
        GeometryReader { geo in
            let spalte: CGFloat = geo.size.width / 12
            let worte: [String] = zeilen.map { Self.wort($0.betrag, groesster: hoechste.betrag) }
            let mitten: [CGFloat] = zeilen.map { spalte * (CGFloat($0.id) + 0.5) }
            let punkt: CGFloat = Self.schrift(worte, mitten: mitten, breite: geo.size.width)
            ZStack(alignment: .topLeading) {
                ForEach(Array(zeilen.enumerated()), id: \.element.id) { i, zeile in
                    let h: CGFloat = Self.saeule(zeile.betrag, groesster: hoechste.betrag, hoehe: hoehe)
                    saeule(zeile, hoehe: h)
                        .frame(width: spalte * 0.64, height: h)
                        .offset(x: spalte * (CGFloat(zeile.id) + 0.18), y: Self.wortHoehe + hoehe - h)
                    Text(worte[i])
                        .font(.custom("Figtree-SemiBold", fixedSize: punkt)).monospacedDigit()
                        .foregroundStyle(zeile.moeglich ? stil.gedaempft : stil.tinte)
                        .lineLimit(1).fixedSize()
                        .frame(height: Self.wortHoehe - 2, alignment: .bottom)
                        .offset(x: Self.betragLinks(mitte: mitten[i], weite: Self.weite(worte[i], punkt), breite: geo.size.width), y: hoehe - h)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .frame(height: Self.wortHoehe + hoehe)
        .bildkante(grundhoehe: Self.wortHoehe + grundhoehe)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func saeule(_ zeile: MonatsBalken.Zeile, hoehe: CGFloat) -> some View {
        let form = UnevenRoundedRectangle(topLeadingRadius: min(3, hoehe / 2), bottomLeadingRadius: 0, bottomTrailingRadius: 0,
                                          topTrailingRadius: min(3, hoehe / 2), style: .continuous)
        if zeile.moeglich {
            form.strokeBorder(stil.akzent, style: StrokeStyle(lineWidth: 1, dash: stil.belegStrich))
        } else {
            form.fill(stil.akzent)
        }
    }

    /// Grundlinie und Monate; Monate mit Zahlung kräftig. Vorgelesen wird jeder Monat mit Zahlung und seinem Betrag.
    private func monate(_ zeilen: [MonatsBalken.Zeile]) -> some View {
        VStack(spacing: 4) {
            Rectangle().fill(stil.pfeil).frame(height: 1)
            HStack(spacing: 0) {
                ForEach(0..<12, id: \.self) { monat in
                    let zeile: MonatsBalken.Zeile? = zeilen.first { $0.id == monat }
                    Text(kuerzel.indices.contains(monat) ? kuerzel[monat] : String(monat + 1))
                        .font(zeile == nil ? stil.zeile : stil.zeileStark)
                        .foregroundStyle(zeile == nil ? stil.gedaempft : stil.tinte)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel(zeile.map { vorgelesen($0) } ?? "")
                        .accessibilityHidden(zeile == nil)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }

    private func vorgelesen(_ zeile: MonatsBalken.Zeile) -> String {
        let teile: [String?] = [name(zeile), zeile.betrag.geld, zeile.moeglich ? T("payouts.possible.note") : nil]
        return teile.compactMap { $0 }.joined(separator: ", ")
    }

    private func name(_ zeile: MonatsBalken.Zeile) -> String { namen.indices.contains(zeile.id) ? namen[zeile.id] : "" }

    /// VoiceOver nennt den Betrag schon am Monat.
    private func moeglicheZeile(_ zeile: MonatsBalken.Zeile) -> some View {
        FlexZeile(knapp: true) {
            Text(name(zeile))
            FlexLuecke()
            Text(zeile.betrag.geld).monospacedDigit()
        }
        .font(stil.zeile)
        .foregroundStyle(stil.gedaempft)
        .accessibilityHidden(true)
    }
}
