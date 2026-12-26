import SwiftUI
import UIKit
import PhotoCore

// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): Das Foto ist das Schaufenster; in seiner ausgesparten Ecke unten rechts
// steht genau eine Angabe (Preis oder Name der Börse). Einziger Baustein dafür auf allen Seiten. Passt die Angabe nicht in die
// Ecke, ist die Schrift sehr groß oder läge die Ecke auf der Ware, bleibt das Foto ganz und die Angabe steht darunter.

/// Wo die Ecke verwendet wird: Maße nach Entwurf (Außenradius 32, innen 24; kleine Kacheln 22/16).
enum PhotoCornerKind: CaseIterable {
    /// Kachel, großes Teil auf Start und Fahrplan, Seite eines Teils, Preisseite, Börsenname, Verkauf eintragen, Augenblick des
    /// Verkaufs, Bezahlseite.
    case tile, hero, draft, price, market, sale, moment, pay

    /// Größte und kleinste Schrift der Angabe.
    var fontSizes: ClosedRange<CGFloat> { sizes(width: 393) }

    func sizes(width: CGFloat) -> ClosedRange<CGFloat> {
        let narrow = width < 360
        switch self {
        case .tile: return 17...23
        case .hero: return 28...44
        case .draft: return 32...(narrow ? 44 : 56)
        case .price: return 34...(narrow ? 64 : width < 390 ? 80 : 88)
        case .market: return 24...38
        case .sale: return 34...(narrow ? 52 : 64)
        case .moment: return 34...(narrow ? 60 : 72)
        case .pay: return 13...19
        }
    }
    var weight: UIFont.Weight {
        switch self {
        case .tile, .hero, .pay: return .regular
        case .draft, .price, .sale, .moment: return .light
        case .market: return .semibold
        }
    }
    /// Höchstens gut die halbe Breite; nur der Name einer Börse und die kleinen Kacheln dürfen mehr. Oben bleibt Platz für den runden Knopf.
    var limit: CGSize {
        switch self {
        case .tile, .pay: return CGSize(width: 0.68, height: 0.5)
        case .hero, .draft, .price, .sale, .moment: return CGSize(width: 0.55, height: 0.58)
        case .market: return CGSize(width: 0.76, height: 0.58)
        }
    }
    private var isSmall: Bool { self == .tile || self == .pay }
    var outerRadius: CGFloat { isSmall ? 22 : 32 }
    var innerRadius: CGFloat { isSmall ? 16 : 24 }
    /// Luft um die Angabe: links zur Rundung, rechts zum Rand, oben.
    var padding: (leading: CGFloat, trailing: CGFloat, top: CGFloat) {
        switch self {
        case .tile: return (12, 8, 13)
        case .pay: return (10, 8, 11)
        case .hero: return (18, 8, 16)
        case .draft, .market, .price, .sale, .moment: return (22, 8, 18)
        }
    }
    /// Schrift, wenn die Angabe unter dem Foto steht.
    var belowSize: CGFloat {
        switch self {
        case .tile, .pay: return 23
        case .hero, .market: return 36
        case .draft, .sale: return 44
        case .moment: return 60
        case .price: return 80
        }
    }
    /// Breite, für die das Bild geladen wird.
    var points: CGFloat { isSmall ? 220 : 420 }
}

/// Ergebnis der Rechnung: Ecke mit Größe und Schrift oder `cut == nil` (Angabe unter dem Foto), dazu der Bildausschnitt.
struct PhotoCornerPlacement: Equatable {
    var cut: CGSize?
    var fontSize: CGFloat
    /// Lage des Ausschnitts (0 bis 1) und Vergrößerung gegenüber „füllt den Rahmen“.
    var focus: CGPoint
    var zoom: CGFloat
    /// Ganzes Foto im Rahmen statt eines Ausschnitts: seine Lage; daneben bleibt ruhige Fläche.
    var whole: CGRect? = nil
}

