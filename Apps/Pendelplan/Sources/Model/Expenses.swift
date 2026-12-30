import Foundation

/// Kategorien wie im Rezept des Vermittlungs-Dienstes (`proxy/src/recipes/pendelplan.ts`, EXPENSE_CATEGORIES).
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case clothing, school, childcare, health, activities, food, transport, holiday, gifts, other

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .clothing: return "tshirt"
        case .school: return "pencil.and.ruler"
        case .childcare: return "figure.and.child.holdinghands"
        case .health: return "cross.case"
        case .activities: return "figure.run"
        case .food: return "fork.knife"
        case .transport: return "tram"
        case .holiday: return "suitcase"
        case .gifts: return "gift"
        case .other: return "tray"
        }
    }

    /// Unbekannte Werte (z. B. aus einer neueren Antwort) werden zu „Sonstiges“.
    static func from(_ raw: String) -> ExpenseCategory { ExpenseCategory(rawValue: raw) ?? .other }
}

/// Stand einer Ausgabe zwischen den Eltern, von Hand gesetzt.
enum ExpenseStatus: String, Codable, CaseIterable, Sendable {
    /// Noch nicht ausgeglichen: zählt im Saldo.
    case open
    /// Ausgeglichen: zählt nicht mehr.
    case paid
    /// Von der Gegenseite abgelehnt: zählt nicht.
    case declined
}

/// Eine gemeinsame Ausgabe für die Kinder.
struct Expense: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    /// Betrag in Cent (59,90 € = 5990).
    var amountCents: Int
    var day: CivilDay
    var category: ExpenseCategory
    /// Mein Anteil in Prozent (0–100); der Rest trägt der andere Elternteil.
    var myShare: Int = 50
    var paidBy: ParentRole = .me
    var status: ExpenseStatus = .open
    /// Tag, an dem der Stand zuletzt gesetzt wurde.
    var statusDay: CivilDay?
    var childIDs: [UUID] = []
    /// Dateiname des Belegfotos im App-Ordner (nur auf diesem iPhone), sonst nil.
    var receiptFile: String?
    var note: String = ""
    /// Wann angelegt; nil = vor dieser Fassung eingetragen. Optional wie das Folgende, damit ältere Daten lesbar bleiben.
    var createdAt: Date?
    /// Spätere Änderungen; nil = keine.
    var history: [EntryChange]?

    /// Was der andere Elternteil mir schuldet (positiv) oder ich ihm (negativ), solange die Ausgabe offen ist.
    var balanceCents: Int {
        guard status == .open else { return 0 }
        let parts = Expense.parts(amountCents, myShare: myShare, paidBy: paidBy)
        return paidBy == .me ? parts.other : -parts.me
    }

    /// Beide Anteile in ganzen Cent, zusammen immer der Betrag. Gerundet wird, was der eine dem anderen überweist; der Rest
    /// bleibt bei der Person, die bezahlt hat. Eingabe, Saldo und Bericht rechnen nur hierüber.
    static func parts(_ cents: Int, myShare: Int, paidBy: ParentRole) -> (me: Int, other: Int) {
        let share = min(max(myShare, 0), 100)
        if paidBy == .me {
            let other = Money2.percent(cents, 100 - share)
            return (cents - other, other)
        }
        let me = Money2.percent(cents, share)
        return (me, cents - me)
    }
}

extension AppData {
    /// „Brille, für Mia“; ohne eigenen Titel steht die Kategorie da.
    func title(of expense: Expense) -> String {
        let title = expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title
        let kids = children.filter { expense.childIDs.contains($0.id) }.map(\.name).filter { !$0.isEmpty }
        return Self.title(title, kids: kids)
    }

    /// Kinder, die schon im Titel stehen („Brille Mia“), werden nicht noch einmal genannt.
    static func title(_ title: String, kids: [String]) -> String {
        let missing = kids.filter { !title.localizedCaseInsensitiveContains($0) }
        return missing.isEmpty ? title : T("expenses.for", title, Fmt.list(missing))
    }
}

/// Saldo „wer schuldet wem“ über alle offenen Ausgaben.
struct ExpenseBalance: Equatable, Sendable {
    /// Positiv: der andere Elternteil schuldet mir; negativ: ich schulde ihm.
    var cents: Int
    var openCount: Int

