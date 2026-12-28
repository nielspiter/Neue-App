import SwiftUI
import UIKit
import PhotoCore

/// Direkt unter dem Befund, wenn es nur eine Sache gibt: fünf Fassungen zum Antippen, vom Original bis zum Doppelten des Vorschlags.
/// Beim Licht fünf Streifen desselben Ausschnitts, beim Horizont dieselbe Winkelskala wie beim Drehen von Hand. Das große Foto zeigt sofort die gewählte Fassung.
struct StufenReihe: View {
    let art: BefundArt
    let vorschlag: Double
    /// Fünf Fassungen des Fotos; leer, solange gerechnet wird.
    let bilder: [UIImage]
    /// Gesicht (0…1, Ursprung unten links): Der Ausschnitt der Streifen liegt dort.
    var gesicht: CGRect?
    @Binding var gewaehlt: Int

    var body: some View {
        Group {
            if art == .horizont { skala } else { reihe }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("streifen.name"))
        .accessibilityValue(vorgelesen)
        .accessibilityAdjustableAction { waehle(gewaehlt + ($0 == .increment ? 1 : -1)) }
    }

    private var vorgelesen: String {
        guard art == .horizont, let wert = Korrektur.stufenWerte(art, vorschlag: vorschlag).dropFirst(gewaehlt).first else {
            return BefundText.gewaehlt(gewaehlt, art: art, vorschlag: vorschlag)
        }
        return (gewaehlt == 2 ? T("streifen.mitte") + ", " : "") + BefundText.einstellung(wert, art)
    }

    /// Der Zeiger springt auf die nächste der fünf Fassungen.
    private var skala: some View {
        let werte = Korrektur.stufenWerte(art, vorschlag: vorschlag)
        return WinkelSkala(mass: Korrektur.regler(art, vorschlag: vorschlag), wert: werte.indices.contains(gewaehlt) ? werte[gewaehlt] : 0) {
            waehle(ReglerMass.naechster($0, werte))
        }
    }

    private var reihe: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                streifen(geo.size)
                .contentShape(Rectangle())
                .onTapGesture(coordinateSpace: .local) { waehle(Self.feld($0.x, geo.size.width)) }
                .simultaneousGesture(DragGesture(minimumDistance: 10).onChanged { wert in
                    // Senkrechtes Wischen gehört dem Rollen der Seite.
                    guard abs(wert.translation.width) > abs(wert.translation.height) else { return }
                    waehle(Self.feld(wert.location.x, geo.size.width))
                })
            }
            .frame(height: 84)
            StreifenWorte(gewaehlt: gewaehlt, art: art, vorschlag: vorschlag)
        }
    }

    /// Welches der fünf Felder an dieser Stelle liegt.
    nonisolated static func feld(_ x: CGFloat, _ breite: CGFloat) -> Int { min(4, max(0, Int(x / max(1, breite / 5)))) }

    private func waehle(_ i: Int) {
        let neu = min(4, max(0, i))
        guard neu != gewaehlt, bilder.count == 5 else { return }
        Haptics.tick()
        gewaehlt = neu
    }

    // MARK: Streifen

    private func streifen(_ g: CGSize) -> some View {
        let feld = g.width / 5
        return ZStack(alignment: .topLeading) {
            Farbe.flaeche
            ForEach(Array(bilder.enumerated()), id: \.offset) { i, bild in
                let r = Self.ausschnitt(bild.size, gesicht: gesicht, feld: CGSize(width: feld, height: g.height))
                Image(uiImage: bild).resizable()
                    .frame(width: r.width, height: r.height)
                    .offset(x: r.minX, y: r.minY)
                    .frame(width: feld, height: g.height, alignment: .topLeading)
                    .clipped()
                    .offset(x: CGFloat(i) * feld)
            }
            StreifenLinien().fill(Farbe.grund)
            Rectangle().fill(Farbe.akzent)
                .frame(width: feld, height: 6)
                .offset(x: CGFloat(gewaehlt) * feld, y: g.height - 6)
        }
        .frame(width: g.width, height: g.height, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    /// Wo das ganze Foto liegt, damit ein Feld gefüllt ist und das Gesicht (sonst die Bildmitte) darin steht.
    nonisolated static func ausschnitt(_ bild: CGSize, gesicht: CGRect?, feld: CGSize) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: feld) }
        var s = max(feld.width / bild.width, feld.height / bild.height)
        var mitte = CGPoint(x: 0.5, y: 0.5)
        if let gesicht, gesicht.height > 0 {
            // Das Gesicht füllt gut die halbe Höhe des Felds.
            s = max(s, feld.height * 0.6 / (gesicht.height * bild.height))
            mitte = CGPoint(x: gesicht.midX, y: 1 - gesicht.midY)
        }
        let w = bild.width * s, h = bild.height * s
        return CGRect(x: min(0, max(feld.width - w, feld.width / 2 - mitte.x * w)),
                      y: min(0, max(feld.height - h, feld.height / 2 - mitte.y * h)), width: w, height: h)
    }
}

/// Winkelskala, überall dieselbe: Das Original steht in der Mitte, links dreht nach links. Darüber steht, was eingestellt ist („2,5° links“).
struct WinkelSkala: View {
    let mass: ReglerMass
    let wert: Double
    let waehle: (Double) -> Void

    /// Platz für die Zahl unter dem ersten und dem letzten Strich.
    private static let rand: CGFloat = 12

