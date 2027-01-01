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
        /// Eigene Angaben des Nutzers, nie von der KI: bezahlter Preis, gekauft, Notiz (z. B. Maß oder Laden).
        /// Fehlen in älteren Räumen und in der Antwort der KI.
        var paid: Int?
        var bought: Bool?
        var note: String?
        /// Wo im Foto der Schritt passiert. Von der KI geschätzt oder vom Nutzer gesetzt; fehlt in älteren Räumen.
        var spot: PhotoSpot?
        /// Farbton und Menge aus der Farbprobe, falls sie an diesem Schritt stehen.
        var paint: Farbmenge?
        enum CodingKeys: String, CodingKey {
            case title, kind, detail, diy, minutes, paid, bought, note, spot, paint
            case priceMin = "price_min", priceMax = "price_max"
        }
        /// Preisspanne in der richtigen Reihenfolge, auch wenn die Antwort sie vertauscht oder Minuswerte liefert.
        var low: Int { max(0, min(priceMin, priceMax)) }
        var high: Int { max(0, max(priceMin, priceMax)) }
        var priceText: String { isUnpriced ? T("price.open") : InteriorProposal.rangeText(low, high) }
        /// Preis mit dem Wort „geschätzt“, oder dass er noch offen ist.
        var estimateText: String { isUnpriced ? priceText : T("step.estimated", priceText) }
        /// Farbe mit bekannter Menge, für die noch kein Preis eingetragen ist.
        var isUnpriced: Bool { high == 0 && paint?.hasLitres ?? false }
        /// Kostet etwas oder hat etwas gekostet, gehört also auf die Einkaufsliste.
        var isPurchase: Bool { high > 0 || (paid ?? 0) > 0 || isUnpriced }
        /// Wer einen bezahlten Betrag eingetragen hat, hat gekauft, auch wenn der Haken dazu fehlt (ältere Räume).
        var isBought: Bool { (bought ?? false) || paid != nil }
        /// „selbst machbar, ca. 60 Min.“; mit Komma, weil ein Trennpunkt beim Umbruch am Zeilenanfang stünde.
        var facts: String {
            // Eine Lampe mit festem Anschluss ist nie „selbst machbar“; die KI kennt den Unterschied nicht sicher.
            let alone = kind == "light" ? T("result.diy.plug") : T("result.diy")
            var parts = [diy ? alone : T("result.pro")]
            if minutes > 0 { parts.append(T("result.minutes", minutes).replacingOccurrences(of: " ", with: "\u{00A0}")) }
            return parts.joined(separator: ", ")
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
            default: return "shippingbox"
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
    var totalMin: Int { changes.reduce(0) { $0 + $1.low } }
    var totalMax: Int { changes.reduce(0) { $0 + $1.high } }
    var totalText: String { InteriorProposal.rangeText(totalMin, totalMax) }
}

extension InteriorProposal {
    /// Startangaben für die Farbprobe zum Vorschlag: die Stelle des Streich-Schritts und die Farbe, die dort genannt ist.
    /// `nil`, wenn der Vorschlag keine Wand streicht, die Wand nicht im Foto liegt oder die Farbe nicht eindeutig ist.
    var wallDraft: PaintDraft? {
        guard let step = changes.first(where: { $0.kind == "paint" && $0.spot?.isVisible ?? false }), let spot = step.spot else { return nil }
        let title = Self.words(step.title)
        let colours = palette.filter { !$0.code.isEmpty }
        let named = colours.first { swatch in
            let name = Self.words(swatch.name)
            return !name.isEmpty && name.allSatisfy { part in title.contains { Self.isSameWord($0, part) } }
        }
        // Sonst die Farbe, deren Verwendung dieselbe Stelle nennt: „Wand hinter dem Sofa“.
        let placed = colours.first { swatch in
            Set(Self.words(swatch.use)).filter { part in part.count >= 4 && title.contains(part) }.count >= 2
        }
        guard let colour = named ?? placed else { return nil }
        return PaintDraft(hex: colour.code, name: colour.name, points: [PaintPoint(x: Double(spot.x) / 100, y: Double(spot.y) / 100)])
    }

    private static func words(_ text: String) -> [String] {
        text.lowercased().split { !$0.isLetter }.map(String.init)
    }

    /// „Szałwia“ und „szałwiowo“ meinen dieselbe Farbe: Bei längeren Wörtern zählt nur der Stamm.
    private static func isSameWord(_ word: String, _ name: String) -> Bool {
        name.count <= 4 ? word == name : word.hasPrefix(String(name.prefix(max(4, name.count - 2))))
    }
}

