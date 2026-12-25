import SwiftUI
import UIKit
import PhotoCore

// Bildwelt „Aufgeschnitten“: Zutaten als flache Formen. Eine Regel überall: Punkt = noch frei oder noch nicht dabei, Form = da.
// Rechnung: Logic/Auslage.swift, Zeichnungen: Logic/ZutatFormen.swift. Alle Bilder hier sind für VoiceOver ausgeblendet,
// der Text daneben trägt die ganze Aussage.

/// Gelesene Pfade und Zutaten merken: Listen zeichnen oft, beides ändert sich selten.
@MainActor
enum ZutatCache {
    struct Layer: Sendable {
        let path: Path
        let color: Color
        /// 0 = gefüllte Fläche.
        let line: CGFloat
    }

    private static var drawings: [ZutatForm: [Layer]] = [:]
    private static var outlines: [ZutatForm: CGRect] = [:]
    private static var forms: [String: ZutatForm] = [:]
    private static var recipes: [Int: [RezeptZutat]] = [:]

    static func drawing(_ form: ZutatForm) -> [Layer] {
        if let known = drawings[form] { return known }
        let made = form.parts.map { part in
            Layer(path: ZutatPfad.path(part.path), color: color(part.hex), line: CGFloat(part.line))
        }
        drawings[form] = made
        return made
    }

    /// Sichtbarer Umriss einer Zeichnung in ihrem Feld 100 × 100.
    static func outline(_ form: ZutatForm) -> CGRect {
        if let known = outlines[form] { return known }
        let made = drawing(form).reduce(CGRect.null) { box, layer in
            box.union(layer.path.boundingRect.insetBy(dx: -layer.line / 2, dy: -layer.line / 2))
        }
        outlines[form] = made
        return made
    }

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

    private static func color(_ hex: UInt32) -> Color {
        Color(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255, opacity: 1)
    }
}

extension SavedRecipe {
    @MainActor
    var zutaten: [RezeptZutat] { ZutatCache.zutaten(title: title, ingredients: ingredients, steps: steps) }

    /// Eigenes Foto (oder das Bild der Webseite), falls vorhanden.
    var photo: UIImage? { imageData.flatMap { UIImage(data: $0) } }
}

/// Liest die Pfade aus ZutatFormen.swift (nur M, L, C und Z, alles in absoluten Zahlen).
enum ZutatPfad {
    static func path(_ text: String) -> Path {
        var path = Path()
        var command: Character = "M"
        var numbers: [CGFloat] = []
        var digits = ""

        func endNumber() {
            if let value = Double(digits) { numbers.append(CGFloat(value)) }
            digits = ""
        }
        func endCommand() {
            endNumber()
            var index = 0
            func point() -> CGPoint {
                defer { index += 2 }
                return CGPoint(x: numbers[index], y: numbers[index + 1])
            }
            switch command {
            case "M" where numbers.count == 2: path.move(to: point())
            case "L" where numbers.count == 2: path.addLine(to: point())
            case "C" where numbers.count == 6:
                let first = point(), second = point(), end = point()
                path.addCurve(to: end, control1: first, control2: second)
            case "Z": path.closeSubpath()
            default: break
            }
            numbers = []
        }

        var started = false
        for character in text {
            switch character {
            case "M", "L", "C", "Z":
                if started { endCommand() }
                started = true
                command = character
            case " ": endNumber()
            default: digits.append(character)
            }
        }
        if started { endCommand() }
        return path
    }
}

enum ZutatMaler {
    /// Zeichnet eine Form (Feld 100 × 100) in `rect`.
    static func draw(_ layers: [ZutatCache.Layer], in rect: CGRect, context: GraphicsContext) {
        var inner = context
        inner.translateBy(x: rect.minX, y: rect.minY)
        inner.scaleBy(x: rect.width / 100, y: rect.height / 100)
        for layer in layers {
            if layer.line > 0 {
                inner.stroke(layer.path, with: .color(layer.color), style: StrokeStyle(lineWidth: layer.line, lineCap: .round, lineJoin: .round))
            } else {
                inner.fill(layer.path, with: .color(layer.color))
            }
        }
    }

