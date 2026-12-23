import SwiftUI

/// Markenzeichen „Der Tunnel“: eine große Röhre vom iPhone über das WLAN bis nach Hause.
/// Offen: zwei gestrichelte Wände, die obere am WLAN gerissen, Punkte entweichen nach oben. Verbunden: zwei durchgehende Wände, runde
/// Öffnungen an iPhone und Haus, vier Punkte wandern hindurch. Der Unterschied ist auch ohne Farbe und ohne Bewegung erkennbar.
struct StreckeAnsicht: View {
    let zustand: TunnelZustand
    let befund: WLANBefund?
    let zuhauseName: String?
    /// Nur das Heimnetz läuft durch den Tunnel, das Internet direkt: schmalere Röhre.
    var nurHeimnetz = false
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    @Environment(\.dynamicTypeSize) private var schriftGroesse

    private var geschuetzt: Bool { zustand == .verbunden }

    private var wlanOffen: Bool {
        guard let b = befund else { return false }
        return b.sicherheit == .offen || b.sicherheit == .wep
    }

    /// Wie weit die Röhre gefüllt ist (0 = leer, 1 = bis nach Hause).
    static func fuellung(_ z: TunnelZustand) -> CGFloat {
        switch z {
        case .verbunden: return 1
        case .verbindet: return 0.5
        case .aus, .nichtEingerichtet, .trennt: return 0
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Die Röhre beginnt am iPhone und endet am Haus.
            HStack(alignment: .top, spacing: 3) {
                symbol("iphone", farbe: HTStyle.Farbe.text, breite: 26)
                TimelineView(.animation(minimumInterval: 1 / 30, paused: wenigBewegung)) { zeit in
                    TunnelBild(zu: Self.fuellung(zustand),
                               phase: wenigBewegung ? 0.5 : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 8) / 8,
                               rand: wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise, schmal: nurHeimnetz)
                }
                .animation(wenigBewegung ? nil : .easeInOut(duration: 0.8), value: zustand)
                symbol(zuhauseName == nil ? "house" : "house.fill",
                       farbe: zuhauseName == nil ? HTStyle.Farbe.leise : HTStyle.Farbe.text, breite: 40)
            }
            .frame(height: TunnelBild.hoehe)
            // Bei sehr großer Schrift ohne Wörter: Der Name des WLANs steht dann direkt darunter in voller Größe.
            if !schriftGroesse.isAccessibilitySize {
                HStack(alignment: .top, spacing: 6) {
                    name(T("route.phone"), .leading)
                    name(befund?.name ?? T("route.network"), .center)
                    name(zuhauseName ?? T("route.home"), .trailing)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorleseText)
    }

    private var vorleseText: String {
        guard geschuetzt else { return T("route.a11y.off") }
        if nurHeimnetz { return T("start.sentence.homeonly", zuhauseName ?? T("route.home")) }
        return T("route.a11y.on", zuhauseName ?? T("route.home"))
    }

    private func symbol(_ name: String, farbe: Color, breite: CGFloat) -> some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .foregroundStyle(farbe)
            .frame(width: breite, height: 40)
            .padding(.top, TunnelBild.mitte - 20)
    }

    /// Lange Namen brechen um, statt kleiner zu werden als die Nachbarwörter.
    private func name(_ text: String, _ seite: Alignment) -> some View {
        Text(text)
            .font(HTStyle.Schrift.herkunft)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(2)
            .truncationMode(.tail)
            .multilineTextAlignment(seite == .leading ? .leading : (seite == .trailing ? .trailing : .center))
            .frame(maxWidth: .infinity, alignment: seite)
    }
}

/// Zeichnung der Röhre. `zu` 0 = offen und gerissen, 1 = geschlossen. Dazwischen schließt sich die rote Lücke Strich für Strich.
private struct TunnelBild: View, Animatable {
    /// Bildhöhe und Lage der Achse: oben ist Platz für die entweichenden Punkte, unten schließt das Bild mit der Röhre ab.
    static let hoehe: CGFloat = 108
    static let mitte: CGFloat = 70

    var zu: CGFloat
    /// 0…1, läuft im Kreis: Weg der Punkte.
    let phase: Double
    let rand: Color
    let schmal: Bool

    var animatableData: CGFloat {
        get { zu }
        set { zu = newValue }
    }

