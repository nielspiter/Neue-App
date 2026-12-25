import UIKit

/// Gezeichnete Musterpapiere für die Beispiel-Akte (nur Bildschirmfotos). Alle Namen, Nummern und Firmen sind erfunden.
/// Jede Art hat einen eigenen Kopf, damit sich Papiere in der kleinen Vorschau unterscheiden wie echte.
enum DemoPaper {
    enum Style { case idCard, passport, registration, insurance, receipt, lease, handover, will, payslip, letter }

    private static let ink = UIColor(white: 0.12, alpha: 1)
    private static let soft = UIColor(white: 0.45, alpha: 1)

    static func pdf(_ style: Style, _ lines: [String]) -> Data {
        UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
            ctx.beginPage()
            draw(style, lines, ctx.cgContext)
        }
    }

    /// Ein „Scan“ (Bild ohne Textebene) für das Foto des Laufzettels: Hier liest die echte Texterkennung.
    static func scan(issuer: String = "Nordstern Versicherung AG") -> UIImage {
        let scale: CGFloat = 3
        let size = CGSize(width: PDFMaker.a4.width * scale, height: PDFMaker.a4.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            ctx.cgContext.scaleBy(x: scale, y: scale)
            draw(.insurance, [issuer, "Privathaftpflichtversicherung", "Versicherungsschein Nr. PH-2210-846",
                              "Versicherungsnehmerin Jana Berger, Lindenstraße 12", "Der Vertrag beginnt am 01.03.2025.",
                              "Kündigungsfrist 3 Monate zum 28.02.2028"], ctx.cgContext)
        }
    }

    // MARK: Zeichnen

    private static func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ weight: UIFont.Weight = .regular,
                             _ color: UIColor = ink, width: CGFloat = 480, mono: Bool = false) {
        let font = mono ? UIFont.monospacedSystemFont(ofSize: size, weight: weight) : UIFont.systemFont(ofSize: size, weight: weight)
        NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color])
            .draw(in: CGRect(x: x, y: y, width: width, height: 200))
    }

    private static func box(_ r: CGRect, _ color: UIColor, radius: CGFloat = 0) {
        color.setFill()
        UIBezierPath(roundedRect: r, cornerRadius: radius).fill()
    }

    private static func frame(_ r: CGRect, _ color: UIColor, _ width: CGFloat = 1, radius: CGFloat = 0) {
        color.setStroke()
        let p = UIBezierPath(roundedRect: r, cornerRadius: radius)
        p.lineWidth = width
        p.stroke()
    }

    private static func portrait(_ r: CGRect) {
        box(r, UIColor(red: 0.80, green: 0.84, blue: 0.87, alpha: 1), radius: 4)
        let shade = UIColor(red: 0.42, green: 0.48, blue: 0.54, alpha: 1)
        shade.setFill()
        UIBezierPath(ovalIn: CGRect(x: r.midX - r.width * 0.2, y: r.minY + r.height * 0.16, width: r.width * 0.4, height: r.height * 0.38)).fill()
        UIBezierPath(ovalIn: CGRect(x: r.midX - r.width * 0.38, y: r.minY + r.height * 0.6, width: r.width * 0.76, height: r.height * 0.7))
            .addClipAndFill(in: r)
    }

    private static let filler = ["Dieses Muster zeigt, wie ein Schreiben dieser Art aufgebaut ist. Es enthält keine echten Angaben.",
                                 "Bitte bewahren Sie die Unterlagen auf. Bei Rückfragen hilft Ihnen unser Büro werktags von 9 bis 17 Uhr.",
                                 "Änderungen und Ergänzungen bedürfen der Schriftform. Mündliche Nebenabreden bestehen nicht."]

    private static func paragraphs(_ count: Int, x: CGFloat, y: CGFloat, width: CGFloat) {
        for i in 0..<count { text(filler[i % filler.count], x, y + CGFloat(i) * 46, 11, .regular, soft, width: width) }
    }

    private static func draw(_ style: Style, _ lines: [String], _ cg: CGContext) {
        let a4 = PDFMaker.a4
        func line(_ i: Int) -> String { i < lines.count ? lines[i] : "" }
        switch style {
        case .idCard:
            let card = CGRect(x: 40, y: 230, width: 515, height: 325)
            box(card, UIColor(red: 0.83, green: 0.91, blue: 0.93, alpha: 1), radius: 20)
            for i in 0..<7 {
                frame(CGRect(x: card.minX + 150 + CGFloat(i) * 24, y: card.minY + 60, width: 220, height: 220),
                      UIColor(red: 0.62, green: 0.77, blue: 0.84, alpha: 0.55), 1, radius: 110)
            }
            text(line(0), 64, 250, 13, .medium, soft)
            text(line(1), 64, 268, 26, .bold, UIColor(red: 0.10, green: 0.31, blue: 0.45, alpha: 1))
            portrait(CGRect(x: 64, y: 316, width: 140, height: 180))
            text(line(2), 230, 330, 22, .semibold)
            text("Nr. L01X00T47 (Muster)", 230, 366, 14, .regular, soft)
            text(line(3), 230, 420, 20, .semibold)
        case .passport:
            box(CGRect(x: 0, y: 0, width: a4.width, height: 150), UIColor(red: 0.44, green: 0.11, blue: 0.18, alpha: 1))
            text(line(0), 60, 58, 30, .bold, UIColor(red: 0.93, green: 0.80, blue: 0.52, alpha: 1))
            portrait(CGRect(x: 60, y: 190, width: 150, height: 195))
            text(line(1), 240, 200, 22, .semibold)
            text("Nr. C01X00T47 (Muster)", 240, 236, 14, .regular, soft)
            text(line(2), 240, 300, 18, .semibold)
            text("P<D<<BERGER<<TOBIAS<<<<<<<<<<<<<<<<<<", 60, 430, 18, .regular, ink, mono: true)
        case .registration:
            box(CGRect(x: 0, y: 0, width: a4.width, height: a4.height), UIColor(red: 0.89, green: 0.95, blue: 0.89, alpha: 1))
            text(line(0), 50, 50, 14.5, .bold, UIColor(red: 0.10, green: 0.35, blue: 0.22, alpha: 1))
            for row in 0..<9 {
                for col in 0..<3 {
                    frame(CGRect(x: 50 + CGFloat(col) * 165, y: 96 + CGFloat(row) * 46, width: 165, height: 46),
                          UIColor(red: 0.45, green: 0.64, blue: 0.51, alpha: 1), 0.8)
                }
            }
            text(line(1), 58, 110, 15, .semibold, ink, width: 320)
            text("Hubraum 1498", 58, 158, 12, .regular, soft)
            text("Farbe Grau", 223, 158, 12, .regular, soft)
            text(line(2), 58, 201, 17, .bold)
        case .insurance:
            let blue = UIColor(red: 0.05, green: 0.27, blue: 0.55, alpha: 1)
            box(CGRect(x: 60, y: 44, width: 46, height: 46), blue, radius: 23)
            let star = UIBezierPath()
            for i in 0..<8 {
                let r: CGFloat = i % 2 == 0 ? 17 : 5, a = CGFloat(i) * .pi / 4 - .pi / 2
                let p = CGPoint(x: 83 + r * cos(a), y: 67 + r * sin(a))
                if i == 0 { star.move(to: p) } else { star.addLine(to: p) }
            }
            star.close()
            UIColor.white.setFill()
            star.fill()
            text(line(0), 118, 57, 16, .bold, blue)
            box(CGRect(x: 60, y: 104, width: 475, height: 3), blue)
            text(line(1), 60, 136, 17, .bold)
            for i in 2..<max(3, lines.count) { text(line(i), 60, 136 + CGFloat(i - 1) * 40, 13, .regular, ink, width: 470) }
            paragraphs(3, x: 60, y: 420, width: 470)
        case .receipt:
            let strip = CGRect(x: 170, y: 30, width: 255, height: 560)
            box(CGRect(x: 0, y: 0, width: a4.width, height: a4.height), UIColor(white: 0.90, alpha: 1))
            box(strip, .white)
            text(line(0), 186, 50, 15, .bold, ink, width: 225, mono: true)
            text(line(1), 186, 92, 11, .regular, ink, width: 225, mono: true)
            text("1 x Kalmo W7      499,00\nLieferung           0,00\n------------------------\nSUMME EUR         499,00", 186, 140, 11, .regular,
                 ink, width: 235, mono: true)
            text(line(2), 186, 216, 11, .semibold, ink, width: 232)
            var x: CGFloat = 190
            for i in 0..<38 { let w: CGFloat = [1.5, 3, 2, 4][i * 7 % 4]; box(CGRect(x: x, y: 262, width: w, height: 54), ink); x += w + 2 }
        case .lease:
            text(line(0), 60, 60, 24, .bold, ink, width: 475)
            box(CGRect(x: 60, y: 98, width: 475, height: 1.5), ink)
            text(line(1), 60, 116, 14)
            text(line(2), 60, 140, 14)
            for i in 0..<5 {
                let y = 184 + CGFloat(i) * 100
                text("§ \(i + 1)", 60, y, 16, .bold)
                paragraphs(1, x: 100, y: y + 2, width: 430)
                paragraphs(1, x: 100, y: y + 42, width: 430)
            }
        case .handover:
            box(CGRect(x: 0, y: 0, width: a4.width, height: 84), UIColor(red: 0.96, green: 0.62, blue: 0.20, alpha: 1))
            text(line(0), 50, 28, 24, .bold, .white)
            text(line(1), 50, 100, 13)
            for (i, room) in ["Küche", "Bad", "Wohnzimmer", "Schlafzimmer", "Flur", "Keller", "Zähler Strom", "Schlüssel"].enumerated() {
                let y = 136 + CGFloat(i) * 42
                frame(CGRect(x: 50, y: y, width: 495, height: 42), UIColor(white: 0.7, alpha: 1), 0.8)
                frame(CGRect(x: 64, y: y + 11, width: 20, height: 20), ink, 1.6, radius: 3)
                if i != 5 { text("✓", 66, y + 8, 18, .bold, UIColor(red: 0.10, green: 0.45, blue: 0.30, alpha: 1)) }
                text(room, 100, y + 11, 15, .medium)
                text("in Ordnung", 400, y + 12, 13, .regular, soft)
            }
        case .will:
            box(CGRect(x: 0, y: 0, width: 18, height: a4.height), UIColor(red: 0.18, green: 0.55, blue: 0.55, alpha: 1))
            text(line(0), 60, 64, 24, .regular, UIColor(red: 0.10, green: 0.40, blue: 0.42, alpha: 1))
            text(line(1), 60, 108, 14)
            paragraphs(9, x: 60, y: 150, width: 460)
            let sign = UIBezierPath()
            sign.move(to: CGPoint(x: 70, y: 640))
            sign.addCurve(to: CGPoint(x: 210, y: 630), controlPoint1: CGPoint(x: 110, y: 570), controlPoint2: CGPoint(x: 140, y: 690))
            sign.lineWidth = 2
            UIColor(red: 0.10, green: 0.20, blue: 0.55, alpha: 1).setStroke()
            sign.stroke()
        case .payslip:
            text(line(1), 50, 44, 13, .semibold, soft)
            text(line(0), 50, 64, 21, .bold)
            text(line(2), 50, 98, 13)
            box(CGRect(x: 50, y: 128, width: 495, height: 28), UIColor(white: 0.22, alpha: 1))
            text("Lohnart", 60, 133, 13, .semibold, .white)
            text("Betrag", 460, 133, 13, .semibold, .white)
            for (i, row) in [("Grundgehalt", "3.150,00"), ("Zulage", "120,00"), ("Lohnsteuer", "−412,30"), ("Krankenversicherung", "−262,80"),
                             ("Rentenversicherung", "−304,10"), ("Auszahlung", "2.290,80")].enumerated() {
                let y = 156 + CGFloat(i) * 30
                if i % 2 == 0 { box(CGRect(x: 50, y: y, width: 495, height: 30), UIColor(white: 0.94, alpha: 1)) }
                text(row.0, 60, y + 6, 13, i == 5 ? .bold : .regular)
                text(row.1, 460, y + 6, 13, i == 5 ? .bold : .regular, ink, width: 90, mono: true)
            }
        case .letter:
            box(CGRect(x: 400, y: 44, width: 135, height: 40), UIColor(red: 0.80, green: 0.16, blue: 0.20, alpha: 1), radius: 4)
            text("Muster Kfz", 414, 52, 18, .bold, .white)
            text("Tobias Berger\nLindenstraße 12", 60, 100, 13, .regular, soft)
            text(line(0), 60, 170, 16, .bold)
            text(line(1), 60, 204, 14)
            paragraphs(4, x: 60, y: 240, width: 470)
        }
    }
}

private extension UIBezierPath {
    /// Füllt die Form, aber nur innerhalb des Rechtecks.
    func addClipAndFill(in rect: CGRect) {
        guard let cg = UIGraphicsGetCurrentContext() else { return }
        cg.saveGState()
        UIBezierPath(rect: rect).addClip()
        fill()
        cg.restoreGState()
    }
}
