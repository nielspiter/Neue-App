import SwiftUI
import UIKit
import PhotoCore

// Bildsprache „Die Menge ist das Bild“ in der Oberfläche: große Bilder, Kacheln, einzelne Zutaten, Schilder.
// Rechnung: Logic/MengenBild.swift, Zeichnung: Logic/MengenMaler.swift. Gezeichnet wird im Hintergrund und einmal je Größe; bis
// dahin steht die Farbe des Grundes da. Alle Bilder sind für VoiceOver ausgeblendet, der Text daneben trägt die ganze Aussage.

/// Zutaten eines Rezepts merken: Listen zeichnen oft, das Rezept ändert sich selten.
@MainActor
enum ZutatCache {
    private static var forms: [String: ZutatForm] = [:]
    private static var recipes: [Int: [RezeptZutat]] = [:]

    static func form(_ name: String, unit: MeasureUnit? = nil) -> ZutatForm {
        let key = name + "|" + (unit?.rawValue ?? "")
        if let known = forms[key] { return known }
        if forms.count > 800 { forms.removeAll() }
        let made = Zutaten.form(for: name, unit: unit)
        forms[key] = made
        return made
    }

    static func zutaten(title: String, ingredients: [String], steps: [String]) -> [RezeptZutat] {
        var hasher = Hasher()
        hasher.combine(title)
        hasher.combine(ingredients)
        hasher.combine(steps)
        let key = hasher.finalize()
        if let known = recipes[key] { return known }
        if recipes.count > 400 { recipes.removeAll() }
        let made = Zutaten.make(title: title, ingredients: ingredients.map(IngredientParser.parse), steps: steps)
        recipes[key] = made
        return made
    }
}

extension SavedRecipe {
    @MainActor
    var zutaten: [RezeptZutat] { ZutatCache.zutaten(title: title, ingredients: ingredients, steps: steps) }

    /// Eigenes Foto (oder das Bild der Webseite), falls vorhanden.
    var photo: UIImage? { imageData.flatMap { UIImage(data: $0) } }
}

// MARK: - Zeichnen und merken

/// Wunsch nach einem Schild an einer Zutat; die Lage rechnet der Zeichner.
struct SchildWunsch: Hashable, Sendable {
    /// Stelle in der Zutatenliste.
    var zutat: Int
    var width: Double
    var height: Double
    /// Nur beim Schild für den Stand („kommt noch“): alle Zutaten mit diesem Stand, die beste zuerst. Es liegt immer auf einer davon.
    var gleiche: [Int] = []
}

/// Alles, was ein fertiges Bild bestimmt. Gleicher Auftrag, gleiches Bild.
struct BildAuftrag: Hashable, Sendable {
    enum Art: Hashable, Sendable {
        /// Ganze Breite: Komposition ab der Höhe `oben`, darüber nur die Farbe des Grundes. `step`: Stand beim Kochen.
        case feld(step: Int?)
        /// Komposition füllt die Fläche und wird mittig beschnitten.
        case kachel
        /// Das fertige Gericht auf dem Teller.
        case gericht
        /// Eine Zutat ohne Grund.
        case einzeln(ZutatForm)
    }

    var art: Art
    var zutaten: [RezeptZutat] = []
    var factor: Double = 1
    var oben: Double = 0
    var schilder: [SchildWunsch] = []
    var width: Double
    var height: Double
    var scale: Double
}

/// Fertiges Bild mit den Mitten der Schilder; nil = kein Platz an der richtigen Zutat, das Schild entfällt.
struct FertigesBild: @unchecked Sendable {
    let image: CGImage
    let schilder: [CGPoint?]
}

enum MengenBildner {
    private final class Schluessel: NSObject {
        let auftrag: BildAuftrag

        init(_ auftrag: BildAuftrag) { self.auftrag = auftrag }

        override var hash: Int { auftrag.hashValue }
        override func isEqual(_ object: Any?) -> Bool { (object as? Schluessel)?.auftrag == auftrag }
    }

    private final class Ablage {
        let bild: FertigesBild

        init(_ bild: FertigesBild) { self.bild = bild }
    }

