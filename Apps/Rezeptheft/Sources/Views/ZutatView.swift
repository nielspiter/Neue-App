import SwiftUI
import UIKit
import ImageIO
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
        let made = Zutaten.make(title: title, ingredients: IngredientParser.parseAll(ingredients).filter(\.isFood), steps: steps)
        recipes[key] = made
        return made
    }
}

extension SavedRecipe {
    @MainActor
    var zutaten: [RezeptZutat] { ZutatCache.zutaten(title: title, ingredients: ingredients, steps: steps) }

    /// Eigenes Foto (oder das Bild der Webseite), falls vorhanden.
    var photo: UIImage? { imageData.flatMap { UIImage(data: $0) } }

    /// Verkleinertes Foto für Listen und Kacheln, einmal gerechnet und gemerkt.
    @MainActor
    func vorschau(_ pixel: Int) -> UIImage? {
        imageData.flatMap { FotoCache.bild($0, id: id, pixel: pixel) }
    }
}

/// Kleine Bilder für Listen: Das ganze Foto muss dafür nicht in den Arbeitsspeicher.
@MainActor
enum FotoCache {
    private static let bilder: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 60 * 1024 * 1024
        return cache
    }()

    static func bild(_ data: Data, id: UUID, pixel: Int) -> UIImage? {
        let key = "\(id)-\(data.count)-\(data.suffix(32).hashValue)-\(pixel)" as NSString
        if let known = bilder.object(forKey: key) { return known }
        guard let made = verkleinert(data, pixel: pixel) else { return nil }
        let cost: Int = Int(made.size.width * made.size.height) * 4
        bilder.setObject(made, forKey: key, cost: cost)
        return made
    }

    static func verkleinert(_ data: Data, pixel: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: pixel
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }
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
        /// Wie `feld`, für die Startseite: Was fehlt (`MengenBild.mitLuecken`), steht als weißes leeres Stück da.
        case luecken
        /// Komposition füllt die Fläche und wird mittig beschnitten.
        case kachel
        /// Kleine Kachel der Woche: näher heran als `kachel`, damit man das Gericht erkennt. `step` wie bei `feld`.
        case fenster(step: Int?)
        /// Das fertige Gericht auf dem Teller.
        case gericht
        /// Eine Zutat ohne Grund.
        case einzeln(ZutatForm)
    }

    var art: Art
    var zutaten: [RezeptZutat] = []
    var factor: Double = 1
    var oben: Double = 0
    /// So weit unter `oben` beginnt das oberste Schild.
    var luft: Double = 10
    var schilder: [SchildWunsch] = []
    var width: Double
    var height: Double
    var scale: Double

    /// Stand beim Kochen in einem Bild über die ganze Breite; nil = alles voll.
    var feldStep: Int? {
        switch art {
        case .feld(let step): return step
        case .luecken: return 0
        default: return nil
        }
    }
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

    /// Freier Platz zwischen zwei Schildern und unter dem untersten. Auf der Startseite mehr, damit das Gericht dazwischen zu sehen bleibt.
    static func abstand(_ art: BildAuftrag.Art) -> (seite: Double, hoehe: Double, unten: Double) {
        art == .luecken ? (12, 16, 18) : (8, 6, 12)
    }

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
        case .feld, .luecken:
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
            maler.feld(plan, zutaten: auftrag.zutaten, step: auftrag.feldStep, zonen: zonen, leer: auftrag.art == .luecken)
        case .kachel:
            let plan = plaene.plan(auftrag.zutaten, factor: auftrag.factor)
            let b = max(auftrag.width / MengenBild.breite, auftrag.height / MengenBild.hoehe)
            c.translateBy(x: CGFloat((auftrag.width - MengenBild.breite * b) / 2), y: CGFloat((auftrag.height - MengenBild.hoehe * b) / 2))
            c.scaleBy(x: CGFloat(b), y: CGFloat(b))
            maler.feld(plan, zutaten: auftrag.zutaten)
        case .fenster(let step):
            let plan = plaene.plan(auftrag.zutaten, factor: auftrag.factor)
            // Ausschnitt 230 × 230 ab (60, 40), wie im Entwurf.
            let b = max(auftrag.width, auftrag.height) / 230
            c.scaleBy(x: CGFloat(b), y: CGFloat(b))
            c.translateBy(x: -60, y: -40)
            maler.feld(plan, zutaten: auftrag.zutaten, step: step, klein: true)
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
            guard let ort = mengenOrt(wunsch, auftrag, plan: plan, belegt: belegt) else { return nil }
            belegt.append(kasten(wunsch, um: ort))
            return ort
        }
    }

    /// Ruhigste Stelle für eine Menge: am Rand ihrer Zutat (im Gefäß in der Mitte, in einem Haufen dort, wo er dicht liegt) und
    /// möglichst auf keiner anderen. So steht „320 g Reis“ nicht auf der Zwiebel und „2 Zitronen“ nicht auf dem weißen Fruchtfleisch.
    private static func mengenOrt(_ wunsch: SchildWunsch, _ auftrag: BildAuftrag, plan: MengenPlan, belegt: [CGRect]) -> CGPoint? {
        let b = auftrag.width / MengenBild.breite
        let eigene = plan.stuecke.filter { $0.zutat == wunsch.zutat }.map { flaeche($0, b, auftrag.oben) }
        let fremde = plan.stuecke.filter { $0.zutat != wunsch.zutat }.map { stueck -> Hindernis in
            Hindernis(flaeche: flaeche(stueck, b, auftrag.oben), dran: istDran(stueck.zutat, auftrag))
        }
        var haufen: Haufen?
        if eigene.isEmpty, let streu = plan.streu.first(where: { $0.zutat == wunsch.zutat }) {
            let punkte = streu.zeichen.map { CGPoint(x: $0.x * b, y: $0.y * b + auftrag.oben) }
            haufen = Haufen(mitte: CGPoint(x: streu.x * b, y: streu.y * b + auftrag.oben), punkte: punkte)
        }
        let frei = abstand(auftrag.art)
        let voll = belegt.map { $0.insetBy(dx: -CGFloat(frei.seite), dy: -CGFloat(frei.hoehe)) }
        let halfW = wunsch.width / 2, halfH = wunsch.height / 2
        let left = rand + halfW, right = max(left, auftrag.width - rand - halfW)
        let top = auftrag.oben + auftrag.luft + halfH, bottom = max(top, auftrag.height - frei.unten - halfH)
        var least = Double.infinity
        var best: CGPoint?
        for y in stride(from: top, through: bottom, by: 5) {
            for x in stride(from: left, through: right, by: 5) {
                let ort = CGPoint(x: x, y: y)
                let rect = kasten(wunsch, um: ort)
                if voll.contains(where: { $0.intersects(rect) }) { continue }
                var cost = 0.0
                for hindernis in fremde { cost += stoert(hindernis, rect) }
                if cost >= least + 60 { continue }
                cost += amStueck(eigene, rect, ort)
                if let haufen { cost += amHaufen(haufen, rect, ort) }
                if cost < least {
                    least = cost
                    best = ort
                }
            }
        }
        return best
    }

    /// Ein Stück oder Gefäß im Bild, in Punkten.
    private struct Flaeche {
        var kreis: Kreis
        var istFluss: Bool
    }

    private struct Hindernis {
        var flaeche: Flaeche
        /// Beim Kochen gerade dran (voll gezeichnet). Blasses und Umrisse darf ein Schild eher verdecken.
        var dran: Bool
    }

    private struct Haufen {
        var mitte: CGPoint
        var punkte: [CGPoint]
    }

    private static func flaeche(_ stueck: MengenPlan.Stueck, _ b: Double, _ oben: Double) -> Flaeche {
        let stoff = Stoff.von(stueck.form)
        let r = stueck.r * b * (stoff.istBlock ? 0.8 : 1)
        return Flaeche(kreis: Kreis(x: stueck.x * b, y: stueck.y * b + oben, r: r), istFluss: stoff.istFluss)
    }

    private static func istDran(_ zutat: Int, _ auftrag: BildAuftrag) -> Bool {
        guard let step = auftrag.feldStep, auftrag.zutaten.indices.contains(zutat) else { return true }
        return MengenBild.stand(auftrag.zutaten[zutat], step: step) == .jetzt
    }

    private static func stoert(_ hindernis: Hindernis, _ rect: CGRect) -> Double {
        let kreis = hindernis.flaeche.kreis
        let tief = kreis.r - kreis.abstand(rect)
        guard tief > 0 else { return 0 }
        let weight: Double = hindernis.flaeche.istFluss ? 2 : 4
        return hindernis.dran ? tief * weight + 30 : (tief * weight + 3) * 0.25
    }

    /// Nah am Rand eines eigenen Stücks, ohne dessen Mitte zu verdecken. In ein großes Gefäß passt das Schild ganz hinein.
    private static func amStueck(_ eigene: [Flaeche], _ rect: CGRect, _ ort: CGPoint) -> Double {
        guard !eigene.isEmpty else { return 0 }
        var nearest = Double.infinity
        var covered = 0.0
        for flaeche in eigene {
            let kreis = flaeche.kreis
            if flaeche.istFluss && Double(rect.width) < kreis.r * 2.8 {
                nearest = min(nearest, hypot(Double(ort.x) - kreis.x, Double(ort.y) - kreis.y))
                continue
            }
            let abstand = kreis.abstand(rect)
            let ideal = kreis.r * 0.75
            let weg = abs(abstand - ideal) * (abstand > ideal ? 5 : 1)
            nearest = min(nearest, weg + abs(Double(ort.x) - kreis.x) * 0.15)
            covered += max(0, kreis.r * 0.6 - abstand) * 1.5
        }
        return nearest + covered
    }

    /// Dort, wo rundherum viel vom Haufen zu sehen bleibt. Kleine Haufen (ein Teelöffel) verdeckt das Schild nicht.
    private static func amHaufen(_ haufen: Haufen, _ rect: CGRect, _ ort: CGPoint) -> Double {
        let near = rect.insetBy(dx: -14, dy: -14)
        var around = 0, under = 0
        for punkt in haufen.punkte where near.contains(punkt) {
            if rect.contains(punkt) { under += 1 } else { around += 1 }
        }
        let small = haufen.punkte.count < 30
        let weg = hypot(Double(ort.x - haufen.mitte.x), Double(ort.y - haufen.mitte.y)) * (small ? 0.8 : 0.3)
        let wanted = min(6, Double(haufen.punkte.count) * 0.5)
        let lonely = max(0, wanted - Double(around)) * 10
        let shown = Double(min(around, 40)) * 1.2
        let hidden = small ? Double(under) * 4 : 0
        return weg + lonely - shown + hidden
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

        /// Abstand der Mitte zum nächsten Punkt des Schilds; 0, wenn das Schild die Mitte bedeckt.
        func abstand(_ rect: CGRect) -> Double {
            let dx = min(Double(rect.maxX), max(Double(rect.minX), x)) - x
            let dy = min(Double(rect.maxY), max(Double(rect.minY), y)) - y
            return hypot(dx, dy)
        }

        /// Liegt das Schild sichtbar auf dem Stück? Den äußersten Rand darf es streifen.
        func trifft(_ rect: CGRect) -> Bool { abstand(rect) < r * 0.85 }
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
    var luft: CGFloat = 10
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
        BildAuftrag(art: art, zutaten: zutaten, factor: factor, oben: Double(oben), luft: Double(luft), schilder: schilder.map { $0.wunsch },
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
    /// Ohne Menge: erklärt nur den Stand („kommt noch“). Etwas kleiner als die Mengen, aber in voller Tinte und halbfett.
    var leise = false
    /// Wächst mit der Systemschrift, höchstens um ein Viertel; ab den ganz großen Stufen stehen die Mengen unter dem Bild.
    var faktor: CGFloat = 1
    /// Zutaten mit demselben Stand, siehe `SchildWunsch.gleiche`.
    var gleiche: [Int] = []
    /// Steht vor der Menge („Fehlt:“), nur bei einzeiligen Schildern.
    var davor = ""

    private var mengeSize: CGFloat { (gross ? 34 : 17) * faktor }
    private var nameSize: CGFloat { (gross ? 16 : (leise ? 16 : 17)) * faktor }
    private var nameWeight: UIFont.Weight { leise ? .semibold : .regular }

    private func breite(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
    }

    /// Größe mit derselben Schrift gemessen, damit unter dem Schild kein Reiskorn hervorschaut.
    var wunsch: SchildWunsch {
        let left = breite(menge, mengeSize, .semibold), right = breite(name, nameSize, nameWeight)
        let gap: CGFloat = menge.isEmpty || name.isEmpty ? 0 : 5
        let vorn = davor.isEmpty ? 0 : breite(davor, nameSize, .regular) + 5
        let content = gross ? max(left, right) : vorn + left + gap + right
        let width = min(content + (gross ? 40 : (leise ? 24 : 28)), 300)
        let zeilen = (menge.isEmpty ? 0 : mengeSize * 1.2) + (name.isEmpty ? 0 : nameSize * 1.3)
        let height = gross ? zeilen + 18 : nameSize + (leise ? 12 : 17)
        return SchildWunsch(zutat: zutat, width: Double(width.rounded(.up)), height: Double(height.rounded(.up)), gleiche: gleiche)
    }

    private var form: RoundedRectangle {
        RoundedRectangle(cornerRadius: gross ? 22 : CGFloat(wunsch.height) / 2, style: .continuous)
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
                    if !davor.isEmpty { Text(davor).font(.system(size: nameSize)).foregroundStyle(Palette.tinte) }
                    if !menge.isEmpty { mengeText }
                    if !name.isEmpty { nameText.foregroundStyle(Palette.tinte) }
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, gross ? 18 : (leise ? 10 : 12))
        .frame(width: CGFloat(size.width), height: CGFloat(size.height))
        .background(form.fill(Palette.schild))
        // Feine Kante: Auf weißem Reis, Feta oder Fruchtfleisch bliebe das weiße Schild sonst ohne Rand.
        .overlay(form.strokeBorder(Palette.tinte.opacity(0.16), lineWidth: 1))
    }

    private var mengeText: some View {
        Text(menge)
            .font(.system(size: mengeSize, weight: .semibold))
            .foregroundStyle(Palette.tinte)
    }

    private var nameText: some View { Text(name).font(.system(size: nameSize, weight: leise ? .semibold : .regular)) }
}