/// „Das bleibt so“: vor dem Vorschlag angetippt. Schritte dieser Art kommen nie in Vorschlag und Einkaufsliste.
enum Keep: String, CaseIterable, Identifiable {
    case floor, wall, furniture
    var id: String { rawValue }
    var title: String { T("keep.\(rawValue)") }
    /// Art der Schritte, die dadurch wegfallen (`Change.kind`).
    var changeKind: String {
        switch self {
        case .floor: return "floor"
        case .wall: return "paint"
        case .furniture: return "furniture"
        }
    }
    /// Geht als Teil des Wunsches an die Auswertung (dort wird Englisch verstanden).
    private var wishWords: String {
        switch self {
        case .floor: return "floor"
        case .wall: return "wall colour"
        case .furniture: return "all furniture"
        }
    }

    /// Was bei diesem Vorhaben zur Wahl steht; Fassade, Garten und „Ein Teil ändern“ kennen die Wahl nicht.
    static func options(for tool: Tool) -> [Keep] {
        switch tool {
        case .room: return [.floor, .wall, .furniture]
        case .color: return [.floor, .wall]
        case .exterior, .garden, .swap: return []
        }
    }

    /// Antippen wählt oder löst. Bei „Farbe und Boden“ bleibt höchstens eines von beiden, sonst gäbe es nichts vorzuschlagen.
    static func toggle(_ item: Keep, in keeps: Set<Keep>, tool: Tool) -> Set<Keep> {
        var next = keeps
        if next.contains(item) {
            next.remove(item)
        } else {
            if tool == .color { next.removeAll() }
            next.insert(item)
        }
        return next
    }

    /// Wunsch samt dem, was bleibt; was bleibt steht vorn, damit es beim Kürzen nicht wegfällt.
    static func wish(_ keeps: Set<Keep>, _ wish: String) -> String {
        let words = allCases.filter { keeps.contains($0) }.map(\.wishWords)
        guard !words.isEmpty else { return wish }
        let line = "Do not change or replace: " + words.joined(separator: ", ") + "."
        return wish.isEmpty ? line : line + " " + wish
    }
}

extension InteriorProposal {
    /// Der Vorschlag ohne Schritte für das, was bleiben soll; die Summe rechnet sich daraus neu. Bleibt kein Schritt übrig, ist er
    /// unbrauchbar und zählt nicht als Vorschlag.
    func keeping(_ kept: Set<Keep>) -> InteriorProposal {
        guard !kept.isEmpty, isUsable else { return self }
        var copy = self
        let kinds = Set(kept.map(\.changeKind))
        copy.changes = changes.filter { !kinds.contains($0.kind) }
        for item in Keep.allCases where kept.contains(item) && !copy.keeps.contains(item.title) {
            copy.keeps.append(item.title)
        }
        if copy.changes.isEmpty {
            copy.photoProblem = Self.nothingLeft
            copy.room.summary = T("keep.nothing.text")
        }
        return copy
    }

    static let nothingLeft = "keeps"
}

/// Beispiel-Vorschlag in der Sprache der App (`qa/demo_gen.py`), für Vorschau ohne Auswertung und Bildschirmfotos.
enum DemoProposal {
    /// Antwort des Dienstes nur für automatische Bildschirmfotos (`-shotScan YES`). Sonst `nil`: Ohne erreichbaren Dienst sagt die App,
    /// dass es gerade nicht geht, und zeigt nie ein Beispiel als Vorschlag zum eigenen Foto.
    static var scanResult: Data? { UserDefaults.standard.bool(forKey: "shotScan") ? data : nil }

