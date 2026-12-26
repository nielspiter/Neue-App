import SwiftUI
import UIKit
import PhotoCore

// Aussehen von Stilfaden: weiße Seite, dunkle Schrift, eine einzige Farbe. Rot gehört nur Faden und Stich
// (siehe Thread.swift). Keine grauen Kacheln hinter Kleidung, keine Karten, keine Zeichen neben jeder Zeile.

/// Farben, hell und dunkel.
enum Tone {
    static let page = dual(0xFFFFFF, 0x0E0E10)
    static let ink = dual(0x1A1A1A, 0xF2F3F5)
    static let onInk = dual(0xFFFFFF, 0x141416)
    static let muted = dual(0x62656B, 0xA8ABB2)
    /// Ruhige Fläche für stille Knöpfe.
    static let soft = dual(0xF2F3F5, 0x232529)
    static let line = dual(0xE4E6E9, 0x33363C)
    /// Der rote Faden und seine helle Windung. Sonst nirgends benutzen.
    static let thread = dual(0xC81F22, 0xE03A38)
    static let threadLight = dual(0xF0504A, 0xFF7A70)
    /// Nur für „Alles löschen“.
    static let danger = dual(0xB3261E, 0xFF8A80)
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

    /// Über einer festen Fläche läuft der Inhalt weich aus, statt mitten in einer Zeile oder einem Bild zu enden.
    func softEdge(_ height: CGFloat = 24) -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [Tone.page.opacity(0), Tone.page], startPoint: .top, endPoint: .bottom)
                .frame(height: height)
                .offset(y: -height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Hinter der schwebenden Tab-Leiste liegt die Seitenfarbe, damit nichts durch sie hindurchscheint.
    func quietTabBar() -> some View {
        overlay(alignment: .bottom) {
            Color.clear.frame(height: 1).background(Tone.page, ignoresSafeAreaEdges: .bottom).softEdge(14)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Dunkle Kleidung auf dunklem Grund: kaum merklich aufgehellt, ohne Schein am Rand. Schwarz bleibt schwarz.
    func liftedInDark() -> some View { modifier(DarkLift()) }

    /// Seitenfarbe bis an alle Ränder.
    func pageGround() -> some View { background(Tone.page.ignoresSafeArea()) }
}

private struct DarkLift: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content.brightness(scheme == .dark ? 0.08 : 0)
    }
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
            .background(filled ? Tone.ink : Tone.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule())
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

/// Runder Kopfknopf, 44 × 44.
struct RoundSymbol: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Tone.ink)
            .frame(width: 44, height: 44)
            .background(Tone.soft, in: Circle())
            .contentShape(Circle())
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

/// Der neutrale Satz `stoff-<Schnitt>.png`: Kleidungsfotos ohne Farbe, von vorn, gleiches Licht. Die Farbe des Teils kommt über eine
/// Tonwertkurve hinein. Gebaut und auf einem Blatt geprüft wird der Satz mit `tools/kleider.py`; dort steht dieselbe Kurve noch einmal.
enum Cloth {
    private static let cache = NSCache<NSString, UIImage>()
    /// Grauwert im Bild, der genau die Farbe des Teils bekommt.
    static let middle = 200
    /// Ziernaht der Jeans: Grauwerte über 250.
    private static let thread: [Double] = [0.72, 0.53, 0.32]

    static func image(_ cut: GarmentCut) -> UIImage? { UIImage(named: "stoff-" + cut.rawValue) }

    /// Farbe des Teils. Fast Schwarzes wird etwas angehoben, sonst verschwänden Nähte und auf dunklem Grund das ganze Teil.
    static func tint(_ hex: String?) -> (red: Double, green: Double, blue: Double) {
        var text = (hex ?? "").trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        let value = UInt32(text, radix: 16) ?? 0xD9DCE1
        let red = Double((value >> 16) & 0xFF) / 255, green = Double((value >> 8) & 0xFF) / 255, blue = Double(value & 0xFF) / 255
        let lift = max(0.24 - (red + green + blue) / 3, 0)
        return (min(red + lift, 1), min(green + lift, 1), min(blue + lift, 1))
    }