extension IngredientLine {
    /// „Zwiebel“ aus „Zwiebel, fein gewürfelt“: Auf ein Schild passt nur der Name. „Mehl, glutenfrei“ bleibt ganz stehen.
    var kurz: String {
        var line = self
        if prefix == nil {
            line.size = nil
            line.also = nil
        }
        return ShoppingMerger.shoppingName(IngredientFormat.name(line))
    }

    /// Dieselbe Zeile ohne Zubereitung nach dem Komma („1 Zwiebel“ statt „1 Zwiebel, fein gewürfelt“).
    var kurzZeile: IngredientLine {
        guard quantity != nil || confident else { return self }
        var out = self
        out.name = ShoppingMerger.shoppingName(name)
        return out
    }
}

/// Eine Zutat in fester Größe (Listen), auf Wunsch so blass wie beim Kochen, was schon im Topf ist (abgehakt).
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
        .opacity(faded ? 0.3 : 1)
        .accessibilityHidden(true)
    }
}

/// Hauptzutaten eines Rezepts nebeneinander auf seinem Grund, jede ganz und höchstens so viele, wie Platz haben.
struct ZutatenReihe: View {
    let zutaten: [RezeptZutat]
    var size: CGFloat = 48
    @Environment(\.displayScale) private var scale

    /// Was dem Gericht den Namen gibt zuerst, dann nach Gewicht, jede Form einmal.
    private var formen: [ZutatForm] {
        let named = zutaten.filter(\.inTitle)
        let rest = zutaten.filter { !$0.inTitle }.sorted { $0.grams > $1.grams }
        var out: [ZutatForm] = []
        for zutat in named + rest where !out.contains(zutat.form) { out.append(zutat.form) }
        return out
    }

