import Foundation
import Observation

// MARK: - Bordkarte lesen (auf dem iPhone, ohne Server)

/// Inhalt des Strichcodes einer Bordkarte (IATA-Standard „BCBP“, Resolution 792, Pflichtteil 60 Zeichen).
/// Der Strichcode wird mit der Kamera auf dem iPhone gelesen (VisionKit); nichts verlässt das Gerät.
struct BoardingPass: Equatable {
    var passengerName: String
    var bookingCode: String
    var from: String
    var to: String
    var carrier: String
    var flightNumber: String
    /// Tag im Jahr (1…366) laut Bordkarte.
    var dayOfYear: Int

    /// „LH 1172“.
    var flight: String { "\(carrier) \(flightNumber)" }

    /// Datum aus dem Tag im Jahr: das jüngste passende Datum, das nicht in der Zukunft liegt.
    func date(now: Date = .now, calendar: Calendar = .current) -> Date? {
        let year = calendar.component(.year, from: now)
        for y in [year, year - 1] {
            guard let jan1 = calendar.date(from: DateComponents(year: y, month: 1, day: 1)),
                  let d = calendar.date(byAdding: .day, value: dayOfYear - 1, to: jan1) else { continue }
            if d <= now, calendar.component(.year, from: d) == y { return d }
        }
        return nil
    }
}

enum BoardingPassParser {
    /// Liest den Pflichtteil des ersten Flugabschnitts. Gibt nil zurück, wenn es keine Bordkarte ist.
    static func parse(_ raw: String) -> BoardingPass? {
        let s = Array(raw)
        guard s.count >= 58, s[0] == "M", s[1].isNumber else { return nil }
        func field(_ start: Int, _ len: Int) -> String {
            String(s[start..<min(start + len, s.count)]).trimmingCharacters(in: .whitespaces)
        }
        let name = field(2, 20)
        let pnr = field(23, 7)
        let from = field(30, 3)
        let to = field(33, 3)
        let carrier = field(36, 3)
        let number = field(39, 5)
        guard from.count == 3, to.count == 3, from.allSatisfy(\.isLetter), to.allSatisfy(\.isLetter),
              let day = Int(field(44, 3)), (1...366).contains(day), !carrier.isEmpty else { return nil }
        // Führende Nullen weg, Buchstaben-Zusatz bleibt („0117A“ → „117A“).
        var flightNo = Substring(number)
        while flightNo.count > 1, flightNo.first == "0" { flightNo = flightNo.dropFirst() }
        return BoardingPass(passengerName: displayName(name), bookingCode: pnr, from: from.uppercased(), to: to.uppercased(),
                            carrier: carrier.uppercased(), flightNumber: String(flightNo), dayOfYear: day)
    }

    /// „MUSTERMANN/ERIKA MS“ → „Erika Mustermann“.
    static func displayName(_ raw: String) -> String {
        let parts = raw.split(separator: "/", maxSplits: 1).map { String($0) }
        func cap(_ w: String) -> String { w.lowercased().split(separator: " ").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ") }
        guard parts.count == 2 else { return cap(raw) }
        var given = parts[1]
        for title in [" MR", " MRS", " MS", " MSTR", " MISS", " DR"] where given.hasSuffix(title) {
            given = String(given.dropLast(title.count))
        }
        return "\(cap(given)) \(cap(parts[0]))".trimmingCharacters(in: .whitespaces)
    }
}

/// Fluggesellschaften mit Betriebsgenehmigung in der EU, Island, Norwegen oder der Schweiz (Art. 3 Abs. 1 b VO 261/2004).
/// Annahme: Liste der häufigsten Gesellschaften; unbekannte gelten als „nicht EU“ (dann zählt nur der Abflug in der EU).
enum Carriers {
    static let euCodes: Set<String> = [
        "LH", "EW", "4U", "OS", "LX", "SN", "DE", "X3", "EN", "AF", "KL", "HV", "TO", "IB", "I2", "VY", "UX", "NT", "AZ",
        "SK", "DY", "D8", "AY", "TP", "S4", "EI", "FR", "RK", "LO", "OK", "W6", "W4", "BT", "A3", "OA", "JU", "OU", "RO",
        "FB", "LG", "EC", "EJU", "WK", "2L", "FI", "HG", "4Y", "V7"
    ]

