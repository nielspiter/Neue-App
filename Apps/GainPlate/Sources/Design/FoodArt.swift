import SwiftUI

/// GP-0373: gezeichnete Speisen auf dem Teller. Steht überall, wo es kein eigenes Foto gibt (Rezepte, Wochenplan, Suche),
/// statt eines Bestecksymbols: Man erkennt das Gericht am Bild. Alles selbst gezeichnet, keine fremden Bilder.
/// Woraus gezeichnet wird: bei Gerichten der App aus den Zutaten, sonst aus Wörtern im Namen; ohne Treffer bleibt der
/// Teller leer (nichts wird erfunden).
enum FoodArt {
    enum Kind: String, CaseIterable, Equatable {
        // Unterlage, füllt den Teller
        case pasta, rice, grains, sauce, cream, cocoa
        // Beilagen, liegen oben auf
        case bread, potato, egg, cheese, meat, fish, tofu, beans, greens, tomato, carrot, cucumber, mushroom
        case berries, banana, apple, nuts

        var isBase: Bool {
            switch self {
            case .pasta, .rice, .grains, .sauce, .cream, .cocoa: return true
            default: return false
            }
        }
    }

    /// So viele Beilagen höchstens, damit das kleine Bild ruhig bleibt.
    static let topLimit = 3

    // MARK: Aus Zutaten (Gerichte der App)

    private static let byIngredient: [String: Kind] = [
        "apple": .apple, "avocado": .greens, "banana": .banana, "beefground10": .meat, "broccoli": .greens,
        "carrot": .carrot, "chickenbreast": .meat, "chickpeascanned": .beans, "cocoa": .cocoa, "coconutmilk": .cream,
        "cod": .fish, "cottagecheese": .cream, "cottagecheesedry": .cream, "cream": .cream, "cucumber": .cucumber,
        "egg": .egg, "eggnoodlesdry": .pasta, "fishsticks": .fish, "flour": .bread, "flourtortilla": .bread,
        "frankfurter": .meat, "gouda": .cheese, "greekyogurt0": .cream, "ham": .meat, "hummus": .cream, "jam": .berries,
        "kidneybeanscanned": .beans, "lentilsdry": .beans, "milkwhole": .cream, "milletdry": .grains, "mixednuts": .nuts,
        "mozzarella": .cheese, "mushrooms": .mushroom, "oats": .grains, "pastadry": .pasta, "peanutbutter": .nuts,
        "peasfrozen": .greens, "pesto": .greens, "potatoraw": .potato, "puddingrice": .rice, "raisins": .nuts,
        "redpepper": .tomato, "ricecakes": .bread, "riceraw": .rice, "roll": .bread, "salmon": .fish, "semolina": .grains,
        "soymilk": .cream, "spinach": .greens, "strawberries": .berries, "tofufirm": .tofu, "tomato": .tomato,
        "tomatosauce": .sauce, "tunawater": .fish, "turkeybreastraw": .meat, "wwbread": .bread, "yogurtwhole": .cream,
        "zucchini": .cucumber,
        // Kurze Kennungen der Zutaten im Wochenplan (`PlanDish.ingredients`)
        "beans": .beans, "beef": .meat, "berries": .berries, "bread": .bread, "carrots": .carrot, "cheese": .cheese,
        "chicken": .meat, "chickpeas": .beans, "creamcheese": .cream, "eggs": .egg, "fishfingers": .fish, "lentils": .beans,
        "milk": .cream, "milletflakes": .grains, "nuts": .nuts, "pasta": .pasta, "peas": .greens, "peppers": .tomato,
        "potatoes": .potato, "quark": .cream, "rice": .rice, "rolls": .bread, "sausages": .meat, "skyr": .cream,
        "soydrink": .cream, "spaetzle": .pasta, "tofu": .tofu, "tomatoes": .tomato, "tuna": .fish, "wraps": .bread,
        "yoghurt": .cream
    ]

    static func kinds(ingredientIDs: [String]) -> [Kind] { tidy(ingredientIDs.compactMap { byIngredient[$0] }) }

    // MARK: Aus dem Namen (eigene Mahlzeiten)