    init(_ expenses: [Expense]) {
        cents = expenses.reduce(0) { $0 + $1.balanceCents }
        openCount = expenses.filter { $0.status == .open }.count
    }

    /// Was ein Elternteil für offene Ausgaben vorgestreckt hat.
    static func advanced(_ expenses: [Expense], by role: ParentRole) -> Int {
        expenses.filter { $0.status == .open && $0.paidBy == role }.reduce(0) { $0 + $1.amountCents }
    }

    /// Anteil eines Elternteils an allen offenen Ausgaben. Ausgleich = ausgelegt minus eigener Anteil.
    static func share(_ expenses: [Expense], of role: ParentRole) -> Int {
        let open = expenses.filter { $0.status == .open }
        let mine = open.reduce(0) { sum, item in
            sum + Expense.parts(item.amountCents, myShare: item.myShare, paidBy: item.paidBy).me
        }
        return role == .me ? mine : open.reduce(0) { $0 + $1.amountCents } - mine
    }

    /// Wer schuldet: nil = ausgeglichen.
    var debtor: ParentRole? {
        if cents > 0 { return .other }
        if cents < 0 { return .me }
        return nil
    }
}

/// Geldbeträge in Cent rechnen und anzeigen (eigener Name, weil der Kern schon `Money` hat).
enum Money2 {
    /// Anteil in Prozent, kaufmännisch auf Cent gerundet.
    static func percent(_ cents: Int, _ percent: Int) -> Int {
        let product = cents * percent
        return product >= 0 ? (product + 50) / 100 : -((-product + 50) / 100)
    }

    /// Betrag aus der Auswertung (z. B. 59.9) in Cent.
    static func cents(from amount: Double) -> Int { cents(text: "\(amount)") ?? 0 }

    /// Dezimalzahl mit Punkt in ganze Cent, kaufmännisch gerundet. Ohne Umweg über Kommazahlen des Rechners: 1,005 sind 1,01.
    private static func cents(text: String) -> Int? {
        guard let value = Double(text), value >= 0, value < 1_000_000,
              let exact = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        var scaled = exact * 100
        var whole = Decimal()
        NSDecimalRound(&whole, &scaled, 0, .plain)
        return NSDecimalNumber(decimal: whole).intValue
    }

    /// Währung aus dem Profil; der Speicher setzt sie beim Laden und bei jeder Änderung.
    static var currency = "EUR"
    /// Auswahl im Profil: die Währungen, in denen die App-Sprachen bezahlen.
    static let choices = ["EUR", "CHF", "GBP", "USD", "PLN"]

    /// Anzeige in der Währung und Sprache der App, z. B. „59,90 €“.
    static func format(_ cents: Int, currency: String = Money2.currency) -> String {
        let value = Decimal(cents) / 100
        return value.formatted(.currency(code: currency).locale(LanguageSettings.locale))
    }

    /// Ohne Nachkommastellen, wenn der Betrag glatt ist: „180 €“.
    static func short(_ cents: Int, currency: String = Money2.currency) -> String {
        guard cents % 100 == 0 else { return format(cents, currency: currency) }
        return (Decimal(cents) / 100).formatted(.currency(code: currency).precision(.fractionLength(0)).locale(LanguageSettings.locale))
    }

    /// Liest eine Eingabe wie „59,90“ oder „59.90“ in Cent.
    static func parse(_ text: String) -> Int? {
        let cleaned = text.filter { $0.isNumber || $0 == "," || $0 == "." || $0 == "-" }
        guard !cleaned.isEmpty else { return nil }
        var normalized = cleaned
        if let comma = cleaned.lastIndex(of: ","), let dot = cleaned.lastIndex(of: ".") {
            // Das hintere Zeichen ist das Dezimalzeichen.
            if comma > dot {
                normalized = cleaned.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
            } else {
                normalized = cleaned.replacingOccurrences(of: ",", with: "")
            }
        } else {
            // Nur eine Sorte Trennzeichen: Stehen dahinter genau drei Ziffern („1.234“), trennt es Tausender.
            let parts = cleaned.replacingOccurrences(of: ",", with: ".").split(separator: ".", omittingEmptySubsequences: false)
            normalized = parts.joined(separator: parts.count > 1 && parts.last?.count == 3 ? "" : ".")
        }
        return cents(text: normalized)
    }
}
