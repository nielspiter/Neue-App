import Foundation

/// DA-Z2-0011 (nur mit `NewSurface.isOn`): Zeitraum-Wahl in den Einnahmen (Woche, Monat, Jahr, alles) und Gewinn.
/// Rein rechnend, ohne Oberfläche testbar. Alles bleibt auf dem Gerät; nichts davon wird gesendet.
enum EarningsPeriod: String, CaseIterable, Identifiable {
    case week, month, year, all

    var id: String { rawValue }
    var label: String { T("earn.period.\(rawValue)") }

    /// Beginn des Zeitraums, in dem `now` liegt (laufende Woche, laufender Monat, laufendes Jahr); `nil` bei „alles“.
    /// Die Woche beginnt, wie der Kalender es vorgibt (in Deutschland Montag).
    func start(now: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .week: return calendar.dateInterval(of: .weekOfYear, for: now)?.start
        case .month: return calendar.dateInterval(of: .month, for: now)?.start
        case .year: return calendar.dateInterval(of: .year, for: now)?.start
        case .all: return nil
        }
    }

    /// Ende (ausgeschlossen); `nil` bei „alles“.
    func end(now: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .week: return calendar.dateInterval(of: .weekOfYear, for: now)?.end
        case .month: return calendar.dateInterval(of: .month, for: now)?.end
        case .year: return calendar.dateInterval(of: .year, for: now)?.end
        case .all: return nil
        }
    }
}

/// Ergebnis für einen Zeitraum.
struct PeriodEarnings: Equatable {
    /// Verkaufte Teile im Zeitraum.
    var soldCount = 0
    /// Summe der Verkaufspreise im Zeitraum.
    var revenue: Double = 0
    /// Verkaufspreis minus Einkaufspreis, nur über Teile mit eingetragenem Einkaufspreis (und Verkaufspreis).
    var profit: Double = 0
    /// Wie viele verkaufte Teile in den Gewinn eingehen.
    var profitCount = 0

    /// Verkaufte Teile ohne Einkaufspreis: für sie wird kein Gewinn behauptet.
    var withoutCost: Int { soldCount - profitCount }
    /// Gewinn gibt es nur, wenn mindestens ein Teil einen Einkaufspreis hat.
    var hasProfit: Bool { profitCount > 0 }
}

extension Selling {
    /// Ein Eintrag: verkauft, Zeitpunkt (kann fehlen), Verkaufs- und Einkaufspreis.
    typealias SaleEntry = (isSold: Bool, soldAt: Date?, soldPrice: Double, purchasePrice: Double)

    static func periodEarnings(entries: [SaleEntry], period: EarningsPeriod, now: Date = .now, calendar: Calendar = .current) -> PeriodEarnings {
        let start = period.start(now: now, calendar: calendar)
        let end = period.end(now: now, calendar: calendar)
        var result = PeriodEarnings()
        for entry in entries where entry.isSold {
            if let start, let end {
                // Ohne Verkaufsdatum lässt sich ein Verkauf keinem Zeitraum zuordnen: er zählt nur bei „alles“.
                guard let at = entry.soldAt, at >= start, at < end else { continue }
            }
            result.soldCount += 1
            result.revenue += entry.soldPrice
            // Gewinn nur, wo beide Preise eingetragen sind; nichts wird geschätzt oder aufgefüllt.
            if entry.purchasePrice > 0, entry.soldPrice > 0 {
                result.profit += entry.soldPrice - entry.purchasePrice
                result.profitCount += 1
            }
        }
        return result
    }

    static func periodEarnings(_ items: [ClosetItem], period: EarningsPeriod, now: Date = .now, calendar: Calendar = .current) -> PeriodEarnings {
        periodEarnings(entries: items.map { ($0.stage.isSold, $0.soldAt, $0.soldPrice, $0.purchasePrice) },
                       period: period, now: now, calendar: calendar)
    }
}

/// DA-Z2-0017 (nur mit `NewSurface.isOn`): Das Geld-Ziel aus dem Fragebogen heißt „im Monat“ (DA-Z2-0015); Ring und
/// Text in den Einnahmen beziehen sich darum auf den laufenden Kalendermonat. Die Zahl kommt aus derselben Rechnung wie die
/// Zeitraum-Karte (`Selling.periodEarnings`, Zeitraum `.month`), keine zweite Wahrheit. Alte Oberfläche: alles wie bisher.
enum MonthEarnings {
    /// Eingenommen im laufenden Kalendermonat.
    static func earned(entries: [Selling.SaleEntry], now: Date, calendar: Calendar = .current) -> Double {
        Selling.periodEarnings(entries: entries, period: .month, now: now, calendar: calendar).revenue
    }

    /// Dasselbe direkt aus den Teilen (der Einkaufspreis bleibt in dieser Datei, DAZ20011-Regel).
    static func earned(items: [ClosetItem], now: Date, calendar: Calendar = .current) -> Double {
        Selling.periodEarnings(items, period: .month, now: now, calendar: calendar).revenue
    }

    /// Fortschritt zum Ziel (0 bis 1); ohne Ziel (≤ 0) kein Fortschritt.
    static func progress(earned: Double, goal: Double) -> Double {
        guard goal > 0 else { return 0 }
        return min(max(earned / goal, 0), 1)
    }
}