    var body: some View {
        Canvas { ctx, groesse in
            let mitte = Self.mitte, halb: CGFloat = 36 - (schmal ? 18 * zu : 0), oeffnung: CGFloat = 7
            let links = oeffnung + 2, rechts = groesse.width - oeffnung - 2
            let riss: CGFloat = 20 * (1 - zu), loch = groesse.width / 2, laenge = rechts - links
            // Strich für Strich (14 pt), am Ende bis ganz ans Haus.
            let fertig = zu > 0.99 ? rechts : links + (laenge * zu / 14).rounded(.down) * 14
            func ellipse(_ x: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: x - oeffnung, y: mitte - halb, width: 2 * oeffnung, height: 2 * halb))
            }
            func strich(_ von: CGPoint, _ bis: CGPoint) -> Path {
                var p = Path()
                p.move(to: von)
                p.addLine(to: bis)
                return p
            }
            if zu > 0.01 {
                // Innenraum, so weit die Röhre schon steht.
                ctx.fill(Path(CGRect(x: links, y: mitte - halb, width: fertig - links, height: 2 * halb)), with: .color(HTStyle.Farbe.roehreInnen))
                ctx.fill(ellipse(fertig), with: .color(HTStyle.Farbe.roehreInnen))
            }
            // Wand: links vom Fortschritt durchgehend grün, rechts davon gestrichelt, die obere mit Riss am WLAN.
            let gestrichelt = StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [7, 7])
            for y in [mitte - halb, mitte + halb] {
                let oben = y < mitte
                if zu < 0.99 {
                    if oben, riss > 2 {
                        if fertig < loch - riss { ctx.stroke(strich(CGPoint(x: fertig, y: y), CGPoint(x: loch - riss, y: y)), with: .color(rand), style: gestrichelt) }
                        ctx.stroke(strich(CGPoint(x: max(fertig, loch + riss), y: y), CGPoint(x: rechts, y: y)), with: .color(rand), style: gestrichelt)
                        let kante = StrokeStyle(lineWidth: 2.5, lineCap: .round)
                        ctx.stroke(strich(CGPoint(x: loch - riss, y: y), CGPoint(x: loch - riss + 7, y: y - 12)), with: .color(rand), style: kante)
                        ctx.stroke(strich(CGPoint(x: loch + riss, y: y), CGPoint(x: loch + riss - 7, y: y - 12)), with: .color(rand), style: kante)
                    } else {
                        ctx.stroke(strich(CGPoint(x: fertig, y: y), CGPoint(x: rechts, y: y)), with: .color(rand), style: gestrichelt)
                    }
                }
                if zu > 0.01 {
                    let ende = oben && zu < 0.99 ? min(fertig, loch - riss) : fertig
                    ctx.stroke(strich(CGPoint(x: links, y: y), CGPoint(x: ende, y: y)), with: .color(HTStyle.Farbe.gut), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
            }
            // Runde Öffnungen an beiden Enden.
            for (x, steht) in [(links, zu > 0.01), (rechts, zu > 0.99)] {
                ctx.fill(ellipse(x), with: .color(HTStyle.Farbe.grund))
                ctx.stroke(ellipse(x), with: .color(steht ? HTStyle.Farbe.gut : rand),
                           style: steht ? StrokeStyle(lineWidth: 3) : StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [7, 7]))
            }
            func punkt(_ x: CGFloat, _ y: CGFloat, _ farbe: Color, _ r: CGFloat = 4) {
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(farbe))
            }
            if zu < 0.4 {
                // Drei Punkte laufen bis zum WLAN und entweichen durch den Riss nach oben.
                for i in 0..<3 {
                    let t = (phase * 2 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    if t < 0.6 {
                        punkt(links + (loch - links) * CGFloat(t / 0.6), mitte, rand, 5)
                    } else {
                        let weg = CGFloat((t - 0.6) / 0.4)
                        punkt(loch + weg * 8, mitte - weg * 63, rand.opacity(1 - Double(weg) * 0.8), 5)
                    }
                }
            } else {
                // Vier grüne Punkte wandern so weit, wie die Röhre schon steht.
                let bis = zu > 0.99 ? rechts : min(fertig, loch - riss)
                for i in 0..<4 {
                    let t = (phase + Double(i) / 4).truncatingRemainder(dividingBy: 1)
                    punkt(links + 6 + max(0, bis - links - 12) * CGFloat(t), mitte, HTStyle.Farbe.gut)
                }
            }
        }
    }
}
