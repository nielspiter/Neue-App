import UIKit

/// Beispielskripte: ein Diabetes-Skript zum Ausprobieren ohne Foto, dazu drei weitere Seiten für Bezahlseite und Bildschirmfotos.
/// Deutsch oder Englisch. Quellen aller Fachangaben: APP.md, Abschnitt „Beispielskripte“.
enum SampleDeck {
    /// Gesetzte Seite eines Beispielskripts.
    struct Page: Decodable {
        let sampleTitle: String
        let header: String
        let number: String
        /// Handschrift am Rand neben Zeile `noteLine`.
        let handwriting: String
        let noteLine: Int
        let page: [String]
        let figure: Figure?
        enum CodingKeys: String, CodingKey {
            case sampleTitle = "sample_title", header, number, handwriting, noteLine = "note_line", page, figure
        }
    }

    /// Beschriftung der gezeichneten Abbildung (Nephron, Schema). Die Teile tragen Zahlen statt Namen, damit sie keine Antwort verraten.
    struct Figure: Decodable {
        let caption: String
        let cortex: String
        let medulla: String
        /// Handschrift neben der Zeichnung.
        let note: [String]
    }

    static let names = ["diabetes", "antidiabetics", "kidney", "pancreas"]

    static func data(_ name: String = "diabetes", language: String = AppSprache.code) -> Data? {
        let suffix = language == "de" ? "DE" : "EN"
        // Das Diabetes-Skript ist zugleich die Beispiel-Auswertung des Foto-Ablaufs.
        let file = name == "diabetes" ? (suffix == "DE" ? "DemoStudy" : "DemoStudyEN") : "Sample-\(name)-\(suffix)"
        guard let url = Bundle.main.url(forResource: file, withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Auswertung samt Stellen auf der gesetzten Seite.
    static func analysis(_ name: String = "diabetes", language: String = AppSprache.code) -> StudyAnalysis? {
        guard let data = data(name, language: language), let analysis = try? JSONDecoder().decode(StudyAnalysis.self, from: data) else { return nil }
        return page(name, language: language).map { analysis.located(in: [SamplePage($0).lines]) } ?? analysis
    }

    static func makeDeck(_ name: String = "diabetes", now: Date = .now) -> Deck? {
        guard let analysis = analysis(name) else { return nil }
        let deck = analysis.shufflingOptions().makeDeck(photos: [pageJPEG(name)].compactMap { $0 }, now: now)
        if let title = page(name)?.sampleTitle { deck.title = title }
        return deck
    }

    static func page(_ name: String = "diabetes", language: String = AppSprache.code) -> Page? {
        data(name, language: language).flatMap { try? JSONDecoder().decode(Page.self, from: $0) }
    }

    /// Die Skriptseite als Bild, damit auch im Beispiel jede Karte ihre Stelle zeigt.
    static func pageJPEG(_ name: String = "diabetes") -> Data? {
        page(name).flatMap { SamplePage($0).image().jpegData(compressionQuality: 0.85) }
    }

    static func ref(_ name: String) -> PageRef {
        PageRef(key: "sample-\(name)-\(AppSprache.code)", load: { pageJPEG(name) })
    }

    private final class PlaceBox {
        let places: [Place]
        init(_ places: [Place]) { self.places = places }
    }

    private static let memo = NSCache<NSString, PlaceBox>()

    /// Stellen einer Beispielseite, einmal berechnet.
    static func places(_ name: String) -> [Place] {
        let key = "\(name)-\(AppSprache.code)" as NSString
        if let box = memo.object(forKey: key) { return box.places }
        guard let analysis = analysis(name) else { return [] }
        let places = Place.groups(analysis.cards.map(\.place) + analysis.questions.map(\.place)).map { $0.place }
        memo.setObject(PlaceBox(places), forKey: key)
        return places
    }

    /// Streifen für Seiten außerhalb des Speichers (Begrüßung, Bezahlseite). `known` = Stellen mit Marker statt Streifen.
    static func marks(_ name: String, known: Set<Int> = [], peeled: [Int: CGFloat] = [:]) -> [PageMark] {
        places(name).enumerated().map { index, place in
            let look: PageMark.Look
            if let share = peeled[index] { look = .peeled(share) } else { look = known.contains(index) ? .known : .covered(lifted: false) }
            return PageMark(id: "\(name)-\(index)", rects: place.answer, look: look)
        }
    }
}

/// Setzt eine Beispielseite. Lage aller Zeilen und Wörter steht damit fest, ohne Texterkennung.
struct SamplePage {
    static let size = CGSize(width: 1000, height: 1414)
    private static let left: CGFloat = 90
    private static let lineWidth: CGFloat = 830

    private struct Row {
        let text: String
        let font: UIFont
        let y: CGFloat
    }

    let page: SampleDeck.Page
    private let rows: [Row]

    init(_ page: SampleDeck.Page) {
        self.page = page
        var rows: [Row] = []
        var y: CGFloat = 140
        for line in page.page {
            let isTitle = line.hasPrefix("# ")
            let text = isTitle ? String(line.dropFirst(2)) : line
            // Eine ganze Leerzeile: So enden Ausschnitte immer zwischen zwei Zeilen.
            if isTitle, !rows.isEmpty { y += 56 }
            rows.append(Row(text: text, font: Self.fitting(text, size: isTitle ? 35 : 33, weight: isTitle ? .semibold : .regular), y: y))
            y += 56
        }
        self.rows = rows
    }

    private static func serif(_ size: CGFloat, _ weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        return base.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) } ?? base
    }

