import Foundation

/// Ein Umsatz aus einem Kontoauszug, wie er in der Datei steht.
struct StatementRow: Equatable, Sendable {
    var date: Date
    /// Mit Vorzeichen: Ausgaben negativ.
    var amount: Decimal
    var name: String
    var purpose: String
    var currency = ""
}

/// Liest Kontoauszüge als Datei, ganz auf dem iPhone: Tabellen (CSV) vieler Banken und CAMT.053/.052 (XML).
enum StatementReader {
    enum Failure: Error, Equatable {
        case tooLarge, pdf, zip, noTable, empty
    }

    static let maximumBytes = 20_000_000

    static func read(_ raw: Data, calendar: Calendar = .current) throws -> [StatementRow] {
        guard raw.count <= maximumBytes else { throw Failure.tooLarge }
        if raw.starts(with: Data("%PDF".utf8)) { throw Failure.pdf }
        if raw.starts(with: [0x50, 0x4B, 0x03, 0x04]) { throw Failure.zip }
        let text = decode(raw)
        guard !text.trimmed.isEmpty else { throw Failure.empty }
        let head = text.prefix(4000)
        let rows: [StatementRow]
        if head.contains("<") && (head.contains("BkToCstmr") || head.contains("camt.05")) {
            rows = CamtReader(calendar: calendar).read(raw)
        } else {
            rows = try table(text, calendar: calendar)
        }
        guard !rows.isEmpty else { throw Failure.empty }
        return rows
    }

    /// UTF-8, UTF-16 mit Kennung oder die alte Windows-Kodierung vieler Banken.
    static func decode(_ raw: Data) -> String {
        if raw.starts(with: [0xFF, 0xFE]) || raw.starts(with: [0xFE, 0xFF]) { return String(data: raw, encoding: .utf16) ?? "" }
        let text = String(data: raw, encoding: .utf8) ?? String(data: raw, encoding: .windowsCP1252) ?? String(data: raw, encoding: .isoLatin1) ?? ""
        return text.hasPrefix("\u{FEFF}") ? String(text.dropFirst()) : text
    }

    // MARK: Tabelle

    private struct Columns {
        var date: Int
        var amount: Int?
        var debit: Int?
        var credit: Int?
        var payer: Int?
        var payee: Int?
        var purpose: Int?
        var kind: Int?
        var currency: Int?
        var status: Int?
    }

    static func table(_ text: String, calendar: Calendar = .current) throws -> [StatementRow] {
        for separator in [";", ",", "\t"] as [Character] {
            let lines = split(text, separator: separator)
            // Vor der eigentlichen Tabelle stehen oft Zeilen mit Kontonummer und Zeitraum.
            guard let head = lines.prefix(40).firstIndex(where: { Self.columns($0) != nil }), let found = Self.columns(lines[head]) else { continue }
            return Self.rows(Array(lines.dropFirst(head + 1)), found, calendar: calendar)
        }
        throw Failure.noTable
    }

    /// Zerlegt eine Tabelle; Felder in Anführungszeichen dürfen Trennzeichen und Zeilenumbrüche enthalten.
    static func split(_ text: String, separator: Character) -> [[String]] {
        var lines: [[String]] = []
        var fields: [String] = []
        var field = ""
        var quoted = false
        let characters = Array(text)
        var i = 0
        while i < characters.count {
            let c = characters[i]
            if quoted {
                if c == "\"" {
                    if i + 1 < characters.count, characters[i + 1] == "\"" {
                        field.append("\"")
                        i += 1
                    } else {
                        quoted = false
                    }
                } else {
                    field.append(c)
                }
            } else if c == "\"", field.trimmed.isEmpty {
                field = ""
                quoted = true
            } else if c == separator {
                fields.append(field.trimmed)
                field = ""
            } else if c.isNewline {
                fields.append(field.trimmed)
                field = ""
                if fields.contains(where: { !$0.isEmpty }) { lines.append(fields) }
                fields = []
            } else {
                field.append(c)
            }
            i += 1
        }
        fields.append(field.trimmed)
        if fields.contains(where: { !$0.isEmpty }) { lines.append(fields) }
        return lines
    }

    private static func plain(_ title: String) -> String {
        title.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
            .replacingOccurrences(of: "ae", with: "a").replacingOccurrences(of: "ue", with: "u").replacingOccurrences(of: "oe", with: "o")
    }

