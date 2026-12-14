import Foundation
import Observation

/// „Meine Zettel“: alle Zettel als eine JSON-Datei in Application Support, nur auf diesem iPhone.
/// Kein Konto, kein Server, keine Fotos.
@Observable
final class NoteStore {
    private(set) var notes: [Zettel] = []
    private let fileURL: URL

    /// `directory`: Ordner für die Datei (Tests geben einen eigenen Ordner an).
    init(directory: URL? = nil) {
        let base = directory
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let folder = base.appendingPathComponent("Nachgefragt", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("zettel.json")
        notes = Self.read(fileURL)
    }

    /// Neuester Zettel einer Art (für „Zuletzt gefragt“).
    func latest(_ mode: AskMode? = nil) -> Zettel? {
        notes.first { mode == nil || $0.mode == mode }
    }

    func note(id: UUID) -> Zettel? {
        notes.first { $0.id == id }
    }

    func add(_ zettel: Zettel) {
        notes.removeAll { $0.id == zettel.id }
        notes.insert(zettel, at: 0)
        sortAndSave()
    }

    /// Ersetzt den Inhalt eines Zettels (z. B. nach „Nochmal einfacher“). Datum und Frage bleiben.
    func replaceNote(id: UUID, with note: HelperNote) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].note = note
        save()
    }

    func delete(id: UUID) {
        notes.removeAll { $0.id == id }
        save()
    }

    func deleteAll() {
        notes.removeAll()
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func sortAndSave() {
        notes.sort { $0.date > $1.date }
        save()
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(notes) else { return }
        try? data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    private static func read(_ url: URL) -> [Zettel] {
        guard let data = try? Data(contentsOf: url) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return ((try? decoder.decode([Zettel].self, from: data)) ?? []).sorted { $0.date > $1.date }
    }
}

/// Fragen pro Tag: ohne Abo 3 gratis, mit Abo eine faire Tagesgrenze (Bauhandbuch Schritt 4: kein Minus beim Vielnutzer).
/// Gezählt wird nur eine gelungene Antwort, auch „Nochmal einfacher“ und „Ausführlicher“ (jede kostet einen KI-Aufruf).
struct DailyAllowance {
    static let freePerDay = 3
    /// Annahme bis zur Kostenmessung des Rezepts `askhelper` (siehe APP.md).
    static let premiumPerDay = 40

    let defaults: UserDefaults
    var calendar: Calendar = .current

    static let dayKey = "allowance.day"
    static let countKey = "allowance.count"

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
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

    static var all: [String] { [readAloud, rate, textSize, trustedName, trustedPhone, askDraft, scamDraft] }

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

    var isSet: Bool { !digits.isEmpty }

    /// Nur Ziffern und ein führendes Plus, für `sms:` und `tel:`.
    var digits: String {
        let trimmed = phone.trimmingCharacters(in: .whitespaces)
        let plus = trimmed.hasPrefix("+") ? "+" : ""
        return plus + trimmed.filter(\.isNumber)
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
