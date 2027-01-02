import CoreGraphics
import Foundation

/// Gerechnete Bilder der Allergene für die neue Gestaltung (`food_art.html`): ganzes Lebensmittel und Krümel. Wo ein Motiv
/// nicht klar zu erkennen ist (Sellerie, eigene Einträge außer Kiwi), steht eine neutrale Scheibe. Der Name steht immer dabei.
struct FoodItem: Identifiable, Equatable {
    let id: String
    let name: String
    /// Bildname in `Assets.xcassets/Food`; `nil` = neutrale Scheibe.
    let image: String?

    /// Alles, wonach für diese Person gesucht wird: Hauptallergene, dann eigene Einträge.
    static func all(_ profile: AllergyProfile) -> [FoodItem] {
        let main: [FoodItem] = profile.allergens.map { allergen -> FoodItem in
            FoodItem(id: allergen.rawValue, name: allergen.shortTitle, image: image(allergen, trace: false))
        }
        let own: [FoodItem] = profile.custom.map { entry -> FoodItem in
            FoodItem(id: "custom:" + entry, name: AllergyProfile.displayName(entry), image: ownImage(entry, trace: false))
        }
        return main + own
    }

    /// Ein Treffer im Ergebnis: enthalten und möglich als Ganzes, Spur als Krümel.
    static func of(_ hit: Hit) -> FoodItem {
        let trace: Bool = hit.status == .traces
        let name: String = HitList.shortName(hit)
        let picture: String? = hit.allergen.map { image($0, trace: trace) } ?? ownImage(hit.title, trace: trace)
        return FoodItem(id: hit.id, name: name, image: picture)
    }

    static func image(_ allergen: Allergen, trace: Bool) -> String? {
        guard allergen != .celery else { return nil }
        // Erdnusskrümel waren nicht zu erkennen: auch bei „Spur“ die ganze Nuss in der Schale. Die Stufe steht über dem Bild.
        if allergen == .peanuts { return "food_peanuts" }
        return "food_" + allergen.rawValue + (trace ? "_trace" : "")
    }

    /// Muschelkrümel sind fast schwarz und gingen im Dunkeln ohne Scheibe unter; alle anderen Bilder sind hell genug.
    static func darkLift(_ image: String) -> Double {
        image == "food_molluscs_trace" ? 0.25 : 0
    }

    /// Kiwi heißt in allen acht Sprachen fast gleich. Die Frucht ist gelb mit brauner Schale: Grün hieße hier „gut“.
    static func ownImage(_ entry: String, trace: Bool) -> String? {
        let names: Set<String> = ["kiwi", "kiwis", "kiwifruit", "kiwi fruit"]
        guard names.contains(Matching.key(entry)) else { return nil }
        return trace ? "food_kiwi_trace" : "food_kiwi"
    }

    /// Auf der Startseite höchstens vier Motive; der Rest steht als „+n“ da.
    static let maxOnStart = 4

    static func onStart(_ items: [FoodItem]) -> (shown: [FoodItem], more: Int) {
        (Array(items.prefix(maxOnStart)), max(0, items.count - maxOnStart))
    }
}

/// Maße des Felds auf der Startseite: Kamera-Kreis in der Mitte, bis zu vier Lebensmittel mit Namen außen herum.
struct StartField: Equatable {
    let width: CGFloat
    let isCompact: Bool
    let count: Int

    var height: CGFloat {
        if count == 0 { return 2 * ring + 8 }
        return isCompact ? 236 : 282
    }
    /// Radius des Knopfs und des hellen Rings darum.
    var radius: CGFloat { isCompact ? min(82, width * 0.22) : min(101, width * 0.24) }
    var ring: CGFloat { radius + (isCompact ? 7 : 9) }
    var center: CGPoint {
        if count == 0 { return CGPoint(x: width / 2, y: height / 2) }
        return CGPoint(x: width / 2, y: isCompact ? 131 : 145)
    }
    /// Breite links und rechts vom Kreis, 8 Punkt vom Rand.
    var columnWidth: CGFloat { max(44, width / 2 - ring - 10) }
    var foodSize: CGFloat {
        let wanted: CGFloat = isCompact ? 74 : 92
        return min(wanted, count <= 2 ? columnWidth : wanted)
    }
    var labelHeight: CGFloat { isCompact ? 20 : 23 }

    /// Mitte des Lebensmittels: bei einem oder zweien neben dem Kreis, sonst in den Ecken.
    func foodCenter(_ index: Int) -> CGPoint {
        let isRight: Bool = index % 2 == 1
        let inset: CGFloat = count <= 2 ? 8 + columnWidth / 2 : 10 + foodSize / 2
        let x: CGFloat = isRight ? width - inset : inset
        if count <= 2 { return CGPoint(x: x, y: center.y - labelHeight / 2) }
        let top: CGFloat = foodSize / 2 + 2
        let bottom: CGFloat = height - labelHeight - 4 - foodSize / 2
        return CGPoint(x: x, y: index < 2 ? top : bottom)
    }