    /// Findet die Spalten über ihre Überschriften. `nil` = diese Zeile ist keine Kopfzeile.
    private static func columns(_ fields: [String]) -> Columns? {
        let titles = fields.map(plain)
        func find(_ names: [String]) -> Int? {
            for name in names {
                if let i = titles.firstIndex(of: name) { return i }
            }
            for name in names {
                if let i = titles.firstIndex(where: { $0.hasPrefix(name) }) { return i }
            }
            return nil
        }
        guard titles.count >= 3 else { return nil }
        let dayColumn = find(["buchungstag", "buchungsdatum", "booking date", "completed date", "buchung", "datum", "date", "fecha", "data", "transaction date"])
        guard let day = dayColumn else { return nil }
        let amount = find(["betrag", "umsatz in", "umsatz", "amount", "montant", "importe", "importo", "valor", "bedrag", "kwota"])
        let debit = find(["soll", "belastung", "debit", "lastschrift"])
        let credit = find(["haben", "gutschrift", "credit"])
        guard amount != nil || (debit != nil && credit != nil) else { return nil }
        return Columns(
            date: day,
            amount: amount,
            debit: amount == nil ? debit : nil,
            credit: amount == nil ? credit : nil,
            payer: find(["zahlungspflichtige"]),
            payee: find(["begunstigter/zahlungspflichtiger", "name zahlungsbeteiligter", "auftraggeber/empfanger", "zahlungsempfanger", "begunstigter",
                         "auftraggeber / begunstigter", "empfanger", "partner name", "payee", "name", "description"]),
            purpose: find(["verwendungszweck", "payment reference", "reference", "purpose", "beschreibung", "buchungstext", "description"]),
            kind: find(["buchungstext", "vorgang"]),
            currency: find(["wahrung", "currency", "devise"]),
            status: find(["status", "info", "state"])
        )
    }

    private static func rows(_ lines: [[String]], _ c: Columns, calendar: Calendar) -> [StatementRow] {
        func field(_ line: [String], _ i: Int?) -> String {
            guard let i, i < line.count else { return "" }
            return line[i].split(whereSeparator: \.isWhitespace).joined(separator: " ")
        }
        let monthFirst = isMonthFirst(lines.map { field($0, c.date) })
        var out: [StatementRow] = []
        for line in lines {
            guard let day = Self.date(field(line, c.date), monthFirst: monthFirst, calendar: calendar) else { continue }
            // Vorgemerktes kommt später noch einmal als gebucht: erst dann übernehmen.
            let status = plain(field(line, c.status))
            if status.contains("vorgemerkt") || status.contains("pending") || status.contains("reverted") { continue }
            var found: Decimal?
            if let i = c.amount {
                found = signed(field(line, i))
            } else if let debit = signed(field(line, c.debit)), debit != 0 {
                found = -abs(debit)
            } else if let credit = signed(field(line, c.credit)) {
                found = abs(credit)
            }
            guard let value = found, value != 0 else { continue }
            var name = field(line, c.payee)
            // Getrennte Spalten für beide Seiten: Beim Geldeingang zählt, wer gezahlt hat.
            if value > 0, c.payer != nil {
                let payer = field(line, c.payer)
                if !payer.isEmpty { name = payer }
            }
            var purpose = field(line, c.purpose)
            if purpose == name { purpose = "" }
            if name.isEmpty { name = field(line, c.kind) }
            out.append(StatementRow(date: day, amount: value, name: name, purpose: purpose, currency: field(line, c.currency).uppercased()))
        }
        return out
    }

    /// Betrag mit Vorzeichen: „-1.234,56 €“, „12.50-“, „+3,00“, „(4.00)“.
    static func signed(_ text: String) -> Decimal? {
        var t = text.uppercased().filter { !$0.isWhitespace }
        for word in ["EUR", "€", "CHF", "PLN", "ZŁ", "GBP", "£", "USD", "$", "'", "’"] { t = t.replacingOccurrences(of: word, with: "") }
        t = t.replacingOccurrences(of: "−", with: "-").replacingOccurrences(of: "–", with: "-")
        let negative = t.hasPrefix("-") || t.hasSuffix("-") || (t.hasPrefix("(") && t.hasSuffix(")"))
        t = t.trimmingCharacters(in: CharacterSet(charactersIn: "+-()"))
        guard let first = t.first, first.isNumber || first == "," || first == ".", let value = Decimal.parse(t) else { return nil }
        return negative ? -value : value
    }

    private static func parts(_ text: String) -> [Int]? {
        let day = text.split(whereSeparator: { $0 == " " || $0 == "T" }).first.map(String.init) ?? text
        let numbers = day.split(whereSeparator: { ".-/".contains($0) }).map(String.init)
        guard numbers.count == 3 else { return nil }
        let values = numbers.compactMap { Int($0) }
        return values.count == 3 ? values : nil
    }

