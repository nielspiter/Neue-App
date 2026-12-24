import Foundation

/// Beispieldaten nur für Bildschirmfotos (`-seedDemo YES`), ohne fremde Marken. `-demo ohne|minus|gehaltstag|verlaengert` für andere Lagen.
enum DemoData {
    @MainActor
    static func seed(into store: BudgetStore, kind: String = "") {
        guard store.isEmpty else { return }
        let cal = Calendar.current
        if kind == "gehaltstag" { store.setMonthStartDay(25) }
        let today = cal.startOfDay(for: store.now())
        let month = store.currentMonth
        func dueDay(_ n: Int, monthsBack: Int = 0) -> Date {
            let day = cal.date(byAdding: .day, value: n - 1, to: month.start) ?? month.start
            return cal.date(byAdding: .month, value: -monthsBack, to: day) ?? day
        }
        if kind == "ohne" { return }

        store.setMonthlyIncome(kind == "minus" ? 1180 : 2340)
        // Gehalt schon im Vormonat, damit auch der Vergleich stimmt.
        if var salary = store.fixed.first(where: \.isIncome) {
            salary.firstDue = dueDay(1, monthsBack: 3)
            store.upsertFixed(salary)
        }
        let start = store.today
        let fixed: [FixedCost] = [
            FixedCost(name: T("fix.s.rent"), amount: 780, category: .housing, firstDue: dueDay(1, monthsBack: 3)),
            FixedCost(name: T("fix.s.ticket"), amount: 58, category: .transport, firstDue: dueDay(1, monthsBack: 3)),
            FixedCost(name: T("fix.s.internet"), amount: Decimal(string: "34.99") ?? 35, category: .phone, firstDue: dueDay(3, monthsBack: 3)),
            FixedCost(name: T("fix.s.energy"), amount: 64, category: .energy, firstDue: dueDay(15, monthsBack: 3)),
            FixedCost(name: T("fix.s.streaming"), amount: Decimal(string: "12.99") ?? 13, category: .subscriptions, firstDue: dueDay(28, monthsBack: 3)),
            FixedCost(name: T("fix.s.phone"), amount: 15, category: .phone, firstDue: dueDay(27, monthsBack: 3), noticeMonths: 1,
                      contractEnd: cal.date(byAdding: .day, value: kind == "verlaengert" ? -5 : 40, to: start), renews: true),
            FixedCost(name: T("demo.liability"), amount: Decimal(string: "74.40") ?? 74, category: .insurance, rhythm: .yearly,
                      firstDue: cal.date(byAdding: .month, value: 4, to: month.start) ?? month.start)
        ]
        for cost in fixed { store.upsertFixed(cost) }
        for due in store.fixedDues() where due.due < today { store.bookFixed(due) }

        store.setPot(.groceries, limit: 420)
        store.setPot(.eating_out, limit: 120)
        store.setPot(.household, limit: 60)
        store.setPot(.drugstore, limit: 50)
        store.setPot(.leisure, limit: 80)

        // (Tag des Monats, Geschäft, Kategorie, Herkunft, Betrag)
        let now: [(Int, String, Category, Entry.Source, String)] = [
            (1, "Markt am Eck", .groceries, .receipt, "38.60"),
            (2, "Kino Lindenhof", .leisure, .hand, "22.00"),
            (4, "Markt am Eck", .groceries, .receipt, "47.90"),
            (6, "Pizzeria Lago", .eating_out, .hand, "42.00"),
            (8, "Markt am Eck", .groceries, .receipt, "31.20"),
            (9, "Café Ufer", .eating_out, .hand, "18.75"),
            (11, "Möbelhaus Brandt", .household, .receipt, "89.00"),
            (11, "Markt am Eck", .groceries, .receipt, "53.45"),
            (13, "Apotheke am Markt", .health, .hand, "8.95"),
            (14, "Wochenmarkt", .groceries, .hand, "24.15"),
            (16, "Drogerie Lindner", .drugstore, .receipt, "11.35"),
            (18, "Schuhhaus Reuter", .clothing, .hand, "64.90"),
            (20, "Markt am Eck", .groceries, .receipt, "16.50"),
            (22, "Bäckerei Kranz", .groceries, .hand, "4.60"),
            (24, "Markt am Eck", .groceries, .receipt, "27.35"),
            (26, "Buchladen am Ring", .leisure, .hand, "19.00"),
            (28, "Wochenmarkt", .groceries, .hand, "21.80")
        ]
        let before: [(Int, String, Category, Entry.Source, String)] = [
            (1, "Markt am Eck", .groceries, .receipt, "44.10"), (5, "Markt am Eck", .groceries, .receipt, "61.30"),
            (7, "Pizzeria Lago", .eating_out, .hand, "36.50"), (10, "Wochenmarkt", .groceries, .hand, "28.40"),
            (12, "Schuhhaus Reuter", .clothing, .hand, "79.95"), (15, "Markt am Eck", .groceries, .receipt, "58.20"),
            (17, "Café Ufer", .eating_out, .hand, "41.20"), (19, "Drogerie Lindner", .drugstore, .receipt, "23.80"),
            (21, "Markt am Eck", .groceries, .receipt, "39.90"), (26, "Theater am Markt", .leisure, .hand, "34.00")
        ]
        var list: [Entry] = []
        func add(_ rows: [(Int, String, Category, Entry.Source, String)], _ target: BudgetMonth) {
            for (day, merchant, category, source, amount) in rows {
                guard let date = cal.date(byAdding: .day, value: day - 1, to: target.start), target.contains(date), date <= today else { continue }
                let time = cal.date(bySettingHour: 0, minute: 1 + day % 9, second: 0, of: date) ?? date
                list.append(Entry(amount: Decimal(string: amount) ?? 0, category: category, date: time, merchant: merchant, source: source))
            }
        }
        add(now, month)
        add(before, month.shifted(by: -1))
        // Heute ist immer etwas gebucht.
        if !list.contains(where: { cal.isDate($0.date, inSameDayAs: today) }) {
            list.append(Entry(amount: Decimal(string: "4.60") ?? 0, category: .groceries, date: today, merchant: "Bäckerei Kranz", source: .hand))
        }
        store.add(list)
    }

