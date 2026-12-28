import Foundation

/// Was die Selfies an verschiedenen Tagen zeigten: Zustimmung und Widerspruch, tageweise gezählt (getestet).
/// Reine Rechnung ohne Speicher, damit sich jede Folge durchrechnen lässt.
struct SelfieTally: Equatable {
    /// Ein Selfie: Tag, Kennung des Fotos und erkannter Typ.
    struct Shot {
        let day: Date
        let picture: String
        let type: SeasonType
    }

    /// Je Tag alle Typen, die an ihm erkannt wurden.
    private(set) var days: [Date: Set<SeasonType>] = [:]

    init(_ shots: [Shot]) {
        var pictures = Set<String>()
        for shot in shots.sorted(by: { $0.day < $1.day }) {
            // Zwei Fotos an einem Tag haben dasselbe Licht, dasselbe Foto an einem anderen Tag ist kein neues Selfie.
            if days[shot.day]?.contains(shot.type) == true { continue }
            if !shot.picture.isEmpty, !pictures.insert("\(shot.type.rawValue)|\(shot.picture)").inserted { continue }
            days[shot.day, default: []].insert(shot.type)
        }
    }

    /// Tage mit mindestens einem Selfie.
    var total: Int { days.count }

    /// Tage, an denen dieser Typ erkannt wurde.
    func count(_ type: SeasonType) -> Int { days.values.filter { $0.contains(type) }.count }

    /// Tage, an denen nur ein anderer Typ erkannt wurde.
    func against(_ type: SeasonType) -> Int { total - count(type) }

    /// Tage, an denen dieser und ein anderer Typ erkannt wurden.
    func mixed(_ type: SeasonType) -> Int { days.values.filter { $0.contains(type) && $0.count > 1 }.count }

    func certainty(_ type: SeasonType, ai: String) -> Certainty {
        ColorInsights.certainty(ai: ai, confirmations: count(type), against: against(type), mixed: mixed(type))
    }

    /// Ein weiterer Tag mit diesem Typ und ohne Widerspruch macht die Sicherheit hoch.
    func needsOneMoreDay(_ type: SeasonType, ai: String) -> Bool {
        guard count(type) >= 2, certainty(type, ai: ai) < .high else { return false }
        return ColorInsights.certainty(ai: ai, confirmations: count(type) + 1, against: against(type), mixed: mixed(type)) == .high
    }

    /// Die Selfies widersprechen sich so, dass „bestätigt“ zu viel gesagt wäre. Ein einzelner abweichender Tag neben zwei
    /// passenden gehört nicht dazu: Dort sagt die App, dass ein Tag fehlt.
    func isContested(_ type: SeasonType, ai: String) -> Bool {
        let own = count(type), other = against(type)
        guard own > 0, other > 0, certainty(type, ai: ai) < .high else { return false }
        return !(own == 2 && other == 1)
    }

    /// Ein anderer Typ mit klarer Mehrheit: mindestens zwei Tage, mindestens 60 Prozent aller Tage und mehr als der gültige.
    /// Gewechselt wird dadurch nie, die App bietet es nur an.
    func majority(over type: SeasonType) -> SeasonType? {
        let clear = SeasonType.allCases.filter { other in
            let own = count(other)
            return other != type && own >= 2 && own > count(type) && own * 5 >= total * 3
        }
        return clear.max { count($0) < count($1) }
    }
}
