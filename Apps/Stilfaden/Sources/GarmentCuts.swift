import SwiftUI

// Welche Schnitte es gibt. Gezeigt wird je Schnitt das Bild `stoff-<Name>` in der Farbe des Teils (`Cloth`); die
// Umrisse hier (selbst gezeichnet, keine fremden Symbole) sind nur der Ersatz, falls ein Bild fehlt. Befehle: nur M, L, C, Z mit festen Punkten.

/// Welcher Schnitt zu einem Teil passt.
enum GarmentCut: String, CaseIterable, Sendable {
    case tee, shirt, knit, trousers, jeans, chino, shorts, dress, coat, sneaker, loafer, bag, scarf, skirt, ring

    struct Pattern: Sendable {
        let size: CGSize
        let body: Path
        /// Dunkle Innenseite (Halsausschnitt, Futter).
        let inside: Path
        let seams: Path
        let sole: Path
        let handles: Path
    }

    var pattern: Pattern { Self.patterns[self]! }

    private static let patterns: [GarmentCut: Pattern] = {
        var out: [GarmentCut: Pattern] = [:]
        for cut in allCases {
            let raw = cut.raw
            var seams = Path()
            for line in raw.seams { seams.addPath(parse(line)) }
            for dot in raw.buttons { seams.addEllipse(in: CGRect(x: dot.x - 1.4, y: dot.y - 1.4, width: 2.8, height: 2.8)) }
            out[cut] = Pattern(size: raw.size, body: parse(raw.body), inside: parse(raw.inside), seams: seams,
                               sole: parse(raw.sole), handles: parse(raw.handles))
        }
        return out
    }()

    /// Liest einen Umriss wie "M10 20 L30 40 C… Z". Unbekanntes wird übersprungen.
    static func parse(_ text: String) -> Path {
        var path = Path()
        var command: Character = " "
        var numbers: [CGFloat] = []

        func flush() {
            var rest = numbers[...]
            func point() -> CGPoint { CGPoint(x: rest.removeFirst(), y: rest.removeFirst()) }
            switch command {
            case "M": if rest.count >= 2 { path.move(to: point()) }
            case "L": while rest.count >= 2 { path.addLine(to: point()) }
            case "C":
                while rest.count >= 6 {
                    let first = point(), second = point(), end = point()
                    path.addCurve(to: end, control1: first, control2: second)
                }
            case "Z": path.closeSubpath()
            default: break
            }
            numbers = []
        }

        for token in text.replacingOccurrences(of: "Z", with: " Z").split(separator: " ") {
            var piece = token
            if let letter = piece.first, letter.isLetter {
                flush()
                command = letter
                piece = piece.dropFirst()
            }
            if let value = Double(piece) { numbers.append(CGFloat(value)) }
        }
        flush()
        return path
    }

    private struct Raw {
        let size: CGSize
        let body: String
        var inside = ""
        var seams: [String] = []
        var buttons: [CGPoint] = []
        var sole = ""
        var handles = ""
    }