/// Reine Rechnung ohne Ansicht (testbar).
enum PhotoCornerRule {
    /// Mindestabstand der Ware zur Ecke; an kleinen Kacheln entsprechend weniger.
    static let gap: CGFloat = 12
    static func room(_ kind: PhotoCornerKind) -> CGFloat { kind == .tile || kind == .pay ? gap / 2 : gap }
    /// Beginn oben: Kragen und Etikett gehören ins Bild.
    static let standard = CGPoint(x: 0.5, y: 0.12)

    /// Üblicher Ausschnitt; ist bekannt, wo die Ware liegt, beginnt er knapp über ihr: Kragen und Lehne werden nie angeschnitten.
    static func start(frame: CGSize, photo: CGSize?, map: PhotoMap?) -> CGPoint {
        guard frame.width > 0, frame.height > 0, let photo, photo.width > 0, photo.height > 0, let top = map?.wareTop else { return standard }
        let height = scaled(frame: frame, photo: photo, zoom: 1).height
        let hidden = height - frame.height
        guard hidden > 1 else { return standard }
        return CGPoint(x: standard.x, y: min(standard.y, max(0, (top - 0.03) * height / hidden)))
    }

    static func measure(_ text: String, size: CGFloat, weight: UIFont.Weight) -> CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let width = (text as NSString).size(withAttributes: [.font: font, .kern: -0.035 * size]).width
        return CGSize(width: width.rounded(.up), height: font.lineHeight)
    }

    /// Zweite Zeile („Vorschlag“ und Stift): Größe, Zeilenhöhe, Luft darüber.
    static let noteSize: CGFloat = 13
    static let noteHeight: CGFloat = 16
    static let noteGap: CGFloat = 9
    static let pencil: CGFloat = 17

    /// Höhe der Ziffern über der Grundlinie; bei Namen dazu die Unterlängen.
    static func digits(_ size: CGFloat, kind: PhotoCornerKind) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: kind.weight)
        return (font.capHeight + (kind == .market ? 0.2 * size : 0)).rounded(.up)
    }

    /// Platzbedarf der Angabe bei der größten Schrift, die in die Grenzen passt; `nil` = passt nicht. `largest`: höchstens diese Schrift.
    static func cut(_ label: String, kind: PhotoCornerKind, frame: CGSize, note: String? = nil, editable: Bool = false,
                    largest: CGFloat = .infinity) -> (size: CGSize, font: CGFloat)? {
        let limit = CGSize(width: frame.width * kind.limit.width, height: frame.height * kind.limit.height)
        let pad = kind.padding
        let sizes = kind.sizes(width: frame.width + 24)
        let second = note.map { measure($0, size: noteSize, weight: .regular).width + (editable ? pencil : 0) } ?? 0
        var font = min(sizes.upperBound, largest)
        while font >= sizes.lowerBound {
            let text = measure(label, size: font, weight: kind.weight).width
            // Die Ziffern sitzen auf der Unterkante des Fotos, mit zweiter Zeile diese.
            let height = pad.top + digits(font, kind: kind) + (note == nil ? 0 : noteGap + noteHeight)
            let size = CGSize(width: max(text, second) + pad.leading + pad.trailing, height: height)
            if size.width <= limit.width, size.height <= limit.height { return (size, font) }
            font -= 1
        }
        return nil
    }

    /// Möbel und Geräte im Hochformat: Der Rahmen schnitte viel vom Teil weg, darum steht das Foto ganz darin.
    static func showsWhole(photo: CGSize, frame: CGSize) -> Bool {
        guard frame.width > 0, frame.height > 0, photo.width > 0, photo.height >= photo.width else { return false }
        return frame.height * photo.width / photo.height <= frame.width * 0.92
    }

    static let sliver: CGFloat = 32

    /// Das ganze Foto im Rahmen, mittig, soweit es die Ecke nicht berührt. Lieber eine etwas kleinere Schrift als ein kleineres Foto; reicht
    /// das nicht, wird das Foto kleiner und steht links von der Ecke oder über ihr, je nachdem, wo es größer bleibt.
    static func whole(_ label: String?, kind: PhotoCornerKind, frame: CGSize, photo: CGSize, note: String? = nil, editable: Bool = false,
                      largeType: Bool = false) -> PhotoCornerPlacement {
        let full = CGSize(width: frame.height * photo.width / photo.height, height: frame.height)
        func placed(_ scale: CGFloat, cut: CGSize?, font: CGFloat, above: Bool) -> PhotoCornerPlacement {
            let size = CGSize(width: full.width * scale, height: full.height * scale)
            let middle = (frame.width - size.width) / 2
            let beside = above ? middle : min(middle, frame.width - (cut.map { $0.width + room(kind) / 2 } ?? 0) - size.width)
            // Bliebe links nur ein schmaler Streifen, schließt das Foto mit dem Rahmen ab.
            let x = beside < middle && beside < sliver ? 0 : beside
            let rect = CGRect(x: max(x, 0), y: above ? 0 : (frame.height - size.height) / 2, width: size.width, height: size.height)
            return PhotoCornerPlacement(cut: cut, fontSize: font, focus: standard, zoom: 1, whole: rect)
        }
        let alone = placed(1, cut: nil, font: kind.belowSize, above: false)
        guard let label, !label.isEmpty, !largeType else { return alone }
        var best: (scale: CGFloat, place: PhotoCornerPlacement)?
        var next = cut(label, kind: kind, frame: frame, note: note, editable: editable)
        while let fit = next {
            let beside = min((frame.width - fit.size.width - room(kind) / 2) / full.width, 1)
            let above = min((frame.height - fit.size.height - room(kind) / 2) / full.height, frame.width / full.width)
            if beside >= 0.999 { return placed(1, cut: fit.size, font: fit.font, above: false) }
            let scale = max(beside, above)
            if scale > (best?.scale ?? 0) { best = (scale, placed(scale, cut: fit.size, font: fit.font, above: above > beside)) }
            next = cut(label, kind: kind, frame: frame, note: note, editable: editable, largest: fit.font - 1)
        }
        return best?.place ?? alone
    }

    static func place(_ label: String?, kind: PhotoCornerKind, frame: CGSize, photo: CGSize?, map: PhotoMap?, note: String? = nil,
                      editable: Bool = false, whole: Bool = false, largeType: Bool = false) -> PhotoCornerPlacement {
        let usualFocus = start(frame: frame, photo: photo, map: map)
        let below = PhotoCornerPlacement(cut: nil, fontSize: kind.belowSize, focus: usualFocus, zoom: 1)
        guard let label, !label.isEmpty, !largeType, frame.width > 0, frame.height > 0,
              let fit = cut(label, kind: kind, frame: frame, note: note, editable: editable) else { return below }
        var placed = PhotoCornerPlacement(cut: fit.size, fontSize: fit.font, focus: usualFocus, zoom: 1)
        // Möbel, Geräte und die kleinen Fotos der Bezahlseite behalten die Ecke immer, Fotos ohne Karte bleiben beim üblichen Ausschnitt.
        guard !whole, kind != .pay, let photo, photo.width > 0, photo.height > 0, let map else { return placed }

        let gap = Self.room(kind)
        struct Option { let focus: CGPoint; let zoom: CGFloat; let clear: Bool; let kept: Double }
        let known = map.ware != nil
        // Unruhiger Hintergrund: Wo die Ware liegt, ist unbekannt; dann nur wenig verschieben, damit nichts abgeschnitten wird.
        let xs: [CGFloat] = known ? [0.5, 0.3, 0.7, 0, 1] : [0.5, 0.35, 0.65]
        let ys: [CGFloat] = known ? [usualFocus.y, 0.12, 0, 0.3, 0.5, 0.75, 1] : [0.12, 0.3, 0.5]
        let zooms: [CGFloat] = known ? [1, 1.12, 1.22] : [1]
        var options: [Option] = []
        for zoom in zooms {
            for y in ys {
                for x in xs {
                    let seen = visible(frame: frame, photo: photo, focus: CGPoint(x: x, y: y), zoom: zoom)
                    let unit = CGSize(width: seen.width / frame.width, height: seen.height / frame.height)
                    let zone = CGRect(x: seen.maxX - (fit.size.width + gap) * unit.width, y: seen.maxY - (fit.size.height + gap) * unit.height,
                                      width: (fit.size.width + gap) * unit.width, height: (fit.size.height + gap) * unit.height)
                    if known {
                        let edge = CGRect(x: seen.minX, y: seen.maxY - 1.6 / CGFloat(PhotoMap.side), width: zone.minX - seen.minX,
                                          height: 1.6 / CGFloat(PhotoMap.side))
                        let clear = map.wareShare(in: zone) <= 0.08
                        // Läuft die Ware unten breit aus dem Bild, schneidet die Ecke nur Stoff an, keinen Umriss.
                        guard clear || map.wareShare(in: edge) >= 0.6 else { continue }
                        options.append(Option(focus: CGPoint(x: x, y: y), zoom: zoom, clear: clear, kept: map.wareKept(in: seen)))
                    } else if map.noise(in: zone) <= 0.13 {
                        options.append(Option(focus: CGPoint(x: x, y: y), zoom: zoom, clear: true, kept: 1))
                    }
                }
            }
        }
        // Gemessen am üblichen Ausschnitt darf höchstens ein kleiner Teil der Ware verloren gehen.
        let usual = map.wareKept(in: visible(frame: frame, photo: photo, focus: usualFocus, zoom: 1))
        let good = options.filter { $0.kept >= 0.85 * usual }
        guard let best = good.first(where: \.clear) ?? good.first else { return below }
        placed.focus = best.focus
        placed.zoom = best.zoom
        return placed
    }

    /// Größe des Bildes im Rahmen (füllt ihn, mal `zoom`).
    static func scaled(frame: CGSize, photo: CGSize, zoom: CGFloat) -> CGSize {
        let scale = max(frame.width / photo.width, frame.height / photo.height) * zoom
        return CGSize(width: photo.width * scale, height: photo.height * scale)
    }

    /// Sichtbarer Teil des Fotos in Einheiten 0 bis 1.
    static func visible(frame: CGSize, photo: CGSize, focus: CGPoint, zoom: CGFloat) -> CGRect {
        let size = scaled(frame: frame, photo: photo, zoom: zoom)
        return CGRect(x: (size.width - frame.width) * focus.x / size.width, y: (size.height - frame.height) * focus.y / size.height,
                      width: frame.width / size.width, height: frame.height / size.height)
    }
}

