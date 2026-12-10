import Foundation
import PhotoCore

/// WW-0268 bis WW-0270 (Koordination 10.12.): offene Entscheidungen zum Ausprobieren auf der Seite „Vorschau“. Wie der
/// Name des Bereichs (`AreaName.choice`) gilt eine Wahl nur, wenn die Seite erlaubt ist (`PreviewPage.isAvailable`); sonst
/// und ab Werk (leerer Wert) bleibt alles genau wie heute. Rein rechnend, damit Tests es ohne Oberfläche prüfen.
enum PreviewChoice {
    /// Gespeicherter Wert; ohne Vorschau-Seite immer leer (= ab Werk).
    static func raw(_ key: String, defaults: UserDefaults = .standard, available: Bool = PreviewPage.isAvailable) -> String {
        guard available else { return "" }
        return defaults.string(forKey: key) ?? ""
    }
}

// MARK: WW-0268 Ring auf der Einnahmen-Seite

/// Ab Werk (`nil`): Ring und Ziel-Satz nur mit gespeichertem Ziel (WW-0256).
enum EarningsRing: String, CaseIterable, Identifiable {
    /// Nie Ring und Ziel-Satz.
    case noRing
    /// An Stelle des Rings: dieser Monat gegen letzten Monat, aus denselben Verkäufen.
    case monthCompare

    static let defaultsKey = "earningsRingChoice"

    var id: String { rawValue }
    var titleKey: String { "labs.ring.\(rawValue)" }

    /// Unbekannter oder leerer Wert = ab Werk.
    static func parse(_ raw: String?) -> EarningsRing? {
        raw.flatMap { EarningsRing(rawValue: $0) }
    }

    static func current(defaults: UserDefaults = .standard, available: Bool = PreviewPage.isAvailable) -> EarningsRing? {
        parse(PreviewChoice.raw(defaultsKey, defaults: defaults, available: available))
    }

    /// Ring und Ziel-Satz zeigen? Ab Werk genau `hasGoal`.
    static func showsRing(hasGoal: Bool, choice: EarningsRing?) -> Bool {
        choice == nil ? hasGoal : false
    }

    /// WW-0262 (O-2): Die Rechnung steht oben an Stelle des Rings, wenn kein Ring da ist, außer der Monatsvergleich nimmt
    /// diesen Platz ein. Ab Werk genau `!hasGoal`.
    static func ledgerOnTop(showsRing: Bool, choice: EarningsRing?) -> Bool {
        !showsRing && choice != .monthCompare
    }
}

/// WW-0268: dieser Monat gegen letzten Monat (Kalendermonate), aus `Selling.periodEarnings` (eine Quelle). Ehrlich bei 0:
/// ohne Einnahmen im letzten Monat gibt es keine Prozentangabe (keine Teilung durch 0).
struct MonthComparison: Equatable {
    let thisMonth: Double
    let lastMonth: Double

    enum Trend: Equatable { case up, down, same, bothEmpty }

    var difference: Double { thisMonth - lastMonth }

    /// Veränderung als Anteil (0,25 = 25 % mehr); `nil`, wenn der letzte Monat 0 war.
    var change: Double? {
        guard lastMonth > 0 else { return nil }
        return (thisMonth - lastMonth) / lastMonth
    }

    var trend: Trend {
        if thisMonth <= 0, lastMonth <= 0 { return .bothEmpty }
        if abs(difference) < 0.005 { return .same }
        return difference > 0 ? .up : .down
    }

    /// Ein Tag im letzten Monat: eine Sekunde vor Beginn des laufenden.
    static func dayInLastMonth(now: Date, calendar: Calendar = .current) -> Date? {
        EarningsPeriod.month.start(now: now, calendar: calendar).map { $0.addingTimeInterval(-1) }
    }

    static func make(entries: [Selling.SaleEntry], now: Date, calendar: Calendar = .current) -> MonthComparison {
        let this = Selling.periodEarnings(entries: entries, period: .month, now: now, calendar: calendar).revenue
        let last = dayInLastMonth(now: now, calendar: calendar)
            .map { Selling.periodEarnings(entries: entries, period: .month, now: $0, calendar: calendar).revenue } ?? 0
        return MonthComparison(thisMonth: this, lastMonth: last)
    }

    static func make(items: [ClosetItem], now: Date, calendar: Calendar = .current) -> MonthComparison {
        let this = Selling.periodEarnings(items, period: .month, now: now, calendar: calendar).revenue
        let last = dayInLastMonth(now: now, calendar: calendar)
            .map { Selling.periodEarnings(items, period: .month, now: $0, calendar: calendar).revenue } ?? 0
        return MonthComparison(thisMonth: this, lastMonth: last)
    }

