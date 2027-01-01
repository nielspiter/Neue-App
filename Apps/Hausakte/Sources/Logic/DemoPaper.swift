import UIKit

/// Gezeichnete Musterpapiere: für die Begrüßung, die leere Akte und die Beispiel-Akte der Bildschirmfotos. Alle Namen, Nummern und
/// Firmen sind erfunden. Jede Art hat ihre eigene Form, damit sich Papiere auch klein unterscheiden wie echte. Die Texte folgen der
/// gewählten Sprache (`DemoWords`).
enum DemoPaper {
    enum Kind: CaseIterable {
        case idCard, passport, lease, handover, contents, registration, carInsurance, livingWill, payslip, receipt, liability, electricity
    }

    /// Die Zeile mit der Frist, wörtlich wie auf dem Papier; `nil`, wenn dieses Papier keine nennt.
    /// `shift`: So viele Tage wandern die Daten mit (`AppClock.demoShift`).
    static func quote(_ kind: Kind, shift: Int = AppClock.demoShift) -> String? {
        switch kind {
        case .idCard: return DemoWords.text("validUntil") + " " + moved(14, 4, 2029, by: shift)
        case .passport: return DemoWords.text("validUntil") + " " + moved(23, 11, 2027, by: shift)
        case .contents: return T("q.sample", moved(15, 5, 2027, by: shift))
        case .liability: return T("q.sample", moved(31, 3, 2028, by: shift))
        case .registration: return DemoWords.text("inspection") + " " + inspectionMonth(by: shift)
        case .receipt: return DemoWords.text("warranty") + " " + moved(19, 3, 2025, by: shift)
        case .electricity: return WelcomeSample.make()?.quote
        default: return nil
        }
    }