    private var raw: Raw {
        switch self {
        case .tee:
            return Raw(
                size: CGSize(width: 200, height: 190),
                body: "M66 14 C78 26 122 26 134 14 L156 22 C166 26 172 32 177 41 L198 82 L164 100 L155 82 C153 114 154 146 157 178 C120 186 80 186 43 178 C46 146 47 114 45 82 L36 100 L2 82 L23 41 C28 32 34 26 44 22 Z",
                inside: "M66 14 C78 26 122 26 134 14 C126 38 74 38 66 14 Z",
                seams: [
                    "M70 17 C80 39 120 39 130 17",
                    "M45 82 C45 66 47 50 51 38",
                    "M155 82 C155 66 153 50 149 38",
                    "M44 170 C80 178 120 178 156 170",
                    "M8 77 L38 93",
                    "M192 77 L162 93"
                ]
            )
        case .shirt:
            return Raw(
                size: CGSize(width: 200, height: 214),
                body: "M74 10 L100 20 L126 10 L152 22 C163 27 169 34 173 46 L196 150 L170 158 L154 96 C152 132 153 168 157 200 C120 210 80 210 43 200 C47 168 48 132 46 96 L30 158 L4 150 L27 46 C31 34 37 27 48 22 Z",
                inside: "M74 10 L100 20 L126 10 L100 38 Z",
                seams: [
                    "M74 10 L68 26 L86 42 L100 30 L114 42 L132 26 L126 10",
                    "M100 32 L100 206",
                    "M46 96 C46 76 48 58 53 42",
                    "M154 96 C154 76 152 58 147 42",
                    "M7 139 L33 147",
                    "M193 139 L167 147",
                    "M116 74 L140 74 L140 98 L128 104 L116 98 Z"
                ],
                buttons: [CGPoint(x: 100, y: 54), CGPoint(x: 100, y: 82), CGPoint(x: 100, y: 110), CGPoint(x: 100, y: 138), CGPoint(x: 100, y: 166)]
            )
        case .knit:
            return Raw(
                size: CGSize(width: 200, height: 204),
                body: "M70 16 C82 28 118 28 130 16 L152 24 C164 28 171 36 175 48 L197 144 C198 152 194 156 188 158 L170 160 L154 98 C153 124 154 150 155 172 C156 182 154 190 150 194 C118 200 82 200 50 194 C46 190 44 182 45 172 C46 150 47 124 46 98 L30 160 L12 158 C6 156 2 152 3 144 L25 48 C29 36 36 28 48 24 Z",
                inside: "M70 16 C82 28 118 28 130 16 C124 38 76 38 70 16 Z",
                seams: [
                    "M70 16 C80 42 120 42 130 16",
                    "M64 19 C76 50 124 50 136 19",
                    "M45 176 C80 183 120 183 155 176",
                    "M5 138 L35 145",
                    "M195 138 L165 145",
                    "M46 98 C46 78 48 60 54 44",
                    "M154 98 C154 78 152 60 146 44"
                ]
            )
        case .trousers, .jeans, .chino:
            return Raw(
                size: CGSize(width: 150, height: 262),
                body: "M32 8 C60 13 90 13 118 8 C124 34 128 62 130 92 L136 250 C122 256 104 256 91 251 L78 98 C77 92 73 92 72 98 L59 251 C46 256 28 256 14 250 L20 92 C22 62 26 34 32 8 Z",
                seams: [
                    "M29 23 C60 28 90 28 121 23",
                    "M75 26 L75 78 C75 86 68 92 62 92",
                    "M30 27 C33 44 28 52 22 57",
                    "M120 27 C117 44 122 52 128 57",
                    "M44 60 C42 120 40 180 37 250",
                    "M106 60 C108 120 110 180 113 250"
                ]
            )
        case .shorts:
            return Raw(
                size: CGSize(width: 160, height: 140),
                body: "M32 8 C62 13 98 13 128 8 C136 40 146 84 152 126 C132 134 106 136 88 132 L80 82 L72 132 C54 136 28 134 8 126 C14 84 24 40 32 8 Z",
                seams: [
                    "M29 23 C60 28 100 28 131 23",
                    "M80 26 L80 74",
                    "M31 27 C34 42 29 50 22 55",
                    "M129 27 C126 42 131 50 138 55",
                    "M10 117 C30 124 56 126 73 122",
                    "M150 117 C130 124 104 126 87 122"
                ]
            )
        case .dress:
            return Raw(
                size: CGSize(width: 160, height: 262),
                body: "M52 6 C54 34 66 44 80 44 C94 44 106 34 108 6 L122 10 C122 34 126 48 134 60 C126 82 122 98 122 116 C132 160 144 204 150 246 C106 260 54 260 10 246 C16 204 28 160 38 116 C38 98 34 82 26 60 C34 48 38 34 38 10 Z",
                seams: [
                    "M38 116 C66 122 94 122 122 116",
                    "M60 122 C54 164 46 208 42 250",
                    "M100 122 C106 164 114 208 118 250",
                    "M80 122 L80 254",
                    "M30 66 C40 74 44 86 44 100",
                    "M130 66 C120 74 116 86 116 100"
                ]
            )
        case .coat:
            return Raw(
                size: CGSize(width: 200, height: 262),
                body: "M72 10 C84 18 116 18 128 10 L152 22 C164 28 171 36 175 50 L196 176 L170 182 L155 108 C154 156 156 204 160 250 C122 258 78 258 40 250 C44 204 46 156 45 108 L30 182 L4 176 L25 50 C29 36 36 28 48 22 Z",
                inside: "M72 10 C84 18 116 18 128 10 L104 84 Z",
                seams: [
                    "M72 10 L56 44 L74 54 L68 66 L104 100 L104 254",
                    "M128 10 L144 44 L126 54 L132 66 L104 100",
                    "M45 108 C45 84 48 62 54 46",
                    "M155 108 C155 84 152 62 146 46",
                    "M54 168 L82 164",
                    "M146 168 L122 164",
                    "M7 164 L33 170",
                    "M193 164 L167 170"
                ],
                buttons: [CGPoint(x: 116, y: 118), CGPoint(x: 116, y: 150), CGPoint(x: 116, y: 182)]
            )
        case .sneaker:
            return Raw(
                size: CGSize(width: 220, height: 112),
                body: "M14 34 C22 26 36 24 46 28 C56 38 72 38 84 22 C92 16 102 16 108 22 C122 40 146 54 178 60 C200 64 210 74 210 88 L210 94 C210 101 206 104 199 104 L22 104 C14 104 10 100 10 93 L10 56 C10 46 11 39 14 34 Z",
                seams: [
                    "M10 86 C70 92 140 92 210 86",
                    "M100 40 L118 28",
                    "M112 49 L129 37",
                    "M125 57 L141 45",
                    "M84 22 C96 40 122 62 160 72 C164 78 164 84 162 89",
                    "M14 34 C24 44 28 60 26 88",
                    "M46 28 C44 44 48 60 58 68 C70 76 74 82 74 89"
                ],
                sole: "M10 86 C70 92 140 92 210 86 L210 94 C210 101 206 104 199 104 L22 104 C14 104 10 100 10 93 Z"
            )
        case .loafer:
            return Raw(
                size: CGSize(width: 220, height: 100),
                body: "M16 26 C24 20 34 20 40 24 C60 40 84 40 104 30 C116 28 124 34 134 40 C154 48 178 50 196 60 C208 66 212 74 211 82 L40 86 L38 96 L12 96 C12 78 8 44 16 26 Z",
                inside: "M40 24 C60 40 84 40 104 30 C92 50 56 52 40 24 Z",
                seams: [
                    "M104 30 C100 48 112 62 134 64 C160 66 186 64 206 70",
                    "M94 44 C108 40 120 42 130 48 L122 62",
                    "M16 62 C22 74 30 80 40 84",
                    "M38 60 C42 72 42 80 40 86"
                ],
                sole: "M12 88 L211 80 L211 86 L42 91 L38 97 L12 97 Z"
            )
        case .bag:
            return Raw(
                size: CGSize(width: 170, height: 190),
                body: "M20 74 C60 70 110 70 150 74 L160 172 C160 180 156 184 148 184 L22 184 C14 184 10 180 10 172 Z",
                seams: [
                    "M18 88 C60 84 110 84 152 88",
                    "M70 128 L100 128 L100 146 L70 146 Z"
                ],
                handles: "M52 80 C50 -6 120 -6 118 80"
            )
        case .scarf:
            return Raw(
                size: CGSize(width: 150, height: 220),
                body: "M30 26 C48 4 102 4 120 26 C132 42 126 62 108 72 L112 196 L76 200 L74 92 L66 90 L52 176 L20 168 L44 72 C24 62 18 42 30 26 Z",
                inside: "M46 34 C60 22 90 22 104 34 C104 48 46 48 46 34 Z",
                seams: [
                    "M30 26 C40 60 110 60 120 26",
                    "M44 72 C60 84 92 84 108 72",
                    "M84 90 L87 192",
                    "M98 88 L102 190",
                    "M82 200 L82 212",
                    "M90 199 L90 211",
                    "M98 198 L98 210",
                    "M106 197 L106 209",
                    "M24 170 L21 181",
                    "M32 172 L29 183",
                    "M40 174 L37 185"
                ]
            )
        case .skirt:
            return Raw(
                size: CGSize(width: 150, height: 180),
                body: "M36 8 C60 13 90 13 114 8 C120 58 132 116 142 164 C104 176 46 176 8 164 C18 116 30 58 36 8 Z",
                seams: [
                    "M34 23 C60 28 90 28 116 23",
                    "M56 28 C50 76 42 124 36 169",
                    "M94 28 C100 76 108 124 114 169",
                    "M10 155 C46 167 104 167 140 155"
                ]
            )
        case .ring:
            return Raw(
                size: CGSize(width: 150, height: 150),
                body: "M75 14 C109 14 136 41 136 75 C136 109 109 136 75 136 C41 136 14 109 14 75 C14 41 41 14 75 14 Z M75 32 C51 32 32 51 32 75 C32 99 51 118 75 118 C99 118 118 99 118 75 C118 51 99 32 75 32 Z",
                seams: [
                    "M75 23 C104 23 127 46 127 75 C127 104 104 127 75 127 C46 127 23 104 23 75 C23 46 46 23 75 23 Z"
                ]
            )
        }
    }
}

