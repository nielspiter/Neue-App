import Foundation

/// Name einer Warnleuchte in der Sprache der App. Die Auswertung nennt sie in der Sprache von damals; wechselt der Nutzer sie später, stünde
/// sonst mitten in der Warnung ein fremdes Wort. Übersetzt wird nur über die feste Kennung (`LampKind`). Gespeichert bleibt der Name, wie er ist:
/// Über ihn laufen Antworten und Stufe.
enum LampName {
    static let languages: [String] = LupeLanguage.codes.filter { !$0.isEmpty }

    /// - Parameters:
    ///   - kind: Kennung der Leuchte; ohne sie bleibt der Name, wie er ist.
    ///   - written: Sprache, in der der Name kam. `nil` bei älteren Einträgen.
    static func shown(_ name: String, kind: LampKind?, written: String?, language: String = LupeLanguage.answerCode) -> String {
        guard written != language, let kind, let own = title(kind, language) else { return name }
        // Der ganze Name ist bekannt: Er zählt mehr als die Kennung, die auch danebenliegen kann.
        if let exact = kindNamed(name, prefer: kind) { return title(exact, language) ?? own }
        // Ältere Einträge ohne Sprache: Steht das Wort schon da, ist der Name wohl in der richtigen.
        if written == nil, words(name).contains(words(own)) { return name }
        // Mehr als ein fester Name („Öldruck zu niedrig! Motor aus“): Der Wortlaut bleibt dahinter lesbar.
        return own + " (" + name + ")"
    }

    /// Fester Name der Kennung; `nil`, wo sie keine bestimmte Leuchte nennt.
    static func title(_ kind: LampKind, _ language: String) -> String? {
        switch kind {
        case .refill, .indicator, .other: return nil
        default: break
        }
        let key: String = "lamp.name." + kind.rawValue
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj"), let bundle = Bundle(path: path) else { return nil }
        let text: String = bundle.localizedString(forKey: key, value: nil, table: nil)
        return text == key ? nil : text
    }

    /// Die Leuchte, die in einer der acht Sprachen genau so heißt. „Batterie“ heißt sie in zweien; bei Zweifeln gilt die Kennung.
    private static func kindNamed(_ name: String, prefer kind: LampKind) -> LampKind? {
        let wanted: String = folded(name)
        let others: [LampKind] = LampKind.allCases.filter { $0 != kind }
        return ([kind] + others).first { candidate in
            languages.contains { language in title(candidate, language).map(folded) == wanted }
        }
    }

    /// Ganze Wörter mit Leerzeichen ringsum: „Rem“ steckt nicht in „Bremse“.
    private static func words(_ text: String) -> String {
        " " + folded(text).split { !$0.isLetter && !$0.isNumber }.joined(separator: " ") + " "
    }

    private static func folded(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().folding(options: .diacriticInsensitive, locale: nil)
    }
}

extension Inspection {
    /// So heißt die Leuchte auf dem Bildschirm und im PDF.
    func lampTitle(_ light: String) -> String {
        LampName.shown(light, kind: sign(light).kind, written: record(.interior).lightLanguages?[light])
    }
}