    private static func width(_ text: String, _ font: UIFont) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font]).width
    }

    private static func fitting(_ text: String, size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let font = serif(size, weight)
        let needed = width(text, font)
        return needed > lineWidth ? serif(size * lineWidth / needed, weight) : font
    }

    /// Zeilen und Wörter in Anteilen der Seite.
    var lines: [SourceFinder.Line] {
        rows.map { row in
            var words: [SourceFinder.Word] = []
            for part in row.text.split(separator: " ") {
                let before = Self.width(String(row.text[..<part.startIndex]), row.font)
                words.append(SourceFinder.Word(text: String(part), box: Self.fraction(x: Self.left + before, y: row.y, width: Self.width(String(part), row.font))))
            }
            return SourceFinder.Line(text: row.text, box: Self.fraction(x: Self.left, y: row.y, width: Self.width(row.text, row.font)), words: words)
        }
    }

    private static func fraction(x: CGFloat, y: CGFloat, width: CGFloat) -> CGRect {
        CGRect(x: x / size.width, y: y / size.height, width: width / size.width, height: 42 / size.height)
    }

    func image() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.5
        format.opaque = true
        return UIGraphicsImageRenderer(size: Self.size, format: format).image { context in
            let cg = context.cgContext
            UIColor(red: 0.985, green: 0.988, blue: 0.99, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: Self.size))
            let ink = UIColor(white: 0.12, alpha: 1)
            let small: [NSAttributedString.Key: Any] = [.font: Self.serif(25, .regular), .foregroundColor: UIColor(white: 0.36, alpha: 1)]
            (page.header as NSString).draw(at: CGPoint(x: Self.left, y: 62), withAttributes: small)
            let numberWidth = (page.number as NSString).size(withAttributes: small).width
            (page.number as NSString).draw(at: CGPoint(x: Self.left + Self.lineWidth - numberWidth, y: 62), withAttributes: small)
            UIColor(white: 0.62, alpha: 1).setFill()
            context.fill(CGRect(x: Self.left, y: 104, width: Self.lineWidth, height: 1.5))
            for row in rows {
                // Schrift mittig in der 42 hohen Zeile.
                let y = row.y + (42 - row.font.lineHeight) / 2
                (row.text as NSString).draw(at: CGPoint(x: Self.left, y: y), withAttributes: [.font: row.font, .foregroundColor: ink])
            }
            handwriting(cg)
            if let figure = page.figure { NephronFigure(figure: figure, left: Self.left, right: Self.left + Self.lineWidth, font: Self.serif(25, .regular), hand: Self.hand(32)).draw(in: cg) }
            shade(cg)
        }
    }

    static let pen = UIColor(red: 0.18, green: 0.27, blue: 0.62, alpha: 1)

    private static func hand(_ size: CGFloat) -> UIFont {
        UIFont(name: "BradleyHandITCTT-Bold", size: size) ?? UIFont.italicSystemFont(ofSize: size - 2)
    }

    private func handwriting(_ cg: CGContext) {
        guard rows.indices.contains(page.noteLine), !page.handwriting.isEmpty else { return }
        let row = rows[page.noteLine]
        let font = Self.hand(34)
        // Mit dem Kugelschreiber unterstrichen.
        let end = Self.left + Self.width(row.text, row.font)
        let line = UIBezierPath()
        line.move(to: CGPoint(x: Self.left + 2, y: row.y + 47))
        line.addCurve(to: CGPoint(x: end - 2, y: row.y + 44), controlPoint1: CGPoint(x: Self.left + (end - Self.left) * 0.3, y: row.y + 42),
                      controlPoint2: CGPoint(x: Self.left + (end - Self.left) * 0.7, y: row.y + 50))
        line.lineWidth = 3
        line.lineCapStyle = .round
        Self.pen.setStroke()
        line.stroke()
        cg.saveGState()
        cg.translateBy(x: Self.left + Self.width(row.text, row.font) + 26, y: row.y + 4)
        cg.rotate(by: -4 * .pi / 180)
        (page.handwriting as NSString).draw(at: .zero, withAttributes: [.font: font, .foregroundColor: Self.pen])
        cg.restoreGState()
    }

    /// Falz links und ruhiges Fensterlicht, damit die Seite wie ein Foto und nicht wie eine Datei wirkt.
    private func shade(_ cg: CGContext) {
        let space = CGColorSpaceCreateDeviceRGB()
        func gradient(_ from: CGFloat, _ to: CGFloat) -> CGGradient? {
            let colors = [UIColor(red: 0.10, green: 0.11, blue: 0.16, alpha: from).cgColor, UIColor(red: 0.10, green: 0.11, blue: 0.16, alpha: to).cgColor]
            return CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 1])
        }
        if let fold = gradient(0.20, 0) {
            cg.drawLinearGradient(fold, start: .zero, end: CGPoint(x: 90, y: 0), options: [])
        }
        if let light = gradient(0, 0.075) {
            cg.drawLinearGradient(light, start: CGPoint(x: 200, y: 0), end: CGPoint(x: Self.size.width, y: Self.size.height), options: [])
        }
    }
}

