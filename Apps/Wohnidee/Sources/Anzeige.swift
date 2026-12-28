import Foundation

/// Regler der Farbprobe: 0 % ist die engste, 100 % die weiteste Stufe. Zahl und Griff kommen aus demselben Wert und passen darum immer zusammen.
enum Farbweite {
    static func percent(_ tolerance: Double) -> Int {
        let range = WallPaint.toleranceRange
        return Int((min(max((tolerance - range.lowerBound) / (range.upperBound - range.lowerBound), 0), 1) * 100).rounded())
    }

    static func tolerance(_ percent: Double) -> Double {
        let range = WallPaint.toleranceRange
        return range.lowerBound + min(max(percent, 0), 100).rounded() / 100 * (range.upperBound - range.lowerBound)
    }

    /// Mitte des Griffs auf einem Weg dieser Länge.
    static func position(_ tolerance: Double, on way: Double) -> Double { Double(percent(tolerance)) / 100 * way }

    static func text(_ tolerance: Double) -> String {
        (Double(percent(tolerance)) / 100).formatted(.percent.precision(.fractionLength(0)).locale(AppLanguage.locale))
    }
}

/// Was unter der Farbprobe steht: Einen Regler gibt es erst, wenn eine Wand gefärbt ist.
enum Reglerstand: Equatable {
    case noWall, searching, ready

    init(hasWall: Bool, isWorking: Bool, hasSearched: Bool) {
        // Auch im kurzen Moment, bevor die Rechnung anläuft.
        if !hasSearched, isWorking || hasWall { self = .searching } else { self = hasWall ? .ready : .noWall }
    }
}

extension Farbfrage {
    /// Ein Satz unter der Frage: „Salbei, 10 l. Den Preis tragen Sie später ein.“
    func text(colour: String) -> String {
        switch self {
        case .newStep(let amount): return T("paint.add.d", colour, amount)
        case .note(let own, let result): return T("paint.note.now", own) + "\n" + T("paint.note.after", result)
        }
    }

    var title: String { if case .note = self { return T("paint.note.q") } else { return T("paint.add.q") } }
    var yes: String { if case .note = self { return T("paint.note.yes") } else { return T("paint.add.yes") } }
    var no: String { if case .note = self { return T("paint.note.no") } else { return T("paint.add.no") } }
}

extension Farbfrage: Identifiable {
    var id: String {
        switch self {
        case .newStep(let amount): return "step " + amount
        case .note(let own, let result): return "note " + own + "\n" + result
        }
    }
}

/// Automatische Bildschirmfotos: Bis das gewünschte Blatt offen ist, bleibt der Bildschirm leer. Sonst hält die Aufnahme eine Seite für fertig,
/// auf der das Blatt erst noch hochkommt.
enum Bildlauf {
    static let ready = Notification.Name("wohnidee.shot.ready")
    static var waits: Bool { ["shotStart", "shotOpen"].contains { UserDefaults.standard.string(forKey: $0) != nil } }
    static func isReady() { NotificationCenter.default.post(name: ready, object: nil) }
}