    static var data: Data? {
        let url = Bundle.main.url(forResource: "DemoProposal-\(AppLanguage.current)", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoProposal", withExtension: "json")
        return url.flatMap { try? Data(contentsOf: $0) }
    }
    static var proposal: InteriorProposal? { data.flatMap { try? JSONDecoder().decode(InteriorProposal.self, from: $0) } }
}

/// Vorhaben vor der Kamera (Kennungen wie im Proxy-Rezept).
enum Tool: String, CaseIterable, Identifiable {
    case room, exterior, garden, color, swap
    var id: String { rawValue }
    var title: String { T("tool.\(rawValue)") }
    /// Bei Fassade und Garten ist die Raumart schon klar.
    var asksRoomKind: Bool { self == .room || self == .color || self == .swap }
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

/// Raumarten (Kennungen wie im Proxy-Rezept, `ROOMS`).
enum RoomKind {
    static let indoor = ["living", "bedroom", "kitchen", "bathroom", "office", "kids", "dining", "hallway"]
    static let all = indoor + ["balcony", "garden", "facade", "other"]
    static func title(_ kind: String) -> String { T("room.kind.\(all.contains(kind) ? kind : "other")") }
}

/// Die 16 Stile. Eigene Namen und eigene Muster-Farben (keine Bilder anderer Apps).
enum Style: String, CaseIterable, Identifiable {
    case scandinavian, japandi, industrial, country, modern, boho, midcentury, minimal
    case classic, mediterranean, artdeco, natural, coastal, cozy, colorful, loft
    var id: String { rawValue }
    var title: String { T("style.\(rawValue)") }
    /// Raum in diesem Stil: mit KI erzeugtes Beispielbild (`marke/szenen/stilbilder.py`), überall als Beispiel beschriftet.
    var imageName: String { "Stil-\(rawValue)" }
    /// Derselbe Raum klein, damit in der Reihe nicht 16 große Bilder zugleich im Speicher liegen.
    var tileName: String { imageName + "-klein" }
    /// Drei Materialwörter je Stil, z. B. „Eiche hell · Leinen · Papierlampe“.
    var materials: String { T("style.\(rawValue).m") }
}

/// Budget-Stufen (Soll V3). 0 = frei.
/// Stufen für die −/+-Knöpfe (Stil & Budget nach gemeinsamer Wahl „Stoffregister“), zuletzt „frei“.
enum Budget: Int, CaseIterable, Identifiable {
    case b100 = 100, b200 = 200, b300 = 300, medium = 500, b800 = 800, b1000 = 1000, b1500 = 1500, large = 2000, open = 0
    var id: Int { rawValue }
    var title: String { self == .open ? T("budget.open") : rawValue.euro }
}

/// Ein Raum mit Foto, Vorschlag und Fahrplan, gespeichert auf diesem iPhone.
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
    /// Neuester Stand während der Arbeit: ersetzt in der Anzeige das erste Foto. Fehlt in älteren Räumen.
    @Attribute(.externalStorage) var currentPhoto: Data?
    var proposalData: Data?
    /// Erledigte Schritte des Fahrplans (Indizes in `proposal.changes`), z. B. "0,2".
    var doneRaw: String = ""
    var finishedAt: Date?
    /// Zuletzt bearbeitet (Schritt abgehakt oder wieder geöffnet); für „Weiterarbeiten“ auf der Startseite.
    /// Optional, damit vorhandene Räume ohne Umzug weiter geladen werden.
    var editedAt: Date?
    /// Farbprobe: das eigene Foto mit neuer Wandfarbe und die Angaben, um sie weiter zu bearbeiten.
    @Attribute(.externalStorage) var previewPhoto: Data?
    var paintData: Data?
    /// Stellprobe: Maße des Raums und Möbel als Grundriss.
    var layoutData: Data?
    /// Aus einem Beispiel-Ergebnis entstanden (nur in älteren Fassungen möglich): wird als Beispiel beschriftet.
    var isExample: Bool = false

    init(name: String, tool: Tool, style: Style?, budget: Int, photo: Data?, proposal: InteriorProposal) {
        self.name = name
        self.toolRaw = tool.rawValue
        self.styleRaw = style?.rawValue ?? ""
        self.budget = budget
        self.photo = photo
        self.proposalData = try? JSONEncoder().encode(proposal)
    }

