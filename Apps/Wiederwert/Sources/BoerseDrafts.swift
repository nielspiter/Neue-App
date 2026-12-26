import Foundation

/// WW-0198 (Inhaber-Video 9.12.2026, B5/B6; Entscheidung Wiederwert-Strang 22:14): Anzeige je Sache und Börse.
/// Vorschlag = Angaben der Sache (Titel, Text, Zustand, Marke, Größe, dein Preis) mit den festen Angaben dieser Börse
/// (WW-0195: Versand, PLZ, Verhandlungsbasis). Ändert der Nutzer ein Feld nur für diese Börse, wird es als eigener Wert
/// gemerkt; alle anderen Felder folgen weiter den gemeinsamen Angaben. Setzt er es auf den Vorschlag zurück, gilt wieder
/// der gemeinsame Wert. „Geprüft“ gilt nur, solange die Werte seit dem Prüfen gleich sind. Kein empfohlener Preis: Der Preis
/// bleibt „Dein Preis“ (Ja des Inhabers fehlt). Nur auf diesem iPhone. Die Ansicht folgt nach der Wahl des Inhabers.
struct BoerseDraft: Codable, Equatable {
    /// Eigene Werte nur für diese Börse (Feld → Text).
    var overrides: [String: String] = [:]
    /// Werte beim letzten „geprüft“; `nil` = nie geprüft.
    var checkedValues: [String: String]?
    var checkedAt: Date?
}

enum BoerseDrafts {
    /// Einrichtung mit den festen Angaben dieser Börse (PLZ, Versand ja/nein, Verhandlungsbasis).
    static func setup(_ base: BoerseSetup, with preferences: BoerseDefaults) -> BoerseSetup {
        var setup = base
        setup.zip = preferences.zip
        setup.ships = BoerseSetup.ships(from: preferences.shipping)
        setup.negotiable = preferences.negotiable
        return setup
    }

    /// Angaben der Sache mit den festen Angaben der Börse (auch der Titel, den Kleinanzeigen in seiner App selbst setzt).
    static func facts(for item: ClosetItem, boerse: Boerse, setup base: BoerseSetup, preferences: BoerseDefaults,
                      showPrice: Bool, confirmed: Set<String>, newSurface: Bool = NewSurface.isOn,
                      newFlow: Bool = NewFlow.isOn) -> BoerseItemFacts? {
        BoerseAssistant.facts(for: item, boerse: boerse, setup: setup(base, with: preferences),
                              showPrice: showPrice, confirmed: confirmed, shipping: preferences.shipping,
                              newSurface: newSurface, carrier: preferences.carrier,
                              signature: preferences.signature, newFlow: newFlow)
    }

    /// Vorschlag für diese Börse aus den Angaben der Sache und den festen Angaben der Börse.
    static func proposal(for item: ClosetItem, boerse: Boerse, setup base: BoerseSetup, preferences: BoerseDefaults,
                         showPrice: Bool, confirmed: Set<String>, newSurface: Bool = NewSurface.isOn,
                         newFlow: Bool = NewFlow.isOn) -> [BoerseStep] {
        guard let facts = Self.facts(for: item, boerse: boerse, setup: base, preferences: preferences, showPrice: showPrice,
                                confirmed: confirmed, newSurface: newSurface, newFlow: newFlow) else { return [] }
        return BoerseAssistant.steps(for: boerse, facts: facts)
    }

    /// Vorschlag mit den eigenen Werten dieser Börse. Eigene Werte gelten nur für Felder, die die Börse hat.
    /// WW-0220: Mit `boerse` kommen auch Felder dazu, die im Vorschlag fehlten (z. B. Preis, Postleitzahl) und nur in dieser
    /// Anzeige eingetragen wurden („Fehlt – eintragen“), in der Reihenfolge des Formulars der Börse.
    static func applying(_ proposal: [BoerseStep], draft: BoerseDraft?, boerse: Boerse? = nil) -> [BoerseStep] {
        guard let overrides = draft?.overrides, !overrides.isEmpty else { return proposal }
        let replaced = proposal.map { step -> BoerseStep in
            guard let own = overrides[step.field.rawValue] else { return step }
            return BoerseStep(field: step.field, value: own, source: .appText, copies: step.copies)
        }
        // P2: Preis und Preisart dieser Börse gelten auch für die Preiszeile im Text.
        guard let boerse else { return PriceLine.synced(replaced, proposal: proposal, boerse: nil) }
        let present = Set(proposal.map(\.field))
        let extra: [BoerseStep] = boerse.fields.compactMap { field -> BoerseStep? in
            // Eigener Titel nie dort, wo die Börse ihn selbst setzt (Kleinanzeigen-KI).
            guard !present.contains(field), !(field == .title && boerse.setsTitleItself),
                  let own = overrides[field.rawValue] else { return nil }
            return BoerseStep(field: field, value: own, source: .appText, copies: BoerseAssistant.copies(field, on: boerse))
        }
        guard !extra.isEmpty else { return PriceLine.synced(replaced, proposal: proposal, boerse: boerse) }
        let all: [BoerseStep] = replaced + extra
        return PriceLine.synced(boerse.fields.compactMap { field in all.first { $0.field == field } }, proposal: proposal, boerse: boerse)
    }

