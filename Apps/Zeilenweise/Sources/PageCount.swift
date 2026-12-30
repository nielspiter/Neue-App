import Foundation
#if canImport(Security)
import Security
#endif

/// Kleiner Speicher für Zähler. Echt: der Schlüsselbund (überlebt Löschen und Neuladen der App, wie die Gratis-Seiten des Kerns).
struct CounterStore {
    let load: (String) -> String?
    let save: (String, String) -> Void

    #if canImport(Security)
    static let keychain = CounterStore(load: { SecureCounter.string($0) }, save: { SecureCounter.set($1, for: $0) })
    #endif
}

/// Zählt gelesene Seiten je Kalendermonat (Abo: bis zu 300). Dieselbe Lesung aus dem Zwischenspeicher zählt nur einmal.
/// Gespeichert werden nur Monat, Anzahl und Prüfsummen, keine Inhalte. Wird die Uhr des iPhones zurückgestellt, gilt mindestens
/// der Stand des spätesten Monats, damit es nicht wieder bei null beginnt.
struct MonthlyPages {
    static let limit = 300
    static let key = "zeilenweise.monthlyPages"

    private struct Record: Codable {
        /// "2026-05" → gelesene Seiten.
        var counts: [String: Int] = [:]
        var seen: [String] = []
    }

    let store: CounterStore
    let now: () -> Date

    init(store: CounterStore, now: @escaping () -> Date = { Date() }) { self.store = store; self.now = now }

    private static let calendar = Calendar(identifier: .gregorian)

    private static func name(of date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 0)
    }

    private var record: Record {
        store.load(Self.key).flatMap { try? JSONDecoder().decode(Record.self, from: Data($0.utf8)) } ?? Record()
    }

    private func count(in record: Record) -> Int {
        let month = Self.name(of: now())
        // Spätere Monate gibt es nur, wenn die Uhr einmal vorgestellt war. Mehr als ein Jahr voraus zählt nicht: Eine falsch
        // gestellte Uhr soll niemanden auf Dauer aussperren.
        let nextYear = Self.name(of: Self.calendar.date(byAdding: .month, value: 12, to: now()) ?? now())
        let later = record.counts.filter { $0.key > month && $0.key <= nextYear }.max { $0.key < $1.key }?.value ?? 0
        return max(record.counts[month] ?? 0, later)
    }

    var used: Int { count(in: record) }
    var isUsedUp: Bool { used >= Self.limit }

    /// Merkt sich die Lesung. `true`, wenn sie neu war und die Monatsmenge schon verbraucht ist: Dann zählt sie auf das Paket.
    @discardableResult
    func note(_ fingerprint: String) -> Bool {
        var record = record
        guard !record.seen.contains(fingerprint) else { return false }
        let isOver = count(in: record) >= Self.limit
        if !isOver { record.counts[Self.name(of: now())] = count(in: record) + 1 }
        record.seen = (record.seen + [fingerprint]).suffix(Self.limit)
        // Der Schlüsselbund ist für kleine Werte da: nur die letzten Monate behalten.
        for old in record.counts.keys.sorted().dropLast(4) { record.counts[old] = nil }
        if let data = try? JSONEncoder().encode(record), let text = String(data: data, encoding: .utf8) { store.save(Self.key, text) }
        return isOver
    }

    /// Erster Tag des nächsten Monats: dann zählt es wieder bei null.
    var renewal: Date { Self.calendar.dateInterval(of: .month, for: now())?.end ?? now() }
}

/// Seiten aus einem gekauften Paket, die während eines Abos nach den 300 Monatsseiten gelesen werden. Der Kern zieht im Abo keine
/// Paket-Seiten ab; die App merkt sich den Verbrauch deshalb selbst und verrechnet ihn beim nächsten Start.
struct PackPages {
    static let spentKey = "zeilenweise.packSpentInPlan"
    /// Vorrat des Kerns (`Purchases`), im selben Schlüsselbund.
    static let coreKey = "pack-credits"

    let store: CounterStore

    var spent: Int { max(0, Int(store.load(Self.spentKey) ?? "") ?? 0) }

    /// So viele Paket-Seiten sind wirklich noch da. `bought`: Vorrat laut Kern.
    func left(of bought: Int) -> Int { max(0, bought - spent) }

    func spend() { store.save(Self.spentKey, String(spent + 1)) }

    /// Beim Start, bevor der Kern seinen Vorrat liest.
    func settle() {
        let open = spent
        guard open > 0 else { return }
        store.save(Self.coreKey, String(left(of: Int(store.load(Self.coreKey) ?? "") ?? 0)))
        store.save(Self.spentKey, "0")
    }
}

/// Darf im Abo gerade noch eine Seite gelesen werden?
enum PageAllowance {
    /// Erst die Monatsmenge des Abos, danach gekaufte Paket-Seiten.
    static func isBlocked(hasPlan: Bool, month: MonthlyPages, packLeft: Int) -> Bool { hasPlan && month.isUsedUp && packLeft <= 0 }

    /// Gelungene Lesung im Abo verbuchen.
    static func record(_ fingerprint: String, month: MonthlyPages, pack: PackPages) { if month.note(fingerprint) { pack.spend() } }
}

/// „Neues Foto“ aus einem frischen Ergebnis: Nichts geht ohne Rückfrage verloren.
enum RetakeStep {
    case ask, retake, showLimit

    static func next(isSaved: Bool, isBlocked: Bool) -> RetakeStep {
        if isBlocked { return .showLimit }
        return isSaved ? .retake : .ask
    }
}

/// Was passiert beim Tipp auf „Fotografieren“? Liegt noch eine gelesene Seite ungesichert da, wird zuerst nach ihr gefragt: Eine neue
/// Lesung würde ihren Entwurf sonst still ersetzen.
enum ScanStep {
    case offerDraft, showLimit, paywall, camera

    static func next(hasDraft: Bool, isBlocked: Bool, canScan: Bool) -> ScanStep {
        if hasDraft { return .offerDraft }
        if isBlocked { return .showLimit }
        return canScan ? .camera : .paywall
    }
}

#if canImport(Security)
/// Schlüsselbund-Eintrag dieser App. Verweigert ihn das System (nicht unterschriebener Test-Bau), liegt der Wert in den App-Einstellungen.
enum SecureCounter {
    private static func query(_ key: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: Bundle.main.bundleIdentifier ?? "zeilenweise",
         kSecAttrAccount as String: key]
    }

    static func string(_ key: String) -> String? {
        var search = query(key)
        search[kSecReturnData as String] = true
        search[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        if SecItemCopyMatching(search as CFDictionary, &item) == errSecSuccess, let data = item as? Data { return String(data: data, encoding: .utf8) }
        return UserDefaults.standard.string(forKey: "counter." + key)
    }

    static func set(_ value: String, for key: String) {
        let data = Data(value.utf8)
        var status = SecItemUpdate(query(key) as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var add = query(key)
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            status = SecItemAdd(add as CFDictionary, nil)
        }
        if status == errSecSuccess {
            UserDefaults.standard.removeObject(forKey: "counter." + key)
        } else {
            UserDefaults.standard.set(value, forKey: "counter." + key)
        }
    }
}
#endif
