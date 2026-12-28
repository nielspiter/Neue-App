import Foundation

/// „Bin ich gerade geschützt?“ in einer Zeile, bei jeder Störung direkt unter dem Titel. Rein und als Tabelle getestet (`SchutzlageTests`).
/// Sagt nie mehr, als belegt ist: „angehalten“ nur, wenn iOS die Notbremse wirklich eingeschaltet hat und einen Tunnel aufbauen will.
enum Schutzlage: String, CaseIterable {
    /// Notbremse: Internet angehalten, bis der Tunnel steht.
    case angehalten
    /// Für die Anmeldeseite ist die Notbremse gerade ausgesetzt: Es gibt keinen Tunnel und nichts hält das Internet an.
    case ausgesetzt
    /// Tunnel hängt und nimmt nachweislich allen Verkehr auf: Es lädt nichts.
    case still
    /// Tunnel hängt; ob alles hindurch müsste, ist nicht belegt.
    case unterbrochen
    /// Tunnel hängt, er trug aber nur das Heimnetz.
    case direkt
    /// Kein Tunnel in einem WLAN ohne Kennwort, mit alter Verschlüsselung, mit Kennwort, in einem vertrauten WLAN, im Mobilfunk.
    case offen, schwach, kennwort, vertraut, mobilfunk
    /// Kein Tunnel, das iPhone hängt an einem Kabel.
    case kabel
    /// Kein Tunnel, Netz unbekannt.
    case ohne
    case keinNetz

    var key: String { "schutz." + rawValue }

    /// Kürzer für sehr große Schrift.
    var kurzKey: String {
        switch self {
        case .offen, .schwach, .ausgesetzt: return "schutz.kurz.ungeschuetzt"
        case .angehalten: return "schutz.kurz.angehalten"
        case .kennwort, .mobilfunk, .kabel, .vertraut, .ohne: return "schutz.ohne"
        case .still, .unterbrochen, .direkt, .keinNetz: return key
        }
    }

    /// Rot, wo Daten ungeschützt hinausgehen oder hinausgehen könnten.
    var istRot: Bool {
        switch self {
        case .offen, .schwach, .unterbrochen, .ausgesetzt: return true
        case .angehalten, .still, .direkt, .kennwort, .vertraut, .mobilfunk, .kabel, .ohne, .keinNetz: return false
        }
    }

    /// `haelt`: Die Notbremse ist bei iOS an und iOS baut gerade einen Tunnel auf oder will es gleich. `belegt`: Der Tunnel nimmt
    /// nachweislich alles auf. `ausgesetzt`: Die Notbremse ruht für die Anmeldeseite. nil: Titel und Bild sagen es schon (Start ohne Störung,
    /// Aufbau, verbunden).
    static func von(_ z: TunnelZustand, unterbrochen: Bool, gescheitert: Bool, haelt: Bool, belegt: Bool, nurHeimnetz: Bool,
                    netzDa: Bool, befund: WLANBefund?, ausgesetzt: Bool = false) -> Schutzlage? {
        switch z {
        case .verbunden, .trennt:
            return nil
        case .verbindet:
            if !netzDa { return .keinNetz }
            if haelt { return .angehalten }
            guard unterbrochen else { return nil }
            if nurHeimnetz { return .direkt }
            return belegt ? .still : .unterbrochen
        case .aus, .nichtEingerichtet:
            if gescheitert, !netzDa { return .keinNetz }
            if ausgesetzt { return .ausgesetzt }
            if haelt { return .angehalten }
            guard gescheitert else { return nil }
            switch befund?.sicherheit {
            case .offen: return .offen
            case .wep: return .schwach
            case .wpaPersonal, .wpaEnterprise: return befund?.vertraut == true ? .vertraut : .kennwort
            case .keinWLAN:
                switch befund?.netz {
                case .kabel: return .kabel
                case .keines: return .keinNetz
                case .mobilfunk, .wlan, nil: return .mobilfunk
                }
            case .unbekannt, nil: return .ohne
            }
        }
    }

    /// Hält die Notbremse gerade an? Nur wenn iOS den Tunnel hier von selbst aufbaut, nie in der Pause, im vertrauten WLAN oder im Mobilfunk,
    /// den der Auto-Schutz auslässt: Dort gibt ein abgerissener Tunnel das Internet nach einer Minute frei.
    static func haelt(notbremse: Bool, nurHeimnetz: Bool, zustand: TunnelZustand, auto: TunnelBedienung.AutoStand) -> Bool {
        guard notbremse, !nurHeimnetz else { return false }
        switch zustand {
        case .verbindet: return [.bereit, .startetGleich, .versucht, .nochAn].contains(auto)
        case .aus: return [.startetGleich, .versucht, .zuAnderem].contains(auto)
        case .verbunden, .trennt, .nichtEingerichtet: return false
        }
    }

    /// Notbremse im Hotel: Sie sperrt auch die Anmeldeseite, und Homevia kann sie dann nicht erkennen. Nach einem Fehlversuch im WLAN nennt der
    /// Start deshalb diesen Ausweg.
    static func fragtNachHotel(_ lage: Schutzlage?, gescheitert: Bool, befund: WLANBefund?) -> Bool {
        lage == .angehalten && gescheitert && befund?.sicherheit != .keinWLAN
    }
}