    /// „12/31/2026“: Steht irgendwo in der zweiten Stelle mehr als 12, kommt der Monat zuerst.
    private static func isMonthFirst(_ dates: [String]) -> Bool {
        dates.contains { text in
            guard text.contains("/"), let p = parts(text), p[0] <= 12 else { return false }
            return p[1] > 12
        }
    }

    static func date(_ text: String, monthFirst: Bool = false, calendar: Calendar = .current) -> Date? {
        guard let p = parts(text) else { return nil }
        var year = p[2], month = p[1], day = p[0]
        if p[0] > 31 {
            year = p[0]; month = p[1]; day = p[2]
        } else if monthFirst {
            month = p[0]; day = p[1]
        }
        if year < 100 { year += 2000 }
        guard (1990...2100).contains(year), (1...12).contains(month), (1...31).contains(day) else { return nil }
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        guard let date = gregorian.date(from: DateComponents(year: year, month: month, day: day, hour: 12)),
              gregorian.component(.day, from: date) == day else { return nil }
        return date
    }
}

/// Kontoauszug im europäischen Bankenformat CAMT.053 oder CAMT.052.
final class CamtReader: NSObject, XMLParserDelegate {
    private struct Draft {
        var amount = ""
        var currency = ""
        var isCredit = false
        var isReversal = false
        var status = ""
        var booked = ""
        var valued = ""
        var debtor = ""
        var creditor = ""
        var purpose: [String] = []
        var info = ""
    }

    private let calendar: Calendar
    private var path: [String] = []
    private var text = ""
    private var draft: Draft?
    private var rows: [StatementRow] = []

    init(calendar: Calendar) { self.calendar = calendar }

    func read(_ raw: Data) -> [StatementRow] {
        let parser = XMLParser(data: raw)
        parser.shouldProcessNamespaces = true
        parser.shouldResolveExternalEntities = false
        parser.delegate = self
        parser.parse()
        return rows
    }

    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
        path.append(name)
        text = ""
        if name == "Ntry" { draft = Draft() }
        // Nur der Betrag des Umsatzes selbst, nicht der einzelner Teile darin.
        if name == "Amt", path.dropLast().last == "Ntry" { draft?.currency = attributes["Ccy"] ?? "" }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        let value = text.trimmed
        let parent = path.dropLast().last ?? ""
        text = ""
        defer { path.removeLast() }
        guard draft != nil else { return }
        switch name {
        case "Amt" where parent == "Ntry": draft?.amount = value
        case "CdtDbtInd" where parent == "Ntry": draft?.isCredit = value == "CRDT"
        case "RvslInd" where parent == "Ntry": draft?.isReversal = value == "true" || value == "1"
        case "Sts" where parent == "Ntry" && !value.isEmpty: draft?.status = value
        case "Cd" where parent == "Sts": draft?.status = value
        case "Dt" where parent == "BookgDt", "DtTm" where parent == "BookgDt": draft?.booked = value
        case "Dt" where parent == "ValDt", "DtTm" where parent == "ValDt": draft?.valued = value
        case "Nm":
            if path.contains("Dbtr"), draft?.debtor.isEmpty == true { draft?.debtor = value }
            if path.contains("Cdtr"), draft?.creditor.isEmpty == true { draft?.creditor = value }
        case "Ustrd": if !value.isEmpty { draft?.purpose.append(value) }
        case "AddtlNtryInf": draft?.info = value
        case "Ntry":
            if let draft { finish(draft) }
            draft = nil
        default: break
        }
    }

    private func finish(_ d: Draft) {
        guard d.status != "PDNG", let amount = Decimal(string: d.amount, locale: Locale(identifier: "en_US_POSIX")), amount != 0,
              let date = StatementReader.date(d.booked.isEmpty ? d.valued : d.booked, calendar: calendar) else { return }
        // Bei einer Rückbuchung nennt die Bank schon die Richtung der Rückbuchung selbst.
        let name = d.isCredit != d.isReversal ? d.debtor : d.creditor
        rows.append(StatementRow(date: date, amount: d.isCredit ? abs(amount) : -abs(amount), name: name.isEmpty ? d.info : name,
                                 purpose: d.purpose.joined(separator: " "), currency: d.currency.uppercased()))
    }
}

