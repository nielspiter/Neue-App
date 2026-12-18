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
                abschnittsText(T(abschnitt1Key), warn: !geschuetzt && wlanOffen, gut: geschuetzt)
                abschnittsText(T(abschnitt2Key), warn: false, gut: geschuetzt)
                Color.clear.frame(width: HTStyle.Mass.station / 2)
            }
            HStack(spacing: 0) {
                station(.iphone, gefuellt: false, leuchte: nil)
                linie(stil: abschnitt1Stil)
                station(.wlan, gefuellt: false, leuchte: wlanLeuchte)
                linie(stil: abschnitt2Stil)
                station(.zuhause, gefuellt: zuhauseName != nil, leuchte: zuhauseLeuchte)
            }
            .frame(height: HTStyle.Mass.station)
            HStack(alignment: .top, spacing: 4) {
                beschriftung(T("route.phone"), autoText, ausrichtung: .leading)
                beschriftung(befund?.name ?? T("route.network"), T(sicherheitKey), ausrichtung: .center)
                beschriftung(T("route.home"), zuhauseName ?? T("route.home.none"), ausrichtung: .trailing)
            }
            .padding(.top, 4)
        }
        // Leicht: frei auf dem Grund, ohne Feld und Rahmen (Entwurf Start 2).
        .padding(.horizontal, HTStyle.aktiv.leicht ? 0 : HTStyle.Mass.abstand)
        .padding(.top, HTStyle.aktiv.leicht ? 0 : 14)
        .padding(.bottom, HTStyle.aktiv.leicht ? 0 : 12)
        .background(HTStyle.aktiv.leicht ? Color.clear : HTStyle.Farbe.flaeche)
        // Im leichten Stil ohne Feld: kein Zuschnitt, sonst schneiden die runden Ecken die äußeren Beschriftungen ab.
        .clipShape(RoundedRectangle(cornerRadius: HTStyle.aktiv.leicht ? 0 : HTStyle.Mass.radius))
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius)
            .stroke(HTStyle.aktiv.leicht ? Color.clear : HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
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

    private enum Halt { case iphone, wlan, zuhause }

    @ViewBuilder
    private func station(_ halt: Halt, gefuellt: Bool, leuchte: LeuchtenFarbe?) -> some View {
        if HTStyle.aktiv.leicht {
            stationLeicht(halt, gefuellt: gefuellt, leuchte: leuchte)
        } else {
            stationSchwer(gefuellt: gefuellt, leuchte: leuchte)
        }
    }

    /// Leicht: iPhone voller kleiner Punkt, WLAN feiner Ring in Statusfarbe, Zuhause etwas größerer voller Punkt.
    @ViewBuilder
    private func stationLeicht(_ halt: Halt, gefuellt: Bool, leuchte: LeuchtenFarbe?) -> some View {
        switch halt {
        case .iphone:
            Circle()
                .fill(HTStyle.Farbe.text)
                .frame(width: 10, height: 10)
                .frame(width: HTStyle.Mass.station, height: HTStyle.Mass.station)
        case .wlan:
            Circle()
                .fill(HTStyle.Farbe.grund)
                .overlay(Circle().stroke(leuchte?.farbe ?? HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.stationRahmen))
                .frame(width: 10, height: 10)
                .frame(width: HTStyle.Mass.station, height: HTStyle.Mass.station)
        case .zuhause:
            Circle()
                .fill(gefuellt ? (leuchte?.farbe ?? HTStyle.Farbe.linie) : HTStyle.Farbe.grund)
                .overlay(Circle().stroke(gefuellt ? Color.clear : HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.stationRahmen))
                .frame(width: 14, height: 14)
                .frame(width: HTStyle.Mass.station, height: HTStyle.Mass.station)
        }
    }

    private func stationSchwer(gefuellt: Bool, leuchte: LeuchtenFarbe?) -> some View {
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
            // Leicht: geschützte Strecke in der Markenfarbe (Stillgrau: Grafit), schwer: schwarz.
            GestrichelteLinie()
                .stroke(HTStyle.aktiv.leicht ? HTStyle.Farbe.akzent : HTStyle.Farbe.linie, style: StrokeStyle(lineWidth: HTStyle.Mass.strecke, lineCap: .round))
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
                .stroke(HTStyle.aktiv.leicht ? HTStyle.Farbe.linie : HTStyle.Farbe.haar,
                        style: StrokeStyle(lineWidth: HTStyle.aktiv.leicht ? HTStyle.Mass.linie : HTStyle.Mass.strecke, lineCap: .round))
                .frame(maxWidth: .infinity)
        }
    }

    private func abschnittsText(_ text: String, warn: Bool, gut: Bool) -> some View {
        let farbe: Color = warn ? HTStyle.Farbe.schlecht : ((gut && HTStyle.aktiv.leicht) ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
        return Text(text)
            .font(HTStyle.Schrift.streckenText)
            .foregroundStyle(farbe)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private func beschriftung(_ name: String, _ unter: String, ausrichtung: TextAlignment) -> some View {
        let rahmen: Alignment = ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center)
        return VStack(alignment: ausrichtung == .leading ? .leading : (ausrichtung == .trailing ? .trailing : .center), spacing: 2) {
            // Jede Zeile bekommt genau die Spaltenbreite: lange Wörter umbrechen oder verkleinern sich, statt über den Rand zu ragen.
            Text(name)
                .font(HTStyle.Schrift.station)
                .foregroundStyle(HTStyle.Farbe.text)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: rahmen)
            Text(unter)
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, alignment: rahmen)
        }
        .multilineTextAlignment(ausrichtung)
        .lineLimit(3)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: rahmen)
    }
}