    private static let bilder: NSCache<Schluessel, Ablage> = {
        let cache = NSCache<Schluessel, Ablage>()
        cache.totalCostLimit = 90 * 1024 * 1024
        return cache
    }()

    /// Anordnungen merken: Dasselbe Rezept steht oft in mehreren Größen und beim Kochen in jedem Schritt.
    private static let plaene = PlanAblage()

    static func gemerkt(_ auftrag: BildAuftrag) -> FertigesBild? {
        bilder.object(forKey: Schluessel(auftrag))?.bild
    }

    /// Im Hintergrund zeichnen. Nil, wenn die Ansicht inzwischen etwas anderes zeigt.
    static func bild(_ auftrag: BildAuftrag) async -> FertigesBild? {
        if let known = gemerkt(auftrag) { return known }
        return await Task.detached(priority: .userInitiated) { MengenBildner.zeichne(auftrag) }.value
    }

    /// Sofort zeichnen, nur für einzelne kleine Zutaten.
    static func sofort(_ auftrag: BildAuftrag) -> FertigesBild? { gemerkt(auftrag) ?? zeichne(auftrag) }

    /// So nah liegen Schilder an den Kanten.
    static let rand: Double = 20

    static func zeichne(_ auftrag: BildAuftrag) -> FertigesBild? {
        let w = Int((auftrag.width * auftrag.scale).rounded(.up)), h = Int((auftrag.height * auftrag.scale).rounded(.up))
        guard w > 0, h > 0, w < 6000, h < 6000, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        // y nach unten, eine Einheit = ein Punkt.
        c.translateBy(x: 0, y: CGFloat(h))
        c.scaleBy(x: CGFloat(auftrag.scale), y: -CGFloat(auftrag.scale))
        let maler = MengenMaler(c: c)
        var orte: [CGPoint?] = []
        if case .einzeln = auftrag.art {} else {
            c.setFillColor(MengenMaler.farbe(MengenBild.grund(auftrag.zutaten)))
            c.fill(CGRect(x: 0, y: 0, width: auftrag.width + 1, height: auftrag.height + 1))
        }
        switch auftrag.art {
        case .feld(let step):
            let plan = plaene.plan(auftrag.zutaten, factor: auftrag.factor)
            let b = auftrag.width / MengenBild.breite
            orte = schildOrte(auftrag, plan: plan)
            let zonen = zip(auftrag.schilder, orte).compactMap { wunsch, ort -> FreieZone? in
                guard let ort else { return nil }
                return FreieZone(x: (Double(ort.x) - wunsch.width / 2) / b, y: (Double(ort.y) - wunsch.height / 2 - auftrag.oben) / b,
                                 width: wunsch.width / b, height: wunsch.height / b)
            }
            c.translateBy(x: 0, y: CGFloat(auftrag.oben))
            c.scaleBy(x: CGFloat(b), y: CGFloat(b))
            maler.feld(plan, zutaten: auftrag.zutaten, step: step, zonen: zonen)
        case .kachel:
            let plan = plaene.plan(auftrag.zutaten, factor: auftrag.factor)
            let b = max(auftrag.width / MengenBild.breite, auftrag.height / MengenBild.hoehe)
            c.translateBy(x: CGFloat((auftrag.width - MengenBild.breite * b) / 2), y: CGFloat((auftrag.height - MengenBild.hoehe * b) / 2))
            c.scaleBy(x: CGFloat(b), y: CGFloat(b))
            maler.feld(plan, zutaten: auftrag.zutaten)
        case .gericht:
            let radius = max(20, min(auftrag.width * 0.4377, (auftrag.height - auftrag.oben - 36) / 2))
            c.translateBy(x: CGFloat(auftrag.width / 2), y: CGFloat(auftrag.oben + 4 + radius))
            maler.gericht(auftrag.zutaten, radius: radius)
        case .einzeln(let form):
            let b = min(auftrag.width, auftrag.height) / 100
            c.translateBy(x: CGFloat(auftrag.width / 2), y: CGFloat(auftrag.height / 2))
            c.scaleBy(x: CGFloat(b), y: CGFloat(b))
            maler.einzeln(form)
        }
        guard let image = c.makeImage() else { return nil }
        let made = FertigesBild(image: image, schilder: orte)
        bilder.setObject(Ablage(made), forKey: Schluessel(auftrag), cost: w * h * 4)
        return made
    }

