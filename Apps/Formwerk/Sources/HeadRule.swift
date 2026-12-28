import CoreGraphics
import Foundation

/// Körperpunkte einer Person, wie Vision sie auf dem iPhone findet. Lage in Anteilen des Bildes, Ursprung oben links.
struct BodyMarks: Equatable {
    enum Joint: CaseIterable {
        case nose, leftEye, rightEye, leftEar, rightEar, neck, leftShoulder, rightShoulder, leftWrist, rightWrist, leftAnkle, rightAnkle
    }

    struct Mark: Equatable {
        var x: Double
        var y: Double
        /// 0 bis 1, wie sicher Vision ist.
        var confidence: Double
    }

    var marks: [Joint: Mark] = [:]
}

/// Welches der Fotos es ist, in der Reihenfolge der Aufnahme.
enum PhotoSide: Int, CaseIterable {
    case front, side, back

    var title: String {
        switch self {
        case .front: return T("photo.front")
        case .side: return T("photo.side")
        case .back: return T("photo.back")
        }
    }
}

/// Warum ein Foto nicht zur Auswertung geht.
enum HeadProblem: String, CaseIterable {
    /// Mehr als eine Person oder ein weiteres Gesicht, auch auf einem Poster.
    case several
    /// Kopf, Beine oder Füße sind nicht im Bild.
    case cropped
    /// iPhone im Spiegel oder eine Hand vor dem Gesicht.
    case hidden
    /// Bild liegt quer oder die Person liegt.
    case turned
    /// Das Bild steht richtig, aber der Kopf ist weit neben dem Hals (vorgeschoben, geneigt).
    case leaning
    /// Zu wenige sichere Punkte am Kopf.
    case unsure

    var text: String {
        switch self {
        case .several: return T("face.several")
        case .cropped: return T("face.cropped")
        case .hidden: return T("face.hidden")
        case .turned: return T("face.turned")
        case .leaning: return T("face.leaning")
        case .unsure: return T("face.unsure")
        }
    }

    /// Rat, der zum Foto passt: Von hinten hilft nicht mehr Licht, sondern ein freier Nacken.
    func advice(for side: PhotoSide) -> String {
        guard self == .unsure else { return text }
        switch side {
        case .front: return text
        case .side: return T("face.unsure.side")
        case .back: return T("face.unsure.back")
        }
    }
}

/// Entscheidet, ob der Kopf sicher und mit Rand verdeckt werden kann. Grundlage sind Körperpunkte und Gesicht, nie ein fester Anteil
/// der Bildhöhe: Bei angeschnittenen Fotos läge der falsch. Im Zweifel wird nichts gesendet.
enum HeadRule {
    enum Result: Equatable {
        /// Fläche über dem ganzen Kopf in Anteilen des Bildes.
        case covered(CGRect)
        case refused(HeadProblem)
    }

    /// Ab hier gilt ein Punkt am Kopf, am Hals oder an der Schulter als sicher.
    static let sure = 0.5
    /// Ab hier gilt ein Punkt als vorhanden (Hände, Füße).
    static let present = 0.3
    /// Der Kopf misst nie weniger als dieser Teil der Körperhöhe (Augen bis Halsansatz), auch wenn ein Punkt zu nah liegt.
    static let leastHead = 0.09

