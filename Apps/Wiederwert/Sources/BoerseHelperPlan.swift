import Foundation

/// WW-0207 (Liste fehlender Logik Nr. 1, Wiederwert-Strang 23:03): Was die Einstell-Hilfe kopieren darf. Grundsatz: Der
/// Nutzer sieht bei der Börse nie andere Werte als die, die er geprüft hat.
/// - Ohne Anzeige je Börse (heutiger Weg, bis die neue Ansicht steht): wie bisher der Vorschlag aus den gemeinsamen Angaben.
/// - Mit Anzeige je Börse: nur die geprüften Werte (Vorschlag mit eigenen Werten, WW-0198). Hat sich seit dem Prüfen etwas
///   geändert (eigener Wert oder gemeinsame Angabe), kopiert die Hilfe nichts, sondern schickt zurück zu „Anzeige prüfen“
///   und nennt die Felder.
/// - „Änderung übernehmen“: nur die seit der Übergabe geänderten Felder (unbekannt = alle; unverändert = keine).
/// Reine Logik; die Ansicht folgt nach der Wahl des Inhabers.
enum BoerseHelperPlan: Equatable {
    case legacy([BoerseStep])
    case ready([BoerseStep])
    case needsCheck(changed: [BoerseField])

    static func make(proposal: [BoerseStep], draft: BoerseDraft?, onlyChanges knowledge: HandoverKnowledge? = nil,
                     boerse: Boerse? = nil) -> BoerseHelperPlan {
        guard let draft else { return .legacy(filtered(proposal, knowledge)) }
        let shown = BoerseDrafts.applying(proposal, draft: draft, boerse: boerse)
        guard BoerseDrafts.isChecked(shown, draft: draft) else {
            let snapshot = draft.checkedValues
            let changed = snapshot == nil ? shown.map(\.field)
                : BoerseChanges.changed(shown, since: snapshot) + BoerseChanges.removed(shown, since: snapshot)
            return .needsCheck(changed: Boerse.orderedFields(changed))
        }
        return .ready(filtered(shown, knowledge))
    }

    /// Schritte, die tatsächlich angeboten werden (leer bei `needsCheck`).
    var steps: [BoerseStep] {
        switch self {
        case .legacy(let steps), .ready(let steps): return steps
        case .needsCheck: return []
        }
    }

    private static func filtered(_ steps: [BoerseStep], _ knowledge: HandoverKnowledge?) -> [BoerseStep] {
        switch knowledge {
        case nil, .notHandedOver?, .unknown?: return steps
        case .unchanged?: return []
        case .changed(let changed, _)?: return steps.filter { changed.contains($0.field) }
        }
    }
}

extension Boerse {
    /// Felder in fester Reihenfolge (`BoerseField.allCases`), ohne Doppelte.
    static func orderedFields(_ fields: [BoerseField]) -> [BoerseField] {
        BoerseField.allCases.filter { fields.contains($0) }
    }
}

extension ClosetItem {
    /// WW-0207: Plan der Einstell-Hilfe für diese Börse – Vorschlag aus Sache und festen Angaben der Börse, eigene Werte,
    /// „geprüft“-Sperre und (bei „Änderung übernehmen“) nur die geänderten Felder.
    func helperPlan(boerse: Boerse, setup: BoerseSetup, showPrice: Bool, onlyChanges: Bool = false,
                    defaults: UserDefaults = .standard, newSurface: Bool = NewSurface.isOn) -> BoerseHelperPlan {
        let preferences = BoersePreferences.load(for: boerse.id, defaults: defaults)
        let proposal = BoerseDrafts.proposal(for: self, boerse: boerse, setup: setup, preferences: preferences,
                                             showPrice: showPrice, confirmed: confirmedFacts, newSurface: newSurface)
        let draft = self.draft(on: boerse.id)
        let shown = BoerseDrafts.applying(proposal, draft: draft, boerse: boerse)
        let knowledge = onlyChanges ? handoverKnowledge(shown, on: boerse.id, photos: photoFingerprint) : nil
        return BoerseHelperPlan.make(proposal: proposal, draft: draft, onlyChanges: knowledge, boerse: boerse)
    }
}
