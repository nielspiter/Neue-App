import Foundation
import SwiftData
import SwiftUI
import PhotoCore

/// Ergebnis der KI (Proxy-Rezept `interior`, `proxy/src/recipes/interior.ts`).
struct InteriorProposal: Codable, Equatable {
    struct Room: Codable, Equatable {
        var kind: String
        var size: String
        var light: String
        var summary: String
    }

    struct Swatch: Codable, Equatable, Hashable {
        var name: String
        var hex: String
        var use: String
        var color: Color { Color(hexString: hex) }
        /// Farbcode zum Mitnehmen in den Baumarkt („#A1B2C3“); leer, wenn die KI keinen gültigen Code geliefert hat.
        var code: String {
            let cleaned = hex.replacingOccurrences(of: "#", with: "").uppercased()
            guard cleaned.count == 6, UInt32(cleaned, radix: 16) != nil else { return "" }
            return "#" + cleaned
        }
        /// Dunkle Farbe → helle Schrift darauf.
        var isDark: Bool {
            let cleaned = hex.replacingOccurrences(of: "#", with: "")
            guard cleaned.count == 6, let v = UInt32(cleaned, radix: 16) else { return false }
            let r = Double((v >> 16) & 0xFF), g = Double((v >> 8) & 0xFF), b = Double(v & 0xFF)
            return (0.299 * r + 0.587 * g + 0.114 * b) < 140
        }
    }

    struct Change: Codable, Equatable, Hashable {
        var title: String
        var kind: String
        var detail: String
        var diy: Bool
        var priceMin: Int
        var priceMax: Int
        var minutes: Int
        enum CodingKeys: String, CodingKey {
            case title, kind, detail, diy, minutes
            case priceMin = "price_min", priceMax = "price_max"
        }
        var priceText: String {
            if priceMax <= 0 { return T("price.free") }
            return priceMin == priceMax ? priceMax.euro : "\(priceMin.euro) – \(priceMax.euro)"
        }
        var symbol: String {
            switch kind {
            case "paint": return "paintbrush.fill"
            case "textile": return "curtains.closed"
            case "furniture": return "sofa.fill"
            case "light": return "lamp.floor.fill"
            case "plants", "outdoor": return "leaf.fill"
            case "floor": return "square.grid.3x3.fill"
            case "layout": return "arrow.up.and.down.and.arrow.left.and.right"
            default: return "sparkles"
            }
        }
    }

    var isSpace: Bool
    var photoProblem: String
    var room: Room
    var keeps: [String]
    var styleTitle: String
    var idea: String
    var palette: [Swatch]
    var changes: [Change]
    var avoid: String
    var renterNote: String

    enum CodingKeys: String, CodingKey {
        case room, keeps, idea, palette, changes, avoid
        case isSpace = "is_space", photoProblem = "photo_problem", styleTitle = "style_title", renterNote = "renter_note"
    }

    var isUsable: Bool { isSpace && !changes.isEmpty }
    /// Farbkarte als Text zum Teilen/Kopieren: je Farbe Name, Code und Verwendung.
    var paletteText: String {
        ([T("result.palette.title", styleTitle)] + palette.map { swatch in
            [swatch.name, swatch.code, swatch.use].filter { !$0.isEmpty }.joined(separator: " · ")
        }).joined(separator: "\n")
    }
    var totalMin: Int { changes.reduce(0) { $0 + max(0, $1.priceMin) } }
    var totalMax: Int { changes.reduce(0) { $0 + max(0, $1.priceMax) } }
    var totalText: String { totalMax <= 0 ? T("price.free") : "\(totalMin.euro) – \(totalMax.euro)" }
}

/// Werkzeuge auf der Startseite (Kennungen wie im Proxy-Rezept).
enum Tool: String, CaseIterable, Identifiable {
    case room, exterior, garden, color, swap
    var id: String { rawValue }
    var title: String { T("tool.\(rawValue)") }
    var detail: String { T("tool.\(rawValue).d") }
    var symbol: String {
        switch self {
        case .room: return "sofa.fill"
        case .exterior: return "house.fill"
        case .garden: return "leaf.fill"
        case .color: return "paintpalette.fill"
        case .swap: return "arrow.left.arrow.right"
        }
    }
}

