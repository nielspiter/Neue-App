import Foundation

/// Eine Kachel der Rundgang-Tafel (neue Gestaltung der Garage): was sie von ihrer Station zeigt. Reine Regel (getestet).
struct StationTile: Identifiable, Equatable {
    enum Mark: Equatable {
        /// Hier geht der Rundgang weiter.
        case next
        case open
        /// Ohne Fund: nur dann steht der grüne Haken da.
        case clear
        /// Fotografiert, aber nicht beurteilt: eigenes Zeichen, nie ein Haken.
        case unchecked
        /// Fund oder auffälliger Messwert, mit seinem Namen; der wichtigste zuerst.
        case found([String])
    }

    let station: StationID
    let mark: Mark
    /// Stand in Worten, auch für VoiceOver.
    let stateTitle: String

    var id: StationID { station }

    init(_ station: StationID, in inspection: Inspection) {
        let state = inspection.state(station)
        self.station = station
        stateTitle = state.title
        switch state {
        case .open:
            mark = inspection.resumeStation == station ? .next : .open
        case .clear:
            mark = .clear
        case .unchecked:
            mark = .unchecked
        case .check, .flag:
            let names = Self.names(station, in: inspection)
            mark = .found(names.isEmpty ? [state.title] : names)
        }
    }

    /// Auf dem Schild ist Platz für zwei Namen; vorgelesen werden alle.
    var tag: String? {
        guard case .found(let names) = mark else { return nil }
        return names.prefix(2).joined(separator: ", ")
    }

    var spoken: String {
        var words: [String] = [stateTitle]
        if case .found(let names) = mark { words += names.filter { $0 != stateTitle } }
        return T("a11y.station", station.number, station.title, words.joined(separator: ", "))
    }

    /// Im fertigen Rundgang steht die Station mit dem wichtigsten Schaden groß da. Vorher bleibt der nächste Schritt der Blickfang.
    static func focus(in inspection: Inspection) -> StationID? {
        guard inspection.isComplete else { return nil }
        return inspection.counted.first?.station
    }

    /// Zählende Funde der Station, der wichtigste zuerst.
    static func findings(_ station: StationID, in inspection: Inspection) -> [Finding] {
        let here: [Finding] = inspection.findings(at: station).filter { $0.counts }
        return here.sorted(by: Damage.isMoreImportant)
    }

    private static func names(_ station: StationID, in inspection: Inspection) -> [String] {
        // Warnleuchten zuerst: Sie können ein Stopp sein.
        let issues = inspection.issues(at: station)
        var names: [String] = issues.contains { $0.isWarningLight } ? [T("kind.warning_light")] : []
        // Hinweise ohne Abschlag stehen hinter den zählenden Funden, verworfene gar nicht.
        let here: [Finding] = inspection.findings(at: station)
        names += here.sorted(by: Damage.isMoreImportant).map(\.kindTitle)
        for issue in issues {
            switch issue {
            case .stopLights, .blinkingLights, .handbrakeLights, .manualLights, .unknownLights, .warningLights: break
            case .lowTread: names.append(T("kind.tire"))
            case .odometer: names.append(T("kind.odometer"))
            }
        }
        var seen = Set<String>()
        return names.filter { seen.insert($0).inserted }
    }
}
