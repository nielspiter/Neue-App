import SwiftUI
import UIKit

/// Gezeichneter Beispiel-Screenshot mit erfundenen Angaben, ohne echte Marken und ohne Text in einer bestimmten Sprache. Die Köpfe der Tickets
/// sind so hoch, dass das runde Zeichen oben rechts ganz darin liegt. Gemalt auf einer Fläche von 100 × 130; ist der
/// Rahmen schmaler oder flacher, zeigt er den oberen, mittleren Teil, mit `whole` immer alles. Der erste Teil von `head` sagt, was zu sehen ist.
struct DemoScreen: View {
    let head: String
    var whole = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var kind: String { head.split(separator: " ").first.map(String.init) ?? "" }

    var body: some View {
        // Neue Gestaltung: Notiz, Karte und Chat sehen aus wie echte Screenshots, mit Statusleiste und auf der Höhe eines iPhones.
        let isReal: Bool = LookVariant.shown(lookRaw) == .bold && ["NOTIZ", "KARTE", "CHAT"].contains(kind)
        let motifs: [String: Int] = ["REZEPT": DemoMotif.bread, "STADTHALLE": DemoMotif.concert, "HOTEL": DemoMotif.mountains]
        let motif: Int? = isReal ? (kind == "CHAT" ? DemoMotif.pasta : nil) : motifs[kind]
        let photo = motif.flatMap { DemoThumb.photo($0) }
        Canvas { context, size in
            let across = size.width / 100, down = size.height / (isReal && !whole ? 200 : 130)
            let scale = whole ? min(across, down) : max(across, down)
            var inner = context
            // Auf flachen Streifen rückt bei der Bordkarte die Strecke in die Mitte, statt unten angeschnitten zu sein.
            let visible = size.height / scale
            let up = !whole && head.hasPrefix("OS") && visible < 70 ? max(0, 49 - visible / 2) : 0
            inner.translateBy(x: (size.width - 100 * scale) / 2, y: -up * scale)
            inner.scaleBy(x: scale, y: scale)
            let pen = DemoPen(context: inner, photo: photo)
            if isReal { pen.drawReal(kind) } else { pen.draw(head) }
        }
    }
}

private struct DemoPen {
    let context: GraphicsContext
    /// Nur für Rezept, Konzert und Hotel, in der neuen Gestaltung auch für den Chat.
    let photo: UIImage?