/// Umriss des Fotos mit ausgesparter Ecke unten rechts; `cut == .zero`: gewöhnliches gerundetes Rechteck.
struct PhotoCornerShape: Shape {
    var cut: CGSize = .zero
    var outer: CGFloat
    var inner: CGFloat

    /// Die Ecke wächst und schrumpft weich (Augenblick des Verkaufs).
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(cut.width, cut.height) }
        set { cut = CGSize(width: newValue.first, height: newValue.second) }
    }

    func path(in rect: CGRect) -> Path {
        guard cut.width > 4, cut.height > 4 else {
            return Path(roundedRect: rect, cornerRadius: outer, style: .continuous)
        }
        let r = min(inner, cut.width / 2, cut.height / 2)
        let (left, top, right, bottom) = (rect.minX, rect.minY, rect.maxX, rect.maxY)
        let (x, y) = (right - cut.width, bottom - cut.height)
        var path = Path()
        path.move(to: CGPoint(x: left + outer, y: top))
        path.addArc(tangent1End: CGPoint(x: right, y: top), tangent2End: CGPoint(x: right, y: bottom), radius: outer)
        path.addArc(tangent1End: CGPoint(x: right, y: y), tangent2End: CGPoint(x: x, y: y), radius: r)
        path.addArc(tangent1End: CGPoint(x: x, y: y), tangent2End: CGPoint(x: x, y: bottom), radius: r)
        path.addArc(tangent1End: CGPoint(x: x, y: bottom), tangent2End: CGPoint(x: left, y: bottom), radius: r)
        path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: left, y: top), radius: outer)
        path.addArc(tangent1End: CGPoint(x: left, y: top), tangent2End: CGPoint(x: right, y: top), radius: outer)
        path.closeSubpath()
        return path
    }
}

