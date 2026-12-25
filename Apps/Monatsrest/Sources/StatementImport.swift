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
        /// Die Datei bricht mittendrin ab: lieber nichts als ein halber Auszug.
        case cut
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
            rows = try CamtReader(calendar: calendar).read(raw)
        } else {
            rows = try table(text, calendar: calendar)
        }
        guard !rows.isEmpty else { throw Failure.empty }
        return rows
    }

    /// UTF-8, UTF-16 mit Kennung oder die alte Windows-Kodierung vieler Banken.
    static func decode(_ raw: Data) -> String {
        if raw.starts(with: [0xFF, 0xFE]) || raw.starts(with: [0xFE, 0xFF]) { return String(data: raw, encoding: .utf16) ?? "" }
        var text = String(data: raw, encoding: .utf8) ?? String(data: raw, encoding: .windowsCP1252) ?? String(data: raw, encoding: .isoLatin1) ?? ""
        // Polnische Banken nutzen die mitteleuropäische Windows-Kodierung; erkennbar an ihren Überschriften ohne Sonderzeichen.
        if text.contains("Data operacji") || text.contains("Data transakcji"), String(data: raw, encoding: .utf8) == nil {
            text = String(data: raw, encoding: .windowsCP1250) ?? text
        }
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
        /// Eigene Spalte für die Richtung („Af“/„Bij“); der Betrag steht dann ohne Vorzeichen da.
        var direction: Int?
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
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "ae", with: "a").replacingOccurrences(of: "ue", with: "u").replacingOccurrences(of: "oe", with: "o")
    }

    /// Findet die Spalten über ihre Überschriften. `nil` = diese Zeile ist keine Kopfzeile.
    private static func columns(_ fields: [String]) -> Columns? {
        let titles = fields.map(plain)
        /// `whole`: Wörter, die nur als ganze Überschrift zählen („Umsatz“, aber nicht „Umsatzart“).
        func find(_ names: [String], whole: Set<String> = []) -> Int? {
            for name in names {
                if let i = titles.firstIndex(of: name) { return i }
            }
            for name in names where !whole.contains(name) {
                if let i = titles.firstIndex(where: { $0.hasPrefix(name) }) { return i }
            }
            return nil
        }
        guard titles.count >= 3 else { return nil }
        // Nur Überschriften, die für echte Bankdateien belegt sind (Quellen: APP.md, Abschnitt „Kontoauszug“).
        let dayColumn = find(["buchungstag", "buchungsdatum", "booking date", "completed date", "buchung", "data operacji", "data transakcji",
                              "data operazione", "data contabile", "data mov.", "fecha de operacion", "fecha operacion", "date operation",
                              "date de l'operation", "dateop", "transactiedatum", "datum", "date", "fecha", "data", "transaction date"])
        guard let day = dayColumn else { return nil }
        let amount = find(["betrag", "umsatz in", "umsatz (", "umsatz", "kwota w walucie rachunku", "amount", "montant", "importe", "importo", "valor",
                           "bedrag", "kwota"], whole: ["umsatz"])
        let debit = find(["soll", "belastung", "debit", "lastschrift", "addebiti", "uscite", "dare", "cargo"])
        let credit = find(["haben", "gutschrift", "credit", "accrediti", "entrate", "avere", "abono"])
        guard amount != nil || (debit != nil && credit != nil) else { return nil }
        return Columns(
            date: day,
            amount: amount,
            // Nur als Paar: „Lastschrift Ursprungsbetrag“ allein ist keine Soll-Spalte.
            debit: credit == nil ? nil : debit,
            credit: debit == nil ? nil : credit,
            payer: find(["zahlungspflichtige", "nazwa nadawcy"]),
            payee: find(["begunstigter/zahlungspflichtiger", "name zahlungsbeteiligter", "auftraggeber/empfanger", "zahlungsempfanger", "begunstigter",
                         "auftraggeber / begunstigter", "empfanger", "partner name", "payee", "naam tegenpartij", "naam / omschrijving",
                         "tegenrekeninghouder", "nadawca/odbiorca", "nazwa odbiorcy", "nombre comercio", "libelle simplifie", "libelle operation",
                         "libelle", "concepto", "descripcion", "descrizione completa", "descrizione_completa", "descrizione", "descricao",
                         "descritivo", "name", "description", "label", "opis operacji"]),
            purpose: find(["verwendungszweck", "payment reference", "mededelingen", "omschrijving-1", "omschrijving", "tytul", "szczegoly transakcji",
                           "opis transakcji", "detail de l'ecriture", "informations complementaires", "libelle operation", "reference", "purpose",
                           "beschreibung", "buchungstext", "description"]),
            kind: find(["buchungstext", "umsatzart", "vorgang", "typ transakcji", "opis operacji"]),
            currency: find(["waluta rachunku", "wahrung", "currency", "devise", "divisa", "munt", "waluta", "valutacode"]),
            status: find(["status", "info", "state"]),
            direction: find(["af bij", "creditdebet"])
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
            // Eine leere Betragsspalte neben Soll und Haben sagt nichts: dann gelten diese.
            if let i = c.amount, c.debit == nil || !field(line, i).isEmpty {
                found = signed(field(line, i)).map { directed($0, field(line, c.direction)) }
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
            if name.isEmpty, let labelled = labelledName(line) { name = labelled }
            if name.isEmpty { name = field(line, c.kind) }
            out.append(StatementRow(date: day, amount: value, name: name, purpose: purpose, currency: field(line, c.currency).uppercased()))
        }
        return out
    }

    /// Niederlande: „Af“ und „D“ gehen ab, „Bij“ und „C“ kommen dazu.
    private static func directed(_ amount: Decimal, _ direction: String) -> Decimal {
        switch direction.lowercased().first {
        case "a", "d": return -abs(amount)
        case "b", "c": return abs(amount)
        default: return amount
        }
    }

    /// PKO schreibt Laden und Gegenseite als „Bezeichnung: Wert“ in Spalten ohne Überschrift.
    private static func labelledName(_ line: [String]) -> String? {
        for label in ["Adres:", "Nazwa odbiorcy:", "Nazwa nadawcy:"] {
            guard let cell = line.first(where: { $0.contains(label) }), let range = cell.range(of: label) else { continue }
            var value = String(cell[range.upperBound...])
            for stop in ["Miasto:", "Kraj:"] {
                if let end = value.range(of: stop) { value = String(value[..<end.lowerBound]) }
            }
            if !value.trimmed.isEmpty { return value.trimmed }
        }
        return nil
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
        // JJJJMMTT ohne Trennzeichen (ING Niederlande).
        if day.count == 8, let all = Int(day), day.allSatisfy(\.isNumber) { return [all / 10_000, all / 100 % 100, all % 100] }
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

    func read(_ raw: Data) throws -> [StatementRow] {
        let parser = XMLParser(data: raw)
        parser.shouldProcessNamespaces = true
        parser.shouldResolveExternalEntities = false
        parser.delegate = self
        guard parser.parse() else { throw StatementReader.Failure.cut }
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
        /// Von Hand, per Bon oder unter „Fix“ schon gebucht: gleicher Betrag, wenige Tage auseinander.
        case booked(String)
        /// Passt zu Fixkosten oder zum Gehalt: wird als bezahlt gebucht und zählt nicht doppelt.
        case fixed(id: UUID, due: Date, name: String)
        /// Gleicher Tag und Betrag wie eine Zeile aus einer anderen Datei, oder kurz vor einer getippten Ausgabe gebucht: vielleicht dieselbe Zahlung.
        case maybe
        /// Könnte zum Gehalt oder zu Fixkosten gehören: Der Nutzer entscheidet.
        case ask(Question)
        /// Andere Währung als die App.
        case currency(String)
    }

    /// Ein Vertrag (oder das Gehalt), der zu einem Umsatz passen könnte.
    struct Option: Equatable, Identifiable, Sendable {
        let cost: UUID
        let due: Date
        let name: String
        let amount: Decimal
        let category: Category
        /// Termin ist schon von Hand abgehakt.
        let isPaid: Bool
        /// Die Bank bucht an einem anderen Tag ab als eingetragen: Den Tag zum Übernehmen anbieten.
        let offersDay: Bool

        var id: String { "\(cost.uuidString)-\(due.timeIntervalSince1970)" }
    }

    struct Question: Equatable, Sendable {
        let isIncome: Bool
        /// Alles, was gleich gut passt, der nächste Termin zuerst.
        let options: [Option]
    }

    enum Answer: Equatable, Sendable {
        /// Gehört dazu: ersetzt den geplanten Betrag, auf Wunsch auch den Tag.
        case belongs(Option, movesDay: Bool)
        /// Kommt extra dazu.
        case extra
    }

    /// Der eingetragene Tag einer Fixkosten-Zeile rückt auf den Tag der Bank.
    struct DayMove: Equatable, Sendable {
        let cost: UUID
        let from: Date
        let to: Date
    }

    let id: String
    let row: StatementRow
    /// Zuordnung vor einer Antwort. Die Frage bleibt so erhalten, solange der Auszug offen ist.
    private let found: Match
    var category: Category
    var isOn: Bool
    private(set) var answer: Answer?

    init(id: String, row: StatementRow, match: Match, category: Category, isOn: Bool) {
        self.id = id
        self.row = row
        found = match
        self.category = category
        self.isOn = isOn
    }

    var isIncome: Bool { row.amount > 0 }

    /// Was die Zeile jetzt ist, mit der gegebenen Antwort.
    var match: Match {
        switch answer {
        case nil: return found
        case .extra: return .new
        case .belongs(let o, _): return o.isPaid ? .booked(o.name) : .fixed(id: o.cost, due: o.due, name: o.name)
        }
    }

    var question: Question? {
        if case .ask(let q) = found { return q }
        return nil
    }

    /// Frage noch ohne Antwort.
    var isOpen: Bool { question != nil && answer == nil }

    /// Antworten, ändern oder mit `nil` zurücknehmen: Dann ist die Zeile wieder offen und ohne Haken.
    mutating func reply(_ new: Answer?) {
        guard question != nil else { return }
        answer = new
        switch new {
        case nil: isOn = false
        case .extra: isOn = true
        case .belongs(let o, _): isOn = !o.isPaid
        }
    }

    /// Gewünschte Verschiebung; wer die Zeile danach doch abwählt, verschiebt nichts.
    var dayMove: DayMove? {
        guard case .belongs(let o, movesDay: true) = answer, o.offersDay, o.isPaid || isOn else { return nil }
        return DayMove(cost: o.cost, from: o.due, to: row.date)
    }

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
            if case .belongs(let o, _) = answer { e.category = o.category }
        }
        return e
    }
}