    /// Beispiel-Auszug für ein Foto der Prüfliste.
    @MainActor
    static func statement(_ store: BudgetStore) -> StatementDraft {
        let cal = Calendar.current
        func day(_ back: Int) -> Date { (cal.date(byAdding: .day, value: -back, to: store.today) ?? store.today).noon() }
        func money(_ text: String) -> Decimal { Decimal(string: text) ?? 0 }
        var rows = [
            StatementRow(date: day(0), amount: money("-23.40"), name: "Markt am Eck", purpose: "Kartenzahlung"),
            StatementRow(date: day(1), amount: money("-12.90"), name: "Stadtbibliothek", purpose: "Jahreskarte"),
            StatementRow(date: day(1), amount: money("3120.00"), name: "Weber Holzbau", purpose: "Lohn und Weihnachtsgeld"),
            StatementRow(date: day(2), amount: money("45.00"), name: "Lena Vogt", purpose: "Konzertkarten"),
            StatementRow(date: day(2), amount: money("-34.99"), name: "Netz Direkt", purpose: "Rechnung"),
            StatementRow(date: day(3), amount: money("-52.10"), name: "Tankstelle Nord", purpose: "Kartenzahlung"),
            StatementRow(date: day(4), amount: money("-31.80"), name: "Pizzeria Lago", purpose: "Kartenzahlung")
        ]
        if let due = store.fixedDues().first(where: { !$0.booked }) {
            rows.append(StatementRow(date: min(due.due, store.today), amount: -due.amount, name: due.cost.name, purpose: ""))
        }
        if let known = store.entries.last(where: { $0.source == .receipt }) {
            rows.append(StatementRow(date: known.date, amount: -known.amount, name: known.merchant, purpose: "Kartenzahlung"))
        }
        return StatementDraft(fileName: "Umsatz.csv", suggestions: StatementMatcher.suggestions(rows, entries: store.entries, fixed: store.fixed,
                                                                                            currency: store.currency, monthStartDay: store.monthStartDay))
    }
}
