import Foundation
import Observation

/// „Antworten“: alle Antworten als eine JSON-Datei in Application Support, nur auf diesem iPhone.
/// Kein Konto, kein Server, keine Fotos.
@Observable
final class NoteStore {
    private(set) var notes: [Zettel] = []
    /// Die zuletzt einzeln gelöschte Antwort, solange „Rückgängig“ angeboten wird. Nur im Arbeitsspeicher.
    private(set) var lastDeleted: Zettel? = nil
    /// Der letzte Stand ließ sich nicht sichern (z. B. Speicher voll). Die Ansicht sagt es, statt still zu verlieren.
    private(set) var saveFailed = false
    /// „Löschen“ ging nicht, die Antworten liegen noch auf dem iPhone. Die Ansicht sagt es.
    private(set) var deleteFailed = false
    /// Beschädigter Stand, dessen Kopie noch nicht geschrieben ist. Bis dahin wird die Datei nicht überschrieben.
    @ObservationIgnored private var damagedData: Data?
    /// Die Datei ist da, war beim Start aber nicht lesbar (iPhone noch gesperrt). Bis sie gelesen ist, wird nichts überschrieben.
    @ObservationIgnored private var isUnread = false
    private let fileURL: URL
    /// Beschädigte Datei, zur Seite gelegt statt überschrieben.
    private let damagedURL: URL

    /// `directory`: Ordner für die Datei (Tests geben einen eigenen Ordner an).
    init(directory: URL? = nil) {
        let base = directory
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let folder = base.appendingPathComponent("Nachgefragt", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("zettel.json")
        damagedURL = folder.appendingPathComponent("zettel-beschaedigt.json")
        load()
    }

    /// Nach dem Entsperren oder bei der Rückkehr in die App: nachholen, was beim Start nicht lesbar war.
    func reloadIfNeeded() {
        guard isUnread else { return }
        let added = notes
        load()
        guard !isUnread, !added.isEmpty else { return }
        let known = Set(notes.map(\.id))
        notes += added.filter { !known.contains($0.id) }
        sortAndSave()
    }

    /// Neuester Zettel einer Art (für „Zuletzt gefragt“).
    func latest(_ mode: AskMode? = nil) -> Zettel? {
        notes.first { mode == nil || $0.mode == mode }
    }

    /// Schon geprüfte Fassungen, damit Listen nicht bei jedem Neuzeichnen prüfen.
    @ObservationIgnored private var checked: [UUID: (from: Zettel, to: Zettel)] = [:]

    /// So wird eine Antwort gezeigt: mit den festen Regeln der App (`Zettel.guarded`). Gespeichert bleibt das Original.
    func shown(_ zettel: Zettel) -> Zettel {
        if let known = checked[zettel.id], known.from == zettel { return known.to }
        let result = zettel.guarded()
        checked[zettel.id] = (zettel, result)
        return result
    }

    /// Suche in „Antworten“: gesucht wird in dem, was die Liste zeigt (mit den festen Regeln), nicht im Original der KI.
    func matching(_ search: String, onlyChecks: Bool) -> [Zettel] {
        notes.map { shown($0) }.matching(search, onlyChecks: onlyChecks)
    }

    func note(id: UUID) -> Zettel? {
        notes.first { $0.id == id }
    }

    func add(_ zettel: Zettel) {
        notes.removeAll { $0.id == zettel.id }
        notes.insert(zettel, at: 0)
        sortAndSave()
    }

    /// Ersetzt den Inhalt eines Zettels (z. B. nach „Nochmal einfacher“). Datum, Frage und die Fassung davor bleiben.
    func replaceNote(id: UUID, with note: HelperNote) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].previous = notes[index].note
        notes[index].note = note
        save()
    }

    /// Zurück zur Fassung davor; noch einmal getippt, kommt die neue wieder.
    func swapWithPrevious(id: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == id }), let previous = notes[index].previous else { return }
        notes[index].previous = notes[index].note
        notes[index].note = previous
        save()
    }

    /// Löschen ohne Nachfrage; `undoDelete` holt die Antwort an ihren alten Platz zurück.
    func delete(id: UUID) {
        guard let zettel = note(id: id) else { return }
        lastDeleted = zettel
        notes.removeAll { $0.id == id }
        save()
    }

    /// „Rückgängig“: dieselbe Antwort mit Datum und früherer Fassung; die Liste ist nach Datum sortiert.
    func undoDelete() {
        guard let zettel = lastDeleted else { return }
        lastDeleted = nil
        add(zettel)
    }

    /// An anderer Stelle weitergemacht: Das Angebot hat ausgedient.
    func dropUndo() {
        lastDeleted = nil
    }

    func deleteAll() {
        notes.removeAll()
        checked.removeAll()
        lastDeleted = nil
        isUnread = false
        damagedData = nil
        saveFailed = false
        deleteFailed = false
        for url in [fileURL, damagedURL] where FileManager.default.fileExists(atPath: url.path) {
            do { try FileManager.default.removeItem(at: url) } catch { deleteFailed = true }
        }
        // Nicht gelöscht: Dann steht auch alles wieder da, statt leer auszusehen.
        if deleteFailed { load() }
    }

    private func sortAndSave() {
        notes.sort { $0.date > $1.date }
        save()
    }

    private func save() {
        if isUnread {
            reloadIfNeeded()
            // Immer noch nicht lesbar: nichts überschreiben, der Nutzer bekommt den Hinweis.
            guard !isUnread else { saveFailed = true; return }
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            // Erst die Kopie des beschädigten Stands, dann das Neue.
            if let damagedData { try damagedData.write(to: damagedURL, options: [.atomic, .completeFileProtection]) }
            damagedData = nil
            try encoder.encode(notes).write(to: fileURL, options: [.atomic, .completeFileProtection])
            saveFailed = false
        } catch {
            saveFailed = true
        }
    }

    private func load() {
        isUnread = false
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        guard let data = try? Data(contentsOf: fileURL) else {
            isUnread = true
            return
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let entries = try? decoder.decode([ReadableEntry].self, from: data)
        let readable = entries?.compactMap(\.zettel) ?? []
        if entries == nil || readable.count < (entries?.count ?? 0) {
            // Etwas ist beschädigt: Original aufheben und mit allem weitermachen, was lesbar ist.
            do {
                try data.write(to: damagedURL, options: [.atomic, .completeFileProtection])
            } catch {
                damagedData = data
            }
        }
        notes = readable.sorted { $0.date > $1.date }
    }
}