    /// EU-Gesellschaft? Nimmt den Code („LH“) oder den eingetippten Namen („Lufthansa“, „easyJet Europe“).
    static func isEU(_ code: String) -> Bool { euCodes.contains(self.code(for: code)) }

    /// Code zu Code oder bekanntem Namen (Groß-/Kleinschreibung egal); sonst der Text in Großbuchstaben.
    static func code(for raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        if let hit = names.first(where: { $0.value.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            // Bei mehreren Codes mit gleichem Namen (z. B. easyJet) den EU-Code bevorzugen.
            let all = names.filter { $0.value.caseInsensitiveCompare(trimmed) == .orderedSame }.map(\.key)
            return all.first(where: { euCodes.contains($0) }) ?? hit.key
        }
        return trimmed.uppercased()
    }

    /// Namen der häufigsten Gesellschaften (für Anschreiben und Liste); sonst bleibt der Code stehen.
    static let names: [String: String] = [
        "LH": "Lufthansa", "EW": "Eurowings", "4U": "Germanwings", "OS": "Austrian Airlines", "LX": "Swiss", "SN": "Brussels Airlines",
        "DE": "Condor", "X3": "TUIfly", "AF": "Air France", "KL": "KLM", "IB": "Iberia", "VY": "Vueling", "AZ": "ITA Airways",
        "SK": "SAS", "DY": "Norwegian", "AY": "Finnair", "TP": "TAP Air Portugal", "EI": "Aer Lingus", "FR": "Ryanair",
        "LO": "LOT", "W6": "Wizz Air", "A3": "Aegean", "U2": "easyJet", "EC": "easyJet Europe", "BA": "British Airways",
        "TK": "Turkish Airlines", "EK": "Emirates", "UA": "United", "DL": "Delta", "AA": "American Airlines", "PC": "Pegasus"
    ]

    /// Name zum Code; unbekannte kurze Codes groß, eingetippte Namen („Lufthansa“) unverändert.
    static func name(_ code: String) -> String {
        let raw = code.trimmingCharacters(in: .whitespaces)
        if let known = names[raw.uppercased()] { return known }
        return raw.count <= 3 ? raw.uppercased() : raw
    }

    /// „Lufthansa LH 1172“ bei bekanntem Code, sonst nur einmal der Name/Code („Condor 2024“, nicht „CONDOR Condor 2024“).
    static func flightLabel(_ carrier: String, _ number: String) -> String {
        let raw = carrier.trimmingCharacters(in: .whitespaces)
        let parts: [String]
        if let known = names[raw.uppercased()] { parts = [known, raw.uppercased(), number] } else { parts = [name(raw), number] }
        return parts.filter { !$0.isEmpty }.joined(separator: " ")
    }
}

// MARK: - Prüfung zusammensetzen

/// Eingaben des Bildschirms „Prüfen“ in einer Form, die sich prüfen und testen lässt.
struct CheckInput: Equatable {
    var mode: TransportMode = .flight
    var carrier = ""
    var flightNumber = ""
    var from = ""
    var to = ""
    var date: Date = .now
    var disruption: Disruption = .delay
    var delayMinutes = 0
    var noticeDays: Int?
    var cause: Cause = .unknown
    var ticketPrice: Double = 0
    var distanceKm: Double = 0
    var choiceOffered = false
    /// Nur wenn ein Flughafen nicht in der Liste steht: Angabe des Nutzers (Annahme: EU).
    var departsEU = true
    var arrivesEU = true
    var passengerName = ""
    var bookingCode = ""

    /// Flug: Entfernung aus den Flughäfen (Großkreis), sonst Angabe des Nutzers.
    var flightDistance: Double? {
        guard let a = Airports.find(from), let b = Airports.find(to) else { return distanceKm > 0 ? distanceKm : nil }
        return Airports.distanceKm(a, b)
    }

