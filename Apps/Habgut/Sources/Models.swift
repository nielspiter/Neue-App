import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/inventory.ts).
struct InventoryAnalysis: Codable, Equatable {
    var isHousehold: Bool
    var scene: String
    var roomGuess: String
    var items: [DetectedItem]
    var missedHint: String
    var confidence: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case isHousehold = "is_household", scene, roomGuess = "room_guess", items
        case missedHint = "missed_hint", confidence, note
    }

    /// Nur eine Sache fotografiert, kein Raum.
    var isSingle: Bool { scene == "single_item" }
    /// Brauchbar heißt: Hausrat zu sehen und mindestens ein Gegenstand erkannt.
    var isUsable: Bool { isHousehold && !items.isEmpty }
    var room: RoomKind { RoomKind(rawValue: roomGuess) ?? .other }
    var level: Certainty { Certainty(rawValue: confidence) ?? .low }
}

/// Ein Gegenstand, den die KI auf dem Foto sieht.
struct DetectedItem: Codable, Equatable, Hashable {
    var name: String
    var category: String
    var brandModel: String
    var quantity: Int
    var condition: String
    var newValueLow: Double
    var newValueHigh: Double
    var confidence: String
    var reason: String
    var valuable: Bool
    var serialHint: String
    /// Mitte des Gegenstands im Foto `spotPhoto`, 0 bis 1000 von links und von oben; fehlt oder ist negativ, wenn unklar.
    var spotX: Int? = nil
    var spotY: Int? = nil
    /// Nummer des Fotos (1 = erstes), in dem die Stelle liegt; 0 = nirgends sicher. Fehlt in älteren Antworten: dann das erste.
    var spotPhoto: Int? = nil
    /// Nummer des Fotos, das nur Typenschild oder Etikett dieser Sache zeigt; 0 oder nil = keines.
    var labelPhoto: Int? = nil
    /// Welche Form das Stück im Modell der Wohnung hat (SHAPES im Proxy); ältere Antworten haben das Feld nicht.
    var shape: String? = nil

    enum CodingKeys: String, CodingKey {
        case spotX = "spot_x", spotY = "spot_y", spotPhoto = "spot_photo", labelPhoto = "label_photo", shape
        case name, category, brandModel = "brand_model", quantity, condition
        case newValueLow = "new_value_low", newValueHigh = "new_value_high", confidence, reason, valuable
        case serialHint = "serial_hint"
    }

    var kind: ItemCategory { ItemCategory(rawValue: category) ?? .other }
    /// Wie eng der eigene Bildausschnitt um die Sache liegt.
    var photoShare: CGFloat { shape.flatMap(Furniture.init(rawValue:))?.photoShare ?? 0.46 }
    var rowShare: CGFloat { shape.flatMap(Furniture.init(rawValue:))?.rowShare ?? 0.5 }
    func twinShare(photo: CGSize) -> CGFloat { shape.flatMap(Furniture.init(rawValue:))?.twinShare(photo: photo) ?? photoShare }
    var level: Certainty { Certainty(rawValue: confidence) ?? .low }
    var count: Int { max(quantity, 1) }
    /// Muss hier noch jemand hinsehen? Dieselbe Regel wie später in der Liste.
    func needsCheck(countConfirmed: Bool) -> Bool {
        CheckStatus.isNeeded(name: name, hasValue: !range.isZero, isUnsure: level == .low, isCountOpen: count > 1 && !countConfirmed)
    }
    /// Die Frage dazu, wie später in der Liste.
    func checkQuestion(countConfirmed: Bool) -> String? {
        CheckStatus.question(name: name, hasValue: !range.isZero, isUnsure: level == .low, isCountOpen: count > 1 && !countConfirmed)
    }
    /// Spanne für alle Stücke zusammen.
    var range: ValueRange {
        ValueRange(low: min(newValueLow, newValueHigh) * Double(count), high: max(newValueLow, newValueHigh) * Double(count))
    }
    /// Die App selbst stuft zusätzlich als Wertsache ein (Schmuck, Kunst, sehr teure Stücke).
    var isValuable: Bool { Valuables.isValuable(category: kind, flaggedByAI: valuable, unitHigh: max(newValueLow, newValueHigh)) }
}

