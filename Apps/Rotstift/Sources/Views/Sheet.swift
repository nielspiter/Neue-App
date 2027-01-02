import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision
import PhotoCore

// Das eigene Heftblatt: Foto mit den Zeichen links auf Höhe ihrer Zeile. Gelb: Hier wartet eine Frage. Durchgestrichen: geklärt.

// MARK: - Zeichen auf dem Blatt

/// Eine Stelle auf dem Foto: welche Aufgabe, welche Seite (0 = erste), wo (Anteil 0…1), welches Urteil.
/// `x` ist die Mitte der Antwort, `xEnd` ihr rechter Rand (fehlt oder ungültig → wie `x`).
struct PhotoMark: Identifiable, Equatable {
    enum Kind: Equatable { case check, half, cross, question }
    let task: Int
    let page: Int
    let x: Double
    let xEnd: Double
    let y: Double
    let kind: Kind
    /// Reihenfolge beim Zeichnen (Reihenfolge des Blatts).
    let order: Int
    /// Wort mitten im Satz: Farbe und Strich reichen nur bis an seine Tinte, damit sie die Nachbarwörter nicht berühren.
    let snug: Bool
    var id: Int { task }

    init(task: Int, page: Int, x: Double, xEnd: Double? = nil, y: Double, kind: Kind, order: Int, snug: Bool = false) {
        self.task = task
        self.page = page
        self.x = x
        self.xEnd = TaskMark.cleanEnd(xEnd, x: x)
        self.y = y
        self.kind = kind
        self.order = order
        self.snug = snug
    }

    /// Stellen aus dem Ergebnis: nur Aufgaben mit gültiger Position auf einer vorhandenen Seite, ohne nicht gewertete.
    static func from(_ tasks: [TaskResult], pageCount: Int) -> [PhotoMark] {
        var result: [PhotoMark] = []
        for (index, task) in tasks.enumerated() {
            guard !task.excluded, let mark = task.mark, mark.isValid, mark.pageIndex < pageCount else { continue }
            let kind = Kind.of(verdict: task.verdict, open: task.needsCheck)
            result.append(PhotoMark(task: index, page: mark.pageIndex, x: mark.x, xEnd: mark.xEnd, y: mark.y, kind: kind, order: result.count))
        }
        return result
    }
}

extension PhotoMark.Kind {
    /// Ein Zeichen je Urteil, gleich am Foto, in der Aufgabenliste und in der Kinderansicht:
    /// offen „?“, richtig Haken, teilweise halbe Scheibe, falsch und ohne Antwort gelbe Scheibe.
    static func of(verdict: Verdict, open: Bool) -> PhotoMark.Kind {
        if open { return .question }
        switch verdict {
        case .correct: return .check
        case .partly: return .half
        case .wrong, .unanswered: return .cross
        }
    }
}

/// Größe und Höhe der Zeichen links neben dem Foto. Jedes Zeichen bleibt auf der Höhe seiner Zeile; stehen die
/// Zeilen enger als das Zeichen hoch ist, werden alle kleiner, zuletzt nur noch Punkte. Keins fällt weg oder überlappt.
enum PhotoMarkLayout {
    struct Placed: Identifiable {
        let mark: PhotoMark
        let y: CGFloat
        var id: Int { mark.id }
    }

    static let small: CGFloat = 20
    /// Darunter ist kein Zeichen mehr lesbar: dann ein Punkt.
    static let dot: CGFloat = 8

    static func size(spacing: CGFloat, wanted: CGFloat) -> CGFloat {
        if spacing >= wanted { return wanted }
        return spacing >= small ? small : dot
    }

    /// Kleinster senkrechter Abstand zweier Zeichen; ohne zweites unendlich.
    static func spacing(_ ys: [CGFloat]) -> CGFloat {
        let sorted = ys.sorted()
        return zip(sorted.dropFirst(), sorted).map { $0 - $1 }.min() ?? .infinity
    }

    /// Höhe jedes Zeichens im gezeigten Ausschnitt; Zeilen außerhalb des Ausschnitts fallen weg (nie an falscher Zeile).
    static func positions(_ marks: [PhotoMark], in area: CGRect, height: CGFloat) -> [Placed] {
        SheetCrop.transform(marks, into: area)
            .sorted { $0.y == $1.y ? $0.order < $1.order : $0.y < $1.y }
            .map { Placed(mark: $0, y: CGFloat($0.y) * height) }
    }
}

/// Fotos und Stellen einer Arbeit, damit jede Aufgabe ihre eigene Heftzeile zeigen kann.
struct SheetSource {
    var images: [UIImage] = []
    var marks: [PhotoMark] = []

    func mark(for task: Int) -> PhotoMark? {
        marks.first { $0.task == task && images.indices.contains($0.page) }
    }

    func marks(onPage page: Int) -> [PhotoMark] { marks.filter { $0.page == page } }
}

/// Was auf dem Blatt durchgestrichen wird: geklärte Fehler. Der Text daneben ist die richtige Lösung; leer = nur der Strich.
@MainActor
enum Solved {
    /// Daneben steht die Lösung nur bei kurzen Rechnungen, die Margino selbst nachrechnen kann.
    static func answer(_ task: TaskResult) -> String {
        AnswerCheck.expected(for: task) != nil && task.correctAnswer.count <= 8 ? task.correctAnswer : ""
    }

    /// Alle geklärten Fehler einer Arbeit; bei freien Texten jede verbesserte Stelle.
    static func marks(_ analysis: CorrectionAnalysis) -> [Int: String] {
        var result: [Int: String] = [:]
        if analysis.isOpenWork {
            for index in (analysis.shownTextReview?.corrections ?? []).indices { result[index] = "" }
        } else {
            for index in ThinkFlow.order(analysis.tasks) { result[index] = answer(analysis.tasks[index]) }
        }
        return result
    }

    /// Gelb wartet auf ein Kind, durchgestrichen ist geklärt: Das entscheidet nur, ob die Fragen schon besprochen sind.
    static func shown(_ analysis: CorrectionAnalysis, understood: Bool) -> [Int: String] {
        understood ? marks(analysis) : [:]
    }
}

// MARK: - Ausschnitt

/// Welcher Teil des Blatts gezeigt wird: Anteil 0…1 von Breite und Höhe der Seite.
/// So füllt die eigene Handschrift das Bild, statt klein unter leeren Zeilen zu stehen.
enum SheetCrop {
    /// Abstand zweier Heftzeilen, wenn er sich nicht messen lässt.
    static let usualGap = 0.057

    /// Mittlerer Abstand benachbarter Antwortzeilen.
    static func rowGap(_ marks: [PhotoMark]) -> Double {
        let ys = marks.map(\.y).sorted()
        let gaps = zip(ys.dropFirst(), ys).map { $0 - $1 }.filter { $0 > 0.012 }.sorted()
        guard !gaps.isEmpty else { return usualGap }
        return min(max(gaps[gaps.count / 2], 0.03), 0.1)
    }

    /// Bildpunkte des Fotos je Punkt auf dem Bildschirm: Stärker wird keine Zeile vergrößert, sonst wirkt sie weicher als
    /// das übrige Blatt.
    static let sharpPixels = 1.5

    /// So viel von der Breite der Seite zeigt eine Zeile mindestens, damit sie scharf bleibt (341 Punkte neben dem Zeichen).
    static func sharpWidth(pixels: Int, points: Double = 341) -> Double {
        guard pixels > 0 else { return 0.35 }
        return min(max(points * sharpPixels / Double(pixels), 0.35), 1)
    }

    /// So breit darf ein Ausschnitt höchstens stehen (in Punkten), damit er scharf bleibt.
    static func sharpPoints(area: CGRect, pixels: Int) -> CGFloat {
        CGFloat(Double(area.width) * Double(pixels) / sharpPixels)
    }

    /// Alle Antworten einer Seite, oben und unten je eine halbe Zeile Luft, rechts `air` Platz neben der längsten.
    /// Ohne Stellen die obere Hälfte der Seite in voller Breite.
    static func area(of marks: [PhotoMark], left: Double = 0, air: Double = 0.035) -> CGRect {
        let from = min(max(left, 0), 0.4)
        guard let top = marks.map(\.y).min(), let bottom = marks.map(\.y).max(), let end = marks.map(\.xEnd).max() else {
            return CGRect(x: from, y: 0, width: 1 - from, height: 0.5)
        }
        let gap = rowGap(marks)
        // Mindesthöhe 0,05 auch ganz unten auf der Seite: dann beginnt der Ausschnitt weiter oben.
        let y0 = min(max(top - gap * 0.58, 0), 0.95)
        let y1 = min(max(bottom + gap * 0.5, y0 + 0.05), 1)
        let width = min(max(end + air, from + 0.4), 1) - from
        return CGRect(x: from, y: y0, width: width, height: y1 - y0)
    }

    /// Platz rechts neben der längsten Antwort, damit die richtige Lösung daneben passt: nur so viel wie nötig, dann ist das
    /// geschaffte Blatt so groß wie möglich.
    static func solvedAir(_ solved: [Int: String]) -> Double {
        let longest = solved.values.map(\.count).max() ?? 0
        return longest == 0 ? 0.035 : 0.05 + 0.03 * Double(longest)
    }

    /// Platz rechts neben einer einzelnen Zeile, in der die richtige Lösung groß dabeisteht.
    static func lineAir(_ answer: String) -> Double { answer.isEmpty ? 0.045 : 0.05 + 0.042 * Double(answer.count) }

    /// Passt die Lösung auf dem Foto noch neben die alte Antwort?
    static func fits(_ answer: String, beside mark: PhotoMark) -> Bool {
        !answer.isEmpty && mark.xEnd > mark.x && mark.xEnd + lineAir(answer) <= 1
    }

    /// Die ersten `count` Zeilen (Beispiel, Bezahlseite, Vorschau in der Mappe).
    static func rows(_ count: Int, of marks: [PhotoMark]) -> [PhotoMark] {
        Array(marks.sorted { $0.y < $1.y }.prefix(max(count, 1)))
    }