/// Preisschild im Augenblick des Verkaufs: links abgeschrägte Ecken und ein Loch. Maße gegenüber der ausgesparten Ecke des Fotos.
struct PriceTag: Shape {
    static let left: CGFloat = 26, right: CGFloat = 6, below: CGFloat = 20
    /// Neigung in Grad und wie weit es hinunterhängt.
    static let tilt: Double = 7, drop: CGFloat = 14
    /// Luft zum Bildschirmrand; das Foto lässt davon schon 12.
    static let margin: CGFloat = 16, photoMargin: CGFloat = 12
    static let hole = CGPoint(x: 15, y: 27), radius: CGFloat = 5

    /// Verschiebung nach links, damit die gekippte rechte Kante den Rand nie erreicht (reine Rechnung, testbar).
    static func shift(_ cut: CGSize) -> CGFloat {
        let angle = CGFloat(tilt * .pi / 180)
        return -(margin - photoMargin + right * cos(angle) + (cut.height + below) * sin(angle))
    }

    /// Wo der Faden am Foto hängt (knapp innerhalb der inneren Ecke), in den Maßen des gekippten Schilds.
    static func knot(_ cut: CGSize) -> CGPoint {
        let angle = CGFloat(tilt * .pi / 180)
        let x = -5 - shift(cut) - cut.width, y = -7 - drop
        return CGPoint(x: x * cos(angle) - y * sin(angle) + cut.width + left, y: x * sin(angle) + y * cos(angle))
    }