    /// Schmaler Rand in der Farbe des Grundes, damit sich Zutaten voreinander klar trennen.
    static func cut(_ layers: [ZutatCache.Layer], in rect: CGRect, width: CGFloat, color: Color, context: GraphicsContext) {
        var inner = context
        inner.translateBy(x: rect.minX, y: rect.minY)
        inner.scaleBy(x: rect.width / 100, y: rect.height / 100)
        let edge = width * 2 / rect.width * 100
        for layer in layers {
            inner.stroke(layer.path, with: .color(color), style: StrokeStyle(lineWidth: layer.line + edge, lineCap: .round, lineJoin: .round))
            if layer.line == 0 { inner.fill(layer.path, with: .color(color)) }
        }
    }
}

/// Eine Zutat. Füllt das Feld, das ihr die Umgebung gibt.
struct ZutatBild: View {
    let form: ZutatForm

    var body: some View {
        let layers = ZutatCache.drawing(form)
        Canvas { context, size in
            let side = min(size.width, size.height)
            let area = CGRect(x: (size.width - side) / 2, y: (size.height - side) / 2, width: side, height: side)
            ZutatMaler.draw(layers, in: area.insetBy(dx: side * 0.01, dy: side * 0.01), context: context)
        }
        .accessibilityHidden(true)
    }
}

/// Zutat in fester Größe, auf Wunsch blass (abgehakt).
struct ZutatIcon: View {
    let form: ZutatForm
    var size: CGFloat
    var faded = false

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
        ZutatBild(form: form)
            .frame(width: size, height: size)
            .opacity(faded ? 0.4 : 1)
    }
}

/// Punkt: noch frei oder noch nicht dabei.
struct FreiPunkt: View {
    var size: CGFloat
    var dot: CGFloat = 7