    /// Jedes Schild sitzt auf seiner Zutat, ganz im Bild und nie über einem anderen.
    static func schildOrte(_ auftrag: BildAuftrag, plan: MengenPlan) -> [CGPoint?] {
        let b = auftrag.width / MengenBild.breite
        var belegt: [CGRect] = []
        return auftrag.schilder.map { wunsch -> CGPoint? in
            if !wunsch.gleiche.isEmpty {
                guard let ort = standOrt(wunsch, auftrag, plan: plan, belegt: belegt) else { return nil }
                belegt.append(kasten(wunsch, um: ort))
                return ort
            }
            var x = MengenBild.breite / 2, y = MengenBild.hoehe / 2
            let stuecke = plan.stuecke.filter { $0.zutat == wunsch.zutat }
            if stuecke.count == 2 {
                x = (stuecke[0].x + stuecke[1].x) / 2
                y = (stuecke[0].y + stuecke[1].y) / 2
            } else if let erstes = stuecke.first {
                x = erstes.x
                y = erstes.y
            } else if let haufen = plan.streu.first(where: { $0.zutat == wunsch.zutat }) {
                x = haufen.x
                y = haufen.y
            }
            let halfW = wunsch.width / 2, halfH = wunsch.height / 2
            let left = rand + halfW, right = max(rand + halfW, auftrag.width - rand - halfW)
            let top = auftrag.oben + 10 + halfH, bottom = max(auftrag.oben + 10 + halfH, auftrag.height - 12 - halfH)
            let cx = min(right, max(left, x * b))
            let wish = min(bottom, max(top, y * b + auftrag.oben))
            // Nächster freier Platz über oder unter der Zutat, möglichst ohne ein anderes Stück zu verdecken.
            let andere = plan.stuecke.filter { $0.zutat != wunsch.zutat && !Stoff.von($0.form).istFluss }.map { stueck -> CGRect in
                let r = stueck.r * b * 0.7
                return CGRect(x: stueck.x * b - r, y: stueck.y * b + auftrag.oben - r, width: r * 2, height: r * 2)
            }
            let cy = freieHoehe(wish, in: top...bottom, cx: cx, wunsch, ohne: belegt.map { $0.insetBy(dx: -8, dy: -6) } + andere)
                ?? freieHoehe(wish, in: top...bottom, cx: cx, wunsch, ohne: belegt.map { $0.insetBy(dx: -8, dy: -6) }) ?? wish
            belegt.append(CGRect(x: cx - halfW, y: cy - halfH, width: wunsch.width, height: wunsch.height))
            return CGPoint(x: cx, y: cy)
        }
    }

    private static func kasten(_ wunsch: SchildWunsch, um ort: CGPoint) -> CGRect {
        CGRect(x: Double(ort.x) - wunsch.width / 2, y: Double(ort.y) - wunsch.height / 2, width: wunsch.width, height: wunsch.height)
    }

    /// Versuche um die Mitte eines Stücks, in Teilen seines Halbmessers.
    private static let versuche: [(x: Double, y: Double)] = [
        (0, 0), (0, -0.3), (0, 0.3), (-0.3, 0), (0.3, 0), (0, -0.55), (0, 0.55), (-0.45, -0.3), (0.45, -0.3), (-0.45, 0.3), (0.45, 0.3)
    ]

    /// Lage eines Stücks im Bild, in Punkten.
    private struct Kreis {
        var x: Double
        var y: Double
        var r: Double

        /// Liegt das Schild sichtbar auf dem Stück? Den äußersten Rand darf es streifen.
        func trifft(_ rect: CGRect) -> Bool {
            let dx = min(Double(rect.maxX), max(Double(rect.minX), x)) - x
            let dy = min(Double(rect.maxY), max(Double(rect.minY), y)) - y
            return hypot(dx, dy) < r * 0.85
        }
    }