    var body: some View {
        VStack(spacing: 8) {
            Text(BefundText.einstellung(wert, .horizont)).schrift(.winkel).monospacedDigit().foregroundStyle(Farbe.tinte)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
            GeometryReader { geo in
                let weg = max(1, geo.size.width - 2 * Self.rand)
                ZStack(alignment: .topLeading) {
                    striche(weg)
                    Capsule().fill(Farbe.akzent).frame(width: 3, height: 44)
                        .offset(x: Self.rand + CGFloat(mass.anteil(wert)) * weg - 1.5)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .contentShape(Rectangle())
                .onTapGesture(coordinateSpace: .local) { waehle(mass.wert(an: Double(($0.x - Self.rand) / weg))) }
                .simultaneousGesture(DragGesture(minimumDistance: 6).onChanged { zug in
                    // Senkrechtes Wischen gehört dem Rollen der Seite.
                    guard abs(zug.translation.width) > abs(zug.translation.height) else { return }
                    waehle(mass.wert(an: Double((zug.location.x - Self.rand) / weg)))
                })
            }
            .frame(height: 64)
        }
    }

    private func striche(_ weg: CGFloat) -> some View {
        let ende = Int(mass.bereich.upperBound)
        // Jedes halbe Grad ein Strich, bei großen Winkeln jedes ganze; alle vier Grad ein langer mit Zahl.
        let halbe = ende <= 12 ? 2 : 1
        return ForEach(0...(2 * ende * halbe), id: \.self) { i in
            let grad = Double(ende) - Double(i) / Double(halbe), null = grad == 0
            let lang = grad.truncatingRemainder(dividingBy: 4) == 0
            let breite: CGFloat = null ? 3 : lang ? 2 : 1, hoehe: CGFloat = null ? 28 : lang ? 22 : 12
            let x = Self.rand + CGFloat(mass.anteil(grad)) * weg
            Capsule().fill(lang ? Farbe.tinte : Farbe.leise.opacity(0.5))
                .frame(width: breite, height: hoehe)
                .offset(x: x - breite / 2, y: 44 - hoehe)
            if lang {
                Text(T("wert.grad", abs(grad).whole)).schrift(.fein).foregroundStyle(Farbe.leise)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge) // steht fest unter seinem Strich
                    .fixedSize()
                    .frame(width: 40)
                    .offset(x: x - 20, y: 47)
            }
        }
    }
}

/// Regler mit sichtbarem Nullpunkt: Ein Strich zeigt das Original, gefüllt ist nur der Weg vom Original bis zum Griff.
struct NullRegler: View {
    let mass: ReglerMass
    let art: BefundArt
    let wert: Double
    let waehle: (Double) -> Void

    private static let griff: CGFloat = 28

    var body: some View {
        let enden = BefundText.enden(mass, art)
        VStack(spacing: 2) {
            Text(BefundText.einstellung(wert, art)).schrift(.winkel).monospacedDigit().foregroundStyle(Farbe.tinte)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
            GeometryReader { geo in
                let weg = max(1, geo.size.width - Self.griff), mitte = geo.size.height / 2
                let fuellung = mass.fuellung(wert), null = Self.griff / 2 + CGFloat(mass.null) * weg
                ZStack(alignment: .topLeading) {
                    Capsule().fill(Farbe.feld).frame(width: geo.size.width, height: 4).offset(y: mitte - 2)
                    Rectangle().fill(Farbe.akzent)
                        .frame(width: CGFloat(fuellung.upperBound - fuellung.lowerBound) * weg, height: 4)
                        .offset(x: Self.griff / 2 + CGFloat(fuellung.lowerBound) * weg, y: mitte - 2)
                    Rectangle().fill(Farbe.tinte).frame(width: 2, height: 14).offset(x: null - 1, y: mitte - 7)
                    Circle().fill(Color.white)
                        .overlay(Circle().strokeBorder(Farbe.akzent, lineWidth: 2))
                        .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
                        .frame(width: Self.griff, height: Self.griff)
                        .offset(x: CGFloat(mass.anteil(wert)) * weg, y: mitte - Self.griff / 2)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 4).onChanged { zug in
                    guard abs(zug.translation.width) > abs(zug.translation.height) else { return }
                    waehle(mass.wert(an: Double((zug.location.x - Self.griff / 2) / weg)))
                })
            }
            .frame(height: 44)
            HStack {
                Text(enden.links)
                Spacer(minLength: 12)
                Text(enden.rechts)
            }
            .schrift(.fein)
            .foregroundStyle(Farbe.leise)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("streifen.feiner"))
        .accessibilityValue(BefundText.einstellung(wert, art))
        .accessibilityAdjustableAction { waehle(mass.weiter(wert, rechts: $0 == .increment)) }
    }
}

/// Das ganze Foto, von Hand gedreht: dreht sofort mit, ohne zu rechnen. Darüber eine waagrechte Hilfslinie.
struct DrehFoto: View {
    let bild: UIImage
    /// Plus = nach links, wie in `Korrektur`.
    let grad: Double
    let groesse: CGSize

    var body: some View {
        let r = FotoMass.eingepasst(bild.size, in: groesse)
        Image(uiImage: bild).resizable()
            .scaleEffect(FotoMass.drehFaktor(bild.size, grad: grad))
            .rotationEffect(.degrees(-grad))
            .frame(width: r.width, height: r.height)
            .clipped()
            .overlay { Rectangle().fill(.white).frame(height: 1.5).shadow(color: .black.opacity(0.5), radius: 1.5) }
            .frame(width: groesse.width, height: groesse.height)
            .accessibilityHidden(true)
    }
}