    var proposal: InteriorProposal? {
        get { proposalData.flatMap { try? JSONDecoder().decode(InteriorProposal.self, from: $0) } }
        set { if let newValue, let data = try? JSONEncoder().encode(newValue) { proposalData = data } }
    }
    var paint: PaintDraft? {
        get { paintData.flatMap { try? JSONDecoder().decode(PaintDraft.self, from: $0) } }
        set { paintData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var layout: RoomPlan? {
        get { layoutData.flatMap { try? JSONDecoder().decode(RoomPlan.self, from: $0) } }
        set { layoutData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var tool: Tool { Tool(rawValue: toolRaw) ?? .room }
    var style: Style? { Style(rawValue: styleRaw) }

    var done: Set<Int> {
        get { Set(doneRaw.split(separator: ",").compactMap { Int($0) }) }
        set {
            doneRaw = newValue.sorted().map(String.init).joined(separator: ",")
            editedAt = Date()
        }
    }

    var stepCount: Int { proposal?.changes.count ?? 0 }
    var nextIndex: Int? { proposal.flatMap { p in p.changes.indices.first { !done.contains($0) } } }
    var isFinished: Bool { afterPhoto != nil && nextIndex == nil }
    /// Zeitpunkt der letzten Arbeit am Raum (ohne Bearbeitung: Anlage).
    var lastWorkedAt: Date { editedAt ?? createdAt }
}

extension SavedRoom {
    /// Raum von Hand anlegen, ohne Foto-Auswertung: eigene Schritte, Farbprobe und Stellprobe gehen genauso.
    static func manual(name: String, kind: String, budget: Int, photo: Data?) -> SavedRoom {
        let proposal = InteriorProposal(
            isSpace: true, photoProblem: "none",
            room: InteriorProposal.Room(kind: kind, size: "medium", light: "medium", summary: ""),
            keeps: [], styleTitle: "", idea: "", palette: [], changes: [], avoid: "", renterNote: "")
        let tool: Tool = kind == "facade" ? .exterior : (kind == "garden" || kind == "balcony" ? .garden : .room)
        return SavedRoom(name: name, tool: tool, style: nil, budget: budget, photo: photo, proposal: proposal)
    }

    func addStep(_ change: InteriorProposal.Change) {
        guard var value = proposal else { return }
        value.changes.append(change)
        proposal = value
        finishedAt = nil
        editedAt = Date()
    }

    func replaceStep(at index: Int, with change: InteriorProposal.Change) {
        guard var value = proposal, value.changes.indices.contains(index) else { return }
        value.changes[index] = change
        proposal = value
        editedAt = Date()
    }

    /// Entfernt einen Schritt; die Haken der späteren Schritte rücken mit.
    func removeStep(at index: Int) {
        guard var value = proposal, value.changes.indices.contains(index) else { return }
        value.changes.remove(at: index)
        proposal = value
        done = Set(done.filter { $0 != index }.map { $0 > index ? $0 - 1 : $0 })
    }

    /// Schritt abhaken oder wieder öffnen. Gibt zurück, ob er jetzt erledigt ist.
    @discardableResult
    func toggleStep(_ index: Int) -> Bool {
        var next = done
        let isDone = !next.contains(index)
        if isDone { next.insert(index) } else { next.remove(index) }
        done = next
        finishedAt = isFinished ? (finishedAt ?? Date()) : nil
        return isDone
    }

    /// Vor dem Abhaken nach dem bezahlten Preis fragen: nur bei Schritten, die etwas kosten und noch keinen haben.
    func asksForPrice(_ index: Int) -> Bool {
        guard let change = step(at: index) else { return false }
        return change.isPurchase && change.paid == nil
    }

    /// Bezahlten Preis festhalten; ohne Angabe bleibt es bei der Schätzung. Gekauft ist die Sache in beiden Fällen.
    func recordPrice(_ amount: Int?, at index: Int) {
        guard var change = step(at: index) else { return }
        change.bought = true
        if let amount { change.paid = amount }
        replaceStep(at: index, with: change)
    }

    /// Die Schritte so, als wäre dieser Preis schon festgehalten; ändert den Raum nicht.
    func changes(paying amount: Int?, at index: Int) -> [InteriorProposal.Change] {
        var list = proposal?.changes ?? []
        guard list.indices.contains(index) else { return list }
        list[index].bought = true
        if let amount { list[index].paid = amount }
        return list
    }

    /// Gelöscht, während etwas noch lud: Der Raum lässt sich nicht mehr beschreiben.
    var isGone: Bool { isDeleted || modelContext == nil }

    /// Erstes Foto oder Foto vom fertigen Raum. Ein Bild aus der Cloud lädt manchmal lange; ist der Raum inzwischen gelöscht, passiert nichts.
    @discardableResult
    func attach(photo data: Data, isAfter: Bool) -> Bool {
        guard !isGone else { return false }
        if isAfter { afterPhoto = data } else { photo = data }
        editedAt = Date()
        return true
    }

    /// Neues Foto vom Stand der Arbeit. Die Farbprobe lag auf dem alten Foto und entfällt; Farbton und Liter bleiben am Schritt stehen.
    /// `keepsSpots`: Das Foto zeigt denselben Ausschnitt, die Nummern sitzen also weiter richtig.
    func updateProgress(photo data: Data, keepsSpots: Bool = true) {
        if !keepsSpots, var value = proposal {
            for index in value.changes.indices { value.changes[index].spot = nil }
            proposal = value
        }
        currentPhoto = data
        previewPhoto = nil
        if var draft = paint {
            draft.points = []
            paint = draft
        }
        editedAt = Date()
    }

    /// Selbst eingetragene Ausgaben.
    var paidTotal: Int { budgetStand.paid }
    var budgetStand: BudgetStand { BudgetStand(changes: proposal?.changes ?? [], done: done, budget: budget) }

    /// Geschätzte Kosten für alles, was noch nicht gekauft und nicht erledigt ist.
    var openCost: (min: Int, max: Int) {
        let stand = budgetStand
        return (stand.openLow, stand.openHigh)
    }
}

extension InteriorProposal {
    /// Preisspanne als Text: „150–300 €“, ein Betrag, wenn beide gleich sind, „kostenlos“ bei 0.
    static func rangeText(_ low: Int, _ high: Int) -> String {
        if high <= 0 { return T("price.free") }
        if low == high { return high.euro }
        return Money.range(PriceEstimate(low: Double(low), typical: Double(low), high: Double(high)), locale: AppLanguage.locale)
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