    /// 256 Grauwerte → je drei Farbwerte. Falten dunkler Stoffe heben sich durch Licht ab, die heller durch Schatten; Weiß bleibt weiß.
    /// Jeans: Abgeriebenes wird fast weiß statt nur heller, und die Werte über 250 sind die Ziernaht.
    static func curve(_ hex: String?, denim: Bool = false) -> [UInt8] {
        let tint = tint(hex)
        let colour = [linear(tint.red), linear(tint.green), linear(tint.blue)]
        let light: Double = max(colour[0] * 0.2126 + colour[1] * 0.7152 + colour[2] * 0.0722, 0.0001)
        let base = tone(light), dark = 1 - base / 100, center = tone(linear(Double(middle) / 255))
        let rise = min(0.45 + 1.2 * dark, (99.5 - base) / 16), fall = 0.75 + 0.95 * dark
        let white = denim ? 0.75 : 0.4
        var out: [UInt8] = []
        out.reserveCapacity(768)
        for gray in 0..<256 {
            let step = tone(linear(Double(gray) / 255)) - center
            let folded: Double = step > 0 ? base + step * rise : base * max(1 + step / 80 * fall, 0.12)
            let goal: Double = untone(folded)
            for part in colour {
                // Glanz auf Falten ist zum Teil Licht, nicht Farbe.
                let sheen: Double = (goal - light) * ((1 - white) * part / light + white)
                let shade: Double = step > 0 ? part + sheen : part * goal / light
                out.append(UInt8((coded(shade) * 255).rounded()))
            }
        }
        guard denim else { return out }
        for gray in 251..<256 {
            let share = Double(gray - 250) / 5 * 0.85
            for channel in 0..<3 {
                let cloth = Double(out[middle * 3 + channel])
                out[gray * 3 + channel] = UInt8((cloth * (1 - share) + thread[channel] * 255 * share).rounded())
            }
        }
        return out
    }

    /// Das Bild eines Schnitts in der Farbe des Teils, einmal gerechnet. `open`: der Mantel ohne Futter, damit man die Kombi darunter sieht.
    static func dyed(_ cut: GarmentCut, _ hex: String?, open: Bool = false) -> UIImage? {
        let name = cut.rawValue + (open && cut == .coat ? "-offen" : "")
        let key = "\(name) \(hex ?? "")" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let source = UIImage(named: "stoff-" + name)?.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: source.width, height: source.height, bitsPerComponent: 8, bytesPerRow: source.width * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let area = CGRect(x: 0, y: 0, width: source.width, height: source.height)
        context.clear(area)
        context.draw(source, in: area)
        guard let data = context.data else { return nil }
        let count = source.width * source.height * 4
        let pixels = data.bindMemory(to: UInt8.self, capacity: count)
        curve(hex, denim: cut == .jeans).withUnsafeBufferPointer { curve in
            var index = 0
            while index < count {
                let alpha = Int(pixels[index + 3])
                if alpha > 0 {
                    let gray = min((Int(pixels[index]) * 255 + alpha / 2) / alpha, 255) * 3
                    pixels[index] = UInt8((Int(curve[gray]) * alpha + 127) / 255)
                    pixels[index + 1] = UInt8((Int(curve[gray + 1]) * alpha + 127) / 255)
                    pixels[index + 2] = UInt8((Int(curve[gray + 2]) * alpha + 127) / 255)
                }
                index += 4
            }
        }
        guard let done = context.makeImage() else { return nil }
        let image = UIImage(cgImage: done)
        cache.setObject(image, forKey: key)
        return image
    }

    /// sRGB → lineares Licht und zurück.
    private static func linear(_ value: Double) -> Double { value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }

    private static func coded(_ value: Double) -> Double {
        let value = min(max(value, 0), 1)
        return value <= 0.0031308 ? value * 12.92 : 1.055 * pow(value, 1 / 2.4) - 0.055
    }