    /// Streifen mit genau einer Antwortzeile. Die Breite richtet sich nach `fitting`, damit mehrere Streifen einer Seite
    /// gleich groß geschrieben sind. `air`: rechts so viel Platz wie am Seitenrand, auch neben Marker und Strich.
    static func line(of mark: PhotoMark, among marks: [PhotoMark], left: Double = 0, fitting: [PhotoMark]? = nil,
                     air: Double = 0.045, minWidth: Double = 0.35) -> CGRect {
        let page = marks.filter { $0.page == mark.page }
        let near = page.filter { $0.task != mark.task }.map { abs($0.y - mark.y) }.filter { $0 > 0.012 }.min()
        let height = min(max(near ?? rowGap(page), 0.035), 0.1)
        let from = min(max(left, 0), 0.4)
        let end = (fitting ?? [mark]).filter { $0.page == mark.page }.map(\.xEnd).max() ?? mark.xEnd
        let width = min(max(end + air, from + minWidth), 1) - from
        // Etwas mehr Luft oben als unten: Hohe Ziffern ragen über die Zeile, ihre Spitzen bleiben ganz.
        let y = min(max(mark.y - height * 0.56, 0), 1 - height * 1.06)
        return CGRect(x: from, y: y, width: width, height: height * 1.06)
    }

    /// Linker Rand einer Nahaufnahme: knapp vor der Antwort; was vom „=“ noch hineinragt, deckt `StrayInk` zu.
    private static func closeLeft(_ mark: PhotoMark) -> Double { max(2 * mark.x - mark.xEnd - 0.018, 0) }

    /// So breit muss die Nahaufnahme sein, damit alte Antwort und Lösung nebeneinander hineinpassen.
    static func closeWidth(of mark: PhotoMark, answer: String) -> Double {
        let needed = mark.xEnd + lineAir(answer) - closeLeft(mark)
        return min(max(needed, 0.24), 1)
    }

    /// Nahaufnahme einer Antwort, ohne die Rechnung davor: die Handschrift so groß wie möglich.
    static func closeUp(of mark: PhotoMark, among marks: [PhotoMark], width: Double) -> CGRect {
        let row = line(of: mark, among: marks)
        let x = max(min(closeLeft(mark), 1 - width), 0)
        return CGRect(x: x, y: Double(row.minY), width: width, height: Double(row.height))
    }

    /// Eine geschaffte Rechnung in Handschrift über die ganze Breite: kurz in einer Zeile, sonst wie auf Papier umbrochen, oben
    /// „348 + 275 =“, darunter in derselben Größe die alte Antwort mit der neuen daneben.
    struct Equation: Equatable {
        /// Die Rechnung bis zum „=“; `nil`, wenn alles in einer Zeile steht.
        let sum: CGRect?
        /// Zeile mit der alten Antwort und Platz für die neue.
        let answer: CGRect
    }

    /// `minWidth`: so viel der Seite muss mindestens zu sehen sein, damit die Schrift scharf bleibt.
    static func equation(of mark: PhotoMark, among marks: [PhotoMark], left: Double, answer: String, minWidth: Double) -> Equation {
        let whole = line(of: mark, among: marks, left: left, air: lineAir(answer), minWidth: minWidth)
        // Bis kurz vor die Antwort, das „=“ gehört noch dazu.
        let end = 2 * mark.x - mark.xEnd - 0.004
        let start = min(max(left, 0), 0.4)
        let width = max(end - start, closeWidth(of: mark, answer: answer), minWidth)
        let tooWide = end - width < 0 || closeLeft(mark) + width > 1
        if Double(whole.width) <= 0.5 || tooWide { return Equation(sum: nil, answer: whole) }
        let sum = CGRect(x: end - width, y: Double(whole.minY), width: width, height: Double(whole.height))
        return Equation(sum: sum, answer: closeUp(of: mark, among: marks, width: width))
    }

    /// Stellen in den Ausschnitt umrechnen; was außerhalb liegt, fällt weg.
    static func transform(_ marks: [PhotoMark], into area: CGRect) -> [PhotoMark] {
        guard area.width > 0, area.height > 0 else { return [] }
        return marks.compactMap { mark in
            let y = (mark.y - Double(area.minY)) / Double(area.height)
            guard (0...1).contains(y) else { return nil }
            let x = min(max((mark.x - Double(area.minX)) / Double(area.width), 0), 1)
            let end = min(max((mark.xEnd - Double(area.minX)) / Double(area.width), 0), 1)
            return PhotoMark(task: mark.task, page: mark.page, x: x, xEnd: end, y: y, kind: mark.kind, order: mark.order, snug: mark.snug)
        }
    }

    /// Fläche des Textmarkers (oder des gestrichelten Rahmens) in Anteilen der ganzen Seite: von `2·x − xEnd` bis `xEnd`
    /// mit etwas Luft, eine Zeile hoch. Ohne bekannten rechten Rand keine; richtige Antworten nie.
    static func marker(for mark: PhotoMark, among marks: [PhotoMark]) -> CGRect? {
        guard mark.kind != .check, mark.xEnd > mark.x else { return nil }
        // Schmal genug, dass weder das „=“ davor noch das nächste Wort berührt wird.
        let air = mark.snug ? 0.002 : 0.005
        let from = max(2 * mark.x - mark.xEnd - air, 0)
        let to = min(mark.xEnd + air, 1)
        let row = min(0.0547, rowGap(marks.filter { $0.page == mark.page }) * 0.96)
        let height = mark.snug ? row * 0.8 : row
        return CGRect(x: from, y: mark.y - height / 2, width: to - from, height: height)
    }
}

// MARK: - Bild aufbereiten (nur für die Anzeige)

/// Entpackte Heftfotos im Arbeitsspeicher, damit Listen beim Rollen nicht jedes Mal das JPEG öffnen. Für die Anzeige wird das
/// Papier aufgehellt; das gespeicherte und das gesendete Foto bleiben unverändert, der Vergleich zeigt das Original.
/// Beim Löschen einer Arbeit wird der Zwischenspeicher geleert.
enum SheetImages {
    private final class Box { let images: [UIImage]; init(_ images: [UIImage]) { self.images = images } }
    private final class Sheet { let image: UIImage; init(_ image: UIImage) { self.image = image } }

    private static let cache: NSCache<NSString, Box> = {
        let cache = NSCache<NSString, Box>()
        cache.countLimit = 24
        return cache
    }()
    private static let brightCache: NSCache<UIImage, Sheet> = {
        let cache = NSCache<UIImage, Sheet>()
        cache.countLimit = 24
        return cache
    }()
    private static let nightCache: NSCache<UIImage, Sheet> = {
        let cache = NSCache<UIImage, Sheet>()
        cache.countLimit = 24
        return cache
    }()
    private static let blockCache: NSCache<UIImage, NSValue> = {
        let cache = NSCache<UIImage, NSValue>()
        cache.countLimit = 24
        return cache
    }()
    private static let edgeCache: NSCache<UIImage, NSNumber> = {
        let cache = NSCache<UIImage, NSNumber>()
        cache.countLimit = 48
        return cache
    }()
    private static let writtenCache: NSCache<UIImage, NSValue> = {
        let cache = NSCache<UIImage, NSValue>()
        cache.countLimit = 24
        return cache
    }()
    /// Im Foto gefundene Fehlerwörter eines freien Textes, damit die Mappe nicht bei jedem Rollen neu liest.
    private final class Words { let marks: [PhotoMark]; init(_ marks: [PhotoMark]) { self.marks = marks } }
    private static let wordCache: NSCache<NSString, Words> = {
        let cache = NSCache<NSString, Words>()
        cache.countLimit = 48
        return cache
    }()
    private static let context = CIContext()
    /// Ohne Farbverwaltung: `NightPaper` rechnet mit den Farbwerten, wie sie auf dem Bildschirm stehen.
    private static let plainContext = CIContext(options: [.workingColorSpace: NSNull()])

    /// Alle Seiten einer Arbeit (oder nur die Vorschau bei älteren), in der Auflösung, in der sie gespeichert sind.
    static func all(of correction: Correction) -> [UIImage] {
        load(correction, name: "all", side: 2560, firstOnly: false)
    }

    /// Erste Seite für Listen, groß genug, dass auch ein Ausschnitt daraus scharf ist.
    static func cover(of correction: Correction) -> UIImage? {
        load(correction, name: "cover", side: 1600, firstOnly: true).first
    }

    static func clear() {
        cache.removeAllObjects()
        brightCache.removeAllObjects()
        nightCache.removeAllObjects()
        edgeCache.removeAllObjects()
        blockCache.removeAllObjects()
        writtenCache.removeAllObjects()
        StrayInk.clear()
        wordCache.removeAllObjects()
    }

    static func words(of id: UUID) -> [PhotoMark]? { wordCache.object(forKey: id.uuidString as NSString)?.marks }

    static func keep(words marks: [PhotoMark], of id: UUID) {
        wordCache.setObject(Words(marks), forKey: id.uuidString as NSString)
    }

    /// Aufgehelltes Papier ohne Schatten; gelingt es nicht, das Foto wie es ist.
    static func bright(_ image: UIImage) -> UIImage {
        if let hit = brightCache.object(forKey: image) { return hit.image }
        let result = enhanced(image) ?? image
        brightCache.setObject(Sheet(result), forKey: image)
        return result
    }

    /// Für den Dunkelmodus: Papier in der Farbe der Seite, Handschrift hell. Gelingt es nicht, das aufgehellte Foto.
    static func night(_ image: UIImage) -> UIImage {
        if let hit = nightCache.object(forKey: image) { return hit.image }
        let paper = bright(image)
        let result = darkened(paper) ?? paper
        nightCache.setObject(Sheet(result), forKey: image)
        return result
    }