/// Ordnet Umsätze den Terminen von Fixkosten und Gehalt zu, jeden Termin höchstens einmal.
struct FixedPlan {
    private struct Slot {
        let cost: FixedCost
        let due: Date
        /// Von Hand abgehakter Betrag; `nil` = noch offen.
        let paid: Decimal?
    }

    /// So viele Tage darf eine Abbuchung neben ihrem Termin liegen, ohne dass gefragt wird.
    static let nearDays = 6

    private let slots: [Slot]
    /// Je Umsatz der sicher zugeordnete Termin.
    private var sure: [Int?]
    /// Je Umsatz, der gefragt wird, alle gleich gut passenden Termine, der nächste zuerst.
    private var questions: [Int: [Int]] = [:]
    /// Umsatz und Termin liegen weit auseinander.
    private var far: Set<[Int]> = []

    init(rows: [StatementRow], entries: [Entry], fixed: [FixedCost], monthStartDay: Int, calendar: Calendar) {
        let days = rows.map { calendar.startOfDay(for: $0.date) }
        sure = Array(repeating: nil, count: rows.count)
        guard let first = days.min(), let last = days.max(),
              let from = calendar.date(byAdding: .day, value: -40, to: first), let to = calendar.date(byAdding: .day, value: 40, to: last) else {
            slots = []
            return
        }
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        var found: [Slot] = []
        for cost in fixed {
            for due in cost.dues(from: from, to: to, calendar: calendar) {
                let entry = book.entry(for: cost, due: due)
                // Schon aus einem Auszug bezahlt: Der Termin ist vergeben.
                if entry?.bankKey != nil { continue }
                found.append(Slot(cost: cost, due: calendar.startOfDay(for: due), paid: entry?.amount))
            }
        }
        slots = found

        func gap(_ slot: Slot, _ i: Int) -> Int { abs(calendar.dateComponents([.day], from: slot.due, to: days[i]).day ?? 99) }
        // Das Gehalt gehört in seinen Abrechnungsmonat, egal an welchem Tag es kommt; Abbuchungen liegen nah am Termin.
        func inReach(_ slot: Slot, _ i: Int) -> Bool {
            if gap(slot, i) <= Self.nearDays { return true }
            return slot.cost.isIncome && BudgetMonth(containing: days[i], startDay: monthStartDay, calendar: calendar).contains(slot.due)
        }
        func sameMonth(_ slot: Slot, _ i: Int) -> Bool {
            BudgetMonth(containing: days[i], startDay: monthStartDay, calendar: calendar).contains(slot.due)
        }
        func fits(_ slot: Slot, _ i: Int) -> Bool {
            guard slot.cost.isIncome == (rows[i].amount > 0), inReach(slot, i) else { return false }
            let paid = abs(rows[i].amount)
            if slot.cost.isIncome { return Self.isClose(paid, slot.paid ?? slot.cost.amount) }
            // Schon abgehakt gilt der gebuchte Betrag: Bucht die Bank einen anderen, wird gefragt, auch wenn er zum geänderten Vertrag passt.
            return paid == (slot.paid ?? slot.cost.amount)
        }
        // Größte mögliche Zuordnung: Eine Zahlung weicht auf den Nachbartermin aus, wenn dadurch beide einen haben.
        let order = rows.indices.sorted { days[$0] < days[$1] }
        func named(_ s: Int, _ i: Int) -> Bool { Self.isRelated(rows[i], found[s].cost).name }
        /// Erst der Vertrag mit dem Namen aus der Bankzeile nah am Termin, auch über den Monatswechsel; dann der eigene Monat,
        /// darin wieder der Name, dann der nächste Termin. Das Gehalt gehört immer zuerst in seinen Monat.
        func rank(_ s: Int, _ i: Int) -> Int {
            let days = gap(found[s], i), name = named(s, i)
            if name && !found[s].cost.isIncome && days <= Self.nearDays { return days }
            return days + (name ? 0 : 100) + (sameMonth(found[s], i) ? 0 : 1000)
        }
        let choices: [[Int]] = rows.indices.map { i -> [Int] in
            let possible = found.indices.filter { fits(found[$0], i) }
            return possible.sorted { rank($0, i) < rank($1, i) }
        }
        var owner: [Int: Int] = [:]
        func place(_ i: Int, _ tried: inout Set<Int>) -> Bool {
            for s in choices[i] where !tried.contains(s) {
                tried.insert(s)
                if let other = owner[s] {
                    if !place(other, &tried) { continue }
                }
                owner[s] = i
                return true
            }
            return false
        }
        for i in order {
            var tried: Set<Int> = []
            _ = place(i, &tried)
        }
        for (s, i) in owner { sure[i] = s }

        // Was dann noch in Frage kommt, wird gefragt: anderer Betrag oder anderer Tag im selben Abrechnungsmonat.
        // Die deutlichsten Zusammenhänge zuerst. Es fragen nie mehr Zeilen, als Termine frei sind: Eine zweite gleiche Zahlung
        // bleibt so eine eigene Ausgabe. Passen mehrere Verträge gleich gut, stehen alle zur Wahl.
        var taken = Set(owner.keys)
        for level in Doubt.allCases {
            let free = taken
            for i in order where sure[i] == nil && questions[i] == nil {
                var possible = found.indices.filter { s in
                    !free.contains(s) && found[s].cost.isIncome == (rows[i].amount > 0) && (inReach(found[s], i) || sameMonth(found[s], i))
                }
                // Steht der Name eines Vertrags in der Bankzeile, geht es nur um diesen.
                let byName = possible.filter { named($0, i) }
                if !byName.isEmpty { possible = byName }
                let fitting = possible.filter { Self.doubt(rows[i], found[$0].cost, paid: found[$0].paid) == level }
                    .sorted { (gap(found[$0], i), $0) < (gap(found[$1], i), $1) }
                guard let own = fitting.first(where: { !taken.contains($0) }) else { continue }
                taken.insert(own)
                questions[i] = Array(fitting.prefix(Self.maximumOptions))
            }
        }
        // Von Hand abgehakt und der Betrag passt, aber weder Name noch Art: Es könnte auch ein Einkauf sein, also fragen.
        for (i, s) in sure.enumerated() {
            guard let s, found[s].paid != nil, !found[s].cost.isIncome, !Self.isRelated(rows[i], found[s].cost).either else { continue }
            sure[i] = nil
            questions[i] = [s]
        }
        for (i, list) in questions {
            for s in list where gap(found[s], i) > Self.nearDays && !found[s].cost.isIncome { far.insert([i, s]) }
        }
    }

