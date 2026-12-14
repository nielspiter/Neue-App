import SwiftUI

/// Markenzeichen 1: die Strecke Handy · WLAN · Zuhause als waagrechte Linie mit drei Stationen.
/// Geschützte Abschnitte sind durchgezogen, ungeschützte gestrichelt.
struct StreckeAnsicht: View {
    let geschuetzt: Bool
    let verbindet: Bool
    let wlanName: String?
    let zuhauseName: String?

    var body: some View {
        VStack(spacing: HTStyle.Mass.eng) {
            HStack(spacing: 0) {
                station(gefuellt: true)
                abschnitt
                station(gefuellt: geschuetzt)
                abschnitt
                station(gefuellt: geschuetzt && zuhauseName != nil)
            }
            .frame(height: HTStyle.Mass.station)
            HStack(alignment: .top) {
                beschriftung(T("route.phone"), ausrichtung: .leading)
                beschriftung(wlanName ?? T("route.network"), ausrichtung: .center)
                beschriftung(zuhauseName ?? T("route.home"), ausrichtung: .trailing)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(geschuetzt ? T("route.a11y.on", zuhauseName ?? T("route.home")) : T("route.a11y.off"))
    }

    private func station(gefuellt: Bool) -> some View {
        Rectangle()
            .fill(gefuellt ? HTStyle.Farbe.akzent : HTStyle.Farbe.grund)
            .overlay(Rectangle().stroke(gefuellt ? HTStyle.Farbe.akzent : HTStyle.Farbe.streckeAus, lineWidth: 2))
            .frame(width: HTStyle.Mass.station, height: HTStyle.Mass.station)
    }

    @ViewBuilder
    private var abschnitt: some View {
        if geschuetzt {
            Rectangle()
                .fill(HTStyle.Farbe.akzent)
                .frame(height: HTStyle.Mass.strecke)
                .frame(maxWidth: .infinity)
        } else {
            GestrichelteLinie()
                .stroke(verbindet ? HTStyle.Farbe.akzent : HTStyle.Farbe.streckeAus,
                        style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, dash: [6, 6]))
                .frame(height: HTStyle.Mass.strecke)
                .frame(maxWidth: .infinity)
        }
    }

    private func beschriftung(_ text: String, ausrichtung: TextAlignment) -> some View {
        Text(text)
            .font(HTStyle.Schrift.station)
            .foregroundStyle(HTStyle.Farbe.leise)
            .multilineTextAlignment(ausrichtung)
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center))
    }
}

/// Waagrechte Linie in der Mitte des Rahmens.
struct GestrichelteLinie: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}
