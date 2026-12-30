import Foundation

// Familien-Baustein „Verkaufen" (aus der Pilot-App Wiederwert übernommen): Modell und Logik für Apps, die Dinge
// bewerten und bis zum Verkauf begleiten (Kleidung, Karten, Fundstücke, Möbel). Kein Aussehen: Jede App baut
// ihre eigenen Ansichten darauf. Alles bleibt auf dem iPhone.
// Die Namen sind bewusst andere als in Wiederwert (dort `SaleStage`, `ListingPlatform`, …): Gleiche Namen in App und
// Kern machen die Tests der App mehrdeutig, weil sie beide Module einbinden.

/// Wie weit der Verkauf eines Stücks ist.
public enum SaleStep: Int, CaseIterable, Comparable, Codable, Sendable {
    /// Bewertet, Preis noch nicht festgelegt.
    case valued = 0
    /// Preis festgelegt, Inserat noch nicht online.
    case priced = 1
    /// Inserat ist online.
    case listed = 2
    /// Verkauft, noch nicht verschickt.
    case sold = 3
    /// Verschickt bzw. übergeben: abgeschlossen.
    case done = 4

    public static func < (lhs: SaleStep, rhs: SaleStep) -> Bool { lhs.rawValue < rhs.rawValue }

    public var isSold: Bool { self >= .sold }
}

/// Woher der Inseratspreis kommt.
public enum AskingPriceOrigin: String, Codable, CaseIterable, Sendable {
    /// Vom Verkäufer eingetippt.
    case own
    /// Aus einer groben Orientierung übernommen: bleibt überall als ungefähr gekennzeichnet (Messlatte Nr. 37).
    case orientation
    /// Wie ein eigener früherer Verkauf.
    case lastSale

    /// Ein aus der Orientierung übernommener Preis ist nicht bestätigt.
    public var isConfirmed: Bool { self != .orientation }

    /// Derselbe Zustand in der gemeinsamen Sprache des Kerns (`ResultStateBadge`, `ResultTally`).
    public var resultState: ResultState { isConfirmed ? .confirmed : .open }
}

/// Was der Kern von einem Stück wissen muss. Die App behält ihr eigenes Modell (z. B. SwiftData) und erfüllt nur dieses Protokoll.
public protocol SellableItem {
    var createdAt: Date { get }
    var stage: SaleStep { get }
    /// Preis, zu dem das Stück inseriert wird (0 = noch keiner).
    var askingPrice: Double { get }
    /// Herkunft des Inseratspreises als Text (`AskingPriceOrigin`); leer gilt als selbst eingetippt.
    var priceOrigin: String { get }
    var listedAt: Date? { get }
    var soldAt: Date? { get }
    var soldPrice: Double { get }
    /// Zeitpunkt, an dem das vom Verkäufer bestätigte Inserat zum ersten Mal kopiert wurde.
    var listingReadyAt: Date? { get }
}

public extension SellableItem {
    var origin: AskingPriceOrigin { AskingPriceOrigin(rawValue: priceOrigin) ?? .own }
    /// `true`, wenn der Verkäufer den Preis selbst gesetzt oder bestätigt hat.
    var hasConfirmedPrice: Bool { askingPrice > 0 && origin.isConfirmed }
    var stackStatus: SaleStackStatus { SaleStack.status(stage: stage, listingReadyAt: listingReadyAt) }
}

// MARK: Stapel (mehrere Stücke nacheinander, je Stück Angaben bestätigen, Inserate mit Stand)

/// Stand eines Stücks im Stapel.
public enum SaleStackStatus: Int, CaseIterable, Identifiable, Sendable {
    /// Bewertet, Angaben noch nicht bestätigt.
    case toCheck
    /// Angaben bestätigt, Inserat kopiert, noch nicht online.
    case ready
    /// Inserat ist online.
    case online
    /// Verkauft oder abgeschlossen.
    case sold

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .toCheck: return L("stack.status.toCheck")
        case .ready: return L("stack.status.ready")
        case .online: return L("stack.status.online")
        case .sold: return L("stack.status.sold")
        }
    }

    public var systemImage: String {
        switch self {
        case .toCheck: return "checklist"
        case .ready: return "doc.on.clipboard.fill"
        case .online: return "megaphone.fill"
        case .sold: return "checkmark.seal.fill"
        }
    }
}

public struct SaleStackGroup<Item>: Identifiable {
    public var status: SaleStackStatus
    public var items: [Item]
    public var id: Int { status.rawValue }

    public init(status: SaleStackStatus, items: [Item]) {
        self.status = status
        self.items = items
    }
}

