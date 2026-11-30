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

    enum CodingKeys: String, CodingKey {
        case name, category, brandModel = "brand_model", quantity, condition
        case newValueLow = "new_value_low", newValueHigh = "new_value_high", confidence, reason, valuable
        case serialHint = "serial_hint"
    }

    var kind: ItemCategory { ItemCategory(rawValue: category) ?? .other }
    var level: Certainty { Certainty(rawValue: confidence) ?? .low }
    var count: Int { max(quantity, 1) }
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
    var symbol: String {
        switch self {
        case .low: return "questionmark.circle"
        case .medium: return "circle.lefthalf.filled"
        case .high: return "checkmark.circle"
        }
    }
}

/// Räume (gleiche Liste wie ROOMS im Proxy).
enum RoomKind: String, CaseIterable, Identifiable {
    case living, kitchen, bedroom, kids, bathroom, office, hallway, basement, garage, other

    var id: String { rawValue }
    var title: String { T("room.\(rawValue)") }

    var symbol: String {
        switch self {
        case .living: return "sofa.fill"
        case .kitchen: return "refrigerator.fill"
        case .bedroom: return "bed.double.fill"
        case .kids: return "teddybear.fill"
        case .bathroom: return "shower.fill"
        case .office: return "desktopcomputer"
        case .hallway: return "door.left.hand.open"
        case .basement: return "archivebox.fill"
        case .garage: return "car.fill"
        case .other: return "square.dashed"
        }
    }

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

    var symbol: String {
        switch self {
        case .furniture: return "chair.lounge.fill"
        case .electronics: return "tv.fill"
        case .appliance: return "washer.fill"
        case .kitchenware: return "fork.knife"
        case .textiles: return "bed.double"
        case .clothing: return "tshirt.fill"
        case .booksMedia: return "books.vertical.fill"
        case .decor: return "lamp.table.fill"
        case .jewelryWatches: return "clock.fill"
        case .artCollectibles: return "paintpalette.fill"
        case .sportsLeisure: return "bicycle"
        case .tools: return "wrench.and.screwdriver.fill"
        case .kidsToys: return "puzzlepiece.fill"
        case .instruments: return "guitars.fill"
        case .other: return "shippingbox.fill"
        }
    }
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

    init(kind: RoomKind, name: String? = nil) {
        self.kindRaw = kind.rawValue
        self.name = name ?? kind.title
    }

    var kind: RoomKind { RoomKind(rawValue: kindRaw) ?? .other }
    var sortedItems: [Item] { items.sorted { $0.totalRange.high > $1.totalRange.high } }
    var totals: Totals { Totals(items: items) }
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
    var purchaseDate: Date?
    /// Garantie oder Gewährleistung bis (eigene Angabe).
    var warrantyUntil: Date?
    var note: String = ""
    @Attribute(.externalStorage) var photo: Data?
    @Attribute(.externalStorage) var receipt: Data?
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
        self.photo = photo
    }

    var category: ItemCategory {
        get { ItemCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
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

    /// Alle Fotos, Hauptfoto zuerst.
    var allPhotos: [Data] { (photo.map { [$0] } ?? []) + morePhotos }
}
