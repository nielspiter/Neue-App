import SwiftUI
import UIKit
import Vision

/// Wo das Gesicht im Foto liegt (Anteile 0 bis 1, Ursprung oben links).
struct FaceSpot: Equatable {
    /// Unterster Punkt des Kinns.
    var chin: CGPoint
    /// Höhe des Gesichts (Augenbrauen bis Kinn).
    var height: CGFloat
}

/// Sucht das Gesicht mit Apples Vision, nur auf dem iPhone. Es wird nichts gespeichert und niemand erkannt,
/// nur die Lage des Kinns gebraucht.
enum FaceFinder {
    static func find(in image: UIImage) async -> FaceSpot? {
        // Auf die Lage „oben“ zeichnen, damit Vision und Anzeige dasselbe Bild sehen.
        guard let cgImage = ImageTools.upright(image, maxSide: 1000).cgImage else { return nil }
        return await Task.detached(priority: .userInitiated) { spot(in: cgImage) }.value
    }

    private static func spot(in image: CGImage) -> FaceSpot? {
        let request = VNDetectFaceLandmarksRequest()
        try? VNImageRequestHandler(cgImage: image, orientation: .up).perform([request])
        let faces = request.results ?? []
        guard let face = faces.max(by: { $0.boundingBox.height < $1.boundingBox.height }) else { return nil }
        let box = face.boundingBox
        var chin = CGPoint(x: box.midX, y: 1 - box.minY)
        // Genauer als der Rahmen: der unterste Punkt der Gesichtskontur.
        if let contour = face.landmarks?.faceContour?.normalizedPoints, let lowest = contour.min(by: { $0.y < $1.y }) {
            chin = CGPoint(x: box.minX + CGFloat(lowest.x) * box.width, y: 1 - (box.minY + CGFloat(lowest.y) * box.height))
        }
        return FaceSpot(chin: chin, height: box.height)
    }
}

/// Rechnet aus, wie das Foto liegt und wo das Tuch beginnt: Das Kinn sitzt über dem Tuch, das Gesicht ist groß genug.
struct DrapeLayout: Equatable {
    /// Größe und Lage des Fotos in der Ansicht.
    var imageFrame: CGRect
    /// Oberkante des Tuchs.
    var clothTop: CGFloat
    /// Mitte des Tuch-Ausschnitts, Anteil der Breite.
    var clothCenter: CGFloat = 0.5

    /// Ohne Gesicht liegt das Tuch fest im unteren Teil.
    static let fallbackTop: CGFloat = 0.70

    /// Ein mitgeliefertes Bild: Es füllt die Fläche auch unten, denn sein Tuch endet am Bildrand.
    /// `headroom`: So viel Luft bleibt über dem Scheitel, das Gesicht wird dafür so groß wie möglich (Tücher-Test).
    /// Ohne diesen Wert gilt: In einer niedrigen, breiten Fläche schnitte die volle Breite den Scheitel ab. Dann wird das Bild schmaler,
    /// und `SampleFace` setzt den einfarbigen Hintergrund an den Seiten fort.
    static func sample(_ person: SamplePerson, view: CGSize, headroom: CGFloat? = nil) -> DrapeLayout {
        let usual = DrapeLayout(image: SamplePerson.imageSize, view: view, face: person.face, collar: person.collar)
        guard let crown = person.crown, view.width > 0, view.height > 0 else { return usual }
        let isCut = usual.imageFrame.minY + crown * usual.imageFrame.height < 8
        guard isCut || headroom != nil else { return usual }
        let air = headroom ?? 10
        // Scheitel bei `air`, Halsausschnitt so tief, dass darunter noch genug Stoff für den Farbnamen liegt.
        var height = max(1, (view.height * (headroom == nil ? 0.80 : 0.83) - air) / (person.collar - crown))
        // In einer schmalen Fläche passt das Gesicht von Ohr zu Ohr hinein.
        height = min(height, view.width * 3.75)
        // Fehlt an der Seite nur eine Haaresbreite, wird das Bild so viel größer, statt dort Hintergrund anzusetzen.
        let side = min(person.face.chin.x, 1 - person.face.chin.x)
        let full = view.width / 2 / max(side, 0.01) * SamplePerson.imageSize.height / SamplePerson.imageSize.width
        if full > height, full < height * 1.01 { height = full }
        let size = CGSize(width: height * SamplePerson.imageSize.width / SamplePerson.imageSize.height, height: height)
        let x = view.width / 2 - person.face.chin.x * size.width
        let y = max(view.height - height, min(0, air - crown * height))
        var layout = usual
        layout.imageFrame = CGRect(x: x, y: y, width: size.width, height: height)
        layout.clothTop = y + person.face.chin.y * height + view.height * 0.015
        layout.clothCenter = 0.5
        return layout
    }