public enum SaleStack {
    public static func status(stage: SaleStep, listingReadyAt: Date?) -> SaleStackStatus {
        if stage.isSold { return .sold }
        if stage == .listed { return .online }
        return listingReadyAt == nil ? .toCheck : .ready
    }

    /// Stücke je Stand, neueste zuerst innerhalb eines Stands. Leere Stände fehlen.
    public static func groups<Item: SellableItem>(_ items: [Item]) -> [SaleStackGroup<Item>] {
        SaleStackStatus.allCases.compactMap { status in
            let group = items.filter { $0.stackStatus == status }.sorted { $0.createdAt > $1.createdAt }
            return group.isEmpty ? nil : SaleStackGroup(status: status, items: group)
        }
    }

    /// Tage, nach denen ein Inserat als Ladenhüter gilt.
    public static let staleDays = 14

    /// Vorschlag zum Preissenken, wenn ein Stück seit mindestens 14 Tagen online ist: 15 % weniger, glatt gerundet,
    /// nie unter `floorPrice` (z. B. dem schnellen Preis). `nil`, wenn kein Vorschlag sinnvoll ist.
    public static func staleSuggestion(stage: SaleStep, listedAt: Date?, askingPrice: Double, floorPrice: Double,
                                       now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Double? {
        guard stage == .listed, let listedAt, askingPrice > 0,
              let days = calendar.dateComponents([.day], from: listedAt, to: now).day, days >= staleDays else { return nil }
        let lower = max(Money.roundedToFriendly(askingPrice * 0.85), Money.roundedToFriendly(floorPrice))
        return lower < askingPrice ? lower : nil
    }
}

// MARK: Offen bleibt offen bei Preisen (Messlatte Nr. 37)

public enum SalePrice {
    /// Ein nicht bestätigter Preis steht in keiner Ansicht als sicher da: „ca." davor. `nil` ohne Preis.
    public static func text(_ price: Double?, confirmed: Bool, currency: String = "EUR") -> String? {
        guard let price, price > 0 else { return nil }
        let amount = Money.format(price, currency: currency)
        return confirmed ? amount : L("price.approx", amount)
    }

    /// Summe für Stapel und Einnahmen: „ca.", sobald ein Stück nur geschätzt ist. Stücke ohne Preis zählen nicht.
    public static func sumText(_ prices: [(price: Double, confirmed: Bool)], currency: String = "EUR") -> String? {
        let valid = prices.filter { $0.price > 0 }
        guard !valid.isEmpty else { return nil }
        return text(valid.map(\.price).reduce(0, +), confirmed: valid.allSatisfy(\.confirmed), currency: currency)
    }
}

// MARK: Übergabe an Plattformen

/// Plattform, für die ein Inserat zugeschnitten und an die es übergeben wird.
public enum SalePlatform: String, CaseIterable, Identifiable, Codable, Sendable {
    case vinted, kleinanzeigen, ebay

    public var id: String { rawValue }

    /// Seite „Artikel einstellen" der Plattform. Öffnet die App der Plattform, wenn sie installiert ist.
    public var sellURL: URL {
        switch self {
        case .vinted: return URL(string: "https://www.vinted.de/items/new")!
        case .kleinanzeigen: return URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben.html")!
        case .ebay: return URL(string: "https://www.ebay.de/sl/sell")!
        }
    }

    /// Gebühren, Porto-Regel und Links der Plattform.
    public var marketplace: Marketplace {
        switch self {
        case .vinted: return Marketplaces.vinted
        case .kleinanzeigen: return Marketplaces.kleinanzeigen
        case .ebay: return Marketplaces.ebay
        }
    }

    public var name: String {
        switch self {
        case .vinted: return "Vinted"
        case .kleinanzeigen: return "Kleinanzeigen"
        case .ebay: return "eBay"
        }
    }

    /// Vorsichtige Titellänge: eBay erlaubt 80 Zeichen, sonst kurz halten.
    public var titleLimit: Int { self == .ebay ? 80 : 60 }

    /// Suchwörter mit # sind nur auf Vinted üblich.
    public var usesHashtags: Bool { self == .vinted }

    /// Vorausgewählte Plattform: die zuletzt genutzte, sonst die Empfehlung der Auswertung, sonst `fallback`.
    public static func preselected(lastUsed: String, recommended: String, fallback: SalePlatform = .vinted) -> SalePlatform {
        SalePlatform(rawValue: lastUsed) ?? SalePlatform(rawValue: recommended) ?? fallback
    }
}

/// Eine Angabe, die der Verkäufer vor dem Kopieren bestätigt.
public struct ListingFact: Identifiable, Hashable, Sendable {
    public var id: String
    public var label: String
    public var value: String
    /// Woran die KI die Angabe erkannt hat („Etikett innen") oder „nicht erkennbar"; `nil` = keine Angabe der KI.
    public var hint: String?