    /// Platz für ein Schild zum Stand: mitten auf einer Zutat mit diesem Stand und auf keiner mit einem anderen.
    private static func standOrt(_ wunsch: SchildWunsch, _ auftrag: BildAuftrag, plan: MengenPlan, belegt: [CGRect]) -> CGPoint? {
        let b = auftrag.width / MengenBild.breite
        func kreis(_ x: Double, _ y: Double, _ r: Double) -> Kreis { Kreis(x: x * b, y: y * b + auftrag.oben, r: r * b) }
        let fremd = plan.stuecke.filter { !wunsch.gleiche.contains($0.zutat) }
        // Gefäße liegen unter den Stücken: Notfalls darf das Schild eines Stücks über ihren Rand ragen.
        let feste = fremd.filter { !Stoff.von($0.form).istFluss }
        let voll = belegt.map { $0.insetBy(dx: -8, dy: -6) }
        for hindernisse in [fremd, feste] {
            let kreise = hindernisse.map { kreis($0.x, $0.y, $0.r) }
            for zutat in wunsch.gleiche {
                let stuecke = plan.stuecke.filter { $0.zutat == zutat }.map { kreis($0.x, $0.y, $0.r) }
                let haufen = plan.streu.filter { $0.zutat == zutat }.map { kreis($0.x, $0.y, $0.w * 0.5) }
                for ziel in stuecke + haufen {
                    if let ort = platz(wunsch, auf: ziel, auftrag, kreise: kreise, voll: voll) { return ort }
                }
            }
        }
        return nil
    }

    private static func platz(_ wunsch: SchildWunsch, auf ziel: Kreis, _ auftrag: BildAuftrag, kreise: [Kreis], voll: [CGRect]) -> CGPoint? {
        let halfW = wunsch.width / 2, halfH = wunsch.height / 2
        let left = rand + halfW, right = max(left, auftrag.width - rand - halfW)
        let top = auftrag.oben + 10 + halfH, bottom = max(top, auftrag.height - 12 - halfH)
        for versuch in versuche {
            let x = min(right, max(left, ziel.x + versuch.x * ziel.r))
            let y = min(bottom, max(top, ziel.y + versuch.y * ziel.r))
            // Vom Bildrand weggeschoben gehört es nicht mehr zu diesem Stück.
            guard hypot(x - ziel.x, y - ziel.y) <= ziel.r * 0.65 else { continue }
            let ort = CGPoint(x: x, y: y)
            let rect = kasten(wunsch, um: ort)
            if voll.contains(where: { $0.intersects(rect) }) { continue }
            if kreise.contains(where: { $0.trifft(rect) }) { continue }
            return ort
        }
        return nil
    }

    private static func freieHoehe(_ wish: Double, in range: ClosedRange<Double>, cx: Double, _ wunsch: SchildWunsch, ohne belegt: [CGRect]) -> Double? {
        for shift in stride(from: 0.0, through: 400, by: 3) {
            for y in [wish - shift, wish + shift] where range.contains(y) {
                let rect = CGRect(x: cx - wunsch.width / 2, y: y - wunsch.height / 2, width: wunsch.width, height: wunsch.height)
                if !belegt.contains(where: { $0.intersects(rect) }) { return y }
            }
        }
        return nil
    }
}

/// Gerechnete Anordnungen, von mehreren Hintergrundaufgaben zugleich genutzt.
private final class PlanAblage: @unchecked Sendable {
    private struct Key: Hashable {
        let zutaten: [RezeptZutat]
        let factor: Double
    }

    private let lock = NSLock()
    private var plans: [Key: MengenPlan] = [:]

    func plan(_ zutaten: [RezeptZutat], factor: Double) -> MengenPlan {
        let key = Key(zutaten: zutaten, factor: factor)
        lock.lock()
        let known = plans[key]
        lock.unlock()
        if let known { return known }
        let made = MengenBild.plan(zutaten, factor: factor)
        lock.lock()
        if plans.count > 300 { plans.removeAll() }
        plans[key] = made
        lock.unlock()
        return made
    }
}