    /// So viele Verträge stehen höchstens zur Wahl.
    static let maximumOptions = 5

    /// Wie stark ein Umsatz nach einer Fixkosten-Zeile aussieht, das Deutlichste zuerst.
    private enum Doubt: CaseIterable { case named, namedSimilar, clear, similar, sameName, sameAmount }

    private static func doubt(_ row: StatementRow, _ cost: FixedCost, paid: Decimal?) -> Doubt? {
        let amount = abs(row.amount)
        // Weihnachtsgeld, neuer Lohn, halber Monat: alles ab der Hälfte des geplanten Gehalts.
        if cost.isIncome { return amount * 2 >= cost.amount ? .similar : nil }
        let related = isRelated(row, cost)
        let exact = amount == cost.amount || amount == paid
        let close = isClose(amount, paid ?? cost.amount)
        // Preiserhöhung oder Nachzahlung: Der Name genügt, egal wie weit der Betrag abweicht.
        if related.name { return exact ? .named : close ? .namedSimilar : .sameName }
        if related.either && (exact || close) { return exact ? .clear : .similar }
        return exact ? .sameAmount : nil
    }

    /// Gleicher Name im Text oder gleiche Art.
    private static func isRelated(_ row: StatementRow, _ cost: FixedCost) -> (name: Bool, either: Bool) {
        let name = StatementMatcher.simple(cost.name)
        let named = name.count >= 4 && StatementMatcher.simple(row.name + row.purpose).contains(name)
        let guess = StatementMatcher.category(for: row, entries: [])
        return (named, named || (guess != .other && guess == cost.category))
    }