/// Vorschlag zu einem Umsatz, den der Nutzer vor dem Übernehmen prüft.
struct StatementSuggestion: Identifiable, Equatable, Sendable {
    enum Match: Equatable, Sendable {
        case new
        /// Aus einem früheren Auszug schon übernommen.
        case imported
        /// Von Hand oder per Bon schon gebucht (gleicher Betrag, höchstens vier Tage auseinander).
        case booked(String)
        /// Passt zu Fixkosten oder zum Gehalt: wird als bezahlt gebucht und zählt nicht doppelt.
        case fixed(id: UUID, due: Date, name: String)
        /// Andere Währung als die App.
        case currency(String)
    }

    let id: String
    let row: StatementRow
    let match: Match
    var category: Category
    var isOn: Bool

    var isIncome: Bool { row.amount > 0 }

    /// Buchung, die daraus wird.
    var entry: Entry {
        var e = Entry(amount: abs(row.amount), isIncome: isIncome, category: category, date: row.date,
                      note: row.purpose == row.name ? "" : String(row.purpose.prefix(140)),
                      merchant: String(row.name.prefix(60)), source: .bank)
        e.bankKey = id
        if case .fixed(let cost, let due, let name) = match {
            e.fixedID = cost
            e.fixedDue = due
            e.merchant = name
            e.source = .fixed
        }
        return e
    }
}

/// Gleicht einen Auszug mit den vorhandenen Buchungen ab.
enum StatementMatcher {
    static func suggestions(_ rows: [StatementRow], entries: [Entry], fixed: [FixedCost], currency: String,
                            calendar: Calendar = .current) -> [StatementSuggestion] {
        let known = Set(entries.compactMap(\.bankKey))
        var free = entries.filter { $0.bankKey == nil && $0.fixedID == nil }
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        var claimed: Set<String> = []
        var seen: [String: Int] = [:]
        var out: [StatementSuggestion] = []
        for row in rows.sorted(by: { $0.date > $1.date }) {
            let base = fingerprint(row, calendar: calendar)
            let count = (seen[base] ?? 0) + 1
            seen[base] = count
            let key = base + "#\(count)"
            var category = Self.category(for: row, entries: entries)
            var match = StatementSuggestion.Match.new
            if !row.currency.isEmpty, row.currency.count == 3, row.currency != currency {
                match = .currency(row.currency)
            } else if known.contains(key) {
                match = .imported
            } else if let i = free.firstIndex(where: { isSame($0, row, calendar: calendar) }) {
                let e = free.remove(at: i)
                match = .booked(e.merchant.isEmpty ? e.category.title : e.merchant)
            } else if let hit = fixedMatch(row, fixed: fixed, book: book, claimed: claimed, calendar: calendar) {
                claimed.insert(claim(hit.cost, hit.due, calendar))
                match = .fixed(id: hit.cost.id, due: hit.due, name: hit.cost.name)
                category = hit.cost.category
            }
            let on: Bool
            switch match {
            case .new, .fixed: on = true
            case .imported, .booked, .currency: on = false
            }
            out.append(StatementSuggestion(id: key, row: row, match: match, category: category, isOn: on))
        }
        return out
    }