// MARK: - Bilder

/// Ein Bild aus Zutaten in der Größe, die ihm die Umgebung gibt.
struct MengenAnsicht: View {
    let zutaten: [RezeptZutat]
    var art: BildAuftrag.Art = .kachel
    var factor: Double = 1
    var oben: CGFloat = 0
    var schilder: [Schild] = []
    @Environment(\.displayScale) private var scale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var letztes: Gezeigt?

    private struct Gezeigt {
        let auftrag: BildAuftrag
        let bild: FertigesBild
    }

    var body: some View {
        GeometryReader { proxy in
            let auftrag = self.auftrag(proxy.size)
            let shown = aktuelles(auftrag)
            ZStack(alignment: .topLeading) {
                Color(cgColor: MengenMaler.farbe(MengenBild.grund(zutaten)))
                if let shown {
                    Image(decorative: shown.bild.image, scale: scale)
                        .resizable()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .id(shown.auftrag)
                        .transition(.opacity)
                    if shown.auftrag.schilder == auftrag.schilder {
                        ForEach(Array(zip(schilder, shown.bild.schilder).enumerated()), id: \.offset) { _, pair in
                            if let ort = pair.1 { pair.0.position(ort) }
                        }
                    }
                }
            }
            .task(id: auftrag) { await lade(auftrag) }
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private func auftrag(_ size: CGSize) -> BildAuftrag {
        BildAuftrag(art: art, zutaten: zutaten, factor: factor, oben: Double(oben), schilder: schilder.map { $0.wunsch },
                    width: Double(size.width), height: Double(size.height), scale: Double(scale))
    }

    /// Schon gezeichnet, sonst beim Weiterblättern so lange das vorige Bild desselben Rezepts.
    private func aktuelles(_ auftrag: BildAuftrag) -> Gezeigt? {
        if let known = MengenBildner.gemerkt(auftrag) { return Gezeigt(auftrag: auftrag, bild: known) }
        guard let letztes, letztes.auftrag.zutaten == auftrag.zutaten, letztes.auftrag.width == auftrag.width,
              letztes.auftrag.height == auftrag.height else { return nil }
        return letztes
    }

    private func lade(_ auftrag: BildAuftrag) async {
        guard auftrag.width > 0, auftrag.height > 0 else { return }
        guard let bild = await MengenBildner.bild(auftrag), !Task.isCancelled else { return }
        withAnimation(reduceMotion || letztes == nil ? nil : .easeInOut(duration: 0.25)) {
            letztes = Gezeigt(auftrag: auftrag, bild: bild)
        }
    }
}

/// Weißes Schild auf dem Bild: „**320 g** Reis“, beim Kochen mit nur einer Zutat groß und zweizeilig.
struct Schild: View {
    /// Stelle in der Zutatenliste.
    var zutat: Int
    let menge: String
    let name: String
    var gross = false
    /// Klein und grau: erklärt nur den Stand („kommt noch“).
    var leise = false
    /// Wächst mit der Systemschrift, höchstens um ein Viertel; ab den ganz großen Stufen stehen die Mengen unter dem Bild.
    var faktor: CGFloat = 1
    /// Zutaten mit demselben Stand, siehe `SchildWunsch.gleiche`.
    var gleiche: [Int] = []

    private var mengeSize: CGFloat { (gross ? 34 : 17) * faktor }
    private var nameSize: CGFloat { (gross ? 16 : (leise ? 14 : 17)) * faktor }

    private func breite(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
    }

    /// Größe mit derselben Schrift gemessen, damit unter dem Schild kein Reiskorn hervorschaut.
    var wunsch: SchildWunsch {
        let left = breite(menge, mengeSize, .semibold), right = breite(name, nameSize, .regular)
        let gap: CGFloat = menge.isEmpty || name.isEmpty ? 0 : 5
        let content = gross ? max(left, right) : left + gap + right
        let width = min(content + (gross ? 40 : (leise ? 20 : 28)), 300)
        let zeilen = (menge.isEmpty ? 0 : mengeSize * 1.2) + (name.isEmpty ? 0 : nameSize * 1.3)
        let height = gross ? zeilen + 18 : nameSize + (leise ? 12 : 17)
        return SchildWunsch(zutat: zutat, width: Double(width.rounded(.up)), height: Double(height.rounded(.up)), gleiche: gleiche)
    }

    var body: some View {
        let size = wunsch
        Group {
            if gross {
                VStack(alignment: .leading, spacing: 0) {
                    if !menge.isEmpty { mengeText }
                    if !name.isEmpty { nameText.foregroundStyle(menge.isEmpty ? Palette.tinte : Palette.tinteLeise) }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if !menge.isEmpty { mengeText }
                    if !name.isEmpty { nameText.foregroundStyle(leise ? Palette.tinteLeise : Palette.tinte) }
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, gross ? 18 : (leise ? 8 : 12))
        .frame(width: CGFloat(size.width), height: CGFloat(size.height))
        .background(RoundedRectangle(cornerRadius: gross ? 22 : CGFloat(size.height) / 2, style: .continuous).fill(Palette.schild))
    }

    private var mengeText: some View {
        Text(menge)
            .font(.system(size: mengeSize, weight: .semibold))
            .foregroundStyle(Palette.tinte)
    }

    private var nameText: some View { Text(name).font(.system(size: nameSize)) }
}

extension IngredientLine {
    /// „Zwiebel“ aus „Zwiebel, fein gewürfelt“: Auf ein Schild passt nur der Name.
    var kurz: String {
        let name = IngredientFormat.name(self)
        return name.split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespaces) } ?? name
    }
}

/// Eine Zutat in fester Größe (Listen), auf Wunsch blass (abgehakt).
struct ZutatIcon: View {
    let form: ZutatForm
    var size: CGFloat
    var faded = false
    @Environment(\.displayScale) private var scale

    @MainActor
    init(_ name: String, unit: MeasureUnit? = nil, size: CGFloat = 32, faded: Bool = false) {
        self.init(form: ZutatCache.form(name, unit: unit), size: size, faded: faded)
    }

    init(form: ZutatForm, size: CGFloat = 32, faded: Bool = false) {
        self.form = form
        self.size = size
        self.faded = faded
    }

    var body: some View {
        let auftrag = BildAuftrag(art: .einzeln(form), width: Double(size), height: Double(size), scale: Double(scale))
        // Helle Zutaten (Mehl, Feta, Eier) stehen auf der Farbe ihres Grundes, sonst wären sie auf Weiß unsichtbar.
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(Color(cgColor: MengenMaler.farbe(Stoff.von(form).grund)))
            if let bild = MengenBildner.sofort(auftrag) {
                Image(decorative: bild.image, scale: scale)
                    .resizable()
                    .padding(size * 0.08)
            }
        }
        .frame(width: size, height: size)
        .opacity(faded ? 0.4 : 1)
        .accessibilityHidden(true)
    }
}

/// Quadratische Kachel eines Rezepts in Listen: eigenes Foto, sonst das Bild aus seinen Zutaten.
struct RezeptBild: View {
    let recipe: SavedRecipe
    var width: CGFloat