    static func pdf(_ kind: Kind) -> Data {
        UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
            ctx.beginPage()
            sheet(kind)
        }
    }

    /// Text der Seite, Zeile für Zeile (für Suche und Fristen der Beispiel-Akte).
    static func text(_ kind: Kind) -> String {
        written = []
        _ = pdf(kind)
        return written.joined(separator: "\n")
    }

    /// Ein „Scan“ (Bild ohne Textebene): Hier liest die echte Texterkennung.
    static func scan(_ kind: Kind) -> UIImage {
        let scale: CGFloat = 3
        // Ganze Bildpunkte: Sonst bleibt die letzte Spalte halb gefüllt und steht als grauer Strich am Blattrand.
        let size = CGSize(width: (PDFMaker.a4.width * scale).rounded(.down), height: (PDFMaker.a4.height * scale).rounded(.down))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            ctx.cgContext.scaleBy(x: scale, y: scale)
            sheet(kind)
        }
    }

    // MARK: Werkzeug

    private static var written: [String] = []
    private static let ink = UIColor(red: 0.110, green: 0.118, blue: 0.141, alpha: 1)
    private static let gray = UIColor(red: 0.357, green: 0.376, blue: 0.420, alpha: 1)
    private static let pen = UIColor(red: 0.114, green: 0.247, blue: 0.541, alpha: 1)

    private static func hex(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }

    static func day(_ d: Int, _ m: Int, _ y: Int) -> String {
        DateScan.make(d, m, y, DateScan.calendar)?.numeric ?? ""
    }

    /// Ein Datum, das mit dem heutigen Tag der Beispiel-Akte wandert: Fristen und alles, was zu ihnen gehört.
    private static func moved(_ d: Int, _ m: Int, _ y: Int, by shift: Int = AppClock.demoShift) -> String {
        guard let date = movedDate(d, m, y, by: shift) else { return "" }
        let parts = DateScan.calendar.dateComponents([.month, .day], from: date)
        let month = parts.month ?? 1, day = parts.day ?? 1
        // „07/02/2027“ ist auf Englisch zweideutig: Dann steht der Monat als Wort auf dem Musterpapier.
        guard day <= 12, day != month, date.numeric.hasPrefix(String(format: "%02d/%02d/", month, day)) else { return date.numeric }
        return date.formatted(Date.FormatStyle(locale: Locale(identifier: "en_US"), calendar: DateScan.calendar).month(.abbreviated).day().year())
    }

    private static func movedDate(_ d: Int, _ m: Int, _ y: Int, by shift: Int) -> Date? {
        DateScan.make(d, m, y, DateScan.calendar).flatMap { DateScan.calendar.date(byAdding: .day, value: shift, to: $0) }
    }

    /// Jahr (zweistellig), Monat und Tag eines wandernden Datums, je mit führender Null.
    private static func digits(_ d: Int, _ m: Int, _ y: Int, by shift: Int) -> (year: String, month: String, day: String) {
        guard let date = movedDate(d, m, y, by: shift) else { return ("27", "01", "01") }
        let parts = DateScan.calendar.dateComponents([.year, .month, .day], from: date)
        func two(_ value: Int?) -> String { String(format: "%02d", (value ?? 1) % 100) }
        return (two(parts.year), two(parts.month), two(parts.day))
    }

    private static func inspectionMonth(by shift: Int = AppClock.demoShift) -> String {
        let due = digits(15, 4, 2027, by: shift)
        return due.month + "/" + due.year
    }

    private static func w(_ key: String) -> String { DemoWords.text(key) }

    private static func put(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, bold: Bool = false, _ color: UIColor = ink,
                            width: CGFloat = 480, right: Bool = false, mono: Bool = false, leading: CGFloat = 0, log: Bool = true) {
        let weight: UIFont.Weight = bold ? .bold : .regular
        let font = mono ? UIFont.monospacedSystemFont(ofSize: size, weight: weight) : UIFont.systemFont(ofSize: size, weight: weight)
        let style = NSMutableParagraphStyle()
        style.alignment = right ? .right : .left
        style.lineSpacing = leading
        let shown = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
        shown.draw(with: CGRect(x: x, y: y, width: width, height: 400), options: [.usesLineFragmentOrigin], context: nil)
        if log { written.append(s) }
    }

    private static func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ color: UIColor, radius: CGFloat = 0) {
        color.setFill()
        UIBezierPath(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: radius).fill()
    }

    private static func rule(_ y: CGFloat, _ color: UIColor = UIColor(red: 0.788, green: 0.808, blue: 0.839, alpha: 1), x: CGFloat = 60, width: CGFloat = 475,
                             height: CGFloat = 1) {
        box(x, y, width, height, color)
    }

    private static func line(_ points: [CGPoint], _ color: UIColor, _ width: CGFloat) {
        guard let first = points.first else { return }
        let p = UIBezierPath()
        p.move(to: first)
        points.dropFirst().forEach { p.addLine(to: $0) }
        p.lineWidth = width
        p.lineCapStyle = .round
        p.lineJoinStyle = .round
        color.setStroke()
        p.stroke()
    }

    private static func fill(_ points: [CGPoint], _ color: UIColor) {
        guard let first = points.first else { return }
        let p = UIBezierPath()
        p.move(to: first)
        points.dropFirst().forEach { p.addLine(to: $0) }
        p.close()
        color.setFill()
        p.fill()
    }

    private static func paragraphs(_ keys: [String], y: CGFloat, size: CGFloat = 11.5, gap: CGFloat = 10, _ color: UIColor = gray) {
        var top = y
        for key in keys {
            let text = w(key)
            put(text, 60, top, size, color, width: 475, leading: 3)
            let style = NSMutableParagraphStyle()
            style.lineSpacing = 3
            let box = NSAttributedString(string: text, attributes: [.font: UIFont.systemFont(ofSize: size), .paragraphStyle: style])
                .boundingRect(with: CGSize(width: 475, height: 400), options: [.usesLineFragmentOrigin], context: nil)
            top += box.height.rounded(.up) + gap
        }
    }

    /// Beschriftung grau, Wert daneben.
    private static func fields(_ rows: [(String, String)], y: CGFloat, x: CGFloat = 60, column: CGFloat = 138) {
        for (i, row) in rows.enumerated() {
            let top = y + CGFloat(i) * 27
            put(row.0, x, top, 13, gray, width: column, log: false)
            put(row.1, x + column, top, 13, width: 330, log: false)
            written.append(row.0 + " " + row.1)
        }
    }

    /// Die Zeile mit der Frist: Beschriftung bis zur ersten Zahl, Rest fett. Endet sie mit einem kurzen Wort („Préavis de“), ist es ein
    /// Satz: Dann geht er ohne Lücke weiter.
    private static func deadline(_ quote: String, y: CGFloat, x: CGFloat = 60, column: CGFloat = 138) {
        let split = quote.firstIndex(where: \.isNumber) ?? quote.startIndex
        let label = String(quote[..<split]).trimmingCharacters(in: .whitespaces)
        put(label, x, y, 13, gray, width: 200, log: false)
        let width = (label as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 13)]).width
        let last = label.split(separator: " ").dropFirst().last?.count ?? 9
        let start = last <= 3 ? width + 4 : max(column, width + 8)
        put(String(quote[split...]), x + start, y, 13, bold: true, width: 330, log: false)
        written.append(quote)
    }

    private static func letterhead(_ lines: String, x: CGFloat = 410, y: CGFloat = 50) {
        put(lines, x, y, 9.5, gray, width: 160, leading: 2)
    }

    private static func address(_ name: String) {
        put(name + "\nLindenstraße 12\n20099 Musterstadt", 60, 150, 12.5, width: 240, leading: 3)
    }

    private static func signature(x: CGFloat, y: CGFloat) {
        let p = UIBezierPath()
        p.move(to: CGPoint(x: x + 4, y: y + 32))
        p.addCurve(to: CGPoint(x: x + 22, y: y + 30), controlPoint1: CGPoint(x: x + 20, y: y + 2), controlPoint2: CGPoint(x: x + 26, y: y + 6))
        p.addCurve(to: CGPoint(x: x + 52, y: y + 30), controlPoint1: CGPoint(x: x + 30, y: y + 8), controlPoint2: CGPoint(x: x + 44, y: y + 4))
        p.addCurve(to: CGPoint(x: x + 88, y: y + 26), controlPoint1: CGPoint(x: x + 62, y: y + 44), controlPoint2: CGPoint(x: x + 72, y: y + 10))
        p.addCurve(to: CGPoint(x: x + 136, y: y + 22), controlPoint1: CGPoint(x: x + 100, y: y + 42), controlPoint2: CGPoint(x: x + 116, y: y + 16))
        p.lineWidth = 1.8
        p.lineCapStyle = .round
        pen.setStroke()
        p.stroke()
    }

    /// Passfoto einer erfundenen Person (mit KI erzeugt, BILDNACHWEISE.md); ohne Bilddatei eine neutrale Fläche.
    private static func portrait(_ name: String, _ x: CGFloat, _ y: CGFloat) {
        let area = CGRect(x: x, y: y, width: 150, height: 193)
        guard let cg = UIGraphicsGetCurrentContext() else { return }
        cg.saveGState()
        UIBezierPath(roundedRect: area, cornerRadius: 4).addClip()
        hex(0xD3DBE0).setFill()
        cg.fill(area)
        UIImage(named: name)?.draw(in: area)
        cg.restoreGState()
    }

    /// Kleine Beschriftung mit dem Wert darunter (Ausweis, Fahrzeugschein).
    private static func stacked(_ label: String, _ value: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, bold: Bool = false,
                                small: CGFloat = 11, _ color: UIColor = gray) {
        put(label, x, y, small, color, width: 175)
        put(value, x, y + small + 2, size, bold: bold, width: 175)
    }

    private static func table(_ rows: [(String, String)], y: CGFloat, step: CGFloat = 30) {
        for (i, row) in rows.enumerated() {
            let top = y + CGFloat(i) * step
            if i % 2 == 0 { box(60, top, 475, step, hex(0xF3F5F8)) }
            put(row.0, 72, top + 7, 12.5, width: 300)
            put(row.1, 405, top + 7, 12.5, width: 120, right: true)
        }
    }

    // MARK: Bogen

    /// Wie weit eine Karte schief auf dem Scanner lag (Grad). Alle Blätter liegen gerade und haben saubere Ränder.
    private static func tilt(_ kind: Kind) -> CGFloat {
        switch kind {
        case .idCard: return -0.6
        case .passport: return 0.5
        case .registration: return -0.3
        default: return 0
        }
    }

    /// Weißer Bogen mit dem Papier darauf.
    private static func sheet(_ kind: Kind) {
        let page = PDFMaker.a4
        box(0, 0, page.width, page.height, .white)
        let angle = tilt(kind) * .pi / 180
        guard angle != 0, let cg = UIGraphicsGetCurrentContext() else { return draw(kind) }
        cg.saveGState()
        cg.translateBy(x: page.midX, y: page.midY)
        cg.rotate(by: angle)
        cg.translateBy(x: -page.midX, y: -page.midY)
        draw(kind)
        cg.restoreGState()
    }

    /// Eine Karte auf dem weißen Bogen, mit dem schmalen Schatten ihrer Kante.
    private static func cardBase(_ area: CGRect, _ color: UIColor, radius: CGFloat) {
        for grow in [CGFloat(3), 2, 1] {
            let shadow = area.insetBy(dx: -grow, dy: -grow)
            box(shadow.minX, shadow.minY + 1, shadow.width, shadow.height, .black.withAlphaComponent(0.06), radius: radius + grow)
        }
        box(area.minX, area.minY, area.width, area.height, color, radius: radius)
    }

    // MARK: Papiere

    private static func draw(_ kind: Kind) {
        let quote = self.quote(kind) ?? ""
        switch kind {
        case .idCard: idCard(quote)
        case .passport: passport(quote)
        case .registration: registration()
        case .contents: contents(quote)
        case .liability: liability(quote)
        case .electricity: electricity(quote)
        case .receipt: receipt(quote)
        case .lease: lease()
        case .handover: handover()
        case .livingWill: livingWill()
        case .payslip: payslip()
        case .carInsurance: carInsurance()
        }
    }

    private static func idCard(_ quote: String) {
        cardBase(CGRect(x: 30, y: 250, width: 535, height: 337), hex(0xDDE9EE), radius: 20)
        if let cg = UIGraphicsGetCurrentContext() {
            cg.saveGState()
            UIBezierPath(roundedRect: CGRect(x: 30, y: 250, width: 535, height: 337), cornerRadius: 20).addClip()
            hex(0x8FB9CA).withAlphaComponent(0.38).setStroke()
            for i in 0..<12 {
                let r = 20 + CGFloat(i) * 18
                UIBezierPath(ovalIn: CGRect(x: 360 - r, y: 440 - r, width: 2 * r, height: 2 * r)).stroke()
            }
            cg.restoreGState()
        }
        put(w("idCard"), 60, 276, 20, bold: true, hex(0x1F506D), width: 330)
        put(w("specimen"), 392, 272, 25, bold: true, hex(0x1F506D), width: 150, right: true)
        portrait("muster-pass-jana", 60, 324)
        stacked(w("surname"), "BERGER", 234, 322, 19, bold: true)
        stacked(w("firstName"), "JANA", 234, 368, 19, bold: true)
        stacked(w("birthday"), day(6, 9, 1986), 234, 414, 17)
        stacked(w("validUntil"), moved(14, 4, 2029), 234, 462, 19, bold: true)
        put("L01X00T47", 420, 500, 17, width: 130, mono: true)
    }

    private static func passport(_ quote: String) {
        cardBase(CGRect(x: 30, y: 215, width: 535, height: 392), hex(0xE8E9F3), radius: 14)
        put(w("passport"), 60, 237, 20, bold: true, hex(0x7B2436), width: 260)
        put(w("specimen"), 372, 232, 27, bold: true, hex(0x7B2436), width: 170, right: true)
        portrait("muster-pass-tobias", 60, 281)
        stacked(w("surname"), "BERGER", 234, 281, 18, bold: true)
        stacked(w("firstName"), "TOBIAS", 234, 325, 18, bold: true)
        stacked(w("issued"), moved(24, 11, 2017), 234, 369, 16)
        stacked(w("validUntil"), moved(23, 11, 2027), 234, 415, 18, bold: true)
        box(30, 515, 535, 92, .white)
        put("P<MUSBERGER<<TOBIAS<<<<<<<<<<<<<<<<<<", 60, 533, 16, mono: true)
        let end = digits(23, 11, 2027, by: AppClock.demoShift)
        put("C01X00T478MUS8409217M" + end.year + end.month + end.day + "9<<<<<<<<", 60, 561, 16, mono: true)
    }

    private static func registration() {
        let green = hex(0x4D7460), edge = hex(0x9AB8A6)
        box(0, 200, 596, 420, hex(0xE6EFE9))
        for i in 0..<3 {
            let r = CGRect(x: 24 + CGFloat(i) * 184, y: 220, width: 178, height: 380)
            box(r.minX, r.minY, r.width, r.height, hex(0xEFF5F1))
            edge.setStroke()
            UIBezierPath(rect: r).stroke()
        }
        put(w("registration"), 36, 232, 11.5, bold: true, hex(0x235A3B), width: 158)
        let left = [(w("plate"), "MU SB 204"), (w("keeper"), "Tobias Berger"), (w("street"), "Lindenstraße 12"), (w("city"), "Musterstadt"),
                    (w("registered"), day(12, 4, 2022))]
        for (i, row) in left.enumerated() { stacked(row.0, row.1, 36, 292 + CGFloat(i) * 50, 14, small: 9, green) }
        let middle = [(w("make"), "Kalda"), (w("model"), "Viso Kombi"), (w("engine"), "1498 cm³"), (w("power"), "96 kW"),
                      (w("colour"), w("greyColour")), (w("seats"), "5")]
        for (i, row) in middle.enumerated() { stacked(row.0, row.1, 220, 234 + CGFloat(i) * 50, 14, small: 9, green) }
        stacked(w("inspection"), inspectionMonth(), 404, 234, 17, bold: true, small: 10, green)
        rule(300, edge, x: 404, width: 142)
        rule(350, edge, x: 404, width: 142)
    }

    private static func contents(_ quote: String) {
        let blue = hex(0x0F5B8C)
        box(0, 0, 596, 124, hex(0xDCEBF5))
        fill([CGPoint(x: 63, y: 83), CGPoint(x: 63, y: 65), CGPoint(x: 79, y: 52), CGPoint(x: 95, y: 65), CGPoint(x: 95, y: 83)], blue)
        box(73, 71, 12, 12, .white)
        put("Halvern Versicherung AG", 110, 56, 17, bold: true, blue, width: 270)
        letterhead("Halvern Versicherung AG\n" + w("service") + "\nPostfach 12 04\n20001 Musterstadt")
        address(w("family") + " Berger")
        put("Musterstadt, " + moved(2, 5, 2025), 375, 206, 11, gray, width: 160, right: true)
        put(w("policy"), 60, 262, 20, bold: true)
        put(w("contents"), 60, 290, 14)
        rule(326)
        fields([(w("policyNo"), "HR 4471 208"), (w("area"), "92 m²"), (w("start"), moved(15, 5, 2025))], y: 346)
        deadline(quote, y: 427)
        fields([(w("premium"), "84,20 € " + w("perYear")), (w("payment"), w("debit"))], y: 454)
        paragraphs(["contents1", "report", "renewal"], y: 530)
        signature(x: 60, y: 704)
        rule(790)
    }

    private static func liability(_ quote: String) {
        let teal = hex(0x14776F)
        box(0, 0, 596, 10, teal)
        box(56, 46, 42, 42, teal, radius: 21)
        line([CGPoint(x: 69, y: 57), CGPoint(x: 69, y: 77)], .white, 3.6)
        line([CGPoint(x: 83, y: 57), CGPoint(x: 70, y: 68), CGPoint(x: 84, y: 77)], .white, 3.6)
        put("Kornau Versicherung AG", 112, 54, 19, bold: true, teal)
        put(w("liability"), 112, 80, 12, gray)
        address("Jana Berger")
        put(moved(10, 3, 2025), 375, 206, 11, gray, width: 160, right: true)
        put(w("policy"), 60, 258, 20, bold: true)
        rule(300, teal)
        fields([(w("policyNo"), "PH 2210 846"), (w("insured"), "Jana Berger"), (w("start"), moved(1, 4, 2025))], y: 318)
        deadline(quote, y: 399)
        fields([(w("premium"), "61,50 € " + w("perYear")), (w("cover"), "10.000.000 €")], y: 426)
        rule(484)
        paragraphs(["liability1", "report", "renewal"], y: 512)
        signature(x: 60, y: 668)
    }

    private static func electricity(_ quote: String) {
        let blue = hex(0x1F4FBF)
        box(60, 44, 44, 44, blue, radius: 12)
        fill([CGPoint(x: 84, y: 51), CGPoint(x: 72, y: 69), CGPoint(x: 81, y: 69), CGPoint(x: 79, y: 81), CGPoint(x: 92, y: 62), CGPoint(x: 83, y: 62)],
             .white)
        put("Lumera Strom", 118, 52, 21, bold: true, blue)
        letterhead("Lumera Strom GmbH\n" + w("service") + "\nPostfach 40 10\n20001 Musterstadt", y: 46)
        put("Alex Muster\nMusterstraße 1\n20099 Musterstadt", 60, 150, 12.5, width: 240, leading: 3)
        let year = WelcomeSample.year()
        put(day(2, 10, year - 1), 375, 206, 11, gray, width: 160, right: true)
        put(w("electricity"), 60, 262, 20, bold: true)
        rule(300)
        fields([(w("customerNo"), "40 118 27"), (w("start"), day(1, 1, year)), (w("term"), T("span.months", count: 12))], y: 318)
        deadline(quote, y: 399)
        fields([(w("premium"), "62,00 € " + w("perMonth")), (w("payment"), w("debit"))], y: 426)
        rule(484)
        paragraphs(["electricity1"], y: 512)
    }

    private static func receipt(_ quote: String) {
        // Ein Kassenbeleg: wenig Text, groß gedruckt.
        box(0, 0, 596, 150, hex(0xC2321F))
        put("Halmbeck", 50, 28, 50, bold: true, .white)
        put("Bahnhofstraße 8, 20099 Musterstadt", 52, 96, 18, .white)
        put(w("invoice") + " 25-0318", 50, 190, 22, bold: true, width: 320)
        put(moved(19, 3, 2025), 375, 192, 20, width: 170, right: true)
        rule(236, ink, x: 50, width: 495, height: 2)
        let rows = [(w("washer") + " Kalmo W7", "499,00 €"), (w("delivery"), "39,00 €"), (w("oldDevice"), "0,00 €")]
        for (i, row) in rows.enumerated() {
            let y = 256 + CGFloat(i) * 40
            put(row.0, 50, y, 20, width: 370)
            put(row.1, 425, y, 20, width: 120, right: true)
        }
        rule(384, ink, x: 50, width: 495, height: 2)
        put(w("total"), 50, 402, 26, bold: true, width: 300)
        put("538,00 €", 365, 402, 26, bold: true, width: 180, right: true)
        put(quote, 50, 480, 20, bold: true, width: 520)
        paragraphs(["receipt1", "receipt2"], y: 546, size: 14)
    }

    private static func lease() {
        box(0, 0, 596, 132, hex(0xE7E9F1))
        put(w("lease"), 60, 36, 34, bold: true)
        put("Lindenstraße 12, 20099 Musterstadt", 62, 86, 15, hex(0x5D574C))
        fields([(w("landlord"), "Hausverwaltung Sommer"), (w("tenant"), "Jana & Tobias Berger"), (w("home"), "Lindenstraße 12")], y: 152)
        for i in 1...5 {
            let y = 252 + CGFloat(i - 1) * 108
            put("§ \(i)  " + w("lease.h\(i)"), 60, y, 13.5, bold: true)
            paragraphs(["lease.p\(i)", "written"], y: y + 22, gap: 3)
        }
    }

    private static func handover() {
        put(w("handover"), 60, 56, 24, bold: true)
        put("Lindenstraße 12, " + day(1, 8, 2019), 60, 92, 12.5, gray)
        box(60, 130, 475, 30, hex(0x2F5FA7))
        put(w("room"), 74, 137, 12, bold: true, .white, width: 200)
        put(w("condition"), 300, 137, 12, bold: true, .white, width: 220)
        let rooms = [("kitchen", "good"), ("bath", "joint"), ("living", "good"), ("bedroom", "good"), ("child", "scratch"), ("hall", "good"),
                     ("cellar", "good"), ("keys", "three")]
        for (i, room) in rooms.enumerated() {
            let y = 160 + CGFloat(i) * 42
            box(60, y, 475, 42, i % 2 == 0 ? .white : hex(0xF4F6FA))
            put(w(room.0), 74, y + 13, 13, width: 200)
            put(w(room.1), 300, y + 13, 13, gray, width: 225)
        }
        fields([(w("power1"), "18.402 kWh"), (w("gas"), "6.215 m³"), (w("water"), "311 m³")], y: 530)
        signature(x: 60, y: 660)
        signature(x: 310, y: 660)
        rule(712, gray, width: 180)
        rule(712, gray, x: 310, width: 180)
        put(w("landlord"), 60, 718, 10, gray, width: 180)
        put(w("tenant"), 310, 718, 10, gray, width: 180)
    }

    private static func livingWill() {
        box(0, 0, 596, 136, hex(0xDFF0EE))
        put(w("will"), 60, 42, 25, bold: true, hex(0x17605F))
        put("Jana Berger, " + day(6, 9, 1986), 60, 88, 13)
        paragraphs(["will1", "will2", "will3", "will4", "will5"], y: 156, size: 13, gap: 18, hex(0x33363E))
        signature(x: 60, y: 620)
        rule(672, gray, width: 220)
        put("Musterstadt, " + day(14, 3, 2024), 60, 678, 10.5, gray)
    }

    private static func payslip() {
        box(36, 36, 523, 150, hex(0xE9EDF2))
        put("Muster Logistik GmbH", 60, 50, 15, bold: true)
        put(w("payslip"), 60, 76, 27, bold: true)
        let paid = digits(15, 12, 2026, by: AppClock.demoShift)
        put(paid.month + "/20" + paid.year, 60, 116, 15, gray)
        put("Tobias Berger, Nr. 1184", 60, 150, 13)
        box(60, 186, 475, 28, hex(0x35506E))
        put(w("payItem"), 72, 192, 12, bold: true, .white, width: 250)
        put(w("amount"), 405, 192, 12, bold: true, .white, width: 120, right: true)
        table([(w("basePay"), "3.150,00 €"), (w("bonus"), "120,00 €"), (w("tax"), "−412,30 €"), (w("health"), "−262,80 €"),
               (w("pension"), "−304,10 €"), (w("jobless"), "−42,51 €"), (w("care"), "−58,86 €")], y: 214)
        rule(430, ink, height: 1.5)
        put(w("payout"), 72, 442, 15, bold: true, width: 300)
        put("2.189,43 €", 385, 442, 15, bold: true, width: 140, right: true)
        paragraphs(["payslip1"], y: 490)
    }

    private static func carInsurance() {
        box(0, 0, 596, 124, hex(0x1C2F6B))
        fill([CGPoint(x: 435, y: 124), CGPoint(x: 507, y: 0), CGPoint(x: 596, y: 0), CGPoint(x: 596, y: 124)], hex(0xF2B632))
        put("Tarno", 60, 36, 40, bold: true, .white, width: 250)
        address("Tobias Berger")
        put(w("carInsurance"), 60, 262, 20, bold: true)
        fields([(w("plate"), "MU SB 204"), (w("policyNo"), "KF 7790 031"), (w("cover"), w("partial")), (w("premium"), "318,40 € " + w("perYear"))], y: 310)
        paragraphs(["car1", "questions"], y: 450)
    }
}