/// Wie sicher die KI ist.
enum Certainty: String, CaseIterable {
    case low, medium, high
    var title: String { T("conf.\(rawValue)") }
}

/// Räume (gleiche Liste wie ROOMS im Proxy).
enum RoomKind: String, CaseIterable, Identifiable {
    case living, kitchen, bedroom, kids, bathroom, office, hallway, basement, garage, other

    var id: String { rawValue }
    var title: String { T("room.\(rawValue)") }

    /// Englischer Name für die KI.
    var aiName: String {
        switch self {
        case .living: return "living room"
        case .kitchen: return "kitchen"
        case .bedroom: return "bedroom"
        case .kids: return "children's room"
        case .bathroom: return "bathroom"
        case .office: return "home office"
        case .hallway: return "hallway"
        case .basement: return "basement or storage room"
        case .garage: return "garage or shed"
        case .other: return "other room"
        }
    }
}

/// Warengruppen (gleiche Liste wie CATEGORIES im Proxy).
enum ItemCategory: String, CaseIterable, Identifiable {
    case furniture, electronics, appliance, kitchenware, textiles, clothing
    case booksMedia = "books_media", decor, jewelryWatches = "jewelry_watches", artCollectibles = "art_collectibles"
    case sportsLeisure = "sports_leisure", tools, kidsToys = "kids_toys", instruments, other

    var id: String { rawValue }
    var title: String { T("cat.\(rawValue)") }
}

/// Zustand laut Foto.
enum ItemCondition: String, CaseIterable, Identifiable {
    case asNew = "as_new", good, used, worn
    var id: String { rawValue }
    var title: String { T("cond.\(rawValue)") }
}

@Model
final class Room {
    var id: UUID = UUID()
    var kindRaw: String = "other"
    var name: String = ""
    var createdAt: Date = Date()
    var lastScanAt: Date?
    @Relationship(deleteRule: .cascade, inverse: \Item.room) var items: [Item] = []
    /// Fotos vom ganzen Raum: zeigen im Schadensfall, wie es dort aussah.
    @Relationship(deleteRule: .cascade, inverse: \RoomPhoto.room) var photos: [RoomPhoto] = []

    init(kind: RoomKind, name: String? = nil) {
        self.kindRaw = kind.rawValue
        self.name = name ?? kind.title
    }

    var kind: RoomKind { RoomKind(rawValue: kindRaw) ?? .other }
    var sortedItems: [Item] { items.sorted { $0.totalRange.high > $1.totalRange.high } }
    var totals: Totals { Totals(items: items) }
    /// Raumfotos in Aufnahme-Reihenfolge.
    var overviewPhotos: [Data] { orderedPhotos.compactMap(\.data) }
    var orderedPhotos: [RoomPhoto] {
        photos.filter { $0.data != nil }.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }
}

/// Ein Foto vom ganzen Raum.
@Model
final class RoomPhoto {
    var id: UUID = UUID()
    @Attribute(.externalStorage) var data: Data?
    var createdAt: Date = Date()
    var room: Room?

    init(data: Data?) {
        self.data = data
    }
}