    func path(in rect: CGRect) -> Path {
        let slant: CGFloat = 14, round: CGFloat = 14
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + slant, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.maxY), radius: round)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.maxY), tangent2End: CGPoint(x: rect.minX, y: rect.maxY), radius: round)
        path.addLine(to: CGPoint(x: rect.minX + slant, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - slant))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + slant))
        path.closeSubpath()
        path.addPath(PriceTagHole().path(in: rect))
        return path
    }
}

/// Das Loch im Schild.
struct PriceTagHole: Shape {
    func path(in rect: CGRect) -> Path {
        let side = PriceTag.radius * 2
        return Path(ellipseIn: CGRect(x: rect.minX + PriceTag.hole.x - PriceTag.radius, y: rect.minY + PriceTag.hole.y - PriceTag.radius, width: side, height: side))
    }
}

/// Der Faden vom Loch zur Ecke des Fotos, leicht durchhängend.
struct PriceTagThread: Shape {
    let end: CGPoint

    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.minX + PriceTag.hole.x, y: rect.minY + PriceTag.hole.y), last = CGPoint(x: rect.minX + end.x, y: rect.minY + end.y)
        var path = Path()
        path.move(to: start)
        path.addQuadCurve(to: last, control: CGPoint(x: start.x - 4, y: (start.y + last.y) / 2 - 6))
        return path
    }
}

/// Die Ecke als Eingabefeld: der Betrag wird direkt dort getippt, die ganze Ecke samt zweiter Zeile setzt den Cursor.
struct CornerEntry {
    /// `TextField` mit Tastatur, Fokus und Name für VoiceOver; Schrift und Farbe kommen aus der Ecke.
    let field: AnyView
    let symbol: String
    let onTap: () -> Void

    /// Was in der Ecke steht (für die Rechnung ihrer Größe).
    static func label(_ text: String, symbol: String) -> String { (text.isEmpty ? "0" : text) + " " + symbol }
}

/// Betrag zum Tippen mit Währung, groß und leicht.
struct AmountEntry: View {
    let entry: CornerEntry
    let size: CGFloat