    /// `collar`: nur bei mitgelieferten Bildern, Mitte des Halsausschnitts als Anteil der Bildhöhe.
    init(image: CGSize, view: CGSize, face: FaceSpot?, collar: CGFloat? = nil) {
        guard image.width > 0, image.height > 0, view.width > 0, view.height > 0 else {
            imageFrame = CGRect(origin: .zero, size: view)
            clothTop = view.height * Self.fallbackTop
            return
        }
        let fill = max(view.width / image.width, view.height / image.height)
        guard let face, face.height > 0 else {
            let size = CGSize(width: image.width * fill, height: image.height * fill)
            imageFrame = CGRect(x: (view.width - size.width) / 2, y: (view.height - size.height) / 2, width: size.width, height: size.height)
            clothTop = view.height * Self.fallbackTop
            return
        }
        // Das Gesicht soll etwa 45 Prozent der Höhe einnehmen und auch in einer schmalen Fläche ganz hineinpassen;
        // höchstens dreifach vergrößern, sonst wird es unscharf.
        // Beispielbilder zeigen den ganzen Kopf mit etwas Luft darüber, deshalb dort ein Drittel.
        let share: CGFloat = collar == nil ? 0.45 : 0.33
        let wanted = min(view.height * share, view.width * 0.62) / (face.height * image.height)
        let scale = min(max(wanted, fill), fill * 3)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let x = min(0, max(view.width - size.width, view.width / 2 - face.chin.x * size.width))
        var y = view.height * 0.66 - face.chin.y * size.height
        if let collar {
            // Unter dem Halsausschnitt bleibt genug Stoff zu sehen, und das Bild füllt die Fläche bis unten.
            y = max(view.height - size.height, min(y, view.height * 0.83 - collar * size.height))
        }
        y = min(0, y)
        imageFrame = CGRect(x: x, y: y, width: size.width, height: size.height)
        clothTop = y + face.chin.y * size.height + view.height * 0.015
        clothCenter = (x + face.chin.x * size.width) / view.width
    }
}

/// Kleine Bild-Helfer.
enum ImageTools {
    /// Zeichnet das Bild mit der richtigen Seite nach oben, in sRGB und höchstens `maxSide` Pixel groß.
    static func upright(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let pixels = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let factor = min(1, maxSide / max(pixels.width, pixels.height, 1))
        let size = CGSize(width: max(1, (pixels.width * factor).rounded()), height: max(1, (pixels.height * factor).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// Ausschnitt in der neuen Gestaltung: fast das ganze Foto.
    static let wideShare: CGFloat = 0.8

    /// Kleines quadratisches Vorschaubild eng um eine Stelle herum, damit kein zweites Teil mit im Bild ist (ohne Ort und Kameradaten, weil neu gezeichnet).
    /// `share`: Anteil der kurzen Seite. In der neuen Gestaltung steht das Bild groß in seiner Farbe; dort zählt, dass man das Teil erkennt.
    static func thumbnail(_ image: CGImage, around point: CGPoint, share: CGFloat = 0.35) -> Data? {
        let side = CGFloat(min(image.width, image.height)) * min(max(share, 0.1), 1)
        var area = CGRect(x: point.x - side / 2, y: point.y - side / 2, width: side, height: side)
        area.origin.x = min(max(0, area.origin.x), CGFloat(image.width) - side)
        area.origin.y = min(max(0, area.origin.y), CGFloat(image.height) - side)
        guard let crop = image.cropping(to: area.integral) else { return nil }
        return upright(UIImage(cgImage: crop), maxSide: 240).jpegData(compressionQuality: 0.8)
    }
}

/// Form eines umgelegten Tuchs: füllt die Fläche, oben mit rundem Ausschnitt unter dem Kinn.
struct DrapeShape: Shape {
    /// Mitte des Ausschnitts, Anteil der Breite.
    var center: CGFloat = 0.5

    func path(in rect: CGRect) -> Path {
        let mid = rect.minX + rect.width * min(max(center, 0.3), 0.7)
        let half = rect.width * 0.23
        let dip = min(rect.width * 0.13, rect.height * 0.5)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + dip * 0.75))
        path.addCurve(to: CGPoint(x: mid - half, y: rect.minY - dip * 0.35),
                      control1: CGPoint(x: rect.minX + (mid - half - rect.minX) * 0.45, y: rect.minY + dip * 0.35),
                      control2: CGPoint(x: mid - half * 1.25, y: rect.minY - dip * 0.1))
        path.addCurve(to: CGPoint(x: mid + half, y: rect.minY - dip * 0.35),
                      control1: CGPoint(x: mid - half * 0.75, y: rect.minY + dip),
                      control2: CGPoint(x: mid + half * 0.75, y: rect.minY + dip))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + dip * 0.75),
                      control1: CGPoint(x: mid + half * 1.25, y: rect.minY - dip * 0.1),
                      control2: CGPoint(x: rect.maxX - (rect.maxX - mid - half) * 0.45, y: rect.minY + dip * 0.35))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
