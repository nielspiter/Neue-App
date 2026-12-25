import SwiftUI
import UIKit
import PhotoCore

// Aussehen von Stilfaden: weiße Seite, dunkle Schrift, eine einzige Farbe. Rot gehört nur dem Faden, der die Teile
// einer Kombi verbindet. Keine Karten in Karten, keine Zeichen neben jeder Zeile.

/// Farben, hell und dunkel.
enum Tone {
    static let page = dual(0xFFFFFF, 0x0E0E10)
    static let ink = dual(0x1A1A1A, 0xF2F3F5)
    static let onInk = dual(0xFFFFFF, 0x141416)
    static let muted = dual(0x62656B, 0xA8ABB2)
    /// Ruhige Fläche hinter einem Kleidungsteil.
    static let soft = dual(0xF2F3F5, 0x232529)
    static let line = dual(0xE4E6E9, 0x33363C)
    /// Der rote Faden. Sonst nirgends benutzen.
    static let thread = dual(0xD92B2B, 0xFF5A54)
    /// Hinweise „bitte prüfen“ und Fehler.
    static let warn = dual(0x9A5B00, 0xF0B45A)

    static func dual(_ light: UInt32, _ dark: UInt32) -> Color {
        func ui(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }
}

/// Schrift: die Systemschrift in wenigen Größen, wächst mit der Schriftgröße des iPhones.
enum Face {
    static let hero = Font.system(.largeTitle, weight: .semibold)
    static let title = Font.system(.title, weight: .semibold)
    static let section = Font.system(.title3, weight: .semibold)
    static let body = Font.system(.body)
    static let strong = Font.system(.body, weight: .semibold)
    static let small = Font.system(.footnote)
    static let smallStrong = Font.system(.footnote, weight: .semibold)
}

extension Color {
    /// Farbe aus "#RRGGBB"; graue Ersatzfarbe bei ungültigem Wert.
    init(hexString: String) {
        var text = hexString.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        self = Color(hex: UInt32(text, radix: 16) ?? 0x8E8E93)
    }
}

extension View {
    /// Inhalt verschwindet beim Rollen sauber unter der Uhr.
    func underClock(_ color: Color = Tone.page) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }

    /// Seitenfarbe bis an alle Ränder.
    func page() -> some View { background(Tone.page.ignoresSafeArea()) }
}

/// Schließt die Tastatur, auch die ohne eigene Fertig-Taste.
@MainActor
enum Keyboard {
    static func hide() { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
}

// MARK: - Tasten

/// Haupttaste: dunkel, 56 hoch. Ausgeschaltet bleibt die Schrift gut lesbar.
struct InkButtonStyle: ButtonStyle {
    var quiet = false
    var wide = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let filled = !quiet && isEnabled
        return configuration.label
            .font(Face.strong)
            .multilineTextAlignment(.center)
            .foregroundStyle(filled ? Tone.onInk : (isEnabled ? Tone.ink : Tone.muted))
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: 56)
            .background(filled ? Tone.ink : Tone.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
    static var quietInk: InkButtonStyle { InkButtonStyle(quiet: true) }
}

/// Kleine Taste in Kapselform. Die ganze Kapsel lässt sich antippen.
struct PillButtonStyle: ButtonStyle {
    var fill = Tone.page
    var ink = Tone.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.smallStrong).foregroundStyle(ink)
            .padding(.horizontal, 16).frame(minHeight: 44)
            .background(fill, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Reine Textzeile zum Antippen, mindestens 44 hoch.
struct TextButtonStyle: ButtonStyle {
    var ink = Tone.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.body).foregroundStyle(ink)
            .frame(minHeight: 44).contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Taste nur mit Zeichen, 56 × 56, gleiche Form wie die Haupttaste.
struct SquareSymbol: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 19, weight: .medium))
            .foregroundStyle(Tone.ink)
            .frame(width: 56, height: 56)
            .background(Tone.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Zeile zum Antippen: Titel, darunter leise eine Erklärung, feine Linie.
struct TapRow: View {
    let title: String
    var detail: String = ""
    var symbol = "chevron.right"
    var color = Tone.ink

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(Face.body).foregroundStyle(color)
                if !detail.isEmpty { Text(detail).font(Face.small).foregroundStyle(Tone.muted) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if !symbol.isEmpty {
                Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Tone.muted).accessibilityHidden(true)
            }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Hairline() }
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Tone.line).frame(height: 1).accessibilityHidden(true) }
}

struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(Face.section).foregroundStyle(Tone.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Auswahl als Wort: das Gewählte dunkel gefüllt, der Rest ruhig.
struct WordChoice: View {
    let text: String
    let selected: Bool

    var body: some View {
        Text(text)
            .font(selected ? Face.strong : Face.body)
            .foregroundStyle(selected ? Tone.onInk : Tone.ink)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(minHeight: 44)
            .background(selected ? Tone.ink : Tone.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
    }
}

/// Oberste Zeile einer Hauptseite: großer Titel, rechts Platz für das Plus.
struct PageHead<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).font(Face.hero).tracking(-0.6).foregroundStyle(Tone.ink)
                .lineLimit(2).minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            trailing()
        }
    }
}

// MARK: - Kleidungsteile

/// Ein Kleidungsteil, gezeichnet in seiner echten Stofffarbe.
struct GarmentFigure: View {
    let cut: GarmentCut
    let hex: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let pattern = cut.pattern
        let color = Color(hexString: hex)
        let deep = ColorHarmony.luminance(hex: hex) < 0.13
        let seam = deep ? Color.white.opacity(0.32) : Color.black.opacity(0.36)
        let edge = deep && scheme == .dark ? Color.white.opacity(0.38) : Color.black.opacity(0.2)
        ZStack {
            if !pattern.handles.isEmpty {
                CutShape(outline: pattern.handles, size: pattern.size).stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
            CutShape(outline: pattern.body, size: pattern.size)
                .fill(color.shadow(.inner(color: .black.opacity(0.24), radius: 4)))
            CutShape(outline: pattern.body, size: pattern.size)
                .fill(LinearGradient(colors: [.white.opacity(0.08), .black.opacity(0.10)], startPoint: .top, endPoint: .bottom))
            CutShape(outline: pattern.inside, size: pattern.size).fill(Color.black.opacity(0.28))
            CutShape(outline: pattern.sole, size: pattern.size).fill(cut == .sneaker ? Color(hex: 0xFAFAF8) : Color(hex: 0x2A1C14))
            CutShape(outline: pattern.seams, size: pattern.size).stroke(seam, style: StrokeStyle(lineWidth: 0.9, lineCap: .round))
            CutShape(outline: pattern.body, size: pattern.size).stroke(edge, lineWidth: 0.8)
        }
        .aspectRatio(pattern.size.width / pattern.size.height, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Passt einen Schnitt in seine Fläche ein, ohne ihn zu verzerren.
struct CutShape: Shape {
    let outline: Path
    let size: CGSize

    func path(in rect: CGRect) -> Path {
        guard size.width > 0, size.height > 0 else { return Path() }
        let scale = min(rect.width / size.width, rect.height / size.height)
        let move = CGAffineTransform(translationX: rect.midX - size.width * scale / 2, y: rect.midY - size.height * scale / 2)
        return outline.applying(move.scaledBy(x: scale, y: scale))
    }
}

/// Fotos der Teile, einmal entpackt und im Arbeitsspeicher behalten.
enum PhotoCache {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(_ data: Data?, id: UUID) -> UIImage? {
        guard let data else { return nil }
        let key = "\(id.uuidString)-\(data.count)" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }

    /// Freigestellt (mit durchsichtigem Grund) oder ein normales Foto?
    static func isCutout(_ image: UIImage) -> Bool {
        switch image.cgImage?.alphaInfo {
        case .first?, .last?, .premultipliedFirst?, .premultipliedLast?: return true
        default: return false
        }
    }
}

/// Bild eines Teils ohne Kasten: freigestelltes Foto, sonst der Umriss in Stofffarbe. Ein Foto mit Hintergrund
/// bekommt runde Ecken.
struct GarmentPiece: View {
    let garment: Garment

    var body: some View {
        if let image = PhotoCache.image(garment.photo, id: garment.uid) {
            Image(uiImage: image).resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: PhotoCache.isCutout(image) ? 0 : 14, style: .continuous))
                .accessibilityHidden(true)
        } else {
            GarmentFigure(cut: garment.cut, hex: garment.colorHex)
        }
    }
}

/// Teil auf ruhiger Fläche, für Schrank, Auswahl und Listen.
struct GarmentTile: View {
    let garment: Garment
    var corner: CGFloat = 14
    var selected = false