    /// Höchstens 15 % auseinander.
    private static func isClose(_ a: Decimal, _ b: Decimal) -> Bool { abs(a - b) * 100 <= b * 15 }

    func match(_ i: Int) -> StatementSuggestion.Match {
        if let s = sure[i] {
            let slot = slots[s]
            return slot.paid == nil ? .fixed(id: slot.cost.id, due: slot.due, name: slot.cost.name) : .booked(slot.cost.name)
        }
        guard let list = questions[i], let first = list.first else { return .new }
        let options = list.map { s -> StatementSuggestion.Option in
            let slot = slots[s]
            return StatementSuggestion.Option(cost: slot.cost.id, due: slot.due, name: slot.cost.name, amount: slot.paid ?? slot.cost.amount,
                                              category: slot.cost.category, isPaid: slot.paid != nil, offersDay: far.contains([i, s]))
        }
        return .ask(StatementSuggestion.Question(isIncome: slots[first].cost.isIncome, options: options))
    }
}

/// Gleicht einen Auszug mit den vorhandenen Buchungen ab. Regel: Im Zweifel ohne Haken und mit Frage, nie still doppelt.
enum StatementMatcher {
    static func suggestions(_ rows: [StatementRow], entries: [Entry], fixed: [FixedCost], currency: String, monthStartDay: Int = 1,
                            calendar: Calendar = .current) -> [StatementSuggestion] {
        let sorted = rows.sorted { $0.date > $1.date }
        var seen: [String: Int] = [:]
        let keys = sorted.map { row -> String in
            let base = fingerprint(row, calendar: calendar)
            seen[base, default: 0] += 1
            return base + "#\(seen[base] ?? 1)"
        }
        let known = Set(entries.compactMap(\.bankKey))
        let inFile = Set(keys)
        var free = entries.filter { $0.bankKey == nil && $0.fixedID == nil }
        // Früher übernommene Zeilen, die in dieser Datei nicht wortgleich stehen (z. B. erst CSV, dann CAMT).
        var earlier = entries.compactMap(\.bankKey).filter { !inFile.contains($0) }.map(dayAndAmount)

        // Zuerst alles, was feststeht; der Rest wird mit Fixkosten und Gehalt verglichen.
        var matches = [StatementSuggestion.Match?](repeating: nil, count: sorted.count)
        for (i, row) in sorted.enumerated() {
            if !row.currency.isEmpty, row.currency.count == 3, row.currency != currency {
                matches[i] = .currency(row.currency)
            } else if known.contains(keys[i]) {
                matches[i] = .imported
            } else if let k = free.firstIndex(where: { isSame($0, row, calendar: calendar) }) {
                let e = free.remove(at: k)
                matches[i] = .booked(e.merchant.isEmpty ? e.category.title : e.merchant)
            }
        }
        for i in sorted.indices where matches[i] == nil {
            if let k = earlier.firstIndex(of: dayAndAmount(keys[i])) {
                earlier.remove(at: k)
                matches[i] = .maybe
            }
        }
        let open = sorted.indices.filter { matches[$0] == nil }
        let plan = FixedPlan(rows: open.map { sorted[$0] }, entries: entries, fixed: fixed, monthStartDay: monthStartDay, calendar: calendar)
        for (n, i) in open.enumerated() { matches[i] = plan.match(n) }
        // Gestern gekauft, erst heute getippt: Die Bank bucht dann vor dem getippten Tag.
        for i in open where matches[i] == .new {
            if let k = free.firstIndex(where: { isJustBefore($0, sorted[i], calendar: calendar) }) {
                free.remove(at: k)
                matches[i] = .maybe
            }
        }

        return sorted.indices.map { i in
            let row = sorted[i]
            let match = matches[i] ?? .new
            var category = Self.category(for: row, entries: entries)
            var on = false
            switch match {
            case .new: on = true
            case .fixed(let id, _, _):
                on = true
                category = fixed.first { $0.id == id }?.category ?? category
            case .imported, .booked, .currency, .maybe, .ask: break
            }
            return StatementSuggestion(id: keys[i], row: row, match: match, category: category, isOn: on)
        }
    }