    var body: some View {
        if let photo = recipe.photo {
            FotoBild(image: photo, radius: width * 0.25)
                .frame(width: width, height: width)
        } else {
            ZutatenKachel(zutaten: recipe.zutaten, width: width)
        }
    }
}

/// Quadratische Kachel aus Zutaten; ohne Zutaten eine ruhige graue Fläche.
struct ZutatenKachel: View {
    let zutaten: [RezeptZutat]
    var width: CGFloat

    var body: some View {
        Group {
            if zutaten.isEmpty { Palette.soft } else { MengenAnsicht(zutaten: zutaten) }
        }
        .frame(width: width, height: width)
        .clipShape(RoundedRectangle(cornerRadius: width * 0.25, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Fläche eines Rezepts, die ihr Feld füllt (Fries der Kochbücher, Bezahlseite).
struct RezeptFlaeche: View {
    let recipe: SavedRecipe

    var body: some View {
        if let photo = recipe.photo {
            Color.clear
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
        } else if recipe.zutaten.isEmpty {
            Palette.soft
        } else {
            MengenAnsicht(zutaten: recipe.zutaten)
        }
    }
}

/// Foto mit runden Ecken und feiner Kante. Füllt das Feld, das ihm die Umgebung gibt.
struct FotoBild: View {
    let image: UIImage
    var radius: CGFloat = Look.radius

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        Color.clear
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(shape)
            .overlay(shape.strokeBorder(Palette.line2, lineWidth: Look.line))
            .accessibilityHidden(true)
    }
}

/// Großes Bild oben auf einer Seite, von Rand zu Rand bis unter die Uhr: das Foto oder die Zutaten.
/// `top`: Abstand des Inhalts von der Oberkante des Bildschirms (Uhr, auf der Rezeptseite auch die Leiste).
struct BildKopf: View {
    let zutaten: [RezeptZutat]
    var foto: UIImage?
    var art: BildAuftrag.Art = .feld(step: nil)
    var factor: Double = 1
    let top: CGFloat
    /// Wie weit unter `top` die Zutaten beginnen, damit nichts unter Knöpfen liegt.
    var knoepfe: CGFloat = 41
    let height: CGFloat
    var schilder: [Schild] = []

    var body: some View {
        Group {
            if let foto {
                Color.clear
                    .overlay { Image(uiImage: foto).resizable().scaledToFill() }
                    .clipped()
                    .overlay(alignment: .bottomLeading) {
                        if !zutaten.isEmpty {
                            ZutatenKachel(zutaten: zutaten, width: 56)
                                .padding(3)
                                .background(RoundedRectangle(cornerRadius: 17, style: .continuous).fill(Palette.schild))
                                .padding(.leading, 20)
                                .padding(.bottom, 16)
                        }
                    }
                    .accessibilityHidden(true)
            } else {
                MengenAnsicht(zutaten: zutaten, art: art, factor: factor, oben: top + knoepfe, schilder: schilder)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .kopfEnde()
        .padding(.top, -top)
    }

    /// Höhe, in der die ganze Komposition Platz hat, höchstens `share` der sichtbaren Höhe.
    static func hoehe(_ proxy: GeometryProxy, share: CGFloat, knoepfe: CGFloat = 41) -> CGFloat {
        let top = proxy.safeAreaInsets.top
        let whole = top + knoepfe + proxy.size.width * CGFloat(MengenBild.hoehe / MengenBild.breite)
        return min(whole.rounded(), ((proxy.size.height + top) * share).rounded())
    }
}

/// Runder weißer Knopf auf einem Bild, in Hell und Dunkel gleich.
struct BildKnopf: View {
    let symbol: String
    var size: CGFloat = Look.icon
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side = typeSize.isAccessibilitySize ? max(size, 52) : size
        Image(systemName: symbol)
            .font(.system(size: side * 0.42, weight: .medium))
            .foregroundStyle(Palette.tinte)
            .frame(width: side, height: side)
            .background(Circle().fill(Palette.schild))
            .contentShape(Circle())
    }
}

/// Weiße Kapsel mit Text auf einem Bild („Schritt 3 von 5“).
struct BildKapsel<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .font(Typo.bodyBold().monospacedDigit())
            .foregroundStyle(Palette.tinte)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .frame(minHeight: Look.icon)
            .background(Capsule().fill(Palette.schild))
            .contentShape(Capsule())
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

// MARK: - Die Woche

/// Sieben Kacheln: das Rezept des Tages, das Wort eines freien Eintrags („Reste“), ein Plus für freie Tage. Heute mit Safranstrich.
struct WochenZeile: View {
    struct Entry: Identifiable {
        let id: UUID
        /// `nil` = freier Eintrag („Reste“).
        var recipe: SavedRecipe?
        var text = ""
    }

    struct Day: Identifiable {
        let id: Date
        var isToday = false
        var entries: [Entry] = []
        var spoken = ""
    }

    let days: [Day]
    var action: ((Date) -> Void)?
    private let side: CGFloat = 42

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(days) { day in
                if let action {
                    Button { action(day.id) } label: { column(day) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(day.spoken)
                } else {
                    column(day)
                }
            }
        }
        .padding(.horizontal, -4)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func column(_ day: Day) -> some View {
        VStack(spacing: 5) {
            picture(day)
                .frame(width: side, height: side)
            Text(Self.short(day.id))
                .font(Typo.small().weight(day.isToday ? .semibold : .regular))
                .foregroundStyle(day.isToday ? Palette.ink : Palette.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Capsule()
                .fill(day.isToday ? Palette.accent : Color.clear)
                .frame(width: 20, height: 3)
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func picture(_ day: Day) -> some View {
        if let first = day.entries.first {
            if let recipe = first.recipe {
                RezeptBild(recipe: recipe, width: side)
            } else {
                graue {
                    Text(first.text)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .multilineTextAlignment(.center)
                        .padding(2)
                }
            }
        } else {
            graue {
                if action != nil {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Palette.subOnSoft)
                }
            }
        }
    }

    private func graue<Inhalt: View>(@ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        RoundedRectangle(cornerRadius: side * 0.25, style: .continuous)
            .fill(Palette.soft)
            .overlay { inhalt() }
    }

    static func short(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)).replacingOccurrences(of: ".", with: "")
    }
}

/// Freier Eintrag („Reste“, „Essen gehen“) als Kachel in Listen. Steht nie ohne Text.
struct FreierEintrag: View {
    var width: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: width * 0.25, style: .continuous)
            .fill(Palette.soft)
            .overlay {
                Image(systemName: "fork.knife")
                    .font(.system(size: width * 0.36, weight: .medium))
                    .foregroundStyle(Palette.subOnSoft)
            }
            .frame(width: width, height: width)
            .accessibilityHidden(true)
    }
}

// MARK: - Fortschritt

/// Schlichter Balken: wie viel vom Einkauf besorgt ist. Die Zahlen stehen als Text daneben.
struct FortschrittBalken: View {
    let done: Int
    let total: Int

    nonisolated static func share(done: Int, total: Int) -> CGFloat {
        guard total > 0 else { return 0 }
        return min(1, max(0, CGFloat(done) / CGFloat(total)))
    }

    var body: some View {
        let share = Self.share(done: done, total: total)
        Capsule()
            .fill(Palette.soft)
            .frame(height: 8)
            .overlay {
                GeometryReader { proxy in
                    if share > 0 {
                        Capsule()
                            .fill(Palette.ink)
                            .frame(width: max(8, proxy.size.width * share))
                    }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: done)
            .accessibilityHidden(true)
    }
}

// MARK: - Leere Seiten

/// Leere Seite: drei gleiche Stücke auf ihrer Farbe, eine Aussage und höchstens ein Knopf.
struct LeereSeite<Actions: View>: View {
    let form: ZutatForm
    let title: String
    let text: String
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MengenAnsicht(zutaten: Beispiele.stuecke(form, 3))
                .frame(height: 168)
                .clipShape(RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            LeerText(title: title, text: text)
                .padding(.top, 24)
            actions()
                .padding(.top, 22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LeerText: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .titleStyle()
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .font(Typo.body())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Beispiele

/// Beispielrezepte für Begrüßung, leeren Start und Bezahlseite (dieselben Texte wie die Beispieldaten).
enum Beispiele {
    @MainActor
    static func zutaten(_ key: String) -> [RezeptZutat] {
        func list(_ name: String) -> [String] {
            T(name).components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        return ZutatCache.zutaten(title: T("demo.\(key).title"), ingredients: list("demo.\(key).ing"), steps: list("demo.\(key).steps"))
    }

    /// Eine Zutat allein: „3 Eier“, „Noch 2 Paprika“, „500 g Mehl“.
    static func stuecke(_ form: ZutatForm, _ pieces: Int?, grams: Double = 100) -> [RezeptZutat] {
        [RezeptZutat(id: 0, form: form, grams: pieces.map { Double($0) * 100 } ?? grams, pieces: pieces.map(Double.init), inTitle: true, steps: [0])]
    }
}