    private static func tone(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    private func color(_ hex: UInt32) -> GraphicsContext.Shading { .color(Self.tone(hex)) }

    private func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ hex: UInt32, radius: CGFloat = 0) {
        context.fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius), with: color(hex))
    }

    private func ground(_ hex: UInt32) { box(-60, 0, 220, 220, hex) }

    private func bar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ hex: UInt32 = 0xC9CDD4, _ h: CGFloat = 5) {
        box(x, y, w, h, hex, radius: h / 2)
    }

    private func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ hex: UInt32) {
        context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: color(hex))
    }

    private func line(_ points: [CGPoint], _ hex: UInt32, _ width: CGFloat) {
        var path = Path()
        path.addLines(points)
        context.stroke(path, with: color(hex), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private func word(_ text: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ hex: UInt32 = 0x12151B, strong: Bool = true,
                      anchor: UnitPoint = .leading) {
        let label = Text(text).font(.custom(strong ? LType.strong : LType.light, fixedSize: size)).foregroundColor(Self.tone(hex))
        context.draw(label, at: CGPoint(x: x, y: y), anchor: anchor)
    }

    private func width(_ text: String, _ size: CGFloat) -> CGFloat {
        context.resolve(Text(text).font(.custom(LType.strong, fixedSize: size))).measure(in: CGSize(width: 100, height: 40)).width
    }

    /// Ein Muster, das wie ein Code aussieht, aber keiner ist.
    private func code(_ x: CGFloat, _ y: CGFloat, _ unit: CGFloat, _ hex: UInt32 = 0x12151B) {
        let n = 11
        var path = Path()
        for i in 0..<n {
            for j in 0..<n {
                let left = i < 3, right = i >= n - 3, top = j < 3, bottom = j >= n - 3
                let isCorner = (left && top) || (left && bottom) || (right && top)
                let isHole = (i == 1 || i == n - 2) && (j == 1 || j == n - 2)
                let isOn = isCorner || (i * 7 + j * 13 + i * j * 5) % 3 == 0
                guard isOn, !isHole else { continue }
                path.addRect(CGRect(x: x + CGFloat(i) * unit, y: y + CGFloat(j) * unit, width: unit + 0.1, height: unit + 0.1))
            }
        }
        context.fill(path, with: color(hex))
    }

    func draw(_ head: String) {
        let kind = head.split(separator: " ").first.map(String.init) ?? ""
        switch kind {
        case "OS": board((head.split(separator: " ").last ?? "").split(separator: "-").map(String.init))
        case "ZUG": train()
        case "KINO": cinema()
        case "STADTHALLE": concert()
        case "CODE": oneTimeCode()
        case "PAKETSHOP": parcel("418-22")
        case "PACKSTATION": parcel("4471")
        case "SENDUNG": arrived()
        case "TISCH": table()
        case "HOTEL": hotel()
        case "GUTSCHEIN": voucher()
        case "PARKSCHEIN": parking()
        case "MUSEUM": museum()
        case "CHAT": chat()
        case "KARTE": map()
        case "WETTER": weather()
        case "SHOP": shop()
        case "REZEPT": recipe()
        case "SPIEL": game()
        default: note()
        }
    }

    // MARK: Mit Ablauf

    private func symbol(_ name: String, _ x: CGFloat, _ y: CGFloat, _ height: CGFloat, _ hex: UInt32) {
        var image = context.resolve(Image(systemName: name))
        image.shading = color(hex)
        let width = height * image.size.width / max(1, image.size.height)
        context.draw(image, in: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
    }

    /// Striche wie bei einem Barcode, die nichts bedeuten.
    private func bars(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ hex: UInt32 = 0x12151B) {
        var at: CGFloat = 0, i = 0
        while at < width - 2 {
            let w: CGFloat = [1.8, 0.8, 1.2, 0.8, 2.4, 1][(i * 5 + i / 3) % 6]
            box(x + at, y, w, height, hex)
            at += w + [1, 1.6, 0.8, 1.2][(i * 3 + 1) % 4]
            i += 1
        }
    }

    /// Abrisskante, gestrichelt.
    private func tear(_ y: CGFloat, _ hex: UInt32) {
        var path = Path()
        path.addLines([CGPoint(x: 6, y: y), CGPoint(x: 94, y: y)])
        context.stroke(path, with: color(hex), style: StrokeStyle(lineWidth: 0.8, dash: [2.4, 2]))
    }

    private func pair(_ label: String, _ value: String, _ x: CGFloat, _ y: CGFloat, _ ink: UInt32 = 0x12151B, _ quiet: UInt32 = 0x7A8291) {
        word(label, x, y, 5.2, quiet)
        word(value, x, y + 9.5, 11, ink)
    }

    /// Rechtsbündig: Beschriftung und Wert enden an der Satzkante.
    private func pairAtEnd(_ label: String, _ value: String, _ x: CGFloat, _ y: CGFloat) {
        word(label, x, y, 5.2, 0x7A8291, anchor: .trailing)
        word(value, x, y + 9.5, 11, anchor: .trailing)
    }

    /// Fotografie über die ganze Breite, der Ausschnitt sitzt auf `focus`.
    private func picture(_ height: CGFloat, focus: CGFloat) {
        guard let photo else { return }
        var top = context
        top.clip(to: Path(CGRect(x: 0, y: 0, width: 100, height: height)))
        let full = 100 * photo.size.height / max(1, photo.size.width)
        top.draw(Image(uiImage: photo), in: CGRect(x: 0, y: min(0, max(height - full, height / 2 - focus * full)), width: 100, height: full))
    }

    private func board(_ route: [String]) {
        let isOut = route.first == "VIE"
        ground(0xFFFFFF)
        box(-60, 0, 220, 34, isOut ? 0x1F3A5F : 0x0E6B73)
        word("BOARDING PASS", 8, 11, 5.6, 0xFFFFFF)
        word(isOut ? "211" : "212", 8, 23, 13, 0xFFFFFF)
        word(route.first ?? "", 8, 48, 17)
        word(route.last ?? "", 92, 48, 17, anchor: .trailing)
        // Das Flugzeug steht genau zwischen den beiden Wörtern, gleich welches breiter ist.
        symbol("airplane", (100 + width(route.first ?? "", 17) - width(route.last ?? "", 17)) / 2, 48, 9, 0x7A8291)
        word(isOut ? "06:55" : "18:20", 8, 62, 7, 0x5E6673)
        word(isOut ? "08:10" : "19:35", 92, 62, 7, 0x5E6673, anchor: .trailing)
        pair("GATE", isOut ? "C36" : "B7", 8, 74)
        pair("SEAT", isOut ? "14A" : "9C", 44, 74)
        pairAtEnd("GROUP", isOut ? "2" : "4", 92, 74)
        tear(92, 0xB4B9C2)
        bars(8, 98, 84, 18)
    }

    private func train() {
        ground(0xFFFFFF)
        box(-60, 0, 220, 34, 0x4A2A6B)
        symbol("tram.fill", 14, 17, 14, 0xFFFFFF)
        word("TICKET", 26, 17, 9, 0xFFFFFF)
        line([CGPoint(x: 11, y: 47), CGPoint(x: 11, y: 63)], 0xB4B9C2, 1.4)
        dot(11, 47, 2.6, 0x4A2A6B)
        dot(11, 63, 2.6, 0x4A2A6B)
        word("Wien", 19, 47, 13)
        word("Graz", 19, 63, 13)
        word("08:58", 92, 47, 10, 0x5E6673, anchor: .trailing)
        word("11:33", 92, 63, 10, 0x5E6673, anchor: .trailing)
        pair("WAGON", "23", 8, 76)
        pair("SEAT", "61", 54, 76)
        tear(94, 0xB4B9C2)
        bars(8, 100, 84, 16)
    }

    private func cinema() {
        ground(0x17181D)
        word("KINO 7", 8, 13, 9, 0xF2C14E)
        word("20:15", 8, 26, 9, 0xFFFFFF)
        word("F 12", 8, 54, 32, 0xFFFFFF)
        tear(76, 0x5E6673)
        box(8, 84, 84, 36, 0xFFFFFF, radius: 4)
        bars(14, 90, 72, 24)
    }

    private func concert() {
        ground(0x17122B)
        picture(62, focus: 0.55)
        word("OPEN AIR", 8, 74, 13, 0xFFFFFF)
        word("12.5.", 8, 87, 9, 0xF7A072)
        word("19:00", 34, 87, 9, 0xF7A072)
        tear(96, 0x6E668C)
        bars(8, 102, 84, 15, 0xFFFFFF)
    }

    private func oneTimeCode() {
        ground(0xFFFFFF)
        bar(10, 14, 46)
        bar(10, 24, 34)
        box(8, 36, 78, 36, 0xE9EBEF, radius: 10)
        word("482 913", 16, 54, 16)
        bar(10, 90, 42)
    }

    private func parcel(_ number: String) {
        ground(0xFFFFFF)
        box(-60, 0, 220, 34, 0xF0A92E)
        symbol("shippingbox.fill", 18, 17, 17, 0x12151B)
        word(number, 50, 48, 19, anchor: .center)
        bar(26, 62, 48)
        code(31, 80, 3.5)
    }

    /// Sendung ist angekommen: Verlauf bis zum letzten Punkt, darunter der Abholcode.
    private func arrived() {
        ground(0xFFFFFF)
        line([CGPoint(x: 14, y: 36), CGPoint(x: 86, y: 36)], 0x35A06B, 3)
        for x in [CGFloat(14), 38, 62, 86] { dot(x, 36, 5, 0x35A06B) }
        word("7731", 50, 58, 19, anchor: .center)
        bar(26, 71, 48)
        code(31, 83, 3.5)
    }

    private func table() {
        ground(0xF4F5F7)
        word("19:30", 50, 44, 27, anchor: .center)
        bar(28, 64, 44)
        box(16, 82, 68, 20, 0x12151B, radius: 10)
        bar(34, 89.5, 32, 0xFFFFFF)
    }

    private func hotel() {
        ground(0xFFFFFF)
        picture(56, focus: 0.45)
        word("HOTEL BERGEN", 8, 67, 9.5)
        for i in 0..<4 { symbol("star.fill", 11 + CGFloat(i) * 7, 77, 5.5, 0xE0A100) }
        pair("CHECK-IN", "15:00", 8, 91)
        pair("CHECK-OUT", "11:00", 54, 91)
    }

    private func voucher() {
        ground(0x0F7A6B)
        symbol("book.closed.fill", 16, 18, 14, 0x7CC4B8)
        word("−20 %", 50, 52, 27, 0xFFFFFF, anchor: .center)
        box(12, 76, 76, 32, 0xFFFFFF, radius: 4)
        bars(18, 82, 64, 20)
    }

    private func parking() {
        ground(0xFFFFFF)
        box(24, 24, 52, 52, 0x2468C8, radius: 8)
        word("P", 50, 50, 40, 0xFFFFFF, anchor: .center)
        bar(26, 90, 48)
    }

    private func museum() {
        ground(0xEDEFF2)
        line([CGPoint(x: 18, y: 52), CGPoint(x: 50, y: 32), CGPoint(x: 82, y: 52), CGPoint(x: 18, y: 52)], 0x12151B, 4)
        for x in [CGFloat(24), 41, 59, 76] { line([CGPoint(x: x, y: 60), CGPoint(x: x, y: 86)], 0x12151B, 4) }
        line([CGPoint(x: 16, y: 94), CGPoint(x: 84, y: 94)], 0x12151B, 4)
    }

    // MARK: Neue Gestaltung: wie echte Screenshots. Das Wichtige steht oben, denn flache Rahmen zeigen nur den oberen Teil.

    func drawReal(_ kind: String) {
        switch kind {
        case "CHAT": realChat()
        case "KARTE": realMap()
        default: realNote()
        }
    }

    private func statusLine() {
        word("9:41", 8, 7, 5.5)
        box(84, 4.8, 8, 4.4, 0x12151B, radius: 1.2)
        box(92.6, 6, 0.9, 2, 0x12151B)
        dot(79.5, 7, 1.7, 0x12151B)
    }

    /// Kurze Nachrichten, die in jeder Sprache gleich aussehen, und ein geschicktes Foto.
    private func realChat() {
        ground(0xFFFFFF)
        box(-60, 0, 220, 27, 0xF3F4F6)
        statusLine()
        line([CGPoint(x: 9.5, y: 15.5), CGPoint(x: 7, y: 19), CGPoint(x: 9.5, y: 22.5)], 0x1167D6, 1.4)
        dot(20, 19, 5.4, 0x8A6FC9)
        word("M", 20, 19, 6.5, 0xFFFFFF, anchor: .center)
        word("Mia", 29, 19, 7.5)
        box(-60, 27, 220, 0.6, 0xD9DCE2)
        box(6, 32, 40, 13, 0xE9EBEF, radius: 6.5)
        word("Pasta?", 12, 38.5, 7.5)
        box(58, 48, 36, 13, 0x34A853, radius: 6.5)
        word("19:30", 65, 54.5, 7.5, 0xFFFFFF)
        sentPhoto(CGRect(x: 6, y: 65, width: 62, height: 46))
        box(64, 115, 30, 13, 0x34A853, radius: 6.5)
        word("OK!", 72, 121.5, 7.5, 0xFFFFFF)
        box(6, 132, 46, 13, 0xE9EBEF, radius: 6.5)
        word("Ciao, Mia", 12, 138.5, 7.5)
    }

    private func sentPhoto(_ rect: CGRect) {
        guard let photo else {
            box(rect.minX, rect.minY, rect.width, rect.height, 0xE9EBEF, radius: 6.5)
            return
        }
        var part = context
        part.clip(to: Path(roundedRect: rect, cornerRadius: 6.5))
        part.draw(Image(uiImage: photo), in: PhotoCrop.place(photo.size, in: rect.size, focus: PhotoCrop.center).offsetBy(dx: rect.minX, dy: rect.minY))
    }

    /// Stadtplan mit Straßennetz, Park, Fluss und einer Route zum Ziel; oben die Suche, unten die Angabe zum Weg.
    private func realMap() {
        ground(0xECEAE4)
        // Park und Fluss
        box(62, 62, 60, 34, 0xCBE3BF, radius: 3)
        box(-20, 118, 42, 30, 0xCBE3BF, radius: 3)
        line([CGPoint(x: -12, y: 88), CGPoint(x: 18, y: 94), CGPoint(x: 44, y: 110), CGPoint(x: 112, y: 116)], 0xA9CFEE, 11)
        // Nebenstraßen, leicht gedreht wie in einer gewachsenen Stadt
        for i in 0..<8 {
            let y: CGFloat = 14 + CGFloat(i) * 20
            line([CGPoint(x: -10, y: y + 6), CGPoint(x: 110, y: y - 6)], 0xFFFFFF, 2.4)
        }
        for i in 0..<6 {
            let x: CGFloat = 4 + CGFloat(i) * 19
            line([CGPoint(x: x - 7, y: -6), CGPoint(x: x + 9, y: 160)], 0xFFFFFF, 2.4)
        }
        // Hauptstraßen
        line([CGPoint(x: -10, y: 72), CGPoint(x: 40, y: 64), CGPoint(x: 112, y: 30)], 0xF7D58B, 5)
        line([CGPoint(x: 34, y: -6), CGPoint(x: 40, y: 64), CGPoint(x: 56, y: 170)], 0xF7D58B, 5)
        // Route
        line([CGPoint(x: 15, y: 70), CGPoint(x: 40, y: 64), CGPoint(x: 72, y: 49)], 0x1167D6, 3.4)
        dot(15, 70, 4, 0xFFFFFF)
        dot(15, 70, 2.8, 0x1167D6)
        symbol("mappin.circle.fill", 72, 44, 14, 0xD93025)
        // Suche und Statusleiste
        box(-60, 0, 220, 11, 0xECEAE4)
        statusLine()
        box(6, 13, 88, 15, 0xFFFFFF, radius: 7.5)
        symbol("magnifyingglass", 14, 20.5, 6.5, 0x5E6673)
        word("Graz, Hauptplatz", 21, 20.5, 6.8)
        box(-60, 150, 220, 70, 0xFFFFFF)
        symbol("figure.walk", 14, 166, 12, 0x1167D6)
        word("12 min", 24, 163, 9)
        word("850 m", 24, 173, 6.5, 0x5E6673)
    }

    /// Einkaufszettel mit Wörtern, die überall gleich heißen; zwei sind abgehakt.
    private func realNote() {
        ground(0xFFFFFF)
        statusLine()
        line([CGPoint(x: 10, y: 15), CGPoint(x: 7.5, y: 18.5), CGPoint(x: 10, y: 22)], 0xC58A00, 1.4)
        word("Pesto", 8, 32, 12)
        let items: [String] = ["Parmesan", "Spaghetti", "Olio", "Limoncello", "Mozzarella", "Espresso", "Panettone", "Amaretti"]
        for (i, item) in items.enumerated() {
            let y: CGFloat = 46 + CGFloat(i) * 13.5
            let isDone: Bool = i < 2
            dot(12, y, 3.8, isDone ? 0xE0A100 : 0xA3A9B4)
            if isDone {
                line([CGPoint(x: 10.2, y: y + 0.1), CGPoint(x: 11.6, y: y + 1.5), CGPoint(x: 14, y: y - 1.4)], 0xFFFFFF, 1)
            } else {
                dot(12, y, 3, 0xFFFFFF)
            }
            word(item, 20, y, 8, isDone ? 0x7A8291 : 0x12151B, strong: false)
        }
    }

    // MARK: Ohne Datum

    private func chat() {
        ground(0xFFFFFF)
        let rows: [(CGFloat, CGFloat, CGFloat, Bool)] = [(8, 12, 58, false), (38, 38, 54, true), (8, 64, 46, false), (30, 84, 62, true), (8, 104, 56, false)]
        for (x, y, w, isOwn) in rows {
            box(x, y, w, 16, isOwn ? 0x4CB968 : 0xE6E8EC, radius: 8)
            bar(x + 7, y + 6.5, w - 20, isOwn ? 0xBCE6C6 : 0xB4B9C2, 3)
        }
    }

    private func map() {
        ground(0xE4EDE3)
        box(58, 6, 34, 24, 0xCDE3C4, radius: 5)
        line([CGPoint(x: -10, y: 100), CGPoint(x: 110, y: 40)], 0xFFFFFF, 7)
        line([CGPoint(x: 30, y: -6), CGPoint(x: 72, y: 138)], 0xFFFFFF, 7)
        line([CGPoint(x: -8, y: 24), CGPoint(x: 60, y: 138)], 0xFFFFFF, 4)
        line([CGPoint(x: -10, y: 78), CGPoint(x: 30, y: 84), CGPoint(x: 66, y: 98), CGPoint(x: 110, y: 90)], 0x9CC6EE, 13)
        dot(54, 42, 9, 0xE5484D)
        dot(54, 42, 3.4, 0xFFFFFF)
    }

    private func note() {
        ground(0xFFFFFF)
        bar(10, 16, 52, 0x12151B, 7)
        for (i, w) in [CGFloat(62), 78, 48, 72, 66, 40, 74].enumerated() { bar(10, 34 + CGFloat(i) * 12, w) }
    }

    private func weather() {
        ground(0x4E93D9)
        word("17°", 50, 30, 36, 0xFFFFFF, strong: false, anchor: .center)
        for (i, h) in [CGFloat(16), 24, 30, 26, 18].enumerated() {
            let x = 14 + CGFloat(i) * 16
            box(x, 92 - h, 8, h, 0xBFDCF8, radius: 4)
        }
        bar(12, 106, 76, 0x86B7E8)
        bar(12, 117, 58, 0x86B7E8)
    }

    /// Ein Turnschuh auf hellem Grund, Name, Preis, Knopf.
    private func shop() {
        ground(0xFFFFFF)
        box(-60, 0, 220, 70, 0xEEF0F3)
        var shoe = Path()
        shoe.move(to: CGPoint(x: 20, y: 28))
        shoe.addQuadCurve(to: CGPoint(x: 44, y: 28), control: CGPoint(x: 32, y: 38))
        shoe.addQuadCurve(to: CGPoint(x: 82, y: 50), control: CGPoint(x: 58, y: 46))
        shoe.addLine(to: CGPoint(x: 20, y: 50))
        shoe.closeSubpath()
        context.fill(shoe, with: color(0xD86A4A))
        box(18, 50, 66, 6, 0x12151B, radius: 3)
        bar(10, 80, 54, 0x5E6673, 6)
        bar(10, 93, 28)
        box(10, 106, 80, 16, 0x12151B, radius: 8)
    }

    private func recipe() {
        ground(0xFFFFFF)
        picture(62, focus: 0.58)
        bar(10, 72, 60, 0x12151B, 7)
        for (i, w) in [CGFloat(70), 54, 74].enumerated() { bar(10, 88 + CGFloat(i) * 12, w) }
    }

    private func game() {
        ground(0x262A46)
        let hues: [UInt32] = [0xF2B134, 0xE5484D, 0x4CC38A, 0x5B8DEF]
        for i in 0..<30 {
            let row = i / 5, column = i % 5
            dot(14 + CGFloat(column) * 18, 16 + CGFloat(row) * 19, 7, hues[(i * 3 + row * 2) % 4])
        }
    }
}
