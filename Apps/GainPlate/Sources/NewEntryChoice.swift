import Foundation

/// Die fünf Wege im Blatt „Eintragen“ der neuen Oberfläche (Paket P5), hinter dem Knopf in der Mitte der Menüleiste.
/// Reine Zuordnung zu den vorhandenen Abläufen, keine eigene Eintragslogik.
enum NewEntryChoice: String, CaseIterable, Identifiable {
    case photo, barcode, search, saved, training, weight

    var id: String { rawValue }

    /// Was beim Antippen geschieht: vorhandene Abläufe der App.
    enum Action: Equatable {
        /// Kamera des Foto-Ablaufs (`openScan()` in `RootView`).
        case scan
        /// Blatt `QuickAddView` mit diesem Start.
        case quickAdd(QuickAddView.Start)
        /// Blatt `ExerciseAddSheet`.
        case exercise
        /// Blatt `WeightEntrySheet`.
        case weight
    }

    var action: Action {
        switch self {
        case .photo: return .scan
        case .barcode: return .quickAdd(.barcode)
        case .search: return .quickAdd(.search)
        // D78 (Leitbild Nr. 49): öffnet die Suche im Reiter „Gespeichert“ (`NewEntrySheet`); sonst wie Suchen.
        case .saved: return .quickAdd(.search)
        case .training: return .exercise
        case .weight: return .weight
        }
    }

    /// Start des Blatts `QuickAddView`, falls dieser Weg es öffnet.
    var quickAddStart: QuickAddView.Start? {
        if case .quickAdd(let start) = action { return start }
        return nil
    }

    var systemImage: String {
        switch self {
        case .photo: return "camera"
        case .barcode: return "barcode.viewfinder"
        case .search: return "magnifyingglass"
        case .saved: return "bookmark"
        case .training: return "figure.run"
        case .weight: return "scalemass"
        }
    }

    var titleKey: String { "np45.choice." + rawValue }
    var detailKey: String { "np45.choice." + rawValue + ".d" }

    /// Schutz wie bisher: Training nicht im Schutzfall (`ExerciseRules.showsSection`), Gewicht nicht bei Essstörungs-Vorsicht
    /// (`Protection.offersWeightQuickAction`).
    static func visible(exerciseOffered: Bool, weightOffered: Bool) -> [NewEntryChoice] {
        allCases.filter { choice in
            switch choice {
            case .training: return exerciseOffered
            case .weight: return weightOffered
            default: return true
            }
        }
    }
}