@Model
final class Item {
    var id: UUID = UUID()
    var name: String = ""
    var categoryRaw: String = "other"
    var brandModel: String = ""
    var serial: String = ""
    var serialHint: String = ""
    var quantity: Int = 1
    /// false, solange die Anzahl nur aus dem Foto gezählt ist („etwa 60 Bücher“); jede Änderung durch den Nutzer bestätigt sie.
    var quantityConfirmed: Bool = true
    var conditionRaw: String = "good"
    /// KI-Schätzung des Neuwerts je Stück.
    var aiLow: Double = 0
    var aiHigh: Double = 0
    var aiConfidence: String = ""
    var aiReason: String = ""
    var aiValuable: Bool = false
    /// Eigene Angabe: heutiger Neuwert je Stück.
    var ownNewValue: Double?
    /// Kaufpreis je Stück (laut Beleg oder Erinnerung).
    var purchasePrice: Double?
    /// Betrag, der für alle Stücke zusammen auf dem Beleg steht; nur er heißt im PDF „laut Beleg“. nil: Der Preis kommt von Hand.
    var receiptTotal: Double?
    /// Kaufpreis in anderer Währung für alle Stücke zusammen, so wie er auf dem Beleg steht. Zählt in keine Summe.
    var foreignPrice: Double?
    /// Währung dazu, wie auf dem Beleg: „zł“, „CHF“.
    var foreignCurrency: String?
    var purchaseDate: Date?
    /// Garantie oder Gewährleistung bis (eigene Angabe).
    var warrantyUntil: Date?
    /// Das Ende ist nur vorgeschlagen (Kauf plus zwei Jahre) und zieht mit dem Kaufdatum mit, bis der Nutzer es selbst ändert.
    var warrantySuggested: Bool = false
    /// Vom Nutzer für dieses Stück abgestellt: Das Datum bleibt, die Mitteilung kommt nicht.
    var warrantyReminderOff: Bool = false
    /// Vom Nutzer gesagt: Den Beleg gibt es nicht mehr. Dann fragt Habgut nicht weiter danach.
    var receiptUnavailable: Bool = false
    var note: String = ""
    /// Form im Modell der Wohnung laut KI; nil = nach Warengruppe und Raum.
    var shapeRaw: String?
    /// Lage im Raumfoto von links, 0 bis 1000; danach stehen die Möbel im Modell.
    var spotX: Int?
    @Attribute(.externalStorage) var photo: Data?
    @Attribute(.externalStorage) var receipt: Data?
    /// Weitere Seiten einer PDF-Rechnung (`ReceiptPages`); nil bei einem Foto.
    @Attribute(.externalStorage) var receiptMore: Data?
    var createdAt: Date = Date()
    var room: Room?
    /// Weitere Fotos (Rückseite, Typenschild, Schaden), wie in guten Inventar-Apps.
    @Relationship(deleteRule: .cascade, inverse: \ItemPhoto.item) var extraPhotos: [ItemPhoto] = []

    init(name: String, category: ItemCategory) {
        self.name = name
        self.categoryRaw = category.rawValue
    }

    /// Neuer Eintrag aus der KI-Liste.
    convenience init(detected: DetectedItem, photo: Data?) {
        self.init(name: detected.name, category: detected.kind)
        brandModel = detected.brandModel
        quantity = detected.count
        quantityConfirmed = detected.count <= 1
        conditionRaw = ItemCondition(rawValue: detected.condition)?.rawValue ?? ItemCondition.good.rawValue
        aiLow = max(0, min(detected.newValueLow, detected.newValueHigh))
        aiHigh = max(0, max(detected.newValueLow, detected.newValueHigh))
        aiConfidence = detected.confidence
        aiReason = detected.reason
        aiValuable = detected.valuable
        serialHint = detected.serialHint
        shapeRaw = detected.shape.flatMap(Furniture.init(rawValue:))?.rawValue
        // Nur vom ersten Foto: Auf dem Foto der anderen Raumseite ist links etwas anderes.
        spotX = PhotoFiling.spot(of: detected, photos: 4) == 0 ? detected.spotX : nil
        self.photo = photo
    }

    var category: ItemCategory {
        get { ItemCategory(rawValue: categoryRaw) ?? .other }
        set {
            guard newValue.rawValue != categoryRaw else { return }
            categoryRaw = newValue.rawValue
            // Andere Art von Hand gewählt: Die Form der KI passt nicht mehr.
            shapeRaw = nil
        }
    }
    var shape: Furniture? { shapeRaw.flatMap(Furniture.init(rawValue:)) }
    var condition: ItemCondition {
        get { ItemCondition(rawValue: conditionRaw) ?? .good }
        set { conditionRaw = newValue.rawValue }
    }
    var aiLevel: Certainty? { Certainty(rawValue: aiConfidence) }
}

/// Ein weiteres Foto eines Gegenstands.
@Model
final class ItemPhoto {
    var id: UUID = UUID()
    @Attribute(.externalStorage) var data: Data?
    var createdAt: Date = Date()
    var item: Item?