    /// „2026-12-18|-23.4“ aus einem Fingerabdruck.
    private static func dayAndAmount(_ key: String) -> String {
        key.split(separator: "|", omittingEmptySubsequences: false).prefix(2).joined(separator: "|")
    }

    /// Tag, Betrag, Name und Zweck ohne Leerzeichen und Satzzeichen.
    static func fingerprint(_ row: StatementRow, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: row.date)
        let text = simple(row.name + row.purpose)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)|\(row.amount)|\(text.prefix(80))"
    }

    static func simple(_ text: String) -> String {
        String(text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased().filter { $0.isLetter || $0.isNumber })
    }

    /// Die Karte bucht am Tag des Einkaufs oder wenige Tage danach.
    private static func isSame(_ entry: Entry, _ row: StatementRow, calendar: Calendar) -> Bool {
        entry.signed == row.amount && (0...4).contains(daysLater(row, than: entry, calendar))
    }

    /// Ein oder zwei Tage davor: Dann war der getippte Tag vielleicht der falsche.
    private static func isJustBefore(_ entry: Entry, _ row: StatementRow, calendar: Calendar) -> Bool {
        entry.signed == row.amount && (-2 ... -1).contains(daysLater(row, than: entry, calendar))
    }

    private static func daysLater(_ row: StatementRow, than entry: Entry, _ calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: entry.date), to: calendar.startOfDay(for: row.date)).day ?? 99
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
