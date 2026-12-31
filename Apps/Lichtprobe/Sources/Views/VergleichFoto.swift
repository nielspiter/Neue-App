import SwiftUI
import UIKit
import PhotoCore

/// Original und Vorschlag übereinander, geteilt durch eine ziehbare Linie. Links steht das Original, rechts der Vorschlag.
/// Die schiefe Horizontlinie links und die waagrechte rechts enden immer an der Kante.
struct VergleichFoto: View {
    let original: UIImage
    let vorschlag: UIImage
    /// Lage der Linie, 0 = nur Vorschlag, 1 = nur Original.
    @Binding var kante: CGFloat
    /// Nur, wenn der Horizont ein Befund ist.
    var horizont: Horizont?
    /// Nur, wenn das Gesicht im Schatten liegt (0…1, Ursprung unten links).
    var gesicht: CGRect?
    /// Gerichtet: keine Linien, kein Griff, keine Marken mehr.
    var ruhig = false
    /// Reicht die Fläche bis unter die Uhr? Dann beginnt die Linie erst darunter.
    var unterUhr = true
    var marken: (links: String, rechts: String) = (links: T("streifen.original"), rechts: T("streifen.mitte"))
    /// Füllt die Fläche, statt das ganze Foto zu zeigen (nur Bezahlseite, nie das geprüfte Foto).
    var fuellt = false
    /// Nur der Griff bewegt die Linie: für Seiten und Listen, auf denen das Foto beim Rollen nicht stören darf.
    var nurGriff = false
    /// Zum Vorlesen, wenn es nichts zu vergleichen gibt.
    var beschreibung = T("streifen.original")

    @Environment(\.dynamicTypeSize) private var schrift

    static let bereich: ClosedRange<CGFloat> = 0.08...0.92

    /// Gleiches Seitenverhältnis, bis auf das Runden auf ganze Bildpunkte.
    nonisolated static func gleicheForm(_ a: CGSize, _ b: CGSize) -> Bool {
        guard a.height > 0, b.height > 0 else { return true }
        return abs(a.width / a.height - b.width / b.height) < 0.01
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let rahmen = fuellt ? FotoMass.gefuellt(original.size, in: geo.size) : FotoMass.eingepasst(original.size, in: geo.size)
            let x = kante * w
            // Nach Zuschneiden oder Entzerren hat das Ergebnis eine andere Form: Dann darf das Original nicht daneben hervorschauen.
            let andereForm = !fuellt && !Self.gleicheForm(original.size, vorschlag.size)
            ZStack(alignment: .topLeading) {
                bild(original, geo.size)
                    .mask(alignment: .leading) { Rectangle().frame(width: max(0, andereForm ? x : w)) }
                if vorschlag !== original {
                    bild(vorschlag, geo.size)
                        .mask(alignment: .trailing) { Rectangle().frame(width: max(0, w - x)) }
                }
                zeichnungen(rahmen, geo.size)
                Rectangle()
                    .fill(.white)
                    .frame(width: 2, height: h)
                    .weicherAnfang(ab: obenFrei)
                    .offset(x: x - 1)
                    .opacity(ruhig ? 0 : 1)
                if !grosseSchrift {
                    marke(marken.links, platz: x, .bottomLeading, geo.size)
                    marke(marken.rechts, platz: w - x, .bottomTrailing, geo.size)
                }
                Griff()
                    .gesture(ziehen(w))
                    .position(x: x, y: fuellt ? h * 0.6 : griffHoehe(rahmen))
                    .opacity(ruhig ? 0 : 1)
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
            // Neben dem Rollen der Seite; nur waagrechtes Ziehen bewegt die Linie.
            .simultaneousGesture(ziehen(w, nurQuer: true), including: nurGriff ? .subviews : .all)
        }
        .coordinateSpace(name: "vergleich")
        .accessibilityElement()
        .accessibilityLabel(ruhig ? beschreibung : T("vergleich.name"))
        .accessibilityValue(ruhig ? "" : "\(marken.links) \(Int((kante * 100).rounded())) %")
        .accessibilityAdjustableAction { richtung in
            guard !ruhig else { return }
            setze(kante + (richtung == .increment ? 0.1 : -0.1))
        }
    }

    private var grosseSchrift: Bool { schrift.isAccessibilitySize }
    private var obenFrei: CGFloat { unterUhr ? 58 : 0 }

    @ViewBuilder
    private func bild(_ b: UIImage, _ groesse: CGSize) -> some View {
        if fuellt {
            let r = FotoMass.gefuellt(b.size, in: groesse)
            Image(uiImage: b).resizable()
                .frame(width: r.width, height: r.height)
                .frame(width: groesse.width, height: groesse.height)
                .clipped()
        } else {
            FotoGanz(bild: b, groesse: groesse)
        }
    }