    var body: some View {
        let style = SurfaceStyle.current
        HStack(alignment: .firstTextBaseline, spacing: size * 0.18) {
            entry.field.fixedSize().tint(style.accentText.color)
            Text(entry.symbol).fixedSize().accessibilityHidden(true)
        }
        .font(.system(size: size, weight: .light))
        .foregroundStyle(style.primaryText.color)
        .lineLimit(1)
    }
}

/// Foto mit Preis-Ecke. `onPhoto`/`onLabel` machen Foto bzw. Angabe antippbar (beide mit eigenem Namen für VoiceOver); ohne sie
/// ist der Baustein nur Bild und der Aufrufer beschreibt ihn.
struct PhotoCorner: View {
    let data: Data?
    let label: String?
    let kind: PhotoCornerKind
    /// `nil`: füllt die angebotene Höhe (`FoldPage`).
    var height: CGFloat? = nil
    var shape: ItemShape = .wearable
    /// Was für ein Betrag es ist („Vorschlag“, „Verhandelbar“, „Verlangt“).
    var note: String? = nil
    /// Mit Stift: Ein Tipp auf die ganze Ecke ändert die Angabe.
    var editable = false
    /// Verkauft: die Zahl in Orchidee.
    var sold = false
    /// Angabe in Nebenschrift-Grau (z. B. „– €“, solange nichts erkannt ist).
    var quiet = false
    var onPhoto: (() -> Void)? = nil
    var onLabel: (() -> Void)? = nil
    /// Der Betrag wird in der Ecke selbst getippt.
    var entry: CornerEntry? = nil
    /// Augenblick des Verkaufs: 0 = die Angabe sitzt in der Ecke, 1 = sie hängt als loses Schild darüber.
    var lift: CGFloat = 0
    /// Was VoiceOver zur Angabe sagt (z. B. „Preis 30 €, Vorschlag“).
    var spokenLabel: String? = nil
    /// Meldet ein zu dunkles oder unscharfes Foto (für die Zeile darunter).
    var onWeakness: ((PhotoWeakness?) -> Void)? = nil

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Ganze Fläche des Bausteins und die des Fotos (kleiner, wenn die Angabe darunter steht).
    @State private var outer: CGSize = .zero
    @State private var inner: CGSize = .zero
    @State private var loaded: PhotoLook?

    private var look: PhotoLook? { data.flatMap { PhotoLook.cached(for: $0, points: kind.points) } ?? loaded }

    /// Hochformat unter diesem Verhältnis (Breite zu Höhe) wird nicht beschnitten.
    static let portrait: CGFloat = 0.8
    static func isPortrait(_ data: Data?, shape: ItemShape) -> Bool? {
        guard shape.showsWhole, let data else { return false }
        return PhotoLook.cached(for: data, points: PhotoCornerKind.draft.points).map { $0.image.size.width < portrait * $0.image.size.height }
    }

    var body: some View {
        let look = data == nil ? nil : self.look
        filled(look)
            .task(id: data.map { ThumbCache.key($0, pixels: kind.points) }) {
                guard let data else { loaded = nil; return }
                loaded = await PhotoLook.load(for: data, points: kind.points)
                onWeakness?(loaded?.weakness)
            }
    }

    private func placement(_ look: PhotoLook?, frame: CGSize) -> PhotoCornerPlacement {
        let large = typeSize.isAccessibilitySize
        if shape.showsWhole, let size = look?.image.size, PhotoCornerRule.showsWhole(photo: size, frame: frame) {
            return PhotoCornerRule.whole(label, kind: kind, frame: frame, photo: size, note: note, editable: editable, largeType: large)
        }
        return PhotoCornerRule.place(label, kind: kind, frame: frame, photo: look?.image.size, map: look?.map, note: note, editable: editable,
                                     whole: shape.showsWhole || entry != nil, largeType: large)
    }

