import Foundation

/// Was bei einem Gericht zu einer Allergie zu lesen ist: „enthält“ (das Wort steht auf der Karte) oder „möglich“ (übliche Zutat,
/// Einschätzung des Dienstes, Spuren). Ohne Treffer gilt immer „unklar, Personal fragen“, nie „verträglich“.
struct Allergiehinweis: Codable, Equatable, Hashable {
    enum Stufe: String, Codable { case enthaelt, moeglich }
    var stufe: Stufe
    /// Kennung der Einschränkung (`Restriction.rawValue`) oder die selbst getippte Allergie.
    var allergie: String
    /// Das Wort der Karte als Grund; `nil` = nur der Dienst nennt die Zutat.
    var wort: String?

    var name: String { Restriction(rawValue: allergie)?.short ?? allergie }
}

extension MenuAnalysis {
    /// - Parameter name: Name, wie er auf der Karte steht.
    /// - Parameter dish: der Vorschlag dazu, falls bekannt.
    func allergiehinweise(name: String, dish: TopDish? = nil, profile: DinerProfile) -> [Allergiehinweis] {
        let gesucht = name.lowercased()
        let vorschlag: TopDish? = dish ?? top.first { $0.originalName.lowercased() == gesucht || $0.dish.lowercased() == gesucht }
        let original = vorschlag?.originalName.lowercased()
        let eintrag: DishFit? = dishFits.first { $0.name.lowercased() == gesucht || $0.name.lowercased() == original }
        let karte: [String] = [name, eintrag?.printedDescription ?? "", vorschlag?.originalName ?? "", vorschlag?.printedDescription ?? ""]
            .filter { !$0.isEmpty }
        // Übersetzter Name und „oft drin“ stehen so nicht auf der Karte: höchstens „möglich“.
        let vermutet: [String] = ([vorschlag?.dish ?? ""] + (vorschlag?.watchOut ?? [])).filter { !$0.isEmpty }
        let kuerzel: [String] = (eintrag?.codes ?? []) + (vorschlag?.codes ?? [])
        let erklaert: [(code: String, text: String)] = Allergenpruefung.einzeln(kuerzel, legende: legend).compactMap { code in
            Allergenpruefung.bedeutung(code, legende: legend).map { (code: code, text: $0) }
        }

        var gefunden: [Allergiehinweis] = []
        for allergie in profile.allergies {
            if let hinweis = Self.hinweis(allergie, karte: karte, vermutet: vermutet, erklaert: erklaert, gemeldet: vorschlag?.contains ?? []) {
                gefunden.append(hinweis)
            }
        }
        for eigene in profile.otherAllergies {
            if let hinweis = Self.hinweis(eigene: eigene, karte: karte, vermutet: vermutet) { gefunden.append(hinweis) }
        }
        // Beim Aussortieren gemerkt: Danach ist der Vorschlag selbst nicht mehr da.
        let aussortiert = avoid.first { $0.karte?.lowercased() == gesucht || $0.dish.lowercased() == gesucht }
        let angegeben = Set(profile.allergies.map(\.rawValue) + profile.otherAllergies)
        for alt in aussortiert?.hinweise ?? [] where angegeben.contains(alt.allergie) {
            guard let stelle = gefunden.firstIndex(where: { $0.allergie == alt.allergie }) else {
                gefunden.append(alt)
                continue
            }
            if gefunden[stelle].stufe == .moeglich, alt.stufe == .enthaelt { gefunden[stelle] = alt }
        }
        return gefunden
    }

    private static func hinweis(_ allergie: Restriction, karte: [String], vermutet: [String],
                                erklaert: [(code: String, text: String)], gemeldet: [String]) -> Allergiehinweis? {
        func treffer(_ stufe: Allergiehinweis.Stufe, _ wort: String?) -> Allergiehinweis {
            Allergiehinweis(stufe: stufe, allergie: allergie.rawValue, wort: wort)
        }
        func wort(_ text: String, nurOffen: Bool) -> String? {
            Allergenpruefung.fundwort(in: text) { Allergenpruefung.nennt(allergie, in: $0, nurOffen: nurOffen) }
        }
        if let text = karte.first(where: { Allergenpruefung.nennt(allergie, in: $0, nurOffen: true) }) {
            return treffer(Allergenpruefung.nurSpuren(text) ? .moeglich : .enthaelt, wort(text, nurOffen: true))
        }
        if let legende = erklaert.first(where: { Allergenpruefung.nennt(allergie, in: $0.text, nurOffen: true) }) {
            return treffer(.enthaelt, legende.code + ": " + legende.text)
        }
        if let text = (karte + vermutet).first(where: { Allergenpruefung.nennt(allergie, in: $0, nurOffen: false) }) {
            return treffer(.moeglich, wort(text, nurOffen: false))
        }
        return allergie.forbiddenContents.contains(where: { gemeldet.contains($0) }) ? treffer(.moeglich, nil) : nil
    }

    private static func hinweis(eigene: String, karte: [String], vermutet: [String]) -> Allergiehinweis? {
        func offen(_ text: String) -> Bool { !Dislikes.found([eigene], in: [text], isAllergy: true).isEmpty }
        func ueblich(_ text: String) -> Bool {
            Zutat.steckt(eigene, in: Allergenpruefung.suchtext(name: [], beschreibung: [text]))
        }
        if let text = karte.first(where: offen) {
            let stufe: Allergiehinweis.Stufe = Allergenpruefung.nurSpuren(text) ? .moeglich : .enthaelt
            return Allergiehinweis(stufe: stufe, allergie: eigene, wort: Allergenpruefung.fundwort(in: text, trifft: offen))
        }
        func passt(_ text: String) -> Bool { offen(text) || ueblich(text) }
        guard let text = (karte + vermutet).first(where: passt) else { return nil }
        return Allergiehinweis(stufe: .moeglich, allergie: eigene, wort: Allergenpruefung.fundwort(in: text, trifft: passt))
    }

    /// Die Zeile unter einem Gericht; `nil` ohne Allergie.
    static func allergiezeile(_ hinweise: [Allergiehinweis], profile: DinerProfile) -> String? {
        let angegeben: [String] = profile.allergies.map(\.rawValue) + profile.otherAllergies
        guard !angegeben.isEmpty else { return nil }
        guard !hinweise.isEmpty else { return T("allergy.unclear") }
        var teile: [String] = []
        for stufe in [Allergiehinweis.Stufe.enthaelt, .moeglich] {
            let namen: [String] = hinweise.filter { $0.stufe == stufe }.map { hinweis in
                guard let wort = hinweis.wort else { return hinweis.name }
                return T("allergy.word", hinweis.name, wort)
            }
            if !namen.isEmpty { teile.append(T(stufe == .enthaelt ? "allergy.contains" : "allergy.maybe", namen.joined(separator: ", "))) }
        }
        let offen = Set(angegeben).subtracting(hinweise.map(\.allergie))
        if !offen.isEmpty { teile.append(T("allergy.rest")) }
        return teile.joined(separator: ". ")
    }
}