    public init(id: String, label: String, value: String, hint: String? = nil) {
        self.id = id
        self.label = label
        self.value = value
        self.hint = hint
    }
}

public enum ListingRules {
    /// Regel der Familie: Eine Angabe kommt nur mit Fundstelle ins Inserat. Leerer Wert oder eine Fundstelle, die
    /// die KI leer gelassen hat („nicht erkennbar"), heißt nicht belegt. Ältere Antworten ganz ohne Fundstelle
    /// (`evidence == nil`) gelten als belegt.
    public static func isBacked(_ value: String, evidence: String?) -> Bool {
        guard !clean(value).isEmpty else { return false }
        guard let evidence else { return true }
        return !clean(evidence).isEmpty
    }

    /// Kürzt an einer Wortgrenze, ohne Auslassungszeichen (Plattformen zählen jedes Zeichen).
    public static func shorten(_ text: String, to limit: Int) -> String {
        guard text.count > limit else { return text }
        let cut = String(text.prefix(limit))
        if let space = cut.lastIndex(of: " "), cut.distance(from: cut.startIndex, to: space) > limit / 2 {
            return String(cut[..<space])
        }
        return cut
    }

    /// Suchwörter als Hashtags in einer Zeile („#levis #jeans").
    public static func hashtags(_ words: [String]) -> String {
        words.map { "#" + $0.replacingOccurrences(of: " ", with: "") }.filter { $0.count > 1 }.joined(separator: " ")
    }

    /// Titel und Text mit den eigenen Änderungen des Verkäufers (je Plattform gespeichert unter
    /// „<plattform>.title" und „<plattform>.text"), sonst der Entwurf.
    public static func applying(_ edits: [String: String], to listing: (title: String, text: String),
                                platform: SalePlatform) -> (title: String, text: String) {
        (edits["\(platform.rawValue).title"] ?? listing.title, edits["\(platform.rawValue).text"] ?? listing.text)
    }

    static func clean(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: Verlauf und Rückblick

public struct SaleWeek: Equatable, Sendable {
    public var added = 0
    public var listed = 0
    public var sold = 0
    public var earned: Double = 0

    public init() {}
}

public struct SaleMonth: Identifiable, Equatable, Sendable {
    public var id: Date { month }
    public let month: Date
    public let earned: Double
    public let sold: Int
}

public enum SalesReview {
    /// Was in den letzten 7 Tagen passiert ist.
    public static func week<Item: SellableItem>(_ items: [Item], now: Date = CoreClock.now) -> SaleWeek {
        let start = now.addingTimeInterval(-7 * 24 * 3600)
        var review = SaleWeek()
        for item in items {
            if item.createdAt >= start { review.added += 1 }
            if let listed = item.listedAt, listed >= start { review.listed += 1 }
            if let sold = item.soldAt, sold >= start { review.sold += 1; review.earned += item.soldPrice }
        }
        return review
    }

    /// Einnahmen je Monat, die letzten `months` Monate inklusive des laufenden, älteste zuerst.
    public static func monthly<Item: SellableItem>(_ items: [Item], months: Int = 6, now: Date = CoreClock.now,
                                                   calendar: Calendar = TextLanguage.calendar) -> [SaleMonth] {
        guard let current = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else { return [] }
        let sales = items.compactMap { item in item.soldAt.map { (date: $0, price: item.soldPrice) } }
        return (0..<months).reversed().compactMap { back -> SaleMonth? in
            guard let start = calendar.date(byAdding: .month, value: -back, to: current),
                  let end = calendar.date(byAdding: .month, value: 1, to: start) else { return nil }
            let inMonth = sales.filter { $0.date >= start && $0.date < end }
            return SaleMonth(month: start, earned: inMonth.reduce(0) { $0 + $1.price }, sold: inMonth.count)
        }
    }

    /// Tabelle (CSV mit Semikolon, für Excel und Numbers). Die App liefert Kopfzeile und Zeilen; der Kern setzt
    /// Felder mit Semikolon, Anführungszeichen oder Zeilenumbruch richtig in Anführungszeichen.
    public static func csv(header: [String], rows: [[String]]) -> String {
        ([header] + rows).map { $0.map(csvField).joined(separator: ";") }.joined(separator: "\n")
    }

    static func csvField(_ value: String) -> String {
        guard value.contains(";") || value.contains("\"") || value.contains("\n") else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