    /// Feld des Namens unter dem Lebensmittel; es liegt immer ganz neben dem Kreis.
    func labelBox(_ index: Int) -> CGRect {
        let food: CGPoint = foodCenter(index)
        let isRight: Bool = index % 2 == 1
        let x: CGFloat = isRight ? width - 8 - columnWidth : 8
        return CGRect(x: x, y: food.y + foodSize / 2 + 2, width: columnWidth, height: labelHeight)
    }

    func foodBox(_ index: Int) -> CGRect {
        let food: CGPoint = foodCenter(index)
        return CGRect(x: food.x - foodSize / 2, y: food.y - foodSize / 2, width: foodSize, height: foodSize)
    }

    /// Platz für „+n“ über dem Kreis.
    var moreCenter: CGPoint { CGPoint(x: width / 2, y: center.y - ring - 16) }
}

/// Welche Fläche das Ergebnis in der neuen Gestaltung zeigt. „Kein Treffer“ und „unklar“ sind nie leer.
enum ResultPlate: Equatable {
    /// Treffer mit Bild, Name und Stufe.
    case foods
    /// Fragezeichen: unlesbar, unklar oder noch keine Allergene gewählt.
    case question
    /// Neutrales Feld mit den gesuchten Lebensmitteln auf grauen Scheiben mit Lupe, nie grün; „keine Garantie“ steht in der Überschrift.
    case noHit

    static func of(_ verdict: Verdict) -> ResultPlate {
        if !verdict.hits.isEmpty { return .foods }
        return verdict.level == .nothingFound ? .noHit : .question
    }

    /// „Besseres Foto machen“ statt „Nächstes Produkt“: Liste nicht ganz lesbar oder Urteil unklar.
    static func asksForBetterPhoto(_ verdict: Verdict, readable: Readability) -> Bool {
        if readable != .full { return true }
        return verdict.level == .unclear && !verdict.profileEmpty
    }
}

/// Ein Bereich des Tellers: alle Treffer einer Stufe. Jeder Treffer steht in genau einem Bereich, keiner fehlt.
struct PlateZone: Identifiable, Equatable {
    let status: FindingStatus
    let hits: [Hit]
    var id: FindingStatus { status }

    /// Enthalten oben, dann Spur, dann möglich; leere Stufen entfallen.
    static func all(_ verdict: Verdict) -> [PlateZone] {
        let zones: [PlateZone] = [PlateZone(status: .contains, hits: verdict.contains),
                                  PlateZone(status: .traces, hits: verdict.traces),
                                  PlateZone(status: .possible, hits: verdict.possible)]
        return zones.filter { !$0.hits.isEmpty }
    }

    /// Farbe des Felds: rot, was zu meiden ist, sonst Bernstein.
    func tone(tracesMatter: Bool) -> VerdictTone {
        status == .contains || tracesMatter ? .avoid : .caution
    }

    static func longestWord(_ name: String) -> Int {
        name.split(separator: " ").map(\.count).max() ?? 0
    }

    /// Ein einzelnes langes Wort wird kleiner gesetzt statt mitten im Wort getrennt.
    static func lines(_ name: String, most: Int) -> Int {
        name.contains(" ") ? most : 1
    }
}

/// Maße der Felder je Breite der Seite. Die Schrift folgt den Textstilen.
struct PlatePlan: Equatable {
    /// Ab dieser Breite.
    let room: CGFloat
    /// Zwei Treffer nebeneinander.
    let picture: CGFloat
    /// Ein Treffer allein.
    let single: CGFloat
    /// Scheibe der gesuchten Lebensmittel bei „Kein Treffer“ (das Bild darin ist kleiner): bis zu drei nebeneinander, mit „+n“ kleiner.
    let searched: CGFloat
    let searchedMany: CGFloat
    /// Luft oben und unten im Feld.
    let edge: CGFloat

    static let corner: CGFloat = 24
    static let zoneGap: CGFloat = 8
    static let rowGap: CGFloat = 4
    static let nameGap: CGFloat = 2

    static let large = PlatePlan(room: 378, picture: 124, single: 136, searched: 114, searchedMany: 92, edge: 14)
    static let medium = PlatePlan(room: 345, picture: 104, single: 128, searched: 102, searchedMany: 84, edge: 14)
    static let small = PlatePlan(room: 280, picture: 68, single: 100, searched: 66, searchedMany: 62, edge: 10)
    static let all: [PlatePlan] = [large, medium, small]

    /// Mehr als zwei Treffer einer Stufe: Raster, bei vielen kleiner.
    static func gridPicture(count: Int) -> CGFloat { count > 6 ? 60 : 76 }

    /// Höhe eines Felds mit zwei Treffern bei normaler Schrift und einzeiligen Namen.
    var pairHeight: CGFloat { edge * 2 + PlatePlan.lineHeight * 2 + PlatePlan.rowGap + PlatePlan.nameGap + picture }
    var singleHeight: CGFloat { edge * 2 + single }
    /// Zeile in „headline“ bei normaler Schrift.
    static let lineHeight: CGFloat = 22
}
