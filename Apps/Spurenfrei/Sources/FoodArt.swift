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
    /// Gestrichelter Kreis mit den gesuchten Lebensmitteln, nie grün; „keine Garantie“ steht in der Überschrift.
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

    /// Höchstens zwei nebeneinander.
    var rows: [[Hit]] {
        stride(from: 0, to: hits.count, by: 2).map { start -> [Hit] in
            Array(hits[start..<min(start + 2, hits.count)])
        }
    }

    /// Rund, wenn alles lesbar hineinpasst: eine Stufe mit bis zu vier oder zwei Stufen mit je bis zu zwei Treffern und kurzen
    /// Namen. Sonst dieselbe Fläche als Tafel, die mitwächst.
    static func isRound(_ zones: [PlateZone]) -> Bool {
        guard zones.count == 1 || zones.count == 2 else { return false }
        let limit: Int = zones.count == 1 ? 4 : 2
        guard zones.allSatisfy({ $0.hits.count <= limit }) else { return false }
        let names: [String] = zones.flatMap(\.hits).map { HitList.shortName($0) }
        return names.allSatisfy { fitsRound($0) }
    }

    /// Ein Wort bis 13 Zeichen, mehrere Wörter in zwei Zeilen.
    static func fitsRound(_ name: String) -> Bool {
        let words: [Substring] = name.split(separator: " ")
        guard words.count > 1 else { return name.count <= 13 }
        return name.count <= 17 && longestWord(name) <= 9
    }

    static func longestWord(_ name: String) -> Int {
        name.split(separator: " ").map(\.count).max() ?? 0
    }

    /// Ein einzelnes langes Wort wird kleiner gesetzt statt mitten im Wort getrennt.
    static func lines(_ name: String, most: Int) -> Int {
        name.contains(" ") ? most : 1
    }
}

/// Maße des runden Tellers je Breite. Schrift nie unter 15 Punkt.
struct PlatePlan: Equatable {
    let diameter: CGFloat
    let picture: CGFloat
    let itemWidth: CGFloat
    let gap: CGFloat
    let nameSize: CGFloat
    let captionSize: CGFloat
    /// Halbe Höhe der Trennlinie mit dem Stufenwort darin; so weit bleiben Bilder und Namen von der Mitte weg.
    let edge: CGFloat
    /// Luft über und unter dem Teller.
    let air: CGFloat
    /// Ab dieser Breite der Seite.
    let room: CGFloat

    static let border: CGFloat = 4
    static let nameGap: CGFloat = 2
    static let rowGap: CGFloat = 4

    static let large = PlatePlan(diameter: 380, picture: 82, itemWidth: 104, gap: 26, nameSize: 18, captionSize: 19, edge: 15, air: 14,
                                 room: 380)
    static let medium = PlatePlan(diameter: 326, picture: 64, itemWidth: 94, gap: 14, nameSize: 17, captionSize: 18, edge: 14, air: 12,
                                  room: 345)
    static let small = PlatePlan(diameter: 296, picture: 52, itemWidth: 86, gap: 12, nameSize: 16, captionSize: 17, edge: 13, air: 0,
                                 room: 296)
    static let tiny = PlatePlan(diameter: 264, picture: 44, itemWidth: 78, gap: 8, nameSize: 15, captionSize: 15, edge: 12, air: 0,
                                room: 264)
    static let all: [PlatePlan] = [large, medium, small, tiny]

    /// Nur eine Reihe: kleiner Kreis, der seinen Inhalt füllt, statt eines großen mit viel leerer Fläche.
    static let rowWide = PlatePlan(diameter: 288, picture: 72, itemWidth: 96, gap: 14, nameSize: 17, captionSize: 18, edge: 14, air: 6,
                                   room: 345)
    static let rowSmall = PlatePlan(diameter: 232, picture: 60, itemWidth: 80, gap: 8, nameSize: 16, captionSize: 17, edge: 13, air: 0,
                                    room: 232)
    static let oneRow: [PlatePlan] = [rowWide, rowSmall]

    /// Maße zum Inhalt, das größte zuerst.
    static func fitting(_ zones: [PlateZone]) -> [PlatePlan] {
        zones.count == 1 && zones[0].rows.count == 1 ? oneRow : all
    }

    /// Bilder bei nur einer Stufe: eine Reihe groß, zwei Reihen etwas kleiner.
    func singlePicture(rows: Int) -> CGFloat { rows == 1 ? picture * 1.25 : picture * 0.85 }
    /// Halbe Breite einer Reihe mit zwei Lebensmitteln.
    var halfRow: CGFloat { itemWidth + gap / 2 }

    /// Halbe Breite des Kreises innen in dieser Höhe über oder unter der Mitte.
    func halfChord(at height: CGFloat) -> CGFloat {
        let inner: CGFloat = diameter / 2 - PlatePlan.border
        let rest: CGFloat = inner * inner - height * height
        return rest > 0 ? rest.squareRoot() : 0
    }
}
