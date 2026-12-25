import SwiftUI
import UIKit

/// Gezeichneter Beispiel-Screenshot, flach und ohne Text in einer bestimmten Sprache. Gemalt auf einer Fläche von 100 × 130; ist der
/// Rahmen schmaler oder flacher, zeigt er den oberen, mittleren Teil. Der erste Teil von `head` sagt, was zu sehen ist.
struct DemoScreen: View {
    let head: String

    var body: some View {
        let photo = head == "REZEPT" ? DemoThumb.photo(4) : nil
        Canvas { context, size in
            let scale = max(size.width / 100, size.height / 130)
            var inner = context
            // Auf flachen Streifen rückt bei der Bordkarte die Strecke in die Mitte, statt unten angeschnitten zu sein.
            let visible = size.height / scale
            let up = head.hasPrefix("OS") && visible < 70 ? max(0, 45 - visible / 2) : 0
            inner.translateBy(x: (size.width - 100 * scale) / 2, y: -up * scale)
            inner.scaleBy(x: scale, y: scale)
            DemoPen(context: inner, photo: photo).draw(head)
        }
    }
}

private struct DemoPen {
    let context: GraphicsContext
    /// Nur für das Rezept.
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
        case "ÖBB": train()
        case "KINO": cinema()
        case "STADTHALLE": concert()
        case "CODE": oneTimeCode()
        case "PAKETSHOP", "PACKSTATION": parcel()
        case "SENDUNG": tracking()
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

    private func board(_ route: [String]) {
        ground(0xEEF0F3)
        box(8, 12, 84, 110, 0xFFFFFF, radius: 8)
        context.fill(UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8).path(in: CGRect(x: 8, y: 12, width: 84, height: 18)),
                     with: color(0xC8102E))
        word(route.first ?? "", 14, 45, 15)
        word(route.last ?? "", 86, 45, 15, anchor: .trailing)
        // Der Pfeil steht genau zwischen den beiden Wörtern, gleich welches breiter ist.
        let middle = (14 + width(route.first ?? "", 15) + 86 - width(route.last ?? "", 15)) / 2
        line([CGPoint(x: middle - 4, y: 45.5), CGPoint(x: middle + 4, y: 45.5)], 0x12151B, 1.5)
        line([CGPoint(x: middle + 1.3, y: 42.8), CGPoint(x: middle + 4, y: 45.5), CGPoint(x: middle + 1.3, y: 48.2)], 0x12151B, 1.5)
        bar(15, 59, 24)
        bar(61, 59, 24)
        code(31, 72, 3.5)
    }

    private func train() {
        ground(0xFFFFFF)
        box(-60, 0, 220, 26, 0xA5192A)
        line([CGPoint(x: 9, y: 13), CGPoint(x: 34, y: 13)], 0xFFFFFF, 5)
        word("Wien", 9, 41, 14)
        word("Graz", 9, 59, 14)
        word("8:58", 91, 41, 12, 0x5E6673, anchor: .trailing)
        bar(70, 57, 21)
        box(-60, 74, 220, 1, 0xDADDE2)
        code(30, 83, 3.7)
    }

    private func cinema() {
        ground(0x17181D)
        bar(10, 18, 34, 0x6E7582)
        word("F 12", 10, 50, 30, 0xFFFFFF)
        bar(10, 72, 52, 0x6E7582)
        box(10, 86, 80, 34, 0xFFFFFF, radius: 4)
        for (i, x) in [0, 4, 7, 12, 15, 20, 26, 29, 35, 38, 42, 48, 52, 55, 60, 66].enumerated() {
            box(16 + CGFloat(x), 91, i % 3 == 0 ? 3 : 1.6, 24, 0x111111)
        }
    }

    private func concert() {
        ground(0x2B1A4A)
        dot(50, 22, 46, 0xE4572E)
        dot(50, 22, 28, 0xF7A072)
        word("LIVE", 10, 84, 25, 0xFFFFFF)
        word("12.5.", 10, 104, 13, 0xFFFFFF)
    }

    private func oneTimeCode() {
        ground(0xFFFFFF)
        bar(10, 14, 46)
        bar(10, 24, 34)
        box(8, 36, 78, 36, 0xE9EBEF, radius: 10)
        word("482 913", 16, 54, 16)
        bar(10, 90, 42)
    }

    private func parcel() {
        ground(0xFFFFFF)
        box(-60, 0, 220, 46, 0xF6C443)
        line([CGPoint(x: 36, y: 14), CGPoint(x: 64, y: 14), CGPoint(x: 64, y: 34), CGPoint(x: 36, y: 34), CGPoint(x: 36, y: 14)], 0x12151B, 2)
        line([CGPoint(x: 36, y: 21), CGPoint(x: 64, y: 21)], 0x12151B, 2)
        word("418-22", 50, 60, 18, anchor: .center)
        bar(26, 84, 48)
        bar(34, 94, 32)
    }

    private func tracking() {
        ground(0xFFFFFF)
        line([CGPoint(x: 20, y: 26), CGPoint(x: 20, y: 104)], 0x35A06B, 3)
        for (i, y) in [CGFloat(26), 52, 78, 104].enumerated() {
            dot(20, y, 5.5, 0x35A06B)
            bar(34, y - 6, i == 0 ? 32 : 50 - CGFloat(i) * 4, 0x5E6673)
            bar(34, y + 3, 34)
        }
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
        box(-60, 0, 220, 58, 0x7FA8C9)
        var hills = Path()
        hills.addLines([CGPoint(x: -60, y: 58), CGPoint(x: 26, y: 26), CGPoint(x: 46, y: 46), CGPoint(x: 62, y: 32), CGPoint(x: 160, y: 58)])
        hills.closeSubpath()
        context.fill(hills, with: color(0x4B6F8C))
        bar(10, 70, 60, 0x5E6673, 6)
        bar(10, 84, 78)
        bar(10, 94, 52)
    }

    private func voucher() {
        ground(0x0F7A6B)
        word("−20 %", 50, 58, 27, 0xFFFFFF, anchor: .center)
        bar(26, 80, 48, 0x7CC4B8)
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
        if let photo {
            var top = context
            top.clip(to: Path(CGRect(x: -60, y: 0, width: 220, height: 62)))
            let height = 100 * photo.size.height / max(1, photo.size.width)
            top.draw(Image(uiImage: photo), in: CGRect(x: 0, y: (62 - height) / 2, width: 100, height: height))
        }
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
