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

    /// Die Notbremse ist für die Anmeldeseite ausgesetzt.
    var ausgesetzt: Bool {
        guard auto == .ruht, case .ruht(_, let notbremse) = weg else { return false }
        return notbremse
    }

    var schutz: Schutzlage? {
        guard hatZuhause else { return nil }
        // Vor der Anmeldeseite steht auch ohne Fehlversuch kein Tunnel.
        return Schutzlage.von(zustand, unterbrochen: unterbrochen, gescheitert: gescheitert || anmelden, haelt: haelt, belegt: belegt,
                              nurHeimnetz: nurHeimnetz, netzDa: netzDa, befund: befund, ausgesetzt: ausgesetzt)
    }

    var anmelden: Bool { hatZuhause && StartAnsicht.anmeldenZuerst(zustand, befund: befund) }

    /// Mit Notbremse kann die Anmeldeseite eines Hotels der Grund sein.
    var hotel: Bool { !anmelden && Schutzlage.fragtNachHotel(schutz, gescheitert: gescheitert, befund: befund) }

    /// Die Notbremse hält, ohne Fehlversuch: Der Titel sagt es dann selbst. Beim ersten Aufbau bleibt „Verbindet …“, dort ist sie nur der Zusatz.
    var bremseHaelt: Bool {
        guard schutz == .angehalten, !gescheitert, !anmelden else { return false }
        return zustand != .verbindet || unterbrochen
    }

    /// Zeile unter dem Titel. Sagt der Titel schon „Internet angehalten“, fehlt sie.
    var schutzZeile: Schutzlage? { hotel || bremseHaelt ? nil : schutz }

    /// Bild dazu.
    var art: RoehrenArt {
        RoehrenArt.von(zustand, fehler: gescheitert, unterbrochen: unterbrochen, anmelden: anmelden, bremse: hotel || bremseHaelt,
                       still: schutz == .still || schutz == .keinNetz || schutz == .direkt)
    }

    /// Wort oben rechts. Vor der Anmeldeseite ruht oder wartet der Auto-Schutz hier: „an“ widerspräche dem Satz darunter.
    var kopfKey: String {
        let steht = auto.kopfKey == "route.phone.autoon" || auto == .ruht
        return anmelden && weg != .frei && steht ? "route.phone.autopaused" : auto.kopfKey
    }

    var titelKey: String {
        if anmelden { return "check.portal.first" }
        if hotel || bremseHaelt { return "start.brake.title" }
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
        guard hatZuhause else { return "start.sub.nohome" }
        if anmelden { return ausgesetzt ? "start.portal.brake" : weg.satzKey }
        if hotel { return "start.brake.hotel" }
        if bremseHaelt { return "start.brake.wait" }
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

    /// Ein Satz nach einem Fehlversuch. Antwortet das Zuhause nicht, sagt er auch, was der Auto-Schutz jetzt tut.
    var fehlerSatzKey: String? {
        guard let fehlerKey else { return nil }
        guard fehlerKey == "error.server.noanswer" else { return StartAnsicht.fehlerTexte(fehlerKey, wireGuard: wireGuard).satz }
        if auto == .versucht { return "start.fail.noanswer.retry" }
        return auto.grundKey ?? StartAnsicht.fehlerTexte(fehlerKey, wireGuard: wireGuard).satz
    }

    /// Was der Auto-Schutz jetzt tut, in der Zeile mit dem Ort. „Startet gleich“ nur, wenn es auch weitergehen kann.
    var autoKey: String? {
        guard hatZuhause, !anmelden, !gescheitert, !bremseHaelt, zustand == .aus || zustand == .nichtEingerichtet else { return nil }
        if auto == .startetGleich, befund?.anmeldeseite == .keinInternet { return nil }
        return auto.grundKey
    }

    /// Dasselbe nach einem anderen Fehler, unter dem Bild: Dort nennt der Satz oben nur die Ursache.
    var autoHinweisKey: String? {
        gescheitert && !anmelden && !hotel && fehlerKey != "error.server.noanswer" ? auto.grundKey : nil
    }

    /// Was das Freigeben kostet, steht vor dem Tipp da.
    var kostenKey: String? { hotel ? "start.brake.cost" : nil }

    /// Alle Sätze der Seite, die über Netz, Schutz und Auto-Schutz etwas behaupten.
    var alleKeys: [String] {
        [titelKey, schutzZeile?.key, autoKey, satzKey, kostenKey, autoHinweisKey].compactMap { $0 }
    }
}