    /// Helligkeit, wie das Auge sie sieht (0 bis 100), und zurück.
    private static func tone(_ light: Double) -> Double { light > 0.008856 ? 116 * cbrt(light) - 16 : 903.3 * light }
    private static func untone(_ tone: Double) -> Double { tone > 8 ? pow((tone + 16) / 116, 3) : tone / 903.3 }
}

/// Teil ohne eigenes Foto: derselbe Stoff-Satz wie überall, in der Farbe des Teils.
struct GarmentFigure: View {
    let cut: GarmentCut
    var hex: String?
    /// Der Mantel liegt offen über einer Kombi.
    var open = false

    var body: some View {
        if let cloth = Cloth.dyed(cut, hex, open: open) {
            Image(uiImage: cloth).resizable().scaledToFit().accessibilityHidden(true)
        } else {
            outline
        }
    }

    /// Nur falls ein Bild fehlt: feiner Umriss mit der Farbe als Punkt.
    private var outline: some View {
        let pattern = cut.pattern
        let fine = StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round)
        return ZStack {
            CutShape(outline: pattern.handles, size: pattern.size).stroke(Tone.muted, style: fine)
            CutShape(outline: pattern.body, size: pattern.size).fill(Tone.page)
            CutShape(outline: pattern.body, size: pattern.size).stroke(Tone.muted, style: fine)
            CutShape(outline: pattern.inside, size: pattern.size).stroke(Tone.muted, style: fine)
            CutShape(outline: pattern.sole, size: pattern.size).stroke(Tone.muted, style: fine)
            CutShape(outline: pattern.seams, size: pattern.size).stroke(Tone.muted.opacity(0.5), style: StrokeStyle(lineWidth: 0.8, lineCap: .round))
        }
        .aspectRatio(pattern.size.width / pattern.size.height, contentMode: .fit)
        .overlay(alignment: .bottomTrailing) { if let hex { ColorDot(hex: hex) } }
        .accessibilityHidden(true)
    }
}

/// Farbe eines Teils als Punkt.
struct ColorDot: View {
    let hex: String

    var body: some View {
        Circle().fill(Color(hexString: hex))
            .overlay { Circle().strokeBorder(Tone.muted.opacity(0.6), lineWidth: 0.8) }
            .frame(width: 14, height: 14)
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

    /// Kleine Fassung für Monat und Listen, einmal gerechnet.
    static func thumb(_ data: Data?, id: UUID, side: CGFloat) -> UIImage? {
        guard let data else { return nil }
        let key = "\(id.uuidString)-\(data.count)-\(Int(side))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let full = image(data, id: id) else { return nil }
        let small = Cutout.shrink(full, to: side, opaque: !isCutout(full))
        cache.setObject(small, forKey: key)
        return small
    }

    /// Freigestellt (mit durchsichtigem Grund) oder ein normales Foto?
    static func isCutout(_ image: UIImage) -> Bool {
        switch image.cgImage?.alphaInfo {
        case .first?, .last?, .premultipliedFirst?, .premultipliedLast?: return true
        default: return false
        }
    }
}

/// Bild eines Teils ohne Kasten: freigestelltes Foto, sonst der Stoff-Satz in der Farbe des Teils. Ein Foto mit Hintergrund bekommt
/// runde Ecken.
struct GarmentPiece: View {
    let garment: Garment
    /// Der gezeichnete Mantel liegt offen über einer Kombi.
    var open = false

    var body: some View { PieceImage(image: PhotoCache.image(garment.photo, id: garment.uid), cut: garment.cut, hex: garment.colorHex, open: open) }
}

/// Sichtbarer Umriss eines Bildes: wo das Teil im Bild liegt und wie viel es davon füllt. Durchsichtiger Rand zählt nicht.
struct PieceOutline: Equatable {
    /// Lage im Bild als Anteil (0 bis 1).
    var box = CGRect(x: 0, y: 0, width: 1, height: 1)
    /// Anteil der Lage, der wirklich bedeckt ist.
    var fill: CGFloat = 1

    private final class Entry {
        let outline: PieceOutline
        init(_ outline: PieceOutline) { self.outline = outline }
    }