    /// Wortanfang oder Wortende (deutsche Zusammensetzungen: „Milchreis“); kurze Wörter nur ganz.
    /// Ohne Akzente und klein geschrieben, in den acht Sprachen der App.
    private static let words: [(Kind, [String])] = [
        (.pasta, ["pasta", "nudel", "spaghetti", "noodle", "makaron", "lasagn", "penne", "fusilli", "macarron", "massa",
                  "spatzle", "gnocchi", "pates"]),
        (.rice, ["reis", "rice", "riz", "arroz", "riso", "risotto", "rijst", "ryz", "ryzem", "sushi"]),
        (.grains, ["hafer", "oat", "oats", "oatmeal", "porridge", "musli", "muesli", "granola", "avoine", "avena", "havermout", "owsian",
                   "aveia", "couscous", "quinoa", "bulgur", "hirse"]),
        (.sauce, ["suppe", "soup", "soupe", "sopa", "zuppa", "soep", "zupa", "eintopf", "curry", "chili", "bolognese",
                  "stew"]),
        (.cream, ["skyr", "joghurt", "jogurt", "yogurt", "yoghurt", "yaourt", "yogur", "iogurte", "quark", "twarog",
                  "kwark", "pudding", "shake", "smoothie"]),
        (.cocoa, ["schoko", "chocolate", "chocolat", "chocolade", "czekolad", "cioccolat", "kakao", "cocoa"]),
        (.bread, ["brot", "brotchen", "bread", "toast", "pain", "pane", "pao", "brood", "chleb", "bulka", "sandwich",
                  "wrap", "burger", "pizza", "bagel", "baguette", "kanapka"]),
        (.potato, ["kartoffel", "potato", "patata", "batata", "aardappel", "ziemniak", "pommes", "frites", "fries"]),
        (.egg, ["ei", "eier", "egg", "eggs", "oeuf", "oeufs", "huevo", "huevos", "uovo", "uova", "ovo", "ovos", "eieren",
                "jajko", "jajka", "jajecznica", "omelett", "omelet", "ruhrei"]),
        (.cheese, ["kase", "cheese", "fromage", "queso", "formaggio", "queijo", "kaas", "mozzarella", "gouda", "feta"]),
        (.meat, ["hahnchen", "huhn", "chicken", "poulet", "pollo", "frango", "kurczak", "steak", "fleisch", "rind",
                 "beef", "boeuf", "schinken", "ham", "wurst", "pute", "turkey", "schnitzel", "mieso", "wolowina", "kip",
                 "carne"]),
        (.fish, ["lachs", "salmon", "saumon", "salmone", "salmao", "zalm", "losos", "fisch", "fish", "thunfisch", "tuna",
                 "thon", "atun", "tonno", "atum", "tonijn", "tunczyk", "ryba", "sushi"]),
        (.tofu, ["tofu"]),
        (.beans, ["bohne", "bohnen", "bean", "beans", "linse", "linsen", "lentil", "lentilles", "lenteja", "kichererbse",
                  "chickpea", "fasola", "ciecierzyca", "hummus"]),
        (.greens, ["salat", "salad", "salade", "ensalada", "insalata", "salada", "salatka", "brokkoli", "broccoli",
                   "brocoli", "spinat", "spinach", "gemuse", "vegetable", "legumes", "verdura", "groente", "warzywa",
                   "avocado"]),
        (.tomato, ["tomate", "tomaten", "tomato", "pomodoro", "pomidor", "tomaat", "paprika"]),
        (.carrot, ["karotte", "mohre", "carrot", "carotte", "zanahoria", "marchew", "kurbis", "pumpkin"]),
        (.cucumber, ["gurke", "cucumber", "zucchini", "concombre", "pepino", "ogorek"]),
        (.mushroom, ["pilz", "champignon", "mushroom", "funghi", "pieczarki"]),
        (.berries, ["beere", "beeren", "berry", "berries", "fraise", "fresa", "fragola", "morango", "aardbei",
                    "truskawk", "fruits", "frutti", "jagod", "kirsch"]),
        (.banana, ["banane", "bananen", "banana", "banan", "bananem", "platano", "banaan"]),
        (.apple, ["apfel", "apple", "apples", "manzana", "jablko"]),
        (.nuts, ["nuss", "nusse", "nussen", "nut", "nuts", "noix", "nuez", "nueces", "noci", "nozes", "noten", "orzech",
                 "erdnuss", "erdnussbutter", "peanut", "mandel", "almond"])
    ]