    var body: some View {
        let list = formen
        ViewThatFits(in: .horizontal) {
            reihe(Array(list.prefix(4)))
            reihe(Array(list.prefix(3)))
            reihe(Array(list.prefix(2)))
            reihe(Array(list.prefix(1)))
            Color.clear.frame(width: 1, height: 1)
        }
        .accessibilityHidden(true)
    }

    private func reihe(_ list: [ZutatForm]) -> some View {
        HStack(spacing: 6) {
            ForEach(list, id: \.self) { form in
                if let bild = MengenBildner.sofort(auftrag(form)) {
                    Image(decorative: bild.image, scale: scale)
                        .resizable()
                        .frame(width: size, height: size)
                }
            }
        }
    }

    private func auftrag(_ form: ZutatForm) -> BildAuftrag {
        BildAuftrag(art: .einzeln(form), width: Double(size), height: Double(size), scale: Double(scale))
    }
}

/// Quadratische Kachel eines Rezepts in Listen: eigenes Foto, sonst das Bild aus seinen Zutaten.
struct RezeptBild: View {
    let recipe: SavedRecipe
    var width: CGFloat
    /// Neue Woche: Ausschnitt mit den fehlenden Zutaten als blasse Umrisse. Nil = ganze Komposition wie in Listen.
    var fehlt: Set<Int>?

