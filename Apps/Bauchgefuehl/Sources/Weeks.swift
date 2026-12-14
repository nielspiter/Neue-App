import Foundation

/// Woche für Woche: Größe als Vergleich (eigene Worte, keine Bilder des Leitbilds) und Richtwerte.
/// Richtwerte nach üblichen Wachstumstabellen; bis Woche 19 Scheitel–Steiß, ab Woche 20 Scheitel–Fuß gemessen.
/// Texte: `wk.<n>.baby`, `wk.<n>.you`, `wk.<n>.tip`, `size.<key>` in Localizable.strings.
struct WeekInfo: Identifiable, Equatable {
    let week: Int
    let sizeKey: String
    let lengthCm: Double
    let weightG: Int

    var id: Int { week }
    var size: String { T("size.\(sizeKey)") }
    var baby: String { T("wk.\(week).baby") }
    var you: String { T("wk.\(week).you") }
    var tip: String { T("wk.\(week).tip") }

    /// „ca. 30 cm · ca. 600 g“; sehr frühe Wochen nur in Millimetern ohne Gewicht.
    var measures: String {
        if lengthCm < 1 { return T("size.mm", Int((lengthCm * 10).rounded(.up))) }
        if weightG < 1 { return T("size.cm", lengthCm.oneDecimal) }
        if weightG >= 1000 { return T("size.cm.kg", lengthCm.whole, (Double(weightG) / 1000).oneDecimal) }
        return T("size.cm.g", lengthCm.whole, weightG)
    }

    static let first = 4
    static let last = 42

    static let all: [WeekInfo] = [
        WeekInfo(week: 4, sizeKey: "poppy", lengthCm: 0.1, weightG: 0),
        WeekInfo(week: 5, sizeKey: "sesame", lengthCm: 0.2, weightG: 0),
        WeekInfo(week: 6, sizeKey: "lentil", lengthCm: 0.6, weightG: 0),
        WeekInfo(week: 7, sizeKey: "blueberry", lengthCm: 1.3, weightG: 0),
        WeekInfo(week: 8, sizeKey: "raspberry", lengthCm: 1.6, weightG: 1),
        WeekInfo(week: 9, sizeKey: "cherry", lengthCm: 2.3, weightG: 2),
        WeekInfo(week: 10, sizeKey: "strawberry", lengthCm: 3.1, weightG: 4),
        WeekInfo(week: 11, sizeKey: "fig", lengthCm: 4.1, weightG: 7),
        WeekInfo(week: 12, sizeKey: "lime", lengthCm: 5.4, weightG: 14),
        WeekInfo(week: 13, sizeKey: "peapod", lengthCm: 7.4, weightG: 23),
        WeekInfo(week: 14, sizeKey: "lemon", lengthCm: 8.7, weightG: 43),
        WeekInfo(week: 15, sizeKey: "apple", lengthCm: 10.1, weightG: 70),
        WeekInfo(week: 16, sizeKey: "avocado", lengthCm: 11.6, weightG: 100),
        WeekInfo(week: 17, sizeKey: "pear", lengthCm: 13.0, weightG: 140),
        WeekInfo(week: 18, sizeKey: "pepper", lengthCm: 14.2, weightG: 190),
        WeekInfo(week: 19, sizeKey: "tomato", lengthCm: 15.3, weightG: 240),
        WeekInfo(week: 20, sizeKey: "banana", lengthCm: 25.6, weightG: 300),
        WeekInfo(week: 21, sizeKey: "carrot", lengthCm: 26.7, weightG: 360),
        WeekInfo(week: 22, sizeKey: "papaya", lengthCm: 27.8, weightG: 430),
        WeekInfo(week: 23, sizeKey: "grapefruit", lengthCm: 28.9, weightG: 500),
        WeekInfo(week: 24, sizeKey: "corn", lengthCm: 30.0, weightG: 600),
        WeekInfo(week: 25, sizeKey: "cauliflower", lengthCm: 34.6, weightG: 660),
        WeekInfo(week: 26, sizeKey: "lettuce", lengthCm: 35.6, weightG: 760),
        WeekInfo(week: 27, sizeKey: "cabbage", lengthCm: 36.6, weightG: 875),
        WeekInfo(week: 28, sizeKey: "eggplant", lengthCm: 37.6, weightG: 1000),
        WeekInfo(week: 29, sizeKey: "butternut", lengthCm: 38.6, weightG: 1150),
        WeekInfo(week: 30, sizeKey: "cucumber", lengthCm: 39.9, weightG: 1300),
        WeekInfo(week: 31, sizeKey: "coconut", lengthCm: 41.1, weightG: 1500),
        WeekInfo(week: 32, sizeKey: "kohlrabi", lengthCm: 42.4, weightG: 1700),
        WeekInfo(week: 33, sizeKey: "pineapple", lengthCm: 43.7, weightG: 1900),
        WeekInfo(week: 34, sizeKey: "melon", lengthCm: 45.0, weightG: 2100),
        WeekInfo(week: 35, sizeKey: "honeydew", lengthCm: 46.2, weightG: 2400),
        WeekInfo(week: 36, sizeKey: "romaine", lengthCm: 47.4, weightG: 2600),
        WeekInfo(week: 37, sizeKey: "chard", lengthCm: 48.6, weightG: 2900),
        WeekInfo(week: 38, sizeKey: "leek", lengthCm: 49.8, weightG: 3100),
        WeekInfo(week: 39, sizeKey: "watermelon", lengthCm: 50.7, weightG: 3300),
        WeekInfo(week: 40, sizeKey: "pumpkin", lengthCm: 51.2, weightG: 3400),
        WeekInfo(week: 41, sizeKey: "pumpkin", lengthCm: 51.5, weightG: 3500),
        WeekInfo(week: 42, sizeKey: "pumpkin", lengthCm: 51.7, weightG: 3600)
    ]

    /// Woche zwischen 4 und 42 (davor zeigt die App Woche 4).
    static func info(for week: Int) -> WeekInfo {
        let w = min(max(week, first), last)
        return all.first { $0.week == w } ?? all[0]
    }

    /// Meilensteine und übliche Vorsorge (Deutschland), als Hinweis in der Zeitleiste.
    static func milestone(for week: Int) -> String? {
        switch week {
        case 9...12: return T("ms.us1")
        case 13: return T("ms.tri2")
        case 19...22: return T("ms.us2")
        case 24...27: return T("ms.glucose")
        case 28: return T("ms.tri3")
        case 29...32: return T("ms.us3")
        case 34: return T("ms.leave")
        case 37: return T("ms.term")
        case 40: return T("ms.due")
        default: return nil
        }
    }
}