    private static func darkened(_ image: UIImage) -> UIImage? {
        guard let source = image.cgImage else { return nil }
        func vector(_ values: [Double], _ last: CGFloat) -> CIVector {
            CIVector(x: CGFloat(values[0]), y: CGFloat(values[1]), z: CGFloat(values[2]), w: last)
        }
        let matrix = CIFilter.colorMatrix()
        matrix.inputImage = CIImage(cgImage: source)
        matrix.rVector = vector(NightPaper.row(0), 0)
        matrix.gVector = vector(NightPaper.row(1), 0)
        matrix.bVector = vector(NightPaper.row(2), 0)
        matrix.aVector = CIVector(x: 0, y: 0, z: 0, w: 1)
        matrix.biasVector = vector((0..<3).map(NightPaper.bias), 0)
        let clamp = CIFilter.colorClamp()
        clamp.inputImage = matrix.outputImage
        clamp.minComponents = vector(NightPaper.ground, 0)
        clamp.maxComponents = CIVector(x: 0.97, y: 0.97, z: 0.97, w: 1)
        guard let output = clamp.outputImage else { return nil }
        let frame = CGRect(x: 0, y: 0, width: source.width, height: source.height)
        guard let drawn = plainContext.createCGImage(output, from: frame) else { return nil }
        return UIImage(cgImage: drawn, scale: image.scale, orientation: image.imageOrientation)
    }

    /// Linke Kante der Handschrift als Anteil der Breite, 1,5 % Luft davor; 0, wenn keine klare Kante da ist.
    static func leftEdge(_ image: UIImage, marks: [PhotoMark]) -> Double {
        guard !marks.isEmpty else { return 0 }
        if let hit = edgeCache.object(forKey: image) { return hit.doubleValue }
        let area = SheetCrop.area(of: marks)
        let found = InkEdge.left(of: image, from: Double(area.minY), to: Double(area.maxY)) ?? 0
        // Nie in eine Antwort hineinschneiden.
        let first = marks.map { 2 * $0.x - $0.xEnd }.min() ?? 0
        let edge = max(min(found, first) - 0.015, 0)
        edgeCache.setObject(NSNumber(value: edge), forKey: image)
        return edge
    }

    /// Freier Text ohne Stellen: nur der beschriebene Teil der Seite; ist keiner zu finden, die obere Hälfte.
    static func textArea(_ image: UIImage) -> CGRect {
        if let hit = blockCache.object(forKey: image) { return hit.cgRectValue }
        let found = InkEdge.block(of: image) ?? CGRect(x: 0, y: 0, width: 1, height: 0.5)
        blockCache.setObject(NSValue(cgRect: found), forKey: image)
        return found
    }

    /// Wo die Seite beschrieben ist, links und rechts bis an die Tinte: Reicht ein Satz weiter als die markierte Antwort, zählt er mit.
    static func written(_ image: UIImage, marks: [PhotoMark]) -> CGRect {
        if let hit = writtenCache.object(forKey: image) { return hit.cgRectValue }
        let area: CGRect = marks.isEmpty ? textArea(image) : SheetCrop.area(of: marks)
        let top: Double = Double(area.minY)
        let bottom: Double = Double(area.maxY)
        var start: Double = Double(area.minX)
        if !marks.isEmpty {
            start = leftEdge(image, marks: marks)
        } else if let ink = InkEdge.left(of: image, from: top, to: bottom) {
            start = max(ink - 0.015, 0)
        }
        let answers: Double = marks.map(\.xEnd).max() ?? 0
        let ink: Double = InkEdge.right(of: image, from: top, to: bottom) ?? (marks.isEmpty ? 1 : answers)
        let end: Double = min(max(ink, answers) + 0.02, 1)
        let found = CGRect(x: start, y: top, width: max(end - start, 0.1), height: bottom - top)
        writtenCache.setObject(NSValue(cgRect: found), forKey: image)
        return found
    }

    /// Ganzes Blatt: etwas mehr Papier links, wie auf einem echten Foto; einzelne Zeilen beginnen direkt an der Schrift.
    static func sheetLeft(_ image: UIImage, marks: [PhotoMark]) -> Double { max(leftEdge(image, marks: marks) - 0.025, 0) }

    private static func enhanced(_ image: UIImage) -> UIImage? {
        guard let source = image.cgImage else { return nil }
        let filter = CIFilter.documentEnhancer()
        filter.inputImage = CIImage(cgImage: source)
        filter.amount = 1
        guard let output = filter.outputImage else { return nil }
        let frame = CGRect(x: 0, y: 0, width: source.width, height: source.height)
        guard let drawn = context.createCGImage(output, from: frame) else { return nil }
        return UIImage(cgImage: drawn, scale: image.scale, orientation: image.imageOrientation)
    }

    private static func load(_ correction: Correction, name: String, side: CGFloat, firstOnly: Bool) -> [UIImage] {
        let key = "\(correction.id.uuidString)-\(name)" as NSString
        if let hit = cache.object(forKey: key) { return hit.images }
        let pages = firstOnly ? Array(correction.sheetPages.prefix(1)) : correction.sheetPages
        let images = pages.compactMap { ImagePrep.downsampled(data: $0, maxSide: side) }
        if !images.isEmpty { cache.setObject(Box(images), forKey: key) }
        return images
    }
}

/// Umrechnung der Farben für den Dunkelmodus: hell und dunkel getauscht, der Farbton (Tintenblau) bleibt, und das Papierweiß
/// fällt genau auf die Farbe der Seite, damit das Foto keine graue Karte mehr ist.
enum NightPaper {
    /// Farbe der Seite im Dunkeln (`Color.ground`, #0B0B0F).
    static let ground: [Double] = [11.0 / 255, 11.0 / 255, 15.0 / 255]
    static let gain = 1.25
    /// So viel Grau im Papier gilt noch als weiß.
    static let cut = 0.1
    private static let luma: [Double] = [0.299, 0.587, 0.114]

    /// Neuer Wert eines Kanals = `gain` · (1 − 2 · Helligkeit + Kanal) − `cut` + Seite.
    static func row(_ channel: Int) -> [Double] {
        (0..<3).map { gain * (($0 == channel ? 1 : 0) - 2 * luma[$0]) }
    }

    static func bias(_ channel: Int) -> Double { gain - cut + ground[channel] }

    static func value(_ color: [Double], channel: Int) -> Double {
        let sum = zip(row(channel), color).reduce(bias(channel)) { $0 + $1.0 * $1.1 }
        return min(max(sum, ground[channel]), 0.97)
    }
}

/// Sucht auf dem Gerät, wo links die Schrift beginnt: verkleinert auf 240 Punkte Breite, dunkle Punkte je Spalte gezählt.
enum InkEdge {
    static let width = 240

    static func left(of image: UIImage, from top: Double, to bottom: Double) -> Double? {
        guard let small = gray(image) else { return nil }
        let height = small.count / width
        let first = min(max(Int(top * Double(height)), 0), height - 1)
        let last = min(max(Int(bottom * Double(height)), first + 1), height)
        return column(pixels: small, rows: first..<last).map { Double($0) / Double(width) }
    }

    /// Rechtes Ende der Schrift; ganz am Seitenrand liegen oft Schatten oder der Tisch.
    static func right(of image: UIImage, from top: Double, to bottom: Double) -> Double? {
        guard let small = gray(image) else { return nil }
        let height = small.count / width
        let first = min(max(Int(top * Double(height)), 0), height - 1)
        let last = min(max(Int(bottom * Double(height)), first + 1), height)
        return lastColumn(pixels: small, rows: first..<last).map { Double($0 + 1) / Double(width) }
    }

    /// Der beschriebene Teil der Seite mit etwas Luft; `nil`, wenn kaum etwas geschrieben ist.
    static func block(of image: UIImage) -> CGRect? {
        gray(image).flatMap { block(pixels: $0) }
    }

    /// Zeilen mit mindestens vier dunklen Punkten sind beschrieben; die Randlinie (ein Punkt je Zeile) zählt nicht.
    static func block(pixels: [UInt8]) -> CGRect? {
        let height = pixels.count / width
        guard height > 10 else { return nil }
        let sorted = pixels.sorted()
        let limit = Double(sorted[Int(Double(sorted.count - 1) * 0.8)]) * 0.78
        // Ganz am Seitenrand liegen oft Schatten oder der Tisch.
        let columns = (width / 50)..<(width - width / 50)
        let written = (height / 50..<(height - height / 50)).filter { y in
            let dark = columns.filter { Double(pixels[y * width + $0]) < limit }.count
            return dark >= 4 && dark < width * 6 / 10
        }
        guard written.count >= 3, let top = written.first, let bottom = written.last else { return nil }
        let y0 = max(Double(top) / Double(height) - 0.018, 0)
        let y1 = min(max(Double(bottom) / Double(height) + 0.022, y0 + 0.12), 1)
        return CGRect(x: 0.045, y: y0, width: 0.955, height: y1 - y0)
    }

    /// Graues Bild, verkleinert auf `width` Punkte Breite (sonst 240).
    static func gray(_ image: UIImage, width: Int = InkEdge.width) -> [UInt8]? {
        guard let source = image.cgImage, source.width > 0, image.imageOrientation == .up else { return nil }
        let height = max(1, width * source.height / source.width)
        var pixels = [UInt8](repeating: 255, count: width * height)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : nil
    }

    /// Letzte Spalte mit mindestens zwei deutlich dunkleren Punkten als das Papier.
    static func lastColumn(pixels: [UInt8], rows: Range<Int>) -> Int? {
        let slice = pixels[(rows.lowerBound * width)..<(rows.upperBound * width)].sorted()
        guard !slice.isEmpty else { return nil }
        let paper = Double(slice[Int(Double(slice.count - 1) * 0.9)])
        for x in stride(from: width - width / 50 - 1, through: 0, by: -1) {
            let dark = rows.filter { Double(pixels[$0 * width + x]) < paper * 0.72 }.count
            if dark >= 2 { return x }
        }
        return nil
    }