extension GarmentCut {
    /// Wählt den Schnitt nach Name, Art, Wärme und Schick-Stufe. Der Name zählt zuerst (in allen acht Sprachen).
    static func best(category: GarmentCategory, name: String, warmth: Warmth, formality: Int) -> GarmentCut {
        let text = name.lowercased()
        func has(_ words: [String]) -> Bool { words.contains { text.contains($0) } }
        switch category {
        case .top:
            if has(["pullover", "strick", "jumper", "sweat", "knit", "hoodie", "pull ", "jersey", "suéter", "maglion", "camisola",
                    "trui", "swet", "bluza", "langarm", "long-sleeve", "cardigan", "felpa", "sudadera",
                    "manches longues", "manga larga", "maniche lunghe", "manga comprida", "lange mouwen", "długim rękaw"]) { return .knit }
            if has(["t-shirt", "tee", "tank", "camiseta", "magliett", "koszulk", "top"]) { return .tee }
            if has(["hemd", "bluse", "blouse", "shirt", "chemis", "camisa", "camici", "camicet", "blusa", "koszul", "bluzk"]) { return .shirt }
            return warmth == .light ? (formality >= 3 ? .shirt : .tee) : .knit
        case .bottom:
            if has(["shorts", "bermuda", "szort", "kurze hose", "korte broek", "calções", "pantaloncin"]) { return .shorts }
            let words = text.split { !$0.isLetter }
            if has(["skirt", "jupe", "falda", "gonna", "saia", "spódnic"]) || words.contains(where: { $0.hasSuffix("rock") || $0.hasSuffix("rok") }) {
                return .skirt
            }
            if has(["jean", "denim", "vaquer", "ganga", "dżins", "dzins"]) { return .jeans }
            // Ohne Bügelfalte: Chinos und bequeme Hosen.
            if has(["chino", "jogg", "sweatpant", "jogging", "cargo", "legging", "chándal", "dresow"]) { return .chino }
            if has(["stoffhose", "anzug", "bundfalten", "suit", "slacks", "de vestir", "garnitur"]) { return .trousers }
            return formality >= 4 ? .trousers : (formality <= 2 ? .jeans : .chino)
        case .dress: return .dress
        case .outerwear: return .coat
        case .shoes:
            if has(["sneaker", "turnschuh", "trainer", "basket", "zapatillas", "ténis", "ginnastica", "sportow", "lauf", "running"]) { return .sneaker }
            if has(["loafer", "leder", "leather", "cuir", "cuero", "piel", "pele", "pelle", "couro", "leer", "leren", "skórz", "mokas", "mocas"]) { return .loafer }
            return formality >= 4 ? .loafer : .sneaker
        case .bag: return .bag
        case .accessory:
            return has(["schal", "scarf", "écharpe", "foulard", "bufanda", "pañuelo", "sciarpa", "cachecol", "lenço", "sjaal", "szal", "tuch", "chust"]) ? .scarf : .ring
        }
    }
}