    static func kinds(name: String) -> [Kind] {
        let plain: String = name.replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "Ł", with: "l")
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US")).lowercased()
        let tokens: [String] = plain.split(whereSeparator: { !$0.isLetter }).map(String.init)
        var found: [Kind] = []
        for token in tokens {
            for (kind, list) in words where !found.contains(kind) {
                if list.contains(where: { matches(token, $0) }) { found.append(kind) }
            }
        }
        return tidy(found)
    }

    static func matches(_ token: String, _ word: String) -> Bool {
        if word.count <= 3 { return token == word }
        if word.count == 4 { return token == word || token.hasPrefix(word) || (token.count > 6 && token.hasSuffix(word)) }
        return token.hasPrefix(word) || token.hasSuffix(word)
    }

    /// Eine Unterlage (die sättigende zuerst; Soße auf Nudeln oder Reis bleibt als Klecks) und höchstens drei Beilagen.
    static func tidy(_ raw: [Kind]) -> [Kind] {
        var unique: [Kind] = []
        for kind in raw where !unique.contains(kind) { unique.append(kind) }
        let order: [Kind] = [.pasta, .rice, .grains, .sauce, .cocoa, .cream]
        guard let base: Kind = order.first(where: { unique.contains($0) }) else {
            return Array(unique.prefix(topLimit))
        }
        var tops: [Kind] = unique.filter { !$0.isBase }
        // Brot oder Kartoffeln sind die Hauptsache: ein Löffel Quark oder Milch macht daraus keinen Brei.
        let solid: Bool = tops.contains(.bread) || tops.contains(.potato)
        if solid, base == .cream { return Array(tops.prefix(topLimit)) }
        let sauced: Bool = (base == .pasta || base == .rice) && unique.contains(.sauce)
        tops = Array(tops.prefix(sauced ? topLimit - 1 : topLimit))
        return [base] + (sauced ? [.sauce] : []) + tops
    }
}