    /// Erste Spalte mit mindestens zwei deutlich dunkleren Punkten als das Papier.
    static func column(pixels: [UInt8], rows: Range<Int>) -> Int? {
        let slice = pixels[(rows.lowerBound * width)..<(rows.upperBound * width)].sorted()
        guard !slice.isEmpty else { return nil }
        let paper = Double(slice[Int(Double(slice.count - 1) * 0.9)])
        for x in 0..<width {
            let dark = rows.filter { Double(pixels[$0 * width + x]) < paper * 0.72 }.count
            if dark >= 2 { return x }
        }
        return nil
    }
}

/// Reste von Nachbarzeichen in einer ausgeschnittenen Zeile (der Fuß einer Klammer von oben, das halbe „=“ links). Sie werden
/// nur in der Anzeige mit Papier zugedeckt; die eigene Schrift der Zeile bleibt unberührt.
enum StrayInk {
    /// Zusammenhängende dunkle Punkte.
    struct Blob: Equatable {
        var minX: Int
        var maxX: Int
        var minY: Int
        var maxY: Int
        var points: [Int]
    }

    private final class Cover { let image: UIImage?; init(_ image: UIImage?) { self.image = image } }
    private final class Covers { var byArea: [String: Cover] = [:] }
    private static let cache: NSCache<UIImage, Covers> = {
        let cache = NSCache<UIImage, Covers>()
        cache.countLimit = 24
        return cache
    }()

    static func clear() { cache.removeAllObjects() }

    /// Maske für den Ausschnitt `area`; `nil`, wenn nichts Fremdes hineinragt. `answerLeft`: linker Rand der Antwort (Anteil der
    /// Seite), wenn die Rechnung davor nicht mit ins Bild gehört.
    static func cover(_ image: UIImage, area: CGRect, answerLeft: Double?) -> UIImage? {
        let key = "\(area.minX)-\(area.minY)-\(area.width)-\(area.height)-\(answerLeft ?? -1)"
        let known = cache.object(forKey: image) ?? Covers()
        if let hit = known.byArea[key] { return hit.image }
        let made = make(image, area: area, answerLeft: answerLeft)
        known.byArea[key] = Cover(made)
        cache.setObject(known, forKey: image)
        return made
    }

    private static func make(_ image: UIImage, area: CGRect, answerLeft: Double?) -> UIImage? {
        guard let source = image.cgImage, image.imageOrientation == .up, area.width > 0 else { return nil }
        let full = CGSize(width: source.width, height: source.height)
        let cut = CGRect(x: area.minX * full.width, y: area.minY * full.height,
                         width: area.width * full.width, height: area.height * full.height).integral
        guard let part = source.cropping(to: cut), part.width > 10, part.height > 10 else { return nil }
        let width = min(part.width, 600)
        let height = max(width * part.height / part.width, 1)
        var pixels = [UInt8](repeating: 255, count: width * height)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(part, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        let left = answerLeft.map { Int(($0 - Double(area.minX)) / Double(area.width) * Double(width)) }
        guard let covered = mask(pixels: pixels, width: width, height: height, answerLeft: left) else { return nil }
        return picture(covered, width: width, height: height)
    }

    /// Wo Papier über die Reste kommt, mit drei Punkten Rand für den weichen Saum; `nil` ohne Reste.
    static func mask(pixels: [UInt8], width: Int, height: Int, answerLeft: Int?) -> [Bool]? {
        guard !pixels.isEmpty, pixels.count == width * height else { return nil }
        let paper = Double(pixels.sorted()[Int(Double(pixels.count - 1) * 0.9)])
        let dark = pixels.map { Double($0) < paper * 0.78 }
        let foreign = blobs(dark, width: width, height: height).filter {
            isStray($0, height: height, answerLeft: answerLeft)
        }
        guard !foreign.isEmpty else { return nil }
        var own = dark
        for blob in foreign { for point in blob.points { own[point] = false } }
        var result = [Bool](repeating: false, count: pixels.count)
        for blob in foreign {
            for point in blob.points {
                let x = point % width
                let y = point / width
                for row in max(y - 3, 0)...min(y + 3, height - 1) {
                    for column in max(x - 3, 0)...min(x + 3, width - 1) where !own[row * width + column] {
                        result[row * width + column] = true
                    }
                }
            }
        }
        return result
    }

    /// Fremd ist, was von oben oder unten nur ein kurzes Stück hereinragt, und links Angeschnittenes, das vor der Antwort endet.
    static func isStray(_ blob: Blob, height: Int, answerLeft: Int?) -> Bool {
        if blob.minY <= 1 && Double(blob.maxY) < Double(height) * 0.3 { return true }
        if blob.maxY >= height - 2 && Double(blob.minY) > Double(height) * 0.72 { return true }
        guard let answerLeft else { return false }
        return blob.minX <= 1 && blob.maxX <= answerLeft
    }

    static func blobs(_ dark: [Bool], width: Int, height: Int) -> [Blob] {
        var seen = [Bool](repeating: false, count: dark.count)
        var result: [Blob] = []
        for start in dark.indices where dark[start] && !seen[start] {
            seen[start] = true
            var points = [start]
            var next = 0
            var blob = Blob(minX: start % width, maxX: start % width, minY: start / width, maxY: start / width, points: [])
            while next < points.count {
                let x = points[next] % width
                let y = points[next] / width
                next += 1
                blob.minX = min(blob.minX, x)
                blob.maxX = max(blob.maxX, x)
                blob.minY = min(blob.minY, y)
                blob.maxY = max(blob.maxY, y)
                for row in max(y - 1, 0)...min(y + 1, height - 1) {
                    for column in max(x - 1, 0)...min(x + 1, width - 1) {
                        let point = row * width + column
                        if dark[point] && !seen[point] {
                            seen[point] = true
                            points.append(point)
                        }
                    }
                }
            }
            blob.points = points
            result.append(blob)
        }
        return result
    }

    private static func picture(_ mask: [Bool], width: Int, height: Int) -> UIImage? {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        for index in mask.indices where mask[index] {
            for channel in 0..<4 { bytes[index * 4 + channel] = 255 }
        }
        let made: CGImage? = bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            return context?.makeImage()
        }
        return made.map { UIImage(cgImage: $0) }
    }
}

// MARK: - Foto mit Randzeichen

/// Eine Frage ist geklärt, in fünf Augenblicken: noch gelb, Gelb weggewischt, alte Antwort durchgestrichen, richtige Lösung
/// steht da, zuletzt der Haken. Ruhezustand ist `checked`.
enum SolveStep: Int, CaseIterable, Comparable {
    case before, wiped, struck, answered, checked

    static func < (lhs: SolveStep, rhs: SolveStep) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Was nach `before` kommt, mit der Wartezeit davor in Millisekunden.
    static let timeline: [(step: SolveStep, wait: Int)] = [(.wiped, 300), (.struck, 220), (.answered, 200), (.checked, 150)]
}

