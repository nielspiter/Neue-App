import Foundation

// Robustheit (Auftrag „kleine Portionen und Fehlerfälle“): reine Regeln ohne Ansicht, damit Tests sie festhalten.
// - Kleine Portionen ändert man über die Oberfläche, nicht über die KI: eine Zeile „Weniger als gedacht?“ im Ergebnis.
// - Ohne Schätzung (kein Netz, Tagesgrenze, kein Zugang) führen immer dieselben drei Wege weiter: von Hand, Strichcode,
//   Suche. Sie brauchen keine KI und gehen immer.

/// „Weniger als gedacht?“ im Foto-Ergebnis: Bei kleinen Schätzungen liegt die KI eher zu hoch. Darum steht die Menge
/// dann hervorgehoben direkt unter der Zahl, mit „Kleiner Teller“, „Etwa die Hälfte“ und „Menge ändern“, je ein Tipp.
/// Die Grenze gilt für den ganzen servierten Teller (Portion 1 ×, alles gegessen), damit die Zeile nach einem Tipp
/// nicht verschwindet. Die Faktoren der Schätzung (`Estimate.swift`) bleiben unverändert.
enum SmallPortionRow {
    /// Unter etwa so viel kcal gilt ein Teller als klein.
    static let thresholdKcal: Double = 350

    /// Hervorgehoben zeigen? Nur bei Essen mit einer Schätzung über null und unter der Grenze.
    static func isSmall(servedKcal: Double, isFood: Bool) -> Bool {
        guard isFood, servedKcal.isFinite else { return false }
        return servedKcal > 0 && servedKcal < thresholdKcal
    }

    /// „Kleiner Teller“ als eigene Taste? Nicht, wenn die eine Rückfrage des Tellers schon die Tellergröße ist.
    static func offersSmallPlate(question: PlateQuestion) -> Bool { question != .plate }

    /// Portion für „Kleiner Teller“: wie die Antwort „Klein“ auf die Tellerfrage (¾ ×).
    static var smallPlatePortion: Double { PlateSizeAnswer.small.scale }

    static func isSmallPlate(_ portion: Double) -> Bool { abs(portion - smallPlatePortion) < 0.01 }

    /// Tipp auf „Kleiner Teller“: an = ¾ ×, noch einmal = zurück auf 1 ×.
    static func toggledPortion(_ portion: Double) -> Double {
        isSmallPlate(portion) ? 1 : smallPlatePortion
    }
}

/// Wege ohne KI-Schätzung. Sie stehen überall dort, wo keine Schätzung möglich ist: nach einem Netzfehler, bei der
/// Tagesgrenze und ohne Zugang. Jeder Weg öffnet das Blatt „Eintragen“ am passenden Reiter.
enum NoEstimateWay: String, CaseIterable, Identifiable {
    case manual, barcode, search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .manual: return T("pay5.manual")
        case .barcode: return T("rob.way.barcode")
        case .search: return T("rob.way.search")
        }
    }

    var symbol: String {
        switch self {
        case .manual: return "number"
        case .barcode: return "barcode.viewfinder"
        case .search: return "magnifyingglass"
        }
    }

    /// Reiter im Blatt „Eintragen“.
    var tab: LogTab {
        switch self {
        case .manual: return .quick
        case .barcode: return .scan
        case .search: return .search
        }
    }

    /// Start des Blatts „Eintragen“, wenn es neu geöffnet wird.
    var start: QuickAddView.Start {
        switch self {
        case .manual: return .manual
        case .barcode: return .barcode
        case .search: return .search
        }
    }
}
