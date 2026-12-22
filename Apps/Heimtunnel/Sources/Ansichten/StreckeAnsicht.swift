import SwiftUI

/// Markenzeichen „Der Tunnel“: eine große Röhre vom iPhone über das WLAN bis nach Hause.
/// Offen: zwei gestrichelte Wände, am WLAN gerissen, Punkte entweichen nach außen. Verbunden: Die Wände schließen sich, die Röhre
/// füllt sich, ein weißer Punkt wandert ruhig nach Hause. Der Unterschied ist auch ohne Farbe und ohne Bewegung erkennbar.
struct StreckeAnsicht: View {
    let zustand: TunnelZustand
    let befund: WLANBefund?
    let zuhauseName: String?
    /// Nur das Heimnetz läuft durch den Tunnel, das Internet direkt: schmale Füllung in der Röhre.
    var nurHeimnetz = false
    /// Höhe des Bildes; die Röhre nimmt davon gut ein Drittel ein.
    var hoehe: CGFloat = 200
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
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                symbol("iphone", farbe: HTStyle.Farbe.text)
                TimelineView(.animation(minimumInterval: 1 / 30, paused: wenigBewegung)) { zeit in
                    TunnelBild(zu: Self.fuellung(zustand),
                               phase: wenigBewegung ? 0.5 : zeit.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4) / 4,
                               rand: wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise, schmal: nurHeimnetz)
                }
                .animation(wenigBewegung ? nil : .easeInOut(duration: 0.6), value: zustand)
                symbol(zuhauseName == nil ? "house" : "house.fill",
                       farbe: zuhauseName == nil ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
            }
            .frame(minHeight: hoehe * 0.6, maxHeight: hoehe)
            HStack(alignment: .top, spacing: 6) {
                name(T("route.phone"), .leading)
                name(befund?.name ?? T("route.network"), .center)
                name(zuhauseName ?? T("route.home"), .trailing)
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

    private func symbol(_ name: String, farbe: Color) -> some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .foregroundStyle(farbe)
            .frame(width: 40, height: 40)
    }

    /// Lange Namen einzeilig gekürzt; bei sehr großer Schrift zwei Zeilen.
    private func name(_ text: String, _ seite: Alignment) -> some View {
        Text(text)
            .font(HTStyle.Schrift.station)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(schriftGroesse.isAccessibilitySize ? 2 : 1)
            .truncationMode(.tail)
            .minimumScaleFactor(0.85)
            .multilineTextAlignment(seite == .leading ? .leading : (seite == .trailing ? .trailing : .center))
            .frame(maxWidth: .infinity, alignment: seite)
    }
}

/// Zeichnung der Röhre. `zu` 0 = offen und gerissen, 1 = geschlossen und gefüllt (dazwischen läuft die Bewegung).
private struct TunnelBild: View, Animatable {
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
            let breite = groesse.width, mitte = groesse.height / 2
            let halb: CGFloat = 36, riss: CGFloat = 20 * (1 - zu)
            let oben = mitte - halb, unten = mitte + halb
            // Füllung von links nach Hause.
            if zu > 0.01 {
                let h: CGFloat = schmal ? 28 : halb * 2
                let feld = CGRect(x: 0, y: mitte - h / 2, width: breite * zu, height: h)
                ctx.fill(Path(roundedRect: feld, cornerRadius: schmal ? 14 : 18), with: .color(HTStyle.Farbe.gut))
            }
            // Wände: gestrichelt mit Riss am WLAN, beim Schließen durchgezogen.
            for (y, richtung) in [(oben, CGFloat(-1)), (unten, CGFloat(1))] {
                var wand = Path()
                wand.move(to: CGPoint(x: 0, y: y))
                wand.addLine(to: CGPoint(x: breite / 2 - riss, y: y))
                if riss > 2 { wand.addLine(to: CGPoint(x: breite / 2 - riss + 7, y: y + richtung * 12)) }
                wand.move(to: CGPoint(x: breite, y: y))
                wand.addLine(to: CGPoint(x: breite / 2 + riss, y: y))
                if riss > 2 { wand.addLine(to: CGPoint(x: breite / 2 + riss - 7, y: y + richtung * 12)) }
                ctx.stroke(wand, with: .color(rand.opacity(1 - zu)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [7, 7]))
                if zu > 0.5, !schmal || zu > 0.99 {
                    var ganz = Path()
                    ganz.move(to: CGPoint(x: 0, y: y))
                    ganz.addLine(to: CGPoint(x: breite, y: y))
                    ctx.stroke(ganz, with: .color(HTStyle.Farbe.gut.opacity((zu - 0.5) * 2)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                }
            }
            if zu < 0.5 {
                // Drei Punkte laufen bis zum WLAN und entweichen durch den Riss.
                for i in 0..<3 {
                    let t = (phase + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    let raus: CGFloat = i % 2 == 0 ? -1 : 1
                    let x: CGFloat, y: CGFloat, sicht: Double
                    if t < 0.6 {
                        x = breite / 2 * CGFloat(t / 0.6)
                        y = mitte
                        sicht = 1
                    } else {
                        let weg = CGFloat((t - 0.6) / 0.4)
                        x = breite / 2 + weg * 10 * raus
                        y = mitte + raus * weg * (halb + 34)
                        sicht = 1 - Double(weg) * 0.8
                    }
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 5, width: 10, height: 10)), with: .color(rand.opacity(sicht * Double(1 - zu * 2))))
                }
            } else if zu > 0.99 {
                let x = 16 + (breite - 32) * CGFloat(phase)
                ctx.fill(Path(ellipseIn: CGRect(x: x - 7, y: mitte - 7, width: 14, height: 14)), with: .color(HTStyle.Farbe.grund))
            }
        }
    }
}