/// Die 16 Stile. Eigene Namen und eigene Muster-Farben (keine Bilder anderer Apps).
enum Style: String, CaseIterable, Identifiable {
    case scandinavian, japandi, industrial, country, modern, boho, midcentury, minimal
    case classic, mediterranean, artdeco, natural, coastal, cozy, colorful, loft
    var id: String { rawValue }
    var title: String { T("style.\(rawValue)") }
    /// Zwei Farben für die gezeichnete Musterkachel.
    var swatch: (Color, Color) {
        switch self {
        case .scandinavian: return (Color(hex: 0xEDE7DE), Color(hex: 0xC7B299))
        case .japandi: return (Color(hex: 0xD9CFC2), Color(hex: 0x6B5B4B))
        case .industrial: return (Color(hex: 0x9A9A98), Color(hex: 0x3D3D3D))
        case .country: return (Color(hex: 0xEFE3CF), Color(hex: 0x8C6B45))
        case .modern: return (Color(hex: 0xF2F2F2), Color(hex: 0x222222))
        case .boho: return (Color(hex: 0xE8CDB0), Color(hex: 0xB5583A))
        case .midcentury: return (Color(hex: 0xE2B36B), Color(hex: 0x5A7D6A))
        case .minimal: return (Color(hex: 0xFAFAFA), Color(hex: 0xCFCFCF))
        case .classic: return (Color(hex: 0xE9E1D3), Color(hex: 0x7A5C3E))
        case .mediterranean: return (Color(hex: 0xF4E6C8), Color(hex: 0x2F6F8F))
        case .artdeco: return (Color(hex: 0x1F3B3B), Color(hex: 0xC9A24A))
        case .natural: return (Color(hex: 0xDFE6D5), Color(hex: 0x6F8C5A))
        case .coastal: return (Color(hex: 0xEAF1F4), Color(hex: 0x4D7EA8))
        case .cozy: return (Color(hex: 0xEADBC8), Color(hex: 0x9C5B3B))
        case .colorful: return (Color(hex: 0xF6C945), Color(hex: 0xD3456E))
        case .loft: return (Color(hex: 0xB9A693), Color(hex: 0x4A3F38))
        }
    }
}

extension Style {
    /// Materialtafel (Grundriss, Stil und Budget P1): drei Farbstreifen je Stil, eigene Werte.
    var materialColors: [Color] {
        switch self {
        case .scandinavian: return [Color(hex: 0xF1EFEA), Color(hex: 0xC9D3DA), Color(hex: 0x5E6B73)]
        case .japandi: return [Color(hex: 0xD8CBB8), Color(hex: 0x8C7B65), Color(hex: 0x3F3A34)]
        case .industrial: return [Color(hex: 0x9EA3A6), Color(hex: 0x4E4E4E), Color(hex: 0xB5603A)]
        case .country: return [Color(hex: 0xEDE6D6), Color(hex: 0x9DB09A), Color(hex: 0x7A5C43)]
        case .modern: return [Color(hex: 0xF2F2F2), Color(hex: 0x9A9A9A), Color(hex: 0x222222)]
        case .boho: return [Color(hex: 0xE8CDB0), Color(hex: 0xB5583A), Color(hex: 0x6B7F4A)]
        case .midcentury: return [Color(hex: 0xD99A4E), Color(hex: 0x3E6E73), Color(hex: 0x5B3A29)]
        case .minimal: return [Color(hex: 0xFAFAFA), Color(hex: 0xCFCFCF), Color(hex: 0xB99772)]
        case .classic: return [Color(hex: 0xE9E1D3), Color(hex: 0x7A5C3E), Color(hex: 0x2F3B4C)]
        case .mediterranean: return [Color(hex: 0xF3E3C3), Color(hex: 0x3B6FA0), Color(hex: 0xC46A3C)]
        case .artdeco: return [Color(hex: 0x1F3B3B), Color(hex: 0xC9A24A), Color(hex: 0xE8E0D0)]
        case .natural: return [Color(hex: 0xDFE6D5), Color(hex: 0x6F8C5A), Color(hex: 0xB99772)]
        case .coastal: return [Color(hex: 0xEAF1F4), Color(hex: 0x4D7EA8), Color(hex: 0xD8C9A8)]
        case .cozy: return [Color(hex: 0xEADBC8), Color(hex: 0x9C5B3B), Color(hex: 0x5A4636)]
        case .colorful: return [Color(hex: 0xF6C945), Color(hex: 0xD3456E), Color(hex: 0x2A7F9E)]
        case .loft: return [Color(hex: 0xB9A693), Color(hex: 0x4A3F38), Color(hex: 0x8A8D90)]
        }
    }