/// Ausschnitt einer Heftseite: Zeichen links auf Höhe ihrer Zeile, Fehlerstellen gelb hinterlegt,
/// offene Stellen gestrichelt umrahmt. Im Dunkeln hat das Papier die Farbe der Seite und die Handschrift ist hell.
struct SheetPage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let marks: [PhotoMark]
    let area: CGRect
    /// Zeichen am Rand, wenn es weniger sind als Stellen (freie Texte: eins je Zeile); leer = eins je Stelle.
    var signMarks: [PhotoMark]?
    var signSize: CGFloat = 26
    var showsSigns = true
    /// Einzelne Zeile: Reste der Nachbarzeilen oben und unten ganz abdecken, links weich beginnen.
    var fades = false
    /// Nahaufnahme: linker Rand der Antwort (Anteil der Seite); Reste der Rechnung davor werden abgedeckt.
    var answerLeft: Double?
    /// Geklärt: frühere Antwort durchgestrichen, richtige Lösung daneben, Zeichen Haken. Leere Lösung = nur der Strich.
    var solved: [Int: String] = [:]
    /// Wie weit der Abschluss schon gezeichnet ist (nur mit `solved`).
    var solveStep = SolveStep.checked
    /// Das Papier reicht links ohne weichen Anfang bis zum Bildschirmrand.
    var bleeds = false
    /// Schriftgröße der Lösung als Anteil der Zeilenhöhe.
    var answerScale: CGFloat = 0.7
    var animated = false
    /// Tippen auf eine Zeile mit Zeichen (mindestens 44 hoch): Index der Aufgabe.
    var onMarkTap: ((Int) -> Void)?
    @State private var drawn = false

    /// Höhe des Fotos je Punkt Breite.
    static func ratio(area: CGRect, imageSize: CGSize) -> CGFloat {
        guard imageSize.width > 0, area.width > 0 else { return 0.6 }
        return min(max((area.height * imageSize.height) / (area.width * imageSize.width), 0.05), 1.7)
    }

    private var ready: Bool { drawn || !animated || ScreenshotSupport.isShotScan }

    var body: some View {
        SheetFrame(ratio: SheetPage.ratio(area: area, imageSize: image.size), leading: Raster.margin) {
            GeometryReader { geo in layers(geo.size) }
        }
        .onAppear { drawn = true }
    }

    private func layers(_ size: CGSize) -> some View {
        let photo = CGSize(width: max(size.width - Raster.margin, 1), height: size.height)
        return ZStack(alignment: .topLeading) {
            paper(photo).offset(x: Raster.margin)
            if showsSigns { signs(size) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    // MARK: Foto

    private func paper(_ size: CGSize) -> some View {
        let page = CGSize(width: size.width / max(area.width, 0.01),
                          height: size.height / max(area.height, 0.01))
        return ZStack(alignment: .topLeading) {
            SheetPicture(image: image, area: area, page: page)
            if fades, let cover = StrayInk.cover(image, area: area, answerLeft: answerLeft) {
                Image(uiImage: cover).renderingMode(.template).resizable()
                    .foregroundStyle(Color.ground)
                    .frame(width: size.width, height: size.height)
            }
            fade
            ForEach(shownMarks) { mark in marker(mark, page: page, size: size) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .compositingGroup()
        .clipped()
    }

    private var shownMarks: [PhotoMark] {
        marks.filter { $0.y >= Double(area.minY) && $0.y <= Double(area.maxY) }
    }

    /// Keine harte Fotokante: Das Blatt läuft weich in die Seite aus.
    private var fade: some View {
        let clear = Color.ground.opacity(0)
        let solid: CGFloat = fades ? 3 : 0
        let soft: CGFloat = fades ? 4 : 12
        return ZStack(alignment: .leading) {
            VStack(spacing: 0) {
                Color.ground.frame(height: solid)
                LinearGradient(colors: [Color.ground, clear], startPoint: .top, endPoint: .bottom).frame(height: min(soft, 5))
                Spacer(minLength: 0)
                LinearGradient(colors: [clear, Color.ground], startPoint: .top, endPoint: .bottom).frame(height: soft)
                Color.ground.frame(height: solid)
            }
            if !bleeds {
                LinearGradient(colors: [Color.ground, clear], startPoint: .leading, endPoint: .trailing).frame(width: fades ? 10 : 6)
            }
        }
    }

    @ViewBuilder private func marker(_ mark: PhotoMark, page: CGSize, size: CGSize) -> some View {
        if let part = SheetCrop.marker(for: mark, among: marks) {
            let rect = CGRect(x: (part.minX - area.minX) * page.width, y: (part.minY - area.minY) * page.height,
                              width: part.width * page.width, height: part.height * page.height)
            if let answer = solved[mark.task] {
                if solveStep < .struck {
                    MarkerPatch(image: image, area: area, page: page, size: size, rect: rect,
                                radius: min(rect.height * 0.14, 8), drawn: solveStep < .wiped)
                        .animation(.easeIn(duration: 0.3), value: solveStep)
                }
                StrikeLine(rect: rect, drawn: solveStep >= .struck)
                    .animation(.easeOut(duration: 0.28), value: solveStep)
                SolvedAnswer(text: answer, rect: rect, scale: answerScale)
                    .opacity(solveStep >= .answered ? 1 : 0)
                    .animation(.easeOut(duration: 0.25), value: solveStep)
            } else if mark.kind == .question {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 1.6, dash: [4, 3.4]))
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else {
                MarkerPatch(image: image, area: area, page: page, size: size, rect: rect,
                            radius: min(rect.height * 0.14, 8), drawn: ready || reduceMotion, visible: ready)
                    .animation(.easeOut(duration: 0.25).delay(0.06 * Double(marks.count)), value: ready)
            }
        }
    }

    // MARK: Zeichen

    private func signs(_ size: CGSize) -> some View {
        let placed = PhotoMarkLayout.positions(signMarks ?? marks, in: area, height: size.height)
        let spacing = PhotoMarkLayout.spacing(placed.map(\.y))
        let glyph = PhotoMarkLayout.size(spacing: spacing, wanted: signSize)
        let row = min(max(spacing, 44), 64)
        return ForEach(placed) { item in
            signGroup(item.mark, glyph: glyph)
                .position(x: Raster.margin / 2, y: item.y)
            if let onMarkTap {
                Button { Haptics.tick(); onMarkTap(item.mark.task) } label: {
                    Color.clear.frame(width: size.width, height: row).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: size.width / 2, y: item.y)
                .accessibilityHidden(true)
            }
        }
    }

    /// Mehrere Fehler in einer Zeile (freie Texte): je Fehler ein Zeichen, so stimmt ihre Zahl mit der im Text überein.
    static func signCount(_ mark: PhotoMark, among marks: [PhotoMark]) -> Int {
        max(marks.filter { $0.y >= mark.y && $0.y - mark.y < WordFinder.sameLine }.count, 1)
    }

    /// Nebeneinander nur so groß, dass alle in den Rand passen.
    static func groupSize(count: Int, wanted: CGFloat) -> CGFloat {
        let room = (Raster.margin - 6) / CGFloat(max(count, 1)) - 2
        return min(wanted, room)
    }

    private func signGroup(_ mark: PhotoMark, glyph: CGFloat) -> some View {
        let count = signMarks == nil ? 1 : SheetPage.signCount(mark, among: marks)
        let size = SheetPage.groupSize(count: count, wanted: glyph)
        return HStack(spacing: 2) {
            ForEach(0..<count, id: \.self) { _ in sign(mark, glyph: size) }
        }
    }

    private func sign(_ mark: PhotoMark, glyph: CGFloat) -> some View {
        MarginGlyph(sign: solved[mark.task] == nil ? MarginSign(mark.kind) : .right, size: glyph)
            .opacity(ready ? 1 : 0)
            .animation(.easeOut(duration: 0.18).delay(reduceMotion ? 0 : 0.06 * Double(mark.order)), value: ready)
            .opacity(solved.isEmpty || solveStep == .checked ? 1 : 0)
            .animation(.easeOut(duration: 0.2).delay(solveStep == .checked ? 0.12 * Double(mark.order) : 0), value: solveStep)
            .accessibilityHidden(true)
    }
}

/// Strich durch eine Antwort, die falsch war und geklärt ist: von Hand leicht schräg, bei langen Stellen flacher.
struct StrikeLine: View {
    let rect: CGRect
    var drawn = true
    /// Kleine Vorschau: Der Strich ist so fein, dass die Schrift darunter lesbar bleibt.
    var fine = false

    var body: some View {
        Capsule().fill(Color.ink.opacity(fine ? 0.55 : 1))
            // Etwas kürzer als die Stelle, damit er „=“ und Nachbarwort nie berührt.
            .frame(width: max(rect.width * 0.94, 1), height: fine ? 0.8 : max(rect.height * 0.046, 1.4))
            .scaleEffect(x: drawn ? 1 : 0, anchor: .leading)
            .rotationEffect(.radians(-Double(atan2(rect.height * 0.2, max(rect.width, 1)))))
            .offset(x: rect.minX + rect.width * 0.03, y: rect.midY)
    }
}

/// Die richtige Lösung, gedruckt neben der durchgestrichenen; ohne Text nichts.
struct SolvedAnswer: View {
    let text: String
    let rect: CGRect
    var scale: CGFloat = 0.7

    var body: some View {
        if !text.isEmpty {
            Text(text)
                .font(.system(size: rect.height * scale, weight: scale > 0.8 ? .bold : .semibold))
                .foregroundStyle(Color.ink)
                .fixedSize()
                .frame(height: rect.height)
                .offset(x: rect.maxX + rect.height * 0.12, y: rect.minY)
        }
    }
}

/// Das Papier im gezeigten Ausschnitt: hell aufgehellt, im Dunkeln in der Farbe der Seite.
struct SheetPicture: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let area: CGRect
    let page: CGSize
    /// Auch im Dunkeln das helle Papier (unter dem Textmarker).
    var alwaysBright = false

    var body: some View {
        Image(uiImage: scheme == .dark && !alwaysBright ? SheetImages.night(image) : SheetImages.bright(image))
            .resizable()
            .frame(width: page.width, height: page.height)
            .offset(x: -area.minX * page.width, y: -area.minY * page.height)
    }
}

/// Textmarker über einer Stelle. Im Dunkeln liegt darunter das helle Papier: So bleibt die Schrift im Gelb dunkel und lesbar.
struct MarkerPatch: View {
    @Environment(\.colorScheme) private var scheme
    let image: UIImage
    let area: CGRect
    let page: CGSize
    /// Größe des gezeigten Ausschnitts.
    let size: CGSize
    let rect: CGRect
    let radius: CGFloat
    var drawn = true
    var visible = true

    var body: some View {
        if scheme == .dark {
            ZStack(alignment: .topLeading) {
                SheetPicture(image: image, area: area, page: page, alwaysBright: true)
                Rectangle().fill(Color.marker).frame(width: size.width, height: size.height).blendMode(.multiply)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .compositingGroup()
            .mask(alignment: .topLeading) { patch(Color.black) }
        } else {
            patch(Color.marker).blendMode(.multiply)
        }
    }

    private func patch(_ color: Color) -> some View {
        MarkerStroke(radius: radius)
            .fill(color)
            .frame(width: rect.width, height: rect.height)
            .scaleEffect(x: drawn ? 1 : 0, anchor: .leading)
            .opacity(visible ? 1 : 0)
            .offset(x: rect.minX, y: rect.minY)
    }
}

/// Strich eines Textmarkers: Die Keilspitze macht schräge Enden, die Kanten sind nicht ganz gerade.
private struct MarkerStroke: Shape {
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let lean = min(rect.height * 0.05, 3)
        let wave = rect.height * 0.03
        let points = [
            CGPoint(x: rect.minX + lean, y: rect.minY + wave),
            CGPoint(x: rect.minX + rect.width * 0.6, y: rect.minY),
            CGPoint(x: rect.maxX + lean, y: rect.minY + wave),
            CGPoint(x: rect.maxX - lean, y: rect.maxY),
            CGPoint(x: rect.minX + rect.width * 0.4, y: rect.maxY - wave),
            CGPoint(x: rect.minX - lean, y: rect.maxY)
        ]
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        for index in points.indices {
            let next = index + 1 < points.count ? points[index + 1] : CGPoint(x: rect.minX, y: rect.midY)
            path.addArc(tangent1End: points[index], tangent2End: next, radius: radius)
        }
        path.closeSubpath()
        return path
    }
}

/// Nimmt die volle Breite; die Höhe folgt aus der Breite des Fotos.
private struct SheetFrame: Layout {
    let ratio: CGFloat
    let leading: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : 393 } ?? 393
        return CGSize(width: width, height: max(width - leading, 1) * ratio)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
        }
    }
}