    private func setze(_ neu: CGFloat) { kante = min(Self.bereich.upperBound, max(Self.bereich.lowerBound, neu)) }

    private func ziehen(_ w: CGFloat, nurQuer: Bool = false) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named("vergleich")).onChanged { wert in
            guard !ruhig, w > 0, !nurQuer || abs(wert.translation.width) > abs(wert.translation.height) else { return }
            setze(wert.location.x / w)
        }
    }

    /// Hoch oben im Hochformat, unten im Querformat, nie auf Horizont oder Gesicht.
    private func griffHoehe(_ r: CGRect) -> CGFloat {
        let quer = original.size.width >= original.size.height
        let plaetze: [CGFloat] = quer ? [0.68, 0.36, 0.85, 0.2] : [0.36, 0.72, 0.24, 0.85]
        let frei = plaetze.first { anteil in
            let y = r.minY + anteil * r.height
            if let horizont, abs(y - r.minY - CGFloat(horizont.lage) * r.height) < 34 { return false }
            if let gesicht {
                let oben = r.minY + (1 - gesicht.maxY) * r.height, unten = r.minY + (1 - gesicht.minY) * r.height
                if y > oben - 34, y < unten + 34 { return false }
            }
            return true
        }
        return r.minY + (frei ?? plaetze[0]) * r.height
    }

    // MARK: Marken

    /// Wird die eigene Seite schmaler als die Marke mit ihrem Rand, verschwindet die Marke.
    private func marke(_ text: String, platz: CGFloat, _ ecke: Alignment, _ groesse: CGSize) -> some View {
        FotoMarke(text: text)
            .padding(12)
            .frame(width: groesse.width, height: groesse.height, alignment: ecke)
            .opacity(ruhig || platz < Self.markenBreite(text) + 18 ? 0 : 1)
            .allowsHitTesting(false)
    }

    static func markenBreite(_ text: String) -> CGFloat {
        let schrift = UIFontMetrics(forTextStyle: .subheadline).scaledFont(for: .systemFont(ofSize: 15, weight: .semibold), maximumPointSize: 23)
        return (text as NSString).size(withAttributes: [.font: schrift]).width.rounded(.up) + 22
    }

    // MARK: Linien

    /// Liegt der Horizont auf Höhe des Zurück-Knopfs? `r` = Lage des Fotos ab dem oberen Bildschirmrand.
    nonisolated static func amKnopf(_ h: Horizont, _ r: CGRect) -> Bool {
        let y = r.minY + CGFloat(h.lage) * r.height + (r.width / 2 - 38) * CGFloat(tan(h.grad * Double.pi / 180))
        return y > 50 && y < 122
    }

    private func zeichnungen(_ r: CGRect, _ groesse: CGSize) -> some View {
        let x = kante * groesse.width
        return ZStack(alignment: .topLeading) {
            if let horizont {
                HorizontLinie(horizont: horizont, rahmen: r, von: unterUhr && Self.amKnopf(horizont, r) ? 72 : 0, bis: x - 4, gerade: false)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                HorizontLinie(horizont: horizont, rahmen: r, von: x + 4, bis: groesse.width, gerade: true)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            if let g = gesicht {
                Ellipse()
                    .stroke(Color.white, lineWidth: 2)
                    .frame(width: g.width * r.width * 1.25, height: g.height * r.height * 1.35)
                    .position(x: r.minX + g.midX * r.width, y: r.minY + (1 - g.midY) * r.height)
                    .frame(width: groesse.width, height: groesse.height)
                    .mask(alignment: .leading) { Rectangle().frame(width: max(0, x - 4)) }
            }
        }
        .shadow(color: .black.opacity(0.5), radius: 1.5)
        .opacity(ruhig ? 0 : 1)
        .allowsHitTesting(false)
    }
}

/// Das ganze Original, klein über dem gerichteten Foto (`LookVariant.bold`): mit dem schiefen Horizont oder dem Gesicht im Schatten darin.
struct KleinesOriginal: View {
    let bild: UIImage
    /// Nur, wenn der Horizont ein Befund ist.
    var horizont: Horizont?
    /// Nur, wenn das Gesicht im Schatten liegt (0…1, Ursprung unten links).
    var gesicht: CGRect?
    let groesse: CGSize

    /// Weißer Rand rundum, außerhalb von `groesse`.
    static let rand: CGFloat = 3