    /// Drei Materialwörter je Stil, z. B. „Eiche hell · Leinen · Papierlampe“.
    var materials: String { T("style.\(rawValue).m") }

    /// Farbstreifen für „Passend“ (die KI wählt den Stil): neutrale Grautöne.
    static let autoColors: [Color] = [Color(hex: 0xDADDDF), Color(hex: 0x9AA0A6), Color(hex: Grundriss.inkHex)]
}

/// Budget-Stufen (Soll V3). 0 = frei.
/// Stufen für die −/+-Knöpfe (Stil & Budget nach gemeinsamer Wahl „Stoffregister“), zuletzt „frei“.
enum Budget: Int, CaseIterable, Identifiable {
    case b100 = 100, b200 = 200, b300 = 300, medium = 500, b800 = 800, b1000 = 1000, b1500 = 1500, large = 2000, open = 0
    var id: Int { rawValue }
    var title: String { self == .open ? T("budget.open") : rawValue.euro }
}

/// Ein Raum mit Foto, Vorschlag und Fahrplan. Alles nur auf diesem iPhone.
@Model
final class SavedRoom {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var name: String = ""
    var toolRaw: String = "room"
    var styleRaw: String = ""
    var budget: Int = 0
    @Attribute(.externalStorage) var photo: Data?
    @Attribute(.externalStorage) var afterPhoto: Data?
    var proposalData: Data?
    /// Erledigte Schritte des Fahrplans (Indizes in `proposal.changes`), z. B. "0,2".
    var doneRaw: String = ""
    var finishedAt: Date?
    /// Zuletzt bearbeitet (Schritt abgehakt oder wieder geöffnet); für „Weiterarbeiten“ auf der Startseite.
    /// Optional, damit vorhandene Räume ohne Umzug weiter geladen werden.
    var editedAt: Date?

    init(name: String, tool: Tool, style: Style?, budget: Int, photo: Data?, proposal: InteriorProposal) {
        self.name = name
        self.toolRaw = tool.rawValue
        self.styleRaw = style?.rawValue ?? ""
        self.budget = budget
        self.photo = photo
        self.proposalData = try? JSONEncoder().encode(proposal)
    }

    var proposal: InteriorProposal? { proposalData.flatMap { try? JSONDecoder().decode(InteriorProposal.self, from: $0) } }
    var tool: Tool { Tool(rawValue: toolRaw) ?? .room }
    var style: Style? { Style(rawValue: styleRaw) }

    var done: Set<Int> {
        get { Set(doneRaw.split(separator: ",").compactMap { Int($0) }) }
        set {
            doneRaw = newValue.sorted().map(String.init).joined(separator: ",")
            editedAt = Date()
        }
    }

    /// Schritte des Fahrplans: Umsetzungsliste plus Nachher-Foto am Ende.
    var stepCount: Int { (proposal?.changes.count ?? 0) + 1 }
    var doneCount: Int { done.count + (afterPhoto == nil ? 0 : 1) }
    var progress: Double { stepCount == 0 ? 0 : Double(doneCount) / Double(stepCount) }
    var nextIndex: Int? { proposal.flatMap { p in p.changes.indices.first { !done.contains($0) } } }
    var isFinished: Bool { afterPhoto != nil && nextIndex == nil }
    /// Zeitpunkt der letzten Arbeit am Raum (ohne Bearbeitung: Anlage).
    var lastWorkedAt: Date { editedAt ?? createdAt }
}

extension SavedRoom {
    /// Geschätzte Kosten der erledigten Schritte als Spanne aus dem Vorschlag (keine gemessenen Ausgaben).
    func doneCost(in proposal: InteriorProposal) -> (min: Int, max: Int) {
        var low = 0
        var high = 0
        for index in done where proposal.changes.indices.contains(index) {
            low += max(0, proposal.changes[index].priceMin)
            high += max(0, proposal.changes[index].priceMax)
        }
        return (min: low, max: high)
    }
}

extension InteriorProposal {
    /// Preisspanne als Text: „150 € – 300 €“, ein Betrag, wenn beide gleich sind, „kostenlos“ bei 0.
    static func rangeText(_ low: Int, _ high: Int) -> String {
        if high <= 0 { return T("price.free") }
        return low == high ? high.euro : "\(low.euro) – \(high.euro)"
    }
}

extension Color {
    /// "#A1B2C3" → Farbe; Unlesbares wird Grau.
    init(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        if cleaned.count == 6, let value = UInt32(cleaned, radix: 16) {
            self.init(red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
        } else {
            self = .gray
        }
    }
}