/// Die eigene Heftzeile zu einer Aufgabe, aus dem Foto geschnitten.
struct SheetLine: View {
    let source: SheetSource
    let mark: PhotoMark
    /// Stellen, die auf derselben Seite gleich groß gezeigt werden sollen; leer = diese Zeile so groß wie möglich.
    var fitting: [PhotoMark]?
    /// Geklärt: alte Antwort durchgestrichen, ohne Zeichen.
    var solved = false
    /// Die richtige Lösung groß daneben; leer = sie steht unter der Zeile.
    var answer = ""
    var solveStep = SolveStep.checked

    var body: some View {
        if source.images.indices.contains(mark.page) {
            let image = source.images[mark.page]
            let marks = source.marks(onPage: mark.page)
            let left = SheetImages.leftEdge(image, marks: marks)
            SheetPage(image: image, marks: [mark],
                      area: SheetCrop.line(of: mark, among: marks, left: left, fitting: fitting,
                                           air: SheetCrop.lineAir(solved ? answer : ""),
                                           minWidth: SheetCrop.sharpWidth(pixels: image.pixelWidth)),
                      showsSigns: !solved, fades: true, solved: solved ? [mark.task: answer] : [:], solveStep: solveStep,
                      answerScale: 0.92)
        }
    }
}

/// Geschafft: die ganze Rechnung in der eigenen Handschrift, groß und bis an beide Ränder. Die alte Antwort ist durchgestrichen,
/// die richtige steht daneben („613“ → „623“). Wörter und Sätze: die ganze Heftzeile, die richtige Fassung darunter.
struct SolvedLines: View {
    let source: SheetSource
    let marks: [PhotoMark]
    var sums: [SolvedSum] = []
    /// Lösung je Aufgabe, wie sie auf dem Blatt danebenstehen kann; leer = nur der Strich.
    var answers: [Int: String] = [:]
    /// Strich und Lösung sind gezeichnet; davor steht nur die alte Antwort da.
    var drawn = true
    let onTap: () -> Void

    /// Geklärte Stellen in der Reihenfolge des Blatts; `nil`, wenn eine auf dem Foto nicht zu finden ist oder es mehr als
    /// drei sind. Dann ist das ganze Blatt die bessere Übersicht.
    static func marks(_ source: SheetSource, solved: [Int: String]) -> [PhotoMark]? {
        guard (1...3).contains(solved.count) else { return nil }
        let found = solved.keys.sorted().compactMap { source.mark(for: $0) }
        return found.count == solved.count ? found : nil
    }

    private var step: SolveStep { drawn ? .checked : .wiped }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 22) {
                ForEach(marks) { mark in row(mark) }
            }
            .padding(.top, 16)
            .padding(.bottom, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("source.open"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap() }
    }

    private var spoken: String {
        let lines = sums.map(\.spoken)
        return lines.isEmpty ? T("source.open") : lines.joined(separator: ", ")
    }

    private func sum(_ mark: PhotoMark) -> SolvedSum? { sums.first { $0.id == mark.task } }

    /// Lösung neben der Handschrift: nur bei einer Rechnung und wenn auf dem Foto Platz ist; sonst leer.
    private func beside(_ mark: PhotoMark) -> String {
        guard let sum = sum(mark), !sum.sum.isEmpty else { return "" }
        let answer = answers[mark.task] ?? ""
        return SheetCrop.fits(answer, beside: mark) ? answer : ""
    }

    @ViewBuilder private func row(_ mark: PhotoMark) -> some View {
        let answer = beside(mark)
        if answer.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                SheetLine(source: source, mark: mark, fitting: marks, solved: true, solveStep: step)
                if let sum = sum(mark) {
                    Text(sum.spoken.keepingSums).sized(22, .semibold).foregroundStyle(Color.ink)
                        .multilineTextAlignment(.leading).wraps()
                        .padding(.horizontal, Raster.side)
                }
            }
        } else {
            equation(mark, answer: answer)
        }
    }

    @ViewBuilder private func equation(_ mark: PhotoMark, answer: String) -> some View {
        if source.images.indices.contains(mark.page) {
            let image = source.images[mark.page]
            let marks = source.marks(onPage: mark.page)
            // Scharf auch auf dem breitesten iPhone (440 Punkte).
            let parts = SheetCrop.equation(of: mark, among: marks, left: SheetImages.leftEdge(image, marks: marks), answer: answer,
                                           minWidth: SheetCrop.sharpWidth(pixels: image.pixelWidth, points: 440))
            VStack(spacing: 0) {
                if let sum = parts.sum {
                    SheetPage(image: image, marks: [], area: sum, showsSigns: false, fades: true, bleeds: true)
                }
                SheetPage(image: image, marks: [mark], area: parts.answer, showsSigns: false, fades: true,
                          answerLeft: parts.sum == nil ? nil : 2 * mark.x - mark.xEnd,
                          solved: [mark.task: answer], solveStep: step, bleeds: true, answerScale: 0.92)
            }
            // Umbrochen endet die erste Zeile mit dem „=“: Es hält Abstand zum Bildschirmrand, das Papier läuft dort weich aus.
            .overlay(alignment: .trailing) {
                if parts.sum != nil {
                    LinearGradient(colors: [Color.ground.opacity(0), Color.ground], startPoint: .leading, endPoint: .trailing)
                        .frame(width: 4)
                }
            }
            .padding(.trailing, parts.sum == nil ? 0 : Raster.side)
            // Ohne Zeichen am Rand: Das Papier reicht von Rand zu Rand.
            .padding(.leading, -Raster.margin)
        }
    }
}

/// Alle Seiten einer Arbeit zum Wischen; Tippen auf eine Zeile springt zur Aufgabe, sonst öffnet sich das ganze Blatt.
struct SheetPhotoStrip: View {
    let source: SheetSource
    var signSize: CGFloat = 26
    var air: Double = 0.035
    var solved: [Int: String] = [:]
    var animated = false
    /// Freier Text: Die Fehlerwörter werden auf dem Gerät im Foto gesucht und gelb hinterlegt.
    var review: TextReview?
    var onMarkTap: ((Int) -> Void)?
    let onTap: () -> Void
    @State private var found: [Int: [PhotoMark]] = [:]
    @State private var width: CGFloat = 393
    /// Angezeigte Seite (0 = erste); Ausschnitt und Höhe gelten je Seite.
    @State private var selection = 0

    private func area(_ index: Int) -> CGRect { SheetPhotoStrip.area(source, page: index, air: air, solved: solved) }

    /// Ausschnitt einer Seite: nur ihre eigenen Stellen zählen.
    static func area(_ source: SheetSource, page index: Int, air: Double = 0.035, solved: [Int: String] = [:]) -> CGRect {
        let marks = source.marks(onPage: index)
        if marks.isEmpty { return SheetImages.textArea(source.images[index]) }
        return SheetCrop.area(of: marks, left: SheetImages.sheetLeft(source.images[index], marks: marks), air: max(air, SheetCrop.solvedAir(solved)))
    }

    /// Höhe der gewählten Seite (der Wischer braucht eine feste Höhe).
    private var pagerHeight: CGFloat {
        SheetPhotoStrip.pageHeight(source, page: selection, width: width, air: air, solved: solved)
    }

    static func pageHeight(_ source: SheetSource, page: Int, width: CGFloat, air: Double = 0.035, solved: [Int: String] = [:]) -> CGFloat {
        guard source.images.indices.contains(page) else { return 300 }
        return (width - Raster.margin) * SheetPage.ratio(area: area(source, page: page, air: air, solved: solved), imageSize: source.images[page].size)
    }

    var body: some View {
        Group {
            if source.images.count > 1 {
                VStack(alignment: .leading, spacing: 8) {
                    TabView(selection: $selection) {
                        ForEach(source.images.indices, id: \.self) { index in
                            VStack(spacing: 0) { page(index); Spacer(minLength: 0) }.tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(height: pagerHeight)
                    .animation(.easeInOut(duration: 0.2), value: selection)
                    Text(T("source.page", selection + 1, source.images.count))
                        .sized(13).foregroundStyle(Color.subtleText).monospacedDigit()
                        .padding(.leading, 68)
                }
            } else if !source.images.isEmpty {
                page(0)
            }
        }
        .frame(maxWidth: .infinity)
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width = geo.size.width }
                    .onChange(of: geo.size.width) { _, newWidth in width = newWidth }
            }
        }
        .onChange(of: source.images.count) { _, count in
            if selection >= count { selection = 0 }
        }
        .task(id: source.images.count) {
            guard let review, source.marks.isEmpty else { return }
            for (index, image) in source.images.enumerated() where found[index] == nil {
                let marks = await WordFinder.marks(in: image, review: review, page: index)
                guard !Task.isCancelled else { return }
                found[index] = marks
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("source.open"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap() }
    }

    private func page(_ index: Int) -> some View {
        let words = found[index] ?? []
        return SheetPage(image: source.images[index], marks: words.isEmpty ? source.marks(onPage: index) : words, area: area(index),
                         signMarks: words.isEmpty ? nil : WordFinder.onePerLine(words), signSize: signSize,
                         solved: solved, animated: animated, onMarkTap: review == nil ? onMarkTap : nil)
    }
}

// MARK: - Fehlerwörter im Foto (freie Texte)

/// Findet die Fehlerwörter eines freien Textes auf dem Foto, mit der Texterkennung des iPhones und ohne Netz. Markiert wird nur,
/// was eindeutig ist: Kommt ein Wort in der Zeile mehrmals vor oder wird es nicht erkannt, bleibt das Foto dort ohne Farbe.
enum WordFinder {
    /// Näher beieinander gehören Stellen zur selben Zeile.
    static let sameLine = 0.022

    /// Eine erkannte Zeile; `box` liefert die Lage eines Teils (Anteil 0…1, Ursprung oben links).
    struct Line {
        let text: String
        let box: (Range<String.Index>) -> CGRect?
    }

