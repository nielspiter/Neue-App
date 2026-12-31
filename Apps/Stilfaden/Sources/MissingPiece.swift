import Foundation
import PhotoCore

/// Schrank gefüllt und trotzdem keine Kombi (neue Gestaltung): welche Art fehlt, damit es eine wird. Dieselben Regeln wie im `OutfitPlanner`.
enum MissingPiece: Equatable {
    case top, bottom, both

    /// `nil`: Der Schrank ist leer, oder es gibt schon eine Kombi (Kleid oder Oberteil mit Hose oder Rock).
    static func find(in closet: [PlannerPiece], weather: Weather) -> MissingPiece? {
        guard !closet.isEmpty else { return nil }
        let kinds = Set(closet.filter { OutfitPlanner.allowed($0, weather: weather) }.map(\.category))
        if kinds.contains(.dress) { return nil }
        switch (kinds.contains(.top), kinds.contains(.bottom)) {
        case (true, true): return nil
        case (true, false): return .bottom
        case (false, true): return .top
        case (false, false): return .both
        }
    }

    var categories: [GarmentCategory] {
        switch self {
        case .top: return [.top]
        case .bottom: return [.bottom]
        case .both: return [.top, .bottom]
        }
    }

    var titleKey: String {
        switch self {
        case .top: return "gap.title.top"
        case .bottom: return "gap.title.bottom"
        case .both: return "gap.title.both"
        }
    }

    /// Das Fehlende liegt im Schrank, passt aber nicht zum gewählten Wetter: Dann hilft auch ein anderes Wetter.
    func isWeather(_ closet: [PlannerPiece], weather: Weather) -> Bool {
        categories.contains { kind in closet.contains { $0.category == kind && !OutfitPlanner.allowed($0, weather: weather) } }
    }

    /// Grundteile, die genau diese Lücke füllen und zum Wetter passen.
    func starters(weather: Weather) -> [StarterPiece] {
        categories.flatMap { kind in
            StarterPiece.all.filter { $0.category == kind && OutfitPlanner.allowed($0.piece, weather: weather) }
        }
    }

    /// Was schon da ist und auf dem Faden wartet: zuerst, was man anzieht, höchstens drei Teile.
    static func waiting(_ closet: [PlannerPiece], weather: Weather, limit: Int = 3) -> [UUID] {
        let ready = closet.filter { OutfitPlanner.allowed($0, weather: weather) }
        let list = ready.isEmpty ? closet : ready
        let mains = list.filter { OutfitPlanner.isMain($0) }
        let others = list.filter { !OutfitPlanner.isMain($0) }
        return Array((mains + others).prefix(limit)).map(\.id)
    }
}

/// Foto ohne auswertbare Kleidung (neue Gestaltung): was beim nächsten zu beachten ist, höchstens drei Punkte.
enum RetakeTips {
    static func keys(isPiece: Bool, several: Bool) -> [String] {
        if isPiece { return ["retake.single", "retake.near", "retake.light"] }
        return several ? ["retake.person", "retake.whole", "retake.light"] : ["retake.whole", "retake.near", "retake.light"]
    }
}
