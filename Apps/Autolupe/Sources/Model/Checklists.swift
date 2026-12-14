import Foundation

/// Checklisten zum Abhaken (ohne KI, ohne Netz): Probefahrt, Unterlagen, Kaufvertrag, Fragen an den Verkäufer.
/// Häkchen gelten je Auto (Garage) und bleiben auf dem iPhone.
enum Checklist: String, CaseIterable, Identifiable, Sendable {
    case drive, papers, contract, questions

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .drive: return "cl.drive"
        case .papers: return "cl.papers"
        case .contract: return "cl.contract"
        case .questions: return "cl.questions"
        }
    }

    var itemKeys: [String] {
        switch self {
        case .drive:
            return ["cl.drive.1", "cl.drive.2", "cl.drive.3", "cl.drive.4", "cl.drive.5", "cl.drive.6", "cl.drive.7"]
        case .papers:
            return ["cl.papers.1", "cl.papers.2", "cl.papers.3", "cl.papers.4", "cl.papers.5", "cl.papers.6"]
        case .contract:
            return ["cl.contract.1", "cl.contract.2", "cl.contract.3", "cl.contract.4", "cl.contract.5", "cl.contract.6"]
        case .questions:
            return ["cl.questions.1", "cl.questions.2", "cl.questions.3", "cl.questions.4", "cl.questions.5", "cl.questions.6"]
        }
    }
}

/// Zeitleiste der Besichtigung auf dem Start: FIN · Rundgang · Probefahrt · Papiere · Verhandeln.
enum Milestone: CaseIterable, Sendable {
    case vin, walk, drive, papers, negotiate

    var titleKey: String {
        switch self {
        case .vin: return "ms.vin"
        case .walk: return "ms.walk"
        case .drive: return "ms.drive"
        case .papers: return "ms.papers"
        case .negotiate: return "ms.negotiate"
        }
    }
}

extension GarageStore {
    func checkedCount(_ list: Checklist, car: UUID?) -> Int {
        list.itemKeys.filter { isChecked($0, car: car) }.count
    }

    /// Ist ein Schritt der Zeitleiste erledigt?
    func isDone(_ milestone: Milestone, car: Car) -> Bool {
        switch milestone {
        case .vin: return VIN(car.vin).isWellFormed
        case .walk: return (latestInspection(for: car.id)?.doneCount ?? 0) >= 9
        case .drive: return checkedCount(.drive, car: car.id) == Checklist.drive.itemKeys.count
        case .papers: return checkedCount(.papers, car: car.id) == Checklist.papers.itemKeys.count
        case .negotiate: return checkedCount(.contract, car: car.id) == Checklist.contract.itemKeys.count
        }
    }
}