    func assess() -> Assessment? {
        switch mode {
        case .flight:
            guard let km = flightDistance else { return nil }
            let a = Airports.find(from), b = Airports.find(to)
            return FlightRules.assess(FlightCase(
                distanceKm: km,
                departsInScope: a?.inScope ?? departsEU,
                arrivesInScope: b?.inScope ?? arrivesEU,
                carrierInScope: Carriers.isEU(carrier),
                disruption: disruption,
                arrivalDelayMinutes: delayMinutes,
                noticeDays: disruption == .cancellation ? noticeDays : nil,
                cause: cause))
        case .rail:
            guard ticketPrice > 0 else { return nil }
            return RailRules.assess(RailCase(ticketPrice: ticketPrice, arrivalDelayMinutes: delayMinutes,
                                             forceMajeure: cause == .extraordinary))
        case .bus:
            guard ticketPrice > 0 else { return nil }
            return BusRules.assess(BusCase(ticketPrice: ticketPrice, distanceKm: distanceKm, departureDelayMinutes: delayMinutes,
                                           cancelled: disruption == .cancellation, choiceOffered: choiceOffered))
        }
    }

    /// Neue Akte aus Eingabe und Ergebnis.
    func makeCase(_ a: Assessment) -> CaseFile {
        let kind: CaseKind = mode == .flight ? .flight : mode == .rail ? .rail : .bus
        let party = mode == .flight ? Carriers.name(carrier) : carrier
        let code = carrier.trimmingCharacters(in: .whitespaces)
        let ref = mode == .flight ? (code.count <= 3 ? "\(code.uppercased()) \(flightNumber)" : flightNumber).trimmingCharacters(in: .whitespaces) : flightNumber
        let c = CaseFile(kind: kind, counterparty: party, reference: ref)
        c.origin = from.uppercased()
        c.destination = to.uppercased()
        c.travelDate = date
        c.passengerName = passengerName
        c.bookingCode = bookingCode
        c.amountLow = a.low
        c.amountHigh = a.high
        c.reasonKeys = a.reasonKeys
        c.sourceKey = a.sourceKey
        return c
    }

    mutating func apply(_ pass: BoardingPass, now: Date = .now) {
        mode = .flight
        carrier = pass.carrier
        flightNumber = pass.flightNumber
        from = pass.from
        to = pass.to
        passengerName = pass.passengerName
        bookingCode = pass.bookingCode
        if let d = pass.date(now: now) { date = d }
    }
}

// MARK: - Verbandsverfahren (Katalog)

/// Ein Eintrag aus Resources/verfahren.json. Nur Angaben mit Quelle; `verified == false` heißt: vor der Anmeldung im
/// Verbandsklageregister des Bundesamts für Justiz prüfen (Hürde „Katalog-Quelle“).
struct Proceeding: Codable, Identifiable, Equatable {
    enum Kind: String, Codable, CaseIterable { case data, energy, telecom, finance, travel, consumer }

    /// Übersetzte Texte je Sprache (Deutsch steht in `title`/`affected`).
    struct Texts: Codable, Equatable {
        let title: String?
        let affected: String?
    }

    let id: String
    let kind: Kind
    let title: String
    let plaintiff: String
    let defendant: String
    /// Wer betroffen sein kann (ein Satz, Deutsch; Übersetzungen in `i18n`).
    let affected: String
    let court: String?
    let source: URL
    let verified: Bool
    /// Ob ein Betrag erstritten werden soll (Abhilfeklage) oder nur festgestellt wird (Musterfeststellungsklage).
    let remedy: Bool
    /// Land des Verfahrens (ISO 3166, z. B. "DE"); fehlt = "DE" (ältere Katalog-Fassung).
    let country: String?
    let caseNumber: String?
    /// Stand der Anmeldung im Register laut Quelle: open | soon | closed | unknown.
    let registration: Registration?
    /// Datum, an dem die Angaben zuletzt mit der Quelle verglichen wurden (JJJJ-MM-TT).
    let asOf: String?
    /// Seit wann die Anmeldung laut Quelle offen ist (JJJJ-MM-TT), falls bekannt.
    let openSince: String?
    /// Verbandsklageregister (Bundesamt für Justiz), in dem man sich anmeldet.
    let register: URL?
    let i18n: [String: Texts]?

