import Foundation

/// Kurze Sätze zu einer Station oder einem Bericht. Garage, Rundgang, Stationsergebnis und Berichte nutzen dieselben, damit sie
/// nie Verschiedenes behaupten; ein Beispiel-Ergebnis ist überall als „Beispiel“ benannt.
enum StationText {
    /// Garage, erste Zeile: Befund, auffälliger Messwert oder der Name der Station.
    static func title(_ inspection: Inspection?, _ station: StationID, _ finding: Finding?) -> String {
        finding?.title ?? inspection?.issues(at: station).first?.text ?? station.title
    }

    /// Garage, zweite Zeile: „Station 2 · Beispiel · hoch · und 1 weitere“.
    static func detail(_ inspection: Inspection?, _ station: StationID, _ finding: Finding?) -> String {
        var parts = [T("report.station", station.number)]
        if inspection?.record(station).isDemo == true { parts.append(T("demo.tag")) }
        guard let finding, let inspection else {
            parts.append((inspection?.state(station) ?? .open).title)
            return parts.joined(separator: " · ")
        }
        parts.append(finding.confidence.title)
        let more = inspection.counted.filter { $0.station == station }.count + inspection.issues(at: station).count - 1
        if more > 0 { parts.append(T("garage.more", more)) }
        return parts.joined(separator: " · ")
    }

    /// Rundgang: was die letzte Auswertung dieser Station ergab.
    static func lastResult(_ inspection: Inspection, _ station: StationID) -> String? {
        let record = inspection.record(station)
        guard record.done else {
            if let tip = record.retakeTip { return T("walk.unclear", tip) }
            return record.skipped ? T("walk.skipped") : nil
        }
        let here = inspection.findings(at: station).filter(\.counts)
        var parts = here.isEmpty ? [] : [Fmt.findings(here.count) + ": " + here.map(\.title).joined(separator: ", ")]
        parts += inspection.issues(at: station).map(\.text)
        if let tip = record.retakeTip { parts.append(tip) }
        let text = parts.isEmpty ? T("result.verdict.clear") : parts.joined(separator: ". ")
        return record.isDemo ? T("demo.tag") + ": " + text : text
    }

    /// Urteil über eine Station.
    static func verdict(_ inspection: Inspection, _ station: StationID) -> String {
        let active = inspection.findings(at: station).filter(\.counts)
        if active.contains(where: { $0.severity == .critical && $0.confidence != .low }) { return T("result.verdict.workshop") }
        switch inspection.state(station) {
        case .flag: return T("result.verdict.flag")
        case .check: return T("result.verdict.check")
        case .clear, .open: return T("result.verdict.clear")
        }
    }

    /// Liste der Berichte: „22.12. · Beispiel · 12 von 12 fertig · verworfen“.
    static func report(_ inspection: Inspection, discarded: Bool) -> String {
        [Fmt.dayMonth(inspection.started), inspection.hasSample ? T("demo.tag") : nil, T("walk.done", inspection.doneCount),
         discarded ? T("reports.discarded") : nil].compactMap { $0 }.joined(separator: " · ")
    }
}