    static func marks(in image: UIImage, review: TextReview, page: Int) async -> [PhotoMark] {
        guard let source = image.cgImage, image.imageOrientation == .up else { return [] }
        return await withCheckedContinuation { (continuation: CheckedContinuation<[PhotoMark], Never>) in
            DispatchQueue.global(qos: .userInitiated).async {
                let found = marks(lines: read(source), review: review, page: page)
                continuation.resume(returning: snapped(found, in: image))
            }
        }
    }

    private static func read(_ image: CGImage) -> [Line] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Sonst würde „freinds“ still zu „friends“ und die Stelle wäre nicht zu finden.
        request.usesLanguageCorrection = false
        request.automaticallyDetectsLanguage = true
        try? VNImageRequestHandler(cgImage: image).perform([request])
        let sorted = (request.results ?? []).sorted { $0.boundingBox.midY > $1.boundingBox.midY }
        return sorted.compactMap { observation -> Line? in
            guard let best = observation.topCandidates(1).first else { return nil }
            return Line(text: best.string) { range in
                guard let part = try? best.boundingBox(for: range) else { return nil }
                let box = part.boundingBox
                return CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
            }
        }
    }

    static func marks(lines: [Line], review: TextReview, page: Int) -> [PhotoMark] {
        let text = review.originalText
        var rows: [Range<String.Index>] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .byLines) { line, range, _, _ in
            if let line, !line.trimmingCharacters(in: .whitespaces).isEmpty { rows.append(range) }
        }
        var result: [PhotoMark] = []
        for (index, item) in review.markedRanges().enumerated() {
            // Gleich viele Zeilen gelesen wie geschrieben: nur in der richtigen Zeile suchen, sonst überall.
            let row = rows.firstIndex { $0.contains(item.range.lowerBound) }
            let searched: [Line]
            if lines.count == rows.count, let row { searched = [lines[row]] } else { searched = lines }
            let hits: [(line: Line, range: Range<String.Index>)] = searched.flatMap { line in
                wholeWords(item.correction.original, in: line.text).map { (line: line, range: $0) }
            }
            guard hits.count == 1, let hit = hits.first, let box = hit.line.box(hit.range), box.width > 0 else { continue }
            // Höhe der ganzen Zeile: So liegen mehrere Fehler einer Zeile auf einer Linie.
            let whole = hit.line.box(hit.line.text.startIndex..<hit.line.text.endIndex) ?? box
            result.append(PhotoMark(task: index, page: page, x: Double(box.midX), xEnd: Double(box.maxX), y: Double(whole.midY),
                                    kind: .cross, order: result.count))
        }
        return result
    }

    /// Die Texterkennung trifft Wortgrenzen nur ungefähr. Hier rücken beide Ränder an die Tinte des Worts, gemessen an den Lücken
    /// daneben auf dem Foto selbst.
    static func snapped(_ marks: [PhotoMark], in image: UIImage) -> [PhotoMark] {
        guard !marks.isEmpty, let pixels = InkEdge.gray(image, width: snapWidth) else { return marks }
        let height = pixels.count / snapWidth
        return marks.map { mark in
            // Nur die Mitte der Zeile: Unterlängen der Nachbarn und die Linien des Hefts zählen nicht.
            let top = max(Int((mark.y - 0.011) * Double(height)), 0)
            let bottom = min(Int((mark.y + 0.011) * Double(height)), height)
            guard bottom - top > 4 else { return mark }
            let slice = pixels[(top * snapWidth)..<(bottom * snapWidth)].sorted()
            let paper = Double(slice[Int(Double(slice.count - 1) * 0.9)])
            let limit = paper * 0.72
            var ink = [Bool](repeating: false, count: snapWidth)
            for row in top..<bottom {
                for x in 0..<snapWidth where Double(pixels[row * snapWidth + x]) < limit { ink[x] = true }
            }
            let word = edges(from: 2 * mark.x - mark.xEnd, to: mark.xEnd, ink: ink)
            guard word.to > word.from else { return mark }
            return PhotoMark(task: mark.task, page: mark.page, x: (word.from + word.to) / 2, xEnd: word.to, y: mark.y,
                             kind: mark.kind, order: mark.order, snug: true)
        }
    }

    private static let snapWidth = 960

    /// Beide Ränder eines Worts, an der breitesten Lücke in ihrer Nähe ausgerichtet; ohne Lücke bleiben sie, wo sie waren.
    /// `ink`: je Spalte, ob dort Tinte ist. Ein Rand, der schon in der Lücke liegt, rückt höchstens bis zu ihrer Mitte.
    static func edges(from: Double, to: Double, ink: [Bool]) -> (from: Double, to: Double) {
        let count = Double(ink.count)
        guard count > 0 else { return (from: from, to: to) }
        let reach = 0.012 * count
        var gaps: [(start: Double, end: Double)] = []
        var start: Int?
        for x in 0...ink.count {
            let isInk = x == ink.count || ink[x]
            if !isInk {
                if start == nil { start = x }
            } else if let first = start {
                if Double(x - first) >= 0.004 * count { gaps.append((start: Double(first), end: Double(x))) }
                start = nil
            }
        }
        func gap(near edge: Double) -> (start: Double, end: Double)? {
            func seen(_ gap: (start: Double, end: Double)) -> Double { min(gap.end, edge + reach) - max(gap.start, edge - reach) }
            return gaps.filter { seen($0) > 0 }.max { seen($0) < seen($1) }
        }
        var left = from * count
        var right = to * count
        if let hit = gap(near: left) {
            let middle = (hit.start + hit.end) / 2
            let inside = left >= hit.start && left <= hit.end
            left = inside ? max(left, middle) : hit.end
        }
        if let hit = gap(near: right) {
            let middle = (hit.start + hit.end) / 2
            let inside = right >= hit.start && right <= hit.end
            right = inside ? min(right, middle) : hit.start
        }
        return (from: left / count, to: right / count)
    }

    /// Alle Fundstellen als ganzes Wort („go“ nicht in „good“).
    static func wholeWords(_ word: String, in text: String) -> [Range<String.Index>] {
        var result: [Range<String.Index>] = []
        var from = text.startIndex
        while !word.isEmpty, from < text.endIndex, let range = text.range(of: word, range: from..<text.endIndex) {
            let before = range.lowerBound > text.startIndex ? text[text.index(before: range.lowerBound)] : " "
            let after = range.upperBound < text.endIndex ? text[range.upperBound] : " "
            if !before.isLetter && !after.isLetter { result.append(range) }
            from = text.index(after: range.lowerBound)
        }
        return result
    }

    /// Mehrere Fehler in einer Zeile teilen sich ein Zeichen am Rand.
    static func onePerLine(_ marks: [PhotoMark]) -> [PhotoMark] {
        marks.sorted { $0.y < $1.y }.reduce(into: []) { result, mark in
            if let last = result.last, mark.y - last.y < sameLine { return }
            result.append(mark)
        }
    }
}

extension UIImage {
    /// Breite in Bildpunkten.
    var pixelWidth: Int { cgImage?.width ?? Int(size.width * scale) }
}

// MARK: - Vorschau in der Mappe

/// Kleines Bild der eigenen Arbeit: Das Blatt füllt den Rahmen ganz, seine Kanten sind nie zu sehen. Offene Fragen sind gelb,
/// geklärte Fehler durchgestrichen. Bei freien Texten sucht das iPhone die Fehlerwörter im Foto.
struct SheetThumb: View {
    let correction: Correction
    let size: CGSize
    /// Fehler sind geklärt: durchgestrichen statt gelb.
    var isSolved = false
    @State private var words: [PhotoMark] = []

    /// Zwei nebeneinander: halbe Seite ohne Ränder und Abstand (393 breit: 170 × 115).
    static func small(screen: CGFloat) -> CGSize {
        let width = max((min(screen, 440) - 2 * Raster.side - 13) / 2, 100)
        return CGSize(width: width, height: width * 115 / 170)
    }
    static let large = CGSize(width: 206, height: 186)

    /// Ausschnitt: bis zu sechs ganze Zeilen; ist die Schrift breiter, wird sie kleiner statt abgeschnitten.
    static func area(marks: [PhotoMark], left: Double, air: Double = 0.035) -> CGRect {
        guard !marks.isEmpty else { return CGRect(x: 0.045, y: 0.13, width: 0.95, height: 0.3) }
        let all = SheetCrop.area(of: marks, left: left, air: air)
        let part = SheetCrop.area(of: SheetCrop.rows(6, of: marks), left: left, air: air)
        // Luft über der ersten und unter der letzten Zeile, damit die Schrift nicht am Rahmen klebt.
        let space = CGFloat(SheetCrop.rowGap(marks) * 0.4)
        let top = max(part.minY - space, 0)
        let bottom = min(part.maxY + space, 1)
        return CGRect(x: all.minX, y: top, width: all.width, height: bottom - top)
    }