    /// Tag, Betrag, Name und Zweck ohne Leerzeichen und Satzzeichen.
    static func fingerprint(_ row: StatementRow, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: row.date)
        let text = simple(row.name + row.purpose)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)|\(row.amount)|\(text.prefix(80))"
    }

    private static func simple(_ text: String) -> String {
        String(text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased().filter { $0.isLetter || $0.isNumber })
    }

    private static func isSame(_ entry: Entry, _ row: StatementRow, calendar: Calendar) -> Bool {
        guard entry.signed == row.amount else { return false }
        let from = calendar.startOfDay(for: entry.date)
        let to = calendar.startOfDay(for: row.date)
        // Die Karte bucht am Tag des Einkaufs oder wenige Tage danach, nie davor.
        return (0...4).contains(calendar.dateComponents([.day], from: from, to: to).day ?? 99)
    }

    private static func claim(_ cost: FixedCost, _ due: Date, _ calendar: Calendar) -> String {
        "\(cost.id)|\(calendar.startOfDay(for: due).timeIntervalSince1970)"
    }

    /// Ausgaben müssen auf den Cent stimmen, das Gehalt darf 15 % abweichen; der Termin liegt höchstens sechs Tage daneben.
    private static func fixedMatch(_ row: StatementRow, fixed: [FixedCost], book: FixedBook, claimed: Set<String>,
                                   calendar: Calendar) -> (cost: FixedCost, due: Date)? {
        guard let from = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: row.date)),
              let to = calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: row.date)) else { return nil }
        var best: (cost: FixedCost, due: Date, gap: TimeInterval)?
        for cost in fixed where cost.isIncome == (row.amount > 0) {
            let paid = abs(row.amount)
            let fits = cost.isIncome ? abs(paid - cost.amount) <= cost.amount * Decimal(string: "0.15")! : paid == cost.amount
            guard fits else { continue }
            for due in cost.dues(from: from, to: to, calendar: calendar) {
                guard book.entry(for: cost, due: due) == nil, !claimed.contains(claim(cost, due, calendar)) else { continue }
                let gap = abs(due.timeIntervalSince(row.date))
                if best == nil || gap < (best?.gap ?? gap) { best = (cost: cost, due: due, gap: gap) }
            }
        }
        return best.map { (cost: $0.cost, due: $0.due) }
    }

    /// Gleicher Name wie früher → gleiche Kategorie; sonst bekannte Wörter; sonst „Sonstiges“.
    static func category(for row: StatementRow, entries: [Entry]) -> Category {
        if row.amount > 0 { return .income }
        let name = simple(row.name)
        if !name.isEmpty, let before = entries.last(where: { !$0.isIncome && $0.category != .other && simple($0.merchant) == name }) {
            return before.category
        }
        let words = " " + (row.name + " " + row.purpose)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: " ") + " "
        for (category, list) in keywords where list.contains(where: { words.contains(" " + $0) }) { return category }
        return .other
    }

    /// Wortanfänge, nur zum Zuordnen; der Nutzer sieht und ändert den Vorschlag vor dem Übernehmen.
    private static let keywords: [(Category, [String])] = [
        (.fuel, ["tankstelle", "aral", "shell", "esso", "jet tank", "totalenergies", "orlen", "repsol", "station service", "gasolinera"]),
        (.groceries, ["rewe", "edeka", "aldi", "lidl", "penny", "netto", "kaufland", "hofer", "billa", "spar ", "tegut", "norma ", "bio company", "denn s", "alnatura",
                      "migros", "coop ", "carrefour", "auchan", "leclerc", "intermarche", "monoprix", "mercadona", "esselunga", "conad", "continente",
                      "pingo doce", "albert heijn", "ah to go", "jumbo", "biedronka", "zabka", "tesco", "sainsbury", "supermarkt", "supermercado", "backerei",
                      "baeckerei", "metzgerei", "boulangerie"]),
        (.drugstore, ["dm drogerie", "dm fil", "dm sagt", "rossmann", "muller drogerie", "bipa", "etos", "kruidvat", "drogerie", "drogheria"]),
        (.health, ["apotheke", "pharmacie", "farmacia", "apotheek", "apteka", "praxis", "zahnarzt", "arzt", "optik"]),
        (.eating_out, ["restaurant", "ristorante", "pizzeria", "cafe", "kaffee", "mcdonald", "burger", "lieferando", "uber eats", "imbiss", "bistro", "gasthaus"]),
        (.transport, ["db vertrieb", "deutsche bahn", "bvg", "mvg", "hvv", "rmv", "vrr", "wiener linien", "obb", "sncf", "ratp", "renfe", "trenitalia", "ns groep",
                      "pkp", "uber ", "bolt", "taxi", "flixbus", "parkhaus", "parking"]),
        (.phone, ["telekom", "vodafone", "o2 ", "telefonica", "1 1 ", "congstar", "orange", "sfr ", "movistar", "tim ", "kpn"]),
        (.energy, ["stadtwerke", "vattenfall", "eon ", "e on ", "enbw", "strom", "gas ", "edf ", "engie", "iberdrola", "enel "]),
        (.insurance, ["versicherung", "allianz", "huk ", "axa", "assurance", "seguros", "assicurazion", "verzekering", "ubezpiecz"]),
        (.subscriptions, ["netflix", "spotify", "disney", "apple com bill", "amazon prime", "dazn", "youtube", "audible"]),
        (.housing, ["miete", "hausverwaltung", "wohnbau", "loyer", "alquiler", "affitto", "renda", "huur", "czynsz"]),
        (.household, ["ikea", "obi ", "bauhaus", "hornbach", "toom", "leroy merlin", "castorama"]),
        (.clothing, ["zalando", "h m ", "c a ", "zara", "peek", "deichmann", "decathlon", "primark"]),
        (.electronics, ["mediamarkt", "media markt", "saturn", "apple store", "fnac", "notebooksbilliger"]),
        (.pets, ["fressnapf", "tierarzt", "zooplus", "futterhaus"]),
        (.leisure, ["kino", "cinema", "theater", "museum", "eventim", "fitness", "schwimmbad"])
    ]
}