    init(data: Data?) {
        self.data = data
    }
}

extension Item {
    /// Weitere Fotos in Aufnahme-Reihenfolge.
    var morePhotos: [Data] {
        extraPhotos.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }.compactMap(\.data)
    }

    /// Beleg mit allen Seiten.
    var receiptPages: [Data] { (receipt.map { [$0] } ?? []) + ReceiptPages.decode(receiptMore) }
    /// Beleg aus einer PDF-Rechnung: steht im Anhang so groß, dass man ihn lesen kann.
    var isReceiptDocument: Bool { receiptMore != nil }

    /// Neuer Beleg. Was vom alten übernommen war, gilt nicht mehr als „laut Beleg“.
    func setReceipt(_ pages: [Data], isDocument: Bool = false) {
        receipt = pages.first
        receiptMore = isDocument && !pages.isEmpty ? ReceiptPages.encode(Array(pages.dropFirst())) : nil
        // Der Preis selbst bleibt, jetzt als eigene Angabe.
        setOwnPrice(unitPrice)
        foreignPrice = nil
        foreignCurrency = nil
        if receipt != nil { receiptUnavailable = false }
    }

    /// Betrag vom Beleg, für alle Stücke zusammen. Er bleibt fest; der Preis je Stück ergibt sich aus der Anzahl.
    func setReceiptTotal(_ total: Double) {
        receiptTotal = total
        purchasePrice = total / Double(count)
    }

    /// Von Hand eingetragener Preis je Stück. Er steht nicht (mehr) auf dem Beleg.
    func setOwnPrice(_ price: Double?) {
        receiptTotal = nil
        purchasePrice = price
    }

    /// Anzahl vom Nutzer: Ein Belegbetrag verteilt sich neu, ein eigener Preis je Stück bleibt.
    func setCount(_ new: Int) {
        let changed = max(new, 1) != count
        quantity = max(new, 1)
        quantityConfirmed = true
        if let receiptTotal {
            setReceiptTotal(receiptTotal)
        } else if changed, let price = purchasePrice {
            // Rest einer früheren Teilung (33,333 …): Ab jetzt zählt der Preis so, wie er im Feld steht.
            purchasePrice = (price * 100).rounded() / 100
        }
    }

    /// Kaufpreis je Stück, ungerundet; vom Beleg immer aus dem festen Betrag gerechnet.
    var unitPrice: Double? { receiptTotal.map { $0 / Double(count) } ?? purchasePrice }

    /// Kaufpreis in der Währung des Belegs, z. B. „1.299,00 zł“; nil, wenn er in Euro oder gar nicht bekannt ist.
    var foreignPriceText: String? {
        guard let price = foreignPrice, price > 0, let currency = foreignCurrency, !currency.isEmpty else { return nil }
        return "\(Amount.exact(price)) \(currency)"
    }

    /// Kaufdatum setzen; eine nur vorgeschlagene Garantie zieht mit.
    func setPurchaseDate(_ date: Date?) {
        purchaseDate = date
        guard warrantySuggested, warrantyUntil != nil, let date else { return }
        warrantyUntil = Self.suggestedWarranty(from: date)
    }

    /// Zwei Jahre ab Kauf ist die gesetzliche Gewährleistung in der EU und die häufigste Frist; der Nutzer prüft sie.
    static func suggestedWarranty(from date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        ItemEditView.noon(calendar.date(byAdding: .year, value: 2, to: date) ?? date, calendar: calendar)
    }

    /// Alle Fotos, Hauptfoto zuerst.
    var allPhotos: [Data] { (photo.map { [$0] } ?? []) + morePhotos }
}

/// Mehrere Seiten in einem Feld.
enum ReceiptPages {
    static func encode(_ pages: [Data]) -> Data? { try? PropertyListEncoder().encode(pages) }
    static func decode(_ data: Data?) -> [Data] { data.flatMap { try? PropertyListDecoder().decode([Data].self, from: $0) } ?? [] }
}

/// Ist der Eintrag noch da? Nach dem Löschen darf keine Ansicht mehr Felder lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || modelContext == nil }
}