    /// Kurze Zeilen für die Seite. `includeThis` = false, wenn die große Zahl schon „diesen Monat“ zeigt.
    func lines(includeThis: Bool, money: (Double) -> String) -> [String] {
        var result: [String] = []
        if includeThis { result.append(T("earn.compare.this", money(thisMonth))) }
        result.append(T("earn.compare.last", money(lastMonth)))
        switch trend {
        case .bothEmpty:
            result.append(T("earn.compare.none"))
        case .same:
            result.append(T("earn.compare.same"))
        case .up:
            if let change {
                result.append(T("earn.compare.up.percent", money(difference), Self.percent(change)))
            } else {
                result.append(T("earn.compare.up", money(difference)))
            }
        case .down:
            if let change {
                result.append(T("earn.compare.down.percent", money(-difference), Self.percent(change)))
            } else {
                result.append(T("earn.compare.down", money(-difference)))
            }
        }
        return result
    }

    static func percent(_ change: Double) -> String {
        abs(change).formatted(.percent.precision(.fractionLength(0)))
    }
}

// MARK: WW-0269 Neu auswerten nach Fotowechsel

/// Ab Werk (`nil`): nach dem Ändern der Fotos einer Sache passiert wie heute nichts weiter. Mit `.notice` erscheint ein
/// Hinweis. Eine neue Auswertung bietet er nicht an: Die Neubewertung des Kerns (`ScanResult.reanalyze`) gibt es nur
/// während der Auswertung selbst und nur mit deren Fotos; einen Weg mit den geänderten Fotos einer gespeicherten Sache, der
/// über Zustimmung, Grenzen und Zählung des Kerns führt, hat die App nicht. Der Hinweis sagt das ehrlich.
enum PhotoChangeReanalyze: String, CaseIterable, Identifiable {
    case notice = "noticeAfterPhotoChange"

    static let defaultsKey = "photoChangeReanalyzeChoice"

    var id: String { rawValue }
    var titleKey: String { "labs.photoChange.\(rawValue)" }

    static func parse(_ raw: String?) -> PhotoChangeReanalyze? {
        raw.flatMap { PhotoChangeReanalyze(rawValue: $0) }
    }

    static func current(defaults: UserDefaults = .standard, available: Bool = PreviewPage.isAvailable) -> PhotoChangeReanalyze? {
        parse(PreviewChoice.raw(defaultsKey, defaults: defaults, available: available))
    }

    static var isOn: Bool { current() == .notice }
}

// MARK: WW-0270 Empfohlener Preis

/// Ab Werk (`nil`): „Dein Preis“ mit grober Orientierung wie heute. Mit `.show` heißt die Spanne „Empfohlen: etwa X–Y €,
/// aus der Orientierung“. Nur Anzeige: Der eigene Preis wird nie vorbelegt oder geändert; die Empfehlung bleibt die Spanne.
enum PriceRecommendation: String, CaseIterable, Identifiable {
    case show = "showRecommendation"

    static let defaultsKey = "priceRecommendationChoice"

    var id: String { rawValue }
    var titleKey: String { "labs.recommend.\(rawValue)" }

    static func parse(_ raw: String?) -> PriceRecommendation? {
        raw.flatMap { PriceRecommendation(rawValue: $0) }
    }

    static func current(defaults: UserDefaults = .standard, available: Bool = PreviewPage.isAvailable) -> PriceRecommendation? {
        parse(PreviewChoice.raw(defaultsKey, defaults: defaults, available: available))
    }

    static var isOn: Bool { current() == .show }

    /// „Empfohlen: etwa 20–35 €, aus der Orientierung“; `nil` ohne Orientierung (dann keine Empfehlung).
    static func text(_ analysis: ResaleAnalysis) -> String? {
        let estimate = analysis.price.normalized
        guard estimate.high > 0 else { return nil }
        return T("price.recommended", EstimateRange.text(low: estimate.low, high: estimate.high) { Money.format($0, currency: estimate.currency) })
    }

    static func text(of item: ClosetItem) -> String? {
        item.analysis.flatMap { text($0) }
    }

    /// Zeile unter der Spanne in „Anzeige je Börse“: ab Werk die Orientierung, sonst die Empfehlung.
    static func orientationLine(of item: ClosetItem, recommend: Bool) -> String? {
        if recommend, let line = text(of: item) { return line }
        return Selling.orientationRangeText(of: item)
    }
}

extension PriceStep {
    /// WW-0270: graue Hilfszeile vor der Preiswahl; ab Werk (`recommend` false) genau `helperLine(_:)`.
    static func helperLine(_ analysis: ResaleAnalysis, recommend: Bool) -> String {
        guard recommend, let line = PriceRecommendation.text(analysis) else { return helperLine(analysis) }
        return [line, T("result.orientation.honest")].joined(separator: " · ")
    }
}