    var body: some View {
        if let photo = recipe.vorschau(300) {
            FotoBild(image: photo, radius: width * 0.25)
                .frame(width: width, height: width)
        } else {
            kachel
        }
    }

    @MainActor
    private var kachel: ZutatenKachel {
        guard let fehlt else { return ZutatenKachel(zutaten: recipe.zutaten, width: width) }
        if fehlt.isEmpty { return ZutatenKachel(zutaten: recipe.zutaten, width: width, art: .fenster(step: nil)) }
        return ZutatenKachel(zutaten: MengenBild.mitLuecken(recipe.zutaten, fehlt: fehlt), width: width, art: .fenster(step: 0))
    }
}

/// Quadratische Kachel aus Zutaten; ohne Zutaten eine ruhige graue Fläche.
struct ZutatenKachel: View {
    let zutaten: [RezeptZutat]
    var width: CGFloat
    var art: BildAuftrag.Art = .kachel

    var body: some View {
        Group {
            if zutaten.isEmpty { Palette.soft } else { MengenAnsicht(zutaten: zutaten, art: art) }
        }
        .frame(width: width, height: width)
        .clipShape(RoundedRectangle(cornerRadius: width * 0.25, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Fläche eines Rezepts, die ihr Feld füllt (Fries der Kochbücher, Bezahlseite).
struct RezeptFlaeche: View {
    let recipe: SavedRecipe
    /// Längste Seite des Fotos in Bildpunkten.
    var pixel: Int = 900

    var body: some View {
        if let photo = recipe.vorschau(pixel) {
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
    /// Abstand des obersten Schilds zu den Knöpfen darüber.
    var luft: CGFloat = 10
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
                MengenAnsicht(zutaten: zutaten, art: art, factor: factor, oben: top + knoepfe, luft: luft, schilder: schilder)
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
        /// Fehlende Zutaten, nur in der neuen Gestaltung gezeigt.
        var fehlt: Set<Int> = []
    }

    struct Day: Identifiable {
        let id: Date
        var isToday = false
        var entries: [Entry] = []
        var spoken = ""
    }

    let days: [Day]
    var action: ((Date) -> Void)?
    var side: CGFloat = 42
    /// Neue Gestaltung: größere Kacheln mit Abstand, bündig mit dem Text, näher am Gericht. Nur Bild und Tag: Für Namen sind sieben
    /// Spalten zu schmal, das nächste Gericht steht mit ganzem Namen unter seinem Tag (`NameUnterTag`).
    var neu = false
    /// Der Tag, dessen Gericht darunter steht: Ein grauer Strich verbindet beide.
    var benannt: Date?

    var body: some View {
        HStack(alignment: .top, spacing: neu ? StartMass.luecke : 0) {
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
        .padding(.horizontal, neu ? 0 : -4)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func column(_ day: Day) -> some View {
        VStack(spacing: 5) {
            picture(day)
                .frame(width: side, height: side)
            Text(Self.short(day.id))
                .font(Typo.small().weight(day.isToday ? .semibold : neu ? .medium : .regular))
                .foregroundStyle(day.isToday || day.id == benannt ? Palette.ink : Palette.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Capsule()
                .fill(day.isToday ? Palette.accent : day.id == benannt ? Palette.sub : Color.clear)
                .frame(width: 20, height: 3)
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        // Die Lücken gehören zur Tippfläche.
        .contentShape(Rectangle().inset(by: neu ? -StartMass.luecke / 2 : 0))
    }

    @ViewBuilder
    private func picture(_ day: Day) -> some View {
        if let first = day.entries.first {
            if let recipe = first.recipe {
                RezeptBild(recipe: recipe, width: side, fehlt: neu ? first.fehlt : nil)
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

    /// Der nächste Tag nach heute, für den etwas geplant ist.
    static func naechstes(_ days: [Day]) -> Day? {
        days.drop(while: { !$0.isToday }).dropFirst().first { !$0.entries.isEmpty }
    }

    static func short(_ day: Date) -> String {
        day.formatted(AppLanguage.dateStyle.weekday(.abbreviated)).replacingOccurrences(of: ".", with: "")
    }
}

/// Setzt den Namen eines Gerichts unter seinen Wochentag: mittig, am Rand eingerückt; nur was breiter ist als die ganze Zeile, bricht um.
struct NameUnterTag: Layout {
    /// 0 bis 6, wie die Kacheln darüber.
    let tag: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let name = subviews.first else { return .zero }
        let breite: CGFloat = proposal.width ?? name.sizeThatFits(.unspecified).width
        return CGSize(width: breite, height: mass(name, breite).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let name = subviews.first else { return }
        let size: CGSize = mass(name, bounds.width)
        let links: CGFloat = StartMass.nameLinks(tag, name: size.width, breite: bounds.width)
        name.place(at: CGPoint(x: bounds.minX + links, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(size))
    }

    private func mass(_ name: LayoutSubview, _ breite: CGFloat) -> CGSize {
        let ganz: CGSize = name.sizeThatFits(.unspecified)
        if ganz.width <= breite { return CGSize(width: ganz.width.rounded(.up), height: ganz.height) }
        let hoehe: CGFloat = name.sizeThatFits(ProposedViewSize(width: breite, height: nil)).height
        return CGSize(width: breite, height: hoehe)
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
