import Foundation

/// Was „Unterwegs“ sagt: aus dem Zustand von iOS, dem gemessenen Netz und den Einstellungen die Schlüssel aller Sätze. Rein und als Tabelle
/// getestet (`KombinationenTests`): Jeder Satz muss in jeder Kombination stimmen. Die Ansicht setzt nur noch Namen ein.
@MainActor
struct StartLage {
    var zustand: TunnelZustand
    var unterbrochen = false
    var fehlerKey: String?
    var hatZuhause = true
    var wireGuard = false
    var nurHeimnetz = false
    /// Der Tunnel nimmt nachweislich allen Verkehr auf.
    var belegt = false
    /// Die Notbremse ist bei iOS an.
    var notbremse = false
    var netzDa = true
    var befund: WLANBefund?
    var auto: TunnelBedienung.AutoStand = .aus
    var weg: TunnelController.AnmeldeWeg = .frei

    /// Der letzte Versuch ist gescheitert und gerade läuft keiner.
    var gescheitert: Bool { StartAnsicht.istGescheitert(zustand, fehlerKey: fehlerKey, hatZuhause: hatZuhause) }

    var haelt: Bool { Schutzlage.haelt(notbremse: notbremse, nurHeimnetz: nurHeimnetz, zustand: zustand, auto: auto) }

    var schutz: Schutzlage? {
        guard hatZuhause else { return nil }
        return Schutzlage.von(zustand, unterbrochen: unterbrochen, gescheitert: gescheitert, haelt: haelt, belegt: belegt,
                              nurHeimnetz: nurHeimnetz, netzDa: netzDa, befund: befund)
    }

    var anmelden: Bool { hatZuhause && StartAnsicht.anmeldenZuerst(zustand, befund: befund) }

    /// Mit Notbremse kann die Anmeldeseite eines Hotels der Grund sein.
    var hotel: Bool { !anmelden && Schutzlage.fragtNachHotel(schutz, gescheitert: gescheitert, befund: befund) }

    var titelKey: String {
        if anmelden { return "check.portal.first" }
        if gescheitert, let fehlerKey { return StartAnsicht.fehlerTexte(fehlerKey).titel }
        switch zustand {
        case .verbunden: return "start.title.on"
        case .verbindet: return unterbrochen ? "start.title.lost" : "start.state.connecting"
        case .trennt: return "start.state.disconnecting"
        case .aus, .nichtEingerichtet: return StartAnsicht.lageKey(befund)
        }
    }

    /// Satz nur, wo er etwas Neues sagt: Der getrennte Zustand steht schon in Titel und Röhre.
    var satzKey: String? {
        guard hatZuhause else { return "start.title.sub.nohome" }
        if anmelden { return weg.satzKey }
        if hotel { return "start.fail.brake" }
        if gescheitert { return fehlerSatzKey }
        switch zustand {
        case .verbunden: return belegt ? "start.sentence.on" : "start.sentence.tunnel"
        case .verbindet:
            guard unterbrochen else { return "start.title.sub.connecting" }
            return StartAnsicht.unterbrochenKey(netzDa: netzDa, haelt: haelt, wireGuard: wireGuard, nurHeimnetz: nurHeimnetz)
        case .trennt: return nil
        case .aus, .nichtEingerichtet: return StartAnsicht.grundKey(befund, nurHeimnetz: nurHeimnetz)
        }
    }

    var fehlerSatzKey: String? { fehlerKey.map { StartAnsicht.fehlerTexte($0, wireGuard: wireGuard).satz } }

    /// Was der Auto-Schutz jetzt tut, in der Zeile mit dem Ort. „Startet gleich“ nur, wenn es auch weitergehen kann.
    var autoKey: String? {
        guard hatZuhause, !anmelden, !gescheitert, zustand == .aus || zustand == .nichtEingerichtet else { return nil }
        if auto == .startetGleich, befund?.anmeldeseite == .keinInternet { return nil }
        return auto.grundKey
    }

    /// Dasselbe nach einem Fehlversuch, klein unter der Prüfung.
    var autoHinweisKey: String? { gescheitert && !anmelden && !hotel ? auto.grundKey : nil }

    /// Alle Sätze der Seite, die über Netz, Schutz und Auto-Schutz etwas behaupten.
    var alleKeys: [String] {
        [titelKey, schutz?.key, autoKey, satzKey, hotel ? fehlerSatzKey : nil, autoHinweisKey].compactMap { $0 }
    }
}