    enum Registration: String, Codable { case open, soon, closed, unknown }

    var countryCode: String { (country ?? "DE").uppercased() }
    var registrationState: Registration { registration ?? .unknown }
    var registerLink: URL { register ?? ProceedingCatalog.registerURL }

    /// Titel und Betroffene in der gewählten App-Sprache (sonst Deutsch).
    func localTitle(_ lang: String = AppLang.current) -> String {
        lang == "de" ? title : (i18n?[lang]?.title ?? title)
    }

    func localAffected(_ lang: String = AppLang.current) -> String {
        lang == "de" ? affected : (i18n?[lang]?.affected ?? affected)
    }
}

/// Die Liste der Verfahren als Datei: Stand (`updated`) und Einträge. Ältere Fassung: nur die Liste.
struct ProceedingSnapshot: Equatable {
    var updated: Date?
    var proceedings: [Proceeding]
}

enum ProceedingCatalog {
    static let registerURL = URL(string: "https://www.bundesjustizamt.de/DE/Themen/Buergerdienste/Verbandsklageregister/Verbandsklageregister_node.html")!
    /// Öffentliche Datei ohne Nutzerdaten; die App lädt sie nur herunter (GET ohne Zusatzangaben), gesendet wird nichts.
    /// WICHTIG für alle, die verfahren.json auf hebc7k ändern: `updated` auf das Tagesdatum erhöhen. Die App übernimmt nur
    /// einen strikt neueren Stand; eine geänderte Datei mit gleichem `updated` wird nicht geladen.
    static let remoteURL = URL(string: "https://raw.githubusercontent.com/nielspiter/Neue-App/claude/project-thread-hebc7k/Apps/Restitu/Resources/verfahren.json")!
    /// Ab so vielen Tagen gilt der Stand als alt und wird deutlich gezeigt.
    static let staleDays = 30

    /// Ein Eintrag, der sich nicht lesen lässt (unbekannte Art, unbekannter Stand, kaputte Quelle), wird übersprungen –
    /// nicht die ganze Datei verworfen.
    private struct Lossy: Decodable {
        let value: Proceeding?
        init(from decoder: Decoder) throws { value = try? Proceeding(from: decoder) }
    }

    private struct FileForm: Decodable {
        let updated: String?
        let proceedings: [Lossy]
    }

    /// Nur Einträge mit https-Quelle und eindeutiger Kennung.
    private static func usable(_ list: [Lossy]) -> [Proceeding] {
        var seen = Set<String>()
        // Doppelte Kennungen: nur der erste Eintrag zählt.
        return list.compactMap(\.value).filter { $0.source.scheme == "https" && !$0.id.isEmpty && seen.insert($0.id).inserted }
    }

    static func load(bundle: Bundle = .main) -> [Proceeding] {
        loadSnapshot(bundle: bundle)?.proceedings ?? []
    }

    static func loadSnapshot(bundle: Bundle = .main) -> ProceedingSnapshot? {
        guard let url = bundle.url(forResource: "verfahren", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return snapshot(data)
    }

    static func decode(_ data: Data) -> [Proceeding] {
        snapshot(data)?.proceedings ?? []
    }

    /// Liest beide Formen (Objekt mit `updated` + `proceedings` oder nur die Liste). Leere oder kaputte Dateien: nil.
    static func snapshot(_ data: Data) -> ProceedingSnapshot? {
        let decoder = JSONDecoder()
        if let file = try? decoder.decode(FileForm.self, from: data) {
            let list = usable(file.proceedings)
            guard !list.isEmpty else { return nil }
            let updated = file.updated.flatMap(day) ?? list.compactMap { $0.asOf.flatMap(day) }.max()
            return ProceedingSnapshot(updated: updated, proceedings: list)
        }
        if let raw = try? decoder.decode([Lossy].self, from: data) {
            let list = usable(raw)
            guard !list.isEmpty else { return nil }
            return ProceedingSnapshot(updated: list.compactMap { $0.asOf.flatMap(day) }.max(), proceedings: list)
        }
        return nil
    }

    /// „2026-12-21“ → Datum (Mittag UTC, damit es in jeder Zeitzone derselbe Tag bleibt).
    static func day(_ text: String) -> Date? {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: text).map { $0.addingTimeInterval(12 * 3600) }
    }

