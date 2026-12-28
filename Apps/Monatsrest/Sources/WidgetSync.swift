import SwiftUI
import WidgetKit

/// Hält die kleine Datei für das Widget aktuell. Gerechnet wird hier mit derselben Rechnung wie auf „Monat“, das Widget zeigt nur an.
@MainActor
enum WidgetSync {
    /// So viele Tage stimmt das Widget weiter, ohne dass die App geöffnet wird.
    static let daysAhead = 14

    /// `nil`, wenn es nichts zu zeigen gibt.
    static func stand(_ store: BudgetStore, calendar: Calendar = .current) -> QuedoStand? {
        guard !store.isEmpty else { return nil }
        let today = calendar.startOfDay(for: store.today)
        let end = calendar.date(byAdding: .day, value: daysAhead, to: today) ?? today
        let hidden = MRPrivacy.hidden || AppLock.isOn
        let starts = hidden ? [] : (0..<daysAhead).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
        let days = starts.map { day(store, at: $0, calendar: calendar) }
        return QuedoStand(days: days, hidden: hidden ? T("widget.hidden") : nil, button: T("pad.expense"), end: end)
    }

    private static func day(_ store: BudgetStore, at start: Date, calendar: Calendar) -> QuedoStand.Day {
        let month = BudgetMonth(containing: start, startDay: store.monthStartDay, calendar: calendar)
        let s = MonthSummary.make(month: month, entries: store.entries, fixed: store.fixed, now: start, calendar: calendar)
        guard s.income > 0 else { return QuedoStand.Day(start: start, label: T("widget.noIncome"), amount: "", note: "") }
        let note = s.daysLeft == 1 ? T("month.lastDay") : T("widget.days", s.daysLeft)
        if s.rest < 0 {
            return QuedoStand.Day(start: start, label: T("month.minus"), amount: s.rest.balancePlain(store.currency), note: note, isMinus: true)
        }
        return QuedoStand.Day(start: start, label: T("widget.perDay"), amount: s.perDay.money(store.currency), note: note)
    }

    static func refresh(_ store: BudgetStore) {
        // Datei noch verschlossen: Die Daten fehlen nur gerade, das Widget behält seinen Stand.
        if store.loaded == .locked { return }
        let new = stand(store)
        guard new != QuedoStand.read() else { return }
        if let new { new.write() } else { QuedoStand.clear() }
        WidgetCenter.shared.reloadTimelines(ofKind: QuedoStand.kind)
    }

    static func clear() {
        QuedoStand.clear()
        WidgetCenter.shared.reloadTimelines(ofKind: QuedoStand.kind)
    }
}

/// Schreibt neu, sobald sich Buchungen, Tag oder Sichtschutz ändern, und nimmt den Tipp auf das Widget an.
struct WidgetUpdate: ViewModifier {
    let store: BudgetStore
    let open: (URL) -> Void
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false

    func body(content: Content) -> some View {
        content
            .onChange(of: store.data, initial: true) { _, _ in WidgetSync.refresh(store) }
            .onChange(of: store.dayMark) { _, _ in WidgetSync.refresh(store) }
            .onChange(of: hideAmounts) { _, _ in WidgetSync.refresh(store) }
            .onChange(of: lockOn) { _, _ in WidgetSync.refresh(store) }
            .onOpenURL { open($0) }
    }
}
