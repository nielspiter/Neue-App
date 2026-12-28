import Foundation

/// Ein Link oder Text, der über das Teilen-Menü an CookTab ging und noch auf das Einlesen wartet.
struct SharedItem: Codable, Equatable, Identifiable {
    var id = UUID()
    var link: String?
    var text: String?
    var date: Date
    /// Schon einmal gezeigt, aber ohne freien Import: Dann drängt sich das Blatt nicht bei jedem Öffnen auf.
    var shown = false
}

/// Ablage zwischen Teilen-Menü (`ShareExtension`) und App: eine App-Gruppe auf diesem iPhone, kein Netz.
/// Die Erweiterung legt nur ab; gelesen wird der Link erst von der App, auf demselben Weg wie ein eingefügter Link.
struct SharedInbox {
    static let appGroup = "group.com.nielspiter.rezeptheft"
    static let key = "share.inbox"
    static let languageKey = "share.language"
    /// Mehr hebt die Ablage nicht auf; das Älteste fällt heraus.
    static let limit = 20
    static let textLimit = 20_000

    let defaults: UserDefaults?

    init(defaults: UserDefaults? = UserDefaults(suiteName: SharedInbox.appGroup)) {
        self.defaults = defaults
    }

    /// Sehen App und Erweiterung wirklich dieselbe Ablage? Sonst darf die Erweiterung nicht „gemerkt“ sagen.
    static var isAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) != nil
    }

    var items: [SharedItem] {
        guard let data = defaults?.data(forKey: Self.key) else { return [] }
        return (try? JSONDecoder().decode([SharedItem].self, from: data)) ?? []
    }

    /// Legt Link oder Text ab. `false`, wenn nichts Brauchbares dabei war. Derselbe Link steht nur einmal in der Ablage.
    @discardableResult
    func add(link: String?, text: String?, now: Date = Date()) -> Bool {
        guard defaults != nil else { return false }
        let cleanLink = Self.clean(link)
        let cleanText = Self.clean(text).map { String($0.prefix(Self.textLimit)) }
        guard cleanLink != nil || cleanText != nil else { return false }
        var list = items.filter { $0.link != cleanLink || $0.text != cleanText }
        list.append(SharedItem(link: cleanLink, text: cleanText, date: now))
        return store(Array(list.suffix(Self.limit)))
    }

    /// Das Nächste zum Einlesen, das Älteste zuerst. Ohne freien Import nur, was noch nie gezeigt wurde.
    func next(canImport: Bool) -> SharedItem? {
        items.first { canImport || !$0.shown }
    }

    func markShown(_ id: UUID) {
        store(items.map { item in
            var copy = item
            if copy.id == id { copy.shown = true }
            return copy
        })
    }

    func remove(_ id: UUID) {
        store(items.filter { $0.id != id })
    }

    func clear() {
        defaults?.removeObject(forKey: Self.key)
    }

    /// Sprache der App, damit das Teilen-Blatt dieselbe spricht.
    var language: String? {
        get { defaults?.string(forKey: Self.languageKey) }
        nonmutating set { defaults?.set(newValue, forKey: Self.languageKey) }
    }

    @discardableResult
    private func store(_ list: [SharedItem]) -> Bool {
        guard let defaults, let data = try? JSONEncoder().encode(list) else { return false }
        defaults.set(data, forKey: Self.key)
        return true
    }

    private static func clean(_ text: String?) -> String? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }
}