    /// Der neuere von zwei Ständen (gleich alt: der erste).
    static func newer(_ a: ProceedingSnapshot?, _ b: ProceedingSnapshot?) -> ProceedingSnapshot? {
        guard let a else { return b }
        guard let b else { return a }
        return (b.updated ?? .distantPast) > (a.updated ?? .distantPast) ? b : a
    }

    /// Stand älter als 30 Tage (oder unbekannt)?
    static func isStale(_ updated: Date?, now: Date = .now) -> Bool {
        guard let updated else { return true }
        return now.timeIntervalSince(updated) > Double(staleDays) * 86_400
    }

    /// Länder im Katalog, sortiert (für den Land-Filter).
    static func countries(_ list: [Proceeding]) -> [String] {
        Array(Set(list.map(\.countryCode))).sorted()
    }

    /// Filter nach Land (nil = alle) und Sortierung: offene Anmeldung zuerst, geschlossene zuletzt.
    static func filtered(_ list: [Proceeding], country: String?) -> [Proceeding] {
        let order: [Proceeding.Registration: Int] = [.open: 0, .soon: 1, .unknown: 2, .closed: 3]
        return list.filter { country == nil || $0.countryCode == country }
            .enumerated()
            .sorted { (order[$0.element.registrationState]!, $0.offset) < (order[$1.element.registrationState]!, $1.offset) }
            .map(\.element)
    }

    /// Nach Art gruppiert, Reihenfolge wie `Proceeding.Kind.allCases`.
    static func grouped(_ list: [Proceeding]) -> [(Proceeding.Kind, [Proceeding])] {
        Proceeding.Kind.allCases.compactMap { k in
            let items = list.filter { $0.kind == k }
            return items.isEmpty ? nil : (k, items)
        }
    }
}

/// Hält die Liste der Verfahren: mitgeliefert, zuletzt geladen (Zwischenspeicher auf dem iPhone) oder frisch aus dem Netz –
/// es gilt der neueste Stand. Ohne Netz bleibt die mitgelieferte bzw. zuletzt geladene Liste.
@MainActor
@Observable
final class CatalogStore {
    static let shared = CatalogStore()

    private(set) var proceedings: [Proceeding] = []
    private(set) var updated: Date?
    private(set) var isLoading = false
    private var didRefresh = false
    private let cacheURL: URL?

    init(bundle: Bundle = .main, cacheURL: URL? = CatalogStore.defaultCacheURL) {
        self.cacheURL = cacheURL
        let cached = cacheURL.flatMap { try? Data(contentsOf: $0) }.flatMap(ProceedingCatalog.snapshot)
        if let best = ProceedingCatalog.newer(ProceedingCatalog.loadSnapshot(bundle: bundle), cached) { apply(best) }
    }

    nonisolated static var defaultCacheURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("verfahren.json")
    }

    var isStale: Bool { ProceedingCatalog.isStale(updated) }

    func proceeding(id: String) -> Proceeding? { proceedings.first { $0.id == id } }

    /// Einmal je App-Start nachladen.
    func refreshIfNeeded() async {
        guard !didRefresh else { return }
        didRefresh = true
        await refresh()
    }

    /// Lädt die öffentliche Datei (kein Konto, keine Kennung, keine Cookies). Nur ein neuerer Stand ersetzt den alten.
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        config.httpCookieAcceptPolicy = .never
        config.timeoutIntervalForRequest = 15
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: ProceedingCatalog.remoteURL, cachePolicy: .reloadIgnoringLocalCacheData)
        request.httpMethod = "GET"
        guard let result = try? await session.data(for: request) else { return }
        let (data, response) = result
        guard (response as? HTTPURLResponse)?.statusCode == 200, data.count < 1_000_000,
              let fresh = ProceedingCatalog.snapshot(data) else { return }
        let current = ProceedingSnapshot(updated: updated, proceedings: proceedings)
        guard ProceedingCatalog.newer(current, fresh) == fresh, fresh != current else { return }
        apply(fresh)
        if let cacheURL {
            try? FileManager.default.createDirectory(at: cacheURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? data.write(to: cacheURL, options: .atomic)
        }
    }

