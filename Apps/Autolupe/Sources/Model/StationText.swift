import Foundation

/// Kurze Sätze zu einer Station oder einem Bericht. Garage, Rundgang, Stationsergebnis und Berichte nutzen dieselben, damit sie
/// nie Verschiedenes behaupten; ein Beispiel-Ergebnis ist überall als „Beispiel“ benannt.
enum StationText {
    /// Garage, erste Zeile: Fund, auffälliger Messwert oder der Name der Station.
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
        let more = inspection.findings(at: station).filter(\.counts).count + inspection.issues(at: station).count - 1
        if more > 0 { parts.append(T("garage.more", more)) }
        return parts.joined(separator: " · ")
    }

    /// Alle Schäden in einer Zeile: „Riss, Delle und 1 weitere“. `nil` ohne Schaden.
    static func found(_ titles: [String]) -> String? {
        guard !titles.isEmpty else { return nil }
        let named: String = titles.prefix(2).joined(separator: ", ")
        return titles.count > 2 ? named + " " + T("garage.more", titles.count - 2) : named
    }

    /// Rundgang: was die letzte Auswertung dieser Station ergab.
    static func lastResult(_ inspection: Inspection, _ station: StationID) -> String? {
        let record = inspection.record(station)
        guard record.done else {
            if let tip = record.retakeTip { return T("walk.unclear", tip) }
            return record.skipped ? T("walk.skipped") : nil
        }
        let here = inspection.findings(at: station).filter(\.counts)
        // „Nicht weiterfahren“ steht vor allem anderen.
        var parts = inspection.driveStops(at: station).map(\.text)
        if !here.isEmpty { parts.append(Fmt.findings(here.count) + ": " + here.map(\.title).joined(separator: ", ")) }
        parts += inspection.issues(at: station).filter { !$0.isStop }.map(\.text)
        parts += inspection.gaps(at: station).map(\.text)
        if let tip = inspection.openTip(at: station) { parts.append(tip) }
        // Ein Foto entwarnt beim Profil nie: Auch ohne Auffälligkeit bleibt „bitte nachmessen“.
        if station == .tires, parts.isEmpty, let tread = inspection.tread { parts.append(T(tread.key)) }
        parts += treadChecks(inspection, station)
        let text = parts.isEmpty ? T("result.verdict.clear") : sentences(parts)
        return record.isDemo ? T("demo.tag") + ": " + text : text
    }

    /// „Vorn von dir nachgemessen.“
    static func treadChecks(_ inspection: Inspection, _ station: StationID = .tires) -> [String] {
        let record = inspection.record(.tires)
        guard station == .tires, record.done else { return [] }
        return [record.treadFrontChecked == true ? T("tread.front.checked") : nil, record.treadRearChecked == true ? T("tread.rear.checked") : nil].compactMap { $0 }
    }

    /// Sätze aneinanderreihen, ohne doppelten Punkt.
    static func sentences(_ parts: [String]) -> String {
        parts.enumerated().map { index, part in
            index < parts.count - 1 && !(part.last.map { ".!?".contains($0) } ?? true) ? part + "." : part
        }.joined(separator: " ")
    }

    /// Zahl der Funde für Vergleich und Listen. „Ohne Fund“ nur, wenn alle zwölf Stationen beurteilt sind.
    static func count(_ inspection: Inspection) -> String {
        inspection.remarkCount == 0 && inspection.judgedStations.count < StationID.allCases.count
            ? T("report.partly") : Fmt.findings(inspection.remarkCount)
    }

    /// Vergleich, unter dem Namen: „Nicht weiterfahren“ und wie viele Stationen nicht zu beurteilen waren.
    static func compareNotes(_ inspection: Inspection) -> [String] {
        let unchecked = inspection.doneCount - inspection.judgedStations.count
        return [inspection.driveStops.contains(where: \.forbidsDriving) ? T("stop.title") : nil,
                unchecked > 0 ? T("compare.unchecked", unchecked) : nil].compactMap { $0 }
    }

    /// Urteil über eine Station.
    static func verdict(_ inspection: Inspection, _ station: StationID) -> String {
        if inspection.driveStops(at: station).contains(where: \.forbidsDriving) { return T("stop.title") }
        let active = inspection.findings(at: station).filter(\.counts)
        if active.contains(where: { ($0.severity == .critical && $0.confidence != .low && $0.kind != "warning_light") || ($0.kind == "brake" && $0.isFlag) }) { return T("result.verdict.workshop") }
        switch inspection.state(station) {
        case .flag: return T("result.verdict.flag")
        case .check: return T("result.verdict.check")
        case .unchecked: return T("result.verdict.unchecked")
        case .clear, .open: return T(station == .tires && inspection.tread != nil ? "result.verdict.tires" : "result.verdict.clear")
        }
    }

    /// Liste der Berichte: „22.12. · Beispiel · 12 von 12 fertig · verworfen“.
    static func report(_ inspection: Inspection, discarded: Bool) -> String {
        [Fmt.dayMonth(inspection.started), inspection.hasSample ? T("demo.tag") : nil, T("walk.done", inspection.doneCount),
         discarded ? T("reports.discarded") : nil].compactMap { $0 }.joined(separator: " · ")
    }
}