    var body: some View {
        GeometryReader { geo in
            Group {
                if let image = PhotoCache.image(garment.photo, id: garment.uid), !PhotoCache.isCutout(image) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                } else {
                    GarmentPiece(garment: garment).padding(min(geo.size.width, geo.size.height) * 0.14)
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
        }
        .background(Tone.soft)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: corner, style: .continuous).strokeBorder(Tone.ink, lineWidth: selected ? 2.5 : 0)
        }
        .overlay(alignment: .topTrailing) {
            if selected {
                Image(systemName: "checkmark.circle.fill").font(.title3)
                    .foregroundStyle(Tone.onInk, Tone.ink).padding(7)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Mehrere Teile nebeneinander (Woche, Reise, Kalender).
struct OutfitStrip: View {
    let pieces: [Garment]
    var height: CGFloat = 84

    var body: some View {
        HStack(spacing: 6) {
            ForEach(BodyOrder.sorted(pieces) { $0.category }, id: \.uid) { garment in
                GarmentTile(garment: garment, corner: 12).frame(maxWidth: 110).frame(height: height)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pieces.map(\.name).joined(separator: ", "))
    }
}

/// Von oben nach unten wie am Körper: Jacke, Oberteil/Kleid, Hose, Schuhe, Rest.
enum BodyOrder {
    static let order: [GarmentCategory] = [.outerwear, .top, .dress, .bottom, .shoes, .bag, .accessory]

    static func sorted<Item>(_ items: [Item], by category: (Item) -> GarmentCategory) -> [Item] {
        items.enumerated().sorted { a, b in
            let first = order.firstIndex(of: category(a.element)) ?? 9
            let second = order.firstIndex(of: category(b.element)) ?? 9
            return first == second ? a.offset < b.offset : first < second
        }
        .map(\.element)
    }
}

extension Garment {
    var cut: GarmentCut { GarmentCut.best(category: category, name: name, warmth: warmth, formality: formality) }
}

extension DetectedItem {
    var cut: GarmentCut {
        GarmentCut.best(category: garmentCategory, name: name, warmth: Warmth(rawValue: warmth) ?? .medium, formality: formality)
    }
}

// MARK: - Der rote Faden

/// Weiche Linie durch alle Punkte. Der letzte Punkt wird senkrecht erreicht, damit der Faden im Knopf verschwindet.
struct ThreadShape: Shape {
    /// Punkte als Anteil der Fläche (0 bis 1).
    let points: [CGPoint]
    var endsUpright = true

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let spots = points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        guard spots.count > 1 else { return path }
        path.move(to: spots[0])
        for index in 0..<(spots.count - 1) {
            let before = index > 0 ? spots[index - 1] : spots[0]
            let from = spots[index], to = spots[index + 1]
            let isLast = index == spots.count - 2
            let after = isLast ? to : spots[index + 2]
            let first = CGPoint(x: from.x + (to.x - before.x) / 5, y: from.y + (to.y - before.y) / 5)
            var second = CGPoint(x: to.x - (after.x - from.x) / 5, y: to.y - (after.y - from.y) / 5)
            if isLast && endsUpright { second = CGPoint(x: to.x, y: to.y - abs(to.y - from.y) * 0.55) }
            path.addCurve(to: to, control1: first, control2: second)
        }
        return path
    }
}

/// Zeichnet den Faden; `drawn` läuft von 0 bis 1, wenn neu genäht wird.
struct ThreadLine: View {
    let points: [CGPoint]
    var drawn: CGFloat = 1
    var endsUpright = true
    var width: CGFloat = 2.2

    var body: some View {
        ThreadShape(points: points, endsUpright: endsUpright)
            .trim(from: 0, to: drawn)
            .stroke(Tone.thread, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            .accessibilityHidden(true)
    }
}

/// Bild der App auf Begrüßung und Bezahlseite: drei gezeichnete Teile auf einem Faden, der von Rand zu Rand läuft.
struct ThreadBanner: View {
    var height: CGFloat = 176

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .topLeading) {
                ThreadLine(points: [CGPoint(x: -0.12, y: 0.62), CGPoint(x: 0.18, y: 0.42), CGPoint(x: 0.5, y: 0.6),
                                    CGPoint(x: 0.82, y: 0.52), CGPoint(x: 1.12, y: 0.3)], endsUpright: false)
                GarmentFigure(cut: .shirt, hex: "#F4F1EA").frame(width: w * 0.3, height: h * 0.86)
                    .rotationEffect(.degrees(-5)).position(x: w * 0.18, y: h * 0.48)
                GarmentFigure(cut: .trousers, hex: "#1F3A2E").frame(width: w * 0.24, height: h * 0.98)
                    .rotationEffect(.degrees(3)).position(x: w * 0.5, y: h * 0.5)
                GarmentFigure(cut: .sneaker, hex: "#8EAACB").frame(width: w * 0.32, height: h * 0.5)
                    .rotationEffect(.degrees(-4)).position(x: w * 0.82, y: h * 0.58)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
