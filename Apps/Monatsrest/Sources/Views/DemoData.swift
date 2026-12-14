import Foundation

/// Beispieldaten nur für Bildschirmfotos (`-seedDemo YES`): Dezember wie in den Entwürfen, ohne fremde Marken.
enum DemoData {
    @MainActor
    static func seed(into store: BudgetStore) {
        guard store.isEmpty else { return }
        let cal = Calendar.current
        let now = store.now()
        let today = cal.startOfDay(for: now)
        let month = store.currentMonth
        func day(_ offset: Int, _ hour: Int = 12) -> Date {
            let d = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            return cal.date(bySettingHour: hour, minute: 15, second: 0, of: d) ?? d
        }
        func dueDay(_ n: Int) -> Date {
            cal.date(byAdding: .day, value: n - 1, to: month.start) ?? month.start
        }

        store.setMonthlyIncome(2340)
        let fixed: [FixedCost] = [
            FixedCost(name: T("fix.s.rent"), amount: 780, category: .housing, firstDue: dueDay(1)),
            FixedCost(name: T("fix.s.ticket"), amount: 58, category: .transport, firstDue: dueDay(1)),
            FixedCost(name: T("fix.s.internet"), amount: Decimal(string: "34.99") ?? 35, category: .phone, firstDue: dueDay(3)),
            FixedCost(name: T("fix.s.energy"), amount: 64, category: .energy, firstDue: dueDay(15)),
            FixedCost(name: T("fix.s.streaming"), amount: Decimal(string: "12.99") ?? 13, category: .subscriptions, firstDue: dueDay(18)),
            FixedCost(name: T("fix.s.phone"), amount: 15, category: .phone, firstDue: dueDay(20), noticeMonths: 1,
                      contractEnd: cal.date(byAdding: .month, value: 2, to: month.start)),
            FixedCost(name: T("demo.liability"), amount: Decimal(string: "74.40") ?? 74, category: .insurance, rhythm: .yearly,
                      firstDue: cal.date(byAdding: .month, value: 4, to: month.start) ?? month.start)
        ]
        for cost in fixed { store.upsertFixed(cost) }
        for due in store.fixedDues() where due.due < today { store.bookFixed(due) }

        store.setPot(.groceries, limit: 420)
        store.setPot(.eating_out, limit: 120)
        store.setPot(.household, limit: 150)
        store.setPot(.drugstore, limit: 50)
        store.setPot(.clothing, limit: 80)

        let entries: [(Int, String, Category, Entry.Source, String)] = [
            (0, "Bäckerei Kranz", .groceries, .hand, "4.60"),
            (0, "Markt am Eck", .groceries, .receipt, "13.80"),
            (1, "Drogerie Lindner", .drugstore, .receipt, "11.35"),
            (1, "Markt am Eck", .groceries, .receipt, "16.50"),
            (2, "Apotheke am Markt", .health, .hand, "8.95"),
            (2, "Wochenmarkt", .groceries, .hand, "24.15"),
            (3, "Möbelhaus Brandt", .household, .receipt, "89.00"),
            (3, "Markt am Eck", .groceries, .receipt, "53.45"),
            (4, "Café Ufer", .eating_out, .hand, "18.75"),
            (5, "Markt am Eck", .groceries, .receipt, "31.20"),
            (6, "Pizzeria Lago", .eating_out, .hand, "42.00"),
            (8, "Markt am Eck", .groceries, .receipt, "47.90"),
            (9, "Kino", .leisure, .hand, "22.00"),
            (11, "Markt am Eck", .groceries, .receipt, "38.60")
        ]
        for (offset, merchant, category, source, amount) in entries {
            let date = day(offset, 9 + offset % 9)
            guard month.contains(date) else { continue }
            store.add(Entry(amount: Decimal(string: amount) ?? 0, category: category, date: date, merchant: merchant, source: source))
        }
    }
}