    /// WW-0220: Felder des Formulars, die in dieser Anzeige noch fehlen und sich eintragen lassen.
    static let fillable: [BoerseField] = [.title, .description, .category, .brand, .size, .condition, .price, .priceKind,
                                          .shipping, .parcelSize, .location]

    static func missing(_ shown: [BoerseStep], boerse: Boerse) -> [BoerseField] {
        let present = Set(shown.map(\.field))
        return boerse.fields.filter { field in
            fillable.contains(field) && !present.contains(field) && !(field == .title && boerse.setsTitleItself)
        }
    }

    /// Ein Feld nur für diese Börse ändern. Gleich dem Vorschlag (oder leer) = eigener Wert entfällt, das Feld folgt wieder
    /// den gemeinsamen Angaben.
    static func overriding(_ draft: BoerseDraft?, field: BoerseField, value: String, proposal: [BoerseStep]) -> BoerseDraft {
        var result = draft ?? BoerseDraft()
        var trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        var suggested = proposal.first { $0.field == field }?.value
        if field == .description {
            // Die Zeile kann den Preis dieser Börse nennen, den gemeinsamen oder den einer anderen Börse (Text für alle übernommen).
            let own = draft?.overrides[BoerseField.price.rawValue].flatMap { Selling.parsePrice($0) }
            trimmed = PriceLine.masked(trimmed, prices: [own, PriceLine.amount(proposal)])
            suggested = suggested.map { PriceLine.masked($0, shown: proposal) }
        }
        if trimmed.isEmpty || trimmed == suggested {
            result.overrides[field.rawValue] = nil
        } else {
            result.overrides[field.rawValue] = trimmed
        }
        return result
    }

    /// Eine Änderung für alle Börsen übernehmen: Aus einer Beschreibung kommt nicht der Preis der Börse mit, bei der sie getippt wurde (Q1).
    /// `shown`: was dort gerade zu sehen war.
    static func shared(_ value: String, field: BoerseField, shown: [BoerseStep]) -> String {
        field == .description ? PriceLine.masked(value, shown: shown) : value
    }

    /// Als geprüft vermerken (mit den gerade gezeigten Werten).
    static func checking(_ draft: BoerseDraft?, steps: [BoerseStep], now: Date) -> BoerseDraft {
        var result = draft ?? BoerseDraft()
        result.checkedValues = BoerseChanges.snapshot(steps)
        result.checkedAt = now
        return result
    }

    /// Geprüft, und seither unverändert (auch nicht über eine gemeinsame Angabe)?
    static func isChecked(_ steps: [BoerseStep], draft: BoerseDraft?) -> Bool {
        guard let checked = draft?.checkedValues else { return false }
        return checked == BoerseChanges.snapshot(steps)
    }
}

extension ClosetItem {
    func draft(on id: Boerse.ID) -> BoerseDraft? { listing(on: id)?.draft }

    /// Anzeige je Börse speichern. Gibt es für die Börse noch keinen Eintrag, entsteht einer mit Stand „vorbereitet“; ein
    /// vorhandener Stand (übergeben, online …) bleibt unverändert.
    func setDraft(_ draft: BoerseDraft, on id: Boerse.ID, now: Date) {
        var list = listings
        if let index = list.firstIndex(where: { $0.boerse == id }) {
            list[index].draft = draft
        } else {
            var listing = BoerseListing(boerse: id, status: .prepared)
            listing.updatedAt = now
            listing.origin = .user
            listing.draft = draft
            list.append(listing)
        }
        listings = BoerseListings.ordered(list)
    }
}