/// Der gezeichnete Teller von oben: Porzellan mit Rand, darauf die Speise. Farben der Speisen gelten hell und dunkel.
struct FoodPlateArt: View {
    let kinds: [FoodArt.Kind]
    /// Gleicher Name, gleiche Zeichnung.
    var seed: String = ""

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let porcelain: Color = style.porcelain
        let well: Color = style.porcelainWell
        let edge: Color = style.cardBorder.color
        Canvas { context, size in
            let side: CGFloat = min(size.width, size.height)
            guard side > 0 else { return }
            var canvas: GraphicsContext = context
            canvas.translateBy(x: (size.width - side) / 2, y: (size.height - side) / 2)
            canvas.scaleBy(x: side / 100, y: side / 100)
            let plate = Path(ellipseIn: CGRect(x: 1, y: 1, width: 98, height: 98))
            canvas.fill(plate, with: .color(porcelain))
            canvas.stroke(plate, with: .color(edge), lineWidth: 1.6)
            canvas.fill(Path(ellipseIn: CGRect(x: 11, y: 11, width: 78, height: 78)), with: .color(well))
            if kinds.isEmpty {
                canvas.stroke(Path(ellipseIn: CGRect(x: 11, y: 11, width: 78, height: 78)), with: .color(edge), lineWidth: 1.2)
            } else {
                var painter = FoodPainter(seed: seed)
                painter.draw(kinds, in: &canvas)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Zeichnet auf einer Fläche von 100 × 100 Punkten; der Zufall ist fest an den Namen gebunden.
private struct FoodPainter {
    private var state: UInt64

    init(seed: String) {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in seed.utf8 { hash = (hash ^ UInt64(byte)) &* 1_099_511_628_211 }
        state = hash
    }

    private mutating func next() -> CGFloat {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return CGFloat((state >> 33) % 10_000) / 10_000
    }

    private static func rgb(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    /// Grundton und Zeichnung je Speise.
    private static func colors(_ kind: FoodArt.Kind) -> (Color, Color) {
        switch kind {
        case .pasta: return (rgb(0xF0CC72), rgb(0xD9AE4C))
        case .rice: return (rgb(0xF4EDDC), rgb(0xDDD0B4))
        case .grains: return (rgb(0xE9D3A3), rgb(0xD2B477))
        case .sauce: return (rgb(0xC9472D), rgb(0xE06A48))
        case .cream: return (rgb(0xFBF8F0), rgb(0xE4DAC4))
        case .cocoa: return (rgb(0x6B432C), rgb(0x8A5C40))
        case .bread: return (rgb(0xD19A58), rgb(0xF0D6A8))
        case .potato: return (rgb(0xF1D27A), rgb(0xDDB957))
        case .egg: return (rgb(0xFFFFFF), rgb(0xF4B731))
        case .cheese: return (rgb(0xF5C64B), rgb(0xDDA52A))
        case .meat: return (rgb(0xB5673B), rgb(0x8A4626))
        case .fish: return (rgb(0xF2936F), rgb(0xF9C2A8))
        case .tofu: return (rgb(0xF6E7C1), rgb(0xD9B878))
        case .beans: return (rgb(0x8C3B2E), rgb(0xB0604F))
        case .greens: return (rgb(0x5E9E4C), rgb(0x3F7D36))
        case .tomato: return (rgb(0xD9462F), rgb(0xF08B6F))
        case .carrot: return (rgb(0xF08A2C), rgb(0xD06C12))
        case .cucumber: return (rgb(0x7DB35C), rgb(0xDCEBC2))
        case .mushroom: return (rgb(0xD9C3A5), rgb(0xA98A66))
        case .berries: return (rgb(0xC22F4E), rgb(0x8A1C3A))
        case .banana: return (rgb(0xF6DE94), rgb(0xD4AE4C))
        case .apple: return (rgb(0xC8D96F), rgb(0xF7F6DC))
        case .nuts: return (rgb(0xA97444), rgb(0x7F5330))
        }
    }

    mutating func draw(_ kinds: [FoodArt.Kind], in canvas: inout GraphicsContext) {
        let base: FoodArt.Kind? = kinds.first(where: { $0.isBase })
        let sauced: Bool = base != .sauce && kinds.contains(.sauce)
        let tops: [FoodArt.Kind] = kinds.filter { !$0.isBase }
        if let base { drawBase(base, in: canvas) }
        if sauced {
            let tint: (Color, Color) = Self.colors(.sauce)
            canvas.fill(Path(ellipseIn: CGRect(x: 32, y: 33, width: 37, height: 34)), with: .color(tint.0))
        }
        let count: Int = tops.count
        let distance: CGFloat = count == 1 ? (base == nil ? 0 : 5) : 18
        let scale: CGFloat = count == 1 ? 1.55 : (count == 2 ? 1.25 : 1.06)
        for (index, kind) in tops.enumerated() {
            let turn: CGFloat = CGFloat(index) / CGFloat(max(count, 1)) * 2 * .pi - 1.2 + (next() - 0.5) * 0.4
            let center = CGPoint(x: 50 + cos(turn) * distance, y: 50 + sin(turn) * distance)
            var local: GraphicsContext = canvas
            local.translateBy(x: center.x, y: center.y)
            local.scaleBy(x: scale, y: scale)
            drawTop(kind, in: local)
        }
    }

    private mutating func drawBase(_ kind: FoodArt.Kind, in canvas: GraphicsContext) {
        let tint: (Color, Color) = Self.colors(kind)
        let area = Path(ellipseIn: CGRect(x: 14, y: 14, width: 72, height: 72))
        canvas.fill(area, with: .color(tint.0))
        var inner: GraphicsContext = canvas
        inner.clip(to: area)
        switch kind {
        case .pasta:
            for _ in 0..<13 {
                let point: CGPoint = spot(28)
                let radius: CGFloat = 7 + next() * 8
                inner.stroke(circle(point, radius), with: .color(tint.1), lineWidth: 2)
            }
        case .rice, .grains:
            for _ in 0..<60 {
                let point: CGPoint = spot(35)
                var grain: GraphicsContext = inner
                grain.translateBy(x: point.x, y: point.y)
                grain.rotate(by: .degrees(Double(next()) * 180))
                let height: CGFloat = kind == .rice ? 2.4 : 4.2
                grain.fill(Path(ellipseIn: CGRect(x: -3.2, y: -height / 2, width: 6.4, height: height)), with: .color(tint.1))
            }
        default:
            // Cremig: ein ruhiger Löffelschwung.
            var swirl = Path()
            swirl.addArc(center: CGPoint(x: 50, y: 50), radius: 25, startAngle: .degrees(150), endAngle: .degrees(330),
                         clockwise: false)
            inner.stroke(swirl, with: .color(tint.1), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
        }
    }

    private mutating func drawTop(_ kind: FoodArt.Kind, in canvas: GraphicsContext) {
        let tint: (Color, Color) = Self.colors(kind)
        var local: GraphicsContext = canvas
        switch kind {
        case .meat, .fish:
            local.rotate(by: .degrees(-30 + Double(next()) * 50))
            var shape = Path()
            shape.move(to: CGPoint(x: -17, y: 2))
            shape.addCurve(to: CGPoint(x: 3, y: -11), control1: CGPoint(x: -18, y: -9), control2: CGPoint(x: -6, y: -12))
            shape.addCurve(to: CGPoint(x: 17, y: 3), control1: CGPoint(x: 12, y: -10), control2: CGPoint(x: 19, y: -6))
            shape.addCurve(to: CGPoint(x: -4, y: 11), control1: CGPoint(x: 15, y: 11), control2: CGPoint(x: 5, y: 12))
            shape.addCurve(to: CGPoint(x: -17, y: 2), control1: CGPoint(x: -13, y: 10), control2: CGPoint(x: -16, y: 9))
            shape.closeSubpath()
            local.fill(shape, with: .color(tint.0))
            for x in [CGFloat(-8), 0, 8] {
                var line = Path()
                line.move(to: CGPoint(x: x - 2, y: -6))
                line.addLine(to: CGPoint(x: x + 3, y: 6))
                local.stroke(line, with: .color(tint.1), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
        case .egg:
            let white = Path(ellipseIn: CGRect(x: -13, y: -12, width: 26, height: 24))
            local.fill(white, with: .color(tint.0))
            local.stroke(white, with: .color(Self.rgb(0xE2D8C2)), lineWidth: 1)
            local.fill(circle(.zero, 5.8), with: .color(tint.1))
        case .bread:
            local.rotate(by: .degrees(Double(next()) * 40 - 20))
            local.fill(Path(roundedRect: CGRect(x: -14, y: -13, width: 28, height: 26), cornerRadius: 8), with: .color(tint.0))
            local.fill(Path(roundedRect: CGRect(x: -11, y: -10, width: 22, height: 20), cornerRadius: 6), with: .color(tint.1))
        case .cheese:
            local.rotate(by: .degrees(Double(next()) * 60))
            var wedge = Path()
            wedge.move(to: CGPoint(x: -11, y: 9))
            wedge.addLine(to: CGPoint(x: 12, y: 8))
            wedge.addLine(to: CGPoint(x: -6, y: -11))
            wedge.closeSubpath()
            local.fill(wedge, with: .color(tint.0))
            local.stroke(wedge, with: .color(tint.1), style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
        case .greens:
            for index in 0..<7 {
                let turn: CGFloat = CGFloat(index) / 7 * 2 * .pi
                local.fill(circle(CGPoint(x: cos(turn) * 7, y: sin(turn) * 7), 5.6),
                           with: .color(index % 2 == 0 ? tint.1 : tint.0))
            }
            local.fill(circle(.zero, 5), with: .color(tint.0))
        case .tofu:
            for (index, offset) in [CGPoint(x: -7, y: -5), CGPoint(x: 6, y: -6), CGPoint(x: 0, y: 6)].enumerated() {
                var cube: GraphicsContext = local
                cube.translateBy(x: offset.x, y: offset.y)
                cube.rotate(by: .degrees(Double(index) * 23 - 15))
                let box = Path(roundedRect: CGRect(x: -5.5, y: -5.5, width: 11, height: 11), cornerRadius: 2)
                cube.fill(box, with: .color(tint.0))
                cube.stroke(box, with: .color(tint.1), lineWidth: 1.4)
            }
        default:
            drawPieces(kind, tint: tint, in: local)
        }
    }

    /// Viele kleine Stücke (Beeren, Nüsse, Scheiben), in einer Spirale dicht beieinander.
    private func drawPieces(_ kind: FoodArt.Kind, tint: (Color, Color), in canvas: GraphicsContext) {
        let plan: (count: Int, radius: CGFloat, flat: CGFloat, dot: CGFloat)
        switch kind {
        case .berries: plan = (7, 4.6, 1, 0.3)
        case .nuts: plan = (7, 4, 0.68, 0.3)
        case .beans: plan = (9, 3.9, 0.66, 0.3)
        case .banana: plan = (5, 6, 1, 0.45)
        case .potato: plan = (5, 6.6, 0.86, 0)
        case .tomato: plan = (4, 6.4, 1, 0.5)
        case .carrot: plan = (6, 4.8, 1, 0.45)
        case .cucumber: plan = (5, 6, 1, 0.74)
        case .mushroom: plan = (4, 6, 0.8, 0.4)
        default: plan = (5, 5.6, 0.8, 0.6)
        }
        for index in 0..<plan.count {
            let turn: CGFloat = CGFloat(index) * 2.4
            let away: CGFloat = (CGFloat(index) / CGFloat(plan.count)).squareRoot() * 13
            var piece: GraphicsContext = canvas
            piece.translateBy(x: cos(turn) * away, y: sin(turn) * away)
            piece.rotate(by: .radians(Double(turn)))
            let height: CGFloat = plan.radius * plan.flat
            let shape = Path(ellipseIn: CGRect(x: -plan.radius, y: -height, width: plan.radius * 2, height: height * 2))
            piece.fill(shape, with: .color(tint.0))
            piece.stroke(shape, with: .color(tint.1.opacity(0.55)), lineWidth: 0.8)
            if plan.dot > 0 { piece.fill(circle(.zero, plan.radius * plan.dot), with: .color(tint.1)) }
        }
    }

    private mutating func spot(_ radius: CGFloat) -> CGPoint {
        let turn: CGFloat = next() * 2 * .pi
        let away: CGFloat = next().squareRoot() * radius
        return CGPoint(x: 50 + cos(turn) * away, y: 50 + sin(turn) * away)
    }

    private func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}

extension SurfaceStyle {
    /// GP-0373: Porzellan des Tellers und seine Mulde (eine Spur dunkler als der Rand).
    var porcelain: Color { card.color }
    var porcelainWell: Color { background.color.opacity(0.55) }
}

/// GP-0373: mehrere Zeilen einer Liste als eine Karte: außen eine Kante, dazwischen nur eine feine Linie.
/// Ersetzt „jede Zeile eine eigene Karte“; Wischen und langes Drücken bleiben je Zeile.
struct SurfaceListSegment: ViewModifier {
    let isFirst: Bool
    let isLast: Bool
    /// Beginn der Trennlinie (hinter dem Bild).
    var dividerInset: CGFloat = 0

    func body(content: Content) -> some View {
        let style = SurfaceStyle.current
        let shape = UnevenRoundedRectangle(topLeadingRadius: isFirst ? style.cardRadius : 0,
                                           bottomLeadingRadius: isLast ? style.cardRadius : 0,
                                           bottomTrailingRadius: isLast ? style.cardRadius : 0,
                                           topTrailingRadius: isFirst ? style.cardRadius : 0, style: .continuous)
        return content
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(style.card.color))
            .overlay(SegmentEdge(isFirst: isFirst, isLast: isLast, radius: style.cardRadius)
                .stroke(style.cardBorder.color, lineWidth: 1))
            .overlay(alignment: .top) {
                if !isFirst {
                    Rectangle().fill(style.cardBorder.color).frame(height: 1).padding(.leading, dividerInset)
                }
            }
            .contentShape(Rectangle())
    }
}

/// Außenkante eines Abschnitts: Seiten immer, oben und unten nur am Anfang und Ende.
private struct SegmentEdge: Shape {
    let isFirst: Bool
    let isLast: Bool
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let box: CGRect = CGRect(x: rect.minX + 0.5, y: rect.minY + (isFirst ? 0.5 : 0), width: rect.width - 1,
                                 height: rect.height - (isFirst ? 0.5 : 0) - (isLast ? 0.5 : 0))
        let r: CGFloat = min(radius, box.height / 2)
        var path = Path()
        // links von unten nach oben
        path.move(to: CGPoint(x: box.minX, y: isLast ? box.maxY - r : box.maxY))
        path.addLine(to: CGPoint(x: box.minX, y: isFirst ? box.minY + r : box.minY))
        if isFirst {
            path.addQuadCurve(to: CGPoint(x: box.minX + r, y: box.minY), control: CGPoint(x: box.minX, y: box.minY))
            path.addLine(to: CGPoint(x: box.maxX - r, y: box.minY))
            path.addQuadCurve(to: CGPoint(x: box.maxX, y: box.minY + r), control: CGPoint(x: box.maxX, y: box.minY))
        } else {
            path.move(to: CGPoint(x: box.maxX, y: box.minY))
        }
        path.addLine(to: CGPoint(x: box.maxX, y: isLast ? box.maxY - r : box.maxY))
        if isLast {
            path.addQuadCurve(to: CGPoint(x: box.maxX - r, y: box.maxY), control: CGPoint(x: box.maxX, y: box.maxY))
            path.addLine(to: CGPoint(x: box.minX + r, y: box.maxY))
            path.addQuadCurve(to: CGPoint(x: box.minX, y: box.maxY - r), control: CGPoint(x: box.minX, y: box.maxY))
        }
        return path
    }
}

extension View {
    func surfaceListSegment(isFirst: Bool, isLast: Bool, dividerInset: CGFloat = 0) -> some View {
        modifier(SurfaceListSegment(isFirst: isFirst, isLast: isLast, dividerInset: dividerInset))
    }
}