/// Selbst gezeichnetes Schema eines Nephrons, von links nach rechts: Kapsel mit Gefäßknäuel (1), proximaler Tubulus (2), Henle-Schleife (3),
/// distaler Tubulus (4), Sammelrohr (5). Kapsel und gewundene Teile liegen in der Rinde, die Schleife taucht ins Mark. Quelle: OpenStax 25.6.
private struct NephronFigure {
    let figure: SampleDeck.Figure
    let left: CGFloat
    let right: CGFloat
    let font: UIFont
    let hand: UIFont

    private static let line = UIColor(red: 0.17, green: 0.18, blue: 0.21, alpha: 1)
    private static let paper = UIColor(red: 0.985, green: 0.988, blue: 0.99, alpha: 1)
    private static let tint = UIColor(red: 0.90, green: 0.92, blue: 0.95, alpha: 1)
    private static let quiet = UIColor(white: 0.36, alpha: 1)

    private typealias Curve = (to: CGPoint, a: CGPoint, b: CGPoint)

    func draw(in cg: CGContext) {
        border()
        tube(from: CGPoint(x: 800, y: 930), [], to: CGPoint(x: 800, y: 1340), width: 32)
        // Dünner Teil der Schleife zuerst, die dicken Teile liegen darüber.
        tube(from: CGPoint(x: 500, y: 1080), [(p(500, 1250), p(500, 1130), p(500, 1200)), (p(548, 1250), p(500, 1290), p(548, 1290))],
             to: CGPoint(x: 548, y: 1190), width: 12)
        tube(from: CGPoint(x: 548, y: 1210), [(p(548, 1010), p(548, 1140), p(548, 1070)), (p(600, 1000), p(548, 950), p(600, 950)),
                                              (p(652, 1000), p(600, 1050), p(652, 1050)), (p(704, 990), p(652, 950), p(704, 950)),
                                              (p(790, 1010), p(704, 1016), p(740, 1010))], to: nil, width: 20)
        tube(from: CGPoint(x: 330, y: 1000), [(p(392, 950), p(360, 1000), p(364, 950)), (p(448, 1050), p(420, 950), p(420, 1050)),
                                              (p(486, 960), p(470, 1050), p(470, 960)), (p(500, 1100), p(500, 960), p(500, 990))], to: nil, width: 24)
        capsule()
        flowArrow()
        for (number, x, y) in [(1, 288, 922), (2, 448, 922), (3, 456, 1262), (4, 652, 922), (5, 850, 1200)] as [(Int, CGFloat, CGFloat)] {
            badge(number, CGPoint(x: x, y: y))
        }
        text(figure.cortex, at: CGPoint(x: left, y: 1070))
        text(figure.medulla, at: CGPoint(x: left, y: 1114))
        text(figure.caption, at: CGPoint(x: left, y: 1360))
        note(in: cg)
    }