    private func apply(_ snapshot: ProceedingSnapshot) {
        proceedings = snapshot.proceedings
        updated = snapshot.updated
    }
}

// MARK: - Anmeldung im Verbandsklageregister

/// Angaben, die man bei der Anmeldung im Register des Bundesamts für Justiz eintippt (§ 46 VDuG): zum Kopieren.
/// Kein Brief an die Gegenseite, keine Zahlfrist, kein Konto – die Anmeldung geht nur über das Register.
enum RegistrationFields {
    static func fields(_ c: CaseFile, _ p: Proceeding?) -> [LetterBuilder.Field] {
        var out = [
            LetterBuilder.Field(label: T("reg.f.name"), value: c.passengerName),
            LetterBuilder.Field(label: T("reg.f.address"), value: c.address),
            LetterBuilder.Field(label: T("reg.f.customer"), value: c.customerNumber),
            LetterBuilder.Field(label: T("reg.f.defendant"), value: p?.defendant ?? c.counterparty)
        ]
        if let court = p?.court { out.append(LetterBuilder.Field(label: T("reg.f.court"), value: court)) }
        if let number = p?.caseNumber { out.append(LetterBuilder.Field(label: T("reg.f.casenumber"), value: number)) }
        out.append(LetterBuilder.Field(label: T("reg.f.subject"), value: p?.localTitle() ?? c.reference))
        return out
    }

    /// Alle Angaben als Text zum Kopieren (leere Felder als „noch eintragen“).
    static func text(_ c: CaseFile, _ p: Proceeding?) -> String {
        let head = T("letter.subject.proceeding", p?.defendant ?? c.counterparty)
        return ([head] + lines(fields(c, p))).joined(separator: "\n")
    }

    /// „Bezeichnung: Wert“ je Feld; leere Felder als „noch eintragen“.
    static func lines(_ fields: [LetterBuilder.Field]) -> [String] {
        fields.map { f in
            let value = f.value.isEmpty ? T("reg.f.empty") : f.value
            return "\(f.label): \(value)"
        }
    }

    /// Satz zum Stand der Anmeldung.
    static func stepText(_ c: CaseFile) -> String {
        switch c.stage {
        case .draft: return T("reg.step.draft")
        case .registered, .waitingFirst, .waitingSecond, .conciliation:
            let day = (c.registeredAt ?? c.sentAt ?? c.createdAt).formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
            return T("reg.step.registered", day)
        case .paid: return T("case.step.paid", c.paidAmount.money())
        case .rejected: return T("reg.step.ended")
        }
    }

    static func actionTitle(_ a: CaseAction) -> String {
        switch a {
        case .letter: return T("case.letter")
        case .markSent: return T("case.markSent")
        case .remind: return T("deadlines.remind")
        case .markReminded: return T("case.markReminded")
        case .paid: return T("deadlines.paid")
        case .rejected: return T("case.rejected")
        case .conciliation: return T("case.conciliation")
        case .conciliationLink: return T("case.soep")
        case .openRegister: return T("reg.open")
        case .markRegistered: return T("reg.markRegistered")
        case .proceedingEnded: return T("reg.ended")
        }
    }

    /// Alles, was der Bildschirm einer Verbandsklage-Akte zeigen kann (für den Test „kein Zahlungstext“).
    static func screenTexts(_ c: CaseFile, _ p: Proceeding?) -> [String] {
        var out = fields(c, p).flatMap { [$0.label, $0.value] }
        out += [text(c, p), stepText(c), LetterBuilder.full(c)]
        out += CaseFlow.actions(c).map(actionTitle)
        out += ["reg.title", "reg.hint", "reg.copy", "reg.copied", "reg.copyAll", "reg.unknown", "reg.f.empty", "stage.registered",
                "stage.draft.proceeding"].map { T($0) }
        if let p { out += [p.localTitle(), p.localAffected()] }
        return out
    }
}

