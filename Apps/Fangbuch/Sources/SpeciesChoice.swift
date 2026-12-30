import Foundation

/// Ist die Art aus dem Foto unsicher, stehen auf der Fangkarte zwei bis drei Arten mit Unterscheidungsmerkmal zur Wahl (reine Logik,
/// getestet). Zuerst der Vorschlag, dann die Verwechslungsarten der Auswertung; nennt sie keine, kommen die aus der festen Liste.
/// Das ändert kein Urteil: Dafür gilt weiter `RuleCheck`.
struct SpeciesChoice: Identifiable, Equatable {
    let species: FishSpecies
    let name: String
    /// Woran man die Art erkennt; leer, wenn es dazu nichts Belastbares gibt.
    let trait: String

    var id: String { species.rawValue + "." + name }

    static func isDoubtful(_ analysis: CatchAnalysis, chosen: FishSpecies?) -> Bool {
        chosen == nil && analysis.isUsable && analysis.species.confidence != "high"
    }

    static func list(for analysis: CatchAnalysis) -> [SpeciesChoice] {
        let own = analysis.fishSpecies
        var choices = [SpeciesChoice(species: own, name: analysis.speciesName, trait: trait(own))]
        for other in analysis.alternatives where choices.count < 3 {
            let species = other.fish
            let name = species == .other ? other.name : species.title
            guard !name.isEmpty, !choices.contains(where: { $0.name == name }) else { continue }
            let difference = other.difference.trimmingCharacters(in: .whitespacesAndNewlines)
            choices.append(SpeciesChoice(species: species, name: name, trait: difference.isEmpty ? trait(species) : difference))
        }
        guard choices.count < 2 else { return choices }
        for species in partners(own) where choices.count < 3 {
            choices.append(SpeciesChoice(species: species, name: species.title, trait: trait(species)))
        }
        return choices
    }

    /// Feste Verwechslungsarten; für Arten ohne eine nur zur Anzeige die nächstliegende.
    static func partners(_ species: FishSpecies) -> [FishSpecies] {
        switch species {
        case .pike: return [.zander]
        case .tench: return [.carp]
        case .eel: return [.burbot]
        case .sturgeon: return [.catfish]
        default: return species.lookalikes
        }
    }

    static func trait(_ species: FishSpecies) -> String {
        species == .other ? "" : T("species.trait.\(species.rawValue)")
    }
}