    var body: some View {
        Image(uiImage: bild).resizable()
            .frame(width: groesse.width, height: groesse.height)
            .overlay { linien }
            .overlay {
                // Das Wort bleibt auch auf einem hellen Foto lesbar.
                LinearGradient(colors: [.black.opacity(0), .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottom) {
                Text(T("streifen.original"))
                    .schrift(.marke)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge) // steht fest in seinem Bild
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 4)
                    .padding(.bottom, groesse.height < 80 ? 3 : 8)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(Self.rand)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 12 + Self.rand, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
            .accessibilityHidden(true)
    }

    private var linien: some View {
        let rahmen = CGRect(origin: .zero, size: groesse)
        return ZStack(alignment: .topLeading) {
            if let horizont {
                HorizontLinie(horizont: horizont, rahmen: rahmen, von: 0, bis: groesse.width, gerade: false)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            if let g = gesicht {
                Ellipse()
                    .stroke(Color.white, lineWidth: 1.5)
                    .frame(width: g.width * groesse.width * 1.25, height: g.height * groesse.height * 1.35)
                    .position(x: g.midX * groesse.width, y: (1 - g.midY) * groesse.height)
            }
        }
        .frame(width: groesse.width, height: groesse.height)
    }
}

/// Durchsichtige Fläche: Solange der Finger liegt, meldet sie `true`. Rollt die Seite, lässt sie los.
struct HaltenFlaeche: View {
    let halten: (Bool) -> Void

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: halten)
    }
}

/// Der Horizont als Linie zwischen zwei Stellen, nur dort, wo er wirklich zu sehen ist (vor Personen und Dingen bleibt eine Lücke).
struct HorizontLinie: Shape {
    let horizont: Horizont
    let rahmen: CGRect
    let von: CGFloat
    let bis: CGFloat
    /// Nach dem Drehen: waagrecht, auf der Höhe, auf der er dann liegt.
    let gerade: Bool

    func path(in _: CGRect) -> Path {
        Path { p in
            for stueck in Self.stuecke(horizont, rahmen: rahmen, von: von, bis: bis) {
                p.move(to: CGPoint(x: stueck.lowerBound, y: hoehe(stueck.lowerBound)))
                p.addLine(to: CGPoint(x: stueck.upperBound, y: hoehe(stueck.upperBound)))
            }
        }
    }

    private func hoehe(_ x: CGFloat) -> CGFloat {
        if gerade { return rahmen.minY + Self.geradeLage(horizont, seiten: rahmen.size) * rahmen.height }
        let steigung = CGFloat(tan(horizont.grad * Double.pi / 180))
        return rahmen.minY + CGFloat(horizont.lage) * rahmen.height - (x - rahmen.midX) * steigung
    }

    /// Zusammenhängende sichtbare Stücke, beschnitten auf `von…bis`.
    nonisolated static func stuecke(_ h: Horizont, rahmen: CGRect, von: CGFloat, bis: CGFloat) -> [ClosedRange<CGFloat>] {
        let feld = rahmen.width / CGFloat(max(1, h.abschnitte.count))
        var liste: [ClosedRange<CGFloat>] = []
        var i = 0
        while i < h.abschnitte.count {
            guard h.abschnitte[i] else { i += 1; continue }
            var j = i
            while j < h.abschnitte.count, h.abschnitte[j] { j += 1 }
            let a = max(von, rahmen.minX + CGFloat(i) * feld), b = min(bis, rahmen.minX + CGFloat(j) * feld)
            if b - a > 2 { liste.append(a...b) }
            i = j
        }
        return liste
    }

    /// Höhe der Linie nach dem Drehen (0 = oben). Beim Geraderichten wird das Foto um die Mitte gedreht und so weit vergrößert,
    /// dass keine leeren Ecken bleiben; der Horizont rückt dabei etwas von der Mitte weg.
    nonisolated static func geradeLage(_ h: Horizont, seiten: CGSize) -> CGFloat {
        guard seiten.width > 0, seiten.height > 0 else { return CGFloat(h.lage) }
        let t = abs(h.grad) * Double.pi / 180
        let quer = Double(seiten.width / seiten.height)
        let groesser = max(cos(t) + sin(t) / quer, cos(t) + quer * sin(t))
        return CGFloat(0.5 + (h.lage - 0.5) * cos(t) * groesser)
    }
}

/// Griff auf der Linie: Pfeil, die fünf Balken der App, Pfeil.
struct Griff: View {
    var body: some View {
        HStack(spacing: 3) {
            pfeil("chevron.left")
            ForEach(0..<5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Farbe.griffBalken[i])
                    .frame(width: 4, height: 20)
            }
            pfeil("chevron.right")
        }
        .frame(width: 76, height: 44)
        .background(Color.white, in: Capsule())
        .shadow(color: .black.opacity(0.25), radius: 5, y: 2)
        .contentShape(Capsule())
        .accessibilityHidden(true)
    }

    private func pfeil(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: 11, weight: .bold)).foregroundStyle(Farbe.griff)
    }
}