// MARK: - Anschreiben

/// Das eigene Anschreiben an die Gegenseite (statt Inkasso-Portal, keine Provision). Text in der gewählten App-Sprache.
enum LetterBuilder {
    struct Field: Equatable {
        let label: String
        let value: String
    }

    /// Felder, die im Brief unterstrichen erscheinen und vor dem Absenden geprüft werden sollen.
    static func fields(_ c: CaseFile) -> [Field] {
        var out: [Field] = []
        if !c.reference.isEmpty { out.append(Field(label: T("letter.f.reference"), value: c.reference)) }
        if let d = c.travelDate { out.append(Field(label: T("letter.f.date"), value: d.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)))) }
        if !c.origin.isEmpty { out.append(Field(label: T("letter.f.route"), value: "\(c.origin) → \(c.destination)")) }
        if !c.bookingCode.isEmpty { out.append(Field(label: T("letter.f.booking"), value: c.bookingCode)) }
        if c.claimAmount > 0 { out.append(Field(label: T("letter.f.amount"), value: c.claimAmount.money())) }
        return out
    }

    static func subject(_ c: CaseFile) -> String {
        switch c.kind {
        case .flight: return T("letter.subject.flight", c.reference)
        case .rail, .bus: return T("letter.subject.ground", c.reference.isEmpty ? c.counterparty : c.reference)
        case .proceeding: return T("letter.subject.proceeding", c.counterparty)
        }
    }

    static func body(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> String {
        // Verbandsklage: kein Brief an die Gegenseite, nur die Angaben für das Register (ohne Frist und Konto).
        if c.kind == .proceeding {
            return RegistrationFields.lines(RegistrationFields.fields(c, nil)).joined(separator: "\n")
        }
        let deadline = Calendar.current.date(byAdding: .day, value: reminder ? Deadlines.secondDays : Deadlines.firstDays, to: now) ?? now
        let dl = deadline.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        var lines: [String] = []
        lines.append(T("letter.greeting"))
        if reminder, let sent = c.sentAt {
            lines.append(T("letter.reminder.intro", sent.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))))
        }
        let date = c.travelDate?.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)) ?? "–"
        switch c.kind {
        case .flight:
            lines.append(T("letter.flight.facts", c.reference, date, c.origin, c.destination) + " " + T(flightWhatKey(c)))
            lines.append(T("letter.flight.claim", c.claimAmount.money(), T(c.sourceKey.isEmpty ? "src.eu261" : c.sourceKey)))
        case .rail, .bus:
            lines.append(T("letter.ground.facts", c.reference.isEmpty ? c.counterparty : c.reference, date))
            lines.append(T("letter.ground.claim", c.claimAmount.money(), T(c.sourceKey.isEmpty ? "src.rail2021" : c.sourceKey)))
        case .proceeding:
            break
        }
        lines.append(T("letter.deadline", dl))
        lines.append(T("letter.bank"))
        lines.append(T("letter.closing"))
        lines.append(c.passengerName.isEmpty ? T("letter.name.placeholder") : c.passengerName)
        return lines.joined(separator: "\n\n")
    }

    /// Was passiert ist, aus den Gründen der Prüfung (keine Sammelformel „verspätet bzw. ausgefallen“).
    static func flightWhatKey(_ c: CaseFile) -> String {
        if c.reasonKeys.contains("why.flight.denied") { return "letter.flight.what.denied" }
        if c.reasonKeys.contains(where: { $0.hasPrefix("why.flight.cancel") || $0 == "why.flight.notice14" }) { return "letter.flight.what.cancel" }
        return "letter.flight.what.delay"
    }

    static func full(_ c: CaseFile, reminder: Bool = false, now: Date = .now) -> String {
        subject(c) + "\n\n" + body(c, reminder: reminder, now: now)
    }
}