    /// Derselbe Ausschnitt, erweitert auf das Seitenverhältnis des Rahmens: mehr Papier rechts und unten, oben nur wenig.
    static func filled(_ area: CGRect, imageSize: CGSize, size: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0, area.width > 0, area.height > 0 else { return area }
        // Höhe des Rahmens je Breite, umgerechnet in Anteile der Seite.
        let ratio = size.height / size.width * imageSize.width / imageSize.height
        var width = min(max(area.width, area.height / ratio), 1)
        var height = width * ratio
        if height > 1 {
            height = 1
            width = min(1 / ratio, 1)
        }
        let y = area.height > height ? area.minY : area.minY - min((height - area.height) / 2, 0.03)
        return CGRect(x: min(area.minX, 1 - width), y: min(max(y, 0), 1 - height), width: width, height: height)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 14, style: .continuous) }

    var body: some View {
        Group {
            if let image = SheetImages.cover(of: correction) {
                let own = PhotoMark.from(correction.analysis?.tasks ?? [], pageCount: 1)
                content(image, marks: own.isEmpty ? words : own, left: SheetImages.sheetLeft(image, marks: own), known: own)
                    .task(id: correction.id) { if own.isEmpty { await findWords() } }
            } else {
                Color.surface.frame(width: size.width, height: size.height)
                    .overlay { Image(systemName: "doc.text").font(.system(size: 28)).foregroundStyle(Color.subtleText) }
            }
        }
        .clipShape(shape)
        .overlay { shape.strokeBorder(Color.hairline, lineWidth: 1) }
        .shadow(color: Color.black.opacity(0.07), radius: 10, y: 3)
        .accessibilityHidden(true)
    }

    @MainActor private func findWords() async {
        if let known = SheetImages.words(of: correction.id) {
            words = known
            return
        }
        guard let review = correction.analysis?.shownTextReview, let sheet = SheetImages.all(of: correction).first else { return }
        let found = await WordFinder.marks(in: sheet, review: review, page: 0)
        guard !Task.isCancelled else { return }
        SheetImages.keep(words: found, of: correction.id)
        words = found
    }

    private var solvedTasks: Set<Int> {
        guard isSolved, let analysis = correction.analysis else { return [] }
        return Set(Solved.marks(analysis).keys)
    }

    /// `known`: Stellen aus dem Ergebnis; nur sie bestimmen den Ausschnitt, gefundene Wörter verschieben ihn nicht nachträglich.
    /// Geklärtes ist nur durchgestrichen, in jedem Fach: Die Lösung verrät die Mappe nicht.
    private func content(_ image: UIImage, marks: [PhotoMark], left: Double, known: [PhotoMark]) -> some View {
        let solved = solvedTasks
        let rows = SheetThumb.area(marks: known, left: left)
        let area = SheetThumb.filled(rows, imageSize: image.size, size: size)
        let page = CGSize(width: size.width / area.width, height: size.height / area.height)
        let shown = marks.filter { $0.y >= Double(area.minY) && $0.y <= Double(area.maxY) }
        return ZStack(alignment: .topLeading) {
            SheetPicture(image: image, area: area, page: page)
            ForEach(shown) { mark in marker(mark, among: marks, image: image, area: area, page: page, isSolved: solved.contains(mark.task)) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .compositingGroup()
        .clipped()
    }

    @ViewBuilder private func marker(_ mark: PhotoMark, among marks: [PhotoMark], image: UIImage, area: CGRect, page: CGSize,
                                     isSolved: Bool) -> some View {
        if let part = SheetCrop.marker(for: mark, among: marks) {
            let rect = CGRect(x: (part.minX - area.minX) * page.width, y: (part.minY - area.minY) * page.height,
                              width: part.width * page.width, height: part.height * page.height)
            if isSolved {
                StrikeLine(rect: rect, fine: true)
            } else if mark.kind == .question {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else {
                MarkerPatch(image: image, area: area, page: page, size: size, rect: rect, radius: 3)
            }
        }
    }
}

// MARK: - Beispiel

/// Mitgeliefertes Beispielblatt (künstliche Heftseite, Herkunft in BEISPIELFOTOS.md), immer als „Beispiel“ gekennzeichnet.
@MainActor
enum ExampleWork {
    static let image: UIImage? = Bundle.main.url(forResource: "demo-reihe", withExtension: "jpg")
        .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    /// Die Auswertung zu genau diesem Blatt.
    static var analysis: CorrectionAnalysis? { ScreenshotSupport.load("DemoReihe") }
    /// Auf dem Beispiel ist alles sicher gelesen: Es erklärt nur Gelb und Haken.
    static let marks: [PhotoMark] = {
        guard var analysis = analysis else { return [] }
        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: false) }
        return PhotoMark.from(analysis.tasks, pageCount: 1)
    }()
    /// Bild der Begrüßung: ein eigenes Blatt in Bleistift, zwei Fehler gelb.
    static let welcome: UIImage? = Bundle.main.url(forResource: "einstieg", withExtension: "jpg")
        .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    /// Beispielblatt mit erfundenem Namen im Kopf, für die Vorschau des Schwärzens.
    static let named: UIImage? = Bundle.main.url(forResource: "demo-name", withExtension: "jpg")
        .flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
}

/// Die ersten Zeilen eines Blatts mit ihren Zeichen.
struct SheetRows: View {
    let image: UIImage
    let marks: [PhotoMark]
    let count: Int
    /// Nur die Zeile dieser Aufgabe; ist sie auf dem Foto nicht zu finden, die ersten Zeilen.
    var only: Int?

    var body: some View {
        let one = marks.first { $0.task == only }
        let left = SheetImages.leftEdge(image, marks: marks)
        Group {
            if let one {
                SheetPage(image: image, marks: [one],
                          area: SheetCrop.line(of: one, among: marks, left: left, minWidth: SheetCrop.sharpWidth(pixels: image.pixelWidth)),
                          fades: true)
            } else {
                let rows = SheetCrop.rows(count, of: marks)
                SheetPage(image: image, marks: rows,
                          area: SheetCrop.area(of: rows, left: SheetImages.sheetLeft(image, marks: marks)))
            }
        }
        .allowsHitTesting(false)
    }
}

struct ExampleSheet: View {
    var count = 3
    var only: Int?

    var body: some View {
        if let image = ExampleWork.image {
            SheetRows(image: image, marks: ExampleWork.marks, count: count, only: only)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("example.a11y"))
        }
    }
}

/// Beispielblatt mit der Denkfrage: Die leere Startseite zeigt damit ein echtes Ergebnis.
struct ExampleWithNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleSheet()
            // Hier lernt man das eine Zeichen: Gelb und was es heißt.
            MarginRow(.again, vertical: 14, signOffset: -2) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("example.sign")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    Text(T("example.think")).sized(27, .semibold).foregroundStyle(Color.ink).wraps()
                }
            }
        }
    }
}

/// Wie ein Blatt vor dem Senden aussieht: Kopf eines Beispielblatts in derselben Handschrift, Name und Klasse schwarz abgedeckt.
/// Als Beispiel beschriftet, auf jedem Balken steht, was darunter war: Sonst sähen die Balken wie ein Fehler aus.
struct RedactedHead: View {
    static let area = CGRect(x: 0.078, y: 0.16, width: 0.7, height: 0.24)
    /// Zeile mit dem Namen, Zeile mit der Klasse (Anteil der Seite). Die Schrift reicht auf dem Blatt von 0,1793 bis 0,2180 und
    /// von 0,2344 bis 0,2738; die Balken gehen auf jeder Seite darüber hinaus, damit nichts herausschaut, dazwischen bleibt Papier.
    static let bars = [CGRect(x: 0.0935, y: 0.1752, width: 0.392, height: 0.047),
                       CGRect(x: 0.0935, y: 0.2302, width: 0.238, height: 0.0478)]
    /// Aufschrift je Balken, in derselben Reihenfolge.
    static let barKeys = ["redact.name", "redact.class"]

    var body: some View {
        if let image = ExampleWork.named {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("redact.example")).sized(15).foregroundStyle(Color.subtleText).wraps()
                SheetFrame(ratio: SheetPage.ratio(area: RedactedHead.area, imageSize: image.size), leading: 0) {
                    GeometryReader { geo in sheet(image, size: geo.size) }
                }
                .clipShape(card)
                .overlay { card.strokeBorder(Color.hairline, lineWidth: 1) }
            }
            .padding(.horizontal, Raster.side)
            .padding(.bottom, 8)
            .accessibilityElement(children: .combine)
        }
    }

    private var card: RoundedRectangle { RoundedRectangle(cornerRadius: 12, style: .continuous) }

    private func sheet(_ image: UIImage, size: CGSize) -> some View {
        let area = RedactedHead.area
        let page = CGSize(width: size.width / area.width, height: size.height / area.height)
        return ZStack(alignment: .topLeading) {
            // Auch im Dunkeln das helle Blatt: Nur dort sind die Balken wirklich schwarz.
            SheetPicture(image: image, area: area, page: page, alwaysBright: true)
            ForEach(RedactedHead.bars.indices, id: \.self) { index in
                let bar = RedactedHead.bars[index]
                let height: CGFloat = bar.height * page.height
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Color.onMarker)
                    .overlay(alignment: .leading) {
                        // Gehört zum Bild und wächst mit dem Balken; vorgelesen wird der Satz darüber.
                        Text(T(RedactedHead.barKeys[index]))
                            .font(.system(size: height * 0.5, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .padding(.horizontal, height * 0.3)
                    }
                    .frame(width: bar.width * page.width, height: height)
                    .offset(x: (bar.minX - area.minX) * page.width, y: (bar.minY - area.minY) * page.height)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Bild der Zustimmung: das geschwärzte Beispielblatt. Der Kern legt 24 Punkte Rand darum; Blatt und Bildunterschrift beginnen
/// genau dort, bündig mit dem Titel.
struct ConsentHero: View {
    var body: some View {
        RedactedHead()
            .environment(\.plainMargin, true)
            .padding(.horizontal, -Raster.side)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bild der Begrüßung: ein Heftblatt mit gelb markierten Fehlern über die ganze Breite, darunter klein, was gratis ist und dass vor
/// dem Senden gefragt wird. Der Kern legt 24 Punkte Rand um das Bild.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image = ExampleWork.welcome {
                Image(uiImage: image).resizable().scaledToFit()
                    .mask {
                        // Keine harte Fotokante mitten auf der Seite.
                        LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.05),
                                               .init(color: .black, location: 0.93), .init(color: .clear, location: 1)],
                                       startPoint: .top, endPoint: .bottom)
                    }
                    .accessibilityLabel(T("example.a11y"))
            }
            MarginRow(vertical: 10) {
                Text(T("q.welcome.b3")).sized(13).foregroundStyle(Color.subtleText).wraps()
                    .padding(.horizontal, 4) // bündig mit Titel und Knopf (24)
            }
        }
        .padding(.bottom, 12)
        .padding(.horizontal, -24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