    private func filled(_ look: PhotoLook?) -> some View {
        // Entschieden wird an der ganzen Fläche, sonst spränge die Angabe hin und her, wenn sie dem Foto Platz nimmt.
        let frame = CGSize(width: inner.width, height: height ?? outer.height)
        let place = placement(look, frame: frame)
        let outline = PhotoCornerShape(cut: place.cut ?? .zero, outer: kind.outerRadius, inner: kind.innerRadius)
        return VStack(alignment: .leading, spacing: 4) {
            Color.clear
                .frame(maxWidth: .infinity, maxHeight: height == nil ? CGFloat.infinity : nil)
                .frame(height: height)
                .overlay { picture(look, place: place) }
                .clipShape(outline)
                .contentShape(outline)
                .overlay { tapArea(outline) }
                .overlay(alignment: .bottomTrailing) {
                    if let label, let cut = place.cut { corner(label, size: place.fontSize, cut: cut) }
                }
                .onSize { inner = $0 }
            if let label, place.cut == nil, inner.width > 0 { below(label, size: place.fontSize) }
        }
        .onSize { outer = $0 }
    }

    // MARK: Angabe

    private func corner(_ label: String, size: CGFloat, cut: CGSize) -> some View {
        let raised = lift > 0
        return button(
            stack(label, size: size)
                .padding(.trailing, kind.padding.trailing)
                .frame(width: entry == nil ? cut.width : max(cut.width, 120), height: entry == nil ? cut.height : max(cut.height, 80), alignment: .bottomTrailing)
        )
        .background {
            if raised { tag(cut).opacity(min(1, lift * 2)) }
        }
        .rotationEffect(.degrees(-PriceTag.tilt * Double(lift)), anchor: .topTrailing)
        .offset(x: PriceTag.shift(cut) * lift, y: PriceTag.drop * lift)
    }

    /// Das Preisschild hinter der Zahl: Loch und kurzer Faden zur Ecke des Fotos.
    private func tag(_ cut: CGSize) -> some View {
        let style = SurfaceStyle.current
        return ZStack {
            PriceTag().fill(style.background.color, style: FillStyle(eoFill: true))
                .shadow(color: .black.opacity(0.2 * lift), radius: 14, y: 10)
            PriceTagHole().stroke(style.chipBorder.color, lineWidth: 1.5)
            PriceTagThread(end: PriceTag.knot(cut)).stroke(style.accent.color, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
        // Das Schild ragt rundum über die Zahl hinaus, sonst schneidet seine Kante die Ziffern an.
        .padding(EdgeInsets(top: 0, leading: -PriceTag.left, bottom: -PriceTag.below, trailing: -PriceTag.right))
        .accessibilityHidden(true)
    }

    private func stack(_ label: String, size: CGFloat) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Group {
                if let entry { AmountEntry(entry: entry, size: size) } else { text(label, size: size).fixedSize() }
            }
                .alignmentGuide(.bottom) { $0[.lastTextBaseline] }
                .frame(height: PhotoCornerRule.digits(size, kind: kind) - (kind == .market ? 0.2 * size : 0), alignment: .bottom)
                .padding(.bottom, kind == .market ? 0.2 * size : 0)
            if note != nil { noteLine.frame(height: PhotoCornerRule.noteHeight).padding(.top, PhotoCornerRule.noteGap) }
        }
    }

    private var noteLine: some View {
        let style = SurfaceStyle.current
        return HStack(spacing: 4) {
            Text(note ?? "").font(.system(size: PhotoCornerRule.noteSize)).foregroundStyle(style.secondaryText.color).fixedSize()
            if editable { Image(systemName: "pencil").font(.system(size: PhotoCornerRule.noteSize)).foregroundStyle(style.accentText.color) }
        }
    }

    /// Angabe unter dem Foto: sehr große Schrift, zu lang für die Ecke oder die Ware läge darunter.
    private func below(_ label: String, size: CGFloat) -> some View {
        let style = SurfaceStyle.current
        return button(
            VStack(alignment: .leading, spacing: 2) {
                if let entry { AmountEntry(entry: entry, size: min(size, 56)) } else { text(label, size: size) }
                if let note {
                    HStack(spacing: 6) {
                        Text(note).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
                        if editable { Image(systemName: "pencil").foregroundStyle(style.accentText.color) }
                    }
                    .font(.footnote)
                }
            }
            .frame(minHeight: onLabel != nil || entry != nil ? 44 : nil, alignment: .leading)
        )
        .padding(.leading, 8)
    }