    var body: some View {
        Circle()
            .fill(Palette.dot)
            .frame(width: dot, height: dot)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - Auslage

/// Ordnet die Teile an (Rechnung in `Zutaten.place`). Höhe höchstens `ratio` × Breite.
struct AuslageLayout: Layout {
    var big: [Bool]
    var ratio: CGFloat
    var minColumns: Int

    private func placed(_ width: CGFloat) -> (rects: [CGRect], height: CGFloat) {
        Zutaten.place(big, width: width, maxHeight: width * ratio, minColumns: minColumns)
    }

    private func width(_ proposal: ProposedViewSize) -> CGFloat {
        guard let width = proposal.width, width.isFinite else { return 353 }
        return max(1, width)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = self.width(proposal)
        return CGSize(width: width, height: placed(width).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rects = placed(bounds.width).rects
        for (index, view) in subviews.enumerated() where index < rects.count {
            let rect = rects[index]
            view.place(at: CGPoint(x: bounds.minX + rect.minX, y: bounds.minY + rect.minY), anchor: .topLeading,
                       proposal: ProposedViewSize(rect.size))
        }
    }
}

/// Alle Zutaten eines Rezepts, aufgeschnitten und in echter Stückzahl.
struct Auslage: View {
    let teile: [Teil]
    /// Größte Höhe im Verhältnis zur Breite.
    var ratio: CGFloat = 0.66
    var minColumns = 5
    /// Teile erscheinen nacheinander in der Reihenfolge der Schritte (Seite „Guten Appetit!“).
    var entrance = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    init(_ zutaten: [RezeptZutat], factor: Double = 1, ratio: CGFloat = 0.66, minColumns: Int = 5, entrance: Bool = false, even: Bool = false) {
        teile = Zutaten.teile(zutaten, factor: factor, even: even)
        self.ratio = ratio
        self.minColumns = minColumns
        self.entrance = entrance
    }

    var body: some View {
        let hidden = entrance && !shown
        let order = Self.order(teile)
        AuslageLayout(big: teile.map(\.big), ratio: ratio, minColumns: minColumns) {
            ForEach(teile) { teil in
                TeilView(teil: teil)
                    .scaleEffect(hidden && !reduceMotion ? 0.4 : 1)
                    .opacity(hidden ? 0 : 1)
                    .animation(reduceMotion ? .easeInOut(duration: 0.2)
                               : .spring(duration: 0.35).delay(Double(order[teil.id] ?? 0) * 0.04), value: shown)
                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.scale(scale: 0.2).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity)
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.35), value: teile)
        .onAppear { shown = true }
        .accessibilityHidden(true)
    }

    static func order(_ teile: [Teil]) -> [String: Int] {
        let sorted = teile.enumerated().sorted { ($0.element.firstStep, $0.offset) < ($1.element.firstStep, $1.offset) }
        return Dictionary(sorted.enumerated().map { ($0.element.element.id, $0.offset) }, uniquingKeysWith: { a, _ in a })
    }
}

/// Schlussbild „Guten Appetit!“: Alles, was in den Schritten dazukam, liegt angerichtet auf einem Teller.
struct FertigTeller: View {
    let teile: [Teil]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    init(_ zutaten: [RezeptZutat], factor: Double = 1) {
        teile = Zutaten.angerichtet(zutaten, factor: factor)
    }

    var body: some View {
        let places = Zutaten.tellerPlaetze(teile.count)
        let order = Auslage.order(teile)
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack(alignment: .topLeading) {
                Circle().fill(Palette.plate)
                Circle().fill(Palette.plateInner).padding(side * 0.06)
                Circle().strokeBorder(Palette.plate, lineWidth: 1.5).padding(side * 0.085)
                ForEach(Array(teile.enumerated()), id: \.element.id) { index, teil in
                    let place = index < places.count ? places[index] : .zero
                    TeilView(teil: teil)
                        .scaleEffect(shown || reduceMotion ? 1 : 0.4)
                        .opacity(shown ? 1 : 0)
                        .animation(reduceMotion ? .easeInOut(duration: 0.2)
                                   : .spring(duration: 0.35).delay(Double(order[teil.id] ?? 0) * 0.06), value: shown)
                        .frame(width: place.width * side, height: place.height * side)
                        .offset(x: place.minX * side, y: place.minY * side)
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear { shown = true }
        .accessibilityHidden(true)
    }
}

/// Ein Teil: Das zweite Stück liegt nie genau wie das erste (ganze Frucht, gespiegelt oder leicht gedreht).
private struct TeilView: View {
    let teil: Teil

    private var form: ZutatForm {
        switch (teil.form, teil.copy % 2) {
        case (.zitrone, 1): return .zitroneGanz
        case (.tomate, 1): return .tomateGanz
        case (.reis, _): return teil.big ? .reisGross : .reis
        default: return teil.form
        }
    }

    private var turn: Double {
        guard teil.copy > 0 else { return 0 }
        return [0, -8, 7, -4][teil.copy % 4]
    }

    var body: some View {
        ZutatBild(form: form)
            .scaleEffect(x: teil.copy % 2 == 1 && form == teil.form ? -1 : 1, y: 1)
            .rotationEffect(.degrees(turn))
            .scaleEffect(teil.small ? 0.8 : (teil.copy > 0 ? 0.96 : 1))
    }
}

/// Eine Zutat in echter Stückzahl, groß (Einkauf im Laden): ein bis zwei nebeneinander, drei bis sechs im Raster,
/// darüber und bei Mengen („500 g“) ein einziges Bild.
struct StueckBild: View {
    let form: ZutatForm
    /// Nil oder mehr als sechs: ein Bild, die Zahl steht darunter.
    let pieces: Int?
    var height: CGFloat = 176

    var body: some View {
        let count = pieces.map { (1...6).contains($0) ? $0 : 1 } ?? 1
        let columns = count <= 2 ? count : (count == 4 ? 2 : 3)
        let rows = (count + columns - 1) / columns
        let gap: CGFloat = 14
        let side = rows == 1 ? (columns == 3 ? height * 0.6 : height) : (height - gap) / 2
        VStack(alignment: .leading, spacing: gap) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: gap) {
                    ForEach(0..<columns, id: \.self) { column in
                        let index = row * columns + column
                        if index < count {
                            TeilView(teil: Teil(id: "\(index)", form: form, big: false, small: false, copy: index, firstStep: 0))
                                .aspectRatio(1, contentMode: .fit)
                                .frame(maxWidth: side)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }
}

// MARK: - Zeichen

/// Kleines Bild eines Rezepts: eine große Hauptzutat, daneben zwei kleine. Ohne Zutaten ein leerer Kreis (freier Platz).
/// Breite `width`, Höhe 70 % davon.
struct Zeichen: View {
    let forms: [ZutatForm]
    var width: CGFloat

    static let ratio: CGFloat = 0.7

    init(forms: [ZutatForm] = [], width: CGFloat) {
        self.forms = forms
        self.width = width
    }

    init(_ zutaten: [RezeptZutat], width: CGFloat) {
        self.init(forms: Zutaten.zeichen(zutaten), width: width)
    }

    var body: some View {
        let drawings = forms.map { ZutatCache.drawing($0) }
        Canvas { context, size in
            let w = size.width
            if drawings.isEmpty {
                let side = min(w * 0.5, size.height) - 2
                let ring = CGRect(x: (w - side) / 2, y: (size.height - side) / 2, width: side, height: side)
                context.stroke(Path(ellipseIn: ring), with: .color(Palette.dot), lineWidth: 1.6)
                return
            }
            let slots = [CGRect(x: 0, y: 0, width: w * 0.7, height: w * 0.7),
                         CGRect(x: w * 0.735, y: w * 0.055, width: w * 0.265, height: w * 0.265),
                         CGRect(x: w * 0.735, y: w * 0.38, width: w * 0.265, height: w * 0.265)]
            for (index, slot) in slots.enumerated() where index < drawings.count {
                ZutatMaler.draw(drawings[index], in: slot, context: context)
            }
        }
        .frame(width: width, height: width * Self.ratio)
        .accessibilityHidden(true)
    }
}

/// Bild eines Rezepts in Listen: eigenes Foto, sonst das Zeichen aus seinen Zutaten.
struct RezeptBild: View {
    let recipe: SavedRecipe
    var width: CGFloat

    var body: some View {
        if let photo = recipe.photo {
            FotoBild(image: photo, radius: min(14, width * 0.16))
                .frame(width: width, height: width * Zeichen.ratio)
        } else {
            Zeichen(recipe.zutaten, width: width)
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

/// Zutatenzeichen auf einem Foto: ruhige Fläche in der Ecke, damit das Gericht und seine Zutaten zusammen zu sehen sind.
private struct FotoZeichen: View {
    let zutaten: [RezeptZutat]
    var width: CGFloat

    var body: some View {
        if !zutaten.isEmpty {
            Zeichen(zutaten, width: width)
                .padding(width * 0.14)
                .background(RoundedRectangle(cornerRadius: width * 0.26, style: .continuous).fill(Palette.bg))
        }
    }
}

/// Kopf der Rezeptseite mit Foto: das Gericht von Rand zu Rand, die Zutaten klein dazu.
struct RezeptFotoKopf: View {
    let image: UIImage
    let zutaten: [RezeptZutat]
    /// Breite zu Höhe.
    var shape: CGFloat = 1.35

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .aspectRatio(shape, contentMode: .fit)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .overlay(alignment: .bottomLeading) {
                FotoZeichen(zutaten: zutaten, width: 58)
                    .padding(.leading, 20)
                    .padding(.bottom, 16)
            }
            .accessibilityHidden(true)
    }
}

/// Kachel mit Foto (Kochbücher).
struct FotoKachel: View {
    let image: UIImage
    let zutaten: [RezeptZutat]

    var body: some View {
        FotoBild(image: image)
            .overlay(alignment: .bottomLeading) {
                FotoZeichen(zutaten: zutaten, width: 34).padding(8)
            }
    }
}

/// Großes Bild eines Rezepts: eigenes Foto, sonst die Komposition aus seinen Zutaten bis an den Bildschirmrand.
struct RezeptBuehne: View {
    let recipe: SavedRecipe
    /// Höhe zu Breite; bei sehr großer Schrift flacher.
    var ratio: CGFloat = Stillleben.ratio

    var body: some View {
        if let photo = recipe.photo {
            FotoBild(image: photo)
                .frame(maxWidth: .infinity)
                .aspectRatio(1 / ratio, contentMode: .fit)
        } else if !recipe.zutaten.isEmpty {
            StilllebenBild(recipe.zutaten, ratio: ratio)
                .padding(.horizontal, -20)
        }
    }
}

/// Zeichnet `Stillleben`: Hauptzutat groß und angeschnitten, die übrigen davor.
struct StilllebenBild: View {
    let forms: [ZutatForm]
    var ratio: CGFloat
    /// Farbe des Grundes, für den schmalen Rand zwischen den Zutaten.
    var ground: Color
    var companions: Int

    init(_ zutaten: [RezeptZutat], ratio: CGFloat = Stillleben.ratio, ground: Color = Palette.bg, companions: Int = Stillleben.companions) {
        forms = Stillleben.forms(zutaten)
        self.companions = companions
        self.ratio = ratio
        self.ground = ground
    }

    var body: some View {
        let picture = Stillleben.place(forms, companions: companions, outline: { ZutatCache.outline($0) })
        let drawings = picture.pieces.map { ZutatCache.drawing($0.form) }
        Canvas { context, size in
            // Ist das Bild flacher als die Komposition, bleibt sie ganz und hält sich an den Rand mit der Hauptzutat.
            let width = min(size.width, size.height / Stillleben.ratio)
            let left = picture.isLeft ? 0 : size.width - width
            for (index, piece) in picture.pieces.enumerated() {
                let area = CGRect(x: left + piece.field.minX * width, y: piece.field.minY * width,
                                  width: piece.field.width * width, height: piece.field.height * width)
                if index > 0 { ZutatMaler.cut(drawings[index], in: area, width: width * 0.008, color: ground, context: context) }
                ZutatMaler.draw(drawings[index], in: area, context: context)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1 / ratio, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Freier Eintrag („Reste“, „Essen gehen“): Teller mit Gabel und Messer. Steht nie ohne Text.
struct Teller: View {
    var width: CGFloat

    var body: some View {
        Canvas { context, size in
            var c = context
            c.scaleBy(x: size.width / 100, y: size.width / 100)
            c.fill(Path(ellipseIn: CGRect(x: 21, y: 6, width: 58, height: 58)), with: .color(Palette.plate))
            c.fill(Path(ellipseIn: CGRect(x: 31, y: 16, width: 38, height: 38)), with: .color(Palette.plateInner))
            var tools = Path()
            // Gabel links: Stiel und drei Zinken.
            tools.move(to: CGPoint(x: 9, y: 28))
            tools.addLine(to: CGPoint(x: 9, y: 62))
            for x in [3.5, 9.0, 14.5] {
                tools.move(to: CGPoint(x: x, y: 8))
                tools.addLine(to: CGPoint(x: x, y: 21))
            }
            tools.move(to: CGPoint(x: 3.5, y: 21))
            tools.addQuadCurve(to: CGPoint(x: 14.5, y: 21), control: CGPoint(x: 9, y: 32))
            tools.move(to: CGPoint(x: 90, y: 40))
            tools.addLine(to: CGPoint(x: 90, y: 62))
            c.stroke(tools, with: .color(Palette.cutlery), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
            // Messer rechts.
            var blade = Path()
            blade.move(to: CGPoint(x: 88, y: 7))
            blade.addQuadCurve(to: CGPoint(x: 97, y: 42), control: CGPoint(x: 99, y: 18))
            blade.addLine(to: CGPoint(x: 88, y: 42))
            blade.closeSubpath()
            c.fill(blade, with: .color(Palette.cutlery))
        }
        .frame(width: width, height: width * Zeichen.ratio)
        .accessibilityHidden(true)
    }
}

// MARK: - Die Woche

/// Sieben Zeichen: das Rezept des Tages, der Teller für freie Einträge, ein leerer Kreis für freie Tage. Heute mit Safranstrich.
struct WochenZeile: View {
    struct Entry: Identifiable {
        let id: UUID
        /// `nil` = freier Eintrag („Reste“).
        var recipe: SavedRecipe?
        /// Beispiel ohne gespeichertes Rezept (Begrüßung).
        var example: [RezeptZutat] = []
    }

    struct Day: Identifiable {
        let id: Date
        var isToday = false
        var entries: [Entry] = []
        var spoken = ""
    }

    let days: [Day]
    var action: ((Date) -> Void)?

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
        .padding(.horizontal, -2)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func column(_ day: Day) -> some View {
        VStack(spacing: 8) {
            picture(day)
                .frame(height: 32)
            Text(Self.short(day.id))
                .font(Typo.small().weight(day.isToday ? .semibold : .regular))
                .foregroundStyle(day.isToday ? Palette.ink : Palette.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Capsule()
                .fill(day.isToday ? Palette.accent : Color.clear)
                .frame(width: 20, height: 3)
                .padding(.top, -4)
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func picture(_ day: Day) -> some View {
        if let first = day.entries.first {
            if let recipe = first.recipe {
                RezeptBild(recipe: recipe, width: 45)
            } else if !first.example.isEmpty {
                Zeichen(first.example, width: 45)
            } else {
                Teller(width: 40)
            }
        } else {
            Zeichen(width: 42)
        }
    }

    static func short(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)).replacingOccurrences(of: ".", with: "")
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

/// Leere Seite: eine Form, daneben freie Plätze, eine Aussage und höchstens ein Knopf.
struct LeereSeite<Actions: View>: View {
    let form: ZutatForm
    let title: String
    let text: String
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                ZutatIcon(form: form, size: 64)
                ForEach(0..<4, id: \.self) { _ in
                    FreiPunkt(size: 12, dot: 10).frame(maxWidth: .infinity)
                }
            }
            LeerText(title: title, text: text)
                .padding(.top, 30)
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
}

/// Bild des Beispielrezepts mit Namen (leerer Start).
struct BeispielBild: View {
    var ratio: CGFloat = Stillleben.ratio

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            StilllebenBild(Beispiele.zutaten("risotto"), ratio: ratio)
                .padding(.horizontal, -20)
            Text(T("home.example", T("demo.risotto.title")))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Begrüßung: aus einem Link wird ein Rezept, daraus der Wochenplan, daraus die Einkaufsliste. Alles aus den Beispielrezepten.
struct AblaufBild: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            step(1, T("add.link")) {
                HStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "link").font(.system(size: 16, weight: .semibold))
                        Capsule().fill(Palette.line2).frame(width: 74, height: 6)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .overlay(Capsule().strokeBorder(Palette.line2, lineWidth: Look.line))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.sub)
                    Zeichen(Beispiele.zutaten("risotto"), width: 72)
                    Spacer(minLength: 0)
                }
            }
            step(2, T("flow.plan")) { WochenZeile(days: week) }
            step(3, T("flow.shop")) {
                HStack(spacing: 0) {
                    ForEach(Array(Beispiele.zutaten("risotto").prefix(7).enumerated()), id: \.offset) { index, zutat in
                        if index > 0 { Spacer(minLength: 4) }
                        ZutatIcon(form: zutat.form, size: 38)
                    }
                }
            }
            Text(T("home.example", T("demo.risotto.title")))
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func step<Picture: View>(_ number: Int, _ title: String, @ViewBuilder picture: () -> Picture) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            (Text(verbatim: "\(number)  ").foregroundColor(Palette.sub) + Text(title).foregroundColor(Palette.ink))
                .font(Typo.rowTitle())
                .fixedSize(horizontal: false, vertical: true)
            picture()
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Montag, Mittwoch und Freitag sind belegt.
    private var week: [WochenZeile.Day] {
        let plan = [0: "apple", 2: "risotto", 4: "shakshuka"]
        return Week.days(from: Week.start(of: CoreClock.now)).enumerated().map { index, day in
            let entries = plan[index].map { [WochenZeile.Entry(id: UUID(), example: Beispiele.zutaten($0))] } ?? []
            return WochenZeile.Day(id: day, entries: entries)
        }
    }
}