/// Ein Eintrag der Datei; ein beschädigter Zettel reißt die anderen nicht mit.
private struct ReadableEntry: Decodable {
    let zettel: Zettel?
    init(from decoder: Decoder) throws { zettel = try? Zettel(from: decoder) }
}

/// Fragen pro Tag: ohne Abo 3 gratis, mit Abo eine faire Tagesgrenze (Bauhandbuch Schritt 4: kein Minus beim Vielnutzer).
/// Gezählt wird nur eine gelungene Antwort (nicht bei Notfall oder Krise, nicht bei einer schon gespeicherten, nicht bei der Prüfung ohne KI), auch „Nochmal einfacher“ und „Ausführlicher“ (jede kostet einen KI-Aufruf).
struct DailyAllowance {
    static let freePerDay = 3
    /// Annahme bis zur Kostenmessung des Rezepts `askhelper` (siehe APP.md).
    static let premiumPerDay = 40

    let defaults: UserDefaults
    let calendar: Calendar

    static let dayKey = "allowance.day"
    static let countKey = "allowance.count"

    /// `autoupdatingCurrent`: folgt auf Reisen der neuen Zeitzone, ohne dass die App neu startet.
    init(defaults: UserDefaults = .standard, calendar: Calendar = .autoupdatingCurrent) {
        self.defaults = defaults
        self.calendar = calendar
    }

    func limit(premium: Bool) -> Int { premium ? Self.premiumPerDay : Self.freePerDay }

    func used(on date: Date = .now) -> Int {
        guard defaults.string(forKey: Self.dayKey) == dayString(date) else { return 0 }
        return defaults.integer(forKey: Self.countKey)
    }

    func left(premium: Bool, on date: Date = .now) -> Int {
        max(0, limit(premium: premium) - used(on: date))
    }

    func canAsk(premium: Bool, on date: Date = .now) -> Bool {
        left(premium: premium, on: date) > 0
    }

    func record(on date: Date = .now) {
        let today = dayString(date)
        let count = defaults.string(forKey: Self.dayKey) == today ? defaults.integer(forKey: Self.countKey) : 0
        defaults.set(today, forKey: Self.dayKey)
        defaults.set(count + 1, forKey: Self.countKey)
    }

    func reset() {
        defaults.removeObject(forKey: Self.dayKey)
        defaults.removeObject(forKey: Self.countKey)
    }

    private func dayString(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}

/// Einstellungen der App (nur auf diesem iPhone). Schlüssel für `@AppStorage`.
enum Prefs {
    static let readAloud = "prefs.readAloud"
    static let rate = "prefs.rate"
    static let textSize = "prefs.textSize"
    static let trustedName = "prefs.trustedName"
    static let trustedPhone = "prefs.trustedPhone"
    static let askDraft = "draft.ask"
    static let scamDraft = "draft.scam"
    static let scamDraftIsCall = "draft.scam.isCall"