    private func text(_ label: String, size: CGFloat) -> some View {
        // Bei Bedienungshilfen-Schrift wächst die Angabe mit; dann steht sie immer unter dem Foto.
        let large = typeSize.isAccessibilitySize
        let style = SurfaceStyle.current
        let font: Font = large ? .largeTitle.weight(Font.Weight(kind.weight)) : .system(size: size, weight: Font.Weight(kind.weight))
        // Betrag und Börsenname sind je ein Wort: lieber etwas kleiner als mitten im Wort getrennt.
        return Text(verbatim: label)
            .font(font)
            .tracking(large ? 0 : -0.035 * size)
            .foregroundStyle(sold ? style.accentText.color : quiet ? style.secondaryText.color : style.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(large ? 0.5 : 0.6)
    }

    @ViewBuilder
    private func button<Content: View>(_ content: Content) -> some View {
        let spoken = spokenLabel ?? [label, note].compactMap { $0 }.joined(separator: ", ")
        if let entry {
            content.contentShape(Rectangle()).onTapGesture(perform: entry.onTap)
        } else if let onLabel {
            Button(action: onLabel) { content.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(spoken)
                .accessibilityHint(editable ? T("corner.hint") : "")
                .accessibilityIdentifier("cornerLabel")
        } else {
            content.accessibilityElement(children: .ignore).accessibilityLabel(spoken)
        }
    }

    // MARK: Foto

    /// Lage des ganzen Fotos. Steht die Angabe darunter, ist der Rahmen niedriger, als für die Entscheidung gerechnet.
    private func wholeRect(_ look: PhotoLook, place: PhotoCornerPlacement) -> CGRect? {
        guard place.whole != nil, place.cut == nil, inner.width > 0, inner.height > 0 else { return place.whole }
        return PhotoCornerRule.whole(nil, kind: kind, frame: inner, photo: look.image.size).whole
    }

    @ViewBuilder
    private func picture(_ look: PhotoLook?, place: PhotoCornerPlacement) -> some View {
        let style = SurfaceStyle.current
        if let look, let rect = wholeRect(look, place: place) {
            // Ruhige Fläche in voller Breite, das Foto darin ganz.
            style.secondaryButtonFill.color
            Image(uiImage: look.image).resizable()
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
        } else if let look, inner.width > 0, inner.height > 0 {
            let size = PhotoCornerRule.scaled(frame: inner, photo: look.image.size, zoom: place.zoom)
            Image(uiImage: look.image).resizable()
                .frame(width: size.width, height: size.height)
                .position(x: size.width / 2 - (size.width - inner.width) * place.focus.x,
                          y: size.height / 2 - (size.height - inner.height) * place.focus.y)
        } else {
            style.secondaryButtonFill.color
            if data == nil {
                Image(systemName: "photo").font(.title).foregroundStyle(style.secondaryText.color).accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func tapArea(_ outline: PhotoCornerShape) -> some View {
        if let onPhoto {
            Button(action: onPhoto) { Color.clear.contentShape(outline) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("form.photos.title"))
                .accessibilityHint(T("form.photo.enlarge"))
        }
    }
}

extension View {
    /// Meldet die Größe dieser Ansicht, auch nach jeder Änderung.
    func onSize(_ action: @escaping (CGSize) -> Void) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onAppear { action(proxy.size) }
                    .onChange(of: proxy.size) { _, new in action(new) }
            }
        }
    }
}

private extension Font.Weight {
    init(_ weight: UIFont.Weight) {
        switch weight {
        case .light: self = .light
        case .semibold: self = .semibold
        default: self = .regular
        }
    }
}
