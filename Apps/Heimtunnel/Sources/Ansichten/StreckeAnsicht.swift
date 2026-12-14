import SwiftUI

/// Markenzeichen 1: die Strecke iPhone · WLAN · Zuhause als gezeichnete Leitung mit drei Stationen im Anzeige-Feld.
/// Ungeschützt: Abschnitt 1 rot gestrichelt, Abschnitt 2 grau („Tunnel aus“). Verbunden: beide schwarz durchgezogen.
struct StreckeAnsicht: View {
    let zustand: TunnelZustand
    let befund: WLANBefund?
    let zuhauseName: String?
    let autoText: String

    private var geschuetzt: Bool { zustand == .verbunden }

    private var wlanOffen: Bool {
        guard let b = befund else { return false }
        return b.sicherheit == .offen || b.sicherheit == .wep
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                Color.clear.frame(width: HTStyle.Mass.station / 2)
                abschnittsText(T(abschnitt1Key), warn: !geschuetzt && wlanOffen)
                abschnittsText(T(abschnitt2Key), warn: false)
                Color.clear.frame(width: HTStyle.Mass.station / 2)
            }
            HStack(spacing: 0) {
                station(gefuellt: false, leuchte: nil)
                linie(stil: abschnitt1Stil)
                station(gefuellt: false, leuchte: wlanLeuchte)
                linie(stil: abschnitt2Stil)
                station(gefuellt: zuhauseName != nil, leuchte: zuhauseLeuchte)
            }
            .frame(height: HTStyle.Mass.station)
            HStack(alignment: .top, spacing: 4) {
                beschriftung(T("route.phone"), autoText, ausrichtung: .leading)
                beschriftung(befund?.name ?? T("route.network"), T(sicherheitKey), ausrichtung: .center)
                beschriftung(T("route.home"), zuhauseName ?? T("route.home.none"), ausrichtung: .trailing)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, HTStyle.Mass.abstand)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background(HTStyle.Farbe.flaeche)
        .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(geschuetzt ? T("route.a11y.on", zuhauseName ?? T("route.home")) : T("route.a11y.off"))
    }

    // MARK: Zustand → Darstellung

    private enum LinienStil { case durchgezogen, warnGestrichelt, gestrichelt, aus }

    private var abschnitt1Stil: LinienStil {
        if geschuetzt { return .durchgezogen }
        return wlanOffen ? .warnGestrichelt : .gestrichelt
    }

    private var abschnitt2Stil: LinienStil {
        switch zustand {
        case .verbunden: return .durchgezogen
        case .verbindet: return .gestrichelt
        default: return .aus
        }
    }

    private var abschnitt1Key: String {
        if geschuetzt { return "route.tunnel.on" }
        return wlanOffen ? "route.unprotected" : "route.notunnel"
    }

    private var abschnitt2Key: String {
        switch zustand {
        case .verbunden: return "route.tunnel.on"
        case .verbindet: return "start.state.connecting"
        default: return "route.tunnel.off"
        }
    }

    private var sicherheitKey: String {
        guard let b = befund else { return "route.sec.unchecked" }
        switch b.sicherheit {
        case .offen: return "route.sec.open"
        case .wep: return "route.sec.weak"
        case .wpaPersonal, .wpaEnterprise: return "route.sec.ok"
        case .unbekannt: return "route.sec.unknown"
        case .keinWLAN: return "route.sec.cellular"
        }
    }

    private var wlanLeuchte: LeuchtenFarbe? {
        if geschuetzt { return .gruen }
        guard let b = befund else { return nil }
        return LeuchtenFarbe(WLANBewertung.verschluesselung(b).ampel)
    }

    private var zuhauseLeuchte: LeuchtenFarbe? {
        guard zuhauseName != nil else { return nil }
        if befund?.zuhause == .nichtGefunden { return .rot }
        return .gruen
    }

    // MARK: Bausteine

    private func station(gefuellt: Bool, leuchte: LeuchtenFarbe?) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                .fill(gefuellt ? HTStyle.Farbe.linie : HTStyle.Farbe.grund)
            RoundedRectangle(cornerRadius: HTStyle.Mass.radiusTaste)
                .stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.stationRahmen)
            if let leuchte {
                Leuchte(farbe: leuchte, groesse: 10)
            }
        }
        .frame(width: HTStyle.Mass.station, height: HTStyle.Mass.station)
    }

    @ViewBuilder
    private func linie(stil: LinienStil) -> some View {
        switch stil {
        case .durchgezogen:
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.linie, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, lineCap: .round))
                .frame(maxWidth: .infinity)
        case .warnGestrichelt:
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.schlecht, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, lineCap: .round, dash: HTStyle.Mass.strichMuster))
                .frame(maxWidth: .infinity)
        case .gestrichelt:
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.leise, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, lineCap: .round, dash: HTStyle.Mass.strichMuster))
                .frame(maxWidth: .infinity)
        case .aus:
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.haar, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, lineCap: .round))
                .frame(maxWidth: .infinity)
        }
    }

    private func abschnittsText(_ text: String, warn: Bool) -> some View {
        Text(text)
            .font(HTStyle.Schrift.streckenText)
            .foregroundStyle(warn ? HTStyle.Farbe.schlecht : HTStyle.Farbe.leise)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private func beschriftung(_ name: String, _ unter: String, ausrichtung: TextAlignment) -> some View {
        let rahmen: Alignment = ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center)
        return VStack(alignment: ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center), spacing: 2) {
            Text(name)
                .font(HTStyle.Schrift.station)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(unter)
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
        }
        .multilineTextAlignment(ausrichtung)
        .lineLimit(3)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: rahmen)
    }
}