    private static let cache = NSCache<NSString, Entry>()

    static func of(_ image: UIImage, key: String) -> PieceOutline {
        let name = key as NSString
        if let hit = cache.object(forKey: name) { return hit.outline }
        let outline = measure(image)
        cache.setObject(Entry(outline), forKey: name)
        return outline
    }

    /// Misst an einer kleinen Fassung von 96 × 96 Punkten. Fast Durchsichtiges (Schatten, Säume) zählt nicht.
    static func measure(_ image: UIImage) -> PieceOutline {
        let side = 96
        guard let source = image.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return PieceOutline() }
        let area = CGRect(x: 0, y: 0, width: side, height: side)
        context.clear(area)
        context.draw(source, in: area)
        guard let data = context.data else { return PieceOutline() }
        let pixels = data.bindMemory(to: UInt8.self, capacity: side * side * 4)
        var left = side, right = -1, top = side, bottom = -1, covered = 0
        for y in 0..<side {
            for x in 0..<side where pixels[(y * side + x) * 4 + 3] > 96 {
                covered += 1
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
            }
        }
        guard covered > 0 else { return PieceOutline() }
        let wide = right - left + 1, high = bottom - top + 1, whole = CGFloat(side)
        let box = CGRect(x: CGFloat(left) / whole, y: CGFloat(top) / whole, width: CGFloat(wide) / whole, height: CGFloat(high) / whole)
        return PieceOutline(box: box, fill: CGFloat(covered) / CGFloat(wide * high))
    }

    /// Rahmen des ganzen Bildes, sodass das sichtbare Teil mittig im Feld steht und jedes Teil gleich viel Fläche bedeckt.
    func frame(of image: CGSize, in field: CGSize) -> CGRect {
        let wide = image.width * box.width, high = image.height * box.height
        guard wide > 0, high > 0, field.width > 0, field.height > 0 else { return CGRect(origin: .zero, size: field) }
        // Ein Foto mit Hintergrund ist ganz bedeckt, ein Ring fast leer: Beide sollen nicht aus der Reihe fallen.
        let dense = min(max(fill, 0.5), 0.8)
        let goal = field.height * field.height * 0.44
        let even = (goal / (wide * high * dense)).squareRoot()
        let scale = min(even, field.width / wide, field.height / high)
        let x = (field.width - wide * scale) / 2 - image.width * box.minX * scale
        let y = (field.height - high * scale) / 2 - image.height * box.minY * scale
        return CGRect(x: x, y: y, width: image.width * scale, height: image.height * scale)
    }
}

/// Ein Teil im Schrank: mittig und für das Auge so groß wie seine Nachbarn.
struct EvenPiece: View {
    let garment: Garment

    var body: some View {
        let photo = PhotoCache.image(garment.photo, id: garment.uid)
        let cut = garment.cut
        let picture = photo ?? Cloth.image(cut)
        let key = photo == nil ? cut.rawValue : "\(garment.uid.uuidString)-\(garment.photo?.count ?? 0)"
        let outline = picture.map { PieceOutline.of($0, key: key) } ?? PieceOutline()
        let size = picture?.size ?? cut.pattern.size
        return GeometryReader { geo in
            let frame = outline.frame(of: size, in: geo.size)
            PieceImage(image: photo, cut: cut, hex: garment.colorHex)
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
        }
        .accessibilityHidden(true)
    }
}

/// Teil in einem festen Feld ohne Fläche dahinter, für Auswahl und Listen.
struct GarmentTile: View {
    let garment: Garment
    var corner: CGFloat = 14
    var selected = false

    var body: some View {
        GarmentPiece(garment: garment)
            .padding(selected ? 10 : 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous).strokeBorder(Tone.ink, lineWidth: selected ? 2.5 : 0)
            }
            .overlay(alignment: .topTrailing) {
                if selected {
                    Image(systemName: "checkmark.circle.fill").font(.title3)
                        .foregroundStyle(Tone.onInk, Tone.ink).padding(7)
                }
            }
            .contentShape(Rectangle())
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