    private func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

    private func text(_ string: String, at point: CGPoint) {
        (string as NSString).draw(at: point, withAttributes: [.font: font, .foregroundColor: Self.quiet])
    }

    /// Grenze zwischen Rinde und Mark.
    private func border() {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: left, y: 1108))
        path.addLine(to: CGPoint(x: right, y: 1108))
        path.setLineDash([10, 8], count: 2, phase: 0)
        path.lineWidth = 2
        UIColor(white: 0.55, alpha: 1).setStroke()
        path.stroke()
    }

    /// Röhre: breiter dunkler Strich, darin ein schmalerer heller.
    private func tube(from start: CGPoint, _ curves: [Curve], to end: CGPoint?, width: CGFloat) {
        let path = UIBezierPath()
        path.move(to: start)
        for curve in curves { path.addCurve(to: curve.to, controlPoint1: curve.a, controlPoint2: curve.b) }
        if let end { path.addLine(to: end) }
        path.lineJoinStyle = .round
        path.lineWidth = width
        Self.line.setStroke()
        path.stroke()
        path.lineWidth = width - 5
        Self.tint.setStroke()
        path.stroke()
    }

    private func capsule() {
        // Offen zum Tubulus hin (rechts).
        let ring = UIBezierPath(arcCenter: CGPoint(x: 288, y: 1000), radius: 48, startAngle: -0.25, endAngle: 0.25, clockwise: false)
        Self.paper.setFill()
        ring.fill()
        ring.lineWidth = 3
        Self.line.setStroke()
        ring.stroke()
        // Zu- und abführendes Gefäß mit dem Knäuel dazwischen.
        let vessel = UIBezierPath()
        vessel.move(to: p(190, 978))
        let curves: [Curve] = [
            (p(262, 990), p(230, 978), p(246, 984)), (p(284, 980), p(240, 960), p(280, 950)), (p(304, 994), p(296, 956), p(326, 976)),
            (p(292, 1016), p(330, 1004), p(312, 1034)), (p(266, 1008), p(288, 1040), p(252, 1034)), (p(190, 1022), p(246, 1016), p(230, 1022))
        ]
        for curve in curves { vessel.addCurve(to: curve.to, controlPoint1: curve.a, controlPoint2: curve.b) }
        vessel.lineWidth = 7
        vessel.lineJoinStyle = .round
        vessel.stroke()
    }

    private func flowArrow() {
        let arrow = UIBezierPath()
        arrow.move(to: p(800, 1286))
        arrow.addLine(to: p(800, 1326))
        arrow.move(to: p(790, 1314))
        arrow.addLine(to: p(800, 1328))
        arrow.addLine(to: p(810, 1314))
        arrow.lineWidth = 3
        Self.line.setStroke()
        arrow.stroke()
    }

    private func badge(_ number: Int, _ center: CGPoint) {
        let circle = UIBezierPath(arcCenter: center, radius: 17, startAngle: 0, endAngle: 2 * .pi, clockwise: true)
        Self.paper.setFill()
        circle.fill()
        circle.lineWidth = 2
        Self.line.setStroke()
        circle.stroke()
        let label = "\(number)" as NSString
        let attributes: [NSAttributedString.Key: Any] = [.font: font.withSize(23), .foregroundColor: Self.line]
        let size = label.size(withAttributes: attributes)
        label.draw(at: CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2), withAttributes: attributes)
    }

    private func note(in cg: CGContext) {
        cg.saveGState()
        cg.translateBy(x: 584, y: 1164)
        cg.rotate(by: -5 * .pi / 180)
        for (row, line) in figure.note.enumerated() {
            (line as NSString).draw(at: CGPoint(x: 0, y: CGFloat(row) * 42), withAttributes: [.font: hand, .foregroundColor: SamplePage.pen])
        }
        cg.restoreGState()
    }
}