    /// - Parameters:
    ///   - faces: gefundene Gesichter in Anteilen des Bildes.
    ///   - people: Zahl der Personen, die Vision unabhängig von den Punkten findet.
    ///   - outline: Körperlinie; reicht sie über die Fläche hinaus (Haare, Mütze), wächst die Fläche mit.
    ///   - aspect: Breite durch Höhe des Fotos.
    ///   - side: Nur beim Foto von hinten darf der Hinterkopf ohne Ohren verdeckt werden.
    static func check(faces: [CGRect], bodies: [BodyMarks], people: Int, outline: BodyOutline?, aspect: Double, side: PhotoSide = .front) -> Result {
        if faces.count > 1 || bodies.count > 1 || people > 1 { return .refused(.several) }
        guard let body = bodies.first, let outline, aspect > 0 else { return .refused(.unsure) }

        // Gerechnet wird in Bildhöhen, damit waagerecht und senkrecht dasselbe Maß gilt.
        func point(_ joint: BodyMarks.Joint, _ least: Double) -> CGPoint? {
            guard let mark = body.marks[joint], mark.confidence >= least else { return nil }
            return CGPoint(x: mark.x * aspect, y: mark.y)
        }
        let left = point(.leftShoulder, sure), right = point(.rightShoulder, sure)
        let head: [CGPoint] = [.nose, .leftEye, .rightEye, .leftEar, .rightEar].compactMap { point($0, sure) }
        let isWhole = (point(.leftAnkle, present) != nil || point(.rightAnkle, present) != nil) && outline.top > 0.004 && outline.bottom < 0.996
        if side == .back, faces.isEmpty, head.count < 2 {
            // Offene Haare verdecken die Ohren. Dann kommt alles über dem Hals unter die Fläche, über die ganze Breite des Bildes.
            let seesFace = [.nose, .leftEye, .rightEye].contains { point($0, present) != nil }
            guard !seesFace, let neck = point(.neck, sure), let left, let right, left.x < right.x else { return .refused(.unsure) }
            guard isWhole else { return .refused(.cropped) }
            return aboveNeck(neck, shoulders: (left, right), outline: outline)
        }
        guard let neck = point(.neck, sure), left != nil || right != nil, head.count >= 2 || (head.count == 1 && faces.count == 1) else {
            return .refused(.unsure)
        }
        let center = CGPoint(x: head.map(\.x).reduce(0, +) / CGFloat(head.count), y: head.map(\.y).reduce(0, +) / CGFloat(head.count))
        let up: CGFloat = neck.y - center.y
        guard up > 0.01, abs(center.x - neck.x) <= up else { return .refused(.turned) }
        guard abs(center.x - neck.x) <= up * 0.6 else { return .refused(aspect < 1 ? .leaning : .turned) }

        // Ganz im Bild: Die Linie berührt oben und unten keinen Rand, und mindestens ein Fuß ist zu sehen.
        guard isWhole else { return .refused(.cropped) }

        // Maß für den Kopf: Abstand der Augen zum Halsansatz. Bei gesenktem Kopf hält die Schulterbreite dagegen, bei einem zu hoch
        // geschätzten Hals (von der Seite) die Körperhöhe, denn der Mensch ist hier ganz im Bild.
        let reach = distance(center, neck)
        let width = left.flatMap { a in right.map { b in distance(a, b) } } ?? 0
        let unit = max(reach, width * 0.55, CGFloat(outline.bodyHeight * leastHead))

        for wrist in [point(.leftWrist, present), point(.rightWrist, present)].compactMap({ $0 }) where distance(wrist, center) < unit * 1.3 {
            return .refused(.hidden)
        }
        // Von vorn, breit zur Kamera und trotzdem kein Gesicht: Es ist verdeckt. Von hinten steht die linke Schulter links im Bild.
        if faces.isEmpty, let left, let right, left.x - right.x > unit * 0.8 { return .refused(.hidden) }

        var area = CGRect(x: center.x - unit * 0.95, y: center.y - unit * 1.5, width: unit * 1.9, height: unit * 2.3)
        // Vom Scheitel der Linie bis zum Kinn: Ein Kopf misst rund 13 % der Körperhöhe, verdeckt wird mit Rand.
        let crown = CGFloat(outline.top), chin = CGFloat(outline.top + outline.bodyHeight * 0.155)
        area = area.union(CGRect(x: area.minX, y: crown, width: area.width, height: chin - crown))
        if let face = faces.first {
            let box = CGRect(x: face.minX * CGFloat(aspect), y: face.minY, width: face.width * CGFloat(aspect), height: face.height)
            // Ein Gesicht, das nicht zu diesem Körper gehört, ist eine weitere Person oder ein Bild an der Wand.
            guard area.contains(CGPoint(x: box.midX, y: box.midY)) else { return .refused(.several) }
            area = area.union(CGRect(x: box.minX - box.width * 0.4, y: box.minY - box.height * 0.7, width: box.width * 1.8, height: box.height * 2))
        }
        // Volles Haar, Dutt, Mütze: Was die Linie rund um den Kopf zeigt, kommt mit unter die Fläche.
        let margin = unit * 0.12
        let hair = outline.points.filter { $0.y < center.y + unit * 0.4 }
        if let first = hair.map(\.x).min(), let last = hair.map(\.x).max() {
            let top = CGFloat(outline.top)
            area = area.union(CGRect(x: first - margin, y: top - margin, width: last - first + 2 * margin, height: center.y - top + margin))
        }
        let shown = CGRect(x: area.minX / CGFloat(aspect), y: area.minY, width: area.width / CGFloat(aspect), height: area.height)
            .intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !shown.isNull, shown.width > 0, shown.height > 0 else { return .refused(.unsure) }
        return .covered(shown)
    }

    /// Fläche vom oberen Bildrand bis zum Hals, so breit wie das Bild. Nur wenn der Mensch aufrecht steht: Der Hals liegt dann etwa ein
    /// Sechstel der Körperhöhe unter dem Scheitel, und die Schultern liegen auf seiner Höhe.
    private static func aboveNeck(_ neck: CGPoint, shoulders: (CGPoint, CGPoint), outline: BodyOutline) -> Result {
        let height = CGFloat(outline.bodyHeight), top = CGFloat(outline.top)
        let depth: CGFloat = (neck.y - top) / height
        guard depth > 0.1, depth < 0.3 else { return .refused(.turned) }
        for shoulder in [shoulders.0, shoulders.1] where abs(shoulder.y - neck.y) > height * 0.08 { return .refused(.turned) }
        let bottom = max(neck.y, top + height * 0.17)
        return .covered(CGRect(x: 0, y: 0, width: 1, height: min(bottom, 1)))
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let x = a.x - b.x, y = a.y - b.y
        return (x * x + y * y).squareRoot()
    }
}
