import SwiftUI

/// Markenzeichen: der Tunnel als Röhre vom iPhone über das WLAN bis nach Hause.
/// Getrennt: gestrichelter Rand bis zum WLAN, dahinter leer. Beim Verbinden füllt sich die Röhre von links bis zum Zuhause.
/// Der Zustand ist auch ohne Farbe erkennbar (gestrichelt gegen gefüllt).
struct StreckeAnsicht: View {
    let zustand: TunnelZustand
    let befund: WLANBefund?
    let zuhauseName: String?
    /// Nur das Heimnetz läuft durch den Tunnel, das Internet direkt: schmale Füllung in der Röhre.
    var nurHeimnetz = false
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    private let hoehe: CGFloat = 28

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
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                symbol("iphone", farbe: HTStyle.Farbe.text)
                roehre
                symbol(zuhauseName == nil ? "house" : "house.fill",
                       farbe: zuhauseName == nil ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
            }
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

    private var roehre: some View {
        GeometryReader { geo in
            let breite = geo.size.width
            let randFarbe: Color = wlanOffen ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise
            ZStack(alignment: .leading) {
                Capsule().fill(HTStyle.Farbe.roehre)
                if Self.fuellung(zustand) == 0 {
                    // Bis zum WLAN läuft der Verkehr offen: gestrichelter Rand ohne Füllung.
                    ZStack {
                        Capsule().fill(HTStyle.Farbe.grund)
                        Capsule().strokeBorder(randFarbe, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [6, 6]))
                    }
                    .frame(width: breite / 2)
                }
                Capsule()
                    .fill(HTStyle.Farbe.gut)
                    .frame(width: breite * Self.fuellung(zustand), height: nurHeimnetz ? 10 : hoehe)
                    .padding(.leading, nurHeimnetz && geschuetzt ? 4 : 0)
                // Halt „WLAN“ in der Mitte.
                Circle()
                    .fill(HTStyle.Farbe.grund)
                    .overlay(Circle().stroke(geschuetzt ? HTStyle.Farbe.gut : randFarbe, lineWidth: 2.5))
                    .frame(width: 14, height: 14)
                    .position(x: breite / 2, y: hoehe / 2)
            }
            .animation(wenigBewegung ? nil : .easeInOut(duration: 0.8), value: zustand)
        }
        .frame(height: hoehe)
    }

    private func symbol(_ name: String, farbe: Color) -> some View {
        Image(systemName: name)
            .resizable()
            .scaledToFit()
            .foregroundStyle(farbe)
            .frame(width: 28, height: 28)
    }

    private func name(_ text: String, _ seite: Alignment) -> some View {
        Text(text)
            .font(HTStyle.Schrift.station)
            .foregroundStyle(HTStyle.Farbe.text)
            .lineLimit(2)
            .minimumScaleFactor(0.85)
            .multilineTextAlignment(seite == .leading ? .leading : (seite == .trailing ? .trailing : .center))
            .frame(maxWidth: .infinity, alignment: seite)
    }
}