    static var all: [String] { [readAloud, rate, textSize, trustedName, trustedPhone, askDraft, scamDraft, scamDraftIsCall, LookVariant.storageKey] }

    static func removeAll(defaults: UserDefaults = .standard) {
        all.forEach { defaults.removeObject(forKey: $0) }
    }
}

/// Vorlese-Tempo.
enum ReadingRate: String, CaseIterable, Identifiable {
    case slow, normal, fast
    var id: String { rawValue }
    var title: String { T("rate.\(rawValue)") }
    /// Faktor auf die normale Sprechgeschwindigkeit des iPhones.
    var factor: Float {
        switch self {
        case .slow: return 0.85
        case .normal: return 1.0
        case .fast: return 1.15
        }
    }

    /// Nächstlangsameres Tempo (`nil` = schon am langsamsten). Für „Langsamer“ im Profil.
    var slower: ReadingRate? {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self), index > all.startIndex else { return nil }
        return all[all.index(before: index)]
    }

    /// Nächstschnelleres Tempo (`nil` = schon am schnellsten). Für „Schneller“ im Profil.
    var faster: ReadingRate? {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self), all.index(after: index) < all.endIndex else { return nil }
        return all[all.index(after: index)]
    }
}

/// Grundgröße der Schrift. Ab Werk groß (SOLL.md: größte Schrift ab Werk).
enum TextSize: String, CaseIterable, Identifiable {
    case system, large, larger, largest
    var id: String { rawValue }
    var title: String { T("size.\(rawValue)") }
    /// `nil` = wie im iPhone eingestellt.
    var dynamicType: DynamicTypeSizeChoice? {
        switch self {
        case .system: return nil
        case .large: return .xxxLarge
        case .larger: return .accessibility1
        case .largest: return .accessibility3
        }
    }

    /// Reihenfolge für „Kleiner“ / „Größer“ im Profil: wie das iPhone, groß, sehr groß, am größten.
    static let ladder: [TextSize] = [.system, .large, .larger, .largest]

    var smaller: TextSize? {
        guard let index = Self.ladder.firstIndex(of: self), index > 0 else { return nil }
        return Self.ladder[index - 1]
    }

    var larger: TextSize? {
        guard let index = Self.ladder.firstIndex(of: self), index + 1 < Self.ladder.count else { return nil }
        return Self.ladder[index + 1]
    }
}

/// Eigene Aufzählung, damit diese Datei ohne SwiftUI testbar bleibt.
enum DynamicTypeSizeChoice {
    case xxxLarge, accessibility1, accessibility3
}

/// Vertrauensperson (Name und Telefon), nur auf diesem iPhone.
struct TrustedPerson: Equatable {
    var name: String
    var phone: String

    /// Ab drei Ziffern gilt die Nummer als eingetragen.
    var isSet: Bool { digits.filter { $0 != "+" }.count >= 3 }

    /// Nur Ziffern und ein führendes Plus, für `sms:` und `tel:`. Bei „+49 (0) 171 …“ fällt die eingeklammerte Null weg,
    /// sonst wäre die Nummer falsch.
    var digits: String {
        let trimmed = phone.trimmingCharacters(in: .whitespaces)
        let isInternational = trimmed.hasPrefix("+") || trimmed.hasPrefix("00")
        let cleaned = isInternational ? trimmed.replacingOccurrences(of: "(0)", with: "") : trimmed
        let plus = trimmed.hasPrefix("+") ? "+" : ""
        return plus + cleaned.filter { $0.isASCII && $0.isNumber }
    }

    var displayName: String {
        let clean = name.trimmingCharacters(in: .whitespaces)
        return clean.isEmpty ? T("trusted.fallbackName") : clean
    }

    /// Nachricht an die Vertrauensperson öffnen (Nachrichten-App, nichts über einen Server).
    func messageURL(body: String) -> URL? {
        guard isSet else { return nil }
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&+=?")
        let encoded = body.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        return URL(string: "sms:\(digits)&body=\(encoded)")
    }

    var callURL: URL? {
        guard isSet else { return nil }
        return URL(string: "tel:\(digits)")
    }

    static func load(defaults: UserDefaults = .standard) -> TrustedPerson {
        TrustedPerson(
            name: defaults.string(forKey: Prefs.trustedName) ?? "",
            phone: defaults.string(forKey: Prefs.trustedPhone) ?? ""
        )
    }
}
